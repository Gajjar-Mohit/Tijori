import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_providers.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/hisaab/period_report.dart';
import '../../../core/logging/logger.dart';
import '../../../core/money/money.dart';
import '../../../core/stock/product_matcher.dart';
import '../../../core/stock/quantity_resolver.dart';
import '../../../core/units/units.dart';
import '../../../core/voice/command_validator.dart';
import '../../../core/voice/fake_voice_services.dart';
import '../../../core/voice/shop_agent.dart';
import '../../../core/voice/speech_to_text.dart';
import '../../../core/voice/voice_command.dart';
import '../../../core/voice/voice_providers.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/period_report_repository.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../data/sarvam/sarvam_shop_agent.dart';
import '../../billing/application/bill_draft_controller.dart';
import '../../billing/domain/bill_draft.dart';
import 'customer_choice.dart';
import 'pending_action.dart';

/// Items dictated for the supplier order list, picked up by that screen.
class VoiceOrderItems extends Notifier<List<SpokenItem>> {
  @override
  List<SpokenItem> build() => const [];

  void set(List<SpokenItem> items) => state = items;
}

final voiceOrderItemsProvider =
    NotifierProvider<VoiceOrderItems, List<SpokenItem>>(VoiceOrderItems.new);

enum VoiceSessionMode {
  idle,
  listening,
  thinking,
  needsAnswer,
  tooNoisy,
  offline,
  micOff,
  actionResult,
}

class VoiceSessionState {
  const VoiceSessionState({
    this.mode = VoiceSessionMode.idle,
    this.transcript = '',
    this.message = '',
    this.pendingNavigateTo,
    this.summaryRequestedSeq = 0,
    this.lastCommand,
    this.pending = const [],
    this.choices = const [],
    this.micPaused = false,
    this.report,
    this.reportMetric = ReportMetric.overview,
    this.reportSortByQty = false,
    this.unrecognized = false,
  });

  final VoiceSessionMode mode;
  final String transcript;
  final String message;
  final String? pendingNavigateTo;

  /// Incremented when the user asks for today's summary while speaking on the
  /// bill-creation screen, so the summary opens right there without navigating
  /// away.
  final int summaryRequestedSeq;
  final VoiceCommand? lastCommand;

  /// Changes waiting for a tap. Nothing here is saved yet.
  final List<PendingAction> pending;

  /// Names waiting for the shopkeeper to pick the right customer.
  final List<CustomerChoice> choices;

  /// The voice connection is closed until the shopkeeper has answered.
  final bool micPaused;

  /// Latest period/ranking/all-store report computed locally in Dart.
  final PeriodReport? report;
  final ReportMetric reportMetric;
  final bool reportSortByQty;

  /// True when the last utterance was random/filler/unrecognized so the UI
  /// shows a subtle "Not understood" hint instead of silence or green text.
  final bool unrecognized;

  VoiceSessionState copyWith({
    VoiceSessionMode? mode,
    String? transcript,
    String? message,
    String? pendingNavigateTo,
    bool clearNavigation = false,
    int? summaryRequestedSeq,
    VoiceCommand? lastCommand,
    List<PendingAction>? pending,
    List<CustomerChoice>? choices,
    bool? micPaused,
    PeriodReport? report,
    bool clearReport = false,
    ReportMetric? reportMetric,
    bool? reportSortByQty,
    bool? unrecognized,
  }) {
    return VoiceSessionState(
      mode: mode ?? this.mode,
      transcript: transcript ?? this.transcript,
      message: message ?? this.message,
      pendingNavigateTo: clearNavigation
          ? null
          : (pendingNavigateTo ?? this.pendingNavigateTo),
      summaryRequestedSeq: summaryRequestedSeq ?? this.summaryRequestedSeq,
      lastCommand: lastCommand ?? this.lastCommand,
      pending: pending ?? this.pending,
      choices: choices ?? this.choices,
      micPaused: micPaused ?? this.micPaused,
      report: clearReport ? null : (report ?? this.report),
      reportMetric: reportMetric ?? this.reportMetric,
      reportSortByQty: reportSortByQty ?? this.reportSortByQty,
      unrecognized: unrecognized ?? this.unrecognized,
    );
  }
}

/// Coordinates SpeechToText -> IntentParser -> CommandValidator -> Draft/Repo.
///
/// Depends strictly on the abstract voice interfaces in `lib/core/voice/`.
class VoiceSessionController extends Notifier<VoiceSessionState> {
  StreamSubscription<TranscriptEvent>? _sub;

  /// Finals are handled one at a time so two cannot overwrite the draft.
  Future<void> _queue = Future<void>.value();
  String _committed = '';
  bool _active = true;
  final List<(String, String)> _history = [];
  Future<void>? _stopping;
  bool _resume = false;
  int _unrecognizedStreak = 0;

  @override
  VoiceSessionState build() {
    final stt = ref.watch(speechToTextProvider);
    _sub?.cancel();
    _sub = stt.transcripts.listen(_onTranscriptEvent);
    ref.onDispose(() {
      _sub?.cancel();
    });
    // Cards and context belong to one shop; drop them when it changes.
    ref.listen(settingsStreamProvider, (previous, next) {
      final before = previous?.value?.activeStoreId;
      if (before != null && before != next.value?.activeStoreId) {
        _history.clear();
        state = state.copyWith(
          pending: const [],
          choices: const [],
          message: '',
          clearReport: true,
        );
      }
    });
    // Answering a question on the bill by tap ends the wait.
    ref.listen(billDraftControllerProvider, (previous, next) {
      if ((previous?.hasDoubts ?? false) && !next.hasDoubts) {
        unawaited(_resumeIfClear());
      }
    });
    return const VoiceSessionState();
  }

  /// Closes the voice connection while the app waits for the shopkeeper.
  void pauseForInput() {
    final stt = ref.read(speechToTextProvider);
    if (!stt.isListening || _stopping != null) return;
    _resume = true;
    state = state.copyWith(micPaused: true);
    _stopping = stt.stop().whenComplete(() => _stopping = null);
  }

  /// Reconnects by itself once every card and popup has been answered.
  Future<void> _resumeIfClear() async {
    if (!_resume ||
        !_active ||
        state.pending.isNotEmpty ||
        state.choices.isNotEmpty ||
        ref.read(billDraftControllerProvider).hasDoubts) {
      return;
    }
    final message = state.message;
    await startListening();
    state = state.copyWith(message: message);
  }

  Future<void> startListening() async {
    _resume = false;
    _unrecognizedStreak = 0;
    // A connection that is still closing would swallow the new start.
    await _stopping;
    final stt = ref.read(speechToTextProvider);
    _active = true;
    if (!stt.isListening) _committed = '';
    // Set state first so an error raised by start() is not overwritten.
    state = state.copyWith(
      mode: VoiceSessionMode.listening,
      transcript: _committed,
      message: '',
      clearNavigation: true,
      micPaused: false,
      unrecognized: false,
    );
    await stt.start();
  }

  Future<void> stopListening() async {
    final stt = ref.read(speechToTextProvider);
    _resume = false;
    await _stopping;
    await stt.stop();
    await _queue;
    state = state.copyWith(micPaused: false);
    if (state.mode == VoiceSessionMode.listening) {
      state = state.copyWith(mode: VoiceSessionMode.idle);
    }
  }

  /// Closes the mic when the screen goes away and ignores late results.
  Future<void> cancelListening(SpeechToText stt) async {
    _active = false;
    _resume = false;
    await _stopping;
    await stt.stop();
  }

  void clearPendingNavigation() {
    state = state.copyWith(clearNavigation: true);
  }

  void clearError() {
    state = state.copyWith(mode: VoiceSessionMode.idle, message: '');
  }

  void dismissReport() {
    state = state.copyWith(clearReport: true);
  }

  /// Debug/demo helper: plays a scripted scenario or typed transcript through
  /// the exact same SpeechToText stream that Sarvam ASR will feed in Part 2.
  Future<void> runScenario(FakeScenario scenario) async {
    _active = true;
    _committed = '';
    final stt = ref.read(speechToTextProvider);
    if (stt is FakeSpeechToText) {
      if (scenario.simulatedError != null) {
        stt.emitError(scenario.simulatedError!);
        return;
      }
      state = state.copyWith(
        mode: VoiceSessionMode.listening,
        transcript: '',
        message: '',
        clearNavigation: true,
      );
      await stt.emitTranscript(scenario.transcript);
    } else {
      await handleFinalTranscript(scenario.transcript);
    }
  }

  Future<void> submitTypedTranscript(String text) async {
    _active = true;
    _committed = '';
    final stt = ref.read(speechToTextProvider);
    if (stt is FakeSpeechToText) {
      state = state.copyWith(
        mode: VoiceSessionMode.listening,
        transcript: '',
        message: '',
        clearNavigation: true,
      );
      await stt.emitTranscript(text);
    } else {
      await handleFinalTranscript(text);
    }
  }

  void _onTranscriptEvent(TranscriptEvent event) {
    if (!_active) return;
    switch (event) {
      case PartialTranscriptEvent(:final text):
        state = state.copyWith(
          // Keep an open question visible while the user is still talking.
          // A late partial must not show a paused mic as listening.
          mode: state.mode == VoiceSessionMode.needsAnswer || state.micPaused
              ? null
              : VoiceSessionMode.listening,
          transcript: '$_committed $text'.trim(),
        );
      case FinalTranscriptEvent(:final text):
        _committed = '$_committed $text'.trim();
        state = state.copyWith(transcript: _committed);
        _queue = _queue
            .then((_) async {
              if (!_active) return;
              await handleFinalTranscript(text);
            })
            .catchError((Object e) {
              AppLogger.warn(
                'VoiceSession',
                'Command failed: ${e.runtimeType}',
              );
            });
      case SpeechErrorEvent(:final error):
        final mode = switch (error.code) {
          VoiceErrorCode.tooNoisy => VoiceSessionMode.tooNoisy,
          VoiceErrorCode.offline => VoiceSessionMode.offline,
          VoiceErrorCode.permissionDenied => VoiceSessionMode.micOff,
          _ => VoiceSessionMode.tooNoisy,
        };
        state = state.copyWith(mode: mode, message: error.message);
    }
  }

  Future<void> handleFinalTranscript(String transcript) async {
    final trimmed = transcript.trim();
    state = state.copyWith(
      mode: VoiceSessionMode.thinking,
      transcript: _committed.isEmpty ? trimmed : null,
      unrecognized: false,
    );
    // Avoid spending Sarvam LLM tokens on pure filler/noise fragments.
    if (_isTrivialFiller(trimmed)) {
      _handleUnrecognized(trimmed);
      return;
    }
    // Route unambiguous "how much udhaar is pending?" queries deterministically
    // so they never open Today's Summary and waste zero LLM tokens.
    if (_isTotalUdhaarQuery(trimmed)) {
      await _apply(const [AskKhata(null)], trimmed);
      return;
    }
    final agent = ref.read(shopAgentProvider);
    if (agent != null && trimmed.length >= 2) {
      final actions = await agent.understand(trimmed, await _context());
      if (!_active) return;
      if (actions != null) {
        if (actions.isEmpty) {
          // Give the zero-token local parser a chance for simple regional
          // commands (e.g. "Tran kilo marchu.") before showing feedback.
          await _applyOnDevice(trimmed, fallbackAfterEmptyAgent: true);
          return;
        }
        await _apply(actions, trimmed);
        return;
      }
    }
    await _applyOnDevice(trimmed);
  }

  static const Set<String> _pureFillers = {
    'hi',
    'hello',
    'hey',
    'hmm',
    'hm',
    'uh',
    'um',
    'umm',
    'ah',
    'oh',
    'acha',
    'achha',
    'ok',
    'okay',
    'theek hai',
    'thik hai',
    'bye',
    'thanks',
    'thank you',
    'namaste',
  };

  bool _isTrivialFiller(String text) {
    final normalized = text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s\u0900-\u0DFF]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (normalized.length < 2) return true;
    if (_pureFillers.contains(normalized)) return true;
    return false;
  }

  bool _isUdhaarBalanceTranscript(String text) {
    final lower = text.toLowerCase();
    final mentionsUdhaar =
        lower.contains('udhaar') ||
        lower.contains('udhar') ||
        lower.contains('उधार') ||
        lower.contains('ઉધાર') ||
        lower.contains('baaki') ||
        lower.contains('baki') ||
        lower.contains('बाकी') ||
        lower.contains('બાકી') ||
        lower.contains('dues');
    final mentionsSummary =
        lower.contains('hisaab') ||
        lower.contains('hisab') ||
        lower.contains('summary') ||
        lower.contains('report') ||
        lower.contains('bikri') ||
        lower.contains('sale') ||
        lower.contains('हिसाब') ||
        lower.contains('હિસાબ');
    return mentionsUdhaar && !mentionsSummary;
  }

  bool _isTotalUdhaarQuery(String text) {
    final lower = text.trim().toLowerCase();
    if (!_isUdhaarBalanceTranscript(lower)) return false;
    // Ignore entries that carry a rupee amount (e.g. "Ramesh 200 udhaar").
    if (RegExp(r'\d').hasMatch(lower)) return false;
    // Let customer-specific queries like "Suresh ka udhaar kitna hai" go to
    // the agent so it picks AskKhata("Suresh").
    if (RegExp(
      r'^(?!kitn|ketl|total|sabse|kisk|kon|aaj|is|koi|all|pura|kul)\w+\s+(?:ka|ki|ke|no|ni|nu)\s+(?:udhaar|udhar|baaki|baki)',
    ).hasMatch(lower)) {
      return false;
    }
    return lower.contains('kitn') ||
        lower.contains('ketl') ||
        lower.contains('total') ||
        lower.contains('how much') ||
        lower.contains('pending') ||
        lower.contains('kiska') ||
        lower.contains('koni') ||
        lower.contains('who') ||
        lower.contains('baaki hai') ||
        lower.contains('baki hai') ||
        lower.contains('baki che') ||
        lower.contains('baaki che') ||
        lower.contains('बाकी है') ||
        lower.contains('બાકી છે');
  }

  void _handleUnrecognized(String transcript) {
    _unrecognizedStreak += 1;
    final clean = transcript.replaceAll(RegExp(r'\s+'), ' ').trim();
    final baseMsg = clean.isEmpty
        ? 'Didn\'t catch a command. Try "2 kg sugar", "Ramesh 200 udhaar", or "today\'s summary".'
        : 'Didn\'t understand "$clean". Try "2 kg sugar", "Ramesh 200 udhaar", or "today\'s summary".';
    final shouldPause = _unrecognizedStreak >= 2;
    if (shouldPause) pauseForInput();
    final message = shouldPause
        ? '$baseMsg\nMic paused to save credits — tap the mic to try again.'
        : baseMsg;
    final listening =
        ref.read(speechToTextProvider).isListening && !shouldPause;
    state = state.copyWith(
      mode: listening
          ? VoiceSessionMode.listening
          : VoiceSessionMode.actionResult,
      message: message,
      unrecognized: true,
    );
  }

  /// Works without a key or network, for simple phrases only.
  Future<void> _applyOnDevice(
    String transcript, {
    bool fallbackAfterEmptyAgent = false,
  }) async {
    final offlineReport = _matchLocalReportQuery(transcript);
    if (offlineReport != null) {
      await _apply([offlineReport], transcript);
      return;
    }
    final repo = ref.read(shopRepositoryProvider);
    final draft = ref.read(billDraftControllerProvider);
    final settings = await repo.getSettings();
    final command = await ref
        .read(intentParserProvider)
        .parse(
          transcript: transcript,
          currentDraft: draft,
          languageCode: settings?.languageCode ?? 'en',
        );
    if (command is UnknownCommand) {
      _handleUnrecognized(transcript);
      return;
    }
    if (fallbackAfterEmptyAgent &&
        command is ConfirmCommand &&
        state.pending.isEmpty &&
        draft.lines.isEmpty) {
      _handleUnrecognized(transcript);
      return;
    }
    final outcome = ref
        .read(commandValidatorProvider)
        .apply(
          command: command,
          draft: draft,
          catalog: await repo.getProducts(),
        );
    final drafts = ref.read(billDraftControllerProvider.notifier);
    state = state.copyWith(lastCommand: command);

    switch (outcome) {
      case DraftUpdatedOutcome(:final draft, :final feedback):
        _unrecognizedStreak = 0;
        drafts.replaceDraft(draft);
        _finish(feedback);
      case NeedsClarificationOutcome(:final question, :final draft):
        if (draft != null) {
          _unrecognizedStreak = 0;
          drafts.replaceDraft(draft);
        }
        // Noise or an unclear phrase is not a question: keep listening.
        _finish(question, asking: command is! UnknownCommand);
      case ConfirmRequestedOutcome():
        _unrecognizedStreak = 0;
        await _apply(const [ReviewBill()], transcript);
      case RejectRequestedOutcome():
        _unrecognizedStreak = 0;
        if (state.pending.isNotEmpty) {
          await _apply(const [CancelPending()], transcript);
        } else {
          state = state.copyWith(
            mode: VoiceSessionMode.idle,
            message: 'Cancelled',
            pendingNavigateTo: '/counter',
            unrecognized: false,
          );
        }
      case ActionCommandOutcome(:final command):
        _unrecognizedStreak = 0;
        final action = switch (command) {
          RecordExpenseCommand(:final title, :final amountPaise) => NewExpense(
            title: title,
            amountPaise: amountPaise,
          ),
          AddUdhaarCommand(:final customerName, :final amountPaise) =>
            KhataChange(
              customerName: customerName,
              amountPaise: amountPaise,
              isPayment: false,
            ),
          RecordPaymentCommand(:final customerName, :final amountPaise) =>
            KhataChange(
              customerName: customerName,
              amountPaise: amountPaise,
              isPayment: true,
            ),
          GetReportCommand() => const AskTodaySummary(),
          GetStockCommand(:final query) => AskStock([?query]),
          CreateOrderListCommand() => const MakeOrderList([]),
          _ => null,
        };
        if (action != null) await _apply([action], transcript);
    }
  }

  AskReport? _matchLocalReportQuery(String transcript) {
    final lower = transcript.trim().toLowerCase();
    final allStores =
        lower.contains('all store') ||
        lower.contains('all shop') ||
        lower.contains('sab dukaan') ||
        lower.contains('sab dukan') ||
        lower.contains('badhi dukan') ||
        lower.contains('combined') ||
        lower.contains('सभी दुकान') ||
        lower.contains('બધી દુકાન');

    ReportPreset? preset;
    if (lower.contains('last month') ||
        lower.contains('pichle mahine') ||
        lower.contains('pichla mahina') ||
        lower.contains('gaya mahine')) {
      preset = ReportPreset.lastMonth;
    } else if (lower.contains('this month') ||
        lower.contains('is mahine') ||
        lower.contains('aa mahine') ||
        lower.contains('monthly')) {
      preset = ReportPreset.thisMonth;
    } else if (lower.contains('last week') ||
        lower.contains('pichle hafte') ||
        lower.contains('pichla hafta') ||
        lower.contains('gaya athvadiye')) {
      preset = ReportPreset.lastWeek;
    } else if (lower.contains('this week') ||
        lower.contains('is hafte') ||
        lower.contains('aa athvadiye') ||
        lower.contains('weekly')) {
      preset = ReportPreset.thisWeek;
    } else if (lower.contains('last 30 days')) {
      preset = ReportPreset.last30Days;
    } else if (lower.contains('last 7 days')) {
      preset = ReportPreset.last7Days;
    } else if (lower.contains('yesterday') ||
        lower.contains('kal ka') ||
        lower.contains('gaye kaal')) {
      preset = ReportPreset.yesterday;
    }

    ReportMetric? metric;
    if (lower.contains('sabse zyada udhaar') ||
        lower.contains('kiska udhaar') ||
        lower.contains('top udhaar') ||
        lower.contains('who owes most')) {
      metric = ReportMetric.topUdhaar;
    } else if (lower.contains('sabse zyada') ||
        lower.contains('best seller') ||
        lower.contains('top item') ||
        lower.contains('most sold') ||
        lower.contains('kya bika') ||
        lower.contains('સૌથી વધુ')) {
      metric = ReportMetric.topItems;
    } else if (lower.contains('expense') ||
        lower.contains('kharcha') ||
        lower.contains('kharch')) {
      metric = ReportMetric.expenses;
    } else if (lower.contains('profit') ||
        lower.contains('munafa') ||
        lower.contains('nafo')) {
      metric = ReportMetric.profit;
    } else if (allStores) {
      metric = ReportMetric.storeBreakdown;
    } else if (lower.contains('compare') || lower.contains('trend')) {
      metric = ReportMetric.comparePrevious;
    }

    if (preset == null && metric == null) return null;
    if (preset == null && metric == ReportMetric.expenses) return null;
    return AskReport(
      metric: metric ?? ReportMetric.overview,
      preset: preset ?? ReportPreset.today,
      allStores: allStores,
    );
  }

  Future<AgentContext> _context() async {
    final repo = ref.read(shopRepositoryProvider);
    final draft = ref.read(billDraftControllerProvider);
    final now = DateTime.now().toLocal();
    final todayIso =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return AgentContext(
      products: [for (final p in await repo.getProducts()) p.name],
      customers: [for (final c in await repo.getCustomers()) c.name],
      stores: [for (final s in await repo.getStores()) s.name],
      todayIso: todayIso,
      billLines: [
        for (final l in draft.lines)
          '${l.name} ${formatQuantity(l.baseQuantity, l.unit)}',
      ],
      pending: [for (final p in state.pending) p.title],
      history: List.of(_history),
    );
  }

  Future<void> _apply(List<AgentAction> actions, String transcript) async {
    if (actions.isEmpty) {
      _handleUnrecognized(transcript);
      return;
    }
    _unrecognizedStreak = 0;
    final replies = <String>[];
    var asking = false;
    var review = false;
    var summary = false;
    String? navigate;

    void ask(String question) {
      asking = true;
      replies.add(question);
    }

    for (final rawAction in actions) {
      // Never let a misclassified udhaar balance question pop up Today's Summary.
      final action =
          rawAction is AskTodaySummary && _isUdhaarBalanceTranscript(transcript)
          ? const AskKhata(null)
          : rawAction;
      switch (action) {
        case AddBillItems(:final items):
          await _addToBill(items, transcript, replies.add, ask);
        case ChangeBillItem():
          _changeBillItem(action, replies.add, ask);
        case SetBillPayment():
          await _setPayment(action, replies.add, ask);
        case ReviewBill():
          review = true;
        case ClearBill():
          ref.read(billDraftControllerProvider.notifier).reset();
          replies.add('Bill cleared');
        case KhataChange():
          await _proposeKhata(action, replies.add, ask);
        case NewExpense(:final title, :final amountPaise):
          _propose(
            PendingExpense(name: title, amountPaise: amountPaise),
            replaces: (p) =>
                p is PendingExpense &&
                p.name.toLowerCase() == title.toLowerCase(),
          );
          replies.add('Check and tap Save');
        case StockIn():
          await _proposeStock(action, replies.add, ask);
        case AskStock(:final names):
          replies.add(await _stockAnswer(names));
        case AskKhata(:final customerName):
          replies.add(await _khataAnswer(customerName));
        case AskTodaySummary():
          summary = true;
        case AskReport():
          final report = await loadPeriodReport(
            ref.read(appDatabaseProvider),
            ref.read(shopRepositoryProvider),
            range: resolveReportRange(
              preset: action.preset,
              customStart: action.customStart,
              customEnd: action.customEnd,
            ),
            allStores: action.allStores,
          );
          final answer = formatPeriodAnswer(
            report,
            action.metric,
            sortByQuantity: action.sortByQuantity,
            limit: action.limit,
          );
          state = state.copyWith(
            report: report,
            reportMetric: action.metric,
            reportSortByQty: action.sortByQuantity,
          );
          replies.add(answer);
        case MakeOrderList(:final items):
          ref.read(voiceOrderItemsProvider.notifier).set(items);
          navigate = '/stock/orders';
        case AskBack(:final question):
          ask(question);
        case CancelPending():
          if (state.pending.isEmpty) {
            replies.add('Nothing waiting to cancel');
          } else {
            replies.add('Cancelled: ${state.pending.last.title}');
            state = state.copyWith(
              pending: state.pending.sublist(0, state.pending.length - 1),
            );
          }
      }
    }

    if (review) {
      final draft = ref.read(billDraftControllerProvider);
      if (draft.lines.isEmpty) {
        replies.add('No bill items yet');
      } else if (draft.hasDoubts) {
        ask('Answer the highlighted question first');
      } else if (state.pending.isEmpty && state.choices.isEmpty) {
        navigate = '/confirm';
      }
    }

    final reply = replies.join('\n');
    if (actions.isNotEmpty) {
      _remember(transcript, reply.isEmpty ? 'Done' : reply);
    }

    if (summary) {
      // Stop the mic so the spoken summary is not heard back as speech.
      await ref.read(speechToTextProvider).stop();
      state = state.copyWith(
        mode: VoiceSessionMode.actionResult,
        message: reply,
        summaryRequestedSeq: state.summaryRequestedSeq + 1,
        unrecognized: false,
      );
      return;
    }
    _finish(reply, asking: asking, navigate: navigate);
  }

  void _finish(String message, {bool asking = false, String? navigate}) {
    if (asking || state.pending.isNotEmpty || state.choices.isNotEmpty) {
      pauseForInput();
    }
    final listening = ref.read(speechToTextProvider).isListening;
    state = state.copyWith(
      mode: asking
          ? VoiceSessionMode.needsAnswer
          : listening
          ? VoiceSessionMode.listening
          : VoiceSessionMode.actionResult,
      message: message,
      pendingNavigateTo: navigate,
      unrecognized: false,
    );
  }

  List<String> _terms(Product p) {
    final raw = [
      p.name,
      ...p.aliases.split(',').where((e) => e.trim().isNotEmpty),
    ];
    return [...raw, ...commonScriptAliasesFor(raw)];
  }

  Future<void> _addToBill(
    List<SpokenItem> spoken,
    String transcript,
    void Function(String) reply,
    void Function(String) ask,
  ) async {
    final catalog = await ref.read(shopRepositoryProvider).getProducts();
    final items = <ParsedItemInput>[];
    for (final item in spoken) {
      var quantity = item.baseQuantity;
      var unit = item.unit;
      var price = item.pricePaise;
      final total = item.totalPaise;
      if (quantity == null && total != null) {
        // "20 rupaye ka jeera": the app works out the quantity.
        final product = matchProduct<Product>(
          query: item.name,
          items: catalog,
          termsOf: _terms,
        )?.item;
        if (product == null || product.sellingPricePaise <= 0) {
          ask('How much ${item.name}?');
          continue;
        }
        unit = MeasureUnit.fromKey(product.unitKey);
        quantity = roundHalfUpDiv(
          total * unit.factor,
          product.sellingPricePaise,
        );
        if (quantity <= 0) {
          ask('How much ${item.name}?');
          continue;
        }
      } else if (quantity != null && unit != null && total != null) {
        price ??= unitCostFromAmount(
          lineAmountPaise: total,
          baseQuantity: quantity,
          unit: unit,
        );
      }
      items.add(
        ParsedItemInput(
          rawName: item.name,
          baseQuantity: quantity,
          unit: unit,
          unitPricePaise: price,
        ),
      );
    }
    if (items.isEmpty) return;

    final outcome = ref
        .read(commandValidatorProvider)
        .apply(
          command: CreateBillCommand(rawTranscript: transcript, items: items),
          draft: ref.read(billDraftControllerProvider),
          catalog: catalog,
        );
    final drafts = ref.read(billDraftControllerProvider.notifier);
    switch (outcome) {
      case DraftUpdatedOutcome(:final draft, :final feedback):
        drafts.replaceDraft(draft);
        reply(feedback);
      case NeedsClarificationOutcome(:final question, :final draft):
        if (draft != null) drafts.replaceDraft(draft);
        ask(question);
      default:
        break;
    }
  }

  void _changeBillItem(
    ChangeBillItem change,
    void Function(String) reply,
    void Function(String) ask,
  ) {
    final item = change.item;
    final line = matchProduct<DraftBillLine>(
      query: item.name,
      items: ref.read(billDraftControllerProvider).lines,
      termsOf: (l) => [l.name],
    )?.item;
    if (line == null) {
      ask('Which item on the bill: ${item.name}?');
      return;
    }
    final drafts = ref.read(billDraftControllerProvider.notifier);
    if (change.remove) {
      drafts.removeLine(line.lineId);
      reply('Removed ${line.name}');
      return;
    }
    var quantity = item.baseQuantity;
    if (quantity != null && item.unit != line.unit) {
      if (item.unit != MeasureUnit.count) {
        ask('How much ${line.name}, in ${line.unit.rateLabel}?');
        return;
      }
      quantity *= line.unit.factor;
    }
    if (quantity != null) drafts.updateLineQuantity(line.lineId, quantity);
    final price = item.pricePaise;
    if (price != null) drafts.updateLinePrice(line.lineId, price);
    reply('Updated ${line.name}');
  }

  static const _honorifics = {'bhai', 'ji', 'ben', 'bhabhi', 'kaka', 'seth'};

  /// Everyone the spoken name could mean. More than one means: ask.
  Future<List<Customer>> _findCustomers(String name) async {
    final all = await ref.read(shopRepositoryProvider).getCustomers();
    final query = name.trim().toLowerCase();
    var words = query.split(RegExp(r'\s+'));
    final exact = all.where((c) => c.name.toLowerCase() == query).toList();
    // A full name is specific enough; a first name alone is not.
    if (words.length > 1 && exact.isNotEmpty) return exact;
    // Whole words only: "Ram" must never match "Ramesh".
    List<Customer> having(List<String> wanted) => all.where((c) {
      final own = c.name.toLowerCase().split(RegExp(r'\s+'));
      return wanted.every(own.contains);
    }).toList();
    final found = having(words);
    if (found.isNotEmpty) return found;
    words = [
      for (final w in words)
        if (!_honorifics.contains(w)) w,
    ];
    return words.isEmpty ? const [] : having(words);
  }

  void _choose(CustomerChoice choice) {
    state = state.copyWith(choices: [...state.choices, choice]);
    pauseForInput();
  }

  Future<void> _setPayment(
    SetBillPayment payment,
    void Function(String) reply,
    void Function(String) ask,
  ) async {
    final drafts = ref.read(billDraftControllerProvider.notifier);
    final cash = payment.cashReceivedPaise;
    if (cash != null) drafts.setCashReceived(cash);
    final mode = PaymentMode.values
        .where((m) => m.key == payment.mode)
        .firstOrNull;
    if (mode != null) {
      drafts.setPaymentMode(mode);
      reply('Payment: ${mode.label}');
    }
    final name = payment.customerName;
    if (name == null) return;
    final matches = await _findCustomers(name);
    if (matches.length == 1) {
      drafts.setCustomer(matches.single);
      reply('Customer: ${matches.single.name}');
    } else if (matches.length > 1) {
      _choose(
        CustomerChoice(spokenName: name, matches: matches, forBill: true),
      );
      reply('Which $name?');
    } else {
      reply('$name is new: add them on the bill screen');
    }
  }

  void _propose(
    PendingAction action, {
    bool Function(PendingAction)? replaces,
  }) {
    // A corrected sentence replaces its card instead of adding a second one.
    state = state.copyWith(
      pending: [
        for (final p in state.pending)
          if (replaces == null || !replaces(p)) p,
        action,
      ],
    );
  }

  Future<void> _proposeKhata(
    KhataChange change,
    void Function(String) reply,
    void Function(String) ask,
  ) async {
    final matches = await _findCustomers(change.customerName);
    if (matches.length > 1) {
      _choose(
        CustomerChoice(
          spokenName: change.customerName,
          matches: matches,
          khata: change,
        ),
      );
      reply('Which ${change.customerName}?');
      return;
    }
    _proposeKhataFor(change, matches.firstOrNull);
    reply('Check and tap Save');
  }

  void _proposeKhataFor(KhataChange change, Customer? customer) {
    final name = customer?.name ?? change.customerName;
    _propose(
      PendingKhata(
        customerId: customer?.id,
        customerName: name,
        amountPaise: change.amountPaise,
        balancePaise: customer?.balanceDuePaise ?? 0,
        isPayment: change.isPayment,
      ),
      replaces: (p) =>
          p is PendingKhata &&
          p.isPayment == change.isPayment &&
          p.customerName.toLowerCase() == name.toLowerCase(),
    );
  }

  /// The answer to the "which customer?" popup. Null means a new customer.
  Future<void> pickCustomer(CustomerChoice choice, Customer? customer) async {
    if (!state.choices.contains(choice)) return;
    state = state.copyWith(choices: [...state.choices]..remove(choice));
    final khata = choice.khata;
    if (khata != null) {
      _proposeKhataFor(khata, customer);
      state = state.copyWith(message: 'Check and tap Save');
    } else if (customer != null) {
      if (choice.forBill) {
        ref.read(billDraftControllerProvider.notifier).setCustomer(customer);
        state = state.copyWith(message: 'Customer: ${customer.name}');
      } else {
        state = state.copyWith(message: _due(customer));
      }
    }
    if (customer != null) _remember('(picked)', 'Customer: ${customer.name}');
    await _resumeIfClear();
  }

  Future<void> dismissChoice(CustomerChoice choice) async {
    state = state.copyWith(
      choices: [...state.choices]..remove(choice),
      message: 'Cancelled',
    );
    await _resumeIfClear();
  }

  String _due(Customer c) => '${c.name}: ${formatInr(c.balanceDuePaise)} due';

  void _remember(String said, String did) {
    _history.add((said, did));
    if (_history.length > 6) _history.removeAt(0);
  }

  Future<void> _proposeStock(
    StockIn stock,
    void Function(String) reply,
    void Function(String) ask,
  ) async {
    final catalog = await ref.read(shopRepositoryProvider).getProducts();
    final old = state.pending.whereType<PendingStock>().firstOrNull;
    final lines = {
      for (final l in old?.lines ?? const <PendingStockLine>[])
        l.name.toLowerCase(): l,
    };
    var added = false;
    for (final item in stock.items) {
      final englishName = translateSpokenItemToEnglish(item.name);
      final product =
          matchProduct<Product>(
            query: item.name,
            items: catalog,
            termsOf: _terms,
          )?.item ??
          matchProduct<Product>(
            query: englishName,
            items: catalog,
            termsOf: _terms,
          )?.item;
      final unit = product == null
          ? item.unit ?? MeasureUnit.count
          : MeasureUnit.fromKey(product.unitKey);
      var quantity = item.baseQuantity;
      if (quantity != null && item.unit != unit) {
        quantity = item.unit == MeasureUnit.count
            ? quantity * unit.factor
            : null;
      }
      if (quantity == null) {
        ask('How much ${product?.name ?? englishName} came in?');
        continue;
      }
      final total = item.totalPaise;
      final name =
          product?.name ??
          (englishName.isEmpty
              ? item.name
              : englishName[0].toUpperCase() + englishName.substring(1));
      lines[name.toLowerCase()] = PendingStockLine(
        productId: product?.id,
        name: name,
        unit: unit,
        baseQuantity: quantity,
        unitCostPaise:
            item.pricePaise ??
            (total == null
                ? null
                : unitCostFromAmount(
                    lineAmountPaise: total,
                    baseQuantity: quantity,
                    unit: unit,
                  )),
      );
      added = true;
    }
    if (!added) return;
    _propose(
      PendingStock(
        lines: lines.values.toList(),
        supplierName: stock.supplierName ?? old?.supplierName ?? '',
      ),
      replaces: (p) => p is PendingStock,
    );
    reply('Check and tap Save');
  }

  Future<String> _stockAnswer(List<String> names) async {
    final products = await ref.read(shopRepositoryProvider).getProducts();
    String line(Product p) =>
        '${p.name}: '
        '${formatQuantity(p.stockBaseQty, MeasureUnit.fromKey(p.unitKey))}';
    if (names.isEmpty) {
      final low = products
          .where((p) => p.stockBaseQty <= p.lowStockThresholdBaseQty)
          .toList();
      return low.isEmpty
          ? 'Nothing is running low'
          : 'Running low:\n${low.map(line).join('\n')}';
    }
    return [
      for (final name in names)
        ...() {
          final found = matchByName<Product>(
            query: name,
            items: products,
            termsOf: _terms,
          );
          return found.isEmpty ? ['$name: not in stock list'] : found.map(line);
        }(),
    ].join('\n');
  }

  Future<String> _khataAnswer(String? name) async {
    if (name == null) {
      final due =
          (await ref.read(shopRepositoryProvider).getCustomers())
              .where((c) => c.balanceDuePaise > 0)
              .toList()
            ..sort((a, b) => b.balanceDuePaise.compareTo(a.balanceDuePaise));
      if (due.isEmpty) return 'No udhaar is pending';
      final total = due.fold(0, (s, c) => s + c.balanceDuePaise);
      return 'Total udhaar ${formatInr(total)}\n'
          '${due.take(3).map((c) => '${c.name}: ${formatInr(c.balanceDuePaise)}').join('\n')}';
    }
    final matches = await _findCustomers(name);
    if (matches.isEmpty) return 'No customer named $name';
    if (matches.length == 1) return _due(matches.single);
    _choose(CustomerChoice(spokenName: name, matches: matches));
    return 'Which $name?';
  }

  void _removePending(String id) {
    state = state.copyWith(
      pending: state.pending.where((p) => p.id != id).toList(),
    );
  }

  Future<void> dismissPending(String id) async {
    _removePending(id);
    await _resumeIfClear();
  }

  /// Saves one card. It leaves the list first, so a second tap does nothing.
  Future<void> confirmPending(String id) async {
    final action = state.pending.where((p) => p.id == id).firstOrNull;
    if (action == null) return;
    _removePending(id);
    try {
      await _save(action);
      _remember('(tapped Save)', 'Saved: ${action.title}');
      state = state.copyWith(message: 'Saved: ${action.title}');
      await _resumeIfClear();
    } catch (e) {
      AppLogger.warn('VoiceSession', 'Save failed: ${e.runtimeType}');
      state = state.copyWith(
        pending: [...state.pending, action],
        message: e is ValidationError
            ? e.message
            : 'Could not save. Try again.',
      );
    }
  }

  Future<void> _save(PendingAction action) async {
    final repo = ref.read(shopRepositoryProvider);
    final isDemo = (await repo.getSettings())?.demoMode ?? false;
    switch (action) {
      case PendingExpense(:final name, :final amountPaise):
        await repo.addExpense(
          title: name,
          amountPaise: amountPaise,
          category: 'Shop',
          isDemo: isDemo,
        );
      case PendingKhata():
        await ref.read(appDatabaseProvider).transaction(() async {
          var customerId = action.customerId;
          // Only an exact name: a looser match could charge the wrong person.
          final wanted = action.customerName.toLowerCase();
          customerId ??= (await repo.getCustomers())
              .where((c) => c.name.toLowerCase() == wanted)
              .firstOrNull
              ?.id;
          customerId ??= (await repo.createCustomer(
            name: action.customerName,
            isDemo: isDemo,
          )).id;
          await repo.recordKhataEntry(
            customerId: customerId,
            entryType: action.isPayment ? 'payment' : 'udhaar',
            amountPaise: action.amountPaise,
            note: 'Added by voice',
            idempotencyKey: action.id,
          );
        });
      case PendingStock():
        await ref.read(appDatabaseProvider).transaction(() async {
          final priced = <StockItemInput>[];
          final unpriced = <UnpricedStockInput>[];
          for (final line in action.lines) {
            final productId =
                line.productId ??
                (await repo.upsertProduct(
                  name: line.name,
                  unit: line.unit,
                  sellingPricePaise: 0,
                  isDemo: isDemo,
                )).id;
            final cost = line.unitCostPaise;
            if (cost != null &&
                calculateLinePaise(
                      baseQuantity: line.baseQuantity,
                      ratePaise: cost,
                      unit: line.unit,
                    ) >
                    0) {
              priced.add(
                StockItemInput(
                  productId: productId,
                  productName: line.name,
                  unit: line.unit,
                  baseQuantity: line.baseQuantity,
                  unitCostPaise: cost,
                ),
              );
            } else {
              unpriced.add(
                UnpricedStockInput(
                  productId: productId,
                  baseQuantity: line.baseQuantity,
                ),
              );
            }
          }
          await repo.receiveStock(
            idempotencyKey: 'voice-${action.id}',
            supplierName: action.supplierName.isEmpty
                ? 'Voice entry'
                : action.supplierName,
            priced: priced,
            unpriced: unpriced,
            isDemo: isDemo,
          );
        });
    }
  }
}

final voiceSessionControllerProvider =
    NotifierProvider<VoiceSessionController, VoiceSessionState>(
      VoiceSessionController.new,
    );

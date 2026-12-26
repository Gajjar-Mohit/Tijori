import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/hisaab/day_report.dart';
import '../../../data/repositories/day_report_repository.dart';
import '../../../data/sarvam/sarvam_summary_speaker.dart';
import '../../../app/app_providers.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/logging/logger.dart';
import '../../../core/money/money.dart';
import '../../../core/units/units.dart';
import '../../../core/voice/command_validator.dart';
import '../../../core/voice/fake_voice_services.dart';
import '../../../core/voice/speech_to_text.dart';
import '../../../core/voice/voice_command.dart';
import '../../../core/voice/voice_providers.dart';
import '../../billing/application/bill_draft_controller.dart';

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
    this.lastCommand,
  });

  final VoiceSessionMode mode;
  final String transcript;
  final String message;
  final String? pendingNavigateTo;
  final VoiceCommand? lastCommand;

  VoiceSessionState copyWith({
    VoiceSessionMode? mode,
    String? transcript,
    String? message,
    String? pendingNavigateTo,
    bool clearNavigation = false,
    VoiceCommand? lastCommand,
  }) {
    return VoiceSessionState(
      mode: mode ?? this.mode,
      transcript: transcript ?? this.transcript,
      message: message ?? this.message,
      pendingNavigateTo: clearNavigation
          ? null
          : (pendingNavigateTo ?? this.pendingNavigateTo),
      lastCommand: lastCommand ?? this.lastCommand,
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

  @override
  VoiceSessionState build() {
    final stt = ref.watch(speechToTextProvider);
    _sub?.cancel();
    _sub = stt.transcripts.listen(_onTranscriptEvent);
    ref.onDispose(() {
      _sub?.cancel();
    });
    return const VoiceSessionState();
  }

  Future<void> startListening() async {
    final stt = ref.read(speechToTextProvider);
    _active = true;
    if (!stt.isListening) _committed = '';
    // Set state first so an error raised by start() is not overwritten.
    state = state.copyWith(
      mode: VoiceSessionMode.listening,
      transcript: _committed,
      message: '',
      clearNavigation: true,
    );
    await stt.start();
  }

  Future<void> stopListening() async {
    final stt = ref.read(speechToTextProvider);
    await stt.stop();
    await _queue;
    if (state.mode == VoiceSessionMode.listening) {
      state = state.copyWith(mode: VoiceSessionMode.idle);
    }
  }

  /// Closes the mic when the screen goes away and ignores late results.
  Future<void> cancelListening(SpeechToText stt) async {
    _active = false;
    await stt.stop();
  }

  void clearPendingNavigation() {
    state = state.copyWith(clearNavigation: true);
  }

  void clearError() {
    state = state.copyWith(mode: VoiceSessionMode.idle, message: '');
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
          mode: state.mode == VoiceSessionMode.needsAnswer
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
    state = state.copyWith(
      mode: VoiceSessionMode.thinking,
      transcript: _committed.isEmpty ? transcript : null,
    );
    final parser = ref.read(intentParserProvider);
    final validator = ref.read(commandValidatorProvider);
    final repo = ref.read(shopRepositoryProvider);
    final draftController = ref.read(billDraftControllerProvider.notifier);
    final currentDraft = ref.read(billDraftControllerProvider);
    final settings = await repo.getSettings();
    final catalog = await repo.getProducts();

    final command = await parser.parse(
      transcript: transcript,
      currentDraft: currentDraft,
      languageCode: settings?.languageCode ?? 'en',
    );

    final outcome = validator.apply(
      command: command,
      draft: currentDraft,
      catalog: catalog,
    );

    switch (outcome) {
      case DraftUpdatedOutcome(:final draft, :final feedback):
        draftController.replaceDraft(draft);
        state = state.copyWith(
          mode: VoiceSessionMode.listening,
          message: feedback,
          lastCommand: command,
        );
      case NeedsClarificationOutcome(:final question, :final draft):
        if (draft != null) draftController.replaceDraft(draft);
        state = state.copyWith(
          // Noise or an unclear phrase is not a question: keep listening.
          mode: command is UnknownCommand
              ? VoiceSessionMode.listening
              : VoiceSessionMode.needsAnswer,
          message: question,
          lastCommand: command,
        );
      case ConfirmRequestedOutcome():
        state = state.copyWith(
          mode: VoiceSessionMode.idle,
          pendingNavigateTo: '/confirm',
          lastCommand: command,
        );
      case RejectRequestedOutcome():
        state = state.copyWith(
          mode: VoiceSessionMode.idle,
          message: 'Cancelled',
          pendingNavigateTo: '/counter',
          lastCommand: command,
        );
      case ActionCommandOutcome(:final command):
        await _executeSideAction(command);
    }
  }

  Future<void> _executeSideAction(VoiceCommand command) async {
    final repo = ref.read(shopRepositoryProvider);
    final tts = ref.read(textToSpeechProvider);

    switch (command) {
      case RecordExpenseCommand(
        :final title,
        :final amountPaise,
        :final category,
      ):
        await repo.addExpense(
          title: title,
          amountPaise: amountPaise,
          category: category,
        );
        final msg = 'Expense saved: $title ${formatInr(amountPaise)}';
        await tts.speak(msg);
        state = state.copyWith(
          mode: VoiceSessionMode.actionResult,
          message: msg,
          pendingNavigateTo: '/expenses',
          lastCommand: command,
        );
      case AddUdhaarCommand(:final customerName, :final amountPaise):
        final customer = await repo.findOrCreateCustomer(name: customerName);
        await repo.recordKhataEntry(
          customerId: customer.id,
          entryType: 'udhaar',
          amountPaise: amountPaise,
          note: 'Added by voice (Demo)',
        );
        final msg = 'Udhaar added: ${customer.name} ${formatInr(amountPaise)}';
        await tts.speak(msg);
        state = state.copyWith(
          mode: VoiceSessionMode.actionResult,
          message: msg,
          pendingNavigateTo: '/khata',
          lastCommand: command,
        );
      case RecordPaymentCommand(:final customerName, :final amountPaise):
        final customer = await repo.findOrCreateCustomer(name: customerName);
        await repo.recordKhataEntry(
          customerId: customer.id,
          entryType: 'payment',
          amountPaise: amountPaise,
          note: 'Payment by voice (Demo)',
        );
        final msg = 'Payment saved: ${customer.name} ${formatInr(amountPaise)}';
        await tts.speak(msg);
        state = state.copyWith(
          mode: VoiceSessionMode.actionResult,
          message: msg,
          pendingNavigateTo: '/khata',
          lastCommand: command,
        );
      case GetReportCommand():
        final h = await repo.getDailyHisaab();
        final settings = await repo.getSettings();
        final language = settings?.languageCode ?? 'en';
        final storeId = settings?.activeStoreId ?? (await repo.getStores()).first.id;
        final report = await loadDayReport(
          ref.read(appDatabaseProvider),
          repo,
          storeId: storeId,
        );
        final msg = buildSummaryScript(report, language);
        try {
          await ref
              .read(summarySpeakerProvider)
              ?.play(msg, languageCode: summaryTtsLanguage(language));
        } catch (_) {
          // The summary stays on screen when audio is unavailable.
        }
        state = state.copyWith(
          mode: VoiceSessionMode.actionResult,
          message: msg,
          pendingNavigateTo: '/hisaab',
          lastCommand: command,
        );
      case GetStockCommand(:final query):
        final products = await repo.getProducts();
        final matched = query == null
            ? products
                  .where((p) => p.stockBaseQty <= p.lowStockThresholdBaseQty)
                  .toList()
            : matchByName(
                query: query,
                items: products,
                termsOf: (p) => [p.name, ...p.aliases.split(',')],
              );
        final summary = matched.isEmpty
            ? 'No matching stock items found.'
            : matched
                  .map(
                    (p) =>
                        '${p.name}: ${formatQuantity(p.stockBaseQty, MeasureUnit.fromKey(p.unitKey))}',
                  )
                  .join(' · ');
        await tts.speak(summary);
        state = state.copyWith(
          mode: VoiceSessionMode.actionResult,
          message: summary,
          pendingNavigateTo: '/stock',
          lastCommand: command,
        );
      case CreateOrderListCommand():
        state = state.copyWith(
          mode: VoiceSessionMode.actionResult,
          message: 'Opened Stock to share order list.',
          pendingNavigateTo: '/stock',
          lastCommand: command,
        );
      case AddStockCommand():
        state = state.copyWith(
          mode: VoiceSessionMode.actionResult,
          message: 'Opened New Stock to review items.',
          pendingNavigateTo: '/stock/new',
          lastCommand: command,
        );
      default:
        break;
    }
  }
}

final voiceSessionControllerProvider =
    NotifierProvider<VoiceSessionController, VoiceSessionState>(
      VoiceSessionController.new,
    );

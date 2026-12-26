import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../app/app_providers.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/units/units.dart';
import '../../../core/voice/voice_command.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/shop_repository.dart';
import '../domain/bill_draft.dart';

/// Holds the active (unsaved) bill draft and guards against duplicate saves.
class BillDraftController extends Notifier<BillDraft> {
  final Uuid _uuid = const Uuid();
  bool _saving = false;

  @override
  BillDraft build() {
    return BillDraft(idempotencyKey: _uuid.v4());
  }

  void replaceDraft(BillDraft draft) {
    state = draft;
  }

  void reset() {
    _saving = false;
    state = BillDraft(idempotencyKey: _uuid.v4());
  }

  void addProduct(Product product, {int? baseQuantity}) {
    final unit = MeasureUnit.fromKey(product.unitKey);
    final qty = baseQuantity ?? unit.factor;
    final lines = List<DraftBillLine>.from(state.lines);
    final idx = lines.indexWhere(
      (l) => l.productId == product.id && !l.hasDoubt,
    );
    if (idx >= 0) {
      final existing = lines[idx];
      lines[idx] = existing.copyWith(baseQuantity: existing.baseQuantity + qty);
    } else {
      final needsPrice = product.sellingPricePaise <= 0;
      lines.add(
        DraftBillLine(
          lineId: _uuid.v4(),
          productId: product.id,
          name: product.name,
          unit: unit,
          baseQuantity: qty,
          unitPricePaise: product.sellingPricePaise,
          costPricePaise: product.costPricePaise,
          doubt: needsPrice
              ? const DraftDoubt(
                  kind: DoubtKind.missingPrice,
                  question: 'What is the price?',
                )
              : null,
        ),
      );
    }
    state = state.copyWith(lines: lines);
  }

  void addCustomLine({
    required String name,
    required MeasureUnit unit,
    required int baseQuantity,
    required int unitPricePaise,
  }) {
    final lines = List<DraftBillLine>.from(state.lines)
      ..add(
        DraftBillLine(
          lineId: _uuid.v4(),
          name: name.trim(),
          unit: unit,
          baseQuantity: baseQuantity,
          unitPricePaise: unitPricePaise,
        ),
      );
    state = state.copyWith(lines: lines);
  }

  void updateLineQuantity(String lineId, int newBaseQuantity) {
    if (newBaseQuantity <= 0) {
      removeLine(lineId);
      return;
    }
    state = state.copyWith(
      lines: [
        for (final line in state.lines)
          if (line.lineId == lineId)
            line.copyWith(baseQuantity: newBaseQuantity, clearDoubt: true)
          else
            line,
      ],
    );
  }

  void updateLinePrice(String lineId, int newPricePaise, {String? productId}) {
    if (newPricePaise <= 0) return;
    state = state.copyWith(
      lines: [
        for (final line in state.lines)
          if (line.lineId == lineId)
            line.copyWith(
              productId: productId ?? line.productId,
              unitPricePaise: newPricePaise,
              clearDoubt: true,
            )
          else
            line,
      ],
    );
  }

  /// Updates the line's selling price immediately (recalculating line & bill
  /// totals) AND persists the price to the product catalog in SQLite/outbox so
  /// future bills auto-calculate it without asking again.
  Future<void> setAndPersistLinePrice(String lineId, int newPricePaise) async {
    if (newPricePaise <= 0) return;
    final target = state.lines.where((l) => l.lineId == lineId).firstOrNull;
    if (target == null) return;
    updateLinePrice(lineId, newPricePaise);

    final repo = ref.read(shopRepositoryProvider);
    final settings = await repo.getSettings();
    final isDemo = settings?.demoMode ?? false;
    final savedProductId = await repo.saveBillingSellingPrice(
      productId: target.productId,
      name: target.name,
      unit: target.unit,
      sellingPricePaise: newPricePaise,
      isDemo: isDemo,
    );
    if (savedProductId != null && target.productId == null) {
      updateLinePrice(lineId, newPricePaise, productId: savedProductId);
    }
  }

  void resolveQuantityChoice(String lineId, QuantityChoice choice) {
    state = state.copyWith(
      lines: [
        for (final line in state.lines)
          if (line.lineId == lineId)
            line.copyWith(
              baseQuantity: choice.baseQuantity,
              unit: choice.unit,
              clearDoubt: true,
            )
          else
            line,
      ],
    );
  }

  void resolveProductChoice(String lineId, ProductChoice choice) {
    state = state.copyWith(
      lines: [
        for (final line in state.lines)
          if (line.lineId == lineId)
            line.copyWith(
              productId: choice.productId,
              name: choice.name,
              unit: choice.unit,
              unitPricePaise: choice.sellingPricePaise,
              costPricePaise: choice.costPricePaise,
              clearDoubt: true,
            )
          else
            line,
      ],
    );
  }

  void removeLine(String lineId) {
    state = state.copyWith(
      lines: state.lines.where((l) => l.lineId != lineId).toList(),
    );
  }

  void setPaymentMode(PaymentMode mode) {
    state = state.copyWith(
      paymentMode: mode,
      clearCustomer: mode != PaymentMode.udhaar,
      cashReceivedPaise: mode == PaymentMode.cash ? state.cashReceivedPaise : 0,
    );
  }

  void setCashReceived(int paise) {
    state = state.copyWith(
      paymentMode: PaymentMode.cash,
      cashReceivedPaise: paise,
    );
  }

  void setCustomer(Customer customer) {
    state = state.copyWith(
      paymentMode: PaymentMode.udhaar,
      customerId: customer.id,
      customerName: customer.name,
    );
  }

  /// Atomically saves the current draft inside a single Drift transaction.
  /// Idempotency key + `_saving` guard guarantee zero duplicate saves.
  Future<SavedBillResult> confirmAndSave({bool isDemo = false}) async {
    if (_saving) {
      throw const ValidationError('Bill save is already in progress.');
    }
    if (state.lines.isEmpty) {
      throw const ValidationError('Add at least one item before saving.');
    }
    if (state.hasDoubts) {
      throw const ValidationError(
        'Please resolve the highlighted question before saving.',
      );
    }
    if (state.paymentMode == PaymentMode.udhaar && state.customerId == null) {
      throw const ValidationError('Choose a customer for Udhaar.');
    }
    if (state.paymentMode == PaymentMode.cash &&
        state.cashReceivedPaise > 0 &&
        state.cashReceivedPaise < state.totalPaise) {
      throw const ValidationError('Cash received is less than total.');
    }

    _saving = true;
    try {
      final repo = ref.read(shopRepositoryProvider);
      final result = await repo.saveBill(
        idempotencyKey: state.idempotencyKey,
        items: state.lines.map((l) => l.toItemInput()).toList(),
        paymentMode: state.paymentMode.key,
        cashReceivedPaise: state.cashReceivedPaise,
        customerId: state.customerId,
        notes: state.lastTranscript.isEmpty ? null : state.lastTranscript,
        isDemo: isDemo,
      );
      // Persist any selling price filled in while billing a "price pending" item.
      for (final line in state.lines) {
        if (line.productId != null && line.unitPricePaise > 0) {
          await repo.setProductSellingPriceIfUnset(
            line.productId!,
            line.unitPricePaise,
          );
        }
      }
      return result;
    } finally {
      _saving = false;
    }
  }
}

final billDraftControllerProvider =
    NotifierProvider<BillDraftController, BillDraft>(BillDraftController.new);

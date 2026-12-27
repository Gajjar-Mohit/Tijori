import 'package:uuid/uuid.dart';

import '../../../data/database/app_database.dart';
import '../../../features/billing/domain/bill_draft.dart';
import '../stock/product_matcher.dart';
import '../units/units.dart';
import 'voice_command.dart';

/// Outcome of validating a [VoiceCommand] in pure Dart before mutating state.
sealed class ValidationOutcome {
  const ValidationOutcome();
}

final class DraftUpdatedOutcome extends ValidationOutcome {
  const DraftUpdatedOutcome(this.draft, {this.feedback = ''});
  final BillDraft draft;
  final String feedback;
}

final class ConfirmRequestedOutcome extends ValidationOutcome {
  const ConfirmRequestedOutcome();
}

final class RejectRequestedOutcome extends ValidationOutcome {
  const RejectRequestedOutcome();
}

final class ActionCommandOutcome extends ValidationOutcome {
  const ActionCommandOutcome(this.command);
  final VoiceCommand command;
}

final class NeedsClarificationOutcome extends ValidationOutcome {
  const NeedsClarificationOutcome(this.question, {this.draft});
  final String question;
  final BillDraft? draft;
}

/// Validates every [VoiceCommand] strictly in Dart before touching any draft.
///
/// Rules:
/// - Nothing is saved to the DB here.
/// - Unsure item, quantity, or unit -> asks with two choices.
/// - Missing price -> marks row doubtful and asks for price.
class CommandValidator {
  CommandValidator({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  ValidationOutcome apply({
    required VoiceCommand command,
    required BillDraft draft,
    required List<Product> catalog,
  }) {
    return switch (command) {
      CreateBillCommand() => _applyCreateBill(command, draft, catalog),
      EditDraftCommand() => _applyEditDraft(command, draft, catalog),
      ConfirmCommand() =>
        draft.lines.isEmpty
            ? const NeedsClarificationOutcome('No bill items to confirm yet.')
            : draft.hasDoubts
            ? const NeedsClarificationOutcome(
                'Please answer the highlighted question before saving.',
              )
            : const ConfirmRequestedOutcome(),
      RejectCommand() => const RejectRequestedOutcome(),
      UnknownCommand(:final reason) => NeedsClarificationOutcome(reason),
      AddStockCommand() ||
      RecordExpenseCommand() ||
      RecordPaymentCommand() ||
      AddUdhaarCommand() ||
      GetReportCommand() ||
      GetStockCommand() ||
      CreateOrderListCommand() => ActionCommandOutcome(command),
    };
  }

  ValidationOutcome _applyCreateBill(
    CreateBillCommand command,
    BillDraft draft,
    List<Product> catalog,
  ) {
    if (command.items.isEmpty) {
      return const NeedsClarificationOutcome(
        'Could not hear any items. Please repeat.',
      );
    }

    final updatedLines = List<DraftBillLine>.from(draft.lines);
    final questions = <String>[];

    for (final item in command.items) {
      final cleanName = cleanSpokenItemName(item.rawName);
      if (cleanName == null) continue;
      final englishName = translateSpokenItemToEnglish(cleanName);
      List<String> productTerms(Product p) {
        final raw = [
          p.name,
          ...p.aliases.split(',').where((e) => e.trim().isNotEmpty),
        ];
        return [...raw, ...commonScriptAliasesFor(raw)];
      }

      var matches = matchByName<Product>(
        query: cleanName,
        items: catalog,
        termsOf: productTerms,
      );
      if (matches.isEmpty &&
          englishName.toLowerCase() != cleanName.toLowerCase()) {
        matches = matchByName<Product>(
          query: englishName,
          items: catalog,
          termsOf: productTerms,
        );
      }

      // Ambiguous product match (>1 match) -> ask with two choices.
      if (matches.length > 1) {
        final topTwo = matches.take(2).toList();
        final firstUnit = MeasureUnit.fromKey(topTwo.first.unitKey);
        final qty = item.baseQuantity ?? firstUnit.factor;
        final choices = topTwo
            .map(
              (p) => ProductChoice(
                productId: p.id,
                name: p.name,
                unit: MeasureUnit.fromKey(p.unitKey),
                sellingPricePaise: p.sellingPricePaise,
                costPricePaise: p.costPricePaise,
              ),
            )
            .toList();
        updatedLines.add(
          DraftBillLine(
            lineId: _uuid.v4(),
            name: _capitalize(englishName),
            unit: item.unit ?? firstUnit,
            baseQuantity: qty,
            unitPricePaise: 0,
            doubt: DraftDoubt(
              kind: DoubtKind.ambiguousItem,
              question: 'Which ${_capitalize(englishName)}?',
              itemChoices: choices,
            ),
          ),
        );
        questions.add('Which ${_capitalize(englishName)}?');
        continue;
      }

      // Unknown product -> ask for price with inline decimal input (never invent a price!).
      // Store canonical English name in the draft/DB.
      if (matches.isEmpty) {
        final unit = item.unit ?? MeasureUnit.weight;
        final qty = item.baseQuantity ?? unit.factor;
        final suppliedPrice = item.unitPricePaise ?? 0;
        final hasPrice = suppliedPrice > 0;
        final canonicalName = _capitalize(englishName);
        updatedLines.add(
          DraftBillLine(
            lineId: _uuid.v4(),
            productId: null,
            name: canonicalName,
            unit: unit,
            baseQuantity: qty,
            unitPricePaise: suppliedPrice,
            doubt: hasPrice
                ? null
                : const DraftDoubt(
                    kind: DoubtKind.missingPrice,
                    question: 'What is the price?',
                  ),
          ),
        );
        if (!hasPrice) {
          questions.add('What is the price of $canonicalName?');
        }
        continue;
      }

      final product = matches.first;
      // Trust the product's catalog unit when already defined so ASR guesses
      // like "1 pc Aata" or "11 kg Tel" never corrupt the billing unit.
      final unit = MeasureUnit.fromKey(product.unitKey);
      var qty = item.baseQuantity ?? unit.factor;
      if (item.baseQuantity != null && item.unit != null && item.unit != unit) {
        if (item.unit == MeasureUnit.count && unit != MeasureUnit.count) {
          qty = item.baseQuantity! * unit.factor;
        } else if (item.unit != MeasureUnit.count &&
            unit == MeasureUnit.count) {
          final converted = (item.baseQuantity! / item.unit!.factor).round();
          qty = converted > 0 ? converted : 1;
        }
      }

      // Unclear quantity / unit -> ask with two choices.
      if (item.ambiguousQuantityChoices.length >= 2) {
        final firstChoice = item.ambiguousQuantityChoices.first;
        updatedLines.add(
          DraftBillLine(
            lineId: _uuid.v4(),
            productId: product.id,
            name: product.name,
            unit: firstChoice.unit,
            baseQuantity: firstChoice.baseQuantity,
            unitPricePaise: product.sellingPricePaise,
            costPricePaise: product.costPricePaise,
            doubt: DraftDoubt(
              kind: DoubtKind.quantityOrUnit,
              question:
                  '${item.ambiguousQuantityChoices[0].label} or ${item.ambiguousQuantityChoices[1].label}?',
              choices: item.ambiguousQuantityChoices.take(2).toList(),
            ),
          ),
        );
        questions.add(
          '${product.name}: ${item.ambiguousQuantityChoices[0].label} or ${item.ambiguousQuantityChoices[1].label}?',
        );
        continue;
      }

      // Missing selling price in catalog (edge case)
      final rate = item.unitPricePaise ?? product.sellingPricePaise;
      final needsPrice = rate <= 0;

      final existingIndex = updatedLines.indexWhere(
        (l) => l.productId == product.id && !l.hasDoubt,
      );
      if (existingIndex >= 0 && !needsPrice) {
        final existing = updatedLines[existingIndex];
        updatedLines[existingIndex] = existing.copyWith(
          baseQuantity: existing.baseQuantity + qty,
        );
      } else {
        updatedLines.add(
          DraftBillLine(
            lineId: _uuid.v4(),
            productId: product.id,
            name: product.name,
            unit: unit,
            baseQuantity: qty,
            unitPricePaise: rate,
            costPricePaise: product.costPricePaise,
            doubt: needsPrice
                ? const DraftDoubt(
                    kind: DoubtKind.missingPrice,
                    question: 'What is the price?',
                  )
                : null,
          ),
        );
        if (needsPrice) questions.add('What is the price of ${product.name}?');
      }
    }

    final nextDraft = draft.copyWith(
      lines: updatedLines,
      cashReceivedPaise: command.cashReceivedPaise ?? draft.cashReceivedPaise,
      lastTranscript: command.rawTranscript,
    );

    if (questions.isNotEmpty) {
      return NeedsClarificationOutcome(questions.first, draft: nextDraft);
    }
    return DraftUpdatedOutcome(nextDraft, feedback: 'Added to bill draft');
  }

  ValidationOutcome _applyEditDraft(
    EditDraftCommand command,
    BillDraft draft,
    List<Product> catalog,
  ) {
    final targetIdx = draft.lines.indexWhere(
      (l) =>
          normalizeSearchText(l.name) ==
              normalizeSearchText(command.itemName) ||
          normalizeSearchText(l.name)
              .contains(normalizeSearchText(command.itemName)),
    );

    if (targetIdx < 0) {
      return _applyCreateBill(
        CreateBillCommand(
          rawTranscript: command.rawTranscript,
          items: [
            ParsedItemInput(
              rawName: command.itemName,
              baseQuantity: command.baseQuantity,
              unit: command.unit,
              unitPricePaise: command.unitPricePaise,
            ),
          ],
        ),
        draft,
        catalog,
      );
    }

    final lines = List<DraftBillLine>.from(draft.lines);
    if (command.remove) {
      lines.removeAt(targetIdx);
      return DraftUpdatedOutcome(
        draft.copyWith(lines: lines, lastTranscript: command.rawTranscript),
        feedback: 'Removed ${command.itemName}',
      );
    }

    final existing = lines[targetIdx];
    lines[targetIdx] = existing.copyWith(
      baseQuantity: command.baseQuantity ?? existing.baseQuantity,
      unit: command.unit ?? existing.unit,
      unitPricePaise: command.unitPricePaise ?? existing.unitPricePaise,
      clearDoubt:
          (command.unitPricePaise != null && command.unitPricePaise! > 0) ||
          command.baseQuantity != null,
    );
    return DraftUpdatedOutcome(
      draft.copyWith(lines: lines, lastTranscript: command.rawTranscript),
      feedback: 'Updated ${existing.name}',
    );
  }

  String _capitalize(String s) {
    final trimmed = s.trim();
    if (trimmed.isEmpty) return trimmed;
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }
}

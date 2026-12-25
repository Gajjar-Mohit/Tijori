# Tijori Architecture (Part 1)

## Layers
- `lib/app/` — `theme.dart` (DESIGN.md tokens), `router.dart` (`go_router`), `scaffold_shell.dart` (bottom bar + centre Voice Dial), `app_providers.dart`.
- `lib/core/money/` — Integer paise math, Indian grouping (`₹1,23,456`), single rounding rule (**half-up** / half away from zero).
- `lib/core/units/` — Integer grams / mL / pieces, display formatting, fuzzy name matching.
- `lib/core/voice/` — **The Voice Seam**:
  - `SpeechToText`: `start`, `stop`, `transcripts` stream (`Partial`, `Final`, `SpeechErrorEvent`).
  - `IntentParser`: `(transcript, currentDraft)` → sealed `VoiceCommand`.
  - `TextToSpeech`: `speak`, `stop`.
  - `BillPhotoReader`: supplier bill photo → draft stock rows.
  - `CommandValidator`: pure Dart validation before mutating any draft; asks with two choices when unsure and asks for price when missing.
  - `fake_voice_services.dart`: deterministic Part 1 fakes + debug scenarios (`Demo`).
  - `voice_providers.dart`: **Only file Part 2 swaps** to plug in Sarvam AI (`lib/data/sarvam/`).
- `lib/data/` — Drift SQLite schema (`app_database.dart`), resettable demo seed (`seed_data.dart`), transactional repository (`shop_repository.dart`).
- `lib/features/` — `billing`, `voice`, `stock`, `khata`, `expenses`, `hisaab`, `onboarding`, `settings`.
- `lib/shared/widgets/` — `VoiceDial`, `BillRow`, `DoubtfulRow`, `TijoriLogo`, `DemoBadge`, `AmountText`.

## Data Guarantees
- Bills, stock changes, and khata udhaar updates execute in **one SQLite transaction**.
- `bills.idempotencyKey` (UNIQUE) + `_saving` guard prevent duplicate saves on double tap/retry.
- `bill_items` snapshot selling price and cost price at time of sale.
- Corrections create a **reversal bill** (`status = 'reversal'`), restoring stock and udhaar rather than deleting records.
- Profit is labeled **Estimated profit** whenever any cost price snapshot is missing.

## If X breaks, look in Y
| Symptom | Look in |
|---|---|
| Wrong rupee total or rounding | `lib/core/money/money.dart`, `lib/core/units/units.dart` |
| Duplicate bill / stock double-deduct | `lib/data/repositories/shop_repository.dart` (`saveBill`) |
| Voice command ignored or wrong doubt | `lib/core/voice/fake_voice_services.dart`, `lib/core/voice/command_validator.dart` |
| Swapping in Sarvam AI (Part 2) | `lib/data/sarvam/` + `lib/core/voice/voice_providers.dart` |
| Colours / spacing mismatch | `lib/app/theme.dart` vs `DESIGN.md` |
| Navigation or deep link issue | `lib/app/router.dart`, `lib/app/scaffold_shell.dart` |
| WhatsApp share / PDF print issue | `lib/core/share/bill_receipt.dart` |

# Tijori Architecture

Offline-first voice-enabled kirana billing app built with Flutter `3.50.4`, Riverpod 3, GoRouter, Drift (SQLite schema v3), and optional Supabase sync (Part 2A).

## Layers
- `lib/app/` — `TijoriApp` (lifecycle sync on resume), `router.dart` (`StatefulShellRoute` + GoRouter), `scaffold_shell.dart` (compact centered Voice Dial bottom bar), `theme.dart` (`DESIGN.md` tokens + Indic fonts), `app_providers.dart`.
- `lib/core/` — `money/` (integer paise, half-up rounding, Indian grouping), `units/` (g/mL/pc, fuzzy `matchByName`), `config/` (`SupabaseConfig` via `--dart-define`, `SecureSessionStorage` via `flutter_secure_storage`), `l10n/` (13 Indian scripts + `CatalogLocalizer`), `share/` (`share_plus` + `pdf` + `printing`), `voice/` (interfaces, fakes, and `voice_providers.dart` swapping in Sarvam AI when key is configured).
- `lib/data/sarvam/` — `SarvamKeyStorage` (secure storage only; never logged/synced/committed) and `SarvamSpeechToText` (`POST https://api.sarvam.ai/speech-to-text`, `saaras:v4`, `mode=translit`, 16 kHz mono WAV via `record`, 25 s cap, immediate temp-file cleanup).
- `lib/data/database/` — Drift v3 schema with UUID PKs, `idempotencyKey`, UTC `updatedAt`, nullable `deletedAt` soft deletes, append-only `stock_movements` & `khata_entries`, `outbox`, `sync_cursors`, and lossless v2→v3 upgrade (`_migrateV2ToV3`).
- `lib/data/repositories/shop_repository.dart` — store-scoped atomic SQLite transactions; every non-demo mutation appends its `outbox` row inside the **same transaction**.
- `lib/data/sync/` — `SyncService` (FIFO outbox pusher + cursor-paged `(updated_at, id)` puller; zero polling/Realtime) and `BackupExporter` (JSON & CSV via `share_plus`).
- `lib/features/` — `billing/`, `stock/`, `khata/`, `expenses/`, `hisaab/`, `onboarding/` (`AuthController` Email OTP), `profile/`, `settings/`, `voice/`.

## Part 2A Data, Security & Sync Decisions
- **Run with cloud sync:**
  ```sh
  flutter run --dart-define-from-file=.env.local
  ```
  Required keys: `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` (or `SUPABASE_ANON_KEY`). For local runs without flags, copy `lib/core/config/local_keys.example.dart` to `lib/core/config/local_keys.dart` (gitignored). Never bundle `.env` in APK assets, never commit keys, and never use `service_role` on the client. Omitting keys runs safely in offline-only mode.
- **Auth:** Supabase **Email OTP** (`signInWithOtp` / `verifyOTP(type: OtpType.email)`). Tokens are stored in `flutter_secure_storage` (Android Keystore / iOS Keychain). No hard-coded OTPs in release builds. Sign-out wipes local user-scoped tables so accounts never mix.
- **Supabase RLS & Atomic RPCs (`supabase/migrations/0001_initial_schema.sql`):**
  - RLS enabled on every table (`to authenticated`, zero `anon` access). Composite FKs `(store_id, id)` prevent cross-store references.
  - Derived views (`product_stock_balances`, `customer_balances`) use `security_invoker = true`.
  - Append-only ledger tables (`bills`, `bill_items`, `stock_entries`, `stock_entry_items`, `stock_movements`, `khata_entries`) revoke direct `INSERT`/`UPDATE`/`DELETE` from `authenticated`. Writes go strictly through 5 `SECURITY DEFINER` RPCs (`upsert_bill_atomic`, `reverse_bill_atomic`, `save_stock_entry_atomic`, `record_khata_entry_atomic`, `record_stock_movement_atomic`), each using `set search_path = ''`, explicit `auth.uid()` + `stores.owner_id = auth.uid()` checks, and `revoke execute from public, anon`. (Supabase security advisor emits expected `WARN 0029` for these 5 intentional RPCs.)
- **Conflict Rules:**
  - Editable masters (`stores`, `products`, `customers`, `expenses`): last-write-wins by UTC `updated_at` (server wins ties).
  - Append-only ledgers (`bills`, `bill_items`, `stock_entries`, `stock_entry_items`, `stock_movements`, `khata_entries`): union via insert-or-ignore by PK / `idempotency_key` (history is never overwritten).
  - After pulls, `recomputeBalancesFromLedgers()` updates cached `products.stockBaseQty` and `customers.balanceDuePaise` from `SUM(...)`.
- **Outbox & Free-Tier Guardrails:** FIFO push of up to 100 items, cursor-paged pulls of 200 rows selecting explicit columns only, synced outbox rows pruned after 7 days, no background polling or Realtime subscriptions. Paused projects (`503`) / storage limits (`53100`/`53200`) preserve all local data and surface a friendly message in Settings.
- **Local DB Encryption Trade-off:** SQLCipher local encryption is deferred in Part 2A to keep builds simple and fast across Android emulators/tests. Supabase tokens *are* encrypted at rest in Keystore/Keychain via `flutter_secure_storage`; local SQLite relies on Android app sandbox isolation. Add SQLCipher in a future hardening pass if devices are shared/rooted.
- **Audit Notes:** `AuthScreen` fake OTP `4821` replaced with real Email OTP. `OrderListScreen` remains an intentional in-memory WhatsApp message builder seeded from live low-stock products.

## If Something Breaks, Look Here
- Bills / stock totals don't match → `lib/data/repositories/shop_repository.dart` (`saveBill`, `reverseBill`, `recomputeBalancesFromLedgers`) & `supabase/migrations/0001_initial_schema.sql`.
- Sync stuck or showing errors → `lib/data/sync/sync_service.dart` (`outbox` table `lastError`, `retryCount`) and Settings → **Cloud backup & sync**.
- Email OTP / sign-out / account mixing → `lib/features/onboarding/application/auth_controller.dart` and `lib/core/config/secure_session_storage.dart`.
- Local migration crash → `lib/data/database/app_database.dart` (`_migrateV2ToV3`) and `test/migration_v3_test.dart`.
- Supabase keys ignored or refused → `lib/core/config/supabase_config.dart` (`--dart-define-from-file`).

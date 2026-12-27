# Tijori

Offline-first, voice-powered billing, stock, and khata app for Indian kirana and retail shops. Built with Flutter, Drift (SQLite), Supabase, and Sarvam AI.

## What It Does
- **Voice Billing:** Speak orders in code-mixed Hindi, Gujarati, or English to build itemized bills, resolve doubtful quantities or missing prices before saving, and calculate exact change in integer paise.
- **Offline-First Multi-Store Data:** All bills, stock movements, supplier restocks, expenses, and customer khata ledgers save atomically to local SQLite first, then sync to Supabase via a transactional outbox when online.
- **Receipts & Sharing:** Share bills, khata reminders, and supplier order lists on WhatsApp, print thermal PDF receipts, and export full JSON backups or CSV bill logs.
- **Multilingual UI:** Supports 13 Indian languages offline via Flutter localization (`en`, `hi`, and `gu` fully translated; `mr`, `bn`, `ta`, `te`, `kn`, `ml`, `pa`, `or`, `as`, and `ur` RTL loaded with fallback for newer strings).

## Sarvam AI Integration
- **Saaras v4 (`saaras:v4`)** — Live realtime WebSocket streaming Speech-to-Text with client-side VAD silence gating (`lib/data/sarvam/sarvam_stt_service.dart`, `lib/core/voice/sarvam_vad_gate.dart`).
- **Sarvam 105B (`sarvam-105b-conversations`)** — One voice brain for billing, udhaar, payments, expenses, stock and questions, using tool calls. The app validates them, does all arithmetic and asks for a tap before money or stock changes (`lib/core/voice/shop_agent.dart`, `lib/data/sarvam/sarvam_shop_agent.dart`). Product and customer names are sent with each request.
- **Bulbul v4 Flash (`bulbul:v4-flash`)** — Spoken daily summary playback built from deterministic templates (zero LLM tokens) with SHA-256 on-device audio caching (`lib/data/sarvam/sarvam_summary_speaker.dart`, `lib/core/hisaab/day_report.dart`).
- **Document AI Extract (`/doc-ai/v1/job/extract`)** — Supplier bill, handwritten mixed-script parchi, PDF, and Word (`.docx`) stock extraction with review screen and free on-device Excel (`.xlsx`) / CSV import (`lib/data/sarvam/sarvam_document_reader.dart`, `lib/core/stock/table_import.dart`).
- All model outputs pass through validation or shopkeeper review before touching any database state. Arithmetic and pricing stay strictly in local integer code.

## Setup

### Prerequisites
- Flutter `3.50+` (Dart `3.14+`)
- Android device/emulator (or desktop target)
- Optional: a [Supabase](https://supabase.com) project and a [Sarvam AI](https://dashboard.sarvam.ai) API subscription key

### 1. Install dependencies
```sh
git clone https://github.com/Gajjar-Mohit/Tijori.git
cd Tijori
flutter pub get
```

### 2. Configure keys (optional for offline demo mode)
No API keys are committed to this repository.

**Option A — `--dart-define-from-file` (recommended):**
```sh
cp .env.example .env
# Fill in SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY (never use service_role)
flutter run --dart-define-from-file=.env
```

**Option B — gitignored local Dart file:**
```sh
cp lib/core/config/local_keys.example.dart lib/core/config/local_keys.dart
# Fill in your values locally (gitignored)
flutter run
```

For **Sarvam AI voice**, enter your API subscription key inside the app under **Profile → Settings → Sarvam AI (Saaras v4)**. It is stored strictly in platform secure storage (`flutter_secure_storage`) and never synced or logged.

### 3. Database setup (Supabase)
Apply `supabase/migrations/0001_initial_schema.sql` to your Postgres 17 Supabase project to create multi-store tables, RLS policies, derived views, and atomic ledger RPCs. The app uses **Email + Password** auth (turn off **Confirm email** in Supabase Auth settings if you want instant sign-up without email verification links).

### 4. Build & Verify
```sh
flutter analyze
flutter test
flutter build apk --debug --dart-define-from-file=.env
```

See [ARCHITECTURE.md](ARCHITECTURE.md) for schema, sync conflict rules, security decisions, and debugging pointers.

# Tijori

Offline-first, voice-powered billing, stock, and khata app for Indian kirana and retail shops. Built with Flutter, Drift (SQLite), Supabase, and Sarvam AI.


- **Try Cloud Sync:** Open the app, switch to the **Sign up** tab, and create your own account using **Email + Password**.
- **Try Without Signing Up:** Tap **Continue offline (demo)** on the Sign In screen to explore a seeded demo store locally on your device.
- **Reviewer / Judge Test Account:** If you need a pre-seeded cloud test account, ask the repository owner directly (credentials are intentionally excluded from git).
- **Voice AI Setup:** Add your own [Sarvam AI](https://dashboard.sarvam.ai) subscription key inside **Profile → Settings → Sarvam AI (Saaras v4)**. It is stored strictly in platform secure storage (`flutter_secure_storage`).

> **Note on APK builds:** Pre-built binaries are not committed to this public repository because local builds can embed development config. Build your own APK cleanly using the [Setup](#setup) commands below.

---

## Core Capabilities
- **Unified Voice Billing & Shop Assistant:** Speak naturally in Hindi, Gujarati, English, or mixed Indian languages. The app translates spoken product/expense names to canonical English for the database, resolves ambiguous quantities or missing prices before saving, and asks for a tap before modifying money or stock.
- **Exact Money & Append-Only Ledgers:** All prices and totals are stored as integer paise; weights/volumes are integer `g` / `mL` / `pc`. Corrections create reversal entries instead of mutating or deleting history.
- **Offline-First Multi-Store Sync:** Every write commits atomically to local SQLite (`drift`) with a transactional outbox and syncs to Supabase when online. Multiple stores per owner (Kirana, Stationery, General, Medical) stay strictly isolated.
- **Smart Stock Intake:** Scan printed supplier bills, handwritten mixed-script parchis, PDFs, or Word (`.docx`) files via Sarvam Document AI Extract, or import Excel (`.xlsx`) / CSV files directly on-device for free — all flowing into one review screen with **Confirm all** and pending-price support.
- **Full Offline Multilingual UI & Data:** 13 Indian languages (`en`, `hi`, `gu`, `mr`, `bn`, `ta`, `te`, `kn`, `ml`, `pa`, `or`, `as`, `ur` RTL) with 100% ARB key parity and instant offline Latin → Indic script transliteration for user-entered store, customer, product, and note text (zero AI/network translation calls).
- **Receipts, Sharing & Backups:** Share bills, udhaar reminders, and WhatsApp supplier order lists, print thermal PDF receipts, and export full JSON backups or CSV bill logs.

---

## How to Use Tijori (Step-by-Step)

1. **Choose language & complete onboarding** → Pick any of the 13 supported Indian languages on Slide 1; the entire UI and displayed shop data switch immediately.
2. **Sign in or go offline** → Use Email + Password (Sign up / Sign in) for Supabase cloud sync, or tap **Continue offline (demo)**.
3. **Create or select a store** → Name your store, pick its type (`Kirana`, `Stationery`, `General`, `Medical`), optionally add starter items, and add extra stores anytime from **Profile**.
4. **Create a bill by voice or manually** → Tap the center **Voice Dial** (or **Create bill**) and speak items (e.g., *"2 kilo cheeni, 1 litre tel"* or *"tran kilo marchu"*). Resolve any highlighted price/quantity prompt, tap **Stop**, review, pick **Cash / UPI / Udhaar**, and tap **Yes, save bill**.
5. **Ask your shop anything by mic** → From the same listening screen, ask:
   - Udhaar balances: *"Kitne ka udhaar baaki hai?"* or *"Suresh ka kitna baaki hai?"*
   - Stock levels: *"Cheeni kitni bachi hai?"*
   - Spoken summary: *"Aaj ka hisaab"* (plays cached Bulbul v4 Flash audio; ₹0 on replay until data changes)
   - Period & multi-store reports: *"Is hafte sabse zyada kya bika?"* or *"Sab dukaano ka hisaab"*
   - Direct actions: *"Ramesh 500 udhaar"*, *"Suresh ne 300 diye"*, *"Chai expense 50"*, *"10 kilo chawal aaya 400 ka"* (always shows a confirm card before saving!)
6. **Restock quickly** → Open **Stock → Add new stock** to snap a supplier bill/parchi or import PDF/DOCX/XLSX/CSV, review/split compound lines, and tap **Confirm all**.
7. **Track customer credit & daily profit** → Use **Khata** to record udhaar/payments and send WhatsApp reminders, and **Hisaab** to inspect cash/UPI/udhaar splits, expenses, and estimated profit.

---

## Screen-by-Screen Guide (Stitch Designs)

### Onboarding, Authentication & Store Setup
| Onboarding | Sign In & Register | Store Setup & Switcher |
| :---: | :---: | :---: |
| <img src="docs/screenshots/first-run.webp" width="230" alt="Onboarding"> | <img src="docs/screenshots/auth.webp" width="230" alt="Auth"> | <img src="docs/screenshots/shop-setup.webp" width="230" alt="Store Setup"> |
| 3-slide welcome carousel with offline **13-language picker** on Slide 1. | Email + Password sign in / sign up with confirm password, forgot password, and offline demo entry. | Create one or more stores (`Kirana`, `Stationery`, `General`, `Medical`) and switch active store scope. |

### Counter & Voice Billing Flow
| Counter (Home) | Listening (Voice Brain) | Confirm Bill |
| :---: | :---: | :---: |
| <img src="docs/screenshots/counter.webp" width="230" alt="Counter"> | <img src="docs/screenshots/listening.webp" width="230" alt="Listening"> | <img src="docs/screenshots/confirm.webp" width="230" alt="Confirm Bill"> |
| Shows active store, today's sales, draft bill banner, big **Voice Dial**, manual entry link, and quick actions (**Create bill**, **Add new stock**, **Today's bills**). | Live `saaras:v4` streaming ASR + `sarvam-105b` tool-call brain. Handles bills, udhaar, expenses, stock, reports, `"Which customer?"` popups, and pauses mic when waiting or after repeated unrecognized chatter to save credits. | Review every line item, resolve missing prices inline (saved back to catalog automatically), remove rows with `×`, pick **Cash / UPI / Udhaar**, and compute exact change. |

| Saved Bill & Share | Today's Bills |
| :---: | :---: |
| <img src="docs/screenshots/saved.webp" width="230" alt="Saved Bill"> | <img src="docs/screenshots/bills-list.webp" width="230" alt="Bills List"> |
| Confirmation view with WhatsApp receipt share, thermal PDF print, and instant return to counter. | Search/filter all bills by payment mode, edit lines with decimal quantities/rates, or reverse bills atomically (restoring stock & khata). |

### Stock & Restocking
| Stock Inventory | New Stock (Scan / Import) | Supplier Order List |
| :---: | :---: | :---: |
| <img src="docs/screenshots/stock.webp" width="230" alt="Stock"> | <img src="docs/screenshots/new-stock.webp" width="230" alt="New Stock"> | <img src="docs/screenshots/order-list.webp" width="230" alt="Order List"> |
| All items with live ledger-derived quantities (`SUM(stock_movements)`), low-stock alerts, search, and manual add/adjust/delete. | Photo/parchi scan (`basic` ₹1/pg or `advanced` ₹2.50/pg), PDF/Word Extract, and free on-device Excel/CSV import with column picker, compound-line split, alias learning, and **Confirm all**. | Auto-populated from low-stock items (plus voice-dictated orders) with quantity steppers, manual add, WhatsApp share, and quick return to Home. |

### Khata, Hisaab & Profile
| Khata (Udhaar Overview) | Customer Ledger | Hisaab (Daily Summary) | Profile & Stores |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/khata.webp" width="200" alt="Khata"> | <img src="docs/screenshots/khata-detail.webp" width="200" alt="Customer Ledger"> | <img src="docs/screenshots/hisaab.webp" width="200" alt="Hisaab"> | <img src="docs/screenshots/profile.webp" width="200" alt="Profile"> |
| Total due across customers, quick payment recording, and WhatsApp reminder buttons. | Per-customer running balance, full history of bills/payments/reversals, and add credit/payment controls. | Today-only sales split (Cash/UPI/Udhaar), expenses, estimated profit, low-stock alerts, and cached **Bulbul v4 Flash** audio summary. | Active store switcher, add new store, language picker, Settings (Sarvam key, cloud backup & sync, JSON/CSV export), and sign out with unsynced-data warning. |

---

## Sarvam AI Integration
- **Saaras v4 (`saaras:v4`)** — Live realtime WebSocket streaming Speech-to-Text with client-side VAD silence gating (`lib/data/sarvam/sarvam_stt_service.dart`, `lib/core/voice/sarvam_vad_gate.dart`).
- **Sarvam 105B (`sarvam-105b-conversations`)** — Unified voice brain using typed tool calls for billing, edits, udhaar, payments, expenses, stock, order lists, today's summary, and period/multi-store reports (`lib/core/voice/shop_agent.dart`, `lib/data/sarvam/sarvam_shop_agent.dart`). Product and customer names are sent with each request; spoken non-English names are translated to canonical English before matching or saving.
- **Bulbul v4 Flash (`bulbul:v4-flash`)** — Warm conversational spoken daily summary generated from deterministic templates (zero LLM tokens) with persistent multi-language audio caching (`lib/data/sarvam/sarvam_summary_speaker.dart`, `lib/core/hisaab/day_report.dart`).
- **Document AI Extract (`/doc-ai/v1/job/extract`)** — Printed bill, handwritten mixed-script parchi, PDF, and Word (`.docx`) extraction with human review before saving (`lib/data/sarvam/sarvam_document_reader.dart`, `lib/core/stock/table_import.dart`).
- Every model output is validated in Dart or confirmed by the shopkeeper before writing to the database. All arithmetic stays in local integer code.

---

## Setup

### Prerequisites
- Flutter `3.50+` (Dart `3.14+`)
- Android device/emulator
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

For **Sarvam AI voice**, enter your API subscription key inside the app under **Profile → Settings → Sarvam AI (Saaras v4)**.

### 3. Database setup (Supabase)
Apply migrations in order on your Postgres 17 Supabase project:
1. `supabase/migrations/0001_initial_schema.sql`
2. `supabase/migrations/0002_allow_pending_selling_price.sql`

The app uses **Email + Password** authentication (turn off **Confirm email** in Supabase Auth settings if you want instant sign-up without email verification links).

### 4. Verify & Build
```sh
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --release --dart-define-from-file=.env
```

See [ARCHITECTURE.md](ARCHITECTURE.md) for schema, sync conflict rules, security decisions, and debugging pointers.

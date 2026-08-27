<div align="center">

# City Mobile

### Premium Mobile Shop Manager — Repair · Payment · Recharge · Analytics

A single-owner, ₹2 Crore-grade mobile repair &amp; recharge business manager built with **Flutter (Android)**. Track customers, repair orders, device records, repair status, payments, pending balances, service history, recharge transactions, and generate rich reports &amp; exports — all fully offline-first, with an optional cloud backend.

[![Flutter](https://img.shields.io/badge/Flutter-3.32.7-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Release](https://img.shields.io/github/v/release/sabynextdoor/City-Mobile--Customer-Management-App?color=14B8A6&label=release)](https://github.com/sabynextdoor/City-Mobile--Customer-Management-App/releases)
[![Downloads](https://img.shields.io/github/downloads/sabynextdoor/City-Mobile--Customer-Management-App/total?color=4F46E5)](https://github.com/sabynextdoor/City-Mobile--Customer-Management-App/releases)
[![Dart](https://img.shields.io/badge/Dart-3.8-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)](https://www.android.com)
[![License](https://img.shields.io/badge/License-Proprietary-4F46E5)](#license)
[![PRs](https://img.shields.io/badge/PRs-welcome-14B8A6)](#contributing)

[**⬇️ Download APK**](#-download--install) · [**Features**](#-features) · [**Screenshots**](#-screenshots) · [**Getting Started**](#-getting-started) · [**Documentation**](#-documentation) · [**License**](#license)

---

<p align="center">
  <img src="screenshots/hero.png" alt="City Mobile — Premium Mobile Shop Manager">
  <img width="1568" height="1003" alt="Image" src="https://github.com/user-attachments/assets/aee58534-4874-421b-b578-2dbb8ae63ba3" />
</p>

---

</div>

## ✨ Why City Mobile?

Running a mobile shop from notebooks and loose chits loses money. **City Mobile** gives you a single source of truth — a premium, beautifully-animated Android app that tracks every customer, every repair, and every rupee, so nothing slips through the cracks.

- **₹2 Crore-grade** — designed for serious, high-volume shops scaling up
- **Offline-first** — works anywhere, no internet needed
- **Premium branding** — custom symbol-only "Pulse Skyline" logo, deep indigo → violet gradient, Manrope + Inter typography, buttery 60–120 FPS motion
- **Your data, your rules** — full ownership, local SQLite store, optional self-hosted sync

---

## 🚀 Download & Install

> **Android APK / AAB** — side-load on any device running Android 7.0+.

| Package | Version | Size | Download |
|---------|---------|------|----------|
| **APK** (direct install) | 1.0.0 | ~24 MB | [**⬇️ app-release.apk**](https://github.com/sabynextdoor/City-Mobile--Customer-Management-App/releases/latest/download/app-release.apk) |
| **AAB** (Play Store bundle) | 1.0.0 | ~41 MB | [**⬇️ app-release.aab**](https://github.com/sabynextdoor/City-Mobile--Customer-Management-App/releases/latest/download/app-release.aab) |

📦 See [**Releases**](https://github.com/sabynextdoor/City-Mobile--Customer-Management-App/releases) for all versions & changelogs.

**Install steps**
1. Tap the **app-release.apk** link above.
2. Open the downloaded `.apk` on your phone.
3. If prompted, allow **"Install unknown apps"** for your file browser.
4. Launch **City Mobile**. *(Play Protect may warn about an unsigned/unpublished app — tap "Install anyway".)*

> For a Play-Store-grade, fully-signed build for mass distribution, see [DISTRIBUTION.md](DISTRIBUTION.md).

---

## 📸 Screenshots

> *Conceptual mockups of the premium UI. Replace with real device captures for maximum impact.*

<div align="center">

| | | |
|---|---|---|
| <img src="screenshots/splash.png" width="200" alt="Splash"> | <img src="screenshots/onboarding.png" width="200" alt="Onboarding"> | <img src="screenshots/dashboard.png" width="200" alt="Dashboard"> |
| **Splash** | **Onboarding** | **Dashboard** |
| <img src="screenshots/customers.png" width="200" alt="Customers"> | <img src="screenshots/search.png" width="200" alt="Search"> | <img src="screenshots/repair-detail.png" width="200" alt="Repair detail"> |
| **Customers** | **Global Search** | **Repair Detail** |
| <img src="screenshots/recharge.png" width="200" alt="Recharge"> | <img src="screenshots/reports.png" width="200" alt="Reports"> | <img src="screenshots/settings.png" width="200" alt="Settings"> |
| **Recharge** | **Reports & Analytics** | **Settings** |

</div>

---

## 🧩 Features

**Business Management**
- **Onboarding** — guided first-run shop profile setup
- **Customers** — add / edit / delete, search, per-customer stats (repairs, revenue, outstanding)

**Repairs & Service**
- **Repair orders** — device records, service history, repair codes `CM-YYYY-XXXXX`
- **Status workflow** — Received → Diagnosing → Waiting for Parts → Repairing → Testing → Ready for Pickup → Delivered (→ Cancelled)
- **Delays** — past expected date + not delivered = flagged delayed

**Money**
- **Payments** — add-payment bottom sheet with before/after balance preview, Cash/UPI/Card/Bank Transfer/Credit, partial & paid tracking
- **Balance engine** — balance = total cost − total paid; pending balance warns on dashboard & detail

**Recharge**
- **Providers** — Jio / Airtel / Vi / BSNL / Other
- **Types** — Prepaid / Postpaid / Data / Talktime / Subscription
- **Status** — Success / Pending / Failed / Refunded, with transactions & revenue

**Dashboard & Insight**
- Live stat grid (customers, active repairs, completed, revenue)
- Pending-payments & ready-for-pickup alerts
- Quick actions — Repair / Customer / Recharge
- **Global Search** — debounced across customers, repairs, and recharges

**Reports & Exports**
- Monthly / yearly revenue and outstanding analytics
- CSV / JSON exports + PDF invoice & business summary report
- Share via system sheet

**Premium Experience**
- Custom "Pulse Skyline" symbol-only logo & launcher icon
- Splash animation, staggered list entrances, press micro-interactions, count-up stats
- Deep Indigo (#4F46E5) → Violet (#7C3AED) gradient, Teal (#14B8A6) accents
- Light & dark themes, Manrope + Inter typography with tabular figures

---

## 🛠 Tech Stack

| Layer | Tech |
|-------|------|
| **Mobile** | Flutter 3.32.7 · Dart ^3.8.1 · Material 3 · Provider |
| **Local DB** | SQLite (sqflite) — schema **v4** |
| **PDF / Share** | pdf + printing · share_plus |
| **Fonts** | google_fonts |
| **Backend (optional)** | Node.js · Express · Prisma · PostgreSQL · Zod |

---

## 📋 Project Structure

```
citymobile/
├── flutter_app/            # Flutter Android app (primary)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── brand/          # city_mark_painter, city_badge (symbol-only logo)
│   │   ├── motion/         # easing + premium widgets (PressableScale, ButtonSpinner, SuccessCheck, StaggerIn)
│   │   ├── models/         # customer, service_record, recharge, shop_settings
│   │   ├── providers/      # app_provider.dart (state)
│   │   ├── services/       # database_service, pdf_service, export_service
│   │   ├── screens/        # splash, onboarding, home, dashboard, customers, customer_detail,
│   │   │                   #   service_records, service_detail, new_service, recharge, reports, search, settings
│   │   ├── theme/          # app_colors, app_theme
│   │   ├── utils/          # formatters
│   │   └── widgets/        # status_chip, stat_card, empty_state, skeleton_loader, premium_states
│   └── build/app/outputs/flutter-apk/app-release.apk  # prebuilt release APK
├── server/                 # optional Node.js + PostgreSQL backend
│   ├── prisma/             # schema.prisma, seed.js
│   └── src/                # controllers, routes, services, middleware, utils
├── CHANGELOG.md            # version history
└── LICENSE                 # proprietary license
```

---

## 🏁 Getting Started

### Requirements

- **Flutter SDK** (3.32.x) — [install guide](https://docs.flutter.dev/get-started/install)
- **JDK 17** + **Android Studio** (Android SDK)
- An Android device / emulator (or none, to just build an APK)

### Clone & build

```bash
git clone https://github.com/sabynextdoor/City-Mobile--Customer-Management-App.git
cd City-Mobile--Customer-Management-App/flutter_app

flutter pub get
flutter build apk --release
```

Output: `flutter_app/build/app/outputs/flutter-apk/app-release.apk`

> **Tip:** the AGP 8.1.4 deprecation warning is non-fatal. If your Flutter version rejects the Gradle plugin, add `--android-skip-build-dependency-validation`.

### Run on a device / emulator

```bash
flutter pub get
flutter run
```

---

## ☁️ Optional Backend

The app is fully offline with SQLite. The backend adds cloud sync / analytics.

```bash
cd server
cp .env.example .env        # set DATABASE_URL + PORT
npm install
npm run setup               # prisma generate + migrate + seed
npm run dev                 # http://localhost:4000
```

**Core API** (envelope `{ success, message, data / errors }`)

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/health` | health check |
| GET/PUT | `/api/settings` | shop settings |
| GET/POST | `/api/customers` · `/api/customers/:id` (PUT/DELETE) | customer CRUD |
| GET | `/api/customers/:id/{repairs,payments,recharges}` | customer sub-resources |
| GET/POST/PATCH/DELETE | `/api/repairs…` | repairs + status history |
| GET/POST/PUT/DELETE | `/api/payments…` · `/api/recharges…` | money & recharge |
| GET | `/api/search?q=` | global search |
| GET | `/api/dashboard/summary` | business summary |
| GET | `/api/export/…` | JSON backups & per-domain exports |

**Database**: `customers`, `repair_orders`, `payments`, `recharge_transactions`, `repair_status_history`, `shop_settings` — see [`server/prisma/schema.prisma`](server/prisma/schema.prisma).

---

## 📖 Documentation

- [**CHANGELOG.md**](CHANGELOG.md) — version history & changelog
- [**DISTRIBUTION.md**](DISTRIBUTION.md) — signed / Play-Store distribution guide
- [**LICENSE**](LICENSE) — usage terms

---

## 💡 Business Rules

- **Balance** = total cost − total paid; pending balance warns
- **Status chain**: Received → Diagnosing → Waiting for Parts → Repairing → Testing → Ready for Pickup → Delivered (→ Cancelled)
- **Delivered** sets delivery date; past expected date + not delivered = **delayed**

---

## 🧰 Troubleshooting

| Problem | Fix |
|---------|-----|
| AGP validation fails on build | `flutter build apk --release --android-skip-build-dependency-validation` |
| JDK not found | Set `JAVA_HOME` to JDK 17 |
| Reset all data | Settings → **Delete All Data** |
| First-run onboarding loops | Ensure owner name + phone are saved |

---

## 🤝 Contributing

PRs, issues, and feature requests are welcome. Before submitting:

- Open an **issue** for new features / bugs first
- Keep the premium visual standard (see brand palette above)
- Follow the existing code conventions & run `flutter analyze` before pushing

---

## ⚖️ License

**City Mobile** is proprietary commercial software. All rights reserved © 2026 **Saby** — see the [LICENSE](LICENSE) file for terms. This is **not** open source; redistribution, resale, or reverse engineering is prohibited without written permission.

---

<div align="center">

Made with 💜 — **City Mobile** · A premium product by **Saby**

</div>

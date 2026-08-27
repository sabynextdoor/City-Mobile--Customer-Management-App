# CITY MOBILE — Premium Mobile Shop Manager

A single-owner, ₹2 Crore-grade mobile repair & recharge business manager built with **Flutter (Android)** and an optional **Node.js + Express + PostgreSQL** backend.

## Features

- **Premium branded UI** — Deep Indigo → Violet gradient, Material 3, Manrope + Inter fonts, light/dark themes, animated splash, 60–120 FPS smooth motion, symbol-only "Pulse Skyline" logo (no letters/CM monogram), custom launcher icon
- **First-run onboarding** — guided shop profile setup
- **Customers** — add/edit/delete, search, per-customer stats (repairs, revenue, outstanding)
- **Repair orders** — new service, status workflow, repair codes `CM-YYYY-XXXXX`, status timeline, device records, service history
- **Payments** — add-payment bottom sheet with balance preview, partial/paid tracking, balance = cost − paid
- **Recharge** — providers (Jio/Airtel/Vi/BSNL/Other), types (Prepaid/Postpaid/Data/Talktime/Subscription), status (Success/Pending/Failed/Refunded), transactions & revenue
- **Dashboard** — live stat grid, pending-balance + ready-for-pickup alerts, quick actions (Repair / Customer / Recharge), recent repairs
- **Global Search** — debounced search across customers, repairs, and recharges
- **Reports & Analytics** — monthly/yearly revenue, outstanding, export
- **Exports** — CSV, JSON, PDF invoice, PDF business summary report, share via system sheet
- **Offline-first** — local SQLite (v4 schema) as primary store
- **Optional cloud backend** — sync-ready REST API

## Stack

| Layer | Tech |
|-------|------|
| Mobile | Flutter 3.32.7, Dart ^3.8.1, Material 3, Provider |
| Local DB | SQLite (sqflite) |
| PDF | pdf + printing |
| Share | share_plus |
| Backend | Node.js, Express, Prisma, PostgreSQL, Zod |

## Project structure

```
citymobile/
├── flutter_app/            # Flutter Android app (primary)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── brand/           # city_mark_painter, city_badge (symbol-only logo)
│   │   ├── motion/          # motion (easing), premium_widgets (PressableScale, ButtonSpinner, SuccessCheck, StaggerIn)
│   │   ├── models/          # customer, service_record, recharge, shop_settings
│   │   ├── providers/       # app_provider.dart (state)
│   │   ├── services/        # database_service, pdf_service, export_service
│   │   ├── screens/         # splash, onboarding, home, dashboard, customers,
│   │   │                   #   customer_detail, service_records, service_detail,
│   │   │                   #   new_service, recharge, reports, search, settings
│   │   ├── theme/           # app_colors, app_theme
│   │   ├── utils/           # formatters
│   │   └── widgets/         # status_chip, stat_card, empty_state, skeleton_loader, premium_states
│   └── build/app/outputs/flutter-apk/app-release.apk
└── server/                 # optional backend
    ├── prisma/             # schema.prisma, seed.js
    └── src/                # controllers, routes, services, middleware, utils
```

## Requirements (for building the app)

- **Flutter SDK** (tested on 3.32.7 / Dart 3.8) — follow the [install guide](https://docs.flutter.dev/get-started/install)
- **JDK 17** (Android toolchain)
- **Android Studio** (or Android SDK command-line tools) with an Android SDK installed
- An Android device (or emulator) — or no device if you only want to build the APK

## Cloning

```bash
git clone https://github.com/sabynextdoor/City-Mobile--Customer-Management-App.git
cd City-Mobile--Customer-Management-App/flutter_app
```

## Build the release APK

```bash
flutter pub get
flutter build apk --release
```

Output APK:

```
flutter_app/build/app/outputs/flutter-apk/app-release.apk
```

Transfer that `.apk` to your Android phone and open it to install. Because the release build uses a debug/auto key, enable **"Install unknown apps"** for your file browser (and dismiss the Play Protect warning) if prompted.

> Tip: the AGP 8.1.4 deprecation warning is non-fatal. If your Flutter version objects to the Gradle plugin, build with `flutter build apk --release --android-skip-build-dependency-validation`.

## Run on an emulator or connected device

```bash
flutter pub get
flutter run
```

## Running the backend (optional)

Requires PostgreSQL. The Flutter app works fully offline with SQLite; the backend is provided for cloud sync/analytics.

```bash
cd server
cp .env.example .env        # set DATABASE_URL + PORT
npm install
npm run setup               # prisma generate + migrate + seed
npm run dev                 # http://localhost:4000
```

### API endpoints

Generic response envelope: `{ success, message, data }` / `{ success, message, errors }`

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/health` | health check |
| GET/PUT | `/api/settings` | shop settings |
| GET/POST | `/api/customers` | list/create customers |
| GET/PUT/DELETE | `/api/customers/:id` | customer CRUD |
| GET | `/api/customers/:id/repairs` | customer repairs |
| GET | `/api/customers/:id/payments` | customer payments |
| GET | `/api/customers/:id/recharges` | customer recharges |
| GET/POST | `/api/repairs` | list/create repairs |
| GET | `/api/repairs/:id` | repair detail (+payments, history, customer) |
| GET | `/api/repairs/:id/history` | status history |
| GET | `/api/repairs/:id/payments` | repair payments |
| PATCH | `/api/repairs/:id/status` | update repair status (audits history) |
| DELETE | `/api/repairs/:id` | delete repair |
| GET/POST | `/api/payments` | list/record payments |
| GET/POST | `/api/recharges` | list/create recharges |
| PUT/DELETE | `/api/recharges/:id` | recharge update/delete |
| GET | `/api/search?q=` | global search (customers/repairs/recharges) |
| GET | `/api/dashboard/summary` | live business summary |
| GET | `/api/export/full-backup.json` | full data backup |
| GET | `/api/export/customers/repairs/payments/recharges.json` | per-domain exports |

### Database schema

`customers`, `repair_orders`, `payments`, `recharge_transactions`, `repair_status_history`, `shop_settings` — see `server/prisma/schema.prisma`.

## Business rules

- Balance = total cost − total paid
- Status workflow: Received → Diagnosing → Waiting for Parts → Repairing → Testing → Ready for Pickup → Delivered (→ Cancelled)
- Delivered sets `is_delivered` + delivered date; past expected date + not delivered = delayed
- Pending balance shows a warning on dashboard and repair detail

## Troubleshooting

- **Build fails on AGP validation** → use `--android-skip-build-dependency-validation`
- **No JDK found** → set `JAVA_HOME` to `C:\Users\LENOVO\jdk-17.0.2`
- **Database reset** → Settings → Delete All Data (clears customers, repairs, recharges)
- **First run shows onboarding** → it auto-launches until owner name + phone are saved

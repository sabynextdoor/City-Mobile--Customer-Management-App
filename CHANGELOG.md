# Changelog

All notable changes to **City Mobile** are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

- 7-step status timeline refinement (Received → Diagnosing → Waiting for Parts → Repairing → Testing → Ready for Pickup → Delivered)
- Dedicated payments list screen
- Expanded export destination options

---

## [1.0.0] — 2026-08-27

Initial commercial release.

### Added
- **Premium brand system** — custom symbol-only "Pulse Skyline" logo (`CityMark` painter) + app-launcher gradient icon; no letters / CM monogram.
- **Premium splash** — dark indigo gradient, badge scale-in, glow pulse, light sweep, loading bar.
- **Motion system** — `PressableScale`, `ButtonSpinner`, `SuccessCheck` (animated checkmark), `StaggerIn` (cascading entrances), `AnimatedCounter`, premium easing/durations.
- **Dashboard** — quick actions (Repair / Customer / Recharge), pending-payments & ready-for-pickup alerts, live stat grid, recent-repairs cascade list.
- **Global Search** — debounced search across customers, repairs, and recharges.
- **Typography** — Manrope (display/labels) + Inter (body), tabular figures for clean money alignment.
- **Repair order management** — device records, service history, repair codes `CM-YYYY-XXXXX`, status workflow with delays.
- **Payments** — add-payment bottom sheet with before/after balance preview; Cash / UPI / Card / Bank Transfer / Credit.
- **Recharge** — Jio / Airtel / Vi / BSNL / Other; Prepaid / Postpaid / Data / Talktime / Subscription; Success / Pending / Failed / Refunded.
- **Reports & exports** — CSV / JSON / PDF invoice / PDF business summary; share via system sheet.
- **Offline-first** SQLite store (schema v4) with optional Node.js + PostgreSQL backend.
- First-run onboarding, light/dark themes, settings management.

### Fixed
- **Add Repair not submitting** — resolved three root causes:
  - `_initIds()` crash risk (async `context.read`/`setState` without `mounted` guard) → moved to `addPostFrameCallback` + mounted guards.
  - ID generator collision after deletions (used `COUNT(*)`) → scans last `CM-…` record and increments, collision-proof.
  - Silent blank submit on customer re-link failure → hard validation + friendly error snackbar.
- **Settings prefills** — profile fields now prefill from provider state correctly after reset/delete.

---

## [0.9.0] — Pre-release (internal)

- Core CRUD for customers, repairs, payments.
- Status tracking, dashboard stats, basic exports.
- Local SQLite store (schema v1–v3 evolution).

---

[Unreleased]: https://github.com/sabynextdoor/City-Mobile--Customer-Management-App
[1.0.0]: https://github.com/sabynextdoor/City-Mobile--Customer-Management-App/releases/tag/v1.0.0
[0.9.0]: https://github.com/sabynextdoor/City-Mobile--Customer-Management-App

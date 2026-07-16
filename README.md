# PHIA Farmer Survey

Offline-first field data collection for the **PHIA Foundation**, built with Flutter. The app lets field staff capture farmer surveys — including GPS location and photos — without an internet connection, and synchronizes the data to Firebase once connectivity is restored. An admin console provides oversight, staff management, audit trails, and data export.

> Status: v1.0.0 — production-ready core (offline capture, sync, admin tools). See [Roadmap](#roadmap).

---

## Table of Contents
- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Folder Structure](#folder-structure)
- [Getting Started](#getting-started)
- [Configuration](#configuration)
- [Screenshots](#screenshots)
- [Roadmap](#roadmap)
- [Contributing](#contributing)
- [License](#license)

---

## Overview

Agricultural field work often happens in areas with poor or no network coverage. PHIA Farmer Survey is designed for that reality:

- **Staff** open the app in the field, record a farmer's details (identity, location, land, crop, photo), and submit. Everything is saved locally first.
- A background **sync engine** uploads pending surveys to Firebase Firestore + Storage whenever the device is online, with automatic retry and exponential backoff.
- **Admins** get a dashboard with aggregate statistics, can browse all surveys on a map, manage staff accounts, review an immutable audit log, restore or purge deleted records, and export the dataset to Excel/CSV.

The app is role-aware: a single binary serves both staff and admin users, routing each to their own dashboard after login.

---

## Features

### For Field Staff
- **Offline-first survey capture** — create and save drafts locally with no network required.
- **GPS location capture** with configurable accuracy validation (`minGpsAccuracyMeters`).
- **Photo capture** from camera or gallery, auto-compressed and stored in the app's private directory.
- **Duplicate detection** by mobile number, Aadhaar, or name + village.
- **Draft management** — save, edit, and resume drafts.
- **Pending sync view** — see which submissions are waiting to upload.
- **Submit & sync** — mark a survey submitted; the sync engine uploads it automatically when online.
- **Profile** — view account details and sign out.

### For Admins
- **Dashboard** with totals (surveys, submitted, synced, pending), today/week/month counts, active staff, and village coverage.
- **All surveys** browser with status, sync-status, village, and free-text filters.
- **Survey detail** view with full farmer record and photo.
- **Map view** of survey locations.
- **Staff management** — list, search, add, edit, and activate/deactivate staff accounts (created via a secondary Firebase app so the admin stays signed in).
- **Audit log** — append-only, immutable trail of all significant actions (logins, survey create/submit/delete, staff changes, password resets).
- **Recycle bin** — soft-deleted surveys can be restored or permanently purged (including the server-side photo).
- **Data export** — filter by date range, village, or staff, then export to **Excel (.xlsx)** or **CSV** and share via the system share sheet.
- **Profile** — admin account view and sign out.

### Cross-cutting
- **Bi-directional sync** — upload local surveys (with photos) and download server changes with a watermark-based incremental pull.
- **Resilient uploads** — exponential-backoff retry up to `syncRetryMaxAttempts` (5), with failed surveys surfaced in the UI.
- **Connectivity awareness** — a banner and sync-status badge reflect online/offline state; sync triggers automatically on reconnect.
- **Audit trail** — every meaningful action is logged to Firestore (non-blocking; logging failures never crash the app).
- **Local caching** — the signed-in user's profile is cached in SQLite for offline access.
- **Light / dark theme** support.

---

## Architecture

The app follows a **layered, offline-first** design:

```
┌─────────────────────────────────────────────┐
│                  UI (Screens / Widgets)        │
├─────────────────────────────────────────────┤
│            State (Provider / ChangeNotifier)   │
│   AuthProvider · SurveyProvider · SyncProvider │
│   ConnectivityProvider · ThemeProvider         │
├─────────────────────────────────────────────┤
│                  Services Layer                │
│   Auth · Sync · GPS · Photo · Export · Audit   │
│   Connectivity · FirebaseStorage              │
├──────────────────────────────┬────────────────┤
│   Local Store (SQLite)        │  Remote (Firebase)│
│   DatabaseHelper /            │  Firestore +      │
│   DatabaseService            │  Storage          │
└──────────────────────────────┴────────────────┘
```

**Key principles**

- **SQLite is the source of truth locally.** `DatabaseService` (backed by `DatabaseHelper`/`sqflite`) handles all CRUD, sync-status tracking, farmer-index duplicate detection, dashboard aggregates, and a `sync_metadata` watermark table.
- **Firebase is the remote mirror.** Firestore stores survey and user documents; Firebase Storage holds farmer photos.
- **`SyncService` is the engine.** A singleton that runs a periodic timer (`periodicSyncIntervalMinutes`) and listens to connectivity changes. On sync it (1) uploads pending local surveys — including photo upload then Firestore write — and (2) downloads server records changed since the last watermark. It emits `SyncEvent`s that `SyncProvider` turns into reactive UI state.
- **State is centralized via `provider`.** Five `ChangeNotifier` providers wrap the services and expose reactive data to the widget tree rooted in `PhiaApp` (`app.dart`), which also owns routing (`AppRoutes` + `onGenerateRoute`).
- **Models are serialization-agnostic.** `Survey`, `UserModel`, and `AuditLog` each expose `toMap`/`fromMap` (SQLite) and `toFirestore`/`fromFirestore` (Firestore) plus a `copyWith`.

**Data model highlights**
- `Survey` — farmer identity, location (village/panchayat/block/district/state), land area/unit/crop, GPS lat/long, photo paths/URLs, status (`draft`/`submitted`), `syncStatus` (`local`/`pending`/`syncing`/`synced`/`failed`), soft-delete flags, sync attempts/error, and creator metadata.
- `UserModel` — uid, email, displayName, role (`admin`/`staff`), active flag, timestamps, survey counts.
- `AuditLog` — immutable record of who did what to which target, with details and device info.

---

## Tech Stack

| Concern | Package |
|---------|---------|
| Framework | Flutter 3.44.x · Dart 3.12.x |
| State management | `provider` ^6.1.2 |
| Local database | `sqflite` ^2.4.1, `path` |
| Backend | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage` |
| Connectivity | `connectivity_plus` |
| Location | `geolocator`, `geocoding` |
| Camera & images | `image_picker`, `image`, `path_provider` |
| Maps | `google_maps_flutter` |
| IDs | `uuid` |
| Export | `excel`, `csv`, `share_plus` |
| Utilities | `intl`, `cached_network_image`, `flutter_svg`, `shimmer`, `permission_handler`, `collection` |

Target platforms: **Android, iOS, Web, Windows, Linux, macOS** (scaffolded). Field usage is primarily Android.

---

## Folder Structure

```
lib/
├── main.dart                 # Entry point — Firebase init, orientation lock, services
├── app.dart                  # PhiaApp root: Provider tree, theme, routing
├── config/
│   ├── constants.dart        # App-wide constants (sync, GPS, retention, dropdowns)
│   ├── routes.dart           # Named routes
│   └── theme/
│       ├── app_colors.dart
│       ├── app_text_styles.dart
│       └── app_theme.dart    # Light & dark ThemeData
├── models/
│   ├── survey_model.dart     # Survey (typedef SurveyModel)
│   ├── user_model.dart       # UserModel
│   ├── sync_status.dart      # SyncStatus enum + display helpers
│   └── audit_log_model.dart  # AuditLog + AuditAction constants
├── providers/
│   ├── auth_provider.dart
│   ├── survey_provider.dart
│   ├── sync_provider.dart
│   ├── connectivity_provider.dart
│   └── theme_provider.dart
├── services/
│   ├── auth_service.dart
│   ├── sync_service.dart
│   ├── gps_service.dart
│   ├── photo_service.dart
│   ├── export_service.dart
│   ├── audit_service.dart
│   ├── connectivity_service.dart
│   ├── firebase_storage_service.dart
│   └── database/
│       ├── database_helper.dart   # SQLite schema & migrations
│       └── database_service.dart  # Typed CRUD & aggregates
├── screens/
│   ├── login_screen.dart
│   ├── splash_screen.dart
│   ├── staff/                # dashboard, new/edit survey, my/draft/pending surveys, detail, profile
│   └── admin/                # dashboard, all surveys, detail, staff mgmt, add/edit staff,
│                             #   export, map view, recycle bin, audit log, profile
├── widgets/                  # stat_card, survey_card, sync_status_badge, connectivity_banner,
│                             #   empty_state, loading_overlay, confirmation_dialog
└── utils/                    # formatters, logger, uuid_generator, validators
```

---

## Getting Started

### Prerequisites
- Flutter SDK **3.44.x** (Dart 3.12.x) — `flutter --version`
- An editor (VS Code / Android Studio) with the Flutter plugin
- A physical Android/iOS device or emulator
- A **Firebase project** with Authentication (Email/Password), Firestore, and Storage enabled

> ⚠️ **Path note for Windows:** building Android currently fails when the project lives under a path containing spaces (e.g. `D:\Phia Foundation\...`) because Gradle/Kotlin incremental caches can't be written. Place the project in a space-free path (e.g. `D:\projects\phia_farmer_survey`) or run `flutter clean` before building.

### Install
```bash
# 1. Clone
git clone <your-repo-url> phia_farmer_survey
cd phia_farmer_survey

# 2. Install dependencies
flutter pub get

# 3. Run on a connected device / emulator
flutter run
```

---

## Configuration

The app requires Firebase credentials before it can launch (the entry point calls `Firebase.initializeApp()`).

1. Create a Firebase project and enable **Email/Password** sign-in, **Firestore**, and **Storage**.
2. Register your Android (and iOS) apps in the Firebase console.
3. Add the platform config files:
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`
4. Generate `lib/firebase_options.dart` (e.g. with the FlutterFire CLI) and reference `DefaultFirebaseOptions.currentPlatform` in `main.dart`'s `Firebase.initializeApp()` call.
5. Create the initial **admin** account in the Firebase console (or via a secure script) — staff accounts are created from inside the app by admins.

> **Fonts:** the UI references the `Inter` family. The four `Inter-*.ttf` files are not committed to the repo. Drop them into `assets/fonts/` and uncomment the `fonts:` block in `pubspec.yaml` to restore the intended typography; until then the app falls back to the system font.

---

## Screenshots

> Screenshots to be added. Recommended captures:
>
> | Screen | File |
> |--------|------|
> | Login | `screenshots/login.png` |
> | Staff dashboard | `screenshots/staff_dashboard.png` |
> | New survey (with GPS + photo) | `screenshots/new_survey.png` |
> | Admin dashboard | `screenshots/admin_dashboard.png` |
> | All surveys / filters | `screenshots/all_surveys.png` |
> | Map view | `screenshots/map_view.png` |
> | Audit log | `screenshots/audit_log.png` |
> | Export (Excel/CSV) | `screenshots/export.png` |

---

## Roadmap

Planned and possible future work (not yet implemented):

- [ ] **On-device photo cleanup** — purge local photos after successful sync + retention period (`photoRetentionDays` is already defined in `AppConstants`).
- [ ] **Pagination / infinite scroll** for large survey lists (pagination constants exist but list UIs currently load bounded pages).
- [ ] **Push notifications** for pending-sync reminders (`pendingSyncReminderHours` is defined but unused).
- [ ] **Conflict resolution** for simultaneous offline edits.
- [ ] **Offline map tiles** for true field navigation without signal.
- [ ] **Role-based UI hardening** and deep-link handling.
- [ ] **Automated tests** beyond the smoke test (widget/integration coverage for sync and auth flows).

---

## Contributing

Contributions are welcome. To contribute:

1. Fork the repository and create a feature branch (`git checkout -b feat/your-feature`).
2. Keep changes focused; run `flutter analyze` and ensure **zero errors** before committing.
3. Follow the existing layered structure — add UI to `screens/`, state to `providers/`, logic to `services/`, and serialization to the relevant `models/`.
4. Keep models serialization-agnostic (`toMap`/`fromMap` + `toFirestore`/`fromFirestore`).
5. Open a pull request with a clear description of the change and its motivation.

Please do not commit Firebase config (`google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`) or font binaries to the public repo.

---

## License

This project is proprietary to the **PHIA Foundation**. All rights reserved. Not licensed for redistribution.

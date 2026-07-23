# StackProof (local edition)

A small Flutter app to track your projects and professional record —
title, role, description, tech stack, status, dates, links, and
achievements/notes — all **stored on the device** in a local SQLite
database (via `sqflite`). No network calls, no account, nothing leaves
the phone.

## Features
- Add / edit / delete projects
- Search by title, role, description, or tech stack
- Filter by status (Planning, In Progress, Completed, On Hold)
- Swipe-to-delete with confirmation
- Detail view with achievements/notes and an optional link (repo/demo)
- All data persisted locally in SQLite — works fully offline, survives app restarts

## Project structure
```
lib/
  main.dart                        # app entry point + theme
  models/project.dart              # Project data model
  db/database_helper.dart          # SQLite setup, CRUD, search/filter queries
  screens/home_screen.dart         # list, search bar, filter chips
  screens/add_edit_screen.dart     # add/edit form
  screens/project_detail_screen.dart
  widgets/project_card.dart
  widgets/status_chip.dart
pubspec.yaml
```

## How to build the APK

This project's Dart source is complete and ready to go, but it needs
the Flutter SDK to compile into an actual `.apk` — that step has to
happen on a machine that has Flutter installed (this chat environment
doesn't have the Android/Flutter toolchain).

1. **Install Flutter** (if you haven't): https://docs.flutter.dev/get-started/install
2. **Generate the native platform folders** (android/ios), since this
   package only ships the Dart source:
   ```bash
   cd stackproof
   flutter create --platforms=android .
   ```
   This adds the `android/` folder needed to build an APK, without
   touching your `lib/` or `pubspec.yaml`.
3. **Get dependencies:**
   ```bash
   flutter pub get
   ```
4. **Run it on a device/emulator** to try it out:
   ```bash
   flutter run
   ```
5. **Build the release APK:**
   ```bash
   flutter build apk --release
   ```
   The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

### Easiest path if you don't want to install Flutter yourself
Use **Claude Code** (Anthropic's coding agent) on your own computer —
point it at this folder and ask it to run the steps above; it has
terminal access and can install Flutter, run the build, and hand you
the finished APK.

## Notes / things you may want to customize
- App display name and package id are currently Flutter defaults —
  set these via `flutter create --org com.yourname --platforms=android .`
  in step 2 above (`--org` controls the package id, e.g. `com.yourname.stackproof`).
- App icon: drop your PNG into `assets/` and use a package like
  `flutter_launcher_icons` to generate it, or replace the mipmap
  images under `android/app/src/main/res/` after step 2.
- The SQLite file is created automatically on first launch at the
  platform's default databases path — no setup needed.

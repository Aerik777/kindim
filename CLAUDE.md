# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project status

Kindim is a food health management app (barcode scan → product lookup → expiry tracking → nutrition insights), Android-first, targeting Nepal. Open source (GPL-3.0), college project built to production quality.

**`plans.md` is the design spec and the day-by-day build plan (§11). Read the relevant section before implementing anything.** At the time of writing, `lib/main.dart` and `test/widget_test.dart` are still the default Flutter counter template, and none of the planned packages or architecture exist yet. Day 1 of §11 is in progress.

Development happens on Windows, so iOS can't be built or tested here. Keep `ios/` compiling, but don't rely on it.

## Commands

```bash
flutter pub get                          # install deps
flutter run                              # run on connected device/emulator
flutter analyze                          # lint (flutter_lints; build/, android/, ios/ excluded)
flutter test                             # all tests
flutter test test/path/to/file_test.dart # single file
flutter test --plain-name "test name"    # single test by name
dart run build_runner build              # regenerate Drift code after changing lib/core/db/tables.dart (commit the .g.dart output)
flutter build apk --release
```

A day in the build plan is only done when `flutter analyze` and `flutter test` both pass.

## Toolchain notes

- Flutter 3.50 / Dart 3.14. The code uses **dot-shorthand syntax** (`.fromSeed(...)`, `mainAxisAlignment: .center`); this is valid, so don't "fix" it.
- Material widgets come from the **`material_ui` package** (`import 'package:material_ui/material_ui.dart';`), not `package:flutter/material.dart`. Follow that import style.
- App ID: `io.github.Aerik777.kindim` (`android/app/build.gradle.kts`, `namespace` and `applicationId`). It is permanent once released. Gradle uses Kotlin DSL.
- `plans.md` requires the `CAMERA` and `POST_NOTIFICATIONS` permissions. `minSdk` stays `flutter.minSdkVersion` unless a plugin demands more.
- Emulators: `Pixel_7_Pro`, `Medium_Phone_API_37.0`. Camera scanning and OCR need a real phone.

## Architecture (planned, plans.md §6)

- **Layering:** UI → Riverpod providers → repositories → data sources (Drift/SQLite, Open Food Facts, Supabase). Screens never touch the DB or network directly. Exceptions are caught at the repository layer.
- **Layout:** `lib/core/` (db, dates, nutrition, router, theme, utils) and `lib/features/<feature>/` (scan, product, purchases, expiry, profile, insights, sync, settings). `test/` mirrors `lib/`. `supabase/schema.sql` holds the backend schema.
- **Navigation:** `go_router` with 4 bottom tabs: Scan (home), Purchases, Insights, Profile.
- **Local-first:** the Drift DB is the source of truth. `SyncService` (`features/sync/`) is the **only** code that talks to Supabase. Sync is optional and off by default, and turning it off changes nothing else.

## Rules that span many files

**Data model (§7):**
- Synced tables have a UUID text `id`, `updated_at` and a nullable `deleted_at`. Deletes are **soft deletes**, so every query must exclude `deleted_at IS NOT NULL`.
- All dates are stored in **AD/UTC** and shown in BS or AD per user preference.
- Purchases **copy** the product name, category and per-pack nutrition at purchase time, so insights never depend on the product cache.
- `products.barcode` is unique only among rows that aren't deleted (partial unique index). Re-adding a deleted product restores that row.
- Only `custom` products sync. Products cached from Open Food Facts don't.
- Schema changes go through Drift `schemaVersion` + `MigrationStrategy`. Never wipe user data.

**Sync (§8.8):** the device-set `updated_at` decides which version wins. **Pulling uses the server-set `server_updated_at`** (stamped by a Supabase trigger, remote-only), with the cursor in the local-only `sync_state.last_pull_cursor`. Pulling by `updated_at` loses offline edits. Pushes must not overwrite a newer remote row. Merge logic is a pure, unit-tested function.

**Notifications (§8.4):** purchases have a local-only auto-increment `notif_id`. The two reminders use IDs `notif_id*2` (2 days before) and `notif_id*2+1` (on the day). Timezone is `Asia/Kathmandu`.

**Dates and OCR (§8.3):** run both the Latin and Devanagari ML Kit recognizers, and normalise ०–९ to 0–9 before parsing. A year from 2070 to 2099 (or a two-digit year from 70 to 99) means **Bikram Sambat**. Validate BS dates with BS rules (months have up to 32 days), then convert. OCR results are always confirmed by the user.

**Nutrition (§8.5–8.7):** every limit lives in `core/nutrition/nutrition_rules.dart` with its source (WHO / ICMR-NIN / AHA / UK FSA) cited next to it. Scan-time warnings and Insights both divide by **household size**. Expiry status is computed at display time, not stored, and `best_before` and `expiry` produce different messages. Tips and warnings always carry the "not medical advice" disclaimer.

## Testing approach (§10)

Pure logic (date parser, limits calculator, expiry status, tips rules, sync merge, notification IDs) gets plain unit tests. Repository tests use an in-memory Drift DB (`NativeDatabase.memory()`) and `mocktail` for the Open Food Facts client. Widget tests cover the warning banner, the add-purchase sheet and the expiry chips.

## Scope

If Day 16 isn't finished by the end of week 3, cloud sync (F13) moves to after the MVP (§11). Medicines, iOS, Nepali UI and the other items in §13 are out of scope for the MVP.

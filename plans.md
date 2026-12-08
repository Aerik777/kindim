# Kindim — Food Health Management App

> Design & build plan. Status: **Draft for review** · Last updated: 2026-12-08 (review fixes: sync pull cursor, Devanagari OCR, notification IDs, household-adjusted warnings, barcode uniqueness, scope cut rule)

---

## 1. The idea (original brief)

A mobile app for food health management:

- A consumer scans a product's **barcode or QR code** while shopping and gets the product details.
- The app finds the product's **expiry date** and says whether it is safe to eat.
- If bought, the item moves to a **purchased list**.
- The purchased list powers **analysis**: food spending, a nutrition pie chart, and **health tips** when a nutrient goes above a limit based on the user's age, health conditions, weight and height.
- When a scanned product would push a nutrient over the limit, the app **warns the user at the time of scanning**, before they buy.

Medicines and other packaged goods were also mentioned. They are planned for after the MVP (see §13).

---

## 2. Decisions made

| Topic | Decision | Reason |
|---|---|---|
| Target region | **Nepal** first | Primary users. Affects data sources, date formats and nutrition guidelines. |
| Project type | College project, **built like a real product**, free resources only | Must work as a demo but be solid enough to publish. |
| Timeline | **Under 1 month, solo developer** | Drives the MVP scope and the build order. |
| Platform | **Android first** (Flutter, so iOS stays possible later) | Development is on Windows, and iOS can't be built or tested there. |
| Distribution | **Open source**, GPL-3.0 license | Forks stay open. Anyone can audit how the health data is handled. |
| Storage | **Local-first**, with **optional Supabase cloud sync** | Data stays on the phone by default. Users who want sync can use their own Supabase project. |

---

## 3. Research findings

These findings shaped the design.

1. **Ordinary barcodes don't contain expiry dates.** Standard EAN-13/UPC barcodes, used on almost all packets in Nepal, only identify the product. Expiry is encoded only in GS1 DataMatrix or GS1 Digital Link QR codes, which are rare on consumer goods here.
   → The app reads the printed date with **on-device OCR** (text recognition) and always lets the user confirm it or enter it manually.

2. **Product data for Nepal is thin.** Open Food Facts (OFF) is free and open but has few Nepali products. Many goods sold in Nepal are Indian imports (barcodes starting `890`), which have better coverage.
   → The app caches every product it finds and lets users **add unknown products manually**.

3. **Dates are often in Bikram Sambat (BS).** Local products often print manufacture and expiry dates in the Nepali calendar. Many packets print only a **manufacture date plus "best before N months"**. BS dates are often printed in **Devanagari numerals** (e.g. २०८२/०५/१०), and BS months can have **up to 32 days**.
   → The app needs **BS ↔ AD conversion**, must **read Devanagari digits**, and must **calculate expiry from the manufacture date**.

4. **"Best before" is not "use by".** Food past its *best before* date is usually still safe but may have lost quality. Food past its *use by* or *expiry* date shouldn't be eaten.
   → The app shows different messages for each (see §8.3).

5. **Nepal has no full set of recommended daily intakes of its own.**
   → The app uses **WHO** guidelines, with **ICMR-NIN (India)** values as the closest regional reference and **AHA** values for some health conditions. Every rule lives in one file with its source cited.

6. **No public medicine database exists for Nepal.** The Department of Drug Administration doesn't offer an API.
   → Medicines are postponed until after the MVP.

7. **A purchase is not the same as consumption.** Shopping is often for a whole household.
   → The profile includes **household size**. Nutrition analysis divides purchases by household size and by the number of days in the period, to estimate a **per-person daily average**.

---

## 4. Features

### 4.1 MVP (this month)

| # | Feature | Description |
|---|---|---|
| F1 | Barcode/QR scan | Live camera scanning, plus manual barcode entry as a fallback |
| F2 | Product lookup | Searches the local cache first, then Open Food Facts. Shows name, brand, image, nutrition and a traffic-light rating. |
| F3 | Manual product entry | A form for products that aren't found (name, brand, category, nutrition per 100 g, pack size) |
| F4 | Scan-time health warning | Shows how much of your daily limit this pack uses and warns if it's high for your profile |
| F5 | Add to purchases | Price (NPR), quantity, and manufacture/expiry date |
| F6 | Expiry capture | OCR scan of the printed date, BS/AD detection, a manual date picker with a BS/AD toggle, and calculation from the manufacture date |
| F7 | Expiry status | Safe / Expiring soon / Expired / Past best-before, shown on every item |
| F8 | Expiry reminders | Local notifications 2 days before expiry and on the expiry day |
| F9 | Health profile | Age, sex, height, weight, activity level, household size, health conditions |
| F10 | Daily limits | Calculated from the profile using WHO, ICMR and AHA rules |
| F11 | Insights | Spending by category, a nutrition pie chart, and bars comparing average intake to your limits (weekly or monthly) |
| F12 | Health tips | Rule-based tips when a nutrient is above its limit, with a "not medical advice" note |
| F13 | Optional cloud sync | Supabase sign-in, the user's own backend URL and key, background sync |

### 4.2 Postponed (after the MVP)

See §13: medicines, contributing products to Open Food Facts, OCR of nutrition labels, JSON backup, iOS, AI-generated tips.

---

## 5. Tech stack

| Need | Package / service | Why |
|---|---|---|
| Framework | **Flutter** (stable) + Dart | One codebase for Android, with iOS possible later |
| Local database | **`drift`** (SQLite) + `drift_flutter` | Actively maintained, typed and reactive. SQL makes totals and averages easy. (Isar and Hive were avoided because their original maintainers abandoned them.) |
| Product data | **`openfoodfacts`** (official Dart SDK) | Free product lookup, no API key needed |
| Barcode/QR | **`mobile_scanner`** | Uses Google ML Kit on Android. Fast and works offline. |
| OCR | **`google_mlkit_text_recognition`** | Reads printed dates on the phone, works offline. Run both the **Latin** and **Devanagari** (`TextRecognitionScript.devanagiri`) recognizers, because the default one can't read Nepali numerals. |
| Nepali dates | **`nepali_utils`** | BS ↔ AD conversion and formatting |
| State management | **`flutter_riverpod`** | Testable, and fits the repository pattern |
| Navigation | **`go_router`** | Official routing package |
| Charts | **`fl_chart`** | Pie and bar charts |
| Notifications | **`flutter_local_notifications`** + `timezone` | Expiry reminders without a server |
| Cloud sync | **`supabase_flutter`** | Auth + Postgres, on the free tier |
| Connectivity | **`connectivity_plus`** | Triggers sync when the internet comes back |
| Secure settings | **`flutter_secure_storage`** | Stores the Supabase URL, key and session |
| Simple settings | **`shared_preferences`** | Theme, BS/AD preference, reminder days |
| IDs | **`uuid`** | IDs that are unique across devices, needed for sync |
| Testing | `flutter_test`, `mocktail` | Unit and widget tests |
| Code quality | `flutter_lints` | Lint rules |
| CI (optional) | GitHub Actions | Runs `flutter analyze` and `flutter test` on every push, free for public repos |

---

## 6. Architecture

### 6.1 Principles

- **Local-first:** the app reads from and writes to the on-device database at all times. The UI never waits for the network except for the first lookup of a new barcode.
- **Layered:** UI → providers (state) → repositories → data sources (Drift, OFF, Supabase). Screens never touch the database or network directly.
- **One job per unit:** each feature folder can be understood and tested on its own.
- **Sync is an add-on:** `SyncService` is the only code that talks to Supabase. Turning sync off changes nothing else.

### 6.2 Folder structure

```
lib/
  main.dart
  app.dart                      # MaterialApp + router + theme
  core/
    db/                         # Drift database, tables, migrations
    dates/                      # BS/AD conversion, date parser (OCR text → date)
    nutrition/                  # nutrition_rules.dart (limits + sources), traffic lights
    router/                     # go_router routes
    theme/
    utils/
  features/
    scan/                       # camera screen, barcode handling, manual entry
    product/                    # ProductRepository (cache + OFF), product details screen, manual product form
    purchases/                  # PurchaseRepository, purchased list, add-purchase sheet, expiry status
    expiry/                     # OCR capture screen, expiry parser glue, notification scheduling
    profile/                    # ProfileRepository, profile screen, limits calculator
    insights/                   # aggregation queries, charts, tips engine
    sync/                       # SyncService, Supabase auth, backend settings screen
    settings/
test/                           # mirrors lib/ structure
supabase/
  schema.sql                    # tables + Row Level Security for self-hosters
```

### 6.3 Screens and navigation

Bottom navigation with 4 tabs:

1. **Scan** (home): camera viewfinder, a manual-entry button, and recent scans
2. **Purchases:** a list grouped by expiry status, filterable, swipe to mark as consumed or delete
3. **Insights:** period selector (week/month), spending chart, nutrition pie chart, limit bars, tips
4. **Profile:** health profile, settings, cloud sync

Other screens: Product details · Manual product form · Add purchase (bottom sheet) · Expiry OCR capture · Sync settings / sign-in.

---

## 7. Data model (Drift / SQLite)

Every table that syncs has the same three columns: `id` (UUID text, primary key), `updated_at` (UTC time) and `deleted_at` (UTC time, null unless deleted). A delete only sets `deleted_at` (a **soft delete**), so deletions can sync. All dates are **stored in AD (UTC)** and shown in BS or AD according to the user's preference.

The Supabase copies of these tables also have a `server_updated_at` column, which **only the server sets** (see §8.8). It doesn't exist in the local database.

### `products`: cached Open Food Facts products and user-created products
| Column | Type | Notes |
|---|---|---|
| id | text (UUID) | PK |
| barcode | text | nullable for products without a barcode. Unique **only among rows that aren't deleted** (partial unique index `WHERE deleted_at IS NULL`). When a user adds a product whose barcode matches a soft-deleted row, restore that row (clear `deleted_at`, update the fields) instead of inserting a new one. |
| name, brand | text | |
| image_url | text? | OFF image only (no images uploaded) |
| category | text | mapped to ~8 groups: Snacks, Beverages, Dairy, Grains, Instant food, Sweets, Oils & fats, Other |
| pack_size_g | real? | net weight/volume, used to calculate per-pack nutrition |
| energy_kcal_100g, sugars_100g, fat_100g, sat_fat_100g, salt_100g, protein_100g, carbs_100g, fiber_100g | real? | null = unknown |
| source | text | `off` or `custom` |
| fetched_at | datetime? | when it was last fetched from OFF |
| updated_at, deleted_at | datetime | |

Only `custom` products sync. OFF products can be fetched again.

### `purchases`
| Column | Type | Notes |
|---|---|---|
| id | text (UUID) | PK |
| product_id | text? | reference to products (may be missing on another device) |
| barcode, product_name, category | text | **copied** at purchase time |
| nutrition snapshot | real? × 8 | **per pack**, copied at purchase time so the charts never depend on the cache |
| quantity | int | number of packs |
| price_npr | real? | total price |
| purchased_at | datetime | |
| mfg_date | date? | |
| expiry_date | date? | |
| expiry_kind | text | `expiry` (use by) or `best_before` |
| expiry_source | text | `ocr`, `manual` or `computed` |
| consumed_at | datetime? | when marked as consumed |
| notif_id | int | **local only**, auto-increment, used for notification IDs (§8.4). Not synced: each device assigns its own when it receives the row. |
| updated_at, deleted_at | datetime | |

### `health_profile` (one row)
| Column | Type | Notes |
|---|---|---|
| id | text (UUID) | PK |
| birth_year | int | |
| sex | text | `male`, `female`, `other` (other uses the average of the two formulas) |
| height_cm, weight_kg | real | |
| activity_level | text | `sedentary`, `light`, `moderate`, `active` |
| household_size | int | default 1 |
| conditions | text (JSON list) | `diabetes`, `hypertension`, `high_cholesterol`, `heart_disease` |
| updated_at, deleted_at | datetime | |

### `sync_state` (local only, not synced)
| Column | Type |
|---|---|
| table_name | text (PK) |
| last_push_at | datetime? (device clock) |
| last_pull_cursor | datetime? (the highest **`server_updated_at`** received, i.e. server clock) |

---

## 8. How each feature works

### 8.1 Scan → product lookup (F1, F2, F3)

1. The user points the camera at a barcode. `mobile_scanner` reads it and returns the code once; the app ignores repeat reads for 2 seconds.
2. `ProductRepository.getByBarcode(code)`:
   1. Look in the local `products` table. If found and less than 30 days old, return it right away.
   2. Otherwise, if online, call Open Food Facts (`OpenFoodAPIClient.getProductV3`), save the result in the cache and return it.
   3. If offline but an old cached copy exists, return it and mark it as "may be outdated".
   4. If not found anywhere, open the **manual product form** with the barcode filled in.
3. The product details screen shows the name, brand, image, nutrition per 100 g and per pack, **traffic lights** and the **health warning** (§8.5).
4. The button **"I bought this"** opens the Add Purchase sheet (§8.2).

OFF requirement: set a user agent identifying the app (`OpenFoodAPIConfiguration.userAgent`), as OFF's rules ask. Product reads are limited to about 100 requests per minute, far more than one user needs.

### 8.2 Add to purchases (F5)

A bottom sheet with: quantity (default 1), price in NPR (optional), and an expiry section (§8.3). Saving:
1. Copies the product's per-pack nutrition into the purchase row.
2. Saves the purchase with a new UUID and `updated_at = now`.
3. Schedules expiry reminders (§8.4).
4. Starts a sync a few seconds later, if sync is on (§8.8).

### 8.3 Expiry capture and status (F6, F7)

**Capture options:**
- **"Scan date":** take a photo → ML Kit text recognition (Latin **and** Devanagari recognizers, results combined) → **date parser**.
- **Manual picker:** a calendar with a **BS/AD toggle**.
- **"Best before N months from manufacture":** enter the manufacture date plus a number of months, and the app calculates the expiry date.

**Date parser** (`core/dates/date_parser.dart`):
0. **Normalises the text:** converts Devanagari digits ०–९ to 0–9 and makes it upper case.
1. Finds keywords: `EXP`, `EXPIRY`, `USE BY`, `BEST BEFORE`, `BB`, `BBE`, `MFD`, `MFG`, `PKD`, `MANUFACTURED`. Nepali keywords (e.g. उत्पादन मिति, म्याद) can be added later.
2. Finds date patterns: `DD/MM/YYYY`, `DD-MM-YY`, `DD.MM.YYYY`, `MM/YYYY`, `MON YYYY` (e.g. `JAN 2027`), `DD MON YY`.
3. Detects the calendar. A **year from 2070 to 2099 is treated as BS** and converted to AD. (The current BS year is about 2083, and AD years in that range are decades away.) Two-digit years work the same way: `83` becomes 2083 BS, and `27` becomes 2027 AD. **Validate BS dates with BS rules:** BS months have 29–32 days, so day 32 is valid for some months. Validate with `nepali_utils` before converting, never with AD date validation.
4. If only a manufacture date plus "best before N months" is found, it calculates the expiry date.
5. It **always shows the result for the user to confirm**. OCR is a helper, not the final word.

**Status rules** (calculated when displayed, not stored):
| Condition | Status | Message |
|---|---|---|
| no date | Unknown | "Add an expiry date" |
| today > expiry, kind = `expiry` | 🔴 Expired | "Do not eat" |
| today > expiry, kind = `best_before` | 🟠 Past best before | "Check quality before eating" |
| expiry − today ≤ 3 days (configurable) | 🟡 Expiring soon | "Use within N days" |
| otherwise | 🟢 Safe | "Good until <date>" |

Disclaimer in the app: the status is based on the printed date only. The app can't detect spoilage from bad storage.

### 8.4 Expiry reminders (F8)

- `flutter_local_notifications` schedules two notifications for each purchase: **2 days before** expiry at 9:00 and **on the expiry day** at 9:00.
- Android notification IDs are **32-bit integers**, so the UUID can't be used directly, and hashing it could cause collisions. Each purchase has a local auto-increment `notif_id` (§7) and uses two IDs: **`notif_id * 2`** for "2 days before" and **`notif_id * 2 + 1`** for "on the day". Editing or deleting the purchase cancels or reschedules both.
- Android 13+ needs permission to post notifications; the app asks the first time the user adds an expiry date. Inexact alarms are used, so the exact-alarm permission isn't needed.
- After a phone restart, the plugin's boot receiver restores scheduled notifications. On app start, the app also reschedules everything from the database as a safety net.

### 8.5 Health profile, daily limits and scan-time warnings (F4, F9, F10)

**Calculating limits** (`core/nutrition/nutrition_rules.dart`, every number with its source):

| Nutrient | Default daily limit | Stricter when… | Source |
|---|---|---|---|
| Energy (kcal) | BMR (Mifflin-St Jeor) × activity factor (1.2 / 1.375 / 1.55 / 1.725) | — | Standard equation |
| Sugars | 10% of energy ÷ 4 kcal/g | **diabetes** → 5% | WHO (free sugars) |
| Salt | 5 g | **hypertension / heart disease** → 3.75 g (1,500 mg sodium) | WHO; AHA |
| Total fat | 30% of energy ÷ 9 kcal/g | — | WHO |
| Saturated fat | 10% of energy ÷ 9 kcal/g | **high cholesterol / heart disease** → 6% | WHO; AHA |
| Protein (minimum target, not a limit) | 0.83 g × body weight (kg) | — | ICMR-NIN |
| Fibre (minimum target) | 25 g | — | WHO |

Note: OFF lists *total* sugars, while WHO's limit is for *free* sugars. Using total sugars is a cautious approximation, and the app says so.

**Traffic lights per 100 g** (UK FSA front-of-pack thresholds):
| | 🟢 Low | 🟡 Medium | 🔴 High |
|---|---|---|---|
| Sugars | ≤ 5 g | 5–22.5 g | > 22.5 g |
| Fat | ≤ 3 g | 3–17.5 g | > 17.5 g |
| Saturated fat | ≤ 1.5 g | 1.5–5 g | > 5 g |
| Salt | ≤ 0.3 g | 0.3–1.5 g | > 1.5 g |

**Scan-time warning**, shown on product details:
1. **Share of daily limit per person:** the pack's nutrient amount **÷ household size**, compared with the daily limit. This matches how Insights counts (§8.6). Example for a household of 1: "This pack has 45 g sugar = **90%** of your daily limit." For larger households: "Shared between 3 people, this pack is **30%** of each person's daily sugar limit."
2. A **warning banner** appears if any limited nutrient's per-person share (step 1) is **≥ 50%** of the daily limit, **or** the product is 🔴 High for a nutrient tied to one of the user's conditions (e.g. 🔴 sugar + diabetes).
3. A **weekly check:** if adding this pack would push the current week's per-person daily average above the limit, show "Buying this puts your weekly sugar above your limit."
4. If no profile exists yet, only the traffic lights are shown, with a prompt to set up a profile.

### 8.6 Insights (F11)

The user picks a period: **This week / This month / Custom**. All values come from SQL queries on `purchases` that skip deleted rows.

1. **Spending:** the total in NPR and a bar chart by category, compared with the previous period.
2. **Nutrition pie chart:** how energy splits between carbohydrate, protein and fat (grams × 4/4/9 kcal) across the purchases in the period.
3. **Limit bars:** for each nutrient, **per-person daily average** = total in the period ÷ household size ÷ days in the period, drawn as a bar against the limit (green under 80%, amber 80–100%, red above 100%).
4. **Missing data:** purchases with unknown nutrition are left out of the nutrition figures, with a note such as "3 items had no nutrition data."

### 8.7 Health tips (F12)

A simple rules table in `features/insights/tips_engine.dart`, where each rule has a condition, a tip text and a source. Examples:

| Trigger | Tip |
|---|---|
| sugar avg > limit | "Your sugar is above your limit. Try swapping sweetened drinks for water or plain tea." |
| sugar avg > limit **and** diabetes | "High sugar matters more with diabetes. Check with your doctor about safe amounts." |
| salt avg > limit | "Instant noodles and namkeen are often high in salt. Try having them less often." |
| sat fat avg > limit + high cholesterol | "Choose oils low in saturated fat, such as mustard or sunflower oil, over ghee or vanaspati." |
| fibre avg < target | "Add more vegetables, dal and whole grains." |

Every tips screen shows: **"General information, not medical advice. Consult a health professional."**

### 8.8 Optional cloud sync (F13)

**Principle:** the local database is always the source of truth. `SyncService` is the only part that talks to Supabase.

**Setting up a backend (documented in the README):**
1. Create a free project at supabase.com.
2. Open the SQL editor and run `supabase/schema.sql`, which creates the tables and **Row Level Security** policies (`user_id = auth.uid()`).
3. In the app, go to Profile → Cloud sync → enter the **project URL and anon key** → Test connection → sign up or sign in with email and password.

**What syncs:** `health_profile`, `purchases` and custom `products`. The OFF cache and `sync_state` don't.

**Two timestamps, two jobs:**
- `updated_at` (set by the device when the user edits) decides **which version is newer** when merging.
- `server_updated_at` (set by Supabase with a `BEFORE INSERT OR UPDATE` trigger to `now()`) decides **what a device still needs to pull**.

Why: pulling by `updated_at` loses offline edits. If phone B edits at 10:00 while offline, phone A syncs at 11:00, and B pushes at 12:00, a pull for "`updated_at` > 11:00" never returns B's 10:00 edit. `server_updated_at` would be 12:00, so A receives it.

**Sync algorithm (the newest edit wins):**
1. **Push:** read local rows with `updated_at > last_push_at`, upsert them to Supabase in batches with the `user_id` added, then set `last_push_at`. The server trigger stamps `server_updated_at`. The upsert must **not overwrite a newer remote row**: use an RPC or a conditional upsert that only updates when the incoming `updated_at` is newer.
2. **Pull:** read remote rows with `server_updated_at > last_pull_cursor`, ordered by `server_updated_at`. For each one, write it locally only if its `updated_at` is newer than the local copy or there is no local copy. Then set `last_pull_cursor` to the **highest `server_updated_at` received** (a server time, never the device clock).
3. **Deletions** sync as rows with `deleted_at` set.
4. **When sync runs:** on app start, after sign-in, 5 seconds after any local change (repeated changes reset the timer), when the internet comes back, and from a manual **"Sync now"** button.
5. **Failures:** never block the app. Unsent changes stay local and are retried next time. Settings shows "Last synced: <time>" or the error.

**Privacy:** sync is **off by default**. Before the first sync, the app explains what will be uploaded. Signing out leaves local data in place. "Delete cloud data" removes the user's rows from the server.

**Known limitation:** deciding which edit is newer still relies on the phones' clocks. Two devices editing the **same item** within seconds of each other, or a phone with a badly wrong clock, may resolve the wrong way. (Missing edits is no longer a risk, because pulling uses the server's clock.) This is acceptable for v1 and documented.

---

## 9. Error handling

| Situation | Behaviour |
|---|---|
| Camera permission denied | Explain why it's needed, show an "Open settings" button, and offer manual barcode entry |
| No internet during lookup | Use the cached copy if there is one; otherwise offer manual product entry |
| Product not found in OFF | Open the manual product form with the barcode filled in |
| OFF returns partial nutrition | Show missing values as "—", leave them out of limit calculations, and say so |
| OCR finds no date | "Couldn't read a date" → the manual picker opens |
| OCR finds several dates | Show all candidates labelled MFD or EXP and let the user pick |
| Notification permission denied | The app works normally; a banner on Purchases explains that reminders are off |
| Invalid Supabase URL or key | "Test connection" fails with a clear message, and nothing is saved |
| Sync error or expired session | Show a status in settings and retry later; ask to sign in again if needed |
| Database schema change in a new version | Drift `schemaVersion` + `MigrationStrategy`, so user data is never wiped |
| Unexpected exceptions | Caught at the repository level, with a friendly message shown (SnackBar) and details logged in debug builds |

---

## 10. Testing

| Level | What | How |
|---|---|---|
| Unit | Date parser (AD, BS, two-digit years, month names, MFD + N months, **Devanagari digits**, **BS day 32**), BS↔AD conversion, expiry status rules, limit calculator for each condition, **household-adjusted pack share**, traffic lights, tips rules, sync merge logic (newer wins, deletes, **an offline edit pushed after another device's pull is still received**), **notification ID pairs** | `flutter_test`, plain Dart |
| Repository | Product cache → OFF fallback, purchase CRUD, aggregation queries | Drift in-memory database (`NativeDatabase.memory()`), mocked OFF client (`mocktail`) |
| Widget | Product details warning banner, add-purchase sheet validation, expiry status chips | `testWidgets` |
| Manual | Full flow: scan → buy → expiry → insights → notification → sync between two emulators | Android emulator (`Pixel_7_Pro`) + a **real phone for camera scanning** |

Camera tip: the Android emulator can use your laptop webcam (AVD settings → Advanced → Camera back = Webcam0), but barcode and OCR testing is much more reliable on a real phone over USB or wireless debugging.

---

## 11. Step-by-step build plan (about 26 working days)

Each day ends with the app running and the tests passing. Sync is scheduled **last on purpose**: if it slips, you still have a complete local app to demo.

**Scope cut rule:** if Day 16 isn't finished by the end of calendar week 3, **F13 (cloud sync) moves to post-MVP**. Days 17–21 then go to hardening, documentation and the release.

### Week 1: Foundation, scanning and lookup

**Day 1: Project setup**
1. ✅ Project created (`kindim`, with `android/` and `ios/`). **Decide the app ID now:** it is currently `com.kindim.kindim` (`android/app/build.gradle.kts`, `namespace` and `applicationId`). If you want `io.github.<your-username>.kindim`, change it before the first release, because it can't change once the app is published.
2. `git init`, add a `LICENSE` (GPL-3.0), a `README.md` and a `.gitignore`, and push to a public GitHub repo.
3. Add the packages (`flutter pub add drift drift_flutter openfoodfacts mobile_scanner google_mlkit_text_recognition nepali_utils flutter_riverpod go_router fl_chart flutter_local_notifications timezone supabase_flutter connectivity_plus flutter_secure_storage shared_preferences uuid`, and `flutter pub add -d drift_dev build_runner mocktail`).
4. `minSdk`: Flutter's default (`flutter.minSdkVersion` in `android/app/build.gradle.kts`) is already above 21. After adding the packages, build once. If any plugin requires a higher value (e.g. `flutter_secure_storage` may need 23+), set it explicitly. Add the `CAMERA` and `POST_NOTIFICATIONS` permissions to `AndroidManifest.xml`.
5. Create the folder structure from §6.2, the theme, `go_router` with the 4 tabs, and placeholder screens.
   - **Replace `test/widget_test.dart`:** it tests the template counter app and fails once `main.dart` changes. Replace it with a smoke test that checks the app starts and shows the 4 tabs.
6. Optional: a GitHub Actions workflow running `flutter analyze` and `flutter test`.

**Day 2: Database**
1. Define the Drift tables from §7, including UUIDs, `updated_at` and `deleted_at`, the **local `notif_id`** on purchases, the **partial unique index** on `products.barcode`, and `last_pull_cursor` in `sync_state`. Adding them now avoids a migration later.
2. Run `dart run build_runner build`.
3. Add a database provider (Riverpod) and an in-memory database for tests.
4. Unit test: insert, read and soft-delete for each table.

**Day 3: Barcode scanning**
1. Scan screen with `MobileScanner`, a viewfinder overlay, a torch toggle and repeat-read protection.
2. Manual barcode entry dialog.
3. Handle camera permission (§9).
4. Test on a real phone.

**Day 4: Product lookup**
1. Set up the OFF client (user agent, country = Nepal, language = English).
2. `ProductRepository`: cache → OFF → manual fallback, including the 30-day freshness rule.
3. Map OFF categories to the 8 app categories.
4. Repository tests with a mocked OFF client.

**Day 5: Product details and manual entry**
1. Product details screen: header, nutrition table (per 100 g and per pack), traffic lights.
2. Manual product form with validation, saved as `source = custom`.
3. "Recent scans" list on the Scan tab.

### Week 2: Purchases and expiry

**Day 6: Purchases**
1. `PurchaseRepository` (add, edit, soft delete, mark consumed, watch the list).
2. Add-purchase bottom sheet (quantity, price, copy of the nutrition).

**Day 7: Purchased list**
1. Purchases tab grouped by status (Expired / Expiring soon / Safe / No date).
2. Swipe actions (consumed / delete with undo) and filters.

**Day 8: Dates in BS/AD**
1. `core/dates`: BS↔AD helpers using `nepali_utils`, and display formatting based on the user's preference.
2. Manual date picker with a BS/AD toggle.
3. "Manufacture date + N months" calculation.
4. Unit tests.

**Day 9: Expiry OCR**
1. Capture screen: take a photo, then run `TextRecognizer` with **both Latin and Devanagari scripts** and combine the text.
2. `date_parser.dart` (§8.3): Devanagari digit normalisation, keywords, patterns, BS detection (with BS day/month validation, including day 32), choosing between candidates.
3. Confirmation dialog.
4. Many unit tests, using real packet text samples photographed at a local shop.

**Day 10: Expiry status and reminders**
1. Status rules + coloured chips across the app.
2. Notification setup (timezone `Asia/Kathmandu`), scheduling and cancelling per purchase using the `notif_id * 2` / `notif_id * 2 + 1` IDs (§8.4), rescheduling on app start.
3. Notification permission flow.
4. Manual test with a near-future date.

### Week 3: Health profile, warnings, insights and tips

**Day 11: Health profile**
1. Profile screen and repository (single row).
2. Onboarding prompt after the first scan if no profile exists.

**Day 12: Daily limits**
1. `nutrition_rules.dart` with every rule and source from §8.5.
2. `LimitsCalculator`, with unit tests for each condition combination.

**Day 13: Scan-time warnings**
1. Share of daily limit per person (pack ÷ household size) on product details.
2. Warning banner rules + weekly check (query this week's purchases).
3. Widget tests for the banner.

**Day 14: Insights queries**
1. SQL aggregation queries for spending by category, energy split and per-person daily average per nutrient, for a chosen period.
2. Repository tests with sample data.

**Day 15: Insights charts**
1. Period selector, spending bar chart, nutrition pie chart, limit bars (`fl_chart`).
2. Empty and missing-data states.

**Day 16: Tips + polish**
1. `tips_engine.dart` rules table + tips cards + medical disclaimer.
2. Settings: BS/AD preference, days counted as "expiring soon", reminder time.

### Week 4: Cloud sync, testing and release

**Day 17: Supabase schema**
1. Write `supabase/schema.sql`: tables mirroring §7 with added `user_id` and **`server_updated_at`** columns. Add a `BEFORE INSERT OR UPDATE` trigger that sets `server_updated_at = now()`, an index on `(user_id, server_updated_at)`, RLS policies, the soft-delete columns, and an upsert function that only overwrites when the incoming `updated_at` is newer. Leave out the local-only `notif_id`.
2. Create your own free Supabase project and run the schema.

**Day 18: Backend settings + auth**
1. Sync settings screen: URL and anon key fields, "Test connection", save to secure storage.
2. Sign up, sign in and sign out with `supabase_flutter` (email and password).
3. Privacy notice before enabling sync.

**Day 19: SyncService, push and pull**
1. Push and pull as in §8.8, with `sync_state` tracking.
2. Merge logic as a pure function, unit tested (newer wins, deletes, rows missing on one side). Pull uses `last_pull_cursor` (server time), never the device clock.

**Day 20: Sync triggers + status**
1. Triggers: app start, sign-in, 5 seconds after a local change, internet back, manual button.
2. "Last synced" status and error display. "Delete cloud data" option.

**Day 21: Two-device sync test**
1. Run two emulators (e.g. `Pixel_7_Pro` and `Medium_Phone_API_37.0`) on the same account.
2. Test adding, editing and deleting on each device, offline edits, and a conflicting edit. **Must pass:** phone B edits offline → phone A syncs → phone B comes online and syncs → phone A syncs again and receives B's edit.
3. Fix bugs.

**Days 22–23: Hardening**
1. Go through every row of the error table in §9.
2. Test on a real phone in a shop: scanning, lighting, OCR on real packets.
3. Performance check with 500+ purchases.

**Day 24: Documentation**
1. README: features, screenshots, build steps, how to set up Supabase, OFF data attribution (ODbL), medical disclaimer, known limitations.
2. `CONTRIBUTING.md` + "good first issue" labels for the postponed features.

**Day 25: Release build**
1. App icon and name, `flutter build apk --release` (set up signing).
2. Publish the APK on GitHub Releases. Optionally submit to F-Droid later.

**Day 26: Spare time + demo preparation**
1. Spare day for slipped work.
2. Demo script: scan a high-sugar snack → warning → buy → scan an expiry date in BS → insights → sync to a second device.

---

## 12. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Many Nepali products missing from OFF | Manual entry + local cache; contributing back to OFF planned for v1.1 |
| OCR misreads dates on curved or shiny packets | Always confirm with the user; the manual picker is one tap away |
| Sync takes longer than planned | It's scheduled last; the local app is complete without it. Apply the **scope cut rule** (§11): if Day 16 isn't done by the end of week 3, sync becomes post-MVP |
| OCR misses BS dates printed in Nepali numerals | Devanagari recognizer + digit normalisation (§8.3); the manual picker is the fallback |
| Supabase free project pauses after a week of inactivity | Each user brings their own project; the app keeps working locally while it's paused |
| Nutrition limits misunderstood as medical advice | Disclaimers, cited sources, cautious wording |
| Purchases ≠ consumption | Household size + "mark consumed"; results labelled as estimates |

---

## 13. Future work (after the MVP)

1. **Contribute to Open Food Facts:** submit products users added manually (requires an OFF account).
2. **OCR of nutrition labels:** fill in the manual product form from a photo.
3. **Medicines:** scanning, expiry and dosage reminders, using OCR and data entered by users.
4. **Nepali language** interface and Nepali keywords in the date parser.
5. **JSON export/import** for users who don't use sync.
6. **Better sync conflict handling** (server timestamps or per-field merging).
7. **iOS build** (needs a Mac or a cloud Mac CI service).
8. **AI-assisted tips**, optional and opt-in, with clear data disclosure.
9. **Shopping list** and "already have this at home" warnings while scanning.

---

## 14. Licensing and disclaimers

- **App code:** GPL-3.0.
- **Product data:** © Open Food Facts contributors, licensed under ODbL. Attribution is shown in the app's About screen and in the README.
- **Medical:** Kindim gives general nutrition information based on public guidelines (WHO, ICMR-NIN, AHA, UK FSA). It is **not medical advice**. Users with health conditions should consult a health professional.
- **Food safety:** expiry status reflects the printed date only and can't detect spoilage.

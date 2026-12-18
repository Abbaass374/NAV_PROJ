# Campus Nav: Implementation Plan (Flutter)

> Graduation project: a navigation app for one university campus.
> **Status (2026-12-18): this full-release plan is on hold.** The first-semester demo is built from a smaller plan:
> design `docs/superpowers/specs/2026-12-18-demo-signin-maps-design.md`, build plan and progress `docs/superpowers/plans/2026-12-18-demo-signin-maps-plan.md`.
> Differences that matter if this plan is picked up again: Firebase packages are pinned to the 4.x/6.x line (iOS build conflict with Google sign-in on Flutter 3.44), Google Maps lives on the `maps` branch until the Maps keys exist, and Cloud Functions, Sentry, App Check, universal links and Maestro aren't part of the demo.
> Last updated: 2026-12-17
>
> **Change (2026-12-17):** moved from Expo / React Native + Clerk + Convex to **Flutter + Firebase + Riverpod**, and the work is now split into two phases:
> - **Phase 1, a 2-week demo** that runs on iOS and Android.
> - **Phase 2**, which finishes the rest of v1.

---

## 1. What we're building

A student arrives on campus, signs in with Google (Apple comes in phase 2) and picks a destination: a building, lab, cafeteria, office and so on. In phase 2 they also get walking directions on Google Maps to the right building entrance. At the entrance they scan a QR code, which opens that building's screen in the app. Every visit is saved to their history.

**The one thing it must do well:** get the user from where they're standing to the right entrance, then into that building's details through the QR code.

### Scope

| Phase 1: Demo (2 weeks) | Phase 2: finish v1 (about 8 weeks) | Out of scope for v1 |
|---|---|---|
| Google sign-in (Firebase Auth) | Apple sign-in | AR navigation |
| Onboarding: role, faculty, major, language | Optional university email confirmed by a code | Indoor floor maps and indoor routing (model still to be decided) |
| Home: search (Arabic and English), category chips, map with pins, recent visits | Outdoor walking navigation and arrival detection | AI features, Trigger.dev |
| Place details and building screen | Universal links (phone camera → app) and the fallback web page | Admin dashboard |
| "Directions" button that opens Google Maps (small add-on, if time allows) | Delete account | Background location or geofencing |
| In-app QR scanner → building screen → visit recorded | History filters | SMS codes |
| Visit history: view, delete one, clear all | Remaining campus data (30+ buildings) | Public App Store or Play Store release |
| English and Arabic with full right-to-left layout | Sentry, Maestro E2E, dev/prod flavors, App Check | Product analytics |
| iOS and Android on real devices | Offline check, on-campus field test | |
| 5–8 buildings of campus data | | |

### Definition of done: Phase 1 (demo, end of week 2)
On **a real iPhone and a real Android phone**, a user can:
sign in with Google → onboard (role, faculty/major, language) → search in Arabic or English → see results on the map → open a place and its building → scan a printed entrance QR inside the app → see the visit in history → delete it. Switching to Arabic makes every screen right-to-left.

Also required: the `flutter test` unit tests for `qr_link`, `arabic_normalize` and `search` pass, and the Firestore rules tests pass on the emulator.

### Definition of done: v1 (end of phase 2)
On **real iOS and Android devices on campus**, a user can:
sign in with Google or Apple → onboard (including a verified university email) → search in Arabic or English → walk to a building and have arrival detected → scan the entrance QR (with the app's scanner **or** the phone camera) → see the visit in history → delete it → delete their account.

Also required: all test suites pass, the Maestro happy-path flows pass, and Sentry receives events from release builds.

---

## 2. Tech stack

> ⚠️ Confirm each **exact version** on pub.dev or the official docs on the day we set up the project. The newest stable Flutter release we could confirm on 2026-12-17 was **3.44**. Use the newest stable version available at setup.

| Area | Choice | Phase | Notes |
|---|---|---|---|
| App framework | **Flutter** (latest stable) + Dart 3, `flutter_lints` | 1 | One codebase for iOS and Android. |
| State management | **Riverpod 3** (`flutter_riverpod`) | 1 | Providers for auth state, the user profile, campus data, visits and locale. Streams come from Firestore snapshots. |
| Navigation | **`go_router`** | 1 | Auth and onboarding redirects, tab shell (`StatefulShellRoute`), and deep-link routes in phase 2. |
| Builds | **Local builds**: Xcode (iOS), Gradle / Android Studio (Android) | 1 | iOS builds need a Mac. Flavors (`dev`, `prod`) come in phase 2. |
| Distribution | iOS: **TestFlight, internal testers** (no beta review needed) or install straight from Xcode. Android: APK or Firebase App Distribution | 1 | |
| Auth | **Firebase Auth** + `google_sign_in`; `sign_in_with_apple` in phase 2 | 1 / 2 | Email and password sign-in is turned on **only in the dev project**, for E2E tests. `google_sign_in` v7 changed its API, so follow the current docs. |
| Database | **Cloud Firestore** (`cloud_firestore`) + **security rules** | 1 | Offline persistence is on by default on mobile: it caches campus data and queues visit writes. |
| Server code | **Cloud Functions for Firebase** (2nd gen, TypeScript) | 2 | Only where a secret or admin access is needed: Routes API, university email codes, delete account. Requires the **Blaze** plan. The demo needs no functions. |
| Abuse protection | **Firebase App Check** (App Attest on iOS, Play Integrity on Android) on callable functions | 2 | Protects the paid Routes API. |
| Maps | **`google_maps_flutter`** | 1 | Needs Maps SDK for iOS and Android keys, restricted to our bundle and package IDs. |
| Routing | **Google Routes API** (`computeRoutes`, `travelMode: WALK`), called **only from a callable function** | 2 | The server key never ships in the app. Use a minimal field mask. |
| Location | **`geolocator`**, **foreground only** | 2 | No background permission. (Optional in the demo: the "my location" dot on the map.) |
| QR | **`mobile_scanner`** | 1 | |
| Open Google Maps | `url_launcher` | 1 | For the "Directions" button. |
| Universal links | A small static site on **Firebase Hosting** (AASA + `assetlinks.json` + fallback page) | 2 | **Don't use Firebase Dynamic Links**, which has been shut down. |
| i18n | `flutter_localizations` + `intl` + **gen-l10n** (ARB files) | 1 | Arabic and English, right-to-left. |
| Monitoring | `sentry_flutter` + `sentry_dart_plugin` (uploads debug symbols and obfuscation maps) | 2 | |
| Email (university code) | A transactional email API (e.g. Resend) called from a function | 2 | |
| Tests | `flutter_test` + `mocktail`; **Firebase Emulator Suite** + `@firebase/rules-unit-testing`; **Maestro** (E2E, supports Flutter) | 1 / 2 | |

**Why not Clerk + Convex any more:** Clerk's Flutter SDK is still in beta (0.0.x, with breaking changes expected before 1.0), and Convex has no official Flutter client, only community packages. Firebase's Flutter SDKs (FlutterFire) are official and stable.

---

## 3. Architecture

```
┌──────────────────── Mobile app (Flutter) ─────────────────────────┐
│  go_router screens ─ Riverpod providers ─ gen-l10n (EN/AR, RTL)    │
│  firebase_auth (Google, Apple*) ─ cloud_firestore (offline cache)  │
│  google_maps_flutter  mobile_scanner  geolocator*  Sentry*         │
└──────────┬───────────────────────────┬────────────────────┬───────┘
           │ reads/writes (rules)      │ callable fns*      │ universal link*
           ▼                           ▼                    │ https://<domain>/b/…
┌──────── Firestore ─────────┐  ┌──── Cloud Functions* ─────────────┐   ▼
│ campus collections (read)  │  │ computeWalkingRoute ─► Routes API │  Firebase Hosting
│ users/{uid} (+ visits)     │  │ sendUniEmailCode / verifyUni…     │  (AASA, assetlinks,
│ security rules enforce     │  │ deleteAccount (Admin SDK)         │   "get the app" page)
│ ownership + validation     │  │ App Check enforced                │
└────────────────────────────┘  └───────────────────────────────────┘
   ▲ tools/import-campus.ts (Admin SDK, upsert by code)      * = phase 2
```

**Where business logic runs:**
- **Firestore security rules:** ownership (a user reads and writes only `users/{their uid}` and its visits), field validation, onboarding validation (the major must belong to the chosen faculty), and blocking writes to server-only fields.
- **Cloud Functions (phase 2):** verifying the university email, calling the Routes API with a per-user rate limit, deleting accounts.
- **Admin script:** importing campus data.
- **App:** search (on the phone, over the campus data it has loaded), merging duplicate visits, parsing QR links, choosing the nearest entrance, and arrival detection (phase 2).
- **The app is never trusted for:** `uniEmailVerified`, `role` changes after onboarding, or which user a write belongs to. The rules always check `request.auth.uid` against the document path.

---

## 4. Project layout (target)

```
/
├─ lib/
│  ├─ main.dart                        # Firebase.initializeApp, ProviderScope, (Sentry in phase 2)
│  ├─ firebase_options.dart            # generated by `flutterfire configure`
│  ├─ app/
│  │  ├─ app.dart                      # MaterialApp.router, locale + localizations, theme
│  │  └─ router.dart                   # go_router: auth gate, onboarding redirect, tab shell
│  ├─ features/
│  │  ├─ auth/                         # welcome_screen, auth_repository (Google; Apple in phase 2)
│  │  ├─ onboarding/                   # role, academic (faculty → major, year, DOB), language; uni_email (phase 2)
│  │  ├─ campus/                       # models (Building, Entrance, Place, Faculty, Major), campus_repository
│  │  ├─ home/                         # home_screen: search, chips, map, recent visits
│  │  ├─ place/                        # place_screen (+ "Directions"; "Navigate" in phase 2)
│  │  ├─ building/                     # building_screen: places by floor, indoor placeholder
│  │  ├─ qr/                           # scan_screen; qr_entry_screen (/b/:building/e/:entrance)
│  │  ├─ history/                      # history_screen, visits_repository
│  │  ├─ settings/                     # language, profile, sign out; delete account (phase 2)
│  │  └─ navigation/                   # phase 2: navigate_screen, routes_service
│  ├─ core/
│  │  ├─ geo.dart                      # haversine, nearest entrance, distance-to-polyline
│  │  ├─ arrival.dart                  # phase 2: arrival detector (pure, testable)
│  │  ├─ qr_link.dart                  # parse/build https://<domain>/b/{b}/e/{e}
│  │  ├─ arabic_normalize.dart         # search normalization
│  │  ├─ search.dart                   # client-side search over places
│  │  └─ widgets/                      # shared UI (RTL-safe)
│  └─ l10n/app_en.arb  app_ar.arb      # all text; Dart code generated by gen-l10n
├─ test/                               # flutter_test unit and widget tests
├─ android/  ios/                      # native projects (Maps keys, URL schemes, App Links/AASA in phase 2)
├─ firestore.rules  firestore.indexes.json  firebase.json  .firebaserc
├─ functions/                          # phase 2, TypeScript
│  └─ src/{index,routes,uniEmail,account}.ts
├─ data/                               # SOURCE OF TRUTH for campus data
│  ├─ campus.json                      # bounding box, default center, uni email domains (public list)
│  ├─ faculties.csv  majors.csv
│  └─ buildings.csv  entrances.csv  places.csv
├─ tools/                              # Node + TypeScript
│  ├─ import-campus.ts                 # validate CSVs → upsert into Firestore by code (Admin SDK)
│  ├─ generate-qr.ts                   # entrances.csv → printable QR sheets (PNG/PDF)
│  └─ test/                            # rules tests (emulator) + CSV validation tests
├─ web/                                # phase 2: Firebase Hosting site
│  ├─ .well-known/apple-app-site-association
│  ├─ .well-known/assetlinks.json
│  └─ b/index.html                     # "Open in app / Download" fallback
├─ e2e/                                # phase 2: Maestro flows
├─ pubspec.yaml  l10n.yaml  analysis_options.yaml
└─ plan.md
```

---

## 5. Data model (Firestore)

Document IDs for campus data **are the codes**. Documents refer to each other by code, not by generated ID.

```
faculties/{facultyCode}      { name: {en, ar} }
majors/{majorCode}           { facultyCode, name: {en, ar} }

buildings/{buildingCode}     { name: {en, ar}, description?: {en, ar},
                               lat, lng, hasIndoorMap }
entrances/{entranceCode}     { buildingCode, name: {en, ar}, lat, lng,
                               isMain, isAccessible }
places/{placeCode}           { buildingCode?, name: {en, ar},
                               category: lab | cafeteria | lecture_hall | office | facility | other,
                               floor?, roomNumber?,
                               lat?, lng?,               // for outdoor places
                               keywords?: string[] }     // synonyms in Arabic and English

users/{uid}                  { name, email,
                               role?: student | staff | visitor,
                               facultyCode?, majorCode?, yearOfStudy?,
                               dateOfBirth?,             // ISO date; age is calculated from it
                               uniEmail?, uniEmailVerified,   // set ONLY by functions (phase 2)
                               locale: en | ar,
                               onboardingComplete, createdAt }

users/{uid}/visits/{clientRequestId}                     // doc ID = idempotency key
                             { buildingCode, placeCode?, entranceCode?,
                               source: outdoor_arrival | qr_scan | indoor_complete,
                               visitedAt (server timestamp), updatedAt }

// Phase 2, server-only (rules deny all client access):
uniEmailCodes/{uid}          { email, codeHash, expiresAt, attempts }
rateLimits/{uid}             { windowStart, count }

// Future (indoor, not in v1): buildings/{code}/floors, indoorNodes, indoorEdges.
```

**Index:** `visits` composite index on (`buildingCode` ASC, `visitedAt` DESC), used by the merge check. Kept in `firestore.indexes.json`.

**Rules**
- `code` values are stable, human-readable IDs, such as `ENG-A` or `ENG-A-E2`. They're used in CSV files, QR URLs and imports, so **they must never be renamed once QR codes are printed.** Entrance codes are unique across the whole campus (the importer checks this).
- **Visits are idempotent:** the app writes `users/{uid}/visits/{clientRequestId}` with `set`, so a retry overwrites the same document instead of adding a new one.
- **Merging duplicates (ASSUMPTION):** before writing, the app looks for a visit to the same building in the last **30 minutes**. If it finds one, it updates that visit (keeping the most specific `placeCode` and `entranceCode`) instead of adding one. Without this, arriving outdoors and then scanning the QR would create two entries. Writes go straight to Firestore, so they queue offline.
- The app never creates the user document through a function. On first sign-in the app creates `users/{uid}` itself if it doesn't exist (the rules force `uniEmailVerified == false` and `onboardingComplete == false`). This removes the webhook race the old Clerk design had.

### Firestore security rules (summary)
- Campus collections (`faculties`, `majors`, `buildings`, `entrances`, `places`): **read** if signed in; **no client writes** (the import script uses the Admin SDK).
- `users/{uid}`: read and write only when `request.auth.uid == uid`.
  - The client can **never** write `uniEmailVerified` (it must stay `false` or unchanged).
  - Setting `onboardingComplete: true` is allowed only if `role` is valid. For students and staff, `facultyCode` and `majorCode` must also exist, and `get(/majors/$(majorCode)).data.facultyCode == facultyCode`.
  - After onboarding, `role` can't change. Only `locale`, `yearOfStudy` and `dateOfBirth` stay editable.
- `users/{uid}/visits/{id}`: the owner can read, create, update and delete. On create and update, `source` must be in the allowed list, `buildingCode` must exist (`exists(/buildings/...)`), and `visitedAt == request.time` on create.
- `uniEmailCodes`, `rateLimits`: no client access at all.

---

## 6. Key flows (detailed)

### 6.1 Sign-in and onboarding
1. `welcome_screen`: "Continue with Google" (phase 1) and "Continue with Apple" (phase 2, shown with Apple's styling on iOS). Uses Firebase Auth with the `google_sign_in` credential.
   - Setup to get right on day 2: register the Android **SHA-1/SHA-256** fingerprints (debug and release) in Firebase, and add the iOS **reversed client ID URL scheme** to `Info.plist`.
2. After sign-in, `auth_repository` creates `users/{uid}` if it's missing, using `name` and `email` from the Firebase user, `locale` from the device, and `onboardingComplete: false`.
3. Auth gate in `router.dart` (`redirect` driven by Riverpod auth and profile providers):
   - signed out → `/welcome`
   - signed in but `!onboardingComplete` → `/onboarding/...`
   - otherwise → home tabs.
4. Onboarding steps:
   - **Role** (required).
   - **Academic** (students and staff): faculty (required), then major filtered by faculty (required); year of study and date of birth are optional. Visitors skip this step.
   - **University email** *(phase 2, optional, skippable)*:
     1. The app calls the `sendUniEmailCode({ email })` function.
     2. The function checks that the domain is in `UNI_EMAIL_DOMAINS`, rate limits the request, stores a **hashed** 6-digit code (10-minute expiry, 5 attempts) in `uniEmailCodes/{uid}`, and emails the code.
     3. The user enters the code, and the app calls `verifyUniEmailCode({ code })`.
     4. That function sets `uniEmail` and `uniEmailVerified: true` with the Admin SDK.
   - **Language** (defaults to the device locale).
5. The last step writes the profile with `onboardingComplete: true`. The **security rules** validate it (see §5).

### 6.2 Home and search
- The campus repository loads `buildings`, `entrances` and `places` (a few hundred documents) once and keeps them in a Riverpod provider. It indexes them for search. Firestore's offline cache keeps them available on later launches.
- **Search runs on the phone:** normalise the query and the names in both languages plus keywords.
  - For Arabic: remove diacritics and tatweel; treat أ/إ/آ as ا, ى as ي and ة as ه; convert Arabic-Indic digits to 0–9.
  - Matching ranks exact > prefix > substring.
- Category chips filter the results. The map (`google_maps_flutter`) shows markers for the filtered results. A "Recent visits" strip shows the last 5 buildings or places.
- **Place details:** name, category, building, floor and room. A **"Directions"** button opens Google Maps walking directions to the building's main entrance (`https://www.google.com/maps/dir/?api=1&destination=<lat>,<lng>&travelmode=walking`). In phase 2 this button becomes the fallback, and in-app "Navigate" is the main action.

### 6.3 Outdoor navigation *(phase 2)*
1. Ask for **foreground** location permission with `geolocator` (and explain why). If it's refused, show the destination pin and the "Open in Google Maps" fallback.
2. Destination entrance = **the entrance nearest the user in a straight line** (ASSUMPTION). The user can switch to the main or accessible entrance.
3. `computeWalkingRoute({ origin, entranceCode })` is a callable function with **App Check enforced**.
   - It checks a per-user rate limit (about 30 per hour, kept in `rateLimits/{uid}` in a transaction).
   - It calls Routes API `computeRoutes` with `travelMode: "WALK"` and a minimal field mask: `routes.polyline.encodedPolyline,routes.distanceMeters,routes.duration`.
   - It returns the encoded polyline, distance and duration.
4. The app decodes and draws the polyline (a `Polyline` on the map) and follows the user's location (about every 5 m or 2 s, `LocationSettings(distanceFilter: 5)`).
5. **Reroute** if the user is more than 40 m from the polyline, at most once every 30 s.
6. **Arrival** (`core/arrival.dart`): distance to the entrance ≤ **25 m**, with GPS accuracy ≤ 30 m, for **2 readings in a row**.
   - The app then records a visit with `source: "outdoor_arrival"`.
   - It shows an arrival sheet: "You've arrived at {building}. Scan the QR code at the entrance."
7. If the Routes API fails, draw a straight dashed line to the entrance and show the distance. If Google's route ends far from the entrance (because of campus paths Google doesn't know), finish with a straight dashed line.

### 6.4 QR codes and universal links
- **URL format (fixed once printed):** `https://<DOMAIN>/b/{buildingCode}/e/{entranceCode}`
- `core/qr_link.dart` parses and validates it. It accepts only our domain and only codes that exist in the campus data.
- **In-app scan (phase 1):** `scan_screen` (`mobile_scanner`) → parse → `context.go('/b/:building/e/:entrance')`.
- **Phone camera (phase 2):** iOS associated domains (`applinks:<DOMAIN>`) and Android App Links (`autoVerify` intent filter for `/b/*`). go_router receives the path and opens the same `qr_entry_screen`. If the app isn't installed, `web/b/index.html` on Firebase Hosting shows the download options.
- **`qr_entry_screen`:**
  - Records a visit (`source: "qr_scan"`, with `entranceCode`).
  - If the user isn't signed in (phase 2 deep links), it saves the target path, sends them through sign-in, then continues to the same place.
  - It then replaces itself with `/building/:code`.
- **Building screen:** name, description, places grouped by floor (tap → place details), and an "Indoor map coming soon" card where the indoor model will go.
- `tools/generate-qr.ts` reads `entrances.csv` and outputs a printable sheet per entrance: the QR (error correction level Q), the building name in Arabic and English, the entrance name and a short URL.
- **Demo QR codes may be thrown away.** If the domain isn't decided by the demo, print them with a placeholder domain that the app accepts in the dev build, and reprint once the domain is final.

### 6.5 History and privacy
- `history_screen` streams `users/{uid}/visits` ordered by `visitedAt` descending, in pages (`limit` + `startAfterDocument`), grouped by day (Today, Yesterday, then dates). Category filter chips come in phase 2.
- Swipe to delete a visit (`Dismissible` → delete the document). "Clear all" sits behind a confirmation and deletes in batches of up to 500 writes.
- **Delete account (phase 2):** Settings → confirmation → `deleteAccount` callable function → `recursiveDelete` on `users/{uid}` (including visits) and `uniEmailCodes/{uid}` → `admin.auth().deleteUser(uid)` → the app signs out. A backup `auth.user().onDelete` trigger cleans up the Firestore data if a user is deleted from the Firebase console.

### 6.6 Language and RTL
- All text lives in `lib/l10n/app_en.arb` and `app_ar.arb` (gen-l10n). **No hard-coded text in widgets**, from day 1.
- The locale is a Riverpod provider that feeds `MaterialApp.router(locale: ...)`. It's saved in `users/{uid}.locale` and in `shared_preferences` (for screens before sign-in). **Flutter switches the text direction right away, with no app restart.**
- Layout uses **directional widgets only**: `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`, `TextAlign.start`/`end`. Never use `left`/`right`. Direction-based icons (arrows, chevrons) must flip in RTL (`Icons.adaptive.*`, or `matchTextDirection: true` for custom icons).
- Campus data names come from `name[locale]`.
- Optional: bundle an Arabic font (such as Noto Sans Arabic or Cairo) so text looks the same on iOS and Android.

---

## 7. Environment variables and secrets

| Where | Name | Purpose |
|---|---|---|
| App, compile time (`--dart-define-from-file=env/dev.json`) | `LINK_DOMAIN` | Domain accepted by `qr_link` and used for universal links |
| | `SENTRY_DSN` (phase 2) | Sentry |
| Firebase app config | `firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist` | Generated by `flutterfire configure`. These hold public identifiers, not secrets; restrict the API keys in Google Cloud. |
| Native config, **not committed** | `MAPS_API_KEY_ANDROID` (in `android/local.properties` → manifest placeholder), `MAPS_API_KEY_IOS` (in an untracked `.xcconfig` → `Info.plist` → `AppDelegate`) | Maps SDK keys, **restricted to our package and bundle IDs** (Android: also the SHA-1 fingerprints) |
| Admin script | `GOOGLE_APPLICATION_CREDENTIALS` | Service account JSON for `import-campus.ts`. **Never commit it.** |
| Functions secrets (`firebase functions:secrets:set`), phase 2 | `GOOGLE_ROUTES_API_KEY` | Routes API (**server only**, restricted to the Routes API) |
| | `EMAIL_API_KEY` | Sends university email codes |
| Functions params (`functions/.env`), phase 2 | `UNI_EMAIL_DOMAINS` | e.g. `university.edu.eg,students.university.edu.eg` |
| Local / build machine, phase 2 | `SENTRY_AUTH_TOKEN` | Debug symbol upload (`sentry_dart_plugin`) |

Commit `env/example.json` and `.xcconfig.example`. Never commit real env files, service account keys or `local.properties`.

**Environments**
- **Phase 1:** one Firebase project, `campus-nav-dev`, used by the demo builds.
- **Phase 2:** add `campus-nav-prod`. Use Flutter **flavors** `dev` and `prod`, each with its own Firebase config files and bundle/package ID suffix. Use the **Firebase Emulator Suite** for local development and rules tests.

---

## 8. Schedule

> When there are 2 devs: **Dev A** works on the app, UI and i18n. **Dev B** works on Firebase (rules, data import), sign-in setup and QR. Campus data collection is **shared and starts on day 1.**
> If the team is new to Flutter: spend the first morning on the official Flutter "first app" codelab and the Riverpod and go_router getting-started guides, then build features with them.

### Phase 1: 2-week demo

#### Week 1: Setup, sign-in, onboarding, data
- **Day 1: Accounts and setup**
  - [ ] **Apple Developer account** ($99/yr). Enrol **today**: approval can take a day or more, and longer for organisations because they need a D-U-N-S number.
  - [ ] Google Cloud billing with a **budget alert**. Maps SDK keys for iOS and Android, restricted.
  - [ ] Firebase project `campus-nav-dev`: Auth (Google provider), Firestore.
  - [ ] Install Flutter (latest stable, after checking versions). Create the project (`com.<org>.campusnav`), `flutterfire configure`, `flutter_lints`.
  - [ ] Skeleton: Riverpod, go_router with tab shell, gen-l10n set up with `app_en.arb` and `app_ar.arb`.
  - [ ] Define the CSV templates (`data/*.csv`). Start **collecting data for 5–8 buildings**: entrance coordinates (drop pins on site), room lists, Arabic and English names.
- **Day 2: Sign-in spike (highest risk in week 1)**
  - [ ] Google sign-in working on **a real iPhone and a real Android phone** (SHA fingerprints, iOS URL scheme).
  - [ ] User document created on first sign-in.
  - [ ] First version of `firestore.rules`, with emulator tests.
- **Days 3–4: Onboarding and data import**
  - [ ] Onboarding screens: role, academic (faculty → filtered major), language. Auth/onboarding redirect.
  - [ ] Onboarding validation in the rules, plus rules tests.
  - [ ] `tools/import-campus.ts`: parse and **validate** the CSVs (unique codes, both names present, coordinates inside the campus bounding box, places and entrances refer to real buildings, majors refer to real faculties), then **upsert by code** so it can be re-run safely. Import the demo buildings.
- **Day 5: Home map**
  - [ ] Campus repository and providers.
  - [ ] Home screen with the map and markers for all places.
- **Done when:** a new user signs in with Google on both phones, finishes onboarding, and sees the demo buildings on the map.

#### Week 2: Search, QR, history, Arabic, demo builds
- **Day 6: Search and details**
  - [ ] `arabic_normalize.dart` and `search.dart`, with unit tests.
  - [ ] Search UI, category chips, place details with the "Directions" button, building screen.
- **Day 7: QR**
  - [ ] Freeze the URL format. `qr_link.dart` and its tests.
  - [ ] Scanner screen, `qr_entry_screen`, visit recording (idempotent, with the 30-minute merge).
  - [ ] `generate-qr.ts` → print QRs for 2–3 entrances.
- **Day 8: History**
  - [ ] History screen (paging, grouped by day), swipe to delete, clear all.
  - [ ] "Recent visits" strip on Home.
- **Day 9: Arabic and settings**
  - [ ] Full Arabic translation pass. RTL check of every screen (map controls, icons, swipe directions).
  - [ ] Settings: language switch, sign out.
- **Day 10: Test and ship the demo**
  - [ ] Walk the demo flow on campus with both phones, and fix bugs.
  - [ ] Release builds: Android APK (or Firebase App Distribution) and iOS through TestFlight (internal testers).
  - [ ] Rehearse the demo script.
- **Done when:** the Phase 1 definition of done (§1) is met on both phones.

**Demo cut list, if it slips (cut in this order):** "Directions" button → recent visits strip → category chips → clear all. **Arabic/RTL, QR → history, and both platforms are not cut.**

### Phase 2: Finish v1 (about 8 weeks, starting week 3)

#### Weeks 3–4: Accounts, environments, more data
- [ ] **Decide the domain.** Either a university subdomain or a bought domain on Firebase Hosting; the free `<project>.web.app` domain also works, but it ties printed QRs to that project. This blocks universal links and final QR printing.
- [ ] Firebase project `campus-nav-prod`, Flutter flavors `dev`/`prod`, Blaze plan and budget alert.
- [ ] Apple sign-in (Firebase Auth + `sign_in_with_apple`).
- [ ] University email verification functions + onboarding step + Verified badge.
- [ ] Sentry wired in (`sentry_flutter`, `sentry_dart_plugin`), with one test error in the dashboard.
- [ ] Keep collecting campus data, up to all 30+ buildings.

#### Weeks 5–7: Outdoor navigation
- [ ] `computeWalkingRoute` callable with App Check, rate limiting and error handling.
- [ ] Navigation screen: polyline, follows the user's location, rerouting, straight-line fallback.
- [ ] `arrival.dart` detector → visit recorded with `source: outdoor_arrival` (idempotent, merges duplicates).
- [ ] Handle permission refused and GPS-off states.
- **Done when:** on campus, walking to 3 different buildings records 3 `outdoor_arrival` visits with no duplicates.

#### Week 8: Universal links and final QRs
- [ ] `web/` on Firebase Hosting:
  - AASA (Team ID + bundle ID, path `/b/*`)
  - `assetlinks.json` (SHA-256 of the release signing key, plus the Play App Signing key if we ever use Play)
  - the fallback page
- [ ] Associated domains (iOS entitlements) and the App Links intent filter (Android manifest). Deep links go through go_router to `qr_entry_screen`, with the sign-in-then-continue handling.
- [ ] Print the final QRs for all entrances.
- [ ] 🔶 **Decision point: indoor map model.** If it isn't decided by the end of week 8, it moves to v2 and the placeholder stays.
- **Done when:** scanning a printed QR with the iPhone and Android camera apps opens the right building screen and records a `qr_scan` visit.

#### Week 9: Privacy and history
- [ ] Delete account (callable + `onDelete` backup trigger).
- [ ] History category filters.
- [ ] Second Arabic and RTL pass over the new screens.
- **Done when:** deleting the account removes every Firestore document for that user and the Firebase Auth user.

#### Week 10: Quality and field test
- [ ] Unit and widget tests, rules tests and function tests (see §9).
- [ ] Maestro flows passing on both platforms.
- [ ] Check Sentry on a release build: crash, handled error, debug symbols.
- [ ] **On-campus field test** with 5 or more students. Tune the arrival radius and rerouting thresholds.
- [ ] Offline check: airplane mode after one launch. Campus data should still load and visit writes should queue; both come from Firestore's offline persistence.
- [ ] Final builds: Android APK, iOS TestFlight.

**Phase 2 cut list, if it slips:** history filters → accessible-entrance choice → university email verification.

---

## 9. Testing plan

| Layer | Tool | Phase | What's covered |
|---|---|---|---|
| Pure logic | `flutter_test` | 1 | `qr_link` (valid, invalid, wrong domain, unknown codes), `arabic_normalize` + `search` ranking, visit merge rule |
| Pure logic | `flutter_test` | 2 | `geo` (haversine, nearest entrance, distance to polyline), `arrival` detector (accuracy filter, needs 2 readings in a row) |
| Widgets | `flutter_test` + `mocktail` | 1–2 | Onboarding validation states, history grouping by day, RTL rendering of key screens (pump with `Locale('ar')`) |
| Data | Jest / Vitest in `tools/` | 1 | Import validation catches duplicate codes, missing Arabic names, out-of-bounds coordinates and dangling references |
| Security rules | Firebase Emulator + `@firebase/rules-unit-testing` | 1 | Users can't read or write others' profiles or visits; `uniEmailVerified` can't be set by the client; onboarding major/faculty check; `role` locked after onboarding; visit field validation |
| Functions | Emulator + function unit tests | 2 | University email code (expiry, attempts, domain check), Routes rate limit, delete account removes everything |
| E2E | Maestro | 2 | **Flow 1:** sign in (email and password test user, **dev project only**) → onboarding → home. **Flow 2:** search → place → building screen via deep link → history shows the visit → delete it |
| Manual | Checklist | 1–2 | Google (and later Apple) sign-in on real devices; in-app QR (phase 1) and camera-app QR (phase 2) on both platforms; Arabic RTL screens; location refused; airplane mode; walking test on campus |

---

## 10. Observability
- **Phase 1:** `flutter run` logs and the Firebase console (Auth users, Firestore data, rules denials in the emulator).
- **Sentry (phase 2):**
  - **What's captured:** crashes, unhandled errors (`FlutterError.onError` and `PlatformDispatcher.onError`, both set up by `SentryFlutter.init`), failed Firestore and function calls (wrapped and reported with the operation name), and performance traces for app start and the navigation screen.
  - **Tags:** every event is tagged with `locale`, `platform` and `appVersion`.
  - **Privacy:** **no location coordinates or emails in Sentry events.** Scrub them in `beforeSend`.
- **Cloud Functions logs** (Google Cloud Logging): log Routes API failures with their HTTP status.
- **Google Cloud:** Routes API usage dashboard plus a **budget alert**.

---

## 11. Security and privacy
- `uniEmailVerified` is written **only** by Cloud Functions with the Admin SDK. The security rules reject any client write that sets or changes it.
- `onboardingComplete` and `role` are validated by security rules, and `role` can't change after onboarding.
- Every user document and visit is under `users/{uid}`, and the rules require `request.auth.uid == uid`.
- The Routes API key and email API key exist only as function secrets. The Maps SDK keys are restricted to our app IDs. Callable functions enforce App Check.
- Location is used only in the foreground while navigating. Only arrival visits are stored (no tracks or raw coordinates).
- Users can delete single visits, all history, and (phase 2) their account.

---

## 12. Assumptions (no firm answer yet, change them if wrong)
1. **Demo scope (2 weeks):**
   - **In:** Google sign-in, onboarding, search, map, place and building screens, in-app QR scanning, history, and Arabic/RTL, on iOS and Android, with 5–8 buildings.
   - **Moved to phase 2:** walking navigation.
2. **Indoor model** is undecided. Indoor data will go in subcollections under each building ("floor image + node graph"). The decision is due by the end of week 8.
3. **Arrival radius** is 25 m with GPS accuracy ≤ 30 m, 2 readings in a row; tuned during the field test.
4. **Destination entrance** is the one nearest the user in a straight line, and the user can override it.
5. **Merging duplicate visits:** the same building within 30 minutes counts as one visit. The app does the merge; it isn't a security rule.
6. **University email domains** live in the functions param `UNI_EMAIL_DOMAINS`. Codes are sent by our own function and email provider, because Firebase Auth has no built-in "verify a second email with a code".
7. **Account deletion** is a callable function using the Admin SDK, with an `onDelete` trigger as a backup.
8. **E2E sign-in** uses an email and password test user. That provider is turned on in the dev project only.
9. **Sentry** runs on the phone only; function errors are checked in Cloud Logging.
10. **Environments:** phase 1 uses one dev Firebase project. Phase 2 adds prod and flavors. There's no CI pipeline in v1; builds are made locally.
11. **No product analytics** in v1.
12. **Age** is calculated from an optional date of birth.
13. **Offline:** handled mostly by Firestore's built-in persistence and checked in week 10.

## 13. Open risks
1. **The 2-week demo deadline (highest).** Both platforms, Arabic/RTL and real campus data in 10 working days, possibly while learning Flutter. To manage it:
   - Start the Apple account and data collection on day 1.
   - Do the sign-in spike on day 2.
   - Use the demo cut list in §8.
2. **Apple Developer account approval** can take days. It's needed for TestFlight and, in phase 2, Sign in with Apple. Fallback for the demo: install on the iPhone straight from Xcode.
3. **Google sign-in setup** is a common source of trouble. Likely causes: missing SHA fingerprints on Android, a missing URL scheme on iOS, and the API changes in `google_sign_in` v7.
4. **Firestore rules** now carry the server-side checks Convex functions used to do. Mistakes there are security bugs, so rules tests are required from phase 1.
5. **Cloud Functions need the Blaze plan** (phase 2). Free usage should cover a demo, but set budget alerts and restrict keys.
6. **Domain** is needed for universal links and final QR printing (phase 2). Demo QRs are throwaway.
7. **Google may not know campus footpaths**, so routes can look odd near gates (mitigation: the straight-line finish).
8. **GPS accuracy** between tall buildings (±10–30 m) can make arrival detection early or late.
9. **University email deliverability:** codes from a new sending domain may land in spam on the university mail server. Test this early in phase 2.
10. **The indoor feature is still a placeholder.** It's the headline feature in the project pitch, so confirm with your supervisor what's expected for grading. That matters even more now, because the demo shows neither indoor nor outdoor navigation.
11. **Package versions** move quickly; check each one on pub.dev and its official docs at setup and during upgrades.

## 14. v2 notes (don't build now, but don't block)
- Indoor navigation: floor images + node graph, Dijkstra on the phone, step-by-step instructions, extra QR checkpoints at stairs and junctions.
- AR directions (ARKit/ARCore, anchored to the QR).
- Admin web dashboard for campus data (replacing the CSVs). Flutter web or a small web app using the same Firestore.
- Personalised suggestions and natural-language search (Trigger.dev and AI could come back here).
- Public store release (would also need a privacy policy and the store data-safety forms).

---

### Sources checked (2026-12-17)
- Flutter release notes (3.44 was the newest stable release we could confirm): https://docs.flutter.dev/release/release-notes
- Clerk Flutter SDK, still beta (why we didn't keep Clerk): https://pub.dev/documentation/clerk_flutter/latest
- Convex Flutter client, community only (why we didn't keep Convex): https://pub.dev/packages/convex_flutter
- Google Routes API usage & billing: https://developers.google.com/maps/documentation/routes/usage-and-billing

### To check at setup
- FlutterFire setup: https://firebase.google.com/docs/flutter/setup
- `google_sign_in`, `google_maps_flutter`, `mobile_scanner`, `flutter_riverpod`, `go_router`, `geolocator` on pub.dev (current versions and platform setup steps)

# Build plan: real sign-in, onboarding and Google Maps (demo)

Design: `docs/superpowers/specs/2026-12-18-demo-signin-maps-design.md` (approved 2026-12-18).
Firebase project: `campus-nav-demo`. App IDs: Android `com.campusnav.campus_nav`, iOS `com.campusnav.campusNav`.

## Progress (updated 2026-12-18)

| Task | Status |
|---|---|
| 0 Git | ✅ done |
| 1 Firebase connected | ✅ done (apps registered, config files, iOS URL scheme, iOS 15). **Firebase packages pinned to the 4.x / 6.x line** (`firebase_core` 4.15, `firebase_auth` 6.7, `cloud_firestore` 6.10): the 5.x / 7.x line ships Firebase iOS SDK 13, which can't be built next to `google_sign_in_ios` 6.3 on Flutter 3.44 (they need different `gtm-session-fetcher` majors). `google_sign_in_ios` 6.4 fixes that but needs Flutter 3.47+. |
| 2 Android toolchain | 🧑 waiting: Android Studio not installed on this Mac |
| 3 Firestore rules | ✅ **deployed** 2026-12-18 and checked live with a throwaway account (own profile create/read/onboard allowed; other users' data, onboarding without a role, role change after onboarding and other collections refused; account deleted after). Emulator tests written, not run yet (need Java). |
| 4–14 App code | ✅ done, each with tests |
| 15 Widget tests on fakes | ✅ done (covered while building 8–14) |
| 16 Real phones | 🧑 waiting |
| 17 Billing and keys | 🧑 waiting for Blaze |
| 18–19 Maps code | ✅ done on the `maps` branch (builds for the iOS simulator; not run with a real key). Merge into `main` once the keys are in place. |
| 20 Final check | after 16 and 17; `plan.md` marked as on hold ✅ |

**How to use this plan:** do the tasks in order. Each task ends with a check; don't start the next task until it passes. `flutter analyze` and `flutter test` must be clean at the end of every task from Task 4 on. Exact package versions are checked on pub.dev when each is added (`flutter pub add <name>` picks the newest compatible one).

**Who does what:** 🧑 = only the team can do it (accounts, card, devices). Everything else can be done from this Mac.

| Phase | Tasks | Blocked on |
|---|---|---|
| A. Setup | 0–3 | Task 2 needs Android Studio (Android only) |
| B. App code | 4–15 | nothing; iOS can be tested while Android setup happens |
| C. Maps | 16–19 | 🧑 Blaze plan and billing |

---

## Phase A: Setup

### Task 0: Safety net (git)
The folder isn't a git repository, so there's no way to undo a bad change.
1. `git init`, then check `.gitignore` covers `build/`, `.dart_tool/`, `android/local.properties`, `ios/Flutter/Secrets.xcconfig`, `*.keystore`, `node_modules/`, `.firebase/`, `firebase-debug.log`.
2. First commit of the current app as it is, then one commit per task below.

**Check:** `git status` is clean after the first commit.

### Task 1: Connect the app to Firebase
1. Add packages: `firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in`.
2. Run (FlutterFire CLI lives in `~/.pub-cache/bin`, not on PATH):
   ```
   ~/.pub-cache/bin/flutterfire configure --project=campus-nav-demo \
     --platforms=android,ios \
     --android-package-name=com.campusnav.campus_nav \
     --ios-bundle-id=com.campusnav.campusNav --yes
   ```
   This registers both apps in Firebase and writes `lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist` and `firebase.json`. These hold public identifiers, not secrets, so they're committed.
3. Check that `GoogleService-Info.plist` contains `CLIENT_ID` and `REVERSED_CLIENT_ID` (it does when Google sign-in was turned on before the iOS app was registered; if missing, re-download it from the Firebase console).
4. iOS: add the `REVERSED_CLIENT_ID` value as a URL scheme in `ios/Runner/Info.plist` (`CFBundleURLTypes`). Raise the iOS deployment target to what the current Firebase iOS SDK requires (check the FlutterFire docs at setup; currently iOS 15).
5. `lib/main.dart`: `await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);` before `runApp`. Then initialise Google sign-in once (v7 API): `await GoogleSignIn.instance.initialize(clientId: <iOS client id from DefaultFirebaseOptions.ios.iosClientId on iOS>, serverClientId: <web client id>)`. Follow the current `google_sign_in` README for which IDs each platform needs; the web client ID is in `google-services.json` (`oauth_client` with `client_type: 3`).

**Check:** `flutter build ios --debug --no-codesign` succeeds; the existing `flutter test` suite still passes (tests never call `Firebase.initializeApp`).

### Task 2: 🧑 Android toolchain and fingerprints
1. Install Android Studio on whichever Mac builds Android (this one has no Android SDK and no Java). Open it once to install the SDK, then `flutter doctor --android-licenses`. `flutter doctor` must show the Android toolchain ✓.
2. Build once (`flutter build apk --debug`) to create `~/.android/debug.keystore`.
3. Get the fingerprints:
   `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`
4. Add the SHA-1 and SHA-256 to the Android app in Firebase:
   `firebase apps:android:sha:create <androidAppId> <sha> --project campus-nav-demo` (app ID is in `firebase_options.dart`), then re-run the `flutterfire configure` command from Task 1 so `google-services.json` picks them up.
5. **Every machine that builds the Android app has its own debug keystore.** Either register each teammate's fingerprints, or share one `debug.keystore` file privately (never in git).

**Check:** `flutter doctor` is clean for Android; the Firebase console lists the fingerprints.

### Task 3: Firestore security rules
The database is in production mode, so every read and write is denied until these rules are deployed.

1. Create `firestore.rules` and point `firebase.json` at it (`"firestore": {"rules": "firestore.rules"}`); add `.firebaserc` with default project `campus-nav-demo`.
   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {

       function signedIn() { return request.auth != null; }
       function isOwner(uid) { return signedIn() && request.auth.uid == uid; }

       function validProfile(d) {
         return d.keys().hasOnly(['name', 'email', 'provider', 'role',
                  'facultyCode', 'majorCode', 'studyYear', 'locale',
                  'onboardingComplete', 'createdAt'])
           && d.keys().hasAll(['name', 'email', 'provider', 'locale',
                  'onboardingComplete', 'createdAt'])
           && d.name is string && d.name.size() <= 100
           && d.email == request.auth.token.email
           && d.provider in ['google', 'password']
           && d.locale in ['en', 'ar']
           && d.onboardingComplete is bool
           && (!('role' in d) || d.role == null
               || d.role in ['student', 'staff', 'visitor'])
           && (!('facultyCode' in d) || d.facultyCode == null || d.facultyCode is string)
           && (!('majorCode' in d) || d.majorCode == null || d.majorCode is string)
           && (!('studyYear' in d) || d.studyYear == null
               || (d.studyYear is int && d.studyYear >= 1 && d.studyYear <= 7));
       }

       // Finishing onboarding needs a role, and a faculty and major
       // for students and staff.
       function onboardingValid(d) {
         return d.onboardingComplete == false
           || (d.get('role', null) == 'visitor')
           || (d.get('role', null) in ['student', 'staff']
               && d.get('facultyCode', null) is string
               && d.get('majorCode', null) is string);
       }

       match /users/{uid} {
         allow read, delete: if isOwner(uid);
         allow create: if isOwner(uid)
           && validProfile(request.resource.data)
           && request.resource.data.onboardingComplete == false
           && request.resource.data.createdAt == request.time;
         allow update: if isOwner(uid)
           && validProfile(request.resource.data)
           && onboardingValid(request.resource.data)
           && request.resource.data.createdAt == resource.data.createdAt
           && request.resource.data.provider == resource.data.provider
           // The role is fixed once onboarding is finished.
           && (resource.data.onboardingComplete == false
               || request.resource.data.get('role', null) == resource.data.get('role', null));
       }

       // Everything else is closed.
       match /{document=**} { allow read, write: if false; }
     }
   }
   ```
2. Rules tests in `tools/rules-test/` (Node + `@firebase/rules-unit-testing` + `vitest`), run with
   `firebase emulators:exec --only firestore --project demo-campus-nav "npm test --prefix tools/rules-test"`.
   The emulator needs Java: after Task 2, point `JAVA_HOME` at Android Studio's bundled JDK (`/Applications/Android Studio.app/Contents/jbr/Contents/Home`). Cases:
   - owner can create a valid profile; another user can't read or write it; signed-out can't read it
   - create rejected with `onboardingComplete: true`, a wrong `email`, an unknown field, or a client-chosen `createdAt`
   - finishing onboarding: visitor OK with no faculty; student rejected without faculty or major, OK with both
   - role can change before onboarding is finished, not after
   - any other collection is denied
3. Deploy: `firebase deploy --only firestore:rules --project campus-nav-demo` (confirm with the team before the first deploy).

**Check:** all rules tests pass on the emulator; the Firebase console shows the new rules.

---

## Phase B: App code

Structure for new code (repositories behind small interfaces so tests use fakes and never touch Firebase):

```
lib/features/auth/
  auth_user.dart            // AuthUser {uid, email, displayName, emailVerified, provider}
  auth_repository.dart      // abstract AuthRepository + FirebaseAuthRepository + providers
  auth_failure.dart         // FirebaseAuthException code → AuthFailure enum
  validators.dart           // email, password, name, confirm-password rules
  welcome_screen.dart       // (existing)
  sign_up_screen.dart       // new
  sign_in_screen.dart       // new
lib/features/profile/
  user_profile.dart         // UserProfile (moved from campus_providers.dart) + Firestore map
  profile_repository.dart   // abstract ProfileRepository + FirestoreProfileRepository
  profile_providers.dart    // profileDocProvider (stream) + profileProvider (same API as today)
lib/app/
  auth_redirect.dart        // pure redirect function
  splash_screen.dart        // in-app splash, same look as the native one
lib/core/widgets/
  app_text_field.dart       // new
test/fakes/
  fake_auth_repository.dart
  fake_profile_repository.dart
```

### Task 4: Auth layer
1. `AuthUser` (plain class) and `AuthProvider { google, password }` read from the Firebase user's `providerData`.
2. `AuthRepository` (abstract):
   `Stream<AuthUser?> authStateChanges()`, `AuthUser? get currentUser`,
   `Future<void> signInWithGoogle()`, `signUpWithEmail({name, email, password})`, `signInWithEmail({email, password})`, `sendPasswordReset(email)`, `sendEmailVerification()`, `Future<bool> reloadEmailVerified()`, `signOut()`.
3. `FirebaseAuthRepository`:
   - Google: `GoogleSignIn.instance.authenticate()` → `GoogleAuthProvider.credential(idToken: account.authentication.idToken)` → `signInWithCredential`. User cancelling returns quietly (no error shown).
   - Sign-up: `createUserWithEmailAndPassword` → `updateDisplayName(name)` → `sendEmailVerification()`.
   - `authStateChanges()` maps `FirebaseAuth.instance.userChanges()`.
   - `signOut()` signs out of both Google and Firebase.
   - Every `FirebaseAuthException` becomes an `AuthFailure`: `invalidCredentials` (wrong-password, user-not-found, invalid-credential), `emailInUse`, `weakPassword`, `invalidEmail`, `network`, `tooManyRequests`, `unknown`.
4. Providers: `authRepositoryProvider` (overridden in tests), `authStateProvider = StreamProvider<AuthUser?>`.
5. Unit tests: `auth_failure.dart` maps each code; `validators.dart` (email shape, password ≥ 8 characters, name not blank, confirm matches).

**Check:** `flutter test` green.

### Task 5: Profile layer
1. Move `UserProfile` out of `campus_providers.dart` into `user_profile.dart`. Add `provider`, `locale`, `onboardingComplete`; add `toFirestore()` / `fromFirestore()` (role stored as `'student' | 'staff' | 'visitor'`, missing fields read as null).
2. `ProfileRepository` (abstract): `Stream<UserProfile?> watch(uid)`, `Future<void> createIfMissing(AuthUser, {locale})`, `Future<void> update(uid, Map<String, Object?> fields)`.
   `FirestoreProfileRepository`: `users/{uid}`; `createIfMissing` reads the doc and, if absent, `set`s `{name, email, provider, locale, onboardingComplete: false, createdAt: FieldValue.serverTimestamp()}`.
3. `profileDocProvider = StreamProvider<UserProfile?>`: follows `authStateProvider`; when signed in it watches `users/{uid}`, and if the doc doesn't exist it calls `createIfMissing` (covers first sign-in and a failed earlier write).
4. `profileProvider` keeps today's synchronous shape and methods, so Home, Settings and onboarding keep compiling: `build()` returns the doc value (or an empty profile while loading). `setRole`, `setFaculty`, `setMajor`, `setStudyYear` update local state at once and write to Firestore. New: `completeOnboarding()`, `setLocale()`.
5. The locale switch in Settings also calls `setLocale` when signed in.
6. Unit tests: `toFirestore`/`fromFirestore` round trip; `setFaculty` clears the major (existing behaviour) and writes both fields.

**Check:** `flutter test` green (existing widget tests will need the fakes from Task 14; until then they may be skipped with a TODO pointing at Task 14, never deleted).

### Task 6: Router: splash and redirects
1. `lib/app/auth_redirect.dart`:
   ```dart
   String? authRedirect({
     required bool loading,          // auth or profile still loading
     required AuthUser? user,
     required UserProfile? profile,
     required String location,
   })
   ```
   Rules, in order:
   - loading → `/splash`
   - signed out → stay if on `/welcome`, `/sign-up`, `/sign-in`; else `/welcome`
   - signed in, profile not loaded yet → `/splash`
   - signed in, onboarding not finished → the next step, unless already on an `/onboarding/...` page:
     role missing → `/onboarding/role`; student/staff without faculty or major → `/onboarding/academic`; otherwise `/onboarding/email`
   - signed in and onboarded, on `/splash`, `/welcome`, `/sign-up`, `/sign-in` or `/onboarding/...` → `/home`
   - otherwise stay (`null`)
2. `router.dart`: `initialLocation: '/splash'`; add `/splash`, `/sign-up`, `/sign-in`; a `ValueNotifier` bumped by `ref.listen` on `authStateProvider` and `profileDocProvider` is the `refreshListenable`; `redirect` reads them with `ref.read` and calls `authRedirect`.
3. Unit tests: one per rule above (table of inputs → expected path).

**Check:** `flutter test` green.

### Task 7: Shared form widgets
1. `AppTextField`: label above the field, white box with 1px `AppColors.border`, radius 10 (same family as `AppSearchField`), error text in `AppColors.danger` below, `obscureText` with a show/hide eye for passwords, `textDirection: ltr` for email and password even in Arabic, `TextInputAction.next` between fields, autofill hints (`email`, `newPassword`, `password`, `name`).
2. `AppButton`: add `loading` (spinner instead of the label, taps ignored).
3. Widget test: error text shows; the password eye toggles.

### Task 8: Welcome screen
1. "Continue with Google" → `signInWithGoogle()`, with the button's loading state; errors show as a snackbar with the translated `AuthFailure` message. No `context.go`: the router redirect moves the user on.
2. Remove the Apple button (keep `apple.svg` for later).
3. Add "Sign up with email" (`AppButtonVariant.secondary`) → `/sign-up`, and the text link "Already have an account? Sign in" → `/sign-in`.

### Task 9: Sign-up and sign-in screens
1. **Sign up** (`/sign-up`): back button, title, Name, Email, Password, Confirm password, "Create account" (primary, loading). Validate on submit, then live per field after the first submit. Errors from Firebase show under the relevant field (email in use → Email; weak password → Password) or as a snackbar (network, unknown). On success the redirect takes over (→ onboarding).
2. **Sign in** (`/sign-in`): Email, Password, "Sign in", "Forgot password?" → bottom sheet with the email prefilled → `sendPasswordReset` → "Check your inbox" confirmation. Always show the same confirmation whether or not the account exists.
3. Both screens: keyboard doesn't cover the button (scrollable body), RTL-safe padding, all text from ARB files.

### Task 10: Onboarding wiring
1. **Role:** tapping a role calls `setRole`. Visitor → `completeOnboarding()` (redirect → Home). Student/staff → `/onboarding/academic`. The back button on this first step signs out (→ Welcome), because there's nothing before it.
2. **Academic:** Continue → Google accounts: `completeOnboarding()`; email accounts: `/onboarding/email`.
3. **Email verification** (email-and-password accounts only):
   - Not verified: mail illustration without the check badge, "We sent a link to {email}", buttons "I've verified it" (`reloadEmailVerified()`; if still not verified, a snackbar says so), "Resend email" (disabled for 30 s after sending), "Skip for now" (`completeOnboarding()`).
   - Verified: today's layout (badge, "Verified" chip) and Continue → `completeOnboarding()`.
   - Remove "Use another email" (needs Cloud Functions; out of scope).

### Task 11: Settings
1. Header shows the real name, email and initials from the profile.
2. "Sign out" → `signOut()` (redirect → Welcome). Clear in-memory visits on sign-out (`ref.invalidate(visitsProvider)`).

### Task 12: Text in both languages
Add every new string to `app_en.arb` and `app_ar.arb` (button labels, field labels, validation messages, each `AuthFailure`, email-step texts, forgot-password sheet, sign-out). Run `flutter gen-l10n`. No string literals in the new widgets.

### Task 13: Splash
1. Export `assets/art/logo.svg` to PNG: `assets/splash/logo.png` (1152×1152 with the logo inside the centre 768 px, as Android 12 requires). `brew install librsvg` then `rsvg-convert`, or any exporter that keeps it sharp.
2. `flutter_native_splash` (dev dependency) config in `pubspec.yaml`: background `#F7F8FA` (`AppColors.background`), the logo, `android_12` section, then `dart run flutter_native_splash:create`.
3. `SplashScreen` widget at `/splash`: same background and logo, centred, so the hand-over is invisible.

**Check:** cold start on the iPhone shows one continuous splash, then Welcome or Home.

### Task 14: Real E-JUST campus data
1. Replace the made-up buildings in `campus_data.dart` with the seven real ones (codes, names and coordinates are in the design doc). Add `lat` and `lng` to `Place`. Keep `mapPosition` for now (the drawn map stays until Phase C): place each building's pin on the artwork roughly where it is relative to the others.
2. Categories: Library → `library`; Administrative Building → `service`; Red, Green and Yellow Hall, B7, B10 → `academic`. Remove the sample rooms (Chemistry lab, CS lab, library computers) that belonged to made-up buildings.
3. Each building gets one "Main entrance" (`<CODE>-M`), a short sample description and sample floors; mark the sample content with a comment `// Sample content until indoor data is collected.` Walking minutes and distance stay demo values.
4. Home category chips show only categories that have places.
5. Update the sample visits in `VisitsController` to the new codes.
6. Update `test/search_test.dart` (e.g. "المكتبة" and "library" find `LIB`; "القاعة الحمراء" and "red hall" find `RED`).

### Task 15: Widget tests on fakes
1. `test/fakes/`: `FakeAuthRepository` (in-memory user, configurable `AuthFailure` to throw, records calls) and `FakeProfileRepository` (map of uid → profile, broadcast stream).
2. `pumpApp(tester, {AuthUser? signedInAs, UserProfile? profile})` overrides `authRepositoryProvider` and `profileRepositoryProvider`.
3. Rewrite the existing flows to start from a signed-in, onboarded visitor where they used to tap "Continue with Google" + "Visitor". Add:
   - signed out → Welcome; Google tap → fake signs in → Role
   - email sign-up with a bad email shows the error; valid sign-up → Role → Academic → Email verification → Skip → Home
   - Google user skips the email step
   - onboarded user opening the app lands on Home
   - Sign out → Welcome
   - Arabic: sign-in screen is right-to-left
4. **Check:** `flutter analyze` clean, `flutter test` all green.

### Task 16: 🧑 Run on real phones
1. iPhone: open `ios/Runner.xcworkspace`, Signing & Capabilities → Team = your free Apple ID; `flutter run --release` on the phone; on the phone, Settings → General → VPN & Device Management → trust the developer. Reinstall the day before the discussion (free-account apps expire after 7 days).
2. Android (after Task 2): USB debugging on, `flutter run --release`.
3. Demo checklist on both: Google sign-in; email sign-up + verification link (check spam) + "I've verified it"; forgot password email arrives; kill and reopen → Home; sign out → Welcome; Arabic everywhere right-to-left; visitor path; airplane mode on Welcome shows the network error, not a crash.

---

## Phase C: Google Maps (after 🧑 Blaze)

### Task 17: 🧑 Billing and keys
1. Upgrade `campus-nav-demo` to Blaze; add a budget alert (e.g. $5) in Google Cloud Billing.
2. In the same Google Cloud project, enable **Maps SDK for Android** and **Maps SDK for iOS**.
3. Create two API keys:
   - Android key: restricted to Android apps, package `com.campusnav.campus_nav` + each SHA-1 from Task 2; API restriction: Maps SDK for Android.
   - iOS key: restricted to iOS apps, bundle `com.campusnav.campusNav`; API restriction: Maps SDK for iOS.

### Task 18: Key plumbing (not committed)
1. Android: `MAPS_API_KEY=...` in `android/local.properties`; `build.gradle.kts` reads it into `manifestPlaceholders["MAPS_API_KEY"]`; `AndroidManifest.xml` `<meta-data android:name="com.google.android.geo.API_KEY" android:value="${MAPS_API_KEY}"/>`.
2. iOS: `ios/Flutter/Secrets.xcconfig` with `MAPS_API_KEY=...`, `#include? "Secrets.xcconfig"` in `Debug.xcconfig` and `Release.xcconfig`; `Info.plist` `GMSApiKey = $(MAPS_API_KEY)`; `AppDelegate.swift` reads it and calls `GMSServices.provideAPIKey` before plugins register.
3. Commit `android/local.properties.example` and `ios/Flutter/Secrets.xcconfig.example` with placeholder values and a line in `README.md` on where the keys go.

### Task 19: Google Map on Home and Search
1. Add `google_maps_flutter`, `geolocator` (permission + position), `connectivity_plus`.
2. `lib/core/widgets/campus_google_map.dart`: centred on the campus (midpoint of the seven buildings ≈ 30.8595, 29.5642), zoom ≈ 17, rounded corners like the current map; one marker per place with its name in the current language (`InfoWindow`), tap → `/place/:code`; zoom/toolbar controls off; "my location" button (start side, RTL-aware) that asks for location permission only when tapped, then turns on the blue dot and moves the camera to it. If permission is refused, a snackbar explains.
3. Offline: when `connectivity_plus` reports no connection, show a message over the map ("Map needs an internet connection") instead of a grey box.
4. Replace `CampusMapView` on Home and Search with it. Search keeps highlighting the first result (show its info window). Navigate keeps `CampusMapView`. Remove `mapPosition` from `Place` and `CampusData.currentPosition` if nothing else uses them.
5. Permissions text: `NSLocationWhenInUseUsageDescription` (English) in `Info.plist`; `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION` in the Android manifest.
6. Tests: widget tests replace `CampusGoogleMap` with a stub (a provider or a constructor flag), so they don't need the Maps plugin.

### Task 20: Final check and docs
1. Repeat the Task 16 checklist with the map: pins in the right places on campus, tap opens the place, my-location works on campus, airplane mode shows the offline message.
2. Update `plan.md` so it matches what was built (it still says "not started" and plans the release-only pieces).

---

## Done when
On a real iPhone and a real Android phone: open app → splash → sign up with email or continue with Google → onboarding saved in Firebase → Home with the Google Map of the seven E-JUST buildings → tap a pin → place screen; reopening skips straight to Home; sign out works; Arabic is right-to-left throughout. `flutter analyze` is clean, `flutter test` and the rules tests pass.

## Calls made in this plan (beyond the design)
- Git is set up first so every step can be undone (Task 0).
- Rules get emulator tests, because the database is in production mode and the rules are the only server-side protection. They need Java, which comes with Android Studio.
- The drawn map stays on Home and Search until the Maps keys exist, so the app works in the meantime.
- The back button on the first onboarding step signs out.
- "Use another email" is removed from the email step.
- Faculties and majors stay the sample list (not E-JUST's real ones); building interiors are sample content.

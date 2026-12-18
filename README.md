# Campus Nav (MedWay)

Indoor and outdoor navigation for the E-JUST campus. Graduation project,
first-semester demo: real sign-in (Google, email and password), onboarding
saved to Firebase, and the campus map.

- Design: `docs/superpowers/specs/2026-12-18-demo-signin-maps-design.md`
- Build plan and progress: `docs/superpowers/plans/2026-12-18-demo-signin-maps-plan.md`
- Profile details + university email code:
  `docs/superpowers/specs/2026-12-18-profile-details-uni-email-design.md`,
  plan `docs/superpowers/plans/2026-12-18-profile-details-uni-email-plan.md`

Onboarding: role → profile details (name, date of birth, mobile) →
faculty and major (students and staff) → university email code.

## Run it

Flutter 3.44 (stable). Then:

```
flutter pub get
flutter run            # pick the phone or simulator
flutter test           # unit and widget tests
```

- **iPhone:** open `ios/Runner.xcworkspace` in Xcode once, set Signing &
  Capabilities → Team to your Apple ID, then `flutter run --release`. With a
  free Apple ID the app expires after 7 days: reinstall the day before a demo.
- **Android:** needs Android Studio (SDK + Java). Google sign-in on Android
  only works once your machine's debug SHA-1 and SHA-256 are added to the
  Firebase Android app (see Task 2 in the build plan).

## Firebase

Project `campus-nav-demo`. The app's Firebase config files
(`lib/firebase_options.dart`, `google-services.json`,
`GoogleService-Info.plist`) hold public identifiers and are committed.

- Security rules: `firestore.rules`. Deploy with
  `firebase deploy --only firestore:rules --project campus-nav-demo`.
- Rules tests (need Java): `firebase emulators:exec --only firestore --project demo-campus-nav "npm test --prefix tools/rules-test"`
  after `npm install --prefix tools/rules-test`.

## University email codes (Cloud Functions)

`functions/` holds two callable functions, `sendUniEmailCode` and
`verifyUniEmailCode` (Node 22, `europe-west1`). They email a 6-digit code
from a Gmail account and mark the profile verified. Free to run for the
demo, but Cloud Functions need the **Blaze** plan.

```
npm install --prefix functions
npm test --prefix functions       # logic tests, no Firebase needed
```

One-time setup, after the project is on Blaze:

1. Pick a Gmail account to send from (a team account, not a personal one).
   Turn on 2-Step Verification, then create an **app password** at
   https://myaccount.google.com/apppasswords. Gmail allows about 500
   emails a day.
2. Store the secrets (each command asks for the value; never commit them):
   ```
   firebase functions:secrets:set GMAIL_USER          # the Gmail address
   firebase functions:secrets:set GMAIL_APP_PASSWORD  # the 16-letter app password
   firebase functions:secrets:set CODE_PEPPER         # any long random text, e.g. from: openssl rand -hex 32
   ```
3. Deploy: `firebase deploy --only functions,firestore:rules`.

Until then the app's "Send code" says codes aren't available yet, and
people can skip the step.

## Google Maps keys (on the `maps` branch)

Never commit real keys. Copy the examples and fill them in:

- Android: `MAPS_API_KEY=...` in `android/local.properties`
  (see `android/local.properties.example`)
- iOS: `ios/Flutter/Secrets.xcconfig` (see `Secrets.xcconfig.example`)

## Splash screen

`flutter test tool/render_splash_logo.dart` re-renders the logo PNGs, then
`dart run flutter_native_splash:create`.

# Campus Nav (MedWay)

Indoor and outdoor navigation for the E-JUST campus. Graduation project,
first-semester demo: real sign-in (Google, email and password), onboarding
saved to Firebase, and the campus map.

- Design: `docs/superpowers/specs/2026-12-18-demo-signin-maps-design.md`
- Build plan and progress: `docs/superpowers/plans/2026-12-18-demo-signin-maps-plan.md`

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

## Google Maps keys (on the `maps` branch)

Never commit real keys. Copy the examples and fill them in:

- Android: `MAPS_API_KEY=...` in `android/local.properties`
  (see `android/local.properties.example`)
- iOS: `ios/Flutter/Secrets.xcconfig` (see `Secrets.xcconfig.example`)

## Splash screen

`flutter test tool/render_splash_logo.dart` re-renders the logo PNGs, then
`dart run flutter_native_splash:create`.

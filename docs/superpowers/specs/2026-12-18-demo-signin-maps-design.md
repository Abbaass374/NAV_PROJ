# Campus Nav demo: real sign-in, onboarding and Google Maps

Date: 2026-12-18
Status: approved 2026-12-18 (build plan: `docs/superpowers/plans/2026-12-18-demo-signin-maps-plan.md`)

## Why

This is the first-semester graduation project discussion. The team presents its survey paper and a small demo app for E-JUST campus navigation (outdoor with Google Maps, indoor later with entrance QR codes and maybe ESP32 BLE beacons). The demo isn't deployed to any store. It runs on the team's own iPhone and Android phone, in front of the examiners.

The Flutter app already has every screen from the MedWay Figma design, but everything behind them is fake: sign-in buttons jump straight to onboarding, the profile lives in memory, and the map is a drawing. This work makes the start of the app real, so a user can open the app, create an account or sign in, onboard, and land on a real Google Map of the campus.

## Goals

1. **Splash screen** when the app opens, shown until the app knows whether someone is signed in.
2. **Real accounts** with Firebase Auth:
   - Continue with Google.
   - Sign up with email and password (name, email, password).
   - Sign in with email and password, with a "Forgot password?" link (Firebase reset email).
   - Sign out from Settings.
3. **Onboarding saved to Firebase:** role → faculty and major (students and staff) → email verification → home. The answers are saved in Firestore, so a returning user skips onboarding.
4. **The app remembers you:** reopening the app goes to Home if signed in and onboarded, to the next onboarding step if not, and to Welcome if signed out.
5. **Real Google Map** on Home and Search, centred on E-JUST, with a pin for each campus place. Tapping a pin opens the place screen, as it does today.
6. Works on a real iPhone and a real Android phone, in English and Arabic (right-to-left).

## Non-goals (this demo)

- Drawing walking routes, turn-by-turn navigation, arrival detection.
- Indoor positioning, BLE beacons, the indoor map.
- A real QR camera scanner (the scan screen keeps its tap-to-simulate behaviour).
- Moving campus data, visits or history to Firebase (they stay in the app).
- Apple sign-in (needs the paid Apple Developer account). The button is hidden.
- App Store / Play Store release, TestFlight, Cloud Functions, Sentry, automated end-to-end tests. (These were in `plan.md`; that plan was sized for a full release.)

## Anti-goals (would make the demo fail even if it "works")

- Sign-in that only works on one platform, or only on the developer's emulator.
- A blank or grey map during the discussion (missing or wrong API key, no internet fallback message).
- Breaking the Arabic right-to-left layout on the new screens.
- Hard-coded English text in the new screens.

## Constraints

- **Flutter** (3.44.1 installed), keeping what the app already uses: Riverpod, go_router, gen-l10n with English and Arabic ARB files, the MedWay theme and widgets in `lib/core`.
- **App IDs:** Android `com.campusnav.campus_nav`, iOS `com.campusnav.campusNav`. Firebase and the Maps keys are registered against these.
- **iPhone install:** from Xcode with a free Apple ID. The app must be reinstalled every 7 days, so reinstall it the day before the discussion.
- **Google Maps keys** need a Google Cloud project with billing turned on (a card is required). Maps on phones are free to display; set a small budget alert anyway. Restrict each key to its platform and app ID.
- **Google sign-in setup:** Android needs the debug SHA-1 and SHA-256 fingerprints in Firebase; iOS needs the reversed client ID URL scheme in `Info.plist`.
- Firebase free (Spark) plan is enough: Auth + Firestore, no Cloud Functions.

## Approaches considered

| Approach | Trade-off | Decision |
|---|---|---|
| **Firebase** (Auth + Firestore) | Official Flutter packages, easiest Google sign-in, free plan never pauses. Database isn't SQL. | **Chosen** by the team. |
| Supabase (Auth + Postgres) | SQL database fits indoor data later; built-in email codes. Free project pauses after a week idle; built-in email sender is heavily rate-limited; more Google sign-in setup. | Not chosen. |
| No backend, fake sign-in | Fastest, but sign-in isn't real, which is the point of this demo. | Dropped. |

## Design

### Screens and flow

```
App opens → Splash (native, then while checking sign-in)
  ├─ signed out ─────────────→ Welcome
  │                              ├─ Continue with Google ─┐
  │                              ├─ Sign up with email → Sign-up form ─┤
  │                              └─ "I already have an account" → Sign-in form ─┤
  │                                                                        ▼
  ├─ signed in, not onboarded → Role → Academic (students/staff) → Email verification → Home
  └─ signed in, onboarded ────→ Home (Google Map)
```

- **Welcome** (existing screen): keeps "Continue with Google"; the Apple button is removed for the demo; adds "Sign up with email" (secondary button) and "Already have an account? Sign in" (text link).
- **Sign-up form** (new): name, email, password, confirm password. Validation messages under each field. On success Firebase sends a verification email, and the user goes to onboarding.
- **Sign-in form** (new): email, password, "Forgot password?" (sends Firebase's reset email and shows a confirmation).
- Both new forms use the MedWay text fields and buttons in `lib/core/widgets`, so they match the design without a new Figma frame. They show a loading state on the button and readable error messages (wrong password, email already used, no internet), in English and Arabic.
- **Email verification** (existing step):
  - Email-and-password accounts: "We sent a link to {email}". Buttons: "I've verified it" (reloads the user and moves on if verified), "Resend email", "Skip for now".
  - Google accounts: Google has already verified the address, so the step is skipped.
- **Settings:** "Sign out" really signs out and goes back to Welcome.

### Data saved in Firestore

One document per user, `users/{uid}`:

```
{ name, email, provider: "google" | "password",
  role: "student" | "staff" | "visitor" | null,
  facultyCode, majorCode,           // null for visitors
  locale: "en" | "ar",
  onboardingComplete: bool,
  createdAt }
```

- Created right after the first sign-in or sign-up with `onboardingComplete: false`.
- Each onboarding step updates it; the last step sets `onboardingComplete: true`.
- Security rules: a signed-in user can read and write only their own document. Nothing else is readable.

### Routing

- `router.dart` gets a `redirect` driven by two Riverpod providers: the Firebase auth state and the user's profile document.
- While either is loading, the router shows the splash route.
- Signed-out users can only reach Welcome, Sign up and Sign in. Signed-in users who haven't finished onboarding are sent to their next step. Everyone else lands on Home.
- The existing `profileProvider` keeps its shape so the other screens keep working, but it now reads from and writes to Firestore.

### Map

- A new shared map widget wraps `google_maps_flutter`: map centred on E-JUST, zoomed to the campus, one marker per place with its name in the current language, tap → place screen, and a "my location" button that only asks for location permission when tapped.
- It replaces the drawn map on **Home** and **Search**. The **Navigate** screen keeps the drawn map and route for now (routes are out of scope).
- Each campus place gets real `lat` and `lng` values in `campus_data.dart`.
- If the map can't load (no internet), a message shows over it instead of a grey box.

### Splash

`flutter_native_splash` shows the MedWay logo on the brand background while Flutter starts, in light mode on both platforms. The app then shows the same look until the sign-in check finishes, so there's no flash.

### Packages added

`firebase_core`, `firebase_auth`, `google_sign_in`, `cloud_firestore`, `google_maps_flutter`, `flutter_native_splash` (dev). Exact versions are checked on pub.dev at setup; `google_sign_in` v7 changed its API, so follow its current docs.

### Testing

- Unit tests for the redirect rules (signed out / not onboarded / onboarded) and for form validation.
- Widget tests for the sign-up and sign-in forms in English and Arabic.
- Manual demo checklist on both real phones: Google sign-in, email sign-up with the verification link, sign out and sign back in, kill and reopen the app, Arabic mode, map pins open the right place, airplane mode shows the map message.

## Team answers (2026-12-18)

1. **Firebase project:** `campus-nav-demo`. Google and Email/Password sign-in are on (public name "MedWay"). Firestore is in `europe-west1`, created in **production mode**, so the app works only once proper security rules are deployed. The Firebase CLI on this Mac is already signed in.
2. **Billing:** not done yet. The Maps keys step waits until the project is upgraded to the Blaze plan. Until then, Home and Search keep the drawn map.
3. **Campus places** (all on the E-JUST main campus):

| Code | English | Arabic (proposed, team to check) | lat | lng |
|---|---|---|---|---|
| `ADMIN` | Administrative Building | المبنى الإداري | 30.860364 | 29.562577 |
| `LIB` | Library | المكتبة | 30.860241 | 29.563654 |
| `RED` | Red Hall | القاعة الحمراء | 30.860717 | 29.564427 |
| `GREEN` | Green Hall | القاعة الخضراء | 30.859675 | 29.565821 |
| `YELLOW` | Yellow Hall | القاعة الصفراء | 30.858260 | 29.564007 |
| `B7` | B7 | مبنى B7 | 30.859593 | 29.563127 |
| `B10` | B10 | مبنى B10 | 30.858922 | 29.563740 |

These seven replace the made-up buildings. What's inside them (floors, rooms, opening hours) stays sample content, because indoor is a later phase.

**Found on this Mac:** the Android SDK and Java aren't installed (`flutter doctor`), so Android builds need Android Studio first, here or on a teammate's machine.

## Left to the builder

File names and structure inside `lib/features/auth`, wording of error messages (both languages), map zoom level and marker style, how the splash hands over to the first screen.

## Calls made without asking (correct any of these)

- Email and password sign-up added next to Google; Apple sign-in hidden.
- Google accounts skip the email verification step.
- Campus data, visits and history stay inside the app for this demo; only the user profile goes to Firebase.
- The Navigate screen keeps the drawn map.
- No automated rules tests or emulator for the demo.

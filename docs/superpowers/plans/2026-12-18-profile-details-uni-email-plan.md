# Build plan: profile details and university email code

Design: [../specs/2026-12-18-profile-details-uni-email-design.md](../specs/2026-12-18-profile-details-uni-email-design.md)

Rules for every task: `flutter analyze` clean, `flutter test` green, one commit per task. Nothing is deployed without asking the team first.

## Progress

| # | Task | Needs | Status |
|---|---|---|---|
| 1 | Profile fields + security rules | — | Done. Rules compile (dry run); emulator tests written, need Java |
| 2 | Phone and birth-date checks | — | Done |
| 3 | New onboarding order (redirect) | — | Done |
| 4 | "Complete your profile" screen | — | Done |
| 5 | University email screen (app side) | — | Done |
| 6 | Verified badge on the profile tab | — | Done |
| 7 | Server functions + tests (`functions/`) | — | Done (19 tests) |
| 8 | Docs: README, how to deploy | — | Done |
| 9 | Deploy rules | team OK | Done 2026-12-18; checked live (10 allowed/refused cases) |
| 10 | Deploy functions, set secrets | Blaze + Gmail app password + team OK | Waiting on Blaze |
| 11 | Try it end to end on a phone | 10 | Waiting on 10 |

## 1 · Profile fields + security rules

- `UserProfile` gains `phone` (`+201…`), `dateOfBirth` (`DateTime`, stored `YYYY-MM-DD`), `uniEmail`, `uniEmailVerified`.
- `ProfileController.setDetails(name, phone, dateOfBirth)`: one write.
- `firestore.rules`:
  - add the four keys to the allow-list; `phone` must match `^\+201[0125][0-9]{8}$`, `dateOfBirth` `^[0-9]{4}-[0-9]{2}-[0-9]{2}$`;
  - `uniEmail` / `uniEmailVerified`: absent on create, unchanged on update (only the server writes them);
  - turning `onboardingComplete` from false to true also needs `phone` and `dateOfBirth`. Accounts already onboarded aren't affected.
  - `uniEmailCodes/*` and `uniEmailClaims/*` stay closed (catch-all).
- Rules tests in `tools/rules-test` updated (run once Java is installed).

## 2 · Phone and birth-date checks

Pure functions in `validators.dart`, with tests:
- `normalizeEgyptianMobile(input)`: accepts `01x…`, `+201x…`, `00201x…`, spaces/dashes, Arabic digits; returns `+201…` or null.
- `validatePhone`, `ageOn(dob, today)`, `validateDateOfBirth` (15–100).

## 3 · New onboarding order

`nextOnboardingStep`: no role → role; no phone or birth date → profile; visitor → profile (their last step); no faculty or major → academic; else → uni-email. Remove `/onboarding/email`. Tests in `auth_redirect_test.dart`.

## 4 · "Complete your profile" screen (`/onboarding/profile`)

Name (pre-filled), date of birth (date picker, age shown), phone (left-to-right in Arabic). Continue saves; visitors finish, students/staff go to Academic. Widget tests.

## 5 · University email screen (`/onboarding/uni-email`)

- `UniEmailRepository` (interface; `FunctionsUniEmailRepository` calls `sendUniEmailCode` / `verifyUniEmailCode` in `europe-west1`; errors mapped to `UniEmailFailure`). Fake for tests.
- Three states: enter email → enter 6-digit code (resend after 30 s, change email) → verified (badge + Continue). "Skip for now" in the first two.
- Replaces the old link-verification screen. The sign-up still sends Firebase's verification email.
- Academic's Continue goes here for everyone.

## 6 · Verified badge

Profile tab header: the university email with a "Verified" chip when `uniEmailVerified`.

## 7 · Server functions (`functions/`)

TypeScript, firebase-functions v2 `onCall`, region `europe-west1`, Node 22.
- `logic.ts` (pure, unit-tested with vitest): domain check, 6-digit code, hash with pepper, send-limit decision (30 s / 10 a day), verify decision (expired, 5 tries, match).
- `index.ts`: `sendUniEmailCode`, `verifyUniEmailCode`. Firestore docs `uniEmailCodes/{uid}` and `uniEmailClaims/{email}` (one account per address, claimed in a transaction). Mail via nodemailer + Gmail. Errors as `HttpsError` with `details.reason`.
- `firebase.json` gets the `functions` entry and the functions emulator.

## 8 · Docs

README: the new steps, Gmail app password, secrets, deploy commands, free-tier note.

## 9–11 · Team steps

See the README section "University email codes".

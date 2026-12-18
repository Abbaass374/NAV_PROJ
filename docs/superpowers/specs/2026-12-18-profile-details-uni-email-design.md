# Profile details and university email code

Date: 2026-12-18
Status: approved 2026-12-18

## Why

Google sign-in skips straight past any questions about the person: the app only gets the Google name. The team wants every new account to give its name, age and phone number, and wants students and staff to prove they belong to E-JUST by confirming their university email with a one-time code. It must be free, for testing and the demo.

## Goals

1. A **"Complete your profile"** onboarding step for everyone (Google and email accounts), right after Role:
   - Full name (pre-filled from Google or sign-up)
   - Date of birth (calendar picker; the age is shown, the date is saved)
   - Phone number (Egyptian mobile, required, not verified)
2. A **"Verify your university email"** step for students and staff, after their faculty and major:
   - They type an `@ejust.edu.eg` address (subdomains allowed); other domains are refused.
   - A 6-digit code is emailed; they type it; on success the profile is marked verified and shows a "Verified" badge.
   - Code: 10-minute expiry, 5 tries, resend after 30 s. "Skip for now" is allowed.
3. Free: no paid SMS, no paid email service.

## Non-goals

- Verifying the phone number (SMS costs money).
- Verifying the Google email (Google already did).
- Changing the university email after it's verified (later).

## Approaches considered

| Approach | Trade-off | Decision |
|---|---|---|
| **Cloud Functions + Gmail (app password) via nodemailer** | Code made and checked on the server, stored hashed: real security. Needs Blaze (being turned on for Maps anyway); usage stays inside the free allowance; Gmail sends ~500/day free. | **Chosen** |
| Email service called from the app (EmailJS) | No Blaze needed, but the app knows the code, so anyone can bypass it. | Dropped: not real verification. |
| Firebase "Trigger Email" extension | Also Blaze + SMTP, plus an extension to manage; codes still need our own logic. | Dropped: more moving parts. |
| SMS OTP to the phone | Costs money per SMS. | Dropped: not free. |

## Design

### Onboarding order

```
Role ─┬─ Visitor ─────────► Profile details ─► done
      └─ Student / Staff ─► Profile details ─► Academic ─► University email ─► done
```

- The old "verify your email (link)" step for email-and-password accounts is replaced by the university email step (one email step, not two). Firebase still sends its verification email at sign-up; it's just not a step.
- Reopening the app resumes at the first unfinished step: no role → Role; no phone or birth date → Profile; student/staff without faculty or major → Academic; otherwise → University email.
- Accounts that already finished onboarding before this change are not sent back.

### Profile details step

- Name: required, ≤ 100 characters.
- Date of birth: picker; age must be 15–100. Saved as `dateOfBirth: "YYYY-MM-DD"`.
- Phone: Egyptian mobile `01[0125]` + 8 digits (spaces allowed while typing). Saved as `phone: "+201xxxxxxxxx"`. Shown left-to-right in Arabic too.

### University email step

- Field pre-filled if the account email is already an E-JUST address.
- "Send code" → callable `sendUniEmailCode({email})`, then a 6-box code field and "Verify" → `verifyUniEmailCode({code})`.
- Errors in both languages: wrong domain, already used by another account, wrong code (tries left), expired, too many tries, wait before resending, network.

### Server (Cloud Functions, 2nd gen, TypeScript, `europe-west1`)

- `sendUniEmailCode({email})`: signed-in only; checks the domain; refuses an address another account has verified; at most one send per 30 s and 10 per day per user; makes a 6-digit code, stores `uniEmailCodes/{uid}: {email, codeHash, expiresAt, attempts: 0, lastSentAt, sendsToday, day}` (code hashed with SHA-256 and a server secret); emails it from the team Gmail through nodemailer.
- `verifyUniEmailCode({code})`: checks expiry and tries (5), compares hashes; on success writes `users/{uid}.uniEmail` and `uniEmailVerified: true` with the Admin SDK and deletes the code document.
- Secrets (`firebase functions:secrets:set`): `GMAIL_USER`, `GMAIL_APP_PASSWORD`, `CODE_PEPPER`.

### Data and rules

`users/{uid}` gains `phone`, `dateOfBirth`, `uniEmail`, `uniEmailVerified`.
- The app may write `phone` and `dateOfBirth` (validated shape).
- The app may **never** create or change `uniEmail` or `uniEmailVerified`: only the function does.
- Finishing onboarding now also needs `phone` and `dateOfBirth`.
- `uniEmailCodes/{uid}` stays closed to the app (the existing catch-all).

## Team inputs

1. Blaze plan (already planned for Maps).
2. A Gmail account to send from (a team or project Gmail is best), with 2-Step Verification on and an **app password** created for it. The address and app password are stored as function secrets, never in git.

## Left to the builder

Exact wording, code-field style, error wording, the hashing helper, file layout under `functions/`.

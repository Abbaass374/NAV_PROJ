// The rules for university email codes, kept free of Firebase so they can
// be unit-tested (test/logic.test.ts). index.ts does the reading, writing
// and mailing.
import { createHmac, randomInt, timingSafeEqual } from 'node:crypto';

export const UNIVERSITY_DOMAIN = 'ejust.edu.eg';
export const CODE_LENGTH = 6;
export const CODE_TTL_MS = 10 * 60 * 1000;
export const RESEND_AFTER_MS = 30 * 1000;
export const MAX_SENDS_PER_DAY = 10;
export const MAX_TRIES = 5;

/**
 * Why a call was refused. Sent to the app as `details.reason`; keep in
 * step with UniEmailFailure in lib/features/profile/uni_email_repository.dart.
 */
export type Reason =
  | 'notUniversityEmail'
  | 'emailTaken'
  | 'alreadyVerified'
  | 'noCode'
  | 'wrongCode'
  | 'codeExpired'
  | 'tooManyTries'
  | 'tooSoon'
  | 'dailyLimit'
  | 'unavailable';

/** `uniEmailCodes/{uid}`: the one live code for an account. */
export interface CodeDoc {
  email: string;
  /** HMAC of the code; the code itself is never stored. */
  codeHash: string;
  expiresAt: number;
  /** Wrong tries for this code. */
  attempts: number;
  lastSentAt: number;
  /** UTC day (YYYY-MM-DD) that sendsToday counts. */
  day: string;
  sendsToday: number;
}

// Strict on purpose: the address is also used as a document id.
const EMAIL = /^[a-z0-9._%+-]+@[a-z0-9-]+(\.[a-z0-9-]+)*\.[a-z]{2,}$/;

/** Trimmed, lower-cased address, or null if it isn't one. */
export function normalizeEmail(raw: unknown): string | null {
  if (typeof raw !== 'string') return null;
  const email = raw.trim().toLowerCase();
  return email.length <= 254 && EMAIL.test(email) ? email : null;
}

/** `@ejust.edu.eg` or a subdomain of it. Same rule as the app. */
export function isUniversityEmail(email: string): boolean {
  const domain = email.slice(email.lastIndexOf('@') + 1);
  return domain === UNIVERSITY_DOMAIN || domain.endsWith(`.${UNIVERSITY_DOMAIN}`);
}

/** A random 6-digit code, leading zeros kept. */
export function generateCode(random: (max: number) => number = randomInt): string {
  return random(10 ** CODE_LENGTH).toString().padStart(CODE_LENGTH, '0');
}

/**
 * Keyed hash of the code, tied to the account so a stored hash is useless
 * for any other account. [pepper] is a server secret (CODE_PEPPER).
 */
export function hashCode(code: string, uid: string, pepper: string): string {
  return createHmac('sha256', pepper).update(`${uid}:${code}`).digest('hex');
}

function sameHash(a: string, b: string): boolean {
  const x = Buffer.from(a, 'hex');
  const y = Buffer.from(b, 'hex');
  return x.length === y.length && x.length > 0 && timingSafeEqual(x, y);
}

/** The UTC calendar day, for the daily send limit. */
export function dayKey(nowMs: number): string {
  return new Date(nowMs).toISOString().slice(0, 10);
}

export type SendDecision =
  | { ok: true; day: string; sendsToday: number }
  | { ok: false; reason: 'tooSoon'; retryAfterSeconds: number }
  | { ok: false; reason: 'dailyLimit' };

/** May a new code be sent now, given the last one ([prev])? */
export function decideSend(prev: CodeDoc | undefined, now: number): SendDecision {
  const day = dayKey(now);
  if (prev) {
    const waited = now - prev.lastSentAt;
    if (waited < RESEND_AFTER_MS) {
      return {
        ok: false,
        reason: 'tooSoon',
        retryAfterSeconds: Math.ceil((RESEND_AFTER_MS - waited) / 1000),
      };
    }
    const sent = prev.day === day ? prev.sendsToday : 0;
    if (sent >= MAX_SENDS_PER_DAY) return { ok: false, reason: 'dailyLimit' };
    return { ok: true, day, sendsToday: sent + 1 };
  }
  return { ok: true, day, sendsToday: 1 };
}

export type VerifyDecision =
  | { ok: true; email: string }
  | {
      ok: false;
      reason: 'noCode' | 'codeExpired' | 'tooManyTries' | 'wrongCode';
      triesLeft?: number;
      /** Count this as a wrong try. */
      countAttempt: boolean;
    };

/** Is [codeHash] (of what was typed) right for the live code [doc]? */
export function decideVerify(
  doc: CodeDoc | undefined,
  codeHash: string,
  now: number,
): VerifyDecision {
  if (!doc) return { ok: false, reason: 'noCode', countAttempt: false };
  if (doc.attempts >= MAX_TRIES) {
    return { ok: false, reason: 'tooManyTries', countAttempt: false };
  }
  if (now > doc.expiresAt) {
    return { ok: false, reason: 'codeExpired', countAttempt: false };
  }
  if (sameHash(codeHash, doc.codeHash)) return { ok: true, email: doc.email };
  const triesLeft = MAX_TRIES - doc.attempts - 1;
  return triesLeft > 0
    ? { ok: false, reason: 'wrongCode', triesLeft, countAttempt: true }
    : { ok: false, reason: 'tooManyTries', countAttempt: true };
}

/** The email, in English and Arabic. */
export function codeEmail(code: string): { subject: string; text: string; html: string } {
  const minutes = CODE_TTL_MS / 60000;
  const subject = `${code} is your Campus Nav code`;
  const text = [
    `Your Campus Nav verification code is ${code}.`,
    `It works for ${minutes} minutes. If you didn't ask for it, ignore this email.`,
    '',
    `رمز التحقق الخاص بك في Campus Nav هو ${code}.`,
    `الرمز صالح لمدة ${minutes} دقائق. إذا لم تطلبه، فتجاهل هذه الرسالة.`,
  ].join('\n');
  const html = `<div style="font-family:Arial,sans-serif;font-size:15px;color:#1b1f24">
<p>Your Campus Nav verification code is:</p>
<p style="font-size:28px;font-weight:bold;letter-spacing:6px">${code}</p>
<p>It works for ${minutes} minutes. If you didn't ask for it, ignore this email.</p>
<hr style="border:none;border-top:1px solid #e3e6ea">
<p dir="rtl">رمز التحقق الخاص بك في Campus Nav هو <b>${code}</b>.<br>
الرمز صالح لمدة ${minutes} دقائق. إذا لم تطلبه، فتجاهل هذه الرسالة.</p>
</div>`;
  return { subject, text, html };
}

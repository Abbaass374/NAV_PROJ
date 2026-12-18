import { describe, expect, test } from 'vitest';

import {
  CODE_TTL_MS,
  type CodeDoc,
  codeEmail,
  dayKey,
  decideSend,
  decideVerify,
  generateCode,
  hashCode,
  isUniversityEmail,
  MAX_SENDS_PER_DAY,
  MAX_TRIES,
  normalizeEmail,
} from '../src/logic.js';

const NOW = Date.UTC(2026, 11, 18, 12, 0, 0);
const PEPPER = 'test-pepper';

function codeDoc(extra: Partial<CodeDoc> = {}): CodeDoc {
  return {
    email: 'mo@ejust.edu.eg',
    codeHash: hashCode('123456', 'u1', PEPPER),
    expiresAt: NOW + CODE_TTL_MS,
    attempts: 0,
    lastSentAt: NOW - 60_000,
    day: dayKey(NOW),
    sendsToday: 1,
    ...extra,
  };
}

describe('email addresses', () => {
  test('are trimmed and lower-cased', () => {
    expect(normalizeEmail('  Mo.Ahmed@EJUST.edu.eg ')).toBe('mo.ahmed@ejust.edu.eg');
  });

  test('junk and path-like values are refused', () => {
    for (const value of [undefined, null, 42, '', 'mo', 'mo@', 'a/b@ejust.edu.eg', 'mo@ejust..eg']) {
      expect(normalizeEmail(value), String(value)).toBeNull();
    }
  });

  test('only E-JUST domains count', () => {
    expect(isUniversityEmail('mo@ejust.edu.eg')).toBe(true);
    expect(isUniversityEmail('mo@students.ejust.edu.eg')).toBe(true);
    expect(isUniversityEmail('mo@notejust.edu.eg')).toBe(false);
    expect(isUniversityEmail('mo@ejust.edu.eg.evil.com')).toBe(false);
    expect(isUniversityEmail('mo@gmail.com')).toBe(false);
  });
});

describe('codes', () => {
  test('are 6 digits, leading zeros kept', () => {
    expect(generateCode(() => 42)).toBe('000042');
    expect(generateCode(() => 999_999)).toBe('999999');
    for (let i = 0; i < 50; i++) expect(generateCode()).toMatch(/^\d{6}$/);
  });

  test('hashes depend on the code, the account and the pepper', () => {
    const base = hashCode('123456', 'u1', PEPPER);
    expect(base).toMatch(/^[0-9a-f]{64}$/);
    expect(hashCode('123456', 'u1', PEPPER)).toBe(base);
    expect(hashCode('123457', 'u1', PEPPER)).not.toBe(base);
    expect(hashCode('123456', 'u2', PEPPER)).not.toBe(base);
    expect(hashCode('123456', 'u1', 'other')).not.toBe(base);
  });

  test('the email has the code in both languages', () => {
    const mail = codeEmail('012345');
    expect(mail.subject).toContain('012345');
    expect(mail.text).toContain('Your Campus Nav verification code is 012345.');
    expect(mail.text).toContain('رمز التحقق');
    expect(mail.html).toContain('012345');
  });
});

describe('sending', () => {
  test('the first code can always be sent', () => {
    expect(decideSend(undefined, NOW)).toEqual({ ok: true, day: '2026-12-18', sendsToday: 1 });
  });

  test('waits 30 seconds between codes', () => {
    const prev = codeDoc({ lastSentAt: NOW - 18_500 });
    expect(decideSend(prev, NOW)).toEqual({ ok: false, reason: 'tooSoon', retryAfterSeconds: 12 });
    expect(decideSend(codeDoc({ lastSentAt: NOW - 30_000 }), NOW).ok).toBe(true);
  });

  test('counts sends per day, up to the limit', () => {
    expect(decideSend(codeDoc({ sendsToday: 3 }), NOW)).toMatchObject({ ok: true, sendsToday: 4 });
    expect(decideSend(codeDoc({ sendsToday: MAX_SENDS_PER_DAY }), NOW)).toEqual({
      ok: false,
      reason: 'dailyLimit',
    });
  });

  test('the count starts again the next day', () => {
    const yesterday = codeDoc({ day: '2026-12-17', sendsToday: MAX_SENDS_PER_DAY });
    expect(decideSend(yesterday, NOW)).toEqual({ ok: true, day: '2026-12-18', sendsToday: 1 });
  });
});

describe('verifying', () => {
  const right = hashCode('123456', 'u1', PEPPER);
  const wrong = hashCode('000000', 'u1', PEPPER);

  test('the right code passes and returns the address', () => {
    expect(decideVerify(codeDoc(), right, NOW)).toEqual({ ok: true, email: 'mo@ejust.edu.eg' });
  });

  test('no code sent yet', () => {
    expect(decideVerify(undefined, right, NOW)).toMatchObject({ ok: false, reason: 'noCode', countAttempt: false });
  });

  test('a wrong code counts a try and says how many are left', () => {
    expect(decideVerify(codeDoc(), wrong, NOW)).toEqual({
      ok: false,
      reason: 'wrongCode',
      triesLeft: MAX_TRIES - 1,
      countAttempt: true,
    });
  });

  test('the last wrong try locks the code', () => {
    expect(decideVerify(codeDoc({ attempts: MAX_TRIES - 1 }), wrong, NOW)).toMatchObject({
      reason: 'tooManyTries',
      countAttempt: true,
    });
    // Even the right code is refused once locked.
    expect(decideVerify(codeDoc({ attempts: MAX_TRIES }), right, NOW)).toMatchObject({
      reason: 'tooManyTries',
      countAttempt: false,
    });
  });

  test('codes expire after 10 minutes', () => {
    const doc = codeDoc({ expiresAt: NOW - 1 });
    expect(decideVerify(doc, right, NOW)).toMatchObject({ reason: 'codeExpired', countAttempt: false });
    expect(decideVerify(codeDoc({ expiresAt: NOW }), right, NOW).ok).toBe(true);
  });

  test('another account cannot use the same code', () => {
    const otherAccount = hashCode('123456', 'u2', PEPPER);
    expect(decideVerify(codeDoc(), otherAccount, NOW)).toMatchObject({ reason: 'wrongCode' });
  });
});

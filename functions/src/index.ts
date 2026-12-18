// Cloud Functions for Campus Nav: proving an E-JUST email with a code.
//
//   sendUniEmailCode({email})   emails a 6-digit code (Gmail, free tier)
//   verifyUniEmailCode({code})  checks it; on success marks users/{uid}
//                               uniEmail + uniEmailVerified
//
// Firestore (closed to the app by firestore.rules):
//   uniEmailCodes/{uid}      the live code, hashed (see CodeDoc)
//   uniEmailClaims/{email}   {uid}: one account per verified address
//
// Secrets (firebase functions:secrets:set NAME): GMAIL_USER,
// GMAIL_APP_PASSWORD, CODE_PEPPER. See the README.
import { initializeApp } from 'firebase-admin/app';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall, type FunctionsErrorCode } from 'firebase-functions/https';
import * as logger from 'firebase-functions/logger';
import { defineSecret } from 'firebase-functions/params';
import nodemailer from 'nodemailer';

import {
  CODE_TTL_MS,
  type CodeDoc,
  codeEmail,
  decideSend,
  decideVerify,
  generateCode,
  hashCode,
  isUniversityEmail,
  normalizeEmail,
  type Reason,
} from './logic.js';

initializeApp();

const gmailUser = defineSecret('GMAIL_USER');
const gmailAppPassword = defineSecret('GMAIL_APP_PASSWORD');
const codePepper = defineSecret('CODE_PEPPER');

const options = {
  // Next to Firestore (europe-west1); the app calls this region.
  region: 'europe-west1',
  secrets: [gmailUser, gmailAppPassword, codePepper],
  // A demo: keep it small, so a runaway client can't run up a bill.
  maxInstances: 2,
  memory: '256MiB' as const,
  timeoutSeconds: 30,
};

/** Refuses the call; the app reads `details.reason`. */
function refuse(code: FunctionsErrorCode, reason: Reason, extra: object = {}): never {
  throw new HttpsError(code, reason, { reason, ...extra });
}

function signedInUid(auth: { uid: string } | undefined): string {
  if (!auth) throw new HttpsError('unauthenticated', 'Sign in first.');
  return auth.uid;
}

export const sendUniEmailCode = onCall(options, async (request) => {
  const uid = signedInUid(request.auth);
  const email = normalizeEmail((request.data as { email?: unknown } | null)?.email);
  if (!email || !isUniversityEmail(email)) {
    refuse('invalid-argument', 'notUniversityEmail');
  }

  const db = getFirestore();
  const userRef = db.doc(`users/${uid}`);
  const codeRef = db.doc(`uniEmailCodes/${uid}`);
  const claimRef = db.doc(`uniEmailClaims/${email}`);
  const code = generateCode();
  const now = Date.now();

  await db.runTransaction(async (tx) => {
    const [user, claim, prev] = await Promise.all([
      tx.get(userRef),
      tx.get(claimRef),
      tx.get(codeRef),
    ]);
    if (!user.exists) throw new HttpsError('failed-precondition', 'No profile yet.');
    if (user.get('uniEmailVerified') === true) {
      refuse('failed-precondition', 'alreadyVerified');
    }
    if (claim.exists && claim.get('uid') !== uid) {
      refuse('already-exists', 'emailTaken');
    }
    const decision = decideSend(prev.data() as CodeDoc | undefined, now);
    if (!decision.ok) {
      if (decision.reason === 'tooSoon') {
        refuse('resource-exhausted', 'tooSoon', {
          retryAfterSeconds: decision.retryAfterSeconds,
        });
      }
      refuse('resource-exhausted', 'dailyLimit');
    }
    const doc: CodeDoc = {
      email,
      codeHash: hashCode(code, uid, codePepper.value()),
      expiresAt: now + CODE_TTL_MS,
      attempts: 0,
      lastSentAt: now,
      day: decision.day,
      sendsToday: decision.sendsToday,
    };
    tx.set(codeRef, doc);
  });

  try {
    const transport = nodemailer.createTransport({
      service: 'gmail',
      auth: { user: gmailUser.value(), pass: gmailAppPassword.value() },
    });
    await transport.sendMail({
      from: { name: 'Campus Nav', address: gmailUser.value() },
      to: email,
      ...codeEmail(code),
    });
  } catch (error) {
    // Usually a wrong or revoked app password. The send still counts
    // toward the limits, so a broken setup can't be hammered.
    logger.error('Sending the code email failed', { uid, error: String(error) });
    refuse('unavailable', 'unavailable');
  }
  logger.info('Code sent', { uid });
  return { sent: true };
});

type VerifyOutcome =
  | { kind: 'ok' }
  | { kind: 'alreadyVerified' }
  | { kind: 'taken' }
  | { kind: 'refused'; reason: Reason; triesLeft?: number };

export const verifyUniEmailCode = onCall(options, async (request) => {
  const uid = signedInUid(request.auth);
  const raw = (request.data as { code?: unknown } | null)?.code;
  const code = typeof raw === 'string' ? raw.trim() : '';

  const db = getFirestore();
  const userRef = db.doc(`users/${uid}`);
  const codeRef = db.doc(`uniEmailCodes/${uid}`);
  const now = Date.now();

  // Returns instead of throwing, so a wrong try is still saved.
  const outcome = await db.runTransaction<VerifyOutcome>(async (tx) => {
    const [user, saved] = await Promise.all([tx.get(userRef), tx.get(codeRef)]);
    if (user.get('uniEmailVerified') === true) return { kind: 'alreadyVerified' };

    const doc = saved.data() as CodeDoc | undefined;
    const decision = decideVerify(doc, hashCode(code, uid, codePepper.value()), now);
    if (!decision.ok) {
      if (decision.countAttempt) {
        tx.update(codeRef, { attempts: FieldValue.increment(1) });
      }
      return { kind: 'refused', reason: decision.reason, triesLeft: decision.triesLeft };
    }

    const claimRef = db.doc(`uniEmailClaims/${decision.email}`);
    const claim = await tx.get(claimRef);
    if (claim.exists && claim.get('uid') !== uid) return { kind: 'taken' };

    tx.set(claimRef, { uid, claimedAt: FieldValue.serverTimestamp() });
    tx.update(userRef, { uniEmail: decision.email, uniEmailVerified: true });
    tx.delete(codeRef);
    return { kind: 'ok' };
  });

  switch (outcome.kind) {
    case 'ok':
      logger.info('University email verified', { uid });
      return { verified: true };
    case 'alreadyVerified':
      return { verified: true };
    case 'taken':
      return refuse('already-exists', 'emailTaken');
    case 'refused':
      return refuse(
        outcome.reason === 'wrongCode' ? 'invalid-argument' : 'failed-precondition',
        outcome.reason,
        outcome.triesLeft === undefined ? {} : { triesLeft: outcome.triesLeft },
      );
  }
});

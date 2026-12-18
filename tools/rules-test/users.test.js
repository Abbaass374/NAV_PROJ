// Firestore security rules tests for users/{uid}.
// Needs the Firestore emulator; see package.json for the command.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
  deleteDoc,
  Timestamp,
} from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, test } from 'vitest';

const rulesPath = fileURLToPath(new URL('../../firestore.rules', import.meta.url));

let env;

const alice = { uid: 'alice', email: 'alice@ejust.edu.eg' };
const bob = { uid: 'bob', email: 'bob@gmail.com' };

const dbAs = (user) =>
  env.authenticatedContext(user.uid, { email: user.email }).firestore();

const newProfile = (user, extra = {}) => ({
  name: 'Alice',
  email: user.email,
  provider: 'password',
  locale: 'en',
  onboardingComplete: false,
  createdAt: serverTimestamp(),
  ...extra,
});

// The "Complete your profile" answers, needed to finish onboarding.
const details = { phone: '+201012345678', dateOfBirth: '2004-05-17' };

// Writes a profile directly, bypassing the rules, as the starting state.
async function seed(user, data = {}) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users', user.uid), {
      name: 'Alice',
      email: user.email,
      provider: 'password',
      locale: 'en',
      onboardingComplete: false,
      createdAt: Timestamp.fromMillis(1_700_000_000_000),
      ...data,
    });
  });
}

beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-campus-nav',
    firestore: { rules: readFileSync(rulesPath, 'utf8') },
  });
});

afterAll(async () => {
  await env?.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
});

describe('creating a profile', () => {
  test('the owner can create a valid profile', async () => {
    await assertSucceeds(
      setDoc(doc(dbAs(alice), 'users', alice.uid), newProfile(alice)),
    );
  });

  test('nobody can create a profile for someone else', async () => {
    await assertFails(
      setDoc(doc(dbAs(bob), 'users', alice.uid), newProfile(alice)),
    );
  });

  test('signed-out users cannot create profiles', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(setDoc(doc(db, 'users', alice.uid), newProfile(alice)));
  });

  test('cannot start with onboarding already finished', async () => {
    await assertFails(
      setDoc(
        doc(dbAs(alice), 'users', alice.uid),
        newProfile(alice, { onboardingComplete: true, role: 'visitor' }),
      ),
    );
  });

  test('the email must match the signed-in account', async () => {
    await assertFails(
      setDoc(
        doc(dbAs(alice), 'users', alice.uid),
        newProfile(alice, { email: 'someone@else.com' }),
      ),
    );
  });

  test('unknown fields are rejected', async () => {
    await assertFails(
      setDoc(
        doc(dbAs(alice), 'users', alice.uid),
        newProfile(alice, { isAdmin: true }),
      ),
    );
  });

  test('the app cannot choose its own createdAt', async () => {
    await assertFails(
      setDoc(
        doc(dbAs(alice), 'users', alice.uid),
        newProfile(alice, { createdAt: Timestamp.fromMillis(0) }),
      ),
    );
  });

  test('invalid role, locale or provider is rejected', async () => {
    const ref = doc(dbAs(alice), 'users', alice.uid);
    await assertFails(setDoc(ref, newProfile(alice, { role: 'admin' })));
    await assertFails(setDoc(ref, newProfile(alice, { locale: 'fr' })));
    await assertFails(setDoc(ref, newProfile(alice, { provider: 'apple' })));
  });
});

describe('reading and deleting', () => {
  test('the owner can read and delete their profile', async () => {
    await seed(alice);
    const ref = doc(dbAs(alice), 'users', alice.uid);
    await assertSucceeds(getDoc(ref));
    await assertSucceeds(deleteDoc(ref));
  });

  test('other users cannot read or delete it', async () => {
    await seed(alice);
    const ref = doc(dbAs(bob), 'users', alice.uid);
    await assertFails(getDoc(ref));
    await assertFails(deleteDoc(ref));
  });

  test('signed-out users cannot read it', async () => {
    await seed(alice);
    const db = env.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(db, 'users', alice.uid)));
  });
});

describe('onboarding', () => {
  test('saving answers step by step is allowed', async () => {
    await seed(alice);
    const ref = doc(dbAs(alice), 'users', alice.uid);
    await assertSucceeds(updateDoc(ref, { role: 'student' }));
    await assertSucceeds(updateDoc(ref, { facultyCode: 'ENG', majorCode: null }));
    await assertSucceeds(updateDoc(ref, { majorCode: 'CS', studyYear: 3 }));
  });

  test('a visitor can finish without a faculty', async () => {
    await seed(alice, { role: 'visitor', ...details });
    await assertSucceeds(
      updateDoc(doc(dbAs(alice), 'users', alice.uid), {
        onboardingComplete: true,
      }),
    );
  });

  test('a student cannot finish without a faculty and major', async () => {
    await seed(alice, { role: 'student', facultyCode: 'ENG', ...details });
    await assertFails(
      updateDoc(doc(dbAs(alice), 'users', alice.uid), {
        onboardingComplete: true,
      }),
    );
  });

  test('a student with faculty and major can finish', async () => {
    await seed(alice, {
      role: 'student',
      facultyCode: 'ENG',
      majorCode: 'CS',
      ...details,
    });
    await assertSucceeds(
      updateDoc(doc(dbAs(alice), 'users', alice.uid), {
        onboardingComplete: true,
      }),
    );
  });

  test('cannot finish onboarding without a role', async () => {
    await seed(alice);
    await assertFails(
      updateDoc(doc(dbAs(alice), 'users', alice.uid), {
        onboardingComplete: true,
      }),
    );
  });

  test('the role can change before onboarding is finished', async () => {
    await seed(alice, { role: 'student' });
    await assertSucceeds(
      updateDoc(doc(dbAs(alice), 'users', alice.uid), { role: 'staff' }),
    );
  });

  test('the role is fixed after onboarding', async () => {
    await seed(alice, {
      role: 'student',
      facultyCode: 'ENG',
      majorCode: 'CS',
      onboardingComplete: true,
    });
    await assertFails(
      updateDoc(doc(dbAs(alice), 'users', alice.uid), { role: 'visitor' }),
    );
  });

  test('language and study year stay editable after onboarding', async () => {
    await seed(alice, { role: 'visitor', onboardingComplete: true });
    await assertSucceeds(
      updateDoc(doc(dbAs(alice), 'users', alice.uid), {
        locale: 'ar',
        studyYear: 2,
      }),
    );
  });

  test('createdAt and provider cannot be changed', async () => {
    await seed(alice);
    const ref = doc(dbAs(alice), 'users', alice.uid);
    await assertFails(updateDoc(ref, { createdAt: Timestamp.fromMillis(0) }));
    await assertFails(updateDoc(ref, { provider: 'google' }));
  });

  test('study year must be between 1 and 7', async () => {
    await seed(alice);
    const ref = doc(dbAs(alice), 'users', alice.uid);
    await assertFails(updateDoc(ref, { studyYear: 0 }));
    await assertFails(updateDoc(ref, { studyYear: 9 }));
  });
});

describe('profile details', () => {
  test('phone and date of birth can be saved together', async () => {
    await seed(alice, { role: 'student' });
    await assertSucceeds(
      updateDoc(doc(dbAs(alice), 'users', alice.uid), {
        name: 'Alice A.',
        ...details,
      }),
    );
  });

  test('the phone must be an Egyptian mobile in +201… form', async () => {
    await seed(alice);
    const ref = doc(dbAs(alice), 'users', alice.uid);
    await assertFails(updateDoc(ref, { phone: '01012345678' }));
    await assertFails(updateDoc(ref, { phone: '+201312345678' }));
    await assertFails(updateDoc(ref, { phone: '+2010123456789' }));
    await assertFails(updateDoc(ref, { phone: 1012345678 }));
  });

  test('the date of birth must be YYYY-MM-DD', async () => {
    await seed(alice);
    const ref = doc(dbAs(alice), 'users', alice.uid);
    await assertFails(updateDoc(ref, { dateOfBirth: '17/05/2004' }));
    await assertFails(
      updateDoc(ref, { dateOfBirth: Timestamp.fromMillis(0) }),
    );
  });

  test('a visitor cannot finish without phone and date of birth', async () => {
    await seed(alice, { role: 'visitor', phone: details.phone });
    await assertFails(
      updateDoc(doc(dbAs(alice), 'users', alice.uid), {
        onboardingComplete: true,
      }),
    );
  });

  test('accounts onboarded before the details existed still work', async () => {
    await seed(alice, { role: 'visitor', onboardingComplete: true });
    await assertSucceeds(
      updateDoc(doc(dbAs(alice), 'users', alice.uid), { locale: 'ar' }),
    );
  });
});

describe('university email', () => {
  test('the app cannot mark its own university email verified', async () => {
    await seed(alice, { role: 'student' });
    const ref = doc(dbAs(alice), 'users', alice.uid);
    await assertFails(updateDoc(ref, { uniEmailVerified: true }));
    await assertFails(updateDoc(ref, { uniEmail: 'alice@ejust.edu.eg' }));
  });

  test('a new profile cannot arrive already verified', async () => {
    await assertFails(
      setDoc(
        doc(dbAs(alice), 'users', alice.uid),
        newProfile(alice, {
          uniEmail: 'alice@ejust.edu.eg',
          uniEmailVerified: true,
        }),
      ),
    );
  });

  test('the server-set fields survive the app\'s other edits', async () => {
    await seed(alice, {
      role: 'visitor',
      onboardingComplete: true,
      uniEmail: 'alice@ejust.edu.eg',
      uniEmailVerified: true,
    });
    const ref = doc(dbAs(alice), 'users', alice.uid);
    await assertSucceeds(updateDoc(ref, { locale: 'ar' }));
    await assertFails(updateDoc(ref, { uniEmailVerified: false }));
  });

  test('code and claim documents are closed to the app', async () => {
    const db = dbAs(alice);
    await assertFails(getDoc(doc(db, 'uniEmailCodes', alice.uid)));
    await assertFails(
      setDoc(doc(db, 'uniEmailCodes', alice.uid), { codeHash: 'x' }),
    );
    await assertFails(getDoc(doc(db, 'uniEmailClaims', 'alice@ejust.edu.eg')));
  });
});

describe('everything else', () => {
  test('other collections are closed', async () => {
    const db = dbAs(alice);
    await assertFails(getDoc(doc(db, 'buildings', 'LIB')));
    await assertFails(setDoc(doc(db, 'buildings', 'LIB'), { name: 'x' }));
    await assertFails(getDoc(doc(db, 'users', alice.uid, 'visits', 'v1')));
  });
});

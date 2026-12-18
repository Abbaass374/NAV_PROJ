// The checks that run before Firestore is touched. The rest needs the
// emulators (Java), see the README.
import { beforeAll, describe, expect, test } from 'vitest';

type Callable = { run: (request: unknown) => Promise<unknown> };
let fns: { sendUniEmailCode: Callable; verifyUniEmailCode: Callable };

beforeAll(async () => {
  process.env.GCLOUD_PROJECT ??= 'demo-campus-nav';
  fns = (await import('../src/index.js')) as unknown as typeof fns;
});

async function errorOf(call: Promise<unknown>) {
  try {
    await call;
  } catch (e) {
    const err = e as { code: string; details?: { reason?: string } };
    return { code: err.code, reason: err.details?.reason };
  }
  throw new Error('expected the call to be refused');
}

describe('sendUniEmailCode', () => {
  test('needs a signed-in user', async () => {
    expect(await errorOf(fns.sendUniEmailCode.run({ data: { email: 'mo@ejust.edu.eg' } }))).toEqual({
      code: 'unauthenticated',
      reason: undefined,
    });
  });

  test('refuses other domains with a reason the app understands', async () => {
    const request = { data: { email: 'mo@gmail.com' }, auth: { uid: 'u1', token: {} } };
    expect(await errorOf(fns.sendUniEmailCode.run(request))).toEqual({
      code: 'invalid-argument',
      reason: 'notUniversityEmail',
    });
  });
});

describe('verifyUniEmailCode', () => {
  test('needs a signed-in user', async () => {
    expect(await errorOf(fns.verifyUniEmailCode.run({ data: { code: '123456' } }))).toMatchObject({
      code: 'unauthenticated',
    });
  });
});

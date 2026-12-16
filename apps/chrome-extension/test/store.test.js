import test from 'node:test';
import assert from 'node:assert/strict';
import { checkTag, productionSettings, publish } from '../store.mjs';

test('store builds use only the public production configuration', () => {
  const values = {
    environment: 'production', webAppUrl: 'https://app.pomodoist.com',
    supabaseUrl: 'https://pomodoist.supabase.co', supabaseAnonKey: 'sb_publishable_public',
    turnstileSiteKey: 'public',
  };
  const script = overrides => 'window.pomodoistRuntimeConfig = ' + JSON.stringify({ ...values, ...overrides }) + ';';
  assert.equal(productionSettings(script()).SUPABASE_URL, values.supabaseUrl);
  for (const change of [{ environment: 'staging' }, { webAppUrl: 'https://web.example.test' },
    { supabaseUrl: 'https://api.example.test' }, { supabaseAnonKey: 'sb_publishable_validation_only' },
    { supabaseAnonKey: 'private' }, { turnstileSiteKey: '' }]) {
    assert.throws(() => productionSettings(script(change)));
  }
  assert.throws(() => productionSettings(script() + 'run();'));
});

test('only matching stable release tags can submit', () => {
  const manifest = { version: '1.2.1.140', version_name: '1.2.1 (140)' };
  checkTag(manifest, 'v1.2.1');
  for (const tag of ['main', 'v1.2.0', 'v1.2.1-rc.5']) assert.throws(() => checkTag(manifest, tag));
  assert.throws(() => checkTag({ ...manifest, version_name: '1.2.1-rc.5 (140)' }, 'v1.2.1'));
});

const options = { publisher: 'pub-1', item: 'a'.repeat(32), version: '1.2.1.140',
  token: 'test-token', zip: Buffer.from('fake archive') };
const published = crxVersion => ({ publishedItemRevisionStatus: { distributionChannels: [{ crxVersion }] } });

function simulate(...responses) {
  const calls = [];
  const request = async (url, init) => {
    calls.push({ url, ...init });
    const data = responses.shift();
    assert.ok(data, 'unexpected API request');
    return Response.json(data, { status: data.http || 200 });
  };
  return { calls, run: () => publish(options, request, async () => {}) };
}

test('uploads raw zip, waits for processing and requests publication after review', async () => {
  const { calls, run } = simulate(published('1.2.1.99'), { uploadState: 'IN_PROGRESS' },
    { lastAsyncUploadState: 'IN_PROGRESS' }, { lastAsyncUploadState: 'SUCCEEDED' }, { state: 'PENDING_REVIEW' });
  assert.equal(await run(), 'PENDING_REVIEW');
  const name = 'v2/publishers/pub-1/items/' + options.item;
  assert.deepEqual(calls.map(c => c.method), ['GET', 'POST', 'GET', 'GET', 'POST']);
  assert.equal(calls[0].url, 'https://chromewebstore.googleapis.com/' + name + ':fetchStatus');
  assert.equal(calls[1].url, 'https://chromewebstore.googleapis.com/upload/' + name + ':upload?uploadType=media');
  assert.equal(calls[1].body, options.zip);
  assert.equal(calls[4].url, 'https://chromewebstore.googleapis.com/' + name + ':publish');
  assert.deepEqual(JSON.parse(calls[4].body), { publishType: 'DEFAULT_PUBLISH' });
  for (const call of calls) {
    assert.equal(call.headers.Authorization, 'Bearer ' + options.token);
    assert.equal(call.redirect, 'error');
  }
});

test('synchronous upload and publication', async () => {
  const { run } = simulate({}, { uploadState: 'SUCCEEDED', crxVersion: options.version }, { state: 'PUBLISHED' });
  assert.equal(await run(), 'PUBLISHED');
});

test('preflight blocks conflicts, unavailable items and old versions', async () => {
  for (const status of [published(options.version), published('1.10.0'), { takenDown: true }, { warned: true },
    { submittedItemRevisionStatus: { state: 'PENDING_REVIEW' } }, { submittedItemRevisionStatus: { state: 'STAGED' } },
    { lastAsyncUploadState: 'IN_PROGRESS' }, { http: 403 }]) {
    const { run, calls } = simulate(status);
    await assert.rejects(run);
    assert.equal(calls.length, 1);
  }
});

test('failed, unexpected and timed-out uploads never publish', async () => {
  for (const responses of [[{ http: 400 }], [{ uploadState: 'FAILED' }],
    [{ uploadState: 'SUCCEEDED', crxVersion: '1.0' }],
    [{ uploadState: 'IN_PROGRESS' }, { lastAsyncUploadState: 'FAILED' }],
    [{ uploadState: 'IN_PROGRESS' }, ...Array(30).fill({ lastAsyncUploadState: 'IN_PROGRESS' })]]) {
    const { run, calls } = simulate({}, ...responses);
    await assert.rejects(run);
    assert.equal(calls.length, responses.length + 1);
    assert.ok(calls.every(call => !call.url.endsWith(':publish')));
  }
});

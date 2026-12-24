import { execFileSync } from 'node:child_process';
import { readFile, rm } from 'node:fs/promises';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { setTimeout as sleep } from 'node:timers/promises';
import { build, configuration, manifestFor } from './build.mjs';

const web = 'https://app.pomodoist.com';
const output = fileURLToPath(new URL('../../build/chrome-store/', import.meta.url));
const archive = output + 'pomodoist-chrome.zip';

export function productionSettings(script) {
  // Parse only the public JSON payload. Never execute remote JavaScript in CI.
  const match = script.trim().match(/^window\.pomodoistRuntimeConfig\s*=\s*(\{.*\});?$/s);
  if (!match) throw new Error('Unrecognized public configuration.');
  const config = JSON.parse(match[1]);
  if (config.environment !== 'production' || config.webAppUrl !== web ||
      config.supabaseUrl !== 'https://pomodoist.supabase.co' ||
      !config.turnstileSiteKey?.trim() || config.supabaseAnonKey === 'sb_publishable_validation_only') {
    throw new Error('Expected the production app, backend and Turnstile configuration.');
  }
  const settings = {
    APP_ENV: 'production', WEB_APP_URL: web, SUPABASE_URL: config.supabaseUrl,
    SUPABASE_ANON_KEY: config.supabaseAnonKey, TURNSTILE_SITE_KEY: config.turnstileSiteKey,
  };
  configuration(settings);
  return settings;
}

export function checkTag(manifest, tag) {
  const version = manifest.version.split('.').slice(0, 3).join('.');
  if (tag !== 'v' + version || !manifest.version_name.startsWith(version + ' (')) {
    throw new Error('Publication requires a stable tag matching the Flutter release.');
  }
}

async function packageStore() {
  const response = await fetch(web + '/config.js', { redirect: 'error', signal: AbortSignal.timeout(20000) });
  if (!response.ok) throw new Error('Cannot read production configuration: ' + response.status);
  const settings = productionSettings(await response.text());
  const manifest = manifestFor(configuration(settings));
  if (process.env.CWS_RELEASE_TAG) checkTag(manifest, process.env.CWS_RELEASE_TAG);
  const directory = await build({ ...settings, GITHUB_SHA: process.env.GITHUB_SHA }, output + 'extension');
  await rm(archive, { force: true });
  execFileSync('zip', ['-qr', archive, '.'], { cwd: directory });
  execFileSync('unzip', ['-tq', archive]);
  console.log('Packaged Pomodoist', manifest.version_name, archive);
}

function versionNumber(version) {
  const parts = version.split('.');
  if (parts.length > 4 || parts.some(p => !/^(0|[1-9]\d*)$/.test(p) || Number(p) > 65535)) {
    throw new Error('Invalid Chrome version.');
  }
  return [...parts, '0', '0', '0'].slice(0, 4).reduce((n, p) => n * 65536n + BigInt(p), 0n);
}

export async function publish({ publisher, item, token, version, zip }, request = fetch, wait = sleep) {
  if (!/^[\w-]+$/.test(publisher || '') || !/^[a-p]{32}$/.test(item || '') || !token?.trim()) {
    throw new Error('Missing or invalid Chrome Web Store publisher, extension ID or token.');
  }
  const name = 'publishers/' + publisher + '/items/' + item;
  async function api(method, body) {
    const upload = method === 'upload';
    const url = 'https://chromewebstore.googleapis.com/' + (upload ? 'upload/' : '') +
      'v2/' + name + ':' + method + (upload ? '?uploadType=media' : '');
    const headers = { Authorization: 'Bearer ' + token };
    if (body) headers['Content-Type'] = upload ? 'application/zip' : 'application/json';
    const response = await request(url, {
      method: body ? 'POST' : 'GET', headers, body, redirect: 'error', signal: AbortSignal.timeout(60000),
    });
    if (!response.ok) throw new Error('Chrome Web Store ' + method + ' failed: HTTP ' + response.status);
    return response.json();
  }

  const next = versionNumber(version);
  const status = await api('fetchStatus');
  if (status.takenDown || status.warned || status.lastAsyncUploadState === 'IN_PROGRESS') {
    throw new Error('Check policy warnings or unfinished uploads in the Developer Dashboard.');
  }
  const pending = status.submittedItemRevisionStatus;
  if (pending && !['REJECTED', 'CANCELLED'].includes(pending.state)) {
    throw new Error('An existing submission needs attention: ' + pending.state);
  }
  for (const channel of status.publishedItemRevisionStatus?.distributionChannels ?? []) {
    if (versionNumber(channel.crxVersion) >= next) throw new Error('Increment the extension version before publishing.');
  }
  const upload = await api('upload', zip);
  if (upload.crxVersion && upload.crxVersion !== version) throw new Error('Unexpected uploaded version.');
  let state = upload.uploadState;
  for (let attempt = 0; state === 'IN_PROGRESS' && attempt < 30; attempt++) {
    await wait(10000);
    state = (await api('fetchStatus')).lastAsyncUploadState;
  }
  if (state !== 'SUCCEEDED') throw new Error('Upload did not complete: ' + state);
  const result = await api('publish', JSON.stringify({ publishType: 'DEFAULT_PUBLISH' }));
  if (!['PENDING_REVIEW', 'PUBLISHED', 'PUBLISHED_TO_TESTERS'].includes(result.state)) {
    throw new Error('Check the submission in the Developer Dashboard: ' + result.state);
  }
  return result.state;
}

async function submit() {
  const manifest = JSON.parse(execFileSync('unzip', ['-p', archive, 'manifest.json'], { encoding: 'utf8' }));
  checkTag(manifest, process.env.GITHUB_REF_NAME);
  const state = await publish({
    publisher: process.env.CWS_PUBLISHER_ID, item: process.env.CWS_EXTENSION_ID,
    token: process.env.CWS_ACCESS_TOKEN, version: manifest.version, zip: await readFile(archive),
  });
  console.log('Pomodoist', manifest.version, state);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  if (process.argv[2] === 'package') await packageStore();
  else if (process.argv[2] === 'submit') await submit();
  else throw new Error('Expected package or submit.');
}

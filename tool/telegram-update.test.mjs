import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdtemp, mkdir, readFile, readdir, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import test from 'node:test';
import { manifest, update, verifyDestinations } from './telegram-update.mjs';

test('production update accepts only the expected bot, Mini App and webhook', () => {
  const config = { miniApp: 'https://app.pomodoist.com/telegram/',
    webhook: 'https://pomodoist.supabase.co/functions/v1/pomodoist-telegram/webhook' };
  const bot = { username: 'pomodoist_bot' }, menu = { web_app: { url: config.miniApp } };
  const hook = { url: config.webhook.replace('pomodoist.', 'ewauihswbwduvklrozke.') };
  verifyDestinations(config, bot, menu, hook);
  verifyDestinations(config, bot, menu, { url: config.webhook });
  assert.throws(() => verifyDestinations(config, { username: 'pomodoist_test_bot' }, menu, hook));
  assert.throws(() => verifyDestinations(config, bot, {}, hook));
  assert.throws(() => verifyDestinations(config, bot, menu, { url: hook.url + '/other' }));
});

function fixture(options = {}) {
  const calls = [];
  let deployed = false;
  const plan = {
    apply: true, before: 'old', after: 'new',
    edge() { return { version: deployed ? 2 : 1, changed: deployed ? [] : ['bot.ts'] }; },
    deploy() { calls.push('deploy'); deployed = true; },
    webHost(publish) { calls.push(publish ? 'publish' : 'check'); },
    verify() { calls.push('verify'); },
    publicAssets() { calls.push('compare'); return 'new'; },
    ...options,
  };
  return { calls, run: () => update(plan) };
}

test('check mode and already-current production never publish', async () => {
  const check = fixture({ apply: false });
  await check.run();
  assert.deepEqual(check.calls, ['check', 'verify']);
  const same = fixture({ before: 'new', edge: () => ({ version: 1, changed: [] }) });
  await same.run();
  assert.deepEqual(same.calls, ['check', 'verify', 'compare']);
});

test('bot changes are verified before the web files are published', async () => {
  const both = fixture();
  await both.run();
  assert.deepEqual(both.calls, ['check', 'verify', 'deploy', 'verify', 'publish', 'compare']);
  const webOnly = fixture({ edge: () => ({ version: 1, changed: [] }) });
  await webOnly.run();
  assert.deepEqual(webOnly.calls, ['check', 'verify', 'publish', 'compare']);
  const mismatch = fixture({ edge: () => ({ version: 1, changed: ['bot.ts'] }) });
  await assert.rejects(mismatch.run, /differs/);
  assert.ok(!mismatch.calls.includes('publish'));
  await assert.rejects(fixture({ publicAssets: () => 'old' }).run, /checksums/);
});

// Run the actual host script on temporary files with no network or Docker daemon.
test('asset transfer backs up the old files and rejects stale or damaged releases', async t => {
  const dir = await mkdtemp(path.join(tmpdir(), 'telegram-assets-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const files = ['quick-add.js', 'app.js', 'index.html'];
  const live = path.join(dir, 'web/telegram'), build = path.join(dir, 'build');
  for (const folder of [live, build]) {
    await mkdir(folder, { recursive: true });
    for (const name of files) {
      if (folder === live && name === 'quick-add.js') continue;
      await writeFile(path.join(folder, name), (folder === live ? 'old' : 'new') + name);
    }
  }
  await writeFile(path.join(dir, 'web/config.js'), 'production');
  const hash = createHash('sha256').update('production').digest('hex');
  const digest = folder => manifest(files, name => readFile(path.join(folder, name)).catch(error => {
    if (error.code === 'ENOENT') return null;
    throw error;
  }));
  const before = await digest(live), after = await digest(build);
  const target = await readFile(new URL('./deploy/telegram-assets.sh', import.meta.url), 'utf8');
  const script = `
    flock() { return 0; }
    docker() {
      case "$1" in
        ps) echo 'container ghcr.io/kabanya/pomodoist-web:test' ;;
        cp) cp -R "$root/telegram" "$3" ;;
        exec) (
          shift
          if [[ $1 == -i ]]; then shift; fi
          if [[ $1 == -w ]]; then cd "$2"; shift 2; fi
          shift; "$@"
        ) ;;
        *) exit 20 ;;
      esac
    }
  ` + target.replace('root=/usr/share/nginx/html', 'root="$PWD/web"')
    .replace('base=/var/backups/pomodoist', 'base="$PWD/backups"');
  const env = { ...process.env, COPYFILE_DISABLE: '1' };
  const input = execFileSync('tar', ['-cf', '-', ...files], { cwd: build, env });
  const publish = (old, next) => execFileSync('bash', ['-ec', script, 'test', 'publish', hash, old, next, ...files],
    { input, cwd: dir, env, stdio: 'pipe' });
  assert.throws(() => publish(after, after), /changed/);
  assert.throws(() => publish(before, 'wrong'), /differ/);
  assert.equal(await digest(live), before);
  // Fail the last move after both an added and a replaced file.
  await writeFile(path.join(dir, 'mv'), '#!/bin/sh\nif [ "$3" = index.html ]; then exit 1; fi\nexec /bin/mv "$@"\n', { mode: 0o700 });
  env.PATH = dir + path.delimiter + process.env.PATH;
  assert.throws(() => publish(before, after));
  assert.equal(await digest(live), before);
  env.PATH = process.env.PATH;
  publish(before, after);
  assert.equal(await digest(live), after);
  assert.equal(await readFile(path.join(dir, 'web/config.js'), 'utf8'), 'production');
  for (const backup of await readdir(path.join(dir, 'backups'))) {
    assert.equal(await digest(path.join(dir, 'backups', backup, 'previous')), before);
  }
});

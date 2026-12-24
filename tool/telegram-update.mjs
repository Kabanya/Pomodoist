// Update the two Telegram surfaces without rebuilding or restarting the web app.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdtemp, readFile, readdir, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { parseArgs } from 'node:util';
import { telegramApi, telegramConfiguration } from './configure-telegram-bot.mjs';
import { loadEnv, miniAppFiles, miniAppSource, root } from './web-companions.mjs';

const project = 'ewauihswbwduvklrozke';
const web = 'https://app.pomodoist.com';
const api = 'https://pomodoist.supabase.co';
const slug = 'pomodoist-telegram';
const endpoint = '/functions/v1/' + slug;
const release = path.join(root, 'build/telegram/release/telegram');
const server = path.join(root, 'server');
const functions = path.join(server, 'supabase/functions');
const assets = [...miniAppFiles.filter(name => name !== 'index.html'), 'index.html'];
const sha = bytes => createHash('sha256').update(bytes).digest('hex');
const check = (condition, message) => { if (!condition) throw new Error(message); };
const run = (bin, args, options) => execFileSync(bin, args, {
  encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'], timeout: 120000, maxBuffer: 16 * 1024 * 1024, ...options,
});
const cli = (cwd, ...args) => run('supabase', [...args, '--project-ref', project, '--output', 'json'], { cwd });
const fetchChecked = (url, options) => fetch(url, { redirect: 'error', signal: AbortSignal.timeout(20000), ...options });

export function verifyDestinations(config, bot, menu, hook) {
  check(config.miniApp === web + '/telegram/' && bot?.username === 'pomodoist_bot' &&
    menu?.web_app?.url === config.miniApp, 'Expected the production Pomodoist bot and Mini App menu.');
  // The custom domain and canonical project URL serve the same function.
  const allowed = [api, 'https://' + project + '.supabase.co'].map(base => base + endpoint + '/webhook');
  check(allowed.includes(config.webhook) && allowed.includes(hook?.url), 'Unexpected production Telegram webhook.');
}

async function verifyBot(config) {
  const call = telegramApi(config.token);
  const [bot, menu, hook] = await Promise.all(['getMe', 'getChatMenuButton', 'getWebhookInfo'].map(m => call(m, {})));
  verifyDestinations(config, bot, menu, hook);
  const post = (url, headers, body) => fetchChecked(url, {
    method: 'POST', headers: { 'content-type': 'application/json', ...headers }, body: JSON.stringify(body),
  });
  const [noop, unsigned] = await Promise.all([
    post(hook.url, { 'X-Telegram-Bot-Api-Secret-Token': config.secret }, { update_id: 0 }),
    post(api + endpoint, { Origin: web }, { apiVersion: 1, action: 'snapshot' }),
  ]);
  check(noop.ok && (await noop.json()).ok === true, 'Telegram webhook check failed.');
  check(unsigned.status === 401 && (await unsigned.json()).code === 'telegram_context_required',
    'Unexpected response to an unsigned Mini App request.');
}

async function publicFile(location, optional = false) {
  const res = await fetchChecked(web + location, { cache: 'no-store' });
  if (optional && res.status === 404) return null;
  check(res.ok, 'Cannot read ' + location + ' (HTTP ' + res.status + ').');
  return Buffer.from(await res.arrayBuffer());
}

export async function manifest(names, load) {
  const lines = await Promise.all(names.map(async name => {
    const bytes = await load(name);
    return (bytes === null ? 'missing' : sha(bytes)) + '  ' + name + '\n';
  }));
  return sha(lines.join(''));
}

const publicAssets = () => manifest(assets, name =>
  publicFile('/telegram/' + (name === 'index.html' ? '' : name), name !== 'index.html'));

function verifyConfig(config) {
  const profile = JSON.parse(config.toString().replace(/^window\.pomodoistRuntimeConfig = /, '').trim().replace(/;$/, ''));
  check(profile.environment === 'production' && profile.webAppUrl === web && profile.supabaseUrl === api,
    'Use the production Mini App release configuration.');
}

async function releaseAssets() {
  verifyConfig(await readFile(path.join(release, '../config.js')));
  return manifest(assets, async name => {
    const bytes = await readFile(path.join(release, name));
    check(bytes.equals(await readFile(miniAppSource(name))), 'Stale release file ' + name);
    if (name.endsWith('.js')) run(process.execPath, ['--check', name], { cwd: release, stdio: 'inherit' });
    return bytes;
  });
}

async function edgeState() {
  const work = await mkdtemp(path.join(tmpdir(), 'telegram-edge-'));
  try {
    const fn = JSON.parse(cli(work, 'functions', 'list')).find(f => f.slug === slug);
    check(fn?.status === 'ACTIVE' && fn.verify_jwt === false, 'Unexpected Telegram function status or authentication mode.');
    const { rows } = JSON.parse(cli(work, 'db', 'query', '--linked',
      "select version from supabase_migrations.schema_migrations where name like '%telegram%'"));
    for (const file of await readdir(path.join(server, 'supabase/migrations'))) {
      if (/^\d+_.*telegram.*\.sql$/.test(file)) {
        check(rows.some(r => r.version === file.split('_')[0]), 'Apply the required database migration first: ' + file);
      }
    }
    cli(work, 'functions', 'download', slug, '--use-api');
    const remote = path.join(work, 'supabase/functions');
    const graph = JSON.parse(run('deno', ['info', '--json', 'functions/' + slug + '/index.ts'], { cwd: path.dirname(functions) }));
    const local = graph.modules.filter(m => m.specifier.startsWith('file:'))
      .map(m => path.relative(functions, fileURLToPath(m.specifier)));
    check(local.includes(slug + '/index.ts') && local.every(name => !name.startsWith('..')),
      'Unexpected Telegram dependency outside the functions directory.');
    const deployed = (await readdir(remote, { recursive: true, withFileTypes: true }))
      .filter(f => f.isFile()).map(f => path.relative(remote, path.join(f.parentPath, f.name)));
    const changed = [];
    for (const name of new Set([...local, ...deployed])) {
      if (!local.includes(name) || !deployed.includes(name) ||
          !(await readFile(path.join(remote, name))).equals(await readFile(path.join(functions, name)))) changed.push(name);
    }
    return { version: fn.version, changed };
  } finally { await rm(work, { recursive: true, force: true }); }
}

async function webHost(settings, publish, configHash, before, after) {
  const { TELEGRAM_SSH: destination, TELEGRAM_SSH_KEY: key } = settings;
  check(destination && /^[\w.][\w.@-]*$/.test(destination), 'Set DEPLOY__TELEGRAM_SSH in .env.setup and run make setup-telegram.');
  const script = await readFile(path.join(root, 'tool/deploy/telegram-assets.sh'), 'utf8');
  const args = [publish ? 'publish' : 'check', configHash, before, after, ...assets];
  const quote = value => "'" + value.replaceAll("'", "'\\''") + "'";
  const input = publish ? run('tar', ['-cf', '-', ...assets], {
    cwd: release, encoding: 'buffer', env: { ...process.env, COPYFILE_DISABLE: '1' },
  }) : Buffer.alloc(0);
  try {
    const message = run('ssh', ['-T', '-o', 'BatchMode=yes', '-o', 'ConnectTimeout=12', '-o', 'ForwardAgent=no',
      '-o', 'StrictHostKeyChecking=yes', ...(key ? ['-o', 'IdentitiesOnly=yes', '-i', key] : []),
      '--', destination, 'bash -ec ' + [script, 'telegram-update', ...args].map(quote).join(' ')],
    { input, stdio: ['pipe', 'pipe', 'pipe'] });
    console.log(message.trim());
  } catch (error) {
    throw new Error('Production web host check or upload failed. ' + (error.stderr || '').trim());
  }
}

export async function update({ apply, edge, deploy, verify, webHost, publicAssets, before, after }) {
  const current = await edge();
  console.log('Bot v' + current.version + ' — ' + (current.changed.join(', ') || 'up to date'));
  console.log('Mini App — ' + (before === after ? 'up to date' : 'update available'));
  await webHost(false);
  await verify();
  if (!apply) return console.log('Checks passed. No changes published.');
  if (current.changed.length) {
    await deploy();
    const next = await edge();
    check(next.version > current.version && !next.changed.length, 'Deployed function differs from local source.');
    await verify();
    console.log('Verified Telegram function v' + next.version);
  }
  if (before !== after) await webHost(true);
  check(await publicAssets() === after, 'Published Mini App checksums do not match the release.');
  console.log('Verified production Mini App, bot menu, webhook and authentication.');
}

async function main() {
  const { values } = parseArgs({ options: {
    'deploy-config': { type: 'string', default: '.env.deploy' }, apply: { type: 'boolean' },
  } });
  const settings = await loadEnv(values['deploy-config']);
  const bot = telegramConfiguration(await loadEnv(path.join(root, '.env.telegram.production')));
  const after = await releaseAssets();
  console.log('Checking production Telegram…');
  const [before, config] = await Promise.all([publicAssets(), publicFile('/config.js')]);
  verifyConfig(config);
  await update({
    apply: values.apply, before, after, publicAssets, edge: edgeState, verify: () => verifyBot(bot),
    deploy: () => {
      const options = { cwd: path.dirname(functions), stdio: 'inherit' };
      run('deno', ['check', 'functions/' + slug + '/index.ts'], options);
      run('deno', ['test', '--allow-read', '--allow-env', 'functions/' + slug, '../../apps/telegram-mini-app/core_test.ts'], options);
      cli(server, 'functions', 'deploy', slug, '--use-api');
    },
    webHost: publish => webHost(settings, publish, sha(config), before, after),
  });
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main().catch(error => {
    console.error(error.cmd ? 'Command failed: ' + error.cmd.split(' ').slice(0, 3).join(' ') + '. Check CLI access and configuration.' : error.message);
    process.exitCode = 1;
  });
}

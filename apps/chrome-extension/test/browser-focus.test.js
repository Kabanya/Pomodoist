import assert from 'node:assert/strict';
import {createHash, createHmac, webcrypto} from 'node:crypto';
import {readFile} from 'node:fs/promises';
import test from 'node:test';
import {setTimeout as delay} from 'node:timers/promises';
import vm from 'node:vm';
import {active, blocked, bridgePorts, domain, rulesFor} from '../src/protection.js';

const source = (await readFile(new URL('../src/browser-focus.js', import.meta.url), 'utf8'))
  .replace(/^import .*;\n/gm, '').replace(/^export /gm, '');
const guardSource = await readFile(new URL('../src/guard.js', import.meta.url), 'utf8');
const pairSource = await readFile(new URL('../src/browser-pair.js', import.meta.url), 'utf8');
const blockedSource = (await readFile(new URL('../src/blocked.js', import.meta.url), 'utf8')).replace(/^import .*;\n/, '');
const profile = '970d8aed-84c4-4e52-b87b-a2e81e6977c9';
const token = Buffer.alloc(32, 1).toString('base64url');
const invitation = Buffer.alloc(32, 2).toString('base64url');
const serverChallenge = Buffer.alloc(32, 3).toString('base64url');
const clientId = createHash('sha256').update(token).digest('hex');
const port = bridgePorts()[0];
const epoch = Date.parse('2026-11-28T12:00:00Z');
const pairing = {token, flavor:'production', port};
const app = 'moz-extension://browser-uuid/';
const setup = `http://127.0.0.1:${port}/browser/setup#${invitation}`;
const plain = value => JSON.parse(JSON.stringify(value));
const snapshot = (extra = {}) => ({version:1, status:'running', phase:'work', expiresAt:new Date(epoch + 60000).toISOString(),
  remainingSeconds:60, taskTitle:'Write report', profile:{blockedCategories:['video'], overrides:[]},
  assignments:[{id:'distraction.test', kind:'domain', category:'video'}], ...extra});

function desktop({flavor = 'production', listening = port, proofIsValid = true, protection = null} = {}) {
  const sockets = [];
  let online = true;
  class Socket extends EventTarget {
    static OPEN = 1;
    constructor(url) {
      super();
      this.url = new URL(url);
      this.messages = [];
      this.readyState = 0;
      sockets.push(this);
      queueMicrotask(() => {
        if (this.readyState !== 0) return;
        if (!online || Number(this.url.port) !== listening) { this.close(); return; }
        this.readyState = Socket.OPEN;
        this.dispatchEvent(new Event('open'));
      });
    }
    push(message) {
      queueMicrotask(() => this.dispatchEvent(new MessageEvent('message', {data:JSON.stringify(message)})));
    }
    send(text) {
      if (this.readyState !== Socket.OPEN) throw new Error('Socket is closed');
      const message = JSON.parse(text);
      this.messages.push(message);
      const proof = role => createHmac('sha256', token)
        .update(JSON.stringify([role, this.clientChallenge, serverChallenge, listening])).digest('hex');
      if (message.type === 'pair' && message.secret === invitation) this.push({type:'paired', token, flavor, port:listening});
      if (message.type === 'hello' && message.clientId === clientId) {
        this.clientChallenge = message.challenge;
        this.push({type:'proof', challenge:serverChallenge, proof:proofIsValid ? proof('server') : '0'.repeat(64)});
      }
      if (message.type === 'auth' && message.proof === proof('client')) this.push({type:'state', revision:1, protection});
      if (message.type === 'ping') this.push({type:'pong'});
    }
    close() {
      if (this.readyState === 3) return;
      this.readyState = 3;
      queueMicrotask(() => this.dispatchEvent(new Event('close')));
    }
  }
  return {Socket, sockets, stop:() => { online = false; }, restart:() => { online = true; }};
}

function timerFixture() {
  const pending = new Map();
  let id = 0;
  const schedule = (callback, delay) => { pending.set(++id, {callback, delay}); return id; };
  const clear = key => pending.delete(key);
  return {pending, setTimeout:schedule, setInterval:schedule, clearTimeout:clear, clearInterval:clear};
}

function loadWorker(Socket, clock = () => epoch) {
  const timers = timerFixture();
  class Clock extends Date { static now() { return clock(); } }
  const exports = vm.runInNewContext(`${source}\n({BrowserFocus, connectBrowser});`, {
    browserName:'Firefox', active:(state, now = clock()) => active(state, now),
    blocked:(state, host, now = clock()) => blocked(state, host, now),
    rulesFor:(state, now = clock()) => rulesFor(state, now), bridgePorts, domain,
    WebSocket:Socket, crypto:webcrypto, TextEncoder, URL, AbortController, btoa, Date:Clock, ...timers,
  });
  return {...exports, timers};
}

async function waitFor(predicate) {
  const deadline = Date.now() + 3000;
  while (Date.now() < deadline) {
    const result = predicate();
    if (result) return result;
    await delay(1);
  }
  assert.fail('The worker did not produce the expected event');
}

function event() {
  const listeners = [];
  return {addListener:listener => listeners.push(listener), emit:(...args) => listeners.map(listener => listener(...args))};
}

function extensionApi(saved = {}, os = 'linux') {
  const tabs = [{id:1, url:setup}, {id:2, url:'https://distraction.test/video', active:false},
    {id:3, url:'https://allowed.test/', active:true}];
  const frames = new Map([[3, [0]]]);
  const calls = {injections:[], guards:[], alerts:[], deadlines:new Map(), rules:[]};
  const controls = {allowed:true, beforeRules:async () => {}};
  const api = {
    storage:{local:{get:async () => saved, set:async value => Object.assign(saved, plain(value)),
      remove:async key => delete saved[key]}},
    runtime:{id:'browser@pomodoist.com', getURL:path => `${app}${path}`, onMessage:event(), onStartup:event(), onInstalled:event(),
      getPlatformInfo:async () => ({os}), sendMessage:async message => calls.alerts.push(message.event)},
    permissions:{contains:async () => controls.allowed, onAdded:event(), onRemoved:event()},
    alarms:{onAlarm:event(), create:async (name, value) => calls.deadlines.set(name, plain(value)),
      clear:async name => calls.deadlines.delete(name)},
    tabs:{onActivated:event(), onUpdated:event(), onRemoved:event(),
      query:async filter => filter?.url ? tabs.slice(0, 1) : tabs,
      get:async id => tabs.find(tab => tab.id === id),
      sendMessage:async (id, value, target) => {
        const present = frames.get(id) ?? [];
        if (!present.length || target && !present.includes(target.frameId)) throw new Error('No frame guard');
        calls.guards.push({id, ...plain(value), frame:target?.frameId});
        return {blocked:value.blocked};
      }},
    scripting:{executeScript:async ({target, files}) => {
      calls.injections.push({target:plain(target), file:files[0]});
      const ids = target.allFrames ? [0, 7] : [0];
      if (files[0] === 'src/guard.js') frames.set(target.tabId, ids);
      return ids.map(frameId => ({frameId}));
    }},
    declarativeNetRequest:{getSessionRules:async () => calls.rules,
      updateSessionRules:async ({addRules = []}) => { await controls.beforeRules(); calls.rules = plain(addRules); }},
  };
  async function request(message, url = setup, tab = tabs[0], frameId = 0, trusted = true) {
    return new Promise(resolve => {
      const sender = {id:trusted ? api.runtime.id : 'outside', url, tab, frameId};
      if (!api.runtime.onMessage.emit(message, sender, value => resolve(plain(value))).some(Boolean)) resolve(null);
    });
  }
  return {api, saved, calls, controls, tabs, request};
}

test('requires the desktop proof before signing with the browser credential', async () => {
  const {Socket, sockets} = desktop({proofIsValid:false});
  const {connectBrowser} = loadWorker(Socket);
  await assert.rejects(connectBrowser(port, profile, {credential:pairing}), /connection unavailable/);
  const [hello] = sockets[0].messages;
  assert.deepEqual(sockets[0].messages.map(message => message.type), ['hello']);
  assert.equal(hello.clientId, clientId);
  assert.match(hello.challenge, /^[A-Za-z0-9_-]{43}$/);
  assert.ok(!JSON.stringify(sockets[0].messages).includes(token));
});

test('pairs only from the current loopback setup page and sends no credential back to its content script', async () => {
  const {Socket, sockets} = desktop({protection:snapshot()});
  const {BrowserFocus} = loadWorker(Socket);
  const {api, saved, calls, request, tabs} = extensionApi({'browser-focus-profile':profile});
  const worker = new BrowserFocus(api);
  worker.start();
  await worker.ready;
  api.runtime.onInstalled.emit();
  await waitFor(() => calls.injections.some(({file, target}) => file === 'src/browser-pair.js' && target.tabId === 1));
  const pairMessage = {type:'browserPair', secret:invitation};
  assert.equal(await request(pairMessage, 'https://not-loopback.test/browser/setup'), null);
  assert.equal(await request(pairMessage, setup, tabs[0], 2), null);
  assert.equal(await request(pairMessage, setup, tabs[0], 0, false), null);
  assert.deepEqual(await request(pairMessage, setup.replace(invitation, token)), {ok:false});
  assert.equal(sockets.length, 0);
  assert.deepEqual(await request(pairMessage), {ok:true});
  assert.deepEqual(saved['browser-focus-pairing'], pairing);
  const socket = sockets[0];
  assert.deepEqual(socket.messages[0], {type:'pair', name:'Firefox', profileId:profile, secret:invitation});
  assert.deepEqual(socket.messages.slice(1, 3).map(message => message.type), ['hello', 'auth']);
  assert.ok(!JSON.stringify(socket.messages).includes(token));
});

test('acknowledges after rules and all injected background frames apply, then releases on desktop close', async () => {
  const {Socket, sockets, stop} = desktop({protection:snapshot()});
  const {BrowserFocus, timers} = loadWorker(Socket);
  const {api, calls, controls, saved, tabs, request} = extensionApi({'browser-focus-profile':profile});
  const worker = new BrowserFocus(api);
  worker.start();
  await worker.ready;
  let finishRules;
  controls.beforeRules = () => new Promise(resolve => { finishRules = resolve; });
  await request({type:'browserPair', secret:invitation});
  const socket = sockets[0];
  await waitFor(() => worker.connection?.revision === 1 && finishRules);
  assert.ok(!socket.messages.some(message => message.type === 'ack'));
  controls.beforeRules = async () => {};
  finishRules();
  const ack = () => socket.messages.at(-1);
  await waitFor(() => ack()?.type === 'ack');
  assert.deepEqual(ack(), {type:'ack', revision:1, applied:true});
  assert.deepEqual(calls.rules.map(rule => rule.action.type), ['redirect']);
  assert.deepEqual(calls.guards.filter(entry => entry.id === 2 && entry.blocked).map(entry => entry.frame), [0, 7]);
  const page = await request({type:'blockState'}, `${app}blocked.html?guard=1`, tabs[1], 3);
  assert.equal(page.value.taskTitle, 'Write report');
  const imitatedBlockPage = await request({type:'blockState'}, `${app}blocked.html`, tabs[2], 7);
  assert.equal(imitatedBlockPage, null);
  await request({type:'returnToTask'}, `${app}blocked.html?guard=1`, tabs[1], 3);
  assert.deepEqual(ack(), {type:'return'});
  [...timers.pending.values()].find(timer => timer.delay === 15000).callback();
  assert.deepEqual(ack(), {type:'ping'});

  let continueQueue;
  worker.enqueue(() => new Promise(resolve => { continueQueue = resolve; }));
  await waitFor(() => continueQueue);
  stop();
  socket.push({type:'state', revision:2, protection:null});
  socket.close();
  await waitFor(() => worker.connection === null);
  continueQueue();
  await worker.tail;
  assert.equal(worker.snapshot, null);
  assert.equal(saved['browser-focus-lease'], undefined);
  assert.equal(calls.rules.length, 0);
  assert.ok(calls.guards.some(entry => entry.id === 2 && entry.blocked === false));
});

test('only scans candidates of its stored environment and persists a verified port move', async () => {
  const [first, second] = bridgePorts('staging');
  const {Socket, sockets} = desktop({flavor:'staging', listening:second});
  const {BrowserFocus} = loadWorker(Socket);
  const restored = {token, flavor:'staging', port:first};
  const {api, saved} = extensionApi({'browser-focus-pairing':restored, 'browser-focus-profile':profile});
  const worker = new BrowserFocus(api);
  worker.start();
  await waitFor(() => worker.connection?.applied === true);
  assert.equal(saved['browser-focus-pairing'].port, second);
  assert.equal(Number(sockets[0].url.port), first);
  assert.ok(sockets.every(socket => bridgePorts('staging').includes(Number(socket.url.port))));
  assert.ok(sockets.every(socket => socket.url.pathname === '/browser/connect'));
  assert.ok(!JSON.stringify(sockets.flatMap(socket => socket.messages)).includes(token));
});

test('reports missing host access, recovers after grant and releases locally at the confirmed deadline', async () => {
  const {Socket, sockets} = desktop({protection:snapshot()});
  let now = epoch;
  const {BrowserFocus} = loadWorker(Socket, () => now);
  const {api, calls, controls, saved, tabs, request} = extensionApi({'browser-focus-pairing':pairing});
  controls.allowed = false;
  const worker = new BrowserFocus(api);
  worker.start();
  await waitFor(() => worker.connection?.applied === false);
  assert.deepEqual(sockets[0].messages.at(-1), {type:'ack', revision:1, applied:false});
  controls.allowed = true;
  api.permissions.onAdded.emit();
  await waitFor(() => worker.connection?.applied === true);
  assert.deepEqual(sockets[0].messages.at(-1), {type:'ack', revision:1, applied:true});
  assert.equal(calls.deadlines.get('browser-focus-expiry').when, epoch + 60000);
  now += 60001;
  api.alarms.onAlarm.emit({name:'browser-focus-expiry'});
  await worker.tail;
  assert.deepEqual(sockets[0].messages.at(-1), {type:'ack', revision:1, applied:false});
  assert.equal(calls.rules.length, 0);
  assert.equal(saved['browser-focus-lease'], undefined);
  assert.deepEqual((await request({type:'guard'}, tabs[1].url, tabs[1])).value, {blocked:false, expiresAt:null});
});

test('restores the last confirmed lease when the worker wakes while the desktop is offline', {timeout:3000}, async () => {
  const {Socket, stop} = desktop();
  stop();
  const {BrowserFocus} = loadWorker(Socket, () => epoch + 5000);
  const {api, calls, tabs, request} = extensionApi({'browser-focus-pairing':pairing,
    'browser-focus-profile':profile, 'browser-focus-lease':{snapshot:snapshot(), readAt:epoch}});
  const send = api.tabs.sendMessage;
  api.tabs.sendMessage = async (id, value, target) => {
    if (value.blocked && target?.frameId === 7) {
      return (await request({type:'guard'}, 'https://video-frame.test/', tabs.find(tab => tab.id === id), target.frameId)).value;
    }
    return send(id, value, target);
  };
  const worker = new BrowserFocus(api);
  worker.start();
  await worker.ready;
  assert.ok(calls.rules.some(rule => rule.action.type === 'redirect'));
  assert.ok(calls.guards.some(entry => entry.id === 2 && entry.blocked));
  const page = await request({type:'blockState'}, `${app}blocked.html?guard=1`, tabs[1], 4);
  assert.equal(page.value.remainingSeconds, 55);
  assert.equal(calls.deadlines.get('browser-focus-expiry').when, epoch + 60000);
});

test('permission revocation releases existing guards, and a denied restart waits for access before reapplying', async () => {
  const {Socket, sockets, stop} = desktop({protection:snapshot()});
  const {BrowserFocus} = loadWorker(Socket);
  const {api, saved, calls, controls, tabs, request} = extensionApi({'browser-focus-pairing':pairing});
  const worker = new BrowserFocus(api);
  worker.start();
  await waitFor(() => worker.connection?.applied === true);
  assert.ok(calls.rules.some(rule => rule.action.type === 'redirect'));
  assert.ok(calls.guards.some(entry => entry.id === 2 && entry.blocked));

  controls.allowed = false;
  const guardedUrl = tabs[1].url;
  delete tabs[1].url;
  api.permissions.onRemoved.emit();
  await worker.tail;
  assert.equal(calls.rules.length, 0);
  assert.ok(calls.guards.some(entry => entry.id === 2 && entry.blocked === false));
  assert.deepEqual(sockets[0].messages.at(-1), {type:'ack', revision:1, applied:false});
  assert.deepEqual((await request({type:'guard'}, guardedUrl, tabs[1])).value, {blocked:false, expiresAt:null});

  stop();
  const restored = extensionApi(saved);
  restored.controls.allowed = false;
  const restartedWorker = new BrowserFocus(restored.api);
  restartedWorker.start();
  await restartedWorker.ready;
  assert.equal(restored.calls.rules.length, 0);
  assert.ok(!restored.calls.guards.some(entry => entry.id === 2 && entry.blocked));
  assert.deepEqual((await restored.request({type:'guard'}, guardedUrl, restored.tabs[1])).value, {blocked:false, expiresAt:null});

  restored.controls.allowed = true;
  restored.api.permissions.onAdded.emit();
  await restartedWorker.tail;
  assert.ok(restored.calls.rules.some(rule => rule.action.type === 'redirect'));
  assert.ok(restored.calls.guards.some(entry => entry.id === 2 && entry.blocked));
  const guard = await restored.request({type:'guard'}, guardedUrl, restored.tabs[1]);
  assert.deepEqual(guard.value, {blocked:true, expiresAt:snapshot().expiresAt});
});

test('site access changed in browser settings is detected without a permissions event', async () => {
  const {Socket} = desktop({protection:snapshot()});
  const {BrowserFocus} = loadWorker(Socket);
  const {api, calls, controls, tabs, request} = extensionApi({'browser-focus-pairing':pairing});
  const worker = new BrowserFocus(api);
  worker.start();
  await waitFor(() => worker.connection?.applied === true);

  controls.allowed = false;
  const guard = await request({type:'guard'}, tabs[1].url, tabs[1]);
  assert.deepEqual(guard.value, {blocked:false, expiresAt:null});
  await waitFor(() => worker.connection.applied === false);
  assert.equal(calls.rules.length, 0);
  assert.ok(calls.guards.some(entry => entry.id === 2 && entry.blocked === false));

  controls.allowed = true;
  api.tabs.onActivated.emit({tabId:2});
  await waitFor(() => worker.connection.applied === true);
  assert.ok(calls.rules.length > 0);

  controls.allowed = false;
  api.alarms.onAlarm.emit({name:'browser-focus-wake'});
  await waitFor(() => worker.connection.applied === false);
  assert.equal(calls.rules.length, 0);
});

test('Windows block state exposes only the connected flavor route while the confirmed lease is active', async () => {
  for (const [flavor, returnUrl] of Object.entries({production:'pomodoist://focus', staging:'pomodoist-stg://focus',
    development:'pomodoist-dev://focus'})) {
    const listening = bridgePorts(flavor)[0];
    const {Socket, sockets, stop} = desktop({flavor, listening, protection:snapshot()});
    let now = epoch;
    const {BrowserFocus} = loadWorker(Socket, () => now);
    const {api, tabs, request} = extensionApi({'browser-focus-pairing':{token, flavor, port:listening}}, 'win');
    const worker = new BrowserFocus(api);
    worker.start();
    const read = async () => (await request({type:'blockState'}, `${app}blocked.html?guard=1`, tabs[1], 4)).value;
    await waitFor(() => worker.connection?.applied === true);
    assert.equal((await read()).returnUrl, returnUrl);
    now += 60001;
    assert.equal((await read()).returnUrl, undefined);
    now = epoch;
    stop();
    sockets[0].close();
    await waitFor(() => !worker.connection);
    assert.equal((await read()).returnUrl, undefined);
  }
});

test('a visible tab reconnects to the saved desktop port during broad discovery backoff', async () => {
  const {Socket, sockets, stop, restart} = desktop({protection:snapshot()});
  stop();
  const {BrowserFocus, timers} = loadWorker(Socket);
  const {api, tabs, request} = extensionApi({'browser-focus-pairing':pairing});
  const worker = new BrowserFocus(api);
  worker.start();
  await worker.ready;
  await waitFor(() => worker.retryTimer && !worker.connecting);
  const usedPorts = sockets.length;
  const wholeScanTimer = worker.retryTimer;
  const timer = await waitFor(() => worker.fastRetryTimer);
  const poll = timers.pending.get(timer).callback();
  await poll;
  const next = worker.fastRetryTimer;
  assert.equal(timers.pending.get(next).delay, 1000);
  assert.equal(worker.retryTimer, wholeScanTimer);
  restart();
  await timers.pending.get(next).callback();
  await waitFor(() => worker.connection?.applied === true);
  assert.ok(sockets.slice(usedPorts).every(socket => Number(socket.url.port) === port));
  assert.deepEqual((await request({type:'guard'}, tabs[1].url, tabs[1])).value,
    {blocked:true, expiresAt:snapshot().expiresAt});
});

test('a queried blocked tab that navigates to an allowed host receives release only', async () => {
  const {Socket, sockets} = desktop({protection:snapshot()});
  const {BrowserFocus} = loadWorker(Socket);
  const {api, calls, tabs} = extensionApi({'browser-focus-pairing':pairing});
  const worker = new BrowserFocus(api);
  worker.start();
  await waitFor(() => worker.connection?.applied === true);
  const staleTabs = plain(tabs);
  api.tabs.query = async () => staleTabs;
  tabs[1].url = 'https://allowed.test/new-document';
  calls.guards.length = 0;
  sockets[0].push({type:'state', revision:2, protection:snapshot({taskTitle:'New task'})});
  await waitFor(() => sockets[0].messages.at(-1)?.revision === 2);
  assert.deepEqual(calls.guards.filter(guard => guard.id === 2).map(guard => [guard.blocked, guard.topHostname]),
    [[false, 'allowed.test']]);
});

test('only the embedded block page promises preservation and a trusted Windows click opens the validated route directly', async () => {
  for (const embedded of [false, true]) {
    const calls = [];
    const nodes = new Map();
    const window = {};
    window.parent = embedded ? {postMessage() {}} : window;
    const location = {search:embedded ? '?guard=1' : '', assign:href => calls.push(href)};
    let returnUrl = 'pomodoist-dev://focus';
    const browser = {runtime:{id:'ext', onMessage:event(), sendMessage:async ({type}) => {
      calls.push(type);
      return {ok:true, value:{...snapshot({expiresAt:new Date(Date.now()+10000).toISOString()}), returnUrl}};
    }}};
    const document = {getElementById(id) {
      if (!nodes.has(id)) nodes.set(id, {addEventListener(_name, callback) { this.click = callback; }});
      return nodes.get(id);
    }};
    vm.runInNewContext(blockedSource, {browser, document, window, location, URLSearchParams,
      localize() {}, text:value => value, setInterval() {}});
    await delay(1);
    assert.equal(nodes.get('preserved').hidden, !embedded);
    nodes.get('return').click({isTrusted:true});
    assert.equal(calls.at(-1), 'pomodoist-dev://focus');
    returnUrl = 'https://untrusted.test/focus';
    browser.runtime.onMessage.emit({event:'focus-block-state'}, {id:'ext'});
    await delay(1);
    nodes.get('return').click({isTrusted:true});
    assert.equal(calls.at(-1), 'returnToTask');
  }
});

test('setup retries privately and announces success only after removing the pairing fragment', async () => {
  const timers = timerFixture();
  const requests = [];
  const announcements = [];
  const location = new URL(setup);
  const document = new EventTarget();
  document.readyState = 'loading';
  const window = new EventTarget();
  window.top = window;
  window.postMessage = (message, origin) => announcements.push({message:plain(message), origin, href:location.href});
  const history = {replaceState:(_state, _title, next) => { location.href = new URL(next, location.href).href; }};
  const browser = {runtime:{sendMessage:async message => {
    requests.push(plain(message));
    return {ok:requests.length === 2};
  }}};
  vm.runInNewContext(pairSource, {browser, document, history, location, window, URL, ...timers});
  const retry = await waitFor(() => [...timers.pending.values()].find(timer => timer.delay === 1000));
  assert.equal(location.href, setup);
  assert.deepEqual(announcements, []);
  retry.callback();
  await waitFor(() => location.hash === '');
  assert.deepEqual(requests, Array(2).fill({type:'browserPair', secret:invitation}));
  assert.deepEqual(announcements, []);
  document.dispatchEvent(new Event('DOMContentLoaded'));
  assert.deepEqual(announcements, [{message:{type:'pomodoist-browser-paired'}, origin:location.origin, href:location.href}]);
  assert.ok(!JSON.stringify(announcements).includes(invitation));
});

function mediaPage(topFrame, clock) {
  const timers = timerFixture();
  class Clock extends Date { static now() { return clock(); } }
  class Element extends EventTarget {
    style = {};
    children = [];
    setAttribute(name, value) { this[name] = value; }
    append(...items) { for (const item of items) { item.parent = this; this.children.push(item); } }
    attachShadow() { return new Element(); }
    remove() { this.parent.children = this.parent.children.filter(child => child !== this); this.parent = null; }
    get isConnected() { return this.parent !== null && this.parent !== undefined; }
  }
  const counters = {pause:0, play:0, fullscreen:0, webkitFullscreen:0};
  const video = {paused:false, webkitDisplayingFullscreen:true,
    pause() { this.paused = true; counters.pause++; },
    play() { this.paused = false; counters.play++; },
    webkitExitFullscreen() { this.webkitDisplayingFullscreen = false; counters.webkitFullscreen++; }};
  const document = new EventTarget();
  Object.assign(document, {documentElement:new Element(), createElement:() => new Element(), fullscreenElement:video,
    exitFullscreen:async () => { document.fullscreenElement = null; counters.fullscreen++; }, querySelectorAll:() => [video]});
  const window = new EventTarget();
  window.top = topFrame ? window : {};
  const onMessage = event();
  let releaseCheck;
  const browser = {i18n:{getMessage:() => ''}, runtime:{id:'ext', onMessage, getURL:path => `${app}${path}`,
    sendMessage:() => new Promise(resolve => { releaseCheck = resolve; })}};
  vm.runInNewContext(guardSource, {browser, Date:Clock, document, window, ...timers});
  const apply = value => {
    let response;
    onMessage.emit({event:'protection', ...value}, {id:'ext'}, result => { response = plain(result); });
    return response;
  };
  return {apply, counters, document, timers, video, releaseCheck};
}

test('guard exits actual fullscreen, pauses media in top and child frames, and releases without autoplay', async () => {
  let now = epoch;
  const main = mediaPage(true, () => now);
  const child = mediaPage(false, () => now);
  const expiresAt = new Date(epoch + 500).toISOString();
  for (const page of [main, child]) {
    assert.deepEqual(page.apply({blocked:true, expiresAt}), {blocked:true});
    assert.deepEqual(page.counters, {pause:1, play:0, fullscreen:1, webkitFullscreen:1});
    assert.equal(page.document.fullscreenElement, null);
    assert.equal(page.video.paused, true);
    page.releaseCheck({ok:true, value:{blocked:false}});
  }
  await new Promise(resolve => setImmediate(resolve));
  assert.equal(main.document.documentElement.children[0]['data-testid'], 'blocking-overlay');
  assert.equal(child.document.documentElement.children.length, 0);

  main.apply({blocked:false});
  now += 501;
  [...child.timers.pending.values()].find(timer => timer.delay === 250).callback();
  for (const page of [main, child]) {
    assert.equal(page.document.documentElement.children.length, 0);
    assert.equal(page.timers.pending.size, 0);
    assert.equal(page.video.paused, true);
    assert.equal(page.counters.play, 0);
  }
});

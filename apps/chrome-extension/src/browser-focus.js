import {browserName} from './browser-config.js';
import {active, blocked, bridgePorts, domain, rulesFor} from './protection.js';

const PROFILE = 'browser-focus-profile';
const PAIRING = 'browser-focus-pairing';
const LEASE = 'browser-focus-lease';
const WAKE = 'browser-focus-wake';
const EXPIRY = 'browser-focus-expiry';
const ORIGINS = ['http://*/*', 'https://*/*'];
const SETUP = 'http://127.0.0.1/browser/setup*';
const GUARD = 'src/guard.js';
const CHALLENGE = /^[A-Za-z0-9_-]{43}$/;
const PROOF = /^[a-f0-9]{64}$/;
const FLAVORS = ['production', 'staging', 'development'];
const RETURN_URLS = {production:'pomodoist://focus', staging:'pomodoist-stg://focus', development:'pomodoist-dev://focus'};
const ALL_PORTS = new Set(FLAVORS.flatMap(bridgePorts));
const text = new TextEncoder();

function setupUrl(value) {
  try {
    const url = new URL(value);
    if (url.protocol === 'http:' && url.hostname === '127.0.0.1' &&
        !url.username && !url.password && !url.search && url.pathname === '/browser/setup' &&
        ALL_PORTS.has(Number(url.port))) return url;
  } catch {}
  return null;
}

function pairingIsValid(value) {
  return typeof value?.token === 'string' && CHALLENGE.test(value.token) &&
    FLAVORS.includes(value.flavor) && bridgePorts(value.flavor).includes(value.port);
}

function stateIsValid(value) {
  if (value.type !== 'state' || !Number.isSafeInteger(value.revision) || value.revision < 0) return false;
  const state = value.protection;
  return state === null || state?.version === 1 && Array.isArray(state.assignments) &&
    Number.isFinite(Date.parse(state.expiresAt)) &&
    (state.profile === null || typeof state.profile === 'object' &&
      (state.profile.overrides === undefined || Array.isArray(state.profile.overrides)));
}

const hex = data => Array.from(new Uint8Array(data), byte => byte.toString(16).padStart(2, '0')).join('');
const proofBytes = proof => Uint8Array.from(proof.match(/../g), byte => Number.parseInt(byte, 16));
const proofInput = (role, client, server, port) => text.encode(JSON.stringify([role, client, server, port]));
const challenge = () => btoa(String.fromCharCode(...crypto.getRandomValues(new Uint8Array(32))))
  .replaceAll('+', '-').replaceAll('/', '_').replace(/=+$/, '');

export function connectBrowser(port, profileId, {credential, secret, signal} = {}) {
  return new Promise((resolve, reject) => {
    const socket = new WebSocket(`ws://127.0.0.1:${port}/browser/connect`);
    const pending = [];
    let session = null;
    let listener = null;
    let step;
    let key;
    let clientChallenge;
    const send = message => socket.send(JSON.stringify(message));
    const timer = setTimeout(fail, 1500);
    const clearDeadline = () => {
      clearTimeout(timer);
      signal?.removeEventListener('abort', fail);
    };

    function fail() {
      clearDeadline();
      socket.close();
      reject(new Error('Desktop Focus connection unavailable'));
    }

    async function hello() {
      step = 'hello';
      const bytes = text.encode(credential.token);
      const [digest, importedKey] = await Promise.all([
        crypto.subtle.digest('SHA-256', bytes),
        crypto.subtle.importKey('raw', bytes, {name:'HMAC', hash:'SHA-256'}, false, ['sign', 'verify']),
      ]);
      key = importedKey;
      clientChallenge = challenge();
      send({type:'hello', clientId:hex(digest), challenge:clientChallenge});
    }

    signal?.addEventListener('abort', fail, {once:true});
    if (signal?.aborted) { fail(); return; }
    socket.addEventListener('error', () => { if (!session) fail(); });
    socket.addEventListener('close', () => { if (!session) fail(); });
    socket.addEventListener('open', () => {
      if (secret) {
        step = 'pair';
        send({type:'pair', secret, name:browserName, profileId});
      } else {
        hello().catch(fail);
      }
    });
    socket.addEventListener('message', async event => {
      try {
        const limit = session || step === 'auth' ? 1024 * 1024 : 2048;
        if (typeof event.data !== 'string' || event.data.length > limit) { socket.close(); return; }
        const message = JSON.parse(event.data);
        if (session) {
          if (listener) listener(message);
          else pending.push(message);
          return;
        }
        if (step === 'pair' && message.type === 'paired' && pairingIsValid(message) && message.port === port) {
          credential = {token:message.token, flavor:message.flavor, port};
          await hello();
          return;
        }
        if (step === 'hello' && message.type === 'proof' && typeof message.challenge === 'string' &&
            CHALLENGE.test(message.challenge) && typeof message.proof === 'string' && PROOF.test(message.proof)) {
          step = 'proof';
          if (!await crypto.subtle.verify('HMAC', key, proofBytes(message.proof),
            proofInput('server', clientChallenge, message.challenge, port))) { fail(); return; }
          const signed = await crypto.subtle.sign('HMAC', key, proofInput('client', clientChallenge, message.challenge, port));
          step = 'auth';
          send({type:'auth', proof:hex(signed)});
          return;
        }
        if (step === 'auth' && stateIsValid(message)) {
          pending.push(message);
          session = {socket, send, credential:{...credential, port}, listen(callback) {
            listener = callback;
            for (const entry of pending.splice(0)) callback(entry);
          }};
          clearDeadline();
          resolve(session);
          return;
        }
        fail();
      } catch { if (!session) fail(); }
    });
  });
}

async function discover(credential, profileId) {
  const ports = bridgePorts(credential.flavor).filter(port => port !== credential.port);
  for (let offset = 0; offset < ports.length; offset += 8) {
    const controller = new AbortController();
    let winner;
    try {
      return await Promise.any(ports.slice(offset, offset + 8).map(async port => {
        const connection = await connectBrowser(port, profileId, {credential, signal:controller.signal});
        if (winner) {
          connection.socket.close();
          throw new Error('Desktop Focus already connected');
        }
        winner = connection;
        controller.abort();
        return connection;
      }));
    } catch { /* Continue through this environment's remaining ports. */ }
  }
  return null;
}

export class BrowserFocus {
  constructor(api) {
    this.api = api;
    this.snapshot = null;
    this.permitted = false;
    this.accessRevision = 0;
    this.tail = Promise.resolve();
    this.partialTabs = new Set();
  }

  start() {
    const {api} = this;
    this.loaded = this.load();
    // A child guard can ask for the policy while the initial apply is confirming its frame.
    this.ready = this.loaded.then(() => this.applyProtection());
    api.runtime.onMessage.addListener((message, sender, respond) => {
      if (message?.event || sender.id !== api.runtime.id || !Number.isInteger(sender.tab?.id)) return false;
      const operation = this.handle(message, sender);
      if (!operation) return false;
      operation.then(value => respond({ok:true, value}), () => respond({ok:false}));
      return true;
    });

    api.runtime.onStartup.addListener(() => this.wake());
    api.runtime.onInstalled.addListener(() => { this.wake(); this.injectPairing(); });
    api.alarms.onAlarm.addListener(alarm => {
      if (alarm.name === WAKE || alarm.name === EXPIRY) this.wake();
    });
    api.permissions.onAdded.addListener(() => { this.accessRevision++; this.wake(true); this.injectPairing(); });
    api.permissions.onRemoved.addListener(() => {
      this.accessRevision++;
      this.permitted = false;
      this.ack(false);
      this.notifyBlockPages();
      this.wake(true);
    });
    api.tabs.onActivated.addListener(({tabId}) => { this.kickReconnect(); this.refreshTab(tabId); });
    api.tabs.onUpdated.addListener((tabId, change) => {
      if (change.status === 'loading') this.partialTabs.delete(tabId);
      if (change.url || change.audible === true || change.status === 'complete') this.kickReconnect();
      if (change.status === 'complete' || change.url) this.refreshTab(tabId);
    });
    api.tabs.onRemoved.addListener(tabId => this.partialTabs.delete(tabId));
    this.ready.then(() => { this.reconnect(); this.kickReconnect(); }).catch(() => {});
  }

  async load() {
    const {api} = this;
    await api.storage.local.setAccessLevel?.({accessLevel:'TRUSTED_CONTEXTS'});
    this.windows = (await api.runtime.getPlatformInfo?.().catch(() => null))?.os === 'win';
    const saved = await api.storage.local.get([PROFILE, PAIRING, LEASE]);
    this.profileId = saved[PROFILE] ?? crypto.randomUUID();
    if (!saved[PROFILE]) await api.storage.local.set({[PROFILE]:this.profileId});
    this.credential = pairingIsValid(saved[PAIRING]) ? saved[PAIRING] : null;
    if (this.credential && active(saved[LEASE]?.snapshot) && Number.isFinite(saved[LEASE].readAt)) {
      this.snapshot = saved[LEASE].snapshot;
      this.readAt = saved[LEASE].readAt;
    }
    await this.refreshAccess();
    await this.scheduleExpiry();
    await api.alarms.create(WAKE, {periodInMinutes:0.5});
  }

  enqueue(action) {
    const run = this.tail.then(async () => { await this.ready; return action(); });
    this.tail = run.catch(() => {});
    return run;
  }

  handle(message, sender) {
    const url = sender.url ?? '';
    const blockPage = this.api.runtime.getURL('blocked.html');
    const redirected = url === blockPage && !sender.frameId && sender.tab.url === blockPage;
    const embedded = url === `${blockPage}?guard=1` && sender.frameId !== 0;
    const isBlockPage = redirected || embedded;
    const webPage = /^https?:\/\//.test(url);
    const tabUrl = sender.frameId ? sender.tab.url : url;
    if (message?.type === 'browserPair' && sender.frameId === 0 && setupUrl(url) &&
        typeof message.secret === 'string' && CHALLENGE.test(message.secret)) {
      return this.pair(sender, message.secret);
    }
    if (message?.type === 'guard' && /^https?:\/\//.test(tabUrl ?? '')) {
      return this.loaded.then(async () => {
        this.kickReconnect();
        this.expire();
        await this.checkForAccessChange();
        const value = this.tabProtection(tabUrl);
        return {blocked:value.blocked, expiresAt:value.expiresAt};
      });
    }
    if (message?.type === 'blockState' && isBlockPage) {
      return this.ready.then(() => this.blockState(redirected || this.tabProtection(sender.tab.url).blocked));
    }
    if (message?.type === 'returnToTask' && (isBlockPage || webPage)) {
      return this.ready.then(() => {
        const protectedTab = this.tabProtection(embedded ? sender.tab.url : tabUrl).blocked;
        if (this.connection && (redirected || protectedTab)) this.connection.send({type:'return'});
      });
    }
    return null;
  }

  async injectPairing() {
    try {
      const tabs = await this.api.tabs.query({url:SETUP});
      await Promise.allSettled(tabs.filter(tab => Number.isInteger(tab.id) && setupUrl(tab.url)?.hash)
        .map(tab => this.inject(tab.id, 'src/browser-pair.js', false)));
    } catch { /* This browser has yet to grant access to the setup page. */ }
  }

  async pair(sender, secret) {
    await this.ready;
    const senderUrl = setupUrl(sender.url);
    const tabUrl = setupUrl((await this.api.tabs.get(sender.tab.id)).url);
    if (!senderUrl || !tabUrl || senderUrl.origin !== tabUrl.origin || tabUrl.hash !== `#${secret}` ||
        senderUrl.hash && senderUrl.hash !== tabUrl.hash) throw new Error('Invalid desktop Focus setup page');
    const port = Number(tabUrl.port);
    if (this.pairing?.port === port && this.pairing.secret === secret) return this.pairing.promise;
    if (this.pairing) throw new Error('Pairing is already in progress');

    const promise = (async () => {
      const connection = await connectBrowser(port, this.profileId, {secret});
      try {
        await this.api.storage.local.set({[PAIRING]:connection.credential});
      } catch (error) {
        connection.socket.close();
        throw error;
      }
      this.credential = connection.credential;
      this.useConnection(connection);
    })();
    this.pairing = {port, secret, promise};
    try { await promise; }
    finally { this.pairing = null; }
  }

  reconnect() {
    if (!this.credential || this.connection || this.connecting || this.pairing) return;
    clearTimeout(this.retryTimer);
    const credential = this.credential;
    this.connecting = this.probeSavedPort(credential)
      .then(connected => connected || this.credential !== credential ? null : discover(credential, this.profileId))
      .then(connection => { if (connection) this.acceptConnection(connection, credential); })
      .catch(() => {})
      .finally(() => {
        this.connecting = null;
        if (!this.connection && this.credential) {
          this.retryDelay = Math.min(30000, this.retryDelay ? this.retryDelay * 2 : 1500);
          this.retryTimer = setTimeout(() => this.reconnect(), this.retryDelay);
        }
      });
  }

  acceptConnection(connection, credential) {
    if (this.credential !== credential || this.connection || this.pairing) { connection.socket.close(); return false; }
    this.credential = connection.credential;
    if (this.credential.port !== credential.port) this.api.storage.local.set({[PAIRING]:this.credential}).catch(() => {});
    this.useConnection(connection);
    return !!this.connection;
  }

  probeSavedPort(credential) {
    if (!this.probing) {
      this.probing = connectBrowser(credential.port, this.profileId, {credential})
        .then(connection => this.acceptConnection(connection, credential), () => false)
        .finally(() => { this.probing = null; });
    }
    return this.probing;
  }

  kickReconnect() {
    if (!this.credential || this.connection || this.pairing || this.fastRetryTimer || this.fastPolling) return;
    this.fastRetryTimer = setTimeout(() => this.pollSavedPort(), 0);
  }

  async pollSavedPort() {
    this.fastRetryTimer = null;
    if (!this.credential || this.connection || this.pairing) return;
    this.fastPolling = true;
    try {
      if (await this.probeSavedPort(this.credential)) return;
      const tabs = await this.api.tabs.query({});
      if (!this.connection && tabs.some(tab => tab.audible || tab.active && /^https?:\/\//.test(tab.url ?? ''))) {
        this.fastRetryTimer = setTimeout(() => this.pollSavedPort(), 1000);
      }
    } catch { /* The slower discovery can still reconnect when browser tabs are unavailable. */ }
    finally { this.fastPolling = false; }
  }

  useConnection(connection) {
    const previous = this.connection;
    this.connection = this.latestConnection = connection;
    this.retryDelay = 0;
    clearTimeout(this.retryTimer);
    clearTimeout(this.fastRetryTimer);
    this.fastRetryTimer = null;
    previous?.socket.close();
    let lastPong = Date.now();
    const heartbeat = setInterval(() => {
      if (this.connection !== connection || Date.now() - lastPong > 35000) connection.socket.close();
      else {
        try { connection.send({type:'ping'}); }
        catch { connection.socket.close(); }
      }
    }, 15000);
    const closed = () => {
      clearInterval(heartbeat);
      if (this.connection === connection) {
        this.connection = null;
        this.notifyBlockPages();
        this.reconnect();
        this.kickReconnect();
      }
    };
    connection.socket.addEventListener('close', closed, {once:true});
    connection.listen(message => {
      if (message?.type === 'pong') lastPong = Date.now();
      if (message && stateIsValid(message)) {
        this.enqueue(() => this.receiveState(connection, message)).catch(() => {});
      }
    });
    if (connection.socket.readyState !== WebSocket.OPEN) closed();
  }

  async receiveState(connection, message) {
    // The last authenticated state can release protection as the desktop closes its socket.
    if (connection !== this.latestConnection || message.revision < connection.revision) return;
    connection.revision = message.revision;
    this.snapshot = active(message.protection) ? message.protection : null;
    this.readAt = Date.now();
    const save = this.snapshot ? this.api.storage.local.set({[LEASE]:{snapshot:this.snapshot, readAt:this.readAt}})
      : this.api.storage.local.remove(LEASE);
    const result = await Promise.allSettled([save, this.scheduleExpiry(), this.applyProtection()]);
    if (connection === this.connection) {
      this.ack(result.every(item => item.status === 'fulfilled') && result[2].value);
    }
  }

  ack(applied) {
    const connection = this.connection;
    if (!Number.isSafeInteger(connection?.revision)) return;
    connection.applied = applied;
    try { connection.send({type:'ack', revision:connection.revision, applied}); } catch {}
  }

  async scheduleExpiry() {
    clearTimeout(this.expiryTimer);
    if (this.snapshot) {
      const expires = Date.parse(this.snapshot.expiresAt);
      this.expiryTimer = setTimeout(() => this.expire(), Math.min(2147483647, Math.max(0, expires - Date.now())));
      await this.api.alarms.create(EXPIRY, {when:expires});
    } else {
      await this.api.alarms.clear(EXPIRY);
    }
  }

  expire() {
    if (this.snapshot && !active(this.snapshot)) this.wake();
  }

  wake(checkAccess = false) {
    this.enqueue(async () => {
      this.reconnect();
      if (this.snapshot && !active(this.snapshot)) {
        this.snapshot = null;
        await Promise.allSettled([this.api.storage.local.remove(LEASE), this.scheduleExpiry(), this.applyProtection()]);
        this.ack(false);
      } else if (checkAccess || this.connection?.applied === false) {
        this.ack(await this.applyProtection());
      } else {
        await this.checkForAccessChange();
      }
    }).catch(() => {});
  }

  tabProtection(url) {
    const snapshot = this.permitted && active(this.snapshot) ? this.snapshot : null;
    const topHostname = /^https?:\/\//.test(url ?? '') ? domain(url) : null;
    return {event:'protection', blocked:!setupUrl(url) && blocked(snapshot, topHostname),
      expiresAt:snapshot?.expiresAt ?? null, ...(snapshot && topHostname ? {topHostname} : {})};
  }

  blockState(show) {
    const snapshot = this.permitted && show && active(this.snapshot) ? this.snapshot : null;
    const elapsed = snapshot?.status === 'running' ? Math.floor((Date.now() - this.readAt) / 1000) : 0;
    const peer = this.connection;
    const returnUrl = this.windows && snapshot && Number.isSafeInteger(peer?.revision) && RETURN_URLS[peer.credential.flavor];
    return {expiresAt:snapshot?.expiresAt ?? null, status:snapshot?.status, taskTitle:snapshot?.taskTitle,
      remainingSeconds:Math.max(0, (snapshot?.remainingSeconds ?? 0) - elapsed), ...(returnUrl ? {returnUrl} : {})};
  }

  async applyRules() {
    const dnr = this.api.declarativeNetRequest;
    const existing = await dnr.getSessionRules();
    const snapshot = this.permitted ? this.snapshot : null;
    const rules = rulesFor(snapshot);
    // Keep the desktop pairing route reachable even when the profile blocks loopback.
    if (blocked(snapshot, '127.0.0.1')) rules.push({id:rules.length + 1, priority:10000,
      action:{type:'allow'}, condition:{regexFilter:'^http://127\\.0\\.0\\.1:[0-9]+/browser/setup$', resourceTypes:['main_frame']}});
    const removeRuleIds = existing.map(rule => rule.id);
    const supported = rules.length <= 1000;
    try {
      if (rules.length || existing.length) {
        await dnr.updateSessionRules({removeRuleIds, addRules:supported ? rules : []});
      }
    } catch {
      if (removeRuleIds.length) await dnr.updateSessionRules({removeRuleIds});
      return false;
    }
    return supported;
  }

  async applyProtection() {
    await this.refreshAccess();
    const [rules, guards] = await Promise.allSettled([this.applyRules(), this.applyTabs()]);
    this.notifyBlockPages();
    return (!this.snapshot || this.permitted) && rules.status === 'fulfilled' && rules.value &&
      guards.status === 'fulfilled' && guards.value;
  }

  async refreshAccess() {
    const accessRevision = this.accessRevision;
    const permitted = await this.api.permissions.contains({origins:ORIGINS}).catch(() => false);
    if (accessRevision !== this.accessRevision || permitted === this.permitted) return false;
    this.permitted = permitted;
    return true;
  }

  async checkForAccessChange() {
    // Chromium can change site access in its settings without a permissions event.
    if (this.snapshot && await this.refreshAccess()) this.wake(true);
  }

  notifyBlockPages() {
    this.api.runtime.sendMessage({event:'focus-block-state'}).catch(() => {});
  }

  async applyTabs() {
    const tabs = await this.api.tabs.query({});
    const results = await Promise.all(tabs.map(tab => this.applyTab(tab.id)));
    return results.every(Boolean);
  }

  inject(tabId, script, allFrames) {
    return this.api.scripting.executeScript({target:{tabId, allFrames}, files:[script],
      ...(browserName === 'Safari' ? {} : {injectImmediately:true})});
  }

  async applyTab(tabId) {
    if (!Number.isInteger(tabId)) return true;
    const current = await this.api.tabs.get(tabId).catch(() => null);
    if (!current || current.discarded) return true;
    const value = this.tabProtection(current.url);
    const broadcast = this.api.tabs.sendMessage(tabId, value).catch(() => {});
    if (!value.blocked) {
      await broadcast;
      return true;
    }
    const send = ({frameId, documentId}) => this.api.tabs.sendMessage(tabId, this.tabProtection(current.url),
      documentId ? {documentId} : {frameId});
    const top = await send({frameId:0}).catch(() => null);
    if (top?.blocked && !this.partialTabs.has(tabId)) {
      await broadcast;
      return true;
    }
    try {
      const frames = await this.inject(tabId, GUARD, true);
      const confirmations = await Promise.allSettled(frames.map(send));
      if (frames.some(frame => frame.frameId === 0) &&
          confirmations.every(result => result.status === 'fulfilled' && result.value?.blocked === true)) {
        this.partialTabs.delete(tabId);
        return true;
      }
    } catch {
      if (!top?.blocked) await this.inject(tabId, GUARD, false).then(() => send({frameId:0})).catch(() => {});
    }
    const latest = await this.api.tabs.get(tabId).catch(() => null);
    if (!this.tabProtection(latest?.url).blocked) {
      this.partialTabs.delete(tabId);
      return true;
    }
    this.partialTabs.add(tabId);
    return false;
  }

  refreshTab(tabId) {
    this.enqueue(async () => {
      await this.checkForAccessChange();
      const applied = await this.applyTab(tabId);
      if (!applied) this.ack(false);
      else if (this.permitted && this.connection?.applied === false) this.ack(await this.applyProtection());
    }).catch(() => {});
  }
}

const api = globalThis.browser ?? globalThis.chrome;
if (api?.runtime?.id) new BrowserFocus(api).start();

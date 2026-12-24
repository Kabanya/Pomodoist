// Isolated world: task and account data stay out of the site's DOM.
(() => {
  if (globalThis.__pomodoistGuard) { globalThis.__pomodoistGuard.check(); return; }
  const api = globalThis.browser ?? globalThis.chrome;
  const topFrame = window.top === window;
  let lease = 0;
  let shield;
  let frame;
  let fallback;
  let enforceTimer;
  let checkTimer;
  let version = 0;

  function exitFullscreen() {
    try {
      if (document.fullscreenElement) document.exitFullscreen().catch(() => {});
      else if (document.webkitFullscreenElement) document.webkitExitFullscreen();
    } catch {}
  }

  function enforce() {
    if (lease <= Date.now()) { release(); return; }
    if (topFrame) {
      if (!shield) showShield();
      else if (!shield.isConnected) document.documentElement?.append(shield);
    }
    exitFullscreen();
    for (const media of document.querySelectorAll('audio,video')) {
      try {
        if (!media.paused) media.pause();
        if (media.webkitDisplayingFullscreen) media.webkitExitFullscreen();
      } catch {}
    }
  }

  function release() {
    shield?.remove();
    shield = frame = fallback = undefined;
    lease = 0;
    clearInterval(enforceTimer);
    clearInterval(checkTimer);
    enforceTimer = checkTimer = undefined;
  }

  function showShield() {
    if (!document.documentElement) return;
    shield = document.createElement('div');
    shield.setAttribute('data-testid', 'blocking-overlay');
    shield.style.cssText = 'position:fixed!important;inset:0!important;width:100vw!important;height:100vh!important;z-index:2147483647!important;display:block!important;';
    const shadow = shield.attachShadow({mode:'closed'});
    fallback = document.createElement('div');
    fallback.style.cssText = 'position:absolute;inset:0;display:grid;place-content:center;text-align:center;background:#211d1c;color:#f3edeb;font:20px system-ui;';
    const label = document.createElement('p');
    label.textContent = api.i18n.getMessage('protection_194') || 'Time to focus';
    const back = document.createElement('button');
    back.textContent = api.i18n.getMessage('protection_184') || 'Return to task';
    back.style.cssText = 'font:16px system-ui;padding:12px;cursor:pointer;';
    back.addEventListener('click', () => api.runtime.sendMessage({type:'returnToTask'}).catch(() => {}));
    fallback.append(label, back);
    frame = document.createElement('iframe');
    frame.src = api.runtime.getURL('blocked.html?guard=1');
    frame.title = 'Pomodoist Focus';
    frame.style.cssText = 'position:absolute;inset:0;width:100%;height:100%;border:0;background:#111;display:none;';
    shadow.append(fallback, frame);
    document.documentElement.append(shield);
  }

  function apply(value) {
    const expires = Date.parse(value?.expiresAt);
    if (!value?.blocked || !Number.isFinite(expires) || expires <= Date.now()) {
      release();
      return {blocked:false};
    }
    lease = expires;
    enforce();
    enforceTimer ??= setInterval(enforce, 250);
    checkTimer ??= setInterval(check, 15000);
    return confirmation();
  }

  function confirmation() {
    return {blocked:lease > Date.now() && (!topFrame || shield?.isConnected === true)};
  }

  async function check() {
    const request = ++version;
    try {
      const response = await api.runtime.sendMessage({type:'guard'});
      if (request === version && response?.ok) return apply(response.value);
    } catch {
      if (lease && lease <= Date.now()) release();
    }
    return confirmation();
  }

  globalThis.__pomodoistGuard = {check};
  window.addEventListener('message', event => {
    if (frame && event.source === frame.contentWindow && event.data?.event === 'pomodoist-block-ready') {
      frame.style.display = 'block';
      fallback?.remove();
      fallback = undefined;
    }
  });
  api.runtime.onMessage.addListener((message, sender, respond) => {
    if (sender.id !== api.runtime.id || message?.event !== 'protection') return false;
    if (message.topHostname) {
      if (!topFrame) { check().then(respond); return true; }
      if (location.hostname.toLowerCase().replace(/\.$/, '') !== message.topHostname) {
        check().then(respond);
        return true;
      }
    }
    version++;
    respond(apply(message));
    return false;
  });
  for (const event of ['keydown', 'keyup', 'keypress']) {
    window.addEventListener(event, key => {
      if (lease > Date.now() && key.target !== shield) {
        key.preventDefault();
        key.stopImmediatePropagation();
      }
    }, true);
  }
  for (const event of ['play', 'fullscreenchange', 'webkitfullscreenchange', 'webkitbeginfullscreen']) {
    document.addEventListener(event, () => {
      if (lease) enforce();
      else if (event === 'play') check();
    }, true);
  }
  document.addEventListener('visibilitychange', check);
  document.addEventListener('DOMContentLoaded', () => { if (lease) enforce(); }, {once:true});
  window.addEventListener('pageshow', check);
  window.addEventListener('popstate', check);
  check();
})();

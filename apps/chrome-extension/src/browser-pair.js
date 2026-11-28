// The pairing fragment stays in the isolated extension context.
(() => {
  if (globalThis.__pomodoistPairing) return;
  globalThis.__pomodoistPairing = true;
  const api = globalThis.browser ?? globalThis.chrome;
  let pendingUrl;

  function start() {
    const setup = new URL(location.href);
    if (setup.protocol !== 'http:' || setup.hostname !== '127.0.0.1' || !setup.port ||
        setup.pathname !== '/browser/setup' || setup.search || window.top !== window ||
        !/^#[A-Za-z0-9_-]{43}$/.test(setup.hash) || pendingUrl === setup.href) return;
    pendingUrl = setup.href;
    const deadline = Date.now() + 600000;

    async function pair() {
      if (location.href !== setup.href || Date.now() >= deadline) {
        if (pendingUrl === setup.href) pendingUrl = undefined;
        return;
      }
      try {
        const response = await api.runtime.sendMessage({type:'browserPair', secret:setup.hash.slice(1)});
        if (response?.ok && location.href === setup.href) {
          history.replaceState(null, '', setup.pathname);
          pendingUrl = undefined;
          const announce = () => window.postMessage({type:'pomodoist-browser-paired'}, setup.origin);
          if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', announce, {once:true});
          else announce();
          return;
        }
      } catch { /* The extension may still be starting. */ }
      setTimeout(pair, 1000);
    }

    pair();
  }

  window.addEventListener('hashchange', start);
  start();
})();

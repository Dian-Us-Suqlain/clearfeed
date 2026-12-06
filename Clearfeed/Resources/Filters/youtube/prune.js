// Clearfeed: strip ad fields from YouTube player responses before the player
// schedules ad breaks. Runs at document start in the page world.
// Same idea as uBlock Origin's json-prune scriptlets.
(() => {
  'use strict';
  if (window.__cfPrune) return;
  window.__cfPrune = true;

  const AD_KEYS = ['adPlacements', 'playerAds', 'adSlots', 'adBreakHeartbeatParams'];
  const enabled = () => !(window.__cfSettings && window.__cfSettings['yt.videoAds'] === false);

  const post = (msg) => {
    try { window.webkit.messageHandlers.cf.postMessage(Object.assign({ site: 'youtube' }, msg)); }
    catch (_) { /* not in the app (tests) */ }
  };

  // Returns the list of removed keys; mutates obj in place.
  function prune(obj) {
    if (!obj || typeof obj !== 'object' || !enabled()) return [];
    const removed = [];
    for (const target of [obj, obj.playerResponse]) {
      if (!target || typeof target !== 'object') continue;
      for (const key of AD_KEYS) {
        if (Object.prototype.hasOwnProperty.call(target, key)) {
          delete target[key];
          removed.push(key);
        }
      }
    }
    return removed;
  }

  function report(source, removed) {
    if (removed.length) post({ type: 'hit', filter: 'yt.videoAds', sample: source + ':' + removed.join(',') });
  }

  // 1) Responses parsed from text (XHR, fetch().text(), inline data).
  const origParse = JSON.parse;
  JSON.parse = function (...args) {
    const result = origParse.apply(this, args);
    report('json', prune(result));
    return result;
  };

  // 2) fetch().json() on the player endpoints.
  const origJson = Response.prototype.json;
  Response.prototype.json = async function () {
    const result = await origJson.call(this);
    if (/\/youtubei\/v1\/(player|next|reel)/.test(this.url || '')) report('fetch', prune(result));
    return result;
  };

  // 3) The initial player response embedded in the page.
  for (const name of ['ytInitialPlayerResponse']) {
    let value;
    try {
      Object.defineProperty(window, name, {
        configurable: true,
        get() { return value; },
        set(v) { report('initial', prune(v)); value = v; },
      });
    } catch (_) { /* already defined */ }
  }

  post({ type: 'debug', sample: 'prune.js loaded on ' + location.host });

  // Exposed for tests.
  window.__cfPruneForTest = prune;
})();

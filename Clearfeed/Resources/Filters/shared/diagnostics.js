// Clearfeed DEBUG-only diagnostics: logs API request paths + status codes and
// JS errors. Never logs query strings, request bodies or responses, so no
// credentials or personal content are recorded.
(() => {
  'use strict';
  if (window.__cfDiag) return;
  window.__cfDiag = true;
  const site = location.host.replace(/^www\.|^m\./, '').split('.')[0];
  const post = (s) => {
    try { window.webkit.messageHandlers.cf.postMessage({ type: 'debug', site, sample: s }); } catch (_) {}
  };
  const path = (u) => {
    try { const x = new URL(u, location.href); return x.host + x.pathname; }
    catch (_) { return String(u).split('?')[0]; }
  };
  const interesting = (p) => /\/(api|accounts|ajax|graphql|login|challenge|checkpoint)/i.test(p);

  const origFetch = window.fetch;
  window.fetch = async function (input, init) {
    const url = typeof input === 'string' ? input : (input && input.url) || '';
    const method = (init && init.method) || (input && input.method) || 'GET';
    const p = path(url);
    try {
      const r = await origFetch.apply(this, arguments);
      if (interesting(p)) post('fetch ' + method + ' ' + p + ' -> ' + r.status);
      return r;
    } catch (e) {
      post('fetch ' + method + ' ' + p + ' threw ' + (e && e.name) + ': ' + String(e && e.message).slice(0, 80));
      throw e;
    }
  };

  const origOpen = XMLHttpRequest.prototype.open;
  const origSend = XMLHttpRequest.prototype.send;
  XMLHttpRequest.prototype.open = function (method, url) {
    this.__cf = method + ' ' + path(url);
    return origOpen.apply(this, arguments);
  };
  XMLHttpRequest.prototype.send = function () {
    this.addEventListener('loadend', () => {
      if (this.__cf && interesting(this.__cf)) post('xhr ' + this.__cf + ' -> ' + this.status);
    });
    return origSend.apply(this, arguments);
  };

  window.addEventListener('error', (e) => post('js error: ' + String(e.message || '').slice(0, 120)));
  window.addEventListener('unhandledrejection', (e) =>
    post('rejection: ' + String((e.reason && (e.reason.message || e.reason)) || '').slice(0, 120)));

  post('diagnostics on ' + location.host + ' cookieEnabled=' + navigator.cookieEnabled +
       ' ua=' + navigator.userAgent);
})();

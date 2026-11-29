/*
 * Coople mock-up runtime (standalone).
 * Makes each *.dc.html screen open directly in a browser: fills {{holes}},
 * repeats <sc-for>, shows <sc-if>, wires onClick-style handlers and setState.
 * Mock-ups only. The real app is Flutter.
 */
(function () {
  const HOLE = /\{\{\s*([^}]+?)\s*\}\}/g;

  class DCLogic {
    constructor(props) { this.props = props || {}; this.state = {}; }
    setState(patch) {
      Object.assign(this.state, typeof patch === 'function' ? patch(this.state) : patch);
      render();
    }
    forceUpdate() { render(); }
  }
  window.DCLogic = DCLogic;

  function lookup(scope, path) {
    path = path.trim();
    if (path === 'true') return true;
    if (path === 'false') return false;
    if (path === 'null') return null;
    if (/^-?\d+(\.\d+)?$/.test(path)) return Number(path);
    if (/^'.*'$/.test(path)) return path.slice(1, -1);
    return path.split('.').reduce((o, k) => (o == null ? undefined : o[k]), scope);
  }
  const whole = (s) => { const m = s && s.match(/^\s*\{\{\s*([^}]+?)\s*\}\}\s*$/); return m ? m[1] : null; };
  const interp = (s, scope) => s.replace(HOLE, (_, p) => { const v = lookup(scope, p); return v == null ? '' : String(v); });

  function renderNode(node, scope, out) {
    if (node.nodeType === 3) { out.appendChild(document.createTextNode(interp(node.nodeValue, scope))); return; }
    if (node.nodeType !== 1) return;
    const tag = node.tagName.toLowerCase();
    if (tag === 'helmet') return;
    if (tag === 'sc-for') {
      const list = lookup(scope, whole(node.getAttribute('list')) || '') || [];
      const as = node.getAttribute('as') || 'item';
      list.forEach((item, i) => {
        const s = Object.create(scope); s[as] = item; s.$index = i;
        node.childNodes.forEach((c) => renderNode(c, s, out));
      });
      return;
    }
    if (tag === 'sc-if') {
      if (lookup(scope, whole(node.getAttribute('value')) || '')) node.childNodes.forEach((c) => renderNode(c, scope, out));
      return;
    }
    const el = node.namespaceURI === 'http://www.w3.org/2000/svg'
      ? document.createElementNS(node.namespaceURI, node.tagName)
      : document.createElement(node.tagName);
    for (const a of Array.from(node.attributes)) {
      if (a.name.startsWith('hint-')) continue;
      const w = whole(a.value);
      if (/^on[a-z]+$/.test(a.name)) {
        const fn = w ? lookup(scope, w) : null;
        if (typeof fn === 'function') el.addEventListener(a.name.slice(2), (e) => fn(e));
        continue;
      }
      const v = w ? lookup(scope, w) : interp(a.value, scope);
      if (v === false || v == null) continue;
      el.setAttribute(a.name, v === true ? '' : String(v));
    }
    const kids = tag === 'template' ? node.content.childNodes : node.childNodes;
    kids.forEach((c) => renderNode(c, scope, el));
    out.appendChild(el);
  }

  let tpl, comp, host;
  function render() {
    // keep scroll positions of scrolling boxes across re-renders
    const before = host ? Array.from(host.querySelectorAll('*')).map((e) => [e.scrollTop, e.scrollLeft]) : [];
    const frag = document.createDocumentFragment();
    const vals = comp.renderVals();
    tpl.content.childNodes.forEach((c) => renderNode(c, vals, frag));
    host.replaceChildren(frag);
    Array.from(host.querySelectorAll('*')).forEach((e, i) => {
      if (before[i]) { e.scrollTop = before[i][0]; e.scrollLeft = before[i][1]; }
    });
  }

  document.addEventListener('DOMContentLoaded', () => {
    const xdc = document.querySelector('x-dc');
    const script = document.querySelector('script[type="text/x-dc"]');
    if (!xdc || !script) return;

    // inert copy of the markup, so {{handlers}} never run as inline JS
    tpl = document.createElement('template');
    tpl.innerHTML = xdc.innerHTML;
    const helmet = tpl.content.querySelector('helmet');
    if (helmet) Array.from(helmet.children).forEach((c) => {
      const n = document.createElement(c.tagName);
      for (const a of Array.from(c.attributes)) n.setAttribute(a.name, a.value);
      n.textContent = c.textContent;
      document.head.appendChild(n);
    });
    xdc.remove();

    let props = {};
    try {
      const decl = JSON.parse(script.getAttribute('data-props') || '{}');
      for (const k of Object.keys(decl)) if (!k.startsWith('$') && decl[k] && 'default' in decl[k]) props[k] = decl[k].default;
    } catch (e) { /* ignore */ }

    const Component = new Function('DCLogic', script.textContent + '\nreturn Component;')(DCLogic);
    comp = new Component(props);
    host = document.createElement('div');
    host.id = 'dc-root';
    host.style.cssText = 'display:flex;justify-content:center';
    document.body.appendChild(host);
    render();
    if (comp.componentDidMount) comp.componentDidMount();
  });
})();

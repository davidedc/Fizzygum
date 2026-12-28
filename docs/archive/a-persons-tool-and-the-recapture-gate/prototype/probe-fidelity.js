'use strict';
// IS WHAT COMES OUT OF A TOOLBAR WHAT WENT IN?  For each kind of widget: it stands on the desktop and is photographed; a plain
// copy of it stands there and is photographed (the control: a copy alone changes nothing); it goes into a toolbar of a
// person's own; a click on its cell makes one, which stands at the same place and is photographed.  Differing pixels are counted.
// A measurement: exit 0.   node probe-fidelity.js [--build=…] [--only=a,b] [--shots=1]
const L = require('./lib.js');
const KINDS = {
  'rectangle': () => new RectangleWdgt(new Point(200, 130)),
  'text box, two lines': () => { const t = TextWdgt.textBox('my own words, long enough to wrap over a line or two of this box'); t._applyExtent(new Point(150, 75)); return t; },
  'plain text': () => { const t = new SimpleTextWdgt('A plain text of my own\nof two lines'); return t; },
  'speech bubble': () => { const w = new SpeechBubbleWdgt(); w._applyExtent(new Point(300, 200)); return w; },
  'external link': () => ProductCatalog.make(AuthoringProducts, 'external link'),
  'slider node': () => ProductCatalog.make(AuthoringProducts, 'slider node'),
  'color palette': () => ProductCatalog.make(AuthoringProducts, 'color palette'),
  'calculating node': () => ProductCatalog.make(AuthoringProducts, 'calculating node'),
  'empty window': () => ProductCatalog.make(AuthoringProducts, 'empty window'),
  'panel window': () => ProductCatalog.make(AuthoringProducts, 'panel'),
  'panel window holding two things': () => { const f = new FrameWdgt(new ViewportWdgt()); f._applyExtent(new Point(260, 220)); const r = new RectangleWdgt(new Point(60, 40)); f.contents.add(r); r._applyMoveTo(f.contents.position().add(new Point(20, 20))); const h = new HeartIconWdgt(); h._applyExtent(new Point(50, 50)); f.contents.add(h); h._applyMoveTo(f.contents.position().add(new Point(120, 90))); return f; },
  'elastic panel holding two things': () => { const f = ProductCatalog.make(AuthoringProducts, 'elastic panel'); window.lateFill = (w) => { const pane = find(w, (x) => x instanceof StretchablePanelWdgt) || w.contents; const r = new RectangleWdgt(new Point(60, 40)); pane.add(r); r._applyMoveTo(pane.position().add(new Point(20, 20))); const h = new HeartIconWdgt(); h._applyExtent(new Point(50, 50)); pane.add(h); h._applyMoveTo(pane.position().add(new Point(100, 80))); }; return f; },
  'text in a window': () => { const t = new SimpleTextWdgt('Some words in a window of my own, long enough to need several lines there, and then a few more.'); const f = new FrameWdgt(t); f._applyExtent(new Point(260, 180)); return f; },
  'plot': () => ProductCatalog.make(PlotProducts, Object.keys(PlotProducts.rows())[0]),
  'map': () => ProductCatalog.make(MapProducts, Object.keys(MapProducts.rows())[0]),
  'sheet': () => { const f = new FrameWdgt(new SimpleSpreadsheetWdgt()); f._applyExtent(new Point(420, 260)); return f; },
  'document': () => { const f = new FrameWdgt(new DocumentWdgt()); f._applyExtent(new Point(420, 300)); return f; },
  'slide': () => { const f = new FrameWdgt(new SlideWdgt()); f._applyExtent(new Point(460, 400)); return f; },
  'slide holding two things': () => { const f = new FrameWdgt(new SlideWdgt()); f._applyExtent(new Point(460, 400)); window.lateFill = (w) => { const pane = find(w, (x) => x instanceof StretchablePanelWdgt); [[new RectangleWdgt(new Point(90, 60)), 30, 30], [new HeartIconWdgt(), 200, 120], [TextWdgt.textBox('words on a slide of mine'), 40, 160]].forEach(([c, x, y]) => { pane.add(c); if (c.constructor.name !== 'RectangleWdgt') c._applyExtent(new Point(110, 70)); c._applyMoveTo(pane.position().add(new Point(x, y))); }); }; return f; },
  'dashboard': () => { const f = new FrameWdgt(new DashboardWdgt()); f._applyExtent(new Point(460, 400)); return f; },
  'scrolled text window': () => { const t = new SimpleTextWdgt(Array.from({ length: 40 }, (_, i) => 'line ' + (i + 1) + ' of a long text').join('\n')); const v = new ViewportWdgt(); const f = new FrameWdgt(v); f._applyExtent(new Point(260, 200)); v.add(t); window.lateFill = () => { v.contents._applyMoveTo(v.contents.position().subtract(new Point(0, 160))); v._positionAndResizeChildren && 0; }; return f; },
  'turned rectangle': () => { const r = new RectangleWdgt(new Point(120, 70)); window.lateFill = () => { if (r.setRotationDegrees) r.setRotationDegrees(30); else if (r.rotateBy) r.rotateBy(30); }; return r; },
  'console': () => { const of = new RectangleWdgt(new Point(40, 30)); const f = new FrameWdgt(new ConsoleWdgt(of)); f._applyExtent(new Point(360, 240)); return f; },
  'paragraph window with its bar': () => { const f = world.openFrameWith(new DocumentWdgt(), new Point(420, 300), new Point(520, 200)); return f; },
  'list': () => { const l = new ListWdgt(['one', 'two', 'three', 'four']); l._applyExtent(new Point(140, 90)); return l; },
};
(async () => {
  const b = await L.launch(); const only = L.arg('only', '') ? L.arg('only').split(',') : Object.keys(KINDS);
  const lanes = [...only]; const rows = [];
  const lane = async () => { while (lanes.length) { const kind = lanes.shift(); const page = await L.openPage(b); let r;
    try { r = await page.evaluate(async (src, kind) => {
      if (world.isDevMode) world.toggleDevMode(); window.lateFill = undefined;
      const AT = new Point(520, 200), MARGIN = 30;
      // everything standing goes, so nothing but the subject is in the photograph
      world.children.slice().forEach((c) => c.fullDestroy()); await frames(6);
      const w = eval('(' + src + ')')(); world.add(w); w._applyMoveTo(AT); await frames(6); if (window.lateFill) { lateFill(w); await frames(6); }
      w.setExtent(w.extent()); await frames(30);
      const E = w.fullBounds().extent(); const box = [AT.x - MARGIN, AT.y - MARGIN, E.x + 2 * MARGIN, E.y + 2 * MARGIN];
      const shoot = () => { const c = world.worldCanvas; const d = c.getContext('2d').getImageData(...box); return { d: d.data.slice ? d.data.slice() : Uint8ClampedArray.from(d.data), w: box[2], h: box[3] }; };
      const differ = (a, z) => { let n = 0; for (let i = 0; i < a.d.length; i += 4) if (a.d[i] !== z.d[i] || a.d[i + 1] !== z.d[i + 1] || a.d[i + 2] !== z.d[i + 2]) n++; return n; };
      const describe = (x) => all(x, () => true).map((c) => c.constructor.name + ' ' + (c.left() - x.left()) + ',' + (c.top() - x.top()) + ' ' + c.width() + 'x' + c.height());
      world.hand._applyMoveTo && 0;
      const went = shoot(), wentTree = describe(w), size = w.width() + 'x' + w.height();
      const plain = w.fullCopy(); w._applyMoveTo(new Point(520, 5000)); world.add(plain); plain._applyMoveTo(AT); await frames(30);
      const control = differ(went, shoot()), controlTree = describe(plain); plain.fullDestroy(); await frames(6);
      const tb = new ToolbarWdgt(); tb.contents.add(w); const win = world.openFrameHuggingPayload(tb, new Point(1200, 60)); await frames(30);
      let cell = w.parent; while (cell && !(cell instanceof GlassBoxBottomWdgt) && cell !== world) cell = cell.parent; const lid = cell.lid; window.__went = went; const pic = (x) => { const c = document.createElement('canvas'); c.width = x.w; c.height = x.h; c.getContext('2d').putImageData(new ImageData(x.d, x.w, x.h), 0, 0); return c.toDataURL(); }; const res = { kind, size, control, hover: lid ? (lid.toolTipMessage === undefined ? 'none' : JSON.stringify(lid.toolTipMessage)) : '(no lid)', colloquial: w.colloquialName() };
      if (!(cell instanceof GlassBoxBottomWdgt)) return Object.assign(res, { note: 'in ' + name1(cell) });
      const before = new Set(world.children); cell.thumbnailClickReceiver().activated(); await frames(30);
      const made = world.children.filter((c) => !before.has(c)); res.made = made.map((m) => m.constructor.name + ' ' + m.width() + 'x' + m.height()).join(', ') || 'nothing';
      if (made.length !== 1) return res;
      win._applyMoveTo(new Point(1200, 3000)); world.hand.setPosition && 0; made[0]._applyMoveTo(AT); world.stopEditing && world.stopEditing(); if (world._setEditorFocusNoSettle) try { world._setEditorFocusNoSettle(undefined); } catch (e) {}
      await frames(30); const came = shoot(); res.out = differ(went, came); if (res.out) res.pics = [pic(went), pic(came)]; res.outTree = 0; const t = describe(made[0]);
      const moved = []; for (let i = 0; i < Math.max(t.length, wentTree.length); i++) if (t[i] !== wentTree[i]) moved.push((wentTree[i] || '—') + '  →  ' + (t[i] || '—')); res.moved = moved.slice(0, 4); res.movedN = moved.length; res.nodes = wentTree.length;
      return res;
    }, KINDS[kind].toString(), kind); } catch (e) { r = { kind, failed: e.message.split('\n')[0] }; }
    r.errors = page.errors.slice(0, 2);
    if (L.arg('shots')) await page.screenshot({ path: L.OUT + '/fid-' + kind.replace(/\W+/g, '-') + '.png' });
    if (r.pics) { r.pics.forEach((d, i) => L.fs.writeFileSync(L.OUT + '/fid-' + kind.replace(/\W+/g, '-') + '-' + ['in', 'out'][i] + '.png', Buffer.from(d.split(',')[1], 'base64'))); delete r.pics; }
    rows.push(r); await page.close(); } };
  await Promise.all([1, 2, 3, 4, 5].map(lane));
  rows.sort((a, z) => Object.keys(KINDS).indexOf(a.kind) - Object.keys(KINDS).indexOf(z.kind));
  for (const r of rows) {
    console.log((r.kind + ':').padEnd(36) + (r.failed ? 'FAILED ' + r.failed : `${r.size}  plain copy differs by ${r.control}  out of the toolbar differs by ${r.out}  boxes moved ${r.movedN}/${r.nodes}  hover ${r.hover}  colloquial "${r.colloquial}"  made ${r.made || ''} ${r.note || ''}`));
    (r.moved || []).forEach((m) => console.log('        ' + m)); if (r.errors.length) console.log('        ERRORS ' + r.errors.join(' | '));
  }
  await b.close();
})().catch((e) => { console.log('PROBE FAILED', e.stack); process.exit(0); });

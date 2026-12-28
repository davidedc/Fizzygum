'use strict';
// WINDOWS AS A PERSON GETS THEM (a Maker opened from its icon's app; a product taken from a toolbar), each dropped into a toolbar of a
// person's own: what the cell says, what the overflow row says, and which cells show one same picture.   node probe-names.js [--build=…]   exit 0
const L = require('./lib.js');
(async () => { const b = await L.launch(); const p = await L.openPage(b);
  const r = await p.evaluate(async () => { if (world.isDevMode) world.toggleDevMode(); world.children.slice().forEach((c) => c.fullDestroy()); await frames(5);
    const open = (C, w, h) => world.openFrameWith(new C(), new Point(w, h), new Point(600, 200)); const prod = (k) => ProductCatalog.make(AuthoringProducts, k);
    const kinds = { 'a slide, opened': () => open(SlideWdgt, 460, 400), 'a document, opened': () => open(DocumentWdgt, 420, 300), 'a dashboard, opened': () => open(DashboardWdgt, 460, 400), 'a sheet, opened': () => open(SimpleSpreadsheetWdgt, 420, 260), 'a colour palette': () => prod('color palette'), 'a calculating node': () => prod('calculating node'), 'a panel': () => prod('panel'), 'an empty window': () => prod('empty window'), 'a plain text': () => new SimpleTextWdgt('A long line of a person\'s own'), 'another text': () => new SimpleTextWdgt('Something else') };
    const tb = new ToolbarWdgt(); const ws = []; for (const k of Object.keys(kinds)) { const w = kinds[k](); if (!w.parent) { world.add(w); w._applyMoveTo(new Point(600, 200)); } await frames(6); tb.contents.add(w); ws.push([k, w]); }
    const win = world.openFrameHuggingPayload(tb, new Point(100, 60)); await frames(20); win.setExtent(new Point(260, 420)); await frames(30);
    const cellOf = (w) => { while (!(w instanceof GlassBoxBottomWdgt)) w = w.parent; return w; }; const pic = (c) => Array.from(world.worldCanvas.getContext('2d').getImageData(c.left() + 6, c.top() + 6, 32, 32).data).join(); const pics = ws.map(([k, w]) => pic(cellOf(w)));
    win.setExtent(new Point(60, 150)); await frames(20); win.contents.contents.overflowChevron.actOnClick(); await frames(20); const menu = world.children.filter((x) => x instanceof MenuWdgt)[0];
    const rows = menu ? all(menu, (x) => x instanceof MenuItemWdgt).map((m) => m.label ? (m.label.text || m.labelString || '?') : (m.labelString || '?')) : [];
    return ws.map(([k, w], i) => k.padEnd(20) + ' cell says ' + String(JSON.stringify(cellOf(w).lid && cellOf(w).lid.toolTipMessage)).padEnd(38) + ' shows the picture of cell ' + (pics.indexOf(pics[i]) + 1)).concat('overflow rows: ' + rows.join(' / ')); });
  console.log(r.join('\n')); console.log('errors:', p.errors.join(' | ') || 'none'); await b.close(); })().catch((e) => { console.log('PROBE FAILED', e.stack); process.exit(0); });

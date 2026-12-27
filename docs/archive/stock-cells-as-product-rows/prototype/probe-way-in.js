'use strict';
// THE CLICK'S WAY IN, measured on TODAY's build (no source change): where today's route (a content's
// acceptsSmartPlacedWidgets + smartPlace, a plain add) and the drop's own (the window's receiver of drops on its body,
// wantsDropOfChild, Widget.embed) agree and where they differ.
//   node probe-way-in.js <abs dir of a copied dev build>
const path = require('path'), fs = require('fs');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no tests repo'); })();
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  const page = await browser.newPage(); await page.setViewport({ width: 1440, height: 900 });
  const errors = []; page.on('pageerror', (e) => errors.push('pageerror: ' + e.message)); page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
  await page.goto('file://' + path.join(process.argv[2], 'index.html'));
  for (let i = 0; i < 200 && !(await page.evaluate(() => !!(window.world && world.parts && world.children && world.children.length > 3))); i++) await sleep(250);
  await page.evaluate(() => new Promise((done) => world.parts.whenAllLoaded(['authoring', 'plots', 'maps', 'spreadsheet'], done)));
  await sleep(500);
  await page.evaluate(() => {
    window.__plain = (v) => v === undefined || v === null || ['number', 'string', 'boolean'].includes(typeof v) ? String(v) : (v && v.constructor ? '<' + v.constructor.name + (typeof v.toString === 'function' && v.toString !== Object.prototype.toString ? ' ' + String(v).slice(0, 50) : '') + '>' : '?');
    window.__differ = (A, B) => { const out = []; for (const k of new Set([...Object.keys(A), ...Object.keys(B)])) { if (/^(uniqueIDString|instanceNumericID|children|parent|lastTime)$/.test(k) || /ache|WhenLastPainted/.test(k)) continue; const a = window.__plain(A[k]), b = window.__plain(B[k]); if (a !== b) out.push(k + ': ' + a + ' | ' + b); } return out.length ? out.join('; ') : 'none'; };
    window.__box = (w) => w.left() + ',' + w.top() + ' ' + w.width() + 'x' + w.height() + ' in ' + (w.parent ? w.parent.constructor.name : 'NOTHING');
    window.__tb = () => ProductCatalog.make(AuthoringProducts, 'text box');
    window.__todayTakes = (f) => !!(f.contents && f.contents.acceptsSmartPlacedWidgets && f.contents.acceptsSmartPlacedWidgets());
    window.__dropTakes = (f) => { const r = f.dropReceiverForPointsOnMyBody && f.dropReceiverForPointsOnMyBody(); if (!r) return 'no receiver'; const probe = window.__tb(); const wants = r.wantsDropOfChild(probe._dropPolicyProxy()); const paint = !!(r.keepsArrivalsAsPaint && r.keepsArrivalsAsPaint()); return (wants && !paint ? 'TAKES' : 'no') + ' (receiver ' + r.constructor.name + ', wants ' + wants + ', paint ' + paint + ')'; };
  });
  console.log('M1. WHICH WINDOWS TAKE A CLICK-PLACED WIDGET: today\'s question | the drop\'s own');
  console.log(await page.evaluate(() => {
    const out = [], at = () => new Point(200, 120);
    const windows = [];
    for (const [label, make] of [['Slides window', () => world.openFrameWith(new SlideWdgt(), new Point(420, 320), at())], ['Dashboards window', () => world.openFrameWith(new DashboardWdgt(), new Point(420, 320), at())], ['Docs window', () => world.openFrameWith(new DocumentWdgt(), new Point(320, 320), at())], ['Draw window', () => world.openFrameWith(new ImageWdgt(), new Point(320, 320), at())]]) {
      try { const before = world.children.slice(); make(); const f = world.children.filter((c) => !before.includes(c) && c.isFrame && c.isFrame())[0]; windows.push([label, f]); } catch (e) { out.push(label + ': could not open: ' + e.message); }
    }
    for (const table of [AuthoringProducts, typeof PlotsProducts !== 'undefined' ? PlotsProducts : null, typeof MapsProducts !== 'undefined' ? MapsProducts : null].filter(Boolean)) {
      for (const name of Object.keys(table.rows ? table.rows() : (table.table || {}))) { }
    }
    for (const name of ['empty window', 'panel', 'elastic panel', 'calculating node', 'color palette', 'scatter plot', 'world map']) {
      try { const t = ProductCatalog.tableOffering(name); if (!t) { out.push('product "' + name + '": not on offer'); continue; } const f = ProductCatalog.make(t, name); world.add(f); f.moveTo(at()); if (f.isFrame && f.isFrame()) windows.push(['product "' + name + '"', f]); else out.push('product "' + name + '": no window (' + f.constructor.name + ')'); } catch (e) { out.push('product "' + name + '": ' + e.message); }
    }
    window.__windows = windows;
    for (const [label, f] of windows) { let today, drop; try { today = window.__todayTakes(f); } catch (e) { today = 'throws ' + e.message; } try { drop = window.__dropTakes(f); } catch (e) { drop = 'throws ' + e.message; } out.push('   ' + label + ' (content ' + (f.contents ? f.contents.constructor.name : 'none') + '): ' + today + ' | ' + drop); }
    // the same in view mode
    for (const [label, f] of windows.slice(0, 3)) { try { f.contents.disableDragsDropsAndEditing(); out.push('   ' + label + ' in VIEW mode: ' + window.__todayTakes(f) + ' | ' + window.__dropTakes(f)); f.contents.enableDragsDropsAndEditing(); } catch (e) { out.push('   ' + label + ' view mode: throws ' + e.message); } }
    return out.join('\n');
  }));
  console.log('\nM2. A DOCUMENT: today\'s click (smartPlace) against embed at the end, then scrollToBottom');
  console.log(await page.evaluate(() => {
    const f = window.__windows.filter((w) => w[0] === 'Docs window')[0][1], doc = f.contents, stub = { bringToForeground: () => {} };
    const r = f.dropReceiverForPointsOnMyBody();
    for (let i = 0; i < 3; i++) doc.add(doc.getNormalParagraph('a paragraph ' + i));
    const A = window.__tb(); doc.smartPlace(A, stub);
    const order = () => r.children.map((c) => c.constructor.name.replace('Wdgt', '')).join(' ');
    const afterA = order(), scrollA = doc.contents ? doc.contents.top() : 'n/a';
    const B = window.__tb(); const last = r.children[r.children.length - 1];
    r.embed(B, { at: new Point(r.left(), r.bottom() + 10) }); doc.scrollToBottom();
    return '   A: ' + window.__box(A) + '\n   B: ' + window.__box(B) + '\n   the flow after A: ' + afterA + '\n   the flow after B: ' + order() + '\n   fields that differ A|B: ' + window.__differ(A, B) + '\n   receiver ' + r.constructor.name + ', the plane\'s top after A ' + scrollA + ', after B ' + (doc.contents ? doc.contents.top() : 'n/a');
  }).catch((e) => '   THROWS: ' + e.message));
  console.log('\nM3. THE DESKTOP: today\'s world.add beside a cell against world.embed at the same point');
  console.log(await page.evaluate(() => {
    const A = window.__tb(); A._applyMoveTo(new Point(900, 500)); A._moveWithin(world); world.add(A);
    const B = window.__tb(); world.embed(B, { at: new Point(900, 600) });
    return '   A: ' + window.__box(A) + '\n   B: ' + window.__box(B) + '\n   fields that differ A|B: ' + window.__differ(A, B);
  }).catch((e) => '   THROWS: ' + e.message));
  console.log('\nM4. A TURNED Slides window (30 degrees): today\'s click against embed at the centre');
  console.log(await page.evaluate(() => {
    const f = window.__windows.filter((w) => w[0] === 'Slides window')[0][1], stub = { bringToForeground: () => {} };
    f.setRotationDegrees(30);
    const f2 = world.children.filter((c) => c === f || (c.children || []).includes(f))[0];
    const container = f.contents, r = f.dropReceiverForPointsOnMyBody();
    const A = window.__tb(); container.smartPlace(A, stub);
    const B = window.__tb(); r.embed(B, { at: container.center().round().subtract(B.extent().floorDivideBy(2)) });
    const chain = (w) => { const c = []; for (let p = w.parent; p && p !== world; p = p.parent) c.push(p.constructor.name); return c.join(' < '); };
    return '   A: ' + window.__box(A) + ' · holders: ' + chain(A) + '\n   B: ' + window.__box(B) + ' · holders: ' + chain(B) + '\n   fields that differ A|B: ' + window.__differ(A, B);
  }).catch((e) => '   THROWS: ' + e.message));
  // (no picture: the two turned-window pictures are probe-turned-picture.js's)
  console.log('\nerrors: ' + JSON.stringify(errors));
  await browser.close();
})();

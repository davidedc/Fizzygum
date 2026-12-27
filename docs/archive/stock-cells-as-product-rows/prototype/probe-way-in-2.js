'use strict';
// MORE OF THE CLICK'S WAY IN, on TODAY's build (read-only): the windows the first probe did not try, a toolbar docked
// on a window in view mode, and what a restyled picture in a stock cell hands out today.
//   node probe-way-in-2.js <abs dir of a dev build>
const path = require('path');
const TESTS_REPO = (() => { const fs = require('fs'); for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests above ' + __dirname); })();
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  const page = await browser.newPage(); await page.setViewport({ width: 1440, height: 900 });
  const errors = []; page.on('pageerror', (e) => errors.push('pageerror: ' + e.message)); page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
  await page.goto('file://' + path.join(process.argv[2], 'index.html'));
  for (let i = 0; i < 200 && !(await page.evaluate(() => !!(window.world && world.parts && world.children && world.children.length > 3))); i++) await sleep(250);
  await page.evaluate(() => new Promise((done) => world.parts.whenAllLoaded(['authoring', 'plots', 'maps', 'spreadsheet', 'fizzytiles', 'meta-tools'], done)).catch(() => 0));
  await sleep(800);
  console.log('N1. WINDOWS THE FIRST PROBE DID NOT TRY: today\'s question | has smartPlace | the drop\'s receiver, wants a text box, paint');
  console.log(await page.evaluate(() => {
    const out = [], tb = () => ProductCatalog.make(AuthoringProducts, 'text box');
    const tryIt = (label, make) => { try { const before = world.children.slice(); const made = make(); const f = (made && made.isFrame && made.isFrame()) ? made : world.children.filter((c) => !before.includes(c) && c.isFrame && c.isFrame())[0];
        if (!f) { out.push('   ' + label + ': no window'); return; }
        const today = !!(f.contents && f.contents.acceptsSmartPlacedWidgets && f.contents.acceptsSmartPlacedWidgets());
        const r = f.dropReceiverForPointsOnMyBody && f.dropReceiverForPointsOnMyBody();
        const drop = r ? (r.constructor.name + ', wants ' + r.wantsDropOfChild(tb()._dropPolicyProxy()) + ', paint ' + !!(r.keepsArrivalsAsPaint && r.keepsArrivalsAsPaint())) : 'no receiver';
        out.push('   ' + label + ' (' + (f.contents ? f.contents.constructor.name : 'no content') + '): ' + today + ' | ' + !!(f.contents && f.contents.smartPlace) + ' | ' + drop); f.fullDestroy(); } catch (e) { out.push('   ' + label + ': THROWS ' + e.message.slice(0, 120)); } };
    const at = new Point(300, 120), ext = new Point(420, 320);
    for (const [label, cls] of [['Sheets window', 'SimpleSpreadsheetWdgt'], ['Fridge magnets window', 'FridgeMagnetsWdgt'], ['Patch programming window', 'PatchProgrammingWdgt'], ['Generic panel window', 'GenericPanelWdgt'], ['Slides window', 'SlideWdgt'], ['Docs window', 'DocumentWdgt'], ['Draw window', 'PaintWdgt'], ['Dashboards window', 'DashboardWdgt']]) {
      const C = window[cls]; if (!C) { out.push('   ' + label + ': no class ' + cls); continue; }
      tryIt(label, () => world.openFrameWith(new C(), ext, at)); }
    tryIt('a window around a scroll panel with a margin', () => { const v = new ViewportWdgt(); if (v.setPlaneMargin) v.setPlaneMargin(20); else v.planeMargin = 20; return world.openFrameWith(v, ext, at); });
    for (const name of Object.keys(AuthoringProducts.rows()).concat(Object.keys(PlotProducts.rows()), Object.keys(MapProducts.rows()))) {
      const t = ProductCatalog.tableOffering(name); if (!t || ProductCatalog.rowOf(t, name).opensOnTheDesktop) continue;
      const made = ProductCatalog.make(t, name); if (!(made.isFrame && made.isFrame())) continue;
      tryIt('product "' + name + '"', () => { world.add(made); return made; }); }
    return out.join('\n');
  }));
  console.log('\nN2. A SLIDES WINDOW IN VIEW MODE: is its docked toolbar still there to click?');
  console.log(await page.evaluate(async () => {
    const wait = (ms) => new Promise((r) => setTimeout(r, ms));
    const before = world.children.slice(); world.openFrameWith(new SlideWdgt(), new Point(520, 380), new Point(300, 120)); await wait(500);
    const f = world.children.filter((c) => !before.includes(c) && c.isFrame && c.isFrame())[0];
    const bars = () => f.allChildrenTopToBottomSuchThat ? f.allChildrenTopToBottomSuchThat((w) => w instanceof ToolbarWdgt) : [];
    const say = () => bars().map((b) => b.constructor.name + ' visible ' + b.isVisible + ' ' + b.width() + 'x' + b.height()).join('; ') || 'none';
    const a = say(); f.contents.disableDragsDropsAndEditing(); await wait(500); const b = say();
    const out = '   editing on: ' + a + '\n   view mode: ' + b + ' | the content takes a click-placed widget: ' + f.contents.acceptsSmartPlacedWidgets(); f.fullDestroy(); return out;
  }).catch((e) => '   THROWS ' + e.message));
  console.log('\nN3. TODAY: a stock cell whose picture was restyled hands out what?');
  console.log(await page.evaluate(async () => {
    const wait = (ms) => new Promise((r) => setTimeout(r, ms));
    const bar = new SlidesToolbarWdgt(); const win = world.openFrameHuggingPayload(bar, new Point(20, 10)); win.setExtent(new Point(120, 760)); await wait(500);
    const cell = bar.contents.childrenNotHandlesNorCarets().filter((c) => c.glassBoxItem && c.glassBoxItem() instanceof RectangleWdgt)[0];
    const picture = cell.glassBoxItem(); const plain = picture.color.toString(); picture.setColor(Color.RED); await wait(300);
    const before = world.children.slice(); cell.thumbnailClickReceiver().activated(); await wait(500);
    const made = world.children.filter((c) => !before.includes(c))[0];
    const out = '   lid ' + cell.lid.constructor.name + '; picture ' + picture.color.toString() + '; the click gave a ' + made.constructor.name + ' ' + made.width() + 'x' + made.height() + ' coloured ' + made.color.toString() + ' (a fresh rectangle is ' + plain + ')';
    made.fullDestroy(); win.fullDestroy(); return out;
  }).catch((e) => '   THROWS ' + e.message));
  console.log('\nerrors: ' + JSON.stringify(errors.slice(0, 5)));
  await browser.close();
})();

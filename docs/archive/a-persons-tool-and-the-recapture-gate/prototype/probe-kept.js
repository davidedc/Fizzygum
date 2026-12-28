'use strict';
// A TOOLBAR OF A PERSON'S OWN, KEPT: duplicated, saved and opened again (by this build, or by another: a file of the build before).
//   node probe-kept.js [--build=…] [--save=/abs/file.json]      make it, use it, duplicate it, save it, open it on a fresh page
//   node probe-kept.js  --build=…   --load=/abs/file.json       open a file another build saved
// A measurement: exit 0.
const L = require('./lib.js');
const IN_PAGE = async () => {
  window.useEveryCell = async (win) => { const out = []; for (const c of all(win.contents, (w) => w instanceof GlassBoxBottomWdgt && w.parent === win.contents.contents)) {
    const before = new Set(world.children); let threw = ''; try { c.thumbnailClickReceiver().activated(); } catch (e) { threw = ' THREW ' + e.message; } await frames(12);
    const made = world.children.filter((x) => !before.has(x)); const one = made[0], inner = one && one instanceof TransformFrameWdgt ? one.childrenNotHandlesNorCarets()[0] : one;
    out.push((c.lid ? (c.lid.toolTipMessage === undefined ? 'no words' : JSON.stringify(c.lid.toolTipMessage)) : 'NO LID') + ' -> ' + (one ? inner.constructor.name + ' ' + inner.width() + 'x' + inner.height() + (inner === one ? '' : ' turned ' + inner.rotationDegrees() + ' scaled ' + inner.scaleFactor()) : 'nothing') + threw + (made.length > 1 ? ' AND ' + (made.length - 1) + ' MORE' : ''));
    made.forEach((m) => m.fullDestroy()); await frames(3); } return out; };
  window.pictureOf = (w) => { const c = w.fullImage({ bounds: w.bounds, noShadow: true }); return Array.from(c.getContext('2d').getImageData(0, 0, c.width, c.height).data); };
  window.differing = (a, z) => { if (a.length !== z.length) return 'another size'; let n = 0; for (let i = 0; i < a.length; i += 4) if (a[i] !== z[i] || a[i + 1] !== z[i + 1] || a[i + 2] !== z[i + 2]) n++; return n; };
};
const make = async () => { if (world.isDevMode) world.toggleDevMode(); world.children.slice().forEach((c) => c.fullDestroy()); await frames(5);
  const fr = (c, w, h) => { const f = new FrameWdgt(c); f._applyExtent(new Point(w, h)); return f; }; const stand = async (w) => { world.add(w); w._applyMoveTo(new Point(900, 300)); await frames(6); return w; };
  const slide = await stand(fr(new SlideWdgt(), 460, 400)); const pane = find(slide, (x) => x instanceof StretchablePanelWdgt); const r = new RectangleWdgt(new Point(90, 60)); pane.add(r); r._applyMoveTo(pane.position().add(new Point(30, 30))); await frames(4);
  const turned = await stand(new RectangleWdgt(new Point(120, 70))); turned.setRotationDegrees(30); await frames(4);
  const large = await stand(new HeartIconWdgt()); large.setExtent(new Point(100, 100)); large.setScaleFactor(2); await frames(4);
  const text = await stand(TextWdgt.textBox('my own words')); text.setExtent(new Point(150, 75)); await frames(4);
  const tb = new ToolbarWdgt(); for (const w of [slide, turned.parent, large.parent, text]) tb.contents.add(w); const win = world.openFrameHuggingPayload(tb, new Point(100, 60)); await frames(20); window.win = win; };
(async () => {
  const b = await L.launch(); const say = (...a) => console.log(...a); const lines = (t, a) => { say(t); a.forEach((x) => say('    ' + x)); };
  let files; const LOAD = L.arg('load', '');
  if (!LOAD) {
    const page = await L.openPage(b); await page.evaluate(IN_PAGE); await page.evaluate(make);
    lines('as made, a click on each cell:', await page.evaluate(() => useEveryCell(win)));
    say('islands left on the desktop, widgets:', await page.evaluate(() => world.children.map((c) => c.constructor.name).join(', ')));
    files = await page.evaluate(async () => { win._applyMoveTo(new Point(100, 60)); await frames(4); const pic = pictureOf(win); const file = win.serialize(); const dup = win.duplicate(); await frames(10); dup._applyMoveTo(new Point(400, 60)); await frames(10); const used = await useEveryCell(dup); return { file, pic, dupPic: differing(pic, pictureOf(dup)), used }; });
    lines('a duplicate (its picture differs by ' + files.dupPic + '):', files.used); say('errors:', page.errors.join(' | ') || 'none'); await page.close();
    if (L.arg('save')) L.fs.writeFileSync(L.arg('save'), JSON.stringify({ file: files.file, pic: files.pic }));
  } else files = JSON.parse(L.fs.readFileSync(LOAD, 'utf8'));
  const page = await L.openPage(b); await page.evaluate(IN_PAGE);
  const r = await page.evaluate(async (files) => { if (world.isDevMode) world.toggleDevMode(); world.children.slice().forEach((c) => c.fullDestroy()); await frames(5); const before = new Set(world.children); const a = FileLoading.loadEnvelopeString(files.file, new Point(100, 60)); if (a && a.then) await a; await frames(40);
    const w = world.children.filter((c) => !before.has(c))[0]; w._applyMoveTo(new Point(100, 60)); await frames(5); window.opened = w; const q = pictureOf(w); const cols = {}; const W0 = w.width(); for (let i = 0; i < q.length; i += 4) if (q[i] !== files.pic[i] || q[i + 1] !== files.pic[i + 1] || q[i + 2] !== files.pic[i + 2]) { const x = (i / 4) % W0, y = Math.floor(i / 4 / W0); const k = Math.floor(x / 10) * 10 + ',' + Math.floor(y / 10) * 10; cols[k] = (cols[k] || 0) + 1; } window.__where = JSON.stringify(cols); w.setExtent(w.extent().add(new Point(1, 0))); await frames(5); w.setExtent(w.extent().subtract(new Point(1, 0))); await frames(20); window.__later = differing(files.pic, pictureOf(w)); return { diff: differing(files.pic, q), used: await useEveryCell(w) }; }, files);
  lines('opened again on a fresh page (its picture differs by ' + r.diff + '):', r.used); say('where:', await page.evaluate(() => __where + ' after a resize: ' + __later)); await page.screenshot({ path: L.OUT + '/kept-' + L.arg('out', 'x') + '.png', clip: { x: 80, y: 40, width: 120, height: 320 } }); say('errors:', page.errors.join(' | ') || 'none'); await b.close();
})().catch((e) => { console.log('PROBE FAILED', e.stack); process.exit(0); });

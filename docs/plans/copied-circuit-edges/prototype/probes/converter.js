'use strict';
// THE SHIPPED CIRCUIT: the Examples folder's degrees converter, a ring of six wires
//   slider1(°C) > cText > calc1 > fText > slider2(°F) > calc2 > slider1
// Its window as built, then DUPLICATED (fullCopy), then a WIDGET FILE of it loaded (serialize, deserialize), then the
// WHOLE WORLD saved and loaded (serializeWorldSnapshot, loadWorldSnapshot): on each, the °C slider is set and the
// four wired widgets are read. On the build CIRCUIT_BUILD names. CIRCUIT_PATCH as in circuits.js (J only).
const { launch, bootPage, BUILD } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser, {});
    const got = await page.evaluate(async (patch) => {
      if (/J/.test(patch)) { const orig = Widget.prototype._addNoSettle; Widget.prototype._addNoSettle = function (aWdgt) { const r = orig.apply(this, arguments); if (r && !aWdgt.isOrphan()) aWdgt.forAllChildrenBottomToTop((each) => { if (each.wires) world.dataflow.ensureWireEdges(each, each.wires); }); return r; }; }
      const settle = () => new Promise((done) => { let n = 0; const tick = () => (++n > 8 ? done() : requestAnimationFrame(tick)); tick(); });
      await world.parts.ensureAllLoaded(['example-degrees-converter']);
      const partsOf = (win) => {
        const container = win.contents.contents;
        const sliders = container.children.filter((c) => c instanceof SliderWdgt).sort((a, b) => a.left() - b.left());
        const inputs = container.children.filter((c) => (c instanceof TextWdgt) && c.isEditable).sort((a, b) => a.left() - b.left());
        return { slider1: sliders[0], slider2: sliders[1], cText: inputs[0], fText: inputs[1] };
      };
      const read = (p) => ({ celsiusSlider: p.slider1.value, celsiusText: p.cText.text, fahrenheitText: p.fText.text, fahrenheitSlider: p.slider2.value });
      const drive = async (win, celsius) => {
        const p = partsOf(win);
        const onArrival = read(p);
        p.slider1.setValue(celsius); await settle();
        const after = read(p), f = Math.round(celsius * 9 / 5 + 32);
        return { onArrival, set: celsius, after, wanted: { celsiusSlider: celsius, celsiusText: String(celsius), fahrenheitText: String(f), fahrenheitSlider: f },
          follows: after.celsiusText === String(celsius) && after.fahrenheitText === String(f) && after.fahrenheitSlider === f };
      };
      const isConverter = (w) => { try { return w.contents.contents.children.some((c) => c.contents instanceof CalculatingPatchNodeWdgt); } catch (e) { return false; } };
      const out = {};
      const win = (new DegreesConverterApp()).buildWindow(); await settle();
      out.asBuilt = await drive(win, 20);
      const copy = win.fullCopy(); world.add(copy); copy.moveTo(new Point(700, 60)); await settle();
      out.duplicated = await drive(copy, 30);
      out.theFirstOneAfterItsCopyWasDriven = read(partsOf(win));
      const loaded = world.deserialize(win.serialize()); world.add(loaded); loaded.moveTo(new Point(300, 300)); await settle();
      out.loadedFromAWidgetFile = await drive(loaded, 35);
      copy.fullDestroy(); loaded.fullDestroy(); await settle();
      const snapshot = world.serializeWorldSnapshot();
      await world.loadWorldSnapshot(snapshot, { skipConfirm: true }); await settle();
      const restored = world.children.filter(isConverter);
      out.convertersInTheLoadedWorld = restored.length;
      out.inALoadedWorld = restored.length ? await drive(restored[0], 25) : undefined;
      return out;
    }, process.env.CIRCUIT_PATCH || '');
    console.log(JSON.stringify({ build: BUILD, patch: process.env.CIRCUIT_PATCH || 'none', errors, ...got }, null, 1));
    for (const k of ['asBuilt', 'duplicated', 'loadedFromAWidgetFile', 'inALoadedWorld']) if (got[k]) console.error(k.padEnd(24), got[k].follows ? 'follows' : 'DEAD   ', JSON.stringify(got[k].after));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });

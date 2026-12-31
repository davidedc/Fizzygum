'use strict';
// Does a COPIED circuit's middle node deliver? slider -> calculating node -> text, in one panel; the panel is copied
// whole (fullCopy); the copy's slider is driven; the copy's text is read. Then the same after a save and a load,
// and with a wire made afresh on the copy's node. On the build CIRCUIT_BUILD names (default: the build beside the repo).
// `wire(a, b, action)` is spelled for either tree (the verbs on the widget, or on its wiring).
const { launch, bootPage } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const booted = await bootPage(browser, {});
    const page = booted.page || booted;
    const got = await page.evaluate(async () => {
      const settle = () => new Promise((done) => { let n = 0; const tick = () => (++n > 6 ? done() : requestAnimationFrame(tick)); tick(); });
      const wire = (a, b, action) => (a.wiring ? a.wiring().wireTo(b, action) : a.wireTo(b, action));
      const panel = new PanelWdgt(); world.add(panel); panel.setExtent(new Point(700, 300)); panel.moveTo(new Point(100, 100));
      const slider = new SliderWdgt(); const node = new CalculatingPatchNodeWdgt('(in1) -> 2 * (in1 ? 0)'); const text = new SimpleTextWdgt('?');
      panel.add(slider); panel.add(node); panel.add(text);
      slider.moveTo(new Point(120, 120)); node.moveTo(new Point(200, 120)); text.moveTo(new Point(600, 120));
      wire(slider, node, 'setInput1'); wire(node, text, 'setText');
      await settle();
      slider.setValue(10); await settle();
      const out = { original: { slider: slider.value, nodeOutput: node.output, text: text.text } };
      const copy = panel.fullCopy(); world.add(copy); copy.moveTo(new Point(100, 450)); await settle();
      const kids = (cls) => copy.children.filter((c) => c instanceof cls)[0];
      const s2 = kids(SliderWdgt), n2 = kids(CalculatingPatchNodeWdgt), t2 = kids(SimpleTextWdgt);
      out.copyBefore = { slider: s2.value, nodeOutput: n2.output, text: t2.text, sliderWires: (s2.wires || []).length, nodeWires: (n2.wires || []).length,
        sliderWireOntoCopy: !!(s2.wires && s2.wires[0].target === n2), nodeWireOntoCopy: !!(n2.wires && n2.wires[0].target === t2) };
      s2.setValue(33); await settle();
      out.copyAfterDrive = { slider: s2.value, nodeInput1: n2.input1, nodeOutput: n2.output, text: t2.text };
      out.originalAfter = { text: text.text };
      // the same circuit SAVED AND LOADED (a widget file's round trip), then its slider driven
      const loaded = world.deserialize(panel.serialize()); world.add(loaded); loaded.moveTo(new Point(100, 800)); await settle();
      const kidsOf = (cls) => loaded.children.filter((c) => c instanceof cls)[0];
      const s3 = kidsOf(SliderWdgt), n3 = kidsOf(CalculatingPatchNodeWdgt), t3 = kidsOf(SimpleTextWdgt);
      s3.setValue(44); await settle();
      out.loadedAfterDrive = { slider: s3.value, nodeInput1: n3.input1, nodeOutput: n3.output, text: t3.text, nodeWireOntoLoaded: !!(n3.wires && n3.wires[0].target === t3) };
      // and the control: a wire MADE on the copy's node delivers (the edge is derived when a wire is made)
      const t4 = new SimpleTextWdgt('?'); copy.add(t4); t4.moveTo(new Point(600, 520));
      (n2.wiring ? n2.wiring() : n2).wireTo(t4, 'setText'); await settle();
      s2.setValue(55); await settle();
      out.copyAfterANewWire = { nodeOutput: n2.output, theOldText: t2.text, theNewText: t4.text };
      return out;
    });
    console.log(JSON.stringify(got, null, 1));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });

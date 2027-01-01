'use strict';
// THE CALCULATING NODE AS IT STANDS: slider > node > text, on the build NODE_CELL_BUILD names (default: the build
// beside the repo). What does the node do with: an edit of its formula; a formula that does not compile; one that
// throws; a string, a colour; a text that is no number as input; its default text; and what a recompute costs.
const { launch, bootPage, BUILD } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser, {});
    const got = await page.evaluate(async () => {
      const settle = () => new Promise((done) => { let n = 0; const tick = () => (++n > 8 ? done() : requestAnimationFrame(tick)); tick(); });
      const make = (formula) => {
        const slider = new SliderWdgt(1, 100, 50, 10); world.add(slider);
        const node = formula === undefined ? new CalculatingPatchNodeWdgt() : new CalculatingPatchNodeWdgt(formula);
        const frame = new FrameWdgt(node); world.add(frame);
        const text = new TextWdgt('-'); world.add(text);
        slider.wiring().wireTo(node, 'setInput1'); node.wiring().wireTo(text, 'setText');
        return { slider, node, text };
      };
      const read = (c) => ({ output: String(c.node.output), outputBox: c.node.outputTextAreaText.text, text: c.text.text });
      const out = {};
      // 1. the plain case
      let c = make('(in1) -> in1 * 2'); await settle();
      out.asBuilt = read(c);
      c.slider.setValue(30); await settle(); out.sliderTo30 = read(c);
      // 2. an edit of the formula: when does it take effect?
      c.node.textWidget.setText('(in1) -> in1 * 3'); await settle(); out.formulaEditedNoInputYet = read(c);
      c.slider.setValue(31); await settle(); out.thenSliderTo31 = read(c);
      // 3. a formula that does not compile
      c.node.textWidget.setText('(in1) -> in1 *'); c.slider.setValue(40); await settle(); out.doesNotCompile = read(c);
      // 4. a formula that throws
      c.node.textWidget.setText('(in1) -> nothingHere.atAll'); c.slider.setValue(41); await settle(); out.throws = read(c);
      // 5. healed
      c.node.textWidget.setText('(in1) -> in1 + 1'); c.slider.setValue(42); await settle(); out.healed = read(c);
      // 6. a string, a colour
      c.node.textWidget.setText('(in1) -> "t=" + in1'); c.slider.setValue(43); await settle(); out.aString = read(c);
      c.node.textWidget.setText('(in1) -> new Color in1, 0, 0'); c.slider.setValue(44); await settle(); out.aColour = read(c);
      // 7. a free parameter name
      c.node.textWidget.setText('(celsius) -> Math.round celsius * 9 / 5 + 32'); c.slider.setValue(45); await settle(); out.ownParameterName = read(c);
      // 8. the default text, driven
      const d = make(undefined); await settle(); d.slider.setValue(20); await settle(); out.defaultText = { formula: d.node.textWidget.text, ...read(d) };
      // 9. a text that is no number as input
      const e = make('(in1) -> in1 * 2'); const typed = new TextWdgt('abc'); world.add(typed);
      typed.wiring().wireTo(e.node, 'setInput1'); typed.setText('abcd'); await settle(); out.textInputNoNumber = read(e);
      typed.setText('12'); await settle(); out.textInputTwelve = read(e);
      // 10. the cost of a recompute: 300 changes, each drained
      const f = make('(in1) -> Math.round in1 * 9 / 5 + 32'); await settle();
      const t0 = performance.now();
      for (let i = 0; i < 300; i += 1) { f.slider.setValue(1 + (i % 99)); world.dataflow.recalculateDataflow(); }
      out.msFor300Recomputes = Math.round(performance.now() - t0);
      const g0 = performance.now();
      for (let i = 0; i < 300; i += 1) { f.node.evaluateString('@functionFromCompiledCode = ' + f.node.textWidget.text); }
      out.msFor300CompilesAlone = Math.round(performance.now() - g0);
      return out;
    });
    console.log(JSON.stringify({ build: BUILD, errors: errors.map((e) => e.slice(0, 160)), ...got }, null, 1));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });

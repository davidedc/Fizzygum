'use strict';
// A FORMULA WRITTEN AS A FUNCTION, the form a node took before this plan, on the build NODE_CELL_BUILD names:
// what the node shows and what it hands on. (No compatibility is owed; this says what a person would meet.)
//   NODE_CELL_BUILD=/abs/Fizzygum-builds/latest node function-style.js
const { launch, bootPage, frames } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser);
    const out = await page.evaluate(() => {
      const node = new CalculatingPatchNodeWdgt('(in1) -> in1 * 2');
      const win = new FrameWdgt(node); world.add(win); win.moveTo(new Point(40, 60)); win.setExtent(new Point(300, 260));
      const sink = new TextWdgt('?'); world.add(sink); sink.moveTo(new Point(400, 60)); sink.setExtent(new Point(260, 60));
      node.wiring().wireTo(sink, 'setText');
      const slider = new SliderWdgt(); world.add(slider); slider.moveTo(new Point(400, 160));
      node.wiring().wireTo(slider, 'setValue');
      window.P = { node, sink, slider };
      node.setInput1(5);
      return true;
    });
    await frames(page, 6);
    const read = await page.evaluate(() => ({
      box: P.node.outputTextAreaText.text.replace(/\s+/g, ' '), outputIs: typeof P.node.output, sink: P.sink.text.replace(/\s+/g, ' '),
      slider: String(P.slider.value), formulaError: String(P.node.formulaInForce().error),
    }));
    console.log(JSON.stringify({ build: process.env.NODE_CELL_BUILD ? '<the named build>' : '<workspace>/Fizzygum-builds/latest', read, errors: errors.map((e) => e.slice(0, 160)) }, null, 1));
  } finally { await browser.close(); }
})();

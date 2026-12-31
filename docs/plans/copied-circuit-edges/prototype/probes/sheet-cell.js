'use strict';
// A WIRE MADE DURING A DRAIN: a formula that yields a slider (A1 = new SliderWdgt) has the sheet host it and wire it
// to its cell while the engine is draining (SimpleSpreadsheetWdgt._presentCellNoSettle), where the engine declares no
// edge. B1 = A1 * 2 reads it. Then an OUTSIDE slider is wired onto the cell's slider and set: does B1 follow? Then the
// cell's slider is set directly (a person's drag fires at event time), and the outside slider again.
// On the build CIRCUIT_BUILD names.
const { launch, bootPage, BUILD } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser, {});
    const got = await page.evaluate(async () => {
      const settle = () => new Promise((done) => { let n = 0; const tick = () => (++n > 8 ? done() : requestAnimationFrame(tick)); tick(); });
      const edgesOut = (w) => { const s = world.dataflow.edgesFrom.get(w); let n = 0; if (s) s.forEach((r) => { if (!r.firesOnAnyChange) n += 1; }); return n; };
      const sheetWindow = await world.parts.launchApp('SpreadsheetApp'); await settle();
      const sheet = sheetWindow.workpiece();
      sheet.enterSourceAndMove('A1', 'new SliderWdgt', 'Enter');
      sheet.enterSourceAndMove('B1', 'A1 * 2', 'Enter');
      await settle();
      const inCell = sheet.cellWidgetAt('A1').hostedWidget;
      const read = () => ({ cellSlider: inCell.value, B1: sheet.valueAt('B1'), cellSlidersWires: (inCell.wires || []).length, cellSlidersWireEdges: edgesOut(inCell) });
      const out = { asEntered: read() };
      const outside = new SliderWdgt(); world.add(outside); outside.moveTo(new Point(900, 500));
      outside.wiring().wireTo(inCell, 'setValue'); await settle();
      out.afterTheWireIsMade = read();
      outside.setValue(20); await settle();
      out.outsideSetTo20 = { ...read(), wantedB1: 40 };
      outside.setValue(21); await settle();
      out.outsideSetTo21 = { ...read(), wantedB1: 42 };
      inCell.setValue(30); await settle();
      out.cellSliderSetDirectlyTo30 = { ...read(), wantedB1: 60 };
      outside.setValue(10); await settle();
      out.outsideSetTo10Afterwards = { ...read(), wantedB1: 20 };
      return out;
    });
    console.log(JSON.stringify({ build: BUILD, errors, ...got }, null, 1));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });

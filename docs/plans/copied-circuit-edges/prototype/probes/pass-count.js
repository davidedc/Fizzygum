'use strict';
// WHAT A WIRE MADE IN A PASS COSTS: the passes and recomputes of each drain while a sheet gains a slider cell
// (A1 = new SliderWdgt), a formula that reads it (B1 = A1 * 2) and an outside slider wired onto the cell's slider and
// set twice. One line a step: every drain the step caused, as passes/recomputes. On the build CIRCUIT_BUILD names.
const { launch, bootPage, BUILD } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser, {});
    const got = await page.evaluate(async () => {
      const settle = () => new Promise((done) => { let n = 0; const tick = () => (++n > 8 ? done() : requestAnimationFrame(tick)); tick(); });
      const D = world.dataflow, drain = D.recalculateDataflow; let drains = [];
      D.recalculateDataflow = function () { const had = this.stalePool.size; const r = drain.apply(this, arguments); if (had) drains.push(this.lastDrainPassCount + '/' + this.lastDrainRecomputeCount); return r; };
      const out = {}; const step = async (name, act) => { drains = []; act(); await settle(); out[name] = drains.join(' ') || 'no drain'; };
      const sheetWindow = await world.parts.launchApp('SpreadsheetApp'); await settle();
      const sheet = sheetWindow.workpiece();
      await step('A1 = new SliderWdgt', () => sheet.enterSourceAndMove('A1', 'new SliderWdgt', 'Enter'));
      await step('B1 = A1 * 2', () => sheet.enterSourceAndMove('B1', 'A1 * 2', 'Enter'));
      const inCell = sheet.cellWidgetAt('A1').hostedWidget;
      const outside = new SliderWdgt(); world.add(outside); outside.moveTo(new Point(900, 500));
      await step('an outside slider wired onto the cell\'s slider', () => outside.wiring().wireTo(inCell, 'setValue'));
      await step('the outside slider set to 20', () => outside.setValue(20));
      out.B1AfterTwenty = sheet.valueAt('B1');
      await step('the cell\'s slider set to 30', () => inCell.setValue(30));
      await step('the outside slider set to 10', () => outside.setValue(10));
      out.B1AfterTen = sheet.valueAt('B1');
      out.maxObservedPassCount = D.maxObservedPassCount;
      return out;
    });
    console.log(JSON.stringify({ build: BUILD, errors, ...got }, null, 1));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });

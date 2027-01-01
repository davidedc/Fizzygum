'use strict';
// FILED, NOT FIXED (the plan's §11): a copied SHEET declares its cells' edges as it is COPIED, not as it joins the
// world. On the build NODE_CELL_BUILD names: a sheet with A1 = seconds > 0, copied by fullCopy and never added. Reads
// the seconds source's subscriber count before the copy, after it, and after the copy is destroyed.
const { launch, bootPage, BUILD } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser, {});
    const got = await page.evaluate(async () => {
      const settle = () => new Promise((done) => { let n = 0; const tick = () => (++n > 6 ? done() : requestAnimationFrame(tick)); tick(); });
      const subscribers = () => world.dataflow.secondsSource().subscriberCount;
      const sheetWindow = await world.parts.launchApp('SpreadsheetApp'); await settle();
      const sheet = sheetWindow.workpiece();
      sheet.enterSourceAndMove('A1', 'seconds > 0', 'Enter'); await settle();
      const out = { a1: String(sheet.valueAt('A1')), subscribersWithTheSheet: subscribers() };
      const copy = sheetWindow.fullCopy(); await settle();
      out.subscribersAfterACopyNeverAdded = subscribers();
      out.theCopyIsAnOrphan = copy.isOrphan();
      copy.fullDestroy(); await settle();
      out.subscribersAfterTheCopyIsDestroyed = subscribers();
      sheetWindow.fullDestroy(); await settle();
      out.subscribersAfterTheSheetIsDestroyed = subscribers();
      out.sourceStillTicks = world.steppingWdgts.has(world.dataflow.secondsSource());
      return out;
    });
    console.log(JSON.stringify({ build: BUILD.replace(/^.*\/Fizzygum-all\//, '<workspace>/'), errors, ...got }, null, 1));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });

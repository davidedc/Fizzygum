'use strict';
// A node copied by a program while a person types in its formula box: what the copy is.
const { launch, bootPage, frames, click } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser);
    const ev = (fn, ...a) => page.evaluate(fn, ...a);
    await ev(() => { window.P = {}; const n = new CalculatingPatchNodeWdgt('frame >= 0'); P.win = new FrameWdgt(n); world.add(P.win); P.win.moveTo(new Point(40, 60)); P.win.setExtent(new Point(300, 260)); P.node = n;
      P.edges = (x) => [world.dataflow.hasEdge(world.dataflow.frameSource(), x), world.dataflow.hasEdge(world.dataflow.secondsSource(), x)].join(','); });
    await frames(page, 4); await click(page, [900, 600]); await frames(page, 2);
    await ev(() => P.node.setInput1(1)); await frames(page, 3);
    console.log('original, committed frame >= 0:', await ev(() => P.edges(P.node) + ' | ' + P.node.outputTextAreaText.text));
    await ev(() => world.edit(P.node.textWidget)); await frames(page, 3);
    await page.keyboard.down('Meta'); await page.keyboard.press('a'); await page.keyboard.up('Meta'); await frames(page, 3);
    await page.keyboard.type('seconds > 1'); await frames(page, 4);
    console.log('typing:', await ev(() => [P.node.textWidget.text, P.edges(P.node), String(world.caret && world.caret.target === P.node.textWidget)].join(' | ')));
    await ev(() => { P.copy = P.win.fullCopy(); P.copyNode = P.copy.contents; });
    console.log('copy made mid-typing, not added:', await ev(() => { let carets = 0; P.copy.forAllChildrenBottomToTop((e) => { if (e instanceof CaretWdgt) carets++; }); return [P.copyNode.textWidget.text, 'carets in the copy=' + carets, 'own _formula=' + Object.prototype.hasOwnProperty.call(P.copyNode, '_formula'), 'original still typing=' + (world.caret && world.caret.target === P.node.textWidget)].join(' | '); }));
    await ev(() => { world.add(P.copy); P.copy.moveTo(new Point(400, 60)); }); await frames(page, 4);
    console.log('copy added:', await ev(() => ['copy edges ' + P.edges(P.copyNode), 'original edges ' + P.edges(P.node), 'original still typing=' + (world.caret && world.caret.target === P.node.textWidget), 'copy box ' + P.copyNode.outputTextAreaText.text].join(' | ')));
    console.log('errors', errors);
  } finally { await browser.close(); }
})().catch((e) => { console.error('PROBE FAILED', e); process.exit(1); });

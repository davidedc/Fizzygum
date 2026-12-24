'use strict';
// SCENARIOS 10: A TEXT BOX WITH TYPING TO UNDO, MOVED. The undo resolver asks the focus first, where the focus keeps
// a step of its own (WorldWdgt.undoSubject), and a drop makes what it drops the focus. So which undo follows the move
// of a text box that has typing to take back: the move's, or the typing's?
//   node .scratch/undo-of-moves-and-resizes/scenarios10.js [baseline] [subject=surface-first]
const { path, launch, protoPage, frames, drag, click, chord, shot } = require('./proto-lib.js');
const BASELINE = process.argv.includes('baseline');
const OPTS = {};
for (const a of process.argv.slice(2)) { if (!a.includes('=')) continue; const [k, v] = a.split('='); OPTS[k] = v === 'true' ? true : v === 'false' ? false : v; }
const OUT = path.join(__dirname, 'out');
(async () => {
  console.log(BASELINE ? 'BASELINE: the product as it is' : 'PROTO ' + JSON.stringify(OPTS));
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: !BASELINE });
    await page.evaluate((opts) => {
      if (window.Proto) Object.assign(Proto.opts, opts);
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(40, 60));
      window.pg = () => slides.workpiece();
      window.name_ = (w) => (w ? (w === world ? 'the desktop' : w.uniqueIDString()) : 'nothing');
      window.state = (label) => {
        const subject = world.undoSubject(); const f = T._enclosingIslandFigure();
        return label + '\n   the text "' + T.text + '" @' + f.position().subtract(pg().position()).toString() + ' ' + f.extent().toString() + ' on ' + name_(T._parentThroughIslands()) + ' | its own canUndo=' + T.canUndo() + ' canRedo=' + T.canRedo()
          + '\n   focus=' + name_(world.editorFocusWdgt) + ' caret=' + (world.caret ? 'live' : 'none') + ' | undoSubject=' + name_(subject) + ' canUndo=' + (subject ? subject.canUndo() : '-') + ' | page canUndo=' + pg().canUndo() + ' canRedo=' + pg().canRedo()
          + (window.Proto ? '\n   log=' + JSON.stringify(Proto.log.splice(0)) : '');
      };
      window.T = TextWdgt.textBox('hello', { fontSize: 24 });
      pg().add(T);
      T.moveTo(pg().position().add(new Point(80, 90)));
    }, OPTS);
    await frames(page, 8);
    console.log(await page.evaluate(() => state('0. a text box a program put on the page (no step)')));
    // a click on the bare page first, so the keys reach the world; then the text is opened as a double-click opens it
    await click(page, await page.evaluate(() => { const p = pg().position().add(new Point(Math.round(pg().width() * 0.8), Math.round(pg().height() * 0.15))); return [p.x, p.y]; }));
    await page.evaluate(() => { world.edit(T); });
    await frames(page, 4);
    await page.keyboard.type(' there', { delay: 20 }); await frames(page, 6);
    await page.keyboard.press('Escape'); await frames(page, 6);
    console.log(await page.evaluate(() => state('1. edited: " there" typed, then Escape')));
    const at = await page.evaluate(() => { const p = T.localPointToScreen(T.center()); return [Math.round(p.x), Math.round(p.y)]; });
    await drag(page, at, [at[0] + 140, at[1] + 90]);
    console.log(await page.evaluate(() => state('2. the text box dragged by its body by 140, 90')));
    await shot(page, path.join(OUT, 's10-2-dragged' + (BASELINE ? '-baseline' : '') + '.png'));
    await chord(page, false);
    console.log(await page.evaluate(() => state('3. Cmd+Z')));
    await shot(page, path.join(OUT, 's10-3-undone' + (BASELINE ? '-baseline' : '') + '.png'));
    await chord(page, false);
    console.log(await page.evaluate(() => state('4. Cmd+Z again')));
    await chord(page, false);
    console.log(await page.evaluate(() => state('5. Cmd+Z again')));
    await page.evaluate(() => { world.edit(T); });
    await frames(page, 4);
    await chord(page, false);
    console.log(await page.evaluate(() => state('6. the text opened for editing again, then Cmd+Z')));
    await page.keyboard.press('Escape'); await frames(page, 6);
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });

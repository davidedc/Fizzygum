'use strict';
// THE SCENARIOS of "undo takes back a widget newly made on a surface", on the built page.
//   node .scratch/undo-of-made-widgets/scenarios.js baseline     today's product, nothing patched
//   node .scratch/undo-of-made-widgets/scenarios.js proto        with proto-page.js installed
const { path, launch, protoPage, frames, drag, click, chord, shot } = require('./proto-lib.js');
const MODE = process.argv[2] || 'baseline';
const OUT = path.join(__dirname, 'out');
(async () => {
  console.log('MODE: ' + MODE);
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: MODE === 'proto' });
    await page.evaluate(() => {
      const P = (x, y) => new Point(x, y);
      window.slides = world.openFrameWith(new SlideWdgt, P(700, 520), P(40, 60));
      window.name_ = (w) => (w ? (w === world ? 'the desktop' : w.constructor.name) : 'nothing');
      window.state = (label) => {
        const pg = window.slides.workpiece();
        const subject = world.undoSubject();
        const kids = (s) => s.children.filter((c) => !/Launcher|Opener|Shortcut|Clock|SlideWdgt|ImageWdgt|Handle|Caret/.test(c.constructor.name)).map((c) => c.constructor.name + '@' + c.position().toString() + ' ' + c.extent().toString());
        return label + '\n   focus=' + name_(world.editorFocusWdgt) + ' | undoSubject=' + name_(subject) + ' | caret=' + (!!world.caret)
          + '\n   page: canUndo=' + pg.canUndo() + ' canRedo=' + pg.canRedo() + ' children=' + JSON.stringify(kids(pg))
          + '\n   desktop: canUndo=' + world.canUndo() + ' canRedo=' + world.canRedo() + ' loose=' + JSON.stringify(kids(world))
          + '\n   bin=' + JSON.stringify(world.binContents().map((c) => c.constructor.name))
          + (window.Proto ? '\n   log=' + JSON.stringify(Proto.log.splice(0)) : '');
      };
    });
    await frames(page, 8);
    const say = async (label) => console.log(await page.evaluate((l) => state(l), label));
    const cellOf = async (className) => page.evaluate((cn) => {
      const all = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w));
      const c = all[0]; const tl = c.localPointToScreen(c.position());
      return [Math.round(tl.x + c.width() / 2), Math.round(tl.y + c.height() / 2)];
    }, className);
    console.log('keyboard family: ' + await page.evaluate(() => world.user.keyboardFamily) + ', the person holds the tool: ' + await page.evaluate(() => String(world.user.heldDrawingChoice('tool'))));
    const rectCell = await cellOf('RectangleWdgt');
    await say('0. the fixture');

    // 1. a rectangle dragged out of its cell onto the page
    await drag(page, rectCell, [400, 300]);
    await say('1. a rectangle dragged out of its tool cell onto the page');
    await shot(page, path.join(OUT, MODE + '-1-dropped.png'));
    await chord(page, false);
    await say('2. Cmd+Z');
    await shot(page, path.join(OUT, MODE + '-2-undone.png'));
    await chord(page, true);
    await say('3. Shift+Cmd+Z');

    // 4. a mark, then a second rectangle; then two undos and two redos
    await page.evaluate(() => { world.user.holdDrawingChoice('tool', 'PencilMarkWdgt'); });
    await drag(page, [200, 200], [320, 220]);
    await page.evaluate(() => { world.user.holdDrawingChoice('tool', undefined); });
    await say('4a. a pencil mark drawn on the page');
    await drag(page, rectCell, [560, 420]);
    await say('4b. a second rectangle dragged onto the page');
    await chord(page, false); await say('4c. Cmd+Z');
    await chord(page, false); await say('4d. Cmd+Z');
    await chord(page, false); await say('4e. Cmd+Z');
    await chord(page, true); await say('4f. Shift+Cmd+Z');
    await chord(page, true); await say('4g. Shift+Cmd+Z');
    await chord(page, true); await say('4h. Shift+Cmd+Z');

    // 5. a click on the cell: the click placement
    await click(page, rectCell);
    await page.mouse.move(900, 700); await frames(page, 4);
    await say('5a. a click on the rectangle cell (click placement)');
    await chord(page, false); await say('5b. Cmd+Z');

    // 6. a rectangle dragged out onto the bare desktop
    await drag(page, rectCell, [950, 420]);
    await say('6a. a rectangle dragged out onto the bare desktop');
    await chord(page, false); await say('6b. Cmd+Z');
    await chord(page, true); await say('6c. Shift+Cmd+Z');

    // 7. a widget that stood before, moved within the page, then from the page to the desktop
    const first = await page.evaluate(() => { const r = slides.workpiece().children.filter((c) => c instanceof RectangleWdgt)[0]; const tl = r.localPointToScreen(r.position()); return [Math.round(tl.x + r.width() / 2), Math.round(tl.y + r.height() / 2)]; });
    await drag(page, first, [first[0] + 60, first[1] - 80]);
    await say('7a. the first rectangle moved within the page');
    await drag(page, [first[0] + 60, first[1] - 80], [1100, 600]);
    await say('7b. the same rectangle carried from the page onto the desktop');
    await chord(page, false); await say('7c. Cmd+Z (the focus is the carried rectangle, on the desktop)');
    await shot(page, path.join(OUT, MODE + '-7-end.png'));

    // 8. a click on the text box creator: what is made, and where the keys go
    const textCell = await cellOf('TextBoxCreatorButtonWdgt');
    await click(page, textCell);
    await page.mouse.move(900, 700); await frames(page, 4);
    await say('8a. a click on the text box creator');
    await chord(page, false); await say('8b. Cmd+Z');
    await chord(page, true); await say('8c. Shift+Cmd+Z');

    // 9. a fresh rectangle dropped on a drawing (a Draw window): stamped into the paint
    await page.evaluate(() => { window.draw = ImageWdgt.openInWindowAt(new Point(800, 60)); });
    await frames(page, 8);
    const canvasAt = await page.evaluate(() => { const c = draw.workpiece(); const tl = c.localPointToScreen(c.position()); return [Math.round(tl.x + c.width() / 2), Math.round(tl.y + c.height() / 2)]; });
    await drag(page, rectCell, canvasAt);
    console.log(await page.evaluate(() => 'drawing: class=' + draw.workpiece().constructor.name + ' canUndo=' + draw.workpiece().canUndo() + ' children=' + JSON.stringify(draw.workpiece().children.map((c) => c.constructor.name)) + ' undoSubject=' + name_(world.undoSubject()) + ' focus=' + name_(world.editorFocusWdgt)));
    await say('9. a fresh rectangle dropped on a drawing');
    await page.evaluate(() => { draw.close(); });
    await frames(page, 6);

    // 10. a fresh rectangle dropped in a document (a Docs window): a flow, which takes no marks
    await page.evaluate(() => { window.docs = world.openFrameWith(new DocumentWdgt, new Point(420, 420), new Point(800, 60)); });
    await frames(page, 8);
    console.log(await page.evaluate(() => 'docs: ' + (window.docs ? docs.constructor.name + ' contents=' + docs.contents.constructor.name : 'none')));
    await drag(page, rectCell, [1000, 300]);
    console.log(await page.evaluate(() => { const r = world.editorFocusWdgt; const home = r && r._parentThroughIslands(); return 'in a document: focus=' + name_(r) + ' stands on ' + name_(home) + ' takesMarks=' + (home && home.takesMarks()) + ' canUndo=' + (home && home.canUndo && home.canUndo()) + ' undoSubject=' + name_(world.undoSubject()); }));
    await say('10. a fresh rectangle dropped in a document');
    await chord(page, false); await say('10b. Cmd+Z');
    await shot(page, path.join(OUT, MODE + '-10-end.png'));

    // 11. the window ends the climb: a focus inside a window whose content keeps no history
    console.log(await page.evaluate(() => {
      const out = [];
      const sub = (w) => { const keep = world.editorFocusWdgt; world._setEditorFocusNoSettle(w); const s = name_(world.undoSubject()); const f = name_(world.editorFocusWdgt); world._setEditorFocusNoSettle(keep); return 'focus written ' + name_(w) + ' (reads ' + f + ') -> undoSubject ' + s; };
      out.push('11a. ' + sub(docs.contents));
      const toolbar = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof ToolPanelWdgt && slides.isAncestorOf(w))[0];
      out.push('11b. ' + sub(toolbar));
      return out.join('\n');
    }));

    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });

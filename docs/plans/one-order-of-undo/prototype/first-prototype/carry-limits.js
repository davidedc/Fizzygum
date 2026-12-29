'use strict';
// WHERE A CARRY IS NO STEP, on the build ONE_HISTORY_BUILD names: a rectangle dragged by the real mouse off a slide's
// page into (doc) a document's flow, (folder) a folder window, (empty) an empty window. For each: where the rectangle
// stands, what the page has to undo, what Cmd+Z does right after, and after a click on the bare page.
//   ONE_HISTORY_BUILD=/abs/build node carry-limits.js doc|folder|empty
const { launch, protoPage, frames, drag, click, chord } = require('./lib.js');
const MODE = process.argv[2] || 'doc';
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, {});
    const ev = (fn, a) => page.evaluate(fn, a);
    await ev((mode) => {
      window.slides = world.openFrameWith(new SlideWdgt, new Point(600, 480), new Point(40, 120));
      window.pg = slides.workpiece();
      window.R0 = new RectangleWdgt(new Point(90, 60), Color.create(120, 180, 120));
      window.R1 = new RectangleWdgt(new Point(120, 80), Color.create(200, 120, 120));
      pg.embed(R0, { at: pg.position().add(new Point(320, 260)) });
      pg.embed(R1, { at: pg.position().add(new Point(60, 60)) });
      if (mode === 'doc') { window.other = world.openFrameWith(new DocumentWdgt, new Point(360, 420), new Point(760, 140)); window.target = other.contents.contents; }
      if (mode === 'folder') { window.other = world.openFrameWith(new FolderWindowWdgt, new Point(360, 300), new Point(760, 140)); window.target = other.contents.contents || other.contents; }
      if (mode === 'empty') { window.other = world.openFrameWith(new FrameWdgt, new Point(360, 300), new Point(760, 140)); window.target = other; }
      window.screenOf = (w) => { const p = w.localPointToScreen(w.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.targetPoint = () => { const p = other.localPointToScreen(other.center().add(new Point(0, 40))); return [Math.round(p.x), Math.round(p.y)]; };
      window.onPage = (fx, fy) => { const p = pg.localPointToScreen(pg.position().add(new Point(Math.round(pg.width() * fx), Math.round(pg.height() * fy)))); return [Math.round(p.x), Math.round(p.y)]; };
      window.name_ = (w) => !w ? 'nothing' : w === world ? 'the desktop' : w === pg ? 'the page' : w === R1 ? 'R1' : w === R0 ? 'R0' : w.constructor.name;
      window.chain = (w) => { const out = []; let p = w.parent; while (p && out.length < 6) { out.push(p === pg ? 'THE PAGE' : p === world ? 'world' : p.constructor.name); p = p.parent; } return out.join(' < '); };
      window.report = () => 'R1 ' + (R1.destroyed ? 'DESTROYED' : 'under ' + chain(R1)) + ' | R0 at ' + R0.position().subtract(pg.position()).toString() + ' | page canUndo=' + pg.canUndo() + ' canRedo=' + pg.canRedo() + ' | focus=' + name_(world.editableEditorFocus()) + ' | undo subject=' + name_(world.undoSubject()) + ' (' + (world.undoSubject() ? world.undoSubject().canUndo() : '-') + ') | in the target: ' + target.children.length + ' child(ren)';
    }, MODE);
    await frames(page, 10);
    const say = async (label) => console.log(label + '\n     ' + await ev(() => report()));
    console.log('MODE ' + MODE);
    await say('0. R0 and R1 stand on the page');
    const r0 = await ev(() => screenOf(R0));
    await drag(page, r0, [r0[0] + 40, r0[1] + 20]);
    await say('1. R0 nudged on the page (a step of the page)');
    await drag(page, await ev(() => screenOf(R1)), await ev(() => targetPoint()), { holdFrames: 30 });
    await say('2. R1 dragged off the page into the ' + MODE);
    await chord(page, false); await say('3. Cmd+Z right after');
    await click(page, await ev(() => onPage(0.9, 0.1)));
    await say('4. a click on the bare page');
    await chord(page, false); await say('5. Cmd+Z');
    await chord(page, false); await say('6. Cmd+Z again');
    console.log('errors: ' + JSON.stringify(errors.slice(0, 3)));
  } finally { await browser.close(); }
})().catch((e) => { console.log('PROBE FAILED: ' + (e && e.stack || e)); process.exit(1); });

'use strict';
// SCENARIOS 4: THE DESKTOP. A loose rectangle made on the desktop, a window, a desktop icon: each moved (the window
// also resized by its grip), and what Cmd+Z then does. Run with a window's and an icon's moves as steps and without.
//   node .scratch/undo-of-moves-and-resizes/scenarios4.js baseline
//   node .scratch/undo-of-moves-and-resizes/scenarios4.js proto [windows=false] [icons=false]
const { path, launch, protoPage, frames, drag, click, chord, shot } = require('./proto-lib.js');
const MODE = process.argv[2] || 'proto';
const OPTS = {};
for (const a of process.argv.slice(3)) { const [k, v] = a.split('='); OPTS[k] = v === 'true' ? true : v === 'false' ? false : v; }
const OUT = path.join(__dirname, 'out');
(async () => {
  console.log('MODE: ' + MODE + ' ' + JSON.stringify(OPTS));
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: MODE === 'proto' });
    await page.evaluate((opts) => {
      if (window.Proto) Object.assign(Proto.opts, opts);
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(40, 60));
      window.name_ = (w) => (w ? (w === world ? 'the desktop' : w.uniqueIDString()) : 'nothing');
      window.icon = world.children.filter((c) => c.isDesktopIcon && c.isDesktopIcon())[0];
      window.where = (w) => { const f = w._enclosingIslandFigure(); return name_(w) + '@' + f.position().toString() + ' ' + f.extent().toString() + ' z=' + world.children.indexOf(f); };
      window.state = (label) => {
        const subject = world.undoSubject();
        const loose = world.children.map((c) => c._dropPolicyProxy()).filter((c) => c instanceof RectangleWdgt);
        return label + '\n   focus=' + name_(world.editorFocusWdgt) + ' | undoSubject=' + name_(subject) + ' canUndo=' + (subject ? subject.canUndo() : '-') + ' canRedo=' + (subject ? subject.canRedo() : '-') + ' | the desktop: canUndo=' + world.canUndo() + ' canRedo=' + world.canRedo()
          + '\n   window ' + where(slides) + ' | icon ' + where(icon) + ' | loose ' + JSON.stringify(loose.map(where))
          + '\n   bin=' + JSON.stringify(world.binContents().map((c) => name_(c._dropPolicyProxy())))
          + (window.Proto ? '\n   log=' + JSON.stringify(Proto.log.splice(0)) : '');
      };
      window.cellCentre = (cn) => { const c = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w))[0]; const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.centreOf = (w) => { const p = w.localPointToScreen(w.center()); return [Math.round(p.x), Math.round(p.y)]; };
    }, OPTS);
    await frames(page, 8);
    const say = async (label) => console.log(await page.evaluate((l) => state(l), label));
    const cell = await page.evaluate(() => cellCentre('RectangleWdgt'));
    await drag(page, cell, [1060, 150]);
    await say('0. a rectangle made on the bare desktop (the newest step of the desktop)');

    // the window moved by its title bar
    let bar = await page.evaluate(() => centreOf(slides.bar));
    await drag(page, bar, [bar[0] + 60, bar[1] + 200]);
    await say('1. the window moved by its bar');
    await shot(page, path.join(OUT, MODE + '-s4-1-window-moved.png'));
    await chord(page, false);
    await say('2. Cmd+Z right after');
    await chord(page, true);
    await say('3. Shift+Cmd+Z');

    // the window resized by its grip
    const grip = await page.evaluate(() => centreOf(slides.resizer));
    await drag(page, grip, [grip[0] + 80, grip[1] + 50]);
    await say('4. the window resized by its grip');
    await chord(page, false);
    await say('5. Cmd+Z right after');
    await chord(page, true);
    await say('6. Shift+Cmd+Z');

    // a click on the bare desktop, then Cmd+Z: the desktop is the subject
    await click(page, [1300, 700]);
    await say('7. a click on the bare desktop');
    await chord(page, false);
    await say('8. Cmd+Z');
    await chord(page, false);
    await say('9. Cmd+Z');
    await chord(page, true); await chord(page, true);
    await say('10. Shift+Cmd+Z twice');

    // an icon dragged
    const ic = await page.evaluate(() => centreOf(icon));
    await drag(page, ic, [1250, 420]);
    await say('11. a desktop icon dragged');
    await chord(page, false);
    await say('12. Cmd+Z right after');
    await chord(page, true);
    await say('13. Shift+Cmd+Z');

    // the loose rectangle dragged on the desktop
    const r = await page.evaluate(() => centreOf(world.children.map((c) => c._dropPolicyProxy()).filter((c) => c instanceof RectangleWdgt)[0]));
    await drag(page, r, [r[0] + 30, r[1] + 190]);
    await say('14. the loose rectangle dragged on the desktop');
    await chord(page, false);
    await say('15. Cmd+Z right after');
    await chord(page, false);
    await say('16. Cmd+Z');
    await chord(page, false);
    await say('17. Cmd+Z');
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });

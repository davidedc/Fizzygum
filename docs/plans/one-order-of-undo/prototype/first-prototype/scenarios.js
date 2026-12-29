'use strict';
// WHAT AN UNDO TAKES, in the scenarios the unification survey's §1 leaves open. No source change: a built page driven
// by the real mouse and keys.
//   node .scratch/one-history/scenarios.js <mode> [baseline|plant] [shots]
// modes:
//   typed    a text box on a slide: typed in, moved, typed in again; then the undo keys, the box selected
//   typed-page   the same, the keys pressed after a click on the bare page
//   left     a rectangle moved within a page, then dragged out to the desktop; the keys right after, then from the page
//   nested   a plain panel on a page: a rectangle made in it, then the panel dragged; the keys right after
//   copy     a text typed in, then copied: what the copy can undo
// `plant` injects one-order-plant.js (the prototype) into the page first.
const { path, launch, protoPage, frames, drag, click, chord, shot } = require('./lib.js');
const MODE = process.argv[2] || 'typed';
const PLANT = process.argv[3] === 'plant';
const SHOTS = process.argv.includes('shots');
const OPTS = {};
for (const a of process.argv.slice(4)) { if (a.includes('=')) { const [k, v] = a.split('='); OPTS[k] = v === 'true' ? true : v === 'false' ? false : v; } }
const OUT = path.join(__dirname, 'out');
const TAG = MODE + '-' + (PLANT ? 'plant' + (OPTS.reach === 'page' ? '-page' : '') : 'today');

(async () => {
  console.log('MODE: ' + MODE + (PLANT ? ' (with the plant)' : ' (today\'s build)'));
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: PLANT });
    await page.evaluate((opts) => {
      if (window.OneOrder) Object.assign(OneOrder.opts, opts);
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(240, 160));
      window.pg = slides.workpiece();
      window.name_ = (w) => {
        if (!w) return 'nothing';
        if (w === world) return 'the desktop';
        if (w === window.pg) return 'the page';
        for (const k of ['T', 'R1', 'R2', 'P', 'C']) if (window[k] === w) return k;
        return w.constructor.name;
      };
      window.where = (w) => {
        const fig = w._enclosingIslandFigure();
        const holder = w._parentThroughIslands();
        if (!holder) return 'nowhere';
        if (world.binContents().some((b) => b === w || b === fig)) return 'in the bin';
        return 'on ' + name_(holder) + ' at ' + fig.position().subtract(holder.position()).toString();
      };
      window.state = (label, what) => {
        const subject = world.undoSubject();
        let line = label + '\n     focus=' + name_(world.editorFocusWdgt) + (world.caret ? ' (caret live in ' + name_(world.caret.target) + ')' : '')
          + ' | the keys act on: ' + (subject ? (subject.describe ? subject.describe() : name_(subject)) + ' canUndo=' + subject.canUndo() + ' canRedo=' + subject.canRedo() : 'nothing');
        for (const k of what) {
          const w = window[k];
          if (!w) continue;
          line += '\n     ' + k + ': ' + (w.destroyed ? 'destroyed' : where(w)) + (typeof w.text === 'string' ? ' text=' + JSON.stringify(w.text) : '')
            + (w.canUndo ? ' (own canUndo=' + w.canUndo() + ' canRedo=' + w.canRedo() + ')' : '');
        }
        if (window.OneOrder) line += '\n     plant log: ' + JSON.stringify(OneOrder.log.splice(0));
        return line;
      };
      window.cellCentre = (cn) => { const c = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w))[0]; const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.screenOf = (w, dx, dy) => { const p = w.localPointToScreen(w.center().add(new Point(dx || 0, dy || 0))); return [Math.round(p.x), Math.round(p.y)]; };
      window.cornerOf = (w, dx, dy) => { const p = w.localPointToScreen(w.position().add(new Point(dx || 0, dy || 0))); return [Math.round(p.x), Math.round(p.y)]; };
      window.onPage = (fx, fy) => { const p = pg.localPointToScreen(pg.position().add(new Point(Math.round(pg.width() * fx), Math.round(pg.height() * fy)))); return [Math.round(p.x), Math.round(p.y)]; };
    }, OPTS);
    await frames(page, 8);
    let WHAT = [];
    let n = 0;
    const say = async (label) => {
      console.log(await page.evaluate((l, w) => state(l, w), (n) + '. ' + label, WHAT));
      if (SHOTS) { await frames(page, 3); await page.screenshot({ path: path.join(OUT, TAG + '-' + String(n).padStart(2, '0') + '.png'), clip: { x: 220, y: 100, width: 1100, height: 620 } }); }
      n++;
    };
    const ev = (fn) => page.evaluate(fn);
    const type = async (text) => { await page.keyboard.type(text, { delay: 20 }); await frames(page, 4); };

    if (MODE === 'typed' || MODE === 'typed-page') {
      WHAT = ['T'];
      await ev(() => {
        window.T = TextWdgt.textBox('Title', { fontSize: 36, color: Color.BLACK });
        pg.embed(T, { at: pg.position().add(new Point(60, 60)) });
        T.setExtent(new Point(250, 56));
        // a point just past the text's last letter, on its first line: a click there puts the caret at its end
        window.endOf = (w) => { const p = w.localPointToScreen(w.position().add(new Point(w.width() - 4, 20))); return [Math.round(p.x), Math.round(p.y)]; };
      });
      await frames(page, 6);
      await say('a text box T stands on the page, put there by a program (no step)');
      const typeAtEnd = async (letters) => {
        await click(page, await ev(() => endOf(T)));
        if (!(await ev(() => !!world.caret))) { await click(page, await ev(() => endOf(T))); }
        await ev(() => { world.caret.goToEndOfText ? 0 : 0; });
        await page.keyboard.down('Meta'); await page.keyboard.press('ArrowDown'); await page.keyboard.up('Meta'); await frames(page, 2);
        await type(letters);
      };
      await typeAtEnd(' A');
      await say('T clicked and " A" typed at its end');
      await page.keyboard.press('Escape'); await frames(page, 4);
      await say('Escape ends the edit; T stays selected');
      await drag(page, await ev(() => cornerOf(T, 6, 6)), await ev(() => onPage(0.5, 0.6)));
      await say('T dragged to another place on the page');
      await typeAtEnd('B');
      await say('T clicked and "B" typed at its end');
      if (MODE === 'typed') {
        await page.keyboard.press('Escape'); await frames(page, 4);
        await say('Escape ends the edit; T stays selected');
      } else {
        await click(page, await ev(() => onPage(0.9, 0.9)));
        await say('a click on the bare page ends the edit');
      }
      for (let i = 1; i <= 5; i++) { await chord(page, false); await say('Cmd+Z (' + i + ')'); }
      for (let i = 1; i <= 5; i++) { await chord(page, true); await say('Shift+Cmd+Z (' + i + ')'); }
    } else if (MODE === 'left') {
      WHAT = ['R1', 'R2'];
      await ev(() => {
        window.R1 = new RectangleWdgt(new Point(120, 80), Color.create(200, 120, 120));
        window.R2 = new RectangleWdgt(new Point(120, 80), Color.create(120, 120, 200));
        pg.embed(R1, { at: pg.position().add(new Point(60, 60)) });
        pg.embed(R2, { at: pg.position().add(new Point(300, 200)) });
      });
      await frames(page, 6);
      await say('R1 (red) and R2 (blue) stand on the page, put there by a program (no step)');
      await drag(page, await ev(() => screenOf(R2)), await ev(() => onPage(0.75, 0.75)));
      await say('R2 dragged within the page');
      await drag(page, await ev(() => screenOf(R1)), [1150, 300]);
      await say('R1 dragged out of the page onto the desktop');
      await chord(page, false); await say('Cmd+Z right after');
      await chord(page, true); await say('Shift+Cmd+Z');
      await click(page, await ev(() => onPage(0.9, 0.1)));
      await say('a click on the bare page');
      await chord(page, false); await say('Cmd+Z');
      await chord(page, false); await say('Cmd+Z');
      await chord(page, true); await say('Shift+Cmd+Z');
      await chord(page, true); await say('Shift+Cmd+Z');
    } else if (MODE === 'nested') {
      WHAT = ['P', 'R1'];
      await ev(() => {
        window.P = new PanelWdgt();
        P.rawSetExtent ? 0 : 0;
        pg.embed(P, { at: pg.position().add(new Point(40, 40)) });
        P.setExtent(new Point(260, 180));
        P.setColor(Color.create(214, 226, 240));
      });
      await frames(page, 6);
      await say('a plain panel P stands on the page, put there by a program (no step); P takes marks: ' + (await ev(() => P.takesMarks())));
      await drag(page, await ev(() => cellCentre('RectangleWdgt')), await ev(() => screenOf(P)));
      await ev(() => { window.R1 = P.children.filter((c) => c._dropPolicyProxy() instanceof RectangleWdgt).map((c) => c._dropPolicyProxy())[0]; });
      await say('a rectangle R1 dragged out of the toolbar into P');
      await drag(page, await ev(() => cornerOf(P, 8, 8)), await ev(() => onPage(0.55, 0.55)));
      await say('P dragged by its bare corner to another place on the page');
      await chord(page, false); await say('Cmd+Z right after');
      await chord(page, false); await say('Cmd+Z');
      await chord(page, true); await say('Shift+Cmd+Z');
      await chord(page, true); await say('Shift+Cmd+Z');
    } else if (MODE === 'doc' || MODE === 'bin') {
      // a widget carried off a page into a holder that keeps no steps: a document's flow (doc), the bin (bin)
      WHAT = ['R1', 'R2'];
      await page.evaluate((mode) => {
        window.R1 = new RectangleWdgt(new Point(120, 80), Color.create(200, 120, 120));
        window.R2 = new RectangleWdgt(new Point(120, 80), Color.create(120, 120, 200));
        pg.embed(R1, { at: pg.position().add(new Point(60, 60)) });
        pg.embed(R2, { at: pg.position().add(new Point(300, 200)) });
        window.binPoint = () => { const b = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof BinOpenerWdgt)[0]; if (!b) return null; const p = b.localPointToScreen(b.center()); return [Math.round(p.x), Math.round(p.y)]; };
        if (mode === 'doc') {
          window.docs = world.openFrameWith(new DocumentWdgt, new Point(330, 420), new Point(970, 140));
          window.flow = docs.contents.contents;
          window.flowPoint = () => { const p = flow.localPointToScreen(flow.position().add(new Point(120, 60))); return [Math.round(p.x), Math.round(p.y)]; };
          const before = window.where;
          window.where = (w) => (flow.children.indexOf(w._enclosingIslandFigure()) >= 0 || flow.isAncestorOf(w)) ? 'in the document\'s flow (child ' + flow.children.indexOf(w._enclosingIslandFigure()) + ')' : before(w);
        }
      }, MODE);
      await frames(page, 8);
      if (MODE === 'doc') {
        await say('R1 (red) and R2 (blue) stand on the page; a document window stands beside it');
        await drag(page, await ev(() => screenOf(R1)), await ev(() => flowPoint()), { holdFrames: 30 });
        await say('R1 dragged off the page into the document\'s flow');
        await chord(page, false); await say('Cmd+Z right after');
        await click(page, await ev(() => onPage(0.9, 0.1)));
        await say('a click on the bare page');
        await chord(page, false); await say('Cmd+Z');
        await chord(page, true); await say('Shift+Cmd+Z');
        await chord(page, false); await say('Cmd+Z');
      } else {
        await say('R1 (red) and R2 (blue) stand on the page');
        const bin = await ev(() => binPoint());
        console.log('   the bin\'s icon at ' + JSON.stringify(bin));
        await drag(page, await ev(() => screenOf(R2)), bin, { holdFrames: 30 });
        await say('R2 dragged off the page onto the bin\'s icon');
        await chord(page, false); await say('Cmd+Z right after');
        await chord(page, true); await say('Shift+Cmd+Z');
        await chord(page, false); await say('Cmd+Z');
      }
    } else if (MODE === 'two') {
      // IS THE REACH ONE WINDOW: two Slides windows and the desktop, each holding a move of its own; the keys pressed
      // many times in the first window. Then a widget carried out of the first window, and the keys pressed again.
      WHAT = ['R1', 'R2', 'C'];
      await ev(() => {
        window.slides2 = world.openFrameWith(new SlideWdgt, new Point(400, 360), new Point(960, 120));
        window.pg2 = slides2.workpiece();
        const before = window.name_;
        window.name_ = (w) => w === window.pg2 ? 'the second window\'s page' : before(w);
        window.R1 = new RectangleWdgt(new Point(100, 70), Color.create(200, 120, 120));
        window.R2 = new RectangleWdgt(new Point(80, 60), Color.create(120, 120, 200));
        window.C = new RectangleWdgt(new Point(80, 60), Color.create(120, 180, 120));
        pg.embed(R1, { at: pg.position().add(new Point(60, 60)) });
        pg2.embed(R2, { at: pg2.position().add(new Point(30, 30)) });
        world.embed(C, { at: new Point(980, 600) });
      });
      await frames(page, 8);
      await say('R1 stands in the first window, R2 in the second, C on the desktop (each put there by a program)');
      const by = async (w, dx, dy) => { const from = await page.evaluate((k) => screenOf(window[k]), w); await drag(page, from, [from[0] + dx, from[1] + dy]); };
      await by('R1', 200, 150); await by('R2', 120, 100); await by('C', 160, 60);
      await say('each dragged within its own surface: R1, then R2, then C (the newest)');
      await click(page, await ev(() => onPage(0.9, 0.1)));
      await say('a click on the bare page of the first window');
      for (let i = 1; i <= 4; i++) { await chord(page, false); await say('Cmd+Z (' + i + ') in the first window'); }
      await chord(page, true); await say('Shift+Cmd+Z');
      await drag(page, await ev(() => screenOf(R1)), [1150, 720], { holdFrames: 20 });
      await say('R1 carried out of the first window onto the desktop');
      for (let i = 1; i <= 4; i++) { await chord(page, false); await say('Cmd+Z (' + i + ') right after, nothing clicked'); }
    } else if (MODE === 'copy') {
      WHAT = ['T', 'C'];
      await ev(() => {
        window.T = TextWdgt.textBox('start', { fontSize: 28, color: Color.BLACK });
        pg.embed(T, { at: pg.position().add(new Point(60, 60)) });
      });
      await frames(page, 6);
      await click(page, await ev(() => screenOf(T)));
      if (!(await ev(() => !!world.caret))) { await click(page, await ev(() => screenOf(T))); }
      await page.keyboard.press('End'); await frames(page, 2);
      await type(' one');
      await click(page, await ev(() => onPage(0.9, 0.9)));
      await say('T typed in (" one"), its edit ended');
      await ev(() => { window.C = T.fullCopy(); pg.embed(C, { at: pg.position().add(new Point(60, 260)) }); });
      await frames(page, 6);
      await say('C is a copy of T, put on the page by a program');
      await drag(page, await ev(() => cornerOf(C, 6, 6)), await ev(() => { const c = cornerOf(C, 6, 6); return [c[0] + 0, c[1] + 0]; }));
      await say('a press and release on C');
      await ev(() => { try { C.undo(); } catch (e) { window.lastError = String(e); } });
      await frames(page, 4);
      await say('C.undo() by a program');
      // the same text through a save and a load (Widget.serialize, world.deserialize): does the loaded one hold steps?
      const loaded = await ev(() => {
        const before = { text: T.text, canUndo: T.canUndo() === true, states: T.undoHistory.length };
        const L = world.deserialize(T.serialize());
        const after = { text: L.text, canUndo: L.canUndo() === true, states: (L.undoHistory || []).length };
        try { L.undo(); after.textAfterUndo = L.text; } catch (e) { after.undoThrew = String(e); }
        L.destroy();
        return { before, after };
      });
      console.log('   SAVE AND LOAD: the text saved ' + JSON.stringify(loaded.before) + ' -> the text loaded ' + JSON.stringify(loaded.after));
    }
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });

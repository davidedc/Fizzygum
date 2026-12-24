'use strict';
// SCENARIOS 6: A KEPT MARK, A TEXT BOX, A WIRED WIDGET (the plan's question 7).
//   node .scratch/undo-of-moves-and-resizes/scenarios6.js [restore=whole] [key=value ...]
const { path, fs, launch, protoPage, frames, drag, click, chord, shot } = require('./proto-lib.js');
const OPTS = {};
for (const a of process.argv.slice(2)) { const [k, v] = a.split('='); OPTS[k] = v === 'true' ? true : v === 'false' ? false : v; }
const OUT = path.join(__dirname, 'out');
(async () => {
  console.log('OPTS: ' + JSON.stringify(OPTS));
  const browser = await launch();
  try {
    const { page, errors } = await protoPage(browser, { proto: true });
    await page.evaluate((opts) => {
      Object.assign(Proto.opts, opts);
      window.slides = world.openFrameWith(new SlideWdgt, new Point(700, 520), new Point(40, 60));
      window.name_ = (w) => (w ? (w === world ? 'the desktop' : w.uniqueIDString()) : 'nothing');
      window.pg = () => slides.workpiece();
      window.boxOf = (w) => { const f = w._enclosingIslandFigure(); return name_(w) + '@' + f.position().subtract(pg().position()).toString() + ' ' + f.extent().toString(); };
      window.head = (label) => { const subject = world.undoSubject(); return label + '\n   focus=' + name_(world.editorFocusWdgt) + ' | undoSubject=' + name_(subject) + ' canUndo=' + (subject ? subject.canUndo() : '-') + ' canRedo=' + (subject ? subject.canRedo() : '-'); };
      window.tail = () => '\n   log=' + JSON.stringify(Proto.log.splice(0));
      window.cellCentre = (cn) => { const c = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof GlassBoxBottomWdgt && w.glassBoxItem() && w.glassBoxItem().constructor.name === cn && slides.isAncestorOf(w))[0]; const p = c.localPointToScreen(c.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.screenOf = (w, dx, dy) => { const p = w.localPointToScreen(w.center().add(new Point(dx || 0, dy || 0))); return [Math.round(p.x), Math.round(p.y)]; };
      window.onPage = (fx, fy) => { const p = pg().position().add(new Point(Math.round(pg().width() * fx), Math.round(pg().height() * fy))); return [p.x, p.y]; };
      window.handleCentre = (target, type) => { const h = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof HandleWdgt && w.type === type && w.target === target)[0]; if (!h) return null; const p = h.localPointToScreen(h.center()); return [Math.round(p.x), Math.round(p.y)]; };
      window.pageClip = () => { const b = pg().bounds; return { x: b.left(), y: b.top(), width: b.width(), height: b.height() }; };
    }, OPTS);
    await frames(page, 8);
    const pageShot = async (name) => { await frames(page, 4); const clip = await page.evaluate(() => pageClip()); const buf = await page.screenshot({ clip }); fs.writeFileSync(path.join(OUT, name), buf); return buf; };
    const same = (a, b) => (Buffer.compare(a, b) === 0 ? 'THE SAME PIXELS' : 'DIFFERENT PIXELS');

    // ---- A. a kept mark
    await page.evaluate(() => { world.user.holdDrawingChoice('tool', 'PencilMarkWdgt'); });
    const a0 = await page.evaluate(() => onPage(0.2, 0.25)), a1 = await page.evaluate(() => onPage(0.45, 0.5));
    await drag(page, a0, a1, { steps: 10 });
    await page.evaluate(() => { world.user.holdDrawingChoice('tool', undefined); window.M = pg().children.map((c) => c._dropPolicyProxy()).filter((c) => c instanceof MarkWdgt)[0]; M.showResizeAndMoveHandlesAndLayoutAdjusters(); });
    await frames(page, 6);
    const markState = () => page.evaluate(() => boxOf(M) + ' penSizeAsMade=' + M.penSizeAsMade + ' madeBox=' + M.madeBox.toString());
    console.log(await page.evaluate(() => head('A0. a pencil mark drawn on the page, its handles shown')) + '\n   ' + await markState() + await page.evaluate(() => tail()));
    const mBefore = await pageShot('s6-A0-mark.png');
    let h = await page.evaluate(() => handleCentre(M, 'resizeBothDimensionsHandle'));
    await drag(page, h, [h[0] + 90, h[1] + 30]);
    console.log(await page.evaluate(() => head('A1. its corner handle dragged by 90, 30')) + '\n   ' + await markState() + await page.evaluate(() => tail()));
    await pageShot('s6-A1-mark-resized.png');
    await chord(page, false);
    console.log(await page.evaluate(() => head('A2. Cmd+Z')) + '\n   ' + await markState() + await page.evaluate(() => tail()));
    console.log('   the page against A0: ' + same(mBefore, await pageShot('s6-A2-mark-undone.png')));
    // moved, then a size dot (what DrawingSizeButtonWdgt.activated asks), then Cmd+Z
    await drag(page, await page.evaluate(() => screenOf(M)), await page.evaluate(() => onPage(0.6, 0.6)));
    console.log(await page.evaluate(() => head('A3. the mark dragged across the page')) + '\n   ' + await markState() + await page.evaluate(() => tail()));
    await page.evaluate(() => { M.setPenSizeAtStep(3); });
    await frames(page, 6);
    console.log(await page.evaluate(() => head('A4. a size dot: its pen at step 3 (no step is recorded)')) + '\n   ' + await markState() + await page.evaluate(() => tail()));
    await pageShot('s6-A4-mark-thicker.png');
    await chord(page, false);
    console.log(await page.evaluate(() => head('A5. Cmd+Z')) + '\n   ' + await markState() + await page.evaluate(() => tail()));
    await pageShot('s6-A5-' + (OPTS.restore || 'changed') + '.png');

    // ---- B. a text box
    await page.evaluate(() => { world.user.holdDrawingChoice('tool', 'TextMarkWdgt'); });
    await click(page, await page.evaluate(() => onPage(0.1, 0.75)));
    const textState = () => page.evaluate(() => { const t = world.collectAllChildrenBottomToTopSuchThat((w) => w instanceof TextWdgt && pg().isAncestorOf(w))[0]; window.T = t; return t ? boxOf(t) + ' boxFollowsItsLetters=' + t.boxFollowsItsLetters + ' setSize=' + t.originallySetFontSize + ' shownSize=' + t.actualFontSizeUsedInRendering() + ' text=' + JSON.stringify(t.text) : 'no text'; });
    console.log(await page.evaluate(() => head('B0. a tap with the text tool')) + '\n   ' + await textState() + await page.evaluate(() => tail()));
    await page.keyboard.type('hello there', { delay: 20 }); await frames(page, 6);
    console.log(await page.evaluate(() => head('B1. typed: its box follows its letters')) + '\n   ' + await textState() + await page.evaluate(() => tail()));
    await chord(page, false);
    console.log(await page.evaluate(() => head('B2. Cmd+Z while it is edited')) + '\n   ' + await textState() + await page.evaluate(() => tail()));
    await chord(page, true);
    await page.evaluate(() => { world.user.holdDrawingChoice('tool', undefined); });
    await page.keyboard.press('Escape'); await frames(page, 6);
    console.log(await page.evaluate(() => head('B3. Shift+Cmd+Z, then Escape: the edit has ended')) + '\n   ' + await textState() + await page.evaluate(() => tail()));
    await page.evaluate(() => { T.showResizeAndMoveHandlesAndLayoutAdjusters(); });
    await frames(page, 6);
    const tBefore = await pageShot('s6-B3-text.png');
    h = await page.evaluate(() => handleCentre(T, 'resizeBothDimensionsHandle'));
    await drag(page, h, [h[0] + 80, h[1] + 40]);
    console.log(await page.evaluate(() => head('B4. its corner handle dragged by 80, 40')) + '\n   ' + await textState() + await page.evaluate(() => tail()));
    await pageShot('s6-B4-text-resized.png');
    await chord(page, false);
    console.log(await page.evaluate(() => head('B5. Cmd+Z')) + '\n   ' + await textState() + await page.evaluate(() => tail()));
    console.log('   the page against B3: ' + same(tBefore, await pageShot('s6-B5-text-undone.png')));
    await drag(page, await page.evaluate(() => screenOf(T)), await page.evaluate(() => onPage(0.3, 0.9)));
    console.log(await page.evaluate(() => head('B6. the text box dragged')) + '\n   ' + await textState() + await page.evaluate(() => tail()));
    await chord(page, false);
    console.log(await page.evaluate(() => head('B7. Cmd+Z')) + '\n   ' + await textState() + await page.evaluate(() => tail()));

    // ---- C. a widget wired to another: a slider drives a rectangle's width
    await drag(page, await page.evaluate(() => cellCentre('RectangleWdgt')), await page.evaluate(() => onPage(0.75, 0.3)));
    await page.evaluate(() => { window.R = pg().children.map((c) => c._dropPolicyProxy()).filter((c) => c instanceof RectangleWdgt)[0]; window.S = new SliderWdgt(1, 400, 150); world.add(S); S.setBounds(new Rectangle(900, 200, 920, 420)); S.wirePinTo(R, 'width'); });
    await frames(page, 6);
    const wired = () => page.evaluate(() => boxOf(R) + ' | the slider says ' + S.value);
    console.log(await page.evaluate(() => head('C0. a rectangle made on the page, a slider on the desktop wired to its width')) + '\n   ' + await wired() + await page.evaluate(() => tail()));
    await page.evaluate(() => { S.setValue(120); }); await frames(page, 6);
    console.log(await page.evaluate(() => head('C1. the slider set to 120')) + '\n   ' + await wired() + await page.evaluate(() => tail()));
    await drag(page, await page.evaluate(() => screenOf(R)), await page.evaluate(() => onPage(0.8, 0.7)));
    console.log(await page.evaluate(() => head('C2. the rectangle dragged')) + '\n   ' + await wired() + await page.evaluate(() => tail()));
    await page.evaluate(() => { S.setValue(60); }); await frames(page, 6);
    console.log(await page.evaluate(() => head('C3. the slider set to 60 (the wire resizes it: no step)')) + '\n   ' + await wired() + await page.evaluate(() => tail()));
    await page.evaluate(() => { world.hand.focusAsAClickOn(R); }); await frames(page, 4);
    await chord(page, false);
    console.log(await page.evaluate(() => head('C4. Cmd+Z')) + '\n   ' + await wired() + await page.evaluate(() => tail()));
    await shot(page, path.join(OUT, 's6-C4-' + (OPTS.restore || 'changed') + '.png'));
    for (const e of errors.slice(0, 12)) console.log('console error: ' + e);
    console.log('errors: ' + errors.length);
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });

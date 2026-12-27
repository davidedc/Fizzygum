'use strict';
// products-fingerprint.js -- WHAT EACH CREATOR IS AND MAKES, read off a built page, as data to compare.
//
// For each of the 25 creators (16 that place a product, 9 that open a tool window) it reads, on the software-rendered
// product page (index-sw.html: every part eager, real pointer events): the button's own facts (hover words, face class and ink, the two cell flags, its menu name) and what it
// makes, in four ways a person can take it:
//   made    the recipe alone (what a drag out of the button carries: CreatorWdgt.grabbedWidgetSwitcheroo)
//   desk    a click on it standing on a bare desktop (placed beside the button)
//   slide   a click on it while a slide being edited is the topmost window (placed at the page's centre)
//   doc     a click on it while a document being edited is the topmost window (appended to the flow)
//   drag    a real press on it, a drag of 300 x 180 and a release over the bare desktop (the hand's own gesture)
// Each product is written as the tree of its widgets: class, box relative to the product's corner, colour, words.
//
//   node products-fingerprint.js --mode=classes|rows --out=/abs/file.json [--build=/abs/Fizzygum-builds/latest]
//     --mode=classes  the tree as it stands at 64c67779: a creator is `new <Leaf>CreatorButtonWdgt`
//     --mode=rows     the tree with the product tables: a creator is `new CreatorButtonWdgt <its table>, "<name>"`,
//                     its table found by ProductCatalog.tableOffering
//   A creator standing inside a product (the toolbar a tool window holds) is written by its class, which the change
//   renames: the comparison reads every `<Leaf>CreatorButtonWdgt` as `CreatorButtonWdgt`, on both sides.
//   node products-fingerprint.js --compare=/abs/a.json,/abs/b.json     prints each difference, exit 1 on any
//
// It changes nothing but the page it boots. Exit 0: written (or the two files agree); 1: they differ; 2: it measured nothing.
const fs = require('fs');
const path = require('path');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests found above ' + __dirname); })();
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const arg = (name, fallback) => { const a = process.argv.find((x) => x.startsWith('--' + name + '=')); return a ? a.slice(name.length + 3) : fallback; };

// the creator classes at 64c67779, each with the name its row takes in the product table
const CREATORS = [
  ['TextBoxCreatorButtonWdgt', 'text box'],
  ['ExternalLinkCreatorButtonWdgt', 'external link'],
  ['VideoPlayCreatorButtonWdgt', 'link to video'],
  ['CalculatingNodeCreatorButtonWdgt', 'calculating node'],
  ['ColorPaletteNodeCreatorButtonWdgt', 'color palette'],
  ['GrayscalePaletteNodeCreatorButtonWdgt', 'grayscale palette'],
  ['SliderNodeCreatorButtonWdgt', 'slider node'],
  ['EmptyWindowCreatorButtonWdgt', 'empty window'],
  ['WindowWithPanelCreatorButtonWdgt', 'panel'],
  ['ElasticWindowCreatorButtonWdgt', 'elastic panel'],
  ['ScatterPlotWithAxesCreatorButtonWdgt', 'scatter plot'],
  ['FunctionPlotWithAxesCreatorButtonWdgt', 'function plot'],
  ['BarPlotWithAxesCreatorButtonWdgt', 'bar plot'],
  ['Plot3DCreatorButtonWdgt', '3D plot'],
  ['WorldMapCreatorButtonWdgt', 'world map'],
  ['USAMapCreatorButtonWdgt', 'USA map'],
  ['TextToolbarCreatorButtonWdgt', 'text toolbar'],
  ['UsefulTextSnippetsToolbarCreatorButtonWdgt', 'text snippets'],
  ['SlidesToolbarCreatorButtonWdgt', 'slides toolbar'],
  ['SheetToolbarCreatorButtonWdgt', 'sheet toolbar'],
  ['DashboardsToolbarCreatorButtonWdgt', 'dashboards toolbar'],
  ['PlotsToolbarCreatorButtonWdgt', 'plots toolbar'],
  ['PaintToolbarCreatorButtonWdgt', 'paint toolbar'],
  ['PatchProgrammingComponentsToolbarCreatorButtonWdgt', 'patch programming toolbar'],
  ['WindowsToolbarCreatorButtonWdgt', 'windows toolbar'],
];

const compare = arg('compare');
if (compare) {
  // THE COMPARISON. Three kinds of difference are what the change IS, and are counted apart, never as a difference:
  //   menuName      a creator's menu name follows its product's name, where it followed its class's
  //   made.parent   a tool window's recipe hands the window over in no world, where it had added it to the desktop
  //                 first (the click and the drag then place it as before: `desk` and `drag` are compared)
  //   faceInk       the link to video's face is handed the toolbar's ink like every other (its picture uses none)
  // Anything else is a DIFFERENCE, exit 1.
  const [fa, fb] = compare.split(',');
  const a = JSON.parse(fs.readFileSync(fa, 'utf8')), b = JSON.parse(fs.readFileSync(fb, 'utf8'));
  const said = (v) => JSON.stringify(v).replace(/[A-Za-z0-9]+CreatorButtonWdgt/g, 'CreatorButtonWdgt');
  const expected = { menuName: [], 'made.parent': [], faceInk: [] };
  let differences = 0, facts = 0;
  for (const name of Object.keys(a.creators)) {
    const ra = a.creators[name], rb = b.creators[name];
    if (!rb) { console.log(`DIFFERENT ${name}: absent from ${path.basename(fb)}`); differences++; continue; }
    for (const k of Object.keys(ra)) {
      facts++;
      if (said(ra[k]) === said(rb[k])) continue;
      if (k === 'menuName') { expected.menuName.push(`${name}: "${ra[k]}" -> "${rb[k]}"`); continue; }
      if (k === 'faceInk' && name === 'link to video') { expected.faceInk.push(`${name}: ${ra[k]} -> ${rb[k]}`); continue; }
      if (k === 'made' && rb[k] && said(Object.assign({}, ra[k], { parent: 0 })) === said(Object.assign({}, rb[k], { parent: 0 }))) { expected['made.parent'].push(`${name}: ${ra[k].parent} -> ${rb[k].parent}`); continue; }
      differences++;
      const sa = said(ra[k]), sb = said(rb[k]);
      let i = 0; while (i < sa.length && sa[i] === sb[i]) i++;
      console.log(`DIFFERENT ${name} / ${k}:\n    ${path.basename(fa)}: …${sa.slice(Math.max(0, i - 60), i + 140)}\n    ${path.basename(fb)}: …${sb.slice(Math.max(0, i - 60), i + 140)}`);
    }
  }
  for (const name of Object.keys(b.creators)) if (!a.creators[name]) { console.log(`DIFFERENT ${name}: absent from ${path.basename(fa)}`); differences++; }
  for (const kind of Object.keys(expected)) console.log(`the change itself, ${kind} (${expected[kind].length}): ${expected[kind].join('; ')}`);
  console.log(`${Object.keys(a.creators).length} creators, ${facts} facts compared: ${differences} DIFFERENCE(S) beyond the change itself.`);
  process.exit(differences ? 1 : 0);
}

const MODE = arg('mode');
const OUT = arg('out');
const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest'));
if (['classes', 'rows'].indexOf(MODE) < 0 || !OUT) { console.error('usage: --mode=classes|rows --out=/abs/file.json [--build=…]'); process.exit(2); }
const wait = (ms) => new Promise((res) => setTimeout(res, ms));

(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  const errors = [];
  const freshPage = async () => {
    const page = await browser.newPage();
    page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
    page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 300)));
    await page.setViewport({ width: 1920, height: 880, deviceScaleFactor: 1 });
    await page.goto('file://' + path.join(BUILD, 'index-sw.html'), { waitUntil: 'load', timeout: 120000 });
    await page.waitForFunction(() => window.world && window.world.constructor && window.world.constructor.name === 'WorldWdgt' && window.world.parts, { timeout: 120000 });
    await wait(800);
    return page;
  };
  const result = { mode: MODE, build: BUILD, creators: {} };
  for (const [className, name] of CREATORS) {
    // a fresh page for each creator, so no creator reads what another left (the info document beside the windows
    // toolbar is made once per world)
    const page = await freshPage();
    const one = await page.evaluate((MODE, className, name) => {
      const make = () => (MODE === 'classes' ? new window[className]() : new CreatorButtonWdgt(ProductCatalog.tableOffering(name), name));
      window.FP = { make };
      const tree = (root) => {
        const o = root.position();
        const out = [];
        const walk = (w, depth) => {
          const line = [depth, w.constructor.name, w.left() - o.x, w.top() - o.y, w.width(), w.height()];
          if (w.color && w.color.toString) line.push('color ' + w.color.toString());
          if (typeof w.text === 'string') line.push('text ' + w.text.slice(0, 60));
          if (typeof w.labelString === 'string') line.push('label ' + w.labelString.slice(0, 60));
          if (w.isTemplate) line.push('isTemplate');
          out.push(line.join(' '));
          (w.children || []).forEach((c) => walk(c, depth + 1));
        };
        walk(root, 0);
        return out;
      };
      const fresh = (before) => world.children.filter((c) => before.indexOf(c) < 0);
      const all = (root) => { const out = []; const walk = (w) => { out.push(w); (w.children || []).forEach(walk); }; walk(root); return out; };
      // what came to stand inside `windowWdgt` since `insideBefore` was taken: each new widget whose parent was there
      // before, with where it stands in that parent, which is named
      const landedIn = (windowWdgt, insideBefore) => all(windowWdgt).filter((w) => insideBefore.indexOf(w) < 0 && insideBefore.indexOf(w.parent) >= 0)
        .map((w) => ({ into: w.parent.constructor.name, at: (w.left() - w.parent.left()) + ',' + (w.top() - w.parent.top()), isTheEditorFocus: world.editorFocusWdgt === w, tree: tree(w) }));
      const settle = () => { world.recalculateLayouts ? world.recalculateLayouts() : 0; };
      const clear = (keep) => { world.children.slice().forEach((c) => { if (keep.indexOf(c) < 0) c.fullDestroy(); }); };
      const facts = {};
      const baseline = world.children.slice();

      // the button's own facts
      const b0 = make();
      facts.toolTip = b0.toolTipMessage;
      facts.face = b0.appearance && b0.appearance.constructor.name;
      facts.faceInk = b0.appearance && b0.appearance.ownColorInsteadOfWidgetColor ? b0.appearance.ownColorInsteadOfWidgetColor.toString() : 'none';
      facts.drawsFaceInToolMarkBox = b0.drawsFaceInToolMarkBox;
      facts.actionableAsThumbnail = b0.actionableAsThumbnail;
      facts.excludedFromEditorFocusTracking = b0.excludedFromEditorFocusTracking();
      facts.grabsToParentWhenDragged = b0.grabsToParentWhenDragged();
      facts.lightsAToolCell = b0.lightsAToolCell();
      facts.menuName = b0.colloquialName();
      facts.isACreatorButton = b0 instanceof CreatorButtonWdgt;
      b0.fullDestroy();

      // made: the recipe alone, the button standing on the desktop (what a drag out of it carries)
      const b1 = make();
      world.add(b1); b1.setBounds(new Point(400, 300), new Point(40, 40));
      let before = world.children.slice();
      const made = b1.grabbedWidgetSwitcheroo();
      settle();
      facts.made = made ? { parent: made.parent ? made.parent.constructor.name : 'none', tree: tree(made) } : 'nothing';
      facts.madeAlsoOnTheDesktop = fresh(before).filter((c) => c !== made).map((c) => c.constructor.name + ' ' + c.width() + 'x' + c.height() + ' at ' + c.left() + ',' + c.top());
      if (made) made.fullDestroy();
      clear(baseline);

      // desk: a click on it, standing on a bare desktop
      const b2 = make();
      world.add(b2); b2.setBounds(new Point(400, 300), new Point(40, 40));
      before = world.children.slice();
      b2.activated(undefined, undefined, undefined, undefined, undefined, undefined, undefined, false);
      settle();
      facts.desk = fresh(before).map((c) => ({ at: c.left() + ',' + c.top(), isTheEditorFocus: world.editorFocusWdgt === c, tree: tree(c) }));
      clear(baseline);

      // slide: a click on it while a slide being edited is the topmost window
      const slide = world.openFrameWith(new SlideWdgt(), new Point(700, 520), new Point(900, 60));
      settle();
      const b3 = make();
      world.add(b3); b3.setBounds(new Point(400, 300), new Point(40, 40));
      before = world.children.slice();
      const insideBefore = all(slide);
      b3.activated(undefined, undefined, undefined, undefined, undefined, undefined, undefined, false);
      settle();
      facts.slide = { inTheWindow: landedIn(slide, insideBefore), onTheDesktop: fresh(before).map((c) => ({ at: c.left() + ',' + c.top(), tree: tree(c) })) };
      clear(baseline);

      // doc: a click on it while a document being edited is the topmost window
      const doc = world.openFrameWith(new DocumentWdgt(), new Point(500, 600), new Point(1000, 60));
      settle();
      const b4 = make();
      world.add(b4); b4.setBounds(new Point(400, 300), new Point(40, 40));
      before = world.children.slice();
      const insideDocBefore = all(doc);
      b4.activated(undefined, undefined, undefined, undefined, undefined, undefined, undefined, false);
      settle();
      facts.doc = { inTheWindow: landedIn(doc, insideDocBefore), onTheDesktop: fresh(before).map((c) => ({ at: c.left() + ',' + c.top(), tree: tree(c) })) };
      clear(baseline);
      // drag: the button stands on the bare desktop, ready for the real gesture the page is given next
      const b5 = make();
      world.add(b5); b5.setBounds(new Point(400, 300), new Point(40, 40));
      settle();
      window.FP.tree = tree; window.FP.before = world.children.slice(); window.FP.button = b5;
      return facts;
    }, MODE, className, name).catch((e) => ({ error: String(e.message).slice(0, 400) }));
    if (!one.error) {
      await wait(200);
      await page.mouse.move(420, 320); await wait(60);
      await page.mouse.down(); await wait(60);
      await page.mouse.move(470, 350, { steps: 5 }); await wait(60);
      await page.mouse.move(720, 500, { steps: 12 }); await wait(120);
      await page.mouse.up(); await wait(350);
      one.drag = await page.evaluate(() => ({
        handCarries: world.hand.children.filter((c) => !(c.isTransient)).map((c) => c.constructor.name),
        onTheDesktop: world.children.filter((c) => FP.before.indexOf(c) < 0).map((c) => ({ at: c.left() + ',' + c.top(), isTheEditorFocus: world.editorFocusWdgt === c, tree: FP.tree(c) })),
        buttonStillThere: FP.button.parent === world && FP.button.left() === 400 && FP.button.top() === 300,
      })).catch((e) => ({ error: String(e.message).slice(0, 300) }));
    }
    result.creators[name] = one;
    await page.close();
    const size = (t) => (t && t.tree ? t.tree[0].split(' ').slice(4, 6).join('x') : '-');
    console.log(`${name.padEnd(26)} ${one.error ? 'ERROR ' + one.error : `face ${one.face} | tip ${JSON.stringify(one.toolTip)} | made ${one.made === 'nothing' ? 'nothing' : one.made.tree[0].split(' ')[1] + ' ' + size(one.made) + ' (' + one.made.tree.length + ' widgets, parent ' + one.made.parent + ')'} | desk ${one.desk.length} | slide in ${one.slide.inTheWindow.map((x) => x.into + ' at ' + x.at).join('+') || 0} desk ${one.slide.onTheDesktop.length} | doc in ${one.doc.inTheWindow.map((x) => x.into + ' at ' + x.at).join('+') || 0} desk ${one.doc.onTheDesktop.length} | drag ${one.drag && one.drag.onTheDesktop ? one.drag.onTheDesktop.map((x) => x.tree[0].split(' ')[1] + ' at ' + x.at).join('+') + (one.drag.handCarries.length ? ' HAND STILL CARRIES ' + one.drag.handCarries : '') : JSON.stringify(one.drag)}`}`);
  }
  result.pageErrors = errors;
  fs.writeFileSync(OUT, JSON.stringify(result, null, 1));
  console.log('page errors: ' + (errors.length ? '\n  ' + errors.join('\n  ') : 'none'));
  console.log('written: ' + OUT);
  await browser.close();
  process.exit(Object.values(result.creators).some((c) => c.error) ? 2 : 0);
})().catch((e) => { console.error('PROBE FAILED: ' + e.message); process.exit(2); });

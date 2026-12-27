'use strict';
// two-sizes.js -- for each thing BOTH a toolbar's creator and a row of the demo menus make, stands the two side by side on
// the desktop of the built product page (index-sw.html: every part in) and writes one picture of the pair, with each one's
// class and extent and where the menu's landed. It changes no source: each is made by its own way of the tree it runs on.
//   node two-sizes.js --mode=classes|rows --out=/abs/dir [--build=/abs/Fizzygum-builds/latest]
//     --mode=classes  the tree as it stands at 64c67779: the menu's by its own method (createSimpleLinkWdgt, ...), the
//                     creator's by `new <Leaf>CreatorButtonWdgt`
//     --mode=rows     the tree with the plan's U3: the menu's by DemoMenus.createProduct with the product's name, the
//                     creator's by its row (ProductCatalog)
//   The last two pairs are the icon gallery's maps, which are NOT the creators' products and which no unit changes: they
//   are here so that the difference is seen, in both modes.
// A measurement, not a gate: exit 0 unless the page did not boot.
const path = require('path'); const fs = require('fs');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests above ' + __dirname); })();
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const OUT = arg('out'); const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest')); const MODE = arg('mode', '');
if (!OUT || !/^(classes|rows)$/.test(MODE)) { console.error('usage: --mode=classes|rows --out=/abs/dir [--build=…]'); process.exit(2); }
fs.mkdirSync(OUT, { recursive: true });
const wait = (ms) => new Promise((res) => setTimeout(res, ms));
// [what, the demo menu's method at 64c67779, the creator class at 64c67779, the product's name, a row of the demo menus that U3 re-points]
const PAIRS = [
  ['link', 'createSimpleLinkWdgt', 'ExternalLinkCreatorButtonWdgt', 'external link', true],
  ['video-link', 'createSimpleVideoLinkWdgt', 'VideoPlayCreatorButtonWdgt', 'link to video', true],
  ['calculating-node', 'createCalculatingPatchNode', 'CalculatingNodeCreatorButtonWdgt', 'calculating node', true],
  ['empty-window', 'createEmptyWindow', 'EmptyWindowCreatorButtonWdgt', 'empty window', true],
  ['slider', 'createSliderWithSmallestValueAtBottomEnd', 'SliderNodeCreatorButtonWdgt', 'slider node', true],
  ['world-map', 'createWorldMapIconWdgt', 'WorldMapCreatorButtonWdgt', 'world map', false],
  ['usa-map', 'createUSAMapIconWdgt', 'USAMapCreatorButtonWdgt', 'USA map', false],
];
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  const errors = []; const report = {};
  for (const [what, menuMethod, creatorClass, productName, aRowU3Repoints] of PAIRS) {
    const page = await browser.newPage();
    page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
    page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 300)));
    await page.setViewport({ width: 1920, height: 880, deviceScaleFactor: 1 });
    await page.goto('file://' + path.join(BUILD, 'index-sw.html'), { waitUntil: 'load', timeout: 120000 });
    await page.waitForFunction(() => window.world && window.world.constructor && window.world.constructor.name === 'WorldWdgt' && window.world.parts && window.demoMenus, { timeout: 120000 });
    await wait(800);
    await page.mouse.move(700, 500);
    await wait(200);
    const facts = await page.evaluate((menuMethod, creatorClass, productName, aRowU3Repoints, MODE) => {
      world.children.slice().forEach((c) => c.fullDestroy());
      const before = world.children.slice();
      const hand = world.hand.position();
      if (MODE === 'rows' && aRowU3Repoints) demoMenus.createProduct(undefined, undefined, productName); else demoMenus[menuMethod]();
      // the demo menu's lands in the hand (world.create) or on the desktop (openFrameWith, add): find it either way
      let fromMenu = world.hand.children[0] || world.children.filter((c) => before.indexOf(c) < 0)[0];
      const where = world.hand.children[0] ? 'in the hand' : 'on the desktop, its corner ' + (fromMenu.left() - hand.x) + ',' + (fromMenu.top() - hand.y) + ' from the pointer';
      world.add(fromMenu); fromMenu.moveTo(new Point(40, 60));
      const fromCreator = MODE === 'rows' ? ProductCatalog.make(ProductCatalog.tableOffering(productName), productName) : new window[creatorClass]()._createWidgetToBeHandled();
      world.add(fromCreator); fromCreator.moveTo(new Point(40 + fromMenu.width() + 60, 60));
      const say = (w) => ({ class: w.constructor.name, inside: w.contents ? w.contents.constructor.name : undefined, extent: w.width() + ' x ' + w.height(), color: w.color && w.color.toString ? w.color.toString() : undefined });
      return { menu: say(fromMenu), menuLands: where, creator: say(fromCreator), clip: { x: 20, y: 40, width: fromMenu.width() + fromCreator.width() + 100, height: Math.max(fromMenu.height(), fromCreator.height()) + 40 } };
    }, menuMethod, creatorClass, productName, aRowU3Repoints, MODE);
    await wait(900);
    await page.mouse.move(1900, 870);
    await wait(300);
    await page.screenshot({ path: path.join(OUT, what + '.png'), clip: facts.clip });
    report[what] = facts;
    const same = facts.menu.class === facts.creator.class && facts.menu.extent === facts.creator.extent;
    console.log(what.padEnd(18), 'demo menu:', facts.menu.class + (facts.menu.inside ? ' of ' + facts.menu.inside : ''), facts.menu.extent, facts.menu.color || '', '(' + facts.menuLands + ')', '| creator:', facts.creator.class + (facts.creator.inside ? ' of ' + facts.creator.inside : ''), facts.creator.extent, facts.creator.color || '', '|', same ? 'THE SAME THING AT THE SAME SIZE' : 'DIFFERENT');
    await page.close();
  }
  await browser.close();
  fs.writeFileSync(path.join(OUT, 'two-sizes.json'), JSON.stringify(report, null, 1));
  console.log('page errors:', errors.length ? errors.join(' | ') : 'none');
})().catch((e) => { console.error('PROBE FAILED', e); process.exit(1); });

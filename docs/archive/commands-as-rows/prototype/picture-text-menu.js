'use strict';
// A PICTURE OF A TEXT'S OWN MENU on a build, for the owner's review page: a Docs Maker's paragraph, its menu
// opened as a person's right-click opens it in developer mode, pinned nowhere, photographed whole (the menu is
// made tall enough to show every row), and the Fonts menu its font row opens beside it.
//   node picture-text-menu.js --build=/abs/Fizzygum-builds/latest --out=/abs/file.png [--dpr=2] [--subject=paragraph|text]
// --subject=paragraph (default): a Docs Maker's paragraph; --subject=text: a text box standing on the desktop, whose
// menu also has the rows a paragraph's leaves out (the vertical alignments, the two fitting rows). The picture is
// cut to the menu's TEXT rows (from "Edit…" down) and the Fonts menu.
// A picture for a person, not a gate: exit 0 when the file is written, 2 when the page did not start.
const path = require('path'), fs = require('fs');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests above ' + __dirname); })();
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest')), OUT = arg('out'), DPR = Number(arg('dpr', 2)), SUBJECT = arg('subject', 'paragraph');
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  const page = await browser.newPage();
  await page.setViewport({ width: 1400, height: 1900, deviceScaleFactor: DPR });
  await page.goto('file://' + path.join(BUILD, 'index.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) { console.log(notStartedLine(boot)); await browser.close(); process.exit(2); }
  const box = await page.evaluate(async (SUBJECT) => {
    const frame = () => new Promise((res) => requestAnimationFrame(() => requestAnimationFrame(res)));
    await world.parts.ensureAllLoaded(['authoring']);
    let para;
    if (SUBJECT === 'text') {
      para = new TextWdgt('a text box'); world.add(para); para.moveTo(new Point(900, 60)); para.setExtent(new Point(200, 60));
    } else {
      const docs = world.openFrameWith(new DocumentWdgt(), new Point(360, 200), new Point(900, 40));
      await frame();
      para = docs.contents.contents.children.filter((c) => c instanceof SimpleTextWdgt)[0];
    }
    world.isDevMode = true;
    // the paragraph's OWN menu: what the hierarchy menu's row for it opens in developer mode
    const menu = para.buildWidgetContextMenu();
    menu.popUp(new Point(40, 20), world);
    await frame();
    // tall enough for every row: the menu's rows scroll in a short world
    const rows = menu.rowsPanel.children.filter((c) => c instanceof MenuItemWdgt);
    const fontRow = rows.find((r) => /^(Font|Change font)$/.test(r.labelString));
    fontRow.target[fontRow.action].call(fontRow.target, fontRow, fontRow.subjectOfAction, fontRow.argumentToAction1, fontRow.argumentToAction2);
    await frame();
    const fonts = world.children.filter((c) => c instanceof MenuWdgt && c !== menu).pop();
    if (fonts) fonts.moveTo(new Point(menu.right() + 30, menu.top()));
    await frame(); await frame();
    const firstTextRow = rows.find((r) => r.labelString === 'Edit…') || rows[0];
    if (fonts) fonts.moveTo(new Point(menu.right() + 30, firstTextRow.screenBounds().top()));
    await frame(); await frame();
    const top = firstTextRow.screenBounds().top() - 6;
    const bottom = Math.max(menu.fullBounds().bottom(), fonts ? fonts.fullBounds().bottom() : 0) + 8;
    const right = (fonts ? fonts.fullBounds().right() : menu.fullBounds().right()) + 8;
    return { x: menu.left() - 8, y: top, width: right - menu.left() + 8, height: bottom - top, labels: rows.map((r) => r.labelString), scrolls: menu.rowsPanel.height() > menu.rowsViewport.height() };
  }, SUBJECT);
  await page.screenshot({ path: OUT, clip: { x: Math.max(0, box.x), y: Math.max(0, box.y), width: box.width, height: box.height } });
  console.log('rows: ' + box.labels.join(' | '));
  if (box.scrolls) console.log('NOTE: the menu scrolls in this viewport: its last rows are not in the picture');
  console.log('written: ' + OUT + ' (' + box.width + 'x' + box.height + ' at dpr ' + DPR + ')');
  await browser.close();
})().catch((e) => { console.log('PICTURE FAILED: ' + e.message); process.exit(2); });

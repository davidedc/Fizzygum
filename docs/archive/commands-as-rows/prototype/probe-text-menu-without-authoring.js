'use strict';
// A TEXT'S MENU ON A TREE WHOSE AUTHORING PART IS NOT IN THE PAGE (production: lazy; the appliance: absent). From
// unit 2 on, a text's menu builds its rows of the text commands from the command tables. The table of the text
// commands is core's (CoreCommands) and the catalog asks for the authoring part's behind an existence test, so
// the menu must build and act with no AuthoringCommands in the page, and fetch nothing.
//   node probe-text-menu-without-authoring.js --build=/abs/Fizzygum-builds/latest
// Prints what it found; exit 0 when every line reads as expected, 1 otherwise, 2 when the page did not start.
const path = require('path'), fs = require('fs');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests above ' + __dirname); })();
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest'));
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  const page = await browser.newPage(); const errors = [];
  page.on('pageerror', (e) => errors.push('pageerror: ' + String(e.message).slice(0, 300)));
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });
  await page.setViewport({ width: 1920, height: 880, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(BUILD, 'index.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) { console.log(notStartedLine(boot)); await browser.close(); process.exit(2); }
  console.log('the build: ' + BUILD);
  // WHICH TREE THIS IS, read off the tree and the page (never off a flag of this probe)
  const tree = await page.evaluate(() => ({ preCompiled: window.preCompiled === true, sources: (typeof BUILDFLAG_SOURCES === 'undefined') ? null : BUILDFLAG_SOURCES }));
  console.log('the tree: booted from the pre-compiled image = ' + tree.preCompiled + '; sources = ' + JSON.stringify(tree.sources) + '; ships a harness page = ' + fs.existsSync(path.join(BUILD, 'worldWithSystemTestHarness.html')));
  const found = await page.evaluate(() => {
    const out = [];
    const say = (what, expected, got) => out.push({ what, expected: String(expected), got: String(got) });
    say('the authoring part\'s command table is in the page', 'undefined', typeof AuthoringCommands);
    say('the catalog and core\'s table are', 'function,function', [typeof CommandCatalog, typeof CoreCommands].join());
    const text = new StringWdgt('hello'); world.add(text); text.moveTo(new Point(300, 300));
    world.isDevMode = true;
    const menu = text.buildWidgetContextMenu();
    const rowsOf = (m) => m.rowsPanel.children.filter((c) => c instanceof MenuItemWdgt);
    const row = (m, label) => rowsOf(m).find((r) => r.labelString === label);
    const fire = (r) => r.target[r.action].call(r.target, r, r.subjectOfAction, r.argumentToAction1, r.argumentToAction2);
    const labels = rowsOf(menu).map((r) => r.labelString);
    const commandLabels = labels.filter((l) => /^(Font|Change font|Bold|Italic|.{0,2}Align (left|center|right))$/.test(l));
    say('the menu has the six rows of the text commands', 6, commandLabels.length + (commandLabels.length === 6 ? '' : ' (' + commandLabels.join(' | ') + ')'));
    const bold = row(menu, 'Bold'), italic = row(menu, 'Italic'), right = rowsOf(menu).find((r) => /Align right$/.test(r.labelString));
    fire(bold); say('the Bold row bolds the text, and ticks', 'true,true', [text.isBold === true, bold.rowReflection.holds()].join());
    fire(bold); say('... and a second press takes it back', 'false,false', [text.isBold === true, bold.rowReflection.holds()].join());
    fire(italic); say('the Italic row slants it, and ticks', 'true,true', [text.isItalic === true, italic.rowReflection.holds()].join());
    fire(right); say('the Align right row aligns it right, and ticks', 'true,true', [text.horizontalAlignment === AlignmentSpecHorizontal.RIGHT, right.rowReflection.holds()].join());
    const before = new Set(world.children);
    fire(rowsOf(menu).find((r) => /^(Font|Change font)$/.test(r.labelString)));
    const fonts = world.children.filter((c) => !before.has(c) && c instanceof MenuWdgt)[0];
    say('the font row opens a menu of the nine fonts', 9, fonts ? rowsOf(fonts).length : 'no menu');
    if (fonts) {
      fire(row(fonts, 'Georgia'));
      say('its Georgia row sets the font, and ticks', 'true,true', [text.fontName === StringWdgt.prototype.georgiaFontStack, row(fonts, 'Georgia').rowReflection.holds()].join());
      fonts.fullDestroy();
    }
    say('nothing fetched the authoring part', 'undefined', typeof AuthoringCommands);
    menu.fullDestroy(); text.fullDestroy();
    return out;
  });
  let bad = 0;
  for (const f of found) { const ok = f.expected === f.got; if (!ok) bad++; console.log((ok ? 'ok   ' : 'WRONG') + ' ' + f.what + ': ' + f.got + (ok ? '' : ' (expected ' + f.expected + ')')); }
  console.log('errors: ' + (errors.length ? errors.slice(0, 4).join(' | ') : 'none'));
  await browser.close();
  process.exit(bad || errors.length ? 1 : 0);
})().catch((e) => { console.log('PROBE FAILED: ' + e.message); process.exit(2); });

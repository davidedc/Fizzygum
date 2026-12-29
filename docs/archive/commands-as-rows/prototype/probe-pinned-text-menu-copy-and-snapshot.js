'use strict';
// A PINNED TEXT MENU, COPIED AND SAVED. From unit 2 on, a text menu's rows of the text commands dispatch to a CLASS
// (CommandCatalog) with the text as an argument, and their ticks read a class too. A pinned menu is a widget a
// person can duplicate and a world file can hold, so this asks, on the all-eager SWCanvas page:
//   1. a pinned menu's COPY has rows that still act on the text and tick with it;
//   2. a world snapshot holding the pinned menu and its pinned Fonts menu loads back, and the restored menus'
//      rows act on the restored text and tick with it.
//   node probe-pinned-text-menu-copy-and-snapshot.js --build=/abs/Fizzygum-builds/latest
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
  await page.setViewport({ width: 1920, height: 1400, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(BUILD, 'index-sw.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) { console.log(notStartedLine(boot)); await browser.close(); process.exit(2); }
  console.log('the build: ' + BUILD);
  const found = await page.evaluate(async () => {
    const out = [];
    const say = (what, expected, got) => out.push({ what, expected: String(expected), got: String(got) });
    const frame = () => new Promise((res) => requestAnimationFrame(() => requestAnimationFrame(res)));
    const rowsOf = (m) => m.rowsPanel.children.filter((c) => c instanceof MenuItemWdgt);
    const row = (m, rx) => rowsOf(m).find((r) => rx.test(r.labelString));
    const fire = (r) => r.target[r.action].call(r.target, r, r.subjectOfAction, r.argumentToAction1, r.argumentToAction2);
    const pinnedMenus = () => world.children.filter((c) => c instanceof MenuWdgt);
    world.isDevMode = true;
    const text = new TextWdgt('a text box'); world.add(text); text.moveTo(new Point(1200, 80)); text.setExtent(new Point(220, 60));
    const menu = text.buildWidgetContextMenu(); menu.popUp(new Point(40, 20), world); await frame();
    menu.pinPopUp();
    fire(row(menu, /^(Font|Change font)$/)); await frame();
    const fonts = pinnedMenus().find((m) => m !== menu);
    fonts.pinPopUp(); fonts.moveTo(new Point(420, 20)); await frame();
    say('two pinned menus stand: the text\'s own and its Fonts', 2, pinnedMenus().length);

    // 1. a COPY of each pinned menu
    const copy = menu.fullCopy(); world.add(copy); copy.moveTo(new Point(700, 20));
    const fontsCopy = fonts.fullCopy(); world.add(fontsCopy); fontsCopy.moveTo(new Point(1020, 20)); await frame();
    fire(row(copy, /^Bold$/)); await frame();
    say('the copy\'s Bold row bolds the text; both menus\' Bold rows tick', 'true,true,true', [text.isBold === true, row(copy, /^Bold$/).rowReflection.holds(), row(menu, /^Bold$/).rowReflection.holds()].join());
    fire(row(copy, /Align right$/)); await frame();
    say('the copy\'s Align right row aligns it right; both tick', 'true,true,true', [text.horizontalAlignment === AlignmentSpecHorizontal.RIGHT, row(copy, /Align right$/).rowReflection.holds(), row(menu, /Align right$/).rowReflection.holds()].join());
    fire(row(fontsCopy, /^Georgia$/)); await frame();
    say('the Fonts copy\'s Georgia row sets the font; both tick', 'true,true,true', [text.fontName === StringWdgt.prototype.georgiaFontStack, row(fontsCopy, /^Georgia$/).rowReflection.holds(), row(fonts, /^Georgia$/).rowReflection.holds()].join());
    say('a copied row\'s target and its tick\'s source are the catalog itself', 'true,true', [row(copy, /^Bold$/).target === CommandCatalog, row(copy, /^Bold$/).rowReflection.source === CommandCatalog].join());
    copy.fullDestroy(); fontsCopy.fullDestroy(); await frame();

    // 2. a WORLD SNAPSHOT holding the pinned menus and the text
    const snapshot = world.serializeWorldSnapshot();
    say('the snapshot names the catalog as a class', true, /"class:CommandCatalog"/.test(snapshot));
    await world.loadWorldSnapshot(snapshot, { skipConfirm: true }); await frame();
    const text2 = world.children.find((c) => c instanceof TextWdgt && c.text === 'a text box');
    const menus2 = pinnedMenus();
    const menu2 = menus2.find((m) => row(m, /^Bold$/)), fonts2 = menus2.find((m) => row(m, /^Georgia$/));
    say('the loaded world has the text and both menus, none the old ones', 'true,true,true,true', [!!text2 && text2 !== text, !!menu2 && menu2 !== menu, !!fonts2 && fonts2 !== fonts, menus2.length === 2].join());
    if (text2 && menu2 && fonts2) {
      say('as loaded: bold, right, Georgia, each ticked', 'true,true,true', [row(menu2, /^Bold$/).rowReflection.holds(), row(menu2, /Align right$/).rowReflection.holds(), row(fonts2, /^Georgia$/).rowReflection.holds()].join());
      fire(row(menu2, /^Bold$/)); await frame();
      say('the loaded Bold row unbolds the LOADED text and loses its tick', 'false,false', [text2.isBold === true, row(menu2, /^Bold$/).rowReflection.holds()].join());
      fire(row(menu2, /^Italic$/)); await frame();
      say('the loaded Italic row slants it and ticks', 'true,true', [text2.isItalic === true, row(menu2, /^Italic$/).rowReflection.holds()].join());
      fire(row(fonts2, /^Times$/)); await frame();
      say('the loaded Fonts menu\'s Times row sets the font; Times ticked, Georgia not', 'true,true,false', [text2.fontName === StringWdgt.prototype.timesFontStack, row(fonts2, /^Times$/).rowReflection.holds(), row(fonts2, /^Georgia$/).rowReflection.holds()].join());
      fire(row(menu2, /^(Font|Change font)$/)); await frame();
      const fonts3 = pinnedMenus().find((m) => m !== menu2 && m !== fonts2);
      say('the loaded font row opens a Fonts menu of nine, Times ticked', '9,true', fonts3 ? [rowsOf(fonts3).length, row(fonts3, /^Times$/).rowReflection.holds()].join() : 'no menu');
    }
    return out;
  });
  let bad = 0;
  for (const f of found) { const ok = f.expected === f.got; if (!ok) bad++; console.log((ok ? 'ok   ' : 'WRONG') + ' ' + f.what + ': ' + f.got + (ok ? '' : ' (expected ' + f.expected + ')')); }
  console.log('errors: ' + (errors.length ? errors.slice(0, 4).join(' | ') : 'none'));
  await browser.close();
  process.exit(bad || errors.length ? 1 : 0);
})().catch((e) => { console.log('PROBE FAILED: ' + e.message); process.exit(2); });

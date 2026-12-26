'use strict';
// old-file-probe.js -- a file saved with a spreadsheet in it by the build BEFORE this plan, opened on the build
// AFTER it (the keys-to-the-focus plan, U0 and U1; ruling R8).
//   node old-file-probe.js --save=/abs/file.json     on the build as it stands: put a sheet on the desktop of the
//                                                    product page (index-sw.html), save the sheet as a widget file
//                                                    and the world as a world snapshot, write both to the file
//   node old-file-probe.js --load=/abs/file.json     on the build as it stands: open both, print what each answers
//   [--build=/abs/Fizzygum-builds/latest]            another build than this workspace's
// It reads and writes only the file named and the pages it boots. Exit 0 always: a measurement, not a gate.
// It loads the tests repository's Puppeteer and driver by path: it finds Fizzygum-tests above it, or beside a folder
// above it (so it runs from the plan's folder as it stands).
const path = require('path'), fs = require('fs');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests above this folder'); })();
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const SAVE = arg('save', ''), LOAD = arg('load', '');
const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest'));
if (!SAVE === !LOAD) { console.log('usage: node old-file-probe.js --save=/abs/file.json | --load=/abs/file.json [--build=/abs/build]'); process.exit(0); }
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  const page = await browser.newPage();
  await page.setViewport({ width: 1400, height: 800, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(BUILD, 'index-sw.html') + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  if (SAVE) {
    const saved = await page.evaluate(() => {
      const sheet = new SimpleSpreadsheetWdgt(); world.add(sheet); sheet.moveTo(new Point(300, 200));
      const names = (text) => (text.match(/keyboardReceiver/g) || []).length;
      const widgetFile = sheet.serialize(), worldFile = world.serializeWorldSnapshot();
      return { widgetFile, worldFile, widgetNames: names(widgetFile), worldNames: names(worldFile), hasSet: !!world.keyboardEventsReceivers };
    });
    fs.writeFileSync(SAVE, JSON.stringify({ widgetFile: saved.widgetFile, worldFile: saved.worldFile }));
    console.log('the world keeps a set of key receivers: ' + saved.hasSet);
    console.log('the sheet saved as a widget file names "keyboardReceiver" ' + saved.widgetNames + ' time(s)');
    console.log('the world saved as a world snapshot names "keyboardReceiver" ' + saved.worldNames + ' time(s)');
    console.log('both written to the file named');
  } else {
    const files = JSON.parse(fs.readFileSync(LOAD, 'utf8'));
    const loaded = await page.evaluate(async (files) => {
      const out = { hasSet: !!world.keyboardEventsReceivers };
      const say = (e) => 'REFUSED (' + (e && e.constructor && e.constructor.name) + '): ' + String((e && (e.message || e.reason || e.text)) || e).replace(/\n/g, ' ').slice(0, 400);
      try { const w = world.deserialize(files.widgetFile); out.widget = 'LOADED a ' + w.constructor.name; } catch (e) { out.widget = say(e); }
      try { await world.loadWorld(files.worldFile); out.world = 'LOADED'; } catch (e) { out.world = say(e); }
      out.sheets = world.desktopWidgets().filter((w) => w instanceof SimpleSpreadsheetWdgt).length;
      return out;
    }, files);
    console.log('the world keeps a set of key receivers: ' + loaded.hasSet);
    console.log('the widget file: ' + loaded.widget);
    console.log('the world snapshot: ' + loaded.world);
    console.log('sheets on the desktop after both: ' + loaded.sheets);
  }
  await browser.close();
})().catch((e) => { console.log('PROBE FAILED: ' + e.message); process.exit(0); });

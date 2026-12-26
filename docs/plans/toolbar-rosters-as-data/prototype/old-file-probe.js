'use strict';
// old-file-probe.js -- a file saved with a toolbar's creators in it by the build BEFORE this plan, opened on the build
// AFTER it; and a creator saved and opened on ONE build, on the page where every part is in and on the page where the
// maps are fetched only when asked for (the toolbar-rosters-as-data plan, U2).
//   node old-file-probe.js --save=/abs/file.json     on the build as it stands: stand a Slides toolbar in a window of its
//                                                    own on the desktop and launch a slide (its window holds a docked
//                                                    toolbar), save the toolbar's window as a widget file and the world
//                                                    as a world snapshot, write both to the file named
//   node old-file-probe.js --load=/abs/file.json     on the build as it stands: open both as a person does (the file
//                                                    opener, FileLoading.loadEnvelopeString; the world's own,
//                                                    loadWorldSnapshot), print what each answers and says
//   node old-file-probe.js --roundtrip               --save then --load on this build, and a copy of a creator
//   [--page=index.html]                              the page where parts load on demand (default index-sw.html, where
//                                                    every part is in): --save brings the authoring and maps parts in
//                                                    first; --load opens the file with neither in
//   [--build=/abs/Fizzygum-builds/latest]            another build than this workspace's
//   [--no-maps-table-key]                            the counterfactual of "a creator holds its table": before opening,
//                                                    every class key naming MapProducts in the file is rewritten to name
//                                                    AuthoringProducts, so the file names the maps part only through
//                                                    its creators' faces, as if a creator held only its product's name
//   [--no-maps-face]                                 with it: the two maps' face records are rewritten to an authoring
//                                                    face too, as if a map creator's face lived outside the maps part;
//                                                    the file then names no class of the maps part at all
// It reads and writes only the file named and the pages it boots. Exit 0 always: a measurement, not a gate.
// It loads the tests repository's Puppeteer and driver by path: it finds Fizzygum-tests above it, or beside a folder
// above it (so it runs from the plan's folder as it stands).
const path = require('path'), fs = require('fs'), os = require('os');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests found above ' + __dirname); })();
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, PRODUCT_WORLD_STANDS, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const ROUNDTRIP = process.argv.indexOf('--roundtrip') >= 0;
const SAVE = ROUNDTRIP ? path.join(os.tmpdir(), 'old-file-probe-' + process.pid + '.json') : arg('save', ''), LOAD = ROUNDTRIP ? SAVE : arg('load', '');
const PAGE = arg('page', 'index-sw.html');
const BUILD = arg('build', path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest'));
if (!SAVE && !LOAD) { console.log('usage: node old-file-probe.js --save=/abs/file.json | --load=/abs/file.json | --roundtrip [--page=index.html] [--build=/abs/build]'); process.exit(0); }
// in the page: every creator under a widget, as "<class> <its hover words>" (and its row, where it holds one), the
// creator and table classes a file's text names, and which parts are in
const PAGE_HELPERS = `
  window.creatorsUnder = (root) => { const out = []; const walk = (w) => { if (typeof CreatorButtonWdgt !== 'undefined' && w instanceof CreatorButtonWdgt) out.push(w.constructor.name + ' "' + String(w.toolTipMessage).replace(/\\n/g, ' ') + '"' + (w.productName ? ' (row "' + w.productName + '" of ' + (w.productTable && w.productTable.name) + ')' : '')); (w.children || []).forEach(walk); }; walk(root); return out; };
  window.firstCreatorUnder = (root, words) => { let found; const walk = (w) => { if (!found && typeof CreatorButtonWdgt !== 'undefined' && w instanceof CreatorButtonWdgt && w.toolTipMessage === words) found = w; (w.children || []).forEach(walk); }; walk(root); return found; };
  window.creatorClassesNamed = (text) => Array.from(new Set(text.match(/[A-Za-z0-9]*CreatorButtonWdgt|[A-Za-z]+Products/g) || [])).sort();
  window.partsIn = () => 'authoring ' + (typeof ToolbarWdgt !== 'undefined' ? 'IN' : 'absent') + ', maps ' + (typeof SimpleWorldMapIconWdgt !== 'undefined' ? 'IN' : 'absent');
`;
const open = async (browser) => {
  const page = await browser.newPage(); page.errors = [];
  page.on('pageerror', (e) => page.errors.push(String(e.message).slice(0, 300)));
  await page.setViewport({ width: 1400, height: 800, deviceScaleFactor: 1 });
  await page.goto('file://' + path.join(BUILD, PAGE) + '?intro=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, PRODUCT_WORLD_STANDS, { booted: true });
  if (!boot.started) throw new Error(notStartedLine(boot));
  await page.evaluate(PAGE_HELPERS);
  return page;
};
(async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  console.log('the page: ' + PAGE);
  if (SAVE) {
    const page = await open(browser);
    const saved = await page.evaluate(async () => {
      await world.parts.whenAllLoaded(['authoring', 'maps'], () => 0);
      const toolbarWindow = world.openFrameHuggingPayload(new SlidesToolbarWdgt(), new Point(20, 10));
      await new SimpleSlideApp().launch();
      const widgetFile = toolbarWindow.serialize(), worldFile = world.serializeWorldSnapshot();
      const out = { widgetFile, worldFile, creators: creatorsUnder(toolbarWindow), widgetNames: creatorClassesNamed(widgetFile), worldNames: creatorClassesNamed(worldFile) };
      const first = firstCreatorUnder(toolbarWindow, 'text box'); const copy = first.fullCopy();
      out.copy = copy.constructor.name + ' "' + copy.toolTipMessage + '"' + (copy.productName ? ' (row "' + copy.productName + '", the same table: ' + (copy.productTable === first.productTable) + ')' : '') + ', its face a ' + copy.appearance.constructor.name + ' of its own: ' + (copy.appearance !== first.appearance && copy.appearance.widget === copy);
      copy.fullDestroy();
      return out;
    });
    fs.writeFileSync(SAVE, JSON.stringify({ widgetFile: saved.widgetFile, worldFile: saved.worldFile }));
    console.log('SAVED. the Slides toolbar\'s creators: ' + saved.creators.join(' | '));
    console.log('the toolbar\'s window saved as a widget file names: ' + saved.widgetNames.join(', '));
    console.log('the world (that window and a slide\'s) saved as a world snapshot names: ' + saved.worldNames.join(', '));
    console.log('a copy of the text box\'s creator: ' + saved.copy);
    console.log('page errors while saving: ' + (page.errors.length ? page.errors.join(' | ') : 'none'));
    await page.close();
  }
  if (LOAD) {
    const files = JSON.parse(fs.readFileSync(LOAD, 'utf8'));
    if (process.argv.indexOf('--no-maps-table-key') >= 0) {
      for (const k of ['widgetFile', 'worldFile']) {
        const pieces = files[k].split('class:MapProducts');
        files[k] = pieces.join('class:AuthoringProducts');
        const names = Array.from(new Set(files[k].match(/[A-Za-z0-9]*CreatorButtonWdgt|[A-Za-z]+Products/g) || [])).sort();
        console.log('COUNTERFACTUAL: ' + (pieces.length - 1) + ' class key(s) naming MapProducts rewritten in the ' + k + '; it now names: ' + names.join(', '));
      }
    }
    if (process.argv.indexOf('--no-maps-face') >= 0) {
      for (const k of ['widgetFile', 'worldFile']) {
        const before = files[k];
        files[k] = files[k].split('LittleWorldIconAppearance').join('TextIconAppearance').split('LittleUSAIconAppearance').join('TextIconAppearance');
        const count = (before.split('LittleWorldIconAppearance').length - 1) + (before.split('LittleUSAIconAppearance').length - 1);
        const mapsNames = ['LittleUSAIconAppearance', 'LittleWorldIconAppearance', 'MapProducts', 'SimpleUSAMapIconAppearance', 'SimpleUSAMapIconWdgt', 'SimpleWorldMapIconAppearance', 'SimpleWorldMapIconWdgt'].filter((n) => files[k].indexOf(n) >= 0);
        console.log('COUNTERFACTUAL: ' + count + ' face record(s) of the maps part rewritten to TextIconAppearance in the ' + k + '; classes of the maps part it still names: ' + (mapsNames.length ? mapsNames.join(', ') : 'none'));
      }
    }
    for (const which of ['widget', 'world']) {
      const page = await open(browser);
      const r = await page.evaluate(async (files, which) => {
        const out = { partsBefore: partsIn(), said: [] }; const inform = world.inform; world.inform = function (m) { out.said.push(String(m).replace(/\n/g, ' ').slice(0, 400)); };
        const pause = (ms) => new Promise((res) => setTimeout(res, ms)); const before = new Set(world.children);
        try { let answer;
          try { answer = which === 'widget' ? FileLoading.loadEnvelopeString(files.widgetFile, new Point(300, 300)) : world.loadWorldSnapshot(files.worldFile, { skipConfirm: true }); } catch (e) { out.threw = String((e && e.message) || e).replace(/\n/g, ' ').slice(0, 400); }
          if (answer && typeof answer.then === 'function') { try { await answer; } catch (e) { out.rejected = String((e && e.message) || e).replace(/\n/g, ' ').slice(0, 400); } }
          await pause(400);
        } finally { world.inform = inform; }
        out.partsAfter = partsIn();
        out.landed = world.children.filter((c) => !before.has(c)).map((c) => c.constructor.name);
        out.creators = creatorsUnder(world);
        const map = firstCreatorUnder(world, 'world map');
        if (map) { try { const made = map._createWidgetToBeHandled(); out.makes = 'world map: ' + made.constructor.name + ' ' + made.width() + 'x' + made.height(); made.fullDestroy(); } catch (e) { out.makes = 'NOTHING, it throws: ' + String((e && e.message) || e).slice(0, 200); } }
        return out;
      }, files, which);
      console.log(`OPENED the ${which === 'widget' ? 'widget file' : 'world snapshot'}: parts before: ${r.partsBefore}; after: ${r.partsAfter}`);
      console.log('  ' + (r.threw ? 'THREW: ' + r.threw : r.rejected ? 'REJECTED: ' + r.rejected : 'no error') + '; said to the person: ' + (r.said.length ? r.said.join(' || ') : 'nothing'));
      console.log('  landed on the desktop: ' + (r.landed.length ? r.landed.join(', ') : 'nothing') + '; creators in the world: ' + (r.creators.length ? r.creators.join(' | ') : 'none'));
      if (r.makes) console.log('  the world map\'s creator of the opened file makes: ' + r.makes);
      console.log('  page errors: ' + (page.errors.length ? page.errors.join(' | ') : 'none'));
      await page.close();
    }
  }
  if (ROUNDTRIP) fs.unlinkSync(SAVE);
  await browser.close();
})().catch((e) => { console.log('PROBE FAILED: ' + e.message); process.exit(0); });

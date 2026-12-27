'use strict';
// run-row-plants.js -- EVERY ROW OF EVERY PRODUCT TABLE, AND EVERY NAME OF EVERY ROSTER, IS HELD BY THE PRODUCTS TEST
// (the toolbar-rosters-as-data plan, U2). It plays SystemTest_macroEveryCreatorMakesItsProduct bare (the control: it
// must pass), then once under each plant, each of which spoils ONE fact of ONE row, or ONE name of ONE roster, in the
// page (the --prelude rail: no source change, no build):
//   make                the row's recipe answers another product's (an empty window's; a panel's for the empty window;
//                       the text toolbar's window for a tool window; the slides toolbar's for the text toolbar's)
//   extent              the row's extent is 10 wider
//   face                the row's face is the text box's (the external link's for the text box)
//   toolTip             the row's hover words gain a mark
//   opensOnTheDesktop   the row no longer says so: its creator's click takes the road every creator's does
//   faceFillsTheCell    the row no longer says so
//   roster              one toolbar's roster names the product by a name no table offers
// and expects the test to FAIL under each, printing the first claim that failed. A plant under which the test PASSES
// names a fact nothing holds: the run ends FAILED and lists them.
//   node run-row-plants.js [--tests-repo=/abs/Fizzygum-tests] [--only=<substring of a plant's name>] [--jobs=N]
// It reads the tables' rows and the rosters off the page it boots (the harness page), so a row added later is planted
// with no edit here. Exit 0: the control passes and every plant applied and failed the test. Exit 1 otherwise.
const path = require('path'), fs = require('fs'), os = require('os'); const { spawn } = require('child_process');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const TESTS_REPO = arg('tests-repo', '') || (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'headless-driver.js'))) return c; throw new Error('no Fizzygum-tests found above ' + __dirname); })();
const BUILD = path.resolve(TESTS_REPO, '..', 'Fizzygum-builds', 'latest');
const TEST = 'SystemTest_macroEveryCreatorMakesItsProduct';
const ONLY = arg('only', ''); const JOBS = parseInt(arg('jobs', '6'), 10);
const puppeteer = require(path.join(TESTS_REPO, 'node_modules', 'puppeteer'));
const { startedWithin, notStartedLine } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'headless-driver.js'));

// what the page holds: every table's rows with the facts each states, and every toolbar's roster
const readThePage = async () => {
  const browser = await puppeteer.launch({ headless: 'new', args: ['--allow-file-access-from-files', '--no-sandbox'] });
  const page = await browser.newPage();
  await page.goto('file://' + path.join(BUILD, 'worldWithSystemTestHarness.html') + '?intro=0&watcher=0', { waitUntil: 'load', timeout: 120000 });
  const boot = await startedWithin(page, () => typeof world !== 'undefined' && world.constructor && world.constructor.name === 'WorldWdgt' && typeof ProductCatalog !== 'undefined', {});
  if (!boot.started) throw new Error(notStartedLine(boot));
  const read = await page.evaluate(() => {
    const rows = [];
    for (const table of ProductCatalog.tables()) { const r = table.rows(); for (const name of Object.keys(r)) rows.push({ table: table.name, name, facts: Object.keys(r[name]) }); }
    const rosters = []; const seen = ToolbarWdgt.prototype._creatorsOf;
    for (const toolbarClass of allClassFunctions().filter((c) => c.prototype instanceof ToolbarWdgt)) {
      let named = [];
      ToolbarWdgt.prototype._creatorsOf = function (names) { named = named.concat(names); return seen.call(this, names); };
      try { const t = new toolbarClass(); t.fullDestroy(); } catch (e) { named = []; }
      ToolbarWdgt.prototype._creatorsOf = seen;
      for (const name of named) rosters.push({ toolbar: toolbarClass.name, name });
    }
    return { rows, rosters };
  });
  await browser.close();
  return read;
};

const spoil = {
  make: (name, facts) => { const other = facts.indexOf('opensOnTheDesktop') >= 0 ? (name === 'text toolbar' ? 'slides toolbar' : 'text toolbar') : (name === 'empty window' ? 'panel' : 'empty window');
    return `row.make = function () { return ProductCatalog.make(ProductCatalog.tableOffering(${JSON.stringify(other)}), ${JSON.stringify(other)}); };`; },
  extent: () => 'row.extent = new Point(row.extent.x + 10, row.extent.y);',
  face: (name) => `row.face = ${name === 'text box' ? 'ExternalLinkIconAppearance' : 'TextIconAppearance'};`,
  toolTip: () => 'row.toolTip = row.toolTip + " (planted)";',
  opensOnTheDesktop: () => 'delete row.opensOnTheDesktop;',
  faceFillsTheCell: () => 'delete row.faceFillsTheCell;',
};
const rowPlant = (r, fact) => ({ name: `row "${r.name}" of ${r.table}: ${fact}`, text: `;(function () { var t = setInterval(function () {
  if (typeof ${r.table} === 'undefined' || typeof ProductCatalog === 'undefined' || typeof Point === 'undefined' || typeof TextIconAppearance === 'undefined' || typeof ExternalLinkIconAppearance === 'undefined') return;
  clearInterval(t); var rows0 = ${r.table}.rows;
  ${r.table}.rows = function () { var rows = rows0.call(this); var row = Object.assign({}, rows[${JSON.stringify(r.name)}]); ${spoil[fact](r.name, r.facts)} rows[${JSON.stringify(r.name)}] = row; return rows; };
  console.log('PLANT installed: ' + ${JSON.stringify(`row "${r.name}" of ${r.table}: ${fact}`)});
}, 1); })();` });
const rosterPlant = (r) => ({ name: `roster of ${r.toolbar}: "${r.name}"`, text: `;(function () { var t = setInterval(function () {
  if (typeof ToolbarWdgt === 'undefined' || !ToolbarWdgt.prototype._creatorsOf) return;
  clearInterval(t); var creatorsOf = ToolbarWdgt.prototype._creatorsOf;
  ToolbarWdgt.prototype._creatorsOf = function (names) { var me = this; return creatorsOf.call(this, names.map(function (n) { return (me.constructor.name === ${JSON.stringify(r.toolbar)} && n === ${JSON.stringify(r.name)}) ? n + ' (a name no table offers)' : n; })); };
  console.log('PLANT installed: ' + ${JSON.stringify(`roster of ${r.toolbar}: "${r.name}"`)});
}, 1); })();` });

const play = (plant) => new Promise((resolve) => {
  const args = [path.join(TESTS_REPO, 'scripts', 'run-macro-test-headless.js'), TEST];
  let file;
  if (plant) { file = path.join(os.tmpdir(), 'row-plant-' + process.pid + '-' + Math.random().toString(36).slice(2) + '.js'); fs.writeFileSync(file, plant.text); args.push('--prelude=' + file); }
  const child = spawn('node', args, { cwd: TESTS_REPO }); let out = '';
  child.stdout.on('data', (d) => { out += d; }); child.stderr.on('data', (d) => { out += d; });
  child.on('close', (code) => { if (file) fs.unlinkSync(file);
    const applied = !plant || out.indexOf('PLANT installed: ' + plant.name) >= 0;
    // the first line that says why: a failed assertion or picture, an error the page caught, a thrown command (the
    // runner's CAUGHT_ERRORS_EXPECTED lines open every test and say nothing of this one's outcome)
    const fails = out.split('\n').filter((l) => /FAIL|COMMAND_EXCEPTION|_ERROR/.test(l) && !/CAUGHT_ERRORS_EXPECTED/.test(l)).map((l) => l.replace(/^\s*\[(log|error|warning)\]\s*/, '').trim());
    const first = fails.length ? fails[0].replace(/ — expected:.*$/, '').slice(0, 170) : '';
    resolve({ code, applied, first, passed: /TEST PASSED/.test(out) && code === 0 }); });
});

(async () => {
  const { rows, rosters } = await readThePage();
  let plants = [];
  for (const r of rows) for (const fact of r.facts) plants.push(rowPlant(r, fact));
  for (const r of rosters) plants.push(rosterPlant(r));
  console.log(`${rows.length} rows of ${new Set(rows.map((r) => r.table)).size} tables, ${rows.reduce((n, r) => n + r.facts.length, 0)} facts; ${rosters.length} roster names of ${new Set(rosters.map((r) => r.toolbar)).size} toolbars: ${plants.length} plants`);
  if (ONLY) plants = plants.filter((p) => p.name.indexOf(ONLY) >= 0);
  const control = await play(undefined);
  console.log('the control (no plant): ' + (control.passed ? 'PASSES' : 'FAILS: ' + control.first));
  if (!control.passed) { console.log('FAILED -- the control does not pass: nothing was measured'); process.exit(1); }
  const results = new Array(plants.length); let next = 0;
  const worker = async () => { while (next < plants.length) { const i = next++; results[i] = await play(plants[i]); } };
  await Promise.all(Array.from({ length: JOBS }, worker));
  const unheld = [], unapplied = [];
  plants.forEach((p, i) => { const r = results[i];
    if (!r.applied) unapplied.push(p.name); else if (r.passed) unheld.push(p.name);
    console.log(`${p.name}: ${!r.applied ? 'NOT APPLIED' : r.passed ? 'PASSES (nothing holds it)' : 'FAILS: ' + r.first}`); });
  if (unapplied.length || unheld.length) { console.log(`FAILED -- ${unapplied.length} plant(s) did not apply, ${unheld.length} left the test passing: ${unapplied.concat(unheld).join('; ')}`); process.exit(1); }
  console.log(`OK -- the control passes; every plant applied and failed the test (${plants.length} plants)`);
})().catch((e) => { console.log('FAILED -- ' + e.message); process.exit(1); });

#!/usr/bin/env node
'use strict';
// EVERY ROW AND EVERY FACT, SEEN FAILING BY A NAMED TEST. Plays one test per plant with the plant riding the plant
// rail (--prelude=) and requires (a) the plant's own "installed" line, (b) the test to FAIL, (c) a FAIL line that
// starts with the words the plan recorded for it (plant-table.json: the claim that failed first when the plan was
// written, cut before its first bracket).
//   node plant-check.js --tests-repo=/abs/Fizzygum-tests [--unit=u1|u2] [--show] [--pool=6]
//   node plant-check.js --tests-repo=/abs/Fizzygum-tests --record     (the plan's authoring: writes plant-table.json)
// --unit plays the plants of that unit (u1: a cell's rows and facts, plants/rows, plants/row-facts and
// plants/every-command-shows-a-state.js; u2: a menu's rows, plants/menu and plants/menu-rows); with none, every
// plant, which needs the tree of unit 2 or later. --show prints each run's first FAIL line.
// --record tries, for each plant, its candidate tests in order and keeps the first that fails with the plant
// installed; a plant no candidate notices is printed NOT HELD and the recording fails. --only=<substr>[,<substr>]
// records those plants alone and keeps the table's other rows.
// A test may fail by a claim of its own (FAIL (assertion) ...), by a picture (FAIL - no screenshots like this
// one: <shot>) or by dying of an uncaught error (UNCAUGHT ERROR during test): the table's words say which.
// Build first: the runner refuses a stale build. Exit 0 = every plant bites; 1 otherwise.
const { spawn } = require('child_process');
const fs = require('fs'), path = require('path');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const repo = arg('tests-repo'), unit = arg('unit', ''), show = process.argv.includes('--show'), record = process.argv.includes('--record');
const POOL = Number(arg('pool', 6)), ONLY = arg('only', '').split(',').filter(Boolean);
if (!repo) { console.error('--tests-repo=/abs/Fizzygum-tests is required'); process.exit(2); }
const PLANTS = arg('plants', path.join(__dirname, 'plants')), TABLE = path.join(__dirname, 'plant-table.json');
const CELLS = 'SystemTest_macroEachCommandCellDoesItsOwnAct', MENU = 'SystemTest_macroTextMenuRowsAreTheToolbarsCommands';
const VIEW = 'SystemTest_macroPinnedTextMenuGreysItsEditingRowsInViewMode', OVERFLOW = 'SystemTest_macroOverflowRowOfADimmedToolIsDisabled';
// What unit 1's new test does not press, the suite's other tests do: a face is held by the pictures that show
// its cell, the undo pair, the sheet's own commands and the snippets window by the tests that press them. These
// are tried, in this order, where the new test passes under a plant.
const OTHERS = ['macroDockedTextBarActsOnlyInItsWindow', 'macroDocumentKeepsItsMargin', 'macroSpreadsheetColorCell', 'macroADrawingShowsAnEditOfItsOwnCode',
  'macroMenuRowKeepsTheSelection', 'macroSpreadsheetToolbarActsOnSelection', 'macroACancelledStrokeIsNoUndoStep', 'macroSpreadsheetLiteralEntry',
  'macroToolbarBandIsAsDeepAsAStrip', 'macroCopiedFontToolOpensItsOwnFontsMenu', 'macroOneWindowAppsKeepTheirWindowOnTheShelf',
  'macroUndoCellIsDimmedWithNothingToUndo', 'macroUndoKeysReachTheSurfaceUnderASelectedWidget'].map((t) => 'SystemTest_' + t);
// the plants of each unit, and the tests that may notice one, most telling first
const FAMILIES = [
  { unit: 'u1', dir: 'rows', candidates: [CELLS, ...OTHERS] },
  { unit: 'u1', dir: 'row-facts', candidates: [CELLS, ...OTHERS] },
  { unit: 'u1', dir: '.', only: /^every-command-shows-a-state\.js$/, candidates: [OVERFLOW] },
  { unit: 'u2', dir: 'menu', candidates: [MENU, VIEW] },
  { unit: 'u2', dir: 'menu-rows', candidates: [MENU, VIEW] },
];
const all = [];
for (const f of FAMILIES) for (const file of fs.readdirSync(path.join(PLANTS, f.dir)).filter((x) => x.endsWith('.js') && (!f.only || f.only.test(x)) && (f.dir !== '.' || f.only)).sort())
  all.push({ unit: f.unit, plant: path.join(f.dir, file).replace(/^\.\//, ''), candidates: f.candidates });
const claimOf = (line) => { if (/UNCAUGHT ERROR during test/.test(line)) return 'UNCAUGHT ERROR during test';
  const m = /FAIL \(assertion\) SystemTest_\w+: (.*)$/.exec(line) || /FAIL (?:- )?(.*)$/.exec(line); return m ? m[1].split(' — expected')[0].split(' (')[0].trim() : ''; };
// (a picture's failure reads "FAIL - no screenshots like this one: <shot>": its claim is those words, shot and all)
function play(plant, test) {
  return new Promise((done) => {
    const p = spawn('node', ['scripts/run-macro-test-headless.js', test, '--prelude=' + path.join(PLANTS, plant)], { cwd: repo });
    let out = ''; p.stdout.on('data', (d) => out += d); p.stderr.on('data', (d) => out += d);
    p.on('close', (code) => {
      const installed = /PLANT .* installed/.test(out) && !/PLANT_NOT_APPLIED/.test(out);
      const fails = out.split('\n').filter((l) => /FAIL \(assertion\)|FAIL - |UNCAUGHT ERROR during test/.test(l));
      done({ code, installed, fails, first: (fails[0] || '').trim().replace(/^\[log\] /, '') });
    });
  });
}
(async () => {
  let rows;
  if (record) rows = all.filter((r) => !ONLY.length || ONLY.some((o) => r.plant.includes(o))).map((r) => ({ ...r }));
  else {
    const table = JSON.parse(fs.readFileSync(TABLE, 'utf8'));
    rows = table.filter((r) => !unit || r.unit === unit);
    const missing = all.filter((r) => (!unit || r.unit === unit) && !table.some((t) => t.plant === r.plant));
    if (missing.length) { console.log('PLANT CHECK FAILED: no row of plant-table.json for ' + missing.map((m) => m.plant).join(', ')); process.exit(1); }
  }
  let next = 0; const results = [];
  const worker = async () => {
    while (next < rows.length) {
      const r = rows[next++];
      if (record) {
        let kept;
        for (const test of r.candidates) { const got = await play(r.plant, test); if (got.installed && got.code === 1 && got.fails.length) { kept = { unit: r.unit, plant: r.plant, test, words: claimOf(got.first) }; break; } r.last = got; }
        results.push(kept ? { ok: true, row: kept, line: 'bites ' + r.plant.padEnd(52) + kept.test.replace('SystemTest_', '').padEnd(50) + kept.words }
          : { ok: false, line: 'NOT HELD ' + r.plant + ' (the last candidate: installed=' + r.last.installed + ' exit=' + r.last.code + ')' });
      } else {
        const got = await play(r.plant, r.test);
        const named = got.fails.some((l) => claimOf(l.trim().replace(/^\[log\] /, '')).startsWith(r.words) || l.includes(r.words));
        const ok = got.installed && got.code === 1 && named;
        results.push({ ok, line: (ok ? 'bites ' : 'NO    ') + r.plant.padEnd(52) + r.test.replace('SystemTest_', '').padEnd(50) + (ok && !show ? '' : ` installed=${got.installed} exit=${got.code} fails=${got.fails.length} first=${got.first.slice(0, 300)}`) });
      }
    }
  };
  await Promise.all(Array.from({ length: POOL }, worker));
  results.sort((a, b) => a.line.slice(6).localeCompare(b.line.slice(6)));
  for (const r of results) console.log(r.line);
  const bad = results.filter((r) => !r.ok).length;
  if (record && !bad) {
    const kept = ONLY.length && fs.existsSync(TABLE) ? JSON.parse(fs.readFileSync(TABLE, 'utf8')).filter((t) => !results.some((r) => r.row.plant === t.plant)) : [];
    const table = kept.concat(results.map((r) => r.row)).sort((a, b) => (a.unit + a.plant < b.unit + b.plant ? -1 : 1));
    fs.writeFileSync(TABLE, '[\n' + table.map((r) => '  ' + JSON.stringify(r)).join(',\n') + '\n]\n');
    console.log('wrote ' + TABLE + ': ' + table.length + ' rows');
  }
  console.log(bad ? `PLANT CHECK FAILED: ${bad} of ${results.length} plants not seen failing by its claim` : `PLANT CHECK OK: ${results.length} plants, each seen failing by its claim`);
  process.exit(bad ? 1 : 0);
})();

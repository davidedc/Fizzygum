#!/usr/bin/env node
'use strict';
// EVERY RULE OF THE PLAN, SEEN FAILING BY A NAMED TEST OR RIG. Plays each row of plant-table.json: the row's test (or
// rig) with the row's plant riding the plant rail (--prelude=), and requires
//   (a) the plant applied: a test's log holds the plant's own "PLANT installed" line, and no log holds PLANT_NOT_APPLIED;
//   (b) the run to FAIL (exit 1);
//   (c) a failing line that holds the row's words: the claim that failed when the plan was written.
//   node plant-check.js --tests-repo=/abs/Fizzygum-tests [--unit=u1|u2] [--show] [--pool=6]
// A row: {"unit", "plant", "test" (a SystemTest's name, or a rig's path under the tests repository with "rig": true),
// "words"}. A plant may stand in several rows: one for each test it must fail.
// --unit plays the rows of the units UP TO that one (the tree of unit 2 holds unit 1's rules too); with none, every
// row, which needs the tree of the last unit. --show prints each run's failing lines.
// A test fails by a claim of its own (FAIL (assertion) ...) or by a picture (FAIL - no screenshots like this one:
// <shot>); a rig by a check of its own ([<rig>] FAIL <section>. <label>).
// Build first: the runner refuses a stale build. Exit 0 = every row bites; 1 otherwise.
const { spawn } = require('child_process');
const fs = require('fs'), path = require('path');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const repo = arg('tests-repo'), unit = arg('unit', ''), show = process.argv.includes('--show');
const POOL = Number(arg('pool', 6));
if (!repo) { console.error('--tests-repo=/abs/Fizzygum-tests is required'); process.exit(2); }
const PLANTS = path.join(__dirname, 'plants'), TABLE = path.join(__dirname, 'plant-table.json');
const table = JSON.parse(fs.readFileSync(TABLE, 'utf8'));
const rows = table.filter((r) => !unit || r.unit <= unit);
const onDisk = fs.readdirSync(PLANTS).filter((x) => /^u[12]-.*\.js$/.test(x));
const unlisted = onDisk.filter((p) => !table.some((r) => r.plant === p)), unknown = table.filter((r) => !onDisk.includes(r.plant));
if (unlisted.length || unknown.length) {
  console.log('PLANT CHECK FAILED: ' + (unlisted.length ? 'no row of plant-table.json for ' + unlisted.join(', ') + ' ' : '') + (unknown.length ? 'no file under plants/ for ' + unknown.map((r) => r.plant).join(', ') : ''));
  process.exit(1);
}
function play(row) {
  return new Promise((done) => {
    const args = (row.rig ? [row.test] : ['scripts/run-macro-test-headless.js', row.test, '--all-logs']).concat('--prelude=' + path.join(PLANTS, row.plant));
    const p = spawn('node', args, { cwd: repo });
    let out = ''; p.stdout.on('data', (d) => out += d); p.stderr.on('data', (d) => out += d);
    p.on('close', (code) => {
      const fails = out.split('\n').filter((l) => (row.rig ? /\] FAIL |\[MISMATCH\]/ : /FAIL \((?:assertion|command exception)\)|FAIL - |UNCAUGHT ERROR during test/).test(l)).map((l) => l.trim().replace(/^\[log\] /, ''));
      const applied = !/PLANT_NOT_APPLIED/.test(out) && (row.rig ? true : /PLANT installed/.test(out));
      done({ code, applied, fails, named: fails.some((l) => l.includes(row.words)) });
    });
  });
}
(async () => {
  let next = 0; const results = [];
  const worker = async () => {
    while (next < rows.length) {
      const row = rows[next++];
      const got = await play(row);
      const ok = got.applied && got.code === 1 && got.named;
      const where = row.rig ? path.basename(row.test) : row.test.replace('SystemTest_', '');
      results.push({ ok, line: (ok ? 'bites ' : 'NO    ') + row.plant.padEnd(64) + where.padEnd(48) + (ok ? row.words : `applied=${got.applied} exit=${got.code} fails=${got.fails.length}`)
        + (show || !ok ? got.fails.map((l) => '\n        ' + l.slice(0, 260)).join('') : '') });
    }
  };
  await Promise.all(Array.from({ length: POOL }, worker));
  results.sort((a, b) => a.line.slice(6).localeCompare(b.line.slice(6)));
  for (const r of results) console.log(r.line);
  const bad = results.filter((r) => !r.ok).length;
  console.log(bad ? `PLANT CHECK FAILED: ${bad} of ${results.length} rows not seen failing by its claim`
    : `PLANT CHECK OK: ${results.length} rows, ${new Set(rows.map((r) => r.plant)).size} plants, each seen failing by its claim`);
  process.exit(bad ? 1 : 0);
})();

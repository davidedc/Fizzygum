'use strict';
// landing-bites.js -- is every row of CaretWdgt.slotAMoveLandsOn held by a test? (the keys-to-the-focus plan, U4)
// For each of the eleven movement verbs it plants "a move of this verb lands where it began" for that verb alone
// (the plant is made here, as text, and rides --prelude=), and plays under it the tests the census saw a CARET's
// move land through that verb in, in name order, until one FAILS: that test holds the row. For the four verbs a
// delete chord reads, the same over the tests a DELETE CHORD did. One line a verb and asker: the test that failed
// and how many were tried before it. A verb every one of whose tests PASSES is a row of the table no test holds.
//   node landing-bites.js [--census=results/census-landings.txt] [--tests-repo=/abs/Fizzygum-tests]
// The census is the U4_LANDING lines of one whole-suite run under census-u4-landings.js (the suite runner with
// --clock=virtual --verbose --prelude=/abs/census-u4-landings.js), sorted and made unique.
// It needs a build of U4's edits. It reads; it writes only its plants, in the OS temp dir. Exit 0 when every plant
// applied and failed a test and no verb lacks a test, else 1.
const path = require('path'), fs = require('fs'), os = require('os'), { spawnSync } = require('child_process');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const RUNNER = path.join('scripts', 'run-macro-test-headless.js');
const testsRepo = arg('tests-repo', (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) { const c = path.join(d, 'Fizzygum-tests'); if (fs.existsSync(path.join(c, RUNNER))) return c; if (fs.existsSync(path.join(d, RUNNER))) return d; } return ''; })());
if (!testsRepo) { console.log('cannot find Fizzygum-tests: pass --tests-repo=/abs/Fizzygum-tests'); process.exit(2); }
const census = fs.readFileSync(arg('census', path.join(__dirname, 'results', 'census-landings.txt')), 'utf8').split('\n')
  .map((l) => /^U4_LANDING (\S+) (\S+) (SystemTest_\w+)$/.exec(l.trim())).filter(Boolean).map((m) => ({ asker: m[1], verb: m[2], test: m[3] }));
const NEW = 'SystemTest_macroShiftAndAMovementKeyExtendAStandingSelection';
const VERBS = ['goLeft', 'goRight', 'goUp', 'goDown', 'goHome', 'goEnd', 'goDocumentStart', 'goDocumentEnd', 'goWordStart', 'goWordEnd', 'goNextWordStart'];
const DELETE_CHORD_VERBS = ['goHome', 'goWordStart', 'goWordEnd', 'goNextWordStart'];
const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'landing-bites-'));
let ok = true;
console.log(census.length + ' census line(s)');
for (const verb of VERBS) {
  const name = 'u4-landing-' + verb + '-stays';
  const plant = path.join(dir, name + '.js');
  fs.writeFileSync(plant, '// PLANT: a move of the verb "' + verb + '" lands where it began; every other row of the table as it is.\n' +
    ';(function () { var t = setInterval(function () {\n' +
    '  if (typeof CaretWdgt === "undefined" || typeof StringWdgt === "undefined") return;\n  clearInterval(t);\n' +
    '  var o = CaretWdgt.slotAMoveLandsOn;\n' +
    '  CaretWdgt.slotAMoveLandsOn = function (verb, text, slot, columnSlot) { return verb === "' + verb + '" ? slot : o.apply(this, arguments); };\n' +
    '  console.log("PLANT_APPLIED ' + name + '");\n}, 1); })();\n');
  for (const asker of ['caret-move', 'delete-chord']) {
    if (asker === 'delete-chord' && !DELETE_CHORD_VERBS.includes(verb)) continue;
    const tests = census.filter((c) => c.asker === asker && c.verb === verb && c.test !== NEW).map((c) => c.test).sort();
    if (!tests.length) { console.log(verb + ' | ' + asker + ' | NO TEST OF THE SUITE LANDS THROUGH IT'); ok = false; continue; }
    // the tests the census names for this verb, in name order, until one FAILS under the plant: that test holds the row
    let held = false, tried = 0, last = '';
    for (const test of tests) {
      tried++;
      const r = spawnSync('node', [RUNNER, test, '--clock=virtual', '--all-logs', '--prelude=' + plant], { cwd: testsRepo, encoding: 'utf8', maxBuffer: 256 * 1024 * 1024 });
      const out = (r.stdout || '') + (r.stderr || '');
      const applied = out.includes('PLANT_APPLIED ' + name);
      const verdict = (out.match(/TEST PASSED|TEST FAILED|TEST SKIPPED/g) || ['NO VERDICT (rc=' + r.status + ')']).pop();
      const firstLine = out.split('\n').find((l) => /FAIL \(assertion\)|FAIL - |AIM MISSED/.test(l) && !/CAUGHT_ERRORS_EXPECTED/.test(l)) || '';
      const first = firstLine.replace(/^\s*\[log\]\s*/, '').replace(/^.*?FAIL \(assertion\)[: -]*/, '').replace(/^.*?FAIL - /, '').replace(/^SystemTest_\w+: /, '').slice(0, 100);
      last = verb + ' | ' + asker + ' | ' + test + ' (try ' + tried + ' of ' + tests.length + ') | ' + (applied ? 'applied' : 'NOT APPLIED') + ' | ' + verdict + (first ? ' | first: ' + first : '');
      if (!applied) break;
      if (verdict === 'TEST FAILED') { held = true; break; }
    }
    console.log(last);
    if (!held) ok = false;
  }
}
console.log(ok ? 'OK -- every row of the table is held: each plant applied and failed a test' : 'NOT OK -- see the lines above');
process.exit(ok ? 0 : 1);

'use strict';
// run-plants.js -- plays a unit's new test with no plant (the control), then once under each of the unit's plants,
// and prints one line a run: the plant, whether it applied, the test's verdict, and the first claim that failed.
// Each plant removes ONE rule of the unit; the claim that fails first under it is the claim that holds that rule.
//   node run-plants.js --unit=u2|u3|u4 [--tests-repo=/abs/Fizzygum-tests]
// Needs a build of the unit's edits (the plants patch the page's classes at document start; they need no build of
// their own). Compare what it prints with results/plants-<unit>.txt: the same lines, or a rule is not in the tree.
// It reads; it writes nothing. Exit 0 when the control passes and every plant applied and failed its test, else 1.
const path = require('path'), fs = require('fs'), { spawnSync } = require('child_process');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const TESTS = { u2: 'SystemTest_macroUndoPutsBackAWidgetAPersonDeleted', u3: 'SystemTest_macroDeleteAndArrowKeysActOnTheSelectedItem', u4: 'SystemTest_macroShiftAndAMovementKeyExtendAStandingSelection' };
const unit = arg('unit', '');
if (!TESTS[unit]) { console.log('usage: node run-plants.js --unit=u2|u3|u4 [--tests-repo=/abs/Fizzygum-tests]'); process.exit(2); }
const testsRepo = arg('tests-repo', (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) { const c = path.join(d, 'Fizzygum-tests'); if (fs.existsSync(path.join(c, 'scripts', 'run-macro-test-headless.js'))) return c; if (fs.existsSync(path.join(d, 'scripts', 'run-macro-test-headless.js'))) return d; } return ''; })());
if (!testsRepo) { console.log('cannot find Fizzygum-tests: pass --tests-repo=/abs/Fizzygum-tests'); process.exit(2); }
const plantsDir = path.join(__dirname, 'plants');
const plants = fs.readdirSync(plantsDir).filter((f) => f.startsWith(unit + '-') && f.endsWith('.js')).sort();
const play = (plant) => {
  const args = ['scripts/run-macro-test-headless.js', TESTS[unit], '--clock=virtual', '--all-logs'];
  if (plant) args.push('--prelude=' + path.join(plantsDir, plant));
  const r = spawnSync('node', args, { cwd: testsRepo, encoding: 'utf8', maxBuffer: 256 * 1024 * 1024 });
  const out = (r.stdout || '') + (r.stderr || '');
  const name = plant ? plant.replace(/\.js$/, '') : '(no plant: the control)';
  const applied = plant ? out.includes('PLANT_APPLIED ' + plant.replace(/\.js$/, '')) : true;
  const verdict = (out.match(/TEST PASSED|TEST FAILED|TEST SKIPPED/g) || ['NO VERDICT (rc=' + r.status + ')']).pop();
  const firstLine = out.split('\n').find((l) => /FAIL \(assertion\)|FAIL - |AIM MISSED|\b(PAINT|STEP|INPUT|LAYOUT)_ERROR\b/.test(l) && !/CAUGHT_ERRORS_EXPECTED/.test(l)) || '';
  const first = firstLine.replace(/^\s*\[log\]\s*/, '').replace(/^.*?FAIL \(assertion\)[: -]*/, '').replace(/^.*?FAIL - /, '').replace(/^SystemTest_\w+: /, '').slice(0, 300);
  console.log(name + ' | ' + (applied ? 'applied' : 'NOT APPLIED') + ' | ' + verdict + (first ? ' | first: ' + first : ''));
  return { applied, verdict };
};
console.log('unit ' + unit + ': ' + TESTS[unit] + ', ' + plants.length + ' plant(s)');
let ok = play('').verdict === 'TEST PASSED';
for (const p of plants) { const r = play(p); if (!r.applied || r.verdict !== 'TEST FAILED') ok = false; }
console.log(ok ? 'OK -- the control passes; every plant applied and failed the test' : 'NOT OK -- see the lines above');
process.exit(ok ? 0 : 1);

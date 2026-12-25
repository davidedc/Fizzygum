#!/usr/bin/env node
// run-plants.js -- plays SystemTest_macroATooltipComesOfARest once per plant of this folder and per pointer,
// through the single-test runner's --prelude= rail, and prints for each run its verdict and every claim that
// failed. Nothing is written but this output. The build it plays on is the tests repo's own sibling build.
//   node run-plants.js [--tests-repo=/abs/Fizzygum-tests] [--pointers=mouse,finger] [--only=<rule>,<rule>]
// A plant proves its rule when the run FAILS on the claim that rule owns (make-plants.js names it) and on no
// claim before it; `faithful` must PASS. A run that says PLANT_NOT_APPLIED measured nothing.
const fs = require('fs'), path = require('path'), { spawnSync } = require('child_process');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
let repo = arg('tests-repo', '');
if (!repo) { repo = __dirname; while (!fs.existsSync(path.join(repo, 'scripts', 'lib', 'headless-driver.js'))) { const up = path.dirname(repo); if (up === repo) throw new Error('no tests repo above ' + __dirname); repo = up; } }
const pointers = arg('pointers', 'mouse,finger').split(',');
const only = arg('only', '').split(',').filter(Boolean);
const TEST = 'SystemTest_macroATooltipComesOfARest';
const plants = fs.readdirSync(__dirname).filter((f) => /^plant-.*\.js$/.test(f)).map((f) => f.slice(6, -3))
  .filter((r) => !only.length || only.includes(r)).sort((a, b) => (a === 'faithful' ? -1 : b === 'faithful' ? 1 : a.localeCompare(b)));
console.log('tests repo: ' + repo + '\ntest: ' + TEST + '\nplants: ' + plants.length + '   pointers: ' + pointers.join(', ') + '\n');
let unexpected = 0;
for (const rule of plants) for (const pointer of pointers) {
  const args = [path.join(repo, 'scripts', 'run-macro-test-headless.js'), TEST, '--prelude=' + path.join(__dirname, 'plant-' + rule + '.js')];
  if (pointer !== 'mouse') args.push('--pointer=' + pointer);
  const r = spawnSync('node', args, { cwd: repo, encoding: 'utf8', maxBuffer: 64 * 1024 * 1024 });
  const out = (r.stdout || '') + (r.stderr || '');
  const lines = out.split('\n');
  const verdict = (lines.find((l) => /^TEST (PASSED|FAILED|SKIPPED)/.test(l)) || 'NO VERDICT (exit ' + r.status + ')').trim();
  const applied = lines.some((l) => l.includes('TOOLTIP_PLANT installed')), notApplied = lines.some((l) => l.includes('PLANT_NOT_APPLIED'));
  // every failed claim, from the page's own log lines (the result block's console is its last lines only)
  const fails = lines.filter((l) => /^\s*\[log\] FAIL /.test(l)).map((l) => l.trim().replace(/^\[log\] /, '').replace('(assertion) ', '')
    .replace(TEST + ': ', '').replace(/ \[[^\]]*\] — expected:/, '\n          expected:').slice(0, 420));
  console.log((rule + ' [' + pointer + ']').padEnd(46, '.') + ' ' + verdict + (notApplied ? '   PLANT_NOT_APPLIED' : applied ? '' : '   (no install line)'));
  fails.forEach((f) => console.log('      ' + f));
  if ((rule === 'faithful') !== /PASSED/.test(verdict)) { if (rule === 'faithful') unexpected++; }
  if (notApplied || !applied) unexpected++;
}
console.log('\n' + (unexpected ? unexpected + ' run(s) measured nothing or the control failed' : 'every plant applied, and the control passed'));
process.exit(unexpected ? 2 : 0);

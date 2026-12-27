'use strict';
// EACH PIECE SEEN FAILING BY ITS OWN CLAIM: plays a test with one plant riding the plant rail and requires (a) the
// plant's own "installed" line, (b) the test to FAIL, (c) a FAIL line holding the words named for the claim.
//   node plant-check.js --tests-repo=/abs/Fizzygum-tests [--unit=u1|u2] [--show]
// --unit plays the rows of that unit (plant-table.js); with none, every row, which needs the tree of the last unit.
// --show prints, for each row, the first FAIL line of its run (to read which claim failed first).
const { spawn } = require('child_process');
const path = require('path');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const repo = arg('tests-repo'); const unit = arg('unit', ''); const show = process.argv.includes('--show');
if (!repo) { console.error('--tests-repo=/abs/Fizzygum-tests is required'); process.exit(2); }
const TABLE = require('./plant-table.js');
if (unit && !TABLE[unit]) { console.error('--unit is one of ' + Object.keys(TABLE).join(', ')); process.exit(2); }
const rows = unit ? TABLE[unit] : [].concat(...Object.values(TABLE));
function play([plant, test, words, flags = []]) {
  return new Promise((done) => {
    const p = spawn('node', ['scripts/run-macro-test-headless.js', test, '--prelude=' + path.join(__dirname, plant + '.js'), ...flags], { cwd: repo });
    let out = ''; p.stdout.on('data', (d) => out += d); p.stderr.on('data', (d) => out += d);
    p.on('close', (code) => {
      const name = path.basename(plant);
      const installed = out.includes('UNIT_PLANT installed ' + name) || out.includes('PLANT ' + name + ' installed');
      const fails = out.split('\n').filter((l) => /^\s*FAIL/.test(l) || /FAIL \(assertion\)|FAIL - /.test(l));
      const named = fails.some((l) => l.includes(words));
      const ok = installed && code === 1 && named;
      const first = (fails[0] || '').trim().replace(/^\[log\] /, '').slice(0, 330);
      done({ plant, ok, line: (ok ? 'bites ' : 'NO    ') + plant.padEnd(46) + test.replace('SystemTest_', '').padEnd(46) + (ok && !show ? '' : ` installed=${installed} exit=${code} fails=${fails.length} first=${first}`) });
    });
  });
}
(async () => {
  let next = 0; const results = [];
  const worker = async () => { while (next < rows.length) { const r = rows[next++]; results.push(await play(r)); } };
  await Promise.all(Array.from({ length: 6 }, worker));
  results.sort((a, b) => a.line.slice(6).localeCompare(b.line.slice(6)));
  for (const r of results) console.log(r.line);
  const bad = results.filter((r) => !r.ok).length;
  console.log(bad ? `PLANT CHECK FAILED: ${bad} of ${results.length} plants not seen failing by its claim` : `PLANT CHECK OK: ${results.length} plants, each seen failing by its claim`);
  process.exit(bad ? 1 : 0);
})();

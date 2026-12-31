'use strict';
// EVERY AXIS A LEG PLAYS, MANY TIMES: plays each named test alone on each axis the gauntlet's legs play, `--times`
// times per axis, a few at once, and prints one row per test and axis: passes / plays, and the first failing line.
//   node axis-matrix.js --tests-repo=/abs/Fizzygum-tests [--times=5] [--at-once=4] [--axes=a,b] SystemTest_A SystemTest_B …
// `--from=/abs/list.txt` adds the tests a file names, one a line (a list too long to type: a unit's edited tests).
// A test declared mouse-only answers TEST SKIPPED (exit 2) under a finger: counted as SKIPPED, never as a pass.
// `--known=/abs/file` names plays that fail on the tree BEFORE the plan's edits, one a line, `<test> | <axis>   # why`:
// they are not played, and are printed as KNOWN with their reason. A fault that predates a change is filed, not
// counted against it.
// Exit 0 only when every play of every test on every axis passed or was skipped by the test's own declaration.
const { spawn } = require('child_process');
const path = require('path');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const repo = arg('tests-repo');
if (!repo) { console.error('--tests-repo=/abs/Fizzygum-tests is required'); process.exit(2); }
const times = Number(arg('times', '5')), atOnce = Number(arg('at-once', '4'));
const AXES = {
  'mouse dpr1': [], 'mouse dpr2': ['--dpr=2'], 'finger dpr1': ['--pointer=finger'], 'finger dpr2': ['--pointer=finger', '--dpr=2'],
  'script': ['--drive=script'], 'script finger': ['--drive=script', '--pointer=finger'], 'script dpr2': ['--drive=script', '--dpr=2'],
  'virtual clock': ['--clock=virtual'], 'virtual script': ['--clock=virtual', '--drive=script'],
  'webkit': ['--browser=webkit'], 'webkit dpr2': ['--browser=webkit', '--dpr=2'], 'webkit finger dpr2': ['--browser=webkit', '--pointer=finger', '--dpr=2'],
  'speed normal': ['--speed=normal'],
};
const wanted = arg('axes'); const axes = wanted ? wanted.split(',') : Object.keys(AXES);
const tests = process.argv.slice(2).filter((a) => !a.startsWith('--'));
if (arg('from')) for (const line of require('fs').readFileSync(arg('from'), 'utf8').split('\n')) if (line.trim() && !tests.includes(line.trim())) tests.push(line.trim());
if (!tests.length) { console.error('no test named'); process.exit(2); }
const known = new Map();
if (arg('known')) for (const line of require('fs').readFileSync(arg('known'), 'utf8').split('\n')) { const m = /^(\S+) \| ([^#]+?)\s*(?:#\s*(.*))?$/.exec(line.trim()); if (m) known.set(m[1] + ' | ' + m[2].trim(), m[3] || ''); }
const jobs = [];
for (const t of tests) for (const a of axes) { if (known.has(t + ' | ' + a)) continue; for (let i = 0; i < times; i++) jobs.push({ t, a }); }
const rows = new Map();
const rowOf = (j) => { const k = j.t + ' | ' + j.a; if (!rows.has(k)) rows.set(k, { pass: 0, fail: 0, skip: 0, first: '' }); return rows.get(k); };
function play(j) {
  return new Promise((done) => {
    const p = spawn('node', ['scripts/run-macro-test-headless.js', j.t, ...AXES[j.a]], { cwd: repo });
    let out = ''; p.stdout.on('data', (d) => out += d); p.stderr.on('data', (d) => out += d);
    p.on('close', (code) => {
      const r = rowOf(j);
      if (code === 0 && /TEST PASSED/.test(out)) r.pass++;
      else if (code === 2 && /TEST SKIPPED/.test(out)) r.skip++;
      else { r.fail++; if (!r.first) r.first = (out.split('\n').find((l) => /FAIL|DRIVE_|Error|INVALID|STALLED|did not start/.test(l)) || ('exit ' + code)).trim().slice(0, 220); }
      done();
    });
  });
}
(async () => {
  let next = 0;
  const worker = async () => { while (next < jobs.length) { const j = jobs[next++]; await play(j); } };
  await Promise.all(Array.from({ length: atOnce }, worker));
  let bad = 0, knownHere = 0;
  for (const [k, why] of known) if (tests.includes(k.split(' | ')[0]) && axes.includes(k.split(' | ')[1])) { knownHere++; console.log('KNOWN ' + k.padEnd(87) + ' not played   ' + why); }
  for (const [k, r] of rows) {
    bad += r.fail;
    console.log((r.fail ? 'FAIL ' : r.skip && !r.pass ? 'SKIP ' : 'ok   ') + k.padEnd(88) + ` ${r.pass}/${r.pass + r.fail + r.skip}` + (r.skip ? ` (skipped ${r.skip})` : '') + (r.first ? '   ' + r.first : ''));
  }
  console.log(bad ? `AXIS MATRIX FAILED: ${bad} failing play(s)` : `AXIS MATRIX OK: ${jobs.length} plays, ${tests.length} test(s) × ${axes.length} axes × ${times}` + (knownHere ? `, ${knownHere} known before the plan and not played` : ''));
  process.exit(bad ? 1 : 0);
})();

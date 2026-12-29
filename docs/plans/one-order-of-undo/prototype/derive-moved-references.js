#!/usr/bin/env node
// derive-moved-references.js -- which reference pictures does one commit of a tests repository add and remove?
//   node derive-moved-references.js /abs/Fizzygum-tests <commit-before> <commit-after> [removed-tests.json] > results/moved-references-<unit>.json
// One entry per picture the commit ADDS: {test, shot, pointer, dpr, after, before?}; `before` is the hash of the
// picture of the same shot, pointer and density the commit REMOVES (absent for a new test's picture). A removed
// picture with no added twin is printed on stderr and fails (exit 1). Used when the plan was written, on the
// rehearsal's clone, between the commit before a unit's captures and a commit of them; check-moved-references.js
// reads its output.
const { execFileSync } = require('child_process');
const [repo, a, b, removedFile] = process.argv.slice(2);
// the tests the commit removes whole: their pictures go with them and are no picture "removed with no new one"
const removedTests = removedFile ? JSON.parse(require('fs').readFileSync(removedFile, 'utf8')) : [];
const out = execFileSync('git', ['-C', repo, 'diff', '--no-renames', '--name-status', a, b, '--', 'tests'], { encoding: 'utf8', maxBuffer: 256 * 1024 * 1024 });
const RE = /^tests\/(SystemTest_[A-Za-z0-9]+)\/automation-assets\/.*\/ceilPixRatio_(\d+)\/(finger\/)?\1_(image_\d+)-automatorV[0-9_]+-dataHash([0-9a-f]+)\.png$/;
const added = new Map(), gone = new Map(), problems = [];
for (const line of out.split('\n')) {
  const m = /^([AMD])\t(.*)$/.exec(line); if (!m || !m[2].endsWith('.png')) continue;
  const p = RE.exec(m[2]); if (!p) { problems.push('UNPARSED ' + line); continue; }
  if (m[1] === 'D' && removedTests.includes(p[1])) continue;
  const key = [p[1], p[4], p[3] ? 'finger' : 'mouse', p[2]].join(' ');
  if (m[1] === 'M') problems.push('CHANGED IN PLACE ' + m[2]);
  const into = m[1] === 'A' ? added : gone;
  if (into.has(key)) problems.push('TWICE ' + key); into.set(key, p[5]);
}
const entries = [];
for (const [key, after] of added) { const [test, shot, pointer, dpr] = key.split(' '); const e = { test, shot, pointer, dpr: +dpr };
  if (gone.has(key)) e.before = gone.get(key); e.after = after; entries.push(e); gone.delete(key); }
for (const key of gone.keys()) problems.push('REMOVED WITH NO NEW PICTURE ' + key);
entries.sort((x, y) => (x.test + x.shot + x.pointer + x.dpr < y.test + y.shot + y.pointer + y.dpr ? -1 : 1));
console.log('[\n' + entries.map((e) => '  ' + JSON.stringify(e)).join(',\n') + '\n]');
if (problems.length) { console.error(problems.join('\n')); process.exit(1); }
console.error(entries.length + ' pictures added, ' + entries.filter((e) => e.before).length + ' of them replacing one');

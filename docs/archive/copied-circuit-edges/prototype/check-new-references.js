#!/usr/bin/env node
'use strict';
// STEP 5 OF A UNIT'S LOOP: the pictures a unit's captures wrote are the pictures the plan was proven with.
// Reads results/references.json ({ "<unit>": { "<test>": { "<image>": { "1": "<raw-pixel hash at dpr 1>", "2": "<at dpr 2>" } } } })
// and requires, for each test of the unit and each of the two pointers (the mouse's references stand in
// ceilPixRatio_<N>/, the finger's in ceilPixRatio_<N>/finger/), that the test holds exactly those pictures, each a
// .js record and a .png, each named with its recorded hash, and no other. A reference's name carries the hash of its
// raw pixels, so a name that matches IS the same picture.
//   node check-new-references.js --tests-repo=/abs/Fizzygum-tests --unit=u1|u2
// It also requires that `git status` of the tests repository shows no reference changed or added outside the unit's
// own tests: this plan moves no picture of the existing suite.
// Exit 0 and a last line beginning "OK — " when all of it holds; 1 otherwise, each difference on a line of its own.
const fs = require('fs'), path = require('path');
const { execFileSync } = require('child_process');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const repo = arg('tests-repo'), unit = arg('unit');
const all = JSON.parse(fs.readFileSync(path.join(__dirname, 'results', 'references.json'), 'utf8'));
if (!repo || !all[unit]) { console.error('usage: --tests-repo=/abs/Fizzygum-tests --unit=' + Object.keys(all).join('|')); process.exit(2); }
const wanted = all[unit];
const walk = (dir, out = []) => { for (const e of fs.readdirSync(dir, { withFileTypes: true })) { const p = path.join(dir, e.name); if (e.isDirectory()) walk(p, out); else out.push(p); } return out; };
const faults = []; let pictures = 0;
for (const test of Object.keys(wanted)) {
  const assets = path.join(repo, 'tests', test, 'automation-assets');
  const files = fs.existsSync(assets) ? walk(assets) : [];
  const expected = new Set();
  for (const image of Object.keys(wanted[test])) for (const dpr of Object.keys(wanted[test][image])) for (const pointer of ['', 'finger/']) for (const ext of ['.js', '.png']) {
    expected.add(`ceilPixRatio_${dpr}/${pointer}${test}_${image}-automatorV0_3_0-dataHash${wanted[test][image][dpr]}${ext}`);
    if (ext === '.png') pictures++;
  }
  const found = new Set(files.map((f) => { const m = /(ceilPixRatio_\d\/(?:finger\/)?[^/]+)$/.exec(f.split(path.sep).join('/')); return m ? m[1] : f; }));
  for (const e of expected) if (!found.has(e)) faults.push(`MISSING  ${test}: ${e}`);
  for (const f of found) if (!expected.has(f)) faults.push(`UNLISTED ${test}: ${f}`);
}
const status = execFileSync('git', ['-C', repo, 'status', '--short', '--untracked-files=all', '--', 'tests'], { encoding: 'utf8' }).split('\n').filter(Boolean);
for (const line of status) {
  const file = line.slice(3);
  if (!/\/automation-assets\//.test(file)) continue;
  if (!Object.keys(wanted).some((t) => file.startsWith('tests/' + t + '/'))) faults.push('MOVED    a reference outside the unit\'s own tests: ' + line);
}
console.log(`unit ${unit}, expected: ${pictures} pictures of ${Object.keys(wanted).length} test(s) (each image at dpr 1 and 2, by mouse and by finger), no other reference changed`);
for (const f of faults) console.log(f);
console.log(faults.length ? `FAILED — ${faults.length} difference(s)` : `OK — unit ${unit}: ${pictures} pictures of ${Object.keys(wanted).length} test(s), each with the hash the plan records; no other reference changed`);
process.exit(faults.length ? 1 : 0);

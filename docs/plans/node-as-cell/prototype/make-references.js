#!/usr/bin/env node
'use strict';
// HOW results/references.json WAS MADE (for the record; a run of the plan does not need it): for each unit, the
// references each test of results/<unit>-pictures.txt holds at the unit's commit of the tests repository.
//   node make-references.js --tests-repo=/abs/Fizzygum-tests u1=<commit> u2=<commit>  >  results/references.json
const fs = require('fs'), path = require('path');
const { execFileSync } = require('child_process');
const arg = (n) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a && a.slice(n.length + 3); };
const repo = arg('tests-repo');
const out = {};
for (const pair of process.argv.slice(2).filter((a) => /^u\d=/.test(a))) {
  const [unit, commit] = pair.split('=');
  out[unit] = {};
  const tests = fs.readFileSync(path.join(__dirname, 'results', unit + '-pictures.txt'), 'utf8').split('\n').map((l) => l.trim()).filter(Boolean);
  for (const test of tests) {
    const files = execFileSync('git', ['-C', repo, 'ls-tree', '-r', '--name-only', commit, '--', `tests/${test}/automation-assets`], { encoding: 'utf8', maxBuffer: 1 << 26 }).split('\n').filter((f) => f.endsWith('.png'));
    out[unit][test] = files.map((f) => /(ceilPixRatio_\d\/(?:finger\/)?[^/]+)\.png$/.exec(f)[1]).sort();
  }
}
process.stdout.write(JSON.stringify(out, null, 1) + '\n');

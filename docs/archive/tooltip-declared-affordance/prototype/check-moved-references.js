#!/usr/bin/env node
// check-moved-references.js -- after U1's captures and before its commit: are the reference pictures that moved
// exactly the ones the plan measured, each with the hash it measured? It reads results/moved-references.json
// (written from the authoring's scratch copy: six pictures under both pointers at both densities, 24 files, and
// the new test's one picture, 4 files) and the tests repository's own `git status`.
//   node check-moved-references.js [--tests-repo=/abs/Fizzygum-tests]
// OK (exit 0): every expected new picture is there, every picture it replaces is gone, and git sees no other
// reference picture added, changed or deleted. Anything else is printed and exits 1: a picture that moved and is
// not listed is a FINDING (the plan's protocol, step 5), never something to capture over.
const fs = require('fs'), path = require('path'), { execFileSync } = require('child_process');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
let repo = arg('tests-repo', '');
if (!repo) { repo = __dirname; while (!fs.existsSync(path.join(repo, 'Fizzygum-tests', 'scripts', 'lib', 'refpaths.js'))) { const up = path.dirname(repo); if (up === repo) throw new Error('no Fizzygum-tests beside any folder above ' + __dirname + ' (give --tests-repo=)'); repo = up; } repo = path.join(repo, 'Fizzygum-tests'); }
const expected = JSON.parse(fs.readFileSync(path.join(__dirname, 'results', 'moved-references.json'), 'utf8'));
const walk = (dir, out = []) => { for (const e of fs.readdirSync(dir, { withFileTypes: true })) { const p = path.join(dir, e.name); if (e.isDirectory()) walk(p, out); else out.push(p); } return out; };
const problems = [], wantAdded = new Set(), wantGone = new Set();
for (const e of expected) {
  const assets = path.join(repo, 'tests', e.test, 'automation-assets');
  const files = fs.existsSync(assets) ? walk(assets).filter((f) => f.endsWith('.png')) : [];
  const ofThisShot = files.filter((f) => path.basename(f).startsWith(e.test + '_' + e.shot + '-automatorV') &&
    f.includes(path.sep + 'ceilPixRatio_' + e.dpr + path.sep) && (f.includes(path.sep + 'finger' + path.sep) === (e.pointer === 'finger')));
  const has = (hash) => ofThisShot.find((f) => f.endsWith('dataHash' + hash + '.png'));
  const what = e.test + ' ' + e.shot + ' ' + e.pointer + ' dpr' + e.dpr;
  const after = has(e.after);
  if (!after) problems.push('MISSING  ' + what + ': no reference with the expected hash ' + e.after.slice(0, 16) + '… (found: ' + (ofThisShot.map((f) => f.replace(/.*dataHash/, '').slice(0, 16) + '…').join(', ') || 'none') + ')');
  else wantAdded.add(path.relative(repo, after));
  if (e.before) { const before = has(e.before); if (before) problems.push('STILL THERE  ' + what + ': the reference it replaces, ' + e.before.slice(0, 16) + '…'); wantGone.add(e.before); }
  if (ofThisShot.length > 1) problems.push('TWO REFERENCES  ' + what + ': ' + ofThisShot.length + ' pictures for one shot');
}
const status = execFileSync('git', ['-C', repo, 'status', '--porcelain', '--untracked-files=all', '--', 'tests'], { encoding: 'utf8', maxBuffer: 256 * 1024 * 1024 });
let added = 0, gone = 0;
for (const line of status.split('\n')) {
  if (!line.endsWith('.png')) continue;
  const code = line.slice(0, 2), file = line.slice(3);
  if (code === '??' || code.includes('A')) { added++; if (!wantAdded.has(file)) problems.push('NOT EXPECTED, added  ' + file); }
  else if (code.includes('D')) { gone++; const hash = file.replace(/.*dataHash/, '').replace('.png', ''); if (!wantGone.has(hash)) problems.push('NOT EXPECTED, deleted  ' + file); }
  else problems.push('NOT EXPECTED, changed (' + code.trim() + ')  ' + file);
}
const wantedAdded = expected.length, wantedGone = expected.filter((e) => e.before).length;
if (added !== wantedAdded) problems.push('COUNT  git sees ' + added + ' reference pictures added, the plan measured ' + wantedAdded);
if (gone !== wantedGone) problems.push('COUNT  git sees ' + gone + ' reference pictures deleted, the plan measured ' + wantedGone);
console.log('tests repo: ' + repo + '\nexpected: ' + wantedAdded + ' pictures added (' + (wantedAdded - wantedGone) + ' the new test\'s), ' + wantedGone + ' replaced');
if (problems.length) { problems.forEach((p) => console.log('  ' + p)); console.log('NOT AS MEASURED: ' + problems.length + ' difference(s)'); process.exit(1); }
console.log('OK — the references that moved are the ones measured, each with its hash, and no other');

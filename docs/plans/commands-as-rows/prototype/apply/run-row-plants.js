#!/usr/bin/env node
'use strict';
// run-row-plants.js <abs tests clone> <reach log> <plants dir> <out dir> [--pool=N] [--only=<substr>]
// EACH ROW'S EVERY FACT, SEEN FAILING. For each plant of <plants dir> (make-row-plants.js: "<fault>--<command>.js"),
// run the suite's tests that REACH that fact (read off the reach instrument's log: COMMAND_REACH|test|what|command)
// with the plant on the plant rail, and say what noticed:
//     BITES        at least one test failed (named)
//     NOT HELD     the tests that reach it all passed: nothing holds this fact of this row
//     NOT REACHED  no test reaches it at all
//     INVALID      the plant was not seen installed in every shard, or the run did not end in a result block
// Writes <out dir>/<plant>.log per run and <out dir>/row-plants.tsv; prints the table. A measurement: exit 0.
const fs = require('fs'), path = require('path'), { spawn } = require('child_process');
const [tests, reachLog, plantsDir, outDir] = process.argv.slice(2);
const flag = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const POOL = Number(flag('pool', 3)), ONLY = flag('only', '');
fs.mkdirSync(outDir, { recursive: true });
// which reach proves a test can notice a fault of this kind
const REACH_OF = { 'no-act': ['perform', 'choose'], 'never-on': ['on'], 'never-refused': ['refused'], 'wrong-face': ['cell'],
  'menu-no-act': ['menu-perform', 'menu-open-choice'], 'menu-never-ticked': ['menu-row'] };
// a plant of the MECHANISM (its file name holds no "--<command>"): run on the tests that reach it through ANY command
const REACH_OF_MECHANISM = { 'menu-row-does-nothing': ['menu-perform'], 'menu-choice-opens-nothing': ['menu-open-choice'],
  'menu-choice-row-does-nothing': ['menu-choose'], 'menu-row-drops-its-enablement': ['menu-row'],
  'menu-choice-rows-drop-their-enablement': ['menu-open-choice'], 'menu-ticks-are-announced-by-no-one': ['menu-row'],
  'menu-row-is-never-ticked': ['menu-row'], 'menu-choice-value-is-never-ticked': ['menu-open-choice'] };
const reach = new Map();   // "what|command" -> Set(test)
for (const line of fs.readFileSync(reachLog, 'utf8').split('\n')) {
  const at = line.indexOf('COMMAND_REACH|'); if (at < 0) continue;
  const [, test, what, command] = line.slice(at).trim().split('|');
  if (!/^SystemTest_/.test(test)) continue;
  const key = what + '|' + command; if (!reach.has(key)) reach.set(key, new Set()); reach.get(key).add(test);
}
const plants = fs.readdirSync(plantsDir).filter((f) => f.endsWith('.js') && f.includes(ONLY)).sort();
const jobs = plants.map((file) => {
  const [fault, slug] = file.replace(/\.js$/, '').split('--'); const names = new Set();
  if (slug === undefined) {
    if (!REACH_OF_MECHANISM[fault]) throw new Error('no reach is stated for the plant ' + file);
    for (const [key, set] of reach) if (REACH_OF_MECHANISM[fault].includes(key.split('|')[0])) for (const t of set) names.add(t);
    return { file, fault, command: '(any)', tests: [...names].sort() };
  }
  const command = slug.replace(/-/g, ' ');
  for (const what of REACH_OF[fault]) for (const t of (reach.get(what + '|' + command) || [])) names.add(t);
  return { file, fault, command, tests: [...names].sort() };
});
const results = [];
const run = (job) => new Promise((resolve) => {
  if (!job.tests.length) { results.push({ ...job, verdict: 'NOT REACHED', failed: [] }); return resolve(); }
  const log = path.join(outDir, job.file.replace(/\.js$/, '.log'));
  const shards = Math.max(1, Math.min(4, Math.ceil(job.tests.length / 6)));
  const out = fs.openSync(log, 'w');
  const child = spawn('node', ['scripts/run-all-headless.js', '--tests=' + job.tests.join(','), '--shards=' + shards, '--prelude=' + path.join(plantsDir, job.file)],
    { cwd: tests, stdio: ['ignore', out, out] });
  child.on('exit', (code) => {
    fs.closeSync(out);
    const text = fs.readFileSync(log, 'utf8');
    const installed = (text.match(/PLANT .* installed/g) || []).length;
    const summary = /tests: (\d+)\s+\|\s+failed: (\d+)\s+\|\s+gate-violations: (\d+)\s+\|\s+shards complete: (\d+)\/(\d+)/.exec(text);
    const failedLine = /failed tests \((\d+)\): (\[.*\])/.exec(text);
    const failed = failedLine ? JSON.parse(failedLine[2]).map((s) => s.replace(/^SystemTest_/, '')) : [];
    let verdict;
    if (!summary || installed < Number(summary[5]) || /PLANT_NOT_APPLIED/.test(text) || summary[4] !== summary[5]) verdict = 'INVALID';
    else if (Number(summary[2]) > 0 || Number(summary[3]) > 0) verdict = 'BITES';
    else verdict = 'NOT HELD';
    results.push({ ...job, verdict, failed, code, played: summary ? Number(summary[1]) : 0 });
    console.log(`${verdict.padEnd(11)} ${job.fault.padEnd(14)} ${job.command.padEnd(20)} reached by ${String(job.tests.length).padStart(3)}; failed ${failed.length}${failed.length ? ': ' + failed.slice(0, 3).join(', ') + (failed.length > 3 ? ', …' : '') : ''}`);
    resolve();
  });
});
(async () => {
  const queue = jobs.slice(); const workers = [];
  for (let i = 0; i < POOL; i++) workers.push((async () => { while (queue.length) await run(queue.shift()); })());
  await Promise.all(workers);
  results.sort((a, b) => (a.fault + a.command).localeCompare(b.fault + b.command));
  fs.writeFileSync(path.join(outDir, 'row-plants.tsv'), ['verdict\tfault\tcommand\treached by\tfailed\tfailed tests'].concat(
    results.map((r) => [r.verdict, r.fault, r.command, r.tests.length, r.failed.length, r.failed.join(' ')].join('\t'))).join('\n') + '\n');
  const count = (v) => results.filter((r) => r.verdict === v).length;
  console.log(`\n${results.length} plants: ${count('BITES')} BITES, ${count('NOT HELD')} NOT HELD, ${count('NOT REACHED')} NOT REACHED, ${count('INVALID')} INVALID`);
})();

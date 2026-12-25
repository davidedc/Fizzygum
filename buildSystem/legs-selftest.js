#!/usr/bin/env node
'use strict';
// legs-selftest.js — the cases of the gauntlet's leg table (legs.js) and of fg's runner that reads it: a COPY of fg's
// commit point (fg-commit-point.js, with lib/fg-supervisor.js) in a temp workspace, beside a SMALL table written with
// legs.js's own code, whose steps are tiny node scripts that print their arguments and working directory and exit as
// told (a stand-in suite runner; the copy's logs go
// to its own temp directory through fg's FG_TMP test rail). So it holds, end to end: the lists (a run's legs in table
// order), a FAILING row (its first failing step ends it with that step's exit code, the steps after it never run), exit
// 3 (reaching fg as it is, a failure like any other: no exit of any leg is a flake), a pass line, a fail line, the {SHARDS}
// placeholder (the shards the budget gave the leg) and the {BUILD_FLAGS} one (the run's build flags), each step's cwd, every step launched under the QUIET bound and no alarm, a leg the
// table does not hold (a hard failure), a leg the run never started (NEVER-RAN), and THE BUDGET: a leg wider than the
// share started first, the others longest first by the run's own hint, never holding more browsers than the width at once, a leg asking more than the width given the
// width, a leg holding none started at once, every leg run and the hint written back. Then the table's own rules (tableErrors) on broken tables,
// what a failed leg's diagnostic replays (diagnosticArgs), and the REAL table: it can be run, every step's script
// exists, every verb a row names is one fg defines, each diagnostic reads the very line its program prints, and fg's
// commit point reads every list it uses from it.
const fs = require('fs');
const os = require('os');
const path = require('path');
const { spawnSync } = require('child_process');
const { cases } = require('./lib/selftest-verdict');
const L = require('./legs');

const t = cases('legs');
const FIZZYGUM = path.resolve(__dirname, '..');
const temp = fs.mkdtempSync(path.join(os.tmpdir(), 'legs-selftest-'));
const FZ = path.join(temp, 'Fizzygum'), FT = path.join(temp, 'Fizzygum-tests');
// every leg here writes <its temp dir>/fg-<name>.log (fg's FG_TMP rail): a prefix no real leg has all the same
const P = 'legs-selftest-' + process.pid + '-';
const TMP = path.join(temp, 'tmp');

// ---- a small table, beside a copy of legs.js's code
const STEP = (cwd, script, ...args) => ({ cwd, script, args });
const HOLD = (name, ...more) => STEP('tests', 'scripts/hold.js', name, ...more);
const SMALL = [
  { name: P + 'a1', in: ['gauntlet'], steps: [STEP('tests', 'scripts/ok.js', 'one'), STEP('fizzygum', 'buildSystem/ok.js', '--shards={SHARDS}')], headline: 'x' },
  { name: P + 'a2', in: ['gauntlet', 'presuite'], steps: [{ suite: ['--dpr=2', '--shards={SHARDS}'] }], headline: 'x' },
  { name: P + 'b1', in: ['gauntlet'], steps: [STEP('tests', 'scripts/ok.js', 'first'), STEP('tests', 'scripts/exit.js', '5'), STEP('tests', 'scripts/ok.js', 'never')], headline: 'x' },
  { name: P + 'd1', in: ['gauntlet'], steps: [STEP('tests', 'scripts/exit.js', '3')], headline: 'x' },
  { name: P + 'p1', in: ['presuite'], steps: [STEP('tests', 'scripts/ok.js', 'VERDICT LINE')], passLine: 'VERDICT LINE', headline: 'x' },
  { name: P + 'p2', in: ['presuite'], steps: [STEP('tests', 'scripts/ok.js', 'no verdict')], passLine: 'VERDICT LINE', headline: 'x' },
  // a fail line: a log saying a count of violations fails the leg, one saying none does not
  { name: P + 'f1', in: ['presuite'], steps: [STEP('tests', 'scripts/ok.js', '3 violations')], failLine: '[1-9][0-9]* violation', headline: 'x' },
  { name: P + 'f2', in: ['presuite'], steps: [STEP('tests', 'scripts/ok.js', '0 violations')], failLine: '[1-9][0-9]* violation', headline: 'x' },
  // the run's build flags, a word of their own
  { name: P + 'x1', in: ['gauntlet'], steps: [STEP('fizzygum', 'buildSystem/ok.js', '--gates=only', '{BUILD_FLAGS}')], headline: 'x' },
  // a step the gauntlet alone runs, in a row both runs hold
  { name: P + 'g1', in: ['gauntlet', 'presuite'], steps: [STEP('tests', 'scripts/ok.js', 'every run'), { ...STEP('tests', 'scripts/ok.js', 'gauntlet only'), in: ['gauntlet'] }], headline: 'x' },
  // the budget's legs: three sharded, one of one browser, one of three, one asking more than any width here
  { name: P + 'k1', in: ['presuite'], steps: [HOLD('k1', '--shards={SHARDS}')], headline: 'x' },
  { name: P + 'k2', in: ['presuite'], steps: [HOLD('k2', '--shards={SHARDS}')], headline: 'x' },
  { name: P + 'k3', in: ['presuite'], steps: [HOLD('k3', '--shards={SHARDS}')], headline: 'x' },
  { name: P + 'k4', in: ['presuite'], steps: [HOLD('k4', '--after=k0:start')], headline: 'x' },
  { name: P + 'k5', in: ['presuite'], steps: [HOLD('k5', '--after=k4:end')], browsers: 3, headline: 'x' },
  { name: P + 'k6', in: ['presuite'], steps: [HOLD('k6', '--after=k0:start')], browsers: 9, headline: 'x' },
  { name: P + 'k0', in: ['presuite'], steps: [HOLD('k0')], browsers: 0, headline: 'x' },
];
const NEED = { k1: 2, k2: 2, k3: 2, k4: 1, k5: 3, k6: 4, k0: 0 };   // at a width of 4, 2 shards to each sharded leg
const write = (rel, text) => { fs.mkdirSync(path.dirname(path.join(temp, rel)), { recursive: true }); fs.writeFileSync(path.join(temp, rel), text); };
const code = fs.readFileSync(path.join(__dirname, 'legs.js'), 'utf8');
const start = code.indexOf('\nconst LEGS = [\n'), end = code.indexOf('\n];\n', start);
t.check(start > 0 && end > start, 'legs.js holds its table as `const LEGS = [ … ];`');
write('Fizzygum/buildSystem/legs.js', code.slice(0, start) + '\nconst LEGS = ' + JSON.stringify(SMALL, null, 1) + ';\n' + code.slice(end + 4));
const OK = "console.log('ran ' + process.argv.slice(2).join(' ') + ' in ' + process.cwd());\n";
write('Fizzygum-tests/scripts/ok.js', OK);
write('Fizzygum/buildSystem/ok.js', OK);
write('Fizzygum-tests/scripts/exit.js', "console.log('exiting ' + process.argv[2]); process.exit(Number(process.argv[2]));\n");
// a leg that holds its browsers for a while: it notes its start and its end (the time, its name) in hold.log, and holds
// 300 ms — and, given `--after=<leg>:<start|end>`, until hold.log holds that line (at most 120 s). Every claim the budget
// cases make is read from an ORDER — fg's launches (its census rail), hold.log's appends — never from a stamp's
// milliseconds, and the three holds that order the run are events, not windows: k6 and k4 hold until k0 has started, k5
// until k4 has ended. A process on a loaded machine can take longer than any window to start (the gauntlet's static leg
// beside 16 browsers, 2026-12-14, and a presuite's on 2026-12-25: one of these cases failed in the run and passed alone).
const HOLD_LOG = path.join(TMP, 'hold.log');
write('Fizzygum-tests/scripts/hold.js', "const fs = require('fs'), LOG = " + JSON.stringify(HOLD_LOG) + ";\n" +
  "const say = (w) => fs.appendFileSync(LOG, Date.now() + ' ' + w + ' ' + process.argv.slice(2).join(' ') + '\\n');\n" +
  "const after = (process.argv.find((a) => a.startsWith('--after=')) || '').slice('--after='.length).split(':');\n" +
  "const seen = () => after.length < 2 || fs.readFileSync(LOG, 'utf8').split('\\n').some((l) => l.split(' ')[2] === after[0] && l.split(' ')[1] === after[1]);\n" +
  "const t0 = Date.now(), tick = () => ((Date.now() - t0 >= 300 && seen()) || Date.now() - t0 > 120000 ? say('end') : setTimeout(tick, 10));\n" +
  "say('start'); tick();\n");

// ---- a copy of fg's commit point, its supervisor, and a stand-in suite runner
write('Fizzygum/buildSystem/fg-commit-point.js', fs.readFileSync(path.join(__dirname, 'fg-commit-point.js'), 'utf8'));
write('Fizzygum/buildSystem/lib/fg-supervisor.js', fs.readFileSync(path.join(__dirname, 'lib', 'fg-supervisor.js'), 'utf8'));
write('Fizzygum-tests/scripts/run-all-headless.js', "console.log('suite ' + process.argv.slice(2).join(' ') + ' in ' + process.cwd());\n");
write('Fizzygum/buildSystem/lib/leftover-browsers.js', fs.readFileSync(path.join(__dirname, 'lib', 'leftover-browsers.js'), 'utf8'));
fs.mkdirSync(TMP, { recursive: true });
const COPY = path.join(FZ, 'buildSystem', 'fg-commit-point.js');
// one node process running `code` with C = the copy of fg's commit point
function node(code, env = {}) {
  const r = spawnSync(process.execPath, ['-e', 'const C = require(' + JSON.stringify(COPY) + ');\n(async () => {\n' + code + '\n})().catch((e) => { console.error(e); process.exitCode = 9; });'],
    { encoding: 'utf8', env: { PATH: process.env.PATH, HOME: process.env.HOME, FG_TEST_RAILS: '1', FG_TMP: TMP, ...env } });
  return { status: r.status, out: r.stdout.trim(), err: r.stderr.trim() };
}
const logOf = (name) => { try { return fs.readFileSync(path.join(TMP, 'fg-' + name + '.log'), 'utf8'); } catch (e) { return ''; } };
// run_leg <name> with `shards` from the budget (undefined: fg's default, the width), the shell variables set as fg sets
// them (never exported to the steps)
const runLeg = (name, shards, vars = {}, env = {}, place = undefined, buildFlags = undefined) => {
  const tail = buildFlags === undefined ? (place === undefined ? [] : [place]) : [place, buildFlags];
  const r = node(Object.entries(vars).map(([k, v]) => 'C.setVar(' + JSON.stringify(k) + ', ' + JSON.stringify(v) + ');').join('') +
    'console.log("rc=" + await C.runLeg(' + JSON.stringify(name) + ', {}' + (shards === undefined ? (tail.length ? ', undefined' : '') : ', ' + shards) +
    tail.map((x) => ', ' + (x === undefined ? 'undefined' : JSON.stringify(x))).join('') + '));', env);
  return { rc: Number((/rc=(\d+)/.exec(r.out) || [])[1]), log: logOf(name), err: r.err };
};
const names = (where) => { const r = node('const x = C.tableNames(' + JSON.stringify(where) + '); console.log(x.error ? "ERROR " + x.error : x.names.join(" "));'); return r.out + r.err; };

try {
  // the lists: a run's legs in table order
  let r = names('gauntlet');
  t.check(r === ['a1', 'a2', 'b1', 'd1', 'x1', 'g1'].map((n) => P + n).join(' '), 'the gauntlet\'s legs, in table order', r);
  r = names('presuite');
  t.check(r === ['a2', 'p1', 'p2', 'f1', 'f2', 'g1', 'k1', 'k2', 'k3', 'k4', 'k5', 'k6', 'k0'].map((n) => P + n).join(' '), 'the presuite\'s legs, in table order', r);
  r = names('nowhere');
  t.check(/^ERROR legs\.js: no place "nowhere"/.test(r), 'an unknown place: fg refuses it, saying why', r);

  // a passing row: each step in its own cwd, {SHARDS} the shards the budget gave the leg, the log appended step by step,
  // every step launched under the QUIET bound and no alarm (fg's census rail records what it launched)
  const CENSUS = path.join(TMP, 'census.ndjson');
  let leg = runLeg(P + 'a1', 3, {}, { FG_CENSUS_LOG: CENSUS });
  t.check(leg.rc === 0, 'a row whose steps pass passes', JSON.stringify(leg));
  t.check(leg.log.includes('ran one in ' + fs.realpathSync(FT)) && leg.log.includes('ran --shards=3 in ' + fs.realpathSync(FZ)),
    'each step runs in its cwd (tests / fizzygum), {SHARDS} the shards the budget gave the leg', leg.log);
  t.check(new RegExp('fg-leg: ' + P + 'a1 rc=0 \\d+s').test(leg.log), 'the leg log ends with fg\'s `fg-leg:` stamp', leg.log);
  const launched = fs.existsSync(CENSUS) ? fs.readFileSync(CENSUS, 'utf8').trim().split('\n').map((l) => JSON.parse(l)) : [];
  t.check(launched.length === 2 && launched.every((x) => x.quiet === 600 && x.alarm === 0),
    'every step is launched under the QUIET bound (600 s of a log that does not grow), never an alarm', JSON.stringify(launched.map((x) => [x.quiet, x.alarm])));
  leg = runLeg(P + 'a1', undefined, { FG_WIDTH: '7' });
  t.check(leg.log.includes('ran --shards=7 in '), 'a leg given no shards takes the whole width (FG_WIDTH sets it by hand)', leg.log);
  leg = runLeg(P + 'a2', 3, { FG_WIDTH: '5' });
  t.check(leg.rc === 0 && leg.log.includes('suite --dpr=2 --shards=3 --shards=5 in ' + fs.realpathSync(FT)),
    'a suite step is the suite runner with its flags, {SHARDS} the leg\'s, fg\'s --shards=<width> last', leg.log);

  // a failing row: its first failing step ends it, with that step's exit code
  leg = runLeg(P + 'b1');
  t.check(leg.rc === 5, 'a failing step ends the leg with ITS exit code', JSON.stringify(leg.rc));
  t.check(leg.log.includes('ran first') && leg.log.includes('exiting 5') && !leg.log.includes('ran never'),
    'the steps before the failing one ran, the ones after it never do', leg.log);

  // exit 3: it reaches the caller as it is (fg's tally reads it as a failure like any other)
  t.check(runLeg(P + 'd1').rc === 3, 'exit 3 reaches the caller as it is', '');

  // a pass line
  t.check(runLeg(P + 'p1').rc === 0, 'a leg with a pass line passes when its log holds the line');
  t.check(runLeg(P + 'p2').rc === 1, 'a leg with a pass line FAILS (exit 1) when its log lacks it, though its steps passed');

  // a fail line
  t.check(runLeg(P + 'f1').rc === 1, 'a leg with a fail line FAILS (exit 1) when a line of its log matches it, though its steps passed');
  t.check(runLeg(P + 'f2').rc === 0, 'a leg with a fail line passes when no line of its log matches it');

  // the run's build flags: each its own argument where the row says {BUILD_FLAGS}; none for a leg run on its own
  leg = runLeg(P + 'x1', 1, {}, {}, 'gauntlet', ['--profile', 'dev']);
  t.check(leg.rc === 0 && leg.log.includes('ran --gates=only --profile dev in '), '{BUILD_FLAGS}: the run\'s build flags, each its own argument', leg.log);
  leg = runLeg(P + 'x1', 1);
  t.check(leg.rc === 0 && leg.log.includes('ran --gates=only in '), '{BUILD_FLAGS}: none, for a leg run on its own', leg.log);

  // a step the gauntlet alone runs: the presuite leaves it out, saying so; the gauntlet, and a leg run on its own, run it
  leg = runLeg(P + 'g1', 1, {}, {}, 'presuite');
  t.check(leg.rc === 0 && leg.log.includes('ran every run') && !leg.log.includes('ran gauntlet only') &&
    leg.log.includes('a step of ' + P + 'g1 the gauntlet alone runs: not in this presuite'),
    'a step whose `in` names the gauntlet alone is left out of the presuite, its log saying so', leg.log);
  leg = runLeg(P + 'g1', 1, {}, {}, 'gauntlet');
  t.check(leg.rc === 0 && leg.log.includes('ran every run') && leg.log.includes('ran gauntlet only'), 'the gauntlet runs it', leg.log);
  leg = runLeg(P + 'g1', 1);
  t.check(leg.rc === 0 && leg.log.includes('ran gauntlet only'), 'a leg run on its own, in no run, runs every step', leg.log);

  // a leg the table does not hold
  leg = runLeg(P + 'nosuch');
  t.check(leg.rc === 1 && new RegExp('run_leg: legs\\.js: no leg named "' + P + 'nosuch"').test(leg.log),
    'a leg the table does not hold is a hard failure (exit 1), its log saying why', JSON.stringify(leg));

  // a run that ran fewer legs than its list fails
  r = node('const run = C.newRun(); run.res.push(["a", 0], ["b", 1]); C.legsAllRan(run, ["a", "b", "c"]); console.log("ok=" + run.ok + " tally=" + run.tally);');
  t.check(/ok=false tally= c:NEVER-RAN/.test(r.out), 'a leg the run named that it never started fails the run (NEVER-RAN)', r.out + r.err);
  r = node('const run = C.newRun(); run.res.push(["a", 0], ["b", 1]); C.legsAllRan(run, ["a", "b"]); console.log("ok=" + run.ok);');
  t.check(/ok=true/.test(r.out), 'every leg with a result: legsAllRan changes nothing', r.out + r.err);

  // THE BUDGET: at a width of 4, 2 shards to each sharded leg, k6 (asking 9) and k5 (3) wider than that share, k1 never
  // hinted. Every leg runs; the browsers held at once never pass the width; k6 runs given the width; a leg wider than the
  // share starts first (k6, the longer, at the run's start, though k1 has no hint), the others after it longest first by
  // the hint, a leg with no hint before every hinted one, a shorter one ahead only into browsers a longer cannot use (k4
  // into the one k5 leaves, which k1 cannot start in); the hint is written back for the next run. A hint is the run's
  // own, keyed `<run>:<leg>`: the gauntlet's hint for k3, the longest of all, moves nothing in a presuite.
  const H = 'presuite:' + P;
  fs.writeFileSync(path.join(TMP, 'fg-leg-work.json'), JSON.stringify({ [H + 'k6']: 900, [H + 'k5']: 800, [H + 'k2']: 10, [H + 'k3']: 10, [H + 'k4']: 5, [H + 'k0']: 1, ['gauntlet:' + P + 'k3']: 99999 }));
  try { fs.unlinkSync(HOLD_LOG); } catch (e) { /* none yet */ }
  const KS = ['k1', 'k2', 'k3', 'k4', 'k5', 'k6', 'k0'];
  const LAUNCHES = path.join(TMP, 'budget-census.ndjson');
  try { fs.unlinkSync(LAUNCHES); } catch (e) { /* none yet */ }
  r = node('const run = C.newRun("presuite"); await C.runPacked(run, ' + JSON.stringify(KS.map((k) => P + k)) + ', 4, 2); console.log("RES " + JSON.stringify(run.res));',
    { FG_CENSUS_LOG: LAUNCHES });
  const res = JSON.parse((/RES (.*)/.exec(r.out) || [, '[]'])[1]);
  t.check(res.length === 7 && res.every(([, rc]) => rc === 0) && res.map(([n]) => n).join() === KS.map((k) => P + k).join(),
    'every leg under the budget runs and passes, its result kept in the run\'s own order', r.out + r.err);
  // hold.log in the order of its appends: a leg's end is written before it exits, fg starts the next leg after that
  const events = (fs.existsSync(HOLD_LOG) ? fs.readFileSync(HOLD_LOG, 'utf8').trim().split('\n') : []).map((l) => l.split(' ')).map(([ms, what, k]) => ({ ms: +ms, what, k }));
  // the order fg launched the legs in, from its own record (a child's start line can be written out of that order)
  const order = (fs.existsSync(LAUNCHES) ? fs.readFileSync(LAUNCHES, 'utf8').trim().split('\n') : []).map((l) => JSON.parse(l).argv)
    .map((a) => a[a.findIndex((x) => /hold\.js$/.test(x)) + 1]).filter((k) => k in NEED);
  let held = 0, most = 0;
  for (const e of events) { held += (e.what === 'start' ? 1 : -1) * NEED[e.k]; most = Math.max(most, held); }
  t.check(events.length === 14 && most <= 4, 'the browsers held at once never pass the width (k6, asking 9, holds the width)', 'most ' + most + ' ' + JSON.stringify(events));
  const before = (a, b) => order.indexOf(a) >= 0 && order.indexOf(a) < order.indexOf(b);
  t.check(order.length === 7 && order[0] === 'k6' && before('k5', 'k1'),
    'a leg wider than the share starts first, the longer of two first, before a narrower one with no hint', order.join());
  t.check(before('k4', 'k1') && before('k1', 'k2') && before('k2', 'k3'),
    'then the legs start longest first by the run\'s own hint (an unhinted leg before every hinted one; a shorter one ahead only into browsers a longer one cannot use; another run\'s hint moves nothing)', order.join());
  const firstEnd = events.findIndex((e) => e.what === 'end');
  t.check(events.findIndex((e) => e.what === 'start' && e.k === 'k0') >= 0 && events.findIndex((e) => e.what === 'start' && e.k === 'k0') < firstEnd,
    'a leg holding no browser starts at once, the shortest by its hint though it is, while the width is full', JSON.stringify(events));
  const hint = JSON.parse(fs.readFileSync(path.join(TMP, 'fg-leg-work.json'), 'utf8'));
  t.check(KS.every((k) => Number.isFinite(hint[H + k])) && hint[H + 'k6'] < 900 && hint['gauntlet:' + P + 'k3'] === 99999 && !KS.some((k) => (P + k) in hint),
    'the hint is written back under the run\'s own keys: each leg\'s browser-seconds on this run, the other run\'s left alone', JSON.stringify(hint));
  r = node('console.log(C.shareOf(16, ' + JSON.stringify(KS.map((k) => P + k)) + ') + " " + C.shareOf(16, ' + JSON.stringify([P + 'k1', P + 'k4']) + ') + " " + C.shareOf(3, ' + JSON.stringify(KS.map((k) => P + k)) + '));');
  t.check(r.out === '5 16 1', 'the share: the width over the sharded legs side by side (at most four), at least one', r.out + r.err);

  // the table's own rules
  const errs = (legs) => L.tableErrors(legs).join(' | ');
  const ok = { name: 'x', in: ['gauntlet'], steps: [STEP('tests', 's.js')], headline: 'x' };
  const both = [ok, { ...ok, name: 'y', in: ['presuite'] }];
  t.check(errs(both) === '', 'a table whose runs each hold a leg can be run');
  t.check(/no run holds it/.test(errs([...both, { ...ok, name: 'idle', in: [] }])), 'a row no run schedules is refused');
  t.check(/named twice/.test(errs([...both, { ...ok }])), 'a name twice is refused');
  t.check(/unknown run "A"/.test(errs([...both, { ...ok, name: 'e', in: ['A'] }])), 'an unknown run is refused (a wave is no run)');
  t.check(/the presuite holds no leg/.test(errs([ok])), 'a run that holds no leg is refused');
  t.check(/a step is \{ suite \}/.test(errs([...both, { ...ok, name: 's', steps: [{ cwd: 'elsewhere', script: 's.js', args: [] }] }])),
    'a step with an unknown cwd is refused');
  t.check(/a step's `in` names some of its row's runs/.test(errs([...both, { ...ok, name: 'si', steps: [STEP('tests', 's.js'), { ...STEP('tests', 's.js'), in: ['presuite'] }] }])),
    'a step whose `in` names a run its row is not in is refused');
  t.check(/the presuite runs none of its steps/.test(errs([...both, { ...ok, name: 'sn', in: ['gauntlet', 'presuite'], steps: [{ ...STEP('tests', 's.js'), in: ['gauntlet'] }] }])),
    'a row one of whose runs plays none of its steps is refused');
  t.check(/a step is \{ suite \}/.test(errs([...both, { ...ok, name: 'a', steps: [{ ...STEP('tests', 's.js'), alarm: 900 }] }])),
    'a step carrying an alarm is refused: fg bounds every step by its QUIET rule');
  t.check(/its browsers is a whole number/.test(errs([...both, { ...ok, name: 'b', browsers: -1 }])) && /its browsers is a whole number/.test(errs([...both, { ...ok, name: 'b', browsers: 1.5 }])),
    'a `browsers` that is no whole number is refused');
  t.check(errs([...both, { ...ok, name: 'b', browsers: 0 }]) === '' && L.browsersOf({ ...ok, browsers: 0 }, 5) === 0, 'a row may hold no browser (`browsers: 0`)');
  t.check(/its browsers is a whole number/.test(errs([...both, { ...ok, name: 'pr', in: ['presuite', 'gauntlet'], browsers: { presuite: 8, gauntlet: 0 } }])),
    'a `browsers` per run is refused: a row holds one number in every run');
  t.check(/a sharded row takes its shards/.test(errs([...both, { ...ok, name: 'c', browsers: 2, steps: [STEP('tests', 's.js', '--shards={SHARDS}')] }])),
    'a `browsers` on a sharded row is refused');
  t.check(L.isSharded({ steps: [{ suite: ['--shards={SHARDS}'] }] }) && !L.isSharded(ok) && L.browsersOf(ok, 5) === 1 && L.browsersOf({ ...ok, browsers: 3 }, 5) === 3 &&
    L.browsersOf({ steps: [STEP('tests', 's.js', '--pool={SHARDS}')] }, 5) === 5, 'a row\'s browsers: its shards when sharded, else its `browsers` (1 by default)');
  t.check(L.browsersOf(L.legNamed('selftests'), 2) === 2, 'the self-test leg holds the browsers its pool fills, no more');
  t.check(/unknown placeholder \{GATE_SHARDS\}/.test(errs([...both, { ...ok, name: 'p', steps: [STEP('tests', 's.js', '{GATE_SHARDS}')] }])), 'an unknown placeholder is refused');
  t.check(/\{BUILD_FLAGS\} is a word of its own/.test(errs([...both, { ...ok, name: 'p', steps: [STEP('tests', 's.js', '--x={BUILD_FLAGS}')] }])), '{BUILD_FLAGS} inside a word is refused');
  t.check(JSON.stringify(L.expandArgs(['a{SHARDS}', '{BUILD_FLAGS}', 'z'], 3, ['--profile', 'dev'])) === '["a3","--profile","dev","z"]' &&
    JSON.stringify(L.expandArgs(['{BUILD_FLAGS}'], 3)) === '[]', 'expandArgs: {SHARDS} in a word, {BUILD_FLAGS} spread (none given, none)');
  t.check(/its failLine is no regular expression/.test(errs([...both, { ...ok, name: 'f', failLine: '(' }])), 'a fail line that is no regular expression is refused');
  // a failed leg's diagnostic: { from, arg } on a row of one script step, its `from` naming what failed by its first group
  const diag = { from: '^FAILED (\\S+)$', arg: '--only=' };
  t.check(errs([...both, { ...ok, name: 'd', diagnostic: diag }]) === '', 'a row of one script step may say how its diagnostic replays what failed');
  t.check(/its diagnostic is \{ from, arg \}/.test(errs([...both, { ...ok, name: 'd', diagnostic: { ...diag, also: 1 } }])) &&
    /its diagnostic is \{ from, arg \}/.test(errs([...both, { ...ok, name: 'd', diagnostic: { from: diag.from } }])), 'a diagnostic is { from, arg }, nothing else');
  t.check(/first group names what failed/.test(errs([...both, { ...ok, name: 'd', diagnostic: { ...diag, from: '^FAILED \\S+$' } }])) &&
    /first group names what failed/.test(errs([...both, { ...ok, name: 'd', diagnostic: { ...diag, from: '(' } }])),
    'a diagnostic whose `from` captures nothing, or is no regular expression, is refused');
  t.check(/its diagnostic's `arg` is a flag ending in =/.test(errs([...both, { ...ok, name: 'd', diagnostic: { ...diag, arg: '--only' } }])),
    'a diagnostic\'s `arg` is a flag ending in =');
  t.check(/a row with a diagnostic has one step, a script/.test(errs([...both, { ...ok, name: 'd', diagnostic: diag, steps: [STEP('tests', 's.js'), STEP('tests', 't.js')] }])) &&
    /a row with a diagnostic has one step, a script/.test(errs([...both, { ...ok, name: 'd', diagnostic: diag, steps: [{ suite: ['--shards={SHARDS}'] }] }])),
    'a diagnostic on a row of two steps, or on a suite step, is refused (a suite replay stays whole)');
  const lines = ['FAILED b', '  FAILED c', 'FAILED a', 'PASS d', 'FAILED b'];
  t.check(JSON.stringify(L.diagnosticArgs({ ...ok, diagnostic: diag }, lines)) === '["--only=b,a"]',
    'diagnosticArgs: every name its first group captured, once each, in the order the log gave them, as one argument');
  t.check(L.diagnosticArgs({ ...ok, diagnostic: diag }, ['PASS d', '']).length === 0 && L.diagnosticArgs(ok, lines).length === 0,
    'diagnosticArgs: none for a log that names nothing, or a row with no diagnostic (the leg replays whole)');
  t.check(/no regular expression/.test(errs([...both, { ...ok, name: 'h', headline: '(' }])), 'a headline that is no regular expression is refused');
  t.check(/an argument is a non-empty string/.test(errs([...both, { ...ok, name: 'g', steps: [STEP('tests', 's.js', '')] }])),
    'an empty argument is refused (a tab-separated row would drop it)');
  t.check(/its passLine is a non-empty line with no tab/.test(errs([...both, { ...ok, name: 'l', passLine: 'APPS\tOK' }])), 'a tab in a pass line is refused');
  t.check(/a script is a path with no tab/.test(errs([...both, { ...ok, name: 'k', steps: [STEP('tests', 'my script.js')] }])), 'a script path with a space is refused');
  t.check(/its passLine is plain text/.test(errs([...both, { ...ok, name: 'q', passLine: 'APPS OK.' }])),
    'a pass line holding a regular-expression character is refused: fg searches the log for it as written');

  // the REAL table
  t.check(L.tableErrors().length === 0, 'the real table can be run', L.tableErrors().join(' | '));
  const tests = path.resolve(FIZZYGUM, '..', 'Fizzygum-tests');
  const missing = L.LEGS.flatMap((r) => r.steps.filter((s) => s.script).map((s) => path.join(s.cwd === 'tests' ? tests : FIZZYGUM, s.script)))
    .filter((f) => !fs.existsSync(f));
  t.check(missing.length === 0, 'every step\'s script exists', missing.join(' '));
  // an audited suite empties its audit dir, <out>/<gate>, as it starts (Fizzygum-tests/scripts/lib/audited-suite.js
  // runAuditedSuite), and the packer starts a run's legs when it chooses: two legs of one run that play one audited gate
  // are handed an --out= each, or the one starting second empties the buckets the other is about to read
  const audited = (s) => /require\('\.\.?\/lib\/audited-suite'\)/.test(fs.readFileSync(path.join(s.cwd === 'tests' ? tests : FIZZYGUM, s.script), 'utf8'));
  const outOf = (s) => (s.args.find((a) => a.startsWith('--out=')) || '--out=').slice('--out='.length) || '.scratch';
  const sharedAuditDirs = (legs) => L.RUNS.flatMap((run) => {
    const legsOf = new Map();
    for (const r of legs.filter((x) => x.in.includes(run))) {
      for (const s of r.steps.filter((x) => x.script && L.stepRunsIn(x, run) && audited(x))) {
        const dir = run + ': ' + s.script + ' under ' + outOf(s);
        legsOf.set(dir, [...(legsOf.get(dir) || []), r.name]);
      }
    }
    return [...legsOf].filter(([, names]) => new Set(names).size > 1).map(([dir, names]) => dir + ' (' + names.join(', ') + ')');
  });
  t.check(sharedAuditDirs(L.LEGS).length === 0, 'no two legs of one run play one audited gate into one audit dir', sharedAuditDirs(L.LEGS).join(' | '));
  const oneDir = L.LEGS.map((r) => (r.name !== 'apihold' ? r : { ...r, steps: r.steps.map((s) => ({ ...s, args: s.args.filter((a) => !a.startsWith('--out=')) })) }));
  t.check(sharedAuditDirs(oneDir).join() === 'gauntlet: scripts/scripting-api-gate.js under .scratch (script, apihold)',
    'the hold handed no --out= of its own is seen: it and the script leg play the gate into one audit dir', sharedAuditDirs(oneDir).join(' | '));
  const { VERBS } = require('./fg-verbs');
  const verbs = L.LEGS.filter((r) => r.verb).map((r) => r.verb).filter((v) => !Object.prototype.hasOwnProperty.call(VERBS, v));
  t.check(verbs.length === 0, 'every verb a row names is a verb fg defines', verbs.join(' '));
  // the two rows that say how their diagnostic replays, each read off the very line its program prints
  const runner = fs.readFileSync(path.join(__dirname, 'run-selftests.js'), 'utf8');
  const fileLine = (token) => `  ${token}  Fizzygum-tests/scripts/x-selftest-headless.js  (exit 1, 3.2s)`;
  t.check(runner.includes("rules.declare(['SELFTEST_FAILED', 'SELFTEST_NO_VERDICT', 'SELFTEST_VACUOUS']);") &&
    runner.includes('`  ${token}  ${rel(f)}  (exit ') && runner.includes('only=[^,]+(,[^,]+)*') &&
    ['SELFTEST_FAILED', 'SELFTEST_NO_VERDICT', 'SELFTEST_VACUOUS'].every((k) => JSON.stringify(L.diagnosticArgs(L.legNamed('selftests'), [fileLine(k)])) === '["--only=Fizzygum-tests/scripts/x-selftest-headless.js"]') &&
    L.diagnosticArgs(L.legNamed('selftests'), ['      ' + fileLine('SELFTEST_FAILED'), '  PASS  Fizzygum/buildSystem/y-selftest-headless.js — 3 cases (1s)']).length === 0,
    'the self-test leg\'s diagnostic reads the line run-selftests.js prints for each of its three failures of a file (not one a file printed, indented), and replays them by its --only=');
  const gate = fs.readFileSync(path.join(tests, 'scripts/scripting-api-gate.js'), 'utf8');
  const hold = L.legNamed('apihold');
  t.check(gate.includes("console.log('  [' + (++done) + '/' + keys.length + '] ' + key + ': ' + r.said);") && gate.includes("said: 'noticed by ' + caught[0]") &&
    gate.includes("'--keys=': 'value'") &&
    JSON.stringify(L.diagnosticArgs(hold, ['  [1/3] Widget.position: noticed by SystemTest_a', '  [2/3] PaintWdgt.@stroke: UNNOTICED by SystemTest_b, SystemTest_c',
      '  [3/3] X.y: the replay measured nothing (exit 2)'])) === '["--keys=PaintWdgt.@stroke,X.y"]',
    'the hold\'s diagnostic reads the gate\'s progress line, holding again every call not seen noticed (unnoticed, or measuring nothing) by its --keys=');
  const commitPoint = fs.readFileSync(path.join(__dirname, 'fg-commit-point.js'), 'utf8');
  const nodeAtOnce = Math.max(require('./run-selftests').NODE_POOL, require('./run-gates').POOL);
  t.check(L.browsersOf(L.legNamed('static'), 4) === nodeAtOnce && commitPoint.includes('const BUILD_VIOLATION = /' + L.legNamed('static').failLine + '/;'),
    'the static leg holds the node processes it runs at once (run-selftests.js NODE_POOL, run-gates.js POOL), in every run, ' +
    'and fails on what fg fails a build on (its failLine is fgBuild\'s BUILD_VIOLATION)',
    `${JSON.stringify(L.legNamed('static').browsers)}, ${nodeAtOnce} at once`);
  t.check(commitPoint.includes('const need = (n) => Math.min(width, L.browsersOf(L.legNamed(n), shards));'),
    'the budget reads a row\'s browsers from its row (browsersOf), the width at most');
  // THE WIDTH: every core the machine has (a fg whose environment names no FG_WIDTH), or FG_WIDTH=<n> by hand
  const widthOf = (env) => Number((/^W (\d+)$/m.exec(node('console.log("W " + C.budgetWidth());', env).out) || [])[1]);
  t.check(widthOf({}) === Math.max(2, os.cpus().length) && widthOf({ FG_WIDTH: '5' }) === 5,
    'the width is every core the machine has (os.cpus()), FG_WIDTH=<n> by hand', `${widthOf({})} of ${os.cpus().length} cores`);
  t.check((commitPoint.match(/fgBuild\(args, \{ deferGates: true \}\)/g) || []).length === 3 && commitPoint.includes("newRun('presuite', args)") &&
    commitPoint.includes("newRun('gauntlet', args)") && commitPoint.includes("runLeg(n, {}, budgetWidth(), 'gauntlet', args)"),
    'every run builds with its gates deferred, and hands its build flags to its legs (the parallel paths and the serial one)');
  for (const use of ["require('./legs')", "tableNames('presuite')", "tableNames('gauntlet')",
    'await runPacked(run, all, width, shards);', 'await runPacked(run, p.names, width, shards);', 'legsAllRan(run, all);',
    'legsAllRan(run, p.names);', 'L.legNamed(name)', 'for (const n of all) {']) {
    t.check(commitPoint.includes(use), 'fg reads its legs from the table: `' + use + '`');
  }
} finally {
  fs.rmSync(temp, { recursive: true, force: true });

}
t.done();

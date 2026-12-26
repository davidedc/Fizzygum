'use strict';
// fg-gauntlet-selftest-headless.js — `fg gauntlet` end to end, through the REAL entry point (Fizzygum/fg) and fg's real
// modules, copied into a temp workspace beside a small leg table whose steps are tiny node scripts, a stand-in build, a
// stand-in profile reader (its browser kill is the real one, which touches no browser in use, so this self-test runs in
// the gauntlet's own `selftests` leg, beside the run's suites). fg's logs and verdicts go to the copy's own temp
// directory through its FG_TMP test rail. It holds the worst outcome the port could have — a run that says OK when a
// leg failed — to every path a verdict takes: a green run is OK; a failing leg FAILS the run whether its diagnostic run
// alone fails too (FAIL) or passes (FAIL(passed-alone): never a pass), what its log says it wrote kept beside its log
// before it runs alone (never a path outside the tests repo's .scratch/), a row that says how replaying only what its
// run's log named as failed (given those names), one whose log names nothing replaying whole; an exit 3 is a FAIL like any other, in the run and
// on the serial path; a leg whose pass line is missing FAILS; a leg whose
// log stops growing FAILS under the QUIET rule with its tree killed, and one that keeps printing past it passes; the
// budget gives a sharded leg its share; each run orders its legs by its OWN hints, never another run's (a presuite
// between two gauntlets does not move the gauntlet's order); a broken table and a failing build refuse or fail before any leg runs; a run
// builds with its gates deferred (`fg build` never does), and its static leg — holding the 8 node processes it runs, given the run's build
// flags — fails the run when it fails, its exit or a count of violations in its log alike; a leg the
// run never started is impossible by the table (legs-selftest.js holds NEVER-RAN). Then the plan's DRILLS, standing (its §7 steps 6 and 9):
// a SIGTERM mid-run is INTERRUPTED (143) with no process of the run left; after a SIGKILL `fg status` says STALE and
// `fg killz` kills what the dead run left; a second long operation is REFUSED (its verdict says so); an error thrown in fg
// is INVALID (2); a leg table that cannot even load is REFUSED with its verdict; the build's ceiling fails a hanging build;
// a closed stdout does not end the run. (docs/archive/fg-node-port-plan.md §7 steps 6 and 9.) And a known CPU hog on the
// machine (a canned reading, FG_HOGS_FILE) is named with its fix by the PRE-FLIGHT and by `fg status`, the verdict the run's own;
// the legacy screensaver, at any CPU, REFUSES the run before it builds.
const fs = require('fs');
const os = require('os');
const path = require('path');
const { spawn, spawnSync } = require('child_process');
const t = require('./lib/selftest-verdict').cases('fg-gauntlet');

const FZ_REAL = path.resolve(__dirname, '..');
const temp = fs.mkdtempSync(path.join(os.tmpdir(), 'fg-gauntlet-selftest-'));
const FZ = path.join(temp, 'Fizzygum'), FT = path.join(temp, 'Fizzygum-tests'), TMP = path.join(temp, 'tmp');
const write = (p, text, mode) => { fs.mkdirSync(path.dirname(p), { recursive: true }); fs.writeFileSync(p, text); if (mode) fs.chmodSync(p, mode); };
// fg's own modules; NOT the build-inputs reader `fg status` asks, so every case holds that fg loads without it (a drill
// below stands one in)
for (const f of ['fg', 'buildSystem/fg-commit-point.js', 'buildSystem/fg-verbs.js', 'buildSystem/lib/fg-supervisor.js', 'buildSystem/lib/machine-hogs.js', 'buildSystem/lib/leftover-browsers.js']) write(path.join(FZ, f), fs.readFileSync(path.join(FZ_REAL, f), 'utf8'));
// the stand-in build notes the arguments fg gave it
const BUILD_ARGV = path.join(temp, 'build.argv');
write(path.join(FZ, 'build_it_please.sh'), '#!/bin/sh\nprintf "%s\\n" "$*" > ' + JSON.stringify(BUILD_ARGV) + '\necho "[selftests] OK"\n[ -f "$FG_FAKE_BUILD_FAILS_FILE" ] && exit 1\n[ -f "$FG_FAKE_BUILD_HANGS_FILE" ] && sleep 30\necho "done!!!"\n', 0o755);
// the stand-in profile reader: the calls fg's commit point makes, in-process, answering a dev profile that ships the
// harness page
const PROFILE = path.join(FZ, 'buildSystem/lib/profile.js');
const PROFILE_STAND_IN = "module.exports = { inDirectory: (dir, fn) => fn(),\n" +
  "  profileForBuild: () => ({ profile: { name: 'dev', shipsHarnessEntry: true } }), finishCommandLine: () => {} };\n";
write(PROFILE, PROFILE_STAND_IN);
// a step: prints its name and the arguments after it, then does what the file named by its argument says (an exit code,
// "hang" — silent, its child alive —, "talk" — a line every 300 ms for 3.3 s, then exit 0 —, "nopass", "violation" — a
// count of violations printed, then exit 0)
write(path.join(FT, 'scripts/step.js'), `
const fs = require('fs');
const [name] = process.argv.slice(2);
const plan = fs.existsSync(process.env.FG_FAKE_PLAN_FILE) ? JSON.parse(fs.readFileSync(process.env.FG_FAKE_PLAN_FILE, 'utf8')) : {};
const count = process.env.FG_FAKE_PLAN_FILE + '.' + name;
const n = fs.existsSync(count) ? Number(fs.readFileSync(count, 'utf8')) : 0;
fs.writeFileSync(count, String(n + 1));
const what = [].concat(plan[name] === undefined ? 0 : plan[name]);
const now = what[Math.min(n, what.length - 1)];
console.log(now === 'nopass' ? name + ' ran, no verdict line' : name + ' ran: STEP OK');
console.log(name + ' given:' + process.argv.slice(3).map((a) => ' ' + a).join(''));
if (String(now).startsWith('writes:')) {
  const p = require('path'), dir = p.join(__dirname, '..', '.scratch', name + '-out'), suiteLog = p.join(__dirname, '..', '.scratch', name + '-suiterun.log');
  fs.mkdirSync(dir, { recursive: true });
  fs.writeFileSync(p.join(dir, 'run.txt'), 'run ' + (n + 1));
  fs.writeFileSync(suiteLog, 'run ' + (n + 1));
  console.log(name + ': writes ' + dir);
  console.log(name + ': writes ' + suiteLog);
  console.log(name + ': writes ' + __dirname);
  process.exit(Number(String(now).slice('writes:'.length)));
}
if (now === 'violation') { console.log(name + ': 3 violations'); process.exit(0); }
else if (now === 'talk') { let k = 0; const i = setInterval(() => { console.log(name + ' advancing ' + (++k)); if (k === 11) { clearInterval(i); process.exit(0); } }, 300); }
else if (now === 'hang') {
  const g = require('child_process').spawn(process.execPath, ['-e', 'setInterval(() => {}, 1000)'], { stdio: 'ignore' });
  fs.appendFileSync(process.env.FG_FAKE_PLAN_FILE + '.pids', process.pid + ' ' + g.pid + '\\n');
  setInterval(() => {}, 1000);
}
else process.exit(now === 'nopass' ? 0 : now);
`);
write(path.join(FT, 'scripts/run-all-headless.js'), "console.log('suite ' + process.argv.slice(2).join(' ') + '\\nwall-clock 1s');\n");
const STEP = (name, ...more) => ({ cwd: 'tests', script: 'scripts/step.js', args: [name, ...more] });
// three sharded legs (the suite, audit, lone): at a width of 8 each gets 8 / 3 = 2 shards in the gauntlet; the presuite's
// one sharded leg gets the width
const TABLE = [
  { name: 'suite', in: ['gauntlet', 'presuite'], steps: [{ suite: ['--shards={SHARDS}'] }], headline: 'wall-clock' },
  { name: 'gate', in: ['gauntlet'], steps: [STEP('gate')], headline: 'STEP', passLine: 'STEP OK' },
  { name: 'audit', in: ['gauntlet'], steps: [STEP('audit', '--shards={SHARDS}')], headline: 'STEP' },
  { name: 'lone', in: ['gauntlet'], steps: [STEP('lone', '--shards={SHARDS}')], headline: 'STEP' },
  { name: 'last', in: ['gauntlet'], steps: [STEP('last')], headline: 'STEP' },
];
const legsCode = fs.readFileSync(path.join(FZ_REAL, 'buildSystem/legs.js'), 'utf8');
const table = (rows) => {
  const a = legsCode.indexOf('\nconst LEGS = [\n'), b = legsCode.indexOf('\n];\n', a);
  write(path.join(FZ, 'buildSystem/legs.js'), legsCode.slice(0, a) + '\nconst LEGS = ' + JSON.stringify(rows) + ';\n' + legsCode.slice(b + 4));
};
table(TABLE);
// the build's gates as a run's leg (legs.js's static row): its 8 node processes, the run's build flags, fgBuild's violation count
const STATIC = { name: 'static', in: ['gauntlet', 'presuite'], browsers: 8, steps: [STEP('static', '{BUILD_FLAGS}')], headline: 'STEP', failLine: '[1-9][0-9]* violation' };

let runNo = 0;
// one `fg gauntlet` (or another verb) through the real entry point; `plan` says what each step does; `keepTmp` keeps
// the temp directory (and the hint file in it) from the run before. The QUIET rule's bound is fg's own, 600 s, in every
// case but the two that are about it (QUIET_2S, QUIET_3S): a bound of seconds on every step of every case would make
// each a verdict on how soon the machine starts a program (1.2 s to a program's first line, beside a suite at dpr 2,
// 2026-12-26; a step that starts 2.6 s late under a 2-s bound fails whichever case it is in).
const QUIET_2S = { FG_QUIET_SECS: '2' }, QUIET_3S = { FG_QUIET_SECS: '3' };
// How long a whole fg is waited for, in every case and drill: far past any loaded machine's time (a fake gauntlet that
// ends in half a second alone took 19 s beside suites at dpr 2, 2026-12-26), so that it names a fg that never ends by
// its case and is no measure of one that does; under run-selftests.js's own bound on a silent file (600 s).
const HANG_MS = 120000;
function fg(args, plan = {}, extraEnv = {}, { keepTmp = false } = {}) {
  if (!keepTmp) fs.rmSync(TMP, { recursive: true, force: true });
  fs.mkdirSync(TMP, { recursive: true });
  const planFile = path.join(temp, `plan-${++runNo}.json`);
  fs.writeFileSync(planFile, JSON.stringify(plan));
  const r = spawnSync(process.execPath, [path.join(FZ, 'fg'), ...args], { encoding: 'utf8', timeout: HANG_MS,
    env: { PATH: process.env.PATH, HOME: process.env.HOME, FG_TEST_RAILS: '1', FG_TMP: TMP, FG_FAKE_PLAN_FILE: planFile, FG_WIDTH: '8', ...extraEnv } });
  let verdict = '';
  try { verdict = fs.readFileSync(path.join(TMP, `fg-${args[0]}.verdict`), 'utf8').trim(); } catch (e) { /* none */ }
  return { status: r.status, out: r.stdout + r.stderr, verdict };
}
const log = (leg) => { try { return fs.readFileSync(path.join(TMP, `fg-${leg}.log`), 'utf8'); } catch (e) { return ''; } };
const alive = (pid) => { try { process.kill(pid, 0); return true; } catch (e) { return e.code === 'EPERM'; } };
const pidsOf = (n) => { try { return fs.readFileSync(path.join(temp, `plan-${n}.json.pids`), 'utf8').split(/\s+/).filter(Boolean).map(Number); } catch (e) { return []; } };
const sleep = (ms) => new Promise((res) => setTimeout(res, ms));
const ENV = (planFile, extra = {}) => ({ PATH: process.env.PATH, HOME: process.env.HOME, FG_TEST_RAILS: '1', FG_TMP: TMP, FG_FAKE_PLAN_FILE: planFile, FG_WIDTH: '8', ...extra });
// one fg in the background, for the drills: → { child, done, planNo }
function fgStart(args, plan = {}, extra = {}, opts = {}) {
  fs.rmSync(TMP, { recursive: true, force: true });
  fs.mkdirSync(TMP, { recursive: true });
  const planFile = path.join(temp, `plan-${++runNo}.json`);
  fs.writeFileSync(planFile, JSON.stringify(plan));
  const child = spawn(process.execPath, [path.join(FZ, 'fg'), ...args], { env: ENV(planFile, extra), stdio: ['ignore', opts.pipe ? 'pipe' : 'ignore', 'ignore'] });
  const done = new Promise((res) => child.on('exit', (code, signal) => res({ code, signal })));
  return { child, done, planNo: runNo, planFile };
}
async function untilStepRuns(r) { for (const t0 = Date.now(); Date.now() - t0 < HANG_MS && pidsOf(r.planNo).length < 2;) await sleep(100); await sleep(300); }
// until fg has RECORDED the hung step: a `child=` line of its `.running` file names the step's pid. That line is all a
// dead run leaves for `fg killz` to go by, and fg writes it when its first `ps` snapshot after the spawn returns: a
// second and more on a loaded machine, by when the step itself has long said that it runs.
async function untilStepRecorded(r) {
  await untilStepRuns(r);
  const recorded = () => fs.readdirSync(TMP).filter((n) => /^fg-gauntlet\.\d+\.running$/.test(n))
    .some((n) => new RegExp(`^child=${pidsOf(r.planNo)[0]} `, 'm').test(fs.readFileSync(path.join(TMP, n), 'utf8')));
  for (const t0 = Date.now(); Date.now() - t0 < HANG_MS && !recorded();) await sleep(100);
}
const verdictOf = (cmd) => { try { return fs.readFileSync(path.join(TMP, `fg-${cmd}.verdict`), 'utf8').trim(); } catch (e) { return ''; } };
// p, or 'timeout' past ms; its timer is cleared once p settles (left pending, it would hold this process open that long
// after its last case)
const within = (p, ms) => { let timer; return Promise.race([p, new Promise((res) => { timer = setTimeout(() => res('timeout'), ms); })]).finally(() => clearTimeout(timer)); };

try {
  let r = fg(['gauntlet']);
  t.check(r.status === 0 && /^GAUNTLET EXIT=0 OK — suite:PASS\(\d+s\) gate:PASS\(\d+s\) audit:PASS\(\d+s\) lone:PASS\(\d+s\) last:PASS\(\d+s\) total=\d+s/.test(r.verdict),
    'a green gauntlet: exit 0, every leg PASS in table order', r.verdict + '\n' + r.out.slice(-600));
  t.check(/suite --shards=2 --shards=8/.test(log('suite')) && /fg-leg: gate rc=0 \d+s\n$/.test(log('gate')) && /under a budget of 8 browsers, 2 to each sharded leg/.test(r.out),
    'a suite leg at the budget\'s share, 8 browsers over 3 sharded legs (fg\'s --shards=<width> last); each log ends with its fg-leg stamp', log('suite') + log('gate') + r.out.slice(0, 600));

  r = fg(['gauntlet'], { lone: 1 });
  t.check(r.status === 1 && /^GAUNTLET EXIT=1 FAILED — .* lone:FAIL /.test(r.verdict) && /lone FAILED in the run \(rc=1\)/.test(r.out) &&
    /--- lone failed alone too ---/.test(r.out),
    'a leg that fails, and fails its diagnostic run alone too: the gauntlet FAILS (exit 1), its tally FAIL', r.verdict);
  r = fg(['gauntlet'], { lone: [1, 0] });
  t.check(r.status === 1 && /^GAUNTLET EXIT=1 FAILED — .* lone:FAIL\(passed-alone\) /.test(r.verdict) &&
    /✗ lone: FAILED in the run, PASSED alone — a load-sensitive fault to find, never a pass/.test(r.out),
    'a leg that fails in the run and passes alone: the gauntlet FAILS (exit 1), its tally FAIL(passed-alone) — a retry never turns a run green', r.verdict);
  // what a failed leg's programs wrote, each path named by a `<program>: writes <path>` line, is moved beside its kept log
  // before it runs alone (which writes the same paths again); a path outside the tests repo's .scratch/ never moves
  const KEPT = path.join(TMP, 'fg-lone.parallel-fail.kept');
  const runOf = (f) => { try { return fs.readFileSync(f, 'utf8'); } catch (e) { return 'none'; } };
  const kept = () => { try { return fs.readdirSync(KEPT).sort().join(); } catch (e) { return 'none'; } };
  r = fg(['gauntlet'], { lone: ['writes:1', 'writes:0'] });
  t.check(r.status === 1 && /lone:FAIL\(passed-alone\) /.test(r.verdict) && runOf(path.join(KEPT, 'lone-out', 'run.txt')) === 'run 1' &&
    runOf(path.join(KEPT, 'lone-suiterun.log')) === 'run 1' && runOf(path.join(FT, '.scratch', 'lone-out', 'run.txt')) === 'run 2' &&
    r.out.includes('what it wrote at ' + KEPT),
    'a failed leg that passes alone: what its log says it wrote (a dir, a log) kept beside its log, the alone run\'s in its place, the verdict line naming the kept dir',
    r.verdict + '\n' + runOf(path.join(KEPT, 'lone-out', 'run.txt')) + ' / ' + runOf(path.join(FT, '.scratch', 'lone-out', 'run.txt')) + '\n' + r.out.slice(-500));
  t.check(fs.existsSync(path.join(FT, 'scripts', 'step.js')) && kept() === 'lone-out,lone-suiterun.log',
    'a path a log names outside the tests repo\'s .scratch/ is never moved (a log is not a list of what fg may take)', kept());
  r = fg(['gauntlet'], { lone: ['writes:1', 'writes:1'] });
  t.check(r.status === 1 && /lone:FAIL /.test(r.verdict) && runOf(path.join(KEPT, 'lone-out', 'run.txt')) === 'run 1' &&
    r.out.includes('what it wrote in the run: ' + KEPT),
    'a failed leg that fails alone too: what the run wrote is kept and named the same way', r.verdict + '\n' + r.out.slice(-500));
  r = fg(['gauntlet'], { audit: 3 }, { FG_GAUNTLET_SERIAL: '1' });
  t.check(r.status === 1 && /^GAUNTLET EXIT=1 FAILED — .* audit:FAIL /.test(r.verdict), 'the serial path: an exit 3 is a FAIL like any other', r.verdict);
  r = fg(['gauntlet'], { audit: [3, 3] });
  t.check(r.status === 1 && /audit:FAIL /.test(r.verdict), 'an exit 3 (an audited gate\'s, once read as an infra flake) is a FAIL like any other', r.verdict);
  r = fg(['gauntlet'], { audit: [3, 0] });
  t.check(r.status === 1 && /audit:FAIL\(passed-alone\) /.test(r.verdict), 'an exit 3 that passes alone is FAIL(passed-alone), never a pass', r.verdict);
  r = fg(['gauntlet'], { gate: 'nopass' });
  t.check(r.status === 1 && /gate:FAIL/.test(r.verdict), 'a leg that exits 0 without its pass line FAILS', r.verdict);

  // a known CPU hog: named with its fix, before the build and in `fg status`; the verdict stays the run's own
  const HOGS = path.join(temp, 'hogs.json');
  fs.writeFileSync(HOGS, JSON.stringify({ ps: '  98018 143.1 /S/mds_stores\n',
    mdutil: '/:\n\tIndexing enabled.\n/Volumes/WD 10TB:\n\tError: unexpected indexing state.  kMDConfigSearchLevelTransitioning\n' }));
  r = fg(['presuite'], {}, { FG_HOGS_FILE: HOGS });
  t.check(r.status === 0 && /^PRESUITE EXIT=0 OK/.test(r.verdict) && /⚠ PRE-FLIGHT: Spotlight is stuck on "\/Volumes\/WD 10TB"/.test(r.out) &&
    /   fix: sudo mdutil -X "\/Volumes\/WD 10TB" && sudo mdutil -i off "\/Volumes\/WD 10TB"/.test(r.out) && /⚠ PRE-FLIGHT: Spotlight is using 143 % of a core/.test(r.out),
    'a hog on the machine: the PRE-FLIGHT names it with its fix, and the run\'s verdict is its own', r.verdict + '\n' + r.out.slice(0, 900));
  r = fg(['status'], {}, { FG_HOGS_FILE: HOGS });
  t.check(/  machine: ⚠ Spotlight is stuck on "\/Volumes\/WD 10TB"/.test(r.out) && /           fix: sudo mdutil -X/.test(r.out), '`fg status` names the hog and its fix', r.out);
  r = fg(['status']);
  t.check(/  machine: no known CPU hog/.test(r.out) && !/machine: ⚠/.test(r.out), '`fg status` with no hog says so', r.out);
  // the legacy screensaver BLOCKS, at any CPU: no long operation starts beside it, its kill in the refusal, the verdict
  // REFUSED; nothing is built; the lock is let go (the next run starts)
  const SAVER = path.join(temp, 'saver.json');
  fs.writeFileSync(SAVER, JSON.stringify({ ps: '  4242  0.0 /S/legacyScreenSaver-x86_64\n', mdutil: '' }));
  fs.rmSync(BUILD_ARGV, { force: true });
  r = fg(['presuite'], {}, { FG_HOGS_FILE: SAVER });
  t.check(r.status === 2 && /^PRESUITE EXIT=2 REFUSED — the legacy screensaver is running at 0 % \(legacyScreenSaver-x86_64, pid 4242\)/.test(r.verdict) &&
    /fg presuite: REFUSED — the legacy screensaver is running at 0 %.*no long operation starts beside it\. Fix: kill 4242/.test(r.out) && !fs.existsSync(BUILD_ARGV),
    'the legacy screensaver running, even at 0 %: the run is REFUSED (exit 2) before it builds, the kill in the refusal, the verdict REFUSED', r.verdict + '\n' + r.out.slice(0, 600));
  r = fg(['presuite'], {}, {}, { keepTmp: true });
  t.check(r.status === 0 && /^PRESUITE EXIT=0 OK/.test(r.verdict), 'the screensaver gone: the next run starts (the refused one let its lock go)', r.verdict + '\n' + r.out.slice(0, 400));
  r = fg(['status'], {}, { FG_HOGS_FILE: SAVER });
  t.check(/  machine: ⚠ the legacy screensaver is running at 0 %/.test(r.out) && /fix: kill 4242/.test(r.out), '`fg status` names it and its kill', r.out);
  // (the verdict read is the hung leg's alone: a step of another leg that starts later than the bound is killed too,
  // and changes nothing asserted here)
  r = fg(['gauntlet'], { gate: 'hang' }, QUIET_2S);
  const hung = pidsOf(runNo);
  t.check(r.status === 1 && /gate:FAIL/.test(r.verdict) && /fg: quiet for 2 s \(its log did not grow\)/.test(log('gate')) && /fg-leg: gate rc=1 /.test(log('gate'))
    && hung.length >= 2 && hung.every((p) => !alive(p)),
    'a leg whose log stops growing: the QUIET rule kills its tree (the step AND its child), the leg FAILS (1: a leg with a pass line), the gauntlet FAILS', r.verdict + log('gate') + hung);
  // (a bound of 3 s: the talker's 3.3 s of lines outlast it, and every step of the run has 3 s to its first line)
  r = fg(['gauntlet'], { lone: 'talk' }, QUIET_3S);
  t.check(r.status === 0 && /^GAUNTLET EXIT=0 OK — /.test(r.verdict) && /lone advancing 11/.test(log('lone')) && !/fg: quiet/.test(log('lone')),
    'a leg that keeps printing runs past the QUIET bound to its end: no time limit cuts it', r.verdict + log('lone'));
  r = fg(['gauntlet'], { gate: 3 });
  t.check(r.status === 1 && /fg-leg: gate rc=1 /.test(log('gate')), 'a leg with a pass line whose step exits non-zero is 1, as bash made it', log('gate'));

  r = fg(['presuite']);
  t.check(r.status === 0 && /^PRESUITE EXIT=0 OK — suite:PASS\(\d+s\) total=\d+s/.test(r.verdict) && /suite --shards=8 --shards=8/.test(log('suite')),
    'the presuite: its legs, its one sharded leg given the whole width', r.verdict + log('suite'));

  // each run orders by its own hints: at a width of 1 the legs run one at a time, so the order they end in is the order
  // they started in. The gauntlet's hints rank its legs against the table's order; a presuite run between writes its
  // own hint for `suite` (a leg of both runs) and leaves the gauntlet's alone, and the gauntlet after it keeps its order.
  const WORK = path.join(TMP, 'fg-leg-work.json');
  const ended = (out) => (out.match(/^--- (\w+) \(rc=/gm) || []).map((l) => l.slice(4, -5)).join(' ');
  fs.rmSync(TMP, { recursive: true, force: true });
  fs.mkdirSync(TMP, { recursive: true });
  const seeded = { 'gauntlet:last': 50, 'gauntlet:lone': 40, 'gauntlet:audit': 30, 'gauntlet:gate': 20, 'gauntlet:suite': 10 };
  fs.writeFileSync(WORK, JSON.stringify(seeded));
  const pre = fg(['presuite'], {}, { FG_WIDTH: '1' }, { keepTmp: true });
  const workAfterPresuite = JSON.parse(fs.readFileSync(WORK, 'utf8'));
  const after = fg(['gauntlet'], {}, { FG_WIDTH: '1' }, { keepTmp: true });
  const work = JSON.parse(fs.readFileSync(WORK, 'utf8'));
  t.check(pre.status === 0 && Number.isFinite(workAfterPresuite['presuite:suite']) && Object.keys(seeded).every((k) => workAfterPresuite[k] === seeded[k])
    && after.status === 0 && ended(after.out) === 'last lone audit gate suite'
    && Object.keys(work).sort().join(' ') === 'gauntlet:audit gauntlet:gate gauntlet:last gauntlet:lone gauntlet:suite presuite:suite',
    'each run orders its legs by its own hints: a presuite writes `presuite:suite` and leaves the gauntlet\'s, and the gauntlet after it keeps its own order',
    [ended(after.out), JSON.stringify(workAfterPresuite), JSON.stringify(work)].join('\n'));
  r = fg(['gauntlet'], {}, { FG_GAUNTLET_SERIAL: '1' });
  t.check(r.status === 0 && /^GAUNTLET EXIT=0 OK — suite:PASS gate:PASS audit:PASS lone:PASS last:PASS \(/.test(r.verdict) && /suite --shards=8 --shards=8/.test(log('suite')),
    'the serial path: every leg, in table order, each given the whole width', r.verdict + log('suite'));

  // the build's gates beside the browsers: the run's build defers them, its static leg runs them with the run's build
  // flags, and fails the run as a failing build did; `fg build` gates as ever
  table([STATIC, ...TABLE]);
  const builtWith = () => { try { return fs.readFileSync(BUILD_ARGV, 'utf8').trim(); } catch (e) { return undefined; } };
  r = fg(['gauntlet']);
  t.check(r.status === 0 && /^GAUNTLET EXIT=0 OK — static:PASS\(\d+s\) suite:PASS/.test(r.verdict) && builtWith() === '--gates=defer'
    && /^static given:$/m.test(log('static')) && /build OK — done!!!, its gates deferred to the static leg/.test(r.out),
    'a run builds with its gates deferred, and its static leg (first in the tally) runs them', r.verdict + '\n' + builtWith() + '\n' + log('static'));
  r = fg(['presuite', '--profile', 'dev']);
  t.check(r.status === 0 && builtWith() === '--gates=defer --profile dev' && /^static given: --profile dev$/m.test(log('static')),
    'the static leg is given the flags the run built with', builtWith() + '\n' + log('static'));
  r = fg(['gauntlet'], { static: 1 });
  t.check(r.status === 1 && /^GAUNTLET EXIT=1 FAILED — static:FAIL suite:PASS/.test(r.verdict), 'a failing static leg FAILS the gauntlet', r.verdict);
  r = fg(['presuite'], { static: 'violation' });
  t.check(r.status === 1 && /^PRESUITE EXIT=1 FAILED — static:FAIL suite:PASS/.test(r.verdict),
    'a static leg whose log counts a violation, though it exits 0, FAILS the presuite (fgBuild\'s own check)', r.verdict + log('static'));
  r = fg(['gauntlet'], { static: 1 }, { FG_GAUNTLET_SERIAL: '1' });
  t.check(r.status === 1 && /^GAUNTLET EXIT=1 FAILED — static:FAIL suite:PASS/.test(r.verdict) && builtWith() === '--gates=defer',
    'the serial path: the static leg first, its failure the run\'s', r.verdict);
  r = fg(['build']);
  t.check(r.status === 0 && builtWith() === '' && /build OK — 0 violations, done!!!/.test(r.out), '`fg build` never defers the gates', builtWith() + r.out.slice(-300));
  table(TABLE);

  // a failed leg's diagnostic replays what its run's log names as failed (legs.js `diagnostic`), given those names, and
  // its tally is as ever, never a pass; a row whose log names nothing replays whole
  const DIAG = { name: 'diag', in: ['gauntlet'], steps: [STEP('diag', 'FAILED=b')], headline: 'STEP', diagnostic: { from: ' FAILED=(\\w+)', arg: '--only=' } };
  const WHOLE = { name: 'whole', in: ['gauntlet'], steps: [STEP('whole')], headline: 'STEP', diagnostic: { from: '^NAMED (\\w+)$', arg: '--only=' } };
  table([...TABLE, DIAG, WHOLE]);
  r = fg(['gauntlet'], { diag: [1, 0], whole: [1, 1] });
  t.check(r.status === 1 && / diag:FAIL\(passed-alone\) whole:FAIL /.test(r.verdict) && /^diag given: FAILED=b --only=b$/m.test(log('diag')) &&
    /diag FAILED in the run \(rc=1\) — running what failed \(--only=b\) again, alone/.test(r.out) &&
    /✗ diag: FAILED in the run, what failed PASSED alone — a load-sensitive fault to find, never a pass/.test(r.out),
    'a failed leg whose row says how replays only what its log named, given those names: passing alone, FAIL(passed-alone)', r.verdict + '\n' + log('diag'));
  t.check(/^whole given:$/m.test(log('whole')) && /whole FAILED in the run \(rc=1\) — running it again, alone/.test(r.out),
    'a failed leg whose log names nothing replays whole, given nothing more', log('whole'));
  r = fg(['gauntlet'], { diag: [1, 1] });
  t.check(r.status === 1 && / diag:FAIL /.test(r.verdict) && /^diag given: FAILED=b --only=b$/m.test(log('diag')),
    'what failed failing alone too: FAIL, the run failed', r.verdict + '\n' + log('diag'));
  table(TABLE);

  fs.writeFileSync(path.join(temp, 'build-fails'), '');
  r = fg(['gauntlet'], {}, { FG_FAKE_BUILD_FAILS_FILE: path.join(temp, 'build-fails') });
  t.check(r.status === 1 && /^GAUNTLET EXIT=1 FAILED — build/.test(r.verdict) && !fs.existsSync(path.join(temp, `plan-${runNo}.json.gate`)),
    'a failing build fails the gauntlet before any leg runs', r.verdict);
  table([...TABLE, { ...TABLE[3] }]);
  r = fg(['gauntlet']);
  t.check(r.status === 2 && /^GAUNTLET EXIT=2 REFUSED — the leg table/.test(r.verdict) && /named twice/.test(r.out), 'a table fg cannot run: REFUSED (exit 2) before anything is built', r.verdict + r.out);
  table(TABLE);
  r = fg(['nosuchverb']);
  t.check(r.status === 2, 'an unknown verb exits 2: a mistyped gating command never reads as a pass', String(r.status));
  r = spawnSync(process.execPath, [path.join(FZ, 'fg'), 'help'], { encoding: 'utf8', env: { PATH: process.env.PATH, HOME: process.env.HOME, FG_TMP: TMP } });
  t.check(r.status === 2 && /FG_TMP is a test rail, refused outside a test/.test(r.stderr), 'a test rail outside a test (no FG_TEST_RAILS=1) is refused, exit 2', r.status + r.stderr);
} catch (e) { t.check(false, 'the self-test ran to its end', e.stack); }

(async () => {
  try {
    // B1: a SIGTERM mid-run — INTERRUPTED, 143, no process of the run left
    let r = fgStart(['gauntlet'], { gate: 'hang' });
    await untilStepRuns(r);
    r.child.kill('SIGTERM');
    let end = await within(r.done, HANG_MS);
    await sleep(500);
    t.check(end.code === 143 && /^GAUNTLET EXIT=143 INTERRUPTED by SIGTERM \(/.test(verdictOf('gauntlet')) && pidsOf(r.planNo).every((p) => !alive(p)),
      'a SIGTERM mid-run: exit 143, the verdict INTERRUPTED, the leg\'s whole tree killed (B1)', JSON.stringify(end) + verdictOf('gauntlet'));

    // B2: a SIGKILL mid-run — `fg status` says STALE, `fg killz` kills what the dead run left
    r = fgStart(['gauntlet'], { gate: 'hang' });
    await untilStepRecorded(r);
    r.child.kill('SIGKILL');
    await r.done;
    const left = pidsOf(r.planNo).filter(alive);
    const st = spawnSync(process.execPath, [path.join(FZ, 'fg'), 'status'], { env: ENV(r.planFile), encoding: 'utf8' });
    t.check(/fg-gauntlet +STALE — fg is gone \(killed or crashed\); not a result/.test(st.stdout), 'after a SIGKILL, fg status says STALE (B2)', st.stdout.slice(-400));
    const kz = spawnSync(process.execPath, [path.join(FZ, 'fg'), 'killz'], { env: ENV(r.planFile), encoding: 'utf8' });
    await sleep(300);
    t.check(left.length >= 2 && pidsOf(r.planNo).every((p) => !alive(p)) && /killed \d+ process\(es\) that a dead fg run left behind: gauntlet \(pid \d+\)/.test(kz.stdout),
      'fg killz kills the programs the dead run left behind', `${left.length} left; ${kz.stdout}`);

    // B6: one long operation at a time — a second is REFUSED, its verdict says so
    r = fgStart(['gauntlet'], { gate: 'hang' });
    await untilStepRuns(r);
    const b = spawnSync(process.execPath, [path.join(FZ, 'fg'), 'build'], { env: ENV(r.planFile), encoding: 'utf8', timeout: HANG_MS });
    t.check(b.status === 2 && /REFUSED — another fg long operation is running: gauntlet \(pid \d+\)/.test(b.stderr)
      && /^BUILD EXIT=2 REFUSED — another fg long operation was running: gauntlet/.test(verdictOf('build')),
      'a second long operation is REFUSED (exit 2), and its verdict says so (B6)', b.status + b.stderr + verdictOf('build'));
    r.child.kill('SIGTERM');
    await within(r.done, HANG_MS);

    // B3: an error thrown in fg — INVALID, 2 (a planted table whose reading of a row throws as the presuite shares its budget)
    const thrower = path.join(temp, 'throwing-table.js');
    fs.writeFileSync(thrower, `const L = require(${JSON.stringify(path.join(FZ, 'buildSystem/legs.js'))});\n` +
      "module.exports = { ...L, isSharded: () => { throw new Error('a planted bug'); } };\n");
    r = fgStart(['presuite'], {}, { FG_LEGS_TABLE: thrower });
    end = await within(r.done, HANG_MS);
    t.check(end.code === 2 && /^PRESUITE EXIT=2 INVALID — fg internal error: a planted bug/.test(verdictOf('presuite')), 'an error thrown in fg: exit 2, the verdict INVALID (B3)', JSON.stringify(end) + verdictOf('presuite'));

    // B12: a leg table that cannot even load — REFUSED with its verdict; other verbs still work
    const broken = path.join(temp, 'broken-table.js');
    fs.writeFileSync(broken, 'module.exports = { this is not JavaScript\n');
    r = fgStart(['gauntlet'], {}, { FG_LEGS_TABLE: broken });
    end = await within(r.done, HANG_MS);
    const help = spawnSync(process.execPath, [path.join(FZ, 'fg'), 'help'], { env: ENV(r.planFile, { FG_LEGS_TABLE: broken }), encoding: 'utf8' });
    t.check(end.code === 2 && /^GAUNTLET EXIT=2 REFUSED — the leg table/.test(verdictOf('gauntlet')) && help.status === 0,
      'a leg table that cannot load: the gauntlet is REFUSED with its verdict, `fg help` still answers (B12)', JSON.stringify(end) + verdictOf('gauntlet') + help.status);

    // the same for the profile reader fg asks in-process: one that cannot load refuses a suite tier before anything is
    // built (exit 2, its verdict says so), and `fg status` and `fg help` still answer
    fs.writeFileSync(PROFILE, 'module.exports = { this is not JavaScript\n');
    const unread = fg(['presuite']);
    const statusUnread = spawnSync(process.execPath, [path.join(FZ, 'fg'), 'status'], { env: ENV(path.join(temp, 'no-plan.json')), encoding: 'utf8' });
    const helpUnread = spawnSync(process.execPath, [path.join(FZ, 'fg'), 'help'], { env: ENV(path.join(temp, 'no-plan.json')), encoding: 'utf8' });
    fs.writeFileSync(PROFILE, PROFILE_STAND_IN);
    t.check(unread.status === 2 && /^PRESUITE EXIT=2 REFUSED/.test(unread.verdict) && /could not read the build profile — nothing was built/.test(unread.out)
      && /SyntaxError/.test(unread.out) && !/done!!!/.test(unread.out) && statusUnread.status === 0 && /build: MISSING/.test(statusUnread.stdout)
      && helpUnread.status === 0 && /fg status/.test(helpUnread.stdout),
    'a profile reader that cannot load: presuite is REFUSED before the build, `fg status` and `fg help` still answer',
    unread.status + unread.verdict + unread.out + statusUnread.status + statusUnread.stdout.slice(-300) + helpUnread.status);

    // `fg status`'s build line, on a copy that has a tree: with no build-inputs reader it reads STALE (inputs it cannot
    // list), then a stand-in reader answers stale (at most three inputs named) and fresh; the first two words stay
    const BUILT = path.join(temp, 'Fizzygum-builds', 'latest', 'index.html'), INPUTS = path.join(FZ, 'buildSystem/lib/build-inputs.js');
    const buildLine = () => {
      const st = spawnSync(process.execPath, [path.join(FZ, 'fg'), 'status'], { env: ENV(path.join(temp, 'no-plan.json')), encoding: 'utf8' });
      return { status: st.status, text: st.stdout.split('\n').filter((l) => /^  build: |^           \S/.test(l)).join('\n') };
    };
    write(BUILT, '<!doctype html>\n');
    const noReader = buildLine();
    const reader = (staleness) => write(INPUTS, `module.exports = { lastBuildTime: () => ${Date.UTC(2026, 0, 2, 3, 4, 5)}, buildStaleness: () => (${staleness}) };\n`);
    reader("{ stale: true, why: 'W', changed: ['a', 'b'], added: ['c'], removed: ['d'] }");
    const stale = buildLine();
    reader('{ stale: false }');
    const fresh = buildLine();
    fs.rmSync(INPUTS); fs.rmSync(BUILT);
    const at = '\\(the last build started \\d{4}-\\d\\d-\\d\\d \\d\\d:\\d\\d:\\d\\d\\)';
    t.check(noReader.status === 0 && /^  build: STALE — the build's inputs cannot be listed: Cannot find module/.test(noReader.text)
      && stale.status === 0 && new RegExp(`^  build: STALE ${at} — W, e\\.g\\.:\\n {11}a \\(changed\\)\\n {11}b \\(changed\\)\\n {11}c \\(added\\)$`).test(stale.text)
      && fresh.status === 0 && new RegExp(`^  build: FRESH ${at}$`).test(fresh.text),
    "fg status's build line: inputs it cannot list read STALE; a stale answer names at most three inputs; a fresh one says when the build started",
    [noReader, stale, fresh].map((x) => x.status + ' ' + x.text).join('\n'));

    // B11: the build's ceiling
    fs.writeFileSync(path.join(temp, 'build-hangs'), '');
    r = fgStart(['build'], {}, { FG_BUILD_ALARM_SECS: '1', FG_FAKE_BUILD_HANGS_FILE: path.join(temp, 'build-hangs') });
    end = await within(r.done, HANG_MS);
    t.check(end.code === 1 && /^BUILD EXIT=1 FAILED/.test(verdictOf('build')) && /timed out after 1 s/.test(log('build')),
      'a hanging build is killed past its ceiling: FAILED, its log says it timed out (B11)', JSON.stringify(end) + verdictOf('build'));

    // B4: a closed stdout does not end the run
    r = fgStart(['gauntlet'], {}, {}, { pipe: true });
    await new Promise((res) => r.child.stdout.once('data', res));
    r.child.stdout.destroy();
    end = await within(r.done, HANG_MS);
    t.check(end.code === 0 && /^GAUNTLET EXIT=0 OK/.test(verdictOf('gauntlet')), 'a closed stdout (EPIPE) does not end the run: it finishes, OK (B4)', JSON.stringify(end) + verdictOf('gauntlet'));
  } catch (e) { t.check(false, 'the drills ran to their end', e.stack); }
  finally { fs.rmSync(temp, { recursive: true, force: true }); }
  t.done();
})();

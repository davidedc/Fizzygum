'use strict';
// not-a-gate: fg's commit-point half (the build, the lint, the suite, the leg runner, the budget, the diagnostic run of a failed leg) — the programs it launches are the gates
// fg-commit-point.js — what `fg presuite` and `fg gauntlet` run, and the pieces the other verbs share with them:
// the verdict files, the banners, the build, the lint, the suite, ONE leg (run_leg), a run's legs under ONE budget of
// browsers (the machine's width), the diagnostic run of a failed leg alone and the tally. Fizzygum/fg is the entry point; its on-demand verbs live in fg-verbs.js, apart,
// so that lib/what-runs.js, which takes THIS module as the commit point's root (what it launches, through path.join,
// and the leg table it requires), does not count their tools as run at a commit point. How a program is started, timed
// out and made to end is lib/fg-supervisor.js's; this module knows only what to start and what its result means.
//
// EQUAL to the bash fg it replaced (docs/archive/fg-node-port-plan.md §3), byte for byte where a reader depends on it:
// the verdict lines (`/tmp/fg-<cmd>.verdict`: `RUNNING since <date> pid=<pid> load=<n>[ ⚠load≥cores]`, then
// `<CMD> EXIT=<rc> <text> (<date>)`), the `PENDING` stamp of a leg log, the `fg-leg: <name> rc=<rc> <n>s` stamp, the
// banners, the tally (`<leg>:PASS(<n>s)`, `FAIL(passed-alone)`, `FAIL`, `NEVER-RAN`), the order of
// everything (lint before build, the diagnostic runs after the last leg) and every program launched, its arguments, its cwd and
// the `FG_*`/`FIZZYGUM_*` it sees — but these: the profile is asked in this process (suiteProfileOrRefuse), where bash
// ran `lib/profile.js --shell` (a mode that is gone: the build asks in process too); a run's legs start as the budget
// frees, not in hand-kept waves (THE BUDGET, below); and a leg's steps are bounded by fg's QUIET rule, not by a time.
// BETTER where the plan's §5 says so (each its own ruling): a leg leaves no process behind and its log names a signal or
// a timeout; an interrupted run says INTERRUPTED and kills its children; an error in fg is INVALID (exit 2); a closed
// stdout no longer ends the run; a second long operation is refused while one runs; a leg that slept says so; a verdict
// is written whole (to a temporary file, then renamed); the build has a ceiling (FG_BUILD_ALARM_SECS, default 1800 s).
//
// TEST RAILS, accepted only with FG_TEST_RAILS=1 (else fg refuses to start): FG_TMP=<dir> in place of /tmp,
// FG_LEGS_TABLE=<file> in place of buildSystem/legs.js, FG_CENSUS_LOG=<file> (one JSON line per program started: its
// argv, cwd, alarm, quiet bound and the FG_*/FIZZYGUM_* it sees), FG_QUIET_SECS=<n> in place of the QUIET rule's 600 s,
// FG_HOGS_FILE=<file> (a canned `{ ps, mdutil }` reading for the machine's known CPU hogs, lib/machine-hogs.js; with
// none, the rails read no hog, so a self-test's output is the same on every machine).

const fs = require('fs');
const os = require('os');
const path = require('path');
const { StringDecoder } = require('string_decoder');
const sup = require('./lib/fg-supervisor');

const FZ = path.resolve(__dirname, '..');
const ROOT = path.dirname(FZ);
const FT = path.join(ROOT, 'Fizzygum-tests');

// ---- the rails ---------------------------------------------------------------------------------------------------------
const RAILS = ['FG_TMP', 'FG_LEGS_TABLE', 'FG_CENSUS_LOG', 'FG_QUIET_SECS', 'FG_HOGS_FILE'];
function railsRefusal() {
  const set = RAILS.filter((r) => process.env[r] !== undefined);
  if (set.length && process.env.FG_TEST_RAILS !== '1') return `fg: ${set.join(', ')} is a test rail, refused outside a test (FG_TEST_RAILS=1)`;
  return undefined;
}
const TMP = process.env.FG_TEST_RAILS === '1' && process.env.FG_TMP ? process.env.FG_TMP : '/tmp';
const tmp = (name) => path.join(TMP, name);
// The leg table, loaded under a guard: one that cannot even load (a syntax error, a bad FG_LEGS_TABLE) is a table fg
// cannot run — `presuite` and `gauntlet` REFUSE it with their verdict (B12), and every other verb still works — never
// a crash before a verdict, which would leave the previous run's verdict standing.
function loadTable() {
  try { return process.env.FG_TEST_RAILS === '1' && process.env.FG_LEGS_TABLE ? require(path.resolve(process.env.FG_LEGS_TABLE)) : require('./legs'); }
  catch (e) {
    const why = `the table cannot be loaded: ${e.message.split('\n')[0]}`;
    return { LEGS: [], tableErrors: () => [why], legsIn: () => [], legNamed: () => { throw new Error(why); }, roster: () => [`  (fg: ${why})`] };
  }
}
const L = loadTable();

// ---- the shell's variables, as bash had them (C3) ------------------------------------------------------------------
// `vars` is what fg reads (`${FG_WIDTH:-…}`); a program sees a variable fg SET only if fg's caller exported it.
const exported = new Set(Object.keys(process.env));
const vars = { ...process.env };
function setVar(name, value) { vars[name] = value; }
// the environment a program gets: fg's own, with the exported variables fg set, and `extra` (a subshell's exports)
function childEnv(extra = {}) {
  const env = { ...process.env };
  for (const k of exported) if (vars[k] !== undefined) env[k] = vars[k];
  return Object.assign(env, extra);
}
const shellVar = (name, extra) => (extra && extra[name] !== undefined ? extra[name] : vars[name]);

// ---- output --------------------------------------------------------------------------------------------------------------
const out = (s) => sup.out(s);
const say = (s) => out(s + '\n');
const ban = (text) => out('\n================================ ' + text + ' ================================\n');
const pad2 = (n) => String(n).padStart(2, '0');
function stamp(d = new Date()) {
  return `${d.getFullYear()}-${pad2(d.getMonth() + 1)}-${pad2(d.getDate())} ${pad2(d.getHours())}:${pad2(d.getMinutes())}:${pad2(d.getSeconds())}`;
}
const seconds = () => Math.floor(Date.now() / 1000);

// ---- reading logs: line by line, never whole (A11) -----------------------------------------------------------------------
function forEachLine(file, fn) {
  return new Promise((resolve) => {
    let rest = '', n = 0, stopped = false;
    const dec = new StringDecoder('utf8');
    const s = fs.createReadStream(file);
    const stop = () => { stopped = true; s.destroy(); resolve(); };
    s.on('data', (chunk) => {
      const lines = (rest + dec.write(chunk)).split('\n');
      rest = lines.pop();
      for (const l of lines) { if (fn(l, ++n) === false) return stop(); }
    });
    s.on('end', () => { if (!stopped) { rest += dec.end(); if (rest.length) fn(rest, ++n); resolve(); } });
    s.on('error', () => resolve());
  });
}
// the last `k` lines matching `re` (grep -E … | tail -k), each "<n>:" prefixed when `numbered` (grep -n)
async function grepLast(file, re, k, numbered = false) {
  const kept = [];
  await forEachLine(file, (l, n) => { if (re.test(l)) { kept.push(numbered ? n + ':' + l : l); if (kept.length > k) kept.shift(); } });
  return kept;
}
async function fileHas(file, test) {
  let found = false;
  await forEachLine(file, (l) => { if (test(l)) { found = true; return false; } return true; });
  return found;
}
// the last `n` lines of a file, as `tail -n` prints them (a last line with no newline stays without one), read from
// the end of the file
function tailText(file, n) {
  let fd;
  try { fd = fs.openSync(file, 'r'); } catch (e) { return ''; }
  try {
    const size = fs.fstatSync(fd).size;
    let pos = size, buf = Buffer.alloc(0);
    const want = n + 1;
    while (pos > 0) {
      const len = Math.min(65536, pos);
      pos -= len;
      const chunk = Buffer.alloc(len);
      fs.readSync(fd, chunk, 0, len, pos);
      buf = Buffer.concat([chunk, buf]);
      let count = 0;
      for (let i = buf.length - 2; i >= 0; i--) if (buf[i] === 10 && ++count >= want - 1) { buf = buf.slice(i + 1); pos = 0; break; }
    }
    return buf.toString('utf8');
  } finally { fs.closeSync(fd); }
}
const outTail = (file, n) => out(tailText(file, n));

// ---- launching -------------------------------------------------------------------------------------------------------------
// launch(argv, { cwd, alarmSecs, stdout, stderr, stdin, extra }) → rc: one program, through the supervisor, recorded in
// the census when its rail is set.
async function launch(argv, opts = {}) {
  const env = opts.env || childEnv(opts.extra);
  if (process.env.FG_TEST_RAILS === '1' && process.env.FG_CENSUS_LOG) {
    const seen = {};
    for (const k of Object.keys(env).sort()) if (/^(FG|FIZZYGUM)_/.test(k) && !RAILS.includes(k) && k !== 'FG_TEST_RAILS') seen[k] = env[k];
    fs.appendFileSync(process.env.FG_CENSUS_LOG, JSON.stringify({ argv, cwd: opts.cwd || process.cwd(), alarm: opts.alarmSecs || 0, quiet: opts.quietMs ? opts.quietMs / 1000 : 0, env: seen }) + '\n');
  }
  const r = await sup.run({ argv, cwd: opts.cwd, env, alarmSecs: opts.alarmSecs, quietMs: opts.quietMs, stdout: opts.stdout, stderr: opts.stderr,
    stdin: opts.stdin || 'ignore', label: opts.label });
  return r.rc;
}
// a program's stdout, kept in a file of fg's temp directory (a small output: a profile, a list of names)
async function capture(argv, opts = {}) {
  const file = tmp(`fg-capture-${process.pid}-${Math.random().toString(36).slice(2)}.txt`);
  const fd = fs.openSync(file, 'w');
  let rc;
  try { rc = await launch(argv, { ...opts, stdout: fd, stderr: opts.stderr === undefined ? 'inherit' : opts.stderr }); }
  finally { fs.closeSync(fd); }
  const text = fs.readFileSync(file, 'utf8');
  fs.rmSync(file, { force: true });
  return { rc, text };
}
const openLog = (file, flags) => fs.openSync(file, flags);
async function withLog(file, flags, fn) {
  const fd = openLog(file, flags);
  try { return await fn(fd); } finally { fs.closeSync(fd); }
}

// kill_browsers: GLOBAL to the machine — the fallback for what an earlier run left behind
// (`extra`: the leg's exports, which a kill inside a leg sees as bash's did)
async function killBrowsers(extra) {
  if (!sup.isLaunching()) return;
  await launch(['pkill', '-9', '-f', 'Chrome for Testing|chrome-headless|puppeteer|webkit'], { stdout: 'ignore', stderr: 'ignore', extra });
  await new Promise((r) => setTimeout(r, 1000));
}

// ---- verdicts ----------------------------------------------------------------------------------------------------------
// written whole: a temporary file, then a rename (B9); a verdict that cannot be written is a warning, never an exit code (B8)
function writeVerdict(cmd, line) {
  const file = tmp(`fg-${cmd}.verdict`), part = file + '.' + process.pid + '.part';
  try { fs.writeFileSync(part, line + '\n'); fs.renameSync(part, file); }
  catch (e) { sup.err(`fg: warning — could not write ${file}: ${e.message}\n`); try { fs.rmSync(part, { force: true }); } catch (e2) { /* nothing */ } }
}
let caffeinated = false;
const openVerdicts = new Set();
// verdictStart(cmd): keep the machine awake for fg's life, read the load, stamp RUNNING, and note who runs it
// (`/tmp/fg-<cmd>.running`: fg's pid and start time, so `fg status` can tell a dead run from a live one, B2)
function verdictStart(cmd) {
  if (!caffeinated && onPath('caffeinate')) {
    caffeinated = true;
    if (process.env.FG_TEST_RAILS === '1' && process.env.FG_CENSUS_LOG) {
      fs.appendFileSync(process.env.FG_CENSUS_LOG, JSON.stringify({ argv: ['caffeinate', '-dims', '-w', String(process.pid)], cwd: process.cwd(), alarm: 0, env: {} }) + '\n');
    }
    try {
      const c = require('child_process').spawn('caffeinate', ['-dims', '-w', String(process.pid)], { stdio: 'ignore' });
      c.on('error', () => {});
      c.unref();
    } catch (e) { /* no caffeinate: the run goes on */ }
  }
  const load = os.loadavg()[0].toFixed(2), cores = os.cpus().length;
  let warn = '';
  if (Math.floor(Number(load)) >= cores) {
    warn = ' ⚠load≥cores';
    ban(`⚠ PRE-FLIGHT: 1-min loadavg ${load} ≥ ${cores} cores — a parallel run on a busy machine yields FAILs that are the machine's, not the code's (2026-08-04 lesson: 7 h gauntlet, wasted night); consider waiting, or FG_GAUNTLET_SERIAL=1`);
  }
  // the machine's KNOWN CPU hogs (a Spotlight volume stuck indexing, Spotlight past a core), each named with its fix: a
  // run's width assumes its cores are free. They change no verdict (one that blocks never let the run start:
  // machineAllowsLongOp).
  const hogs = machineHogs();
  for (const h of hogs) { ban(`⚠ PRE-FLIGHT: ${h.line}`); say(`   fix: ${h.fix}`); }
  if (hogs.length) warn += ` ⚠hogs=${[...new Set(hogs.map((h) => h.name))].join(',')}`;
  writeVerdict(cmd, `RUNNING since ${stamp()} pid=${process.pid} load=${load}${warn}`);
  markRunning(cmd);
  openVerdicts.add(cmd);
}
// A long operation never starts beside a hog that BLOCKS (lib/machine-hogs.js: the legacy screensaver, the owner's
// ruling of 2026-12-14: three days of timing runs had run beside it at a third of a core). REFUSED, exit 2, the fix in
// the refusal, and the verb's verdict says so. Asked once the long-operation lock is this fg's, so the verdict written is
// never a live run's. → true, or false (refused).
function machineAllowsLongOp(cmd, keepsVerdict) {
  const blocking = machineHogs().filter((h) => h.blocks);
  if (!blocking.length) return true;
  for (const h of blocking) sup.err(`fg ${cmd}: REFUSED — ${h.line}: no long operation starts beside it. Fix: ${h.fix}\n`);
  if (keepsVerdict) writeVerdict(cmd, `${cmd.toUpperCase()} EXIT=2 REFUSED — ${blocking.map((h) => h.line).join('; ')} (${stamp()})`);
  return false;
}
// The machine's known CPU hogs, each { name, line, fix, blocks? } (lib/machine-hogs.js, which has every one's case and
// why). Required here, not when fg loads, and a reading that fails is no finding: only a hog seen running stops a run.
// Under the test rails only a canned reading counts (FG_HOGS_FILE).
function machineHogs() {
  try {
    const H = require('./lib/machine-hogs');
    if (process.env.FG_TEST_RAILS !== '1') return H.readHogs();
    if (!process.env.FG_HOGS_FILE) return [];
    const r = JSON.parse(fs.readFileSync(process.env.FG_HOGS_FILE, 'utf8'));
    return H.findHogs(r.ps, r.mdutil);
  } catch (e) { return []; }
}
// Once a signal interrupted fg, every verdict it writes says so: the run did not finish, whatever its programs said;
// once fg itself failed, every verdict is INVALID (nothing it measured after that is a result).
function verdictEnd(cmd, rc, text) {
  if (sup.interrupted()) { rc = sup.interruptedRc(); text = `INTERRUPTED by ${sup.interrupted()}`; }
  else if (sup.failed()) { const e = sup.failed(); rc = 2; text = `INVALID — fg internal error: ${e && e.message ? e.message : e}`; }
  writeVerdict(cmd, `${cmd.toUpperCase()} EXIT=${rc} ${text} (${stamp()})`);
  openVerdicts.delete(cmd);
}
function onPath(prog) {
  for (const d of (process.env.PATH || '').split(':')) {
    try { fs.accessSync(path.join(d || '.', prog), fs.constants.X_OK); return true; } catch (e) { /* next */ }
  }
  return false;
}

// ---- who runs: `/tmp/fg-<cmd>.<pid>.running` and the long-operation lock -----------------------------------------------
// A long operation's `.running` file names fg (its pid and start time; the pid is also in the file's name and in its
// RUNNING verdict) and every program it launched (a `child=` line each, appended as it starts): `fg status` tells a
// RUNNING verdict whose fg is gone (STALE, B2), and `fg killz` kills what such a run left behind. One file per fg
// process, so two runs of one verb (FG_ALLOW_CONCURRENT=1) never share one. The files go when fg ends; after a SIGKILL
// they stay, which is how the dead run is told.
const ownRunning = new Set();
const runningFile = (cmd, pid = process.pid) => tmp(`fg-${cmd}.${pid}.running`);
function markRunning(cmd) {
  if (ownRunning.has(cmd)) return;
  const me = sup.snapshot().get(process.pid);
  try { fs.writeFileSync(runningFile(cmd), `pid=${process.pid} start=${me ? me.start : ''}\n`); ownRunning.add(cmd); }
  catch (e) { sup.err(`fg: warning — could not write ${runningFile(cmd)}: ${e.message}\n`); }
}
sup.onSpawn((e) => {
  for (const cmd of ownRunning) { try { fs.appendFileSync(runningFile(cmd), `child=${e.pid} start=${e.start}\n`); } catch (err) { /* nothing */ } }
});
// a `.running` file as { cmd, pid, start, children: [{ pid, start }] }
function readRunning(name) {
  let text;
  try { text = fs.readFileSync(path.join(TMP, name), 'utf8'); } catch (e) { return undefined; }
  const head = /^pid=(\d+) start=(.*)$/m.exec(text);
  if (!head) return undefined;
  const children = [...text.matchAll(/^child=(\d+) start=(.*)$/gm)].map((m) => ({ pid: Number(m[1]), start: m[2] }));
  return { cmd: name.slice(3).replace(/\.\d+\.running$/, ''), pid: Number(head[1]), start: head[2], children };
}
const runningFiles = () => { try { return fs.readdirSync(TMP).filter((n) => /^fg-.+\.\d+\.running$/.test(n)); } catch (e) { return []; } };
// The programs dead fg runs left behind (every recorded child still the same process, with its descendants now),
// killed: TERM, then KILL after the grace. A live run's are never touched. → the runs, as "<cmd> (pid <pid>)", and the count.
async function killStaleRuns() {
  const table = sup.snapshot(), runs = [], targets = [];
  for (const n of runningFiles()) {
    const r = readRunning(n);
    if (!r || r.pid === process.pid) continue;
    const owner = table.get(r.pid);
    if (owner && owner.start === r.start) continue;
    const alive = r.children.filter((c) => { const e = table.get(c.pid); return e && e.start === c.start; });
    if (!alive.length) continue;
    runs.push(`${r.cmd} (pid ${r.pid})`);
    for (const c of alive) targets.push(c, ...sup.descendantsOf(c.pid, table));
  }
  if (targets.length) await sup.terminate(targets);
  return { runs, count: targets.length };
}

// B6: ONE long operation (one that builds or launches a browser) at a time. The lock is created exclusively
// (`/tmp/fg-long-operation.lock`: its owner's pid, start time and verb), so two starting together cannot both pass; a
// lock whose owner is gone (a killed fg) is taken over. FG_ALLOW_CONCURRENT=1 skips it.
const LOCK = () => tmp('fg-long-operation.lock');
let lockHeld = false;
// acquireLongOp(cmd, keepsVerdict) → true, or false (refused: it said why, and wrote `REFUSED` in the verb's verdict when
// the verb keeps one and the live run is another verb — the live run's RUNNING line is not this run's to overwrite).
// A lock whose owner is gone is taken over, after the programs that dead run left behind are killed: its runners would
// otherwise go on writing into the logs this run is about to write.
async function acquireLongOp(cmd, keepsVerdict) {
  if (process.env.FG_ALLOW_CONCURRENT === '1') return true;
  const me = sup.snapshot().get(process.pid);
  for (let attempt = 0; attempt < 20; attempt++) {
    try {
      const fd = fs.openSync(LOCK(), 'wx');
      fs.writeSync(fd, `pid=${process.pid} start=${me ? me.start : ''} cmd=${cmd}\n`);
      fs.closeSync(fd);
      lockHeld = true;
      return true;
    } catch (e) {
      if (e.code !== 'EEXIST') { sup.err(`fg: warning — no long-operation lock (${e.message}); going on\n`); return true; }
    }
    let text;
    try { text = fs.readFileSync(LOCK(), 'utf8'); } catch (e) { continue; }   // released meanwhile
    const m = /^pid=(\d+) start=(.*) cmd=(.*)$/m.exec(text);
    if (!m) { await new Promise((r) => setTimeout(r, 100)); continue; }        // one being created: its owner writes it next
    const owner = sup.snapshot().get(Number(m[1]));
    if (owner && owner.start === m[2]) {
      sup.err(`fg ${cmd}: REFUSED — another fg long operation is running: ${m[3]} (pid ${m[1]}). ` +
        'Two at once share the build tree and kill each other\'s browsers. Wait for it, or set FG_ALLOW_CONCURRENT=1.\n');
      if (keepsVerdict && m[3] !== cmd) writeVerdict(cmd, `${cmd.toUpperCase()} EXIT=2 REFUSED — another fg long operation was running: ${m[3]} (pid ${m[1]}) (${stamp()})`);
      return false;
    }
    const stale = await killStaleRuns();
    if (stale.count) sup.err(`fg: killed ${stale.count} process(es) that a dead fg run left behind: ${stale.runs.join(', ')}\n`);
    try { if (fs.readFileSync(LOCK(), 'utf8') === text) fs.rmSync(LOCK(), { force: true }); } catch (e) { /* another fg took it over first */ }
  }
  sup.err(`fg ${cmd}: REFUSED — the long-operation lock ${LOCK()} could not be taken.\n`);
  return false;
}
// every `.running` file this fg wrote, and its lock: gone when it ends
function releaseAll() {
  for (const cmd of ownRunning) { try { fs.rmSync(runningFile(cmd), { force: true }); } catch (e) { /* nothing */ } }
  ownRunning.clear();
  if (lockHeld) {
    try { if (new RegExp(`^pid=${process.pid} `).test(fs.readFileSync(LOCK(), 'utf8'))) fs.rmSync(LOCK(), { force: true }); } catch (e) { /* nothing */ }
    lockHeld = false;
  }
}

// ---- the leg table, as fg reads it ---------------------------------------------------------------------------------------
// { names } or { error }: a table fg cannot run refuses the run before anything is built (B12)
function tableNames(where) {
  const errors = L.tableErrors();
  if (errors.length) return { error: 'legs.js: the leg table cannot be run:\n  ' + errors.join('\n  ') };
  try {
    const names = L.legsIn(where);
    // a list of legs to RUN holds at least one leg
    if (!names.length || names.some((n) => !/^[a-z0-9-]+$/.test(n))) return { error: 'legs.js: no legs in ' + JSON.stringify(where) };
    return { names };
  } catch (e) { return { error: 'legs.js: ' + e.message }; }
}

// ---- the build ---------------------------------------------------------------------------------------------------------
const BUILD_SUMMARY = /selftests\] (OK|FAIL)|syntax check:|layering gate|dead-methods\]|unresolved-sends\]|call-separation\]|stinks\] (OK|FAIL)|thin-wraps\] (OK|FAIL)|test \.js syntax|aim-census\] (OK|FAIL)/;
// a count of violations a gate printed, which fails a build whatever its exit code; the static leg's failLine is this
// pattern too (legs.js; legs-selftest.js holds the two to each other)
const BUILD_VIOLATION = /[1-9][0-9]* violation/;
// fg_build [flags]: build in Fizzygum/, gate on the REAL exit + done!!! + 0 violations; a ceiling past which the build
// is killed (B11). `deferGates`, a run's build (presuite, gauntlet): every step but the gates (run-build.js
// --gates=defer), which the run's static leg runs beside its browsers (legs.js); never `fg build`'s.
async function fgBuild(flags = [], { deferGates = false } = {}) {
  const log = tmp('fg-build.log');
  const ceiling = process.env.FG_BUILD_ALARM_SECS === undefined ? 1800 : Number(process.env.FG_BUILD_ALARM_SECS);
  // `./build_it_please.sh` from Fizzygum/, as bash ran it (the build is lib/what-runs.js's root of its own)
  const rc = await withLog(log, 'w', (fd) => launch(['./build_it_please.sh', ...(deferGates ? ['--gates=defer'] : []), ...flags],
    { cwd: FZ, stdout: fd, stderr: fd, alarmSecs: ceiling > 0 ? ceiling : 0, label: 'the build' }));
  if (stopped()) return 1;                       // interrupted: the caller says INTERRUPTED, not BUILD FAILED
  for (const l of await grepLast(log, BUILD_SUMMARY, 10)) say(l);
  if (rc !== 0 || !(await fileHas(log, (l) => l.includes('done!!!')))) {
    ban(`BUILD FAILED (exit ${rc}, no done!!!)`); outTail(log, 20); return 1;
  }
  if (await fileHas(log, (l) => BUILD_VIOLATION.test(l))) {
    ban('LINT VIOLATION'); for (const l of await grepLast(log, /violation|\[[A-F]\]/, 20, true)) say(l); return 1;
  }
  say(deferGates ? '  build OK — done!!!, its gates deferred to the static leg' : '  build OK — 0 violations, done!!!');
  return 0;
}

// A tier that RUNS THE SUITE must build a tree that ships the harness page: the profile is asked first, through the
// one reader of profiles (lib/profile.js profileForBuild, in this process: the question the build asks first, the
// flags read and the parts' boot declarations checked as the build reads and checks them), and nothing is built
// otherwise. The reader is required
// HERE, not when fg loads: one that cannot load refuses these tiers, and every other verb still works (as the leg
// table, B12). What it refuses is said as it says it on its own command line (finishCommandLine, on stderr: a
// refusal's words after its name, anything else its stack). 0, or 2 (nothing was measured).
async function suiteProfileOrRefuse(flags) {
  let profiles, profile;
  try {
    profiles = require('./lib/profile');
    // its relative paths are Fizzygum/'s, whatever directory fg runs from
    profile = profiles.inDirectory(FZ, () => profiles.profileForBuild(flags).profile);
  } catch (error) {
    // (finishCommandLine also sets process.exitCode; fg's own finish sets it again, to fg's code)
    if (profiles === undefined) process.stderr.write(String((error && error.stack) || error) + '\n');
    else profiles.finishCommandLine(error, 'profile.js');
    say('fg: could not read the build profile — nothing was built.');
    return 2;
  }
  if (profile.shipsHarnessEntry) return 0;
  say(`fg: profile '${profile.name}' ships no harness page, so the suite cannot run on it — nothing was built. Use the default (dev) profile; for a boot check of this one, build_and_smoke.sh (or fg homepage).`);
  return 2;
}

// fg_suite [flags]: the headless suite vs the current build ("$@" first, so a caller's --shards=N wins over the
// budget's width). Inside a run (FG_PARALLEL=1) no browser is killed: the run killed them once, up front. Bounded by the
// QUIET rule when its output goes to a log (a leg: a suite run prints as its tests complete); a suite on fg's own terminal
// (`fg suite`, `fg finger`), whose output no file holds, keeps a 900-s alarm.
async function fgSuite(flags, opts = {}) {
  if (shellVar('FG_PARALLEL', opts.extra) !== '1') await killBrowsers(opts.extra);
  return launch(['node', path.join('scripts', 'run-all-headless.js'), ...flags, `--shards=${budgetWidth()}`],
    { cwd: FT, ...(typeof opts.fd === 'number' ? { quietMs: QUIET_SECS * 1000 } : { alarmSecs: 900 }), stdout: opts.fd, stderr: opts.fd, stdin: opts.stdin, extra: opts.extra, label: 'the suite' });
}

// ---- the lint ----------------------------------------------------------------------------------------------------------
// fg lint: PRE-BUILD static checks in ~2 s over git-CHANGED files: `node --check` on each changed test or script .js;
// the CoffeeScript syntax gate when any .coffee changed; the macro source-discipline gate when tests/ moved.
const lastField = (l) => { const f = l.trim().split(/\s+/); return f[f.length - 1] || ''; };
async function changedPaths(repo) {
  const r = await capture(['git', '-C', repo, 'status', '--porcelain'], { stderr: 'ignore' });
  return r.text.split('\n').filter((l) => l.length).map(lastField);
}
async function runLint() {
  const t0 = seconds();
  let bad = false;
  const tjs = (await changedPaths(FT)).filter((f) => /^(tests|scripts)\/.*\.js$/.test(f));
  for (const f of tjs) {
    if (!fs.existsSync(path.join(FT, f)) || !fs.statSync(path.join(FT, f)).isFile()) continue;
    const errFile = tmp('fg-lint-err.txt');
    const rc = await withLog(errFile, 'w', (fd) => launch(['node', '--check', path.join(FT, f)], { stderr: fd }));
    if (stopped()) return 1;                     // interrupted: no false syntax error
    if (rc !== 0) {
      say(`✗ fg lint: JS syntax error in Fizzygum-tests/${f}`);
      for (const l of tailHead(errFile, 8)) say('    ' + l);
      bad = true;
    }
  }
  const coffee = [...await changedPaths(FZ), ...await changedPaths(FT)].filter((f) => /\.coffee$/.test(f)).length;
  if (coffee > 0) {
    const log = tmp('fg-lint-coffee.log');
    const rc = await withLog(log, 'w', (fd) => launch(['node', path.join('buildSystem', 'check-coffee-syntax.js')], { cwd: FZ, stdout: fd, stderr: fd }));
    if (stopped()) return 1;
    if (rc !== 0) { say('✗ fg lint: CoffeeScript syntax gate FAILED:'); outTail(log, 10); bad = true; }
  }
  if (tjs.some((f) => f.startsWith('tests/'))) {
    const log = tmp('fg-lint-macrosrc.log');
    const rc = await withLog(log, 'w', (fd) => launch(['node', path.join('scripts', 'check-macro-source-discipline.js')], { cwd: FT, stdout: fd, stderr: fd }));
    if (stopped()) return 1;
    if (rc !== 0) { say('✗ fg lint: macro source-discipline gate FAILED:'); for (const l of tailHead(log, 12)) say('    ' + l); bad = true; }
  }
  if (!bad) { say(`  lint OK (${seconds() - t0}s — ${tjs.length} changed test/script .js checked, coffee gate ${coffee > 0 ? 'run' : 'skipped'})`); return 0; }
  ban('FG LINT FAILED');
  return 1;
}
// the first `n` lines of a small file (sed … | head -n)
function tailHead(file, n) {
  let text = '';
  try { text = fs.readFileSync(file, 'utf8'); } catch (e) { return []; }
  const lines = text.split('\n');
  if (lines[lines.length - 1] === '') lines.pop();
  return lines.slice(0, n);
}

// ---- one leg ---------------------------------------------------------------------------------------------------------
const slept = new Map();     // leg → seconds the machine slept while it ran (B7)
// legs_pending <cmd> <leg…>: every leg log stamped PENDING at run start
function legsPending(cmd, names) {
  for (const l of names) {
    try {
      fs.writeFileSync(tmp(`fg-${l}.log`), `PENDING — ${cmd} started ${stamp()} pid=${process.pid}; leg '${l}' has not run yet.\n` +
        '(stamped at run start; replaced by real output when the leg begins. If you are reading THIS,\n' +
        ' the leg is still queued — do not read anything into it.)\n');
    } catch (e) { sup.err(`fg: warning — could not stamp ${tmp(`fg-${l}.log`)}: ${e.message}\n`); }
  }
}
// run_leg <name> → its exit code: ONE leg into /tmp/fg-<name>.log, its row's steps in order, the first failing step
// ending it; `extra` is the run's exports, `shards` the browsers the budget gave it (a sharded row's {SHARDS}), `place`
// the run it plays in ('gauntlet' or 'presuite': a step whose `in` names other runs is left out; none, every step),
// `buildFlags` the flags the run built with (a row's {BUILD_FLAGS}; none for a leg run on its own). Every step is
// bounded by the QUIET rule. It never throws: a thrown error is exit 1, its message in the log (A13).
// `more`: arguments a script step is given after its own — what a failed leg's diagnostic replays (legs.js `diagnostic`)
async function runLeg(name, extra = {}, shards = budgetWidth(), place = undefined, buildFlags = [], more = []) {
  const lg = tmp(`fg-${name}.log`);
  const t0 = seconds(), clock = sup.mark();
  const images = tmp(`fg-${name}.failure-images`);
  let rc = 1, fd;
  try { fs.rmSync(images, { recursive: true, force: true }); } catch (e) { /* B8: the leg says so below if it matters */ }
  try { fd = fs.openSync(lg, 'w'); }
  catch (e) { sup.err(`fg: leg ${name}: its log ${lg} cannot be opened: ${e.message}\n`); return 1; }
  try {
    const errors = L.tableErrors();
    let row;
    if (errors.length) fs.writeSync(fd, 'run_leg: legs.js: the leg table cannot be run:\n  ' + errors.join('\n  ') + '\n');
    else { try { row = L.legNamed(name); } catch (e) { fs.writeSync(fd, 'run_leg: legs.js: ' + e.message + '\n'); } }
    if (row) {
      rc = 0;
      const legExtra = { ...extra, FIZZYGUM_FAILURE_IMAGES_DIR: images };
      let steps = 0;
      for (const s of row.steps) {
        if (!L.stepRunsIn(s, place)) { fs.writeSync(fd, `run_leg: a step of ${name} the ${s.in.join(' and ')} alone runs: not in this ${place}\n`); continue; }
        steps++;
        if (s.suite) rc = await fgSuite(L.expandArgs(s.suite, shards, buildFlags), { fd, extra: legExtra });
        else {
          const cwd = s.cwd === 'fizzygum' ? FZ : FT;
          rc = await launch(['node', s.script, ...L.expandArgs(s.args, shards, buildFlags), ...more],
            { cwd, quietMs: QUIET_SECS * 1000, stdout: fd, stderr: fd, extra: legExtra, label: `leg ${name}: ${s.script}` });
        }
        if (rc !== 0) break;
      }
      if (!steps) { fs.writeSync(fd, `run_leg: the leg table gave no step for ${name}\n`); rc = 1; }
      // a leg whose program also prints its verdict passes only with that line in its log; any other end of it is 1
      if (row.passLine && (rc !== 0 || !(await fileHas(lg, (l) => l.includes(row.passLine))))) rc = 1;
      // and one with a failLine, only with no line of its log matching it
      if (row.failLine && rc === 0 && await fileHas(lg, (l) => new RegExp(row.failLine).test(l))) rc = 1;
    }
  } catch (e) {
    try { fs.writeSync(fd, `fg: leg ${name}: fg itself failed: ${e && e.stack ? e.stack : e}\n`); } catch (e2) { /* nothing */ }
    rc = 1;
  }
  const z = sup.sleptSecs(clock);
  if (z > 60) { slept.set(name, z); try { fs.writeSync(fd, `fg: the machine slept about ${z} s while this leg ran (its wall-clock time ran past its monotonic time)\n`); } catch (e) { /* nothing */ } }
  else slept.delete(name);
  try { fs.writeSync(fd, `fg-leg: ${name} rc=${rc} ${seconds() - t0}s\n`); } catch (e) { /* nothing */ }
  fs.closeSync(fd);
  // refresh the leg's STANDALONE verdict, only if one exists
  if (fs.existsSync(tmp(`fg-${name}.verdict`))) verdictEnd(name, rc, `${rc === 0 ? 'OK' : rc === 2 ? 'INVALID' : 'FAILED'} (gauntlet leg)`);
  return rc;
}
async function legSecs(name) {
  const kept = await grepLast(tmp(`fg-${name}.log`), /^fg-leg: .* rc=[0-9]* ([0-9]*s)$/, 1);
  return kept.length ? /([0-9]*s)$/.exec(kept[0])[1] : '';
}
async function legHeadline(name) {
  let re;
  try { re = new RegExp(L.legNamed(name).headline); } catch (e) { return; }
  for (const l of await grepLast(tmp(`fg-${name}.log`), re, 2)) say('    ' + l);
}
const sleptNote = (name) => (slept.has(name) ? `, slept ${slept.get(name)}s` : '');

// ---- THE BUDGET: a run's legs share the machine's width ----------------------------------------------------------------
// A test browser here is mostly WAITING: the world cycles once per animation frame and a macro's gestures keep real-time
// floors, so one browser uses well under a core, and the machine runs many at full speed — up to a WIDTH past which each
// one slows, and every wall-clock reading in the run measures contention instead of the work (the waves this replaced
// asked for ~2× the width, and their legs failed on time). So a run holds at most WIDTH browsers at any moment: every leg
// holds its browsers from the budget — a sharded leg its shards, any other row its `browsers` (legs.js) — and waits for
// them. A leg wider than the share starts first: the run's start is the one moment every browser is free, and once the
// run is going the legs that fit in a share take each share as it frees, so a wider leg would wait for the run's tail and
// say its verdict last (the static leg, 8 at a share of 4, started at ~2870 s of a 2931-s gauntlet, 2026-12-15; first,
// the run ends ~7 s later on a model of that run's legs, and a gate failure shows in its first minute). Then legs start
// longest first (by the browser-seconds each took on the last run: a scheduling hint, never a verdict), a leg that does
// not fit letting a smaller one start in the browsers that are free.
// THE WIDTH: every core the machine has (os.cpus(): 16 here, 12 performance and 4 efficiency). A run holds at most
// that many browsers, and a leg whose own work is node processes holds them as it holds browsers (legs.js: the static
// leg its 8): the browsers fill the width, and a leg counted at none lives only in the cores they leave idle — none,
// once the width is every core. Counted at none, the gauntlet's static leg ran three times slower at 16 than at 12
// (449–533 s against 151–156 s) and self-tests in it that bound a wait by a time failed. Measured on this machine with
// no hog running (2026-12-14, Fizzygum-tests/.scratch/width-clean and width-16): 30 tests in each of N independent
// Chrome runners took 2.10–2.27 s a test a browser at N = 12 and 2.27–2.30 at N = 16 (the knee the same instrument put
// at 14 on 2026-12-09 is gone), the machine doing 14–22 % more tests a second at 16; the static leg's step took 41 s
// alone, 59 s beside 8 real-clock browsers (what the budget leaves it at 16) and 128 s beside 16. A background that
// holds cores moves the width in — Spotlight stuck indexing two drives held ~2.5 cores on 2026-12-08 (U1) and put the
// knee between 10 and 12 —, so fg's PRE-FLIGHT and `fg status` name such a hog with its fix (lib/machine-hogs.js), and
// the legacy screensaver refuses the run, instead of the width keeping cores back for one. FG_WIDTH=<n> sets it by
// hand.
// The same width holds for legs on the virtual frame clock (the presuite's suite legs), whose pages compute all the
// time: on this machine the suite under the clock sustained 6.6, 7.3, 7.4 and 8.4 tests a second at 6, 8, 10 and 12
// browsers over ten minutes each, 12 the most, with no slowing (2026-12-14, docs/plans/verification-time-plan.md,
// spike A-S4), and three presuites at 16 took 261–274 s against 262–281 s at 12.
function budgetWidth() {
  const forced = Number(vars.FG_WIDTH);
  if (Number.isInteger(forced) && forced > 0) return forced;
  return Math.max(2, os.cpus().length);
}
// THE SHARE: every sharded leg of a run gets the same shards — so a leg's partition of the suite, and with it which tests
// share a page, is the same in every run on this machine —, SIDE_BY_SIDE of them fitting the width at once (fewer when the
// run holds fewer sharded legs: the presuite's two each take half). Four side by side keep each leg short enough that
// the run's last legs end together (a list schedule of the gauntlet's legs at their measured costs ends within a few
// percent of the floor at a quarter of the width, and further from it at a half or a third, whose rounds do not divide
// the legs).
const SIDE_BY_SIDE = 4;
function shareOf(width, names) {
  const sharded = names.filter((n) => L.isSharded(L.legNamed(n))).length;
  return Math.max(1, Math.floor(width / Math.max(1, Math.min(SIDE_BY_SIDE, sharded))));
}
// THE QUIET RULE, the one bound on a leg's steps: a step whose log has not grown for QUIET_SECS is killed with every
// process it started (lib/fg-supervisor.js quietMs). Every program a leg runs prints as it advances (a suite run as its
// tests complete, a self-test as its cases do), so a slow but advancing run is never killed however loaded the machine
// is — a time limit on the whole step was, and rotted as the suite grew. Ten minutes: no single unit of a leg's work
// (a test, a self-test case, a rig's check) comes near it.
const QUIET_SECS = process.env.FG_TEST_RAILS === '1' && Number(process.env.FG_QUIET_SECS) > 0 ? Number(process.env.FG_QUIET_SECS) : 600;
// the hint: browser-seconds each leg took on the last run OF ITS OWN KIND it passed, keyed `<run>:<leg>` (a leg's steps
// and its share differ by run: the presuite's `script` is two steps on a third of the width, the gauntlet's three on
// a quarter, so one run's number sorted the other's legs wrongly)
const WORK_FILE = () => tmp('fg-leg-work.json');
const readWork = () => { try { return JSON.parse(fs.readFileSync(WORK_FILE(), 'utf8')); } catch (e) { return {}; } };
function writeWork(work) { try { fs.writeFileSync(WORK_FILE(), JSON.stringify(work, null, 1) + '\n'); } catch (e) { /* a hint */ } }

// ---- a run: its legs under the budget, the diagnostic run of a failed leg, its tally ---------------------------------
// a run of the gauntlet or the presuite (`place`): its legs' results, its tally, its verdict, the flags it built with
function newRun(place, buildFlags = []) { return { res: [], tally: '', ok: true, place, buildFlags }; }
// run_packed <legs…>: every leg under the budget — `width` browsers, `shards` to each sharded leg —,
// browsers not culled once the run has begun; each reported as it ends; the results kept in the run's own order (the
// tally's).
async function runPacked(run, names, width, shards) {
  const extra = { FIZZYGUM_KEEP_STALE_BROWSERS: '1', FG_PARALLEL: '1' };
  const work = readWork();
  const need = (n) => Math.min(width, L.browsersOf(L.legNamed(n), shards));
  const key = (n) => `${run.place}:${n}`;
  const hint = (n) => (Object.prototype.hasOwnProperty.call(work, key(n)) ? Number(work[key(n)]) : Infinity);
  const wide = (n) => need(n) > shards;
  const queue = names.slice().sort((a, b) => (wide(b) - wide(a)) || (hint(b) - hint(a)) || (names.indexOf(a) - names.indexOf(b)));
  const running = new Map(), results = new Map();
  let free = width;
  while (queue.length || running.size) {
    if (stopped()) queue.length = 0;        // interrupted: nothing new starts; the running legs end as their trees are killed
    for (let i = 0; i < queue.length;) {
      const n = queue[i], k = need(n);
      if (k > free) { i++; continue; }
      queue.splice(i, 1);
      free -= k;
      const t0 = Date.now();
      running.set(n, runLeg(n, extra, shards, run.place, run.buildFlags).catch(() => 1).then((rc) => ({ n, rc, k, secs: (Date.now() - t0) / 1000 })));
    }
    if (!running.size) break;
    const done = await Promise.race(running.values());
    running.delete(done.n);
    free += done.k;
    results.set(done.n, done.rc);
    if (done.rc === 0) work[key(done.n)] = Math.round(done.k * done.secs);
    say(`--- ${done.n} (rc=${done.rc}, ${await legSecs(done.n)}, ${done.k} browser${done.k === 1 ? '' : 's'}) ---`);
    await legHeadline(done.n);
  }
  writeWork(work);
  for (const n of names) if (results.has(n)) run.res.push([n, results.get(n)]);
}
// collect_and_retry: a passed leg tallies; a failed one FAILS the run, and is run once more, ALONE, as a DIAGNOSTIC:
// whether it fails alone too is printed and tallied (`FAIL(passed-alone)` / `FAIL`), never a pass. A leg that passes
// only alone is a load-sensitive fault still to be found: a retry that read it as a pass hid exactly that (the owner's
// ruling of 2026-12-09, Fizzygum-tests/.scratch/test-determinism-loop/LEDGER.md Q4; before it, `PASS-serial-only`
// made the run `OK(warn)`). The run's own log, failure images and what its programs wrote (keepWhatItWrote) are kept
// beside the alone run's. A row with a `diagnostic` replays only what its run's log names as failed (legs.js
// diagnosticArgs: the self-test leg its failed files, the hold its calls not seen noticed); one whose log names nothing
// replays whole.
async function collectAndRetry(run) {
  for (const [n, rc] of run.res) {
    if (stopped()) return;
    if (rc === 0) { run.tally += ` ${n}:PASS(${await legSecs(n)}${sleptNote(n)})`; continue; }
    run.ok = false;
    const lg = tmp(`fg-${n}.log`), imgs = tmp(`fg-${n}.failure-images`), pimgsDir = tmp(`fg-${n}.parallel-fail.images`);
    let lines = [];
    try { lines = fs.readFileSync(lg, 'utf8').split('\n'); } catch (e) { /* no log: nothing named */ }
    let more = [];
    try { more = L.diagnosticArgs(L.legNamed(n), lines); } catch (e) { /* the whole leg */ }
    ban(`${n} FAILED in the run (rc=${rc}) — running ${more.length ? 'what failed (' + more[0] + ')' : 'it'} again, alone, to see whether it fails alone too (the run fails either way)`);
    outTail(lg, 15);
    try { fs.copyFileSync(lg, tmp(`fg-${n}.parallel-fail.log`)); } catch (e) { /* as bash's cp 2>/dev/null */ }
    fs.rmSync(pimgsDir, { recursive: true, force: true });
    let pimgs = '';
    if (nonEmptyDir(imgs)) { fs.renameSync(imgs, pimgsDir); pimgs = `; its failure images at ${pimgsDir}`; }
    const kept = keepWhatItWrote(n, lines);
    const keptNote = kept ? `; what it wrote at ${kept}` : '';
    await killBrowsers();
    const rc2 = await runLeg(n, {}, budgetWidth(), run.place, run.buildFlags, more);
    if (rc2 === 0) {
      run.tally += ` ${n}:FAIL(passed-alone)`;
      say(`✗ ${n}: FAILED in the run, ${more.length ? 'what failed ' : ''}PASSED alone — a load-sensitive fault to find, never a pass (see Fizzygum-tests/DETERMINISM.md); the run's log kept at ${tmp(`fg-${n}.parallel-fail.log`)}${pimgs}${keptNote}`);
    } else {
      run.tally += ` ${n}:FAIL`;
      say(`--- ${n} failed alone too ---`); outTail(lg, 25);
      if (nonEmptyDir(imgs)) say(`  failure images: ${imgs}`);
      if (kept) say(`  what it wrote in the run: ${kept}`);
    }
  }
}
function nonEmptyDir(d) { try { return fs.readdirSync(d).length > 0; } catch (e) { return false; } }
// What a failed leg's programs wrote outside its log, which its run alone would write again: an audited gate's
// per-test buckets and suite log, the hold's replay logs. A program names each such path in its log by one line,
// `<program>: writes <absolute path>` (Fizzygum-tests/scripts/lib/audited-suite.js runAuditedSuite, the hold in
// scripting-api-gate.js), and each is moved to /tmp/fg-<leg>.parallel-fail.kept/ before the leg runs alone. Only a
// path inside the tests repo's .scratch/ moves: a log is not a list of what fg may take. → the kept dir, or ''.
const WRITES = /^[\w-]+: writes (\/.+)$/;
function keepWhatItWrote(n, lines) {
  const kept = tmp(`fg-${n}.parallel-fail.kept`), scratch = path.join(FT, '.scratch') + path.sep;
  fs.rmSync(kept, { recursive: true, force: true });
  const named = new Set(lines.map((l) => WRITES.exec(l)).filter(Boolean).map((m) => path.resolve(m[1])));
  const paths = [...named].filter((p) => p.startsWith(scratch) && fs.existsSync(p));
  if (!paths.length) return '';
  fs.mkdirSync(kept, { recursive: true });
  paths.forEach((p, i) => {
    const to = path.join(kept, fs.existsSync(path.join(kept, path.basename(p))) ? `${i}-${path.basename(p)}` : path.basename(p));
    try { fs.renameSync(p, to); } catch (e) { fs.cpSync(p, to, { recursive: true }); fs.rmSync(p, { recursive: true, force: true }); }
  });
  return kept;
}
// legs_all_ran <leg…>: a leg the run named with no result fails the run
function legsAllRan(run, names) {
  const ran = new Set(run.res.map(([n]) => n));
  for (const n of names) if (!ran.has(n)) { run.tally += ` ${n}:NEVER-RAN`; run.ok = false; say(`✗ ${n} never ran: the run never started it`); }
}
const minsSecs = (s) => `${Math.floor(s / 60)}m${s % 60}s`;
// a run a signal interrupted stops between its phases: its exit code (its verdict says INTERRUPTED), else 0
const stopped = () => sup.interruptedRc() || 0;

// ---- presuite and gauntlet --------------------------------------------------------------------------------------------
// INNER-LOOP tier: build + the presuite's legs at once (the suite at 8 shards)
async function presuite(args) {
  verdictStart('presuite');
  if (await suiteProfileOrRefuse(args)) { verdictEnd('presuite', 2, 'REFUSED — the profile ships no harness page'); return 2; }
  const p = tableNames('presuite');
  if (p.error) { sup.err(p.error + '\n'); verdictEnd('presuite', 2, 'REFUSED — the leg table (buildSystem/legs.js) cannot be run'); return 2; }
  legsPending('presuite', p.names);
  const tAll = seconds();
  if (await runLint()) { verdictEnd('presuite', 1, 'FAILED — lint'); return stopped() || 1; }
  if (await fgBuild(args, { deferGates: true })) { verdictEnd('presuite', 1, 'FAILED — build'); return stopped() || 1; }
  if (stopped()) return stopped();
  await killBrowsers();
  const run = newRun('presuite', args);
  const width = budgetWidth(), shards = shareOf(width, p.names);
  ban(`PRESUITE: ${p.names.join(' ∥ ')}   — a budget of ${width} browsers, ${shards} to each sharded leg`);
  await runPacked(run, p.names, width, shards);
  if (stopped()) return stopped();
  await collectAndRetry(run);
  if (stopped()) return stopped();
  legsAllRan(run, p.names);
  const total = seconds() - tAll;
  if (run.ok) { ban(`PRESUITE OK —${run.tally} — total ${minsSecs(total)}`); verdictEnd('presuite', 0, `OK —${run.tally} total=${total}s`); return 0; }
  ban(`PRESUITE FAILED —${run.tally} — total ${minsSecs(total)}`); verdictEnd('presuite', 1, `FAILED —${run.tally} total=${total}s`); return 1;
}

async function gauntlet(args) {
  verdictStart('gauntlet');
  if (await suiteProfileOrRefuse(args)) { verdictEnd('gauntlet', 2, 'REFUSED — the profile ships no harness page'); return 2; }
  const g = tableNames('gauntlet');
  if (g.error) { sup.err(g.error + '\n'); verdictEnd('gauntlet', 2, 'REFUSED — the leg table (buildSystem/legs.js) cannot be run'); return 2; }
  const all = g.names;
  legsPending('gauntlet', all);
  if (process.env.FG_GAUNTLET_SERIAL === '1') {
    // the SERIAL escape hatch: the table's legs one after another, in table order, each with the whole width
    if (await fgBuild(args, { deferGates: true })) { verdictEnd('gauntlet', 1, 'FAILED — build'); return stopped() || 1; }
    let tally = '', ok = true;
    for (const n of all) {
      if (stopped()) return stopped();
      await killBrowsers();
      const rc = await runLeg(n, {}, budgetWidth(), 'gauntlet', args);
      say(`--- ${n} ---`); await legHeadline(n);
      if (rc === 0) tally += ` ${n}:PASS${slept.has(n) ? `(slept ${slept.get(n)}s)` : ''}`;
      else { tally += ` ${n}:FAIL`; ok = false; outTail(tmp(`fg-${n}.log`), 15); }
    }
    if (stopped()) return stopped();
    if (ok) { ban(`GAUNTLET OK —${tally}`); verdictEnd('gauntlet', 0, `OK —${tally}`); return 0; }
    ban(`GAUNTLET FAILED —${tally}`); verdictEnd('gauntlet', 1, `FAILED —${tally}`); return 1;
  }
  // the PARALLEL path: lint, build, ONE browser kill, every leg under the budget, then a failed leg's diagnostic run alone
  const tAll = seconds();
  if (await runLint()) { verdictEnd('gauntlet', 1, 'FAILED — lint'); return stopped() || 1; }
  if (await fgBuild(args, { deferGates: true })) { verdictEnd('gauntlet', 1, 'FAILED — build'); return stopped() || 1; }
  if (stopped()) return stopped();
  await killBrowsers();
  const run = newRun('gauntlet', args);
  const width = budgetWidth(), shards = shareOf(width, all);
  ban(`GAUNTLET: ${all.length} legs under a budget of ${width} browsers, ${shards} to each sharded leg, a leg wider than that first, then longest first`);
  await runPacked(run, all, width, shards);
  if (stopped()) return stopped();
  await collectAndRetry(run);
  if (stopped()) return stopped();
  legsAllRan(run, all);
  const total = seconds() - tAll;
  if (run.ok) { ban(`GAUNTLET OK —${run.tally} — total ${minsSecs(total)}`); verdictEnd('gauntlet', 0, `OK —${run.tally} total=${total}s`); return 0; }
  ban(`GAUNTLET FAILED —${run.tally} — total ${minsSecs(total)}`); verdictEnd('gauntlet', 1, `FAILED —${run.tally} total=${total}s`); return 1;
}

module.exports = { FZ, FT, ROOT, TMP, tmp, L, railsRefusal, setVar, vars, childEnv, out, say, ban, stamp, seconds, forEachLine,
  grepLast, fileHas, tailText, outTail, launch, capture, withLog, killBrowsers, verdictStart, verdictEnd, openVerdicts,
  markRunning, runningFile, readRunning, runningFiles, killStaleRuns, acquireLongOp, machineAllowsLongOp, releaseAll, tableNames, BUILD_VIOLATION, fgBuild, suiteProfileOrRefuse, fgSuite, runLint, legsPending, runLeg,
  legSecs, legHeadline, newRun, budgetWidth, shareOf, runPacked, QUIET_SECS, collectAndRetry, legsAllRan, presuite, gauntlet, tailHead, onPath, machineHogs };

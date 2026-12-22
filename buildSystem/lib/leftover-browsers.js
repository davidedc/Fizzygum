'use strict';
// leftover-browsers.js — the ONE answer to "which headless test browsers did a dead run leave behind", and their kill.
// fg asks it before a run and in `fg killz` / `fg status`; every headless runner asks it as it starts
// (cullLeftoverBrowsers). Leftovers pile up over a session and starve the machine.
//
// A LEFTOVER IS A TEST BROWSER NO LIVING PROCESS HOLDS; a browser in use is never killed, whoever started it. So any
// number of runs may start beside each other, and none has to be told to spare another's. Read from one `ps` snapshot,
// by parent links, as measured on macOS (2026-12-22):
//   - a run that lives is an ancestor of its browser (node → chrome-headless-shell; node → pw_run.sh → Playwright), so a
//     test-browser process with an ancestor that is neither a test browser nor pid 1 is HELD;
//   - a Chrome whose run was killed lives on, handed to pid 1: it, and every process under it, is left over;
//   - WebKit's helpers (…/com.apple.WebKit.*.xpc/…) and Chrome's crash handler are children of pid 1 from their start, so
//     where they stand says nothing: one is left over only where no HELD browser of its kind is left to be its owner.
//     (A WebKit whose run was killed ends by itself, helpers included: its pipe closed.)
// A run that is stuck, not dead, still holds its browsers: killing THAT process is what makes them leftovers, and
// `held` names it.
//
// A test browser is known by its PROGRAM, under Puppeteer's cache or Playwright's — never by a word anywhere in a
// command line, which a person's own Chrome or Safari, or a runner given `--browser=webkit`, may hold too.
//
// Its proofs: leftover-browsers-selftest.js (the rule, on snapshots as measured), and the tests repo's
// scripts/leftover-browsers-selftest-headless.js (real browsers, one held and one left over).

const { spawnSync } = require('child_process');

// the program a command line runs, `sh`/`bash` in front of a script passed over
const BROWSER = /^(?:(?:\/bin\/)?(?:ba)?sh )?\/[^ ]*\/(?:\.cache\/puppeteer|(?:\.cache|Caches)\/ms-playwright)\/([a-z]+)/;
const DETACHED = /\.xpc\/Contents\/MacOS\/|chrome_crashpad_handler/;

// `ps -o pid=,ppid=,command=` text → [{ pid, ppid, command }]
function parseProcesses(text) {
  return text.split('\n').map((l) => /^\s*(\d+)\s+(\d+)\s+(.*)$/.exec(l)).filter(Boolean)
    .map((m) => ({ pid: Number(m[1]), ppid: Number(m[2]), command: m[3] }));
}

// → { leftover: [process…], held: [{ pid, command, browsers }] }: the runs holding test browsers, by the nearest
// ancestor that is no browser, `browsers` the pids of those each holds
function sortBrowsers(processes) {
  const byPid = new Map(processes.map((p) => [p.pid, p]));
  const kind = (p) => { const m = BROWSER.exec(p.command); return m && (/^chrom/.test(m[1]) ? 'chrome' : m[1]); };
  const browsers = processes.filter(kind);
  const holderOf = (p) => {
    const seen = new Set();
    let at = p;
    while (at && kind(at) && !seen.has(at.pid)) { seen.add(at.pid); at = byPid.get(at.ppid); }
    return at && !kind(at) && at.pid > 1 ? at : undefined;
  };
  const held = new Map(), heldKinds = new Set(), leftover = [];
  for (const p of browsers) {
    const holder = holderOf(p);
    if (!holder) continue;
    heldKinds.add(kind(p));
    if (!held.has(holder.pid)) held.set(holder.pid, { pid: holder.pid, command: holder.command, browsers: [] });
    if (p.ppid === holder.pid) held.get(holder.pid).browsers.push(p.pid);
  }
  for (const p of browsers) if (!holderOf(p) && !(DETACHED.test(p.command) && heldKinds.has(kind(p)))) leftover.push(p);
  return { leftover, held: [...held.values()] };
}

// the browsers now; undefined where `ps` cannot say (then nothing is killed)
function testBrowsers() {
  const r = spawnSync('ps', ['-A', '-ww', '-o', 'pid=,ppid=,command='], { encoding: 'utf8', maxBuffer: 64 * 1024 * 1024, timeout: 10000 });
  return r.status === 0 && typeof r.stdout === 'string' ? sortBrowsers(parseProcesses(r.stdout)) : undefined;
}

// Kill every leftover, and wait until each is gone (2 s at most: a killed process is the system's to end).
// → how many were killed. `who` names the caller in the one line said when there were any.
function cullLeftoverBrowsers(who) {
  const now = testBrowsers();
  if (!now || !now.leftover.length) return 0;
  for (const p of now.leftover) { try { process.kill(p.pid, 'SIGKILL'); } catch (e) { /* gone already */ } }
  const gone = (p) => { try { process.kill(p.pid, 0); return false; } catch (e) { return true; } };
  for (let i = 0; i < 40 && !now.leftover.every(gone); i++) Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, 50);
  if (who) console.log(`[${who}] killed ${now.leftover.length} process(es) of test browsers a dead run left behind`);
  return now.leftover.length;
}

module.exports = { cullLeftoverBrowsers, testBrowsers, sortBrowsers, parseProcesses };

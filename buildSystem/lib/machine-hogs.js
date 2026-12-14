'use strict';
// machine-hogs.js — the KNOWN things that eat this Mac's cores and stretch or fail a long run, each named with its fix.
// Read by fg's PRE-FLIGHT (fg-commit-point.js verdictStart: every long operation, a `⚠ PRE-FLIGHT:` line per finding,
// `hogs=<names>` in its RUNNING verdict) and by `fg status` (its `machine:` line). A gauntlet's width assumes its cores
// are free, so a hog makes a run slow or makes FAILs that are the machine's, not the code's — the thing to do is fix
// the machine, then run. A finding changes no verdict; one marked `blocks` (the screensaver, below) stops every long
// operation before it starts (fg-commit-point.js machineAllowsLongOp: REFUSED, exit 2, its fix in the refusal). Each
// finding below was met for real:
//
// SPOTLIGHT STUCK ON A VOLUME (2026-12-08/09, the test-determinism loop's Q1): `mdutil -a -s` answered
//   `Error: unexpected indexing state.  kMDConfigSearchLevelTransitioning` for two external exFAT drives, and mds +
//   mds_stores (+ mdsync, + UVFSService, the user-space exFAT driver it reads them through) took 2.3–3.3 cores for
//   days, through every gauntlet. System Settings → Spotlight → Search Privacy took the HFS+ drive but refused both
//   exFAT ones ("unknown error"). What cleared it, run by the owner (sudo; their own Terminal):
//     sudo mdutil -X "<vol>"       deletes that drive's Spotlight catalogue (its .Spotlight-V100: the index, never a file)
//     sudo mdutil -i off "<vol>"   no more indexing of that drive (Finder still shows it; Spotlight search skips it)
//   mds + mds_stores went 143 % → 0 % within a minute. A stuck BOOT volume (/ or /System/Volumes/…) is rebuilt
//   instead, `sudo mdutil -E "<vol>"`: turning it off would turn off Spotlight search for the whole Mac. If mds stays
//   busy after the fix, `sudo killall mds` restarts it (launchd starts it again by itself). The script that did it,
//   with its log: Fizzygum-tests/.scratch/test-determinism-loop/spotlight-fix.sh (local, not versioned).
// SPOTLIGHT BUSY, NO VOLUME STUCK: mds-family CPU past a whole core (the ps %cpu, a ~1-min decaying average). A
//   normal re-index — a new drive, a big copy, the first build of a tree — ends by itself; a burst under a core is
//   ordinary and is not named. If it lasts, `mdutil -a -s` says which volume.
// THE LEGACY SCREENSAVER (2026-10-28, and again since): `legacyScreenSaver-x86_64` (Rosetta) sticks for days, at
//   ~100 % CPU on 2026-10-28 (a gauntlet drained the battery 36 % → 8 % while plugged in) and at ~35 % from 2026-12-11
//   to 12-14, under the 50 % this table then asked of it, through three days of timing runs. The owner: kill it
//   whenever it is seen, and no run starts beside it (2026-12-14). So it is a finding whenever its process exists, at
//   any CPU, and it BLOCKS: a long operation never starts while it runs. (While fg runs, its `caffeinate -d` holds the
//   display awake, which keeps a screensaver from starting.)
//
// findHogs(psText, mdutilText) is pure (its cases: machine-hogs-selftest.js); readHogs() asks this machine (ps, and
// mdutil where there is one: a machine with no Spotlight has nothing stuck), each bounded at 5 s, and a reading that
// fails is no finding: only a hog seen running stops a run, never a reading that failed.

const { execFileSync } = require('child_process');

const SPOTLIGHT = new Set(['mds', 'mds_stores', 'mdworker', 'mdworker_shared', 'mdsync', 'corespotlightd']);
const SPOTLIGHT_CORES = 100;     // % of one core, the family's sum
const SCREENSAVER = /legacyScreenSaver/;
const STUCK = /kMDConfigSearchLevelTransitioning|^Error:/;
const BOOT_VOLUME = /^\/$|^\/System\/Volumes\//;
const WHY = ' (why: Fizzygum/buildSystem/lib/machine-hogs.js)';

// `ps -A -o pid=,%cpu=,comm=` → [{ pid, cpu, name }] (name: the basename of the command's path)
function readPs(text) {
  const rows = [];
  for (const line of String(text || '').split('\n')) {
    const m = /^\s*(\d+)\s+([\d.]+)\s+(.+?)\s*$/.exec(line);
    if (m) rows.push({ pid: Number(m[1]), cpu: Number(m[2]), name: m[3].split('/').pop() });
  }
  return rows;
}

// `mdutil -a -s` → [{ volume, state }]: a volume's line ends with ':' at column 0, its state is the indented line after
function readMdutil(text) {
  const vols = [];
  for (const line of String(text || '').split('\n')) {
    if (/^\S.*:$/.test(line)) vols.push({ volume: line.slice(0, -1), state: '' });
    else if (vols.length && /^\s+\S/.test(line) && !vols[vols.length - 1].state) vols[vols.length - 1].state = line.trim();
  }
  return vols;
}

const pct = (n) => `${Math.round(n)} %`;

function findHogs(psText, mdutilText) {
  const found = [];
  const stuck = readMdutil(mdutilText).filter((v) => STUCK.test(v.state));
  for (const v of stuck) {
    const boot = BOOT_VOLUME.test(v.volume);
    found.push({ name: 'spotlight-stuck', line: `Spotlight is stuck on "${v.volume}" (${v.state})`,
      fix: boot ? `sudo mdutil -E "${v.volume}"   (rebuilds that volume's index; Spotlight stays on)${WHY}`
        : `sudo mdutil -X "${v.volume}" && sudo mdutil -i off "${v.volume}"   (deletes only Spotlight's catalogue of that drive, then stops indexing it; System Settings' Search Privacy refuses an exFAT drive)${WHY}` });
  }
  const rows = readPs(psText);
  const family = rows.filter((r) => SPOTLIGHT.has(r.name));
  const sum = family.reduce((s, r) => s + r.cpu, 0);
  if (sum >= SPOTLIGHT_CORES) {
    const top = family.filter((r) => r.cpu >= 5).sort((a, b) => b.cpu - a.cpu).map((r) => `${r.name} ${pct(r.cpu)}`).join(', ');
    found.push({ name: 'spotlight-busy', line: `Spotlight is using ${pct(sum)} of a core (${top})`,
      fix: (stuck.length ? 'the stuck volume above is the likely cause: fix it first'
        : 'a re-index ends by itself; if it lasts, `mdutil -a -s` says which volume, and `sudo mdutil -i off "<vol>"` stops it there')
        + '; `sudo killall mds` restarts Spotlight if it stays busy' + WHY });
  }
  for (const r of rows.filter((x) => SCREENSAVER.test(x.name))) {
    found.push({ name: 'screensaver', blocks: true, line: `the legacy screensaver is running at ${pct(r.cpu)} (${r.name}, pid ${r.pid})`,
      fix: `kill ${r.pid}   (the owner's standing wish: kill it whenever it is seen; no run starts beside it)${WHY}` });
  }
  return found;
}

function ask(prog, args) {
  try { return execFileSync(prog, args, { encoding: 'utf8', timeout: 5000, stdio: ['ignore', 'pipe', 'ignore'] }); } catch (e) { return ''; }
}
function readHogs() {
  return findHogs(ask('ps', ['-A', '-o', 'pid=,%cpu=,comm=']), ask('mdutil', ['-a', '-s']));
}

module.exports = { findHogs, readHogs, readPs, readMdutil };

'use strict';
// machine-hogs-selftest.js — lib/machine-hogs.js's findings on canned `ps` and `mdutil` readings, each one met for real
// (its header), and on this machine's own readings (no throw, whatever they hold). Run by buildSystem/run-selftests.js
// on every build.

const { findHogs, readHogs, readPs, readMdutil } = require('./machine-hogs');
const t = require('./selftest-verdict').cases('machine-hogs');

const SL = '/System/Library/Frameworks/CoreServices.framework/Frameworks/Metadata.framework/Versions/A/Support/';
const UVFS = '/System/Library/PrivateFrameworks/UVFSXPCService.framework/Versions/A/XPCServices/UVFSService.xpc/Contents/MacOS/UVFSService';
const SAVER = '/System/Library/Frameworks/ScreenSaver.framework/PlugIns/legacyScreenSaver-x86_64.appex/Contents/MacOS/legacyScreenSaver-x86_64';
const SHEET = '/System/Library/Frameworks/PassKit.framework/PlugIns/com.apple.PassKit.PaymentAuthorizationUIExtension.appex/Contents/MacOS/com.apple.PassKit.PaymentAuthorizationUIExtension';
const CONTACTSD = '/System/Library/Frameworks/Contacts.framework/Support/contactsd';
const ps = (rows) => rows.map(([pid, cpu, comm]) => `${String(pid).padStart(6)} ${String(cpu).padStart(5)} ${comm}`).join('\n') + '\n';
const QUIET_PS = ps([[1, 0.3, '/sbin/launchd'], [98016, 0.0, SL + 'mds'], [98018, 0.4, SL + 'mds_stores'], [1182, 21.6, UVFS],
  [500, 310.2, '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome']]);
const md = (vols) => vols.map(([v, s]) => `${v}:\n\t${s} \n`).join('');
const QUIET_MD = md([['/', 'Indexing enabled.'], ['/System/Volumes/Data', 'Indexing enabled.'], ['/Volumes/WD 10TB', 'Indexing disabled.'],
  ['/Volumes/4TB SSD San', 'Indexing and searching disabled.']]);
const STUCK_STATE = 'Error: unexpected indexing state.  kMDConfigSearchLevelTransitioning';
const names = (f) => f.map((x) => x.name).join(',');

// the readers
const rows = readPs(QUIET_PS);
t.check(rows.length === 5 && rows[1].name === 'mds' && rows[1].pid === 98016 && rows[4].name === 'Google Chrome' && rows[4].cpu === 310.2,
  'ps: pid, %cpu and the command\'s basename (a path with spaces kept whole)', JSON.stringify(rows));
const vols = readMdutil(QUIET_MD);
t.check(vols.length === 4 && vols[2].volume === '/Volumes/WD 10TB' && vols[2].state === 'Indexing disabled.',
  'mdutil -a -s: each volume (a name with spaces) and its state line, trimmed', JSON.stringify(vols));

// a quiet machine: nothing — a busy BROWSER and the exFAT driver at a fifth of a core are no hog of this table's
let f = findHogs(QUIET_PS, QUIET_MD);
t.check(f.length === 0, 'a quiet machine (Chrome at 3 cores, UVFSService at 22 %, drives indexed or disabled): no finding', names(f));
t.check(findHogs('', '').length === 0, 'readings that failed (empty): no finding, no throw');

// 2026-12-08/09: Spotlight stuck on two exFAT drives, mds + mds_stores at 143 %
const STUCK_MD = md([['/', 'Indexing enabled.'], ['/Volumes/4TB SSD T7', STUCK_STATE], ['/Volumes/WD 10TB', STUCK_STATE]]);
const BUSY_PS = ps([[98016, 94.4, SL + 'mds'], [98018, 48.7, SL + 'mds_stores'], [98037, 10.8, SL + 'mdsync'], [1182, 19.4, UVFS]]);
f = findHogs(BUSY_PS, STUCK_MD);
t.check(names(f) === 'spotlight-stuck,spotlight-stuck,spotlight-busy', 'the 2026-12-09 machine: both stuck drives, then Spotlight busy', names(f));
t.check(f[1].line === `Spotlight is stuck on "/Volumes/WD 10TB" (${STUCK_STATE})`, 'a stuck volume is named with mdutil\'s own words', f[1].line);
t.check(f[1].fix.startsWith('sudo mdutil -X "/Volumes/WD 10TB" && sudo mdutil -i off "/Volumes/WD 10TB"') && /lib\/machine-hogs\.js/.test(f[1].fix),
  'its fix: the two commands that cleared it, quoted for a name with spaces, and where the why is', f[1].fix);
t.check(/^Spotlight is using 154 % of a core \(mds 94 %, mds_stores 49 %, mdsync 11 %\)$/.test(f[2].line),
  'Spotlight busy: the family\'s sum and its members past 5 % (UVFSService not counted: any read of an exFAT drive uses it)', f[2].line);
t.check(/^the stuck volume above is the likely cause/.test(f[2].fix), 'busy beside a stuck volume: points at the stuck volume', f[2].fix);

// a stuck BOOT volume is rebuilt, never turned off
f = findHogs(QUIET_PS, md([['/System/Volumes/Data', STUCK_STATE]]));
t.check(f.length === 1 && f[0].fix.startsWith('sudo mdutil -E "/System/Volumes/Data"') && !/-i off/.test(f[0].fix),
  'a stuck boot volume: rebuild it (mdutil -E), never turn Spotlight off for the Mac', f[0] && f[0].fix);

// Spotlight busy with no volume stuck: named past a whole core, not under it
f = findHogs(ps([[98016, 60, SL + 'mds'], [98018, 45, SL + 'mds_stores'], [7, 3, SL + 'mdworker_shared']]), QUIET_MD);
t.check(names(f) === 'spotlight-busy' && /^a re-index ends by itself/.test(f[0].fix) && /mdworker_shared/.test(f[0].line) === false,
  'Spotlight at 108 % with no stuck volume: named, a re-index fix; a member under 5 % left out of the line', f[0] && `${f[0].line} | ${f[0].fix}`);
f = findHogs(ps([[98016, 60, SL + 'mds'], [98018, 39, SL + 'mds_stores']]), QUIET_MD);
t.check(f.length === 0, 'Spotlight at 99 %, a burst under a core: no finding', names(f));

// the legacy screensaver: 2026-10-28 at 106 %, 2026-12-11 to 12-14 at ~35 % (under the half a core once asked of it)
f = findHogs(ps([[4242, 106.3, SAVER]]), QUIET_MD);
t.check(names(f) === 'screensaver' && f[0].blocks === true && f[0].line === 'the legacy screensaver is running at 106 % (legacyScreenSaver-x86_64, pid 4242)' &&
  f[0].fix.startsWith('kill 4242'), 'the legacy screensaver at 106 %: named with its pid and the kill, and it BLOCKS', f[0] && `${f[0].line} | ${f[0].fix}`);
f = findHogs(ps([[4242, 34.8, SAVER]]), QUIET_MD);
t.check(names(f) === 'screensaver' && f[0].blocks === true && /running at 35 %/.test(f[0].line),
  'the screensaver at 35 % (the three days of 2026-12-11 to 12-14): a finding, and it blocks', f[0] && f[0].line);
f = findHogs(ps([[4242, 0, SAVER], [4243, 0.1, SAVER.replace('-x86_64', '')]]), QUIET_MD);
t.check(names(f) === 'screensaver,screensaver' && f.every((x) => x.blocks), 'the screensaver at 0 %, and the native one beside it: each process a blocking finding, whatever its CPU', names(f));
f = findHogs(BUSY_PS, STUCK_MD);
t.check(f.length === 3 && f.every((x) => !x.blocks), 'a Spotlight finding never blocks: it is named, with its fix', JSON.stringify(f.map((x) => x.blocks)));

// 2027-01-01: an Apple Pay sheet left running for thirteen days at 57 %, the contacts daemon answering it at 44 %
f = findHogs(ps([[1308, 44.0, CONTACTSD], [10267, 56.5, SHEET]]), QUIET_MD);
t.check(names(f) === 'applepay-sheet,contacts' && f.every((x) => !x.blocks) &&
  f[0].line === 'an Apple Pay sheet is using 57 % of a core (com.apple.PassKit.PaymentAuthorizationUIExtension, pid 10267)' && f[0].fix.startsWith('kill 10267') &&
  f[1].line === 'the contacts daemon is using 44 % of a core (contactsd, pid 1308)' && /^the Apple Pay sheet above is the likely cause: kill it first, then `kill 1308`/.test(f[1].fix),
  'the 2027-01-01 machine: the sheet with its kill, then the contacts daemon pointing at the sheet; neither blocks', JSON.stringify(f));
f = findHogs(ps([[1308, 44.0, CONTACTSD]]), QUIET_MD);
t.check(names(f) === 'contacts' && f[0].fix.startsWith('kill 1308') && /lib\/machine-hogs\.js/.test(f[0].fix),
  'the contacts daemon busy with no sheet beside it: named with its own kill, and where the why is', f[0] && f[0].fix);
f = findHogs(ps([[69408, 0.2, CONTACTSD], [70001, 24.4, SHEET]]), QUIET_MD);
t.check(f.length === 0, 'after the kills (contactsd at 0.2 %), and a sheet under a quarter of a core: no finding', names(f));
f = findHogs(ps([[69408, 25, CONTACTSD], [70001, 25, SHEET]]), QUIET_MD);
t.check(names(f) === 'applepay-sheet,contacts', 'each at a quarter of a core: named', names(f));
f = findHogs(ps([[4242, 0, SAVER], [10267, 56.5, SHEET]]), QUIET_MD);
t.check(names(f) === 'screensaver,applepay-sheet' && f[0].blocks === true && !f[1].blocks, 'the sheet beside the screensaver: both named, only the screensaver blocks', names(f));

// this machine: the real readings, whatever they hold, never throw and come back as findings
let real, threw;
try { real = readHogs(); } catch (e) { threw = e; }
t.check(!threw && Array.isArray(real) && real.every((x) => x.name && x.line && x.fix), 'this machine\'s own readings: findings or none, never a throw',
  threw ? threw.message : JSON.stringify(real));

t.done();

'use strict';
// run-selftests-selftest.js — the self-test runner's own two decisions, on canned input: the verdict it gives one run
// (judge), and whether a script's code offers a self-test outside the convention (offeredFlags). Its ship gate is the
// direction that matters for a runner: no run that did not PROVE a pass reads as a pass — a non-zero exit, a FAIL
// verdict, no verdict, a verdict that is not the last line, zero cases — and prose or an echo that merely NAMES a
// self-test flag is not code offering one. And what it prints of a failed file is every line the file wrote
// (failedOutput): the case that failed first is in it, however many passed after. Run by run-selftests.js itself, with
// every other self-test.

const path = require('path');
const { judge, failedOutput, offeredFlags, undiscovered, longestFirst, browsersOfFile, runAll } = require('./run-selftests');
const t = require('./lib/selftest-verdict').cases('run-selftests');

const RUNS = [
  // [what, run, expected token (undefined = pass)]
  ['a pass: exit 0, the PASS verdict last, N cases', { status: 0, stdout: '  ok   x\n[x] SELFTEST PASS — 3 cases\n' }, undefined],
  ['one case is a case', { status: 0, stdout: '[x] SELFTEST PASS — 1 case\n' }, undefined],
  ['exit 1 with a PASS verdict', { status: 1, stdout: '[x] SELFTEST PASS — 3 cases\n' }, 'SELFTEST_FAILED'],
  ['exit 0 with a FAIL verdict', { status: 0, stdout: '[x] SELFTEST FAIL — 1 of 3 cases\n' }, 'SELFTEST_FAILED'],
  ['killed by a signal (status null)', { status: null, stdout: '[x] SELFTEST PASS — 3 cases\n' }, 'SELFTEST_FAILED'],
  ['a spawn error', { status: 0, error: new Error('ETIMEDOUT'), stdout: '[x] SELFTEST PASS — 3 cases\n' }, 'SELFTEST_FAILED'],
  ['exit 0, nothing printed', { status: 0, stdout: '' }, 'SELFTEST_NO_VERDICT'],
  ['exit 0, an old-style "OK" line', { status: 0, stdout: 'gate-tokens-selftest OK\n' }, 'SELFTEST_NO_VERDICT'],
  ['exit 0, the verdict not on the last line', { status: 0, stdout: '[x] SELFTEST PASS — 3 cases\nmore output\n' }, 'SELFTEST_NO_VERDICT'],
  ['exit 0, zero cases', { status: 0, stdout: '[x] SELFTEST PASS — 0 cases\n' }, 'SELFTEST_VACUOUS'],
];
for (const [what, run, want] of RUNS) {
  const got = judge(run).token;
  t.check(got === want, `judge: ${what} -> ${got || 'pass'}`, `expected ${want || 'pass'}`);
}

{
  const failedFirst = { status: 1, stdout: '  FAIL the first case — why\n' + '  ok   a later case\n'.repeat(60) + '[x] SELFTEST FAIL — 1 of 61 cases\n', stderr: 'a stack\n' };
  const lines = failedOutput(failedFirst);
  t.check(lines.length === 63 && lines[0] === '  FAIL the first case — why' && lines[62] === 'a stack',
    'failedOutput: every line of a failed file, the case that failed first among them', `${lines.length} line(s), the first: ${lines[0]}`);
}

const FLAGS = [
  // [what, ext, text, expected number of offers]
  ['JS: an argv flag check', '.js', "if (argv.includes('--selftest')) run();", 1],
  ['JS: the hyphenated spelling in a KNOWN list', '.js', "const KNOWN = ['--test', '--self-test'];", 1],
  ['JS: an environment switch', '.js', 'if (process.env.CACHE_ORACLE_SELFTEST) plant();', 1],
  ['JS: a comment naming the flag', '.js', '// run it with --self-test\nconst x = 1;', 0],
  ['JS: a message naming the flag among other words', '.js', "console.log('see the --selftest mode');", 0],
  ['JS: a -selftest.js file name', '.js', "require('./png-selftest.js');", 0],
  ['shell: a flag on a code line', '.sh', 'node scripts/x.js --self-test', 1],
  ['shell: an environment switch assigned', '.sh', 'X_SELFTEST=1 bash run-gate.sh', 1],
  ['shell: an environment switch expanded', '.sh', 'if [ "${CACHE_ORACLE_SELFTEST:-0}" = 1 ]; then :; fi', 1],
  ['shell: a comment naming the flag', '.sh', '# pass --selftest to prove it', 0],
  ['shell: a word in an echo', '.sh', 'echo "SELFTEST OK"', 0],
  ['JS: a flag with a value', '.js', "if (argv.includes('--selftest=1')) run();", 1],
  ['JS: a lib/cli.js flag reader asking for one', '.js', "const plant = flagValue(argv, 'self-test');", 1],
  ['JS: a makeFlag reader asking for one', '.js', "const go = makeFlag(argv)('selftest');", 1],
  ['JS: a bracketed environment switch', '.js', "if (process.env['FOO_SELFTEST']) plant();", 1],
  ['JS: a destructured environment switch', '.js', 'const { FOO_SELFTEST } = process.env;', 1],
  ['JS: the convention kind passed to discover()', '.js', "const tests = discover('selftest');", 0],
  ['shell: a flag inside an echo', '.sh', 'echo "pass --selftest to prove it"', 0],
  ['Python: a flag literal', '.py', "if '--selftest' in sys.argv: run()", 1],
  ['Python: a comment naming the flag', '.py', '# pass --selftest to prove it', 0],
  ['another extension offers nothing', '.coffee', "x = '--selftest'", 0],
];
for (const [what, ext, text, want] of FLAGS) {
  const got = offeredFlags(text, ext).length;
  t.check(got === want, `offeredFlags: ${what} -> ${got}`, `expected ${want}`);
}

const root = '/r';
const files = ['buildSystem/a-selftest.js', 'buildSystem/b.selftest.js', 'scripts/c-self-test.js', 'docs/d-selftest.js',
  'scripts/e_selftest.mjs', 'buildSystem/plain.js'].map((f) => path.join(root, f));
const stray = undiscovered(files, new Set([files[0]])).map((f) => path.relative(root, f)).join(',');
t.check(stray === 'buildSystem/b.selftest.js,scripts/c-self-test.js,docs/d-selftest.js,scripts/e_selftest.mjs',
  `undiscovered: misnamed, misplaced and wrong-extension self-tests are reported, a discovered one and a plain file are not -> ${stray}`);
t.check(undiscovered([require.resolve('./run-selftests'), require.resolve('./lib/selftest-verdict')], new Set()).length === 0,
  'undiscovered: the runner and the verdict lib are the machinery, not self-tests');

// ---- the REAL runner on a planted miniature workspace (--umbrella=) -------------------------------------------------
// The cases above judge outputs and texts in memory; here the runner itself — discovery through lib/what-runs.js, the
// pool, the verdict reading, the two hiding rules, the exit — runs over a workspace written in tmp at run time (a
// committed fixture named like a self-test would itself fail the real build). The self-test switch is assembled, so
// this file never holds the literal it refuses.
const { proveGate } = require('./lib/planted-src');
const SWITCH = '--self' + 'test';
const verdict = (name, line) => `console.log(${JSON.stringify(`[${name}] SELFTEST ${line}`)});\n`;
const BS = 'Fizzygum/buildSystem/';
// the pool's start order: a file with no recorded time first, then longest first, ties in discovery order
{
  const order = longestFirst(['a', 'b', 'c', 'd', 'e'], { a: 1, b: 5, d: 3, e: 3 });
  t.check(order.join() === '2,1,3,4,0', 'longestFirst: the unrecorded file, then the longest; a tie keeps discovery order', order.join());
  t.check(longestFirst(['a', 'b'], {}).join() === '0,1', 'longestFirst: no record at all is discovery order');
}
// the browsers a headless file holds: one, or what its header says
{
  const head = "#!/usr/bin/env node\n'use strict';\n// p-selftest-headless.js — a proof\n// browsers: 2 — its rule needs two pages\n";
  t.check(browsersOfFile(head + 'run();\n') === 2, 'browsersOfFile: a `// browsers: 2` line in the header holds two');
  t.check(browsersOfFile("'use strict';\n// a proof\nrun();\n") === 1, 'browsersOfFile: no such line holds one');
  t.check(browsersOfFile("'use strict';\n// a proof\nrun();\n// browsers: 2\n") === 1, 'browsersOfFile: a line below the header states nothing');
  t.check(browsersOfFile("// browsers: 0\n") === 1 && browsersOfFile("// browsers: two\n") === 1, 'browsersOfFile: no positive whole number states nothing');
}
// the pool fills browsers: a file holds its slots, never more than the width at once; one that does not fit lets a
// later one start; one asking more than the width holds all of it; every report in discovery order. A stand-in ends on
// an EVENT, never after a time: one named in `until` holds until the log holds that line, every other ends at the next
// turn of the loop, so the order each case reads is the pool's however late a loaded machine runs a timer (with
// durations — a long one 60 ms, the rest 20 — the long one outlived two short ones only on an idle machine: in the
// gauntlet's static leg beside 16 browsers, 2026-12-14, it ended first).
async function poolCases() {
  const play = async (files, width, slotsOf, until = {}) => {
    let held = 0, most = 0;
    const log = [], reports = [], waiting = [];
    const note = (line) => { log.push(line); for (const w of waiting.splice(0)) if (!w()) waiting.push(w); };
    const run = (f) => new Promise((res) => {
      held += Math.min(width, slotsOf[f]); most = Math.max(most, held);
      const end = () => { held -= Math.min(width, slotsOf[f]); note('-' + f); res({ status: 0, stdout: '' }); };
      note('+' + f);
      const due = () => (until[f] === undefined || log.includes(until[f])) && (setImmediate(end), true);
      if (!due()) waiting.push(due);
    });
    await runAll(files, width, {}, (f) => reports.push(f), undefined, undefined, (f) => slotsOf[f], run);
    return { most, log: log.join(' '), reports: reports.join() };
  };
  const p = await play(['two-long', 'one-a', 'one-b', 'one-c'], 3, { 'two-long': 2, 'one-a': 1, 'one-b': 1, 'one-c': 1 }, { 'two-long': '+one-c' });
  t.check(p.most === 3 && p.log.startsWith('+two-long +one-a -one-a +one-b -one-b +one-c'),
    'runAll: a file marked two holds two of a pool of three; the plain files run one beside it', p.log);
  t.check(p.reports === 'two-long,one-a,one-b,one-c', 'runAll: every file reported, in discovery order', p.reports);
  const q = await play(['one-long', 'two', 'one-b'], 2, { 'one-long': 1, two: 2, 'one-b': 1 }, { 'one-long': '-one-b' });
  t.check(q.most === 2 && q.log.startsWith('+one-long +one-b -one-b -one-long +two'),
    'runAll: a file that does not fit waits, a later one starting into the browser it cannot use', q.log);
  const r = await play(['two', 'one'], 1, { two: 2, one: 1 });
  t.check(r.most === 1 && r.log === '+two -two +one -one', 'runAll: a file asking more than the width holds all of it, alone', r.log);
  const z = await play([], 3, {});
  t.check(z.reports === '' && z.most === 0, 'runAll: no file ends at once');
}

// the gate census's fixtures: a build that launches gates, a gate that names its rules, and a proof — a self-test that
// launches a gate through a proof helper it requires and calls, in code that never runs (the miniature has no lib/)
const registryGate = "const rules = require('./lib/gate-rules').forGate(__filename);\n";
const proofOf = (gate, name, call = true) => "const path = require('path');\n" +
  `const GATE = path.join(__dirname, '${gate}');\n` +
  `if (false) { const { proveGate } = require('./lib/planted-src');${call ? ' proveGate({ gate: GATE });' : ''} }\n` +
  verdict(name, 'PASS — 1 case');
// a workspace's fg: its entry point, and the commit point the gate census reads (lib/what-runs.js), requiring a leg
// table: here they launch nothing
const FG_LAUNCHING_NOTHING = {
  'Fizzygum/fg': '',
  [BS + 'fg-commit-point.js']: "require('./legs');\n",
  [BS + 'legs.js']: "module.exports = { LEGS: [], SUITE_RUNNER: 'scripts/run-all-headless.js', tableErrors: () => [] };\n",
};

proveGate({
  name: 'run-selftests',
  cases: t,
  gate: path.join(__dirname, 'run-selftests.js'),
  from: null,
  rail: '--umbrella=',
  pass: /^\[selftests\] OK — 1 self-test\(s\), 1 cases, /m,
  control: {
    plants: {
      'Fizzygum/build_it_please.sh': 'node buildSystem/g-gate.js\n',
      ...FG_LAUNCHING_NOTHING,
      // a gate that builds its own self-test's path (to skip it) reads as launching it: a self-test is still no gate
      [BS + 'g-gate.js']: registryGate + "const path = require('path');\nconst SELF = path.join(__dirname, 'g-gate-selftest.js');\n",
      [BS + 'g-gate-selftest.js']: proofOf('g-gate.js', 'g-gate'),
      [BS + 'mentions.js']: `// a comment may name ${SWITCH}; code may not offer it\n`,
      'Fizzygum-tests/tests/SystemTest_x/named-like.selftest.js': '// test content, not a script\n',
    },
  },
  runs: [{
    label: 'a failing, a silent and a vacuous self-test; a switch offered; a misnamed self-test',
    plants: {
      [BS + 'p-selftest.js']: verdict('p', 'PASS — 1 case'),
      [BS + 'f-selftest.js']: verdict('f', 'FAIL — 1 of 1 case') + 'process.exitCode = 1;\n',
      [BS + 'n-selftest.js']: '// says nothing\n',
      [BS + 'v-selftest.js']: verdict('v', 'PASS — 0 cases'),
      [BS + 'offers.js']: `const flag = '${SWITCH}';\n`,
      [BS + 'm.selftest.js']: verdict('m', 'PASS — 1 case'),
    },
    expect: {
      SELFTEST_FAILED: /^  SELFTEST_FAILED  Fizzygum\/buildSystem\/f-selftest\.js  \(exit 1, /m,
      SELFTEST_NO_VERDICT: /^  SELFTEST_NO_VERDICT  Fizzygum\/buildSystem\/n-selftest\.js  \(exit 0, /m,
      SELFTEST_VACUOUS: /^  SELFTEST_VACUOUS  Fizzygum\/buildSystem\/v-selftest\.js  \(exit 0, /m,
      SELFTEST_OUTSIDE_CONVENTION: /^  SELFTEST_OUTSIDE_CONVENTION  Fizzygum\/buildSystem\/offers\.js:1  /m,
      SELFTEST_UNDISCOVERED: /^  SELFTEST_UNDISCOVERED  Fizzygum\/buildSystem\/m\.selftest\.js$/m,
    },
    // two rows, each printed once: a broken proof's three rules share one, a self-test nothing runs the other
    advised: ['SELFTEST_FAILED', 'SELFTEST_NO_VERDICT', 'SELFTEST_VACUOUS', 'SELFTEST_OUTSIDE_CONVENTION', 'SELFTEST_UNDISCOVERED'],
    absent: [/mentions\.js|named-like/],
  }, {
    label: 'the headless tier',
    args: ['--headless'],
    plants: { [BS + 'h-selftest-headless.js']: verdict('h', 'FAIL — 1 of 1 case') + 'process.exitCode = 1;\n' },
    expect: { SELFTEST_FAILED: /^  SELFTEST_FAILED  Fizzygum\/buildSystem\/h-selftest-headless\.js  \(exit 1, /m },
    advised: ['SELFTEST_FAILED'],
  }, {
    // --only= (a failed leg's diagnostic): only the files it names run, each judged as ever; the others are not run
    label: '--only=: the one file it names runs and fails, the others planted beside it never run',
    args: ['--only=Fizzygum/buildSystem/f-selftest.js'],
    plants: {
      [BS + 'f-selftest.js']: verdict('f', 'FAIL — 1 of 1 case') + 'process.exitCode = 1;\n',
      [BS + 'n-selftest.js']: '// says nothing\n',
      [BS + 'p-selftest.js']: verdict('p', 'PASS — 1 case'),
    },
    expect: { SELFTEST_FAILED: /^  SELFTEST_FAILED  Fizzygum\/buildSystem\/f-selftest\.js  \(exit 1, /m },
    advised: ['SELFTEST_FAILED'],
    lines: [/^\[selftests\] node tier \(-selftest\.js\): 1 self-test\(s\) — .* \(only those --only= names\)$/m],
    absent: [/buildSystem\/[np]-selftest\.js/],
  }, {
    // a name that answers no self-test of the tier: nothing would run for it, so the run is refused, measuring nothing
    label: '--only= naming a file no self-test of the tier is: refused, INVALID',
    args: ['--only=Fizzygum/buildSystem/p-selftest.js,Fizzygum/buildSystem/gone-selftest.js'],
    plants: { [BS + 'p-selftest.js']: verdict('p', 'PASS — 1 case') },
    exit: 2,
    lines: [/^\[selftests\] ERROR — --only= names Fizzygum\/buildSystem\/gone-selftest\.js: no node tier \(-selftest\.js\) self-test by that path/m],
  }, {
    // a file that prints, then is STUCK (prints nothing more, a child alive): the QUIET bound kills it with its child, a
    // failure saying so; a file still printing past the bound, then passing, is never cut (it is slow, not stuck)
    label: 'the QUIET bound: a stuck self-test is killed and fails; a slow one that prints passes',
    args: ['--headless', '--quiet-secs=2'],
    plants: {
      [BS + 's-selftest-headless.js']: "console.log('begun');\nrequire('child_process').spawn(process.execPath, ['-e', 'setInterval(() => {}, 1000)'], { stdio: 'ignore' });\nsetInterval(() => {}, 1000);\n",
      [BS + 'w-selftest-headless.js']: "let n = 0; const i = setInterval(() => { console.log('advancing ' + (++n)); if (n === 12) { clearInterval(i); console.log('[w] SELFTEST PASS — 1 case'); } }, 400);\n",
    },
    expect: { SELFTEST_FAILED: /^  SELFTEST_FAILED  Fizzygum\/buildSystem\/s-selftest-headless\.js  \(exit ETIMEDOUT: printed nothing for 2s, /m },
    advised: ['SELFTEST_FAILED'],
    absent: [/SELFTEST_\w+  Fizzygum\/buildSystem\/w-selftest-headless/],
  }, {
    label: 'the gate census: a gate no proof launches, a gate that names no rule, a build step that says so, a proof that ' +
      'never calls its helper, a not-a-gate line below the header, a gate reached only as a row of the build\'s gate table',
    plants: {
      'Fizzygum/build_it_please.sh': ['noproof-gate', 'noreg-gate', 'step', 'callless-gate', 'late-gate']
        .map((g) => `node buildSystem/${g}.js\n`).join('')
        + 'node ./buildSystem/run-gates.js --noSyntaxCheck=false --shipsTests=true -- "${args[@]}"\n',
      ...FG_LAUNCHING_NOTHING,
      // the runner says why it is no gate; its table's one row names a script no text scan can read, so only the
      // table, read as data, makes it a gate
      [BS + 'run-gates.js']: "#!/usr/bin/env node\n'use strict';\n// not-a-gate: the runner of the table's gates\nrequire('./gates');\n",
      [BS + 'gates.js']: "const path = require('path');\nmodule.exports = { BUILD_ARGS: 'BUILD_ARGS', GATES: [{ script: " +
        "path.join(__dirname, ['table', 'gate'].join('-') + '.js'), args: [], when: 'checked', banner: 'b', failure: 'f' }] };\n",
      [BS + 'table-gate.js']: "console.log('no registry');\n",
      [BS + 'noproof-gate.js']: registryGate,
      [BS + 'noreg-gate.js']: "console.log('no registry');\n",
      [BS + 'noreg-gate-selftest.js']: proofOf('noreg-gate.js', 'noreg-gate'),
      [BS + 'step.js']: "#!/usr/bin/env node\n'use strict';\n// not-a-gate: a build step, writing what the gates read\nconsole.log('x');\n",
      [BS + 'callless-gate.js']: registryGate,
      [BS + 'callless-gate-selftest.js']: proofOf('callless-gate.js', 'callless-gate', false),
      [BS + 'late-gate.js']: registryGate + '// not-a-gate: below the code, so it states nothing about the file\n',
    },
    expect: {
      GATE_WITHOUT_PROOF: /^  GATE_WITHOUT_PROOF  Fizzygum\/buildSystem\/noproof-gate\.js$/m,
      GATE_WITHOUT_REGISTRY: /^  GATE_WITHOUT_REGISTRY  Fizzygum\/buildSystem\/noreg-gate\.js$/m,
    },
    advised: ['GATE_WITHOUT_PROOF', 'GATE_WITHOUT_REGISTRY'],
    lines: [/^  GATE_WITHOUT_PROOF  Fizzygum\/buildSystem\/callless-gate\.js$/m,
            /^  GATE_WITHOUT_PROOF  Fizzygum\/buildSystem\/late-gate\.js$/m,
            /^  GATE_WITHOUT_REGISTRY  Fizzygum\/buildSystem\/table-gate\.js$/m],
    absent: [/step\.js/],
  }],
});

poolCases().then(() => t.done(), (e) => { t.check(false, 'the pool cases ran', e.stack); t.done(); });

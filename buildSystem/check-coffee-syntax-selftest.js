'use strict';
// check-coffee-syntax-selftest.js — check-coffee-syntax.js proved able to BITE, by running the REAL gate (its listing
// through build.js --list-shippable --src=, the real meta-compiler, the real boot helper globals) on a planted src
// tree (lib/planted-src.js): a class member that does not parse fails, named by its FILE line; members whose compiled
// head declares a helper the strip cuts (`%%` → modulo, a parameter-default temporary → ref) fail, named by class and
// member. The forms the fragmented compile tolerates — a field set before a bare `super`, and the three provided
// helpers (`in`, a slice, `for own`) — pass; and a harness file's member that does not parse fails, named as the
// listing names it. Each failing run prints the advice the two rules share, once (lib/gate-advice.js). The STOCK
// RECIPES (the gate's third check): a DrawingTool whose table holds a comment-led first member and a `sizes` value
// passes, naming the members it compiled; stock members a tool cannot make — one the compiler refuses, one with a
// statement after its function, one whose compiled form the engine refuses — each fail, named by tool key and member,
// and the one that compiles does not; a table that does not evaluate on its own fails once; a DrawingTool with no
// table, or a table of no member, is a check that saw nothing, exit 2; and with no DrawingTool among the files checked
// the check checks nothing and says so. The tree is src/meta + src/boot + Widget and Utils (whose reading of a
// member's code, and code form of its name, the stock check runs) + the plants, beside a copy of the tests repo's
// code: the gate reads the meta-compiler and the helper globals from those, and the listing finds the plants where
// core's part claims the src root, the authoring part claims src/authoring and the harness part claims the harness.
// One case more holds the one piece of a tool's compile the gate COPIES, compileFGCode's engineRefusalOf, to its
// original in a boot file (below). Run by buildSystem/run-selftests.js on every build.

const fs = require('fs');
const os = require('os');
const path = require('path');
const { proveGate, SRC } = require('./lib/planted-src');

const base = fs.mkdtempSync(path.join(os.tmpdir(), 'check-coffee-syntax-selftest-'));
process.on('exit', () => fs.rmSync(base, { recursive: true, force: true }));
for (const d of ['meta', 'boot']) fs.cpSync(path.join(SRC, d), path.join(base, d), { recursive: true });
fs.mkdirSync(path.join(base, 'basic-widgets'));
fs.copyFileSync(path.join(SRC, 'basic-widgets', 'Widget.coffee'), path.join(base, 'basic-widgets', 'Widget.coffee'));
fs.copyFileSync(path.join(SRC, 'Utils.coffee'), path.join(base, 'Utils.coffee'));

const t = require('./lib/selftest-verdict').cases('check-coffee-syntax');

// THE COPY HELD TO ITS ORIGINAL. compileFGCode's engineRefusalOf lives in a boot file, which is no class record the
// gate could load it from, so the gate keeps it as a copy (ENGINE_REFUSAL_OF) written in the original's own
// CoffeeScript. Both are read as TEXT: the original, the boot file's lines from its `engineRefusalOf =` line through
// every line it indents; the copy, the gate's String.raw literal, whose text in the file is its value. One language
// on both sides, so the comparison normalises nothing a spelling could differ in: only line endings, and the blank
// lines around each. Any other difference fails: change the copy with the original.
{
  const readText = (p) => fs.readFileSync(p, 'utf8').replace(/\r\n/g, '\n');
  const BOOT_FILE = path.join(SRC, 'boot', 'loading-and-compiling-coffeescript-sources.coffee');
  const bootLines = readText(BOOT_FILE).split('\n');
  const start = bootLines.findIndex((l) => /^engineRefusalOf = /.test(l));
  let end = start + 1;
  while (start >= 0 && end < bootLines.length && (bootLines[end] === '' || /^\s/.test(bootLines[end]))) end++;
  const original = start < 0 ? undefined : bootLines.slice(start, end).join('\n').trim();
  const copied = /^const ENGINE_REFUSAL_OF = String\.raw`([^`]*)`;$/m.exec(readText(path.join(__dirname, 'check-coffee-syntax.js')));
  const copy = copied ? copied[1].trim() : undefined;
  const firstDifference = () => {
    const a = copy.split('\n'), b = original.split('\n');
    const i = a.findIndex((l, n) => l !== b[n]);
    const at = i < 0 ? a.length : i;
    return `line ${at + 1}: the copy has ${JSON.stringify(a[at])}, the boot file ${JSON.stringify(b[at])}`;
  };
  t.check(original !== undefined && copy !== undefined && copy === original,
    "the gate's copy of compileFGCode's engineRefusalOf (ENGINE_REFUSAL_OF) is the boot file's, line for line",
    original === undefined ? `no \`engineRefusalOf =\` line in ${path.relative(path.dirname(SRC), BOOT_FILE)}`
      : copy === undefined ? 'no `const ENGINE_REFUSAL_OF = String.raw`…`;` in check-coffee-syntax.js' : firstDifference());
}

const lines = (...l) => [...l, ''].join('\n');
// a DrawingTool whose class side holds `stockRecipes`, each tool key a record of member name -> its '''-string's lines
const drawingTool = (records) => lines('class DrawingTool extends DrawingToolBase', '', '  @stockRecipes:',
  ...Object.entries(records).flatMap(([key, members]) => [`    ${key}:`,
    ...Object.entries(members).flatMap(([member, text]) => [`      ${member}: '''`, ...text.map((l) => '        ' + l), "        '''"])]));
const DRAWING_TOOL = 'authoring/DrawingTool.coffee';
const STOCK_FAIL = 'FAIL src\\/authoring\\/DrawingTool\\.coffee  DrawingTool\\.stockRecipes';
proveGate({
  name: 'check-coffee-syntax',
  cases: t,
  gate: path.join(__dirname, 'check-coffee-syntax.js'),
  from: base,
  testsRepo: true,
  pass: new RegExp('^syntax check: \\d+ files \\(\\d+ classes, \\d+ skipped\\) — 0 error\\(s\\); [1-9]\\d* class-member fragments checked'
    + ' against the provided helpers \\[.*\\] — 0 losing a helper; [1-9]\\d* stock recipe members compiled as a tool compiles a member'
    + ' \\(DrawingTool\\.stockRecipes\\) — 0 not compiling$', 'm'),
  control: {
    plants: {
      'BiteProofSyntaxExemptWdgt.coffee': lines('class BiteProofSyntaxExemptWdgt extends Widget', '',
        '  constructor: ->', '    @biteProofField = 1', '    super', '',
        '  biteProofIndexOf: (a) ->', '    1 in a', '', '  biteProofSlice: (a) ->', '    a[1..]', '',
        '  biteProofHasProp: (o) ->', '    (k for own k of o)'),
      // a first member opening with its comment line, and a value written as code
      [DRAWING_TOOL]: drawingTool({ pencil: {
        strokeBegan: ['# verbs: dot, ink', '(pos) -> @dot pos, @ink(), 1'],
        sizes: ['[2, 6, 14]'],
      } }),
    },
  },
  runs: [{
    label: 'a member that does not parse, two members losing a helper',
    plants: {
      'BiteProofParseErrorWdgt.coffee': lines('class BiteProofParseErrorWdgt extends Widget', '',
        '  biteProofOk: ->', '    1', '', '  biteProofBroken: ->', '    if (', '    2'),
      'BiteProofHelperLossWdgt.coffee': lines('class BiteProofHelperLossWdgt extends Widget', '',
        '  biteProofModulo: (a, b) ->', '    a %% b', '', '  biteProofTemp: (c = @color ? @fallback()) ->', '    c'),
    },
    expect: {
      PARSE_ERROR: /^FAIL src\/BiteProofParseErrorWdgt\.coffee \(8:\d+\)$/m,
      LOST_HELPER: /^FAIL src\/BiteProofHelperLossWdgt\.coffee  BiteProofHelperLossWdgt\.biteProofModulo: its compiled form declares `modulo`/m,
    },
    lines: [/^FAIL src\/BiteProofHelperLossWdgt\.coffee  BiteProofHelperLossWdgt\.biteProofTemp: its compiled form declares `ref`/m],
    // the two rules share one row, printed once
    advised: ['PARSE_ERROR', 'LOST_HELPER'],
  }, {
    label: 'a harness file: a member that does not parse',
    plants: { 'harness/BiteProofHarnessParseError.coffee': lines('class BiteProofHarnessParseError', '',
      '  biteProofBroken: ->', '    if (', '    2') },
    expect: { PARSE_ERROR: /^FAIL \.\.\/Fizzygum-tests\/Automator-and-test-harness-src\/BiteProofHarnessParseError\.coffee \(5:\d+\)$/m },
    // with no DrawingTool among the files checked, the stock recipe check checks nothing and says so
    lines: [/; 0 stock recipe members compiled as a tool compiles a member \(DrawingTool\.stockRecipes\) — no DrawingTool among the files checked$/m],
    advised: ['PARSE_ERROR'],
  }, {
    label: 'stock recipe members a tool cannot make: the compiler\'s, the product\'s and the engine\'s refusals',
    plants: { [DRAWING_TOOL]: drawingTool({
      pencil: {
        strokeBegan: ['# verbs: dot, ink', '(pos) -> @dot pos, @ink(), 1'],
        strokeMoved: ['(pos) -> @previewDot pos, 1 1'],
        hovered: ['(pos) -> @previewDot pos, 1', '@previewDot pos, 2'],
      },
      brush: { sizes: ['`return 1`'] },
    }) },
    expect: {
      STOCK_RECIPE_UNCOMPILABLE: new RegExp(`^${STOCK_FAIL}\\.pencil\\.strokeMoved: does not compile as a tool compiles a member — unexpected number at 1:\\d+ of its text`, 'm'),
    },
    lines: [
      new RegExp(`^${STOCK_FAIL}\\.pencil\\.hovered: does not compile as a tool compiles a member — line 2 of the code follows the method's function`, 'm'),
      new RegExp(`^${STOCK_FAIL}\\.brush\\.sizes: does not compile as a tool compiles a member — the engine refuses what it compiles to: SyntaxError`, 'm'),
      /; 4 stock recipe members compiled as a tool compiles a member \(DrawingTool\.stockRecipes\) — 3 not compiling$/m,
    ],
    absent: [/stockRecipes\.pencil\.strokeBegan/],
    advised: ['STOCK_RECIPE_UNCOMPILABLE'],
  }, {
    label: 'a stock recipe table that does not evaluate on its own',
    plants: { [DRAWING_TOOL]: lines('class DrawingTool extends DrawingToolBase', '', '  @stockRecipes:', '    pencil:',
      '      strokeBegan: """', '        (pos) -> @dot pos, #{inkColour}, 1', '        """') },
    expect: {
      STOCK_RECIPE_UNCOMPILABLE: new RegExp(`^${STOCK_FAIL}: not a literal of string records — it does not evaluate on its own: ReferenceError`, 'm'),
    },
    advised: ['STOCK_RECIPE_UNCOMPILABLE'],
  }, {
    label: 'a DrawingTool with no stock recipe table: a check that saw nothing',
    plants: { [DRAWING_TOOL]: lines('class DrawingTool extends DrawingToolBase', '', '  @of: (toolKey) ->', '    toolKey') },
    exit: 2,
    lines: [/^check-coffee-syntax: src\/authoring\/DrawingTool\.coffee defines no class-side stockRecipes, so no stock recipe was compiled/m],
  }, {
    label: 'a stock recipe table of no member: a check that saw nothing',
    plants: { [DRAWING_TOOL]: lines('class DrawingTool extends DrawingToolBase', '', '  @stockRecipes:', '    pencil: {}') },
    exit: 2,
    lines: [/^check-coffee-syntax: DrawingTool\.stockRecipes \(src\/authoring\/DrawingTool\.coffee\) holds no member, so no stock recipe was compiled/m],
  }],
});
t.done();

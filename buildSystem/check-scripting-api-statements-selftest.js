'use strict';
// check-scripting-api-statements-selftest.js — check-scripting-api-statements.js proved able to BITE, by running the
// REAL gate on a planted copy of src/ (lib/planted-src.js). The control carries both statements the gate passes: a class
// with a click of its own naming the marked call that does it, and a class with a press of its own saying why it has
// none; it passes at its budget (the two counted as stated, not as unstated). Then every statement rule, each in a file
// of its own: a statement naming a member that carries no marker, a class no file declares, a static its class lacks; a
// statement naming no call, a reason left empty, two statements in one class, a name that is no <Class>.<member>; a
// statement in a class owning no gesture hook. The budget, with as many unstated classes as take it one over. And a run
// reads INVALID (exit 2): the one call of a hook taken out of the copy (CaretWdgt's escalated reactToKeystroke), so the
// table names a gesture the product no longer dispatches. Run by buildSystem/run-selftests.js on every build.

const path = require('path');
const { proveGate } = require('./lib/planted-src');

const GATE = path.join(__dirname, 'check-scripting-api-statements.js');
const PASSING_SUMMARY = /^\[scripting-api-statements\] \d+ classes own a gesture hook: \d+ state their calls, \d+ say why they have none, \d+ state neither \(budget \d+\) -- OK$/m;

const text = (lines) => lines.join('\n') + '\n';

const STATED = text([
  '# BiteProofStated: a click of its own, the call that does it stated',
  '# scripting API calls: BiteProofStated.doIt',
  'class BiteProofStated extends Widget',
  '',
  '  # DO IT, as my click does',
  '  # scripting API',
  '  doIt: -> 1',
  '',
  '  activated: -> @doIt()',
]);
const REASONED = text([
  '# BiteProofReasoned: a press of its own, and why it owes no call',
  "# no-scripting-api: the bite-proof's press keeps its own state only",
  'class BiteProofReasoned extends Widget',
  '',
  '  pressBegan: -> false',
]);
const UNMARKED_CALL = text([
  '# scripting API calls: BiteProofUnmarkedCall.plain, NoSuchClassAnywhere.thing, BiteProofUnmarkedCall.@nothing',
  'class BiteProofUnmarkedCall extends Widget',
  '',
  '  plain: -> 1',
  '',
  '  activated: -> @plain()',
]);
const NO_CALL = text(['# scripting API calls:', 'class BiteProofNoCall extends Widget', '', '  activated: -> 1']);
const NO_REASON = text(['# no-scripting-api:', 'class BiteProofNoReason extends Widget', '', '  pressBegan: -> false']);
const TWO = text(['# scripting API calls: BiteProofStated.doIt', '# no-scripting-api: and a reason too',
  'class BiteProofTwoStatements extends Widget', '', '  activated: -> 1']);
const BAD_NAME = text(['# scripting API calls: just a phrase', 'class BiteProofBadName extends Widget', '', '  activated: -> 1']);
const NO_GESTURE = text(['# no-scripting-api: it has no gesture at all', 'class BiteProofNoGesture extends Widget', '', '  plain: -> 1']);

// a line of any rule but `rule` naming the planted file `file`
const otherRuleOn = (rule, file) => new RegExp(`^  (?!${rule}  )[A-Z_]+  ${file}\\.coffee:`, 'm');

proveGate({
  name: 'check-scripting-api-statements',
  gate: GATE,
  pass: /^\[scripting-api-statements\] OK/m,
  control: {
    plants: { 'BiteProofStated.coffee': STATED, 'BiteProofReasoned.coffee': REASONED },
    absent: [/BiteProof/],
    lines: [PASSING_SUMMARY],
  },
  runs: (control) => {
    const m = /(\d+) state neither \(budget (\d+)\)/.exec(control.out);
    const over = m ? Number(m[2]) - Number(m[1]) + 1 : 1;
    const unstated = {};
    for (let k = 0; k < over; k++) unstated[`BiteProofUnstated${k}.coffee`] = text([`class BiteProofUnstated${k} extends Widget`, '', `  activated: -> ${k}`]);
    return [{
      label: 'every statement rule, each file planting one',
      plants: { 'BiteProofStated.coffee': STATED, 'BiteProofUnmarkedCall.coffee': UNMARKED_CALL, 'BiteProofNoCall.coffee': NO_CALL,
        'BiteProofNoReason.coffee': NO_REASON, 'BiteProofTwoStatements.coffee': TWO, 'BiteProofBadName.coffee': BAD_NAME,
        'BiteProofNoGesture.coffee': NO_GESTURE },
      expect: {
        STATEMENT_NAMES_AN_UNMARKED_CALL: /^ {2}STATEMENT_NAMES_AN_UNMARKED_CALL {2}BiteProofUnmarkedCall\.coffee:1 {2}BiteProofUnmarkedCall names BiteProofUnmarkedCall\.plain: its own comment does not end in the `# scripting API` line$/m,
        STATEMENT_MALFORMED: /^ {2}STATEMENT_MALFORMED {2}BiteProofNoCall\.coffee:1 {2}BiteProofNoCall's `# scripting API calls:` names no call$/m,
        STATEMENT_WITHOUT_A_GESTURE: /^ {2}STATEMENT_WITHOUT_A_GESTURE {2}BiteProofNoGesture\.coffee:1 {2}BiteProofNoGesture owns none of the gesture hooks \(.*\): its statement states nothing$/m,
      },
      lines: [
        /^ {2}STATEMENT_NAMES_AN_UNMARKED_CALL {2}BiteProofUnmarkedCall\.coffee:1 {2}BiteProofUnmarkedCall names NoSuchClassAnywhere\.thing: no class NoSuchClassAnywhere$/m,
        /^ {2}STATEMENT_NAMES_AN_UNMARKED_CALL {2}BiteProofUnmarkedCall\.coffee:1 {2}BiteProofUnmarkedCall names BiteProofUnmarkedCall\.@nothing: BiteProofUnmarkedCall declares no method @nothing$/m,
        /^ {2}STATEMENT_MALFORMED {2}BiteProofNoReason\.coffee:1 {2}BiteProofNoReason's `# no-scripting-api:` gives no reason$/m,
        /^ {2}STATEMENT_MALFORMED {2}BiteProofTwoStatements\.coffee:2 {2}BiteProofTwoStatements's comment holds 2 statements: one says it$/m,
        /^ {2}STATEMENT_MALFORMED {2}BiteProofBadName\.coffee:1 {2}"just a phrase" is no <Class>\.<member> or <Class>\.@<member>$/m,
        // every line above, and no other: 3 unmarked calls, 4 malformed, 1 without a gesture
        /^\[scripting-api-statements\] FAIL — 8 problem\(s\):$/m,
      ],
      absent: [otherRuleOn('STATEMENT_NAMES_AN_UNMARKED_CALL', 'BiteProofUnmarkedCall'), otherRuleOn('STATEMENT_MALFORMED', 'BiteProofNoCall'),
        otherRuleOn('STATEMENT_MALFORMED', 'BiteProofNoReason'), otherRuleOn('STATEMENT_MALFORMED', 'BiteProofTwoStatements'),
        otherRuleOn('STATEMENT_MALFORMED', 'BiteProofBadName'), otherRuleOn('STATEMENT_WITHOUT_A_GESTURE', 'BiteProofNoGesture'),
        /BiteProofStated/, /^ {2}UNSTATED_CLASSES_ABOVE_BUDGET/m],
    }, {
      label: 'the unstated classes over the budget',
      plants: unstated,
      expect: { UNSTATED_CLASSES_ABOVE_BUDGET: /^ {2}UNSTATED_CLASSES_ABOVE_BUDGET {2}\d+ classes own a gesture hook and state neither their calls nor why they have none \(budget \d+\)$/m },
    }, {
      // measured FIRST: a hook nothing calls makes the run INVALID before any rule is judged, a malformed statement beside it
      label: "a gesture hook the product no longer dispatches, beside a malformed statement",
      plants: { 'BiteProofNoCall.coffee': NO_CALL },
      edits: [['basic-widgets/CaretWdgt.coffee', /"reactToKeystroke"/, '"biteProofKeystroke"']],
      exit: 2,
      lines: [/^\[scripting-api-statements\] ERROR — GESTURE_HOOKS names reactToKeystroke, which no src code calls any more/m],
      absent: [/STATEMENT_MALFORMED/],
    }];
  },
});

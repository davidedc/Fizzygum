#!/usr/bin/env node
'use strict';
// check-scripting-api-statements.js — a class with gestures of its own STATES its scripting-API calls, or says why it
// has none; the classes doing neither held to a BUDGET that only falls (docs/architecture/lint-and-static-checks.md §3b;
// the words: docs/architecture/words.md, "scripting API"; the API: src/macros/CLAUDE.md, "Drive mode").
//   A widget a person drives by gestures of its own — a press it handles, a click, a double click, a key, a drop — owes
// a program the same acts by a call: a call marked `# scripting API` in its own comment. Its CLASS COMMENT (the lines
// above its `class` line, which src/meta/Class.coffee keeps as the class's classComment) says which, in one line:
//     # scripting API calls: <Class>.<member>, <Class>.@<static>, …   the marked calls that do what my gestures do
//     # no-scripting-api: <why>                                     why my gestures owe a program no call
// A hook that keeps only the gesture's own state (where a press began, a look while it is held, a raise) is no act a
// program asks for: the statement names the calls for the acts. A class OWNS a gesture when it declares one of
// GESTURE_HOOKS as an instance method of its own (a method by the product's own reading, Widget.functionLiteralReading,
// as check-method-categories.js reads it); what it inherits is stated where it is declared. A right click is not among
// them: it opens a menu, whose rows have one generic call (a row by its label) and a sweep (menusweep), as a pin has
// (`wirePinTo`, pinsweep).
//   A tool whose act is DATA -- a `verb:` its own class declares, a method's name as a string
// (EditorContentPropertyChangerButtonWdgt's family: the press calls it on the subject the tool acts on) -- owns that
// act as a class owning a hook owns its gesture, wherever the press itself is handled: it states, in the same one line,
// the marked calls a program makes for the act, or why it has none.
//
// THE PRODUCT'S OWN READING: the tree's Class.coffee, loaded by lib/meta-compiler.js, parses every class file
// (`_parsedSource`), so a member, its comment and the class's comment are what the page reads. Only src/ is judged: a
// harness class is test machinery and owns no widget of the product's.
//
// RULES:
//   STATEMENT_NAMES_AN_UNMARKED_CALL (B, zero)  a `# scripting API calls:` naming a member no class declares, or one
//                                               whose own comment does not end in the `# scripting API` line (the
//                                               page's one reader of it, Class.marksAScriptingApiCall)
//   STATEMENT_MALFORMED (B, zero)               a statement naming no call or giving no reason, a name that is not
//                                               `<Class>.<member>` or `<Class>.@<member>`, or two statements in one class
//   STATEMENT_WITHOUT_A_GESTURE (B, zero)       a statement in a class that owns no gesture hook and declares no verb: there
//                                               is nothing to state
//   VERB_UNSTATED (B, zero)                     a class declaring a `verb:` of its own that states neither the calls a
//                                               program makes for its act nor why it has none
//   UNSTATED_CLASSES_ABOVE_BUDGET (C)           the classes owning a gesture hook and stating neither are more than
//                                               UNSTATED_CLASSES_BUDGET
//
// BLIND: whether the calls a statement names do what the gestures do, and whether a reason is a good one (a review
// question: docs/architecture/widget-authoring-guidelines.md's checklist); a gesture handled under a name not in
// GESTURE_HOOKS (a wheel, which is its scroller's public scrolledBy, and a hover, which is no act); a behaviour a class
// gets from a hook it inherits and changes through another method the hook calls.
//
// Exit 0 clean, 1 a rule fired, 2 nothing could be measured — the meta-compiler does not load or cannot parse a class, a
// reading this gate asks of it is gone, or a hook of GESTURE_HOOKS that no src code calls any more (the table names a
// gesture the product no longer dispatches, so the classes owning it are judged for nothing). That every rule bites is
// proven on every build by check-scripting-api-statements-selftest.js.
//
// Run from Fizzygum/ (the build's gate table does): node ./buildSystem/check-scripting-api-statements.js [--src=DIR]
// [--tests-repo=DIR] [--list] — the rails read another src tree or tests repo (a copy carrying a plant); --list names the
// unstated classes.

const fs = require('fs');
const { rejectUnknownArgs, rejectPositionalArgs } = require('./lib/cli-args');
const { compiledFiles, sourceRoots, sourceName, SOURCE_RAILS } = require('./lib/source-files');
const { loadMetaCompiler } = require('./lib/meta-compiler');
const { coffeeMask } = require('./lib/coffee-mask');
const { IS_CLASS } = require('./build');
const rules = require('./lib/gate-rules').forGate(__filename);

const TAG = '[scripting-api-statements]';
const ARGV = process.argv.slice(2);
rejectUnknownArgs(ARGV, [...SOURCE_RAILS, '--list'], 'check-scripting-api-statements');
rejectPositionalArgs(ARGV, 'scripting-api-statements', 'a src tree is named with --src=DIR');
const ROOTS = sourceRoots(ARGV, 'scripting-api-statements');

// the hooks a person's gesture reaches a widget by: the pointer's press audience (ActivePointerWdgt: a press begun,
// moved, ended, cancelled), a click's and a double click's handlers (the names the release dispatches), the key route's
// two (WorldWdgt's focus receivers' processKeyDown; CaretWdgt's escalated reactToKeystroke), a drop's three (whether a
// holder takes it, what the holder does, what the dropped widget does)
// hand-list-sanctioned: check-scripting-api-statements.js stops, exit 2, on a hook here that no src code calls any more
const GESTURE_HOOKS = ['pressBegan', 'pressMoved', 'pressEnded', 'pressCancelled', 'activated', 'doubleActivated',
  'processKeyDown', 'reactToKeystroke', 'wantsDropOfChild', '_reactToChildDropped', '_reactToBeingDropped'];

// the classes owning a gesture hook and stating neither — recorded 2026-12-12, the day this gate first read the tree:
// 50 own one, and 7 were stated with it (Widget, PanelWdgt, VerticalStackPanelWdgt, CellWdgt and CanvasGlassTopWdgt their
// calls; WorldWdgt and MenuItemWdgt why none); lowered whenever fewer remain, and raised only in the change that needs
// it, its dated reason beside the number. Lowered 43 -> 42 on 2026-12-12 (the words-and-api follow-up's Q9c): the tool
// family's base, EditorContentPropertyChangerButtonWdgt, says why its press owes none -- each tool states its verb's.
// Lowered 42 -> 41 on 2026-12-20 (the marks-as-widgets plan's P5): a drawing, StretchableCanvasWdgt, states its calls
// (a stroke on it, strokeThrough; a drop on it, Widget.embed), the stroke's call the drawing's own.
const UNSTATED_CLASSES_BUDGET = 41;

const MARK = '# scripting API';
const CALLS = /^#\s*scripting API calls:(.*)$/;
const NONE = /^#\s*no-scripting-api:(.*)$/;
const NAME = /^([A-Za-z_$][\w$]*)\.(@?)([A-Za-z_$][\w$]*)$/;

const stop = (lines) => {
  for (const l of [].concat(lines)) console.error(`${TAG} ERROR — ${l}`);
  process.exit(2);
};

// ---- measure everything first: a run that cannot measure fires no rule
let CoffeeScript, Class;
try {
  ({ CoffeeScript, Class } = loadMetaCompiler({ srcDir: ROOTS.src, compileFGCode: () => '(function() {});' }));
} catch (e) {
  stop(e.message);
}
const proto = Class.prototype;
if (typeof proto._parsedSource !== 'function') stop('Class.prototype._parsedSource is gone: re-read src/meta/Class.coffee');
const parse = (text) => proto._parsedSource.call(Object.create(proto), text);
// the ONE reader of the marker, the page's own (Class.marksAScriptingApiCall): asked here of a kept comment, as the code
// browser's "scripting API" row and the scripting-API gate's prelude ask it, never a copy of its reading
if (typeof Class.marksAScriptingApiCall !== 'function') stop('Class.marksAScriptingApiCall is gone: re-read src/meta/Class.coffee');
const marksACall = (comment) => Class.marksAScriptingApiCall(comment) === true;

const problems = [];
const files = [];
const byClass = new Map();
let widgetRecord;
for (const p of compiledFiles(ROOTS)) {
  const text = fs.readFileSync(p, 'utf8');
  const name = sourceName(p, ROOTS);
  const f = { name, harness: name.startsWith('harness/'), lines: text.split('\n') };
  try { f.mask = coffeeMask(text, name); } catch (e) { problems.push(e.message); continue; }
  files.push(f);
  if (!IS_CLASS.test(text)) continue;
  try { f.rec = parse(text); } catch (e) { problems.push(`the meta-compiler cannot parse ${name}: ${e.message}`); continue; }
  // hand-list-sanctioned: check-scripting-api-statements.js stops, exit 2, on a parse that keeps any of these no more
  for (const store of ['nonStaticPropertiesSources', 'staticPropertiesSources', 'nonStaticPropertiesComments', 'staticPropertiesComments']) {
    if (!f.rec[store] || typeof f.rec[store] !== 'object') stop(`the meta-compiler's parse of ${name} keeps no ${store}: src/meta/Class.coffee no longer reads what this gate asks of it`);
  }
  if (typeof f.rec.classComment !== 'string') stop(`the meta-compiler's parse of ${name} keeps no classComment`);
  byClass.set(f.rec.name, f);
  if (f.rec.name === 'Widget') widgetRecord = f.rec;
}
if (problems.length) stop(problems);
const readingSource = widgetRecord && widgetRecord.staticPropertiesSources.functionLiteralReading;
if (typeof readingSource !== 'string') stop("Widget records no class-side functionLiteralReading: the product's reading of which members are methods moved");
let isAFunction;
try {
  isAFunction = new Function('CoffeeScript', CoffeeScript.compile('reading = ' + readingSource, { bare: true }) + '\nreturn reading;')(CoffeeScript);
} catch (e) { stop(`Widget.functionLiteralReading does not compile here: ${e.message}`); }
const isMethodOf = (rec, member, isStatic) => {
  const source = rec[isStatic ? 'staticPropertiesSources' : 'nonStaticPropertiesSources'][member];
  return typeof source === 'string' && isAFunction(source) !== undefined;
};
// the verb a class declares of its own -- `verb: "setBold"`, a method's name as a string -- or undefined
const VERB = /^\s*(["'])([A-Za-z_$][\w$]*)\1\s*$/;
const ownVerbOf = (rec) => {
  const source = rec.nonStaticPropertiesSources.verb;
  const m = typeof source === 'string' ? VERB.exec(source) : null;
  return m ? m[2] : undefined;
};

// every hook still dispatched: some src code names it, as a member called (`.hook`) or a name handed on (`"hook"`),
// other than its own definitions
const DEFINITION = (hook) => new RegExp(`^ {2}${hook.replace(/\$/g, '\\$')}:`);
const uncalled = GESTURE_HOOKS.filter((hook) => {
  const named = new RegExp(`(?:\\.|["'])${hook.replace(/\$/g, '\\$')}(?![\\w$])`);
  return !files.some((f) => !f.harness && f.mask.some((r, i) => !DEFINITION(hook).test(f.lines[i]) && named.test(r.code)));
});
if (uncalled.length) {
  stop(uncalled.map((h) => `GESTURE_HOOKS names ${h}, which no src code calls any more: the table names a gesture the product no longer dispatches — re-read ActivePointerWdgt / WorldWdgt and correct the table`));
}

// ---- judge
const failures = [];
let owning = 0, verbs = 0, stating = 0, reasoned = 0, unstated = 0;
const unstatedNames = [];
for (const f of files) {
  if (f.harness || !f.rec) continue;
  const rec = f.rec;
  const hooks = GESTURE_HOOKS.filter((h) => isMethodOf(rec, h, false));
  const classLine = f.lines.findIndex((l) => new RegExp(`^class ${rec.name.replace(/\$/g, '\\$')}\\b`).test(l));
  const lineOf = (text) => {
    const i = f.lines.findIndex((l, k) => (classLine < 0 || k < classLine) && l.trim() === text);
    return `${f.name}:${i + 1}`;
  };
  const statements = rec.classComment.split('\n').map((l) => l.trim()).filter((l) => CALLS.test(l) || NONE.test(l));
  const verb = ownVerbOf(rec);
  if (hooks.length) owning++;
  if (verb) verbs++;
  if (statements.length > 1) {
    failures.push(rules.fired('STATEMENT_MALFORMED', `  STATEMENT_MALFORMED  ${lineOf(statements[1])}  ${rec.name}'s comment holds ${statements.length} statements: one says it`));
    continue;
  }
  if (!statements.length) {
    if (verb) {
      const at = f.lines.findIndex((l) => /^ {2}verb:/.test(l));
      failures.push(rules.fired('VERB_UNSTATED', `  VERB_UNSTATED  ${f.name}:${at + 1}  ${rec.name} declares the verb "${verb}", the act its press performs, and states neither the calls a program makes for it nor why it has none`));
    } else if (hooks.length) { unstated++; unstatedNames.push(rec.name); }
    continue;
  }
  const s = statements[0];
  if (!hooks.length && !verb) {
    failures.push(rules.fired('STATEMENT_WITHOUT_A_GESTURE', `  STATEMENT_WITHOUT_A_GESTURE  ${lineOf(s)}  ${rec.name} owns none of the gesture hooks (${GESTURE_HOOKS.join(', ')}) and declares no verb: its statement states nothing`));
    continue;
  }
  const none = NONE.exec(s);
  if (none) {
    if (!none[1].trim()) failures.push(rules.fired('STATEMENT_MALFORMED', `  STATEMENT_MALFORMED  ${lineOf(s)}  ${rec.name}'s \`# no-scripting-api:\` gives no reason`));
    else reasoned++;
    continue;
  }
  const names = CALLS.exec(s)[1].split(',').map((n) => n.trim()).filter(Boolean);
  if (!names.length) {
    failures.push(rules.fired('STATEMENT_MALFORMED', `  STATEMENT_MALFORMED  ${lineOf(s)}  ${rec.name}'s \`# scripting API calls:\` names no call`));
    continue;
  }
  let sound = true;
  for (const n of names) {
    const m = NAME.exec(n);
    if (!m) {
      sound = false;
      failures.push(rules.fired('STATEMENT_MALFORMED', `  STATEMENT_MALFORMED  ${lineOf(s)}  "${n}" is no <Class>.<member> or <Class>.@<member>`));
      continue;
    }
    const [, cls, at, member] = m, isStatic = at === '@';
    const owner = byClass.get(cls);
    const comment = owner && owner.rec[isStatic ? 'staticPropertiesComments' : 'nonStaticPropertiesComments'][member];
    const why = !owner ? `no class ${cls}`
      : !isMethodOf(owner.rec, member, isStatic) && !(isStatic && typeof owner.rec.staticPropertiesSources[member] === 'string') ? `${cls} declares no method ${at}${member}`
      : !marksACall(comment) ? `its own comment does not end in the \`${MARK}\` line`
      : undefined;
    if (why) {
      sound = false;
      failures.push(rules.fired('STATEMENT_NAMES_AN_UNMARKED_CALL', `  STATEMENT_NAMES_AN_UNMARKED_CALL  ${lineOf(s)}  ${rec.name} names ${n}: ${why}`));
    }
  }
  if (sound) stating++;
}

// ---- the budget
const notes = [];
if (unstated > UNSTATED_CLASSES_BUDGET) {
  failures.push(rules.fired('UNSTATED_CLASSES_ABOVE_BUDGET', `  UNSTATED_CLASSES_ABOVE_BUDGET  ${unstated} classes own a gesture hook and state neither their calls nor why they have none (budget ${UNSTATED_CLASSES_BUDGET})`));
} else if (unstated < UNSTATED_CLASSES_BUDGET) {
  notes.push(`  NOTE ${unstated} classes own a gesture hook and state nothing: lower UNSTATED_CLASSES_BUDGET to ${unstated} here, to lock the gain in`);
}

console.log(`${TAG} ${owning} classes own a gesture hook and ${verbs} declare a verb: ${stating} state their calls, ${reasoned} say why they have none, ` +
  `${unstated} state neither (budget ${UNSTATED_CLASSES_BUDGET}) -- ${notes.length ? 'UNDER' : 'OK'}`);
for (const n of notes) console.log(n);
if (ARGV.includes('--list')) for (const n of unstatedNames.sort()) console.log(`  unstated: ${n}`);
if (failures.length) {
  console.error(`\n${TAG} FAIL — ${failures.length} problem(s):`);
  for (const l of failures) console.error(l);
  process.exit(1);
}
console.log(`${TAG} OK -- every statement names marked calls or a reason, in a class with a gesture or a verb of its own; every verb stated; the unstated classes at or under their budget.`);
process.exit(0);

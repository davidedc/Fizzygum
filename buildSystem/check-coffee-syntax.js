#!/usr/bin/env node
'use strict';
/*
 * check-coffee-syntax.js — build-time CoffeeScript syntax gate.
 *
 * WHY THIS EXISTS
 * Fizzygum ships its ~470 class sources as escaped TEXT and compiles them
 * in-browser at boot (see CLAUDE.md). The build only runs `coffee` over src/boot/*,
 * so a green build has NEVER checked the syntax of the class files — a typo
 * surfaces only when a human opens the build in a browser. This gate closes that gap.
 *
 * WHY IT DOES NOT JUST `CoffeeScript.compile(wholeFile)`
 * The browser NEVER compiles a whole class file. src/meta/Class.coffee splits each
 * class into fragments (constructor + every field) and compiles them SEPARATELY with
 * {bare:true}, AFTER rewriting every `super` form
 * (Fizzygum legally uses `@field=` before super() and bare `super`, both of which
 * vanilla CoffeeScript class syntax rejects). Compiling whole files therefore
 * false-fails on ~300 of ~500 files. DO NOT "simplify" this to a whole-file compile.
 *
 * HOW IT AVOIDS DUPLICATING THAT TRANSFORM
 * Instead of re-porting Class.coffee's fragmenting logic (which would drift), this
 * gate LOADS AND RUNS THE REAL src/meta/Class.coffee in Node and drives each source
 * through `new Class(src, true, false)` — i.e. generate-precompiled mode, which
 * compiles every fragment exactly as the browser will, but builds no objects (the
 * `eval` in Class's constructor is gated behind the 3rd "create" arg, which we pass
 * as false). Because the real meta-compiler runs, any future change to it is
 * tracked automatically.
 *
 * THE SHIM — the globals Class touches at construction time, and why a gap in it can never
 * silently MASK a real error — lives in lib/meta-compiler.js, shared with lib/call-sites.js and
 * compile-fragment.js. This gate hands it a compileFGCode that really compiles and remembers the
 * fragment a parse error came from (so the report can find the file line).
 *
 * THE SECOND CHECK: A CLASS MEMBER MUST NOT LOSE A NAME TO THE HELPER STRIP. The compiler
 * declares the helpers a construct needs in a `var` statement at the head of what it
 * compiles (`%%` wants `modulo`, a range assignment `a[i..j] = b` wants `splice`, …), and
 * Class._removeHelperFunctions cuts that whole head out of every member fragment, leaving
 * the body to reach its helpers as FREE identifiers. Boot provides exactly three of them
 * as globals (hasProp / indexOf / slice); any other name declared in that head is gone.
 * A helper the body CALLS is then a ReferenceError at runtime; a compiler temporary the
 * body ASSIGNS first (`ref`, which the compiler hoists to that head out of a parameter
 * default such as `(c = @color ? @fallback()) ->`) silently becomes a page-wide global in
 * the sloppy-mode eval. Both parse, so both would pass the syntax check above. So this gate
 * taps the real strip (it sees exactly the text the meta-system cuts) and FAILS a fragment
 * whose head declares a name outside the provided set, naming the class, the member and
 * the name(s). The compiler's output is
 * the authority on which helpers exist; the only list here is the PROVIDED one, read from
 * Class._memberNamesThatMustStayAnonymous (the meta-system's own statement of the helper
 * globals) and held against the `window.<name> = [].<m>` / `{}.<m>` assignments in
 * core's boot files (lib/boot-pieces.js) that actually provide them: if the two disagree, the gate stops.
 *
 * THE THIRD CHECK: A STOCK RECIPE MUST COMPILE AS A TOOL COMPILES A MEMBER. The stock paint tools are TEXT: a
 * class-side table of strings, DrawingTool.stockRecipes (tool key -> record of member name -> CoffeeScript source),
 * which no fragment compiles as code, so a recipe that does not compile passes both checks above and throws only when
 * a person takes the tool up. So this gate reads the table from the meta-system's own fragment of DrawingTool (the
 * parse's record of the class-side member, staticPropertiesSources), compiles it bare, as the meta-compiler compiles a
 * field (a literal holds no super to rewrite), and evaluates it in a context of its own (node:vm, never this gate's: a
 * table naming anything outside itself is no literal), then compiles EACH member exactly as a tool's injection does
 * (Widget.injectPropertyInto): the product's refusal of code after a function (Widget.refuseCodeAfterAFunction,
 * through the product's reading of a function literal, Widget.functionLiteralReading), the assignment the injection
 * compiles (`@[<name>] = <text>`, Widget.propertyAssignmentSource, through the name's code form, Utils.codeFormOf) —
 * each compiled from its class's record and run in a context of their own — CoffeeScript bare, and the engine's two
 * readings of what that compiles to (compileFGCode's engineRefusalOf: as a function body, and as eval code in a
 * function). engineRefusalOf lives in a boot file, which is no class record, so it is the one piece this check
 * COPIES (ENGINE_REFUSAL_OF, in the original's own CoffeeScript), and check-coffee-syntax-selftest.js holds the copy to
 * the boot file's text. It never runs a member: one that compiles and then throws as a tool makes it is met where the
 * tool is made, at run time. A member any of them refuses FAILS, the line naming the file, the tool key, the member
 * and the message (its place in the member's text, and the file line its text opens at); a table that is not a
 * literal of string records fails once. DrawingTool not among the files checked (a --files subset: the listing below
 * is every part's, whatever the profile) checks nothing and fails nothing; DrawingTool checked with no table, a table
 * of no member, or no Widget or no Utils among the files checked (with --files, name Widget.coffee and Utils.coffee
 * beside it), is a check that saw nothing.
 *
 * Exit codes: 0 = clean, 1 = syntax error(s), a member losing a helper, or a stock recipe that does not compile as a
 * tool compiles a member, 2 = operational (including: the PROVIDED set cannot be established, the tap on the
 * strip saw no fragment, or the stock recipes cannot be read where DrawingTool is checked — a check that sees nothing
 * must not pass).
 *
 * FILE SET: obtained from `buildSystem/build.js`'s `--list-shippable <args>` listing (required in-process) — the
 * single source of truth for what the build ships, so this gate can't drift from it.
 * All args we receive are forwarded so the set matches the build's flags.
 *
 * Run from the Fizzygum/ repo root (build_it_please.sh does this):
 *   node ./buildSystem/check-coffee-syntax.js [--src=DIR] [--tests-repo=DIR] [build flags...]
 * --src= checks another src tree (a copy carrying a plant): the meta-compiler, the boot helper globals and the
 * listing (build.js --list-shippable --src=DIR) all come from it; --tests-repo= another tests repo, whose harness the
 * listing names (lib/source-files.js sourceRoots). That every rule BITES, in src and in the harness, is proven on every
 * build by check-coffee-syntax-selftest.js.
 * TESTING HOOK — check given files instead of the shippable set (everything after the flag
 * is a path, relative to the repo root or absolute; build flags before it still reach build.js --list-boot, which reads
 * the boot files the helper globals come from, and which refuses a flag it does not know):
 *   node ./buildSystem/check-coffee-syntax.js --files <a.coffee> [<b.coffee> ...]
 */

const path = require('path');
const fs = require('fs');
const vm = require('vm');
const { listShippable, IS_CLASS } = require('./build');
const { sourceRoots, SOURCE_RAILS } = require('./lib/source-files');
const { bootPieces, onDiskIn } = require('./lib/boot-pieces');
const rules = require('./lib/gate-rules').forGate(__filename);
const { adviceLines, advisedAmong } = require('./lib/gate-advice');

const REPO = process.cwd(); // build_it_please.sh runs us from Fizzygum/
const FILES_FLAG = process.argv.indexOf('--files');
const OWN_ARGV = FILES_FLAG >= 0 ? process.argv.slice(2, FILES_FLAG) : process.argv.slice(2);
const ROOTS = sourceRoots(OWN_ARGV, 'check-coffee-syntax');
const SRC = ROOTS.src;
// a rail given goes to build.js's listing as the resolved tree; every other argument is a build flag
const given = (rail) => OWN_ARGV.some((a) => a.startsWith(rail));
const BUILD_ARGS = [...OWN_ARGV.filter((a) => !SOURCE_RAILS.some((r) => a.startsWith(r))),
  ...(given('--src=') ? ['--src=' + SRC] : []), ...(given('--tests-repo=') ? ['--tests-repo=' + ROOTS.testsRepo] : [])];
// a listed `src/…` path names a file of the src tree being checked, a `../Fizzygum-tests/…` one a file of the tests
// repo being checked (build.js spells both as parts.json does)
const TESTS_LISTED = '../Fizzygum-tests/';
const onDisk = (rel) => (rel.startsWith('src/') ? path.join(SRC, rel.slice(4))
  : rel.startsWith(TESTS_LISTED) ? path.join(ROOTS.testsRepo, rel.slice(TESTS_LISTED.length)) : path.resolve(REPO, rel));
const { bundledCoffeeScript, loadMetaCompiler } = require('./lib/meta-compiler');

function fail(msg) { console.error('check-coffee-syntax: ' + msg); process.exit(2); }

// ---- 1+2. the SAME compiler the browser uses (2.0.3, not the 2.7.0 CLI) and the REAL Class.coffee ----
let CoffeeScript, Class;
try {
  CoffeeScript = bundledCoffeeScript();
  // a member's parse error locates itself in its FRAGMENT: remember the fragment, so the report can find the file line
  const compileFGCode = (src, bare) => {
    try { return CoffeeScript.compile(src, { bare: bare }); } catch (e) { if (e && typeof e === 'object') e.fizzygumFragment = src; throw e; }
  };
  ({ Class } = loadMetaCompiler({ srcDir: SRC, compileFGCode }));
} catch (e) {
  fail(e.message);
}

// ---- 2b. the PROVIDED helper globals (header: THE SECOND CHECK) ----
//   Read from the meta-system's own declaration, and held against what boot actually assigns.
const declared = Class._memberNamesThatMustStayAnonymous;
if (!Array.isArray(declared) || !declared.length || !declared.every(n => typeof n === 'string')) {
  fail('Class._memberNamesThatMustStayAnonymous is not a non-empty list of names — the helper globals boot provides cannot be established');
}
const PROVIDED = new Set(declared);
{
  const BOOT_HELPER = /^\s*window\.([A-Za-z_$][\w$]*)\s*=\s*(?:\[\]|\{\})\.[A-Za-z_$][\w$]*\s*$/;
  const assigned = new Set();
  // CORE's boot files (lib/boot-pieces.js, parts.json's declaration): the compile scheduler, a core boot script that
  // every profile ships, assigns them before any class compiles, so they are there for every compiled member; a
  // helper only another part's boot piece assigned would be missing wherever that part is not
  let bootFiles;
  try { bootFiles = bootPieces(BUILD_ARGS).filter((piece) => piece.part === 'core').map((piece) => onDiskIn(SRC, piece)); }
  catch (e) { fail('could not list core\'s boot files (build.js --list-boot) to establish the helper globals: ' + e.message); }
  for (const p of bootFiles) for (const line of fs.readFileSync(p, 'utf8').split('\n')) { const m = line.match(BOOT_HELPER); if (m) assigned.add(m[1]); }
  const onlyDeclared = [...PROVIDED].filter(n => !assigned.has(n));
  const onlyAssigned = [...assigned].filter(n => !PROVIDED.has(n));
  if (onlyDeclared.length || onlyAssigned.length) {
    fail('the helper globals disagree — Class._memberNamesThatMustStayAnonymous says [' + [...PROVIDED].join(', ')
      + '], src/boot assigns window.<helper> for [' + [...assigned].join(', ') + ']'
      + (onlyDeclared.length ? '; declared but never provided: ' + onlyDeclared.join(', ') : '')
      + (onlyAssigned.length ? '; provided but not declared: ' + onlyAssigned.join(', ') : '')
      + ' — make the two say the same thing');
  }
}

// The names a compiled fragment's LEADING `var` statement declares — the head the strip cuts — or []
// when the fragment opens with anything else. A helper's initializer can hold `;` and `,` inside its
// own body (`modulo = function(a, b) { return …; }`), so declarators are split at depth 0 only.
function leadingVarNames(js) {
  if (!/^var\b/.test(js)) return [];
  const names = [];
  let depth = 0, quote = null, expectName = true;
  for (let i = 3; i < js.length; i++) {
    const c = js[i];
    if (quote) { if (c === '\\') i++; else if (c === quote) quote = null; continue; }
    if (expectName) {
      const m = /^\s*([A-Za-z_$][\w$]*)/.exec(js.slice(i));
      if (m) { names.push(m[1]); i += m[0].length - 1; expectName = false; continue; }
    }
    if (c === '"' || c === "'" || c === '`') quote = c;
    else if ('([{'.includes(c)) depth++;
    else if (')]}'.includes(c)) depth--;
    else if (depth === 0 && c === ',') expectName = true;
    else if (depth === 0 && c === ';') break;
  }
  return names;
}

// THE TAP: observe the real strip without changing it. `_rewriteSuperCalls` is the step every
// member's source passes through just before it is compiled and handed to the strip, so it says
// WHICH member the next stripped fragment belongs to (a class-side one is reported as `@name`).
const helperLosses = [];   // [{ rel, cls, member, names }]
let tapRel = null, tapMember = null, strippedFragments = 0;
// hand-list-sanctioned: check-coffee-syntax.js fails (exit 2, and build_it_please.sh aborts) on a name
// here Class.prototype no longer defines — the loop right below
for (const m of ['_rewriteSuperCalls', '_removeHelperFunctions']) {
  if (typeof Class.prototype[m] !== 'function') fail('Class.prototype.' + m + ' is gone — the helper check cannot tap the meta-system\'s strip; re-read THE SECOND CHECK against src/meta/Class.coffee');
}
const realRewriteSuperCalls = Class.prototype._rewriteSuperCalls;
Class.prototype._rewriteSuperCalls = function (fieldName, aString) {
  const isStatic = this.nonStaticPropertiesSources?.[fieldName] !== aString && this.staticPropertiesSources?.[fieldName] === aString;
  tapMember = (isStatic ? '@' : '') + fieldName;
  return realRewriteSuperCalls.apply(this, arguments);
};
const realRemoveHelperFunctions = Class.prototype._removeHelperFunctions;
Class.prototype._removeHelperFunctions = function (compiled) {
  strippedFragments++;
  const lost = leadingVarNames(compiled).filter(n => !PROVIDED.has(n));
  if (lost.length) helperLosses.push({ rel: tapRel, cls: this.name, member: tapMember, names: lost });
  return realRemoveHelperFunctions.apply(this, arguments);
};

// ---- 2c. THE STOCK RECIPES (header: THE THIRD CHECK) ----
// where they live, the class whose class side holds the product's reading of a member's code and the assignment an
// injection compiles, and the class whose class side writes a name's code form into that assignment
const STOCK_CLASS = 'DrawingTool';
const STOCK_TABLE = 'stockRecipes';
const READING_CLASS = 'Widget';
const CODE_FORM_CLASS = 'Utils';
// the name a class file defines, read by the meta-system's own class line, so a source whose compile fails is known too
const classLine = Class.prototype.classRegex;
if (!(classLine instanceof RegExp)) fail('Class.prototype.classRegex is gone — the stock recipe check cannot tell which file defines ' + STOCK_CLASS + '; re-read THE THIRD CHECK against src/meta/Class.coffee');
// the three classes that check reads, by name -> { rel, src, record } (record absent when the source failed to compile)
const readForStock = new Map();

// ---- 3. get the shipped-source file list (single source of truth = build.js) ----
//   …or, with the --files testing hook, exactly the files named after it.
let files;
const filesFlag = process.argv.indexOf('--files');
if (filesFlag >= 0) {
  files = process.argv.slice(filesFlag + 1);
  if (!files.length) fail('--files names no file');
} else {
  try {
    files = listShippable(BUILD_ARGS, { cwd: REPO }).map(s => s.trim()).filter(Boolean);
  } catch (e) {
    fail('could not get the shippable file list from build.js: ' + e.message);
  }
  if (!files.length) fail('build.js --list-shippable returned no files');
}

// ---- 4. drive each source through the real meta-compiler ----
// IS_CLASS: the one test of "is this source a class file", build.js's own (it wraps the class sources)

// Silence the meta-compiler's own console noise (debug logs + the pre-existing
// "code contains a helper var" warning from _removeHelperFunctions) while we drive
// it; real syntax errors THROW and are caught below, they are not logged.
const realLog = console.log, realInfo = console.info, realWarn = console.warn;
const failures = [];
let nClass = 0, nSkip = 0;

console.log = console.info = console.warn = function () {};
try {
  for (const rel of files) {
    let src;
    try {
      src = fs.readFileSync(filesFlag >= 0 ? path.resolve(REPO, rel) : onDisk(rel), 'utf8');
    } catch (e) {
      failures.push({ rel, message: 'could not read file: ' + e.message });
      continue;
    }
    tapRel = rel; tapMember = null;
    try {
      if (IS_CLASS.test(src)) {
        nClass++;
        const name = (classLine.exec(src) || [])[1];
        const kept = [STOCK_CLASS, READING_CLASS, CODE_FORM_CLASS].includes(name) ? { rel, src } : undefined;
        if (kept) readForStock.set(name, kept);
        const record = new Class(src, true, false);
        if (kept) kept.record = record;
      }
      else { nSkip++; }  // not a class file: the build wraps none of these as text
    } catch (e) {
      failures.push({ rel, message: (e && e.message) || String(e), location: e && e.location, fragment: e && e.fizzygumFragment, src });
    }
  }
} finally {
  console.log = realLog; console.info = realInfo; console.warn = realWarn;
}

// ---- 4b. the stock recipes, each member compiled as a tool compiles it (header: THE THIRD CHECK) ----
const firstLineOf = (thrown) => String(thrown && thrown.message !== undefined ? thrown.message : thrown).split('\n')[0];

// The table, evaluated from its source in a context of its own: { value: tool key -> record } when it is a literal of
// string records, else { notLiteral: why }.
function stockTable(source) {
  const context = vm.createContext(Object.create(null));
  let value;
  try {
    value = vm.runInContext(CoffeeScript.compile(source, { bare: true }), context, { timeout: 5000 });
  } catch (e) {
    return { notLiteral: `it does not evaluate on its own: ${e && e.name ? e.name + ': ' : ''}${firstLineOf(e)}` };
  }
  const objectPrototype = vm.runInContext('Object.prototype', context);
  const isRecord = (v) => v !== null && typeof v === 'object' && Object.getPrototypeOf(v) === objectPrototype;
  if (!isRecord(value)) return { notLiteral: `it evaluates to ${Array.isArray(value) ? 'an array' : typeof value}, not a record of tool keys` };
  for (const [key, record] of Object.entries(value)) {
    if (!isRecord(record)) return { notLiteral: `${key} is ${Array.isArray(record) ? 'an array' : typeof record}, not a record of member name -> source` };
    for (const [member, text] of Object.entries(record)) {
      if (typeof text !== 'string') return { notLiteral: `${key}.${member} is ${typeof text}, not source text` };
    }
  }
  return { value };
}

// THE ENGINE'S TWO READINGS, the one piece of a tool's compile this check COPIES: compileFGCode's engineRefusalOf
// lives in src/boot/loading-and-compiling-coffeescript-sources.coffee, and a boot file is no class record, so it cannot
// be loaded as the members below are. The copy is the original's own CoffeeScript, line for line (a String.raw, so the
// text here is the text there), compiled bare as they are; check-coffee-syntax-selftest.js reads both texts and fails
// on any difference.
const ENGINE_REFUSAL_OF = String.raw`
engineRefusalOf = (javaScript) ->
  try
    new Function javaScript
  catch thrown
    return thrown
  try
    eval "throw 'it parses';\n" + javaScript
  catch thrown
    return thrown unless thrown is "it parses"
  undefined
`;

// How a tool compiles one member of its record (Widget.injectPropertyInto, through DrawingToolBase._evaluateAgainstMe),
// run in a context of its own: the product's refusal, its reading and its assignment compiled from their classes'
// records (Widget's, and Utils' code form of a name, the one branch of it a name reaches), and the engine's two
// readings (the copy above: as a function body, which honours a 'use strict' the text opens with, and as eval code in
// a function, which refuses a top-level `return` — the first statement throwing, so nothing the text says runs).
// Answers (name, text) -> why the tool would refuse the member, or undefined when it compiles; throws when the
// product's reading cannot run here.
function toolCompilerOf(widgetRecord, codeFormRecord) {
  const context = vm.createContext(Object.create(null));
  context.CoffeeScript = CoffeeScript;
  vm.runInContext('var ' + READING_CLASS + ' = {}, ' + CODE_FORM_CLASS + ' = {};', context);
  const install = (className, record, member) => {
    const source = record.staticPropertiesSources[member];
    if (typeof source !== 'string') throw new Error(`${className} records no class-side ${member}`);
    vm.runInContext(CoffeeScript.compile(className + '.' + member + ' = ' + source, { bare: true }), context);
  };
  install(READING_CLASS, widgetRecord, 'functionLiteralReading');
  install(READING_CLASS, widgetRecord, 'refuseCodeAfterAFunction');
  install(READING_CLASS, widgetRecord, 'propertyAssignmentSource');
  install(CODE_FORM_CLASS, codeFormRecord, 'codeFormOf');
  install(CODE_FORM_CLASS, codeFormRecord, '_codeFormOf');
  vm.runInContext(CoffeeScript.compile(ENGINE_REFUSAL_OF, { bare: true }), context);
  const { refuseCodeAfterAFunction, propertyAssignmentSource } = context[READING_CLASS];
  return (name, text) => {
    try { refuseCodeAfterAFunction(text); } catch (e) {
      if (e && e.isCompileError === true) return `${firstLineOf(e)} (${READING_CLASS}.refuseCodeAfterAFunction)`;
      throw new Error(`${READING_CLASS}.refuseCodeAfterAFunction threw no refusal: ${firstLineOf(e)}`);
    }
    // the injection's assignment, as the product writes it (Widget.propertyAssignmentSource): the name's code form,
    // then the text a person reads, which begins at the assignment's length minus its own (compileFGCode's typedFrom)
    const assignment = propertyAssignmentSource(name, text);
    const typedFrom = assignment.length - text.length;
    let compiled;
    try { compiled = CoffeeScript.compile(assignment, { bare: true }); } catch (e) {
      // placed in the member's text as compileFGCode places it: line 0's column is past what precedes the text
      const at = e && e.location;
      const place = at ? ` at ${at.first_line + 1}:${(at.first_line === 0 ? at.first_column - typedFrom : at.first_column) + 1} of its text` : '';
      return `${firstLineOf(e)}${place}`;
    }
    const thrown = context.engineRefusalOf(compiled);
    if (thrown !== undefined) return `the engine refuses what it compiles to: ${thrown && thrown.name ? thrown.name + ': ' : ''}${firstLineOf(thrown)}`;
    return undefined;
  };
}

// -> { findings: [line], compiled: N, note } — `note` says why nothing was compiled — or { invalid: why }
function checkStockRecipes() {
  const stock = readForStock.get(STOCK_CLASS);
  if (!stock) return { findings: [], compiled: 0, note: `no ${STOCK_CLASS} among the files checked` };
  if (!stock.record) return { findings: [], compiled: 0, note: `${STOCK_CLASS} does not compile` };
  const where = `FAIL ${stock.rel}  ${STOCK_CLASS}.${STOCK_TABLE}`;
  const source = stock.record.staticPropertiesSources[STOCK_TABLE];
  if (typeof source !== 'string') {
    return { invalid: `${stock.rel} defines no class-side ${STOCK_TABLE}, so no stock recipe was compiled — the stock tools moved; re-read THE THIRD CHECK against ${STOCK_CLASS}` };
  }
  const table = stockTable(source);
  if (table.notLiteral) {
    return { findings: [rules.fired('STOCK_RECIPE_UNCOMPILABLE', `${where}: not a literal of string records — ${table.notLiteral}`)], compiled: 0, note: 'the table is no literal' };
  }
  const members = Object.entries(table.value).flatMap(([key, record]) => Object.entries(record).map(([member, text]) => ({ key, member, text })));
  if (!members.length) return { invalid: `${STOCK_CLASS}.${STOCK_TABLE} (${stock.rel}) holds no member, so no stock recipe was compiled` };
  const reader = readForStock.get(READING_CLASS);
  if (!reader) {
    return { invalid: `${READING_CLASS}, whose reading of a member's code a tool compiles through, is not among the files checked, so no stock recipe was compiled — with --files, name its file beside ${STOCK_CLASS}'s` };
  }
  if (!reader.record) return { findings: [], compiled: 0, note: `${READING_CLASS}, whose reading of a member's code a tool compiles through, does not compile` };
  const codeForm = readForStock.get(CODE_FORM_CLASS);
  if (!codeForm) {
    return { invalid: `${CODE_FORM_CLASS}, whose code form of a name a tool's assignment writes, is not among the files checked, so no stock recipe was compiled — with --files, name its file beside ${STOCK_CLASS}'s` };
  }
  if (!codeForm.record) return { findings: [], compiled: 0, note: `${CODE_FORM_CLASS}, whose code form of a name a tool's assignment writes, does not compile` };
  let refusalOf;
  try { refusalOf = toolCompilerOf(reader.record, codeForm.record); } catch (e) {
    return { invalid: `the product's reading of a member's code (${READING_CLASS}'s and ${CODE_FORM_CLASS}' records) cannot run here: ${firstLineOf(e)} — re-read THE THIRD CHECK against ${reader.rel} and ${codeForm.rel}` };
  }
  const srcLines = stock.src.split('\n');
  const findings = [];
  for (const { key, member, text } of members) {
    let why;
    try { why = refusalOf(member, text); } catch (e) {
      return { invalid: `the product's reading of a member's code cannot run here: ${firstLineOf(e)} — re-read THE THIRD CHECK against ${reader.rel} and ${codeForm.rel}` };
    }
    if (why === undefined) continue;
    // the file line holding the member's first line of text, when exactly one does
    const first = text.split('\n').find((l) => l.trim()) || '';
    const at = first.trim() ? srcLines.map((l, i) => (l.trim() === first.trim() ? i + 1 : 0)).filter(Boolean) : [];
    findings.push(rules.fired('STOCK_RECIPE_UNCOMPILABLE', `${where}.${key}.${member}: does not compile as a tool compiles a member — ${why}`
      + (at.length === 1 ? `; its text opens at line ${at[0]}` : '')));
  }
  return { findings, compiled: members.length };
}
const stockCheck = checkStockRecipes();

// ---- 5. report + exit ----
// A class member compiles as its own FRAGMENT, so its error's line is the fragment's: report the file line whose text
// is the fragment's failing line (when exactly one file line carries that text), else say whose line it is.
function fileLocation(f) {
  if (!f.location) return '';
  const col = f.location.first_column + 1;
  if (!f.fragment || !f.src) return ` (${f.location.first_line + 1}:${col})`;
  const text = (f.fragment.split('\n')[f.location.first_line] || '').trim();
  const at = text ? f.src.split('\n').map((l, i) => (l.trim() === text ? i + 1 : 0)).filter(Boolean) : [];
  return at.length === 1 ? ` (${at[0]}:${col})` : ` (member fragment line ${f.location.first_line + 1}:${col})`;
}
for (const f of failures) {
  console.error(rules.fired('PARSE_ERROR', 'FAIL ' + f.rel + fileLocation(f)));
  console.error('    ' + String(f.message).replace(/\n/g, '\n    '));
}
for (const h of helperLosses) {
  console.error(rules.fired('LOST_HELPER', `FAIL ${h.rel}  ${h.cls}.${h.member}: its compiled form declares ${h.names.map(n => '`' + n + '`').join(', ')} in the leading \`var\` head that`
    + ` Class._removeHelperFunctions cuts out, and boot provides only ${[...PROVIDED].join(' / ')} as globals — so the body's use of`
    + ` ${h.names.length === 1 ? 'it' : 'them'} has no declaration: a call to a helper throws ReferenceError at runtime, and an assigned compiler`
    + ` temporary becomes a page-wide global. Rewrite the construct the compiler declares ${h.names.length === 1 ? 'it' : 'them'} for`
    + ` (a helper is named for its construct; a temporary comes from a parameter default — move the default's logic into the body,`
    + ` or spell it so it needs no temporary).`));
}
for (const line of stockCheck.findings || []) console.error(line);
// a tap that saw nothing checked nothing: with classes compiled, the strip must have run
if (nClass > 0 && strippedFragments === 0) {
  fail(`the helper tap saw no stripped fragment across ${nClass} classes — Class no longer routes members through _removeHelperFunctions, so the helper check is vacuous; re-read THE SECOND CHECK against src/meta/Class.coffee`);
}
// with DrawingTool checked, a stock recipe check that compiled nothing checked nothing
if (stockCheck.invalid) fail(stockCheck.invalid);
console.log(`syntax check: ${nClass} files (${nClass} classes, ${nSkip} skipped) — ${failures.length} error(s); `
  + `${strippedFragments} class-member fragments checked against the provided helpers [${[...PROVIDED].join(', ')}] — ${helperLosses.length} losing a helper; `
  + `${stockCheck.compiled} stock recipe members compiled as a tool compiles a member (${STOCK_CLASS}.${STOCK_TABLE}) — `
  + (stockCheck.note ? stockCheck.note : `${stockCheck.findings.length} not compiling`));
// after the whole report: what a failure means, its quiet fix and the right answer (lib/gate-advice.js)
const advised = advisedAmong(rules.gate, rules.firedIds);
if (advised.length) { console.error(''); for (const l of adviceLines(rules.gate, advised)) console.error(l); }
process.exit(failures.length || helperLosses.length || stockCheck.findings.length ? 1 : 0);

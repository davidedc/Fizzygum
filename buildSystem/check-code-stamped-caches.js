#!/usr/bin/env node
'use strict';
// check-code-stamped-caches.js — build gate: A CACHE OF WHAT CODE COMPUTED IS STAMPED WITH THE CODE'S VERSION.
//
// A person edits code while the world runs, so a store that keeps what running code computed holds only while that
// code stands. The world counts its code changes (WorldWdgt.codeVersion, stepped by WorldWdgt.noteCodeStepped, which
// steps the other versions caches are stamped with too); a cache keeps the version it was filled at and is filled
// again once it moved. An unstamped one goes on showing the old code until the page is loaded again.
//
// WHAT IS A CACHE, told from a field holding a widget's own state: a cache is filled only where it is EMPTY, and is
// NEVER SAVED. So this gate reads every store that is both:
//   - never saved: a field the class chain declares in `@serializationTransients`, or a class's own (`@x` in a
//     class-side method, `ClassName.x` anywhere);
//   - filled where empty: `@x ?= …` (`or=`), an assignment under a guard that asks `!@x?`, `not @x?` or `unless @x?`, or
//     below a line that hands the store back where it is there (`return @x if @x?`); and a keyed one, `@x.set key, …` or `@x[key] ?= …`,
//     in a method that asks `@x.has` or `@x.get`.
// A value that is no computed one is passed: `undefined`, a literal, a function, an empty container, and `new X` (an
// object runs its class's code as it stands, so it holds nothing of the old code: a part widget, a history). A local
// is read as what the method last assigned it; one it never assigned is what the method was handed, and passes.
//
// WHAT ANSWERS IT, one of:
//   - the store is an LRUCache (`x: new LRUCache …` or `= new LRUCache …` in the class): it stamps itself;
//   - the method that fills it reads one of the versions the code step steps (READ from WorldWdgt.noteCodeStepped and
//     what it calls in that file, never listed here);
//   - `falls-with: <store>` in the comment of the field's declaration: it is made FROM that stamped store and let go WITH it. This
//     is checked, not trusted: a method of the class that lets the store go must let the field go too (in its own body
//     or in a method it calls), and a method that reads a version must read or write the store;
//   - `not-a-cache: <what it is>` in the comment of the field's declaration: a record of what happened, which a change of code makes
//     no less true. It says what the field IS; a store that could be filled again is a cache.
//
// BLIND SPOTS (stated, not silent):
//   - a store emptied and filled in two methods, the filler never asking (a mark's raster, MarkWdgt._rasterMadeToHold,
//     whose stamp is read by _myRasterStands): the tests that edit code hold those;
//   - a never-saved field its class does not declare so — a field of a class no save reaches (BackBuffer's);
//   - a memo beside the key it was made for, refilled when the key moves (`return if key is @lastKey`);
//   - a write through an alias, and a store filled from another class through an instance.
//
// Exit codes: 0 clean · 1 violation · 2 operational (no src/, no code step to read the versions from, or not one
// stamped fill found: a run that checked nothing is not a pass).
// Run from the Fizzygum/ repo root: node ./buildSystem/check-code-stamped-caches.js [--src=DIR] [--tests-repo=DIR]
// That it BITES is proven on every build by check-code-stamped-caches-selftest.js.

const fs = require('fs');
const path = require('path');
const { methodSpans } = require('./lib/coffee-method-header.js');
const { coffeeMask, isCommentOnly } = require('./lib/coffee-mask');
const { rejectUnknownArgs, rejectPositionalArgs } = require('./lib/cli-args');
const { compiledFiles, sourceRoots, sourceName, SOURCE_RAILS } = require('./lib/source-files');
const rules = require('./lib/gate-rules').forGate(__filename);
const { adviceLines, advisedAmong } = require('./lib/gate-advice');

const ARGV = process.argv.slice(2);
rejectUnknownArgs(ARGV, [...SOURCE_RAILS], 'check-code-stamped-caches');
rejectPositionalArgs(ARGV, 'check-code-stamped-caches', 'a src tree is named with --src=DIR');
const ROOTS = sourceRoots(ARGV, 'check-code-stamped-caches');
const operational = (why) => { console.error('[code-stamped-caches] operational error: ' + why); process.exit(2); };
if (!fs.existsSync(ROOTS.src)) operational('no src/ at ' + ROOTS.src);

const classes = {};   // name -> { file, masked, sup, transients, spans: [{name, static, line, body}], marks }
for (const p of compiledFiles(ROOTS)) {
  const text = fs.readFileSync(p, 'utf8');
  const lines = text.split('\n');
  const head = lines.map((l) => l.match(/^class\s+(\w+)(?:\s+extends\s+(\w+))?/)).find(Boolean);
  if (!head) continue;
  const file = sourceName(p, ROOTS);
  const masked = coffeeMask(text, file);
  const transients = new Set();
  for (let i = lines.findIndex((l) => /^  @serializationTransients:/.test(l)); i >= 0 && i < lines.length; i++) {
    for (const q of masked[i].code.matchAll(/["'](\w+)["']/g)) transients.add(q[1]);
    if (masked[i].bare.includes(']')) break;
  }
  // a declaration's marks: on its own line, or in the contiguous comment block directly above it
  const marks = {};
  lines.forEach((l, i) => {
    const m = l.match(/^  @?([A-Za-z_]\w*):(?!:)/);
    if (!m) return;
    let said = masked[i].comment || '';
    for (let j = i - 1; j >= 0 && isCommentOnly(masked[j]); j--) said += '\n' + masked[j].comment;
    const falls = said.match(/\bfalls-with:\s*(\w+)/), record = said.match(/\bnot-a-cache:\s*\S/);
    if (falls || record) marks[m[1]] = { fallsWith: falls && falls[1], record: !!record };
  });
  const spans = methodSpans(lines).map((s) => ({ ...s, name: s.name.replace(/^@/, ''), body: masked.slice(s.line, s.end).map((x) => x.bare) }));
  spans.forEach((s) => { s.text = s.body.join('\n'); });
  classes[head[1]] = { file, bare: masked.map((x) => x.bare).join('\n'), sup: head[2], transients, spans, marks };
}

function chain(name) {
  const out = [];
  for (let c = name; classes[c] && !out.includes(classes[c]); c = classes[c].sup) out.push(classes[c]);
  return out;
}

// the versions the code step steps: every `X++` of a class-side field in noteCodeStepped, and in the methods of the
// same class it calls
const world = classes.WorldWdgt;
const step = world && world.spans.find((s) => s.name === 'noteCodeStepped');
if (!step) operational('no WorldWdgt.noteCodeStepped to read the versions from');
const stepped = [step, ...world.spans.filter((s) => s !== step && new RegExp('(?:@|WorldWdgt\\.)' + s.name + '\\b(?!\\+)').test(step.text))];
const versions = new Set(stepped.flatMap((s) => [...s.text.matchAll(/(?:@|WorldWdgt\.)(\w+)\+\+/g)].map((m) => m[1])));
if (!versions.has('codeVersion')) operational('WorldWdgt.noteCodeStepped steps no codeVersion');
const readsAVersion = (text) => [...text.matchAll(/\bWorldWdgt\.(\w+)\b/g)].some((m) => versions.has(m[1]));

const NO_COMPUTED_VALUE = /^(?:undefined\b|true\b|false\b|-?\d|["'{[]|\(?\s*new\b|(?:\([^)]*\)\s*)?[-=]>)/;
// what `rhs` is, a bare local read as what the method last assigned it before line `at`
function valueOf(rhs, body, at) {
  const local = rhs.match(/^([a-z_]\w*)\s*(?:(?:if|unless)\b.*)?$/);
  if (!local) return rhs;
  for (let i = at - 1; i >= 0; i--) {
    const m = body[i].match(new RegExp('^\\s*' + local[1] + '\\s*=(?!=)\\s*(.*)$'));
    if (m) return m[1];
  }
  return 'undefined';   // never assigned here: the method was handed it
}
const indent = (l) => l.search(/\S/);
// is line `x` under a guard matching `asks`: on its own line, or on a line above that opens a block still open at `x`
function underGuard(body, x, asks) {
  if (asks.test(body[x])) return true;
  let at = indent(body[x]);
  for (let i = x - 1; i > 0 && at > 0; i--) {
    if (indent(body[i]) < 0 || indent(body[i]) >= at) continue;
    at = indent(body[i]);
    if (asks.test(body[i])) return true;
  }
  return false;
}
const lets = (text, f) => new RegExp('@' + f + '\\s*=\\s*undefined\\b').test(text);

const found = [];
let stampedFills = 0;
for (const [name, k] of Object.entries(classes)) {
  const up = chain(name);
  const transient = (f) => up.some((c) => c.transients.has(f));
  const isLru = (f, owner) => (owner ? chain(owner) : up).some((c) =>
    new RegExp('(?:^  @?' + f + ':|@' + f + '\\s*\\??=)\\s*\\(?new LRUCache\\b', 'm').test(c.bare) ||
    new RegExp('_keepTransient\\b.*new LRUCache\\b').test(c.bare) && new RegExp('unless @' + f + '\\?').test(c.bare));
  for (const s of k.spans) {
    s.body.forEach((line, x) => {
      const fills = [
        ...[...line.matchAll(/(@|\b[A-Z]\w*\.)([A-Za-z_]\w*)(\[[^\]]*\])?\s*(\?|or|\|\|)?=(?![=>])\s*(.*)$/g)]
          .map((m) => ({ on: m[1], f: m[2], empty: !!m[4], rhs: m[5] || (s.body[x + 1] || '').trim() })),
        ...[...line.matchAll(/(@|\b[A-Z]\w*\.)([A-Za-z_]\w*)\.set\s+[^,]+,\s*(.*)$/g)]
          .map((m) => ({ on: m[1], f: m[2], keyed: true, rhs: m[3] })),
      ];
      for (const w of fills) {
        const owner = w.on === '@' ? null : w.on.slice(0, -1);
        if (owner && !classes[owner]) continue;
        if (!(owner || s.static || transient(w.f))) continue;
        const ref = (owner ? owner + '\\.' : '@') + w.f;
        const asked = w.empty || (w.keyed ? new RegExp(ref + '\\.(?:has|get)\\b').test(s.text)
          : underGuard(s.body, x, new RegExp('(?:!|\\bnot\\s+|\\bunless\\s+)' + ref + '\\?')) ||
            s.body.slice(0, x).some((l) => new RegExp('\\breturn\\s+' + ref + '\\s+if\\b.*' + ref + '\\?').test(l)));
        if (!asked || NO_COMPUTED_VALUE.test(valueOf(w.rhs, s.body, x)) || isLru(w.f, owner)) continue;
        if (readsAVersion(s.text)) { stampedFills++; continue; }
        const homes = owner ? chain(owner) : up;
        const mark = [...homes, k].map((c) => c.marks[w.f]).find(Boolean);   // k: a class-side field may be declared by the class that fills it
        const at = `${owner || name}.${w.f}  (${k.file}:${s.line + x + 1}, in ${s.name})`;
        if (mark && mark.record) continue;
        if (mark && mark.fallsWith) {
          const all = up.flatMap((c) => c.spans), store = mark.fallsWith;
          const together = all.some((d) => lets(d.text, store) && (lets(d.text, w.f) ||
            all.some((e) => e !== d && new RegExp('@' + e.name + '\\b').test(d.text) && lets(e.text, w.f))));
          const storeStamped = all.some((d) => readsAVersion(d.text) && new RegExp('@' + store + '\\b').test(d.text));
          if (together && storeStamped) continue;
          found.push(rules.fired('FALLS_WITH_UNTRUE', `  ${at}  says it falls with ${store}: ` +
            (together ? `no method that reads a code version reads ${store}` : `no method that lets ${store} go lets it go`)));
          continue;
        }
        found.push(rules.fired('UNSTAMPED_CACHE', `  ${at}\n    ${line.trim()}`));
      }
    });
  }
}

if (!stampedFills) operational('not one stamped cache found under ' + ROOTS.src + ' — a run that checked nothing is not a pass.');
if (found.length) {
  console.error(`\n[code-stamped-caches] FAIL — ${found.length} cache(s) that would outlive an edit of the code that fills them:`);
  for (const f of found) console.error(f);
  const advised = advisedAmong(rules.gate, rules.firedIds);
  if (advised.length) { console.error(''); for (const l of adviceLines(rules.gate, advised)) console.error(l); }
  process.exit(1);
}
console.log(`[code-stamped-caches] OK — ${Object.keys(classes).length} classes read; the code step steps ${[...versions].sort().join(', ')}; ` +
  `every never-saved store filled where empty is stamped (${stampedFills} fill(s) by hand, the LRUCaches by themselves).`);
process.exit(0);

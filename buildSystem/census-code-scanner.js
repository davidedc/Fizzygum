#!/usr/bin/env node
'use strict';
/*
 * census-code-scanner.js — how closely CodeScanner (src/CodeScanner.coffee, what a code pane draws each character as)
 * agrees with the CoffeeScript compiler's own lexer, character by character, over every compiled source (src/ and the
 * harness); and what each does with code half typed.
 *
 * ADVISORY, never a gate: always exits 0 (2 only on operational error). The scanner reads what a person sees, the
 * lexer what the compiler means, and they differ by design where a person and the compiler differ (the scanner's
 * header names where): this measures how much, so a change to the scanner is judged by its numbers. Run it after any
 * change to CodeScanner; the numbers it landed with, and why each difference stands, are in
 * docs/archive/code-in-colours-plan.md §1.7.
 *
 * WHAT IT PRINTS (three JSON lines, then the differences):
 *   1. The comparison: files, characters, the characters that differ (white space never counts) and the files holding
 *      one. The lexer has no DEFINITION (the name a line defines as a function): the scanner's are compared as plain
 *      and counted apart.
 *   2. Plain-quoted strings that span lines: the scanner ends an open plain quote at its line's end, so a person typing
 *      one never sees the rest of the text turn into a string; this counts what that costs in the tree.
 *   3. Half-typed code: every prefix of a few WHOLE members, named in MEMBERS (as they stand in the tree, so the
 *      sample follows the code), and a recipe's text. The lexer refuses some, the scanner must throw on none, and what
 *      it read of the lines above the one being typed must never change as that line grows. ⚠ A sample cut from the
 *      middle of a method is not a state anyone types through: its later lines indent less than its first, and the
 *      lexer refuses every prefix that reaches one ("missing indentation"), which once read as a quarter of all
 *      states refused where whole members give a twentieth.
 *   Then the differences by kind (lexer / scanner), with up to --show=N examples (default 14).
 *
 * The scanner is compiled here whole, as one file, which is faithful for it alone (it extends nothing and has
 * class-side members only, so the meta-compiler's fragmenting changes nothing): a scanner that stops compiling so is
 * an operational error, exit 2, naming the compiler's message.
 *
 *   node buildSystem/census-code-scanner.js [--show=N] [--src=DIR] [--tests-repo=DIR]
 */

const fs = require('fs');
const path = require('path');
const CS = require('coffeescript');
const { rejectUnknownArgs } = require('./lib/cli-args');
const { compiledFiles, sourceRoots, sourceName, SOURCE_RAILS } = require('./lib/source-files');

const NAME = 'census-code-scanner';
const ARGV = process.argv.slice(2);
rejectUnknownArgs(ARGV, [...SOURCE_RAILS, '--show='], NAME);
const ROOTS = sourceRoots(ARGV, NAME);
const showArg = ARGV.find((a) => a.startsWith('--show='));
let show = showArg === undefined ? 14 : Number(showArg.slice('--show='.length));
const fail = (why) => { console.error(`[${NAME}] ERROR — ${why}`); process.exit(2); };
if (!Number.isInteger(show) || show < 0) fail(`--show= takes a whole number of examples, not '${showArg}'`);

// The half-typed sample: real members, each with the comment above it, typed from its first character to its last.
const MEMBERS = [
  ['basic-widgets/TextWdgt.coffee', '_addTextMenuEntries'],
  ['meta-tools/InspectorBrowserWdgt.coffee', 'findByName'],
  ['basic-widgets/StringWdgt.coffee', '_createRefreshOrGetBackBuffer'],
  ['CodeAreaWdgt.coffee', '_newCodeArea'],
];
// and a tool's recipe as a person edits it in a drawing (a recipe is a string in the tree, so no member holds it)
const RECIPE = '# verbs: dot, segment, previousPoint, ink, previewDot\n(pos) -> @dot pos, @ink(), 1\n';

const KIND_NAMES = ['plain', 'comment', 'string', 'constant', 'keyword', 'definition'];
const clean = (s) => s.replace(/^﻿/, '').replace(/\r/g, '');

let CodeScanner;
try {
  const text = fs.readFileSync(path.join(ROOTS.src, 'CodeScanner.coffee'), 'utf8');
  CodeScanner = new Function(CS.compile(text, { bare: true }) + '\nreturn CodeScanner;')();
} catch (e) { fail(`CodeScanner does not load here: ${e.message}`); }

// A member as it stands: from the comment block above its line (`  name: `) to the next line at the class body's
// indentation.
function memberText(file, name) {
  const lines = clean(fs.readFileSync(path.join(ROOTS.src, file), 'utf8')).split('\n');
  const at = lines.findIndex((l) => l.startsWith(`  ${name}: `) || l === `  ${name}:`);
  if (at < 0) fail(`MEMBERS names ${file} ${name}, which the tree no longer holds: name another member`);
  let start = at;
  while (start > 0 && /^ {2}#/.test(lines[start - 1])) start--;
  let end = at + 1;
  while (end < lines.length && !/^ {2}\S/.test(lines[end])) end++;
  return lines.slice(start, end).join('\n') + '\n';
}

function lexerKinds(text) {
  const kinds = new Uint8Array(text.length);
  const mark = (loc, k) => { if (loc && loc.range) kinds.fill(k, loc.range[0], loc.range[1]); };
  for (const t of CS.tokens(text, { rewrite: false })) {
    const tag = t[0], loc = t[2], src = loc && loc.range ? text.slice(loc.range[0], loc.range[1]) : '';
    if (/^(STRING|STRING_START|STRING_END|REGEX|REGEX_START|REGEX_END)$/.test(tag)) mark(loc, CodeScanner.STRING);
    else if (/^(NUMBER|INFINITY|NAN|BOOL|UNDEFINED|NULL)$/.test(tag)) mark(loc, CodeScanner.CONSTANT);
    else if (tag === '->' || tag === '=>') mark(loc, CodeScanner.KEYWORD);
    else if (tag !== 'IDENTIFIER' && tag !== 'PROPERTY'
      && (CodeScanner._KEYWORD.test(src) || /^not\s+(in|of|instanceof)$/.test(src))) mark(loc, CodeScanner.KEYWORD);
    if (t.comments) for (const c of t.comments) mark(c.locationData, CodeScanner.COMMENT);
  }
  return kinds;
}

const files = compiledFiles(ROOTS);
const texts = files.map((f) => clean(fs.readFileSync(f, 'utf8')));

// 1. the comparison
let definitionChars = 0, chars = 0, differ = 0, filesDiffer = 0, refused = 0;
const confusion = {}, cases = [];
files.forEach((f, n) => {
  const text = texts[n];
  let a;
  try { a = lexerKinds(text); } catch (e) { refused++; return; }
  const b = CodeScanner.kindsOf(text);
  for (let k = 0; k < b.length; k++) if (b[k] === CodeScanner.DEFINITION) { definitionChars++; b[k] = CodeScanner.PLAIN; }
  chars += text.length;
  let d = 0, i = 0;
  while (i < text.length) {
    if (a[i] === b[i] || /\s/.test(text[i])) { i++; continue; }
    const key = `${KIND_NAMES[a[i]]} (lexer) / ${KIND_NAMES[b[i]]} (scanner)`;
    let j = i;
    while (j < text.length && a[j] === a[i] && b[j] === b[i] && text[j] !== '\n') j++;
    confusion[key] = confusion[key] || { runs: 0, chars: 0 };
    confusion[key].runs++; confusion[key].chars += j - i; d += j - i;
    cases.push({ key, file: sourceName(f, ROOTS), n: j - i,
      at: text.slice(Math.max(0, i - 40), Math.min(text.length, j + 20)).replace(/\n/g, '⏎') });
    i = j;
  }
  if (d) filesDiffer++;
  differ += d;
});
console.log(JSON.stringify({ files: files.length, lexerRefusedWholeFiles: refused, chars, differingChars: differ,
  percent: (100 * differ / chars).toFixed(4), filesWithADifference: filesDiffer, definitionCharsComparedAsPlain: definitionChars }));

// 2. plain-quoted strings that span lines
let plainStrings = 0, spanning = 0;
for (const text of texts) {
  let tokens;
  try { tokens = CS.tokens(text, { rewrite: false }); } catch (e) { continue; }
  for (const t of tokens) {
    if (t[0] !== 'STRING' || !t[2].range) continue;
    const s = text.slice(t[2].range[0], t[2].range[1]);
    if (/^["'](?!["'])/.test(s) || /^(""|'')$/.test(s)) { plainStrings++; if (s.includes('\n')) spanning++; }
  }
}
console.log(JSON.stringify({ plainQuotedStrings: plainStrings, ofThemSpanningLines: spanning }));

// 3. half-typed code
const sample = [['a recipe', RECIPE], ...MEMBERS.map(([file, name]) => [name, memberText(file, name)])];
let prefixes = 0, lexerRefuses = 0, scannerThrows = 0, earlierLinesChanged = 0;
const bySample = {};
for (const [label, s] of sample) {
  let before, refusedHere = 0;
  for (let n = 1; n <= s.length; n++) {
    const p = s.slice(0, n);
    prefixes++;
    try { CS.tokens(p, { rewrite: false }); } catch (e) { lexerRefuses++; refusedHere++; }
    let k;
    try { k = CodeScanner.kindsOf(p); } catch (e) { scannerThrows++; continue; }
    const typing = p.lastIndexOf('\n', p.length - 2) + 1; // where the line being typed starts
    if (before) {
      for (let i = 0; i < Math.min(typing, before.typing); i++) if (before.k[i] !== k[i]) { earlierLinesChanged++; break; }
    }
    before = { k, typing };
  }
  bySample[label] = (100 * refusedHere / s.length).toFixed(1) + '%';
}
// The rate follows what a member holds (each prefix ending inside an open quote or bracket is refused), so each
// sample's is printed beside the whole's.
console.log(JSON.stringify({ prefixes, lexerRefuses, lexerRefusesPercent: (100 * lexerRefuses / prefixes).toFixed(1),
  lexerRefusesBySample: bySample, scannerThrows, prefixesWhereAnEarlierLineChangedKind: earlierLinesChanged }));

for (const [k, v] of Object.entries(confusion).sort((x, y) => y[1].chars - x[1].chars)) {
  console.log(`${String(v.chars).padStart(6)} chars in ${String(v.runs).padStart(4)} runs: ${k}`);
}
const seen = {};
for (const c of cases.sort((x, y) => y.n - x.n)) {
  seen[c.key] = (seen[c.key] || 0) + 1;
  if (seen[c.key] <= 2 && show-- > 0) console.log(`  e.g. ${c.key} | ${c.file} | ${c.at.slice(0, 150)}`);
}

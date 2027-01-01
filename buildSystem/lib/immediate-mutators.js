'use strict';
// lib/immediate-mutators.js — THE immediate geometry mutators: the methods that write a widget's frame in
// place, at once, and never settle — so they carry no NoSettle suffix (census-nosettle-naming.js's
// `immediate-mutator` family) — in the NAMED groups of the apply 2x2
// (docs/architecture/layering-naming-convention.md §2):
//   polymorphicApplies  `_apply<Geom>`       the polymorphic apply corners, the override DISPATCH point; they
//                                            react (repaint, re-fit in place). `_applyGrantedBounds`, the arrange
//                                            engine's box commit, is one of them: it repaints and applies its
//                                            extent polymorphically.
//   bypassTwins         `_apply<Geom>Base`   the override-BYPASS twins the top-down arrange uses for leaf children
//   commitCorners       `_commitBounds`      the silent commit corner: no repaint, no self-relayout
//   commitLeaves        `__commit<Geom>`     the corners' bottoms: each writes one fact of the frame and nothing else
//                                            (rule [I]'s subjects, by their `__`)
//   conveniences        `_move*` `_set*` `_resize*`   the movers, setters and resizer built on the corners
// Readers: check-layering.js — `isImmediateMutator` (rule [E]'s subject: polymorphicApplies + conveniences),
// `APPLY_CORNER` (rule [K]'s subject: polymorphicApplies + bypassTwins + commitCorners) and `isUnclaimedCornerName`
// (rule [K]'s name half, below) — and census-nosettle-naming.js (every group: its `immediate-mutator` family).
//
// THE CORNERS' WORDS ARE THE TABLE'S. In a private method's name `_apply…`, `_commit…` and `__commit…` say a geometry
// corner or one of its bottoms (docs/architecture/words.md). Widget defines them, a subclass overrides one and never
// introduces one, and a method that is no corner takes another word: so every method so named, of any class, must be
// one a group here claims. `isUnclaimedCornerName` is that question, asked by check-layering.js of every method header of
// the compiled sources (its rule [K], K_UNCLAIMED_CORNER: a finding about src, with the method's line).
//
// ASSERTED, both ways, and against its run-time twin: the groups are a stated table held to the compiled sources
// (lib/source-files.js compiledFiles: src and the tests repo's harness). Every entry must name an instance method
// defined in them — an entry naming nothing is a group that moved, and a rule keyed on it checks less with a clean
// verdict. And the tier-naming audit, which wraps and judges the corners at run time BY NAME, states them again in its
// page script, as three families (Fizzygum-tests/scripts/tier-naming-audit/tier-naming-prelude.js FAMILIES: a page
// script reads no module): AUDIT_FAMILIES says which groups each family is, and the two must name the same methods —
// a corner added to one table alone would pass the build and fail that audit's gate, which only the gauntlet runs.
// Either of these THROWS, and a caller exits 2 naming it: the table is the tool's own definition, so a stale one is an
// operational fault, not a finding about src.
const fs = require('fs');
const path = require('path');
const { methodSpans } = require('./coffee-method-header');
const { compiledFiles } = require('./source-files');
const { parseJs } = require('./js-mask');

const GROUPS = {
  // hand-list-sanctioned: immediateMutators() throws STALE_ALLOWLIST_ENTRY on an entry naming no src method, and on a group differing from the tier-naming audit's family — check-layering.js and census-nosettle-naming.js exit 2
  polymorphicApplies: ['_applyExtent', '_applyBounds', '_applyGrantedBounds', '_applyWidth', '_applyHeight', '_applyMoveBy', '_applyMoveTo'],
  // hand-list-sanctioned: immediateMutators() throws STALE_ALLOWLIST_ENTRY on an entry naming no src method, and on a group differing from the tier-naming audit's family — check-layering.js and census-nosettle-naming.js exit 2
  bypassTwins:        ['_applyExtentBase', '_applyMoveByBase', '_applyMoveToBase'],
  commitCorners:      ['_commitBounds'],
  // hand-list-sanctioned: immediateMutators() throws STALE_ALLOWLIST_ENTRY on an entry naming no src method, and on a group differing from the tier-naming audit's family — check-layering.js and census-nosettle-naming.js exit 2
  commitLeaves:       ['__commitExtent', '__commitWidth', '__commitHeight', '__commitMoveBy', '__commitMoveTo'],
  // hand-list-sanctioned: immediateMutators() throws STALE_ALLOWLIST_ENTRY on an entry naming no src method — check-layering.js and census-nosettle-naming.js exit 2
  conveniences:       ['_moveLeftSideTo', '_moveToSideOf', '_moveFullCenterTo', '_moveWithin',
                       '_moveInDesktopToFractionalPosition', '_setWidthSizeHeightAccordingly', '_resizeToWithoutSpacing'],
};

// The words that say a corner or one of its bottoms (docs/architecture/words.md): the shape `isUnclaimedCornerName`
// holds to the groups. The tier-naming audit reads the same shape off the live classes (its CORNER_NAME).
const CORNER_SHAPE = /^_{1,2}(apply|commit)[A-Z]/;

// The tier-naming audit's families, each as the groups it is: the audit judges a corner by what it may do at run time
// (a `leaf` fires no seam and no react step, an `arrange` twin no seam, a `notify` apply is the dispatch point), and
// those three kinds are these groups. The conveniences are no corners: the audit wraps none of them.
const AUDIT_FAMILIES = {
  leaf:    ['commitLeaves', 'commitCorners'],
  arrange: ['bypassTwins'],
  notify:  ['polymorphicApplies'],
};
const AUDIT_PRELUDE = path.join('scripts', 'tier-naming-audit', 'tier-naming-prelude.js');

// The audit's table as it is written: { family: [names] }, read from the page script's `var FAMILIES = { … }` (an
// object of arrays of string literals — anything else there is a table this cannot read, and says so).
function auditFamilies(testsRepo) {
  const file = path.join(testsRepo, AUDIT_PRELUDE);
  if (!fs.existsSync(file)) throw new Error(`immediate-mutators: ${file} not found — the tier-naming audit's families are held to the groups here`);
  let table;
  (function find(node) {
    if (!node || typeof node.type !== 'string' || table) return;
    if (node.type === 'VariableDeclarator' && node.id.name === 'FAMILIES') { table = node.init; return; }
    for (const key of Object.keys(node)) {
      const child = node[key];
      if (Array.isArray(child)) child.forEach(find);
      else if (child && typeof child.type === 'string') find(child);
    }
  })(parseJs(fs.readFileSync(file, 'utf8'), file).ast);
  const literalNames = (p) => p.value.type === 'ArrayExpression' && p.value.elements.every((e) => e && e.type === 'Literal' && typeof e.value === 'string');
  if (!table || table.type !== 'ObjectExpression' || !table.properties.every((p) => p.type === 'Property' && !p.computed && literalNames(p))) {
    throw new Error(`immediate-mutators: ${file} states no \`var FAMILIES = { <family>: ['<name>', …], … }\` this can read`);
  }
  const out = {};
  for (const p of table.properties) out[p.key.name || p.key.value] = p.value.elements.map((e) => e.value);
  return out;
}

// { polymorphicApplies, bypassTwins, commitCorners, commitLeaves, conveniences, all, isUnclaimedCornerName } — each group
// an array of method names, `all` every group's names, `isUnclaimedCornerName(name)` whether a method name says a
// corner no group claims. `roots` = the gate's { src, testsRepo } (lib/source-files.js sourceRoots).
function immediateMutators(roots) {
  const defined = new Set();
  for (const file of compiledFiles(roots)) {
    for (const s of methodSpans(fs.readFileSync(file, 'utf8').split('\n'))) if (!s.static) defined.add(s.name);
  }
  const claimed = new Map();   // name -> group
  for (const [group, names] of Object.entries(GROUPS)) for (const n of names) claimed.set(n, group);
  const problems = [];
  for (const [n, group] of claimed) {
    if (!defined.has(n)) problems.push(`STALE_ALLOWLIST_ENTRY ${group}: ${n} names no method defined in the compiled sources`);
  }
  const audited = auditFamilies(roots.testsRepo);
  const sorted = (names) => [...names].sort().join(' ');
  for (const family of new Set([...Object.keys(AUDIT_FAMILIES), ...Object.keys(audited)])) {
    const here = (AUDIT_FAMILIES[family] || []).flatMap((group) => GROUPS[group]);
    const there = audited[family] || [];
    if (sorted(here) !== sorted(there)) {
      problems.push(`STALE_ALLOWLIST_ENTRY the tier-naming audit's \`${family}\` family (${AUDIT_PRELUDE}: ${sorted(there) || 'none'}) is not `
        + `${(AUDIT_FAMILIES[family] || ['no group']).join(' + ')} here (${sorted(here) || 'none'}) — a corner is added to, renamed in or taken from both tables`);
    }
  }
  if (problems.length) {
    throw new Error(`immediate-mutators: ${problems.length} stale name(s) in buildSystem/lib/immediate-mutators.js — ${problems.join('; ')}`);
  }
  const out = {};
  for (const [group, names] of Object.entries(GROUPS)) out[group] = [...names];
  out.all = [...claimed.keys()];
  out.isUnclaimedCornerName = (name) => CORNER_SHAPE.test(name) && !claimed.has(name);
  return out;
}

module.exports = { immediateMutators };

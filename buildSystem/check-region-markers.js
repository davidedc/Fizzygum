#!/usr/bin/env node
// check-region-markers.js — build gate RATCHETING the in-file region-exclusion mechanism (`»>>`)
// down to zero. Mirrors the check-stinks.js idiom: an inline per-kind baseline that may only FALL.
//
// WHAT A REGION IS. build.py carried three region regexes (HOMEPAGE_EXCLUSION_PARTS,
// MACROS_INCLUSION_PARTS, VIDEOPLAYER_INCLUSION_PARTS). Each strips the text between a
// `# »>> this part is …` opener comment and the next comment ending in `«`, so a marked region
// simply does not exist in the flavour that strips it.
//
// WHY IT IS BEING RETIRED (arc 3, docs/archive/build-arc-3-world-harmonization-plan.md). The
// mechanism was the only tool available when the OLD test system recognised widgets by string/ID
// and so froze the UI; it then accreted for eight+ years without an audit. The 2026-07-28 census
// found ~14 of 58 homepage sites are not dev/test code at all but PRODUCT code — core sizing and
// `_reLayout` machinery, class constants that become `nil` when stripped, public methods — i.e.
// the homepage was shipping a silently truncated layout engine. A mechanism that can do that
// invisibly is the wrong mechanism: code is RE-HOMED (promoted, moved to the tests repo, or
// extracted into a collaborator class) so no marker is needed. Deliberately there is NO
// replacement marker syntax.
//
// THE RATCHET. Each kind carries the count of OPENERS currently tolerated in src/. The build FAILS
// when a kind EXCEEDS its baseline (someone added a region). When a count drops BELOW its baseline
// you have re-homed something: tighten the number here to lock the gain in — the gate prints the
// reminder. At baseline 0 the kind is a HARD rule and the corresponding regex is deleted from
// build.py (arc 3 Phase 6 does that for all three).
//
// It also checks PAIRING: an opener whose region never closes would silently swallow the rest of
// the file in the stripped flavour. That is a hard failure at any baseline.
//
// Scope: the compiled sources (lib/source-files.js compiledFiles: src/ and the tests repo's harness). Runs for every
// build flavour (the count is a property of the source, not of what is being built).
//
// Run from the Fizzygum/ repo root (build_it_please.sh does): node ./buildSystem/check-region-markers.js [--src=DIR]
// [--tests-repo=DIR] — the rails check another src tree or tests repo (a copy carrying a plant). That every kind, the
// pairing rule and the unknown-marker rule BITE, and that prose about the mechanism passes, is proven on every build
// by check-region-markers-selftest.js.

const fs = require('fs');
const { rejectUnknownArgs, rejectPositionalArgs } = require('./lib/cli-args');
const { compiledFiles, sourceRoots, sourceName, SOURCE_RAILS } = require('./lib/source-files');
const rules = require('./lib/gate-rules').forGate(__filename);
const { adviceLines, advisedAmong } = require('./lib/gate-advice');

const ARGV = process.argv.slice(2);
rejectUnknownArgs(ARGV, [...SOURCE_RAILS], 'region-markers');
rejectPositionalArgs(ARGV, 'region-markers', 'a src tree is named with --src=DIR');
const ROOTS = sourceRoots(ARGV, 'region-markers');

// Baselines MEASURED by this engine. Arc 3 started at 58 homepage + 3 macros + 2 video-player = 63
// openers, all paired; each phase that re-homes sites tightens the number here to lock the gain in.
// Homepage: 58 (Phase 1) -> 37 (Phase 2 PROMOTE) -> 25 (Phase 3 DELETE) -> 12 (Phase 4 TESTS-REPO) -> 10 (Phase 5a folds) -> 5 (Phase 5b pinouts) -> 3 (Phase 5c demo split) -> 1 (Phase 5d world-menu split).
// ALL THREE ARE NOW ZERO, so every baseline is a HARD RULE: any occurrence fails the build, and
// build.js carries no region regex. The last site to go was BoxyAppearance's
// "pick inset..." row — its action method had ceased to exist (clicking it threw) but the row still
// RENDERED, so it was menu topology and waited for the phase that closes with a recapture wave.
const KINDS = [
  { id: 'homepage', baseline: 0,
    why: 'homepage-stripped regions — the census found product code among them; every site is re-homed by arc 3',
    open: /^[ \t]*#\s*»>>\s*this part is excluded from the fizzygum homepage build/ },
  { id: 'macros', baseline: 0,
    why: 'macro-only regions; they fold into the whole-file-marked src/macros/ family (which is arc 4 territory, not this gate)',
    open: /^[ \t]*#\s*»>>\s*this part is only needed for Macros/ },
  { id: 'videoplayer', baseline: 0,
    why: 'video-player-only regions; they fold into the whole-file-marked video-player family',
    open: /^[ \t]*#\s*»>>\s*this part is only needed for VideoPlayer/ },
];
rules.declare(KINDS.map((k) => k.id));

// Any `»>>` line that matches no kind above is a marker the build does not understand — it strips
// nothing, so it is a lie in the source. Prose ABOUT the mechanism (this arc's own explanatory
// comments) is exempted with the marker below.
const PROSE = /#.*»>>.*\bmarkers?\b/;

const counts = Object.fromEntries(KINDS.map(k => [k.id, 0]));
const sites = Object.fromEntries(KINDS.map(k => [k.id, []]));
const unpaired = [];
const unknown = [];

for (const p of compiledFiles(ROOTS)) {
  const rel = sourceName(p, ROOTS);
  const lines = fs.readFileSync(p, 'utf8').split('\n');
  for (let i = 0; i < lines.length; i++) {
    const l = lines[i];
    if (!l.includes('»>>')) continue;
    const kind = KINDS.find(k => k.open.test(l));
    if (!kind) {
      if (!PROSE.test(l)) unknown.push(`${rel}:${i + 1}`);
      continue;
    }
    counts[kind.id]++;
    sites[kind.id].push(`${rel}:${i + 1}`);
    // pair it: the region ends at the next line carrying the closer character
    let j = i + 1;
    while (j < lines.length && !lines[j].includes('«')) j++;
    if (j >= lines.length) unpaired.push(`${rel}:${i + 1} (${kind.id})`);
  }
}

const total = KINDS.reduce((n, k) => n + counts[k.id], 0);
console.log(`[region-markers] scan done — ${total} region opener(s): ` +
  KINDS.map(k => `${k.id}=${counts[k.id]}/${k.baseline}`).join(' '));

let failed = false;

if (unknown.length) {
  console.error(`\n[region-markers] FAIL -- ${unknown.length} »>> marker(s) build.js does not recognise (they strip NOTHING):`);
  for (const u of unknown) console.error(rules.fired('UNKNOWN_MARKER', `  ${u}`));
  failed = true;
}

if (unpaired.length) {
  console.error(`\n[region-markers] FAIL -- ${unpaired.length} region opener(s) with no closing « :`);
  for (const u of unpaired) console.error(rules.fired('UNPAIRED_OPENER', `  ${u}`));
  console.error('An unclosed region swallows the rest of the file in the flavour that strips it.');
  failed = true;
}

for (const k of KINDS) {
  const n = counts[k.id];
  if (n > k.baseline) {
    console.error(`\n[region-markers] FAIL -- '${k.id}' regions: ${n} > baseline ${k.baseline}:`);
    for (const s of sites[k.id]) console.error(rules.fired(k.id, `    ${s}`));
    console.error(`  ${k.why}`);
    console.error('  The region mechanism is RETIRED: RE-HOME the code — promote it (it is product), move it to');
    console.error('  ../Fizzygum-tests/Automator-and-test-harness-src/ as a *TestSupport class (it is test machinery),');
    console.error('  or extract it into its own collaborator class.');
    failed = true;
  }
}

// after the whole report: what bringing a retired mechanism back means, its quiet fixes and the right answer, once
// however many kinds fired (lib/gate-advice.js)
const advised = advisedAmong(rules.gate, rules.firedIds);
if (advised.length) { console.error(''); for (const l of adviceLines(rules.gate, advised)) console.error(l); }
if (failed) process.exit(1);
console.log('[region-markers] OK -- no region added.');
process.exit(0);

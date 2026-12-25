#!/usr/bin/env node
'use strict';
/*
 * check-call-separation.js — build gate for the public/private call-separation rules [S] and [U]
 * (docs/archive/public-private-call-separation-plan.md; gate reference: docs/architecture/lint-and-static-checks.md §3/§4).
 * The MEASUREMENT lives in buildSystem/census-public-private-calls.js (one engine, two entry points:
 * that file's CLI reports, this gate enforces).
 *
 * [S] — a PRIVATE method (leading `_`/`__` or `*NoSettle`) must not @-self-call a public method
 *       that (transitively, over @-self calls) SETTLES, or is EFFECTFUL (mutates own
 *       state / repaints / schedules layout). Public QUERIES are expressly allowed (the repaint
 *       verbs `_changed`/`_fullChanged…` are private, so calling one is no private→public call
 *       at all) — that effect/query cut is the whole point (the literal
 *       "no public self-calls from private code" was measured 2026-07-12 to be ~85% benign query
 *       noise and REJECTED — plan §8). A site whose CALLER method carries
 *       `# public-call-sanctioned: <why>` is exempt (the census reports it as sanctioned).
 *       RATCHET: two inline baselines (SETTLING / EFFECTFUL), the check-stinks.js idiom — the
 *       build FAILS when a count EXCEEDS its baseline; when it drops, tighten the baseline to lock
 *       the gain (the gate prints a reminder). Baseline 0 = a HARD rule, a convention: a failing run
 *       prints its quiet fixes and the right answer (lib/gate-advice.js).
 *
 * [U] — a public method whose EVERY reference (src, plus the tests repo's CODE: its harness, macro
 *       sources and scripts/ rigs, strings included, comments and prose not — lib/tests-repo-code.js)
 *       is a `@`-self call is provably NOT called from outside and must be `_`-tier. Counted split
 *       EFFECTFUL (the kind rule [S] cares about — rename first) / QUERY (cosmetic). The QUERY
 *       count, above zero, is a BUDGET (docs/architecture/lint-and-static-checks.md §3b): when it
 *       rises, the run prints what the number holds back and when a raise is the answer
 *       (lib/gate-advice.js).
 *       A deliberate end-user method (Fizzygum is live-editable: a method can exist solely for a user
 *       to call from the in-world inspector / scripting) goes in
 *       buildSystem/kept-public-allowlist.txt (name + reason — the dead-method-allowlist idiom), its
 *       reason naming that surface, never an internal method a layering rule refuses in its `_` form;
 *       an entry that is no longer a self-only public method FAILS as stale (STALE_ALLOWLIST_ENTRY).
 *       Its reference set includes the sibling Fizzygum-tests repo, which every build requires —
 *       a production one included — exactly like check-dead-methods.js.
 *
 * Relationship to the other gates: [A]/[G] (check-layering) ban the DIRECT low-level→settling
 * calls; [S] extends the ban to transitively-settling and effectful callees — closing the one-hop
 * blind spot that let StretchableEditableWdgt cores reach @add through a public builder, and
 * ColorPickerWdgt's constructor evade check-constructors-build the same way. [T] (in
 * check-layering.js) is the double-settle sibling. Dynamic dispatch stays invisible to all of
 * them — the runtime one-flush throw is the backstop.
 *
 * Exit codes: 0 clean · 1 violation (count exceeded a baseline, or a stale [U] allowlist entry) · 2 operational error.
 * It reads the compiled sources (lib/source-files.js compiledFiles: src/ and the tests repo's harness), through the census.
 * Run from the Fizzygum/ repo root (build_it_please.sh does): node ./buildSystem/check-call-separation.js [--src=DIR]
 * [--tests-repo=DIR] (the rails check another src tree or tests repo: a copy carrying a plant). That it BITES is proven on every build by
 * check-call-separation-selftest.js: the real gate, on a copy of src/ carrying a throwaway class whose private
 * method self-calls a public settling method, must fail [S] naming the site, and the same method marked
 * `# public-call-sanctioned:` must pass (lib/planted-src.js). Its call-shape decisions are
 * census-public-private-calls-selftest.js.
 */

const path = require('path');
const { runCensus } = require('./census-public-private-calls.js');
const { readAllowlist } = require('./lib/allowlist-file');
const { rejectUnknownArgs, rejectPositionalArgs } = require('./lib/cli-args');
const { sourceRoots, SOURCE_RAILS } = require('./lib/source-files');

// --src=DIR / --tests-repo=DIR check another src tree / tests repo in place of this umbrella's: a copy carrying a plant
// (the self-test's rail)
const rules = require('./lib/gate-rules').forGate(__filename);
const { adviceLines, advisedAmong } = require('./lib/gate-advice');
const ARGV = process.argv.slice(2);
rejectUnknownArgs(ARGV, [...SOURCE_RAILS], 'check-call-separation');
rejectPositionalArgs(ARGV, 'check-call-separation', 'a src tree is named with --src=DIR');
const ROOTS = sourceRoots(ARGV, 'check-call-separation');

// ---- [S] baselines (RATCHET — tighten as the plan's tranches drain the sites; 0 = HARD) ----
// Seeded 2026-07-12 from the census at rule birth (plan §3 snapshot: 2 SETTLING — the
// StretchableEditableWdgt one-hop pair — and 81 EFFECTFUL across 43 classes).
const BASELINE_S_SETTLING = 0;     // HARD since T2 (2026-07-12): the StretchableEditableWdgt one-hop pair was converted to _createNewStretchablePanelNoSettle
const BASELINE_S_EFFECTFUL = 0;    // HARD since T3 (2026-07-12): 81 at rule birth -> 51 (T1 markLayoutAsFixed rename) -> 0 (T3: 27 internal verbs renamed to _-tier + 18 dual-use sites consciously marked public-call-sanctioned)

// ---- [U] baselines (RATCHET — fails only on a NEW self-only public method, like dead-methods) ----
const BASELINE_U_EFFECTFUL = 0;    // HARD since T5 (2026-07-12): 92 at rule birth -> 76 (T2/T3) -> 0 (T5: 53 renames + 23 allowlisted; owner triage in plan App-F)
const BASELINE_U_QUERY = 95;     // 152 at rule birth; T2 deleted the vestigial buildSubwidgets hooks; T5's renames took 1 more off; tightened 150 -> 148 on 2026-07-15 to lock in a gain a later arc had already banked (fg critique surfaced it); 148 -> 147 on 2026-07-22 with the invalidation-privacy rename (the changed family left the public-query census); 147 -> 143 on 2026-07-22 with the extent+move pair fusion (_applyBounds/setBounds one-shots); 143 -> 132 on 2026-07-30 banking gains arc 3 had already landed without tightening (it re-homed the test-only members out of src into Fizzygum-tests' *TestSupport classes and retired the »>> region mechanism, deleting whole experimental classes — both take methods out of this census), surfaced by this gate's own NOTE; 132 -> 131 on 2026-08-04 (layout spec-family arc: the division-stack public face divisionBox() gained real external callers, leaving the self-only census); 131 -> 127 on 2026-08-05 (follow-ups arc close, locking a drift the gate's own NOTE had surfaced: editLayout gave ensureLoaded a real src caller — its allowlist entry deleted the same day — and earlier arcs' renames had already banked the rest); 127 -> 126 on 2026-08-17 (connector P8: SliderWdgt.updateSpecs became _updateSpecs once the scroll frame stopped PUSHING four numbers into its bars — this gate's own NOTE is what flagged that it had stopped being called from outside); 126 -> 125 on 2026-08-17 (connector P2: Widget.principalPin gained real external callers — the bind gesture asks a candidate TARGET for its principal pin, where before only exportedValue asked it of itself); 125 -> 124 on 2026-08-19 (graph-edges §4.3: PatchNodeWdgt.fireOutputToTarget folded into its one caller reactToTargetConnection — the wire self-heal made the _fireConnection chain effectful, and this gate's [U] reclassification surfaced that the indirection had always been self-only); 124 -> 123 on 2026-08-24 (pointer-events P2: ActivePointerWdgt.isThisPointerNonFloatDraggingSomething gained a real external caller — the pointercancel witness test asks the hand, from a macro, whether a non-float drag was live when the abort arrived); 123 -> 121 on 2026-08-26 (command-panel unification P4: the Draw palette re-based onto the toolbar family, dissolving the radio construction — RadioButtonsHolderWdgt.whichButtonSelected and PaintToolbarWdgt.isToolPressed were both @-self-only public queries and went with it); 121 -> 120 on 2026-10-16 (banking a gain the stuck-thumb-highlight arc landed on 2026-10-15 without tightening: SliderButtonWdgt now places its thumb from its slider's rangeSize(), so SliderWdgt.rangeSize gained a real external caller; this gate's own NOTE surfaced it. Two moves on 2026-08-26 cancel inside that span — ActivePointerWdgt.checkDraggingThreshold gained a reference from the finger-hold witness test while MacroToolkit.fingerMode was born @-self-only public); 120 -> 118 on 2026-10-18 (redesign W3: the Object Inspector's hand layout went with its two @-self-only public layout queries, layoutOwnPropsOnlyToggle and layoutLastLabelInHierarchy); 118 -> 116 on 2026-10-19 (redesign W4: TextWdgt.getParagraphs and getTextWrappingData gained a real external caller — the desktop-icon holder measures its caption's wrapped lines to size the label plate); 116 -> 115 on 2026-10-20 (redesign W5: DocumentViewportWdgt.getNormalParagraph gained real external callers — every document builds its paragraphs through it, the Docs Maker's starting paragraph and the welcome, how-to-save and sample documents included); 115 -> 113 on 2026-10-20 (redesign W6: Widget.calculateAlphaScaled gained a real external caller — macroBoxTransparencyAndColorChanging now asserts the alpha its prompt's OK gives the box by asking the product — and the toolkit's substring row lookup getTextMenuItemFromMenuByContains went, with its prefix siblings, when every test came to name a row by its exact label or by the widget it stands for); 113 -> 106 on 2026-10-21 (redesign G-B: the halo handles' and the layout chrome's hand-drawn art went with their @-self-only painters — HandleAppearance.drawArrow / drawHandle / handleWidgetRenderingHelper, LayoutSpacerWdgt.doPath / drawReplacerWidget / spacerWidgetRenderingHelper, SimpleDropletAppearance.drawAdditionalPartsOnBaseShape — the plates and their size-aware glyphs replacing them; 106 -> 104 on 2026-10-25 (save/restore-fidelity arc, banking a gain this gate's own NOTE surfaced: macro tests now ask a pane its catchesPointerAt / scrollToBottom / setScrollPolicy from outside — the nested-pane latch and the wheel-at-its-end witnesses among them — so those three left the self-only census and their allowlist entries went); 104 -> 101 on 2026-11-05 (hand-kept-lists §4.1: the templates window became TemplatesApp's one window, so TemplatesButtonWdgt's two @-self-only public helpers bringTemplatesWindowIntoView and positionTemplatesWindowAndRegisterIt went; the third was an earlier arc's gain left unbanked); 101 -> 99 on 2026-11-06 (typed-code saves: macroClassInspectorSaveRefusesCodeThatDoesNotCompile reads ButtonWdgt::triggerDoubleClick to assert a refused save left it alone, a real external reader; and two save tests' metadata NAME InspectorWdgt.applyPropertyEdit in prose, which this census counts because it reads strings, to see string dispatch -- applyPropertyEdit is still called only by @-self); 99 -> 113 on 2026-11-06 (typed-code-saves residue, archive/typed-code-saves-residue-plan.md §3: the census now reads the tests repo's CODE only -- the harness, the macro sources with their comments cut, and scripts/, which it never read -- not its metadata prose, reference-image records or manifests. 17 public queries that only prose or comments named join the self-only census, catchesPointerAt among them, whose 106 -> 104 banking above was that same mask; takeInventory, unregisterThisInstance and buildBaseWidgetClassContextMenu leave it, because scripts/ rigs really call them; and applyPropertyEdit stays outside it now for a real reason, the serialization rig's call, rather than the two sentences that name it); 113 -> 114 on 2026-11-06 (tests-repo readers, archive/tests-repo-readers-plan.md §3: R4 reads references by the one rule, lib/method-references.js, so a bare word -- a local, an object key -- and prose inside a string no longer count. 25 public queries that a local, a debug-log label or a CSS-ish string had hidden join the census; 24 are renamed _-tier -- LCLCodePreprocessor's 18 pipeline steps, StringWdgt's text-position pair, FridgeWdgt's two magnet queries, Widget.firstParentOwningMyShadow and the isContentSizing family -- and IconAppearance.circle stays here beside oval, its drawing-primitive family, whose tier is this residue's own question); tightened 114 -> 105 on 2026-11-12 (measured at the mixin mechanism's teardown, which the build's NOTE surfaced); 105 -> 104 on 2026-11-13 (banking a gain already in the tree when cleanups round 2 began — 104 measured at 5e657f92 — surfaced by fg critique during that loop's §3 unit); 104 -> 103 on 2026-11-18 (editing-residue U1: macroCaretStepsOverTheSmileyWhole asserts a crop by asking StringWdgt.searchLongestFittingTextByMultiCroppingIt from outside, a real external reader; this gate's own NOTE surfaced it); 103 -> 102 on 2026-11-21, banking a gain already landed (the gate's own NOTE line surfaced it); 102 -> 101 on 2026-11-22 (LayoutChromeWdgt.isLayoutChrome, an @-self-only public query, went: the layout chrome overrides the widget menu's division-cell step, Widget._addMyDivisionCellMenuEntries, with nothing instead); 101 -> 100 on 2026-12-03 (paint-app U5: GraphsPlotsChartsWdgt.seededRandom, an @-self-only public query, went with the plots' own seeded random -- each plot now draws its sample data from a SeededRandom of its own, the house's one seeded source); 100 -> 99 on 2026-12-06, banking a gain already in the tree before the pencil/toothpaste merge began (99 measured at f6b8e7e9, the census entry for entry the same with the merge applied), surfaced by this gate's own NOTE; 99 -> 97 on 2026-12-08, banking a gain already in the tree before the highlights plan began (97 measured at 9d976fa8, the census entry for entry the same with the plan's three units applied), surfaced by this gate's own NOTE; 97 -> 96 on 2026-12-21, banking a gain already in the tree before the marks-as-widgets plan's P9 began (the census, measured at 9782e623's source and tests, lists entry for entry what it lists with P9 applied), surfaced by this gate's own NOTE; 96 -> 95 on 2026-12-26 (Widget.isInForeground, a public query only its own class asked, is asked by a test: SystemTest_macroATooltipComesOfARest reads whether a window stands in front)
const ALLOWLIST = path.resolve(__dirname, 'kept-public-allowlist.txt');


let census;
try { census = runCensus(ROOTS); }
catch (e) { console.error('[call-separation] operational error: ' + e.message); process.exit(2); }

const problems = [];
const notes = [];

// ---------- [S] ----------
const hard = census.R1.filter(r => (r.calleeClass === 'SETTLING' || r.calleeClass === 'EFFECTFUL') && !r.sanctioned);
const sSettling = hard.filter(r => r.calleeClass === 'SETTLING');
const sEffectful = hard.filter(r => r.calleeClass === 'EFFECTFUL');
const sanctionedCount = census.R1.filter(r => (r.calleeClass === 'SETTLING' || r.calleeClass === 'EFFECTFUL') && r.sanctioned).length;

function checkRatchet(label, rows, baseline, describe, rule) {
  if (rows.length > baseline) {
    problems.push(rule(`[S] ${label}: ${rows.length} unsanctioned site(s) EXCEEDS the baseline ${baseline} — a private method newly self-calls a public ${describe}.`));
    for (const r of rows) problems.push(`    ${r.cls}.${r.caller} -> @${r.callee}  ${r.at}`);
  } else if (rows.length < baseline) {
    notes.push(`[S] ${label}: ${rows.length} < baseline ${baseline} — tighten BASELINE_S_${label} in check-call-separation.js to lock the gain.`);
  }
}
checkRatchet('SETTLING', sSettling, BASELINE_S_SETTLING, 'settling method (it opens a second flush)', (text) => rules.fired('S_SETTLING_SELF_CALL', text));
checkRatchet('EFFECTFUL', sEffectful, BASELINE_S_EFFECTFUL, 'effectful method', (text) => rules.fired('S_EFFECTFUL_SELF_CALL', text));

// ---------- [U] ----------
const allow = new Set(readAllowlist(ALLOWLIST).keys());
const candidates = census.R4.filter(r => !allow.has(r.name));
const uEff = candidates.filter(r => r.effectful);
const uQry = candidates.filter(r => !r.effectful);
// a STALE entry — no longer a self-only public method — excuses nothing today and would excuse the next
// self-only public method of that name, so it FAILS (STALE_ALLOWLIST_ENTRY)
const stale = [...allow].filter(n => !census.R4.some(r => r.name === n));
if (stale.length) {
  problems.push(`[U] ${stale.length} stale entr${stale.length === 1 ? 'y' : 'ies'} in buildSystem/kept-public-allowlist.txt (delete each):`);
  for (const n of stale) problems.push(rules.fired('U_STALE_ALLOWLIST_ENTRY', `    STALE_ALLOWLIST_ENTRY ${n} — no longer a self-only public method (it gained a reference that is not an @-self call, went _-tier, or was deleted)`));
}
if (uEff.length > BASELINE_U_EFFECTFUL) {
  problems.push(rules.fired('U_EFFECTFUL_SELF_ONLY', `[U] EFFECTFUL self-only public methods: ${uEff.length} EXCEEDS the baseline ${BASELINE_U_EFFECTFUL} — a NEW effectful public method is referenced only by @-self calls, i.e. nothing outside its class calls it.`));
  const newest = uEff.slice(0, 10).map(r => `${r.name} (${r.defs.slice(0, 3).join(', ')})`);
  problems.push(`    candidates include: ${newest.join('; ')}  — run  node ./buildSystem/census-public-private-calls.js --full  to identify the new one`);
} else if (uEff.length < BASELINE_U_EFFECTFUL) {
  notes.push(`[U] EFFECTFUL: ${uEff.length} < baseline ${BASELINE_U_EFFECTFUL} — tighten BASELINE_U_EFFECTFUL to lock the gain.`);
}
if (uQry.length > BASELINE_U_QUERY) {
  problems.push(rules.fired('U_QUERY_SELF_ONLY', `[U] QUERY self-only public methods: ${uQry.length} EXCEEDS the baseline ${BASELINE_U_QUERY} — a NEW public query is referenced only by @-self calls. Name it _-tier from the start (or allowlist a deliberate end-user method).`));
} else if (uQry.length < BASELINE_U_QUERY) {
  notes.push(`[U] QUERY: ${uQry.length} < baseline ${BASELINE_U_QUERY} — tighten BASELINE_U_QUERY to lock the gain.`);
}
const uMsg = `${uEff.length}/${BASELINE_U_EFFECTFUL} effectful + ${uQry.length}/${BASELINE_U_QUERY} query self-only public methods (${allow.size} allowlisted)`;

for (const n of notes) console.log('[call-separation] NOTE — ' + n);
if (problems.length) {
  console.error(`\n!!! call-separation gate FAILED:\n`);
  for (const p of problems) console.error('  ' + p);
  console.error('\nRules [S]/[U] — docs/archive/public-private-call-separation-plan.md; measurement: node ./buildSystem/census-public-private-calls.js');
  // after the whole report: [S]'s and [U] effectful's quiet fixes and the right answer, and the [U] query count — the
  // one BUDGET here, its baseline above zero — what its number holds back and when a raise is the answer
  // (lib/gate-advice.js); a stale entry's own line says to delete it
  const advised = advisedAmong(rules.gate, rules.firedIds);
  if (advised.length) { console.error(''); for (const l of adviceLines(rules.gate, advised)) console.error(l); }
  process.exit(1);
}
console.log(`[call-separation] OK — [S] ${sSettling.length}/${BASELINE_S_SETTLING} settling + ${sEffectful.length}/${BASELINE_S_EFFECTFUL} effectful unsanctioned private->public sites (${sanctionedCount} sanctioned); [U] ${uMsg}.`);
process.exit(0);

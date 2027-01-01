#!/usr/bin/env node
'use strict';
/*
 * check-layering.js — build-time flow-soundness gate for the self-settling public
 * geometry methods (docs/archive/deferred-layout-16-macro-breakages.md / the self-settling-methods design).
 *
 * THE CONSTRAINTS (program-flow soundness, not state invariants)
 *   A) A LOW-LEVEL method (name starting raw / _ / __ , ending NoSettle, or one of
 *      _reLayout / _positionAndResizeChildren / _reLayoutScrollbars) must NOT call a public
 *      geometry setter, a SINGLE-settling text setter (setText / setFontSize / setFontName /
 *      setBold / setItalic / toggleIsPassword), or recalculateLayouts.
 *      Low-level code mutates immediately (raw pixels / the _ and __ private tiers) and must never reach UP into the
 *      public, self-flushing layer. (The text setters self-settle via the single _settleLayoutsAfter,
 *      so reaching one from a layout pass throws the flow-violation — AxisWdgt._reLayout once called
 *      setText for its tick labels; it now uses the non-settling _setTextNoSettle core.)
 *      [A] and [G] below are one rule in two halves, and both take ONE sanctioned form, per LINE and COUNTED: a call
 *      on a line carrying `# settling-call-sanctioned: <why>` (or under it, alone on the comment line(s) directly
 *      above, no blank line between) is excused — a self-settling call a low-level method makes where no settle or pass is open (at event
 *      time, from a press's hook, a catch path, the cycle's own reconciler), or on a receiver of a plain class. Everything
 *      else in the method is still judged, recalculateLayouts always. Two guards hold it: the calls it excuses, each one
 *      counted, are a BUDGET held at SETTLING_CALL_MARKER_CEILING (AG_MARKER_COUNT_ABOVE_CEILING), and a marker whose
 *      line makes no settling call [A] or [G] judges fails as stale (AG_STALE_MARKER). A marker with no reason excuses
 *      nothing, and it is the one form either half takes. A member named and tested for presence (`x.close?` closing
 *      its expression) is no call to either half, nor to [C] or [T]; a soak call (`x.close?()`, `x.close? arg`,
 *      `x.close? if …`) is one.
 *   B) recalculateLayouts() may be called ONLY from doOneCycle (the frame), the settle tier
 *      _settleLayoutsAfter (the public-setter flush), and the reactive-connection settle lane
 *      _settleLayoutsAfterOrJoinEnclosingPass (which OPENS a settle just like _settleLayoutsAfter on a
 *      cascade's first hop — rule [P] / connection-cascade-settle-fix-plan.md) — and the oracles RECALC_ORACLES names (the
 *      harness's paint-truthfulness audit, which completes the frame it observes). Nowhere else.
 *   C) A public geometry setter must NOT call another public geometry setter (that would
 *      flush more than once per logical mutation).
 *   G) A LOW-LEVEL method must NOT directly call a STRUCTURAL self-settling wrapper -- add's siblings
 *      destroy / close / fullDestroy / createReference / grab / drop / slideBackTo / setLabel /
 *      _buildAndConnectChildren / ... : every method that self-settles via _settleLayoutsAfter. It must
 *      reach the _<name>NoSettle CORE instead (the "cores call cores" discipline, made static). The
 *      wrapper set is DISCOVERED structurally (not hand-listed); `add` and collapse/unCollapse are
 *      deliberately excluded -- see the [G] block lower down for why. [G] is the structural-wrapper
 *      extension of [A] (which covers the geometry/text setters + recalc).
 *   H) (WARNING, non-fatal) A method that self-settles via @_settleLayoutsAfter should be a THIN public
 *      wrapper -- a GUARD return (`return` / `return if|unless …`) BEFORE the settle is an early-return that
 *      almost always belongs INSIDE the _<name>NoSettle core (so the wrapper is a pure settle and the
 *      "already in this state" skip is not split across wrapper + core). Surfaced as a WARNING (the build
 *      still passes); bless a deliberate pre-settle guard with `# early-return-sanctioned: <why>`.
 *
 * WHY A LINT (not only the runtime guards): the runtime re-entrancy guards
 * (_inLayoutMutation, _recalculatingLayouts) throw on the DANGEROUS dynamic cases
 * (nesting / re-entrant flush), but only on paths the tests exercise. This gate is the
 * EXHAUSTIVE, preventive check across ALL shipped source — and, unlike a runtime token,
 * it cannot be spoofed.
 *
 * HOW: a heuristic line scanner. It reads each line's bare code (lib/coffee-mask.js: comments and
 * every literal's contents blanked) so the call-detecting regexes never match a method name that
 * merely appears in a throw message or a comment; it groups lines into 2-space-indent methods. Call detection
 * keys off the leading `@`/`.` and the LOWERCASE public name, so `@setExtent`/`.moveTo`
 * match while the low-level `@_applyExtent`/`@_applyMoveTo`/`@_commitBounds` do NOT.
 *
 * Exit codes: 0 = clean, 1 = layering violation(s), 2 = operational error.
 * Run from the Fizzygum/ repo root (build_it_please.sh does this):
 *   node ./buildSystem/check-layering.js [--src=DIR] [--tests-repo=DIR] [--tests-dir=DIR]
 * It reads the compiled sources (lib/source-files.js compiledFiles: src/ and the tests repo's harness). The rails
 * check another src tree, another tests repo, or another tests dir for [D]'s macro half (default: the tests repo's
 * tests/) — a copy carrying a plant. Paths are keyed `src/…` from whichever src tree it reads (`harness/…` for a
 * harness file), so USERLAND_FILES and the canvas-extension exemption hold on a copy.
 * That every rule BITES — each violation template, each stale-table rule, each sanctioned form passing — is proven on
 * every build by check-layering-selftest.js.
 */

const fs = require('fs');
const path = require('path');
const { rejectUnknownArgs, rejectPositionalArgs, dirArg } = require('./lib/cli-args');
const { compiledFiles, sourceRoots, sourceName, SOURCE_RAILS } = require('./lib/source-files');
const rules = require('./lib/gate-rules').forGate(__filename);
const { adviceLines, advisedAmong } = require('./lib/gate-advice');
const { commandFiles } = require('./lib/tests-repo-code');
const { testMacroSourcesIn, verbMacroSourcesIn } = require('./lib/macro-sources');

const ARGV = process.argv.slice(2);
rejectUnknownArgs(ARGV, [...SOURCE_RAILS, '--tests-dir='], 'check-layering');
rejectPositionalArgs(ARGV, 'check-layering', 'a src tree is named with --src=DIR, a tests dir with --tests-dir=DIR');
const ROOTS = sourceRoots(ARGV, 'check-layering');
const SRC = ROOTS.src;
// a src file's key: `src/<path under the tree>`, the same whichever tree is read (USERLAND_FILES, CANVAS_EXT_FILE); a
// harness file's `harness/<path>` (lib/source-files.js sourceName)
const srcKey = (file) => sourceName(file, ROOTS, 'src/');

// The names the rules key on are READ, never spelled here: the settling setters (lib/settling-setters.js), the
// settle tiers (lib/settle-tiers.js) and the immediate geometry mutators (lib/immediate-mutators.js); the repaint
// verbs are read the same way, by rule [I] below. Each library throws when its family is not where it reads it —
// a hand list goes on matching the old names after a rename, and a rule keyed on a matcher that matches nothing
// passes in silence — and this gate reports the throw as an operational error.
let SETTERS, TIERS, MUTATORS;
try {
  SETTERS = require('./lib/settling-setters').settlingSetters(ROOTS);
  TIERS = require('./lib/settle-tiers').settleTiers(SRC);
  MUTATORS = require('./lib/immediate-mutators').immediateMutators(ROOTS);
} catch (e) { console.error('check-layering: operational error:', e.message); process.exit(2); }

// The public GEOMETRY setters: Widget's self-settling faces of its `_apply<Geom>` corners (setExtent, moveTo,
// setBounds, setWidth, setHeight — lib/settling-setters.js states the rule). Widget's other settling setters
// (moveWithin, setMaxDim, setRotationDegrees, setScaleFactor) face no apply corner, so they are not here: rule
// [G] discovers them as settling wrappers, which keeps them out of [C] — moveWithin settles over its own
// _moveWithinNoSettle core, never through moveTo.
const PUBLIC_SETTERS = SETTERS.geometry;
// a call to a public setter: leading @ or . then the lowercase public name (the _-prefixed low-level mutators
// — _applyExtent / __commitExtent / etc. — don't match: the leading underscore sits between the @/. and the verb).
const PUB_CALL = new RegExp('[@.]\\s*(' + PUBLIC_SETTERS.join('|') + ')\\b');
// R2 carve-out: the public mover moveTo shares its name with the HTML5 canvas context.moveTo (~560 draw
// call-sites + @moveTo in the canvas extensions). PUB_CALL is receiver-blind, so a moveTo match is IGNORED
// (in checkFile) when it is a canvas call -- a canvas receiver, or one of the boot canvas-extension files.
const CANVAS_MOVETO = /\b(context|pctx|backBufferContext|aContext|ctx)\s*\.\s*moveTo\b/;
const CANVAS_EXT_FILE = /boot[\/\\]extensions[\/\\].*[Cc]anvas/;
// The SINGLE-settling text setters: StringWdgt's self-settling `set<X>`/`toggle<X>` methods (setText,
// setFontSize, setFontName, setBold, setItalic, toggleIsPassword — lib/settling-setters.js). Each
// self-settles via _settleLayoutsAfter, so being reached from a layout pass / another settle throws the
// flow-violation. Low-level code that must set text uses the NON-settling core (_setTextNoSettle) or a raw
// setter. NB sizeToTextAndDisableFitting is not in THIS list (it sets no text property) but it is NOT a free
// pass: it self-settles via the SINGLE tier, so rule [G] discovers it as a structural wrapper and forbids
// low-level code from calling it (low-level code uses the core _sizeToTextAndDisableFittingNoSettle). The
// `[@.]\s*` anchor + `\b` make `@setText`/`.setText` match while `@_setTextNoSettle`/`._setTextNoSettle` (the
// cores, leading `_`) and `setTextLineWrapping` do NOT.
const TEXT_SETTERS = SETTERS.text;
const TEXT_SETTER_CALL = new RegExp('[@.]\\s*(' + TEXT_SETTERS.join('|') + ')\\b');
const RECALC_CALL = /[@.]\s*recalculateLayouts\b/;            // @recalculateLayouts / world.recalculateLayouts
const INVALIDATE_CALL = /[@.]\s*_invalidateLayout\b/;         // @_invalidateLayout / x._invalidateLayout
const VALVE_CALL = /[@.]\s*_scheduleRelayoutRespectingPhase\b/;  // the phase-valve — [E]-banned in immediate mutators except the ONE sanctioned Widget._applyExtent composite valve
// [F] a CONTAINER-refit apply CALL (excludes _reLayoutSelf — see the [F] rule note by the check below). The
// trailing (?!\?) skips the `?._reLayoutChildren?` EXISTENCE-CHECK guards (e.g. `return unless @parent?._reLayoutChildren?`)
// — those test for the method, they don't apply it; a real apply is `()`-called or paren-less-arg-called, never `?`-tested.
// The SECOND lookahead skips a method-REFERENCE COMPARISON (`@_reLayout != Widget::_reLayout` — the
// implementsDeferredLayout idiom for "does the subclass override _reLayout"): a comparison / `is` / `isnt`
// right after the name means it is being compared AS A VALUE, not applied. (A real apply is never compared.)
const APPLY_CALL = /[@.]\s*(_reLayoutChildren|_positionAndResizeChildren|_reLayoutScrollbars|_reLayoutBar|_reLayout)\b(?!\?)(?!\s*(?:[!=]=|[<>]=?|is\b|isnt\b))/;
const SANCTION_MARKER = 'layout-apply-sanctioned';        // the conscious-sign-off comment marker for [F]
const PUBLIC_SET = new Set(PUBLIC_SETTERS);
// The methods that legitimately drive recalculateLayouts(): the frame (doOneCycle) and every settle TIER read
// from Widget (lib/settle-tiers.js) — the public-setter flush (_settleLayoutsAfter) and the reactive-connection
// lane (_settleLayoutsAfterOrJoinEnclosingPass — it OPENS a settle exactly like _settleLayoutsAfter when it is the
// first hop of a cascade; see rule [P] and docs/archive/connection-cascade-settle-fix-plan.md) — and the ORACLES outside
// the world, RECALC_ORACLES: the harness's paint-truthfulness audit (AutomatorPlayer._checkPaintTruthfulness) completes
// the frame it observes, the layout flush doOneCycle would run, before it baselines the canvas. An oracle that drives no
// flush this run is a stale entry (B_STALE_RECALC_ORACLE): left in place it would excuse whatever future method reuses
// the name. Everything else is [A]/[B].
const RECALC_ORACLES = new Set(['_checkPaintTruthfulness']);
const RECALC_WHITELIST = new Set(['doOneCycle', ...TIERS.all, ...RECALC_ORACLES]);

const isLowLevel = (name) =>
  // (no /^raw[A-Z]/, /^silent/ or /^fullRaw/ arm: zero raw*/silent*/fullRaw* method DEFS exist in the compiled
  //  sources — the geometry/structural families sit on the _/__ tiers (§6/§3d) and rule [M] bans them from
  //  reappearing; a raw* name that remains in the compiled sources is a local or a field, never a method.)
  /^_/.test(name) ||        // leading-underscore = private (incl. __ and the re-layout machinery
                            // _positionAndResizeChildren / _reLayoutScrollbars / _reLayoutChildrenAndScrollbars /
                            // _reLayoutChildren / _reLayoutSelf / _reLayoutDesktop / _amIDirectlyInside*)
  /NoSettle$/.test(name);    // the _xxxNoSettle cores (do the mutation, no settle)
// NB the old `|| /Layout$/.test(name)` arm was REMOVED (lint-ratchet C4, 2026-06-25): after the
// layout-method-family rename every real layout pass is _reLayout*-prefixed (already caught by /^_/
// above), so /Layout$/ only ever matched NON-pass methods whose name ends in "Layout" -- the queries
// implementsDeferredLayout / countOfChildrenInHorizontalStackLayout and the menu actions
// newParentChoiceWithHorizLayout / attachWithHorizLayout -- mis-classifying them as low-level.
// (Widget.implementsDeferredLayout's `@_reLayout != Widget::_reLayout` is a reference comparison,
// handled by APPLY_CALL's comparison lookahead above, so it is not a false [F] off-settle-apply hit.)

// [E] the flow rule (task #17): an IMMEDIATE geometry mutator (the apply-2x2 corners + convenience movers)
// must only MUTATE geometry, never SCHEDULE a (re-)layout. Scheduling (_invalidateLayout) is the public
// self-settling tier's job; an apply corner that invalidates lets "applying a layout" re-trigger
// "scheduling a layout", re-dirtying a container DURING its own layout pass -> the recalculate-
// Layouts until-loop never converges (the Phase 3b Slice 2 freeze that hung 9/12 desktop apps).
// NB this is NARROWER than isLowLevel on purpose: a _private / *NoSettle / *Layout method legitimately
// drives layout (and may invalidate other widgets), so it is NOT covered by rule E.
//
// COMPLETENESS (deferred-layout capstone, 2026-06-21): the immediate-mutator boundary is now fully
// closed, and this SCHEDULE rule is the whole of what needs LINTING. The other freeze vector -- an
// immediate mutator triggering a CLIMB (re-fitting its ancestors up the tree) -- was eliminated not by
// a lint but by deferring the re-fit seam (_announceGeometryChangeToContainer enqueues/invalidates
// the container; its synchronous childGeometryChanged climb arm was retired and that orphaned method
// deleted). What an immediate mutator legitimately MAY do is APPLY a re-fit synchronously IN PLACE -- a
// TERMINAL, single-container apply (TextWdgt._applyExtent->@_reLayoutSelf, StretchablePanelWdgt.
// _applyExtent->@_reLayout, ViewportWdgt/VerticalStackPanelWdgt._applyExtent->@_reLayoutChildren). Those
// applies are SANCTIONED (see those overrides' comments) -- only the SCHEDULE below is forbidden.
// Forbidding the _reLayoutChildren apply by name was assessed and DECLINED as cosmetic: it does the
// identical work to the blessed _reLayoutSelf/_reLayout applies, so a name-based ban would just force a
// DRY-breaking inline. (deferred-layout-capstone-execution-plan.md, Part B.)
//
// NAME-COVERAGE invariant (lint-ratchet Phase 2, 2026-06-25; kept current through the §6-5 mutator sweep, 2026-06-29):
// every method that writes geometry immediately is recognizably LOW-LEVEL and named in the apply 2x2 family -- an
// _apply* (or its _apply*Base override-bypass twin) / _commitBounds CORNER, or a _move* / _setWidthSizeHeightAccordingly /
// _resizeToWithoutSpacing CONVENIENCE (the corners and conveniences [E] covers, the SCHEDULE ban below), or a
// __commit* LEAF (covered by the STRONGER [I] no-orchestration ban, which subsumes the schedule ban). The
// structural silent* setters were renamed to the __hide/__addShadow/__add LEAVES (§3d/B13), now [I]-governed. None is
// innocent-named, so [E]/[I] have no blind spot. The only non-low-level methods touching the cache-break are
// constructor (@bounds init, not a mutation), _destroyNoSettle and removeFromTree (teardown / structural-removal
// cache hygiene -- neither writes geometry; removeFromTree is a structural op that legitimately schedules). No escapee.
// The names are the NAMED groups of lib/immediate-mutators.js, which holds every entry to a method defined in src
// and every Widget `_apply*`/`_commit*` method to a group (stale ⇒ operational error above). The predicate reads the
// two groups it means; it deliberately EXCLUDES the bypassTwins (`_apply*Base`, the top-down arrange's override-bypass
// primitives) and the commitCorners (the silent `_commitBounds`), which [E] has never covered.
const isImmediateMutator = (name) =>
  MUTATORS.polymorphicApplies.includes(name) ||   // the polymorphic apply corners `_apply<Geom>`, the arrange engine's box commit `_applyGrantedBounds` among them
  MUTATORS.conveniences.includes(name);           // the convenience movers / setters / resizer (`_move*`, `_setWidthSizeHeightAccordingly`, `_resizeToWithoutSpacing`)
// (the __commit* leaves are deliberately NOT matched here -- rule [I] governs them more strictly.)

// [D] macro hygiene: a SystemTest macro must drive the world through the PUBLIC widget methods ONLY -- never
// the framework's private (_) surface, nor the immediate-mutator geometry methods (the _apply*/_commit*/__commit*
// corners + leaves [incl. the ex-silent* __hide/__addShadow/__add structural leaves], the _move*/_set*/_resize* movers).
// A HARD ban: its one escape is a LINE marked `# macro-private-call-sanctioned: <why>` (MACRO_SANCTION below), for
// a line that READS or WRAPS a private member as an oracle or a spy, never one that drives the world. Two reasons: (1) the low-level geometry setters bypass the layout settle,
// so a macro poking one on an ATTACHED widget leaks an off-settle container re-fit onto the per-frame
// end-of-cycle flush (the end-of-cycle drawdown); (2) a macro reaching past the public methods is testing
// by a route no user takes instead of the surface a user actually drives. This is also the gate that catches the
// original 16-macro private-call mess.
//
// The one historical carve-out -- the construction "measure-and-size" read-back (size a soft-wrapping text
// to its wrapped HEIGHT at a chosen WIDTH: __commitWidth W -> measure -> __commitHeight) -- is now
// CLOSED. The fix is to ATTACH the widget FIRST (to its end destination, or the desktop) and use the PUBLIC
// setters: an attached setWidth SELF-SETTLES, so the text wraps in place and its height is then readable,
// then setHeight (or just let the container fit it). The orphan-before-add trick existed only to avoid a
// settle during construction; attaching first makes the settle legitimate. (If some public geometry method
// genuinely cannot work on an orphan, it should THROW on an orphan rather than invite a raw workaround.)
//
// Scope: BOTH the test macros (the macro sources of every test's command file, as the page compiles them --
// lib/tests-repo-code.js's commandFiles, lib/macro-sources.js's testMacroSourcesIn) AND the shared macro VERBS -- every
// `Macro.fromString` literal of src (verbMacroSourcesIn), the text alone (the L1/L2 toolkit METHODS around MacroToolkit's
// are framework code that legitimately uses the low-level methods).
const MACROS_DIR = dirArg(ARGV, '--tests-dir=', path.join(ROOTS.testsRepo, 'tests'), 'check-layering');
const MACRO_FORBIDDEN_CALL = /[@.]\s*(_[A-Za-z]\w*|raw[A-Z]\w*)\b/;
const MACRO_SANCTION = /#\s*macro-private-call-sanctioned:\s*\S/;   // [D] exemption marker, reason required  // renamed geometry mutators + the ex-silent* structural leaves (__hide/__addShadow/__add) are now _-prefixed (caught by _[A-Za-z]); raw* = the pixel methods, still macro-forbidden. (the dead fullRaw\w* and silent\w* arms were dropped with the §6-5 / §3d renames.)

// [G] the STRUCTURAL self-settling-wrapper rule (the deferred-layout "cores call cores" discipline,
// made static). [A] above forbids a low-level method from DIRECTLY calling the 5 geometry setters /
// the single-settling text setters / recalculateLayouts -- a closed, hand-listed set. The SAME
// re-entrancy hazard exists for the STRUCTURAL self-settling wrappers (destroy / close / fullDestroy /
// createReference / grab / drop / slideBackTo / setLabel / _buildAndConnectChildren / ...): each routes
// through the single-mutation settle tier _settleLayoutsAfter, so reaching one from inside a layout pass
// / a *NoSettle core / a raw setter re-enters the flush and hits the runtime throw (Widget.coffee, in
// _settleLayoutsAfter). Low-level code must call the matching _<name>NoSettle CORE, never the wrapper.
//
// The wrapper set is DISCOVERED structurally (discoverSettlingWrappers: every method whose body calls
// @_settleLayoutsAfter), never hand-listed -- so a NEW single-settling wrapper is auto-covered. Only the
// SINGLE-mutation tier counts: SETTLE_CALL matches _settleLayoutsAfter only, the sole settle wrapper. Two
// name groups are excluded (a name line-scanner cannot cover them -- documented so they are a reasoned
// boundary, not a silent gap):
//   * the geometry/text setters -- [A] already reports them, with a sharper message.
//   * `add` -- only its MEMBER form `.add` is excluded: it shares a name with Point#add / Rectangle#add
//     (vector arithmetic, ubiquitous in layout math: `@topLeft().add pt`), and a name scanner cannot tell
//     a Widget structural add from a Point add on an expression without type inference (29 of 35 census
//     hits were Point#add). But the SELF form `@add` IS covered (SELF_ADD_CALL below): inside a Widget
//     method `@` is unambiguously a Widget, so `@add child` is always Widget.add -- the one add shape a
//     scanner CAN attribute, and the most important hole to close (a future *NoSettle core doing @add).
//     (The orphan guard + runtime throw remain the backstop for the `.add` member form and for
//     construction-time add() on an orphan.)
//   * `save` -- it shares its name with the canvas context's `ctx.save()`, which every paint method calls
//     beside its `ctx.restore()`, and a name scanner cannot tell a canvas's save from a widget's without type
//     inference. ONE widget method named `save` settles: a member editor's (MemberEditorWdgt.save, its Save
//     button's action, which shows a stored value again inside its own settle); on 2026-11-25 all 26 census
//     hits of the name in low-level code were `ctx.save()`. A top-level gesture's action, it has no caller in
//     low-level code to guard; excluded by the owner's ruling of that day, as `add` is, a reasoned boundary.
// (collapse / unCollapse USED to be excluded here -- they appeared in layout passes
// [FrameWdgt._positionAndResizeChildren's editButton / internalExternalSwitchButton;
// HorizontalMenuPanelWdgt._reLayoutSelf]. The end-of-cycle-flush drawdown convert (2026-06-25) routed those
// layout-pass call-sites to the idempotent _collapseNoSettle / _unCollapseNoSettle cores, so [G] now COVERS
// collapse / unCollapse like any other wrapper -- the discrete-handler callers [Un/CollapseIconButtonWdgt,
// BasementOpenerWdgt] are non-low-level and correctly keep the public self-settling form.)
//
// The TRANSITIVE closure of [G] (forbid low-level code from REACHING a wrapper by ANY call path) was
// prototyped and REJECTED: a name-based backward-reachability fixpoint balloons to ~720-870 names / ~500-710
// hits, because `constructor` (-> _buildAndConnectChildren -> add) is a hub reached by `new @constructor`
// and `@constructor.name` everywhere, and the raw setters / *NoSettle cores themselves land in the set --
// so it flags the very "cores call cores" pattern it exists to bless. Name-based reachability cannot model
// the orphan guard (a receiver's attached-ness is dynamic), so this DIRECT rule is the maximal SOUND static
// check; the runtime throw stays the backstop for the transitive/dynamic cases (and for `add`).
// A deliberate, sound call — reached where no settle or pass is open — carries the settling-call marker [A] and [G]
// share, on its line (the header's [A] paragraph).
const SETTLE_CALL = new RegExp('[@.]\\s*' + TIERS.single + '\\b');   // the SINGLE-mutation tier only (_settleLayoutsAfter, read from Widget by lib/settle-tiers.js; `\b` keeps the join lane out)
const CALLBACK_HOOK = /^_(reactTo|before)[A-Z]/;            // [J] a notification hook -- settle-neutral by convention (layering/naming convention §3)
// The REPAINT verbs (_changed / _fullChanged / _fullChangedIncludingShadowOwner today) are READ from Widget's own
// definitions by lib/repaint-verbs.js, never spelled here: a hand list goes on matching the old names after a rename,
// and a pattern that matches nothing makes rules [I] and [K] pass in silence. The module throws when it finds the
// family gone, which this gate reports as an operational error.
let REPAINT_VERBS;
try { REPAINT_VERBS = require('./lib/repaint-verbs').repaintVerbAlternation(SRC); }
catch (e) { console.error('check-layering: operational error:', e.message); process.exit(2); }
// [I] the orchestration verbs a __ LEAF must not @-self-call: the re-fit seam (_reFitContainer* valve + _announce* announce-up), a
// react step (_reLayout\w* = _reLayoutSelf/_reLayoutChildren*/_reLayoutScrollbars/_reLayout; the repaint verbs),
// a schedule/settle (_invalidateLayout/recalculateLayouts/_settleLayoutsAfter*), or a public setter (PUBLIC_SETTERS). Scoped to
// @-self (a .-receiver can't be typed -- like SELF_ADD_CALL); the runtime audit covers dynamic dispatch.
// _reFitContainer* = the phase valve; _announce* = the announce-up seam (§9.4, ex _reFitContainerAfterRawGeometryChange / _refreshScrollPanelWdgtOrVerticalStackIfIamInIt).
const LEAF_FORBIDDEN = new RegExp('@\\s*(_reFitContainer\\w*|_announce\\w*|_reLayout\\w*|_invalidateLayout|recalculateLayouts|'
  + TIERS.all.join('|') + '|' + REPAINT_VERBS + '|' + PUBLIC_SETTERS.join('|') + ')\\b');   // the settle tiers: every one Widget defines (lib/settle-tiers.js)

// [K] the 2x2 apply-family NAME-CONSISTENCY corners (layering/naming convention §2/§4). Since the *AndNotify rename
// (Tier B, 2026-07-02) the axis is REACT × DISPATCH: the polymorphic _apply<Geom> (ex *AndNotify) is the override
// DISPATCH POINT, and its _apply<Geom>Base twin is the override-BYPASS primitive the top-down arrange uses for leaf
// children. We enforce the STATICALLY-SOUND negative that survives post-seam-deletion (in checkFile below): a _apply*Base
// bypass twin reacts only -- it must NOT fire the container re-fit seam (_reFitContainer* valve; the _announce* announce-up
// half is dead, deleted 2026-07-01 -- rule [N]) NOR DISPATCH to its polymorphic _apply* sibling (routing an arrange apply
// back through the very override the twin exists to bypass -- e.g. ClippingWdgt._applyMoveBy, the
// override _applyMoveByBase must skip). The old "*AndNotify REACHES the seam" POSITIVE is retired with the seam (it was
// the RUNTIME auditTierAndApplyNaming's job; the settle-time up-edge replaced the seam). The commit half holds the
// silent commit corner (_commitBounds: no repaint, no self-relayout) to not REACTING; its reacting sibling is the
// polymorphic box commit _applyGrantedBounds. Scoped to the 2x2 CORNERS only: the convenience movers/setters
// (_move*/_set*/_resize*) delegate to a polymorphic _apply* corner freely, so they are NOT subjects. The corners are
// the groups of lib/immediate-mutators.js (asserted against src there), read by membership, never by name shape.
//   THE NAME HALF: the corners' words are theirs alone. A method of ANY class named `_apply…`, `_commit…` or
// `__commit…` that no group claims is a finding at its header (K_UNCLAIMED_CORNER, MUTATORS.isUnclaimedCornerName): the
// rules above and the tier-naming audit judge a method by these names, so a method that takes the words without
// being a corner is judged by none of them here and refused by that audit at run time, which only the gauntlet plays.
// It covers the retired `_apply*AndNotify` suffix too: no group claims such a name.
const BYPASS_TWINS = new Set(MUTATORS.bypassTwins);           // the override-bypass _apply*Base twins
const COMMIT_CORNERS = new Set(MUTATORS.commitCorners);       // the silent commit corner
const APPLY_CORNER = new Set([...MUTATORS.polymorphicApplies, ...BYPASS_TWINS, ...COMMIT_CORNERS]);   // the polymorphic applies | the bypass twins | the commit corner
const K_SEAM_CALL  = /@\s*(_reFitContainer\w*|_announce\w*)\b/;   // the up-notify seam (the DISPATCH-axis negative): _reFitContainer* valve + the _announce* announce-up (dead, deleted 2026-07-01)
const K_REACT_CALL = new RegExp('@\\s*(' + REPAINT_VERBS + '|_reLayout\\w*|_positionAndResizeChildren)\\b');   // repaint (the derived verbs, see [I]) / self- or child-relayout (the REACT axis)
const K_POLY_APPLY = new RegExp('[@.]\\s*(' + MUTATORS.polymorphicApplies.join('|') + ')(?![A-Za-z])');   // a call to a polymorphic apply corner (NOT an _apply*Base twin: the lookahead) — routing an arrange apply back through the override it bypasses
// hand-list-sanctioned: G_STALE_WRAPPER_EXCLUDED (this gate fails an entry no src class defines as a settling method)
const WRAPPER_EXCLUDED = new Set(['add', 'save']);   // see the [G] block above (collapse/unCollapse folded in once the layout passes routed to their cores); an entry no src class defines as a SETTLING method removes nothing from the wrapper set and FAILS as stale (STALE_ALLOWLIST_ENTRY)
const SELF_ADD_CALL = /@\s*add\b/;        // [G] the unambiguous structural add: @add (self == Widget.add inside a Widget
                                          // method). \b excludes @addMany / @addInPseudoRandomPosition; the leading @ (not .)
                                          // excludes the Point#add-ambiguous member form @expr().add / pt.add / @_addNoSettle.
const EARLY_RETURN_MARKER = 'early-return-sanctioned';      // the [H] per-method conscious sign-off (mirrors [F])
// [A] and [G]'s one per-LINE sanctioned form (the header's [A] paragraph): on the call's line, or alone on the comment
// line(s) directly above it, consumed by the next line holding code; a blank line between leaves it marking nothing,
// so it is stale. Only the marker WITH a reason excuses, and it excuses that line's [A] setter and [G] wrapper/@add
// calls, every one of them, never A_RECALC.
// A member NAMED and tested for presence, not called: `x.name?` closing its expression (`wdgt.scrolledBy?`, `if x.close?
// and …`) — what follows the `?` can only end or continue the test, never begin an argument. A soak call (`x.name?()`,
// `x.name? arg`) and a soak access (`x.name?.y`) still reach the member, so they are still judged; so is `x.name? if …`
// and `x.name? unless …`, since an inline if can be the argument (`w.setText? if c then "a" else "b"` calls setText).
const PRESENCE_TEST_AFTER = /^\?\s*(?:$|[)\]},;]|(?:and|or|then|is|isnt)\b|&&|\|\||[!=]=)/;
// every CALL a one-match call regex finds on a line, in order (its global twin, made once per regex): a match that is a
// presence test is none
const GLOBAL_FORMS = new Map();
const everyCall = (code, re) => {
  if (!re) return [];
  if (!GLOBAL_FORMS.has(re)) GLOBAL_FORMS.set(re, new RegExp(re.source, re.flags + 'g'));
  return [...code.matchAll(GLOBAL_FORMS.get(re))].filter((m) => !PRESENCE_TEST_AFTER.test(code.slice(m.index + m[0].length)));
};
const SETTLING_CALL_MARKER = 'settling-call-sanctioned';
const SETTLING_CALL_SANCTION = /#\s*settling-call-sanctioned:\s*\S/;
// the calls the marker excuses, each one counted, a BUDGET and a tripwire (docs/architecture/lint-and-static-checks.md §3b): a new marked
// call raises this number in the same change, its dated reason beside it naming the member and the path that reaches
// it. Seeded 7 on 2026-11-22 under the owner's ruling of that day: CaretWdgt._bringTextAndCaretToState (the undo/redo
// restore) and _deleteSelectionOrCharacter (Backspace and Delete), each driving its target's own public text setter; the font
// tools' _actOn (IncreaseFontSize, DecreaseFontSize, FormatAsCode: the subject's own style setter, a text's or a
// SheetCellStyle's, settles it); InertIconHolderWdgt._takePictureOf (sizing the free-floating widget it is handed, so
// its children are re-laid before the shot); SliderInCellButtonWdgt._actOn ([G]: a SheetCellStyle's plain enterSource,
// which its sheet settles). Each is reached outside any settle or pass: from a press or a key (the icon holder also
// from a script).
// Raised 7 -> 19 on 2026-11-23 under the same ruling: [G]'s per-method sign-off retired onto this marker, so the
// measurement widened and no call is new — the world's per-cycle highlight reconciler of the time (between its
// layout flush and its paint; deleted 2026-12-08, its highlights now records no widget holds) and _softResetWorld (the error recovery, and resetWorld's first step);
// BinOpenerWdgt._activateMyTile; ShortcutWdgt._bringUpReferencedWidgetNow (a tile press or the "Edit script" row, or
// its referent's part arriving); Widget._resolvePickUpFigure and _runningAPersonsCode; InspectorWdgt and
// ClassInspectorWdgt._notifyOfEdit; ElasticWindowCreatorButtonWdgt and GlassBoxTopWdgt._createWidgetToBeHandled;
// OverflowChevronButtonWdgt._miniatureOf; the harness's AutomatorPlayer._takeTestStartStep (the cycle's replay
// station). Each of their settles is reached where none is open. The old sign-off also covered three self-calls of the
// caller's own thin wraps, in FolderWindowWdgt's and MakerDocumentWdgt's close-from-bar hooks: those take their own
// close and destroy cores inside one settle, and no marker.
// Lowered 19 -> 18 on 2026-11-23 (toolbar-template-one-size Phase 2): GlassBoxTopWdgt._createWidgetToBeHandled asks its
// cell for the copy it hands out (GlassBoxBottomWdgt.copyOfToolToHandOut, a public method), so its marked fullCopy goes.
// Unchanged at 18 on 2026-11-24: the two inspectors' _notifyOfEdit, and their two marked calls with them, are
// MemberRef's and ClassMemberRef's (an inspector's edit steps are its member reference's).
// Raised 18 -> 19 on 2026-11-30 (inspector browser U12, the find): the trail's reveal (InspectorBrowserWdgt._revealLevel)
// is shared by a press on a trail step and by every find's walk, so it is private, and its revealColumn call carries the
// marker; it is reached at event time (the step's press, the find's prompt OK or menu row) or at a lazy part's arrival.
// Raised 19 -> 20 on 2026-12-04 (the paint-app plan's §4.8, U7): FrameWdgt.sizeToPayloadNaturalExtent became the settling
// wrapper of the floating hug's core, which a keyed roster's reconcile runs inside its own settle; no call is new --
// ToolbarCreatorButtonWdgt._buildToolWindow's hug settled before too, through the public setExtent its body called,
// where the gate could not see it. The window is an orphan built at a creator's press or grab, and is placed by the
// height its hug settles.
// Lowered 20 -> 19 on 2026-12-08 (highlights as paint-time records, docs/archive/highlights-paint-time-records-plan.md U3):
// the highlight reconciler's settling destroy of a stale highlighter went with the reconciler and its widgets.
// Raised 19 -> 24 on 2026-12-10 (the two-mode tests plan, Phase 4: the macro toolkit's script mode). A verb's script
// branch does what a click or a drag does by public method, and its shared helpers (MacroToolkit._clickByScript,
// _clickOnAControl, _dragWindowByScript) are private; each call runs inside a ScriptActionInputEvent the queue drains at
// event time, outside any settle or pass, and is the click's own funnel: the focus a click names (twice: a click, a
// drop), a control's activation, and a dragged frame's lifetime and move.
// Raised 24 -> 25 on 2026-12-10 (the same plan, Phase 4, the wheel): MacroToolkit._wheelByScript hands a notch's delta
// to the scroller the dispatch picks by its public scrolledBy, the notch's own funnel, in the same queued event.
// Raised 25 -> 27 on 2026-12-10 (the same plan, Phase 4, the resize grips): MacroToolkit._resizeByGrip sets the extent
// a grip's drag asks by the target's public setExtent, and names the focus the release's click names, in one queued
// event.
// Raised 27 -> 29 on 2026-12-10 (the same plan, Phase 4, the slider drag): MacroToolkit._slideByScript slides a
// slider's button by its public slideTo, what each step of its drag does, twice in one queued event (the step that
// takes the value, then the last steps within it).
// Raised 29 -> 30 on 2026-12-10 (the same plan, Phase 4, the float-drag): MacroToolkit._carryByScript ends its carry
// with the hand's public drop, the release's own, in the same queued event as the lift.
// Raised 30 -> 31 on 2026-12-10 (the same plan, Phase 5, its verb seats): MacroToolkit._dropByScript, the press that
// drops what the hand carries (dropCarriedWidgetAt), through the hand's public drop.
// Lowered 31 -> 30 on 2026-12-11 (the same plan, §9's slider ruling): _slideByScript slides the button once, then
// ends the drag (SliderButtonWdgt.endOfNonFloatDrag), its second slideTo gone with its marker.
// Raised 30 -> 33 on 2026-12-11 (the same plan, Phase 9, gap 8: a split stated by a call): MacroToolkit._splitByScript,
// a drag on an inspector's divider or its split button by script, states the size the drag's own solve answers by the
// cell's public setStatedSize, then does what the release does where it lands on the widget the press met -- the focus
// its click names and the click itself -- all three in one queued event, as the gesture's release does them.
// Raised 33 -> 35 on 2026-12-11 (the paint-tools-as-classes plan, U4: a stroke by a call): MacroToolkit._strokeByScript,
// a stroke on a drawing by script, lays it by the glass's public strokeThrough, then does what the release does on the
// glass -- the focus its click names (ActivePointerWdgt.focusAsAClickOn) and the click itself (activated) -- in one
// queued event, as the gesture's release does them.
// Raised 35 -> 37 on 2026-12-12 (the words-and-api follow-up's Q9b, the owner's ruling on gap 2, option (a), 11:52:
// a tool's toggle lives in the tool, the subject's setter states the result): BoldButtonWdgt._actOn and
// ItalicButtonWdgt._actOn, a press at event time, call their subject's public setBold / setItalic with the flipped
// value, where their verb used to be a toggle the family's default act called by name.
// Lowered 37 -> 36 on 2026-12-20 (the marks-as-widgets plan's P5): MacroToolkit._strokeByScript does what the hand
// does at a stroke's release (ActivePointerWdgt._finishHostedStroke), which dispatches no click, so its `activated`
// went with its marker; the focus the release names keeps its own.
// Raised 36 -> 37 on 2026-12-21 (the marks-as-widgets plan's P9, the owner's ruling that a background is laid one
// way, flat or patterned): MarkWdgt._layInkOver, the one road every laying verb of a mark takes, asks the verbs'
// funnel (_layingContext) once for them, and so carries the settle round the mark's own growth that each verb's own
// call to the funnel carried; its callers are the verbs alone, run by a tool's hooks at event time.
// Raised 37 -> 38 on 2026-12-24 (the undo-of-made-widgets plan's U4, its D4): CreatorWdgt._noteMadeByMyClick, the end
// of a creator's click, makes what it placed the editor focus by the hand's public focusAsAClickOn, as a drop does.
// Lowered 38 -> 36 on 2026-12-27 (the toolbar-rosters-as-data plan's U2: a creator is a row of a product table). Two low-level
// methods went with the classes they stood in, and what they did is done by public methods, which need no marker:
// ElasticWindowCreatorButtonWdgt._createWidgetToBeHandled's title is AuthoringProducts.elasticPanel's, and
// ToolbarCreatorButtonWdgt._buildToolWindow's hug is ToolbarWdgt.inAWindowOfMyOwn's.
// Lowered 36 -> 30 on 2026-12-28 (the commands-as-rows plan's U1: a property tool is a row of a command table). Six
// low-level methods went with the classes they stood in -- the _actOn of the bold, italic, format-as-code, two
// font-size and slider-in-cell tools -- and what they did is done by a public method, which needs no marker:
// CommandCatalog.perform, called by a cell's press (CommandButtonWdgt.activated).
const SETTLING_CALL_MARKER_CEILING = 30;
// [H] a GUARD return: a bare `return`, or a postfix `return if … / return unless …`. NOT `return <value>`
// (that is a legit return-the-result, e.g. `return @_settleLayoutsAfter => …` — what follows `return` is an
// expression, not if/unless/end-of-line). This is the early-return guard that should live INSIDE the
// _<name>NoSettle core, not before a public wrapper's _settleLayoutsAfter.
const GUARD_RETURN = /\breturn\b\s*(if\b|unless\b|$)/;

// [L] the notification-callback NAME convention (layering/naming convention §3/§4), checked at the method DEF.
// A callback uses the fully-derivable (perspective × phase) scheme _(reactTo|before)(Being|Child|HolderFrame)<Event>
// (SELF = Being, CONTAINER = Child, third-party = HolderFrame; <Event> a PascalCase verb, optionally qualified
// e.g. _reactToChildAddedInViewport / _reactToBeingDroppedIntoFolder). Two static name checks:
//   * any _reactTo*/_before* def MUST match CALLBACK_SHAPE and must NOT carry NoSettle -- a callback is a
//     settle-neutral core by definition (the dispatcher owns the one settle, rule [J]); the NoSettle suffix is
//     reserved for the public-setter cores of §3d-settle, never a callback;
//   * the legacy callback fragments (childX / justBeen / iHaveBeen / aboutTo / prepareTo) are banned outright --
//     the ⚑ rename batches (§9.7-2/3/4) retired them; the (now empty) ban keeps them retired.
// The old _reactToDropOf / _reactToGrabOf "…Of" shape is caught by CALLBACK_SHAPE itself (DropOf/GrabOf is not a
// Being/Child/HolderFrame event), so it needs no separate fragment. The gates (wantsToBe<Event>ed /
// wants<Event>OfChild) are PUBLIC positive bools, not _reactTo*/_before* hooks, so they are outside this rule.
const CALLBACK_PREFIX = /^_(reactTo|before)/;
const CALLBACK_SHAPE = /^_(reactTo|before)(Being|Child|HolderFrame)[A-Z]\w*$/;
const LEGACY_CALLBACK_FRAGMENT = /^(child[A-Z]|justBeen|iHaveBeen|aboutTo|prepareTo)/;

// [M] terminology fragment-ban (layering/naming convention §4): the retired GEOMETRY/STRUCTURAL prefixes must not
// reappear as method names. The geometry raw* setters/movers (rawSet*/fullRawMove*) were eliminated in §6, and the
// structural silent* setters (silentHide/silentAdd/silentAddShadow) in §3d -- this locks them out for good. NB `full[A-Z]` is
// DELIBERATELY NOT banned: the geometry full* (fullMoveTo/fullRawMove*) are gone, but full* remains a legitimate
// SUBTREE-AWARE vocabulary (fullChanged / fullCopy / fullDestroy / fullBounds / fullPaintInto / fullImage* -- ~25
// live defs), out of scope for this campaign. Only the specific retired `fullRaw` mover prefix is caught.
const FRAGMENT_BANNED = /^(silent[A-Z]|raw[A-Z]|fullRaw)/;
// (no allowlist: the ban is unconditional over the compiled sources, the harness included; a raw* name that remains
// there is a local or a field, never a method name.)

// [N] the retired notify-by-mutation CONTAINER SEAM must not be re-defined (Opt-4 hygiene guard, 2026-07-01). The two
// announce-verbs (_announceGeometryChangeToContainer / _announceLayoutPropertyChangeToContainer) were the mutation-time
// re-fit seam a widget fired to nudge its size-tracking container; BOTH were DELETED 2026-07-01 and replaced by the
// settle-time up-edge (_reFitMyTrackingContainerAfterSettle re-fits the container AFTER its content settles, reading
// FINAL geometry, from the settle loop -- assessment §4.1 + §6 rulebook rule 2). Re-introducing a mutation-driven
// container notification re-opens the convergence the arc closed, so lock out the exact removed shape by name. Precise
// (matches only the announce-a-change-TO-a-container seam, not any "announce"), sound TODAY (no _announce* method is
// defined -- verified). Caveat (accepted, per the Opt-4 decision): name-based, so a revival under a NEW name is not
// caught here -- but the CALL side of any such seam already is, by rule [I] (a __ leaf must not @-call _announce*) and
// rule [K] (a _apply*Base bypass twin must not fire _announce*). This closes the DEF side those two never covered.
const SEAM_VERB_BANNED = /^_announce\w*ToContainer$/;   // the deleted notify-by-mutation container-seam shape

// [O] the *DeferredSettle caller ALLOWLIST (Tier C, 2026-07-02, docs/archive/layout-optimizations-and-oo-cleanup-plan.md §4).
// A *DeferredSettle entrypoint (_setMaxDimDeferredSettle / _setExtentDeferredSettle / _moveToDeferredSettle / _setWidthDeferredSettle /
// _setHeightDeferredSettle on Widget, and the stated size an inspector browser's divider writes, _setStatedSizeDeferredSettle on
// InspectorWdgt, a column's width, and on InspectorRowViewportWdgt, the strip of lists' height -- all _-private,
// restricted to stream handlers) DEFERS its layout SETTLE to the ONE
// end-of-cycle flush -- the field write is synchronous,
// only the flush is deferred. That is byte-identical (render is once-per-frame after all events), hence sound,
// ONLY for a per-event STREAM handler (a drag / scroll / key burst) draining many mutations in one frame that
// never reads back the SETTLED layout mid-cycle. A DISCRETE / programmatic caller might read the settled layout
// within the cycle, so it must use the self-settling setter, not the deferred-settle twin. Nothing else enforces this:
// the _deferredSettleDeclarationDepth / auditUndeclaredEndOfCycle machinery (WorldWdgt :90-98, Widget :3713) enforces
// the CONVERSE -- that end-of-cycle mutations are DECLARED -- and treats any *DeferredSettle call as auto-declared
// regardless of caller. So restrict the CALL to the allowlisted stream handlers by ENCLOSING-METHOD NAME (HandleWdgt,
// StackElementsSizeAdjustingWdgt and an inspector browser's divider, InspectorDividerWdgt, each name their drag
// handler nonFloatDragging, so the one name covers the three callers; the split button joined to a divider,
// SplitGripWdgt, hands its drag's steps on to the divider's handler and writes nothing).
// @-self / .-receiver scoped -- the callers are always direct; a comment or a string mentioning one
// is blanked (lib/coffee-mask.js). Extend the allowlist ONLY when a genuine new per-event stream (a wheel/scroll or key-repeat
// handler) adopts a *DeferredSettle entrypoint -- a discrete caller reaching for one is exactly the bug this catches.
// The allowlist is keyed by caller METHOD NAME in any class, so an entry that excuses no call this run FAILS as
// stale (STALE_ALLOWLIST_ENTRY): left in place it would excuse whatever future method reuses the name.
const DEFERRED_SETTLE_CALL = /[@.]\s*(\w+DeferredSettle)\b/;
const DEFERRED_SETTLE_CALLER_ALLOWLIST = new Set(['nonFloatDragging']);

// [P] the connector-join caller rule (docs/archive/connection-cascade-settle-fix-plan.md). _settleLayoutsAfterOrJoinEnclosingPass
// JOINS an enclosing settle's mutation window instead of throwing (it is the reactive-connection settle lane) -- sound
// ONLY for a dedicated _<name>Connector entrypoint (which carries the connectionsCalculationToken cycle-guard whenever
// its action can propagate onward; a sink connector like _setFontSizeConnector needs none). Any other caller must
// use the self-settling _settleLayoutsAfter (which surfaces the flow violation) or a _<name>NoSettle core.
const JOIN_CALL = new RegExp('[@.]\\s*' + TIERS.join + '\\b');   // the join lane, read from Widget by lib/settle-tiers.js

// [Q] the connector-CALLER rule (docs/archive/connection-cascade-settle-fix-plan.md §7e). A _<name>Connector entrypoint
// JOINS an already-open layout pass instead of throwing the flow-violation guard (it IS the reactive-connection
// settle lane -- see [P]); reaching one by a hard-coded @/.-textual call is a way to smuggle "a setText that never
// throws" past that guard. The ONLY legitimate textual callers are the patch nodes' recalculateOutput renders (a
// node rendering its OWN output mid-cascade -- connection-cascade-settle-fix-plan.md step 4) and the calculating
// node's dataflowNoteError (the same render for a formula that threw: the engine calls it from the catch around
// that node's recompute, inside the same pass, and it writes the error's badge in the node's output box). The reactive dispatch
// (DataflowEngine._deliverWireValue) resolves the connector name at RUNTIME (@target[actionToCall]) and is invisible
// to this name-scanner regardless. Extend the allowlist only when another genuine mid-cascade self-render appears.
// Keyed by caller METHOD NAME in any class, like [O]'s: an entry that excuses no call this run FAILS as stale
// (STALE_ALLOWLIST_ENTRY).
const CONNECTOR_CALL = /[@.]\s*(_\w+Connector)\b/;
// hand-list-sanctioned: check-layering.js fails STALE_ALLOWLIST_ENTRY on an entry that excuses no connector call
const CONNECTOR_CALLER_ALLOWLIST = new Set(['recalculateOutput', 'dataflowNoteError']);

// [R] USERLAND-PUBLIC-METHODS (Tier I, 2026-07-03, docs/archive/layout-optimizations-and-oo-cleanup-plan.md §7 I12). MenusHelper
// is the STANDARD-USER-USE exemplar: it builds the windows/panels a user creates from the menus, so -- per the owner's
// 2026-07-03 direction -- it must reach OTHER widgets through their PUBLIC METHODS only, never their private _-underscore
// internals. A menu placing+sizing a fresh window uses setBounds / moveTo / setExtent / moveWithin (the self-settling
// public tier), NOT _applyMoveTo / _applyExtent / _moveWithin (the immediate cores the layering rules reserve for
// low-level / in-pass code). Violation shape: a dotted call of an underscore method on a bare-identifier receiver
// (someWidget._foo). A @-self call is written @_foo (no identifier+dot), and this._foo is a self-call too -- BOTH are
// fine (a helper touching its OWN internals is not reaching into another object), so neither is flagged. Escape hatch
// (the owner's "unless the menu is doing something really strange"): mark the LINE  # private-use-sanctioned: <why>.
// SCOPE (v1, deliberately narrow): MenusHelper only -- src/apps/** is a DIFFERENT population (constructor-core plumbing
// that check-constructors-build.js MANDATES to use _addNoSettle / _apply* cores, fact 11's apps census), so it stays
// OUT; a phase-2 extension keyed on the ENCLOSING method's tier (flag only calls from non-underscore methods) is the
// banked follow-up. USERLAND_FILES is the ONLY set of files [R] scans, so an entry that is not a scanned src file
// (moved, renamed, deleted) would leave [R] checking nothing: it FAILS as stale (STALE_ALLOWLIST_ENTRY).
const USERLAND_FILES = new Set(['src/basic-widgets/menu-system/MenusHelper.coffee']);
const USERLAND_PRIVATE_CALL = /([A-Za-z_$][\w$]*)(\._[a-zA-Z]\w*)/;   // <bare-identifier receiver>._name (a @-self call is @_name -- no identifier+dot -- so it is NOT matched; this._name is caught then excluded by name)
const PRIVATE_USE_MARKER = 'private-use-sanctioned';   // the [R] per-LINE conscious sign-off (owner's escape hatch)

// Every src file is read once through lib/coffee-mask.js: its lines and their reading (`bare` is the code every
// rule matches — comments and literal contents blanked, an interpolation's code kept; `comment` carries the
// sign-off markers), shared by the three passes over it.
const { coffeeMask, isCommentOnly } = require('./lib/coffee-mask');
const readings = new Map();
function readingOf(file) {
  if (!readings.has(file)) {
    const text = fs.readFileSync(file, 'utf8');
    readings.set(file, { lines: text.split('\n'), masked: coffeeMask(text, srcKey(file)) });
  }
  return readings.get(file);
}
// a line holding a comment that carries `marker`
const marks = (line, marker) => (line.comment || '').includes(marker);

const { methodBoundary } = require('./lib/coffee-method-header');   // class methods, see below

// A CLASS-SIDE method's TIER is read from its bare name. The shared grouping reports it as `@name` (so no
// gate mistakes it for an instance method of that name) and every message here names it so; but the tier
// lives in the name the author wrote after the `@` — `@_arrange` is private, `@fooNoSettle` a core —
// exactly as for an instance method, so every rule that classifies a method by its name asks tierName.
const tierName = (name) => (name && name.startsWith('@') ? name.slice(1) : name);

// --- method grouping: the shared lib/coffee-method-header.js methodBoundary(), the 2-space
// METHOD_HEADER / STATIC_METHOD_HEADER one. What a fully-closed line does to the current method grouping:
//   { method, kind:'header'|'end' }  -- the line STARTS or ENDS a method
//   null                             -- the line is inside the current method's body

// [G] pre-pass: the set of public methods that self-settle via the SINGLE-mutation tier (their body
// calls @_settleLayoutsAfter) -- the structural wrappers a low-level method must NOT call (it must reach
// the _<name>NoSettle core instead). Computed from source so it tracks the codebase as wrappers are
// added/removed. The 2-space-method grouping mirrors checkFile's exactly.
//
// NAME-QUALIFIED (dev-workflow plan P4.3): the old pass kept a bare NAME set, so a plain data-holder
// setter sharing a name with a settling wrapper was confused with it — the 2026-07-09 incident:
// TransformSpec.setScale (plain field setter) vs TransformFrameWdgt.setScale (self-settling wrapper)
// forced deleting legitimate setters. Now every definition is keyed (class, method) — one class per
// file with filename == class name is a build invariant — and split into SETTLING vs PLAIN definers:
//   settlingClassesByName: name -> Set of classes whose def settles (the wrappers)
//   plainClassesByName:    name -> Set of classes whose def does NOT settle
// checkFile resolves an @-SELF call up the `class X extends Y` chain to its NEAREST definer; a dotted
// call's receiver is not statically inferable, so it stays conservative (flagged, with the plain
// definers named so a false positive is sanctioned instead of "fixed" by deleting the setter).
// A ONE-LINE method carries its body on its header line, after the arrow (`_x: (p) -> @setExtent p`); every rule
// reads that body like any body line. A header with nothing after its arrow carries no call: ''.
function inlineBodyOf(code) {
  const arrow = code.search(/[-=]>/);
  if (arrow < 0) return '';
  const body = code.slice(arrow + 2);
  return body.trim() ? ' '.repeat(arrow + 2) + body : '';
}

function discoverSettlingWrappers(files) {
  const settlingClassesByName = new Map();   // method name -> Set(defining class) where the def settles
  const plainClassesByName = new Map();      // method name -> Set(defining class) where it does NOT
  const parentOf = new Map();                // class -> superclass (from `class X extends Y`)
  const addTo = (map, name, klass) => {
    let s = map.get(name);
    if (!s) map.set(name, (s = new Set()));
    s.add(klass);
  };
  for (const file of files) {
    const klass = path.basename(file, '.coffee');   // one class per file; filename == class name
    const { lines, masked } = readingOf(file);
    let method = null, methodSettles = false;
    const flush = () => { if (method) addTo(methodSettles ? settlingClassesByName : plainClassesByName, method, klass); };
    for (let n = 0; n < lines.length; n++) {
      let code = masked[n].bare;
      const ext = code.match(/^class\s+([A-Za-z_]\w*)\s+extends\s+([A-Za-z_]\w*)/);
      if (ext) parentOf.set(ext[1], ext[2]);
      if (!masked[n].continuesLiteral) {           // a line inside a heredoc holds no boundary
        const b = methodBoundary(lines[n]);
        if (b) {
          flush();
          // a class-side method is no wrapper: there is no instance for its `@_settleLayoutsAfter` to settle,
          // and as a definer it would stand in for the instance method of its bare name in nearestDefinerKind
          method = b.static ? null : b.method; methodSettles = false;
          if (b.kind === 'header' && !(code = inlineBodyOf(code))) continue;
        }
      }
      if (method && SETTLE_CALL.test(code)) methodSettles = true;
    }
    flush();
  }
  // a WRAPPER_EXCLUDED entry that no class defines as settling, or that is a settling setter (removed below
  // anyway), removes nothing from the wrapper set: stale
  const setterNames = new Set([...PUBLIC_SETTERS, ...TEXT_SETTERS]);
  const staleWrapperExclusions = [...WRAPPER_EXCLUDED].filter((n) => !settlingClassesByName.has(n) || setterNames.has(n));
  for (const n of [...PUBLIC_SETTERS, ...TEXT_SETTERS, ...WRAPPER_EXCLUDED]) settlingClassesByName.delete(n);
  return { settlingClassesByName, plainClassesByName, parentOf, staleWrapperExclusions };
}

// [G] @-self resolution: walk `klass` + its ancestors to the NEAREST class defining `name`.
// Returns 'settling' | 'plain' | null (not found in the chain — e.g. a member a *TestSupport class installs
// at boot, which no class body of the chain defines).
function nearestDefinerKind(name, klass, g) {
  const seen = new Set();                                   // cycle guard (defensive)
  for (let c = klass; c && !seen.has(c); c = g.parentOf.get(c)) {
    seen.add(c);
    if (g.settlingClassesByName.get(name)?.has(c)) return 'settling';
    if (g.plainClassesByName.get(name)?.has(c)) return 'plain';
  }
  return null;
}

function checkFile(file, violations, gCtx, warnings) {
  const rel = srcKey(file);
  const selfClass = path.basename(file, '.coffee');   // one class per file; filename == class name
  const { lines, masked } = readingOf(file);
  let method = null;          // current method name (null = not inside a 2-space method)
  let methodMarked = false;   // [F]: has a `# layout-apply-sanctioned` sign-off appeared in the current method?
  let methodGuardReturnLine = -1;     // [H]: line of a GUARD return seen before any _settleLayoutsAfter in this method
  let methodHWarned = false;          // [H]: already emitted the early-return-before-settle warning for this method
  let methodEarlyReturnMarked = false;// [H]: has a `# early-return-sanctioned` sign-off appeared in the current method?
  let pendingMark = null;             // [A][G]: a settling-call marker alone on a comment line, awaiting the next line of code
  for (let n = 0; n < lines.length; n++) {
    const raw = lines[n];
    let code = masked[n].bare;
    // [A][G]'s marker (SETTLING_CALL_MARKER): read before the method grouping, so whatever line holds code next consumes it
    const markHere = marks(masked[n], SETTLING_CALL_MARKER)
      ? { at: `${rel}:${n + 1}`, reasoned: SETTLING_CALL_SANCTION.test(masked[n].comment) } : null;
    let mark = null;                  // the marker this line's code answers to
    // a marker a second one overtakes before any code answered to it excuses nothing
    const overtaken = () => { if (pendingMark) gCtx.markStale.push({ marker: pendingMark.at, line: `${rel}:${n + 1}, another marker` }); };
    if (isCommentOnly(masked[n])) { if (markHere) { overtaken(); pendingMark = markHere; } }
    else if (masked[n].code.trim() !== '') { if (markHere) overtaken(); mark = markHere || pendingMark; pendingMark = null; }
    // a blank line between a marker and the code below leaves it marking nothing
    else if (pendingMark) { gCtx.markStale.push({ marker: pendingMark.at, line: `${rel}:${n + 1}, a blank line` }); pendingMark = null; }
    let judged = false;               // does this line make a settling call [A] or [G] judges?
    try {
    if (!masked[n].continuesLiteral) {             // header detection only outside a heredoc
      const b = methodBoundary(raw);
      if (b) {
        method = b.method;
        methodMarked = false; methodGuardReturnLine = -1; methodHWarned = false; methodEarlyReturnMarked = false;
        if (b.kind === 'header') {
          // [L] callback NAME convention (checked once, at the def): derivable shape + legacy-fragment ban (see consts above).
          if (b.method) {
            const tier = tierName(b.method);
            if (CALLBACK_PREFIX.test(tier)) {
              if (/NoSettle$/.test(tier)) violations.push(rules.fired('L_CALLBACK_NOSETTLE', `[L] callback ${b.method}() carries NoSettle — a notification callback is a settle-neutral core; the dispatcher owns the one settle, so drop the suffix (layering/naming convention §3)  — ${rel}:${n + 1}`));
              else if (!CALLBACK_SHAPE.test(tier)) violations.push(rules.fired('L_MALFORMED_CALLBACK', `[L] malformed callback ${b.method}() — must match _(reactTo|before)(Being|Child|HolderFrame)<Event> (layering/naming convention §3)  — ${rel}:${n + 1}`));
            }
            if (LEGACY_CALLBACK_FRAGMENT.test(tier)) violations.push(rules.fired('L_LEGACY_CALLBACK_FRAGMENT', `[L] legacy callback fragment ${b.method}() — use the _(reactTo|before)(Being|Child|HolderFrame)<Event> scheme (layering/naming convention §3/§4)  — ${rel}:${n + 1}`));
            // [M] retired geometry/structural naming fragments (raw* / silent* / fullRaw — see consts above; raw-pixel accessors allowlisted).
            if (FRAGMENT_BANNED.test(tier)) violations.push(rules.fired('M_RETIRED_FRAGMENT', `[M] retired naming fragment ${b.method}() — the raw*/silent*/fullRaw geometry+structural prefixes were eliminated (§6/§3d); use the _apply*/_commit*/__ tier names. (layering/naming convention §4)  — ${rel}:${n + 1}`));
            // [K] a corner's words on a method that is none (the header's [K] paragraph): asked of every header, so of every class.
            if (MUTATORS.isUnclaimedCornerName(tier)) violations.push(rules.fired('K_UNCLAIMED_CORNER', `[K] ${b.method}() is named as a geometry corner and is none — _apply…, _commit… and __commit… name the corners and their bottoms, which Widget defines and a subclass only overrides; name the method for what it does (docs/architecture/words.md). A corner that IS new joins its group in buildSystem/lib/immediate-mutators.js and its family in the tier-naming audit's table. (layering/naming convention §2)  — ${rel}:${n + 1}`));
            // [N] retired notify-by-mutation container seam (see the SEAM_VERB_BANNED const above): the deleted _announce*ToContainer verbs must not return as a def.
            if (SEAM_VERB_BANNED.test(tier)) violations.push(rules.fired('N_RETIRED_SEAM_VERB', `[N] retired container-seam verb ${b.method}() — the notify-by-mutation re-fit seam (_announce*ToContainer) was deleted 2026-07-01 and replaced by the settle-time up-edge _reFitMyTrackingContainerAfterSettle; do NOT re-introduce a mutation-driven container notification (assessment §4.1 / §6 rulebook rule 2)  — ${rel}:${n + 1}`));
          }
          if (!(code = inlineBodyOf(code))) continue;   // a header carries no call — a one-liner's body does
        }
      }
    }
    if (!method) continue;
    const tier = tierName(method);   // what every name-classifying rule below reads; messages name `method`
    if (marks(masked[n], SANCTION_MARKER)) methodMarked = true;  // [F] per-method conscious sign-off (any body line)
    if (marks(masked[n], EARLY_RETURN_MARKER)) methodEarlyReturnMarked = true;  // [H] per-method conscious sign-off
    // [H] EARLY-RETURN-BEFORE-SETTLE (a WARNING, not a hard failure): a method that self-settles via
    // @_settleLayoutsAfter should be a THIN public wrapper. A GUARD return BEFORE that settle is an early-return
    // that almost always belongs INSIDE the _<name>NoSettle core -- otherwise the wrapper hides a guard, and the
    // "already in this state" skip is split across the wrapper (skip the settle) and the core (skip the work).
    // Record the first guard return; flag once when a _settleLayoutsAfter appears after it. The settle tiers
    // themselves are exempt (RECALC_WHITELIST). Bless a deliberate pre-settle guard with `# early-return-sanctioned`.
    if (!RECALC_WHITELIST.has(tier) && !methodHWarned) {
      if (methodGuardReturnLine < 0 && GUARD_RETURN.test(code)) methodGuardReturnLine = n + 1;
      if (SETTLE_CALL.test(code) && methodGuardReturnLine >= 0 && !methodEarlyReturnMarked) {
        warnings.push(`[H] ${method}() has a guard return at ${rel}:${methodGuardReturnLine} BEFORE its _settleLayoutsAfter (${rel}:${n + 1}) — move that early-return into the _<name>NoSettle core so the public wrapper stays a thin settle (or mark # ${EARLY_RETURN_MARKER}: <why>)`);
        methodHWarned = true;
      }
    }
    const at = `${rel}:${n + 1}`;
    // [C]'s public setter call (the line's first; [A] reads every one, below)
    let pub = everyCall(code, PUB_CALL)[0];
    // R2: ignore the HTML5-canvas moveTo (context.moveTo / @moveTo in the canvas extensions), not Widget.moveTo.
    if (pub && pub[1] === 'moveTo' && (CANVAS_EXT_FILE.test(rel) || CANVAS_MOVETO.test(code))) pub = null;
    const recalc = RECALC_CALL.test(code);
    if (recalc && RECALC_ORACLES.has(tier)) gCtx.excused.recalcOracles.add(tier);
    const invalidate = INVALIDATE_CALL.test(code);
    if (isLowLevel(tier)) {
      // the line's settling calls, [A]'s setters and [G]'s wrappers and @add, one finding per CALL, collected so its
      // marker (when it carries a reason) excuses them together and counts each; A_RECALC is never excused
      const found = [];
      // the NB a marker with no reason adds to each finding it fails to excuse
      const nb = mark && !mark.reasoned ? ` NB the # ${SETTLING_CALL_MARKER} at ${mark.at} gives no reason, so it excuses nothing: write why after its colon.` : '';
      // R2: on a canvas line (a canvas receiver, or a canvas-extension file) a moveTo is the HTML5 context's, not Widget.moveTo
      const canvasLine = CANVAS_EXT_FILE.test(rel) || CANVAS_MOVETO.test(code);
      for (const p of everyCall(code, PUB_CALL)) {
        if (!(p[1] === 'moveTo' && canvasLine)) found.push(() => rules.fired('A_PUBLIC_SETTER', `[A] low-level ${method}() calls public setter .${p[1]}()${nb}  — ${at}`));
      }
      for (const t of everyCall(code, TEXT_SETTER_CALL)) found.push(() => rules.fired('A_TEXT_SETTER', `[A] low-level ${method}() calls self-settling text setter .${t[1]}() — set text from a layout pass via the non-settling _setTextNoSettle core (or a raw setter), never the single-settling public setter${nb}  — ${at}`));
      // recalc is OK from a whitelisted flush driver (the settle tiers are now _-prefixed, hence
      // low-level by name, but they ARE the flush — rule [B] below governs who may call recalc).
      if (recalc && !RECALC_WHITELIST.has(tier)) violations.push(rules.fired('A_RECALC', `[A] low-level ${method}() calls recalculateLayouts()  — ${at}`));
      // [G] structural self-settling wrapper (discovered from _settleLayoutsAfter callers): low-level code
      // must reach the _<name>NoSettle core, never the public wrapper (it re-enters the single-mutation
      // flush). The settle tiers themselves (RECALC_WHITELIST) ARE the flush, so they are not [G] subjects.
      if (!RECALC_WHITELIST.has(tier)) {
        for (const wrap of everyCall(code, gCtx.WRAPPER_CALL)) {
          const sigil = wrap[1], wname = wrap[2];
          // NAME-QUALIFIED [G] (plan P4.3; regression pair: TransformSpec.setScale — a plain
          // data-holder setter — vs TransformFrameWdgt.setScale — a self-settling wrapper).
          // @-SELF call: resolve to the NEAREST definer up this file's extends-chain; a 'plain'
          // nearest definer means THIS class's own method, not the same-named wrapper — clean.
          // Dotted call: the receiver class is not statically inferable — stay conservative,
          // but NAME the plain definers so a false positive gets sanctioned, not "fixed" by
          // deleting the legitimate setter.
          const selfKind = sigil === '@' ? nearestDefinerKind(wname, selfClass, gCtx) : null;
          if (sigil === '@' && selfKind === 'plain') {
            // resolved to this class's own (or nearest ancestor's) NON-settling method — not a wrapper call
          } else {
            const plains = gCtx.plainClassesByName.get(wname);
            const alsoPlain = plains && plains.size
              ? ` NB ${wname} is ALSO a plain (non-settling) method on ${[...plains].join(', ')} — if the receiver is one of those, mark the line # ${SETTLING_CALL_MARKER}: the receiver is <that class>, and why.`
              : '';
            found.push(() => rules.fired('G_SETTLING_WRAPPER', `[G] low-level ${method}() calls self-settling wrapper ${sigil === '@' ? '@' : '.'}${wname}() — reach the non-settling core (e.g. _${wname}NoSettle), not the public self-settling wrapper.${alsoPlain}${nb}  — ${at}`));
          }
        }
        // the unambiguous self-add @add (Widget.add) — the one add shape a name scanner can attribute (`.add` member
        // stays excluded as Point#add-ambiguous). Low-level code must use @_addNoSettle, not the self-settling add().
        for (const _add of everyCall(code, SELF_ADD_CALL)) found.push(() => rules.fired('G_SELF_ADD', `[G] low-level ${method}() calls @add (self == Widget.add) — reach @_addNoSettle, not the self-settling add()${nb}  — ${at}`));
      }
      judged = found.length > 0;
      // excused, and counted: every call the marker excuses is one against the ceiling
      if (judged && mark && mark.reasoned) for (const _call of found) gCtx.markSanctioned.push(at);
      else for (const fire of found) violations.push(fire());
    }
    if (isImmediateMutator(tier) && invalidate) {
      violations.push(rules.fired('E_MUTATOR_INVALIDATES', `[E] immediate mutator ${method}() calls _invalidateLayout() — a polymorphic apply corner or convenience mover must only MUTATE geometry, never SCHEDULE layout (task #17)  — ${at}`));
    }
    // [E] schedule-valve containment (B4 hook retirement, ordered-downwalk plan §9-N1, 2026-07-16):
    // the phase-valve is [E]-banned in immediate mutators exactly like _invalidateLayout, with ONE
    // sanctioned exception — the composite SCHEDULE-VALVE line in Widget._applyExtent (self-only
    // enqueue, phase-correct, convergent via the equal-extent top guard; see that method's comment).
    // Any other immediate mutator reaching the valve is a new mutator-schedules seam: bring it here
    // for explicit sanctioning, don't just call it.
    if (isImmediateMutator(tier) && VALVE_CALL.test(code) && selfClass === 'Widget' && method === '_applyExtent') gCtx.excused.valve = true;
    else if (isImmediateMutator(tier) && VALVE_CALL.test(code)) {
      violations.push(rules.fired('E_MUTATOR_VALVE', `[E] immediate mutator ${method}() calls _scheduleRelayoutRespectingPhase() — the ONE sanctioned schedule-valve lives in Widget._applyExtent (ordered-downwalk plan §9-N1); a polymorphic apply corner must not schedule  — ${at}`));
    }
    // [J] settle-neutral callbacks (layering/naming convention §3/§4): a notification HOOK (_reactTo* / _before*)
    // must NOT open a settle -- the gesture/structural DISPATCHER owns the single _settleLayoutsAfter; the hook is
    // a settle-neutral core. (recalculateLayouts inside a hook is already [A]/[B] -- hooks are _-prefixed = low-level.)
    if (CALLBACK_HOOK.test(tier) && SETTLE_CALL.test(code)) {
      violations.push(rules.fired('J_HOOK_SETTLES', `[J] notification hook ${method}() calls _settleLayoutsAfter — a callback is a settle-neutral core; the dispatcher owns the one settle (layering/naming convention §3)  — ${at}`));
    }
    // [I] the __ LEAF (HARD-FAIL, layering/naming convention §1/§4): a __ method is a true bottom -- via @-self it must
    // trigger NO orchestration (re-fit seam / react step / schedule-settle / public setter). Scoped to @-self (a
    // .-receiver can't be typed; the runtime audit -- a later batch -- covers dynamic dispatch and __-getter purity).
    // recalc/_invalidateLayout overlap [A]/[E] harmlessly.
    if (/^__/.test(tier)) {
      const leaf = code.match(LEAF_FORBIDDEN);
      if (leaf) violations.push(rules.fired('I_LEAF_ORCHESTRATES', `[I] __ leaf ${method}() @-calls ${leaf[1]}() — a __ leaf must trigger no orchestration (seam/react/schedule/settle/public setter); keep it a pure bottom (layering/naming convention §1)  — ${at}`));
    }
    // [K] 2x2 apply-family name-consistency (the two statically-sound negatives; positive reaches-seam is the runtime audit's job, see the defs).
    if (APPLY_CORNER.has(tier)) {
      if (BYPASS_TWINS.has(tier)) {
        // override-BYPASS twin (_apply*Base) reacts only — must NOT fire the container re-fit seam nor DISPATCH to its polymorphic _apply* sibling (the corner it exists to bypass)
        if (K_SEAM_CALL.test(code)) violations.push(rules.fired('K_TWIN_SEAM', `[K] bypass twin ${method}() fires the re-fit seam — a _apply*Base primitive reacts only; the polymorphic dispatch point is the bare _apply* corner (layering/naming convention §2)  — ${at}`));
        else { const kc = code.match(K_POLY_APPLY); if (kc) violations.push(rules.fired('K_TWIN_DISPATCH', `[K] bypass twin ${method}() dispatches to polymorphic ${kc[0].replace(/^[@.]\s*/, '')}() — a _apply*Base must bypass the override, not route the arrange apply back through it (layering/naming convention §2)  — ${at}`)); }
      } else if (COMMIT_CORNERS.has(tier) && K_REACT_CALL.test(code)) {
        // the silent commit corner commits — must NOT react (repaint / re-layout)
        violations.push(rules.fired('K_COMMIT_REACTS', `[K] commit corner ${method}() reacts via ${code.match(K_REACT_CALL)[1]}() — a commit corner only commits; the reacting sibling is the polymorphic _apply* (the box commit _applyGrantedBounds) (layering/naming convention §2)  — ${at}`));
      }
      // the clean polymorphic _apply* (ex *AndNotify) reacts + IS the override dispatch point — no static negative:
      // its "reaches the container re-fit" is now the settle-time up-edge's job, not a corner-name invariant.
    }
    // [O] the *DeferredSettle caller allowlist (see the consts above): a *DeferredSettle entrypoint defers its layout settle
    // to the ONE end-of-cycle flush, sound only inside an allowlisted per-event STREAM handler.
    const deferredSettle = code.match(DEFERRED_SETTLE_CALL);
    if (deferredSettle && DEFERRED_SETTLE_CALLER_ALLOWLIST.has(tier)) gCtx.excused.deferredSettle.add(tier);
    if (deferredSettle && !DEFERRED_SETTLE_CALLER_ALLOWLIST.has(tier)) {
      violations.push(rules.fired('O_DEFERRED_SETTLE_CALLER', `[O] ${method}() calls ${deferredSettle[1]}() outside the deferred-settle-caller allowlist — a *DeferredSettle entrypoint DEFERS its layout settle to the ONE end-of-cycle flush, which is byte-identical (hence sound) only inside a per-event STREAM handler (drag/scroll/key burst) that never reads back the settled layout mid-cycle. A discrete/programmatic caller must use the self-settling setter. If this genuinely IS such a stream, add its method name to DEFERRED_SETTLE_CALLER_ALLOWLIST (layering/naming convention §4)  — ${at}`));
    }
    // [P] the connector-join caller rule (see JOIN_CALL above): _settleLayoutsAfterOrJoinEnclosingPass is the
    // reactive-connection settle lane -- it JOINS an open layout pass instead of throwing the flow-violation guard,
    // sound ONLY for a dedicated _<name>Connector entrypoint. Any other caller must use the self-settling lane.
    const join = code.match(JOIN_CALL);
    if (join && !/Connector$/.test(tier)) {
      violations.push(rules.fired('P_JOIN_LANE_CALLER', `[P] ${method}() calls _settleLayoutsAfterOrJoinEnclosingPass() but is not a _<name>Connector entrypoint — the connector settle lane JOINS an open layout pass (it does NOT throw the flow-violation guard), sound only for a dedicated reactive-connection entrypoint carrying the connectionsCalculationToken cycle-guard. Use the self-settling _settleLayoutsAfter or a _<name>NoSettle core instead (connection-cascade-settle-fix-plan.md)  — ${at}`));
    }
    // [Q] the connector-caller allowlist (see CONNECTOR_CALL above): a hard-coded textual call to a _<name>Connector
    // must be a sanctioned mid-cascade self-render, else it smuggles a never-throwing setter past the flow guard.
    const connectorCall = code.match(CONNECTOR_CALL);
    if (connectorCall && CONNECTOR_CALLER_ALLOWLIST.has(tier)) gCtx.excused.connector.add(tier);
    if (connectorCall && !CONNECTOR_CALLER_ALLOWLIST.has(tier)) {
      violations.push(rules.fired('Q_CONNECTOR_CALLER', `[Q] ${method}() calls ${connectorCall[1]}() outside the connector-caller allowlist — a _<name>Connector entrypoint JOINS an already-open layout pass instead of throwing the flow-violation guard (the reactive-connection settle lane, rule [P]); a hard-coded textual call to one smuggles a never-throwing setter past that guard. Only a sanctioned mid-cascade self-render (a patch node's recalculateOutput) may call one directly; the reactive dispatch resolves the connector name at runtime and needs no textual call. If this genuinely IS such a render, add its method name to CONNECTOR_CALLER_ALLOWLIST (connection-cascade-settle-fix-plan.md §7e)  — ${at}`));
    }
    // [R] USERLAND-PUBLIC-METHODS (see USERLAND_FILES / USERLAND_PRIVATE_CALL / PRIVATE_USE_MARKER above): in a
    // standard-user-use file, reach OTHER widgets through their PUBLIC METHODS, not their _-underscore internals.
    if (USERLAND_FILES.has(rel) && !marks(masked[n], PRIVATE_USE_MARKER)) {
      const upc = code.match(USERLAND_PRIVATE_CALL);
      if (upc && upc[1] !== 'this') {
        violations.push(rules.fired('R_USERLAND_PRIVATE', `[R] userland ${method}() reaches into a private: ${upc[1]}${upc[2]}() — ${rel} is the standard-user-use exemplar (menu-built windows/panels) and must use the PUBLIC self-settling methods (setBounds / moveTo / setExtent / setWidth / setHeight / moveWithin), not another widget's immediate _apply*/_move* cores (reserved for low-level / in-pass code). If the menu genuinely must reach a private, mark the line  # ${PRIVATE_USE_MARKER}: <why>  — ${at}`));
      }
    }
    if (recalc && !RECALC_WHITELIST.has(tier)) {
      violations.push(rules.fired('B_RECALC_CALLER', `[B] recalculateLayouts() called from ${method}() (only doOneCycle, the settle tiers and a named oracle may)  — ${at}`));
    }
    if (PUBLIC_SET.has(tier) && pub && pub[1] !== tier) {
      violations.push(rules.fired('C_SETTER_CALLS_SETTER', `[C] public setter ${method}() calls another public setter .${pub[1]}()  — ${at}`));
    }
    // [F] the SCHEDULE/APPLY boundary, made auditable (deferred-layout-OVERVIEW.md §11). A method that is NEITHER
    // low-level NOR an immediate mutator -- i.e. a handler / property setter / menu action / gesture / constructor --
    // must NOT call a CONTAINER-refit apply (_reLayoutChildren / _positionAndResizeChildren / _reLayoutScrollbars /
    // _reLayoutBar / _reLayout)
    // synchronously OFF-SETTLE. It must DEFER (record intent via _invalidateLayout; let the cycle / a flush apply it),
    // OR, if the apply is genuinely AT a settle point (a deferred-seam in-pass arm, run under _recalculatingLayouts) or
    // a documented determinism-exempt family (scroll-input / collapse / construction), CONSCIOUSLY mark the METHOD --
    // any one line in its body `# layout-apply-sanctioned: <why>` exempts that whole handler. The apply BODIES, the
    // cycle, and the raw-tier terminal applies are already
    // isLowLevel / isImmediateMutator and exit above -- so this rule's whole surface is the off-settle non-mutator
    // caller. SCOPE: _reLayoutSelf is DELIBERATELY excluded -- it is a SELF-apply (own text re-wrap / own slider thumb / own
    // button label; residuals-audit families 5/6/7 are "compliant in substance"), not the freefloating-child->container
    // regression class [F] guards; including it would mark ~30 benign self-applies for little risk coverage.
    if (!isLowLevel(tier) && !isImmediateMutator(tier)) {
      const apply = code.match(APPLY_CALL);
      if (apply && !methodMarked) {
        violations.push(rules.fired('F_OFF_SETTLE_APPLY', `[F] off-settle synchronous layout apply .${apply[1]}() in ${method}() — DEFER it (_invalidateLayout), or if it is at a settle point / a documented determinism-exempt family mark the method  # ${SANCTION_MARKER}: <why>  — ${at}`));
      }
    }
    } finally {
      // a marker this line answered to, on a line that makes no settling call [A] or [G] judges, excuses nothing
      if (mark && !judged) gCtx.markStale.push({ marker: mark.at, line: `${rel}:${n + 1}` });
    }
  }
  if (pendingMark) gCtx.markStale.push({ marker: pendingMark.at, line: 'the end of the file' });
}

// [T] the DOUBLE-SETTLE rule (public/private call-separation plan §4.1 — the generalization of [C]):
// a method that DIRECTLY self-settles (its own body calls @_settleLayoutsAfter — the same textual
// subject discoverSettlingWrappers keys off) must NOT also @-self-call ANOTHER settling public
// method — a geometry setter, a text setter, a discovered settling wrapper, or the unambiguous
// self-add @add. That is two flushes for one logical mutation ([C] is the geometry-setter special
// case; [T] covers the whole settling surface). Scoped to @-SELF calls (a dotted receiver can't be
// typed — it settles ANOTHER widget, a different concern); @-self wrapper calls are name-qualified
// through nearestDefinerKind exactly like [G], so a same-named plain setter never false-trips.
// The settle tiers themselves (RECALC_WHITELIST) are exempt subjects. Branch-exclusive pairs
// (settle on one path, settling callee on another — one flush per path, sound) are textually
// indistinguishable: bless those with the marker. Census ground truth at rule birth (2026-07-12):
// exactly 3 sites, all conscious — ActivePointerWdgt.grab -> @add (the hand-rolled gesture settle)
// and Widget.newParentChoice{,WithHorizLayout} -> @add (documented idempotent re-fit flush).
const DOUBLE_SETTLE_MARKER = 'double-settle-sanctioned';   // the [T] per-method conscious sign-off
const T_SELF_PUB_CALL = new RegExp('@\\s*(' + PUBLIC_SETTERS.join('|') + ')\\b');
const T_SELF_TEXT_CALL = new RegExp('@\\s*(' + TEXT_SETTERS.join('|') + ')\\b');

function checkDoubleSettle(file, gCtx, violations) {
  const rel = srcKey(file);
  const selfClass = path.basename(file, '.coffee');
  const { lines, masked } = readingOf(file);
  let m = null;   // current method accumulator: { name, settleLine, marked, sites: [{n, label}] }
  const flush = () => {
    if (m && m.settleLine >= 0 && !RECALC_WHITELIST.has(tierName(m.name)) && !m.marked) {
      for (const s of m.sites) {
        violations.push(rules.fired('T_DOUBLE_SETTLE', `[T] ${m.name}() self-settles (${rel}:${m.settleLine}) AND @-calls settling ${s.label} — two flushes for one logical mutation; route the second call through its _<name>NoSettle core inside the ONE settle, or bless a deliberate/branch-exclusive pair with # ${DOUBLE_SETTLE_MARKER}: <why>  — ${rel}:${s.n}`));
      }
    }
    m = null;
  };
  for (let n = 0; n < lines.length; n++) {
    const raw = lines[n];
    let code = masked[n].bare;
    if (!masked[n].continuesLiteral) {
      const b = methodBoundary(raw);
      if (b) {
        flush();
        if (b.kind === 'header' && b.method) m = { name: b.method, settleLine: -1, marked: false, sites: [] };
        if (!(b.kind === 'header' && b.method && (code = inlineBodyOf(code)))) continue;   // a one-liner's body is read
      }
    }
    if (!m) continue;
    if (marks(masked[n], DOUBLE_SETTLE_MARKER)) m.marked = true;
    if (m.settleLine < 0 && SETTLE_CALL.test(code)) m.settleLine = n + 1;
    // each family's first CALL on the line: a presence test is none (everyCall, as for [A] [G])
    let pub = everyCall(code, T_SELF_PUB_CALL)[0];
    if (pub && pub[1] === 'moveTo' && (CANVAS_EXT_FILE.test(rel) || CANVAS_MOVETO.test(code))) pub = null;
    if (pub) m.sites.push({ n: n + 1, label: `public setter @${pub[1]}()` });
    const txt = everyCall(code, T_SELF_TEXT_CALL)[0];
    if (txt) m.sites.push({ n: n + 1, label: `text setter @${txt[1]}()` });
    if (gCtx.WRAPPER_CALL) {
      const wrap = everyCall(code, gCtx.WRAPPER_CALL)[0];
      // @-SELF only; resolve to the nearest definer up the extends-chain so a same-named PLAIN
      // (non-settling) method on this class never false-trips (mirrors the [G] name qualification)
      if (wrap && wrap[1] === '@' && nearestDefinerKind(wrap[2], selfClass, gCtx) !== 'plain') {
        m.sites.push({ n: n + 1, label: `wrapper @${wrap[2]}()` });
      }
    }
    if (everyCall(code, SELF_ADD_CALL).length) m.sites.push({ n: n + 1, label: '@add (self == Widget.add)' });
  }
  flush();
}

// Rule D over ONE macro text — a test's macro source, or a verb (a `Macro.fromString` literal of src) — read as the
// CoffeeScript it is (lib/coffee-mask.js): a call is read off its bare code, so a narrative comment (several
// legitimately mention adjustContentsBounds / @_moveWithin) or a string calls nothing, and the sanction marker is read
// off its comment. A marker never crosses a source's boundary: it names a call in ITS source. lineOf maps a line of the
// text to its file line.
function checkMacroText(file, text, lineOf, violations) {
  const rel = path.relative(path.join(__dirname, '..', '..'), file);
  let pendingSanction = false;   // armed by a MACRO_SANCTION comment line, consumed by the next code line
  coffeeMask(text, `${rel} (the macro text from line ${lineOf(0)})`).forEach((line, n) => {
    // [D] sanction marker: `# macro-private-call-sanctioned: <reason>` (non-empty reason) on the
    // same line or the comment line directly above exempts ONE call site — for the test ORACLES
    // whose very purpose is the private call (e.g. world._fullChanged() as the ground-truth
    // full-repaint reference the incremental canvas is asserted against). Everything else stays
    // forbidden: a macro drives the world through PUBLIC METHODS.
    const marked = MACRO_SANCTION.test(line.comment || '');
    if (isCommentOnly(line)) { if (marked) pendingSanction = true; return; }
    const lineSanctioned = pendingSanction || marked;
    if (line.code.trim() !== '') pendingSanction = false;
    const m = line.bare.match(MACRO_FORBIDDEN_CALL);
    if (m && !lineSanctioned) violations.push(rules.fired('D_MACRO_PRIVATE_CALL', `[D] macro calls private/low-level .${m[1]}() — ${rel}:${lineOf(n)} `
      + `(a macro drives the world through input and reads it through public queries)`));
  });
}

function main() {
  let files;
  try {
    files = compiledFiles(ROOTS);
  } catch (e) {
    console.error('check-layering: operational error collecting sources:', e.message);
    process.exit(2);
  }
  // [G] pre-pass: discover the structural self-settling wrappers (single-tier), then a regex that
  // matches a CALL to one — capturing the @/. sigil so checkFile can resolve @-SELF calls by class
  // (plan P4.3). Empty-set guard keeps the regex well-formed (a few dozen names in practice).
  const gCtx = discoverSettlingWrappers(files);
  const wrapperNames = [...gCtx.settlingClassesByName.keys()];
  gCtx.WRAPPER_CALL = wrapperNames.length
    ? new RegExp('([@.])\\s*(' + wrapperNames.join('|') + ')\\b') : null;
  // the [O]/[Q] caller names that excused a call this run, and the [B] oracles that drove a flush
  gCtx.excused = { deferredSettle: new Set(), connector: new Set(), valve: false, recalcOracles: new Set() };
  gCtx.markSanctioned = [];   // the settling calls a reasoned # settling-call-sanctioned excused, file:line
  gCtx.markStale = [];        // the markers that excused nothing: { marker, line }
  const violations = [];
  const warnings = [];
  for (const f of files) {
    try { checkFile(f, violations, gCtx, warnings); }
    catch (e) { console.error(`check-layering: operational error in ${f}:`, e.message); process.exit(2); }
    try { checkDoubleSettle(f, gCtx, violations); }   // [T] — needs its own buffered pass (subject known only at method end)
    catch (e) { console.error(`check-layering: [T] operational error in ${f}:`, e.message); process.exit(2); }
  }
  let macros;
  try { macros = commandFiles(MACROS_DIR); }
  catch (e) { console.error('check-layering: operational error collecting macros:', e.message); process.exit(2); }
  let macroCount = macros.length;
  for (const f of macros) {
    try { for (const s of testMacroSourcesIn(fs.readFileSync(f, 'utf8'), f)) checkMacroText(f, s.text, (n) => s.line + n, violations); }
    catch (e) { console.error(`check-layering: operational error in ${f}:`, e.message); process.exit(2); }
  }
  // the SHARED macro verbs: every Macro.fromString literal of the compiled sources, src's and the harness's
  for (const f of files) {
    try {
      const verbs = verbMacroSourcesIn(fs.readFileSync(f, 'utf8'), f);
      if (verbs.length) macroCount++;
      for (const v of verbs) checkMacroText(f, v.text, (n) => v.line + n, violations);
    } catch (e) { console.error(`check-layering: operational error in ${f}:`, e.message); process.exit(2); }
  }
  // [A][G]'s marker, held both ways: the calls it excuses are a budget, and a marker excusing nothing is stale
  const markCount = gCtx.markSanctioned.length;
  if (markCount > SETTLING_CALL_MARKER_CEILING) {
    violations.push(rules.fired('AG_MARKER_COUNT_ABOVE_CEILING', `[A][G] ${markCount} settling calls excused by # ${SETTLING_CALL_MARKER} (ceiling ${SETTLING_CALL_MARKER_CEILING}) — a low-level method newly makes a self-settling call on its reason's word: ${gCtx.markSanctioned.join(', ')}`));
  }
  for (const s of gCtx.markStale) {
    violations.push(rules.fired('AG_STALE_MARKER', `[A][G] STALE_ALLOWLIST_ENTRY # ${SETTLING_CALL_MARKER} at ${s.marker} — the line it marks (${s.line}) makes no settling call [A] or [G] judges (a public setter, a self-settling wrapper or @add, from a low-level method), so it excuses nothing today and would excuse whatever call later lands there: delete it (a reason worth keeping stays a plain comment)`));
  }
  // the exemption tables, each held to what it exempts this run (a stale entry is a violation, never a note)
  for (const n of gCtx.staleWrapperExclusions) {
    const why = PUBLIC_SETTERS.includes(n) || TEXT_SETTERS.includes(n)
      ? `${n} is a settling setter, which [A] already takes out of the wrapper set`
      : `no src class defines ${n} as a method that settles via _settleLayoutsAfter`;
    violations.push(rules.fired('G_STALE_WRAPPER_EXCLUDED', `[G] STALE_ALLOWLIST_ENTRY WRAPPER_EXCLUDED '${n}' — ${why}, so the exclusion removes nothing from the discovered wrapper set: delete the entry (or, if the wrapper was renamed, exclude the new name with the same reason)`));
  }
  const callerTables = [
    ['O', 'DEFERRED_SETTLE_CALLER_ALLOWLIST', DEFERRED_SETTLE_CALLER_ALLOWLIST, gCtx.excused.deferredSettle, '*DeferredSettle'],
    ['Q', 'CONNECTOR_CALLER_ALLOWLIST', CONNECTOR_CALLER_ALLOWLIST, gCtx.excused.connector, '_<name>Connector'],
  ];
  rules.declare(callerTables.map(([rule]) => `${rule}_STALE_CALLER_ALLOWLIST`));
  for (const [rule, table, allow, used, callee] of callerTables) {
    for (const n of allow) {
      if (!used.has(n)) violations.push(rules.fired(`${rule}_STALE_CALLER_ALLOWLIST`, `[${rule}] STALE_ALLOWLIST_ENTRY ${table} '${n}' — no method named ${n} calls a ${callee} entrypoint this run, so the entry excuses nothing today and would excuse whatever future method reuses the name: delete it (or, if the caller was renamed, allowlist the new name)`));
    }
  }
  for (const n of RECALC_ORACLES) {
    if (!gCtx.excused.recalcOracles.has(n)) violations.push(rules.fired('B_STALE_RECALC_ORACLE', `[B] STALE_ALLOWLIST_ENTRY RECALC_ORACLES '${n}' — no method named ${n} calls recalculateLayouts() this run, so the entry excuses nothing today and would excuse whatever future method reuses the name: delete it (or, if the oracle was renamed, name the new one)`));
  }
  if (!gCtx.excused.valve) {
    violations.push(rules.fired('E_STALE_VALVE_EXEMPTION', `[E] STALE_ALLOWLIST_ENTRY the schedule-valve exemption Widget._applyExtent — no line of Widget._applyExtent reaches _scheduleRelayoutRespectingPhase this run, so the exemption excuses nothing and would excuse whatever future line of that method does: move it with the valve (or delete it)`));
  }
  const scanned = new Set(files.map(srcKey));
  for (const f of USERLAND_FILES) {
    if (!scanned.has(f)) violations.push(rules.fired('R_STALE_USERLAND_FILES', `[R] STALE_ALLOWLIST_ENTRY USERLAND_FILES '${f}' — not a scanned src file, and USERLAND_FILES is the only set of files [R] reads, so [R] checks nothing there: point the entry at the file's new path (or delete it with the rule)`));
  }
  if (warnings.length) {
    console.warn(`\n⚠ layering gate — ${warnings.length} [H] early-return-before-settle warning(s) (non-fatal):`);
    for (const w of warnings) console.warn('  ' + w);
    console.warn('  [H] a public settle-wrapper should be THIN — push its early-return guard(s) into the _<name>NoSettle core, or mark `# early-return-sanctioned: <why>`.');
  }
  if (violations.length) {
    console.error(`\n!!! layering gate FAILED — ${violations.length} violation(s):\n`);
    for (const v of violations) console.error('  ' + v);
    console.error('\nEvery rule, and the convention behind it: docs/architecture/lint-and-static-checks.md §4.');
    // after the whole report: the advice of the rules that fired — what each finding means, its quiet fixes and the
    // right answer (lib/gate-advice.js); a stale table entry's own line says to delete it
    const advised = advisedAmong(rules.gate, rules.firedIds);
    if (advised.length) { console.error(''); for (const l of adviceLines(rules.gate, advised)) console.error(l); }
    process.exit(1);
  }
  if (markCount < SETTLING_CALL_MARKER_CEILING) console.log(`layering gate: NOTE — ${markCount} settling call(s) excused by # ${SETTLING_CALL_MARKER} < ceiling ${SETTLING_CALL_MARKER_CEILING}: lower SETTLING_CALL_MARKER_CEILING to lock the gain in`);
  console.log(`layering gate: ${files.length} source(s) + ${macroCount} macro(s) — 0 violations (A/B/C/D/E/F/G/I/J/K/L/M/N/O/P/Q/R/T; ${wrapperNames.length} settling wrappers guarded, name-qualified; ${markCount}/${SETTLING_CALL_MARKER_CEILING} settling call(s) sanctioned)${warnings.length ? `; ${warnings.length} [H] warning(s)` : ''}`);
  process.exit(0);
}

main();

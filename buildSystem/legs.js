'use strict';
// not-a-gate: the table of fg's gauntlet legs — the programs its rows name are the gates
// legs.js — fg's LEGS, one row each: what `fg` runs where an arc closes and before a push (`fg gauntlet`, and its
// serial path) and in its inner loop, which closes a unit of work, a commit (`fg presuite`). fg
// (buildSystem/fg-commit-point.js, which requires this table) keeps what is
// its own — the verdict files, the budget the legs share and the order they start in, the quiet bound, keeping the
// machine awake, killing browsers, the diagnostic run of a failed leg alone, the tally —; it asks this table WHICH legs there are and HOW each
// one runs, so the runs, the serial path, the stale-proofing of the leg logs and the usage roster cannot name different
// legs. The comments above each row are fg's own (the precedent: gates.js, the build's gate table).
// lib/what-runs.js reads the rows to know what the legs launch, and refuses a row no run schedules: a leg nothing runs
// would vouch for its programs.
//
// A row:
//   name      the leg's name (`/tmp/fg-<name>.log`)
//   in        the runs that hold it: 'gauntlet' and/or 'presuite'. A run has no waves: fg starts its legs, longest
//             first, as the machine's budget of browsers frees (fg-commit-point.js, "the budget")
//   steps     what it runs, in order, the log truncated once and then appended to; the first step that fails ends the
//             leg with its exit code. A step is
//               { suite: [flags…] }                   fg's suite step (the suite runner), or
//               { cwd: 'tests'|'fizzygum', script, args: [] }  `node <script> <args>` from that repo
//             and either may carry `in`, the runs of its row's it plays in — a step a run leaves out (the presuite's
//             inner loop spared a check only the gauntlet can afford); absent, every run of its row. Each run of a
//             row keeps a step of its own
//             Every step is bounded by fg's QUIET rule, never by a time: a step whose log has not grown for
//             QUIET_SECS is killed with every process it started (a program that is slow but advancing prints).
//             An argument `{SHARDS}` is the number of browsers fg gives the leg, expanded when the leg starts: a row
//             holding it is SHARDED, and takes as many of the budget's browsers as fg can give it (up to the run's
//             share); any other row takes `browsers` (default 1). An argument `{BUILD_FLAGS}`, a word of its own, is
//             the flags the run built with, each its own argument (none, for a plain `fg presuite`); a leg run on its
//             own gives none (expandArgs).
//   browsers  what a row that is not sharded holds at once, a whole number (default 1; 0 for a row that holds none,
//             which starts whatever the budget holds)
//   passLine  a line the log must also hold for the leg to pass (its program's own verdict line), plain text: fg searches
//             the log for it as written
//   failLine  a regular expression no line of the log may match for the leg to pass (a verdict its program prints
//             that its exit code may not carry)
//   headline  the lines of its log fg shows under the leg's name when it ends (grep -E), last two matches
//   diagnostic  how a failed leg's DIAGNOSTIC (its run alone, after the run) replays only what failed:
//             { from: <a regular expression over its log, its first group naming one thing that failed>,
//               arg: <the flag its one step is given, followed by every name the run's log gave, comma-joined> }
//             (diagnosticArgs). A row with no diagnostic, or whose log names nothing, replays whole. Only for a leg
//             whose parts share nothing: a suite replay stays whole, since a test's failure can belong to the test
//             before it on its page (a leak is seen at the next reset)
//   verb      the standalone `fg` verb that runs the same program, if any (its own command line, in fg)
//
// Its cases: legs-selftest.js (the table's own rules, and fg's leg runner, on a small table).

// the headline of a leg whose log relays a suite run's summary
const SUITE = 'wall-clock|failed tests';
// where an audit gate's script twin writes its audit dir and suite log (the tests repo's, relative), apart from its
// events twin's default .scratch/
const SCRIPT_TWIN_OUT = '.scratch/drive-script';
// where the hold writes: its first half is the gate the `script` leg's last step runs, and the two legs run side by side
const API_HOLD_OUT = '.scratch/api-hold';
// a count of violations a gate printed: fg fails the build on one (fgBuild), and the static leg on one alike
const VIOLATION = '[1-9][0-9]* violation';

const LEGS = [
  // THE BUILD'S GATES, beside the browsers: a run builds its tree with its gates deferred (fgBuild, run-build.js
  // --gates=defer) and this leg runs them on it — run-build.js --gates=only, the run's build flags read as the build
  // reads them, then every row of buildSystem/gates.js through buildSystem/run-gates.js, the self-tests first and
  // alone. It holds what it runs at once, 8 node processes (run-selftests.js NODE_POOL, then run-gates.js POOL), as a
  // leg holds its browsers: the run's browsers fill the cores of its width, and a leg counted at none lives only in
  // the cores they leave idle — none, once the width is every core. Counted at none, it starved twice: beside the
  // presuite's suites on the virtual frame clock, whose pages compute without pause (2026-12-14: its self-tests ran
  // four times slower and one went 120 s without printing; docs/plans/verification-time-plan.md, unit 6.3), and in the
  // gauntlet at a width of 16 (2026-12-14: three times slower, 449–533 s against 151–156 s at 12, and two self-tests
  // failed in the run that passed alone; Fizzygum-tests/.scratch/width-16/BRIEF.md). The run fails when it fails, as
  // it failed when its build did (fgBuild's violation count included). A plain `fg build` still gates before it says
  // done. First in the table, so the serial path runs it first.
  { name: 'static', in: ['presuite', 'gauntlet'], browsers: 8,
    steps: [{ cwd: 'fizzygum', script: 'buildSystem/run-build.js', args: ['--gates=only', '{BUILD_FLAGS}'] }],
    passLine: "the build's gates passed", failLine: VIOLATION,
    headline: "selftests\\] (OK|FAIL)|the build's gates passed" },
  // THE PRESUITE'S CLOCK: its three suite legs (dpr1, script and its gate, paint) run on the virtual frame clock
  // (Fizzygum-tests/scripts/lib/virtual-clock-page.js, the runners' --clock=virtual): every wait keeps its length in page
  // time and costs only the CPU it needs, so the inner loop ends sooner on the same tests, references and rules. The
  // gauntlet plays them on the real clock, so a fault only the real clock shows is met there
  // (docs/plans/verification-time-plan.md, option A, stage 1).
  { name: 'dpr1', in: ['presuite', 'gauntlet'],
    steps: [{ suite: ['--shards={SHARDS}', '--clock=virtual'], in: ['presuite'] },
            { suite: ['--shards={SHARDS}'], in: ['gauntlet'] }],
    headline: SUITE, verb: 'suite' },
  // the suite in SCRIPT mode (--drive=script): the same tests driven by public method wherever a step or an intent
  // verb has a script body, judged against the SAME references — in the presuite from the axis's first day, so script
  // mode cannot rot (docs/archive/two-mode-tests-plan.md §4.6). Each test prints its DRIVE_ACCOUNT line into the log,
  // which Fizzygum-tests/scripts/drive-census.js reads. Then the scripting API's own gate: every call marked
  // `# scripting API` made straight by a test tagged scriptingApi (those tests alone, ~15 s;
  // Fizzygum-tests/scripts/scripting-api-gate.js; exit 2 = INVALID).
  { name: 'script', in: ['presuite', 'gauntlet'],
    steps: [{ suite: ['--drive=script', '--shards={SHARDS}', '--clock=virtual'], in: ['presuite'] },
            { cwd: 'tests', script: 'scripts/scripting-api-gate.js', args: ['{SHARDS}', '--clock=virtual'], in: ['presuite'] },
            { suite: ['--drive=script', '--shards={SHARDS}'], in: ['gauntlet'] },
            { cwd: 'tests', script: 'scripts/scripting-api-gate.js', args: ['{SHARDS}'], in: ['gauntlet'] }],
    headline: SUITE + '|scripting-api-gate: (OK|FAILED|INVALID)' },
  // The same gate HOLDING each marked call (--unnoticed), in the gauntlet alone: it plays and judges the tagged tests
  // again (the gate's first half, so the leg stands on its own), then makes each marked call a no-op in turn while the
  // tests that make it replay, each replay ending at its first failing test, one of which must. A leg of its own, not
  // the script leg's last step: as a step it could start only once that leg's suite and gate had ended, a chain no
  // browser could shorten, while as a leg the packer places it as it places any. So the two play that gate at times the
  // packer chooses, and an audited suite empties its audit dir as it starts: the hold writes under an --out= of its own,
  // or the one starting second would empty the buckets the other is about to read (seen 2026-12-25: INVALID, "played
  // with no audit bucket").
  { name: 'apihold', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/scripting-api-gate.js', args: ['{SHARDS}', '--unnoticed', '--out=' + API_HOLD_OUT] }],
    headline: 'scripting-api-gate: (OK|FAILED|INVALID)',
    // its diagnostic holds again only the calls the run's hold did not see noticed (unnoticed, or a replay that measured
    // nothing), each by its progress line, `  [k/N] <call>: <what it found>`
    diagnostic: { from: '^  \\[[0-9]+/[0-9]+\\] ([^ :]+): (?!noticed by )', arg: '--keys=' } },
  { name: 'dpr2', in: ['gauntlet'],
    steps: [{ suite: ['--dpr=2', '--shards={SHARDS}'] }],
    headline: SUITE },
  { name: 'webkit', in: ['gauntlet'],
    steps: [{ suite: ['--browser=webkit', '--shards={SHARDS}'] }],
    headline: SUITE },
  // THE ONE-BROWSER RIGS, in both runs: apps, parts, menusweep, pinsweep, graph, refs, census, serialization. A unit
  // of work closes on the presuite, and the gauntlet closes an arc and precedes a push, so the presuite holds every
  // leg that sees what no replay of the suite can and costs one browser: the product page's apps, a lazy part, every
  // menu row, every pin, the drain station, the docs' rules (the `refs` leg's second step), a frame laid again, a
  // saved world. What stays the gauntlet's alone is what costs a share of the width for minutes — the real clock, dpr 2
  // past the `fracplane` rider, WebKit, the finger, normal speed, the seven audits past paint's, the script twins past dpr 1, the
  // scripting API's hold, the headless self-tests — and the references' pixels, minutes of one core.
  { name: 'apps', in: ['presuite', 'gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/smoke-apps-headless.js', args: [] }],
    headline: 'APPS (OK|FAILED)',
    passLine: 'APPS OK', verb: 'apps' },
  // LAZY PARTS (arc 4 phase 2). Two rigs the suite structurally CANNOT cover: every SystemTest
  // runs on worldWithSystemTestHarness.html, which presets FIZZYGUM_EAGER_ALL_PARTS so no part is
  // ever lazy there (a part arriving mid-test would be frame-paced ⇒ cycle-count-dependent ⇒ the
  // DETERMINISM.md bug class). So laziness is only real on index.html, and only these two see it:
  // the load path (icon present, engine + 3D vendor absent, click ⇒ loads ⇒ renders pixels) and
  // the snapshot path (a saved world naming a class from an unloaded part loads it first — plus
  // the ORDERING assertion that a FAILED part load leaves the desktop standing, which is what
  // pins the pre-scan above loadWorldSnapshot's teardown). ~1 min for both.
  { name: 'parts', in: ['presuite', 'gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/parts-lazy-load-headless.js', args: [] },
      { cwd: 'tests', script: 'scripts/parts-snapshot-load-headless.js', args: [] },
      { cwd: 'tests', script: 'scripts/parts-lazy-icons-headless.js', args: [] }],
    headline: SUITE + '|LAZY PART (LOAD|SNAPSHOT LOAD) (OK|FAILED)', verb: 'lazyprobe' },
  // MENU CLICK SWEEP: fires every reachable menu item's ACTION and fails on a throw. The runtime
  // half of menu-action wiring; its static half (check-menu-actions.js) runs on the build. The gate
  // sees the shapes a text scan can see; this sees a parameter that IS read and is read as the
  // WRONG THING — createOpener asked a MenuItemWdgt for its `.contents` and crashed on every click,
  // and three SliderWdgt prompts threw behind a runtime tripwire nothing ever tripped, because the
  // suite drives menus heavily but does not click EVERY item.
  { name: 'menusweep', in: ['presuite', 'gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/menu-click-sweep-headless.js', args: [] }],
    headline: 'MENU CLICK SWEEP', verb: 'menusweep' },
  // EVERY PIN A CLASS ADVERTISES MUST BE SERVICEABLE. A PinSpec names its setter by STRING and the
  // dataflow dispatches it as consumer[name]?.call, so an unresolved one is offered, accepts a
  // wire, and silently does nothing forever. Runtime, not static, because pins() is COMPOSED and a
  // subclass can NARROW it — a text scan reports pins a class does not have. Its appearance section
  // found `corner radius` advertised by 16 classes with no setCornerRadius, which was ALSO a hard
  // throw in the shape's own prompt — a two-step gesture menusweep structurally cannot reach.
  { name: 'pinsweep', in: ['presuite', 'gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/pin-sweep-headless.js', args: [] }],
    headline: 'pin-sweep', verb: 'pinsweep' },
  // THE WIDGET-GRAPH LIVENESS CONTRACT (graph-edges §4.3 promotion). The `storage` leg gates the
  // classifier's IDEMPOTENCE; this gates its SEMANTICS through the REAL drain station: wire death
  // severs the living producer's record (no re-declaration/delivery into a corpse), the collector
  // files by containment ∪ flow ∪ reference (command confers nothing), close asks the same
  // question (anyReferenceOrWireIntoWdgt), and graphEdgesOut's super chains terminate
  // (SUPER_CHAIN_TERMINATES). One browser, ~35s. Fails on any check, STORAGE_INVARIANT token or console error.
  { name: 'graph', in: ['presuite', 'gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/graph-liveness-headless.js', args: [] }],
    headline: 'graph-liveness\\] OK|graph-liveness FAILED', verb: 'graph' },
  // THE HEADLESS SELF-TESTS (unrun-checks arc): every *-selftest-headless.js, found by NAME
  // (Fizzygum/buildSystem/lib/what-runs.js) — the proofs that need the built page: every audit
  // prelude installs clean (incl. the ones only a person injects), heap-forensics sees a planted
  // closure leak, the settle leg's cached-vs-SLOW oracle bites, and EVERY gauntlet leg's bite-proof
  // runs that leg's gate on planted input and plants each of its rules (control, plants, INVALIDs).
  // The node-tier self-tests run on every BUILD. It is SHARDED: its files fill the browsers fg gives it
  // (run-selftests.js --pool), longest first, a file holding one, or two where its header says `// browsers: 2` (a
  // proof whose rule needs two pages at once), so the leg holds what it runs.
  { name: 'selftests', in: ['gauntlet'],
    steps: [{ cwd: 'fizzygum', script: 'buildSystem/run-selftests.js', args: ['--headless', '--pool={SHARDS}'] }],
    headline: '\\[selftests\\] (OK|FAIL)',
    // its diagnostic runs again only the files that failed, each named by its own line (a file is a whole proof that
    // shares nothing with the others, so "this file alone" asks what "the leg alone" asked of it)
    diagnostic: { from: '^  SELFTEST_(?:FAILED|NO_VERDICT|VACUOUS)  (\\S+)  \\(exit ', arg: '--only=' } },
  // paint-truthfulness gate (plan 5.3): the whole suite must stay paint-truthful — a forced full repaint of each
  // test's settled end-state must not change any pixel (a delta = a dropped invalidation / D2-class ghost region).
  { name: 'paint', in: ['presuite', 'gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/run-paint-audit.js', args: ['--shards={SHARDS}', '--clock=virtual'], in: ['presuite'] },
            { cwd: 'tests', script: 'scripts/run-paint-audit.js', args: ['--shards={SHARDS}'], in: ['gauntlet'] }],
    headline: SUITE + '|GATE (PASSED|FAILED|INVALID)|OFFENDERS \\(' },
  // runtime audit gates (layering/naming §5b/§9.6, end-of-cycle drawdown §8): the apply-2x2 lattice, callback
  // settle-neutrality, careless end-of-cycle pushes + paint-time schedules. ~1.5 min each.
  { name: 'tiernaming', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/tier-naming-audit/tier-naming-gate.js', args: ['{SHARDS}'] }],
    headline: SUITE + '|GATE (PASSED|FAILED|INVALID)' },
  { name: 'settle', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/notification-settle-audit/settle-gate.js', args: ['{SHARDS}'] }],
    headline: SUITE + '|GATE (PASSED|FAILED|INVALID)' },
  { name: 'capstone', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/end-of-cycle-audit/capstone-gate.js', args: ['{SHARDS}'] }],
    headline: SUITE + '|GATE (PASSED|FAILED|INVALID)' },
  // reference PIXEL integrity (no browser): decode every SWCanvas ref (1842 and growing — the count
  // tracks the suite) and assert each re-hashes to its stored hashOfData. The build's check-refs call
  // is STRUCTURAL only (0.2s) — this is the pixel half, kept off the build because paying it on every
  // inner-loop build to check refs that only change on a recapture is a bad trade.
  // It decodes every reference (~4.2k PNGs, ~2 Mpx each) and hashes its pixels on ONE core: one of the
  // budget's places. And the DOCS ratchet (check-doc-narration.js, a hard zero): docs prose must not block a
  // BUILD, so it is checked at the commit point, here, rather than only when someone runs it.
  // The presuite runs the docs ratchet alone, about a second. The pixel half is the gauntlet's: minutes of one core,
  // as long as the presuite's suites take, for references that change only on a recapture, where each capture runs
  // it on the references it writes (run-macro-test-headless.js); and both gauntlets this
  // leg failed (2026-12-06 an open BACKLOG item too long, 2026-12-10 a narrating phrase) it failed in the docs.
  { name: 'refs', in: ['presuite', 'gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/check-refs.js', args: ['--pixels', '--quiet'], in: ['gauntlet'] },
      { cwd: 'fizzygum', script: 'buildSystem/check-doc-narration.js', args: [] }],
    headline: 'FAIL|verified consistent|consistency FAILED|^OK — [0-9]+ docs', verb: 'doc-narration' },
  // settle-re-visit standing gate (up-edge endgame close, 2026-07-17): one dpr1 suite pass under
  // the counting prelude; the profile must equal the committed baseline — which is EMPTY, so ANY
  // re-visit anywhere = a convergence regression. Sharded like the other gates; standalone
  // `fg revisits` runs the gate's own default (6 shards).
  { name: 'revisits', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/revisit-gate.js', args: ['{SHARDS}'] }],
    headline: SUITE + '|revisit-gate: (OK|FAILED|INVALID)|DRIFT |GATE INVALID', verb: 'revisits' },
  // arrange-idempotence oracle (owner-directed 2026-07-17, same close as revisits): ONE page,
  // battery + post-order force-re-lay sweep in a single evaluate — ~10s.
  { name: 'census', in: ['presuite', 'gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/staleness-census.js', args: [] }],
    headline: 'CENSUS (OK|FAILED)', verb: 'census' },
  // serialization gates (promoted 2026-07-22, owner-directed — its 22 spreadsheet checks had
  // sat broken and UNNOTICED since the 2026-07-19 SpreadsheetWdgt rename because nothing ran
  // the rig at commit points): the round-trip characterization rig (widget + world legs,
  // native + SWCanvas, ONE browser, ~3 min) then the file:// save/load rig. Both must pass.
  { name: 'serialization', in: ['presuite', 'gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/serialization-roundtrip-headless.js', args: [] },
      { cwd: 'tests', script: 'scripts/serialization-file-roundtrip-headless.js', args: [] }],
    headline: SUITE + '|SERIALIZATION RIG (OK|FAILED)|FILE ROUND-TRIP (OK|FAILED)' },
  // bin/shelf storage DEEP AUDIT (Tier B, bin-shelf-eager-sorting-plan.md Phase 5): one dpr1
  // suite pass under the storage prelude — per-test force-drain + FROM-SCRATCH reclassify
  // asserting ZERO moves (idempotence) + structural residue; the profile must be EMPTY (no
  // baseline file on purpose). Tier A (the STORAGE_INVARIANT console token) already rides
  // every suite leg; this leg catches classifier self-disagreement, which Tier A cannot.
  { name: 'storage', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/storage-invariant-gate.js', args: ['{SHARDS}'] }],
    headline: SUITE + '|storage-gate: (OK|FAILED|INVALID)|GATE INVALID', verb: 'storage' },
  // the island buffer cache's standing check (island-buffer-truth-plan.md §6.2): one dpr1 suite pass under the
  // island-truth prelude, which asks after every cycle whether each kept island buffer is its content and whether the
  // screen is its buffers composited; the profile must be EMPTY (no baseline file on purpose); exit 2 = INVALID.
  { name: 'islandtruth', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/island-truth-gate.js', args: ['{SHARDS}'] }],
    headline: SUITE + '|islandtruth-gate: (OK|FAILED|INVALID)|GATE INVALID', verb: 'islandtruth' },
  // VM-truth object-lifetime gate (Arc B, world-vm-truth-riders plan): one dpr1 suite pass
  // under the forced-GC prelude — every destroyed widget must be GC-collectible one teardown
  // later (closure retention the in-band WORLD_INVENTORY gate cannot see) + the post-GC
  // heap-floor ceiling; exit 2 = INVALID (measured nothing — the wrapper refuses to read an
  // unmeasured run as green). Chrome-only by design; the webkit leg keeps the in-band tier.
  { name: 'vmtruth', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/vm-truth-gate.js', args: ['{SHARDS}'] }],
    headline: SUITE + '|vm-truth-gate: (OK|FAILED|INVALID)|GATE INVALID', verb: 'vmtruth' },
  // THE FINGER LEG (Plan 4): the whole suite replayed as a FINGER — the toolkit translates every
  // intent verb into the touch gesture carrying the same intent, and the run matches the finger
  // reference axis (…/ceilPixRatio_<N>/finger/). WebKit + dpr2 = "an iPad" for this suite's
  // purposes (ruling H2); references are captured on Chrome and reused, as the mouse ones are.
  { name: 'finger', in: ['gauntlet'],
    steps: [{ suite: ['--pointer=finger', '--browser=webkit', '--dpr=2', '--shards={SHARDS}'] }],
    headline: SUITE, verb: 'finger' },
  // THE WATCHED SPEED: the suite at the speed a person watching the harness page sees it played (--speed=normal, the
  // page's default), under a mouse and as a finger. Every other replay plays at `fastest`, where a gesture's spans are
  // 3% of what a test asks for, so a gesture that meets a recognition window only at its full length passes them all
  // and fails the person watching: a plain window drag whose rest outlasted the drag-embed dwell armed an embed, and a
  // finger's drag was sampled by the span it played in (eight tests under a mouse and seventeen under a finger,
  // unseen until counted, 2027-01-01: Fizzygum-tests/DETERMINISM.md §3s). On the virtual frame clock, as the
  // presuite's suites are: at this speed the real clock takes 22 minutes of eight browsers for the failures the
  // virtual one showed in three.
  //   EACH HOLDS TWICE THE BROWSERS IT LAUNCHES, as the static leg holds its node processes: 2 shards, counted 4. A page
  // on the virtual clock computes without pause, and its browser keeps two cores busy where a real-clock one keeps
  // under one (measured 2027-01-01, the machine's own load taken off: 2 browsers at this speed 4.1 cores and 4
  // browsers 8.9, 4 at `fastest` 8.2 on the virtual clock and 3.4 on the real one). Counted at their shards, 4 each,
  // the two started beside the static leg and took eighteen cores of sixteen: eight of its self-tests ran 250 to 290 s
  // side by side and four gate launches passed their 120-s bound (2027-01-01).
  { name: 'normalspeed', in: ['gauntlet'], browsers: 4,
    steps: [{ suite: ['--speed=normal', '--clock=virtual', '--shards=2'] }],
    headline: SUITE },
  { name: 'normalspeed-finger', in: ['gauntlet'], browsers: 4,
    steps: [{ suite: ['--speed=normal', '--clock=virtual', '--pointer=finger', '--shards=2'] }],
    headline: SUITE },
  // THE SCRIPT TWINS (docs/archive/two-mode-tests-plan.md, Phase 7): every other replay of the suite again, driven by
  // public method wherever a step or a verb has a script body (--drive=script), held to the same references and the
  // same audits — a script body that leaves a different world, or reaches it by a path an audit refuses, is seen at
  // every density, on both engines and under every audit, as a gesture is. The `script` leg above is dpr1's twin. An
  // audit gate's twin writes its audit dir and suite log under an --out= of its own, so the two run side by side.
  { name: 'dpr2-script', in: ['gauntlet'],
    steps: [{ suite: ['--dpr=2', '--drive=script', '--shards={SHARDS}'] }],
    headline: SUITE },
  { name: 'webkit-script', in: ['gauntlet'],
    steps: [{ suite: ['--browser=webkit', '--drive=script', '--shards={SHARDS}'] }],
    headline: SUITE },
  { name: 'paint-script', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/run-paint-audit.js', args: ['--shards={SHARDS}', '--drive=script'] }],
    headline: SUITE + '|GATE (PASSED|FAILED|INVALID)|OFFENDERS \\(' },
  { name: 'tiernaming-script', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/tier-naming-audit/tier-naming-gate.js', args: ['{SHARDS}', '--drive=script', '--out=' + SCRIPT_TWIN_OUT] }],
    headline: SUITE + '|GATE (PASSED|FAILED|INVALID)' },
  { name: 'settle-script', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/notification-settle-audit/settle-gate.js', args: ['{SHARDS}', '--drive=script', '--out=' + SCRIPT_TWIN_OUT] }],
    headline: SUITE + '|GATE (PASSED|FAILED|INVALID)' },
  { name: 'capstone-script', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/end-of-cycle-audit/capstone-gate.js', args: ['{SHARDS}', '--drive=script', '--out=' + SCRIPT_TWIN_OUT] }],
    headline: SUITE + '|GATE (PASSED|FAILED|INVALID)' },
  { name: 'revisits-script', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/revisit-gate.js', args: ['{SHARDS}', '--drive=script', '--out=' + SCRIPT_TWIN_OUT] }],
    headline: SUITE + '|revisit-gate: (OK|FAILED|INVALID)|DRIFT |GATE INVALID' },
  { name: 'storage-script', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/storage-invariant-gate.js', args: ['{SHARDS}', '--drive=script', '--out=' + SCRIPT_TWIN_OUT] }],
    headline: SUITE + '|storage-gate: (OK|FAILED|INVALID)|GATE INVALID' },
  { name: 'islandtruth-script', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/island-truth-gate.js', args: ['{SHARDS}', '--drive=script', '--out=' + SCRIPT_TWIN_OUT] }],
    headline: SUITE + '|islandtruth-gate: (OK|FAILED|INVALID)|GATE INVALID' },
  { name: 'vmtruth-script', in: ['gauntlet'],
    steps: [{ cwd: 'tests', script: 'scripts/vm-truth-gate.js', args: ['{SHARDS}', '--drive=script', '--out=' + SCRIPT_TWIN_OUT] }],
    headline: SUITE + '|vm-truth-gate: (OK|FAILED|INVALID)|GATE INVALID' },
  // ---- the presuite alone
  // fractional-plane dpr2 rider (PRESUITE-ONLY): the reparent-transparency figure landing is
  // the one legitimately-fractional plane-geometry class, and every pixel divergence it can
  // cause rounds identically at dpr 1 — the dpr1 suite is BLIND to it; only a dpr2 render sees
  // a regression (appearance local-coords arc: a real one shipped through three green
  // presuites and was caught only by the close gauntlet). This leg is the inner loop's only
  // dpr2 eye, over exactly the two fractional-scene tests; the gauntlet's full dpr2 leg
  // subsumes it, so it is deliberately NOT a gauntlet leg.
  { name: 'fracplane', in: ['presuite'],
    steps: [{ cwd: 'tests', script: 'scripts/run-sequence-headless.js', args: ['--dpr=2', 'SystemTest_macroDropIntoRotatedStretchablePanelStretchesOnResize', 'SystemTest_macroDropStrokedRectIntoRotatedPanel'] }],
    headline: 'run-sequence:|failed  :', verb: 'run-sequence' },
];

const RUNS = ['gauntlet', 'presuite'];
const PLACES = new Set(RUNS);
const SHARDS = '{SHARDS}';
const BUILD_FLAGS = '{BUILD_FLAGS}';
const CWDS = new Set(['tests', 'fizzygum']);
// what fg's suite step runs (in the tests repo)
const SUITE_RUNNER = 'scripts/run-all-headless.js';

// Does the row take its browsers from the budget as shards? (a step whose arguments hold {SHARDS})
const isSharded = (r) => (r.steps || []).some((s) => (s.suite || s.args || []).some((w) => String(w).includes(SHARDS)));
// Does a step play in this run? Every step does where no run is named (a leg run on its own); one with an `in` only
// in a run it names.
const stepRunsIn = (s, place) => typeof place !== 'string' || !Array.isArray(s.in) || s.in.includes(place);
// The browsers a row holds at once: its shards (given), or its `browsers` (default 1).
const browsersOf = (r, shards) => (isSharded(r) ? shards : r.browsers === undefined ? 1 : r.browsers);
// A step's words as it runs: {SHARDS} the shards the leg was given, {BUILD_FLAGS} the run's build flags, spread.
const expandArgs = (words, shards, buildFlags = []) =>
  words.flatMap((w) => (w === BUILD_FLAGS ? buildFlags : [String(w).split(SHARDS).join(String(shards))]));

// Every reason the table cannot be run, as lines (empty: it can). A name twice; a row no run schedules (it would vouch,
// in lib/what-runs.js, for programs nothing runs); an unknown run; a run holding no leg; a step that is neither a suite
// step nor a script step with a known cwd and a script (a step carries no alarm: fg bounds every step by its QUIET
// rule); a step's `in` naming a run its row is not in, or a run of the row none of whose steps plays; a placeholder this
// table does not define, or {BUILD_FLAGS} inside a word; a `browsers` that is not a whole number, or not one for each
// run of its row and no other, or one on a sharded row (which takes its shards instead); a headline or a failLine
// that is no regular expression.
function tableErrors(legs = LEGS) {
  const errors = [], seen = new Set();
  for (const r of legs) {
    const at = 'leg ' + JSON.stringify(r.name);
    if (!r.name || !/^[a-z0-9-]+$/.test(r.name)) errors.push(at + ': a name is lower-case letters, digits and dashes');
    if (seen.has(r.name)) errors.push(at + ': named twice');
    seen.add(r.name);
    if (!Array.isArray(r.in) || !r.in.length) errors.push(at + ': no run holds it');
    else for (const w of r.in) if (!PLACES.has(w)) errors.push(at + ': unknown run ' + JSON.stringify(w));
    if (!Array.isArray(r.steps) || !r.steps.length) errors.push(at + ': no step');
    else for (const s of r.steps) {
      const words = s.suite || s.args || [];
      if (s.in !== undefined && (!Array.isArray(s.in) || !s.in.length || !s.in.every((w) => (r.in || []).includes(w)))) {
        errors.push(at + ': a step\'s `in` names some of its row\'s runs');
      }
      if (s.suite) { if (s.script || s.cwd || s.alarm !== undefined) errors.push(at + ': a suite step is fg\'s suite step alone'); }
      else if (!CWDS.has(s.cwd) || !s.script || !Array.isArray(s.args) || s.alarm !== undefined) errors.push(at + ': a step is { suite } or { cwd, script, args }');
      for (const w of words) for (const m of String(w).match(/\{[A-Z_]+\}/g) || []) {
        if (m !== SHARDS && m !== BUILD_FLAGS) errors.push(at + ': unknown placeholder ' + m);
        else if (m === BUILD_FLAGS && w !== BUILD_FLAGS) errors.push(at + ': {BUILD_FLAGS} is a word of its own');
      }
      for (const w of words) if (typeof w !== 'string' || !w.length || /[\t\n]/.test(w)) errors.push(at + ': an argument is a non-empty string with no tab or line break');
      if (s.script !== undefined && (typeof s.script !== 'string' || /[\t\n ]/.test(s.script))) errors.push(at + ': a script is a path with no tab, space or line break');
    }
    if (Array.isArray(r.in) && Array.isArray(r.steps)) {
      for (const w of r.in) if (!r.steps.some((s) => stepRunsIn(s, w))) errors.push(at + ': the ' + w + ' runs none of its steps');
    }
    if (r.browsers !== undefined && !(Number.isInteger(r.browsers) && r.browsers >= 0)) errors.push(at + ': its browsers is a whole number');
    if (r.browsers !== undefined && isSharded(r)) errors.push(at + ': a sharded row takes its shards, never `browsers`');
    try { new RegExp(r.headline); } catch (e) { errors.push(at + ': its headline is no regular expression'); }
    if (r.failLine !== undefined) { try { new RegExp(r.failLine); } catch (e) { errors.push(at + ': its failLine is no regular expression'); } }
    for (const [field, v] of [['headline', r.headline], ['passLine', r.passLine], ['failLine', r.failLine]]) {
      if (v !== undefined && (typeof v !== 'string' || !v.length || /[\t\n]/.test(v))) errors.push(at + ': its ' + field + ' is a non-empty line with no tab');
    }
    if (typeof r.passLine === 'string' && /[.[\]*^$\\]/.test(r.passLine)) errors.push(at + ': its passLine is plain text (no . [ ] * ^ $ \\): fg searches the log for it as written');
    if (r.diagnostic !== undefined) {
      const d = r.diagnostic;
      if (!d || typeof d !== 'object' || Object.keys(d).sort().join() !== 'arg,from') errors.push(at + ': its diagnostic is { from, arg }');
      else {
        let groups = 0;
        try { groups = typeof d.from === 'string' && !/[\t\n]/.test(d.from) ? new RegExp(d.from + '|').exec('').length - 1 : 0; } catch (e) { groups = 0; }
        if (groups < 1) errors.push(at + ': its diagnostic\'s `from` is a regular expression on one line whose first group names what failed');
        if (typeof d.arg !== 'string' || !/^--[a-z][a-z-]*=$/.test(d.arg)) errors.push(at + ': its diagnostic\'s `arg` is a flag ending in =, the names following it');
        if (!Array.isArray(r.steps) || r.steps.length !== 1 || !r.steps[0].script) errors.push(at + ': a row with a diagnostic has one step, a script, which its replay gives the names');
      }
    }
  }
  for (const w of RUNS) if (!legs.some((r) => (r.in || []).includes(w))) errors.push('the ' + w + ' holds no leg');
  return errors;
}

// The legs a place runs, by name, in table order: 'gauntlet' or 'presuite'.
function legsIn(where, legs = LEGS) {
  if (!PLACES.has(where)) throw new Error('no place ' + JSON.stringify(where) + ' (gauntlet or presuite)');
  return legs.filter((r) => r.in.includes(where)).map((r) => r.name);
}
function legNamed(name, legs = LEGS) {
  const r = legs.find((x) => x.name === name);
  if (!r) throw new Error('no leg named ' + JSON.stringify(name) + ' in buildSystem/legs.js');
  return r;
}

// What a failed leg's diagnostic gives its one step more: its row's `diagnostic` read over the lines of the run's log —
// every name the regular expression's first group captured, once each, in the order the log gave them — as one
// argument; none (the leg replays whole) for a row with no diagnostic, or a log that names nothing.
function diagnosticArgs(row, lines) {
  if (!row.diagnostic) return [];
  const re = new RegExp(row.diagnostic.from), names = [];
  for (const l of lines) { const m = re.exec(l); if (m && m[1] && !names.includes(m[1])) names.push(m[1]); }
  return names.length ? [row.diagnostic.arg + names.join(',')] : [];
}

// fg's usage lines that name legs: the presuite's, the gauntlet's, and what a leg that fails gets.
function roster(legs = LEGS) {
  const pad = ' '.repeat(44);
  return ['  fg presuite [buildflags]                  INNER LOOP: build + ' + legsIn('presuite', legs).join(' ∥ ') + ', sharing the budget',
    '  fg gauntlet                               build + every leg under ONE budget of browsers (the machine\'s width),',
    pad + 'a leg wider than a share first, then longest first: [' + legsIn('gauntlet', legs).join('|') + '];',
    pad + 'a leg that fails is run once more, alone, after the run — a DIAGNOSTIC',
    pad + '(what failed, where its row says how): FAIL(passed-alone) or FAIL; the run fails either way.'];
}

module.exports = { LEGS, RUNS, SUITE_RUNNER, VIOLATION, isSharded, browsersOf, expandArgs, stepRunsIn, tableErrors, legsIn, legNamed, diagnosticArgs, roster };

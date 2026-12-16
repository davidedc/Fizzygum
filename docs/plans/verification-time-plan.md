# Verification time — options to shorten the gauntlet, each held to what it verifies — PLAN

**PLAN ONLY. Written to be executed COLD by an LLM/engineer with ZERO prior context.**

**Status.** AUTHORED 2026-12-13 on Fable; RULED by the owner the same day and three times on 2026-12-14 (§9.1
records each ruling); executed under §0.5 (the ledger: `Fizzygum-tests/.scratch/verification-time-exec/LEDGER.md`),
every unit done or declined by 2026-12-14. Landed: units 1 to 5 (F, B, C, G, H); unit 6's clock and rail (6.1, 6.2:
`--clock=` on every runner); the VM-truth gate's weak hold, the answer to A-S3's first finding; and stage 1 with M:
the presuite's suites play on the clock, its `static` leg holds the 8 node processes it runs, and a headless run
draws no watcher aids. The presuite went from 418 s to 284 s (three runs), the gauntlet's legs are unchanged (unit
6.3's as-built note). A's four spikes passed their rules. Stage 2 and E are declined (§9.1). Nothing it owns is
open. After it, the width-16 arc (2026-12-14/15, ledger `Fizzygum-tests/.scratch/width-16/LEDGER.md`) made the
budget's width every core (16 here) and the `static` leg hold its 8 in the gauntlet too: §1's width of 12 is the
machine as measured here. On 2026-12-16 the owner ruled the cadence (§9.1, its last ruling): a unit of work closes on
the presuite, which holds the eight one-browser legs too, and the gauntlet closes an arc and precedes every push.
Every number marked MEASURED and carrying no date of its own was taken on 2026-12-13 on the machine of §1.1
with no change to any tracked file: the probes are under `Fizzygum-tests/.scratch/verification-time/` (gitignored,
local; §8 lists them and how to run each again).

**MANDATE.** Cut the wall-clock of verification — the 32-leg `fg gauntlet` first, `fg presuite` second — WITHOUT
lowering what a green run proves. Each option states what it changes, the time it saves and whether that time is
measured or estimated, what verification it keeps, what it could lose and how the loss is closed, what it costs to
build, its risk, and how to PROVE it loses nothing. The proof's standard is one sentence (§2): **a planted fault
the present run catches is still caught.** An option that trades verification for time says so in its heading and
is the owner's call; it is never folded into an option that does not.

Lines cited as `file:line` were current at Fizzygum `e8b9237d` and Fizzygum-tests `9e148435ac`. They drift. The
function name or the quoted code is authoritative: grep it fresh before trusting a line number. Paths are relative
to the umbrella directory `Fizzygum-all/` unless they start with `/`.

---

## 0. Orientation

### 0.1 The project, in five lines

- **Fizzygum** is a CoffeeScript GUI framework drawn on one HTML5 `<canvas>`. Three sibling git repos sit under an
  umbrella directory that must be named `Fizzygum-all`: `Fizzygum/` (framework source, the build, the `fg` wrapper),
  `Fizzygum-tests/` (the SystemTest suite, 612 tests on 2026-12-13, and every headless runner and rig under
  `scripts/`), `Fizzygum-builds/` (generated output, never edited).
- A **SystemTest** is a macro: a generator that drives the running world with real input events and compares canvas
  screenshots, byte for byte by a SHA-256 of the raw pixels, against committed references. The page that runs them,
  `Fizzygum-builds/latest/worldWithSystemTestHarness.html`, draws with SWCanvas, a software rasterizer, so the
  pixels are the same on every engine and machine.
- **`fg`** (`Fizzygum/fg`, run by absolute path: `/Users/davidedellacasa/code/Fizzygum-all/fg`) wraps every
  cross-repo workflow. Run bare, it prints its verbs. `fg status` is the one-command orientation.
- Everything a run fails on is a named RULE of a gate, and every rule is proven to bite by a planted fault at every
  build (static gates) or in the gauntlet's `selftests` leg (browser gates):
  `Fizzygum/docs/architecture/lint-and-static-checks.md` §3.
- The three `CLAUDE.md` files (umbrella, `Fizzygum/`, `Fizzygum-tests/`) are the standing instructions. Read them
  before any unit of this plan.

### 0.2 The two tiers, and what a green gauntlet proves

- **`fg presuite`** — the inner loop: lint, build, then four legs side by side: the suite at dpr 1 (`dpr1`), the
  suite driven by public method (`script`), the paint audit (`paint`) and a two-test dpr-2 rider (`fracplane`).
  MEASURED 2026-12-13 10:48: 444 s (dpr1 398 s, script 277 s, paint 399 s, fracplane 6 s, lint and the build ~45 s).
- **`fg gauntlet`** — the commit point: lint, build, then 32 legs under one budget of browsers. MEASURED: 3783 s
  (63 min) on 2026-12-13 09:34–10:37, every leg PASS; the run before it, with one failing leg, 4968 s (83 min).
  Of the seventeen 32-leg gauntlets kept in `/tmp/fg-gauntlet-*.log` from 2026-12-10 to 12-13, the fifteen green
  ones took 59.6 to 70.2 min.

What the 32 legs are, by what each one proves (the table that defines them is `Fizzygum/buildSystem/legs.js`; §1.3
has their measured costs):

| kind | legs | what a green one proves |
|---|---|---|
| suite replay, events | `dpr1`, `dpr2`, `webkit`, `finger` | every test's pixels match at dpr 1 and 2, under Chrome and WebKit, by mouse and by finger |
| audited suite replay, events | `paint`, `tiernaming`, `settle`, `capstone`, `revisits`, `storage`, `islandtruth`, `vmtruth` | the whole suite again at dpr 1 under ONE instrument each (a page prelude): paint truthfulness, tier naming, settle neutrality plus the cached-versus-slow oracle, end-of-cycle state, settle re-visits, the storage classifier's fixpoint, island buffers, object lifetime by the VM's own reachability |
| the script twins | `script`, `dpr2-script`, `webkit-script`, `paint-script`, and a `-script` twin of each of the seven audits | every replay above except `dpr1` and `finger` again with the suite driven by public method (`--drive=script`); `script` is `dpr1`'s twin and then runs the scripting-API gate and, in the gauntlet only, its no-op hold (§1.6) |
| one-browser rigs | `apps`, `parts`, `menusweep`, `pinsweep`, `graph`, `census`, `serialization`, `refs` | what the suite's page cannot show: product pages, lazy parts, every menu action, every pin, the graph contract, serialization, the reference files |
| the proofs | `selftests` | every rule of every browser gate above is planted and seen failing by its own line (30 files, 814 cases) |

### 0.3 What is already ruled (do not reopen without a new reason)

The loop that last worked on this, "test runs fit the machine" (2026-12-08/09; its ledger is
`Fizzygum-tests/.scratch/test-determinism-loop/LEDGER.md`, local), left these rulings. Each binds this plan.

1. **One budget of browsers, its width the machine's performance cores** (12 here), a quarter of it to each
   sharded leg, legs started longest first, no waves (`Fizzygum/buildSystem/fg-commit-point.js`, the comments THE
   BUDGET, THE WIDTH, THE SHARE above `budgetWidth`, `:550`, and `shareOf`, `:562`). The reason is in that comment:
   past the fast cores every browser slows, "and every wall-clock reading in the run measures contention instead of
   the work".
2. **A step is bounded by its progress, never by a time** (the QUIET rule, `QUIET_SECS`, `fg-commit-point.js:571`).
3. **A failed leg FAILS the run.** It is run once more alone as a DIAGNOSTIC (`collectAndRetry`, `:618`), tallied
   `FAIL(passed-alone)` or `FAIL`, never a pass. No runner or gate retries a failure into a pass (the owner's
   ruling of 2026-12-09, the ledger's Q4).
4. **Q2 is DECLINED** (the owner, 2026-12-09; the ledger's words): "composing the replays tangles legs that are
   each one simple thing (one prelude, one verdict, one bite-proof) for ~12–15 min a gauntlet … Each audit stays
   its own replay; not a backlog item." Option J of this plan
   revisits it, says so, gives the one new fact, and is not recommended.
5. **A fuzz or a nondeterministic probe is never a gate**, and a failure is never a reason to recapture a reference.

### 0.4 Reframes (read these twice)

**R1 — The gauntlet is already at its packing floor.** The 32 legs of the 2026-12-13 run cost 44,119
browser-seconds (a leg's seconds times the browsers it holds). Over a width of 12 that is a floor of 3677 s; the
run took 3783 s, its build included. fg's packer, replayed on paper over the measured legs
(`.scratch/verification-time/sim.js`), ends at 3737 s with 1.6 % of the budget idle. **With a true hint for every
leg, no ordering of the present legs saves more than about a minute** (the one case of a false hint is §1.2's,
option F). Time comes down only by (a) not holding browsers that do nothing, (b) making a replay cost fewer
browser-seconds, or (c) running less, less often, or elsewhere.

**R2 — A suite replay waits; it does not compute.** Twelve browsers playing the suite at dpr 1 use 5 of the 12
fast cores (MEASURED: 498 % browser CPU, §1.4; fg's own comment THE BUDGET says the same: "a test browser here
is mostly WAITING"). A macro at `speed=fastest` still waits real milliseconds — a
click's 100 ms hold, a drag's 300 ms, the 350 ms click guard, every numeric `yield N`, 200 ms before each test's
macro starts — and the world cycles once per 60 Hz frame however little a cycle has to do. Twenty-three of the 32
legs are suite replays: 33,657 of the 44,119 browser-seconds (76 %). Option A removes the waiting and nothing
else; MEASURED, the same 612 tests pass in 52 s where they take 148 s (a rested machine; §3 A has the rest). That
is one replay alone; a whole gauntlet gains far less (R6).

**R3 — Three places hold browsers that verify nothing.** The `selftests` leg reserves 6 browsers and runs 3 files
at a time, most of them one browser each (§1.5). The no-op hold replays every test of a marked call after the first
one has already failed (§1.6). A finished shard's browser stays reserved until its leg's slowest shard ends (§1.4).
None of the three is a check. Options B, C and E remove them.

**R4 — "It ran the code" is a ceiling on "it would notice".** Change-aware selection (run only the tests that reach
the change) was measured against the last 80 source commits: it selects 86 % of the suite on average, 100 % for the
median commit (§3 K). In this framework nearly every test runs nearly every core method. Selection is a weak lever
here, and it is not a recommendation.

**R5 — Do not widen the budget on the real clock.** Sixteen, twenty and twenty-four browsers finish one suite
sooner (128 s, 133 s, 112 s against 148 s, MEASURED §1.4), and that was known (the earlier ledger's U1: 4.98
tests/s at 20 against 3.63 at 10). It was declined for the reason in ruling 1, and that reason stands while the
page's time is the wall clock. Option A is what removes the reason: under a virtual clock the page's time no longer
measures contention.

**R6 — A whole gauntlet is mostly computing, and that is a floor.** R2 is about one dpr-1 replay with the
machine to itself. A gauntlet also holds the dpr-2 and WebKit replays, the two oracle legs, the proofs and the
hold, which compute most of the time; and under option A's clock a browser wants more than one core, so twelve
of them want more fast cores than the machine has. MEASURED (§3 A, the second prototype gauntlet): under the clock the
gauntlet's browsers used 12.6 cores through the virtual part of the run, on a machine with twelve fast
ones that slows under such a load (§1.1). So the clock takes 44 % off the presuite and about 8 min off the
gauntlet (52.5 min against 63, in a table that also carries option B and part of C). Past it, time comes from
shards that end together (option E, worth more under the clock), from running less at a commit point (options
I, J, D, the oracle in one leg), from more cores (option L), or from a cheaper product.

### 0.5 Cold-execution protocol (binds every unit of §7)

1. **Orient:** `/Users/davidedellacasa/code/Fizzygum-all/fg status`. All three repos clean (this plan's own file
   may be the one untracked file in Fizzygum), no RUNNING verdict, no
   leftover browsers, no CPU hog named on its `machine:` line. Read the three `CLAUDE.md` files.
2. **Absolute paths everywhere**, `git -C <repo>` for every git command, `fg` by its absolute path. The shell's
   working directory is not to be trusted.
3. **One long operation at a time.** Every headless runner kills every test browser when it starts, and `fg`
   refuses a second long operation. Never start a runner while another runs.
4. **Long runs go in the background, to a log**, and are waited for by the harness's own completion notice:
   `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-<unit>.log 2>&1`. Never pipe a gating
   `fg` call through `| tail` or `| grep` (the pipe masks the exit code). Never write a foreground sleep-and-poll
   loop. Peek a running verdict (`cat /tmp/fg-gauntlet.verdict`) at most every five minutes.
5. **There is no GNU `timeout`:** `perl -e 'alarm shift; exec @ARGV' <secs> <cmd…>`.
6. **`Fizzygum-builds/latest/js/tests` is a symlink into the tests repo.** Never put a trailing slash on it in an
   `rm` or a `find`: that deletes the real suite.
7. **Never `git stash`.** A clean-tree comparison is a `git worktree`.
8. **Probes live under `Fizzygum-tests/.scratch/`** (Node resolves `require` from the script's directory).
9. **Commit and push only on the owner's word**, one unit a commit, `git commit -F <file>` (a backtick in a `-m`
   string is run by the shell). A unit is closed by `fg gauntlet` green on its tree, and its own proof (§2) green.
10. **A gate finding is answered by its class** (`Fizzygum/docs/architecture/lint-and-static-checks.md` §3b): an
    invariant is fixed at its cause; a budget may be raised in the same change with its dated reason. A shape is
    never bent to fit a count.
11. **Stop and report** when a spike's decision rule says so, when a second fix shape has been falsified, or when a
    step would lower what a leg verifies in a way this plan does not name.

---

## 1. How a gauntlet spends its hour (the mechanism, and the measurements)

### 1.1 The machine

A 14-inch MacBook Pro (`Mac16,6`): Apple M4 Max, 12 performance and 4 efficiency cores, 128 GB, macOS 15.6.1,
Node 22.15.0, on mains power. Every Chrome is `chrome-headless-shell` launched by `launchHeadlessChrome`
(`Fizzygum-tests/scripts/lib/headless-driver.js`); WebKit is Playwright's. All measurements of 2026-12-13 ran with
`fg status` naming no CPU hog; the day's background daemons (Spotlight's store, Photos' analysis, a backup
client) took about one core between them throughout. One hog went unnamed: the legacy screensaver ran beside every
measurement from 2026-12-11 to 12-14 at about a third of a core, under the half a core `lib/machine-hogs.js` then
asked of it (found 2026-12-14; since then fg refuses every long run while it runs).

**It is a laptop, and it slows under sustained all-core load.** MEASURED
2026-12-13: the same run (the suite under option A's clock, 12 browsers, every core busy) took 52 s on a rested
machine, three times out of three; as the fourth of four such runs back to back it took 92 s, at the same
browser CPU; after four minutes of light load it took 52 s again. A run that waits (today's) hardly
notices; a run that computes on every core does. Every figure in this plan for a run that fills the cores says
whether the machine was rested.

### 1.2 The budget and the packer

`fg gauntlet` (`Fizzygum/buildSystem/fg-commit-point.js`, `gauntlet`, `:678`) runs lint, the build (`fgBuild`,
`:349`, always, 45–65 s), one browser kill, then `runPacked` (`:583`):

- **Width** = `budgetWidth()` = the performance cores, 12 (`FG_WIDTH=<n>` overrides).
- **Share** = `shareOf(width, legs)` = `floor(width / min(SIDE_BY_SIDE, sharded legs))` = 3 in the gauntlet
  (`SIDE_BY_SIDE = 4`, `:561`), 4 in the presuite (three sharded legs). A leg is SHARDED when a step's argument
  holds `{SHARDS}`; it holds `share × perShard` browsers, any other leg `browsers` (default 1)
  (`Fizzygum/buildSystem/legs.js`, `browsersOf`, `:260`).
- **Order** = longest first by a hint: each passing leg's `browsers × seconds` from the last run, kept in
  `/tmp/fg-leg-work.json`. A leg starts as soon as the browsers it needs are free; a leg that does not fit lets a
  smaller one start.
- **One hint file serves both runs, and that is a defect.** A presuite writes `script: 1108` there (its `script`
  leg has two steps and a share of 4: 277 s × 4); the gauntlet's `script` leg, with its third step, costs about
  3,600. A gauntlet that follows a presuite therefore sorts its second-longest leg among the cheap twins (hints
  1,036–1,128), and when it sorts below them it starts last and runs alone. MEASURED: the gauntlet of 2026-12-13
  00:08–01:31 followed a presuite; its `script` leg ended last, and its legs took 4,495 s where their packing
  floor is 3,821 s. Replayed on paper with the hint file that run had (the 2026-12-12 17:46 gauntlet's values,
  then the presuite's), the packer starts `script` at 3,304 s and ends at 4,493 s — the measured run to within
  2 s — against 3,933 s with true hints: **560 s lost to the hint**. The 09:34 run followed a gauntlet, so it did
  not pay this (its legs ended 40 to 60 s over their floor).

### 1.3 The 32 legs, measured (2026-12-13 09:34–10:37, `/tmp/fg-gauntlet-z3b.log`, kept as `.scratch/verification-time/evidence/fg-gauntlet-z3b.log`)

| leg | seconds | browsers | browser-seconds |
|---|---|---|---|
| `script` (suite by script, the API gate, the no-op hold) | 1239 | 3 | 3717 |
| `selftests` | 1227 | 6 | 7362 |
| `settle` | 763 | 3 | 2289 |
| `settle-script` | 718 | 3 | 2154 |
| `finger` (595 tests) | 695 | 3 | 2085 |
| `dpr2` | 619 | 3 | 1857 |
| `webkit` | 551 | 3 | 1653 |
| `vmtruth`, `tiernaming`, `revisits`, `capstone`, `paint`, `storage`, `islandtruth`, `dpr1` | 509–520 each | 3 | 1527–1560 each |
| `dpr2-script` | 479 | 3 | 1437 |
| `webkit-script` | 397 | 3 | 1191 |
| `vmtruth-script`, `capstone-script`, `paint-script`, `islandtruth-script`, `tiernaming-script`, `revisits-script`, `storage-script` | 345–366 each | 3 | 1035–1098 each |
| `serialization` 161, `apps` 111, `refs` 104, `parts` 84, `menusweep` 29, `graph` 15, `census` 11, `pinsweep` 8 | 523 in all | 1 | 523 |
| **all 32** | | | **44,119** |

By kind:

| kind | legs | browser-seconds | share |
|---|---|---|---|
| suite replays, events | 12 | 20,217 | 45.8 % |
| script twins (10 legs) and the `script` leg's own suite step (~1,140) | 11 | 13,440 | 30.5 % |
| the no-op hold (the `script` leg's third step: 859 s × 3) | — | 2,577 | 5.8 % |
| `selftests` (reserved; §1.5 says what it uses) | 1 | 7,362 | 16.7 % |
| one-browser rigs | 8 | 523 | 1.2 % |

### 1.4 Where a suite replay's seconds go

MEASURED 2026-12-13, each run alone on the quiet machine, the whole suite (612 tests) at dpr 1 under Chrome,
`node scripts/run-all-headless.js` from the tests repo beside a 2-second process sampler
(`.scratch/verification-time/e1-suite-cpu.sh`):

| run | shards | wall | verdict | browser CPU (mean) | 1-min load |
|---|---|---|---|---|---|
| base | 12 | 148 s | 612 pass | 498 % | 5.5 |
| frame rate uncapped (`--chrome-args="--disable-frame-rate-limit --disable-gpu-vsync"`) | 12 | 148 s | 612 pass | 688 % | 9.6 |
| base | 16 | 128 s | 612 pass | 792 % | 10.9 |
| base | 20 | 133 s | 612 pass | 760 % | 21.0 |
| base | 24 | 112 s | 612 pass | 926 % | 20.9 |

Readings:

- **Twelve browsers use five cores.** A browser computes 0.42 of the time and waits the rest. The waits are the
  macro's own real-time floors and the display's frame clock:
  - `MacroToolkit.coffee` (`Fizzygum/src/macros/`): `@spanFactors` (`:164`; `fastest` = 0.03) scales a gesture's
    span, but `@clickHoldFloorMs: 100` (`:190`), `@dragFloorMs: 300` (`:181`), `@clickGuardWindowMs: 350` (`:173`)
    and `@stepGapMs: 16` (`:127`) are floors that do not scale;
  - a numeric `yield N` in a macro waits at least N ms of real time (`Macro.coffee`, the comment "numeric `yield N`
    = wait at least N ms of REAL wall-clock");
  - `AutomatorPlayer.START_MACRO_AFTER_MS: 200`
    (`Fizzygum-tests/Automator-and-test-harness-src/AutomatorPlayer.coffee:312`) before each test's macro;
  - the world cycles once per `requestAnimationFrame` (`animloop`, `Fizzygum/src/boot/globalFunctions.coffee:689`),
    so a wait of N ms is N/16.7 world cycles whatever each one costs.
- **Uncapping the frame rate buys nothing** (148 s both ways) and burns 38 % more CPU: the waits are in
  milliseconds, not in frames. Rejected (§4).
- **More browsers than fast cores finish one suite sooner** and cost more browser-seconds a test (2.90 at 12, 3.35
  at 16, 4.39 at 24): reframe R5.
- **Shards are dealt in turn, not by weight** (`shardSize`, `Fizzygum-tests/scripts/lib/shards.js`: shard g of N
  plays tests g, g+N, …), so a leg's shards end apart and the leg lasts as long as its slowest. In the 2026-12-13
  gauntlet, from each leg's progress lines: `webkit` shards ended at 8.1, 8.4 and 9.18 min; `dpr2-script` at 6.6,
  7.2 and 7.98; `dpr2`'s first at 9.1 against 10.30; the presuite's `dpr1` (4 shards) at 5.5, 5.6, 5.7 and 6.63.
  A leg holds its browsers 7–12 % longer than its mean shard needs. How much of that the deal explains is
  measured in §3 E: most of it at 4 and 12 shards, little at 3.
- **Per run, fixed:** the runner boots a PROBE page to learn the test list (`probeTests`, `lib/shards.js`; called at
  `run-all-headless.js:732`) and staggers its browser launches 750 ms apart (`:472`). A one-test run costs about
  7 s before its test plays (§1.6).

### 1.5 The self-test leg

`selftests` runs `node buildSystem/run-selftests.js --headless --pool={SHARDS}` (`legs.js:119`) with
`perShard: 2`: it holds 6 browsers and runs 3 files at a time. Its 30 files took 1227.7 s; their own times sum to
3,671 s, so three files ran at all times (3,671 / 1,227 = 3.0). The longest, from
`.scratch/verification-time/evidence/fg-selftests.z3b.log`:

| file (`*-selftest-headless.js`) | seconds |
|---|---|
| `parts-snapshot-load` | 434.5 |
| `scripting-api-gate` | 426.9 |
| `smoke-boot` | 387.5 |
| `smoke-apps` | 282.1 |
| `macro-input-clock` | 182.0 |
| `parts-lazy-load` | 179.5 |
| `menu-click-sweep` | 168.9 |
| `suite-gate-webkit` / `suite-gate-chrome` | 164.4 / 163.1 |
| `run-sequence` | 157.6 |
| `parts-lazy-icons` | 130.9 |
| `run-paint-audit` | 119.5 |
| `fg-gauntlet` (no browser at all) | 116.0 |
| the other 17 | 0.9–95.7 each |

`perShard: 2` is there because an audited gate's proof plays its two planted tests on two pages
(`legs.js`, the comment above the row). Most files hold one browser, in sequence: a proof is a `spawnSync` chain of
the real gate on a control and on each plant (`proveLeg`, `Fizzygum-tests/scripts/lib/gate-bite-proof.js:124`).
The leg therefore reserves 7,362 browser-seconds for about half of that in work, and at 1227 s it is, with
`script`, the longest leg: the two set the run's end.

### 1.6 The `script` leg and its no-op hold

Three steps (`legs.js:56`): the suite in script mode; `scripts/scripting-api-gate.js {SHARDS}`; and, in the
gauntlet only, `scripting-api-gate.js {SHARDS} --unnoticed`. The third HOLDS each of the 123 marked scripting-API
calls: the call is made a no-op by a keyed prelude and the tests that make it replay, one runner per call
(`holdOne`, `scripting-api-gate.js:399`), `{SHARDS}` runners at a time; one of its tests must fail.

MEASURED from the 123 replay logs of the 2026-12-13 gauntlet (the gate writes them to
`Fizzygum-tests/.scratch/scripting-api-unnoticed/*.suiterun.log` and each run overwrites them; that run's are kept
as `.scratch/verification-time/evidence/unnoticed-z3b/`): the step took 859 s at 3 runners, the runs' own walls sum
to 2,428 s, mean 19.7 s. The 80 one-test runs average 12.0 s and never take less than 7.2 s (the node start, the
probe page, the shard page). 231 tests played and 203 of them failed: a replay plays all of a call's tests after
the first has already failed, and 102 of those failures, in 57 of the replays, are a test waiting out the 10-second
stall bound (`STALL_SECS`, `:109`): about 1,020 s of the 2,428. The five longest runs: `FrameWdgt.workpiece` 113 s
over 10 tests, `PartsRegistry.launchApp` 103 s over 7, `Widget.extent` 98 s over 2, `Widget.position` 98 s over 5,
`Widget.embed` 94 s over 11.

### 1.7 Script mode, and how much of the suite it changes

In script mode a toolkit verb that has a script branch calls the public method instead of queuing the gesture
(`_drivesByScript`, `MacroToolkit.coffee`; `Fizzygum/src/macros/CLAUDE.md`, "Drive mode"). Each test prints a
`DRIVE_ACCOUNT` line. Over the 612 tests of the 2026-12-13 run: 5,800 actions by script, 250 kept acts, 0
unconverted; **144 tests have `script=0` and `actions=0`**. §3 D measures whether those 144 are the same program
in both modes, and what they cost.

### 1.8 The build, and the static tier

The build is 45 to 65 s: 65 s alone on 2026-12-13 10:56 (10:56:06 → 10:57:11, minutes after a gauntlet and a
presuite), about 43 s inside the prototype presuite of 12:09 on a rested machine. Its largest part, 50.8 s of the
first and 31.7 s of the second, is the node-tier self-tests ("78 self-test(s), 2911 cases"), which
`Fizzygum/buildSystem/run-gates.js` runs FIRST and ALONE, eight files at a time (`NODE_POOL`,
`run-selftests.js:86`), before the other gates run side by side. The longest file is `check-layering-selftest.js`,
35.7 s in the slower build. `fg presuite` and `fg gauntlet` always build, fresh inputs or not.

### 1.9 The failing run

A leg that fails is run again alone, whole, at the full width (`collectAndRetry`). For a suite replay that is two
to three minutes. For `selftests` it is the whole leg: on 2026-12-13 01:31 one failing file cost a 1342 s leg and
then 408 s more alone, at a pool of 12 (`evidence/fg-gauntlet-z3.log`; the run of 2026-12-10 22:48 paid 442 s
the same way). A run with a failure also plays every other leg to its end.

---

## 2. The standard every option is held to

**A planted fault the present run catches is still caught, by the same rule.** Nothing weaker counts: a green run
after a change proves only that the change did not break the green path.

The project already has the corpus. Use it; do not invent a second one.

1. **The bite-proofs** — the 30 files of the `selftests` leg. Each launches a real gate on planted input (a page
   plant riding `--prelude=FILE`, `Fizzygum-tests/scripts/lib/page-rails.js`; a subset rail such as `--tests=`)
   and requires the control to pass and each plant to fail naming exactly its rule
   (`Fizzygum/buildSystem/lib/prove-rules.js`). An option that changes HOW a leg runs is proven by running that
   leg's proof with the option ON: every rule still fires by its own line, and a measurement failure still reads
   INVALID (exit 2). An option's own failure modes become rules of the gate that carries it, each with its plant.
2. **The no-op hold** — 123 mutants of product code, each known to fail at least one named test under the present
   run (§1.6). It is the project's standing mutation corpus. An option that changes how the suite plays (A, D, E, M)
   is proven by the hold run with the option ON: 123 noticed, as today.
3. **The control in both directions.** For each proof, also remove the option and watch the same plants caught, so
   the comparison is the option against the present run and not against nothing.
4. **Equivalence on the green path.** The option ON and OFF over the whole suite give the same set of screenshots
   (the runner already compares each against the committed reference, so "612 pass" on both sides is this
   statement exactly) and, for an audit, the same profile (empty).

A plant made to investigate lives under `.scratch/`. A standing one is part of a gate's self-test, found by its
file name (`*-selftest-headless.js`), never listed.

Blind spots are stated, not argued away. Where an option stops seeing something, its section says what, and names
the leg that still sees it.

---

## 3. The options

Thirteen options, lettered A to M. A to H and M keep everything a green gauntlet proves today and differ in what
they cost. I trades verification latency for time and is the owner's call. J reopens a declined ruling and says so.
K and L are measured and not recommended. Each is independent of the others unless its section says otherwise; §5
compares them and §6 orders them.

"On paper" means `sim-options.js` (§8): the option applied to the measured legs of the 2026-12-13 gauntlet and
packed by fg's own rule, build included. The paper's present run is 63.4 min against the measured 63.05.

### A — A virtual frame clock in the pages that play the suite

**What it changes.** A page that plays tests takes its time and its frames from the runner, not from the display.
A script the runner installs at document start (a new rail, `--clock=virtual`) replaces, in that page:

- the clock: `Date.now()`, `new Date()` with no argument, `performance.now()`;
- the frame pump: `requestAnimationFrame`, `cancelAnimationFrame`;
- the timers: `setTimeout`, `setInterval` and their clears.

One turn of the page is exactly one of: the timers due now (no time passes); a FRAME (page time moves forward by
one frame period P, the timers that came due run in the order they are due, then the frame's callbacks); or,
when no frame is asked for, a jump to the next timer. The next turn starts as soon as the page is free (a
`MessageChannel` task), not at the display's next tick. While the page waits for something REAL — a `<script>`
it added, an image, a file's text, a digest — the clock HOLDS: no frame and no timer passes until the answer
comes, so page time never runs ahead of the real world.

Nothing in the product, the harness, a test or a reference changes. Every wait keeps its length in page time: a
click still holds 100 ms across six frames, a drag still spans 300 ms, two clicks still stand 350 ms apart, a
tooltip still appears after its delay, a numeric `yield 500` is still 500 ms of the world's clock. What goes is
the real time during which nothing ran.

**Why this project can do it.** The project already holds its pixels to exactly this model, and already polices
the clock:

- The determinism contract (`Fizzygum-tests/DETERMINISM.md` §1, §3 THE RULE): what renders is a function of the
  event stream and the final geometry, "never of a wall-clock `setTimeout`/`Date.now`, a frame/cycle count".
- The world reads its clock ONCE a cycle (`WorldWdgt._updateTimeReferences`, `Fizzygum/src/WorldWdgt.coffee:2533`)
  and the build ratchets every other clock read in the sources (`Fizzygum/buildSystem/check-stinks.js`, the
  `clock-read` stink: a count that may not rise, beside a list of sanctioned reads, each with its reason). A
  macro source may not read the wall clock at all (`check-macro-source-discipline.js`, `WALL_CLOCK_STAMP`).
- The playbook already uses a virtual clock as its sharpest DIAGNOSIS lever (`DETERMINISM.md` §4, Step 1: "a
  VIRTUAL CLOCK … the drain SHAPE becomes a pure function of P and the macro's own event schedule. It is
  independent of the machine, the load and the backend"). Option A makes that lever the way the suite runs.

**What was measured (2026-12-13; the whole suite, 612 tests, each run alone; prototypes `timewarp-prelude.js`
(v1, no hold) and `timewarp2-prelude.js` (v2, with the hold), ridden in through `--prelude=`; §8).**

| configuration | browsers | real clock | virtual clock, P = 16.67 ms | verdict under the virtual clock |
|---|---|---|---|---|
| Chrome, dpr 1 | 12 | 148 s (498 % CPU) | **52 s** rested (v1: 52, 52, 52; v2: 52); 58–92 s after other full-load runs (1,250 % CPU) | 612 pass |
| Chrome, dpr 1 | 6 | — | 77 s | 612 pass |
| Chrome, dpr 1 | 3 | — (a gauntlet leg: ~510 s) | **152 s** (v1), 162 s (v2) (360 % CPU) | 612 pass |
| Chrome, dpr 1, script mode | 12 | 98 s | 78–87 s (both on a machine already slowed, below) | 612 pass |
| Chrome, dpr 2 | 12 | 198 s (1,001 % CPU) | 168 s (v1); at P = 50 ms, 147 s (v2) | 612 pass |
| WebKit, dpr 1 | 12 | 153 s (687 % CPU) | 123 s (v1); at P = 50 ms, 108 s (v2) | 612 pass |
| WebKit, dpr 2, finger (595 tests) | 12 | — | 173 s (v1) | 595 pass |

And the frame period, at Chrome dpr 1 with 12 browsers (v1): P = 8 ms, 33.34 ms, 50 ms, 100 ms, and a seeded
IRREGULAR period (70 % of frames 16–23 ms, 25 % 30–100 ms, 5 % 100–300 ms). **Every one of those runs passed
all 612 tests against the committed references.** (Their walls, 63–87 s, are not comparable with each other or
with the table: they ran back to back on a machine already slowed, §1.1.)

Readings:

- **The dpr-1 Chrome replay is waiting, and the clock removes the wait:** 2.8 times faster at 12 browsers, and
  152 s at 3 browsers with the rest of the machine idle. A gauntlet leg holds 3 browsers and takes ~510 s today,
  but it does not have the machine to itself: the prototype gauntlet below says what a leg takes beside eleven
  others. Eighteen of the 23 replays are this configuration.
- **Under the clock a browser computes all the time** (1,250 % for 12 browsers over a run, 1,540 % at its peak,
  where the real clock used 498 %). The budget's unit, a browser, becomes what the ruling of 2026-12-09 wanted
  it to be: a core, and a little more. The run's time is then the machine's sustained speed (§1.1), which is
  why the standalone figures above are a best case and the prototype gauntlet below is the one to plan on.
- **Dpr 2 and WebKit are already near CPU-bound on the real clock**, so the clock gains 15–20 % there, and
  26–29 % at 50 ms a frame (fewer frames to draw), not 65 %.
- **What is left is the page's own CPU.** One V8 profile of a shard page under the clock (`profile-shard.js
  --warp`, 51 tests): no idle at all; 54 % in the framework's own compiled classes, 27 % in the boot bundle (the
  software rasterizer: `_clearRectDirect` alone 11.6 %), 11 % in the CoffeeScript compiler (the tests' own macros
  and the reset's reconstruction), 5 % native. What is left after A is the product's own work; making THAT cheaper
  is a different plan.
- **The references do not depend on the cadence**: the same pixels at 8, 16.67, 33, 50 and 100 ms a frame and at
  an irregular one. That is the contract of `DETERMINISM.md` holding on the present tree, measured.

**The prototype runs (2026-12-13; fg's own presuite and gauntlet with no tracked file changed: the v2 clock put
into every page of every program the run starts by a Node preload, fg's files in a directory of the run's own;
`proto-gauntlet.sh`, §8 and the appendix).**

*The presuite, every page virtual* (12:09): `PRESUITE OK`, **250 s against 444 s**.

| leg | real clock (10:48) | virtual clock |
|---|---|---|
| `dpr1` | 398 s | 198 s |
| `script` (the suite by script, then the scripting-API gate) | 277 s | 207 s |
| `paint` | 399 s | 200 s |
| `fracplane` | 6 s | 3 s |
| lint and build | ~45 s | ~43 s |

The three suite legs hold 4 browsers each, so the 12 are all busy and each leg takes what a third of the machine
gives it.

*The gauntlet, first attempt* (12:13–12:34; the self-test leg at one browser a file and the no-op hold as a leg
of its own, as options B and C would have them; `dpr1` and `finger` marked to stay real). Stopped by hand at 20
minutes: its mark for "this leg stays real" was `--speed=fastest`, which is also what `lib/audited-suite.js`
(`runAuditedSuite`, `:125`) passes its own runner, so every run made through it was playing on the real clock:
the fourteen audited legs, the no-op hold's replays, and the audited gates' proofs. What ended before the stop
stands:

| leg | the 09:34 gauntlet | this run | verdict |
|---|---|---|---|
| `dpr2` (virtual, 50 ms a frame, 3 browsers, beside eleven busy ones) | 619 s | 403 s | PASS |
| `finger` (REAL clock, beside legs that fill the cores) | 695 s | 749 s | PASS |
| `apihold` (the no-op hold; REAL clock, by that accident, beside legs that fill the cores) | 859 s as a step | 1118 s (the leg 1154 s) | 123 of 123 noticed |
| `selftests` (6 files at a time; every page virtual but the runs made through `runAuditedSuite`) | 1227 s | 739 s | 27 of 30 files green |

Two readings. A real-clock leg beside virtual ones runs on a machine whose cores are full, which is the
condition ruling 1 exists to avoid: `finger` took 749 s against 695 s, and the hold 1118 s against 859 s (its
one-test replays 18.2 s on average against 12.0 s). `dpr1`, also real, was on its usual pace when the run was
stopped: 520 of 612 tests at 7.2 minutes. Unit 6.3 measures the real-clock legs FIRST, with the width to
themselves, against running them mixed. And the three proofs that failed are each a finding (proof 3 below).

*The gauntlet, second attempt* (the setting A-keep-two, below: `dpr1` and `finger` real by a mark
no leg's program passes itself; the eight one-browser rigs and every proof real; the other 21 replays and the
hold virtual, dpr 2 and WebKit at 50 ms a frame, the rest at 16.67 ms; six files at a time in the self-test leg;
the hold a leg of its own):

`GAUNTLET EXIT=0 OK … total=3152s` (12:45:55–13:38:27): **3152 s (52.5 min) against 3783 s (63 min)**, 33 legs (the 32
and `apihold`), every leg PASS.

| leg | clock | browsers | the 09:34 gauntlet | this run | verdict |
|---|---|---|---|---|---|
| `dpr1` | real | 3 | 509 s | 538 s | PASS |
| `finger` | real | 3 | 695 s | 729 s | PASS |
| `dpr2` | virtual, 50 ms | 3 | 619 s | 468 s | PASS |
| `webkit` | virtual, 50 ms | 3 | 551 s | 356 s | PASS |
| `dpr2-script` | virtual, 50 ms | 3 | 479 s | 435 s | PASS |
| `webkit-script` | virtual, 50 ms | 3 | 397 s | 342 s | PASS |
| `settle` | virtual, 16.67 ms | 3 | 763 s | 949 s | PASS |
| `settle-script` | virtual, 16.67 ms | 3 | 718 s | 932 s | PASS |
| `paint` and the six other audits | virtual, 16.67 ms | 3 | 509–520 s each | 342–365 s each | PASS |
| their seven twins | virtual, 16.67 ms | 3 | 345–366 s each | 285–322 s each, and 227 s the last | PASS |
| `script` (the suite by script, the API gate) | virtual, 16.67 ms | 3 | about 380 s (1239 s with its hold) | 331 s | PASS |
| `apihold` (the no-op hold) | virtual, 16.67 ms | 3 | 859 s as a step | 926 s (the step 903 s) | 123 of 123 noticed |
| `selftests` | real | 6 | 1227 s | 742 s | PASS, 30 of 30 files |
| the eight rigs | real | 1 each | 523 s in all | 530 s in all | PASS |

In browser-seconds: 36,326 against 44,119.

Readings:

1. *Ten and a half minutes shorter, about 8 of them the clock's.* The same table on the real clock is 60.7 min on
   paper, with `selftests` and the hold at what this run measured for them (742 s and 926 s; 59.3 min with
   option B's and C's own estimates: `sim-options.js`, the row "B + C own leg only"). So some 3 of the minutes
   are B's and the split's.
2. *A virtual leg beside nine other busy browsers takes about 350 s, not 152 s.* The seven cheap audits took 342 to
   365 s (510 to 520 s on the real clock), their twins 285 to 322 s (345 to 366 s; the last of them ran its second
   half beside the rigs alone and took 227 s), `script` 331 s (about 380 s on the real clock, its hold apart),
   `dpr2` 468 s (619 s), `webkit` 356 s (551 s), `dpr2-script` 435 s (479 s), `webkit-script` 342 s (397 s). The
   152 s of the table above was three browsers with the machine to themselves. Here the browsers alone used 12.6 of
   the 16 cores through the virtual part of the run (load 29), and a suite cost about 1,050 browser-seconds, where
   it costs 624 at 12 browsers on a rested machine and 1,104 at the end of four full-load runs back to back (§1.1):
   this laptop's sustained state.
3. *A leg that already computes gains nothing, and pays for its neighbours.* `settle` took 949 s against 763 s
   and `settle-script` 932 s against 718 s. Their prelude arms the cached-versus-slow oracle (option D's last
   paragraph), so their pages compute on either clock, and beside nine other computing browsers each gets less
   of a core. Under the clock they are the run's two longest replays.
4. *A whole gauntlet is mostly computing already, and under the clock it is the machine that is full.* The
   browsers used 36,131 core-seconds in this run, 11.5 cores on average over its whole length and
   12.6 through its virtual part (`cpu-total.js`, §8); the machine has twelve fast cores. Two gauntlets
   of 2026-12-09 kept with a sampler (21 legs and a width of 10 then, on the real clock) used 21,025 and 21,101
   core-seconds at 6.2 cores on average: a browser computed 0.62 of the time even then. The clock removes the
   waiting; what is left is the work, at the speed this machine sustains (a suite under the clock costs 650
   core-seconds on the rested machine and 1,150 on the slowed one: 52 s and 92 s at 12.5 cores, §1.1). No option
   that keeps every leg whole on this one machine goes far under this run, except by taking out work or idle
   reservations (options C, M and E, next; reframe R6).
5. *The run's first twelve minutes are not the clock's.* `finger`, `selftests` and `apihold` are the three
   longest legs by their hints and hold the 12 browsers between them until 729 s; the hold's three are not
   free until 926 s. On paper, this run's own legs with option C whole (the hold's replays stop at the first
   failure): 50.1 min; with option M as well: 47.4 min; with option E's deal too (each virtual leg ending at its
   mean shard: option E has the measurement): 43.6 min (`proto-paper.js`, §8). Read all three as a best
   case: on a full machine a leg's seconds depend on what runs beside it, and the paper holds them fixed.
6. *The real-clock replays stayed green beside full cores, 5 to 6 % slower:* `finger` 729 s against 695 s
   (beside the proofs and the hold), `dpr1` 538 s against 509 s (beside `settle`, `dpr2` and `webkit`, virtual,
   and the end of the hold).
7. *The hold under the clock* is proof 2 below: 903 s as a step, 123 of 123 noticed.

What the run is not. It is one run. It started on a machine already warm (its PRE-FLIGHT read a load of
15.65), so it is a sustained figure and not a rested one. Its hints were the real clock's. Every proof ran on
the real clock, and no proof was changed to hold one browser (option B's own change).

**Time.** MEASURED: the presuite 250 s against 444 s (−44 %). MEASURED once: the gauntlet 3152 s against
3783 s (−17 %) in a table that also carries B and the hold as its own leg; about 8 min of it are
the clock's. ESTIMATED on paper from that run's legs, each a best case: 50.1 min with C whole, 47.4 min with M
too, 43.6 min with E's deal as well.

**Which legs.** Three settings. The plan recommends the first, and leaves the second to the owner once the
first has landed (§6): two stages, each with its own proof.

- *A-presuite* (stage 1): the PRESUITE's three suite legs go virtual (a step may differ by run: `legs.js`, a step's
  `in`), and the gauntlet does not change at all; the `fracplane` rider (6 s) stays real. The inner loop costs 250
  s against 444 s (MEASURED, above, with the rider virtual too: 3 s of the difference). The commit point is then
  exactly today's, every replay on the real clock, so nothing a green gauntlet proves can move; what moves is that
  a fault only the real clock shows is met at the commit point and not in the inner loop. The proofs this stage
  needs are four, and each is MEASURED green under the clock (proof 3 below): the suite runner's two, the paint
  audit's and the scripting-API gate's.
- *A-keep-two* (stage 2): in the gauntlet, `dpr1` (Chrome, dpr 1: the plain reference replay) and `finger` (WebKit,
  dpr 2: the other engine at the other density) stay on the REAL clock. The other 21 replays go virtual, and each
  leg's bite-proof runs under the clock its leg runs under. Every gauntlet still plays the whole suite through the
  browser's real frames and timers once on each engine and at each density. The eight one-browser rigs stay on the
  real clock (they are 1 % of the work and they are the legs that boot the product's own pages). The no-op hold
  goes virtual with the `script` leg it belongs to (proof 2 below); the clock neither shortens nor lengthens it
  (903 s against 859 s, on a busier machine: its replays are page boots and stalls counted in real time). This
  stage waits for the plant rail's rework (proof 3: four proofs are not green under the prototype).
- *A-all*: all 23 replays, and the proofs, under the clock. Not recommended: it gives up the two real-clock
  replays that blind spots 1 and 2 lean on.

**What it keeps.** Every test, every reference, every instrument, every gate rule, every leg. Each replay still
compares every screenshot by hash; each audit still judges every cycle.

**What it could lose, and how each is closed.**

1. *Faults that need the real clock's irregularity to show.* Under load on the real clock a slow cycle delays the
   next one, several queued events come due together, a timer fires late. `DETERMINISM.md` §3 is the case law (3a
   to 3q), most of it this class and most of it first met as a 1-in-N failure of a dpr-2 run under load. Under the
   virtual clock a slow cycle costs no page time, so a regular P never produces them. Today all 23 replays can meet
   such a fault by accident; after A-keep-two, two can. **Closed by making cadence an axis instead of an
   accident:** the clock takes a period SCHEDULE, and the replays do not all take the same one. The plan's default:
   the audits and twins at 16.67 ms (a display's), `dpr2` at 33.34 ms, `webkit` at 50 ms, `dpr2-script` and
   `webkit-script` on a seeded irregular schedule (a FIXED seed in the leg table, so a failure replays exactly: it
   is not a fuzz, and ruling 5 does not bar it). The suite passes on all of these today (above). This is stronger
   than what it replaces on the one point that matters for a gate: a cadence fault is then found by a schedule,
   every run, and reproduced by naming the schedule, where today it is found by the machine's load, sometimes. It
   is weaker on one point, stated plainly: real load makes the slow cycle the one that did heavy work, and a
   schedule does not know which cycle was heavy. The two real-clock legs keep that correlation in every gauntlet.
   Spike A-S2 (below) measures the claim on the case law before any leg changes.
2. *The browser's own timers and frame callbacks, as the product meets them.* In a virtual page `setTimeout`
   and `requestAnimationFrame` are the clock's. A fault in how the product uses the real ones (an ordering it
   assumes between a timer and a frame, the frame callback's timestamp, a timer clamp) is seen by the two
   real-clock replays, by every one-browser rig and by the boot smoke.
3. *A real wait the hold does not know.* The hold names what the page can wait for today: a script, an image, a
   `FileReader`, `crypto.subtle.digest`. A new one (a `fetch`, a font load, a worker's answer, `createImageBitmap`)
   would let page time run while the answer is pending, and a page-time bound on it could expire early: the
   harness's 5,000 ms fallback for a reference image that never loads (`AutomatorLoader.coffee:184`) is the one
   such bound today, and the hold covers it. The failure is a false FAIL, not a false pass (a bound that expires
   early leaves a test without its reference or its part, and it fails by name). Closed by a static rule with
   the clock: the sources' uses of the browser's asynchronous APIs are a short greppable list, and a new one
   with no row in the clock's hold table fails the build (`check-stinks.js`, a stink beside `clock-read`).
4. *Times printed in page time.* A test's printed duration and a `DRIVE_ACCOUNT` line's times are the page's.
   Nothing gates on them. The runner's own bounds (`--test-stall-secs`, `--stall-mins`), fg's QUIET rule and the
   packer's hints are measured outside the page, in real time, and do not change.
5. *A test that waits for what never comes.* Two cases, the same verdict in each. A world that has stopped
   cycling (an uncaught error in the cycle) is idle under either clock, and the runner names it `STALLED` after
   `--test-stall-secs` of REAL time, as today. A world that keeps cycling while its macro waits on a condition
   (`waitNoInputsOngoing`, `waitForScreenshotReady`, a held answer: `Macro.coffee`, `progressOnMacroSteps`; none
   has a bound of its own) turns frames as fast as the CPU allows until the runner's real-time shard bound
   (`--stall-mins`, 5) abandons the shard: a core busy for five minutes where today it idles at 60 frames a
   second.
6. *Page time does not move inside a turn.* Code that measures its own work by the clock reads zero. Two
   consequences. (a) Work that BUDGETS itself by the clock never spends its budget: the compile drain
   (`Fizzygum/src/boot/loading-and-compiling-coffeescript-sources.coffee`, `_drain`: classes compiled "under a TIME
   BUDGET", at least one a frame) compiles all that is queued in one frame, where a real page spreads a lazy part's
   classes over several. The suite passes so (a test waits for a part by its promise), and the paced path is what
   the two real-clock replays, the `parts` rigs and the boot smoke keep seeing. (b) A busy-wait on the clock never
   ends: `while (performance.now() < end) {}` spins for good. Neither repo's sources hold one (grep `while
   .*(Date\.now|performance\.now)` over `Fizzygum/src` and the harness: nothing). One proof plants one on purpose:
   the 250 ms-a-cycle stall of `Fizzygum-tests/scripts/macro-input-clock-selftest-headless.js` (`:47`), which is
   `DETERMINISM.md` §4's heavy-cycle lever. Under the clock that plant is a SCHEDULE (a 250 ms period says the same
   thing, exactly), or the proof stays on the real clock; and the clock counts its own reads, so a spin is a named
   failure (`VIRTUAL_CLOCK_SPIN`: a million reads of the clock in one turn) and never a silent hang.
7. *A margin counted in frames or in polls is no margin.* On a real page a frame is 16.7 ms of real time, so
   "sixty frames after the world" and "the first 5 ms poll that sees the world" are real-time margins. In a
   virtual page frames and timers turn as fast as the page is free, so such a count can run out while a class
   is still compiling. The suite's own page holds no such count (a macro waits on conditions). The PLANT rail
   holds two: a file plant gives up "60 frames after the world appeared" (`applyPlant`,
   `Fizzygum-tests/scripts/audit-preludes/audit-head.js`), and an inline plant "at the first poll that sees the
   world with a hook still missing" (`whenPresent`, `Fizzygum-tests/scripts/lib/gate-bite-proof.js:163`).
   A third count of the same family: a plant installed by a once-a-frame poll that assumes frames pass while a
   test's files load, which a HELD page never turns (`audit-preludes/storage-plant.js`).
   MEASURED: one proof failed on the first beside full cores, and one on the third, where the gate PASSED its
   planted run (proof 3 below). Under the rail a plant is installed, and gives up, on an EVENT (boot's last
   step, the world's first cycle, the first test's reset), never on a count; that change is part of unit 6.2,
   and it is right on the real clock too.
8. *A held page does not cycle while it waits.* On a real page the world goes on cycling, idle, while a test's
   files or a part load; under the prototype's hold no frame turns until the answer comes. The suite does not lean
   on those idle cycles (it passes with the hold, v2, and without it, v1: the tables above); one plant did (the
   storage proof, proof 3). The hold is still wanted: without it page time races a real load, and a page-time bound
   on that load (the 5,000 ms image fallback) can run out in a fraction of a second of real time on a loaded
   machine. Unit 6.1 settles which of two holds the script has, by the proofs: the prototype's (no frame, no timer)
   or one that lets frames turn while page TIME stands still. MEASURED 2026-12-13 with the second
   (`timewarp2-prelude-frozen.js`, `post-pg2.sh`, §8): the storage gate's proof is green (22 cases; red under the
   prototype's hold), the menu sweep's is green (76 cases; this variant also counts a hold's age as proof 3 says it
   must), the oracle's is green (4 cases, on a machine that was not full), and the whole suite at 12 browsers
   passes under it in 52 s, the same as under the prototype's (612 tests; `e1-frozen12.log`). It has not been run
   at dpr 2, under WebKit, as a finger or in script mode.

**Cost.** Medium to large. The page script is about 100 lines (the prototype is the draft); the rail is one
function in `Fizzygum-tests/scripts/lib/page-rails.js` and a call wherever `installPrelude` is called today; the
leg table gains the flag per leg; two self-tests; the hold-table stink; the docs (`DETERMINISM.md` gains the
standing clock where it now has the diagnosis lever). And what the prototypes found (proof 3): the plant rail's
two give-ups and the plants that install by a frame poll move to events, one proof's stall becomes a schedule,
and the hold names what it waits for. Four to six sessions with the spikes.

**Risk.** Medium, and of one kind: a difference between a virtual page and a real one that nobody listed. It is
bounded by what a virtual page can do wrong: it can FAIL a test a real page passes (seen at once, on the first
run, and the two real-clock legs say which side is at fault), or it can PASS a test a real page fails. The second
is the risk that matters, it is exactly blind spot 1 or 2, and the two real-clock replays stand against it in
every gauntlet. The prototypes met the first kind four times in the proofs and never in the suite (every run of
the suite under the clock, on every configuration, passed every test), and they met a third kind nobody had
listed: a PLANT that is not in place in a virtual page, so that its gate passes a planted run (the storage
proof). Only the proofs can show that kind, which is why none of them may be skipped.

**Proof it loses nothing** (§2's four, for this option):

1. *Equivalence on the green path:* the suite passes on every configuration under the clock (the table above),
   and in the second prototype gauntlet each of the 21 virtual replays passed, 612 tests against the committed
   references in each, and each of the eight audits' gates passed on what its instrument read, in both drive
   modes.
2. *The mutation corpus:* the no-op hold run under the clock notices all 123 calls. **MEASURED, and met**, in
   the second prototype gauntlet, every replay's page virtual: `scripting-api-gate: OK — every held call's no-op
   fails one of its scriptingApi tests (123 call(s), 231 replay(s), 903 s)`. Call by call against the
   2026-12-13 09:34 run's replays (`hold-compare.js`, §8): in all 123 calls the same tests played and the same
   tests failed; 231 played and 203 failed in both, 102 of them by the stall bound in both. The replays are
   kept as `evidence/unnoticed-pg2/`.
3. *Every bite-proof with the clock in the page:* each of the 30 files green, so every rule of every browser gate
   still fires by its own line when its plant plays in a virtual page. **MEASURED, and not yet met: 26 of the 30
   files are green with the clock in every page they open and 4 are not, and each of the four is a finding the unit
   closes before the leg it proves goes virtual.**
   - *Green with every page virtual.* Six audited gates' proofs, three at a time (`proofs-clock.sh`, §8):
     `tier-naming` (16 cases), `settle` (16), `capstone` (17), `revisits` (18), `island-truth` (20), `vm-truth`
     (39). And in the first prototype gauntlet, six at a time beside full cores: the suite runner's two
     (`suite-gate-chrome` and `suite-gate-webkit`, 92 cases each), `run-paint-audit`
     (17), `run-sequence` (27), `run-macro-test` (5), `preludes-install` (29), `heap-forensics` (5), `who-runs`
     (2), and the rigs' own, their rigs virtual too (`smoke-boot` 55, `smoke-apps` 21, the three `parts-*` 79,
     the two `serialization-*` 23, `pin-sweep` 22, `staleness-census` 18, `graph-liveness` 12); `fg-gauntlet`
     (30) opens no page. And the scripting-API gate's own
     (`scripting-api-gate-selftest-headless.js`, 51 cases), after the second prototype gauntlet
     (`proofs-probe4.sh`, §8): green in 305 s beside three other proofs, where it takes 427 s on the real clock.
   - *That the clock was in those pages.* The prototype's launch wrapper prints nothing in a page, so a proof
     green under it could also be a proof the clock never reached. Three facts stand against that. Every
     runner and rig opens a page by one of the two calls the wrapper holds (`browser.newPage`; Playwright's
     `browser.newContext`): no script under `scripts/` reaches a page another way. The same wrapper turns the
     storage proof red with one clock file and green with another. And four proofs were run once more through
     a wrapper that logs every page it puts the clock into (`liveness.sh`, §8), each green again: the
     scripting-API gate's under the prototype's clock (51 cases, 296 s, the clock in 109 pages of
     `run-all-headless.js`); and under the alternative hold of blind spot 8 the storage gate's (10 pages), the
     menu sweep's (4) and the oracle's (3). The other green proofs of this list were not logged this way; the
     rail of unit 6.2 makes the question a rule of every run (`VIRTUAL_CLOCK_NOT_LIVE`, point 4).
   - *`storage-invariant-gate-selftest-headless.js`: 4 of 22 cases fail, and in the direction that matters.* Its
     planted run PASSES the gate (`storage-gate: OK`), so `unstable-shelf-to-bin` and `unstable-bin-to-shelf`
     are never seen firing. Root-caused the same day (`proofs-probe2.sh`): the
     proof is green (22 cases) under the first prototype, whose clock does not hold, and fails under the second,
     whose clock holds while a test's files load: the A/B isolates the hold. The mechanism, read from the plant
     (`audit-preludes/storage-plant.js`): it installs from a once-a-frame poll into the BOOT world, and the gate
     judges that world at the first test's reset. A real page turns frames while the test's files load; the
     held page turns none, so the reset comes first and the plant lands in a world no later reset sweeps. The
     gate is not shown to miss a fault: the plant arrived after the gate's only look (blind spots 7 and 8). It is
     also exactly why §2 asks for every proof under the option: a green suite could never have shown it.
   - *`macro-input-clock-selftest-headless.js`: 4 of 6 cases fail.* Its planted stall is a busy-wait on
     `performance.now()`, which never ends in a virtual page (blind spot 6); each stalled run was read as a page
     that stopped answering, and the file took 738 s where it takes 182 s.
   - *`notification-settle-audit/cache-oracle-selftest-headless.js`: 2 of 4 cases fail beside full cores, none
     alone (green in 7 s).* `PLANT_NOT_APPLIED: cache-oracle-plant.js — what it hooks is not there 60 frames
     after the world appeared`: sixty virtual frames passed while the class was still compiling (blind spot 7).
   - *`menu-click-sweep-selftest-headless.js`: 2 of 76 cases fail, alone too.* One planted sweep also fires
     `CONSOLE_ERROR`, and the error is the prototype clock's own: `VIRTUAL_CLOCK_HOLD_ABANDONED after 15000 ms
     of real time: 6 real wait(s) never answered`. Root-caused the same day
     (`proofs-probe2.sh`, `proofs-probe3.sh`): the six waits are six `<script>` loads of the manifest's first
     test's metadata file (`AutomatorLoader._loadMetadataOf`, `:208`; rows the sweep fires start that chain),
     and the sweep is ONE `page.evaluate` (`menu-click-sweep-headless.js:348`), one task of the page, so no
     answer can be delivered until it ends. The prototype's hold counts its 15 s on the wall, across that task.
     Under a hold that, past its wall, first gives the event loop two seconds of free turns
     (`timewarp2-prelude-turns.js`), the proof is green: 76 of 76. The script's rule: a hold's age counts only
     while the page is free to take an answer.
   So the four are one defect of the prototype's hold, one proof that needs the real clock for one of its
   plants, and two plants that count frames. None is a rule that stopped biting on a fault that was there. Each
   is closed in unit 6.1 or 6.2, and the criterion stays what it was: 30 of 30 green under the clock each proof's
   leg runs under, before that leg goes virtual. The alternative hold of blind spot 8 already turns two of the
   four green (the storage gate's and the menu sweep's).
4. *The clock's own failure modes are rules, each with a plant*, in the suite runner's registry:
   `VIRTUAL_CLOCK_NOT_LIVE` (the run asked for the clock and a page played without it, or turned no frame: INVALID,
   exit 2 — the lesson of `fg fuzz`, an injector that is not proven live measured nothing);
   `VIRTUAL_CLOCK_HOLD_ABANDONED` (a real wait unanswered for 15 s of real time: the page says so and the test
   fails); `VIRTUAL_CLOCK_SPIN` (blind spot 6); `VIRTUAL_CLOCK_BYPASSED` (the page reached a real timer or the real
   clock behind the script: the script keeps the originals to itself and counts any call that arrives another way).
5. *The case law (spike A-S2).* For each cadence case of `DETERMINISM.md` §3 whose fix can be switched off from a
   prelude (the playbook's own method, §4 Step 1 and Step 4: "wrap the fixed method and hand it the pre-fix
   input"; 3j, 3k, 3l and 3n give exact periods), run the one test with the fix off under: the real clock at
   dpr 2 with 8 shards, ten times; the virtual clock at 16.67 ms; at 33.34 ms; at 50 ms; on the irregular
   schedule. Record which catch it. **Decision rule:** if the schedules together catch every case the real clock
   catches at least once in ten, the default schedule stands. A case only the real clock catches names a schedule
   to add (its period is in the case's own text), and if no schedule catches it, one more replay stays on the
   real clock for that configuration.

**The spikes, in order, before any tracked change** (each is a measurement with a decision rule):

- **A-S1 — the hold table is complete.** Grep both repos' sources for the browser's asynchronous entry points
  (`\.src\s*=`, `appendChild`, `\.onload`, `new Image`, `FileReader`, `crypto.subtle`, `createObjectURL`,
  `fetch`, `XMLHttpRequest`, `createImageBitmap`, `\.decode\(`, `document.fonts`, `new Worker`, `postMessage`,
  `navigator.clipboard`, `indexedDB`). Each hit is in the hold table or is argued out in one line. Rule: a hit
  that can leave the page waiting and is not held is added before A-S3. A first pass on 2026-12-13 over
  `Fizzygum/src` and the harness found: script loads (`boot/globalFunctions.coffee:222`,
  `AutomatorLoader.coffee:33`, `:175`, `:224`), `new Image` (`serialization/Deserializer.coffee:725`),
  `FileReader` (`serialization/FileSaving.coffee:16`, `FileLoading.coffee:36`), `crypto.subtle.digest`
  (the harness's `SHA256.coffee:41`) — all four kinds held by the prototype — and one the prototype does not hold: a
  download's blob URL revoked by a 1,000 ms page timer (`FileSaving.coffee:20`, `:29`). The same pass
  over `Fizzygum-tests/scripts` (the rigs' page-side code) found only `new Image` in two rigs and no other
  kind; neither repo's sources use `fetch`, `XMLHttpRequest`, a worker, `createImageBitmap`, `document.fonts`
  or the clipboard API. The audit preludes run in the page too
  (`Fizzygum-tests/scripts/audit-preludes/`, and the three `*-audit/` directories beside it): one awaits a
  real answer the prototype does not hold, the VM-truth prelude's asynchronous collection
  (`vm-truth-prelude.js:111`, `window.gc({ type: 'major', execution: 'async' })`; its proof is green under
  the clock all the same). The spike repeats the passes on its own tree, adds `gc\(` to the list, and rules on
  the download and on the collection.
- **A-S2 — the case law**, as proof 5 above.
- **A-S3 — a gauntlet with the rail** (not the preload of this plan's prototype): 32 of 32, three times in a row,
  on the legs' default schedules. Rule: a leg that fails under the clock and passes on the real clock is a
  finding to root-cause (`DETERMINISM.md` §4), never a reason to move that leg back quietly.
- **A-S4 — the width this machine SUSTAINS under the clock.** A virtual page uses more than one core (its main
  thread, and the browser's own threads that carry each frame to the page's canvas): 12 of them use about 15 of
  the 16 cores (1,540 % at the peak of a run). Rested, that is 11.8 tests a second (612 in 52 s); after a few
  minutes of it, 6.7 (92 s). Six browsers, rested, gave 7.9 (77 s). Whether a narrower run stays fast for half
  an hour where a wide one slows is not known, and it decides the width. Measure: the suite under the clock in
  a loop for 10 minutes at each of 6, 8, 10 and 12 browsers, tests a second over the last five minutes. Rule: the
  width for a run whose legs are virtual is the one with the highest sustained rate, written beside
  `budgetWidth()` with its date; the real-clock legs keep ruling 1's.

### B — The self-test leg holds what it runs

**What it changes.** Today `selftests` reserves two browsers for each file of its pool (`perShard: 2`,
`legs.js:119`) because some proofs open two pages at once, and so runs 3 files on 6 reserved browsers (§1.5).
After B, a file of the leg holds ONE browser, the pool is the browsers the leg holds, and `perShard` is deleted
from the table (the field, `browsersOf`'s use of it, `tableErrors`' rule for it, and its cases in
`legs-selftest.js`). Two changes make a file hold one browser:

1. The proofs that open two pages at once play them on one. They are few; find them by measurement, not by
   reading: run each `*-selftest-headless.js` alone beside the sampler (`e2-selftests.sh`'s method, §8) and list
   the files whose browser count ever exceeds one. Known from reading: `run-paint-audit-selftest-headless.js`
   (it passes `--shards=2`), `island-truth-gate-selftest-headless.js` (its control plays several tests at the
   gate's default shards), and the audited gates' proofs whose planted run names two tests. Each takes
   `--shards=1` or its gate's `shards` argument `1`; a proof whose RULE needs two shards (a short shard, a shard
   that never starts: `lib/suite-gate-proof.js`) keeps them and is the one kind of file that may hold two — the
   runner then counts that file as two (a `// browsers: 2` line in the file's header, read by
   `run-selftests.js` when it fills its pool).
2. `run-selftests.js --headless --pool=N` fills N BROWSERS, not N files: a file marked two takes two slots.

**Time.** ESTIMATED from measured numbers: the leg's files sum to 3,671 s and the longest is 434.5 s, so six at a
time end in about 612 s against 1227 s, and the reservation falls from 7,362 to about 3,700 browser-seconds. On
paper (`sim-options.js`) the gauntlet goes from 63.4 to 59.1 min (−4.3 min, −6.8 %; 60.4 min, −3.0, with the leg at
the 742 s measured below, on a busier machine), and the leg leaves the critical path. MEASURED inside option A's
second prototype gauntlet (2026-12-13 12:46; the leg's row changed to `--pool=6` and 6 browsers through fg's table
rail, no proof edited, every proof on the real clock, beside the `finger` leg and the no-op hold): `[selftests] OK
— 30 self-test(s), 814 cases, 742.2s` against 1227.7 s. The files' own times sum to 4,316 s against 3,671 s (18 %
slower, 3 to 34 % a file: the machine was busier, its load 20), and the leg still ended 8 minutes sooner. What that
run did NOT do is change a proof to one browser: the files that open two held two, so the leg held more than its 6
at moments. Unit 2 measures and closes that.

**Keeps.** Every proof, every plant, every rule: the same 30 files run, each the same program on the same input.
**Could lose.** A proof that today passes only because its two pages share a moment. None is known; a proof is a
chain of independent runs of a gate. Nothing else changes.

**Cost.** Small: the leg table, `run-selftests.js`'s pool, three to six proofs' arguments, `legs-selftest.js`.
One session.

**Risk.** Low. The one real hazard is a file that still opens more browsers than it says: the run then holds more
than its budget for a while (it does today whenever a `perShard: 2` file opens fewer). The proof below measures it.

**Proof it loses nothing.**
1. `fg-gauntlet-selftest-headless.js` and `legs-selftest.js` hold the budget's arithmetic: update their cases
   with the table (a leg's browsers are what its row says; no `perShard`).
2. The leg run alone beside the sampler: `[selftests] OK — 30 self-test(s), 814 cases` (the count of the day),
   and the sampled browser count never above the pool for longer than a launch.
3. Each proof whose arguments changed still plants every rule: its own output lists the rules it planted
   (`prove-rules.js` fails a proof that leaves a rule unplanted, so a green file is the statement).
4. One `fg gauntlet`: 32 of 32, `selftests` at about half its time.

### C — The no-op hold stops at the first failing test, as a leg of its own

**What it changes.** Three things, each small (§1.6 has the mechanism):

1. **A replay stops at the first test that fails under the no-op.** The rule is "one of its tests must fail"
   (`SCRIPTING_API_UNNOTICED` fires when none does), so every test after the first failure is played for nothing —
   203 of the 231 tests failed in the measured run, and 102 of them were a test waiting out its 10-second stall
   bound (1,020 s of the 2,428). `run-all-headless.js` gains `--stop-at-first-failure` (the run ends, its summary
   written, when a test fails or stalls); `holdOne` passes it. The verdict logic of `holdOne` does not change: it
   already reads "noticed" from the first failure.
2. **A named list needs no probe page.** A replay is `--tests=<the call's callers> --keep-manifests`; the probe
   page exists to learn what a tag selects and what a pointer filter drops (`probeTests`), and costs a page boot
   of 3–4 s in each of 123 runs. With `--tests=` naming every test and the mouse pointer, the runner checks the
   names against the tests directory instead (`tests-repo-code.js` `testNames`, which every runner already
   loads) and boots no probe. The probe's rule `DID_NOT_START` keeps its plant: a shard page that never starts
   fails the same way.
3. **The hold is a leg of its own**, `apihold`: `{ name: 'apihold', in: ['gauntlet'], steps: [{ cwd: 'tests',
   script: 'scripts/scripting-api-gate.js', args: ['{SHARDS}', '--unnoticed'] }], headline: 'scripting-api-gate:
   (OK|FAILED|INVALID)' }`, and the `script` leg loses its third step. Today the hold can only start when the
   leg's suite replay and gate have ended, so the leg is a chain of 1239 s that nothing can shorten by adding
   browsers; as two legs the packer places them freely. (`--unnoticed` plays the gate's first half itself before
   it holds, so the leg is whole on its own: about 20 s repeated. Option F fixes the hint file whatever C does.)

**Time.** ESTIMATED from the 123 measured replay logs: the runs' walls sum to 2,428 s; stopping at the first
failure and dropping the probe leaves about 1,050 s (each run its boot, its first failing test, no second page). On
paper: 63.4 → 61.9 min alone; with B, 57.2 min (58.0 with B's leg as measured, option B), and neither `script` nor
`selftests` ends the run any more. Option A does not shorten the hold: MEASURED with every replay's page under the
clock (A's second prototype gauntlet), the step took 903 s against 859 s and its one-test replays 12.8 s against
12.0 s. A replay is a node start, two page boots and stalls counted in real time, none of which the clock touches.
C is what shortens it.

**Keeps.** The rule and its meaning: every marked call's no-op fails one of its tests. The INVALID cases
(`holdOne`'s `invalid(...)`: the no-op not in place, a test that never played and none that failed) are untouched.
**Could lose.** The count "n of m failed" in each call's line: it becomes "noticed by <test>". Nothing reads the
count. A replay's later tests no longer play under the no-op, so a call noticed by its first test says nothing
about the others — as today, where the rule asks for one.

**Cost.** Small: one runner flag with its summary path, `holdOne`, one table row, the gate's self-test
(`scripting-api-gate-selftest-headless.js`) and `suite-gate-proof.js` for the new flag. One session.

**Risk.** Low. The flag changes when a run ENDS, never what a test's verdict is. Hold it with a rule: a run
stopped early says so in its summary (`stopped at the first failure: <test>`), and `lib/suite-summary.js`
refuses a stopped summary where the caller did not ask for one, so no other reader can take a stopped run for a
whole one.

**Proof it loses nothing.**
1. `scripting-api-gate-selftest-headless.js` already plants `SCRIPTING_API_UNNOTICED` (a marked call whose
   no-op no test notices) and the INVALIDs: green with the new flag in place is the statement that an unnoticed
   call is still caught.
2. The hold itself is the corpus: 123 calls, 123 noticed, before and after (the gate's last line).
3. A plant for the flag in the suite runner's proof (`lib/suite-gate-proof.js`): a run of three tests whose
   first fails stops after one, names it, exits 1; the same run without the flag plays three.

### D — A twin plays the tests script mode drives differently

**What it changes.** A `<leg>-script` twin replays all 612 tests. A test that takes no script branch is, in
script mode, the same program its events twin already played: the same input events, the same page, the same
instrument. After D a twin plays only the tests that DO take a script branch, and the rest are left to the
events leg that plays them anyway.

The set is a fact of a run, never a list: the `script` leg's suite step (script mode, dpr 1) already prints a
`DRIVE_ACCOUNT` line a test, and `MacroToolkit` can count the script branches a test takes (a counter in
`_drivesByScript`'s true answer, printed as `branches=`). The `script` leg writes the names with `branches > 0 or
script > 0` to `.scratch/drive-script/script-driven.txt` beside a record of the tree it read them from; each twin
takes `--tests-from=<that file>` and REFUSES (exit 2) a file whose record is not this tree's. The packer needs
one new thing: a leg that waits for another's step (`after: 'script'` in the twin rows).

**What was measured (2026-12-13, the whole suite in script mode at 12 shards under a probe that counts the true
answers of `_drivesByScript`; `.scratch/verification-time/script-branch-probe-prelude.js`, `d-analyse.js`).**

- 143 of 612 tests take no script branch and run no script step.
- `actions=0` in the `DRIVE_ACCOUNT` line is NOT that set: one test with no action
  (`SystemTest_macroAToolbarDocksWhateverTheTilt`) took a script branch four times. The counter must be the
  branch, as above.
- Those 143 tests are **12.6 % of the suite's test time** in script mode. They are the short ones: a test with no
  gesture to replace has little to play.

**Time.** ESTIMATED from that measurement: 12.6 % of the ten twins' 12,300 browser-seconds is 1,550; on paper
the gauntlet goes from 63.4 to 61.8 min. Small.

**Keeps.** Every script-driven test under every twin. **Could lose.** A twin's replay of a test that drives
alike in both modes differs from its events replay in one way only: its neighbours on the page are script-driven,
and a fault one test leaves behind is seen at the NEXT test's reset. A leak left by a script-driven test is still
seen (its follower is another script-driven test); what goes is the coincidence of a no-branch test following it.
**Cost.** Medium: the counter and its line, the file and its record, `--tests-from=`, the packer's `after:`, the
self-tests of each. **Risk.** A stale or wrong set silently narrows ten legs; the record and the refusal are the
guard, and they need their own plants.

**Proof it loses nothing.** For each twin's gate, the proof of §2 with the narrowed set: every rule still fires.
A plant for the new rails: a file from another tree is refused (exit 2); a test that takes a script branch and is
missing from the file fails the `script` leg (`SCRIPT_DRIVEN_SET_SHORT`).

**Recommendation.** Not worth its machinery for two minutes. Listed because "the twins repeat a quarter of the
suite" is the natural first idea; measured, it is an eighth of their time.

**A separate question for the owner, not part of D: `settle-script` and the cached-versus-slow oracle.** The
`settle` leg's prelude also arms `world.doubleCheckCachedMethodsResults` (the oracle that re-derives every
cached result the slow way), which is why `settle` costs 763 s against ~515 s for the other audits, and
`settle-script` 718 s against ~360 s. The gate's own header calls `settle` "deliberately the gauntlet's ONLY
twins-live pass"; since the script twins exist there are two. Running the oracle only in `settle` would save about
358 s × 3 = 1,074 browser-seconds (1.5 min) and would stop checking the caches on the paths only script mode
takes. Under option A's clock the two oracle legs are the longest replays of the run (949 s and 932 s in the
second prototype gauntlet, where a cheap twin took about 290 s), and the same change is worth about 3 min on
paper (`proto-paper.js`). A loss, small and real; the owner's call.

### E — Shards dealt by weight

**What it changes.** The harness deals a run's tests to its shards in turn, in name order
(`AutomatorLoader.testsList`; the runners count the same way, `lib/shards.js` `shardSize`). After E it deals
them heaviest first, each to the shard with the least weight so far, from one table of weights (a test's measured
milliseconds).

**What was measured (2026-12-13; per-test real milliseconds of a script-mode run at 12 shards,
`.scratch/verification-time/test-weights.json`, analysed by `d-analyse.js`).**

| shards | dealt in turn: heaviest shard over the mean | dealt by weight |
|---|---|---|
| 3 (a gauntlet leg) | 2.8 % | 0.1 % |
| 4 (a presuite leg) | 14.6 % | 0.1 % |
| 12 (`fg suite` alone) | 21.4 % | 0.3 % |

The table agrees with the runs: the presuite's `dpr1` shards ended at 5.5, 5.6, 5.7 and 6.63 min (13 % over
their mean), and a 12-shard suite's first shards end at 1.8 min of 2.46. At 3 shards the deal in turn is already
even to 3 % by these weights, so the 7–12 % spread seen in the gauntlet's 3-shard legs (§1.4) is mostly NOT
the deal. Its cause was not measured (candidates: a test's weight differs by drive mode, density and engine; a
browser that spends the run on an efficiency core). A weight table fixes only the first.

**Under option A's clock the deal matters at 3 shards too, MEASURED 2026-12-13.** A test then weighs its CPU and
not its waits, and the deal in turn is uneven by that weight. The suite alone at 3 browsers under the clock: its
shards ended at 1.9, 2.2 and 2.70 min (the slowest 19 % after the mean). In option A's second prototype gauntlet
the events audits' shards ended at about 4.0, 4.5 and 5.8 min (15 to 24 % after the mean), the twins' 10 to 18 %,
`dpr2`'s 17 %, `settle`'s 13 %, WebKit's 4 %: a virtual leg's mean shard ended at 88 % of its slowest (19 of the 21
virtual legs print their shards' ends), and those legs held 11.8 % of their browser-seconds for shards that had
already ended, against 5.7 % in the real-clock gauntlet (`shard-idle.js`, §8). In the prototype presuite (4 shards)
`dpr1`'s ended at 2.5, 2.5, 3.0 and 3.30 min. The weights E needs under the clock are a virtual run's own per-test
milliseconds.

**Time.** ESTIMATED from the table: about −13 % of the presuite's three suite legs (−50 s of 444 s), −17 % of a
12-shard suite run alone, and at most −3 % of a gauntlet leg (on paper, 63.4 to 62.0 min). After option A,
ESTIMATED on paper from the prototype gauntlet's own legs, each virtual leg ending at its mean shard: 47.8
min against 52.5 (`proto-paper.js`; a best case: on a full machine a shard that ends early leaves its
core to the browsers still running, so part of that idle time is already used), and about
−14 % of each of the presuite's suite legs.

**Keeps.** Every test, played once. **Could lose.** The standing property that a leg's partition is the same in
every run (ruling 1; `fg-commit-point.js`, THE SHARE): with weights refreshed by each run, which tests share a
page would change from run to run, and a failure that depends on page history would move. Closed only by a
COMMITTED weight table (a file in the tests repo, rewritten by hand with a verb, so the partition changes only
when someone changes the file), which then drifts as tests change. The tests' own `testDuration` metadata is no
such table: 28 distinct hand-entered values, 15 tests without one, correlation 0.63 with the measured times.

**Cost.** Medium: the deal in the harness and its twin in `lib/shards.js`, the table and the verb that rewrites
it, the proofs of the short-shard rule. **Risk.** Two definitions of the deal (page and runner) that must agree.

**Recommendation.** On the real clock: for the presuite only, and it gives the gauntlet almost nothing. After
option A: for both, where it is worth about an eighth of every virtual leg. Either way only if the owner
accepts a committed weight table.

### F — A leg's hint is its run's own (a defect; five lines)

**What it changes.** `runPacked` (`fg-commit-point.js:583`) orders a run's legs by `work[leg]`, the
browser-seconds the leg took the last time ANY run played it, kept in one file for the presuite and the gauntlet
(`WORK_FILE`, `:573`). A leg whose steps differ by run (`script`: two steps in the presuite, three in the
gauntlet) or whose share differs (4 against 3) gets the other run's number. After F the key is the run and the
leg (`work[place + ':' + leg]`), read and written in `runPacked`, which already has `run.place`.

**Time.** MEASURED loss, reproduced on paper to 2 s (§1.2): 560 s in the gauntlet of 2026-12-13 00:08, which
followed a presuite. Not every gauntlet pays it: the false hint (1,108) sits inside the cheap twins' own hints
(1,036–1,128), so `script` sorts above them in some runs (about +100 s) and below them in others (+560 s). It has
been possible since the no-op hold joined the `script` leg on 2026-12-12, and it grows with every marked call.
After F: nothing lost, in every run.

**Keeps.** Everything: the hint is "a scheduling hint, never a verdict" (the comment above `runPacked`).
**Could lose.** Nothing. **Cost.** Five lines and a case in `fg-gauntlet-selftest-headless.js` (two runs of
its small table, a leg slower in one: each run orders by its own number). **Risk.** None beyond a first run with
no hint for the new keys (a leg with no hint starts first, as today).

**Proof.** The self-test's case, and `sim.js`: with the 2026-12-13 00:08 run's legs, the present key gives 4,493 s
and the run-and-leg key 3,933 s.

### G — The static tier beside the browsers

**What it changes.** The build's first gate, the node-tier self-tests (78 files, 2,911 cases, 32 to 51 s of a 45 to
65 s build), runs alone before everything else (§1.8). After G, `fg presuite` and `fg gauntlet` start the browser legs
as soon as the build's OUTPUT stands, and the node-tier self-tests and the static gates run beside them as one
more leg, `static`, that holds no browser. The run fails if `static` fails, exactly as it fails today when the
build's gates fail; what changes is that the legs do not wait for it.

Mechanically: `run-build.js` gains `--gates=defer` (assemble, write the tree, stamp it; skip `runGates`), and
`run-gates.js` is launched by the `static` leg (`{ name: 'static', in: ['presuite', 'gauntlet'], steps: [{ cwd:
'fizzygum', script: 'buildSystem/run-gates.js', args: ['--noSyntaxCheck=false', '--shipsTests=true', '--'] }],
browsers: 0 }`; `browsers: 0` is new: `tableErrors` admits it, `browsersOf` returns it). A plain `fg build` and
`./build_it_please.sh` keep gating before they say OK.

**Time.** ESTIMATED from the measured builds: −30 to −50 s on every presuite and gauntlet. That is about 1 % of
today's gauntlet and 7 to 11 % of today's presuite; of option A's 250 s presuite it is 12 to 20 %.

**Keeps.** Every static gate and every self-test, on every presuite and gauntlet, failing the run.
**Could lose.** The ORDER: today a gate whose own proof is broken stops the build before any verdict is read.
After G a broken proof still fails the run, but browser legs have started on a tree no gate has judged yet, so a
run that fails on `static` has also burned up to a minute of browsers. No verdict is lost. Inside `run-gates.js`
the self-tests row still runs first and alone, so a gate's verdict is still never read before its proof.

**Cost.** Small to medium: `run-build.js`, the leg table and its self-test, `fg-commit-point.js` (`fgBuild` passes
the flag from a run, never from `fg build`), the docs that say "the build runs its gates" (`lint-and-static-checks.md`
§1, three `CLAUDE.md` files). One session.

**Risk.** Low. One trap: 8 node processes at full CPU for 30 to 50 s beside browsers. On the real clock the browsers
use 5 of 12 cores, so it fits; under option A the browsers use every core, and `static` is then worth a budget
slot (give it `browsers: 2`).

**Proof it loses nothing.** `fg-gauntlet-selftest-headless.js` gains a case: a failing `static` leg fails the run
(it holds the same for every leg, so the case is one row of its small table). The build's own
`GATE_WITHOUT_REGISTRY` / `GATE_WITHOUT_PROOF` census (`run-selftests.js`) must still see `run-gates.js` launched:
`lib/what-runs.js` reads the leg table, so the new row is the launch edge.

**Not in G: skipping the build when its inputs are fresh.** `buildStaleness()` (`buildSystem/lib/build-inputs.js`)
could let a run reuse a fresh tree and save the other ~15 s. Declined here: the gates are not build inputs (that
file's header says why), so "fresh" does not mean "judged", and the saving is small.

### H — A failed leg's diagnostic replays what failed (the failing run only)

**What it changes.** A green run is untouched. In a failing run, the diagnostic of a failed leg (`collectAndRetry`,
`fg-commit-point.js:618`) replays the WHOLE leg alone. For `selftests` that is every file (§1.9: 408 s and 442 s in
the two failing runs kept, each for one failing file). After H, a leg may say how to replay only what failed:

- `selftests`: `run-selftests.js --headless --only=<the files that failed>` (the runner prints each failing
  file's name; it gains `--only=`). A file of that leg is a whole proof that shares nothing with the others, so
  "this file alone" is the same question as "the leg alone" for it.
- `apihold` (option C) and the `script` leg's hold: `--keys=<the calls that were not noticed or were invalid>`
  (the flag exists).
- Every other leg: unchanged, the whole leg alone. A suite replay is 2–3 min alone at the full width, and a
  test's failure can belong to the test before it on its page (a leak is seen at the next reset), so replaying
  only the failed tests would ask a different question.

The row carries it: `diagnostic: { args: […], from: <a regex over the leg's log that names what failed> }`; fg
substitutes what the regex captured. A leg with no `diagnostic`, or whose log names nothing, replays whole.

**Time.** MEASURED need, ESTIMATED saving: the diagnostic replayed 30 files for one and took 408 s, about the
leg's longest file (434 s under load). Replaying the one failing file costs that file's own time: from seconds to
7 min, so the saving is between nothing and 6 min of a failing run. Nothing in a green run.

**Keeps.** The ruling of 2026-12-09: a failed leg fails the run, the diagnostic is never a pass, its tally is
`FAIL(passed-alone)` or `FAIL`. **Could lose.** For `selftests`, the chance that a second file fails only in
the alone-run; that would be a new fault the alone-run was never meant to look for.

**Cost.** Small: `--only=` in `run-selftests.js`, one field in the table with its `tableErrors` rule,
`collectAndRetry`, cases in `legs-selftest.js` and `fg-gauntlet-selftest-headless.js`.

**Risk.** Low. **Proof.** `fg-gauntlet-selftest-headless.js` already drives a failing leg through both tallies
on a small table; add a row with a `diagnostic` and hold that the alone-run is launched with the captured
names, that a log naming nothing replays whole, and that neither outcome is a pass.

**A variant the owner may want, not recommended by default: stop at the first failed leg**
(`fg gauntlet --stop-at-first-failure`: no new leg starts once one has failed). It shortens a failing run
further and hides every later failure of that run, so the next run may fail somewhere new.

### I — Two cadences: the commit point and the push point — TRADES verification latency for time; the owner's call

**What it changes.** `fg gauntlet` keeps the legs a commit is most likely to break, and a second run holds all
of them: `fg gauntlet --full` (the present 32 legs), required before a push and wherever the owner wants it. In
the table a leg says which run holds it (`in: ['gauntlet']` becomes `in: ['gauntlet', 'full']` or `in: ['full']`;
`RUNS` gains `'full'`; the presuite is untouched). The legs that move to `full` only, in the variant measured
here: the ten `<leg>-script` twins and the no-op hold. The commit point keeps `script`, the dpr-1 twin, so a
script path that breaks a picture at dpr 1 still fails every commit.

**Time.** ESTIMATED on paper from the measured legs (`sim-options.js`): the commit point is 29,242
browser-seconds, 45.0 min; with B, 38.4 min. The full run stays what the other options
make it.

**Keeps.** At the push point, everything. At the commit point, every events replay, every audit, every rig,
every proof, and script mode at dpr 1.
**Loses, at the commit point.** A fault only a twin sees: a script path that is wrong only at dpr 2, only under
WebKit, or only to an audit's instrument (a leak only `vmtruth-script` reaches, a dropped invalidation only
`paint-script` sees). It is found at the next full run, later, among more commits. Evidence on how often: thin.
The twins have existed since 2026-12-10; in the seventeen kept gauntlets no twin failed (the two failing runs
failed in `selftests`). Seventeen runs do not show a rate.
**How the loss is closed.** The full run gates every push, so nothing reaches the remote unverified; a fault
found there is bisected with the failing leg alone (`fg <leg>`-style: one leg is 6 min at 3 browsers, 2–3 min at
12). What is not closed is the cost of finding it late.

**Cost.** Small: one run name in the table, the verb's flag, `fg`'s usage and the `CLAUDE.md` paragraphs that
say what a commit point is. **Risk.** The habit: a tier that is rarely run is a tier that rots. The standing
instructions would have to say "no push without `fg gauntlet --full`" as flatly as they say "no commit without
`fg gauntlet`" today.

**Proof.** There is nothing to prove equal: this option is a smaller check by design. What can be proven is that
the two runs together are the present one: `legs-selftest.js` holds that every leg of the table is in `full`, and
that `full` minus `gauntlet` is exactly the listed legs.

**Recommendation.** The owner's trade, at any point (§6, item 8); the plan does not make it for the owner.
Today it takes 18 min off the commit point. After A the same trade is still there, on a shorter run: on paper
from the second prototype gauntlet's own legs, 33.3 min against 52.5 (under the clock a run's time is its CPU,
and ten of the 21 virtual replays are twins). If A is declined, I is the largest saving left. Either way the
weighing is minutes at every commit point against late discovery of twin-only faults.

### J — Composed audits (Q2 again) — DECLINED by the owner on 2026-12-09; not recommended

This is the option the earlier loop named Q2 and the owner declined (§0.3, ruling 4, in the ledger's words). It
is listed because one fact is new, and so that the next reader finds the answer here and does not rediscover the
idea.

**What it would change.** The seven audited gates (`tiernaming`, `settle`, `capstone`, `revisits`, `storage`,
`islandtruth`, `vmtruth`) and the paint audit each replay the whole suite at dpr 1 under one instrument. Composed,
one replay would carry several instruments whose hooks do not touch (the earlier ledger's H6 listed which pairs
are independent), each gate reading its own bucket from the shared run.

**The new fact.** When Q2 was declined the gauntlet held 21 legs and the audited replays were 8 of them. The
script twins have since doubled them: 16 audited replays, 22,767 browser-seconds, 52 % of the gauntlet (§1.3:
the eight events ones 13,095, their eight twins 9,672). Composing the six cheap audits into two passes per
drive mode would remove 8 replays, about 10,400 browser-seconds, 14 min.

**Why it is still not recommended.** The owner's reason has not changed: a composed pass is no longer one
prelude, one verdict, one bite-proof; a failure in a composed pass is ambiguous until re-run alone; and two
instruments in one page can mask each other in ways their separate proofs never exercised (the `settle` prelude
arms the cached-versus-slow oracle, which changes what every later read returns). Option A leaves each of the 16
replays whole, and MEASURED it shrinks them by less than J would: in A's second prototype gauntlet the seven
cheap events audits took a third less than on the real clock (342–365 s against 509–520 s), their twins a
seventh less (285–322 s against 345–366 s), and the two oracle legs a quarter MORE (reframe R6). So J's saving
does not go away under A: under the clock a run's time is its CPU, and J is one of the few options that remove
CPU work (§6, "What no order gives"). That is a fact put before the owner, not a recommendation. The ruling
stands until the owner reopens it (§9, ruling 9), and J would then need, per composed pair, the proof of §2 run
with both instruments present: every rule of both gates still fires by its own line.

### K — Change-aware selection, as a tier BEFORE the presuite (not for the gauntlet)

**What it would change.** `fg coverage` (~7 min) measures, per test, which methods the engine runs, into
`Fizzygum-tests/.scratch/who-runs/index.json`; `fg whoruns <Class.method>` reads it. A new verb, `fg quick`,
would map the working tree's changed lines to the methods that hold them, take the union of the tests the index
says run those methods, and play only those at dpr 1 — a first answer before the presuite.

**What was measured (2026-12-13, no run needed: the index of 2026-12-09, 585 tests, against the last 80
commits that touch `Fizzygum/src`; `.scratch/verification-time/d2-selection.js 80`).**

| reading | mean share of the suite selected | median | commits selecting ≥ 90 % |
|---|---|---|---|
| lenient (a touched member the index does not know counts as its whole class) | 86 % | 100 % | 66 of 80 |
| strict (such a member is ignored: a lower bound) | 60 % | 70 % | 38 of 80 |

A one-method commit to `Widget.fullDestroy` selects every test. Core methods are run by everything.

**Why it is not for the gauntlet.** Two reasons, either one enough. (1) It selects most of the suite, so there is
little to save. (2) The index says which tests RUN a method, which is a ceiling on which tests would NOTICE a
change to it, and a floor on nothing: a change can alter a test that never runs the changed line (a class field's
default, load order, a shared cache, a stale index). A commit point that skipped tests on its word would be a
weaker check.

**Where it is honest.** As `fg quick`: a tier that claims nothing, runs first, and is always followed by the
presuite. For the 14 of 80 commits that select under 90 % it answers in under a minute what the presuite answers
in seven. Under option A the presuite itself is four minutes (250 s, MEASURED, §3 A), and `fg quick` is worth little.

**Cost.** Medium (the line-to-member map exists in the probe; a stale-index refusal; the verb). **Risk.** Its
verdict being read as a pass. **Proof.** None is possible, and that is the finding: "the tests that would notice"
cannot be computed from "the tests that ran", so a selection can be measured (the table above) and never proven to
lose nothing. **Recommendation.** Do not build it unless A's first stage is declined.

### L — A second machine

**What it would change.** The legs are independent programs reading one built tree; a second Mac of the same OS
family would take half of them. `fg gauntlet --split=1/2` and `--split=2/2` would each pack a fixed half of the
table (the split a column of `legs.js`, so the two halves cannot overlap or leave a leg out), and a third command
would join the two verdict files.

**Time.** ESTIMATED: the floor halves (44,119 browser-seconds over 24), so about 33 min today, on top of
whatever the other options give.

**Keeps.** Every leg, whole. References are keyed by OS, pixel ratio and backend, never by machine
(`Fizzygum-tests/CLAUDE.md`, "Test & reference-image layout"), and SWCanvas pixels do not depend on the display.
**Could lose.** Nothing by design. In practice: two trees that must be the same commit and the same build (the join
must compare both repos' shas and the two built trees' fingerprints, which `fg fingerprint` already computes), two
browser installs that must match, and a second machine's background load that no one is watching (the PRE-FLIGHT
runs on each).

**Cost.** Hardware, then medium: the split column, the join, a way to launch the far half (ssh), keeping two
checkouts in step. **Risk.** Operational, not verificational. **Proof it loses nothing.** Each half's legs are the
present legs, unchanged, so their own proofs stand; `legs-selftest.js` holds that the halves are disjoint and
together the whole table; the join refuses two verdicts that were not read from the same tree. **Recommendation.**
Not now: the options that cost no hardware come first. After them, more cores (a second machine, or one machine
with more of them, below) are the one lever left that keeps every leg at every commit point (R6): the owner's to
weigh against hardware and operations.

**The machine-level lever that is not a second machine.** This one is a laptop and slows under sustained
all-core load (§1.1). On the real clock that hardly matters: the browsers use five or six of its cores. Once
option A has made the run compute on every core, the machine's sustained speed IS the run's time, and a desktop
of the same chip family, which holds its speed, would shorten every run by what this one loses to heat (up to
the 52 s against 92 s of §1.1 for one suite; the prototype gauntlet of option A is the sustained figure on this
machine). Not measured: no such machine was at hand.

**And a machine with more fast cores is the same lever with no machinery at all.** The budget's width is the
machine's performance cores (`budgetWidth`, `fg-commit-point.js:550`), read at each run. ESTIMATED by
arithmetic only: the present legs are 44,119 browser-seconds, so their floor is 61 min at 12, 46 min at 16 and
31 min at 24 on the real clock, with no change to a leg, a rule or a line of fg (a sharded leg's share is a
quarter of the width, so its partition differs from this machine's; references do not depend on the partition).
Under option A the run is its CPU work over the cores that do it (§3 A, reading 4 of the second prototype
gauntlet), so cores turn into minutes more directly still.

### M — A headless run draws nothing for a watcher (pays only under A)

**What it changes.** While a test plays, the harness moves a pointer indicator and fades two button indicators in
the page's DOM, beside the canvas, "so a person watching a test play sees each press, release and move. Nothing
here touches the canvas" (`Fizzygum-tests/Automator-and-test-harness-src/ActivePointerTestSupport.coffee`, its
header; the hand calls `_movePointerIndicatorTo` at every pointer move,
`Fizzygum/src/ActivePointerWdgt.coffee:1806`). `_movePointerIndicatorTo` reads the indicator's `clientWidth` and
`clientHeight` and writes its style, which makes the browser lay the page out again at every synthetic move. After
M the headless runners ask for none of it, the way they already pass `intro=0` to skip the per-test title slide
(`Fizzygum/src/boot/globalFunctions.coffee`, the comment `?intro=0|off`; `Fizzygum-tests/CLAUDE.md` says of it
"DOM-only so verdicts are unchanged"): one switch for "nobody is watching" (a parameter beside `intro=0`, or
`intro=0` widened to mean it; the unit asks the owner which), read once, and the four members return at once when
it is set. A person opening the harness page in a browser sees the indicators as today.

**What was measured (2026-12-13; one shard page of 51 tests under the clock and V8's sampling profiler,
`profile-shard.js --warp`, then the same with the four members made no-ops, `--no-watcher`; §8).**

| the page | its 51 tests took (two runs each) | `_movePointerIndicatorTo`, self time |
|---|---|---|
| as today | 12,904 ms and 13,022 ms | 1,075 ms and 1,080 ms (7.4 % of the profile) |
| the four members no-ops | 11,628 ms and 11,672 ms | — |

**10.1 % of the page's test time** is the watcher's aids; three quarters of that is the one member that forces
a layout.

**Time.** On the real clock, nothing: the page waits whatever it computes (§1.4). Under option A the page's CPU is
the run's time, and this is a share of it. ESTIMATED from the profile: about a tenth of each replay that runs under
the clock at dpr 1, and less at dpr 2, where the page's own painting is the larger share. On paper from option A's
second prototype gauntlet (its measured legs, a tenth off each virtual dpr-1 replay): 49.3 min against 52.5.

**Keeps.** Every pixel: the indicators are DOM elements outside the canvas, and a reference is the canvas.
**Could lose.** A fault in the indicators themselves in a headless run; they are a watcher's aid and no gate
reads them. A person watching the page still exercises them.

**Cost.** Tiny: a query parameter and four guards, the runners' URL (`harnessUrl`), one case in the suite
runner's proof that the parameter is composed. **Risk.** None to a verdict.

**Proof it loses nothing.** The suite green on the same references with the parameter on (the references ARE
the statement that the canvas did not change), and §2's hold run: 123 noticed.

**Recommendation.** With A, not before it.

---

## 4. Rejected alternatives (do not re-attempt without a new fact)

Each was measured or checked on 2026-12-13 unless it says otherwise.

1. **Uncap the frame rate** (`--chrome-args="--disable-frame-rate-limit --disable-gpu-vsync"`). MEASURED: the
   suite takes 148 s with or without it, and the browsers burn 688 % CPU against 498 %. A test waits on
   milliseconds, not on frames (§1.4). The frames only get more numerous.
2. **Widen the budget past the fast cores on the real clock.** MEASURED again: one suite ends sooner at 16, 20 and
   24 browsers (128, 133, 112 s against 148 s) and every browser is slower (3.35 and 4.39 browser-seconds a test
   against 2.90). Declined on 2026-12-09 because every wall-clock wait in a page then measures contention, which
   is how load-sensitive failures are made; that reason stands for any leg on the real clock.
3. **Shrink the macro's floors at `speed=fastest`** (100 ms click hold, 300 ms drag, 350 ms click guard). They are
   not padding: each is a product fact stated in page time. The click guard is wider than the hand's 300 ms
   double-click window; the drag floor keeps a drag across several frames because some handlers sample the hand
   once a frame; the click hold puts the press and the release in different world cycles
   (`MacroToolkit.coffee`, the comments above `@clickGuardWindowMs`, `@dragFloorMs`, `@clickHoldFloorMs`).
   Shrinking them changes what the tests exercise. Option A keeps every one of them, in page time.
4. **Retry a failed leg, a failed shard or a failed test into a pass.** Ruled out on 2026-12-09 (§0.3, ruling 3).
5. **Drop the plain `dpr1` leg** because eight audited replays also compare every picture at dpr 1. It is the one
   replay with no instrument in the page, and the presuite needs the row anyway.
6. **Boot the suite from the pre-compiled image.** The suite does not run on that tree (`dev-precompiled` ships
   `index.html` only: `Fizzygum/CLAUDE.md`, "Build, run, watch"), and page boots are about 1 % of the work (some 90
   pages a gauntlet outside the proofs and the hold, 3–4 s each).
7. **Keep a leg's verdict for the inputs it was read from** (skip a leg whose inputs have not changed). 152 of the
   last 200 Fizzygum commits touch `src/`, and the fix between the two gauntlets of 2026-12-13 was a source
   change: almost every commit point invalidates every leg. What is left is a cache whose every missed input is a
   false pass.
8. **Skip the build when its inputs are fresh.** The gates are not build inputs, so "fresh" is not "judged"
   (`Fizzygum/buildSystem/lib/build-inputs.js`, its header); the saving is ~15 s once option G has moved the
   self-tests.
9. **Deal tests to shards as each shard asks** (a queue the pages pull from). The pages would end together, and
   the order of tests on a page would differ in every run; a failure that depends on what played before it could
   not be replayed from the run's own record without more machinery, and ruling 1 keeps the partition fixed.
10. **Play dpr 2, WebKit or the finger on a subset of the suite.** A real loss with no measured bound: the
    `fracplane` rider exists because a class of fault is invisible at dpr 1.
11. **The browser's own virtual time** (`Emulation.setVirtualTimePolicy` over the DevTools protocol), in place of
    option A's page script. NOT measured. Rejected on reach: it is Chrome's alone, and half the point of the
    WebKit legs is that they run the same program.
12. **Give a finished shard's browser back to the budget at once** (the leg's partition untouched). The waste is
    real: MEASURED, the 19 three-shard suite legs of the 09:34 gauntlet whose logs are kept held 1,628 of their
    28,350 browser-seconds for shards that had already ended (5.7 %), and the prototype gauntlet's virtual legs
    11.8 % (`shard-idle.js`, §8). But the packer cannot use what comes back one browser at a time: a
    sharded leg needs its whole share at once. On paper (`sim-release.js`, the measured legs and their measured
    shard ends) the run does not get shorter: 63.4 min as today, 65.2 min with the browsers given back, the
    free browsers idle 8.9 % of the time against 1.6 %. What recovers the waste is shards that END together
    (option E), not browsers freed apart.
13. **Compose the audits** (Q2): option J. **Select tests by coverage for the gauntlet**: option K.

---

## 5. The options side by side

Times are for the gauntlet unless a row says otherwise; the present run is 63 min green (59.6–70.2 over fifteen
runs) and 71 and 83 min in the two kept runs with a failing leg (the second also paid the hint defect). "Paper" is
§8's `sim-options.js` over the measured legs; "measured" names its run.

| | option | gauntlet time | basis | keeps | could lose | cost | risk |
|---|---|---|---|---|---|---|---|
| A | virtual frame clock in the pages that play the suite | presuite 444 → 250 s (−44 %); gauntlet 63 → 52.5 min in a table with B and the split hold (60.7 min on paper without the clock) | measured: prototype gauntlet, suite runs | every test, reference, instrument, rule, leg | accidental meeting of load-cadence faults in the replays that go virtual (two stay real; cadence becomes a stated schedule) | medium–large (4–6 sessions with spikes) | medium: an unlisted difference between a virtual page and a real one (four met in the proofs, none in the suite) |
| B | self-test leg holds what it runs | −3.0 to −4.3 min (63.4 → 60.4 to 59.1) | paper, from measured files; the leg measured at six files: 742 s against 1227 s | every proof | nothing known | small | low |
| C | no-op hold stops at the first failure, own leg | −1.5 min alone; with B −5.4 to −6.2 min (58.0 to 57.2) | paper, from 123 measured replays | the rule (one test must fail) | the "n of m failed" count a call | small | low |
| D | twins play only script-driven tests | −1.6 min (61.8) | paper, share measured (12.6 %) | every script-driven test under every twin | a no-branch test's replay among script-driven neighbours | medium | a stale set narrows ten legs |
| E | shards dealt by weight | real clock: −1.4 min at most, presuite −50 s. After A: 52.5 → 47.8 min on paper | paper, imbalance measured on both clocks | every test once | the fixed partition, unless the weights are committed | medium | two definitions of the deal |
| F | a leg's hint is its run's own | 0 to −9.3 min (the gauntlet after a presuite) | measured (560 s), replayed on paper to 2 s | everything | nothing | five lines | none |
| G | static tier beside the browsers | −30 to −50 s, presuite too | measured build | every gate, failing the run | the order (browsers start on an unjudged tree) | small–medium | low |
| H | failed leg's diagnostic replays what failed | green: 0; failing: 0 to −6 min | measured need (408 s, 442 s) | the ruling: a failed leg fails the run | nothing meant | small | low |
| I | two cadences (commit point, push point) — a TRADE | commit point −18 min (45.0); with B 38.4 | paper | everything at the push point | twin-only faults found later | small | the rarely-run tier rots |
| J | composed audits (Q2) — DECLINED | −14 min | paper | each rule, in a shared page | one prelude, one verdict, one proof a leg | medium–large | instruments masking each other |
| K | change-aware selection | not for the gauntlet | measured: selects 86 % (mean), 100 % (median) | — | "ran" is not "would notice" | medium | a selection read as a pass |
| L | a second machine | about half | arithmetic | every leg | nothing by design | hardware + medium | operational |
| M | a headless run draws nothing for a watcher | with A: about a tenth of each dpr-1 replay (52.5 → 49.3 min on paper); without A: nothing | measured: profile of one shard page (−10.1 %) | every pixel (the aids are DOM beside the canvas) | the aids themselves, unwatched | tiny | none to a verdict |

What combines: A, B, C, F, G, H and M are independent and add (M only on top of A). B and C matter more under A,
not less: with every browser a busy core, a reserved browser that runs nothing is a core left idle. D, I and J each
shrink in minutes under A, by about the share A takes off the replays they remove, and none shrinks to nothing:
under the clock the virtual legs are CPU-bound, and they are the options that remove work (§6, "What no order
gives"). E is a packing gain: worth more under A than on the real clock (by CPU weight the deal in turn is uneven),
and less than its paper figure where the machine is full, since a shard that ends early leaves its core to the
browsers still running.

---

## 6. Recommendation, in order

1. **F first.** Five lines. A gauntlet that follows a presuite gets `script`'s presuite hint; where that sorts
   `script` below the cheap twins, the run loses up to 9 minutes (560 s measured, §1.2), and about 100 s where it
   sorts above them. F removes the loss in every run, and it can lose nothing.
2. **B and C next**, in either order. Together, on paper, 63.4 → 57 to 58 min; `selftests` and `script`, today the
   two longest legs and the ones that set the run's end, both leave the critical path. Both are small, both
   keep every check, and both are worth more once A lands.
3. **A's spikes, then A's first stage (the presuite).** A is the only option that changes what a replay costs
   and not how replays are packed. MEASURED: the presuite falls from 444 s to 250 s. It keeps every test,
   reference, instrument and rule, and it is the one option here with a blind spot that has to be argued (the
   accidental meeting of load-cadence faults), so it starts with spikes that change no tracked file and report
   against stated rules. Stage 1 leaves the commit point exactly as it is, and the proofs it needs are already
   green under the clock.
4. **A's second stage (the gauntlet), on the owner's word after the first.** MEASURED once: a gauntlet of 52.5 min
   against 63, in a table that also holds B and the hold as its own leg (60.7 min on paper without the clock), so
   about 8 min of it are the clock's. That is less than the standalone runs promised, and the run itself says why:
   a whole gauntlet is mostly computing already (option A, the second prototype gauntlet, readings 2 to 4), and
   this laptop slows when every core works (§1.1). Stage 2 is also the stage that needs the plant rail's rework
   (unit 6.2). It is worth more beside C whole and M, and on a machine that holds its speed.
5. **M with A** (a tenth of each dpr-1 replay's CPU for a query parameter and four guards), and **G and H when
   convenient.** Each is small. G is worth 30 to 50 s a run today and proportionally more after A; H is worth up to
   6 min of a failing run.
6. **E with A, if the owner accepts a committed weight table.** On the real clock it is the presuite's alone
   (−50 s). Under the clock the deal in turn is uneven at three shards too, and E is worth about an eighth of
   every virtual leg (47.8 min against 52.5 on paper).
7. **Not D** (measured: an eighth of the twins' time, for real machinery), **not K** (it selects nearly
   everything), **not L** yet, **not J** (declined; A leaves each audit whole).
8. **I at any point, as the owner's trade.** Today it takes 18 min off the commit point (45.0 min on
   paper). After A's second stage it would still take about 19 min (on paper from the prototype's legs:
   33.3 min against 52.5), and it is then the largest lever left on this machine.

**What the order gives.** After F, B and C: a gauntlet of 57 to 58 min (on paper), every run, no 9 minutes
lost to the hint. After A's first stage: a presuite of 250 s against 444 s (MEASURED). After its second:
a gauntlet of 52.5 min (MEASURED once, in the prototype), and 47.4 min at best with C whole and M, 43.6 with E
too (on paper from that run's legs). After G: 30 to 50 s less on each.

**What no order gives.** A gauntlet much under 45 min with every leg whole on this machine.
Under the clock every virtual leg is CPU-bound, and the machine is full while they run (option A, the second
prototype gauntlet, readings 2 and 4), so
what is left after C, M and E (on paper, with all three: 43.6 min at best) is the legs' own work at the
speed this laptop sustains. Past that, time comes only
from running less at a commit point (I; the oracle in one `settle` leg, ruling 7: about 3 min under
the clock, on paper; J, declined), from more or cooler cores (L), or from a cheaper product (below).

**What comes after this plan, if more is wanted.** Under the clock most of the gauntlet's time is the machine's CPU,
so the next levers are of two kinds, and both are outside this plan: making the product's own
work cheaper where the profile points (the software rasterizer's clears, the reset's reconstruction, the
compiler run on each test's macros), and the machine (§1.1: this one slows under sustained all-core load).

---

## 7. The units, in execution order

Each unit is one commit per repo it touches, made only on the owner's word (§0.5). The owner's rulings of §9 say
which units run. A unit names its files, its steps, its proof and what "done" means. Line numbers are those of
the trees named in the header; grep the name first.

### 7.0 The verification protocol of every unit

1. `fg lint` (changed scripts parse).
2. The unit's own self-tests, run directly: a node-tier one as `node <file>` from its repo (seconds), a headless
   one alone the same way (it boots the built page; build first).
3. `/Users/davidedellacasa/code/Fizzygum-all/fg presuite > /tmp/fg-presuite-<unit>.log 2>&1` in the background,
   while iterating.
4. To close: `/Users/davidedellacasa/code/Fizzygum-all/fg gauntlet > /tmp/fg-gauntlet-<unit>.log 2>&1` in the
   background, green, every leg PASS. Record its `total` line and each changed leg's seconds in the commit
   message, beside the same numbers of the run before the unit. A unit that claims time shows it in that pair.
5. The proof of §2 the unit names, green.
6. The documents that state what changed, in the same commit: the umbrella `CLAUDE.md` (its gauntlet paragraph
   states the number of legs, the share, "the self-test leg twice it"), `Fizzygum/CLAUDE.md`,
   `Fizzygum-tests/CLAUDE.md` (both have a byte ceiling held by the `refs` leg: a paragraph added takes one out),
   `Fizzygum/docs/architecture/lint-and-static-checks.md`, `fg`'s own usage text. Present tense, no history.

A leg added or removed changes the count the documents state (32 today): C adds `apihold`, G adds `static`.

### Unit 1 — F: a leg's hint is its run's own

- **Files:** `Fizzygum/buildSystem/fg-commit-point.js` (`runPacked`, `:583`: the `hint` reader at `:587` and the
  write at `:606`), `Fizzygum/buildSystem/fg-gauntlet-selftest-headless.js` (it drives fg over a small table
  through `FG_LEGS_TABLE`).
- **Steps:** key the hint by `run.place + ':' + leg` in both places. Leave the file's name and its "a hint, never
  a verdict" status alone. Add the self-test case of option F.
- **Proof:** the case; and one presuite followed by one gauntlet, whose log shows `script` among the first legs
  started.
- **Done when:** the gauntlet after a presuite starts `script` in its first wave of starts.

### Unit 2 — B: the self-test leg holds what it runs

- **Files:** `Fizzygum/buildSystem/legs.js` (the `selftests` row, `:119`; `browsersOf`, `:260`; `tableErrors`'
  two `perShard` rules, `:295`; the header's `perShard` paragraph), `Fizzygum/buildSystem/run-selftests.js`
  (`HEADLESS_POOL`, `:89`; `runAll`), `Fizzygum/buildSystem/legs-selftest.js`, the proofs option B lists.
- **Steps:** (1) measure which files ever hold two browsers (`e2-selftests.sh`'s method: each file alone beside
  the sampler). (2) Give each such proof one shard where its rule allows, and a `// browsers: 2` header line
  where it does not. (3) `run-selftests.js --pool=N` fills N browsers, a marked file counting two. (4) The row
  becomes `steps: [{ … args: ['--headless', '--pool={SHARDS}'] }]` with no `perShard`; delete the field, its
  rules, its cases, its paragraph.
- **Proof:** option B's four points.
- **Done when:** the leg's seconds in a green gauntlet are about half of the run before, and the sampled browser
  count of the leg alone never stays above its pool.

### Unit 3 — C: the no-op hold stops at the first failure, as its own leg

- **Files:** `Fizzygum-tests/scripts/run-all-headless.js` (the flag, the summary; the probe at `:732`),
  `Fizzygum-tests/scripts/lib/suite-summary.js` and its self-test, `Fizzygum-tests/scripts/scripting-api-gate.js`
  (`holdOne`, `:399`), `Fizzygum-tests/scripts/lib/suite-gate-proof.js`,
  `Fizzygum-tests/scripts/scripting-api-gate-selftest-headless.js`, `Fizzygum/buildSystem/legs.js` (the `script`
  row, `:56`; the new `apihold` row).
- **Steps:** option C's three, in that order, each with its plant before the next.
- **Proof:** option C's three points; the hold's last line reads 123 noticed (the count of the day) before and
  after.
- **Done when:** a green gauntlet shows `script` at about a third of its seconds and `apihold` as a leg.

### Unit 4 — G: the static tier beside the browsers (optional; small)

- **Files:** `Fizzygum/buildSystem/run-build.js` (`runGates`, `:415`, and the flag), `fg-commit-point.js`
  (`fgBuild`, `:349`), `legs.js` (the `static` row, `browsers: 0` in `browsersOf` and `tableErrors`),
  `legs-selftest.js`, `Fizzygum/buildSystem/lib/what-runs.js` (it must still see `run-gates.js` launched).
- **Proof and done:** option G's.

### Unit 5 — H: a failed leg's diagnostic replays what failed (optional; failing runs only)

- **Files:** `fg-commit-point.js` (`collectAndRetry`, `:618`), `legs.js` (the `diagnostic` field and its rule),
  `run-selftests.js` (`--only=`), the two self-tests option H names.
- **Proof and done:** option H's.

### Unit 6 — A: the virtual frame clock

**6.0 — the spikes** (no tracked change; report to the owner before 6.1): A-S1 to A-S4 of option A, each with
its decision rule. The prototypes are in `.scratch/verification-time/` (§8); a fresh clone rewrites them from
option A's description of a turn and of the hold.

**6.1 — the page script and its proofs.**
- **Files (new):** `Fizzygum-tests/scripts/lib/virtual-clock-page.js` (the script: a function of a period
  SCHEDULE — a number of milliseconds, or a seed and the bands of an irregular one — that answers the text to
  install); `Fizzygum-tests/scripts/lib/virtual-clock-selftest.js` (node tier: the script run in a `vm` context
  with a fake `MessageChannel`: a turn is one of the three kinds; timers run in due order, ties by creation; an
  interval re-arms; a cleared timer never runs; a frame moves the clock by exactly the period; a spin on the
  clock inside one turn is refused by name; the hold stops
  frames and timers and a second hold nests; an abandoned hold says so; the schedule with a seed is the same
  sequence twice).
- **Steps:** start from `timewarp2-prelude.js` (the appendix). Keep the originals (`Date`, the real `setTimeout`)
  private to the script. Count frames, holds and bypasses on one page object the runner reads at the end.
  The hold keeps WHAT it waits for (its kind and URL), so an abandoned hold names the waits nothing answered
  (the prototype's `timewarp2-prelude-names.js` does; the plain prototype says only how many).
- **A second defect of the prototype to design out, MEASURED 2026-12-13:** its hold is abandoned after 15 s on
  the WALL, and a page's own long task holds every answer back for as long as it runs (the menu sweep is one
  `page.evaluate`; six script loads it started were called abandoned when it ended, and its proof failed on the
  console error). A hold's age counts only while the page is free to take an answer: past the wall, the script
  gives the event loop free turns before it abandons (`timewarp2-prelude-turns.js` gives two seconds, and the
  proof is green under it). The self-test holds the case: a wait whose answer is queued behind a 20-second task
  is answered, never abandoned.
- **One defect of the prototype to design out, MEASURED 2026-12-13:** its turn runs "the timers due now" before
  it considers a frame, and a timer that re-arms itself at ZERO delay is always due now, so such a chain starves
  the frames for as long as it lives (a probe's `setTimeout(poll, 0)` waiting for a class hung the page; the
  same poll on a 5 ms interval, as the bite-proofs' plants poll, ran). A real browser interleaves frames with
  timers and clamps a timer nested more than five deep to 4 ms. The script takes the browser's clamp (page time
  then moves, and the frame comes due) and its self-test holds the case: a zero-delay chain of a thousand
  timers lets every frame asked for run.

- **A design question the unit settles by measurement:** what a hold stops (option A, blind spot 8). The
  prototype's stops frames and timers; the alternative lets frames turn at a clock that stands still, so a
  once-a-frame poll and the world's idle cycles go on while no page-time bound can run out. Rule: the one under
  which the suite passes on every configuration of option A's table AND every proof is green; if both, the
  prototype's (it burns no CPU while it waits). MEASURED so far (option A, blind spot 8): the standing-clock hold
  is green on the storage proof where the prototype's is red, and the suite at 12 browsers passes under it in the
  same 52 s; it has not been run on the other configurations of option A's table.

- **Not done, on purpose:** moving the clock a little at every read, so that a busy-wait ends and a time budget
  is spent (option A, blind spot 6). Page time would then depend on how often code reads it, and a frame would
  no longer be exactly its period. The script refuses a spin by name instead.

**6.2 — the rail.**
- **Files:** `Fizzygum-tests/scripts/lib/page-rails.js` (`clockArg(argv)`: `--clock=real` (default) or
  `--clock=virtual[:<schedule>]`, a second `--clock=` refused as `scriptArg` refuses a second `--prelude=`, `:51`;
  `installClock(page, clock)`, called BEFORE `installPrelude`, `:66`, so a plant and an audit prelude meet the
  page's clock already in place); every caller of `installPrelude` and the three suite runners' own installs
  (`run-all-headless.js:282`, `run-macro-test-headless.js:298`, `run-sequence-headless.js:152`,
  `run-paint-audit.js`); `Fizzygum-tests/scripts/lib/audited-suite.js` (`parseGateArgs`, `:71`, forwards
  `--clock=` as it forwards `--drive=`, `:82`); `scripting-api-gate.js` (the gate forwards it to its replays, as
  it forwards `--prelude=`); `Fizzygum-tests/scripts/lib/gate-tokens.js` (the clock's console tokens are gate
  tokens).
- **Rules, each with its plant** in `lib/suite-gate-proof.js` (both engines' proofs share it): option A's proof,
  point 4.
- **The plants' give-up becomes an event** (option A, blind spot 7; stage 2 needs it, stage 1 does not, and it
  is right on the real clock too): `applyPlant`
  (`scripts/audit-preludes/audit-head.js`) and `whenPresent` (`scripts/lib/gate-bite-proof.js:163`) give up when
  boot has taken its last step with the hook still missing (the page already says when: the predicate
  `startedWithin` waits on, `lib/headless-driver.js`), a lazy part's plant when its part has arrived; neither
  counts frames or polls. Their own self-tests hold both directions: a plant whose hook arrives late in boot
  applies, and a plant whose hook never comes still says `PLANT_NOT_APPLIED`. And a plant that must stand in the
  world BEFORE the first test's reset says so and is installed on that event, not by a frame poll that a held
  page never turns (`audit-preludes/storage-plant.js`, MEASURED: under the hold its gate passed the planted
  run). Sweep every `*-plant.js` and every inline plant for a poll that assumes frames pass while files load.
  Every audit PRELUDE installs the same way (`function poll() { if (!install()) requestAnimationFrame(poll); }`,
  in each): hold, by a case in `preludes-install-selftest-headless.js` run with `--clock=virtual`, that each is
  installed before the first test's opening reset in a held page (a run prints `… installed frame=<n>`;
  MEASURED in the hold's replays: the no-op prelude installed at frame 0 in 169 of 169 real pages, and in 164 of
  169 held ones, at frame 1 in the other five, with the same verdict in every call).
- **A proof runs under the clock its leg runs under.** The audited gates' proofs and the suite runner's go
  virtual with their legs; a rig's proof stays real with its rig; `macro-input-clock-selftest-headless.js` plants
  its stall as a 250 ms period under the clock (blind spot 6) and keeps one real-clock run of the busy-wait.
- **Steps:** the runner prints one line a shard at its end (`CLOCK virtual <schedule> frames=<n> holds=<n>`), so
  a log says which clock judged it; a capture (`capture-macro-test-references.js`, `recapture.js`) REFUSES
  `--clock=virtual`: a reference is written from a real page. The tools that RE-CATCH a failure take the flag
  and pass it on (`run-macro-test-headless.js --dump-failures`, `make-diff-page.js`, `run-sequence-headless.js`,
  the diagnostic run of a failed leg, which fg already replays with the leg's own arguments): a failure seen
  under a schedule is replayed under that schedule, and a suite failure's line names the clock it failed under.
- **Proof:** `suite-gate-chrome-selftest-headless.js` and `suite-gate-webkit-selftest-headless.js` green with the
  four new rules planted; `preludes-install-selftest-headless.js` green with `--clock=virtual` on its runs (every
  audit prelude installs beside the clock).

**6.3 — the legs, in two stages** (each a commit of its own, each closed by its own gauntlet).
- **Stage 1, the presuite (A-presuite).** `Fizzygum/buildSystem/legs.js`: the three suite legs' steps take
  `--clock=virtual` in the presuite run only (a step's `in`). The gauntlet's rows do not change. Proof: the
  suite runner's two proofs, the paint audit's and the scripting-API gate's green with `--clock=virtual` on
  their runs; `fg presuite` green three times; the gauntlet green and unchanged in time.
  **As built (2026-12-14).** As written, the presuite went red: on the clock its 12 browsers compute without pause
  on the 12 performance cores, and the `static` leg, counted at no browser, runs 8 CPU-bound node processes at once
  (`run-selftests.js` `NODE_POOL`, then `run-gates.js` `POOL`). They ran ×3.6 to ×4.1 their time beside the
  real-clock presuite, whose browsers sit idle in waits, and one proof went 120 s without printing and was killed
  (`run-selftests.js` `QUIET_SECS.node`; its silent stretch is 6 s alone). So a row's `browsers` may be one number per
  run, and `static` holds `{ presuite: 8, gauntlet: 0 }` (`legs.js`, its row's comment; `runPacked` hands
  `browsersOf` its run; `legs-selftest.js` holds the 8 to both pools, and each case was seen failing on its plant).
  MEASURED, one run at a time: the presuite on the real clock 418 s; with stage 1, 218, 324 and 310 s (mean 284, so
  134 s saved; the spread is the machine's, not the order the packer chose); every shard of `dpr1`, `script` and
  `paint` on the clock with no abandoned hold, bypass or spin; the four proofs green with `--clock=virtual` on 5, 9,
  9 and 15 of their runs; the gauntlet green with M, 34 legs, 3631 s. (Superseded by the width-16 arc: `static`
  holds 8 in both runs, a row's `browsers` is one number again, and the width is every core.)
- **Stage 2, the gauntlet (A-keep-two).** After 6.2's plant rework and 30 of 30 proofs green under the clock
  each proof's leg runs under.
- **Files:** `Fizzygum/buildSystem/legs.js` (the flag per row, per option A's setting as ruled; the schedule per
  row), `run-selftests.js` (the headless tier's children take the clock from one environment variable the leg
  sets, read in `page-rails.js` `clockArg` as the default when no flag is given, so thirty proofs need no edit).
- **Where the real-clock legs run.** Virtual legs fill the cores; a real-clock leg beside them runs on a loaded
  machine, which ruling 1 exists to avoid (MEASURED in the second prototype gauntlet, option A: `finger`, in a
  first wave beside the proofs and the hold, 5 % slower than its reference; `dpr1`, mixed among virtual legs, 6 %
  slower; both green). Two ways, one gauntlet each: (a) a first PHASE — `dpr1`, `finger`, the eight rigs and the
  proofs that stay real start first, and no virtual leg starts until they have ended (one new field of a row,
  `phase`, read by `runPacked`; the self-test leg becomes two rows, one a phase). The phase lasts as long as
  `finger` (about 12 min); `dpr1`, `finger` and the rigs fill 7 of the 12 browsers for 9 of them, the real-clock
  proofs (some 1,900 s of one browser each, §1.5) most of the rest, and it keeps ruling 1 for the legs kept for
  their real timing. Longest-first already starts these legs first (once the others are virtual they are the
  longest); the phase adds only that nothing virtual starts beside them; (b) mixed, as the packer places them
  today. Rule: (a), unless (b)'s two legs stay green over the three gauntlets of A-S3 AND the owner wants them
  loaded (a loaded real-clock replay is how load-cadence faults were met by accident).
- **Proof:** A-S3 with the rail: three green gauntlets in a row; the hold 123 of 123; every proof green.
- **Done when:** the gauntlet's `total` line, three times, and the pair of numbers of step 4 of §7.0.

**6.4 — the documents.** `Fizzygum-tests/DETERMINISM.md` (§4 Step 1's lever becomes "run it with
`--clock=virtual:<P>`"; §3 gains the statement that the gauntlet's replays run on stated schedules and which
two do not), `Fizzygum-tests/CLAUDE.md` ("The clock axis", beside the finger and drive axes),
`Fizzygum/docs/architecture/lint-and-static-checks.md` (the hold-table stink), the umbrella `CLAUDE.md`.

### Unit 7 — E: shards dealt by weight (only on the owner's yes to a committed weight table)

- **Files:** `Fizzygum-tests/Automator-and-test-harness-src/AutomatorLoader.coffee` (`testsList`, `:254`),
  `Fizzygum-tests/scripts/lib/shards.js` (`shardSize`), a committed `Fizzygum-tests/tests-weights.json` and the
  verb that rewrites it from a run's log. The weights are per-test milliseconds of the clock the legs run under:
  after unit 6 a virtual run's (a test's CPU), before it a real run's. One table serves one clock; if both
  clocks are in use (unit 6's stage 1), the table holds both columns and a run reads its own.
- **Proof:** option E's; the short-shard rule's plant in `lib/suite-gate-proof.js` still fires.

### Unit 8 — M: a headless run draws nothing for a watcher (with or after unit 6)

- **Files:** `Fizzygum/src/boot/globalFunctions.coffee` (the switch, read once, beside `?intro=0`),
  `Fizzygum-tests/Automator-and-test-harness-src/ActivePointerTestSupport.coffee` (the four members return at
  once when it is off), the runners' harness URL (`run-all-headless.js:250`, `run-macro-test-headless.js:147`,
  `run-sequence-headless.js:124`, `run-paint-audit.js:94`, `heap-forensics.js:124`).
- **Proof and done:** option M's. A source change: rebuild before the run.
- **As built (2026-12-14).** The switch is `?watcher=0` beside `?intro=0` (the owner's Q5), read once into
  `window.FIZZYGUM_DRAW_WATCHER_AIDS` by the helper `bootSwitchIsOff`, which the intro switch now shares; the four
  members return at once when it is false; six scripts compose it (the five above and `who-runs.js`, which measures
  the suite's own page); the suite runner's proof's control line names the page's switch and expects `false`.
  MEASURED: the presuite with it 217 and 307 s (stage 1 without it: 218, 324 and 310 s: the machine's spread
  between runs is wider than the tenth of a clocked dpr-1 page M was measured to take, so two runs do not show it);
  the suite green on the same references in both presuites and the gauntlet; the hold 123 of 123 noticed.

### Not units

D (measured small), I (the owner's call, at any point: §6, item 8), J (declined), K and L (not recommended).

---

## 8. The instruments, and how to take each measurement again

All under `Fizzygum-tests/.scratch/verification-time/` (gitignored, so local to the machine that made them; a
fresh clone has none, and each is small enough to rewrite from its description here). Run every one from a clean
tree with a FRESH build (`fg status`), one at a time, never beside another runner.

| file | what it does | where it is used |
|---|---|---|
| `e1-suite-cpu.sh <label> [suite flags…]` | from the tests repo, runs the suite runner (`scripts/run-all-headless.js`) with those flags beside `../test-determinism-loop/sampler.js` (a 2-second sample of every test browser's CPU); prints wall, verdict, mean browsers and CPU | §1.4's table, option A's tables; logs `e1-<label>.log`, samples `e1-<label>.ndjson` |
| `e1-batch1.sh` … `e1-batch4.sh` | the sequences of `e1-suite-cpu.sh` runs behind each table; output `e1-batchN.out`. A batch runs back to back, so its later full-load runs are on a slowed machine (§1.1): batch 4 rests 90 s before the runs it calls `calib-` | as named |
| `timewarp-prelude.js` | option A's first prototype: the virtual frame clock as a page script, ridden in with `--prelude=` | every "v1" row |
| `timewarp2-prelude.js` | the second prototype: the same clock, HOLDING while the page waits for a script, an image, a file's text or a digest | every "v2" row; the prototype gauntlet |
| `timewarp-prelude-p8.js`, `-p33.js`, `-p50.js`, `-p100.js`, `-jitter.js` (and `timewarp2-prelude-p33.js`, `-p50.js`, `-p100.js`) | the clock at another frame period (the one line `var FRAME_MS = …` changed), and at a seeded irregular one | option A, "the frame period" |
| `sim.js` | fg's packer replayed on paper over a table of `[seconds, browsers]` a leg; holds the 2026-12-13 gauntlet as `Z3B` | reframe R1, §1.2's hint defect |
| `sim-options.js [D's share] [E's gain]` | each option applied to `Z3B` and packed; the plan's figures for D and E are `node sim-options.js 0.126 0.03` (the measured share and gain), the others do not depend on the arguments | every "on paper" figure of §3, and §5's table |
| `d2-selection.js [N] [--strict]` | maps the changed lines of the last N source commits to their members and counts the tests the coverage index says run them | option K |
| `script-branch-probe-prelude.js` and `d-analyse.js <log>` | the first counts each test's script branches and real milliseconds in a script-mode run (it appends `branches=` and `realMs=` to the test's `DRIVE_ACCOUNT` line); the second reads the log and writes `script-same.txt` and `test-weights.json` | options D and E |
| `clock-preload.js` | a Node preload (`NODE_OPTIONS=--require=…`, `VT_CLOCK=<clock file>`, `VT_CLOCK_HEAVY=<file for dpr-2 and WebKit runs>`, `VT_CLOCK_REAL_MARK=<flag>`): puts the clock FIRST into every page any program of the run opens, by wrapping the two browser libraries' `launch`; a run whose arguments hold the mark stays real | the prototype presuite and gauntlet (the appendix says how) |
| `gen-proto-table.js <out.js> [--mark-real=<legs>] [--selftests=one-a-file] [--split-unnoticed]` | writes a COPY of `Fizzygum/buildSystem/legs.js`: the named legs marked to stay on the real clock, the self-test leg at one browser a file (pool 6), the no-op hold as its own leg `apihold` | the prototype gauntlet |
| `proto-gauntlet.sh <label> <presuite\|gauntlet> <clock file\|none> <heavy clock file\|same> [table flags…]` | fg's own run under the preload, through fg's test rails: `FG_TEST_RAILS=1`, `FG_LEGS_TABLE=<the generated table>`, `FG_TMP=<label>-tmp` (fg's logs, verdicts and hint file go there, so nothing under `/tmp/fg-*` is touched); log `<label>-<run>.log` | option A's prototype runs |
| `clock-preload-2.js`, `gen-proto-table-2.js`, `proto-gauntlet-2.sh` | the same three, corrected and widened after the first prototype gauntlet: the mark for "this leg stays real" is `--stall-mins=5` (the runner's default, and a flag no leg's program passes itself; the first mark, `--speed=fastest`, is also what `lib/audited-suite.js` passes its runner); `PROTO_REAL_ARG=<regex>` leaves on the real clock any program whose file name or argument matches (the rigs); `PROTO_PROOFS_REAL=1` leaves the self-test leg's proofs real; `PROTO_SAMPLE=1` runs the sampler beside the run (`<label>-cpu.ndjson`) | the second prototype gauntlet |
| `hold-stats.js <dir>`, `hold-compare.js <dir A> <dir B>` | the no-op hold read from its kept replay logs (`*.suiterun.log`, one a call): replays, tests played and failed, the replays' walls, the stalls; and two runs call by call (the same tests played, the same tests failed) | §1.6; option A, proof 2 |
| `proto-table.js <label>`, `proto-timeline.js <label>` | a prototype gauntlet's legs as the plan's table (clock, browsers, seconds beside the reference run's, verdict), and when each leg started and ended | option A |
| `proto-paper.js <label>` | a prototype gauntlet's MEASURED legs packed again on paper (`sim.js`'s packer): as they were, then with option C whole, with option M, with the oracle in one `settle` leg, and without the twins and the hold (option I) | option A's second prototype gauntlet, readings 4 and 5; §6 |
| `shard-idle.js <dir of fg-<leg>.log> …` (`ONLY=<legs>`, `ROWS=1`) | for each suite leg log: when each shard ended and when the run did, and the browser-seconds the leg held for shards already ended | option E under the clock; §4, item 12 |
| `sim-release.js [<dir>]` | the packer on paper with a finished shard's browser given back at once, over the measured legs and their measured shard ends | §4, item 12 |
| `cpu-total.js <samples.ndjson> [split seconds…]` | a sampler file integrated into core-seconds (browsers, node runners, everything else), whole and by span | option A's second prototype gauntlet, reading 4; reframe R6 |
| `cpu-windows.js <samples.ndjson> [minutes]` | a sampler file read in windows: browsers alive, their CPU, the runners' CPU, the load | option A's CPU readings |
| `proofs-clock.sh <label>` | the audited gates' proofs (and two that failed in the first prototype gauntlet) with the clock in every page they open, three at a time; one line a proof; logs in `proofs-<label>/` | option A, proof 3 |
| `tee-spawn.js` (a Node preload, `TEE_SPAWN_OUT=<file>`) | keeps what every program a proof launches printed: a proof judges a planted run and keeps only the verdict | reading "also fired: CONSOLE_ERROR" as the error itself |
| `timewarp2-prelude-names.js`, `proofs-probe2.sh` | the v2 clock whose abandoned hold NAMES the waits nothing answered; the batch that plays the menu sweep's proof under it, and the storage gate's proof under v1 and under v2 | option A, proof 3's root causes |
| `timewarp2-prelude-frozen.js` | the turns variant whose hold lets FRAMES turn while the page waits, at a clock that stands still (blind spot 8's alternative hold) | unit 6.1's design question |
| `proofs-probe4.sh`, `post-pg2.sh` | the scripting-API gate's proof with the v2 clock in every page it opens; and the batch run after the second prototype gauntlet: that proof beside the storage gate's, the menu sweep's and the oracle's under the frozen-time hold (logs in `proofs-probe5/`), then the whole suite at 12 browsers under that hold | option A, proof 3; blind spot 8 |
| `clock-preload-live.js`, `liveness.sh` | the launch wrapper with one logged line for every page the clock is put into, and the four proofs of `post-pg2.sh` run through it: the direct proof that the clock was in the pages a proof opened | the standing of every "green under the clock" of option A's proof 3 |
| `timewarp2-prelude-turns.js`, `proofs-probe3.sh` | the names variant whose hold, past its 15 s wall, gives the event loop 2 s of free turns before it is abandoned; the menu sweep's proof under it | option A, proof 3: the menu sweep's root cause |
| `proto-report.js <label> <run>`, `legs-of-log.js <log> [<reference log>]` | a prototype run's legs beside the reference run's, the self-test leg's and the hold's own lines, each failed leg's last lines | option A's tables |
| `e2-selftests.sh <label> <pool>` | the `selftests` leg's program alone beside the sampler: wall, and the browsers it really holds. Written, NOT run for this plan (the leg at six files was measured inside the prototype gauntlets): it is unit 2's first step | option B, unit 2 |
| `profile-shard.js [--warp] [--no-watcher] [--dpr=N] [--groups=N]` | one shard page (group 0 of 12 by default) under V8's sampling profiler: where its CPU goes, by bucket and by function; `--no-watcher` makes the harness's four DOM-indicator members no-ops | options A and M |
| `evidence/` | copies of the logs cited: `fg-gauntlet-z3b.log` (2026-12-13 09:34, green), `fg-gauntlet-z3.log` (00:08, one leg failing), `fg-gauntlet-run-1212.log`, `fg-selftests.z3b.log`, `fg-build.log`, `fg-leg-work.json`, `fg-presuite.verdict`, and `unnoticed-z3b/` (the 123 replay logs of that gauntlet's no-op hold); from the second prototype gauntlet `unnoticed-pg2/` (the hold's 123 replay logs under the clock), `fg-apihold.pg2.log`, `fg-selftests.pg2.log` | §1; option A |

A prototype run touches no tracked file and none of `/tmp/fg-*`: `FG_TMP` sends fg's logs, verdicts and hint
file to its own directory, and `FG_LEGS_TABLE` replaces the leg table for that one process
(`Fizzygum/buildSystem/fg-commit-point.js`, the comment TEST RAILS). It does rewrite what any gauntlet
rewrites under `Fizzygum-tests/.scratch/` (the audit gates' buckets, `scripting-api-unnoticed/`,
`drive-script/`) and the self-test runner's timing hints (`fizzygum-selftest-durations.json` in the OS temp
directory; a copy from before the prototype is `evidence/fizzygum-selftest-durations.before.json`).

### 8.1 Every suite run behind the tables (2026-12-13, in the order run; each alone, each `612 pass` unless said)

`label` is the run's name in `e1-<label>.log`. "v1" and "v2" are the two clock prototypes; `pNN` is the frame
period in ms where it is not 16.67.

| label | flags after `run-all-headless.js` | wall | note |
|---|---|---|---|
| base12 | `--shards=12` | 148 s | 498 % browser CPU |
| uncap12 | `--shards=12 --chrome-args="--disable-frame-rate-limit --disable-gpu-vsync"` | 148 s | 688 % |
| base16, base20, base24 | `--shards=16`, `20`, `24` | 128, 133, 112 s | |
| warp12, warp12b | `--shards=12` + v1 | 52, 58 s | the second straight after the first |
| warp6, warp3 | `--shards=6`, `--shards=3` + v1 | 77, 152 s | |
| warp12-dpr2 | `--shards=12 --dpr=2` + v1 | 168 s | |
| warp12-webkit | `--shards=12 --browser=webkit` + v1 | 123 s | |
| warp12-finger | `--shards=12 --browser=webkit --dpr=2 --pointer=finger` + v1 | 173 s | 595 pass (17 tests are mouse-only) |
| warp12-script | `--shards=12 --drive=script` + v1 | 87 s | |
| real12-dpr2, real12-webkit | `--shards=12 --dpr=2`; `--shards=12 --browser=webkit` | 198, 153 s | real clock |
| real12-script | `--shards=12 --drive=script` + `script-branch-probe-prelude.js` | 98 s | real clock; the log options D and E read |
| warp12-p8, -p33, -p50, -p100, -jitter | `--shards=12` + v1 at that period | 87, 73, 67, 73, 82 s | back to back: walls not comparable |
| calib-a | `--shards=12` + v1, after 90 s of rest | 52 s | |
| v2-12 | `--shards=12` + v2 | 52 s | |
| calib-p33 | `--shards=12` + v1 at 33.34 ms | 63 s | third full-load run in a row |
| calib-b | `--shards=12` + v1 | 92 s | fourth in a row: the slowed machine |
| v2-12-script | `--shards=12 --drive=script` + v2 | 78 s | |
| v2p50-12-dpr2, v2p50-12-webkit | `--dpr=2`; `--browser=webkit`, each `--shards=12` + v2 at 50 ms | 147, 108 s | |
| v2-3 | `--shards=3` + v2 | 162 s | 360 % browser CPU |
| calib-c | `--shards=12` + v1, after the 3-browser run and 90 s of rest | 52 s | the machine recovered |
| real12-again | `--shards=12` | 148 s | real clock, unchanged by the day's heat |
| frozen12 | `--shards=12` + the standing-clock hold (`timewarp2-prelude-frozen.js`), after the second prototype gauntlet, its proofs and 90 s of rest | 52 s | 1185 % browser CPU |

Also: `tw-smoke` (16 tests on one page: 12 s under v1 against 27 s, 16 pass both ways), and four profiles of one
shard page (option M's table).

### 8.2 The prototype runs and the proof batches (2026-12-13, in the order run; one at a time)

| run | command (from `.scratch/verification-time/`) | when | result |
|---|---|---|---|
| prototype presuite | `./proto-gauntlet.sh ps1 presuite timewarp2-prelude.js same` | 12:09:05–12:13:15 | `PRESUITE OK`, 250 s; every page virtual |
| prototype gauntlet, first | `./proto-gauntlet.sh pg1 gauntlet timewarp2-prelude.js timewarp2-prelude-p50.js --mark-real=dpr1,finger --selftests=one-a-file --split-unnoticed` | 12:13:24–12:34:03 | stopped by hand (SIGINT, exit 130): its real-clock mark collided with `runAuditedSuite`'s own flag; four legs had ended (option A) |
| proofs under the clock | `./proofs-clock.sh p1` | 12:34–12:38 | 9 proofs, three at a time: 7 green, `menu-click-sweep` 2 of 76 failed, `storage-invariant-gate` 4 of 22 failed |
| two root causes | `./proofs-probe2.sh` | 12:38–12:40 | storage under v1 (no hold): 22 green; under v2: 4 of 22 failed; the menu sweep under the hold that names its waits: 2 of 76 failed, six script loads named |
| the hold's wall | `./proofs-probe3.sh` | 12:42–12:44 | the menu sweep under the hold that gives the event loop free turns: 76 green |
| prototype gauntlet, second | `PROTO_SAMPLE=1 PROTO_PROOFS_REAL=1 PROTO_REAL_ARG='<the ten rigs' file names>' ./proto-gauntlet-2.sh pg2 gauntlet timewarp2-prelude.js timewarp2-prelude-p50.js --warp=none --mark-real=dpr1,finger --selftests=one-a-file --split-unnoticed` | 12:45:55–13:38:27 | `GAUNTLET EXIT=0 OK`, total 3152 s (52.5 min), 33 legs PASS (a first start at 12:44:34, with the hold left on the real clock by mistake, was stopped after 67 s) |
| after it | `./post-pg2.sh` | 13:38:35–13:46:05 | the scripting-API gate's proof under the v2 clock: 51 cases green, 305 s; under the standing-clock hold: the storage gate's proof 22 green (37 s), the menu sweep's 76 green (135 s), the oracle's 4 green (11 s); then the suite at 12 browsers under that hold: 612 pass, 52 s |
| the clock proven in the page | `./liveness.sh` | 13:46:14–13:51:20 | the four proofs green again, with the clock logged in the pages each opened: the scripting-API gate's 109 pages (296 s), the storage gate's 10 (36 s), the menu sweep's 4 (132 s), the oracle's 3 (9 s) |

---

## 9. Rulings asked of the owner

1. **F, B, C** — run them as written? They keep everything and are small. C changes two visible things: the
   gauntlet gains a leg (`apihold`), and a held call's line says which test noticed it, not how many did.
2. **A — the virtual clock.** Yes or no to the spikes (unit 6.0), which change no tracked file. After them:
   stage 1 (the presuite alone goes virtual, the gauntlet untouched) and stage 2 (A-keep-two in the gauntlet),
   each a yes or a no; and whether a seeded irregular schedule with a FIXED seed may
   be a gate (the plan reads ruling 5 as allowing it: the run is deterministic and a failure replays exactly);
   and whether the legs kept on the real clock run FIRST, with the width to themselves, or mixed among the
   virtual ones (unit 6.3: the first keeps ruling 1 for them, the second is how a loaded real-clock replay met
   load-cadence faults by accident).
3. **A — the width.** Spike A-S4 measures the width this machine SUSTAINS when its legs compute all the time.
   May that width, narrower or wider than the performance cores, be the budget's for a run whose legs are
   virtual? Ruling 1 was made for pages on the real clock.
4. **G** — may browser legs start before the static gates have judged the tree, the run still failing if they
   fail?
5. **H** — the partial diagnostic as written; and, separately, `--stop-at-first-failure` for the gauntlet
   (default: no).
6. **E** — a committed table of test weights for the deal: for the presuite's benefit on the real clock, and for
   every virtual leg's under option A, where it is worth more (default: no on the real clock; asked again with
   the stage of A it serves).
7. **The cached-versus-slow oracle in `settle-script`** (option D's last paragraph): keep it in both `settle` legs
   (default), or in `settle` alone for 1.5 min (about 3 min under option A's clock, on paper, where
   the two oracle legs are the longest replays of the run).
8. **I — two cadences.** The owner's trade at any point (§6, item 8): minutes at every commit point against
   late discovery of twin-only faults.
9. **J — composed audits.** Stays declined unless the owner says otherwise; the new fact is in option J.

### 9.1 The owner's rulings (2026-12-13)

The owner took every recommendation of this section:

1. **F, B, C: yes, as written**, C's two visible changes included (the leg `apihold`; a held call's line names the
   test that noticed it).
2. **A:** the spikes, yes. Stage 1 (the presuite's three suite legs), yes once the spikes pass their decision
   rules; a spike whose rule says stop blocks it. Stage 2 (A-keep-two in the gauntlet): not yet ruled, asked
   again with the spikes' and stage 1's measurements. A seeded irregular schedule with a FIXED seed may be a gate.
   The legs kept on the real clock run FIRST, as a phase, with nothing virtual beside them (unit 6.3, way (a)).
3. **The width under A:** the width A-S4 measures, written beside `budgetWidth()` with its date, is the budget's
   for a run whose legs are virtual; real-clock legs keep ruling 1's.
4. **G: yes**, low priority.
5. **H: yes**, the partial diagnostic. `--stop-at-first-failure` for the gauntlet: **no**.
6. **E: no for now**; asked again with A's second stage.
7. **The oracle stays in both `settle` legs.**
8. **I: not now.**
9. **J stays declined.**

M (unit 8) was not asked; it is asked beside A's second stage and E.

**2026-12-14**, after A-S3's second run failed `vmtruth-script` on a heap floor the VM-truth gate's own pins filled
(the BACKLOG ledger below), the owner took the next five recommendations:

1. **The VM-truth gate holds a suspect weakly** until tier 2, which pins the ones still alive at shard end; a
   suspect freed meanwhile is cleared as garbage. Its doctrine (`world-lifetime-and-inventory.md` §6) follows.
2. **Stage 1 after** that fix and A-S3's three green gauntlets, A-S3 played again from its first.
3. **Stage 2 (A-keep-two): yes**, after stage 1. The self-test leg's children take the clock by the `--clock=` flag
   the proofs forward, not by an environment variable (`lib/page-rails.js` refuses environment rails).
4. **E: decided after stage 2**, on the heaviest shard's excess measured under it.
5. **M: yes**, with or after stage 2.

**2026-12-14, ~12:20**, A-S3's first green gauntlet on the fixed gate in hand, the owner asked whether the arc was
worth its changes and adopted the answer, which supersedes 3 to 5 above:

1. **Stage 2 (A-keep-two): declined.** On paper it saved 6 to 9 of the gauntlet's 59 to 62 minutes with the ruled
   phase, about the run-to-run spread, for lasting machinery (two self-test rows, the phase in `runPacked`, a clock
   header in twelve proofs and their plants reworked) and for most of the loaded real-clock replays that meet the
   load-cadence class (`Fizzygum-tests/DETERMINISM.md` §2 (B)). A-S3 then passed: three green gauntlets on its
   clocks, 3291, 3161 and 2924 s, against 3542 and 3707 s on the real clock.
2. **E: declined** — a committed weight table that drifts as tests change, for a few minutes.
3. **Stage 1 lands only on its measured saving**: a fresh real-clock `fg presuite` against the mean of three with
   stage 1, at least 120 s; below that it is not landed.
4. **M rides stage 1** if stage 1 lands, measured as its own pair; declined if not (it pays only on the clock).
5. **What stays:** F, C, H and the VM-truth gate's weak hold, and the clock and its rail (6.1, 6.2) as an opt-in
   lever (`--clock=virtual:<P>` decides which events share a frame: §4 Step 1 of DETERMINISM.md). B stays as built.

**2026-12-14, ~14:30**, given stage 1's measurements (as written it turned the presuite red; with the `static` leg
counted at the 8 node processes it runs, 418 → 286 s over three runs) and the recommendation, the owner: "go ahead
with your recommendation". **Stage 1 lands with the `static` leg counted in the presuite only** (a `browsers` per run
in `legs.js`; the gauntlet's stays 0), **and M rides it.**

**2026-12-16**, the owner ruled the cadence: I's trade, taken between the two runs instead of inside the gauntlet.
What was put to the owner is the record of the long runs from 2026-11-25 to 2026-12-15, counted from the sessions'
verdict lines: 120 gauntlets completed, about 100 hours, 78 % of the long runs' time, about six per active day. Of
the 18 red ones, 10 were load or tooling (`passed-alone`, `selftests`, `static`, `apihold`), 2 a `dpr1` failure a
presuite sees, and 6 only the gauntlet saw: `refs` twice, `serialization`, `settle`, `revisits`, `capstone`. Three
of those six were read (both `refs`: the docs ratchet, an open BACKLOG item too long and a narrating phrase;
`serialization`: a `CHECK_MISMATCH` on key order); the rest are classified by leg name and tag only.

1. **A unit of work (a commit) closes on `fg presuite`; `fg gauntlet`, its 34 legs unchanged, closes an arc and
   precedes every push.** Never one gauntlet per unit.
2. **The presuite holds the eight one-browser legs too**: `apps`, `parts`, `menusweep`, `pinsweep`, `graph`, `refs`,
   `census`, `serialization` (`in: ['presuite', 'gauntlet']` in `legs.js`). Of `refs` it runs the docs ratchet alone;
   the references' pixel check, minutes of one core, stays the gauntlet's (a step's `in`).

What a unit's close does not see until the arc's gauntlet: the real clock's cadence, dpr 2 past the `fracplane`
rider, WebKit, the finger, the seven audits past paint's, the script twins past dpr 1, the scripting API's hold, the
headless self-tests, the references' pixels. A fault first met there is placed by the failing leg run alone on each
candidate commit; a unit whose risk lies in one of those legs runs that leg alone at its close.

MEASURED on 2026-12-16 (618 tests, the machine of §1.1, each run alone), the presuite's total, old table against
new, in pairs taken in the same state of the machine: 184 s against 225 s (the machine rested), 242 s against 280 s
(each started within 20 s of the run before it). The rigs cost about 40 s: with every place of the budget busy the
`static` leg takes 107–133 s against 77–104 s, and the presuite's second and third suite legs start when it ends.
With `refs` whole the new table took 239 s and 262 s. The same table differs by 55–58 s between a rested machine
and one that has just run: no single run is a measure of a change of this size.

---

## 10. References

**The runs and the budget**
- `Fizzygum/fg` — the wrapper's verbs; bare, it prints its usage.
- `Fizzygum/buildSystem/fg-commit-point.js` — `fgBuild`, `runLeg`, `budgetWidth`, `shareOf`, `runPacked`,
  `collectAndRetry`, `presuite`, `gauntlet`; the comments THE BUDGET, THE WIDTH, THE SHARE, TEST RAILS.
- `Fizzygum/buildSystem/legs.js` — the leg table and its rules; `Fizzygum/buildSystem/legs-selftest.js`;
  `Fizzygum/buildSystem/fg-gauntlet-selftest-headless.js`.
- `Fizzygum/buildSystem/run-build.js`, `run-gates.js`, `gates.js`, `run-selftests.js` — the build, its gates,
  the self-test runner (both tiers).
- `Fizzygum/buildSystem/lib/machine-hogs.js` — the CPU hogs the PRE-FLIGHT names.

**The suite and its rails**
- `Fizzygum-tests/scripts/run-all-headless.js` — the suite runner; `lib/shards.js` (`probeTests`, `shardSize`);
  `lib/headless-driver.js` (both engines' pages, every bounded wait); `lib/page-rails.js` (`--prelude=`);
  `lib/suite-summary.js`; `lib/audited-suite.js` (the audited gates' shared run).
- `Fizzygum-tests/scripts/scripting-api-gate.js` — the scripting-API gate and its no-op hold.
- `Fizzygum-tests/scripts/lib/gate-bite-proof.js`, `Fizzygum/buildSystem/lib/prove-rules.js`,
  `Fizzygum/buildSystem/lib/gate-rules.js` — how a rule is planted and judged.
- `Fizzygum-tests/Automator-and-test-harness-src/AutomatorLoader.coffee`, `AutomatorPlayer.coffee` — the deal of
  tests to shards, a test's start, the harness's own timers.
- `Fizzygum/src/macros/MacroToolkit.coffee`, `Macro.coffee`, `Fizzygum/src/macros/CLAUDE.md` — a macro's waits,
  the speed levels, drive mode.
- `Fizzygum/src/WorldWdgt.coffee` (`_updateTimeReferences`, `doOneCycle`), `Fizzygum/src/boot/globalFunctions.coffee`
  (`animloop`) — the world's one clock and its frame pump.

**The doctrine**
- `Fizzygum-tests/DETERMINISM.md` — the contract (§1), the cadence rule and case law (§3), the playbook and its
  virtual-clock lever (§4).
- `Fizzygum/docs/architecture/lint-and-static-checks.md` — every gate, what each cannot see, §3 "every rule is
  proven to bite", §3b the classes of finding.
- `Fizzygum/docs/architecture/world-lifetime-and-inventory.md` §6 — the object-lifetime gate.
- The three `CLAUDE.md` files.

**The earlier work on run time** (local, gitignored)
- `Fizzygum-tests/.scratch/test-determinism-loop/LEDGER.md` — "test runs fit the machine", 2026-12-08/09: the
  budget, the width trial, Q2 and Q4 and the owner's answers.

**This plan's instruments:** §8.

---

## 11. Start prompt (paste into a fresh session)

```
You are executing a plan in the Fizzygum workspace at /Users/davidedellacasa/code/Fizzygum-all.
You have no prior context. Everything you need is in one file:

  /Users/davidedellacasa/code/Fizzygum-all/Fizzygum/docs/plans/verification-time-plan.md

Read it whole before anything else, then the three CLAUDE.md files it names (the umbrella's, Fizzygum/,
Fizzygum-tests/). Its §0.5 is the protocol that binds every step; its §7 is the list of units; its §9 is the
list of rulings the owner has to give.

Then:

1. Run /Users/davidedellacasa/code/Fizzygum-all/fg status. All three repos must be clean (the plan file itself
   may be the one untracked file in Fizzygum, if I have not committed it yet), no verdict RUNNING, no leftover
   browsers, no CPU hog named. If not, stop and say what you found.
2. Tell me which rulings of §9 you still need, in one short list, and wait for my answers. Do not start a unit
   whose ruling is open. Units 1, 2 and 3 (options F, B, C) need only ruling 1.
3. Execute the units I have ruled for, in the plan's order, one at a time. For each: do the unit's steps; run
   its own self-tests; iterate with `fg presuite`; close with a full `fg gauntlet` launched in the background
   and redirected to a log (never piped through tail or grep), and wait for the completion notice. Record the
   gauntlet's total and the changed legs' seconds beside the same numbers from before the unit.
4. Hold every unit to §2 of the plan: a planted fault the present run catches must still be caught, by the same
   rule. Run the proof the unit names. A green gauntlet alone is not that proof.
5. Never commit or push on your own. When a unit is green, show me a summary and the commit message (one commit
   per repo touched, written with `git commit -F <file>`), and wait.
6. Unit 6 (the virtual frame clock) begins with spikes that change no tracked file. Run them, report each
   spike's measurement against its decision rule, and wait for my ruling before unit 6.1. Its legs change in two
   stages (the presuite first, the gauntlet second); each stage needs my yes, and the second needs every
   bite-proof green under the clock its leg runs under.
7. Stop and report when a spike's rule says so, when a second fix shape has been falsified, or when a step would
   lower what a leg verifies in a way the plan does not name.

Line numbers in the plan were true at Fizzygum e8b9237d and Fizzygum-tests 9e148435ac; grep the function name
before trusting one. The plan's probes live under Fizzygum-tests/.scratch/verification-time/ (gitignored): if
that directory is absent, §8 says what each probe did, closely enough to write it again.
```

---

## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)

The closed items this plan owned, moved VERBATIM from `docs/BACKLOG.md` as each closed, ticked, with what closed it
after the item.

- [x] ⛔ §9: the owner's rulings — F, B, C as written; A's spikes and its two stages; the budget's width under A; G; H; E's weight table; the oracle in `settle-script`; I; J stays declined — CLOSED 2026-12-13: the owner took every recommendation (§9.1); A's second stage, E and M are asked again after A's spikes.
- [x] F (unit 1): the presuite and the gauntlet share one leg-hint file, so a gauntlet after a presuite can sort `script` low and lose up to 9 min (560 s measured); five lines
  CLOSED by unit 1 (2026-12-13): `runPacked` keys the hint `<run>:<leg>`; a case in `fg-gauntlet-selftest-headless.js`
  (a presuite between two gauntlets moves nothing) and the budget case in `legs-selftest.js` each fail against the
  old key; the gauntlet after a presuite started `script` at 0 s (32 of 32 legs, 3887 s).
- The BACKLOG section's note, moved here when the section left the index with no open item (2026-12-13):
  AUTHORED and RULED 2026-12-13 (§9.1), executing: options A–M to cut the gauntlet's hour and the presuite's 7.5 min, each held to "a planted fault the present run catches is still caught"; units in §7.
- [x] ⛔ **The VM-truth gate's heap floor counts the garbage its own tier 1 pins** — on the virtual clock under load `vmtruth-script` failed HEAP_FLOOR for it (A-S3); hold a suspect weakly until tier 2, or keep both vmtruth legs real: the owner's call, before stage 1.
  CLOSED by the second loop's V1 (2026-12-14): tier 1 keeps a suspect weakly, tier 2 collects once more at shard end
  and pins only the ones still alive (one freed meanwhile is CLEARED, cleared as garbage), so the floor no longer
  reads the gate's own hold. Measured beside nine load pages on the clock: three 204-test pages that raised 10, 10
  and 60 suspects (worlds among them) held none at the end and grew 28.1, 24.7 and 33.0 MB, inside the band of
  pages that raised none (24.7–34.8); before, a page pinning one world grew 37.1, 9.3 of it the pin. The cause, as
  found: the gate pinned every suspect for the run, and under the clock and load the stackless collection leaves
  garbage on most pages (up to 849 a page; ~470 snapshotted at their sweep, every one unretained).
- Noted, not queued (2026-12-14, A-S3): a page on the virtual clock turns empty frames as fast as it can (~300k a
  second) once its tests end, until its runner closes it; no verdict reads frames, so it is only a core a finished
  page burns while the runner reads its results (for VM-truth, while tier 2 parses its snapshot).
- [x] ⛔ **Stage 1, the presuite on the virtual clock, is green only with the `static` leg counted at the 8 files it runs** — 418 → 286 s (three runs); the count reverses G's `browsers: 0`, and a presuite-only one needs a count per run in `legs.js`: owner: land it so, or not; M rides it.
  CLOSED by stage 1 with the count (2026-12-14, the owner's ruling of ~14:30, §9.1): the `static` row's `browsers` is
  `{ presuite: 8, gauntlet: 0 }`; the presuite green three times on the clock, 418 → 284 s; the gauntlet green with
  M, 3631 s (unit 6.3's as-built note has the cause and the numbers).

- [x] **A failed leg's run-alone check overwrites the failed run's per-test logs** — an audited gate's alone replay reuses its audit dir, so the failed run's buckets are lost to diagnosis (it cost A-S3 its failed vmtruth-script run); medium: evidence.
  CLOSED 2026-12-14: a program a leg runs names each path it writes outside its log by one line, `<program>: writes
  <path>` (`Fizzygum-tests/scripts/lib/audited-suite.js` `runAuditedSuite`: the audit dir and the suite log, so the
  seven audited gates, their script twins and the scripting-API gate's play; the hold, `scripting-api-gate.js`: its
  replay logs), and fg moves each to `/tmp/fg-<leg>.parallel-fail.kept/` before the leg runs alone
  (`fg-commit-point.js` `keepWhatItWrote`; only a path inside the tests repo's `.scratch/` moves), the verdict line
  naming it. Proven by `audited-suite-selftest.js` (the two lines come first) and `fg-gauntlet-selftest-headless.js`
  (kept for FAIL(passed-alone) and FAIL, the alone run's in its place, a path outside `.scratch/` never moved), each
  seen failing on its plant.
- The BACKLOG section's note, moved here when the section left the index with no open item (2026-12-14):
  options A–M to cut the gauntlet's hour, each held to "a planted fault the present run catches is still caught" (units 1–5, A's clock and rail, the VM-truth gate's weak hold, and stage 1 with M landed; stage 2 and E declined 2026-12-14)

---

## Appendix — the prototype clock, verbatim (`timewarp2-prelude.js`, the "v2" of option A's tables)

The draft of unit 6.1's page script, kept here so a tree without `.scratch/verification-time/` can rewrite it.
It is a PROTOTYPE: it has no period schedule (one constant), no bypass count, and its hold table is the four
real waits the page makes today. To change the frame period, change the one line `var FRAME_MS = …`.

```js
// timewarp-prelude.js — PROTOTYPE (verification-time plan, option "virtual frame clock"): the page's clock and its
// frame pump made virtual. Every frame is exactly FRAME_MS of page time, and the next frame starts as soon as the
// page is free (a MessageChannel task), not at the display's next 60 Hz tick: a test's waits (frames, a click's 100 ms
// hold, a numeric `yield N`, a tooltip's timer) cost the CPU they need and no wall-clock beyond it.
// What is virtual: Date.now / new Date() / performance.now, requestAnimationFrame, setTimeout / setInterval.
// What stays real: script and image loads, a digest, the devtools protocol, everything outside the page — and the
// clock HOLDS while the page waits for one of those (v2): no frame passes and no timer comes due between asking for a
// script, an image, a file's text or a digest and its answer, so page time never races real time. A hold older than
// HOLD_MAX_REAL_MS of real time is abandoned aloud (VIRTUAL_CLOCK_HOLD_ABANDONED, a console error).
(function () {
  if (window.__TIMEWARP__) return;
  var FRAME_MS = 1000 / 60;
  var RealDate = Date;
  var realSetTimeout = window.setTimeout.bind(window);
  var epoch = RealDate.now();
  var vms = 0;                                  // virtual milliseconds since the page began
  var vnow = function () { return epoch + Math.floor(vms); };
  var vperf = function () { return vms; };
  window.__TIMEWARP__ = { frames: 0, realStart: epoch, RealDate: RealDate, realSetTimeout: realSetTimeout };

  // ---- the hold: what the page waits for that is REAL ----
  var HOLD_MAX_REAL_MS = 15000, pendingReal = 0, holdSince = 0, backstopArmed = false;
  window.__TIMEWARP__.holds = 0;
  function holdBegin() { if (pendingReal++ === 0) holdSince = RealDate.now(); window.__TIMEWARP__.holds++; }
  function holdEnd() { if (pendingReal > 0) pendingReal--; schedule(); }
  function settlesOn(target, events) {
    var done = function () { for (var i = 0; i < events.length; i++) target.removeEventListener(events[i], done); holdEnd(); };
    for (var i = 0; i < events.length; i++) target.addEventListener(events[i], done);
  }
  ['appendChild', 'insertBefore'].forEach(function (name) {
    var orig = Node.prototype[name];
    Node.prototype[name] = function (node) {
      if (node && node.tagName === 'SCRIPT' && node.src && !node.__twHeld) { node.__twHeld = true; holdBegin(); settlesOn(node, ['load', 'error']); }
      return orig.apply(this, arguments);
    };
  });
  try {
    var srcDesc = Object.getOwnPropertyDescriptor(HTMLImageElement.prototype, 'src');
    Object.defineProperty(HTMLImageElement.prototype, 'src', { configurable: true, enumerable: srcDesc.enumerable, get: srcDesc.get,
      set: function (v) { if (v && !this.__twHeld) { this.__twHeld = true; var self = this; holdBegin(); settlesOn(this, ['load', 'error']); this.addEventListener('load', function () { self.__twHeld = false; }); this.addEventListener('error', function () { self.__twHeld = false; }); } srcDesc.set.call(this, v); } });
  } catch (e) { /* no image element: nothing to hold for */ }
  try {
    var realDigest = crypto.subtle.digest.bind(crypto.subtle);
    crypto.subtle.digest = function () { holdBegin(); var p = realDigest.apply(null, arguments); p.then(holdEnd, holdEnd); return p; };
  } catch (e) { /* no WebCrypto here */ }
  try {
    ['readAsText', 'readAsDataURL', 'readAsArrayBuffer'].forEach(function (name) {
      var orig = FileReader.prototype[name];
      FileReader.prototype[name] = function () { holdBegin(); settlesOn(this, ['loadend']); return orig.apply(this, arguments); };
    });
  } catch (e) { /* no FileReader */ }

  window.Date = new Proxy(RealDate, {
    construct: function (target, args) { return args.length ? new target(...args) : new target(vnow()); },
    apply: function (target) { return new target(vnow()).toString(); },
    get: function (target, prop) { return prop === 'now' ? vnow : Reflect.get(target, prop); },
  });
  try { performance.now = vperf; } catch (e) { /* read-only: left real */ }

  var rafQueue = [], rafId = 0;
  var timers = new Map(), timerId = 1e6;
  window.requestAnimationFrame = function (fn) { rafQueue.push({ id: ++rafId, fn: fn }); schedule(); return rafId; };
  window.cancelAnimationFrame = function (id) { rafQueue = rafQueue.filter(function (r) { return r.id !== id; }); };
  window.setTimeout = function (fn, ms) {
    var args = Array.prototype.slice.call(arguments, 2), id = ++timerId;
    timers.set(id, { due: vms + Math.max(0, Number(ms) || 0), fn: fn, args: args, every: 0 });
    schedule();
    return id;
  };
  window.setInterval = function (fn, ms) {
    var args = Array.prototype.slice.call(arguments, 2), id = ++timerId, every = Math.max(1, Number(ms) || 0);
    timers.set(id, { due: vms + every, fn: fn, args: args, every: every });
    schedule();
    return id;
  };
  window.clearTimeout = window.clearInterval = function (id) { timers.delete(id); };

  var chan = new MessageChannel(), scheduled = false;
  function schedule() { if (!scheduled) { scheduled = true; chan.port2.postMessage(0); } }
  function runDue() {
    var due = [];
    timers.forEach(function (t, id) { if (t.due <= vms) due.push([id, t]); });
    due.sort(function (x, y) { return x[1].due - y[1].due || x[0] - y[0]; });
    for (var i = 0; i < due.length; i++) {
      var id = due[i][0], t = due[i][1];
      if (!timers.has(id)) continue;
      if (t.every) t.due += t.every; else timers.delete(id);
      try { (typeof t.fn === 'function' ? t.fn : new Function(String(t.fn))).apply(window, t.args); } catch (e) { realSetTimeout(function () { throw e; }, 0); }
    }
    return due.length;
  }
  chan.port1.onmessage = function () {
    scheduled = false;
    // a turn is ONE of: the timers due now (no time passes); a FRAME (the clock moves FRAME_MS, the timers that
    // came due run, then the frame's callbacks); with no frame asked for, a jump to the next timer.
    if (!runDue()) {
      if (pendingReal > 0) {
        if (RealDate.now() - holdSince <= HOLD_MAX_REAL_MS) {
          if (!backstopArmed) { backstopArmed = true; realSetTimeout(function () { backstopArmed = false; schedule(); }, HOLD_MAX_REAL_MS + 100); }
          return;                       // held: the answer's arrival schedules the next turn
        }
        console.error('VIRTUAL_CLOCK_HOLD_ABANDONED after ' + HOLD_MAX_REAL_MS + ' ms of real time: ' + pendingReal + ' real wait(s) never answered');
        pendingReal = 0;
      }
      if (rafQueue.length) {
        vms += FRAME_MS;
        window.__TIMEWARP__.frames++;
        runDue();
        var frame = rafQueue; rafQueue = [];
        for (var j = 0; j < frame.length; j++) {
          try { frame[j].fn(vms); } catch (e2) { realSetTimeout(function () { throw e2; }, 0); }
        }
      } else if (timers.size) {
        var next = Infinity;
        timers.forEach(function (t) { if (t.due < next) next = t.due; });
        vms = Math.max(vms, next);
        runDue();
      }
    }
    if (rafQueue.length || timers.size) schedule();
  };
})();
```

The prototype gauntlet put this script into every page with a 50-line Node preload
(`.scratch/verification-time/clock-preload.js`, loaded through `NODE_OPTIONS=--require=…`): it wraps
`require('puppeteer').launch` and `require('playwright').<engine>.launch` so that each page a launched browser
makes gets the script as its FIRST document-start script (`page.evaluateOnNewDocument` for Puppeteer,
`context.addInitScript` for Playwright), ahead of a plant and of an audit prelude. A run whose arguments hold a
mark is left on the real clock (`--stall-mins=5`, the runner's default spelled out, in `clock-preload-2.js`; the
first prototype's mark, `--speed=fastest`, is also what `lib/audited-suite.js` passes its own runner, so that run
left every audited leg real and was stopped); a program whose file name matches a pattern is left real too (the
rigs), and so is everything the self-test runner starts when asked; a run with `--dpr=2` or `--browser=webkit`
takes a second clock file (the 50 ms one). That is a measuring device, not the design: the
design is unit 6.2's rail.


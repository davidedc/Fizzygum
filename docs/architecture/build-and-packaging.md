# Fizzygum build & packaging — reference

**What this is.** The durable, living reference for how a Fizzygum artifact is *assembled and selected*: the PARTITION
(what the shipped code is divided into), the PROFILES (which artifact you are building), what each profile
DERIVES rather than declares, and where every rule is implemented. Written to be picked up **cold**.

**What this is NOT.** It is not the *why* of the four arcs that produced this shape — that history, with its
falsified premises and its measurements, lives in `docs/archive/build-arc-{1,2,3,4}-*.md` and
`docs/archive/build-arc-5-packaging-profiles-plan.md`. It is not the build-time *checking* system either: for the gates
`build_it_please.sh` runs, see **`docs/architecture/lint-and-static-checks.md`**.

**Visual companions** (`docs/explainers/`, for a reader with light context): `build-and-packaging.html` walks through
this document; **`boot-and-lazy-parts.html` covers the RUNTIME half** — the boot sequence, the two boot paths, when the
reflective layer arrives, and how `PartsRegistry` brings a lazy part in behind a running world. §2 and §5 below are the
authoritative statements of what that page illustrates.

> **Orientation.** Fizzygum has no module system. Every class is a global, shipped as escaped TEXT and compiled
> **in the browser** at boot; only `src/boot/*` is compiled to JS at build time. That single fact is why "packaging"
> here is unusual: what an artifact ships is not a dependency graph's closure, it is a set of *named slices of source
> text*, plus which pages exist, plus whether the classes arrive as text-to-compile or as a pre-compiled image.

---

## 1. The two files that decide everything

| File | Answers | Read by |
|---|---|---|
| `buildSystem/parts.json` | what the parts ARE, and what each one OWNS | `buildSystem/lib/profile.js` (and through it, everything) |
| `buildSystem/profiles/<name>.json` | which of them ship, in what FORM, behind which PAGES | `buildSystem/lib/profile.js` |

The split is worth keeping straight, because it is the one distinction that makes the rest simple:
**`parts.json` is the partition; a profile is a flavour.** A part does not know which artifacts contain it, and a
profile does not know what a part is made of.

`buildSystem/lib/profile.js` is the ONE reader of both. It resolves a profile, validates it, and derives the rest.
Every consumer requires it, and none of them re-implements any of its rules:

- `buildSystem/build.js` (`Profile.selectsPart`, `loadParts`, `ENTRY_PAGES`);
- the build's sequencing, `buildSystem/run-build.js`, and `build_and_smoke.sh`'s, `buildSystem/run-build-and-smoke.js`,
  and `fg`'s suite tiers (does the profile ship the harness page?), all through one question, `profileForBuild`: the
  profile and the boot pieces and scripts its parts ship, their declarations checked first;
- it also owns `--profile` PARSING, so no caller has its own copy of that either.

---

## 2. A part

A named slice that comes and goes as a unit. Every directory that ships belongs to exactly one part, and a `.coffee`
file under `src/` that no part claims is a **build failure** (`buildSystem/check-shippable-coverage.js`).

A part can own four kinds of thing, and **all four appear or vanish together with it** — that is the whole mechanism
by which a flavour stops shipping something:

| Field | Owns |
|---|---|
| `dirs` | the `*.coffee` sources (not recursive: list each directory) |
| `assets` | files copied into the tree, as `[source, destination-dir]` pairs |
| `vendor` | payloads assembled from vendored pieces, as `{out, concat:[…]}` |
| `bootPrelude` | `src/boot/*.coffee` pieces concatenated, in order, into the boot bundle — core's own (the SourceVault first, then `globalFunctions` and the built-in prototype extensions) ahead of any other part's |
| `bootScripts` | `src/boot/*.coffee` files compiled one by one to `js/src/<name>-min.js`, which boot fetches by name |

Boot's order is data here, never a list in the build script: the bundle is its generated head (the build flags, the
parts manifest), then core's `bootPrelude` (boot itself), then every other shipping part's in partition order, then the
build stamp. Every `src/boot` file is declared by exactly one part, and `build.js --list-boot` is the ONE listing of
them — each as `<file>\t<part>\t<prelude|script>`, read through `buildSystem/lib/boot-pieces.js`: the coverage gate
holds `src/boot` to its files as it holds the rest of the tree to the `dirs` — and boot's by-name fetches to its
scripts (a `js/src/<name>-min.js` in a boot file's code must be a boot script of that file's own part, and every boot
script must be fetched so: `BOOT_FETCH_UNDECLARED` / `BOOT_SCRIPT_UNFETCHED`), so a rename on either side is a build
failure, not a 404 at every boot — the syntax gate takes the helper globals from core's, the part-edges gate puts
each file in its own part, and `what-pins-core.js` roots its walk in core's and every shipped part's bundle pieces. A
piece not under `src/boot/`, missing, or declared twice, and a boot script sharing another's name or not a `.coffee`
file, fail the build at its first step.

Plus two properties that are **not** the same question:

- `eager` (default true) — TIMING: at boot, or on demand? A lazy part is fetched by `PartsRegistry` when something
  launches it, and its source text arrives *with it*.

**A part's absence must be a NO-OP at every call site**, through the class-existence guard idiom (`if DemoMenus?`,
`world.pinouts?.reset()`), and guarded where the class is NAMED rather than at the callers.
`buildSystem/check-part-edges.js` fails the build on an unguarded core reference to a part-owned class —
and to a MEMBER a part installs onto a class it does not own (the harness's `*TestSupport.installOnto
<CoreClass>`), where an existence test on the member itself (`@m?()`) is a guard too.
⚠ A *lazy* part is different: its entry point must await its part, because a guard answers "is it here?" and a
lazy part needs "get it here". `world.parts.whenAllLoaded ["thePart"], ->` is the await `check-part-edges.js` reads
as the guard, for every line indented under it, so the class is named bare there; a closure built above the await
and called from inside it reads as unguarded (the gate reads one line at a time).

A part's `dirs` may span both repos. `harness` owns the tests repo's harness sources AND `src/macros`:
the macro engine and toolkit are started only by the harness (`AutomatorPlayer._startTheTestsMacro`) and
reach back into it at every assertion and screenshot (`world.automator.player`, harness-installed
members), so the two are ONE shipping unit — as two parts, a build could ship either without the
other, kept honest only by a guard at every crossing, and the field reaches no gate can follow. The
directory stays in `src/`, beside the product's public methods the macros drive.

**PART→PART DEPENDENCIES: `requires`.** A part may name another part's classes, and `parts.json`'s
`requires: [...]` is where that is stated. One declaration, two readers:

- **Inclusion** — `lib/profile.js` fails a profile that ships a part without what it requires. This is
  the both-or-neither rule — one that lived in prose until prose failed: `lean` once carried desktop
  icons whose click could only reject, because nothing checked the parts behind them shipped too.
  ⚠ Most such pairings are now stated per-CLASS instead, in `requiredParts`, and checked against the
  profile by the same pass (§8). That is deliberate: `requires` is the wrong tool for a door, because
  its second meaning below would drag the app in behind the door instead of behind the click.
- **Ordering** — for a LAZY part, `PartsRegistry.ensureLoaded` loads its requirements **fully first**,
  before ingesting its own batches. ⛔ **This is the only thing that makes cross-part inheritance
  safe.** A door naming several parts (`whenAllLoaded ["maps", "plots"]`) is enough for a *reference*
  but never for a base class: `ensureAllLoaded` is a `Promise.all`, so they arrive concurrently with
  nothing ordering them, and `class X extends Y` across that boundary is a race rather than a
  catchable error. Inside one part `findLoadOrder` orders; between parts, only `requires` does.

⚠⚠ **`requires` MEANS TWO THINGS AND ONLY ONE OF THEM SURVIVES AN EAGER OWNER.** It always promises
the other part SHIPS. It promises the classes have ARRIVED only when the owner is **lazy** — there
`PartsRegistry` brings the requirements fully in before ingesting the part. An **eager** owner is
running from the first frame, so a **lazy** requirement may not be here yet and that site still needs
a guard or an await where it stands. (eager→**eager** is fine: both are in the artifact from frame
one, so shipping-together is the whole of what could go wrong.) `check-part-edges.js` implements exactly this, and its scope is
every source present at boot (core **and** every eager part), not core alone.
⚠ The subtlety the gate has to get right: `declaredRequires` is tested *before* the inheritance check,
so if it hands every owner its full list, an eager part declaring `requires` on a lazy one can both
reference and `extends` its classes with the build staying green. Found while adding the
`app-kit` edges, and fixed there. **Both directions are proven rather than argued** — planting an
unguarded `new SpeechBubbleWdgt` and an inheritance edge onto `app-kit` code (the proof's was a mixin
augmentation) in `dev-tools` reported `0 / 0` before and fails with a named site after. ⚠ Cycles are rejected by the build: a cycle has no
valid ingest order. And an entry must EARN its place: `check-part-edges.js` fails a `requires` entry
when no source of the requiring part names, in code, a class the required part owns — an unused entry
still orders a fetch, and the reason written beside it no longer holds.

⚠ **A per-site await is the finer instrument, and `requires` is the one that reaches where an await
cannot.** Prefer the await when the reference sits somewhere with a seam: `demos` names `plots` from
six menu actions, each of which awaits, so opening a demo menu does not drag the charting part in.
But `demos` declares `requires: ["dev-icons", "patch-programming-experimental", "authoring", "maps",
"examples-icons", "app-kit"]`, and only the first two are a bare inclusion statement — both are
EAGER, so shipping-together is the whole of what could go wrong. The lazy four are FORCED rather
than chosen: 14 widgets in `src/demos-icons` reach their appearance through `createAppearance`, whose
value `CreatorButtonWdgt`'s constructor consumes synchronously (the no-async-seam rule below), and
`CFDegreesConverterIconAppearance` `extends` a class in `examples-icons`, which no await can order at
all. At a site with no seam there is nothing to await *in*, so ordering the load is the only
mechanism left. The rule that falls out: **a per-site await where a seam exists; `requires` where one
does not, or where a base class crosses the boundary.** Deciding it by taste instead is how a door
ends up awaiting a part it cannot wait for.

⭐ **A SHARED BASE LAYER IS ITSELF A PART — `app-kit` — and it is the configuration `requires` was
built for.** Ten classes are not any app's: the app protocol `WindowedApp`, the
toolbar and the creator (`ToolbarWdgt`, `CreatorButtonWdgt`, the base
`CreatorWdgt` it shares with `GlassBoxTopWdgt`, and `ProductCatalog`, the one reader of the product tables),
the toolbar's overflow chevron (`OverflowChevronButtonWdgt` and its appearance), the tool-panel grid a toolbar lays its buttons out in (`ToolPanelWdgt`
and its `GlassBoxTopWdgt` template header), and `SpeechBubbleWdgt`. **Nine** parts DERIVE from them
across 25 inheritance edges, and eleven declare `requires` (`demos` and `dev-tools` merely
reference). They sat in `core` for two arcs, and the reason is worth keeping because it is a
*reasoning* failure rather than an oversight:

- **Nothing at boot reaches them.** `fg whatpins` reported exactly these, every run.
- **They were priced against the wrong home.** The analyser names the part that mentions a class most
  — `authoring` — and against *that* home every one of them is a bad trade: `plots` and `maps` would
  each declare `requires: ["authoring"]`, so opening a chart or a map would first fetch and compile
  225.5 KB of Makers it does not use. That produced the standing verdict "movable, but none are free".
- **The classes are a LAYER, not a leftover.** 25 edges from 9 parts is the definition of a shared
  base, and a shared base with no part of its own is a partition missing a piece. `authoring` is not
  their owner; it is the largest thing built *on* them.

⇒ the home is a part of their own that every consumer `requires`, and the toll falls from 225.5 KB to
23.3 KB of material each consumer is literally compiled against. ⚠⚠ **The generalisation, because it
is the one that keeps being got wrong: "who names it most" is not "who owns it".** When several
parts derive from a group of classes, asking which existing part should absorb them has no good
answer by construction — every answer makes the others pay for a part they do not use. Invent the
part. Two consequences follow that a reader should not have to rediscover: a base class can only
cross a part boundary under `requires` (a `class X extends Y` line has no seam to await *in*, so
there is no per-site alternative to weigh), and an **eager** part therefore cannot participate at
all — which is what still holds `CanvasWdgt` and `PatchNodeWdgt` in core (§5).

A place that awaits a lazy part before it names the part's classes is a **door**, the word's one meaning
([`words.md`](words.md)).

⚠⚠ **An awaiting entry point must keep its already-loaded path SYNCHRONOUS**, which is why there is
ONE idiom and every door uses it: `world.parts.whenAllLoaded ["maps", "plots"], => super()`.
`whenAllLoaded` runs its callback **inline** when the parts are already in, and only falls back to a
promise otherwise. On every build the SystemTest suite runs, the parts are eager and long since
present, so going through `.then` regardless would defer the launch by a microtask, which moves the
effect a whole world CYCLE later — and the suite measures cycles. (Same rule, same reason, as the
reflective layer's `reflectiveLayerIsLoaded()` fast path in §5.) It is one method rather than a
conditional copied into each door because one rule in two places is how arc 4 produced four bugs of
one shape.

⭐ **A caller that knows the CLASSES it needs, not their part, asks `world.parts.whenAvailable [classNames],
thenDo`** — a scripting-API call, also for a class name that is DATA (an app's, `launchApp`): it loads
whatever parts own the classes (`partsNeededFor`), runs `thenDo` with the classes, in the order named,
INLINE where they are in (it rides `whenAllLoaded`), and answers a promise of what `thenDo` answers — the
classes where none is given. A name this build can never provide (`canEverProvideClass`) is refused by an
answer rejected with a `Refusal` naming it, nothing run, and a throw inside `thenDo` (`launchApp`'s refusal of a
class that is no app) is the answer's rejection too, never a throw out of the call. Code that names a part's classes BARE stays on `whenAllLoaded`
with the part's name: `check-part-edges.js` reads that await as their guard, and a class name that is a
string is nothing it can read.

⚠ **Two different questions, two different methods.** `isAvailable` asks "did this artifact ship this
part at all" — a `lean` build did not ship the inspectors, and there is genuinely nothing to open. A
name read out of a FILE reaches it too (the package a file's record names, the package a class a file defines is
made in), so it answers only a part its map holds as its OWN: `constructor`, `toString` and `__proto__` are names
every plain object answers from `Object.prototype`, and no part. `_isLoaded` (private; `whenAllLoaded` is its only caller) asks "is it here YET". A class-existence
test answers NEITHER for a lazy part: an undefined class means both at once, and they want opposite
responses. That is why each of core's three doors into `meta-tools` — `Widget.spawnInspector` (the
inspector), `MenusHelper.openCodeBrowserAt` (the code browser, the Dev tools menu's "Code browser" row, and in
developer mode the desktop menu's own — the opener a production desktop has, with no demos part to reach Dev
tools) and `MenusHelper.findInCode` (a code text's "Find in code") — asks `world.parts.isAvailable "meta-tools"`
and then awaits the part, whose load brings the reflective layer with it (`requiresSources`, §5), rather than
guarding on `InspectorBrowserWdgt?`; and so does the console's one door, `Widget.createConsole`, for its own
part, `console` (a part apart because it reads no source text, so a console opened on a lazy tree fetches one
class, never the layer); each names the
part's classes only inside the awaited callback, which is what `check-part-edges.js` reads as their
guard.

A door can also stand INSIDE a lazy part, in front of another: the code browser lists every package
this artifact ships, a part not loaded yet among them as any other (`PartsRegistry.partNames`, a plain
row), and a press on such a row loads it (`ObjectListWdgt._chooseOnceItsPartsAreIn`: the value the row
stands for names the parts it needs to show, `PackageRef.partsNeededToShowMe`, and the list awaits
them through the tool's one wait for a part, `InspectorBrowserWdgt.whenPartsAreIn`, over `whenAllLoaded`, inline
when they are in). Nothing follows the row while its part
arrives, and the arrival makes the choice only while the list is not destroyed and that row is still
its choice — a person may have chosen another package, or destroyed the window, meanwhile; a load that fails says
so in a bubble by the hand, under the same two conditions. A window
CLOSED meanwhile is filed whole into the bin, not destroyed (`Widget.close`), so the choice is made in it
there, and it comes back showing the package chosen. Its Classes list then shows the package's classes the page
defines, read from the package's one statement of its classes (`PackageRef.namesOfMyClasses`): the vault's for that
part (`SourceVault.namesForPart`), which the load just ingested, and, while the part is not in, the classes the
build's manifest names for it (`PartsRegistry.classNamesOfPart`), which the list leaves out, the page defining none of
them yet. Every other way a browser comes to stand on
such a package awaits its part the same way first: the inspector's door (`Widget.spawnInspector`, so
"Open in a new inspector" on the package's row) awaits the parts its subject needs
(`InspectorWdgt.partsNeededToShow`) between the part and the reflective layer, and a file holding a
browser on the package loads that part before it is restored (`Deserializer.loadWhatItNeeds`, the
parts a file's records name as data: `PackageRef.partsNeededByARecord`).

The browser's FIND reads the package's same statement, so it names a lazy part's class before that part is in
(`PackagesRef.classesIn`), and a find that names one awaits its package through the same wait
(`InspectorBrowserWdgt._walkToWhatWasFound`): inline where the part is in, as on every page the suite drives;
otherwise the walk to the class is made at the arrival only while the browser is not destroyed and stands where it
stood as the find began — no later find begun, each step on the subject it was on (`_standsWhereAFindStood`) — and
else nothing is done or said; a load that fails says so in a bubble under the same conditions.

A package's Classes list also lists the classes a person ADDED to it. The code browser's Add… makes a class at run
time (`Class.makeAtRunTime`, the boot's own per-class path) from a one-line text, its defining text, which the vault
stores under the class's name in the part of its package, MARKED as made here (`SourceVault.storeMadeHere`): the
mark is what tells it from a text the build ships (`isMadeHere`), and such an entry is the only kind the vault ever
forgets (`forgetMadeHere`, when the class is: a person's Remove of it, a world load that does not define it or that
is refused once it made it, a make that does not stand —
[`serialization-duplication-reference.md`](serialization-duplication-reference.md) §12). A text's part tag is the
part it arrived in, or a made-here text's package, and `SourceVault.partOf` answers it: the package a Subclasses
list's Add puts a subclass in, its superclass's. Neither tag nor vault answers which part PROVIDES a class before
that part loads — a lazy part's texts are not there yet — so that stays build data (the manifest, §5).

⚠⚠ **REQUIRED versus OPTIONAL is a real decision at every door, and getting it wrong is SILENT.**
Two await idioms, and the difference is what should happen on a profile that ships none of the parts
named:

| Idiom | On a part this artifact never shipped | Use when |
|---|---|---|
| `whenAllLoaded [names], -> …` | REJECTS; the callback never runs | the part CONSTITUTES the result — a `Sample*App` document that *builds* plots is broken without them, not reduced, so it must fail loudly rather than open half-assembled |
| `whenOptionalPartsLoaded [names], -> …` | loads what IS here, runs the callback anyway | the part ENRICHES the result — `DashboardsApp`/`SimpleSlideApp` merely offer its tools in a docked toolbar, and the toolbars already filter their own contents by class existence |

The failure mode is worth stating because it shipped: `DashboardsApp` and `SimpleSlideApp` have
desktop openers, and they used `whenAllLoaded ["maps", …]`. On `lean`, which ships neither `maps` nor
`plots`, the icon was therefore present and its click could only reject — no window, ever, and an
unhandled promise rejection. (Both halves have since moved on: the apps live in `authoring` and name
those parts in `optionalParts`, and the icon is drawn behind `canEverProvideClass`. The distinction
still has a name so that the next door has to choose deliberately.)

⚠ **A lazy part needs an entry point that CAN await, and not every call site can.** A creator
cannot: `CreatorWdgt.activated` and `CreatorWdgt.grabbedWidgetSwitcheroo`
both consume `_createWidgetToBeHandled()`'s RETURN VALUE synchronously, so there is no seam to defer
through. The resolution is partition, not cleverness — put what the creator makes FROM in the part it is
made of: a product is a ROW of a table that stands in its product's part (`maps` owns `MapProducts`, the
two maps' rows: face, recipe, size), so the table's mere EXISTENCE proves its part is loaded. One class
reads the tables, `ProductCatalog` in `app-kit`, and asks for each behind a plain `if MapProducts?`; a
toolbar lists its creators by product NAME (`ToolbarWdgt._creatorsOf`) and gets one only for a product a
table in the page offers. A creator holds its table, so a saved one names it by class and the file's load
brings that part in first. An app is the easy case by
contrast, because `WindowedApp.launch` is fire-and-forget (the launcher invokes it
by reflection and ignores the result).

⭐ **AN ICON IS NOT ITS APP — which is why there are no launcher parts.** `WorldWdgt.createDesktop`
runs at boot and places every desktop and in-folder app icon, and it **constructs no app to do it**:
an icon is built from CORE art plus the app's class **NAME**, which `AppCatalog` supplies. An icon
needs only what it draws and what it points at, and neither is the app. ⇒ **what forces eagerness is
boot-time REACHABILITY, and reading a name is not reaching a class.**
`AppLauncherWdgt`'s **lazy mode** therefore holds `appClassName` as a
string and, on the click, asks `PartsRegistry` which part owns that name, fetches it, and only then
constructs and launches. There are no launcher parts: every app class lives in the lazy part it
opens from, and a session that never clicks an icon never downloads or compiles the app behind it.

Two things follow, and they are the ones to get right:

- **The boot site asks `world.parts.canEverProvideClass`, not `if SpreadsheetApp?`.** For a lazy
  class an existence test reads "not fetched yet" and would silently drop the icon for ever; the
  question being asked at boot is the *isAvailable* one — can this artifact EVER produce it — so a
  profile that ships neither the door nor its app (the `lean` appliance) simply draws no icon, rather
  than one whose click could only reject.
- **A profile must still name the door's part and its app's part together**, for the reason the
  launcher pairing always had. It is CHECKED rather than remembered: `lib/profile.js` reads every
  shipped class's `requiredParts` against the profile's part list (§8).

⚠ **The lazy mode is also what makes a part per DOOR worth having.** The part is the loading unit, so
the Examples folder's five doors are five ONE-CLASS parts: with all five in one part, opening any one
would fetch the other four. The eight desktop Makers are the opposite case and live *inside*
`authoring` — they all declare `requiredParts: ["authoring"]` and build its widgets, so a click loads
that part regardless and separate parts would buy nothing while costing eight manifest entries.
(The desktop's ninth opener, `FridgeMagnetsApp`, is the door shape again rather than an exception: it
lives in `fizzytiles`, the part it opens.)

⚠ **The EAGER mode is still live and still correct** — `WindowedApp.createOpener`
hands over a live app singleton, which is what `DemoMenus`' "launcher" menu items use. Choose it when
the app class is already in hand; choose the lazy mode when its arrival is the point.

⭐ **BOTH MODES READ ONE DESCRIPTOR: `AppCatalog`.** What an app looks like as a desktop citizen — its
caption, its art, its tooltip — is written once, in `src/AppCatalog.coffee`, keyed by class NAME, and
both modes reach it through the single `AppLauncherWdgt._fromCatalogEntry`
path. ⚠⚠ **One reader, not two copies that must agree** — because the failure a second copy produces
is not disagreement but **INCOMPLETENESS**: a field present in one and simply absent from the other,
which reads as correct and is invisible to every gate (nothing asserts a tooltip). A checker that
compared two copies would not catch it; only having one place to write the field does.
⚠ The catalog **must not** live on the app class, however natural that looks: reading a field off an
app at boot is exactly the reachability this section is about, and would make every app eager again.
Keyed by name, always.
⚠ **An app has ONE name**, so there is no per-call-site label override. A launcher's caption is
stored on the widget, so a placement-dependent name would put two differently-named icons for the
same app side by side as soon as one is dragged out of the Examples folder onto the desktop.
The window reads that name too: an app that opens ONE window (`WindowedApp.opensOneWindow` — the five
Examples doors, "How to save?") titles it with `WindowedApp._title`, the catalog's caption, never a string
typed in `buildWindow`, so the icon and the window it opens cannot disagree. The direction is forced
by the same reachability: the caption must exist before the app's code is fetched, so the window
reads the catalog, never the other way round. (A Maker opens a fresh, untitled document each time;
its window is the document's, not the app's.) Since an opener's icon already shows its kind, an
Examples door is named for its document's content ("Party budget", not "Spreadsheet").
An opener's ART follows the same one-place rule. An Examples door opens a DOCUMENT, so it wears the
document icon: the family's page with a Maker's glyph inside (`GenericObjectIconWdgt`), which is what
the same document wears once a user saves it. Its entry does not repeat that glyph: it names the
Maker its document is made with (`madeWith: "SpreadsheetApp"`), and `AppCatalog.iconOf` derives the
icon from that Maker's entry, so each kind's glyph is written once.
The one override that exists is for an ICON and is forced: the C↔F door's art is in the lazy
`examples-icons` part, which a core file may not name, so `ExamplesFolderWindowWdgt` passes it in
from inside the `whenAllLoaded` scope that makes naming it legal.
⚠ Two shape constraints on the catalog, both imposed by the meta-system rather than by taste:
`@entries` is a **method** and each entry is **one line**. `src/meta/Class.coffee` splits a class body
with `/^  (@?ident) *: *(.*)/` and compiles each member's body alone, so a value beginning on the
next line — or an entry wrapped onto a second — has nothing to attach to. It fails only under the
fragmented compile the browser uses, so `coffee -c` on the file passes and the build's syntax gate is
what catches it.

⚠ **A launcher declares its parts as DATA, and the door is inherited.** `WindowedApp`
owns `launch`, which awaits `requiredParts` (and then `optionalParts`) before building the window, so a
subclass writes `requiredParts: ["authoring"]` and nothing else. That one line has two readers — the
await, and `check-part-edges.js`, which treats it as satisfying every reference the class makes into
those parts. A hand-written `launch` override is the shape to avoid: the gate cannot read one, so a
correct await inside it still looks like a violation. A declaration cannot drift from
the await, because the await IS the declaration. ⚠ Only `requiredParts` satisfies the gate: an optional
part may genuinely be absent, so references to one still need a guard where they stand.

⚠ **AN AWAIT IN ANOTHER METHOD IS INVISIBLE TO THE GATE, so a class in core cannot await its way
into a part.** The Maker apps had a correct
`launch: -> world.parts.whenAllLoaded ["authoring"], => super()` and the part still could not be
extracted, because each one's `buildWindow: -> world.openFrameWith (new DocumentWdgt), …` is an
unguarded core→part reference three lines below the await, and `check-part-edges.js` reads one line
at a time. That is the gate being right: a *reader* of that file cannot see the await either, and
nothing stops a future edit from calling `buildWindow` without going through `launch`. The fix is
partition, not an allowlist — the class moves into the part it builds from, and every one of those
references becomes intra-part.
⚠ The same rule bites inside one class: `ExamplesFolderWindowWdgt` builds its five openers *inside*
the `whenAllLoaded` callback rather than in a tidier `_populate` helper, because a reference three
methods from the await it depends on is indistinguishable from an unguarded one.

⚠ **A FOLDER IS A DOOR, and that is a third moment worth having.** Desktop icons are drawn at boot;
a folder's contents are not drawn until it is opened, and `ShortcutWdgt._bringUpReferencedWidget`
is fire-and-forget, so it can await. `ExamplesFolderWindowWdgt` therefore fills itself on first open,
which buys a tier the desktop cannot have — the art that ONLY that folder draws
(`examples-icons`, 9.5 KB of C-F glyph) stays out of the boot image entirely:

| moment | what arrives |
|---|---|
| boot | the folder, EMPTY. No icon, no art, no app class |
| the folder is opened | `examples-icons`, and the five openers are built. Still no app |
| an opener is clicked | that one app's part — and no other's |

⚠ Only art that *nothing else* draws can move: the folder's other four icons (typewriter, slide,
dashboards, the generic shortcut frame) are drawn by desktop icons and by
`FolderWindowWdgt`/`BinOpenerWdgt` at boot, so they are core whatever the folder does.
⚠ BEING SHOWN is what obliges the folder to fill itself, not the ritual that showed it, so it has
TWO entry points. `_bringUpReferencedWidget` (the shortcut click) awaits `whenReadyToBeBroughtUp` *before*
showing it, which is why that path never flashes an empty folder; and a `step` catches every other
way it reaches the tree — in practice the BIN, since deleting the folder's shortcut makes it
unreachable, drains it there, and opening the bin paints it with no shortcut left to ever fill it.
`step` is the settle-safe seam (`_runChildrensStepFunction` runs outside any settle, and before the
same cycle's paint, so an already-fetched part fills the folder with no visible flash); the obvious
lifecycle hook `_reactToBeingAdded` is NOT — it fires inside the add's own settle, and building
children there would re-enter the settle tier.

---

## 3. A profile

Four facts. Everything else about the artifact follows from them.

```
buildSystem/profiles/homepage.json          # the FILE's name is the profile's name
{ "parts":   ["core", "meta-tools"],        # "all" | [names] | {"allExcept": [names]}
  "form":    "precompiled",                 # "compile-at-boot" | "precompiled"
  "sources": "lazy",                        # "background" | "lazy" | "none"
  "entries": ["index.html"] }               # "all" | [names], from lib/profile.js's ENTRY_PAGES
```

`parts` and `entries` share the same three spellings on purpose: `"all"` means a part or page added tomorrow joins
with no edit here (right for the dev build), while an explicit list means a shipped artifact's contents are readable
in one place and do NOT grow silently (right for production).

`sources` is required **iff** `form` is `precompiled`, and **forbidden** otherwise — a compile-at-boot build's sources
ARE its world, so it has no policy to state, and a field that can hold only one value would just mirror `form`.

### The shipped profiles

| Profile | Parts | Form | Sources | Entries | Shape |
|---|---|---|---|---|---|
| `dev` (default) | all | compile-at-boot | — | all | the inner loop and the whole SystemTest suite |
| `dev-notests` | all except `harness` | compile-at-boot | — | all except `worldWithSystemTestHarness.html` | dev without the test machinery (the harness and the macro engine it owns) |
| `dev-precompiled` | all | precompiled | `lazy` | `index.html` | the dev world booted from an image — 59 ms instead of 3219; opt-in, never the default |
| `homepage` | `core` + LAZY `app-kit` `meta-tools` `console` `examples-icons` `example-degrees-converter` `example-doc` `example-slide` `example-dashboard` `example-sheet` `authoring` `maps` `plots` `spreadsheet` | precompiled | `lazy` | `index.html` | **production** |
| `lean` | `core` | precompiled | `none` | `index.html` | the appliance |

⚠ **`dev-precompiled` ships `index.html` ALONE, and that is FORCED rather than a simplification.** An
image is harvested by booting ONE page, and it then contains exactly the classes that page loads;
`index-sw.html` and `worldWithSystemTestHarness.html` preset `FIZZYGUM_EAGER_ALL_PARTS`, so on them
the ingest pass would set `.class` on a class the image never defined. One image cannot serve two
pages with different eagerness — which is also why production ships one entry. ⇒ the suite does not
run on this tree and does not need to: `dev` stays the default and stays compile-at-boot, so the
inner loop pays nothing. This is the profile for the human who opens `index.html` and drives the
world by hand.

⭐ **Production names THIRTEEN parts beside core, and EVERY ONE OF THEM IS LAZY.** That is the whole
shape of production now: `app-kit`, `meta-tools`, `console`, `maps`, `plots`, `spreadsheet`, `authoring`,
`examples-icons` and the five one-class `example-*` doors. Naming a lazy part is nearly free — its
classes are absent from `js/pre-compiled.js`, so it costs the image nothing and the first load
carries none of it — and the artifact still offers everything it always did.

⚠⚠ **A consequence worth knowing before you reason about either profile: `homepage` and `lean` now
emit a BYTE-IDENTICAL `js/pre-compiled.js`.** The image contains only what is EAGER, and after the
launcher parts were dissolved that set is exactly `core` in both. The two artifacts differ in what
they can FETCH (production ships thirteen lazy parts and ≈2.5 MB of source text — measure it on a built
tree, `du` over `js/coffeescript-sources/`, rather than quoting it; the appliance ships
neither), not in what they start from. So an image-size measurement cannot distinguish them, and a
change that moves a class between core and any lazy part moves BOTH numbers identically.

⚠⚠ **`lean` names none of them, and for `authoring` that is FORCED rather than chosen.** A profile
with `sources: "none"` may not ship a lazy part at all (`lib/profile.js` fails the build: a lazy
part's source *is* its code, since the image is harvested by booting `index.html`, where lazy parts
do not load). So the appliance has no Makers — no Docs, Sheets, Slides, Dashboards, Draw,
Patch programming, Generic panel or Super toolbar — and, correctly, no icons for them either: an
eager launcher on a tree without its engine is a desktop icon whose click can only reject. An
appliance that wants the Makers back wants `sources: "lazy"`, which is a different artifact.

---

## 4. What is DERIVED

This table is the heart of the design: every question about a build's shape is computed from the four
facts above, never from the identity of a particular flavour. Nothing in this column is declared anywhere.

| Derived | From |
|---|---|
| the `js/tests` symlink + `BUILDFLAG_LOAD_TESTS` | does the `harness` part ship? |
| the three build gates over the shipped tests (the `testsShipped` rows of `buildSystem/gates.js`: test `.js` syntax, macro-source discipline, reference-image strays) | same |
| assembling the SWCanvas boot bundle | does any shipped entry render through SWCanvas? |
| shipping the ~90 MB `font-assets/` (and re-pruning an inherited copy) | same |
| which assets and vendor payloads land in the tree | the shipping parts' own `assets` / `vendor` |
| which `src/boot/` pieces join the boot bundle, in what order | the shipping parts' own `bootPrelude` (core's first) |
| which `src/boot/` scripts are compiled for boot to fetch | the shipping parts' own `bootScripts` |
| running the pre-compile driver, then minifying in place | `form == "precompiled"` |
| whether `js/coffeescript-sources/` exists at all | `sources != "none"` |
| when the reflective layer loads, if ever | `sources` → `BUILDFLAG_SOURCES` in the bundle |
| which smoke a built tree gets | `form` + `sources` + `entries` (`build_and_smoke.sh` asks the profile: the production assertions, the SWCanvas page, the harness page) |
| whether the suite runner may run at all | does the profile ship the harness page (`fg presuite` / `fg gauntlet` refuse before building) |

⚠ **`$BUILD_PATH` is shared across flavours**, and `font-assets/` survives the cleanup section. So the font-asset
decision has TWO directions in one place — copy it, or remove any copy a previous build left — and the second is not
belt-and-braces duplication.

---

## 5. The reflective layer, and the `sources` axis

"The reflective layer" is the class SOURCE TEXT plus the meta-system that parses it: the one individually-fetched
source, `Class`'s (`META_SYSTEM_SOURCES`), then every eager part's source batches, then an ingest-only pass
(`new Class src, false, false`) that registers each class's members and source text against the class the pre-compiled
image already defined. `src/boot/globalFunctions.coffee`'s `loadReflectiveLayerPromise()` is all five steps.

**It is what lets the system show and rewrite its own code. It is not what makes the world go** — a precompiled world
is already running before any of it. Hence the axis:

| `sources` | Behaviour |
|---|---|
| `background` | fetch it once the world is up, off the critical path |
| `lazy` | fetch it on first demand — opening an inspector or the code browser, or restoring a file (either opener) that holds one or carries class-level source edits (`Deserializer.loadWhatItNeeds`) |
| `none` | never; ship none of it. No inspectors, and class-level source edits in a loaded snapshot are not re-applied: the load says so once and restores the rest (the class-level records its replay did not apply, `WorldWdgt.loadWorldSnapshot`) |

Facts worth knowing before touching any of this:

- **Of the classes the boot defines, `Class` is the one ABSENT from `js/pre-compiled.js`** — it compiled
  everything else, so nothing accumulated it into it. The meta-system reaches a precompiled world only through
  this layer.
- ⚠⚠ **A LAZY PART NEEDS THE META-SYSTEM, AND ONLY THE META-SYSTEM — unless it reads the text.** Ingesting a
  part's sources means `new Class`, and ordering them means `findLoadOrder` — neither of which a precompiled tree
  has until something fetches them. So steps 1–3 are factored out as `ensureMetaSystemLoaded()` (tens of KB: the
  `Class` source plus `dependencies-finding-min.js`), and `PartsRegistry._loadPartPromise` awaits **that** —
  not `ensureReflectiveLayerLoaded()`, which would also fetch step 4, every eager batch: on production that is the
  whole of core's source text, ≈1.9 MB of the tree's ≈2.5 MB, which is the entire saving that made the part lazy.
  The one exception says so in `parts.json`: a part whose classes READ the text, `"requiresSources": true`
  (`meta-tools`: a member's code, a class's categories, a package's classes), loads the whole layer before
  itself, so the part is not in until the layer is, and a door awaiting the part awaits the layer with it.
  Only a LAZY part may say so (`lib/profile.js`: an eager part is in the image, where the text is not), and a
  profile shipping one refuses `sources: "none"`. Both loads are memoized, so a part load and a later one share
  one fetch.
  Before this split existed, any lazy part on a production tree died with `findLoadOrder is not defined`; nothing
  caught it, because the only lazy part until then (`fizzytiles`) does not ship in production, and the dev-tree rigs
  run compile-at-boot where the meta-system is present anyway. `fg homepage` now asserts it (§8).
- Its entire runtime consumer surface is **the inspector** (`meta-tools`: its member lists and member editors,
  through the member references they edit by, `MemberRef` and `ClassMemberRef`, each class's meta-object and `Class`'s
  member records; the code browser's lists, which read the vault's class names per part, a class's `categories()`
  and `categoryOf`, and its `classComment` through `ClassCommentRef`; and the verbs of classes, which make a class at
  run time and forget one made so, `Class.makeAtRunTime` / `forgetMadeAtRunTime`, and ask whether another class's
  current code names one, `Class.aClassWhoseCurrentCodeNames`) and core's `SourceEditsRegistry` (`Class?`, `Class.membersAwayFrom` /
  `classNotesAwayFrom` / `isACategoryName`, `Class.makeEachAtRunTime` / `forgetMadeAtRunTime`, and each meta-object's
  `bootRecord` / `editsAwayFromBoot` / `applyMemberEdit` / `removeMember` / `setClassComment` / `setCategories` /
  `commentOf` / `categoryOf`: a snapshot load's vetting of the method categories a file names, its making of the
  classes a file defines, its confirm's count, its return to boot — which forgets the classes made here the file does
  not define — and its replay). Outside boot and a lazy part's load, the product makes a class at run time in ONE
  place, `Class.makeAtRunTime`, by the boot's own per-class path, from a one-line defining text held to one grammar
  wherever it comes from (`class X` / `class X extends K`: a file's text never carries code into a make): a person's
  Add… in the code browser, and a world load's making of the classes its file defines.
- **`compileFGCode` is NOT part of it.** It is defined in the same file the layer fetches
  (`js/src/loading-and-compiling-coffeescript-sources-min.js`) but `ScriptWdgt`, `Widget.evaluateString` and
  the spreadsheet's `FormulaCompiler` all call it at runtime, in core, in every profile — runtime compilation is
  product behaviour, not a dev affordance. That file and `logging-div` always load.
- **The compiler ships in EVERY profile** for the same reason: FizzyPaint tools, spreadsheet formulas (including
  reloading a saved sheet), `$src` snapshot records and Fizzytiles' LiveCodeLang are all compiled from source strings
  at runtime. A compiler-less artifact is a non-interactive kiosk.
- ⚠ **On a `sources: "none"` build, the source text is a build INPUT.** The pre-compile driver harvests the image by
  booting the freshly-built tree at `?generatePreCompiled`, which is a COMPILE-AT-BOOT boot — so the text (and
  `js/src/dependencies-finding-min.js`) must exist during the build and is dropped *after* the driver runs, never
  skipped before it. This is also why `globalFunctions` skips the layer on
  `window.preCompiled and BUILDFLAG_SOURCES isnt "background"`: the `preCompiled` half is load-bearing.
- ⚠ A consumer that awaits the layer must keep its **already-loaded path synchronous**
  (`if reflectiveLayerIsLoaded() then … else ensureReflectiveLayerLoaded().then …`, the file doors' wait for a
  file's class-scope source edits, `Deserializer.loadWhatItNeeds`; a code tool awaits its part instead, which
  brings the layer). On every non-lazy build the layer is long since present, and deferring by even a microtask
  moves the effect a world CYCLE later — which the SystemTest suite measures.
- **The layer's promise covers the layer and nothing after it.** On a compile-at-boot page the world is built FROM the
  layer, but its start and the post-boot actions (the test manifests, `?startupActions=`) are the boot's tail,
  chained after the layer resolves (`finishBootAfterTheLayer`), apart from it: a tail that throws leaves
  `reflectiveLayerIsLoaded()` true and the memoized promise resolved, so inspectors and the files that hold one keep
  working. The `apps` leg holds it (`LAYER_ABSENT_AFTER_A_FAILED_TAIL`: a malformed `?startupActions=`).

### Loading source per part

Already the case for a **lazy** part: `PartsRegistry._loadPartPromise` fetches that part's batches and ingests them at
launch, and `eagerSourceBatchNames()` never fetches them at boot. On a precompiled tree a lazy part's source is not an
extra — it IS the part's code, since the image is harvested by booting `index.html`, where lazy parts do not load. That
asymmetry is why the build refuses `sources: "none"` together with a lazy part.

For **eager** parts there is nothing worth dividing: on production, `core` IS the only eager part, so there is no split
to make. The levers that pay are `lazy` (the whole layer) and making MORE parts lazy — which yields per-part loading for
free, and is partition work rather than loading work. Core is about **62% of all shippable source bytes** (about **75%**
of what production ships), down from ~80% before the app-like slices were taken — measure it rather than quote it, since
every slice moves it down and core's own growth moves it back: sum each part's `dirs` from `parts.json`.

That partition work has now been done for every app-like slice that was worth extracting — `maps`, `plots`,
`spreadsheet` and `authoring` — plus the icon rounds and the base layer behind them. **The per-slice receipts are in
[`docs/measurements/partition-slices-2026-08.md`](../measurements/partition-slices-2026-08.md)**: what each one moved,
what it took off the image, and the four mis-estimates that produced the rules below. ⚠ Note first where the saving
comes from: **not** from the source bytes — production is `sources: "lazy"`, so nobody was downloading those anyway —
but from the **IMAGE**, because a lazy part's classes are absent from `js/pre-compiled.js`.

The rules that came out of it are the whole of what the next slice needs:

⚠⚠ **THE IMAGE COST TRACKS CLASS COUNT AT LEAST AS MUCH AS CODE BYTES.** Every class compiles to its
own prototype scaffolding, which the source bytes do not show, so at the 2026-08 slicing `authoring` and
`maps` moved almost exactly the same source and `authoring` took 1.65× as much off the image — it had
54 classes to maps' 4. The extreme case is an icon round: mostly one-method classes, the smallest-per-class slice
there is, taking the most off the image of any of them. ⇒ **Do not promise a number before the two
builds are fingerprinted** (§8) — and when you must guess, a many-small-classes slice will beat its
byte estimate and a heavily-commented one will fall short of it.

⚠⚠ **SOURCE BYTES DO NOT PREDICT IMAGE BYTES, and the ratio between them varies by 2.5×.** `maps` (at the 2026-08
slicing, before its outlines became tables) was vector-path artwork — 2.5% comment bytes, essentially all code. `src/spreadsheet` is 72.1% COMMENT bytes, and comments never reach a
compiled, minified image. So a per-KB-of-source estimate calibrated on one slice was 33% LOW for `maps` and 50% HIGH for
`spreadsheet`. **Estimate from a slice's CODE bytes, and treat even that as a guess until the two builds have been
diffed** (`scripts/build-tree-fingerprint.js`, §8).

⚠ **PREDICT IN WORDS, THEN FINGERPRINT, AND TREAT ANY UNPREDICTED FILE AS A FINDING.** Four slices
estimated, four misses in both directions, then one hit — which is not a calibrated estimator, it is
one slice that happened to resemble the round before it. The half of the discipline that actually
pays is the FILE half: the source-batch repacking one slice surfaced (one batch replaced, seven
rewritten) is exactly the kind of churn a size-only check would have read straight past.

⚠ **A class is pinned to `core` by being named there, so a slice UNPINS more than it moves.** One
whole round was not an app slice at all: it moved the classes whose only namers were already-lazy
parts, which had stayed in `core` only because moving them would have made an unordered cross-part
edge — the thing `requires` now orders. Because each mover takes its own references with it, the
pinned set is a **FIXPOINT** that converges over several rounds rather than one. Re-run
`buildSystem/pinned-by-lazy-parts.js` after every round.

⚠⚠ **"WHO NAMES IT" IS A WEAKER QUESTION THAN "WHAT REACHES IT", and the gap has a body count.**
`pinned-by-lazy-parts.js` reads ONE level over the partition as it stands, so a class two hops behind
an EAGER namer reads back "must not move" even when the whole chain is on-demand. That is how
`DegreesConverterIconAppearance` — 9.5 KB of art nothing draws but one icon inside a folder — stayed
in the production image until it was spotted BY EYE. `buildSystem/what-pins-core.js` (`fg whatpins`)
asks the transitive form: walk out from the boot files (core's, and every shipped part's boot-bundle pieces, as
`build.js --list-boot` lists them) following every reference not behind a door, and
whatever the walk never arrives at is movable, transitively, in one pass instead of over four
move-rebuild-rerun rounds. The cost it quotes for a move is the gate's own: it reads `requires` through
the same `declaredRequires` (`buildSystem/lib/part-edge-scan.js`), eager-owner discount included, so it
never calls free a move `check-part-edges.js` would fail. It also ranks the **SOLE ROUTES** — where every boot path to a group of
classes goes through one class, so a door in front of that class takes the whole group with it. ⚠ That
second list is QUESTIONS, not findings: its top entries (`WorldWdgt`, `Widget`) are structural, which
is what its `refs` column is for. And it is honest about its own ceiling — no static tool over the old
partition could have called that art movable, because the app really was eager and "pinned" really was
the right verdict. What it can do is price the pinning so the design question gets asked.
⚠ Its own output read twice, one round apart, is where the lesson lives: `ToolbarWdgt`,
the creators' base and `WindowedApp` were left behind the first time with
a stated reason — moving them would oblige `plots requires ["authoring"]` for 1.2 KB — and the next
round moved all nine of them by rejecting the assumed home rather than the move (`app-kit`, §2).
**A tool that ranks candidate homes can only price the homes that exist**, so "movable but not free"
is a verdict about the current
partition and never about the classes. Read it as a prompt to ask whether the right home has been
invented yet.

⛔ **The two that stay, and why it is a decision rather than a residue.** `fg whatpins` still reports
`CanvasWdgt` and `PatchNodeWdgt` — 4.3 KB — and they are not the same case. `PatchNodeWdgt` is blocked **by
rule, not by cost**: the EAGER `patch-programming-experimental` part extends it, and an eager part cannot extend a
lazy part's class at all (§2). Unblocking it means making that part lazy:

- `patch-programming-experimental` **no longer has a core entanglement to point at**, and that is
  worth knowing before the next round: nothing in core names `FanoutWdgt` or `FanoutPinWdgt` in CODE
  any more — both survive only as prose in `WireSpec`/`ControllerWdgt` — and the one live
  construction site, `DemoMenus`, sits in a lazy part that already `requires` this one. What is left
  is a flag-less unfinished experiment that ships eagerly, so making it lazy is now a partition
  decision rather than a blocked one. 4.3 KB is still not the reason to take it.

`CanvasWdgt` is extended by no eager part (the eager `dev-tools` part constructs one, in `WidgetFactory`), and it is
defensible core material on layering merits: it is in `src/basic-widgets/` and two different parts' canvas widgets
derive from it (`authoring`, `fizzytiles`). **"No boot path reaches
it" is not the same as "it does not belong in core"** — the analyser answers the first question only.

⚠ **A lazy part is not free on the critical path: it ADDS to the boot bundle, per CLASS NAME rather
than per part.** The runtime parts manifest carries each part's `classes` name list — it must, since
the vault cannot answer "which part owns this class?" before the part loads. Its one reader is
`PartsRegistry.classNamesOfPart`, which a class's part is looked up through (`_partOf`) and a package names its
not-yet-loaded classes by (`PackageRef.namesOfMyClasses`, the code browser's find among its readers). So extracting one
54-class part and moving 81 classes into parts that already existed cost `js/fizzygum-boot-native-min.js`
about the same (~1.9 KB each), six MORE parts cost a few hundred bytes between them, and on `lean` —
which ships no lazy part and therefore no such list — the same change moved the bundle by 3 bytes.
That is a low-single-digit-percent toll on the thing that must arrive first, to take tens of KB off
the thing that arrives next: a good trade at this size, but one that scales with class count, so a
partition of very many tiny classes would eventually spend more on the manifest than it saves. The
per-part overhead is only a name and a batch list. (Figures:
`docs/measurements/partition-slices-2026-08.md`.)

⚠ **Beside the manifest, the bundle names the classes the artifact does NOT ship:
`window.FIZZYGUM_CLASSES_NOT_SHIPPED`** (`build.js`, the second line of the generated head), every class of every
part of the partition the profile leaves out, in code point order — `[]` where every part ships. It is build data for
the reason `classes` is: the source text of a part the artifact does not ship is nowhere in it. Its one reader is
`PartsRegistry.isAClassOfAPartNotShipped`, beside `canEverProvideClass`, and between them they answer every class the
partition gives, the same on every page of the artifact whatever has loaded; both are asked by
`SourceEditsRegistry.isTakenByAClass`, the class half of `nameIsTaken`, the name rule a class made at run time meets — at the code browser's Add…, at the
make, and at a world load's first look at a file that defines one. Core names such classes behind existence guards
(`if Automator?`, which `check-part-edges.js` requires of every reference into a part), so a class made under one of
those names on a build without its part would turn the guard true. Its cost on the critical path is one name per class
left out, which falls to nothing on a profile that ships every part.

⭐ **Production's eager image is now exactly core** — the slices took `js/pre-compiled.js` down by
more than a quarter cumulatively — **with nothing left in it that no boot path reaches except the two
named above.**

⚠⚠ **THE BOOT-SPEED PAYOFF DEPENDS ENTIRELY ON WHICH PAGE, AND THE TWO DIFFER BY 60×**
(`docs/measurements/boot-timing-2026-07-31.md`): **production** reaches world-ready in **54 ms**, of
which the whole image parse+execute is ~46 ms — so a further slice worth ~1.6% of the image buys
about half a millisecond, and there is nothing to win. The **compile-at-boot `dev` `index.html`**
takes **3219 ms**, 97% of it compiling, ~8.6 ms per source — so laziness genuinely helps *there*,
bounded by a floor that is core's own compile: core cannot be lazy, and it is 215 of the 264 sources
that page still compiles at boot. That floor drops with every slice (it was 2680 ms when core was 389
of 452), so re-derive it rather than quoting one. ⚠ The SystemTest suite benefits either way: the
harness and SWCanvas pages preset `FIZZYGUM_EAGER_ALL_PARTS`, so they compile everything regardless.
⇒ extract further parts for download size, partition uniformity, or dev-page boot — not for
production startup.

**What is deliberately NOT a part.** `src/dataflow/` looks like the obvious fourth slice and is not one: it is the
wiring substrate (`DataflowEngine.ensureWireEdges` is how any widget wires to any other, and `WorldWdgt.doOneCycle`
drains it every cycle), and its absence survives at no call site in either direction. A handful are written
`world.dataflow?.…`, where a missing engine is silently ACCEPTED and the wire simply never fires; the ~thirty others
name it bare — `ControllerWdgt` a dozen times, `doOneCycle` on the cycle itself — where the first cycle throws.
Quietly dead or loudly fatal; neither is the NO-OP the absence rule in §2 requires, which is the test for whether
something can be a part at all — the same judgment keeps `src/meta` out. Recorded so it is
not re-attempted: `docs/archive/core-app-slices-partition-plan.md` §4 Phase 3.

---

## 6. Invocation

```
./build_it_please.sh                                  # the dev profile
./build_it_please.sh --profile homepage               # production
./build_it_please.sh --profile lean                   # the appliance
./build_it_please.sh --profile dev-precompiled        # the dev world, booted from an image
./build_it_please.sh --noSyntaxCheck                  # a gate switch, NOT a profile field:
                                                      # a profile describes an artifact, not how
                                                      # carefully you checked it
```

There are **no flavour flags**. An unknown argument is a hard error that lists the available profiles.

`build_it_please.sh` is a launcher: it moves to `Fizzygum/`, checks for `node` and runs `buildSystem/run-build.js`, the
build's sequencing in Node — its header lists the steps in order, and each step's comment says why it is so. It
launches the compiler, the minifier, `node`, `git` and the file utilities with the arguments the build has always given
them, so a step that fails says what it always said (only a diagnostic the shell itself printed — a file it could not
open, a directory or program it could not find — comes without the script's line number); a Ctrl-C is the running
program's to answer. `build_and_smoke.sh` launches `buildSystem/run-build-and-smoke.js`
the same way.

**The toolchain is pinned.** The build compiles the boot files with the `coffeescript` package's `coffee` and minifies
them and the pre-compiled image with the `terser` package's: the exact versions `package.json` and its lockfile name,
which `npm ci` in `Fizzygum/` installs, together with the two libraries the static gates load (acorn and the
complexity analyzer, pinned the same way). A build whose installed version of any of the four is not the pinned one
stops and says so (each is run from its own package: `node_modules/.bin/coffee` is a link `coffeescript-v1` declares too). The artifact's bytes depend on both, so
`package-lock.json` is a build input (below), an upgrade is a deliberate edit of `package.json`, and `fg fingerprint`
measures one: its baseline worktree installs its OWN lockfile when that differs from this tree's. The complexity
ratchet's analyzer reads the same pinned CoffeeScript (`buildSystem/lib/cognitive-complexity.js`). The static gates and
the browser share another compiler, the vendored `vendor/coffeescript/` (`buildSystem/lib/meta-compiler.js`).

### Is the last build stale?

The build (`run-build.js`) lays a start marker before it reads any input (once the vendored SWCanvas a fresh clone fetches
is in place), removes `Fizzygum-builds/latest/.build-stamp` at its first write to the tree, and gives the stamp that
marker's time as its very last act: a build that did not complete leaves no stamp, and the stamp's time is when the last
completed build began reading its inputs. With the marker the build RECORDS every input it is about to read, each
with its mtime and size (`build-inputs.js --record`, headed by the marker's time), and promotes that record as it
stamps: `Fizzygum/.latest-build-inputs`, kept OUTSIDE the tree it writes (gitignored) — the developer's input list is
no part of an artifact, and anything derived from the inputs inside the tree would differ between any two builds `fg
fingerprint` compares. A build is STALE when an INPUT — a file its output is made from — is not the one recorded:
edited (during the build or since), deleted, renamed, added, or put back with an older time; or when the stamp or the
record is missing, or the record is another build's (its start time is not the stamp's). `buildSystem/lib/build-inputs.js`
is the one definition, and `buildStaleness()` the one question every freshness reader asks. The inputs are the FILES
the build names, never the directories holding them (a directory also holds what the build never reads — a
subsystem's `CLAUDE.md`, an editor's swap file, a vendored library's README): every compiled source and `src/index.html`,
the build's launcher and its three Node modules (`run-build.js`, `build.js`, `lib/profile.js`), `parts.json` and the profiles (`*.json`), `package-lock.json` (the toolchain's versions), each part's declared `assets` and `vendor`
pieces, the files the build names itself (`run-build.js`'s `READS_BY_NAME`: the SWCanvas bundle's pieces, the pre-compiled stub) and every file
under `font-assets/` (copied afresh each build, so a font deleted from the source is gone from the tree too). The gates
are not inputs (they judge the output, they do not shape it), nor is the pre-compile driver (it shapes only a
precompiled profile's image, which no runner tests). Every command that builds, copies, links or removes the tree's
contents checks its own exit (by hand where it has a remedy to give, else `buildFailed`; `build.js` exits 1 on each
refusal), so a step that fails stops the build before it stamps a tree missing a piece — the appends of a generated
line to the boot bundle are the exception, failing only with the disk. The suite runner, the single runner (except while it captures references), the sequence runner (except
for its `--list` / `--before` listings), the paint audit and several rigs refuse a stale build (`Fizzygum-tests/scripts/lib/assert-build-fresh.js`;
`FIZZYGUM_ALLOW_STALE_BUILD=1` overrides); the reference-capture tool does not ask. `fg status` prints the same answer: FRESH or STALE, when the last completed build
started, and for a stale one why, naming at most three of the inputs.

## 7. Adding things

- **A new part** — add it to `parts.json` with its `dirs`; `"parts": "all"` picks it up for the dev builds. Name it in
  `homepage.json` only if production should have it. Guard every core reference to its classes. `parts.json` is
  checked for SHAPE as it is read: `dirs` is required and a list of directory paths, `eager` is `true` or `false`,
  every other field has its one type, and a part named like an array index (`"0"`, `"12"`) is refused, since
  JavaScript would order it ahead of every other part.
- **A new profile** — add a file. Validation refuses: an unknown key, a missing/forbidden `sources`, a part or entry
  page that does not exist (this is the one that matters at a RENAME — it turns "production silently ships less" into
  a build failure), a profile without `core`, `precompiled` without `index.html`, `worldWithSystemTestHarness.html`
  without the `harness` part (the page exists to run the harness), `sources: "none"` with either a part that
  requires the source text (`requiresSources`) or a lazy part, and a profile or entry-page name that reads as an array index.
- **A new entry page** — add a row to `ENTRY_PAGES` in `lib/profile.js` (filename, renders-through-SWCanvas,
  loads-every-part-at-boot). `"entries": "all"` picks it up.
- **A new non-source file** — give it to the part that owns it (`assets`), never to the build script. A
  declared-but-missing asset is a hard build failure, because an asset silently not copied is the failure mode this
  replaced: the tree looks fine and an `<img>` 404s at runtime.

## 8. Verifying a packaging change

`fg build` runs the gates. `fg gauntlet` never BUILDS a production tree, so it says nothing about the production
artifact, and neither does `fg presuite`; but the `parts` leg of both is where the lazy-part machinery is actually
exercised, on the one page where laziness is real. The commands that speak to packaging:

| Command | What it proves |
|---|---|
| `fg homepage` | the gate that exercises a PRODUCTION tree (the `lean` row below is the appliance's own): boots it, asserts `preCompiled === true`, no SWCanvas payload, a whole-world snapshot round-trip, and (when the tree says `BUILDFLAG_SOURCES === "lazy"`) that nothing is fetched at boot AND an inspector works after one open, and that an inspector on a class RESTORED from either kind of file waits for the layer and, a member chosen in it, shows that member's CoffeeScript (two fresh pages, since the layer cannot be unloaded). ⚠ It also **loads EVERY lazy part the manifest declares**, one on-demand load each, and asserts each was absent at boot, that all its classes arrive, and that **zero eager batches** came with it. (Only the FIRST load runs on a tree with no meta-system yet, so only it proves the bootstrap; the rest prove the three things that regress per part — hence the loop rather than a sample, since a part added after the gate was written is otherwise untested by construction.) That check runs BEFORE the inspector one on purpose: opening an inspector pulls the meta-system in on its way past and would mask a broken part load entirely. Last, on a fresh page, it loads the booted world's own file plus class-level source edits — always a CORE class's (its meta-object comes from the reflective layer's ingest, so the edit replays only once the load has fetched the layer), and a lazy part's class's when that part is absent at boot (the load must fetch the part first; the file without the edits must not need it) — and on `sources: "lazy"` both must be in force with nothing said |
| the `parts` leg of `fg presuite` and `fg gauntlet` (`parts-lazy-load` → `parts-snapshot-load` → `parts-lazy-icons`) | on the dev `index.html`: a part loads through the PRODUCT's own launcher (not a hand-rolled `ensureLoaded`), the code browser opens through its opener with `meta-tools` absent and a lazy package's row loads its part on its choice (`PACKAGE_LOADS_ON_CHOICE`), its Find… names a lazy package's class before the part is in and walks to it once the part has arrived, nothing walked or popped up at the press (`FIND_WALKS_TO_A_LAZY_CLASS`), a script's "Find in code" row, a core class's name selected, offered while `meta-tools` is absent, awaits it and opens a browser walked to the class (`FIND_IN_CODE_LOADS_THE_TOOL`), a file naming a not-yet-loaded part's class loads through EITHER opener (a world snapshot, a widget file: its part fetched first, a file no part can serve refused up front with no fetch), a world snapshot whose class-scope source edits name a lazy part's class loads that part before the replay — and a REJECTED part load leaves the desktop standing and is reported, which is what locates the bail-out above `loadWorldSnapshot`'s teardown — and every app icon is drawn with no app class defined, the Examples folder's three tiers included |
| `fg lazyprobe` | the icon rig `--exhaustive`: it CLICKS every icon (each needs a fresh page, so the gauntlet samples three shapes) and asserts each click fetches no more than its own app. `createDesktop` runs only on `index.html` and the two SWCanvas pages preset `FIZZYGUM_EAGER_ALL_PARTS`, so a green suite is NOT evidence that an on-demand path works |
| `build_and_smoke.sh --profile lean` | the appliance boots and ships no source text. It IS a production tree — every `--production` assertion applies (the class-level-edit load included, which there must say ONCE that it cannot re-apply the core class's edit) — plus the one thing only it forbids: any class source text at all |
| `node scripts/build-tree-fingerprint.js compare <a> <b>` (tests repo) | tree equivalence: the stored-source multiset + every file's size and hash |

⚠ **How to use the fingerprint.** Take baselines for every flavour a change can reach BEFORE touching anything, state
each one's PREDICTED delta in words, then compare and treat any unpredicted line as a finding. Compare at the SAME
commit and the same cleanliness — the boot bundles carry a build stamp that gains `" +local-changes"` on a dirty tree.
Keep baselines in `.scratch/` (gitignored) and re-take them per comparison: a committed baseline is stale at the next
source commit and then actively misleading.

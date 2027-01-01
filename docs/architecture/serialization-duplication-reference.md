# Serialization / Deserialization / Duplication — the reference

**This is the ONE home for all serialization, deserialization, and duplication
documentation.** The format spec, the traversal contract the two walkers share, the
per-class protocol, the per-type handlers, and the `file://` capability map all live
here. CLAUDE.md files only LINK here (per owner direction, 2026-07-04) — never copy this
content into a CLAUDE.md.

Companion: `docs/archive/serialization-deserialization-plan.md` is the phased execution plan
(current-state survey, spike-verified defect catalog, design rationale, exit gates,
owner-resolved decisions, landed-status). This reference is the *durable* description of
how the machinery works; the plan is the *build order*.

> **All of it ships.** The widget round-trip is wired end to end — `Widget.serialize` →
> `Serializer.serializeWidget` (the §3 envelope), `Widget.deserialize` / `world.deserialize`
> → `Deserializer.deserialize` — and duplication lives in the `Duplicator` engine
> (`src/duplication/`); restored widgets are byte-identical to the originals (same-page AND
> cross-session). So do file save/load over `file://` (§10 — `Widget.saveToFile` / `FileSaving`,
> the `WorldWdgt` drop handler / `FileLoading`, `*.fzw.json` routed on `kind`), the whole-world
> snapshot (§11 — `WorldWdgt.serializeWorldSnapshot` / `loadWorldSnapshot`,
> `Serializer.serializeWorld`, `WellKnownObjects.resolveApp`, `FileLoading`'s `kind:"world"`
> branch; pixel-identical desktop round-trip same-page + cross-session at dpr 1/2), and
> source-edit capture (§12 — `SourceEditsRegistry` at `world.sourceEditsRegistry`, recorded by
> the inspectors' gestures, each through the member reference it edits by — `MemberRef.save` and
> `ClassMemberRef`'s steps — embedded in and replayed from the world snapshot). The phase ledger that tracked its construction is history — it
> lives in the companion plan above, with the decisions it resolved.
>
> NB: every shipping `src/` directory must be claimed by exactly one **part** in
> `buildSystem/parts.json` (`src/serialization` and `src/duplication` both sit in `core`). A
> new subdirectory no part claims does not silently vanish — `buildSystem/check-shippable-coverage.js`
> FAILS the build.

---

## 1. Two walkers, one body of knowledge

Fizzygum has two object-graph walkers over the same graph shapes:

- **Duplication — the `Duplicator` engine (`src/duplication/Duplicator.coffee`),
  load-bearing.** `Widget.fullCopy` → `new Duplicator(allWidgetsInStructure)
  .duplicate @`. One engine instance per copy run carries the original→clone identity
  map; it clones a widget subtree into live sibling widgets, and the SystemTest suite
  bakes its exact pixels in. The walk lives in ONE home rather than being spread across
  per-native-prototype `::deepCopy` extensions.
- **Serialization — the `Serializer`/`Deserializer` pair (`src/serialization/`)**: a
  separate, side-effect-free record builder (it must not keep live pointers).

The design decision (plan §4.6) is to **split the walkers but share the knowledge**: the
duplication walker keeps its entangled clone-as-you-traverse behaviour (the SystemTests
depend on it); the serializer is a separate, side-effect-free record builder. What they
share — and what this doc is the single source of truth for — is the per-class *knowledge*:

- the **traversal contract** (own-properties, the cycle/shared-object table, the
  external-widget test against `allWidgetsInStructure`) — §2 below;
- `@serializationTransients` (fields to skip) and the well-known singletons (`WellKnownObjects`) —
  §5, §4;
- the `rebuildDerivedValue(s)` derived-value protocol — §5;
- the native-type handlers' logic (Array/Date/Canvas, and the element kinds neither walker carries) — §6 — and the
  native-type DETECTION itself, factored into the one shared
  `NativeValueKinds` (`src/serialization/NativeValueKinds.coffee`) both engines consult.

Keeping this in one doc is what stops the two walkers from drifting silently.

---

## 2. The traversal contract (shared)

`src/duplication/Duplicator.coffee` walks an object graph cycle-safely:

- Each non-primitive encountered gets one **table slot**; a re-encounter emits a back
  reference (duplication: the memoized clone; serialization: a reference token). This is
  what makes shared substructure and cycles round-trip uniformly — e.g. an array shared
  between two properties is copied once and referenced twice.
- **`own` enumerable properties only** are walked (`Duplicator._cloneContentInto`). Inherited
  prototype methods/fields are not copied — the shell is created with
  `Object.create(Class.prototype)` so they come from the prototype.
- A property whose value is **DERIVED where it stands** (`NativeValueKinds.isDerivedAt`, the one
  predicate both walkers ask: a value answering **`rebuildDerivedValue`**, where its holder rebuilds
  it — a canvas 2D context beside the canvas it is drawn from, any other in a field its holder's class
  declares a save's transient — §5) is skipped by BOTH walkers. Only
  DUPLICATION regenerates it (`Duplicator._rebuildDerivedValues` asks the ORIGINAL's value to
  rebuild onto the clone). SERIALIZATION drops it and does not restore it — the field comes back
  `undefined`, so a derived value a restored widget still needs is rebuilt by that class (lazily,
  or in a restore's hook, §2's last paragraph). Canvas 2D contexts define `rebuildDerivedValue` on their
  prototype (they rebuild from their sibling canvas, `<name>Context` beside `<name>`) — and a
  rebuilt context is fresh and UNSCALED, so a primitive that draws through a context it holds
  lays the pixel ratio again itself (`CanvasWdgt.drawLine`); a class may also STAMP a no-op one
  onto a runtime-only object it keeps in a field it declares transient, to keep it out of both walks
  there (§5). Such a value anywhere else is a page object: a save refuses it, a copy keeps it by
  reference (`Duplicator._duplicate`).
- A property whose value is flagged **`keptByReferenceOnDeepCopy`** is kept by reference
  on duplication. Two kinds of class declare it: world-level shared singletons
  (`Wallpaper`, `WidgetFactory`, `WindowedApp`, `DataflowEngine`,
  `PreferencesAndSettings`) —
  which the serializer *independently* encodes as well-known `{"$wk"}` refs (§4, matched
  by identity, not by this flag) — and immutable value classes (`Point`, `Rectangle`,
  `ShadowInfo`, `TransformSpec`, `FormulaError`), which serialize as ordinary values
  (sharing round-trips via the identity-keyed object table). See
  `docs/architecture/immutable-value-classes.md` §4.
- A class's own **prototype** belongs to the PAGE, not to the copy or the file: both walkers
  recognise one (boot's `isAClassPrototype`, built on `classNamed`) before any other reading of
  it. Duplication shares it; serialization names it by its class (§4a). Asked first because a
  Widget-branch prototype is `instanceof Widget`, so the external-widget rule below would read it
  as a widget, and a non-widget one would be copied into an object posing as its class's prototype.
  (A class FUNCTION rides a copy uncopied, as every function does but a widget's injected method,
  which the copy compiles afresh — §5's Functions — and a save names it by its class too.) An inspector on a class has one as its subject, whatever opened it (a class button, a
  `__super__` row, a row of a class's Subclasses list, Inspect selection), and a class member's reference holds one (`ClassMemberRef.holder`).
  The code browser's VALUES are no class's prototype and no widget: the packages (`PackagesRef`), a package
  (`PackageRef`, its `name`), a category of a class (`CategoryRef`, its `holder` and its `name`, "all" `undefined`,
  which JSON drops and the class's default gives back) and a class's comment (`ClassCommentRef`, its `holder`) are
  ORDINARY records of their class, as a member's reference is, each `holder` the class's prototype by its well-known
  key (§4a); their classes are `meta-tools`', so a file holding one needs that lazy part first, which the pre-scan
  finds by the record's class name as for any lazy class (§9), a package's record then naming its own part for the
  same trip (`PackageRef.partsNeededByARecord`, §9), and that part's load brings the reflective layer with it
  (`meta-tools` reads the source text, parts.json `requiresSources`, §9). A restored packages, classes or categories list derives its rows
  at its first press (`ObjectListWdgt.objects` is transient, below), and a subject made afresh names the same thing
  as the one carried (`sameSubjectAs`).
- A `Widget` NOT in the **in-structure set** is **external**: duplication keeps the live
  reference (so a duplicate can stay wired to an outside widget); serialization cannot
  keep a live pointer, so this is where the well-known / error policy applies (§4). That is
  why an owner keeps no widget OFF its tree: such a widget is external to both walkers, so a
  copy would SHARE it with the original (and destroy it with whichever dies first) while a
  save refuses it. A frame's empty-state placeholder exists only while it is mounted
  (`FrameWdgt.defaultContents`; `widget-authoring-guidelines.md`).
- **A root's `parent` is the one external widget neither walker keeps.** Serialization writes
  `null` for a detach-root's parent (§4, rule 3) and duplication sets the clone's `parent` to
  `undefined` (`Duplicator._cloneContentInto`), so a copy comes back DETACHED, an orphan until
  its caller places it. The two Duplicate verbs place it two ways, both copying the FIGURE: the widget
  menu's (`Widget.duplicateMenuAction`) stands it free on the DESKTOP, and an inspector's Children list's
  (`Widget.duplicateBesideMe`) BESIDE its original in the same parent, at the place
  `Widget.copyPlaceBesideMe` answers (the next cell of a stack, by the copy's own copy of the spec; or free,
  where the parent's children stand where they are put); a free copy has ONE treatment,
  `Widget._standCopyFreeIn` — on top, unlocked from panels, added with no spec of its own, 10 px right of
  and below the original, its fractional situation re-recorded. Kept, it would point at a parent that does not hold it: the copy would
  answer `isOrphan()` false and `root()` the world, so resizing or destroying it would push layout
  into the original's tree, and code reading where it came from would read the original's place.
  A caller that carries a fresh copy away states where the pick-up starts instead
  (`ActivePointerWdgt.grab`'s `origin`: a template's copy starts where the template stands).
  Every `parent` the Duplicator writes is a structural link made outside `TreeNode._addChild`, so
  it is announced as `_addChild` announces one (`WorldWdgt.noteStructureChange`): a tree derivation
  cached while the walk links its widgets (`root()`, which caches on every ancestor it climbs) would
  otherwise be read again, stale, once the copy is whole (the settle leg's
  `CACHED_DERIVATION_DIVERGED` rider catches exactly that). The per-widget hooks
  (`alignCopiedWidgetTo*`, `_reactToBeingCopied`, `_afterCopyOrRestore`) run once the WHOLE copy is built — every widget
  linked, before the caller places the copy — in the order the walk finished the objects (a child
  before its parent), and each shell joins its classes' instance sets only then too (the
  Duplicator's Note 3), so a copy refused part-way leaves no half-built widget registered or
  aligned anywhere.
- **The in-structure set is the ARROW-CONTRACT closure, one computation for both walkers**
  (`Widget.allWidgetsInStructureForCopy`, reference-widgets plan §4.4): the root's subtree
  PLUS, through every in-structure icon that presents as content
  (`ShortcutWdgt.representsContents`), the referent's whole figure, recursively
  (visited-set fixpoint — folder-in-folder filings make cycles constructible). An ARROW'D
  shortcut's referent stays external — a copy shares it, and a save of it errors (no
  cross-file identity; BACKLOG). The contributed referent figures are placed by policy:
  `fullCopy` files each fresh copy to the SHELF
  (`Widget._fileCopiedReferentFiguresToShelfNoSettle`, via `Duplicator.cloneOf`);
  serialization encodes each as a **detached embedded second root** (parent `null`, like
  the envelope root — `_buildObjectTable`'s `detachRoots`) and the restore homes it to the
  shelf in `ShortcutWdgt._afterDeserialization` (attached-in-truth guarded, so a
  world-snapshot restore — where the shelf is itself a serialized root — is a no-op).
- **An ephemeral overlay and the text caret are LEFT OUT of a copy or a save of what they
  stand in** (`Widget.isLeftOutOfCopiesAndSaves`, which answers `isEphemeral()` and which
  `CaretWdgt` answers true). Both are the WORLD's, standing under a parent — for its place, its
  plane and its clip — and no part of it: an EPHEMERAL overlay is built by a reconciler from
  live state (a pin-out label, `PinoutsOverlay.reconcile`; the drag's dwell ring and its label,
  `WorldWdgt.addDragAffordanceWidgets`; a held tool's feedback, `WorldWdgt.reconcileToolFeedback`, rig check
  `stretchable.toolFeedbackLeftOutOfSaveAndCopy`; the tooltip a rest has earned,
  `WorldWdgt.reconcileToolTip`),
  and the CARET is the world's one edit, parked under the
  edited text's parent (`WorldWdgt._editTearingAndAddingCaretWith`; `world.caret` is the only
  field that holds it). Two more answer it the same way, each a moment of one gesture standing
  on what the gesture acts on: an open stroke's MARK, its surface's child until the stroke's
  release takes it into a drawing's painting or keeps it, a widget, on any other surface
  (`MarkWdgt.isLeftOutOfCopiesAndSaves`, true while its stroke is open; [`paint.md`](paint.md) §2, "the open
  mark"; rig check `stretchable.openMarkLeftOutOfSaveAndCopy`), and a document item's drag GRIP
  (`ItemGripWdgt`). Such a widget is not in the in-structure set — the closure above and a
  world snapshot's roots (§11) take every subtree as a copy or a save carries it,
  `TreeNode.subtreeCarriedByCopiesAndSaves` — and the one link that reaches it, its parent's
  `children`, is walked without it (`TreeNode.childrenCarriedByCopiesAndSaves`, which
  `Duplicator._clonePropertyInto` and the Serializer's `encodeOwnProps` read: `children` is the
  tree's other structural link, as `parent` is). So a container copied, saved or caught in a
  world snapshot while a text in it is being edited carries no caret, at whatever depth the
  text stands — a rotated text's own copy included, whose caret stands in its transform island
  — and neither walk touches the original: its edit goes on. A caret that travelled would join
  the stepping widgets (the copy's aligners, a record's `memberships`) and outlive the edit
  (`world.stopEditing` ends only `world.caret`), a caret the world hands no key. The rule is asked of the CHILDREN a walk meets: a copy or a save whose ROOT
  is such a widget carries it (no gesture makes one: the pointer never lands on a caret or an
  overlay), and a field holding one would meet the external-widget rule above (none does). The
  edited TEXT travels as it stands, with the text typed so far and its
  selection marks (`docs/BACKLOG.md` files the marks: a copy shows a selection no edit owns), and
  without its undo history ("A history is left out", below).
  ⚠ The halo's temporary handles (`world.temporaryHandlesAndLayoutAdjusters`) are a third kind
  the world keeps under a widget, and they answer false: a press anywhere but on one destroys
  them (`ActivePointerWdgt.destroyTemporaryHandlesAndLayoutAdjustersIfHandHasNotActionedThem`),
  so no gesture copies or saves a widget wearing them. Checks:
  `SystemTest_macroMidEditCopyAndSaveCarryNoCaret` (a person's Duplicate and Save to file…
  mid-edit, and the load of that file) and the rig's `midEdit.*`,
  `overlay.nestedHighlightLeftOut`, `spreadsheet.roundtrip.midBarEditCarriesNoCaret`,
  `world.midEdit.snapshotCarriesNoCaret` and `world.ephemeral.nestedExcludedFromSnapshot`
  (`serialization-roundtrip-headless.js`).
- `instanceNumericID` is never copied (clones get fresh identity — §7).

The constructor is **never re-run** on a clone/restored shell (`Object.create` of the
prototype). A class needing a fixup afterwards answers a hook, three of them, each asked through `?()`:
`_afterCopyOrRestore`, which BOTH walkers call, for what the class builds again the same way however
it was re-made (the dataflow edges a toolbar, a menu row or a sheet subscribes, an inspector's split
grip); `_reactToBeingCopied`, the Duplicator's own, for what only a copy owes (a viewport ends a scroll
step bound to the original; an island drops the buffer it was copied with); `_afterDeserialization`,
the Deserializer's own, for what only a restore owes (a viewport's re-layout in a world that is
otherwise settled; a content icon homing its referent). Each walker calls its own hook, then the
shared one. A class whose two rebuilds are one states the shared hook and neither of the others: two
hooks with one body are how one of them gets forgotten. Each of the four classes' hooks is held on both
sides: its copy by a suite test of a copied inspector, toolbar, menu or sheet, its restore by the rig
(`world.inspector.*`, `spreadsheet.roundtrip.*`, and, asked of the engine since a restored widget that
subscribed nothing still answers a read rightly, `world.toolbar.subscribedAfterSnapshot` and
`world.pinnedTextMenu.rowSubscribedAfterSnapshot`).

---

## 3. Envelope format

The serializer replaces the old JSON-lines-with-comments format with a single versioned
JSON document. One table entry per non-primitive (so sharing/cycles keep working):

```jsonc
{
  "format": "fizzygum",
  "formatVersion": 1,
  "kind": "widget",                  // or "world" (the whole-world snapshot, §11)
  "savedAt": "…",                    // informational
  "build": "…",                      // build stamp, informational
  "root": 0,                         // index into objects
  "objects": [
    { "class": "FrameWdgt", "iid": 1, "memberships": [],
      "props": { "labelContent": "my window", "parent": null,
                 "children": {"$r": 3}, "color": {"$r": 7} } },
    { "class": "$Array",  "items": [ {"$r": 4}, {"$r": 5} ] },
    { "class": "Color",   "rgba": [248, 248, 248, 1] },
    { "class": "$Date",   "ms": 1783122262571 },
    { "class": "$Canvas", "w": 300, "h": 200, "pr": 1, "data": "data:image/png;base64,…" },
    { "class": "$Object", "props": { … } },
    { "class": "$Map",    "entries": [ [k, v], … ] },
    { "class": "$Set",    "items": [ … ] }
  ],
  "world": { … }                     // kind:"world" only (§11)
}
```

- **References are structured values, never in-band strings** — this is what fixes the old
  format's silent corruption of any user string starting with `$`. The reference
  forms (§4) are `{"$r":n}`, `{"$wk":key}` — a well-known object, or a class or a class's
  prototype named by its class (§4a) — `{"$src":coffee}` — a widget's injected method, only
  ever a property of that widget's record — `{"$num":text}` — a number JSON cannot write as itself (below) —
  (plus `{"$ext":id}`, the token
  the tolerant `onExternalPointer:"record"` mode emits — resolvable by unique-id on restore,
  but no shipped caller selects that mode). A plain JSON object as a *value* is always a table
  slot (`$Object`), so a `props` value is unambiguously one of the reference forms by
  construction; plain user strings need no escaping. A load refuses up front any other object where a
  reference goes (§11), so no form a build does not know is ever read as undefined in silence.
- **A number is written as itself unless JSON cannot write it as itself**: `JSON.stringify` writes NaN and ±Infinity
  as `null` and -0 as `0`, so those four ride as `{"$num": "NaN" | "Infinity" | "-Infinity" | "-0"}` — wherever a
  record holds a number that can be any number: a reference, a `$Date`'s `ms` (an invalid date's is NaN), a `Color`'s
  `rgba` (the integers the format keeps — an `iid`, a `$Canvas`'s size and ratio — are integers by construction).
  `Serializer.NUMBERS_JSON_CANNOT_WRITE` is the one list; `Serializer.numberRef` writes by it and
  `Deserializer.numberFrom` reads by it. A load refuses up front (`_envelopeShapeProblem`) a `{"$num"}` naming any
  other text, and a `$Date` time or `Color` component that is no number (a `Color` keeps four); a save never
  writes one: a colour's components are normalized in one place (`Color._channel` and `Color._alpha`, which the
  constructor and `create` before it keys both read), a colour written into after it was made is refused by the save
  (`Serializer._colorComponentsProblem`), and a `$Date`'s time is read through `Date`'s own `getTime`, so it never
  writes what the load refuses. `Color.create` keeps no -0 (its
  cache key reads -0 and 0 as one colour), so a save's bytes do not depend on which spelling minted a colour first.
- **Native types carry `$`-prefixed class tags** (`$Array`/`$Date`/`$Canvas`/`$Object`/
  `$Map`/`$Set`). User class names are CoffeeScript identifiers and can
  never collide with a `$`-prefixed tag.
- `Color` keeps a compact `rgba` form, restored through the `Color.create` factory so
  immutable-color dedupe is preserved.
- `iid` records the original `instanceNumericID` (informational for `kind:"widget"`;
  restored for `kind:"world"`). `memberships` records world-set membership at save time
  (§5), as markers from ONE table both directions read, `Serializer.WORLD_SET_MEMBERSHIPS`
  (marker → world Set field, each with its verdict on what the re-registered machinery reads); a
  marker outside it makes the envelope malformed, refused up front (`_envelopeShapeProblem`) —
  so before a world load's teardown — rather than dropped by the restore.
- Output is **deterministic** given identical world state (the serializer touches no ID
  counters — §7). A `prettyPrint` option indents for humans/diffs.

---

## 4. Reference policy

At serialize time each encountered object is classified, in order:

0. **A class, or a class's own prototype** → `{"$wk": "class:<Name>"}` /
   `{"$wk": "prototype:<Name>"}` (§4a), asked before every reading below — a class function would
   otherwise meet the function policy (§5) and a Widget-branch prototype the widget rules.
1. **In-structure** (a widget in the arrow-contract closure — §2, or any non-widget
   reached by the walk) → table slot, `{"$r": n}`.
2. **Well-known** → `{"$wk": key}`, via `WellKnownObjects` (§4a).
3. **A detach-root's `parent`** → `null` — the envelope root plus any embedded referent
   figures the closure contributed (duplication's twin: a copy's roots come back detached, §2).
   Deserialization returns the root *detached* (the
   caller — menu action / drop handler / snapshot loader — decides where to attach it);
   an embedded referent figure restores detached too and is homed to the shelf by
   `ShortcutWdgt._afterDeserialization` (§2). One shape is refused up front: an icon saved
   from INSIDE the container it presents (`buildEnvelope`'s ancestor guard) — the file
   would have to embed its own root's ancestor as a detached sibling.
4. **Anything else** → **`SerializationError`** (§8) carrying the root, the full property
   path to the offending reference, a description of the offender, and remediation hints.
   An options bag `onExternalPointer: "throw" (widget default) | "capture" (world default) |
   "nullify" | "record"` supports tolerant callers. `"capture"` pulls the off-tree widget into
   the table as its own record — this is what the world snapshot uses (§11), and why a settled
   snapshot contains no `{"$ext"}` at all. `"record"` emits `{"$ext": id}` for same-world
   re-linking (resolved by unique-id on restore) and `"nullify"` writes `null`; neither has a
   shipped caller today.

Function-valued own properties are handled by the function policy (§5), not this
classification — except a CLASS, which step 0 names by its class before the function policy is
asked. Transient fields (§5) never reach classification at all, and neither does a widget left
out of copies and saves (the caret, an ephemeral overlay — §2): its parent's `children` are
encoded without it.

### 4a. WellKnownObjects

`src/serialization/WellKnownObjects.coffee` is a two-way symbolic registry for the
singletons present in every world: `world`, `hand`, `wallpaper`, `widgetFactory`,
`dataflow` (the `DataflowEngine` — a shipped product collaborator; its edge index is
derived/disposable and never serialized), `bin`, `shelf`, `preferences`, and
`app:<ClassName>` per windowed-app singleton.

- `WellKnownObjects.keyFor(obj)` → symbolic key or `undefined`.
- `WellKnownObjects.resolve(key)` → the live object in the **current** world, or `undefined`
  when that singleton is absent (a world with no wallpaper yet). A key that names a CLASS — an
  `app:` key, a class key (below) — naming a class this page lacks THROWS, in the words
  `Deserializer.instantiate` uses for a record of such a class (`SerializationError.forMissingClass`),
  and both file openers refuse such a file before anything is built (§9). So does a key no build
  writes — `Deserializer._envelopeShapeProblem` refuses a file carrying one up front
  (`WellKnownObjects.isKnownKey` over `Deserializer.wellKnownKeysIn`, which reads a key only where the format puts a
  reference — a record's references, never a props container, whose own keys are property names; an `app:` or class key with no
  name after its prefix is one).

**It is lazy, not snapshotted.** Keys resolve against the live `world` on demand rather
than from a boot-time map. This is boot-order-safe (bin/apps are built after the
world) and — crucially — correct for cross-session restore: a key binds to the *new*
session's singletons, not to a stale map. The per-world singletons are matched by identity
against the live world, through ONE table (`WellKnownObjects._liveSingletons`: `world`, `hand`,
`wallpaper`, `widgetFactory`, `dataflow`, `bin`, `shelf`, `preferences`) that `keyFor` matches by
identity and `resolve` looks keys up in, so those classes declare no marker. The class marker
`wellKnownKey` remains only for the family the table cannot list because its key carries a name:
`WindowedApp`'s `"app:" + @constructor.name`. A marker the table does not know is refused at save,
and a key no build writes is refused at load (an envelope shape problem, before a world load's
teardown).
`WellKnownObjects.resolveApp(className)` completes the `app:` branch: it resolves the name through
boot's `classNamed` (a key is a name read out of a file, so one naming a native global or an inherited
property of `window` is no class, and throws like any class this page lacks — never `new`-ed), refuses a
class that is not an app (`WellKnownObjects.isAppClass`: a class whose instances a save writes as that very key,
through their `wellKnownKey` — a load accepts exactly what a save writes, and core names no app-kit class;
the file openers refuse such a key up front, `Deserializer.whyItCanNeverBeRestored`, so `app:WorldWdgt` never
runs a constructor that makes itself `window.world`; a launcher's lazy click asks the same of the app name
it carries, `AppLauncherWdgt`), `new`s the named app — a `WindowedApp` subclass, or the stateless base itself —
and MEMOIZES one instance per class
(`@_appSingletons`), which is safe because such an app is a stateless config holder — its one
window lives in the world's app-window registry (`world.appWindows`, keyed by class name), not on the app (§11).
A class made at run time that is forgotten (§12: a person's Remove of it, a load whose world does not define it) has
its singleton let go of (`WellKnownObjects.forgetAppSingletonOf`, asked by the one forget, `Class.forgetMadeAtRunTime`),
so a class made under its name later is handed one of its own. ⚠ A person's Remove leaves `world.appWindows` as it
is (a load's teardown has cleared it before any forget): a window an app class made here opened as its one window —
where nothing a save writes holds the app object itself, which the Remove's press would count — stays registered
under the class's name, a storage root a save still carries, and the window a class made under that name later would
bring forward at its launch (`WindowedApp._launchNow`) instead of building its own.

**The class keys.** A class, and its own prototype, belong to the PAGE rather than to the
world: every page holding the class has them. A widget pointing at one (an inspector on a class
has its prototype as its subject, which a class button, a `__super__` row and Inspect selection open; a class
member's reference holds it, `ClassMemberRef.holder`; and an inspector can be opened on a class function too) writes `"class:<Name>"` / `"prototype:<Name>"`, and the load
binds the key through `classNamed` to the LOADING page's class, with the file's class-scope edits
replayed onto it first (§12). A record of the prototype's members
would restore as a fake instance, and its methods have no source a file can carry.
- `WellKnownObjects.classKeyFor` answers the two keys, and `keyFor` asks it FIRST, before the
  singleton table and the `wellKnownKey` marker: a marker that is a METHOD is read through the
  prototype chain, so a `WindowedApp` subclass's prototype would otherwise answer its `app:` key
  and load as the app's singleton.
- A KEY THAT NAMES A CLASS MUST RESOLVE. A class key or an `app:` key naming a class the loading
  page cannot provide is REFUSED, never left undefined: the widget holding it would have nothing to
  show, edit or launch (an eager launcher whose app is undefined throws on its first click).
  `WellKnownObjects.resolve` throws in `Deserializer.instantiate`'s words, and
  `Deserializer.whyItCanNeverBeRestored` refuses such a file at either opener before anything is
  built, reading its names from `Deserializer.classNamesIn` — the ONE list of the classes a file needs,
  record classes and both kinds of key, which the lazy-part pre-load reads too (§9), so a class a
  lazy part provides is loaded before the restore rather than refused.
- A BUILT-IN class's prototype (a number's `Number`) is not a Fizzygum class, has no key, and is
  refused like any other unrecognized value. So an inspector's class button holds no
  class at all: its face is the class's name, and its press asks for the class (`InspectorWdgt._classAbove`).

The link is symbolic and reconstructable — it preserves identity, which a bare opaque
`"$EXTERNAL"` marker cannot.

---

## 5. How a class declares what NOT to serialize

The routine way to keep a field out of a saved file is a class-body declaration, additive and
inherited (merged up the chain like the codebase's other class-body conventions):

```coffee
class Widget extends TreeNode
  @serializationTransients: ["lastTime", "backBuffer", …]  # skipped at serialize; a copy carries it
class PanelWdgt extends ClippingWdgt
  @copyTransients: ["_history"]                            # skipped by a copy, and so at serialize
```

TWO lists, by how far a field travels, and a class names a field in ONE of them. `@copyTransients` is
the field no walker carries: a copy leaves it out and its class rebuilds it (or it is a moment that
means nothing on another widget), and what a copy, made in the page beside its original, cannot
carry, no file can, so the Serializer skips it too. `@serializationTransients` is the field only a
save leaves out: a copy carries it (deep-copied, or rebuilt by the Duplicator's own mechanisms, below).
The Duplicator never reads the second list to skip a field, which is why the first exists.

DERIVED STATE needs no declaration: the serializer also skips every field `Widget.isDerivedStateField`
names — the version-keyed cache pairs (`cached<X>` + `check<X>Cache`), `childrenBoundsUpdatedAt` and the
island a widget's last-painted records are on, `_islandBufferSource*` — the ONE rule the Duplicator (never copies one) and
`WorldInventory` (never counts retention through one) read too, so a new cache is covered by being
NAMED like one.

- **The reader** is `Serializer.transientsForClass(klass)` — a Set over boot's
  `classStaticListMergedUpTheChain` of BOTH lists (`src/boot/globalFunctions.coffee`),
  THE one merge of a class-level list declaration up the class chain; the build's gates read the same
  two lists off the source through `buildSystem/lib/save-transients.js`, whose self-test holds it to
  the Serializer. **A
  subclass declares its OWN fields and nothing else**: the merge is the rule, so re-stating an
  ancestor's entry is duplication, and a subclass can never drop one.
  ⚠ **The chain to walk is `__super__`, not `Object.getPrototypeOf`** (boot's `superclassOf`). This
  tree does not use ES class inheritance: `extend` (`src/boot/globalFunctions.coffee`) COPIES the
  parent's statics onto the child and links them only through `child.__super__ = parent.prototype`.
  That copy-down is why a subclass declaring NOTHING inherits the list correctly, and why a
  subclass's OWN list would REPLACE everything above it under a prototype-chain walk (the chain shows
  no parent there, so such a walk returns the one declaration it can see), and why the merge reads
  each class by `hasOwnProperty` and walks on past it. Silent by construction: it fires only on the
  classes that declare, and only on fields those instances happen to own. The rig check that holds
  the merge is `transients.inheritedMergedNotReplaced` in
  `../Fizzygum-tests/scripts/serialization-roundtrip-headless.js` — it serializes a self-declaring
  class and asserts an INHERITED transient is absent from the record.
- **A raster that is CONTENT, not a render cache, rides the save under a name of its own.** The
  back buffer is a `Widget` transient — on almost every widget it is a cache the next paint
  re-derives — and a subclass can never drop an inherited transient. A plain `CanvasWdgt`'s raster
  stops being a cache the moment something draws on it (`drawLine`, `clear`): from then on it is the
  only copy of the drawing. So `CanvasWdgt` also holds that same canvas object as `drawnRaster` (not
  transient: one `$Canvas` record, the object table being identity-keyed), set only by those two
  draws, so a canvas nothing has drawn on — and every subclass whose raster IS a cache — costs a file
  nothing; a restored canvas takes it back as its back buffer at its first paint. FizzyPaint's
  `StretchableCanvasWdgt` keeps its painting in a separate content field
  (`behindTheScenesBackBuffer`) and rebuilds that painting's context in `_afterDeserialization`; its open step
  (`_openStep`, `_openStepDamage`), its undo history (`_history`, the `UndoHistory` every panel keeps, here of
  steps of pixels: [`paint.md`](paint.md) §9) and the two flags on what it
  shows (`_shownIsStale`, and `_paintingMayStillArrive`, which its `_afterDeserialization` sets because the
  painting's `$Canvas` decode lands after the restore and tells it nothing: [`paint.md`](paint.md) §1) are in
  its `@copyTransients`, so a loaded or copied drawing has no step open and
  nothing to undo, and redraws what it shows from its painting (a loaded one at every paint until its painting
  next changes, the rig's `stretchable.showsItsPaintingOnceDecoded`), while the original keeps its history (the rig's
  `stretchable.historyLeftOutOfSaveAndCopy`, and `SystemTest_macroAReloadedDrawingHasNothingToUndo`). The
  record states the pixel ratio its physical pixels were made at, and the restore resamples a record
  made at another ratio to the loading page's (§6), so a drawing — and a FizzyPaint painting, whose
  paint tools lay the page's ratio on it — comes back at its own logical size and takes the next
  stroke where a fresh one would. Rig checks: `canvas.drawnRasterRoundtrip`,
  `world.drawnCanvasSurvives`, `canvas.duplicateDrawsAtPixelRatio`, `stretchable.paintableAfterRestore`,
  `canvas.crossRatio.2to1`/`.1to2` (through the file opener), `stretchable.crossRatio.2to1`/`.1to2`,
  `canvas.crossRatio.2to1to2KeepsPlace`, `pinnedMenu.crossRatioIcons.2to1`/`.1to2` (three SWCanvas
  pages pinned to ratios 2, 1, 2 whatever the run's `--dpr`) (`serialization-roundtrip-headless.js`)
  and `file.drawnCanvasPixels` (`serialization-file-roundtrip-headless.js`).
- **A kept mark carries its STROKE, never its picture.** A `MarkWdgt` is a `CanvasWdgt` whose raster
  is a CACHE: what its stroke lays, laid again from the fields a save and a copy carry (its points,
  release point, seed, the ink of its press, its pen's size as made, its made box and grid, what
  its reads answered it (`pixelAt`'s colours and a fill's runs) and the paper it read: [`paint.md`](paint.md) §3, "What a kept mark keeps").
  Its raster, the reach mask read off it and every field of a stroke being laid or laid again are in
  its `@copyTransients`, and it never writes `drawnRaster`, so a
  loaded or copied mark lays its stroke again at its first paint or hit test, at its box as it stands
  and with the paper of what holds it then. Rig check: `mark.strokeKeptAfterSaveAndCopy`
  (`serialization-roundtrip-headless.js`); test `SystemTest_macroAMarkSurvivesASaveAndACopy`.
- **A history is left out.** Every keeper of an `UndoHistory` names it in
  its `@copyTransients`, so a loaded or a copied keeper has nothing to undo and the original keeps its own. A
  surface's, `PanelWdgt._history` (the steps a
  person took on the surface, each naming a widget made, placed again, moved or deleted there and the place an undo
  or a redo gives it, [`paint.md`](paint.md) §3, "The undo of what is made, moved and deleted on a surface";
  a drawing's steps of pixels are in the same field):
  the widgets themselves ride the save and the copy as the surface's children. Rig check:
  `panel.markHistoryLeftOutOfSaveAndCopy` (`serialization-roundtrip-headless.js`). A text's,
  `StringWdgt._history`, with the state it stands at (`_stateKept`) and its count of edits (`_edit`): a copied or a
  loaded text reads as the original and starts with nothing to undo. Test:
  `SystemTest_macroACopiedOrLoadedTextHasNothingToUndo`.
- **A widget keeps no memo of its back buffer.** The back buffer is a `Widget` transient, so a field
  recording what was painted INTO it — the size an image was last painted at, a background already laid —
  rides a save that the raster it describes does not, and the restored widget meets a fresh, unpainted raster
  beside a memo claiming the paint is done, and skips it. Ask the raster instead:
  `CanvasWdgt._createRefreshOrGetBackBuffer` hands over a NEW raster exactly when there was none (built,
  restored) or the size changed, so a widget whose raster is a cache compares its back buffer before and after
  `super` and paints on a new one — or paints unconditionally where that is cheap. The gate is
  `buildSystem/check-back-buffer-memos.js` (`lint-and-static-checks.md` §3): every field a back-buffer
  builder writes is a transient of the class chain or is declared `# saved-content:` (today only
  `CanvasWdgt.drawnRaster`); it reads every part, shipped in the profile being built or not, and is blind to a
  memo written outside the builder's reach (an onload closure).
- **An element the page loads is a page fact, derived from its holder's own path.** An image or a video
  is what THIS page fetched from a path; a record of it could only say where the saving page found it (an
  absolute `file://` path, a `blob:` URL that dies with its session), which is nowhere the loading page
  need be. So no file carries one and no copy shares one: the holder keeps the path in a field (the truth),
  declares the element (and any flag about
  its load, `imageLoaded`) in `@copyTransients`, and re-makes the element from the path — with its
  load handlers — after a restore and after a copy (`_afterCopyOrRestore`, the hook both walkers call). The
  Serializer has no element encoder and REFUSES an element in a field that is not a declared transient,
  with a remediation stating this rule; the Duplicator leaves such a field `undefined` for the holder's
  hook (§6). A restore that re-makes an element completes when it has arrived: a hook that starts a load
  answers its promise and `whenReady` awaits it (§9) — a hook reporting no load must not end on an
  expression that yields a thenable (CoffeeScript returns the last one). A video made again plays from its
  beginning. The gate is `buildSystem/check-page-loaded-elements.js` (`lint-and-static-checks.md` §3):
  every field a class assigns an element (`new Image`/`new Audio`/`document.createElement` of an img,
  video or audio) is a transient of the class chain, and the chain defines both hooks; an element made
  into no field says why with `# page-element-not-held: <reason>` (today only the Deserializer's
  `$Canvas` decoder image). It reads every part, shipped in the profile being built or not. No class holds a
  page-loaded element today; the rule and its gate stand for the next one that does.
- **A live canvas object a class caches in a field is a transient.** A gradient, a pattern or a
  canvas a paint keeps has no file encoder; declare the field and let the paint rebuild it after a
  restore, and stamp it with the code's version (`widget-authoring-guidelines.md` §4.5) -- or keep
  nothing, as the gradient icons do. The rig's `world.everyAppSnapshot.*` checks open every app
  the desktop offers, paint it, and save the world, refusing a save that throws or that carries a
  record of a browser-native class — which is what an undeclared cache produces on the two backends.
  ⚠ They see only what an app's FIRST paint reaches: a tool below a toolbar's fold builds no render
  state to trip on.
- **Derived values** keep the `rebuildDerivedValue` protocol (canvas 2D contexts, and the
  runtime objects a class stamps with a no-op rebuild): both walkers SKIP a value DERIVED where
  it stands, and only duplication rebuilds it on the copy; after a restore its holder rebuilds
  it, lazily, as a fresh widget builds it (or in a restore's hook). Whether a
  value is derived is asked of its PLACE, in one predicate both walkers share
  (`NativeValueKinds.isDerivedAt`): where its holder rebuilds it — a canvas context beside the
  canvas it is drawn from, held as `<name>Context` next to that canvas `<name>` on the same holder
  (where its rebuild reads the canvas from — the SWCanvas context holds no `.canvas` to ask); a
  stamped runtime object in a field its holder's class declares a save's transient (a 3D
  pane's runtime, `FridgeMagnets3DCanvasWdgt._keepTransient`, which names the field it fills and
  reports one where the value is not derived — `TRANSIENT_FIELD_UNDECLARED`, a gate token: kept there,
  the object would be shared by every copy). Anywhere else such a value is a page
  object like any other: a save refuses it (`SerializationError`, one remedy for every kind), a copy
  keeps it by reference — an inspector on one (a world inspector's `worldCanvasContext` row, a 3D
  pane's `transforms` row double-clicked) duplicates inspecting the same value and refuses a save
  until it is closed. The rig's `inspector.onACanvasContext*`, `inspector.onAPaneRuntimeValue*` and
  `paneRuntime.derivedInThePanesOwnFields` hold it.
  - ⚠ **The two mechanisms do NOT cover each other** (2026-07-08 SW3D-port incident, ~1 h):
    `@serializationTransients` SKIPS a field for the FILE Serializer only. The in-memory
    **Duplicator** never skips a field for being declared there — it reads the declaration only
    through `NativeValueKinds.isDerivedAt`, to place a stamped value (below) — and its coverage
    comes from eight mechanisms of its own:
    a class's `@copyTransients` (merged up the chain like `@serializationTransients`): the fields
    LEFT OUT of the copy (the clone holds none of its own), each coming back its class's own way — a sheet's cell
    records' four derived fields, which the copied sheet recommits (`_afterCopyOrRestore` marks every cell
    stale; the next drain computes each value), so a formula's value of a type no copy carries (a
    RegExp, an Error) never meets the copier (the Duplicator's Note 5); an inspector's object list's objects
    (`ObjectListWdgt.objects`: what it lists is never its own),
    which no hook rebuilds: a copy, as a restore, derives them at its first press and honours a row only while it is
    true (`ObjectListWdgt.chooseRow`; the rig's `inspector.childrenViewCopiesNoListedObject` and
    `world.inspector.childrenViewSurvivesSnapshot`). It is the class's statement,
    field by field, never a blanket rule: a save's transients come back by a load's paths
    (`_afterDeserialization`, the stepping loop's re-seed) or at their holder's first use, and a copy runs other hooks;
    a NAME-convention skip in `_cloneContentInto` (the version-keyed cache pairs
    `cached*`/`check*Cache` plus `childrenBoundsUpdatedAt`, and the island a widget's
    last-painted records are on, `_islandBufferSource*`), the `rebuildDerivedValue` skip-and-rebuild of a value derived
    where it stands (`NativeValueKinds.isDerivedAt`), `keptByReferenceOnDeepCopy`, a value
    answering `rebuildDerivedValue` standing anywhere but where its holder rebuilds it kept by
    reference (`_duplicate`), the
    `alignCopiedWidgetTo*` world-set aligners, a widget's injected method compiled afresh on the copy
    (`_compileInjectedMethods`), and the per-class hooks (`_reactToBeingCopied`, then `_afterCopyOrRestore`). A property covered by none of these gets
    deep-copied — and a runtime-only object there is REFUSED by the Duplicator's closed set, as the
    save's refuses it: the walkers' one refusal (`SerializationError`, direction "copy": "Cannot copy: a
    value of an unrecognized type (…) cannot be copied", naming its root and the path to the field holding
    the value, as a save's refusal does, with `SerializationError.UNRECOGNIZED_TYPE_REMEDY`,
    the remedy both walkers give, which a class author meets by making the value one its holder
    rebuilds — the Fix below), which `Widget.fullCopy` throws on (a `SerializationError` is a `Refusal`) and
    a person's copy gesture says beside the hand (`Refusal.saidBy`); the copy is built WHOLE before
    any of it reaches the world (the Duplicator's Note 3), so a refusal leaves no half-built widget
    registered or aligned (its shells did take fresh IDs). ⚠ A BUFFER there is not refused:
    it is data, copied silently (`_copyBuffer`), so a view onto a runtime object's buffer kept in an
    undeclared field leaves the copy holding a private copy of the original's bytes, which the copy's
    own rebuilt runtime never sees. **Fix: stamp a
    no-op `rebuildDerivedValue` on the runtime-only object itself AND list its field in
    `@serializationTransients`**: the stamp marks a value its holder rebuilds, the declaration
    names the field where it does, and the two together make it derived THERE (skipped by the
    copy and the save); the stamp alone makes it a page object everywhere (kept by reference by
    a copy, refused by a save), the declaration alone covers only the save.
  - **Declaring a new transient therefore means deciding BOTH sides.** For the serializer:
    list it. For the Duplicator: pick the coverage — skip / rebuild / align / share / or
    field-copy WITH a stated reason it is safe on a clone; every current family carries
    that verdict as a comment at its declaration. Two rules of thumb from walking all of
    them: a per-frame field consumed by the flush must be either provably flush-cleared
    (`hasDirtyDescendant`, the damage-rect indices) or Duplicator-dropped (the island a
    widget's last-painted records are on); and a field a constructor seeds must be COPIED or re-seeded
    lazily, because clones and restored shells never run the constructor (`lastTime`: the
    serializer drops it and the "stepping" membership marker still re-registers the
    restored widget, so the stepping loop re-seeds it on first sight — without that, a
    snapshot-restored throttled stepper never stepped again).
- **Functions**: for an own function-valued property `foo` —
  - if `foo` holds a CLASS → `{"$wk": "class:<Name>"}`, named by its class (§4 step 0, §4a), asked
    before everything below;
  - else if the owner's class takes injected methods (`Serializer.classTakesInjectedMethods`: its
    instances answer `injectProperty` — a widget's, and a non-widget's that services the instance edit
    protocol, which therefore carries `{"$src"}` the same way)
    and the function has a kept source that spells a function literal (a user-injected method: the
    injection's one body, `Widget.injectPropertyInto`, keeps the
    CoffeeScript WITH the function it compiles — a weak store keyed by the function, read
    through `Widget.keptSourceOf`, written through `Widget.keepSourceWith`, its one writer — and only
    for a function it MAKES, a txt that IS one function
    literal (`Widget.spellsAFunctionLiteral`, read off the lexer's tokens); a txt naming one, `@f`,
    keeps nothing, so the function it names keeps the source it has, or none; and a txt with a
    statement after its function is stored by no edit — an object's or a class's member edit
    refuses it like a compile error, `Widget.refuseCodeAfterAFunction` — since
    every load and copy compiling it back would run that statement again) → serialize
    `{"$src": <source>}`; restore recompiles it with `injectProperty` on the owning object. The save
    asks the load's own test of a `{"$src"}` (`spellsAFunctionLiteral`) of the kept source too, so it
    never writes one its load refuses: a kept source that spells no function literal is refused below
    by the member's name. A COPY
    does the same, asking the same test (`Duplicator._compileInjectedMethods`): each injected method
    a widget's own field holds — a `@serializationTransients` one too, which the save drops and a copy
    keeps — is compiled afresh on the copy, so a fat arrow (`=> @x`), bound to the widget that
    compiled it, binds the copy instead of running on the original. The member is named by key in
    the program that injects it (`Widget.propertyAssignmentSource`), so a renamed member whose name
    is no identifier (`my method`) compiles too.
    The source is the FUNCTION's, never a field beside it, so it describes the function the
    field holds now: a function a run assigned (`@foo = -> …`) keeps none and is refused below,
    and a class keeps its members' sources on its meta-object (§12). That
    is the one place a save writes a `{"$src"}`, so a file holding one anywhere else is refused
    up front (§9).
  - else if `foo` is in the class's transients → dropped; the class recomputes it (e.g.
    a calculating node compiles its `_formula` again from its text; a viewport's gesture scroll
    step, `_scrollStep`, simply stops, which is correct for a settled restore — its class `step` runs
    it, so a drag-scroll never leaves a `step` of the viewport's own, and one saved mid-gesture leaves
    the stepping set its `stepping` membership restored it into, in its `_afterDeserialization`).
  - else → `SerializationError` with the property path (never a silent drop). No text restores such a
    function faithfully — a closure over a run's locals, a native, a class member's body — so this is
    where a function a person's RUN left in state (`@f = -> 42`, `Widget.evaluateString`) ends: the
    refusal names the widget holding it, and its remedy names the person's gestures first — for a
    function held directly in a widget's field, an inspector's Remove, or its member editor's Save as
    CoffeeScript, which keeps the source and rides as `{"$src"}`; for one held deeper (in an array,
    a Map, a Set or a plain object), the Remove of the field that follows the last widget its path
    names — then the class's (`@serializationTransients`, for a field its own code sets). A
    function in a slot has no property name, and is "a function" at its path. The rig's
    `world.saveRefusal.*` hold the three.

**The declarations whose REASON is not obvious from the field name:**

| Class | Transients | Why |
|---|---|---|
| `Widget` (caches) | `lastTime`; the render cache `backBuffer` (a `BackBuffer`: its canvas, its context and its shadow-silhouette twin travel inside it); the flush-scoped `hasDirtyDescendant`; the damage-rect bookkeeping. NOT listed, because skipped by NAME (`Widget.isDerivedStateField`): every geometry/identity cache pair (`cachedFullBounds`, `cachedRoot`, … each with its `check…Cache` twin), `childrenBoundsUpdatedAt`, the island a widget's last-painted records are on, `_islandBufferSource*` | frame timing + derived caches, all re-derived on demand after restore. ⚠ An identity cache is the one whose absence bites: `root()` itself never reads `cachedRoot` stale (it checks `structureVersion`) but a walker reads the raw field, so a stale pointer drags destroyed subtrees — and their unserializable handler functions — into capture-mode world snapshots |
| `Widget` (damage bookkeeping) | `paintBoundsMaybeChanged`, `fullPaintBoundsMaybeChanged`, `clippedBoundsWhenLastPainted`, `fullClippedBoundsWhenLastPainted`, `srcDamageRectIndex`, `dstDamageRectIndex` | per-frame damage-rect bookkeeping, each field paired with never-serialized world-level flush state (the `widgetsWithMaybeChanged(Full)PaintBounds` work-lists / the flesh-out). A restored `true` dedupe flag has no matching work-list entry, so `_changed()`/`_fullChanged()` would be permanently suppressed on the restored widget — the 2026-07-22 bug: a snapshot saved from a menu click baked the triggering click's `bringToForeground` → `_fullChanged()` mark into the menu's record, and the restored menu left repaint artifacts when moved. A COPY keeps them (`alignCopiedWidgetToDamageInfoDataStructures` inherits the work-list marks) except the two records when they are places on an island's buffer: the copy carries no island to give them meaning, so the same aligner drops them |
| `FrameWdgt` | `isPopUpMarkedForClosure` | pairs with the `world.popUpsMarkedForClosure` set; the triggering menu-item click marks its menu for closure before the action runs. It sat on `Widget` while the merge was broken (the base was the only place a declaration was safe); with the merge fixed it is declared by the class that owns and reads it |
| `CalculatingPatchNodeWdgt` | `_formula` | the node's formula COMPILED (a `Formula`, which holds a function); the node compiles it again from its (serialized) formula text the first time it is asked (`formulaInForce`). A copy leaves it out too (`@copyTransients`), as a cell's record does. A snapshot holding a patch-programming window crashed until the compiled function was declared here |

The declarations are the inventory — `grep -rn "@serializationTransients" src/` lists every
class that carries one, and the table above keeps only the rows a reader could not
have guessed. `WorldWdgt` deliberately has none: its transient surface is never visited,
because the world is not a table record (§11).

**`FrameWdgt.lifetime`** rides a snapshot as an ordinary serialized field — it carries no
transient declaration of its own. A `'persistent'` frame (window furniture, or a pinned
pop-up) is just another prop; a `'transient'` frame (an open menu/prompt) never reaches the
object table at all, because it never reaches a snapshot's ROOTS in the first place —
`Serializer.serializeWorld`'s children filter drops it via `isTransientPopUp?()`, the
serializer's own query onto the `lifetime` state (§11). Its `world.openPopUps` membership
does not ride the field either: membership is captured as an `"openPopUp"` marker in
`memberships` (§3) and restored by the deserializer's world-set-membership pass. `fullCopy`
writes `lifetime = 'persistent'` directly rather than going through the `setLifetime` entry
point — a copy is born furniture (nobody is mid-gesture with a duplicate), and the direct
write means the clone never spends a moment wearing its original's transient skin before the
copy call re-derives the persistent one — and re-takes the width that lifetime calls for (a pinned
pop-up takes its rows' width; a pop-up's title counts only while it is a pop-up). The rig pins it:
`pinnedMenu.longTitleWidthIsItsOwn`, `pinnedPrompt.longTitleWidthIsItsOwn` and
`pinnedMenu.sameRatioMatchesFresh` (and `.longTitle`) in `serialization-roundtrip-headless.js`.

**Instance-assigned handler functions are BANNED as a state idiom** (2026-07-23): a mode a
widget can be in must be a serializable FIELD consumed by prototype methods, never a pair
of own function properties installed by an `enable*` call. The one historical case —
`StringWdgt.enableSelecting`'s own `pressBegan`/`pressMoved` closures, which crashed
every snapshot containing a document, text panel, or patch-programming pane — is now the
serializable `isSelectable` flag. (`injectProperty` remains the sanctioned path for
USER-authored instance methods: the function it compiles keeps its source, which serializes as
`{"$src": …}`.)

---

## 6. Per-type handlers

Native / special types the walkers special-case (duplication: the `Duplicator`'s
`_copy*` handlers; serialization: the `$`-tagged record encoders — both recognising
types through the shared `NativeValueKinds`, which duck-types the canvas kind so the
SWCanvas variant is caught too; its gradient and buffer predicates are duplication-only — see
those rows — and its element predicates, `isImage`/`isVideo`, decide a refusal's remediation
in the one walker and a field left `undefined` in the other). A value that rebuilds itself
(`NativeValueKinds.rebuildsItself`: a canvas context, a 3D pane's stamped runtime — a plain `{}` included) is
asked about before any handler: where its holder rebuilds it, it is derived (§5); anywhere else a copy keeps it
by reference and a save refuses it. A BUFFER (`NativeValueKinds.isBuffer`: an ArrayBuffer, or a view onto one — a
typed array, a DataView) is data with a copy handler, `Duplicator._copyBuffer`: an ArrayBuffer byte for byte, a view
rebuilt over the copy of its buffer at the same offset and length, by its prototype's constructor (so a `constructor`
property written onto the view does not choose the copy's kind), the buffer going through the identity bookkeeping so
views that share one buffer share one in the copy (the rig's `inspector.onABuffer*`,
`duplicate.buffersSharingOneStayShared` and `duplicate.aViewWithItsOwnConstructorKeepsItsKind`); the Serializer has no arm for one, so its closed set refuses it. Anything
else that reaches neither a handler nor a plain object literal must be an
instance of a class boot's `classNamed` answers for — the CLOSED SET, one rule shared by the two
walkers (`Serializer`'s guard and `Duplicator._copyFizzygumObject`'s): an instance of a
browser-native class with no handler (a `DOMRect`, a `CanvasGradient`) is refused, because a save
could not restore it and a copy would hold an object that throws on use:

| Type | Serialize record | Notes |
|---|---|---|
| `Array` | `$Array` `items` | element-wise; own table slot; can be shared between properties |
| `Date` | `$Date` `ms` | the tagged record is what keeps it restorable — a raw `Date` stringifies to a bare ISO string and cannot be deserialized back; an invalid date's `ms` is `{"$num":"NaN"}` (§3), so it restores invalid, not as the epoch |
| `Image` | *(no encoder)* | an element the page loads (§5): the SERIALIZER refuses it in any field that is not a declared transient, with the element remediation; DUPLICATION leaves the field `undefined` and the holder's hook (`_afterCopyOrRestore`) re-makes it from its path |
| `HTMLCanvasElement` | `$Canvas` `w`/`h`/`pr`/`data`(dataURL) | SWCanvas decode is async → `whenReady`; factory yields the SWCanvas variant when `FIZZYGUM_USE_SWCANVAS`. The data is PHYSICAL pixels made at the saving page's `ceilPixelRatio`, which rides as `pr`. Every canvas that rides a save is its widget's logical size × that ratio (a drawn canvas's `drawnRaster`, FizzyPaint's `behindTheScenesBackBuffer`, a pinned menu row's `InertIconHolderWdgt.raster`), so at another ratio the builder makes the canvas at `w·cpr/pr × h·cpr/pr` and draws the decoded image into it: smoothing on when it shrinks (at 2 → 1 a box of four pixels), off when it enlarges (pixel replication — so 1 → 2 → 1 gives back the very pixels it started from, and no edge pixel is left part-transparent, which a smoothed SWCanvas enlargement does); 2 → 1 → 2 is lossy. Equal ratios take the unscaled draw, byte for byte, and a record without `pr` is taken at the loading page's ratio. The resample happens at the DECODE, never in the adopting widget: the canvas exists at its final size before its pixels arrive, and the file opener attaches the widget before the decode lands — an adopter that copied a canvas still waiting for its pixels into a resized raster would lose the drawing outright under SWCanvas. The decode draws at the IDENTITY transform under save/restore: it lands after the restore has handed the canvas to its widget, and a canvas has one context, which that widget may already have scaled (its `_afterDeserialization`, its first paint); the save/restore keeps the smoothing setting off that context too. A resample is not what drawing at the new ratio would give, pixel for pixel — a cross-ratio restore has no reference to match. SWCanvas's `toDataURL` is its own deterministic encoder (per-row PNG filters + fixed-Huffman deflate, alpha kept): identical pixels give identical bytes on every engine, at ~1.2× the browser's own size on a drawn canvas |
| `HTMLVideoElement` | *(no encoder)* | the same as `Image`: refused by a save, left `undefined` by a copy, re-made by its holder |
| `CanvasGradient` | *(no encoder)* | DUPLICATION clones it as `undefined` (`Duplicator._copyGradient`, via `NativeValueKinds.isGradientLike` — its one caller) and consumers rebuild. The SERIALIZER has no gradient branch: a gradient in an own property raises the unrecognized-type `SerializationError` under both backends (under native the closed-set guard refuses it: `classNamed` answers no class for a browser-native one). Keep gradients out of serialized own properties, or declare the property transient (§5). |
| plain `{}` / `Map` / `Set` | `$Object` / `$Map` / `$Set` | each has its own encoder; without one the walker throws |
| `ArrayBuffer` / typed array / `DataView` | *(no encoder)* | DUPLICATION copies it as data (`Duplicator._copyBuffer`, via `NativeValueKinds.isBuffer`): an ArrayBuffer byte for byte, a view rebuilt over the copy of its buffer at its offset and length, the buffer through the identity bookkeeping (views sharing one share one in the copy; a view copies its whole buffer). The SERIALIZER has no arm for one: its closed set refuses it |
| `Color` | `Color` `rgba` | restored through `Color.create` (immutable dedupe); a save refuses a colour whose component is not a number — one written into after it was made (`Serializer._colorComponentsProblem`) |

---

## 7. Identity across modes

Per-class static counters (`Widget.instancesCounter`, `Widget.lastBuiltInstanceNumericID`)
and per-class `instances` Sets; `assignUniqueID` stamps `instanceNumericID`; IDs are
session-local (creation-order dependent, reset by `WorldWdgt.fullDestroyChildren`).

- **Duplication / `kind:"widget"` restore** assign **fresh** IDs (a restored widget coexists
  with live widgets — collisions must be impossible). A saved `#n` differing from the
  restored `#n` is accepted (owner decision, plan §8.5).
- **The serializer is side-effect-free** — it builds records directly, creating no
  shells, so it advances no counters and leaks no phantom `instances` entries; output is
  deterministic. `iid` in each record carries the original's ID.
- **`kind:"world"` restore** restores `iid` and the per-class counters into a
  freshly-reset (empty) ID space.

---

## 8. Errors & UX

`src/serialization/SerializationError.coffee` — a plain class (not `extends Error`, to
avoid a phantom boot dependency) carrying `name`, human `message`, and the structured
`rootDescription` / `path` / `offender` / `remediation` fields, plus a best-effort
`.stack` and a multi-line `toString()`. One class serves every direction, so it also carries a
`direction` — `"save"` (the default: the Serializer's throws), `"load"` (the Deserializer's: a file
this build cannot restore) or `"copy"` (the Duplicator's: a value a copy cannot carry) — and
`toString()` opens with words that say which one failed: "Cannot load this file: …" for a load,
"Cannot copy: …" for a copy, "Cannot serialize: …" for a save. Menu/file actions catch it and
`world.inform` that rendering; headless rigs assert on the structured fields (the rig's
`world.loadGuard.fileDropInformsOnLoadError` also asserts the load wording). A save's `path` is the
full property path from the root, and names each widget as the walk enters it:
`the world → .children[3] (RectangleWdgt#12) → .f`, a desktop child by its index in the snapshot's
`children`, so a person can find the widget the refusal is about. A copy's refusal names its root and
path alike — `FrameWdgt#1 → .contents (PanelWdgt#2) → .children[0] (RectangleWdgt#3) → .r` — told as the
refusal UNWINDS through each step the copy took (`Duplicator`'s Note 4), so a copy that is not refused builds
no path. Both walkers spell a path with ONE vocabulary, `SerializationError`'s (`WORLD_ROOT`, `pathRoot`,
`intoProperty`, `intoItem`, `intoKey`, the Map/Set steps, `enteringWidget`), so the two spell the same route
alike: a value both refuse, reached the same way, is named at the same place (the serialization rig's
`duplicate.aRefusalNamesWhereTheValueIsHeld` holds a field's, a Map value's (named by its key when the key is
a string, a number or a boolean: ` (Map value at "k")`) and a Set item's paths equal and
spelled). What each REFUSES differs, by the rules above: a copy walks a `@serializationTransients` field a save
leaves out (unless its class names it in `@copyTransients`), and keeps a function or a widget outside the structure
that a save refuses.

---

## 9. Deserializer

`src/serialization/Deserializer.coffee`, five passes: (1) instantiate shells /
native-type factories; (2) populate & link, resolving `$r`/`$wk`/`$ext`/`$num` at any
nesting depth and setting each `$src` property aside; (3) identity & registration
(`registerThisInstance`); (4) fixups (compile each `$src` with its holder's own `injectProperty`,
decode async assets into one `whenReady` promise,
re-register `memberships`, the per-class hooks, `_afterDeserialization` then `_afterCopyOrRestore` — whose answer, when it is a
thenable (an element load the hook started), `whenReady` awaits too); (5) deliver a detached
`{ widget, whenReady }` for the caller to attach, with `resolve` — the one reader of the
reference forms, which the world loader resolves its section's references with. `Widget.deserialize` /
`world.deserialize` become thin delegates.

A record's class becomes a builder or a class only through OWN lookups: `Deserializer._tagBuilderFor`
for the `$`-tags and boot's `classNamed` for a class — never `window[name]`. A record class is a name
read out of a file, and a plain lookup answers it wrongly three ways: it finds INHERITED properties
(`constructor`, `toString`, `__proto__`), runs the browser's ACCESSORS (`location`), and finds every
NATIVE global (`Object`, `Array`) — each of which would pass the world loader's pre-teardown refusal
and then throw, or build a non-Fizzygum shell, after the desktop is gone. A record class neither lookup
answers fails as a load `SerializationError` (§8), from a widget file as from a world file, and so does
an `app:` or class key naming one (§4a). The three nets share one message,
`SerializationError.forMissingClass`, and it is true: a class a LAZY part of this build provides is
"…which this page has not loaded", and only one no part provides "…which this build does not have" — the
refusal's own words.
(The file openers never reach the net with a lazy class, since they load its part first; a synchronous
caller — `Widget.deserialize`, a direct `Deserializer.deserialize` — can.) The rig's
`world.loadGuard.notAClassRefused.*`, `widgetFileNotAClassIsALoadError`, `appKeyNotAClassRefused`
and `idCountersRestoreOnlyClasses` hold it; `boot.classNamedIsTheOneDefinition` holds the predicate.

**What a file needs is loaded before anything is built, at both file doors.** Restoring a file
needs every class it names to be defined, and on a `sources: "lazy"` build some files need the
reflective layer too, and a world file that DEFINES a class this page lacks needs that class made (§12).
`Deserializer.loadWhatItNeeds envelope` answers `undefined` when everything is
resident — every build the suite runs, for every file but a world file defining a class the page does not have, so
there the restore goes on inline — and otherwise a promise
for the next thing, for the door to RE-ENTER its load on, one thing per trip, each asked on the re-entry the one
before it makes:
1. the LAZY PARTS owning the classes `Deserializer.classNamesIn` lists (record classes that are no
   native-type tag, `app:` keys, class keys — the same list the refusal reads, so a class no part can
   provide is refused before any fetch; what a part's arrival can still refuse is a method's source on
   one of its classes, or an `app:` key naming one of them that is not an app, judged on the re-entry),
   and the parts owning the classes a world file's class-scope source edits name
   (`SourceEditsRegistry.namesOfTheCodeEditedIn` — each record's class name, and the superclass a class's
   definition names; a class made here is in no manifest, so its own name brings no part):
   an edit of a lazy part's code rides a file that holds none of that part's widgets, and the replay
   (§12) edits only what is there; a class the file defines as a subclass of a lazy part's class is made only once
   its superclass is there. An edit whose code no part provides refuses nothing — the restore does
   not need it — and is counted by the load's notice instead (§11). A part an edit alone needs that fails to load
   fails the load, as one a widget needs does. With them, the parts the file names as DATA
   (`Deserializer._partNamesIn`: each record whose RESIDENT class answers `partsNeededByARecord`, the code browser's
   package, `PackageRef`, naming its own part, so a browser restored on a package stands on it loaded as one a
   person opens does; a lazy part's record class, not resident yet, names its parts on the re-entry its own part's
   trip makes; and the package each class a world file defines is made in, so a class made here stands in its package
   loaded, beside its package's own classes, as it was made), the two lists filtered as one to the parts still to load
   (`PartsRegistry.partsStillToLoadAmong`, the filter `partsNeededFor` shares);
2. then the reflective layer, when `Deserializer._needsTheReflectiveLayer` says the file needs it: it
   is absent but can load, and the file carries class-scope source edits (§12). A file holding an inspector or one of
   its views (`InspectorWdgt`, `MemberListWdgt`, `MemberEditorWdgt`, which show and edit a member's recorded source,
   and before the layer would show compiled JS; `ObjectListWdgt`, whose categories, classes and verbs read what the
   layer brings, saved APART from its inspector too) needs the layer as well, and has it from step 1: their part,
   `meta-tools`, reads the text (parts.json `requiresSources`), so its load brings the layer before the part
   (`PartsRegistry._loadPartPromise`), and a part already in came with it;
3. then the CLASSES A WORLD FILE DEFINES that this page does not have, made at run time from their one-line texts
   (`SourceEditsRegistry.defineTheClassesStillAbsent`, through `Class.makeEachAtRunTime`: in the file's order, all
   or none), once the first two trips have brought in what they extend and the meta-system that makes them — BEFORE
   anything changes, so the re-entry asks every check of a page that has them and the restore finds every class its
   records name. A make that fails fails the load ("a class it defines could not be made: …"), leaving none of them;
   a build with no meta-system makes none, and its replay counts each definition among the records it did not apply.
   A widget file defines none.
A failed load rejects with a load `SerializationError` naming what did not arrive, which the file opener
reports (§10). `parts-snapshot-load-headless.js` holds the parts half on the dev `index.html`
(`WIDGET_FILE_LOADS_ITS_PARTS`, `WIDGET_FILE_REFUSED_UP_FRONT`, `FILE_OPENER_REPORTS_A_FAILED_PART`, beside the
world-file opener's sections, among them `CLASS_DEFINITION_LOADS_ITS_PART`: a world file defining a subclass of a
lazy part's class, loaded on a fresh page where no class the file names needs that part, brings the part in for the
definition and makes the class before its teardown; each of the first trip's two readers of a definition brings it
alone — the superclass, the definition standing in an eager package, and the package, a class with no superclass
defined in the lazy part's —; and a file defining a name a lazy part provides, that part absent, is refused at the
load's first look, before its confirm and its teardown, no class made and no part fetched, as an Add of that name
is); the production boot smoke (`fg homepage`) holds the layer half on a `sources: "lazy"` tree (an inspector's widget
file, its world file, and a class's categories list saved alone, each restored only once the layer has come:
`RESTORED_INSPECTOR_WAITS`), and the third trip there for a class of core's: a world file defining a subclass of a core
class, an instance of it held, brings the layer in and makes the class before its teardown, the instance standing as
saved, nothing said — and on a tree with no meta-system is refused, once, by the class's name, before anything changes
(`CLASS_DEFINITION_FILE_LOADS`). ⚠ A definition that needs a lazy part is proven on the dev `index.html` alone.

A `{"$src"}` stands only as a property of a record whose class takes injected methods (a widget's, a paint
tool's), since the load compiles it with that object's `injectProperty` and a save writes no other (§5; both
sides ask `Serializer.classTakesInjectedMethods`).
One in a tag record (an `$Array` or `$Set` item, a `$Map` entry, an `$Object` property, any `TAG_BUILDERS`
record) makes a malformed table (`Deserializer._envelopeShapeProblem`). One among the properties of a
record of a class that cannot inject a method is refused by
`_functionSourceOnANonWidget`, which judges only the classes resident when it is asked: the world loader
asks it through `whyItCanNeverBeRestored` before its teardown, again on re-entering with a lazy part's
classes loaded, and `deserialize` asks it before pass 1, so a refused widget file leaves no shell
registered. The rig's `world.loadGuard.strayFunctionSourceRefused` and
`widgetFileStrayFunctionSourceRefused` hold both; on the save's side, `serialize2.runReplacedMethodIsRefused`
holds that a `{"$src"}` is written only for the function a widget's field holds now, and
`serialize2.keptSourceFollowsItsFunction` that a renamed member carries its source to its new name.

---

## 10. File save/load over `file://`

`FileSaving.coffee` (`Blob` → `URL.createObjectURL` → synthetic `<a download>` → revoke;
Safari `data:` fallback) and `FileLoading.coffee` (drag-drop via `WorldWdgt`'s drop
handler + a hidden `<input type=file>`; envelope-sniff router on the `kind` field). Single
extension `*.fzw.json` for both widget and world files (owner decision, plan §8.3);
routing is on `kind`, never the filename. Both openers take the same guards before anything is built,
from the same functions: the refusal of a file this build can never restore
(`Deserializer.whyItCanNeverBeRestored`, naming every class it lacks), then what the file needs, loaded
(`Deserializer.loadWhatItNeeds`, §9), re-entering once it arrives. The widget-file opener's "before anything
changes" is before the first shell (`FileLoading.loadWidgetEnvelope`), the world-file opener's before its
teardown (§11, `WorldWdgt.loadWorldSnapshot`). Each is a step that THROWS its refusal — a
`SerializationError`, which is a `Refusal` — and answers what it loaded (the widget; the world loads in
place) or, where it waits, the promise of it. The person's gesture (`FileLoading.loadEnvelopeString`, a
dropped or chosen file) takes either step through `Refusal.saidBy`, so a refusal from a widget file OR a
world load is one `inform`, never an uncaught error in the reader's callback (anything else is a bug
and propagates) — and that holds for a load's ASYNCHRONOUS half too: a load that waits answers a
promise (`loadEnvelopeString` returns it), and its rejection is said the same way, whether a part the
file needs did not load or a re-entered load failed. A program asks the world instead —
`world.loadWidget(text, at: point)` and `world.loadWorld(text)` answer a promise, always, of the widget
placed or of the world loaded (asking no confirm), and REJECT with the refusal. The save side has the
same shape: `serialize` / `serializeWorldSnapshot` throw, and the menu's Save gestures say it. **Ships in every profile** — `src/serialization` is
`core`-part code and file save/load is a product feature (`buildSystem/parts.json`).
`file://` capability map: works — Blob
download, `input type=file`, drag-drop + FileReader, `data:` URLs, script-tag injection;
does NOT work — `fetch`/XHR of local files.

---

## 11. Whole-world snapshot (`kind:"world"`)

`WorldWdgt.serializeWorldSnapshot` / `loadWorldSnapshot` (both PRODUCT — `core`-part code, so
every profile ships them).
Save downloads `world.fzw.json` ("Save world snapshot…" world menu); load routes through the
`kind` field (the drop handler / "Open from file…").

**The world is DELIBERATELY NOT a table record.** Serializing the world *widget's* own props
would drag in dozens of transient fields (the render/measure canvases + contexts, seven LRUCaches,
the input-event queue, the hand, the caret, the damage-rect trackers, the browser-input bridge with
its dozen event-listener CLOSURES, `@appearance`'s `CanvasPattern`) — the walker crashes on the first, exactly defect
D8. So the world's genuine state goes into an explicit, greppable **`world` envelope section**,
and only the SNAPSHOT ROOTS are walked into the object table. This is why the world needs no
`@serializationTransients` at all — its transient surface is simply never visited.

**Snapshot roots** (a settled world — the hand-held transient is dropped by construction: it
lives outside the roots; the caret and the EPHEMERAL overlays are left out by the rule every
copy and save shares, at whatever depth they stand (§2, `Widget.isLeftOutOfCopiesAndSaves`) —
the caret stands under the edited text's parent, inside a root, or among the world's own
children when that text is a desktop child; open TRANSIENT
pop-ups/menus (`isTransientPopUp?()`, §5) are world children, so the
children filter drops them explicitly — the very menu whose item triggers the save is still
attached, and already marked for closure, while the save runs; PERSISTENT pop-ups are desktop
furniture and stay): the desktop `world.children`, the off-tree `world.binWdgt` and
`world.shelfWdgt` subtrees (the two STORAGE containers — the eager storage sort keeps the
shelf holding the reachable residents and the bin the lost ones, `StorageSorter`; a snapshot
taken with a sort still pending is legitimate — each resident serializes wherever it rests
and re-sorts on the first cycle after load; a CLOSED window rests in the bin, `Widget._closeNoSettle`,
so it is saved and restored like an open one), each registered app window (`world.appWindows`,
the windows of the apps that open ONE window, the Docs Maker's templates window among them
(`TemplatesApp`) — may be orphaned-but-revivable). `widgetSet` = the union of their subtrees; the
world itself is excluded (a pointer *to* it becomes `{"$wk":"world"}`).

**`onExternalPointer: "capture"`** (world default, vs `"throw"` for widgets): an off-tree
widget reached only via a property — e.g. the widget a demo `PointerWdgt` stands in for, its
`target` — is pulled into the table as its own record, so "everything reachable is
in-structure" holds and no world state is silently dropped. Self-policing: a genuinely
unserializable value still raises the rich `SerializationError`.

**The `world` envelope section** (outside `objects`, plain and greppable): `children`
(`[{$r}…]`), `desktopColor` (`{$r}`), `alpha`, `isDevMode`, `wallpaperPatternName`,
`infoDocFlags` (the `world.infoDoc_*_created` own booleans — named in one place, `WorldWdgt.infoDocFlagName` /
`isInfoDocFlagName`, which InfoDocs, the save, the load's vetting and the teardown all ask),
`untitledNamingCounters`, `users` (`world.users` — one record per `User` (`Serializer._userRecord`): the person's
drawing choices (`User.DRAWING_CHOICE_FIELDS`) — the `armedDrawingTool`, a tool class's NAME, the `drawingInk` as a
`{$r}` into `objects` (a `Color`'s record, as `desktopColor` is) and the `drawingSizeStep` number — and the tool it
held before, `previousDrawingTool`, a name too, captured by name like the naming service since a `User` is a plain
delegated collaborator, not a tree object. The load's vetting refuses a record that is not a plain record, a tool or
a tool before it that is not a string, an ink that is not a reference to a `Color`'s record, and a size step that is
not a whole step from 1 to `User.DRAWING_SIZE_STEPS` (`Deserializer._userRecordProblem`). The vetting reads SHAPE,
never which names exist: a name naming no tool is an empty hand (`MarkWdgt.named`). It then re-states each record
on the live users positionally, after the object table, since the users outlive the load: the hand
(`User.holdDrawingChoice`, an absent tool an empty hand), then the tool before it, then the ink and the size step
where the record holds them. A window's own drawing choices (`FrameWdgt.armedDrawingTool`, `drawingInk`,
`drawingSizeStep`) are ordinary fields of the window, and a tool cell holds no code: what a tool's name MEANS is its
class, so a tool class made here rides the file as every class made here does, in `sourceEdits` (§12), made again
before the object table is read, and a toolbar the table restores meets the file's tools as it reconciles its
cells, so a floating one keeps the size it was saved at. A drawing holds no tool between strokes, so it saves
none — [`toolbars.md`](toolbars.md) §4, [`paint.md`](paint.md) §7), `appWindows` (`{AppClassName:{$r}}`),
`bin` (`{$r}`), `shelf` (`{$r}`), `preferences` (a FORCED data record — `refFor` would give the
`{"$wk":"preferences"}` symbolic link, but the section needs the actual values, restored onto
the static `WorldWdgt.preferencesAndSettings`), `idCounters` (per-class
`lastBuiltInstanceNumericID`, `WorldWdgt`/zeros skipped), and `sourceEdits` (§12).

**Restore** — `loadWorldSnapshot(envelope, {skipConfirm})` — a PUBLIC orchestrator (like
`resetWorld`), so its `setColor`/`_settleLayoutsAfter` calls are the sanctioned public path. Its guards, its settles (the
`inform`s among them) and its one `try` stay in it; each step that restores one part of the file, settles nothing
and hands no local on is a private core it calls in order (`_restoreSnapshotIdCounters`, `_restoreSnapshotPreferences`, `_restoreSnapshotWorldState`,
`_installSnapshotStorageAndAppWindows`, `_attachSnapshotChildrenNoSettle`), and the words of what it does to the
page's code are the registry's, its confirm's clause and its notice side by side (`SourceEditsRegistry.whatALoadDoesToThisPagesCode`,
`whatALoadDidNotDoToThisPagesCode`, §12):
1. **Everything that can stop the load happens before anything changes**, because step 2 destroys
   the desktop and a load that fails after it leaves the user an empty one. In order:
   - **The format check** (`format` + `kind:"world"`) — not a snapshot: one `inform`, stop.
   - **The refusal of a file this build can NEVER restore** — `Deserializer.whyItCanNeverBeRestored`
     (a pure read of the envelope) names the reason: a `formatVersion` newer than
     `Serializer.FORMAT_VERSION`, a malformed object table (no `objects` array; a record naming no class, or
     whose own fields are not the shape a save writes — each tag states its own in `TAG_BUILDERS`' `shapeProblem`,
     a `$Date`'s time and a `Color`'s components numbers among them, and a class record's `props` is an object, its
     `iid` a whole number; a second record of one widget class with one `iid` (no save writes one: a world load
     would restore two widgets sharing a `uniqueIDString`); in a world file, with a section or without, a widget
     record's `iid` above its class's count in the section's `idCounters`, absent meaning 0 (an id a widget of
     that class built after the load would take again) — both `iid` rules judging a widget class this page has,
     so a name it lacks keeps its own refusal; a membership marker naming no world set; a reference no save writes
     (`Deserializer._refProblem`: a scalar, or exactly one form — `$r` an index into the table, `$wk`/`$ext` a
     string, `$src` one function literal's source and nothing after it, `$num` a known text); a `{"$src"}` in a tag
     record), a malformed world section
     (`Deserializer._worldSectionProblem`: every field the section writes — its children and app windows `{"$r"}`s
     to widgets' records, the bin a `BinWdgt`'s, the shelf a `ShelfWdgt`'s, the preferences the
     `PreferencesAndSettings` record, the desktop colour a `Color`'s; its plain fields of their type; an info-doc flag
     only under an `infoDoc_…` name (`WorldWdgt.isInfoDocFlagName`); the source-edit list record by record, as `SourceEditsRegistry.isARecord` reads
     one — a class's definition its one-line text naming the record's class, and a package that is a name —, no
     record's code a function with a statement after it, which every load replaying it would run, and — where
     `Class` is — no class record naming a method category that is none (§12)),
     a widget file carrying a world section (no widget save writes one; its source edits would be fetched for
     and never replayed), a widget file's `root` not a widget's record, `memberships` that are no list or stand on a record that is
     no widget's, a `{"$src"}` on a record of a class that cannot
     inject a method (§9), a class a world file DEFINES (§12) that can never be made here — its definitions vetted as
     a whole, in the file's order, by what the page and this build hold, asking nothing of the meta-system
     (`SourceEditsRegistry.whyItsDefinitionsCanNeverBeMade`): one class defined twice; a name that is taken
     (`SourceEditsRegistry.nameIsTaken`: anything `window` answers, a class of the build's partition — shipped by this
     profile or not, so the first look refuses it on every profile —, a text the source vault holds), the page's own
     class made here from exactly that text in exactly that package excepted (a page loading its own save), so one the
     page made under another text or in another package is refused in words that say what to do ("…this page has its
     own X: remove it, or load the file in a fresh page"); a package this build does not have
     (`PartsRegistry.isAvailable`, which answers its own parts only, so a package named `constructor` is none); a
     subclass of a class that will not stand when it is made — neither one the page has and the load keeps, nor one a
     lazy part can still bring, nor one an EARLIER definition of the file makes —, or a class the file names — a
     record's class, an `app:` key's, a class key's (`Deserializer.classNamesIn`, a record's only when it is no tag — an
     own-property `TAG_BUILDERS` lookup) — that will not stand once the load has made what it needs
     (`Deserializer._classesItUsesThatCanNeverStand`, `SourceEditsRegistry.willStand`): one that is neither resident
     (boot's `classNamed`), nor one this artifact can still provide (`world.parts.canEverProvideClass` — owned by a
     part this build ships, so a class a LAZY part provides is not a reason), nor one the world file defines where the
     meta-system that makes it can come (`reflectiveLayerCanLoad()`: a `sources: "none"` build refuses a file holding
     an object of a class it defines, by the class's name) — or, at a world load, one made in this page that the file
     does not define, which the load forgets (§12); or an `app:` key naming a class that is not an app
     (`WellKnownObjects.isAppClass`, §4a). One `inform` ("…Your desktop has been left as it
     was."), stop. It mirrors exactly the throws a restore would hit — `Deserializer.deserialize`
     raises its envelope-level ones through the same two helpers (`_envelopeShapeProblem`,
     `_functionSourceOnANonWidget`), and `@instantiate` and `WellKnownObjects.resolveApp` keep their
     throws as the net for every other caller — and it precedes the confirm (a fact about the FILE:
     nobody is asked to replace their desktop with a file that cannot load) and the parts fetch (a
     file refused anyway costs no fetch). Four reasons wait for a lazy part, since they are asked of a
     class it provides: whether that class can take a method's source, whether an `app:` key naming
     it names an app, and its records' two `iid` rules — judged once the part has loaded, when the loader re-enters, after the
     confirm and the part's fetch and still before the teardown, so that file too leaves the desktop
     as it was. The same four wait for a class the world file DEFINES, judged on the re-entry once the pre-load's
     third trip has made it; a refusal there leaves the page none of the classes that trip made
     (`SourceEditsRegistry.forgetClassesMadeFor`, asked of the page's registry: each class the file defines, made
     here, that the page's own registry does not define — before the third trip, none).
   - **The confirm** (a file/menu load warns it replaces the desktop AND can run code — §4.12; the
     rig / a macro pass `skipConfirm`). It names what the load does to the page's code too
     (`SourceEditsRegistry.whatALoadDoesToThisPagesCode`, §12): the class edits its return to boot gives back
     ("returns N class edits to how they stood at boot") and the classes made in this page that the file does not
     define, which that return forgets ("forgets N classes made in this page"); a decline keeps them.
   - **Pre-load what the file needs** — `Deserializer.loadWhatItNeeds` (§9, the step the widget door
     takes too), one bail-out-then-re-enter per thing: the LAZY PARTS owning the classes
     `Deserializer.classNamesIn` lists and the classes its class-scope source edits name
     (`SourceEditsRegistry.namesOfTheCodeEditedIn`), and the parts its records name as data
     (`Deserializer._partNamesIn`: a code browser's package, the package a class the file defines is made in), then
     the reflective layer when the file carries
     class-scope source edits (an inspector or one of its views brings it with its part, `meta-tools`, which requires the text),
     then — the THIRD trip — the classes the file defines that this page does not have, made at run time
     (`SourceEditsRegistry.defineTheClassesStillAbsent`, §12), so the re-entry judges each as any class the page
     has and the restore finds every class its records name. It sits after the confirm
     so the user is asked exactly once (the re-entry passes `skipConfirm` for that reason and no
     other). A part that fails to load rejects with a load `SerializationError`, the desktop as it was,
     and the file opener reports it (§10); so does a class that cannot be made ("a class it defines could not be
     made: …"), leaving none of the classes the trip made, and a trip that fails on a re-entry after the third made
     them leaves none either (the re-entry's rejection handler, `forgetClassesMadeFor`: it hears that trip's promise
     alone, which settles before any teardown, never the re-entered load). A build that can NEVER load the layer
     (`sources: "none"`) does not wait for it and makes no class: its replay applies none of the file's class-level
     edits, and the load's notice says how many.
   The load's ONE notice (composed where the counts are known, §12, and said once the rest has loaded, with
   "everything else in the file loaded normally" — or, if the restore throws, before its error and without that
   promise) tells the user what the return to
   boot and the replay did NOT do, each counted where it happens: the class-level records the replay
   did not apply (`classLevelRecordCount` − the replay's applied count — all of them on a `sources:
   "none"` build, and elsewhere each whose class this build lacks once every part that could
   hold one has loaded, or that the meta-object refuses — a source this build does not compile, a note it does not
   take); and the members this page had
   edited that are STILL its edited versions after the replay — each the return to boot could not give
   back (`returnThePageToBootSources` answers them, `unreturned`, with the source each was left
   running and its comment and category) and no replayed record has since replaced, nor the file's last record of
   that member already describes (the registry's `pageMembersStillRunning`). Each of those is also RECORDED in the
   loaded world's registry (`recordMembersStillRunning`, the record the page's own edit would have been), so a save of the
   loaded world carries the code it runs. A build with no meta-system has
   no page edits to return, so there the second count is always 0.
2. **Structural teardown** — `_teardownWorldStructureNoSettle`, the SHARED shipping core this and
   `resetWorld` both call (the reset then dissolves its world and constructs a new one; a load keeps
   its world). Its contract: after
   `fullDestroyChildren`, the world holds no reference to anything just destroyed, and no
   bookkeeping that assumed it still exists — the tree; the widget the hand is CARRYING (picked up
   or mid float-drag: it belongs to the outgoing world and the file does not contain it, so it is
   destroyed, never dropped onto the restored desktop — `ActivePointerWdgt._discardCarriedWidgetNoSettle`,
   with the hand's drag-embed record cleared by the verb a release uses); the two storage
   containers `binWdgt`/`shelfWdgt`, DESTROYED WHOLE and let go of (they are snapshot roots that
   neither caller keeps, so emptying them would leak the shells on every load — and they die
   before the core's paint-queue filter, since a dying widget re-marks damage); the app-window registry,
   the desktop's history of what was made, moved and deleted on it (`_history`: a widget of it resting in the bin or on the
   shelf, which die whole, or standing off the desktop dies in the teardown unheard, so the restored desktop starts with nothing to undo),
   the highlight tracking structures, `errorConsole` /
   `lastEditedText` / `_editorSelectedWidget`, the tooltip's two slots, the pop-up / clicked-hierarchy /
   handle / paint-error collections, the `_damageSuppressionDepth` counter, and the
   one-shot `infoDoc_*` flags. Restoring what the world should LOOK like afterwards is the
   CALLER's job, which is what steps 3-5 below are. `fullDestroyChildren` also zeroes every per-class
   `lastBuiltInstanceNumericID`, giving the clean id space the restored iids need.
   ⚠ The `infoDoc_*` clear is load-bearing for step 4: that restore is **additive only**, so a flag
   the live world has and the file lacks can only be removed here. The rig gate is
   `world.teardownHygiene.*` in `Fizzygum-tests/scripts/serialization-roundtrip-headless.js` —
   including `loadLeavesNoOrphanedWidgets`, which requires the in-band inventory's escaped and
   zombie lists (`WorldInventory.takeInventory`) to be EMPTY after the load and after it settles, so
   any widget a load forgets to destroy shows, and requires that no frame of the restored world keeps
   a placeholder it does not show — refusing to pass unless some frame holds real contents, so that
   rule cannot go unjudged; and
   `handCargoDestroyed` / `handDragEmbedStateCleared` / `markHistoryLetGo`. The refusals are `world.loadGuard.*`.
   ⚠ From the teardown to step 4 the world has NO storage; the loader's `try/finally` guarantees
   a bin and a shelf whatever happens in between (a file carrying none, or a restore that throws),
   because the end-of-cycle storage drain needs both.
3. Restore `idCounters` **before** deserializing (so `assignUniqueID` — for a record that
   carries no `iid`, and for every widget built after the load — continues past the restored
   high-water marks; each key is resolved through `classNamed`, so one naming no class writes onto
   nothing), then
   `Deserializer.deserialize` (`kind:"world"` preserves each `iid`;
   returns `shells` so the loader resolves the `world` section's `{$r}` refs). It runs as a DECLARED deferral
   (`_deferredSettleDeclare`): each desktop child comes back naming the world as its parent until step 5 attaches it,
   so what a restored widget lays out at the next settle as it is made (a viewport's own layout, a toolbar meeting its
   person's tools) is pushed on a widget that reads as attached, and the attach's settle, in the same call, lays it out.
4. Restore the static `preferences` bag; apply the scalars (isDevMode/alpha/infoDoc/naming/
   icon-count) to the LIVE world; **install** the restored (self-contained, off-tree)
   `binWdgt` and `shelfWdgt` (the teardown destroyed the previous pair) so every `{$r}` pointer
   at them (the bin opener's target, …) stays consistent; re-bind the app windows into `world.appWindows` (orphaned-but-revivable — not
   re-attached to the desktop). Restore completion marks the storage sort pending
   (`noteStorageMembershipMayHaveChanged`), so a mid-pending snapshot re-sorts on the first
   cycle.
5. Attach the desktop children in ONE settle batch via the base `_addNoSettle` (the icon grid,
   `IconGridPanelWdgt`, overrides only `add`, so `_addNoSettle` does NOT re-place them — restored positions are
   preserved), **passing each child's deserialized `layoutSpec` through** — the snapshot's
   attachment state is authoritative: without the explicit arg the add resolves
   `defaultLayoutSpecWhenAddedTo` (undefined) over the restored slot, disarming the desktop
   furniture's corner knobs and downgrading every stretch record to a seed-drain geometry
   re-derive (the fraction drift the record law forbids); then `setColor` +
   `wallpaper.setPattern` (sequential self-settling public ops); await `whenReady`; repaint.
   Never a raw layout core (DETERMINISM.md risk 4).

`WellKnownObjects.resolveApp(className)` returns a **memoized fresh app singleton** — an
`WindowedApp` subclass is a stateless config holder (its one window lives in
`world.appWindows`, not on the app), so a fresh instance is behaviourally identical and safe to
`new` during a restore. `world.serialize()` is a **guided `SerializationError`** pointing at
`serializeWorldSnapshot`.

The round-trip is proven PIXEL-IDENTICAL same-page AND cross-session (fresh page), at dpr 1 and
dpr 2, for the default desktop (clock region masked — its hands track wall-clock time) and a
populated/customized desktop (added window + moved icon + recoloured desktop + changed
wallpaper): `serialization-roundtrip-headless.js`'s world leg.

---

## 12. Source-edit capture

`SourceEditsRegistry.coffee` at `world.sourceEditsRegistry` (constructed in the WorldWdgt
ctor; a PRODUCT collaborator in the `core` part, so every profile ships it). It logs in-world SOURCE edits so a
whole-world snapshot can carry and replay them. A record is plain JSON, embedded verbatim in `world.sourceEdits`
(§11), of one of six shapes (the registry's header states them):

- an instance edit, `{scope: "instance", className, uniqueID?, propertyName, source}`;
- a class member's edit or removal, `{scope: "class", className, propertyName, source | deleted: true, comment?,
  category?}` — the member's comment and method category only where the edit SET them (`""` for none, which clears
  it: never `undefined`, whose key JSON drops); an edit that kept them carries neither, and its replay keeps them too;
- a class's own comment, `{scope: "class", className, classComment}` (`""` for none);
- a class's category list, `{scope: "class", className, categories: [names]}` (an empty list included), the WHOLE
  list, which a replay sets as it is;
- a rename of one of a class's categories, `{scope: "class", className, renamesCategory: name, to: name}` — ONE
  record for the gesture, none for the members it refiles;
- a class's DEFINITION, `{scope: "class", className, defines: {source, part}}` — a class made at run time: its
  defining text, ONE line (`class X`, or `class X extends K` for a subclass: `SourceEditsRegistry.definingText`), and
  the part of its package, ONE record for the gesture, before any record of its members.

A record of any other shape — a scope other than `"instance"` or `"class"`, a class record of two kinds at once, a
note that is no text, a rename either of whose names is no text or that gives none, a definition whose text is not
exactly that one line naming the record's class (each name a class's name: a capital, then letters and digits;
`SourceEditsRegistry.namesInADefiningText`) or whose package is no name — is no record
(`SourceEditsRegistry.isARecord`, which reads SHAPE alone and asks nothing of `Class`, so it judges alike on every
build), and a file carrying one is refused whole as a malformed world section (§11). A file's text is UNTRUSTED, and
a class's text runs code as the class is made (its statics' values), so the one line is all a load ever makes a class
from. What a record's note SAYS is
judged by the rule that owns it: a METHOD CATEGORY that is no category's name (in a member's record, in a category
list, or either name of a rename; `docs/architecture/method-categories.md`) makes the file refused before
anything changes (`SourceEditsRegistry.malformedCategoryIn`, by `Class.isACategoryName`, asked by
`Deserializer._sourceEditsCategoryProblem`) wherever `Class` is — at once on a page that compiles at boot, at the
load's re-entry once the reflective layer has come on a production tree (its first look found no `Class`); a build
with no meta-system applies no class record at all and says how many (below). A comment that is not lines of comment,
or a category list naming one category twice, is refused by the meta-object as the replay applies it, as a source
that does not compile is, and so is a rename of a category the class lacks, or to a name one of its categories has
(`Class.renameCategory`). Whether the classes a file defines can be made HERE is judged by what the page and this
build hold, on every build and before anything changes (`SourceEditsRegistry.whyItsDefinitionsCanNeverBeMade`, §11).

Two scopes, each recorded by the person's GESTURE that makes it, never by the edit verb the
gesture drives (a meta-object or a meta-verb edits, telling no one and recording nothing; the gesture tells and records) — and,
once, by a world load: a member of the page it could not return to boot that the loaded world still runs is
recorded as that member's edit would have been (`recordMembersStillRunning`, §11):

- **instance** — a member editor's Save on an object's member (its member reference's step, `MemberRef.save`) records
  `recordInstanceEdit(widget, name, txt)` when the value it saves is a function — for a holder with an identity,
  a widget's (`uniqueIDString`). `Widget.injectProperty` itself records nothing: a load re-injects each `{"$src"}`
  through it, no edit a person made. Instance edits ALSO ride serialization on their own: the
  injected function keeps its source → `{"$src"}` → re-injected on restore (§5). The registry
  adds auditability.
- **class** — a class member's edit step (`ClassMemberRef._editClassMember`, which an inspector's Save, Add…,
  Duplicate… and Rename… of a class's member reach, and a method's move to a category) edits through
  `Class.applyMemberEdit` and records `recordClassEdit(prototype, name, txt)` (its `holder` is the class prototype:
  `MemberRef.of` makes a
  `ClassMemberRef` for a Fizzygum class's prototype and for nothing else), for EVERY
  member kind, methods and fields alike; its class removal step (`_removeClassMember`) removes
  through `Class.removeMember` and records `recordClassMemberRemoval(prototype, name)`, a
  `deleted: true` record. This is the ESSENTIAL case: a prototype edit mutates the live class
  but leaves no other serializable trace (§2.7). The edit step hands its `opts` — a member's comment and category,
  where it sets them — to the edit and to its record alike (`recordClassEdit(prototype, name, txt, opts)` writes
  each only then). A COPY (a duplicate's, a rename's, `ClassMemberRef._editCopyUnder`) hands the edit `notesOf`
  instead, the member whose comment and category the copy CARRIES, as the class's stores hold them and unjudged
  (`Class.applyMemberEdit`), and its record gets the carried notes, each only where there is one. ⚠ A stated
  limit: a carried comment the comment rule would refuse (a class the meta-system's constructor alone made from a text
  of its own, a test's, whose text holds a `###` block or code above a member, which the parse keeps as that member's
  comment) is recorded as it stands, and a replay of
  that record judges it as a file's note and refuses the whole record, its source included. Five gestures set
  notes: a Save in a member's editor, whose text shows the member's comment above its recorded source, splits the
  two (`ClassMemberRef.save`, `Class.splitLeadingComment`) and hands the comment on, and so into its record, only
  where it differs from the member's own (a code-only Save's record carries no `comment`); an Add… in a category's
  list (`ClassMemberRef.addMethodIn`) edits a method stub under that `category`, recorded with it; a method's move to
  another of its class's categories ("Move to category" on the menu over its row, `ClassMemberRef.moveToCategory`)
  edits the source its function keeps under that `category`, its comment kept, recorded with it; a Save of a
  class's comment in the browser's body (`ClassCommentRef.save`, after `setClassComment`) records
  `recordClassComment(prototype, text)`, `{scope: "class", className, classComment}`; and a category's Rename…
  refiles the category of every member filed under the old name, in ONE record of its own and none of a member's
  (below). A class's categories list's
  band records the two category kinds, each verb ONE step of a `CategoryRef` — an Add… of a fresh "all" of the class
  (the step reads the class alone), a Rename… or a Remove of the chosen row's — the meta-object's verb, ONE record,
  ONE notification (`WorldWdgt.noteCodeChanged`): an Add… or a Remove of a category
  (`addCategoryNamed`, `remove`, after `Class.addCategory` / `removeCategory`) records `recordCategories(prototype,
  names)`, the `{categories}` kind holding the list as the step leaves it; a Rename… (`renameTo`, after
  `Class.renameCategory`) records `recordCategoryRename(prototype, from, to)`, the `{renamesCategory, to}` kind.
  A list of classes' band (a package's Classes list, a class's Subclasses list) records the definition kind: a
  person's Add… of a class (`PackageRef.addClassNamed`, once `Class.makeAtRunTime` has made it, its text in the vault
  MARKED as made here) records `recordClassDefinition(prototype, source, part)`, ONE record, ONE notification. A
  Remove of a class made here records NOTHING: the class is forgotten with EVERY record of it
  (`SourceEditsRegistry.forgetRecordsOfClass`, asked by the one forget, `Class.forgetMadeAtRunTime`) — its
  definition, its members', its comment's, its category list's, every instance edit of a widget of it — so no save
  carries a record of a class the page does not have, no replay from boot makes it again, and a class made under its
  name later is defined once. Every path that forgets such a class prunes so, through the same forget: a person's
  Remove, a load whose world does not define it (below), a load refused once its third trip made it (§11), a make
  that does not stand. ⚠ A stated limit: the class FUNCTION held in a widget's field outside any tool (set there by a
  person's code) is no object of the class to the Remove's press, which counts what a save writes as the class's
  records and its app key, never its class key (what a tool on the class holds too); after the Remove every save of
  the world refuses that field, a function with no source, naming its path, until the field lets go of it.

In the class scope an ADD is an edit whose source is `"undefined"` (an Add… in a category's list one whose source is
`"->"`, filed under the category), a DUPLICATE one edit under the new
name of the member's recorded source, and a member's RENAME is two records — an edit under the new name, then a
removal of the old — so a renamed member is recompiled under its new name on replay as it was live; a CATEGORY's
rename is its one record, which a replay applies as the rename was made, in the class's stores alone
(`Class.renameCategory`: every instance member filed under the old name refiled under the new, fields included, none
recompiled, so no replay writes a field's value from its source again). Each step makes the edit
AND its record (`ClassMemberRef`, one step per operation), so no gesture changes a prototype unrecorded. And no
gesture edits one as an object: which reference a member gets is decided by its holder, in one place
(`MemberRef.of`: a Fizzygum class's prototype gets a `ClassMemberRef`, whatever opener showed it), and every edit
gesture asks whether its subject's members are edited at all (`MemberRef.canEdit`), since a restored list or editor
keeps the buttons its file holds. A `ClassMemberRef` edits the prototype of ANY Fizzygum class, a value class's
included. Replay is EXACT because the live state is a function of one store: each `Class`
keeps the CURRENT source of every member it defines (an edit writes it, a removal deletes it),
and its prototype holds the member its store defines; after a removal its instances read the
member its superclass holds, if any, as if it had never defined it (`Class.removeMember`;
`Class.coffee`, "live member editing"). It keeps each member's comment and category beside its source, by the same
two edits, the class's comment and category list by two whole-value verbs (`setClassComment`, `setCategories`), and a
category's rename by a verb that compiles nothing (`renameCategory`; `docs/architecture/method-categories.md` §3).
Replay walks the records in order, so remove-then-re-add lands in its final state.

**Restore** (`loadWorldSnapshot`): the records reproduce the file's members FROM BOOT, so the load
first returns the page to boot (`SourceEditsRegistry.returnThePageToBootSources`): every class
gives each member whose source, comment or category differs from the one its source text at boot gives
(`Class.bootRecord`, the vault's text parsed again as the constructor parsed it; `Class.membersAwayFrom`) all three
back, through its own `applyMemberEdit` (handed boot's comment and category, `""` where boot has none) /
`removeMember` — so a member the page added goes, one it removed comes back, and the loaded world is the file's,
never the file's edits laid over the page's own; then the class's own comment and category list, each where it is
away (`Class.classNotesAwayFrom`), through `setClassComment` / `setCategories`. A category verb's edit returns the
same way, read off the stores like any other: an add or a remove leaves the list away; a method's move, that method;
a rename, the list and each member it refiled, so each of those members is given back through `applyMemberEdit` from
its boot source — the return RECOMPILES it, a field's value written from its source again, where the rename itself
compiled nothing. What the page edited is read from
the STORES against the vault, not from a registry: a world's
registry lists the edits made under it, while the prototypes are the page's. No class MADE AT RUN TIME stands in
the page as it booted, so the return passes over none: one the loaded world defines (a definition among the file's
records) has its one-line defining text in the vault, and so a BOOT — the class as it was made, no member, no
category (`Class.bootRecord`) — and goes back to it, for the replay to give it its edits again; every other is
FORGOTTEN first (`SourceEditsRegistry.classesMadeHereNotDefinedIn`, `Class.forgetMadeAtRunTime`: its global, its
vault text, its app singleton, every record of it) — the teardown has destroyed every widget, so no instance of one
stands, and the confirm said so. A class the vault holds no text for — one the meta-system's constructor alone made
from a text of its own, a test's — has no boot and is left as it is. A member whose boot
source fails to apply is logged and left, and the return answers it among the ones it LEFT, with the
source, comment and category it was left running. The load's confirm names how many CLASS EDITS it would return —
a member once, however many of its three are away, and a class's comment and its category list one each, so a
category's rename counts as each member it refiled and the list ("returns N class edits to how they stood at boot",
`SourceEditsRegistry.editsAwayFromBootCount` over each meta-object's `editsAwayFromBoot`, the classes it forgets
left out: their edits go with them) — and how many classes made in this page it forgets ("forgets N classes made in
this page"), both in one clause (`whatALoadDoesToThisPagesCode`). Then the registry is
rebuilt from
`world.sourceEdits` (`SourceEditsRegistry.fromRecords`) and its **class-scope edits are replayed
BEFORE deserialization** (`replayClassEdits`, each record applied by its kind), so a shell
(`Object.create(prototype)`) already sees the edited methods; a definition makes nothing there — it HOLDS, applied,
where the page's class of its name stands made here from exactly its text in exactly its package, as the load's
third trip made it before anything changed or found it made (`SourceEditsRegistry._holdsToItsDefinition`,
`_standsAsDefined`). A record the meta-object refuses (a source that no
longer compiles, a note it does not take, a rename of a category the class lacks or to one it has), and a definition
its class does not stand as, is logged, not fatal, and counted as one the replay did not apply. The return answers how many edits it returned and which members
it left; the replay answers how many records it
applied; and when any edit returned or any record applied, the load tells the world its code changed
(`WorldWdgt.noteCodeChanged`, a class member edit's own notification): a load KEEPS its world, and
with it every cache the old code filled — measured lines, line breaks, immutable back buffers,
each keyed by content — so a page that already showed the edited class's widgets would otherwise
re-show the old code's look, one file making two worlds. The return to boot and the replay are
gated on `SourceEditsRegistry.canReplaySourceEdits()` (`Class?`) — class-scope replay drives the
META-SYSTEM (`Class.applyMemberEdit` / `removeMember`), and `Class` arrives only from
the class source directory (with the reflective layer, which the load fetches first wherever it can come —
§9 — or alone ahead of a lazy part). An artifact built `sources: "none"` therefore cannot replay them at all,
and says so once (the class-level records the replay did not apply → one `inform`) rather than dropping the user's
class edits silently — as does a build that lacks the class an edit names (the load first
brings in every lazy part that holds an edited class, §9). Instance-scope edits
ride the normal `{"$src"}` path on their own widget — those still load on such a build, since
they need only the compiler every profile ships. The rebuilt registry — the file's records, then each page
member the load could not return that the loaded world still runs as the page edited it, recorded with its comment
and category (`pageMembersStillRunning`: not one the file's own last record already describes) — is installed after
deserialize, with the rest of the world. A file/menu load confirms first, warning that a
snapshot can execute code (§4.12 of the plan). Proven fresh-session by
`serialization-roundtrip-headless.js`'s source-edit leg (`sourceEdits.*`): an `injectProperty`
method edit, and the add, save, rename and remove of a class's own member (`ClassMemberRef`'s steps, which an
inspector's gestures take), and
of a body member never edited (its rename recompiled so `super` follows it), each hold in a fresh
page exactly as the editing page left them; and a page that already showed a text before loading a file carrying a
class edit of it shows exactly what the fresh page shows (`sourceEdits.warmLoadEqualsColdLoad`).
A member's comment and category set by its edit, and a class's comment and its category list (one category no
member stands in among them), each carried by the file's records, hold in the editing page and in a fresh one
(`sourceEdits.classMemberNotesReplayed`, `sourceEdits.classCommentAndEmptyCategoryReplayed`); a duplicate and a
rename of a member whose text gives it a comment and a category carry both into the new member and into its record,
replayed alike (`sourceEdits.renameAndDuplicateCarryNotes`); and a record handed `""` for both, written by the save
and read back through JSON, clears the notes the member's text gives it (`sourceEdits.clearedNotesReplayed`).
A page's own edits — a class member edited, added and removed, another class's member saved, a file's member
re-edited, a boot member's comment and category alone, a class's own comment and category list — leave exactly the
file's edits away from boot when the file loads onto it (`sourceEdits.loadOverPageEditsIsTheFilesWorld`), the
page's own notes over the file's member and class give way to the file's (`sourceEdits.notesAreTheFilesAfterALoad`),
the confirm names how many class edits the load returns (`sourceEdits.loadConfirmNamesTheEditsItReturns`), and a
file carrying no records leaves the page at boot (`sourceEdits.loadReturnsThePageToBoot`), each member's notes and
each class's at boot included (`sourceEdits.loadReturnsMemberNotesToBoot`, `sourceEdits.loadReturnsClassNotesToBoot`,
the latter reading each class's category LIST). A page member the load could not return, which the loaded world
still runs, is in its registry and its next save with the comment and category it carries
(`sourceEdits.unreturnedPageEditIsRecorded`). The category verbs, each driven through a browser on a SHIPPED class's
prototype in a window — a category added to `ClassCommentRef` through its list's Add…; one of `ListWdgt`'s renamed
through its Rename… (the method and the field filed there both refiled, from ONE rename record and no member record)
and one of its methods moved through its row's "Move to category" (one member record carrying the category); and
`PackageRef`'s "initialization", which holds only the root class's default `constructor` and so no listed method,
removed through its Remove — each hold on the page, on the same page after its own save loads (returned to boot,
then replayed), and in a fresh page, and neither load says it cannot re-apply an edit
(`sourceEdits.categoryAddedReplayed`, `sourceEdits.categoryRenamedReplayed`, `sourceEdits.categoryRemovedReplayed`,
`sourceEdits.methodMovedToCategoryReplayed`); and the three classes' categories, changed by the verbs on the page or
by loading their save in a fresh page, are their categories at boot again, each list and every member's category,
after a load of a file with no edit on both pages (`sourceEdits.loadReturnsCategoryVerbsToBoot`). The vetting: a class record naming a method
category that is none, by shape or by name (a rename's either name among them), is refused before anything changes,
a page's class edit still in force after (`world.loadGuard.malformedCategoryRefused`); a class's comment that is no
text, or a class record of two kinds at once (a category list and a rename among them), is a malformed section
(`world.loadGuard.malformedWorldSectionRefused`); and the shapes a save writes — a member's edit with its notes and
with both cleared, a class's comment and a cleared one, a category list and an empty one, a rename of a category — pass
(`world.loadGuard.wellFormedEdgeShapesAccepted`). On a pre-compiled tree, where the meta-system parses
sources beside code already running, `fg homepage`'s production smoke loads a world file carrying the
class-scope edits of a core class (with the member's comment and category, beside a record of the class's own
comment) and of a lazy part's class, and holds them all in force after the load — or, on a tree with no
meta-system, holds that it says once that it cannot re-apply every one of the class records (`CLASS_EDIT_FILE_LOADS`);
and it loads a world file whose class record names a malformed method category and holds that the file is refused,
once, before anything changes — on a `sources: "lazy"` tree at the load's re-entry, once the reflective layer has
come, its meta-system holding the rule a category's name is judged by (`MALFORMED_CATEGORY_REFUSED`); and it loads a
world file DEFINING a class (`SmokeMadeWdgt`, a subclass of `RectangleWdgt`) and holding an instance of it, and holds,
on a `sources: "lazy"` tree, that the load brings the reflective layer in and makes the class before its teardown,
the saved instance its one instance, nothing said — or, on a tree with no meta-system, that the file is refused, once,
by the class's name, the desktop left as it was (`CLASS_DEFINITION_FILE_LOADS`).

Classes MADE AT RUN TIME, each through its list's Add… and removed through its Remove (the real steps,
`PackageRef.addClassNamed` / `removeClass`, on `index-sw.html`): a package's class with an object of it held in a
desktop widget's field; a widget subclass made in `RectangleWdgt`'s Subclasses list, given a member edit, a category,
a method moved into it and the category renamed, an instance, and an inspector on its prototype; and a subclass of
that with an instance. A fresh page holding none of them loads their save to every fact the making page read —
each class's text, package, superclass and own methods, the edits, the objects (each instance by its id), the
inspector —, the
file carrying their three definitions in order, and the load says nothing
(`sourceEdits.classMadeAtRunTimeLoadsInAFreshPage`); that load waits, and every class answers when its one teardown
begins (`sourceEdits.classDefinedBeforeTheTeardown`); the making page, a method added to EACH class after its save,
loads that save inline, saying nothing, the same class objects holding every fact as the save had them, that method
gone from each — the class with no superclass as from the two subclasses, since a replay over a class the return to
boot passed over would say nothing either, and only the method the save does not carry tells the two apart
(`sourceEdits.classMadeAtRunTimeWarmLoadReappliesEverything`); a class made, edited and removed leaves no record,
no class and no text, the page's save names it nowhere, and a fresh page loading that save makes no such class and
says nothing (`sourceEdits.removedClassLeavesNoRecord`); and a page that made classes and loads a world defining
none of them hears at the confirm that it forgets them, by number — a decline keeps them — and the load forgets
each: its global, its text, its place among the page's classes and under its superclass
(`sourceEdits.loadForgetsClassesTheFileDoesNotDefine`). The vetting of definitions: a text that is not the one line
or that names another class, a package that is no name or not this build's (`constructor` among them), a superclass
no part provides or one the file defines only after it, one class defined twice — each refused before the confirm
and the teardown, saying why, the desktop, the classes and the vault's texts kept
(`world.loadGuard.malformedDefineRefused`); and a definition of a shipped class, of the page's own class made here
under another superclass or from its very text in another package this build has, or of a browser global's name,
refused the same way, the page's own class in the words that say what to do
(`world.loadGuard.defineOfAClassThePageHasRefused`; a file defining a name a LAZY part provides is the parts rig's,
on `index.html`, where that part is absent — §9). Through the FILE opener (`serialization-file-roundtrip-headless.js`,
`FileLoading` on a fresh page): a world file holding a class made here makes it, as a subclass of its superclass, its
instance keeping its id (`file.madeHereClassWorldLoads`); a WIDGET file holding an instance of one, which carries no
definition, is refused as a person sees it — one inform naming the class, nothing added, the desktop kept
(`file.madeHereWidgetFileRefused`, which pins that outcome alone: the opener's up-front refusal and the deserialize's
own refusal of a class the page lacks give it alike, so that the widget-file opener refuses UP FRONT is the parts
rig's `WIDGET_FILE_REFUSED_UP_FRONT`, §9).

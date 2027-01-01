# Immutable value classes

Fizzygum's value classes follow Joshua Bloch's *Effective Java* treatment: minimize mutability,
share canonical instances, provide static factories where interning pays. This doc is the policy,
the inventory, the engine contracts, and each class's code form (§6). (History: `docs/archive/` — the immutability +
canonical-instances arc.)

## 1. The policy

A value class is **"new on change"**: every field is set at construction and never written again;
every derivation returns another (possibly shared) instance. The full policy essay lives at the
top of `src/basic-data-structures/Rectangle.coffee` — the canonical statement, including the
aliasing licence (a derived Rectangle may point at the old `origin`/`corner` Points, because
those can never change).

Consequences, all load-bearing:

- **No defensive copying anywhere.** Neither `Point` nor `Rectangle` has a `copy()` at all;
  caches (`Widget.cachedFullBounds`, clip-through caches, …) hand out their stored instances
  uncopied; accessors alias (`topLeft()`/`position()`/`bottomRight()` return the actual
  sub-Points).
- **Comparison is content, never identity.** `equals` everywhere; `Color.equals` adds an
  identity fast path. Nothing in src or tests may rely on two logically-equal values being
  distinct instances, or on two calls returning the same instance.
- **Enforcement is by convention + the byte-exact suite** — `# IMMUTABLE` headers, this doc,
  and the fact that a violation shows up as pixel drift or state corruption under the 300+
  SystemTests. Deliberately NO `Object.freeze` (in non-strict mode a write to a frozen object
  no-ops silently, so a dev-only freeze would make dev and prod BEHAVE DIFFERENTLY on a
  violation) and no grep-gate (plain `{x,y}` literals — e.g. `WorldWdgt.getCanvasPosition`'s
  deliberately-mutable result — are idiomatic and indistinguishable to grep).
- **The CLASS is live-editable; its instances are not.** Immutability is about a value's
  fields, not its class's code: a value class's members are edited in an inspector on its class, as any
  class's are (`Class.applyMemberEdit`, recorded and replayed by a world snapshot,
  `serialization-duplication-reference.md` §12), and its existing instances run the edited member
  at once, and every widget hears that code changed, as for any class edit
  (`WorldWdgt.noteCodeChanged`, a class member edit's one notification), since any of them may paint with it. So a value
  keeps no copy of what its own code derives from its fields — `Color.toString` builds its string on
  every call — because a copy on the instance is out of the notification's reach: it would keep
  answering what the old code computed. A cache of such a derivation, if one is ever needed, is ONE
  `LRUCache` the class holds, which empties itself when code changes. An
  inspector on a value INSTANCE stays read-only: a value services no instance edit protocol (`MemberRef.canEdit`),
  so its member editors have no Save and their text takes no typing.

## 2. The shortcut rule (canonical instances)

When an operation's result would be **value-identical** to an existing instance, the operation
returns that instance instead of allocating:

- **`this`** — e.g. `round()`/`floor()`/`ceil()`/`spread()` on already-integral geometry (the
  common case under the integer-placement policy), `add 0`, `scaleBy 1`, `insetBy 0`,
  `merge` with a contained rectangle, the TransformSpec withers when the value is unchanged.
- **A canonical constant** — `Point.ZERO` (from `multiplyBy 0`), `Rectangle.EMPTY` (from
  `intersect` misses, `zeroIfNegative`, `scaleBy 0`), the `Color` named constants,
  `ShadowInfo.NO_SHADOW`.

**The bar: exact `===` equality of every coordinate with what the allocation would have
produced.** Two consequences decided once, here:

- A `-0`-for-`+0` swap is accepted (`-0 === 0`; the codebase's own `equals` uses `is`;
  nothing distinguishes them; pixels cannot differ).
- NaN/Infinity inputs must FALL THROUGH to the allocating path: `x * 0` is NaN for non-finite
  `x`, hence the `Number.isFinite` guards on the ×0 shortcuts; comparison-based guards
  (`min`/`max`/`merge`/`abs`) are naturally NaN-safe because comparisons with NaN are false.

Also: a shortcut must not add work to the hottest common path — e.g. Rectangle's all-numbers
constructor branch deliberately has NO zero-check.

Type-dispatch inside guards is **duck-typed, not `instanceof`** (`delta.isZero?()`,
`scale.x is 1`) — the `instanceof-type-test` stink ratchet locks the type-test count.

## 3. Canonical constants and how they initialize

| Constant | Built by |
|---|---|
| `Point.ZERO` | deferred static |
| `Rectangle.EMPTY` | deferred static |
| `Color.ALICEBLUE` … `Color.TRANSPARENT` (137 lines) | deferred statics via `Color.createConstant` |
| `ShadowInfo.NO_SHADOW` (what `ShadowInfo.noShadow()` returns) | lazy memo on first `noShadow()` call |

The **deferred-static mechanism** (`src/meta/Class.coffee`, the static-field loop in the `Class`
constructor): a class-level value whose source matches `new <OwnClass> …` or
`<OwnClass>.create*(…)` is held back in `JS_staticConstantsBuiltWithClassItself_definitions` and
emitted after the rest of the class, so it initialises right AFTER the class exists instead of
during its definition. Two spelling rules:
the `new <OwnClass>` form must use **space-call style** (`new Point 0, 0` — a paren directly
after the class name defeats the regex), and factory names must start with `create`
(the regex is `\.create\w*`).

⚠ **A class-level constant must not reference ANOTHER class** unless a load-order edge
guarantees that class is already loaded — and the boot dependency scanner
(`src/boot/dependencies-finding.coffee`) sees only what a **class-declaration-level initializer
line begins with**: `CONSTRUCTION_IN_CLASS_DECLARATION` (`foo: new X …`) and
`CLASS_USE_IN_CLASS_DECLARATION` (`foo: X.…`). It never reads constructor defaults or method
bodies, and it never looks PAST the first term — a `new X` NESTED inside another initializer is
invisible. (`REQUIRES X` in a comment is the hand-written escape hatch for everything it cannot
see.) That nesting blind spot is why `ShadowInfo.NO_SHADOW` is a lazy memo inside `noShadow()`
rather than a class-level `@NO_SHADOW: new ShadowInfo new Point(0, 0), 0`: the Point mention
would sit nested inside the initializer, so no ShadowInfo→Point edge would exist, and on the
interactive dev page ShadowInfo can class-eval before Point exists (it did — a boot hang caught
by the smoke). Self-references are always safe (the deferral runs right after the class's own
definition).

**`Color` interning is two-tier:** `Color.create` consults the permanent table
(`Color._permanent`, seeded by `createConstant` — never evicted) and then the LRU
(`Color._cache`, 300 slots, 24h TTL). So a named constant stays THE canonical instance for the
whole session, while ad-hoc colors dedupe best-effort. Derivations (`mixed`, `lighter`,
`darker`) all route through `create` — never bare `new`, which would bypass the
dedupe. A colour HOLDS NUMBERS, normalized in one place (`Color._channel`, `Color._alpha`) that the
constructor and `create` (before it keys — its key is the components as text) both read: a component
given as anything else is read as a number, as a numerical pin reads its input (a text cell's `"200"`
is 200, a string alpha `"0.5"` the number 0.5), a channel is rounded, and -0 is 0 — so every spelling
of one colour is one colour, held one way.

## 4. The engine contracts (serialization / duplication)

- **Duplication**: immutable values declare `keptByReferenceOnDeepCopy: true`
  (`Point`, `Rectangle`, `ShadowInfo`, `TransformSpec`, `FormulaError`, `Formula`, `Paper`) — the Duplicator keeps
  the reference, no content walk (`Duplicator._cloneContentInto`). The check is FIELD-level:
  a value sitting inside a plain Array still deep-copies (harmless — just not shared).
  `Color` predates the flag
  and uses the shell hook `getEmptyObjectOfSameTypeAsThisOne: -> @` instead. ⚠ That shell hook
  is only safe for classes whose own properties are ALL primitives: the content-clone pass
  still walks own props, so on a Rectangle it would write cloned sub-Points onto the shared
  instance. For any new immutable, prefer `keptByReferenceOnDeepCopy`.
- **Serialization**: sharing round-trips as sharing (the object table is identity-keyed), but
  a canonical constant restores as a shared-but-fresh instance — fine, since nothing compares
  by identity; the next geometry op re-canonicalizes (e.g. `zeroIfNegative` hands back
  `Rectangle.EMPTY`). `Color` alone is serializer-special-cased (`{class:"Color", rgba:[…]}`,
  restored through `Color.create`, so color dedupe DOES survive a round trip). ⚠ If another
  value class ever gets a `TAG_BUILDERS` entry returning an interned instance, it MUST declare
  the explicit `populate: ->` no-op — omitting it drops to `assignProps`, which would write
  props onto the shared canonical instance process-wide. The Serializer does NOT read
  `keptByReferenceOnDeepCopy` (its symbolic-singleton concept is `wellKnownKey` /
  `WellKnownObjects` — for per-world rebindable singletons, NOT for value classes; never give
  a value class a `wellKnownKey`).

## 5. Inventory

**Fully immutable, with constants/shortcuts:** `Point`, `Rectangle`, `Color`, `ShadowInfo`,
`TransformSpec` (replaced whole via its `with*` withers — see
`docs/architecture/transforms.md` §2).

**Immutable by declaration (no shortcut machinery — small or cold):** `Point3D` (every op
returns a fresh instance), `TextEditingState` (undo snapshot), `CommandSpec` (SHALLOWLY
immutable — its `target`/`action`/`icon` fields reference live widgets), `MenuRowReflectionSpec`
(SHALLOWLY immutable — `source` is a live object, `readerName` a METHOD NAME resolved late
against it, and its optional `readerArguments` widget references and strings), `PinSpec` (SHALLOWLY
immutable — inert strings, but they are METHOD NAMES resolved late against a live widget),
`Paper` (a surface's background as its marks lay it, `paperForMarks`: a ground `Color` and the name of a wallpaper
pattern or none; a kept mark holds the one its stroke read, so a copy shares it and a save carries it as an ordinary
object), `SliderRange` (a TRANSIENT: derived on demand by `sliderRangeForPin`, applied, and dropped —
never stored, so nothing serializes or duplicates it, and it deliberately has no `equals`
because the equality a value class usually needs is the dataflow cutoff's and this never rides
an edge as a value), `MemberRef` and its subclass `ClassMemberRef` (SHALLOWLY immutable — `holder`
is a live object, `name` a member's name; a member editor holds one, and an inspector on one member has it as its
subject, so a copy and a save carry it as an ordinary object of its class: it declares no
`keptByReferenceOnDeepCopy`, since a copy taken together with its holder must point at the COPIED holder), `FormulaError`
(spec §9.5 purity law), `Macro` (with one sanctioned lazy memo, `_linkedCode`, filled by
`linkTo`), `Grid3D`/`PlaneGrid3D` (index arrays are built before
construction), the `InputEvent` family (events are values; `WheelInputEvent.fromBrowserEvent`
writes on the RAW browser event before construction, which is outside the value;
`WheelInputEvent` extends `InputEvent` directly, beside the `PointerInputEvent` family, not
through it. That family — `PointerdownInputEvent`/`PointermoveInputEvent`/`PointerupInputEvent`/
`PointercancelInputEvent`, one class per W3C pointer kind of event — has a PURE constructor; the
impure `world` read (`world.getCanvasPosition()`, to convert page coordinates to world
coordinates) lives in `PointerInputEvent.fromBrowserEvent`, the one static boundary, not the
constructor, so construction itself stays pure and every instance is immutable after).

**Deliberately mutable (do not "fix"):** `VerticalStackLayoutSpec` / `FrameContentLayoutSpec`
(working layout state, written by design), `WireSpec` (a controller's connection — the SAME
attachment-spec shape as the layout family, serialized with its widget and carrying knobs: its
`firesPerEvent` is flipped in place by the wire's own menu row. ⚠ It follows that a wire is never
SHARED between controllers — a duplicated controller deep-copies its records, or toggling one copy's
policy would reach the other's), `MultiClickRecognizer` (its header mandates
per-instance mutable state), `PreferencesAndSettings`, all containers
(`LRUCache`, `TreeNode`, `InputEventsQueue`).

## 6. A value as code: `codeForm`

Each of the five fully immutable classes answers `codeForm()`: CoffeeScript that evaluates to a value EQUAL to
the receiver, through the class's own constructor or factory, its numbers as they are (never rounded):

| Class | `codeForm()` |
|---|---|
| `Point` | `new Point 12, 68.5` |
| `Rectangle` | `new Rectangle 10, 20, 110, 70` — left, top, right, bottom (corners, not the extent) |
| `Color` | `Color.create 128, 128, 128`, with a fourth number only when alpha is not 1 — never a named constant, since two constants can name one colour (`GRAY`/`GREY`) |
| `ShadowInfo` | `new ShadowInfo (new Point 7, 7), 0.2` |
| `TransformSpec` | `new TransformSpec 30, 2, "slot"`, and the anchor last, `(new Point 3, 4)`, only where there is one |

`toString` stays each class's DISPLAY form, read by other code: `Color`'s `rgb(…)`/`rgba(…)` is the CSS string every
appearance hands the canvas, `Point`'s `12@68` rounds, `Rectangle`'s shows its origin and extent.

The method is the authority; the one PRINTER, `Utils.codeFormOf value` (core, beside `Utils.colloquialNameOf`),
asks a value for it and answers for the values that carry none: a number (`-0`, `NaN` and `Infinity` included), a
string (double-quoted, JSON-escaped, every `#` escaped so nothing interpolates — the spelling a member's name takes in
an injection's assignment too, `Widget.propertyAssignmentSource`), a boolean, `undefined` (and `null`, read as
`undefined`), an array, an object literal (an object whose prototype is `Object`'s), a `Date`, a `Map`, a `Set`, and a
Fizzygum class by its name. A widget, a function, an object of any other class, an object with no prototype, a
class's prototype, anything holding a value with no code form, and a cycle have none (`undefined`). A form standing
inside another (an element, an object's value, a `Map`'s or `Set`'s entry, a call's argument) is parenthesised
exactly when it is a call — CoffeeScript's implicit call would take what follows it as its own arguments — so a
component's form goes through `Utils.callFormOf`, as each `codeForm` above does. `Utils.printedFormOf value` is the code
form where there is one, else the value's printed form (its `toString`). It is what a member editor shows of a field
(`MemberRef.shownText`), so a Save of the text as shown stores what is held, and what a value's bubble shows
(`Widget._informOfValue`, a text's "Show selection").

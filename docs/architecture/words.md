# Words — one word per meaning

The words this codebase uses for a ROLE, stated once. Each means one thing wherever it is written: in a comment, a
doc, a test's name or text, an identifier. A second meaning gets its own word, and a thing no word here names is said
in plain words. It is the house law of [`regularity-principles.md`](regularity-principles.md) ("the name encodes the
role") applied to prose, and the same shape as the damage/dirty law in
[`appearance-paint-convention.md`](appearance-paint-convention.md).

## door — where a lazy part comes in

- **A door** is a place that awaits a lazy part before it names the part's classes: core's three doors into
  `meta-tools` (`Widget.spawnInspector`, `MenusHelper.openCodeBrowserAt`, `MenusHelper.findInCode`), the console's
  (`Widget.createConsole`), a launcher whose app is in a lazy part, a folder whose icons are, a file whose classes are.
  Every door awaits through ONE idiom, `world.parts.whenAllLoaded [parts], => …`, which runs inline when the parts
  are already in ([`build-and-packaging.md`](build-and-packaging.md) §2); `check-part-edges.js` reads that await as
  the guard of the class names inside it; and a door's callback that acts on a widget opens with a destroyed-check,
  the door-callback law (`PartsRegistry.whenAllLoaded`'s comment).
- **The Examples doors** are the Examples folder's five icons, each the door of a one-class part.
- A door is about the part's ARRIVAL. The same press, seen for what it opens, is an opener (below).

## opener — what opens a tool, a window or a file

- **An opener** is what a person or a program uses to open something: an app's desktop icon
  (`WindowedApp.createOpener`, `BinOpenerWdgt`), a menu's caller (a menu's rows are composed through its opener), the
  inspector's opener on a member (`Widget.spawnInspector subject, member:`), the code browser's
  (`MenusHelper.openCodeBrowserAt`), the world-file opener (`WorldWdgt.loadWorldSnapshot`) and the widget-file opener
  (`FileLoading`).
- When an opener's tool is in a lazy part, the opener is also a door. A sentence about the part arriving (the await,
  the door-callback law) says door; a sentence about what it opens, reads, refuses or titles says opener.

## funnel — the one method every caller goes through

- **A funnel** is the one method every path to an act passes, so the act's rule is kept in one place:
  `Widget._destroyNoSettle` (every death), `Widget._closeNoSettle` (every close), the drop funnel
  (`Widget.wantsDropOfChild`), `DrawingWdgt.openInWindowAt` (every fresh drawing's window, whoever opens it).

## scripting API — the calls promised to a program

- **The scripting API** is the set of calls a program — a script, a wire, a test's script — is promised it can
  make, and that keep their meaning as the code underneath changes. One of them is **a scripting-API call**: a
  promise answered by a value, never by a picture, held by the `SystemTest_script<Intent>` tests tagged
  `scriptingApi` (`src/macros/CLAUDE.md`, "Drive mode"). Each one says so in its own comment, a line
  `# scripting API`, its last, which `Class` keeps beside the member and reads by one method,
  `Class.marksAScriptingApiCall`, the one every reader asks (the code browser's "scripting API" row, which lists a
  class's own: [`method-categories.md`](method-categories.md) §1, and the gates): the marker, not a list, is where the
  API is written, and the scripting-API gate fails a marked call that no `scriptingApi` test makes, or whose no-op
  none of them notices ([`lint-and-static-checks.md`](lint-and-static-checks.md)).
  A class with gestures of its own names the calls that do their acts in its own comment (`# scripting API calls: …`),
  or says why it owes none (`# no-scripting-api: …`).
- **A public method** is any method whose name has no `_` (the tier scheme:
  [`layering-naming-convention.md`](layering-naming-convention.md) §1). Every scripting-API call is a public method;
  most public methods are not scripting-API calls. A class's public methods as a group are its public methods, never
  "its API".

## workpiece — what an app works on

- **A workpiece** is what the app a window holds works on, the object a program's calls for that app live on: a
  sheet, a document, a drawing, a panel, the widget a plain window was opened with. A window answers it
  (`FrameWdgt.workpiece`, each kind its own through `_myWorkpiece`: `GenericPanelWdgt` its panel, `DrawingWdgt` its
  drawing); an empty window has none, a window that loses its workpiece while it stands builds a fresh one (a Draw
  window a fresh drawing, as a Sheets window a fresh sheet), and a workpiece destroyed with its window is refused in
  words, never answered. A window's `contents` is its PAYLOAD, which can be a pane or a container around the workpiece, and which a
  Maker builds afresh when it loses it.

## apply, commit — a geometry corner

- **In a private method's name, `_apply…`, `_commit…` and `__commit…` name a geometry corner**: the widget's write
  of its own extent or place, sorted into the families of
  [`layering-naming-convention.md`](layering-naming-convention.md) §2. The layering gate's rule [K] holds every such method, of any class, to the
  groups of `lib/immediate-mutators.js` at the build, and the tier-naming gate to its family at run time, so a corner
  cannot go unchecked and a method that is none cannot take the words. A private method that is
  no corner is named for what it does: a cell edit accepted (`_acceptEditNoSettle`), a pending stamp laid
  (`_layPendingStamp`), a wire value delivered (`_deliverWireValue`), a row's reflection re-read
  (`_rereadReflectionNoSettle`), a saved class record replayed (`SourceEditsRegistry._replayClassRecord`).
- In prose, commit is a person's act, in two subsystems of their own, nowhere near a corner: a formula's text taken
  by what computes with it, the source entered into a spreadsheet cell (its public `SheetCellRecord.commitSource`,
  called by scripts and tests: [`../../src/spreadsheet/CLAUDE.md`](../../src/spreadsheet/CLAUDE.md)) or the text of a
  calculating node's formula box (its private `_takeTextAsFormula`), and a pending text laid into a drawing
  ([`paint.md`](paint.md)). `Class.applyMemberEdit` is the meta-object's one way to change a member; a rule or a verb
  applies; a commit point is git's.

## command — an act a person asks for

- **A command** is an act a person asks for by choosing it: a menu's or a command panel's row (`CommandSpec`,
  `CommandPanelWdgt`), a button's target (the graph's command edge, which confers nothing on storage), a key the
  world acts on rather than leaving it to the browser (`WorldWdgt.keyIsACommand`, which asks whoever the key goes
  to: the caret's or the editor focus's `actsOnKeyAsCommand`, or the world's own verbs).
- A method that changes something, as against one that only answers (a query), is a **settling** or an
  **effectful** method, the call-separation gate's two kinds (`check-call-separation.js`), never a command. A
  shell's command, a drawing context's drawing commands and LiveCodeLang's commands are the platform's words, each
  in its own place.

## verb — a named act, said with its family

- **A verb** is an act named by a word, most often the one method that does it, and it is always said with its
  family:
  - a **toolkit verb**, a `MacroToolkit` subroutine a macro calls (`src/macros/CLAUDE.md`), among them its row verbs
    (a menu's row, chosen by its label) and the verbs that press a list's verbs (below);
  - **a list's verbs**, the acts a list view offers, one button each in the band it ends in (`ListVerbsBandWdgt`:
    "add", "duplicate", "rename", "remove");
  - the **paint verbs**, the methods every paint tool inherits and paints through ([`paint.md`](paint.md) §4);
  - the **repaint verbs**, `_changed`/`_fullChanged` (`buildSystem/lib/repaint-verbs.js`);
  - the **wire verbs** (the one that wires, `unwireFrom` the one that un-wires), the **history verbs** (undo and
    redo) and the caret's **keyboard verbs** (`deleteLeft`, `deleteRight`: what a key asks for, callable by name).
- "Verb" keeps every family rather than a word each: the family always comes with it, so each reads clearly where
  it is written. Where two meet (a toolkit verb that presses a list's verb) the sentence names both families.

## frame — a window

- **A frame** is a window, a `FrameWdgt`: its bar, its grip, its docked bands, the frame a widget sits in
  (`enclosingFrame`). A widget's rectangle, the one the arrange engine grants and commits, is its **box** (the box
  commit, a box delta), never its frame. The browser's animation frame, one world cycle drawn (`frameCount`, "per
  frame"), keeps the platform's word.

## tier — a method's settle tier

- **A tier** is where a method stands in the settle scheme, and its name says so: public, `_`, `__`, `NoSettle`
  ([`layering-naming-convention.md`](layering-naming-convention.md) §1; the tier-naming gate holds the corners to it).
- A check's tiers keep the word in their own places, always with the check's name beside them: the self-tests' node
  and headless tiers, the vm-truth gate's tier 1 and tier 2, the storage audit's Tier A and Tier B. So does an icon's
  detail tier. No sentence was found where one of them meets a method's tier, and a rename would reach every rig's
  header for none. A past campaign's phase is named for what it did (the `*AndNotify` rename), not by its tier.
- **A settle** is the layout's: the cycle's settle of geometry, a method's settle tier
  ([`layout.md`](layout.md)). A promise **settles** in JavaScript's own word, fulfilled or rejected
  (`Promise.allSettled`; the macro toolkit's held answer, `{settled, value, rejected, reason}`); the toolkit has
  both, each said with its subject.

## Deliberately none of these

- A route to an act that is not one method ("each way content leaves a window", "one plant per path") is a way, a
  path or a route.
- A public setter a program or a wire calls, as against its private core, is a public setter.
- A menu that reaches a command row is the menu.
- An inspector list's own call that chooses for the person, as a click would (`chooseMember`, `chooseRowLabelled`,
  `_chooseRowAt`), is a choice call.

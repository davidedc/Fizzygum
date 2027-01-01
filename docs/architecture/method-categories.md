# Method categories — the `#:` marker, what a class's record keeps of its text, and the gate

How a class's source names the categories of its methods, what the meta-object keeps of that and of the comments
around its members, the verbs that edit a class's categories in a running page, and the build gate that holds the
marker. Present tense, verified against `src/` on 2026-11-29. The arc that builds on it (the code browser that lists a
class's categories, the verbs that edit them) and the measurements behind its shape live in
`docs/plans/inspector-browser-plan.md` (§5.9, §5.10, §5.14).

**The rule in one paragraph.** A class's text groups its methods by MARKER lines, `  #: <category>` at the member
column, each giving its category to every member after it up to the next. The parse that cuts a class's members out
of its text (`src/meta/Class.coffee`) keeps, beside each member's source, its comment and its category, and keeps the
class's own comment and the names of its categories. A marker is a comment: it excludes nothing and changes no
compiled byte. `buildSystem/check-method-categories.js` holds its form, reading the tree through that same parse,
and holds the classes that name no category yet to a budget that only falls.

---

## 1. What a method category is

A Smalltalk PROTOCOL: a name for a group of a class's methods by what they are for ("initialization", "accessing",
"testing"), so a reader finds a method by its purpose before its name. A category belongs to the class whose text
names it; a method stands in at most one. A class that names none has its methods in no category; a class that
names one gives one to every instance method it holds (§5, `MARKED_CLASS_UNMARKED_METHOD`). Categories group METHODS: a
field or a class-side member under a marker is kept in that category by the record (§3) but is never counted or
required by the gate, and keeps no category alive: a category holding fields alone is empty, listed only while the
class's list names it (`categories()`, §3). In a running page a METHOD is one a list of the class's members shows
(§3, `isAListedMethod`), so a root class's default `constructor`, which no list shows, is none either, nor is the
constructor the page generates for a class made here (`Class._myConstructorIsGenerated`: made here, its record holding
no constructor source), which no person wrote and no list shows.

The CODE BROWSER shows them (the Dev tools menu's "Code browser" row, and in developer mode the desktop menu's own,
both `MenusHelper.openCodeBrowser`): an inspector on
a class's prototype opens on its CATEGORIES list (`ObjectListWdgt._categoriesOfMySubject`), a `CategoryRef` per row,
"all" first (its name `undefined`), then "scripting API" where the class marks a call of its own, then the class's
`categories()` in their order, nothing chosen; a class that names none lists "all" alone (beside it at most its
"scripting API" row), "all" chosen as the list opens, so its members stand beside it at once. A category chosen opens, in
the next column, a member list on the class's prototype (`MemberListWdgt` with `opts.category`) listing the METHODS
whose category, as their OWN class gives it, is that name (the first link of the chain owning the name, then that
class's `categoryOf`: `MemberListWdgt.categoryOfMember`), so a field kept under a marker is never listed and Inherited
on adds a superclass's methods only where that superclass files them under the same name; its toggles are Methods and
Inherited, no Fields; "all" lists every member, as a class's member list does. Add… in a category adds a method stub
`->` filed there (`ClassMemberRef.addMethodIn`). The categories list ends in a band of verbs in every mode
(`ObjectListWdgt.verbsOffered`), each a step of a `CategoryRef` (§3's category verbs): Add… a category, whatever is
chosen (a step of a fresh "all" of the class, since it reads the class alone); Rename… the chosen one, never "all";
and Remove it while it is EMPTY, no METHOD standing in it (`Class.methodsFiledUnder`, the methods a category's list
lists) — those two the chosen row's own steps, each asking its category's one statement of why it cannot act
(`CategoryRef.whyItCannotBeRenamed`, `whyItCannotBeRemoved`: "all", "scripting API", a category the class has no more,
a category holding methods, counted), which the band's buttons read: a disabled one's tooltip gives that reason as its second
paragraph, and a press on it says it in a bubble beside the hand, acting on nothing. A METHOD the class
itself holds moves to another of its categories by "Move to category" on the menu over its row, in a category's list
or in "all" (§3). What stands on a category another list's step changed follows it at that step's notification: a
categories list re-reads its rows, a choice of a renamed category stays chosen under the new name — the inspector
opened on it and its member list following, the chosen row brought into view once the change has settled
(`noteCodeChangeSettled`) — and a choice of a removed one departs, closing what followed it
(`CategoryRef.asItStandsNow`); a category's member list follows its category's rename, listing it under the new name
(`MemberListWdgt._followMyCategoryNoSettle`), and on a category gone its Add… turns off; and at every code change
every member list re-filters where what it lists changed, wherever the step was taken — the methods standing in its
category (a move in another browser), or what a member it lists IS, its row's kind and dimming (a Save that makes a
class's field a method) — a chosen member that left it departing (`_followMyMembersNoSettle`). The opener on a
member of a class (`Widget.spawnInspector subject, member: name`) chooses that member's category first, "all" for a
method in none and for a field (`ObjectListWdgt.chooseTheCategoryOfMember`). The other readers are the meta-object's
accessors, a world snapshot's records (`serialization-duplication-reference.md` §12) and the gate.

The "scripting API" row (`CategoryRef.SCRIPTING_API_ROW`, the row's name as data, never re-cased) is no category: it
is computed as "all" is, standing for the class's own methods whose comment ENDS in the line `# scripting API`
(`Class.scriptingApiCallNames`, each `Class.isAScriptingApiCall`), so each of those methods stays in its own category
too. The marker has ONE reader, `Class.marksAScriptingApiCall`, which this row, the scripting-API gate's prelude and
the build's statements gate all ask ([`words.md`](words.md), "scripting API"). Its list lists the class's own marked
methods; Inherited on adds a superclass's, where that superclass marks it (`MemberListWdgt._standsUnder`, as a
category's list asks `categoryOfMember`). It is neither renamed nor removed, is no "Move to category" target (that
menu offers `categories()`), and its list's Add… stands disabled, its reason saying that a method joins the API by the
last line of its comment, with its values test. It shows only while the class marks a call of its own: a code change
that takes the last marker away takes the row with it (`CategoryRef.asItStandsNow`), and a marker given back brings it
back. A static call stands in no list of a prototype's members, so it counts for none.

## 2. The marker

```coffee
  #: accessing

  # my inspectors, left to right
  inspectors: ->
```

- **ONE form**: a line that is exactly two spaces, `#:`, one space, and the category's name
  (`Class::categoryMarkerRegex`, `/^  #: (.*)$/`). The name is lower-case words with one space between two, and no
  word of it OPENS with `extends` (`Class.isACategoryName`: `/^[a-z]+(?: [a-z]+)*$/`, and none of `/(?:^| )extends/`):
  the boot dependency scan (`src/boot/dependencies-finding.coffee`, `EXTENDS`, `\sextends\s*(\w+)`) reads a blank,
  then `extends`, then the word glued to it or after it, on any line of a class's text, a comment's included, as an
  edge — `#: extendsfoo` would make its class load after a class `foo`, `#: drag extends drop` after `drop`. (The scan
  reads one line at a time, so a name whose last word is `extends` reads no edge; the one rule refuses it all the
  same.) And the name is never `all`: "all" is the code browser's row of EVERY member, first in a class's categories
  list (a `CategoryRef` with no name), and a category of that name could not be told from it. A `#:` line whose name
  is no category's is no marker to the parse: it stays a line
  of the member's comment, and nothing throws (the build's syntax gate drives this parse over every file, where a
  throw fails the build) — the gate fails it instead (`CATEGORY_NAME_MALFORMED`).
- **It stands BETWEEN two members, at the member column** — before the first member included. A comment at the
  member column ends the body above it (`Class::topLevelCommentRegex`, `/^  #.*/m`), so a marker always closes the
  member above it and opens the STASH of the member below (the lines between a body and the next member's line), as
  every such comment does. That is also why a marker (or any comment) typed at the member column INSIDE a method
  cuts the method there: the rest of its body lands in the next member's stash and is never compiled
  (`STASH_HOLDS_CODE`). Never above the `class` line (the parse reads those lines as the class's comment), never
  after the last member (the parse drops what follows it), never at another indent (inside a body it is a comment of
  that method, read by nothing).
- **It gives its category to every member after it, up to the next marker**: a member's category is the last marker
  at or above it, and a member above the first marker has none. A category may open more than once in a class (a
  method that belongs to an earlier group takes that marker again above it, and no method moves in its file); the
  class lists it once.
- **A marked class is marked whole**: once a class names a category, every instance method of it stands in one, so
  the first marker stands above the first method.
- **Layout** (the house's, no rule): a blank line above a marker and one below it (or neither, where the two members
  stand with no blank line between them: next bullet), and the marker ABOVE a member's
  comment block, never between that block and the member's line: the blank line below a marker would cut the
  contiguous comment block directly above a header that `# thin-wrap-exempt:`, `# relayout-bounds-first-exempt:` and
  `# raw-screen-pointer-sanctioned:` are read from (`lint-and-static-checks.md` §5), and a sanction cut off from its
  header excuses nothing. No reader depends on the blank lines themselves: the parse takes a marker out of a stash
  whatever surrounds it.
- **⚠ A marker ends the SOURCE of the member above it**: that member's source runs to the marker's line, the blank
  lines before it included. So a marker goes AFTER the blank lines that already stand between two members, above the
  next member's whole comment block, with one new blank line below it; where no blank line stands, it goes alone,
  with no blank line on either side. Placed so, it changes no member's source, no member's comment and no compiled
  byte, at every place above a member in the tree (measured by placing one at each). Placed ABOVE the blank lines
  that stand there, it takes them out of the source of the member above; with a NEW blank line above it, it adds one
  to that source — the compiled output the same either way, the source string not. A change that places markers is
  proved by comparing every member's SOURCE string as well as the compiled output.

## 3. What a class's record keeps (`src/meta/Class.coffee`)

**One parse, two passes.** `getSourceOfAllProperties` cuts each member's source out of the text as it always has and
keeps each member's stash, as written, beside its name; a second pass, `_notesOf`, reads the stashes in the text's
order (`_commentAndMarkersOf`: a stash's marker names, and every other line as its comment). It answers
`[staticSources, instanceSources, notes]`, the two source stores at the first two positions, where every reader of
the parse reads them. `_parsedSource` adds the class's comment, read off the lines above the `class` line. Every
store is a RECORD STORE, keyed by member names with no prototype (`Class._newRecordStore`), and holds a member only
where there is something to say of it (`Class._keepIn`: `""` is no entry).

| Kept | Read as | Asked as |
|---|---|---|
| the class's comment | the lines above the `class` line, as written, the blank lines at its ends trimmed; `""` for none | `classComment` |
| a member's comment | its stash with the marker lines taken out, each line less the member column's two spaces (a line indented deeper keeps the rest), the blank lines at its ends trimmed; a blank line between two groups stays | `commentOf name` (`""` for none) |
| a member's category | the name of the last marker at or above it; none above the first marker | `categoryOf name` (`""` for none) |
| the class's category list | its markers' names, each once, in the order first met | `categoryNames` |
| the class's categories | the category list, then each other category a METHOD stands in, once, in the store's order: a field filed under a name off the list keeps it in no list; none for a class gone from the page (its global deleted or another class's) | `categories()` |
| whether a member is a METHOD | a function the class's prototype, as the page holds it, OWNS and ENUMERATES — what a list of its members shows (it walks a subject's enumerable names), so a root class's default `constructor` is none, nor the constructor the page generates for a class made here (`_myConstructorIsGenerated`): the one rule the categories, the empty test, a category's member list, the opener on a member and whether a member list shows a `constructor` row (`MemberListWdgt._showsTheConstructorOf`) all read | `isAListedMethod name` |
| the methods standing in a category | the class's members filed under it that `isAListedMethod` answers, in the category store's order: what a category's member list lists of the class's own, and what a refused Remove counts (`CategoryRef.whyItCannotBeRemoved`) | `methodsFiledUnder name` |
| whether a category is empty | no METHOD of the class stands in it (`methodsFiledUnder` answers none), as the category's member list shows none: a field filed there leaves it empty, and so does a constructor no list shows filed there alone (such a category is offered to Remove); never, for a class gone from the page | `isAnEmptyCategory name` |

Statics are read by the same pass into their own two stores (`staticPropertiesComments`,
`staticPropertiesCategories`), which no accessor reads. A member written twice keeps what its LAST writing says, as
its source does. `bootRecord` is the whole record as the class's text at boot gives it (the `SourceVault`'s text,
parsed again by `_parsedSource`): for a class made at run time (`Class.makeAtRunTime`) that text is its one-line
defining text, so its boot is the class as it was made, no member, no category; `undefined` for a class the vault
holds no text for, one the meta-system's constructor alone made from a text of its own (a test's class).

**What the record does NOT keep** (the vault holds the whole text, and nothing reads these): the blank lines at a
comment's ends (between a member's comment and its line, around a marker, around the class's comment); the spaces
around a member's colon (`name:   value` and `name: value` keep the same source); whatever follows the last member;
and where the statics stand among the instance members (two stores, each in the text's order). The comment a class
writes INSIDE its body before its first member is that member's comment, as the parse reads every stash. A `###`
block comment is no comment by `Class.isAComment` (its inner lines open with no `#`), so the gate reads one between
members as code (§5): write a comment as `#` lines.

**Where the comments show.** The code browser shows both kinds, each as the text a person edits: a class's comment in
the browser's body, chosen by its column's Comment toggle (`ClassCommentRef`: its Save refuses a text holding a line
that is no comment, naming that line, and otherwise sets it, `setClassComment`, and records it,
`SourceEditsRegistry.recordClassComment`); a member's comment above its recorded source in its editor, wherever that
text IS a class's record (`MemberRef.shownText`, `withLeadingComment`, below), and a Save splits the two back
(`ClassMemberRef.save`, `splitLeadingComment`), handing the comment on only when it differs from the member's own.

**The pure rules**, each in one place on `Class`: `isACategoryName name` (§2); `isAComment text` (every line blank or
opening, past its indent, with `#`); `splitLeadingComment text` — a member's text as an editor shows it split into
`{comment, source}` at its LAST leading `#` line (the comment is the leading run of blank and `#` lines up to it,
`""` where the text opens on code; the source is everything after that line, so a source opening on a blank line
keeps it); `withLeadingComment comment, source` — its inverse, the comment, a line break and the source, or the
source alone where the comment is `""`. The split of a join gives a member back its comment and its source unless the
source itself opens with a `#` line, or with blank lines and then one (a value written below its member's line, under
a comment of its own): no member of the tree does (measured by the record's proof, plan §5.9).

**The edits.** None of them tells anyone, as no meta-object edit does: telling is the caller's (the gesture records
and tells, serialization §12).

- `applyMemberEdit memberName, source, opts = {}`: `opts.comment` and `opts.category` are each KEPT as the member has
  it where the key is absent or `undefined`, SET where handed, and `""` CLEARS it (`undefined` is never the clear: a
  record carrying it would lose the key to JSON, which reads "keep"). A HANDED note is a person's or a file's, and one
  that is none — a comment that is not lines of comment, a category that is neither `""` nor a category's name — is
  refused before the compile (`Class._refuseNotes`), having changed nothing. A copy hands none: `opts.notesOf` names
  the member whose comment and category the edit CARRIES, as the stores hold them, unjudged (a duplicate's or a
  rename's copy, `ClassMemberRef._editCopyUnder`); a note handed beside it is set instead. So a note is judged only as
  it comes in from outside the stores, never one a class's text gave a member: a class the meta-system's constructor
  alone made from a text of its own (a test's class), whose text may hold a `###` block or code between two members
  (the parse keeps those lines as the next member's comment),
  keeps what its parse read there, and each of its members is still edited, duplicated and renamed.
- `removeMember memberName` drops the member's comment and category with its source.
- `setClassComment text` replaces the class's comment whole (lines of comment, `""` for none); `setCategories names`
  replaces the category list whole (distinct category names, in a reader's order, a category no member stands in
  included). A method's category stays the method's: one the list leaves out still shows in `categories()`, after
  the list's.
- The three CATEGORY VERBS edit the list, each refusing, having changed nothing, a name it cannot take — a new name
  (an add's, a rename's `to`) that is malformed (`Class._refuseAMalformedCategory`, the rule of §2, `""` included) or
  one the class's `categories()` holds already (`_refuseATakenCategory`); a category to rename or remove that is none
  of them (`_refuseAnyButMyCategory`) — and each compiling nothing.
  `addCategory name` appends a new category to the list, empty until a method is filed in it. `renameCategory from,
  to` renames the list's entry where it stands and refiles every INSTANCE member the category store files under
  `from`, fields included (as renaming a marker's line in the text refiles every member below it), each in its place,
  in the STORES ALONE: no member is recompiled, so a value a run wrote onto the prototype stays, and the statics'
  categories stay as they are (nothing reads them). A rename to the category's own name is refused as taken; a
  rename of a category only a method keeps off the list refiles and leaves the list as it is. `removeCategory name`
  takes an EMPTY category off the list (`isAnEmptyCategory`: a method standing there refuses it); a field filed
  under it stays filed, and keeps it in no list. Their callers are a categories list's steps
  (`CategoryRef.addCategoryNamed`, `renameTo`, `remove`: an add and a rename ask the same two rules first,
  `CategoryRef.whyNameCannotBeTaken`, and refuse a typed name by throwing a `Refusal` in their own words, which a list's
  gesture says beside the hand and a script catches; each then edits, records, tells once and answers true,
  serialization §12). A
  world load's replay calls `renameCategory` alone, for a rename's record: an add's or a remove's record is the list as
  the step left it, which the replay sets whole (`setCategories`).
- A METHOD moves to another category by no verb of its own: a move is `applyMemberEdit` of the source its function
  keeps, handed the new `category`, its comment kept (`ClassMemberRef.moveToCategory`, the "Move to category" row's
  step) — so it recompiles that one method, as any member edit does, and only a METHOD of the class's own
  (`isAListedMethod`), with its recorded source, moves: never `constructor`, a field, an inherited member, or a method
  a run replaced
  (`ClassMemberRef.categoriesToMoveTo` lists none for those, so the row is not offered).
- Away from boot: `Class.membersAwayFrom current, boot` lists each member whose source, comment or category is not
  its boot one (never the constructor); `Class.classNotesAwayFrom current, boot` names `"classComment"` and
  `"categoryNames"` where each differs; `editsAwayFromBoot` is both, the count a world load's confirm states
  (serialization §12). A category verb's edit reads there as what it left away: an add or a remove the list; a move
  its method; a rename the list AND every member it refiled, each counted once.

## 4. The vocabulary

RECOMMENDED, not closed: the names the marked classes use, each with ONE meaning across every class that uses it,
and what belongs there. A name is never bent to fit the list, and the list never bent to fit one class.

| Category | What belongs there |
|---|---|
| initialization | the constructor and what builds a new instance's state and children (`_buildAndConnectChildren`, `createAppearance`) |
| accessing | reading and writing the object's own state, a field's getter and setter, where no topic below claims it — a field setter a pin also names included (`Widget.setColor`, `StringWdgt.setText`) |
| testing | the questions that answer true or false of the object (`isZero`, an `is…`, `has…` or `can…`) |
| geometry | position, extent and bounds, their setters, and the mapping between planes |
| layout | how the object arranges its children and is arranged: `_reLayout` and its kin, a layout spec's knobs |
| drawing | how it paints: its appearance, its back buffer, what it marks changed |
| colour roles | the fills and strokes a surface wears BY ROLE, from the theme, rather than a colour of its own (`_surfaceFill`, `_surfaceStroke`, `ViewportWdgt.paneFillRole`, an icon appearance's ink and paper) |
| hit testing | where a press lands and what catches it (`Widget.catchesPointerAt`, `boundsContainPoint`, a scroll bar's part met on a pointer's arrival) |
| event handling | what pointer, keyboard and wheel input does to it: presses, clicks, hovers, keys |
| drag and drop | being grabbed, carried and dropped, and taking drops (`grabsToParentWhenDragged`, `_reactToBeingDropped`) |
| scrolling | a scroll offset and how it moves: the scroll policy, a stroke's or a wheel's scroll, scrolling near an edge while dragging, bringing a part into view (`ViewportWdgt.scrollTo`, `ListWdgt.scrollRowIntoView`, `InspectorRowViewportWdgt.revealColumn`) |
| docking | a window as a dock host and as a band: what it answers its docks (`FrameWdgt.edgeDocks`, `edgeDockBodyBox`) and is told by them (`noteBandDocked`), re-siding and floating out (`dockAtSide`, `floatOutOfDock`), a toolbar's thickness in a slot (`ToolbarWdgt.dockThickness`), a document's docked toolbar |
| handles | the resize and move handles, a window's resize grip and what keeps them usable (`Widget.showResizeAndMoveHandlesAndLayoutAdjusters`, `FrameWdgt.offersAResizeHandle`) |
| visibility | a widget's own showing, hiding and collapsing, and the queries that ask whether it shows (`show`, `hide`, `collapse`, `isInCollapsedSubtree`): these stand here, never in lifecycle |
| edit mode | the edit/view switch and what it turns on and off (`isInEditMode`, `enableDragsDropsAndEditing` / `disableDragsDropsAndEditing`, a window's edit toggle) |
| notifications | what it is told of a CHILD's change and what it tells others: the `_reactToChild…` callbacks, the `note…` methods of a class with no topic for them (`WorldWdgt.noteCodeChanged`) |
| structure | its place in the widget tree: adding and removing children, its parent, the queries that walk the tree |
| storage | the bin and the shelf: what keeps a widget reachable there, and the edges the storage classifier reads (`graphEdgesOut`, `TreeNode.isInStorageButReachable`) |
| shortcuts | the shortcut widgets that stand for another (`createReference`, `_buildShortcutWidget`) and the icon that represents a thing (`representativeIcon`) |
| lifecycle | stepping, and the end: closing, trashing, destroy and teardown (`step`, `close`, `moveToTrash`, `fullDestroy`) |
| menus | the menus it builds and the rows it adds (`addWidgetSpecificMenuEntries`, `buildContextMenu`) |
| pins and dataflow | the pins it advertises, a getter or setter that exists FOR a pin (`ViewportWdgt.getScrollX`, `SliderWdgt.getValue`), wires and their firing, its part in the dataflow engine (`pins`) |
| evaluating code | running code a person typed against its receiver, and reporting what that code did (`Widget.evaluateString`, `TextWdgt.runSelection`, a code receiver) |
| copying and serialization | duplication, saving and restoring (`fullCopy`, `_afterCopyOrRestore`, `_reactToBeingCopied`, `_afterDeserialization`) |
| printing | the text that names or describes it (`toString`, `colloquialName`) |
| private | a helper with no topical home — NOT every underscored name: the underscore already says private, and a `_setXNoSettle` core stands with the `setX` it serves |
| comparing | on a value class: equality and order (`equals`, `lt`) |
| converting | on a value class: making another kind of value from it (`asArray`) |
| arithmetic | on a value class: `add`, `subtract`, `multiplyBy` and their kin |

**Four rules the tree follows** where a method could stand in two:

- **A callback about a CHILD stands in notifications; one about my OWN event in that event's topic.** Every
  `_reactToChild…` of a marked class (dropped, removed, grabbed, collapsed, a child's colour changed) is a
  notification;
  `_reactToBeingDropped` / `_reactToBeingGrabbed` are drag and drop, `_reactToBeingAdded` structure,
  `_reactToBeingCopied` copying and serialization. A hook that runs BEFORE an act on a child, to prepare for it,
  stands with that act (`FrameWdgt._beforeChildCollapsed` in visibility, `_beforeChildDropped` in drag and drop).
- **A getter or setter that exists FOR a pin stands in pins and dataflow; a field setter a pin also names stays in
  accessing or its own topic.** `ViewportWdgt.getScrollX` and `SliderWdgt.getValue` exist to be read by a wire;
  `Widget.setColor` is a field's setter that `Widget.pins` also offers.
- **A `note…` method goes with its class's topic where it has one**, else notifications: `ToolbarWdgt.noteDockedOn`
  is docking, `FrameWdgt.noteMyGripCameOrWent` handles, `WorldWdgt.noteCodeChanged` a notification.
- **A menu BUILDER stands in menus even when its rows' actions stand in a topic of their own**: the chooser
  `Wiring.openTargetPropertySelector` is menus, while the setters its rows call are pins and dataflow.

**A class names a category of its own** where none of these fits, and the tree's marked classes do so often, in the
words a class already used for its parts: the inspector's choosing, filtering, finding, member editing, views, trail
and splitting; a text's measuring, fitting, style and selecting; a window's title bar; the world's damage and world
cycle; a value class's rounding. Such a name keeps ONE meaning wherever it is reused (`choosing` across the
inspector's classes, `docking` from `FrameWdgt` to the toolbars and the maker documents, `scrolling` from
`ViewportWdgt` to the lists). A reader finds a class's names in its text, its markers in order (`grep -n '^  #: '
<file>`), or in a page as `<Class>.class.categories()`; and every name the tree uses with
`grep -rh '^  #: ' src --include='*.coffee' | sort | uniq -c`, which is where a new class looks for the name an
existing one already gives a meaning before making one up.

Each name passes `Class.isACategoryName`; so must one a class makes up. "colour roles" spells colour as the house's
prose does, where code names say `color`.

**A stated limit: a FIELD takes the category of the marker above it.** A marker names METHODS (§1), but the record
gives every member after it its category, a field included, by its place in the file. So `Widget`'s
`step: noOperation`, a field standing among the layout methods, reads "layout", while every `step` that is a method
is lifecycle. Only moving the field, into the run of a lifecycle marker, changes that; a marker cannot, since a
marker needs an instance method under it (`EMPTY_CATEGORY`), and nor can a page's "Move to category", which moves
methods alone (§3), while a page's rename of the category refiles the field with its methods.

## 5. The gate — `buildSystem/check-method-categories.js`

A row of `buildSystem/gates.js` (row 35, run on every build but a `--noSyntaxCheck` one, whatever the flavour ships),
over the compiled sources: `src/` and the tests repo's harness. Its rules, each by its class
(`lint-and-static-checks.md` §3b):

| Rule | Class | Fails on |
|---|---|---|
| `MARKER_MISPLACED` | B, zero | a comment line opening `#:` where no marker is read: at any indent but the member column's two spaces (inside a member's code, a comment of it), above the `class` line (it is the class's comment), or in a compiled file that holds no class (`src/boot/*`) |
| `CATEGORY_NAME_MALFORMED` | B, zero | a `#:` comment at the member column the parse does not read as a marker: its name is no category's (§2), or no single space follows the `#:` |
| `STASH_HOLDS_CODE` | A, zero | a line the parse DROPS — above the `class` line, in a stash, after the last member — that is no comment (`Class.isAComment`): code the meta-system never compiles. A comment or marker typed at the member column inside a body ends the member there, and the rest of the body lands here |
| `EMPTY_CATEGORY` | B, zero | a marker with no instance method under it before the next marker or the class's end, each marker judged |
| `MARKED_CLASS_UNMARKED_METHOD` | B, zero | in a class that names a category, an instance method above its first marker |
| `UNMARKED_CLASSES_ABOVE_BUDGET` | C | the classes holding an instance method and naming no category are more than `UNMARKED_CLASSES_BUDGET`'s number for their repo |

**It reads the tree as the product does**, so the gate and the page cannot disagree: the tree's own `Class.coffee`,
loaded by `lib/meta-compiler.js` as the syntax gate loads it, parses each class file (`_parsedSource`), and each line
of the file is read as the parse reads a stash (`_commentAndMarkersOf`); each member is placed on its file's lines by
`lib/meta-compiler.js` `placesOfMember`, the rule `lib/call-sites.js` places one by too (a member written twice at
its LAST writing, the one the parse's store keeps); the `#:` comment lines are spotted by `lib/coffee-mask.js` (the
lexer's reading: a `#:` inside a string or a heredoc is no comment, so no marker-shaped line), while whether a
dropped line is comment or code is the meta-system's own rule, `Class.isAComment`; a member is a METHOD when its
source opens with a function literal, read by the product's own `Widget.functionLiteralReading`, compiled from
Widget's own record. Fields and
class-side members are never counted. And it reads each member's category back off the lines and holds it to the
parse's: a disagreement means the two readings drifted, and nothing is judged. Why the shared method-header matcher
is not its reading: `lint-and-static-checks.md` §6b.

**The budget counts CLASSES, one number per repo** (`UNMARKED_CLASSES_BUDGET`: Fizzygum's `src/`, the tests repo's
harness; `meta/Class.coffee` counts like every class), each with its dated reason beside it: a class holding an
instance method and naming no category counts once, however many methods it holds. So a method added to a class
nobody has marked costs nothing, and a NEW class holding a method lands marked whole — or raises its repo's number
in the same change, for the reason the advice names: a class that comes out of an unmarked one by a mechanical move
whose methods nobody re-read. A split of one unmarked class into two adds one to its repo's count; a move between
the two repos adds one to the count of the repo it lands in (and the other's falls by one); a rename within a repo
moves no count. A class marked whole lowers the count, and the run prints `UNDER` with the number to lock in — a
pass, so the build the first marked class lands in is green.
Markers placed by a name rule nobody read, or every method under one name, are the wrong answer to it.

**Exit 2, never a verdict, when it measured nothing**: the meta-compiler does not load; a reading it asks of the
meta-system is gone (`_parsedSource`, `_commentAndMarkersOf`, `classRegex`, `Class.isAComment`, Widget's
`functionLiteralReading`) or answers another shape; the parse keeps no categories; a class it cannot parse or whose
class line it cannot find; a member whose source stands nowhere in its file, or a line two members' sources claim; a
text the lexer refuses; a member's category read off the lines that is not the parse's. In
`check-method-categories-selftest.js` (on every build) the control passes at its budget or under it (`-- UNDER` and
its NOTE), as the tree stands; every rule fires on its own plants and no other (`#: extendsfoo` among the malformed
names); three runs that measure nothing read exit 2, each beside a planted violation it must not judge; and a tree
one UNDER its budget — one counted class taken out of the copy, since no plant can lower a count — passes with exit
0, `-- UNDER` and the NOTE naming the lower number, firing no rule. Each fired rule prints its advice
(`lib/gate-advice.js`); the control and the run under its budget print none.

**What it cannot see**: a class made at run time (it has no file: its one-line text holds no member and no marker,
and every member and category it comes to hold is an edit's, judged as it is made — a member's category by
`applyMemberEdit`, a category's name by the category verbs, `Class.isACategoryName`); a class a test or a rig makes
from its own text (its record keeps whatever its text says); a member that is a
function only at run time (`foo: someFunctionMadeElsewhere` is no method by its source's reading); whether a
category's NAME fits the methods under it, which is a reader's judgment, by §4.

## 6. It excludes nothing

A marker is no successor of the two retired exclusion markers (`check-region-markers.js`, `check-whole-file-markers.js`,
`lint-and-static-checks.md` §3), whose lesson stands: invisible, text-level EXCLUSION is the wrong tool. A marker
removes no line from any build, and the compiled output of a class is the same byte for byte with or without its
markers; what it adds is a name the record keeps.

## See also

- `lint-and-static-checks.md` — §3 (the gate's row), §3b (its rules' classes), §5 (the marker among the in-code
  markers), §6b (why it reads members off the parse, not the shared matcher).
- `serialization-duplication-reference.md` §12 — the records that carry a member's comment and category, a class's
  comment, its category list and a rename of one of its categories, and a world load's return to boot.
- `docs/plans/inspector-browser-plan.md` §5.9–§5.12, §5.14 and §6 U5–U8 — the arc that built this, the code browser
  that shows it, and the verbs that edit categories.

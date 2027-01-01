#!/usr/bin/env node
'use strict';
// check-complexity-ratchets.js — two RATCHETS in the check-stinks.js style, each a BUDGET
// (docs/architecture/lint-and-static-checks.md §3b): a recorded value that may fall, and rises only in the change that
// needs it, its dated reason beside it (docs/archive/top-10-cleanups-plan.md §8 step 1).
//
// METHOD COUNT. The four classes that grew with nothing holding them — Widget, WorldWdgt, ActivePointerWdgt and
// FrameWdgt — each hold at most METHOD_CEILINGS' count of methods: the lines of its file that open a method, instance
// or class-side, by the ONE definition of a method header (lib/coffee-method-header.js METHOD_HEADER and
// STATIC_METHOD_HEADER — a wrapped signature counts once, a parameter default holding a call counts). Methods, not
// lines: a line ceiling would punish the comments this project asks for. A class under its ceiling prints UNDER:
// lower the ceiling here, to lock the gain in. A class over it fails; when the right shape needs the member — a named
// helper, a public method, an intent-named notification, the member's natural home, a long method split into its
// phases — the ceiling rises in the same change.
//
// COGNITIVE COMPLEXITY. No function of the compiled sources (src/ and the tests repo's harness, lib/source-files.js
// compiledFiles) scores above COMPLEXITY_CEILING — 15, the published default of SonarSource rule S3776, which the
// analyzer implements — unless it is RECORDED below: a record may fall, and rises only with a dated reason beside it.
// A function above the ceiling with no record fails. It is RECORDED, its dated reason beside the entry, when it is born
// of a split that lowers a recorded parent, or when no real seam remains to split it along (state threaded through
// many-parameter helpers, or a cut across a try/finally, is no seam). A function's key is `Class#method` (instance side),
// `Class.method` (class side), or `<file>#name` for one outside any class (a boot file's). A recorded one that fell
// prints UNDER (lower its record); one that fell to the ceiling or below, or that no longer exists, leaves its entry
// excusing nothing: STALE, delete it. The harness's records (RECORDED_IN_HARNESS) are judged like src's: the harness is
// always read (the build requires the tests repo). The analyzer is the coffeescript-cognitive-complexity package
// package.json pins, loaded by lib/cognitive-complexity.js on the CoffeeScript the records were measured on (MEASURED_ON).
//
// RULES: METHOD_COUNT_ABOVE_CEILING, COMPLEXITY_ABOVE_CEILING (a function above the ceiling, not recorded),
// COMPLEXITY_ABOVE_RECORD (a recorded function risen), STALE_ALLOWLIST_ENTRY (a ceiling naming no class file, a record
// naming no function above the ceiling). A failing run prints, once per budget rule that fired (the three but the stale
// entry, whose own line says what to do), what its number holds back and when a raise is the answer
// (lib/gate-advice.js). Exit 0 clean, 1 a rule fired, 2 nothing could be measured — no CoffeeScript
// MEASURED_ON found, no analyzer installed (`npm ci` in Fizzygum/), or a source the analyzer cannot parse (it parses each whole file as CoffeeScript 2.7 does, so a
// spelling only the browser's meta-system accepts — a bare `super` followed by a postfix `if` — must be spelled
// `super(…)` or stand on its own line). That every rule bites is proven on every build by
// check-complexity-ratchets-selftest.js.
//
// Run from Fizzygum/ (the build's gate table does): node ./buildSystem/check-complexity-ratchets.js [--src=DIR]
// [--tests-repo=DIR] — the rails check another src tree or tests repo (a copy carrying a plant).

const fs = require('fs');
const path = require('path');
const { rejectUnknownArgs, rejectPositionalArgs } = require('./lib/cli-args');
const { compiledFiles, sourceRoots, sourceName, SOURCE_RAILS } = require('./lib/source-files');
const { METHOD_HEADER, STATIC_METHOD_HEADER } = require('./lib/coffee-method-header');
const rules = require('./lib/gate-rules').forGate(__filename);
const { adviceLines } = require('./lib/gate-advice');

const ARGV = process.argv.slice(2);
rejectUnknownArgs(ARGV, [...SOURCE_RAILS], 'complexity-ratchets');
rejectPositionalArgs(ARGV, 'complexity-ratchets', 'a src tree is named with --src=DIR');
const ROOTS = sourceRoots(ARGV, 'complexity-ratchets');

// the classes held, their files (src-relative) and their ceilings — recorded 2026-11-13 at the tree's own counts,
// lowered whenever a class holds fewer, and raised, the dated reason beside the number, when the right shape needs a
// member
const METHOD_CEILINGS = {
  // raised 391 -> 392 on 2026-11-16, owner-approved (the right shape over the count): sitsInViewModeContent, the one
  // question "do I sit in content in view mode", asked by the world's editable focus and by a text's own menu.
  // Raised 392 -> 393 on 2026-11-20 for the editing residue's follow-ups (loop 3, H4b), the owner's grant of one dated
  // raise and the right shape over the count: actOnLayoutKnobFromMenu, the one funnel through which a layout spec's
  // menu rows name the widget's knob by reader (a row names an outside widget's PART by the widget plus a name), so a
  // copied pinned "Layout in stack" or "Layout in row" menu drives the real spec, not a clone. Raised 393 -> 394 on
  // 2026-11-20 under the owner's standing ruling of 2026-11-16 (the right shape over the count):
  // isLeftOutOfCopiesAndSaves, the one question both walkers ask of a widget the world keeps in a tree (the text
  // caret, an ephemeral overlay), so a copy or a save of what it stands in leaves it out. Lowered 394 -> 393 on 2026-11-22:
  // isVisuallyTransformed is the one answer to whether an island turns or scales a widget, so its private twin,
  // which only the dock band asked, is gone. Raised 393 -> 394 on 2026-11-22 under the owner's standing ruling of
  // 2026-11-16 (the right shape over the count): boxPresentedToOverlays, the box every widget presents to an overlay
  // laid over it, answered on Widget, overridden by a viewport keeping a margin, and asked plainly by its readers.
  // Raised 394 -> 395 on 2026-11-22 under the same ruling: _removeFromTreeNoSettle, the core of removeFromTree, which
  // settles round it as every public structural mutator does (the end-of-cycle capstone found the bin's close button
  // and "Make pointer" leaving the removal's layout to the end of the cycle). Raised 395 -> 396 on 2026-11-22 under
  // the owner's standing ruling of 2026-11-16 (the right shape over the count): _addMyDivisionCellMenuEntries, the
  // division-cell submenu step every cell offers and the layout chrome overrides with nothing. Raised 396 -> 397 on
  // 2026-11-25 under the same ruling: _informOfValue, the VALUE funnel beside inform (the message funnel): a bubble
  // titled with a value's printed form, shown as it is, never re-cased as a message is. Lowered 397 -> 395 on
  // 2026-11-25: the code prompt's funnel (textPrompt) and the one-text reader of a paint tool's code (injectProperties,
  // compilePropertyAssignments and its two helpers) are gone, a tool being an object the inspector edits; in their
  // place the opener's verb for "edit my code" (inspectMemberToEdit), its menu row (_addEditCodeMenuEntry) and the one
  // body every holder's member edit shares (injectPropertyInto). Raised 395 -> 396 on 2026-11-26 under the
  // owner's standing ruling of 2026-11-16 (the right shape over the count): keepSourceWith, the kept-source store's
  // one writer, so a paint tool keeping the text of a member it could not make writes no private field of Widget's
  // Lowered 396 -> 395 on 2026-11-27: _moveBottomSideTo went with its one caller, ListWdgt._applyExtent (a list's
  // growth moved its rows inside its pinned plane, by whichever extent a frame applied: a render the cadence chose).
  // raised 395 -> 401 on 2026-11-27 under the owner's standing ruling of 2026-11-16 (the right shape over the count; the
  // inspector-browser plan's U3.2, the owner's ruling L15): a Children list offers the widget menu's Duplicate and Delete
  // where the menu offers them, so the menu's guards are statements both ask — _widgetToAskMenuTo (which widget a
  // right-click asks), developerMenuReachesMe (does the right-click reach my own menu), windowClosedInMyPlace (the close
  // redirect, three inline copies made one) — and Duplicate asks its OWN question: copyPlaceBesideMe (the next place,
  // free, or none) with duplicateBesideMe (a copy beside its original) and _standCopyFreeIn (a free copy's treatment, one
  // statement the menu's Duplicate shares). Lowered 401 -> 400 on 2026-11-29 (the inspector-browser plan's U9): the caret's
  // clamp asks a string field to scroll its text, so _moveRightSideTo, its one caller gone, is deleted. Raised
  // 400 -> 402 on 2026-12-05 (the content-room plan's §3.2, U2): a Maker's content asks its window two questions,
  // through its islands -- standsInWindowPageGutter (moved here from StretchableWidgetContainerWdgt: a sheet, a page
  // and a drawing area now ask it for their edges) and showsExtentInWindow (room kept and edit mode: their fill) --
  // one home for the three content classes, which share no other base
  // 402 -> 404 on 2026-12-07 (large-window SWCanvas drag, docs/architecture/occlusion-culling.md §2c and the
  // rounded-outline paint): _partsWhereMyShadowCanShow (the shadow pass paints only round the caster's own opaque
  // covered rect, which its content then fills) and _rowsClearOfMyCornerSquares (the rows a rounded clip cannot cut,
  // painted without it) -- both questions about my own paint, beside opaqueCoveredRect and _areaReachesACornerSquare
  // 404 -> 406 on 2026-12-08 (island buffer truth, docs/archive/island-buffer-truth-plan.md U2: a widget painted into
  // an island's buffer remembers its place ON THAT BUFFER): _rectOnBufferOf (a rect of my plane as a place on the
  // buffer of the island rastering me) and _carryRectToScreenFrom (mapRectToScreen's walk begun at a given root, which
  // an island also begins at itself to carry a place on its buffer to the screen) -- both walks of mine, beside
  // mapRectToScreen. Raised 406 -> 407 the same day (the plan's U3, a buffer is told of a change it cannot show yet):
  // markOnTheBuffersAboveMe, the intent-named mark a widget that is not showing makes on every island buffer above
  // it, which the flush's lanes ask of such a widget. Raised 407 -> 408 on 2026-12-08 (a turned frame docks,
  // docs/archive/highlights-paint-time-records-plan.md U1): _shedFigureForDockNoSettle, the dock's counterpart of
  // _reExpressFigureForPlaneOfNoSettle beside it (a bare payload answers itself; a tilt's figure sheds its island).
  // Raised 408 -> 411 on 2026-12-08 (highlights as paint-time records, the same plan's U3, which deletes the three
  // highlight classes): _paintOverlaysOverMySubtree (the one tail every content-paint calls: the selection ring,
  // then the highlights), _paintMyHighlights (the records the world files under me, painted over my subtree) and
  // noteHighlightsChanged (the intent-named notification the world sends a painter whose records changed).
  // Raised 411 -> 412 on 2026-12-11 under the owner's standing ruling of 2026-11-16 (the right shape over the count;
  // the two-mode tests plan, Phase 9, gap 4, ruled 2026-12-10): duplicate, the menu's Duplicate as a step a program
  // takes, answering the copy and throwing its refusal, which the menu's gesture now says.
  // Raised 412 -> 413 on 2026-12-11 under the same ruling (the plan, Phase 9, gap 9, ruled 2026-12-10 15:48):
  // _reRecordStatedPlace, the one helper the five public geometry setters share to re-record a program's stated place
  // where a holder keeps proportional records. Raised 413 -> 414 on 2026-12-11 under the same ruling (gap 11):
  // restoreFromStorage, a program's way back out of the bin or the shelf, close's twin on the class that closes
  // Raised 414 -> 416 on 2026-12-11 under the same ruling (gap 9's second half, a nest by data, ruled 10:07): embed,
  // a program's nest, and _takeInAsDropped, the way into a container the hand's drop and the nest share, so a nest
  // takes the drop's own steps (the hand's gutter move went into it: ActivePointerWdgt one fewer).
  // Raised 416 -> 418 on 2026-12-12 (the words-and-api follow-up's Q9b, the owner's ruling QB6 (a) of 13:45: a widget
  // standing in a document is aligned by a marked call on the widget, its layout spec staying internal): alignInStack,
  // the alignment tools' act on a stack element and a program's call, and alignmentInStack, its reader.
  // Raised 418 -> 419 on 2026-12-12 (the words-and-api follow-up's F4 item 5, under the standing ruling of
  // 2026-11-16, the right shape over the count): _whyAProgramCannotPlaceMe, the one statement the five public geometry
  // setters ask before acting, so each refuses aloud a widget its holder's layout places rather than doing nothing.
  // Raised 419 -> 420 on 2026-12-12 (the follow-up's F6, the owner's "harmonise how the two apps handle this" of
  // 23:15, under the standing ruling of 2026-11-16): isBeingEmptied, the one question every holder that rebuilds a
  // lost part asks, in place of the flag and _fullDestroyNoSettle override five classes each kept (five methods fewer).
  // Raised 420 -> 421 on 2026-12-15 under the owner's standing ruling of 2026-11-16 (the right shape over the
  // count): yieldsPointerAt, the one question the hand asks of a pointer target whose box is not all substance.
  // Raised 421 -> 422 on 2026-12-21 under the same ruling (the marks-as-widgets plan, P7, grant 3): takesMarks, the
  // one surface question the hand's climb asks of every widget it passes, false here, true where a class says so.
  // Raised 422 -> 423 on 2026-12-24 under the same ruling (the undo-of-made-widgets plan's U2, grant 5):
  // surfaceTakingMarksOnMe, the climb from a widget to the surface under it, beside the question it asks of each: the
  // hand's stroke and the undo's subject both take their surface from it, where the hand held the climb alone.
  // Lowered 423 -> 422 on 2026-12-26 (the tooltip plan's U1): startCountdownForBubbleHelp went with the timer it
  // started -- a widget states its tooltip (toolTipMessage) and the hand decides when it shows.
  // Lowered 422 -> 421 on 2026-12-26 (the keys-to-the-focus plan's U1): alignCopiedWidgetToKeyboardEventsReceiversSet
  // went with the set it enrolled a copy in -- a key goes to the caret, else to the editor focus, and no widget is
  // registered to hear the keyboard.
  // Raised 421 -> 423 on 2026-12-26 under the owner's standing ruling of 2026-11-16 (the keys-to-the-focus plan, U2):
  // closeAsAStep and its core _closeAsAStepNoSettle, a person's close of a widget -- the menu's Delete, an
  // inspector's Remove, a window's bar's close button -- which the surface it stood on keeps as a step an undo takes
  // back, where close is a program's and keeps none.
  // Lowered 423 -> 422 on 2026-12-30 (the wires-for-any-value-widget plan's U1): openTargetPropertySelector and
  // _popUpTargetPropertyMenu went to the Wiring that the one new method, wiring, answers -- a widget that produces
  // a value drives others through it, where only a ControllerWdgt could.
  // Raised 422 -> 423 on 2026-12-31 under the owner's standing ruling of 2026-11-16 (the node-as-cell plan's U2):
  // _declareDataflowEdges, the one question the add of a joining subtree asks of every widget in it -- the dataflow
  // edges it brings: its wires' here, and its formula's too where a class says so (a calculating node).
  // Raised 423 -> 425 on 2027-01-01 under the owner's standing ruling of 2026-11-16 (one shortcut class): two
  // questions every widget answers and a folder's or a script's window answers otherwise, which took the place of a
  // shortcut class per kind of thing: artOfMyShortcut, what picture stands for it on a shortcut, and shortcutPressed,
  // what a press on that shortcut does.
  Widget: { file: 'basic-widgets/Widget.coffee', ceiling: 425 },
  // raised 126 -> 128 on 2026-11-16, owner-approved (the right shape over the count): content in view mode refuses
  // restyling through one public funnel, editableEditorFocus, and the edit-mode flip is announced by its own
  // intent-named notification, noteEditModeChanged. Raised 128 -> 129 on 2026-11-18 for the toolbar residue's U3, on
  // the owner's request for the clean shape: _keepEditingOnScreenNoSettle, the once-per-cycle station that ends an
  // edit whose text left the screen and announces where the editor focus stands, so a tool's look follows what it may
  // act on whatever put the focus away (a close, a hide, a collapse, a drag out of a window), with no hook in those
  // cores. Raised 129 -> 130 on 2026-11-22 under the owner's standing ruling of 2026-11-16 (the right shape over the
  // count): _stepsMember, the one question the step station and the two pump queries ask of a member: is it on the
  // world or the hand, and not banned. Raised 130 -> 136 on 2026-11-22 under the owner's standing ruling of 2026-11-16
  // (the right shape over the count): loadWorldSnapshot is its phases — each step that settles nothing and leaves no
  // local for a later one is a private core it calls in order (_restoreSnapshotIdCounters,
  // _restoreSnapshotPreferences, _restoreSnapshotWorldState and _installSnapshotStorageAndAppWindows inside its one try,
  // _attachSnapshotChildrenNoSettle inside the attach's settle after it); the guards, every settle and the try that
  // guarantees a bin and a shelf stay in the public method. Lowered 136 -> 135 on 2026-11-29 (the inspector-browser
  // plan's U9): its notice's text, pure, is composed beside the load's confirm in SourceEditsRegistry
  // (whatALoadDidNotDoToThisPagesCode), one home for the words of what a load does to the page's code. Raised
  // 135 -> 136 on 2026-11-30, owner-granted in advance on 2026-11-28 (the macro-input-clock plan's U2): inputClockNow,
  // the world's one seam for the time a queued input event is due by -- the cycle start, or a playing macro's own
  // input clock -- read by the drain and by every input reader that compares an event time with a "now". Raised
  // 136 -> 140 on 2026-12-03 under the paint-app loop's grant 3 (the right shape over the count; the paint-app plan's
  // U4, the undo protocol's world seats it names): undoSubject (what an undo acts on: the live caret, else the editor
  // focus within a toolbar's window, else that window's own subject), focusVerbForKey (whether the world takes an
  // undo chord while no caret is live: the key route's and the browser bridge's one question),
  // processKeyDownAsFocusVerb (the world's send of that chord) and noteUndoAnswersChanged (the announcement that what
  // an undo would do has flipped). Raised 140 -> 141 on 2026-12-04 under the same grant (the paint-app plan's §4.8,
  // U7): _restoreSnapshotToolVariants, the load's step that states the person's own tools before the file's widgets
  // are made, since a restored toolbar reconciles its cells against them as it is deserialized
  // Raised 141 -> 142 on 2026-12-07 (large-window SWCanvas drag, docs/architecture/occlusion-culling.md §2d):
  // _partCoveredByWhatTheHandCarries, the carried coverer -- the world's own paint question, beside
  // _paintedFromFrontmostCoverer, since the hand is painted by the world's full paint
  // Raised 142 -> 143 on 2026-12-08 (island buffer truth, docs/archive/island-buffer-truth-plan.md U2):
  // _sourceDamageRectOfRecord, the one "source" half of both damage lanes -- where a last-painted record, on the
  // screen or on an island's buffer, shows on screen now -- which the two lanes repeated before.
  // Raised 143 -> 147 on 2026-12-08 (highlights as paint-time records, docs/archive/highlights-paint-time-records-plan.md
  // U3; the highlight reconciler deleted with its widgets): _deriveHighlightRecords (the cycle's derive in its place),
  // _highlightPainterOf (the climb to a target's painter), highlightRecordsPaintedBy (the painter's one public read),
  // and paintIntoAreaOrBlitFromBackBuffer + _paintOverlaysOverMySubtree (the owner's ruling D5: the desktop washes
  // itself under every window, after its fill, so its tail paints only the selection ring). Raised 147 -> 148 on
  // 2026-12-10 under the owner's standing ruling of 2026-11-16 (the right shape over the count; the two-mode tests
  // plan, Phase 5): pressKey, the keyboard's one funnel, taken out of KeydownInputEvent.processEvent so a key event and a
  // program typing hand a key to the receivers through the same method. Raised 148 -> 149 on 2026-12-10 under the same
  // ruling (the two-mode tests plan, Phase 9, gap 1, the owner's ruling of 2026-12-10 15:48 naming the call):
  // changeMethod, a script's one call to change a class's member, which awaits the code tools through the scripting API's
  // loading call. Raised 149 -> 151 on 2026-12-11 under the same ruling (the two-mode tests plan, Phase 9, gap 4, ruled
  // 2026-12-10): loadWorld and loadWidget, a program's loads answering their result and rejecting with their refusal.
  // Raised 151 -> 154 on 2026-12-11 under the same ruling (gap 11): binContents, shelfContents and openBin, the bin and
  // the shelf read by a program and the bin's window opened by the call its icon's press makes, on the world that owns
  // them. Raised 154 -> 156 on 2026-12-11 under the same ruling (gap 12): windows and windowTitled, the desktop's windows
  // listed front first and found by title, on the world whose children they are (the focused frame reads the list too)
  // Raised 156 -> 157 on 2026-12-12 (the words-and-api follow-up's Q8, the owner's ruling of 11:52: the scripting-API
  // tests read the tree by marked readers, never by a widget's raw children): desktopWidgets, the widgets standing on
  // the desktop as a program holds them -- and its look through a turning island, _widgetSeenThroughIslands, now the
  // one walk windows' _frameSeenThroughIslands reads too, which is a member more and a copy of the walk fewer.
  // Raised 157 -> 158 on 2026-12-15 under the same ruling (the drag-meanings plan, U3): textHoldingSelection, the one
  // answer the clipboard's funnel and a macro's copy share -- the text being edited, or the text a drag left a
  // selection standing in with no caret. Raised 158 -> 159 on 2026-12-19 under the owner's standing ruling (the
  // marks-as-widgets plan, P3, grant 3): reconcileToolFeedback, the cycle's station that shows a held tool's declared
  // feedback in one ephemeral widget, beside the drag affordances' station -- the world owns the cycle and the one
  // declaration, so the station is its. Raised 159 -> 160 on 2026-12-21 under the same ruling (the marks-as-widgets
  // plan, P7, grant 3): takesMarks, the desktop is paper to a tool in hand -- its own answer, not the icon grid's
  // it extends, since a folder's panel takes none. Raised 160 -> 161 on 2026-12-21 under the same ruling (the
  // marks-as-widgets plan, P9, grant 3): _editOfTextEnded, the one statement of what an edit's end does to a text
  // (one the text tool opened and left empty goes; any other is told), shared by the world's two caret teardowns, which own every edit's end.
  // Raised 161 -> 162 on 2026-12-21 under the same ruling (the marks-as-widgets plan, P9, the owner's ruling that a
  // background is laid one way, flat or patterned): paperForMarks, the desktop's paper -- its colour under the pattern
  // its wallpaper lays, which only the world knows -- where a page's flat fill is the panel's answer it inherits.
  // Raised 162 -> 163 on 2026-12-22 under the owner's ruling of 2026-12-21 (one code version for every cache of what
  // code computes): noteCodeStepped, the one step both kinds of code change take -- the world owns the versions it moves.
  // Raised 163 -> 164 on 2026-12-26 under the owner's standing ruling of 2026-11-16 (the keys-to-the-focus plan, U1):
  // keyIsACommand, whether a key is acted on as a command, asked along the one way a key goes (pressKey: the live
  // caret, else the editor focus, else the world's own verbs) -- the world owns that order, so the bridge asks it
  // where it looped over a set of receivers before.
  // Raised 164 -> 165 on 2026-12-26 under the same ruling (the keys-to-the-focus plan, U3): _itemTakingKeys, the
  // selected item Delete and the arrow keys act on, read by the verb the world takes a key for and by the act; and
  // arrowDirectionOf, the one reading of an arrow key as a direction, the spreadsheet's too; while
  // processKeyDownAsFocusVerb went, its act standing in pressKey, the public funnel a key comes through.
  // Raised 165 -> 166 on 2026-12-29 under the same ruling (the one-order-of-undo plan, U1): stampForAStep, the one
  // count every history stamps its steps by -- the world holds every history, so the count that says which of two
  // steps is the newer is its.
  // Raised 166 -> 168 on 2026-12-29 under the same ruling (the one-order-of-undo plan, U2): redoSubject, what a redo
  // acts on, which can be another keeper than the undo's once an undo takes the newest step in a reach whoever keeps
  // it; and _historySubject, the one core the two subjects share.
  // Raised 168 -> 175 on 2026-12-30 under the same ruling (docks at the screen's edge, U2): the desktop is a dock
  // host. edgeDocks, the one answer that makes it one; workArea, the room its bands leave, which everything placed
  // by the desktop's box reads; its arrange (_reLayout) and _reLayoutEdgeBands, which place the bands and lay the
  // desktop out again where that room changed; the two structural seats a host has, _addNoSettle (the add's
  // dockSide option) and _reactToChildRemoved (a band's leaving, seen by the room it leaves behind); and
  // dragAffordancePlaceBy, where the charging ring and the armed label stand by what the hand carries so that they
  // show at a screen edge too, the one place of a rule the ring and the label's reconciler both ask.
  WorldWdgt: { file: 'WorldWdgt.coffee', ceiling: 175 },
  // raised 74 -> 77 on 2026-11-27 under the owner's standing ruling of 2026-11-16 (the right shape over the count; the
  // inspector-browser plan's U4): a gesture whose first click opened a thing apart consumes its later clicks, and the hand
  // is where presses and releases are decided — noteClickActsForItsGesture (a button's opening click tells the hand),
  // _pointerContinuesAnActedGesture (the one event-time measure, read at the press and the release) and
  // _releaseGoesOnWithAnActedGesture (the record carried on or ended at each release). Raised 77 -> 78 on 2026-11-28
  // under the orchestrator's grant 3 (the right shape over the count): landingWouldBakeColdText, the question a release
  // or a press asks before the world processes it -- would landing what the hand carries on a widget that stamps it keep
  // text whose glyph atlas is not in yet -- so the release waits in the input queue; the hand is the one widget that
  // knows what a release would land and where. Raised 78 -> 80 on 2026-11-28 under the same grant, for that question to
  // be asked of the drop's RESOLVED destination rather than of any widget under the pointer: _releaseTargetFor, the
  // drop's own choice of destination from the release's dwell verdicts, cut out of drop() so a queued release is judged
  // by the very branch that will land it, and _dwellHasArmedBy, the dwell's one arm test, which the state machine and
  // that judgement share. Raised 80 -> 82 on 2026-12-04 under the paint-app loop's grant 3 (the right shape over the
  // count; the paint-app plan's U6, §4.7's one question asked at a press too): pressWouldBakeColdText, the press's twin
  // of the landing's question -- would this press commit a paint glass's pending text whose letters are not in yet --
  // and _wouldBakeColdText, the one trial picture both questions ask, cut out of the landing's question so the two
  // cannot judge a picture differently
  // Lowered 82 -> 81 on 2026-12-08 (island buffer truth, U1): noteCarriedWidgetChanged deleted with the 2015
  // float-drag shortcut that was its one caller. Raised 81 -> 84 on 2026-12-10 under the owner's standing ruling of
  // 2026-11-16 (the right shape over the count; the two-mode tests plan, Phase 4): focusAsAClickOn and its core
  // _focusAsAClickOnNoSettle, the one seat of the rule that a click, a drop or a hold names the editor focus unless it
  // lands on chrome -- written out three times before (the release, drop, the hold), now one method they share, and
  // the public method a script doing what a click does goes through (the macro toolkit's script mode); and
  // notePressMadeAt, where a press a program stands in for was made, which the hover pass reads as it reads my own
  // press's place (a resting pointer tells of no hover move where it pressed). Raised 84 -> 85 on 2026-12-10 under the
  // same ruling (the same plan, Phase 4): liftAsADragLifts, the lift a float-drag makes (a template's copy, a
  // switcheroo's stand-in, an island's figure), taken out of determineGrabs as the one funnel a drag and a program
  // lifting as a drag does both go through. Raised 85 -> 86 on 2026-12-10 under the same ruling (the same plan,
  // Phase 4): travelBeforeALiftOf, how far a press travels before what it met lifts (the grab threshold, or none under
  // the instant-grab carve-out), cut out of checkDraggingThreshold so a program lifting as a drag lifts asks the hand's
  // own rule where the lift begins
  // Lowered 86 -> 85 on 2026-12-11: the drop's gutter move became a step of the way into a container the drop shares
  // with a program's nest (Widget._takeInAsDropped, keptInside).
  // Raised 85 -> 87 on 2026-12-15 under the owner's standing ruling of 2026-11-16 (the right shape over the count; the
  // drag-meanings plan, U3): a stroke's third meaning, a selection, is decided where its lift and its scroll are --
  // _endStandingSelectionUnlessPressedOn (a selection a drag left standing ends at a press elsewhere, from the funnel
  // that ends an edit) and _stepStrokeSelection (the selection follows the pointer at each drained move of the stroke).
  // Raised 87 -> 95 on 2026-12-20 (the marks-as-widgets plan's P5, under the standing ruling of 2026-11-16, the right
  // shape over the count): a stroke's fourth meaning, a tool's, is laid by the hand, as the plan's §4.3 places it --
  // strokeHostOf (the climb from a pressed widget to the surface that takes marks and the tool in its reach),
  // _beginHostedStroke and _finishHostedStroke (the stroke's press and release), _showTheToolInReach and _hoverMarkOf
  // (where the tool would land, between strokes), _letMarksGo and _letHoverMarkGo (the marks the hand holds, let go
  // with a press, a hover or a surface leaving), and _bookThePressOn (processPointerDown's ordinary press, split into
  // its own phase beside the stroke's).
  // Raised 95 -> 96 on 2026-12-20 (the marks-as-widgets plan's P5, under the standing ruling of 2026-11-16, the right
  // shape over the count): isLayingAStrokeOn, the public question a drawing asks before a call lays a stroke on it --
  // is the hand laying one there now -- so a call's stroke is refused while a press's is open on the same drawing, as
  // the plan's §4.6 has it; the glass the call's stroke was laid through is gone, and the drawing takes its members.
  // The climb went public in the same unit (strokeHostOf): a press asks it before it is processed, for the pending
  // stamp its stroke would commit, and a program laying a pointer's stroke by call asks it where the stroke lays.
  // Raised 96 -> 98 on 2026-12-20 (the marks-as-widgets plan's P5c, the owner's D19, under the same standing ruling):
  // keepsAHoverMarkOf, the pure question which hover mark the hand keeps of a class (the removal's count, which the
  // Remove band asks at every reflect, so it may change nothing), and letGoTheHoverMarkOf, the removal's let-go of
  // that mark once its refusal passes: a class goes while the pointer only rests on a drawing using it, and a refused
  // removal changes nothing. One method would be a question with a side effect, or the removal would reach the hand's
  // private mark.
  // Lowered 98 -> 97 on 2026-12-20 (the marks-as-widgets plan's P6, its reviews' fixes): isLayingAStrokeOn went, as a
  // drawing now asks its own children whether an open stroke's mark stands on it (MarkWdgt.strokeIsOpen), one fact for
  // a press's stroke and a call's alike.
  // Raised 97 -> 98 on 2026-12-24 (the undo-of-moves-and-resizes plan's U2, grant 1): noteAboutToLift, the one place a
  // person's lift says where its widget stands before the figure is resolved, asked by the drag's lift and by the
  // menu's Pick up.
  // Raised 98 -> 101 on 2026-12-25 (the control-drag plan's U1, under the standing ruling of 2026-11-16, the right
  // shape over the count): a control's drag is measured by the hand, the way a lift, a scroll, a selection and a
  // tool's stroke are decided there -- _pointInDragPlane (the pointer in the plane the dragged widget names for its
  // drag), _anchorOfADragBeginningAt (what the drag is measured from, taken once) and _stepNonFloatDragTo (the one
  // step every drag in place takes, a far-away drag's first included). They replace a mapping written in each of
  // seven handlers and an anchor kept by two.
  // Raised 101 -> 102 on 2026-12-25 (the owner's ruling of 2026-12-24, a page keeps its proportions while its last
  // widget is on the hand; under the standing ruling of 2026-11-16): isLiftingOff, the one question a surface asks of
  // a child leaving it, whether a person's lift is taking it. The fact is the hand's (liftedFrom), so the answer is.
  // Raised 102 -> 106 on 2026-12-26 (the tooltip plan's U1, under the standing ruling of 2026-11-16, the right shape
  // over the count): when a tooltip shows is decided by the hand, the way a hold, a dwell and a tool's feedback are --
  // _declareToolTip (the one seat: the stay, its age, the declaration), _toolTipHostInReach (the widget a rest here
  // is on), spendToolTipStay (what a press and a release do to it, a program standing in for either included) and
  // _forgetToolTipStay (a forget of the hover it is a fact of). They replace a browser timer, a class-level set of
  // pending timers, a list of open tips and a destroy written at ten sites.
  // Raised 106 -> 107 on 2027-01-01 (the unification survey's §14, item 12, under the standing ruling of 2026-11-16,
  // the right shape over the count): reconcilePageCursor, the one seat and the one write of the page's cursor, derived
  // from what the hand presses or rests on as its other pointer looks are. It replaces the hand-made cursor handling
  // of three classes (LayoutChromeWdgt's hover trio, the two writes in FrameGripWdgt's put-up and take-down,
  // ExternalLinkButtonWdgt's hover pair), each of which now declares its cursor (pointerCursor) and shows nothing.
  ActivePointerWdgt: { file: 'ActivePointerWdgt.coffee', ceiling: 107 },
  // raised 170 -> 171 on 2026-11-17 under the owner's standing ruling of 2026-11-16 (the right shape over the count): a
  // window is a holder of a paint tool and answers the person's pair (armedDrawingTool / armDrawingTool), offers its
  // docked payloads (dockedPayloads) and the window whose edge slot it occupies (dockHost) as generic queries, so a
  // toolbar can ask whom it works for; the paintingOverlay chain and _dockedToolbar went. Raised 171 -> 172 on
  // 2026-11-18, owner-granted for the toolbar residue's U4 (owner ruling #8): smallestExtentKeepingMyBandsUsable, the
  // extent a person's grip drag stops at so every docked bar's overflow chevron stays usable, derived from the bands
  // (renamed smallestExtentKeepingMyControlsUsable on 2026-11-19 for the editing residue's U9, when the titled strip's
  // floor joined it: the same count, one question).
  // Raised 172 -> 173 on 2026-11-18, owner-granted for the toolbar residue's U5: offersEditToggle, the ONE definition
  // of a window's pencil, which its strip reads and which bounds view mode's downward inheritance. Lowered 173 -> 170
  // on 2026-11-20 for the scroll indicators' U2b: a window hears its content leave in ONE seat, _reactToChildRemoved,
  // whatever the verb, so its three per-verb hooks (_beforeChildPickedUp, _beforeChildClosed, _beforeChildDestroyed)
  // are gone. Lowered 170 -> 168 on 2026-11-21 for the scroll indicators' U3: a document keeps its margin itself, so
  // no viewport stands between a window and the page whose ring it paints (_visibleBoxOnMyPage's translation climb
  // went, its island test folded into hostsSelectionRingOf), and the ring's reach is one derived theme value
  // (Theme.pageSelectionOutlineReach) the window and a viewport both read (_pageSelectionRingReach went). Lowered
  // 168 -> 167 on 2026-11-21 for the scroll indicators' U4d: a window shows its content only inside the box it gives
  // it by answering the one per-child clip question every clipping container answers (_clipThroughForChild, declared
  // on ClippingWdgt, whose paint now paints a rounded frame's children inside its outline), so the window's two
  // child-paint overrides went (_fullPaintIntoAreaOrBlitFromBackBufferContentPotentiallyAsShadow and its JustShadow
  // twin). Raised 167 -> 176 on 2026-11-23 under the owner's standing ruling of 2026-11-16 (the right shape over the
  // count), for the dock a frame hovers over: the hand outlines the band the release would MAKE, which the host
  // answers from the terms the dock itself would produce, each with one home the arrange and the measure share --
  // bandBoxIfDocked (the public answer), _edgeDockSpecFor (the spec a dock hands over, built for the dock and for its
  // picture), _bandBoundsAt (where a band stands, lifted out of the arrange), _slotThicknessFor (what a band takes of
  // the body), _chromeBesidesStripsAcross (the chrome a band measures across itself, the term _chromeHeight and
  // _chromeWidth now add their strips to), _steadyContentHeight (the measure's steady rule, its chrome as
  // parameters) and _bandBoxTakenOf (what the frame takes of the box it is granted: a text's band in a side column
  // keeps the text's height); _bandThicknessUnder took _dockedBandThickness's place, the spec passed in. And for the offer, which a
  // frame in view mode no longer makes: _myModeEngagesMyDocks (asked by the offer and by a fresh dock's spec) and
  // _holdsAnEditMode (the one definition offersEditToggle and it both read). Raised 176 -> 181 on 2026-11-23 under
  // the same ruling, for the several bands of a side: a side holds a list of bands and no dock destroys one, so the
  // one-occupant read (_dockedFrameAt) went, and four terms came that the measure, the arrange and the outline
  // share -- _bandsAt (a side's bands that count), _bandThicknessesAt (what each measures), _sideThicknessFor (what
  // bands of those thicknesses take of my body, summed once for the measure and the placement) and _bandBoxesAt
  // (where each band of a side stands, the one home of the placement) -- one for my bands as a whole
  // (_framesInMySlots: whether a widget is one of them, what I wear, which bands a content change chooses among), and the floor
  // one band asks of my extent (_floorKeepingBandUsable), lifted out of smallestExtentKeepingMyControlsUsable now
  // that it runs per band. Raised 181 -> 182 on 2026-11-24, the same ruling, for a band's strip: _offersCollapse
  // (whether my strip offers its collapse piece: a band only where collapsing gives room back), the one question
  // _barSpec's roster asks. Raised 182 -> 183 on 2026-11-29, the same ruling (the inspector-browser plan's UR1, the
  // owner's L25): _popUpTitleType (a pop-up title's type by what the title is: a message wears the rows' type), the
  // one question _transientBarSpec's font and _frameLook's ink and weight ask — inline, it states the rule twice and
  // takes _frameLook past its record. Raised 183 -> 184 on 2026-11-29, the same ruling (UR3, the owner's L33):
  // _depthOfMyFirstRow (how far below its top a pop-up's first row stands), the one statement of that depth for the two
  // placements that read it, popUpCenteredAtHand and a submenu's beside its row. Raised 184 -> 185 on 2026-12-03 (the
  // paint-app plan's §3.1 N2, U3): heldDrawingChoice, the reader half of the keyed pair a window answers for each piece
  // of a drawing choice (the tool, the ink, the pen's size step), the person's twin; the keyed pair replaces three
  // would-be pairs, its write the renamed armDrawingTool. Raised 185 -> 186 on 2026-12-04 (the paint-app plan's §4.8,
  // U7): _sizeToPayloadNaturalExtentNoSettle, the floating hug's core, which a toolbar whose keyed roster grew or shrank
  // runs inside the settle that told it (ToolbarWdgt._reconcileRosterNoSettle), at the depth it stands at;
  // sizeToPayloadNaturalExtent is now its settling wrapper. Raised 186 -> 187 on 2026-12-05 (the content-room plan's
  // §3.1, U1): _keepsRoomRoundMyContent, the ROOM question split from the PAGE one (_hostsAPage): my body margin and
  // the room a content asks of me read it, while the page services keep reading _hostsAPage. Raised 187 -> 188 on
  // 2026-12-05 (the plan's §3.2, U2): showsContentExtentOf, the one window question a content's fill reads (room kept
  // round it and edit mode), so the tone is one rule for the document, the drawing area, the sheet and the page.
  // Raised 188 -> 191 on 2026-12-11 (the two-mode tests plan, Phase 9, gap 11, ruled 2026-12-10 15:48): closeWindow,
  // a program's close of a window as its bar closes it, the save prompt answered by the program; asksToBeSavedAtClose,
  // the one statement of whether that close asks, which the prompt's three sites ask too; and its per-kind say
  // Raised 191 -> 192 on 2026-12-12 (the words-and-api follow-up's Q8, the owner's ruling of 11:52: ONE marked reader
  // on the window, under one name for every app): workpiece, what the app a window holds works on, answered by every
  // window and overridden by the Makers whose payload only wraps it (GenericPanelWdgt, DrawingWdgt).
  // Raised 192 -> 193 on 2026-12-12 (the words-and-api follow-up's F3, under the standing ruling of 2026-11-16, the
  // right shape over the count): _myWorkpiece, what a window holds that its app works on, which the Makers override
  // in place of workpiece, so the one marked reader refuses a workpiece destroyed while its window stands in ONE place
  // rather than in each override.
  // Raised 193 -> 194 on 2026-12-19 (the marks-as-widgets plan's P1, its D13, under the standing ruling of
  // 2026-11-16, the right shape over the count): wearsDrawingPiece, whether a window wears a piece of a drawing
  // choice, the window's own question, asked by the one climb to a widget's holder of a piece
  // (User.holderOfDrawingPieceFor) and by a toolbar leaving the window, so the climb lives in core and names no
  // toolbar class.
  // Lowered 194 -> 178 on 2026-12-30 (docks at the screen's edge, U1): what a host does about the frames docked along
  // its edges is EdgeDocks', which a host answers edgeDocks() with, so the window keeps only what is a window's: its
  // answers to that object (its body box and margin, its offer box, whether it offers, holds and engages, its content
  // height with a slot added), what it is told (noteBandDocked, noteBandLeft), and a band's own half. Its lists of
  // bands went with the methods that kept them: a band is a child carrying an edge spec.
  // Raised 178 -> 179 on 2027-01-01 under the owner's standing ruling of 2026-11-16 (one shortcut class): a window asks
  // its content the picture on a shortcut to it, what a press on that does and the rows its menu gains
  // (artOfMyShortcut, shortcutPressed, addRowsToMyShortcutsMenu); its createReference and _buildShortcutWidget, which
  // picked a shortcut class by the content, went.
  FrameWdgt: { file: 'FrameWdgt.coffee', ceiling: 179 },
};

const COMPLEXITY_CEILING = 15;
// the CoffeeScript the records were measured on: another version's AST may score differently
const MEASURED_ON = '2.7.0';
// every function above the ceiling, at the value it may not rise above: the tree's own scores on 2026-11-13, and each
// later record or raise with its dated reason beside it
const RECORDED = {
  // raised 29 -> 32 on 2026-11-23 under the owner's standing ruling of 2026-11-16 (the right shape over the count),
  // owner-approved fix: the hold books the pop-up its menu request opened (_pressHoldMenu), at the request, so the
  // lift that follows puts away that menu and no other fresh pop-up — the message a refused copy raises in the
  // lift's own move stays for the person to read (toolbar-template-one-size plan, the finger finding)
  'ActivePointerWdgt#_advancePressAndHoldRecognition': 32,
  'ActivePointerWdgt#_declareDragEmbedEphemerals': 19,
  // raised 30 -> 31 on 2026-12-20 (the marks-as-widgets plan's P5, under the standing ruling of 2026-11-16, the right
  // shape over the count): while the hand lays a stroke its pressed moves are withheld from every widget
  // (pressedMovesAreWithheld gains `@_strokeMark? or`), one operand of the line that already decides it, with no seam
  // of its own to go to
  'ActivePointerWdgt#_dispatchEventsFollowingMouseMove': 31,
  // 15 (the general ceiling) -> 17 on 2026-12-15 (the drag-meanings plan, U3): two more bookings a leaving widget is
  // forgotten from, the text a drag selects in and the one a drag left a selection standing in
  'ActivePointerWdgt#_forgetBookingsLeavingWith': 17,
  // 17 -> 16 on 2026-11-28, a gain locked: its arm test became _dwellHasArmedBy, shared with a queued release's judgement
  'ActivePointerWdgt#_updateDragEmbedStateMachine': 16,
  // raised 37 -> 41 on 2026-11-23 under the owner's standing ruling of 2026-11-16 (the right shape over the count):
  // the creator arm's guard for a creator that makes nothing (a tool cell's copy refused, and the person told), the
  // twin of the Template arm's own guard beside it, at its arm's nesting depth; the lid of a tool cell drags through
  // this arm (toolbar-template-one-size plan, Phase 2)
  'ActivePointerWdgt#determineGrabs': 30,
  // 17 -> 19 on 2026-11-27 (U4): the press that continues an opened-apart gesture takes no audience, its own branch
  // 19 -> 21 on 2026-12-15 (the drag-meanings plan, U3): the press books the text a drag selects in, beside what a
  // drag lifts
  // 21 -> 17 on 2026-12-20 (the marks-as-widgets plan's P5): the ordinary press's booking went to its own phase,
  // _bookThePressOn, beside the stroke the hand lays
  'ActivePointerWdgt#processPointerDown': 17,
  // 76 -> 77 on 2026-11-27 (U4): the no-click branch also takes a later release of an opened-apart gesture
  'ActivePointerWdgt#processPointerUp': 77,
  'CaretWdgt#_oneScrollCaretIntoViewPassNoSettle': 21,
  'CaretWdgt#processKeyDown': 26,
  'Class#constructor': 61,
  'Class.endingInReturn': 16,
  'Class.rewriteSuperCalls': 25,
  'CommandPanelWdgt.rowLabelsNaming': 21,
  'DashboardsIconAppearance#_dashboardBarMetrics': 24,
  'DashboardsIconAppearance#_dashboardLineMetrics': 33,
  'DashboardsIconAppearance#_dashboardSpreadDots': 38,
  'DataflowEngine#_orderTopologically': 41,
  'DegreesConverterIconAppearance#_thermoMetrics': 34,
  'DiffingPatchNodeWdgt#diff': 23,
  'Duplicator#_duplicate': 16,
  'Example3DPlotWdgt#drawPlot': 18,
  // raised 33 -> 34 on 2026-11-24 under the owner's standing ruling of 2026-11-16 (the right shape over the count):
  // the strip records whether it shows no piece and no title (gripMarkShows, a layout output its skin's grip mark
  // reads) where its arrange learns it (several-bands plan, U4)
  'FrameBarWdgt#_positionAndResizeChildren': 34,
  // lowered 23 -> 20 on 2026-11-24: the collapse switch's build went to _addCollapseSwitchNoSettle
  'FrameBarWdgt#_reDeriveRosterNoSettle': 20,
  // raised 24 -> 25 on 2026-11-24, the same ruling: the look's grip-mark role (barGripMark: a card's strip, none on a
  // window's)
  'FrameWdgt#_frameLook': 25,
  // raised 46 -> 47 on 2026-11-24 under the owner's standing ruling of 2026-11-16 (the right shape over the count): a
  // band's first arrange takes the steady path, its host dictating its box -- a frame built inside the settle that
  // docks it took the first-placement negotiation's height (its payload's 50x40 construction extent: a 40 px viewport
  // in a 44 grant, a 46x87 stub in a side column) and no later pass corrected it (several-bands plan, U1b)
  // lowered 47 -> 45 on 2026-12-30 (docks at the screen's edge, U1): the arrange applies the placements its docks
  // answer (EdgeDocks.placements), one loop where it walked sides and bands
  'FrameWdgt#_positionAndResizeChildren': 45,
  // raised 17 -> 18 on 2026-11-24, the same ruling, the measure's twin of the condition above: a band measures as its
  // arrange takes it, the steady way (several-bands plan, U1b)
  'FrameWdgt#preferredExtentForWidth': 18,
  'LCLCodePreprocessor#_avoidLastArgumentInvocationOverflowing': 29,
  'LCLCodePreprocessor#_beautifyCode': 27,
  'LCLCodePreprocessor#_completeImplicitFunctionPasses': 17,
  'LCLCodePreprocessor#_preprocess': 33,
  'LCLCodePreprocessor#_rearrangeColorCommands': 23,
  'LCLCodePreprocessor#_transformTimesSyntax': 22,
  'LCLCodePreprocessor#checkBasicSyntax': 30,
  'LCLCodePreprocessor#constructor': 17,
  'LCLTransforms#scale': 18,
  'ListWdgt#_buildAndConnectChildrenNoSettle': 17,
  'MacroToolkit#titleGrabPoint': 17,
  'MacroToolkit#verifyPressLanding': 22,
  'PatchNodeWdgt#_heightsSplitByWeights': 25,
  'RectangularAppearance#paintIntoAreaOrBlitFromBackBuffer': 17,
  'ScriptIconAppearance#_scriptMetrics': 27,
  // raised 106 -> 109 on 2026-11-20 under the owner's standing ruling of 2026-11-16 (the right shape over the count):
  // a widget's children are encoded as a save carries them, one line in encodeOwnProps beside the detach-root's
  // parent, the copy's same rule (Duplicator._clonePropertyInto) — the caret and the ephemeral overlays the world
  // keeps under a widget are left out of its record
  'Serializer._buildObjectTable': 109,
  'Serializer.serializeWorld': 35,
  'SimpleSpreadsheetWdgt#_presentCellNoSettle': 23,
  'SimpleSpreadsheetWdgt#_reconcileViewportNoSettle': 24,
  'SimpleSpreadsheetWdgt#_reindexCellsNoSettle': 24,
  'SimpleSpreadsheetWdgt#scrolledBy': 24,
  // the split's closed-form solve, recorded at 19 as StackElementsSizeAdjustingWdgt#nonFloatDragging. Re-keyed on
  // 2026-11-24 and read at 18: the solve is a QUERY of its own (the split a wanted leading edge asks for), which
  // the splitter's drag handler asks, mapping its own pointer and making the two deferred max-dim writes itself; the
  // handler keeps the guard and the mapping, well under the ceiling. (An inspector browser's divider, a kind of
  // splitter, and its split button ask a solve of the divider's own, InspectorDividerWdgt#sizeDraggedTo.)
  // Re-keyed 2026-11-26 (inspector-browser U1), score unchanged: with the split button asking the column divider's
  // solve, the splitter's own handler is this query's only caller, so it is _-private (check-call-separation [U]).
  'StackElementsSizeAdjustingWdgt#_maxDimsPuttingMyLeadingEdgeAt': 18,
  'StackLayoutEngine.arrange': 43,
  'StorageSorter#_auditStorageNoSettle': 27,
  // 17 -> 18 on 2026-12-15 (the drag-meanings plan, U3): a selection standing with no caret opens the edit
  'StringWdgt#activated': 18,
  'StringWdgt#searchLongestFittingTextByMultiCroppingIt': 55,
  'TemplatesIconAppearance#_heartOutline': 30,
  'TextWdgt#getWrappingData': 19,
  'TransformFrameWdgt#_depositIslandBufferDamageRect': 18,
  'TransformFrameWdgt#_refreshIslandBuffer': 17,
  'TypewriterIconAppearance#_typewriterKeyMetrics': 20,
  'VerticalStackPanelWdgt#_positionAndResizeChildren': 19,
  'ViewportWdgt#_positionAndResizeChildren': 23,
  'ViewportWdgt#takeStrokeScrollFrom': 92,
  'Widget#_destroyNoSettle': 18,
  'Widget#_getRecursiveStackDim': 22,
  'Widget#_insertAddersSuchThat': 18,
  'Widget#_reLayout': 19,
  'Widget#_resolveStandingFigureNoSettle': 21,
  'Widget#cornerRadiiFollowingMyOutline': 17,
  'Widget#subWidgetsMergedPreferredBounds': 16,
  'Widget.functionLiteralReading': 25,
  'WorldInventory#diffAgainstBaseline': 28,
  'WorldWdgt#__reLayoutOneSettleNode': 16,
  'WorldWdgt#_checkARectWithHierarchy': 29,
  // the two damage lanes, 22 each until 2026-12-08 (island buffer truth, docs/archive/island-buffer-truth-plan.md): their
  // repeated "source" half became one helper (_sourceDamageRectOfRecord), and each gained the mark a widget that is not
  // showing makes on the buffers above it (U3)
  'WorldWdgt#_fleshOutDamage': 16,
  'WorldWdgt#_fleshOutFullDamage': 18,
  'WorldWdgt#_recalculateLayoutsBody': 30,
  'WorldWdgt#_repaintDamagedRects': 18,
  'WorldWdgt#_runChildrensStepFunction': 16,
  'WorldWdgt#_severLivenessEdgesIntoWdgtNoSettle': 16,
  'WorldWdgt#_updateEditorSelectionOverlay': 16,
  // recorded 2026-12-03 (the paint-app plan's U3): the people's restore became a guarded loop, the live user named
  // once and a record with no live user skipped, re-stating the tool, the ink and the size step; the same loop spelt
  // `@users?[i]?.` four times scored 14, and a helper taking the four-line body splits no step of its own off
  'WorldWdgt#_restoreSnapshotWorldState': 16,
  // lowered 67 -> 23 on 2026-11-22: its phases that settle nothing and hand no local on are private cores it calls
  // (each at or under the ceiling); what remains is the four guards, the load-then-re-enter step, every settle (the
  // informs among them), the steps that hand their locals past the try, and the try round the restore;
  // lowered 23 -> 19 on 2026-11-29: the classes a file defines are vetted and made by Deserializer helpers it calls
  'WorldWdgt#loadWorldSnapshot': 19,
  'boot/dependencies-finding.coffee#extractDependenciesFromSource': 35,
  'boot/extensions/SWCanvasElement-extensions.coffee#swCanvasEnsureAtlasForFont': 22,
  'boot/extensions/SWCanvasElement-extensions.coffee#swCanvasInstallPoisonedKeyRecorder': 18,
  'boot/globalFunctions.coffee#boot': 30,
  'boot/globalFunctions.coffee#loadJSFilePromise': 18,
};
const RECORDED_IN_HARNESS = {
  'AutomatorLoader#loadImagesOfTest': 25,
  'SystemInfo#constructor': 25,
  'WorldTestSupport#nextStartupAction': 26,
};

// ---- measure everything first: a run that cannot measure fires no rule
let analyzer;
try {
  analyzer = require('./lib/cognitive-complexity').analyzerOn(MEASURED_ON);
} catch (e) {
  console.error(`[complexity-ratchets] ERROR — cannot run the analyzer: ${e.message}`);
  process.exit(2);
}
const files = compiledFiles(ROOTS);
const scored = [];                // { key, complexity, where, harness }
let functions = 0;
for (const p of files) {
  const text = fs.readFileSync(p, 'utf8');
  const r = analyzer.analyze(text, p);
  if (r.error) {
    console.error(`[complexity-ratchets] ERROR — the analyzer cannot parse ${sourceName(p, ROOTS)} as CoffeeScript ${MEASURED_ON}: ${r.error}`);
    process.exit(2);
  }
  const lines = text.split('\n');
  for (const f of r.functions) {
    functions++;
    if (f.complexity <= COMPLEXITY_CEILING) continue;
    const name = sourceName(p, ROOTS);
    const classSide = STATIC_METHOD_HEADER.test(lines[f.line - 1] || '');
    const key = f.klass ? `${f.klass}${classSide ? '.' : '#'}${f.name}` : `${name}#${f.name}`;
    scored.push({ key, complexity: f.complexity, where: `${name}:${f.line}`, harness: name.startsWith('harness/') });
  }
}

const failures = [];
const notes = [];

// ---- method counts
for (const [klass, { file, ceiling }] of Object.entries(METHOD_CEILINGS)) {
  const p = path.join(ROOTS.src, file);
  if (!fs.existsSync(p)) {
    failures.push(rules.fired('STALE_ALLOWLIST_ENTRY', `  STALE_ALLOWLIST_ENTRY  METHOD_CEILINGS.${klass} names ${file}, which does not exist — fix the path or delete the entry`));
    continue;
  }
  const n = fs.readFileSync(p, 'utf8').split('\n').filter((l) => METHOD_HEADER.test(l) || STATIC_METHOD_HEADER.test(l)).length;
  if (n > ceiling) {
    failures.push(rules.fired('METHOD_COUNT_ABOVE_CEILING', `  METHOD_COUNT_ABOVE_CEILING  ${klass}: ${n} methods (ceiling ${ceiling}) — ${file}`));
  } else {
    console.log(`[complexity-ratchets] method-count ${klass}: ${n} (ceiling ${ceiling}) -- ${n < ceiling ? 'UNDER' : 'OK'}`);
    if (n < ceiling) notes.push(`  NOTE ${klass} holds ${n} methods: lower METHOD_CEILINGS.${klass} to ${n} here, to lock the gain in`);
  }
}

// ---- cognitive complexity
const met = new Set();
for (const s of scored) {
  const table = s.harness ? RECORDED_IN_HARNESS : RECORDED;
  const recorded = table[s.key];
  if (recorded === undefined) {
    failures.push(rules.fired('COMPLEXITY_ABOVE_CEILING', `  COMPLEXITY_ABOVE_CEILING  ${s.key}: ${s.complexity} (ceiling ${COMPLEXITY_CEILING}) — ${s.where}`));
    continue;
  }
  met.add((s.harness ? 'harness ' : '') + s.key);
  if (s.complexity > recorded) {
    failures.push(rules.fired('COMPLEXITY_ABOVE_RECORD', `  COMPLEXITY_ABOVE_RECORD  ${s.key}: ${s.complexity} (recorded ${recorded}) — ${s.where}`));
  } else if (s.complexity < recorded) {
    notes.push(`  NOTE ${s.key} scores ${s.complexity}: lower its record (${recorded}) to ${s.complexity} here`);
  }
}
const stale = (table, prefix, label) => {
  for (const [key, recorded] of Object.entries(table)) {
    if (!met.has(prefix + key)) {
      failures.push(rules.fired('STALE_ALLOWLIST_ENTRY', `  STALE_ALLOWLIST_ENTRY  ${label}['${key}'] (${recorded}) names no function above the ceiling — it fell to ${COMPLEXITY_CEILING} or below, or is gone: delete the entry`));
    }
  }
};
stale(RECORDED, '', 'RECORDED');
stale(RECORDED_IN_HARNESS, 'harness ', 'RECORDED_IN_HARNESS');
const under = notes.filter((n) => n.includes('lower its record')).length;
console.log(`[complexity-ratchets] complexity: ${functions} function(s) scored on CoffeeScript ${analyzer.coffeescript.version}; ` +
  `${scored.length} above ${COMPLEXITY_CEILING}, recorded ${Object.keys(RECORDED).length} in src + ` +
  `${Object.keys(RECORDED_IN_HARNESS).length} in the harness` +
  ` -- ${under ? 'UNDER' : 'OK'}`);
for (const n of notes) console.log(n);
if (failures.length) {
  console.error(`\n[complexity-ratchets] FAIL — ${failures.length} problem(s):`);
  for (const f of failures) console.error(f);
  // a stale entry's own line says what to do; the three budgets print what their numbers hold back and when a raise is
  // the answer
  const budgets = [...rules.firedIds].filter((id) => id !== 'STALE_ALLOWLIST_ENTRY');
  if (budgets.length) { console.error(''); for (const l of adviceLines(rules.gate, budgets)) console.error(l); }
  process.exit(1);
}
console.log('[complexity-ratchets] OK -- every held class at or under its method ceiling, every function at or under its record.');
process.exit(0);

# Phase 9, step 1 — the survey: the scripting API at the level of intent

**ARCHIVED 2026-12-11 with its plan (✅ COMPLETE).**

2026-12-10. Read-only survey for `two-mode-tests-plan.md` §5.9 step 1 (this file's companion, beside it). No source
changed. Line numbers are as of that day and drift: the method name is authoritative, so
grep it before trusting a `:N`.

**What a row says.** For each family, a row covers one thing a PROGRAM wants to do: a script typed in a console, or a
`SystemTest_script<Intent>` test.
- **method today**: the public method (no leading underscore) that does it today.
- **level**:
  - **intent** means it does the thing directly, by data.
  - **gesture-shaped** means it exists to serve a press, drag, key or menu row. It takes pointer positions, event
    facts or menu slots, or it needs a control, a caret or the hand.
  - **none** means nothing public does it.
- **where**: paths are relative to `Fizzygum/src/`, and `:N` is the line where the method is defined.

**Who verified what.**
- I read every row of families 1, 5 and 6 at the method body.
- Families 2, 3, 4, 7, 8 and 9 were surveyed by three sub-agents under the same brief (read the body, not the name).
  I re-read a sample of their citations: `StretchableCanvasWdgt.clear`, `CanvasGlassTopWdgt.segment`/`fillAt`/press
  handlers, `beginStep`/`endStep`/`undo`, `Widget._setExtentNoSettle`'s free-floating guard, `InspectorWdgt._setStatedSizeNoSettle`,
  `setMinAndMaxBoundsAndSpreadability`, `serializeWorldSnapshot`, `loadWorldSnapshot`, `BinWdgt.emptyBin`, `Widget.serialize`,
  `Deserializer.deserialize`, `FileLoading.loadEnvelopeString`, `createReferenceAndClose`, `moveToTrash`, `enterSource`, `selectCell`,
  `ControllerWdgt.wireTo`/`bindTo`, `StringWdgt.setText`/`selectBetween`, `CaretWdgt.insert`, `recalculateDataflow` and
  `undoSubject`. All of them matched.
- What a sub-agent could not verify is marked UNVERIFIED.

**One fact sits under every family: three kinds of entry point.**
- **Core, synchronous.** The method is on a class every profile ships, and it acts at once (`Widget.close`,
  `WorldWdgt.openFrameWith`).
- **In a lazy part.** The method is on a class that a part fetches on demand. It exists only once that part has
  loaded: `meta-tools` (the inspector, the refs), `authoring` (paint, documents) or `spreadsheet`.
- **Behind the reflective layer.** The method needs the class meta-objects (`Klass.class`). On a pre-compiled
  build these exist only after `ensureReflectiveLayerLoaded()` (`boot/globalFunctions.coffee:353`).

A program can reach the second and third kinds only through a door that awaits them. Today every such door answers
nothing: `launchApp`, `spawnInspector` and `openCodeBrowserAt` either return undefined inline or a Promise of
undefined. The macro engine also cannot wait on a promise. A yielded thenable falls into the numeric branch of the
pump (`macros/Macro.coffee:114`, `msSinceLastExecutedMacroStep > promise`), which is false for ever. These two facts
recur in the ranked gaps.

---

## 1. Apps and windows

| intent | method today, `path:line` | level | note |
|---|---|---|---|
| open an app by name | `PartsRegistry.launchApp name`, `PartsRegistry.coffee:300` → `WindowedApp.launch` `app-kit/WindowedApp.coffee:94` → `_launchNow` `:99` | intent, **answers nothing** | Awaits the class's part (`whenClassAvailable` `:338`, inline when loaded). Its return value is never the window: undefined inline, or a Promise of undefined. Four apps open where the hand is (`world.hand.position()`: `authoring/PatchProgrammingApp.coffee:9`, `GenericPanelApp.coffee:9`, `DashboardsApp.coffee:11`, `TemplatesApp.coffee:19`). Every Maker also opens an info doc beside its window (`windowOpened` → `InfoDocs.createNextTo`, e.g. `SimpleDocumentApp.coffee:11`). A one-window app's launch brings its existing window back from the bin or the shelf (`_launchNow` `:100-118`: `world.add figure`, then a re-record). This resolves the bin agent's UNVERIFIED. |
| make any class by name | `PartsRegistry.launch className`, `:288` | intent | Promise of a new instance. Launches nothing. |
| open a widget in a window | `WorldWdgt.openFrameWith content, extent, position`, `WorldWdgt.coffee:3785` | intent | Synchronous. **Answers the window.** Focuses a widget that is focused as a whole (a sheet). `openFrameHuggingPayload` `:3799` lets the payload choose the size. |
| move a window | `Widget.moveTo point`, `basic-widgets/Widget.coffee:2486` | intent, with a trap | A no-op unless the window is free-floating (`_moveToNoSettle` `:2495`). It does NOT re-record the window's proportional place on the desktop. Only a drop does that (`Widget._reactToBeingDropped` `:5011`), or a handle's drag end (`HandleWdgt.endOfNonFloatDrag` `HandleWdgt.coffee:276`, drained by `WorldWdgt._drainPendingFractionalReRecords` `:2823`). So the next desktop reflow (`_reLayoutDesktop` `:2831`) puts a scripted move back. I read the code path; I did not run it. |
| resize a window | `Widget.setExtent point`, `basic-widgets/Widget.coffee:2676` | intent, same trap | No floor: `FrameWdgt.smallestExtentKeepingMyControlsUsable` (`FrameWdgt.coffee:1509`) is applied only by the grip. No re-record either. A nested or docked window is not free-floating, so the call is ignored with no error. |
| close a window | `Widget.close`, `basic-widgets/Widget.coffee:683`; `FrameWdgt.closeFromFrameBar`, `FrameWdgt.coffee:1120` | intent / gesture-shaped | `close` files the window in the bin. `closeFromFrameBar` is the bar's policy. Under 'saveOrAsk', a Maker document, a folder or a script may pop a prompt at the hand (family 9). `closeButtonInBarPressed` `:1143` is the press's own name. |
| collapse / expand a window | `window.contents.collapse()` / `unCollapse()`, `basic-widgets/Widget.coffee:3574` / `:3599` | intent | The bar's toggle calls exactly these (`FrameWdgt.collapseButtonInBarPressed` `:1149`). The toggle's face now follows the state whoever collapses (plan §5.2 fix 1, as built). It is the CONTENT that collapses: `window.collapse()` would collapse the frame inside its own parent. |
| raise / activate a window | `Widget.bringToForeground`, `basic-widgets/Widget.coffee:4952`; `ActivePointerWdgt.focusAsAClickOn w`, `ActivePointerWdgt.coffee:2112` | intent (raise); focus only through the pointer | No `world.focusOn` exists yet (plan §5.1 names it). The one write of the focus, `world._setEditorFocusNoSettle`, is private. |
| dock a window in a host's band | `FrameWdgt.dockFrame aFrame, side`, `FrameWdgt.coffee:1802` | intent | Settles itself. It is the same core the hand's drop reaches (`_dockFrameNoSettle` `:1816`). |
| move a band to another side / float it out | `FrameWdgt.dockAtSide ignored, ignored2, side`, `:2030`; `floatOutOfDock`, `:2065` | gesture-shaped (menu slots) / intent | `dockAtSide` takes the four-slot menu signature: a script must pass two holes, which the HOLE gate refuses in src. `floatOutOfDock` takes nothing. Both do nothing while the host views, which is correct. |
| nest a window in a document (the dwell-embed) | `container.embed widget, at: aPoint`, `basic-widgets/Widget.coffee` (`Widget.embed`) | intent | BUILT 2026-12-11 (gap 9's second half). It takes the drop's own way in, `Widget._takeInAsDropped` (the target's pre-hook, the placement, the add `beingDropped` with the point a stack slots by, the unwrap), shared with `ActivePointerWdgt.drop`, and the grab's and the drop's hooks in their order, each in the settle the gestures give it; it re-expresses inside a settle where the hand only declares one, since its payload still stands in a holder. `at` is the figure's top-left in the container's plane; with none it lands where it shows. No dwell, dock, gutter or focus: those are the gesture's. Refused, a `Refusal`: into itself, a part no right-click reaches as itself (`developerMenuReachesMe`: a window's strip, a viewport's plane), a container that takes no such drop (`wantsDropOfChild`). Test `SystemTest_scriptNestByData`. |
| find / list open windows | **none** | none | `world.appWindows` (`WorldWdgt.coffee:450`) holds only the windows of one-window apps. Finding windows by title exists only in the harness. |
| set a window's title | `FrameWdgt.setTitle`, `FrameWdgt.coffee:1079` | intent | |

## 2. Paint

`MacroToolkit::strokeKeptReason` (`macros/MacroToolkit.coffee:1560`) is **right for a TOOL's stroke** and wrong as
a blanket claim. The glass's paint verbs lay primitives by data. Its reason also says the door "waits for the
paint-tools-as-classes plan", but `docs/archive/paint-tools-as-classes-plan.md` mentions no stroke door: that door is
Phase 9's to make.

| intent | method today, `path:line` | level | note |
|---|---|---|---|
| open the paint app / a drawing | `ImageWdgt.openInWindowAt position`, `authoring/ImageWdgt.coffee:34`; `launchApp "FizzyPaintApp"` | intent | `openInWindowAt` answers the window, but needs `authoring` loaded. `launchApp` answers nothing (family 1). The drawing is `win.contents.drawingCanvas()` (`authoring/DrawingViewportWdgt.coffee:76`). |
| lay a stroke of the tool in reach, through points | `CanvasGlassTopWdgt.pressBegan` / `pressMoved` / `pressEnded`, `authoring/CanvasGlassTopWdgt.coffee:153` / `:184` / `:200` | gesture-shaped | These are pointer handlers in the glass's plane. `pressMoved` with no stroke open falls through to hover, which reads `world.hand`. The whole stroke is written inline in the three bodies (step, seed, trail, `strokeBegan`/`strokeMoved`/`strokeEnded`), so there is no core to call. |
| lay primitives by data (segment, dot, shape, polygon, spray) | `segment` `:390`, `dot` `:350`, `dots` `:358`, `shape` `:419`, `polygon` `:426`, `sprayAt` `:396` (`CanvasGlassTopWdgt`) | intent | Drawing pixels plus ink and size. No tool. Each opens no undo step; wrap them in `StretchableCanvasWdgt.beginStep` / `endStep` (`authoring/StretchableCanvasWdgt.coffee:358` / `:374`) to make one. |
| choose a tool / a size step | `holdDrawingChoice "tool", key` / `"sizeStep", n`, `User.coffee:151` / `FrameWdgt.coffee:1928` | intent, with a trap | A drawing follows the holder its window wears (`ToolbarWdgt.holderOfDrawingPieceFor`, `app-kit/ToolbarWdgt.coffee:232`). `world.user.holdDrawingChoice` therefore silently changes nothing for a drawing in a Draw window. The cells' `activated` handlers are gesture-shaped. |
| set the ink | `CanvasGlassTopWdgt.setInk color`, `:293` | intent | Writes to the glass's own holder. `PaletteWdgt.pickColorAt` (`PaletteWdgt.coffee:124`) takes a point: gesture-shaped. |
| fill | `CanvasGlassTopWdgt.fillAt at, ink, tolerance`, `:414` → `StretchableCanvasWdgt.fillFrom` `:471` | intent | Opens no undo step of its own. |
| clear a drawing | `StretchableCanvasWdgt.clear`, `:125` | **none** | The body is `throw new Error "not implemented yet"`. |
| undo / redo a paint step | `StretchableCanvasWdgt.undo` / `redo`, `:588` / `:596` (`canUndo`/`canRedo` `:580`/`:584`) | intent | Needs no focus. Refused while a step is open. |
| read back pixels | `paintingColorAt at`, `:457`; `Widget.fullImage`, `basic-widgets/Widget.coffee:3837` | intent (one pixel) / none (the drawing) | `fullImage` is the on-screen picture, not the drawing's grid. The painting is the field `behindTheScenesBackBuffer`, and `_wholePainting` (`:441`) is private. |
| set the drawing's size | `setDrawingExtentFromText "W x H"`, `:739` | intent (as text) | This is the prompt's callback. It parses the text and calls the private `_setDrawingExtent` (`:672`). |

## 3. Spreadsheet and dataflow

| intent | method today, `path:line` | level | note |
|---|---|---|---|
| open a sheet | `launchApp "SpreadsheetApp"` | intent, answers nothing | `SpreadsheetApp.buildWindow` (`spreadsheet/SpreadsheetApp.coffee:31`) does answer the window, but it skips the part's await. |
| set a cell's formula or value | `SimpleSpreadsheetWdgt.enterSource address, source`, `spreadsheet/SimpleSpreadsheetWdgt.coffee:1323` | intent | Settles. The value arrives at the next drain (`WorldWdgt.coffee:2574`). A value is a literal source (`"42"`). It does NOT ask `_takesEntry`, so a sheet in view mode accepts it where typing would not. It does not move the selection. |
| read a cell's value | `sheet.model.valueAt` / `exportedValueAt`, `spreadsheet/SheetModel.coffee:84` / `:90` | intent (through a field) | The sheet itself has no reader. The value is as of the last drain. |
| read a cell's formula | `sheet.model.cellAt(addr)?.source` (`SheetModel.coffee:73`, a field) | none | Only the selected cell has a reader, and it is private (`_currentCellSource` `:1078`). |
| select a cell | `SimpleSpreadsheetWdgt.selectCell address`, `:1045` | intent | Built since the plan (§5.2 fix 2). It does not make the sheet the focus. |
| select a range | none | none | The product has single-cell selection only: this is a missing feature, not just a missing method. |
| commit a typed formula as Enter / Tab does | `acceptCellEdit how`, `:1196`; `tabFromEdit`, `:1217` | gesture-shaped | Each acts only on an edit that a key, a double-click or a formula-bar press opened (the private `_startEditNoSettle` `:1086`). |
| wire an output to an input | `ControllerWdgt.wireTo target, setterName`, `basic-widgets/ControllerWdgt.coffee:54` | intent | Takes the SETTER's name (`"setInput1"`), not the pin's label. `Widget.pinLabelled(label).setterName` (`Widget.coffee:5962`) translates. Only `ControllerWdgt` subclasses produce values. |
| bind two widgets | `ControllerWdgt.bindTo target`, `:188` | intent | Does not ask the private `_canBindTo` (`:212`), so an unfit target throws. |
| force a recalculation | `world.dataflow.recalculateDataflow()`, `dataflow/DataflowEngine.coffee:480` | intent (between cycles) | Throws if re-entered during a drain, and cannot open inside another settle. UNVERIFIED: whether a script may call `world.doOneCycle()` (`WorldWdgt.coffee:2521`). |

## 4. Text and caret

| intent | method today, `path:line` | level | note |
|---|---|---|---|
| set a text's content | `StringWdgt.setText`, `basic-widgets/StringWdgt.coffee:1879` | intent | Settles and fires the `text` pin. Pushes no undo state. It does tell a modified-indicator chain: `_setTextNoSettle` `:1840` → `checkIfTextContentWasModifiedFromTextAtStart` `:1899`. That is why an inspector's Save enables after a scripted `setText` (§6). `TextAreaWdgt` and `StringFieldWdgt` have no setter: reach in through `area.textWdgt` / `field.text`. |
| read it | `StringWdgt.getText`, `:1942`; `StringFieldWdgt.getValue`, `StringFieldWdgt.coffee:145` | intent | |
| select a range by index | `selectBetween start, end`, `:2063`; `selectAll`, `:2075`; `selection()`, `:2032` | intent | No caret needed. Does not snap to character boundaries (`TextSlots.isSlot` is never asked). |
| place the caret at a slot | `text.edit()` `:1990`, then `world.caret.gotoSlot slot`, `CaretWdgt.coffee:327` | gesture-shaped (needs the live caret) | Two calls. `edit` opens the pop-out prompt instead on a cropped text. |
| insert at a slot / replace the selection | `world.caret.insert` `CaretWdgt.coffee:707`; `processPaste text` `:304` | gesture-shaped | Nothing inserts text without a caret. |
| delete a range | `selectBetween` + `deleteSelection`, `StringWdgt.coffee:2068` | intent (two calls) | No undo state, and the caret does not move. |
| cut / copy / paste | `processCut` `CaretWdgt.coffee:300`; `processPaste` `:304`; copy: none | gesture-shaped / none | There is no clipboard of the product's own. Copy happens only in the browser listener (`events-input/ClipboardInputEvent.coffee:36`). |
| undo / redo a text edit | `world.caret.undo` / `redo`, `CaretWdgt.coffee:682` / `:688` | gesture-shaped | The restore is the caret's private `_bringTextAndCaretToState`. |
| start / end an edit | `text.edit()`; `world.edit` `WorldWdgt.coffee:3993`; `world.stopEditing` `:4062`; `world.caret.accept how` / `cancel` `CaretWdgt.coffee:658` / `:664` | intent | `stopEditing` sends no accept or cancel, so a sheet's cell edit is left dangling. |
| type keys | `world.pressKey`, `WorldWdgt.coffee:3964` | gesture-shaped (owner's ruling, plan §10) | |

## 5. Menus

| intent | method today, `path:line` | level | note |
|---|---|---|---|
| run a widget's menu command by its label, without opening the menu | **none** | none | Today it takes three steps. `Widget.buildWidgetContextMenu opening` (`basic-widgets/Widget.coffee:5622`) builds a `MenuWdgt` as an orphan widget that is never shown and must be destroyed. The product has no public row finder: `CommandPanelWdgt.removeMenuItem` (`menu-system/CommandPanelWdgt.coffee:269`) matches `label.text` but destroys the row, and the finder that exists is the harness's (`MacroToolkit.getTextMenuItemFromMenu` `macros/MacroToolkit.coffee:2960`). Then comes `ButtonWdgt.trigger` (below). The user-mode menu is another menu again (`Widget.buildContextMenu` `:5337` forks on `world.isDevMode`). |
| list the commands a widget offers, as data | **none** | none | A row is built from a `CommandSpec` (`menu-system/CommandSpec.coffee:83`, through `CommandPanelWdgt._commandSpecFrom` `:297`). But the builders (`buildBaseWidgetClassContextMenu` `Widget.coffee:5496`, each `addWidgetSpecificMenuEntries`) write rows straight into a menu widget. |
| run a row's action | `ButtonWdgt.trigger`, `ButtonWdgt.coffee:160` | gesture-shaped (needs the built row) | Dispatches `@target[@action].call @target, row, subjectOfAction, arg1, arg2`. Skips the row's disabled check (`MenuItemWdgt.activated` `menu-system/MenuItemWdgt.coffee:235` / `isDisabled` `:229`) and the closing of open pop-ups (`ButtonWdgt.activated` `:195`). |
| click a row | `MenuItemWdgt.activated`, `:235` → `ButtonWdgt.activated`, `ButtonWdgt.coffee:195` | gesture-shaped | Takes the release's facts. This is what script mode's control click calls. |
| open a widget's context menu | `Widget.contextMenuRequested pos`, `basic-widgets/Widget.coffee:394` → `ActivePointerWdgt.openContextMenuAtPointer`, `ActivePointerWdgt.coffee:340` | gesture-shaped | Opens at the hand. |
| the command's own method, where it is one | "Delete"/"Close" → `close` `Widget.coffee:683`; "Inspect" → `inspect` `:5224`; "Destroy" → `fullDestroy` `:1009`; "Move to trash" → `moveToTrash` `:737`; "Hide" → `hide` `:3546`; "Duplicate" → `duplicateMenuAction` `:4308` | intent | The domain level, where the test's subject is the action (plan §9's default). `duplicateMenuAction` answers nothing (family 8). |
| the "…" commands | "Color…" `popUpColorSetter` `:5472`; "Transparency…" `transparencyPopout`; "Create shortcut" `createReferenceFromMenu` `:3764`; "Save to file…" `saveToFile` `:4508` | gesture-shaped (prompt at the hand, or a download) | Twins by data exist: `setColor` `:2961`, `setAlphaScaled` `:5683`, `createReferenceAndClose place, name` `:3819`. |
| a submenu's row ("Dev › Inspect", "Dock › Left") | none | none | Submenu actions pop up at the hand (`MenusHelper.popUpDevToolsMenu` `menu-system/MenusHelper.coffee:17`, `FrameWdgt.dockSideMenu` `FrameWdgt.coffee:2005`). Leaf actions take menu slots (`dockAtSide ignored, ignored2, side`). |
| pin a pop-up | `FrameWdgt.pinPopUp askingRow`, `FrameWdgt.coffee:2308` | intent | No argument is needed since plan §5.2 fix 4. |
| close the open menus | `world.closePopUpsMarkedForClosure`, `WorldWdgt.coffee:919`; `ActivePointerWdgt.cleanupMenuWdgts clicked, opts`, `ActivePointerWdgt.coffee:1766` | partial / gesture-shaped | The first closes only pop-ups already marked. The second takes the clicked widget. |

## 6. Inspector and code browser (the key family)

| intent | method today, `path:line` | level | note |
|---|---|---|---|
| change a CLASS's method | `MemberRef.of(Klass.prototype, name).save txt` → `ClassMemberRef.save`, `meta-tools/ClassMemberRef.coffee:138` (`MemberRef.of` `meta-tools/MemberRef.coffee:61`) | intent at the model, but **editor-shaped** | Makes the edit (`_editClassMember` `:29` → `Class.applyMemberEdit` `meta/Class.coffee:310`), records it (`SourceEditsRegistry.recordClassEdit` `serialization/SourceEditsRegistry.coffee:75`) and tells (`world.noteCodeChanged` via `_notifyOfEdit` `MemberRef.coffee:316`). Throws a compile error with `typedLocation`. Needs `meta-tools` and the reflective layer, and no door awaits them for a script. **Trap:** `txt` is what an editor SHOWS, the member's comment above its code. It is split (`_typedCommentAndSource` `:157` → `Class.splitLeadingComment` `Class.coffee:748`), and code with no comment lines splits to comment `""`. That differs from the member's comment, so it is handed on (`:140`) and **clears the method's comment**. |
| change a class's member at the meta-object | `Klass.class.applyMemberEdit name, source, opts`, `meta/Class.coffee:310`; `removeMember`, `:359` | intent, but **plumbing** | Edits, records nothing and tells no one, by design (`Class.coffee:290-293`). A save of the world loses the edit, and the world keeps stale caches. Test fixtures use it today (`macros/MACRO-PATTERNS.md:1921`). It must never be the scripting API. |
| change one widget's own method | `MemberRef.of(widget, name).save txt`, `MemberRef.coffee:256` | intent | Calls `injectProperty` (`basic-widgets/Widget.coffee:4570`), records an instance edit when the value is a function (`SourceEditsRegistry.coffee:60`), then `sourceChanged` (`Widget.coffee:4198`). |
| add a member | `MemberRef.add`, `:243`; `ClassMemberRef.add`, `ClassMemberRef.coffee:79` (an edit to "undefined"); `addMethodIn category`, `:89` (a stub `->`) | intent, **unguarded** | The name rules live on the LIST widget: `MemberListWdgt._refusesAsANewMemberName` (`meta-tools/MemberListWdgt.coffee:793`) and `_refusesAsAnAnsweredName` (`:819`). A ref asked directly overwrites a member, or shadows an inherited one. |
| rename / duplicate / remove a member | `ClassMemberRef.rename` `:221`, `duplicate` `:206`, `remove` `:232` (`MemberRef` `:288` / `:273` / `:297`) | intent, **unguarded** | "I have no guard on newName: the guard is my caller's" (`:213-219`). A member with no source to recompile is refused by a bubble at the hand (`world.inform`, `_sourceToRecompileFor` `:181`). Each answers a boolean. |
| move a method to a category | `ClassMemberRef.moveToCategory category`, `:104`; `categoriesToMoveTo`, `:120` | intent | Answers `false` silently for a field, an inherited member, the category it is already in, or `constructor`. |
| add / rename / remove a category | `CategoryRef.addCategoryNamed name` `meta-tools/CategoryRef.coffee:66`; `renameTo` `:83`; `remove` `:96` | intent | Records and tells. A refusal is a bubble at the hand plus `false` (`_refusesAsANewCategoryName` `:113`). The meta-object's own `Class.addCategory` / `renameCategory` / `removeCategory` (`Class.coffee:392` / `:405` / `:418`) throw and record nothing. |
| set a class's comment | `ClassCommentRef.save txt`, `meta-tools/ClassCommentRef.coffee:74` | intent | Records, tells, and throws a refusal shaped like a compile error. `Class.setClassComment` (`:372`) records nothing. |
| add a class | `new PackageRef(part).addClassNamed name, extending: Super`, `meta-tools/PackageRef.coffee:93` | intent, **answers a boolean** | A refusal is a bubble. `Class.makeAtRunTime source, part` (`Class.coffee:1135`) answers the class but records nothing and tells no one. |
| remove a class | `PackageRef.removeClass klass`, `:204` (static) | intent | Destroys every tool standing on the class first. A refusal is a bubble. Only a class made here can be removed. |
| find by name | `browser.findByName text`, `meta-tools/InspectorBrowserWdgt.coffee:1086`; `MenusHelper.findInCode text, asker`, `menu-system/MenusHelper.coffee:72` | gesture-shaped (needs a browser, or a widget to open beside) | Walks the browser to the match, pops a menu at the hand, or shows a bubble. The queries by data exist but are private: `_whatANameFinds` `:1144`, `@_whatCodeNames` `:1417`, `@_classesIn` `:1189`, `@_membersOf` `:1214`. |
| read a member's source / notes | `Class.memberRecordOf fn`, `Class.coffee:982`; `Klass.class.commentOf` `:536` / `categoryOf` `:541` / `categories()` `:549`; `MemberRef.shownText` `MemberRef.coffee:135` (comment + code) | intent (queries) | Needs the reflective layer. |
| open an inspector on X, at a member | `Widget.spawnInspector subject, member: name`, `basic-widgets/Widget.coffee:5295` | intent door, **answers nothing** | Opens through up to three waits: the part, the subject's parts, the layer. Then it opens a browser by the hand (`InspectorBrowserWdgt.openInAWindowOn` `InspectorBrowserWdgt.coffee:543`, which DOES answer the browser, but only once everything is in). Then `browser.chooseMember` (`:560`), which answers nothing; reaching the editor takes `browser.inspectors()` (`:310`), last one, `.view`. Its `return if inspectee.destroyed` (`:5302`) applies the door-callback law. |
| type a source into an open member editor and Save | `editor.textWidget.setText src` then `MemberEditorWdgt.save()`, `meta-tools/MemberEditorWdgt.coffee:148` | gesture-shaped (needs the drawn editor) | `setText` enables the Save through the chain `StringWdgt.checkIfTextContentWasModifiedFromTextAtStart` → `TextAreaWdgt.textContentModified` (`TextAreaWdgt.coffee:107`) → the editor (`CodeAreaWdgt.coffee:65`). `save` runs `@memberRef.save` under `_savingTypedCode` (`Widget.coffee:6165`): a compile error becomes a bubble and `false`. |
| open the code browser at a class / category | `menusHelper.openCodeBrowserAt className, category`, `MenusHelper.coffee:51` | intent door, answers nothing | The same hand-rolled pair of awaits as `spawnInspector`. |
| run code against a widget (as the console does) | `Widget.evaluateString code`, `Widget.coffee:6104` | intent, **plumbing** | Tells no one. A person's run goes through the private `_runningTypedCodeAgainst` / `_runningAPersonsCode` (`:6135` / `:6150`), which ends in `sourceChanged`. |
| edit a class's STATIC member | none | none | `MemberRef.canEdit` (`:71`) answers false for a class function (it has no `injectProperty`), and `applyMemberEdit` writes the prototype only. Low value; noted for completeness. |

## 7. Layout

| intent | method today, `path:line` | level | note |
|---|---|---|---|
| set an extent / position | `setExtent` `basic-widgets/Widget.coffee:2676`, `moveTo` `:2486`, `setWidth` `:2870`, `setHeight` `:2909`, `setBounds` `:1343` | intent, with two traps | Each **silently does nothing unless the widget is free-floating** (`_setExtentNoSettle` `:2687`). None re-records the stretch proportions (family 1). |
| state a stack divider's split | `StackElementsSizeAdjustingWdgt.nonFloatDragging`, `StackElementsSizeAdjustingWdgt.coffee:89`; per cell `Widget.setMaxDim`, `Widget.coffee:6418` | gesture-shaped / intent per cell | The solve is private (`_maxDimsPuttingMyLeadingEdgeAt` `:155`). The adjuster widget exists only while the halo shows. |
| state an inspector column's width | `InspectorDividerWdgt.nonFloatDragging` `meta-tools/InspectorDividerWdgt.coffee:133`; `SplitGripWdgt.nonFloatDragging` `meta-tools/SplitGripWdgt.coffee:166` | gesture-shaped | Ends in the private `InspectorWdgt._setStatedSizeNoSettle width` (`meta-tools/InspectorWdgt.coffee:232`). `dragSplitControlBy`'s claim (`MacroToolkit.coffee:1551-1556`) is **confirmed** for columns. |
| state the inspector's strip height | `browser.viewport.divisionBox().setMaxMainDim h` then `setDesiredMainDim h`, `DivisionStackLayoutSpec.coffee:159` / `:136` | intent, partial | These are the very two fields the private `InspectorRowViewportWdgt._setStatedSizeNoSettle` (`meta-tools/InspectorRowViewportWdgt.coffee:154`) writes. But they do not clamp to the browser's least or most size (`InspectorBrowserWdgt.mostSizeOf` `:371`), and they settle twice. The claim is **partly refuted** for the strip. |
| set a division cell's size / proportion | `widget.divisionBox(axis)`, `Widget.coffee:6243` → `setDesiredMainDim` / `setMaxMainDim` / `setCrossAlignTo*`, `DivisionStackLayoutSpec.coffee:136` / `:159` / `:108-118` | intent | The gap between max and desired decides the cell's share of spare room. |
| set a content-stack element's share | `widget.contentStackSpec()`, `Widget.coffee:6263` → `setGrow` / `setGrowFromPercent` / `setDesiredWidth`, `VerticalStackLayoutSpec.coffee:158` / `:150` / `:174` | intent | |
| set min / desired / max at once | `Widget.setMinAndMaxBoundsAndSpreadability`, `Widget.coffee:6387` | intent, never settles | When attached it schedules a re-layout and does not settle it (`:6404`). Every caller today is a constructor. |
| state a stretch child's fractions | `StretchLayoutSpec.recordFor fig, provisional`, `StretchLayoutSpec.coffee:58` | none | It records the child's CURRENT edges. The recorder is the private `_rememberFractionalSituationInHoldingPanel` (`Widget.coffee:2542`). |

## 8. Serialization

| intent | method today, `path:line` | level | note |
|---|---|---|---|
| save the world to a string | `world.serializeWorldSnapshot opts`, `WorldWdgt.coffee:2957` | intent | Synchronous. Carries the desktop, the bin, the shelf, the app windows, the users and `sourceEdits`. |
| load a world from a string | `world.loadWorldSnapshot str, skipConfirm: true`, `:2995` | intent (only with `skipConfirm`) | Without it, a blocking `window.confirm` appears. Returns undefined inline, or a promise while it loads what the file needs. A refused file is shown in a bubble and the call answers undefined, so a caller cannot tell a refusal from success. |
| save one widget to a string | `widget.serialize opts`, `basic-widgets/Widget.coffee:4491` | intent, with a trap | Not resolved to the figure: on the content of a rotated widget it throws (`saveToFile` resolves it, `:4518`). |
| load a widget, detached | `Deserializer.deserialize str`, `serialization/Deserializer.coffee:20` | intent | Synchronous. Loads no lazy part: a class that has not arrived throws. Places nothing. |
| load a widget and place it | `FileLoading.loadEnvelopeString str, dropPoint`, `serialization/FileLoading.coffee:43` | intent-ish, **answers nothing** | Answers undefined or a Promise of undefined, never the widget. Errors become bubbles. A world string passed here replaces the desktop. |
| duplicate a widget | `duplicateMenuAction` `Widget.coffee:4308` (answers nothing); `duplicateBesideMe` `:4362` (answers the copy where there is a place); `fullCopy` `:4456` (detached, not figure-resolved) | intent | Only the menu asks `refusesDuplication` (`:5519`). |
| save to / load from a file | `saveToFile` `:4508`, `world.saveWorldSnapshotToFile` `WorldWdgt.coffee:2968` → `FileSaving.saveStringAsFile` `serialization/FileSaving.coffee:11`; `world.openFromFile` `:2947` → `FileLoading.openFromFileDialog` `:19` | gesture-shaped (a browser download, a file picker) | A file picker needs the user's activation, so a script cannot open one. That is correct. |
| carry source edits through a save | recorded only by `MemberRef` / `ClassMemberRef` steps (§6). The save embeds `sourceEditsRegistry.serializableRecords()` (`SourceEditsRegistry.coffee:170`) and the load replays them (`replayClassEdits` `:616`). | intent, through §6 | A class edit made at the meta-object is lost on save (§6, second row). |

## 9. Bin and shelf

| intent | method today, `path:line` | level | note |
|---|---|---|---|
| put a widget away | `widget.close()`, `basic-widgets/Widget.coffee:683` | intent | Files it in the bin. The end-of-cycle storage sort moves it to the shelf if something still reaches it (`StorageSorter.coffee:57-64`). |
| trash it for good | `widget.moveToTrash()`, `:737` | intent | Severs every shortcut and wire into it, then closes it. |
| close a window as its bar does | `FrameWdgt.closeFromFrameBar`, `FrameWdgt.coffee:1120` | gesture-shaped | A touched Maker document, a folder or a script prompts at the hand (`authoring/MakerDocumentWdgt.coffee:50`, `FolderWindowWdgt.coffee:53`, `ScriptWdgt.coffee:45`). |
| ask whether it is in the bin / on the shelf | `world.binWdgt.holds w`, `BinWdgt.coffee:102`; `world.shelfWdgt.holds w`, `ShelfWdgt.coffee:29`; `isDirectlyInBin` / `isDirectlyInShelf`, `basic-data-structures/TreeNode.coffee:149` / `:155` | intent | The answer can be stale until the cycle's sort has run; `world.storageSorter.drainPendingSort()` (`StorageSorter.coffee:40`) runs it now. |
| list the bin | none (a field walk: `world.binWdgt.viewport.contents.children`, which yields figures) | none | |
| restore from the bin | none (`world.add w` `Widget.coffee:4088` re-parents, but the caller must pass the FIGURE and re-record) | none | The right steps exist inline in the private `ShortcutWdgt._bringUpReferencedWidgetNow` (`ShortcutWdgt.coffee:154-174`). Opening the bin is press-only (`BinOpenerWdgt._activateMyTile` `BinOpenerWdgt.coffee:50`). |
| empty the bin | `world.binWdgt.emptyBin()`, `BinWdgt.coffee:85` | intent | No confirmation. Runs the sort first, so whatever is still reached is spared to the shelf. `emptyBinRequested` (`:71`) asks for confirmation at the hand. |
| shelve with a shortcut | `widget.createReferenceAndClose place, name`, `Widget.coffee:3819` | intent | |
| take off the shelf | the shortcut's press (`ShortcutWdgt._bringUpReferencedWidget` `ShortcutWdgt.coffee:127`, private); a one-window app's `launchApp` | gesture-shaped / intent for apps | |
| destroy for good | `widget.fullDestroy()`, `Widget.coffee:1009` | intent, with a trap | Not resolved to the figure. On a window's content the frame survives and rebuilds its placeholder; on an island's content the island is left empty. |

---

## The method-change question

The owner asked at which level a program's "change this method" should act. There are three levels the plan names,
plus a level 0 below them that must be named in order to be refused.

### Level 0: the class meta-object alone (`Klass.class.applyMemberEdit`)

**Exercises:** the compile and the refusals (`constructor`, code after the function, malformed notes), the `super`
rewrite, the global-scope eval, the source, comment and category stores, and the function's record.

**Does not exercise:** the record, so a save of the world loses the edit. Nor the telling: the six text caches,
the back buffers and every widget's `_codeChangedNoSettle` all go stale.

This is plumbing by its own header (`Class.coffee:290-293`): "I edit and tell no one: telling the widgets is my
CALLER's business". A load replays many edits and tells once, which is why it stays this way. **Not the API.**

### Level 1: the model, no tool (`MemberRef` / `ClassMemberRef` steps)

**Exercises.** One call runs all of level 0, then:
- the registry record (`recordClassEdit` / `recordClassMemberRemoval`), so a snapshot carries the edit and replays it;
- `WorldWdgt.noteCodeChanged` (`WorldWdgt.coffee:251`): banned widgets get another chance, the six text caches and
  the immutable back buffers are reset, every widget runs `_codeChangedNoSettle` in one settle, then `noteCodeChangeSettled`;
- `MemberListWdgt.noteMembersMayHaveChanged` and `InspectorWdgt.noteSubjectsNameMayHaveChanged`.

This is exactly the code below an inspector's Save. `MemberRef` calls itself "the one place that knows HOW it is
edited" (`MemberRef.coffee:1-3`). So a level-1 test also guards the inspector's model.

**Does not exercise:**
- the editor: its text, Save enabling, reload after the save, undo;
- a compile error's bubble (`Widget._savingTypedCode` `:6165` → `_informOfCompileErrorOrRethrow` `:6182`);
- the lazy-part doors;
- the browser's choosing.

A browser already open on the class DOES follow the change, which is the honest test of `noteCodeChanged`'s reach.

**Today's cost.** Four gaps (§6 rows 1, 4, 5):
- no door awaits `meta-tools` and the layer and answers when they are in;
- `save` is shaped for the editor, and the comment trap follows from that;
- the name guards sit on the list widget;
- refusals are bubbles at the hand (`world.inform`) instead of errors a script can catch.

### Level 2: a tool built but not in the world

This means `new MemberEditorWdgt MemberRef.of(...)` as an orphan, its text set, then `save()`.

**Adds over level 1:** only the editor's scaffolding (`_savingTypedCode`, the comment split, the reload).

**What it costs:**
- A refusal still pops a bubble, at the hand, from a widget nobody sees (`Widget.inform` `:5171-5181`:
  `popUpCenteredAtHand world`).
- The editor's layout settles as an orphan's, and a widget with no owner is never drawn.
- No person can reach this state.

Everything it proves, levels 1 and 3 prove better. **Avoid it, as the plan says.**

### Level 3: a tool opened through its door, in the world

This is `spawnInspector subject, member: name` → the browser → the editor → `textWidget.setText src` →
`MemberEditorWdgt.save()`.

**Exercises** everything a person's path does except the keystrokes:
- the part, subject-parts and layer waits;
- the browser's build and layout;
- the member chosen through its category (`_chooseMemberThrough` `InspectorBrowserWdgt.coffee:577`);
- the editor, the Save, and a compile error's bubble.

**But it is the SCREEN's API.** It is what script mode already drives in the inspector tests, so it proves no
intent-level API.

**Its door has the gap the plan names.** `spawnInspector` answers nothing, and `chooseMember` answers nothing.
Reaching the editor means walking fields: `browser.inspectors()` → last one → `.view`. A program cannot say "open
it, then act on what opened".

### Recommendation: level 1 is the API, level 3 only where the tool is the subject

This is the plan's default, with three amendments.

**Why level 1.**
1. **It is where the edit is.** The meta-object edits, and the ref records and tells. A scripting verb on the ref is
   the same mechanism the Save uses: one of each thing (the owner's rule). It is also the only level whose test
   guards the inspector's own model.
2. **It is the only level that works with nothing drawn.** That is the owner's stated goal: a scriptable product,
   and possibly a headless Fizzygum. It holds on every profile that ships code editing (`meta-tools` plus sources).
3. **Its outcome is a VALUE.** The prototype's member, the record in `world.sourceEditsRegistry.records`, a
   save-then-load round trip, a widget re-laid by the change. No picture is needed, which is §5.9 step 3's
   preference.
4. **Level 3 stays for tests whose subject is the tool.** The best of them makes the edit by the level-1 call while a
   browser stands on the class, then asserts that the browser's list and editor followed. That proves
   `noteCodeChanged`'s reach where a person sees it.

**The three amendments, without which level 1 is not usable as an API.** (All three BUILT 2026-12-10 — (c) as
`world.parts.whenAvailable`, the general door the owner asked for, (a) and (b) as gap 1 with refusals thrown:
[`two-mode-tests-plan.md`](two-mode-tests-plan.md), the owner's rulings. The lines below are the survey as written.)
- **(a) A verb that is not the editor's.** `MemberRef.changeSource source, opts = {}`: on `ClassMemberRef` it is
  `_editClassMember @name, source, opts` (`ClassMemberRef.coffee:29`) then `_notifyOfEdit`, with `opts.comment` and
  `opts.category` handed on only when given. So the comment is KEPT unless the call says otherwise; this is what
  `applyMemberEdit` already does with an absent key (`Class.coffee:314-316`). On `MemberRef` it is the same as
  `save`. `save` stays the editor's, and its comment split is right for a person who deleted the comment lines.
- **(b) The name rules move to the model.** `MemberRef.whyNameCannotBeTaken newName`, lifted from
  `MemberListWdgt._refusesAsANewMemberName` / `_refusesAsAnAnsweredName` (`MemberListWdgt.coffee:793` / `:819`).
  `add`, `rename` and `duplicate` ask it themselves. The list asks the same rule and shows it in a bubble; a script
  call throws it.
  - The same goes for the refusals now made through `world.inform` inside the refs: `_sourceToRecompileFor`,
    `CategoryRef._refusesAsANewCategoryName` and `PackageRef._whyANewClassCannotBeNamed`'s caller. The rule
    answers words, the gesture shows them, and the script verb throws them.
  - `addClassNamed` should answer the class it made (`Class.makeAtRunTime` already does), not a boolean.
- **(c) One door that awaits what code editing needs.** A core method that answers a promise: `meta-tools` in, then
  the reflective layer.
  - Proposed: `world.parts.whenCodeIsEditable()` on `PartsRegistry` (core), beside `launchApp`.
  - Today the same two awaits are hand-rolled three times: `Widget.spawnInspector` `:5295`,
    `MenusHelper.openCodeBrowserAt` `:51` and `MenusHelper.findInCode` `:72`. All three should route through the one door.
    `PartsRegistry`'s own header (`:237-238`) gives the reason: "one rule encoded in two places is how arc 4 produced
    four bugs of one shape".
  - A script then reads:
    `yield world.parts.whenCodeIsEditable()`, then `MemberRef.of(Point.prototype, "add").changeSource "(p) -> …"`.
  - A one-call sugar, `world.changeMethod "Point", "add", src` returning `Promise<true>`, is the owner's naming call.
    It should be the two lines above and nothing else.
  - ⚠ The serialization sub-agent proposed `WorldWdgt.editClassMember` calling `save`. As written that would carry
    the comment trap.

**For the door phase (level 3).**
- `Widget.spawnInspector` answers a Promise of the browser it opened (undefined when the subject died while it
  waited). The open itself stays synchronous on the inline path; only the ANSWER waits a microtask, so the suite's
  cycle timing is untouched.
- `InspectorBrowserWdgt.chooseMember name` answers the inspector that shows the member. Its `.view` is the
  `MemberEditorWdgt`.
- `openCodeBrowserAt` answers its browser.
- The macro engine needs plan §5.9's first piece of machinery: a yielded thenable holds the macro until it settles,
  hands back its value, and records a rejection as a failed assertion.

---

## The gaps, ranked (by value to a scripting user)

Each gap below names the intent method I'd propose, its signature, the class that owns it, and the internal it would call.

1. **Edit code by intent, not by editor** (§6). All in `meta-tools` unless marked core. `world.parts.whenCodeIsEditable()`
   (core) gives every member below a door that awaits it.

   | proposed method | owner | calls |
   |---|---|---|
   | `world.parts.whenCodeIsEditable() → Promise` | `PartsRegistry`, core | `whenAllLoaded ["meta-tools"]` (`PartsRegistry.coffee:256`), then `ensureReflectiveLayerLoaded` (`boot/globalFunctions.coffee:353`) |
   | `changeSource(source, opts) → true` | `MemberRef` / `ClassMemberRef` | `_editClassMember` (`ClassMemberRef.coffee:29`) + `_notifyOfEdit` (`MemberRef.coffee:316`); on an object, `save` (`:256`) |
   | `whyNameCannotBeTaken(name)` | `MemberRef` | lifted from `MemberListWdgt` `:793` / `:819`, so that `add` / `rename` / `duplicate` refuse by themselves |
   | `addClassNamed` answering the class | `PackageRef` | `Class.makeAtRunTime` (`Class.coffee:1135`) |
   | refusals thrown, not shown in a bubble | the refs | the rule answers words; the gestures (`MemberListWdgt`, `ObjectListWdgt`) show them |

   Why first: it is the owner's key case, and none of it exists in a form a program can call safely today.

2. **Every door answers what it opened, and the engine can wait on it.** Most scripts start by opening something.
   - `world.parts.launchApp name, opts = {} → Promise<window>` (`PartsRegistry`, core):
     - `WindowedApp._launchNow` (`app-kit/WindowedApp.coffee:99`) returns `buildWindow()`'s window, or the figure on
       the one-window branch.
     - `opts.at` places the window. Today four apps open at `world.hand.position()`.
     - Whether a script's launch opens the Makers' info doc is an owner question: `windowOpened` → `InfoDocs.createNextTo`.
   - `Widget.spawnInspector … → Promise<browser>` (`basic-widgets/Widget.coffee:5295`).
   - `MenusHelper.openCodeBrowserAt … → Promise<browser>` (`menu-system/MenusHelper.coffee:51`).
   - `InspectorBrowserWdgt.chooseMember name → inspector` (`meta-tools/InspectorBrowserWdgt.coffee:560`, from
     `_inspectorsAfter` `:668`).
   - **The macro engine:** a yielded thenable holds the step, in the pump of `Macro._addHeaderCode` (`macros/Macro.coffee:72`).

3. **A tool's stroke by data** (§2). `CanvasGlassTopWdgt.strokeThrough(points)` (`authoring`), points in drawing
   pixels. BUILT 2026-12-11 by the paint-tools-as-classes plan's U4 (`docs/archive/paint-tools-as-classes-plan.md`;
   `docs/architecture/paint.md` §2 says how): `strokeThrough`, `holdTool name`, `holdPenSizeStep step` and the
   drawing's `paintSurface()`, tested by `SystemTest_scriptStrokeByACall`; in script mode the macro toolkit's stroke
   verbs lay their strokes through it, and `strokeKeptReason` is gone.
   - Factor the inline bodies of `pressBegan` / `pressMoved` / `pressEnded` (`CanvasGlassTopWdgt.coffee:153` /
     `:184` / `:200`) into private cores that both the handlers and the new verb call. The steps are: take up the
     tool in reach (`_takeUpToolInReach` `:769`), `beginStep` (`StretchableCanvasWdgt.coffee:358`), `strokeBegan` /
     `strokeMoved` / `strokeEnded`, then `endStep` (`:374`). The fill, picker, shape and text tools then come with it.
   - Beside it, `StretchableCanvasWdgt.clearDrawing()` replaces the `clear` that throws (`:125`): one undoable step of
     paper over `drawingExtent()`.
   - Then `CanvasGlassTopWdgt.holdTool key` / `holdPenSizeStep n` (through `_holderOf` `:804`), which closes the
     `world.user` trap.
   - Why third: it is the one family where the core act has no public door at all. `ImageWdgt.openInWindowAt` alone
     is called 72 times in the paint tests (plan §5.2).
   - SPLIT 2026-12-11 (owner): the stroke door and the tool choice are the paint-tools plan's U4
     (`docs/archive/paint-tools-as-classes-plan.md`), built once, on the tool classes, after its U1 deletes and
     rewrites what they would call; `clearDrawing`, which that plan does not touch, moved to gap 12.

4. **Load and duplicate answer their result** (§8). All in core. BUILT 2026-12-11 (the plan's §5.9 says how; the
   doors take no `into`: a program adds the widget answered where it wants it, and `duplicate` puts its copy where the
   menu's does):
   - `WorldWdgt.loadWorld(str) → Promise`: rejects with the reason from `Deserializer.whyItCanNeverBeRestored`
     (`Deserializer.coffee:171`), never confirms, then calls `loadWorldSnapshot … skipConfirm: true` (`WorldWdgt.coffee:2995`).
   - `WorldWdgt.loadWidget(str, opts = {at, into}) → Promise<Widget>`: the body of
     `FileLoading._loadWidgetEnvelope` (`FileLoading.coffee:79`) made to answer the widget and to reject instead of
     showing a bubble.
   - `Widget.duplicate(opts = {at, into}) → copy`: asks `refusesDuplication`, then `_enclosingIslandFigure` +
     `fullCopy` + `_standCopyFreeIn` (`Widget.coffee:4322`).
   - `Widget.serialize` resolved to the figure, as `saveToFile` already is (`:4518`).

5. **Text edits with no caret** (§4). BUILT 2026-12-11 (the plan's §5.9 says how), all but the clipboard's copy and
   cut, left to the owner; two slots that meet snap to the START of the character holding them (an insertion), two
   that differ out to whole characters; `StringFieldWdgt.setValue` is a plain setter (a numeric field's refusal is
   `replaceRange`'s), its pin still read-only:
   - `StringWdgt.replaceRange(start, end, text)`: snaps through `TextSlots.slotAtOrBefore` / `slotAtOrAfter`
     (`TextSlots.coffee:57` / `:77`), `setText`, `pushUndoState` before and after as `CaretWdgt.insert` does
     (`CaretWdgt.coffee:707`), and moves a live caret on the text with `gotoSlot` (`:327`).
   - `StringWdgt.editAt(slot)`.
   - `TextAreaWdgt.setText` / `getText`, and `StringFieldWdgt.setValue`.
   - `CaretWdgt.copySelection() → text` / `cutSelection() → text`. A clipboard of the product's own is an owner
     decision.

6. **Sheet readers and Enter-like entry** (§3, `spreadsheet`). BUILT 2026-12-11 (the plan's §5.9 says how): the entry
   refuses where typing does, by a thrown Refusal, and off the sheet; `enterSource` enters in view mode still (the
   owner's ruling); `selectCell` now selects nothing off the sheet, as its comment said:
   - `SimpleSpreadsheetWdgt.sourceAt(address)` reads `@model.cellAt(address)?.source` (`SheetModel.coffee:73`).
   - `valueAt(address)` reads `@model.exportedValueAt` (`:90`).
   - `enterSourceAndMove(address, source, how)`: `_selectCellNoSettle`, the commit core of `enterSource` (`:1323`),
     then `_moveSelectionNoSettle` (`:1034`). It should ask `_takesEntry` as typing does; whether `enterSource`
     itself should is an owner question.
   - `ControllerWdgt.wirePinTo(target, pinLabel)` goes through `pinLabelled(label).setterName`
     (`basic-widgets/Widget.coffee:5962`) and refuses a read-only pin or a pin of another kind.

7. **Run a menu command by label** (§5).
   - The proper shape is a builders-to-data refactor: `Widget.menuCommands() → [CommandSpec]`, which the menu builds
     its rows from (`CommandPanelWdgt._commandSpecFrom` `:297`, `CommandSpec` `:83`), and `CommandSpec.run()`, which
     asks the row's enablement and dispatches the four slots `ButtonWdgt.trigger` dispatches (`ButtonWdgt.coffee:160`).
   - A cheaper first step: `Widget.runMenuCommand(label)`. It builds `buildWidgetContextMenu` (`Widget.coffee:5622`),
     finds the row by `label.text`, refuses a disabled row, a submenu row and a "…" row, triggers, and destroys the
     orphan menu.
   - Ranked here because most commands already have their domain method (plan §9's default for a test whose subject
     is the action).

8. **State a split** (§7). BUILT 2026-12-11 for the inspector browser (the plan's §5.9 says how), by one name on both
   cells rather than the two sketched below: `setStatedSize` on a column and on the strip, through the clamp the
   divider's drag uses, factored out of its solve (`InspectorDividerWdgt.statableSize`). The generic stack divider's
   step (the third bullet) is left unbuilt: one test drags one, and its subject is the gesture's own plane mapping.
   - `InspectorWdgt.setStatedWidth(width)` is a settling twin over `_setStatedSizeNoSettle` (`meta-tools/InspectorWdgt.coffee:232`),
     clamped as `getDesiredDim` clamps (`:196`).
   - `InspectorBrowserWdgt.setStripHeight(height)` clamps to the least and most (`mostSizeOf` `:371`), then calls
     `viewport._setStatedSizeNoSettle` (`InspectorRowViewportWdgt.coffee:154`) in one settle.
   - `Widget.setDivisionBoundaryAfter(cell, along)` on the division holder lifts the closed form out of
     `StackElementsSizeAdjustingWdgt._maxDimsPuttingMyLeadingEdgeAt` (`:155`), so the drag and the script share one solve.

9. **A placement that stays, and a nest by data** (§1, §7). The placement BUILT 2026-12-11 (the plan's §5.9 says
   how): the five public geometry doors re-record a firmly recorded widget's place at their return, once their own
   settle has applied it, rather than through the post-flush drain sketched below, which a program's next call could
   overtake by reflowing the holder before the cycle ends; the drain takes it only where the door's settle was
   deferred. A non-free-floating target still ignores the call without a word. The nest by data BUILT 2026-12-11:
   `container.embed widget, at:` (row "nest a window in a document" above; the plan's §5.9).
   - An owner question: should `moveTo` / `setExtent` / `setBounds` on a free-floating widget enqueue the
     re-record (`world.pendingFractionalReRecords.add`, as `HandleWdgt.endOfNonFloatDrag` does at `:284`)? Today a
     script's move is undone at the next desktop reflow, and a non-free-floating target ignores the call without a word.
   - `Widget.embed(aWdgt, opts = {at})` on the receiving container would be the body of `ActivePointerWdgt.drop`
     (`:801-952`) from the target onward: the figure re-expression, `_beforeChildDropped`, `add … beingDropped`, the
     sugar unwrap, the focus, then `_reactToChildDropped` / `_reactToBeingDropped`. The hand would then call it, so
     the hand and a script share it.

10. **Find in code as a query** (§6). `PackagesRef.codeNamed(text) → [{className, packageName, memberName?}]`.
    BUILT 2026-12-11 as sketched (the plan's §5.9 says how), the two queries it stands on moved with it
    (`PackagesRef.classesIn`, `PackagesRef.membersOf`), since no other class could call the browser's private ones.
    - It is the matcher `InspectorBrowserWdgt._whatCodeNames(TextWdgt.nameReadInCode text)` (`:1417`), moved to the
      model so the find and the query share it.
    - It needs `meta-tools`, so it belongs behind gap 1's door.
    - A lazy package that has not loaded lists its classes but not their members (`_membersOf` `:1214`).

11. **Bin and shelf by data** (§9). All in core:
    - `WorldWdgt.binContents()` / `shelfContents()`: drain the sort, then read the residents.
    - `Widget.restoreFromStorage(opts = {at, into})`: the steps of `ShortcutWdgt._bringUpReferencedWidgetNow` (`:154`).
    - `WorldWdgt.openBin() → window`: the body of `BinOpenerWdgt._activateMyTile` (`:50`).
    - `FrameWdgt.closeWindow(opts = {saveAs})`: the bar's policy with no prompt at the hand.

    BUILT 2026-12-11 (the plan's §5.9 says how), with two departures: `restoreFromStorage` takes `at` alone and
    requires it (a nest `into` a container is gap 9's second half, `embed`, which waits on its own design), and the
    bar's question "would this close ask to be saved?" became one query, `FrameWdgt.asksToBeSavedAtClose`, which the
    save prompt's three sites ask as well as `closeWindow`, so the two cannot disagree.

12. **Small ones.**
    - `WorldWdgt.windows()` / `windowTitled(title)`.
    - `world.focusOn(w)`: plan §5.1 extracts it from the press path.
    - `WorldWdgt.undo()` / `redo()` over `undoSubject` (`:3932`).
    - `StretchableCanvasWdgt.drawingImage()` and `setDrawingExtent(extent)`.
    - `StretchableCanvasWdgt.clearDrawing()` (from gap 3, 2026-12-11): replaces the `clear` that throws, one
      undoable step of paper over `drawingExtent()`.
    - A class's static members are not editable at any level (§6, last row).

    BUILT 2026-12-11 (the plan's §5.9 says how), all but three. `world.focusOn` is not built (ruled 2026-12-10: past
    a few generic effects a press does what each widget's own handler does). `world.undo()` / `redo()` are not built:
    a click on the desktop makes the world the editor focus, so a world answering `undo` would be its own undo subject
    (`undoSubject` asks the focus for `undo`) and its undo would call itself (probed); `world.undoSubject()?.undo()`
    is already the public door the Undo cell and the keys go through. The statics are a BACKLOG line (owner
    2026-12-11): a static edit would have to be recorded, replayed and saved as a member edit is, and no edit path
    carries one today. Two names
    differ from the list: the drawing's whole read is `drawingPixels()` (an ImageData at drawing pixels, the same at
    every pixel ratio), and its clear is the canvas's own `clear(color)`, made the drawing's (a second name would have
    left the inherited clear, which lays its colour on the picture shown and not on the drawing, reachable on a
    drawing).

**What to settle with the owner before step 2:**
- the name and home of the code-editing door (`world.parts.whenCodeIsEditable` and any one-call sugar);
- whether refusals become throws on the model, with the gestures showing them;
- whether a scripted `launchApp` opens the Makers' info doc;
- whether a scripted move re-records its place (gap 9);
- whether `enterSource` should ask `_takesEntry`.

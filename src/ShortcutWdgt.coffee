# A shortcut is a REFERENCE to another widget. What a COPY of it means is
# declared by THE ARROW CONTRACT (reference-widgets plan §4.4), per instance:
#
#   ARROW (representsContents false, the default -- a deliberate alias made by
#   "Create shortcut"): duplicating it duplicates the REFERENCE only -- both
#   copies point at, and open, the SAME referenced widget, and since only one
#   instance of a widget can be shown at once, opening either one is likely to
#   relocate it from wherever it currently sits.
#
#   NO ARROW (representsContents true -- the icon a FILING left behind, the
#   widget's primary representation): the icon IS the thing, so duplicating it
#   duplicates the CONTENTS -- the copy closure (Widget.fullCopy) follows the
#   referencedWidget edge and clones the referent too.
#
# Contrast: a launcher icon is NOT a reference -- duplicating a launcher
# and opening both copies spawns two entirely separate, independently-alive
# instances that can be shown at the same time. (Launchers are arrow-less and
# need no declaration: they hold no referencedWidget at all.)
#
# WHAT MY ICON SHOWS AND DOES IS MY REFERENT'S TO SAY, so there is one class of shortcut whatever it
# stands for, and I ask:
#   the PICTURE   artOfMyShortcut (Widget: its representative icon on the document page; a folder's and a
#                 script's window: their own icon, bare)
#   the PRESS     shortcutPressed (Widget: it comes up beside me; a script's window: its script runs)
#   the DROP      _fileDropOnMyShortcutNoSettle (a folder's window alone answers: the widget is filed in it;
#                 a shortcut to anything else takes no drop)
#   the ROWS      addRowsToMyShortcutsMenu (a script's window alone answers: "Edit script")
# A window asks its content for the three a content can have a say in (FrameWdgt).

class ShortcutWdgt extends DesktopLinkWdgt

  # The REFERENCE edge, and deliberately not called `target`: `@target` elsewhere in the tree means
  # information flow (a dataflow consumer, a dispatch receiver), and reading one as the other is the
  # hazard this name exists to remove. My membership of world.widgetsReferencingOtherWidgets is what
  # the storage sorter walks to keep a referent reachable.
  referencedWidget: undefined

  # THE ARROW CONTRACT declaration (plan §4.4): true = I present as the referent's CONTENTS
  # (no arrow badge; copy and save deepen through the reference edge), false = I am a deliberate
  # alias (arrow badge; copy shares the referent). Set ONCE at creation from the creation path
  # (filing declares content, "Create shortcut" declares reference) and never mutated -- an own
  # field, so it rides serialization and duplication untouched. ⛔ It must NEVER feed liveness:
  # to the storage classifier, the close-path query and the trash sever I am an ordinary
  # reference edge either way (graphEdgesOut below does not read it).
  representsContents: false

  # I HOLD A FIXED EDIT MODE WHILE I TAKE DROPS, as the folder I lead to does (FolderWindowWdgt
  # .alwaysInEditMode): a drop on me is my use -- it is filed in my folder, and the content I stand in is left
  # as it was -- so I answer edit mode in view-mode content (Widget.sitsInViewModeContent), and a program's
  # disable of me is refused. My caption is no part of that: it follows the content around me. Written with
  # _acceptsDrops, once, at construction, on a shortcut whose referent takes a drop through its icon; own fields,
  # so a copy and a save carry them.
  alwaysInEditMode: false

  constructor: (@referencedWidget, @title, opts = {}) ->
    @representsContents = opts.representsContents ? false
    if !@title?
      @title = @referencedWidget.colloquialName()

    # THE ONE ICON-ASSEMBLY SITE: the glyph is derived from the declaration, so it structurally
    # cannot lie -- a reference wears the arrow composite, a content-presenting icon shows the
    # bare art. A caller-supplied opts.icon replaces the INNER art only (e.g. DemoMenus'
    # "Welcome" WelcomeIconWdgt); the arrow decision stays mine.
    innerIcon = opts.icon ? @_defaultInnerIcon()
    icon = if @representsContents then innerIcon else new GenericShortcutIconWdgt innerIcon

    super @title, icon
    if @referencedWidget._fileDropOnMyShortcutNoSettle?
      @_acceptsDrops = true
      @alwaysInEditMode = true
    world.widgetsReferencingOtherWidgets.add @
    # NB at this instant I am still an orphan (my attach follows in the same
    # gesture) -- which is exactly why the mark below is mark-only and the sort
    # drains at end-of-cycle, never per-event.
    world.noteStorageMembershipMayHaveChanged()

  # the default INNER art (what shows bare on a content-presenting icon, and inside the arrow
  # composite on a reference): my referent's answer
  _defaultInnerIcon: ->
    @referencedWidget.artOfMyShortcut()

  # what a press on my tile does: my referent says (WidgetHolderWithCaptionWdgt.activated decides tile
  # or plate, and hands a tile press here)
  _activateMyTile: (arg1, arg2, arg3, arg4, arg5, arg6, arg7, doubleClickInvocation, arg9) ->
    if doubleClickInvocation
      return

    if @referencedWidget.destroyed
      @inform "The referenced item\nis dead!"
      return

    @referencedWidget.shortcutPressed @

  # a drop on me is my referent's to take (wantsDropOfChild let it through only where it takes one);
  # inside the drop's single settle, so through a non-settling core
  _reactToChildDropped: (droppedWidget) ->
    @referencedWidget._fileDropOnMyShortcutNoSettle? droppedWidget

  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    super
    @referencedWidget.addRowsToMyShortcutsMenu? @, menu

  # THE RESTORE HALF of the content-copy closure (plan §4.4): a content-presenting icon's
  # referent rides its *.fzw.json envelope as an embedded, detached second root (the Serializer
  # clears its parent exactly like the envelope root's). Home it to the SHELF -- the plan's
  # placement rule: a restored referent never appears open, and a reachable orphan is homeless
  # (the storage drain only re-files existing residents, it cannot home an orphan). The
  # attached-in-truth check keeps this a no-op in a world-snapshot restore (there the shelf is a
  # serialized root and the figure is restored as its genuine child) and idempotent across two
  # icons sharing one referent. (First, the restore every desktop icon makes: its re-layout.)
  _afterDeserialization: ->
    super
    return unless @representsContents and @referencedWidget? and !@referencedWidget.destroyed
    figure = @referencedWidget._enclosingIslandFigure()
    p = figure.parent
    return if p? and p.children? and p.children.indexOf(figure) != -1
    return unless world?.shelfWdgt?
    world.shelfWdgt._addRestingWidgetNoSettle figure
    world.noteStorageMembershipMayHaveChanged()

  # Capability query (replaces an `instanceof` test plus a referent comparison in
  # Widget.createReference): "am I a shortcut pointing at `widget`?" -- folds the referent check in.
  # Dispatched via ?() (nothing on Widget).
  # (type-test-elimination campaign)
  isShortcutTo: (widget) ->
    @referencedWidget == widget

  # My REFERENCE edge (Widget.graphEdgesOut -- the three-edge model,
  # docs/archive/graph-edges-and-lifecycle-plan.md §4.2): the referent I point at and can re-summon.
  # The guard covers a deserialization shell mid-restore, where the referent property may not be
  # re-bound yet.
  graphEdgesOut: ->
    if @referencedWidget? then super().concat [{kind: 'reference', to: @referencedWidget}] else super()

  # Bookkeeping lives in the CORE, not the public destroy() wrapper: bulk paths
  # (fullDestroy / fullDestroyChildren / teardown) recurse core-to-core and
  # never touch the public wrapper -- an override there leaves every
  # bulk-destroyed shortcut behind in the tracker. See
  # docs/archive/bin-shelf-eager-sorting-plan.md (Tier A storage audit).
  _destroyNoSettle: ->
    super
    world.widgetsReferencingOtherWidgets.delete @
    # my death may orphan my target (its document falls to the bin) -- mark for
    # the end-of-cycle sort; O(1), so bulk teardown storms stay cheap.
    world.noteStorageMembershipMayHaveChanged()

  alignCopiedWidgetToReferenceTracker: (cloneOfMe) ->
    world.widgetsReferencingOtherWidgets.add cloneOfMe
    world.noteStorageMembershipMayHaveChanged()

  # Sever my REFERENCE edge to `referent` (trash arc): my whole meaning IS that edge — the icon,
  # the caption and the click all exist to re-summon the referent — so severing it means dying,
  # not blanking (a blanked shortcut would be a lying icon whose click can only apologise).
  # Dispatched by the two sever chokepoints — world._severLivenessEdgesIntoWdgtNoSettle (the
  # trash gestures: the "Move to trash" row and both bin drop surfaces, plan R5) and
  # Widget._destroyNoSettle (referent death) — WITHOUT `?.`: a
  # future class that emits reference edges must decide its own sever behaviour, and a loud
  # throw at the sever site beats silently destroying a widget richer than a shortcut.
  _severReferenceEdgeToNoSettle: (referent) ->
    @_fullDestroyNoSettle()

  # Bring my referent up onto the desktop: a press on my tile where the referent has no other use for one
  # (Widget.shortcutPressed), and the "Edit script" row of a script's shortcut. Guard against a
  # dead / already-containing referent, un-hide it, find its grabbable root (or the referent
  # itself when it sits directly in the bin), and spawn that next to this shortcut.
  bringUpReferencedWidget: ->
    if @referencedWidget.destroyed
      @inform "The referenced item\nis dead!"
      return

    if @referencedWidget.isAncestorOf @
      @inform "The referenced item is\nalready open and containing\nwhat you just clicked on!"
      return

    # A referent may owe itself some CONTENT before it can be shown — the desktop's Examples folder
    # builds its five openers here rather than at boot, because a folder is the door that makes them
    # lazy at all (ExamplesFolderWindowWdgt). Widget's default runs the callback inline, so every
    # other shortcut in the system pays nothing and stays in this same cycle.
    # ⚠ THIS IS NOT THE ONLY WAY A REFERENT REACHES THE TREE, and it never was — so a referent that owes
    # itself content cannot rely on this ritual alone. Delete a folder's desktop shortcut and the
    # folder becomes unreachable, the storage sorter drains it to the BIN, and opening the bin paints
    # it with NO shortcut left to ever click: "shows empty once" would in fact be empty for good.
    # ⛔ The SHELF is not the route to worry about, however tempting it looks as the other resting
    # place: it has no view at all — ShelfWdgt is never added to a parent and never painted — so
    # nothing can be dragged out of it by hand. The bin is the one that is a real view.
    # ⇒ ExamplesFolderWindowWdgt ALSO fills itself from a `step`, which is the settle-safe seam for
    # building content; _reactToBeingAdded is not, since it fires INSIDE the add's own settle.
    @referencedWidget.whenReadyToBeBroughtUp => @_bringUpReferencedWidgetNow()

  # THE SECOND HALF of bringUpReferencedWidget, split out so the content-readiness seam above has
  # something to call back into. It is no _NoSettle core of anything: it settles exactly as the
  # undivided method did, through spawnAt and the re-title.
  _bringUpReferencedWidgetNow: ->
    # The question is put to my referent's FIGURE (the island a turned or scaled widget lives on, else the
    # referent): asked of the widget inside its island, which stands free there, the answer was the widget
    # itself, and it came up out of its island, upright, leaving the island empty where it stood -- in a window
    # whose content it was, on a panel, on the shelf. Its figure answers as an upright widget in that place does.
    figure = @referencedWidget._enclosingIslandFigure()
    whatToBringUp = figure.findRootForGrab()
    # findRootForGrab can return undefined (e.g. a draggable graph has no grabbable
    # root); when the referent itself rests DIRECTLY in the bin or shelf it is
    # its own root for this purpose. A referent that is merely part of a larger
    # widget resting in storage has no such direct root -- bringing it up
    # would tear it off its container, which this path must not do.
    if !whatToBringUp? and (figure.isDirectlyInBin() or figure.isDirectlyInShelf())
      whatToBringUp = figure
    if !whatToBringUp?
      @inform "The referenced item does exist\nhowever it's part of something\nthat can't be grabbed!"
    else
      # the desktop records where it comes: the add drops any record it held, and the cycle's seed records
      # the place it is spawned at (docs/architecture/layout.md, the RECORD LAW). What comes is the whole figure
      # of what was found (Widget.spawnAt): a panel that stands turned comes with its turn.
      whatToBringUp.spawnAt @center(), world
      # settling-call-sanctioned: reached from my bring-up (bringUpReferencedWidget: a press on my tile, or a
      # script shortcut's "Edit script" row) at once, or when my referent's part arrives (a promise callback),
      # never inside a settle or pass: the referent's own re-title settles here, as spawnAt does
      whatToBringUp.setTitle? @label.text


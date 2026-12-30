# I clip my subwidgets at my bounds. Which potentially saves a lot of redrawing
# and event handling.
# It's a good idea to use me whenever it's clear that there is a
# "container"/"contained" scenario going on.
# scripting API calls: Widget.embed

class PanelWdgt extends ClippingWdgt

  extraPadding: 0
  _acceptsDrops: true
  providesAmenitiesForEditing: true

  # no fill or stroke colour of my own until one is set on me (declared here over Widget's content
  # default): until then my RectangularAppearance paints me in my role, read as I am painted
  # (_surfaceFill, _surfaceStroke), so a panel saved, loaded or duplicated wears the look of the world
  # it is shown in. A subclass with a surface of its own answers its own role through the same pair.
  color: undefined
  strokeColor: undefined

  # MY HISTORY (UndoHistory): the steps a person took on me that an undo on me takes back and a redo takes again, made
  # with the first of them (_recordStep). Mine are of three kinds, one list (my undo section says what each keeps):
  # a widget MADE on me, a widget REMOVED from me, a widget PLACED AGAIN on me. They name widgets, never their pixels:
  # the tree or the bin keeps those. A subclass keeping steps of another kind keeps them here too (a drawing, its
  # pixels: StretchableCanvasWdgt). Kept in memory only: a copy and a save carry the widgets standing on me and
  # nothing to undo, so a copied or a loaded surface starts with no history.
  # A subclass's transient lists add to these (classStaticListMergedUpTheChain).
  _history: undefined
  @serializationTransients: ["_history"]
  @copyTransients: ["_history"]

  # the most steps my history keeps (its budget, UndoHistory: each step of mine weighs one)
  @MAXIMUM_STEPS: 100

  #: initialization

  constructor: ->
    super()
    @dragsDropsAndEditingEnabled = true
    @appearance = new RectangularAppearance @

  #: colour roles

  # MY LOOK while I hold no colour of my own: the generic panel's fill ...
  _surfaceFill: ->
    WorldWdgt.theme.panelFill

  # ... and its border -- unless I am a window's whole content (my frame's contents, asked of where I
  # stand as I paint), along which the frame's border and its strip's rule run: then the window
  # content's border role.
  _surfaceStroke: ->
    theme = WorldWdgt.theme
    if @parent?.isMyContents?(@) then theme.windowContentPanelStroke else theme.panelStroke

  #: menus

  # only the desktop and folder panels have menu entries
  # to invoke this
  # `folderWindow` lets a caller supply a FolderWindowWdgt SUBCLASS while reusing the installation
  # ritual below (close to the shelf, make a shortcut, count the name). WorldWdgt.createDesktop is
  # the one such caller: the Examples folder is an ExamplesFolderWindowWdgt, which fills itself on
  # first open. Menu callers pass three arguments and get the plain folder, as before.
  # THE MENU ADAPTER (see CommandCatalog.performFromMenu for the shape): the menu items
  # carry no arguments at all, so both slots arrive empty and everything defaults.
  makeFolderFromMenu: (ignored, ignored2, name, folderWindow) ->
    @makeFolder name, folderWindow

  makeFolder: (name, folderWindow) ->
    newFolderWindow = folderWindow ? new FolderWindowWdgt
    newFolderWindow.close()
    # close + reference = the FILING ritual, so the icon left behind is the folder's PRIMARY
    # representation: content-presenting under the arrow contract (reference-widgets plan §4.4)
    # — bare folder art, and a copy of it deep-copies the folder.
    newFolderWindow.createReference @, (name or world.untitledNamingService.getNextUntitledFolderShortcutName()), representsContents: true
    world.untitledNamingService.noteShortcutCreated()
    return newFolderWindow

  #: accessing

  # Keep an enclosing viewport's MIMIC paint values true when a plane is recolored/faded
  # DIRECTLY — a parent-soaked notification, a no-op under any non-viewport parent
  # (ViewportWdgt._reactToChildColorChanged guards on `child is @contents`). Living here, every
  # panel-family plane relays — the default ScrolledPaneWdgt, a FolderPanelWdgt, a ToolPanelWdgt
  # alike; VerticalStackPanelWdgt (a Widget, not a panel) declares the same pair itself.
  setColor: (aColor) ->
    aColor = super aColor
    @parent?._reactToChildColorChanged? @, aColor
    return aColor

  #: pins and dataflow

  setAlphaScaled: (alpha) ->
    alpha = super alpha
    @parent?._reactToChildAlphaChanged? @, alpha
    return alpha

  #: layout

  # The panel half of the scrolled-content contract (scroll-frame role plan P5): the PURE
  # measure of my children for a content-sizing viewport, at the width the viewport gives
  # me (its viewport minus scroll padding — the same width the text re-wrap uses). A stack
  # overrides to measure at its OWN width; a folder/toolbar plane is never content-sizing, so
  # the viewport reads its applied bounds back instead of asking this.
  scrolledContentMeasure: (widthHint) ->
    @subWidgetsMergedPreferredBounds widthHint

  # THE ROOM I KEEP FOR WHAT STANDS ON ME: the box a widget standing free on me is placed in, kept inside and
  # recorded in fractions of (StretchLayoutSpec._holderBoxOf, Widget._clampedPositionWithin, the corner branch of
  # Widget._reLayout, my icon grid's origin where I keep one). Mine is my bounds. The desktop's is what the bands
  # docked at its edges leave of it (WorldWdgt.workArea), which is the whole of how it makes room for a band.
  # PUBLIC query: a spec and a clamp ask it of the holder they work for.
  workArea: ->
    @bounds

  #: structure

  # The panel-side scroll-topology chokepoint (mirror of Widget._amIDirectlyInsideViewport,
  # which asks the same question from a CONTENT widget's viewpoint): am I the panel a viewport
  # clips and scrolls? Asked of the PARENT as a role query (ViewportWdgt.isMyContentsPanel
  # — scroll-frame role plan P3), so it is true for ANY panel-family class serving as a plane
  # (the default ScrolledPaneWdgt, a FolderPanelWdgt, a ToolPanelWdgt), and the two policy
  # callers below (detach refusal, grab-to-parent) read as intent.
  _amITheContentsPanelOfAViewport: ->
    (@parent?.isMyContentsPanel? @) ? false

  #: drag and drop

  # Do my direct children get the "lock to panel/desktop" menu toggle? Panels are lockable
  # surfaces (the world included); a viewport doesn't define this capability at all — its
  # direct children are chrome — while children INSIDE the scrolled contents get the toggle
  # from their own PanelWdgt parent. Capability via ?() at the lock-menu site
  # (type-test-elimination ε).
  childrenCanLockToMe: ->
    true

  #: event handling

  # DO I TAKE MARKS (Widget.takesMarks): a PLAIN panel does, while it sits in no view-mode content
  # (Widget.sitsInViewModeContent) -- a stroke on it, or on what stands on it, leaves the tool's mark standing on
  # it. A panel of any other kind is a surface only where its own class says so (the desktop, a Maker's page, a
  # drawing), so a folder's panel, a list's pane, a sheet's cells, a mark and the tool's feedback take none.
  takesMarks: ->
    @constructor is PanelWdgt and not @sitsInViewModeContent()

  # (the click-to-caret forward for a scrolled pane holding one text lives on
  # ScrolledPaneWdgt.activated, which supers into this)
  activated: (pos, ignored_button, ignored_buttons, ignored_ctrlKey, shiftKey, ignored_altKey, ignored_metaKey) ->
    @bringToForeground()

  #: marks

  # WHAT A MARK ON ME ASKS OF ME, once I take marks (takesMarks; the desktop and a Maker's page answer through
  # these too). WHAT ARRIVES ON ME IS KEPT AS A WIDGET: a mark whose stroke closes on me stands where it was drawn
  # (MarkWdgt.finishAt asks), and a widget dropped or placed on me stays the widget it is (the hand and a creator's
  # click ask, through ?(): ActivePointerWdgt.landingWouldBakeColdText,
  # StretchableWidgetContainerWdgt.acceptsSmartPlacedWidgets). I keep no painting to take either into, as a drawing
  # does (StretchableCanvasWdgt.keepsArrivalsAsPaint)
  keepsArrivalsAsPaint: ->
    false

  # MY GRID, what a mark on me lays whole pixels of (MarkWdgt.drawingExtent): my extent, a grid pixel a plane unit
  gridExtentForMarks: ->
    @extent()

  # THE PAPER a mark on me lays where it lays paper (MarkWdgt.paper: an eraser's), a Paper: a flat one of the fill I
  # am PRESENTED in -- my own colour, else the role I answer in view mode where I answer one (a Maker's page,
  # StretchablePanelWdgt), else my role's as it stands (RectangularAppearance._fillColor) -- the one chain a text on
  # me reads its page's fill by (SimpleTextWdgt._fillOfMyPage), so a page's paper is its presenting white in either
  # mode, never the tone it is edited in; undefined where that chain answers no fill. Read at each use, so a mark
  # lays the paper I am presented in as it lays.
  paperForMarks: ->
    fill = @color ? @_viewModeSurfaceFill?() ? @_surfaceFill()
    new Paper fill  if fill?

  # MY PICTURE, what a mark on me reads of me (MarkWdgt.pixelAt, MarkWdgt.fillAt): the ImageData of `box` -- a
  # Rectangle of whole grid pixels counted from my top left -- within my grid
  # (gridExtentForMarks; with no `box`, my whole grid), at the pixel ratio (its width and height that area's times
  # ceilPixelRatio); undefined where the two do not meet. The contract a drawing keeps too
  # (StretchableCanvasWdgt.pictureForMarks). Mine is what a person sees of my plane there: painted in ONE paint of my
  # own, in the picture mode of the paint walk (WorldWdgt.paintingAPictureForMarksOf: no open stroke's mark, no
  # feedback, caret, ring or highlight, not the hand, not my own shadow), onto a canvas of the area made as any image
  # of mine is (fullImage, told the area in my parent's plane), then read in one go. The mode is mine for that one
  # paint, the one it found put back after it, whatever the paint did; a read changes nothing a screen paint reads.
  pictureForMarks: (box) ->
    grid = new Point(0, 0).extent @gridExtentForMarks()
    area = (box?.spread() ? grid).intersect grid
    return undefined  if area.isEmpty()
    pictureBefore = world.paintingAPictureForMarksOf
    world.paintingAPictureForMarksOf = @
    try
      canvas = @fullImage bounds: area.translateBy @position()
    finally
      world.paintingAPictureForMarksOf = pictureBefore
    canvas.getContext("2d").getImageData 0, 0, canvas.width, canvas.height

  # A TEXT OPENED ON ME AT THE GRID PIXEL `at`, in the ink `color` and at the font size `fontSize`, typed in at
  # once: what the text tool's stroke opens at its release (MarkWdgt.openPendingText, with the pen's size and the
  # ink as they stand then). It is a TEXT BOX, the Text button's (TextWdgt.textBox: its letters fitting its box),
  # empty, its box starting as ONE LINE at the pen's size and FOLLOWING ITS LETTERS through its first edit
  # (TextWdgt.boxFollowsItsLetters): it grows right as it is typed, a line taller at Enter, and where I keep a
  # record of its place (a slide's page) the record follows it; once that edit ends it is an ordinary text box,
  # its letters scaling with its box (a handle's resize, a slide page's). It goes when an edit ends with it empty
  # (TextWdgt.goesWhenLeftEmpty), so a tap that types nothing leaves nothing behind. A drawing's opener
  # (StretchableCanvasWdgt.openPendingText) makes another text: a stamp held PENDING, at the pen's size whatever
  # is typed, locked to the drawing and named by its pendingStamp until a stroke stamps it into the painting; I
  # hold mine as any child of mine, unlocked and named by nothing, a text a person moves, edits and deletes as any
  # other. Its top left is mine plus `at`, a grid pixel being a plane unit of mine (gridExtentForMarks), set before
  # the add and again after it, as a mark's box is (MarkWdgt.beginOn): placed while it is no child of mine yet, so
  # a holder that records its children's places at the add records this one, and asked for again once it is mine,
  # so a holder that places what it is given keeps it there.
  #   IT WAS NEWLY MADE ON ME (noteWidgetMadeOnMe), so an undo on me takes it back, with its letters, once its edit
  # is over: while it is typed in, the undo keys are its caret's, a letter at a time. One left empty is destroyed as
  # its edit ends, and my history passes over what is destroyed, so it leaves no step.
  openPendingText: (at, fontSize, color) ->
    text = TextWdgt.textBox "", fontSize: fontSize, color: color
    text.goesWhenLeftEmpty = true
    text.boxFollowsItsLetters = true
    topLeft = @position().add(at).round()
    @_settleLayoutsAfter =>
      text._followMyLettersNoSettle()
      text._applyMoveTo topLeft
      @_addNoSettle text
      text._moveToNoSettle topLeft
    @noteWidgetMadeOnMe text
    world.edit text

  # THE SELECTION RING OF A MARK ON ME. Every panel a widget stands on -- a page, the desktop, a folder's panel, a
  # viewport's plane, the bin's -- paints the ring of a kept mark standing on it (hostsSelectionRingsOfMarks): a
  # kept mark selected on me names me the host of its ring (MarkWdgt.hostOfMySelectionRing), and I paint it OUTSIDE
  # the mark's box, framing its ink, never over it -- the ring any widget wears (Highlight.paintSelectionRing: its
  # width, its colour, the corners its box shows) grown outward by its own width. The world decides once per cycle
  # whose ring I paint and around which box (WorldWdgt._updateEditorSelectionOverlay), telling me the mark, through
  # the two public answers below, which a window gives too for its page and a viewport for its plane (FrameWdgt,
  # ViewportWdgt). I paint it right after the mark among my children (_paintChildrenOver), so it stands where the
  # mark stands: over what stands behind the mark, under what stands in front of it (a window over a mark on the
  # desktop covers its ring as it covers its ink), and, as the mark is, under my border and cut at my box. To the
  # damage machinery the ring is part of the mark's place (MarkWdgt.drawnAreaAround), so what repaints it is the
  # mark's own damage, never mine.

  # DO I PAINT THE RING OF A KEPT MARK STANDING ON ME, outside its box: a panel does, any surface a widget stands
  # on. A transform island does not (TransformFrameWdgt: its content paints into its buffer, turned, and what it
  # paints itself stands outside that), nor does a mark (MarkWdgt). PUBLIC capability, asked through ?() by a
  # mark of what holds it (MarkWdgt.hostOfMySelectionRing).
  hostsSelectionRingsOfMarks: ->
    true

  # THE BOX OF THE RING I paint for `aMark`, a mark on me, in my plane: its box grown by the ring's width. The one
  # home of the ring's geometry, read by my paint, by the mark, which counts the ring in the area painted at its place
  # (MarkWdgt.drawnAreaAround), and by the world, which keeps the last answer and tells me when it changes -- the mark
  # moved, resized or re-cut (MarkWdgt.setPenSizeAtStep). PUBLIC query, read live.
  hostedSelectionRingBox: (aMark) ->
    aMark.boundingBox().expandBy WorldWdgt.theme.selectionOutlineWidth

  # IS A STROKE OPEN ON ME: does a mark standing on me say its stroke is open (strokeIsOpen, a capability: a child
  # that is no mark answers nothing)? The one question behind the refusal of a second stroke on me
  # (MarkWdgt.strokeThrough) and of an undo or a redo of mine while one is (_undoNoSettle, _redoNoSettle; a
  # drawing's too, StretchableCanvasWdgt). One fact, the mark's own, for a call's stroke and a press's alike, from
  # the stroke's opening until its release has laid it or a cancel has destroyed its mark, through its own
  # strokeEnded too, whoever still names the mark then. PUBLIC query.
  aStrokeIsOpenOnMe: ->
    @children.some (each) -> each.strokeIsOpen?()

  #: undo

  # THE UNDO PROTOCOL (canUndo, canRedo, undo, redo): every widget that answers it is a subject of the Undo and Redo
  # cells and keys (WorldWdgt.undoSubject, redoSubject). The two verbs settle around my own cores (_undoNoSettle, _redoNoSettle),
  # and a subclass keeping steps of another kind in the history I keep (UndoHistory) answers the two cores, and which of
  # its steps can be taken (_stepCanBeTaken), in my place: a drawing, for its pixels (StretchableCanvasWdgt).
  #   MINE ARE THE STEPS A PERSON TOOK ON ME (a slide's page, a plain panel, the desktop), each a record
  # {widget, kind, kept}: `kind` is "made", "removed", "placed" or "moved", and `kept` is what its next undo or redo
  # puts back, a record {place, aspects}: a place as I keep one (placeOf) and the names of the aspects of it that
  # count.
  #   A WIDGET MADE on me (noteWidgetMadeOnMe: a paint tool's mark kept here as a widget at its release, a new widget
  # the hand dropped, a creator's product, the text tool's note, a widget a person carried here out of the bin). Its
  # undo sends the widget to the bin, as a close sends it; its redo puts it back as I kept it (its place, its size, its
  # turn, its depth among my children).
  #   A WIDGET REMOVED from me (a person's close of it sent it to the bin, by its menu's Delete or, a window standing
  # here, by its Close: _removeAsAStepNoSettle; or a person carried it off me into the bin:
  # noteWidgetCarriedOffToStorage). The made step's mirror: its undo puts the widget back as I kept it; its redo sends
  # it to the bin again. A made or a removed step keeps the whole place its widget stood at for as long as the widget
  # is off me, and nothing while it stands here.
  #   A WIDGET MOVED between me and another holder that keeps places (noteWidgetMovedBetween: a person carried it
  # from the one and put it down on the other). ONE step, kept by each of the two that keeps steps, a record
  # {widget, kind, on, kept}: `on` is the holder the widget stands on, and `kept` is {surface, place}, the holder it
  # left and its place there. Each undo or redo of it takes the widget from the one to the other, placed as kept, and
  # the step then names them the other way round (_swapHolderOfNoSettle), so the two are one act; and the other
  # holder's history hears it (UndoHistory.noteTakenElsewhere), so whichever of the two a person stands on, the step's
  # next taking is the same.
  #   A WIDGET PLACED AGAIN on me (noteWidgetPlacedOnMe: moved, resized or turned by the hand or by a handle, or
  # nudged by an arrow key, staying on me). It keeps, of the place its gesture changed, the aspects the gesture
  # changed; each undo or redo of it puts those back and keeps what it found in their place (_swapPlaceOfNoSettle), so
  # the two are one act. The nudges of one widget are ONE step while that step stays open (UndoHistory.openStep).
  #   WHAT AN UNDO OR A REDO TAKES is my newest step whose widget is WHERE THE ACT FINDS IT (_stepCanBeTaken). The act
  # that puts a widget back on me -- a removed step taken back, a made step taken again -- finds it RESTING in the bin
  # or on the shelf (alive, the test a program's way back out of storage makes, Widget.restoreFromStorage). Every
  # other act finds it STANDING on me: alive, and its home seen through any island that turns it
  # (Widget._parentThroughIslands) myself; a moved step's finds it standing on the holder the step names, the other
  # holder on a screen to take it. A step whose widget is elsewhere is passed over and kept, and counts again
  # once the widget is back where the act finds it (moved off me and back; taken out of the bin by hand and deleted
  # again); a step of a destroyed widget (the bin emptied, a widget stamped into a drawing) is dropped. A step
  # recorded after an undo drops the redo.
  # Neither acts while a stroke is open on me (aStrokeIsOpenOnMe): the mark being laid is the newest at its release.

  # Have I a step to undo?
  # scripting API
  canUndo: ->
    @undoStamp()?

  # Have I a step to redo?
  # scripting API
  canRedo: ->
    @redoStamp()?

  # THE STAMP OF THE STEP MY UNDO WOULD TAKE (UndoHistory: the greater, the newer), or undefined with none. Whoever
  # answers it keeps steps (UndoHistory.keepersInReachOf), and the newest stamp in a reach says whose undo a person's undo
  # is (WorldWdgt.undoSubject). Asked every cycle (WorldWdgt._keepEditingOnScreenNoSettle). PUBLIC query.
  undoStamp: ->
    @_history?.stepToUndo((step) => @_stepCanBeTaken step, true)?.at

  # THE STAMP OF THE STEP MY REDO WOULD TAKE, or undefined with none: the newest in a reach says whose redo a
  # person's redo is (WorldWdgt.redoSubject). Asked every cycle, as undoStamp is. PUBLIC query.
  redoStamp: ->
    @_history?.stepToRedo((step) => @_stepCanBeTaken step, false)?.at

  # LET GO OF WHAT I KEPT FOR REDO: a step was recorded by another keeper in my reach (UndoHistory.endRedosAround).
  # PUBLIC notification.
  forgetRedo: ->
    @_history?.forgetRedo()
    return

  # CAN `step` OF MY HISTORY BE TAKEN -- back, for an undo (`back` true), or again, for a redo: is its widget where
  # the act finds it (my undo section)? The act that puts the widget back on me (a removed step taken back, a made
  # step taken again) finds it resting in the bin or on the shelf (their holds looks through an island); every other
  # finds it standing on me.
  _stepCanBeTaken: (step, back) ->
    widget = step.widget
    return false  if widget.destroyed
    if step.kind is "moved"
      widget._parentThroughIslands() is step.on and not step.kept.surface.surelyNotShowingUpOnScreenBasedOnVisibilityCollapseAndOrphanage()
    else if step.kind is (if back then "removed" else "made")
      PanelWdgt.restsInStorage widget
    else
      widget._parentThroughIslands() is @

  # Take back the newest of what my history holds, through my core (_undoNoSettle): here the newest step that can be
  # taken back, a made widget sent to the bin, a deleted one put back on me as I kept it, a placed one put back as it
  # stood; on a drawing its newest step. Refused, by a thrown Refusal in the
  # core's words, with nothing to undo or while a stroke is open on me (on a drawing, also while a step is under way).
  # scripting API
  undo: ->
    @_settleLayoutsAfter => @_undoNoSettle()

  _undoNoSettle: ->
    throw new Refusal "Nothing\nto undo"  unless @canUndo()
    throw new Refusal "A stroke is\nunder way"  if @aStrokeIsOpenOnMe()
    @_forgetStepsOfDestroyedWidgets()
    step = @_history.takeForUndo (each) => @_stepCanBeTaken each, true
    switch step.kind
      when "made" then @_takeOffNoSettle step
      when "removed" then @_putBackOnNoSettle step
      when "moved" then @_swapHolderOfNoSettle step, true
      else @_swapPlaceOfNoSettle step
    return

  # Bring back what my history took back, through my core (_redoNoSettle): here the newest step taken back that can be
  # taken again, a made widget put back on me as I kept it, a deleted one sent to the bin again, a placed one put
  # back as its gesture left it; on a drawing the step undone last.
  # Refused, by a thrown Refusal in the core's words, with nothing to redo or while a stroke is open on me (on a
  # drawing, also while a step is under way).
  # scripting API
  redo: ->
    @_settleLayoutsAfter => @_redoNoSettle()

  _redoNoSettle: ->
    throw new Refusal "Nothing\nto redo"  unless @canRedo()
    throw new Refusal "A stroke is\nunder way"  if @aStrokeIsOpenOnMe()
    @_forgetStepsOfDestroyedWidgets()
    step = @_history.takeForRedo (each) => @_stepCanBeTaken each, false
    switch step.kind
      when "made" then @_putBackOnNoSettle step
      when "removed" then @_takeOffNoSettle step
      when "moved" then @_swapHolderOfNoSettle step, false
      else @_swapPlaceOfNoSettle step
    return

  # A PERSON CLOSES `aWdgt`, which stands on me and whose steps I keep (keepsStepsOf; Widget.closeAsAStep asks it and
  # says which gestures these are). It goes to the bin as a close sends it, and its removal is the newest step of my
  # history, so an undo on me puts it back as I kept it: its place, its size, its turn, its depth among my children.
  # I am the editor focus then, whatever was: the person acted on me, so the undo keys act on me next, as after a
  # stroke on me. A core, inside the settle of the close that asks it.
  _removeAsAStepNoSettle: (aWdgt) ->
    @_takeOffNoSettle @_recordStepOf aWdgt, "removed"
    world._setEditorFocusNoSettle @
    return

  # THE WIDGET OF `step` GOES TO THE BIN, as a close sends it: a made step taken back, a removed one taken again, a
  # person's close (_removeAsAStepNoSettle). The step keeps the whole place it stands at, read before the close takes it off
  # me, for the act that puts it back (_putBackOnNoSettle).
  #   The widget often holds the editor focus, itself or in what it holds (a drop leaves what it drops the focus): I
  # am the focus then, as after a stroke on me, so the undo keys go on acting on me. Left on a widget resting in the
  # bin, the focus would hand no tool and no key anything to act on (WorldWdgt.editableEditorFocus), and neither the
  # redo nor the next undo would answer. A focus standing anywhere else stays where it is.
  _takeOffNoSettle: (step) ->
    taken = step.widget
    step.kept = place: @placeOf(taken), aspects: @_placeAspects()
    focus = world.editorFocusWdgt
    heldTheFocus = focus? and taken._enclosingIslandFigure().isAncestorOf focus
    taken._closeNoSettle()
    world._setEditorFocusNoSettle @  if heldTheFocus
    return

  # THE WIDGET OF `step` COMES BACK ON ME from where it rests: a made step taken again, a removed one taken back,
  # stood on me as kept (_standAsKeptNoSettle). The step keeps nothing while its widget stands on me.
  _putBackOnNoSettle: (step) ->
    @_standAsKeptNoSettle step.widget, step.kept.place, step.kept.aspects
    step.kept = undefined
    return

  # `aWdgt`, WHICH STANDS ELSEWHERE, STANDS ON ME AGAIN AT `place`, a place I kept of it (placeOf): its figure (the
  # island turning it, if one does) is placed while it is no child of mine yet, so a holder that records its
  # children's places at the add records this one; once it is mine, its kept place is put back in the aspects named,
  # all of them where none is (_putBackAtNoSettle): the box as I kept it, its record where I keep one, its turn, and
  # its depth among my children.
  _standAsKeptNoSettle: (aWdgt, place, aspects = @_placeAspects()) ->
    figure = aWdgt._enclosingIslandFigure()
    figure._applyMoveTo @position().add place.offset
    @_addNoSettle figure
    @_putBackAtNoSettle aWdgt, place, aspects
    return

  # THE UNDO AND THE REDO OF A MOVED STEP are one act: its widget goes from the holder it stands on (step.on) to the
  # one the step keeps, stood there as kept, and the step then names that holder as the one it stands on and keeps
  # the one it left, with the widget's place there, for the next time. The other of the two holders hears that the
  # step was taken (noteStepTakenElsewhere), back or again. THE FOCUS FOLLOWS THE WIDGET: where it is the figure that
  # shows the widget, as its drop left it (the widget, or the island turning it), it is the figure that shows it on
  # the holder reached, since an island comes or goes as the widget changes plane and a focus on one that went would
  # be on nothing; so the widget stands, focused, on the page the undo keys act on next. Any other focus stays.
  _swapHolderOfNoSettle: (step, back) ->
    left = step.on
    reached = step.kept.surface
    found = left.placeOf step.widget
    focused = world.editorFocusWdgt is step.widget._enclosingIslandFigure()
    reached._standAsKeptNoSettle step.widget, step.kept.place
    world._setEditorFocusNoSettle step.widget._enclosingIslandFigure()  if focused
    step.on = reached
    step.kept = surface: left, place: found
    (if left is @ then reached else left).noteStepTakenElsewhere step, back
    return

  # THE UNDO AND THE REDO OF A PLACED STEP are one act: its widget is put back as the step keeps it, in the aspects
  # the step names, and the step then keeps what the widget had in those aspects, for the next time. The focus stays
  # where it is: on the widget, if its gesture left it there.
  _swapPlaceOfNoSettle: (step) ->
    found = @placeOf step.widget
    @_putBackAtNoSettle step.widget, step.kept.place, step.kept.aspects
    step.kept = place: found, aspects: step.kept.aspects
    return

  # THE ASPECTS OF A PLACE, in the order a put-back writes them: where (the top left), size, turn, and order (the
  # depth among my children).
  _placeAspects: ->
    # hand-list-sanctioned: SystemTest_macroRedoPutsAWidgetBackAsItsSurfaceKeptIt fails with where, size or order
    # missing. The words are my own, read by _putBackAtNoSettle and _boxToPutBack: they mirror no member.
    ["where", "size", "turn", "order"]

  # WHERE `aWdgt`, a widget standing on me, STANDS, as I keep it: its PLACE, a record
  #   offset   its figure's top left from mine (the figure: the island turning it, if one does)
  #   extent   its figure's extent
  #   inner    its own extent (the figure's, but under an island, where a resize is written to the widget)
  #   edges    the record I keep of its box, {left, top, right, bottom} in fractions of mine, where I keep one
  #            (_edgesIKeepOf); undefined elsewhere
  #   degrees  its turn
  #   behind   the child of mine standing right behind its figure; undefined at the very back
  # A place is read at event time, by a gesture before and after it writes and by my undo, so it must not depend on
  # what the cycle has settled: the box is the one ASKED FOR where a write still waits (a handle's writes are
  # deferred), the one applied elsewhere. Any panel answers; whether I keep steps is asked where one is recorded.
  # PUBLIC query: a gesture that moves a widget asks it of the surface the widget stands on (PanelWdgt.standingOf).
  placeOf: (aWdgt) ->
    figure = aWdgt._enclosingIslandFigure()
    position = figure.desiredPosition ? figure.position()
    extent = figure.desiredExtent ? figure.extent()
    offset: position.subtract @position()
    extent: extent
    inner: aWdgt.desiredExtent ? aWdgt.extent()
    edges: @_edgesIKeepOf aWdgt, figure, position, extent
    degrees: aWdgt.rotationDegrees()
    behind: @children[@children.indexOf(figure) - 1]

  # THE RECORD I KEEP OF `figure`'s BOX, as its four edges, or undefined where I keep none (I consume no record of
  # it: Widget.consumesFractionalGeometryOf; or I have no area to take fractions of). The record that STANDS is read
  # as it is (StretchLayoutSpec.edges), never re-derived from the box it granted, which would drift. Where none
  # stands yet (a provisional one, or none: the fill drain has not recorded it), or one is about to be re-taken (a
  # write waits on the figure, or a re-record was asked for: a handle's drag, WorldWdgt.pendingFractionalReRecords),
  # the edges are the ones the next drain will take: the box about to stand, in my box, by the arithmetic of
  # StretchLayoutSpec.recordFor.
  _edgesIKeepOf: (aWdgt, figure, position, extent) ->
    room = @workArea()
    return undefined  unless @consumesFractionalGeometryOf(figure) and room.width() > 0 and room.height() > 0
    spec = figure.layoutSpec
    reRecords = world.pendingFractionalReRecords
    waiting = figure.desiredPosition? or figure.desiredExtent? or reRecords.has(aWdgt) or reRecords.has(figure)
    return spec.edges()  if spec?.isStretchElement?() and not spec.provisional and not waiting
    left: (position.x - room.left()) / room.width()
    top: (position.y - room.top()) / room.height()
    right: (position.x + extent.x - room.left()) / room.width()
    bottom: (position.y + extent.y - room.top()) / room.height()

  # Do places `a` and `b` of one widget differ in `aspect`?
  _placesDifferIn: (aspect, a, b) ->
    switch aspect
      when "where" then not a.offset.equals b.offset
      when "size" then not (a.extent.equals(b.extent) and a.inner.equals(b.inner))
      when "turn" then a.degrees isnt b.degrees
      when "order" then a.behind isnt b.behind

  # PUT `aWdgt` BACK AT `place` IN THE ASPECTS NAMED, inside my undo's or my redo's settle; every other aspect of
  # where it stands stays as it is. Its turn first (an island comes or goes with it, so the figure is read after).
  # Under an island a kept size is written to the widget itself, the island following it. Then the box
  # (_boxToPutBack), which SUPERSEDES what a gesture left waiting on the figure: a write not yet applied (the
  # non-settling cores compare with the applied box, so a kept box equal to it would leave a waiting write to win at
  # the flush) is dropped first, as a holder drops them where it grants a child's box (StretchablePanelWdgt._reLayout).
  # Last the order: its figure back in front of the sibling it stood in front of, where that one is a child of mine
  # still.
  _putBackAtNoSettle: (aWdgt, place, aspects) ->
    if aspects.includes("turn") and aWdgt.rotationDegrees() isnt place.degrees
      aWdgt._setRotationDegreesNoSettle place.degrees
    figure = aWdgt._enclosingIslandFigure()
    if aspects.includes("where") or aspects.includes("size")
      if aspects.includes("size") and figure isnt aWdgt
        aWdgt.desiredExtent = undefined
        aWdgt._setExtentNoSettle place.inner
      box = @_boxToPutBack aWdgt, figure, place, aspects
      figure.desiredPosition = undefined
      figure.desiredExtent = undefined
      figure._setBoundsNoSettle box
    if aspects.includes("order") and figure.moveToStandInFrontOf place.behind
      # cross-invalidation-sanctioned: z-order structural verb -- I moved this child among my children, and the
      # repaint of what moved is the child's own to ask (the shape of Widget.bringToForeground's)
      figure._fullChanged()
    return

  # THE BOX TO PUT `figure` BACK AT: the kept offset and extent for the aspects named, the ones it stands at for the
  # others. Where I keep a record of it now and kept one then, the record is stated again from the same mix (the
  # near edges of the one, the spans of the other; the kept record whole where both are the kept ones) and the box is
  # the one I grant from it at my size now (_boxMyRecordGrants), so a widget goes back to its place on me however I
  # was resized since; the re-record a gesture asked for is answered by it. An aspect not named is taken from the
  # kept record too while it stands, in pixels, as it was kept: a gesture's end re-takes the whole record from the
  # pixels, the aspect it did not change with it, which rounds it on a surface resized since the record was made, and
  # the widget would come back a pixel off. Where I keep a record now and kept none then, the record is re-taken from
  # the box after the flush, as after a handle's drag.
  _boxToPutBack: (aWdgt, figure, place, aspects) ->
    now = @placeOf aWdgt
    offset = if aspects.includes("where") then place.offset else now.offset
    extent = if aspects.includes("size") then place.extent else now.extent
    box = @position().add(offset).extent extent
    unless now.edges? and place.edges?
      world.pendingFractionalReRecords.add aWdgt  if now.edges?
      return box
    near = if offset.equals place.offset then place.edges else now.edges
    span = if extent.equals place.extent then place.edges else now.edges
    edges = near
    unless near is span
      edges =
        left: near.left
        top: near.top
        right: near.left + (span.right - span.left)
        bottom: near.top + (span.bottom - span.top)
    spec = figure.layoutSpec
    unless spec?.isStretchElement?()
      spec = new StretchLayoutSpec
      figure._setLayoutSpec spec
    spec.restate edges
    world.pendingFractionalReRecords.delete aWdgt
    world.pendingFractionalReRecords.delete figure
    @_boxMyRecordGrants spec, box

  # THE BOX MY RECORD `spec` GRANTS a child about to stand at `box`: its PLACE alone, along each axis whose near
  # edge is recorded inside my work area (a fraction of zero or more), its extent kept -- what the desktop grants
  # from a record (Widget._moveInDesktopToFractionalPosition says why an edge recorded outside is left alone). A
  # surface that scales what it holds grants the whole box (StretchablePanelWdgt).
  _boxMyRecordGrants: (spec, box) ->
    room = @workArea()
    x = if spec.leftFraction >= 0 then room.left() + Math.round(spec.leftFraction * room.width()) else box.left()
    y = if spec.topFraction >= 0 then room.top() + Math.round(spec.topFraction * room.height()) else box.top()
    new Point(x, y).extent box.extent()

  #: drawing

  # My children's paint over `rectangle` (Widget._paintChildrenOver), with the ring I host painted at its mark's
  # place among them (_paintMyChildrenFrom).
  _paintChildrenOver: (aContext, rectangle, appliedShadow) ->
    @_paintMyChildrenFrom 0, aContext, rectangle, appliedShadow

  # My children from the one at `first` to my front one, each over `rectangle` through the clip it shows through
  # (_clipThroughForChild), and -- in the normal pass, while the world names me the host of the selection ring
  # (WorldWdgt.editorSelectionRingHost) -- the ring of the one the world names selected (isEditorSelected, the one
  # name of that fact) painted right after it (_paintRingOfHostedMark), so the children in front of it stand over
  # its ring as over its ink. The ring is painted exactly where the mark's own paint runs (its nothing-to-draw check,
  # Widget.preliminaryCheckNothingToDraw: none while it is hidden or collapsed), so each frame that paints the ring
  # has the mark record its place, ring included (Widget._recordDrawnAreaForNextDamageRects), and the place erased
  # when the ring goes or moves is the one it was painted at. No ring in a picture of a surface for its marks
  # (WorldWdgt.paintingAPictureForMarksOf): it stands over the plane, no part of it. Also the desktop's paint from
  # its frontmost coverer (WorldWdgt._paintedFromFrontmostCoverer), which paints its children from there.
  _paintMyChildrenFrom: (first, aContext, rectangle, appliedShadow) ->
    hosting = !appliedShadow? and !world?.paintingAPictureForMarksOf? and world?.editorSelectionRingHost() is @
    for index in [first...@children.length]
      child = @children[index]
      clip = @_clipThroughForChild rectangle, child
      child.fullPaintIntoAreaOrBlitFromBackBuffer aContext, clip, appliedShadow
      if hosting and world.isEditorSelected(child) and !child.preliminaryCheckNothingToDraw(clip, aContext)
        @_paintRingOfHostedMark aContext, rectangle, child
    return

  # THE RING OF `aMark`, the mark on me the world names selected: in the selection outline's one scope
  # (Highlight.paintSelectionRing), clipped to `rectangle`, the part of me being painted, filling the ring's box
  # (hostedSelectionRingBox), its corners the ones the mark's box shows (cornerRadiiFollowingMyOutline) each grown by
  # the ring's width, a square corner staying square, its stroke half off: no border runs under it, outside the mark.
  _paintRingOfHostedMark: (aContext, rectangle, aMark) ->
    [damageBox, sl, st, al, at, w, h] = @calculateKeyValues aContext, rectangle
    return unless damageBox? and damageBox.isNotEmpty() and w >= 1 and h >= 1
    width = WorldWdgt.theme.selectionOutlineWidth
    corners = aMark.cornerRadiiFollowingMyOutline aMark.boundingBox()
    radii = ((if radius > 0 then radius + width else 0) for radius in corners)
    Highlight.paintSelectionRing aContext, al, at, w, h, (@hostedSelectionRingBox aMark), radii, false

  #: notifications

  # PUBLIC notification from the world: the ring I paint for a mark on me came, went or moved. Nothing of mine to
  # repaint: the ring is part of the mark's place to the damage machinery (MarkWdgt.drawnAreaAround), and every way it
  # comes, goes or moves invalidates the mark itself -- a select or a deselect by the world's own invalidation of the
  # old and new selected widget (WorldWdgt._updateEditorSelectionOverlay), a move, a resize or a re-cut by the
  # mark's own change of box, a carry, a bin or a destroy by the mark's damage as it leaves me -- which repaints its
  # place and its ring alone, where mine would repaint my whole box, the whole screen's on the desktop.
  noteHostedSelectionRingChanged: ->
    return

  # A WIDGET WAS NEWLY MADE ON ME by a person's gesture, `aWdgt`, standing on me now: a mark at its stroke's release
  # (MarkWdgt.finishAt tells me, after its add), a new widget the hand dropped (ActivePointerWdgt.drop), what a click on
  # a creator placed (CreatorWdgt._noteMadeByMyClick) or the text tool's note (openPendingText). It is the newest widget
  # of my history, the one an undo on me takes back first, and a widget taken back before it is no more to redo
  # (_recordStepOf). I tell no one of it (WorldWdgt.noteUndoAnswersChanged says why).
  #   I KEEP IT ONLY WHERE I TAKE MARKS AND KEEP THEM AS WIDGETS: a page being edited, a plain panel, the desktop. A
  # panel that arranges what it holds (a document's flow, a folder) takes none and records nothing, since a redo puts a
  # widget back at a place, not in an order; a drawing keeps marks as paint, and its steps are its own. A mark finds the
  # answer yes, having asked it at its press, but where a program puts me in view mode while its stroke is open: I keep
  # the mark then, and no step for it. PUBLIC notification: what made the widget tells me.
  noteWidgetMadeOnMe: (aWdgt) ->
    return  unless @takesMarks() and not @keepsArrivalsAsPaint()
    @_recordStepOf aWdgt, "made"
    return

  # A WIDGET WAS PLACED AGAIN ON ME by a person's gesture, `aWdgt`, which stood on me at `placeBefore` (placeOf) when
  # the gesture began and stands on me still: the hand dropped it back on me (ActivePointerWdgt.drop) or a handle's
  # drag moved, resized or turned it (HandleWdgt.endOfNonFloatDrag), both telling me through
  # PanelWdgt.noteGestureEnded; or an arrow key nudged it, which I did myself (nudgeAsAStep). The step keeps, of
  # where it stood, the aspects the gesture changed, so an undo puts those back and leaves alone what something else
  # changed since. A gesture that changed none (a drag dropped back in place, a handle at its target's least size)
  # is no step. A nudge is a placing `inARun` (it changes where and nothing else): it joins the step still open
  # (UndoHistory.openStep) where that step is of the same widget -- it is that step still, which goes on keeping where
  # the widget stood before the run, so one undo takes the whole run back -- and else it is a step that stays open.
  # Kept where noteWidgetMadeOnMe keeps a made widget, but for a window standing on
  # the desktop (keepsStepsOf). PUBLIC notification with no effect but the record.
  noteWidgetPlacedOnMe: (aWdgt, placeBefore, inARun) ->
    return  unless @keepsStepsOf aWdgt
    placeNow = @placeOf aWdgt
    aspects = @_placeAspects().filter (aspect) => @_placesDifferIn aspect, placeBefore, placeNow
    return  if aspects.length is 0
    return  if inARun and @_history?.openStep?.widget is aWdgt
    @_recordStepOf aWdgt, "placed", {place: placeBefore, aspects: aspects}, inARun
    return

  # A PERSON CARRIED `aWdgt`, WHICH STOOD ON ME AT `placeBefore` (placeOf) and whose steps I kept, INTO THE BIN (a drop
  # on the bin's icon or in its window; PanelWdgt.noteGestureEnded tells me): the step a close of it makes
  # (_removeAsAStepNoSettle), so an undo on me puts it back as it stood, and a redo sends it to the bin again. And I
  # am the editor focus, as after a close: the drop left the focus on the widget, which rests in the bin now, where
  # no tool and no key has anything to act on. What the bin's own drop did stands (it cut the wires into the widget
  # and out of it, Widget.moveToTrash), and no undo rebuilds a wire. PUBLIC notification.
  noteWidgetCarriedOffToStorage: (aWdgt, placeBefore) ->
    @_recordStepOf aWdgt, "removed", place: placeBefore, aspects: @_placeAspects()
    @_settleLayoutsAfter => world._setEditorFocusNoSettle @
    return

  # A PERSON CARRIED A WIDGET BETWEEN ME AND ANOTHER HOLDER, and `step` is the record of it (my undo section: a moved
  # step, the one record both holders are told of, each where it keeps steps: PanelWdgt.noteGestureEnded). It is the
  # newest step of my history. PUBLIC notification with no effect but the record.
  noteWidgetMovedBetween: (step) ->
    @_forgetStepsOfDestroyedWidgets()
    @_recordStep step
    return

  # A STEP I KEEP WITH ANOTHER HOLDER (a moved step) WAS TAKEN THERE, back or again: my history has it change sides
  # too (UndoHistory.noteTakenElsewhere). PUBLIC notification.
  noteStepTakenElsewhere: (step, back) ->
    @_history?.noteTakenElsewhere step, back
    return

  # KEEP A STEP OF `aWdgt` IN MY HISTORY, the newest, and answer it: a record {widget, kind, kept} (my undo section),
  # weighing one. The steps of widgets destroyed since go first (the bin emptied, a widget stamped into a drawing).
  _recordStepOf: (aWdgt, kind, kept, staysOpen) ->
    @_forgetStepsOfDestroyedWidgets()
    @_recordStep {widget: aWdgt, kind: kind, kept: kept}, staysOpen

  # KEEP `step` IN MY HISTORY, the newest, and answer it; my history is made with the first step kept, with my budget
  # (_historyBudget), and the step weighs what I say it does (_weightOfStep). What the other keepers in my reach kept
  # for redo goes, as mine does (UndoHistory.endRedosAround).
  _recordStep: (step, staysOpen) ->
    @_history ?= new UndoHistory @_historyBudget()
    @_history.record step, @_weightOfStep(step), staysOpen
    UndoHistory.endRedosAround @
    step

  # THE MOST MY HISTORY KEEPS (UndoHistory's budget), in the unit my steps weigh in (_weightOfStep): mine, a hundred steps
  _historyBudget: ->
    PanelWdgt.MAXIMUM_STEPS

  # WHAT `step` WEIGHS against my history's budget: mine, one each
  _weightOfStep: (step) ->
    1

  # LET GO OF the steps of destroyed widgets, in either list of my history, and of the moved steps one of whose two
  # holders is destroyed: before a step is recorded or taken
  _forgetStepsOfDestroyedWidgets: ->
    @_history?.forgetWhere (step) -> step.widget.destroyed or step.on?.destroyed or step.kept?.surface?.destroyed
    return

  # A PERSON NUDGES `aWdgt`, WHICH STANDS ON ME, BY `delta` (an arrow key on it selected:
  # WorldWdgt.pressKey): its figure, the island turning it if one does, moves by `delta` in my
  # plane, placed as a program's moveTo places it, so where I keep a record of its box I re-record it. It is a step
  # of mine as a drag's end is (noteWidgetPlacedOnMe), a placing IN A RUN: the nudges of one widget, no other step of
  # mine between, are one step, which an undo takes back whole (noteWidgetPlacedOnMe). A widget a layout
  # places is refused by moveTo's own thrown Refusal: the keys ask first (WorldWdgt.focusVerbForKey).
  nudgeAsAStep: (aWdgt, delta) ->
    placeBefore = @placeOf aWdgt
    figure = aWdgt._enclosingIslandFigure()
    figure.moveTo figure.position().add delta
    @noteWidgetPlacedOnMe aWdgt, placeBefore, true
    return

  # DO I KEEP AS A STEP WHAT A PERSON DOES TO `aWdgt`, WHICH STANDS ON ME: its move, its resize, its turn, its close?
  # Where I keep a widget made on me (noteWidgetMadeOnMe says where), but for a window standing on the desktop
  # (FrameWdgt.isTopLevelWindow): a window is moved, sized and closed all the time, and the keys after it act on what
  # the person works in. A window nested on a page is content there, and what a person does to it is a step. Nor
  # for a menu or a prompt still mid-gesture (FrameWdgt.isTransientPopUp), which its close destroys. PUBLIC query:
  # asked for a widget about to be closed (PanelWdgt.surfaceKeepingStepsOf).
  keepsStepsOf: (aWdgt) ->
    @takesMarks() and not @keepsArrivalsAsPaint() and not aWdgt.isTopLevelWindow?() and not aWdgt.isTransientPopUp?()

  # WHERE `aWdgt` STANDS, for a gesture about to move it: a record {surface, widget, place, keepsSteps, rested} of the
  # widget proper (the content of an island that turns it), the holder it stands on seen through that island, its
  # place there as that holder keeps one (placeOf), whether that holder keeps as a step what a person does to it
  # (keepsStepsOf) and whether it rests in the bin or on the shelf (restsInStorage); undefined where it stands on
  # nothing that keeps a place. The last two are facts of where it stands NOW, read here because the gesture's end
  # cannot ask them: a window standing on the desktop is no step of the desktop, and is no such window once it
  # stands on a page. Asked by the two gestures that place a widget again, each before its first write: the hand as
  # a person lifts (ActivePointerWdgt.noteAboutToLift), a handle at its drag's first sample
  # (HandleWdgt.noteDragOfMyTargetBegins).
  @standingOf: (aWdgt) ->
    widget = aWdgt._dropPolicyProxy()
    surface = widget._parentThroughIslands()
    # a band stands in its host's slot, at no place a surface keeps: the docks place it (EdgeDocks). So lifting
    # one off a screen edge is no step, as lifting one off a window's edge is none
    return undefined  if surface?.edgeDocks?().holds widget
    place = surface?.placeOf? widget
    return undefined  unless place?
    {surface, widget, place, keepsSteps: surface.keepsStepsOf(widget), rested: PanelWdgt.restsInStorage(widget)}

  # DOES `aWdgt` REST IN THE BIN OR ON THE SHELF (their holds looks through an island)? PUBLIC query.
  @restsInStorage: (aWdgt) ->
    (world.binWdgt?.holds(aWdgt) or world.shelfWdgt?.holds(aWdgt)) is true

  # THE GESTURE THAT READ `stood` (standingOf) IS OVER, and where its widget came to stand says what the gesture was
  # (one that died is no step of anyone):
  #   - on the surface it stood on: it was PLACED AGAIN there, which hears of it with the place it stood at before
  #     (noteWidgetPlacedOnMe);
  #   - in the bin or on the shelf, a person having carried it there (a drop on the bin; a drop into a folder, which
  #     files it and rests it on the shelf): it was REMOVED from that surface, which hears of it where it kept the
  #     widget's steps (noteWidgetCarriedOffToStorage);
  #   - on another holder, having rested in the bin or on the shelf: it was MADE on that holder as far as a person
  #     sees, which hears of it (noteWidgetMadeOnMe), so its undo sends the widget back to the bin;
  #   - on another holder that keeps places: it was MOVED from the one to the other, ONE step both are told of
  #     (noteWidgetMovedBetween), each where it keeps the widget's steps -- the surface it left as it kept them when
  #     the gesture began, the holder reached as it keeps them now. So an undo on either takes the widget back, and
  #     a redo on either brings it over again. A holder that keeps no place (a document's flow, a window taking it
  #     as its content) ends no step;
  #   - in a host's edge slot (a window's, the desktop's): docked, which is no step of any surface.
  @noteGestureEnded: (stood) ->
    return  unless stood? and not stood.widget.destroyed
    {surface, widget, place} = stood
    holder = widget._parentThroughIslands()
    # it came to stand in a host's slot (a window's, the desktop's): a dock is no step of any surface, the
    # desktop's own included -- the band is lifted back out by its strip, and stands at no place to put back
    return  if holder?.edgeDocks?().holds widget
    if holder is surface
      surface.noteWidgetPlacedOnMe widget, place
    else if PanelWdgt.restsInStorage widget
      surface.noteWidgetCarriedOffToStorage widget, place  if stood.keepsSteps
    else if stood.rested
      holder?.noteWidgetMadeOnMe? widget
    else if holder?.placeOf?
      step = {widget, kind: "moved", on: holder, kept: {surface, place}}
      surface.noteWidgetMovedBetween step  if stood.keepsSteps
      holder.noteWidgetMovedBetween step  if holder.keepsStepsOf widget
    return

  # THE SURFACE THAT KEEPS AS A STEP WHAT A PERSON DOES TO `aWdgt` WHERE IT STANDS -- its move, its resize, its turn,
  # its close -- or undefined: the holder it stands on seen through any island that turns it (standingOf), where that
  # holder keeps such steps (keepsStepsOf). Asked before a person's close of a widget (Widget.closeAsAStep).
  @surfaceKeepingStepsOf: (aWdgt) ->
    stood = @standingOf aWdgt
    stood.surface  if stood?.surface.keepsStepsOf stood.widget

  # Gesture-driven re-fit of my enclosing container (@parent): DEFER to the cycle. Dispatched from
  # ActivePointerWdgt.drop AFTER a self-settling add (outside any pass) -> the else arm invalidates the
  # container so its _reLayout re-fits on the cycle. Gated on @parent?._reLayoutChildren? to preserve the
  # original "only a tracking container reacts" semantics. (fam 2 -- deferred-layout-residuals-audit.md)
  # (the scroll-holder relays — _reactToChild*InViewport — live on ScrolledPaneWdgt, which
  # supers into these; scroll-frame role plan P3)
  _reactToChildDropped: (droppedWidget) ->
    @_reFitContainer @parent

  # A child leaves me. A widget of my history that leaves me DESTROYED -- deleted, destroyed by a program, destroyed
  # with me -- is let go of here, at its death. Its destroyed flag is set before its parent hears
  # (Widget._destroyNoSettle), so by then my canUndo and canRedo count it no more, and no answer of mine flips here.
  # A widget a person stamps into a drawing does not die here: the drag carries it off me to the hand first, so it is
  # no child of mine when the drawing destroys it. A widget that merely moves off me stays in my history, passed over
  # while it stands elsewhere (_stepCanBeTaken), since it may come back. Asked first, so the desktop, which has no
  # parent, hears it too.
  _reactToChildRemoved: (child) ->
    @_history?.forgetWhere((step) -> step.widget is child)  if child.destroyed
    return unless @parent?
    # Skip the re-fit when @isOrphan() -- SAFE ONLY at this REMOVAL seam (not a blanket rule: a shared
    # orphan-skip in _invalidateLayout broke 63 tests). Attached removals re-fit as before -- see docs/archive/end-of-cycle-flush-endgame-plan.md.
    return if @isOrphan()
    @_reFitContainer @parent

  #: structure

  # puts the widget in the Viewport
  # in some sparse manner and keeping it
  # "in view"
  # NON-settling: every caller (a drop into the bin via BinOpenerWdgt._reactToChildDropped, the
  # close/lost re-home chain) runs inside an enclosing settle, so this must not re-enter the settle tier
  # through a public add. (The public self-settling wrapper was removed when its last caller -- the drop --
  # went cores-only; nothing needs a standalone settling entry here.)
  _addInPseudoRandomPositionNoSettle: (aWdgt) ->
    width = @width()
    height = @height()

    posx = Math.abs(hashOfString aWdgt.toString()) % width
    posy = Math.abs(hashOfString aWdgt.toString() + "x") % height
    position = @position().add new Point posx, posy

    @_addNoSettle aWdgt
    aWdgt._applyMoveTo position
    # The settle-time up-edge alone does NOT cover this: it's gated on FRAME-CHANGE, and a scattered widget
    # already settles AT the frame the move above applied -- the re-fit below must be scheduled explicitly. See docs/archive/ordered-downwalk-stage-b-plan.md (§9-N2).
    @_reFitContainer @parent


  #: drag and drop

  detachesWhenDragged: ->
    if @parent?

      # otherwise you could detach a Frame contained in a
      # ViewportWdgt which is very strange
      if @_amITheContentsPanelOfAViewport()
        return false

      return super

  grabsToParentWhenDragged: ->
    if @parent?

      # otherwise you could detach a Frame contained in a
      # ViewportWdgt which is very strange
      if @_amITheContentsPanelOfAViewport()
        if @parent.canScrollByDraggingBackground and @parent.isScrollableNow()
          return false
        else
          return true

      return super

    # doesn't have a parent
    return false
  
  #: notifications

  _reactToChildGrabbed: (child) ->
    @_reFitContainer @parent

  #: menus
  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    super
    if @children.length
      menu.addLine()
      menu.addMenuItem "Move all inside", @, "keepAllSubwidgetsWithin", toolTip: "keep all subwidgets\nwithin and visible"
  
  keepAllSubwidgetsWithin: ->
    @children.forEach (m) =>
      m._moveWithin @


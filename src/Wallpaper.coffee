# Wallpaper — the desktop's wallpaper: the available background patterns, the
# currently-chosen one, applying a choice, and the menu to pick it. Lifted out
# of WorldWdgt as a plain delegated collaborator (the MacroToolkit pattern): the
# world HAS-A one, reachable as world.wallpaper, and DesktopAppearance paints the
# desktop by reading world.wallpaper.laidPatternName. NB inside these
# methods `world.` is the live world GLOBAL, while `@` means this Wallpaper --
# so the picker menu items target `@` to reach this object's own setPattern.
#   The patterns themselves are the class's: each one's tile, drawn once per pixel ratio, and the one fill that
# lays it (Wallpaper.fillPattern), which paints the desktop's pattern and a paper's alike (Paper.paintBackgroundInto),
# so a mark laying the desktop's paper lays the very pixels the desktop shows.
# OO-backlog Phase 6 step 6a.3.
class Wallpaper

  # THE SIDE OF A PATTERN'S TILE, in plane units: a pattern repeats every so many units each way, from the top left
  # of what it is filled from (fillPattern's origin; Paper.phaseAt)
  @TILE_SIDE: 5

  # THE PATTERNS MADE SO FAR, each kept under its name and the pixel ratio it was made at (_patternNamed): a Map, made
  # at the first pattern asked for, let go at a change of code and at a world's teardown (forgetPatternsMade)
  @_patternsMade: undefined

  pattern1: "plain"
  pattern2: "circles"
  pattern3: "vert. stripes"
  pattern4: "oblique stripes"
  pattern5: "dots"
  pattern6: "zigzag"
  pattern7: "bricks"
  patternName: undefined
  # world.wallpaper is a shared, per-world singleton: when something that refers to
  # it is deep-copied (e.g. duplicating a menu whose item targets it), the copy must
  # KEEP THE REFERENCE, not clone the wallpaper -- otherwise the copy's picker would
  # set a dead clone's pattern instead of the desktop's. This flag tells
  # the Duplicator to keep the reference (the way it already keeps external Widgets).
  keptByReferenceOnDeepCopy: true

  # Serialization: this per-world singleton is encoded symbolically as {"$wk":"wallpaper"}
  # and re-bound to the destination world's own wallpaper on restore -- WellKnownObjects' table
  # matches it by identity against world.wallpaper, so no marker is declared here. See
  # docs/architecture/serialization-duplication-reference.md §4a.

  constructor: ->
    @patternName = @pattern1

  # my seven patterns in menu order, as a list rather than seven hand-numbered call sites
  patternNames: ->
    [@pattern1, @pattern2, @pattern3, @pattern4, @pattern5, @pattern6, @pattern7]

  # what a reflecting menu row reads to decide whether it is the ticked one
  # (MenuRowReflectionSpec.readerName)
  currentPatternName: -> @patternName

  # THE PATTERN LAID OVER THE DESKTOP'S COLOUR: my pattern's name, undefined where it is plain, which lays none --
  # what the desktop fills (DesktopAppearance) and what its paper wears (WorldWdgt.paperForMarks)
  laidPatternName: ->
    @patternName  unless @patternName is @pattern1

  # THE PATTERN `patternName` FILLED over `area` of `context`, a Rectangle of the context's DEVICE pixels (a pattern
  # anchors to the space it is filled in: under the logical pixels' scale its tile would scale with the pixel ratio,
  # and its phase follow the scale's translation), its tile's top left at the device point `origin`, at `alpha`.
  # The one fill of a pattern, the desktop's (DesktopAppearance) and a paper's (Paper.paintBackgroundInto) alike.
  # Nothing for no pattern.
  @fillPattern: (context, patternName, area, origin, alpha) ->
    pattern = @_patternNamed patternName
    return  unless pattern?
    context.save()
    context.globalAlpha = alpha
    context.translate origin.x, origin.y
    context.fillStyle = pattern
    context.fillRect area.left() - origin.x, area.top() - origin.y, area.width(), area.height()
    context.restore()
    return

  # THE PATTERNS MADE SO FAR LET GO, each made again of its tile at its next asking (_patternNamed): what a change of
  # code does (WorldWdgt.noteCodeChanged), since a pattern is drawn by its tile's code, and what a world's teardown
  # does (WorldWdgt._teardownWorldStructureNoSettle), since the store outlives every world the page builds
  @forgetPatternsMade: ->
    @_patternsMade = undefined
    return

  # THE PATTERN `patternName` at the pixel ratio as it stands: the one made of its tile (_patternOfATileOf) at the
  # first asking for that name at that ratio, kept until a change of code or a world's teardown (_patternsMade,
  # forgetPatternsMade); undefined for none
  @_patternNamed: (patternName) ->
    return undefined  unless patternName?
    @_patternsMade ?= new Map
    key = patternName + " at " + ceilPixelRatio
    @_patternsMade.set key, @_patternOfATileOf patternName  unless @_patternsMade.has key
    @_patternsMade.get key

  # A REPEATING PATTERN OF THE TILE of `patternName`: the tile, TILE_SIDE plane units a side at the pixel ratio
  # (made through the factory, so it honours the backend), drawn in logical pixels -- the pattern's own colours, a
  # design the person picks -- then a pattern of it made (a pattern keeps the tile as it is then)
  @_patternOfATileOf: (patternName) ->
    tile = HTMLCanvasElement.createOfPhysicalDimensions new Point @TILE_SIDE * ceilPixelRatio, @TILE_SIDE * ceilPixelRatio
    pctx = tile.getContext "2d"
    pctx.useLogicalPixelsUntilRestore()

    switch patternName
      when Wallpaper::pattern2
        pctx.fillStyle = 'rgb(244, 243, 244)'
        pctx.fillRect 0,0,5,5
        pctx.lineWidth = 0.25
        pctx.beginPath()
        pctx.arc 2,2,2,0,2*Math.PI
        pctx.fillStyle = 'rgb(220, 219, 220)'
        pctx.fill()
      when Wallpaper::pattern3
        pctx.fillStyle = 'rgb(244, 243, 244)'
        pctx.fillRect 0,0,5,5
        pctx.moveTo 1,0
        pctx.lineTo 1,5
        pctx.strokeStyle = 'rgb(225, 224, 225)'
        pctx.stroke()
      when Wallpaper::pattern4
        pctx.fillStyle = 'rgb(244, 243, 244)'
        pctx.fillRect 0,0,5,5
        pctx.moveTo 0,5
        pctx.lineTo 5,0
        pctx.strokeStyle = 'rgb(225, 224, 225)'
        pctx.stroke()
      when Wallpaper::pattern5
        pctx.fillStyle = 'rgb(244, 243, 244)'
        pctx.fillRect 0,0,5,5
        pctx.moveTo 2,2
        pctx.lineTo 4,4
        pctx.strokeStyle = 'rgb(225, 224, 225)'
        pctx.stroke()
      when Wallpaper::pattern6
        pctx.fillStyle = 'rgb(244, 243, 244)'
        pctx.fillRect 0,0,5,5
        pctx.moveTo 0,0
        pctx.lineTo 3,3
        pctx.lineTo 5,0
        pctx.strokeStyle = 'rgb(225, 224, 225)'
        pctx.stroke()
      when Wallpaper::pattern7
        pctx.fillStyle = 'rgb(244, 243, 244)'
        pctx.fillRect 0,0,5,5
        pctx.moveTo 0,5
        pctx.lineTo 5,0
        pctx.moveTo 2.5,2.5
        pctx.lineTo 0,0
        pctx.strokeStyle = 'rgb(225, 224, 225)'
        pctx.stroke()

    pctx.createPattern(tile, 'repeat')

  # ── dataflow node protocol ─────────────────────────────────────────────────────────────────
  # I am a NODE, and I need not be a Widget to be one — the protocol is duck-typed, exactly as
  # SecondsSource/FrameSource already prove. Being a node is what lets a menu row SUBSCRIBE to my
  # pattern instead of being fixed up by whoever happened to change it.
  dataflowValue: -> @patternName

  # The desktop menu's "Wallpapers" submenu, opened by that row (slot 1), beside which it stands
  # (MenuWdgt.popUpAtHand).
  wallpapersMenu: (menuItem, targetWidget)->
    menu = new MenuWdgt menuItem, target: targetWidget, title: "Wallpapers"

    # Each row DECLARES that it shows my current pattern; the row is born with the right tick and
    # re-derives it whenever I announce a change, in this menu and in every other open copy
    # (MenuItemWdgt._subscribeToWhatIShow). Nothing here indexes rows[1..7] any more —
    # that hand-numbering broke the day anyone added a divider. A row SHOWS its pattern's name
    # capitalised ("Vert. stripes") -- the label it is born with and the label its reflection keeps
    # it at -- while its argument and its tick's value are the pattern name itself, the value
    # the desktop paints by and a snapshot saves.
    for patternName in @patternNames()
      rowLabel = CommandPanelWdgt.rowLabelOfValue patternName
      menu.addMenuItem rowLabel, @, "setPatternFromMenu",
        arg1: patternName
        reflection: MenuRowReflectionSpec.tickWhen @, "currentPatternName", patternName, rowLabel

    menu.popUpAtHand()

  # menuItem is the OPTIONAL menu context (only setPatternFromMenu has one) and rides last,
  # where omitting it costs no caller an `undefined`.
  setPattern: (thePatternName, menuItem) ->
    if @patternName == thePatternName
      return

    @patternName = thePatternName
    # the world repaints its backdrop itself in this public notification (its
    # DesktopAppearance reads my laidPatternName)
    world.noteWallpaperChanged()

    # ANNOUNCE the change: the drain then re-derives every subscribed menu row, wherever it is.
    # However my pattern changed — this menu, another open copy, a script, the loader — the ticks
    # follow, because they are views of this value rather than a redraw somebody remembered to do.
    world.dataflow.markStale @

  # THE MENU ADAPTER (see StringWdgt.setFontNameFromMenu for the shape): a menu action is
  # dispatched as `target[action].call target, theButton, subject, arg1, arg2`, so the
  # picked pattern rides slot 3 and the item itself slot 1.
  setPatternFromMenu: (menuItem, ignored2, thePatternName) ->
    @setPattern thePatternName, menuItem



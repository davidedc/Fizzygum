# What is left of the menu-action helper after arc 3 split the demo catalogue out into
# DemoMenus: the actions that SHIP. `binIconAndText` builds the Bin desktop icon
# (WorldWdgt.createDesktop calls it), `popUpDevToolsMenu` is the "Dev" submenu reachable
# from any widget's context menu on the index page, `openCodeBrowser` its "Code browser"
# row's action (and the desktop menu's own "Code browser" row's, in developer mode),
# `openCodeBrowserAt` the same browser opened on a class's category (a paint tool cell's "Paint
# verbs"), `findInCode` the browser opened on what a name selected in a code text names (the text's
# "Find in code" row), with `findInCodeChosen` its menu's rows where several classes declare the name,
# and `newScriptWindow` opens a script frame. Everything demo-shaped lives in DemoMenus
# (reached as `demoMenus`), which a production build does not ship at all.
#
# Keeping actions off the widgets themselves is still the point: a varying number of helper
# methods on a widget is problematic for visual diffing on inspectors.

class MenusHelper

  popUpDevToolsMenu: (widgetOpeningThePopUp, widgetThisMenuIsAbout) ->
    menu = new MenuWdgt widgetOpeningThePopUp, target: @, title: "Dev tools"
    menu.addMenuItem "Inspect", widgetThisMenuIsAbout, "inspect", toolTip: "open a window\non all properties"
    menu.addMenuItem "Console", widgetThisMenuIsAbout, "createConsole", toolTip: "console"
    menu.addMenuItem "Code browser", @, "openCodeBrowser", toolTip: "open a window\non all the code"

    menu.popUpAtHand()

  # THE CODE BROWSER, opened: an inspector browser on the PACKAGES (PackagesRef: a row per part this
  # artifact ships), in a window of its own, opened as the inspector is
  # (InspectorBrowserWdgt.openInAWindowOn). The action of my Dev tools menu's "Code browser" row,
  # which is about no widget: the browser opens on the code, whatever widget the menu was opened on;
  # and of the desktop menu's own row (WorldWdgt.buildContextMenu, in developer mode, where this
  # artifact ships the part), the opener a production desktop has, with no demos part to reach Dev tools.
  #   The SECOND door through which core reaches the lazy `meta-tools` part, under the law of the other
  # two (Widget.spawnInspector, whose comment has it whole; the third, a find in code, is findInCode
  # below): the part asked for at the PART level (world.parts.isAvailable: a `lean` build ships none, and
  # nothing opens), then awaited -- its load bringing the class source text the packages' classes, a
  # class's categories, its members and its comment are read off (parts.json `requiresSources`); the
  # already-loaded case synchronous; the tool's classes named under the await, which buildSystem/check-part-edges.js reads
  # as their guard. It acts on no widget, so no subject of it can die during the waits, and the
  # door-callback law (PartsRegistry.whenAllLoaded) has nothing to guard. The opener's body is its
  # sibling's (openCodeBrowserAt), opened at no class, and so is its answer.
  openCodeBrowser: ->
    @openCodeBrowserAt()

  # THE CODE BROWSER, opened as openCodeBrowser opens it, then, when `className` names a class, standing
  # on that class at its category `categoryName`, through the browser's own walk, as a find of the class
  # walks there (InspectorBrowserWdgt.standOnTheCategory): the package's row, the class's, the category's,
  # each chosen as a click chooses it, the last brought into view. The action of a paint tool cell's
  # "Paint verbs" (PaintToolButtonWdgt.openPaintVerbs: the paint tools' class,
  # PaintTool, at its paint verbs). The class's part is awaited first, so its categories are read off it.
  #   ANSWERS A PROMISE OF THE BROWSER, once it stands and its walk is made, as Widget.spawnInspector answers its
  # own; undefined in it on a build shipping no meta-tools. REFUSES, by the answer's rejection with a Refusal and
  # nothing opened, a class the browser does not list or a category its class does not show
  # (InspectorBrowserWdgt.whyCannotStandOn). The answer is made by `new Promise`, so a refusal thrown on the
  # inline path (every part already in) is its rejection too, never a throw out of the call
  # (PartsRegistry.whenAvailable has the case).
  # scripting API
  openCodeBrowserAt: (className, categoryName) ->
    return Promise.resolve undefined unless world.parts.isAvailable "meta-tools"
    new Promise (resolve) ->
      resolve world.parts.whenAllLoaded ["meta-tools"], ->
        partsOfTheClass = if className? then world.parts.partsNeededFor [className] else []
        world.parts.whenAllLoaded partsOfTheClass, ->
          Refusal.throwIfAny InspectorBrowserWdgt.whyCannotStandOn className, categoryName  if className?
          browser = InspectorBrowserWdgt.openInAWindowOn new PackagesRef()
          browser.standOnTheCategory className, categoryName  if className?
          browser

  # FIND IN CODE: the class or the member `text` names (TextWdgt.nameReadInCode), found among every class's
  # code and shown in a code browser beside the window `asker` stands in, or in a menu or a bubble by the
  # hand (InspectorBrowserWdgt.findInCode says which). The action behind a code text's "Find in code" row
  # (TextWdgt.findSelectionInCode, `asker` that text) and behind a row of the menu a find opens
  # (findInCodeChosen).
  #   The THIRD door through which core reaches the lazy `meta-tools` part, under the law of the other
  # two (Widget.spawnInspector has it whole): the part asked for at the PART level, then awaited -- its
  # load bringing the source text a class's members and categories are read off; the already-loaded
  # case synchronous; the tool's classes named under the await. It acts
  # for `asker`, which can die during the waits (its window closed), so the callback asks first (the
  # door-callback law, PartsRegistry.whenAllLoaded).
  findInCode: (text, asker) ->
    return unless world.parts.isAvailable "meta-tools"
    world.parts.whenAllLoaded ["meta-tools"], ->
      return if asker.destroyed
      InspectorBrowserWdgt.findInCode text, asker
      return
    return

  # A ROW OF THE MENU A FIND IN CODE OPENS, CHOSEN (InspectorBrowserWdgt.findInCode, where several classes
  # declare the name): slot 2 is the menu's subject, the text the find was asked from, and slot 3 the
  # row's words ("Point.add"), found again through the same find (findInCode), so the row is honoured as
  # the code stands at the press. Slot 1, the row, carries nothing I need.
  findInCodeChosen: (ignored, asker, words) ->
    @findInCode words, asker


  binIconAndText: ->
    binOpener = new BinOpenerWdgt
    # the creator ARMS the opener's corner knob: corner-anchored until the user grabs it
    # (the grab disarms the slot; nothing re-arms it -- the spec-family lifecycle)
    world.add binOpener, layoutSpec: binOpener.cornerSpec

  newScriptWindow: ->
    scriptWdgt = new ScriptWdgt
    world.openFrameWith scriptWdgt, (new Point 460, 400), world.hand.position().subtract(new Point 50, 100)

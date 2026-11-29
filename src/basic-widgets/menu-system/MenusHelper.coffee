# What is left of the menu-action helper after arc 3 split the demo catalogue out into
# DemoMenus: the four actions that SHIP. `binIconAndText` builds the Bin desktop icon
# (WorldWdgt.createDesktop calls it), `popUpDevToolsMenu` is the "Dev" submenu reachable
# from any widget's context menu on the index page, `openCodeBrowser` its "Code browser"
# row's action (and the desktop menu's own "Code browser" row's, in developer mode), and
# `newScriptWindow` opens a script frame. Everything demo-shaped lives in DemoMenus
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
  # artifact ships the part), the door a production desktop has, with no demos part to reach Dev tools.
  #   The THIRD door through which core reaches the lazy `meta-tools` part, under the law of the other
  # two (Widget.spawnInspector, whose comment has it whole, and Widget.createConsole): the part asked
  # for at the PART level (world.parts.isAvailable: a `lean` build ships none, and nothing opens), then
  # awaited, then the reflective layer, since the packages' classes, a class's categories, its members
  # and its comment are read off the class source text the layer ingests; both already-loaded cases
  # synchronous; the tool's classes named under the await, which buildSystem/check-part-edges.js reads
  # as their guard. It acts on no widget, so no subject of it can die during the waits, and the
  # door-callback law (PartsRegistry.whenAllLoaded) has nothing to guard.
  openCodeBrowser: ->
    return unless world.parts.isAvailable "meta-tools"
    world.parts.whenAllLoaded ["meta-tools"], ->
      openTheBrowser = ->
        InspectorBrowserWdgt.openInAWindowOn new PackagesRef()
        return
      if reflectiveLayerIsLoaded() then openTheBrowser() else ensureReflectiveLayerLoaded().then openTheBrowser
    return


  binIconAndText: ->
    binOpener = new BinOpenerWdgt
    # the creator ARMS the opener's corner knob: corner-anchored until the user grabs it
    # (the grab disarms the slot; nothing re-arms it -- the spec-family lifecycle)
    world.add binOpener, layoutSpec: binOpener.cornerSpec

  newScriptWindow: ->
    scriptWdgt = new ScriptWdgt
    world.openFrameWith scriptWdgt, (new Point 460, 400), world.hand.position().subtract(new Point 50, 100)

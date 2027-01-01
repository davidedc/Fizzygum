# The desktop / in-folder icon that opens a windowed app. I hold the app's class NAME, a string, and
# nothing of the app, which need not exist yet: on a press the name is resolved to the part that owns
# it, that part is fetched, compiled and run where it is not in, and only then is the app launched
# (PartsRegistry.launchApp). My caption and my art come from AppCatalog, keyed by the same name.
#
# ⚠⚠ THE NAME IS WHAT LETS AN APP'S SOURCE ARRIVE ON ITS OWN CLICK RATHER THAN WITH ITS
# NEIGHBOURS'. WorldWdgt.createDesktop builds every icon at boot, which makes a launcher look like it
# has to hold its app — an app class inside a lazy part cannot be constructed there. But building the
# ICON does not need the APP: for the desktop's own icons the art is core, and the only thing
# genuinely required at boot is a NAME. So no app needs an eager sliver beside it. The Examples
# folder's five doors take this further: each sits alone in its own one-class part, fetched only by
# the click that wants it — opening the folder fetches just its own art (the lazy examples-icons
# part), never any door's app.
#
# ⚠ A STRING IS ALSO WHAT MAKES THIS SERIALIZE FOR FREE: a saved world carries the icon as a plain
# field, without carrying — or needing — the app.
class AppLauncherWdgt extends DesktopLinkWdgt

  # the class name of the app a press on my tile launches
  appClassName: undefined

  constructor: (@appClassName, title, icon) ->
    super title, icon

  # Build the icon for `appClassName` and put it in `folder`. A class method because installing an
  # in-folder icon is a ritual — build it from the catalog, size it to the standard desktop-icon
  # extent, and add it, where the icon grid places it in its next free slot.
  # ⚠ `iconOverride` has exactly ONE caller in the system and is not a general escape hatch: the
  # Examples folder's C-F door draws art from the LAZY `examples-icons` part, which a CORE file may
  # not name (AppCatalog's header explains why). Everything else takes its icon from the catalog.
  @addToFolder: (folder, appClassName, iconOverride) ->
    launcher = @forAppNamed appClassName, iconOverride
    return unless launcher?
    # in-folder: size, then add — the folder panel's icon grid places it in its next free slot on add
    launcher.setExtent WidgetHolderWithCaptionWdgt.standardDesktopIconExtent()
    folder.contents.contents.add launcher

  # Same, onto the desktop, whose icon grid places it in its next free slot on add (what
  # WindowedApp.createOpener calls). The two arms keep opposite orders (add then size here, size then
  # add above), and either order lands the icon in the same slot at the same extent:
  # which slot is free is a question of the theme's pitch and origin and of where the OTHER icons
  # stand (IconGridPanelWdgt._placeIconInNextFreeSlotNoSettle), never of this icon's own extent,
  # and every holder is born at the standard extent anyway. Answers the launcher (undefined where this artifact
  # can never produce the app).
  @addToDesktop: (appClassName) ->
    launcher = @forAppNamed appClassName
    return unless launcher?
    world.add launcher
    launcher.setExtent WidgetHolderWithCaptionWdgt.standardDesktopIconExtent()
    launcher

  # ⭐ THE ONE PLACE A LAUNCHER IS BUILT, from an app's name and what AppCatalog says of it: one
  # reader of the catalog, so a field written there (`toolTip` is the one that fits in a comment)
  # reaches every launcher. undefined when this artifact can never produce the app — no widget is
  # constructed and no icon appears, rather than one whose click could only reject. ⚠ The availability
  # question comes BEFORE the catalog lookup and before the icon thunk runs, and it is
  # `canEverProvideClass` rather than `if TheApp?`: for a lazy class an existence test reads "not
  # fetched yet" and would drop the icon for ever, when what is being asked at boot is "can this
  # artifact EVER produce it".
  @forAppNamed: (appClassName, iconOverride) ->
    return undefined unless world.parts.canEverProvideClass appClassName
    entry = AppCatalog.get appClassName
    if !entry?
      # a programming error, not a packaging one: the app exists but nothing says what it looks
      # like. Loud, because the boot smoke fails on console errors and will catch it immediately.
      console.error "APP_CATALOG_ENTRY_MISSING: AppCatalog has no entry for '#{appClassName}'"
      return undefined
    icon = if iconOverride? then iconOverride() else AppCatalog.iconOf appClassName
    launcher = new @ appClassName, entry.title, icon
    launcher.toolTipMessage = entry.toolTip  if entry.toolTip?
    launcher

  # what a press on my tile does: launch my app (WidgetHolderWithCaptionWdgt.activated decides tile
  # or plate, and hands a tile press here)
  _activateMyTile: (arg1, arg2, arg3, arg4, arg5, arg6, arg7, doubleClickInvocation, arg9) ->
    if doubleClickInvocation
      return

    # ⚠ The part is looked up FROM THE CLASS NAME rather than named here: a launcher should not have
    # to know how the partition is carved. Opening an app by name is the registry's one public method,
    # the scripting-API call a script makes too, whose refusal (a class this build cannot have, one that
    # is no app: a file can carry either) is said beside the hand, as a gesture says one (Refusal.saidBy).
    Refusal.saidBy @, => world.parts.launchApp @appClassName

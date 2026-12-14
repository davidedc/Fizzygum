# globals -------------------------------------------------
world = undefined

# Paces the FETCHING of the coffeescript sources batches: each waitNextTurn
# parks its resolver here and the world's doOneCycle releases one per frame
# (progressFramePacedActions). Compiling the fetched sources goes through
# window.SourceCompileScheduler instead, drained at END of frame under a time
# budget. An array is overkill -- batches load one at a time -- but harmless.
framePacedPromises = []

srcLoadCompileDebugWrites = false
bootLoadingDebugWrites = false

stillLoadingSources = undefined

noOperation = ->
    undefined

# -------------------------------------------

# IS THIS PART LOADED AT BOOT? The ONE answer to that question, for the whole system: the boot batch
# loader asks it (loading-and-compiling-coffeescript-sources.coffee, deciding which source batches to
# fetch) and so does PartsRegistry (deciding which parts to report as already resident).
#
# A part is here at boot if buildSystem/parts.json says `eager` (the default), OR if this entry page
# overrides every part to eager. The override is a build-time page preset (lib/profile.js's ENTRY_PAGES),
# set by worldWithSystemTestHarness.html and index-sw.html: a part arriving MID-TEST would be
# frame-paced, hence cycle-count-dependent, which is exactly the nondeterminism class
# ../Fizzygum-tests/DETERMINISM.md is about.
#
# ⚠ TWO REASONS IT LIVES HERE, in the boot BUNDLE, rather than next to either caller:
#  1. It was briefly implemented TWICE -- the entry-page override in PartsRegistry only -- so on the
#     harness page the boot loader still skipped the lazy part's batch and every Fizzytiles
#     SystemTest STALLED on an undefined class, while the registry reported the part LOADED. Two
#     places encoding one rule IS the bug. Do not re-split it.
#  2. It must exist before the WORLD does. On a pre-compiled boot,
#     createWorldAndStartStepping() runs as soon as js/pre-compiled.js has loaded -- BEFORE the
#     separately-fetched js/src/loading-and-compiling-coffeescript-sources-min.js. Defining this
#     there made a production tree die at boot with "window.fizzygumPartIsEagerHere is not a
#     function" (caught by fg homepage). The bundle is the entry page's first script, so anything
#     the world's constructor needs belongs in it.
# `window.`-qualified because a src class cannot see a boot-file local.
window.fizzygumPartIsEagerHere = (spec) ->
  spec.eager or window.FIZZYGUM_EAGER_ALL_PARTS is true

# IS THIS NAME A FIZZYGUM CLASS? The ONE answer: the class it names, or undefined. Every site that
# turns a NAME into a class asks it -- a file's record classes, id counters and app keys, a launcher's
# app, PartsRegistry.launch's argument -- because such a name is DATA, and a plain `window[name]` answers it wrongly
# three ways: it finds INHERITED properties (`constructor`, `toString`, `__proto__`), runs the
# browser's ACCESSORS (`location`), and finds every NATIVE global (`Object`, `Array`) -- each of
# which a file record can name, and each of which would pass the snapshot loader's pre-teardown
# refusal and then throw (or build a non-Fizzygum shell) after the desktop is gone. So: an OWN
# property of window, a DATA property (reading the descriptor runs no getter), and a function
# carrying the `instances` Set marker (see allClassFunctions below), which no native global carries,
# and neither does the meta-system's own Class.
window.classNamed = (name) ->
  descriptor = Object.getOwnPropertyDescriptor window, name
  return undefined unless descriptor? and "value" of descriptor
  candidate = descriptor.value
  if typeof candidate is "function" and NativeValueKinds.isSet candidate.instances then candidate else undefined

# THE class enumeration: every class the meta-system defines carries an `instances` Set
# (the marker is IN each class's emitted JS, so it is present on pre-compiled pages too,
# even before the reflective layer arrives -- which is why this lives in the boot bundle,
# present on every page, and not on `Class`). Never enumerate classes by a NAME-SUFFIX
# scan: that misses any class whose name lacks the Wdgt/Widget suffix (measured:
# FrameContentsPlaceholderText, whose id counter the old scans silently skipped).
# Built ON classNamed, so the enumeration and the name lookup cannot disagree about what a
# class is. ⚠ It walks getOwnPropertyNames, never `for own … of window`: a class named like a
# browser built-in (InputEvent) is assigned INTO that built-in's NON-enumerable slot, and an
# enumerable walk skips it.
# Consumers: WorldWdgt.fullDestroyChildren's id-zeroing, Serializer.collectIdCounters,
# WorldInventory's roots.
# The TEXT of anything a throw can carry -- an Error, a string, null and undefined, a Symbol (`"" + it`
# throws), an object with no prototype (no toString: String throws), one whose toString throws -- and its
# stack where it carries one (a string). Every place that writes a thrown value into text (the error log,
# the console line each catch writes, a sheet's error value, the source-edit replay's notes, the
# harness's catches) reads it through these two, so no report of a throw can itself throw: a report that
# throws inside a catch escapes the world's cycle and stops it.
window.textOfThrownValue = (value) ->
  try
    String value
  catch notAString
    try
      Object::toString.call value
    catch notEvenThat
      "(a thrown value that cannot be written as text)"

window.stackOfThrownValue = (value) ->
  try
    stack = value?.stack
  catch unreadable
    return undefined
  if typeof stack is "string" then stack else undefined

# What a one-line REPORT of a throw writes, on every engine: what was thrown, then where. V8's stack opens with the
# thrown value's own text ("TypeError: …" and then the frames), so there it is the stack alone; JavaScriptCore's (the
# webkit legs) is the frames alone, which name no cause, so there it is the text, then the stack; a value carrying no
# stack (a thrown string, null) is its text. Every catch's console line and the harness's report of a start step that
# threw write a throw through it.
window.reportOfThrownValue = (value) ->
  whatThrew = textOfThrownValue value
  whereItThrew = stackOfThrownValue value
  if whereItThrew? and whereItThrew.indexOf(whatThrew) is 0 then whereItThrew
  else whatThrew + (if whereItThrew? then "\n" + whereItThrew else "")

window.allClassFunctions = ->
  result = []
  for name in Object.getOwnPropertyNames window
    klass = classNamed name
    result.push klass if klass?
  result

# IS THIS VALUE A FIZZYGUM CLASS'S OWN PROTOTYPE? classNamed's inverse question for the object a
# class's members live on: it OWNS a `constructor` (an instance owns none), that constructor is the
# class classNamed answers for its name, and the class's prototype is this very object (an own
# `constructor` member added to some other object is no link: cf. InspectorWdgt._classAbove).
# ⚠ Not `instanceof`: a Widget-branch prototype is `instanceof Widget`, so a walker that asks that
# alone reads the prototype as a widget. Consumers: both graph walkers -- a prototype belongs to the
# page, not to the world, so the Serializer names it by its class (WellKnownObjects.classKeyFor) and
# the Duplicator shares it.
window.isAClassPrototype = (value) ->
  return false unless value? and typeof value is "object"
  return false unless Object::hasOwnProperty.call value, "constructor"
  klass = value.constructor
  typeof klass is "function" and classNamed(klass.name) is klass and klass.prototype is value

# The superclass CONSTRUCTOR of a class, or undefined at the top of the chain. `__super__` is
# the parent's PROTOTYPE, whose `.constructor` is the parent (`extend` builds the child
# prototype so that link holds). A root class carries `__super__ = Object.prototype`, whose
# constructor is `Object`, which declares nothing and whose own walk ends immediately. The
# `Object.getPrototypeOf` fallback covers a genuinely ES-class-derived type (nothing in src is
# one, and a foreign one costs only correctness here).
# ⚠ WALK THE `__super__` LINK, NOT `Object.getPrototypeOf`. This tree does not build its classes
# with ES class inheritance: `extend` (below) COPIES the parent's statics onto the child and links
# the two only through `child.__super__ = parent.prototype`, leaving `Object.getPrototypeOf(child)`
# at `Function.prototype` -- so a prototype-chain walk stops at the first class.
window.superclassOf = (ctor) ->
  parentPrototype = ctor.__super__
  if parentPrototype?
    parent = parentPrototype.constructor
    return parent if (typeof parent is "function") and parent isnt ctor
  parent = Object.getPrototypeOf ctor
  return parent if (typeof parent is "function") and parent isnt Function.prototype
  undefined

# THE merge of a class-level LIST declaration up the class chain (`@serializationTransients`, and
# any list declared the same way): the names every class from `klass` up declares as its OWN
# `staticName`, subclass first, each list in its declared order, duplicates dropped. A subclass's
# list ADDS to its ancestors', never shadows them -- which is why each class is read by
# hasOwnProperty and the walk goes on past it: `extend`'s static copy-down gives every subclass
# that declares nothing an own COPY of its parent's list (harmless, the duplicates drop), and one
# that declares its own REPLACES that copy, so stopping at the first class found would lose every
# ancestor's names, silently. (The serialization rig's transients.inheritedMergedNotReplaced
# pins that for the transients.)
window.classStaticListMergedUpTheChain = (klass, staticName) ->
  merged = []
  ctor = klass
  seen = new Set
  while ctor? and not seen.has ctor
    seen.add ctor
    if Object::hasOwnProperty.call ctor, staticName
      for name in (ctor[staticName] ? []) when name not in merged
        merged.push name
    ctor = superclassOf ctor
  merged

# IS A SYSTEM TEST PLAYING? The one question the determinism contract keeps asking
# (Fizzygum-tests/DETERMINISM.md): while one plays, time follows the event stream. A page-level
# question, asked of no world, because the harness's automator outlives every world the page builds
# and a widget may ask while none stands yet; read at call time, never cached. Without the harness
# part there is no Automator, and the answer is false. What a playing test needs held still asks
# this question: the clock and the plots pinned, the blinker held visible, a tooltip shown at once,
# the momentum glide and the between-events clock checks suppressed, and a widget's instance number
# and text extract left out of its label.
# `window.`-qualified because a src class cannot see a boot-file local.
window.aTestIsPlaying = ->
  Automator? and Automator.state == Automator.PLAYING

# THE STRING HASH, `hashOfString text`. A boot function, never a member of Object.prototype: a member
# there is an enumerable key of every object on the page, which every `for … of` without `own` (a
# JavaScript `for … in`) meets.
# It makes a widget's own-code key suffix, scatters a panel's widgets pseudo-randomly, tells a text
# whether it was edited since its reference text, and gives the harness a reference record's
# `hashOfSystemInfo` and a name-only failure record's `hashOfData` (HashCalculator.calculateHash
# delegates here, so this is the single implementation of the string hash). None of them is on a
# paint or layout path, so nothing memoizes it; the text caches key on the texts themselves.
# adapted from http://werxltd.com/wp/2010/05/13/javascript-implementation-of-javas-string-hashcode-method/
#
# TODO you can optimise for particular types of data, e.g. canvas image data, boolean arrays etc.
# ...see how Java does it for arrays at
# https://github.com/openjdk-mirror/jdk7u-jdk/blob/master/src/share/classes/java/util/Arrays.java#L2893
window.hashOfString = (text) ->
  stringToBeHashed = text.toString()
  len = stringToBeHashed.length
  return 0|0  if len is 0
  hash = 0|0
  for i in [0...len]
    char = stringToBeHashed.charCodeAt i
    hash = ((hash << 5) - hash) + char
    hash |= 0 # Convert to 32bit integer
  hash = hash|0
  hash

# Helper function to use Promise style
# instead of callback style when loading a JS
loadJSFilePromise = (fileName) ->
  return new Promise (resolve, reject) ->
    # try to load the file 3 times, then give up and reject the promise
    # load by creating a script tag and appending it to the head
    numberOfAttemptsRemaining = 3
    tryToLoadFile = ->
      numberOfAttemptsRemaining--
      if numberOfAttemptsRemaining < 0
        if bootLoadingDebugWrites then console.log "Could not load file #{fileName}, bailing out"
        reject "Could not load file #{fileName}, bailing out"
      else
        script = document.createElement 'script'
        script.src = fileName
        script.async = true # should be the default
        script.type = "text/javascript"
        script.onload = ->
          if bootLoadingDebugWrites then console.log "loaded file #{fileName}"
          resolve script
        script.onerror = ->
          if bootLoadingDebugWrites then console.log "Could not load file #{fileName}, retrying"
          tryToLoadFile()
        document.head.appendChild script
    tryToLoadFile()


# THE META-SYSTEM'S OWN SOURCE: the only source boot fetches on its own and compiles by hand, because
# every other source needs `Class` to exist before it can be ingested. dependencies-finding leaves it
# out of the load order and the compile job skips it, both by reading this list. Boot fetches
# js/coffeescript-sources/<name>-source.js for each name here, and build.js writes that file only for
# a source it holds under that name, so a stale name fails the fetch and every page's boot.
META_SYSTEM_SOURCES = ["Class"]


# there are two main ways of booting the world:
# 1. without pre-compiled files. In this case the
#    boot needs to load all the sources, compile
#    them and build all the classes.
#    The classes need to be appropriately chained
#    into a class hierarchy.
#    Only after all that the world will be able to
#    start.
# 2. with pre-compiled files. In this case there
#    is a JS file that contains all the compiled
#    JS versions of all the classes, plus
#    all the code to build the class hierarchy.
#    So, no compilation of sources is needed for the
#    world to start, so this is much faster. Whether the
#    original coffeescript sources follow it -- so one can
#    view/edit them -- is then the profile's `sources`
#    policy: right away in the background, on first demand,
#    or never (see loadReflectiveLayerPromise below and
#    buildSystem/lib/profile.js's SOURCES_POLICIES).
# THE REFLECTIVE LAYER: the class SOURCE TEXT, plus the meta-system that parses it.
#
# It is what lets the running system show and rewrite its own code -- the inspectors' member maps,
# and a snapshot's class source edits. It is NOT what makes the world go: a pre-compiled world
# is already running before any of this, and (arc 5) a profile with sources: "none" never calls this
# at all and ships none of the files it fetches.
#
# On the COMPILE-AT-BOOT path it is not optional and not "reflective" either -- there the sources ARE
# the world, so the final step compiles and EXECUTES them (justIngestSources = false) and only then
# is there a world to start. Both paths share the same five steps, which is why this is one function:
#   1. the Class source, the one class of the boot a pre-compiled image does not contain (it is
#      compiled here by hand, so nothing accumulated it into it)
#   2. compile + eval it: the meta-system must exist before any batch can be ingested
#   3. dependencies-finding, which computes the load order from the source text
#   4. every eager part's source batches (window.FIZZYGUM_PARTS drives which)
#   5. ingest-only (true) against the already-running classes, or compile-and-execute (false) to
#      CREATE them
# THE META-SYSTEM: steps 1-3 on their own, because a LAZY PART needs exactly them and nothing else.
#
# ⚠⚠ WHY THIS IS SPLIT OUT. Ingesting any source means `new Class` (see
# storeSourceAndPotentiallyCompileItAndExecuteIt), and ordering a batch means findLoadOrder -- and on
# a PRECOMPILED tree neither exists: of the classes the boot defines, Class is the one absent from
# js/pre-compiled.js, and
# findLoadOrder ships in a file nothing has injected yet. A lazy part loading on such a tree therefore
# died with "findLoadOrder is not defined" until this split existed.
# PartsRegistry._loadPartPromise awaits this, and MUST NOT await the whole reflective layer instead:
# step 4 below is every eager batch — core's numbered batches, ≈1.9 MB on production — which would hand back the entire saving
# that made the part lazy. These two files are a small fraction of that.
loadMetaSystemPromise = ->
  Promise.all (loadJSFilePromise "js/coffeescript-sources/#{eachName}-source.js" for eachName in META_SYSTEM_SOURCES)
  .then ->
    if bootLoadingDebugWrites then console.log "---- Class source loaded"
    # the meta-system's source is the only one fetched individually and compiled by hand:
    # everything else needs Class to already exist before it can be ingested.
    for eachName in META_SYSTEM_SOURCES
      eval.call window, compileFGCode SourceVault.get(eachName), true, fromTheBuild: true
    return
  .then ->
    if bootLoadingDebugWrites then console.log "---- compiled the Class source"
    loadJSFilePromise("js/src/dependencies-finding-min.js")

# Memoized like the layer itself: a part load and a later inspector open share ONE fetch of these.
metaSystemLoadPromise = undefined

ensureMetaSystemLoaded = ->
  metaSystemLoadPromise ?= loadMetaSystemPromise()
  metaSystemLoadPromise

# THE REFLECTIVE LAYER's load (steps 1-5 above).
# ⚠ ITS PROMISE COVERS THE LAYER AND NOTHING AFTER IT: a compile-at-boot page builds its world from the
# layer, but the world's start and the post-boot actions are the BOOT's tail, chained after this
# resolves (finishBootAfterTheLayer), so a tail that throws (a malformed ?startupActions=) leaves the
# layer reading as loaded -- every inspector open and every file holding one asks that flag.
loadReflectiveLayerPromise = ->
  ensureMetaSystemLoaded()
  .then ->
    if bootLoadingDebugWrites then console.log "---- dependencies-finding-min loaded"
    loadJSFilesWithCoffeescriptSourcesBatchesPromise()
  .then ->
    if bootLoadingDebugWrites then console.log "---- loaded all batches of coffeescript sources"
    # beside a pre-compiled world, which is already stepping, the sources are only INGESTED (each
    # class's meta-object); where there is no world yet they are compiled and executed, to have
    # something to build it with
    addLogDiv() unless window.preCompiled
    storeSourcesAndPotentiallyCompileThemAndExecuteThem window.preCompiled
  .then ->
    stillLoadingSources = false

# The boot's tail, once the layer it loaded has arrived (the "background" policy, and every
# compile-at-boot page): beside a pre-compiled world only the post-boot actions; on a compile-at-boot
# page the test manifests (the harness's automator reads them as the world is built), the world, then
# the post-boot actions.
finishBootAfterTheLayer = ->
  return runPostBootActions() if window.preCompiled
  if Automator?
    Automator.testsManifest = testsManifest
    Automator.testsAssetsManifest = testsAssetsManifest
  # returns a promise (world creation is deferred under the SWCanvas backend), so the world-dependent
  # code chains after it resolves
  createWorldAndStartStepping().then ->
    runPostBootActions()

# WHO ASKED FOR THE REFLECTIVE LAYER, and has it arrived?
#
# Memoized: whoever asks first starts the load, everyone else joins the same promise, and a build
# that never asks never fetches a byte of it. That is what makes sources: "lazy" possible.
#
# ⚠ `reflectiveLayerIsLoaded` exists so that a caller can keep its fast path SYNCHRONOUS. On every
# build except a lazy one the layer is already here by the time anything asks, and deferring such a
# caller by even a microtask would move its effect a world cycle later -- which the SystemTest suite
# measures, since it drives the world cycle by cycle (../Fizzygum-tests/DETERMINISM.md).
reflectiveLayerLoadPromise = undefined
reflectiveLayerHasLoaded = false

ensureReflectiveLayerLoaded = ->
  reflectiveLayerLoadPromise ?= loadReflectiveLayerPromise().then -> reflectiveLayerHasLoaded = true
  reflectiveLayerLoadPromise

reflectiveLayerIsLoaded = -> reflectiveLayerHasLoaded

# Can it ever arrive? No, for exactly one policy: "none" ships none of the text.
reflectiveLayerCanLoad = -> BUILDFLAG_SOURCES isnt "none"

# The two things that happen ONCE, after the world is up, no matter where this boot finished: the
# test manifests the Automator reads, and the `?startupActions=` URL parameter. One function, called by
# the boot's two mutually exclusive endings -- finishBootAfterTheLayer where the boot loads the layer,
# and the skip below where it does not ("lazy", "none") -- because a startup action that fired on some
# profiles but not others is exactly the class of bug a per-flavour code path breeds. A layer that lands
# later, for a lazy build's first consumer, runs neither.
runPostBootActions = ->
  if Automator?
    Automator.testsManifest = testsManifest
    Automator.testsAssetsManifest = testsAssetsManifest
  if startupActions = world.getParameterPassedInURL? "startupActions"
    world.nextStartupAction()

boot = ->

  stillLoadingSources = true

  # Four related scaling questions: 1) physical size of a painted pixel (e.g. how
  # big a button needs to be for tapping) 2) the browser's current zoom level
  # 3) how to keep the canvas crisp, not blurry 4) how to size the UI big enough
  # for readability/touch. Answers below.

  # 1) Physical pixel size is NOT knowable via CSS/JS -- different screens (even
  # same-model iPads) report the same devicePixelRatio at different physical
  # densities. The only fallback is an interactive finger-spacing-style prompt.

  # 2) The browser's zoom level can't be read independently either --
  # devicePixelRatio conflates screen pixel density AND page zoom.

  # 3) A non-integer pixel ratio breaks pixel-accurate clipping/pointer-testing:
  # a logical N-unit widget would land on a fractional physical-pixel boundary
  # (e.g. 9 units -> 9.9px), making adjacent widgets bleed together or gaps
  # appear unpredictably; rounding/ceiling individual draws doesn't fix this
  # because the logical<->physical mismatch is systemic, not per-widget.
  # WHAT WE DO: ceil() devicePixelRatio (ceilPixelRatio, below) and paint at
  # that integer ratio -- more physical pixels than strictly needed, but crisp.

  # 4) Keep drawing crisp (answer 3) AND pick logical sizes (button/line
  # thickness) generous enough for touch/readability -- unmeasurable directly,
  # so this needs an interactive size-probe (see answer 1), not a formula.

  # --- rendering backend + pixel ratio --------------------------------------
  #   window.FIZZYGUM_USE_SWCANVAS  routes every canvas made via
  #           HTMLCanvasElement.createOfPhysicalDimensions through SWCanvas
  #           instead of the DOM. It is PRESET by the entry page, never chosen
  #           here — see below.
  #   ?dpr=N  (or window.FIZZYGUM_FORCE_PIXEL_RATIO) forces ceilPixelRatio, so a
  #           HiDPI (e.g. retina, dpr 2) run can be exercised on a standard screen.
  #           This is exact for the SWCanvas backend (display-independent).
  bootQueryParams = undefined
  try
    bootQueryParams = new URLSearchParams window.location.search
  catch err
    bootQueryParams = undefined

  # The rendering backend is a BUILD-TIME property of the entry page: every page
  # buildSystem/build.js emits presets FIZZYGUM_USE_SWCANVAS in an inline script
  # right before its boot bundle, and that bundle carries exactly the engine the
  # preset names (the full SWCanvas engine, or just the 3D core SW3D needs). So
  # a missing preset is not a case to default sensibly for — it means the page
  # is about to drive an engine it did not load. Say so.
  unless window.FIZZYGUM_USE_SWCANVAS?
    console.error "FIZZYGUM_USE_SWCANVAS is not preset: this page was not generated by buildSystem/build.js (see lib/profile.js's ENTRY_PAGES). Assuming the native backend."
    window.FIZZYGUM_USE_SWCANVAS = false

  forcedPixelRatio = undefined
  if window.FIZZYGUM_FORCE_PIXEL_RATIO? and window.FIZZYGUM_FORCE_PIXEL_RATIO > 0
    forcedPixelRatio = window.FIZZYGUM_FORCE_PIXEL_RATIO
  else if bootQueryParams? and bootQueryParams.get("dpr")?
    parsedDpr = parseInt bootQueryParams.get("dpr"), 10
    if parsedDpr > 0 then forcedPixelRatio = parsedDpr

  window.ceilPixelRatio = if forcedPixelRatio? then forcedPixelRatio else Math.ceil window.devicePixelRatio

  # ?speed=normal|fast|fastest — the global macro PLAYBACK SPEED level, parsed here
  # as a plain query param alongside ?sw / ?dpr (NOT via ?startupActions). The macro
  # event generators (MacroToolkit) honour it: a higher level compresses gesture
  # time-spans (→ faster wall-clock) and thins event counts where path-safe. Browser
  # default is "normal" (a watchable run); the headless runner requests "fastest".
  # We only stash the raw string here — MacroToolkit validates it (the class isn't
  # loaded yet) and defaults to "normal" for an absent/invalid value.
  if bootQueryParams? and bootQueryParams.get("speed")?
    window.FIZZYGUM_MACRO_SPEED = bootQueryParams.get("speed")

  # ?pointer=mouse|finger — the run's POINTER KIND, the lever that makes the macro
  # toolkit replay the very same tests as a FINGER instead of a mouse: the intent
  # verbs keep their names and translate in their bodies (a click becomes a tap, a
  # right-click a press-and-hold, a wheel a drag), so no macro source says which
  # device is driving it. Absent ⇒ "mouse", which is every path the suite has always
  # taken. Sibling of ?speed above and parsed the same way — the raw string is
  # stashed here and MacroToolkit validates it (the class isn't loaded yet),
  # falling back to "mouse" for an unknown value.
  #   The kind is a RUN axis, not a device fact: a finger run's screenshots differ
  # from a mouse run's (no hover highlights, hold menus where right-click menus
  # were), so they match references on their own directory axis.
  window.FIZZYGUM_POINTER_KIND = "mouse"
  if bootQueryParams? and bootQueryParams.get("pointer")?
    window.FIZZYGUM_POINTER_KIND = bootQueryParams.get("pointer")

  # ?drive=events|script — the run's DRIVE MODE, the lever that makes the macro toolkit
  # replay the very same tests by PUBLIC METHOD instead of by gesture: a test's steps and
  # the toolkit's intent verbs carry a script body beside their gesture, and under
  # "script" that body runs. Stashed raw, as ?keys= below is: MacroToolkit.currentDriveMode
  # validates it, "events" for an absent or unknown value — every path the suite has
  # always taken.
  #   Unlike the pointer kind, the mode is held to the SAME reference pictures: a script
  # body must leave the world its gesture leaves (docs/archive/two-mode-tests-plan.md §3.2).
  window.FIZZYGUM_DRIVE_MODE = bootQueryParams?.get "drive"

  # ?keys=mac|pc — the KEYBOARD FAMILY whose conventions a caret follows (CaretWdgt.chordVerbs): line and document
  # ends, word jumps, word and line deletes, select-all, undo and redo, and a PC's AltGr typing; its undo and redo
  # chords are the world's too, while no caret is live (WorldWdgt.focusVerbForKey). Sibling of
  # ?pointer above: the raw string is stashed here, and the person who holds the family reads it
  # (User.keyboardFamilyOfThisPage), falling back to the platform's own for an absent or unknown value. The test
  # harness pins "mac" on every test's world, as it pins the screen's extent.
  window.FIZZYGUM_KEYS = bootQueryParams?.get "keys"

  # A boot switch is OFF when its query parameter says "0", "off" or "false" (absent: on).
  bootSwitchIsOff = (name) ->
    value = bootQueryParams?.get name
    value == "0" or value == "off" or value == "false"

  # ?intro=0|off — suppress the per-test faded TITLE/DESCRIPTION slide the test
  # player shows BEFORE each SystemTest (AutomatorPlayer._setUpIntroSlide). That
  # slide is purely for a HUMAN watching a run; it costs a fixed ~2.5s of real
  # wall-clock per test (a 2s dwell + a 0.5s fade), unaffected by ?speed=, so for
  # a headless/CI sweep it is ~half the total runtime and pure waste. It is
  # orthogonal to ?speed (speed compresses the gestures; this drops the preamble),
  # touches only DOM (not the world cycle, the test's start steps, or the screenshot
  # pixels), so skipping it leaves every test's result byte-identical. Browser
  # default is SHOWN (watchable); the headless runners pass ?intro=0. Absent ⇒ true.
  window.FIZZYGUM_SHOW_TEST_INTRO = not bootSwitchIsOff "intro"

  # ?watcher=0|off — draw nothing for a person WATCHING a test play: the pointer
  # indicator and the two button indicators the harness moves and fades in the page's
  # DOM beside the canvas at every synthetic move, press and release
  # (ActivePointerTestSupport). Like ?intro=0 it touches only the DOM, never the
  # canvas, so every screenshot is unchanged. A move's indicator makes the browser lay
  # the page out again, which on the virtual frame clock (where a page's time is its
  # work) is about a tenth of a dpr-1 test's. Browser default is DRAWN (watchable); the
  # headless runners pass ?watcher=0. Absent ⇒ true.
  window.FIZZYGUM_DRAW_WATCHER_AIDS = not bootSwitchIsOff "watcher"

  # SWCanvas's contexts/elements/gradients are not the native ones, so install
  # Fizzygum's prototype extensions onto them (see SWCanvasElement-extensions).
  if window.FIZZYGUM_USE_SWCANVAS and window.SWCanvas?
    installSWCanvasExtensions()

  # First loaded batch: assumed independently loadable/runnable in any order
  # (only fizzygum-boot.js -- this file -- is already loaded). None of these
  # entries may depend on another entry's code at CLASS-DEFINITION time: static/
  # non-static property initialisers run immediately when the class is defined,
  # so e.g. myCompiledCode: Coffeescript.compile(...) would need CoffeeScript
  # already loaded. Pre-compiled CLASSES, by contrast, load in dependency order,
  # so they CAN initialise properties from other classes (e.g. myCol: Color.create(...)).
  # A single bundled JS file was considered and rejected: pre-createWorldAndStartStepping
  # loading is already just the pre-compiled code + test manifests, everything else
  # loads in the background, so bundling wouldn't clearly help.

  # The case that we want to optimise is the pre-compiled case:
  # the pre-compiled pack should ideally only contain everything
  # that is needed to boot the world.
  # ⚠ Each element carries its own parentheses. Spelled `loadJSFilePromise "a",` with the next element on
  # the next line, the paren-less call takes that element as its SECOND ARGUMENT: one element,
  # `loadJSFilePromise("a", loadJSFilePromise("b"))`, both files fetched and only the first awaited — so the
  # batch below starts before CoffeeScript is in, and a slow page fails with "CoffeeScript is not defined".
  bootLoadPromises = [
    loadJSFilePromise("js/pre-compiled.js")
    # CoffeeScript is in this first batch because the next one compiles with it at once on a page that
    # compiles its sources at boot, and the paint tool needs it on every page
    loadJSFilePromise("js/libs/fizzygum-coffeescript-min.js")
  ]

  # The two test manifests are TEST machinery, so they load only for a
  # tests-carrying build. A ?generatePreCompiled boot needs none of it: it just accumulates
  # window.JSSourcesContainer.content, which an external headless driver reads back out and
  # writes to disk from Node (../Fizzygum-tests/scripts/generate-pre-compiled-headless.js).
  if BUILDFLAG_LOAD_TESTS
    bootLoadPromises.push loadJSFilePromise "js/tests/testsManifest.js"
    bootLoadPromises.push loadJSFilePromise "js/tests/testsAssetsManifest.js"

  # end of first batch
  # -----------------------------------------------------------

  Promise.all bootLoadPromises
  .then ->
    if bootLoadingDebugWrites then console.log "---- testsManifest, testsAssetsManifest, pre-compiled, coffeescript loaded"
    # this is the code path that we want to load/start fast.
    # All other situations (non-precompiled, or loading tests)
    # are not as important, they can take a few second more, we don't
    # care that much.
    if window.preCompiled
      createWorldAndStartStepping()
  .then ->
    # ⚠ These two are NOT part of the reflective layer and load in EVERY artifact.
    # loading-and-compiling-coffeescript-sources defines compileFGCode, which is PRODUCT machinery,
    # not a dev affordance: ScriptWdgt, Widget.evaluateString and the spreadsheet's
    # FormulaCompiler all compile user-written CoffeeScript at runtime (arc 5 PR-D3 -- the compiler
    # ships everywhere for the same reason). A build that dropped this would look fine until someone
    # typed a formula.
    Promise.all [
      loadJSFilePromise("js/src/loading-and-compiling-coffeescript-sources-min.js"),
      loadJSFilePromise("js/src/logging-div-min.js")
    ]
  .then ->
    if bootLoadingDebugWrites then console.log "---- loading-and-compiling-coffeescript-sources-min, logging-div-min loaded"
    # WHEN does the reflective layer load? (lib/profile.js SOURCES_POLICIES)
    #   "none"        never: this artifact ships no class source text at all, so there is nothing to
    #                 fetch, nothing to ingest and no meta-system. The flag has to be answered here
    #                 rather than by an empty parts manifest, because the Class source is fetched BY
    #                 NAME, not through the manifest, and would 404.
    #   "lazy"        not now: the first consumer calls ensureReflectiveLayerLoaded() and waits.
    #                 Today that is opening an inspector or the code browser
    #                 (Widget.spawnInspector, MenusHelper.openCodeBrowser) or restoring a
    #                 file that holds one or carries class-level source edits
    #                 (Deserializer.loadWhatItNeeds, which both file doors ask).
    #   "background"  now, behind the running world -- the historical behaviour.
    #
    # ⚠ `window.preCompiled` is load-bearing in this condition, not defensive. The ONE boot that must
    # run the layer whatever the policy says is the artifact's own pre-compile pass: the driver boots
    # the freshly-built tree at ?generatePreCompiled while js/pre-compiled.js is still the
    # `preCompiled = false` stub, and compiling those sources is how the image gets harvested. Drop
    # this clause and a lean build fails with "pre-compiled generation failed" (measured).
    if window.preCompiled and BUILDFLAG_SOURCES isnt "background"
      # Nothing is loading, so say so -- and do the post-boot work finishBootAfterTheLayer does after
      # a layer the boot loads.
      stillLoadingSources = false
      runPostBootActions()
      return
    ensureReflectiveLayerLoaded().then finishBootAfterTheLayer


# Load the SWCanvas bitmap-font metrics + the positioning bundle for the active
# density BEFORE the world is built. measureText (which drives ALL text layout)
# returns null until the metrics bundle is loaded, so the world can't even boot
# under the SWCanvas backend without this. Glyph atlases are loaded lazily later
# (text shows placeholder boxes until then). Over file:// these load via
# BitmapText's <script> injection.
bootstrapSWCanvasFontsThen = (callback) ->
  # Run the world-start callback exactly once, whether the fonts loaded or not.
  callbackFired = false
  finish = ->
    return if callbackFired
    callbackFired = true
    callback()
  try
    raw = window.SWCanvas.fonts._raw
    bitmapText = raw.BitmapText
    bitmapText.setFontDirectory "font-assets/"
    # SWCanvas is a software renderer, so atlases must be stored as ImageData
    # (raw pixels it can composite), NOT as HTMLImageElements. Over file:// the
    # loader decodes each wrapped-webp <img> to ImageData via a same-origin
    # data: URL (so getImageData is untainted).
    bitmapText.setAtlasFormat? "imageData"
    Promise.all([
      bitmapText.ensureMetricsBundleLoaded()
      bitmapText.ensurePositioningBundleLoaded ceilPixelRatio
    ]).then finish, (err) ->
      # onRejected — do NOT also run finish() on a callback throw (that would
      # double-fire). A genuine load failure still boots the world (text broken).
      console.error "SWCANVAS_FONT_BOOTSTRAP_FAILED: the font bundles did not load (text may be broken):", err
      finish()
  catch err
    console.error "SWCANVAS_FONT_BOOTSTRAP_FAILED: the font bootstrap threw (text may be broken):", err
    finish()

# THE ONE DEFINITION OF "A READY WORLD": what a freshly-constructed WorldWdgt still needs before
# it is the world a page runs on. EVERY world gets exactly this — the one boot builds below, and
# every replacement WorldWdgt.resetWorld constructs — which is the whole reason it is a top-level
# boot function instead of a step inside startWorld. It is `window.`-qualified so a class compiled
# at runtime out of the SourceVault can reach it by bare name (the window.allClassFunctions
# precedent, called from WorldWdgt.fullDestroyChildren).
#
# ⚠⚠ WHAT MUST NOT BE MOVED IN HERE. Everything else in startWorld below is PAGE-scoped: it
# happens once per page, and running it a second time is a real bug rather than a wasted call.
# The two that look harmless are precisely the dangerous ones:
#   - the `*TestSupport.installOnto` block. installOnto copies statics BY VALUE, and two of the
#     ones it carries are page-lifetime audit BASELINES (the teardown-completeness fingerprint and
#     the object-lifetime inventory). Re-copying them re-arms the "this is the first teardown"
#     branch of both always-on gates, so each would re-baseline against a world that has already
#     drifted and then report clean for the rest of the page.
#   - the `animloop` requestAnimationFrame chain. It is a PERMANENT pump; starting a second one
#     leaves the page with two doOneCycle drivers per frame for the rest of the session.
# The SystemTests control panel, `menusHelper`, `demoMenus` and the spinner removal are page
# furniture for the same reason — they are DOM/singleton state that no world owns.
window.finishWorldSetup = (theWorld) ->
  # The constructor declares dev mode OFF; boot turns it ON. So THIS is the value a pristine world
  # has, and the one a reconstructed world is born with — it decides which context menu the world
  # and every widget build, so it has to be settled before anything can ask for a menu.
  theWorld.isDevMode = true
  # The world's two OFF-TREE storage containers (the standing invariant: everything on the shelf is
  # reachable, everything in the bin is lost). They are world-owned widgets that are never tree
  # children, so no generic sweep reaches them: the shared teardown core destroys them BY NAME, and
  # neither of its callers keeps them -- resetWorld's replacement world is given this pair, built
  # here, and loadWorldSnapshot installs the pair its file carries.
  theWorld.binWdgt = new BinWdgt
  theWorld.shelfWdgt = new ShelfWdgt
  # The desktop furniture (wallpaper, clock, the bin icon, ...) belongs to the PRODUCT page only.
  # isIndexPage is false exactly on the test-harness page, which opens on a bare desktop so that
  # each test's own fixture is the only thing on screen.
  theWorld.createDesktop() if theWorld.isIndexPage

installTestSupportMembers = ->
  # TEST-ONLY machinery lives with the harness (../Fizzygum-tests/Automator-and-test-harness-src),
  # not inside the shipped classes, and is grafted onto the core prototypes here. Each *TestSupport
  # class only exists in a build that ships the harness, so the existence checks ARE the mechanism
  # that keeps a product build free of all this -- the same pattern as `Automator?` / `MacroToolkit?`
  # / `SystemTestsControlPanelUpdater?` below. (Before arc 3 these members sat in the core files
  # wrapped in `»>>` region markers and were textually stripped at packaging time.)
  WorldTestSupport.installOnto WorldWdgt  if WorldTestSupport?
  WidgetTestSupport.installOnto Widget  if WidgetTestSupport?
  MenuTestSupport.installOnto MenuWdgt  if MenuTestSupport?
  CommandPanelTestSupport.installOnto CommandPanelWdgt  if CommandPanelTestSupport?
  MenusHelperTestSupport.installOnto MenusHelper  if MenusHelperTestSupport?
  ActivePointerTestSupport.installOnto ActivePointerWdgt  if ActivePointerTestSupport?

createWorldAndStartStepping = ->

  # ALL world-dependent setup lives here, because under the SWCanvas backend the
  # world is created asynchronously (after the font metrics load) — so nothing
  # that touches `world` may run before this.
  startWorld = ->
    # ⚠ This must run BEFORE `new WorldWdgt`: the world's own constructor calls
    # `_sizeCanvasToTestScreenResolution`, which is one of the members installed here.
    installTestSupportMembers()

    # "false" as second parameter below
    #   fits the world in canvas as per dimensions
    #   specified in the canvas element.
    #   I.e. the user is here to record a system test so
    #   don't fill entire page cause there are some
    #   controls on the right side of the canvas.
    # "true" will make the world fill the entire page.
    # Also note that the first thing that this constructor does
    # is to initialise the global "world" variable with... the world.
    new WorldWdgt worldCanvas, !(window.location.href.includes "worldWithSystemTestHarness")

    # ref https://www.google.com/search?q=requestanimationframe
    animloop = ->
      world.doOneCycle()
      window.requestAnimationFrame animloop
    animloop()

    # in case we want to set up the page
    # for the System Tests, then add a panel
    # to the right where helper commands can be
    # clicked.
    if window.location.href.includes "worldWithSystemTestHarness"
      if SystemTestsControlPanelUpdater?
        new SystemTestsControlPanelUpdater

    window.menusHelper = new MenusHelper
    # The demo/parts-bin catalogue. `demos` is a LAZY part, so this line is deliberately BOTH
    # things at once and the guard is load-bearing in two different ways:
    #   - on a page that forces every part eager (the harness, index-sw.html) the class is here at
    #     boot, so `demoMenus` is built exactly when it always was and every test sees the world it
    #     always saw;
    #   - on index.html the class is absent, this is a no-op, and the singleton is instead built on
    #     first use by the doors that await the part (WorldWdgt.popUpDemoTestMenu,
    #     WorldWdgt.createDemoAnalogClock), which build it under their whenAllLoaded.
    # A build that does not ship `demos` at all simply never gets one, as before.
    window.demoMenus = new DemoMenus  if DemoMenus?
    world.removeSpinnerAndFakeDesktop()

    # ...and everything above this line is PAGE setup, done exactly once. The WORLD half — the
    # part every world needs, including each one WorldWdgt.resetWorld constructs — is the shared
    # finishWorldSetup above, so boot and a reset cannot disagree about what a ready world is.
    finishWorldSetup world

  # Under the SWCanvas backend, font metrics must be loaded before the world is
  # built (see bootstrapSWCanvasFontsThen), so world creation is deferred. Return
  # a promise so the boot chain waits for `world` to exist before using it.
  if window.FIZZYGUM_USE_SWCANVAS and window.SWCanvas?
    new Promise (resolve) ->
      bootstrapSWCanvasFontsThen ->
        startWorld()
        resolve()
  else
    startWorld()
    Promise.resolve()

# This is a classic extension mechanism in JS,
# also used by the CoffeeScript versions 1.x.
# Nominally CoffeeScript v2 (which we use) just uses the ES6
# native implementation, however we scrap what CoffeeScript v2
# does and we use this (a more "manual" way)
extend = (child, parent) ->
  # starting situation: both child and parent are classes
  # i.e. constructors with their own prototype. Those prototypes
  # have .constructor and _proto_ that points to their
  # respective class.

  # what we want to do is to create a new prototype for the child,
  # where its constructor still points to child, however its
  # _proto_ points to the parent prototype, so there is the
  # inheritance chain that we want.

  # create a temporary function. we'll use it as
  # a constructor (with new) to construct a new prototype for the
  # child, and then throw it a way
  ctor = ->
    # the prototype associated with this constructor
    # will have its .constructor that
    # will point to child (instead of pointing at this very
    # constructor function)
    @constructor = child
    return

  # copy over static fields/methods from parent to child
  for own key of parent
    child[key] = parent[key]

  # by doing this, anything created with new ctor
  # will have the _proto_ pointing to parent.prototype
  # which is indeed what we want for the new child
  # prototype we are going to create via the temp constructor
  ctor.prototype = parent.prototype

  # invoke the temp constructor so it creates a new object
  # where its .constructor will point to child, and its _proto_
  # will point to the parent prototype.
  # For this object will be the new child.prototype,
  # just make child.prototype to actually point to it
  child.prototype = new ctor

  # just a service field to be able to use super
  child.__super__ = parent.prototype

  return child

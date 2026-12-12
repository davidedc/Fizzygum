# SourceVault — the ONE registry of every class source text the system knows, keyed by
# class name, each tagged with the PART it belongs to.
#
# WHY IT EXISTS. Fizzygum ships its ~500 classes as TEXT and compiles them in the browser (there
# is no module system; see the repo CLAUDE.md). Until arc 4 each source arrived as its own window
# global -- `window.Widget_coffeSource = "…"` -- and the only way to ask "what sources do we have?"
# was to scan `Object.keys(window)` for names ending in `_coffeSource`. That worked while the
# answer was always "all of them", but it cannot express the question a part system asks: *which*
# sources belong to *which* slice, so that a slice can be loaded on demand. A registry can. It
# also stops leaking ~500 names into the global namespace.
#
# WHY A PLAIN OBJECT AND NOT A CLASS. The `Class` meta-system is itself compiled FROM a source
# held here (globalFunctions loads the Class source through this vault), so a
# SourceVault that were a Class-system class would be a chicken-and-egg. It is a boot-level plain
# object, compiled into the boot bundle — core's first piece (buildSystem/parts.json) — and it must be
# defined before any batch runs: every generated `sources_batch_*.js` file is a sequence of
# `SourceVault.store(…)` calls, and the bundle is the entry page's first script.
#
# THE TEXT ARRIVES AS IT IS. buildSystem/build.js (`STRING_BLOCK`) writes each argument of a
# `store` call with JSON.stringify, and a JSON string is a JavaScript string literal for any text,
# so `store` receives a source exactly as its file holds it and keeps it as given.
#
# ⚠ Every lookup and enumeration here goes through the Map. Do NOT convert it to a plain object:
# keyed by name, a plain object answers a name like `constructor` or `toString` from
# Object.prototype.
#
# MY METHODS GROW WITH THEIR CONSUMERS, and only with them: a member here has a caller, or the dead-method
# build gate rejects it. `namesForPart` is here because PartsRegistry walks a part's sources to ingest
# them, and a package of the code browser names its classes from it (PackageRef.namesOfMyClasses, which
# the Classes list and the browser's find read).
# `partOf` answers the part the text I hold under a class's name is tagged with, for the code
# browser's Subclasses list, whose Add puts a subclass in its superclass's package (ObjectListWdgt).
# Neither answers what a part system asks BEFORE a lazy part loads -- which part provides a class --
# since I know no source I have not been given yet: that class->part map is build manifest data
# (window.FIZZYGUM_PARTS, which PartsRegistry reads), and a text's `part` tag is the part it arrived
# in, or, for a text made here, its package. A `forgetPart` for a part hot-reload is absent: nothing
# asks.
#
# A TEXT MADE HERE. A class a person adds at run time (Class.makeAtRunTime) is made from a
# one-line text the page writes, its defining text, stored here as a batch stores a class's, in
# the part of its package, and MARKED as made here (storeMadeHere): what tells it from a text the
# build ships (isMadeHere), and the only kind of entry that is ever forgotten (forgetMadeHere). To
# whatever reads a class's text at boot (Class.bootRecord), it is that class's: the class as it was
# made, with no member.
window.SourceVault =

  # name -> {text, part}, with `madeHere: true` on a text made here (storeMadeHere)
  _entries: new Map

  # Called once per class by the generated sources_batch_*.js files (and Class-source.js), with
  # the class's source text as its file holds it.
  store: (name, text, part) ->
    @_entries.set name, {text: text, part: part}
    return

  # The defining text of a class made at run time, stored under its name in the part of its
  # package, MARKED as made here (Class.makeAtRunTime, which has made sure the vault holds nothing
  # under that name).
  storeMadeHere: (name, text, part) ->
    @_entries.set name, {text: text, part: part, madeHere: true}
    return

  # Is the text I hold under `name` one made here (storeMadeHere) -- the defining text of a class
  # made at run time? False for a text the build gave and for a name I hold nothing under. What a
  # world load keeps or forgets a class by (SourceEditsRegistry: a class made here stands after it
  # only where the loaded world defines it), and what the make's forgetter forgets
  # (Class.forgetMadeAtRunTime).
  isMadeHere: (name) ->
    @_entries.get(name)?.madeHere is true

  # The text made here under `name` forgotten, its entry with it (Class.forgetMadeAtRunTime). An
  # entry the build gave, and a name the vault holds nothing under, are left as they are.
  forgetMadeHere: (name) ->
    @_entries.delete name  if @isMadeHere name
    return

  # The source text for a class name, or undefined if we hold no such source.
  get: (name) ->
    @_entries.get(name)?.text

  # The part the text I hold under `name` is tagged with -- the part it arrived in, or, for a text made
  # here, its package -- or undefined where I hold none (a class the meta-system's constructor alone
  # made, a test's). The package a subclass added under that class stands in (ObjectListWdgt, a
  # Subclasses list's Add).
  partOf: (name) ->
    @_entries.get(name)?.part

  # Every name we hold, in insertion order (which is the build's emission order -- NOT a load
  # order; dependencies-finding derives that separately).
  names: ->
    Array.from @_entries.keys()

  # The names belonging to one part -- what loading a part walks (PartsRegistry), and what a package
  # names its classes from (PackageRef.namesOfMyClasses).
  namesForPart: (part) ->
    found = []
    @_entries.forEach (entry, name) ->
      found.push name if entry.part == part
    found

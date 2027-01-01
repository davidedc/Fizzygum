# Formula — a text of CoffeeScript COMPILED ONCE into the function it means, together with the names it
# reads from outside itself (spec docs/specs/dataflow-engine-spec.md §9.2: "everything is CoffeeScript";
# a recompute never compiles).
#
# WHO HOLDS ONE: whatever computes a value from a text a person types. A sheet's cell (SheetCellRecord)
# holds the formula of its source and a calculating node (CalculatingPatchNodeWdgt) the formula of its
# formula box; each is the dataflow NODE the engine recomputes, and I am what it computes WITH. I name
# neither: a holder states its own names by a pattern and says what each is worth.
#
# THE NAMES A FORMULA READS become the PARAMETERS of its function, found by ONE scan of the source
# (comments and string literals stripped from a scan copy), in this order:
#   - its holder's own names, the CLIENT names, which the holder states as a pattern (a cell: the
#     addresses of cells, `A1`; a calculating node: its inputs, `in1`) and resolves as I compute
#     (valueFor's `clientValueOf`). What edge a client name needs is the holder's business: a cell
#     declares one from the cell it names, and a node's inputs come by its wires and need none;
#   - the FormulaHelpers names (`mix`), each bound to the helper itself;
#   - the time names `seconds` and `frame` (TIME_SOURCES), each bound to its source's value as I
#     compute, and each an edge from that source into the holder's node (declareTimeEdgesInto), so the
#     holder is recomputed at each tick.
# The wrapper is `"(boundNames) ->\n  <indented source>"`, compiled by compileFGCode (bare) and
# evaluated to the function. It is a THIN arrow: `@` inside a formula is whatever the holder computes
# me against (valueFor's `scope`: a cell's sheet, a calculating node itself), with full access to the world and no sandbox
# (spec §9.2).
#
# AN ERROR IS A VALUE (spec §9.6, FormulaError). A text that does not compile makes a formula that
# holds the reason (`error`, a "SYNTAX" FormulaError) and no function; computing it answers that error.
# A name whose value is an error makes the formula answer that SAME error without running. A formula
# that THROWS as it runs is the engine's to catch (DataflowEngine._processNode), and its holder's to
# turn into an "ERR" value (dataflowNoteError).
#
# IMMUTABLE: made by `new Formula source, clientNameScan` and never changed; a holder whose text changes
# makes a new one. A holder leaves me out of what it saves and copies (I hold a function, which no save
# carries) and compiles me again from its text.

class Formula

  # immutable, so a deep copy that does meet me keeps the reference (as it does for a FormulaError)
  keptByReferenceOnDeepCopy: true

  # The reserved time names (spec §6) -> the world time source each binds, asked of the engine. ONE
  # table for its three readers (the scan, the value, the edge), so a name cannot be scanned and then
  # resolve to nothing.
  @TIME_SOURCES: {seconds: ((engine) -> engine.secondsSource()), frame: ((engine) -> engine.frameSource())}

  # the time source `name` binds (an own key of @TIME_SOURCES), from `engine`, or undefined
  @timeSourceFor: (name, engine) ->
    return undefined unless engine? and Object::hasOwnProperty.call Formula.TIME_SOURCES, name
    Formula.TIME_SOURCES[name] engine

  # Strip CoffeeScript comments and string literals to a SCAN COPY (whitespace-preserving-ish),
  # so a name-shaped substring inside a comment or string is NOT mistaken for a name
  # (e.g. `"see A1"` must not bind A1). Heuristic but sound for the short formulas a holder has:
  # block comments and triple-quoted strings first, then single/double strings, then line
  # comments (by which point any `#` that lived inside a string is already gone).
  @stripCommentsAndStrings: (src) ->
    s = src
    s = s.replace /###[\s\S]*?###/g, " "        # block comments
    s = s.replace /"""[\s\S]*?"""/g, ' "" '     # triple-double strings
    s = s.replace /'''[\s\S]*?'''/g, " '' "     # triple-single strings
    s = s.replace /"(?:[^"\\]|\\.)*"/g, ' "" '  # double-quoted strings
    s = s.replace /'(?:[^'\\]|\\.)*'/g, " '' "  # single-quoted strings
    s = s.replace /#.*$/gm, " "                 # line comments
    s

  # Does `name` stand in `scanCopy` as a bare identifier? Boundary-guarded: `(?<![\w$.])` excludes a
  # property access and `(?![\w$])` a longer identifier, so `secondsElapsed`, `frameRate` and
  # `foo.frame` do not name `seconds` or `frame`.
  @_standsIn: (name, scanCopy) ->
    (new RegExp "(?<![\\w$.])" + name + "(?![\\w$])").test scanCopy

  # The function `wrapperSource` means. The evaluation stands in a method of its own so that a formula
  # sees no local of whoever compiles it: the names it can read are its parameters and the globals.
  @_functionOf: (wrapperSource) ->
    eval compileFGCode wrapperSource, true

  # `clientNameScan` is a GLOBAL regex matching each of the holder's own names where it stands as a
  # bare identifier (SheetModel.cellRefScan).
  constructor: (@source, clientNameScan) ->
    # the holder's own names I read, in order of first appearance, each once
    @clientNames = []
    # every name bound as a parameter of my function, in the order of the parameters: the client names,
    # then the helpers, then the time names
    @boundNames = []
    # my function, or undefined when my text is blank or does not compile
    @compiledFn = undefined
    # why my text does not compile (a "SYNTAX" FormulaError), or undefined
    @error = undefined
    @_compile clientNameScan  unless @isBlank()

  # a formula of no text holds nothing: it computes to undefined and reads no name
  isBlank: ->
    not @source? or @source.trim() is ""

  _compile: (clientNameScan) ->
    scanCopy = Formula.stripCommentsAndStrings @source
    clientNames = Array.from new Set (scanCopy.match(clientNameScan) ? [])
    boundNames = clientNames.slice()
    # each own enumerable property of FormulaHelpers is a helper's name
    for own helperName of FormulaHelpers
      boundNames.push helperName  if Formula._standsIn helperName, scanCopy
    for own timeName of Formula.TIME_SOURCES
      boundNames.push timeName  if Formula._standsIn timeName, scanCopy
    indented = (("  " + line) for line in @source.split("\n")).join "\n"
    try
      @compiledFn = Formula._functionOf "(" + boundNames.join(", ") + ") ->\n" + indented
    catch error
      # compileFGCode marks every failure (isCompileError) and carries the compiler's own -- or the
      # engine's, when the JavaScript does not parse -- as its cause: that IS the SYNTAX path, and the
      # cause's message is what the holder says (a sheet's formula bar shows it on one line; the
      # wrapper is no text the person wrote)
      @error = new FormulaError "SYNTAX", (error?.cause?.message ? error?.message ? textOfThrownValue error)
      return
    @clientNames = clientNames
    @boundNames = boundNames
    return

  # WHAT I COMPUTE, with `@` inside me bound to `scope` and each client name resolved by
  # `clientValueOf name`. Without a function I answer my error (undefined for a blank text). ERROR-AS-VALUE
  # PROPAGATION (spec §9.6): if any name's value is a FormulaError I answer that SAME error, before
  # running (never compute on a poisoned input). A throw of my function is not caught here: the engine
  # catches it around the holder's recompute.
  valueFor: (scope, clientValueOf) ->
    return @error  unless @compiledFn?
    boundValues = @boundNames.map (name) => @_valueOfBoundName name, clientValueOf
    for v in boundValues
      return v  if v instanceof FormulaError
    @compiledFn.apply scope, boundValues

  # The value passed into my function for one of its parameters.
  _valueOfBoundName: (name, clientValueOf) ->
    # one of the holder's own names -> what the holder says it is worth now
    return clientValueOf name  if name in @clientNames
    # a FormulaHelpers name -> the helper function itself (spec §9.5)
    return FormulaHelpers[name]  if Object::hasOwnProperty.call FormulaHelpers, name
    # a time name (spec §6) -> the source's current pulled value (a NUMBER: epoch seconds / the frame
    # counter). A formula NEVER reads the wall clock: all time enters through the source, pulled here
    # from the one timestamp of the cycle.
    Formula.timeSourceFor(name, world?.dataflow)?.dataflowValue()

  # DECLARE MY TIME EDGES INTO `node`, my holder's dataflow node (spec §6): each time name I read is an
  # edge from its world time source into the node, so the source's tick, per second or per frame, marks
  # the node to recompute. No cycle check: a source has no inputs, so it can never close a loop. The
  # engine's addEdge counts the source's subscribers, which is what registers it in the stepping loop at
  # its first one. A source already subscribed to by `node` is left alone, so the declaration can be
  # made again. Dropping the edges of the formula `node` held before is the holder's, at its commit
  # (DataflowEngine.removeReferenceEdgesInto).
  declareTimeEdgesInto: (node, engine) ->
    for own timeName of Formula.TIME_SOURCES when timeName in @boundNames
      source = Formula.timeSourceFor timeName, engine
      engine.addEdge source, node  unless engine.hasEdge source, node
    return

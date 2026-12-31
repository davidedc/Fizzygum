class FanoutPinWdgt extends Widget

  inputValue: undefined

  # I forward whatever I was handed, so I can drive a target pin of ANY kind -- my target-property
  # menu offers all of them, and my set-target tooltip names no kind. Both read this one field.
  producesPinKind: "any"

  # no colour of my own until one is set on me (setColor, a wire into my color pin): until then my
  # badge is in the theme's icon ink, read as it paints (FanoutPinAppearance)
  color: undefined

  constructor: ->
    super()
    @appearance = new FanoutPinAppearance @

  # Role query (replaces `x instanceof FanoutPinWdgt` filters): "am I a patch-graph connection pin?" --
  # a structural sub-part of a Fanout, not a standalone targetable widget. Used to exclude pins from the
  # target-chooser menu (Wiring.openTargetSelector) and to route fanout input to pin children (FanoutWdgt).
  # True here only; dispatched via ?() so nothing lands on Widget. (type-test-elimination campaign)
  isConnectionPin: ->
    true

  setInput: (newvalue, ignored) ->
    @inputValue = newvalue
    @wiring().fire()

  pins: -> super().concat [ new PinSpec "bang!", "any", set: "bang" ]


  # the bang makes the node fire the current output value
  bang: (newvalue) ->
    # a bang is a FORCE-fire (spec §8): mark stale+forced so it propagates despite the equal-value cutoff.
    world.dataflow.markStale @, true
    return


  # 6b node protocol: a pin's fired value is @inputValue (not the Widget.exportedValue chrome text).
  dataflowValue: -> @inputValue

  # my wires' rows close my menu (Wiring.addMenuEntriesTo)
  addWidgetSpecificMenuEntries: (widgetOpeningThePopUp, menu) ->
    super
    @wiring().addMenuEntriesTo menu

  # What I offer a wire just made (Wiring.wireTo asks): my fanout fans its value again, which reaches
  # the new wire through me.
  reactToTargetConnection: ->
    @parent.updateTarget()

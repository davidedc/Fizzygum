class ExternalLinkButtonWdgt extends IconWdgt

  createAppearance: -> new ExternalLinkIconAppearance @

  activated: ->
    # ask my containing link to open its URL (instead of `@parent instanceof SimpleLinkWdgt`
    # plus reaching into @parent.outputTextArea; type-test-elimination campaign)
    @parent?.openExternalURL?()

  hoverEntered: ->
    world.worldCanvas.style.cursor = 'pointer'

  hoverExited: ->
    world.worldCanvas.style.cursor = ''

  # A CONTROL'S BOX IS ITS TARGET (ruling G3): I am an icon by class and a button by role, so no
  # part of my box is loose, whatever my picture leaves empty.
  yieldsPointerAt: (aPoint) -> false

class ExternalLinkButtonWdgt extends IconWdgt

  createAppearance: -> new ExternalLinkIconAppearance @

  activated: ->
    # ask my containing link to open its URL (instead of `@parent instanceof SimpleLinkWdgt`
    # plus reaching into @parent.outputTextArea; type-test-elimination campaign)
    @parent?.openExternalURL?()

  # THE CURSOR THE POINTER WEARS ON ME: the hand a page shows over a link, since my press leaves
  # the world for my link's page. The hand asks me as it answers the page's cursor
  # (ActivePointerWdgt.reconcilePageCursor).
  pointerCursor: -> 'pointer'

  # A CONTROL'S BOX IS ITS TARGET (ruling G3): I am an icon by class and a button by role, so no
  # part of my box is loose, whatever my picture leaves empty.
  yieldsPointerAt: (aPoint) -> false

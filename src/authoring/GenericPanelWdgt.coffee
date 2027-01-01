# The GENERIC-PANEL framed citizen AND the container-citizen family BASE
# (Frame-model plan §5.B): a stretchable panel IS its window. One of the Makers'
# documents (MakerDocumentWdgt, which owns the title, the save-or-destroy close
# and the payload rebuild every such document shares): this class builds the
# family's shared naked payload -- a StretchableWidgetContainerWdgt -- and states
# what counts as the user having changed it. SlideWdgt / DashboardWdgt /
# PatchProgrammingWdgt / DrawingWdgt are thin subclasses (kind name + icon +
# toolbar variant, and DrawingWdgt its own payload) -- the same two-role shape the
# retired StretchableEditableWdgt family had, minus the editor middle layer,
# whose coordination relays dissolved into the frame<->payload protocols (§5.B
# B-iii): the CONTAINER owns the edit mode + ratio behaviour, the frame does
# the chrome.

class GenericPanelWdgt extends MakerDocumentWdgt

  #: initialization

  # the family's payload hook (the DocumentWdgt shape): the ctor AND the reset
  # build through it (MakerDocumentWdgt), so a subclass with a richer apparatus
  # (DrawingWdgt's pane over a page and its canvas) overrides ONE method.
  _makeStartingPayload: ->
    new StretchableWidgetContainerWdgt

  #: printing

  # ⚠ Do NOT delete this as "the same as the derivation". It IS what Widget's derivation would
  # produce, but I extend FrameWdgt -- so without it the chain answers FrameWdgt's "window", not the
  # derivation, and the window's title goes with it (MakerDocumentWdgt titles it with this).
  # (SpreadsheetWdgt sits in the same trap.)
  colloquialName: ->
    "generic panel"

  #: shortcuts

  representativeIcon: ->
    new GenericPanelIconWdgt

  #: accessing

  # MY WORKPIECE (FrameWdgt.workpiece, which a program calls): the panel my container holds, where a program puts and
  # places what the panel shows -- my payload is the container that keeps the panel's ratio
  # (StretchableWidgetContainerWdgt), and a slide, a dashboard and a patch work on their panel alike
  _myWorkpiece: ->
    @contents.contents

  #: testing

  # content dropped in crystallizes the container's ratio -- that IS the
  # "user changed something" signal (byte-what the retired editor checked)
  hasStartingContentBeenChangedByUser: ->
    @contents?.ratio?

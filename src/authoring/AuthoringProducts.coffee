# AuthoringProducts -- the product table of the authoring part: the ten things its toolbars' creators make, the
# twenty pieces of art the Slides and Dashboards toolbars offer (rows with no face: each is its own picture,
# ProductCatalog) and the eight tool windows the Super toolbar's creators open (seven toolbars, each in a window
# of its own, and the text snippets). What a row is, and why this table stands in this part: ProductCatalog, the
# tables' one reader.
#
# A recipe that is more than one expression is a method below, named by the row through the class: inside a row's
# function `@` is the row.

class AuthoringProducts

  # The products, the art, then the tool windows in the Super toolbar's order. ONE LINE PER ROW, no blank line
  # and no comment inside the object (ProductCatalog).
  @rows: ->
    "text box": {face: TextIconAppearance, extent: (new Point 150, 75), make: (-> TextWdgt.textBox "insert text here")}
    "external link": {face: ExternalLinkIconAppearance, extent: (new Point 330, 65), make: (-> new SimpleLinkWdgt)}
    "link to video": {face: VideoPlayIconAppearance, extent: (new Point 330, 65), make: (-> new SimpleVideoLinkWdgt)}
    "slider node": {face: SliderNodeIconAppearance, make: (-> new SliderWdgt 1, 100, 50, 10, {smallestValueIsAtBottomEnd: true})}
    "color palette": {face: ColorPalettePatchProgrammingIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new ColorPaletteWdgt)}
    "grayscale palette": {face: GrayscalePalettePatchProgrammingIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new GrayPaletteWdgt)}
    "calculating node": {face: CalculatingNodeIconAppearance, extent: (new Point 260, 265), make: (-> new FrameWdgt new CalculatingPatchNodeWdgt)}
    "empty window": {face: EmptyWindowIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt())}
    "panel": {face: WindowWithScrollingPanelIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new ViewportWdgt)}
    "elastic panel": {face: ElasticWindowIconAppearance, extent: (new Point 200, 200), make: (-> AuthoringProducts.elasticPanel())}
    "rectangle": {extent: (new Point 200, 130), make: (-> new RectangleWdgt)}
    "map pin": {extent: (new Point 35, 50), make: (-> new MapPinIconWdgt)}
    "speech bubble": {extent: (new Point 130, 100), make: (-> new SpeechBubbleWdgt)}
    "explosion": {extent: (new Point 80, 80), make: (-> new DestroyIconWdgt)}
    "scratch area": {extent: (new Point 80, 80), make: (-> new ScratchAreaIconWdgt)}
    "flora": {extent: (new Point 80, 80), make: (-> new FloraIconWdgt)}
    "scooter": {extent: (new Point 80, 80), make: (-> new ScooterIconWdgt)}
    "heart": {extent: (new Point 80, 80), make: (-> new HeartIconWdgt)}
    "Fizzygum logo": {extent: (new Point 140, 140), make: (-> new FizzygumLogoIconWdgt)}
    "Fizzygum logo with text": {extent: (new Point 140, 140), make: (-> new FizzygumLogoWithTextIconWdgt)}
    "vaporwave background": {extent: (new Point 320, 320), make: (-> new VaporwaveBackgroundIconWdgt)}
    "vaporwave sun": {extent: (new Point 140, 140), make: (-> new VaporwaveSunIconWdgt)}
    "arrow N": {extent: (new Point 80, 80), make: (-> new ArrowNIconWdgt)}
    "arrow S": {extent: (new Point 80, 80), make: (-> new ArrowSIconWdgt)}
    "arrow W": {extent: (new Point 80, 80), make: (-> new ArrowWIconWdgt)}
    "arrow E": {extent: (new Point 80, 80), make: (-> new ArrowEIconWdgt)}
    "arrow NW": {extent: (new Point 80, 80), make: (-> new ArrowNWIconWdgt)}
    "arrow NE": {extent: (new Point 80, 80), make: (-> new ArrowNEIconWdgt)}
    "arrow SW": {extent: (new Point 80, 80), make: (-> new ArrowSWIconWdgt)}
    "arrow SE": {extent: (new Point 80, 80), make: (-> new ArrowSEIconWdgt)}
    "text toolbar": {face: TextToolbarIconAppearance, toolTip: "Text tools", opensOnTheDesktop: true, make: (-> (new TextToolbarWdgt).inAWindowOfMyOwn())}
    "text snippets": {face: TemplatesIconAppearance, toolTip: "Useful text snippets", opensOnTheDesktop: true, faceFillsTheCell: true, make: (-> TemplatesWindowWdgt.create())}
    "slides toolbar": {face: SlidesToolbarIconAppearance, toolTip: "items for slides", opensOnTheDesktop: true, make: (-> (new SlidesToolbarWdgt).inAWindowOfMyOwn())}
    "sheet toolbar": {face: SpreadsheetIconAppearance, toolTip: "Sheet tools", opensOnTheDesktop: true, make: (-> (new SheetToolbarWdgt).inAWindowOfMyOwn())}
    "dashboards toolbar": {face: DashboardsIconAppearance, toolTip: "Dashboard tools", opensOnTheDesktop: true, make: (-> (new DashboardsToolbarWdgt).inAWindowOfMyOwn())}
    "paint toolbar": {face: SprayCanIconAppearance, toolTip: "Paint tools", opensOnTheDesktop: true, make: (-> (new PaintToolbarWdgt).inAWindowOfMyOwn())}
    "patch programming toolbar": {face: PatchProgrammingComponentsIconAppearance, toolTip: "components that can be connected", opensOnTheDesktop: true, make: (-> (new PatchProgrammingToolbarWdgt).inAWindowOfMyOwn())}
    "windows toolbar": {face: WindowsToolbarIconAppearance, toolTip: "many types of\npre-made windows", opensOnTheDesktop: true, make: (-> AuthoringProducts.windowsToolbarWithItsNote())}

  # THE ELASTIC PANEL: the generic panel's own window (GenericPanelWdgt), titled for what its creator calls it
  @elasticPanel: ->
    panel = new GenericPanelWdgt
    panel.setTitleWithoutPrependedContentName "elastic panel"
    panel

  # THE WINDOWS TOOLBAR IN ITS WINDOW, AND ITS NOTE: the first time it is made, the note about the kinds of window
  # opens on the desktop too (InfoDocs: once per world), at a place of its own. The note is opened here, before the
  # toolbar's window is anywhere, so the window, placed after it, stands in front of it.
  @windowsToolbarWithItsNote: ->
    toolWindow = (new WindowsToolbarWdgt).inAWindowOfMyOwn()
    note = InfoDocs.createNextTo "windowsToolbar", toolWindow
    note?._applyMoveTo new Point 300, 200
    toolWindow

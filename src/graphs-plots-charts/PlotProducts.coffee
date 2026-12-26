# PlotProducts -- the product table of the plots part: the four sample plots, each in a window, and the plots
# toolbar in a window of its own. What a row is, and why this table stands in this part: ProductCatalog, the
# tables' one reader.

class PlotProducts

  # ONE LINE PER ROW, no blank line and no comment inside the object (ProductCatalog)
  @rows: ->
    "scatter plot": {face: ScatterPlotIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new PlotWithAxesWdgt new ExampleScatterPlotWdgt)}
    "function plot": {face: FunctionPlotIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new PlotWithAxesWdgt new ExampleFunctionPlotWdgt)}
    "bar plot": {face: BarPlotIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new PlotWithAxesWdgt new ExampleBarPlotWdgt)}
    "3D plot": {face: Plot3DIconAppearance, extent: (new Point 200, 200), make: (-> new FrameWdgt new Example3DPlotWdgt)}
    "plots toolbar": {face: AllPlotsIconAppearance, toolTip: "plots/graphs", opensOnTheDesktop: true, make: (-> (new PlotsToolbarWdgt).inAWindowOfMyOwn())}

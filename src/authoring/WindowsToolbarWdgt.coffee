# The pre-made-windows toolbar (floating home: the window the Super toolbar's "windows toolbar"
# creator opens). Its "panel" is THE window-with-panel product -- ONE, not a crop-vs-scroll fork at
# creation time (scroll-frame role plan P2): its body is a viewport at policy 'auto', which LOOKS like
# a plain cropping panel until content overflows, and whose menu can flip it to 'never' (a permanent
# crop) or back at any time. A separate cropping-panel product would be the same widget minus the
# ability to change your mind. Its "elastic panel" is the generic panel's own window.

class WindowsToolbarWdgt extends ToolbarWdgt

  _toolbarItems: ->
    @_creatorsOf ["empty window", "panel", "elastic panel"]

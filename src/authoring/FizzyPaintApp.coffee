# FizzyPaintApp -- the "Draw" launcher app: opens a fresh ImageWdgt (the framed
# paintable-image citizen, §5.D) + its info widget on each launch. An
# WindowedApp (Phase 6 6c.4); the base owns the
# launcher/opener + launch, and the drawing's one funnel, ImageWdgt.openInWindowAt,
# opens the citizen at its window extent, the citizen being its own window.
class FizzyPaintApp extends WindowedApp

  requiredParts: ["authoring"]

  #: launching

  buildWindow:  -> ImageWdgt.openInWindowAt new Point 174, 114
  windowOpened: (wm) -> InfoDocs.createNextTo @constructor.name, wm

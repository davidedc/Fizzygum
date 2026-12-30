// The screen-docks prototype on the plant rail, for a run of the whole suite: every dock made at a screen edge is
// said aloud (a console.error the runners fail the test on, naming it), so the run counts the tests in which a frame
// a test carries comes to dock at a screen edge. The desktop makes no room here: only a dock, or the wash of an
// offer caught by a screenshot, can move a picture.
window.SCREEN_DOCK_OPTS = { inset: 'theme', room: 'none', offer: 'anywhere', report: true };

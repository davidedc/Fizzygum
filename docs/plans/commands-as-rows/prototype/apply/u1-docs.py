#!/usr/bin/env python3
# u1-docs.py <Fizzygum clone>: unit 1's edits of the living references -- a property tool is a row of a command
# table read by one cell class. Every anchor is asserted before the first write.
import re, sys

W = sys.argv[1]
A = W + '/docs/architecture/'
edits = {}


def section(text, start, end):
    """the span of `text` from the line starting `start` up to (not including) the line starting `end`"""
    i = text.index(start)
    j = text.index(end, i)
    return i, j


def plan(path, fn):
    edits[path] = fn(open(path, encoding='utf-8').read())


def swap(pairs):
    def fn(s):
        for a, b in pairs:
            assert s.count(a) == 1, (a[:90], s.count(a))
            s = s.replace(a, b)
        return s
    return fn


CONTRACT = """### 5.2 The contract (a command's row, read by `CommandButtonWdgt`)

A property tool is no class of its own. WHAT IT IS stands in one ROW of a COMMAND TABLE, keyed by the command's
name, which is also its cell's hover words: `CoreCommands` (core: what a text's style is asked, and the undo pair)
and `AuthoringCommands` (the authoring part: a sheet cell's tools and the snippets window, whose app class core
cannot name). `CommandCatalog` (core) is the one reader of the tables, as `ProductCatalog` is of the product tables
(§6). `CommandButtonWdgt` (authoring) is the one class of every command's cell: it holds its command's name, draws
the face its own table states for that name (`CommandButtonWdgt.faces`: an icon is the authoring part's, so a
core row holds none), finds its subject at each press and asks the catalog. A toolbar lists its commands by name
(`CommandButtonWdgt.cellsFor`, as it lists its creators through `ToolbarWdgt._creatorsOf`).

- **A row states ONE ACT**: `does` (the subject's method, `with` its arguments: an alignment, an undo, a cell's
  fill), `flag` (a field flipped between two values through its setter: bold, italic, the mono font), `steps` (a
  field read, the next value computed, a setter handed it: a font size, a cell's decimals), `choice` (one value of a
  list: the font) or `launches` (an app's class: a command with no subject, the snippets window). Beside the act:
  `lit` (the state a `does` shows: an alignment), `subject` (whose the subject is, where it is not the style the
  focus hands over: `"undoSubject"`, §5.4), `onlyWhile` (a query of the subject that must answer true: `"canUndo"`)
  and `orInAStack` (an alignment's second kind of subject).
- **What a subject must offer** is read off the act (`CommandCatalog.needOf`): the method called, the setter of the
  flag or the choice, the field a step is taken from (`"originallySetFontSize"`, the size it steps from). A sheet's
  cell and a text are told apart by what each offers, never by class.
- **A subject** (`CommandButtonWdgt._subjectNow`): what the funnel hands over (`_handedSubject`), when the command can
  be asked of it (`CommandCatalog.canBeAskedOf`: it offers what the act needs, and answers true to the row's
  `onlyWhile`). An alignment resolves its second kind of subject there too: a stack element's layout spec, whose
  widget its press aligns by the widget's own `alignInStack`.
- **Whether it has something to act on** (`hasSomethingToActOn`): the same answer, asked without pressing.
- **One refusal** (`activated`): ask the command of the subject, or do nothing when there is none. A tap on the cell
  and a toolbar overflow row (`OverflowChevronButtonWdgt.triggerToolFromMenu`) both arrive here. The refusal holds
  wherever the tool stands, in a cell or not: the font tool with nothing selected opens no menu. A refusal the act
  itself meets, thrown by the subject (a sheet's cell asked for decimals past ten, a drawing asked to undo in the
  middle of a stroke), is said in a bubble beside the hand (`Refusal.saidBy`).
- **The program's call** for the act: the setter on the content that the press reaches too, naming the target and
  the result, so there is one path. A text: `setBold`, `setItalic` (the toggle is the row's `flag`, which flips what
  the subject holds now), `setFontName`, `setFontSize`, `alignLeft`/`alignCenter`/`alignRight`, each read back
  (`drawsBold`, `drawsItalic`, `currentFontName`, `currentFontSize`, `currentHorizontalAlignment`); a font no fonts
  menu offers and a size off 4 to 500 refused in words. A sheet's cell: `SimpleSpreadsheetWdgt.setCellStyle address,
  style`, the scripting API's one writer of a cell's format (every style tool's act on a cell, the fill tool's
  colour, the decimals tools' count; a value no cell is set in refused in words, the same words as the text's), read
  back by `cellStyleAt`; the slider tool's act is `enterSource`. A widget standing in a document's column:
  `Widget.alignInStack "LEFT"|"CENTER"|"RIGHT"`, read back by `alignmentInStack`, refused where it stands in no stack.
  The one cell class states them all (its `# scripting API calls:` line, lint §3).
- **The act** (`CommandCatalog.perform`): the row's act done on the subject. A public method, called by a cell's
  press, so at event time and outside any pass: an act that sets a property of the subject calls the subject's own
  public setter, whose settle is the point (a text's settles the text, a `SheetCellStyle`'s its cell through its
  sheet). A `choice` is not done there: the cell opens the values in a menu of its own (§5.3).
- **Whether it is the active tool** (`isActiveTool`, by `CommandCatalog.isOnFor`), for a command that shows a state
  of the text (a `flag`, or a `lit`: bold, italic, the mono font, an alignment): true while its subject has that
  state, so its cell MIRRORS the edited text. One class holds the commands that show a state and those that show
  none, so the cell says which its command is (`showsAState`): a toolbar overflow row ticks for the first kind
  and reserves no tick for the second.
- A command that `launches` has no subject: its cell always has something to act on.

"""


def toolbars(s):
    for a, b in [
        ("| **Property** | the `EditorContentPropertyChangerButtonWdgt` family (Undo and Redo among them) |",
         "| **Property** | a command's cell, `CommandButtonWdgt` (§5.2; Undo and Redo among them) |"),
        ("| while nothing offers its verb (Undo and Redo: while their subject's `canUndo` or `canRedo` answers false, §5.4) |",
         "| while nothing offers what its command needs (Undo and Redo: while their subject's `canUndo` or `canRedo` answers false, §5.4) |"),
        ("(its row says `opensOnTheDesktop`), `TemplatesButtonWdgt` | unaffected",
         "(its row says `opensOnTheDesktop`), the cell of a command that `launches` (the snippets window) | unaffected"),
        ("funnel: the family's `_styleSubject` (which passes `ToolbarWdgt.hostWindowOf @`), `AlignButtonWdgt`'s second\nsubject, `ChangeFontButtonWdgt.currentFontName` (its `_styleSubject()?.fontName`), which its Fonts menu's rows read\nto decide which is ticked,",
         "funnel: a command cell's `_handedSubject` (which passes `ToolbarWdgt.hostWindowOf @`), an alignment's second\nsubject, the font cell's `currentChoice` (the handed subject's `fontName`), which its Fonts menu's rows read\nto decide which is ticked,"),
        ("and the tool's ink (`EditorContentPropertyChangerButtonWdgt._fillForMyState`), so the two cannot disagree.",
         "and the tool's ink (`CommandButtonWdgt._fillForMyState`), so the two cannot disagree."),
        ("`ToolbarWdgt.noteToolStatesChanged`, else by the world: `ChangeFontButtonWdgt._fontsMenuAnnouncer`, decided as the",
         "`ToolbarWdgt.noteToolStatesChanged`, else by the world: `CommandButtonWdgt._choiceMenuAnnouncer`, decided as the"),
        ("- **The cells**: `UndoButtonWdgt` and its subclass `RedoButtonWdgt` (`authoring/`), the first row of a Drawings\n  Maker's toolbox, are property tools: their verb is `undo` or `redo`, and their subject is their window's\n  `undoSubject`, handed over only while its `canUndo` or `canRedo` (the cell's `canReader`) answers true.",
         "- **The cells**: the cells of the `undo` and `redo` commands (`CoreCommands`), the first row of a Drawings\n  Maker's toolbox, are property tools: their act is the subject's `undo` or `redo`, and their subject is their\n  window's `undoSubject` (the rows' `subject`), asked only while its `canUndo` or `canRedo` (the rows' `onlyWhile`)\n  answers true."),
        ("hand (the family's press says a subject's refusal: `EditorContentPropertyChangerButtonWdgt.activated`).",
         "hand (a command cell's press says a subject's refusal: `CommandButtonWdgt.activated`)."),
        ("- **A property tool.** Subclass `EditorContentPropertyChangerButtonWdgt`. Name the `verb`; give\n  `createAppearance` no colour of its own (the ink comes from `_fillForMyState`); set `toolTipMessage`. Override\n  `_actOn` only when the act is more than calling the verb (marking any subject setter call it names), and answer\n  `isActiveTool` only when the tool toggles a state. Never read `world.editorFocusWdgt` directly:",
         "- **A property tool.** No class: write the command's ROW in the command table of the part that can name what the\n  row names (`CoreCommands`, `AuthoringCommands`: its name, which its cell's hover says, and its one act, §5.2),\n  its face in `CommandButtonWdgt.faces` (an icon appearance given no colour of its own: the ink comes from\n  `_fillForMyState`), and its name in the item list of each toolbar that offers it. A subject's method the row\n  names is a public one, marked `# scripting API`, and stated in `CommandButtonWdgt`'s calls line. Never read\n  `world.editorFocusWdgt` directly:"),
    ]:
        assert s.count(a) == 1, (a[:90], s.count(a))
        s = s.replace(a, b)
    i, j = section(s, '### 5.2 The contract (`EditorContentPropertyChangerButtonWdgt`)', '### 5.3 Dimming')
    return s[:i] + CONTRACT + s[j:]


plan(A + 'toolbars.md', toolbars)
plan(A + 'visual-design-system.md', swap([
    ("subject offering its verb is handed over: within its window for a docked bar, anywhere for a floating one, and never by\ncontent in view mode (`EditorContentPropertyChangerButtonWdgt.hasSomethingToActOn`); the paint toolbox's Undo and Redo dim the same\nway, while what an undo acts on has nothing to take back or bring again (`UndoButtonWdgt.canReader`), and the colour band's",
     "subject offering what its command needs is handed over: within its window for a docked bar, anywhere for a floating one, and never by\ncontent in view mode (`CommandButtonWdgt.hasSomethingToActOn`); the paint toolbox's Undo and Redo dim the same\nway, while what an undo acts on has nothing to take back or bring again (their rows' `onlyWhile`, `CoreCommands`), and the colour band's"),
]))
plan(A + 'widget-authoring-guidelines.md', swap([
    ("the two icon-classed controls, `EditorContentPropertyChangerButtonWdgt` and `ExternalLinkButtonWdgt`,",
     "the two icon-classed controls, `CommandButtonWdgt` and `ExternalLinkButtonWdgt`,"),
    ("(`ChangeFontButtonWdgt.currentFontName`, reading `world.editorStyleSubject` within the window its",
     "(the font cell's `CommandButtonWdgt.currentChoice`, reading `world.editorStyleSubject` within the window its"),
]))
for path, text in edits.items():
    open(path, 'w', encoding='utf-8').write(text)
print('docs: %d files written' % len(edits))

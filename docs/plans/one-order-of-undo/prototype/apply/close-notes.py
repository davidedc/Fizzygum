#!/usr/bin/env python3
# close-notes.py <Fizzygum repo> <date YYYY-MM-DD>: unit U4's edits of the notes, in one go and checked before the
# first write:
#   docs/BACKLOG.md   the six open items the run closes leave it (BACKLOG.md holds open items only), this plan's own
#                     section with them; two lines are reworded; the survey's line for its section 1 says what is left;
#                     the plan's residue (its section 11) is filed under a section of its own, at the archive path;
#   the survey        its status header and its section 1 say DONE, at the archive path;
#   this plan         the closed items, VERBATIM, as a `## BACKLOG ledger` section before `## 12. References`.
# Every anchor is an exact string found ONCE. If one is not, nothing is written: read the plan's unit U4, step 4, which
# says each edit in words, and make it by hand.
import sys, os
repo, date = sys.argv[1], sys.argv[2]
assert len(date) == 10 and date[4] == '-' and date[7] == '-', 'the date as YYYY-MM-DD'
B = os.path.join(repo, 'docs', 'BACKLOG.md')
S = os.path.join(repo, 'docs', 'plans', 'unification-survey-plan.md')
P = os.path.join(repo, 'docs', 'plans', 'one-order-of-undo', 'one-order-of-undo-plan.md')
ARCHIVED = 'archive/one-order-of-undo/'
backlog = open(B, encoding='utf8').read().split('\n')
survey = open(S, encoding='utf8').read()
plan = open(P, encoding='utf8').read()

def one_line(start):
    hits = [i for i, l in enumerate(backlog) if l.startswith(start)]
    assert len(hits) == 1, ('BACKLOG.md', len(hits), start)
    return hits[0]

# 1. the items that close, each beside how it closed
CLOSED = [
  ("- [ ] **A text's typing history rides a save and a copy; a drawing's does not**",
   "the owner's ruling 4 (2026-12-29), U1: no keeper's history rides a save or a copy (`SystemTest_macroACopiedOrLoadedTextHasNothingToUndo`)"),
  ("- [ ] **Typing and a surface's steps are two orders**",
   "ruling 1, U2: one order on a page, by each step's stamp (`SystemTest_macroUndoTakesTheNewestStepOnThePage`, its claims 1 to 3)"),
  ("- [ ] **After a panel or a drawing holding steps of its own is dragged, Undo takes back its own newest step**",
   "U2: the keys take the newest step in the reach, whichever keeper is the focus (the same test, its claim 4b, asserted on a panel)"),
  ("- [ ] **After a move between two surfaces, Undo takes back another step**",
   "ruling 3, U3: the move is ONE step kept by both surfaces (`SystemTest_macroACarriedWidgetIsOneStepOfBothItsSurfaces`, its claims 1 to 3)"),
  ("- [ ] **A widget an undo took back, dragged out of the bin by hand, is stuck**",
   "U3: a widget dragged out of the bin is MADE where it lands, a step of that surface (the same test, its claim 5)"),
  ("- [ ] Execute it, U1 to U4: one class keeps a surface's, a drawing's and a text's steps",
   "this run"),
]
ledger = []
gone = []
for start, how in CLOSED:
    i = one_line(start)
    ledger.append('- [x]' + backlog[i][len('- [ ]'):] + '\n  CLOSED ' + date + ': ' + how + '.')
    gone.append(i)

# 2. this plan's own section goes with its one item: its head line and its paragraph, and the blank line before them
head = one_line('### `plans/one-order-of-undo/one-order-of-undo-plan.md`')
assert backlog[head + 1].startswith('AUTHORED 2026-12-29, plan only') and backlog[head + 2].startswith('- [ ] Execute it, U1 to U4') and backlog[head - 1] == '', 'the plan\'s own section is not shaped as filed'
gone += [head - 1, head, head + 1]

# 3. the lines reworded (each: the exact text today, the text after)
REWORDED = [
  ("what §1 left the owner ruled on 2026-12-29 (one order of undo on a page; a carried widget a step of both its surfaces), and it is planned (the section below);",
   "what §1 left the owner ruled on 2026-12-29 (one order of undo on a page; a carried widget a step of both its surfaces), and it is done (`" + ARCHIVED + "`, " + date + ");"),
  ("- [ ] §1, the rest of step 2, and step 3 (Medium each): a move between surfaces as a step, one history class, one order of undo; ruled 2026-12-29, planned (section below); done: step 1 (`archive/undo-of-made-widgets/`), moves on one surface (`archive/undo-of-moves-and-resizes/`), a delete (`archive/keys-to-the-focus/`)",
   "- [ ] ⛔ §1, what is left of step 2 (Small; owner: a container that places its children, a binned widget's wires); done: step 1 (`archive/undo-of-made-widgets/`), moves on one surface (`archive/undo-of-moves-and-resizes/`), a delete (`archive/keys-to-the-focus/`), the rest and step 3 (`" + ARCHIVED + "`)"),
  ("**Only a text and a drawing undo every change made to them** — a slide, a panel and the desktop undo no move to another surface; a sheet's entries and styles,",
   "**Only a text and a drawing undo every change made to them** — a sheet's entries and styles,"),
  ("the world's per-cycle look reads the undo subject's two answers outside any catch,",
   "the world's per-cycle look reads the undo's and the redo's subjects' answers outside any catch,"),
]
text = '\n'.join(l for i, l in enumerate(backlog) if i not in gone)
for old, new in REWORDED:
    assert text.count(old) == 1, ('BACKLOG.md', text.count(old), old[:80])
    text = text.replace(old, new)

# 4. the plan's residue, under a section of its own at the top of the archived plans' sections
RESIDUE_HEAD = "## Residual / parked items (owning doc archived)\n\n"
assert text.count(RESIDUE_HEAD) == 1, 'the residual section\'s head'
RESIDUE = [
  "- [ ] **An undo of a drag to the bin puts the widget back without its wires** — the bin's drop cuts the wires into the widget and out of it before it files it, and the step keeps the widget and its place; it waits on the design \"Move to trash\" waits on (below) — reachable, low.",
  "- [ ] **A widget carried into a document's flow, or dropped into an empty window as its content, is no step** — neither holder keeps a place, so Cmd+Z does not bring it back, and on the page it left takes back what came before; the survey's §1 has the open question of a container that places its children — reachable, low.",
  "- [ ] **After a drag files a widget into a folder, Undo puts it back on its page and the folder keeps its icon of it** — the widget rests on the shelf, so the page keeps the step a Delete makes; the icon is the folder's and no step of the page — reachable, low.",
]
for line in RESIDUE: assert len(line) <= 325, (len(line), line[:60])
section = ("### `" + ARCHIVED + "one-order-of-undo-plan.md` — one order of undo: one history class behind every undo, the keys take the newest step on the page, a carried widget is one step of both its surfaces (✅ CLOSED " + date + ": U1–U4; living truth `architecture/paint.md` §3, `toolbars.md` §5.4, `input-and-gestures.md`; the items below are its §11's)\n"
           + '\n'.join(RESIDUE) + '\n\n')
text = text.replace(RESIDUE_HEAD, RESIDUE_HEAD + section)
for l in text.split('\n'):
    if l.startswith('- [ ] '): assert len(l) <= 325 or l in backlog, ('an open item over 325 characters', len(l), l[:70])

# 5. the survey
SURVEY = [
  ("> what §1 left is ruled and planned; the rest are unruled (STATUS, below).",
   "> what §1 left is done; the rest are unruled (STATUS, below)."),
  ("> what §1 left (a move between surfaces, one history class) the owner ruled on 2026-12-29, and\n> it is PLANNED, not executed: `docs/plans/one-order-of-undo/one-order-of-undo-plan.md`;",
   "> what §1 left (a move between surfaces, one history class) the owner ruled on 2026-12-29, and\n> it is done (" + date + "), by `docs/" + ARCHIVED + "one-order-of-undo-plan.md`;"),
  ("**A move between surfaces and\nstep 3 are RULED and PLANNED, not executed (2026-12-29):**\n`docs/plans/one-order-of-undo/one-order-of-undo-plan.md`, the authority where the two differ",
   "**A move between surfaces and\nstep 3 are DONE (" + date + "), by their own plan,**\n`docs/" + ARCHIVED + "one-order-of-undo-plan.md`, the authority where the two differ"),
]
for old, new in SURVEY:
    assert survey.count(old) == 1, ('the survey', survey.count(old), old[:80])
    survey = survey.replace(old, new)

# 6. this plan's ledger
ANCHOR = "\n## 12. References\n"
LEDGER_HEAD = "## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)"
assert plan.count(ANCHOR) == 1 and plan.count(LEDGER_HEAD + '\n') == 0, 'the plan: one References heading, no ledger yet'
NOTED = ("Noted, not queued (a limit by design, or one nobody reaches through the product):\n\n"
         "- A moved step's redo, dropped on one page by a new step there, can still be taken from the other page's\n"
         "  side: each page is one line of undo and the two are not one line (§11).\n")
plan = plan.replace(ANCHOR, "\n" + LEDGER_HEAD + "\n\n" + '\n'.join(ledger) + "\n\n" + NOTED + "\n---\n" + ANCHOR)

open(B, 'w', encoding='utf8').write(text)
open(S, 'w', encoding='utf8').write(survey)
open(P, 'w', encoding='utf8').write(plan)
print('close-notes: BACKLOG.md (' + str(len(CLOSED)) + ' items out, ' + str(len(REWORDED)) + ' lines reworded, ' + str(len(RESIDUE)) + ' filed), the survey (' + str(len(SURVEY)) + ' edits), the plan\'s ledger (' + str(len(ledger)) + ' items)')

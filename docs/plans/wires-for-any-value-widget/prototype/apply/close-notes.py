#!/usr/bin/env python3
# close-notes.py <Fizzygum repo> <date YYYY-MM-DD>: unit U3's edits of the notes, in one go and checked before the
# first write:
#   docs/BACKLOG.md   the three open items the run closes leave it (BACKLOG.md holds open items only), this plan's own
#                     section with them; two lines are reworded; the plan's residue (its section 11) is filed under a
#                     section of its own, at the archive path;
#   the survey        its status header and its section 13 say DONE, at the archive path;
#   this plan         the closed items, VERBATIM, as a `## BACKLOG ledger` section before `## 12. References`.
# Every anchor is an exact string found ONCE. If one is not, nothing is written: read the plan's unit U3, step 6, which
# says each edit in words, and make it by hand.
import sys, os
repo, date = sys.argv[1], sys.argv[2]
assert len(date) == 10 and date[4] == '-' and date[7] == '-', 'the date as YYYY-MM-DD'
B = os.path.join(repo, 'docs', 'BACKLOG.md')
S = os.path.join(repo, 'docs', 'plans', 'unification-survey-plan.md')
P = os.path.join(repo, 'docs', 'plans', 'wires-for-any-value-widget', 'wires-for-any-value-widget-plan.md')
ARCHIVED = 'archive/wires-for-any-value-widget/'
backlog = open(B, encoding='utf8').read().split('\n')
survey = open(S, encoding='utf8').read()
plan = open(P, encoding='utf8').read()

def one_line(start):
    hits = [i for i, l in enumerate(backlog) if l.startswith(start)]
    assert len(hits) == 1, ('BACKLOG.md', len(hits), start)
    return hits[0]

# 1. the items that close, each beside how it closed
CLOSED = [
  ("- [ ] §13 (Medium): every widget with a value can drive a wire",
   "the owner's rulings 1 to 3 (2026-12-30), U1 and U2: the wire verbs stand on `Wiring`, the object a widget that produces a value answers; `ControllerWdgt` is deleted; the switch button drives (`SystemTest_macroASwitchDrivesWhatItIsWiredTo`, `SystemTest_macroASwitchInACellFeedsAFormula`); the text field, a scroll position and a sheet do not, by ruling 2"),
  ("- [ ] Execute it, U1 to U3: the wire verbs, their menus and the fire stand on `Wiring`",
   "this run"),
  ("- [ ] **Two comments still call the charging ring \"cursor-anchored\"**",
   "U3: both reworded (the ring stands by what the hand carries)"),
]
ledger = []
gone = []
for start, how in CLOSED:
    i = one_line(start)
    ledger.append('- [x]' + backlog[i][len('- [ ]'):] + '\n  CLOSED ' + date + ': ' + how + '.')
    gone.append(i)

# 2. this plan's own section goes with its one item: its head line and its paragraph, and the blank line before them
head = one_line('### `plans/wires-for-any-value-widget/wires-for-any-value-widget-plan.md`')
assert backlog[head + 1].startswith('AUTHORED 2026-12-30, plan only') and backlog[head + 2].startswith('- [ ] Execute it, U1 to U3') and backlog[head - 1] == '', 'the plan\'s own section is not shaped as filed'
gone += [head - 1, head, head + 1]

# 3. the lines reworded (each: the exact text today, the text after)
REWORDED = [
  ("a program asks a widget for its wiring), and it is planned (the section below);",
   "a program asks a widget for its wiring), and it is done (`" + ARCHIVED + "`, " + date + ");"),
  ("`ControllerWdgt.coffee:53` reasons from the wrong pair of values",
   "the comment of `Wiring.wireTo` reasons from the wrong pair of values"),
]
text = '\n'.join(l for i, l in enumerate(backlog) if i not in gone)
for old, new in REWORDED:
    assert text.count(old) == 1, ('BACKLOG.md', text.count(old), old[:80])
    text = text.replace(old, new)

# 4. the plan's residue, under a section of its own at the top of the archived plans' sections
RESIDUE_HEAD = "## Residual / parked items (owning doc archived)\n\n"
assert text.count(RESIDUE_HEAD) == 1, 'the residual section\'s head'
RESIDUE = [
  "- [ ] **A copied or loaded circuit is dead past its calculating node** — a node marks itself stale and never derives the engine's edges from its wires (`PatchNodeWdgt.updateTarget`); only a fire or a new wire does. Measured: slider, node, text copied whole or saved and loaded, the text never follows — reachable, medium.",
  "- [ ] **A text field cannot drive a wire** — `StringFieldWdgt` has a value and names no kind of it; the text inside it drives, and that is what a person connects. Making the field drive is the three things `Wiring`'s header lists and a choice of which of the two a menu offers (owner 2026-12-30: it waits) — reachable, low.",
  "- [ ] **`SystemTest_macroSheetScrollIndicators` fails played alone at `--speed=normal`** — `no sampled point of a FrameGripWdgt meets a press`, every play, on the tree before the wires plan too; green at the suite's speed; what covers the grip is not identified — a watching browser's default speed, medium.",
]
for line in RESIDUE: assert len(line) <= 325, (len(line), line[:60])
section = ("### `" + ARCHIVED + "wires-for-any-value-widget-plan.md` — every widget with a value can drive a wire: a widget's wires are an object it answers (`Wiring`), the controller base class is gone, the switch button drives (✅ CLOSED " + date + ": U1–U3; living truth `architecture/widget-authoring-guidelines.md`, `src/dataflow/CLAUDE.md`, `Wiring`'s header; the items below are its §11's and what its checks found beside it)\n"
           + '\n'.join(RESIDUE) + '\n\n')
text = text.replace(RESIDUE_HEAD, RESIDUE_HEAD + section)
for l in text.split('\n'):
    if l.startswith('- [ ] '): assert len(l) <= 325 or l in backlog, ('an open item over 325 characters', len(l), l[:70])

# 5. the survey
SURVEY = [
  ("> what §1 left is done; §7 is done; §13 is ruled and planned; the rest are unruled (STATUS, below).",
   "> what §1 left is done; §7 and §13 are done; the rest are unruled (STATUS, below)."),
  ("> **STATUS (2026-12-30).** Authored and filed 2026-12-22.",
   "> **STATUS (" + date + ").** Authored and filed 2026-12-22."),
  ("> wiring), and it is PLANNED, not executed:\n> `docs/plans/wires-for-any-value-widget/wires-for-any-value-widget-plan.md`;",
   "> wiring), and it is done (" + date + "), by\n> `docs/" + ARCHIVED + "wires-for-any-value-widget-plan.md`;"),
  ("**STATUS: RULED and PLANNED, not executed (2026-12-30):**\n`docs/plans/wires-for-any-value-widget/wires-for-any-value-widget-plan.md`, the authority where the two differ",
   "**STATUS: DONE (" + date + "), by its own plan,**\n`docs/" + ARCHIVED + "wires-for-any-value-widget-plan.md`, the authority where the two differ"),
]
for old, new in SURVEY:
    assert survey.count(old) == 1, ('the survey', survey.count(old), old[:80])
    survey = survey.replace(old, new)

# 6. this plan's ledger
ANCHOR = "\n## 12. References\n"
LEDGER_HEAD = "## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)"
assert plan.count(ANCHOR) == 1 and plan.count(LEDGER_HEAD + '\n') == 0, 'the plan: one References heading, no ledger yet'
NOTED = ("Noted, not queued (a limit by design, or one nobody reaches through the product):\n\n"
         "- A scrolling view's position and a sheet as sources: neither has ONE value, and a wire carries a widget's\n"
         "  single value; driving from a named pin belongs with `docs/plans/wire-vocabulary-extensions-plan.md` (§11).\n"
         "- The single runner waits 120 s for a test to finish: `SystemTest_macroWrappingTextFieldResizesOK` played alone\n"
         "  at `--speed=normal` runs longer and reads TEST FAILED, on the tree before this plan too; no leg plays that\n"
         "  speed (§5.6).\n"
         "- Two open plans name `ControllerWdgt` as of their dates and are left as written\n"
         "  (`docs/plans/wire-vocabulary-extensions-plan.md`, `docs/plans/dataflow-engine-implementation-plan.md`): the\n"
         "  members they name are `Wiring`'s (§11).\n"
         "- A wire laid by a stroke, and drawn (the survey's related idea): untouched (§11).\n")
plan = plan.replace(ANCHOR, "\n" + LEDGER_HEAD + "\n\n" + '\n'.join(ledger) + "\n\n" + NOTED + "\n---\n" + ANCHOR)

f = open(B, 'w', encoding='utf8'); f.write(text); f.close()
f = open(S, 'w', encoding='utf8'); f.write(survey); f.close()
f = open(P, 'w', encoding='utf8'); f.write(plan); f.close()
print('close-notes: BACKLOG.md (' + str(len(CLOSED)) + ' items out, ' + str(len(REWORDED)) + ' lines reworded, ' + str(len(RESIDUE)) + ' filed), the survey (' + str(len(SURVEY)) + ' edits), the plan\'s ledger (' + str(len(ledger)) + ' items)')

#!/usr/bin/env python3
# file-notes.py <Fizzygum repo> : files this plan in the notes, as its author did when the plan was delivered:
#   docs/BACKLOG.md   the survey's paragraph says its item 13 is ruled and planned; the item's own line says so; the plan
#                     gets a section of its own with the one item "Execute it";
#   the survey        its status header and its section 13 say RULED and PLANNED.
# Every anchor is an exact string found ONCE; if one is not, nothing is written. The plan's close (close-notes.py)
# starts from the text this leaves. Run once: a second run finds no anchor and stops.
import sys, os
repo = sys.argv[1]
B = os.path.join(repo, 'docs', 'BACKLOG.md')
S = os.path.join(repo, 'docs', 'plans', 'unification-survey-plan.md')
backlog = open(B, encoding='utf8').read()
survey = open(S, encoding='utf8').read()
PLAN = 'plans/wires-for-any-value-widget/wires-for-any-value-widget-plan.md'

BACKLOG = [
  ("and it is done (`archive/screen-edge-docks/`, 2026-12-30); no other item is ruled or started.",
   "and it is done (`archive/screen-edge-docks/`, 2026-12-30); §13 the owner ruled on 2026-12-30 (a widget drives another because it has a value, not because of its parent class; the switch button gains it; a program asks a widget for its wiring), and it is planned (the section below); no other item is ruled or started."),
  ("- [ ] ⛔ §13 (Medium; owner: wires on `Widget`): every widget with pins can drive a wire, not only a `ControllerWdgt`\n",
   "- [ ] §13 (Medium): every widget with a value can drive a wire, not only a `ControllerWdgt`; ruled 2026-12-30, planned (section below)\n"),
  ("- [ ] §14 (a day or less each): fourteen small tidy-ups, each with its evidence\n\n## Residual / parked items (owning doc archived)\n",
   "- [ ] §14 (a day or less each): fourteen small tidy-ups, each with its evidence\n\n"
   "### `" + PLAN + "` — every widget with a value can drive a wire: a widget's wires are an object it answers, the controller base class goes, the switch button drives\n"
   "AUTHORED 2026-12-30, plan only, written to run cold; its edits are proven on a scratch copy of both repositories and stand beside it as patches. It is the survey's §13 (above), in the shape the owner ruled (its §6.1). Nothing is left for the owner to decide before the run; what the author settled inside the rulings is its §6.3, and what it leaves out is its §11.\n"
   "- [ ] Execute it, U1 to U3: the wire verbs, their menus and the fire stand on `Wiring`, the object a widget that produces a value answers; `ControllerWdgt` is deleted; a switch button drives, on a page and in a sheet's cell.\n\n"
   "## Residual / parked items (owning doc archived)\n"),
]
SURVEY = [
  ("> what §1 left is done; §7 is done; the rest are unruled (STATUS, below).",
   "> what §1 left is done; §7 is done; §13 is ruled and planned; the rest are unruled (STATUS, below)."),
  ("> `docs/archive/screen-edge-docks/screen-edge-docks-plan.md`;\n> no other item is ruled or started.",
   "> `docs/archive/screen-edge-docks/screen-edge-docks-plan.md`;\n"
   "> §13 the owner ruled on 2026-12-30 (a widget drives another because it has a value, not\n"
   "> because of its parent class; the switch button gains it; a program asks a widget for its\n"
   "> wiring), and it is PLANNED, not executed:\n"
   "> `docs/" + PLAN + "`;\n"
   "> no other item is ruled or started."),
  ("**Win** Medium. **Effort** Medium. **Owner ruling first:** wires on `Widget`.\n",
   "**Win** Medium. **Effort** Medium. **Owner ruling first:** wires on `Widget`.\n"
   "**Owner ruling:** RULED (2026-12-30), from a page of pictures. A widget drives another because it\n"
   "has a value, not because of its parent class; the switch button gains the ability now; a program\n"
   "asks a widget for its wiring (`slider.wiring().wireTo text, \"setText\"`).\n"
   "**STATUS: RULED and PLANNED, not executed (2026-12-30):**\n"
   "`docs/" + PLAN + "`, the authority where the two differ\n"
   "(the wire verbs stand on an object a widget answers, and the list alone is `Widget`'s; of the four\n"
   "widgets named below the switch button alone gains the ability). What follows is the item as surveyed.\n"),
]
for old, new in BACKLOG:
    assert backlog.count(old) == 1, ('BACKLOG.md', backlog.count(old), old[:80])
    backlog = backlog.replace(old, new)
for l in backlog.split('\n'):
    if l.startswith('- [ ] §13') or l.startswith('- [ ] Execute it, U1 to U3'): assert len(l) <= 325, (len(l), l[:60])
for old, new in SURVEY:
    assert survey.count(old) == 1, ('the survey', survey.count(old), old[:80])
    survey = survey.replace(old, new)
f = open(B, 'w', encoding='utf8'); f.write(backlog); f.close()
f = open(S, 'w', encoding='utf8'); f.write(survey); f.close()
print('file-notes: BACKLOG.md (' + str(len(BACKLOG)) + ' edits), the survey (' + str(len(SURVEY)) + ' edits)')

#!/usr/bin/env python3
# file-as-planned.py <Fizzygum repo>: what the plan's AUTHORING did to docs/BACKLOG.md and the unification survey when
# the plan was written (the survey's section 1 marked ruled and planned, the plan's own backlog section). Kept for the
# record; the run does NOT play it (its edits are in the tree the run starts from). Every edit is an exact string
# found ONCE, checked before the first write.
import sys, os
repo = sys.argv[1]
def edit(rel, pairs):
    p = os.path.join(repo, rel); s = open(p, encoding='utf8').read()
    for old, new in pairs:
        assert s.count(old) == 1, (rel, s.count(old), old[:70])
    for old, new in pairs:
        s = s.replace(old, new)
    open(p, 'w', encoding='utf8').write(s)
    print('edited', rel, len(pairs))

LINE_1 = "- [ ] §1, the rest of step 2, and step 3 (Medium each): a move between surfaces as a step, one history class, one order of undo; ruled 2026-12-29, planned (section below); done: step 1 (`archive/undo-of-made-widgets/`), moves on one surface (`archive/undo-of-moves-and-resizes/`), a delete (`archive/keys-to-the-focus/`)"
EXECUTE = "- [ ] Execute it, U1 to U4: one class keeps a surface's, a drawing's and a text's steps, and a text's history stays out of a save and a copy; the undo keys take the newest step on the page, whoever keeps it; a widget carried between two surfaces, into the bin or out of it is a step."
assert len(LINE_1) <= 325 and len(EXECUTE) <= 325, (len(LINE_1), len(EXECUTE))
edit('docs/BACKLOG.md', [
  ("(`archive/commands-as-rows/`, 2026-12-29); no other item is ruled or started. ⛔ owner ruling first, named in the item.",
   "(`archive/commands-as-rows/`, 2026-12-29); what §1 left the owner ruled on 2026-12-29 (one order of undo on a page; a carried widget a step of both its surfaces), and it is planned (the section below); no other item is ruled or started. ⛔ owner ruling first, named in the item."),
  ("- [ ] ⛔ §1, the rest of step 2, and step 3 (Medium each; owner: who owns a move between surfaces): that move as a step, then one history class; done: step 1 (`archive/undo-of-made-widgets/`), a move, a resize and a turn within one surface (`archive/undo-of-moves-and-resizes/`), a delete (`archive/keys-to-the-focus/`)",
   LINE_1),
  ("- [ ] §14 (a day or less each): fourteen small tidy-ups, each with its evidence\n",
   "- [ ] §14 (a day or less each): fourteen small tidy-ups, each with its evidence\n\n"
   "### `plans/one-order-of-undo/one-order-of-undo-plan.md` — one order of undo: one history class behind every undo, the keys take the newest step on the page, a carried widget is one step of both its surfaces\n"
   "AUTHORED 2026-12-29, plan only, written to run cold; its edits are proven on a scratch copy of both repositories and stand beside it as patches. It is what the survey's §1 (above) left: the rest of its step 2, and its step 3, in the shape the owner ruled (its §6.1). Nothing is left for the owner to decide; what it leaves out is its §11.\n"
   + EXECUTE + "\n"),
])
edit('docs/plans/unification-survey-plan.md', [
  ("> within today's click and drag; one the owner declined; one is ruled, its first slice done;\n> the rest are unruled (STATUS, below).",
   "> within today's click and drag; one the owner declined; one is ruled, its first slice done;\n> what §1 left is ruled and planned; the rest are unruled (STATUS, below)."),
  ("> `docs/archive/commands-as-rows/commands-as-rows-plan.md`;\n> no other item is ruled or started. The owner asked",
   "> `docs/archive/commands-as-rows/commands-as-rows-plan.md`;\n> what §1 left (a move between surfaces, one history class) the owner ruled on 2026-12-29, and\n> it is PLANNED, not executed: `docs/plans/one-order-of-undo/one-order-of-undo-plan.md`;\n> no other item is ruled or started. The owner asked"),
  ("close is a step of the surface, and Undo puts the widget back). A move between surfaces, a\ncontainer that places its children, and step 3 are open, and stay here. What follows is the\nitem as surveyed, before step 1.",
   "close is a step of the surface, and Undo puts the widget back). **A move between surfaces and\nstep 3 are RULED and PLANNED, not executed (2026-12-29):**\n`docs/plans/one-order-of-undo/one-order-of-undo-plan.md`, the authority where the two differ\n(past step 3's one class it gives a page ONE ORDER of undo across its keepers, and a move\nbetween surfaces is one step kept by both). A container that places its children is open, and\nstays here. What follows is the item as surveyed, before step 1."),
])

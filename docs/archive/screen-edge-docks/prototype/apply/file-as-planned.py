#!/usr/bin/env python3
# file-as-planned.py <Fizzygum repo>: what the plan's AUTHORING did to docs/BACKLOG.md and the unification survey when
# the plan was written (the survey's section 7 marked ruled and planned, the plan's own backlog section). Kept for the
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
    f = open(p, 'w', encoding='utf8'); f.write(s); f.close()
    print('edited', rel, len(pairs))

LINE_7 = "- [ ] §7 (Medium to Large): docking as a host's ability, and the desktop a dock host; ruled 2026-12-30, planned (section below); joins \"T5 — desktop-edge docking\" and the docking family line above"
EXECUTE = "- [ ] Execute it, U1 to U4: a host's docks are an object it answers, and a side's bands are its children by rank; the desktop is a dock host, and it makes room for a band at a screen edge; a window docked comes back out as the window it was."
assert len(LINE_7) <= 325 and len(EXECUTE) <= 325, (len(LINE_7), len(EXECUTE))
edit('docs/BACKLOG.md', [
  ("and it is done (`archive/one-order-of-undo/`, 2026-12-29); no other item is ruled or started. ⛔ owner ruling first, named in the item.",
   "and it is done (`archive/one-order-of-undo/`, 2026-12-29); §7 the owner ruled on 2026-12-30 (the screen's edges take docks, the desktop makes room, any window docks there, 8 px in from the edge), and it is planned (the section below); no other item is ruled or started. ⛔ owner ruling first, named in the item."),
  ("- [ ] ⛔ §7 (Medium to Large; owner: the world's arrange precedence): docking as a host's ability; joins \"T5 — desktop-edge docking\" and the docking family line above",
   LINE_7),
  ("- [ ] §14 (a day or less each): fourteen small tidy-ups, each with its evidence\n",
   "- [ ] §14 (a day or less each): fourteen small tidy-ups, each with its evidence\n\n"
   "### `plans/screen-edge-docks/screen-edge-docks-plan.md` — docks at the screen's edge: a host's docks are an object it answers, the desktop is a dock host and makes room, a docked window comes back out as the window it was\n"
   "AUTHORED 2026-12-30, plan only, written to run cold; its edits are proven on a scratch copy of both repositories and stand beside it as patches. It is the survey's §7 (above), in the shape the owner ruled (its §6.1), and it takes up \"T5 — desktop-edge docking\" and the first cleanup survey's docking family line. Nothing is left for the owner to decide before the run; what the author settled inside the rulings is its §6.3, and what it leaves out is its §11.\n"
   + EXECUTE + "\n"),
])
edit('docs/plans/unification-survey-plan.md', [
  ("> what §1 left is done; the rest are unruled (STATUS, below).",
   "> what §1 left is done; §7 is ruled and planned; the rest are unruled (STATUS, below)."),
  ("> **STATUS (2026-12-29).** Authored and filed 2026-12-22.",
   "> **STATUS (2026-12-30).** Authored and filed 2026-12-22."),
  ("> it is done (2026-12-29), by `docs/archive/one-order-of-undo/one-order-of-undo-plan.md`;\n> no other item is ruled or started. The owner asked",
   "> it is done (2026-12-29), by `docs/archive/one-order-of-undo/one-order-of-undo-plan.md`;\n"
   "> §7 the owner ruled on 2026-12-30 (the screen's edges take docks, the desktop makes room, any\n"
   "> window docks there, 8 px in from the edge), and it is PLANNED, not executed:\n"
   "> `docs/plans/screen-edge-docks/screen-edge-docks-plan.md`;\n"
   "> no other item is ruled or started. The owner asked"),
  ("**Win** Medium to High. **Effort** Medium to Large.\n**Owner ruling first:** the world's arrange precedence.\n",
   "**Win** Medium to High. **Effort** Medium to Large.\n**Owner ruling first:** the world's arrange precedence.\n"
   "**Owner ruling:** RULED (2026-12-30), from pictures and three pages to try. The screen's edges take\n"
   "docks; the desktop makes room for a band, and gives the room back; any window docks there, as on a\n"
   "window's edge; a band stands 8 px in from the screen's edge.\n"
   "**STATUS: RULED and PLANNED, not executed (2026-12-30):**\n"
   "`docs/plans/screen-edge-docks/screen-edge-docks-plan.md`, the authority where the two differ (the\n"
   "seam is an object a host answers, its bands derived from the host's children; and a docked window\n"
   "comes back out as the window it was, at a window's edge too). What follows is the item as surveyed.\n"),
])

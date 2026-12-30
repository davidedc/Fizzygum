#!/usr/bin/env python3
# close-notes.py <Fizzygum repo> <date YYYY-MM-DD>: unit U4's edits of the notes, in one go and checked before the
# first write:
#   docs/BACKLOG.md   the four open items the run closes leave it (BACKLOG.md holds open items only), this plan's own
#                     section with them; two lines are reworded; the plan's residue (its section 11) is filed under a
#                     section of its own, at the archive path;
#   the survey        its status header and its section 7 say DONE, at the archive path;
#   this plan         the closed items, VERBATIM, as a `## BACKLOG ledger` section before `## 12. References`.
# Every anchor is an exact string found ONCE. If one is not, nothing is written: read the plan's unit U4, step 4, which
# says each edit in words, and make it by hand.
import sys, os
repo, date = sys.argv[1], sys.argv[2]
assert len(date) == 10 and date[4] == '-' and date[7] == '-', 'the date as YYYY-MM-DD'
B = os.path.join(repo, 'docs', 'BACKLOG.md')
S = os.path.join(repo, 'docs', 'plans', 'unification-survey-plan.md')
P = os.path.join(repo, 'docs', 'plans', 'screen-edge-docks', 'screen-edge-docks-plan.md')
ARCHIVED = 'archive/screen-edge-docks/'
backlog = open(B, encoding='utf8').read().split('\n')
survey = open(S, encoding='utf8').read()
plan = open(P, encoding='utf8').read()

def one_line(start):
    hits = [i for i, l in enumerate(backlog) if l.startswith(start)]
    assert len(hits) == 1, ('BACKLOG.md', len(hits), start)
    return hits[0]

# 1. the items that close, each beside how it closed
CLOSED = [
  ("- [ ] **T5 — desktop-edge docking**",
   "the owner's rulings 1 to 4 (2026-12-30), U2: the desktop is a dock host and makes room (`SystemTest_macroAWindowDocksAtAScreenEdge`, `SystemTest_macroBandsShareTheScreenEdges`); the arrange precedence is the work area, which a kept place is a fraction of; no fill gesture was needed (a band fills its edge); the taskbar strip is filed again, on its own"),
  ("- [ ] §5's second candidate (unexamined): `FrameWdgt`'s docking family",
   "assessed and done, U1: what a host does about its docks is `EdgeDocks`, an object a host answers; the window keeps its answers to it and a band's own half"),
  ("- [ ] §7 (Medium to Large): docking as a host's ability, and the desktop a dock host",
   "this run, U1 to U3"),
  ("- [ ] Execute it, U1 to U4: a host's docks are an object it answers",
   "this run"),
]
ledger = []
gone = []
for start, how in CLOSED:
    i = one_line(start)
    ledger.append('- [x]' + backlog[i][len('- [ ]'):] + '\n  CLOSED ' + date + ': ' + how + '.')
    gone.append(i)

# 2. this plan's own section goes with its one item: its head line and its paragraph, and the blank line before them
head = one_line('### `plans/screen-edge-docks/screen-edge-docks-plan.md`')
assert backlog[head + 1].startswith('AUTHORED 2026-12-30, plan only') and backlog[head + 2].startswith('- [ ] Execute it, U1 to U4') and backlog[head - 1] == '', 'the plan\'s own section is not shaped as filed'
gone += [head - 1, head, head + 1]

# 3. the lines reworded (each: the exact text today, the text after)
REWORDED = [
  ("§7 the owner ruled on 2026-12-30 (the screen's edges take docks, the desktop makes room, any window docks there, 8 px in from the edge), and it is planned (the section below);",
   "§7 the owner ruled on 2026-12-30 (the screen's edges take docks, the desktop makes room, any window docks there, 8 px in from the edge), and it is done (`" + ARCHIVED + "`, " + date + ");"),
  ("a view/edit switch (`_engageDocksNoSettle`) does not tell a docked band's corner chain",
   "a view/edit switch (`EdgeDocks.engageNoSettle`) does not tell a docked band's corner chain"),
]
text = '\n'.join(l for i, l in enumerate(backlog) if i not in gone)
for old, new in REWORDED:
    assert text.count(old) == 1, ('BACKLOG.md', text.count(old), old[:80])
    text = text.replace(old, new)

# 4. the plan's residue, under a section of its own at the top of the archived plans' sections
RESIDUE_HEAD = "## Residual / parked items (owning doc archived)\n\n"
assert text.count(RESIDUE_HEAD) == 1, 'the residual section\'s head'
RESIDUE = [
  "- [ ] **A band collapsed in its slot and lifted out stays a bar as long as its edge** — opened on the desktop it is a window that long; taking its arrival extent back as it leaves would shrink the bar under the pointer that holds it, so the hand must keep hold of a bar that changes size — reachable, low.",
  "- [ ] **No test resizes the browser with a band at a screen edge** — the harness canvas is one size for a whole test; the bands following the screen's edges and the room laid out again are measured by a probe (the plan's §5), and held by no SystemTest — medium.",
  "- [ ] **A taskbar strip** — a band at a screen edge listing the open windows; the desktop's edges take docks, and the strip itself is unwritten and unruled (what it lists, what a tap does); from \"T5 — desktop-edge docking\".",
]
for line in RESIDUE: assert len(line) <= 325, (len(line), line[:60])
section = ("### `" + ARCHIVED + "screen-edge-docks-plan.md` — docks at the screen's edge: a host's docks are an object it answers, the desktop is a dock host and makes room, a docked window comes back out as the window it was (✅ CLOSED " + date + ": U1–U4; living truth `architecture/toolbars.md` §2 and §2.1, `specs/drag-embed-interaction-spec.md` §4.1; the items below are its §11's)\n"
           + '\n'.join(RESIDUE) + '\n\n')
text = text.replace(RESIDUE_HEAD, RESIDUE_HEAD + section)
for l in text.split('\n'):
    if l.startswith('- [ ] '): assert len(l) <= 325 or l in backlog, ('an open item over 325 characters', len(l), l[:70])

# 5. the survey
SURVEY = [
  ("> what §1 left is done; §7 is ruled and planned; the rest are unruled (STATUS, below).",
   "> what §1 left is done; §7 is done; the rest are unruled (STATUS, below)."),
  ("> **STATUS (2026-12-30).** Authored and filed 2026-12-22.",
   "> **STATUS (" + date + ").** Authored and filed 2026-12-22."),
  ("> window docks there, 8 px in from the edge), and it is PLANNED, not executed:\n> `docs/plans/screen-edge-docks/screen-edge-docks-plan.md`;",
   "> window docks there, 8 px in from the edge), and it is done (" + date + "), by\n> `docs/" + ARCHIVED + "screen-edge-docks-plan.md`;"),
  ("**STATUS: RULED and PLANNED, not executed (2026-12-30):**\n`docs/plans/screen-edge-docks/screen-edge-docks-plan.md`, the authority where the two differ",
   "**STATUS: DONE (" + date + "), by its own plan,**\n`docs/" + ARCHIVED + "screen-edge-docks-plan.md`, the authority where the two differ"),
]
for old, new in SURVEY:
    assert survey.count(old) == 1, ('the survey', survey.count(old), old[:80])
    survey = survey.replace(old, new)

# 6. this plan's ledger
ANCHOR = "\n## 12. References\n"
LEDGER_HEAD = "## BACKLOG ledger (closed items, moved from docs/BACKLOG.md)"
assert plan.count(ANCHOR) == 1 and plan.count(LEDGER_HEAD + '\n') == 0, 'the plan: one References heading, no ledger yet'
NOTED = ("Noted, not queued (a limit by design, or one nobody reaches through the product):\n\n"
         "- A plain panel as a dock host: any widget that answers `edgeDocks()` and places what `placements()` answers\n"
         "  in its arrange is one; nobody has asked for a third host (§11).\n"
         "- The dev menu's generic rows on a band at a screen edge are tried by no test and no rig: the menu sweep\n"
         "  fires the band's own rows there, with the desktop for host (§11).\n"
         "- Whether a copy of a band carries its arrival extent is asserted nowhere (§5.6).\n"
         "- A dock nobody meant, most likely at the top edge where a window is often parked: the half-second hold\n"
         "  guards it and the band's strip takes it back out; told to the owner with the ruling (§6.1).\n")
plan = plan.replace(ANCHOR, "\n" + LEDGER_HEAD + "\n\n" + '\n'.join(ledger) + "\n\n" + NOTED + "\n---\n" + ANCHOR)

f = open(B, 'w', encoding='utf8'); f.write(text); f.close()
f = open(S, 'w', encoding='utf8'); f.write(survey); f.close()
f = open(P, 'w', encoding='utf8'); f.write(plan); f.close()
print('close-notes: BACKLOG.md (' + str(len(CLOSED)) + ' items out, ' + str(len(REWORDED)) + ' lines reworded, ' + str(len(RESIDUE)) + ' filed), the survey (' + str(len(SURVEY)) + ' edits), the plan\'s ledger (' + str(len(ledger)) + ' items)')

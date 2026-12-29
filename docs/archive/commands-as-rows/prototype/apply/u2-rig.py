#!/usr/bin/env python3
"""u2-rig.py <abs Fizzygum-tests clone> : UNIT 2's one new check of the serialization round-trip rig.

From unit 2 on, a text menu's row of a command dispatches to a CLASS (CommandCatalog), its subject an argument, and
its tick reads the class. A pinned menu is furniture a world file holds, so the rig asks that the loaded world's
pinned text menu still acts on the LOADED text and ticks with it: `world.pinnedTextMenu.commandRowsActAfterSnapshot`.
Every anchor is asserted to occur exactly once BEFORE the first write.
"""
import sys, os

T = sys.argv[1]
edits = {}


def edit(path, old, new):
    edits.setdefault(path, []).append((old, new))


RIG = 'scripts/serialization-roundtrip-headless.js'
edit(RIG, """    add('world.pinnedPopUp.repaintsAfterRestore', false, 'threw: ' + e.message);
  }
  return results;
}
""", """    add('world.pinnedPopUp.repaintsAfterRestore', false, 'threw: ' + e.message);
  }

  // --- a pinned TEXT menu's rows of a COMMAND still act in the loaded world: such a row dispatches to a class
  //     (CommandCatalog), its subject an argument, and its tick reads the class, so the file holds the class by
  //     name and the text by reference. Saved bold; the loaded Bold row must be ticked, unbold the LOADED text at
  //     a press, and lose its tick. The text and its menu are this check's own, destroyed as it ends ---
  let boxed, own, boxed2, own2;
  try {
    const rowNamed = (menu, label) => menu.rowsPanel.children.filter((c) => c instanceof MenuItemWdgt && c.labelString === label)[0];
    const press = (row) => row.target[row.action].call(row.target, row, row.subjectOfAction, row.argumentToAction1, row.argumentToAction2);
    boxed = new TextWdgt('a text box with a menu');
    world.add(boxed);
    boxed.moveTo(R.P(900, 300));
    own = boxed.buildWidgetContextMenu();
    own.popUp(R.P(1200, 100), world);
    own._setLifetimeNoSettle('persistent');
    await R.settle(12);
    press(rowNamed(own, 'Bold'));
    await R.settle(6);
    const savedBold = boxed.isBold === true && rowNamed(own, 'Bold').rowReflection.holds();
    await world.loadWorldSnapshot(world.serializeWorldSnapshot(), { skipConfirm: true });
    await R.settle(24);
    boxed2 = world.children.filter((c) => c instanceof TextWdgt && c.text === 'a text box with a menu')[0];
    own2 = world.children.filter((c) => c instanceof MenuWdgt && c !== own && rowNamed(c, 'Bold'))[0];
    const bold2 = own2 ? rowNamed(own2, 'Bold') : undefined;
    const loadedTicked = !!bold2 && bold2.target === CommandCatalog && bold2.rowReflection.holds();
    if (bold2) press(bold2);
    await R.settle(6);
    const actedOnTheLoadedText = !!boxed2 && boxed2 !== boxed && boxed2.isBold === false && !!bold2 && !bold2.rowReflection.holds();
    add('world.pinnedTextMenu.commandRowsActAfterSnapshot', savedBold && loadedTicked && actedOnTheLoadedText,
      'saved bold and ticked=' + savedBold + ' loaded row ticked, its target the catalog=' + loadedTicked +
      ' its press unbolds the loaded text and unticks=' + actedOnTheLoadedText);
  } catch (e) {
    add('world.pinnedTextMenu.commandRowsActAfterSnapshot', false, 'threw: ' + e.message);
  } finally {
    for (const w of [own2, boxed2, own, boxed]) if (w && !w.destroyed) w.fullDestroy();
    await R.settle(6);
  }
  return results;
}
""")
EXP = 'scripts/lib/serialization-expectations.js'
edit(EXP, """  'world.pinnedPopUp.repaintsAfterRestore':    true, // restored pinned menu's fullChanged() still registers damage
""", """  'world.pinnedPopUp.repaintsAfterRestore':    true, // restored pinned menu's fullChanged() still registers damage
  'world.pinnedTextMenu.commandRowsActAfterSnapshot': true, // a pinned text menu's Bold row, saved ticked: in the loaded world it is ticked, its target the command catalog, and its press unbolds the LOADED text
""")
edit(EXP, """  'world.pinnedPopUp.survivesSnapshot', 'world.pinnedPopUp.repaintsAfterRestore', 'pinnedMenu.sameRatioMatchesFresh',
""", """  'world.pinnedPopUp.survivesSnapshot', 'world.pinnedPopUp.repaintsAfterRestore', 'pinnedMenu.sameRatioMatchesFresh',
  'world.pinnedTextMenu.commandRowsActAfterSnapshot',
""")

texts = {}
for path, pairs in edits.items():
    full = os.path.join(T, path)
    text = open(full, encoding='utf-8').read()
    for old, new in pairs:
        assert text.count(old) == 1, '%s: anchor occurs %d times: %r' % (path, text.count(old), old[:90])
        text = text.replace(old, new)
    texts[full] = text
for full, text in texts.items():
    with open(full, 'w', encoding='utf-8') as f:
        f.write(text)
print('u2-rig: %d files edited, %d edits' % (len(texts), sum(len(p) for p in edits.values())))

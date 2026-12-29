#!/usr/bin/env python3
"""make-page.py : the owner's review page for decision D1 -- a text's own menu today and under each choice, for a
text box and for a paragraph. Reads the pictures beside it (menu-<subject>-<variant>.png, written by
apply/photo-variant.sh) and writes index.html beside them. A variant whose pictures are missing is left out and said.
"""
import os, struct

HERE = os.path.dirname(os.path.abspath(__file__))
VARIANTS = [
    ('today', 'Today', 'What the menu shows now, and after units 1 and 2 (which move no pixel of it).'),
    ('plain3', 'A. As ruled, and no more', 'Unit 3 only. The font row reads "Change font"; the three horizontal alignments lose their arrow. The five rows below keep theirs.'),
    ('plain8', 'B. All eight rows plain (recommended)', 'Units 3 and 4. The alignment and fitting rows all read alike, in words only.'),
    ('marks', 'C. Every arrow stays', 'Only "Font" changes, to "Change font". An alignment keeps a second wording for menus. Prototype only: not proven.'),
]
SUBJECTS = [('text', 'A text box on the desktop', 'Its menu has all eight alignment and fitting rows.'),
            ('paragraph', "A Docs Maker's paragraph", 'Its menu leaves out the vertical alignments and the two fitting rows, so A and B read the same here.')]

missing = []
parts = ['''<!doctype html><meta charset="utf-8"><title>The two decisions left: a text's menu (D1), older files (D2)</title>
<style>
  body { font: 15px/1.45 -apple-system, Helvetica, Arial, sans-serif; margin: 28px; color: #222; background: #fafafa; }
  h1 { font-size: 22px; margin: 0 0 6px; } h2 { font-size: 18px; margin: 34px 0 4px; }
  p.lead { max-width: 900px; margin: 4px 0 14px; }
  .row { display: flex; gap: 18px; align-items: flex-start; flex-wrap: wrap; padding-bottom: 10px; }
  .card { flex: 0 0 auto; width: 318px; background: #fff; border: 1px solid #ddd; border-radius: 8px; padding: 10px; }
  .card.rec { border: 2px solid #2a7; }
  .card h3 { font-size: 15px; margin: 0 0 4px; } .card p { margin: 0 0 10px; color: #444; font-size: 13px; min-height: 74px; }
  .card img { display: block; border: 1px solid #eee; }
  table { border-collapse: collapse; margin: 10px 0 0; max-width: 1100px; } td, th { border: 1px solid #ccc; padding: 6px 10px; text-align: left; vertical-align: top; }
  th { background: #f0f0f0; }
</style>
<h1>Decision D1: a text's own menu, today and under each choice</h1>
<p class="lead">Units 1 and 2 of the plan change nothing here. Unit 3, as you ruled, gives each command one wording.
The question left is what happens to the five rows below the horizontal alignments, which are not toolbar commands and
still start with a typed arrow. Each picture is the real menu on a build of that variant (the menu's text rows, and
the Fonts menu its font row opens).</p>
<table>
<tr><th></th><th>The choice</th><th>What a person meets</th><th>What it costs</th></tr>
<tr><td>A</td><td>As ruled, and no more</td><td>Three plain rows above five that start with an arrow</td><td>Nothing more; the menu reads unevenly</td></tr>
<tr><td><b>B</b></td><td><b>All eight rows plain (recommended)</b></td><td>The eight rows read alike, in words only. The menu is 2 or 3 pixels narrower: its widest row was an arrowed one</td><td>One more small unit, proven on the scratch copy</td></tr>
<tr><td>C</td><td>Every arrow stays</td><td>Only "Font" becomes "Change font"</td><td>A command has two wordings again; about an hour of proof before it could run</td></tr>
</table>
''']
for subject, title, note in SUBJECTS:
    parts.append('<h2>%s</h2><p class="lead">%s</p><div class="row">' % (title, note))
    for key, name, words in VARIANTS:
        f = 'menu-%s-%s.png' % (subject, key)
        if not os.path.exists(os.path.join(HERE, f)):
            missing.append(f)
            continue
        with open(os.path.join(HERE, f), 'rb') as png:
            w, h = struct.unpack('>II', png.read(24)[16:24])     # each picture was taken at dpr 2: shown at half its pixels
        parts.append('<div class="card%s"><h3>%s</h3><p>%s</p><img src="%s" width="%d" height="%d" alt="%s, %s"></div>' % (' rec' if key == 'plain8' else '', name, words, f, w // 2, h // 2, title, name))
    parts.append('</div>')
parts.append('''<h2>Decision D2: a window saved to a file before this change</h2>
<p class="lead">No picture: it is a message. A Docs Maker, a sheet's window or a paint window saved by today's build holds
its toolbar's tools by their old class names. The build after unit 1 does not open such a file. Measured on all four
kinds of file, it says (for a Docs Maker): <i>"Cannot load this file: it uses ChangeFontButtonWdgt, BoldButtonWdgt,
ItalicButtonWdgt, &hellip; which this build does not have"</i>, and for a saved world the same names, then
<i>"Your desktop has been left as it was."</i> Nothing half-loads. Today's build opens these files.</p>
<table>
<tr><th></th><th>The choice</th><th>What a person meets</th><th>What it costs</th></tr>
<tr><td><b>A</b></td><td><b>Refused in words (recommended)</b></td><td>A file with one of those windows, saved by an older build, does not open; the message names the classes</td><td>Nothing. It is what you ruled for the creators' cells on 2026-12-27</td></tr>
<tr><td>B</td><td>The loader maps the old names</td><td>Such a file opens</td><td>Sixteen dead names in shipped code and a loading rule that exists for them alone; not designed or proven: an added unit</td></tr>
</table>
''')
with open(os.path.join(HERE, 'index.html'), 'w', encoding='utf-8') as out:
    out.write('\n'.join(parts) + '\n')
print('written: ' + os.path.join(HERE, 'index.html') + ('; MISSING: ' + ', '.join(missing) if missing else '; every picture found'))

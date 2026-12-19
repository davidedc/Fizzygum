#!/usr/bin/env python3
# The plan's Appendix B.2 table "A stroke on a drawing, five ways", as markdown rows, from the results
# proto-cost-drawing.js wrote (OUT_NAME=cost-drawing-pixels), and the differences its paragraphs quote.
#   python3 .scratch/marks-as-widgets/cost-drawing-table.py
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
TAGS = ['sw@1', 'sw@2', 'native@1', 'native@2']
NAMES = {'as built': 'as built',
         'straight': "Run A's variant (straight into the painting)",
         'widget, taken by a re-lay': 'a mark over the drawing, its stroke laid again at the release (rejected)',
         'widget, taken by the stamp': 'a mark at the screen\'s pixels, its picture taken by the stamp (rejected)',
         'widget, taken pixel for pixel': 'the design (a mark at the drawing\'s pixels, taken pixel for pixel)'}
data = {}
for tag in TAGS:
    p = os.path.join(HERE, 'out', 'cost-drawing-pixels-%s.json' % tag)
    if os.path.exists(p): data[tag] = json.load(open(p))
if len(data) != len(TAGS): sys.exit('missing results: have %s' % sorted(data))
keys = list(data[TAGS[0]].keys())
def parts(key):
    # '<scene>, <tool>: <way>', where the scene may hold a comma itself
    head, way = key.rsplit(': ', 1)
    scene, tool = head.rsplit(', ', 1)
    return scene, tool, way
def pretty(scene):
    import re
    return re.sub(r'(\d+)x(\d+)', r'\1 × \2', scene)
print('| stroke | ' + ' | '.join(TAGS) + ' |')
print('|---|---|---|---|---|')
for key in keys:
    scene, tool, way = parts(key)
    cells = []
    for tag in TAGS:
        v = data[tag][key]
        cells.append('%g / %g / %g%s' % (v['median'], v['p90'], v['release'], '' if v['painting'] == 'as built' else ' †'))
    print('| %s, %s: %s | %s |' % (tool, pretty(scene), NAMES[way], ' | '.join(cells)))
print()
print('release over as built (ms), and a move at the median against as built:')
for key in keys:
    scene, tool, way = parts(key)
    if way == 'as built': continue
    base = '%s, %s: as built' % (scene, tool)
    print('  %-52s %-28s %-30s release %s   move %s' % (scene, tool, way,
          '  '.join('%+6.1f' % (data[t][key]['release'] - data[t][base]['release']) for t in TAGS),
          '  '.join('%5.1f vs %5.1f' % (data[t][key]['median'], data[t][base]['median']) for t in TAGS)))

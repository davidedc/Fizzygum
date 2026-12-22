#!/usr/bin/env python3
# What a drawing that keeps its shown buffer buys: the two runs of run-shown-kept.sh side by side. For every
# stroke: is the drawing as it shows at rest the same picture in both runs (it must be), is the painting, and
# what a move and the release cost in each (ms). Also prints the markdown rows the plan's Appendix B.2 quotes.
#   python3 .scratch/marks-as-widgets/compare-shown.py
import json, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
TAGS = ['sw@1', 'sw@2', 'native@1', 'native@2']
def load(kept):
    data = {}
    for tag in TAGS:
        p = os.path.join(HERE, 'out', 'cost-drawing-shown%d-%s.json' % (kept, tag))
        if os.path.exists(p): data[tag] = json.load(open(p))
    return data
asIs, kept = load(0), load(1)
if len(asIs) != len(TAGS) or len(kept) != len(TAGS): sys.exit('missing results: %s / %s' % (sorted(asIs), sorted(kept)))
pretty = lambda text: re.sub(r'(\d+)x(\d+)', r'\1 × \2', text)
bad = 0
for tag in TAGS:
    print('== ' + tag)
    for key in asIs[tag]:
        a, k = asIs[tag][key], kept[tag][key]
        same = a['shown'] == k['shown']
        if not same or a['painting'] != k['painting']: bad += 1
        print('   %-98s shown: %-9s painting: %-9s move %5.1f -> %5.1f   release %6.1f -> %6.1f   redrawn %d, kept %d' % (
            key, 'same' if same else 'DIFFERS', k['painting'] if a['painting'] == k['painting'] else 'CHANGED', a['median'], k['median'], a['release'], k['release'], k['redrawn'], k['kept']))
print()
print('pictures or paintings that differ between the two runs: %d' % bad)
print()
print('| stroke | ' + ' | '.join(TAGS) + ' |')
print('|---|---|---|---|---|')
NAMES = {'as built': 'as built', 'widget, taken pixel for pixel': 'the design'}
for key in asIs[TAGS[0]]:
    head, way = key.rsplit(': ', 1)
    scene, tool = head.rsplit(', ', 1)
    for data, label in [(asIs, ''), (kept, ', the drawing keeping what it shows')]:
        print('| %s, %s: %s%s | %s |' % (tool, pretty(scene), NAMES[way], label, ' | '.join(
            '%g / %g / %g' % (data[t][key]['median'], data[t][key]['p90'], data[t][key]['release']) for t in TAGS)))

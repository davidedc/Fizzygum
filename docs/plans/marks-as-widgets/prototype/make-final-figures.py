#!/usr/bin/env python3
# The review page's figures for a stroke and a fill on a drawing shown SCALED, magnified, from the oracle's
# pictures: today's (Run A's record, oracle-proof/), the mark's picture taken as it shows (the rejected way:
# out/p6-now/, kept from the proof of that state), and the plan's (oracle-proof-pixels/: a *.now.png exists only
# where the plan's picture differs from today's; where it does not, today's file IS the plan's result).
#   python3 .scratch/marks-as-widgets/make-final-figures.py
import os
from PIL import Image, ImageDraw, ImageChops
HERE = os.path.dirname(os.path.abspath(__file__))
P = lambda *a: os.path.join(HERE, *a)

def panel(path, box, zoom):
    return Image.open(path).convert('RGB').crop(box).resize(((box[2] - box[0]) * zoom, (box[3] - box[1]) * zoom), Image.NEAREST)

def sheet(panels, out):
    w, h = panels[0][1].size
    s = Image.new('RGB', (len(panels) * w + (len(panels) - 1) * 16, h + 20), (255, 255, 255))
    d = ImageDraw.Draw(s)
    for i, (label, im) in enumerate(panels):
        s.paste(im, (i * (w + 16), 20)); d.text((i * (w + 16) + 3, 4), label, fill=(0, 0, 0))
    s.save(P('out', out)); print('wrote', out, s.size)

def plan_file(case, kind):
    now = P('oracle-proof-pixels', '%s-%s.now.png' % (case, kind))
    return (now, False) if os.path.exists(now) else (P('oracle-proof', '%s-%s.png' % (case, kind)), True)

def at_rest(case, box, out, zoom=8):
    plan, same = plan_file(case, 'after')
    sheet([('today', panel(P('oracle-proof', case + '-after.png'), box, zoom)),
           ('rejected: the picture as it shows', panel(P('out', 'p6-now', case + '-after.now.png'), box, zoom)),
           ('the plan' + (': identical to today' if same else ''), panel(plan, box, zoom))], out)

def during(case, box, out, zoom=8):
    plan, same = plan_file(case, 'mid')
    sheet([('today, button down', panel(P('oracle-proof', case + '-mid.png'), box, zoom)),
           ('the plan, button down' + (': identical' if same else ''), panel(plan, box, zoom))], out)

def busiest(case, w=56, h=38):
    # the w x h window where today's picture and the rejected way's differ most
    a = Image.open(P('oracle-proof', case + '-after.png')).convert('L'); b = Image.open(P('out', 'p6-now', case + '-after.now.png')).convert('L')
    d = ImageChops.difference(a, b).point(lambda v: 255 if v else 0)
    best, where = -1, (0, 0)
    for y in range(0, d.height - h, 6):
        for x in range(0, d.width - w, 6):
            n = sum(d.crop((x, y, x + w, y + h)).histogram()[255:])
            if n > best: best, where = n, (x, y)
    return (where[0], where[1], where[0] + w, where[1] + h)

FILL = (236, 112, 292, 150)
at_rest('sw@1-Fill-opaque-scaled', FILL, 'final-fill-scaled-sw.png')
at_rest('native@1-Fill-opaque-scaled', FILL, 'final-fill-scaled-native.png')
at_rest('sw@1-Pencil-opaque-scaled', busiest('sw@1-Pencil-opaque-scaled'), 'final-pencil-scaled-sw.png')
at_rest('sw@1-Toothpaste-opaque-scaled', busiest('sw@1-Toothpaste-opaque-scaled'), 'final-toothpaste-scaled-sw.png')
during('sw@1-Fill-opaque-scaled', FILL, 'final-mid-fill-scaled-sw.png')
during('sw@1-Pencil-opaque-scaled', busiest('sw@1-Pencil-opaque-scaled'), 'final-mid-pencil-scaled-sw.png')

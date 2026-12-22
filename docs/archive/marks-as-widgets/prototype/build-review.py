#!/usr/bin/env python3
# Builds review.html beside this file: the prototype's pictures and numbers, for the owner's review.
#   python3 .scratch/marks-as-widgets/build-review.py
import json, os, html, re
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'out')

def img(name, caption, width=None):
    path = os.path.join(OUT, name)
    if not os.path.exists(path):
        return '<figure><div class="missing">missing: %s</div></figure>' % html.escape(name)
    style = ' style="max-width:%dpx"' % width if width else ''
    return '<figure><img src="out/%s"%s><figcaption>%s</figcaption></figure>' % (name.replace('@', '%40'), style, caption)

def row(*figs):
    return '<div class="row">' + ''.join(figs) + '</div>'

def identity_table():
    rows = []
    for tag in ['sw@1', 'sw@2', 'native@1', 'native@2']:
        # the full run wrote one json for the first tag and one for the rest; read whichever holds the tag
        found = []
        for name in sorted(os.listdir(OUT)):
            if name.startswith('identity') and name.endswith('.json') and 'scaled' not in name and 'leaves' not in name and 'feedback' not in name and 'straight' not in name:
                for r in json.load(open(os.path.join(OUT, name))):
                    if r['tag'] == tag and r not in found: found.append(r)
        if not found: continue
        plain = [r for r in found if r['scene'] == 'plain']
        scaled = [r for r in found if r['scene'] == 'scaled']
        leaves = [r for r in found if r['scene'] == 'leaves']
        same = lambda rs: sum(1 for r in rs if r['painting'] == 'identical')
        rows.append('<tr><td>%s</td><td>%d of %d</td><td>%d of %d</td><td>%s</td></tr>' % (
            tag, same(plain), len(plain), same(scaled), len(scaled),
            '; '.join('%s: %s' % (r['tool'].replace('Tool', ''), r['painting']) for r in leaves)))
    return ('<table><tr><th>page @ pixel ratio</th><th>drawing at its own size: painting identical</th>'
            '<th>drawing shown scaled: painting identical</th><th>stroke that leaves the drawing and returns</th></tr>' + ''.join(rows) + '</table>')

def design_table(prefix):
    # one row per configuration: the cases whose painting, mid-stroke screen and screen at rest are ALL identical
    rows = []
    for tag in ['sw@1', 'sw@2', 'native@1', 'native@2']:
        found = []
        for name in sorted(os.listdir(OUT)):
            if name.startswith(prefix) and name.endswith('.json') and '-scaled-' not in name:
                for r in json.load(open(os.path.join(OUT, name))):
                    if r['tag'] == tag and r not in found: found.append(r)
        if not found: continue
        kept = [r for r in found if r['scene'] != 'leaves']
        whole = lambda r: r['painting'] == 'identical' and r['midStroke'] == 'identical' and r['afterStroke'] == 'identical'
        rest = [r for r in kept if not whole(r)]
        rows.append('<tr><td>%s</td><td>%d of %d</td><td>%d of %d</td><td>%s</td></tr>' % (
            tag, sum(1 for r in kept if r['painting'] == 'identical'), len(kept), sum(1 for r in kept if whole(r)), len(kept),
            '; '.join('%s %s (%s): during %s, at rest %s' % (r['tool'].replace('Tool', '').lower(), r['scene'], 'half-transparent' if str(r['ink']).endswith('0.5') else 'opaque', r['midStroke'], r['afterStroke']) for r in rest) or 'none'))
    return ('<table><tr><th>page @ pixel ratio</th><th>painting identical</th><th>painting, screen during the stroke and screen at rest all identical</th>'
            '<th>the cases that are not</th></tr>' + ''.join(rows) + '</table>')

def sym_records(folder, land):
    path = os.path.join(HERE, folder, 'identity-grows-land-%s-feedback-widget-sw@1-sw@2-native@1-native@2.json' % land)
    return json.load(open(path)) if os.path.exists(path) else []

def sym_table():
    # a mark over the drawing, taken three ways: of the 24 cases that stay inside, how many are identical to today
    ways = [('out-sym-pixels', 'pixels', 'its picture, held at the drawing\'s own pixels and laid pixel for pixel (the plan, D17)', True),
            ('out-sym-stamp', 'stamp', 'its picture as it shows on screen, by the stamp verb (rejected: resampled on a scaled drawing)', False),
            ('out-sym-relay', 'relay', 'its stroke laid again into the painting (rejected: exact, the pen\'s lift pauses)', False),
            ('out-sym-picture', 'picture', 'the stamp at the drawing\'s own size, the stroke laid again on a scaled one (rejected: a fork)', False)]
    out = ['<table><tr><th>at the release the drawing takes the mark by</th><th>page @ ratio</th><th>painting identical to today</th>'
           '<th>screen at rest identical</th><th>screen during the stroke identical</th><th>paintings that differ</th></tr>']
    for folder, land, label, bold in ways:
        records = sym_records(folder, land)
        for tag in ['sw@1', 'sw@2', 'native@1', 'native@2']:
            kept = [r for r in records if r['tag'] == tag and r['scene'] != 'leaves']
            if not kept: continue
            n = lambda key: sum(1 for r in kept if r[key] == 'identical')
            worst = {}
            for r in kept:
                if r['painting'] != 'identical':
                    name = '%s%s%s' % (r['tool'].replace('Tool', '').lower(), ' half-transparent' if str(r['ink']).endswith('0.5') or 'half' in str(r.get('inkName', '')) else '', ' on the scaled drawing' if r['scene'] == 'scaled' else '')
                    worst[name] = r.get('afterStroke', '')
            out.append('<tr%s><td>%s</td><td>%s</td><td>%d of %d</td><td>%d</td><td>%d</td><td>%s</td></tr>' % (
                ' style="font-weight:600"' if bold else '', html.escape(label), tag, n('painting'), len(kept), n('afterStroke'), n('midStroke'),
                html.escape('; '.join('%s (%s)' % (k, v) for k, v in worst.items())) or 'none'))
    return ''.join(out) + '</table>'

def drawing_cost_table():
    cols = ['sw@1', 'sw@2', 'native@1', 'native@2']
    data = {}
    for tag in cols:
        p = os.path.join(OUT, 'cost-drawing-pixels-%s.json' % tag)
        if os.path.exists(p): data[tag] = json.load(open(p))
    if not data: return '<p class="missing">no cost-drawing-pixels-*.json</p>'
    names = {'as built': ('as built today', ''),
             'widget, taken by a re-lay': ('a widget, its stroke laid again at the release (rejected)', 'was'),
             'widget, taken pixel for pixel': ('the plan', 'now')}
    out = ['<table><tr><th>the same 60-move stroke (ms: a move at the median / the release)</th>' + ''.join('<th>%s</th>' % c for c in cols) + '</tr>']
    for key in list(data[next(iter(data))].keys()):
        head, way = key.rsplit(': ', 1)
        scene, tool = head.rsplit(', ', 1)
        if way not in names or (way == 'widget, taken by a re-lay' and not tool.startswith('toothpaste')): continue
        if scene.startswith('a drawing shown scaled'): continue  # its rows are the next table's
        label, kind = names[way]
        cells = []
        for tag in cols:
            v = data.get(tag, {}).get(key)
            cells.append('<td>%s</td>' % ('%g / <b>%g</b>%s' % (v['median'], v['release'], '' if v['painting'] == 'as built' else ' &dagger;') if v else '-'))
        style = ' style="color:#888"' if kind == 'was' else (' style="font-weight:600"' if kind == 'now' else '')
        out.append('<tr%s><td>%s, %s: %s</td>%s</tr>' % (style, html.escape(tool), html.escape(scene), html.escape(label), ''.join(cells)))
    return ''.join(out) + '</table>'

# The strokes of run-shown-kept.sh: as built, the plan, and the plan with the drawing keeping what it shows
def shown_kept_table():
    cols = ['sw@1', 'sw@2', 'native@1', 'native@2']
    runs = {}
    for kept in (0, 1):
        for tag in cols:
            p = os.path.join(OUT, 'cost-drawing-shown%d-%s.json' % (kept, tag))
            if os.path.exists(p): runs.setdefault(kept, {})[tag] = json.load(open(p))
    if len(runs.get(0, {})) != len(cols) or len(runs.get(1, {})) != len(cols): return '<p class="missing">no cost-drawing-shown0/1-*.json</p>'
    rows = [('as built', 0, 'as built today', ''), ('widget, taken pixel for pixel', 0, 'the plan, the drawing as it is today', 'was'),
            ('widget, taken pixel for pixel', 1, 'the plan, the drawing keeping what it shows', 'now')]
    out = ['<table><tr><th>the same 60-move stroke (ms: a move at the median / the release)</th>' + ''.join('<th>%s</th>' % c for c in cols) + '</tr>']
    heads = []
    for key in runs[0][cols[0]]:
        head = key.rsplit(': ', 1)[0]
        if head not in heads and not head.startswith('a Draw window'): heads.append(head)
    for head in sorted(heads, key=lambda h: (not h.startswith('a drawing shown scaled'), heads.index(h))):
        scene, tool = head.rsplit(', ', 1)
        for way, kept, label, kind in rows:
            cells = ['<td>%g / <b>%g</b></td>' % (runs[kept][tag][head + ': ' + way]['median'], runs[kept][tag][head + ': ' + way]['release']) for tag in cols]
            style = ' style="color:#888"' if kind == 'was' else (' style="font-weight:600"' if kind == 'now' else '')
            out.append('<tr%s><td>%s, %s: %s</td>%s</tr>' % (style, html.escape(tool), html.escape(scene), html.escape(label), ''.join(cells)))
    return ''.join(out) + '</table>'

# What the observer of P5b saw over the whole suite (shown-truth-prelude.js): the paints it judged
def shown_truth_line():
    p = os.path.join(OUT, 'shown-truth.log')
    if not os.path.exists(p): return '<span class="missing">no shown-truth.log</span>'
    text = open(p, errors='replace').read()
    kept = redrawn = 0; tests = set()
    for m in re.finditer(r'SHOWNTRUTH COUNT (\S+) kept=(\d+) redrawn=(\d+)', text):
        kept += int(m.group(2)); redrawn += int(m.group(3))
        if int(m.group(2)): tests.add(m.group(1))
    stale = len(re.findall(r'SHOWNTRUTH STALE', text))
    return '%d paints of a painted drawing that the rule would answer from the kept buffer, in %d tests, each compared with a fresh redraw: %d stale' % (kept, len(tests), stale)

# The suite played with P5b's rule in force (p5b-rule-plant-prelude.js): its result line, and the paints kept
def rule_in_force_line():
    p = os.path.join(OUT, 'p5b-rule.log')
    if not os.path.exists(p): return '<span class="missing">no p5b-rule.log</span>'
    text = open(p, errors='replace').read()
    result = re.search(r'tests: (\d+)\s+\|\s+failed: (\d+)\s+\|\s+gate-violations: (\d+)\s+\|\s+shards complete: (\d+)/(\d+)', text)
    if not result: return '<span class="missing">p5b-rule.log has no result line</span>'
    kept = redrawn = 0
    for m in re.finditer(r'P5BRULE COUNT \S+ kept=(\d+) redrawn=(\d+)', text):
        kept += int(m.group(1)); redrawn += int(m.group(2))
    return '%s tests, %s failed, with %d paints of a drawing answered from its kept buffer and %d redrawn' % (result.group(1), result.group(2), kept, redrawn)

def samesize_table():
    cols = ['sw@1', 'sw@2', 'native@1', 'native@2']
    data = {}
    for tag in cols:
        p = os.path.join(OUT, 'cost-samesize-%s.json' % tag)
        if os.path.exists(p): data[tag] = dict((k.strip(), v) for k, v in json.load(open(p)).items())
    def find(tag, parts):
        hits = [k for k in data.get(tag, {}) if all(x in k for x in parts) and not k.startswith('same mark')]
        return data[tag][hits[0]] if len(hits) == 1 else None
    rows = []
    for tool in ['pencil', 'toothpaste', 'ellipse']:
        rows.append(('%s on a Draw window\'s drawing (542 x 415), as built today' % tool, ['drawing', 'as built', tool], ''))
        rows.append(('%s on the desktop, same size: the mark\'s box grows with the stroke (now in the plan)' % tool, ['desktop', 'GROWN', tool + ' (opaque)'], 'now'))
        rows.append(('%s on the desktop, same size: the box is the whole desktop during the stroke (what I measured first)' % tool, ['desktop', 'at the desktop box', tool + ' (opaque)'], 'was'))
    rows.append(('pencil across 1400 x 500 of the desktop: the box grows', ['GROWN', 'across'], 'now'))
    rows.append(('pencil across 1400 x 500 of the desktop: the box is the whole desktop', ['at the desktop box', 'across'], 'was'))
    rows.append(('pencil on a screen-sized Slides page (1808 x 735): the box grows', ['screen-sized', 'GROWN'], 'now'))
    rows.append(('pencil on a screen-sized Slides page: the box is the whole page', ['screen-sized', 'at the page box'], 'was'))
    out = ['<table><tr><th>the same 60-move stroke (a move\'s world cycle, ms: median / 90th percentile)</th>' + ''.join('<th>%s</th>' % c for c in cols) + '</tr>']
    for label, parts, kind in rows:
        cells = []
        for tag in cols:
            v = find(tag, parts)
            cells.append('<td>%s</td>' % ('%s / %s' % (v['median'], v['p90']) if v else '-'))
        style = ' style="color:#888"' if kind == 'was' else (' style="font-weight:600"' if kind == 'now' else '')
        out.append('<tr%s><td>%s</td>%s</tr>' % (style, html.escape(label), ''.join(cells)))
    return ''.join(out) + '</table>'

def cost_table():
    cols = ['sw@1', 'sw@2', 'native@1', 'native@2']
    data = {}
    for tag in cols:
        p = os.path.join(OUT, 'cost-%s.json' % tag)
        if os.path.exists(p): data[tag] = json.load(open(p))
    keys = []
    for tag in cols:
        for k in data.get(tag, {}):
            base = k.split(' (')[0]
            if base not in keys: keys.append(base)
    out = ['<table><tr><th>stroke (world cycle, ms: median / 90th percentile / max)</th>' + ''.join('<th>%s</th>' % c for c in cols) + '</tr>']
    for base in keys:
        cells = []
        for tag in cols:
            v = next((val for k, val in data.get(tag, {}).items() if k.split(' (')[0] == base), None)
            cells.append('<td>%s</td>' % ('%s / %s / %s' % (v['median'], v.get('p90', '-'), v['max']) if v else '-'))
        out.append('<tr><td>%s</td>%s</tr>' % (html.escape(base), ''.join(cells)))
    out.append('</table>')
    return ''.join(out)

def census_table():
    p = os.path.join(OUT, 'census-sw@1.txt')
    if not os.path.exists(p): return ''
    agg = {}
    for line in open(p):
        line = line.rstrip('\n')
        if '=>' not in line: continue
        count = int(line.split()[0])
        chain, verdict = line.split('  =>  ')
        verdict = verdict.split('   @')[0]
        pressed = chain.split()[1]
        kind = verdict.split(':')[0].replace('no mark (', 'keeps its press (') if verdict.startswith('no mark') else verdict
        kind = kind if kind.startswith('MARK') else kind + ')'
        a = agg.setdefault(kind, {'n': 0, 'pressed': {}})
        a['n'] += count
        a['pressed'][pressed] = a['pressed'].get(pressed, 0) + count
    out = ['<table><tr><th>a press with a tool in hand</th><th>points of the scene</th><th>what was under the pointer</th></tr>']
    for kind, a in sorted(agg.items(), key=lambda kv: -kv[1]['n']):
        names = sorted(a['pressed'].items(), key=lambda kv: -kv[1])
        shown = ', '.join(n for n, _ in names[:9]) + (' and %d more' % (len(names) - 9) if len(names) > 9 else '')
        out.append('<tr><td>%s</td><td>%d</td><td>%s</td></tr>' % (html.escape(kind), a['n'], html.escape(shown)))
    out.append('</table>')
    return ''.join(out)

def fill_table():
    out = ['<table><tr><th>fill (ms)</th><th>sw@1</th><th>sw@2</th><th>native@1</th><th>native@2</th></tr>']
    facts = {}
    for tag in ['sw@1', 'sw@2', 'native@1', 'native@2']:
        p = os.path.join(OUT, 'pictures-%s.json' % tag)
        if os.path.exists(p): facts[tag] = json.load(open(p))
    for key, label in [('fillInRing', 'inside a ring on a slide'), ('fillOfPaper', "a slide's paper round everything"), ('fillOnDesktop', 'inside a ring on the desktop (reads the whole desktop)')]:
        cells = []
        for tag in ['sw@1', 'sw@2', 'native@1', 'native@2']:
            f = facts.get(tag, {}).get(key)
            cells.append('<td>%s</td>' % ('picture %s + flood %s' % (f['ms']['picture'], f['ms']['flood']) if f else '-'))
        out.append('<tr><td>%s</td>%s</tr>' % (label, ''.join(cells)))
    out.append('</table>')
    return ''.join(out)

PAGE = '''<!doctype html><meta charset="utf-8"><title>Marks as widgets: what the prototype showed</title>
<style>
 body { font: 15px/1.5 -apple-system, Helvetica, Arial, sans-serif; color: #222; max-width: 1180px; margin: 28px auto; padding: 0 18px; }
 h1 { font-size: 24px; } h2 { font-size: 19px; margin-top: 38px; border-top: 1px solid #ccc; padding-top: 16px; }
 .row { display: flex; gap: 14px; flex-wrap: wrap; align-items: flex-start; }
 figure { margin: 8px 0; flex: 1 1 320px; } figure img { max-width: 100%%; border: 1px solid #bbb; image-rendering: auto; }
 figcaption { font-size: 13px; color: #444; } .missing { color: #a00; }
 table { border-collapse: collapse; margin: 10px 0; font-size: 13.5px; } td, th { border: 1px solid #bbb; padding: 4px 8px; text-align: left; vertical-align: top; }
 th { background: #f0f0ee; } .ask { background: #fff7d6; border: 1px solid #e2cf7a; padding: 8px 12px; margin: 10px 0; }
 code { background: #f2f2f0; padding: 0 3px; }
</style>
<h1>Marks as widgets: what the prototype showed</h1>
<p><b>The plan</b> written from this: <code>Fizzygum/docs/archive/marks-as-widgets/marks-as-widgets-plan.md</code>
(its section 5 lists every decision taken, with how to overrule each; its Appendix B has these numbers in full).</p>
<p>No source file was changed. The prototype is injected into a booted page: a widget class that keeps a stroke
(tool, points, ink, pen size, seed) and lays it with the tool's own code, and wrappers round the hand's press, move
and release so that a press with a tool in hand makes such a widget on the surface under it. Elsewhere than on a
drawing the widget is cut to what it laid and stays. On a drawing it becomes paint and is destroyed: section 0 is
how the plan does that now; sections 1 and 1b are the two earlier ways, kept for the record.
Every stroke below was made by real pointer events. All runs ended with 0 console errors, on the native page and the
SWCanvas page, at pixel ratio 1 and 2.</p>

<h2>0. On a drawing too, a stroke is a widget until its release (the symmetric version)</h2>
<p>Your objection was that a stroke painting straight into the drawing, with no widget, is a special case. In
this version there is none: on a drawing, as on a slide or the desktop, the stroke is a widget standing over its
surface, its box grown with the stroke. Nothing the stroke does before its release knows what it is on. At the
release the surface is asked one question, and a drawing answers "I keep marks as paint": it takes the mark's
picture into its painting as one undo step, and the mark is destroyed.</p>
<p><b>What this buys.</b> One way to lay a stroke and one way to cancel one (the widget is destroyed; nothing was
painted, so nothing is put back: <code>cancelStep</code> and what served it are deleted). The fill and the picker
are the same code on every surface. And a move no longer repaints the whole drawing: on a screen-sized drawing a
pencil move costs 13 ms where it costs 96 today (SWCanvas page, ratio 2).</p>

<h3>How the drawing takes the mark</h3>
<p>You said to go ahead with <b>the mark's picture, on every drawing</b>. That is what the plan now has, with one
refinement of mine, made after I measured the simplest form of it and found it wrong in one situation.</p>
<p><b>The simplest form</b>: the drawing stamps the mark as it shows on screen, with the verb a dropped widget
meets. In a Draw window that is exact, because there a drawing pixel is a screen pixel. But a drawing can also be
shown <i>scaled</i>: a drawing standing on a slide whose window was resized after its first paint. There the
mark's picture is at the screen's pixels, not the drawing's, and the stamp has to resample it. A stroke comes out
softer. A fill comes out <i>wrong</i>: a fringe of the old colour along its edge, and on the native page the old
colour showing through the whole fill in stripes (the fill's rows fall at fractions of a screen pixel).</p>
<p><b>The refinement (the plan's D17)</b>: a mark holds its ink at <i>its surface's own pixels</i>. On the desktop,
a slide and a Draw window those are the screen's, so nothing changes there. Over a drawing shown scaled the mark
holds the drawing's pixels and shows them stretched over its box, exactly as that drawing shows its own painting.
At the release the drawing lays the mark's pixels into its painting where they stand, pixel for pixel. Nothing is
resampled, anywhere. It is still "the drawing takes the mark's picture": the picture is simply already in the
drawing's pixels.</p>
%(finalfill)s
%(finalstrokes)s
<p><b>All four ways, measured.</b> The 24 cases of section 1 (nine tools, two inks, the drawing at its own size and
shown scaled), each against today's path:</p>
%(symtable)s
<p>With the plan's way (the bold rows) every <i>opaque</i> stroke and fill lands today's painting exactly, on a
scaled drawing too. What still differs is a <i>half-transparent</i> ink, by rounding: on the SWCanvas page a
pencil, a toothpaste and a line by 1 level of 255 (the strokes that overlap themselves: the whole stroke is
composited once, where today each dab is); on the native page every half-transparent ink by 1 level, and those
three by up to 3. Only laying the stroke a second time avoids that, and it makes the pen's lift pause.</p>
<p><b>What a move costs, and what the release costs</b>, on a drawing at its own size (the release in bold;
&dagger; = the painting differs from today's, by the rounding above). A move costs less than today, much less on
a large drawing. The release is one measurement each, good to about 10 ms: in a Draw window it is within 20 ms of
today's. On the screen-sized drawing it is higher than today's in this table; the next finding is why, and what
brings it back:</p>
%(drawingcost)s

<h3>One more finding, and a small fix I added (the plan's D18, unit P5b)</h3>
<p>Measuring a stroke on a drawing shown scaled, I found a cost that is not the stroke's. <b>A drawing redraws its
whole picture, into the buffer it shows, every time anything paints over it</b>: a mark, the pen's outline, a
carried widget, a menu. At the drawing's own size that is a plain copy. Shown scaled it is a resampling of the
whole painting, and on the SWCanvas page that is what every move over such a drawing costs, today and through the
plan alike: 160 to 189 ms a move today on a 1096 &times; 685 drawing at ratio 2, whatever is drawn. The plan's
release repaints the drawing two or three times (the mark going, the painting changing, the feedback going), so
there it came out at 297 to 406 ms where today's is 166 to 203. Left alone, that would have been a regression in
that one situation.</p>
<p><b>The fix</b>: a drawing redraws what it shows only when its painting changed. Its painting has few writers
(a painter taking its funnel, an undo's swap, a new size), and each already tells the drawing to repaint; they
now say "my painting changed" through one private method, and the drawing keeps its shown buffer otherwise. It
is the reasoning of your question about the ellipse on the desktop, applied to the drawing itself: a stroke
should cost by what is drawn, not by what it is drawn on.</p>
%(shownkept)s
<p>With it, a move over the scaled drawing costs 7 to 25 ms through the plan (ratio 2) and the release 109 to
114, under today's 166 to 203; and the screen-sized drawing's release comes back to today's. The native page does
not move (2 to 7 ms a move either way). <b>No picture changes</b>: in all 72 strokes measured the drawing shows
the same picture at rest with and without the fix, and its painting is the same. The whole suite was then played
with the rule in force, put into the page with no source change: %(ruleinforce)s. And an observer played the
rule beside the build over the whole suite: %(showntruth)s. The same observer with one writer left out of its
list (the undo's swap) reported 8 stale paints in three undo tests, so it sees what it is there to see.</p>
<p><b>What you see during a stroke.</b> At the drawing's own size, in an opaque ink: today's pixels. In a
half-transparent ink: within a rounding. On a drawing shown scaled, the pixels along the ink's edge blend a little
differently while the button is down (the open mark is stretched apart from the painting under it), and settle
to today's at the release:</p>
%(finalmid)s
<div class="ask"><b>What I would like your eye on.</b> (1) The refinement is mine, not something you asked for:
a mark's raster at its surface's pixels, shown stretched over a scaled drawing. Its price is one more buffer in
that one situation. If you would rather have the plain stamp and accept the soft strokes and the fringed fill on
scaled drawings, the plan's section 10 says what to change. (2) A half-transparent ink lands within a rounding
of today's, not byte for byte. I counted what the suite draws: of its 153 strokes, in 60 tests, none is on a
drawing shown scaled and one is in a half-transparent ink, in a test that takes no picture and checks its pixels
"within a level". So no reference picture should move at this step. (3) The fix of the last finding (a drawing
redraws what it shows only when its painting changed) is mine too, and outside what you approved. It is one small
unit of the plan, placed just before the stroke becomes a widget over a drawing, and nothing else depends on it:
say so and it comes out, at the price the grey rows of its table show.</div>

<h2>1. On a drawing: the same pixels as today (the first variant: the widget at the drawing's whole box)</h2>
<p>For each of the nine stroke tools, in an opaque and in a half-transparent ink: the same real stroke through
today's path (the glass) and through the prototype, the two paintings compared byte for byte. Painted over a
background, so a wrong composite would show.</p>
%(identity)s
<p>The screen DURING the stroke is identical too in an opaque ink on a drawing at its own size. In a
half-transparent ink it differs by 1 or 2 levels of 255 until the release. On a drawing shown scaled (never the
case in a Draw window) a few dozen pixels at the stroke's edge differ during the stroke.</p>
<p><b>The one difference, a stroke that leaves the drawing and returns.</b> Today the stroke stops at its last
point inside and starts again at its first point back inside. With the hand holding the stroke it follows the
pointer and is cut at the drawing's edge.</p>
%(leaves)s

<h2>1b. The intermediate state of the plan's first run: straight into the drawing, every sampled moment identical</h2>
<p>The plan's first run (units P1 to P5) leaves Draw in this state, so that it changes no picture; unit P6 then
replaces it with section 0. <b>The stroke is laid
straight into the drawing as it goes</b> (as today), not on a sheet laid on the painting at the release: so the
screen during the stroke is today's too, in a half-transparent ink and on a scaled drawing. <b>The pen's outline
and a shape's preview are shown by a small short-lived widget</b> placed on the drawing, not on the glass (section 6).
The same 24 cases, compared at three moments: the painting once landed, the screen in the middle of the stroke,
and the screen at rest after it (where the pen's outline stands).</p>
%(design)s
<p>On the SWCanvas page, which every reference picture is taken on, nothing differs. On the native page the
outline and preview are anti-aliased when the drawing is shown scaled, and a small canvas is anti-aliased by the
browser a little differently from a large one (measured on a blank page with no Fizzygum code: the same
rectangles differ by up to 67 levels of 255 between the browser's two ways of laying them). A Draw window never
scales its drawing.</p>

<h2>2. On a slide</h2>
%(slide1)s
<p>Each mark is a widget cut to what it laid. The eraser's mark lays the page's paper (it covers the blue
rectangle, it removes nothing). The toothpaste's shine reads the page's paper too.</p>

<div class="ask"><b>Point to settle: a mark's grid off a drawing.</b> At pixel ratio 2 a mark can be laid in device
pixels (left) or in the same pixels a drawing uses, one per unit of the page, shown 2 by 2 (right). In device pixels
every pen is half as thick as at ratio 1, and a world saved on one screen shows other sizes on another. I am taking
the right-hand one: the same sizes on every screen, the same look as a drawing.</div>
%(grid)s

<div class="ask"><b>Point to settle: thickness under a resize.</b> A Slides window resized carries its marks with
it, each laid again from its stroke (never a stretched picture). Left: thickness follows the box (my default).
Right: thickness stays as made.</div>
%(resize)s
%(resize2)s
<p>A turned slide: marks made before the turn go with it, strokes made after land under the pointer.</p>
%(turned)s

<h2>3. A fill, and a finger</h2>
<p>The fill off a drawing reads its surface's picture once, floods it with the drawing's own flood, and keeps the
rows it took as a widget of the ink. Here: inside the red ring, then the page's paper round everything (one widget,
with holes). The blue line at the bottom was drawn by a finger: with a tool in hand its drag draws at once.</p>
%(fill)s
%(filltable)s

<h2>4. On the desktop</h2>
%(desktop)s
<div class="ask"><b>Points to look at.</b> (a) A mark on the desktop wears the desktop's shadow, as every loose
widget does. (b) A stroke begun on the desktop and carried over a window shows in front of the window: the mark is
the desktop's newest widget. (c) With a tool in hand a desktop icon is paper: a tap on it draws. (d) A mark dragged
onto a drawing is stamped as any dropped widget is today, with its shadow, and stays yours.</div>
%(desktop2)s

<h2>5. What a press with a tool in hand lands on</h2>
<p>Every 6th pixel of a 1920 by 1040 scene holding a Docs, Sheets, Slides, Dashboards, Draw, panel and patch
window, a floating super toolbar, an open menu and loose widgets. The rule tried: climbing from what is under the
pointer, chrome keeps its press (the answer the editor already asks of title bars, toolbars, menus, handles and
grips), the first container that leaves a child where it is put takes the mark, and a window's edge ends the
climb.</p>
%(census)s
<p>One wart: a slider's knob on a slide keeps its press (it answers as chrome) while the slider's track is paper.</p>

<h2>6. The pen's outline and a shape's preview, without the glass</h2>
<p>Today the glass shows these on its own raster. Without a glass they are shown by one small widget the world
keeps on the surface while there is something to show, the way it keeps the charging ring of a drag: never hit,
never saved or copied, gone when the pointer leaves the surface, the tool is put down or the pointer goes over
chrome. Because it is a child of the surface it is cut at the surface's edge, turns with a turned slide, and sits
behind a window that covers the surface.</p>
%(feedback1)s
%(feedback2)s
<p>A hover move over the desktop with a pen in hand costs 2.5 ms a cycle against 0.5 with an empty hand
(SWCanvas page, ratio 1): the widget is the size of the pen, so only that much is repainted.</p>

<h2>7. Cost: the same stroke at the same size costs the same wherever it is drawn</h2>
%(samesize)s
<p>A stroke costs by the box of what it has laid. Off a drawing the mark's box now grows with the stroke, a chunk
at a time, so a stroke on the desktop costs what the same stroke costs on a drawing (the bold rows against the
first row of each tool). In my first measurement the mark's box was the whole desktop for the length of the
stroke, so every move repainted the screen (the grey rows): that was the 40 to 60 ms. An ellipse costs the same
either way: its drag moves only the small preview, and the shape is laid once, at the release. A mark that is
itself as large as the screen costs by its own size, as a stroke on a drawing that large does today. The mark
left is the same with either box (same box, same pixels on the SWCanvas page; on the native page a
half-transparent ink drawn by the mouse can differ by 2 levels of 255).</p>
<h3>The earlier runs, for the record</h3>
%(cost)s
<p>These count every cycle of the stroke, idle ones included (hence the 0.1 medians), over a stroke 1400 x 500 on
the desktop with the box at the whole desktop.</p>
'''

parts = dict(
    symtable=sym_table(),
    drawingcost=drawing_cost_table(),
    shownkept=shown_kept_table(),
    showntruth=shown_truth_line(),
    ruleinforce=rule_in_force_line(),
    finalfill=img('final-fill-scaled-native.png', 'a fill on a drawing shown scaled, native page, magnified 8 times: today | the simplest form (the old colour shows through in stripes) | the plan') + img('final-fill-scaled-sw.png', 'the same on the SWCanvas page: the simplest form leaves a fringe of the old colour along the edge'),
    finalstrokes=img('final-pencil-scaled-sw.png', 'a pencil stroke on a drawing shown scaled, magnified 8 times: today | the simplest form (softer) | the plan') + img('final-toothpaste-scaled-sw.png', 'a toothpaste stroke, the same three'),
    finalmid=row(img('final-mid-pencil-scaled-sw.png', 'a pencil stroke on a scaled drawing with the button down, magnified 8 times: today | the plan'), img('final-mid-fill-scaled-sw.png', 'a fill, between its press and its release: today | the plan')),
    samesize=samesize_table(),
    identity=identity_table(),
    leaves=row(img('identity-sw@1-PencilTool-leaves-old.png', 'today: the stroke breaks where it leaves'), img('identity-sw@1-PencilTool-leaves-new.png', 'prototype: the stroke follows the pointer, cut at the edge')),
    slide1=row(img('slide-follows-sw@1-made.png', 'SWCanvas page, ratio 1'), img('slide-follows-native@1-made.png', 'native page, ratio 1')),
    grid=row(img('slide-follows-sw@2-made.png', 'ratio 2, a mark laid in DEVICE pixels'), img('slide-logicalgrid-sw@2-made.png', 'ratio 2, a mark laid in the pixels a drawing uses (taken)')),
    resize=row(img('slide-follows-sw@1-larger.png', 'window made larger: thickness follows the box'), img('slide-kept-sw@1-larger.png', 'window made larger: thickness as made')),
    resize2=row(img('slide-follows-sw@1-smaller.png', 'window made smaller: thickness follows the box', 420), img('slide-kept-sw@1-smaller.png', 'window made smaller: thickness as made', 420)),
    turned=row(img('turned-sw@1.png', 'SWCanvas page'), img('turned-native@1.png', 'native page')),
    fill=row(img('slide-fill-finger-sw@1.png', 'SWCanvas page, ratio 1'), img('slide-fill-finger-native@2.png', 'native page, ratio 2 (device grid in this run)')),
    filltable=fill_table(),
    desktop=row(img('desktop-sw@1-made.png', 'three marks on the desktop'), img('desktop-sw@1-moved.png', 'the thin pencil mark picked up by its ink and carried; a press beside its ink lands on the desktop')),
    desktop2=row(img('desktop-sw@1-filled.png', 'a fill inside the ring on the desktop'), img('over-window-sw@1.png', 'a desktop stroke carried over a window'), img('drop-sw@1.png', 'the ring dragged onto a drawing: stamped with its shadow')),
    census=census_table(),
    design=design_table('identity-straight-feedback-widget'),
    feedback1=row(img('feedback-sw@1-slide-ToothpasteTool-3.png', 'the large toothpaste nib resting on a slide'), img('feedback-sw@1-slide-ellipse-mid.png', 'an ellipse in the middle of its drag: the preview'), img('feedback-sw@1-slide-ellipse-after.png', 'after the release: the mark, no preview')),
    feedback2=row(img('feedback-sw@1-slide-over-widget.png', 'over a widget standing on the slide: still paper'), img('feedback-sw@1-desktop.png', 'on the desktop'), img('feedback-sw@1-turned.png', 'on a turned slide'), img('feedback-native@2-slide-PencilTool-3.png', 'native page, ratio 2')),
    cost=cost_table(),
)
open(os.path.join(HERE, 'review.html'), 'w').write(PAGE % parts)
print('wrote', os.path.join(HERE, 'review.html'))

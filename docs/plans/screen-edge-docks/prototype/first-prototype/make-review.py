#!/usr/bin/env python3
# THE REVIEW PAGE of the screen-docks prototype: a local HTML page of the pictures the probes took (out/), copied
# beside it, with the decisions the owner is asked. Written to review/index.html; open it in a browser.
import os, shutil, html
HERE = os.path.dirname(os.path.abspath(__file__))
OUT, REVIEW = os.path.join(HERE, 'out'), os.path.join(HERE, 'review')
os.makedirs(REVIEW, exist_ok=True)

def img(name):
    src = os.path.join(OUT, name + '.png')
    if not os.path.exists(src): raise SystemExit('missing picture: ' + src)
    shutil.copyfile(src, os.path.join(REVIEW, name + '.png'))
    return '<img src="%s.png" alt="">' % name

def one(name, caption): return '<figure>%s<figcaption>%s</figcaption></figure>' % (img(name), caption)
def two(a, ca, b, cb): return '<div class="two">%s%s</div>' % (one(a, ca), one(b, cb))
def link(name): return 'file://' + os.path.join(HERE, 'try', name + '.html')

page = '''<!DOCTYPE html>
<html><head><meta charset="utf-8"><title>Docks at the screen's edge: pictures and decisions</title>
<style>
body { font: 16px/1.5 -apple-system, Helvetica, Arial, sans-serif; color: #222; background: #f6f6f3; margin: 0; }
main { max-width: 1180px; margin: 0 auto; padding: 28px 24px 80px; }
h1 { font-size: 28px; margin: 0 0 6px; } h2 { font-size: 21px; margin: 44px 0 8px; border-top: 1px solid #d5d5cf; padding-top: 22px; }
p, li { max-width: 820px; } .lead { font-size: 18px; }
figure { margin: 14px 0 6px; } figure img { width: 100%; border: 1px solid #bbb; display: block; background: #fff; }
figcaption { font-size: 14px; color: #444; margin-top: 6px; max-width: 820px; }
.two { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; } .two figure { margin-top: 14px; }
table { border-collapse: collapse; margin: 14px 0; width: 100%; } th, td { border: 1px solid #c9c9c2; padding: 8px 10px; vertical-align: top; text-align: left; font-size: 15px; }
th { background: #e9e9e3; } td.pick { background: #eef6e8; } .tag { font-size: 12px; font-weight: 600; color: #2d6a1f; }
.try a { display: inline-block; margin: 4px 10px 4px 0; padding: 7px 12px; background: #fff; border: 1px solid #999; border-radius: 6px; color: #134; text-decoration: none; }
code { background: #ecece6; padding: 1px 4px; border-radius: 3px; font-size: 14px; }
.note { background: #fff8e1; border: 1px solid #e6d58a; padding: 10px 14px; max-width: 820px; }
</style></head><body><main>
<h1>Docks at the screen's edge</h1>
<p class="lead">Survey item 7. Today a window can be docked along an edge of another window. The proposal: the desktop's own edges take docks too, by the same gesture and the same rules. Every picture below is the real product with a prototype patch loaded over today's build. No source file was changed.</p>

<div class="try"><b>Try it yourself</b> (each link opens the product with a toolbox, a text bar, a Slides window and a Docs window ready):<br>
<a href="__TRY0__">Today</a><a href="__TRYA__">Prototype: the desktop makes room</a><a href="__TRYB__">Prototype: a band stands over the edge</a></div>
<p>The gesture: drag a window by its bar (a toolbar by its dotted strip) to a screen edge, hold still for half a second until a blue wash appears, release. To take it back out, drag the band by its strip.</p>

<h2>1. Today</h2>
__TODAY__

<h2>2. The proposal</h2>
__PROPOSAL__

<h2>3. Decision: does the desktop make room, or does the band stand over it?</h2>
__ROOM__

<h2>4. Every edge, several bands</h2>
__EDGES__

<h2>5. A toolbox docked at the screen's edge works for you, wherever you paint</h2>
__PAINTS__

<h2>6. Decision: any window, or toolbars only?</h2>
__ANY__

<h2>7. Decision: a gap to the screen's edge, or flush?</h2>
__INSET__

<h2>8. Out again, and a smaller browser window</h2>
__OUT__

<h2>9. What I need you to decide</h2>
<table>
<tr><th style="width:17%">Question</th><th style="width:38%">My recommendation</th><th style="width:45%">The other choice</th></tr>
<tr><td><b>1. Do the screen's edges take docks?</b></td>
<td class="pick"><span class="tag">RECOMMENDED</span><br><b>Yes.</b> A toolbox parked at a screen edge serves every slide, dashboard and the desktop at once. In the code, docking leaves the window class and becomes something a window and the desktop both use.</td>
<td><b>No.</b> Nothing changes for a person. I would then leave the docking code where it is: moved out with only the window using it, it would be a move, not a unification. Item 7 and the old "desktop-edge docking" backlog line close as declined.</td></tr>
<tr><td><b>2. What does the desktop do about a band?</b></td>
<td class="pick"><span class="tag">RECOMMENDED</span><br><b>It makes room</b> (picture 3, left). Icons, windows, the clock and the bin move over, and move back when the band leaves. Nothing is hidden behind a band. It is the rule a window already follows for its own bands.</td>
<td><b>The band stands over the edge</b> (picture 3, right). Nothing moves when you dock. The band covers what was there: here, the first column of icons.</td></tr>
<tr><td><b>3. What may dock at a screen edge?</b></td>
<td class="pick"><span class="tag">RECOMMENDED</span><br><b>Any window</b>, as on a window's edge today (section 6). One rule in both places. A document becomes a side panel as tall as the screen.</td>
<td><b>Toolbars only.</b> A window held at a screen edge stays a window, as today. Safer against a dock nobody meant, at the cost of a second rule.</td></tr>
<tr><td><b>4. Gap or flush?</b></td>
<td class="pick"><span class="tag">RECOMMENDED</span><br><b>A small gap</b> (8 px, section 7 left), the gap a band keeps inside a window.</td>
<td><b>Flush</b> against the screen's edge (section 7 right): 8 px more room, and the bands' rounded corners meet the screen's corners.</td></tr>
</table>

<h2>10. What the prototype showed about the code</h2>
<ul>
<li>The docking code in the window class (515 lines, 40 methods) is two things: what a <b>host</b> does (offer its edges, keep its bands, place them: 32 methods) and what a <b>band</b> does (measure itself, change side, float away: 7 methods). The one left is a window's own drag rule.</li>
<li>The host's part does not need a window. In the prototype the desktop runs 13 of the host's methods exactly as written for the window, and adds about a dozen short ones of its own (its box, its margins, "I have no view mode", where its bands are kept). The one new piece of work is making room.</li>
<li>The band's own menu rows ("Dock ▸ Right", "Float") and the lift-out by the strip worked on a desktop band with no change.</li>
<li>A band and a window stack as two windows do: the one pressed last is in front. A window can still be dragged over a band.</li>
<li>No test of the suite holds a window at a screen edge long enough to dock: all 687 pass with the prototype loaded and the desktop offering its edges (a control run showed the prototype was live in a test's page).</li>
</ul>
<p class="note"><b>Rough edges of the prototype, which a real change would settle:</b> a band lifted off a screen edge keeps the screen's whole height (section 8); the blue wash is painted under any window lying there (section 6, left); and a dock at the screen edge leaves an undo step that changes nothing (docking on a window leaves none today, and the real change would leave none either). <b>Not tried yet:</b> the gesture by finger (the edge strip is 50 px deep, above the 44 px rule), and saving and loading a desktop that has bands. None of these is a decision for you.</p>
</main></body></html>'''

parts = {
 '__TRY0__': link('try-0-today'), '__TRYA__': link('try-A-the-desktop-makes-room'), '__TRYB__': link('try-B-a-band-stands-over-the-edge'),
 '__TODAY__': one('s1-today-released', 'Today: a toolbox dragged to the left screen edge, held, released. No wash appears and nothing docks. It stays a window where it was let go, here hanging off the bottom of the screen.'),
 '__PROPOSAL__': two('s2-held-at-the-edge', 'Held at the left screen edge for half a second: the wash shows the band it would become, as it does over a window\'s edge today.',
                     's3-docked-room', 'Released: the toolbox is a band along the screen\'s edge. It wears a band\'s look (a light strip to hold it by, no close button).'),
 '__ROOM__': two('s3-docked-room', '<b>The desktop makes room</b> (recommended). The icons and the Slides window moved right by the band\'s width.',
                 's2-docked-over', '<b>The band stands over the edge.</b> Nothing moved. The first column of icons is behind the band.'),
 '__EDGES__': two('s4-two-bands', 'A text bar across the top and the toolbox down the left. The corners follow the rule a window uses: top and bottom bands span, side bands stand between them. The clock moved down.',
                  's6-right-and-bottom', 'The same two at the right and the bottom. The clock and the bin moved in.'),
 '__PAINTS__': one('s8-paints', 'The pencil picked in the docked toolbox, then one stroke on the slide and one on the desktop. A toolbox at the screen\'s edge works for the person, as a floating one does; one docked on a window works for that window only, as today.'),
 '__ANY__': two('t1-a-document-held', 'A Docs window held at the right screen edge: the wash shows a panel as tall as the screen.',
                't1-a-document-docked', 'Released: the document is a side panel. The Slides window, the clock and the bin moved left to make room.')
            + '<p>Why I recommend "any window": it is the rule a window\'s edge follows today, and the half-second hold already guards it. The risk is a dock nobody meant, most likely at the top edge, where a window is often parked. A wrong dock is undone by dragging the band\'s strip back out.</p>',
 '__INSET__': two('s4-two-bands', '<b>A small gap</b> (recommended): 8 px to the screen\'s edge, as a band stands inside a window.',
                  's7-flush', '<b>Flush</b> against the screen\'s edge.'),
 '__OUT__': two('s5-toolbox-lifted-out', 'The toolbox dragged back out by its strip: a window again, and everything moved back. <b>Rough edge:</b> it keeps the band\'s height, taller than the screen. A real change would give it back the size it had before it docked.',
                's9-browser-smaller', 'The browser window made smaller: the bands follow the screen\'s edges.'),
}
for k, v in parts.items():
    assert page.count(k) == 1, k
    page = page.replace(k, v)
open(os.path.join(REVIEW, 'index.html'), 'w').write(page)
print('wrote', os.path.join(REVIEW, 'index.html'))

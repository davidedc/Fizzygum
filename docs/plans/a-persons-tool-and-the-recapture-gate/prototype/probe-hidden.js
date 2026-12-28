'use strict';
// A TOOL BEHIND THE CHEVRON WHOSE CONTENT CHANGES: when its cell shows again, is what its frame shows its content?  exit 0
const L = require('./lib.js');
(async () => { const b = await L.launch(); const p = await L.openPage(b);
  const r = await p.evaluate(async () => { const out = []; if (world.isDevMode) world.toggleDevMode(); world.children.slice().forEach((c) => c.fullDestroy()); await frames(5);
    const words = (c) => { const d = c.data || c.getContext('2d').getImageData(0, 0, c.width, c.height).data; return new Uint32Array(d.buffer, d.byteOffset, d.length / 4); };
    const stale = (cell) => { const m = cell.miniature; if (!m._islandBuffer) return 'no kept picture'; if (m._islandBufferDamageRects) return 'told, waiting'; const a = words(m._islandBuffer), f = words(m._freshRasterForAPicture()); if (a.length !== f.length) return 'another size'; let n = 0; for (let i = 0; i < a.length; i++) if (a[i] !== f[i]) n++; return n + ' px differ'; };
    const tb = new ToolbarWdgt(); const mk = [() => new RectangleWdgt(new Point(120, 70)), () => new RectangleWdgt(new Point(130, 70)), () => new RectangleWdgt(new Point(140, 70)), () => new SimpleTextWdgt('first words of mine'), () => { const f = new FrameWdgt(new SimpleTextWdgt('words in a window')); f._applyExtent(new Point(200, 120)); return f; }, () => new AnalogClockWdgt(), () => new RectangleWdgt(new Point(90, 90))];
    const ws = mk.map((m) => m()); ws.forEach((w) => tb.contents.add(w)); const win = world.openFrameHuggingPayload(tb, new Point(100, 60)); await frames(20); win.setExtent(new Point(260, 300)); await frames(20);
    const cellOf = (w) => { while (!(w instanceof GlassBoxBottomWdgt)) w = w.parent; return w; }; const [text, frame, clock, rect] = [ws[3], ws[4], ws[5], ws[6]];
    const say = (when) => out.push(when + ': ' + [['text', text], ['window', frame], ['clock', clock], ['rectangle', rect]].map(([n, w]) => n + ' ' + (cellOf(w).isVisible ? 'shown' : 'HIDDEN') + ' ' + stale(cellOf(w))).join(' | '));
    say('all shown'); win.setExtent(new Point(130, 200)); await frames(20); say('shortened');
    text.setText('other words, longer than before'); frame.contents.setText('OTHER WORDS'); rect.setColor(new Color(200, 30, 30)); await frames(20); say('changed while hidden');
    win.setExtent(new Point(260, 300)); await frames(20); say('shown again');
    const shot = (c) => { const d = world.worldCanvas.getContext('2d').getImageData(c.left(), c.top(), c.width(), c.height()).data; return Array.from(d); }; const cells = [text, frame, rect].map(cellOf); const a = cells.map(shot); cells.forEach((c) => c.miniature._emptyIslandBuffer ? 0 : (c.miniature._islandBuffer = undefined, c.miniature._fullChanged())); await frames(10); const z = cells.map(shot); out.push('screen of the shown cells against a rebuilt one: ' + a.map((x, i) => x.filter((v, j) => v !== z[i][j]).length).join(' | '));
    return out; });
  console.log(r.join('\n')); console.log('errors:', p.errors.join(' | ') || 'none'); await b.close(); })().catch((e) => { console.log('PROBE FAILED', e.stack); process.exit(0); });

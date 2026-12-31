'use strict';
// A COPY FIRED BEFORE IT JOINS THE WORLD: a slider wired to a text is copied (fullCopy: the copy holds a wire of its
// own onto the SAME text and stands nowhere). A program sets the copy's value while it is an orphan; then adds it to
// the world and sets it again. And a chain: a board holding slider > text > text, copied whole, its copy's slider set
// while the copy is an orphan, then after it is added. What does each text read? On the build CIRCUIT_BUILD names.
const { launch, bootPage, BUILD } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser, {});
    const got = await page.evaluate(async () => {
      const settle = () => new Promise((done) => { let n = 0; const tick = () => (++n > 8 ? done() : requestAnimationFrame(tick)); tick(); });
      const edgesOut = (w) => { const s = world.dataflow.edgesFrom.get(w); let n = 0; if (s) s.forEach((r) => { if (!r.firesOnAnyChange) n += 1; }); return n; };
      const out = {};
      // one wire, onto a text outside the copy
      const s = new SliderWdgt(); world.add(s); s.moveTo(new Point(100, 300));
      const t = new StringWdgt('?'); world.add(t); t.moveTo(new Point(200, 300));
      s.wiring().wireTo(t, 'setText'); await settle();
      const c = s.fullCopy();
      out.oneWire = { asCopied: { text: t.text, copysWires: (c.wires || []).length, copysEdges: edgesOut(c), copyIsOrphan: c.isOrphan() } };
      c.setValue(77); await settle();
      out.oneWire.orphanCopySetTo77 = { text: t.text, copysEdges: edgesOut(c) };
      world.add(c); await settle();
      out.oneWire.copyAdded = { text: t.text, copysEdges: edgesOut(c) };
      c.setValue(78); await settle();
      out.oneWire.addedCopySetTo78 = { text: t.text, copysEdges: edgesOut(c) };
      // a chain inside the copy
      const board = new PanelWdgt(); world.add(board); board.moveTo(new Point(400, 300)); board.setExtent(new Point(300, 120));
      const s1 = new SliderWdgt(); board.add(s1);
      const t1 = new StringWdgt('?'); board.add(t1);
      const t2 = new StringWdgt('?'); board.add(t2);
      s1.wiring().wireTo(t1, 'setText'); t1.wiring().wireTo(t2, 'setText'); await settle();
      const copy = board.fullCopy();
      const parts = (b) => ({ s: b.topWdgtSuchThat((w) => w instanceof SliderWdgt), texts: b.allChildrenTopToBottomSuchThat ? b.allChildrenTopToBottomSuchThat((w) => w instanceof StringWdgt) : b.children.filter((w) => w instanceof StringWdgt) });
      const p = parts(copy); const first = p.s.wires[0].target, second = first.wires[0].target;
      const says = () => first.text + ' > ' + second.text;
      out.chain = { asCopied: says() };
      p.s.setValue(61); await settle();
      out.chain.orphanCopysSliderSetTo61 = { says: says(), edges: [edgesOut(p.s), edgesOut(first)].join('|') };
      world.add(copy); await settle();
      out.chain.copyAdded = { says: says(), edges: [edgesOut(p.s), edgesOut(first)].join('|') };
      p.s.setValue(62); await settle();
      out.chain.addedCopysSliderSetTo62 = { says: says(), edges: [edgesOut(p.s), edgesOut(first)].join('|') };
      out.theOriginalChainSays = t1.text + ' > ' + t2.text;
      return out;
    });
    console.log(JSON.stringify({ build: BUILD, errors, ...got }, null, 1));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });

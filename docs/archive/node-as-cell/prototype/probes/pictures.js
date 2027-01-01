'use strict';
// PICTURES for the owner: the node today beside the stand-in (node-as-cell.js's, installed on the page), a working
// formula and a broken one each. Writes pictures/*.png. No source change.
const { launch, bootPage, shot, path, fs } = require('./lib.js');
const OUT = path.join(__dirname, 'pictures');
fs.mkdirSync(OUT, { recursive: true });
const CLIP = { x: 20, y: 20, width: 470, height: 300 };
async function scene(page, standIn, formula, sliderTo, file) {
  await page.evaluate(async (standIn, formula, sliderTo) => {
    const settle = () => new Promise((done) => { let n = 0; const tick = () => (++n > 8 ? done() : requestAnimationFrame(tick)); tick(); });
    if (standIn && !window.__standInInstalled) {
      window.__standInInstalled = true;
      const engine = world.dataflow;
      const INPUTS = ['in1', 'in2', 'in3', 'in4'];
      const bare = (name) => new RegExp('(?<![\\w$.])' + name + '(?![\\w$])');
      const proto = CalculatingPatchNodeWdgt.prototype;
      proto._commitFormula = function () {
        const source = this.textWidget.text;
        this._committedSource = source;
        // drop the time edges of the formula that was (the engine has no verb for ONE actionless edge: done by hand here)
        for (const t of Object.keys(FormulaCompiler.TIME_SOURCES)) {
          if (!(this._timeEdges && this._timeEdges.has(t))) continue;
          const s = FormulaCompiler.timeSourceFor(t, engine); const outSet = engine.edgesFrom.get(s);
          if (outSet) { outSet.forEach((rec) => { if (rec.consumer === this && !rec.action && !rec.firesOnAnyChange) outSet.delete(rec); }); if (outSet.size === 0) engine.edgesFrom.delete(s); }
          const inSet = engine.edgesTo.get(this); if (inSet) { inSet.delete(s); if (inSet.size === 0) engine.edgesTo.delete(this); }
          engine._notifySubscriberCount(s);
        }
        this._timeEdges = new Set(); this._fn = undefined; this._names = []; this._error = undefined;
        const scanCopy = FormulaCompiler.stripCommentsAndStrings(source);
        if (scanCopy.trim() === '') return;                                   // a blank formula (comments only) holds nothing
        const names = [];
        for (const n of INPUTS) if (bare(n).test(scanCopy)) names.push(n);
        for (const h of Object.keys(FormulaHelpers)) if (bare(h).test(scanCopy)) names.push(h);
        for (const t of Object.keys(FormulaCompiler.TIME_SOURCES)) if (bare(t).test(scanCopy)) names.push(t);
        const wrapper = '(' + names.join(', ') + ') ->\n' + source.split('\n').map((l) => '  ' + l).join('\n');
        try { this._fn = eval(compileFGCode(wrapper, true)); this._names = names; }
        catch (e) { this._error = new SheetError('SYNTAX', (e && e.cause && e.cause.message) || (e && e.message)); return; }
        for (const t of Object.keys(FormulaCompiler.TIME_SOURCES)) if (names.includes(t)) { engine.addEdge(FormulaCompiler.timeSourceFor(t, engine), this); this._timeEdges.add(t); }
      };
      proto._resolve = function (name) {
        if (INPUTS.includes(name)) return this['input' + name.slice(2)];
        if (Object.prototype.hasOwnProperty.call(FormulaHelpers, name)) return FormulaHelpers[name];
        return FormulaCompiler.timeSourceFor(name, engine).dataflowValue();
      };
      proto._show = function (value) { this._shown = value; this.outputTextAreaText._setTextConnector(value === undefined ? '' : value + ''); };
      proto.recalculateOutput = function () {
        window.__compiles = window.__compiles || 0;
        if (this._committedSource !== this.textWidget.text) { this._commitFormula(); window.__compiles += 1; }   // stand-in for a commit on the edit
        if (this._error) return this._show(this._error);
        if (!this._fn) { this.output = undefined; return this._show(undefined); }
        const values = this._names.map((n) => this._resolve(n));
        const poisoned = values.find((v) => v instanceof SheetError);
        if (poisoned) return this._show(poisoned);
        const value = this._fn.apply(this, values);
        this.output = value; this._show(value);
      };
      proto.dataflowNoteError = function (error) { this._show(new SheetError('ERR', error && error.message)); return this.output; };
      // the inputs as they arrive, not forced to a number (a cell reads what it is given)
      for (const k of [1, 2, 3, 4]) proto['setInput' + k] = function (v) { const n = Number(v); this['input' + k] = (typeof v === 'string' && v.trim() !== '' && !Number.isNaN(n)) ? n : v; this.updateTarget(); };


    }
    (window.__made || []).forEach((w) => w.fullDestroy());
    const back = new RectangleWdgt(); back.setColor(new Color(245, 245, 245)); world.add(back); back.setBounds(new Point(20, 20), new Point(470, 300));
    const node = new CalculatingPatchNodeWdgt(formula[0]);
    const frame = new FrameWdgt(node); world.add(frame); frame.setBounds(new Point(40, 40), new Point(260, 250));
    const slider = new SliderWdgt(1, 100, 50, 10); world.add(slider); slider.setBounds(new Point(330, 60), new Point(20, 120));
    const text = new TextWdgt('-'); world.add(text); text.setBounds(new Point(370, 100), new Point(100, 40));
    slider.wiring().wireTo(node, 'setInput1'); node.wiring().wireTo(text, 'setText');
    window.__made = [back, frame, slider, text];
    await settle();
    for (const later of formula.slice(1)) { node.textWidget.setText(later); if (standIn) node.updateTarget(); await settle(); }
    slider.setValue(sliderTo); await settle();
  }, standIn, formula, sliderTo);
  await shot(page, path.join(OUT, file), CLIP);
}
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser, {});
    await scene(page, false, ['# doubles its input\n(in1) -> in1 * 2'], 30, 'today-working.png');
    await scene(page, false, ['# doubles its input\n(in1) -> in1 * 2', '# doubles its input\n(in1) -> in1 *'], 40, 'today-broken.png');
    await scene(page, true, ['# doubles its input\nin1 * 2'], 30, 'proposed-working.png');
    await scene(page, true, ['# doubles its input\nin1 * 2', '# doubles its input\nin1 *'], 40, 'proposed-broken.png');
    await scene(page, true, ['# a colour between red and blue\nmix (new Color 255, 0, 0), (new Color 0, 0, 255)'], 30, 'proposed-helper.png');
    console.log(JSON.stringify({ errors: errors.map((e) => e.slice(0, 140)) }, null, 1));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });

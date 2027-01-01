'use strict';
// A STAND-IN, at run time, on the page (no source change): the calculating node evaluated the way a sheet cell is.
// Its formula is an EXPRESSION; the names in1..in4 bind to its stored inputs, a FormulaHelpers name to the helper,
// seconds/frame to the world's time sources (an edge from the source into the node); it is compiled ONCE when its
// text changes (FormulaCompiler's own scan copy and wrapper shape); a source that does not compile is a SYNTAX error
// value, a throw an ERR one, shown in the output box, and the node's output (what its wire delivers) keeps its last
// good value. What does slider > node > text do then? On the build NODE_CELL_BUILD names.
const { launch, bootPage, BUILD } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const { page, errors } = await bootPage(browser, {});
    const got = await page.evaluate(async () => {
      const settle = () => new Promise((done) => { let n = 0; const tick = () => (++n > 8 ? done() : requestAnimationFrame(tick)); tick(); });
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

      const make = (formula) => {
        const slider = new SliderWdgt(1, 100, 50, 10); world.add(slider);
        const node = formula === undefined ? new CalculatingPatchNodeWdgt() : new CalculatingPatchNodeWdgt(formula);
        world.add(new FrameWdgt(node));
        const text = new TextWdgt('-'); world.add(text);
        slider.wiring().wireTo(node, 'setInput1'); node.wiring().wireTo(text, 'setText');
        return { slider, node, text };
      };
      const read = (c) => ({ output: String(c.node.output), outputBox: c.node.outputTextAreaText.text, text: c.text.text });
      const edit = (c, source) => { c.node.textWidget.setText(source); c.node.updateTarget(); };   // an edit commits: stand-in
      const out = {};
      let c = make('# °C → °F\nMath.round in1 * 9 / 5 + 32'); await settle(); out.anExpressionWithAComment = read(c);
      c.slider.setValue(30); await settle(); out.sliderTo30 = read(c);
      edit(c, 'in1 * 3'); await settle(); out.formulaEdited_noInputNeeded = read(c);
      edit(c, 'in1 *'); await settle(); out.doesNotCompile = read(c);
      c.slider.setValue(40); await settle(); out.doesNotCompile_sliderTo40 = read(c);
      edit(c, 'nothingHere.atAll'); await settle(); out.throws = read(c);
      edit(c, 'in1 + 1'); await settle(); out.healed = read(c);
      edit(c, '"t=" + in1'); await settle(); out.aString = read(c);
      edit(c, 'mix (new Color 255, 0, 0), (new Color 0, 0, 255)'); await settle(); out.aHelper = read(c);
      edit(c, 'half = in1 / 2\nhalf * half'); await settle(); out.twoLines = read(c);
      edit(c, 'in1 + in2'); await settle(); out.anInputNeverGiven = read(c);
      // time: the node ticks by itself
      edit(c, 'frame'); await settle(); const f1 = c.node.output; await settle(); const f2 = c.node.output;
      out.frameTicksByItself = { first: typeof f1, moved: f2 !== f1, timeEdgesIntoTheNode: (engine.edgesTo.get(c.node) || new Set()).size };
      edit(c, 'in1 * 2'); await settle(); const g1 = c.node.output; await settle();
      out.afterTheTimeFormulaIsGone = { output: c.node.output, stillMoving: c.node.output !== g1, edgesIntoTheNode: (engine.edgesTo.get(c.node) || new Set()).size };
      // the default text
      const d = make(undefined); await settle(); d.slider.setValue(20); await settle(); out.defaultText = read(d);
      // a text as input
      const e = make('in1 * 2'); const typed = new TextWdgt('abc'); world.add(typed); typed.wiring().wireTo(e.node, 'setInput1');
      typed.setText('abcd'); await settle(); out.textInputNoNumber = read(e);
      typed.setText('12'); await settle(); out.textInputTwelve = read(e);
      // the cost: 300 changes, each drained
      const f = make('Math.round in1 * 9 / 5 + 32'); await settle(); window.__compiles = 0;
      const t0 = performance.now();
      for (let i = 0; i < 300; i += 1) { f.slider.setValue(1 + (i % 99)); engine.recalculateDataflow(); }
      out.msFor300Recomputes = Math.round(performance.now() - t0); out.compilesInThose300 = window.__compiles;
      return out;
    });
    console.log(JSON.stringify({ build: BUILD, errors: errors.map((e) => e.slice(0, 200)), ...got }, null, 1));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });

'use strict';
// THE NODE AS THE PLAN BUILDS IT: every claim of unit 2, read off a page of the build NODE_CELL_BUILD names.
//   NODE_CELL_BUILD=/abs/Fizzygum-builds/latest node node-as-built.js
const { launch, bootPage, frames, click, fs, path } = require('./lib.js');
(async () => {
  const browser = await launch();
  const out = [];
  const say = (k, v) => { out.push([k, v]); console.log(k.padEnd(74) + ' ' + JSON.stringify(v)); };
  try {
    const { page, errors } = await bootPage(browser);
    const ev = (fn, ...a) => page.evaluate(fn, ...a);
    await ev(() => {
      window.P = {};
      const node = new CalculatingPatchNodeWdgt();
      const win = new FrameWdgt(node);
      world.add(win); win.moveTo(new Point(40, 60)); win.setExtent(new Point(300, 260));
      const sink = new TextWdgt('?'); world.add(sink); sink.moveTo(new Point(400, 60)); sink.setExtent(new Point(160, 40));
      node.wiring().wireTo(sink, 'setText');
      P.node = node; P.win = win; P.sink = sink;
      P.read = () => [P.node.outputTextAreaText.text, String(P.node.output), P.sink.text].join(' | ');
      P.edges = (n) => [world.dataflow.hasEdge(world.dataflow.frameSource(), n), world.dataflow.hasEdge(world.dataflow.secondsSource(), n)].join(',');
      P.stepping = () => [world.steppingWdgts.has(world.dataflow.frameSource()), world.steppingWdgts.has(world.dataflow.secondsSource())].join(',');
    });
    await frames(page, 4);
    say('A a new node, nothing set [box | output | sink]', await ev(() => P.read()));
    await click(page, [900, 600]);
    await ev(() => P.node.setInput1(3)); await frames(page, 4);
    say('A a new node, input 3: empty box, no value', await ev(() => P.read()));
    say('A errors so far', errors.slice());
    await ev(() => P.node.textWidget.setText('# doubled\nin1 * 2')); await frames(page, 4);
    say('B a program sets the text (no caret): in force at once', await ev(() => P.read()));
    // C typing
    await ev(() => world.edit(P.node.textWidget)); await frames(page, 3);
    await page.keyboard.down('Meta'); await page.keyboard.press('a'); await page.keyboard.up('Meta'); await frames(page, 3);
    await page.keyboard.type('in1 + 100'); await frames(page, 4);
    say('C typed in1 + 100, caret still in: the old formula stands', await ev(() => [P.node.textWidget.text, P.read()].join(' || ')));
    await ev(() => P.node.setInput1(5)); await frames(page, 4);
    say('C input 5 while typing: computed by the OLD formula', await ev(() => P.read()));
    await click(page, [900, 600]); await frames(page, 4);
    say('C a click elsewhere ends the edit: the new formula in force, no input moved', await ev(() => P.read()));
    say('O world.caret after the edit ended', await ev(() => String(world.caret)));
    // D Escape
    await ev(() => world.edit(P.node.textWidget)); await frames(page, 3);
    await page.keyboard.down('Meta'); await page.keyboard.press('a'); await page.keyboard.up('Meta'); await frames(page, 3);
    await page.keyboard.type('in1 + 1'); await frames(page, 3);
    say('D typed in1 + 1, before Escape', await ev(() => P.read()));
    await page.keyboard.press('Escape'); await frames(page, 4);
    say('D after Escape [text || read || caret]', await ev(() => [P.node.textWidget.text, P.read(), String(world.caret)].join(' || ')));
    // K undo from outside
    await ev(() => P.node.textWidget.undo()); await frames(page, 4);
    say('K undo from outside the box (no caret) [text || read]', await ev(() => [P.node.textWidget.text, P.read()].join(' || ')));
    // E syntax
    await ev(() => P.node.textWidget.setText('in1 +* 2')); await frames(page, 4);
    say('E a text that does not compile: badge, output and sink keep', await ev(() => P.read()));
    await ev(() => P.node.setInput1(9)); await frames(page, 4);
    say('E input 9 under a broken formula', await ev(() => P.read()));
    const before = errors.length;
    await ev(() => P.node.textWidget.setText('nope.x + in1')); await frames(page, 4);
    say('F a formula that throws: #ERR, output and sink keep', await ev(() => P.read()));
    say('F what the console said', errors.slice(before).map((e) => e.slice(0, 90)));
    await ev(() => P.node.textWidget.setText('@input1 + 1')); await frames(page, 4);
    say('G @ is the node: @input1 + 1 with input 9', await ev(() => P.read()));
    await ev(() => P.node.textWidget.setText('(mix (new Color 0, 0, 0), (new Color 200, 100, 50)).toString()')); await frames(page, 4);
    say('G a helper name (mix)', await ev(() => P.read()));
    await ev(() => P.node.textWidget.setText('   ')); await frames(page, 4);
    say('G a blank text: empty box, output and sink keep', await ev(() => P.read()));
    // H time
    await ev(() => P.node.textWidget.setText('frame')); await frames(page, 3);
    const f1 = await ev(() => P.node.output); await frames(page, 5); const f2 = await ev(() => P.node.output);
    say('H frame: [edges frame,seconds | stepping frame,seconds | ticks]', await ev((a, b) => [P.edges(P.node), P.stepping(), b > a].join(' | '), f1, f2));
    // I copy
    await ev(() => { P.copy = P.win.fullCopy(); P.copyNode = P.copy.contents; }); await frames(page, 2);
    say('I a copy not yet added: [edges | holds a formula of its own]', await ev(() => [P.edges(P.copyNode), Object.prototype.hasOwnProperty.call(P.copyNode, '_formula')].join(' | ')));
    await ev(() => { world.add(P.copy); P.copy.moveTo(new Point(40, 340)); }); await frames(page, 3);
    const c1 = await ev(() => P.copyNode.output); await frames(page, 5); const c2 = await ev(() => P.copyNode.output);
    say('I the copy added: [edges | ticks | box is its number]', await ev((a, b) => [P.edges(P.copyNode), b > a, P.copyNode.outputTextAreaText.text === String(P.copyNode.output)].join(' | '), c1, c2));
    // J load
    say('J why a window wired to a widget outside it is not saved', await ev(() => { try { P.win.serialize(); return 'saved'; } catch (e) { return String(e.message || e).slice(0, 200); } }));
    await ev(() => { const n = new CalculatingPatchNodeWdgt('frame'); P.lone = new FrameWdgt(n); world.add(P.lone); P.lone.moveTo(new Point(420, 340)); P.lone.setExtent(new Point(300, 220)); });
    await frames(page, 3);
    await ev(() => { P.loaded = world.deserialize(P.lone.serialize()); P.loadedNode = P.loaded.contents; P.lone.fullDestroy(); });
    say('J a loaded window not yet added: [edges | own formula]', await ev(() => [P.edges(P.loadedNode), Object.prototype.hasOwnProperty.call(P.loadedNode, '_formula')].join(' | ')));
    await ev(() => { world.add(P.loaded); P.loaded.moveTo(new Point(420, 340)); }); await frames(page, 3);
    const l1 = await ev(() => P.loadedNode.output); await frames(page, 5); const l2 = await ev(() => P.loadedNode.output);
    say('J the loaded one added: [edges | ticks]', await ev((a, b) => [P.edges(P.loadedNode), b > a].join(' | '), l1, l2));
    await ev(() => { P.copy.fullDestroy(); P.loaded.fullDestroy(); }); await frames(page, 3);
    say('P copy and loaded destroyed: [their edges | stepping]', await ev(() => [P.edges(P.copyNode), P.edges(P.loadedNode), P.stepping()].join(' | ')));
    await ev(() => P.node.textWidget.setText('seconds - seconds + in1')); await frames(page, 3);
    say('H frame replaced by seconds: [edges | stepping | read]', await ev(() => [P.edges(P.node), P.stepping(), P.read()].join(' | ')));
    await ev(() => P.node.textWidget.setText('in1')); await frames(page, 3);
    say('H no time name: [edges | stepping | read]', await ev(() => [P.edges(P.node), P.stepping(), P.read()].join(' | ')));
    // L a wire into the formula box
    await ev(() => { P.src = new TextWdgt('in1 * 3'); world.add(P.src); P.src.moveTo(new Point(600, 60)); P.src.setExtent(new Point(200, 40)); P.src.wiring().wireTo(P.node.textWidget, 'setText'); });
    await frames(page, 4);
    say('L a text wired into the formula box (the offer of a new wire): [formula text || read]', await ev(() => [P.node.textWidget.text, P.read()].join(' || ')));
    await ev(() => P.src.setText('in1 * 4')); await frames(page, 4);
    say('L the driving text changes: committed inside the pass', await ev(() => [P.node.textWidget.text, P.read()].join(' || ')));
    await ev(() => P.src.setText('frame * 0 + in1')); await frames(page, 4);
    say('L driven to a time formula inside a pass: [edges | stepping | read]', await ev(() => [P.edges(P.node), P.stepping(), P.read()].join(' | ')));
    await ev(() => P.src.setText('in1')); await frames(page, 4);
    say('L driven back: [edges | stepping | read]', await ev(() => [P.edges(P.node), P.stepping(), P.read()].join(' | ')));
    // M grab while editing: stopEditing bare
    await ev(() => { P.src.fullDestroy(); world.edit(P.node.textWidget); }); await frames(page, 3);
    await page.keyboard.down('Meta'); await page.keyboard.press('a'); await page.keyboard.up('Meta'); await frames(page, 2);
    await page.keyboard.type('in1 - 1'); await frames(page, 3);
    await ev(() => world.stopEditing()); await frames(page, 4);
    say('M a bare stopEditing (a grab, a put-away): committed', await ev(() => P.read()));
    // N the converter
    await ev(async () => { await world.parts.ensureAllLoaded(['example-degrees-converter']); P.conv = (new DegreesConverterApp).buildWindow(); }); await frames(page, 6);
    say('N the converter as built [C slider | C text | F text | F slider]', await ev(() => { const c = P.conv.contents.contents; const s = c.children.filter((e) => e instanceof SliderWdgt).sort((a, b) => a.left() - b.left()); const t = c.children.filter((e) => e instanceof TextWdgt && e.isEditable).sort((a, b) => a.left() - b.left()); P.cs = s; P.ct = t; return [s[0].value, t[0].text, t[1].text, s[1].value].join(' | '); }));
    await ev(() => P.cs[0].setValue(30)); await frames(page, 6);
    say('N C slider set to 30', await ev(() => [P.cs[0].value, P.ct[0].text, P.ct[1].text, P.cs[1].value].join(' | ')));
    await ev(() => { P.conv.fullDestroy(); P.win.fullDestroy(); P.sink.fullDestroy(); }); await frames(page, 3);
    say('P everything destroyed: stepping', await ev(() => P.stepping()));
    say('errors in the whole run', errors.map((e) => e.slice(0, 110)));
    fs.mkdirSync(path.join(__dirname, 'results'), { recursive: true });
    fs.writeFileSync(path.join(__dirname, 'results', 'node-as-built.json'), JSON.stringify(out, null, 1));
  } finally { await browser.close(); }
})().catch((e) => { console.error('PROBE FAILED', e); process.exit(1); });

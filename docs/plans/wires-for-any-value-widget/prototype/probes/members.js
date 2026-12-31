'use strict';
// What members does a text, a slider, a rectangle and a switch answer, on the build WIRES_BUILD names?
// Prints one JSON object: for each class, every key reachable from an instance through its prototype chain
// (own and inherited, enumerable or not), sorted; plus the class's superclass name. Two runs (the base build, the
// unit's build) are compared by members-diff below.
//   WIRES_BUILD=/abs/Fizzygum-builds/latest node members.js > out.json
const { launch, bootPage } = require('./lib.js');
(async () => {
  const browser = await launch();
  try {
    const booted = await bootPage(browser, {});
    const page = booted.page || booted;
    const got = await page.evaluate(() => {
      const keysOf = (o) => { const s = new Set(); for (let p = o; p && p !== Object.prototype; p = Object.getPrototypeOf(p)) for (const k of Object.getOwnPropertyNames(p)) s.add(k); return [...s].sort(); };
      const out = {};
      const make = { StringWdgt: () => new StringWdgt('x'), SliderWdgt: () => new SliderWdgt(), RectangleWdgt: () => new RectangleWdgt(),
        ToggleButtonWdgt: () => new ToggleButtonWdgt(new SimpleButtonWdgt({ face: 'a' }), new SimpleButtonWdgt({ face: 'b' })), SimpleTextWdgt: () => new SimpleTextWdgt('x') };
      for (const name of Object.keys(make)) {
        const w = make[name]();
        out[name] = { superclass: Object.getPrototypeOf(window[name].prototype).constructor.name, keys: keysOf(w) };
        w.fullDestroy && w.fullDestroy();
      }
      out.classes = { ControllerWdgt: typeof ControllerWdgt !== 'undefined', Wiring: typeof Wiring !== 'undefined' };
      return out;
    });
    console.log(JSON.stringify(got));
  } finally { await browser.close(); }
})().catch((e) => { console.error(e); process.exit(1); });

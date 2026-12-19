'use strict';
// Does the browser anti-alias the same rectangles the same way on a large canvas and on a small one?
// The same 1x1 rectangles under a 1.37 scale, laid (a) on a 548x411 canvas, (b) on a small canvas whose
// origin is moved by whole pixels. No Fizzygum code: a blank page.
const puppeteer = require('puppeteer');
(async () => {
  const browser = await puppeteer.launch({ headless: 'new' });
  const page = await browser.newPage();
  await page.setContent('<html><body></body></html>');
  const result = await page.evaluate(() => {
    const scale = 548 / 400;
    const rects = [];
    for (let c = 0; c < 4; c++) { rects.push([238 + c, 143]); rects.push([238 + c, 146]); }
    for (let r = 1; r < 3; r++) { rects.push([238, 143 + r]); rects.push([241, 143 + r]); }
    const lay = (w, h, dx, dy, opts) => {
      const canvas = document.createElement('canvas'); canvas.width = w; canvas.height = h;
      const context = canvas.getContext('2d', opts);
      context.setTransform(scale, 0, 0, scale, -dx, -dy);
      context.fillStyle = 'rgb(47,91,234)';
      for (const [x, y] of rects) context.fillRect(x, y, 1, 1);
      return context;
    };
    const left = Math.floor(238 * scale), top = Math.floor(143 * scale), w = Math.ceil(242 * scale) - left, h = Math.ceil(147 * scale) - top;
    const compare = (optsBig, optsSmall) => {
      const big = lay(548, 411, 0, 0, optsBig).getImageData(left, top, w, h).data;
      const small = lay(w, h, left, top, optsSmall).getImageData(0, 0, w, h).data;
      let differing = 0, max = 0;
      for (let i = 3; i < big.length; i += 4) { const d = Math.abs(big[i] - small[i]); if (d) differing++; if (d > max) max = d; }
      return { box: [w, h], differing, maxAlphaDifference: max };
    };
    return {
      'large as the browser chooses, small as the browser chooses': compare(undefined, undefined),
      'both asked for the software path (willReadFrequently)': compare({ willReadFrequently: true }, { willReadFrequently: true }),
      'large asked for the software path, small as the browser chooses': compare({ willReadFrequently: true }, undefined),
    };
  });
  console.log(JSON.stringify(result, null, 1));
  await browser.close();
})();

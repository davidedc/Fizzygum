'use strict';
// crop.js IN.png OUT.png x y w h [scale] -- a crop of a picture, enlarged by an integer factor, to look at
const fs = require('fs');
const { decodePNG, encodeRGBPreviewPNG } = require('../../scripts/lib/png.js');
const [inp, out, X, Y, W, H, S] = process.argv.slice(2);
const x0 = +X, y0 = +Y, w = +W, h = +H, s = +(S || 2);
const A = decodePNG(fs.readFileSync(inp));
const buf = Buffer.alloc(w * s * h * s * 4);
for (let y = 0; y < h * s; y++) for (let x = 0; x < w * s; x++) {
  const si = ((y0 + Math.floor(y / s)) * A.width + (x0 + Math.floor(x / s))) * 4, di = (y * w * s + x) * 4;
  for (let k = 0; k < 4; k++) buf[di + k] = A.data[si + k];
}
fs.writeFileSync(out, encodeRGBPreviewPNG(w * s, h * s, buf));
console.log('wrote', out, (w * s) + 'x' + (h * s));

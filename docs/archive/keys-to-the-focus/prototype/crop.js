'use strict';
// crop.js IN.png OUT.png x y w h [scale] -- a crop of a picture, enlarged by an integer factor, to look at
// It loads the tests repository's PNG decoder: it finds Fizzygum-tests above it, or beside a folder above it.
const fs = require('fs'), path = require('path');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) { for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'png.js'))) return c; } throw new Error('no Fizzygum-tests above this folder'); })();
const { decodePNG, encodeRGBPreviewPNG } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'png.js'));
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

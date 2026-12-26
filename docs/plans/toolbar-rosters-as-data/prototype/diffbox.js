// diffbox.js <obtained.png> <reference.png> [out.png] — prints the box of differing pixels and writes a side-by-side crop
const fs = require('fs'), path = require('path');
const TESTS_REPO = (() => { for (let d = __dirname; d !== path.dirname(d); d = path.dirname(d)) for (const c of [d, path.join(d, 'Fizzygum-tests')]) if (fs.existsSync(path.join(c, 'scripts', 'lib', 'png.js'))) return c; throw new Error('no Fizzygum-tests found above ' + __dirname); })();
const { decodePNG, encodeRGBPreviewPNG } = require(path.join(TESTS_REPO, 'scripts', 'lib', 'png.js'));
const [a, b, out] = process.argv.slice(2);
const A = decodePNG(fs.readFileSync(a)), B = decodePNG(fs.readFileSync(b));
if (A.width !== B.width || A.height !== B.height) { console.log('sizes differ', A.width, A.height, B.width, B.height); process.exit(0); }
let x0 = 1e9, y0 = 1e9, x1 = -1, y1 = -1, n = 0;
for (let y = 0; y < A.height; y++) for (let x = 0; x < A.width; x++) { const i = (y * A.width + x) * 4;
  if (A.data[i] !== B.data[i] || A.data[i + 1] !== B.data[i + 1] || A.data[i + 2] !== B.data[i + 2]) { n++; if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; } }
console.log('differing px', n, 'box', x0, y0, x1, y1, 'of', A.width, A.height);
if (out && n) { const pad = 12; const cx0 = Math.max(0, x0 - pad), cy0 = Math.max(0, y0 - pad), cx1 = Math.min(A.width - 1, x1 + pad), cy1 = Math.min(A.height - 1, y1 + pad);
  const w = cx1 - cx0 + 1, h = cy1 - cy0 + 1; const O = { width: w * 2 + 8, height: h, data: new Uint8Array((w * 2 + 8) * h * 4) };
  for (let y = 0; y < h; y++) for (let x = 0; x < w * 2 + 8; x++) { const o = (y * O.width + x) * 4; let src, sx;
    if (x < w) { src = B; sx = x; } else if (x < w + 8) { O.data[o] = 255; O.data[o + 1] = 0; O.data[o + 2] = 255; O.data[o + 3] = 255; continue; } else { src = A; sx = x - w - 8; }
    const i = ((y + cy0) * A.width + sx + cx0) * 4; O.data[o] = src.data[i]; O.data[o + 1] = src.data[i + 1]; O.data[o + 2] = src.data[i + 2]; O.data[o + 3] = 255; }
  fs.writeFileSync(out, encodeRGBPreviewPNG(O.width, O.height, O.data)); console.log('wrote', out, w * 2 + 8, 'x', h, '(reference left, obtained right)'); }

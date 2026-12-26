'use strict';
// pngdiff.js A.png B.png [outPrefix] — where two pictures differ: count, box, clusters; optional crops.
const fs = require('fs'), path = require('path');
const { decodePNG, encodeRGBPreviewPNG } = require('../../scripts/lib/png.js');
const { changeMask, connectedComponents } = require('../../scripts/lib/imgdiff.js');
const [a, b, out] = process.argv.slice(2);
const A = decodePNG(fs.readFileSync(a)), B = decodePNG(fs.readFileSync(b));
const m = changeMask(A, B);
const keys = Object.keys(m).filter(k => !['mask', 'dmap'].includes(k));
const o = {}; keys.forEach(k => o[k] = m[k]);
console.log(path.basename(a).slice(0, 70), JSON.stringify(o));
if (out && m.changed) {
  const bb = m.bbox || { x0: m.minx, y0: m.miny, x1: m.maxx, y1: m.maxy };
  const pad = 30, x0 = Math.max(0, (bb.x0 ?? bb.minx) - pad), y0 = Math.max(0, (bb.y0 ?? bb.miny) - pad);
  const x1 = Math.min(A.width - 1, (bb.x1 ?? bb.maxx) + pad), y1 = Math.min(A.height - 1, (bb.y1 ?? bb.maxy) + pad);
  const W = x1 - x0 + 1, H = y1 - y0 + 1;
  for (const [img, tag] of [[A, 'a'], [B, 'b']]) {
    const buf = Buffer.alloc(W * H * 4);
    for (let y = 0; y < H; y++) for (let x = 0; x < W * 4; x++) buf[y * W * 4 + x] = img.data[((y0 + y) * img.width + x0) * 4 + x];
    fs.writeFileSync(`${out}-${tag}.png`, encodeRGBPreviewPNG(W, H, buf));
  }
  console.log('  crops:', `${out}-a.png`, `${out}-b.png`, `${W}x${H} at ${x0},${y0}`);
}

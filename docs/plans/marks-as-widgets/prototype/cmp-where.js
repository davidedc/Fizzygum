'use strict';
// Where two PNGs of one size differ: the box, and the differing pixels as rows of text.
const fs = require('fs'), path = require('path');
const { decodePNG } = require(path.join(__dirname, '..', '..', 'scripts', 'lib', 'png.js'));
const A = decodePNG(fs.readFileSync(process.argv[2])), B = decodePNG(fs.readFileSync(process.argv[3]));
let l = 1e9, t = 1e9, r = -1, b = -1; const pts = [];
for (let y = 0; y < A.height; y++) for (let x = 0; x < A.width; x++) { const i = (y * A.width + x) * 4; let d = 0; for (let k = 0; k < 4; k++) d = Math.max(d, Math.abs(A.data[i + k] - B.data[i + k])); if (d) { pts.push([x, y]); l = Math.min(l, x); r = Math.max(r, x); t = Math.min(t, y); b = Math.max(b, y); } }
console.log(`${A.width}x${A.height}: ${pts.length} px differ, box [${l}..${r}, ${t}..${b}]`);
// clusters by 40-px cells
const cells = {}; for (const [x, y] of pts) { const k = Math.floor(x / 40) * 40 + ',' + Math.floor(y / 40) * 40; cells[k] = (cells[k] || 0) + 1; }
console.log(Object.entries(cells).map(([k, n]) => k + ':' + n).join('  '));
const px = (P, x, y) => { const i = (y * P.width + x) * 4; return [P.data[i], P.data[i + 1], P.data[i + 2], P.data[i + 3]].join(','); };
for (const [x, y] of pts.slice(0, 6)) console.log(`   (${x},${y})  grown ${px(A, x, y)}   was ${px(B, x, y)}`);

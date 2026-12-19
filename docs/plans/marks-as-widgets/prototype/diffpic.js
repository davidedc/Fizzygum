'use strict';
// node diffpic.js a.png b.png out.png : where two pictures differ (white = same, red = differs, darker = more)
const fs = require('fs'), path = require('path');
const { decodePNG } = require(path.join(__dirname, '..', '..', 'scripts', 'lib', 'png.js'));
const puppeteer = require('puppeteer');
const [a, b, out] = process.argv.slice(2);
const A = decodePNG(fs.readFileSync(a)), B = decodePNG(fs.readFileSync(b));
const da = A.data || A.rgba || A.pixels, db = B.data || B.rgba || B.pixels;
let n = 0, minX = 1e9, minY = 1e9, maxX = -1, maxY = -1; const hist = {};
const rows = [];
for (let y = 0; y < A.height; y++) for (let x = 0; x < A.width; x++) { const i = (y * A.width + x) * 4; let d = 0; for (let c = 0; c < 4; c++) d = Math.max(d, Math.abs(da[i + c] - db[i + c])); if (d) { n++; minX = Math.min(minX, x); maxX = Math.max(maxX, x); minY = Math.min(minY, y); maxY = Math.max(maxY, y); const k = d <= 2 ? '1-2' : d <= 8 ? '3-8' : d <= 32 ? '9-32' : '33+'; hist[k] = (hist[k] || 0) + 1; if (d > 8) rows.push([x, y, d]); } }
console.log(JSON.stringify({ size: [A.width, A.height], differing: n, box: [minX, minY, maxX, maxY], hist, sampleOver8: rows.slice(0, 12) }));

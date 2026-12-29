#!/usr/bin/env node
// crop-replaced-references.js -- LOOK at what a capture replaced, cropped to what changed. For every reference
// picture git sees deleted in the tests repository's working tree (a capture replaces a picture by one of another
// name: its hash is in the name), it finds the picture of the same test, shot, density and pointer that git sees
// added, and writes ONE picture of the two side by side, cropped to the box of the pixels that differ (thirty pixels
// around it): the old on the left of the magenta bar, the new on the right.
//   node crop-replaced-references.js --out=/abs/dir [--tests-repo=/abs/Fizzygum-tests] [--dpr=1] [--pointer=mouse|finger]
// Run it AFTER a capture and BEFORE the commit (the old picture is read from git's HEAD). It prints one line a shot:
// how many pixels differ and the box. Open the pictures it writes and read them against what the unit says moves.
const fs = require('fs'), path = require('path'), { execFileSync } = require('child_process');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
let repo = arg('tests-repo', '');
if (!repo) { repo = __dirname; while (!fs.existsSync(path.join(repo, 'Fizzygum-tests', 'scripts', 'lib', 'png.js'))) { const up = path.dirname(repo); if (up === repo) throw new Error('no Fizzygum-tests beside any folder above ' + __dirname + ' (give --tests-repo=)'); repo = up; } repo = path.join(repo, 'Fizzygum-tests'); }
const out = arg('out', ''), dpr = arg('dpr', '1'), pointer = arg('pointer', 'mouse');
if (!out) { console.log('usage: node crop-replaced-references.js --out=/abs/dir [--tests-repo=/abs/Fizzygum-tests] [--dpr=1] [--pointer=mouse|finger]'); process.exit(2); }
const { decodePNG, encodeRGBPreviewPNG } = require(path.join(repo, 'scripts', 'lib', 'png.js'));
fs.mkdirSync(out, { recursive: true });
const RE = /^tests\/(SystemTest_[A-Za-z0-9]+)\/automation-assets\/.*\/ceilPixRatio_(\d+)\/(finger\/)?\1_(image_\d+)-automatorV[0-9_]+-dataHash([0-9a-f]+)\.png$/;
const status = execFileSync('git', ['-C', repo, 'status', '--porcelain', '--untracked-files=all', '--', 'tests'], { encoding: 'utf8', maxBuffer: 256 * 1024 * 1024 });
const gone = new Map(), added = new Map();
for (const line of status.split('\n')) {
  if (!line.endsWith('.png')) continue;
  const code = line.slice(0, 2), file = line.slice(3), m = RE.exec(file);
  if (!m || m[2] !== dpr || (m[3] ? 'finger' : 'mouse') !== pointer) continue;
  const key = m[1] + ' ' + m[4];
  if (code.includes('D')) gone.set(key, file); else if (code === '??' || code.includes('A')) added.set(key, file);
}
let shots = 0;
for (const [key, newFile] of [...added].sort()) {
  const oldFile = gone.get(key);
  if (!oldFile) { console.log(key + ': a new picture, with none before it'); continue; }
  const A = decodePNG(execFileSync('git', ['-C', repo, 'show', 'HEAD:' + oldFile], { maxBuffer: 256 * 1024 * 1024 })), B = decodePNG(fs.readFileSync(path.join(repo, newFile)));
  if (A.width !== B.width || A.height !== B.height) { console.log(key + ': the sizes differ, ' + A.width + 'x' + A.height + ' and ' + B.width + 'x' + B.height); continue; }
  let x0 = A.width, y0 = A.height, x1 = -1, y1 = -1, changed = 0;
  for (let y = 0; y < A.height; y++) for (let x = 0; x < A.width; x++) {
    const i = (y * A.width + x) * 4;
    if (A.data[i] !== B.data[i] || A.data[i + 1] !== B.data[i + 1] || A.data[i + 2] !== B.data[i + 2] || A.data[i + 3] !== B.data[i + 3]) { changed++; if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
  }
  if (!changed) { console.log(key + ': no pixel differs'); continue; }
  const pad = 30; x0 = Math.max(0, x0 - pad); y0 = Math.max(0, y0 - pad); x1 = Math.min(A.width - 1, x1 + pad); y1 = Math.min(A.height - 1, y1 + pad);
  const w = x1 - x0 + 1, h = y1 - y0 + 1, gap = 12, W = w * 2 + gap;
  const both = Buffer.alloc(W * h * 4, 255);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
    const s = ((y + y0) * A.width + (x + x0)) * 4;
    for (let c = 0; c < 4; c++) { both[(y * W + x) * 4 + c] = A.data[s + c]; both[(y * W + x + w + gap) * 4 + c] = B.data[s + c]; }
  }
  for (let y = 0; y < h; y++) for (let x = w; x < w + gap; x++) { const o = (y * W + x) * 4; both[o] = 255; both[o + 1] = 0; both[o + 2] = 255; both[o + 3] = 255; }
  fs.writeFileSync(path.join(out, key.replace(' ', '_') + '.png'), encodeRGBPreviewPNG(W, h, both));
  console.log(key + ': ' + changed + ' px differ, box ' + x0 + ',' + y0 + ' ' + w + 'x' + h);
  shots++;
}
console.log(shots + ' replaced picture(s) written to ' + out + ' (dpr ' + dpr + ', ' + pointer + ')');

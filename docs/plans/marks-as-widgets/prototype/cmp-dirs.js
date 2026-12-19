'use strict';
// Compare every PNG of one folder with the PNG of the same name in another, pixel by pixel.
//   node .scratch/marks-as-widgets/cmp-dirs.js <dirA> <dirB>
const fs = require('fs'), path = require('path');
const { decodePNG } = require(path.join(__dirname, '..', '..', 'scripts', 'lib', 'png.js'));
const [a, b] = process.argv.slice(2);
let same = 0, differ = 0, missing = 0;
for (const f of fs.readdirSync(a).filter((f) => f.endsWith('.png')).sort()) {
  const pb = path.join(b, f);
  if (!fs.existsSync(pb)) { missing++; console.log('   no twin: ' + f); continue; }
  const A = decodePNG(fs.readFileSync(path.join(a, f))), B = decodePNG(fs.readFileSync(pb));
  if (A.width !== B.width || A.height !== B.height) { differ++; console.log(`   OTHER SIZE ${f}: ${A.width}x${A.height} / ${B.width}x${B.height}`); continue; }
  let n = 0, max = 0;
  for (let i = 0; i < A.data.length; i += 4) { let d = 0; for (let k = 0; k < 4; k++) d = Math.max(d, Math.abs(A.data[i + k] - B.data[i + k])); if (d) { n++; max = Math.max(max, d); } }
  if (n) { differ++; console.log(`   DIFFERS ${f}: ${n} px, max ${max}`); } else same++;
}
console.log(`same: ${same}, differ: ${differ}, no twin: ${missing}`);

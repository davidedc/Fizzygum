'use strict';
// THE PAGES TO TRY "THE DESKTOP'S EDGES TAKE DOCKS" BY HAND: today's built product page (index.html, read where the
// build put it, never copied or changed) wrapped in a page of this folder that (1) points every relative URL at the
// build (<base href>), (2) loads every part at boot, (3) runs screen-dock-plant.js with a variant, before the boot
// bundle, and (4) opens a small scene to try the gesture on (try-scene.js). Open a written file in a browser.
//   node make-try.js [--build=/abs/Fizzygum-builds/latest]
const path = require('path'), fs = require('fs');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const BUILD = arg('build', path.resolve(__dirname, '..', '..', '..', 'Fizzygum-builds', 'latest'));
const VARIANTS = {
  'try-0-today': undefined,
  'try-A-the-desktop-makes-room': { inset: 'theme', room: 'makeRoom', offer: 'anywhere' },
  'try-B-a-band-stands-over-the-edge': { inset: 'theme', room: 'none', offer: 'anywhere' },
};
const src = fs.readFileSync(path.join(BUILD, 'index.html'), 'utf8');
const one = (s, a) => { if (s.split(a).length !== 2) throw new Error('anchor not found once: ' + a); };
const A1 = '<head>', A2 = 'window.FIZZYGUM_EAGER_ALL_PARTS = false;', A3 = '<script type="text/javascript" src="js/fizzygum-boot-native-min.js"></script>';
[A1, A2, A3].forEach((a) => one(src, a));
fs.mkdirSync(path.join(__dirname, 'try'), { recursive: true });
const tag = (file) => '<script type="text/javascript" src="file://' + path.join(__dirname, file) + '"></script>';
for (const name of Object.keys(VARIANTS)) {
  const opts = VARIANTS[name];
  const plant = opts ? '<script type="text/javascript">window.SCREEN_DOCK_OPTS = ' + JSON.stringify(opts) + ';</script>\n\t\t' + tag('screen-dock-plant.js') + '\n\t\t' : '';
  const html = src
    .replace(A1, '<head>\n\t\t<base href="file://' + BUILD + '/">')
    .replace(A2, 'window.FIZZYGUM_EAGER_ALL_PARTS = true;')
    .replace(A3, plant + tag('try-scene.js') + '\n\t\t' + A3)
    .replace('<title>Fizzygum</title>', '<title>Fizzygum, ' + name + '</title>');
  fs.writeFileSync(path.join(__dirname, 'try', name + '.html'), html);
  console.log('wrote try/' + name + '.html');
}

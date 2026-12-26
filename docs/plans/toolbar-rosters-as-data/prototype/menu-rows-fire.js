#!/usr/bin/env node
// menu-rows-fire.js -- EACH OF THE FIVE DEMO-MENU ROWS THAT MAKE A PRODUCT IS FIRED BY THE MENU SWEEP, AND HELD BY IT.
// No SystemTest opens the demo menus: the menu sweep (scripts/menu-click-sweep-headless.js, the `menusweep` leg) is
// what fires their rows. The sweep counts DISTINCT (receiver class, action) pairs, and the five rows share one action
// (DemoMenus.createProduct), so its count cannot say that each of the five was fired. This plays the sweep once under
// each of five plants (the --prelude rail: no source change, no build), each making createProduct THROW for ONE
// product's name, and expects the sweep to FAIL under each, naming the planted throw. A plant under which the sweep
// passes is a row the sweep does not fire.
//   node menu-rows-fire.js [--tests-repo=/abs/Fizzygum-tests]
// Exit 0: every plant applied and failed the sweep. Exit 1 otherwise. (The control, the sweep with no plant, is the
// unit's own `menusweep` leg.)
const fs = require('fs'), os = require('os'), path = require('path'), { spawn } = require('child_process');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
let repo = arg('tests-repo', '');
if (!repo) { repo = __dirname; while (!fs.existsSync(path.join(repo, 'Fizzygum-tests', 'scripts', 'menu-click-sweep-headless.js'))) { const up = path.dirname(repo); if (up === repo) throw new Error('no Fizzygum-tests beside any folder above ' + __dirname + ' (give --tests-repo=)'); repo = up; } repo = path.join(repo, 'Fizzygum-tests'); }
const PRODUCTS = ['calculating node', 'slider node', 'empty window', 'external link', 'link to video'];
const plantText = (name) => `;(function () {
  var t = setInterval(function () {
    if (typeof DemoMenus === 'undefined' || !DemoMenus.prototype.createProduct) return;
    clearInterval(t);
    var real = DemoMenus.prototype.createProduct;
    DemoMenus.prototype.createProduct = function (a, b, productName) {
      if (productName === ${JSON.stringify(name)}) throw new Error('PLANTED THROW: the menu row of ' + productName);
      return real.apply(this, arguments);
    };
    console.log('PLANT installed: createProduct throws for ${name}');
  }, 1);
})();`;
const play = (name) => new Promise((resolve) => {
  const file = path.join(os.tmpdir(), 'menu-row-plant-' + process.pid + '-' + name.replace(/ /g, '-') + '.js');
  fs.writeFileSync(file, plantText(name));
  const child = spawn(process.execPath, [path.join('scripts', 'menu-click-sweep-headless.js'), '--prelude=' + file], { cwd: repo });
  let out = ''; child.stdout.on('data', (d) => { out += d; }); child.stderr.on('data', (d) => { out += d; });
  child.on('close', (code) => { fs.unlinkSync(file); resolve({ name, code, named: out.indexOf('PLANTED THROW: the menu row of ' + name) >= 0, out }); });
});
(async () => {
  console.log('tests repo: ' + repo);
  const results = await Promise.all(PRODUCTS.map(play));
  let bad = 0;
  for (const r of results) {
    const held = r.code === 1 && r.named;
    if (!held) bad++;
    const line = (r.out.split('\n').find((l) => l.indexOf('PLANTED THROW') >= 0) || '').trim().slice(0, 200);
    console.log(`createProduct throws for "${r.name}": the sweep ${r.code === 0 ? 'PASSES (the row is not fired)' : r.code === 1 ? (r.named ? 'FAILS, naming the throw' : 'FAILS, but not on the planted throw') : 'measured nothing (exit ' + r.code + ')'}${line ? ': ' + line : ''}`);
  }
  if (bad) { console.log(`FAILED -- ${bad} of ${PRODUCTS.length} rows not held`); process.exit(1); }
  console.log(`OK -- each of the ${PRODUCTS.length} rows is fired by the sweep, which fails on its throw`);
})();

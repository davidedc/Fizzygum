#!/usr/bin/env node
'use strict';
// make-menu-row-plants.js <out dir> : ONE PLANT PER MENU ROW OF A COMMAND AND FACT (unit 2). A text's menu builds six
// rows from the command tables; each plant breaks one fact of one of them, and run-row-plants.js runs it on the
// tests that reach that row:
//     menu-no-act--<command>        the menu's row of the command does nothing at a press (the font's opens nothing)
//     menu-never-ticked--<command>  the menu's row of the command is built with no tick
const fs = require('fs'), path = require('path');
const out = process.argv[2]; fs.mkdirSync(out, { recursive: true });
const STATE = ['bold', 'italic', 'align left', 'align center', 'align right'], CHOICE = ['change font'];
const head = (name, what) => `// PLANT (unit 2, one row of a text's menu): ${what}
;(function () {
  var polls = 0, t = setInterval(function () {
    if (typeof CommandCatalog === 'undefined' || typeof MenuRowReflectionSpec === 'undefined' || typeof MenuWdgt === 'undefined') {
      if (++polls > 12000) { clearInterval(t); console.error('PLANT_NOT_APPLIED ${name}'); }
      return;
    }
    clearInterval(t);
`;
const tail = (name) => `    console.log('PLANT ${name} installed');
  }, 5);
})();
`;
let n = 0;
const write = (name, what, body) => { fs.writeFileSync(path.join(out, name + '.js'), head(name, what) + body + tail(name)); n++; };
for (const c of STATE) {
  const slug = c.replace(/ /g, '-'), q = JSON.stringify(c);
  write('menu-no-act--' + slug, `the menu's row of ${q} does nothing at a press`,
    `    var performFromMenu = CommandCatalog.performFromMenu; CommandCatalog.performFromMenu = function (a, b, commandName, subject) { if (commandName === ${q}) return; return performFromMenu.apply(this, arguments); };\n`);
  write('menu-never-ticked--' + slug, `the menu's row of ${q} is built with no tick`,
    `    var addRowTo = CommandCatalog.addRowTo, showsAState = CommandCatalog.showsAState; CommandCatalog.addRowTo = function (menu, commandName) { if (commandName !== ${q}) return addRowTo.apply(this, arguments); CommandCatalog.showsAState = function () { return false; }; try { return addRowTo.apply(this, arguments); } finally { CommandCatalog.showsAState = showsAState; } };\n`);
}
for (const c of CHOICE) {
  const slug = c.replace(/ /g, '-'), q = JSON.stringify(c);
  write('menu-no-act--' + slug, `the menu's row of ${q} opens nothing at a press`,
    `    var openChoiceFromMenu = CommandCatalog.openChoiceFromMenu; CommandCatalog.openChoiceFromMenu = function (a, b, commandName) { if (commandName === ${q}) return; return openChoiceFromMenu.apply(this, arguments); };\n`);
}
console.log(n + ' plants written to ' + out);

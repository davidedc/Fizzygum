'use strict';
// leftover-browsers-selftest.js — which test browsers are left over (lib/leftover-browsers.js), on `ps` snapshots as
// measured on macOS: a browser in use is never one, whatever else runs; a dead run's is; a helper the system parents is
// one only once no browser of its kind is in use; and nothing that is no test browser ever is.
// Run by buildSystem/run-selftests.js on every build.

const { sortBrowsers, parseProcesses } = require('./leftover-browsers');
const t = require('./selftest-verdict').cases('leftover-browsers');

const CH = '/Users/x/.cache/puppeteer/chrome-headless-shell/mac_arm-1/chrome-headless-shell-mac-arm64/chrome-headless-shell';
const PW = '/Users/x/Library/Caches/ms-playwright/webkit-2287';
const chrome = (root, parent) => `${root} ${parent} ${CH} --headless\n${root + 1} ${root} ${CH} --type=gpu-process\n${root + 2} ${root} ${CH} --type=renderer\n`;
const webkit = (root, parent) => `${root} ${parent} bash ${PW}/pw_run.sh --inspector-pipe --headless\n${root + 1} ${root} ${PW}/Playwright.app/Contents/MacOS/Playwright --headless\n`;
const helpers = (at) => `${at} 1 ${PW}/com.apple.WebKit.WebContent.xpc/Contents/MacOS/com.apple.WebKit.WebContent.Development\n` +
  `${at + 1} 1 ${PW}/com.apple.WebKit.GPU.xpc/Contents/MacOS/com.apple.WebKit.GPU.Development\n`;
const BASE = '1 0 /sbin/launchd\n50 1 /bin/zsh\n100 50 node runner-a.js --browser=webkit\n101 50 node runner-b.js\n';
const sorted = (text) => sortBrowsers(parseProcesses(BASE + text));
const left = (text) => sorted(text).leftover.map((p) => p.pid).join();
const held = (text) => sorted(text).held.map((h) => `${h.pid}:${h.browsers.length}`).join();

t.check(left(chrome(200, 100) + chrome(300, 101)) === '', 'two runs side by side: neither one\'s Chrome is left over');
t.check(held(chrome(200, 100) + chrome(300, 101) + chrome(400, 101)) === '100:1,101:2', 'each run is named with the browsers it holds');
t.check(left(chrome(200, 1)) === '200,201,202', 'a killed run\'s Chrome is left over, with every process under it');
t.check(left(chrome(200, 1) + chrome(300, 101)) === '200,201,202', 'a killed run\'s Chrome beside a live run\'s: only the first');
t.check(left(chrome(200, 1).split('\n').slice(1).join('\n').replace(/ 200 /g, ' 1 ')) === '201,202', 'a renderer whose browser is gone is left over');
t.check(left(webkit(200, 100) + helpers(300)) === '', 'a live run\'s WebKit is not, nor its helpers, which the system parents');
t.check(left(helpers(300)) === '300,301', 'WebKit helpers with no WebKit in use are');
t.check(left(helpers(300) + chrome(200, 100)) === '300,301', 'a Chrome in use does not own WebKit\'s helpers');
t.check(left(webkit(200, 1) + helpers(300)) === '200,201,300,301', 'a WebKit no run holds is, helpers included');
t.check(left(`200 1 node runner-c.js\n${chrome(300, 200)}`) === '', 'a run whose own parent is gone still holds its browser');
t.check(left('200 1 /Applications/Google Chrome.app/Contents/MacOS/Google Chrome --headless\n' +
  '201 1 /System/Library/Frameworks/WebKit.framework/Versions/A/XPCServices/com.apple.WebKit.GPU.xpc/Contents/MacOS/com.apple.WebKit.GPU\n' +
  '202 1 node /Users/x/tools/webkit-notes.js --headless /Users/x/.cache/puppeteer/chrome\n203 1 vim chrome-headless-shell.md\n') === '',
'a person\'s Chrome, the system\'s WebKit and a program naming a test browser are no test browsers');
t.check(left('200 1 bash /home/x/.cache/ms-playwright/webkit-2287/pw_run.sh --headless\n') === '200', 'Playwright\'s cache on Linux is known too');

t.done();

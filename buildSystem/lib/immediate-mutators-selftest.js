'use strict';
// immediate-mutators-selftest.js — lib/immediate-mutators.js on a miniature workspace written to a temp dir: a src
// holding only Widget, a tests repo holding a one-class harness and the tier-naming audit's page script. The groups are
// the library's own (read from the real workspace, which must pass), so the miniature is built from them: a Widget
// defining every name, and the audit's three families as the groups they are. Then each way the table can be stale
// is seen refused — an entry naming no instance method, and the audit's families differing from the groups in either
// direction, in a name's family, in a family's existence, or unreadable — and `isUnclaimedCornerName` is held to the
// words' shape. Run by buildSystem/run-selftests.js on every build.

const fs = require('fs');
const os = require('os');
const path = require('path');
const { immediateMutators } = require('./immediate-mutators');
const { SRC, TESTS_REPO, HARNESS_DIR } = require('./source-files');
const t = require('./selftest-verdict').cases('immediate-mutators');

const real = immediateMutators({ src: SRC, testsRepo: TESTS_REPO });
const FAMILIES = {
  leaf: [...real.commitLeaves, ...real.commitCorners],
  arrange: [...real.bypassTwins],
  notify: [...real.polymorphicApplies],
};

const root = fs.mkdtempSync(path.join(os.tmpdir(), 'immediate-mutators-selftest-'));
let n = 0;
const familiesText = (families) => `(function () {\n  var FAMILIES = ${JSON.stringify(families)};\n})();\n`;
// a fresh workspace: Widget defining `methods` (header lines), the harness's one class defining `harness` (header
// lines; a harness holds a source, or lib/source-files.js refuses it), the audit's page script as `prelude` (its text;
// null = no such file)
function workspace({ methods = real.all.map((name) => `  ${name}: ->`), harness = ['  biteProofProbe: ->'], prelude = familiesText(FAMILIES) } = {}) {
  const dir = path.join(root, String(n++));
  const src = path.join(dir, 'src');
  const testsRepo = path.join(dir, 'tests');
  fs.mkdirSync(path.join(src, 'basic-widgets'), { recursive: true });
  fs.writeFileSync(path.join(src, 'basic-widgets', 'Widget.coffee'), ['class Widget', ...methods, ''].join('\n'));
  fs.mkdirSync(path.join(testsRepo, HARNESS_DIR), { recursive: true });
  fs.writeFileSync(path.join(testsRepo, HARNESS_DIR, 'BiteProofTestSupport.coffee'), ['class BiteProofTestSupport', ...harness, ''].join('\n'));
  fs.mkdirSync(path.join(testsRepo, 'scripts', 'tier-naming-audit'), { recursive: true });
  if (prelude !== null) fs.writeFileSync(path.join(testsRepo, 'scripts', 'tier-naming-audit', 'tier-naming-prelude.js'), prelude);
  return { src, testsRepo };
}
function outcome(roots) {
  try { return immediateMutators(roots); } catch (e) { return 'THROWS ' + e.message; }
}
const without = (names, name) => names.filter((x) => x !== name);
const header = (name) => `  ${name}: ->`;

let got = outcome(workspace());
t.check(typeof got === 'object' && got.all.length === real.all.length, 'a Widget defining every entry, the audit stating the same corners: the groups', got);
const unclaimed = typeof got === 'object' ? got.isUnclaimedCornerName : () => undefined;
for (const name of ['_applyBiteProof', '_commitBiteProof', '__commitBiteProof', '_applyExtentBiteProof']) {
  t.check(unclaimed(name) === true, `${name} says a corner no group claims`, unclaimed(name));
}
for (const name of [...FAMILIES.leaf, ...FAMILIES.arrange, ...FAMILIES.notify, ...real.conveniences]) {
  t.check(unclaimed(name) === false, `${name} is claimed`, unclaimed(name));
}
for (const name of ['applyBiteProof', 'commitBiteProof', '_applyingBiteProof', '_commitmentBiteProof', '___commitBiteProof', '_reApplyBiteProof']) {
  t.check(unclaimed(name) === false, `${name} does not say a corner`, unclaimed(name));
}

got = outcome(workspace({ methods: without(real.all, '_applyWidth').map(header) }));
t.check(/^THROWS .*STALE_ALLOWLIST_ENTRY polymorphicApplies: _applyWidth names no method defined in the compiled sources/.test(got), 'an entry naming no method is refused', got);
got = outcome(workspace({ methods: [...without(real.all, '__commitWidth').map(header), '  @__commitWidth: ->'] }));
t.check(/^THROWS .*STALE_ALLOWLIST_ENTRY commitLeaves: __commitWidth names no method/.test(got), 'a class-side method defines no entry', got);
got = outcome(workspace({ methods: without(real.all, '_moveWithin').map(header), harness: [header('_moveWithin')] }));
t.check(typeof got === 'object', 'a method the harness defines is defined', got);

got = outcome(workspace({ prelude: familiesText(Object.assign({}, FAMILIES, { notify: without(FAMILIES.notify, '_applyWidth') })) }));
t.check(/^THROWS .*the tier-naming audit's `notify` family \(.*\) is not polymorphicApplies here \(.*_applyWidth.*\)/.test(got), 'a corner the audit does not state is refused', got);
got = outcome(workspace({ prelude: familiesText(Object.assign({}, FAMILIES, { leaf: [...FAMILIES.leaf, '__commitBiteProof'] })) }));
t.check(/^THROWS .*the tier-naming audit's `leaf` family \(.*__commitBiteProof.*\) is not commitLeaves \+ commitCorners here/.test(got), 'a corner only the audit states is refused', got);
got = outcome(workspace({ prelude: familiesText(Object.assign({}, FAMILIES, { leaf: without(FAMILIES.leaf, '_commitBounds'), arrange: [...FAMILIES.arrange, '_commitBounds'] })) }));
t.check(/^THROWS .*`leaf` family .*; STALE_ALLOWLIST_ENTRY the tier-naming audit's `arrange` family \(.*_commitBounds.*\) is not bypassTwins here/.test(got), 'a corner in another family there is refused, both families named', got);
got = outcome(workspace({ prelude: familiesText(Object.assign({}, FAMILIES, { seam: ['_announceBiteProof'] })) }));
t.check(/^THROWS .*the tier-naming audit's `seam` family \(.*_announceBiteProof\) is not no group here \(none\)/.test(got), 'a family the groups do not know is refused', got);
const { arrange, ...noArrange } = FAMILIES;
got = outcome(workspace({ prelude: familiesText(noArrange) }));
t.check(/^THROWS .*the tier-naming audit's `arrange` family \(.*none\) is not bypassTwins here/.test(got) && arrange.length > 0, 'a family the audit does not state is refused', got);
got = outcome(workspace({ prelude: null }));
t.check(/^THROWS .*tier-naming-prelude\.js not found/.test(got), 'a tests repo without the audit is refused', got);
got = outcome(workspace({ prelude: '(function () {\n  var LEAF = ["_commitBounds"];\n  var FAMILIES = { leaf: LEAF };\n})();\n' }));
t.check(/^THROWS .*states no `var FAMILIES = /.test(got), 'a table written any other way is refused, never read in part', got);
got = outcome(workspace({ prelude: '(function () {\n  var FAMILY = {};\n})();\n' }));
t.check(/^THROWS .*states no `var FAMILIES = /.test(got), 'a script stating no table is refused', got);

fs.rmSync(root, { recursive: true, force: true });
t.done();

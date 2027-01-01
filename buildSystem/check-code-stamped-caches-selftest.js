'use strict';
// check-code-stamped-caches-selftest.js — check-code-stamped-caches.js proved able to BITE, by running the REAL gate on a
// planted copy of src/ and of the tests repo's harness (lib/planted-src.js): each way of filling a never-saved store
// where it is empty fails unstamped (a field, by `?=`, under a guard, below an early return; a field a class leaves
// out of a save by its @copyTransients; a class's own Map; an object by key; a harness file's), and so does each untrue `falls-with:` (a store let go without the field; a store no
// version is read with). Every way of answering it passes: stamped, an LRUCache, a true `falls-with:`, a declared
// record; and so does what is no cache: a part widget, a saved field, a value the method was handed.
// Run by buildSystem/run-selftests.js on every build.

const path = require('path');
const { proveGate } = require('./lib/planted-src');

const cls = (name, ...body) => [`class ${name} extends Widget`, '', ...body, ''].join('\n');
const saves = (...fields) => `  @serializationTransients: [${fields.map((f) => `"${f}"`).join(', ')}]`;

proveGate({
  name: 'check-code-stamped-caches',
  gate: path.join(__dirname, 'check-code-stamped-caches.js'),
  testsRepo: true,
  pass: /^\[code-stamped-caches\] OK/m,
  control: {
    plants: {
      'BiteProofStampedWdgt.coffee': cls('BiteProofStampedWdgt', saves('bpKept', 'bpTwin', 'bpRecord', 'bpPart', 'bpGiven'),
        '  @bpStore: new LRUCache 5', '  bpKept: undefined', '  # falls-with: bpKept', '  bpTwin: undefined',
        '  # not-a-cache: what happened first', '  bpRecord: undefined', '  bpPart: undefined', '  bpGiven: undefined', '  bpSaved: undefined', '',
        '  bpAsk: ->', '    unless @bpKept? and @bpVersion is WorldWdgt.codeVersion', '      @bpKept = @bpWork()', '    @bpKept', '',
        '  bpAskTwin: ->', '    @bpTwin ?= @bpWork()', '', '  bpLetGo: ->', '    @bpKept = undefined', '    @bpLetTwinGo()', '',
        '  bpLetTwinGo: ->', '    @bpTwin = undefined', '', '  bpNote: ->', '    @bpRecord ?= @bpWork()', '',
        '  bpMakePart: ->', '    @bpPart ?= new RectangleWdgt', '', '  bpTake: (given) ->', '    @bpGiven = given  unless @bpGiven?', '',
        '  bpTitle: ->', '    @bpSaved ?= @bpWork()', '',
        '  @bpKeyed: (key) ->', '    @bpStore.set key, @bpWorkOut key  unless @bpStore.has key', '    @bpStore.get key'),
    },
  },
  runs: [{
    label: 'each way of filling a store, unstamped',
    plants: {
      'BiteProofUnstampedWdgt.coffee': cls('BiteProofUnstampedWdgt', saves('bpA', 'bpB', 'bpC', 'bpD'), '  @bpMade: new Map', '',
        '  bpAskA: ->', '    @bpA ?= @bpWork()', '', '  bpAskB: ->', '    if !@bpB?', '      made = @bpWork()', '      @bpB = made', '    @bpB', '',
        '  bpAskC: ->', '    return @bpC if @bpC?', '    @bpC = @bpWork()', '', '  bpAskD: (key) ->', '    @bpD[key] ?= @bpWork()', '',
        '  @bpKeyed: (key) ->', '    @bpMade.set key, @bpWorkOut key  unless @bpMade.has key', '    @bpMade.get key'),
      'harness/BiteProofHarnessCacheWdgt.coffee': cls('BiteProofHarnessCacheWdgt', '  @bpOnce: ->', '    @bpKeptOnce ?= @bpWork()'),
      // never saved by the other list: what a copy leaves out a save does (lib/save-transients.js)
      'BiteProofCopyListWdgt.coffee': cls('BiteProofCopyListWdgt', '  @copyTransients: ["bpE"]', '', '  bpAskE: ->', '    @bpE ?= @bpWork()'),
    },
    expect: { UNSTAMPED_CACHE: /^  BiteProofUnstampedWdgt\.bpA  \(BiteProofUnstampedWdgt\.coffee:\d+, in bpAskA\)$/m },
    lines: [/^  BiteProofUnstampedWdgt\.bpB  /m, /^  BiteProofUnstampedWdgt\.bpC  /m, /^  BiteProofUnstampedWdgt\.bpD  /m,
      /^  BiteProofUnstampedWdgt\.bpMade  /m, /^  BiteProofHarnessCacheWdgt\.bpKeptOnce  \(harness\//m,
      /^  BiteProofCopyListWdgt\.bpE  \(BiteProofCopyListWdgt\.coffee:\d+, in bpAskE\)$/m],
    absent: [/BiteProofStampedWdgt/],
    advised: ['UNSTAMPED_CACHE'],
  }, {
    label: 'an untrue falls-with',
    plants: {
      'BiteProofUntrueWdgt.coffee': cls('BiteProofUntrueWdgt', saves('bpStore', 'bpAlone', 'bpOther', 'bpWithOther'),
        '  # falls-with: bpStore', '  bpAlone: undefined', '  # falls-with: bpOther', '  bpWithOther: undefined', '',
        '  bpAsk: ->', '    unless @bpStore? and @bpVersion is WorldWdgt.codeVersion', '      @bpStore = @bpWork()', '    @bpStore', '',
        '  bpLetGo: ->', '    @bpStore = undefined', '', '  bpLetOtherGo: ->', '    @bpOther = undefined', '    @bpWithOther = undefined', '',
        '  bpAskAlone: ->', '    @bpAlone ?= @bpWork()', '', '  bpAskWithOther: ->', '    @bpWithOther ?= @bpWork()'),
    },
    expect: { FALLS_WITH_UNTRUE: /^  BiteProofUntrueWdgt\.bpAlone  .*says it falls with bpStore: no method that lets bpStore go lets it go$/m },
    lines: [/^  BiteProofUntrueWdgt\.bpWithOther  .*says it falls with bpOther: no method that reads a code version reads bpOther$/m],
    advised: ['FALLS_WITH_UNTRUE'],
  }],
});

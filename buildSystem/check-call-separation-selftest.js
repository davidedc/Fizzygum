'use strict';
// check-call-separation-selftest.js — check-call-separation.js proved able to BITE, by running the REAL gate (its census
// over the src copy and the tests repo's references) on a planted copy of src/ and of the tests repo's code
// (lib/planted-src.js). [S]: a private method self-calling a public SETTLING method fails, in src and in a harness
// file (named harness/<path>, in a run of its own) alike, and one self-calling a public EFFECTFUL method fails. [U]:
// an effectful public method referenced only by @-self calls fails; public queries referenced only by @-self calls fail once they
// take the query count over its baseline (the plant is sized from the count the control prints); an allowlist entry
// that gained a real outside reference fails as stale. A self-call is seen whatever comes before it on its line or
// as its argument: one after a regex holding `#`, and a paren-less one given a string. The caller marked
// `# public-call-sanctioned:` passes. Each rule but the stale entry prints its advice once (lib/gate-advice.js): [S]'s
// two a convention's row they share, [U] effectful a convention's, the query count, the one budget, a budget's; the
// control none. The census's
// call-shape decisions are census-public-private-calls-selftest.js; this is the verdict over them. Run by
// buildSystem/run-selftests.js on every build.

const path = require('path');
const { proveGate } = require('./lib/planted-src');
const { readAllowlist } = require('./lib/allowlist-file');

const allowlisted = [...readAllowlist(path.join(__dirname, 'kept-public-allowlist.txt')).keys()][0];
const cls = (name, ...body) => [`class ${name} extends Widget`, ...body, ''].join('\n');

proveGate({
  name: 'check-call-separation',
  gate: path.join(__dirname, 'check-call-separation.js'),
  testsRepo: true,
  pass: /^\[call-separation\] OK — \[S\] 0\/0 settling \+ 0\/0 effectful/m,
  control: { plants: { 'BiteProofSanctionedCallWdgt.coffee': cls('BiteProofSanctionedCallWdgt', '  _bpSanctioned: ->', '    # public-call-sanctioned: the bite-proof fixture', '    @destroy()') } },
  runs: (control) => {
    const m = /\+ (\d+)\/(\d+) query self-only public methods/.exec(control.out) || [0, 0, 0];
    const k = Math.max(1, Number(m[2]) - Number(m[1]) + 1);   // queries enough to exceed the baseline
    return [{
      label: 'private calls to settling and effectful public methods; self-only public methods; a stale allowlist entry',
      plants: {
        'BiteProofCallSeparationWdgt.coffee': cls('BiteProofCallSeparationWdgt',
          '  _bpPlantedPrivate: ->', '    @destroy()',
          '  bpEffectfulCmd: ->', '    @bpEffectX = 1',
          '  _bpEffectfulCaller: ->', '    @bpEffectfulCmd()',
          '  _bpAfterRegexCaller: ->', '    r = /#x/; @bpEffectfulCmd()',
          '  _bpStringArgCaller: ->', '    @bpEffectfulCmd "a label", 1',
          '  bpSelfOnlyCmd: ->', '    @bpSelfOnlyY = 1',
          '  bpSelfOnlyUser: ->', '    @bpSelfOnlyCmd()',
          ...Array.from({ length: k }, (_, i) => `  bpSelfOnlyQuery${i}: -> ${i}`),
          '  bpQueryUser: ->', `    ${Array.from({ length: k }, (_, i) => `@bpSelfOnlyQuery${i}()`).join(' + ')}`),
        'BiteProofOutsideCallerWdgt.coffee': cls('BiteProofOutsideCallerWdgt', '  bpUse: (w) ->', '    w.bpEffectfulCmd()', `    w.${allowlisted}()`),
      },
      expect: {
        S_SETTLING_SELF_CALL: /^      BiteProofCallSeparationWdgt\._bpPlantedPrivate -> @destroy  /m,
        S_EFFECTFUL_SELF_CALL: /^      BiteProofCallSeparationWdgt\._bpEffectfulCaller -> @bpEffectfulCmd  /m,
        U_EFFECTFUL_SELF_ONLY: /^  \[U\] EFFECTFUL self-only public methods: \d+ EXCEEDS the baseline/m,
        U_QUERY_SELF_ONLY: /^  \[U\] QUERY self-only public methods: \d+ EXCEEDS the baseline/m,
        U_STALE_ALLOWLIST_ENTRY: new RegExp(`^      STALE_ALLOWLIST_ENTRY ${allowlisted} — no longer a self-only public method`, 'm'),
      },
      // [S]'s two rules share a convention's row, [U] effectful has its own, the query count a budget's; the stale
      // entry's own line says to delete it
      advised: ['S_SETTLING_SELF_CALL', 'S_EFFECTFUL_SELF_CALL', 'U_EFFECTFUL_SELF_ONLY', 'U_QUERY_SELF_ONLY'],
      lines: [/candidates include: .*bpSelfOnlyCmd/,
        /^      BiteProofCallSeparationWdgt\._bpAfterRegexCaller -> @bpEffectfulCmd  /m,
        /^      BiteProofCallSeparationWdgt\._bpStringArgCaller -> @bpEffectfulCmd  /m],
      absent: [/BiteProofSanctionedCallWdgt/],
    }, {
      label: 'a harness file',
      plants: { 'harness/BiteProofHarnessCallSeparationWdgt.coffee': cls('BiteProofHarnessCallSeparationWdgt', '  _bpPlantedPrivate: ->', '    @destroy()') },
      expect: { S_SETTLING_SELF_CALL: /^      BiteProofHarnessCallSeparationWdgt\._bpPlantedPrivate -> @destroy  harness\/BiteProofHarnessCallSeparationWdgt\.coffee:3$/m },
      advised: ['S_SETTLING_SELF_CALL'],
    }];
  },
});

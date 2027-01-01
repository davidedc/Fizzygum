'use strict';
// check-page-loaded-elements-selftest.js — check-page-loaded-elements.js proved able to BITE, by running the REAL gate
// on a planted copy of src/ and of the tests repo's harness (lib/planted-src.js), one throwaway widget per clause, each
// failing on its OWN violation line ("  <Class>.<field>  (<file>:<n>) — <the clause>"), never the summary (which names
// every element field it saw): a field holding an element the page loads that is not a serialization transient; a
// chain re-making it after a copy but not a restore; after a restore but not a copy; an element built into no field and
// not said to be unheld, in src and in a harness file (named harness/<path>) alike; a hook header the shared matcher
// cannot see; a hook neither walker calls (the copy's walkers edited so they never call it); and the shared hook
// called by one walker only (the restore's edited so it never calls it). The fully declared holder, the holder that
// declares its element in @copyTransients and re-makes it in the shared hook alone, and the stated unheld element
// pass, and so does an element named only in a comment after a regex holding a quote (no string is open there). The element rules
// share one advice row, printed once (lib/gate-advice.js); a refused header and an uncalled hook print none. Run by
// buildSystem/run-selftests.js on every build.

const path = require('path');
const { proveGate } = require('./lib/planted-src');

const holder = (cls, { transient, restore, copy, shared }) => [`class ${cls} extends Widget`,
  ...(transient ? [`  @${transient === true ? 'serializationTransients' : transient}: ["bpPlantedImage"]`] : []), '',
  '  _bpLoadImage: ->', '    @bpPlantedImage = new Image()',
  ...(restore ? ['', '  _afterDeserialization: ->', '    @_bpLoadImage()'] : []),
  ...(copy ? ['', '  _reactToBeingCopied: ->', '    @_bpLoadImage()'] : []),
  ...(shared ? ['', '  _afterCopyOrRestore: ->', '    @_bpLoadImage()'] : []), ''].join('\n');
const clause = (cls, text) => new RegExp(`^  ${cls}\\.bpPlantedImage  \\(${cls}\\.coffee:\\d+\\) — .*${text}`, 'm');

proveGate({
  name: 'check-page-loaded-elements',
  gate: path.join(__dirname, 'check-page-loaded-elements.js'),
  testsRepo: true,
  pass: /^\[page-loaded-elements\] OK/m,
  control: {
    plants: {
      'BiteProofDeclaredHolderWdgt.coffee': holder('BiteProofDeclaredHolderWdgt', { transient: true, restore: true, copy: true }),
      'BiteProofSharedHookHolderWdgt.coffee': holder('BiteProofSharedHookHolderWdgt', { transient: 'copyTransients', shared: true }),
      'BiteProofCommentAfterRegexWdgt.coffee': ['class BiteProofCommentAfterRegexWdgt extends Widget', '', '  _bpNote: ->',
        '    q = /"/ # new Image() is named in this comment, built nowhere', ''].join('\n'),
      'BiteProofStatedUnheldWdgt.coffee': ['class BiteProofStatedUnheldWdgt extends Widget', '', '  _bpDecode: (dataURL) ->',
        '    # page-element-not-held: the bite-proof fixture of check-page-loaded-elements-selftest.js', '    img = new Image()', '    img.src = dataURL', ''].join('\n'),
    },
  },
  runs: [{
    label: 'one widget per clause, a refused hook header',
    plants: {
      'BiteProofNotTransientWdgt.coffee': holder('BiteProofNotTransientWdgt', { transient: false, restore: true, copy: true }),
      'BiteProofNoRestoreWdgt.coffee': holder('BiteProofNoRestoreWdgt', { transient: true, restore: false, copy: true }),
      'BiteProofNoCopyWdgt.coffee': holder('BiteProofNoCopyWdgt', { transient: true, restore: true, copy: false }),
      'BiteProofUnheldWdgt.coffee': ['class BiteProofUnheldWdgt extends Widget', '', '  _bpDecode: (dataURL) ->', '    img = new Image()', '    img.src = dataURL', ''].join('\n'),
      'BiteProofUnseenHookWdgt.coffee': ['class BiteProofUnseenHookWdgt extends Widget', '  _afterDeserialization: (a,', '      b) ->', '    1', ''].join('\n'),
    },
    expect: {
      NOT_TRANSIENT: clause('BiteProofNotTransientWdgt', 'not a serialization transient'),
      NO_RESTORE_HOOK: clause('BiteProofNoRestoreWdgt', 'no _afterDeserialization'),
      NO_COPY_HOOK: clause('BiteProofNoCopyWdgt', 'no _reactToBeingCopied'),
      UNATTRIBUTED_ELEMENT: /^  BiteProofUnheldWdgt\.coffee:4  img = new Image\(\)$/m,
      UNSEEN_HOOK_HEADER: /^  BiteProofUnseenHookWdgt\.coffee:2  a hook header in a spelling the shared matcher cannot see/m,
    },
    absent: [/BiteProofDeclaredHolderWdgt\.bpPlantedImage  |BiteProofSharedHookHolderWdgt\.bpPlantedImage  |BiteProofStatedUnheldWdgt/],
    // the four element rules share one row, printed once; the refused header's own line says what to do with it
    advised: ['NOT_TRANSIENT', 'NO_RESTORE_HOOK', 'NO_COPY_HOOK', 'UNATTRIBUTED_ELEMENT'],
  }, {
    label: 'a harness file',
    plants: { 'harness/BiteProofHarnessUnheldWdgt.coffee': ['class BiteProofHarnessUnheldWdgt extends Widget', '', '  _bpDecode: (dataURL) ->', '    img = new Image()', '    img.src = dataURL', ''].join('\n') },
    expect: { UNATTRIBUTED_ELEMENT: /^  harness\/BiteProofHarnessUnheldWdgt\.coffee:4  img = new Image\(\)$/m },
    advised: ['UNATTRIBUTED_ELEMENT'],
  }, {
    label: 'a hook neither walker calls',
    edits: [['duplication/Duplicator.coffee', /\._reactToBeingCopied\??\(/g, '._bpRenamedHook(']],   // its one caller
    expect: { HOOK_NOT_CALLED: /^  HOOKS names _reactToBeingCopied, which neither walker \(src\/serialization, src\/duplication\) calls/m },
    advised: [],
  }, {
    label: 'the shared hook, called by one walker only',
    edits: [['serialization/Deserializer.coffee', /\._afterCopyOrRestore\??\(/g, '._bpRenamedHook(']],   // the restore's one caller
    expect: { HOOK_NOT_CALLED: /^  _afterCopyOrRestore is not called under src\/serialization — a holder defining it alone is not re-made by that walker$/m },
    absent: [/is not called under src\/duplication/],
    advised: [],
  }],
});

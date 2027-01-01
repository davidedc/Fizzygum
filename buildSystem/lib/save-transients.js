'use strict';
// save-transients.js — THE FIELDS A CLASS'S OWN DECLARATIONS LEAVE OUT OF A SAVE, read from its source text.
//
// A class states a field no walker carries in one of two class-level lists, each merged up its class chain:
//   @serializationTransients   a save leaves the field out; a copy carries it;
//   @copyTransients            a copy leaves the field out, and so a save does too: what a copy, made in the page
//                              beside its original, cannot carry, no file can.
// So the Serializer skips both (Serializer.transientsForClass), and the Duplicator only the second
// (Duplicator._copyRebuilds). This is the source-level twin of the first: a gate asking "is this field saved?" of a
// class's text asks here, so a field stated in either list answers alike, as it does to the Serializer.
//
// `lines` is the file's text split at "\n" and `masked` its lib/coffee-mask.js reading. The brackets are found in a
// line's bare code (a `]` inside a string closes nothing) and the names read from its code (comment blanked), so a
// quoted word in a comment is not taken for a name. A caller merges the chain (each class's own, then its ancestors').
// That it reads both lists, through to each closing bracket, is held by save-transients-selftest.js.

const SAVE_TRANSIENT_LISTS = ['@serializationTransients', '@copyTransients'];

// the names one class-level list declaration holds — `  @key: [ … ]` — read through to its closing bracket
function listDeclaration(lines, masked, key) {
  const head = new RegExp('^  ' + key + ':\\s*\\[');
  const start = lines.findIndex((l) => head.test(l));
  if (start < 0) return [];
  const out = [];
  for (let j = start; j < lines.length; j++) {
    const { bare, code } = masked[j];
    const from = j === start ? bare.indexOf('[') + 1 : 0;
    const close = bare.indexOf(']', from);
    const span = code.slice(from, close >= 0 ? close : code.length);
    const re = /"([^"]+)"|'([^']+)'/g;
    let m;
    while ((m = re.exec(span))) out.push(m[1] || m[2]);
    if (close >= 0) break;
  }
  return out;
}

// the fields the class's own two lists leave out of a save
function ownSaveTransients(lines, masked) {
  return SAVE_TRANSIENT_LISTS.flatMap((key) => listDeclaration(lines, masked, key));
}

module.exports = { SAVE_TRANSIENT_LISTS, ownSaveTransients };

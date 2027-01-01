'use strict';
// save-transients-selftest.js — lib/save-transients.js on class texts written here: a field stated in either of a
// class's two lists is one a save leaves out, a list is read through to its closing bracket, and nothing else is a
// name (a quoted word in a comment, a list of another key, a bracket inside a string). Then the rule is held to the
// product: Serializer.transientsForClass must read the same two lists, by name. Run by buildSystem/run-selftests.js
// on every build.

const fs = require('fs');
const path = require('path');
const { coffeeMask } = require('./coffee-mask');
const { SAVE_TRANSIENT_LISTS, ownSaveTransients } = require('./save-transients');
const { SRC } = require('./source-files');
const t = require('./selftest-verdict').cases('save-transients');

const read = (text) => ownSaveTransients(text.split('\n'), coffeeMask(text, 'BiteProofWdgt.coffee')).join(',');
const klass = (...body) => ['class BiteProofWdgt extends Widget', ...body, ''].join('\n');

let got = read(klass('  @serializationTransients: ["a", "b"]'));
t.check(got === 'a,b', 'a field in @serializationTransients is left out of a save', got);
got = read(klass('  @copyTransients: ["c"]'));
t.check(got === 'c', 'a field in @copyTransients alone is left out of a save too', got);
got = read(klass('  @serializationTransients: ["a"]', '  @copyTransients: ["c", \'d\']'));
t.check(got === 'a,c,d', 'both lists of one class are read', got);
got = read(klass('  @copyTransients: ["a",', '    "b", # not "this"', '    "c"]', '  other: ["z"]'));
t.check(got === 'a,b,c', 'a list over several lines is read through to its closing bracket, a comment\'s word left out', got);
got = read(klass('  @copyTransients: ["a]b", "c"]'));
t.check(got === 'a]b,c', 'a bracket inside a string closes nothing', got);
got = read(klass('  @requiredParts: ["a"]', '  f: ->', '    x = ["b"]'));
t.check(got === '', 'a list of another key, and an array in a method, are no transients', got);
got = read(klass('  # @copyTransients: ["a"]'));
t.check(got === '', 'a declaration in a comment declares nothing', got);

// the product reads the lists this twin reads
const serializer = fs.readFileSync(path.join(SRC, 'serialization', 'Serializer.coffee'), 'utf8').split('\n');
const at = serializer.findIndex((l) => /^  @transientsForClass:/.test(l));
const body = at < 0 ? '' : serializer.slice(at, at + 6).join('\n');
const listsRead = [...body.matchAll(/classStaticListMergedUpTheChain\s*\(?\s*klass,\s*"(\w+)"/g)].map((m) => '@' + m[1]).sort().join(',');
t.check(listsRead === [...SAVE_TRANSIENT_LISTS].sort().join(','), 'Serializer.transientsForClass merges exactly these lists', listsRead || 'none read');

t.done();

'use strict';
// lib/clock-read.js — THE spelling of a CLOCK READ in CoffeeScript code, the one regex every gate that refuses one
// shares, never copied: the `clock-read` stink (check-stinks.js) counts it in framework code, and the macro-source
// discipline gate (Fizzygum-tests/scripts/check-macro-source-discipline.js, its WALL_CLOCK_STAMP rule) refuses it in a
// macro source, where an event stamped from the wall would make a hold the length of a wait
// (docs/archive/macro-input-clock-plan.md §4.5).
//
// A read is: the wall clock — `Date.now()`, or a `new Date` given no argument (one followed by an operator, a closing
// bracket, punctuation, a keyword or the end of the line; `new Date x` and `new Date -x` are values) — or the monotonic
// one, `performance.now()`, either one existentially too (`performance?.now()`, `Date.now?()`). A `-`/`+` is binary (a
// read) touching `new Date` or spaced on both sides; `new Date -x` passes -x (a value). Matched against code with its
// comments blanked (lib/coffee-mask.js); a read inside a string interpolation is not seen (the mask blanks `#{ }`).
const CLOCK_READ_RE = /\b(?:Date|performance)\??\.now\??\s*\(|\bnew Date(?:\s*\(\s*\)|(?=\s*$|\s*[)\].,;}*\/%|&^<>=!?]|[-+]|\s+[-+](?=\s)|\s+(?:or|and|if|unless|then|else|is|isnt|when|instanceof|in|of|while|until|for)\b))/;

module.exports = { CLOCK_READ_RE };

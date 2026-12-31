#!/usr/bin/env node
'use strict';
// EVERY RULE OF THE PLAN, SEEN FAILING BY A NAMED TEST. Plays one test per plant with the plant riding the plant rail
// (--prelude=) and requires (a) the plant's own "installed" line, (b) the test to FAIL, (c) a FAIL line that starts
// with the words the plan recorded for it (plant-table.json: the claim that failed first when the plan was written,
// cut before its first bracket).
//   node plant-check.js --tests-repo=/abs/Fizzygum-tests [--unit=u1|u2] [--show] [--pool=6]
// A plant that bites only on one axis says so in its head ("// flags: --drive=script"): its test is played with those flags.
// A plant may name in its head the tests most telling for it ("// tests: SystemTest_a SystemTest_b"): they are tried
// before its unit's candidates. A plant whose rule a RIG holds, and no test, names the rig ("// rig: scripts/<rig>.js"):
// the rig is run with the plant on its plant rail, and must exit 1 on a failing line that holds the recorded words
// (a rig relays no "installed" line; the same rig passing with no plant is the presuite's own leg).
//   node plant-check.js --tests-repo=/abs/Fizzygum-tests --record     (the plan's authoring: writes plant-table.json)
// A plant's unit is the start of its file's name (plants/u2-*.js). --unit plays the plants of the units UP TO that
// one (the tree of unit 2 holds unit 1's rules too); with none, every plant, which needs the tree of the last unit.
// --show prints each run's first FAIL line. --record tries, for each plant, its candidate tests in order and keeps
// the first that fails with the plant installed; a plant no candidate notices is printed NOT HELD and the recording
// fails. --only=<substr>[,<substr>] records those plants alone and keeps the table's other rows.
// A test may fail by a claim of its own (FAIL (assertion) ...), by a picture (FAIL - no screenshots like this
// one: <shot>), by dying of an uncaught error (UNCAUGHT ERROR during test) or by a step that threw, the world's
// reset among them (FAIL (command exception) ...): the table's words say which.
// Build first: the runner refuses a stale build. Exit 0 = every plant bites; 1 otherwise.
const { spawn } = require('child_process');
const fs = require('fs'), path = require('path');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
const repo = arg('tests-repo'), unit = arg('unit', ''), show = process.argv.includes('--show'), record = process.argv.includes('--record');
const POOL = Number(arg('pool', 6)), ONLY = arg('only', '').split(',').filter(Boolean);
if (!repo) { console.error('--tests-repo=/abs/Fizzygum-tests is required'); process.exit(2); }
const PLANTS = arg('plants', path.join(__dirname, 'plants')), TABLE = path.join(__dirname, 'plant-table.json');
const T = (n) => 'SystemTest_' + n;
// the tests that may notice a unit's plants, most telling first
const CANDIDATES = {
  u1: ['scriptWirePinByItsLabel', 'macroTextMenuOffersOneConnectionBlock', 'macroSlidersControlTextWidget', 'macroSliderDrivesAToggleButton',
    'macroSpreadsheetSliderCell', 'macroSliderPromotedToFollowAScrollPanel', 'macroBindTwoSlidersAndUnbind', 'macroCopiedWireMenuDrivesTheRealWire',
    'macroInspectorScrollbarUnplugged', 'macroSheetScrollPins', 'macroPaletteSetTargetRecolorsPanel', 'macroPaletteFansOutAndDisconnects',
    'macroSliderTextSliderPatchCycle', 'macroEmbeddedDuplicateButtonReduplicates', 'macroConnectionFiresPerEventToggle',
    'macroSpreadsheetDragWidgetOutOfCell', 'macroMovingSlidersSidewaysDoesntCauseContentToMoveSideways'].map(T),
  u2: ['macroASwitchDrivesWhatItIsWiredTo', 'macroASwitchInACellFeedsAFormula'].map(T),
};
// the runner flags a plant's own head asks for
const flagsOf = (file) => { const m = /^\/\/ flags: (.*)$/m.exec(fs.readFileSync(path.join(PLANTS, file), 'utf8')); return m ? m[1].trim().split(/\s+/) : []; };
const upTo = (u) => !unit || u <= unit;
const headOf = (file, key) => { const m = new RegExp('^// ' + key + ': (.*)$', 'm').exec(fs.readFileSync(path.join(PLANTS, file), 'utf8')); return m ? m[1].trim().split(/\s+/) : []; };
const all = fs.readdirSync(PLANTS).filter((x) => /^u[12]-.*\.js$/.test(x)).sort().map((file) => ({ unit: file.slice(0, 2), plant: file, rig: headOf(file, 'rig')[0],
  candidates: headOf(file, 'tests').concat(CANDIDATES[file.slice(0, 2)].filter((t) => !headOf(file, 'tests').includes(t))) }));
const claimOf = (line) => { if (/UNCAUGHT ERROR during test/.test(line)) return 'UNCAUGHT ERROR during test';
  const m = /FAIL \((?:assertion|command exception)\) SystemTest_\w+: (.*)$/.exec(line) || /FAIL (?:- )?(.*)$/.exec(line); return m ? m[1].split(' — expected')[0].split(' [')[0].trim() : ''; };
// (a picture's failure reads "FAIL - no screenshots like this one: <shot>": its claim is those words, shot and all)
function play(plant, test, rig) {
  return new Promise((done) => {
    const p = spawn('node', (rig ? [rig] : ['scripts/run-macro-test-headless.js', test]).concat('--prelude=' + path.join(PLANTS, plant), flagsOf(plant)), { cwd: repo });
    let out = ''; p.stdout.on('data', (d) => out += d); p.stderr.on('data', (d) => out += d);
    p.on('close', (code) => {
      const fails = out.split('\n').filter((l) => (rig ? /\] FAIL |\[MISMATCH\]/ : /FAIL \((?:assertion|command exception)\)|FAIL - |UNCAUGHT ERROR during test/).test(l));
      const installed = rig ? fails.length > 0 && !/PLANT_NOT_APPLIED/.test(out) : /PLANT installed/.test(out) && !/PLANT_NOT_APPLIED/.test(out);
      done({ code, installed, fails, first: (fails[0] || '').trim().replace(/^\[log\] /, '') });
    });
  });
}
// a rig's failing line, cut to the check it names: "[graph-liveness] FAIL 1. target death …" / "[MISMATCH] world.x  (expect…"
const rigClaimOf = (line) => { const m = /\] FAIL (.*)$/.exec(line) || /\[MISMATCH\] (\S+)/.exec(line); return m ? m[1].trim() : ''; };
(async () => {
  let rows;
  if (record) rows = all.filter((r) => upTo(r.unit) && (!ONLY.length || ONLY.some((o) => r.plant.includes(o)))).map((r) => ({ ...r }));
  else {
    const table = JSON.parse(fs.readFileSync(TABLE, 'utf8'));
    rows = table.filter((r) => upTo(r.unit));
    const missing = all.filter((r) => upTo(r.unit) && !table.some((t) => t.plant === r.plant));
    if (missing.length) { console.log('PLANT CHECK FAILED: no row of plant-table.json for ' + missing.map((m) => m.plant).join(', ')); process.exit(1); }
  }
  let next = 0; const results = [];
  const worker = async () => {
    while (next < rows.length) {
      const r = rows[next++];
      if (record) {
        let kept;
        if (r.rig) { const got = await play(r.plant, undefined, r.rig); if (got.installed && got.code === 1) kept = { unit: r.unit, plant: r.plant, test: r.rig, rig: true, words: rigClaimOf(got.first) }; r.last = got; }
        else for (const test of r.candidates) { const got = await play(r.plant, test); if (got.installed && got.code === 1 && got.fails.length) { kept = { unit: r.unit, plant: r.plant, test, words: claimOf(got.first) }; break; } r.last = got; }
        results.push(kept ? { ok: true, row: kept, line: 'bites ' + r.plant.padEnd(62) + kept.test.replace('SystemTest_', '').padEnd(50) + kept.words }
          : { ok: false, line: 'NOT HELD ' + r.plant + ' (the last candidate: installed=' + r.last.installed + ' exit=' + r.last.code + ')' });
      } else {
        const got = r.rig ? await play(r.plant, undefined, r.test) : await play(r.plant, r.test);
        const named = got.fails.some((l) => claimOf(l.trim().replace(/^\[log\] /, '')).startsWith(r.words) || l.includes(r.words));
        const ok = got.installed && got.code === 1 && named;
        results.push({ ok, line: (ok ? 'bites ' : 'NO    ') + r.plant.padEnd(62) + r.test.replace('SystemTest_', '').padEnd(50) + (ok && !show ? '' : ` installed=${got.installed} exit=${got.code} fails=${got.fails.length} first=${got.first.slice(0, 300)}`) });
      }
    }
  };
  await Promise.all(Array.from({ length: POOL }, worker));
  results.sort((a, b) => a.line.slice(6).localeCompare(b.line.slice(6)));
  for (const r of results) console.log(r.line);
  const bad = results.filter((r) => !r.ok).length;
  if (record && !bad) {
    const kept = fs.existsSync(TABLE) ? JSON.parse(fs.readFileSync(TABLE, 'utf8')).filter((t) => !results.some((r) => r.row.plant === t.plant)) : [];
    const table = kept.concat(results.map((r) => r.row)).sort((a, b) => (a.unit + a.plant < b.unit + b.plant ? -1 : 1));
    fs.writeFileSync(TABLE, '[\n' + table.map((r) => '  ' + JSON.stringify(r)).join(',\n') + '\n]\n');
    console.log('wrote ' + TABLE + ': ' + table.length + ' rows');
  }
  console.log(bad ? `PLANT CHECK FAILED: ${bad} of ${results.length} plants not seen failing by its claim` : `PLANT CHECK OK: ${results.length} plants, each seen failing by its claim`);
  process.exit(bad ? 1 : 0);
})();

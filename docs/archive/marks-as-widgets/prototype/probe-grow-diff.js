'use strict';
// How far apart are the two marks (sheet at the surface's box / sheet grown with the stroke) where their pixels
// differ: the same stroke by a call, both ways, the rasters compared channel by channel.
//   cd Fizzygum-tests && node .scratch/marks-as-widgets/probe-grow-diff.js native@2 native@1 sw@2
const { launch, protoPage, frames, mouseStroke } = require('./proto-lib.js');
(async () => {
  const browser = await launch();
  try {
    for (const tag of process.argv.slice(2)) {
      const { page, errors } = await protoPage(browser, tag, { width: 1920, height: 880 });
      const out = await page.evaluate(() => {
        const P = (x, y) => new Point(x, y);
        const pts = []; for (let i = 0; i <= 60; i++) pts.push(P(350 + Math.round(480 * i / 60), 160 + ((i % 2) ? 200 : 0) + Math.round(8 * Math.sin(i))));
        const res = {};
        for (const tool of ['PencilTool', 'ToothpasteTool', 'SprayTool', 'EraserTool']) {
          const data = {};
          for (const grows of [false, true]) {
            Proto.sheetGrows = grows;
            // the same seed both ways: a stroke off a drawing takes the next one
            Proto.strokesBegunOffDrawings = 100;
            world.user.holdDrawingChoice('sizeStep', 2);
            const m = Proto.strokeThrough(world, tool, pts, { ink: Color.create(30, 90, 200, 0.5) });
            const c = m.backBuffer.canvas;
            data[grows] = { w: c.width, h: c.height, d: c.getContext('2d').getImageData(0, 0, c.width, c.height).data, box: m.bounds.toString() };
            m.fullDestroy();
          }
          const a = data[false], b = data[true];
          if (a.w !== b.w || a.h !== b.h) { res[tool] = 'rasters of other sizes: ' + a.box + ' / ' + b.box; continue; }
          let differ = 0, max = 0, painted = 0;
          for (let i = 0; i < a.d.length; i += 4) {
            if (a.d[i + 3] || b.d[i + 3]) painted++;
            let dm = 0; for (let k = 0; k < 4; k++) dm = Math.max(dm, Math.abs(a.d[i + k] - b.d[i + k]));
            if (dm) { differ++; max = Math.max(max, dm); }
          }
          res[tool] = { painted, differ, maxLevels: max };
        }
        return res;
      });
      console.log(tag + '  by a call   ' + JSON.stringify(out) + '  errors: ' + errors.length);
      // the same by real pointer moves (the world paints between the moves)
      const pts = []; for (let i = 0; i <= 60; i++) pts.push([350 + Math.round(480 * i / 60), 160 + ((i % 2) ? 200 : 0) + Math.round(8 * Math.sin(i))]);
      const byMouse = {};
      for (const tool of ['PencilTool', 'ToothpasteTool', 'SprayTool', 'EraserTool']) {
        for (const grows of [false, true]) {
          await page.evaluate((tool, grows) => {
            Proto.sheetGrows = grows; Proto.strokesBegunOffDrawings = 100; Proto.feedbackAsWidget = true;
            world.user.holdDrawingChoice('tool', tool); world.user.holdDrawingChoice('ink', Color.create(30, 90, 200, 0.5)); world.user.holdDrawingChoice('sizeStep', 2);
          }, tool, grows);
          await mouseStroke(page, pts);
          await page.evaluate((grows) => {
            const m = Proto.lastMark, c = m.backBuffer.canvas;
            (window.keptData = window.keptData || {})[grows] = { w: c.width, h: c.height, d: c.getContext('2d').getImageData(0, 0, c.width, c.height).data };
            m.fullDestroy(); Proto.lastMark = undefined;
          }, grows);
        }
        byMouse[tool] = await page.evaluate(() => {
          const a = window.keptData[false], b = window.keptData[true];
          if (a.w !== b.w || a.h !== b.h) return 'rasters of other sizes';
          let differ = 0, max = 0, painted = 0;
          for (let i = 0; i < a.d.length; i += 4) {
            if (a.d[i + 3] || b.d[i + 3]) painted++;
            let dm = 0; for (let k = 0; k < 4; k++) dm = Math.max(dm, Math.abs(a.d[i + k] - b.d[i + k]));
            if (dm) { differ++; max = Math.max(max, dm); }
          }
          return { painted, differ, maxLevels: max };
        });
      }
      await page.evaluate(() => { world.user.holdDrawingChoice('tool', undefined); });
      console.log(tag + '  by the mouse ' + JSON.stringify(byMouse) + '  errors: ' + errors.length);
      await page.close();
    }
  } finally { await browser.close(); }
})().catch((e) => { console.error('FAILED: ' + (e && e.stack || e)); process.exit(1); });

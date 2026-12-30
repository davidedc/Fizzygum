'use strict';
// FIRST LOOK: a paint toolbox in its window on the desktop, dragged by its bar to the left screen edge, held, released.
//   node probe-1.js [--room=none|makeRoom] [--inset=theme|0] [--side=left|top|right|bottom]
const L = require('./lib.js');
const arg = (n, d) => { const a = process.argv.find((x) => x.startsWith('--' + n + '=')); return a ? a.slice(n.length + 3) : d; };
(async () => {
  const room = arg('room', 'none'), insetArg = arg('inset', 'theme'), side = arg('side', 'left');
  const inset = insetArg === 'theme' ? 'theme' : Number(insetArg);
  const tag = `${side}-${room}-${insetArg}`;
  const browser = await L.launch();
  const { page, errors } = await L.protoPage(browser, { proto: { inset, room, offer: 'anywhere' } });
  console.log('configuration:', JSON.stringify({ room, inset, side }));
  const info = await page.evaluate(() => {
    const toolbox = (new PaintToolbarWdgt).inAWindowOfMyOwn();
    world.openFrameHuggingPayload(toolbox, new Point(330, 150));
    const frame = toolbox.parent instanceof FrameWdgt ? toolbox.parent : toolbox;
    window.TB = frame;
    const draw = world.openFrameWith(new SlideWdgt, new Point(520, 400), new Point(560, 160));
    window.DRAW = draw;
    return { dwell: WorldWdgt.preferencesAndSettings.dwellToArmMs, depth: WorldWdgt.preferencesAndSettings.dockBandDepth, cls: frame.constructor.name };
  });
  console.log('info', JSON.stringify(info));
  await L.frames(page, 6);
  const bar = await page.evaluate(() => { const b = TB.bar.bounds; return [Math.round(b.left() + b.width() / 2), Math.round(b.top() + b.height() / 2)]; });
  await L.shot(page, L.path.join(__dirname, 'out', `p1-${tag}-0-before.png`));
  const vp = page.viewport();
  const to = { left: [20, 380], right: [vp.width - 20, 380], top: [640, 14], bottom: [640, vp.height - 14] }[side];
  await L.drag(page, bar, to, { dwell: info.dwell + 400, beforeRelease: async () => {
    await page.mouse.move(to[0], to[1] + 1); await L.frames(page, 3);
    console.log('hover state', JSON.stringify(await page.evaluate(() => ({ armed: world.hand.dragEmbedArmed, band: world.hand.dragEmbedDockBand && { host: world.hand.dragEmbedDockBand.host.constructor.name, side: world.hand.dragEmbedDockBand.side }, declared: !!world.dragEmbedDockBandDeclared }))));
    await L.shot(page, L.path.join(__dirname, 'out', `p1-${tag}-1-hover.png`));
  } });
  await L.frames(page, 10);
  console.log('after', JSON.stringify(await page.evaluate(() => ({ log: ScreenDocks.log, parent: TB.parent && TB.parent.constructor.name, spec: TB.layoutSpec && TB.layoutSpec.constructor.name, bounds: TB.bounds.toString(), draw: DRAW.bounds.toString(), lists: Object.fromEntries(Object.entries(world.dockedFrames || {}).map(([k, v]) => [k, v.length])) }))));
  await L.shot(page, L.path.join(__dirname, 'out', `p1-${tag}-2-docked.png`));
  console.log('errors:', errors.length, errors.slice(0, 5));
  await browser.close();
})().catch((e) => { console.error('PROBE FAILED', e); process.exit(1); });

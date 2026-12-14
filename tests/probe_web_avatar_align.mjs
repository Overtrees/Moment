// 探针：Web 首页/编辑页头像恐龙构图对齐 iOS
// （用户 2026-12-11 裁定）。行为锁：双落点画布比
// 0.8891、偏移 (0.0538, 0.2346) 相对圆径，描边
// 外接框左距 0.191/顶距 0.337/宽 0.698，底边越
// 圆底由圆裁切；旧 size-8 底对齐负对照。横屏竖栏
// 圆径 56 同比例（--home-avatar 单源，用户指图续修）。
import fs from 'node:fs';
import { serveArg, makeChecker, launchBrowser, mobilePage, waitSplash } from './lib/harness.mjs';

const { base, server } = await serveArg();
import { webkit } from 'playwright-core';
const browser = process.env.MOMENT_ENGINE === 'webkit'
  ? await webkit.launch() : await launchBrowser();
const chk = makeChecker();
const ok = chk.ok;
const { page } = await mobilePage(browser, { init: ['hint'] });
page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 200)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await waitSplash(page).catch(() => {});
await page.waitForTimeout(800);

const measure = (pg, circleSel) => pg.evaluate((sel) => {
  const circle = document.querySelector(sel);
  const svg = circle && circle.querySelector('svg');
  if (!circle || !svg) return null;
  const c = circle.getBoundingClientRect();
  const s = svg.getBoundingClientRect();
  const raw = svg.getBBox(); const bb = { x: raw.x - 11, y: raw.y - 11, width: raw.width + 22, height: raw.height + 22 }; // getBBox 不含描边，补半宽 11
  const k = s.width / 512;
  return {
    D: c.width,
    canvasRatio: s.width / c.width,
    offX: (s.left - c.left) / c.width,
    offY: (s.top - c.top) / c.width,
    inkLeft: (s.left + bb.x * k - c.left) / c.width,
    inkTop: (s.top + bb.y * k - c.top) / c.width,
    inkW: (bb.width * k) / c.width,
    inkBottom: (s.top + (bb.y + bb.height) * k - c.top) / c.width,
    overflow: getComputedStyle(circle).overflow, transform: getComputedStyle(svg).transform, spanLeft: svg.parentElement.getBoundingClientRect().left - c.left, borderL: getComputedStyle(circle).borderLeftWidth,
    radius: getComputedStyle(circle).borderRadius,
  };
}, circleSel);

const near = (v, t, tol) => Math.abs(v - t) <= tol;
const assertAlign = (label, m) => {
  ok(`${label} 画布比=0.8891`, !!m && near(m.canvasRatio, 0.8891, 0.01), JSON.stringify(m));
  ok(`${label} 偏移=(0.0538,0.2346)`, !!m && near(m.offX, 0.0538, 0.012) && near(m.offY, 0.2346, 0.012), JSON.stringify(m));
  ok(`${label} 描边框左0.191/顶0.337/宽0.698`, !!m && near(m.inkLeft, 0.191, 0.015) && near(m.inkTop, 0.337, 0.015) && near(m.inkW, 0.698, 0.015), JSON.stringify(m));
  ok(`${label} 底边越圆底+圆裁切`, !!m && m.inkBottom > 1.03 && m.overflow === 'hidden', JSON.stringify(m));
};

const home = await measure(page, '.home-avatar-wrap > div');
assertAlign('① 首页头像', home);
if (process.env.MOMENT_SHOT_DIR) {
  fs.mkdirSync(process.env.MOMENT_SHOT_DIR, { recursive: true });
  await page.waitForTimeout(7000); // 开屏退场后截图
  await page.locator('.home-avatar-wrap').screenshot({ path: process.env.MOMENT_SHOT_DIR + '/web-home-avatar.png' });
  await page.screenshot({ path: process.env.MOMENT_SHOT_DIR + '/web-home.png' });
}

// 进编辑页量标题坞头像（同构图单源）
await page.evaluate(() => document.querySelector('.list-item').click());
await page.waitForSelector('.editor-avatar-button svg', { timeout: 15000 });
await page.waitForTimeout(600);
const editor = await measure(page, '.editor-avatar-button');
assertAlign('② 编辑页头像', editor);
ok('③ 双落点构图一致', !!home && !!editor
  && near(home.canvasRatio, editor.canvasRatio, 0.01)
  && near(home.offY, editor.offY, 0.012),
  JSON.stringify({ home, editor }));
if (process.env.MOMENT_SHOT_DIR) {
  await page.locator('.editor-avatar-button').screenshot({ path: process.env.MOMENT_SHOT_DIR + '/web-editor-avatar.png' });
  await page.screenshot({ path: process.env.MOMENT_SHOT_DIR + '/web-editor.png' });
}

// ④ 手机横屏竖栏头像（用户 2026-12-11 真机指图：
// 圆改 56 但恐龙按 72 派生放大裁切）：圆径 56 且
// 构图比例与竖屏逐值一致；编辑页横屏同锁。
const { page: land } = await mobilePage(browser, {
  init: ['hint'], ctx: { viewport: { width: 874, height: 402 }, hasTouch: true },
});
land.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 200)));
await land.goto(base, { waitUntil: 'load' });
await land.waitForSelector('.list-item', { timeout: 30000 });
await waitSplash(land).catch(() => {});
await land.waitForTimeout(800);
const landHome = await measure(land, '.home-avatar-wrap > div');
ok('④ 横屏首页圆径=56', !!landHome && near(landHome.D, 56, 2), JSON.stringify(landHome));
assertAlign('④ 横屏首页头像', landHome);
ok('④ 横竖构图比例一致', !!home && !!landHome
  && near(home.canvasRatio, landHome.canvasRatio, 0.01)
  && near(home.offX, landHome.offX, 0.012)
  && near(home.offY, landHome.offY, 0.012),
  JSON.stringify({ home, landHome }));
if (process.env.MOMENT_SHOT_DIR) {
  await land.waitForTimeout(7000);
  await land.locator('.home-avatar-wrap').screenshot({ path: process.env.MOMENT_SHOT_DIR + '/web-home-avatar-landscape.png' });
  await land.screenshot({ path: process.env.MOMENT_SHOT_DIR + '/web-home-landscape.png' });
}
await land.evaluate(() => document.querySelector('.list-item').click());
await land.waitForSelector('.editor-avatar-button svg', { timeout: 15000 });
await land.waitForTimeout(600);
const landEditor = await measure(land, '.editor-avatar-button');
assertAlign('④ 横屏编辑页头像', landEditor);
if (process.env.MOMENT_SHOT_DIR) {
  await land.locator('.editor-avatar-button').screenshot({ path: process.env.MOMENT_SHOT_DIR + '/web-editor-avatar-landscape.png' });
}
await land.close();

// ⑤ 深/浅双档线宽 computed（线 U 2026-12-14 真机
// 深色糊团：令牌须带 px 单位的长度值，computed
// 主线深 12px/浅 22px、白边深透明同宽 12px/浅
// 白 30px，锁真渲染值不锁源码字面）。
for (const [scheme, mainW, outW, outC] of [['dark','12px','12px','rgba(0, 0, 0, 0)'],['light','22px','30px','rgb(255, 255, 255)']]) {
  const { page: pg } = await mobilePage(browser, { init: ['hint'], ctx: { colorScheme: scheme } });
  await pg.goto(base, { waitUntil: 'load' });
  await pg.waitForSelector('.home-avatar-wrap svg', { timeout: 30000 });
  await waitSplash(pg).catch(() => {});
  const m = await pg.evaluate(() => {
    const gs = document.querySelectorAll('.home-avatar-wrap svg g');
    return [...gs].map(g => { const s = getComputedStyle(g); return { w: s.strokeWidth, c: s.stroke }; });
  });
  ok(`⑤ ${scheme} 白边组 ${outW}/${outC}`, m[0] && m[0].w === outW && m[0].c === outC, JSON.stringify(m));
  ok(`⑤ ${scheme} 主线组 ${mainW}`, m[1] && m[1].w === mainW, JSON.stringify(m));
  if (process.env.MOMENT_SHOT_DIR) {
    fs.mkdirSync(process.env.MOMENT_SHOT_DIR, { recursive: true });
    await pg.waitForTimeout(7000);
    await pg.locator('.home-avatar-wrap').screenshot({ path: `${process.env.MOMENT_SHOT_DIR}/web-dino-${scheme}.png` });
  }
  await pg.close();
}

await browser.close();

if (server) server.close();
console.log(chk.fails === 0 ? 'ALL PASS' : `WEBAVATARALIGN FAIL ${chk.fails}`);
process.exit(chk.fails ? 1 : 0);

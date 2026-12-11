// 探针：生产域端到端异常两项（云浏览器 2026-12-11）。
// 1 SW「点击更新」后页面约2分钟无响应须关标签重开；
// 2 桌面 1920 首页初入居中宽列、设置返回/刷新后左窄列。
// 行为锁：1920 三态容器几何一致居中；更新点击有界重载。
import fs from 'node:fs';
import path from 'node:path';
import { serveArg, serveDist, distArg, makeChecker, launchBrowser, mobilePage, waitSplash } from './lib/harness.mjs';

const { base, server } = await serveArg();
const browser = await launchBrowser();
const chk = makeChecker();
const ok = chk.ok;

const geo = (page) => page.evaluate(() => {
  const c = document.querySelector('.container');
  if (!c) return null;
  const b = c.getBoundingClientRect();
  const cs = getComputedStyle(c);
  const card = document.querySelector('.container .swipe-wrapper, .container .img-card');
  const cb = card ? card.getBoundingClientRect() : null;
  return {
    iw: innerWidth, x: Math.round(b.x), w: Math.round(b.width),
    right: Math.round(innerWidth - b.right),
    cols: cs.gridTemplateColumns, display: cs.display,
    maxW: cs.maxWidth, ml: cs.marginLeft, mr: cs.marginRight,
    cardX: cb ? Math.round(cb.x) : null, cardW: cb ? Math.round(cb.width) : null,
    bodyW: document.body.getBoundingClientRect().width,
    docW: document.documentElement.clientWidth,
  };
});

const { page } = await mobilePage(browser, {
  init: ['hint'],
  ctx: { viewport: { width: 1920, height: 1080 }, hasTouch: false },
});
page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 200)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await waitSplash(page).catch(() => {});
await page.waitForTimeout(1000);
const g0 = await geo(page);
console.log('初入', JSON.stringify(g0));

// 进设置再返回
await page.click('h1.page-title');
await page.waitForSelector('.backup-card .set-row', { timeout: 15000 });
await page.waitForTimeout(700);
console.log('设置页 container', JSON.stringify(await geo(page)));
await page.locator('.editor-fab.left').click();
await page.waitForSelector('.container .list-item', { timeout: 15000 }).catch(() => {});
await page.waitForTimeout(1000);
const g1 = await geo(page);
console.log('设置返回', JSON.stringify(g1));

await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await waitSplash(page).catch(() => {});
await page.waitForTimeout(1000);
const g2 = await geo(page);
console.log('刷新后', JSON.stringify(g2));

for (const [name, g] of [['初入', g0], ['设置返回', g1], ['刷新后', g2]]) {
  ok(`${name} 1920 容器居中宽列`, !!g && g.w >= 1200 && Math.abs(g.x - g.right) <= 2,
    JSON.stringify(g));
}
ok('三态几何一致', !!g0 && !!g1 && !!g2
  && Math.abs(g0.x - g1.x) <= 2 && Math.abs(g0.x - g2.x) <= 2
  && Math.abs(g0.w - g1.w) <= 2 && Math.abs(g0.w - g2.w) <= 2);

// ── SW 换代：同 dist 只换 sw.js VERSION 戳触发更新提示 ──
{
  const dist = distArg();
  const swSrc = fs.readFileSync(path.join(dist, 'sw.js'), 'utf8');
  let ver = 'probev1';
  const dyn = await serveDist({
    dist,
    routes: {
      '/sw.js': () => ['text/javascript',
        swSrc.replace(/VERSION = '[^']+'/, `VERSION = '${ver}'`)],
    },
  });
  const { page: p2 } = await mobilePage(browser, {
    init: ['hint'],
    ctx: { viewport: { width: 1280, height: 800 }, hasTouch: false },
  });
  p2.on('pageerror', (e) => console.log('PAGEERROR2', String(e).slice(0, 200)));
  await p2.goto(dyn.base, { waitUntil: 'load' });
  await p2.waitForSelector('.list-item', { timeout: 30000 });
  await waitSplash(p2).catch(() => {});
  await p2.waitForFunction(() => !!navigator.serviceWorker.controller, null, { timeout: 15000 });
  ver = 'probev2';
  await p2.evaluate(async () => {
    const reg = await navigator.serviceWorker.getRegistration();
    await reg.update();
  });
  const shown = await p2.waitForSelector('#mn-swupd .mn-swupd-btn', { timeout: 20000 })
    .then(() => true).catch(() => false);
  ok('SW 换代出更新提示', shown);
  if (shown) {
    const t0 = Date.now();
    const nav = p2.waitForEvent('framenavigated', { timeout: 30000 })
      .then(() => true).catch(() => false);
    await p2.evaluate(() => document.querySelector('#mn-swupd .mn-swupd-btn').click());
    const back = (await nav)
      && await p2.waitForSelector('.list-item', { timeout: 30000 })
        .then(() => true).catch(() => false);
    const dt = Date.now() - t0;
    console.log('更新点击→列表可交互 ms', dt);
    ok('更新点击有界重载（<15s 列表回来）', back && dt < 15000, `${dt}ms`);
    const responsive = await p2.evaluate(() => 1 + 1).catch(() => null);
    ok('重载后主线程响应', responsive === 2);
  }
  dyn.server.close();
}

await browser.close();
if (server) server.close();
chk.finish();

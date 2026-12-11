// 探针：Web 首页搜索恢复原有形态（用户 2026-12-11
// 裁定，退役 1.0.6 底部键盘胶囊）。行为锁：右上原地
// 展开几何 + 命中/空态/收起 + 底部胶囊负对照
// （--search-kb 不写、面板非 fixed 底部）。
import fs from 'node:fs';
import { serveArg, makeChecker, launchBrowser, mobilePage, waitSplash } from './lib/harness.mjs';

const { base, server } = await serveArg();
const browser = await launchBrowser();
const chk = makeChecker();
const ok = chk.ok;
const { page } = await mobilePage(browser, { init: ['hint'] });
page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 200)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await waitSplash(page).catch(() => {});
await page.waitForTimeout(800);

const titles = async () => {
  const ts = await page.locator('.item-title-text, .img-card-title-text').allInnerTexts();
  return ts.map((t) => t.trim()).filter((t) => t && t !== '新建笔记');
};

// ① 触发钮在右上，点击原地展开（面板同锚右上）
const trig = await page.locator('.glass-search-trigger').boundingBox();
ok('① 触发钮在右上', !!trig && trig.y < 100 && trig.x + trig.width > 393 - 40,
  JSON.stringify(trig));
await page.click('.glass-search-trigger');
await page.waitForSelector('.glass-search-panel', { timeout: 8000 });
await page.waitForTimeout(300);
const geo = await page.evaluate(() => {
  const p = document.querySelector('.glass-search-panel');
  const i = document.querySelector('.glass-search-input');
  const b = p.getBoundingClientRect();
  const cs = getComputedStyle(p);
  return {
    pos: cs.position, top: b.top, rightGap: innerWidth - b.right,
    bottomGap: innerHeight - b.bottom, w: b.width, h: b.height,
    inputW: i.getBoundingClientRect().width,
    focused: document.activeElement === i,
    kbVar: document.documentElement.style.getPropertyValue('--search-kb'),
  };
});
ok('① 面板 absolute 右上原地展开（非 fixed 底部）',
  geo.pos === 'absolute' && Math.abs(geo.top - trig.y) <= 2 && geo.top < 100 && Math.abs(geo.rightGap - 20) <= 2 && geo.bottomGap > 300,
  JSON.stringify(geo));
ok('① 输入宽恢复 140 档且自动聚焦',
  geo.inputW >= 130 && geo.inputW <= 160 && geo.focused, JSON.stringify(geo));
ok('① 负对照：--search-kb 未写入（键盘跟随退役）', geo.kbVar === '', JSON.stringify(geo));
if (process.env.MOMENT_SHOT_DIR) {
  fs.mkdirSync(process.env.MOMENT_SHOT_DIR, { recursive: true });
  await page.screenshot({ path: process.env.MOMENT_SHOT_DIR + '/web-search-expanded.png' });
}

// ② 命中：种子《使用指南》在列
await page.keyboard.type('使用指南', { delay: 20 });
await page.waitForTimeout(600);
const hit = await titles();
ok('② 命中种子篇', hit.includes('使用指南'), hit.join(','));
if (process.env.MOMENT_SHOT_DIR) {
  await page.screenshot({ path: process.env.MOMENT_SHOT_DIR + '/web-search-hit.png' });
}

// ③ 空态：不存在词零结果 + 空态面
await page.keyboard.press('Control+a');
await page.keyboard.type('不存在xyz', { delay: 20 });
await page.waitForTimeout(600);
const empty = await titles();
ok('③ 未命中零结果呈空态',
  empty.length === 0 && (await page.locator('.empty-state').count()) >= 1,
  empty.join(','));
if (process.env.MOMENT_SHOT_DIR) {
  await page.screenshot({ path: process.env.MOMENT_SHOT_DIR + '/web-search-empty.png' });
}

// ④ Esc 收起回触发钮；再展开后失焦收起（原有口径）
await page.keyboard.press('Escape');
await page.waitForTimeout(300);
ok('④ Esc 收起回触发钮',
  (await page.locator('.glass-search-panel').count()) === 0
    && (await page.locator('.glass-search-trigger').count()) === 1);
await page.click('.glass-search-trigger');
await page.waitForSelector('.glass-search-panel', { timeout: 8000 });
await page.waitForTimeout(200);
await page.mouse.click(60, 500);
await page.waitForTimeout(400);
ok('④ 失焦收起回触发钮（原有 onblur 口径）',
  (await page.locator('.glass-search-panel').count()) === 0
    && (await page.locator('.glass-search-trigger').count()) === 1);

await browser.close();
if (server) server.close();
console.log(chk.fails === 0 ? 'ALL PASS' : `WEBSEARCHRESTORE FAIL ${chk.fails}`);
process.exit(chk.fails ? 1 : 0);

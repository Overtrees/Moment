// 探针：Web 语言页卡片上下间距（用户 2026-12-11
// 真机图五卡贴连）。行为锁：语言页五卡相邻间距
// = --card-gap 令牌（iOS E1 卡间隔同值）；同组机制
// 首页时间流卡、设置外观组卡同距；负对照：单卡
// 分组卡（backup-card 多行分隔线形态）不被 gap
// 拆开、宽屏首页 grid gap 14 不变。
import fs from 'node:fs';
import { serveArg, makeChecker, launchBrowser, mobilePage, waitSplash } from './lib/harness.mjs';

const { base, server } = await serveArg();
const browser = await launchBrowser();
const chk = makeChecker();
const ok = chk.ok;
const shot = async (page, name) => {
  if (!process.env.MOMENT_SHOT_DIR) return;
  fs.mkdirSync(process.env.MOMENT_SHOT_DIR, { recursive: true });
  await page.screenshot({ path: `${process.env.MOMENT_SHOT_DIR}/${name}.png` });
};
const gaps = (page, sel) => page.evaluate((s) => {
  const els = [...document.querySelectorAll(s)];
  const out = [];
  for (let i = 1; i < els.length; i++) {
    const a = els[i - 1].getBoundingClientRect();
    const b = els[i].getBoundingClientRect();
    out.push(+(b.top - a.bottom).toFixed(2));
  }
  return out;
}, sel);

const { page } = await mobilePage(browser, {
  init: ['hint'],
  ctx: { viewport: { width: 393, height: 852 }, hasTouch: true },
});
page.on('pageerror', (e) => console.log('PAGEERROR', String(e).slice(0, 200)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await waitSplash(page, { timeout: 60000, swallow: false });
await page.waitForTimeout(700);

// 首页时间流卡距（同组机制负对照面：不回归；只量
// 同组内相邻卡，组间 section-header 不入账）
const homeGaps = await page.evaluate(() => {
  const out = [];
  for (const g of document.querySelectorAll('.container .list-group')) {
    const els = [...g.querySelectorAll(':scope > .swipe-wrapper, :scope > .img-card, :scope > .card-expand-wrapper')];
    for (let i = 1; i < els.length; i++) {
      out.push(+(els[i].getBoundingClientRect().top
        - els[i - 1].getBoundingClientRect().bottom).toFixed(2));
    }
  }
  return out;
});
// 卡距期望出 --card-gap 令牌现值（线 BU 锁行为
// 改判）：令牌改值时期望随令牌走，不复制字面。
const cardGapPx = await page.evaluate(() =>
  parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--card-gap')));
const nearGap = (g) => Math.abs(g - cardGapPx) < 0.6;
ok('首页卡距全随 --card-gap 令牌', homeGaps.length > 0 && homeGaps.every(nearGap),
  JSON.stringify([homeGaps, cardGapPx]));

// 进设置 → 外观组卡距 + 数据组单卡不拆
await page.click('h1.page-title');
await page.waitForSelector('.backup-card .set-row', { timeout: 15000 });
await page.waitForTimeout(700);
const setGaps = await gaps(page, '.page-content .list-group .swipe-wrapper');
ok('设置外观组卡距随令牌', setGaps.length === 1 && nearGap(setGaps[0]),
  JSON.stringify(setGaps));
const backupRows = await page.evaluate(() => {
  const card = document.querySelector('.backup-card');
  const rows = [...card.querySelectorAll('.set-row')];
  return { n: rows.length,
    gap: rows.length > 1
      ? +(rows[1].getBoundingClientRect().top - rows[0].getBoundingClientRect().bottom).toFixed(2)
      : null };
});
ok('数据组单卡多行不被拆（行距≈分隔线）',
  backupRows.n >= 2 && Math.abs(backupRows.gap) < 1.6, JSON.stringify(backupRows));
await shot(page, 'web-settings-card-gap');

// 进语言页：五卡间距
await page.locator('.list-item:has-text("语言")').first().click();
await page.waitForSelector('.lang-state', { timeout: 15000 });
await page.waitForTimeout(700);
const lang = await page.evaluate(() => ({
  n: document.querySelectorAll('.page-content .list-group .list-item').length,
  token: getComputedStyle(document.documentElement).getPropertyValue('--card-gap').trim(),
  groupGap: getComputedStyle(document.querySelector('.page-content .list-group')).rowGap,
}));
const langGaps = await gaps(page, '.page-content .list-group .list-item');
ok('语言页五卡在位', lang.n === 5, JSON.stringify(lang));
ok('语言卡相邻间距随令牌', langGaps.length === 4 && langGaps.every(nearGap),
  JSON.stringify(langGaps));
ok('组 gap 消费 --card-gap 令牌',
  Math.abs(parseFloat(lang.groupGap) - parseFloat(lang.token)) < 0.6
    && Math.abs(parseFloat(lang.token) - cardGapPx) < 0.6, JSON.stringify(lang));
await shot(page, 'web-language-card-gap');

await browser.close();
server?.close();
console.log(chk.fails === 0
  ? `WEB-LANGUAGE-CARD-GAP ALL PASS (${chk.pass}/${chk.total})`
  : `WEB-LANGUAGE-CARD-GAP FAIL ${chk.fails}/${chk.total}`);
process.exit(chk.fails ? 1 : 0);

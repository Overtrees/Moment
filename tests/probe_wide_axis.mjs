// 线 CV 探针：Web 子页宽屏同轴量测（平板/桌面/宽屏三档重点 + 手机两档回归）。
// 量测：每页 .page-content 盒宽与左缘、表单列数（columns 实测分组 x 坐标聚类）、
// 卡网格列数与卡宽、页头返回钮左缘与容器左缘差。截图落 /tmp/cv-shots/。
// 用法：node probe_wide_axis.mjs [base]
import { chromium } from 'playwright-core';
import { launchBrowser } from './lib/launch.mjs';
import fs from 'node:fs';

const base = process.argv[2] || 'http://localhost:8096/';
fs.mkdirSync('/tmp/cv-shots', { recursive: true });
const browser = await launchBrowser();

const TIERS = [
  { name: 'phone-portrait', width: 393, height: 852 },
  { name: 'phone-landscape', width: 852, height: 393 },
  { name: 'tablet', width: 1024, height: 768 },
  { name: 'desktop', width: 1440, height: 900 },
  { name: 'wide', width: 1920, height: 1080 },
];

async function openSettings(page) {
  await page.click('h1.page-title');
  await page.waitForSelector('.page-content', { timeout: 15000 });
  await page.waitForTimeout(700);
}
async function measure(page, label) {
  return await page.evaluate((label) => {
    const pc = document.querySelector('.page-current .page-content') || document.querySelector('.page-content');
    const fab = document.querySelector('.editor-fab.left');
    const r = pc ? pc.getBoundingClientRect() : null;
    const fr = fab ? fab.getBoundingClientRect() : null;
    const groups = [...document.querySelectorAll('.set-groups > div, .backup-groups > div, .diag-groups > div')]
      .filter((el) => !el.classList.contains('page-gap'));
    const xs = [...new Set(groups.map((el) => Math.round(el.getBoundingClientRect().left)))];
    const cards = [...document.querySelectorAll('.gesture-grid .gesture-row, .recycle-entries .recycle-row, .lang-group .list-item')];
    const cardXs = [...new Set(cards.map((el) => Math.round(el.getBoundingClientRect().left)))];
    const cardW = cards.length ? Math.round(cards[0].getBoundingClientRect().width) : null;
    return {
      label,
      contentW: r ? Math.round(r.width) : null,
      contentLeft: r ? Math.round(r.left) : null,
      fabLeft: fr ? Math.round(fr.left) : null,
      fabAxisDiff: r && fr ? Math.round(fr.left - r.left) : null,
      formCols: xs.length || null,
      cardCols: cardXs.length || null,
      cardW,
    };
  }, label);
}

const results = [];
for (const tier of TIERS) {
  const ctx = await browser.newContext({ viewport: { width: tier.width, height: tier.height } });
  const page = await ctx.newPage();
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  await page.waitForFunction(() => !document.getElementById('mn-splash'), null, { timeout: 15000, polling: 100 }).catch(() => {});
  await page.waitForTimeout(600);
  await page.screenshot({ path: `/tmp/cv-shots/${tier.name}-home.png` });

  await openSettings(page);
  const mSet = await measure(page, 'settings'); results.push({ tier: tier.name, ...mSet }); console.log(JSON.stringify({ tier: tier.name, ...mSet }));
  await page.screenshot({ path: `/tmp/cv-shots/${tier.name}-settings.png` });

  // 手势速览
  await page.evaluate(() => {
    const rows = [...document.querySelectorAll('.set-row')];
    const t = rows.find((el) => el.textContent.includes('手势'));
    if (t) t.click();
  });
  await page.waitForTimeout(800);
  const mGes = await measure(page, 'gestures'); results.push({ tier: tier.name, ...mGes }); console.log(JSON.stringify({ tier: tier.name, ...mGes }));
  await page.screenshot({ path: `/tmp/cv-shots/${tier.name}-gestures.png` });
  await page.click('.editor-fab.left');
  await page.waitForTimeout(800);

  // 备份与恢复
  await page.evaluate(() => {
    const rows = [...document.querySelectorAll('.set-row')];
    const t = rows.find((el) => el.textContent.includes('备份'));
    if (t) t.click();
  });
  await page.waitForTimeout(800);
  const mBak = await measure(page, 'backup'); results.push({ tier: tier.name, ...mBak }); console.log(JSON.stringify({ tier: tier.name, ...mBak }));
  await page.screenshot({ path: `/tmp/cv-shots/${tier.name}-backup.png` });
  await page.click('.editor-fab.left');
  await page.waitForTimeout(800);

  // 回收页
  await page.evaluate(() => {
    const rows = [...document.querySelectorAll('.set-row')];
    const t = rows.find((el) => el.textContent.includes('回收'));
    if (t) t.click();
  });
  await page.waitForTimeout(800);
  const mRec = await measure(page, 'recycle'); results.push({ tier: tier.name, ...mRec }); console.log(JSON.stringify({ tier: tier.name, ...mRec }));
  await page.screenshot({ path: `/tmp/cv-shots/${tier.name}-recycle.png` });

  await ctx.close();
}
await browser.close();
// 行为锁（线 CV）：宽屏三档容器认 --grid-cap 单轴、铬面同轴差 36、表单多列、卡宽 ≥260；手机档容器满宽回归。
let fail = 0;
const chk = (name, cond, extra) => { console.log((cond ? '✓ ' : '✗ ') + name + (extra ? ' ' + extra : '')); if (!cond) fail++; };
const at = (tier, label) => results.find((r) => r.tier === tier && r.label === label);
chk('desktop 设置容器=1240', at('desktop', 'settings')?.contentW === 1240, JSON.stringify(at('desktop', 'settings')));
chk('wide 设置容器=1560', at('wide', 'settings')?.contentW === 1560, JSON.stringify(at('wide', 'settings')));
chk('tablet 设置容器=856 封顶', at('tablet', 'settings')?.contentW === 856, JSON.stringify(at('tablet', 'settings')));
chk('desktop 铬面同轴差=36', at('desktop', 'settings')?.fabAxisDiff === 36);
chk('desktop 设置表单≥3列', (at('desktop', 'settings')?.formCols ?? 0) >= 3);
chk('tablet 设置表单=2列', at('tablet', 'settings')?.formCols === 2);
chk('desktop 手势卡宽≥260', (at('desktop', 'gestures')?.cardW ?? 0) >= 260, JSON.stringify(at('desktop', 'gestures')));
chk('desktop 手势卡列≥3', (at('desktop', 'gestures')?.cardCols ?? 0) >= 3);
chk('phone-portrait 设置单列回归', at('phone-portrait', 'settings')?.formCols === 1);
chk('phone-portrait 容器满宽回归', at('phone-portrait', 'settings')?.contentW === 393);
console.log(fail ? `FAIL ${fail}` : 'ALL PASS');
process.exit(fail ? 1 : 0);

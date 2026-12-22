// README Web 组截图重拍（线 CV）：1440×900 浅色，五页顺序同 README 口径。
// 用法：node shoot_readme_web.mjs [base]
import { chromium } from 'playwright-core';
import { exe } from '../tests/lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8097/';
const out = new URL('../screenshots/', import.meta.url).pathname;
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 }, colorScheme: 'light' });
const page = await ctx.newPage();
// 布局稳定等待：文档高+首个关键面矩形连续 3 轮不变才继续，
// 不睡固定时（慢机未落定截图/快机白等）。
async function waitStable() {
  await page.evaluate(() => { window.__stableN = 0; window.__stableSig = ''; });
  await page.waitForFunction(() => {
    const el = document.querySelector('.editor-body, .page-content, .list-item');
    const r = el ? el.getBoundingClientRect() : { top: 0, left: 0, width: 0, height: 0 };
    const sig = [document.documentElement.scrollHeight, innerWidth, innerHeight,
      Math.round(r.top), Math.round(r.left), Math.round(r.width), Math.round(r.height),
      document.querySelectorAll('.list-item').length].join('|');
    if (sig === window.__stableSig) window.__stableN += 1;
    else { window.__stableSig = sig; window.__stableN = 0; }
    return window.__stableN >= 3;
  }, null, { timeout: 15000, polling: 100 }).catch(() => {});
}
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await page.waitForFunction(() => !document.getElementById('mn-splash'), null, { timeout: 15000, polling: 100 }).catch(() => {});
await waitStable();
await page.screenshot({ path: out + 'web-home.jpg', type: 'jpeg', quality: 88 });

await page.click('h1.page-title');
await page.waitForSelector('.page-content', { timeout: 15000 });
await waitStable();
await page.screenshot({ path: out + 'web-settings.jpg', type: 'jpeg', quality: 88 });

await page.evaluate(() => {
  const t = [...document.querySelectorAll('.set-row')].find((el) => el.textContent.includes('手势'));
  if (t) t.click();
});
await waitStable();
await page.screenshot({ path: out + 'web-gestures.jpg', type: 'jpeg', quality: 88 });
await page.click('.editor-fab.left');
await waitStable();
await page.click('.editor-fab.left');
await waitStable();

async function openNote(title) {
  await page.evaluate(() => window.scrollTo(0, document.body.scrollHeight));
  await waitStable();
  const box = await page.evaluate((title) => {
    const cards = [...document.querySelectorAll('.swipe-wrapper, .img-card, .list-item')];
    const t = cards.find((el) => el.textContent.includes(title));
    if (!t) return null;
    t.scrollIntoView({ block: 'center' });
    const r = t.getBoundingClientRect();
    return { x: r.left + r.width / 2, y: r.top + Math.min(r.height / 2, 80) };
  }, title);
  if (!box) throw new Error('note card not found: ' + title);
  await waitStable();
  await page.mouse.click(box.x, box.y);
  await page.waitForSelector('.editor-body', { timeout: 15000 });
  await waitStable();
}
await openNote('最近在听的歌');
// 音乐卡解析等待：种子卡 status=loading，打开时 hydrate 逐张联网解析
// （骨架 → ready/error）。只等布局稳定会拍到未解析的重试胶囊，故条件
// 等待到无骨架、无 error 卡、封面图全部成图（complete 且
// naturalWidth>0）再 decode 落图；超时直接抛错、不出坏图。
await page.waitForFunction(() => {
  const covers = [...document.querySelectorAll('.lkc-cover img')];
  return document.querySelectorAll('.link-card-skeleton').length === 0
    && document.querySelectorAll('.music-card-error').length === 0
    && document.querySelectorAll('.lkc-title').length > 0
    && covers.length > 0
    && covers.every((img) => img.complete && img.naturalWidth > 0);
}, null, { timeout: 60000, polling: 200 });
await page.evaluate(() => Promise.all(
  [...document.querySelectorAll('.lkc-cover img')].map((img) => img.decode().catch(() => {}))));
await waitStable();
await page.screenshot({ path: out + 'web-music.jpg', type: 'jpeg', quality: 88 });
await page.click('.editor-fab.left');
await waitStable();

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await waitStable();
await page.click('.glass-search-trigger');
await waitStable();
await page.keyboard.type('阳台小花园');
await waitStable();
await page.evaluate(() => {
  const t = [...document.querySelectorAll('*')].find((el) => el.children.length === 0 && el.textContent.trim() === '阳台小花园手记');
  if (t) t.click();
});
await page.waitForSelector('.editor-body', { timeout: 15000 });
await waitStable();
await page.evaluate(() => {
  const b = [...document.querySelectorAll('*')].find((el) => el.children.length === 0 && el.textContent.trim() === '知道了');
  if (b) b.click();
});
await waitStable();
await page.screenshot({ path: out + 'web-editor-studio.jpg', type: 'jpeg', quality: 88 });

await browser.close();
console.log('done');

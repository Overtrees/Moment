// README Web 组截图重拍（线 CV）：1440×900 浅色，五页顺序同 README 口径。
// 用法：node shoot_readme_web.mjs [base]
import { chromium } from 'playwright-core';
import { exe } from '../tests/lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8097/';
const out = new URL('../screenshots/', import.meta.url).pathname;
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 }, colorScheme: 'light' });
const page = await ctx.newPage();
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await page.waitForFunction(() => !document.getElementById('mn-splash'), null, { timeout: 15000, polling: 100 }).catch(() => {});
await page.waitForTimeout(1200);
await page.screenshot({ path: out + 'web-home.jpg', type: 'jpeg', quality: 88 });

await page.click('h1.page-title');
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.waitForTimeout(900);
await page.screenshot({ path: out + 'web-settings.jpg', type: 'jpeg', quality: 88 });

await page.evaluate(() => {
  const t = [...document.querySelectorAll('.set-row')].find((el) => el.textContent.includes('手势'));
  if (t) t.click();
});
await page.waitForTimeout(900);
await page.screenshot({ path: out + 'web-gestures.jpg', type: 'jpeg', quality: 88 });
await page.click('.editor-fab.left');
await page.waitForTimeout(800);
await page.click('.editor-fab.left');
await page.waitForTimeout(800);

async function openNote(title) {
  await page.evaluate(() => window.scrollTo(0, document.body.scrollHeight));
  await page.waitForTimeout(600);
  const box = await page.evaluate((title) => {
    const cards = [...document.querySelectorAll('.swipe-wrapper, .img-card, .list-item')];
    const t = cards.find((el) => el.textContent.includes(title));
    if (!t) return null;
    t.scrollIntoView({ block: 'center' });
    const r = t.getBoundingClientRect();
    return { x: r.left + r.width / 2, y: r.top + Math.min(r.height / 2, 80) };
  }, title);
  if (!box) throw new Error('note card not found: ' + title);
  await page.waitForTimeout(400);
  await page.mouse.click(box.x, box.y);
  await page.waitForSelector('.editor-body', { timeout: 15000 });
  await page.waitForTimeout(1500);
}
await openNote('最近在听的歌');
await page.screenshot({ path: out + 'web-music.jpg', type: 'jpeg', quality: 88 });
await page.click('.editor-fab.left');
await page.waitForTimeout(900);

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 30000 });
await page.waitForTimeout(1200);
await page.click('.glass-search-trigger');
await page.waitForTimeout(600);
await page.keyboard.type('阳台小花园');
await page.waitForTimeout(1200);
await page.evaluate(() => {
  const t = [...document.querySelectorAll('*')].find((el) => el.children.length === 0 && el.textContent.trim() === '阳台小花园手记');
  if (t) t.click();
});
await page.waitForSelector('.editor-body', { timeout: 15000 });
await page.waitForTimeout(1500);
await page.evaluate(() => {
  const b = [...document.querySelectorAll('*')].find((el) => el.children.length === 0 && el.textContent.trim() === '知道了');
  if (b) b.click();
});
await page.waitForTimeout(500);
await page.screenshot({ path: out + 'web-editor-studio.jpg', type: 'jpeg', quality: 88 });

await browser.close();
console.log('done');

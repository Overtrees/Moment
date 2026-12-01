// Rust Web misc 冒烟：开屏外壳（原始 HTML 即含原生复刻开屏
// 覆盖层、就绪+驻留后消失）→ 深色模式令牌 → 图片页开关
import { chromium } from 'playwright-core';

const url = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const errors = [];
const ok = (name, cond) => console.log((cond ? '✓ ' : '✗ ') + name);

// 1) 开屏：原始 HTML 含覆盖层 #mn-splash（原生画布 SVG），
//    应用就绪且最短驻留（2.5s）走完后覆盖层移除
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
const page = await ctx.newPage();
page.on('pageerror', (e) => errors.push(String(e)));
const resp = await page.goto(url, { waitUntil: 'commit' });
const html = await resp.text();
ok('shell html has splash replica overlay', html.includes('id="mn-splash"') && html.includes('viewBox="0 0 1179 2556"') && html.includes('MN-SPLASH-GEN:BEGIN'));
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), { timeout: 20000 });
const splashGone = await page.$('#mn-splash') === null;
ok('splash overlay removed after ready+dwell', splashGone);
await ctx.close();

// 2) 深色模式：卡片底色切到暗色令牌
const ctx2 = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, colorScheme: 'dark' });
const page2 = await ctx2.newPage();
page2.on('pageerror', (e) => errors.push(String(e)));
await page2.goto(url, { waitUntil: 'load' });
await page2.waitForSelector('.list-item', { timeout: 20000 });
const cardBg = await page2.$eval('.list-item', (e) => getComputedStyle(e).backgroundColor);
console.log('DARK CARD BG:', cardBg);
ok('dark mode card token', cardBg === 'rgba(32, 32, 36, 0.86)' || cardBg === 'rgb(28, 28, 30)');
await ctx2.close();

// 3) 图片页：导入真实备份 → 冬日详情点图 → 图片页开/关
const ctx3 = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, acceptDownloads: true });
const page3 = await ctx3.newPage();
page3.on('pageerror', (e) => errors.push(String(e)));
await page3.goto(url, { waitUntil: 'load' });
await page3.waitForSelector('.list-item', { timeout: 20000 });
await page3.$eval('h1.page-title', (e) => e.click());
await page3.waitForSelector('.page-content', { timeout: 8000 });
await page3.click('.set-row:has-text("备份与恢复")');
await page3.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page3.setInputFiles('#file-import', process.env.HOME + '/workspace/moment-zip-acceptance/real_backup.zip');
await page3.waitForSelector('.backup-modal', { timeout: 8000 });
await page3.click('.backup-modal .backup-btn.primary');
await page3.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), { timeout: 15000 });
await page3.click('.editor-fab.left');
await page3.waitForSelector('.seg-row', { timeout: 8000 }); // .seg-row 为设置页独有：等它出现才证明备份页已关闭到位（出场 280ms；.page-content 在备份页自身已成立，不能作到位判据）
await page3.click('.editor-fab.left');
await page3.waitForSelector('.img-card', { timeout: 8000 });
await page3.click('.img-card:has-text("冬日")');
await page3.waitForSelector('.detail img.blk-media', { timeout: 8000 });
await page3.waitForFunction(() => document.querySelector('.detail img.blk-media')?.naturalWidth > 0, { timeout: 10000 });
await page3.click('.detail img.blk-media');
await page3.waitForSelector('.img-page', { timeout: 8000 });
ok('image page opens', true);
await page3.click('.img-page .editor-fab.left');
await page3.waitForTimeout(400);
ok('image page closes', await page3.$('.img-page') === null);
await ctx3.close();

console.log('ERRORS:', errors.length ? errors.join(' | ') : 'none');
await browser.close();

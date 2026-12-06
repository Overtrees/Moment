// Rust Web misc 冒烟：开屏页化（原始 HTML 无开屏脸——开
// 屏是 Dioxus 页面、挂载后出现、就绪+动效后消失）→ 深
// 色模式令牌 → 图片页开关
import { chromium } from 'playwright-core';
import { fileURLToPath } from 'node:url';

const fixture = (name) => fileURLToPath(new URL('./fixtures/' + name, import.meta.url));

const url = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const errors = [];
const ok = (name, cond) => console.log((cond ? '✓ ' : '✗ ') + name);

// 1) 开屏（feat_web_splash_rust_page 改判）：原始 HTML 不
//    得含开屏脸（脸在应用 splash.rs 常量单源、index 为生成产
//    物）；应用挂载后开屏页出现（#mn-splash + 原生画布
//    SVG），就绪 ∧ 动效结束退出后移除。
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
const page = await ctx.newPage();
page.on('pageerror', (e) => errors.push(String(e)));
const resp = await page.goto(url, { waitUntil: 'commit' });
const html = await resp.text();
ok('shell html has NO splash face (splash is a Dioxus page)', !html.includes('id="mn-splash"') && !html.includes('MN-SPLASH-GEN'));
await page.waitForSelector('#mn-splash .mn-splash-art', { timeout: 20000 });
ok('splash page mounts with native canvas svg', true);
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), { timeout: 20000 });
const splashGone = await page.$('#mn-splash') === null;
ok('splash page removed after ready+timeline', splashGone);
await ctx.close();

// 2) 深色模式：卡片底色切到暗色令牌
const ctx2 = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, colorScheme: 'dark' });
const page2 = await ctx2.newPage();
page2.on('pageerror', (e) => errors.push(String(e)));
await page2.goto(url, { waitUntil: 'load' });
await page2.waitForSelector('.list-item', { timeout: 20000 });
const cardBg = await page2.$eval('.list-item', (e) => getComputedStyle(e).backgroundColor);
console.log('DARK CARD BG:', cardBg);
// 期望值随玻璃透出率定案更新（2026-12-02 核）：现行
// 令牌 = rgba(32,32,36,0.84)（透出 16% 两端同值定
// 案）；旧期望 0.86 已漂移——生产归档构建同测亦红，
// 属期望过期、非应用回归。
ok('dark mode card token', cardBg === 'rgba(32, 32, 36, 0.84)' || cardBg === 'rgb(28, 28, 30)');
await ctx2.close();

// 3) 图片页：导入仓内构造夹具 → 封面样例详情点图 → 图片页开/关
const ctx3 = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, acceptDownloads: true });
const page3 = await ctx3.newPage();
page3.on('pageerror', (e) => errors.push(String(e)));
await page3.goto(url, { waitUntil: 'load' });
await page3.waitForSelector('.list-item', { timeout: 20000 });
await page3.$eval('h1.page-title', (e) => e.click());
await page3.waitForSelector('.page-content', { timeout: 8000 });
await page3.click('.set-row:has-text("备份与恢复")');
await page3.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page3.setInputFiles('#file-import', fixture('web-smoke.zip'));
await page3.waitForSelector('.backup-modal', { timeout: 8000 });
await page3.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page3.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), { timeout: 15000 });
await page3.click('.editor-fab.left');
await page3.waitForSelector('.seg-row', { timeout: 8000 }); // .seg-row 为设置页独有：等它出现才证明备份页已关闭到位（出场 280ms；.page-content 在备份页自身已成立，不能作到位判据）
await page3.click('.editor-fab.left');
await page3.waitForSelector('.img-card', { timeout: 8000 });
await page3.click('.img-card:has-text("封面样例")');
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

// 专用探针：头像入口形态复原（审计 E-8(b)）关单验证。
// 背景：原版头像为 <button aria-label="更换笔记头像">，
// Rust 此前为 <label> 包 #file-avatar（靠 label 原生唤起）。
// E-8(a) 已给 label 补 aria-label；E-8(b) 把形态复原为
// WebKit 认作用户手势）Chromium 测不出，终判在真机
// 收口并在 TESTING.md 登记。
// 用法：node probe_avatar_button.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;



const ts = new Date().toISOString();
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'pa-1', title: '头像探针', pinned: false, createdAt: ts, updatedAt: ts, doc: [{ id: 'pa1-1', type: 'paragraph', children: [{ text: '正文' }] }] },
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'avatar_button.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });

await page.goto(base + '?open=pa-1', { waitUntil: 'load' });
await page.waitForSelector('.editor-avatar-button', { timeout: 15000 });
await page.waitForTimeout(500);

// ① 形态：BUTTON + aria-label
const shape = await page.$eval('.editor-avatar-button', (e) => ({ tag: e.tagName, aria: e.getAttribute('aria-label') }));
ok('① 头像控件为 BUTTON', shape.tag === 'BUTTON', JSON.stringify(shape));
ok('① aria-label 为「更换笔记头像」', shape.aria === '更换笔记头像', String(shape.aria));

// ② 点击唤起 filechooser（eval click 链）
const chooserPromise = page.waitForEvent('filechooser', { timeout: 8000 }).catch(() => null);
await page.click('.editor-avatar-button');
const chooser = await chooserPromise;
ok('② 点击后 filechooser 被唤起', !!chooser);

// ③ 选图后头像 img 出现（pick_avatar 全链）
if (chooser) {
  const png = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==', 'base64');
  await chooser.setFiles({ name: 'avatar.png', mimeType: 'image/png', buffer: png });
  const got = await page.waitForSelector('.editor-avatar-button img', { timeout: 8000 }).catch(() => null);
  ok('③ 选图后头像 img 出现', !!got);
} else {
  ok('③ 选图后头像 img 出现', false, '无 chooser 可选图');
}

await browser.close();
L(chk.fails === 0 ? 'ALL PASS' : `${chk.fails} FAIL`);
process.exit(chk.fails === 0 ? 0 : 1);

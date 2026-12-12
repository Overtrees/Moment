// 种子同行原子逐型点按探针（fix/slash-insert-atom-mix）：
// demo_studio st3/st4 同形载入节点（quote/callout/code），
// 首点整选、再点开子编辑浮层，逐型断言。用法同其他探针。
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const chk = makeChecker();
const TS = '2026-01-01T00:00:00.000Z';
const memo = { id: 'seed1', title: 'seed1', pinned: false, createdAt: TS, updatedAt: TS, doc: [
  { id: 'st3', type: 'paragraph', children: [{ text: '早上先摸土，记住 ' },
    { id: 'st3q', type: 'quote', children: [{ text: '见干见湿' }] }, { text: '，别浇透。' }] },
  { id: 'st4', type: 'paragraph', children: [
    { id: 'st4c', type: 'callout', calloutType: 'tip', children: [{ text: '新芽怕晒' }] },
    { text: '，' },
    { id: 'st4k', type: 'codeBlock', children: [{ text: 'dry?water:wait' }] },
    { text: '贴盆边' }] },
  { id: 'tail', type: 'paragraph', children: [{ text: '' }] }] };
const zip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: [memo], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) }]);
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.setDefaultTimeout(12000);
let pageErrors = 0;
page.on('pageerror', (e) => { if (!String(e).includes('ipapi.co')) pageErrors++; });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached' });
await page.setInputFiles('#file-import', { name: 's.zip', mimeType: 'application/zip', buffer: zip });
await page.waitForSelector('.backup-modal');
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
await page.goto(base + '?open=seed1', { waitUntil: 'domcontentloaded' });
await page.waitForSelector('[data-bid="st3"]', { timeout: 20000 });
await page.waitForTimeout(800);
for (const sel of ['.mn-atom-quote', '.mn-atom-callout', '.mn-atom-code']) {
  const el = await page.$(sel);
  chk.ok(`${sel} 在场`, !!el);
  if (!el) continue;
  await el.click();
  await page.waitForTimeout(400);
  const selText = await page.evaluate(() => window.getSelection()?.toString() || '');
  chk.ok(`${sel} 首点整选`, selText.length > 0, selText);
  await el.click();
  await page.waitForTimeout(500);
  const open = await page.evaluate(() => !!document.querySelector('.mn-atom-editor'));
  chk.ok(`${sel} 再点开子编辑`, open);
  await page.keyboard.press('Escape');
  await page.waitForTimeout(300);
  await page.mouse.click(60, 760);
  await page.waitForTimeout(400);
}
chk.ok('全程零 pageerror', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish('probe_seed_atom_tap');

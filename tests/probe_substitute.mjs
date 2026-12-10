// 探针：三替身面（段首 run-in / 键值 chip / 行内公式加面）
// 标准语法触发、负对照普通粗体/代码不命中。
import { serveArg, makeChecker, launchBrowser, mobilePage, waitSplash, zipStore } from './lib/harness.mjs';
const { base, server } = await serveArg();
const browser = await launchBrowser();
const { ok, done } = makeChecker();
const ts = new Date().toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memo = (id, title, doc) => ({ id, title, pinned: false, createdAt: ts, updatedAt: ts, doc });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    memo('sub-1', '三替身', [
      para('s1', '**结论** 本次量测达标，参数 `宽 466 · 高 678`，由 $E=mc^2$ 可得'),
      para('s2', '前文 **强调** 与 `let x = 1` 普通代码'),
    ]),
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const { page } = await mobilePage(browser, { init: [() => { try { localStorage.setItem('moment_hint_editor_v1', '1'); } catch (e) {} }] });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'sub.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
await page.goto(base + '?open=sub-1', { waitUntil: 'load' });
await page.waitForFunction(() => document.querySelector('.mn-runin'), null, { timeout: 20000 });
await waitSplash(page, { anim: true });
const r = await page.evaluate(() => ({
  runin: document.querySelectorAll('.mn-runin').length,
  runinText: document.querySelector('.mn-runin')?.textContent || '',
  kv: document.querySelectorAll('code.mn-kv-chip').length,
  formula: document.querySelectorAll('.math-inline.mn-formula-face').length,
  strongs: document.querySelectorAll('.editor-body strong').length,
  codes: document.querySelectorAll('.editor-body code').length,
}));
ok('run-in 段首标题一枚', r.runin === 1 && r.runinText.includes('结论'), JSON.stringify(r));
ok('键值 chip 一枚', r.kv === 1, JSON.stringify(r));
ok('行内公式加面一枚', r.formula === 1, JSON.stringify(r));
ok('负对照普通粗体/代码不命中', r.strongs >= 2 && r.codes >= 2, JSON.stringify(r));
await browser.close();
server?.close();
done();

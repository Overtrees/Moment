// 线 V 真序列：空行行首 /引用→面板 Enter 保存→同行逐字续打，
// 逐拍量选区落点节点/偏移与折叠矩形（光标几何）。
// 用法: node tests/probe_caret_cover_seq.mjs [base]
import { webkit } from 'playwright-core';
import { zipStore } from './lib/harness.mjs';
import { mkdirSync } from 'node:fs';
import { homedir } from 'node:os';
const base = process.argv[2] || 'http://localhost:8097/';
const SHOTDIR = process.env.SHOTDIR || `${homedir()}/workspace/your_files/web-caret-cover`;
mkdirSync(SHOTDIR, { recursive: true });
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const FIXTURE = [{ id: 'cv-quote', title: 'cv-quote', pinned: false, createdAt: TS, updatedAt: TS,
  doc: [para('cv-quote-p', ''), para('cv-quote-tail', '')] }];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const browser = await webkit.launch();
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.setDefaultTimeout(15000);
const wait = (ms) => page.waitForTimeout(ms);
const selInfo = (label) => page.evaluate((label) => {
  const sel = getSelection();
  const blk = document.querySelector('[data-bid="cv-quote-p"]');
  const atom = blk?.querySelector('span.mn-atom');
  let rect = null, nRects = 0;
  if (sel.rangeCount) {
    const r = sel.getRangeAt(0);
    nRects = r.getClientRects().length;
    const b = r.getBoundingClientRect();
    rect = { h: Math.round(b.height * 10) / 10, top: Math.round(b.top), left: Math.round(b.left) };
  }
  const an = sel.anchorNode;
  return { label, anchorType: an?.nodeType, anchorName: an?.nodeName,
    anchorText: an?.nodeType === 3 ? JSON.stringify(an.textContent) : null,
    anchorOff: sel.anchorOffset, collapsed: sel.isCollapsed, nRects, rect,
    atomH: atom ? Math.round(atom.getBoundingClientRect().height) : null,
    atomRight: atom ? Math.round(atom.getBoundingClientRect().right) : null,
    blkHTML: blk?.innerHTML?.slice(0, 220), blkText: blk?.innerText };
}, label);
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'cv.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
await page.goto(base + '?open=cv-quote', { waitUntil: 'domcontentloaded' });
await page.waitForSelector('[data-bid="cv-quote-p"]', { timeout: 20000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 20000 });
await wait(300);
await page.click('[data-bid="cv-quote-p"]');
await wait(250);
await page.keyboard.type('/');
await wait(400);
await page.click('#slash-panel .slash-row[data-act="quote"]');
await wait(800);
console.log(JSON.stringify(await selInfo('panel-open')));
await page.keyboard.press('Enter');
await wait(700);
const afterSave = await selInfo('after-panel-save');
console.log(JSON.stringify(afterSave));
await page.screenshot({ path: SHOTDIR + '/seq-after-save.png' });
await page.keyboard.type('h');
await wait(500);
const afterH = await selInfo('after-h');
console.log(JSON.stringify(afterH));
await page.screenshot({ path: SHOTDIR + '/seq-after-h.png' });
await page.keyboard.type('h');
await wait(500);
const afterHH = await selInfo('after-hh');
console.log(JSON.stringify(afterHH));
await browser.close();
// 锁行为：保存后/逐字续打光标恒锚文本节点、有几何矩形、
// 高不超正文行高（26），不盖续打字。
const bad = [afterSave, afterH, afterHH].filter(s =>
  s.anchorType !== 3 || s.nRects < 1 || !(s.rect.h > 0 && s.rect.h <= 26));
if (bad.length) { console.error('FAIL caret anchor/geometry', JSON.stringify(bad)); process.exitCode = 1; }
else console.log('PASS caret cover seq: anchored text node, caret h<=26\nALL PASS');

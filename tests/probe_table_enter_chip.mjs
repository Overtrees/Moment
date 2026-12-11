// 表格回车丢格 + 代码 chip 压字回归（云端浏览器
// 生产域实测 2026-12-10）：
// 1) / 表格→种子打字→表头回车落数据行→输入→回车
//    加行，原行第二格不得丢失（innerText 折叠空格
//    致行长错位劈行）；
// 2) spread 宽屏代码块语言 chip 尾距预留不得被
//    spread 内距覆写吃掉（chip 不压代码末字）。
// 用法：node probe_table_enter_chip.mjs [base] [webkit|chromium]
import { webkit, chromium } from 'playwright-core';
import { makeChecker, zipStore, serveArg } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const { base } = await serveArg();
const engine = process.argv[3] || 'webkit';
const browser = engine === 'chromium'
  ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
  : await webkit.launch();
const chk = makeChecker();
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const FIXTURE = [{
  id: 'tc1', title: 'tc1', pinned: false, createdAt: TS, updatedAt: TS,
  doc: [para('tc-label', '标签段'),
    para('tc-code', '```text\n周六 09:12 出发 → 11:40 到达\n周日 17:05 返程 → 19:33 到家\n```'),
    para('tc-tail', '')],
}];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
// 宽屏触发 editor-spread（chip 覆写面）
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
let pageErrors = 0;
page.on('pageerror', (e) => {
  if (String(e).includes('ipapi.co')) return;
  pageErrors++; console.log('PAGEERROR', String(e).slice(0, 160));
});
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'tc.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
await page.evaluate(() => { location.hash = ''; });
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
// 开 tc1（标题含 tc1 的卡片）
await page.evaluate(() => {
  const el = [...document.querySelectorAll('.list-item, .img-card')]
    .find((e) => e.textContent.includes('tc1'));
  if (el) el.click();
});
await page.waitForSelector('.editor-body', { timeout: 15000 });
await page.waitForTimeout(800);

// chip：pre[data-lang] 右内距 ≥76 且代码文本右缘不入 chip 区
const chip = await page.evaluate(() => {
  const pre = document.querySelector('.editor-body pre[data-lang]');
  if (!pre) return null;
  const cs = getComputedStyle(pre);
  const pr = pre.getBoundingClientRect();
  const code = pre.querySelector('code') || pre;
  const range = document.createRange();
  range.selectNodeContents(code);
  const cr = range.getBoundingClientRect();
  return { padRight: parseFloat(cs.paddingRight), gap: pr.right - cr.right,
    spread: !!document.querySelector('.editor-spread') };
});
chk.ok('代码块在册', !!chip, JSON.stringify(chip));
if (chip) {
  chk.ok('chip 尾距预留 ≥70px', chip.padRight >= 70, JSON.stringify(chip));
  chk.ok('代码末字不入 chip 区（右间隙 ≥60）', chip.gap >= 60, JSON.stringify(chip));
}

// 表格全链：点尾段打 / 选表格
await page.click('[data-bid="tc-tail"]');
await page.waitForTimeout(400);
await page.keyboard.type('/');
await page.waitForSelector('#slash-panel', { timeout: 10000 });
await page.evaluate(() => {
  const row = [...document.querySelectorAll('#slash-panel *')]
    .find((e) => e.children.length === 0 && e.textContent.trim() === '表格');
  let el = row;
  while (el && !el.classList.contains('slash-row')) el = el.parentElement;
  (el || row).click();
});
await page.waitForTimeout(600);
const srcText = () => page.evaluate(() => {
  const src = document.querySelector('.editor-body [data-btype="mdsrc"]');
  return src ? src.innerText.replace(/\u200b/g, '') : null;
});
let t = await srcText();
chk.ok('表格骨架插入', !!t && t.includes('|'), JSON.stringify(t));
await page.keyboard.type('项目');
await page.waitForTimeout(300);
await page.keyboard.press('Enter'); // 表头→数据行首格
await page.waitForTimeout(300);
await page.keyboard.type('甲');
await page.waitForTimeout(300);
await page.keyboard.press('Enter'); // 数据行→加新行
await page.waitForTimeout(400);
t = await srcText();
console.log('SRC:', JSON.stringify(t));
chk.ok('原行第二格保留', !!t && /\| 甲 \|  \|/.test(t), JSON.stringify(t));
chk.ok('新空行已加', !!t && (t.match(/\|  \|  \|/g) || []).length >= 1, JSON.stringify(t));
// 焦点存续（体检线2 A1）：加行重渲不得摘焦落 BODY
// 触发失焦提前提交——焦点/光标恒回本块源码态。
const focusIn = await page.evaluate(() => {
  const src = document.querySelector('.editor-body [data-btype="mdsrc"]');
  const sel = window.getSelection();
  return { ae: document.activeElement?.dataset?.bid || document.activeElement?.tagName,
    srcBid: src?.dataset?.bid || null,
    anchorIn: !!(src && sel && sel.anchorNode && src.contains(sel.anchorNode)) };
});
chk.ok('加行后焦点回本块不落 BODY', !!focusIn.srcBid
  && (focusIn.ae === focusIn.srcBid || focusIn.anchorIn), JSON.stringify(focusIn));
await page.keyboard.press('Enter'); // 空行提交渲染
await page.waitForTimeout(600);
const rendered = await page.evaluate(() => {
  const w = document.querySelector('.editor-body .md-table-wrap');
  return w ? w.innerText.replace(/\s+/g, ' ') : null;
});
chk.ok('提交渲染含甲与列二', !!rendered && rendered.includes('甲') && rendered.includes('列二'),
  JSON.stringify(rendered));
chk.ok('零 pageerror', pageErrors === 0, String(pageErrors));
await browser.close();
chk.finish('probe_table_enter_chip');

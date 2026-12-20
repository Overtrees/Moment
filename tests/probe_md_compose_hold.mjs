// 探针（任务28）：MD 标题三档/引用编辑态中文组字不自动
// 退出、光标不跳行；预览态点标题字形下半进编辑。
// 组字序列：compositionstart → 逐键 compositionupdate +
// insertText 模拟 IME marked 文本 → compositionend 提交。
// 用法：node probe_md_compose_hold.mjs [dist] [webkit|chromium]
import { webkit, chromium } from 'playwright-core';
import { makeChecker, zipStore, serveArg } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { enableTruth } from './lib/truth.mjs';

const engine = process.argv[3] || 'webkit';
const { base, server } = await serveArg();
const browser = engine === 'chromium'
  ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
  : await webkit.launch();
const chk = makeChecker();
const ok = chk.ok;
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const FIXTURE = [{ id: 'ch1', title: 'ch1', pinned: false, createdAt: TS, updatedAt: TS,
  doc: [para('ch1-label', '标签段'), para('ch1-tail', '')] }];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
await enableTruth(ctx);
const page = await ctx.newPage();
page.on('pageerror', (e) => { if (!String(e).includes('ipapi.co')) console.log('PAGEERROR', String(e).slice(0, 160)); });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'ch.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
await page.goto(base + '?open=ch1', { waitUntil: 'load' });
await page.waitForSelector('[data-bid="ch1-label"]', { timeout: 30000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.waitForTimeout(700);

const srcState = () => page.evaluate(() => {
  const src = document.querySelector('.editor-body [data-btype="mdsrc"]');
  const panel = document.querySelector('.mn-atom-editor');
  const sel = window.getSelection();
  const r = sel && sel.rangeCount ? sel.getRangeAt(0) : null;
  // 原子项（quote）编辑态 = 子编辑面板，组字在面板内
  const inSrc = panel
    ? document.activeElement === panel
    : !!(src && r && src.contains(r.startContainer));
  return { text: panel ? panel.value : (src ? src.innerText : null), inSrc,
    activeBid: document.activeElement?.dataset?.bid || null };
});

// IME 组字序列：marked 文本逐键增长后提交为中文。
async function compose(pinyin, committed) {
  await page.evaluate(() => {
    document.activeElement.dispatchEvent(
      new CompositionEvent('compositionstart', { bubbles: true, data: '' }));
  });
  for (let i = 1; i <= pinyin.length; i++) {
    const marked = pinyin.slice(0, i);
    await page.evaluate((m) => {
      document.activeElement.dispatchEvent(
        new CompositionEvent('compositionupdate', { bubbles: true, data: m }));
    }, marked);
    // 上一键 marked 字符以 insertText 模拟 IME 替换：
    // 首键直接插入，余键先删旧 marked 再插入新 marked。
    if (i > 1) {
      for (let k = 0; k < i - 1; k++) await page.keyboard.press('Backspace');
    }
    await page.keyboard.insertText(marked);
    await page.waitForTimeout(120);
  }
  const mid = await srcState();
  for (let k = 0; k < pinyin.length; k++) await page.keyboard.press('Backspace');
  await page.keyboard.insertText(committed);
  await page.evaluate((c) => {
    document.activeElement.dispatchEvent(
      new CompositionEvent('compositionend', { bubbles: true, data: c }));
  }, committed);
  await page.waitForTimeout(400);
  return mid;
}

for (const act of ['heading1', 'heading2', 'heading3', 'quote']) {
  const els = await page.$$('.editor-body [data-bid]');
  await els[els.length - 1].click();
  await page.waitForTimeout(400);
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(400);
  await page.keyboard.type('/');
  await page.waitForSelector(`#slash-panel .slash-row[data-act="${act}"]`, { timeout: 8000 });
  await page.tap(`#slash-panel .slash-row[data-act="${act}"]`);
  await page.waitForTimeout(600);
  const mid = await compose('ceshi', '测试');
  ok(`${act} 组字中不退出编辑态`, mid.text !== null && mid.inSrc,
    JSON.stringify(mid));
  const after = await srcState();
  ok(`${act} 组字提交落本块`, (after.text || '').includes('测试') && after.inSrc,
    JSON.stringify(after));
  // 点标签段提交转渲染，再点渲染字形下半进编辑
  await page.click('[data-bid="ch1-label"]');
  await page.waitForTimeout(600);
  const rendered = await page.evaluate(() => {
    const hits = [...document.querySelectorAll('.editor-body .md-hit')];
    const el = hits[hits.length - 1]
      || document.querySelector('.editor-body .mn-atom-quote');
    if (!el) return null;
    const child = el.firstElementChild || el;
    const b = child.getBoundingClientRect();
    return { x: b.x + Math.min(30, b.width / 2), y: b.bottom - 2,
      text: el.innerText };
  });
  ok(`${act} 提交后渲染在场`, !!rendered && rendered.text.includes('测试'),
    JSON.stringify(rendered));
  if (rendered) {
    await page.touchscreen.tap(rendered.x, rendered.y);
    await page.waitForTimeout(600);
  }
  const re = await srcState();
  ok(`${act} 点字形下半进编辑态`, (re.text || '').includes('测试') && re.inSrc,
    JSON.stringify(re));
}
await browser.close();
if (server) server.close();
chk.finish();

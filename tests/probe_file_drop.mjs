// 外部文件拖入路由（用户 2026-12-23 裁定）：桌面拖文件
// 进编辑页此前无人拦截、浏览器默认导航离开笔记。锁行为：
// ①带 Files 的 dragover/drop 恒 preventDefault（不导航）；
// ②非图片 drop 出 attach.image_only 失败 toast 不静默；
// ③图片 drop 走 pasteImage 既有路成 image 块；
// ④不带 Files 的内部文本拖放不误拦（放行系统/内部路）。
import { chromium } from 'playwright-core';
import { makeChecker, serveArg } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const { base } = await serveArg();
const browser = await chromium.launch({
  executablePath: exe, args: ['--no-sandbox'],
});
const chk = makeChecker();
const ctx = await browser.newContext({
  viewport: { width: 1280, height: 800 }, hasTouch: false,
});
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
let pageErrors = 0;
page.on('pageerror', (e) => {
  if (String(e).includes('ipapi.co')) return;
  pageErrors++; console.log('PAGEERROR', String(e).slice(0, 160));
});
await page.goto(`${base}?open=demo_guide`, { waitUntil: 'load' });
await page.waitForSelector('.editor-body', { timeout: 60000 });
await page.waitForTimeout(1200);

const dropFile = (name, type, b64) => page.evaluate(([name, type, b64]) => {
  const bin = atob(b64);
  const bytes = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
  const dt = new DataTransfer();
  dt.items.add(new File([bytes], name, { type }));
  const target = document.querySelector('.editor-body [data-bid], .editor-body .md-hit') || document.body;
  const over = new DragEvent('dragover', { bubbles: true, cancelable: true, dataTransfer: dt });
  target.dispatchEvent(over);
  const drop = new DragEvent('drop', { bubbles: true, cancelable: true, dataTransfer: dt });
  target.dispatchEvent(drop);
  return { overPrevented: over.defaultPrevented, dropPrevented: drop.defaultPrevented };
}, [name, type, b64]);

// ④ 内部文本拖放（无 Files）不误拦。
const textDrop = await page.evaluate(() => {
  const dt = new DataTransfer();
  dt.setData('text/plain', '内部文本');
  const drop = new DragEvent('drop', { bubbles: true, cancelable: true, dataTransfer: dt });
  document.body.dispatchEvent(drop);
  return drop.defaultPrevented;
});
chk.ok('内部文本拖放不误拦', textDrop === false);

// ①② 非图片：拦截不导航 + toast 提示。
const txt = await dropFile('note.txt', 'text/plain', btoa('hello'));
chk.ok('非图片 dragover/drop 恒拦截', txt.overPrevented && txt.dropPrevented, JSON.stringify(txt));
const toasted = await page.waitForSelector('.fail-toast', { timeout: 8000 })
  .then(() => true).catch(() => false);
chk.ok('非图片 drop 出提示 toast', toasted);
chk.ok('拦截后仍在编辑页', await page.evaluate(() => !!document.querySelector('.editor-body')));

// ③ 图片：1x1 PNG 走 pasteImage 成块。
const png1x1 = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAwMCAO+ip1sAAAAASUVORK5CYII=';
const before = await page.evaluate(() => document.querySelectorAll('.editor-body img').length);
const img = await dropFile('drop.png', 'image/png', png1x1);
chk.ok('图片 dragover/drop 恒拦截', img.overPrevented && img.dropPrevented, JSON.stringify(img));
const grew = await page.waitForFunction(
  (n) => document.querySelectorAll('.editor-body img').length > n,
  before, { timeout: 15000 }).then(() => true).catch(() => false);
chk.ok('图片 drop 成 image 块', grew);

chk.ok('零 pageerror', pageErrors === 0);
await browser.close();
chk.finish();

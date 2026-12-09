// 探针：/菜单插入标题后编辑态光标落点连续性（插入后→首字后零跳变）
// 用法：node probe_heading_caret.mjs [dist] [webkit|chromium]
import { webkit, chromium } from 'playwright-core';
import { makeChecker, zipStore, serveArg } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const engine = process.argv[3] || 'webkit';
const { base, server } = await serveArg();
const browser = engine === 'chromium'
  ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
  : await webkit.launch();
const chk = makeChecker();
const ok = chk.ok;
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const FIXTURE = [{ id: 'hc1', title: 'hc1', pinned: false, createdAt: TS, updatedAt: TS,
  doc: [para('hc1-label', '标签段'), para('hc1-tail', '')] }];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => { if (!String(e).includes('ipapi.co')) console.log('PAGEERROR', String(e).slice(0, 160)); });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'hc.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
await page.goto(base + '?open=hc1', { waitUntil: 'load' });
await page.waitForSelector('[data-bid="hc1-label"]', { timeout: 30000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.waitForTimeout(700);

const caretState = (tag) => page.evaluate((t) => {
  const sel = window.getSelection();
  const src = document.querySelector('.editor-body [data-btype="mdsrc"]');
  const r = sel && sel.rangeCount ? sel.getRangeAt(0) : null;
  const rects = r ? [...r.getClientRects()].map((x) => ({ x: Math.round(x.x * 10) / 10, y: Math.round(x.y), w: Math.round(x.width * 10) / 10, h: Math.round(x.height) })) : [];
  const er = src ? src.getBoundingClientRect() : null;
  return { tag: t,
    anchor: r ? { node: r.startContainer.nodeName, cls: r.startContainer.parentElement?.className || r.startContainer.className || '', off: r.startOffset, text: (r.startContainer.textContent || '').slice(0, 20) } : null,
    rects,
    el: er ? { x: Math.round(er.x), w: Math.round(er.width), html: src.innerHTML, text: src.innerText } : null };
}, tag);

await page.click('[data-bid="hc1-label"]');
await page.waitForTimeout(400);
await page.keyboard.press('End');
await page.keyboard.press('Enter');
await page.waitForTimeout(600);
await page.keyboard.type('/');
await page.waitForSelector('#slash-panel .slash-row[data-act="heading1"]', { timeout: 8000 });
await page.click('#slash-panel .slash-row[data-act="heading1"]');
// 插入后多拍采样（落点投递全程）
for (const ms of [50, 150, 400, 900]) {
  await page.waitForTimeout(ms === 50 ? 50 : ms - [50, 150, 400, 900][[50, 150, 400, 900].indexOf(ms) - 1]);
  console.log('CARET', JSON.stringify(await caretState('after-insert-' + ms)));
}
await page.screenshot({ path: '/tmp/hc-after-insert.png' });
const before = await caretState('before-type');
await page.keyboard.type('题');
await page.waitForTimeout(500);
const after = await caretState('after-type');
console.log('CARET', JSON.stringify(before));
console.log('CARET', JSON.stringify(after));
await page.screenshot({ path: '/tmp/hc-after-type.png' });
const diag = await page.evaluate(() => {
  try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]').slice(-25); } catch { return []; }
});
console.log('DIAG', JSON.stringify(diag, null, 1));
// 断言（行为锁）：插入后光标锚在骨架后文本节点起点（非元素
// 边界——边界无几何锚、真机绘行末），首字后同节点连续生长、
// 光标 x 只前进一字宽量级（无行末→行首跳变）。负对照：
// 修复前生产 dist 本探针红 3（anchor=DIV 边界、rects=[]）。
const bx = before.rects[0]?.x, ax = after.rects[0]?.x, ex = before.el?.x;
ok('插入后光标锚文本节点起点', before.anchor?.node === '#text' && before.anchor?.off === 0,
  JSON.stringify(before.anchor));
ok('插入后光标在行首区', bx === undefined || (ex !== undefined && bx - ex < 60), `caretX=${bx} elX=${ex}`);
ok('首字后光标连续（无跳变）', ax !== undefined && ex !== undefined && ax - ex < 90
  && (bx === undefined || Math.abs(ax - bx) < 60), `before=${bx} after=${ax} elX=${ex}`);
ok('首字落入标题正文', (after.el?.text || '').includes('题'), after.el?.text);
await browser.close();
if (server) server.close();
chk.finish();

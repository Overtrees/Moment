// 探针：/菜单插入标题后编辑态光标落点连续性（插入后→首字后零跳变）
// 用法：node probe_heading_caret.mjs [dist] [webkit|chromium]
import { webkit, chromium } from 'playwright-core';
import { makeChecker, zipStore, serveArg } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { enableTruth, readTruth } from './lib/truth.mjs';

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


// 三级标题逐级：/ 插入即时光标可见锚（rect 非空、行首
// 区）→ 首字连续 → 提交渲染 → 真实 tap 渲染标题进编辑。
// 负对照：空文本节点锚版（生产戳 5520d3f954）插入即时
// rects=[] 三级全红——真机光标不绘（用户 2026-12-09）。
for (const lvl of [1, 2, 3]) {
  const els = await page.$$('.editor-body [data-bid]');
  await els[els.length - 1].click();
  await page.waitForTimeout(400);
  await page.keyboard.press('End');
  if (lvl > 1) { await page.keyboard.press('Enter'); await page.waitForTimeout(400); }
  await page.keyboard.type('/');
  await page.waitForSelector(`#slash-panel .slash-row[data-act="heading${lvl}"]`, { timeout: 8000 });
  await page.tap(`#slash-panel .slash-row[data-act="heading${lvl}"]`);
  await page.waitForTimeout(600);
  const before = await caretState(`h${lvl}-after-insert`);
  console.log('CARET', JSON.stringify(before));
  const bx = before.rects[0]?.x, ex = before.el?.x;
  ok(`H${lvl} 插入即时光标有几何锚`, before.rects.length > 0 && before.rects[0].h > 10,
    JSON.stringify(before.rects));
  ok(`H${lvl} 插入即时光标在行首区`, bx !== undefined && ex !== undefined && bx - ex < 60,
    `caretX=${bx} elX=${ex}`);
  await page.keyboard.type(`标题${lvl}`);
  await page.waitForTimeout(500);
  const after = await caretState(`h${lvl}-after-type`);
  console.log('CARET', JSON.stringify(after));
  const ax = after.rects[0]?.x;
  ok(`H${lvl} 首字后光标连续（无跳变）`, ax !== undefined && ex !== undefined && ax - ex < 120
    && bx !== undefined && Math.abs(ax - bx) < 90, `before=${bx} after=${ax} elX=${ex}`);
  ok(`H${lvl} 首字落入标题正文`, (after.el?.text || '').includes(`标题${lvl}`), after.el?.text);
  // 点标签段提交转渲染
  await page.click('[data-bid="hc1-label"]');
  await page.waitForTimeout(600);
  const rendered = await page.evaluate((l) => {
    const el = [...document.querySelectorAll('.editor-body .md-hit')]
      .find((e) => (e.innerText || '').includes(`标题${l}`));
    if (!el) return null;
    const b = el.getBoundingClientRect();
    return { x: b.x + Math.min(40, b.width / 2), y: b.y + b.height / 2 };
  }, lvl);
  ok(`H${lvl} 提交后渲染标题在场`, !!rendered, JSON.stringify(rendered));
  if (rendered) { await page.touchscreen.tap(rendered.x, rendered.y); await page.waitForTimeout(600); }
  const re = await caretState(`h${lvl}-after-tap-rendered`);
  console.log('CARET', JSON.stringify(re));
  ok(`H${lvl} 点渲染标题进编辑态`, (re.el?.text || '').includes(`标题${lvl}`)
    && re.rects.length > 0, JSON.stringify(re.el) + JSON.stringify(re.rects));
}
// 零宽锚不入落盘真值
await page.waitForTimeout(800);
const truth = await readTruth(page);
const memo = truth?.memos?.find((m) => m.id === 'hc1');
const stored = JSON.stringify(memo?.doc || []);
ok('落盘源码无零宽锚污染', !!memo && !stored.includes('\u200b'), stored.slice(0, 200));
ok('落盘三级标题源码齐全', [1, 2, 3].every((l) => stored.includes('#'.repeat(l) + ' 标题' + l)),
  stored.slice(0, 300));
await browser.close();
if (server) server.close();
chk.finish();

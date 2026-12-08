// 探针（斜杠混合渲染批）：样式化源码态几何对齐渲染态
// ——标题/引用标记零宽隐藏、光标落文字起点、编辑/渲染
// 两态 rect（x/y/高）差 ≤2px；列表骨架可见续项；分隔线
// 选即渲染+尾随空段落焦；标题删空回普通段光标不丢。
// 用法：node probe_hybrid_render.mjs [base] [webkit|chromium]
import { webkit, chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const engine = process.argv[3] || 'webkit';
const browser = engine === 'chromium'
  ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
  : await webkit.launch();
const chk = makeChecker();
const ok = chk.ok;
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, doc) => ({ id, title: id, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('hy-head', [para('hy-head-a', '# 标题文字'), para('hy-head-tail', '尾段')]),
  memoOf('hy-quote', [para('hy-quote-a', '> 引用文字'), para('hy-quote-tail', '尾段')]),
  memoOf('hy-slash', [para('hy-slash-label', '标签段'), para('hy-slash-tail', '')]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
let pageErrors = 0;
page.on('pageerror', (e) => { pageErrors++; console.log('PAGEERROR', String(e).slice(0, 160)); });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'hybrid.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
ok('夹具导入成功', true);

const openMemo = async (id) => {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 30000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await page.waitForTimeout(700);
};
// 渲染态内层元素 rect（h1/blockquote）与文字 rect
const renderRect = (bid, sel) => page.evaluate(([b, s]) => {
  const h = [...document.querySelectorAll('.editor-body .md-hit')]
    .find((e) => (e.dataset.bids || '').split(',').includes(b));
  if (!h) return null;
  const inner = h.querySelector(s) || h;
  const r = inner.getBoundingClientRect();
  const range = document.createRange();
  range.selectNodeContents(inner);
  const tr = range.getBoundingClientRect();
  return { x: r.x, y: r.y, h: r.height, tx: tr.x, ty: tr.y, th: tr.height };
}, [bid, sel]);
const editRect = () => page.evaluate(() => {
  const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
  if (!el) return null;
  const r = el.getBoundingClientRect();
  const sel = getSelection();
  let caret = null;
  if (sel && sel.rangeCount) {
    const r0 = sel.getRangeAt(0);
    const probe = r0.cloneRange();
    // 折叠选区 rect 在 Chromium 为零，扩一字量左缘
    try {
      if (probe.endContainer.nodeType === 3) {
        probe.setEnd(probe.endContainer, Math.min(probe.endOffset + 1, probe.endContainer.length));
      } else {
        const nxt = probe.endContainer.childNodes[probe.endOffset];
        if (nxt && nxt.nodeType === 3) { probe.setStart(nxt, 0); probe.setEnd(nxt, 1); }
        else if (nxt) probe.selectNodeContents(nxt);
      }
    } catch {}
    const cr = probe.getBoundingClientRect();
    caret = { x: cr.x, y: cr.y, h: cr.height, off: r0.startOffset };
  }
  const skel = el.querySelector('.md-skel');
  return {
    x: r.x, y: r.y, h: r.height, cls: el.className, caret,
    skelW: skel ? skel.getBoundingClientRect().width : null,
    fs: getComputedStyle(el).fontSize,
  };
});
const enterSource = async (bid) => {
  await page.evaluate((b) => {
    const h = [...document.querySelectorAll('.editor-body .md-hit')]
      .find((e) => (e.dataset.bids || '').split(',').includes(b));
    if (h) h.click();
  }, bid);
  await page.waitForSelector('.editor-body [data-btype="mdsrc"]', { timeout: 10000 });
  await page.waitForTimeout(500);
};
const near = (a, b, tol = 2.5) => Math.abs(a - b) <= tol;

// ① 标题：两态几何 + 标记零宽 + 光标落文字起点
await openMemo('hy-head');
const hr = await renderRect('hy-head-a', 'h1');
await enterSource('hy-head-a');
await page.keyboard.press('Home');
await page.waitForTimeout(300);
const he = await editRect();
console.log('HEAD render', JSON.stringify(hr), 'edit', JSON.stringify(he));
ok('标题编辑态挂 md-edit-h1', !!he && he.cls.includes('md-edit-h1'), he?.cls);
ok('标题标记零宽隐藏', !!he && he.skelW !== null && he.skelW <= 0.5, `skelW=${he?.skelW}`);
ok('标题两态 x 对齐', !!hr && !!he && near(hr.x, he.x), `${hr?.x} vs ${he?.x}`);
ok('标题两态 y 对齐（无跳变）', !!hr && !!he && near(hr.y, he.y), `${hr?.y} vs ${he?.y}`);
ok('标题两态高对齐', !!hr && !!he && near(hr.h, he.h), `${hr?.h} vs ${he?.h}`);
ok('标题光标落文字起点', !!hr && !!he?.caret && near(hr.tx, he.caret.x, 3), `renderTx=${hr?.tx} caret=${he?.caret?.x}`);
// 删空回普通段：全选删除后打字仍在同块
await page.keyboard.press('ControlOrMeta+a');
await page.keyboard.press('Backspace');
await page.waitForTimeout(400);
await page.keyboard.type('新');
await page.waitForTimeout(400);
const afterDel = await page.evaluate(() => document.activeElement?.textContent);
ok('标题删空后可打字光标不丢', (afterDel || '').includes('新'), JSON.stringify(afterDel));

// ② 引用：两态几何 + 光标落内距后
await openMemo('hy-quote');
const qr = await renderRect('hy-quote-a', 'blockquote');
await enterSource('hy-quote-a');
await page.keyboard.press('Home');
await page.waitForTimeout(300);
const qe = await editRect();
console.log('QUOTE render', JSON.stringify(qr), 'edit', JSON.stringify(qe));
ok('引用编辑态挂 md-edit-quote', !!qe && qe.cls.includes('md-edit-quote'), qe?.cls);
ok('引用标记零宽隐藏', !!qe && qe.skelW !== null && qe.skelW <= 0.5, `skelW=${qe?.skelW}`);
ok('引用两态 x/y/高对齐', !!qr && !!qe && near(qr.x, qe.x) && near(qr.y, qe.y) && near(qr.h, qe.h),
  `${JSON.stringify(qr)} vs ${JSON.stringify(qe)}`);
ok('引用光标落内距后文字起点', !!qr && !!qe?.caret && near(qr.tx, qe.caret.x, 3), `renderTx=${qr?.tx} caret=${qe?.caret?.x}`);

// ③ 分隔线选即渲染 + 尾随空段落焦
await openMemo('hy-slash');
await page.click('[data-bid="hy-slash-label"]');
await page.waitForTimeout(400);
await page.keyboard.press('End');
await page.keyboard.press('Enter');
await page.waitForTimeout(600);
await page.keyboard.type('/');
await page.waitForSelector('#slash-panel .slash-row[data-act="divider"]', { timeout: 10000 });
await page.click('#slash-panel .slash-row[data-act="divider"]');
await page.waitForTimeout(900);
const div = await page.evaluate(() => ({
  src: !!document.querySelector('[data-btype="mdsrc"]'),
  hr: !!document.querySelector('.editor-body .md-hit hr, .editor-body hr'),
  activeBid: document.activeElement?.dataset?.bid || null,
  activeText: document.activeElement?.textContent ?? null,
}));
console.log('DIVIDER', JSON.stringify(div));
ok('分隔线选即渲染不进源码态', !div.src && div.hr, JSON.stringify(div));
ok('分隔线后光标落尾随空段', div.activeText === '' || div.activeText === '\n', JSON.stringify(div));

ok('全程零 pageerror', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish();

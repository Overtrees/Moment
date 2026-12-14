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
  memoOf('hy-formula', [para('hy-formula-a', '$ttt$'), para('hy-formula-tail', '尾段')]),
  memoOf('hy-todo', [para('hy-todo-a', '- [ ] 待办项'), para('hy-todo-tail', '尾段')]),
  memoOf('hy-long', [para('hy-long-a', '**' + '长文本折行不溢出'.repeat(8) + '**'), para('hy-long-tail', '尾段')]),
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
    x: r.x, y: r.y, h: r.height, w: r.width, cls: el.className, caret,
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
// 框收文本宽后（2026-12-09）框左缘 = 文字 x - 左留白 8，
// 文字/光标落点仍与渲染态逐值对齐（下条光标断言）。
ok('标题框左缘=文字x-留白', !!hr && !!he && near(hr.tx - 8, he.x), `${hr?.tx}-8 vs ${he?.x}`);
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

// ②b 编辑框 fit-content（用户 2026-12-09）：框宽≈
// 文本宽+左右留白、不占满行；待办例外整宽；长文本
// 封顶折行不溢出；光标距框左缘 = 左留白。
const editBox = () => page.evaluate(() => {
  const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
  if (!el) return null;
  const r = el.getBoundingClientRect();
  const body = document.querySelector('.editor-body').getBoundingClientRect();
  const range = document.createRange();
  range.selectNodeContents(el);
  const tr = range.getBoundingClientRect();
  const cs = getComputedStyle(el);
  return { x: r.x, w: r.width, right: r.right, bodyW: body.width, bodyRight: body.right,
    textW: tr.width, cls: el.className,
    padL: parseFloat(cs.paddingLeft), padR: parseFloat(cs.paddingRight),
    padT: parseFloat(cs.paddingTop), padB: parseFloat(cs.paddingBottom) };
});
await openMemo('hy-formula');
await enterSource('hy-formula-a');
const fb = await editBox();
console.log('FORMULA BOX', JSON.stringify(fb));
ok('公式编辑框不占满行', !!fb && fb.w < fb.bodyW * 0.6, `w=${fb?.w} bodyW=${fb?.bodyW}`);
ok('公式框宽≈文本+左右留白', !!fb && Math.abs(fb.w - (fb.textW + fb.padL + fb.padR)) <= 2,
  `w=${fb?.w} textW=${fb?.textW} pad=${fb?.padL}+${fb?.padR}`);
ok('公式框四边留白在位', !!fb && fb.padL >= 6 && fb.padR >= 6 && fb.padT >= 2 && fb.padB >= 2,
  JSON.stringify(fb));
await openMemo('hy-todo');
await enterSource('hy-todo-a');
const tb = await editBox();
console.log('TODO BOX', JSON.stringify(tb));
ok('待办挂 md-edit-todo', !!tb && tb.cls.includes('md-edit-todo'), tb?.cls);
ok('待办编辑框保持整宽', !!tb && Math.abs(tb.w - tb.bodyW) <= 2, `w=${tb?.w} bodyW=${tb?.bodyW}`);
await openMemo('hy-long');
await enterSource('hy-long-a');
const lb = await editBox();
console.log('LONG BOX', JSON.stringify(lb));
ok('长文本框封顶不溢出', !!lb && lb.w <= lb.bodyW + 1 && lb.right <= lb.bodyRight + 1,
  `w=${lb?.w} bodyW=${lb?.bodyW} right=${lb?.right} bodyRight=${lb?.bodyRight}`);
ok('标题编辑框不占满行', !!he && he.w < 250, `w=${he?.w}`);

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
const div = await page.evaluate(() => {
  // 光标所在段剥 ZWSP 光标锚判空：尾随空段落焦恒带锚，
  // activeElement 为宿主、其 textContent 非段真值——改锁
  // 选区锚点段行为（verify_live 3e24b7449e 改判注血统）。
  const sel = window.getSelection();
  const anchorEl = sel && sel.rangeCount && sel.anchorNode
    ? (sel.anchorNode.nodeType === 1 ? sel.anchorNode : sel.anchorNode.parentElement)
    : null;
  const caretBlock = anchorEl?.closest?.('[data-bid]') || null;
  return {
    src: !!document.querySelector('[data-btype="mdsrc"]'),
    hr: !!document.querySelector('.editor-body .md-hit hr, .editor-body hr'),
    activeBid: document.activeElement?.dataset?.bid || null,
    activeText: (document.activeElement?.textContent ?? '').replace(/\u200b/g, ''),
    caretBid: caretBlock?.dataset?.bid || null,
    caretText: caretBlock ? caretBlock.textContent.replace(/\u200b/g, '') : null,
  };
});
console.log('DIVIDER', JSON.stringify(div));
ok('分隔线选即渲染不进源码态', !div.src && div.hr, JSON.stringify(div));
ok('分隔线后光标落尾随空段', div.caretText === '' || div.caretText === '\n', JSON.stringify(div));

ok('全程零 pageerror', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish();

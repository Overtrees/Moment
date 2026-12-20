// 探针（MD 全链审计线2 编辑↔渲染段）：逐类型点击渲染态
// 进编辑态的落点（段首/段中/段尾点击→光标偏移）、编辑/
// 渲染两态几何差、回车提交/续项口径、焦点转移提交、
// 组字中回车不误提交、Diag 决策链。锁行为不锁代码。
// 用法：node probe_md_chain_edit_render.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8097/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, doc) => ({ id, title: id, pinned: false, createdAt: TS, updatedAt: TS, doc });
// 每类型一篇：目标段 + 他段 + 尾空段
const TYPES = [
  ['h1', '# 标题文字内容'], ['h2', '## 二级标题文字'],
  ['quote', '> 引用文字内容'], ['list', '- 列表甲\n- 列表乙'],
  ['todo', '- [ ] 待办甲\n- [x] 待办乙'], ['ordered', '1. 有序甲\n2. 有序乙'],
  ['code', '```\ncode line one\ncode line two\n```'],
  ['math', '$$\nx^2+y^2\n$$'],
];
const FIXTURE = TYPES.map(([k, src]) => memoOf('mc-' + k, [
  para('mc-' + k + '-a', src), para('mc-' + k + '-other', '他段文字'), para('mc-' + k + '-tail', ''),
]));
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
let pageErrors = 0;
page.on('pageerror', (e) => { pageErrors++; L('PAGEERROR', String(e).slice(0, 160)); });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'mdchain2.zip', mimeType: 'application/zip', buffer: fixtureZip });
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
const hitBox = (bid) => page.evaluate((b) => {
  const h = [...document.querySelectorAll('.editor-body .md-hit')]
    .find((e) => (e.dataset.bids || '').split(',').includes(b));
  if (!h) return null;
  const r = h.getBoundingClientRect();
  // 文本起点 x（Range 首字）：编辑态 .md-src 有 8px 内衬
  // 且 margin 负补偿，边框盒 x 与文本 x 差 8——两态对齐
  // 认文本起点，不认边框盒（R51 锁可见行为）。
  let textX = r.x;
  const walker = document.createTreeWalker(h, NodeFilter.SHOW_TEXT);
  let n;
  while ((n = walker.nextNode())) {
    if (n.textContent.trim()) {
      const rg = document.createRange();
      rg.setStart(n, 0); rg.setEnd(n, 1);
      textX = rg.getBoundingClientRect().x;
      break;
    }
  }
  // 居中面（math-block）认面中心：渲染面与编辑盒同为
  // fit-content 居中，宽不同则 x 不同、中心同轴。
  const face = h.querySelector('.math-block');
  const fr = face ? face.getBoundingClientRect() : null;
  return { x: r.x, y: r.y, w: r.width, h: r.height, text: h.textContent,
    textX, faceCx: fr ? fr.x + fr.width / 2 : null };
}, bid);
const editInfo = () => page.evaluate(() => {
  const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
  if (!el) return null;
  const r = el.getBoundingClientRect();
  const sel = getSelection();
  let caret = -1;
  if (sel.rangeCount && el.contains(sel.anchorNode)) {
    const pre = document.createRange();
    pre.selectNodeContents(el);
    pre.setEnd(sel.anchorNode, sel.anchorOffset);
    caret = pre.toString().length;
  }
  let textX = r.x;
  const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
  let n;
  while ((n = walker.nextNode())) {
    if (n.textContent.trim()) {
      const rg = document.createRange();
      rg.setStart(n, 0); rg.setEnd(n, 1);
      textX = rg.getBoundingClientRect().x;
      break;
    }
  }
  return { bid: el.dataset.bid, text: el.innerText.replace(/ /g, ' '),
    cls: el.className, x: r.x, y: r.y, w: r.width, h: r.height, caret,
    textX, cx: r.x + r.width / 2 };
});
const diagTail = () => page.evaluate(() => {
  const d = window.__momentDiag || localStorage.getItem('moment_diag_v1') || '';
  return String(d).slice(-4000);
});

for (const [kind, src] of TYPES) {
  const id = 'mc-' + kind, bid = id + '-a';
  await openMemo(id);
  const hb = await hitBox(bid);
  ok(kind + ' 渲染态在位', !!hb, JSON.stringify(hb));
  if (!hb) continue;
  // 点击段中（横向中点、纵向中点）进编辑态
  await page.mouse.click(hb.x + hb.w / 2, hb.y + Math.min(hb.h / 2, 20));
  await page.waitForTimeout(700);
  const ed = await editInfo();
  ok(kind + ' 点击进编辑态', !!ed && ed.bid === bid, JSON.stringify(ed));
  if (!ed) continue;
  L(kind, 'render', JSON.stringify(hb), 'edit', JSON.stringify(ed));
  ok(kind + ' 编辑态源码完整', ed.text.replace(/\n+$/, '') === src.replace(/\n+$/, ''),
    JSON.stringify(ed.text));
  ok(kind + ' 点击落点在正文内（非标记前/非段外）',
    ed.caret >= 0 && ed.caret <= ed.text.length, 'caret=' + ed.caret);
  if (hb.faceCx !== null) {
    ok(kind + ' 两态居中同轴（中心差≤6）', Math.abs(ed.cx - hb.faceCx) <= 6,
      `dcx=${ed.cx - hb.faceCx}`);
  } else if (kind === 'todo') {
    // 待办渲染文本起点在勾选钮后、编辑态骨架带 1.2em
    // 标记槽内衬，同轴认盒左缘对列左缘
    ok(kind + ' 两态盒左缘 x 差≤4', Math.abs(ed.x - hb.x) <= 4,
      `dx=${ed.x - hb.x}`);
  } else {
    ok(kind + ' 两态文本起点 x 差≤4', Math.abs(ed.textX - hb.textX) <= 4,
      `dtx=${ed.textX - hb.textX}`);
  }
  ok(kind + ' 两态 y 差≤6（无大跳变）', Math.abs(ed.y - hb.y) <= 6, `dy=${ed.y - hb.y}`);
  // 焦点转移提交：点他段
  await page.click(`[data-bid="${id}-other"]`);
  await page.waitForTimeout(700);
  const hb2 = await hitBox(bid);
  const ed2 = await editInfo();
  ok(kind + ' 焦点转移提交回渲染态', !!hb2 && (!ed2 || ed2.bid !== bid),
    JSON.stringify({ hb2: !!hb2, ed2 }));
}

// 回车口径逐类型：段尾回车
for (const [kind] of TYPES) {
  const id = 'mc-' + kind, bid = id + '-a';
  await openMemo(id);
  const hb = await hitBox(bid);
  if (!hb) { ok(kind + ' 回车前置渲染态', false); continue; }
  await page.mouse.click(hb.x + Math.min(90, hb.w / 2), hb.y + Math.min(hb.h / 2, 20));
  await page.waitForTimeout(600);
  await page.keyboard.press('Control+End').catch(() => {});
  await page.evaluate(() => {
    const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
    if (!el) return;
    el.focus();
    const r = document.createRange();
    r.selectNodeContents(el); r.collapse(false);
    const s = getSelection(); s.removeAllRanges(); s.addRange(r);
  });
  await page.keyboard.press('Enter');
  await page.waitForTimeout(700);
  const ed = await editInfo();
  const hb2 = await hitBox(bid);
  L(kind, 'enter-at-end', JSON.stringify({ ed, render: !!hb2 }));
  L(kind, 'diag', (await diagTail()).split('md链').slice(-3).join(' | md链').slice(-600));
  if (['list', 'todo', 'ordered', 'code', 'math'].includes(kind)) {
    ok(kind + ' 非空尾回车续项/续行不提交', !!ed && ed.bid === bid, JSON.stringify(ed));
    // 空项/空行再回车提交
    await page.keyboard.press('Enter');
    await page.waitForTimeout(700);
    const ed3 = await editInfo();
    const hb3 = await hitBox(bid);
    ok(kind + ' 空项/空行回车提交回渲染', !!hb3 && (!ed3 || ed3.bid !== bid),
      JSON.stringify({ ed3, render: !!hb3 }));
  } else {
    ok(kind + ' 回车提交回渲染态', !!hb2 && (!ed || ed.bid !== bid),
      JSON.stringify({ ed, render: !!hb2 }));
  }
}

// 组字中回车不误提交（标题，真 CDP 组字）
{
  await openMemo('mc-h1');
  const hb = await hitBox('mc-h1-a');
  await page.mouse.click(hb.x + 40, hb.y + 15);
  await page.waitForTimeout(600);
  const cdp = await ctx.newCDPSession(page);
  await cdp.send('Input.imeSetComposition', { text: 'ceshi', selectionStart: 5, selectionEnd: 5 });
  await page.waitForTimeout(300);
  await page.keyboard.press('Enter');
  await page.waitForTimeout(600);
  const ed = await editInfo();
  ok('组字中回车不误提交（仍编辑态）', !!ed && ed.bid === 'mc-h1-a', JSON.stringify(ed));
  await cdp.send('Input.insertText', { text: '测试' });
  await page.waitForTimeout(400);
  await page.keyboard.press('Enter');
  await page.waitForTimeout(700);
  const hb2 = await hitBox('mc-h1-a');
  ok('组字上屏后回车提交且内容在位', !!hb2 && hb2.text.includes('测试'),
    JSON.stringify(hb2));
  const diag = await diagTail();
  L('diag-tail', diag.slice(-800));
}
ok('全程零 pageerror', pageErrors === 0, 'errors=' + pageErrors);
chk.finish();

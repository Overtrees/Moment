// 专用探针：行内派生涂装（web-editor-text-run S1）。
// 病史：Web 正文面 hashtag 恒字面无涂装（卡面有胶囊、
// 正文无，两路从未同源）；高亮靠 JS input 事件就地包元
// 素成形（realtimeHighlight），成形依赖事件时机、与渲
// 退役。呈现改判（2026-12-05 用户裁定）：正文面为
// 亮、蓝字无胶囊几何（computed 负对照）、分段存量初
// 始涂装、负对照不成形、涂装不入模型（往返字面恒
// 用法：node probe_inline_paint.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { enableTruth, readTruth } from './lib/truth.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;



const TS = '2026-01-01T00:00:00.000Z';
const para = (id, children) => ({ id, type: 'paragraph', children });
const memoOf = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('ip-type', '涂装键入篇', [para('ip-type-p1', [{ text: '记：' }])]),
  memoOf('ip-seg', '涂装分段篇', [
    para('ip-seg-p1', [{ text: '#' }, { text: '露营' }, { text: ' 存量' }]),
    para('ip-seg-p2', [{ text: '价 # 格' }]),
  ]),
  // 真型待办粗体（fix_web_todo_bold_literal）：种子形
  // bold bool 与存量字面 ** 同形，编辑面须派生
  // strong、不显字面（iOS 结构化粗体同口径）。
  memoOf('ip-todo', '待办粗体篇', [
    { id: 'ip-todo-t1', type: 'todo', attrs: { checked: true }, children: [{ text: '厨房插座至少留 6 个', bold: true }] },
    { id: 'ip-todo-t2', type: 'todo', attrs: { checked: false }, children: [{ text: '**存量字面粗体**' }] },
    { id: 'ip-todo-t3', type: 'todo', attrs: { checked: false }, children: [{ text: '普通待办' }] },
  ]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

// 落盘真值回读（__mnTruth）：返回形状同旧组装读
// （目标篇逐块 {type,text} 或 null）。
const readDoc = async (page, title) => {
  const truth = await readTruth(page);
  const data = truth?.backup;
  const memos = Array.isArray(data) ? data : data?.memos;
  const m = (memos || []).find((x) => x.title === title);
  if (!m) return null;
  const textOf = (n) => (n.children || []).map((c) => c.text || '').join('');
  return m.doc.map((b) => ({ type: b.type, text: textOf(b) }));
};

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
await enableTruth(page);
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'inline_paint_fixture.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
ok('夹具导入成功', true);

async function openMemo(id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await page.waitForTimeout(700);
}
const paintState = (bid) => page.evaluate((b) => {
  const el = document.querySelector('[data-bid="' + b + '"]');
  if (!el) return null;
  const tagEl = el.querySelector('span.mn-tag-text');
  const cs = tagEl ? getComputedStyle(tagEl) : null;
  return {
    tags: [...el.querySelectorAll('span.mn-tag-text')].map((e) => e.textContent),
    marks: [...el.querySelectorAll('mark.moment-highlight')].map((e) => e.textContent),
    text: el.textContent,
    // 标签胶囊（任务39 样式融合有意改判，2026-12-11 改锁
    // 行为）：内距左右对称 >0、圆角 >0、底色在、字色异于
    // 正文；精确令牌归 probe_md_style_fusion 单源锁。
    tagStyle: cs ? {
      paddingLeft: cs.paddingLeft, paddingRight: cs.paddingRight,
      borderRadius: cs.borderTopLeftRadius,
      backgroundColor: cs.backgroundColor, color: cs.color,
      bodyColor: getComputedStyle(el).color,
    } : null,
  };
}, bid);

// ---------- 分段存量：初始 HTML 即派生涂装 ----------
await openMemo('ip-seg');
let st = await paintState('ip-seg-p1');
ok('分段存量段初始涂装 → 蓝字 [#露营]', JSON.stringify(st?.tags) === JSON.stringify(['#露营']), JSON.stringify(st));
st = await paintState('ip-seg-p2');
ok('负对照段（价 # 格）无蓝字标签', Array.isArray(st?.tags) && st.tags.length === 0, JSON.stringify(st));

// ---------- 键入成形：#标签 + 空格 → 蓝字（派生重涂） ----------
await openMemo('ip-type');
await page.evaluate(() => {
  const el = document.querySelector('[data-bid="ip-type-p1"]');
  el.focus();
  const r = document.createRange(); r.selectNodeContents(el); r.collapse(false);
  const s = window.getSelection(); s.removeAllRanges(); s.addRange(r);
});
await page.keyboard.type('#旅行 ', { delay: 40 });
await page.waitForFunction(() => {
  const el = document.querySelector('[data-bid="ip-type-p1"]');
  return el && [...el.querySelectorAll('span.mn-tag-text')].some((e) => e.textContent === '#旅行');
}, null, { timeout: 8000 }).catch(() => {});
st = await paintState('ip-type-p1');
ok('键入 #旅行+空格 → 蓝字成形', JSON.stringify(st?.tags) === JSON.stringify(['#旅行']), JSON.stringify(st));
ok('标签胶囊成形（内距对称>0/圆角>0/底色在/字色异于正文）',
  !!st?.tagStyle && parseFloat(st.tagStyle.paddingLeft) > 0
    && st.tagStyle.paddingLeft === st.tagStyle.paddingRight
    && parseFloat(st.tagStyle.borderRadius) > 0
    && st.tagStyle.backgroundColor !== 'rgba(0, 0, 0, 0)'
    && st.tagStyle.backgroundColor !== 'transparent'
    && st.tagStyle.color !== st.tagStyle.bodyColor,
  JSON.stringify(st?.tagStyle));

// ---------- 键入成形：==重点== → 高亮（事件路退役后派生） ----------
await page.keyboard.type('再 ==重点== 好', { delay: 40 });
await page.waitForFunction(() => {
  const el = document.querySelector('[data-bid="ip-type-p1"]');
  return el && [...el.querySelectorAll('mark.moment-highlight')].some((e) => e.textContent === '重点');
}, null, { timeout: 8000 }).catch(() => {});
st = await paintState('ip-type-p1');
ok('键入 ==重点== → 高亮成形', JSON.stringify(st?.marks) === JSON.stringify(['重点']), JSON.stringify(st));
ok('成形后蓝字标签不丢', JSON.stringify(st?.tags) === JSON.stringify(['#旅行']), JSON.stringify(st));

// ---------- 往返：模型恒字面、涂装不入模型 ----------
await page.waitForTimeout(600);
const doc = await readDoc(page, '涂装键入篇');
ok('模型字面恒等（#旅行 与 ==重点== 字面在）',
  !!doc && doc[0].text === '记：#旅行 再 ==重点== 好', JSON.stringify(doc));

// ---------- 重进再派生（经列表 UI 往返，用户真实路径） ----------
await page.click('.editor-fab.left');
await page.waitForSelector('.list-item', { timeout: 10000 });
await page.waitForFunction(() => !document.getElementById('mn-splash'), null, { timeout: 15000, polling: 100 }).catch(() => {});
// 点标题文本进篇（点卡中心易落标签 chip/展开钮，2026-12-11
// 定因：旧 .list-item 中心点击未进编辑页）；未进则重试一拍。
for (let attempt = 1; attempt <= 3; attempt++) {
  await page.locator('.swipe-wrapper', { hasText: '涂装键入篇' }).first()
    .locator('.item-title-text').click({ timeout: 8000 }).catch(() => {});
  const entered = await page.waitForSelector('.editor-body [data-bid], .editor-body .md-hit', { timeout: 6000 })
    .then(() => true).catch(() => false);
  if (entered) break;
  if (attempt === 3) throw new Error('reentry failed: 涂装键入篇');
  await page.waitForTimeout(600);
}
await page.waitForTimeout(700);
// 重进面形态（预览 .md-hit / 编辑 .ed-line）随分型演进，
// 不锁面：只锁高亮再派生 + 标签与正文在、模型字面已由
// 上方 readDoc 断言恒等。
st = await page.evaluate(() => {
  const el = document.querySelector('.md-hit[data-bids="ip-type-p1"], [data-bid="ip-type-p1"]');
  if (!el) return null;
  return {
    marks: [...el.querySelectorAll('.moment-highlight')].map((e) => e.textContent),
    tags: [...el.querySelectorAll('span.mn-tag-text')].map((e) => e.textContent),
    text: el.textContent,
  };
});
ok('重进高亮再派生（不锁呈现面）', JSON.stringify(st?.marks) === JSON.stringify(['重点']), JSON.stringify(st));
ok('重进标签与正文在', JSON.stringify(st?.tags) === JSON.stringify(['#旅行'])
  && !!st?.text.includes('重点') && st.text.includes('好'), JSON.stringify(st));

// ---------- 真型待办粗体：派生 strong、不显字面 ----------
await openMemo('ip-todo');
const todoState = () => page.evaluate(() => [...document.querySelectorAll('.todo-row')].map((row) => {
  const tx = row.querySelector('.todo-text');
  const strong = tx && tx.querySelector('strong');
  return {
    text: tx ? tx.textContent.replace(/\u200b/g, '') : null,
    strong: strong ? strong.textContent : null,
    weight: strong ? getComputedStyle(strong).fontWeight : null,
  };
}));
let todos = await todoState();
ok('种子形待办粗体派生 strong、无字面 **',
  todos.length === 3 && todos[0].strong === '厨房插座至少留 6 个'
    && !todos[0].text.includes('**') && Number(todos[0].weight) >= 600,
  JSON.stringify(todos));
ok('存量字面待办同派生 strong、无字面 **',
  todos[1].strong === '存量字面粗体' && !todos[1].text.includes('**'),
  JSON.stringify(todos));
ok('普通待办无 strong（负对照）', todos[2].strong === null && todos[2].text === '普通待办',
  JSON.stringify(todos));
// 编辑续打后同步重涂不回字面、模型字面恒等。
await page.evaluate(() => {
  const el = document.querySelector('[data-bid="ip-todo-t1"]');
  el.focus();
  const r = document.createRange(); r.selectNodeContents(el); r.collapse(false);
  const s = window.getSelection(); s.removeAllRanges(); s.addRange(r);
});
await page.keyboard.type('续', { delay: 40 });
await page.waitForTimeout(900);
todos = await todoState();
ok('待办续打后仍 strong、无字面 **',
  !!todos[0].strong && todos[0].text.includes('续') && !todos[0].text.includes('**'),
  JSON.stringify(todos));
const todoDoc = await readDoc(page, '待办粗体篇');
ok('待办模型字面恒等（涂装不入模型）',
  !!todoDoc && todoDoc[0].text.startsWith('**厨房插座至少留 6 个**'),
  JSON.stringify(todoDoc));

await browser.close();
L(chk.fails === 0 ? 'INLINE-PAINT ALL PASS' : `INLINE-PAINT FAILURES: ${chk.fails}`);
process.exit(chk.fails === 0 ? 0 : 1);

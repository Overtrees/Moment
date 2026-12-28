// Rust Web 全块渲染冒烟：导入 fixtures/allblocks.zip（原版 canonical
// 形状：attrs.level/checked/items + md 源段落），逐项断言渲染度量。
import { fileURLToPath } from 'node:url';
import { baseArg, makeChecker, launchBrowser, mobilePage, reportErrors } from './lib/harness.mjs';
import { enableTruth, readTruth } from './lib/truth.mjs';

// 夹具路径相对本文件解析（仓内 fixtures，各宿主通用；
// 不再写死 $HOME/workspace 布局，2026-11-27 tree 迁移定因）
const fixture = (name) => fileURLToPath(new URL('./fixtures/' + name, import.meta.url));

const url = baseArg();
const browser = await launchBrowser();
const { ctx, page, errors } = await mobilePage(browser, { ctx: { acceptDownloads: true }, pageerror: 'collect' });
await enableTruth(ctx);
const { ok } = makeChecker('plain');

await page.goto(url, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', fixture('allblocks.zip'));
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.danger:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入：1 条笔记 · 4 个附件'), { timeout: 60000 });
await page.click('.editor-fab.left');
await page.waitForSelector('.set-g-general', { timeout: 8000 }); // .set-g-general 为设置主页独有（.seg-row 已入界面视觉二级页）：等它出现才证明备份页已关闭到位（出场 280ms；.page-content 在备份页自身已成立，不能作到位判据）
await page.click('.editor-fab.left');
await page.waitForFunction(() => document.body.innerText.includes('全块渲染测试'), { timeout: 60000 });
await page.evaluate(() => {
  const t = document.querySelector('.img-card-title-text') || document.querySelector('.list-item .item-title-text');
  if (t) t.click();
});
await page.waitForSelector('.detail', { timeout: 8000 });
await page.waitForTimeout(1200);

// 方向键跨块（分块架构补齐原版单宿主的天然跨块）：b02 标
// 题末 ArrowRight → b03 标题首；ArrowLeft → 回 b02 末；
// ArrowDown/Up 在单行块间上下跨块（b01 是 md 预览不入列）。
// 游程宿主化后 activeElement 是 .run-host（无 data-bid），
const focusBid = () => page.evaluate(() => {
  const s = getSelection();
  let n = s.focusNode;
  while (n && n !== document) {
    if (n.dataset?.bid) return n.dataset.bid;
    n = n.parentElement;
  }
  return null;
});
await page.evaluate(() => {
  const el = document.querySelector('[data-bid="b02"]');
  const host = el.closest('[contenteditable]') || el;
  host.focus();
  const r = document.createRange();
  r.selectNodeContents(el);
  r.collapse(false);
  const s = getSelection();
  s.removeAllRanges();
  s.addRange(r);
});
const arrowResBid = await focusBid();
await page.keyboard.press('ArrowRight');
await page.waitForTimeout(250);
const arrowR = await page.evaluate(() => {
  const s = getSelection();
  let n = s.focusNode;
  while (n && n !== document) {
    if (n.dataset?.bid) return { bid: n.dataset.bid, off: s.focusOffset };
    n = n.parentElement;
  }
  return { bid: null, off: s.focusOffset };
});
ok('arrow right at block end crosses to next block start', arrowResBid === 'b02' && arrowR.bid === 'b03' && arrowR.off === 0);
await page.keyboard.press('ArrowLeft');
await page.waitForTimeout(250);
const arrowL = await page.evaluate(() => {
  const el = document.querySelector('[data-bid="b02"]');
  const s = getSelection();
  let n = s.focusNode;
  let bid = null;
  while (n && n !== document) {
    if (n.dataset?.bid) { bid = n.dataset.bid; break; }
    n = n.parentElement;
  }
  const pre = document.createRange();
  pre.selectNodeContents(el);
  try { pre.setEnd(s.focusNode, s.focusOffset); } catch (_) {}
  return { bid, off: pre.toString().length, len: (el.textContent || '').length };
});
ok('arrow left at block start crosses to prev block end', arrowL.bid === 'b02' && arrowL.off === arrowL.len);
await page.keyboard.press('ArrowDown');
await page.waitForTimeout(250);
ok('arrow down on last line crosses to next block', (await focusBid()) === 'b03');
await page.keyboard.press('ArrowUp');
await page.waitForTimeout(250);
ok('arrow up on first line crosses to prev block', (await focusBid()) === 'b02');

// 标题三级字号（原版实测 h1 28 / h2 23 / h3 20）
const hSizes = await page.evaluate(() => {
  const out = {};
  for (const lv of [1, 2, 3]) {
    const el = document.querySelector('.blk-h' + lv);
    out[lv] = el ? getComputedStyle(el).fontSize : null;
  }
  // 期望出 --md-heading-* 令牌现值（线 BU 锁行为
  // 改判）：rem 按根字号折算，不复制 px 字面。
  const rcs = getComputedStyle(document.documentElement);
  const rootFont = parseFloat(rcs.fontSize) || 16;
  const tok = (n) => { const v = rcs.getPropertyValue(n).trim(); const x = parseFloat(v); return v.endsWith('rem') ? x * rootFont : x; };
  out.tok = { 1: tok('--md-heading-h1'), 2: tok('--md-heading-h2'), 3: tok('--md-heading-h3') };
  return out;
});
console.log('HEADING SIZES:', JSON.stringify(hSizes));
ok('heading levels from attrs 随令牌递减', [1, 2, 3].every((lv) => Math.abs(parseFloat(hSizes[lv]) - hSizes.tok[lv]) <= 1) && hSizes.tok[1] > hSizes.tok[2] && hSizes.tok[2] > hSizes.tok[3]);

// 待办勾选（attrs.checked）
const todo = await page.evaluate(() => {
  const done = document.querySelector('.todo-row.done');
  return { doneText: done ? done.innerText : '', onBox: !!document.querySelector('.todo-checkbox.on') };
});
ok('todo checked from attrs', todo.doneText.includes('已完成待办') && todo.onBox);

// 待办几何对齐 iOS（2026-12-09 模拟器量测：圆径 22、圆左缘 17、
// 文起点 62、单行行高 34、完成态 muted+删除线）
const todoGeo = await page.evaluate(() => {
  const row = document.querySelector('.todo-row.done');
  if (!row) return null;
  const rr = row.getBoundingClientRect();
  const slot = row.querySelector('.todo-checkbox').getBoundingClientRect();
  const txt = row.querySelector('.todo-text');
  const tr = txt.getBoundingClientRect();
  const cs = getComputedStyle(txt);
  const before = getComputedStyle(row.querySelector('.todo-checkbox'), '::before');
  const rcs = getComputedStyle(row);
  return {
    rowH: rr.height, slotW: slot.width, slotH: slot.height, txtH: tr.height, slotLeft: slot.left - rr.left,
    textOff: tr.left - rr.left, circleW: parseFloat(before.width),
    strike: cs.textDecorationLine, color: cs.color,
    slotCenterOff: (slot.top + slot.height / 2) - rr.top,
    specPadL: parseFloat(rcs.paddingLeft), specPadT: parseFloat(rcs.paddingTop),
    specPadB: parseFloat(rcs.paddingBottom), specGap: parseFloat(rcs.columnGap),
    specMinH: parseFloat(rcs.minHeight),
  };
});
console.log('TODO GEO:', JSON.stringify(todoGeo));
const expRowH = todoGeo ? (Number.isFinite(todoGeo.specMinH) ? todoGeo.specMinH : todoGeo.specPadT + todoGeo.specPadB + todoGeo.txtH) : NaN;
ok('todo row single-line height 随行规格', todoGeo && Math.abs(todoGeo.rowH - expRowH) <= 1);
ok('todo text offset/slot left/circle 规格派生', todoGeo && Math.abs(todoGeo.textOff - (todoGeo.specPadL + todoGeo.slotW + todoGeo.specGap)) <= 1.5 && Math.abs(todoGeo.slotLeft - todoGeo.specPadL) <= 1 && Math.abs(todoGeo.circleW - todoGeo.slotW / 2) <= 1 && todoGeo.slotW >= 44);
ok('todo checkbox anchors first line center', todoGeo && Math.abs(todoGeo.slotCenterOff - todoGeo.rowH / 2) <= 1.5);
ok('todo done muted + strikethrough', todoGeo && /line-through/.test(todoGeo.strike));

// Callout 预览卡（md 源段落）
const callouts = await page.$$eval('.md-preview .callout .callout-title', (els) => els.map((e) => e.innerText));
console.log('CALLOUTS:', JSON.stringify(callouts));
ok('callout previews with orig titles', callouts.includes('笔记') && callouts.includes('注意') && callouts.includes('提示'));

// 代码预览
const code = await page.$eval('.md-preview pre code', (e) => e.innerText).catch(() => '');
ok('code preview renders inner code', code.includes('fn main()') && !code.includes('```'));

// 列表预览（无序 2 + 有序 3）
const lis = await page.$$eval('.md-preview li', (els) => els.map((e) => e.innerText));
console.log('LIST ITEMS:', JSON.stringify(lis));
ok('list previews render 5 items', lis.length === 5 && lis[4].includes('有序项三'));

// 图库（attrs.items 两张图）
await page.waitForFunction(() => {
  const g = document.querySelector('[data-type="gallery"]');
  return g && [...g.querySelectorAll('img')].filter((i) => i.naturalWidth > 0).length >= 2;
}, { timeout: 10000 }).catch(() => {});
const galImgs = await page.$$eval('[data-type="gallery"] img', (els) => els.filter((i) => i.naturalWidth > 0).length);
ok('gallery renders attrs.items images', galImgs >= 2);

// 链接卡 / 音乐卡
const lk = await page.evaluate(() => document.body.innerText.includes('示例文章标题'));
const mu = await page.evaluate(() => !!document.querySelector('.music-card-link'));
ok('link card + music card render', lk && mu);

// 附件块文件名（审计 E2）：b19 非图附件的文件名按原版
// renderAtomicHTML 口径来自 manifest（测试文档.pdf），
// 不该落「附件」兜底文案
const attNames = await page.$$eval('.attachment-file .att-name', (els) => els.map((e) => e.innerText));
console.log('ATT NAMES:', JSON.stringify(attNames));
ok('attachment block shows manifest filename (E2)', attNames.some((t) => t.includes('测试文档.pdf')));

// 点 Callout 预览 → 源码编辑态；失焦 → 回预览
await page.click('.md-preview .callout-note');
await page.waitForTimeout(600);
const srcOn = await page.evaluate(() => document.activeElement?.dataset?.btype || '');
ok('callout preview click enters source edit', srcOn === 'mdsrc');
// 撤销合并（原版 use-history 口径）：600ms 内连打三字只算
// 一步，Ctrl+Z 一次全撤（旧口径每键一步只会撤掉一个字）
await page.keyboard.type('XYZ');
await page.waitForTimeout(300);
await page.keyboard.press('Control+z');
await page.waitForTimeout(700);
const undoTxt = await page.evaluate(() => {
  const el = [...document.querySelectorAll('.editor-body [data-bid], .editor-body .md-hit')]
    .map((e) => e.textContent || '')
    .find((t) => t.includes('注释类标注块正文'));
  return el || '';
});
ok('undo coalesces 600ms typing burst into one step', undoTxt.includes('注释类标注块正文') && !undoTxt.includes('XYZ'));
await page.click('.detail .ed-line >> nth=0');
await page.waitForTimeout(600);
// AL-5 改判（2026-12-07）：焦点转移即提交——点其它行后
// callout 提交回预览（原失焦不提交断言反转）。
const afterBlur = await page.evaluate(() => ({
  mdsrc: document.querySelectorAll('[data-btype="mdsrc"]').length,
  prev: document.querySelectorAll('.md-preview .callout').length,
  state: document.querySelector('[data-btype="mdsrc"]')?.dataset?.mdstate || '',
}));
ok('focus transfer commits callout to preview (AL-5改判)', afterBlur.mdsrc === 0 && afterBlur.prev >= 3);

// S7 标题编辑期 scrolled 翻转抑制：编辑标题时滚动不许切
// 紧凑坞；失焦后滚动照常翻转（对照）
await page.evaluate(() => window.scrollTo(0, 0));
await page.waitForTimeout(300);
await page.click('#editor-title-text');
await page.waitForTimeout(300);
await page.evaluate(() => window.scrollTo(0, 250));
await page.waitForTimeout(400);
const s7a = await page.evaluate(() => document.querySelector('.editor-title-dock')?.classList.contains('scrolled'));
ok('S7 no scrolled flip while editing title', s7a === false);
await page.click('.detail .ed-line >> nth=0');
await page.waitForTimeout(300);
await page.evaluate(() => window.scrollTo(0, 320));
await page.waitForTimeout(400);
const s7b = await page.evaluate(() => document.querySelector('.editor-title-dock')?.classList.contains('scrolled'));
ok('S7 scrolled flips normally after title blur', s7b === true);
// 失焦锚定保持（2026-12-24 取代 S8 失焦回顶）：滚动态下
// 程序化失焦 → 停留位置与坞形态恒保持，不强制回顶
await page.waitForTimeout(600);
await page.evaluate(() => {
  const el = document.querySelector('[data-bid="b21"]');
  if (el) el.focus();
});
await page.waitForTimeout(150);
const s8before = await page.evaluate(() => window.scrollY);
await page.evaluate(() => { if (document.activeElement && document.activeElement.blur) document.activeElement.blur(); });
await page.waitForTimeout(500);
const s8 = await page.evaluate(() => ({
  y: window.scrollY,
  scrolled: document.querySelector('.editor-title-dock')?.classList.contains('scrolled'),
}));
ok('blur keeps scroll anchor + dock state (S8 retired)', s8before > 30 && Math.abs(s8.y - s8before) <= 2 && s8.scrolled === true);

// ===== 第二阶段：md 边缘语料 e01–e17（fixtures/md-edge.zip，
// 与 audit_slash_md_report.md §二 的双边实测语料同构） =====
await page.click('.editor-fab.left');
await page.waitForSelector('.list-item, .img-card', { timeout: 8000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', fixture('md-edge.zip'));
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.danger:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入：2 条笔记'), { timeout: 60000 });
await page.click('.editor-fab.left');
await page.waitForSelector('.set-g-general', { timeout: 8000 }); // .set-g-general 为设置主页独有（.seg-row 已入界面视觉二级页）：等它出现才证明备份页已关闭到位（出场 280ms；.page-content 在备份页自身已成立，不能作到位判据）
await page.click('.editor-fab.left');
await page.waitForFunction(() => document.body.innerText.includes('md边缘'), { timeout: 60000 });
await page.evaluate(() => {
  const t = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')].find((e) => e.textContent.includes('md边缘'));
  if (t) t.click();
});
await page.waitForSelector('.detail', { timeout: 8000 });
await page.waitForTimeout(1200);

const eFacts = await page.evaluate(() => {
  const body = document.querySelector('.editor-body');
  const hits = [...body.querySelectorAll('.md-hit')];
  const hitWith = (fn) => hits.find(fn);
  const txt = (el) => (el ? el.textContent || '' : '');
  const e13 = hitWith((h) => h.textContent.includes('公式'));
  const merged = hits.filter((h) => h.textContent.includes('未完任务'));
  const mg = merged[0];
  return {
    e01: !!body.querySelector('.md-preview pre code.language-js'),
    e02: [...body.querySelectorAll('.md-preview pre code')].some((c) => c.textContent.includes('let y = 2;')),
    e03: [...body.querySelectorAll('.md-preview pre code')].some((c) => c.textContent.includes('plain code')),
    e04title: txt(body.querySelector('details.callout.callout-tip .callout-title')),
    e05: !!hitWith((h) => h.querySelector('h1') && h.textContent.includes('后面一行正文')),
    e06: !!hitWith((h) => h.textContent.includes('前一行') && h.querySelectorAll('ul li').length === 2),
    e07: !!hitWith((h) => h.querySelector('li strong') && h.querySelector('li code') && h.querySelector('li a')),
    e08: !!hitWith((h) => h.querySelector('td strong') && h.querySelector('td code')),
    e09: (() => { const p = body.querySelector('p.md-preview-inline'); return !!p && !!p.querySelector('strong') && !!p.querySelector('em') && !!p.querySelector('del') && !!p.querySelector('code') && !!p.querySelector('a'); })(),
    e10e11count: merged.length,
    e10box: mg ? mg.querySelectorAll('ul li input[type="checkbox"]').length : 0,
    e10checked: mg ? mg.querySelectorAll('ul li input[type="checkbox"]:checked').length : 0,
    e11start: mg ? mg.querySelector('ol')?.getAttribute('start') : null,
    e11items: mg ? mg.querySelectorAll('ol li').length : 0,
    e12: !!body.querySelector('sup.footnote-ref') && [...body.querySelectorAll('section.footnotes li')].some((li) => li.textContent.includes('脚注内容')),
    e13: !!e13 && !!e13.querySelector('sup') && !!e13.querySelector('sub'),
    e14: (() => { const a = body.querySelector('a.moment-wiki-link'); return !!a && a.dataset.noteTitle === '目标笔记' && a.textContent.includes('显示名'); })(),
    e15: [...body.querySelectorAll('.ed-line')].some((e) => (e.textContent || '').trim() === '***') && body.querySelectorAll('.md-preview hr').length === 0,
    e16: !!hitWith((h) => h.querySelector('h2') && h.textContent.includes('文字下')),
    e17: [...body.querySelectorAll('.md-preview pre code')].some((c) => c.textContent.includes('未闭合代码')),
  };
});
console.log('E-FACTS:', JSON.stringify(eFacts));
ok('e01 fenced code keeps language class', eFacts.e01);
ok('e02 tilde fence renders code', eFacts.e02);
ok('e03 plain fence renders code', eFacts.e03);
ok('e04 folding callout shows default title not dash', eFacts.e04title === '提示');
ok('e05 mixed heading+para renders both', eFacts.e05);
ok('e06 para+list mixed renders p and ul', eFacts.e06);
ok('e07 list items parse inline md', eFacts.e07);
ok('e08 table cells parse inline md', eFacts.e08);
ok('e09 pure inline md becomes inline preview', eFacts.e09);
ok('e10+e11 adjacent list blocks merge into one preview (M6)', eFacts.e10e11count === 1);
ok('e10 task list renders checkboxes with checked state', eFacts.e10box === 2 && eFacts.e10checked === 1);
ok('e11 ordered list keeps start=2 in merged preview', eFacts.e11start === '2' && eFacts.e11items === 2);
ok('e12 footnotes render ref + section', eFacts.e12);
ok('e13 sup/sub render', eFacts.e13);
ok('e14 wiki link with alias renders', eFacts.e14);
ok('e15 *** alone stays plain text (no hr)', eFacts.e15);
ok('e16 setext renders h2 + p', eFacts.e16);
ok('e17 unclosed fence renders code', eFacts.e17);

// M9 预览→源码光标落点：点 e01 代码预览左上 → 转源码后光
// 标在块尾（原版 use-editor-dom 两条还原路径均为
// selectNodeContents + collapse(false)；审计的 focusOffset 1
// 是元素节点子数偏移，与块尾同一位置）
await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) => h.querySelector('code.language-js'));
  if (hit) hit.click();
});
await page.waitForTimeout(700);
const m9 = await page.evaluate(() => {
  const el = document.querySelector('[data-btype="mdsrc"]');
  if (!el) return { on: false };
  const s = getSelection();
  // 与桥 caretInfo 同口径（range toString；<br> 不计字符，
  // 两端同口径才可比）
  const pre = document.createRange();
  pre.selectNodeContents(el);
  if (s.rangeCount) pre.setEnd(s.focusNode, s.focusOffset);
  const full = document.createRange();
  full.selectNodeContents(el);
  return {
    on: document.activeElement === el,
    charOff: pre.toString().length,
    len: full.toString().length,
    tail: full.toString().slice(-1),
  };
});
console.log('M9:', JSON.stringify(m9));
// 代码块源码 DOM 现带尾随 ZWSP 锚（B 线标注形态）：光标在代码内容尾 = len 或 len-1（ZWSP 锚前）
ok('M9 preview->source caret lands at block end (orig behavior)', m9.on && (m9.charOff === m9.len || (m9.charOff === m9.len - 1 && m9.tail === '​')));
await page.evaluate(() => { if (document.activeElement && document.activeElement.blur) document.activeElement.blur(); });
await page.waitForTimeout(500);

// M6 点击合并预览 → 模型合并为单个源码段（其余块删除），
// 失焦后仍是单个合并预览；重开备忘保持合并形态
await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) => h.textContent.includes('未完任务'));
  if (hit) hit.click();
});
await page.waitForTimeout(700);
const m6edit = await page.evaluate(() => {
  const el = document.querySelector('[data-btype="mdsrc"]');
  return el ? (el.innerText || '').replace(/\u00a0/g, ' ') : ''; // 骨架 nbsp 量法归一
});
ok('M6 merged preview click restores one merged source block', m6edit.includes('- [ ] 未完任务') && m6edit.includes('2. 第二项'));
await page.evaluate(() => { if (document.activeElement && document.activeElement.blur) document.activeElement.blur(); });
await page.waitForTimeout(600);
await page.click('.editor-fab.left');
await page.waitForSelector('.list-item, .img-card', { timeout: 8000 });
await page.waitForTimeout(400);
await page.evaluate(() => {
  const t = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')].find((e) => e.textContent.includes('md边缘'));
  if (t) t.click();
});
await page.waitForSelector('.detail', { timeout: 8000 });
await page.waitForTimeout(900);
const m6re = await page.evaluate(() => {
  const hits = [...document.querySelectorAll('.editor-body .md-hit')].filter((h) => h.textContent.includes('未完任务'));
  return { n: hits.length, hasOl: hits.length === 1 && !!hits[0].querySelector('ol[start="2"]') };
});
ok('M6 merge persists across reopen as single preview', m6re.n === 1 && m6re.hasOl);

// ---- S3 行内口径：编辑路径填充/回收走编辑对（全字面） ----
// 导入 s3-inline.zip：甲 bool 多子节点段、乙字面段、丙下划线段。
await page.click('.editor-fab.left');
await page.waitForSelector('.list-item, .img-card', { timeout: 8000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', fixture('s3-inline.zip'));
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.danger:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入：1 条笔记 · 0 个附件'), { timeout: 60000 });
await page.click('.editor-fab.left');
await page.waitForSelector('.set-g-general', { timeout: 8000 }); // .set-g-general 为设置主页独有（.seg-row 已入界面视觉二级页）：等它出现才证明备份页已关闭到位（出场 280ms；.page-content 在备份页自身已成立，不能作到位判据）
await page.click('.editor-fab.left');
await page.waitForFunction(() => document.body.innerText.includes('S3行内口径'), { timeout: 60000 });

const readS3Doc = async () => {
  // 落盘真值读（__mnTruth，纯 SQLite 默认后 IDB 镜像停更改判；
  // 返回形状与旧组装读逐字等价，断言不变）。
  const truth = await readTruth(page);
  const m = truth && truth.memos ? truth.memos.find((x) => x.title === 'S3行内口径') : null;
  return m ? m.doc : null;
};
const s3base = await readS3Doc();
const s3b1base = s3base && s3base.find((b) => b.id === 's3b1');
ok('S3 fixture: bool block starts multi-node with bool marks',
  !!s3b1base && s3b1base.children.length === 8 && s3b1base.children.some((c) => c.bold === true));

await page.evaluate(() => {
  const t = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')].find((e) => e.textContent.includes('S3行内口径'));
  if (t) t.click();
});
await page.waitForSelector('.detail', { timeout: 8000 });
await page.waitForTimeout(1000);

// 归一在打开时完成：bool 段首帧即 md 预览（格式元素呈现），
// 点进源码编辑可见字面标记全文（会话中途不许再翻形态）
const s3prev = await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) => h.textContent.includes('粗斜'));
  return hit ? {
    strong: [...hit.querySelectorAll('strong, b')].map((e) => e.textContent).join(''),
    link: [...hit.querySelectorAll('a')].map((e) => e.getAttribute('href')),
  } : null;
});
ok('S3 open: bool block normalized at open, previews formatted',
  !!s3prev && s3prev.strong.includes('粗') && s3prev.link.includes('https://example.com'));
await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) => h.textContent.includes('粗斜'));
  if (hit) hit.click();
});
await page.waitForSelector('[data-btype="mdsrc"]', { timeout: 8000 });
await page.waitForTimeout(300);
const s3src = await page.evaluate(() => {
  const el = document.querySelector('[data-btype="mdsrc"]');
  return el ? (el.textContent || '') : '';
});
ok('S3 source: literal marks visible in source edit',
  s3src.includes('**粗**') && s3src.includes('***粗斜***') && s3src.includes('[链](https://example.com)'));

// 在块内打字+退格触发回收，甲（源码编辑态）/丙（下划线段）各一次
const pokeBlock = async (bid) => {
  await page.evaluate((b) => {
    const el = document.querySelector(`[data-bid="${b}"]`);
    el.focus();
    const r = document.createRange();
    r.selectNodeContents(el);
    r.collapse(false);
    const s = getSelection();
    s.removeAllRanges();
    s.addRange(r);
  }, bid);
  await page.keyboard.type('x');
  await page.waitForTimeout(400);
  await page.keyboard.press('Backspace');
  await page.waitForTimeout(400);
};
await pokeBlock('s3b1');
await page.evaluate(() => { if (document.activeElement && document.activeElement.blur) document.activeElement.blur(); });
await page.waitForTimeout(600);
await pokeBlock('s3b3');

// 乙：字面段是 Rich 预览，点击进源码编辑，打字+退格后失焦回预览
await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) => h.textContent.includes('粗字'));
  if (hit) hit.click();
});
await page.waitForSelector('[data-btype="mdsrc"]', { timeout: 8000 });
await page.waitForTimeout(300);
await page.keyboard.type('x');
await page.waitForTimeout(300);
await page.keyboard.press('Backspace');
await page.waitForTimeout(300);
await page.evaluate(() => { if (document.activeElement && document.activeElement.blur) document.activeElement.blur(); });
await page.waitForTimeout(700);

await page.click('.editor-fab.left');
await page.waitForSelector('.list-item, .img-card', { timeout: 8000 });
await page.waitForTimeout(500);
const s3doc = await readS3Doc();
const s3b1 = s3doc && s3doc.find((b) => b.id === 's3b1');
const s3b2 = s3doc && s3doc.find((b) => b.id === 's3b2');
const s3b3 = s3doc && s3doc.find((b) => b.id === 's3b3');
const MARK_KEYS = ['bold', 'italic', 'strikethrough', 'strike', 'code'];
ok('S3 normalize: bool block saved as single literal text node',
  !!s3b1 && s3b1.children.length === 1 && typeof s3b1.children[0].text === 'string'
  && !MARK_KEYS.some((k) => k in s3b1.children[0]));
ok('S3 normalize: literal text carries all marks + link',
  !!s3b1 && s3b1.children[0].text.includes('**粗**') && s3b1.children[0].text.includes('***粗斜***')
  && s3b1.children[0].text.includes('*斜*') && s3b1.children[0].text.includes('~~删~~')
  && s3b1.children[0].text.includes('`码`') && s3b1.children[0].text.includes('[链](https://example.com)')
  && s3b1.children[0].text.startsWith('甲') && s3b1.children[0].text.endsWith('尾'));
ok('S3 roundtrip: literal block unchanged after edit roundtrip',
  !!s3b2 && s3b2.children.length === 1 && s3b2.children[0].text === '**粗字** 与 *斜字* 与 ==高亮== 尾');
ok('S3 underline: stays an underline node, plain text intact',
  !!s3b3 && s3b3.children.some((c) => c.underline === true && c.text === '下划')
  && s3b3.children.map((c) => c.text || '').join('') === '下划普通');

// 渲染不变：重开备忘，归一后的甲段以预览呈现且格式元素齐全
await page.evaluate(() => {
  const t = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')].find((e) => e.textContent.includes('S3行内口径'));
  if (t) t.click();
});
await page.waitForSelector('.detail', { timeout: 8000 });
await page.waitForTimeout(1000);
const s3render = await page.evaluate(() => {
  const hit = [...document.querySelectorAll('.md-hit')].find((h) => h.textContent.includes('粗斜'));
  if (!hit) return null;
  return {
    strong: [...hit.querySelectorAll('strong, b')].map((e) => e.textContent),
    em: [...hit.querySelectorAll('em, i')].map((e) => e.textContent),
    del: [...hit.querySelectorAll('del, s')].map((e) => e.textContent),
    code: [...hit.querySelectorAll('code')].map((e) => e.textContent),
    link: [...hit.querySelectorAll('a')].map((e) => e.getAttribute('href')),
  };
});
ok('S3 render: normalized block previews with formatting intact',
  !!s3render && s3render.strong.join('').includes('粗') && s3render.em.join('').includes('斜')
  && s3render.del.join('').includes('删') && s3render.code.join('').includes('码')
  && s3render.link.includes('https://example.com'));
await page.click('.editor-fab.left');
await page.waitForSelector('.list-item, .img-card', { timeout: 8000 });

reportErrors(errors);
await browser.close();

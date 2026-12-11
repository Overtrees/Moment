// Rust Web 高亮冒烟：编辑器 ==高亮== 实时效果三路——
// ① 手打 ==重点== 闭合同步后派生涂装成 <mark>（不等重
//    开；web-editor-text-run S1 机制改判：旧「闭合瞬间
//    JS 就地包元素」事件路已退役，成形 = 落模型后 core
// 打开时按原版口径渲染为行内预览 .md-preview-inline 里的
import { baseArg, makeChecker, launchBrowser, mobilePage, reportErrors } from './lib/harness.mjs';

const url = baseArg();
const browser = await launchBrowser();
// Diag trace 档（波次2分级）：inline paint queued 为流水行，探针显式开 trace 断言
const { ctx, page, errors } = await mobilePage(browser, { ctx: { acceptDownloads: true }, init: ['trace'], pageerror: 'collect' });
const { ok } = makeChecker('plain');

await page.goto(url, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.locator('.card-expand-wrapper .item-title-text').first().click().catch(() => {});
await page.click('.list-item:has-text("周末看展记录") .item-title-text');
await page.waitForSelector('.detail .ed-line', { timeout: 8000 });
// 等编辑器进场动画落定再量位置：进场 slideIn 期间根节点带
// translate（320ms 后 animDone 摘除），中途量 rect.left 会
// 叠上未走完的位移
await page.waitForFunction(
  () => { const r = document.querySelector('#editor-root'); return r && r.getAnimations().length === 0; },
  null,
  { timeout: 8000, polling: 100 }
);

// 度量对原版：正文左内距 16（段落宽 361 @393）、字数 130
// （字数口径 2026-12-05 用户改判：全部文本块计入，MD 段
// 取源码文本；2026-12-09 种子 demo 正文改常规粗体后源码
// 含 ** 标记 12 字，118→130，锁现行口径防静默漂移）
const padLeft = await page.$eval('.detail .ed-line', (e) => Math.round(e.getBoundingClientRect().left));
const metaText = await page.$eval('.editor-title-meta', (e) => e.innerText);
console.log('PAD LEFT:', padLeft, 'META:', metaText);
ok('editor padding-left 16', padLeft === 16);
ok('word count matches all-text-blocks formula (130)', metaText.includes('130字'));

// ⓪ 种子备忘自带的 ==…==（周末看展记录第二段）打开编辑器即应
// 是行内预览（原版实测：p.md-preview-inline + span 高亮）
const seedMark = await page.$$eval('.detail .md-preview-inline .moment-highlight', (els) => els.map((e) => e.textContent));
console.log('SEED MARKS:', JSON.stringify(seedMark));
ok('existing == renders as inline-preview span on open', seedMark.some((t) => t.includes('所谓的边界')));

// ① 手打 ==重点==：闭合 == 打完应立即成 mark
await page.click('.detail .ed-line >> nth=0');
await page.keyboard.press('End');
await page.keyboard.type('前==重点==后');
await page.waitForTimeout(500);
const mark1 = await page.$eval('.detail [data-bid] mark.moment-highlight', (e) => e.textContent).catch(() => null);
console.log('MARK1:', mark1);
ok('typed ==x== becomes mark in place', mark1 === '重点');
const blockText1 = await page.$eval('.detail .ed-line >> nth=0', (e) => e.innerText).catch(() => '');
ok('no literal == left in block', !blockText1.includes('=='));

// ② 斜杠高亮（空选区）：新块输入 / → 点高亮 → 键入带高亮
await page.keyboard.press('Enter');
await page.waitForTimeout(300);
await page.keyboard.type('/');
await page.waitForSelector('.slash-panel .slash-row[data-act="highlight"]', { timeout: 8000 });
await page.click('.slash-panel .slash-row[data-act="highlight"]');
await page.waitForTimeout(400);
await page.keyboard.type('斜杠亮');
await page.waitForTimeout(400);
const marks2 = await page.$$eval('.detail mark.moment-highlight', (els) => els.map((e) => e.textContent));
console.log('MARKS2:', JSON.stringify(marks2));
ok('slash highlight types into mark', marks2.some((t) => t.includes('斜杠亮')));

// ③ 有选区包 mark：直接走桥函数（与斜杠行内命令同一通路）
await page.keyboard.press('Enter');
await page.waitForTimeout(300);
await page.keyboard.type('包裹测试');
await page.waitForTimeout(300);
const wrapped = await page.evaluate(() => {
  const els = Array.from(document.querySelectorAll('.detail [data-bid]'));
  const el = els.find((e) => e.textContent.includes('包裹测试'));
  if (!el) return 'no-el';
  const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
  let n = walker.nextNode();
  while (n && !n.textContent.includes('包裹测试')) n = walker.nextNode();
  if (!n) return 'no-text';
  const range = document.createRange();
  range.setStart(n, n.textContent.indexOf('包裹测试'));
  range.setEnd(n, n.textContent.indexOf('包裹测试') + 4);
  const sel = window.getSelection();
  sel.removeAllRanges();
  sel.addRange(range);
  return new Promise((resolve) => setTimeout(() => {
    const html = window.__mnInline ? window.__mnInline('highlight', el.dataset.bid) : 'no-fn';
    resolve(html);
  }, 250));
});
console.log('WRAPPED:', wrapped);
ok('selection wrapped in mark', typeof wrapped === 'string' && wrapped.includes('<mark class="moment-highlight">包裹测试</mark>'));

// 诊断：高亮成形应有 EDIT 日志。Diag 落盘为 1s 节流合
// 并写（批10 T-F），固定短等再读会落在节流窗内假红，改轮
// 询等目标行落盘（200ms 步进、上限约 6s）后仍按原判据断言。
// 判据改判（S1，R51）：旧行 'highlight mark synced' 是已
let diag = '';
for (let i = 0; i < 30; i++) {
  diag = await page.evaluate(() => localStorage.getItem('moment_diag_v1') || '');
  if (diag.includes('inline paint queued')) break;
  await page.waitForTimeout(200);
}
ok('diag logs highlight paint', diag.includes('inline paint queued'));

// ④ 刷新持久：高亮仍在（存字面 ==、打开重渲染为行内预览 span），且不露 ==
await page.click('.editor-fab.left');
await page.waitForSelector('.list-item', { timeout: 8000 });
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.locator('.card-expand-wrapper .item-title-text').first().click().catch(() => {});
await page.click('.list-item:has-text("周末看展记录") .item-title-text');
await page.waitForSelector('.detail .ed-line', { timeout: 8000 });
// 判据改判（任务27）：手打高亮落在首个 ed-line（现行种子
// 为 H2「实用信息」游程块），渲染为块内 mark 而非 MD 段的
// .md-preview-inline——祖先面随块型而异，行为真值是刷新后
// mark 在场且不露 ==，不断言实现面。waitForFunction 第二
// 参是 arg 非 options，旧写法超时恒 30s 一并修正。
await page.waitForFunction(
  () => Array.from(document.querySelectorAll('.detail .moment-highlight')).some((e) => e.textContent === '重点'),
  null,
  { timeout: 8000 }
);
const marksAfter = await page.$$eval('.detail .moment-highlight', (els) => els.map((e) => e.textContent));
console.log('MARKS AFTER RELOAD:', JSON.stringify(marksAfter));
ok('highlights survive reload as marks', marksAfter.includes('重点') && marksAfter.some((t) => t.includes('斜杠亮')));
const detailText = await page.$eval('.detail', (e) => e.innerText);
ok('no literal == after reload', !detailText.includes('=='));

reportErrors(errors);
await browser.close();

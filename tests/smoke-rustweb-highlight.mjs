// Rust Web 高亮冒烟：编辑器 ==高亮== 实时效果三路——
// ① 手打 ==重点== 闭合同步后派生涂装成 <mark>（不等重
//    开；web-editor-text-run S1 机制改判：旧「闭合瞬间
//    JS 就地包元素」事件路已退役，成形 = 落模型后 core
//    派生重涂，时序以同步拍为准、断言等值不变）
// ② 斜杠高亮命令空选区插入 mark 占位、键入即带高亮
// ③ __mnInline 有选区时直接包 mark
// 以及往返持久：刷新后高亮仍在且 == 不露字面（存 == 字面；
// 打开时按原版口径渲染为行内预览 .md-preview-inline 里的
// span.moment-highlight——原版实测形态，非 <mark>）
import { chromium } from 'playwright-core';

const url = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, acceptDownloads: true });
const page = await ctx.newPage();
const errors = [];
page.on('pageerror', (e) => errors.push(String(e)));
const ok = (name, cond) => console.log((cond ? '✓ ' : '✗ ') + name);

await page.goto(url, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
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

// 度量对原版：正文左内距 16（段落宽 361 @393）、字数 118
// （字数口径 2026-12-05 用户改判：全部文本块计入——段落
// 三块 114（旧口径值）+ 标题块「实用信息」4 字；备忘标题
// 不计。字数线消费方对账随批七 S5 完成）
const padLeft = await page.$eval('.detail .ed-line', (e) => Math.round(e.getBoundingClientRect().left));
const metaText = await page.$eval('.editor-title-meta', (e) => e.innerText);
console.log('PAD LEFT:', padLeft, 'META:', metaText);
ok('editor padding-left 16', padLeft === 16);
ok('word count matches all-text-blocks formula (118)', metaText.includes('118字'));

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
// 退役的 realtimeHighlight→pasteSync 路记行；派生机制的
// 等价证据 = Rust 侧 'inline paint queued' 记行（成形决
// 策点），断言对象随机制换代、覆盖意图（成形必有 Diag
// 账）不变。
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
await page.click('.list-item:has-text("周末看展记录") .item-title-text');
await page.waitForSelector('.detail .ed-line', { timeout: 8000 });
await page.waitForFunction(
  () => Array.from(document.querySelectorAll('.detail .md-preview-inline .moment-highlight')).some((e) => e.textContent === '重点'),
  { timeout: 8000 }
);
const marksAfter = await page.$$eval('.detail .md-preview-inline .moment-highlight', (els) => els.map((e) => e.textContent));
console.log('MARKS AFTER RELOAD:', JSON.stringify(marksAfter));
ok('highlights survive reload as inline previews', marksAfter.includes('重点') && marksAfter.some((t) => t.includes('斜杠亮')));
const detailText = await page.$eval('.detail', (e) => e.innerText);
ok('no literal == after reload', !detailText.includes('=='));

console.log('ERRORS:', errors.length ? errors.join(' | ') : 'none');
await browser.close();

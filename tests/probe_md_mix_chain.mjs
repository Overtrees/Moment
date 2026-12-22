// 探针（MD 全链审计线3 混搭段）：渲染后同行混搭续写
// （行内粗/斜/删/码/链/标签与普通文字同行）+ 换行混搭
// （多块相邻回车/空项退出/退格合并/方向键跨块）+ 保存
// 重开往返 + Diag 决策行。真键盘 + CDP 真组字序列。
// 用法：node probe_md_mix_chain.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8097/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const chk = makeChecker();
const ok = chk.ok;
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const INLINE = '前 **粗** 中 *斜* ~~删~~ `码` [链](https://example.com) #标签 后';
const FIXTURE = [
  { id: 'mix-inline', title: 'mix-inline', pinned: false, createdAt: TS, updatedAt: TS, doc: [
    para('mi-a', INLINE), para('mi-tail', '尾段')] },
  { id: 'mix-blocks', title: 'mix-blocks', pinned: false, createdAt: TS, updatedAt: TS, doc: [
    para('mb-head', '# 标题尾'),
    para('mb-list', '- 项一 **粗**'),
    para('mb-list2', '- 项二'),
    para('mb-todo', '- [ ] 待办 *斜*'),
    para('mb-quote', '> 引用尾'),
    para('mb-plain', '普通段'),
    para('mb-tail', '')] },
];
const zip = zipStore([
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
await page.setInputFiles('#file-import', { name: 'mix.zip', mimeType: 'application/zip', buffer: zip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
ok('夹具导入成功', true);

const openMemo = async (id) => {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body .md-hit, .editor-body [data-bid]', { timeout: 30000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await page.waitForTimeout(800);
};
const blocks = () => page.evaluate(() =>
  [...document.querySelectorAll('.editor-body > *')].map((e) => ({
    cls: e.className.split(' ')[0], bids: e.dataset.bids || e.dataset.bid || '',
    btype: e.dataset.btype || '', text: e.textContent,
  })));
const active = () => page.evaluate(() => {
  const ae = document.activeElement;
  return ae ? { cls: ae.className, bid: ae.dataset?.bid || '', btype: ae.dataset?.btype || '',
    text: (ae.textContent || '').slice(0, 80), inEditor: !!ae.closest?.('.editor-body') } : null;
});
// 血统（2026-12-14 面板统一裁定后改判）：点行内面
// （粗/斜/链等）开编辑面板、点普通文本才进源码，
// 本探针进源码走真用户路径点行首普通文本。旧落点
// x+40 在 A4 后 strong 变宽（粗→粗字）时落入面内
// 开面板，后续按键改面板文本致 A5-A7 假红。
const clickBid = async (bid, dx = 8) => {
  const box = await page.evaluate((b) => {
    const h = [...document.querySelectorAll('.md-hit')]
      .find((e) => (e.dataset.bids || '').split(',').includes(b));
    if (!h) return null;
    const r = h.getBoundingClientRect(); return { x: r.x, y: r.y + r.height / 2 };
  }, bid);
  if (!box) throw new Error('no md-hit ' + bid);
  await page.mouse.click(box.x + dx, box.y);
  await page.waitForTimeout(700);
};
const clickText = async (txt) => {
  const box = await page.evaluate((t) => {
    const h = [...document.querySelectorAll('.editor-body .run-host, .editor-body [data-bid]')]
      .find((e) => e.textContent.includes(t));
    if (!h) return null;
    const r = h.getBoundingClientRect(); return { x: r.x + 30, y: r.y + Math.min(12, r.height / 2) };
  }, txt);
  if (!box) throw new Error('no text ' + txt);
  await page.mouse.click(box.x, box.y);
  await page.waitForTimeout(700);
};
const hitHtml = (bid) => page.evaluate((b) => {
  const h = [...document.querySelectorAll('.md-hit')]
    .find((e) => (e.dataset.bids || '').split(',').includes(b));
  return h ? h.innerHTML : null;
}, bid);
const cdp = await ctx.newCDPSession(page);
const imeType = async (text) => {
  // 真组字序列：composition 逐字预编辑后上屏
  for (let i = 1; i <= text.length; i++) {
    await cdp.send('Input.imeSetComposition', { text: text.slice(0, i), selectionStart: i, selectionEnd: i });
    await page.waitForTimeout(60);
  }
  await cdp.send('Input.insertText', { text });
  await page.waitForTimeout(300);
};

// ═══ A 同行混搭 ═══
await openMemo('mix-inline');
const html0 = await hitHtml('mi-a');
// 三替身（run-in/kv-chip）后 strong/code 带 class 属性（可为空），
// 断言锁标签行为不锁裸标签字面（2026-12-10 合流红定因改判）。
ok('A1 行内渲染 strong/em/del/code/a 齐备',
  !!html0 && /<strong[\s>]/.test(html0) && /<em>/.test(html0) && /<del/.test(html0)
  && /<code[\s>]/.test(html0) && /<a href="https:\/\/example\.com">/.test(html0), html0?.slice(0, 200));
ok('A1 标签以文本呈现不吞字', !!html0 && html0.includes('#标签'), html0?.slice(0, 200));
await clickBid('mi-a');
let act = await active();
ok('A2 点渲染态进源码态且源码逐字', act?.btype === 'mdsrc' && act.text.replace(/\u00a0/g, ' ') === INLINE,
  JSON.stringify(act));
// A3 段尾续写普通文字 + 组字中文，焦点转移提交后渲染不破
await page.keyboard.press('End');
await page.keyboard.type(' 续');
await imeType('写中文');
await page.waitForTimeout(400);
await clickText('尾段');
const html1 = await hitHtml('mi-a');
ok('A3 续写提交后 strong 仍在且新字在位',
  !!html1 && /<strong[\s>]/.test(html1) && html1.includes('续写中文'), html1?.slice(0, 300));
// A4 标记内编辑：Home 后右移进 **粗** 内打字
await clickBid('mi-a');
await page.keyboard.press('Home');
for (let i = 0; i < 5; i++) await page.keyboard.press('ArrowRight'); // 前,space,*,*,粗 → 光标在粗后标记内
await page.keyboard.type('字');
await page.waitForTimeout(400);
await clickText('尾段');
const html2 = await hitHtml('mi-a');
ok('A4 粗标记内打字落入 strong', !!html2 && /<strong[^>]*><span[^>]*>粗字<\/span><\/strong>/.test(html2),
  html2?.slice(0, 300));
// A5 破坏标记：删一个 * 后字面呈现不丢字不崩
await clickBid('mi-a');
await page.keyboard.press('Home');
for (let i = 0; i < 2; i++) await page.keyboard.press('ArrowRight');
await page.keyboard.press('Backspace'); // 删首个 *
await page.waitForTimeout(400);
await clickText('尾段');
const html3 = await hitHtml('mi-a');
const blocksA5 = await blocks();
ok('A5 破标记后正文不丢', blocksA5.some((b) => b.text.includes('粗字') && b.text.includes('续写中文')),
  JSON.stringify(blocksA5));
console.log('A5 html', html3?.slice(0, 300));
// 恢复标记供往返断言：源码态补回 *
await clickBid('mi-a').catch(async () => { await clickText('粗字'); });
act = await active();
if (act?.btype === 'mdsrc' || act?.inEditor) {
  await page.keyboard.press('Home');
  for (let i = 0; i < 2; i++) await page.keyboard.press('ArrowRight');
  await page.keyboard.type('*');
  await page.waitForTimeout(400);
  await clickText('尾段');
}
const html4 = await hitHtml('mi-a');
ok('A5 补回标记后 strong 恢复', !!html4 && /<strong[\s>]/.test(html4), html4?.slice(0, 300));
// A6 链接 URL 编辑：源码内改 example→sample。块内全选
// 认 Home+Shift+End（Ctrl+A 自 2026-12-22 单次即全篇、
// 与 iOS 对齐，源码态同——旧 Ctrl+A 限本块口径退役）。
await clickBid('mi-a');
await page.keyboard.press('Home');
await page.keyboard.press('Shift+End');
await page.keyboard.type(INLINE.replace('粗', '粗字').replace('example.com', 'sample.org') + ' 续写中文');
await page.waitForTimeout(400);
await clickText('尾段');
const html5 = await hitHtml('mi-a');
ok('A6 链接 URL 改后 href 更新', !!html5 && html5.includes('https://sample.org'), html5?.slice(0, 300));
// A7 标签续写
await clickBid('mi-a');
await page.keyboard.press('End');
await page.keyboard.type(' #新标签');
await page.waitForTimeout(400);
await clickText('尾段');
const html6 = await hitHtml('mi-a');
ok('A7 新标签续写在位且行内渲染不破', !!html6 && html6.includes('#新标签') && /<strong[\s>]/.test(html6),
  html6?.slice(0, 300));

// ═══ B 换行混搭 ═══
await openMemo('mix-blocks');
// B1 标题回车：提交 + 焦点落下一可编辑段且可续写
await clickBid('mb-head');
await page.keyboard.press('Enter');
await page.waitForTimeout(700);
act = await active();
ok('B1 标题回车提交回渲染', !!(await hitHtml('mb-head')));
ok('B1 标题回车后焦点不丢（落编辑面）', !!act?.inEditor, JSON.stringify(act));
await page.keyboard.type('标题下新行');
await page.waitForTimeout(500);
let bl = await blocks();
ok('B1 回车后打字落入文档', bl.some((b) => b.text.includes('标题下新行')), JSON.stringify(bl));
// B2 列表续项 + 待办续项 + 空项退出落焦
await clickBid('mb-list');
act = await active();
ok('B2 列表组点入合并源码态（组员全并入首块）', act?.btype === 'mdsrc'
  && ['- 项一', '- 项二', '- [ ] 待办'].every((s) => act.text.replace(/\u00a0/g, ' ').includes(s)),
  JSON.stringify(act));
await page.keyboard.press('ControlOrMeta+End');
await page.keyboard.press('Enter');
await page.waitForTimeout(600);
act = await active();
ok('B2 待办行尾回车续待办骨架', act?.btype === 'mdsrc' && /- \[ \]/.test(act.text.slice(-12)),
  JSON.stringify(act));
await page.keyboard.type('新待办');
await page.keyboard.press('Enter');
await page.waitForTimeout(600);
await page.keyboard.press('Enter'); // 空项退出
await page.waitForTimeout(700);
act = await active();
const listHtml = await hitHtml('mb-list');
ok('B2 空项回车提交回渲染且新待办在位', !!listHtml && listHtml.includes('新待办'), listHtml?.slice(0, 200));
ok('B2 空项退出后焦点不丢', !!act?.inEditor, JSON.stringify(act));
// B3 引用回车提交落焦续写
await clickBid('mb-quote');
await page.keyboard.press('Enter');
await page.waitForTimeout(700);
act = await active();
ok('B3 引用回车提交且焦点不丢', !!(await hitHtml('mb-quote')) && !!act?.inEditor, JSON.stringify(act));
// B4 普通段段首退格合并进引用：进源码态落接缝、正文不丢
await clickText('普通段');
await page.keyboard.press('Home');
await page.keyboard.press('Backspace');
await page.waitForTimeout(800);
act = await active();
bl = await blocks();
ok('B4 退格合并后正文不丢', bl.some((b) => b.text.includes('引用尾') && b.text.includes('普通段')),
  JSON.stringify(bl));
ok('B4 合并后焦点在编辑面（源码态接缝）', !!act?.inEditor && act.btype === 'mdsrc', JSON.stringify(act));
await page.keyboard.type('缝');
await page.waitForTimeout(400);
bl = await blocks();
ok('B4 接缝处可继续打字', bl.some((b) => b.text.includes('缝')), JSON.stringify(bl));
// 提交合并块
await page.keyboard.press('Enter');
await page.waitForTimeout(700);
const quoteHtml = await hitHtml('mb-quote');
ok('B4 合并块提交后引用渲染含合并文', !!quoteHtml && quoteHtml.includes('普通段'), quoteHtml?.slice(0, 200));
// B5 方向键跨块：普通可编辑段上移/下移焦点移动
await openMemo('mix-blocks');
await clickText('标题下新行').catch(() => {});
act = await active();
const beforeArrow = act?.bid || act?.text;
await page.keyboard.press('ArrowDown');
await page.waitForTimeout(500);
act = await active();
ok('B5 下方向键焦点仍在编辑面', !!act?.inEditor, JSON.stringify(act));
await page.keyboard.press('ArrowUp');
await page.waitForTimeout(500);
act = await active();
ok('B5 上方向键焦点仍在编辑面', !!act?.inEditor, JSON.stringify(act));
console.log('B5 before', beforeArrow, 'after', JSON.stringify(act));
// B6 保存重开往返一致
await page.waitForTimeout(1500); // 落盘
// oracle 剥锚（2026-12-15 线 C 合流改判）：空段光标锚 ZWSP
// 是编辑态 DOM 锚非内容，落盘不存；往返一致认剥锚后块文。
const stripAnchor = (t) => t.replace(/\u200b/g, '');
const beforeReload = (await blocks()).map((b) => stripAnchor(b.text)).join('|');
await openMemo('mix-blocks');
const afterReload = (await blocks()).map((b) => stripAnchor(b.text)).join('|');
ok('B6 重开往返块文一致', beforeReload === afterReload,
  `before=${beforeReload}\nafter=${afterReload}`);
await openMemo('mix-inline');
const inlineAfter = await hitHtml('mi-a');
ok('B6 行内混搭重开渲染一致', !!inlineAfter && /<strong[\s>]/.test(inlineAfter)
  && inlineAfter.includes('#新标签') && inlineAfter.includes('sample.org'), inlineAfter?.slice(0, 300));
// B7 Diag 决策行
const diag = await page.evaluate(() => {
  try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]').join('\n'); }
  catch { return ''; }
});
console.log('DIAG-FOCUS', diag.split('\n').filter(l => /md done next|focus|merge into/.test(l)).slice(-20).join('\n'));
ok('B7 Diag 有回车路由决策行', /md链 回车到达.*路由判定/.test(diag));
ok('B7 Diag 有提交决策行', /md链 提交|md source done/.test(diag));
ok('全程零 pageerror', pageErrors === 0, `errors=${pageErrors}`);
await browser.close();
chk.finish();

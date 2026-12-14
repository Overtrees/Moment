// 探针（fix_md_enter_blur_commit_20261207）：AL-5 改判
// 焦点转移即提交 + iOS 回车链根治。覆盖：斜杠选
// heading/todo 打字后点下方段/他块 → 原块转渲染态
// （md-hit 在位、mdsrc 消失）；codeBlock 两节 2026-12-14
// D 空段原子化改判（注血统，见节内）；负对照同块移动
// 用法：node probe_md_blur_commit.mjs [base]
import { L, baseArg, makeChecker, launchBrowser, mobilePage, waitSplash, zipStore } from './lib/harness.mjs';

const base = baseArg();
const browser = await launchBrowser();
const { ok, done } = makeChecker();

const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });
// 每场景一篇隔离：标签段 / 他段 / 尾空段，斜杠宿段插在标签段后。
const CASES = ['bc-head-below', 'bc-head-other', 'bc-todo', 'bc-code', 'bc-neg', 'bc-ios-false', 'bc-ios-true', 'bc-comp', 'bc-apply-focus', 'bc-list-code', 'bc-code-enter', 'bc-ime-apply', 'bc-ime-confirm', 'bc-diag-fail', 'bc-inline'];
const FIXTURE = CASES.map((id) => memoOf(id, id, [
  para(id + '-label', '标签段'), para(id + '-other', '他段文字'), para(id + '-tail', ''),
]));
FIXTURE.push(memoOf('bc-slot', 'bc-slot', [
  para('bc-slot-h', '# 槽标题'), para('bc-slot-q', '> 槽引用'), para('bc-slot-tail', ''),
]));
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const { ctx, page } = await mobilePage(browser, { init: ['hint'], pageerror: 'log160' });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'md_blur_commit.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.click('.backup-modal .backup-btn.secondary');
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
ok('夹具导入成功', true);

const openMemo = async (id) => {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 30000 });
  await waitSplash(page, { timeout: 30000, polling: null, swallow: false });
  await page.waitForTimeout(700);
};
const editState = () => page.evaluate(() => {
  const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
  return el ? { bid: el.dataset.bid, text: el.innerText.replace(/\u200b/g, '').replace(/ /g, ' ') } : null;
});
const hitOf = (bid) => page.evaluate((b) => {
  const h = [...document.querySelectorAll('.editor-body .md-hit')]
    .find((e) => (e.dataset.bids || '').split(',').includes(b));
  return h ? { state: h.dataset.mdstate, text: h.textContent } : null;
}, bid);
const waitRender = async (bid) => {
  await page.waitForFunction((b) =>
    [...document.querySelectorAll('.editor-body .md-hit')]
      .some((e) => (e.dataset.bids || '').split(',').includes(b)),
    bid, { timeout: 10000 }).catch(() => {});
  await page.waitForTimeout(400);
};
// 标签段末回车出新段 → 打 / → 点选 act → 返回宿段 bid。
async function slashPick(id, act) {
  await openMemo(id);
  await page.click(`[data-bid="${id}-label"]`);
  await page.waitForTimeout(400);
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(600);
  await page.keyboard.type('/');
  await page.waitForSelector('#slash-panel', { timeout: 15000 });
  await page.waitForTimeout(400);
  const item = page.locator(`#slash-panel [data-act="${act}"]`);
  await item.scrollIntoViewIfNeeded().catch(() => {});
  await page.waitForTimeout(200);
  await item.click({ timeout: 10000 });
  await page.waitForTimeout(900);
  return (await editState())?.bid || null;
}
// 原子+面板形态状态（D 改判 codeBlock 节用）：原子面
// 清单、面板草稿、语言 chip 行几何、光标所在段、全文。
const atomState = () => page.evaluate(() => {
  const wrap = document.querySelector('.mn-atom-editor-wrap');
  const chipRow = document.querySelector('.mn-atom-variants');
  const wr = wrap?.getBoundingClientRect();
  const s = getSelection();
  const n = s && s.rangeCount ? s.anchorNode : null;
  const el = n && n.nodeType === 1 ? n : n?.parentElement;
  return {
    atoms: [...document.querySelectorAll('.editor-body span.mn-atom')]
      .map((a) => a.className.replace('mn-atom ', '') + ':' + a.textContent),
    panel: document.querySelector('.mn-atom-editor')?.value ?? null,
    mdsrc: !!document.querySelector('.editor-body [data-btype="mdsrc"]'),
    wrap: wr ? { x: wr.x, y: wr.y, w: wr.width, h: wr.height, right: wr.right, bottom: wr.bottom } : null,
    chipRow: chipRow ? {
      h: chipRow.getBoundingClientRect().height,
      scrollW: chipRow.scrollWidth, clientW: chipRow.clientWidth,
      chips: chipRow.querySelectorAll('button').length,
    } : null,
    selBid: el?.closest?.('[data-bid]')?.dataset?.bid || null,
    body: document.querySelector('.editor-body')?.innerText || '',
  };
});
// iOS 虚拟键盘回车模拟：keydown Unidentified/229（被组
// 字守卫吞）+ beforeinput insertParagraph（主路）。
const iosEnter = (isComposing) => page.evaluate((ic) => {
  const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
  if (!el) return false;
  el.dispatchEvent(new KeyboardEvent('keydown', { key: 'Unidentified', keyCode: 229, bubbles: true, cancelable: true }));
  el.dispatchEvent(new InputEvent('beforeinput', { inputType: 'insertParagraph', isComposing: ic, bubbles: true, cancelable: true }));
  return true;
}, isComposing);

// ---------- heading 打字后点下方段 → 提交渲染 ----------
{
  const bid = await slashPick('bc-head-below', 'heading1');
  await page.keyboard.type('标题甲');
  await page.waitForTimeout(600);
  await page.click('[data-bid="bc-head-below-tail"]');
  await waitRender(bid);
  const es = await editState(); const hit = await hitOf(bid);
  ok('heading 点下方段焦点转移提交（md-hit 在位、mdsrc 消失）',
    !!bid && es === null && hit?.state === 'render' && hit.text === '标题甲',
    JSON.stringify({ bid, es, hit }));
}
// ---------- heading 打字后点他块 → 提交渲染 ----------
{
  const bid = await slashPick('bc-head-other', 'heading1');
  await page.keyboard.type('标题乙');
  await page.waitForTimeout(600);
  await page.click('[data-bid="bc-head-other-other"]');
  await waitRender(bid);
  const es = await editState(); const hit = await hitOf(bid);
  ok('heading 点他块焦点转移提交', es === null && hit?.text === '标题乙',
    JSON.stringify({ es, hit }));
}
// ---------- todo 打字后点下方段 → 提交渲染 ----------
{
  const bid = await slashPick('bc-todo', 'todo');
  await page.keyboard.type('待办甲');
  await page.waitForTimeout(600);
  await page.click('[data-bid="bc-todo-tail"]');
  await waitRender(bid);
  const es = await editState(); const hit = await hitOf(bid);
  ok('todo 点下方段焦点转移提交', es === null && !!hit && hit.text.includes('待办甲'),
    JSON.stringify({ es, hit }));
}
// ---------- codeBlock 面板改字后点面板外下方段 → 提交落焦 ----------
// 改判（2026-12-14 D 空段原子化，注血统）：空段斜杠
// codeBlock 不再落围栏骨架源码态（旧口径打字后点下方
// 段 mdsrc 焦点转移提交转 md-hit），改产代码原子+开面
// 板改种子。真路径等价断言：产原子/面板种子、语言
// chip 单行横滚不折行撑高面板（W4 根治：折行面板高
// 416 盖下方十余段、点下方段误触 chip 改语言）、面板
// 改字未提交、点面板外下方段（tail 露出部）失焦提交
// 渲染含正文且光标落该段续打。
{
  await slashPick('bc-code', 'codeBlock');
  let st = await atomState();
  ok('codeBlock 空段产代码原子+面板种子 code、无围栏骨架',
    st.atoms.some((a) => a.startsWith('mn-atom-code:') && a.endsWith(':code'))
      && st.panel === 'code' && !st.mdsrc,
    JSON.stringify(st));
  ok('codeBlock 语言 chip 单行横滚（行高一行、scrollW>clientW、面板不撑高）',
    !!st.chipRow && st.chipRow.chips > 10 && st.chipRow.h <= 40
      && st.chipRow.scrollW > st.chipRow.clientW
      && !!st.wrap && st.wrap.h < 300,
    JSON.stringify({ chipRow: st.chipRow, wrap: st.wrap }));
  await page.keyboard.type('let a = 1;');
  await page.waitForTimeout(600);
  st = await atomState();
  ok('codeBlock 面板改字未提交：草稿在面板、原子仍种子',
    st.panel === 'let a = 1;'
      && st.atoms.some((a) => a.startsWith('mn-atom-code:') && a.endsWith(':code')),
    JSON.stringify(st));
  // 点面板外下方段：tail 段被面板盖住左部，取露出部
  // 中点真点（elementFromPoint 先验命中 tail 本体，
  // 不点面板/chip 冒充下方段）。
  const clickPt = await page.evaluate(() => {
    const tail = document.querySelector('[data-bid="bc-code-tail"]');
    const wrap = document.querySelector('.mn-atom-editor-wrap');
    if (!tail || !wrap) return null;
    const t = tail.getBoundingClientRect();
    const w = wrap.getBoundingClientRect();
    const x = w.right + (t.right - w.right) / 2;
    const y = t.y + t.height / 2;
    const hit = document.elementFromPoint(x, y);
    return { x, y, exposed: t.right - w.right,
      hitBid: hit?.closest?.('[data-bid]')?.dataset?.bid || null,
      hitCls: hit ? String(hit.className).slice(0, 40) : null };
  });
  ok('codeBlock 下方段露出部命中本体（非面板拦截）',
    !!clickPt && clickPt.exposed > 20 && clickPt.hitBid === 'bc-code-tail',
    JSON.stringify(clickPt));
  await page.mouse.click(clickPt.x, clickPt.y);
  await page.waitForTimeout(900);
  st = await atomState();
  ok('codeBlock 点面板外下方段失焦提交：渲染含正文、面板关闭、光标落下方段',
    st.panel === null && !st.mdsrc
      && st.atoms.some((a) => a.startsWith('mn-atom-code:') && a.includes('let a = 1;'))
      && st.selBid === 'bc-code-tail',
    JSON.stringify(st));
  await page.keyboard.type('尾字');
  await page.waitForTimeout(600);
  st = await atomState();
  ok('codeBlock 提交后下方段续打落该段、原子正文保真',
    st.body.includes('尾字') && st.selBid === 'bc-code-tail'
      && st.atoms.some((a) => a.includes('let a = 1;') && !a.includes('尾字')),
    JSON.stringify(st));
}
// ---------- 负对照：同块移动 / 开斜杠面板 / Shift+Enter 不提交 ----------
{
  const bid = await slashPick('bc-neg', 'heading1');
  await page.keyboard.type('负对照');
  await page.waitForTimeout(600);
  await page.click(`[data-bid="${bid}"]`);
  await page.waitForTimeout(600);
  let es = await editState();
  ok('负对照：同块内移动光标不提交', es?.bid === bid && es.text.includes('负对照'), JSON.stringify(es));
  await page.keyboard.press('End');
  await page.keyboard.type('/');
  await page.waitForSelector('#slash-panel', { timeout: 15000 });
  await page.waitForTimeout(600);
  es = await editState();
  ok('负对照：开斜杠面板不提交', es?.bid === bid, JSON.stringify(es));
  await page.keyboard.press('Escape');
  await page.waitForTimeout(500);
  await page.keyboard.press('Backspace'); // 删掉刚打的 /
  await page.waitForTimeout(500);
  await page.keyboard.press('Shift+Enter');
  await page.waitForTimeout(700);
  es = await editState();
  ok('负对照：Shift+Enter 不提交（仍编辑态）', es?.bid === bid, JSON.stringify(es));
}
// ---------- iOS 模拟：beforeinput isComposing=false 提交 ----------
{
  const bid = await slashPick('bc-ios-false', 'heading1');
  await page.keyboard.type('苹果甲');
  await page.waitForTimeout(600);
  await iosEnter(false);
  await waitRender(bid);
  const es = await editState(); const hit = await hitOf(bid);
  ok('iOS 模拟 isComposing=false：Unidentified/229 + insertParagraph 提交',
    es === null && hit?.text === '苹果甲', JSON.stringify({ es, hit }));
}
// ---------- iOS 模拟：beforeinput isComposing=true（无 marked text）提交 ----------
{
  const bid = await slashPick('bc-ios-true', 'heading1');
  await page.keyboard.type('苹果乙');
  await page.waitForTimeout(600);
  await iosEnter(true);
  await waitRender(bid);
  const es = await editState(); const hit = await hitOf(bid);
  ok('iOS 模拟 isComposing=true 且无 marked text：不一致按提交',
    es === null && hit?.text === '苹果乙', JSON.stringify({ es, hit }));
}
// ---------- compositionstart 后无 compositionend → 套用 → 回车不卡死 ----------
{
  await openMemo('bc-comp');
  await page.click('[data-bid="bc-comp-label"]');
  await page.waitForTimeout(400);
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(600);
  await page.keyboard.type('/');
  await page.waitForSelector('#slash-panel', { timeout: 15000 });
  await page.waitForTimeout(400);
  // 组字开始后永不发 compositionend（iOS 点选失焦形态）
  await page.evaluate(() => {
    const el = document.activeElement;
    el.dispatchEvent(new CompositionEvent('compositionstart', { bubbles: true }));
  });
  const item = page.locator('#slash-panel [data-act="heading1"]');
  await item.scrollIntoViewIfNeeded().catch(() => {});
  await item.click({ timeout: 10000 });
  await page.waitForTimeout(900);
  await page.keyboard.type('组字后');
  await page.waitForTimeout(600);
  const bid = (await editState())?.bid;
  await iosEnter(false);
  await waitRender(bid);
  const es = await editState(); const hit = await hitOf(bid);
  ok('compositionstart 无 compositionend 套用后回车不卡死',
    !!bid && es === null && hit?.text === '组字后', JSON.stringify({ bid, es, hit }));
}
// ---------- 套用后不点击：焦点在 mdsrc + 直接回车提交 ----------
{
  const bid = await slashPick('bc-apply-focus', 'heading1');
  const active = await page.evaluate(() => ({
    btype: document.activeElement?.dataset?.btype || document.activeElement?.tagName,
    bid: document.activeElement?.dataset?.bid || null,
  }));
  ok('斜杠套用后焦点在 mdsrc（保焦）', active.btype === 'mdsrc' && active.bid === bid,
    JSON.stringify({ active, bid }));
  await page.keyboard.type('直达');
  await page.waitForTimeout(600);
  await iosEnter(false);
  await waitRender(bid);
  const es = await editState(); const hit = await hitOf(bid);
  ok('套用后不点击直接回车提交', es === null && !!hit && hit.text.includes('直达'),
    JSON.stringify({ es, hit }));
}
// ---------- 负对照：list/code 非空回车续项续行 ----------
{
  const bid = await slashPick('bc-list-code', 'todo');
  await page.keyboard.type('清单甲');
  await page.waitForTimeout(600);
  await page.keyboard.press('Enter');
  await page.waitForTimeout(700);
  let es = await editState();
  ok('负对照：todo 非空项回车续项不提交',
    es?.bid === bid && es.text.includes('- [ ] 清单甲') && es.text.trimEnd().endsWith('- [ ]'),
    JSON.stringify(es));
  await page.keyboard.press('Enter'); // 空项提交退出
  await waitRender(bid);
  const hit = await hitOf(bid);
  ok('todo 空项回车删空项提交', !!hit && hit.text.includes('清单甲'), JSON.stringify(hit));
}

{
  // 改判（2026-12-14 D 空段原子化，注血统）：旧口径
  // 围栏源码态非空行回车续行、空行回车提交；现短代码
  // 原子面板单行口径——Shift+Enter 亦提交不换行、多行
  // 粘入草稿在面板、Enter 提交折空格单行。等价断言锁
  // 面板多行/提交口径，不再锁围栏续行。
  await slashPick('bc-code-enter', 'codeBlock');
  await page.keyboard.type('let b = 2;');
  await page.waitForTimeout(600);
  let st = await atomState();
  ok('code-enter 面板改字未提交：草稿在面板、原子仍种子',
    st.panel === 'let b = 2;'
      && st.atoms.some((a) => a.startsWith('mn-atom-code:') && a.endsWith(':code')),
    JSON.stringify(st));
  await page.keyboard.press('Shift+Enter'); // 单行口径：提交不换行
  await page.waitForTimeout(800);
  st = await atomState();
  ok('code-enter Shift+Enter 提交不换行：渲染含正文、面板关闭',
    st.panel === null && !st.mdsrc
      && st.atoms.some((a) => a.startsWith('mn-atom-code:') && a.includes('let b = 2;')),
    JSON.stringify(st));
  await page.keyboard.type('续');
  await page.waitForTimeout(600);
  st = await atomState();
  ok('code-enter 提交后同行续打、原子正文保真',
    st.body.includes('续')
      && st.atoms.some((a) => a.includes('let b = 2;') && !a.includes('续')),
    JSON.stringify(st));
  // 多行口径：点原子重开面板，多行粘入草稿保换行，
  // Enter 提交由 atomEdit 单点折空格成单行。
  const atomPt = await page.evaluate(() => {
    const a = document.querySelector('.editor-body span.mn-atom-code');
    if (!a) return null;
    const r = a.getBoundingClientRect();
    return { x: r.x + Math.min(20, r.width / 2), y: r.y + r.height / 2 };
  });
  await page.mouse.click(atomPt.x, atomPt.y);
  await page.waitForTimeout(800);
  st = await atomState();
  ok('code-enter 点原子重开面板（草稿=原子正文）',
    st.panel === 'let b = 2;', JSON.stringify(st));
  await page.keyboard.press('End');
  await page.evaluate(() => document.execCommand('insertText', false, '\nline2'));
  await page.waitForTimeout(500);
  st = await atomState();
  ok('code-enter 面板多行草稿保换行未提交',
    st.panel === 'let b = 2;\nline2'
      && st.atoms.some((a) => a.includes('let b = 2;') && !a.includes('line2')),
    JSON.stringify(st));
  await page.keyboard.press('Enter');
  await page.waitForTimeout(800);
  st = await atomState();
  ok('code-enter Enter 提交多行折空格单行、面板关闭',
    st.panel === null
      && st.atoms.some((a) => a.startsWith('mn-atom-code:') && a.includes('let b = 2; line2')),
    JSON.stringify(st));
}

// ---------- CDP 真组字序列（ime-selftest 口径） ----------
const cdp = await page.context().newCDPSession(page);
const imeCompose = async (text) => {
  await cdp.send('Input.imeSetComposition', { text, selectionStart: text.length, selectionEnd: text.length });
  await page.waitForTimeout(300);
};
const imeCommitText = async (text) => {
  await cdp.send('Input.insertText', { text });
  await page.waitForTimeout(500);
};
// 1) 组字中斜杠点选（不发 compositionend）→ 套用 →
//    真组字上屏 → 回车提交，渲染且打字不丢。
{
  await openMemo('bc-ime-apply');
  await page.click('[data-bid="bc-ime-apply-label"]');
  await page.waitForTimeout(400);
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(600);
  await page.keyboard.type('/');
  await page.waitForSelector('#slash-panel', { timeout: 15000 });
  await page.waitForTimeout(400);
  await imeCompose('ti'); // 组字中，尚未上屏、无 compositionend
  const item = page.locator('#slash-panel [data-act="heading1"]');
  await item.scrollIntoViewIfNeeded().catch(() => {});
  await item.click({ timeout: 10000 });
  await page.waitForTimeout(900);
  let es = await editState();
  ok('组字中斜杠点选套用进 mdsrc（组字未结束不卡死）', !!es, JSON.stringify(es));
  await imeCompose('biaoti');
  await imeCommitText('标题');
  es = await editState();
  ok('套用后真组字上屏落骨架正文位（空格不吞、组字 ti 与上屏标题都不丢）',
    !!es && es.text === '# 标题ti', JSON.stringify(es));
  await page.keyboard.press('Enter');
  await waitRender(es?.bid);
  const hit = await hitOf(es?.bid);
  const esAfter = await editState();
  ok('组字上屏后回车提交转渲染且内容完整',
    esAfter === null && hit?.text === '标题ti', JSON.stringify({ esAfter, hit }));
}
// 2+3) 组字确认回车不误提交（marked text 负对照），
//      上屏后提交回车转渲染。
{
  const bid = await slashPick('bc-ime-confirm', 'heading1');
  await imeCompose('biao');
  await page.keyboard.press('Enter'); // IME 确认候选的回车
  await page.waitForTimeout(700);
  let es = await editState();
  ok('负对照：组字中回车（marked text 在场）不误提交',
    es?.bid === bid, JSON.stringify(es));
  await imeCommitText('标');
  await imeCompose('ti');
  await imeCommitText('题');
  es = await editState();
  ok('组字分段上屏内容完整', es?.text === '# 标题', JSON.stringify(es));
  await page.keyboard.press('Enter'); // 提交回车
  await waitRender(bid);
  const hit = await hitOf(bid);
  const esAfter = await editState();
  ok('上屏后提交回车转渲染（与确认回车分界）',
    esAfter === null && hit?.text === '标题', JSON.stringify({ esAfter, hit }));
}

// 4) Diag 覆盖自检：模拟失败路径（组字中直接点他块
//    失焦）后读 Diag，断言决策链可定位断点环。
{
  const bid = await slashPick('bc-diag-fail', 'heading1');
  await imeCompose('biao');
  await page.click('[data-bid="bc-diag-fail-other"]');
  await waitRender(bid);
  const es = await editState();
  ok('失败路径模拟：组字中点他块仍焦点转移提交（不卡编辑态）',
    es === null, JSON.stringify(es));
  const diag = await page.evaluate(() => {
    try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch { return []; }
  });
  const chain = diag.filter((l) => String(l).includes('md链'));
  L('DIAG-CHAIN-BEGIN');
  for (const l of chain.slice(-25)) L('DIAG', l);
  L('DIAG-CHAIN-END');
  const has = (t) => chain.some((l) => String(l).includes(t));
  ok('Diag L1 含守卫吞键原因', has('组字守卫吞键'));
  ok('Diag 链含 marked text 让 IME 先确认', has('marked text 在场'));
  ok('Diag 链含回车路由判定', has('回车到达') && has('路由判定'));
  ok('Diag 链含提交去向', has('mdDone 发出'));
  ok('Diag 链含 focusout 判定与原因', has('focusout → 判定'));
  ok('Diag 链含组字标志复位', has('组字标志复位'));
  // 组字尾分流锁（fix/web-atomize-2red）：组字中点选套
  // 用须记组字尾在场、落块级骨架不走原子混排。
  ok('Diag 链含组字尾落块级判定', has('组字尾在场') && has('不走原子'));
}

// 5) 单槽移交：编辑态点他块渲染热区 → 他块进编辑、
//    原块回渲染（focusout 不先行提交摘 click 目标）。
{
  await openMemo('bc-slot');
  const clickHit = async (bid) => {
    const box = await page.evaluate((b) => {
      const h = [...document.querySelectorAll('.editor-body .md-hit')]
        .find((e) => (e.dataset.bids || '').split(',').includes(b));
      if (!h) return null;
      h.scrollIntoView({ block: 'center' });
      const r = h.getBoundingClientRect();
      return { x: r.left + Math.min(60, r.width / 2), y: r.top + r.height * 0.3 };
    }, bid);
    await page.waitForTimeout(250);
    if (box) await page.mouse.click(box.x, box.y);
    await page.waitForTimeout(700);
  };
  await clickHit('bc-slot-h');
  let es = await editState();
  ok('单槽前置：点标题热区进编辑', es?.bid === 'bc-slot-h', JSON.stringify(es));
  await clickHit('bc-slot-q');
  es = await editState();
  const hit = await hitOf('bc-slot-h');
  if (!(es?.bid === 'bc-slot-q' && !!hit)) {
    const diag = await page.evaluate(() => {
      try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch { return []; }
    });
    for (const l of diag.slice(-20)) L('DIAG-SLOT', l);
  }
  ok('单槽移交：引用进编辑、标题回渲染', es?.bid === 'bc-slot-q' && !!hit,
    JSON.stringify({ es, hit }));
}
// 6) 斜杠行内项保焦后仍产出包裹（pointerdown 保焦回归面）
{
  await openMemo('bc-inline');
  await page.click('[data-bid="bc-inline-label"]');
  await page.waitForTimeout(400);
  await page.keyboard.press('End');
  await page.keyboard.press('Enter');
  await page.waitForTimeout(600);
  await page.keyboard.type('/');
  await page.waitForSelector('#slash-panel', { timeout: 15000 });
  await page.waitForTimeout(400);
  const item = page.locator('#slash-panel [data-act="bold"]');
  await item.scrollIntoViewIfNeeded().catch(() => {});
  await item.click({ timeout: 10000 });
  await page.waitForTimeout(900);
  const dom = await page.evaluate(() => {
    const s = getSelection();
    const n = s && s.rangeCount ? s.anchorNode : null;
    const el = n && n.nodeType === 1 ? n : n?.parentElement;
    const blk = el?.closest?.('[data-bid]');
    return blk ? { bid: blk.dataset.bid, text: blk.innerText, html: blk.innerHTML } : null;
  });
  if (!(dom && /<(b|strong)[ >]/.test(dom.html))) {
    const diag = await page.evaluate(() => {
      try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch { return []; }
    });
    for (const l of diag.slice(-20)) L('DIAG-INLINE', l);
  }
  // 血统改判（todobold 涂装派生）：斜杠 bold 现行产出
  // 为编辑涂装 <strong>文字</strong>（非字面 **文字**
  // 骨架），尾随 U+200B 为零宽光标锚（caretAnchor，
  // 不入源码真值，md-session 剥除同口径）——断言剥锚
  // 后文本恰「文字」、strong 恰包裹之、** 字面零残留。
  const domText = (dom?.text || '').replace(/\u200b/g, '');
  ok('斜杠 bold 保焦套用产出 <strong>文字</strong>（无 ** 字面）',
    !!dom && domText === '文字' && /<strong>文字<\/strong>/.test(dom.html) && !domText.includes('**'),
    JSON.stringify(dom));
}

await browser.close();
done('ALL PASS', (f) => `PROBE FAILURES: ${f}`);

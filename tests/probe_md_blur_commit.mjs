// 探针（fix_md_enter_blur_commit_20261207）：AL-5 改判
// 焦点转移即提交 + iOS 回车链根治。覆盖：斜杠选
// heading/todo/codeBlock 打字后点下方段/他块 → 原块转
// 渲染态（md-hit 在位、mdsrc 消失）；负对照同块移动
// 光标/开斜杠面板/Shift+Enter 不提交；iOS 事件模拟
// （keydown Unidentified/229 + beforeinput
// insertParagraph，isComposing true/false 两组）断言
// 提交；compositionstart 后不发 compositionend 直接
// 套用 → 回车不卡死；套用后不点击直接派发回车断言
// 焦点在 mdsrc 且提交；list/code 非空回车续项续行负
// 对照保留。风格仿 probe_char_md_transitions：ZIP 夹
// 具导入 → ?open= 打开 → 真实点击/键盘，iOS 事件以
// 合成派发模拟（真机键盘不可达，报告明示未实证项）。
// 用法：node probe_md_blur_commit.mjs [base]
import { chromium } from 'playwright-core';

const base = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.CHROME || (process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell');
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };

const crcTable = (() => { const t = []; for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
function crc32(buf) { let c = 0xFFFFFFFF; for (const b of buf) c = crcTable[(c ^ b) & 0xFF] ^ (c >>> 8); return (c ^ 0xFFFFFFFF) >>> 0; }
function zipStore(files) {
  const enc = new TextEncoder(); const chunks = []; const central = []; let offset = 0;
  for (const f of files) {
    const name = enc.encode(f.name); const data = typeof f.data === 'string' ? enc.encode(f.data) : f.data;
    const crc = crc32(data); const size = data.length;
    const lh = new DataView(new ArrayBuffer(30));
    lh.setUint32(0, 0x04034b50, true); lh.setUint16(4, 20, true); lh.setUint16(6, 0x0800, true);
    lh.setUint32(14, crc, true); lh.setUint32(18, size, true); lh.setUint32(22, size, true); lh.setUint16(26, name.length, true);
    chunks.push(Buffer.from(lh.buffer), Buffer.from(name), Buffer.from(data));
    const ch = new DataView(new ArrayBuffer(46));
    ch.setUint32(0, 0x02014b50, true); ch.setUint16(4, 20, true); ch.setUint16(6, 20, true); ch.setUint16(8, 0x0800, true);
    ch.setUint32(16, crc, true); ch.setUint32(20, size, true); ch.setUint32(24, size, true); ch.setUint16(28, name.length, true); ch.setUint32(42, offset, true);
    central.push(Buffer.from(ch.buffer), Buffer.from(name)); offset += 30 + name.length + size;
  }
  const cdSize = central.reduce((a, c) => a + c.length, 0);
  const end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true);
  end.setUint32(12, cdSize, true); end.setUint32(16, offset, true);
  return Buffer.concat([...chunks, ...central, Buffer.from(end.buffer)]);
}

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

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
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
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
  await page.waitForTimeout(700);
};
const editState = () => page.evaluate(() => {
  const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
  return el ? { bid: el.dataset.bid, text: el.innerText.replace(/ /g, ' ') } : null;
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
// ---------- codeBlock 打字后点下方段 → 提交渲染 ----------
{
  const bid = await slashPick('bc-code', 'codeBlock');
  await page.keyboard.type('let a = 1;');
  await page.waitForTimeout(600);
  await page.click('[data-bid="bc-code-tail"]');
  await waitRender(bid);
  const es = await editState(); const hit = await hitOf(bid);
  ok('codeBlock 点下方段焦点转移提交', es === null && !!hit && hit.text.includes('let a = 1;'),
    JSON.stringify({ es, hit }));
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
  const bid = await slashPick('bc-code-enter', 'codeBlock');
  await page.keyboard.type('let b = 2;');
  await page.waitForTimeout(600);
  await page.keyboard.press('Enter');
  await page.waitForTimeout(700);
  const es = await editState();
  ok('负对照：code 非空行回车续行不提交',
    es?.bid === bid && es.text.includes('let b = 2;\n'), JSON.stringify(es));
  await page.keyboard.press('Enter'); // 空行提交
  await waitRender(bid);
  const hit = await hitOf(bid);
  ok('code 空行回车提交', !!hit && hit.text.includes('let b = 2;'), JSON.stringify(hit));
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
  ok('斜杠 bold 保焦套用产出包裹', !!dom && dom.text === '文字' && /<(b|strong)[ >]/.test(dom.html),
    JSON.stringify(dom));
}

await browser.close();
L(fails === 0 ? 'ALL PASS' : `PROBE FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);

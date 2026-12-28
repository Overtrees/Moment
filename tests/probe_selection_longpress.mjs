// 探针：选区与长按拾起仲裁（fix_web_selection_longpress_
// conflict，用户 2026-12-22 真机报全选/手动拖动选择与长按
// 偶尔冲突）。判据锁行为：非折叠选区与被按单元相交时
// 长按归选区（不拾起、选区不被销毁）；武装窗内成选取消
// 按压；无选区时长按拾起照常（负对照）。
// 用法：node tests/probe_selection_longpress.mjs [baseURL]
import { chromium } from 'playwright-core';
import { makeChecker, sleep } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
const url = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const chk = makeChecker();
const { ok, L } = chk;

async function touch(cdp, type, x, y, id = 1) {
  const pts = type === 'touchEnd' || type === 'touchCancel' ? [] : [{ x, y, id }];
  await cdp.send('Input.dispatchTouchEvent', { type, touchPoints: pts });
}

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true });
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));
// 夹具导入（与 probe_drag_sort 同法）：种子篇为双态预览
// 无 data-bid，纯文本块须走夹具。
await page.goto(url, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 20000 });
await page.waitForSelector('#mn-splash', { state: 'detached', timeout: 20000 }).catch(() => {});
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', new URL('./fixtures/twocol-mix.zip', import.meta.url).pathname);
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.danger:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
await page.click('.editor-fab.left');
await page.waitForSelector('.set-g-general', { timeout: 8000 });
await page.click('.editor-fab.left');
await page.waitForSelector('.glass-search-trigger', { state: 'attached', timeout: 10000 });
await page.waitForTimeout(400);
await page.evaluate(() => {
  const card = [...document.querySelectorAll('.list-item, .img-card')]
    .find((e) => (e.querySelector('.item-title-text, .img-card-title-text')?.textContent || '').trim() === '双栏混排');
  card && card.click();
});
await page.waitForSelector('.editor-body', { timeout: 10000 });
await page.waitForTimeout(1500);
const cdp = await ctx.newCDPSession(page);

// 目标块：tc03 纯文本段。
const target = await page.evaluate(() => {
  const u = document.querySelector('.editor-body [data-bid="tc03"]');
  if (!u) return null;
  u.scrollIntoView({ block: 'center' });
  const r = u.getBoundingClientRect();
  return { x: r.left + r.width / 2, y: r.top + r.height / 2, bid: u.getAttribute('data-bid') };
});
ok('找到目标块', !!target);
if (target) {
  let pt;
  const freshPt = () => page.evaluate((bid) => {
    const u = document.querySelector('[data-bid="' + bid + '"]');
    u.scrollIntoView({ block: 'center' });
    const r = u.getBoundingClientRect();
    return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
  }, target.bid);
  const selState = () => page.evaluate(() => {
    const s = window.getSelection();
    return { collapsed: !s || !s.rangeCount || s.isCollapsed,
      len: s ? s.toString().length : 0,
      lifted: !!document.querySelector('.mn-lifted') };
  });
  const selectHostAll = () => page.evaluate((bid) => {
    const u = document.querySelector('[data-bid="' + bid + '"]');
    const host = u.closest('.run-host') || u.closest('.editor-body') || u;
    const r = document.createRange();
    r.selectNodeContents(host);
    const s = window.getSelection();
    s.removeAllRanges(); s.addRange(r);
    return s.toString().length;
  }, target.bid);
  const selectInUnit = () => page.evaluate((bid) => {
    const u = document.querySelector('[data-bid="' + bid + '"]');
    const w = document.createTreeWalker(u, NodeFilter.SHOW_TEXT);
    let n = w.nextNode();
    while (n && n.textContent.replace(/\u200b/g, '').length < 2) n = w.nextNode();
    if (!n) return 0;
    const r = document.createRange();
    r.setStart(n, 0); r.setEnd(n, Math.min(4, n.textContent.length));
    const s = window.getSelection();
    s.removeAllRanges(); s.addRange(r);
    return s.toString().length;
  }, target.bid);
  const clearSel = () => page.evaluate(() => {
    const s = window.getSelection();
    if (s) s.removeAllRanges();
    const a = document.activeElement;
    if (a && a.blur) a.blur();
  });

  // A：全选后长按后段块 → 不拾起、选区存活。
  const allLen = await selectHostAll();
  ok('A 前置：全选成选', allLen > 0, `len=${allLen}`);
  pt = await freshPt();
  await touch(cdp, 'touchStart', pt.x, pt.y);
  await sleep(750);
  const a = await selState();
  await touch(cdp, 'touchEnd', pt.x, pt.y);
  await page.waitForTimeout(300);
  ok('A 全选后长按不拾起', !a.lifted);
  ok('A 长按期间选区未被销毁', !a.collapsed && a.len > 0, `len=${a.len}`);

  // B：拖选成选（块内选区）后长按同块 → 不拾起。
  await clearSel();
  const bLen = await selectInUnit();
  ok('B 前置：块内成选', bLen > 0, `len=${bLen}`);
  pt = await freshPt();
  await touch(cdp, 'touchStart', pt.x, pt.y);
  await sleep(750);
  const b = await selState();
  await touch(cdp, 'touchEnd', pt.x, pt.y);
  await page.waitForTimeout(300);
  ok('B 成选后长按不拾起', !b.lifted, `selLen=${b.len} collapsed=${b.collapsed}`);
  if (b.lifted) L('B diag tail:', (await page.evaluate(() => localStorage.getItem('moment_diag_v1') || '')).slice(-1000));

  // C：武装窗内成选（按下 200ms 后选区形成）→ 取消按压，
  // 过 480ms 到期不拾起。
  await clearSel();
  await page.waitForTimeout(200);
  pt = await freshPt();
  await touch(cdp, 'touchStart', pt.x, pt.y);
  await sleep(200);
  await selectInUnit();
  await sleep(600);
  const c = await selState();
  await touch(cdp, 'touchEnd', pt.x, pt.y);
  await page.waitForTimeout(300);
  ok('C 武装窗内成选不拾起', !c.lifted);

  // D：文本族无选区长按恒不拾起（拾起全删）。
  await clearSel();
  await page.waitForTimeout(200);
  pt = await freshPt();
  await touch(cdp, 'touchStart', pt.x, pt.y);
  await sleep(800);
  const d = await selState();
  await touch(cdp, 'touchEnd', pt.x, pt.y);
  await page.waitForTimeout(500);
  ok('D 文本族无选区长按不拾起', !d.lifted);

  // D2（负对照）：卡块无选区长按 → 照常拾起。
  await clearSel();
  const cardPt = await page.evaluate(() => {
    const u = document.querySelector('[data-wrapbid="tc01"]');
    u.scrollIntoView({ block: 'center' });
    const r = u.getBoundingClientRect();
    return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
  });
  await touch(cdp, 'touchStart', cardPt.x, cardPt.y);
  await sleep(800);
  const d2 = await selState();
  await touch(cdp, 'touchCancel', cardPt.x, cardPt.y);
  await page.waitForTimeout(500);
  ok('D2 卡块无选区长按照常拾起', d2.lifted);

  // E：快速连选——成选→收拢→再成选后长按仍不拾起。
  await selectInUnit();
  await clearSel();
  await selectHostAll();
  pt = await freshPt();
  await touch(cdp, 'touchStart', pt.x, pt.y);
  await sleep(750);
  const e = await selState();
  await touch(cdp, 'touchEnd', pt.x, pt.y);
  await page.waitForTimeout(300);
  ok('E 快速连选后长按不拾起', !e.lifted);

  let diag = '';
  for (let i = 0; i < 16; i++) {
    diag = await page.evaluate(() => localStorage.getItem('moment_diag_v1') || '');
    if (diag.includes('drag veto: text-family')) break;
    await sleep(250);
  }
  ok('Diag 含文本族否决行 drag veto: text-family', diag.includes('drag veto: text-family'));
}
await ctx.close();
await browser.close();
L(chk.fails === 0 ? 'SELECTION-LONGPRESS ALL PASS' : `SELECTION-LONGPRESS ${chk.fails} FAILURES`);
process.exit(chk.fails === 0 ? 0 : 1);

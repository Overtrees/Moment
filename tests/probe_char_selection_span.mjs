// 特征探针（Phase 0 线 B）：选区跨段——跨块选/复制/剪切/删。
// 既有覆盖：probe_run_host 锁原生跨段选区 replaceRange 与
// 跨段删除落模型、probe_bridge_input B-8 锁跨段粘贴、
// probe_slash_anchor K5 锁跨卡删除原子存活、
// 除的用户路径。本探针补此四面，不重复 replaceRange 断言。
// 用法：node probe_char_selection_span.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';

const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;



const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const PNG = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAYAAACp8Z5+AAAAGklEQVR42mP8z8BQz0BEwMDAwMDEwMDAAAAASUVORK5CYII=', 'base64');
const memoOf = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('sel-copy', '跨段复制篇', [
    para('sc-p1', '甲段文字内容'), para('sc-p2', '乙段文字内容'), para('sc-p3', '丙段文字内容'),
    { id: 'sc-card', type: 'imgTextCard', attrs: { fileId: 'imgA' }, children: [{ text: '卡片说明' }] },
    para('sc-p4', '丁段文字内容'), para('sc-tail', ''),
  ]),
  memoOf('sel-md', '跨渲染块篇', [
    para('sm-p1', '前段文字'), para('sm-h', '# 标题段文字'), para('sm-p2', '后段文字'), para('sm-tail', ''),
  ]),
  memoOf('sel-del', '跨段删除篇', [
    para('sd-p1', '甲段文字内容'), para('sd-p2', '乙段文字内容'), para('sd-p3', '丙段文字内容'), para('sd-tail', ''),
  ]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: { imgA: { name: 'a.png', type: 'image/png' } } }) },
  { name: 'attachments/imgA', data: PNG },
]);

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.grantPermissions(['clipboard-read', 'clipboard-write'], { origin: new URL(base).origin });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 'char_selection_span.zip', mimeType: 'application/zip', buffer: fixtureZip });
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
const selInfo = () => page.evaluate(() => {
  const s = getSelection();
  if (!s || !s.rangeCount) return null;
  const bidOf = (n) => {
    const el = n && n.nodeType === 1 ? n : n?.parentElement;
    return el?.closest?.('[data-bid]')?.dataset.bid || null;
  };
  return { text: s.toString(), aBid: bidOf(s.anchorNode), fBid: bidOf(s.focusNode), collapsed: s.isCollapsed };
});
// 文本游走口径建选区（同 probe_md_bistate selectAcross）。
const selectAcross = (aBid, aOff, fBid, fOff) => page.evaluate(([aBid, aOff, fBid, fOff]) => {
  const pos = (bid, off) => {
    const el = document.querySelector(`[data-bid="${bid}"]`)
      || [...document.querySelectorAll('.md-hit')].find((e) => (e.dataset.bids || '').split(',').includes(bid));
    const w = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    let n = null; let acc = 0; let last = null;
    while ((n = w.nextNode())) {
      last = n;
      if (acc + n.textContent.length >= off) return [n, off - acc];
      acc += n.textContent.length;
    }
    return [last, last ? last.textContent.length : 0];
  };
  const host = document.querySelector(`[data-bid="${aBid}"]`)?.closest('[contenteditable="true"]');
  if (host) host.focus();
  const [an, ao] = pos(aBid, aOff);
  const [fn, fo] = pos(fBid, fOff);
  const r = document.createRange();
  r.setStart(an, ao);
  r.setEnd(fn, fo);
  const s = getSelection();
  s.removeAllRanges();
  s.addRange(r);
}, [aBid, aOff, fBid, fOff]);
const clipText = () => page.evaluate(async () => {
  try { return await navigator.clipboard.readText(); } catch (e) { return 'ERR:' + e.name; }
});
const blockText = (bid) => page.evaluate((b) =>
  document.querySelector(`[data-bid="${b}"]`)?.textContent ?? null, bid);

// ---------- 真实拖拽跨段选区端点 ----------
await openMemo('sel-copy');
{
  const pts = await page.evaluate(() => {
    const a = document.querySelector('[data-bid="sc-p1"]').getBoundingClientRect();
    const b = document.querySelector('[data-bid="sc-p2"]').getBoundingClientRect();
    return { x1: a.left + 40, y1: a.top + a.height / 2, x2: b.left + 90, y2: b.top + b.height / 2 };
  });
  await page.mouse.move(pts.x1, pts.y1);
  await page.mouse.down();
  await page.mouse.move((pts.x1 + pts.x2) / 2, (pts.y1 + pts.y2) / 2, { steps: 6 });
  await page.mouse.move(pts.x2, pts.y2, { steps: 6 });
  await page.mouse.up();
  await page.waitForTimeout(600);
  const sel = await selInfo();
  ok('真实拖拽跨段选区：端点分属两段且选文跨段',
    !!sel && !sel.collapsed && sel.aBid === 'sc-p1' && sel.fBid === 'sc-p2' && sel.text.includes('\n'),
    JSON.stringify(sel));
}

// ---------- 跨三段复制：剪贴板拼接形态 ----------
await selectAcross('sc-p1', 2, 'sc-p3', 2);
await page.waitForTimeout(400);
await page.keyboard.press('Control+c');
await page.waitForTimeout(700);
{
  const clip = await clipText();
  ok('跨三段复制：剪贴板为段间换行拼接的选文',
    clip === '文字内容\n乙段文字内容\n丙段', JSON.stringify(clip));
  const sel = await selInfo();
  ok('复制后选区不塌（负对照）', !!sel && !sel.collapsed, JSON.stringify(sel));
}

// ---------- 跨卡复制：卡存活、正文段在位 ----------
await selectAcross('sc-p3', 2, 'sc-p4', 2);
await page.waitForTimeout(400);
await page.keyboard.press('Control+c');
await page.waitForTimeout(700);
{
  const clip = await clipText();
  const cardAlive = await page.evaluate(() => !!document.querySelector('[data-wrapbid="sc-card"]'));
  ok('跨卡复制：剪贴板含卡两侧正文且卡块存活',
    clip.includes('文字内容') && clip.includes('丁段') && cardAlive,
    JSON.stringify({ clip, cardAlive }));
}

// ---------- 跨 MD 渲染块选区复制 ----------
// 改判血统（fix_selection_serialization_20261208）：旧断言
// 锁原生 Selection.toString() 含标题渲染文——实证该序列化
// 跨 contenteditable 宿主剪预览块（只剩锚宿主段）且产品内
// 无消费方，用户可达的序列化面只有复制（keydown/copy 事件）
// 与已成形选区拖放（dragstart 数据）两路。断言不弱化：改锁
// 两路全量 + 真实拖拽形成跨预览选区后复制全量。
await openMemo('sel-md');
await selectAcross('sm-p1', 2, 'sm-p2', 2);
await page.waitForTimeout(400);
await page.evaluate(() => navigator.clipboard.writeText('SENTINEL'));
await page.evaluate(() => document.execCommand('copy'));
await page.waitForTimeout(400);
{
  // 改判血统（infra 批 2026-12-08）：旧断言锁原生
  // Selection.toString() 含标题——实证跨 contenteditable
  // 宿主时 Chromium 序列化只取锚宿主段（CSS user-select
  // 覆盖对照仍剪，非产品可改面）；用户复制路已由 spanText
  // 接管。改锁行为：端点跨预览块 + range 与预览相交 +
  // 剪贴板逐字（下条由 includes 收紧为全等，不弱化）。
  const sel = await selInfo();
  const intersects = await page.evaluate(() => {
    const s = getSelection();
    const hit = document.querySelector('.md-hit[data-bids="sm-h"]');
    return !!(s && s.rangeCount && hit && s.getRangeAt(0).intersectsNode(hit));
  });
  ok('跨渲染块选区：端点跨预览块且 range 与预览相交',
    !!sel && !sel.collapsed && sel.aBid === 'sm-p1' && sel.fBid === 'sm-p2' && intersects,
    JSON.stringify({ sel, intersects }));
  const clip = await clipText();
  ok('跨渲染块复制（copy 事件路）：剪贴板含前段/标题/后段选文',
    clip === '文字\n标题段文字\n后段', JSON.stringify(clip));
}
await page.evaluate(() => navigator.clipboard.writeText('SENTINEL'));
await page.keyboard.press('Control+c');
await page.waitForTimeout(700);
{
  const clip = await clipText();
  ok('跨渲染块复制：剪贴板逐字含前段/标题/后段选文',
    clip === '文字\n标题段文字\n后段',
    JSON.stringify(clip));
  ok('跨渲染块复制（Ctrl+C 路）：剪贴板含前段/标题/后段选文',
    clip === '文字\n标题段文字\n后段', JSON.stringify(clip));
}
// 真实鼠标拖拽前段 → 预览块内释放：选区跨预览形成、复制全量
{
  const pts = await page.evaluate(() => {
    const a = document.querySelector('[data-bid="sm-p1"]').getBoundingClientRect();
    const b = document.querySelector('.md-hit').getBoundingClientRect();
    return { x1: a.left + 30, y1: a.top + a.height / 2, x2: b.left + 60, y2: b.top + b.height / 2 };
  });
  await page.mouse.move(pts.x1, pts.y1);
  await page.mouse.down();
  await page.mouse.move((pts.x1 + pts.x2) / 2, (pts.y1 + pts.y2) / 2, { steps: 6 });
  await page.mouse.move(pts.x2, pts.y2, { steps: 6 });
  await page.mouse.up();
  await page.waitForTimeout(500);
  const sel = await selInfo();
  await page.evaluate(() => navigator.clipboard.writeText('SENTINEL'));
  await page.keyboard.press('Control+c');
  await page.waitForTimeout(700);
  const clip = await clipText();
  ok('真实拖拽跨预览块选区：端点分属前后段且复制含标题渲染文',
    !!sel && !sel.collapsed && sel.aBid === 'sm-p1' && sel.fBid === 'sm-p2'
      && clip.includes('标题段文字'),
    JSON.stringify({ sel, clip }));
}
// 已成形跨预览选区拖放：dragstart 数据 plain + html 全量
await openMemo('sel-md');
await page.evaluate(() => {
  window.__dragData = null;
  // bubble 相读数：产品 dragstart 守卫臂在 root bubble 相覆写，
  // capture 相读到的是浏览器填充的剪损原值、非落点终态数据。
  document.addEventListener('dragstart', (e) => {
    window.__dragData = {
      text: e.dataTransfer.getData('text/plain'),
      html: e.dataTransfer.getData('text/html'),
    };
  });
});
await selectAcross('sm-p1', 0, 'sm-p2', 4);
await page.waitForTimeout(400);
{
  const pts = await page.evaluate(() => {
    const a = document.querySelector('[data-bid="sm-p1"]').getBoundingClientRect();
    return { x: a.left + 20, y: a.top + a.height / 2 };
  });
  await page.mouse.move(pts.x, pts.y);
  await page.mouse.down();
  await page.mouse.move(pts.x + 60, pts.y + 40, { steps: 8 });
  await page.mouse.move(pts.x + 120, pts.y + 90, { steps: 8 });
  await page.mouse.up();
  await page.waitForTimeout(500);
  const d = await page.evaluate(() => window.__dragData);
  ok('跨预览块选区拖放：dragstart 数据含标题渲染文（plain+html）',
    !!d && d.text === '前段文字\n标题段文字\n后段文字' && d.html.includes('标题段文字'),
    JSON.stringify(d));
}

// ---------- 键盘退格跨段删除（用户路径） ----------
await openMemo('sel-del');
await selectAcross('sd-p1', 2, 'sd-p2', 2);
await page.waitForTimeout(400);
await page.keyboard.press('Backspace');
await page.waitForTimeout(900);
{
  const p1 = await blockText('sd-p1');
  const p2 = await blockText('sd-p2');
  const p3 = await blockText('sd-p3');
  ok('退格跨段删除：首尾合并成一段、次段消失、第三段不丢',
    p1 === '甲段文字内容' && p2 === null && p3 === '丙段文字内容',
    JSON.stringify({ p1, p2, p3 }));
}

// ---------- 跨段剪切：剪贴板 + 内容移除 ----------
await selectAcross('sd-p1', 2, 'sd-p3', 2);
await page.waitForTimeout(400);
await page.keyboard.press('Control+x');
await page.waitForTimeout(900);
{
  const clip = await clipText();
  const p1 = await blockText('sd-p1');
  const p3 = await blockText('sd-p3');
  ok('跨段剪切：剪贴板得选文且正文合并移除',
    clip === '文字内容\n丙段' && p1 === '甲段文字内容' && p3 === null,
    JSON.stringify({ clip, p1, p3 }));
}

await browser.close();
L(chk.fails === 0 ? 'ALL PASS' : `PROBE FAILURES: ${chk.fails}`);
process.exit(chk.fails === 0 ? 0 : 1);

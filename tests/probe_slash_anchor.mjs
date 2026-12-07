// 探针（斜杠定位批 + 键盘删块收口批）：
// 第一部分 斜杠面板锚定——长文档上/中/下三处 + 下半部带 +
// 双栏两栏唤出，断言面板贴调用光标（下置间距 10）、翻转带内
// 不溢出视口、窗滚/栏滚跟随重锚；链接表单继承锚点。
// 第二部分 键盘删块不变量 K1-K7；K5 选区作用域按游程口径
// （主线裁定 D-3 / Web S4 W 登记：Ctrl+A 与拖选归浏览器原
// 生、作用域 = 焦点所在文本游程，原子块隔开的段落互不跨
// 越；旧「Ctrl+A 全文选区 + 原子存活」期望为虚拟选区引擎
// 时代口径，2026-12-07 known-red 定因后改判，血统见 K5 各
// 段注与 docs/reports/impl_web_editor_text_run_s4_20261205.md）。
// 用法：node probe_slash_anchor.mjs [base]
import { chromium } from 'playwright-core';
import { exe } from './lib/launch.mjs';
const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const near = (a, b, tol) => Math.abs(a - b) <= tol;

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

const ts = new Date().toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memo = (id, title, doc) => ({ id, title, pinned: false, createdAt: ts, updatedAt: ts, doc });
const longDoc = [];
for (let i = 1; i <= 60; i++) longDoc.push(para('sa-' + i, '第' + i + '段 量测文本 abcdefghij'));
const img = (id) => ({ id, type: 'image', attrs: { fileId: '' }, children: [] });
const gal = (id) => ({ id, type: 'gallery', attrs: { items: [] }, children: [] });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    memo('sa-long', '斜杠锚点探针', longDoc),
    memo('kb-merge', '键盘合并基线', [para('km-1', 'foo'), para('km-2', 'bar')]),
    memo('kb-k1', '键盘K1选中删', [para('k1-1', 'aaaa'), img('k1-img'), para('k1-2', 'bbbb')]),
    memo('kb-k2', '键盘K2块首邻卡', [para('k2-1', 'aaaa'), img('k2-img'), para('k2-2', 'bbbb')]),
    memo('kb-k3', '键盘K3空段邻卡', [para('k3-1', 'aaaa'), gal('k3-gal'), para('k3-2', '')]),
    memo('kb-k4', '键盘K4音乐胶囊', [para('k4-1', 'dddd'), { id: 'k4-mus', type: 'musicCard', status: 'input', children: [{ text: '' }] }, para('k4-2', 'eeee')]),
    memo('kb-k5a', '键盘K5跨块选区', [para('k5-1', 'aaaa'), img('k5-img'), para('k5-2', 'bbbb')]),
    memo('kb-k5b', '键盘K5全选', [para('k5b-1', 'aaaa'), img('k5b-img'), para('k5b-2', 'bbbb'), gal('k5b-gal'), para('k5b-3', 'cccc')]),
    memo('kb-k5c', '键盘K5头原子', [img('k5c-img'), para('k5c-1', 'aaaa'), para('k5c-2', 'bbbb')]),
    memo('kb-k5d', '键盘K5尾原子', [para('k5d-1', 'aaaa'), para('k5d-2', 'bbbb'), img('k5d-img')]),
    memo('kb-k5e', '键盘K5首尾原子', [img('k5e-img1'), para('k5e-1', 'aaaa'), para('k5e-2', 'bbbb'), img('k5e-img2')]),
    memo('kb-k5f', '键盘K5尾视频', [para('k5f-1', 'aaaa'), para('k5f-2', 'bbbb'), { id: 'k5f-vid', type: 'video', attrs: { fileId: '' }, children: [] }]),
    memo('kb-k7', '键盘K7MD源段', [para('k7-1', '前文'), para('k7-2', '## 标题行')]),
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

async function importFixture(page) {
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'slash_anchor.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
}
async function openMemo(page, id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  // 就绪门（2026-12-06 普查补全，定因见
  // docs/reports/probe_drift_rootfix_20261206.md）：原固定
  // 800ms 落在 #mn-splash 覆盖窗内时，openSlashAt 的裸
  // mouse.click 被覆盖层吞、后续键入 '/' 落空（与 D-1
  await page.waitForFunction(
    () => {
      const r = document.querySelector('#editor-root');
      return !document.getElementById('mn-splash') && (!r || r.getAnimations().length === 0);
    },
    null,
    { timeout: 15000, polling: 100 }
  ).catch(() => {});
}
const readDoc = (page, title) => page.evaluate(async (t) => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
  // 组装读（IDB 分条合流适配，只换读取通道、断言不变）
  const raw = await (async () => {
    const getKv = (k) => new Promise((res) => { const rq = db.transaction('kv', 'readonly').objectStore('kv').get(k); rq.onsuccess = () => res(rq.result); rq.onerror = () => res(undefined); });
    const legacy = await getKv('memos_json');
    if (legacy !== undefined) return legacy;
    const meta = await getKv('backup_meta');
    if (!meta) return undefined;
    const order = JSON.parse((await getKv('memos_order')) || '[]');
    const [vals, ks] = await Promise.all([
      new Promise((res) => { const rq = db.transaction('memos', 'readonly').objectStore('memos').getAll(); rq.onsuccess = () => res(rq.result || []); rq.onerror = () => res([]); }),
      new Promise((res) => { const rq = db.transaction('memos', 'readonly').objectStore('memos').getAllKeys(); rq.onsuccess = () => res(rq.result || []); rq.onerror = () => res([]); }),
    ]);
    const byId = new Map(ks.map((k, i) => [String(k), vals[i]]));
    const root = JSON.parse(meta);
    root.memos = order.map((id) => byId.get(String(id))).filter((v) => v !== undefined).map((v) => JSON.parse(v));
    return JSON.stringify(root);
  })();
  const data = JSON.parse(raw);
  const memos = Array.isArray(data) ? data : data.memos;
  const m = (memos || []).find((x) => x.title === t);
  if (!m) return null;
  const textOf = (n) => (n.children || []).map((c) => c.text || '').join('');
  return m.doc.map((b) => ({ type: b.type, text: textOf(b) }));
}, title);
async function setCaret(page, bid, off) {
  return page.evaluate(([b, off]) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    if (!el) return false;
    el.focus();
    const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    let n = walker.nextNode(); let acc = 0;
    while (n) { const len = n.textContent.length; if (acc + len >= off) {
      const r = document.createRange(); r.setStart(n, off - acc); r.collapse(true);
      const s = window.getSelection(); s.removeAllRanges(); s.addRange(r); return true;
    } acc += len; n = walker.nextNode(); }
    const r = document.createRange(); r.selectNodeContents(el); r.collapse(false);
    const s = window.getSelection(); s.removeAllRanges(); s.addRange(r); return true;
  }, [bid, off]);
}
async function caretBlockIdx(page) {
  return page.evaluate(() => {
    const els = [...document.querySelectorAll('.editor-body [data-bid]')];
    const s = window.getSelection(); if (!s.rangeCount) return -1;
    const node = s.getRangeAt(0).startContainer;
    const el = node.nodeType === 1 ? node.closest('[data-bid]') : node.parentElement.closest('[data-bid]');
    return els.indexOf(el);
  });
}
const selBid = (page) => page.evaluate(() => {
  const w = document.querySelector('.blk-wrap.sel');
  return w ? (w.getAttribute('data-wrapbid') || '') : null;
});
// 落盘轮询（2026-12-07 known-red 批）：固定等待在并行构建
// 高负载下与保存节拍竞态（K6 合并/K5 删除曾假红），改轮询
// 到期望形态或超时——超时返回最后实读，断言照常判红并留
// 证据，不放宽判据、只等落定。
async function waitDoc(page, title, pred, timeoutMs = 12000) {
  const t0 = Date.now();
  let d = await readDoc(page, title);
  while (!pred(d) && Date.now() - t0 < timeoutMs) {
    await page.waitForTimeout(250);
    d = await readDoc(page, title);
  }
  return d;
}
const docEq = (want) => (d) => !!d && JSON.stringify(d) === JSON.stringify(want);
const selText = (page) => page.evaluate(() => window.getSelection()?.toString() ?? null);
async function waitSelText(page, want, timeoutMs = 8000) {
  await page.waitForFunction(
    (w) => window.getSelection()?.toString() === w,
    want,
    { timeout: timeoutMs, polling: 100 }
  ).catch(() => {});
  return selText(page);
}

// ---------- 第一部分：斜杠锚定（393×852） ----------
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await importFixture(page);
await openMemo(page, 'sa-long');

async function placeBlock(bid, targetY) {
  await page.evaluate(([b, ty]) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    let sc = null; let n = el.parentElement;
    while (n && n !== document.body) {
      const s = getComputedStyle(n);
      if ((s.overflowY === 'auto' || s.overflowY === 'scroll') && n.scrollHeight > n.clientHeight + 4) { sc = n; break; }
      n = n.parentElement;
    }
    const r0 = el.getBoundingClientRect();
    if (sc) sc.scrollTop += (r0.top - ty); else window.scrollBy(0, r0.top - ty);
  }, [bid, targetY]);
  await page.waitForTimeout(150);
}
async function slashMeasure() {
  return page.evaluate(() => {
    const panel = document.getElementById('slash-panel');
    const sel = window.getSelection();
    let caret = null;
    if (sel && sel.rangeCount) {
      const rg = sel.getRangeAt(0);
      const rects = rg.getClientRects();
      const cr = rects.length ? rects[0] : rg.getBoundingClientRect();
      caret = { top: cr.top, bottom: cr.bottom, left: cr.left };
    }
    const pr = panel ? panel.getBoundingClientRect() : null;
    return { caret, panel: pr ? { top: pr.top, bottom: pr.bottom, left: pr.left, height: pr.height } : null, vh: window.innerHeight, vw: window.innerWidth };
  });
}
async function openSlashAt(bid, targetY) {
  await placeBlock(bid, targetY);
  const pt = await page.evaluate((b) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    const r = el.getBoundingClientRect();
    return { x: r.x + 30, y: r.y + r.height / 2 };
  }, bid);
  await page.mouse.click(pt.x, pt.y);
  await page.waitForTimeout(200);
  await page.keyboard.type('/');
  await page.waitForTimeout(600);
  return slashMeasure();
}
async function closeSlash() { await page.keyboard.press('Escape'); await page.waitForTimeout(250); }

let m = await openSlashAt('sa-2', 150);
ok('S1 顶部块面板贴光标下方 10px', !!m.panel && near(m.panel.top - m.caret.bottom, 10, 2), JSON.stringify(m));
ok('S1 面板完整在视口内', !!m.panel && m.panel.top >= 0 && m.panel.bottom <= m.vh - 14, JSON.stringify(m.panel));
await closeSlash();
m = await openSlashAt('sa-30', 420);
ok('S2 中部块面板贴光标下方 10px', !!m.panel && near(m.panel.top - m.caret.bottom, 10, 2), JSON.stringify(m));
ok('S2 面板完整在视口内', !!m.panel && m.panel.bottom <= m.vh - 14, JSON.stringify(m.panel));
await closeSlash();
m = await openSlashAt('sa-45', 545);
ok('S3 下半部带面板仍贴光标下方 10px', !!m.panel && near(m.panel.top - m.caret.bottom, 10, 2), JSON.stringify(m));
ok('S3 下半部带面板不溢出视口底（动态高上限）', !!m.panel && m.panel.bottom <= m.vh - 14, 'bottom=' + (m.panel && m.panel.bottom) + ' vh=' + m.vh);
await closeSlash();
m = await openSlashAt('sa-59', 780);
ok('S4 底部块面板上翻（顶在光标上方且 ≥76 钳制）', !!m.panel && m.panel.top < m.caret.top && m.panel.top >= 74, JSON.stringify(m));
ok('S4 翻转面板完整在视口内', !!m.panel && m.panel.top >= 0 && m.panel.bottom <= m.vh - 14, JSON.stringify(m.panel));
ok('S4 翻转面板底与光标行间距在原版带内（-10..52）', !!m.panel && (m.panel.bottom - m.caret.top) >= -12 && (m.panel.bottom - m.caret.top) <= 54, 'diff=' + (m.panel && (m.panel.bottom - m.caret.top)));
await closeSlash();
// S5 窗滚跟随
m = await openSlashAt('sa-30', 420);
await page.evaluate(() => window.scrollBy(0, 240));
await page.waitForTimeout(600);
{ const m2 = await slashMeasure();
  ok('S5 窗口滚动后面板跟随重锚（间距仍 10）', !!m2.panel && near(m2.panel.top - m2.caret.bottom, 10, 3), JSON.stringify(m2)); }
await closeSlash();
// S6 链接表单锚点保持：过滤出链接行后真实点击，表单须留在
// 菜单原锚点（原版实测：S8 回顶滚动后面板位置不变），且完整
// 落在视口内——选区离开调用块时重锚不得改写锚点。
m = await openSlashAt('sa-30', 420);
{ const topBefore = m.panel ? m.panel.top : -1;
  await page.keyboard.type('链接');
  await page.waitForTimeout(500);
  const rowPt = await page.evaluate(() => {
    const rows = [...document.querySelectorAll('.slash-row')];
    const link = rows.find((r) => r.dataset.act === 'link');
    if (!link) return null;
    const r = link.getBoundingClientRect();
    return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
  });
  if (rowPt) await page.mouse.click(rowPt.x, rowPt.y);
  await page.waitForTimeout(900);
  const m3 = await slashMeasure();
  const hasForm = await page.evaluate(() => !!document.querySelector('.slash-link-form'));
  ok('S6 链接表单出现', hasForm, 'rowPt=' + JSON.stringify(rowPt));
  ok('S6 表单锚点保持在菜单原位（回顶滚动不改写锚点）', !!m3.panel && near(m3.panel.top, topBefore, 2), 'before=' + topBefore + ' after=' + JSON.stringify(m3.panel));
  ok('S6 表单完整在视口内', !!m3.panel && m3.panel.top >= 0 && m3.panel.bottom <= m3.vh - 14, JSON.stringify(m3.panel)); }
await closeSlash();
await ctx.close();

// ---------- 第一部分：双栏（1440×900 独立滚动） ----------
const ctx2 = await browser.newContext({ viewport: { width: 1440, height: 900 } });
await ctx2.addInitScript(() => { try { localStorage.setItem('sj_editor_independent_scroll', '1'); } catch (e) {} });
await ctx2.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page2 = await ctx2.newPage();
page2.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await importFixture(page2);
await openMemo(page2, 'sa-long');
async function openSlashAt2(bid, targetY) {
  await page2.evaluate(([b, ty]) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    let sc = null; let n = el.parentElement;
    while (n && n !== document.body) {
      const s = getComputedStyle(n);
      if ((s.overflowY === 'auto' || s.overflowY === 'scroll') && n.scrollHeight > n.clientHeight + 4) { sc = n; break; }
      n = n.parentElement;
    }
    const r0 = el.getBoundingClientRect();
    if (sc) sc.scrollTop += (r0.top - ty); else window.scrollBy(0, r0.top - ty);
  }, [bid, targetY]);
  await page2.waitForTimeout(150);
  const pt = await page2.evaluate((b) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    const r = el.getBoundingClientRect();
    return { x: r.x + 30, y: r.y + r.height / 2 };
  }, bid);
  await page2.mouse.click(pt.x, pt.y);
  await page2.waitForTimeout(200);
  await page2.keyboard.type('/');
  await page2.waitForTimeout(600);
  return page2.evaluate(() => {
    const panel = document.getElementById('slash-panel');
    const sel = window.getSelection();
    let caret = null;
    if (sel && sel.rangeCount) {
      const rg = sel.getRangeAt(0);
      const rects = rg.getClientRects();
      const cr = rects.length ? rects[0] : rg.getBoundingClientRect();
      caret = { top: cr.top, bottom: cr.bottom, left: cr.left };
    }
    const pr = panel ? panel.getBoundingClientRect() : null;
    return { caret, panel: pr ? { top: pr.top, bottom: pr.bottom, left: pr.left } : null, vh: window.innerHeight, vw: window.innerWidth };
  });
}
{ const picks = await page2.evaluate(() => {
    const els = [...document.querySelectorAll('.editor-body [data-bid]')];
    const fr = els[0].getBoundingClientRect();
    const right = els.find((e) => Math.abs(e.getBoundingClientRect().x - fr.x) > 200);
    return { left: els[0].dataset.bid, right: right ? right.dataset.bid : null };
  });
  ok('S7/S8 双栏成形（左右栏块可定位）', !!picks.right, JSON.stringify(picks));
  if (picks.right) {
    let mm = await openSlashAt2(picks.left, 300);
    ok('S7 左栏块面板贴光标下方 10px 且在视口内', !!mm.panel && near(mm.panel.top - mm.caret.bottom, 10, 2) && mm.panel.bottom <= mm.vh - 14, JSON.stringify(mm));
    await page2.keyboard.press('Escape'); await page2.waitForTimeout(250);
    mm = await openSlashAt2(picks.right, 300);
    ok('S8 右栏块面板锚右栏（left 随光标）且贴下方 10px', !!mm.panel && near(mm.panel.top - mm.caret.bottom, 10, 2) && mm.panel.left > mm.vw / 2, JSON.stringify(mm));
    // S9 栏滚跟随：滚动右栏容器 200
    await page2.evaluate(() => {
      const sel = window.getSelection(); const node = sel.getRangeAt(0).startContainer;
      const el = node.nodeType === 1 ? node.closest('[data-bid]') : node.parentElement.closest('[data-bid]');
      let n = el.parentElement;
      while (n && n !== document.body) { const s = getComputedStyle(n); if ((s.overflowY === 'auto' || s.overflowY === 'scroll') && n.scrollHeight > n.clientHeight + 4) { n.scrollTop += 200; return; } n = n.parentElement; }
    });
    await page2.waitForTimeout(700);
    const mm2 = await page2.evaluate(() => {
      const panel = document.getElementById('slash-panel');
      const sel = window.getSelection();
      const rg = sel.getRangeAt(0);
      const rects = rg.getClientRects();
      const cr = rects.length ? rects[0] : rg.getBoundingClientRect();
      const pr = panel ? panel.getBoundingClientRect() : null;
      return { caret: { bottom: cr.bottom }, panel: pr ? { top: pr.top } : null };
    });
    ok('S9 栏内滚动后面板跟随重锚（间距仍 10）', !!mm2.panel && near(mm2.panel.top - mm2.caret.bottom, 10, 3), JSON.stringify(mm2));
    await page2.keyboard.press('Escape');
  }
}
await ctx2.close();

// ---------- 第二部分：键盘删块不变量（393×852） ----------
const ctx3 = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx3.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const p3 = await ctx3.newPage();
p3.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
await importFixture(p3);

// K6 文本合并基线
await openMemo(p3, 'kb-merge');
await setCaret(p3, 'km-2', 0);
await p3.keyboard.press('Backspace');
{ const d = await waitDoc(p3, '键盘合并基线', docEq([{ type: 'paragraph', text: 'foobar' }]));
  ok('K6 文本块首退格与前块合并（基线）', !!d && d.length === 1 && d[0].text === 'foobar', JSON.stringify(d));
  const bi = await caretBlockIdx(p3);
  ok('K6 合并后光标在存活块', bi === 0, 'bi=' + bi); }

// K1 选中卡 + BS/Del 不删
await openMemo(p3, 'kb-k1');
{ const pt = await p3.evaluate(() => {
    const el = document.querySelector('[data-bid="k1-img"]') || document.querySelector('[data-wrapbid="k1-img"]');
    const t = el.closest('.blk-wrap') || el;
    const r = t.getBoundingClientRect();
    return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
  });
  await p3.mouse.click(pt.x, pt.y);
  await p3.waitForTimeout(400);
  const sb = await selBid(p3);
  ok('K1 点选图片块进入选中态', sb === 'k1-img', 'sel=' + sb);
  await p3.keyboard.press('Backspace');
  await p3.waitForTimeout(500);
  let d = await readDoc(p3, '键盘K1选中删');
  ok('K1 选中卡 Backspace 不删块（落盘不变）', !!d && d.map((b) => b.type).join(',') === 'paragraph,image,paragraph' && d[0].text === 'aaaa' && d[2].text === 'bbbb', JSON.stringify(d));
  await p3.keyboard.press('Delete');
  await p3.waitForTimeout(500);
  d = await readDoc(p3, '键盘K1选中删');
  ok('K1 选中卡 Delete 不删块（落盘不变）', !!d && d.map((b) => b.type).join(',') === 'paragraph,image,paragraph', JSON.stringify(d)); }

// K2 块首退格邻卡（非空）→ 至多选中
await openMemo(p3, 'kb-k2');
await setCaret(p3, 'k2-2', 0);
await p3.keyboard.press('Backspace');
await p3.waitForTimeout(700);
{ const d = await readDoc(p3, '键盘K2块首邻卡');
  ok('K2 块首退格邻卡：卡与文本都保留', !!d && d.map((b) => b.type).join(',') === 'paragraph,image,paragraph' && d[2].text === 'bbbb', JSON.stringify(d));
  const sb = await selBid(p3);
  ok('K2 退格至多选中该卡', sb === 'k2-img', 'sel=' + sb); }

// K3 空段退格邻卡 → 删空段、画廊保留、光标一步越原子块
// 落更早文本块末尾（B-3 原版口径，600d699 定案；旧断言
// 「选中画廊」是 B-3 前的 Rust 落点、已被 probe_b_group
// B-3 段六项取代，此处同步改判，判据强度不变）。
// 落盘序列容忍尾随空段在/不在：删空段后画廊成文末原子，
// materialize_trails 在模型层补尾随段（正确终态），但其
// 落盘时机随保存节拍浮动（2026-12-07 实测两跑一有一无、
// 静置 10s 亦可不落盘，返回列表全量落盘才定）——锁不变量
// 「aaaa 段 + 画廊 + 至多一个空尾随段」，不锁竞态结果。
await openMemo(p3, 'kb-k3');
await setCaret(p3, 'k3-2', 0);
await p3.keyboard.press('Backspace');
{ const k3ok = (d) => !!d && d.length >= 2 && d.length <= 3
    && d[0].type === 'paragraph' && d[0].text === 'aaaa'
    && d[1].type === 'gallery'
    && (d.length === 2 || (d[2].type === 'paragraph' && d[2].text === ''));
  const d = await waitDoc(p3, '键盘K3空段邻卡', k3ok);
  ok('K3 空段退格：空段删除、画廊保留（至多空尾随段）', k3ok(d), JSON.stringify(d));
  const bi = await caretBlockIdx(p3);
  ok('K3 退格后光标落更早文本块（越过画廊）', bi === 0, 'bi=' + bi);
  const sb = await selBid(p3);
  ok('K3 退格后不选中画廊（B-3 口径）', sb === null, 'sel=' + sb); }

// K4 音乐胶囊段首退格不删
await openMemo(p3, 'kb-k4');
{ const pt = await p3.evaluate(() => {
    const el = document.querySelector('[data-bid="k4-mus"]');
    const r = el.getBoundingClientRect();
    return { x: r.x + 12, y: r.y + r.height / 2 };
  });
  await p3.mouse.click(pt.x, pt.y);
  await p3.waitForTimeout(300);
  await p3.keyboard.press('Home');
  await p3.waitForTimeout(150);
  await p3.keyboard.press('Backspace');
  await p3.waitForTimeout(700);
  const d = await readDoc(p3, '键盘K4音乐胶囊');
  ok('K4 音乐胶囊段首退格不删音乐块', !!d && d.map((b) => b.type).join(',') === 'paragraph,musicCard,paragraph', JSON.stringify(d));
  const bi = await caretBlockIdx(p3);
  ok('K4 退格后焦点回上一文本块', bi === 0, 'bi=' + bi); }

// K5a 跨卡拖选删除：拖选归浏览器原生、钳于起点游程
// （D-3/W 口径，S4 对照表 #1）——自 k5-1@2 拖向 k5-2@2，
// 选区只扩到 k5-1 段末（'aa'），图片与 k5-2 不入选区、
// 原样保留。旧期望（跨卡选区删成 aa/image/bb）是虚拟选
// 区引擎时代口径，2026-12-07 known-red 定因改判。
await openMemo(p3, 'kb-k5a');
{ const pt = async (bid, off) => p3.evaluate(([b, off]) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    let n = walker.nextNode(); let acc = 0;
    while (n) { const len = n.textContent.length; if (acc + len >= off) {
      const r = document.createRange(); r.setStart(n, off - acc); r.collapse(true);
      const rect = r.getBoundingClientRect(); return { x: rect.left + 1, y: rect.top + rect.height / 2 };
    } acc += len; n = walker.nextNode(); }
    return null;
  }, [bid, off]);
  const p0 = await pt('k5-1', 2); const p1 = await pt('k5-2', 2);
  await p3.mouse.move(p0.x, p0.y); await p3.mouse.down();
  await p3.mouse.move(p1.x, p1.y, { steps: 12 }); await p3.waitForTimeout(150); await p3.mouse.up();
  const st = await waitSelText(p3, 'aa');
  ok('K5a 跨卡拖选钳于本游程（选区仅 k5-1 后半）', st === 'aa', 'sel=' + JSON.stringify(st));
  await p3.keyboard.press('Backspace');
  const want = [
    { type: 'paragraph', text: 'aa' },
    { type: 'image', text: '' },
    { type: 'paragraph', text: 'bbbb' },
  ];
  const d = await waitDoc(p3, '键盘K5跨块选区', docEq(want));
  ok('K5a 拖选删除：仅选区文本删除、图片与后段原样保留', docEq(want)(d), JSON.stringify(d)); }

// K5b Ctrl+A 删除：全选作用域 = 焦点游程（D-3/W 口径，
// S4 对照表 #5）——三段被图片/画廊隔成三个游程，Ctrl+A
// 只选 k5b-1 本段，删除只清本段（删空段落盘为空文本，
// 占位 <br> 不以 "\n" 入模型，core sole_placeholder_br
// 锁），图片/画廊与其余段原样保留。旧期望（全文清空、
// 原子按序存活、仅留一空段）是虚拟选区引擎时代口径，
// 2026-12-07 known-red 定因改判。
await openMemo(p3, 'kb-k5b');
await setCaret(p3, 'k5b-1', 1);
await p3.keyboard.press('Control+a');
{ const st = await waitSelText(p3, 'aaaa');
  ok('K5b Ctrl+A 作用域为本游程（仅 k5b-1）', st === 'aaaa', 'sel=' + JSON.stringify(st)); }
await p3.keyboard.press('Backspace');
{ const want = [
    { type: 'paragraph', text: '' },
    { type: 'image', text: '' },
    { type: 'paragraph', text: 'bbbb' },
    { type: 'gallery', text: '' },
    { type: 'paragraph', text: 'cccc' },
  ];
  const d = await waitDoc(p3, '键盘K5全选', docEq(want));
  ok('K5b Ctrl+A 删除：仅本游程清空、原子与其余段原样保留', docEq(want)(d), JSON.stringify(d)); }

// K5c 头原子：两段相邻同属一个游程，Ctrl+A 选满本游程
// （'aaaa\nbbbb'），删除经 replaceRange 并成一空段；文档
// 首图片在游程外、不入选区，原位保留（游程口径下旧
// outside_survives 契约的等价终态）。
await openMemo(p3, 'kb-k5c');
await setCaret(p3, 'k5c-1', 1);
await p3.keyboard.press('Control+a');
{ const st = await waitSelText(p3, 'aaaa\nbbbb');
  ok('K5c Ctrl+A 选满相邻两段游程', st === 'aaaa\nbbbb', 'sel=' + JSON.stringify(st)); }
await p3.keyboard.press('Backspace');
{ const want = [
    { type: 'image', text: '' },
    { type: 'paragraph', text: '' },
  ];
  const d = await waitDoc(p3, '键盘K5头原子', docEq(want));
  ok('K5c 全选删除：游程并成一空段、首图片原位保留', docEq(want)(d), JSON.stringify(d)); }

// K5d 尾原子：两段同游程全选删除并成一空段；尾图片在
// 游程外原位保留，其后打开时物化的尾随空段
// （materialize_trails，文末原子恒有可落焦段）同为游程外
// 块、不入选区，序列 paragraph,image,paragraph。旧期望
// paragraph,image 漏了尾随段且按全文选区口径，2026-12-07
// known-red 定因改判。
await openMemo(p3, 'kb-k5d');
await setCaret(p3, 'k5d-1', 1);
await p3.keyboard.press('Control+a');
{ const st = await waitSelText(p3, 'aaaa\nbbbb');
  ok('K5d Ctrl+A 选满相邻两段游程（尾随段不入选区）', st === 'aaaa\nbbbb', 'sel=' + JSON.stringify(st)); }
await p3.keyboard.press('Backspace');
{ const want = [
    { type: 'paragraph', text: '' },
    { type: 'image', text: '' },
    { type: 'paragraph', text: '' },
  ];
  const d = await waitDoc(p3, '键盘K5尾原子', docEq(want));
  ok('K5d 全选删除：游程并成一空段、尾图片与尾随段原位保留', docEq(want)(d), JSON.stringify(d)); }

// K5e 首尾原子 + 覆打替换：Ctrl+A 选满中间游程，覆打经
// replaceRange 落 X 于并成的中间段；首尾图片与尾随空段
// 在游程外原位保留，序列 image,paragraph,image,paragraph
// （旧期望漏尾随段，改判血统同 K5d）。
await openMemo(p3, 'kb-k5e');
await setCaret(p3, 'k5e-1', 1);
await p3.keyboard.press('Control+a');
{ const st = await waitSelText(p3, 'aaaa\nbbbb');
  ok('K5e Ctrl+A 选满中间游程', st === 'aaaa\nbbbb', 'sel=' + JSON.stringify(st)); }
await p3.keyboard.type('X');
{ const want = [
    { type: 'image', text: '' },
    { type: 'paragraph', text: 'X' },
    { type: 'image', text: '' },
    { type: 'paragraph', text: '' },
  ];
  const d = await waitDoc(p3, '键盘K5首尾原子', docEq(want));
  ok('K5e 全选覆打：X 落中间段、首尾图片与尾随段原位保留', docEq(want)(d), JSON.stringify(d)); }

// K5f 尾视频：video 不在文末尾随段清单（TRAIL_END_ATOMIC）
// 内，打开不补尾随段；两段同游程全选删除并成一空段，
// 尾视频在游程外原位保留（与 K5d 对照：清单内原子多一
// 尾随段、清单外不多）。
await openMemo(p3, 'kb-k5f');
await setCaret(p3, 'k5f-1', 1);
await p3.keyboard.press('Control+a');
{ const st = await waitSelText(p3, 'aaaa\nbbbb');
  ok('K5f Ctrl+A 选满相邻两段游程', st === 'aaaa\nbbbb', 'sel=' + JSON.stringify(st)); }
await p3.keyboard.press('Backspace');
{ const want = [
    { type: 'paragraph', text: '' },
    { type: 'video', text: '' },
  ];
  const d = await waitDoc(p3, '键盘K5尾视频', docEq(want));
  ok('K5f 全选删除：游程并成一空段、尾视频原位保留', docEq(want)(d), JSON.stringify(d)); }

// K7 MD 源段段首退格同文本合并：MD 块非编辑态是 .md-hit
// 预览，点击进入 mdsrc 源码态后段首退格走文本合并。
await openMemo(p3, 'kb-k7');
{ const pt = await p3.evaluate(() => {
    const el = document.querySelector('.md-hit');
    if (!el) return null;
    const r = el.getBoundingClientRect();
    return { x: r.x + 16, y: r.y + r.height / 2 };
  });
  await p3.mouse.click(pt.x, pt.y);
  await p3.waitForTimeout(600);
  const srcBid = await p3.evaluate(() => {
    const el = document.querySelector('[data-btype="mdsrc"]');
    return el ? el.dataset.bid : null;
  });
  ok('K7 点击 MD 块进入源码编辑态', !!srcBid, 'srcBid=' + srcBid);
  await setCaret(p3, srcBid, 0);
  await p3.waitForTimeout(200);
  await p3.keyboard.press('Backspace');
  await p3.waitForTimeout(700);
  const d = await readDoc(p3, '键盘K7MD源段');
  const nonEmpty = d ? d.filter((b) => b.text !== '') : [];
  ok('K7 MD 源段段首退格与前块合并（文本同规）', !!d && nonEmpty.length === 1 && nonEmpty[0].text === '前文## 标题行', JSON.stringify(d)); }

await ctx3.close();
await browser.close();
L(fails === 0 ? 'ALL PASS' : ('FAILURES: ' + fails));
process.exit(fails === 0 ? 0 : 1);

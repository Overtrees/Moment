// 探针（画廊追加入口改操作条，fix_web_gallery_add_bar）：
// Web 有图态追加入口由格网内添加瓦改格网下方整宽操作条
// （与原生 addBar 同形）后的行为验收——
// ① 空态画廊（夹具导入、items 空）双占位瓦在位、无操作条
// ② 卡编辑态点空瓦加 1 张（空态入口同链不动）→ 有图态
//    操作条出现（格网下方、不在格网内）、格网恰 1 图
// ③ 点操作条加第 2 张（首行满）→ 格网仍恰 2 图、格网子
//    元素全为 img（无第三行瓦形物）、操作条仍在且位于格
//    网下方、条高 ≥44、条宽 ≈ 格网宽
// ④ 点操作条再加第 3 张 → 条仍在、items 尾附序恒定
// ⑤ 点卡外退出编辑态 → 操作条消失、格网 3 图仍在
// ⑥ 落盘回读：全程块清单（id:type 序）恒等、items 只尾
//    附（前缀恒定）——原生线同款「块数恒等」断言的 Web
//    实测面
// Chromium 口径（tree）。
import { chromium } from 'playwright-core';
const base = process.argv[2] || 'http://localhost:8096/';
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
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

const PNG = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAYAAACp8Z5+AAAAGklEQVR42mP8z8BQz0BEwMDAwMDEwMDAAAAASUVORK5CYII=', 'base64');
const ts = new Date().toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'gab-memo', title: '画廊操作条探针', pinned: false, createdAt: ts, updatedAt: ts, doc: [
      para('gab-p1', '首段文字'),
      { id: 'gab-gal', type: 'gallery', attrs: { items: [] }, children: [] },
      para('gab-p2', '尾段文字'),
    ] },
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const readDoc = (page) => page.evaluate(async () => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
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
  const m = (memos || []).find((x) => x.title === '画廊操作条探针');
  return m ? m.doc : null;
});
const galItems = async (page) => {
  const doc = await readDoc(page);
  const g = doc ? doc.find((b) => b.id === 'gab-gal') : null;
  const items = g && g.attrs ? g.attrs.items : null;
  return (items || []).map((it) => (typeof it === 'string' ? it : it.fileId));
};
const blockList = async (page) => {
  const doc = await readDoc(page);
  return doc ? doc.map((b) => b.id + ':' + b.type) : null;
};
const waitItems = async (page, n, timeoutMs = 8000) => {
  const t0 = Date.now();
  let items = await galItems(page);
  while (items.length !== n && Date.now() - t0 < timeoutMs) {
    await page.waitForTimeout(250);
    items = await galItems(page);
  }
  return items;
};
const wrapRect = async (page, bid) => page.evaluate((b) => {
  const el = document.querySelector('[data-wrapbid="' + b + '"]');
  if (!el) return null;
  el.scrollIntoView({ block: 'center' });
  const r = el.getBoundingClientRect();
  return { x: r.x, y: r.y, w: r.width, h: r.height, cx: r.x + r.width / 2, cy: r.y + r.height / 2 };
}, bid);
const zoneCenter = (page, bid, sel) => page.evaluate(([b, s]) => {
  const w = document.querySelector('[data-wrapbid="' + b + '"]');
  const el = w ? w.querySelector(s) : null;
  if (!el) return null;
  el.scrollIntoView({ block: 'center' });
  const r = el.getBoundingClientRect();
  return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
}, [bid, sel]);
const wrapCls = (page, bid) => page.evaluate((b) => document.querySelector('[data-wrapbid="' + b + '"]')?.className || '', bid);
const galDom = (page) => page.evaluate(() => {
  const w = document.querySelector('[data-wrapbid="gab-gal"]');
  if (!w) return null;
  const grid = w.querySelector('.gallery-grid');
  const bar = w.querySelector('.gallery-add-bar');
  const gr = grid ? grid.getBoundingClientRect() : null;
  const br = bar ? bar.getBoundingClientRect() : null;
  return {
    emptyTiles: w.querySelectorAll('.gallery-empty-tile').length,
    gridImgs: grid ? grid.querySelectorAll('img').length : -1,
    gridChildren: grid ? [...grid.children].map((c) => c.tagName) : [],
    barInGrid: !!(grid && bar && grid.contains(bar)),
    bar: br ? { top: br.top, bottom: br.bottom, w: br.width, h: br.height } : null,
    grid: gr ? { top: gr.top, bottom: gr.bottom, w: gr.width } : null,
  };
});

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));
const cdp = await ctx.newCDPSession(page);
const touch = (type, x, y) => cdp.send('Input.dispatchTouchEvent', {
  type, touchPoints: type === 'touchEnd' || type === 'touchCancel' ? [] : [{ x, y, id: 1 }],
});

// 导入夹具并打开
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'gallery_add_bar.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
await page.goto(base + '?open=gab-memo', { waitUntil: 'load' });
await page.waitForSelector('.editor-body [data-wrapbid="gab-gal"]', { timeout: 15000 });
// 就绪门（2026-12-06 普查补全，定因见
// docs/reports/probe_drift_rootfix_20261206.md）：原固定
// 900ms 落在 #mn-splash 覆盖窗内时，其后长按画廊的 CDP
// touchStart 被覆盖层吞、菜单不出（与 card_menu ② 同
// 根）。整替为等覆盖退场 + 编辑根动画落定（条件轮询、
// 上限 15s）。
await page.waitForFunction(
  () => {
    const r = document.querySelector('#editor-root');
    return !document.getElementById('mn-splash') && (!r || r.getAnimations().length === 0);
  },
  null,
  { timeout: 15000, polling: 100 }
).catch(() => {});

const baseBlocks = await blockList(page);
ok('⑥ 基线块清单 = 段/空画廊/段', JSON.stringify(baseBlocks) === JSON.stringify(['gab-p1:paragraph', 'gab-gal:gallery', 'gab-p2:paragraph']),
  JSON.stringify(baseBlocks));

// ① 空态：双占位瓦、无操作条
let dom = await galDom(page);
ok('① 空态双占位瓦在位', !!dom && dom.emptyTiles === 2, dom ? 'tiles=' + dom.emptyTiles : 'no wrap');
ok('① 空态无操作条', !!dom && dom.bar === null);

// 长按画廊 → 菜单 → 编辑入态
const r0 = await wrapRect(page, 'gab-gal');
await touch('touchStart', r0.cx, r0.cy);
await page.waitForTimeout(750);
const editPt = await page.evaluate(() => {
  const b = [...document.querySelectorAll('.card-menu-panel .menu-item')].find((x) => !x.classList.contains('danger'));
  if (!b) return null;
  const r = b.getBoundingClientRect();
  return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
});
ok('菜单含编辑项', !!editPt);
await touch('touchEnd');
await page.waitForTimeout(650);
if (editPt) await page.touchscreen.tap(editPt.x, editPt.y);
await page.waitForTimeout(500);
ok('画廊入卡编辑态', (await wrapCls(page, 'gab-gal')).includes('card-editing'), await wrapCls(page, 'gab-gal'));
dom = await galDom(page);
ok('① 空态编辑态仍无操作条（呈现门含 items 非空）', !!dom && dom.bar === null && dom.emptyTiles === 2);

// ② 点空瓦加 1 张（空态入口同链）
let fcP = page.waitForEvent('filechooser', { timeout: 8000 });
const tilePt = await zoneCenter(page, 'gab-gal', '.gallery-empty-tile');
await page.touchscreen.tap(tilePt.x, tilePt.y);
let fc = await fcP.catch(() => null);
ok('② 编辑态点空瓦触发系统选图', !!fc);
if (fc) await fc.setFiles({ name: 'one.png', mimeType: 'image/png', buffer: PNG });
const items1 = await waitItems(page, 1);
ok('② 加 1 张落盘（items=1）', items1.length === 1, JSON.stringify(items1));
await page.waitForTimeout(600);
dom = await galDom(page);
ok('② 有图态操作条出现且不在格网内', !!dom && dom.bar !== null && dom.barInGrid === false);
ok('② 格网恰 1 图', !!dom && dom.gridImgs === 1, dom ? 'imgs=' + dom.gridImgs : '');

// ③ 点操作条加第 2 张（首行满）
fcP = page.waitForEvent('filechooser', { timeout: 8000 });
const barPt = await zoneCenter(page, 'gab-gal', '.gallery-add-bar');
ok('③ 操作条可定位', !!barPt);
if (barPt) await page.touchscreen.tap(barPt.x, barPt.y);
fc = await fcP.catch(() => null);
ok('③ 点操作条触发系统选图（同 galleryAdd 链）', !!fc);
if (fc) await fc.setFiles({ name: 'two.png', mimeType: 'image/png', buffer: PNG });
const items2 = await waitItems(page, 2);
ok('③ 加至 2 张落盘（items=2、尾附序恒定）', items2.length === 2 && items2[0] === items1[0], JSON.stringify(items2));
await page.waitForTimeout(600);
dom = await galDom(page);
ok('③ 首行满后格网仍恰 2 图', !!dom && dom.gridImgs === 2, dom ? 'imgs=' + dom.gridImgs : '');
ok('③ 格网子元素全为 img（无第三行瓦形物）', !!dom && dom.gridChildren.length === 2 && dom.gridChildren.every((t) => t === 'IMG'),
  dom ? JSON.stringify(dom.gridChildren) : '');
ok('③ 操作条仍在、位于格网下方', !!dom && dom.bar !== null && dom.grid !== null && dom.bar.top >= dom.grid.bottom - 1,
  dom && dom.bar && dom.grid ? `barTop=${dom.bar.top.toFixed(1)} gridBottom=${dom.grid.bottom.toFixed(1)}` : '');
ok('③ 操作条高 ≥44（minHeight 44 口径）', !!dom && dom.bar !== null && dom.bar.h >= 44, dom && dom.bar ? 'h=' + dom.bar.h.toFixed(1) : '');
ok('③ 操作条整宽（≈格网宽）', !!dom && dom.bar !== null && dom.grid !== null && Math.abs(dom.bar.w - dom.grid.w) <= 2,
  dom && dom.bar && dom.grid ? `barW=${dom.bar.w.toFixed(1)} gridW=${dom.grid.w.toFixed(1)}` : '');

// ④ 点操作条再加第 3 张
fcP = page.waitForEvent('filechooser', { timeout: 8000 });
const barPt2 = await zoneCenter(page, 'gab-gal', '.gallery-add-bar');
if (barPt2) await page.touchscreen.tap(barPt2.x, barPt2.y);
fc = await fcP.catch(() => null);
ok('④ 操作条仍可点（第 3 张选图触发）', !!fc);
if (fc) await fc.setFiles({ name: 'three.png', mimeType: 'image/png', buffer: PNG });
const items3 = await waitItems(page, 3);
ok('④ 加至 3 张落盘（尾附序恒定）', items3.length === 3 && items3[0] === items1[0] && items3[1] === items2[1], JSON.stringify(items3));
await page.waitForTimeout(600);
dom = await galDom(page);
ok('④ 3 张后操作条仍在、格网恰 3 图', !!dom && dom.bar !== null && dom.gridImgs === 3);

// ⑤ 点卡外（首段）退出编辑态 → 条消失
const p1 = await page.evaluate(() => {
  const el = document.querySelector('[data-bid="gab-p1"]');
  if (!el) return null;
  el.scrollIntoView({ block: 'center' });
  const r = el.getBoundingClientRect();
  return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
});
if (p1) await page.touchscreen.tap(p1.x, p1.y);
await page.waitForTimeout(600);
ok('⑤ 点卡外退出编辑态', !(await wrapCls(page, 'gab-gal')).includes('card-editing'));
dom = await galDom(page);
ok('⑤ 退出编辑态操作条消失、格网 3 图仍在', !!dom && dom.bar === null && dom.gridImgs === 3);

// ⑥ 块清单恒等
const endBlocks = await blockList(page);
ok('⑥ 全程块清单恒等（无新块生成）', JSON.stringify(endBlocks) === JSON.stringify(baseBlocks),
  JSON.stringify(endBlocks));

await browser.close();
L(fails === 0 ? 'ALL PASS' : `FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);

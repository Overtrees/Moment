// 专用探针（W-c G8，nightly）：附件失败面行为锁。源码触发条件
// （editor/ops.rs）：媒体路 handle_media_files 三支 errbadge——非图片
// image_only（整批只提示一次、有效图仍落）、arrayBuffer 失败
// read_failed、IDB put 失败 card_save_failed；附件路 attach_one
// 读/写失败 save_failed（不插块）。断言落 DOM 徽标/面板文案/附件行
// 与存储回读，不锁代码/日志。失败注入：Blob.arrayBuffer 按文件名
// 拒、IDB attachments 店 put 按开关抛 QuotaExceededError。
// 血统改判（fix1，2026-12-08）：原缺陷登记①无大小拒绝面
// （⑦ 曾锁 12MiB 全量接受现状）、②重复不去重（⑥ 曾锁
// fileId 相异各存一份）已根治——上限 12MiB 含界（>12MiB
// 拒绝、errbadge attach.too_large，附件路⑧/媒体路⑨锁
// 拒绝、⑦锁界内接受），去重按内容哈希（同字节同名同型
// 复用既有 fid、块照插，⑥锁同 fid 一份字节；同名异内容
// 不误去重，⑥b 负对照）。断言改判锁拒绝与去重行为。
// 用法：node probe_attachment_failures.mjs [base]
import { chromium } from 'playwright-core';
import { exe } from './lib/launch.mjs';
const base = process.argv[2] || 'http://localhost:8096/';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0, total = 0;
const ok = (name, cond, extra = '') => { total++; L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const crcTable = (() => { const t = []; for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
function crc32(buf) { let c = 0xFFFFFFFF; for (const b of buf) c = crcTable[(c ^ b) & 0xFF] ^ (c >>> 8); return (c ^ 0xFFFFFFFF) >>> 0; }
function zipStore(files) { // 量法照抄 probe_attachment_open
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
const PNG = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==', 'base64');
const ts = new Date().toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    { id: 'af-memo', title: '附件失败面探针', pinned: false, createdAt: ts, updatedAt: ts, doc: [
      para('af-p1', '首段文字'), { id: 'af-gal', type: 'gallery', attrs: { items: [] }, children: [] }, para('af-p2', '尾段文字')] }] }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true, isMobile: true });
await ctx.addInitScript(() => {
  localStorage.setItem('moment_hint_editor_v1', '1');
  const origAB = Blob.prototype.arrayBuffer;
  Blob.prototype.arrayBuffer = function () {
    if (this.name && this.name.includes('readfail')) return Promise.reject(new Error('probe read fail'));
    return origAB.call(this);
  };
  const origPut = IDBObjectStore.prototype.put;
  IDBObjectStore.prototype.put = function (...a) {
    if (window.__failAttPut && this.name === 'attachments') throw new DOMException('probe quota', 'QuotaExceededError');
    return origPut.apply(this, a);
  };
});
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));
const cdp = await ctx.newCDPSession(page);
const touch = (type, x, y) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: type === 'touchEnd' || type === 'touchCancel' ? [] : [{ x, y, id: 1 }] });
// 存储回读（组装读量法照抄 probe_gallery_add_bar）
const readDoc = () => page.evaluate(async () => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
  const get = (store, k) => new Promise((res) => { const rq = db.transaction(store, 'readonly').objectStore(store).get(k); rq.onsuccess = () => res(rq.result); rq.onerror = () => res(undefined); });
  let raw = await get('kv', 'memos_json');
  if (raw === undefined) {
    const meta = await get('kv', 'backup_meta'); if (!meta) return null;
    const order = JSON.parse((await get('kv', 'memos_order')) || '[]');
    const all = (m) => new Promise((res) => { const rq = db.transaction('memos', 'readonly').objectStore('memos')[m](); rq.onsuccess = () => res(rq.result || []); rq.onerror = () => res([]); });
    const [vals, ks] = await Promise.all([all('getAll'), all('getAllKeys')]);
    const byId = new Map(ks.map((k, i) => [String(k), vals[i]]));
    const root = JSON.parse(meta);
    root.memos = order.map((id) => byId.get(String(id))).filter((v) => v !== undefined).map((v) => JSON.parse(v));
    raw = JSON.stringify(root);
  }
  const data = JSON.parse(raw);
  const m = (Array.isArray(data) ? data : data.memos || []).find((x) => x.title === '附件失败面探针');
  return m ? m.doc : null;
});
const galItems = async () => { const g = ((await readDoc()) || []).find((b) => b.id === 'af-gal'); return ((g && g.attrs && g.attrs.items) || []).map((it) => (typeof it === 'string' ? it : it.fileId)); };
const attBlocks = async () => ((await readDoc()) || []).filter((b) => b.type === 'attachment');
const attBytes = (fid) => page.evaluate(async (f) => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
  const v = await new Promise((res) => { const rq = db.transaction('attachments', 'readonly').objectStore('attachments').get(f); rq.onsuccess = () => res(rq.result); rq.onerror = () => res(undefined); });
  return v ? (v.byteLength ?? v.length ?? -1) : -1;
}, fid);
const badgeCount = () => page.evaluate(() => { const el = document.querySelector('.eb-badge .eb-count'); return el ? parseInt(el.textContent, 10) || 0 : 0; });
const waitBadge = (n) => page.waitForFunction((want) => { const el = document.querySelector('.eb-badge .eb-count'); return (el ? parseInt(el.textContent, 10) || 0 : 0) === want; }, n, { timeout: 8000, polling: 150 }).then(() => true).catch(() => false);
async function badgeMsgs() {
  await page.click('.eb-badge');
  await page.waitForSelector('.eb-entry-msg', { timeout: 5000 }).catch(() => {});
  const msgs = await page.evaluate(() => [...document.querySelectorAll('.eb-entry-msg')].map((e) => e.textContent.trim()));
  await page.click('.eb-badge'); await page.waitForTimeout(300);
  return msgs;
}
async function enterEditing() { // 长按→菜单→编辑（量法照抄 probe_gallery_add_bar）
  const cls = await page.evaluate(() => document.querySelector('[data-wrapbid="af-gal"]')?.className || '');
  if (cls.includes('card-editing')) return;
  const r = await page.evaluate(() => { const w = document.querySelector('[data-wrapbid="af-gal"]'); w.scrollIntoView({ block: 'center' }); const b = w.getBoundingClientRect(); return { cx: b.x + b.width / 2, cy: b.y + b.height / 2 }; });
  await touch('touchStart', r.cx, r.cy); await page.waitForTimeout(750);
  const editPt = await page.evaluate(() => { const b = [...document.querySelectorAll('.card-menu-panel .menu-item')].find((x) => !x.classList.contains('danger')); if (!b) return null; const q = b.getBoundingClientRect(); return { x: q.x + q.width / 2, y: q.y + q.height / 2 }; });
  await touch('touchEnd'); await page.waitForTimeout(650);
  if (editPt) await page.touchscreen.tap(editPt.x, editPt.y);
  await page.waitForTimeout(500);
}
async function pickMedia(files) {
  await enterEditing();
  const fcP = page.waitForEvent('filechooser', { timeout: 8000 }).catch(() => null);
  const pt = await page.evaluate(() => { const el = document.querySelector('[data-wrapbid="af-gal"] .gallery-empty-tile, [data-wrapbid="af-gal"] .gallery-add-bar'); if (!el) return null; el.scrollIntoView({ block: 'center' }); const r = el.getBoundingClientRect(); return { x: r.x + r.width / 2, y: r.y + r.height / 2 }; });
  if (pt) await page.touchscreen.tap(pt.x, pt.y);
  const fc = await fcP;
  if (fc) await fc.setFiles(files);
  return !!fc;
}
const txt = (name) => ({ name, mimeType: 'text/plain', buffer: Buffer.from('probe ' + name) });
const png = (name) => ({ name, mimeType: 'image/png', buffer: PNG });
// 导入夹具并打开（量法照抄 probe_attachment_open）
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'att_fail.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
await page.goto(base + '?open=af-memo', { waitUntil: 'load' });
await page.waitForSelector('.editor-body [data-wrapbid="af-gal"]', { timeout: 15000 });
await page.waitForFunction(() => !document.getElementById('mn-splash'), null, { timeout: 15000, polling: 100 }).catch(() => {});
ok('基线：无错误徽标、画廊空', (await badgeCount()) === 0 && (await galItems()).length === 0);
// ① image_only：媒体路选非图片 → 徽标+文案，画廊不落图
ok('① 选图器调起', await pickMedia([txt('note.txt')]));
ok('① 非图片 → 徽标计数 1', await waitBadge(1), 'count=' + await badgeCount());
let msgs = await badgeMsgs();
ok('① 面板文案=只接受图片', msgs.some((m) => m.includes('只接受图片')), msgs.join(' | '));
ok('① 画廊仍空（存储回读）', (await galItems()).length === 0);
// ② 混合批：2 非图 + 1 图 → 图落盘、整批只 +1 徽标
ok('② 选图器调起', await pickMedia([txt('a.txt'), txt('b.txt'), png('one.png')]));
let items2 = [];
for (let i = 0; i < 32 && items2.length !== 1; i++) { items2 = await galItems(); if (items2.length !== 1) await page.waitForTimeout(250); }
ok('② 有效图落盘 items=1', items2.length === 1, JSON.stringify(items2));
ok('② 整批只提示一次（徽标 1→2）', await waitBadge(2), 'count=' + await badgeCount());
// ③ read_failed：图片读取失败 → 徽标+文案，不落图
ok('③ 选图器调起', await pickMedia([png('readfail.png')]));
ok('③ 读失败 → 徽标计数 3', await waitBadge(3), 'count=' + await badgeCount());
msgs = await badgeMsgs();
ok('③ 面板文案含图片读取失败', msgs.some((m) => m.includes('图片读取失败')), msgs.join(' | '));
ok('③ items 仍 1', (await galItems()).length === 1);
// ④ card_save_failed：IDB put 失败 → 徽标+文案，不落图
await page.evaluate(() => { window.__failAttPut = true; });
ok('④ 选图器调起', await pickMedia([png('two.png')]));
ok('④ 卡图保存失败 → 徽标计数 4', await waitBadge(4), 'count=' + await badgeCount());
msgs = await badgeMsgs();
ok('④ 面板文案含卡片图片保存失败', msgs.some((m) => m.includes('卡片图片保存失败')), msgs.join(' | '));
ok('④ items 仍 1', (await galItems()).length === 1);
// ⑤ 附件路 save_failed：put 失败 → 徽标+文案，不插附件块
await page.setInputFiles('#file-attach', txt('dup.txt'));
ok('⑤ 附件保存失败 → 徽标计数 5', await waitBadge(5), 'count=' + await badgeCount());
msgs = await badgeMsgs();
ok('⑤ 面板文案含附件保存失败', msgs.some((m) => m.includes('附件保存失败')), msgs.join(' | '));
ok('⑤ 无附件行、无附件块（DOM+存储）', (await page.locator('#editor-root .attachment-file').count()) === 0 && (await attBlocks()).length === 0);
await page.evaluate(() => { window.__failAttPut = false; });
// ⑥ 重复附件去重：同名同内容两次添加 → 两行、两块、
// fileId 相同（复用既有附件）、字节只存一份
await page.setInputFiles('#file-attach', txt('dup.txt'));
await page.waitForFunction(() => document.querySelectorAll('#editor-root .attachment-file').length === 1, null, { timeout: 8000 }).catch(() => {});
await page.setInputFiles('#file-attach', txt('dup.txt'));
await page.waitForFunction(() => document.querySelectorAll('#editor-root .attachment-file').length === 2, null, { timeout: 8000 }).catch(() => {});
ok('⑥ 同文件二次添加落第二行（input 复位不吞、块照插）', (await page.locator('#editor-root .attachment-file').count()) === 2);
await page.waitForTimeout(800);
const dupFids = (await attBlocks()).map((b) => b.attrs && b.attrs.fileId);
ok('⑥ 存储回读两附件块、fileId 相同（内容去重复用）', dupFids.length === 2 && dupFids[0] && dupFids[0] === dupFids[1], JSON.stringify(dupFids));
ok('⑥ 字节只存一份且完整', (await attBytes(dupFids[0])) === 13);
ok('⑥ 成功添加不新增徽标（仍 5）', (await badgeCount()) === 5, 'count=' + await badgeCount());
// ⑥b 负对照：同名异内容不误去重 → 第三行、新 fileId
await page.setInputFiles('#file-attach', { name: 'dup.txt', mimeType: 'text/plain', buffer: Buffer.from('probe dup.txt!') });
await page.waitForFunction(() => document.querySelectorAll('#editor-root .attachment-file').length === 3, null, { timeout: 8000 }).catch(() => {});
await page.waitForTimeout(800);
const dupFids2 = (await attBlocks()).map((b) => b.attrs && b.attrs.fileId);
ok('⑥b 同名异内容新存（fileId 相异、字节独立）', dupFids2.length === 3 && dupFids2[2] && dupFids2[2] !== dupFids2[0] && (await attBytes(dupFids2[2])) === 14, JSON.stringify(dupFids2));
// ⑦ 上限含界：恰 12MiB 接受全量入 IDB、无拒绝提示
const BIG = 12 * 1024 * 1024;
await page.setInputFiles('#file-attach', { name: 'big.pdf', mimeType: 'application/pdf', buffer: Buffer.alloc(BIG, 0x42) });
const bigRow = await page.waitForFunction(() => [...document.querySelectorAll('#editor-root .attachment-file')].some((r) => r.innerText.includes('big.pdf')), null, { timeout: 20000, polling: 250 }).then(() => true).catch(() => false);
ok('⑦ 恰 12MiB 界内接受落行', bigRow);
await page.waitForTimeout(800);
const big = (await attBlocks()).find((b) => b.name === 'big.pdf');
ok('⑦ 存储回读字节全量 12MiB 未截断', !!big && (await attBytes(big.attrs.fileId)) === BIG, big ? 'bytes=' + await attBytes(big.attrs.fileId) : 'no block');
ok('⑦ 无拒绝徽标新增（仍 5）', (await badgeCount()) === 5, 'count=' + await badgeCount());
// ⑧ 超大拒绝（附件路）：12MiB+1 → 徽标+文案、不落行不插块
await page.setInputFiles('#file-attach', { name: 'huge.pdf', mimeType: 'application/pdf', buffer: Buffer.alloc(BIG + 1, 0x43) });
ok('⑧ 超大拒绝 → 徽标计数 6', await waitBadge(6), 'count=' + await badgeCount());
msgs = await badgeMsgs();
ok('⑧ 面板文案含文件过大与上限', msgs.some((m) => m.includes('文件过大') && m.includes('12 MiB')), msgs.join(' | '));
await page.waitForTimeout(800);
ok('⑧ 无 huge 行、无 huge 块（DOM+存储）',
  !(await page.evaluate(() => [...document.querySelectorAll('#editor-root .attachment-file')].some((r) => r.innerText.includes('huge.pdf'))))
  && !(await attBlocks()).some((b) => b.name === 'huge.pdf'));
// ⑨ 超大拒绝（媒体路）：>12MiB 图片整批拒绝、画廊不落图
ok('⑨ 选图器调起', await pickMedia([{ name: 'huge.png', mimeType: 'image/png', buffer: Buffer.concat([PNG, Buffer.alloc(BIG, 0x44)]) }]));
ok('⑨ 媒体超大拒绝 → 徽标计数 7', await waitBadge(7), 'count=' + await badgeCount());
ok('⑨ 画廊 items 仍 1（未落图）', (await galItems()).length === 1);
// ⑩ Diag 决策行：去重命中与超大拒绝可读断点
const diagText = await page.evaluate(() => localStorage.getItem('moment_diag_v1') || '');
ok('⑩ Diag 记去重命中决策行', diagText.includes('attach dedup hit'));
ok('⑩ Diag 记超大拒绝决策行', diagText.includes('too large rejected'));
await browser.close();
L(`probe_attachment_failures: ${total - fails}/${total} pass`);
L(fails === 0 ? 'ALL PASS' : `${fails} FAIL`);
process.exit(fails === 0 ? 0 : 1);

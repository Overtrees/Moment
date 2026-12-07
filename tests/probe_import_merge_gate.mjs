// 行为探针（W-b 子任务 A，审计 G1+G2）：合并导入主路 +
// missing_attachments 覆盖门。锁行为不锁代码：断言落
// 确认弹窗文案 / toast / 列表 DOM 篇目 / IndexedDB 回读
// （双写镜像面）/ 冷启重载篇目，Diag 不作断言依据。
//
// 覆盖面如实分档：覆盖门在产品码有三道同判据
// （settings.rs 校验段 validate / apply_import 落库前 /
// apply_merge_import 落库前）；UI 路径下第一道即拒包、
// 不进确认弹窗，后两道为纵深防御、UI 不可达——本探针
// 锁用户可见行为（无弹窗 + toast + 库指纹零变化），
// 不冒充后两道的直达覆盖。
//
// 场景：
//   ① 替换导入种存量库（相同篇/冲突篇/保留篇 + 附件
//      att-shared 现库字节、att-same 同字节）；
//   ② 合并导入包：相同篇（跳过）+ 冲突篇（现库保留、
//      备份版以「（来自备份）」副本并入）+ 新增篇；
//      附件同 id 异字节（保留现库）/ 同字节（去重）/
//      新增 id（并入）；
//      三附件均有篇目引用块（相同篇引 att-shared/
//      att-same、新增篇引 att-new）：附件真源 = 备忘
//      引用集，未引用附件冷启回收（与原生同源），无
//      引用夹具会在 ② 冷启后被回收、③ 二次合并重新
//      并入而破幂等——引用使夹具附件为被引用真源，
//      合并语义与幂等锁不变。
//   ③ 同包二次合并导入幂等：预览 0 新增 0 冲突、库
//      指纹（篇目+附件字节+manifest）零变化；
//   ④ 缺附件包（manifest 声明 att-missing、ZIP 无条
//      目，另带一篇新增篇）：无确认弹窗、toast 报附件
//      不完整、库指纹零变化、新增篇不落库。
//
// 用法：node probe_import_merge_gate.mjs [base|dist路径]
//   http 开头 = 已起服地址；否则作 dist 目录自起静态服
//   （缺省 ../rust/apps/web/dist）。
import { chromium } from 'playwright-core';
import { exe } from './lib/launch.mjs';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const L = (...a) => console.log(...a);
let fails = 0;
let asserts = 0;
const ok = (name, cond, extra = '') => {
  asserts++;
  L(cond ? '✓' : '✗ FAIL', name, extra);
  if (!cond) fails++;
};

// ---------- 静态服（dist 自起，口径同 probe_storage_mode） ----------
const here = path.dirname(fileURLToPath(import.meta.url));
let base = process.argv[2] || '';
let server = null;
if (!base.startsWith('http')) {
  const dist = path.resolve(base || path.join(here, '..', 'rust', 'apps', 'web', 'dist'));
  const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css', '.svg': 'image/svg+xml' };
  server = http.createServer((req, res) => {
    let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
    res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
    res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
    res.setHeader('Cache-Control', 'no-store');
    if (p === '/') p = '/index.html';
    const fp = path.join(dist, p);
    if (!fp.startsWith(dist) || !fs.existsSync(fp) || fs.statSync(fp).isDirectory()) {
      res.writeHead(404); res.end('nf'); return;
    }
    res.writeHead(200, { 'Content-Type': MIME[path.extname(fp)] || 'application/octet-stream' });
    fs.createReadStream(fp).pipe(res);
  });
  await new Promise((r) => server.listen(0, '127.0.0.1', r));
  base = `http://127.0.0.1:${server.address().port}/`;
  L('serving', dist, 'at', base);
}

// ---------- ZIP 夹具（store 法，复用 probe_demo_backfill_import） ----------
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
    ch.setUint32(16, crc, true); ch.setUint32(20, size, true);
    ch.setUint32(24, size, true); ch.setUint16(28, name.length, true); ch.setUint32(42, offset, true);
    central.push(Buffer.from(ch.buffer), Buffer.from(name)); offset += 30 + name.length + size;
  }
  const cdSize = central.reduce((a, c) => a + c.length, 0);
  const end = new DataView(new ArrayBuffer(22));
  end.setUint32(0, 0x06054b50, true); end.setUint16(8, files.length, true); end.setUint16(10, files.length, true);
  end.setUint32(12, cdSize, true); end.setUint32(16, offset, true);
  return Buffer.concat([...chunks, ...central, Buffer.from(end.buffer)]);
}

const TS = '2026-01-01T00:00:00.000Z';
// attIds = 篇目引用块引用的附件（attrs.fileId，形状同
// probe_attachment_open / probe_dualwrite_drift 夹具）。
const memoOf = (id, title, text, attIds = []) => ({
  id, title, pinned: false, createdAt: TS, updatedAt: TS,
  doc: [
    { id: id + '-p1', type: 'paragraph', children: [{ text }] },
    ...attIds.map((attId) => ({
      id: id + '-a-' + attId, type: 'attachment',
      attrs: { fileId: attId }, name: attId + '.bin',
      status: 'done', image: false,
    })),
  ],
});
// 相同篇在存量包与合并包同对象复用（引用块一致，仍判
// 相同跳过）；新增篇引 att-new，合并后三附件皆被引用。
const SAME = memoOf('mg-same', '合并相同篇', '相同篇正文', ['att-shared', 'att-same']);
const CONFLICT_CUR = memoOf('mg-conflict', '合并冲突篇', '现库冲突正文');
const CONFLICT_BAK = memoOf('mg-conflict', '合并冲突篇', '备份冲突正文');
const KEEP = memoOf('mg-keep', '合并保留篇', '保留篇正文');
const NEW = memoOf('mg-new', '合并新增篇', '新增篇正文', ['att-new']);
const GATE_NEW = memoOf('mg-gate-new', '覆盖门新增篇', '不应落库正文');

const manifestOf = (ids) => JSON.stringify({
  version: 1,
  attachments: Object.fromEntries(ids.map((id) => [id, { name: id + '.bin', type: 'application/octet-stream' }])),
});
const pkgZip = (memos, attIds, attEntries) => zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos, avatars: {} }) },
  { name: 'manifest.json', data: manifestOf(attIds) },
  ...attEntries.map(([id, data]) => ({ name: 'attachments/' + id, data })),
]);

// ① 存量包：att-shared 现库字节 CUR、att-same 字节 SAME。
const stockZip = pkgZip(
  [SAME, CONFLICT_CUR, KEEP],
  ['att-shared', 'att-same'],
  [['att-shared', 'CUR-BYTES'], ['att-same', 'SAME-BYTES']],
);
// ② 合并包：att-shared 异字节（应保留现库）、att-same
//    同字节（去重）、att-new 新增（并入）。
const mergeZip = pkgZip(
  [SAME, CONFLICT_BAK, NEW],
  ['att-shared', 'att-same', 'att-new'],
  [['att-shared', 'BAK-BYTES-DIFFERENT'], ['att-same', 'SAME-BYTES'], ['att-new', 'NEW-BYTES']],
);
// ④ 缺附件包：声明 att-missing 无条目（att-new 有条目，
//    部分缺口），带新增篇——拒包时一篇都不许落。
const gateZip = pkgZip(
  [GATE_NEW],
  ['att-new', 'att-missing'],
  [['att-new', 'NEW-BYTES']],
);

// ---------- 存储回读（IDB 双写镜像面） ----------
// 回 { memos: [{id,title,body}] 按 id 排序, atts: {id:字节串},
//      manifest: 原文 }；指纹 = 三者规范 JSON。
const readLibrary = (page) => page.evaluate(async () => {
  const db = await new Promise((res, rej) => {
    const r = indexedDB.open('moment-web');
    r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error);
  });
  const getAll = (store) => new Promise((res) => {
    if (!db.objectStoreNames.contains(store)) return res([]);
    const rq = db.transaction(store, 'readonly').objectStore(store).getAll();
    const kq = db.transaction(store, 'readonly').objectStore(store).getAllKeys();
    let vals; let keys;
    rq.onsuccess = () => { vals = rq.result; if (keys) res(keys.map((k, i) => [String(k), vals[i]])); };
    kq.onsuccess = () => { keys = kq.result; if (vals) res(keys.map((k, i) => [String(k), vals[i]])); };
    rq.onerror = kq.onerror = () => res([]);
  });
  const bodyOf = (m) => (m.doc || []).map((n) =>
    (n.children || []).map((c) => c.text || '').join('') + (n.text || '')).join('|');
  let memos = (await getAll('memos')).map(([, v]) => {
    const m = typeof v === 'string' ? JSON.parse(v) : v;
    return { id: m.id, title: m.title || '', body: bodyOf(m) };
  });
  const kv = Object.fromEntries(await getAll('kv'));
  if (!memos.length && kv.memos_json) {
    const data = JSON.parse(kv.memos_json);
    memos = (Array.isArray(data) ? data : data.memos || [])
      .map((m) => ({ id: m.id, title: m.title || '', body: bodyOf(m) }));
  }
  memos.sort((a, b) => a.id.localeCompare(b.id));
  const atts = {};
  for (const [k, v] of await getAll('attachments')) {
    const bytes = v instanceof Uint8Array ? v : new Uint8Array(v);
    atts[k] = new TextDecoder().decode(bytes);
  }
  return { memos, atts, manifest: kv.manifest_raw || '' };
});
const fingerprint = (lib) => JSON.stringify({
  memos: lib.memos,
  atts: Object.fromEntries(Object.entries(lib.atts).sort()),
  manifest: lib.manifest,
});
// 等落盘稳定：连续两读指纹相同才收（双写镜像异步收敛）。
async function readSettled(page, timeoutMs = 20000) {
  const t0 = Date.now();
  let prev = null;
  while (Date.now() - t0 < timeoutMs) {
    const cur = await readLibrary(page);
    if (prev && fingerprint(cur) === fingerprint(prev)) return cur;
    prev = cur;
    await page.waitForTimeout(700);
  }
  return prev;
}

// ---------- 页面驱动 ----------
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));

async function bootList() {
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 30000 });
  await page.waitForFunction(() => !document.getElementById('mn-splash'), null,
    { timeout: 15000, polling: 100 }).catch(() => {});
  await page.waitForTimeout(600);
}
async function openBackup() {
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 10000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 10000 });
  await page.waitForTimeout(500);
}
const listTexts = () => page.$$eval('.list-item', (els) => els.map((e) => e.innerText));
// 列表可能虚拟渲染：滚动收集全量篇目（以整行文本去重，
// 首行是日期、不可作键）。
async function collectListTexts() {
  // 旧月份分组默认折叠（「▼ 展开 N 条」），先展开再收集。
  const expand = page.locator('text=/展开 \\d+ 条/');
  if (await expand.count()) {
    await expand.first().click().catch(() => {});
    await page.waitForTimeout(600);
  }
  const seen = new Set();
  for (let i = 0; i < 12; i++) {
    for (const t of await listTexts()) seen.add(t);
    await page.mouse.wheel(0, 700);
    await page.waitForTimeout(350);
  }
  for (const t of await listTexts()) seen.add(t);
  if (process.env.MG_DEBUG) {
    L('DEBUG body:', (await page.evaluate(() => document.body.innerText)).slice(0, 800));
    L('DEBUG scrollables:', await page.evaluate(() =>
      [...document.querySelectorAll('*')]
        .filter((e) => e.scrollHeight > e.clientHeight + 50)
        .map((e) => e.className + ' ' + e.clientHeight + '/' + e.scrollHeight).slice(0, 10)));
  }
  return [...seen];
}
async function feedZip(zip, name) {
  await page.setInputFiles('#file-import', { name, mimeType: 'application/zip', buffer: zip });
}
async function waitToast(substr, timeout = 20000) {
  await page.waitForFunction(
    (s) => document.querySelector('.backup-toast')?.innerText.includes(s),
    substr, { timeout });
  return page.locator('.backup-toast').innerText();
}

// ---------- ① 替换导入种存量 ----------
await bootList();
await openBackup();
await feedZip(stockZip, 'mg_stock.zip');
await page.waitForSelector('.backup-modal', { timeout: 10000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
const toast1 = await waitToast('已导入');
ok('① 替换导入 toast 报 3 篇 2 附件', /3/.test(toast1) && /2/.test(toast1), toast1.trim());
let lib = await readSettled(page);
ok('① 存储回读篇集恰为存量 3 篇',
  JSON.stringify(lib.memos.map((m) => m.id)) === JSON.stringify(['mg-conflict', 'mg-keep', 'mg-same']),
  JSON.stringify(lib.memos.map((m) => m.id)));
ok('① 存储回读附件字节为现库版',
  lib.atts['att-shared'] === 'CUR-BYTES' && lib.atts['att-same'] === 'SAME-BYTES',
  JSON.stringify(lib.atts));

// ---------- ② 合并导入 ----------
await feedZip(mergeZip, 'mg_merge.zip');
await page.waitForSelector('.backup-modal', { timeout: 10000 });
const modalMsg = await page.locator('.backup-modal-msg').innerText();
ok('② 预览摘要：1 新增 / 1 相同 / 1 冲突',
  modalMsg.includes('1 篇新备忘') && modalMsg.includes('1 篇相同跳过') && modalMsg.includes('1 篇冲突'),
  modalMsg.trim());
const conflictItems = await page.locator('.merge-conflict-item').allInnerTexts();
ok('② 预览冲突清单点名冲突篇',
  conflictItems.length === 1 && conflictItems[0].includes('合并冲突篇'),
  JSON.stringify(conflictItems));
await page.click('.backup-modal .backup-btn.primary:has-text("合并导入")');
const toast2 = await waitToast('已合并');
ok('② 合并 toast：新增 1 · 副本 1 · 附件 1',
  toast2.includes('新增 1 篇') && toast2.includes('副本 1 篇') && toast2.includes('附件 1 个'),
  toast2.trim());
lib = await readSettled(page);
const byId = Object.fromEntries(lib.memos.map((m) => [m.id, m]));
const copy = lib.memos.find((m) => /^mg-conflict-bak-[0-9a-f]{16}$/.test(m.id));
ok('② 存储回读共 5 篇（存量 3 + 新增 + 副本）', lib.memos.length === 5,
  JSON.stringify(lib.memos.map((m) => m.id)));
ok('② 新增篇原样并入', byId['mg-new']?.body.includes('新增篇正文') === true);
ok('② 相同篇不动', byId['mg-same']?.body.includes('相同篇正文') === true);
ok('② 冲突篇现库版保留', byId['mg-conflict']?.body.includes('现库冲突正文') === true
  && byId['mg-conflict']?.title === '合并冲突篇');
ok('② 冲突副本并入：备份正文 + 来源标记标题',
  !!copy && copy.body.includes('备份冲突正文') && copy.title === '合并冲突篇（来自备份）',
  JSON.stringify(copy || null));
ok('② 保留篇未被合并触碰', byId['mg-keep']?.body.includes('保留篇正文') === true);
ok('② 同 id 异字节附件保留现库字节', lib.atts['att-shared'] === 'CUR-BYTES', lib.atts['att-shared']);
ok('② 同字节附件去重仍在', lib.atts['att-same'] === 'SAME-BYTES', lib.atts['att-same']);
ok('② 新增附件字节并入', lib.atts['att-new'] === 'NEW-BYTES', lib.atts['att-new']);
ok('② manifest 登记新增附件且保留存量条目',
  lib.manifest.includes('att-new') && lib.manifest.includes('att-shared') && lib.manifest.includes('att-same'),
  lib.manifest.slice(0, 160));
const fpAfterMerge = fingerprint(lib);

// DOM 篇目（冷启重载 = SQLite/IDB 落盘后真实加载面）
await bootList();
// 列表含「新建笔记」占位行，只计夹具篇目行。
const texts2 = (await collectListTexts()).filter((x) => x.includes('合并'));
ok('② 冷启列表 DOM 恰 5 篇', texts2.length === 5, 'n=' + texts2.length);
for (const t of ['合并相同篇', '合并保留篇', '合并新增篇', '合并冲突篇（来自备份）']) {
  ok('② 冷启列表含「' + t + '」', texts2.some((x) => x.includes(t)));
}
ok('② 冷启列表冲突原篇与副本并列（原篇标题独立成行）',
  texts2.filter((x) => x.includes('合并冲突篇')).length === 2);

// ---------- ③ 二次合并导入幂等 ----------
await openBackup();
await feedZip(mergeZip, 'mg_merge.zip');
await page.waitForSelector('.backup-modal', { timeout: 10000 });
const modalMsg3 = await page.locator('.backup-modal-msg').innerText();
ok('③ 二次预览：0 新增 / 0 冲突（副本已合并命中）',
  modalMsg3.includes('0 篇新备忘') && modalMsg3.includes('0 篇冲突'),
  modalMsg3.trim());
ok('③ 二次预览无冲突清单', (await page.locator('.merge-conflict-item').count()) === 0);
await page.click('.backup-modal .backup-btn.primary:has-text("合并导入")');
const toast3 = await waitToast('已合并');
ok('③ 二次合并 toast 全零', toast3.includes('新增 0 篇') && toast3.includes('副本 0 篇')
  && toast3.includes('附件 0 个'), toast3.trim());
lib = await readSettled(page);
ok('③ 二次导入库指纹零变化', fingerprint(lib) === fpAfterMerge);

// ---------- ④ 缺附件覆盖门 ----------
const fpBeforeGate = fingerprint(lib);
await feedZip(gateZip, 'mg_gate_missing.zip');
const toast4 = await waitToast('附件不完整');
ok('④ 缺附件包 toast 报附件不完整', toast4.includes('导入失败'), toast4.trim());
await page.waitForTimeout(800);
ok('④ 缺附件包无确认弹窗', (await page.locator('.backup-modal').count()) === 0);
lib = await readSettled(page);
ok('④ 拒包后库指纹零变化', fingerprint(lib) === fpBeforeGate);
ok('④ 拒包新增篇未落库', !lib.memos.some((m) => m.id === 'mg-gate-new'));
const backupText = await page.evaluate(() => document.body.innerText);
ok('④ 备份页历史记导入失败', backupText.includes('导入失败'));
await bootList();
const texts4 = (await collectListTexts()).filter((x) => x.includes('合并') || x.includes('覆盖门'));
ok('④ 冷启列表仍 5 篇且无覆盖门新增篇',
  texts4.length === 5 && !texts4.some((x) => x.includes('覆盖门新增篇')),
  'n=' + texts4.length);

await browser.close();
if (server) server.close();
L(`asserts=${asserts} ` + (fails === 0 ? 'ALL PASS' : `FAILURES: ${fails}`));
process.exit(fails === 0 ? 0 : 1);

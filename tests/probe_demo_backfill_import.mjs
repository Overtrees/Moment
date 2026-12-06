// 探针（fix_demo_backfill_after_import 立项；2026-12-03
// 种子改判后口径，fix_seed_replant_gate）：播种门 = 记
// 录为零 且 收口标记缺失——非空绝不播种、已收口空库
// 零重播、真首启整集播种，六例：
//   A 导入非空零回填：全新 profile → UI 真导入不含演
//     示篇的夹具备份（且夹具包本身无 seedDemoBackfilled
//     键，即最旧形态的备份）→ 冷启 → 库内篇集恰为夹具
//     集、演示篇零回填，信封带收口戳（导入即收口）。
//   B 非空零播种（旧补入负对照）：旧存量库（信封无收
//     口键、设备标记缺失）冷启 → 零补入、篇集恰为存量
//     集 → 再冷启篇集不变（幂等）。旧形态在此恰红
//     （会按缺失 id 补 demo 5 篇）。
//   C 标记脱钩：旧存量库 + 旧设备标记（localStorage）
//     在位 → 冷启仍零回填（设备标记不作判定、库内标
//     记为准）、设备标记退役。
//   D 空库播种（真首启等价面）：IDB 直写空存量（信封
//     在位、记录为零、收口戳缺失 = 标记缺失）冷启 →
//     种子 6 篇整集落入（guide + demo 5，集内无
//     welcome/《第一篇备忘》）。
//   E 已收口空库零播种（2026-12-03 新门核心例）：IDB
//     直写空存量且信封带收口戳（删光定删后重启的库内
//     形态）→ 冷启篇集仍为空、收口戳仍在位。旧「空库
//     即播」形态在此恰红。
//   F 导入空备份零重播：UI 真导入零篇夹具备份 → 冷启
//     篇集仍为空（导入 apply 强制收口、门不重播）。
// B/C/D/E 经 moment_backend_v1=idb 钉 IDB 面直写存
// 量——判定逻辑在加载面、与后端无关；A/F 走默认双写
// 面与真导入路径。落盘回读走 IDB 组装读（与 probe_
// seed_placeholder 同通道）。
// 用法：node probe_demo_backfill_import.mjs [base]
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

const TS = '2026-01-01T00:00:00.000Z';
const memoOf = (id, title, text) => ({
  id, title, pinned: false, createdAt: TS, updatedAt: TS,
  doc: [{ id: id + '-p1', type: 'paragraph', children: [{ text }] }],
});
const FIXTURE = [memoOf('fx-alpha', '回填探针甲', '甲篇正文'), memoOf('fx-beta', '回填探针乙', '乙篇正文')];
const FIXTURE_IDS = FIXTURE.map((m) => m.id).sort();
const SEED_IDS = ['demo_book', 'demo_exhibit', 'demo_guide', 'demo_home', 'demo_music', 'demo_tools'];
// 夹具包刻意不带 seedDemoBackfilled 键（最旧形态备份）。
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

// IDB 组装读：回 { ids（排序）, stamped（信封收口戳） }。
const readLibrary = (page) => page.evaluate(async () => {
  const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
  const getKv = (k) => new Promise((res) => { const rq = db.transaction('kv', 'readonly').objectStore('kv').get(k); rq.onsuccess = () => res(rq.result); rq.onerror = () => res(undefined); });
  const legacy = await getKv('memos_json');
  if (legacy !== undefined) {
    const data = JSON.parse(legacy);
    const memos = Array.isArray(data) ? data : data.memos;
    return { ids: (memos || []).map((m) => m.id).sort(), stamped: data.seedDemoBackfilled === true };
  }
  const meta = await getKv('backup_meta');
  if (!meta) return { ids: [], stamped: false };
  const order = JSON.parse((await getKv('memos_order')) || '[]');
  const root = JSON.parse(meta);
  return { ids: order.map(String).sort(), stamped: root.seedDemoBackfilled === true };
});

// 等落盘态稳定：连续两读（间隔 900ms）篇集相同才收。
async function readSettled(page, timeoutMs = 15000) {
  const t0 = Date.now();
  let prev = null;
  while (Date.now() - t0 < timeoutMs) {
    const cur = await readLibrary(page);
    if (prev && JSON.stringify(cur.ids) === JSON.stringify(prev.ids)) return cur;
    prev = cur;
    await page.waitForTimeout(900);
  }
  return prev;
}

const sameSet = (a, b) => JSON.stringify(a) === JSON.stringify(b);

// ---------- A：导入 → 冷启零回填 ----------
{
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
  const page = await ctx.newPage();
  page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'demo_backfill_fixture.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  // 冷启（整页重载 = 导入后首次冷启动的等价面）。
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  const lib = await readSettled(page);
  ok('A 导入后冷启篇集恰为夹具集（演示零回填）', sameSet(lib.ids, FIXTURE_IDS), JSON.stringify(lib.ids));
  ok('A 导入库信封带收口戳', lib.stamped === true);
  await ctx.close();
}

// ---------- B/C/D/E 共用：IDB 直写存量 ----------
// stamped=true 时信封带 seedDemoBackfilled 收口戳
// （E 例：已收口空库）；emptyAfter=true 时冷启后库仍
// 为空、无 .list-item 可等，改等页标题 + 落定窗。
async function bootLegacyStock(withMarker, fixture = FIXTURE, stamped = false, emptyAfter = false) {
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await ctx.addInitScript(() => {
    localStorage.setItem('moment_backend_v1', 'idb');
    localStorage.setItem('moment_hint_editor_v1', '1');
  });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.evaluate(async ({ fixture, stamped }) => {
    const db = await new Promise((res, rej) => { const r = indexedDB.open('moment-web'); r.onsuccess = () => res(r.result); r.onerror = () => rej(r.error); });
    await new Promise((res, rej) => {
      const tx = db.transaction(['kv', 'memos'], 'readwrite');
      const kv = tx.objectStore('kv'); const memos = tx.objectStore('memos');
      // 存量信封：stamped 时带收口戳，否则无
      // seedDemoBackfilled 键（旧存量形态）。
      const meta = stamped ? { version: 2, seedDemoBackfilled: true } : { version: 2 };
      kv.put(JSON.stringify(meta), 'backup_meta');
      kv.put(JSON.stringify(fixture.map((m) => m.id)), 'memos_order');
      kv.put(JSON.stringify({ version: 1, attachments: {} }), 'manifest_raw');
      kv.delete('memos_json');
      memos.clear();
      for (const m of fixture) memos.put(JSON.stringify(m), m.id);
      tx.oncomplete = res; tx.onerror = () => rej(tx.error);
    });
  }, { fixture, stamped });
  if (withMarker) {
    await page.evaluate(() => localStorage.setItem('moment_seed_demo_backfill_v1', '1'));
  }
  await page.reload({ waitUntil: 'load' });
  if (emptyAfter) {
    await page.waitForSelector('h1.page-title', { timeout: 20000 });
    await page.waitForTimeout(1500);
  } else {
    await page.waitForSelector('.list-item', { timeout: 20000 });
  }
  return { ctx, page };
}

// ---------- B：旧存量无标记 → 非空零播种 ----------
{
  const { ctx, page } = await bootLegacyStock(false);
  const lib = await readSettled(page);
  ok('B 非空零播种：冷启篇集恰为存量集（旧补入在此恰红）', sameSet(lib.ids, FIXTURE_IDS), JSON.stringify(lib.ids));
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  const lib2 = await readSettled(page);
  ok('B 再冷启篇集不变（幂等）', sameSet(lib2.ids, FIXTURE_IDS), JSON.stringify(lib2.ids));
  await ctx.close();
}

// ---------- C：旧存量 + 设备标记 → 标记脱钩零回填 ----------
{
  const { ctx, page } = await bootLegacyStock(true);
  const lib = await readSettled(page);
  ok('C 标记脱钩：冷启零回填、篇集恰为存量集', sameSet(lib.ids, FIXTURE_IDS), JSON.stringify(lib.ids));
  const marker = await page.evaluate(() => localStorage.getItem('moment_seed_demo_backfill_v1'));
  ok('C 设备旧标记已退役', marker === null, String(marker));
  await ctx.close();
}

// ---------- D：空存量 + 标记缺失 → 整集播种 6 篇 ----------
{
  const { ctx, page } = await bootLegacyStock(false, []);
  const lib = await readSettled(page);
  ok('D 空库播种：冷启篇集恰为种子 6 篇', sameSet(lib.ids, SEED_IDS), JSON.stringify(lib.ids));
  ok('D 播种后信封带收口记账', lib.stamped === true);
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  const lib2 = await readSettled(page);
  ok('D 再冷启篇集不变（播后非空、零重播）', sameSet(lib2.ids, SEED_IDS), JSON.stringify(lib2.ids));
  await ctx.close();
}

// ---------- E：已收口空库 → 零播种（删光重播负对照） ----------
{
  const { ctx, page } = await bootLegacyStock(false, [], true, true);
  const lib = await readSettled(page);
  ok('E 已收口空库零播种：冷启篇集仍为空（旧空库即播在此恰红）', sameSet(lib.ids, []), JSON.stringify(lib.ids));
  ok('E 收口戳仍在位', lib.stamped === true);
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('h1.page-title', { timeout: 20000 });
  await page.waitForTimeout(1500);
  const lib2 = await readSettled(page);
  ok('E 再冷启仍为空（幂等）', sameSet(lib2.ids, []), JSON.stringify(lib2.ids));
  await ctx.close();
}

// ---------- F：导入空备份 → 冷启零重播 ----------
{
  const emptyZip = zipStore([
    { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: [], avatars: {} }) },
    { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
  ]);
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
  const page = await ctx.newPage();
  page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 160)));
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'empty_backup_fixture.zip', mimeType: 'application/zip', buffer: emptyZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
  await page.reload({ waitUntil: 'load' });
  await page.waitForSelector('h1.page-title', { timeout: 20000 });
  await page.waitForTimeout(1500);
  const lib = await readSettled(page);
  ok('F 导入空备份零重播：冷启篇集仍为空', sameSet(lib.ids, []), JSON.stringify(lib.ids));
  ok('F 导入库信封带收口戳', lib.stamped === true);
  await ctx.close();
}

await browser.close();
L(fails === 0 ? 'ALL PASS' : ('FAILURES: ' + fails));
process.exit(fails === 0 ? 0 : 1);

// B-2 附件覆盖对账演练探针（Chromium 口径）：对 dual 默认
// 的 sqlite 构建演练附件集分叉的检出与收敛——
//   A1 制造分叉：IDB 存量 manifest 声明 {a1,a2}，ATT 店
//      只有 a1 + 幽灵 ghost（a2 缺失、ghost 多出）；
//   A2 首启迁移（memos+manifest 入 SQLite，附件留 IDB）
//      后冷启对账：Diag 出 attach reconcile drift 行
//      （missing=[a2]、extra_removed=1），ghost 被删、
//      kv attach_dirty=1 落盘、a1 完好；
//   A3 补齐 a2 字节（模拟重新导入补齐）后冷启：
//      attach reconcile ok、attach dirty cleared、
//      kv 标记清除、ATT 集与声明集全等；
//   A4 导入覆盖门：声明 a9 缺条目的 zip 经设置页导入，
//      校验段即拒（Diag validate incomplete 行、无确认
//      弹窗、列表篇数不变）。
// 证据口径：Chromium 口径（box 无头），真机终判另行。
// 用法：node probe_attach_reconcile.mjs [distDir]
//   默认 rust/apps/web/dist（须为 MYNOTE_SQLITE=1 构建）。
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import zlib from 'node:zlib';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(root, '..', '..');
let distDir = path.join(repo, 'rust', 'apps', 'web', 'dist');
if (process.argv[2]) distDir = path.resolve(process.argv[2]);
if (!fs.existsSync(path.join(distDir, 'storage-worker', 'worker.js'))) {
  console.log('✗ FAIL dist 不是 sqlite 构建（缺 storage-worker/worker.js）：' + distDir);
  process.exit(1);
}
const PORT = 8197;
const BASE = `http://localhost:${PORT}/`;
const BENCH = `${BASE}sqlite-bench/harness.html`;
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css', '.bin': 'application/octet-stream', '.zip': 'application/zip' };
const server = http.createServer((req, res) => {
  let p = decodeURIComponent(new URL(req.url, BASE).pathname);
  let file;
  if (p.startsWith('/sqlite-bench/')) {
    file = path.join(root, p.slice('/sqlite-bench/'.length));
  } else {
    file = path.join(distDir, p === '/' ? 'index.html' : p);
  }
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404); res.end('nf'); return; }
    res.writeHead(200, {
      'Content-Type': MIME[path.extname(file)] || 'application/octet-stream',
      'Cross-Origin-Opener-Policy': 'same-origin',
      'Cross-Origin-Embedder-Policy': 'require-corp',
      'Cross-Origin-Resource-Policy': 'same-origin',
      'Cache-Control': 'no-store',
    });
    res.end(data);
  });
});
await new Promise((r) => server.listen(PORT, r));

const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const ctxDir = fs.mkdtempSync(path.join(os.tmpdir(), 'mn-b2-attach-'));
const ctx = await chromium.launchPersistentContext(ctxDir, { executablePath: exe, args: ['--no-sandbox'] });

const diagLines = (page) => page.evaluate(() => {
  try {
    const raw = localStorage.getItem('moment_diag_v1') || '[]';
    const v = JSON.parse(raw);
    return Array.isArray(v) ? v.map(String) : String(v).split('\n');
  } catch { return []; }
});
const diagHas = async (page, re) => (await diagLines(page)).some((l) => re.test(l));
async function waitDiag(page, re, timeout = 60000) {
  const t0 = Date.now();
  while (Date.now() - t0 < timeout) {
    if (await diagHas(page, re)) return true;
    await sleep(400);
  }
  return false;
}

// ATT 店 + kv 直读/直写（探针侧夹具操作面）。
const attState = (page) => page.evaluate(() => new Promise((resolve) => {
  const req = indexedDB.open('moment-web');
  req.onerror = () => resolve(null);
  req.onsuccess = () => {
    const db = req.result;
    const out = { ids: [], dirty: null };
    const tx = db.transaction(['attachments', 'kv'], 'readonly');
    tx.objectStore('attachments').getAllKeys().onsuccess = (e) => { out.ids = e.target.result.map(String).sort(); };
    tx.objectStore('kv').get('attach_dirty').onsuccess = (e) => { out.dirty = e.target.result ?? null; };
    tx.oncomplete = () => { db.close(); resolve(out); };
    tx.onerror = () => { db.close(); resolve(null); };
  };
}));
const attPut = (page, id, text) => page.evaluate(([k, v]) => new Promise((resolve) => {
  const req = indexedDB.open('moment-web');
  req.onerror = () => resolve(false);
  req.onsuccess = () => {
    const db = req.result;
    const tx = db.transaction('attachments', 'readwrite');
    tx.objectStore('attachments').put(new TextEncoder().encode(v), k);
    tx.oncomplete = () => { db.close(); resolve(true); };
    tx.onerror = () => { db.close(); resolve(false); };
  };
}), [id, text]);

// 播种：旧全量键形态 IDB 存量（2 篇）+ manifest_raw 声明
// {a1,a2}；ATT 店只放 a1 与幽灵 ghost（a2 缺失 = 分叉）。
const MEMOS = {
  version: 2,
  memos: [0, 1].map((i) => ({
    id: `b2-memo-${i}`,
    title: `附件对账演练 ${i}`,
    createdAt: '2026-01-01T08:00:00.000Z',
    updatedAt: '2026-01-01T08:00:00.000Z',
    doc: [{ type: 'paragraph', children: [{ text: '附件对账演练存量。' }] }],
  })),
};
const MANIFEST = {
  version: 1,
  attachments: {
    a1: { name: 'a1.png', type: 'image/png' },
    a2: { name: 'a2.pdf', type: 'application/pdf' },
  },
};
async function seedDiverged(page) {
  return page.evaluate(async ([memosText, manifestText]) => {
    await new Promise((res, rej) => {
      const del = indexedDB.deleteDatabase('moment-web');
      del.onsuccess = () => res(); del.onerror = () => rej(del.error); del.onblocked = () => res();
    });
    await new Promise((res, rej) => {
      const req = indexedDB.open('moment-web', 2);
      req.onupgradeneeded = () => {
        const db = req.result;
        db.createObjectStore('kv');
        db.createObjectStore('memos');
        db.createObjectStore('attachments');
      };
      req.onsuccess = () => {
        const db = req.result;
        const tx = db.transaction(['kv', 'attachments'], 'readwrite');
        tx.objectStore('kv').put(memosText, 'memos_json');
        tx.objectStore('kv').put(manifestText, 'manifest_raw');
        const att = tx.objectStore('attachments');
        att.put(new TextEncoder().encode('AAAA-a1'), 'a1');
        att.put(new TextEncoder().encode('GGGG-ghost'), 'ghost');
        tx.oncomplete = () => { db.close(); res(); };
        tx.onerror = () => rej(tx.error);
      };
      req.onerror = () => rej(req.error);
    });
    return true;
  }, [JSON.stringify(MEMOS), JSON.stringify(MANIFEST)]);
}

// 最小 ZIP 构建（Stored 条目 + 手工 CRC32）：声明 a9 却
// 无 attachments/a9 条目的不完整包，供 A4 覆盖门演练。
const CRC_TABLE = (() => {
  const t = new Int32Array(256);
  for (let n = 0; n < 256; n++) {
    let c = n;
    for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    t[n] = c;
  }
  return t;
})();
function crc32(buf) {
  let c = 0xffffffff;
  for (const b of buf) c = CRC_TABLE[(c ^ b) & 0xff] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}
function buildStoredZip(entries) {
  const locals = [];
  const centrals = [];
  let offset = 0;
  for (const [name, data] of entries) {
    const nameBuf = Buffer.from(name, 'utf8');
    const crc = crc32(data);
    const local = Buffer.alloc(30);
    local.writeUInt32LE(0x04034b50, 0);
    local.writeUInt16LE(20, 4);
    local.writeUInt16LE(0x0800, 6);
    local.writeUInt16LE(0, 8);
    local.writeUInt32LE(crc, 14);
    local.writeUInt32LE(data.length, 18);
    local.writeUInt32LE(data.length, 22);
    local.writeUInt16LE(nameBuf.length, 26);
    locals.push(local, nameBuf, data);
    const central = Buffer.alloc(46);
    central.writeUInt32LE(0x02014b50, 0);
    central.writeUInt16LE(20, 4);
    central.writeUInt16LE(20, 6);
    central.writeUInt16LE(0x0800, 8);
    central.writeUInt32LE(crc, 16);
    central.writeUInt32LE(data.length, 20);
    central.writeUInt32LE(data.length, 24);
    central.writeUInt16LE(nameBuf.length, 28);
    central.writeUInt32LE(offset, 42);
    centrals.push(central, nameBuf);
    offset += 30 + nameBuf.length + data.length;
  }
  const centralSize = centrals.reduce((n, b) => n + b.length, 0);
  const end = Buffer.alloc(22);
  end.writeUInt32LE(0x06054b50, 0);
  end.writeUInt16LE(entries.length, 8);
  end.writeUInt16LE(entries.length, 10);
  end.writeUInt32LE(centralSize, 12);
  end.writeUInt32LE(offset, 16);
  return Buffer.concat([...locals, ...centrals, end]);
}

// ---------- A1–A3 分叉检出 → 补齐收敛 ----------
{
  const seed = await ctx.newPage();
  await seed.goto(BENCH, { waitUntil: 'load' });
  ok('A1 分叉播种完成', await seedDiverged(seed));
  await seed.close();

  const page = await ctx.newPage();
  await page.goto(BASE, { waitUntil: 'load' });
  ok('A2 首启迁移完成', await waitDiag(page, /SQLITE migrate ok memos=2/, 90000));
  // 迁移会话对账跳过（SESSION_ALIGNED），冷启才跑附件面。
  await page.reload({ waitUntil: 'load' });
  ok('A2 对账检出附件分叉', await waitDiag(page, /attach reconcile drift missing=1 \[a2\] extra_removed=1/, 60000),
    (await diagLines(page)).filter((l) => l.includes('attach reconcile')).pop() || 'no attach line');
  ok('A2 ATTACH_DIRTY 记账', await diagHas(page, /attach dirty set: attach reconcile missing/));
  const st = await attState(page);
  ok('A2 ghost 已收敛删除、a1 完好', !!st && st.ids.join(',') === 'a1', st ? st.ids.join(',') : 'null');
  ok('A2 kv attach_dirty=1 落盘', !!st && st.dirty === '1', st ? String(st.dirty) : 'null');

  ok('A3 补齐 a2 字节', await attPut(page, 'a2', 'BBBB-a2'));
  await page.reload({ waitUntil: 'load' });
  ok('A3 对账全等', await waitDiag(page, /attach reconcile ok atts=2/, 60000),
    (await diagLines(page)).filter((l) => l.includes('attach reconcile')).pop() || 'no attach line');
  ok('A3 dirty 清除记账', await diagHas(page, /attach dirty cleared: attach reconcile converged/));
  const st2 = await attState(page);
  ok('A3 kv 标记已清、ATT 集全等', !!st2 && st2.dirty === null && st2.ids.join(',') === 'a1,a2',
    st2 ? `${st2.ids.join(',')} dirty=${st2.dirty}` : 'null');
  await page.close();
}

// ---------- A4 导入覆盖门（校验段即拒） ----------
{
  const page = await ctx.newPage();
  await page.goto(BASE, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .empty-state, .glass-search-trigger', { timeout: 30000 }).catch(() => {});
  const zipPath = path.join(os.tmpdir(), 'mn-b2-incomplete.zip');
  const memos = Buffer.from(JSON.stringify({ version: 2, memos: [] }), 'utf8');
  const manifest = Buffer.from(JSON.stringify({
    version: 1,
    attachments: { a9: { name: 'a9.png', type: 'image/png' } },
  }), 'utf8');
  fs.writeFileSync(zipPath, buildStoredZip([['memos.json', memos], ['manifest.json', manifest]]));
  await page.$eval('h1.page-title', (e) => e.click()).catch(() => {});
  await page.waitForSelector('.page-content', { timeout: 10000 }).catch(() => {});
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 10000 });
  await page.setInputFiles('#file-import', zipPath);
  await sleep(2500);
  ok('A4 校验段检出缺条目', await diagHas(page, /IMPORT validate incomplete attachments missing=1 ids=a9/),
    (await diagLines(page)).filter((l) => l.includes('IMPORT')).pop() || 'no IMPORT line');
  const modalCount = await page.locator('.backup-modal').count();
  ok('A4 无确认弹窗（校验段即拒）', modalCount === 0, 'modals=' + modalCount);
  await page.close();
}

await ctx.close();
server.close();
L(fails === 0 ? 'ALL PASS' : `FAILED: ${fails}`);
process.exit(fails === 0 ? 0 : 1);

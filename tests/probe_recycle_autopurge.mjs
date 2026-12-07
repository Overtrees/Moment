// 专用探针：回收站自动清理 + 容量感知（[218]，P-11 Web 面）。
// 夹具：存续篇（att-keep 2048B）+ 超期篇（删于 31 天前，
// att-old 1500B 独占 + 共享 att-keep）+ 新近篇（删于 1 天
// 前，att-fresh 500B）+ 近期篇（删于 29 天前，无附件）。
// 断言：
//  ① 默认开启动：Diag autopurge check enabled=1 due=1
//     purged=1；盘上超期篇消失、其独占附件 att-old 被回
//     收、共享 att-keep 与新近/近期篇及标记全保留；
//  ② 回收页容量行与实占对账：2 篇 · 占用 500 B（仅新近
//     篇独占 att-fresh；29 天篇无附件计 0）；
//  ③ 页面 toggle 关（2026-12-07 勾选框改绿色 toggle）：
//     偏好落盘 moment_recycle_autopurge_v1=0 + Diag
//     autopurge_toggle -> off 决策行（persisted=1）；
//  ④ 预置关的新上下文启动：Diag enabled=0 due=0 purged=0，
//     超期篇仍在（负对照）。
// 用法：node probe_recycle_autopurge.mjs [distDir]
//   默认 rust/apps/web/dist；自带静态服务（同源种子页）。
import { webkit } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
let distDir = path.join(root, '..', 'rust', 'apps', 'web', 'dist');
if (process.argv[2] && !process.argv[2].startsWith('http')) {
  distDir = path.resolve(process.argv[2]);
}
const PORT = 8171;
const BASE = `http://localhost:${PORT}/`;
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const NOW = Date.now();
const DAY = 86400000;
const iso = (ms) => new Date(ms).toISOString();
const para = (id, text) => ({ type: 'paragraph', id, children: [{ text }] });
const img = (id, fileId) => ({ type: 'image', id, attrs: { fileId } });
const memo = (id, title, deletedAt, doc) => ({
  id, title, pinned: false,
  createdAt: iso(NOW - 86400000), updatedAt: iso(NOW - 3600000),
  ...(deletedAt ? { deletedAt } : {}),
  doc,
});
const FIXTURE = JSON.stringify({
  version: 2,
  memos: [
    memo('keep-1', '存续篇', null, [img('k1', 'att-keep'), para('k2', '保留内容')]),
    memo('old-1', '超期篇', NOW - 31 * DAY, [img('o1', 'att-old'), img('o2', 'att-keep')]),
    memo('fresh-1', '新近篇', NOW - DAY, [img('f1', 'att-fresh')]),
    memo('recent-1', '近期篇', NOW - 29 * DAY, [para('r1', '近期正文')]),
  ],
});
const MANIFEST = JSON.stringify({
  version: 1,
  attachments: {
    'att-keep': { name: 'keep.png', type: 'image/png' },
    'att-old': { name: 'old.png', type: 'image/png' },
    'att-fresh': { name: 'fresh.png', type: 'image/png' },
  },
});

const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css' };
const SEED_HTML = `<!doctype html><meta charset="utf-8"><script>
fetch('/__fixture.json').then((r) => r.text()).then((memos) => {
  const req = indexedDB.open('moment-web', 1);
  req.onupgradeneeded = () => { const db = req.result; db.createObjectStore('kv'); db.createObjectStore('attachments'); };
  req.onsuccess = () => {
    const db = req.result;
    const tx = db.transaction(['kv', 'attachments'], 'readwrite');
    tx.objectStore('kv').put(memos, 'memos_json');
    tx.objectStore('kv').put(${JSON.stringify(MANIFEST)}, 'manifest_raw');
    tx.objectStore('attachments').put(new Uint8Array(2048), 'att-keep');
    tx.objectStore('attachments').put(new Uint8Array(1500), 'att-old');
    tx.objectStore('attachments').put(new Uint8Array(500), 'att-fresh');
    tx.oncomplete = () => {
      localStorage.setItem('moment_seed_demo_backfill_v1', '1');
      if (new URLSearchParams(location.search).has('off')) {
        localStorage.setItem('moment_recycle_autopurge_v1', '0');
      }
      location.replace('/');
    };
  };
});
</script>seeding`;
const server = http.createServer((req, res) => {
  let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
  res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
  res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
  res.setHeader('Cache-Control', 'no-store');
  if (p === '/__seed.html') { res.writeHead(200, { 'Content-Type': 'text/html' }); res.end(SEED_HTML); return; }
  if (p === '/__fixture.json') { res.writeHead(200, { 'Content-Type': 'application/json' }); res.end(FIXTURE); return; }
  if (p === '/') p = '/index.html';
  const fp = path.join(distDir, p);
  if (!fp.startsWith(distDir) || !fs.existsSync(fp) || fs.statSync(fp).isDirectory()) { res.writeHead(404); res.end('nf'); return; }
  res.writeHead(200, { 'Content-Type': MIME[path.extname(fp)] || 'application/octet-stream' });
  fs.createReadStream(fp).pipe(res);
});
await new Promise((r) => server.listen(PORT, r));

const launchCtx = async (tag) => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), tag));
  const ctx = await webkit.launchPersistentContext(dir, {
    viewport: { width: 393, height: 852 },
    hasTouch: true,
    userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Mobile/15E148 Safari/604.1',
  });
  const page = ctx.pages()[0] || (await ctx.newPage());
  return { ctx, page };
};
const readDiag = (page) => page.evaluate(() => {
  try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch { return []; }
}).catch(() => []);
const diagHas = async (page, substr, tries = 30) => {
  for (let i = 0; i < tries; i++) {
    const lines = await readDiag(page);
    if (lines.some((l) => String(l).includes(substr))) return true;
    await sleep(400);
  }
  return false;
};
const readPersisted = (page) => page.evaluate(() => new Promise((resolve) => {
  const req = indexedDB.open('moment-web');
  req.onsuccess = () => {
    const db = req.result;
    const getKv = (k) => new Promise((r2) => { const g = db.transaction('kv', 'readonly').objectStore('kv').get(k); g.onsuccess = () => r2(g.result); g.onerror = () => r2(undefined); });
    (async () => {
      const legacy = await getKv('memos_json');
      if (legacy !== undefined) { resolve(legacy); return; }
      const meta = await getKv('backup_meta');
      if (!meta) { resolve(''); return; }
      const order = JSON.parse((await getKv('memos_order')) || '[]');
      const [vals, ks] = await Promise.all([
        new Promise((r2) => { const g = db.transaction('memos', 'readonly').objectStore('memos').getAll(); g.onsuccess = () => r2(g.result || []); g.onerror = () => r2([]); }),
        new Promise((r2) => { const g = db.transaction('memos', 'readonly').objectStore('memos').getAllKeys(); g.onsuccess = () => r2(g.result || []); g.onerror = () => r2([]); }),
      ]);
      const byId = new Map(ks.map((k, i) => [String(k), vals[i]]));
      const rootObj = JSON.parse(meta);
      rootObj.memos = order.map((id) => byId.get(String(id))).filter((v) => v !== undefined).map((v) => JSON.parse(v));
      resolve(JSON.stringify(rootObj));
    })().catch(() => resolve(''));
  };
  req.onerror = () => resolve('');
})).catch(() => '');
const attKeys = (page) => page.evaluate(() => new Promise((resolve) => {
  const req = indexedDB.open('moment-web');
  req.onsuccess = () => {
    const db = req.result;
    if (!db.objectStoreNames.contains('attachments')) { resolve([]); return; }
    const g = db.transaction('attachments', 'readonly').objectStore('attachments').getAllKeys();
    g.onsuccess = () => resolve(g.result.map(String));
    g.onerror = () => resolve([]);
  };
  req.onerror = () => resolve([]);
})).catch(() => []);

// ── 上下文一：默认开 ────────────────────────────────
{
  const { ctx, page } = await launchCtx('recyclepurge-on-');
  await page.goto(BASE + '__seed.html', { waitUntil: 'load' }).catch(() => {});
  ok('① 启动记 autopurge check enabled=1 due=1 purged=1',
    await diagHas(page, 'autopurge check enabled=1 due=1 purged=1'));
  await page.waitForSelector('.list-item', { timeout: 15000 }).catch(() => {});
  await sleep(800);
  const persisted = JSON.parse((await readPersisted(page)) || '{}');
  const byId = Object.fromEntries((persisted.memos || []).map((m) => [m.id, m]));
  ok('① 超期篇已定删、新近/近期/存续篇保留',
    !byId['old-1'] && !!byId['fresh-1']?.deletedAt && !!byId['recent-1']?.deletedAt && !byId['keep-1']?.deletedAt,
    Object.keys(byId).sort().join(','));
  ok('① 独占附件 att-old 已回收、共享/新近附件保留',
    JSON.stringify((await attKeys(page)).sort()) === JSON.stringify(['att-fresh', 'att-keep']));

  // ② 回收页容量对账
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.backup-card', { timeout: 10000 });
  await sleep(600);
  await page.locator('.set-row', { hasText: '回收页' }).first().click();
  await page.waitForSelector('.recycle-row, .recycle-empty', { timeout: 10000 });
  let capText = '';
  for (let i = 0; i < 25 && !capText.includes('500 B'); i++) {
    const metas = await page.locator('.recycle-capacity').allInnerTexts();
    capText = metas.find((t) => t.includes('B')) || '';
    if (!capText) await sleep(400);
  }
  ok('② 容量行 = 2 篇 · 500 B（与实占对账）', /^\s*2/.test(capText) && capText.includes('500 B'), capText);

  // ③ 页面开关关 → 偏好落盘 + Diag 记行
  await page.locator('.recycle-autopurge-toggle').click();
  await sleep(400);
  const pref = await page.evaluate(() => localStorage.getItem('moment_recycle_autopurge_v1'));
  ok('③ 关开关偏好落盘 = 0', pref === '0', String(pref));
  ok('③ Diag 记 autopurge_toggle -> off persisted=1', await diagHas(page, 'autopurge_toggle -> off', 5) && await diagHas(page, 'persisted=1 reason=user_toggle', 5));
  await ctx.close();
}

// ── 上下文二：预置关（负对照） ──────────────────────
{
  const { ctx, page } = await launchCtx('recyclepurge-off-');
  await page.goto(BASE + '__seed.html?off=1', { waitUntil: 'load' }).catch(() => {});
  ok('④ 预置关启动记 enabled=0 due=0 purged=0',
    await diagHas(page, 'autopurge check enabled=0 due=0 purged=0'));
  await page.waitForSelector('.list-item', { timeout: 15000 }).catch(() => {});
  await sleep(800);
  const persisted = JSON.parse((await readPersisted(page)) || '{}');
  const byId = Object.fromEntries((persisted.memos || []).map((m) => [m.id, m]));
  ok('④ 负对照：超期篇仍在、标记在位',
    !!byId['old-1']?.deletedAt && Object.keys(byId).length === 4,
    Object.keys(byId).sort().join(','));
  ok('④ att-old 未回收', (await attKeys(page)).includes('att-old'));
  await ctx.close();
}

server.close();
L(fails === 0 ? 'PROBE_RECYCLE_AUTOPURGE_PASS' : `PROBE_RECYCLE_AUTOPURGE_FAIL ${fails}`);
process.exit(fails === 0 ? 0 : 1);

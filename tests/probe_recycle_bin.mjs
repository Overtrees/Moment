// 专用探针：回收页全环（feat_web_recycle_bin）。
// IDB 种子一篇存续（带附件 att-keep）+ 三篇待删（回收甲
// 带附件 att-del、回收乙、回收丙，deletedAt 错开），断言：
//  ① 启动零迁移：盘上 4 篇全在、3 篇标记在位（负对照：
//     加载不得到期真删）；列表只见存续篇；
//  ② 设置回收行计数 3 → 回收页行序 = 删除时刻降序
//     （乙、甲、丙），Diag RECYCLE enter n=3；
//  ③ 恢复非最近篇：多选勾选最旧的回收丙 → 恢复 → 回
//     收页剩 2 行、列表回收丙回位（恢复任意一篇）；
//  ④ 多选全套：全选/取消全选翻面、未选时动作钮置灰、
//     全选后批量定删 → 确认底表文案带篇数（2 篇）→
//     确认后行集清空 + 空态、Diag purge_batch n=2；
//  ⑤ 附件回收全环：重载后盘上甲/乙整篇不存在、丙在且
//     无标记、存续篇在；attachments 店 att-del 已摘、
//     att-keep 保留；Diag ATTACH reclaim n=1 ids=att-del。
// 用法：node probe_recycle_bin.mjs [distDir]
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
const PORT = 8169;
const BASE = `http://localhost:${PORT}/`;
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const NOW = Date.now();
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
    memo('bin-a', '回收甲', NOW - 2000, [img('a1', 'att-del'), para('a2', '甲正文')]),
    memo('bin-b', '回收乙', NOW - 1000, [para('b1', '乙正文')]),
    memo('bin-c', '回收丙', NOW - 3000, [para('c1', '丙正文')]),
  ],
});
const MANIFEST = JSON.stringify({
  version: 1,
  attachments: {
    'att-keep': { name: 'keep.png', type: 'image/png' },
    'att-del': { name: 'del.png', type: 'image/png' },
  },
});

const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css' };
const SEED_HTML = `<!doctype html><meta charset="utf-8"><script>
// PW WebKit 无 navigator.storage：钉 idb 避开 dual→OPFS getDirectory 环境通道噪声。
localStorage.setItem('moment_backend_v1', 'idb');
fetch('/__fixture.json').then((r) => r.text()).then((memos) => {
  const req = indexedDB.open('moment-web', 1);
  req.onupgradeneeded = () => { const db = req.result; db.createObjectStore('kv'); db.createObjectStore('attachments'); };
  req.onsuccess = () => {
    const db = req.result;
    const tx = db.transaction(['kv', 'attachments'], 'readwrite');
    tx.objectStore('kv').put(memos, 'memos_json');
    tx.objectStore('kv').put(${JSON.stringify(MANIFEST)}, 'manifest_raw');
    tx.objectStore('attachments').put(new Uint8Array([1, 2, 3]), 'att-keep');
    tx.objectStore('attachments').put(new Uint8Array([4, 5, 6, 7]), 'att-del');
    tx.oncomplete = () => {
      // 抑制 demo 5 条守卫补入（本探针自备库面）：标记
      // 与 app 同键 moment_seed_demo_backfill_v1。
      localStorage.setItem('moment_seed_demo_backfill_v1', '1');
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

const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'recyclebin-'));
const ctx = await webkit.launchPersistentContext(dir, {
  viewport: { width: 393, height: 852 },
  hasTouch: true,
  userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Mobile/15E148 Safari/604.1',
});
const page = ctx.pages()[0] || (await ctx.newPage());
const readDiag = async () => page.evaluate(() => {
  try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch { return []; }
}).catch(() => []);
const diagHas = async (substr, tries = 30) => {
  for (let i = 0; i < tries; i++) {
    const lines = await readDiag();
    if (lines.some((l) => String(l).includes(substr))) return true;
    await sleep(400);
  }
  return false;
};
const readPersisted = () => page.evaluate(() => new Promise((resolve) => {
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
const attKeys = () => page.evaluate(() => new Promise((resolve) => {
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
const rowTitles = async () => page.locator('.recycle-row .item-title-text').allInnerTexts();
// 列表标题读数：文本行标题在 .item-title-text、图文卡
// 标题在 .img-card-title-text（list.rs 两形态），两类
// 都收；「新建笔记」新建卡与文本行同用 .item-title-text
// 类，按文案排除（量法口径，勿把卡面形态误判为缺行）。
const listTitles = async () => {
  const ts = await page.locator('.item-title-text, .img-card-title-text').allInnerTexts();
  return ts.map((t) => t.trim()).filter((t) => t && t !== '新建笔记');
};
const gotoSettings = async () => {
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.backup-card', { timeout: 10000 });
  await sleep(600);
};
const openRecycle = async () => {
  await page.locator('.set-row', { hasText: '回收页' }).first().click();
  await page.waitForSelector('.recycle-row, .recycle-empty', { timeout: 10000 });
  await sleep(500);
};

// ── ① 启动：种子入盘 → 列表只见存续篇、盘上零迁移 ──
await page.goto(BASE + '__seed.html', { waitUntil: 'load' }).catch(() => {});
ok('① 存量加载成功', await diagHas('persisted state applied'));
ok('① Diag 记 recycle bin holds 3', await diagHas('recycle bin holds 3 memos on load'));
await page.waitForSelector('.list-item', { timeout: 15000 }).catch(() => {});
await sleep(800);
{
  const titles = await listTitles();
  ok('① 列表只见存续篇', titles.includes('存续篇') && !titles.some((t) => t.startsWith('回收')), titles.join(','));
  const persisted = JSON.parse((await readPersisted()) || '{}');
  const byId = Object.fromEntries((persisted.memos || []).map((m) => [m.id, m]));
  ok('① 负对照：盘上 4 篇全在、3 篇标记在位（加载不真删）',
    Object.keys(byId).length === 4 && !!byId['bin-a']?.deletedAt && !!byId['bin-b']?.deletedAt && !!byId['bin-c']?.deletedAt && !byId['keep-1']?.deletedAt);
  ok('① 附件店两种子都在', JSON.stringify((await attKeys()).sort()) === JSON.stringify(['att-del', 'att-keep']));
}

// ── ② 设置入口计数 + 回收页行序 ─────────────────────
await gotoSettings();
{
  const row = page.locator('.set-row', { hasText: '回收页' }).first();
  ok('② 设置回收行带计数 3', (await row.innerText()).includes('3'), (await row.innerText()).replace(/\n/g, ' '));
}
await openRecycle();
ok('② Diag RECYCLE enter n=3', await diagHas('RECYCLE enter n=3'));
ok('② 行序 = 删除时刻降序（乙、甲、丙）', JSON.stringify(await rowTitles()) === JSON.stringify(['回收乙', '回收甲', '回收丙']), (await rowTitles()).join(','));

// ── ③ 恢复非最近篇（最旧的回收丙） ──────────────────
await page.locator('.editor-fab.right').click();
await sleep(400);
ok('③ Diag select_begin', await diagHas('RECYCLE select_begin n=3'));
ok('③ 未选时恢复钮置灰', await page.locator('.recycle-action-btn.restore').isDisabled());
await page.locator('.recycle-row', { hasText: '回收丙' }).first().click();
await sleep(300);
ok('③ 勾选后恢复钮可用', await page.locator('.recycle-action-btn.restore').isEnabled());
await page.locator('.recycle-action-btn.restore').click();
await sleep(700);
ok('③ Diag restore_batch n=1', await diagHas('RECYCLE restore_batch n=1'));
ok('③ 回收页剩 2 行（乙、甲）', JSON.stringify(await rowTitles()) === JSON.stringify(['回收乙', '回收甲']), (await rowTitles()).join(','));

// ── ④ 全选翻面 + 批量定删（带篇数确认） ─────────────
await page.locator('.editor-fab.right').click();
await sleep(400);
await page.locator('.recycle-head-capsule').click();
await sleep(300);
ok('④ 全选后胶囊翻面为取消全选', (await page.locator('.recycle-head-capsule').innerText()).includes('取消全选'));
ok('④ Diag select_all n=2', await diagHas('RECYCLE select_all n=2'));
await page.locator('.recycle-head-capsule').click();
await sleep(300);
ok('④ 取消全选后胶囊回全选', (await page.locator('.recycle-head-capsule').innerText()).includes('全选'));
ok('④ 取消全选后定删钮置灰', await page.locator('.recycle-action-btn.purge').isDisabled());
await page.locator('.recycle-head-capsule').click();
await sleep(300);
await page.locator('.recycle-action-btn.purge').click();
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await sleep(400);
{
  const modalText = await page.locator('.backup-modal').innerText();
  ok('④ 确认底表带篇数（2 篇）', modalText.includes('已选 2 篇'), modalText.replace(/\n/g, ' '));
}
await page.locator('.backup-modal .backup-btn.danger-solid').click();
await sleep(900);
ok('④ Diag purge_batch n=2', await diagHas('RECYCLE purge_batch n=2'));
ok('④ Diag 定删漏斗行', await diagHas('(purge, recycle bin)'));
ok('④ 定删后空态', (await page.locator('.recycle-empty').count()) === 1);
ok('④ 集空后编辑钮隐藏', (await page.locator('.editor-fab.right').count()) === 0);

// ── ⑤ 重载对账：定删落盘 + 附件回收 ─────────────────
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 15000 }).catch(() => {});
await sleep(1000);
{
  const persisted = JSON.parse((await readPersisted()) || '{}');
  const byId = Object.fromEntries((persisted.memos || []).map((m) => [m.id, m]));
  ok('⑤ 盘上甲/乙整篇不存在', !byId['bin-a'] && !byId['bin-b']);
  ok('⑤ 丙已恢复在盘且无标记', !!byId['bin-c'] && !byId['bin-c'].deletedAt);
  ok('⑤ 存续篇在盘', !!byId['keep-1']);
  const keys = await attKeys();
  ok('⑤ att-del 已回收、att-keep 保留', !keys.includes('att-del') && keys.includes('att-keep'), keys.join(','));
  ok('⑤ Diag ATTACH reclaim n=1 ids=att-del', await diagHas('ATTACH reclaim n=1 ids=att-del'));
  const titles = await listTitles();
  ok('⑤ 列表见存续篇与回收丙', titles.includes('存续篇') && titles.includes('回收丙'), titles.join(','));
}

await ctx.close();
server.close();
L(fails === 0 ? 'ALL PASS' : `${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);

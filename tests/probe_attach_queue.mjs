// 探针（attachq，L1 deploy）：附件写删世代队列行为锁。
// 锁行为不变式，不锁代码/日志：
//  ① 并发双插入（不等待先后触发）：两行/两块/两 fid、
//     字节各自完整、manifest 双登记（整表覆盖丢登记
//     即红——put 入保序队列后 manifest 须新鲜重读）。
//  ② 插入与打字保存并发：附件与新字同落盘，重载双在。
//  ③ 并发插入中杀页：重开收敛后引用⊆字节、字节⊆引用
//     （孤儿回收）、manifest 声明⊆字节（无悬空声明）。
//  ④ 定删回收 delete 失败注入：失败 toast 用户面出现
//     （此前静默吞），字节残留可由下次对账回收（不假
//     报已删）。
// 机制序（屏障不作废保序笔/同键不合并）由 core
// save_gen 转移测试锁，本支锁用户可见终态。
// 用法：node probe_attach_queue.mjs [baseURL|distDir]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
const arg = process.argv[2] || '';
let BASE = arg.startsWith('http') ? arg : null;
let server = null;
if (!BASE) {
  const distDir = arg ? path.resolve(arg)
    : path.join(root, '..', 'rust', 'apps', 'web', 'dist');
  const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css', '.svg': 'image/svg+xml' };
  server = http.createServer((req, res) => {
    let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    if (p === '/') p = '/index.html';
    fs.readFile(path.join(distDir, p), (err, data) => {
      res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
      res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
      res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
      res.setHeader('Cache-Control', 'no-store');
      if (err) { res.statusCode = 404; res.end('nf'); return; }
      res.setHeader('Content-Type', MIME[path.extname(p)] || 'application/octet-stream');
      res.end(data);
    });
  });
  await new Promise((r) => server.listen(0, '127.0.0.1', r));
  BASE = `http://127.0.0.1:${server.address().port}/`;
}

const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: [
    { id: 'aq-memo', title: '附件队列篇', pinned: false, createdAt: TS, updatedAt: TS,
      doc: [para('aq-p1', '队列正文'), para('aq-t', '')] },
    { id: 'aq-bin', title: '待定删篇', pinned: false, createdAt: TS, updatedAt: TS,
      deletedAt: Date.now() - 2000,
      doc: [{ id: 'aq-img', type: 'image', attrs: { fileId: 'att-aq-del' }, children: [] }, para('aq-b1', '定删正文')] },
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {
    'att-aq-del': { name: 'del.png', type: 'image/png' } } }) },
  { name: 'attachments/att-aq-del', data: Buffer.from([4, 5, 6, 7]) },
]);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => {
  localStorage.setItem('moment_hint_editor_v1', '1');
  localStorage.setItem('moment_backend_v1', 'idb');
  const origDel = IDBObjectStore.prototype.delete;
  IDBObjectStore.prototype.delete = function (...a) {
    if (localStorage.getItem('__failAttDelete') === '1' && this.name === 'attachments') {
      throw new DOMException('probe delete fail', 'QuotaExceededError');
    }
    return origDel.apply(this, a);
  };
});
let page = await ctx.newPage();
const pageErrors = [];
const watch = (p) => p.on('pageerror', (e) => pageErrors.push(String(e).slice(0, 160)));
watch(page);

// 存储回读：memos（组装读）+ manifest + 附件键/字节长。
const readStore = () => page.evaluate(() => new Promise((resolve) => {
  const req = indexedDB.open('moment-web');
  req.onsuccess = () => {
    const db = req.result;
    try {
      const names = [...db.objectStoreNames];
      const tx = db.transaction(names, 'readonly');
      const getKv = (key) => new Promise((r2) => { const g = tx.objectStore('kv').get(key); g.onsuccess = () => r2(g.result); g.onerror = () => r2(undefined); });
      const all = (store, m) => new Promise((r2) => { if (!names.includes(store)) { r2([]); return; } const g = tx.objectStore(store)[m](); g.onsuccess = () => r2(g.result || []); g.onerror = () => r2([]); });
      Promise.all([getKv('memos_json'), getKv('backup_meta'), getKv('memos_order'), getKv('manifest_raw'),
        all('memos', 'getAllKeys'), all('memos', 'getAll'), all('attachments', 'getAllKeys'), all('attachments', 'getAll')])
        .then(([legacy, meta, orderRaw, manifestRaw, mks, mvs, aks, avs]) => {
          let memos = null;
          if (meta) {
            const order = JSON.parse(orderRaw || '[]');
            const byId = new Map(mks.map((k, i) => [String(k), mvs[i]]));
            memos = order.map((id) => byId.get(String(id))).filter((v) => v !== undefined).map((v) => JSON.parse(v));
          } else if (legacy) {
            memos = JSON.parse(legacy).memos;
          }
          resolve({
            memos,
            manifest: manifestRaw ? JSON.parse(manifestRaw) : null,
            attKeys: aks.map(String),
            attLens: Object.fromEntries(aks.map((k, i) => [String(k), avs[i]?.size ?? avs[i]?.byteLength ?? avs[i]?.length ?? -1])), // 任务36 Blob 本体 .size，存量双读
          });
        }).catch(() => resolve(null));
    } catch { resolve(null); }
  };
  req.onerror = () => resolve(null);
})).catch(() => null);

const attBlocksOf = (store, id) => {
  const m = store?.memos?.find((x) => x.id === id);
  return (m?.doc || []).filter((b) => b.attrs?.fileId);
};
const refsOf = (store) => {
  const refs = new Set();
  for (const m of store?.memos || []) {
    for (const b of m.doc || []) if (b.attrs?.fileId) refs.add(String(b.attrs.fileId));
  }
  return refs;
};
async function openMemo(id) {
  await page.goto(BASE + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 60000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 60000 }).catch(() => {});
  await page.waitForTimeout(700);
}
async function ensureAttachInput() {
  if (!(await page.$('#file-attach'))) {
    await page.click('.editor-fab.right');
    await page.waitForSelector('#file-attach', { state: 'attached', timeout: 12000 });
    await page.waitForTimeout(400);
  }
}
const txt = (name, body) => ({ name, mimeType: 'text/plain', buffer: Buffer.from(body) });

try {
  // ---- 导入夹具 ----
  await page.goto(BASE, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 15000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
  await page.setInputFiles('#file-import', { name: 'attach_queue.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 15000 });
  await page.click('.backup-modal .backup-btn.danger');
  await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
  ok('夹具导入成功', true);

  // ---- ① 并发双插入 ----
  await openMemo('aq-memo');
  await ensureAttachInput();
  await page.setInputFiles('#file-attach', txt('aq-a.txt', 'alpha-queue'));
  await page.setInputFiles('#file-attach', txt('aq-b.txt', 'beta-queue!!'));
  await page.waitForFunction(
    () => document.querySelectorAll('#editor-root .attachment-file').length === 2,
    null, { timeout: 15000 }).catch(() => {});
  await page.waitForTimeout(1200);
  {
    const store = await readStore();
    const blocks = attBlocksOf(store, 'aq-memo');
    const fids = blocks.map((b) => String(b.attrs.fileId));
    ok('① 并发双插入两块两 fid', blocks.length === 2 && new Set(fids).size === 2, JSON.stringify(fids));
    const manKeys = Object.keys(store?.manifest?.attachments || {});
    ok('① manifest 双登记不丢', fids.every((f) => manKeys.includes(f)), manKeys.join(','));
    const lens = fids.map((f) => store.attLens[f]).sort((a, b) => a - b);
    ok('① 字节各自完整', JSON.stringify(lens) === JSON.stringify([11, 12]), JSON.stringify(lens));
  }

  // ---- ② 插入与打字并发 ----
  await page.setInputFiles('#file-attach', txt('aq-c.txt', 'gamma'));
  await page.click('[data-bid="aq-p1"]');
  await page.waitForTimeout(300);
  await page.keyboard.press('End');
  await page.keyboard.type('并发字');
  await page.waitForTimeout(2000);
  await openMemo('aq-memo');
  {
    const store = await readStore();
    const m = store?.memos?.find((x) => x.id === 'aq-memo');
    const text = (m?.doc || []).find((b) => b.id === 'aq-p1')?.children?.[0]?.text || '';
    const blocks = attBlocksOf(store, 'aq-memo');
    ok('② 打字与附件同落盘（重载双在）',
      text.includes('并发字') && blocks.length === 3,
      `text=${text} blocks=${blocks.length}`);
    const manKeys = Object.keys(store?.manifest?.attachments || {});
    ok('② manifest 三登记齐', blocks.every((b) => manKeys.includes(String(b.attrs.fileId))), manKeys.join(','));
  }

  // ---- ③ 并发插入中杀页 ----
  await ensureAttachInput();
  await page.setInputFiles('#file-attach', txt('aq-d.txt', 'delta-kill'));
  await page.setInputFiles('#file-attach', txt('aq-e.txt', 'epsilon-kill'));
  await page.close().catch(() => {});
  page = await ctx.newPage();
  watch(page);
  await openMemo('aq-memo');
  {
    // 冷启对账回收孤儿：有界轮询收敛，超时由断言判红。
    let store = null;
    const t0 = Date.now();
    while (Date.now() - t0 < 20000) {
      store = await readStore();
      const refs = refsOf(store);
      const keys = new Set(store?.attKeys || []);
      // att-aq-del 属回收集引用，恒在 refs 内。
      if ([...keys].every((k) => refs.has(k))) break;
      await page.waitForTimeout(500);
    }
    const refs = refsOf(store);
    const keys = new Set(store?.attKeys || []);
    const manKeys = Object.keys(store?.manifest?.attachments || {});
    ok('③ 杀页后无悬空引用（引用⊆字节）', [...refs].every((r) => keys.has(r)),
      `refs=${[...refs].join(',')} keys=${[...keys].join(',')}`);
    ok('③ 杀页后无孤儿字节（字节⊆引用）', [...keys].every((k) => refs.has(k)),
      `keys=${[...keys].join(',')} refs=${[...refs].join(',')}`);
    ok('③ manifest 声明⊆字节（无悬空声明）', manKeys.every((k) => keys.has(k)),
      `man=${manKeys.join(',')} keys=${[...keys].join(',')}`);
  }

  // ---- ④ 定删回收 delete 失败用户面 ----
  await page.evaluate(() => localStorage.setItem('__failAttDelete', '1'));
  await page.goto(BASE, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card', { timeout: 30000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 15000 });
  const recycleEntry = page.locator('.set-row', { hasText: '回收站' }).first();
  await recycleEntry.scrollIntoViewIfNeeded();
  await recycleEntry.click();
  await page.waitForSelector('.recycle-card-wrap, .recycle-empty', { timeout: 15000 });
  await page.waitForTimeout(600);
  await page.click('.editor-fab.right');
  await page.waitForTimeout(400);
  await page.locator('.recycle-card-wrap', { hasText: '待定删篇' }).first().click();
  await page.waitForTimeout(300);
  await page.locator('.recycle-action-btn.purge').click();
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.locator('.backup-modal .backup-btn.danger-solid').click();
  const toast = await page.waitForFunction(
    () => !!document.querySelector('.fail-toast'),
    null, { timeout: 10000, polling: 200 }).then(() => true).catch(() => false);
  ok('④ delete 失败投失败 toast（不静默吞）', toast);
  if (toast) {
    const msg = await page.evaluate(() =>
      document.querySelector('.fail-toast')?.textContent.trim() || '');
    ok('④ toast 文案=保存失败口径', msg.includes('保存失败'), msg);
    ok('④ 无诊断浮点残留（.eb-badge 不在 DOM）',
      await page.evaluate(() => !document.querySelector('.eb-badge')));
  }
  await page.waitForTimeout(800);
  {
    const store = await readStore();
    ok('④ 失败字节残留（不假报已删，待对账回收）',
      (store?.attKeys || []).includes('att-aq-del'), (store?.attKeys || []).join(','));
  }
  await page.evaluate(() => localStorage.removeItem('__failAttDelete'));

  ok('全程无 pageerror', pageErrors.length === 0, pageErrors.join(' | ').slice(0, 200));
} finally {
  await ctx.close().catch(() => {});
  await browser.close().catch(() => {});
  if (server) server.close();
}
L(chk.fails === 0 ? 'ALL PASS' : `PROBE FAILURES: ${chk.fails}`);
process.exit(chk.fails === 0 ? 0 : 1);

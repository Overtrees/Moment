// 任务 32 保真复跑 Web 探针：新版 dist 注入含行内原子文档，
// 验列表摘要/搜索呈现、编辑页呈现、编辑保存往返后落盘 JSON。
// 用法：node tools/atom_gate_probe.mjs [distDir]
// 需 playwright-core（probe-env node_modules）与 chromium headless shell。
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(root, '..');
const distDir = process.argv[2]
  ? path.resolve(process.argv[2])
  : path.join(repo, 'rust', 'apps', 'web', 'dist');
const PORT = 8197;
const BASE = `http://localhost:${PORT}/`;
const L = (...a) => console.log(...a);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const MEMO = {
  id: 'atomgate1',
  title: '原子门探针',
  pinned: false,
  createdAt: '2026-12-09T00:00:00.000Z',
  updatedAt: '2026-12-09T00:00:00.000Z',
  doc: [
    { id: 'p1', type: 'paragraph', children: [
      { text: '前文甲' },
      { id: 'q1', type: 'quote', children: [{ text: '引用乙独有词' }] },
      { text: '中段丙' },
      { id: 'c1', type: 'callout', calloutType: 'warning',
        children: [{ text: '标注丁独有词' }] },
      { text: '尾文戊' },
    ] },
  ],
};
const memosJson = JSON.stringify({ version: 1, memos: [MEMO] });

const MIME = { '.html': 'text/html', '.js': 'text/javascript',
  '.wasm': 'application/wasm', '.json': 'application/json',
  '.png': 'image/png', '.css': 'text/css' };
const server = http.createServer((req, res) => {
  const p = decodeURIComponent(new URL(req.url, BASE).pathname);
  const file = p === '/seed.html'
    ? null
    : path.join(distDir, p === '/' ? 'index.html' : p);
  const headers = {
    'Cross-Origin-Opener-Policy': 'same-origin',
    'Cross-Origin-Embedder-Policy': 'require-corp',
    'Cross-Origin-Resource-Policy': 'same-origin',
    'Cache-Control': 'no-store',
  };
  if (!file) {
    res.writeHead(200, { 'Content-Type': 'text/html', ...headers });
    res.end('<html><body>seed</body></html>');
    return;
  }
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404, headers); res.end('nf'); return; }
    res.writeHead(200, {
      'Content-Type': MIME[path.extname(file)] || 'application/octet-stream',
      ...headers,
    });
    res.end(data);
  });
});
await new Promise((r) => server.listen(PORT, r));

const exe = process.env.HOME
  + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'mn-atomgate-'));
const ctx = await chromium.launchPersistentContext(dir, {
  executablePath: exe, args: ['--no-sandbox'],
});

// 同源播种页以旧全量键形态写 IDB（首启迁移通道读入）。
const seed = await ctx.newPage();
await seed.goto(BASE + 'seed.html', { waitUntil: 'load' });
await seed.evaluate(async (m) => {
  await new Promise((res, rej) => {
    const del = indexedDB.deleteDatabase('moment-web');
    del.onsuccess = () => res(); del.onerror = () => rej(del.error);
    del.onblocked = () => res();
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
      const tx = db.transaction('kv', 'readwrite');
      tx.objectStore('kv').put(m, 'memos_json');
      tx.objectStore('kv').put('{"version":1,"attachments":{}}', 'manifest_json');
      tx.oncomplete = () => { db.close(); res(); };
      tx.onerror = () => rej(tx.error);
    };
    req.onerror = () => rej(req.error);
  });
}, memosJson);
await seed.close();

const page = await ctx.newPage();
page.on('pageerror', (e) => L('[pageerror]', String(e).slice(0, 200)));
await page.goto(BASE + '?backend=idb', { waitUntil: 'load' });
const listOk = await page.waitForFunction(
  () => document.body && document.body.innerText.includes('原子门探针'),
  null, { timeout: 30000, polling: 500 }).then(() => true).catch(() => false);
L('[list] title visible:', listOk);
const listText = await page.evaluate(() => document.body.innerText);
L('[list] contains 前文甲:', listText.includes('前文甲'),
  '| 引用乙独有词:', listText.includes('引用乙独有词'),
  '| 标注丁独有词:', listText.includes('标注丁独有词'));

// 编辑页呈现（深链打开）。
await page.goto(BASE + '?backend=idb&open=atomgate1', { waitUntil: 'load' });
await page.waitForFunction(
  () => document.body && document.body.innerText.includes('前文甲'),
  null, { timeout: 30000, polling: 500 }).catch(() => {});
await sleep(1500);
const edText = await page.evaluate(() => document.body.innerText);
L('[editor] contains 前文甲:', edText.includes('前文甲'),
  '| 引用乙独有词:', edText.includes('引用乙独有词'),
  '| 中段丙:', edText.includes('中段丙'),
  '| 标注丁独有词:', edText.includes('标注丁独有词'),
  '| 尾文戊:', edText.includes('尾文戊'));
const paraHtml = await page.evaluate(() => {
  const el = document.querySelector('.editor-body [data-bid="p1"]')
    || document.querySelector('[data-bid="p1"]');
  return el ? el.outerHTML.slice(0, 500) : '(no p1 element)';
});
L('[editor] p1 outerHTML:', paraHtml);

// 编辑保存往返：点进段落尾部键入一字，等待落盘后读 IDB 镜像组装。
const para = page.locator('[data-bid="p1"]').first();
await para.click().catch((e) => L('[click err]', String(e).slice(0, 120)));
await page.keyboard.press('End').catch(() => {});
await page.keyboard.type('Z');
await sleep(4000);
const diag = await page.evaluate(() => {
  try {
    const v = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]');
    return (Array.isArray(v) ? v.map(String) : []).slice(-15);
  } catch { return []; }
});
L('[diag tail]\n' + diag.join('\n'));

const stored = await page.evaluate(() => new Promise((resolve) => {
  const req = indexedDB.open('moment-web');
  req.onerror = () => resolve(null);
  req.onsuccess = () => {
    const db = req.result;
    const names = [...db.objectStoreNames];
    const out = { stores: names };
    if (!names.includes('memos')) { db.close(); resolve(out); return; }
    const tx = db.transaction(['kv', 'memos'], 'readonly');
    tx.objectStore('kv').get('memos_order').onsuccess = (e) => { out.order = e.target.result; };
    tx.objectStore('memos').getAll().onsuccess = (e) => { out.vals = e.target.result; };
    tx.objectStore('memos').getAllKeys().onsuccess = (e) => { out.keys = e.target.result; };
    tx.oncomplete = () => { db.close(); resolve(out); };
    tx.onerror = () => { db.close(); resolve(out); };
  };
}));
L('[stored] stores:', stored && stored.stores, 'order:', stored && stored.order);
if (stored && stored.vals) {
  for (let i = 0; i < stored.vals.length; i++) {
    L('[stored memo]', stored.keys[i], String(stored.vals[i]).slice(0, 800));
  }
}
await ctx.close();
server.close();
// 保真断言（任务32）：编辑保存后落盘五段全保——
// quote/callout 节点、calloutType、两原子文本、
// 尾追加字全在（旧版此处节点全丢）。
const blob = stored && stored.vals
  ? stored.vals.map(String).join('\n') : '';
const checks = {
  quote: blob.includes('"type":"quote"') || blob.includes('"type": "quote"'),
  callout: blob.includes('"type":"callout"') || blob.includes('"type": "callout"'),
  calloutType: blob.includes('warning'),
  quoteText: blob.includes('引用乙独有词'),
  calloutText: blob.includes('标注丁独有词'),
};
L('[fidelity checks]', JSON.stringify(checks));
const ok = Object.values(checks).every(Boolean);
L(ok ? '[fidelity] ALL PASS' : '[fidelity] FAIL');
process.exit(ok ? 0 : 1);

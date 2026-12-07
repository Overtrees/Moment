// 探针（W-b 子任务 C，审计 G5）：杀页恢复在途段。
// 与 probe_char_kill_restore 分工：那支等 save_memo 成功行
// 落盘后才杀页（已落盘恢复）；本支在保存仍在途时杀页——
// 打字/合并/插附件/改标题后不等待任何落盘判据，立即
// page.close（标题场景走导航离开），同 context 新页深链
// 重开。锁行为不变式（不锁时序分支）：恢复结果只能是
// 「完整新态」或「完整旧态」，禁止半篇/重复/块丢失；
// DOM 与 IDB 存储回读（组装读，probe_idb_split 口径）
// 必须一致；附件引用与附件库键集必须双向相等（无孤儿）。
// 标题按设计仅 blur/Enter 提交（title.rs），编辑中杀页
// 回滚旧题为现行口径，本支只锁其原子性并打印分支。
// 实际走哪一分支只打印不判红——在途窗口内两种结局都
// 合法，但若恒为旧态说明保存从未落地，由基线保存守卫
// 与分支打印暴露。Diag 仅辅助定位（save 行计数）。
// 用法：node probe_kill_inflight.mjs [baseURL|distDir]
// 缺省起服归档 ~/workspace/moment-releases/33916704dd。
import { chromium } from 'playwright-core';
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
    : path.join(root, '..', '..', 'moment-releases', '33916704dd');
  const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css', '.svg': 'image/svg+xml' };
  server = http.createServer((req, res) => {
    let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    if (p === '/') p = '/index.html';
    fs.readFile(path.join(distDir, p), (err, data) => {
      res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
      res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
      res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
      if (err) { res.statusCode = 404; res.end('nf'); return; }
      res.setHeader('Content-Type', MIME[path.extname(p)] || 'application/octet-stream');
      res.end(data);
    });
  });
  await new Promise((r) => server.listen(0, '127.0.0.1', r));
  BASE = `http://127.0.0.1:${server.address().port}/`;
}

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const count = (s, sub) => (s == null ? -1 : s.split(sub).length - 1);

// ---- 夹具 zip（probe_char_kill_restore 同法）----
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
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('ki-type', '在途打字篇', [para('ki-t1', '在途段落甲'), para('ki-t2', '在途段落乙'), para('ki-tt', '')]),
  memoOf('ki-merge', '在途合并篇', [para('ki-seg1', '合并前段'), para('ki-seg2', '合并后段'), para('ki-mt', '')]),
  memoOf('ki-title', '在途标题篇', [para('ki-p1', '标题篇正文'), para('ki-ht', '')]),
  memoOf('ki-attach', '在途附件篇', [para('ki-a1', '附件篇正文'), para('ki-at', '')]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
const PNG_1PX = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==', 'base64');

const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
let page = await ctx.newPage();
const pageErrors = [];
const watch = (p) => p.on('pageerror', (e) => pageErrors.push(String(e).slice(0, 160)));
watch(page);

// ---- 存储回读：IDB 组装读（probe_idb_split readStore 口径）----
const readStore = () => page.evaluate(() => new Promise((resolve) => {
  const req = indexedDB.open('moment-web');
  req.onsuccess = () => {
    const db = req.result;
    try {
      const names = [...db.objectStoreNames];
      const tx = db.transaction(names, 'readonly');
      const getKv = (key) => new Promise((r2) => { const g = tx.objectStore('kv').get(key); g.onsuccess = () => r2(g.result); g.onerror = () => r2(undefined); });
      const allKeys = (store) => new Promise((r2) => { if (!names.includes(store)) { r2([]); return; } const g = tx.objectStore(store).getAllKeys(); g.onsuccess = () => r2(g.result || []); g.onerror = () => r2([]); });
      const allVals = (store) => new Promise((r2) => { if (!names.includes(store)) { r2([]); return; } const g = tx.objectStore(store).getAll(); g.onsuccess = () => r2(g.result || []); g.onerror = () => r2([]); });
      Promise.all([getKv('memos_json'), getKv('backup_meta'), getKv('memos_order'), allKeys('memos'), allVals('memos'), allKeys('attachments')])
        .then(([legacy, meta, orderRaw, mks, mvs, aks]) => {
          let memos = null;
          if (meta) {
            const order = JSON.parse(orderRaw || '[]');
            const byId = new Map(mks.map((k, i) => [String(k), mvs[i]]));
            memos = order.map((id) => byId.get(String(id))).filter((v) => v !== undefined).map((v) => JSON.parse(v));
          } else if (legacy) {
            memos = JSON.parse(legacy).memos;
          }
          resolve({ memos, attKeys: aks.map(String) });
        }).catch(() => resolve(null));
    } catch { resolve(null); }
  };
  req.onerror = () => resolve(null);
})).catch(() => null);

const docTexts = (memo) => (memo?.doc || []).map((b) =>
  b.type === 'attachment' || b.attrs?.fileId ? `<att:${b.attrs?.fileId}>`
    : (b.children || []).map((c) => c.text || '').join(''));
const domState = () => page.evaluate(() => ({
  title: document.querySelector('.editor-title-input')?.value ?? null,
  blocks: [...document.querySelectorAll('.editor-body [data-bid]')].map((e) => [e.dataset.bid, e.textContent]),
  attDom: document.querySelectorAll('.editor-body .atomic[data-type], .editor-body .attachment-file').length,
}));
const diagSaveCount = () => page.evaluate(() => {
  try {
    return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]')
      .filter((l) => l.includes('save_memo ok') || l.includes('save_memo upserted')).length;
  } catch { return -1; }
}).catch(() => -1);

async function openMemo(id) {
  await page.goto(BASE + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 60000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 60000 });
  await page.waitForTimeout(700);
}
// 杀页：关页后同 context 新页深链重开（存储同源保留）。
async function killAndReopen(id) {
  await page.close().catch(() => {});
  page = await ctx.newPage();
  watch(page);
  await openMemo(id);
}
// 重开后轮询等 DOM 与 IDB 回读收敛（镜像可短暂滞后），
// 返回 {dom, store, memo}；超时仍不一致由调用方判红。
async function settled(id) {
  const t0 = Date.now();
  let dom = null; let store = null; let memo = null;
  while (Date.now() - t0 < 15000) {
    dom = await domState();
    store = await readStore();
    memo = store?.memos?.find((m) => m.id === id) ?? null;
    if (memo && dom.title === memo.title) {
      const domByBid = new Map(dom.blocks);
      const texts = docTexts(memo);
      const paraOk = (memo.doc || []).every((b, i) =>
        texts[i].startsWith('<att:') || domByBid.get(b.id) === texts[i]);
      if (paraOk) break;
    }
    await page.waitForTimeout(500);
  }
  return { dom, store, memo };
}
const noDupMemo = (store, id) =>
  !!store?.memos && store.memos.filter((m) => m.id === id).length === 1;

try {
  // ---- 导入夹具（char_kill_restore 同路）----
  await page.goto(BASE, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 15000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
  await page.setInputFiles('#file-import', { name: 'kill_inflight.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 15000 });
  await page.click('.backup-modal .backup-btn.secondary');
  await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
  ok('夹具导入成功', true);

  // ---- 基线守卫：正常保存链活着（防不变式空过）----
  await openMemo('ki-type');
  {
    const saves = await diagSaveCount();
    await page.click('[data-bid="ki-t2"]');
    await page.waitForTimeout(400);
    await page.keyboard.press('End');
    await page.keyboard.type('基');
    const t0 = Date.now(); let saved = false;
    while (Date.now() - t0 < 15000) {
      if ((await diagSaveCount()) > saves) { saved = true; break; }
      await page.waitForTimeout(300);
    }
    ok('基线：打字触发 save_memo 落盘（Diag 成功行）', saved);
    // 还原 ki-t2，避免污染在途场景旧态
    await page.keyboard.press('Backspace');
    await page.waitForTimeout(1500);
  }

  // ---- ① 打字后立即杀页（保存 在途）----
  {
    await page.click('[data-bid="ki-t1"]');
    await page.waitForTimeout(400);
    await page.keyboard.press('End');
    await page.keyboard.type('在途新字XYZ');
    await killAndReopen('ki-type'); // 不等落盘，立即关页
    const { dom, store, memo } = await settled('ki-type');
    const domT1 = new Map(dom.blocks).get('ki-t1');
    const branch = domT1 === '在途段落甲在途新字XYZ' ? '新态恢复'
      : domT1 === '在途段落甲' ? '旧态回滚' : '异常态';
    L(`  ① 分支：${branch} dom=${JSON.stringify(domT1)}`);
    ok('① 在途打字杀页：完整新态或完整旧态（无半篇）', branch !== '异常态', JSON.stringify(domT1));
    ok('① 新字至多出现一次（无重复）', count(domT1, '在途新字XYZ') <= 1);
    ok('① DOM 与存储回读一致（标题+逐块文本）',
      !!memo && dom.title === memo.title
      && docTexts(memo).every((t, i) => t.startsWith('<att:') || new Map(dom.blocks).get(memo.doc[i].id) === t),
      JSON.stringify({ dom: dom.blocks, store: memo && docTexts(memo) }));
    ok('① 篇目不重复（存储中恰一篇）', noDupMemo(store, 'ki-type'));
  }

  // ---- ② 合并 seg1 后立即杀页（seg2 段首退格并入 seg1）----
  await openMemo('ki-merge');
  {
    await page.click('[data-bid="ki-seg2"]');
    await page.waitForTimeout(400);
    await page.keyboard.press('Home');
    await page.keyboard.press('Backspace'); // 合并动作
    // 等合并在 DOM 注册（保存仍可能在途）后立即杀页
    await page.waitForFunction(() =>
      document.querySelector('[data-bid="ki-seg1"]')?.textContent === '合并前段合并后段',
      null, { timeout: 10000 }).catch(() => {});
    await killAndReopen('ki-merge');
    const { dom, store, memo } = await settled('ki-merge');
    const byBid = new Map(dom.blocks);
    const merged = byBid.get('ki-seg1') === '合并前段合并后段' && !byBid.has('ki-seg2');
    const unmerged = byBid.get('ki-seg1') === '合并前段' && byBid.get('ki-seg2') === '合并后段';
    L(`  ② 分支：${merged ? '合并恢复' : unmerged ? '未合并回滚' : '异常态'} dom=${JSON.stringify(dom.blocks)}`);
    ok('② 合并 seg1 杀页：完整合并或完整未合并（无半合并）', merged || unmerged, JSON.stringify(dom.blocks));
    const joined = dom.blocks.map(([, t]) => t).join('');
    ok('② 全文恰一份（无重复/无丢失）', count(joined, '合并前段') === 1 && count(joined, '合并后段') === 1, joined);
    ok('② DOM 与存储回读一致',
      !!memo && dom.title === memo.title
      && docTexts(memo).every((t, i) => t.startsWith('<att:') || byBid.get(memo.doc[i].id) === t)
      && (memo.doc || []).filter((b) => b.type === 'paragraph').length
        === dom.blocks.filter(([bid]) => (memo.doc || []).some((b) => b.id === bid)).length,
      JSON.stringify({ dom: dom.blocks, store: memo && docTexts(memo) }));
    ok('② 篇目不重复', noDupMemo(store, 'ki-merge'));
  }

  // ---- ③ 标题编辑中导航离开（不失焦落盘）----
  await openMemo('ki-title');
  {
    await page.locator('.editor-title-input').click();
    await page.waitForTimeout(400);
    await page.keyboard.press('End');
    await page.keyboard.type('新题XYZ');
    // 导航杀页：直接跳走，不点正文失焦、不等落盘
    await page.goto(BASE + '?open=ki-title', { waitUntil: 'load' });
    await page.waitForSelector('.editor-body [data-bid]', { timeout: 60000 });
    await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 60000 });
    await page.waitForTimeout(700);
    const { dom, store, memo } = await settled('ki-title');
    const branch = dom.title === '在途标题篇新题XYZ' ? '新题恢复'
      : dom.title === '在途标题篇' ? '旧题回滚' : '异常态';
    L(`  ③ 分支：${branch} title=${JSON.stringify(dom.title)}`);
    ok('③ 标题编辑中杀页：完整新题或完整旧题', branch !== '异常态', JSON.stringify(dom.title));
    ok('③ 新题后缀至多一次（无重复）', count(dom.title, '新题XYZ') <= 1);
    ok('③ DOM 标题与存储回读一致', !!memo && dom.title === memo.title,
      JSON.stringify({ dom: dom.title, store: memo?.title }));
    ok('③ 正文完好（无半篇）',
      new Map(dom.blocks).get('ki-p1') === '标题篇正文'
      && !!memo && docTexts(memo).includes('标题篇正文'),
      JSON.stringify(dom.blocks));
    ok('③ 篇目不重复', noDupMemo(store, 'ki-title'));
  }

  // ---- ④ 插附件后立即杀页（附件孤儿）----
  await openMemo('ki-attach');
  {
    if (!(await page.$('.editor-menu-panel'))) {
      await page.click('.editor-fab.right');
      await page.waitForSelector('.editor-menu-panel', { timeout: 12000 });
      await page.waitForTimeout(400);
    }
    await page.setInputFiles('#file-attach', { name: 'inflight.png', mimeType: 'image/png', buffer: PNG_1PX });
    // 等附件块在 DOM 注册（文件写库/篇目保存仍可能在途）后立即杀页
    await page.waitForFunction(() =>
      !!document.querySelector('.editor-body .atomic[data-type], .editor-body .attachment-file'),
      null, { timeout: 15000 }).catch(() => {});
    await killAndReopen('ki-attach');
    let { dom, store, memo } = await settled('ki-attach');
    // 冷启对账异步回收孤儿（约 1s，负载下更久）：有界轮询
    // 等附件键集与引用集收敛再断言，不以固定睡眠冒充收敛；
    // 超时仍有孤儿由下方断言判红（真泄漏不掩盖）。
    {
      const t0 = Date.now();
      while (Date.now() - t0 < 20000) {
        const refs = new Set();
        for (const m of store?.memos || []) {
          for (const b of m.doc || []) if (b.attrs?.fileId) refs.add(String(b.attrs.fileId));
        }
        if ((store?.attKeys || []).every((k) => refs.has(String(k)))) break;
        await page.waitForTimeout(500);
        store = await readStore();
        memo = store?.memos?.find((m) => m.id === 'ki-attach') ?? memo;
        dom = await domState();
      }
    }
    const referenced = new Set();
    for (const m of store?.memos || []) {
      for (const b of m.doc || []) if (b.attrs?.fileId) referenced.add(String(b.attrs.fileId));
    }
    const attKeys = new Set(store?.attKeys || []);
    const orphanFiles = [...attKeys].filter((k) => !referenced.has(k));
    const danglingRefs = [...referenced].filter((k) => !attKeys.has(k));
    const attBlocks = (memo?.doc || []).filter((b) => b.attrs?.fileId).length;
    L(`  ④ 分支：附件块=${attBlocks} 附件库键=${attKeys.size} domAtt=${dom.attDom}`);
    if (orphanFiles.length) {
      const diag = await page.evaluate(() => {
        try {
          return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]')
            .filter((l) => /ATTACH|reconcile|SQLITE/.test(l)).slice(-12);
        } catch { return []; }
      }).catch(() => []);
      for (const l of diag) L('  ④ Diag', l);
      const dump = await page.evaluate((orphan) => new Promise((resolve) => {
        const req = indexedDB.open('moment-web');
        req.onsuccess = () => {
          const db = req.result; const names = [...db.objectStoreNames];
          const tx = db.transaction(names, 'readonly');
          const out = {};
          let pending = names.length;
          for (const n of names) {
            const g = tx.objectStore(n).getAll();
            g.onsuccess = () => {
              out[n] = JSON.stringify(g.result).includes(orphan);
              if (--pending === 0) resolve(out);
            };
            g.onerror = () => { out[n] = 'err'; if (--pending === 0) resolve(out); };
          }
        };
        req.onerror = () => resolve(null);
      }), orphanFiles[0]).catch(() => null);
      L('  ④ orphan in IDB stores', JSON.stringify(dump));
    }
    ok('④ 无孤儿文件（附件库键 ⊆ 篇目引用）', orphanFiles.length === 0, orphanFiles.join(','));
    ok('④ 无悬空引用（篇目引用 ⊆ 附件库键）', danglingRefs.length === 0, danglingRefs.join(','));
    ok('④ DOM 附件呈现与存储附件块一致', dom.attDom >= attBlocks && (attBlocks === 0 ? dom.attDom === 0 : dom.attDom >= 1),
      `domAtt=${dom.attDom} attBlocks=${attBlocks}`);
    ok('④ 正文完好且 DOM 与存储回读一致',
      new Map(dom.blocks).get('ki-a1') === '附件篇正文'
      && !!memo && dom.title === memo.title,
      JSON.stringify(dom.blocks));
    ok('④ 篇目不重复', noDupMemo(store, 'ki-attach'));
  }

  ok('全程无 pageerror', pageErrors.length === 0, pageErrors.join(' | ').slice(0, 200));
} finally {
  await ctx.close().catch(() => {});
  await browser.close().catch(() => {});
  if (server) server.close();
}
L(fails === 0 ? 'ALL PASS' : `PROBE FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);

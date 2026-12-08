// 双写漂移注入收敛探针（审计 G4）：SQLite 主写 + IDB
// 镜像（Dual 形态）冷启对账的行为锁。注入面（源码口径）：
// persist::sqlite::run_reconcile 逐篇哈希比对 SQLite vs
// IDB 组装读（memos 店分条 + memos_order，顺序表外条目
// 附后计入），漂移以 SQLite 全量镜像写回收敛（对主库只
// 读）；reconcile_attachments 以 manifest 声明 ∪ 备忘引
// 用为真源集比对 IDB attachments 店，extra 删除、missing
// 置 attach_dirty + WARN 逐 id 记账（字节不在本机无从
// 恢复，绝不静默当全等）；dualwatch 三结局计数与结果绑
// 定（drift 不计 equal）。
// 场景：种四篇（丁篇引用 att-keep/att-missing 两附件）
// → 首启迁移入 SQLite（dual）→ 篡改镜像：改甲篇内容、
// 删乙篇行、加孤儿篇行、删 att-missing 字节、加孤儿附
// 件行 → 冷启（reload）断言收敛：DOM 四篇真值、镜像回
// 读与主写一致（内容还原 + 次启 reconcile ok 哈希全等）、
// 孤儿篇/孤儿附件清理、缺附件显式记账 → 补回附件字节
// 再冷启断言附件对账 ok 且 attach_dirty 清除。
// 用法：node probe_dualwrite_drift.mjs [dist]
//   （run_all 以 argv[2]=baseURL 调用时按门禁口径取树内
//   dist 自带服务，同 probe_storage_mode 先例。）
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';
import { exe } from './lib/launch.mjs';
const checker = makeChecker('fail');
const { ok } = checker;

const root = path.dirname(fileURLToPath(import.meta.url));
const dist = path.resolve(
  process.argv[2] && !process.argv[2].startsWith('http')
    ? process.argv[2]
    : path.join(root, '..', 'rust', 'apps', 'web', 'dist'),
);
const PORT = 8179;
const BASE = `http://localhost:${PORT}/`;
const L = (...a) => console.log(...a);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// ---------- 种子（四篇跨四天 + 两附件） ----------
const DAY = 86400000;
const iso = (daysAgo) => new Date(Date.now() - daysAgo * DAY).toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const MEMOS = [
  { id: 'drift_a', title: '漂移甲篇', pinned: false, createdAt: iso(0), updatedAt: iso(0), doc: [para('da1', 'DRIFT-ALPHA 甲篇正文')] },
  { id: 'drift_b', title: '漂移乙篇', pinned: false, createdAt: iso(1), updatedAt: iso(1), doc: [para('db1', 'DRIFT-BETA 乙篇正文')] },
  { id: 'drift_c', title: '漂移丙篇', pinned: false, createdAt: iso(2), updatedAt: iso(2), doc: [para('dc1', 'DRIFT-GAMMA 丙篇正文')] },
  {
    id: 'drift_d', title: '漂移丁篇', pinned: false, createdAt: iso(3), updatedAt: iso(3),
    doc: [
      para('dd1', 'DRIFT-DELTA 丁篇正文'),
      { id: 'dd2', type: 'attachment', attrs: { fileId: 'att-keep' }, name: 'keep.bin', status: 'done', image: false },
      { id: 'dd3', type: 'attachment', attrs: { fileId: 'att-missing' }, name: 'missing.bin', status: 'done', image: false },
    ],
  },
];
const TITLES = MEMOS.map((m) => m.title);
const IDS = MEMOS.map((m) => m.id);
const STOCK = JSON.stringify({ version: 2, memos: MEMOS });
const MANIFEST = JSON.stringify({
  version: 1,
  attachments: {
    'att-keep': { name: 'keep.bin', type: 'application/octet-stream' },
    'att-missing': { name: 'missing.bin', type: 'application/octet-stream' },
  },
});

// ---------- 静态服务（dist + 种库暂存页） ----------
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css' };
const seedHtml = `<!doctype html><meta charset="utf-8"><script>
localStorage.setItem('moment_pool_v1', 'default');
// 血统改判（2026-12-08 纯 SQLite 默认）：本探针专测 dual 显式形态的镜像/对账机制，钉 stored=dual（默认已切 sqlite，见 probe_sqlite_default）。
localStorage.setItem('moment_backend_v1', 'dual');
const req = indexedDB.open('moment-web', 1);
req.onupgradeneeded = () => { const db = req.result; db.createObjectStore('kv'); db.createObjectStore('attachments'); };
req.onsuccess = () => {
  const db = req.result;
  const tx = db.transaction(['kv', 'attachments'], 'readwrite');
  tx.objectStore('kv').put(${JSON.stringify(STOCK)}, 'memos_json');
  tx.objectStore('kv').put(${JSON.stringify(MANIFEST)}, 'manifest_raw');
  tx.objectStore('attachments').put(new TextEncoder().encode('KEEP-BYTES'), 'att-keep');
  tx.objectStore('attachments').put(new TextEncoder().encode('MISSING-BYTES'), 'att-missing');
  tx.oncomplete = () => location.replace('/');
  tx.onerror = () => location.replace('/');
};
req.onerror = () => location.replace('/');
</script>seeding`;
const server = http.createServer((req, res) => {
  let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
  res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
  res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
  res.setHeader('Cache-Control', 'no-store');
  if (p === '/__seed.html') { res.writeHead(200, { 'Content-Type': 'text/html' }); res.end(seedHtml); return; }
  if (p === '/') p = '/index.html';
  const fp = path.join(dist, p);
  if (!fp.startsWith(dist) || !fs.existsSync(fp) || fs.statSync(fp).isDirectory()) { res.writeHead(404); res.end('nf'); return; }
  res.writeHead(200, { 'Content-Type': MIME[path.extname(fp)] || 'application/octet-stream' });
  fs.createReadStream(fp).pipe(res);
});
await new Promise((r) => server.listen(PORT, r));

// ---------- 页内读面 ----------
const readDiag = (page) => page.evaluate(() => {
  try { const v = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); return Array.isArray(v) ? v : []; } catch { return []; }
}).catch(() => []);
async function waitDiag(page, off, pred, timeout = 40000) {
  const t0 = Date.now();
  let seg = [];
  while (Date.now() - t0 < timeout) {
    seg = (await readDiag(page)).slice(off);
    if (pred(seg)) return seg;
    await sleep(400);
  }
  return seg;
}
const readWatch = (page) => page.evaluate(() => {
  try { const raw = localStorage.getItem('moment_dualwatch_v1'); return raw ? JSON.parse(raw) : null; } catch { return null; }
}).catch(() => null);
// 镜像盘面回读：分条行（id→解析后篇）、顺序表、附件集
// （id→文本）、attach_dirty 标记。
const readMirror = (page) => page.evaluate(() => new Promise((resolve) => {
  const req = indexedDB.open('moment-web');
  req.onsuccess = () => {
    const db = req.result;
    try {
      const names = [...db.objectStoreNames];
      const tx = db.transaction(names, 'readonly');
      const getKv = (key) => new Promise((r2) => { const g = tx.objectStore('kv').get(key); g.onsuccess = () => r2(g.result); g.onerror = () => r2(undefined); });
      const all = (store) => new Promise((r2) => {
        if (!names.includes(store)) { r2([[], []]); return; }
        const gk = tx.objectStore(store).getAllKeys();
        const gv = tx.objectStore(store).getAll();
        let ks = null; let vs = null;
        const done = () => { if (ks !== null && vs !== null) r2([ks, vs]); };
        gk.onsuccess = () => { ks = gk.result || []; done(); };
        gv.onsuccess = () => { vs = gv.result || []; done(); };
        gk.onerror = () => { ks = []; done(); };
        gv.onerror = () => { vs = []; done(); };
      });
      Promise.all([getKv('memos_order'), getKv('attach_dirty'), all('memos'), all('attachments')])
        .then(([orderRaw, dirty, [mks, mvs], [aks, avs]]) => {
          const memos = {};
          mks.forEach((k, i) => { try { memos[String(k)] = JSON.parse(mvs[i]); } catch { memos[String(k)] = null; } });
          const atts = {};
          aks.forEach((k, i) => {
            const v = avs[i];
            atts[String(k)] = v ? new TextDecoder().decode(v instanceof Uint8Array ? v : new Uint8Array(v)) : '';
          });
          resolve({
            memoIds: mks.map(String).sort(),
            memos,
            order: orderRaw ? JSON.parse(orderRaw) : null,
            attachDirty: dirty === undefined ? null : String(dirty),
            atts,
          });
        }).catch(() => resolve(null));
    } catch { resolve(null); }
  };
  req.onerror = () => resolve(null);
})).catch(() => null);

async function domTitles(page) {
  await page.waitForSelector('.list-item', { timeout: 20000 }).catch(() => {});
  // 同组折叠时先展开再读（probe_idb_split 同口径）。
  for (let i = 0; i < 3; i++) {
    const btn = page.locator('text=展开').first();
    if (await btn.count().catch(() => 0)) { await btn.click().catch(() => {}); await sleep(400); } else break;
  }
  await sleep(500);
  return page.evaluate(() => document.body.innerText).catch(() => '');
}
const bodyOf = (memo) => JSON.stringify(memo?.doc || []);

// ---------- 启动 ----------
const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'mn-drift-'));
const ctx = await chromium.launchPersistentContext(dir, {
  executablePath: exe,
  args: ['--no-sandbox'],
  viewport: { width: 393, height: 852 },
  colorScheme: 'dark',
  hasTouch: true,
  userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Mobile/15E148 Safari/604.1',
});
const page = ctx.pages()[0] || (await ctx.newPage());
page.on('pageerror', (e) => L('  [pageerror]', String(e).slice(0, 200)));

// ═══════ ① 首启迁移入 SQLite（dual 主写 + IDB 镜像） ═══════
await page.goto(BASE + '__seed.html', { waitUntil: 'load' }).catch(() => {});
let seg = await waitDiag(page, 0, (ls) => ls.some((l) => l.includes('load source=sqlite')));
ok('① load source=sqlite memos=4', seg.some((l) => l.includes('load source=sqlite memos=4')),
  seg.filter((l) => l.includes('load source')).join(' | ').slice(0, 140));
ok('① backend mode=dual', seg.some((l) => l.includes('backend mode=dual')));
// 等首启对账落定（全对账或 session-aligned 跳过皆可），
// 避免篡改落在对账窗口内。
seg = await waitDiag(page, 0, (ls) => ls.some((l) => l.includes('reconcile ok') || l.includes('reconcile drift') || l.includes('reconcile skipped')), 30000);
ok('① 首启对账已落定', seg.some((l) => l.includes('reconcile ok') || l.includes('reconcile skipped')),
  seg.filter((l) => l.includes('reconcile')).join(' | ').slice(0, 160));
await sleep(800);
let text = await domTitles(page);
ok('① DOM 四篇标题在场', TITLES.every((t) => text.includes(t)), text.slice(0, 160).replace(/\n/g, ' / '));
let mir = await readMirror(page);
ok('① 镜像分条四行', !!mir && JSON.stringify(mir.memoIds) === JSON.stringify([...IDS].sort()),
  mir ? mir.memoIds.join(',') : 'null');
ok('① 镜像附件两份在位', !!mir && mir.atts['att-keep'] === 'KEEP-BYTES' && mir.atts['att-missing'] === 'MISSING-BYTES',
  mir ? Object.keys(mir.atts).join(',') : 'null');
const watchBefore = await readWatch(page);

// ═══════ ② 篡改镜像（改内容/删行/孤儿行/缺附件/孤儿附件） ═══════
const tamper = await page.evaluate((orphan) => new Promise((resolve) => {
  const req = indexedDB.open('moment-web');
  req.onsuccess = () => {
    const db = req.result;
    const tx = db.transaction(['memos', 'attachments'], 'readwrite');
    const memos = tx.objectStore('memos');
    const atts = tx.objectStore('attachments');
    const g = memos.get('drift_a');
    g.onsuccess = () => {
      const a = JSON.parse(g.result);
      a.title = '篡改甲篇';
      a.doc = [{ id: 'da1', type: 'paragraph', children: [{ text: 'TAMPERED-ALPHA 篡改正文' }] }];
      memos.put(JSON.stringify(a), 'drift_a'); // 改内容
    };
    memos.delete('drift_b'); // 删行
    memos.put(JSON.stringify(orphan), 'drift_orphan'); // 孤儿行（不在顺序表）
    atts.delete('att-missing'); // 缺附件
    atts.put(new TextEncoder().encode('ORPHAN-BYTES'), 'att-orphan'); // 孤儿附件
    tx.oncomplete = () => resolve('ok');
    tx.onerror = () => resolve('err');
  };
  req.onerror = () => resolve('err');
}), {
  id: 'drift_orphan', title: '孤儿篇', pinned: false,
  createdAt: iso(0), updatedAt: iso(0), doc: [para('do1', 'ORPHAN 孤儿正文')],
}).catch(() => 'err');
ok('② 篡改事务提交', tamper === 'ok', String(tamper));
mir = await readMirror(page);
ok('② 篡改落盘（甲改/乙缺/孤儿在）',
  !!mir && mir.memos.drift_a?.title === '篡改甲篇' && !mir.memos.drift_b && !!mir.memos.drift_orphan,
  mir ? mir.memoIds.join(',') : 'null');
ok('② 附件篡改落盘（missing 缺/orphan 在）',
  !!mir && !('att-missing' in mir.atts) && mir.atts['att-orphan'] === 'ORPHAN-BYTES',
  mir ? Object.keys(mir.atts).join(',') : 'null');

// ═══════ ③ 冷启对账收敛 ═══════
let off = (await readDiag(page)).length;
await page.reload({ waitUntil: 'load' }).catch(() => {});
seg = await waitDiag(page, off, (ls) => ls.some((l) => l.includes('dualwatch total=')), 40000);
// 备忘漂移行与附件漂移行同含 reconcile drift 子串，
// 以 SQLITE reconcile drift put= 精确区分（附件行先记）。
const driftLine = seg.find((l) => l.includes('SQLITE reconcile drift put=')) || '';
ok('③ 对账报 drift put=2 del=1（改+删=put、孤儿=del）',
  driftLine.includes('reconcile drift put=2 del=1'), driftLine.slice(-120) || seg.filter((l) => l.includes('reconcile')).join(' | ').slice(0, 200));
const attLine = seg.find((l) => l.includes('attach reconcile drift')) || '';
ok('③ 附件对账 missing=1 指名 att-missing、extra_removed=1',
  attLine.includes('missing=1') && attLine.includes('att-missing') && attLine.includes('extra_removed=1'),
  attLine.slice(-160));
await sleep(800);
text = await domTitles(page);
ok('③ DOM 四篇真值标题在场', TITLES.every((t) => text.includes(t)), text.slice(0, 160).replace(/\n/g, ' / '));
ok('③ DOM 无篡改/孤儿标题', !text.includes('篡改甲篇') && !text.includes('孤儿篇'));
mir = await readMirror(page);
ok('③ 镜像行集收敛回四篇（孤儿行已清）',
  !!mir && JSON.stringify(mir.memoIds) === JSON.stringify([...IDS].sort()),
  mir ? mir.memoIds.join(',') : 'null');
ok('③ 甲篇镜像内容还原主写真值',
  !!mir && mir.memos.drift_a?.title === '漂移甲篇' && bodyOf(mir.memos.drift_a).includes('DRIFT-ALPHA'));
ok('③ 乙篇镜像行已补回', !!mir && mir.memos.drift_b?.title === '漂移乙篇' && bodyOf(mir.memos.drift_b).includes('DRIFT-BETA'));
ok('③ 顺序表与行集一致', !!mir && Array.isArray(mir.order)
  && JSON.stringify([...mir.order].sort()) === JSON.stringify([...IDS].sort()),
  mir ? JSON.stringify(mir.order) : 'null');
ok('③ 孤儿附件已清、att-keep 字节无损',
  !!mir && !('att-orphan' in mir.atts) && mir.atts['att-keep'] === 'KEEP-BYTES',
  mir ? Object.keys(mir.atts).join(',') : 'null');
ok('③ 缺附件不伪造（att-missing 仍缺）', !!mir && !('att-missing' in mir.atts));
ok('③ attach_dirty 已置位（缺附件显式记账）', !!mir && mir.attachDirty === '1', String(mir?.attachDirty));
const watchDrift = await readWatch(page);
ok('③ dualwatch 记 drift 且不计 equal',
  !!watchDrift && watchDrift.last_result === 'drift'
  && watchDrift.drift === (watchBefore?.drift || 0) + 1
  && watchDrift.equal === (watchBefore?.equal || 0),
  JSON.stringify(watchDrift));

// ═══════ ④ 再冷启：主写与镜像哈希全等（收敛终判） ═══════
off = (await readDiag(page)).length;
await page.reload({ waitUntil: 'load' }).catch(() => {});
seg = await waitDiag(page, off, (ls) => ls.some((l) => l.includes('dualwatch total=')), 40000);
ok('④ 再启 reconcile ok memos=4（主写=镜像）',
  seg.some((l) => l.includes('reconcile ok memos=4')),
  seg.filter((l) => l.includes('reconcile')).join(' | ').slice(0, 200));
ok('④ 再启无备忘 drift 行', !seg.some((l) => l.includes('SQLITE reconcile drift put=')));
ok('④ 缺附件仍显式记账（不静默全等）',
  seg.some((l) => l.includes('attach reconcile drift missing=1') && l.includes('att-missing')),
  seg.filter((l) => l.includes('attach reconcile')).join(' | ').slice(0, 200));
await sleep(800);
text = await domTitles(page);
ok('④ DOM 仍四篇真值', TITLES.every((t) => text.includes(t)) && !text.includes('孤儿篇'));
mir = await readMirror(page);
ok('④ 镜像仍四行、attach_dirty 仍置位',
  !!mir && JSON.stringify(mir.memoIds) === JSON.stringify([...IDS].sort()) && mir.attachDirty === '1');
const watchEqual = await readWatch(page);
ok('④ dualwatch equal +1、last=equal',
  !!watchEqual && !!watchDrift && watchEqual.equal === watchDrift.equal + 1 && watchEqual.last_result === 'equal',
  JSON.stringify(watchEqual));

// ═══════ ⑤ 补回缺附件字节 → 冷启附件对账收敛清标记 ═══════
const repair = await page.evaluate(() => new Promise((resolve) => {
  const req = indexedDB.open('moment-web');
  req.onsuccess = () => {
    const tx = req.result.transaction('attachments', 'readwrite');
    tx.objectStore('attachments').put(new TextEncoder().encode('MISSING-BYTES'), 'att-missing');
    tx.oncomplete = () => resolve('ok');
    tx.onerror = () => resolve('err');
  };
  req.onerror = () => resolve('err');
})).catch(() => 'err');
ok('⑤ 附件字节补回事务提交', repair === 'ok', String(repair));
off = (await readDiag(page)).length;
await page.reload({ waitUntil: 'load' }).catch(() => {});
seg = await waitDiag(page, off, (ls) => ls.some((l) => l.includes('dualwatch total=')), 40000);
ok('⑤ 附件对账 ok atts=2',
  seg.some((l) => l.includes('attach reconcile ok atts=2')),
  seg.filter((l) => l.includes('attach reconcile')).join(' | ').slice(0, 200));
ok('⑤ 备忘对账仍 ok memos=4', seg.some((l) => l.includes('reconcile ok memos=4')));
await sleep(800);
mir = await readMirror(page);
ok('⑤ attach_dirty 已清、附件集完整',
  !!mir && mir.attachDirty === null
  && mir.atts['att-keep'] === 'KEEP-BYTES' && mir.atts['att-missing'] === 'MISSING-BYTES'
  && Object.keys(mir.atts).length === 2,
  mir ? `dirty=${mir.attachDirty} atts=${Object.keys(mir.atts).join(',')}` : 'null');
text = await domTitles(page);
ok('⑤ DOM 四篇真值终态', TITLES.every((t) => text.includes(t)));

await ctx.close();
server.close();
L(`asserts=${checker.asserts} fails=${checker.fails}`);
L(checker.fails === 0 ? 'ALL PASS' : `FAILED ${checker.fails}`);
process.exit(checker.fails === 0 ? 0 : 1);

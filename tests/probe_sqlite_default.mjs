// 专用探针：纯 SQLite 默认切换（用户 2026-12-08 裁定提前
// 切换，fix_web_boot_perf 同批）——行为锁：
//  S1 默认启动 backend mode=sqlite source=default；迁移
//     后无镜像收敛写、无备忘全对账（只附件集）、dualwatch
//     不计数；boot load segments 分段行在场。
//  S2 编辑保存无 mirror 段、IDB 镜像不更新（旧镜像冻结）；
//     冷启稳态 idb_ms=skip（跳 IDB 全读）、编辑内容自
//     SQLite 回读在场。
//  S3 ?backend=idb 救援仍可读旧镜像（编辑前形态）。
//  S4 stored-auto 落 sqlite source=stored-auto。
//  S5 OPFS 不可用（池目录置同名文件）→ 会话 IDB 降级、
//     无阻断层、数据在场（无痕降级路径不破）。
// 用法: node probe_sqlite_default.mjs [dist]
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
const dist = path.resolve(
  process.argv[2] && !process.argv[2].startsWith('http')
    ? process.argv[2]
    : path.join(root, '..', 'rust', 'apps', 'web', 'dist'),
);
const PORT = 8173;
const BASE = `http://localhost:${PORT}/`;
const chk = makeChecker();
const { ok, L } = chk;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const DAY = 86400000;
const iso = (d) => new Date(Date.now() - d * DAY).toISOString();
const STOCK = JSON.stringify({
  version: 2,
  memos: [
    { id: 'sq_a', title: '纯库甲篇', pinned: false, createdAt: iso(0), updatedAt: iso(0), doc: [{ type: 'paragraph', id: 'sa1', children: [{ text: 'SQ-ALPHA 甲篇正文' }] }] },
    { id: 'sq_b', title: '纯库乙篇', pinned: false, createdAt: iso(1), updatedAt: iso(1), doc: [{ type: 'paragraph', id: 'sb1', children: [{ text: 'SQ-BETA 乙篇正文' }] }] },
  ],
});
const MANIFEST = '{"version":1,"attachments":{}}';
const EDIT_MARK = 'SQLITE-ONLY-EDIT';

let stagePayload = { stock: false, plant: false };
const stageHtml = () => `<!doctype html><meta charset="utf-8"><script>
(async () => {
const P = ${JSON.stringify(stagePayload)};
let result = 'ok';
try {
  localStorage.setItem('moment_pool_v1', 'default');
  if (P.plant) {
    const rootDir = await navigator.storage.getDirectory();
    for (let i = 0; i < 10; i++) {
      try { await rootDir.removeEntry('.opfs-moment', { recursive: true }); break; }
      catch (e) { if (i === 9) break; await new Promise((r) => setTimeout(r, 300)); }
    }
    await rootDir.getFileHandle('.opfs-moment', { create: true });
  }
  if (P.stock) {
    await new Promise((done) => {
      const req = indexedDB.open('moment-web', 1);
      req.onupgradeneeded = () => { const db = req.result; db.createObjectStore('kv'); db.createObjectStore('attachments'); };
      req.onsuccess = () => {
        const db = req.result;
        const tx = db.transaction('kv', 'readwrite');
        tx.objectStore('kv').put(${JSON.stringify(STOCK)}, 'memos_json');
        tx.objectStore('kv').put(${JSON.stringify(MANIFEST)}, 'manifest_raw');
        tx.oncomplete = () => done();
        tx.onerror = () => done();
      };
      req.onerror = () => done();
    });
  }
} catch (e) { result = 'err:' + ((e && e.name) || e); }
localStorage.setItem('mn_stage_result', result);
location.replace('/');
})();
</script>staging`;

const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css' };
const server = http.createServer((req, res) => {
  let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
  res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
  res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
  res.setHeader('Cache-Control', 'no-store');
  if (p === '/__stage.html') { res.writeHead(200, { 'Content-Type': 'text/html' }); res.end(stageHtml()); return; }
  if (p === '/') p = '/index.html';
  const fp = path.join(dist, p);
  if (!fp.startsWith(dist) || !fs.existsSync(fp) || fs.statSync(fp).isDirectory()) { res.writeHead(404); res.end('nf'); return; }
  res.writeHead(200, { 'Content-Type': MIME[path.extname(fp)] || 'application/octet-stream' });
  fs.createReadStream(fp).pipe(res);
});
await new Promise((r) => server.listen(PORT, r));

async function launch(profile) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), profile));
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
  return { ctx, page };
}
async function stageBoot(page, payload) {
  stagePayload = payload;
  await page.goto(BASE + '__stage.html', { waitUntil: 'load' });
  await page.waitForURL(BASE, { timeout: 15000 }).catch(() => {});
  return page.evaluate(() => localStorage.getItem('mn_stage_result')).catch(() => null);
}
const readDiag = (page) => page.evaluate(() => {
  try { const v = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); return Array.isArray(v) ? v : []; } catch { return []; }
}).catch(() => []);
// 本启段：最后一个 APP start 之后（跨启残留不算本启证据）。
const bootSeg = (lines) => {
  const idx = lines.map((l, i) => (l.includes('APP start') ? i : -1)).filter((i) => i >= 0).pop();
  return idx === undefined ? lines : lines.slice(idx);
};
async function waitSeg(page, pred, timeout = 45000) {
  const t0 = Date.now(); let seg = [];
  while (Date.now() - t0 < timeout) {
    seg = bootSeg(await readDiag(page));
    if (pred(seg)) return seg;
    await sleep(400);
  }
  return seg;
}
const appStarts = async (page) => (await readDiag(page)).filter((l) => l.includes('APP start')).length;
// 导航后等新启段：先等 APP start 计数递增，再等谓词，
// 防旧启段冒充本启证据。
async function gotoNewBoot(page, url, pred, timeout = 45000) {
  const before = await appStarts(page);
  await page.goto(url, { waitUntil: 'load' });
  const t0 = Date.now();
  while (Date.now() - t0 < timeout && (await appStarts(page)) <= before) await sleep(300);
  return waitSeg(page, pred, Math.max(5000, timeout - (Date.now() - t0)));
}
const bodyText = (page) => page.evaluate(() => document.body.innerText).catch(() => '');
// 血统改判（2026-12-12 种子 8 篇）：存量冷启幂等追加
// demo_mix+demo_studio（日期=now），与纯库甲篇同落
// 「今天」组，组内 3 篇 >2 触发既有折叠只显首卡，甲篇
// 被藏——纯 SQLite 面无恙（迁移/分段/对账行全绿实测）。
// 标题断言/点按前先点折叠首卡展开（同 smoke 口径），
// 不改产品折叠语义。
async function expandFolded(page, title) {
  for (let i = 0; i < 6; i++) {
    if ((await bodyText(page)).includes(title)) return true;
    const wrap = page.locator('.card-expand-wrapper .item-title-text').first();
    if ((await wrap.count().catch(() => 0)) === 0) return false;
    await wrap.click().catch(() => {});
    await sleep(400);
  }
  return (await bodyText(page)).includes(title);
}
const readMirrorText = (page) => page.evaluate(() => new Promise((resolve) => {
  const req = indexedDB.open('moment-web');
  req.onsuccess = () => {
    const db = req.result;
    try {
      const names = [...db.objectStoreNames];
      const parts = [];
      const tx = db.transaction(names, 'readonly');
      const jobs = [];
      if (names.includes('kv')) {
        jobs.push(new Promise((r) => { const g = tx.objectStore('kv').get('memos_json'); g.onsuccess = () => r(g.result || ''); g.onerror = () => r(''); }));
      }
      if (names.includes('memos')) {
        jobs.push(new Promise((r) => { const g = tx.objectStore('memos').getAll(); g.onsuccess = () => r((g.result || []).join('\n')); g.onerror = () => r(''); }));
      }
      Promise.all(jobs).then((ps) => resolve(ps.join('\n'))).catch(() => resolve(''));
    } catch { resolve(''); }
  };
  req.onerror = () => resolve('');
})).catch(() => '');

// ---------- S1+S2+S3+S4 同 profile ----------
{
  const { ctx, page } = await launch('mn-sqdef-');
  const sr = await stageBoot(page, { stock: true, plant: false });
  ok('S1 暂存种库成功', sr === 'ok', String(sr));
  let seg = await waitSeg(page, (ls) => ls.some((l) => l.includes('load source=sqlite')));
  ok('S1 默认 backend mode=sqlite source=default',
    seg.some((l) => l.includes('backend mode=sqlite source=default')),
    seg.filter((l) => l.includes('backend mode')).join(' | ').slice(0, 140));
  ok('S1 迁移入 SQLite memos=2', seg.some((l) => l.includes('migrate ok memos=2')),
    seg.filter((l) => l.includes('migrate')).join(' | ').slice(0, 140));
  ok('S1 boot load segments 分段行在场',
    seg.some((l) => /boot load segments init_ms=\d+ status_ms=\d+ idb_ms=\d+ migrate_ms=\d+ load_all_ms=\d+/.test(l)),
    seg.filter((l) => l.includes('boot load')).join(' | ').slice(0, 180));
  ok('S1 迁移后无镜像收敛写', !seg.some((l) => l.includes('idb mirror converged')));
  await sleep(1500);
  seg = bootSeg(await readDiag(page));
  ok('S1 无备忘全对账（reconcile ok memos= 缺席）',
    !seg.some((l) => l.includes('reconcile ok memos=')),
    seg.filter((l) => l.includes('reconcile')).join(' | ').slice(0, 180));
  ok('S1 附件集对账仍异步跑', seg.some((l) => l.includes('reconcile attachments-only')));
  const watch = await page.evaluate(() => localStorage.getItem('moment_dualwatch_v1')).catch(() => null);
  ok('S1 dualwatch 不计数（键缺席）', watch === null, String(watch));
  ok('S1 两篇标题在场（展开折叠组后）', await expandFolded(page, '纯库甲篇'));

  // S2 编辑保存：镜像冻结、冷启稳态跳 IDB 全读。
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.click('.list-item:has-text("纯库甲篇")');
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 20000 });
  await page.click('.editor-body [data-bid]');
  await page.keyboard.type(EDIT_MARK);
  seg = await waitSeg(page, (ls) => ls.some((l) => l.includes('save_memo upserted')), 30000);
  const saveLine = seg.find((l) => l.includes('save_memo upserted')) || '';
  ok('S2 保存行无 mirror 段', !!saveLine && !saveLine.includes('mirror='), saveLine.slice(-160));
  await sleep(800);
  const mirror = await readMirrorText(page);
  ok('S2 IDB 镜像未更新（编辑标记不在镜像）', !mirror.includes(EDIT_MARK));
  ok('S2 旧镜像仍在（甲篇原文可读）', mirror.includes('SQ-ALPHA'));

  seg = await gotoNewBoot(page, BASE, (ls) => ls.some((l) => l.includes('boot load segments')));
  ok('S2 冷启稳态 idb_ms=skip（跳 IDB 全读）',
    seg.some((l) => l.includes('boot load segments') && l.includes('idb_ms=skip')),
    seg.filter((l) => l.includes('boot load')).join(' | ').slice(0, 180));
  ok('S2 冷启无备忘全对账', !seg.some((l) => l.includes('reconcile ok memos=')));
  await page.waitForSelector('.list-item', { timeout: 20000 }).catch(() => {});
  await sleep(2000);
  await expandFolded(page, '纯库甲篇');
  await page.click('.list-item:has-text("纯库甲篇")').catch(() => page.click('.list-item').catch(() => {}));
  await sleep(1500);
  ok('S2 编辑内容自 SQLite 回读在场', await page.evaluate((m) => document.body.innerHTML.includes(m), EDIT_MARK),
    (await bodyText(page)).slice(0, 160));

  // S3 ?backend=idb 救援读旧镜像。
  seg = await gotoNewBoot(page, BASE + '?backend=idb', (ls) => ls.some((l) => l.includes('backend mode=')));
  ok('S3 ?backend=idb mode=idb source=url',
    seg.some((l) => l.includes('backend mode=idb source=url')),
    seg.filter((l) => l.includes('backend mode')).join(' | ').slice(0, 140));
  await sleep(1500);
  ok('S3 旧镜像两篇在场（展开折叠组后）', await expandFolded(page, '纯库甲篇'));
  await page.waitForSelector('.list-item', { timeout: 20000 }).catch(() => {});
  await page.click('.list-item:has-text("纯库甲篇")').catch(() => page.click('.list-item').catch(() => {}));
  await sleep(1200);
  ok('S3 镜像为编辑前形态（标记缺席）', !(await bodyText(page)).includes(EDIT_MARK));

  // S4 stored-auto → sqlite。
  await page.evaluate(() => localStorage.setItem('moment_backend_v1', 'auto'));
  seg = await gotoNewBoot(page, BASE, (ls) => ls.some((l) => l.includes('backend mode=')));
  ok('S4 stored-auto 落 sqlite source=stored-auto',
    seg.some((l) => l.includes('backend mode=sqlite source=stored-auto')),
    seg.filter((l) => l.includes('backend mode')).join(' | ').slice(0, 140));
  await ctx.close();
}

// ---------- S5 OPFS 不可用降级 ----------
{
  const { ctx, page } = await launch('mn-sqdef-s5-');
  const sr = await stageBoot(page, { stock: true, plant: true });
  ok('S5 失败面预置成功', sr === 'ok', String(sr));
  const seg = await waitSeg(page, (ls) => ls.some((l) => l.includes('session idb fallback')), 60000);
  ok('S5 会话 IDB 降级行在场', seg.some((l) => l.includes('session idb fallback')),
    seg.filter((l) => l.includes('fallback')).join(' | ').slice(0, 180));
  await sleep(1200);
  const blocked = await page.evaluate(() => !!document.querySelector('.storage-blocked')).catch(() => true);
  ok('S5 无阻断层（降级续跑）', !blocked);
  ok('S5 数据面 IDB 两篇在场（展开折叠组后）', await expandFolded(page, '纯库甲篇'));
  await ctx.close();
}

server.close();
L(chk.fails === 0 ? 'ALL PASS' : `${chk.fails} FAILURES`);
process.exit(chk.fails === 0 ? 0 : 1);

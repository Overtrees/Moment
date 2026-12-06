// 专用探针：存储模式判定（fix_web_storage_mode）——正常
// 模式进会话降级、定案证据与粘滞性验收锁。
//
// 病史：2026-12-01 真机实报——正常模式（非无痕）冷启出
// 「临时会话」横幅（session 支）。定因（源码普查）：
// Unavailable（install 非 handle 步失败）在 wait_ready
// 首次失败即一票定案、零重探，与 Occupied 的无限重探
// 待遇不对称；一次瞬时失败（他标签关闭瞬间句柄释放未
// 落定 / WebKit OPFS 瞬时抖动 / 默认池探池多路放大）
// 即整会话降级。根治：非隐私签名 Unavailable 以全新
// Worker 有界重探（3 次、分类每次重估）后才定案，桥层
// Failed 再探 1 次；隐私签名（政策性拒绝）仍一次定案
// （无痕支行为不变）；marker 生命周期补两口（无存量
// 可恢复时清除记行、恢复延期记行）。
//
// 模拟手法：
//  - 存量：暂存页向 IDB kv 写旧全量键（memos_json +
//    manifest_raw，既有探针同款种库面），应用首启组装
//    并迁移入 SQLite——种子演示篇未编辑不落盘，不能
//    充当存量。
//  - 失败面：默认池目录名 `.opfs-moment` 处预置同名
//    **文件**——SAHPool install 取目录句柄必失败（实
//    测 step=directory name=TypeMismatchError，非
//    handle 步、非隐私签名），可重复的 Unavailable 注
//    入面。池 id 经 LS 钉 default 使目录名确定。
//
// 场景：
//  S0 健康正对照：种库首启迁移入 SQLite（migrate ok +
//     load source=sqlite）、无横幅、三篇标题在场。
//  S1 定案负对照：健康迁移后注入失败面 → 经重探
//     （strike 行在场）后定案 session 横幅（文案为
//     session 支、非无痕支）、定案行 attempts=4、
//     marker 已落 IDB kv、数据面走 IDB（三篇标题照常
//     在场）。
//  S2 粘滞负对照：撤除失败面冷启 → 标记强制再迁移
//     （recovered 行）、横幅消失、marker 已清、本启
//     load source=sqlite。
//  S3 瞬时吸收：注入失败面启动，见 strike 1 行即撤除
//     失败面 → 后续重探成功（recovered after re-probes
//     行）、同启完成迁移、无横幅、无定案行——一票定
//     案的旧形态在此场景必红（首次失败即降级出横幅）。
//  S4 多标签独占：同上下文第二页 → occupied 阻断层在
//     场、绝不回退化（无只读/会话横幅）；关第一页后第
//     二页自动接管、列表渲染。
// 引擎：Chromium（本机 Playwright WebKit 无 navigator.storage /
// StorageManager，无法做 OPFS 目录注入面；Chromium+COOP/COEP
// 可复现 SAHPool install 与 Occupied）。真机 WebKit 终判格仍见
// 报告（正常模式冷启无横幅 + Diag 模式行可读）。
// 用法：node probe_storage_mode.mjs [dist]
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
// run_all_tests.sh 以 argv[2]=baseURL 统一调用：收到
// http 开头时按门禁口径取树内 dist（本探针自带服务）。
const dist = path.resolve(
  process.argv[2] && !process.argv[2].startsWith('http')
    ? process.argv[2]
    : path.join(root, '..', 'rust', 'apps', 'web', 'dist'),
);
const PORT = 8171;
const BASE = `http://localhost:${PORT}/`;
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// ---------- 存量（三篇跨三天，原生形） ----------
const DAY = 86400000;
const iso = (daysAgo) => new Date(Date.now() - daysAgo * DAY).toISOString();
const STOCK = JSON.stringify({
  version: 2,
  memos: [
    { id: 'mode_a', title: '模式甲篇', pinned: false, createdAt: iso(0), updatedAt: iso(0), doc: [{ type: 'paragraph', id: 'ma1', children: [{ text: 'MODE-ALPHA 甲篇正文' }] }] },
    { id: 'mode_b', title: '模式乙篇', pinned: false, createdAt: iso(1), updatedAt: iso(1), doc: [{ type: 'paragraph', id: 'mb1', children: [{ text: 'MODE-BETA 乙篇正文' }] }] },
    { id: 'mode_c', title: '模式丙篇', pinned: false, createdAt: iso(2), updatedAt: iso(2), doc: [{ type: 'paragraph', id: 'mc1', children: [{ text: 'MODE-GAMMA 丙篇正文' }] }] },
  ],
});
const MANIFEST = '{"version":1,"attachments":{}}';
const TITLES = ['模式甲篇', '模式乙篇', '模式丙篇'];

// ---------- 静态服务（dist + 可变暂存页） ----------
// 暂存页载荷（进程内变量，导航前由探针设定）：
// {stock: bool, plant: bool}——stock 写 IDB 存量并钉
// 池 id=default；plant 在 OPFS 根置同名文件。暂存页
// 完成预置后自跳应用根（location.replace('/')）。
let stagePayload = { stock: false, plant: false };
const stageHtml = () => `<!doctype html><meta charset="utf-8"><script>
(async () => {
const P = ${JSON.stringify(stagePayload)};
let result = 'ok';
try {
  localStorage.setItem('moment_pool_v1', 'default');
  if (P.plant) {
    const rootDir = await navigator.storage.getDirectory();
    // 健康启动后池目录已存在：先拆目录（应用已随导航
    // 卸载、句柄释放，偶发未落定则重试）再置同名文件；
    // 新鲜 profile 无目录、拆失败即忽略。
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
    args: ['--no-sandbox'],
    viewport: { width: 393, height: 852 },
    colorScheme: 'dark',
    hasTouch: true,
    userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Mobile/15E148 Safari/604.1',
  });
  const page = ctx.pages()[0] || (await ctx.newPage());
  return { ctx, page };
}

// 经暂存页预置并自跳应用（载荷在导航前设定）；预置
// 结果由暂存页写 LS mn_stage_result，调用方断言。
async function stageBoot(page, payload) {
  stagePayload = payload;
  await page.goto(BASE + '__stage.html', { waitUntil: 'load' });
  // 等自跳落地应用根。
  await page.waitForURL(BASE, { timeout: 15000 }).catch(() => {});
  return page.evaluate(() => localStorage.getItem('mn_stage_result')).catch(() => null);
}

const readDiag = (page) => page.evaluate(() => {
  try { const v = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); return Array.isArray(v) ? v : []; } catch { return []; }
}).catch(() => []);

async function waitDiag(page, pred, timeout = 30000) {
  const t0 = Date.now(); let lines = [];
  while (Date.now() - t0 < timeout) {
    lines = await readDiag(page);
    if (pred(lines)) return lines;
    await sleep(400);
  }
  return lines;
}

const bannerText = (page) => page.evaluate(() => {
  const el = document.querySelector('.storage-readonly-banner');
  return el ? el.textContent.trim() : null;
}).catch(() => null);

const titlesPresent = async (page) => {
  const text = await page.evaluate(() => document.body.innerText).catch(() => '');
  return TITLES.every((t) => text.includes(t));
};

const readMarker = (page) => page.evaluate(() => new Promise((resolve) => {
  const req = indexedDB.open('moment-web', 2);
  req.onsuccess = () => {
    const db = req.result;
    if (!db.objectStoreNames.contains('kv')) { resolve('no-kv'); return; }
    const get = db.transaction('kv', 'readonly').objectStore('kv').get('session_fallback_ts');
    get.onsuccess = () => resolve(get.result === undefined ? null : String(get.result));
    get.onerror = () => resolve('err');
  };
  req.onerror = () => resolve('err');
  req.onblocked = () => resolve('blocked');
})).catch(() => 'err');

const clearBlock = (page) => page.evaluate(async () => {
  const rootDir = await navigator.storage.getDirectory();
  await rootDir.removeEntry('.opfs-moment');
  return true;
}).catch(() => false);

// 健康迁移启动（S0 本体，S1/S4 前置共用）：种库 → 迁
// 移入 SQLite → 三篇在场、无横幅。
async function healthyMigratedBoot(tag, page) {
  const sr = await stageBoot(page, { stock: true, plant: false });
  ok(`${tag} 暂存种库成功`, sr === 'ok', String(sr));
  const lines = await waitDiag(page, (ls) => ls.some((l) => l.includes('load source=sqlite')), 30000);
  ok(`${tag} load source=sqlite`, lines.some((l) => l.includes('load source=sqlite memos=3')),
    lines.filter((l) => l.includes('load source')).join(' | ').slice(0, 120));
  ok(`${tag} migrate ok 记行`, lines.some((l) => l.includes('migrate ok memos=3')),
    lines.filter((l) => l.includes('migrate ok')).join(' | ').slice(0, 120));
  ok(`${tag} backend mode=dual 记行`, lines.some((l) => l.includes('backend mode=dual')));
  await sleep(800);
  ok(`${tag} 无存储横幅`, (await bannerText(page)) === null);
  ok(`${tag} 三篇标题在场`, await titlesPresent(page));
  return lines;
}

// ---------- S0 健康正对照 ----------
{
  const { ctx, page } = await launch('mn-mode-s0-');
  await healthyMigratedBoot('S0', page);
  await ctx.close();
}

// ---------- S1 定案负对照 + S2 粘滞负对照（同 profile 续） ----------
{
  const { ctx, page } = await launch('mn-mode-s1-');
  await healthyMigratedBoot('S1 前置', page);
  const sr1 = await stageBoot(page, { stock: false, plant: true });
  ok('S1 失败面预置成功', sr1 === 'ok', String(sr1));
  const lines = await waitDiag(page, (ls) => ls.some((l) => l.includes('session idb fallback')), 45000);
  const fb = lines.find((l) => l.includes('session idb fallback')) || '';
  ok('S1 定案行在场', !!fb, fb.slice(0, 160));
  ok('S1 定案经重探（attempts=4）', fb.includes('attempts=4'), fb.slice(0, 160));
  ok('S1 strike 行在场（重探实动）', lines.some((l) => l.includes('sqlite unavailable strike 1/3')),
    lines.filter((l) => l.includes('strike')).join(' | ').slice(0, 120));
  const bt = await bannerText(page);
  ok('S1 session 横幅在场', !!bt && bt.includes('备用存储'), bt || 'none');
  ok('S1 非无痕支文案', !!bt && !bt.includes('无痕'), bt || 'none');
  ok('S1 marker 已落 IDB kv', /^\d+$/.test((await readMarker(page)) || ''), String(await readMarker(page)));
  ok('S1 数据面 IDB 三篇在场', await titlesPresent(page));

  // S2：撤除失败面 → 冷启（整页重载）恢复。
  ok('S2 失败面撤除成功', await clearBlock(page));
  await page.reload({ waitUntil: 'load' });
  const lines2 = await waitDiag(page, (ls) => ls.some((l) => l.includes('session fallback recovered')), 30000);
  ok('S2 recovered 行在场', lines2.some((l) => l.includes('session fallback recovered: idb re-migrated to sqlite')),
    lines2.filter((l) => l.includes('session fallback')).join(' | ').slice(0, 160));
  ok('S2 本启 load source=sqlite', lines2.some((l) => l.includes('load source=sqlite')));
  await sleep(800);
  ok('S2 横幅消失', (await bannerText(page)) === null);
  ok('S2 marker 已清', (await readMarker(page)) === null, String(await readMarker(page)));
  ok('S2 三篇仍在场', await titlesPresent(page));
  await ctx.close();
}

// ---------- S3 瞬时吸收 ----------
{
  const { ctx, page } = await launch('mn-mode-s3-');
  const nav = stageBoot(page, { stock: true, plant: true });
  // 见首个 strike 行即撤除失败面：其后重探应成功。
  let struck = false;
  const t0 = Date.now();
  while (Date.now() - t0 < 30000 && !struck) {
    const ls = await readDiag(page);
    if (ls.some((l) => l.includes('sqlite unavailable strike'))) struck = true;
    else await sleep(150);
  }
  ok('S3 strike 行捕获（重探已启动）', struck);
  if (struck) ok('S3 失败面中途撤除', await clearBlock(page));
  ok('S3 暂存预置成功', (await nav) === 'ok');
  const lines = await waitDiag(page, (ls) => ls.some((l) => l.includes('recovered after re-probes')), 30000);
  ok('S3 重探恢复行在场', lines.some((l) => l.includes('sqlite init recovered after re-probes')),
    lines.filter((l) => l.includes('recovered after')).join(' | ').slice(0, 120));
  ok('S3 无定案行（未降级）', !lines.some((l) => l.includes('session idb fallback')));
  ok('S3 同启完成迁移 load source=sqlite', lines.some((l) => l.includes('load source=sqlite memos=3')));
  await sleep(800);
  ok('S3 无存储横幅', (await bannerText(page)) === null);
  ok('S3 三篇标题在场', await titlesPresent(page));
  await ctx.close();
}

// ---------- S4 多标签独占不回退化 ----------
{
  const { ctx, page: pageA } = await launch('mn-mode-s4-');
  await healthyMigratedBoot('S4 第一页', pageA);
  const pageB = await ctx.newPage();
  await pageB.goto(BASE, { waitUntil: 'load' });
  let blocked = false;
  const t0 = Date.now();
  while (Date.now() - t0 < 30000 && !blocked) {
    blocked = await pageB.evaluate(() => !!document.querySelector('.storage-blocked')).catch(() => false);
    if (!blocked) await sleep(500);
  }
  ok('S4 第二页 occupied 阻断层在场', blocked);
  ok('S4 第二页无只读/会话横幅（不回退化）', (await bannerText(pageB)) === null);
  const linesB = await waitDiag(pageB, (ls) => ls.some((l) => l.includes('storage occupied by another tab')), 15000);
  ok('S4 occupied 记行在场', linesB.some((l) => l.includes('storage occupied by another tab')),
    linesB.filter((l) => l.includes('occupied')).join(' | ').slice(0, 120));
  await pageA.close();
  let took = false;
  const t1 = Date.now();
  while (Date.now() - t1 < 45000 && !took) {
    const gone = await pageB.evaluate(() => !document.querySelector('.storage-blocked')).catch(() => false);
    if (gone && (await titlesPresent(pageB))) took = true;
    else await sleep(500);
  }
  ok('S4 关第一页后第二页自动接管', took);
  ok('S4 接管后仍无横幅', (await bannerText(pageB)) === null);
  await ctx.close();
}

server.close();
L(fails === 0 ? 'ALL PASS' : `${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);

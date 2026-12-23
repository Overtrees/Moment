// 探针：易失上下文（无痕）冷启构成与预算
// （fix_web_ephemeral_boot_slow，用户 2026-12-23 真机
// 无痕冷启约 26s、救援条在场约 18s；硬目标三模式
// 冷启 ≤3s 进首页可交互、救援条不出现）。
// 定因（WebKit 全新上下文限速量测）：主 wasm 此前三下
// （preload as=fetch 不被胶水 fetch 复用 + SW install
// addAll CORE + 胶水 fetch）、存储 wasm 两下（SW addAll
// + Worker 预热 spawn），易失上下文 HTTP 缓存不保留、
// force-cache 不去重。根治：head 单 fetch 承诺供
// init()、SW CORE 只留小件双 wasm/图标/语言包延后
// PRECACHE_BIG、OPFS 主线程预探拒绝不 spawn 预热。
// 行为锁（负对照即旧形态三下/两下必红）：
// ① 全新上下文首启主 wasm 恰一下、存储 wasm 零下；
// ② 2000KB/s 档 init ≤3000ms 且救援条不出现（本机
// VM CPU 口径：localhost nav 约 0.5s，真实带宽/算力
// 以真机三模式终判为准，档位构成见输出矩阵行）；
// ③ BOOT timeline 决策行 wasm_entries=1；
// ④ seed 冷启 attach reconcile ok（manifest 空态不
// 误报 unparseable）；
// ⑤ 正常模式二启（SW 已装+延后预缓存完成）wasm
// 零网络下载、开屏退场 ≤3000ms。
// PWA standalone 冷启本探针不可模拟，列真机一趟。
import { webkit } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';
import { makeChecker } from './lib/harness.mjs';

const distDir = path.resolve(process.argv[2] || 'rust/apps/web/dist');
const RATE = Number(process.env.RATE_KBPS || 2000) * 1024;
const PORT = 8249;
const BASE = `http://localhost:${PORT}/`;
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png' };
const chk = makeChecker();
const ok = chk.ok;

let nextSlot = 0;
let bytesServed = 0;
const reqLog = [];
const gzCache = new Map();
// 供数形态对齐生产（fix_web_precompressed_br11）：
// 双 wasm 生产为 br11 预压缩 wire，探针同形态供数
// （此前 gzip6 供数比生产 wire 还大、预算口径失真）；
// 其余小件边缘即时压缩，gzip6 近似。
function bodyFor(file) {
  if (!gzCache.has(file)) {
    const raw = fs.readFileSync(file);
    gzCache.set(file, file.endsWith('_bg.wasm')
      ? zlib.brotliCompressSync(raw, { params: { [zlib.constants.BROTLI_PARAM_QUALITY]: 11 } })
      : zlib.gzipSync(raw, { level: 6 }));
  }
  return gzCache.get(file);
}
const server = http.createServer((req, res) => {
  const p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  const file = path.join(distDir, p === '/' ? 'index.html' : p);
  if (!fs.existsSync(file) || fs.statSync(file).isDirectory()) { res.writeHead(404); res.end('nf'); return; }
  const gz = bodyFor(file);
  const now = Date.now();
  const start = Math.max(now, nextSlot);
  nextSlot = start + (gz.length / RATE) * 1000;
  bytesServed += gz.length;
  reqLog.push(p);
  const finger = /moment-web[.-][a-f0-9]{10}/.test(p) || p.includes('/snippets/');
  setTimeout(() => {
    res.writeHead(200, {
      'Content-Type': MIME[path.extname(file)] || 'application/octet-stream',
      'Content-Encoding': p.endsWith('_bg.wasm') ? 'br' : 'gzip',
      'Cross-Origin-Opener-Policy': 'same-origin',
      'Cross-Origin-Embedder-Policy': 'require-corp',
      'Cross-Origin-Resource-Policy': 'same-origin',
      'Cache-Control': finger ? 'public, max-age=31536000, immutable' : 'no-cache',
    });
    const dur = (gz.length / RATE) * 1000;
    const chunks = Math.max(1, Math.min(40, Math.ceil(dur / 100)));
    const per = Math.ceil(gz.length / chunks);
    let i = 0;
    const step = () => {
      if (i >= gz.length) { res.end(); return; }
      res.write(gz.subarray(i, i + per)); i += per;
      setTimeout(step, dur / chunks);
    };
    step();
  }, start - now);
});
await new Promise((r) => server.listen(PORT, r));
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function loadOnce(page) {
  bytesServed = 0; reqLog.length = 0; nextSlot = 0;
  await page.evaluate(() => { try { localStorage.removeItem('moment_boot_ok'); } catch {} }).catch(() => {});
  const t0 = Date.now();
  let initMs = null, splashGoneMs = null, barSeen = false;
  const gotoP = page.goto(BASE, { waitUntil: 'commit', timeout: 120000 }).catch(() => {});
  while (Date.now() - t0 < 90000) {
    const st = await page.evaluate(() => {
      let boot = null;
      try { boot = localStorage.getItem('moment_boot_ok'); } catch {}
      return {
        boot,
        splash: !!(document.getElementById('mn-splash-static') || document.getElementById('mn-splash')),
        bar: !!document.getElementById('mn-rescue-bar'),
      };
    }).catch(() => null);
    if (st) {
      const now = Date.now() - t0;
      if (st.bar) barSeen = true;
      if (st.boot && initMs === null) {
        try { const o = JSON.parse(st.boot); if (o.s === 'init' || o.s === 'ready') initMs = now; } catch {}
      }
      if (!st.splash && splashGoneMs === null && initMs !== null) splashGoneMs = now;
      if (initMs !== null && splashGoneMs !== null) break;
    }
    await sleep(150);
  }
  await gotoP;
  // 请求账在开屏退场时冻结：其后 PRECACHE_BIG 后台
  // 预缓存下载不计入首启关键路径。
  const frozen = { gzKB: Math.round(bytesServed / 1024), reqs: [...reqLog] };
  await sleep(2000); // diag 落盘与 attach 对账在开屏退场后
  const diag = await page.evaluate(() => {
    try { const v = JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); return Array.isArray(v) ? v.map(String) : []; } catch { return []; }
  }).catch(() => []);
  return { initMs, splashGoneMs, barSeen, ...frozen, diag };
}

const browser = await webkit.launch();
const ctx = await browser.newContext();
const page = await ctx.newPage();

// ①-④ 易失首启（全新上下文，OPFS 拒绝同真机无痕签名）
const first = await loadOnce(page);
console.log(`ephemeral first rate=${RATE / 1024}KB/s initMs=${first.initMs} splashGoneMs=${first.splashGoneMs} gzKB=${first.gzKB} bar=${first.barSeen}`);
const mainWasm = first.reqs.filter((p) => /moment-web-[a-f0-9]{10}_bg\.wasm$/.test(p)).length;
const storageWasm = first.reqs.filter((p) => p.includes('moment_storage_worker_bg.wasm')).length;
ok('① 主 wasm 恰一下（旧形态三下为负对照）', mainWasm === 1, `n=${mainWasm}`);
ok('① 存储 wasm 零下（预热 OPFS 门控+CORE 延后）', storageWasm === 0, `n=${storageWasm}`);
ok('② init ≤3000ms（2000KB/s 档本机口径）', first.initMs !== null && first.initMs <= 3000, `initMs=${first.initMs}`);
ok('② 救援条不出现', !first.barSeen, '');
const bootLine = first.diag.filter((l) => l.includes('BOOT timeline')).pop() || '';
ok('③ BOOT timeline wasm_entries=1', bootLine.includes('wasm_entries=1'), bootLine.slice(-120));
ok('④ 首启无 manifest unparseable 误报',
  !first.diag.some((l) => l.includes('manifest unparseable')), '');

// ⑤ 正常模式二启：等延后预缓存落盘后 reload
let precached = false;
for (let i = 0; i < 60 && !precached; i++) {
  precached = await page.evaluate(async () => {
    for (const name of await caches.keys()) {
      const c = await caches.open(name);
      const keys = await c.keys();
      if (keys.some((r) => r.url.includes('_bg.wasm'))) return true;
    }
    return false;
  }).catch(() => false);
  if (!precached) await sleep(1000);
}
ok('⑤ 延后预缓存双 wasm 落盘', precached, '');
const second = await loadOnce(page);
console.log(`normal second rate=${RATE / 1024}KB/s initMs=${second.initMs} splashGoneMs=${second.splashGoneMs} gzKB=${second.gzKB} bar=${second.barSeen}`);
const mainWasm2 = second.reqs.filter((p) => /moment-web-[a-f0-9]{10}_bg\.wasm$/.test(p)).length;
ok('⑤ 二启主 wasm 零网络下载（SW 缓存命中）', mainWasm2 === 0, `n=${mainWasm2} gzKB=${second.gzKB}`);
ok('④ 二启 attach reconcile ok 真跑（manifest 空态单源）',
  second.diag.some((l) => l.includes('attach reconcile ok')) &&
  !second.diag.some((l) => l.includes('manifest unparseable')),
  second.diag.filter((l) => l.includes('attach')).slice(-1).join('').slice(-120));
ok('⑤ 二启开屏退场 ≤3000ms 且救援条不出现',
  second.splashGoneMs !== null && second.splashGoneMs <= 3000 && !second.barSeen,
  `splashGoneMs=${second.splashGoneMs}`);

await ctx.close();
await browser.close();
server.close();
chk.finish();

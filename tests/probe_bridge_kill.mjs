// 专用探针：存储桥杀 Worker 夹具（fix_b3_rpc_reliability，
// B-3 根治验收）。2026-12-03 Web 合流批随迁：编辑保存
// RPC 已由 B-7 改 save_memo（单篇增量），本探针判据的
// cmd 名与成功行口径同步改判（机制不变：超时/拆除/
// re-init 三行与旧 save_sync 口径同构）。旧形态下 Worker 被浏览器回收/终止后，
// 在途 RPC 永久挂起、无错误事件、bridge() 只判存在不判
// 存活——保存可静默卡死整会话。本探针在 dual（SQLite
// 双写）形态下实证新机制四步：
//   K1 正常路径：首启基线 save_memo 成功 + reload 二启
//      走 SQLite 桥 load（Diag load source=sqlite；全新
//      档首启两后端皆空走种子路径、不记 load 行，故 load
//      判据置于二启）、行为零变化基线；
//   K2 杀桥：经 Playwright workers() 找到 storage-
//      worker 并在 Worker 内 self.close()（模拟浏览器
//      回收——主线程收不到任何错误事件，正是旧形态的
//      盲区）；
//   K3 有界失败：再次键入触发的 save_memo 必须在写面
//      超时（60s）内以 Diag「rpc timeout cmd=save_memo」
//      +「bridge teardown: rpc timeout」两行落地，不许
//      无限挂起；
//   K4 新桥恢复：再键入 → rpc 经存活检查重建桥、
//      re-init 门补跑 init（Diag「bridge re-init before
//      save_memo」），随后 save_memo 成功行出现在拆除
//      行之后——后续请求走新桥成功。
// 全程不得有 wasm trap（pageerror 含 unreachable /
// moment_panic_v1 非空即红）。
// 用法：node probe_bridge_kill.mjs [baseURL|distDir]
//   baseURL（http 开头）= run_all 门禁口径；distDir 或
//   省略时自带 COOP/COEP 静态服务（默认仓内 dist）。
// 注意：K3 含 60s 写面超时等待，本探针总时长约 2 分钟。
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
const arg = process.argv[2] || '';
let BASE = arg.startsWith('http') ? arg : null;
let server = null;
if (!BASE) {
  const distDir = arg ? path.resolve(arg) : path.join(root, '..', 'rust', 'apps', 'web', 'dist');
  const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css', '.svg': 'image/svg+xml' };
  server = http.createServer((req, res) => {
    let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    if (p === '/') p = '/index.html';
    const file = path.join(distDir, p);
    fs.readFile(file, (err, data) => {
      res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
      res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
      res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
      if (err) { res.statusCode = 404; res.end('nf'); return; }
      res.setHeader('Content-Type', MIME[path.extname(file)] || 'application/octet-stream');
      res.end(data);
    });
  });
  await new Promise((r) => server.listen(8179, '127.0.0.1', r));
  BASE = 'http://127.0.0.1:8179/';
}
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const readDiag = (page) => page.evaluate(() => {
  try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch (e) { return []; }
});
async function waitDiag(page, pred, timeoutMs, label) {
  const t0 = Date.now();
  for (;;) {
    const lines = await readDiag(page);
    if (pred(lines)) return lines;
    if (Date.now() - t0 > timeoutMs) { L('… waitDiag timeout:', label); return lines; }
    await sleep(1000);
  }
}

const ctx = await browser.newContext();
const page = await ctx.newPage();
const pageErrors = [];
page.on('pageerror', (e) => pageErrors.push(String(e && e.message || e)));

try {
  await page.goto(BASE, { waitUntil: 'load' });
  // K1：SQLite 桥正常路径。判据口径（2026-12-03 tree 两轮实测校准）：
  // 全新档两后端皆空时 load_state 在 load_all 后提前返回 None 走种子路径、
  // 不记 load source 行——故 load 记行须在已有库的二启验证；首启只验桥可用
  // （基线 save_memo 成功）。冷启预算放宽：共享构建机整机争用下 4MB wasm
  // 冷启 + SAH 池初始化可达 ~2 分钟，等待预算按 180s 给，判据本身不变。
  let lines = await waitDiag(page, (ls) => ls.some((l) => l.includes('backend mode=dual')), 180000, 'backend mode=dual');
  ok('K1 首启 dual 形态入桥', lines.some((l) => l.includes('backend mode=dual')),
    lines.filter((l) => l.includes('backend mode')).join(' | '));

  // 打开首篇种子备忘进编辑器（列表卡点按）。
  await page.locator('.page-current .container .list-item, .page-current .container .img-card').first().click();
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  const para = page.locator('.editor-body [data-bid]').first();
  await para.click();

  // K1 基线保存：键入 → save_memo 成功行。
  let off = (await readDiag(page)).length;
  await page.keyboard.type('X');
  lines = await waitDiag(page, (ls) => ls.slice(off).some((l) => /save_memo upserted=/.test(l)), 60000, 'baseline save_memo');
  ok('K1 基线保存 save_memo 成功（正常路径零变化）', lines.slice(off).some((l) => /save_memo upserted=/.test(l)),
    lines.slice(off).filter((l) => l.includes('save_memo')).join(' | '));

  // K1 二启 load 路径：reload 后库已在 SQLite，load_all 必记 load source 行。
  off = (await readDiag(page)).length;
  await page.reload({ waitUntil: 'load' });
  lines = await waitDiag(page, (ls) => ls.slice(off).some((l) => l.includes('load source=sqlite')), 180000, 'load source=sqlite (2nd boot)');
  ok('K1 二启走 SQLite 桥 load（load source=sqlite）', lines.slice(off).some((l) => l.includes('load source=sqlite')),
    lines.slice(off).filter((l) => l.includes('load source') || l.includes('load_all failed')).join(' | '));
  // 回到编辑器（供 K2 后续键入）。
  await page.locator('.page-current .container .list-item, .page-current .container .img-card').first().click();
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await page.locator('.editor-body [data-bid]').first().click();

  // K2：杀 Worker（Worker 内 self.close，主线程无事件）。
  const workers = page.workers();
  const sw = workers.find((w) => w.url().includes('storage-worker'));
  ok('K2 storage-worker 在册可杀', !!sw, workers.map((w) => w.url()).join(','));
  if (sw) await sw.evaluate(() => self.close()).catch(() => {});
  await sleep(1000);
  ok('K2 Worker 已终止', !page.workers().some((w) => w.url().includes('storage-worker')));

  // K3：再键入 → save_memo 在写面超时内有界失败 + 拆除记账。
  off = (await readDiag(page)).length;
  const tKill = Date.now();
  await page.keyboard.type('Y');
  lines = await waitDiag(page, (ls) => ls.slice(off).some((l) => l.includes('rpc timeout cmd=save_memo')), 90000, 'rpc timeout');
  const timeoutLine = lines.slice(off).find((l) => l.includes('rpc timeout cmd=save_memo')) || '';
  ok('K3 在途保存超时有界失败（Diag rpc timeout）', !!timeoutLine, timeoutLine);
  ok('K3 超时在写面 60s + 余量内落地', !!timeoutLine && Date.now() - tKill < 80000, `elapsed=${Date.now() - tKill}ms`);
  ok('K3 整桥拆除记账（bridge teardown）', lines.slice(off).some((l) => l.includes('bridge teardown: rpc timeout cmd=save_memo')),
    lines.slice(off).filter((l) => l.includes('teardown')).join(' | '));

  // K4：再键入 → 存活检查重建桥 + re-init 门 + 保存成功。
  off = (await readDiag(page)).length;
  await page.keyboard.type('Z');
  lines = await waitDiag(page, (ls) => ls.slice(off).some((l) => /save_memo upserted=/.test(l)), 45000, 'recovery save_memo');
  const tail = lines.slice(off);
  const idxReinit = tail.findIndex((l) => l.includes('bridge re-init before save_memo'));
  const idxSave = tail.findIndex((l) => /save_memo upserted=/.test(l));
  ok('K4 re-init 门补跑 init（bridge re-init before save_memo）', idxReinit >= 0, tail.filter((l) => l.includes('re-init')).join(' | '));
  ok('K4 后续保存走新桥成功（save_memo 成功行在 re-init 后）', idxSave > idxReinit && idxReinit >= 0,
    tail.filter((l) => l.includes('save_memo')).join(' | '));

  const panic = await page.evaluate(() => localStorage.getItem('moment_panic_v1') || '');
  ok('全程无 wasm trap（pageerror 无 unreachable、panic 键为空）',
    !pageErrors.some((e) => e.includes('unreachable')) && !panic,
    pageErrors.join(' | ').slice(0, 200));
} finally {
  await ctx.close().catch(() => {});
  await browser.close().catch(() => {});
  if (server) server.close();
}
L(fails === 0 ? 'ALL PASS' : `FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);

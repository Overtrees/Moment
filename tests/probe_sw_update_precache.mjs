// 专用探针：SW 更新代 install 预缓存 BIG 后才激活
// （fix_web_coldstart_update_precache，2026-12-26 内置
// 浏览器换代首屏 45s+ 定因）。守的行为：慢链路换代时
// 旧版继续供页秒进、更新提示出现即新 wasm 已落缓存、
// 点更新刷新缓存命中秒进且救援条不出。旧形态（更新代
// 只装 CORE 即激活）下点更新后新 wasm 落启动关键路径，
// 限速档启动屏 >10s 且救援条误报，本探针即红。
// 用法：node probe_sw_update_precache.mjs [distDir]
import { makeChecker, launchBrowser, distArg, sleep } from './lib/harness.mjs';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';

const distDir = distArg();
const PORT = 8213;
const BASE = `http://localhost:${PORT}/`;
const AF = fs.readdirSync(distDir)
  .find((f) => /^moment-web\.[a-f0-9]{10}\.js$/.test(f))
  .match(/\.([a-f0-9]{10})\./)[1];
const chk = makeChecker();
const ok = chk.ok;

let throttleBps = 0;
const serveDir = fs.mkdtempSync(path.join(os.tmpdir(), 'swprecache-serve-'));
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css' };
const server = http.createServer({ keepAliveTimeout: 30000 }, (req, res) => {
  let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  if (p === '/') p = '/index.html';
  fs.readFile(path.join(serveDir, p), (err, data) => {
    if (err) { res.writeHead(404); res.end('nf'); return; }
    res.writeHead(200, {
      'Content-Type': MIME[path.extname(p)] || 'application/octet-stream',
      'Cache-Control': 'no-store',
      'Cross-Origin-Opener-Policy': 'same-origin',
      'Cross-Origin-Embedder-Policy': 'require-corp',
      'Cross-Origin-Resource-Policy': 'same-origin',
    });
    if (throttleBps && /moment-web-[a-f0-9]{10}_bg\.wasm$/.test(p)) {
      let off = 0; const chunk = 65536;
      const tick = () => {
        if (off >= data.length) { res.end(); return; }
        const n = Math.min(chunk, data.length - off);
        res.write(data.subarray(off, off + n)); off += n;
        setTimeout(tick, n / throttleBps * 1000);
      };
      tick();
    } else res.end(data);
  });
});
await new Promise((r) => server.listen(PORT, r));

function stage(ver, af) {
  fs.rmSync(serveDir, { recursive: true, force: true });
  fs.cpSync(distDir, serveDir, { recursive: true });
  for (const f of fs.readdirSync(serveDir)) {
    if (f.includes(AF)) fs.renameSync(path.join(serveDir, f), path.join(serveDir, f.replace(AF, af)));
  }
  for (const f of ['index.html', 'sw.js', `moment-web.${af}.js`]) {
    const fp = path.join(serveDir, f);
    let s = fs.readFileSync(fp, 'utf8').split(AF).join(af);
    if (f === 'sw.js') s = s.replace(/VERSION = '[^']+'/, `VERSION = '${ver}'`);
    fs.writeFileSync(fp, s);
  }
}

const cacheHas = (page, name) => page.evaluate(async (n) => {
  for (const k of await caches.keys()) {
    const c = await caches.open(k);
    if (await c.match('./' + n, { ignoreSearch: true })) return true;
  }
  return false;
}, name);
async function waitCache(page, name, timeoutMs) {
  const t0 = Date.now();
  while (Date.now() - t0 < timeoutMs) {
    if (await cacheHas(page, name)) return true;
    await sleep(500);
  }
  return false;
}

const browser = await launchBrowser();
const ctx = await browser.newContext({ viewport: { width: 390, height: 844 } });
const page = await ctx.newPage();

// 代 A 首启 + BIG 预缓存落盘（首装延后口径不变）
stage('genaaaaaaa', 'aaaaaaaaaa');
await page.goto(BASE, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 60000 });
ok('A 首启进首页', true);
ok('A BIG 预缓存落盘（首装延后）',
  await waitCache(page, 'moment-web-aaaaaaaaaa_bg.wasm', 60000));

// 换代 B + 主 wasm 限速 400KB/s（raw 4.0MB≈10s；真机
// wire 1.15MB@37KB/s≈31s，同量级）。install 期预缓存
// 期间旧版供页，首刷须秒进且仍跑 A。
stage('genbbbbbbb', 'bbbbbbbbbb');
throttleBps = 400 * 1024;
let t0 = Date.now();
await page.reload({ waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 60000 });
const firstMs = Date.now() - t0;
ok('换代首刷旧版供页秒进', firstMs < 8000, firstMs + 'ms');
ok('换代首刷仍跑旧代 wasm',
  (await page.evaluate(() => window.__mnWasmUrl)).includes('aaaaaaaaaa'));

// 更新提示出现 ⇒ B wasm 已落缓存（install 门）
await page.waitForSelector('#mn-swupd', { timeout: 90000 });
ok('更新提示出现时新 wasm 已预缓存',
  await cacheHas(page, 'moment-web-bbbbbbbbbb_bg.wasm'));

// 点更新刷新：缓存命中秒进、救援条不出
t0 = Date.now();
await page.click('#mn-swupd .mn-swupd-btn');
await page.waitForSelector('.list-item', { timeout: 60000 });
const updMs = Date.now() - t0;
ok('点更新刷新缓存命中秒进', updMs < 8000, updMs + 'ms');
ok('更新后跑新代 wasm',
  (await page.evaluate(() => window.__mnWasmUrl)).includes('bbbbbbbbbb'));
ok('全程救援条不出', !(await page.$('#mn-rescue-bar')));

await browser.close();
server.close();
console.log(chk.fails === 0
  ? `SW-UPDATE-PRECACHE PROBE ${chk.total}/${chk.total} PASS`
  : `SW-UPDATE-PRECACHE PROBE FAILURES: ${chk.fails}`);
process.exit(chk.fails === 0 ? 0 : 1);

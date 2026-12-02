// 陈旧外壳排除探针（fix_web_splash_bands_r2 必查 3）：
// 复现用户设备状态——旧版外壳的 SW 已装机（VERSION 与
//  wasm 戳同值、index-only 部署后 sw.js 字节不变），服务
// 端 index 已换新。验导航实际拿到哪一版：
//  A 相：旧 index（8f0da051，theme #2379DC、无
//    MN-ROOT-GEN）首访，SW 装机并接管；
//  B 相：服务端 index 换新（c5186325，theme #3594F5、
//    MN-ROOT-GEN 在位），sw.js 字节一字不变（VERSION
//    同为占位戳）——重载与新开页签各验运行文档签名；
//  C 相：断网重载，验缓存回落的是最新已缓存版（新版）。
// SW 源码口径（网络优先导航）若成立，B 相必即时新版、
// 陈旧外壳证伪；若 B 相仍旧版，则真机「问题依旧」主因
// 在此、须另行根治（如 index 部署联动 SW 版本）。
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const CHROME_EXE = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const NEW_HTML = fs.readFileSync(path.join(ROOT, 'rust/apps/web/index.html'), 'utf8');
const OLD_HTML = execFileSync('git', ['-C', path.join(ROOT, '..', 'Moment'), 'show', '8f0da051:rust/apps/web/index.html'], { encoding: 'utf8', maxBuffer: 4 * 1024 * 1024 });
const SW_JS = fs.readFileSync(path.join(ROOT, 'rust/apps/web/sw.js'), 'utf8').replace('__VERSION__', 'framesr2');
const PNG1 = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==', 'base64');

let fails = 0;
const ok = (name, cond, detail = '') => { console.log((cond ? '✓ ' : '✗ ') + name + (detail ? ' — ' + detail : '')); if (!cond) fails++; };

let currentIndex = OLD_HTML;
const server = http.createServer((req, res) => {
  const u = new URL(req.url, 'http://x');
  const p = u.pathname;
  if (p === '/' || p === '/index.html') { res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=0, must-revalidate' }); res.end(currentIndex); }
  else if (p === '/sw.js') { res.writeHead(200, { 'Content-Type': 'text/javascript', 'Cache-Control': 'public, max-age=0, must-revalidate' }); res.end(SW_JS); }
  else if (p === '/moment-web.js') { res.writeHead(200, { 'Content-Type': 'text/javascript' }); res.end('export default function init() {}'); }
  else if (p === '/manifest.json' || p.startsWith('/lang/')) { res.writeHead(200, { 'Content-Type': 'application/json' }); res.end('{}'); }
  else if (p.endsWith('.png')) { res.writeHead(200, { 'Content-Type': 'image/png' }); res.end(PNG1); }
  else if (p.endsWith('.wasm')) { res.writeHead(200, { 'Content-Type': 'application/wasm' }); res.end(Buffer.alloc(8)); }
  else { res.writeHead(404); res.end('nf'); }
});
await new Promise((r) => server.listen(0, '127.0.0.1', r));
const BASE = `http://127.0.0.1:${server.address().port}/`;

const profile = fs.mkdtempSync(path.join(os.tmpdir(), 'swprofile-'));
const ctx = await chromium.launchPersistentContext(profile, { executablePath: CHROME_EXE, args: ['--no-sandbox'], viewport: { width: 393, height: 852 } });
const page = await ctx.newPage();
const themeLight = () => page.evaluate(() => {
  const m = document.querySelector('meta[name="theme-color"][media*="light"]') || document.querySelector('meta[name="theme-color"]');
  return m ? m.getAttribute('content') : null;
});

// ── A 相：旧外壳装机 ──────────────────────────────────
await page.goto(BASE, { waitUntil: 'load' });
let controlled = true;
try {
  await page.waitForFunction(() => !!(navigator.serviceWorker && navigator.serviceWorker.controller), null, { timeout: 9000 });
} catch (e) { controlled = false; }
ok('A 相 SW 装机并接管', controlled);
ok('A 相运行文档 = 旧版签名', (await themeLight()) === '#2379DC', 'theme=' + (await themeLight()));
const cacheNames = await page.evaluate(() => caches.keys());
ok('A 相缓存代 moment-framesr2 在位', cacheNames.includes('moment-framesr2'), JSON.stringify(cacheNames));

// ── B 相：服务端换新 index（sw.js 字节不变）──────────
currentIndex = NEW_HTML;
await page.reload({ waitUntil: 'load' });
let newAfterReload = false;
try {
  await page.waitForFunction(() => {
    const m = document.querySelector('meta[name="theme-color"][media*="light"]');
    return m && m.getAttribute('content') === '#3594F5';
  }, null, { timeout: 9000 });
  newAfterReload = true;
} catch (e) {}
ok('B 相重载即运行新版（网络优先导航成立）', newAfterReload, 'theme=' + (await themeLight()));
const hasRootGen = await page.evaluate(() => document.documentElement.outerHTML.includes('MN-ROOT-GEN'));
ok('B 相新版 MN-ROOT-GEN 在运行文档内', hasRootGen);
// 新开页签（用户另开标签访问同站）
const page2 = await ctx.newPage();
await page2.goto(BASE, { waitUntil: 'load' });
const t2 = await page2.evaluate(() => {
  const m = document.querySelector('meta[name="theme-color"][media*="light"]');
  return m ? m.getAttribute('content') : null;
});
ok('B 相新开页签亦运行新版', t2 === '#3594F5', 'theme=' + t2);

// ── C 相：断网回落最新缓存 ────────────────────────────
await ctx.setOffline(true);
await page.reload({ waitUntil: 'load' }).catch(() => {});
const tOff = await themeLight().catch(() => null);
ok('C 相断网回落 = 新版缓存（非旧版）', tOff === '#3594F5', 'theme=' + tOff);
await ctx.setOffline(false);

await ctx.close();
server.close();
fs.rmSync(profile, { recursive: true, force: true });
console.log(fails === 0 ? 'SWUPDATE ALL PASS' : `SWUPDATE FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);

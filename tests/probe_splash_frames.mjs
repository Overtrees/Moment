// 开屏帧级收敛探针（feat_web_splash_rust_page，2026-12-02
// 改判）：真实 dist 全程 rAF 逐帧审计——旧 stub 模型
// （Part A/B/C）随外壳开屏退役整删，像素场判读已由
// probe_splash_replica 的 S1/S10b/S11 在真应用上守，本
// 探针只守帧级收敛一面（F-F）：
//  收敛定义 = html/body/theme-color 三面两两 dev ≤1
//  且 theme 非空、开屏场已撤（SVG 件卸载）。
//  判据（双 scheme 各一轮）：
//   - convT（首次收敛帧）与 Diag exit 拍相差 ≤2 帧
//     （≈50ms）——收敛与退出同拍，不是退出后补写；
//   - exit 拍前 theme 恒缺席、开屏场恒在位（themeViol /
//     gradAbsentViol = 0；场面 = SVG 单件底矩形在 DOM，
//     fix_web_splash_gradient_coverage 改判：场不再是
//     body 渐变、根上恒零背景层）：开屏期场只由 SVG
//     件呈现的结构帧证；
//   - end（卸载）后场恒撤（gradViol = 0）、收敛后不散
//     开（violAfter = 0）、边缘条全程零在场；
//   - 画布几何审计：开屏在位帧 art 盒覆盖视口（fixed
//     视口锚满覆，geoAudit）。
// 相位时刻取应用 Diag（moment_diag_v1 的 SPLASH 行，
// performance.now 同钟）。负对照：现行生产 dist（外
// 壳形态）在本探针下 exit 相位不存在（Diag 无直接记
// 行）且收敛在退出末拍（convT ≫ exitT 口径无从成
// 立）、收敛前 theme 恒在位 → 必红。
// 用法：node tests/probe_splash_frames.mjs（自伺服真
// dist；REAL_DIST 可指归档 dist 做负对照）。
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const DIST = process.env.REAL_DIST || path.join(ROOT, 'rust/apps/web/dist');
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';

let fails = 0;
const ok = (name, cond, detail = '') => { console.log((cond ? '✓ ' : '✗ ') + name + (detail ? ' — ' + detail : '')); if (!cond) fails++; };

const MIME = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css' };
function serveDist() {
  const server = http.createServer((req, res) => {
    const url = decodeURIComponent(req.url.split('?')[0]);
    const rel = url === '/' ? 'index.html' : url.replace(/^\//, '');
    fs.readFile(path.join(DIST, rel), (err, data) => {
      if (err) { res.writeHead(404); res.end('nf'); return; }
      res.writeHead(200, { 'Content-Type': MIME[path.extname(rel)] || 'application/octet-stream', 'Cache-Control': 'no-store' });
      res.end(data);
    });
  });
  return new Promise((resolve) => server.listen(0, '127.0.0.1', () => resolve({ server, base: `http://127.0.0.1:${server.address().port}/` })));
}

const RECORDER = () => {
  window.__frames = [];
  function rec() {
    var el = document.getElementById('mn-splash');
    var art = document.querySelector('#mn-splash .mn-splash-art');
    var f = { at: Math.round(performance.now()), ih: window.innerHeight, iw: window.innerWidth, op: el ? parseFloat(getComputedStyle(el).opacity) : -1, present: !!el };
    if (document.documentElement) {
      f.html = getComputedStyle(document.documentElement).backgroundColor;
      // 场面（fix_web_splash_gradient_coverage）：场在
      // SVG 单件内——grad 面读场底矩形在位与否（根上
      // html/body 恒零背景层、不再读 body image）。
      f.grad = !!document.querySelector('#mn-splash .mn-splash-field-l');
    }
    f.body = document.body ? getComputedStyle(document.body).backgroundColor : null;
    var dk = !!(window.matchMedia && matchMedia('(prefers-color-scheme: dark)').matches);
    var meta = document.querySelector('meta[name="theme-color"][media*="' + (dk ? 'dark' : 'light') + '"]');
    f.theme = meta ? meta.getAttribute('content') : null;
    f.edges = document.querySelectorAll('.mn-splash-edge').length;
    if (art) { var r = art.getBoundingClientRect(); f.art = [Math.round(r.x * 10) / 10, Math.round(r.y * 10) / 10, Math.round(r.width * 10) / 10, Math.round(r.height * 10) / 10]; }
    window.__frames.push(f);
    requestAnimationFrame(rec);
  }
  requestAnimationFrame(rec);
};

function parseColor(s) {
  if (!s) return null;
  if (s[0] === '#') return [parseInt(s.slice(1, 3), 16), parseInt(s.slice(3, 5), 16), parseInt(s.slice(5, 7), 16)];
  const m = /(\d+),\s*(\d+),\s*(\d+)/.exec(s);
  return m ? [+m[1], +m[2], +m[3]] : null;
}
const dev = (a, b) => Math.max(Math.abs(a[0] - b[0]), Math.abs(a[1] - b[1]), Math.abs(a[2] - b[2]));

function audit(frames, stages) {
  const exitT = stages.exit, endT = stages.end;
  // 收敛定义（fix_web_splash_gradient_coverage 改判）：
  // 根三面（html/body/theme）恒等 + theme 在位。场面不
  // 入收敛定义——场是 SVG 件、随开屏件淡出（exit→end
  // 窗内合法在位），其存续以 exit/end 为界单独审。
  const conv = (f) => {
    const h = parseColor(f.html), b = parseColor(f.body), th = parseColor(f.theme);
    return !!(h && b && th && dev(h, b) <= 1 && dev(h, th) <= 1);
  };
  let convT = null, violAfter = 0, themeViol = 0, gradAbsentViol = 0, gradViol = 0, edgesSeen = 0;
  for (const f of frames) {
    if (f.edges) edgesSeen += f.edges;
    // theme 缺席面只验 exit 拍之前（claim 在 exit 同拍
    // 合法出现）；场在位面：exit 前开屏在位帧恒有场、
    // end（卸载）后恒无场。
    if (exitT != null && f.at < exitT) {
      if (f.theme !== null) themeViol++;
      if (f.present && !f.grad) gradAbsentViol++;
    }
    if (endT != null && f.at > endT + 50 && f.grad) gradViol++;
    if (convT === null) {
      if (conv(f)) convT = f.at;
    } else if (!conv(f)) {
      violAfter++;
    }
  }
  let geoBad = 0, geoN = 0;
  for (const f of frames) {
    if (!f.present || !f.art) continue;
    geoN++;
    const [ax, ay, aw, ah] = f.art;
    if (ax > 0.5 || ay > 0.5 || ax + aw < f.iw - 0.5 || ay + ah < f.ih - 0.5) geoBad++;
  }
  return { convT, exitT, endT, violAfter, themeViol, gradAbsentViol, gradViol, edgesSeen, geoBad, geoN, nFrames: frames.length };
}

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
for (const scheme of ['light', 'dark']) {
  const { server, base } = await serveDist();
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, colorScheme: scheme });
  const page = await ctx.newPage();
  await page.addInitScript(RECORDER);
  await page.goto(base, { waitUntil: 'commit' });
  // 先等开屏挂载（挂载前 #mn-splash 不存在、不得误判
  // 已卸载），再等卸载 + 半秒收敛尾。
  const endMount = Date.now() + 15000;
  let mounted = false;
  while (Date.now() < endMount) {
    mounted = await page.evaluate(() => !!document.getElementById('mn-splash'));
    if (mounted) break;
    await page.waitForTimeout(60);
  }
  const end = Date.now() + 15000;
  let gone = false;
  while (Date.now() < end) {
    gone = await page.evaluate(() => !document.getElementById('mn-splash'));
    if (gone) break;
    await page.waitForTimeout(60);
  }
  await page.waitForTimeout(500);
  // Diag 落盘有批处理延迟：等 end 行出现再读全序（exit
  // 行必在 end 之前同批落盘），免读到未刷盘的半截。
  let diagLines = [];
  const endWait = Date.now() + 4000;
  while (Date.now() < endWait) {
    diagLines = await page.evaluate(() => { try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch (e) { return []; } });
    if (diagLines.some((l) => l.includes('SPLASH phase end'))) break;
    await page.waitForTimeout(150);
  }
  const data = await page.evaluate(() => ({ frames: window.__frames || [] }));
  const stages = {};
  for (const ln of diagLines) {
    const m = ln.match(/SPLASH phase (\w+) t=(\d+)/);
    if (m) stages[m[1]] = +m[2];
  }
  const a = audit(data.frames, stages);
  const good = gone && a.convT !== null && a.exitT != null && Math.abs(a.convT - a.exitT) <= 50
    && a.violAfter === 0 && a.themeViol === 0 && a.gradAbsentViol === 0 && a.gradViol === 0
    && a.edgesSeen === 0 && a.geoBad === 0 && a.geoN > 0;
  ok(`F-F ${scheme} 同拍收敛（convT≈exitT、exit 前 theme 缺席/场在位、end 后场恒撤、收敛后不散开、几何覆盖）`, good, JSON.stringify(a));
  await ctx.close();
  server.close();
}
await browser.close();
console.log(fails === 0 ? 'ALL PASS' : `${fails} FAIL`);
process.exit(fails === 0 ? 0 : 1);

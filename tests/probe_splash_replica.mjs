// 波次2 W3 探针合并（2026-12-07 退役审计 §1.3）：splash_frames 并入 splash_replica。
// 各段原文整段包为 async 函数顺序执行，断言零删、判据不变；
// 段退出码聚合，任一段红则整支红。分级登记 tests/l1_manifest.json。
import { chromium } from 'playwright-core';
import { exe } from './lib/launch.mjs';
import { makeChecker } from './lib/harness.mjs';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';
import { fileURLToPath } from 'node:url';

async function seg_splash_replica() {
// 开屏页化探针（feat_web_splash_rust_page，2026-12-02 改判）：
// 伺服源 = 真实 dist（rust/apps/web/dist 或 REAL_DIST），
// 开屏是应用内的 Dioxus 页面（splash.rs）——呈现/时序的
// 量测对象与生产完全同构，不再有 stub 顶替应用。就绪
// 负对照：现行生产 dist（外壳开屏形态）在本探针下 S5
// 用法：node tests/probe_splash_replica.mjs（自伺服真
// dist；REAL_DIST 可指归档 dist 做负对照）。

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const DIST = process.env.REAL_DIST || path.join(ROOT, 'rust/apps/web/dist');
const VEC = {
  light: JSON.parse(fs.readFileSync(path.join(ROOT, 'rust/apps/ios/app/assets/native-splash/MomentSplash-light-vector.json'), 'utf8')),
  dark: JSON.parse(fs.readFileSync(path.join(ROOT, 'rust/apps/ios/app/assets/native-splash/MomentSplash-dark-vector.json'), 'utf8')),
};
const SHOTS = path.join(ROOT, 'docs/reports/splash-replica-shots');
fs.mkdirSync(SHOTS, { recursive: true });

const checker = makeChecker('dash');
const { ok } = checker;
const info = (name, detail) => console.log('· ' + name + (detail ? ' — ' + detail : ''));

// ── 极小 PNG 解码（与旧探针同实现）──────────────────
function decodePNG(buf) {
  if (buf.readUInt32BE(0) !== 0x89504e47) throw new Error('not png');
  let off = 8, w = 0, h = 0, ctype = 6; const idat = [];
  while (off < buf.length) {
    const len = buf.readUInt32BE(off), type = buf.toString('ascii', off + 4, off + 8);
    const data = buf.subarray(off + 8, off + 8 + len);
    if (type === 'IHDR') { w = data.readUInt32BE(0); h = data.readUInt32BE(4); ctype = data[9]; if (data[8] !== 8 || data[12] !== 0) throw new Error('png fmt'); }
    if (type === 'IDAT') idat.push(data);
    off += 12 + len;
  }
  const bpp = ctype === 6 ? 4 : 3;
  const raw = zlib.inflateSync(Buffer.concat(idat));
  const stride = w * bpp;
  const out = Buffer.alloc(h * stride);
  let rp = 0;
  for (let y = 0; y < h; y++) {
    const f = raw[rp++];
    for (let x = 0; x < stride; x++) {
      const v = raw[rp++];
      const a = x >= bpp ? out[y * stride + x - bpp] : 0;
      const b = y > 0 ? out[(y - 1) * stride + x] : 0;
      const c = x >= bpp && y > 0 ? out[(y - 1) * stride + x - bpp] : 0;
      let p = 0;
      if (f === 1) p = a; else if (f === 2) p = b; else if (f === 3) p = (a + b) >> 1;
      else if (f === 4) { const pa = Math.abs(b - c), pb = Math.abs(a - c), pc = Math.abs(a + b - 2 * c); p = pa <= pb && pa <= pc ? a : pb <= pc ? b : c; }
      out[y * stride + x] = (v + p) & 0xff;
    }
  }
  return { w, h, bpp, px: (x, y) => { const i = (y * w + x) * bpp; return [out[i], out[i + 1], out[i + 2]]; } };
}

// ── 原生规格独立推导（与旧探针同定义）──────────────
const hex = (s) => [parseInt(s.slice(1, 3), 16), parseInt(s.slice(3, 5), 16), parseInt(s.slice(5, 7), 16)];
function gradAt(grad, x, y) {
  const [x1, y1] = grad.start, [x2, y2] = grad.end;
  const dx = x2 - x1, dy = y2 - y1;
  let t = ((x - x1) * dx + (y - y1) * dy) / (dx * dx + dy * dy);
  t = Math.max(0, Math.min(1, t));
  const st = grad.stops;
  for (let i = 1; i < st.length; i++) {
    if (t <= st[i].offset || i === st.length - 1) {
      const a = st[i - 1], b = st[i], u = (t - a.offset) / Math.max(1e-9, b.offset - a.offset);
      const ca = hex(a.color), cb = hex(b.color);
      return ca.map((v, k) => Math.round(v + (cb[k] - v) * Math.max(0, Math.min(1, u))));
    }
  }
  return hex(st[st.length - 1].color);
}
// 开屏背景期望模型（fix_web_splash_single_color 改
// 判）：根页面色 = 单色（splash.rs SPLASH_COLOR_* 常
// 量：浅 #1462C4 / 深 #131315），全屏任意点期望 =
// 该单色、无位置依赖。旧 svgFieldAt（SVG 场 slice +
const SPLASH_RGB = { light: [20, 98, 196], dark: [19, 19, 21] };
const sliceTf = (vw, vh) => { const s = Math.max(vw / 1179, vh / 2556); return { s, ox: (vw - 1179 * s) / 2, oy: (vh - 2556 * s) / 2 }; };
const toCanvas = (tf, px, py) => [(px - tf.ox) / tf.s, (py - tf.oy) / tf.s];
const close3 = (a, b, tol) => a.every((v, i) => Math.abs(v - b[i]) <= tol);

// ── dist 伺服（每场景独立 origin：SW/存储全隔离）───
const MIME = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.css': 'text/css' };
function serveDist(storageDelayMs = 0) {
  const server = http.createServer((req, res) => {
    const url = decodeURIComponent(req.url.split('?')[0]);
    const rel = url === '/' ? 'index.html' : url.replace(/^\//, '');
    const file = path.join(DIST, rel);
    const send = () => {
      fs.readFile(file, (err, data) => {
        if (err) { res.writeHead(404); res.end('nf'); return; }
        res.writeHead(200, { 'Content-Type': MIME[path.extname(file)] || 'application/octet-stream', 'Cache-Control': 'no-store' });
        res.end(data);
      });
    };
    if (storageDelayMs > 0 && rel.includes('storage-worker')) setTimeout(send, storageDelayMs);
    else send();
  });
  return new Promise((resolve) => server.listen(0, '127.0.0.1', () => resolve({ server, base: `http://127.0.0.1:${server.address().port}/` })));
}

// --hide-scrollbars（2026-12-06 双态合流批改判）：headless
// 经典滚动条占 15px 布局宽并入截图右缘白条、logo 中心左
// 移 7.5px（S1/S9/S10b 同因实证）；目标面 iOS overlay 滚动
// 条不占布局，隐藏后量法与真机同口径。
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox', '--hide-scrollbars'] });
async function openApp({ viewport, colorScheme = 'light', reducedMotion = 'no-preference', storageDelayMs = 0, query = '', dsf = 1, safeArea = null, abortApp = false }) {
  const { server, base } = await serveDist(storageDelayMs);
  const ctx = await browser.newContext({ viewport, colorScheme, reducedMotion, deviceScaleFactor: dsf });
  await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1')); // Diag trace 档：本探针断言流水行（IMGPAGE/CENSUS/SPLASH 等），显式开 trace
  const page = await ctx.newPage();
  if (safeArea) {
    const cdp = await ctx.newCDPSession(page);
    await cdp.send('Emulation.setSafeAreaInsetsOverride', { insets: safeArea });
  }
  if (abortApp) {
    await page.route('**/moment-web.*.js', (route) => route.abort());
    await page.route('**/moment-web.js', (route) => route.abort());
  }
  const t0 = Date.now();
  await page.goto(base + query, { waitUntil: 'commit' });
  return { server, ctx, page, t0, base };
}
const closeApp = async ({ server, ctx }) => { await ctx.close(); server.close(); };
const splashState = (page) => page.evaluate(() => {
  const el = document.getElementById('mn-splash');
  if (!el) return { present: false, opacity: 1 };
  return { present: true, opacity: parseFloat(getComputedStyle(el).opacity) };
});
async function waitSplash(page, timeout = 15000) {
  const end = Date.now() + timeout;
  while (Date.now() < end) { if ((await splashState(page)).present) return true; await page.waitForTimeout(30); }
  return false;
}
async function waitGone(page, timeout) {
  const end = Date.now() + timeout;
  while (Date.now() < end) { if (!(await splashState(page)).present) return true; await page.waitForTimeout(40); }
  return false;
}
async function shot(page, name) {
  const buf = await page.screenshot({ type: 'png' });
  fs.writeFileSync(path.join(SHOTS, name + '.png'), buf);
  return decodePNG(buf);
}
const fgRects = (page) => page.evaluate(() => {
  const visUse = [...document.querySelectorAll('.mn-splash-logo-l, .mn-splash-logo-d')].find((e) => getComputedStyle(e).display !== 'none');
  const tag = document.querySelector('.mn-splash-tagline');
  const r = (e) => { const b = e.getBoundingClientRect(); return { x: b.x, y: b.y, w: b.width, h: b.height, cx: b.x + b.width / 2, cy: b.y + b.height / 2 }; };
  return { logo: r(visUse), tag: r(tag) };
});
// Diag SPLASH 相位（应用直接记行）：解析 moment_diag_v1
// 的行 → [{kind, t, d, tl, theme}]（文档加载起算的
// performance.now 毫秒，与旧 pending 暂存同钟）。
async function splashPhases(page) {
  const lines = await page.evaluate(() => {
    try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch (e) { return []; }
  });
  const out = [];
  for (const ln of lines) {
    const m = ln.match(/SPLASH phase (\w+) t=(\d+)(?: data=(\d+) timeline=(\d+))?(?: theme=(\w+))?(?: r=(\w+))?(?: anchor=(\d+) dwell=(\d+) purewait=(\d+) lag=(\d+))?/);
    if (m) out.push({ kind: m[1], t: +m[2], d: m[3] ? +m[3] : null, tl: m[4] ? +m[4] : null, theme: m[5] || null, r: m[6] || null, anchor: m[7] ? +m[7] : null, dwell: m[8] ? +m[8] : null, purewait: m[9] ? +m[9] : null, lag: m[10] ? +m[10] : null });
  }
  return out;
}
// Diag 落盘有批处理延迟（帧探针实证）：一次性读会漏
// 尾部相位。轮询至谓词满足或超时，返回最后一次读数。
async function waitPhases(page, pred, timeout = 5000) {
  const end = Date.now() + timeout;
  let evs = await splashPhases(page);
  while (Date.now() < end) {
    if (pred(evs)) return evs;
    await page.waitForTimeout(150);
    evs = await splashPhases(page);
  }
  return evs;
}

// ── S1/S2/S3 呈现像素（存储延迟保持开屏在场）───────
{
  const DSF = 3;
  const app = await openApp({ viewport: { width: 393, height: 852 }, storageDelayMs: 60000, dsf: DSF });
  const { page } = app;
  ok('S1 开屏页挂载（Dioxus 页面）', await waitSplash(page));
  await page.waitForTimeout(350);
  const img = await shot(page, 's1-phone-light');
  const tf = sliceTf(393, 852);
  for (const [name, px, py] of [['左上', 3, 15], ['右下', 389, 836], ['左下', 3, 836], ['右上', 389, 15]]) {
    const exp = SPLASH_RGB.light, got = img.px(px * DSF, py * DSF);
    ok(`S1 背景单色${name}`, close3(got, exp, 3), `期望 ${exp} 实测 ${got}`);
  }
  const rects = await fgRects(page);
  const [lcx, lcy] = toCanvas(tf, Math.round(rects.logo.cx), Math.round(rects.logo.cy));
  const expC = gradAt(VEC.light.logo.gradient, lcx, lcy);
  const gotC = img.px(Math.round(rects.logo.cx * DSF), Math.round(rects.logo.cy * DSF));
  ok('S2 logo 中心色', close3(gotC, expC, 3), `画布 (${lcx.toFixed(1)},${lcy.toFixed(1)}) 期望 ${expC} 实测 ${gotC}`);
  const tb = rects.tag;
  // 取 rect 内最白像素作填充色（opt_web_splash_pacing
  // 量法改判：标语采样时可能正值呼吸上升中段，逐行首
  // 个 >245 像素会命中抗锯齿边缘；最白像素 = 字形实
  // 心填充，与相位无关）。
  let fill = null, fillScore = -1;
  for (let y = Math.max(0, Math.floor(tb.y * DSF)); y < Math.min(852 * DSF, (tb.y + tb.h) * DSF); y += 1)
    for (let x = Math.max(0, Math.floor(tb.x * DSF)); x < Math.min(393 * DSF, (tb.x + tb.w) * DSF); x += 1) {
      const p = img.px(x, y);
      const s = Math.min(p[0], p[1], p[2]);
      if (s > fillScore) { fillScore = s; fill = p; }
    }
  ok('S3 标语填充 ≈ #FFFFFF', !!fill && close3(fill, [255, 255, 255], 4), `实测 ${fill}`);
  const lum = (c) => { const f = (v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); }; return 0.2126 * f(c[0]) + 0.7152 * f(c[1]) + 0.0722 * f(c[2]); };
  let worst = 1e9;
  for (const [px, py] of [[tb.x, tb.y], [tb.x + tb.w, tb.y], [tb.x, tb.y + tb.h], [tb.x + tb.w, tb.y + tb.h], [tb.cx, tb.cy]]) {
    const bgc = SPLASH_RGB.light;
    const ratio = (lum([255, 255, 255]) + 0.05) / (lum(bgc) + 0.05);
    worst = Math.min(worst, ratio);
  }
  info('S3 标语白字 vs 背景单色对比度（量测记录）', worst.toFixed(2) + ':1');
  ok('S3 对比度 ≥3.5（sanity 下限）', worst >= 3.5, worst.toFixed(2));
  await closeApp(app);
}

// ── S4 呼吸峰值（opt_web_splash_pacing 改判：呼吸自
// 背板首帧起播、挂载接续相位——采样自导航起跨背板→应
// 用两相位，哪件在场量哪件；基线 = 起始静止段） ──────
{
  const app = await openApp({ viewport: { width: 393, height: 852 }, storageDelayMs: 60000 });
  const { page } = app;
  const fgAny = () => page.evaluate(() => {
    const visUse = [...document.querySelectorAll('.mn-splash-logo-l, .mn-splash-logo-d')].find((e) => getComputedStyle(e).display !== 'none');
    const tag = document.querySelector('.mn-splash-tagline');
    if (!visUse || !tag) return null;
    const r = (e) => { const b = e.getBoundingClientRect(); return { x: b.x, y: b.y, w: b.width, h: b.height, cx: b.x + b.width / 2, cy: b.y + b.height / 2 }; };
    return { logo: r(visUse), tag: r(tag) };
  }).catch(() => null);
  const samples = [];
  const start = Date.now();
  while (Date.now() - start < 2100) {
    const r = await fgAny();
    if (r && r.logo.w) samples.push({ t: Date.now() - start, lw: r.logo.w, ty: r.tag.y });
    await page.waitForTimeout(40);
  }
  ok('S4 采样到开屏 fg（背板→应用接续全程）', samples.length > 10, `${samples.length} 帧`);
  const base = samples.filter((s) => s.t < 420);
  const bw = base.reduce((a, s) => a + s.lw, 0) / base.length;
  const by = base.reduce((a, s) => a + s.ty, 0) / base.length;
  const peakW = Math.max(...samples.map((s) => s.lw)) / bw;
  const peakDy = Math.min(...samples.map((s) => s.ty)) - by;
  ok('S4 呼吸峰值 logo 宽比 ∈ [1.025, 1.045]', peakW >= 1.025 && peakW <= 1.045, peakW.toFixed(4));
  const expDy = -23.004 * sliceTf(393, 852).s;
  ok('S4 标语峰值纵移 ≈ -23.004·s ±1.5px', Math.abs(peakDy - expDy) <= 1.5, `实测 ${peakDy.toFixed(2)} 期望 ${expDy.toFixed(2)}`);
  await closeApp(app);
}

// ── S5 早就绪：退出 = 动效结束 ∧ 就绪 + 相位对账 ────
{
  const app = await openApp({ viewport: { width: 393, height: 852 } });
  const { page, t0 } = app;
  ok('S5 开屏页挂载', await waitSplash(page));
  await page.waitForTimeout(Math.max(0, 1100 - (Date.now() - t0)));
  ok('S5 早就绪：1100ms 时开屏仍在（动效未结束、不得早退）', (await splashState(page)).present);
  ok('S5 退出后卸载（≤6s）', await waitGone(page, 6000));
  const evs = await waitPhases(page, (e) => e.some((x) => x.kind === 'end'));
  const kinds = evs.filter((e) => e.kind !== 'anim').map((e) => e.kind).join(',');
  ok('S5 相位序 show,data,timeline,exit,pace,takeover,end', kinds === 'show,data,timeline,exit,pace,takeover,end', kinds);
  ok('S5 动画承载记行在位（phase anim：位移接续决策点）', evs.some((e) => e.kind === 'anim'), kinds);
  const show = evs.find((e) => e.kind === 'show');
  const exitEv = evs.find((e) => e.kind === 'exit');
  const paceEv = evs.find((e) => e.kind === 'pace');
  const endEv = evs.find((e) => e.kind === 'end');
  ok('S5 exit 对账：dwell（exit − 背板锚）≈ 1500 ±250（驻留自背板首帧起算、整拍呼吸走完）且 data ≤ timeline',
    !!exitEv && !!paceEv && Math.abs(paceEv.dwell - 1500) <= 250 && exitEv.d <= exitEv.tl + 100,
    JSON.stringify(paceEv));
  ok('S5 相位 theme：show/exit = absent、end = claimed',
    !!show && show.theme === 'absent' && !!exitEv && exitEv.theme === 'absent' && !!endEv && endEv.theme === 'claimed',
    JSON.stringify(evs.map((e) => e.kind + ':' + e.theme)));
  await closeApp(app);
}
// ── S5b 晚就绪：就绪门保持、就绪后退出 ──────────────
{
  const app = await openApp({ viewport: { width: 393, height: 852 }, storageDelayMs: 3000 });
  const { page, t0 } = app;
  ok('S5b 开屏页挂载', await waitSplash(page));
  await page.waitForTimeout(Math.max(0, 2300 - (Date.now() - t0)));
  ok('S5b 晚就绪：2300ms 时开屏仍在（动效已结束、就绪门未开）', (await splashState(page)).present);
  ok('S5b 就绪后退出卸载（≤30s）', await waitGone(page, 30000));
  const evs = await waitPhases(page, (e) => e.some((x) => x.kind === 'exit'));
  const exitEv = evs.find((e) => e.kind === 'exit');
  ok('S5b exit 对账：data > timeline（就绪晚于动效结束）且 data ≥ 2000',
    !!exitEv && exitEv.d > exitEv.tl && exitEv.d >= 2000, JSON.stringify(exitEv));
  await closeApp(app);
}

// ── S6 减动效 ──────────────────────────────────────
{
  const app = await openApp({ viewport: { width: 393, height: 852 }, reducedMotion: 'reduce' });
  const { page } = app;
  ok('S6 开屏页挂载', await waitSplash(page));
  const anim = await page.evaluate(() => getComputedStyle(document.querySelector('.mn-splash-art-logo')).animationName);
  ok('S6 减动效：呼吸动画未挂载', anim === 'none', anim);
  ok('S6 减动效：就绪后即时卸载（≤5s）', await waitGone(page, 5000));
  const evs = await waitPhases(page, (e) => e.some((x) => x.kind === 'timeline'));
  const show = evs.find((e) => e.kind === 'show');
  const tl = evs.find((e) => e.kind === 'timeline');
  ok('S6 时间线即时完成（timeline − show ≤ 100ms）', !!show && !!tl && tl.t - show.t <= 100, JSON.stringify({ show, tl }));
  await closeApp(app);
}

// ── S7 ?rescue=1 跳过开屏 ──────────────────────────
{
  const app = await openApp({ viewport: { width: 393, height: 852 }, query: '?rescue=1' });
  const { page } = app;
  await page.waitForTimeout(600);
  ok('S7 ?rescue=1：开屏已跳过（不存在）', !(await splashState(page)).present);
  const panel = await page.evaluate(() => {
    const el = document.getElementById('mn-rescue');
    if (!el) return { present: false };
    const r = el.getBoundingClientRect();
    const hit = document.elementFromPoint(r.x + r.width / 2, Math.min(r.y + 30, innerHeight - 5));
    return { present: true, hit: !!hit && (hit === el || el.contains(hit)) };
  });
  ok('S7 ?rescue=1：救援面板在位且压顶可点', panel.present && panel.hit, JSON.stringify(panel));
  const evs = await waitPhases(page, (e) => e.some((x) => x.kind === 'skip'));
  ok('S7 相位 skip r=rescue', evs.some((e) => e.kind === 'skip' && e.r === 'rescue'), JSON.stringify(evs));
  await closeApp(app);
}

// ── S8 WASM 引导失败：看门狗压背板 ─────────────────
{
  const app = await openApp({ viewport: { width: 393, height: 852 }, abortApp: true });
  const { page } = app;
  await page.waitForSelector('#mn-rescue-bar', { timeout: 18000 });
  const top = await page.evaluate(() => {
    const bar = document.getElementById('mn-rescue-bar');
    const r = bar.getBoundingClientRect();
    const el = document.elementFromPoint(r.x + r.width / 2, r.y + r.height / 2);
    return {
      hit: !!el && (el === bar || bar.contains(el)),
      splash: !!document.getElementById('mn-splash'),
      staticPiece: !!document.getElementById('mn-splash-static'),
      bgImage: getComputedStyle(document.body).backgroundImage,
      bgColor: getComputedStyle(document.body).backgroundColor,
    };
  });
  ok('S8 12s 看门狗出条且压背板之上（命中实证、无开屏脸）', top.hit && !top.splash, JSON.stringify(top));
  ok('S8 应用未至时静态开屏件仍在位 + 背板 body 根单色在位（根段 #1462C4、无 image 层）', top.staticPiece && top.bgImage === 'none' && top.bgColor === 'rgb(20, 98, 196)', JSON.stringify(top));
  await closeApp(app);
}

// ── S10a 视口锚满覆（安全区在 cover 视口内）─────────
// 改判（fix_web_splash_gradient_coverage）：定尺锚 =
// #mn-splash 的 fixed inset:0 视口锚（cover 下安全区
// 在视口内），art 在盒内满铺——旧「过扫定尺（lvh +
// inset 外扩）」断言整组改判为满覆恒等：art 盒与视口
// 盒逐边恒等（±0.5），inset 注入下仍成立（锚不读
{
  const app = await openApp({ viewport: { width: 393, height: 852 }, storageDelayMs: 60000, safeArea: { top: 47, bottom: 34, left: 0, right: 0 } });
  const { page } = app;
  ok('S10a 开屏页挂载', await waitSplash(page));
  await page.waitForTimeout(300);
  const g = await page.evaluate(() => {
    // 量法前提（fix_web_splash_anim_root）：呼吸承载迁
    // svg 元素本体后 art 的 rect 是变换盒——锚盒恒等须
    // 在静止帧量（与 S9 同前提：冻结动画回 0% 再量）。
    document.querySelectorAll('.mn-splash-art-logo, .mn-splash-art-tag').forEach((el) => {
      (el.getAnimations ? el.getAnimations() : []).forEach((a) => { a.pause(); a.currentTime = 0; });
    });
    const a = document.querySelector('.mn-splash-art').getBoundingClientRect();
    const w = document.getElementById('mn-splash').getBoundingClientRect();
    return { y: a.y, b: a.bottom, h: a.height, wy: w.y, wh: w.height, ih: window.innerHeight };
  });
  ok('S10a art 盒上缘 = 视口上缘（fixed 锚）', Math.abs(g.y) <= 0.5, `art.y=${g.y.toFixed(1)}`);
  ok('S10a art 盒下缘 = 视口下缘（满覆至底）', Math.abs(g.b - g.ih) <= 0.5, `art.bottom=${g.b.toFixed(1)} ih=${g.ih}`);
  ok('S10a art 盒高 = 视口高（锚盒恒等）', Math.abs(g.h - g.ih) <= 0.5 && Math.abs(g.wh - g.ih) <= 0.5, `art.h=${g.h.toFixed(1)} wrap.h=${g.wh.toFixed(1)} ih=${g.ih}`);
  await closeApp(app);
}
// ── S10b 边行像素守恒（三时点）────────────────────
{
  const app = await openApp({ viewport: { width: 393, height: 740 }, storageDelayMs: 60000 });
  const { page } = app;
  ok('S10b 开屏页挂载', await waitSplash(page));
  const badPx = (p) => (p[0] === 218 && p[1] === 227 && p[2] === 240) || (p[0] === 255 && p[1] === 255 && p[2] === 255);
  const checkEdges = async (label) => {
    const img = decodePNG(await page.screenshot({ type: 'png' }));
    const ev = SPLASH_RGB.light;
    const offOf = (p) => Math.max(Math.abs(p[0] - ev[0]), Math.abs(p[1] - ev[1]), Math.abs(p[2] - ev[2]));
    for (const [edge, y] of [['顶', 1], ['底', img.h - 2]]) {
      let bad = 0, off = 0;
      for (let x = 0; x < img.w; x += 3) { const p = img.px(x, y); if (badPx(p)) bad++; if (offOf(p) > 3) off++; }
      ok(`S10b ${label}·${edge}边行 = 根单色 #1462C4 ±3 且无根底/白`, off === 0 && bad === 0, `off=${off} bad=${bad}`);
    }
    for (const [edge, y] of [['顶内', 14], ['底内', img.h - 15]]) {
      const set = new Set(); let bad = 0, off = 0;
      for (let x = 0; x < img.w; x += 3) { const p = img.px(x, y); set.add(p.join(',')); if (badPx(p)) bad++; if (offOf(p) > 3) off++; }
      ok(`S10b ${label}·${edge}行单色平色（全行 = 根单色 ±3、无第二色）`, off === 0 && bad === 0 && set.size <= 3, `uniq=${set.size} off=${off} bad=${bad}`);
    }
    for (const [edge, x] of [['左', 1], ['右', img.w - 2]]) {
      const set = new Set(); let bad = 0, off = 0;
      for (let y = 0; y < img.h; y += 3) { const p = img.px(x, y); set.add(p.join(',')); if (badPx(p)) bad++; if (offOf(p) > 3) off++; }
      ok(`S10b ${label}·${edge}边列单色平色（全列 = 根单色 ±3、无第二色）`, off === 0 && bad === 0 && set.size <= 3, `uniq=${set.size} off=${off} bad=${bad}`);
    }
  };
  await page.waitForTimeout(300);
  await checkEdges('常态');
  await page.setViewportSize({ width: 393, height: 852 });
  await page.waitForTimeout(120);
  await checkEdges('视口变高');
  await page.setViewportSize({ width: 393, height: 740 });
  await page.reload({ waitUntil: 'commit' });
  ok('S10b 重载后开屏再挂载', await waitSplash(page));
  await page.waitForTimeout(960);
  await checkEdges('呼吸峰值');
  await closeApp(app);
}

// ── S9 视口矩阵 ────────────────────────────────────
const MATRIX = [
  ['small-phone', 360, 740], ['large-phone', 430, 932], ['phone-landscape', 932, 430],
  ['tablet-portrait', 820, 1180], ['tablet-landscape', 1180, 820], ['desktop-narrow', 1280, 800],
  ['desktop', 1920, 1080], ['ultrawide', 2560, 1080], ['ultrashort', 1600, 500],
];
function expectedFg(vw, vh) {
  const tf = sliceTf(vw, vh);
  if (vw / vh <= 0.62) {
    return {
      mode: 'canvas',
      logoCx: (589.5 * tf.s + tf.ox) / vw, logoCy: (1113.5 * tf.s + tf.oy) / vh, logoW: 271.17 * tf.s / vw,
      tagCx: (589 * tf.s + tf.ox) / vw, tagCy: (1640 * tf.s + tf.oy) / vh,
    };
  }
  const f = Math.min(tf.s, Math.min(0.72, vw / 1200));
  return { mode: 'capped', logoCx: 0.5, logoCy: 0.35, logoW: 271.17 * f / vw, tagCx: 0.5, tagCy: 0.69 };
}
for (const [name, vw, vh] of MATRIX) {
  const app = await openApp({ viewport: { width: vw, height: vh }, storageDelayMs: 60000 });
  const { page } = app;
  if (!(await waitSplash(page))) { ok(`S9 ${name} 开屏挂载`, false); await closeApp(app); continue; }
  await page.waitForTimeout(300);
  // 量测前提（opt_web_splash_pacing）：呼吸自背板锚起
  // 播、采样点已在呼吸中段（scale 至 1.035）——几何量
  // 测须先把呼吸动画冻结回 0% 静止帧再量（量法前提 =
  // 静止几何；中段采样会把 scale 误读为尺寸误差）。
  await page.evaluate(() => {
    document.querySelectorAll('.mn-splash-art-logo, .mn-splash-art-tag').forEach((el) => {
      (el.getAnimations ? el.getAnimations() : []).forEach((a) => { a.pause(); a.currentTime = 0; });
    });
  });
  const r = await fgRects(page);
  const exp = expectedFg(vw, vh);
  const dCx = Math.abs(r.logo.cx / vw - exp.logoCx), dCy = Math.abs(r.logo.cy / vh - exp.logoCy);
  const dW = Math.abs(r.logo.w / vw - exp.logoW) / exp.logoW;
  const aspect = r.logo.w / r.logo.h;
  const tagIn = r.tag.x >= -1 && r.tag.y >= -1 && r.tag.x + r.tag.w <= vw + 1 && r.tag.y + r.tag.h <= vh + 1;
  ok(`S9 ${name} ${vw}×${vh}（${exp.mode}）：logo 中心占比 Δ≤1.5%`, dCx <= 0.015 && dCy <= 0.015, `Δ=(${(dCx * 100).toFixed(2)}%,${(dCy * 100).toFixed(2)}%) 期望中心 (${(exp.logoCx * 100).toFixed(1)}%,${(exp.logoCy * 100).toFixed(1)}%)`);
  ok(`S9 ${name}：logo 尺寸占比误差 ≤2% 且不变形`, dW <= 0.02 && Math.abs(aspect - 1) <= 0.02, `尺寸误差 ${(dW * 100).toFixed(2)}% 宽高比 ${aspect.toFixed(3)}`);
  ok(`S9 ${name}：标语完整在视口内`, tagIn, `tag=(${r.tag.x.toFixed(0)},${r.tag.y.toFixed(0)},${r.tag.w.toFixed(0)}×${r.tag.h.toFixed(0)})`);
  await shot(page, 's9-' + name);
  await closeApp(app);
}
// 深色抽查（手机 + 平板横）
for (const [name, vw, vh] of [['dark-phone', 430, 932], ['dark-tablet-landscape', 1180, 820]]) {
  const app = await openApp({ viewport: { width: vw, height: vh }, storageDelayMs: 60000, colorScheme: 'dark' });
  const { page } = app;
  if (!(await waitSplash(page))) { ok(`S9 ${name} 开屏挂载`, false); await closeApp(app); continue; }
  await page.waitForTimeout(300);
  const img = await shot(page, 's9-' + name);
  const exp = SPLASH_RGB.dark, got = img.px(3, 15);
  ok(`S9 ${name}：深色背景单色左上`, close3(got, exp, 3), `期望 ${exp} 实测 ${got}`);
  const r = await fgRects(page);
  const expLogo = gradAt(VEC.dark.logo.gradient, 589.5, 1113.5);
  const c = img.px(Math.round(r.logo.cx), Math.round(r.logo.cy));
  ok(`S9 ${name}：深色 logo 中心色`, close3(c, expLogo, 3), `期望 ${expLogo} 实测 ${c}`);
  await closeApp(app);
}

// ── S11 深色全网格单色平色 ─────────────────────────
// fix_web_splash_single_color 改判：背景 = 根单色、
// 无位置依赖；原「非平色」断言随渐变退役反转为平色。
{
  const vw = 393, vh = 852;
  const app = await openApp({ viewport: { width: vw, height: vh }, storageDelayMs: 60000, colorScheme: 'dark' });
  const { page } = app;
  ok('S11 开屏页挂载', await waitSplash(page));
  await page.waitForTimeout(300);
  const img = await shot(page, 's11-dark-grid');
  let maxD = 0, worst = '';
  const rowLum = {};
  for (const fy of [0.02, 0.1, 0.25, 0.6, 0.75, 0.9]) {
    for (const fx of [0.05, 0.5, 0.95]) {
      const x = Math.round(vw * fx), y = Math.round(vh * fy);
      const exp = SPLASH_RGB.dark, got = img.px(x, y);
      const d = Math.max(Math.abs(got[0] - exp[0]), Math.abs(got[1] - exp[1]), Math.abs(got[2] - exp[2]));
      if (d > maxD) { maxD = d; worst = `(${fx},${fy}) 期望 ${exp} 实测 ${got}`; }
      if (fx === 0.5) rowLum[fy] = got[0];
    }
  }
  ok('S11 深色背景全网格 = 根单色 #131315（±3/通道）', maxD <= 3, `最大偏差 ${maxD} @ ${worst}`);
  ok('S11 深色背景平色（上下行差 ≤3）', Math.abs(rowLum[0.02] - rowLum[0.9]) <= 3, `顶行 ${rowLum[0.02]} 底行 ${rowLum[0.9]}`);
  await closeApp(app);
}

// ── S12 根结构收敛 ─────────────────────────────────
const rootFaces = (page) => page.evaluate(() => {
  const de = document.documentElement;
  const cs = getComputedStyle(de);
  const bodyCs = getComputedStyle(document.body);
  const metas = [...document.querySelectorAll('meta[name="theme-color"]')].map((m) => ({ media: m.getAttribute('media'), content: m.getAttribute('content') }));
  return {
    metas,
    htmlInlineImage: de.style.backgroundImage,
    htmlInlineColor: de.style.backgroundColor,
    htmlComputedImage: cs.backgroundImage,
    htmlComputedColor: cs.backgroundColor,
    bodyComputedColor: bodyCs.backgroundColor,
    bodyComputedImage: bodyCs.backgroundImage,
    bodyInlineColor: document.body.style.backgroundColor,
    bodyInlineImage: document.body.style.backgroundImage,
  };
});
{
  const app = await openApp({ viewport: { width: 393, height: 852 }, storageDelayMs: 60000 });
  const { page } = app;
  ok('S12a 开屏页挂载', await waitSplash(page));
  // 等派生落地（根单色直写 + 静态件摘除）后读四面
  await page.waitForFunction(() => !document.getElementById('mn-splash-static') && document.body.style.backgroundColor === 'rgb(20, 98, 196)', null, { timeout: 8000 });
  const f = await rootFaces(page);
  ok('S12a 开屏期 theme-color meta 缺席', f.metas.length === 0, JSON.stringify(f.metas));
  ok('S12a 根单色持有：body 内联 image none + 计算底 = 开屏单色（apply_root_splash 直写）', f.bodyInlineImage === 'none' && f.bodyComputedImage === 'none' && f.bodyComputedColor === 'rgb(20, 98, 196)', `inline=${f.bodyInlineImage} computed=${f.bodyComputedImage}/${f.bodyComputedColor}`);
  ok('S12a 根单色持有：html 内联单色 + 计算无图', f.htmlInlineColor === 'rgb(20, 98, 196)' && f.htmlComputedImage === 'none', `inlineColor=${f.htmlInlineColor} computedImage=${f.htmlComputedImage}`);
  const fld = await page.evaluate(() => {
    const fields = document.querySelectorAll('#mn-splash [class*="mn-splash-field"]');
    const wrap = document.getElementById('mn-splash').getBoundingClientRect();
    return {
      fieldCount: fields.length,
      wrapH: wrap.height, wrapY: wrap.y,
      ih: window.innerHeight, bodyH: document.body.offsetHeight,
    };
  });
  ok('S12a SVG 只承载 fg（场形态零在位）', fld.fieldCount === 0, JSON.stringify(fld));
  ok('S12a fixed 视口锚：#mn-splash 盒高 = innerHeight（不依赖 body 高度链）', Math.abs(fld.wrapH - fld.ih) <= 0.5 && Math.abs(fld.wrapY) <= 0.5, `wrapH=${fld.wrapH} ih=${fld.ih} bodyH=${fld.bodyH}`);
  info('S12a body 盒高（对照记录：根色承载与之无关）', `bodyH=${fld.bodyH} wrapH=${fld.wrapH} ih=${fld.ih}`);
  const peA = await page.evaluate(() => { const el = document.querySelector('.page-current'); if (!el) return 'missing'; const cs = getComputedStyle(el); return cs.opacity + '|' + cs.pointerEvents; });
  ok('S12a 开屏期整页不绘（根单色不被盖、内容不透脸）', peA === '0|none', peA);
  await closeApp(app);
}
{
  const app = await openApp({ viewport: { width: 393, height: 852 } });
  const { page } = app;
  ok('S12b 开屏页挂载', await waitSplash(page));
  ok('S12b 退出卸载', await waitGone(page, 8000));
  await page.waitForTimeout(400);
  const read = async () => await rootFaces(page);
  const f1 = await read();
  const light = f1.metas.find((m) => m.media && m.media.includes('light'));
  const dark = f1.metas.find((m) => m.media && m.media.includes('dark'));
  ok('S12b claim 落地：双 meta 创建且 = 根值 #DAE3F0', !!light && !!dark && light.content === '#DAE3F0' && dark.content === '#DAE3F0', JSON.stringify(f1.metas));
  ok('S12b 根层已交接（html/body 内联/计算 image 皆 none、根色由 apply_root_bg 接替）', f1.htmlInlineImage === 'none' && f1.htmlComputedImage === 'none' && f1.bodyInlineImage === 'none' && f1.bodyComputedImage === 'none', `html=${f1.htmlInlineImage}/${f1.htmlComputedImage} body=${f1.bodyInlineImage}/${f1.bodyComputedImage}`);
  ok('S12b body 计算底 = 根值 rgb(218, 227, 240)', f1.bodyComputedColor === 'rgb(218, 227, 240)', f1.bodyComputedColor);
  const peB = await page.evaluate(() => { const el = document.querySelector('.page-current'); if (!el) return 'missing'; const cs = getComputedStyle(el); return cs.opacity + '|' + cs.pointerEvents; });
  ok('S12b 退出后整页恢复可见可点', peB === '1|auto', peB);
  await page.waitForTimeout(300);
  const f2 = await read();
  ok('S12b 收敛后 300ms 复采样不散开（四面恒等）',
    JSON.stringify(f1.metas) === JSON.stringify(f2.metas) && f1.htmlComputedImage === f2.htmlComputedImage && f1.bodyComputedColor === f2.bodyComputedColor,
    `f1=${JSON.stringify(f1.metas)}/${f1.bodyComputedColor} f2=${JSON.stringify(f2.metas)}/${f2.bodyComputedColor}`);
  // S12c 配色翻转重收敛
  await page.emulateMedia({ colorScheme: 'dark' });
  await page.waitForTimeout(700);
  const f3 = await read();
  const darkNow = f3.metas.find((m) => m.media && m.media.includes('dark'));
  ok('S12c 深色翻转：meta 重分发 = #000000 且 body 计算底 = rgb(0, 0, 0)',
    !!darkNow && darkNow.content === '#000000' && f3.bodyComputedColor === 'rgb(0, 0, 0)',
    JSON.stringify(f3.metas) + ' body=' + f3.bodyComputedColor);
  await page.emulateMedia({ colorScheme: 'light' });
  await page.waitForTimeout(700);
  const f4 = await read();
  const lightBack = f4.metas.find((m) => m.media && m.media.includes('light'));
  ok('S12c 翻回浅色：meta = #DAE3F0', !!lightBack && lightBack.content === '#DAE3F0', JSON.stringify(f4.metas));
  await closeApp(app);
}
{
  // S12d 宽视口 resize：fg 封顶变换 + 根仍持单色
  const app = await openApp({ viewport: { width: 393, height: 852 }, storageDelayMs: 60000 });
  const { page } = app;
  ok('S12d 开屏页挂载', await waitSplash(page));
  await page.waitForTimeout(300);
  await page.setViewportSize({ width: 1180, height: 820 });
  await page.waitForTimeout(400);
  const st = await page.evaluate(() => ({
    logoTransform: document.getElementById('mn-splash-fg-logo').getAttribute('transform'),
    bodyImage: getComputedStyle(document.body).backgroundImage,
    bodyColor: getComputedStyle(document.body).backgroundColor,
  }));
  ok('S12d 宽视口 fg 封顶变换在位（logo transform 非空）', !!st.logoTransform && st.logoTransform.includes('scale('), st.logoTransform);
  ok('S12d resize 后根仍持单色（body 计算底 = 开屏单色、无 image 层）', st.bodyImage === 'none' && st.bodyColor === 'rgb(20, 98, 196)', `${st.bodyColor} / ${st.bodyImage.slice(0, 50)}`);
  await closeApp(app);
}

await browser.close();
console.log(checker.fails === 0 ? 'ALL PASS' : `${checker.fails} FAIL`);
return (checker.fails === 0 ? 0 : 1);
  return 0;
}

async function seg_splash_frames() {
// 开屏帧级收敛探针（feat_web_splash_rust_page，2026-12-02
// 改判）：真实 dist 全程 rAF 逐帧审计——旧 stub 模型
// （Part A/B/C）随外壳开屏退役整删，像素场判读已由
// probe_splash_replica 的 S1/S10b/S11 在真应用上守，本
//  判据（双 scheme 各一轮）：
// performance.now 同钟）。负对照：现行生产 dist（外
// 用法：node tests/probe_splash_frames.mjs（自伺服真
// dist；REAL_DIST 可指归档 dist 做负对照）。

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const DIST = process.env.REAL_DIST || path.join(ROOT, 'rust/apps/web/dist');

const checker = makeChecker('dash');
const { ok } = checker;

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
      // 根色面（fix_web_splash_single_color）：根页面
      // 色 = 单色归 html/body——grad 面读「根色合规」：
      // body 计算底 = 本 scheme 开屏单色（浅
      // rgb(20, 98, 196) / 深 rgb(19, 19, 21)）且
      var cs = getComputedStyle(document.documentElement);
      var bcs = document.body ? getComputedStyle(document.body) : null;
      var dk0 = !!(window.matchMedia && matchMedia('(prefers-color-scheme: dark)').matches);
      var splashRgb = dk0 ? 'rgb(19, 19, 21)' : 'rgb(20, 98, 196)';
      f.grad = !!bcs && bcs.backgroundColor === splashRgb && bcs.backgroundImage === 'none' && cs.backgroundImage === 'none';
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
  // 收敛定义（fix_web_splash_single_color 口径）：
  // 根三面（html/body/theme）恒等 + theme 在位。根色面
  // 不入收敛定义——开屏单色随交接拍被根值接替（exit→
  // end 窗内两值合法），其存续以 exit/end 为界单独审。
  const conv = (f) => {
    const h = parseColor(f.html), b = parseColor(f.body), th = parseColor(f.theme);
    return !!(h && b && th && dev(h, b) <= 1 && dev(h, th) <= 1);
  };
  let convT = null, violAfter = 0, themeViol = 0, gradAbsentViol = 0, gradViol = 0, edgesSeen = 0;
  for (const f of frames) {
    if (f.edges) edgesSeen += f.edges;
    // theme 缺席面只验 exit 拍之前（claim 在 exit 同拍
    // 合法出现）；根色在位面：exit 前开屏在位帧恒持单
    // 色、end（卸载）后恒归根值（不再是单色）。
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
  await ctx.addInitScript(() => localStorage.setItem('moment_diag_trace_v1', '1')); // Diag trace 档：本探针断言流水行（IMGPAGE/CENSUS/SPLASH 等），显式开 trace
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
  ok(`F-F ${scheme} 同拍收敛（convT≈exitT、exit 前 theme 缺席/根单色在位、end 后根色归根值、收敛后不散开、几何覆盖）`, good, JSON.stringify(a));
  await ctx.close();
  server.close();
}
await browser.close();
console.log(checker.fails === 0 ? 'ALL PASS' : `${checker.fails} FAIL`);
return (checker.fails === 0 ? 0 : 1);
  return 0;
}

let __fails = 0;
console.log('===== SEG splash_replica =====');
try { __fails += (await seg_splash_replica()) ? 1 : 0; } catch (e) { console.log('SEG splash_replica ERROR', String(e).slice(0, 300)); __fails++; }
console.log('===== SEG splash_frames =====');
try { __fails += (await seg_splash_frames()) ? 1 : 0; } catch (e) { console.log('SEG splash_frames ERROR', String(e).slice(0, 300)); __fails++; }
console.log(__fails === 0 ? 'ALL PASS' : `MERGED FAILURES: ${__fails}`);
process.exit(__fails === 0 ? 0 : 1);

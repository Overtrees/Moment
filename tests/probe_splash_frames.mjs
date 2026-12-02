// 开屏逐帧条带探针（fix_web_splash_bands_r2，2026-12-02）：
// 前两线（safearea / root-converge）量的是静态帧——单帧截
// 图上下边缘行与衔接值对账全过，用户真机仍报上下带。本线
// 换量法到时间维：冷启全程逐帧拆开（首帧→呼吸→progress
// →退出淡出 260ms 全程→退出后 1s），定位带子在哪一帧/哪
// 个阶段出现。量法分工：
//  - WebKit（主引擎）：recordVideo 录全程 + ffmpeg 25fps
//    抽帧；帧相位由像素签名分类（在位=渐变期望/淡出=渐变
//    ↔根色线段上/退出后=根色），管理器 stage 相位留痕
//    （moment_splash_pending_v1 的 show/data/timeline/
//    exit/end 时刻）与 rAF 逐帧几何/透明度日志对账。
//  - Chromium：CDP screencast 密帧（淡出 260ms 的权威序
//    列）+ 安全区 inset 注入场。
//  - 工具栏收展模拟：视口高突变 852→744→852（截图序列 +
//    rAF 几何日志），验画布重覆盖与 vv/resize 监听消费。
// 断言：
//  F-A 在位期帧：边缘采样分带对账——边缘条区（上下各
//     12 CSS px）= 生成器衔接值（探针自矢量 JSON 同定
//     义复算）±5、条外渐变区 = 矢量 JSON 渐变（实测画
//     布盒 slice 变换）±5；条↔渐变接缝步进 ≤ 渐变自身
//     步进+4（平色带判别）。边缘条 = iOS 26+ 逐边取样
//     面（fix 落码后形态；旧形态无条、顶带取样面错位
//     在 box 内不可见、由 S12/§51 结构锁 + 真机终判）。
//  F-B 淡出期帧：边缘采样落在「本区期望（条区=衔接值/
//     渐变区=渐变）↔ 下层根色」线段内 ±6（不得有第三
//     色插入；条与画布同淡的帧级证据）。
//  F-C 退出后帧：边缘行 = 根色 ±3。
//  F-D 几何：splash 在位的每一 rAF 帧画布盒覆盖视口
//     （四边越界 ≤0.5px），含视口突变后的收敛帧。
//  F-E 工具栏模拟场：突变后画布重覆盖 + 边缘行复归 F-A。
//  F-F 四面同拍收敛（单一机制，rAF 逐帧审计 html/
//     body/theme 计算值）：首次收敛 ≤ exit 时刻（应用
//     根色落地拍 claim、先于淡出）、收敛后不散开、淡
//     出窗条色沿衔接↔根线段收敛且 end 后条已除。
//  F-G 带区单色：在位帧同端采样点（条区两行×三列）
//     两两色差 ≤2（双色并存判别）。
//  REAL 模式（REAL_DIST 环境变量）：真实 dist 全程
//     只跑 F-F——旧构建负对照（收敛在退出末拍）必红。
// stub 应用与 probe_splash_replica 同口径（boot_ok 定时
// 写），另按真实应用首帧形态补下层：init() 即按
// apply_root_bg 同式写 html/body 内联根底 + #main 根色
// 全幅面 + 一块内容卡，使淡出期下层为真形态而非垫层。
import { chromium, webkit } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const HTML = fs.readFileSync(path.join(ROOT, 'rust/apps/web/index.html'), 'utf8');
const VEC = {
  light: JSON.parse(fs.readFileSync(path.join(ROOT, 'rust/apps/ios/app/assets/native-splash/MomentSplash-light-vector.json'), 'utf8')),
  dark: JSON.parse(fs.readFileSync(path.join(ROOT, 'rust/apps/ios/app/assets/native-splash/MomentSplash-dark-vector.json'), 'utf8')),
};
const OUT = path.join(ROOT, 'docs/reports/splash-frames');
fs.mkdirSync(OUT, { recursive: true });
const CHROME_EXE = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const TMP = fs.mkdtempSync('/tmp/splash-frames-');

let fails = 0;
const ok = (name, cond, detail = '') => { console.log((cond ? '✓ ' : '✗ ') + name + (detail ? ' — ' + detail : '')); if (!cond) fails++; };
const info = (name, detail) => console.log('· ' + name + (detail ? ' — ' + detail : ''));

// ── PNG 解码（与 probe_splash_replica 同实现）──────────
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

// ── 渐变独立推导（同 replica 探针）────────────────────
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
function expectedAt(vec, art, cssX, cssY) {
  const s = Math.max(art[2] / 1179, art[3] / 2556);
  const ox = art[0] + (art[2] - 1179 * s) / 2, oy = art[1] + (art[3] - 2556 * s) / 2;
  return gradAt(vec.background, (cssX - ox) / s, (cssY - oy) / s);
}
const dev = (a, b) => Math.max(Math.abs(a[0] - b[0]), Math.abs(a[1] - b[1]), Math.abs(a[2] - b[2]));
const ROOTC = { light: [218, 227, 240], dark: [0, 0, 0] };

// ── 伺服 ──────────────────────────────────────────────
const server = http.createServer((req, res) => {
  if (req.url === '/' || req.url.startsWith('/?')) { res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' }); res.end(HTML); }
  else { res.writeHead(404); res.end('nf'); }
});
await new Promise((r) => server.listen(0, '127.0.0.1', r));
const BASE = `http://127.0.0.1:${server.address().port}/`;

const RECORDER = () => {
  window.__frames = []; window.__events = [];
  window.__anchor = { perf: performance.now(), epoch: Date.now() };
  var t0 = window.__anchor.perf;
  function rec() {
    var el = document.getElementById('mn-splash');
    var art = document.querySelector('#mn-splash .mn-splash-art');
    var f = { t: Math.round(performance.now() - t0), ih: window.innerHeight, iw: window.innerWidth, vv: window.visualViewport ? Math.round(window.visualViewport.height * 10) / 10 : -1, op: el ? parseFloat(getComputedStyle(el).opacity) : -1, present: !!el };
    // 铬面四面逐帧留痕（F-F 单一机制审计）：html/body
    // 计算底、当前模 theme-color、双边条计算底。
    f.html = getComputedStyle(document.documentElement).backgroundColor;
    f.body = document.body ? getComputedStyle(document.body).backgroundColor : null;
    var dk = !!(window.matchMedia && matchMedia('(prefers-color-scheme: dark)').matches);
    var meta = document.querySelector('meta[name="theme-color"][media*="' + (dk ? 'dark' : 'light') + '"]');
    f.theme = meta ? meta.getAttribute('content') : null;
    var et = document.getElementById('mn-splash-edge-t'), eb = document.getElementById('mn-splash-edge-b');
    f.stripT = et ? getComputedStyle(et).backgroundColor : null;
    f.stripB = eb ? getComputedStyle(eb).backgroundColor : null;
    if (art) { var r = art.getBoundingClientRect(); f.art = [Math.round(r.x * 10) / 10, Math.round(r.y * 10) / 10, Math.round(r.width * 10) / 10, Math.round(r.height * 10) / 10]; }
    window.__frames.push(f);
    requestAnimationFrame(rec);
  }
  requestAnimationFrame(rec);
  addEventListener('resize', function () { window.__events.push({ e: 'resize', t: Math.round(performance.now() - t0), ih: window.innerHeight }); });
  if (window.visualViewport) window.visualViewport.addEventListener('resize', function () { window.__events.push({ e: 'vvresize', t: Math.round(performance.now() - t0), vv: Math.round(window.visualViewport.height * 10) / 10 }); });
};

function stubBody(delay) {
  return `
export default function init() {
  try {
    var dark = !!(window.matchMedia && matchMedia('(prefers-color-scheme: dark)').matches);
    var root = dark ? '#000000' : '#DAE3F0';
    document.documentElement.style.background = root;
    document.body.style.background = root;
    var m = document.getElementById('main');
    if (m) m.innerHTML = '<div style="position:fixed;inset:0;background:' + root + '"><div style="margin:120px 24px;height:180px;border-radius:24px;background:' + (dark ? '#1c1c1e' : '#ffffff') + '"></div></div>';
    // 应用根色落地同拍 claim（真实 apply_root_bg 的契约
    // 建模；旧外壳无 __mnChrome 时自动空转 = 负对照面）。
    if (window.__mnChrome) window.__mnChrome.claim();
  } catch (e) {}
}
setTimeout(function () { try { localStorage.setItem('moment_boot_ok', 'stub' + Date.now()); } catch (e) {} }, ${delay});
`;
}

// 一帧的边缘采样与相位分类/断言。img 为 decodePNG 结果；
// dsf 按帧实测（img.h / 视口 CSS 高）推导——screencast 与
// 视频抽帧的实际像素尺寸可与请求 DSF 不符，写死必错位
// （本线首跑实证：Chromium screencast 帧高 ≠ 852×3，底
// 行采样落到渐变中段、恒偏 30）。art 为当帧画布盒。
// 衔接值（探针自矢量 JSON 独立复算、与生成器 edge_join
// 同定义：沿画布横边 2001 点采样、逐通道 midrange）。
const edgeJoin = (grad, y) => {
  const lo = [1e9, 1e9, 1e9], hi = [-1e9, -1e9, -1e9];
  for (let i = 0; i <= 2000; i++) {
    const c = gradAt(grad, (1179 * i) / 2000, y);
    for (let k = 0; k < 3; k++) { lo[k] = Math.min(lo[k], c[k]); hi[k] = Math.max(hi[k], c[k]); }
  }
  return [0, 1, 2].map((k) => Math.floor((lo[k] + hi[k]) / 2 + 0.5));
};
const JOINS = {
  light: { top: edgeJoin(VEC.light.background, 0), bottom: edgeJoin(VEC.light.background, 2556) },
  dark: { top: edgeJoin(VEC.dark.background, 0), bottom: edgeJoin(VEC.dark.background, 2556) },
};

function frameVerdict(img, dsf, scheme, art) {
  const vec = VEC[scheme], root = ROOTC[scheme], join = JOINS[scheme];
  const W = img.w, H = img.h;
  const xs = [0.05, 0.5, 0.95].map((u) => Math.min(W - 1, Math.max(0, Math.round(u * W))));
  const sample = (x, yCss) => img.px(x, Math.min(H - 1, Math.max(0, Math.round(yCss * dsf))));
  const vhCss = H / dsf;
  // 分带采样：条区（上下 12 CSS px 内）期望 = 衔接值；
  // 条外渐变区（距边 20 CSS px）期望 = 渐变 slice 值。
  const tops = xs.map((x) => sample(x, 0)), bots = xs.map((x) => sample(x, vhCss - 1));
  const stripT = xs.map((x) => sample(x, 5)), stripB = xs.map((x) => sample(x, vhCss - 6));
  const gradT = xs.map((x) => sample(x, 20)), gradB = xs.map((x) => sample(x, vhCss - 21));
  const expGradT = xs.map((x) => expectedAt(vec, art, x / dsf, 20));
  const expGradB = xs.map((x) => expectedAt(vec, art, x / dsf, vhCss - 21));
  const allStrip = [...tops, ...bots, ...stripT, ...stripB];
  const expStrip = [...xs.map(() => join.top), ...xs.map(() => join.bottom), ...xs.map(() => join.top), ...xs.map(() => join.bottom)];
  const dStrip = Math.max(...allStrip.map((c, i) => dev(c, expStrip[i])));
  const dGradPts = Math.max(...gradT.map((c, i) => dev(c, expGradT[i])), ...gradB.map((c, i) => dev(c, expGradB[i])));
  const dGrad = Math.max(dStrip, dGradPts);
  const dRoot = Math.max(...allStrip.map((c) => dev(c, root)), ...gradT.map((c) => dev(c, root)), ...gradB.map((c) => dev(c, root)));
  // 线段偏离（淡出帧判据；逐区以本区期望为线段端点）
  const segDev = (c, e) => Math.max(...c.map((v, k) => {
    const lo = Math.min(e[k], root[k]) - 6, hi = Math.max(e[k], root[k]) + 6;
    return v < lo ? lo - v : (v > hi ? v - hi : 0);
  }));
  const dSeg = Math.max(
    ...allStrip.map((c, i) => segDev(c, expStrip[i])),
    ...gradT.map((c, i) => segDev(c, expGradT[i])),
    ...gradB.map((c, i) => segDev(c, expGradB[i])));
  // 条↔渐变接缝步进（在位帧）：实测步进 − 渐变自身步进
  const bandStep = Math.max(
    ...stripT.map((c, i) => Math.max(0, dev(c, gradT[i]) - dev(join.top, expGradT[i]))),
    ...stripB.map((c, i) => Math.max(0, dev(c, gradB[i]) - dev(join.bottom, expGradB[i]))));
  // F-G 带区单色：同端采样点（条区两行 × 三列）两两
  // 色差——双色并存（条/垫层/渐变异值同端）在此现形。
  const pairDev = (pts) => { let mx = 0; for (let i = 0; i < pts.length; i++) for (let j = i + 1; j < pts.length; j++) mx = Math.max(mx, dev(pts[i], pts[j])); return mx; };
  const bandPair = Math.max(
    pairDev([...tops, ...stripT]),
    pairDev([...bots, ...stripB]));
  let phase = 'fade';
  if (dGrad <= 5) phase = 'inplace';
  else if (dRoot <= 3) phase = 'gone';
  return { phase, dGrad, dRoot, dSeg, bandStep, bandPair, top: tops[1], bot: bots[1] };
}

function geoAudit(frames) {
  let bad = 0, n = 0, first = null;
  for (const f of frames) {
    if (!f.present || !f.art) continue;
    n++;
    const [ax, ay, aw, ah] = f.art;
    if (ax > 0.5 || ay > 0.5 || ax + aw < f.iw - 0.5 || ay + ah < f.ih - 0.5) { bad++; if (!first) first = f; }
  }
  return { bad, n, first };
}
function medianArt(frames) {
  const arts = frames.filter((f) => f.present && f.art).map((f) => f.art);
  if (!arts.length) return null;
  const med = (i) => arts.map((a) => a[i]).sort((x, y) => x - y)[Math.floor(arts.length / 2)];
  return [med(0), med(1), med(2), med(3)];
}
const readLogs = (page) => page.evaluate(() => ({
  frames: window.__frames || [], events: window.__events || [], anchor: window.__anchor || null,
  stages: JSON.parse(localStorage.getItem('moment_splash_pending_v1') || '[]'),
}));

// ── F-F 铬面单一机制审计（rAF 四面留痕）──────────────
// 收敛定义：html/body/theme 三面两两 dev ≤1（同值）。
// 判据：首次收敛时刻 convT 须 ≤ exit 时刻（收敛拍 =
// 应用根色落地拍、先于淡出，不是退出末拍补写）；收敛
// 后不得再散开（violAfter=0）；淡出窗内条色须落在
// 「衔接值↔终值」线段内且条在窗内在场（stripFadeN≥1）；
// end 后条须已除（stripsAfterEnd=0）。
function parseColor(s) {
  if (!s) return null;
  if (s[0] === '#') return [parseInt(s.slice(1, 3), 16), parseInt(s.slice(3, 5), 16), parseInt(s.slice(5, 7), 16)];
  const m = /(\d+),\s*(\d+),\s*(\d+)/.exec(s);
  return m ? [+m[1], +m[2], +m[3]] : null;
}
function facesAudit(logs, scheme) {
  const off = logs.anchor ? logs.anchor.perf : 0;
  const frames = (logs.frames || []).map((f) => ({ ...f, at: f.t + off }));
  const st = {};
  for (const s of logs.stages || []) st[s.e] = s.t;
  const exitT = st.exit, endT = st.end;
  const conv = (f) => {
    const h = parseColor(f.html), b = parseColor(f.body), th = parseColor(f.theme);
    return !!(h && b && th && dev(h, b) <= 1 && dev(h, th) <= 1);
  };
  let convT = null, violAfter = 0;
  for (const f of frames) {
    if (convT === null && conv(f)) convT = f.at;
    else if (convT !== null && !conv(f)) violAfter++;
  }
  const join = JOINS[scheme];
  const finalHtml = frames.length ? parseColor(frames[frames.length - 1].html) : null;
  let stripFadeN = 0, stripSegBad = 0, stripsAfterEnd = 0;
  for (const f of frames) {
    if (exitT != null && endT != null && f.at >= exitT - 40 && f.at < endT + 40 && f.stripT && finalHtml) {
      stripFadeN++;
      const c = parseColor(f.stripT);
      if (c && c.some((v, k) => { const lo = Math.min(join.top[k], finalHtml[k]) - 6, hi = Math.max(join.top[k], finalHtml[k]) + 6; return v < lo || v > hi; })) stripSegBad++;
    }
    if (endT != null && f.at >= endT + 40 && (f.stripT || f.stripB)) stripsAfterEnd++;
  }
  return { convT, exitT, endT, violAfter, stripFadeN, stripSegBad, stripsAfterEnd, nFrames: frames.length };
}
function ffOk(name, logs, scheme) {
  const a = facesAudit(logs, scheme);
  const good = a.convT !== null && a.exitT != null && a.convT <= a.exitT && a.violAfter === 0 && a.stripFadeN >= 1 && a.stripSegBad === 0 && a.stripsAfterEnd === 0;
  ok(`${name} F-F 四面同拍收敛（claim 先于淡出、无残留帧、条色淡出窗内收敛）`, good, JSON.stringify(a));
  return a;
}

// ── Part A：WebKit 视频逐帧 ───────────────────────────
async function webkitVideo(browser, { name, scheme, stubDelay, duration }) {
  const vdir = path.join(TMP, name);
  fs.mkdirSync(vdir, { recursive: true });
  const ctx = await browser.newContext({
    viewport: { width: 393, height: 852 }, colorScheme: scheme, reducedMotion: 'no-preference', deviceScaleFactor: 2,
    recordVideo: { dir: vdir, size: { width: 786, height: 1704 } },
  });
  const page = await ctx.newPage();
  await page.addInitScript(RECORDER);
  await page.route('**/moment-web.js', (route) => route.fulfill({ contentType: 'text/javascript', body: stubBody(stubDelay) }));
  await page.goto(BASE, { waitUntil: 'commit' });
  await page.waitForTimeout(duration);
  const logs = await readLogs(page);
  const video = page.video();
  await ctx.close();
  const vpath = await video.path();
  // 25fps 抽帧
  const fdir = path.join(TMP, name + '-frames');
  fs.mkdirSync(fdir, { recursive: true });
  execFileSync('ffmpeg', ['-y', '-loglevel', 'error', '-i', vpath, '-vf', 'fps=25', path.join(fdir, 'f%04d.png')]);
  const files = fs.readdirSync(fdir).filter((f) => f.endsWith('.png')).sort();
  const art = medianArt(logs.frames);
  const rows = [];
  let aBad = 0, bBad = 0, cBad = 0, aN = 0, bN = 0, cN = 0, gBad = 0, gN = 0;
  let seenInplace = false;
  files.forEach((fn, i) => {
    const img = decodePNG(fs.readFileSync(path.join(fdir, fn)));
    const v = frameVerdict(img, img.h / 852, scheme, art);
    const vt = Math.round((i / 25) * 1000);
    // 首个在位帧之前的帧 = 录像预涂黑帧（recordVideo 自
    // 导航前起录、页面首涂前为纯黑），非页面相位、不计账
    // （首跑实证：浅色场 v=0..120 四帧纯黑被误判淡出坏帧）。
    if (!seenInplace && v.phase !== 'inplace') { rows.push({ vt, ...v, phase: 'pre' }); return; }
    seenInplace = true;
    if (v.phase === 'inplace') { aN++; if (v.dGrad > 5 || v.bandStep > 4) aBad++; gN++; if (v.bandPair > 2) gBad++; }
    else if (v.phase === 'gone') { cN++; }
    else { bN++; if (v.dSeg > 0) bBad++; }
    rows.push({ vt, ...v });
    if (i % 6 === 0 || v.phase === 'fade') info(`  [${name}] v=${vt}ms ${v.phase}`, `dGrad=${v.dGrad} dSeg=${v.dSeg} band=${v.bandStep} top=${v.top} bot=${v.bot}`);
  });
  const geo = geoAudit(logs.frames);
  info(`${name} 阶段留痕`, JSON.stringify(logs.stages));
  info(`${name} 帧账`, `video帧=${files.length} inplace=${aN} fade=${bN} gone=${cN} rAF=${logs.frames.length}`);
  ok(`${name} F-A 在位期边缘采样=分带期望±5 且无平色带`, aBad === 0 && aN >= 10, `bad=${aBad}/${aN}`);
  ok(`${name} F-B 淡出期边缘采样落本区期望↔根色线段内`, bBad === 0 && bN >= 1, `bad=${bBad}/${bN}`);
  ok(`${name} F-C 退出后边缘行=根色（有退出后帧）`, cN >= 3, `gone帧=${cN}`);
  ok(`${name} F-D 画布逐帧覆盖视口`, geo.bad === 0, `bad=${geo.bad}/${geo.n}${geo.first ? ' first=' + JSON.stringify(geo.first) : ''}`);
  ok(`${name} F-G 带区单色（同端采样点两两色差 ≤2）`, gBad === 0 && gN >= 10, `bad=${gBad}/${gN}`);
  ffOk(name, logs, scheme);
  // 留档：首帧/淡出中/末帧
  if (files.length) {
    fs.copyFileSync(path.join(fdir, files[0]), path.join(OUT, `${name}-first.png`));
    const fadeIdx = rows.findIndex((r) => r.phase === 'fade');
    if (fadeIdx >= 0) fs.copyFileSync(path.join(fdir, files[fadeIdx]), path.join(OUT, `${name}-fade.png`));
    fs.copyFileSync(path.join(fdir, files[files.length - 1]), path.join(OUT, `${name}-last.png`));
  }
  return { rows, logs };
}

// ── Part B：Chromium CDP screencast 密帧 ──────────────
async function chromiumCast(browser, { name, scheme, stubDelay, duration, safeArea = null }) {
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, colorScheme: scheme, reducedMotion: 'no-preference', deviceScaleFactor: 3 });
  const page = await ctx.newPage();
  const cdp = await ctx.newCDPSession(page);
  if (safeArea) await cdp.send('Emulation.setSafeAreaInsetsOverride', { insets: safeArea });
  await page.addInitScript(RECORDER);
  await page.route('**/moment-web.js', (route) => route.fulfill({ contentType: 'text/javascript', body: stubBody(stubDelay) }));
  const cast = [];
  cdp.on('Page.screencastFrame', (ev) => {
    cast.push({ ts: ev.metadata.timestamp, buf: Buffer.from(ev.data, 'base64') });
    cdp.send('Page.screencastFrameAck', { sessionId: ev.sessionId }).catch(() => {});
  });
  await page.goto(BASE, { waitUntil: 'commit' });
  try {
    await cdp.send('Page.startScreencast', { format: 'png', maxWidth: 1179, maxHeight: 2556, everyNthFrame: 1 });
  } catch (e) {
    // 附着竞态（导航瞬间 target 未稳）：等一拍重试一次
    await page.waitForTimeout(400);
    await cdp.send('Page.startScreencast', { format: 'png', maxWidth: 1179, maxHeight: 2556, everyNthFrame: 1 });
  }
  await page.waitForTimeout(duration);
  await cdp.send('Page.stopScreencast').catch(() => {});
  const logs = await readLogs(page);
  await ctx.close();
  const art = medianArt(logs.frames);
  let aBad = 0, bBad = 0, aN = 0, bN = 0, cN = 0, gBad = 0, gN = 0;
  const rows = [];
  cast.forEach((f, i) => {
    const img = decodePNG(f.buf);
    const v = frameVerdict(img, img.h / 852, scheme, art);
    if (i === 0) info(`  [${name}] cast 帧尺寸`, `${img.w}x${img.h}`);
    if (v.phase === 'inplace') { aN++; if (v.dGrad > 5 || v.bandStep > 4) aBad++; gN++; if (v.bandPair > 2) gBad++; }
    else if (v.phase === 'gone') { cN++; }
    else { bN++; if (v.dSeg > 0) bBad++; }
    rows.push(v);
    if (v.phase === 'fade' || i % 30 === 0) info(`  [${name}] cast#${i} ${v.phase}`, `dGrad=${v.dGrad} dSeg=${v.dSeg} band=${v.bandStep} top=${v.top} bot=${v.bot}`);
  });
  const geo = geoAudit(logs.frames);
  info(`${name} 阶段留痕`, JSON.stringify(logs.stages));
  info(`${name} 帧账`, `cast帧=${cast.length} inplace=${aN} fade=${bN} gone=${cN} rAF=${logs.frames.length}`);
  ok(`${name} F-A 在位期边缘采样=分带期望±5 且无平色带`, aBad === 0 && aN >= 10, `bad=${aBad}/${aN}`);
  ok(`${name} F-B 淡出期边缘采样落本区期望↔根色线段内`, bBad === 0 && bN >= 1, `bad=${bBad}/${bN}`);
  // screencast 为变化驱动：退出后画面静止即停帧，gone 帧
  // 数天然少——以 ≥1 帧根色 + stage end 留痕为凭。
  ok(`${name} F-C 退出后边缘行=根色（有退出后帧）`, cN >= 1 && logs.stages.some((s) => s.e === 'end'), `gone帧=${cN}`);
  ok(`${name} F-D 画布逐帧覆盖视口`, geo.bad === 0, `bad=${geo.bad}/${geo.n}${geo.first ? ' first=' + JSON.stringify(geo.first) : ''}`);
  ok(`${name} F-G 带区单色（同端采样点两两色差 ≤2）`, gBad === 0 && gN >= 10, `bad=${gBad}/${gN}`);
  ffOk(name, logs, scheme);
  const fadeIdx = rows.findIndex((r) => r.phase === 'fade');
  if (fadeIdx >= 0) fs.writeFileSync(path.join(OUT, `${name}-fade.png`), cast[fadeIdx].buf);
  return { rows, logs };
}

// ── Part C：WebKit 工具栏模拟（截图序列）──────────────
async function webkitToolbar(browser) {
  const name = 'webkit-dark-toolbar';
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, colorScheme: 'dark', reducedMotion: 'no-preference', deviceScaleFactor: 3 });
  const page = await ctx.newPage();
  await page.addInitScript(RECORDER);
  await page.route('**/moment-web.js', (route) => route.fulfill({ contentType: 'text/javascript', body: stubBody(500) }));
  const t0 = Date.now();
  await page.goto(BASE, { waitUntil: 'commit' });
  const plan = [{ at: 800, height: 744 }, { at: 1400, height: 852 }];
  let pi = 0;
  const samples = [];
  while (Date.now() - t0 < 2400) {
    const el = Date.now() - t0;
    if (pi < plan.length && el >= plan[pi].at) { await page.setViewportSize({ width: 393, height: plan[pi].height }); pi++; }
    const tStart = Date.now() - t0;
    try {
      const buf = await page.screenshot({ type: 'png' });
      samples.push({ t: tStart, buf });
    } catch (e) { /* 截图与视口切换竞态时跳帧 */ }
  }
  const logs = await readLogs(page);
  await ctx.close();
  const geo = geoAudit(logs.frames);
  info(`${name} 事件`, JSON.stringify(logs.events));
  // 每个截图以最近 rAF 帧的 art 盒算期望（视口高随帧变）
  let aBad = 0, aN = 0;
  for (const s of samples) {
    let best = null, bd = 1e9;
    for (const f of logs.frames) { const d = Math.abs(f.t - s.t); if (d < bd) { bd = d; best = f; } }
    if (!best || !best.art || !best.present) continue;
    const img = decodePNG(s.buf);
    // 截图高与当帧视口高对应（DSF3）：以 img 尺寸反推 dsf
    const dsf = img.h / best.ih;
    const v = frameVerdict(img, dsf, 'dark', best.art);
    if (v.phase === 'inplace') { aN++; if (v.dGrad > 5 || v.bandStep > 4) aBad++; }
    info(`  [${name}] t=${s.t} ${v.phase}`, `dGrad=${v.dGrad} band=${v.bandStep} top=${v.top} bot=${v.bot} ih=${best.ih}`);
  }
  ok(`${name} F-E 突变后画布重覆盖（rAF 全帧）`, geo.bad === 0, `bad=${geo.bad}/${geo.n}${geo.first ? ' first=' + JSON.stringify(geo.first) : ''}`);
  ok(`${name} F-E 突变后边缘采样复归分带期望`, aBad === 0 && aN >= 3, `bad=${aBad}/${aN}`);
}

const wk = await webkit.launch();
const ch = await chromium.launch({ executablePath: CHROME_EXE, args: ['--no-sandbox'] });

// ── REAL 模式（REAL_DIST=<dist 目录>）：真实应用全
// 程 F-F 审计——无 stub，应用本体 boot（diag +2s 写
// boot_ok、真实首派 claim），验四面收敛拍、条收敛与
// 残留帧。旧构建同跑即负对照（收敛只在退出末拍 →
// convT > exitT 必红）。
if (process.env.REAL_DIST) {
  const DIST = process.env.REAL_DIST;
  const MIME = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json', '.png': 'image/png', '.svg': 'image/svg+xml', '.css': 'text/css' };
  const rserver = http.createServer((req, res) => {
    let p = decodeURIComponent((req.url || '/').split('?')[0]);
    if (p === '/') p = '/index.html';
    const fp = path.join(DIST, p);
    if (!fp.startsWith(DIST) || !fs.existsSync(fp)) { res.writeHead(404); res.end('nf'); return; }
    res.writeHead(200, { 'Content-Type': MIME[path.extname(fp)] || 'application/octet-stream', 'Cache-Control': 'no-store' });
    res.end(fs.readFileSync(fp));
  });
  await new Promise((r) => rserver.listen(0, '127.0.0.1', r));
  const RB = `http://127.0.0.1:${rserver.address().port}/`;
  for (const scheme of ['dark', 'light']) {
    const name = `real-${scheme}`;
    const ctx = await wk.newContext({ viewport: { width: 393, height: 852 }, colorScheme: scheme, reducedMotion: 'no-preference', deviceScaleFactor: 2 });
    const page = await ctx.newPage();
    await page.addInitScript(RECORDER);
    await page.goto(RB, { waitUntil: 'commit' });
    await page.waitForTimeout(9500);
    const logs = await readLogs(page);
    info(`${name} 阶段留痕`, JSON.stringify(logs.stages));
    info(`${name} 帧账`, `rAF=${logs.frames.length}`);
    ffOk(name, logs, scheme);
    await ctx.close();
  }
  await wk.close();
  await ch.close();
  rserver.close();
  server.close();
  console.log(fails === 0 ? 'FRAMES ALL PASS' : `FRAMES FAILURES: ${fails}`);
  process.exit(fails === 0 ? 0 : 1);
}

await webkitVideo(wk, { name: 'webkit-dark', scheme: 'dark', stubDelay: 500, duration: 3400 });
await webkitVideo(wk, { name: 'webkit-light', scheme: 'light', stubDelay: 500, duration: 3400 });
await webkitVideo(wk, { name: 'webkit-dark-late', scheme: 'dark', stubDelay: 2600, duration: 5600 });
await chromiumCast(ch, { name: 'chromium-dark', scheme: 'dark', stubDelay: 500, duration: 3400 });
await chromiumCast(ch, { name: 'chromium-light', scheme: 'light', stubDelay: 500, duration: 3400 });
await chromiumCast(ch, { name: 'chromium-dark-insets', scheme: 'dark', stubDelay: 500, duration: 3400, safeArea: { top: 47, left: 0, bottom: 34, right: 0 } });
await webkitToolbar(wk);

await wk.close();
await ch.close();
server.close();
console.log(fails === 0 ? 'FRAMES ALL PASS' : `FRAMES FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);

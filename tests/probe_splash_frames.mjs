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
//  F-A 在位期帧：边缘采样全场对账——六行采样（带区行
//     与内侧行同判）逐点 = 根 CSS 渐变场期望（探针自
//     矢量 JSON 按 CSS 语义复算、当帧视口盒）±5；相
//     邻行接缝步进 ≤ 场自身步进+4（异源平色插入判
//     别）。宿主带在 box 内不绘、带区终判由真机口径
//     （部署后 in-app 浏览器截图采样）承担，本探针守
//     页内场真值与时序。
//  F-B 背景翻转离散同拍：新模型下背景在 claim 拍由
//     渐变场离散翻转为根色（不经淡出混合）——既非在
//     位场、亦非根色的过渡帧 ≤2 且其采样须落在「本
//     点场期望 ↔ 下层根色」线段内 ±6（无第三色）。
//     旧构建的 260ms 渐变淡出会产生整段过渡帧 → 本
//     判据对其为负对照。
//  F-C 退出后帧：边缘行 = 根色 ±3。
//  F-D 几何：splash 在位的每一 rAF 帧画布盒覆盖视口
//     （四边越界 ≤0.5px），含视口突变后的收敛帧。
//  F-E 工具栏模拟场：突变后画布重覆盖 + 边缘行复归 F-A。
//  F-F 同拍收敛 + 根交接（rAF 逐帧审计 html/body/
//     theme 计算值 + 交接态）：首次收敛 ≤ exit 时刻
//     （应用根色落地拍 claim、先于淡出）、收敛后不散
//     开、claim 置 app 状态 ≤ exit 且其后根渐变恒撤、
//     边缘条全程零在场。
//  F-G 带区呈渐变本身：在位帧带区行（上下各两行×三
//     列）逐点对场期望 ≤5（平色 tint/垫层冒充判别）。
//  REAL 模式（REAL_DIST 环境变量）：真实 dist 全程
//     只跑 F-F——旧构建负对照（收敛在退出末拍、claim
//     不置交接态、边缘条在场）必红。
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
// 根背景 CSS 渐变期望（fix_web_splash_fullbleed）：自
// 矢量 JSON 独立复算——先按生成器同公式推发射停点位
// 置（参考盒 1179×2556），再按浏览器语义在当帧视口
// 盒回代（与 replica 探针同实现；不得直映射 SVG 斜
// 坡——盒尺度因子漏算会系统性偏暗，首跑实证）。
function cssGradAt(grad, px, py, vw, vh) {
  const [x1, y1] = grad.start, [x2, y2] = grad.end;
  const dx = x2 - x1, dy = y2 - y1;
  const D = Math.hypot(dx, dy), ux = dx / D, uy = dy / D;
  const Lref = Math.abs(1179 * ux) + Math.abs(2556 * uy);
  const tC = ((589.5 - x1) * ux + (1278 - y1) * uy) / D;
  const stops = grad.stops.map((st) => ({ pos: 0.5 + (st.offset - tC) * (D / Lref), color: st.color }));
  const L = Math.abs(vw * ux) + Math.abs(vh * uy);
  const s = ((px - vw / 2) * ux + (py - vh / 2) * uy) / L + 0.5;
  if (s <= stops[0].pos) return hex(stops[0].color);
  for (let i = 1; i < stops.length; i++) {
    if (s <= stops[i].pos || i === stops.length - 1) {
      const a = stops[i - 1], b = stops[i], u = (s - a.pos) / Math.max(1e-12, b.pos - a.pos);
      const ca = hex(a.color), cb = hex(b.color);
      return ca.map((v, k) => Math.round(v + (cb[k] - v) * Math.max(0, Math.min(1, u))));
    }
  }
  return hex(stops[stops.length - 1].color);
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
    // 铬面交接逐帧留痕（F-F 审计）：html/body 计算
    // 底、当前模 theme-color、根交接态（data-mn-
    // chrome 属性 + 根渐变 image 在位与否）、边缘条
    // 在场数（退役零残留的帧级守）。
    f.html = getComputedStyle(document.documentElement).backgroundColor;
    f.body = document.body ? getComputedStyle(document.body).backgroundColor : null;
    var dk = !!(window.matchMedia && matchMedia('(prefers-color-scheme: dark)').matches);
    var meta = document.querySelector('meta[name="theme-color"][media*="' + (dk ? 'dark' : 'light') + '"]');
    f.theme = meta ? meta.getAttribute('content') : null;
    f.attr = document.documentElement.getAttribute('data-mn-chrome');
    f.grad = getComputedStyle(document.documentElement).backgroundImage !== 'none';
    f.edges = document.querySelectorAll('.mn-splash-edge').length;
    if (art) { var r = art.getBoundingClientRect(); f.art = [Math.round(r.x * 10) / 10, Math.round(r.y * 10) / 10, Math.round(r.width * 10) / 10, Math.round(r.height * 10) / 10]; }
    window.__frames.push(f);
    requestAnimationFrame(rec);
  }
  requestAnimationFrame(rec);
  addEventListener('resize', function () { window.__events.push({ e: 'resize', t: Math.round(performance.now() - t0), ih: window.innerHeight }); });
  if (window.visualViewport) window.visualViewport.addEventListener('resize', function () { window.__events.push({ e: 'vvresize', t: Math.round(performance.now() - t0), vv: Math.round(window.visualViewport.height * 10) / 10 }); });
};

function stubBody(delay, claimDelay) {
  // 建模口径：init 的视觉落地（写根底 + claim）延时
  // claimDelay = 应用挂载延迟——真实应用首派
  // apply_root_bg 在 wasm 挂载拍（先于 boot_ok 的
  // diag+2s 写点），开屏渐变相位 = 页载入→挂载。
  // 旧 stub 即时落地把渐变相位压至亚帧：旧设计靠不
  // 透明画布（art 自带 bg）掩盖、新设计背景归根后
  // 相位如实可见，故延时建模为必需（量法修正、非
  // 产品面）。
  return `
export default function init() {
  setTimeout(function () {
    try {
      var dark = !!(window.matchMedia && matchMedia('(prefers-color-scheme: dark)').matches);
      var root = dark ? '#000000' : '#DAE3F0';
      document.documentElement.style.background = root;
      document.body.style.background = root;
      var m = document.getElementById('main');
      if (m) m.innerHTML = '<div style="position:fixed;inset:0;background:' + root + '"><div style="margin:120px 24px;height:180px;border-radius:24px;background:' + (dark ? '#1c1c1e' : '#ffffff') + '"></div></div>';
      // 应用根色落地同拍 claim（真实 apply_root_bg 的
      // 契约建模；旧外壳无 __mnChrome 时自动空转 =
      // 负对照面）。
      if (window.__mnChrome) window.__mnChrome.claim();
    } catch (e) {}
  }, ${claimDelay});
}
setTimeout(function () { try { localStorage.setItem('moment_boot_ok', 'stub' + Date.now()); } catch (e) {} }, ${delay});
`;
}

// 一帧的边缘采样与相位分类/断言。img 为 decodePNG 结果；
// dsf 按帧实测（img.h / 视口 CSS 高）推导——screencast 与
// 视频抽帧的实际像素尺寸可与请求 DSF 不符，写死必错位
// （本线首跑实证：Chromium screencast 帧高 ≠ 852×3，底
// 行采样落到渐变中段、恒偏 30）。期望全场统一：背景 =
// 根 CSS 渐变（cssGradAt 按当帧视口盒复算）——带区与
// 页内同源同场、无分带期望（fix_web_splash_fullbleed）。
function frameVerdict(img, dsf, scheme) {
  const vec = VEC[scheme], root = ROOTC[scheme];
  const W = img.w, H = img.h;
  const vwCss = W / dsf, vhCss = H / dsf;
  const xs = [0.05, 0.5, 0.95].map((u) => Math.min(W - 1, Math.max(0, Math.round(u * W))));
  const sample = (x, yCss) => img.px(x, Math.min(H - 1, Math.max(0, Math.round(yCss * dsf))));
  const rowYs = [0, 5, 20, vhCss - 21, vhCss - 6, vhCss - 1];
  const rows = rowYs.map((y) => xs.map((x) => ({ got: sample(x, y), exp: cssGradAt(vec.background, x / dsf, y, vwCss, vhCss) })));
  const flat = rows.flat();
  const dGrad = Math.max(...flat.map((p) => dev(p.got, p.exp)));
  const dRoot = Math.max(...flat.map((p) => dev(p.got, root)));
  // 线段偏离（淡出帧判据；逐点以本点场期望为线段端点）
  const segDev = (c, e) => Math.max(...c.map((v, k) => {
    const lo = Math.min(e[k], root[k]) - 6, hi = Math.max(e[k], root[k]) + 6;
    return v < lo ? lo - v : (v > hi ? v - hi : 0);
  }));
  const dSeg = Math.max(...flat.map((p) => segDev(p.got, p.exp)));
  // 接缝步进（在位帧）：相邻行实测步进 − 场自身步进
  // （行对 5↔20 与 vh−21↔vh−6）——场内平滑、异源平色
  // 插入必在此现形。
  const stepExcess = (ra, rb) => Math.max(...ra.map((p, i) => Math.max(0, dev(p.got, rb[i].got) - dev(p.exp, rb[i].exp))));
  const bandStep = Math.max(stepExcess(rows[1], rows[2]), stepExcess(rows[3], rows[4]));
  // F-G 带区呈渐变本身：带区行（0/5 与 vh−6/vh−1）
  // 逐点对场期望的最大偏差（平色 tint/垫层冒充即红）。
  const bandDev = Math.max(...[rows[0], rows[1], rows[4], rows[5]].flat().map((p) => dev(p.got, p.exp)));
  let phase = 'fade';
  if (dGrad <= 5) phase = 'inplace';
  else if (dRoot <= 3) phase = 'gone';
  return { phase, dGrad, dRoot, dSeg, bandStep, bandDev, top: rows[0][1].got, bot: rows[5][1].got };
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

const readLogs = (page) => page.evaluate(() => ({
  frames: window.__frames || [], events: window.__events || [], anchor: window.__anchor || null,
  stages: JSON.parse(localStorage.getItem('moment_splash_pending_v1') || '[]'),
}));

// ── F-F 铬面交接审计（rAF 逐帧留痕）────────────────
// 收敛定义：html/body/theme 三面两两 dev ≤1（同值）。
// 判据：首次收敛时刻 convT 须 ≤ exit 时刻（收敛拍 =
// 应用根色落地拍、先于淡出，不是退出末拍补写）；收敛
// 后不得再散开（violAfter=0）；根交接（claim 置
// data-mn-chrome=app）须发生且 claimT ≤ exitT、交接
// 后根渐变 image 恒撤（gradViol=0）；边缘条全程零
// 在场（edgesSeen=0、退役零残留的帧级面）。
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
  let claimT = null, gradViol = 0, edgesSeen = 0;
  for (const f of frames) {
    if (f.edges) edgesSeen += f.edges;
    if (claimT === null && f.attr === 'app') claimT = f.at;
    if (claimT !== null && f.at >= claimT && f.grad) gradViol++;
  }
  return { convT, exitT, endT, violAfter, claimT, gradViol, edgesSeen, nFrames: frames.length };
}
function ffOk(name, logs, scheme) {
  const a = facesAudit(logs, scheme);
  const good = a.convT !== null && a.exitT != null && a.convT <= a.exitT && a.violAfter === 0 && a.claimT !== null && a.claimT <= a.exitT && a.gradViol === 0 && a.edgesSeen === 0;
  ok(`${name} F-F 同拍收敛 + 根交接（claim 先于淡出、交接后渐变恒撤、无残留帧、边缘条零在场）`, good, JSON.stringify(a));
  return a;
}

// ── Part A：WebKit 视频逐帧 ───────────────────────────
async function webkitVideo(browser, { name, scheme, stubDelay, duration, claimDelay = 600 }) {
  const vdir = path.join(TMP, name);
  fs.mkdirSync(vdir, { recursive: true });
  const ctx = await browser.newContext({
    viewport: { width: 393, height: 852 }, colorScheme: scheme, reducedMotion: 'no-preference', deviceScaleFactor: 2,
    recordVideo: { dir: vdir, size: { width: 786, height: 1704 } },
  });
  const page = await ctx.newPage();
  await page.addInitScript(RECORDER);
  await page.route('**/moment-web.js', (route) => route.fulfill({ contentType: 'text/javascript', body: stubBody(stubDelay, claimDelay) }));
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
  const rows = [];
  let aBad = 0, bBad = 0, cBad = 0, aN = 0, bN = 0, cN = 0, gBad = 0, gN = 0;
  let seenInplace = false;
  files.forEach((fn, i) => {
    const img = decodePNG(fs.readFileSync(path.join(fdir, fn)));
    const v = frameVerdict(img, img.h / 852, scheme);
    const vt = Math.round((i / 25) * 1000);
    // 首个在位帧之前的帧 = 录像预涂黑帧（recordVideo 自
    // 导航前起录、页面首涂前为纯黑），非页面相位、不计账
    // （首跑实证：浅色场 v=0..120 四帧纯黑被误判淡出坏帧）。
    if (!seenInplace && v.phase !== 'inplace') { rows.push({ vt, ...v, phase: 'pre' }); return; }
    seenInplace = true;
    if (v.phase === 'inplace') { aN++; if (v.dGrad > 5 || v.bandStep > 4) aBad++; gN++; if (v.bandDev > 5) gBad++; }
    else if (v.phase === 'gone') { cN++; }
    else { bN++; if (v.dSeg > 0) bBad++; }
    rows.push({ vt, ...v });
    if (i % 6 === 0 || v.phase === 'fade') info(`  [${name}] v=${vt}ms ${v.phase}`, `dGrad=${v.dGrad} dSeg=${v.dSeg} band=${v.bandStep} top=${v.top} bot=${v.bot}`);
  });
  const geo = geoAudit(logs.frames);
  info(`${name} 阶段留痕`, JSON.stringify(logs.stages));
  info(`${name} 帧账`, `video帧=${files.length} inplace=${aN} fade=${bN} gone=${cN} rAF=${logs.frames.length}`);
  ok(`${name} F-A 在位期边缘采样=根渐变场期望±5 且接缝无超额步进`, aBad === 0 && aN >= 10, `bad=${aBad}/${aN}`);
  ok(`${name} F-B 背景翻转离散同拍（过渡窗 ≤2 帧、窗内采样落场↔根色线段无第三色）`, bBad === 0 && bN <= 2, `bad=${bBad}/${bN}`);
  ok(`${name} F-C 退出后边缘行=根色（有退出后帧）`, cN >= 3, `gone帧=${cN}`);
  ok(`${name} F-D 画布逐帧覆盖视口`, geo.bad === 0, `bad=${geo.bad}/${geo.n}${geo.first ? ' first=' + JSON.stringify(geo.first) : ''}`);
  ok(`${name} F-G 带区呈渐变本身（带区行逐点对场期望 ≤5）`, gBad === 0 && gN >= 10, `bad=${gBad}/${gN}`);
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
async function chromiumCast(browser, { name, scheme, stubDelay, duration, safeArea = null, claimDelay = 1100 }) {
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, colorScheme: scheme, reducedMotion: 'no-preference', deviceScaleFactor: 3 });
  const page = await ctx.newPage();
  const cdp = await ctx.newCDPSession(page);
  if (safeArea) await cdp.send('Emulation.setSafeAreaInsetsOverride', { insets: safeArea });
  await page.addInitScript(RECORDER);
  await page.route('**/moment-web.js', (route) => route.fulfill({ contentType: 'text/javascript', body: stubBody(stubDelay, claimDelay) }));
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
  let aBad = 0, bBad = 0, aN = 0, bN = 0, cN = 0, gBad = 0, gN = 0;
  const rows = [];
  let seenPaint = false;
  cast.forEach((f, i) => {
    const img = decodePNG(f.buf);
    const v = frameVerdict(img, img.h / 852, scheme);
    if (i === 0) info(`  [${name}] cast 帧尺寸`, `${img.w}x${img.h}`);
    // 首绘前空白帧（场/根皆远）不入账（量法：未绘帧
    // 非页面状态）。
    if (!seenPaint && v.dGrad > 40 && v.dRoot > 40) return;
    seenPaint = true;
    if (v.phase === 'inplace') { aN++; if (v.dGrad > 5 || v.bandStep > 4) aBad++; gN++; if (v.bandDev > 5) gBad++; }
    else if (v.phase === 'gone') { cN++; }
    else { bN++; if (v.dSeg > 0) bBad++; }
    rows.push(v);
    if (v.phase === 'fade' || i % 30 === 0) info(`  [${name}] cast#${i} ${v.phase}`, `dGrad=${v.dGrad} dSeg=${v.dSeg} band=${v.bandStep} top=${v.top} bot=${v.bot}`);
  });
  const geo = geoAudit(logs.frames);
  info(`${name} 阶段留痕`, JSON.stringify(logs.stages));
  info(`${name} 帧账`, `cast帧=${cast.length} inplace=${aN} fade=${bN} gone=${cN} rAF=${logs.frames.length}`);
  ok(`${name} F-A 在位期边缘采样=根渐变场期望±5 且接缝无超额步进`, aBad === 0 && aN >= 10, `bad=${aBad}/${aN}`);
  ok(`${name} F-B 背景翻转离散同拍（过渡窗 ≤2 帧、窗内采样落场↔根色线段无第三色）`, bBad === 0 && bN <= 2, `bad=${bBad}/${bN}`);
  // screencast 为变化驱动：退出后画面静止即停帧，gone 帧
  // 数天然少——以 ≥1 帧根色 + stage end 留痕为凭。
  ok(`${name} F-C 退出后边缘行=根色（有退出后帧）`, cN >= 1 && logs.stages.some((s) => s.e === 'end'), `gone帧=${cN}`);
  ok(`${name} F-D 画布逐帧覆盖视口`, geo.bad === 0, `bad=${geo.bad}/${geo.n}${geo.first ? ' first=' + JSON.stringify(geo.first) : ''}`);
  ok(`${name} F-G 带区呈渐变本身（带区行逐点对场期望 ≤5）`, gBad === 0 && gN >= 10, `bad=${gBad}/${gN}`);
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
  await page.route('**/moment-web.js', (route) => route.fulfill({ contentType: 'text/javascript', body: stubBody(500, 600) }));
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
    const v = frameVerdict(img, dsf, 'dark');
    if (v.phase === 'inplace') { aN++; if (v.dGrad > 5 || v.bandStep > 4) aBad++; }
    info(`  [${name}] t=${s.t} ${v.phase}`, `dGrad=${v.dGrad} band=${v.bandStep} top=${v.top} bot=${v.bot} ih=${best.ih}`);
  }
  ok(`${name} F-E 突变后画布重覆盖（rAF 全帧）`, geo.bad === 0, `bad=${geo.bad}/${geo.n}${geo.first ? ' first=' + JSON.stringify(geo.first) : ''}`);
  ok(`${name} F-E 突变后边缘采样复归根渐变场期望`, aBad === 0 && aN >= 3, `bad=${aBad}/${aN}`);
}

const wk = await webkit.launch();
const ch = await chromium.launch({ executablePath: CHROME_EXE, args: ['--no-sandbox'] });

// ── REAL 模式（REAL_DIST=<dist 目录>）：真实应用全
// 程 F-F 审计——无 stub，应用本体 boot（diag +2s 写
// boot_ok、真实首派 claim），验四面收敛拍、根交接与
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
await webkitVideo(wk, { name: 'webkit-dark-late', scheme: 'dark', stubDelay: 2600, duration: 5600, claimDelay: 1200 });
await chromiumCast(ch, { name: 'chromium-dark', scheme: 'dark', stubDelay: 500, duration: 3400 });
await chromiumCast(ch, { name: 'chromium-light', scheme: 'light', stubDelay: 500, duration: 3400 });
await chromiumCast(ch, { name: 'chromium-dark-insets', scheme: 'dark', stubDelay: 500, duration: 3400, safeArea: { top: 47, left: 0, bottom: 34, right: 0 } });
await webkitToolbar(wk);

await wk.close();
await ch.close();
server.close();
console.log(fails === 0 ? 'FRAMES ALL PASS' : `FRAMES FAILURES: ${fails}`);
process.exit(fails === 0 ? 0 : 1);

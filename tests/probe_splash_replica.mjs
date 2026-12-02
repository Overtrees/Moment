// 开屏复刻探针（feat_web_splash_replica，2026-12-01）：
// 伺服源 = 本仓 rust/apps/web/index.html 单文件（与
// probe_launch_readability 同口径的外壳单文件伺服），
// 应用模块 moment-web.js 以可控 stub 顶替——stub 按场
// 景在指定时刻写 moment_boot_ok（= 应用 diag::init 的
// 存活信号、开屏退出管理器的就绪输入），使呈现/时序/
// 降级各面可确定性量测。真实应用的端到端退出由
// smoke-rustweb-misc 第 1 节守（真 dist 全链）。
// 断言面：
//  S1 渐变端点像素（截图采样 vs 原生矢量 JSON 停点表
//     在探针内独立插值，±3/通道）；S2 logo 中心色；
//  S3 标语填充色与对比度量测（记录 + 下限 sanity）；
//  S4 呼吸峰值（logo 宽比 ≈1.035、标语纵移 ≈-23.004·s）；
//  S5 就绪门 + 动效结束点退出（2026-12-01 时长改
//     判：退出 = 动效结束 ∧ 已就绪、无独立驻留计时
//     器；早/晚就绪两场 + 相位留痕对账）；S5-NC 负
//     对照（boot_ok 同值不触发就绪）；
//  S10 安全区覆盖（fix_web_splash_safearea）：S10a
//     CDP 注入安全区 inset（47/34）下画布盒几何过扫
//     断言（上/下过扫 ≥ 对应 inset、旧恰覆规则在此
//     红）；S10b 常态/视口变高/呼吸峰值三时点：上下
//     极边行 = 根渐变场期望（cssGradAt、±3）、内侧行
//     与左右列渐变多色、无根底/白（回归守）。
//  S11 深色全网格渐变插值（fix_web_splash_dark）：
//     深色场 6×3 网格逐点对深色停点表按根 CSS 渐变
//     语义独立复算（cssGradAt、±3/通道）+ 上下行差
//     ≥10 的非平色断言——锁「深色根背景真绘出且为
//     原生深色灰阶渐变」，平色托底形态（背景未绘）
//     在本节必红（S9 深色抽查仅角点单点、本节补全
//     域判别面）。
//  S12 根背景全面铺满（fix_web_root_converge；
//     fix_web_splash_fullbleed 改判）：单画者根背景
//     的行为面——衔接值由探针自原生矢量 JSON 独立
//     复算（沿画布横边密集采样、逐通道 midrange，
//     与生成器同定义），与 index 实读逐值对账：两
//     meta content = 上边缘值、html 计算底 = 上边
//     缘值且根渐变 image 在位未交接、body 无背景、
//     #mn-splash 计算底 = 透明（内容层不自带背
//     景）、边缘条零在场；截图上下边行（= 渐变场
//     首/末行）与衔接值的缝步进对账 + 逐点场期望
//     对账（边行呈渐变本身）；视口尺寸变化（竖→
//     横）后前景变换与画布覆盖重收敛实测（resize/
//     visualViewport resize 消费面）；退出后根面三
//     件（html/body/theme-color）= 根值、根渐变已
//     撤（attr=app、image=none）；退出后配色翻转
//     经 matchMedia change 监听重收敛。旧形态（垫
//     层字面量 / #mn-splash 带垫层 / 边缘条在场 /
//     restChrome 不管 html / 无翻转监听）在
//     S12a/S12d/S12e 必红（负对照成立面）。
//  S6 减动效即时退出且无动画；S7 ?rescue=1 不挂开屏；
//  S8 看门狗救援条压覆盖层（elementFromPoint 实证）；
//  S9 视口矩阵（9 视口 × 几何占比 vs 规格推导值，容差
//     中心 ±1.5% 视口长、尺寸 ±2%、宽高比 1±0.02；截
//     图留档 docs/reports/splash-replica-shots/）。
// 用法：node tests/probe_splash_replica.mjs [baseIgnore]
// （自伺服、忽略 baseURL，与 launch_readability 同例）。
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import zlib from 'node:zlib';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const HTML = fs.readFileSync(path.join(ROOT, 'rust/apps/web/index.html'), 'utf8');
const VEC = {
  light: JSON.parse(fs.readFileSync(path.join(ROOT, 'rust/apps/ios/app/assets/native-splash/MomentSplash-light-vector.json'), 'utf8')),
  dark: JSON.parse(fs.readFileSync(path.join(ROOT, 'rust/apps/ios/app/assets/native-splash/MomentSplash-dark-vector.json'), 'utf8')),
};
const SHOTS = path.join(ROOT, 'docs/reports/splash-replica-shots');
fs.mkdirSync(SHOTS, { recursive: true });
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';

let fails = 0;
const ok = (name, cond, detail = '') => { console.log((cond ? '✓ ' : '✗ ') + name + (detail ? ' — ' + detail : '')); if (!cond) fails++; };
const info = (name, detail) => console.log('· ' + name + (detail ? ' — ' + detail : ''));

// ── 极小 PNG 解码（8-bit RGB/RGBA、非隔行，Playwright
//    截图口径；仅供像素采样）─────────────────────────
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

// ── 原生规格独立推导（停点插值 + slice 变换）────────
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
// 根背景 CSS 渐变期望（fix_web_splash_fullbleed）：背景
// 自根 html 的 linear-gradient 绘（生成器把 SVG 轴仿射
// 重映射到 CSS 渐变线）——探针自矢量 JSON 独立复算：
// 先按生成器同公式推发射停点位置（参考盒 1179×2556
// 上的 s = 0.5 + (t − tC)·(D/Lref)），再按浏览器语义
// 在当盒 (vw×vh) 回代（线长 L = |vw·ux| + |vh·uy|、
// s 按盒心投影）。CSS 渐变为盒相对：同宽高比盒上相对
// 场与参考盒恒等、异宽高比按 CSS 语义自适应——期望
// 必须走发射停点回代，不得直映射 SVG 斜坡（首跑实
// 证：直映射漏盒尺度因子、期望系统性偏暗）。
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
const sliceTf = (vw, vh) => { const s = Math.max(vw / 1179, vh / 2556); return { s, ox: (vw - 1179 * s) / 2, oy: (vh - 2556 * s) / 2 }; };
const toCanvas = (tf, px, py) => [(px - tf.ox) / tf.s, (py - tf.oy) / tf.s];
const close3 = (a, b, tol) => a.every((v, i) => Math.abs(v - b[i]) <= tol);

// ── 伺服 + stub ────────────────────────────────────
const server = http.createServer((req, res) => {
  if (req.url === '/' || req.url.startsWith('/?')) { res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' }); res.end(HTML); }
  else { res.writeHead(404); res.end('nf'); }
});
await new Promise((r) => server.listen(0, '127.0.0.1', r));
const BASE = `http://127.0.0.1:${server.address().port}/`;

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
async function openSplash({ viewport, colorScheme = 'light', reducedMotion = 'no-preference', stubDelay = null, preseed = null, query = '', dsf = 1, safeArea = null, claimStub = false }) {
  const ctx = await browser.newContext({ viewport, colorScheme, reducedMotion, deviceScaleFactor: dsf });
  const page = await ctx.newPage();
  if (safeArea) {
    // 安全区模型：CDP 注入设备 inset（headless-shell
    // 实测支持 Emulation.setSafeAreaInsetsOverride，
    // env() 随之取注入值）——须在导航前设置。
    const cdp = await ctx.newCDPSession(page);
    await cdp.send('Emulation.setSafeAreaInsetsOverride', { insets: safeArea });
  }
  await page.route('**/moment-web.js', (route) => {
    const timer = stubDelay === null
      ? ''
      : `setTimeout(() => { try { localStorage.setItem('moment_boot_ok', window.__STUB_BOOT_VALUE || String(Date.now())); } catch (e) {} }, ${stubDelay});`;
    // claimStub：按真实应用 apply_root_bg 的落地形态
    // 建模——首帧即写 html/body 内联根底 + #main 根面
    // 并同拍调 __mnChrome.claim()（单一机制的应用侧
    // 契约；S12f 专用，其余节用不 claim 的降级形态）。
    const claim = claimStub
      ? `(function () { var dark = matchMedia('(prefers-color-scheme: dark)').matches; var root = dark ? '#000000' : '#DAE3F0'; document.documentElement.style.background = root; document.body.style.background = root; var m = document.getElementById('main'); if (m) m.innerHTML = '<div style="position:fixed;inset:0;background:' + root + '"></div>'; if (window.__mnChrome) window.__mnChrome.claim(); })();`
      : '';
    route.fulfill({ contentType: 'text/javascript', body: claim + timer + '\nexport default function init() {}' });
  });
  if (preseed !== null) {
    await page.addInitScript((v) => { try { localStorage.setItem('moment_boot_ok', v); } catch (e) {} window.__STUB_BOOT_VALUE = v; }, preseed);
  }
  const t0 = Date.now();
  await page.goto(BASE + query, { waitUntil: 'commit' });
  return { ctx, page, t0 };
}
const splashState = (page) => page.evaluate(() => {
  const el = document.getElementById('mn-splash');
  if (!el) return { present: false, opacity: 1 };
  return { present: true, opacity: parseFloat(getComputedStyle(el).opacity) };
});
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
  const use = document.querySelector('.mn-splash-logo-l, .mn-splash-logo-d');
  const visUse = [...document.querySelectorAll('.mn-splash-logo-l, .mn-splash-logo-d')].find((e) => getComputedStyle(e).display !== 'none');
  const tag = document.querySelector('.mn-splash-tagline');
  const r = (e) => { const b = e.getBoundingClientRect(); return { x: b.x, y: b.y, w: b.width, h: b.height, cx: b.x + b.width / 2, cy: b.y + b.height / 2 }; };
  return { logo: r(visUse || use), tag: r(tag) };
});

// ── S1/S2/S3 呈现像素（393×852 浅色、DSF 3 采样：
//    标语字形笔画在 DSF 1 下亚像素抗锯齿、无纯填充像
//    素可采，与 probe_launch_readability 同口径）───
{
  const DSF = 3;
  const { ctx, page: page3 } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: 60000, dsf: DSF });
  await page3.waitForTimeout(350);
  const img = await shot(page3, 's1-phone-light');
  const tf = sliceTf(393, 852);
  const bg = VEC.light.background;
  // 采样点：背景 = 根 CSS 渐变（视口盒映射、cssGradAt
  // 期望）；采样点沿用 r2 复审坐标（3,15)/(389,836) 等
  // 四角——判别面不变、期望引擎换根渐变语义。
  for (const [name, px, py] of [['左上', 3, 15], ['右下', 389, 836], ['左下', 3, 836], ['右上', 389, 15]]) {
    const exp = cssGradAt(bg, px, py, 393, 852), got = img.px(px * DSF, py * DSF);
    ok(`S1 背景渐变${name}`, close3(got, exp, 3), `期望 ${exp} 实测 ${got}`);
  }
  const rects = await fgRects(page3);
  const [lcx, lcy] = toCanvas(tf, Math.round(rects.logo.cx), Math.round(rects.logo.cy));
  const expC = gradAt(VEC.light.logo.gradient, lcx, lcy);
  const gotC = img.px(Math.round(rects.logo.cx * DSF), Math.round(rects.logo.cy * DSF));
  ok('S2 logo 中心色', close3(gotC, expC, 3), `画布 (${lcx.toFixed(1)},${lcy.toFixed(1)}) 期望 ${expC} 实测 ${gotC}`);
  // S3：标语 bbox 内找近白填充像素（字形），背景取 bbox
  // 四角渐变值的最坏（最亮）点算对比度。
  const tb = rects.tag;
  let fill = null;
  for (let y = Math.max(0, Math.floor(tb.y * DSF)); y < Math.min(852 * DSF, (tb.y + tb.h) * DSF) && !fill; y += 1)
    for (let x = Math.max(0, Math.floor(tb.x * DSF)); x < Math.min(393 * DSF, (tb.x + tb.w) * DSF); x += 1) {
      const p = img.px(x, y);
      if (p[0] > 245 && p[1] > 245 && p[2] > 245) { fill = p; break; }
    }
  ok('S3 标语填充 ≈ #FFFFFF', !!fill && close3(fill, [255, 255, 255], 4), `实测 ${fill}`);
  const lum = (c) => { const f = (v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); }; return 0.2126 * f(c[0]) + 0.7152 * f(c[1]) + 0.0722 * f(c[2]); };
  let worst = 1e9;
  for (const [px, py] of [[tb.x, tb.y], [tb.x + tb.w, tb.y], [tb.x, tb.y + tb.h], [tb.x + tb.w, tb.y + tb.h], [tb.cx, tb.cy]]) {
    const bgc = cssGradAt(bg, px, py, 393, 852);
    const ratio = (lum([255, 255, 255]) + 0.05) / (lum(bgc) + 0.05);
    worst = Math.min(worst, ratio);
  }
  info('S3 标语白字 vs 背景渐变最坏点对比度（量测记录）', worst.toFixed(2) + ':1');
  ok('S3 对比度 ≥3.5（sanity 下限；与 AA 的关系见报告差异表）', worst >= 3.5, worst.toFixed(2));
  await ctx.close();
}

// ── S4 呼吸峰值 ────────────────────────────────────
{
  const { ctx, page } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: 60000 });
  const samples = [];
  const start = Date.now();
  while (Date.now() - start < 1500) {
    const r = await fgRects(page);
    samples.push({ t: Date.now() - start, lw: r.logo.w, ty: r.tag.y });
    await page.waitForTimeout(40);
  }
  const base = samples.filter((s) => s.t < 420);
  const bw = base.reduce((a, s) => a + s.lw, 0) / base.length;
  const by = base.reduce((a, s) => a + s.ty, 0) / base.length;
  const peakW = Math.max(...samples.map((s) => s.lw)) / bw;
  const peakDy = Math.min(...samples.map((s) => s.ty)) - by;
  ok('S4 呼吸峰值 logo 宽比 ∈ [1.025, 1.045]', peakW >= 1.025 && peakW <= 1.045, peakW.toFixed(4));
  const expDy = -23.004 * sliceTf(393, 852).s;
  ok('S4 标语峰值纵移 ≈ -23.004·s ±1.5px', Math.abs(peakDy - expDy) <= 1.5, `实测 ${peakDy.toFixed(2)} 期望 ${expDy.toFixed(2)}`);
  await ctx.close();
}

// ── S5 就绪门 + 驻留（早/晚就绪 + 留痕对账 + 负对照）─
{
  const { ctx, page, t0 } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: 600 });
  await page.waitForTimeout(Math.max(0, 1200 - (Date.now() - t0)));
  ok('S5 早就绪：1200ms 时覆盖层仍在（动效未结束）', (await splashState(page)).present);
  let fadeAt = 0;
  while (Date.now() - t0 < 2800) {
    const st = await splashState(page);
    if (!st.present || st.opacity < 0.99) { fadeAt = Date.now() - t0; break; }
    await page.waitForTimeout(40);
  }
  ok('S5 退出起始 ∈ [1400, 2100]ms（动效结束点 1500 ± 轮询/帧）', fadeAt >= 1400 && fadeAt <= 2100, fadeAt + 'ms');
  ok('S5 2800ms 前卸载', await waitGone(page, 800));
  const evs = await page.evaluate(() => JSON.parse(localStorage.getItem('moment_splash_pending_v1') || '[]'));
  const kinds = evs.map((e) => e.e).join(',');
  ok('S5 相位留痕序 show,data,timeline,exit,takeover,end', kinds === 'show,data,timeline,exit,takeover,end', kinds);
  const exitEv = evs.find((e) => e.e === 'exit');
  ok('S5 exit 对账 data≈600±400 且 timeline≈1500±150（动效结束点）', !!exitEv && Math.abs(exitEv.d - 600) <= 400 && Math.abs(exitEv.tl - 1500) <= 150, JSON.stringify(exitEv));
  await ctx.close();
}
{
  const { ctx, page, t0 } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: 4000 });
  await page.waitForTimeout(Math.max(0, 3000 - (Date.now() - t0)));
  ok('S5b 晚就绪：3000ms 时覆盖层仍在（就绪门未开）', (await splashState(page)).present);
  let fadeAt = 0;
  while (Date.now() - t0 < 5600) {
    const st = await splashState(page);
    if (!st.present || st.opacity < 0.99) { fadeAt = Date.now() - t0; break; }
    await page.waitForTimeout(40);
  }
  ok('S5b 退出起始 ∈ [3950, 4700]ms（就绪后首轮询）', fadeAt >= 3950 && fadeAt <= 4700, fadeAt + 'ms');
  await ctx.close();
}
{
  // 负对照：boot_ok 预置同值、stub 回写同值 → 无变化
  // → 就绪永不触发、覆盖层 3s 仍在（变化检测语义）。
  const { ctx, page } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: 600, preseed: 'SEED_SAME' });
  await page.waitForTimeout(3000);
  ok('S5-NC 负对照：boot_ok 同值回写不触发就绪', (await splashState(page)).present);
  await ctx.close();
}

// ── S6 减动效 ──────────────────────────────────────
{
  const { ctx, page, t0 } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: 600, reducedMotion: 'reduce' });
  const anim = await page.evaluate(() => getComputedStyle(document.querySelector('.mn-splash-breath-logo')).animationName);
  ok('S6 减动效：呼吸动画未挂载', anim === 'none', anim);
  ok('S6 减动效：1500ms 内卸载（驻留归零）', await waitGone(page, 1500), `${Date.now() - t0}ms`);
  await ctx.close();
}

// ── S7 ?rescue=1 不挂开屏 ──────────────────────────
{
  const { ctx, page } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: null, query: '?rescue=1' });
  await page.waitForTimeout(300);
  ok('S7 ?rescue=1：覆盖层不存在', !(await splashState(page)).present);
  ok('S7 ?rescue=1：救援面板在位', await page.evaluate(() => !!document.getElementById('mn-rescue')));
  const evs = await page.evaluate(() => JSON.parse(localStorage.getItem('moment_splash_pending_v1') || '[]'));
  ok('S7 留痕 skip reason=rescue', evs.some((e) => e.e === 'skip' && e.r === 'rescue'), JSON.stringify(evs));
  await ctx.close();
}

// ── S8 看门狗救援条压覆盖层 ────────────────────────
{
  const { ctx, page } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: null });
  await page.waitForSelector('#mn-rescue-bar', { timeout: 16000 });
  const top = await page.evaluate(() => {
    const bar = document.getElementById('mn-rescue-bar');
    const r = bar.getBoundingClientRect();
    const el = document.elementFromPoint(r.x + r.width / 2, r.y + r.height / 2);
    return { hit: !!el && (el === bar || bar.contains(el)), splash: !!document.getElementById('mn-splash') };
  });
  ok('S8 12s 看门狗出条且压覆盖层之上（命中实证）', top.hit && top.splash, JSON.stringify(top));
  await ctx.close();
}

// ── S10 安全区覆盖（fix_web_splash_safearea）──────
// S10a：CDP 注入安全区 inset（上 47 / 下 34，iPhone
// 量级、仅作模型量）后，画布盒必须自布局视口两端
// 向外过扫 ≥ 对应 inset——覆盖目标是「可绘制区 =
// 布局视口 + 安全区带」。旧恰覆规则（画布 = 视口）
// 在此三断言全红（负对照成立面）。
{
  const { ctx, page } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: 60000, safeArea: { top: 47, bottom: 34, left: 0, right: 0 } });
  await page.waitForTimeout(300);
  const g = await page.evaluate(() => {
    const a = document.querySelector('.mn-splash-art').getBoundingClientRect();
    return { y: a.y, b: a.bottom, h: a.height, ih: window.innerHeight };
  });
  ok('S10a 画布上过扫 ≥ 顶部 inset（47）', g.y <= -46, `art.y=${g.y.toFixed(1)}`);
  ok('S10a 画布下过扫 ≥ 底部 inset（34）', g.b >= g.ih + 33, `art.bottom=${g.b.toFixed(1)} ih=${g.ih}`);
  ok('S10a 画布高 ≥ 视口高 + 两 inset（81）', g.h >= g.ih + 79, `art.h=${g.h.toFixed(1)} ih=${g.ih}`);
  await ctx.close();
}
// S10b：三时点（常态 / 视口变高=工具栏收起 / 呼吸
// 峰值）四边像素守恒。上下极边行 = 根渐变场本身的
// 首/末行（fix_web_splash_fullbleed：背景归根、无
// 边缘条）：逐点须 = cssGradAt 场期望 ±3 且无根底
// /白；内侧行（距边 14px）同为场判别——渐变多色、
// 无根底/白；左右列同旧。引擎内视口模型下旧码亦
// 过，本组为回归守；判别面在 S10a。
{
  const { ctx, page } = await openSplash({ viewport: { width: 393, height: 740 }, stubDelay: 60000 });
  const badPx = (p) => (p[0] === 218 && p[1] === 227 && p[2] === 240) || (p[0] === 255 && p[1] === 255 && p[2] === 255);
  const checkEdges = async (label) => {
    const img = decodePNG(await page.screenshot({ type: 'png' }));
    for (const [edge, y] of [['顶', 1], ['底', img.h - 2]]) {
      let bad = 0, off = 0;
      for (let x = 0; x < img.w; x += 3) { const p = img.px(x, y); const ev = cssGradAt(VEC.light.background, x, y, img.w, img.h); if (badPx(p)) bad++; if (Math.max(Math.abs(p[0] - ev[0]), Math.abs(p[1] - ev[1]), Math.abs(p[2] - ev[2])) > 3) off++; }
      ok(`S10b ${label}·${edge}边行 = 根渐变场期望 ±3 且无根底/白`, off === 0 && bad === 0, `off=${off} bad=${bad}`);
    }
    for (const [edge, y] of [['顶内', 14], ['底内', img.h - 15]]) {
      const set = new Set(); let bad = 0;
      for (let x = 0; x < img.w; x += 3) { const p = img.px(x, y); set.add(p.join(',')); if (badPx(p)) bad++; }
      ok(`S10b ${label}·${edge}行渐变多色且无根底/白`, set.size > 3 && bad === 0, `uniq=${set.size} bad=${bad}`);
    }
    for (const [edge, x] of [['左', 1], ['右', img.w - 2]]) {
      const set = new Set(); let bad = 0;
      for (let y = 0; y < img.h; y += 3) { const p = img.px(x, y); set.add(p.join(',')); if (badPx(p)) bad++; }
      ok(`S10b ${label}·${edge}边列渐变多色且无根底/白`, set.size > 3 && bad === 0, `uniq=${set.size} bad=${bad}`);
    }
  };
  await page.waitForTimeout(300);
  await checkEdges('常态');
  await page.setViewportSize({ width: 393, height: 852 });
  await page.waitForTimeout(120);
  await checkEdges('视口变高');
  // 呼吸峰值 ≈ T0+500+460=960ms：回小视口重载计时
  await page.setViewportSize({ width: 393, height: 740 });
  await page.reload({ waitUntil: 'commit' });
  await page.waitForTimeout(960);
  await checkEdges('呼吸峰值');
  await ctx.close();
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
  const { ctx, page } = await openSplash({ viewport: { width: vw, height: vh }, stubDelay: 60000 });
  await page.waitForTimeout(300);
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
  await ctx.close();
}
// 深色抽查（手机 + 平板横）：背景端点与 logo 深色渐变
for (const [name, vw, vh] of [['dark-phone', 430, 932], ['dark-tablet-landscape', 1180, 820]]) {
  const { ctx, page } = await openSplash({ viewport: { width: vw, height: vh }, stubDelay: 60000, colorScheme: 'dark' });
  await page.waitForTimeout(300);
  const img = await shot(page, 's9-' + name);
  const exp = cssGradAt(VEC.dark.background, 3, 15, vw, vh), got = img.px(3, 15);
  ok(`S9 ${name}：深色背景渐变左上`, close3(got, exp, 3), `期望 ${exp} 实测 ${got}`);
  const r = await fgRects(page);
  // logo 渐变为 userSpaceOnUse、随前景组变换同行——其
  // 视觉中心像素恒 = 渐变在画布中心 (589.5,1113.5) 的
  // 值（画布锚/封顶两模式同理），与 S2 同口径。
  const expLogo = gradAt(VEC.dark.logo.gradient, 589.5, 1113.5);
  const c = img.px(Math.round(r.logo.cx), Math.round(r.logo.cy));
  ok(`S9 ${name}：深色 logo 中心色`, close3(c, expLogo, 3), `期望 ${expLogo} 实测 ${c}`);
  await ctx.close();
}

// ── S11 深色全网格渐变插值（fix_web_splash_dark）────
// 深色设计意图 = 原生深色矢量渐变 #131315→#29292B
// （近黑灰阶、非蓝、非常色）：6 列行网格逐点与停点
// 表独立插值对账（±3/通道），采样点全避 logo/标语
// 占位带；另断言上下行亮度差 ≥10——平色垫层（深色
// 恒定 #141416）冒充画布时两条同红。浅色蓝断言不适用于深色
// （深色无蓝为规格本身，见 fix_web_splash_dark.md）。
{
  const vw = 393, vh = 852;
  const { ctx, page } = await openSplash({ viewport: { width: vw, height: vh }, stubDelay: 60000, colorScheme: 'dark' });
  await page.waitForTimeout(300);
  const img = await shot(page, 's11-dark-grid');
  let maxD = 0, worst = '';
  const rowLum = {};
  for (const fy of [0.02, 0.1, 0.25, 0.6, 0.75, 0.9]) {
    for (const fx of [0.05, 0.5, 0.95]) {
      const x = Math.round(vw * fx), y = Math.round(vh * fy);
      const exp = cssGradAt(VEC.dark.background, x, y, vw, vh), got = img.px(x, y);
      const d = Math.max(Math.abs(got[0] - exp[0]), Math.abs(got[1] - exp[1]), Math.abs(got[2] - exp[2]));
      if (d > maxD) { maxD = d; worst = `(${fx},${fy}) 期望 ${exp} 实测 ${got}`; }
      if (fx === 0.5) rowLum[fy] = got[0];
    }
  }
  ok('S11 深色背景全网格 = 原生深色渐变插值（±3/通道）', maxD <= 3, `最大偏差 ${maxD} @ ${worst}`);
  ok('S11 深色背景非平色（上下行差 ≥10）', rowLum[0.02] - rowLum[0.9] >= 10, `顶行 ${rowLum[0.02]} 底行 ${rowLum[0.9]}`);
  await ctx.close();
}

// ── S12 根背景收敛（fix_web_root_converge）────────
// 衔接值独立复算：浮点插值（不经 gradAt 的取整口径）
// 沿画布横边 2001 点采样、逐通道 midrange，与生成器
// gen_splash_svg.py 的 edge_join 同定义。
function gradAtF(grad, x, y) {
  const [x1, y1] = grad.start, [x2, y2] = grad.end;
  const dx = x2 - x1, dy = y2 - y1;
  let t = ((x - x1) * dx + (y - y1) * dy) / (dx * dx + dy * dy);
  t = Math.max(0, Math.min(1, t));
  const st = grad.stops;
  for (let i = 1; i < st.length; i++) {
    if (t <= st[i].offset || i === st.length - 1) {
      const a = st[i - 1], b = st[i], u = (t - a.offset) / Math.max(1e-9, b.offset - a.offset);
      const ca = hex(a.color), cb = hex(b.color);
      return ca.map((v, k) => v + (cb[k] - v) * Math.max(0, Math.min(1, u)));
    }
  }
  return hex(st[st.length - 1].color);
}
const edgeJoinF = (grad, y) => {
  const lo = [1e9, 1e9, 1e9], hi = [-1e9, -1e9, -1e9];
  for (let i = 0; i <= 2000; i++) {
    const c = gradAtF(grad, (1179 * i) / 2000, y);
    for (let k = 0; k < 3; k++) { lo[k] = Math.min(lo[k], c[k]); hi[k] = Math.max(hi[k], c[k]); }
  }
  return [0, 1, 2].map((k) => Math.floor((lo[k] + hi[k]) / 2 + 0.5));
};
const JOIN = {
  light: { top: edgeJoinF(VEC.light.background, 0), bottom: edgeJoinF(VEC.light.background, 2556) },
  dark: { top: edgeJoinF(VEC.dark.background, 0), bottom: edgeJoinF(VEC.dark.background, 2556) },
};
const toHex = (c) => '#' + c.map((v) => v.toString(16).padStart(2, '0')).join('').toUpperCase();
const rgbOf = (c) => `rgb(${c[0]}, ${c[1]}, ${c[2]})`;
const ROOTVAL = { light: { rgb: 'rgb(218, 227, 240)', hex: '#DAE3F0' }, dark: { rgb: 'rgb(0, 0, 0)', hex: '#000000' } };
const chromeState = (page) => page.evaluate(() => {
  const meta = (m) => { const el = document.querySelector(`meta[name="theme-color"][media*="${m}"]`); return el ? el.getAttribute('content') : null; };
  return {
    themeLight: meta('light'), themeDark: meta('dark'),
    html: getComputedStyle(document.documentElement).backgroundColor,
    bgImage: getComputedStyle(document.documentElement).backgroundImage,
    attr: document.documentElement.getAttribute('data-mn-chrome'),
    body: getComputedStyle(document.body).backgroundColor,
    splash: (() => { const el = document.getElementById('mn-splash'); return el ? getComputedStyle(el).backgroundColor : null; })(),
    edges: document.querySelectorAll('.mn-splash-edge').length,
  };
});
// S12a 两模值对账（meta 双值与模式无关；根背景 =
// 渐变 image + 上边缘衔接值底色、body 无背景、未交接）
for (const scheme of ['light', 'dark']) {
  const { ctx, page } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: 60000, colorScheme: scheme });
  await page.waitForTimeout(250);
  const v = await chromeState(page);
  ok(`S12a ${scheme}：theme-color 双值 = 生成器上边缘衔接值`, v.themeLight === toHex(JOIN.light.top) && v.themeDark === toHex(JOIN.dark.top), `实读 ${v.themeLight}/${v.themeDark} 期望 ${toHex(JOIN.light.top)}/${toHex(JOIN.dark.top)}`);
  ok(`S12a ${scheme}：html 计算底 = 上边缘衔接值且根渐变 image 在位、未交接`, v.html === rgbOf(JOIN[scheme].top) && v.bgImage.includes('linear-gradient') && v.attr === null, `实读 底=${v.html} image=${(v.bgImage || '').slice(0, 40)} attr=${v.attr} 期望 底=${rgbOf(JOIN[scheme].top)}`);
  ok(`S12a ${scheme}：body 无背景（根背景单画者）且 #mn-splash 计算底 = 透明（内容层不自带背景）`, v.body === 'rgba(0, 0, 0, 0)' && v.splash === 'rgba(0, 0, 0, 0)', `实读 body=${v.body} splash=${v.splash}`);
  ok(`S12a ${scheme}：边缘条零在场（整套退役）`, v.edges === 0, `实读 条数=${v.edges}`);
  // S12b 边行双判：① 缝步进——截图顶/底行（根渐变场
  // 首/末行）逐点与衔接值比，阈值 = 边缘 minimax 残
  // 差 + 渲染舍入余量（平色 tint 若取衔接值、与场之
  // 间的台阶上限即此）；② 场真值——逐点与 cssGradAt
  // 场期望比 ±3（边行呈渐变本身、非平色）。
  const img = await shot(page, 's12-' + scheme);
  const seam = (y, token) => {
    let mx = 0, sum = 0, n = 0;
    for (let x = 0; x < img.w; x += 3) { const p = img.px(x, y); const d = Math.max(Math.abs(p[0] - token[0]), Math.abs(p[1] - token[1]), Math.abs(p[2] - token[2])); mx = Math.max(mx, d); sum += d; n++; }
    return { mx, mean: sum / n };
  };
  const st = seam(0, JOIN[scheme].top), sb = seam(img.h - 1, JOIN[scheme].bottom);
  ok(`S12b ${scheme}：顶行（渐变场首行）与上边缘衔接值缝步进 ≤7（均值 ≤3.5）`, st.mx <= 7 && st.mean <= 3.5, `max=${st.mx} mean=${st.mean.toFixed(2)}`);
  ok(`S12b ${scheme}：底行（渐变场末行）与下边缘衔接值缝步进 ≤6（均值 ≤3）`, sb.mx <= 6 && sb.mean <= 3, `max=${sb.mx} mean=${sb.mean.toFixed(2)}`);
  const fieldDev = (y) => { let mx = 0; for (let x = 0; x < img.w; x += 3) { const p = img.px(x, y); const ev = cssGradAt(VEC[scheme].background, x, y, img.w, img.h); mx = Math.max(mx, Math.abs(p[0] - ev[0]), Math.abs(p[1] - ev[1]), Math.abs(p[2] - ev[2])); } return mx; };
  ok(`S12b ${scheme}：顶/底行 = 渐变场本身（逐点场期望 ±3）`, fieldDev(0) <= 3 && fieldDev(img.h - 1) <= 3, `顶偏差 ${fieldDev(0)} 底偏差 ${fieldDev(img.h - 1)}`);
  await ctx.close();
}
// S12c 视口变化重收敛：竖屏（画布锚、无前景变换）→
// 横屏（封顶式、前景变换在场、logo 锚 50%/35%），画
// 布恒覆盖视口——resize/visualViewport resize 的消费
// 面实测（两监听在 headless 同源触发、注册面由 §51
// 静态锁分守）。
{
  const { ctx, page } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: 60000 });
  await page.waitForTimeout(250);
  const probe = () => page.evaluate(() => {
    const a = document.querySelector('.mn-splash-art').getBoundingClientRect();
    const logo = document.getElementById('mn-splash-fg-logo');
    const lr = logo.getBoundingClientRect();
    return { ax: a.x, ay: a.y, ar: a.right, ab: a.bottom, iw: window.innerWidth, ih: window.innerHeight, hasTf: logo.hasAttribute('transform'), lcx: lr.x + lr.width / 2, lcy: lr.y + lr.height / 2 };
  });
  const p0 = await probe();
  ok('S12c 竖屏基线：画布覆盖视口 + 前景无变换（画布锚）', p0.ax <= 0.5 && p0.ay <= 0.5 && p0.ar >= p0.iw - 0.5 && p0.ab >= p0.ih - 0.5 && !p0.hasTf, JSON.stringify(p0));
  await page.setViewportSize({ width: 852, height: 393 });
  await page.waitForTimeout(250);
  const p1 = await probe();
  ok('S12c 横屏重收敛：画布覆盖视口 + 前景变换在场', p1.ax <= 0.5 && p1.ay <= 0.5 && p1.ar >= p1.iw - 0.5 && p1.ab >= p1.ih - 0.5 && p1.hasTf, JSON.stringify(p1));
  ok('S12c 横屏重收敛：logo 锚点 = 视口 50%/35%（±1.5%）', Math.abs(p1.lcx / p1.iw - 0.5) <= 0.015 && Math.abs(p1.lcy / p1.ih - 0.35) <= 0.015, `实测 (${(p1.lcx / p1.iw).toFixed(3)},${(p1.lcy / p1.ih).toFixed(3)})`);
  await page.setViewportSize({ width: 393, height: 852 });
  await page.waitForTimeout(250);
  const p2 = await probe();
  ok('S12c 回竖屏：前景变换撤除（画布锚复归）', !p2.hasTf && p2.ar >= p2.iw - 0.5 && p2.ab >= p2.ih - 0.5, JSON.stringify(p2));
  await ctx.close();
}
// S12d 退出后根面三件收敛（两模）+ S12e 退出后配色
// 翻转经 change 监听重派（浅→深→浅往返）
for (const scheme of ['light', 'dark']) {
  const { ctx, page } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: 300, colorScheme: scheme });
  ok(`S12d ${scheme}：开屏退出`, await waitGone(page, 5000));
  const v = await chromeState(page);
  const root = ROOTVAL[scheme];
  const activeTheme = scheme === 'light' ? v.themeLight : v.themeDark;
  ok(`S12d ${scheme}：退出后 html/body/theme-color 三面 = 根值`, v.html === root.rgb && v.body === root.rgb && activeTheme === root.hex, `实读 ${v.html}/${v.body}/${activeTheme} 期望 ${root.rgb}/${root.hex}`);
  ok(`S12d ${scheme}：退出后根渐变已撤（image=none、app 状态在位）且无边缘条残留`, v.bgImage === 'none' && v.attr === 'app' && v.edges === 0, `实读 image=${v.bgImage} attr=${v.attr} 条数=${v.edges}`);
  await ctx.close();
}
{
  const { ctx, page } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: 300, colorScheme: 'light' });
  ok('S12e 开屏退出（浅色）', await waitGone(page, 5000));
  await page.emulateMedia({ colorScheme: 'dark' });
  await page.waitForTimeout(200);
  const vd = await chromeState(page);
  ok('S12e 翻深：html/body/深 meta 重收敛 = 深根值', vd.html === 'rgb(0, 0, 0)' && vd.body === 'rgb(0, 0, 0)' && vd.themeDark === '#000000' && vd.themeLight === '#DAE3F0', JSON.stringify(vd));
  await page.emulateMedia({ colorScheme: 'light' });
  await page.waitForTimeout(200);
  const vl = await chromeState(page);
  ok('S12e 回浅：html/body/浅 meta 复归 = 浅根值', vl.html === 'rgb(218, 227, 240)' && vl.body === 'rgb(218, 227, 240)' && vl.themeLight === '#DAE3F0' && vl.themeDark === '#000000', JSON.stringify(vl));
  await ctx.close();
}
// S12f 铬面交接 claim 路径：claimStub 按真实应用建
// 模（首帧写根底并同拍 claim）——开屏在位期交接即应
// 已完成（收敛拍 = 应用根色落地拍、非退出末拍）：
// 当前模 theme 已 = 根值、html/body = 根值、根渐变
// 已同拍撤下（attr=app、image=none）、边缘条零在
// 场；退出后同值保持。旧形态（外壳退出末拍才写
// theme/根面、或 claim 不撤渐变）在在位期断言必红
// （负对照成立面）。
for (const scheme of ['light', 'dark']) {
  const { ctx, page } = await openSplash({ viewport: { width: 393, height: 852 }, stubDelay: 300, colorScheme: scheme, claimStub: true });
  await page.waitForTimeout(200);
  const root = ROOTVAL[scheme];
  const v = await chromeState(page);
  const activeTheme = scheme === 'light' ? v.themeLight : v.themeDark;
  const st = await splashState(page);
  ok(`S12f ${scheme}：在位期开屏在场且 claim 已同拍收敛 theme/html/body = 根值`, st.present && activeTheme === root.hex && v.html === root.rgb && v.body === root.rgb, `实读 theme=${activeTheme} html=${v.html} body=${v.body} 期望 ${root.hex}/${root.rgb}`);
  ok(`S12f ${scheme}：在位期根渐变已同拍交接（attr=app、image=none）且边缘条零在场`, v.attr === 'app' && v.bgImage === 'none' && v.edges === 0, `实读 attr=${v.attr} image=${v.bgImage} 条数=${v.edges}`);
  ok(`S12f ${scheme}：开屏退出`, await waitGone(page, 5000));
  const w = await chromeState(page);
  const activeTheme2 = scheme === 'light' ? w.themeLight : w.themeDark;
  ok(`S12f ${scheme}：退出后四面 = 根值、交接态保持、无边缘条残留`, activeTheme2 === root.hex && w.html === root.rgb && w.body === root.rgb && w.attr === 'app' && w.bgImage === 'none' && w.edges === 0, `实读 theme=${activeTheme2} html=${w.html} body=${w.body} attr=${w.attr} 条数=${w.edges}`);
  await ctx.close();
}

await browser.close();
server.close();
console.log(fails === 0 ? 'ALL PASS' : `${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);

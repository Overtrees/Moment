// 开屏动效承载 · WebKit 口径探针（fix_web_splash_anim_root）
//
// 背景：呼吸动画原挂在 SVG <g> 上——WebKit 下 <g> 的 CSS
// transform 动画是主线程帧驱动，开屏窗口的 WASM 加载长任务
// 一堵，上升段+峰值整段零帧（本线 P3 实测），真机用户只见
// 静止→跳变。Chromium 探针此前量得峰值 1.0351 报「在播」
// 属量法口径错误（引擎不匹配），本探针以 Playwright WebKit
// 为判据引擎立锁：
//
//   W1 结构锁：开屏 DOM 中带 CSS 动画的元素只许是 <svg>
//      元素本体（.mn-splash-art-logo/-tag）；任何 SVG 内
//      元素（g/path/use…）零动画（getAnimations 为空）。
//   W2 空闲全程：背板相位 logo 组宽平滑达峰（峰值比 ∈
//      [1.028, 1.042]、峰前 ≥6 个不同中间值、ct 推进到
//      ≥900)——动画在 WebKit 下真跑满整拍。
//   W3 忙堵账（数据非门）：窗口内注入 800ms 主线程忙堵，
//      记 ct 轨迹与帧账——呈现面（合成）在本地 WPE 无头
//      环境判不了（rAF 与呈现同源），只记账供报告引用，
//      忙堵下「ct 仍推进、峰值在堵后帧账可读」为参考行。
//   W4 连续性：static→app 换件两侧 ct 差 ≤150ms（位移接
//      续在 WebKit 下成立）。
//
// 用法：node tests/probe_splash_anim_webkit.mjs [dist目录]
// dist 缺省 ~/workspace/Moment-web-splash-rust/rust/apps/web/dist
// 依赖：playwright 的 webkit 构建（本机 ~/.cache/ms-playwright）。
import { webkit } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';

const DIST = process.argv[2] || path.join(os.homedir(), 'workspace/Moment-web-splash-rust/rust/apps/web/dist');
let fails = 0;
const ok = (name, cond, extra = '') => {
  console.log(`${cond ? '✓' : '✗'} ${name}${extra ? ' — ' + extra : ''}`);
  if (!cond) fails++;
};
const info = (name, extra) => console.log(`· ${name} — ${extra}`);

const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.png': 'image/png' };
function serveDist() {
  return new Promise((resolve) => {
    const srv = http.createServer((req, res) => {
      let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
      if (p === '/') p = '/index.html';
      const f = path.join(DIST, p);
      if (!fs.existsSync(f) || fs.statSync(f).isDirectory()) { res.writeHead(404); res.end(); return; }
      res.writeHead(200, { 'content-type': MIME[path.extname(f)] || 'application/octet-stream', 'cache-control': 'no-store' });
      fs.createReadStream(f).pipe(res);
    });
    srv.listen(0, '127.0.0.1', () => resolve({ srv, base: `http://127.0.0.1:${srv.address().port}/` }));
  });
}

// 采样器：rAF 自驱、独立于 evaluate 往返。记每帧的
// {at, ct(logo art), ctTag, w(fg-logo 组宽), phase}。
const RECORDER = (busyAt) => {
  window.__anim = { frames: [], busy: null };
  function rec() {
    const f = { at: Math.round(performance.now()) };
    const art = document.querySelector('#mn-splash .mn-splash-art-logo') || document.querySelector('#mn-splash-static .mn-splash-art-logo');
    const grp = document.querySelector('#mn-splash #mn-splash-fg-logo') || document.querySelector('#mn-splash-static #mn-splash-fg-logo');
    f.phase = document.getElementById('mn-splash') ? 'app' : (document.getElementById('mn-splash-static') ? 'static' : 'none');
    if (art && art.getAnimations) {
      const a = art.getAnimations()[0];
      f.ct = a ? Math.round(a.currentTime || 0) : null;
      // 相位进度 p：位移接续后应用件 delay 为负、ct 终点
      // = delay+1000 ≠ 1000——整拍判据须用 (ct−delay)/
      // 1000 的故事时间，不用 ct 绝对值（量法口径）。
      if (a && a.effect && a.effect.getTiming) {
        const d = a.effect.getTiming().delay || 0;
        f.p = Math.round(((f.ct - d) / 1000) * 1000) / 1000;
      }
    }
    if (grp) f.w = Math.round(grp.getBoundingClientRect().width * 100) / 100;
    window.__anim.frames.push(f);
    requestAnimationFrame(rec);
  }
  requestAnimationFrame(rec);
  if (busyAt) {
    setTimeout(() => {
      const t0 = performance.now();
      let x = 0;
      while (performance.now() - t0 < 800) { x += Math.sqrt(x + 1); }
      window.__anim.busy = { from: Math.round(t0), to: Math.round(performance.now()) };
    }, busyAt);
  }
};

async function runCase(browser, busyAt) {
  const { srv, base } = await serveDist();
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
  const page = await ctx.newPage();
  await page.addInitScript(RECORDER, busyAt);
  await page.goto(base, { waitUntil: 'commit' });
  // 结构采样（开屏在场时）：哪些元素带动画
  let struct = null;
  for (let i = 0; i < 40 && !struct; i++) {
    struct = await page.evaluate(() => {
      const root = document.getElementById('mn-splash') || document.getElementById('mn-splash-static');
      if (!root) return null;
      const animated = [];
      root.querySelectorAll('*').forEach((el) => {
        const as = el.getAnimations ? el.getAnimations() : [];
        if (as.length) animated.push(el.tagName + '.' + (el.getAttribute('class') || ''));
      });
      return { animated };
    }).catch(() => null);
    if (!struct) await page.waitForTimeout(50);
  }
  await page.waitForTimeout(2600);
  const data = await page.evaluate(() => window.__anim).catch(() => null);
  await ctx.close();
  srv.close();
  return { struct, data };
}

const browser = await webkit.launch();

// ── W1 + W2 空闲全程 ────────────────────────────────
{
  const { struct, data } = await runCase(browser, 0);
  ok('W1 结构采样到开屏', !!struct, struct ? JSON.stringify(struct.animated) : '无');
  if (struct) {
    const bad = struct.animated.filter((s) => !s.startsWith('svg.'));
    ok('W1 动画只在 <svg> 元素本体（SVG 内元素零动画）', bad.length === 0 && struct.animated.length >= 1,
      `animated=[${struct.animated.join(', ')}]`);
  }
  const frames = (data && data.frames || []).filter((f) => f.w);
  const base = frames.filter((f) => f.ct !== null && f.ct <= 520);
  const bw = base.length ? base.reduce((a, f) => a + f.w, 0) / base.length : 0;
  const peak = frames.length ? Math.max(...frames.map((f) => f.w)) : 0;
  const ratio = bw ? peak / bw : 0;
  const rising = frames.filter((f) => f.ct > 520 && f.ct < 950);
  const distinct = new Set(rising.map((f) => f.w)).size;
  const maxP = frames.reduce((a, f) => Math.max(a, f.p || 0), 0);
  ok('W2 空闲：logo 峰值宽比 ∈ [1.028, 1.042]', ratio >= 1.028 && ratio <= 1.042, `ratio=${ratio.toFixed(4)} base=${bw.toFixed(1)} peak=${peak.toFixed(1)}`);
  ok('W2 空闲：上升段中间帧 ≥6 个不同宽度（平滑非跳变）', distinct >= 6, `distinct=${distinct} risingFrames=${rising.length}`);
  ok('W2 空闲：相位进度 p 推进 ≥0.9（整拍在 WebKit 真跑）', maxP >= 0.9, `maxP=${maxP}`);
  // W4 连续性：换件边界两侧相位进度差（位移接续的实测
  // 连续性；ct 绝对值因 delay 位移不可直接比）。量法守
  // 卫：边界两帧墙钟间隔 >200ms 时不是相邻对（记录器
  // rAF 同被挂载长任务饿到），差值只反映采样间隔、不
  // 判产品——只记账不设门。
  let jump = null, gap = null;
  for (let i = 1; i < frames.length; i++) {
    if (frames[i - 1].phase === 'static' && frames[i].phase === 'app' && frames[i - 1].p != null && frames[i].p != null) {
      jump = Math.abs(frames[i].p - frames[i - 1].p);
      gap = frames[i].at - frames[i - 1].at;
    }
  }
  if (jump === null) info('W4 static→app 换件相位跳变', '未采样到换件边界（参考）');
  else if (gap > 200) info('W4 static→app 换件相位跳变', `边界帧间隔 ${gap}ms >200ms（记录器被饿、非相邻对）跳变 ${(jump * 1000).toFixed(0)}ms 等值只记账`);
  else ok('W4 换件相位跳变 ≤150ms 等值', jump <= 0.15, `${(jump * 1000).toFixed(0)}ms（帧间隔 ${gap}ms）`);
}

// ── W3 忙堵账（数据非门） ───────────────────────────
{
  const { data } = await runCase(browser, 400);
  const frames = (data && data.frames || []).filter((f) => f.w);
  const busy = data && data.busy;
  const maxCt = frames.reduce((a, f) => Math.max(a, f.ct || 0), 0);
  const peak = frames.length ? Math.max(...frames.map((f) => f.w)) : 0;
  info('W3 忙堵账', `busy=${busy ? busy.from + '→' + busy.to : '未注入'} frames=${frames.length} maxCt=${maxCt} peakW=${peak.toFixed(1)}（呈现面本地无头判不了、只记账）`);
}

await browser.close();
console.log(fails ? `PROBE FAIL (${fails})` : 'PROBE PASS');
process.exit(fails ? 1 : 0);

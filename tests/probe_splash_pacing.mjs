// 开屏节奏量测探针（opt_web_splash_pacing，2026-12-02）：
// 真 dist 冷启全程分段量真值 + 呼吸动效采样。只量测、
// 不设门（判读归报告）：
//  段：①背板首帧（FCP + #mn-splash-static 首现帧）
//      ②WASM 资源（resource timing：fetchStart→
//        responseEnd）+ 挂载（Diag show / #mn-splash 首现）
//      ③数据就绪（Diag data）④驻留门（Diag timeline）
//      ⑤退出（Diag exit）⑥淡出（exit→end）⑦首页首帧
//        可见（.page-current opacity 1 且开屏已卸载/淡出毕）
//  动效采样：逐帧记 logo 组 bbox 宽 / 标语组 bbox y /
//    呼吸元素 getAnimations 状态（currentTime/playState），
//    给峰值宽比与标语纵移实测（与原生规格 1.035 /
//    -23.004 单位对账）。
// 用法：node tests/probe_splash_pacing.mjs（REAL_DIST 可
// 指归档 dist 做前后对照；RUNS 轮数，默认 2）。
import { chromium } from 'playwright-core';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const DIST = process.env.REAL_DIST || path.join(ROOT, 'rust/apps/web/dist');
const RUNS = parseInt(process.env.RUNS || '2', 10);
const exe = process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';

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
  window.__pace = { frames: [], fcp: null };
  try {
    new PerformanceObserver((list) => {
      for (const e of list.getEntries()) {
        if (e.name === 'first-contentful-paint') window.__pace.fcp = Math.round(e.startTime);
      }
    }).observe({ type: 'paint', buffered: true });
  } catch (e) { /* paint timing 不可用则以首现帧代 */ }
  function rec() {
    var f = { at: Math.round(performance.now()) };
    f.static = !!document.getElementById('mn-splash-static');
    var sp = document.getElementById('mn-splash');
    f.splash = !!sp;
    f.splashOp = sp ? parseFloat(getComputedStyle(sp).opacity) : null;
    // 承载改判（fix_web_splash_anim_root）：动画 ct 取
    // svg 元素本体（.mn-splash-art-logo)、几何取其内 fg
    // 组 rect（继承元素变换、与旧组上量法同对象同口径）。
    var artLogo = document.querySelector('#mn-splash .mn-splash-art-logo') || document.querySelector('#mn-splash-static .mn-splash-art-logo');
    if (artLogo) {
      var anims = artLogo.getAnimations ? artLogo.getAnimations() : [];
      f.anim = anims.length ? { ct: Math.round(anims[0].currentTime || 0), st: anims[0].playState } : null;
    }
    var logo = document.querySelector('#mn-splash #mn-splash-fg-logo') || document.querySelector('#mn-splash-static #mn-splash-fg-logo');
    if (logo) {
      var r = logo.getBoundingClientRect();
      f.logoW = Math.round(r.width * 100) / 100;
    }
    var tag = document.querySelector('#mn-splash #mn-splash-fg-tag') || document.querySelector('#mn-splash-static #mn-splash-fg-tag');
    if (tag) f.tagY = Math.round(tag.getBoundingClientRect().y * 100) / 100;
    var pc = document.querySelector('.page-current');
    f.homeOp = pc ? parseFloat(getComputedStyle(pc).opacity) : null;
    window.__pace.frames.push(f);
    requestAnimationFrame(rec);
  }
  requestAnimationFrame(rec);
};

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
for (let run = 1; run <= RUNS; run++) {
  const { server, base } = await serveDist();
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, colorScheme: 'light' });
  const page = await ctx.newPage();
  await page.addInitScript(RECORDER);
  await page.goto(base, { waitUntil: 'commit' });
  const end = Date.now() + 20000;
  let gone = false;
  while (Date.now() < end) {
    gone = await page.evaluate(() => !document.getElementById('mn-splash') && !document.getElementById('mn-splash-static'));
    if (gone) break;
    await page.waitForTimeout(60);
  }
  // Diag 落盘有批处理延迟：等 end 行出现再读全序。
  const diagEnd = Date.now() + 5000;
  while (Date.now() < diagEnd) {
    const hasEnd = await page.evaluate(() => { try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]').some((l) => l.includes('SPLASH phase end')); } catch (e) { return false; } });
    if (hasEnd) break;
    await page.waitForTimeout(150);
  }
  const data = await page.evaluate(() => ({
    pace: window.__pace,
    res: performance.getEntriesByType('resource').filter((r) => r.name.includes('_bg.wasm') || r.name.includes('moment-web')).map((r) => ({ name: r.name.split('/').pop(), start: Math.round(r.fetchStart), end: Math.round(r.responseEnd), dur: Math.round(r.duration), size: r.transferSize })),
    diag: (() => { try { return JSON.parse(localStorage.getItem('moment_diag_v1') || '[]'); } catch (e) { return []; } })(),
  }));
  const frames = data.pace.frames;
  const first = (pred) => { const f = frames.find(pred); return f ? f.at : null; };
  const tStatic = first((f) => f.static);
  const tMount = first((f) => f.splash);
  const tHome = first((f) => f.homeOp === 1 && !f.splash);
  const stages = {};
  for (const ln of data.diag) {
    const m = ln.match(/SPLASH phase (\w+) t=(\d+)/);
    if (m) stages[m[1]] = +m[2];
    const mp = ln.match(/SPLASH phase pace t=(\d+) anchor=(\d+) dwell=(\d+) purewait=(\d+) lag=(\d+)/);
    if (mp) stages.pace = { t: +mp[1], anchor: +mp[2], dwell: +mp[3], purewait: +mp[4], lag: +mp[5] };
    const ms = ln.match(/SPLASH phase show t=(\d+) theme=absent anchor=(-?\d+) elapsed=(-?\d+)/);
    if (ms) stages.showAnchor = { t: +ms[1], anchor: +ms[2], elapsed: +ms[3] };
  }
  // 动效采样汇总：logo 宽以背板/挂载初期值为基线
  const logoFrames = frames.filter((f) => f.logoW);
  const baseW = logoFrames.length ? logoFrames[0].logoW : null;
  const maxW = logoFrames.length ? Math.max(...logoFrames.map((f) => f.logoW)) : null;
  const tagFrames = frames.filter((f) => f.tagY != null);
  const tagBase = tagFrames.length ? tagFrames[0].tagY : null;
  const tagMin = tagFrames.length ? Math.min(...tagFrames.map((f) => f.tagY)) : null;
  const animFrames = frames.filter((f) => f.anim);
  console.log(`--- run ${run} (dist=${DIST})`);
  console.log(JSON.stringify({
    fcp: data.pace.fcp,
    tStaticFrame: tStatic,
    wasmRes: data.res,
    tMountFrame: tMount,
    diag: stages,
    tHomeFrame: tHome,
    anim: {
      samples: animFrames.length,
      ctFirst: animFrames.length ? animFrames[0].anim.ct : null,
      ctMax: animFrames.length ? Math.max(...animFrames.map((f) => f.anim.ct)) : null,
      logoBaseW: baseW,
      logoMaxW: maxW,
      logoPeakRatio: baseW && maxW ? Math.round((maxW / baseW) * 10000) / 10000 : null,
      tagBaseY: tagBase,
      tagMinY: tagMin,
      tagRisePx: tagBase != null && tagMin != null ? Math.round((tagBase - tagMin) * 100) / 100 : null,
    },
  }, null, 1));
  await ctx.close();
  server.close();
}
await browser.close();

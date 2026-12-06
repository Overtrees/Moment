// 专用探针：Web 外壳文案可读性量测 + 回归锁
// （audit_web_launch_readability，2026-12-01；对象面
// 2026-12-01 开屏复刻后收窄）：原对象中的恐龙启动层
// （.splash / .spinner / .countdown-text）已随开屏复
// 刻退役（新开屏 = 原生矢量复刻、无外壳文字面，其呈
// 现/时序/减动效由 probe_splash_replica 守），本探针
// 只余同面外壳文案：救援条 #mn-rescue-bar、救援面板
// #mn-rescue、更新条 #mn-swupd。量法双口径：
//  ① computed 口径——getComputedStyle 取前景色/字号/
//     字重/行高，背景按级联合成公式算 WCAG 相对亮度
//     对比度（报告表用）；
//  ② 像素口径——整页截图（DSF 3）经 canvas 解码，在
//     元素 border-box 内采样本：前景核 = 与 computed
//     前景色 RGB 距离 ≤48 的像素中值，背景 = 其余像
//     素最大色簇中值；对比度自采样值算（本探针断言
//     口径，玻璃/渐变/叠压的最坏点由真实合成像素兜底）。
// 基准：WCAG 2.1 AA——正文 ≥4.5:1、大字（≥24px 或
// ≥18.66px 粗体）≥3:1、状态指示图形 ≥3:1（§1.4.11）；
// 项目口径同向（tokens.css U4：浅色次级文字按 AA 加
// 深至 --text-secondary #68686d）。
// 被测页只取外壳（index.html 单文件伺服，moment-web
// .js 缺失 → 应用永不挂载、开屏覆盖层长驻 = 慢加载
// 长驻态本体；救援条由 12s 看门狗自然出条、面板走
// ?rescue=1 直达、更新条按生产脚本同构挂载）。
// 断言锁（落定态）：
//  L3 .mn-rescue-snap-title 像素对比度 ≥4.5（浅/深）；
//  L4 主文案健全：救援条正文 / 面板标题 / 面板说明 /
//     快照正文 / 更新条正文 ≥4.5（浅/深）。
// （L1/L2/L5 随恐龙启动层退役消解，登记于
// feat_web_splash_replica 报告；新开屏自有图形的对
// 比度量测在 probe_splash_replica S3。）
// Chromium 口径（box）；真机终判 = iPhone 冷启目检。
// 用法：node probe_launch_readability.mjs [base]
import { chromium } from 'playwright-core';
const base = process.argv[2] || 'http://localhost:8137/';
const exe = process.env.CHROME_EXE || process.env.HOME + '/.cache/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-linux64/chrome-headless-shell';
const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const L = (...a) => console.log(...a);
let fails = 0;
const ok = (name, cond, extra = '') => { L(cond ? '✓' : '✗ FAIL', name, extra); if (!cond) fails++; };
const info = (name, extra = '') => L('·', name, extra);

function lum([r, g, b]) {
  const f = (c) => { c /= 255; return c <= 0.03928 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4); };
  return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
}
function contrast(a, b) {
  const x = lum(a), y = lum(b);
  return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
}
const fmt = (rgb) => rgb ? `rgb(${rgb.join(',')})` : 'n/a';

// 元素普查 + 采样：rect/computed 在页内取，截图随后
// 立即拍（动画位移 ≤ 数 px，颜色采样不敏感）。
async function census(page, sel, fgProp, fgSel) {
  return page.evaluate(([sel, fgProp, fgSel]) => {
    const el = document.querySelector(sel);
    if (!el) return null;
    const cs = getComputedStyle(el);
    const r = el.getBoundingClientRect();
    let fg;
    if (fgProp === 'stroke') {
      const fel = fgSel ? document.querySelector(fgSel) : el;
      const fcs = fel ? getComputedStyle(fel) : cs;
      fg = fcs.stroke;
      if (!/\d/.test(fg || '') && fel) fg = fel.getAttribute('stroke') || fg;
    } else {
      fg = cs.color;
    }
    return {
      rect: { x: r.x, y: r.y, w: r.width, h: r.height },
      fg, fontSize: cs.fontSize, fontWeight: cs.fontWeight,
      lineHeight: cs.lineHeight, letterSpacing: cs.letterSpacing,
    };
  }, [sel, fgProp, fgSel]);
}
async function sample(page, c) {
  const shot = await page.screenshot({ type: 'png' });
  return page.evaluate(async ([b64, rect, fgCss]) => {
    const img = await new Promise((res, rej) => {
      const i = new Image();
      i.onload = () => res(i); i.onerror = rej;
      i.src = 'data:image/png;base64,' + b64;
    });
    const cv = document.createElement('canvas');
    cv.width = img.width; cv.height = img.height;
    const g = cv.getContext('2d', { willReadFrequently: true });
    g.drawImage(img, 0, 0);
    const data = g.getImageData(0, 0, img.width, img.height).data;
    const dsf = img.width / innerWidth;
    const x0 = Math.max(0, Math.floor(rect.x * dsf)), x1 = Math.min(img.width - 1, Math.ceil((rect.x + rect.w) * dsf));
    const y0 = Math.max(0, Math.floor(rect.y * dsf)), y1 = Math.min(img.height - 1, Math.ceil((rect.y + rect.h) * dsf));
    const m = /(\d+)[, ]+(\d+)[, ]+(\d+)/.exec(fgCss || '');
    if (!m) return { fg: null, bg: null, fgN: 0, bgN: 0, err: 'fg-unparsable:' + fgCss };
    const FG = [ +m[1], +m[2], +m[3] ];
    const dist = (r, gg, b, t) => Math.abs(r - t[0]) + Math.abs(gg - t[1]) + Math.abs(b - t[2]);
    const fgPx = [], buckets = new Map();
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) {
        const i = (y * img.width + x) * 4;
        const px = [data[i], data[i + 1], data[i + 2]];
        if (dist(px[0], px[1], px[2], FG) <= 72) { fgPx.push(px); continue; }
        const key = `${px[0] >> 4},${px[1] >> 4},${px[2] >> 4}`;
        if (!buckets.has(key)) buckets.set(key, []);
        buckets.get(key).push(px);
      }
    }
    const median = (arr) => {
      if (!arr.length) return null;
      const out = [];
      for (let ch = 0; ch < 3; ch++) {
        const s = arr.map((p) => p[ch]).sort((a, b) => a - b);
        out.push(s[Math.floor(s.length / 2)]);
      }
      return out;
    };
    let bgArr = [];
    for (const arr of buckets.values()) if (arr.length > bgArr.length) bgArr = arr;
    return { fg: median(fgPx), bg: median(bgArr), fgN: fgPx.length, bgN: bgArr.length };
  }, [shot.toString('base64'), c.rect, c.fg]);
}
async function measure(page, label, sel, fgProp = 'color', fgSel = null) {
  const c = await census(page, sel, fgProp, fgSel);
  if (!c) { info(label, '元素缺失'); return null; }
  const s = await sample(page, c);
  const cr = (s.fg && s.bg) ? contrast(s.fg, s.bg) : NaN;
  info(label, `fg=${fmt(s.fg)} bg=${fmt(s.bg)} 采样对比度=${isFinite(cr) ? cr.toFixed(2) : 'n/a'}:1 字号=${c.fontSize} 字重=${c.fontWeight} 行高=${c.lineHeight} (fgPx=${s.fgN} bgPx=${s.bgN})`);
  return { c, s, cr };
}

async function runScheme(scheme) {
  L(`\n═══ ${scheme === 'light' ? '浅色' : '深色'} ═══`);
  const ctx = await browser.newContext({
    viewport: { width: 393, height: 852 }, deviceScaleFactor: 3,
    hasTouch: true, isMobile: true, colorScheme: scheme,
    userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
  });
  const page = await ctx.newPage();
  page.on('pageerror', (e) => info('PAGE_ERROR（外壳预期内：模块缺失）', String(e).slice(0, 80)));
  // 外壳长驻前提自持（2026-12-06 双态合流批改判）：原设计
  // 靠伺服面只给 index.html 使应用永不挂载；run_all 统一传
  // 全量 dist 时应用正常启动、看门狗永不出条（25s 超时实
  // 证）。改探针内阻断应用 JS，同前提不依赖伺服形态。
  await page.route('**/moment-web*.js', (route) => route.abort());
  await page.goto(base, { waitUntil: 'load' });
  // 应用 JS 已阻断：开屏为外壳静态件 #mn-splash-static
  // （#mn-splash 是应用挂载后的 Dioxus 开屏页，不会出现）。
  await page.waitForSelector('#mn-splash-static', { timeout: 10000 });
  await page.waitForTimeout(500);

  // ── 更新条（生产同构挂载）──
  await page.evaluate(() => {
    const bar = document.createElement('div');
    bar.id = 'mn-swupd';
    bar.setAttribute('role', 'status');
    bar.innerHTML = '<span class="mn-swupd-text">新版本可用</span><button class="mn-swupd-btn">点击更新</button><button class="mn-swupd-close">×</button>';
    document.body.appendChild(bar);
    for (const a of bar.getAnimations()) a.finish();
  });
  await page.waitForTimeout(300);
  const swT = await measure(page, '更新条正文', '#mn-swupd .mn-swupd-text');
  const swB = await measure(page, '更新条按钮（只记）', '#mn-swupd .mn-swupd-btn');
  const swC = await measure(page, '更新条关闭×（只记）', '#mn-swupd .mn-swupd-close');
  ok(`L4 [${scheme}] 更新条正文 ≥4.5`, !!swT && swT.cr >= 4.5, swT ? `${swT.cr.toFixed(2)}:1` : '缺失');
  await page.evaluate(() => document.getElementById('mn-swupd')?.remove());

  // ── 救援条（看门狗 12s 自然出条 = 慢加载长驻态）──
  await page.waitForSelector('#mn-rescue-bar', { timeout: 25000 });
  await page.waitForTimeout(400);
  await page.evaluate(() => {
    const bar = document.getElementById('mn-rescue-bar');
    if (bar) for (const a of bar.getAnimations()) a.finish();
  });
  const rbT = await measure(page, '救援条正文', '#mn-rescue-bar .mn-rescue-bar-text');
  const rbB = await measure(page, '救援条按钮（只记）', '#mn-rescue-bar .mn-rescue-bar-btn');
  const rbC = await measure(page, '救援条关闭×（只记）', '#mn-rescue-bar .mn-rescue-bar-close');
  ok(`L4 [${scheme}] 救援条正文 ≥4.5`, !!rbT && rbT.cr >= 4.5, rbT ? `${rbT.cr.toFixed(2)}:1` : '缺失');

  // ── 救援面板（?rescue=1 直达）──
  const p2 = await ctx.newPage();
  await p2.route('**/moment-web*.js', (route) => route.abort());
  await p2.goto(base + '?rescue=1', { waitUntil: 'load' });
  await p2.waitForSelector('#mn-rescue .mn-rescue-card', { timeout: 10000 });
  await p2.waitForTimeout(450); // 进场 250ms 淡入落定后量测
  const pnT = await measure(p2, '面板标题', '#mn-rescue .mn-rescue-title');
  const pnB = await measure(p2, '面板说明', '#mn-rescue .mn-rescue-boundary');
  const pnS = await measure(p2, '面板快照标题', '#mn-rescue .mn-rescue-snap-title');
  const pnX = await measure(p2, '面板快照正文', '#mn-rescue .mn-rescue-snap');
  const pnR = await measure(p2, '面板修复钮（只记）', '#mn-rescue .mn-rescue-repair');
  const pnE = await measure(p2, '面板导出钮（只记）', '#mn-rescue .mn-rescue-export');
  const pnL = await measure(p2, '面板关闭钮（只记）', '#mn-rescue .mn-rescue-close');
  ok(`L3 [${scheme}] snap-title ≥4.5`, !!pnS && pnS.cr >= 4.5, pnS ? `${pnS.cr.toFixed(2)}:1` : '缺失');
  ok(`L4 [${scheme}] 面板标题 ≥4.5`, !!pnT && pnT.cr >= 4.5, pnT ? `${pnT.cr.toFixed(2)}:1` : '缺失');
  ok(`L4 [${scheme}] 面板说明 ≥4.5`, !!pnB && pnB.cr >= 4.5, pnB ? `${pnB.cr.toFixed(2)}:1` : '缺失');
  ok(`L4 [${scheme}] 快照正文 ≥4.5`, !!pnX && pnX.cr >= 4.5, pnX ? `${pnX.cr.toFixed(2)}:1` : '缺失');
  await p2.close();
  await ctx.close();
}

await runScheme('light');
await runScheme('dark');

await browser.close();
L(fails === 0 ? '\nALL PASS' : `\n${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);

// 专用探针：更多/斜杠/卡菜单面板图标深色对比度量测 + 回归锁
// （fix_more_panel_icon_contrast，2026-12-19）。
// 定因：面板图标令牌深色与浅色同值（accent #007aff /
// purple #af52de / danger #e0433a），深色玻璃面在亮内容
// 透出时合成底约 #404042，三色对比 2.5–2.6:1 低于图形
// 元素 3:1 下限；弱字形（chevron/空态图标）旧
// text-secondary×0.45 同面约 2.8:1。根治在令牌层
// （--editor-menu-icon-color/--panel-icon-purple/
// --panel-icon-danger/--panel-glyph-muted 深色提亮档，
// 与 iOS T.panelIcon* 同值同账）。
// 量法：真实类名 harness（menu-item/menu-icon/menu-chevron/
// export-badge/slash-row-icon/card-menu danger/bg-dot.sel），
// 面板底 = --glass-overlay-bg + backdrop-filter 真合成；
// 两背板景：黑根底（常态）与白卡背板（亮内容透出最坏界）。
// 断言锁行为：深色两景逐图标采样对比 ≥3.0（区间判据，
// 不锁精确色值）；负对照压回旧令牌值须跌破 3.0 且降幅
// ≥0.3（量法咬住）；浅色同账 ≥3.0 防提亮档误伤浅色。
// PANEL_SHOT_DIR 环境变量在位时落同景截图（修复后态；
// 负对照段落修复前态图供同景对照）。
// 用法：node probe_panel_icon_contrast.mjs
import { chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { readFileSync, mkdirSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const here = dirname(fileURLToPath(import.meta.url));
const stylesDir = join(here, '..', 'rust', 'apps', 'web', 'styles');
const css = ['tokens.css', 'base.css', 'editor.css', 'panels.css']
  .map((f) => readFileSync(join(stylesDir, f), 'utf8')).join('\n');
const shotDir = process.env.PANEL_SHOT_DIR || '';

const ICON = (stroke, id) => `<svg id="${id}" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="${stroke}" stroke-width="2.5" stroke-linecap="round"><path d="M4 12h16M12 4v16M6 6l12 12"/></svg>`;
const panel = (scene) => `
<div class="harness-panel" style="background:var(--glass-overlay-bg);backdrop-filter:var(--glass-overlay-filter);-webkit-backdrop-filter:var(--glass-overlay-filter);border:0.5px solid var(--glass-overlay-border);border-radius:22px;padding:7px;width:246px">
  <button class="menu-item"><span class="menu-icon">${ICON('var(--editor-menu-icon-color)', `i-undo-${scene}`)}</span><span class="menu-copy"><span class="menu-title">撤销</span><span class="menu-sub">撤销上一步</span></span></button>
  <button class="menu-item"><span class="menu-icon">${ICON('var(--panel-icon-purple)', `i-pal-${scene}`)}</span><span class="menu-copy"><span class="menu-title">背景</span><span class="menu-sub">背景颜色</span></span><span class="menu-chevron" id="i-chev-${scene}">›</span></button>
  <button class="menu-item danger"><span class="menu-icon">${ICON('var(--panel-icon-danger)', `i-del-${scene}`)}</span><span class="menu-copy"><span class="menu-title" id="i-deltitle-${scene}">删除块</span></span></button>
  <button class="menu-item dis"><span class="menu-icon">${ICON('var(--editor-menu-icon-color)', `i-dis-${scene}`)}</span><span class="menu-copy"><span class="menu-title">重做</span></span></button>
  <div class="export-choices"><button class="editor-export-choice"><span class="export-badge" id="i-badge-${scene}">MD</span><span class="export-label">Markdown</span><span class="export-chevron" id="i-exchev-${scene}">›</span></button></div>
  <button class="slash-row"><span class="slash-row-icon">${ICON('currentColor', `i-slash-${scene}`)}</span><span class="slash-row-copy"><span class="slash-row-title">标题</span><span class="slash-row-subtitle">大标题</span></span></button>
  <div class="slash-empty-state">${ICON('currentColor', `i-empty-${scene}`)}无匹配</div>
  <div style="display:flex;gap:12px;padding:8px"><span class="bg-dot sel" id="i-dot-${scene}" style="background:#d4e8d0"></span></div>
</div>`;

const HARNESS = `<!DOCTYPE html><html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>${css}</style>
<style> body{margin:0} .scene{padding:16px} </style>
</head><body>
<div class="scene" id="scene-black" style="background:#000">${panel('black')}</div>
<div class="scene" id="scene-white" style="background:#fff">${panel('white')}</div>
</body></html>`;

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;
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

// 图标采样：前景 = 令牌解析色（页内 getComputedStyle 读
// 自定义属性后以探针元素 color 归一为 rgb 串），底色 =
// 图标矩形内非前景像素主导桶中位（与 secondary AA 探针
// 同量法；opacity 稀释按 (1-opacity) 放宽前景距离阈值）。
async function measureIcon(page, label, sel, tokenVar) {
  const c = await page.evaluate(([sel, tokenVar]) => {
    const el = document.querySelector(sel);
    if (!el) return null;
    el.scrollIntoView({ block: 'center' });
    const probe = document.createElement('span');
    probe.style.color = `var(${tokenVar})`;
    document.body.appendChild(probe);
    const fg = getComputedStyle(probe).color;
    probe.remove();
    const cs = getComputedStyle(el);
    const r = el.getBoundingClientRect();
    // 祖先 opacity 连乘（.dis 禁用档 opacity 挂在行上、
    // 图标自身 opacity 恒 1，须沿链合成实效稀释量）。
    let op = 1, n = el;
    while (n && n !== document.body) { op *= parseFloat(getComputedStyle(n).opacity || '1'); n = n.parentElement; }
    return { rect: { x: r.x, y: r.y, w: r.width, h: r.height }, fg, opacity: String(op) };
  }, [sel, tokenVar]);
  if (!c) { info(label, '元素缺失'); return null; }
  const shot = await page.screenshot({ type: 'png' });
  // 稀释量 = 祖先 opacity 连乘 × 令牌色 alpha（弱字形
  // 令牌 alpha 在色内、元素 opacity 恒 1，两路同账）。
  const op = parseFloat(c.opacity || '1');
  const am = /rgba\([^)]*,\s*([\d.]+)\)/.exec(c.fg || '');
  const alpha = am ? parseFloat(am[1]) : 1;
  const eff = op * alpha;
  const s = await page.evaluate(async ([b64, rect, fgCss, eff]) => {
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
    if (!m) return { fg: null, bg: null, fgN: 0, bgN: 0 };
    const FG = [+m[1], +m[2], +m[3]];
    const dist = (r, gg, b, t) => Math.abs(r - t[0]) + Math.abs(gg - t[1]) + Math.abs(b - t[2]);
    const median = (arr) => {
      if (!arr.length) return null;
      const out = [];
      for (let ch = 0; ch < 3; ch++) {
        const s2 = arr.map((p) => p[ch]).sort((a, b) => a - b);
        out.push(s2[Math.floor(s2.length / 2)]);
      }
      return out;
    };
    // 两遍采样：首遍以全像素主导桶定底色，实效前景 =
    // 令牌色按稀释量 eff 向底色合成（宽阈值单遍会把
    // 底色误吞为前景，禁用档/弱字形面实证）；次遍以
    // 实效前景为靶（阈值 72）收前景像素。
    const buckets0 = new Map();
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) {
        const i = (y * img.width + x) * 4;
        const px = [data[i], data[i + 1], data[i + 2]];
        const key = `${px[0] >> 4},${px[1] >> 4},${px[2] >> 4}`;
        if (!buckets0.has(key)) buckets0.set(key, []);
        buckets0.get(key).push(px);
      }
    }
    let bgArr0 = [];
    for (const arr of buckets0.values()) if (arr.length > bgArr0.length) bgArr0 = arr;
    const bg0 = median(bgArr0) || [0, 0, 0];
    const FGE = FG.map((v, ch) => Math.round(v * eff + bg0[ch] * (1 - eff)));
    const fgPx = [], buckets = new Map();
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) {
        const i = (y * img.width + x) * 4;
        const px = [data[i], data[i + 1], data[i + 2]];
        if (dist(px[0], px[1], px[2], FGE) <= 72) { fgPx.push(px); continue; }
        const key = `${px[0] >> 4},${px[1] >> 4},${px[2] >> 4}`;
        if (!buckets.has(key)) buckets.set(key, []);
        buckets.get(key).push(px);
      }
    }
    let bgArr = [];
    for (const arr of buckets.values()) if (arr.length > bgArr.length) bgArr = arr;
    return { fg: median(fgPx), bg: median(bgArr), fgN: fgPx.length, bgN: bgArr.length };
  }, [shot.toString('base64'), c.rect, c.fg, eff]);
  const cr = (s.fg && s.bg) ? contrast(s.fg, s.bg) : NaN;
  info(label, `fg=${fmt(s.fg)} bg=${fmt(s.bg)} 对比度=${isFinite(cr) ? cr.toFixed(2) : 'n/a'}:1 token=${c.fg} (fgPx=${s.fgN} bgPx=${s.bgN})`);
  return { c, s, cr };
}

const TARGETS = [
  ['菜单图标 accent', 'i-undo', '--editor-menu-icon-color'],
  ['菜单图标 purple', 'i-pal', '--panel-icon-purple'],
  ['卡菜单删除图标 danger', 'i-del', '--panel-icon-danger'],
  ['删除标题 danger', 'i-deltitle', '--panel-icon-danger'],
  ['菜单 chevron 弱字形', 'i-chev', '--panel-glyph-muted'],
  ['导出徽章', 'i-badge', '--editor-menu-icon-color'],
  ['导出 chevron strong', 'i-exchev', '--color-placeholder-strong'],
  ['斜杠行图标', 'i-slash', '--editor-menu-icon-color'],
  ['斜杠空态图标 弱字形', 'i-empty', '--panel-glyph-muted'],
];

async function runScheme(scheme) {
  L(`\n═══ ${scheme === 'light' ? '浅色' : '深色'} ═══`);
  const ctx = await browser.newContext({
    viewport: { width: 393, height: 852 }, deviceScaleFactor: 3,
    hasTouch: true, isMobile: true, colorScheme: scheme,
    userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1',
  });
  const page = await ctx.newPage();
  await page.setContent(HARNESS, { waitUntil: 'load' });
  await page.waitForTimeout(400);

  const results = {};
  for (const scene of ['black', 'white']) {
    for (const [name, id, tok] of TARGETS) {
      const m = await measureIcon(page, `${name}（${scene === 'black' ? '黑根底' : '白背板最坏界'}）`, `#${id}-${scene}`, tok);
      results[`${id}-${scene}`] = m;
      // 浅色黑背板景只记不判：浅色玻璃压纯黑内容为既有
      // 形态（本批浅色值逐值不变），浅色典型背板（根底/
      // 白卡）由 white 景锁 ≥3.0；深色两景全判。
      if (scheme === 'light' && scene === 'black') {
        info(`[${scheme}/${scene}] ${name} 只记（浅色黑背板既有形态）`, m ? `${m.cr.toFixed(2)}:1` : '缺失');
      } else {
        ok(`[${scheme}/${scene}] ${name} ≥3.0`, !!m && m.cr >= 3.0, m ? `${m.cr.toFixed(2)}:1` : '缺失');
      }
    }
    // 禁用档只记分档关系：须弱于常态且仍可辨（≥1.5）
    const dis = await measureIcon(page, `禁用档图标（${scene}·只记分档）`, `#i-dis-${scene}`, '--editor-menu-icon-color');
    const en = results[`i-undo-${scene}`];
    ok(`[${scheme}/${scene}] 禁用档弱于常态且 ≥1.5（分档可辨）`,
      !!dis && !!en && dis.cr >= 1.5 && dis.cr < en.cr,
      dis && en ? `禁用=${dis.cr.toFixed(2)} 常态=${en.cr.toFixed(2)}` : '缺失');
  }

  if (shotDir) {
    mkdirSync(shotDir, { recursive: true });
    const shot = await page.screenshot({ type: 'png', fullPage: true });
    writeFileSync(join(shotDir, `web-${scheme}-after.png`), shot);
  }

  // 负对照（深色缺陷本体模式）：压回旧令牌值须跌破下限
  if (scheme === 'dark') {
    await page.evaluate(() => {
      const r = document.documentElement.style;
      r.setProperty('--editor-menu-icon-color', '#007aff');
      r.setProperty('--panel-icon-purple', '#af52de');
      r.setProperty('--panel-icon-danger', '#e0433a');
      r.setProperty('--panel-glyph-muted', 'rgba(152, 152, 157, 0.45)');
    });
    await page.waitForTimeout(250);
    if (shotDir) {
      const shot = await page.screenshot({ type: 'png', fullPage: true });
      writeFileSync(join(shotDir, 'web-dark-before.png'), shot);
    }
    for (const [name, id, tok] of TARGETS.slice(0, 5)) {
      const neg = await measureIcon(page, `负对照 ${name}（白背板）`, `#${id}-white`, tok);
      const orig = results[`${id}-white`];
      ok(`负对照 ${name}：压回旧值 <3.0 且降幅 ≥0.3（量法咬住）`,
        !!neg && !!orig && neg.cr < 3.0 && (orig.cr - neg.cr) >= 0.3,
        neg && orig ? `压回=${neg.cr.toFixed(2)}:1 原=${orig.cr.toFixed(2)}:1` : '缺失');
    }
    await page.evaluate(() => {
      const r = document.documentElement.style;
      for (const v of ['--editor-menu-icon-color', '--panel-icon-purple', '--panel-icon-danger', '--panel-glyph-muted']) r.removeProperty(v);
    });
    await page.waitForTimeout(250);
    const back = await measureIcon(page, '负对照清除后 菜单图标（白背板）', '#i-undo-white', '--editor-menu-icon-color');
    ok('负对照清除后回到 ≥3.0', !!back && back.cr >= 3.0, back ? `${back.cr.toFixed(2)}:1` : '缺失');
  }
  await ctx.close();
}

await runScheme('light');
await runScheme('dark');
await browser.close();
L(chk.fails === 0 ? '\nALL PASS' : `\n${chk.fails} FAILURES`);
process.exit(chk.fails === 0 ? 0 : 1);

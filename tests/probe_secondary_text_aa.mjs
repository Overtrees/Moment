// 专用探针：应用内次级文字 AA 对比度量测 + 回归锁
// （fix_web_secondary_text_aa，2026-12-01）。
// 缘起：U4 裁定注释记 --text-secondary #68686d 压根底
// 「实算 4.97:1」，系 2026-11-28 根底加深（#DAE3F0）
//  S5 负对照（浅色）：① :root 内联压回旧值
//  占位符色按用户裁定脱离 iOS 系统同值复刻、按 AA
//  P4 负对照（浅色）：:root 压回旧值 --color-
// 用法：node probe_secondary_text_aa.mjs
import { chromium } from 'playwright-core';
import { exe } from './lib/launch.mjs';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const here = dirname(fileURLToPath(import.meta.url));
const stylesDir = join(here, '..', 'rust', 'apps', 'web', 'styles');
const css = ['tokens.css', 'base.css', 'editor.css', 'panels.css']
  .map((f) => readFileSync(join(stylesDir, f), 'utf8')).join('\n');

const HARNESS = `<!DOCTYPE html><html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>${css}</style>
<style> .harness-sec { margin: 10px 12px; } </style>
</head><body>
<div class="harness-sec diag-note" id="h-diag-note">诊断说明次级文字采样行</div>
<div class="harness-sec settings-footer" id="h-footer">设置页脚次级文字采样行</div>
<div class="harness-sec editor-body"><div class="footnotes" id="h-footnotes">脚注次级文字采样行</div></div>
<div class="harness-sec empty-state-sub" id="h-empty-sub">空态说明次级文字采样行</div>
<div class="harness-sec gesture-desc" id="h-gesture">手势说明次级文字采样行</div>
<div class="harness-sec list-item"><span class="item-meta" id="h-item-meta">12月1日 · 次级元信息</span></div>
<div class="harness-sec img-card"><div class="img-text"><span class="m" id="h-imgtext-m">图文卡次级文字采样行</span></div></div>
<div class="harness-sec" style="background:var(--card-bg);padding:12px;border-radius:12px"><span class="about-val" id="h-about-val">版本值次级文字</span><span class="row-chevron" id="h-chevron">›</span></div>
<div class="harness-sec" style="background:var(--glass-overlay-bg);backdrop-filter:var(--glass-overlay-filter);-webkit-backdrop-filter:var(--glass-overlay-filter);padding:8px;border-radius:12px"><div class="slash-section-heading" id="h-slash-heading">区块标题</div><div class="slash-row-subtitle" id="h-slash-sub">斜杠副标题次级文字</div></div>
<div class="harness-sec eb-panel" id="h-eb-panel" style="position:static;width:auto;max-height:none">
  <div class="eb-panel-head"><span class="eb-title">错误记录</span><span class="eb-clear" id="h-eb-clear">清除</span></div>
  <div class="eb-entry"><div class="eb-entry-body">
    <div class="eb-entry-msg">错误消息正文</div>
    <div class="eb-entry-meta" id="h-eb-meta">meta 次级文字采样行</div>
    <pre class="eb-entry-stack" id="h-eb-stack">stack 次级文字采样行</pre>
  </div></div>
</div>
<div class="harness-sec editor-body"><div class="img-text-card"><div class="itc-placeholder" id="h-itc-ph">长按编辑添加</div></div></div>
<div class="harness-sec editor-body show-placeholder" id="h-show-ph" style="min-height:56px"></div>
<div class="harness-sec editor-body"><div class="img-text-card"><div class="itc-text" id="h-itc-text"></div></div></div>
<div class="harness-sec editor-body"><div class="img-text-row"><div class="itr-img"><div class="itr-placeholder" id="h-itr-icon">▤</div></div><div class="itr-text" id="h-itr-text"></div></div></div>
<div class="harness-sec editor-body"><div class="ed-line" id="h-ed-line" data-ph="行占位提示文字采样行"></div></div>
<div class="harness-sec editor-body"><div class="gallery-empty"><div class="gallery-empty-tile"><span class="gallery-empty-icon" id="h-gal-icon">▤</span><span class="gallery-empty-label" id="h-gal-label">暂无图片</span></div><div class="gallery-empty-tile alt"><span class="gallery-empty-icon">▤</span><span class="gallery-empty-label" id="h-gal-label-alt">暂无图片</span></div></div></div>
<div class="harness-sec" style="background:var(--glass-overlay-bg);backdrop-filter:var(--glass-overlay-filter);-webkit-backdrop-filter:var(--glass-overlay-filter);padding:8px;border-radius:12px"><div class="editor-export-panel"><div class="export-inner"><div class="editor-export-choice"><span class="export-label">导出为文件</span><span class="export-chevron" id="h-chevron-ph">›</span></div></div></div></div>
<div class="harness-sec" style="position:relative;height:84px"><div class="glass-search-panel" style="right:0;top:0"><input class="glass-search-input" id="h-search-input" placeholder="搜索笔记"></div></div>
<div class="harness-sec"><div class="image-text-sheet" style="max-height:none"><textarea class="image-text-sheet-editor" id="h-sheet-editor" placeholder="在此输入完整文本"></textarea></div></div>
<div class="harness-sec editor-body"><div class="atomic-placeholder" id="h-atomic-ph">点击添加图片</div></div>
</body></html>`;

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

async function census(page, sel, pseudo = null) {
  return page.evaluate(([sel, pseudo]) => {
    const el = document.querySelector(sel);
    if (!el) return null;
    el.scrollIntoView({ block: 'center' });
    const cs = getComputedStyle(el, pseudo || undefined);
    const r = el.getBoundingClientRect();
    return {
      rect: { x: r.x, y: r.y, w: r.width, h: r.height },
      fg: cs.color, fontSize: cs.fontSize, fontWeight: cs.fontWeight, opacity: cs.opacity,
    };
  }, [sel, pseudo]);
}
async function sample(page, c, subH = 0) {
  const shot = await page.screenshot({ type: 'png' });
  // opacity<1 的元素其实效前景是 computed 色向底色的
  // 合成色，与 computed 色的 RGB 距离随 (1-opacity)
  // 增长——采样阈值按稀释量放宽，否则前景核采空。
  // 系数 170→400（fix_web_placeholder_aa）：0.45/0.5
  const op = parseFloat(c.opacity || '1');
  const thresh = op < 1 ? 72 + Math.round((1 - op) * 400) : 72;
  return page.evaluate(async ([b64, rect, fgCss, subH, thresh]) => {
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
    const y0 = Math.max(0, Math.floor(rect.y * dsf));
    const y1 = Math.min(img.height - 1, Math.ceil((rect.y + (subH || rect.h)) * dsf));
    const m = /(\d+)[, ]+(\d+)[, ]+(\d+)/.exec(fgCss || '');
    if (!m) return { fg: null, bg: null, fgN: 0, bgN: 0, err: 'fg-unparsable:' + fgCss };
    const FG = [+m[1], +m[2], +m[3]];
    const dist = (r, gg, b, t) => Math.abs(r - t[0]) + Math.abs(gg - t[1]) + Math.abs(b - t[2]);
    const fgPx = [], buckets = new Map();
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) {
        const i = (y * img.width + x) * 4;
        const px = [data[i], data[i + 1], data[i + 2]];
        if (dist(px[0], px[1], px[2], FG) <= thresh) { fgPx.push(px); continue; }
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
  }, [shot.toString('base64'), c.rect, c.fg, subH, thresh]);
}
async function measure(page, label, sel, pseudo = null, subH = 0) {
  const c = await census(page, sel, pseudo);
  if (!c) { info(label, '元素缺失'); return null; }
  const s = await sample(page, c, subH);
  const cr = (s.fg && s.bg) ? contrast(s.fg, s.bg) : NaN;
  info(label, `fg=${fmt(s.fg)} bg=${fmt(s.bg)} 采样对比度=${isFinite(cr) ? cr.toFixed(2) : 'n/a'}:1 字号=${c.fontSize} 字重=${c.fontWeight} opacity=${c.opacity} computed=${c.fg} (fgPx=${s.fgN} bgPx=${s.bgN})`);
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
  await page.setContent(HARNESS, { waitUntil: 'load' });
  await page.waitForTimeout(400);

  // ── S1 根底裸面 ──
  const root1 = await measure(page, 'diag-note（根底）', '#h-diag-note');
  const root2 = await measure(page, 'footnotes（编辑底=根底同值）', '#h-footnotes');
  const root3 = await measure(page, 'empty-state-sub（编辑底）', '#h-empty-sub');
  const root4 = await measure(page, 'gesture-desc（根底最坏界）', '#h-gesture');
  for (const [n, m] of [['diag-note', root1], ['footnotes', root2], ['empty-state-sub', root3], ['gesture-desc', root4]])
    ok(`S1 [${scheme}] ${n} ≥4.5`, !!m && m.cr >= 4.5, m ? `${m.cr.toFixed(2)}:1` : '缺失');

  // ── S2 玻璃卡 / 白卡 ──
  const g1 = await measure(page, 'item-meta（玻璃卡）', '#h-item-meta');
  const g2 = await measure(page, 'img-text .m（玻璃卡）', '#h-imgtext-m');
  const g3 = await measure(page, 'about-val（白卡）', '#h-about-val');
  for (const [n, m] of [['item-meta', g1], ['img-text .m', g2], ['about-val', g3]])
    ok(`S2 [${scheme}] ${n} ≥4.5`, !!m && m.cr >= 4.5, m ? `${m.cr.toFixed(2)}:1` : '缺失');

  // ── S3 深色错误面板（双模式恒深底）──
  const e1 = await measure(page, 'eb-entry-meta（深面板）', '#h-eb-meta');
  const e2 = await measure(page, 'eb-entry-stack（深面板）', '#h-eb-stack');
  const e0 = await measure(page, 'eb-clear（深面板·只记入 S3 参考）', '#h-eb-clear');
  ok(`S3 [${scheme}] eb-entry-meta ≥4.5`, !!e1 && e1.cr >= 4.5, e1 ? `${e1.cr.toFixed(2)}:1` : '缺失');
  ok(`S3 [${scheme}] eb-entry-stack ≥4.5`, !!e2 && e2.cr >= 4.5, e2 ? `${e2.cr.toFixed(2)}:1` : '缺失');

  // ── S4 opacity 稀释面 ──
  const o1 = await measure(page, 'settings-footer（根底·opacity 面）', '#h-footer');
  const o2 = await measure(page, 'slash-section-heading（玻璃面板·opacity 面）', '#h-slash-heading');
  const o3 = await measure(page, 'slash-row-subtitle（玻璃面板）', '#h-slash-sub');
  ok(`S4 [${scheme}] settings-footer ≥4.5`, !!o1 && o1.cr >= 4.5, o1 ? `${o1.cr.toFixed(2)}:1` : '缺失');
  ok(`S4 [${scheme}] slash-section-heading ≥4.5`, !!o2 && o2.cr >= 4.5, o2 ? `${o2.cr.toFixed(2)}:1` : '缺失');
  ok(`S4 [${scheme}] slash-row-subtitle ≥4.5`, !!o3 && o3.cr >= 4.5, o3 ? `${o3.cr.toFixed(2)}:1` : '缺失');

  // ── P1 令牌正文形态占位面 ──
  const pItc = await measure(page, 'itc-placeholder（玻璃卡底·正文形态）', '#h-itc-ph');
  const pItcText = await measure(page, 'itc-text:empty::before（卡面）', '#h-itc-text', '::before');
  const pItrText = await measure(page, 'itr-text:empty::before（行卡面）', '#h-itr-text', '::before');
  const pEdLine = await measure(page, 'ed-line:empty::before（编辑底=根底）', '#h-ed-line', '::before');
  const pGalLabel = await measure(page, 'gallery-empty-label（玻璃瓦底）', '#h-gal-label');
  const pGalLabelAlt = await measure(page, 'gallery-empty-label.alt（玻璃瓦底）', '#h-gal-label-alt');
  const pShow = await measure(page, 'show-placeholder::before（编辑底·编辑器空态引导）', '#h-show-ph', '::before', 34);
  for (const [n, m] of [['itc-placeholder', pItc], ['itc-text::before', pItcText], ['itr-text::before', pItrText], ['ed-line::before', pEdLine], ['gallery-empty-label', pGalLabel], ['gallery-empty-label.alt', pGalLabelAlt], ['show-placeholder::before', pShow]])
    ok(`P1 [${scheme}] ${n} ≥4.5`, !!m && m.cr >= 4.5, m ? `${m.cr.toFixed(2)}:1` : '缺失');

  // ── P2 真输入 ::placeholder（采样 + computed==令牌机制锁）──
  const tokenRgb = scheme === 'light' ? 'rgb(98, 98, 103)' : 'rgb(142, 142, 147)';
  const pSearch = await measure(page, 'glass-search-input::placeholder（玻璃面板）', '#h-search-input', '::placeholder');
  const pSheet = await measure(page, 'image-text-sheet-editor::placeholder（sheet 填充底）', '#h-sheet-editor', '::placeholder');
  for (const [n, m] of [['search::placeholder', pSearch], ['sheet::placeholder', pSheet]]) {
    ok(`P2 [${scheme}] ${n} 采样 ≥4.5`, !!m && m.cr >= 4.5, m ? `${m.cr.toFixed(2)}:1` : '缺失');
    ok(`P2 [${scheme}] ${n} computed == 令牌值（作者规则收敛）`, !!m && m.c.fg === tokenRgb, m ? `computed=${m.c.fg}` : '缺失');
  }

  // ── P3 strong 字形 ──
  const pChev = await measure(page, 'export-chevron（strong 令牌·字形）', '#h-chevron-ph');
  ok(`P3 [${scheme}] export-chevron ≥3.0（图形口径）`, !!pChev && pChev.cr >= 3.0, pChev ? `${pChev.cr.toFixed(2)}:1` : '缺失');

  // ── 只记不判 ──
  await measure(page, 'row-chevron（装饰字形·只记）', '#h-chevron');
  await measure(page, 'itr-placeholder（占位图标·只记）', '#h-itr-icon');
  await measure(page, 'gallery-empty-icon（占位图标·只记）', '#h-gal-icon');
  await measure(page, 'atomic-placeholder（--text-secondary 占位形态·只记）', '#h-atomic-ph');

  // ── S5 负对照（仅浅色，缺陷本体所在模式）──
  if (scheme === 'light' && root1 && e1) {
    await page.evaluate(() => document.documentElement.style.setProperty('--text-secondary', '#68686d'));
    await page.waitForTimeout(250);
    const neg = await measure(page, '负对照 diag-note（:root 压回 #68686d）', '#h-diag-note');
    ok('S5 负对照①：压回旧值采样 <4.5 且降幅 ≥0.3（量法咬住）',
      !!neg && neg.cr < 4.5 && (root1.cr - neg.cr) >= 0.3,
      neg ? `压回=${neg.cr.toFixed(2)}:1 原=${root1.cr.toFixed(2)}:1` : '缺失');
    await page.evaluate(() => document.documentElement.style.removeProperty('--text-secondary'));
    await page.waitForTimeout(250);
    const back = await measure(page, '负对照①清除后 diag-note', '#h-diag-note');
    ok('S5 负对照①清除后回到 ≥4.5', !!back && back.cr >= 4.5, back ? `${back.cr.toFixed(2)}:1` : '缺失');

    await page.evaluate(() => document.querySelector('#h-eb-panel').style.setProperty('--text-secondary', '#68686d'));
    await page.waitForTimeout(250);
    const negE = await measure(page, '负对照 eb-meta（面板作用域压回 #68686d）', '#h-eb-meta');
    ok('S5 负对照②：面板作用域压回须 <4.5（作用域锁咬住）',
      !!negE && negE.cr < 4.5, negE ? `压回=${negE.cr.toFixed(2)}:1` : '缺失');
    await page.evaluate(() => document.querySelector('#h-eb-panel').style.removeProperty('--text-secondary'));
    await page.waitForTimeout(250);
    const backE = await measure(page, '负对照②清除后 eb-meta', '#h-eb-meta');
    ok('S5 负对照②清除后回到 ≥4.5', !!backE && backE.cr >= 4.5, backE ? `${backE.cr.toFixed(2)}:1` : '缺失');
  }

  // ── P4 负对照（仅浅色，占位缺陷本体所在模式）──
  if (scheme === 'light' && pItc) {
    await page.evaluate(() => document.documentElement.style.setProperty('--color-placeholder', '#c7c7cc'));
    await page.waitForTimeout(250);
    const negP = await measure(page, '负对照 itc-placeholder（:root 压回 #c7c7cc）', '#h-itc-ph');
    ok('P4 负对照：压回旧值采样 <4.5 且降幅 ≥0.3（量法咬住）',
      !!negP && negP.cr < 4.5 && (pItc.cr - negP.cr) >= 0.3,
      negP ? `压回=${negP.cr.toFixed(2)}:1 原=${pItc.cr.toFixed(2)}:1` : '缺失');
    const negPC = await census(page, '#h-search-input', '::placeholder');
    ok('P4 负对照：压回旧值后 ::placeholder computed 随令牌变（机制咬住）',
      !!negPC && negPC.fg === 'rgb(199, 199, 204)', negPC ? `computed=${negPC.fg}` : '缺失');
    await page.evaluate(() => document.documentElement.style.removeProperty('--color-placeholder'));
    await page.waitForTimeout(250);
    const backP = await measure(page, '负对照清除后 itc-placeholder', '#h-itc-ph');
    ok('P4 负对照清除后回到 ≥4.5', !!backP && backP.cr >= 4.5, backP ? `${backP.cr.toFixed(2)}:1` : '缺失');
  }
  await ctx.close();
}

await runScheme('light');
await runScheme('dark');
await browser.close();
L(fails === 0 ? '\nALL PASS' : `\n${fails} FAILURES`);
process.exit(fails === 0 ? 0 : 1);

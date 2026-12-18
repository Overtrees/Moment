// 首页网格列数探针（feat/grid-2col，2026-12-17 二列网格；
// 2026-12-18 三档公式；同日平滑公式改判）：现行 styles
// 渲染首页容器夹具，多档视口断言列数公式（宽≥600 或
// 横屏 h≤560 入网格；≥1600 五列、≥1130 四列、余三列，
// 与 iOS 通用路径同值；Web 无 Duo/iPad 设备谓词，951/
// 1024 窗走通用三列封顶），并复验搜索形态谓词不随网
// 格动（669 竖屏搜索仍原地展开面、横屏粗指针竖栏面
// 独立）。平滑断言：三列封顶卡宽 ≤260.5（856 封顶）、
// 1129→1130 与 1599→1600 卡宽台阶 ≤2%、950 邻域无
// 台阶（949/950/1024 同三列封顶卡 260）；页眉收轴与
// 网格缘差值逐档量测（≥896 差值 0）。
// 自服务：node tests/probe_home_grid_cols.mjs
import { readFileSync, mkdirSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { makeChecker } from './lib/harness.mjs';
import { launchBrowser } from './lib/launch.mjs';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const css = ['tokens.css', 'base.css', 'editor.css', 'panels.css']
  .map((f) => readFileSync(path.join(root, 'rust/apps/web/styles', f), 'utf8')).join('\n');
const SHOT = process.env.SHOT_DIR || '/tmp/grid2col-shots';
mkdirSync(SHOT, { recursive: true });
const chk = makeChecker();
const ok = chk.ok;

const card = (i) => `<div class="swipe-wrapper"><div class="list-item"><div class="item-left"><div class="item-title">笔记 ${i}</div><div class="item-preview">正文摘要填充判读</div></div></div></div>`;
const body = `
<div style="background:var(--primary-bg);min-height:100vh">
<div class="page-title" id="ptitle">此刻</div>
<button class="glass-search-trigger" id="search" style="position:absolute;top:20px;right:20px"><span>搜索</span></button>
<div class="container" id="container">
<div class="list-group"><div class="section-header">今天</div>${[0,1,2,3,4,5].map(card).join('')}</div>
</div></div>`;

const tiers = [
  { name: 'duo-fold466', w: 466, h: 951, cols: 0 },
  { name: 'split554', w: 554, h: 900, cols: 0 },
  { name: 'edge599', w: 599, h: 900, cols: 0 },
  { name: 'edge600', w: 600, h: 900, cols: 3 },
  { name: 'duo-open669', w: 669, h: 951, cols: 3 },
  { name: 'edge767', w: 767, h: 900, cols: 3 },
  { name: 'edge768', w: 768, h: 1024, cols: 3 },
  { name: 'edge856', w: 856, h: 1000, cols: 3 },
  { name: 'edge949', w: 949, h: 1000, cols: 3 },
  { name: 'edge950', w: 950, h: 1000, cols: 3 },
  { name: 'duo-land951', w: 951, h: 669, cols: 3 },
  { name: 'edge1024', w: 1024, h: 800, cols: 3 },
  { name: 'pc1100', w: 1100, h: 800, cols: 3 },
  { name: 'edge1129', w: 1129, h: 1000, cols: 3 },
  { name: 'edge1130', w: 1130, h: 1000, cols: 4 },
  { name: 'ipad1180', w: 1180, h: 820, cols: 4 },
  { name: 'edge1599', w: 1599, h: 900, cols: 4 },
  { name: 'pc1600', w: 1600, h: 900, cols: 5 },
  { name: 'land667', w: 667, h: 375, cols: 3 },
  { name: 'land734', w: 734, h: 372, cols: 3 },
  { name: 'land852', w: 852, h: 393, cols: 3 },
];

const LIVE = process.env.BASE_URL || '';
const cardByWidth = {};
const browser = await launchBrowser();
for (const t of tiers) {
  const ctx = await browser.newContext({ viewport: { width: t.w, height: t.h }, hasTouch: true, isMobile: t.h < 600 });
  const page = await ctx.newPage();
  if (LIVE) {
    // verify_live 生产域模式：真页面量测（669 视口为必查档），
    // 夹具档位中无数据面时只断言容器列数计算值。
    await page.goto(LIVE, { waitUntil: 'load', timeout: 30000 }).catch(() => {});
    await page.waitForTimeout(1500);
  } else {
    await page.setContent(`<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><style>${css}</style></head><body>${body}</body></html>`);
  }
  const m = await page.evaluate(() => {
    const c = document.getElementById('container') || document.querySelector('.container');
    if (!c) return { display: 'missing', template: '', inFirstRow: 0, cardW: 0, searchVisible: false };
    const cs = getComputedStyle(c);
    const cards = [...c.querySelectorAll('.swipe-wrapper')].map((e) => e.getBoundingClientRect());
    const firstRowY = cards.length ? cards[0].y : 0;
    const inFirstRow = cards.filter((r) => Math.abs(r.y - firstRowY) < 2).length;
    const search = document.getElementById('search') || document.querySelector('.glass-search-trigger');
    const tracks = cs.gridTemplateColumns && cs.gridTemplateColumns !== 'none'
      ? cs.gridTemplateColumns.split(' ').filter(Boolean).length : 0;
    const pt = document.getElementById('ptitle') || document.querySelector('.page-title');
    return {
      display: cs.display,
      template: cs.gridTemplateColumns,
      tracks,
      inFirstRow,
      cardW: cards.length ? Math.round(cards[0].width * 10) / 10 : 0,
      contLeft: Math.round(c.getBoundingClientRect().left * 10) / 10,
      titlePadL: pt ? Math.round(parseFloat(getComputedStyle(pt).paddingLeft) * 10) / 10 : -1,
      searchVisible: !!search && search.getBoundingClientRect().width > 0,
    };
  });
  const p = `${t.name}(${t.w}x${t.h}) `;
  if (t.cols === 0) {
    ok(p + '单列时间线（非网格）', m.display !== 'grid', JSON.stringify(m));
  } else {
    ok(p + `网格 ${t.cols} 列`, m.display === 'grid' && m.tracks === t.cols && (LIVE || m.inFirstRow === t.cols), JSON.stringify(m));
    // 卡宽舒适带 160–360 全档（600 三列约 175、667 横屏约
    // 175，用户裁定接受；边界跳变数值由本行留账）。
    if (!LIVE) {
      ok(p + '卡宽在舒适带 160–360',
        m.cardW >= 160 && m.cardW <= 360,
        String(m.cardW));
      // 平滑封顶：三列档卡宽上限 260.5（856 封顶），
      // 950 旧台阶（291→215）不得复现。
      if (t.cols === 3) {
        ok(p + '三列卡宽封顶 ≤260.5', m.cardW <= 260.5, String(m.cardW));
      }
      // 页眉收轴与网格缘对齐：封顶生效档（896–1129
      // cap856、≥1280 cap1240/1560）页眉左内距 =
      // 容器边框盒左缘（差值 0）；1130–1279 封顶
      // 未生效、网格满幅缘 0 与页眉基值 20 为既有
      // 口径，不在本断言范围。
      if ((t.w >= 896 && t.w <= 1129) || t.w >= 1280) {
        ok(p + '页眉缘=网格缘（差值 0）',
          Math.abs(m.titlePadL - m.contLeft) < 1.5,
          `pad=${m.titlePadL} left=${m.contLeft}`);
      }
      cardByWidth[t.w] = m.cardW;
    }
  }
  ok(p + '搜索钮在位（形态谓词独立）', m.searchVisible, JSON.stringify(m));
  await page.screenshot({ path: path.join(SHOT, `${t.name}.png`) });
  await ctx.close();
}

// 台阶表：边界两侧卡宽差百分比 ≤2%（平滑公式锁行为）。
if (!LIVE) {
  const step = (a, b, label) => {
    const d = Math.abs(cardByWidth[b] - cardByWidth[a]) / cardByWidth[a] * 100;
    ok(`台阶 ${label} ${cardByWidth[a]}→${cardByWidth[b]}（${d.toFixed(2)}%）≤2%`,
      d <= 2, `d=${d.toFixed(2)}`);
  };
  step(949, 950, '949→950');
  step(1129, 1130, '1129→1130');
  step(1599, 1600, '1599→1600');
}

// 旋转/缩放瞬态：同页逐档改视口（含横竖互换），≥600 全程
// 不得闪单列中间态，落定列数逐档同公式；页眉缘-网格缘
// 差值（.page-title 内距 vs 容器边框盒左缘）逐档量测。
if (!LIVE) {
  const ctx = await browser.newContext({ viewport: { width: 402, height: 874 }, hasTouch: true, isMobile: true });
  const page = await ctx.newPage();
  await page.setContent(`<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><style>${css}</style></head><body>${body}</body></html>`);
  const steps = [
    { w: 402, h: 874, cols: 0 }, { w: 874, h: 402, cols: 3 },
    { w: 599, h: 900, cols: 0 }, { w: 600, h: 900, cols: 3 },
    { w: 949, h: 1000, cols: 3 }, { w: 950, h: 1000, cols: 3 },
    { w: 1129, h: 1000, cols: 3 }, { w: 1130, h: 1000, cols: 4 },
    { w: 1599, h: 900, cols: 4 }, { w: 1600, h: 900, cols: 5 },
    { w: 852, h: 393, cols: 3 }, { w: 402, h: 874, cols: 0 },
  ];
  for (const s of steps) {
    await page.setViewportSize({ width: s.w, height: s.h });
    await page.waitForTimeout(120);
    const m = await page.evaluate(() => {
      const c = document.getElementById('container');
      const cs = getComputedStyle(c);
      const tracks = cs.gridTemplateColumns && cs.gridTemplateColumns !== 'none'
        ? cs.gridTemplateColumns.split(' ').filter(Boolean).length : 0;
      const cap = getComputedStyle(document.documentElement).getPropertyValue('--grid-cap').trim();
      return { display: cs.display, tracks, cap, contLeft: Math.round(c.getBoundingClientRect().left * 10) / 10 };
    });
    const p = `resize ${s.w}x${s.h} `;
    if (s.cols === 0) ok(p + '单列', m.display !== 'grid', JSON.stringify(m));
    else ok(p + `落定 ${s.cols} 列不闪单列`, m.display === 'grid' && m.tracks === s.cols, JSON.stringify(m));
    if (s.w >= 1280) {
      const expectLeft = (s.w - parseFloat(m.cap)) / 2;
      ok(p + '网格缘=收轴缘（差值 0）', Math.abs(m.contLeft - expectLeft) < 1.5, `left=${m.contLeft} expect=${expectLeft} cap=${m.cap}`);
    }
  }
  await ctx.close();
}
await browser.close();
chk.finish();

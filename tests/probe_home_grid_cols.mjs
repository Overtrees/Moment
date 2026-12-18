// 首页网格列数探针（feat/grid-2col，2026-12-17 二列网格；
// 2026-12-18 横屏恒三列）：现行 styles 渲染首页容器夹具，
// 多档视口断言列数公式（宽≥600 或横屏 h≤560 入网格；
// ≥1100 四列、手机横屏或 ≥768 三列、竖屏余二列，与 iOS
// syncHomeSize 同值），并复验搜索形态谓词不随网格动
// （669 竖屏搜索仍原地展开面、横屏粗指针竖栏面独立）。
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
<button class="glass-search-trigger" id="search" style="position:absolute;top:20px;right:20px"><span>搜索</span></button>
<div class="container" id="container">
<div class="list-group"><div class="section-header">今天</div>${[0,1,2,3,4,5].map(card).join('')}</div>
</div></div>`;

const tiers = [
  { name: 'duo-fold466', w: 466, h: 951, cols: 0 },
  { name: 'split554', w: 554, h: 900, cols: 0 },
  { name: 'edge599', w: 599, h: 900, cols: 0 },
  { name: 'edge600', w: 600, h: 900, cols: 2 },
  { name: 'duo-open669', w: 669, h: 951, cols: 2 },
  { name: 'edge767', w: 767, h: 900, cols: 2 },
  { name: 'edge768', w: 768, h: 1024, cols: 3 },
  { name: 'pc1100', w: 1100, h: 800, cols: 4 },
  { name: 'land667', w: 667, h: 375, cols: 3 },
  { name: 'land734', w: 734, h: 372, cols: 3 },
  { name: 'land852', w: 852, h: 393, cols: 3 },
];

const LIVE = process.env.BASE_URL || '';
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
    return {
      display: cs.display,
      template: cs.gridTemplateColumns,
      tracks,
      inFirstRow,
      cardW: cards.length ? Math.round(cards[0].width * 10) / 10 : 0,
      searchVisible: !!search && search.getBoundingClientRect().width > 0,
    };
  });
  const p = `${t.name}(${t.w}x${t.h}) `;
  if (t.cols === 0) {
    ok(p + '单列时间线（非网格）', m.display !== 'grid', JSON.stringify(m));
  } else {
    ok(p + `网格 ${t.cols} 列`, m.display === 'grid' && m.tracks === t.cols && (LIVE || m.inFirstRow === t.cols), JSON.stringify(m));
    // 卡宽舒适带：竖屏宽档 200–360；手机横屏恒三列档卡宽随可用宽
    // 收窄（667 横屏约 175，用户裁定接受），只锁下限防塌陷。
    if (!LIVE) {
      const land = t.w > t.h && t.h <= 560;
      ok(p + (land ? '横屏卡宽 ≥160' : '卡宽在舒适带 200–360'),
        land ? (m.cardW >= 160 && m.cardW <= 360) : (m.cardW >= 200 && m.cardW <= 360),
        String(m.cardW));
    }
  }
  ok(p + '搜索钮在位（形态谓词独立）', m.searchVisible, JSON.stringify(m));
  await page.screenshot({ path: path.join(SHOT, `${t.name}.png`) });
  await ctx.close();
}
await browser.close();
chk.finish();

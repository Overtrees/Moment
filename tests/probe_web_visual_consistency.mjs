// Web 视觉一致性探针（fix_web_visual_consistency，
// 2026-12-26 用户裁定）：①独立双栏滚动条轨道/滑块
// 按主题令牌着色（深浅两模式），外层第 3 条恒隐藏
// 且 gutter 占位带像素=根色不绘白条；②桌面宽屏
// 首页卡片网格按列数公式（600 三/1130 四/1600 五）
// 铺满封顶容器且容器居中，与子页宽屏档同轴。
// 负对照：流式模式页面滚动条保留且轨道同根色。
// 证据层：Playwright 设备模拟本地 dist，非真机。
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { launchBrowser, makeChecker, serveArg, zipStore, sleep } from './lib/harness.mjs';

const chk = makeChecker('plain'); const ok = chk.ok;
const { base, server } = await serveArg();
const browser = await launchBrowser();
const shotDir = process.env.MN_SHOT_DIR || '/tmp';

const memos = Array.from({ length: 12 }, (_, i) => ({
  id: `visual${i}`, title: i === 0 ? '视觉一致性长文' : `视觉卡片${i}`,
  doc: i === 0
    ? Array.from({ length: 80 }, (_, j) => ({
      id: `visual0-b${j}`, type: 'paragraph',
      children: [{ text: `第${j}段 视觉一致性量测文本，足够长以撑高形成可滚动长文。`.repeat(2) }],
    }))
    : [{ id: `visual${i}-b0`, type: 'paragraph', children: [{ text: `卡片${i}正文` }] }],
  createdAt: '2026-12-26T00:00:00.000Z', updatedAt: '2026-12-26T00:00:00.000Z',
}));
const zipPath = path.join(fs.mkdtempSync(path.join(os.homedir(), '.cache/mn-visual-')), 'fixture.zip');
fs.writeFileSync(zipPath, zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: '2026-12-26T00:00:00.000Z', memos }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]));

async function openHome(vp, scheme, independent) {
  const ctx = await browser.newContext({ viewport: vp, hasTouch: true, colorScheme: scheme, acceptDownloads: true });
  await ctx.addInitScript((indep) => {
    localStorage.setItem('moment_hint_editor_v1', '1');
    if (indep) localStorage.setItem('sj_editor_independent_scroll', '1');
  }, independent);
  const page = await ctx.newPage();
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card, h1.page-title', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', zipPath);
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.danger:has-text("替换导入")');
  await page.waitForFunction(
    () => document.querySelector('.backup-toast')?.innerText.includes('已导入'),
    { timeout: 60000 },
  );
  await page.click('.editor-fab.left');
  await page.waitForSelector('.set-g-general', { timeout: 8000 });
  await page.click('.editor-fab.left');
  await page.waitForFunction(() => document.body.innerText.includes('视觉一致性长文'), { timeout: 60000 });
  await sleep(800);
  return { ctx, page, errors };
}

const homeMeasure = (page) => page.evaluate(() => {
  const c = document.querySelector('.container');
  const r = c.getBoundingClientRect();
  const cs = getComputedStyle(c);
  const cards = [...document.querySelectorAll('.container .swipe-wrapper, .container .img-card')]
    .map((e) => e.getBoundingClientRect()).filter((b) => b.width > 0);
  // 首卡「新建笔记」独占一行后接分组标题，取最满行判铺满
  const rows = new Map();
  for (const b of cards) {
    const k = Math.round(b.y);
    if (!rows.has(k)) rows.set(k, []);
    rows.get(k).push(b);
  }
  const row = [...rows.values()].sort((a, b) => b.length - a.length)[0];
  return {
    vw: window.innerWidth,
    contX: Math.round(r.x), contW: Math.round(r.width),
    cols: cs.gridTemplateColumns.split(' ').filter(Boolean).length,
    gridCap: cs.getPropertyValue('--grid-cap').trim(),
    cardCount: cards.length,
    rowCount: row.length,
    rowLeft: Math.round(Math.min(...row.map((b) => b.x))),
    rowRight: Math.round(Math.max(...row.map((b) => b.x + b.width))),
    padL: parseFloat(cs.paddingLeft), padR: parseFloat(cs.paddingRight),
  };
});

// 首页宽屏档：1920 五列封顶 1560 居中、1280 四列
// 封顶 1240、844 三列未封顶铺满视口。
for (const [vp, wantCols] of [[{ width: 1920, height: 959 }, 5],
  [{ width: 1280, height: 800 }, 4], [{ width: 844, height: 600 }, 3]]) {
  const { ctx, page, errors } = await openHome(vp, 'light', true);
  const m = await homeMeasure(page);
  console.log(`home${vp.width}`, JSON.stringify(m));
  ok(`home${vp.width} columns follow formula`, m.cols === wantCols, `cols=${m.cols}`);
  ok(`home${vp.width} container centered`,
    Math.abs(m.contX - (m.vw - m.contW) / 2) <= 1,
    `x=${m.contX} w=${m.contW} vw=${m.vw}`);
  ok(`home${vp.width} first row fills container content width`,
    m.rowCount === wantCols
      && Math.abs(m.rowLeft - (m.contX + m.padL)) <= 1
      && Math.abs(m.rowRight - (m.contX + m.contW - m.padR)) <= 1,
    `row=${m.rowCount} left=${m.rowLeft} right=${m.rowRight}`);
  await page.screenshot({ path: path.join(shotDir, `pw-visual-home${vp.width}.png`) });
  ok(`home${vp.width} no page errors`, errors.length === 0, errors.join('|'));
  await ctx.close();
}

// 编辑页独立双栏 1920x959（云端端测同视口）：
// 外层隐藏、轨道=根色、滑块非白、右缘像素=根色。
for (const scheme of ['light', 'dark']) {
  const { ctx, page, errors } = await openHome({ width: 1920, height: 959 }, scheme, true);
  await page.evaluate(() => {
    const t = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
      .find((e) => e.textContent.includes('视觉一致性长文'));
    if (t) t.click();
  });
  await page.waitForSelector('#editor-root .editor-body.is-independent-scroll', { timeout: 8000 });
  await sleep(1000);
  const m = await page.evaluate(() => {
    const root = getComputedStyle(document.documentElement);
    const col = document.querySelector('.editor-column');
    const track = getComputedStyle(col, '::-webkit-scrollbar-track');
    const thumb = getComputedStyle(col, '::-webkit-scrollbar-thumb');
    return {
      htmlBg: root.backgroundColor,
      htmlScrollbarWidth: root.scrollbarWidth,
      htmlGutter: root.scrollbarGutter,
      colScrollbarColor: getComputedStyle(col).scrollbarColor,
      trackBg: track.backgroundColor,
      thumbBg: thumb.backgroundColor,
      docH: document.documentElement.scrollHeight,
      innerH: window.innerHeight,
    };
  });
  console.log(`editor1920 ${scheme}`, JSON.stringify(m));
  ok(`editor1920 ${scheme} outer scrollbar hidden with gutter`,
    m.htmlScrollbarWidth === 'none' && m.htmlGutter === 'stable',
    `w=${m.htmlScrollbarWidth} gutter=${m.htmlGutter}`);
  ok(`editor1920 ${scheme} scrollbar track equals root bg`,
    m.trackBg === m.htmlBg, `track=${m.trackBg} root=${m.htmlBg}`);
  ok(`editor1920 ${scheme} scrollbar thumb themed not white`,
    m.thumbBg !== 'rgb(255, 255, 255)' && m.thumbBg !== 'rgba(0, 0, 0, 0)',
    `thumb=${m.thumbBg} color=${m.colScrollbarColor}`);
  const shot = await page.screenshot({ path: path.join(shotDir, `pw-visual-editor1920-${scheme}.png`) });
  // 右缘像素判读：最右 4px 列中段采样恒根色（无白条）
  const px = await page.evaluate(async (b64) => {
    const img = new Image();
    await new Promise((res, rej) => { img.onload = res; img.onerror = rej; img.src = 'data:image/png;base64,' + b64; });
    const cv = document.createElement('canvas');
    cv.width = img.width; cv.height = img.height;
    const g = cv.getContext('2d'); g.drawImage(img, 0, 0);
    const pts = [0.3, 0.5, 0.7].map((f) => {
      const d = g.getImageData(img.width - 3, Math.floor(img.height * f), 1, 1).data;
      return `rgb(${d[0]}, ${d[1]}, ${d[2]})`;
    });
    return pts;
  }, shot.toString('base64'));
  console.log(`editor1920 ${scheme} right-edge pixels`, px.join('|'), 'root', m.htmlBg);
  ok(`editor1920 ${scheme} right edge pixels equal root bg`,
    px.every((p) => p === m.htmlBg), px.join('|'));
  ok(`editor1920 ${scheme} no page errors`, errors.length === 0, errors.join('|'));
  await ctx.close();
}

// 负对照：流式模式页面滚动条保留、轨道同根色。
{
  const { ctx, page, errors } = await openHome({ width: 1280, height: 800 }, 'light', false);
  await page.evaluate(() => {
    const t = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
      .find((e) => e.textContent.includes('视觉一致性长文'));
    if (t) t.click();
  });
  await page.waitForSelector('#editor-root .editor-body', { timeout: 8000 });
  await sleep(800);
  const m = await page.evaluate(() => {
    const root = getComputedStyle(document.documentElement);
    return {
      htmlBg: root.backgroundColor,
      htmlScrollbarWidth: root.scrollbarWidth,
      trackBg: getComputedStyle(document.documentElement, '::-webkit-scrollbar-track').backgroundColor,
    };
  });
  console.log('flow1280 light', JSON.stringify(m));
  ok('flow1280 page scrollbar retained', m.htmlScrollbarWidth !== 'none', m.htmlScrollbarWidth);
  ok('flow1280 scrollbar track equals root bg', m.trackBg === m.htmlBg,
    `track=${m.trackBg} root=${m.htmlBg}`);
  ok('flow1280 no page errors', errors.length === 0, errors.join('|'));
  await ctx.close();
}

console.log(`WEB-VISUAL-CONSISTENCY PROBE ${chk.pass}/${chk.total} PASS`);
await browser.close();
if (server) server.close();
process.exit(chk.fails ? 1 : 0);

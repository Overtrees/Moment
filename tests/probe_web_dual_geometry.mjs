// 双栏几何同构探针（2026-12-28 Web independent 整替
// flow 几何）：852×393 分隔线居内容中线/列距不被
// column-gap 吞/左右缘距屏 70 对称/右钮净空 12；812 横屏
// 双栏不可达（负对照，iOS 6.1 档谓词）；1280 flow 与
// independent 栏宽同账、引用/提示填栏、代码左锚；
// 单列引用收宽（负对照）；列表文起点 28；原子面
// max-width 扣双侧 margin 不溢栏。证据层：
// Playwright 设备模拟本地 dist，非真机 Safari。
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { launchBrowser, makeChecker, serveArg, zipStore, sleep } from './lib/harness.mjs';

const chk = makeChecker('plain'); const ok = chk.ok;
const { base, server } = await serveArg();
const browser = await launchBrowser();

const doc = [
  { id: 'dg-q', type: 'quote', children: [{ text: '短引用' }] },
  { id: 'dg-c', type: 'callout', calloutType: 'note', children: [{ text: '短提示' }] },
  { id: 'dg-code', type: 'codeBlock', children: [{ text: 'x=1' }] },
  { id: 'dg-math', type: 'paragraph', children: [{ text: '$$\n' + 'x_1+x_2+x_3+x_4+x_5+x_6+x_7+x_8+x_9+x_{10}+'.repeat(3) + 'y\n$$' }] },
  { id: 'dg-list', type: 'bulleted-list', children: [
    { id: 'dg-li', type: 'list-item', children: [{ text: '列表项' }] },
  ] },
  ...Array.from({ length: 60 }, (_, i) => ({
    id: `dg-p${i}`, type: 'paragraph',
    children: [{ text: `第${i}段 双栏几何量测文本，足够长以撑高栏高。`.repeat(2) }],
  })),
];
const memo = {
  id: 'dualgeo1', title: '双栏几何量测', doc,
  createdAt: '2026-12-28T00:00:00.000Z', updatedAt: '2026-12-28T00:00:00.000Z',
};
const zipPath = path.join(fs.mkdtempSync(path.join(os.homedir(), '.cache/mn-dualgeo-')), 'fixture.zip');
fs.writeFileSync(zipPath, zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: '2026-12-28T00:00:00.000Z', memos: [memo] }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]));

async function openEditor(vp, independent) {
  // 横屏档设置页形态不同：恒 1280 导入开篇后缩放至目标视口
  const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 }, hasTouch: true, acceptDownloads: true });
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
  // 设置页返回钮合成 click 不导航（现行 dist 实测）：
  // 导入落库后 reload 回首页再开篇，数据认落库真值。
  await page.reload({ waitUntil: 'load' });
  await sleep(1500);
  await page.waitForFunction(() => document.body.innerText.includes('双栏几何量测'), { timeout: 60000 });
  await page.evaluate(() => {
    const t = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
      .find((e) => e.textContent.includes('双栏几何量测'));
    if (t) t.click();
  });
  await page.waitForSelector('#editor-root .editor-body', { timeout: 8000 });
  await sleep(800);
  if (vp.width !== 1280 || vp.height !== 800) {
    await page.setViewportSize(vp);
    await sleep(900);
  }
  return { ctx, page, errors };
}

const geo = (page) => page.evaluate(() => {
  const body = document.querySelector('#editor-root .editor-body');
  const cols = [...document.querySelectorAll('.editor-column')];
  const br = body.getBoundingClientRect();
  const fab = document.querySelector('.editor-fab.right');
  const pad = getComputedStyle(document.querySelector('.editor-pad'));
  const q = document.querySelector('.editor-column blockquote, .editor-body blockquote, .blk-quote');
  const marker = document.querySelector('.list-marker');
  const listText = document.querySelector('.list-row .ed-line');
  const listRow = document.querySelector('.list-row');
  return {
    cls: body.className,
    bodyX: br.x, bodyY: br.y, bodyW: br.width, bodyH: br.height, bodyRight: br.right, bodyCx: br.x + br.width / 2,
    colY: cols.map((c) => c.getBoundingClientRect().y),
    colH: cols.map((c) => c.getBoundingClientRect().height),
    firstTop: cols.length && cols[0].firstElementChild
      ? cols[0].firstElementChild.getBoundingClientRect().top : -1,
    bgSize: getComputedStyle(body).backgroundSize,
    bgPos: getComputedStyle(body).backgroundPosition,
    colW: cols.map((c) => c.getBoundingClientRect().width),
    colX: cols.map((c) => c.getBoundingClientRect().x),
    gap: cols.length === 2
      ? cols[1].getBoundingClientRect().left - cols[0].getBoundingClientRect().right : -1,
    sepX: cols.length === 2
      ? (cols[0].getBoundingClientRect().right + cols[1].getBoundingClientRect().left) / 2 : 0,
    fabLeft: fab ? fab.getBoundingClientRect().left : -1,
    padL: parseFloat(pad.paddingLeft), padR: parseFloat(pad.paddingRight),
    quoteW: q ? q.getBoundingClientRect().width : -1,
    quoteX: q ? q.getBoundingClientRect().x : -1,
    markerW: marker ? marker.getBoundingClientRect().width : -1,
    listTextOff: (listText && listRow)
      ? listText.getBoundingClientRect().x - listRow.getBoundingClientRect().x : -1,
    colScrollbar: cols.length
      ? getComputedStyle(cols[0]).scrollbarWidth : '',
    htmlGutter: getComputedStyle(document.documentElement).scrollbarGutter,
  };
});

// 852×393：默认单列 → 手动开独立双栏量测
{
  const { ctx, page, errors } = await openEditor({ width: 852, height: 393 }, false);
  let g = await geo(page);
  ok('852 flow single column default',
    !g.cls.includes('is-flow') && !g.cls.includes('is-independent'), JSON.stringify(g));
  await page.click('.editor-fab.right');
  await page.waitForSelector('.editor-column-mode-toggle', { timeout: 8000 });
  await page.$eval('.editor-column-mode-toggle', (e) => e.click());
  await sleep(700);
  g = await geo(page);
  console.log('852 dual', JSON.stringify(g));
  ok('852 divider centered single line gap intact',
    g.cls.includes('is-independent-scroll')
      && Math.abs(g.sepX - g.bodyCx) <= 1.5
      && Math.abs(g.colW[0] - g.colW[1]) <= 1.5
      && g.gap >= 27 && g.gap <= 29, JSON.stringify(g));
  ok('852 edges symmetric 70 clearance 12',
    Math.abs((g.fabLeft - g.bodyRight) - 12) <= 2.5
      && Math.abs(g.bodyX - 70) <= 1
      && Math.abs((852 - g.bodyRight) - 70) <= 1, JSON.stringify(g));
  ok('852 column scrollbar hidden no gutter',
    g.colScrollbar === 'none' && g.htmlGutter === 'auto', JSON.stringify(g));
  // 实心栏根治（2026-12-28 Safari 真机）：栏视口
  // 满高、首行起内容顶 90、分隔线只铺 90–361；
  // 滚动后内容透出页眉带（首块顶 <90）与底带
  // （可见块底 >361），旧中间带容器两项皆裁。
  ok('852 independent full height no solid bars',
    Math.abs(g.bodyY) <= 1 && Math.abs(g.bodyH - 393) <= 1
      && g.colY.every((y) => Math.abs(y) <= 1)
      && g.colH.every((h) => Math.abs(h - 393) <= 1)
      && Math.abs(g.firstTop - 90) <= 2, JSON.stringify(g));
  const scrolled = await page.evaluate(async () => {
    const col = document.querySelector('.editor-column');
    col.scrollTop = 240;
    await new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r)));
    const first = col.firstElementChild.getBoundingClientRect();
    const visible = [...col.children].map((e) => e.getBoundingClientRect())
      .filter((r) => r.bottom > 0 && r.top < 393);
    return {
      scrollTop: col.scrollTop, firstTop: first.top,
      maxVisibleBottom: Math.max(...visible.map((r) => r.bottom)),
    };
  });
  console.log('852 scrolled', JSON.stringify(scrolled));
  ok('852 content scrolls under header and bottom bands',
    scrolled.scrollTop > 200 && scrolled.firstTop < 90
      && scrolled.maxVisibleBottom > 361, JSON.stringify(scrolled));
  ok('852 no page errors', errors.length === 0, errors.join('|'));
  await ctx.close();
}

// 812×375 负对照：6.1 档以下双栏不可达、恒单列
{
  const { ctx, page, errors } = await openEditor({ width: 812, height: 375 }, true);
  const g = await geo(page);
  console.log('812', JSON.stringify(g));
  ok('812 dual unreachable single column',
    !g.cls.includes('is-flow') && !g.cls.includes('is-independent'), JSON.stringify(g));
  ok('812 no page errors', errors.length === 0, errors.join('|'));
  await ctx.close();
}

// 1280 flow vs independent 同账 + 填栏/左锚/列表/原子
{
  const flow = await openEditor({ width: 1280, height: 800 }, false);
  const fg = await geo(flow.page);
  await flow.ctx.close();
  const indep = await openEditor({ width: 1280, height: 800 }, true);
  const ig = await geo(indep.page);
  console.log('1280 flow', JSON.stringify(fg));
  console.log('1280 indep', JSON.stringify(ig));
  ok('1280 independent geometry equals flow',
    Math.abs(ig.gap - fg.gap) <= 1.5
      && ig.colW[0] >= fg.colW[0] - 1.5
      && Math.abs(ig.sepX - ig.bodyCx) <= 1.5,
    `flow=${JSON.stringify(fg)} indep=${JSON.stringify(ig)}`);
  ok('1280 quote fills column',
    ig.quoteW > 0 && Math.abs(ig.quoteW - ig.colW[0]) <= 2
      && Math.abs(ig.quoteX - ig.colX[0]) <= 2, JSON.stringify(ig));
  ok('list text start 28 marker band 20',
    Math.abs(ig.listTextOff - 28) <= 1.5 && Math.abs(ig.markerW - 20) <= 1.5,
    JSON.stringify(ig));
  const atom = await indep.page.evaluate(() => {
    const col = document.querySelector('.editor-column');
    const sp = document.createElement('span');
    sp.className = 'mn-atom-quote';
    sp.textContent = '原子面超长文本'.repeat(40);
    col.prepend(sp);
    const r = sp.getBoundingClientRect();
    const cr = col.getBoundingClientRect();
    const out = { w: r.width, colW: cr.width, right: r.right - cr.left };
    sp.remove();
    return out;
  });
  ok('atom max width calc minus margins no overflow',
    atom.right <= atom.colW + 1, JSON.stringify(atom));
  const math = await indep.page.evaluate(() => {
    const m = document.querySelector('.math-block math');
    if (!m) return { cls: [...document.querySelectorAll('[class*=math]')].map(e=>String(e.className)).slice(0,8), txt: document.querySelector('.editor-body')?.innerText.slice(0,200) };
    const box = m.closest('.math-block');
    return { fs: parseFloat(getComputedStyle(m).fontSize),
      sw: m.scrollWidth, cw: box.clientWidth };
  });
  console.log('math', JSON.stringify(math));
  ok('formula overwide scales into column',
    !!math && math.fs < 16 && math.sw <= math.cw + 2, JSON.stringify(math));
  ok('1280 no page errors', indep.errors.length === 0, indep.errors.join('|'));
  await indep.ctx.close();
}

// 393 单列负对照：引用收宽不填满
{
  const { ctx, page, errors } = await openEditor({ width: 393, height: 852 }, false);
  const g = await geo(page);
  console.log('393', JSON.stringify(g));
  ok('393 single quote fit-content shrinks',
    g.quoteW > 0 && g.quoteW < g.bodyW - 40, JSON.stringify(g));
  ok('393 no page errors', errors.length === 0, errors.join('|'));
  await ctx.close();
}

console.log(`WEB-DUAL-GEOMETRY PROBE ${chk.pass}/${chk.total} PASS`);
await browser.close();
if (server) server.close();
process.exit(chk.fails ? 1 : 0);

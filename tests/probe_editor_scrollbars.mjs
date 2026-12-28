// 双栏滚动面探针（fix_editor_scrollbars，2026-12-26
// 真机内置浏览器实报编辑页竖排 3 条滚动条+漏色）：
// independent 双栏时可滚容器恒为左右两栏，外层页面
// 文档高不超视口（不产生第三条）；栏背景恒等于根色
// 单源（栏底不漏透明底）；双栏指示条隐藏且
// 无 gutter 占宽（占宽回收进栏）。负对照：
// 竖屏单栏可滚容器恒为 html 一条（window 滚动单源
// 不被双栏定高链误伤）。证据层：Playwright 设备模拟
// 本地 dist，非真机 Safari。
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { launchBrowser, makeChecker, serveArg, zipStore, sleep } from './lib/harness.mjs';

const chk = makeChecker('plain'); const ok = chk.ok;
const { base, server } = await serveArg();
const browser = await launchBrowser();

const longMemo = {
  id: 'scrollbars1', title: '滚动条普查长文',
  doc: Array.from({ length: 80 }, (_, i) => ({
    id: `scrollbars1-b${i}`, type: 'paragraph',
    children: [{ text: `第${i}段 滚动面普查文本，足够长以撑高块高形成可滚动长文。`.repeat(2) }],
  })),
  createdAt: '2026-12-26T00:00:00.000Z', updatedAt: '2026-12-26T00:00:00.000Z',
};
const zipPath = path.join(fs.mkdtempSync(path.join(os.homedir(), '.cache/mn-scrollbars-')), 'fixture.zip');
const shotDir = process.env.MN_SHOT_DIR || '/tmp';
fs.writeFileSync(zipPath, zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: '2026-12-26T00:00:00.000Z', memos: [longMemo] }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]));

async function openEditor(vp, scheme, independent, safeInsets = null) {
  const ctx = await browser.newContext({ viewport: vp, hasTouch: true, colorScheme: scheme, acceptDownloads: true });
  await ctx.addInitScript((indep) => {
    localStorage.setItem('moment_hint_editor_v1', '1');
    if (indep) localStorage.setItem('sj_editor_independent_scroll', '1');
  }, independent);
  const page = await ctx.newPage();
  if (safeInsets) {
    const cdp = await ctx.newCDPSession(page);
    await cdp.send('Emulation.setSafeAreaInsetsOverride', { insets: safeInsets });
  }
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
  await page.waitForFunction(() => document.body.innerText.includes('滚动条普查长文'), { timeout: 60000 });
  await page.evaluate(() => {
    const t = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
      .find((e) => e.textContent.includes('滚动条普查长文'));
    if (t) t.click();
  });
  await page.waitForSelector('#editor-root .editor-body', { timeout: 8000 });
  await sleep(1200);
  return { ctx, page, errors };
}

const census = (page) => page.evaluate(() => {
  const scrollers = [];
  for (const e of document.querySelectorAll('*')) {
    const cs = getComputedStyle(e);
    if ((cs.overflowY === 'auto' || cs.overflowY === 'scroll')
      && e.scrollHeight > e.clientHeight + 1 && e.clientHeight > 0) {
      scrollers.push(e.tagName + '.' + String(e.className).slice(0, 40));
    }
  }
  const cols = [...document.querySelectorAll('.editor-column')];
  return {
    scrollers,
    docH: document.documentElement.scrollHeight,
    innerH: window.innerHeight,
    htmlBg: getComputedStyle(document.documentElement).backgroundColor,
    colBgs: cols.map((c) => getComputedStyle(c).backgroundColor),
    bodyBg: (() => {
      const b = document.querySelector('.editor-body.is-independent-scroll');
      return b ? getComputedStyle(b).backgroundColor : null;
    })(),
    chainBgs: ['body', '#main', '.editor-stage', '.detail', '.editor-pad'].map((sel) => {
      const e = document.querySelector(sel);
      return e ? getComputedStyle(e).backgroundColor : 'missing';
    }),
    padPad: (() => {
      const e = document.querySelector('.editor-pad');
      if (!e) return null;
      const cs = getComputedStyle(e);
      return [cs.paddingLeft, cs.paddingRight, cs.paddingTop, cs.paddingBottom];
    })(),
    htmlScrollbarWidth: getComputedStyle(document.documentElement).scrollbarWidth,
    htmlGutter: getComputedStyle(document.documentElement).scrollbarGutter,
    geom: (() => {
      const b = document.querySelector('#editor-root .editor-body');
      const pad = document.querySelector('.editor-pad');
      if (!b || !pad) return null;
      const br = b.getBoundingClientRect(); const pr = pad.getBoundingClientRect();
      const cs = getComputedStyle(pad);
      return { bodyX: Math.round(br.x), bodyW: Math.round(br.width),
        padL: cs.paddingLeft, padR: cs.paddingRight, padT: cs.paddingTop, padB: cs.paddingBottom,
        padW: Math.round(pr.width) };
    })(),
    mnSafe: (() => {
      const cs = getComputedStyle(document.documentElement);
      return [cs.getPropertyValue('--mn-safe-left').trim(), cs.getPropertyValue('--mn-safe-right').trim(),
        cs.getPropertyValue('--rail-safe-left').trim(), cs.getPropertyValue('--rail-safe-right').trim()];
    })(),
  };
});

for (const scheme of ['light', 'dark']) {
  const { ctx, page, errors } = await openEditor({ width: 1280, height: 800 }, scheme, true);
  const c = await census(page);
  console.log(`wide1280 ${scheme}`, JSON.stringify(c));
  ok(`wide1280 ${scheme} columns scroll independently`,
    c.scrollers.filter((s) => s.includes('editor-column')).length === 2,
    c.scrollers.join('|'));
  ok(`wide1280 ${scheme} outer scrollbar indicator hidden`,
    c.htmlScrollbarWidth === 'none' && c.htmlGutter === 'auto',
    `scrollbarWidth=${c.htmlScrollbarWidth} gutter=${c.htmlGutter}`);
  ok(`wide1280 ${scheme} column bg equals root bg`,
    c.colBgs.length === 2 && c.colBgs.every((b) => b === c.htmlBg) && c.bodyBg === c.htmlBg,
    `html=${c.htmlBg} cols=${c.colBgs.join('|')} body=${c.bodyBg}`);
  await page.screenshot({ path: path.join(shotDir, `pw-scrollbars-wide1280-${scheme}.png`) });
  // 根色链：html/body 恒根色，中间层透明或同根色，
  // 正文/栏同根色——锁滚不改变根背景绘制面，
  // overscroll 露底与编辑页同色。
  ok(`wide1280 ${scheme} root color chain consistent`,
    c.chainBgs[0] === c.htmlBg
      && c.chainBgs.every((b) => b === c.htmlBg || b === 'rgba(0, 0, 0, 0)'),
    `html=${c.htmlBg} chain=${c.chainBgs.join('|')}`);
  ok(`wide1280 ${scheme} no page errors`, errors.length === 0, errors.join('|'));
  await ctx.close();
}

// 负对照：竖屏单栏恒 window 一条滚动面
{
  const { ctx, page, errors } = await openEditor({ width: 390, height: 844 }, 'light', false);
  const c = await census(page);
  console.log('port390 light', JSON.stringify(c));
  ok('port390 single scroller is html only',
    c.scrollers.length === 1 && c.scrollers[0].startsWith('HTML'),
    c.scrollers.join('|'));
  await page.screenshot({ path: path.join(shotDir, 'pw-scrollbars-port390-light.png') });
  ok('port390 no page errors', errors.length === 0, errors.join('|'));
  await ctx.close();
}

// 安全区腿：1180x820 双栏 + CDP 模拟刘海左 67/右 67，
// 锁滚后 pad 侧内距仍含安全区、根色铺满、双栏不跌破
// 触发宽（正文宽 >= 432）、外层仍不滚。
{
  const { ctx, page, errors } = await openEditor({ width: 1180, height: 820 }, 'light', true,
    { top: 0, left: 67, bottom: 21, right: 67 });
  const c = await census(page);
  const bodyW = await page.evaluate(() => {
    const b = document.querySelector('.editor-body.is-independent-scroll');
    return b ? Math.round(b.getBoundingClientRect().width) : -1;
  });
  console.log('safe1180 light', JSON.stringify({ ...c, bodyW }));
  ok('safe1180 columns scroll independently',
    c.scrollers.filter((x) => x.includes('editor-column')).length === 2,
    c.scrollers.join('|'));
  ok('safe1180 outer scrollbar indicator hidden',
    c.htmlScrollbarWidth === 'none' && c.htmlGutter === 'auto',
    `scrollbarWidth=${c.htmlScrollbarWidth} gutter=${c.htmlGutter}`);
  ok('safe1180 root color chain consistent',
    c.chainBgs[0] === c.htmlBg && c.colBgs.every((b) => b === c.htmlBg),
    `html=${c.htmlBg} chain=${c.chainBgs.join('|')} cols=${c.colBgs.join('|')}`);
  // 安全区现状不动：量测留账（pad 内距/mnSafe 逐值
  // 记录），本线不重新适配，只核根色铺满不露色。
  console.log('safe1180 pad/mnSafe ledger', c.padPad.join('|'), c.mnSafe.join('|'));
  ok('safe1180 dual width above 432 trigger', bodyW >= 432, `bodyW=${bodyW}`);
  await page.screenshot({ path: path.join(shotDir, 'pw-scrollbars-safe1180-light.png') });
  ok('safe1180 no page errors', errors.length === 0, errors.join('|'));
  await ctx.close();
}

// 流式对照：页面滚动条保留（不隐藏，负对照）；
// 独立删 gutter 占宽回收，内容宽不窄于流式。
for (const scheme of ['light', 'dark']) {
  const flow = await openEditor({ width: 1280, height: 800 }, scheme, false);
  const fc = await census(flow.page);
  await flow.ctx.close();
  const indep = await openEditor({ width: 1280, height: 800 }, scheme, true);
  const ic = await census(indep.page);
  await indep.ctx.close();
  console.log(`parity1280 ${scheme} flow`, JSON.stringify(fc.geom), fc.htmlScrollbarWidth);
  console.log(`parity1280 ${scheme} indep`, JSON.stringify(ic.geom), ic.htmlScrollbarWidth);
  ok(`parity1280 ${scheme} flow page scrollbar retained`,
    fc.htmlScrollbarWidth !== 'none', `scrollbarWidth=${fc.htmlScrollbarWidth}`);
  ok(`parity1280 ${scheme} geometry unchanged flow vs independent`,
    ic.geom.bodyW >= fc.geom.bodyW && ic.geom.padL === fc.geom.padL
      && ic.geom.padR === fc.geom.padR,
    `flow=${JSON.stringify(fc.geom)} indep=${JSON.stringify(ic.geom)}`);
}

console.log(`EDITOR-SCROLLBARS PROBE ${chk.pass}/${chk.total} PASS`);
await browser.close();
if (server) server.close();
process.exit(chk.fails ? 1 : 0);

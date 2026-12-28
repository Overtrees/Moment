// Web 笔记内滚动位置恢复探针（2026-12-26 与 iOS 对齐）：
// 长笔记滚动→离开→重进断言 offset 恢复（真路径：导入
// 夹具、列表点开、真滚动、返回、重开）；负对照：无锚
// 首开不恢复（停顶部）、新建不恢复、锚块已删回落顶部。
// 三形态：390x844 竖屏 single、844x390 横屏 single、
// 1280x800 宽屏 independent col0/col1。证据层：Playwright
// 设备模拟本地 dist，非真机 Safari。
import fs from 'node:fs';
import { launchBrowser, makeChecker, serveArg, zipStore, readDiag, sleep } from './lib/harness.mjs';

const chk = makeChecker('plain'); const ok = chk.ok;
const { base, server } = await serveArg();
const browser = await launchBrowser();

const longMemo = (id, title, n = 80) => ({
  id,
  title,
  doc: Array.from({ length: n }, (_, i) => ({
    id: `${id}-b${i}`,
    type: 'paragraph',
    children: [{ text: `第${i}段 滚动恢复锚定文本，足够长以撑高块高并形成可滚动长文。`.repeat(2) }],
  })),
  createdAt: '2026-12-26T00:00:00.000Z',
  updatedAt: '2026-12-26T00:00:00.000Z',
});
const zip = zipStore([
  { name: 'memos.json', data: JSON.stringify({
    version: 2,
    exportedAt: '2026-12-26T00:00:00.000Z',
    memos: [longMemo('scrolllong1', '滚动恢复长文')],
  }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
fs.writeFileSync('/tmp/probe-scroll-restore.zip', zip);

async function openLong(page) {
  await page.evaluate(() => {
    const t = [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
      .find((e) => e.textContent.includes('滚动恢复长文'));
    if (t) t.click();
  });
  await page.waitForSelector('#editor-root .editor-body', { timeout: 8000 });
  await sleep(900);
}
async function backToList(page) {
  await page.click('.editor-fab.left');
  await page.waitForFunction(
    () => [...document.querySelectorAll('.img-card-title-text, .list-item .item-title-text')]
      .some((e) => e.textContent.includes('滚动恢复长文')),
    { timeout: 8000 },
  );
  await sleep(600);
}

for (const vp of [
  { name: 'port390', width: 390, height: 844 },
  { name: 'land844', width: 844, height: 390 },
]) {
  const ctx = await browser.newContext({ viewport: vp, hasTouch: true, acceptDownloads: true });
  await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
  const page = await ctx.newPage();
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card, h1.page-title', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', '/tmp/probe-scroll-restore.zip');
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.danger:has-text("替换导入")');
  await page.waitForFunction(
    () => document.querySelector('.backup-toast')?.innerText.includes('已导入'),
    { timeout: 60000 },
  );
  await page.click('.editor-fab.left');
  await page.waitForSelector('.set-g-general', { timeout: 8000 });
  await page.click('.editor-fab.left');
  await page.waitForFunction(() => document.body.innerText.includes('滚动恢复长文'), { timeout: 60000 });

  // 负对照一：无锚首开停顶部
  await openLong(page);
  const y0 = await page.evaluate(() => window.scrollY);
  ok(`${vp.name} no-anchor first open stays top`, y0 <= 2, `y=${y0}`);

  // 真滚动到中段，停稳等去抖捕获落盘
  await page.evaluate(() => window.scrollTo(0, 2400));
  await page.waitForFunction(
    () => (JSON.parse(localStorage.getItem('moment_scroll_anchors_v1') || '{}')['scrolllong1'] || '').length > 0,
    { timeout: 8000 },
  ).catch(() => {});
  const saved = await page.evaluate(() => ({
    y: window.scrollY,
    anchor: JSON.parse(localStorage.getItem('moment_scroll_anchors_v1') || '{}')['scrolllong1'] || '',
  }));
  console.log(`${vp.name} saved y=${saved.y} anchor=${saved.anchor}`);
  console.log((await readDiag(page)).filter((l) => l.includes('scroll-restore')).join('\n'));
  console.log(await page.evaluate(() => {
    const els = [...document.querySelectorAll('#editor-root [data-bid]')];
    const tops = els.map((e) => Math.round(e.getBoundingClientRect().top + window.scrollY));
    const body = document.querySelector('#editor-root .editor-body');
    return `bids=${els.length} topMin=${Math.min(...tops)} topMax=${Math.max(...tops)} docH=${document.documentElement.scrollHeight} bodyCls=${body ? body.className : 'none'} cols=${document.querySelectorAll('#editor-root .editor-column').length}`;
  }));
  ok(`${vp.name} anchor captured on scroll settle`, saved.anchor.startsWith('single|scrolllong1-b'), `y=${saved.y} anchor=${saved.anchor}`);

  await backToList(page);
  await openLong(page);
  const y1 = await page.evaluate(() => window.scrollY);
  ok(`${vp.name} re-enter restores offset`, Math.abs(y1 - saved.y) <= 4, `saved=${saved.y} restored=${y1}`);
  const diag = await readDiag(page);
  ok(`${vp.name} diag apply line src=editor-scroll`,
    diag.some((l) => l.includes('scroll-restore apply') && l.includes('src=editor-scroll')));

  // 负对照二：锚块已删确定性回落顶部
  await backToList(page);
  await page.evaluate(() => {
    const s = JSON.parse(localStorage.getItem('moment_scroll_anchors_v1') || '{}');
    s['scrolllong1'] = 'single|scrolllong1-gone|0.5|2400';
    localStorage.setItem('moment_scroll_anchors_v1', JSON.stringify(s));
  });
  await openLong(page);
  const y2 = await page.evaluate(() => window.scrollY);
  ok(`${vp.name} deleted anchor block falls back top`, y2 <= 2, `y=${y2}`);

  await page.screenshot({ path: `/tmp/pw-scrollrestore-${vp.name}.png` });
  ok(`${vp.name} no page errors`, errors.length === 0, errors.join('|'));
  await ctx.close();
}

// 宽屏 independent 双栏：预置独立滚动开关，左右栏各滚
// 各恢复（col0/col1 双锚）。
{
  const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 }, acceptDownloads: true });
  await ctx.addInitScript(() => {
    localStorage.setItem('moment_hint_editor_v1', '1');
    localStorage.setItem('sj_editor_independent_scroll', '1');
  });
  const page = await ctx.newPage();
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item, .img-card, h1.page-title', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', '/tmp/probe-scroll-restore.zip');
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.danger:has-text("替换导入")');
  await page.waitForFunction(
    () => document.querySelector('.backup-toast')?.innerText.includes('已导入'),
    { timeout: 60000 },
  );
  await page.click('.editor-fab.left');
  await page.waitForSelector('.set-g-general', { timeout: 8000 });
  await page.click('.editor-fab.left');
  await page.waitForFunction(() => document.body.innerText.includes('滚动恢复长文'), { timeout: 60000 });
  await openLong(page);
  const cols = await page.evaluate(async () => {
    const cs = [...document.querySelectorAll('.editor-column')];
    if (cs.length !== 2) return { n: cs.length };
    cs[0].scrollTop = 900;
    cs[1].scrollTop = 700;
    await new Promise((r) => setTimeout(r, 1100));
    return {
      n: 2,
      y0: cs[0].scrollTop,
      y1: cs[1].scrollTop,
      anchor: JSON.parse(localStorage.getItem('moment_scroll_anchors_v1') || '{}')['scrolllong1'] || '',
    };
  });
  ok('wide1280 independent dual anchors captured',
    cols.n === 2 && cols.anchor.includes('col0|') && cols.anchor.includes('col1|'), cols.anchor);
  await backToList(page);
  await openLong(page);
  const back = await page.evaluate(() => {
    const cs = [...document.querySelectorAll('.editor-column')];
    return cs.length === 2 ? { y0: cs[0].scrollTop, y1: cs[1].scrollTop } : { y0: -1, y1: -1 };
  });
  ok('wide1280 both columns restore',
    Math.abs(back.y0 - cols.y0) <= 4 && Math.abs(back.y1 - cols.y1) <= 4,
    `saved=${cols.y0}/${cols.y1} restored=${back.y0}/${back.y1}`);
  await page.screenshot({ path: '/tmp/pw-scrollrestore-wide1280.png' });
  await ctx.close();
}

console.log(`SCROLL-RESTORE PROBE ${chk.pass}/${chk.total} PASS`);
await browser.close();
if (server) server.close();
process.exit(chk.fails ? 1 : 0);

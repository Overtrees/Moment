// 探针：Ctrl/Cmd+A 全选全篇（fix_web_select_all_doc，
// 用户 2026-12-22 点名双列全选只覆盖左栏、复制丢右栏）。
// 判据锁行为（真键盘路径）：宽屏双列下左栏/右栏起手
// Ctrl+A 端点恒首/末可编辑块、选区与两栏相交、Ctrl+C
// 剪贴板含两栏全文；原子隔开的混排篇全选跨原子、删除
// 原子存活；代码块内全选限本块（负对照，源码态放行
// 原生）。拖选/Shift 扩展的游程作用域由 probe_slash_
// anchor K5a 守、本探针不重复。
// 用法：node tests/probe_select_all_doc.mjs [baseURL]
import { L, baseArg, makeChecker, launchBrowser, waitSplash, zipStore } from './lib/harness.mjs';
import { enableTruth, readTruth } from './lib/truth.mjs';
const base = baseArg();
const browser = await launchBrowser();
const { ok, done } = makeChecker();

const ts = new Date().toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memo = (id, title, doc) => ({ id, title, pinned: false, createdAt: ts, updatedAt: ts, doc });
const pureDoc = [];
for (let i = 1; i <= 8; i++) {
  pureDoc.push(para('sa-p' + i,
    '第' + i + '段全选量测文本，篇幅足够让双列分界落在本篇中部。'.repeat(3)));
}
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    memo('sa-pure', '全选纯文本双列', pureDoc),
    memo('sa-mix', '全选混排原子', [
      para('sa-m1', '混排首段文字'),
      { id: 'sa-img', type: 'image', attrs: { fileId: '' }, children: [] },
      para('sa-m2', '混排图后段文字'),
      para('sa-m3', '混排末段文字'),
    ]),
    memo('sa-code', '全选代码块', [
      para('sa-c1', '代码前段文字'),
      { id: 'sa-code1', type: 'codeBlock', children: [{ text: 'const a = 1;\nconst b = 2;' }] },
      para('sa-c2', '代码后段文字'),
    ]),
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
await ctx.grantPermissions(['clipboard-read', 'clipboard-write'], { origin: new URL(base).origin });
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));
await enableTruth(ctx);

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'select_all_doc.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });

async function openMemo(id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await waitSplash(page, { anim: true });
  await page.waitForTimeout(600);
}
async function setCaret(bid, off) {
  return page.evaluate(([b, o]) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    if (!el) return false;
    const host = el.closest('[contenteditable]') || el;
    host.focus();
    const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    let n = walker.nextNode(); let acc = 0;
    while (n) {
      const len = n.textContent.length;
      if (acc + len >= o) {
        const r = document.createRange();
        r.setStart(n, o - acc); r.collapse(true);
        const s = window.getSelection();
        s.removeAllRanges(); s.addRange(r);
        return true;
      }
      acc += len; n = walker.nextNode();
    }
    return false;
  }, [bid, off]);
}
const selEnds = () => page.evaluate(() => {
  const s = window.getSelection();
  if (!s || !s.rangeCount) return null;
  const bidOf = (node) => {
    const el = node.nodeType === 1 ? node : node.parentElement;
    const b = el && el.closest ? el.closest('[data-bid]') : null;
    return b ? b.dataset.bid : null;
  };
  const r = s.getRangeAt(0);
  const cols = [...document.querySelectorAll('.editor-column')];
  return {
    a: bidOf(s.anchorNode), f: bidOf(s.focusNode), collapsed: s.isCollapsed,
    colCount: cols.length,
    hitsCols: cols.map((c) => r.intersectsNode(c)),
  };
});
async function readDoc(title) {
  const truth = await readTruth(page);
  const m = truth && truth.memos ? truth.memos.find((x) => x.title === title) : null;
  if (!m) return null;
  const textOf = (n) => (n.children || []).map((c) => c.text || '').join('');
  return m.doc.map((b) => ({ type: b.type, text: textOf(b) }));
}
async function waitDoc(title, pred, timeoutMs = 12000) {
  const t0 = Date.now();
  let d = await readDoc(title);
  while (!pred(d) && Date.now() - t0 < timeoutMs) {
    await page.waitForTimeout(250);
    d = await readDoc(title);
  }
  return d;
}

// A：纯文本双列，左栏起手 Ctrl+A 覆盖两栏 + 复制完整。
await openMemo('sa-pure');
{
  const cols = await page.evaluate(() =>
    [...document.querySelectorAll('.editor-column')].map((c) =>
      [...c.querySelectorAll('[data-bid]')].map((e) => e.dataset.bid)));
  ok('A 前置：双列在位且分界切开纯文本游程',
    cols.length === 2 && cols[0].length > 0 && cols[1].length > 0,
    JSON.stringify(cols));
  await setCaret('sa-p2', 2);
  await page.keyboard.press('Control+a');
  await page.waitForTimeout(300);
  const ends = await selEnds();
  ok('A 左栏 Ctrl+A 端点为首/末段', ends && ends.a === 'sa-p1' && ends.f === 'sa-p8',
    JSON.stringify(ends));
  ok('A 选区与两栏相交', !!ends && ends.hitsCols.length === 2 && ends.hitsCols.every(Boolean),
    JSON.stringify(ends && ends.hitsCols));
  await page.keyboard.press('Control+c');
  await page.waitForTimeout(400);
  const clip = await page.evaluate(() => navigator.clipboard.readText()).catch(() => '');
  ok('A 复制含两栏八段全文',
    [1, 2, 3, 4, 5, 6, 7, 8].every((i) => clip.includes('第' + i + '段全选量测文本')),
    'clipLen=' + clip.length);
  // B：右栏起手同样全篇（起手栏无关）。
  await setCaret('sa-p7', 2);
  await page.keyboard.press('Control+a');
  await page.waitForTimeout(300);
  const endsB = await selEnds();
  ok('B 右栏 Ctrl+A 端点为首/末段', endsB && endsB.a === 'sa-p1' && endsB.f === 'sa-p8',
    JSON.stringify(endsB));
  // C：全选删除清空全篇（只留一空段）。
  await page.keyboard.press('Backspace');
  const d = await waitDoc('全选纯文本双列',
    (x) => !!x && x.length === 1 && x[0].type === 'paragraph' && x[0].text === '');
  ok('C 全选删除清空全篇只留空段',
    !!d && d.length === 1 && d[0].text === '', JSON.stringify(d));
}

// D：混排篇全选跨原子，复制含原子两侧，删除原子存活。
await openMemo('sa-mix');
{
  await setCaret('sa-m1', 1);
  await page.keyboard.press('Control+a');
  await page.waitForTimeout(300);
  const ends = await selEnds();
  ok('D 混排 Ctrl+A 端点跨原子至末段',
    ends && ends.a === 'sa-m1' && ends.f === 'sa-m3', JSON.stringify(ends));
  await page.keyboard.press('Control+c');
  await page.waitForTimeout(400);
  const clip = await page.evaluate(() => navigator.clipboard.readText()).catch(() => '');
  ok('D 复制含原子两侧三段',
    clip.includes('混排首段文字') && clip.includes('混排图后段文字') && clip.includes('混排末段文字'),
    'clip=' + JSON.stringify(clip));
  await page.keyboard.press('Backspace');
  const d = await waitDoc('全选混排原子',
    (x) => !!x && x.some((b) => b.type === 'image')
      && x.every((b) => b.type === 'image' || b.text === ''));
  ok('D 全选删除原子存活、文本清空',
    !!d && d.some((b) => b.type === 'image')
      && d.every((b) => b.type === 'image' || b.text === ''),
    JSON.stringify(d));
}

// E（负对照）：代码块内 Ctrl+A 限本块，不扩全篇。
await openMemo('sa-code');
{
  const placed = await setCaret('sa-code1', 2);
  ok('E 前置：光标落代码块', placed);
  await page.keyboard.press('Control+a');
  await page.waitForTimeout(300);
  const ends = await selEnds();
  ok('E 代码块内全选限本块',
    ends && ends.a === 'sa-code1' && ends.f === 'sa-code1', JSON.stringify(ends));
}

await ctx.close();
await browser.close();
done('SELECT-ALL-DOC ALL PASS', (f) => 'SELECT-ALL-DOC ' + f + ' FAILURES');

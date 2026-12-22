// 探针：Ctrl/Cmd+A 全选全篇（fix_web_select_all_doc，
// 用户 2026-12-22 点名双列全选只覆盖左栏、复制丢右栏；
// 线 M 同日生产端测续报混合块篇仍只选局部）。
// 判据锁行为（真键盘路径）：宽屏双列下左栏/右栏起手
// Ctrl+A 选区覆盖全篇、与两栏相交、Ctrl+C 剪贴板含
// 两栏全文；混合块篇（表格/公式预览首块、代码、列表
// 组预览、真列表、分隔预览、图片原子）普通段/预览面
// 起手一次全篇、复制逐块完整、删除文本清空且原子存
// 活；源码态块（代码/mdsrc）单次 Ctrl+A 即全篇
// （2026-12-22 渐进两按退役，与 iOS 对齐）。拖选/Shift 扩展的游程
// 作用域由 probe_slash_anchor K5a 守、本探针不重复。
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
    memo('sa-paste', '粘贴富MD', [para('sa-paste1', '')]),
    memo('sa-face', '全选面编辑框', [
      para('sa-f1', '**面编辑首段**文字'),
      { id: 'sa-fcode', type: 'codeBlock', children: [{ text: 'const 面代码 = 1;' }] },
      para('sa-f2', '面编辑末段文字'),
    ]),
    memo('sa-mixed', '全选混合块', [
      para('sa-x-table', '| 混合表头甲 | 混合表头乙 |\n| --- | --- |\n| 混合表格甲 | 混合表格乙 |'),
      para('sa-x-p1', '混合普通首段文字'),
      para('sa-x-formula', '$$\n\\text{混合公式甲}=x^2\n$$'),
      { id: 'sa-x-code', type: 'codeBlock', children: [{ text: 'const 混合代码甲 = 1;' }] },
      para('sa-x-li1', '- 混合列表甲'),
      para('sa-x-li2', '- 混合列表乙'),
      { id: 'sa-x-list', type: 'bulleted-list', children: [
        { id: 'sa-x-ti1', type: 'list-item', children: [{ text: '混合真列表甲' }] },
        { id: 'sa-x-ti2', type: 'list-item', children: [{ text: '混合真列表乙' }] },
      ] },
      para('sa-x-divider', '---'),
      { id: 'sa-x-img', type: 'image', attrs: { fileId: '' }, children: [] },
      para('sa-x-p2', '混合普通末段文字'),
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
// 选区与逐块 DOM 面相交账：data-bid 块、data-bids 预览、
// data-wrapbid 原子逐一报 intersectsNode（全篇判据认逐块
// 相交，不认锚/焦 bid——全篇选区端点在首/末单元外侧）。
const rangeHits = () => page.evaluate(() => {
  const s = window.getSelection();
  if (!s || !s.rangeCount) return null;
  const r = s.getRangeAt(0);
  const hits = {};
  document.querySelectorAll('[data-bid], [data-bids], [data-wrapbid]').forEach((e) => {
    const id = e.dataset.bid || e.dataset.bids || e.dataset.wrapbid;
    hits[id] = r.intersectsNode(e);
  });
  return { collapsed: s.isCollapsed, hits, text: r.toString() };
});
async function readDoc(title) {
  const truth = await readTruth(page);
  const m = truth && truth.memos ? truth.memos.find((x) => x.title === title) : null;
  if (!m) return null;
  const textOf = (n) => (n.text || '') + (n.children || []).map(textOf).join('');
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
  const hitsA = await rangeHits();
  ok('A 左栏 Ctrl+A 八段逐段覆盖',
    !!hitsA && [1, 2, 3, 4, 5, 6, 7, 8].every((i) => hitsA.hits['sa-p' + i]),
    JSON.stringify(hitsA && hitsA.hits));
  ok('A 选区与两栏相交', !!ends && ends.hitsCols.length === 2 && ends.hitsCols.every(Boolean),
    JSON.stringify(ends && ends.hitsCols));
  const paintA = await page.evaluate(() => {
    const el = document.querySelector('[data-bid="sa-p1"]');
    return {
      bg: el ? getComputedStyle(el, '::selection').backgroundColor : null,
      active: document.activeElement?.className || '',
    };
  });
  ok('A 普通段 ::selection 蓝绘且宿主聚焦（云端无蓝根治）',
    !!paintA.bg && paintA.bg !== 'rgba(0, 0, 0, 0)' && paintA.bg !== 'transparent'
      && paintA.active.includes('run-host'),
    JSON.stringify(paintA));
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
  const hitsB = await rangeHits();
  ok('B 右栏 Ctrl+A 八段逐段覆盖',
    !!hitsB && [1, 2, 3, 4, 5, 6, 7, 8].every((i) => hitsB.hits['sa-p' + i]),
    JSON.stringify(hitsB && hitsB.hits));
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
  const hitsD = await rangeHits();
  ok('D 混排 Ctrl+A 跨原子逐块覆盖',
    !!hitsD && hitsD.hits['sa-m1'] && hitsD.hits['sa-img']
      && hitsD.hits['sa-m2'] && hitsD.hits['sa-m3'],
    JSON.stringify(hitsD && hitsD.hits));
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

// E（单次全篇）：代码块内一次 Ctrl+A 即全篇。
await openMemo('sa-code');
{
  const placed = await setCaret('sa-code1', 2);
  ok('E 前置：光标落代码块', placed);
  await page.keyboard.press('Control+a');
  await page.waitForTimeout(300);
  const hits = await rangeHits();
  ok('E 代码块内单次全选即全篇',
    !!hits && hits.hits['sa-c1'] && hits.hits['sa-code1'] && hits.hits['sa-c2'],
    JSON.stringify(hits && hits.hits));
  await page.keyboard.press('Control+c');
  await page.waitForTimeout(400);
  const clip = await page.evaluate(() => navigator.clipboard.readText()).catch(() => '');
  ok('E 全篇复制含代码两侧（代码换行保真）',
    clip.includes('代码前段文字') && clip.includes('const a = 1;\nconst b = 2;') && clip.includes('代码后段文字'),
    'clip=' + JSON.stringify(clip));
}

// F：混合块篇（线 M 生产端测复现面）——表格预览作首块、
// 公式/代码/列表组/真列表/分隔/图片/普通末段。普通段、
// 预览面、代码起手均单次全篇，复制逐块完整，
// 删除文本清空、图片原子存活。
await openMemo('sa-mixed');
{
  const shape = await page.evaluate(() => ({
    tableHit: !!document.querySelector('[data-bids="sa-x-table"]'),
    formulaHit: !!document.querySelector('[data-bids="sa-x-formula"]'),
    listHit: !!document.querySelector('[data-bids="sa-x-li1,sa-x-li2"]'),
    dividerHit: !!document.querySelector('[data-bids="sa-x-divider"]'),
    code: !!document.querySelector('[data-bid="sa-x-code"]'),
    img: !!document.querySelector('[data-wrapbid="sa-x-img"]'),
  }));
  ok('F 前置：混合块形态在位（预览/代码/原子）',
    shape.tableHit && shape.formulaHit && shape.listHit && shape.dividerHit && shape.code && shape.img,
    JSON.stringify(shape));
  const allIds = ['sa-x-table', 'sa-x-p1', 'sa-x-formula', 'sa-x-code',
    'sa-x-li1,sa-x-li2', 'sa-x-ti1', 'sa-x-ti2', 'sa-x-divider', 'sa-x-img', 'sa-x-p2'];
  await setCaret('sa-x-p1', 1);
  await page.keyboard.press('Control+a');
  await page.waitForTimeout(300);
  let hits = await rangeHits();
  ok('F 普通段起手 Ctrl+A 逐块全覆盖',
    !!hits && allIds.every((id) => hits.hits[id]),
    JSON.stringify(hits && hits.hits));
  // 绘制面断言（生产分叉根治）：Range 相交不等于高亮绘制，
  // 原子/预览块常态 user-select:none 时浏览器不绘。选区在
  // 场须放开 text，收起后恢复 none（负对照）。
  const paint = await page.evaluate(() => {
    const us = (sel) => {
      const e = document.querySelector(sel);
      return e ? getComputedStyle(e).userSelect : null;
    };
    return {
      cls: document.querySelector('.editor-body')?.classList.contains('mn-doc-selected'),
      table: us('[data-bids="sa-x-table"]'),
      formula: us('[data-bids="sa-x-formula"]'),
      img: us('[data-wrapbid="sa-x-img"]'),
    };
  });
  ok('F 全选绘制面放开（原子/预览 user-select=text）',
    paint.cls && paint.table === 'text' && paint.formula === 'text' && paint.img === 'text',
    JSON.stringify(paint));
  await page.keyboard.press('Control+c');
  await page.waitForTimeout(400);
  let clip = await page.evaluate(() => navigator.clipboard.readText()).catch(() => '');
  const marks = ['混合表格甲', '混合普通首段文字', '混合公式甲', '混合代码甲',
    '混合列表甲', '混合列表乙', '混合真列表甲', '混合真列表乙', '---', '混合普通末段文字'];
  ok('F 复制逐块完整（表/公式/代码/列表/分隔/普通）',
    marks.every((m) => clip.includes(m)), 'clip=' + JSON.stringify(clip));
  // 代码起手单次即全篇（渐进退役）。
  await setCaret('sa-x-code', 2);
  await page.keyboard.press('Control+a');
  await page.waitForTimeout(300);
  hits = await rangeHits();
  ok('F 代码内单次全选即全篇逐块覆盖',
    !!hits && allIds.every((id) => hits.hits[id]),
    JSON.stringify(hits && hits.hits));
  // 预览面聚焦起手：一次全篇 + 复制/删除守卫可达。
  await page.evaluate(() => {
    const hit = document.querySelector('[data-bids="sa-x-table"]');
    if (hit) hit.focus();
  });
  await page.keyboard.press('Control+a');
  await page.waitForTimeout(300);
  hits = await rangeHits();
  ok('F 预览面起手 Ctrl+A 全篇',
    !!hits && allIds.every((id) => hits.hits[id]),
    JSON.stringify(hits && hits.hits));
  await page.keyboard.press('Control+c');
  await page.waitForTimeout(400);
  clip = await page.evaluate(() => navigator.clipboard.readText()).catch(() => '');
  ok('F 预览面起手复制完整',
    marks.every((m) => clip.includes(m)), 'clip=' + JSON.stringify(clip));
  await page.keyboard.press('Backspace');
  const d = await waitDoc('全选混合块',
    (x) => !!x && x.some((b) => b.type === 'image')
      && x.every((b) => b.type === 'image' || b.text === ''));
  ok('F 全选删除文本清空、图片原子存活',
    !!d && d.some((b) => b.type === 'image')
      && d.every((b) => b.type === 'image' || b.text === ''),
    JSON.stringify(d));
  await page.waitForTimeout(300);
  const paintOff = await page.evaluate(() =>
    document.querySelector('.editor-body')?.classList.contains('mn-doc-selected'));
  ok('F 负对照：选区收起后绘制面恢复常态', paintOff === false, String(paintOff));
}

// G：行内面编辑框内单次 Ctrl+A 全篇（2026-12-22 生产
// 复测：点加粗面开 textarea 编辑框，框内全选只选框内文）。
await openMemo('sa-face');
{
  await page.click('strong:has-text("面编辑首段")');
  await page.waitForSelector('textarea.mn-atom-editor', { timeout: 8000 });
  await page.keyboard.press('Control+a');
  await page.waitForTimeout(400);
  const hits = await rangeHits();
  const panelGone = await page.evaluate(() => !document.querySelector('textarea.mn-atom-editor'));
  ok('G 面编辑框内单次 Ctrl+A 全篇且关框',
    panelGone && !!hits && hits.hits['sa-f1'] && hits.hits['sa-fcode'] && hits.hits['sa-f2'],
    JSON.stringify({ panelGone, hits: hits && hits.hits }));
}

// H：新建篇粘贴富 MD（云端实跑错乱根治）：围栏/表格/
// 公式/标注多行构造整组落块，字面量不残留、序不移位。
await openMemo('sa-paste');
{
  await setCaret('sa-paste1', 0);
  const md = '# 粘贴标题\n\n```js\nconst 甲 = 1;\nconst 乙 = 2;\n```\n\n'
    + '| 表甲 | 表乙 |\n| --- | --- |\n| 一 | 二 |\n\n$$\nx^2\n$$\n\n'
    + '> [!NOTE]\n> 标注正文\n\n- 列表甲\n- 列表乙\n\n结尾段落。';
  await page.evaluate(async (t) => { await navigator.clipboard.writeText(t); }, md);
  await page.keyboard.press('Control+v');
  await page.waitForTimeout(1200);
  const body = await page.evaluate(() =>
    document.querySelector('.editor-body')?.innerText || '');
  const d = await waitDoc('粘贴富MD', (x) => !!x && x.length >= 8);
  const texts = (d || []).map((b) => b.text);
  ok('H 富MD粘贴构造整组（围栏/表格/公式/标注单块源码）',
    texts.some((t) => t.includes('```js') && t.includes('const 乙'))
      && texts.some((t) => t.includes('| 表甲') && t.includes('| 一'))
      && texts.some((t) => t.includes('$$') && t.includes('x^2'))
      && texts.some((t) => t.includes('[!NOTE]') && t.includes('标注正文')),
    JSON.stringify(texts));
  ok('H 富MD粘贴渲染无字面残留且序保真',
    body.includes('粘贴标题') && body.includes('const 甲') && body.includes('表甲')
      && body.includes('标注正文') && body.includes('列表甲') && body.includes('结尾段落')
      && !body.includes('```') && !body.includes('| ---')
      && body.indexOf('粘贴标题') < body.indexOf('const 甲')
      && body.indexOf('const 甲') < body.indexOf('表甲')
      && body.indexOf('表甲') < body.indexOf('标注正文')
      && body.indexOf('标注正文') < body.indexOf('结尾段落'),
    JSON.stringify(body.slice(0, 300)));
}

await ctx.close();
await browser.close();
done('SELECT-ALL-DOC ALL PASS', (f) => 'SELECT-ALL-DOC ' + f + ' FAILURES');

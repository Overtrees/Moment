// 探针：全选/拖选后离开零副作用（线 L，生产端测
// 2026-12-22《使用指南》全选离开后文字错序、撤销灰）。
// 定因：MD 双态预览面（.md-hit）旧分类 composite，桌面
// 鼠标在预览文上拖选时移动 ≥6px 即拾起首块重排落盘，
// 选区未成块序已改；离开重开错序、新会话撤销栈空。
// 判据锁行为（真鼠标/真键盘）：①指南双列拖选 dg1→dg13
// 成选区含两栏文、离开返回回看块序与文本逐字不变；
// ②预览面静止 hold 拾起排序仍可用且同会话撤销恢复
// （长按排序不回归）；③纯文本双列真编辑后 Ctrl+A 全选
// +塌缩离开选区，撤销栈不被无编辑动作清空（Ctrl+Z 仍
// 撤销真编辑）；④混排篇 Ctrl+A 后返回离开、重开内容
// 逐字不变。
// 用法：node tests/probe_preview_drag_select.mjs [baseURL]
import { L, baseArg, makeChecker, launchBrowser, waitSplash, zipStore } from './lib/harness.mjs';
import { enableTruth, readTruth } from './lib/truth.mjs';
const base = baseArg();
const browser = await launchBrowser();
const { ok, done } = makeChecker();
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
await enableTruth(ctx);
const page = await ctx.newPage();
page.on('pageerror', (e) => L('PAGEERROR', String(e).slice(0, 200)));

async function docOf(id) {
  const t = await readTruth(page);
  const m = t && t.memos ? t.memos.find((x) => x.id === id) : null;
  if (!m) return null;
  // 开篇归一 bool 粗体折字面 **（inline normalize）与
  // 本探针判据无关，剥除后比对块序与正文逐字。
  return m.doc.map((b) => b.id + ':' + b.type + ':'
    + (b.children || []).map((c) => c.text || '').join('').replace(/\*\*/g, ''));
}
async function openMemo(id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForTimeout(3200);
  await page.evaluate(() => {
    const b = [...document.querySelectorAll('button')]
      .find((x) => x.innerText.includes('知道了'));
    if (b) b.click();
  });
  await page.waitForTimeout(300);
}
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.waitForTimeout(500);

// A：指南拖选全篇 → 离开 → 回看不变。
await openMemo('demo_guide');
{
  const before = await docOf('demo_guide');
  const a = await page.locator('.md-hit[data-bids="dg1"]').boundingBox();
  const b = await page.locator('.md-hit[data-bids="dg13"]').boundingBox();
  ok('A 前置：指南双列预览面在位', !!a && !!b && b.x > a.x,
    JSON.stringify({ a: a && [a.x, a.y], b: b && [b.x, b.y] }));
  await page.mouse.move(a.x + 5, a.y + 8);
  await page.mouse.down();
  await page.mouse.move(b.x + b.width - 5, b.y + 8, { steps: 30 });
  await page.mouse.up();
  await page.waitForTimeout(700);
  const sel = await page.evaluate(() => {
    const s = window.getSelection();
    return { collapsed: s.isCollapsed, text: s.toString() };
  });
  ok('A 拖选成选区且含两栏文', !sel.collapsed
    && sel.text.includes('左滑一行') && sel.text.includes('搜索与备份'),
    'selLen=' + sel.text.length);
  const mid = await docOf('demo_guide');
  ok('A 拖选本身零写入（块序文本不变）',
    JSON.stringify(mid) === JSON.stringify(before));
  await page.click('button.editor-fab.left');
  await page.waitForTimeout(1500);
  await openMemo('demo_guide');
  const after = await docOf('demo_guide');
  ok('A 离开回看逐字不变', JSON.stringify(after) === JSON.stringify(before),
    JSON.stringify(after && after.map((x) => x.split(':')[0])));
}

// B：预览面 hold 拾起排序仍可用 + 同会话撤销恢复。
{
  const before = await docOf('demo_guide');
  const a = await page.locator('.md-hit[data-bids="dg2"]').boundingBox();
  const b = await page.locator('.md-hit[data-bids="dg5"]').boundingBox();
  await page.mouse.move(a.x + a.width / 2, a.y + a.height / 2);
  await page.mouse.down();
  await page.waitForTimeout(500); // 静止 hold 拾起（文本面口径）
  await page.mouse.move(b.x + b.width / 2, b.y + b.height - 3, { steps: 16 });
  await page.waitForTimeout(300);
  await page.mouse.up();
  await page.waitForTimeout(1200);
  const moved = await docOf('demo_guide');
  ok('B hold 拾起排序生效（dg2 移位）',
    JSON.stringify(moved) !== JSON.stringify(before)
    && moved[0].startsWith('dg1:') && !moved[1].startsWith('dg2:'),
    JSON.stringify(moved && moved.map((x) => x.split(':')[0])));
  // hold 落点在粗体面会开行内面编辑浮层（textarea 截获
  // Ctrl+Z 原生撤销），撤销走菜单真路径（用户面）。
  await page.keyboard.press('Escape');
  await page.waitForTimeout(400);
  await page.click('button.editor-fab.right');
  await page.waitForTimeout(700);
  await page.evaluate(() => {
    const row = [...document.querySelectorAll('*')]
      .find((e) => e.children.length === 0 && e.innerText === '撤销');
    if (row) (row.closest('[class]') || row).click();
    if (row && row.parentElement) row.parentElement.click();
  });
  await page.waitForTimeout(1200);
  const undone = await docOf('demo_guide');
  ok('B 同会话撤销恢复原序',
    JSON.stringify(undone) === JSON.stringify(before),
    JSON.stringify(undone && undone.map((x) => x.split(':')[0])));
}

// C/D：夹具纯文本双列 + 混排篇。
const ts = new Date().toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memo = (id, title, doc) => ({ id, title, pinned: false, createdAt: ts, updatedAt: ts, doc });
const pure = [];
for (let i = 1; i <= 8; i++) {
  pure.push(para('lp' + i, '第' + i + '段离开完整性量测文本，篇幅足够让双列分界落在本篇中部。'.repeat(3)));
}
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    memo('l-pure', '离开完整性纯文本', pure),
    memo('l-mix', '离开完整性混排', [
      para('lm1', '混排首段文字'),
      { id: 'lmimg', type: 'image', attrs: { fileId: '' }, children: [] },
      para('lm2', '## 标题段'),
      para('lm3', '- [ ] 待办段'),
      para('lm4', '普通段四'),
      para('lm5', '> 引用段'),
      para('lm6', '普通段六末'),
    ]),
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'leave_integrity.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });

// C：真编辑 → Ctrl+A → 塌缩 → Ctrl+Z 仍撤销真编辑。
await openMemo('l-pure');
{
  const before = await docOf('l-pure');
  await page.click('[data-bid="lp2"]');
  await page.waitForTimeout(500);
  await page.keyboard.press('End');
  await page.keyboard.type('X');
  await page.waitForTimeout(900);
  const edited = await docOf('l-pure');
  ok('C 前置：真编辑落盘', JSON.stringify(edited) !== JSON.stringify(before));
  await page.keyboard.press('Control+a');
  await page.waitForTimeout(400);
  // 跨宿主选区 toString 被浏览器剪到锚宿主段，范围判据
  // 认 Range 与两栏相交（同 probe_select_all_doc 口径）。
  const sel = await page.evaluate(() => {
    const s = window.getSelection();
    const r = s.rangeCount ? s.getRangeAt(0) : null;
    const cols = [...document.querySelectorAll('.editor-column')];
    return { collapsed: s.isCollapsed,
      hits: r ? cols.map((c) => r.intersectsNode(c)) : [] };
  });
  ok('C Ctrl+A 全选与两栏相交',
    !sel.collapsed && sel.hits.length === 2 && sel.hits.every(Boolean),
    JSON.stringify(sel));
  await page.keyboard.press('ArrowRight'); // 塌缩选区（无编辑离开）
  await page.waitForTimeout(400);
  const afterSel = await docOf('l-pure');
  ok('C 全选+塌缩零写入', JSON.stringify(afterSel) === JSON.stringify(edited));
  await page.keyboard.press('Control+z');
  await page.waitForTimeout(1200);
  const undone = await docOf('l-pure');
  ok('C 撤销栈未被全选清空（撤销真编辑）',
    JSON.stringify(undone) === JSON.stringify(before),
    JSON.stringify(undone && undone[1]));
}

// D：混排篇 Ctrl+A → 返回离开 → 重开逐字不变。
await openMemo('l-mix');
// 打开物化尾随空段先沉降一轮（开篇基础设施、非全选
// 写入），沉降后取基线再判全选离开零副作用。
await page.click('button.editor-fab.left');
await page.waitForTimeout(1500);
await openMemo('l-mix');
{
  const before = await docOf('l-mix');
  await page.click('[data-bid="lm1"]');
  await page.waitForTimeout(500);
  await page.keyboard.press('Control+a');
  await page.waitForTimeout(400);
  await page.click('button.editor-fab.left');
  await page.waitForTimeout(1500);
  const mid = await docOf('l-mix');
  ok('D 混排全选离开零写入（原子/预览块序不变）',
    JSON.stringify(mid) === JSON.stringify(before),
    JSON.stringify(mid && mid.map((x) => x.split(':')[0])));
  await openMemo('l-mix');
  const after = await docOf('l-mix');
  ok('D 混排重开逐字不变', JSON.stringify(after) === JSON.stringify(before));
}

await ctx.close();
await browser.close();
done('PREVIEW-DRAG-SELECT ALL PASS', (f) => 'PREVIEW-DRAG-SELECT ' + f + ' FAILURES');

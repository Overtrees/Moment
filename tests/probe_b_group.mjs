// 探针（批 4 B 组余项）：B-14 占位符空判定 / B-3 空块退格停
// 段首 / B-7 撤销带 layout 快照。各段判据独立，任一红整
// 文件非零退出。Chromium 口径。用法：node probe_b_group.mjs [base]
import { L, baseArg, makeChecker, launchBrowser, mobilePage, waitSplash, zipStore } from './lib/harness.mjs';
import { enableTruth, readTruth } from './lib/truth.mjs';
const base = baseArg();
const browser = await launchBrowser();
const { ok, done } = makeChecker();

const ts = new Date().toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memo = (id, title, doc, extra = {}) => ({ id, title, pinned: false, createdAt: ts, updatedAt: ts, doc, ...extra });
const img = (id) => ({ id, type: 'image', attrs: { fileId: '' }, children: [] });
const div = (id) => ({ id, type: 'divider', children: [] });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    memo('pb-space', 'B14纯空格段', [para('pbs-1', ' ')]),
    memo('pb-empty', 'B14真空段', [para('pbe-1', '')]),
    memo('pb3-skip', 'B3越原子块', [para('pb3-t', '文本甲'), img('pb3-i'), para('pb3-e', '')]),
    memo('pb3-multi', 'B3越连续原子块', [para('pb3m-t', '甲乙'), img('pb3m-i'), div('pb3m-d'), para('pb3m-e', '')]),
    memo('pb3-keep', 'B3只有原子块', [img('pb3k-i'), para('pb3k-e', '')]),
    // p6 为图卡块：文本拾起已删（§134），跨栏拖拽认卡块拾起
    memo('pb7', 'B7双栏撤销', [...['一', '二', '三', '四', '五'].map((t, i) => para('pb7-p' + (i + 1), '段落' + t)), img('pb7-p6')],
      { layout: { version: 1, mode: 'independent', left: ['pb7-p1', 'pb7-p2', 'pb7-p3'], right: ['pb7-p4', 'pb7-p5', 'pb7-p6'] } }),
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

async function importFixture(page) {
  await page.goto(base, { waitUntil: 'load' });
  await page.waitForSelector('.list-item', { timeout: 20000 });
  await page.$eval('h1.page-title', (e) => e.click());
  await page.waitForSelector('.page-content', { timeout: 8000 });
  await page.click('.set-row:has-text("备份与恢复")');
  await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
  await page.setInputFiles('#file-import', { name: 'b_group.zip', mimeType: 'application/zip', buffer: fixtureZip });
  await page.waitForSelector('.backup-modal', { timeout: 8000 });
  await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
  await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
}
function openMemoOn(page) {
  return async (id) => {
    await page.goto(base + '?open=' + id, { waitUntil: 'load' });
    await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
    // 就绪门（2026-12-06 普查补全，定因见
    // docs/reports/probe_drift_rootfix_20261206.md）：原固定
    // 700ms 落在 #mn-splash 覆盖窗内时，后续裸 mouse 拖拽
    // （mouseDragText 跨栏拖拽等）的按下被覆盖层吞（与
    await waitSplash(page, { anim: true });
  };
}

// 批 12 手势提示条预置（非首访口径，同链尾治理）：避免遮挡底部点按目标
const { ctx, page } = await mobilePage(browser, { init: [() => { try { localStorage.setItem('moment_hint_editor_v1', '1'); } catch (e) {} }], pageerror: 'log200' });
await enableTruth(ctx);
await importFixture(page);
const openMemo = openMemoOn(page);

// ---------- B-14 占位符空判定（原版只看首子节点 text 真值） ----------
{
  await openMemo('pb-space');
  const cls = await page.evaluate(() => document.querySelector('.editor-body')?.className || '');
  ok('B-14 纯空格单段不显占位（首子节点 text 为真值）', !cls.includes('show-placeholder'), cls);
  await openMemo('pb-empty');
  const cls2 = await page.evaluate(() => document.querySelector('.editor-body')?.className || '');
  ok('B-14 真空单段显占位（对照）', cls2.includes('show-placeholder'), cls2);
}

async function readDoc(id) {
  // 真值通道 __mnTruth（纯 SQLite 后 IDB 镜像停更，原 memos 店单篇直读改判至此）
  const truth = await readTruth(page);
  const m = ((truth && truth.memos) || []).find((x) => x.id === id);
  return m ? m.doc.map((b) => b.type) : null;
}
// 落定轮询：只认落定值（保存串行队列/动画未落定时固定
// sleep 会量到中间态——B-3 退格后 500ms 读 IDB 在本机
// 负载下两跑均读到未落盘旧 doc、等 3s 即绿，2026-12-07
// 实测）。轮询至期望成立或超时，超时返回末值照常判红。
async function settle(read, pred, timeoutMs = 6000) {
  const t0 = Date.now();
  let v = await read();
  while (!pred(v) && Date.now() - t0 < timeoutMs) {
    await new Promise((r) => setTimeout(r, 150));
    v = await read();
  }
  return v;
}
async function caretIn(bid) {
  return page.evaluate((b) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    const s = window.getSelection();
    if (!el || !s.rangeCount) return -1;
    const r = s.getRangeAt(0);
    if (!el.contains(r.startContainer)) return -1;
    const pre = document.createRange(); pre.selectNodeContents(el); pre.setEnd(r.startContainer, r.startOffset);
    return pre.toString().length;
  }, bid);
}
async function focusBlockEnd(bid) {
  await page.evaluate((b) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    el.focus();
    const r = document.createRange(); r.selectNodeContents(el); r.collapse(false);
    const s = window.getSelection(); s.removeAllRanges(); s.addRange(r);
  }, bid);
  await page.waitForTimeout(250);
}

// ---------- B-3 空块退格停段首（2026-12-24 删除边界
// 与 iOS 226 同步 §137：不删空段、不越原子块、光标不动） ----------
{
  await openMemo('pb3-skip');
  await focusBlockEnd('pb3-e');
  await page.keyboard.press('Backspace');
  await page.waitForTimeout(500);
  ok('B-3 [文本][图][空段] 退格后空段与图都保留', JSON.stringify(await readDoc('pb3-skip')) === JSON.stringify(['paragraph', 'image', 'paragraph']), JSON.stringify(await readDoc('pb3-skip')));
  ok('B-3 光标停空段段首', (await caretIn('pb3-e')) === 0, String(await caretIn('pb3-e')));
  await openMemo('pb3-multi');
  await focusBlockEnd('pb3m-e');
  await page.keyboard.press('Backspace');
  await page.waitForTimeout(500);
  ok('B-3 连续原子块（图+分割线）不越过、空段保留', JSON.stringify(await readDoc('pb3-multi')) === JSON.stringify(['paragraph', 'image', 'divider', 'paragraph']), JSON.stringify(await readDoc('pb3-multi')));
  ok('B-3 光标停空段段首（连续原子）', (await caretIn('pb3m-e')) === 0, String(await caretIn('pb3m-e')));
  await openMemo('pb3-keep');
  await focusBlockEnd('pb3k-e');
  await page.keyboard.press('Backspace');
  await page.waitForTimeout(500);
  ok('B-3 前面只有原子块时保留空段（原版 preventDefault 口径）', JSON.stringify(await readDoc('pb3-keep')) === JSON.stringify(['image', 'paragraph']), JSON.stringify(await readDoc('pb3-keep')));
  ok('B-3 保留时光标仍在空段', (await caretIn('pb3k-e')) === 0, String(await caretIn('pb3k-e')));
}

// ---------- B-7 撤销带 layout 快照（跨栏移动后撤销，栏分布回操作前） ----------
const eq = (a, b) => JSON.stringify(a) === JSON.stringify(b);
async function readMemoById(page, id) {
  // 真值通道 __mnTruth（同 readDoc 口径）
  const truth = await readTruth(page);
  const m = ((truth && truth.memos) || []).find((x) => x.id === id);
  return m ? { ids: m.doc.map((b) => String(b.id)), layout: m.layout || null } : null;
}
async function domUnits(page) {
  return page.evaluate(() => {
    const body = document.querySelector('.editor-body');
    const out = { left: [], right: [], all: [] };
    const bidsOf = (el) => {
      const multi = el.getAttribute('data-bids');
      if (multi) return multi.split(',').filter(Boolean);
      const own = el.getAttribute('data-bid') || el.getAttribute('data-wrapbid');
      if (own) return [own];
      const inner = el.querySelector('[data-bid]');
      return inner ? [inner.getAttribute('data-bid')] : null;
    };
    const collect = (parent, arr) => {
      for (const child of parent.children) {
        if (child.classList?.contains('editor-column')) continue;
        // S2 游程宿主展开为段落单元（与桥 allUnits 同口径）：
        // .run-host 本体不是单元、无 data-bids，其直子段落
        // 各为一单元。旧量法把宿主当一个单元、bidsOf 只取
        // 首个内嵌 [data-bid]，左栏只量到 pb7-p1、右栏只
        // 量到 pb7-p4，拖拽目标 p6 亦无从定位（B-7 存量
        // 红 9 定因，2026-12-07；产品 DOM 栏序本身无误）。
        if (child.classList?.contains('run-host')) { collect(child, arr); continue; }
        const b = bidsOf(child);
        if (b) { arr.push(...b); out.all.push(...b); }
      }
    };
    const cols = body.querySelectorAll('.editor-column');
    if (cols.length === 2) { collect(cols[0], out.left); collect(cols[1], out.right); }
    else collect(body, out.left);
    return out;
  });
}
async function unitRect(page, bid) {
  return page.evaluate((b) => {
    const body = document.querySelector('.editor-body');
    const units = [];
    const walk = (parent) => {
      for (const child of parent.children) {
        if (child.classList?.contains('editor-column')) { walk(child); continue; }
        // 同 domUnits：run-host 展开为段落单元，矩形取段落
        // 本体（拖拽拾起/落点按段落计，非整宿主）。
        if (child.classList?.contains('run-host')) { walk(child); continue; }
        units.push(child);
      }
    };
    walk(body);
    const el = units.find((u) => {
      const multi = u.getAttribute('data-bids');
      if (multi) return multi.split(',').includes(b);
      const own = u.getAttribute('data-bid') || u.getAttribute('data-wrapbid');
      if (own) return own === b;
      return u.querySelector('[data-bid]')?.getAttribute('data-bid') === b;
    });
    if (!el) return null;
    const r = el.getBoundingClientRect();
    return { x: r.x, y: r.y, w: r.width, h: r.height, cx: r.x + r.width / 2, cy: r.y + r.height / 2, top: r.top, bottom: r.bottom };
  }, bid);
}
async function mouseDragText(page, fromBid, toBid, toHalf) {
  const from = await unitRect(page, fromBid);
  const to = await unitRect(page, toBid);
  if (!from || !to) return false;
  const targetY = toHalf === 'top' ? to.top + 3 : to.bottom - 3;
  // 内容坐标锚（线 AV 同型）：落点槽位由指针内容坐标决
  // 定，终点落入边缘自动滚动带时固定视口 Y 会随滚动漂
  // 移槽位；终段伺服钉回目标内容坐标再松手。
  const scrollSumOf = () => page.evaluate((b) => {
    const body = document.querySelector('.editor-body');
    const el = body?.querySelector(`[data-bid="${b}"], [data-wrapbid="${b}"]`);
    const col = el?.closest('.editor-column');
    return window.scrollY + (body?.scrollTop || 0) + (col?.scrollTop || 0);
  }, toBid);
  const contentY = targetY + (await scrollSumOf());
  await page.mouse.move(from.cx, from.cy);
  await page.mouse.down();
  await page.waitForTimeout(380); // 文本块桌面拾起 hold 280ms
  const steps = 14;
  for (let i = 1; i <= steps; i++) {
    await page.mouse.move(from.cx + (to.cx - from.cx) * (i / steps), from.cy + (targetY - from.cy) * (i / steps));
    await page.waitForTimeout(30);
  }
  for (let i = 0; i < 10; i++) {
    await page.mouse.move(to.cx, contentY - (await scrollSumOf()));
    await page.waitForTimeout(40);
  }
  await page.mouse.up();
  await page.waitForTimeout(900);
  return true;
}
{
  const { ctx: ctx2, page: p2 } = await mobilePage(browser, { ctx: { viewport: { width: 1280, height: 800 } }, init: [() => { try { localStorage.setItem('moment_hint_editor_v1', '1'); } catch (e) {} }], pageerror: (e) => L('PAGEERROR(b7)', String(e).slice(0, 200)) });
  await enableTruth(ctx2);
  await importFixture(p2);
  const open7 = openMemoOn(p2);
  await open7('pb7');
  const L0 = ['pb7-p1', 'pb7-p2', 'pb7-p3'];
  const R0 = ['pb7-p4', 'pb7-p5', 'pb7-p6'];
  // 图卡文末物化尾随空段：doc/DOM 序认前缀、锚成员认全等
  const eqPre = (a, b) => Array.isArray(a) && eq(a.slice(0, b.length), b);
  const dom0 = await domUnits(p2);
  ok('B-7 初始左栏 = 锚 left', eq(dom0.left, L0), dom0.left.join(','));
  ok('B-7 初始右栏 = 锚 right', eqPre(dom0.right, R0), dom0.right.join(','));
  // 跨栏拖拽：右栏末块 p6 拖到左栏首块 p1 之前（doc 序与锚成员同时变）
  ok('B-7 跨栏拖拽执行', await mouseDragText(p2, 'pb7-p6', 'pb7-p1', 'top'));
  const mMove = await settle(() => readMemoById(p2, 'pb7'), (v) => eqPre(v?.ids, ['pb7-p6', 'pb7-p1', 'pb7-p2', 'pb7-p3', 'pb7-p4', 'pb7-p5']) && eq(v?.layout?.left, ['pb7-p6', 'pb7-p1', 'pb7-p2']));
  ok('B-7 拖后 doc 序', eqPre(mMove.ids, ['pb7-p6', 'pb7-p1', 'pb7-p2', 'pb7-p3', 'pb7-p4', 'pb7-p5']), mMove.ids.join(','));
  ok('B-7 拖后锚 left 按原分界块数重写', eq(mMove.layout?.left, ['pb7-p6', 'pb7-p1', 'pb7-p2']), (mMove.layout?.left || []).join(','));
  const domMove = await settle(() => domUnits(p2), (v) => eq(v.left, mMove.layout?.left));
  ok('B-7 拖后 DOM 左栏 == 锚 left', eq(domMove.left, mMove.layout?.left), domMove.left.join(','));
  // 撤销：doc 与 layout 必须一并回到拖前
  const uPt = await unitRect(p2, 'pb7-p1');
  await p2.mouse.click(uPt.cx, uPt.cy);
  await p2.waitForTimeout(300);
  await p2.keyboard.press('Control+z');
  const mUndo = await settle(() => readMemoById(p2, 'pb7'), (v) => eqPre(v?.ids, [...L0, ...R0]) && eq(v?.layout?.left, L0) && eq(v?.layout?.right, R0));
  ok('B-7 撤销后 doc 序回拖前', eqPre(mUndo.ids, [...L0, ...R0]), mUndo.ids.join(','));
  ok('B-7 撤销后锚 left 回拖前（layout 随历史回退）', eq(mUndo.layout?.left, L0), (mUndo.layout?.left || []).join(','));
  ok('B-7 撤销后锚 right 回拖前', eq(mUndo.layout?.right, R0), (mUndo.layout?.right || []).join(','));
  const domUndo = await settle(() => domUnits(p2), (v) => eq(v.left, L0) && eqPre(v.right, R0));
  ok('B-7 撤销后 DOM 左栏回拖前', eq(domUndo.left, L0), domUndo.left.join(','));
  ok('B-7 撤销后 DOM 右栏回拖前', eqPre(domUndo.right, R0), domUndo.right.join(','));
  // 重做：doc 与 layout 一并回到拖后
  await p2.keyboard.press('Control+y');
  const mRedo = await settle(() => readMemoById(p2, 'pb7'), (v) => eq(v?.ids, mMove.ids) && eq(v?.layout?.left, mMove.layout?.left));
  ok('B-7 重做后 doc 序回拖后', eq(mRedo.ids, mMove.ids), mRedo.ids.join(','));
  ok('B-7 重做后锚 left 回拖后', eq(mRedo.layout?.left, mMove.layout?.left), (mRedo.layout?.left || []).join(','));
  const domRedo = await settle(() => domUnits(p2), (v) => eq(v.left, mMove.layout?.left));
  ok('B-7 重做后 DOM 左栏回拖后', eq(domRedo.left, mMove.layout?.left), domRedo.left.join(','));
  await ctx2.close();
}

await browser.close();
done('ALL PASS', (f) => `${f} FAILURES`);

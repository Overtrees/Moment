// 专用探针：MD 预览点按落点映射（线 X 项5）+
// 标量/UTF-16 折算（项3）。判据：渲染段带
// data-src-start/end（UTF-16 口径，ZWJ 前缀负对照
// 标量值必红）；真 pointer 点按预览段中字 → 源码
// 编辑态选区偏移 = 被点字源偏移 ±0（中部 tap 负
// 对照 ≠ 段尾）；代码行点按落行列位；对账失败
// （转义文）回落段尾。落点认选区实测，不认日志
// 自述（diag src=enter 仅作旁证一格）。
// 用法：node probe_md_preview_caret.mjs [base]
import { baseArg, makeChecker, launchBrowser, mobilePage, zipStore, diagHas, waitSplash } from './lib/harness.mjs';

const base = baseArg();
const browser = await launchBrowser();
const { ok, done } = makeChecker();

const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, title, doc) => ({ id, title, pinned: false, createdAt: TS, updatedAt: TS, doc });
const FIXTURE = [
  memoOf('pc-main', '预览落点篇', [
    para('pc-anchor', '上行对照'),
    para('pc-plain', '**粗**甲乙丙丁戊'),
    para('pc-code', '```\nlet a = 1;\nlet b = 2;\n```'),
    para('pc-fallback', 'a\\&b 尾 **粗**'),
    para('pc-zwj', '👨‍👩‍👧**b** 尾'),
    para('pc-below', '下行对照'),
  ]),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const { page } = await mobilePage(browser, { init: ['hint'], pageerror: 'log160' });
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await waitSplash(page);
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
// 开屏层偶发拦截命中测试（splash svg 驻留期），
// DOM 直点与 h1 同口径、真 pointer 面在点按脸部。
await page.$eval('.set-row:has-text("备份与恢复")', (e) => e.click());
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'md_preview_caret_fixture.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.$eval('.backup-modal .backup-btn.secondary:has-text("替换导入")', (e) => e.click());
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });
ok('夹具导入成功', true);

await page.goto(base + '?open=pc-main', { waitUntil: 'load' });
await page.waitForSelector('.editor-body .md-hit', { timeout: 15000 });
// 开屏驻留期（品牌地板 1.5s）覆层拦截命中测试：真
// pointer 点按须等开屏退场（与真用户路径同口径，
// 线 T 定因：新戳启动快、700ms 定时点按落驻留窗）。
await waitSplash(page, { swallow: false });
await page.waitForTimeout(700);

// ---------- 标注面：data-src 区间（UTF-16 口径） ----------
const ann = await page.evaluate(() => {
  const pick = (bids, sel) => {
    const h = document.querySelector(`.md-hit[data-bids="${bids}"]`);
    if (!h) return null;
    const el = h.querySelector(sel);
    if (!el) return null;
    return { text: el.textContent, s: el.dataset.srcStart ?? null, e: el.dataset.srcEnd ?? null };
  };
  const spansOf = (bids) => {
    const h = document.querySelector(`.md-hit[data-bids="${bids}"]`);
    if (!h) return [];
    return [...h.querySelectorAll('[data-src-start]')].map((el) => ({
      text: el.textContent, s: el.dataset.srcStart, e: el.dataset.srcEnd,
    }));
  };
  return {
    plain: spansOf('pc-plain'),
    zwj: spansOf('pc-zwj'),
    code: pick('pc-code', 'pre'),
    fallback: spansOf('pc-fallback'),
  };
});
const plainTail = ann.plain.find((x) => x.text === '甲乙丙丁戊');
ok('普通文段标注 [5,10)（UTF-16）', plainTail?.s === '5' && plainTail?.e === '10', JSON.stringify(ann.plain));
const boldInner = ann.plain.find((x) => x.text === '粗');
ok('粗体内文标注 [2,3)', boldInner?.s === '2' && boldInner?.e === '3', JSON.stringify(ann.plain));
const zwjB = ann.zwj.find((x) => x.text === 'b');
ok('ZWJ 前缀 b 标注 [10,11)（负对照标量 7 必红）',
  zwjB?.s === '10' && zwjB?.e === '11' && zwjB?.s !== '7', JSON.stringify(ann.zwj));
ok('代码块 pre 标注 [4,25)', ann.code?.s === '4' && ann.code?.e === '25', JSON.stringify(ann.code));
ok('转义文不挂区间（对账失败回落面）',
  !ann.fallback.some((x) => x.text.includes('&')), JSON.stringify(ann.fallback));

// ---------- 真 pointer 点按 → 落点实测 ----------
// 选区偏移量测：文本节点长 + <br>/块级边界各计
// 一换行（源码坐标含 \n，纯文本游走会少计行界——
// 代码面实测差 2 即此因，量测口径非产品落点）。
const caretOff = () => page.evaluate(() => {
  const el = document.querySelector('.editor-body [data-btype="mdsrc"]');
  const s = window.getSelection();
  if (!el || !s.rangeCount || !el.contains(s.anchorNode)) return null;
  const BLOCK = new Set(['DIV', 'P', 'PRE', 'LI', 'H1', 'H2', 'H3', 'H4', 'H5', 'H6', 'BLOCKQUOTE', 'TR']);
  const w = document.createTreeWalker(el, NodeFilter.SHOW_ALL);
  let acc = 0; let n = null; let started = false;
  while ((n = w.nextNode())) {
    if (n === s.anchorNode) {
      if (n.nodeType === 3) return { bid: el.dataset.bid, off: acc + s.anchorOffset };
      // 锚点在元素上：计入其前子节点文本与行界
      let inner = 0;
      for (let i = 0; i < s.anchorOffset && i < n.childNodes.length; i++) {
        inner += n.childNodes[i].textContent.length;
      }
      return { bid: el.dataset.bid, off: acc + inner };
    }
    if (n.nodeType === 3) { acc += n.textContent.length; started = true; }
    else if (n.nodeType === 1 && n.tagName === 'BR') { acc += 1; started = true; }
    else if (n.nodeType === 1 && BLOCK.has(n.tagName) && started) { acc += 1; }
  }
  return null;
});
const charCenter = (bids, needle, occ = 0) => page.evaluate(([bids, needle, occ]) => {
  const h = document.querySelector(`.md-hit[data-bids="${bids}"]`);
  if (!h) return null;
  const w = document.createTreeWalker(h, NodeFilter.SHOW_TEXT);
  let n = null; let seen = 0;
  while ((n = w.nextNode())) {
    let from = 0;
    for (;;) {
      const i = n.textContent.indexOf(needle, from);
      if (i < 0) break;
      if (seen === occ) {
        const r = document.createRange();
        r.setStart(n, i);
        r.setEnd(n, i + needle.length);
        const rect = r.getBoundingClientRect();
        return { x: rect.x + rect.width / 2, y: rect.y + rect.height / 2 };
      }
      seen += 1;
      from = i + needle.length;
    }
  }
  return null;
}, [bids, needle, occ]);
const tapFace = async (name, bids, needle, expectOff, occ = 0) => {
  // 坐标稳定门：面板开合/滚动动画期量测会漂移，
  // 两次量测一致（<1px）才点（真 pointer 不变）。
  let pt = await charCenter(bids, needle, occ);
  for (let i = 0; i < 6 && pt; i++) {
    await page.waitForTimeout(250);
    const pt2 = await charCenter(bids, needle, occ);
    if (pt2 && Math.abs(pt2.x - pt.x) < 1 && Math.abs(pt2.y - pt.y) < 1) { pt = pt2; break; }
    pt = pt2;
  }
  ok(`${name} 点按坐标取得`, !!pt, JSON.stringify(pt));
  if (!pt) return;
  await page.mouse.click(pt.x, pt.y);
  await page.waitForFunction((b) => document.querySelector('[data-btype="mdsrc"]')?.dataset.bid === b, bids, { timeout: 8000 }).catch(() => {});
  // 落点轮询至稳定（批跑负载下固定等待会读到未落定选区）：连续两次同值才判
  let c = await caretOff();
  for (let i = 0; i < 12; i++) {
    await page.waitForTimeout(250);
    const c2 = await caretOff();
    if (c2?.bid === c?.bid && c2?.off === c?.off && c2?.bid === bids) { c = c2; break; }
    c = c2;
  }
  ok(`${name} 落点偏移=${expectOff} ±0`, c?.bid === bids && c?.off === expectOff, JSON.stringify(c));
};

// 标记内文：点粗 → 标记面板（Web 标记面路由，
// 与 iOS 面板同规；映射内文位由标注 [2,3) 守）
{
  const pt = await charCenter('pc-plain', '粗');
  ok('标记内文面 点按坐标取得', !!pt, JSON.stringify(pt));
  await page.mouse.click(pt.x, pt.y);
  await page.waitForSelector('.mn-atom-editor-wrap[data-face-kind="bold"]', { timeout: 8000 }).catch(() => {});
  const draft = await page.evaluate(() =>
    document.querySelector('.mn-atom-editor-wrap[data-face-kind="bold"] textarea')?.value ?? null);
  ok('标记内文面 面板开且草稿=粗', draft === '粗', JSON.stringify(draft));
  await page.keyboard.press('Escape');
  await page.waitForFunction(() => !document.querySelector('.mn-atom-editor-wrap'), null, { timeout: 8000 }).catch(() => {});
}
// 代码行：点第二行 b → 19
await tapFace('代码行面', 'pc-code', 'b', 19);
ok('diag 旁证 src=pointer 在位', await diagHas(page, 'src=pointer', 8, 400));
// 普通文段中：点丙 → 7（负对照段尾 10）
await tapFace('普通文段中面', 'pc-plain', '丙', 7);
const cMid = await caretOff();
ok('中部 tap 负对照 ≠ 段尾 10', cMid?.off !== 10, JSON.stringify(cMid));
// 回落面：转义文点 b → 段尾 12
await tapFace('回落面', 'pc-fallback', 'b', 12);

await browser.close();
done('ALL PASS', (f) => `PROBE FAILURES: ${f}`);

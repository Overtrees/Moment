// 探针（批 4 B-4）：撤销粒度与打字落模型四组——
// ① 爆发粒度：爆发 A/爆发 B/退格爆发 C 各成一个撤销步，
//    Ctrl+Z 逐步回退、Ctrl+Y 逐步重做（旧行为：普通打字
//    不落模型，一次 Ctrl+Z 回退整段数分钟输入）；
// ⑥ 斜杠令牌整块撤销（线 BM）：令牌逐字键入且间隔越过
//    600ms 合并窗后插入原子，一次 Ctrl+Z 整块退回令牌前
//    态（负对照：回「/」令牌态或逐字退均判红），再一步
//    才退令牌前爆发；Ctrl+Y 两步整块回来。
// Chromium 口径。用法：node probe_undo_granularity.mjs [base]
import { L, baseArg, makeChecker, launchBrowser, mobilePage, waitSplash, zipStore } from './lib/harness.mjs';
import { enableTruth, readTruth } from './lib/truth.mjs';
const base = baseArg();
const browser = await launchBrowser();
const { ok, done } = makeChecker();

const ts = new Date().toISOString();
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memo = (id, title, doc) => ({ id, title, pinned: false, createdAt: ts, updatedAt: ts, doc });
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: ts, memos: [
    memo('pu-w', '撤销探针字数', [para('puw-1', 'hello world')]),
    memo('pu-g', '撤销探针粒度', [para('pug-1', '')]),
    memo('pu-s', '撤销探针斜杠', [para('pus-1', '')]),
    memo('pu-t', '撤销探针换篇', [para('put-1', 'start-')]),
  ], avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const readDoc = async (page, title) => {
  // 落盘真值读（__mnTruth，纯 SQLite 默认后 IDB 镜像停更改判；
  // 返回形状与旧组装读逐字等价，断言不变）。
  const truth = await readTruth(page);
  const m = truth && truth.memos ? truth.memos.find((x) => x.title === title) : null;
  if (!m) return null;
  const textOf = (n) => (n.children || []).map((c) => c.text || '').join('');
  return m.doc.map((b) => ({ type: b.type, text: textOf(b) }));
};

// 探针债⑤口径改判（2026-12-08 存量4红定性）：readDoc 读
// IDB 镜像，镜像在 SQLite 主写后异步收敛（导航杀镜像写
// 时靠冷启对账收敛）；固定等待后直读偶发旧镜像假红
// （串行复跑实证：⑤读到 start- 而重开文本 start-tail
// 完整，真值未丢）。条件轮询等目标形态、上限 6s，超时
// 读回现状交原断言判读。只改读取时序、断言不变。
const readDocExpect = async (page, title, pred) => {
  const deadline = Date.now() + 6000;
  let doc = await readDoc(page, title);
  while (!pred(doc) && Date.now() < deadline) {
    await page.waitForTimeout(200);
    doc = await readDoc(page, title);
  }
  return doc;
};

const { ctx, page } = await mobilePage(browser, { pageerror: 'log200' });
await enableTruth(ctx);
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 8000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 8000 });
await page.setInputFiles('#file-import', { name: 'undo_granularity.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 8000 });
await page.click('.backup-modal .backup-btn.secondary:has-text("替换导入")');
await page.waitForFunction(() => document.querySelector('.backup-toast')?.innerText.includes('已导入'), null, { timeout: 15000 });

async function openMemo(id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'load' });
  await page.waitForSelector('.editor-body [data-bid]', { timeout: 15000 });
  await page.waitForTimeout(700);
}
async function clickBlockCenter(bid) {
  // 就绪门（2026-12-06 漂移根治，定因见
  // docs/reports/probe_drift_rootfix_20261206.md）：导航后
  // #mn-splash 全屏覆盖层须等接管（约 1.5–1.9s）才退场，
  // DOM 在场 + 固定 700ms 的旧时序落在覆盖窗内时，点击命
  await waitSplash(page, { anim: true });
  const pt = await page.evaluate((b) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    const r = el.getBoundingClientRect();
    return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
  }, bid);
  await page.mouse.click(pt.x, pt.y);
  await page.waitForTimeout(250);
  const landed = await page.evaluate((b) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    const s = window.getSelection();
    return !!(el && s && s.rangeCount && el.contains(s.anchorNode));
  }, bid);
  if (!landed) {
    await page.mouse.click(pt.x, pt.y);
    await page.waitForTimeout(250);
  }
}
async function setCaret(bid, off) {
  return page.evaluate(([b, off]) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    if (!el) return false;
    el.focus();
    const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    let n = walker.nextNode(); let acc = 0;
    while (n) { const len = n.textContent.length; if (acc + len >= off) {
      const r = document.createRange(); r.setStart(n, off - acc); r.collapse(true);
      const s = window.getSelection(); s.removeAllRanges(); s.addRange(r); return true;
    } acc += len; n = walker.nextNode(); }
    const r = document.createRange(); r.selectNodeContents(el); r.collapse(false);
    const s = window.getSelection(); s.removeAllRanges(); s.addRange(r); return true;
  }, [bid, off]);
}
async function caretOffsetIn(bid) {
  return page.evaluate((b) => {
    const el = document.querySelector('[data-bid="' + b + '"]');
    const s = window.getSelection();
    if (!el || !s.rangeCount) return -1;
    const r = s.getRangeAt(0);
    if (!el.contains(r.startContainer)) return -1;
    const pre = document.createRange(); pre.selectNodeContents(el); pre.setEnd(r.startContainer, r.startOffset);
    return pre.toString().replace(/\u200b/g, '').length;
  }, bid);
}
const blockText = (bid) => page.evaluate((b) => {
  const el = document.querySelector('[data-bid="' + b + '"]');
  // DOM 文本剥 ZWSP 光标锚再对账模型真值：空段落焦恒带
  // 锚、撤销回空段亦然，锚不入文本真值（verify_live
  // 3e24b7449e 改判注血统，与 probe_md_blur_commit 同口径）。
  return el ? el.textContent.replace(/\u200b/g, '') : null;
}, bid);
const wordsShown = () => page.evaluate(() => {
  const el = document.querySelector('.editor-title-meta');
  if (!el) return -1;
  const m = el.textContent.match(/(\d+)字/);
  return m ? Number(m[1]) : -1;
});
const diagText = () => page.evaluate(() => localStorage.getItem('moment_diag_v1') || '');
const count = (s, sub) => s.split(sub).length - 1;
// Diag 落盘 1s 节流（批 10 T-F）：正向断言轮询等落盘（同
// probe_root_dim 治理口径），不放宽判据。
async function waitDiag(pred, timeoutMs = 6000) {
  const t0 = Date.now();
  let txt = await diagText();
  while (!pred(txt) && Date.now() - t0 < timeoutMs) {
    await page.waitForTimeout(200);
    txt = await diagText();
  }
  return txt;
}

// ---------- ③+④：字数即时更新 / 光标与节点稳定性 / Diag 节流行 ----------
await openMemo('pu-w');
const w0 = await wordsShown();
ok('③ 前置：初始字数 11', w0 === 11, 'words=' + w0);
const diagBefore = count(await diagText(), 'input sync applied');
await setCaret('puw-1', 5);
await page.evaluate(() => { window.__ugEl = document.querySelector('[data-bid="puw-1"]'); });
await page.keyboard.type('XYZ', { delay: 30 });
const tType1 = Date.now();
// 字数刷新计时：末键后轮询（25ms 步进），≤300ms 判据
let wordsMs = -1;
while (Date.now() - tType1 < 300) {
  if ((await wordsShown()) === 14) { wordsMs = Date.now() - tType1; break; }
  await page.waitForTimeout(25);
}
if (wordsMs < 0 && (await wordsShown()) === 14) wordsMs = Date.now() - tType1;
ok('③ 打字后 ≤300ms 字数刷新 11→14', wordsMs >= 0 && wordsMs <= 300, 'ms=' + wordsMs + ' words=' + (await wordsShown()));
// 等 inputSync 落定（80ms 防抖 + 消息往返）后再验稳定性
await page.waitForTimeout(600);
const sameNode = await page.evaluate(() => document.querySelector('[data-bid="puw-1"]') === window.__ugEl);
ok('④ inputSync 后打字块 DOM 节点身份不变', sameNode === true);
const coff = await caretOffsetIn('puw-1');
ok('④ inputSync 后光标偏移不变（5+3=8）', coff === 8, 'off=' + coff);
const txtW = await blockText('puw-1');
ok('④ 打字块文本完整（helloXYZ world）', txtW === 'helloXYZ world', JSON.stringify(txtW));
const diagAfter = await waitDiag((t) => count(t, 'input sync applied') > diagBefore);
ok('③ Diag 出现 input sync applied 节流行', count(diagAfter, 'input sync applied') > diagBefore,
  'before=' + diagBefore + ' after=' + count(diagAfter, 'input sync applied'));

// ---------- ①+②：爆发粒度（A 打字 / B 打字 / C 退格） ----------
await openMemo('pu-g');
await clickBlockCenter('pug-1');
await page.keyboard.type('abcdef', { delay: 25 });
await page.waitForTimeout(1100); // 与下一爆发拉开 >600ms 合并窗
await page.keyboard.type('XYZ', { delay: 25 });
await page.waitForTimeout(1100);
let txtG = await blockText('pug-1');
ok('① 前置：两爆发落定文本 abcdefXYZ', txtG === 'abcdefXYZ', JSON.stringify(txtG));
await page.keyboard.press('Backspace');
await page.keyboard.press('Backspace');
await page.keyboard.press('Backspace');
await page.waitForTimeout(1100);
txtG = await blockText('pug-1');
ok('② 前置：退格爆发删 XYZ → abcdef', txtG === 'abcdef', JSON.stringify(txtG));
await page.keyboard.press('Control+z');
await page.waitForTimeout(600);
txtG = await blockText('pug-1');
ok('② Ctrl+Z 一步还原整个退格爆发（abcdefXYZ）', txtG === 'abcdefXYZ', JSON.stringify(txtG));
await page.keyboard.press('Control+z');
await page.waitForTimeout(600);
txtG = await blockText('pug-1');
ok('① Ctrl+Z 一步只回退爆发 B（abcdef）', txtG === 'abcdef', JSON.stringify(txtG));
await page.keyboard.press('Control+z');
await page.waitForTimeout(600);
txtG = await blockText('pug-1');
ok('① Ctrl+Z 一步只回退爆发 A（空）', txtG === '', JSON.stringify(txtG));
await page.keyboard.press('Control+y');
await page.waitForTimeout(600);
txtG = await blockText('pug-1');
ok('① Ctrl+Y 逐步重做爆发 A（abcdef）', txtG === 'abcdef', JSON.stringify(txtG));
await page.keyboard.press('Control+y');
await page.waitForTimeout(600);
txtG = await blockText('pug-1');
ok('① Ctrl+Y 逐步重做爆发 B（abcdefXYZ）', txtG === 'abcdefXYZ', JSON.stringify(txtG));
await page.keyboard.press('Control+y');
await page.waitForTimeout(600);
txtG = await blockText('pug-1');
ok('② Ctrl+Y 逐步重做退格爆发（abcdef）', txtG === 'abcdef', JSON.stringify(txtG));
const docG = await readDocExpect(page, '撤销探针粒度', (d) => !!d && d.map((x) => x.text).join('') === 'abcdef');
ok('① 撤销/重做后持久副本与界面一致（abcdef）', !!docG && docG.map((b) => b.text).join('') === 'abcdef', JSON.stringify(docG));

// ---------- ⑥：斜杠令牌整块撤销（线 BM） ----------
const slashAtomPresent = () => page.evaluate(() => {
  const el = document.querySelector('[data-bid="pus-1"]');
  return !!el?.querySelector('.mn-atom-quote');
});
await openMemo('pu-s');
await clickBlockCenter('pus-1');
await page.keyboard.type('ab', { delay: 25 });
await page.waitForTimeout(1100); // 令牌前爆发独立成步
await page.keyboard.type('/');
await page.waitForTimeout(750); // 越过 600ms 合并窗：令牌中间态各成快照
await page.keyboard.type('q');
await page.waitForTimeout(750);
await page.keyboard.type('u');
await page.waitForSelector('#slash-panel [data-act="quote"]', { timeout: 8000 });
let txtS = await blockText('pus-1');
ok('⑥ 前置：令牌中间态为 ab/qu', txtS === 'ab/qu', JSON.stringify(txtS));
await page.click('#slash-panel [data-act="quote"]');
await page.waitForTimeout(900);
ok('⑥ 斜杠 quote 原子已插入', await slashAtomPresent());
const diagSlash = await waitDiag((t) => /undo slash whole-block collapse popped=[1-9]/.test(t));
ok('⑥ Diag 记整块收口且弹出令牌中间态', /undo slash whole-block collapse popped=[1-9]/.test(diagSlash));
await page.keyboard.press('Control+z');
await page.waitForTimeout(600);
txtS = await blockText('pus-1');
ok('⑥ 一次 Ctrl+Z 整块退回令牌前态 ab（不回 ab/qu、不逐字退）',
  txtS === 'ab' && !(await slashAtomPresent()), JSON.stringify(txtS));
await page.keyboard.press('Control+z');
await page.waitForTimeout(600);
txtS = await blockText('pus-1');
ok('⑥ 再一步 Ctrl+Z 才退令牌前爆发（空）', txtS === '', JSON.stringify(txtS));
await page.keyboard.press('Control+y');
await page.waitForTimeout(600);
txtS = await blockText('pus-1');
ok('⑥ Ctrl+Y 一步重做令牌前爆发（ab）', txtS === 'ab', JSON.stringify(txtS));
await page.keyboard.press('Control+y');
await page.waitForTimeout(600);
ok('⑥ Ctrl+Y 再一步整块重做斜杠插入（原子回来）', await slashAtomPresent());

// ---------- ⑤：换篇兜底 ----------
await openMemo('pu-t');
await clickBlockCenter('put-1');
await setCaret('put-1', 6);
await page.keyboard.type('tail', { delay: 20 });
// 不等防抖（80ms）与落盘：立即离开编辑页，靠关闭路径兜底
await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item', { timeout: 20000 });
await page.waitForTimeout(800);
const docT = await readDocExpect(page, '撤销探针换篇', (d) => !!d && d.map((x) => x.text).join('') === 'start-tail');
ok('⑤ 立即离开后持久副本含尾巴文本（start-tail）', !!docT && docT.map((b) => b.text).join('') === 'start-tail', JSON.stringify(docT));
await openMemo('pu-t');
const txtT = await blockText('put-1');
ok('⑤ 重开文本完整（start-tail）', txtT === 'start-tail', JSON.stringify(txtT));

await browser.close();
done('RESULT: ALL PASS', (f) => `RESULT: ${f} FAIL`);

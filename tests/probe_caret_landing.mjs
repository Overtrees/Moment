// 线 P：Web 光标落点两异常复现探针（2026-12-17 云端双栏
// 验证实证）。异常1：ArrowDown 跨「链接转预览」触发定高时
// 光标行不在视内，随后输入字符未落入光标行（落点跳过光标
// 行）。异常2：粘贴替换占位段落时吞掉紧随其后的文本段落
// （光标行丢失）。真序列：方向键跨预览转换、粘贴替换占位
// 段。断言锁行为：落点恒在光标行、续打落光标行、后段存
// 活、光标行在视口带内。负对照（2026-12-17 实证）：摘
// core.js 导航纳入段复红 A-mdnext/A-mdup/A-mdedge，摘
// ops.rs 终点归一复红 B-drag/B-shiftdown/B-enter/
// B-single；机制在位双引擎全绿。
// 用法：node tests/probe_caret_landing.mjs [base|dist]
// ENGINE=webkit 切 WebKit（云端验证同引擎）。
import { chromium, webkit } from 'playwright-core';
import { makeChecker, zipStore, serveArg, readDiag } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { mkdirSync } from 'node:fs';
import { homedir } from 'node:os';

const ENGINE = process.env.ENGINE || 'chromium';
const { base, server } = await serveArg();
const SHOTDIR = process.env.SHOTDIR || `${homedir()}/workspace/your_files/web-caret-landing`;
mkdirSync(SHOTDIR, { recursive: true });
const chk = makeChecker();
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
const memoOf = (id, title, doc, layout) => ({
  id, title, pinned: false, createdAt: TS, updatedAt: TS, doc,
  ...(layout ? { layout } : {}),
});

const fill = (pfx, n) => Array.from({ length: n }, (_, i) =>
  para(`${pfx}-f${i}`, `填充段落第${i}行，撑高栏体以便光标行贴近栏底视口边界。`));
const LINK = '参考 [示例链接文字](https://example.com/some/long/path) 继续说明，链接段源码较长会折行显示。';
const docArrow = [
  ...fill('ca', 10),
  para('ca-link', LINK),
  para('ca-caret', '光标行目标段落文字'),
  para('ca-after', '后续段落文字不应被跳过'),
  para('ca-trail', ''),
];
const layoutArrow = {
  version: 1, mode: 'independent',
  left: [...fill('ca', 10).map((p) => p.id), 'ca-link'],
  right: ['ca-caret', 'ca-after', 'ca-trail'],
};
// 同栏版：无双栏锚，窄视口单栏；链接段与光标行同栏贴底。
const docArrowSame = [
  ...fill('cs', 14),
  para('cs-link', LINK),
  para('cs-caret', '光标行目标段落文字'),
  para('cs-after', '后续段落文字不应被跳过'),
  para('cs-trail', ''),
];
// 块级预览版：链接段为多块 md（标题+链接行）→ 块级预览
// + 尾随空段；光标行紧随其后。
const docArrowBlock = [
  ...fill('cb', 8),
  para('cb-link', '## 小节标题\n参考 [示例链接](https://example.com) 说明文字'),
  para('cb-caret', '光标行目标段落文字'),
  para('cb-after', '后续段落文字不应被跳过'),
  para('cb-trail', ''),
];
const docPaste = [
  para('cp-a', '前置段落文字'),
  para('cp-ph', '占位段落文字待替换'),
  para('cp-caret', '光标行保留段落'),
  para('cp-d', '末尾段落文字'),
  para('cp-trail', ''),
];
const docPasteEmpty = [
  para('ce-a', '前置段落文字'),
  para('ce-ph', ''),
  para('ce-caret', '光标行保留段落'),
  para('ce-d', '末尾段落文字'),
  para('ce-trail', ''),
];
// 光标行含行内标记（粗体）版：选区端点坐标面。
const docPasteMd = [
  para('cm-a', '前置段落文字'),
  para('cm-ph', '占位段落文字待替换'),
  para('cm-caret', '光标行**保留**段落文字'),
  para('cm-d', '末尾段落文字'),
  para('cm-trail', ''),
];
// 光标行为 md 预览段版：链接段源码下方紧跟 md 段（粗体）
// 与普通段；ArrowDown 应落入 md 光标行并激活，不得跳段。
const docArrowMdNext = [
  ...fill('cn', 6),
  para('cn-link', LINK),
  para('cn-caret', '光标行**目标**段落文字'),
  para('cn-after', '后续段落文字不应被跳过'),
  para('cn-trail', ''),
];
// 栏折叠版：独立双栏，链接段与光标行同在左栏尾部，
// 光标行贴左栏折叠底缘外。
const docArrowColFold = [
  ...fill('cf', 30),
  para('cf-link', LINK),
  para('cf-caret', '光标行目标段落文字'),
  para('cf-after', '后续段落文字不应被跳过'),
  para('cf-trail', ''),
];
const layoutColFold = {
  version: 1, mode: 'independent',
  left: [...fill('cf', 30).map((p) => p.id), 'cf-link', 'cf-caret', 'cf-after', 'cf-trail'],
  right: [],
};
// 粘贴各例独立篇（防复用变异）：占位段紧随光标行段。
const mkPaste = (pfx) => [
  para(`${pfx}-a`, '前置段落文字'),
  para(`${pfx}-ph`, '占位段落文字待替换'),
  para(`${pfx}-caret`, '光标行保留段落'),
  para(`${pfx}-d`, '末尾段落文字'),
  para(`${pfx}-trail`, ''),
];
const FIXTURE = [
  memoOf('cl-arrow', '方向键跨预览篇', docArrow, layoutArrow),
  memoOf('cl-arrow-same', '方向键同栏篇', docArrowSame),
  memoOf('cl-arrow-block', '方向键块预览篇', docArrowBlock),
  memoOf('cl-arrow-mdnext', '方向键md光标行篇', docArrowMdNext),
  memoOf('cl-arrow-colfold', '方向键栏折叠篇', docArrowColFold, layoutColFold),
  memoOf('cl-paste-triple', '粘贴三击篇', mkPaste('pt')),
  memoOf('cl-paste-drag', '粘贴拖拽篇', mkPaste('pd')),
  memoOf('cl-paste-shiftdown', '粘贴ShiftDown篇', mkPaste('ps')),
  memoOf('cl-paste-keys', '粘贴键盘选篇', mkPaste('pk')),
  memoOf('cl-paste-empty', '粘贴替换空占位篇', docPasteEmpty),
  memoOf('cl-paste-md', '粘贴替换标记光标行篇', docPasteMd),
  memoOf('cl-paste-enter', '选区段首回车篇', mkPaste('pe')),
  memoOf('cl-paste-single', '选区段首单行粘贴篇', mkPaste('pg')),
];
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const browser = ENGINE === 'webkit'
  ? await webkit.launch()
  : await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({
  viewport: { width: 1440, height: 900 },
  ...(ENGINE === 'webkit' ? {} : { permissions: ['clipboard-read', 'clipboard-write'] }),
});
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.setDefaultTimeout(15000);
page.on('pageerror', (e) => { if (!String(e).includes('ipapi.co')) console.log('PAGEERROR', String(e).slice(0, 160)); });
const wait = (ms) => page.waitForTimeout(ms);

const state = () => page.evaluate(() => {
  const sel = window.getSelection();
  const endOf = (node, off) => {
    if (!node) return null;
    const el = node.nodeType === 1 ? node : node.parentElement;
    const blk = el && el.closest ? el.closest('[data-bid]') : null;
    if (!blk) return { bid: null, name: node.nodeName, off };
    const r = document.createRange();
    r.selectNodeContents(blk);
    r.setEnd(node, off);
    return { bid: blk.dataset.bid, off: r.toString().length, rawOff: off, name: node.nodeName };
  };
  let caret = null;
  if (sel.rangeCount) {
    const r = sel.getRangeAt(0);
    const rects = r.getClientRects();
    const cr = rects.length ? rects[0] : r.getBoundingClientRect();
    caret = {
      a: endOf(sel.anchorNode, sel.anchorOffset),
      f: endOf(sel.focusNode, sel.focusOffset),
      collapsed: sel.isCollapsed,
      rect: cr ? { top: Math.round(cr.top), bottom: Math.round(cr.bottom), left: Math.round(cr.left) } : null,
      inView: cr ? (cr.bottom > 0 && cr.top < window.innerHeight) : false,
    };
  }
  const blocks = [...document.querySelectorAll('.editor-body [data-bid]')].map((e) => ({
    bid: e.dataset.bid, btype: e.dataset.btype || '',
    text: (e.innerText || '').replace(/\n/g, '/').slice(0, 44),
    col: e.closest('.editor-column')?.dataset.editorColumn || '',
    y: Math.round(e.getBoundingClientRect().y),
    h: Math.round(e.getBoundingClientRect().height),
  }));
  const hits = [...document.querySelectorAll('.editor-body .md-hit')].map((e) => ({
    bids: e.dataset.bids || '', text: (e.innerText || '').replace(/\n/g, '/').slice(0, 44),
    col: e.closest('.editor-column')?.dataset.editorColumn || '',
    y: Math.round(e.getBoundingClientRect().y),
    h: Math.round(e.getBoundingClientRect().height),
  }));
  return {
    caret, blocks, hits,
    active: document.activeElement ? (document.activeElement.className || document.activeElement.tagName) : null,
    scrollY: Math.round(window.scrollY),
    vh: window.innerHeight,
  };
});
const dump = (tag, st) => console.log(tag, JSON.stringify({
  caret: st.caret, active: st.active, scrollY: st.scrollY,
  blocks: st.blocks.map((b) => `${b.bid}@${b.col}:${b.text}`),
  hits: st.hits,
}));

await page.goto(base, { waitUntil: 'load' });
await page.waitForSelector('.list-item, .img-card', { timeout: 60000 });
await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 30000 });
await page.$eval('h1.page-title', (e) => e.click());
await page.waitForSelector('.page-content', { timeout: 15000 });
await page.click('.set-row:has-text("备份与恢复")');
await page.waitForSelector('#file-import', { state: 'attached', timeout: 15000 });
await page.setInputFiles('#file-import', { name: 't.zip', mimeType: 'application/zip', buffer: fixtureZip });
await page.waitForSelector('.backup-modal', { timeout: 15000 });
await page.$eval('.backup-modal .backup-btn.secondary', (e) => e.click());
await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });
chk.ok('夹具导入', true);

async function openMemo(id) {
  await page.goto(base + '?open=' + id, { waitUntil: 'domcontentloaded' });
  await page.waitForSelector('.editor-body', { timeout: 20000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 20000 });
  await wait(600);
}

// 异常1 通用序列：点链接预览进源码 → End → 滚贴底 →
// ArrowDown（可连按至光标行）→ 续打标记 → 断言。
async function arrowCase(memoId, linkBid, caretBid, afterBid, tag, opts = {}) {
  await openMemo(memoId);
  let st = await state();
  dump(tag + '0-open', st);
  const hit = await page.$('.md-hit');
  chk.ok(tag + ' 链接预览在场', !!hit);
  if (!hit) return;
  await hit.click();
  await wait(600);
  st = await state();
  dump(tag + '1-src', st);
  chk.ok(tag + ' 进源码编辑', st.blocks.some((b) => b.bid === linkBid && b.btype === 'mdsrc'),
    JSON.stringify(st.blocks.filter((b) => b.bid === linkBid)));
  await page.keyboard.press('End');
  await wait(150);
  await page.evaluate(() => {
    document.querySelectorAll('.editor-column').forEach((c) => { c.scrollTop = c.scrollHeight; });
    window.scrollTo(0, document.body.scrollHeight);
  });
  await wait(250);
  // 连按 ArrowDown 至多 4 次：落点应恒进光标行段（不跳段）
  let landed = null;
  for (let i = 0; i < 4; i++) {
    await page.keyboard.press('ArrowDown');
    await wait(opts.immediate ? 30 : 350);
    st = await state();
    dump(tag + `2-down${i}`, st);
    if (st.caret && st.caret.a && st.caret.a.bid === caretBid) { landed = i; break; }
    if (st.caret && st.caret.a && st.caret.a.bid === afterBid) break;
  }
  chk.ok(tag + ' 落点进光标行段', landed !== null, JSON.stringify(st.caret));
  if (opts.immediate) {
    await page.keyboard.type('Z');
    await wait(900);
  } else {
    await wait(600);
    st = await state();
    dump(tag + '3-settled', st);
    chk.ok(tag + ' 光标行在视内', st.caret && st.caret.inView, JSON.stringify(st.caret && st.caret.rect));
    await page.keyboard.type('Z');
    await wait(700);
  }
  st = await state();
  dump(tag + '4-typed', st);
  const cb = st.blocks.find((b) => b.bid === caretBid);
  const ab = st.blocks.find((b) => b.bid === afterBid);
  chk.ok(tag + ' 续打落光标行', !!cb && cb.text.includes('Z'), JSON.stringify(cb));
  chk.ok(tag + ' 续打未跳后段', !!ab && !ab.text.includes('Z'), JSON.stringify(ab));
  chk.ok(tag + ' 光标行在视内(终)', st.caret && st.caret.inView, JSON.stringify(st.caret && st.caret.rect));
  const diag = await readDiag(page);
  console.log(tag + ' diag tail:', diag.slice(-16).join('\n'));
  await page.screenshot({ path: `${SHOTDIR}/${tag}-typed.png` });
}

await arrowCase('cl-arrow', 'ca-link', 'ca-caret', 'ca-after', 'A-dual');
await arrowCase('cl-arrow', 'ca-link', 'ca-caret', 'ca-after', 'A-dual-imm', { immediate: true });
await page.setViewportSize({ width: 393, height: 852 });
await arrowCase('cl-arrow-same', 'cs-link', 'cs-caret', 'cs-after', 'A-same');
await arrowCase('cl-arrow-same', 'cs-link', 'cs-caret', 'cs-after', 'A-same-imm', { immediate: true });
await arrowCase('cl-arrow-block', 'cb-link', 'cb-caret', 'cb-after', 'A-block');
await arrowCase('cl-arrow-mdnext', 'cn-link', 'cn-caret', 'cn-after', 'A-mdnext');
await page.setViewportSize({ width: 1440, height: 900 });
// 栏折叠例：左栏滚至链接段贴栏底、光标行在折叠外，
// ArrowDown 后光标须在左栏可见区内（栏 rect 求交判界）。
{
  await openMemo('cl-arrow-colfold');
  const hit = await page.$('.md-hit');
  chk.ok('A-colfold 链接预览在场', !!hit);
  if (hit) await hit.click();
  await wait(600);
  await page.keyboard.press('End');
  await wait(150);
  await page.evaluate(() => {
    const col = document.querySelector('.editor-column[data-editor-column="left"]');
    const link = document.querySelector('[data-bid="cf-link"]');
    if (col && link) {
      const cr = col.getBoundingClientRect();
      const lr = link.getBoundingClientRect();
      col.scrollTop += (lr.bottom - cr.bottom) + 2;
    }
  });
  await wait(300);
  let st = await state();
  dump('A-colfold2-prescroll', st);
  await page.keyboard.press('ArrowDown');
  await wait(900);
  st = await state();
  dump('A-colfold3-down', st);
  const colRect = await page.evaluate(() => {
    const col = document.querySelector('.editor-column[data-editor-column="left"]');
    if (!col) return null;
    const r = col.getBoundingClientRect();
    return { top: Math.round(r.top), bottom: Math.round(r.bottom), scrollTop: Math.round(col.scrollTop) };
  });
  console.log('A-colfold colRect', JSON.stringify(colRect));
  chk.ok('A-colfold 落点进光标行段', st.caret && st.caret.a && st.caret.a.bid === 'cf-caret', JSON.stringify(st.caret));
  chk.ok('A-colfold 光标在栏可见区', !!(st.caret && st.caret.rect && colRect
    && st.caret.rect.bottom <= colRect.bottom && st.caret.rect.top >= colRect.top),
    JSON.stringify({ caret: st.caret && st.caret.rect, colRect }));
  await page.keyboard.type('Z');
  await wait(700);
  st = await state();
  dump('A-colfold4-typed', st);
  const cb = st.blocks.find((b) => b.bid === 'cf-caret');
  chk.ok('A-colfold 续打落光标行', !!cb && cb.text.includes('Z'), JSON.stringify(cb));
  const diag = await readDiag(page);
  console.log('A-colfold diag tail:', diag.slice(-16).join('\n'));
  await page.screenshot({ path: `${SHOTDIR}/A-colfold-typed.png` });
}

// ── 异常2：粘贴替换占位段 ──
async function pasteCase(memoId, phBid, caretBid, tag, selectMode) {
  await openMemo(memoId);
  let s = await state();
  dump(tag + '0-open', s);
  const ph = await page.$(`[data-bid="${phBid}"]`);
  chk.ok(tag + ' 占位段在场', !!ph);
  if (!ph) return;
  await ph.click();
  await wait(250);
  if (selectMode === 'triple') {
    const box = await ph.boundingBox();
    await page.mouse.click(box.x + 30, box.y + box.height / 2, { clickCount: 3 });
  } else if (selectMode === 'keys') {
    await page.keyboard.press('Home');
    await page.keyboard.press('Shift+End');
  } else if (selectMode === 'drag') {
    const box = await ph.boundingBox();
    await page.mouse.move(box.x + 4, box.y + box.height / 2);
    await page.mouse.down();
    await page.mouse.move(box.x + box.width - 4, box.y + box.height / 2, { steps: 12 });
    await page.mouse.move(box.x + box.width + 30, box.y + box.height + 6, { steps: 4 });
    await page.mouse.up();
  } else if (selectMode === 'shiftdown') {
    await page.keyboard.press('Home');
    await page.keyboard.press('Shift+ArrowDown');
  }
  await wait(250);
  s = await state();
  dump(tag + '1-selected', s);
  if (ENGINE === 'webkit') {
    // WebKit 无真实剪贴板权限面：选区生成仍走真鼠标/键盘，
    // 粘贴事件以 DataTransfer 派发（probe_slash_enter_webkit
    // 同口径）。
    await page.evaluate((t) => {
      const dt = new DataTransfer();
      dt.setData('text/plain', t);
      const sel = window.getSelection();
      const el = sel.anchorNode.nodeType === 1 ? sel.anchorNode : sel.anchorNode.parentElement;
      el.dispatchEvent(new ClipboardEvent('paste', { bubbles: true, cancelable: true, clipboardData: dt }));
    }, '粘贴第一行\n粘贴第二行');
  } else {
    await page.evaluate(async (t) => { await navigator.clipboard.writeText(t); }, '粘贴第一行\n粘贴第二行');
    await page.keyboard.press('Control+V');
  }
  await wait(900);
  s = await state();
  dump(tag + '2-pasted', s);
  const cb = s.blocks.find((b) => b.bid === caretBid);
  const cbHit = s.hits.find((h) => (h.bids || '').split(',').includes(caretBid));
  chk.ok(tag + ' 光标行段存活', (!!cb && cb.text.includes('光标行') && cb.text.includes('保留段落'))
    || (!!cbHit && cbHit.text.includes('光标行保留段落文字')), JSON.stringify(cb || cbHit));
  chk.ok(tag + ' 粘贴文在场', s.blocks.some((b) => b.text.includes('粘贴第二行')),
    JSON.stringify(s.blocks.map((b) => b.text)));
  chk.ok(tag + ' 粘贴未吞光标行文', !s.blocks.some((b) => b.text.includes('粘贴第二行光标行')),
    JSON.stringify(s.blocks.map((b) => b.text)));
  await page.keyboard.type('Z');
  await wait(700);
  s = await state();
  dump(tag + '3-typed', s);
  const cb2 = s.blocks.find((b) => b.bid === caretBid);
  const cb2Hit = s.hits.find((h) => (h.bids || '').split(',').includes(caretBid));
  chk.ok(tag + ' 续打不落光标行段', (!!cb2 && !cb2.text.includes('Z')) || (!cb2 && !!cb2Hit),
    JSON.stringify(cb2 || cb2Hit));
  chk.ok(tag + ' 续打落粘贴末行', s.blocks.some((b) => b.text.includes('粘贴第二行Z') || b.text.includes('粘贴第二行/Z')),
    JSON.stringify(s.blocks.map((b) => b.text)));
  const diag = await readDiag(page);
  console.log(tag + ' diag tail:', diag.slice(-12).join('\n'));
  await page.screenshot({ path: `${SHOTDIR}/${tag}-pasted.png` });
}
await pasteCase('cl-paste-triple', 'pt-ph', 'pt-caret', 'B-triple', 'triple');
// 同栏相邻面（窄视口单栏）：占位段正下方即光标行段，
// 拖拽/Shift+Down 选区终点落光标行段首 @0 的吞段面。
await page.setViewportSize({ width: 393, height: 852 });
await pasteCase('cl-paste-drag', 'pd-ph', 'pd-caret', 'B-drag', 'drag');
await pasteCase('cl-paste-shiftdown', 'ps-ph', 'ps-caret', 'B-shiftdown', 'shiftdown');
await pasteCase('cl-paste-keys', 'pk-ph', 'pk-caret', 'B-keys', 'keys');
await pasteCase('cl-paste-md', 'cm-ph', 'cm-caret', 'B-md-drag', 'drag');
await pasteCase('cl-paste-empty', 'ce-ph', 'ce-caret', 'B-empty', 'none');
// B-enter：终点段首选区 + 回车——后段原样保存承接落点、
// 不立空尾段（终点归一回车特例）。
{
  await openMemo('cl-paste-enter');
  const ph = await page.$('[data-bid="pe-ph"]');
  chk.ok('B-enter 占位段在场', !!ph);
  if (ph) {
    await ph.click();
    await wait(250);
    await page.keyboard.press('Home');
    await page.keyboard.press('Shift+ArrowDown');
    await wait(250);
    let s = await state();
    dump('B-enter1-selected', s);
    await page.keyboard.press('Enter');
    await wait(900);
    s = await state();
    dump('B-enter2-entered', s);
    const texts = s.blocks.map((b) => b.text.replace(/​/g, ''));
    chk.ok('B-enter 光标落后段段首', !!(s.caret && s.caret.a && s.caret.a.bid === 'pe-caret' && s.caret.a.off === 0),
      JSON.stringify(s.caret));
    chk.ok('B-enter 后段原样保存', texts.includes('光标行保留段落'), JSON.stringify(texts));
    chk.ok('B-enter 不立空尾段', texts.filter((t) => t === '').length <= 2
      && !texts.some((t) => t.includes('占位')), JSON.stringify(texts));
    await page.keyboard.type('Z');
    await wait(700);
    s = await state();
    dump('B-enter3-typed', s);
    const cb = s.blocks.find((b) => b.bid === 'pe-caret');
    chk.ok('B-enter 续打落后段段首', !!cb && cb.text.startsWith('Z光标行'), JSON.stringify(cb));
    const diag = await readDiag(page);
    console.log('B-enter diag tail:', diag.slice(-12).join('\n'));
    await page.screenshot({ path: `${SHOTDIR}/B-enter-entered.png` });
  }
}
// B-single：终点段首选区 + 单行粘贴——后段不并入粘贴行。
{
  await openMemo('cl-paste-single');
  const ph = await page.$('[data-bid="pg-ph"]');
  chk.ok('B-single 占位段在场', !!ph);
  if (ph) {
    await ph.click();
    await wait(250);
    await page.keyboard.press('Home');
    await page.keyboard.press('Shift+ArrowDown');
    await wait(250);
    let s = await state();
    dump('B-single1-selected', s);
    if (ENGINE === 'webkit') {
      await page.evaluate((t) => {
        const dt = new DataTransfer();
        dt.setData('text/plain', t);
        const sel = window.getSelection();
        const el = sel.anchorNode.nodeType === 1 ? sel.anchorNode : sel.anchorNode.parentElement;
        el.dispatchEvent(new ClipboardEvent('paste', { bubbles: true, cancelable: true, clipboardData: dt }));
      }, '单行粘贴文');
    } else {
      await page.evaluate(async (t) => { await navigator.clipboard.writeText(t); }, '单行粘贴文');
      await page.keyboard.press('Control+V');
    }
    await wait(900);
    s = await state();
    dump('B-single2-pasted', s);
    const texts = s.blocks.map((b) => b.text);
    chk.ok('B-single 粘贴行独立', texts.includes('单行粘贴文'), JSON.stringify(texts));
    chk.ok('B-single 后段独立保存', texts.includes('光标行保留段落'), JSON.stringify(texts));
    const diag = await readDiag(page);
    console.log('B-single diag tail:', diag.slice(-12).join('\n'));
    await page.screenshot({ path: `${SHOTDIR}/B-single-pasted.png` });
  }
}
await page.setViewportSize({ width: 1440, height: 900 });
// A-mdup：自后段 ArrowUp 入 md 预览段（末行落点、不得跳段）。
{
  await openMemo('cl-arrow-mdnext');
  const after = await page.$('[data-bid="cn-after"]');
  chk.ok('A-mdup 后段在场', !!after);
  if (after) {
    await after.click();
    await wait(400);
    await page.keyboard.press('Home');
    await wait(150);
    await page.keyboard.press('ArrowUp');
    await wait(800);
    let s = await state();
    dump('A-mdup2-up', s);
    chk.ok('A-mdup 落点进预览段', !!(s.caret && s.caret.a && s.caret.a.bid === 'cn-caret'),
      JSON.stringify(s.caret));
    await page.keyboard.type('Z');
    await wait(700);
    s = await state();
    dump('A-mdup3-typed', s);
    const cb = s.blocks.find((b) => b.bid === 'cn-caret');
    const ab = s.blocks.find((b) => b.bid === 'cn-after');
    chk.ok('A-mdup 续打落预览段', !!cb && cb.text.includes('Z'), JSON.stringify(cb));
    chk.ok('A-mdup 后段未动', !!ab && !ab.text.includes('Z'), JSON.stringify(ab));
    const diag = await readDiag(page);
    console.log('A-mdup diag tail:', diag.slice(-12).join('\n'));
    await page.screenshot({ path: `${SHOTDIR}/A-mdup-typed.png` });
  }
}
// A-mdedge：链接源码段尾 ArrowRight 跨入预览段段首。
{
  await openMemo('cl-arrow-mdnext');
  const hit = await page.$('.md-hit[data-bids="cn-link"]') || await page.$('.md-hit');
  chk.ok('A-mdedge 链接预览在场', !!hit);
  if (hit) {
    await hit.click();
    await wait(600);
    await page.keyboard.press('Control+End');
    await wait(200);
    let s = await state();
    dump('A-mdedge1-srcend', s);
    for (let i = 0; i < 3; i++) {
      await page.keyboard.press('ArrowRight');
      await wait(500);
      s = await state();
      dump(`A-mdedge2-right${i}`, s);
      if (s.caret && s.caret.a && s.caret.a.bid === 'cn-caret') break;
    }
    chk.ok('A-mdedge 落点进预览段', !!(s.caret && s.caret.a && s.caret.a.bid === 'cn-caret'),
      JSON.stringify(s.caret));
    chk.ok('A-mdedge 落段首', !!(s.caret && s.caret.a && s.caret.a.off === 0),
      JSON.stringify(s.caret && s.caret.a));
    const diag = await readDiag(page);
    console.log('A-mdedge diag tail:', diag.slice(-12).join('\n'));
    await page.screenshot({ path: `${SHOTDIR}/A-mdedge-landed.png` });
  }
}

// T-tapjump：点正文定位光标后静置不跳字
// （fix_web_tap_caret_jump，用户 2026-12-22 真机：点
// 「的」右侧光标不到一秒右跳一字、偶发左跳）。落点
// 守卫只救援不覆盖原生落点；断言点按后 150ms 与
// 1200ms 光标偏移恒等（锁行为不锁具体偏移）。
{
  await openMemo('cl-arrow-same');
  const el = await page.$('[data-bid="cs-caret"]');
  chk.ok('T-tapjump 目标段在场', !!el);
  if (el) {
    const box = await el.boundingBox();
    await page.mouse.click(box.x + box.width * 0.4, box.y + box.height / 2);
    await wait(150);
    const s1 = await state();
    await wait(1050);
    const s2 = await state();
    dump('T-tapjump-150', s1);
    dump('T-tapjump-1200', s2);
    chk.ok('T-tapjump 光标落目标段',
      !!(s2.caret && s2.caret.a && s2.caret.a.bid === 'cs-caret'),
      JSON.stringify(s2.caret));
    chk.ok('T-tapjump 静置不跳字',
      !!(s1.caret && s2.caret && s1.caret.a && s2.caret.a
        && s1.caret.a.off === s2.caret.a.off),
      JSON.stringify({ a: s1.caret && s1.caret.a, b: s2.caret && s2.caret.a }));
  }
}

await browser.close();
if (server) server.close();
chk.finish('probe_caret_landing FAILURES');

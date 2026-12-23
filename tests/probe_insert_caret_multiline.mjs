// 多行笔记插入样式/原子块后光标落点探针（线 T）：
// 中段有文/中段空段/末段有文 × 斜杠逐型，面板保存后
// 光标恒落插入块同行续打位（同 bid、原子后），续打
// 标记落同段。真斜杠序列+真点击面板行。
// 用法：node tests/probe_insert_caret_multiline.mjs [base]
import { chromium } from 'playwright-core';
import { makeChecker, zipStore } from './lib/harness.mjs';
import { exe } from './lib/launch.mjs';
import { mkdirSync } from 'node:fs';
import { homedir } from 'node:os';

const base = process.argv[2] || 'http://localhost:8097/';
const SHOTDIR = process.env.SHOTDIR || `${homedir()}/workspace/your_files/web-insert-caret`;
mkdirSync(SHOTDIR, { recursive: true });
const chk = makeChecker();
const TS = '2026-01-01T00:00:00.000Z';
const para = (id, text) => ({ id, type: 'paragraph', children: [{ text }] });
// 每例独立笔记：上文两段 + 目标段 + 下文一段
const mk = (id, target) => ({
  id, title: id, pinned: false, createdAt: TS, updatedAt: TS,
  doc: [
    para(`${id}-u1`, '上文第一行'),
    para(`${id}-u2`, '上文第二行'),
    para(`${id}-t`, target),
    para(`${id}-d1`, '下文第一行'),
  ],
});
const CASES = [];
for (const act of ['quote', 'callout', 'codeBlock', 'formula', 'mathBlock', 'heading1', 'todo', 'bulletList']) {
  CASES.push([`mid-text-${act}`, act, '目标段文字']);
  CASES.push([`mid-empty-${act}`, act, '']);
}
for (const act of ['bold', 'italic', 'highlight', 'hashtag', 'code', 'strikethrough']) {
  // 用例 id 不得互为前缀：深链 ?open= 认标题包含匹配，
  // mid-text-code 会先命中 mid-text-codeBlock 篇。
  CASES.push([`mid-text-${act === 'code' ? 'codeMark' : act}`, act, '目标段文字']);
}
// 段首/段中插入（扩大审计：落点位置维度）
for (const act of ['quote', 'callout', 'bold', 'divider']) {
  CASES.push([`head-text-${act}`, act, '目标段文字', 'head']);
  CASES.push([`midpos-text-${act}`, act, '目标段文字', 'mid']);
}
const FIXTURE = CASES.map(([id, , target]) => mk(id, target));
// 光标乱跳判别格（fix_web_caret_jump_insert_paste）：
// 智能前缀夺焦/预览守卫不落点/宿主边界规范化跳段尾。
FIXTURE.push(mk('jumpA', ''), mk('jumpB', '目标段文字'),
  mk('jumpC', ''), mk('jumpD', '原有后文'), mk('jumpE', ''),
  mk('jumpF', ''), mk('jumpG', '后文段落'));
const fixtureZip = zipStore([
  { name: 'memos.json', data: JSON.stringify({ version: 2, exportedAt: TS, memos: FIXTURE, avatars: {} }) },
  { name: 'manifest.json', data: JSON.stringify({ version: 1, attachments: {} }) },
]);

const browser = await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ viewport: { width: 393, height: 852 }, hasTouch: true });
await ctx.addInitScript(() => localStorage.setItem('moment_hint_editor_v1', '1'));
const page = await ctx.newPage();
page.setDefaultTimeout(12000);
page.on('pageerror', (e) => { if (!String(e).includes('ipapi.co')) console.log('PAGEERROR', String(e).slice(0, 140)); });
const wait = (ms) => page.waitForTimeout(ms);
const caretState = () => page.evaluate(() => {
  const sel = window.getSelection();
  let bid = null, off = null, rect = null;
  if (sel.rangeCount) {
    const r = sel.getRangeAt(0);
    let n = r.startContainer;
    const el = n.nodeType === 1 ? n : n.parentElement;
    const host = el && el.closest ? el.closest('[data-bid]') : null;
    bid = host ? host.dataset.bid : null;
    off = r.startOffset;
    const cr = r.getBoundingClientRect();
    rect = { x: Math.round(cr.x), y: Math.round(cr.y) };
  }
  return {
    bid, off, rect,
    active: document.activeElement ? (document.activeElement.className || document.activeElement.tagName) : null,
    panel: !!document.querySelector('.mn-atom-editor'),
    blocks: [...document.querySelectorAll('.editor-body [data-bid]')].map((e) => ({
      bid: e.dataset.bid, btype: e.dataset.btype || '',
      text: e.innerText.replace(/\n/g, '/'),
      y: Math.round(e.getBoundingClientRect().y),
    })),
  };
});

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

const only = process.env.ONLY || '';
for (const [id, act, , pos] of CASES.filter(([i]) => !only || i.includes(only))) {
  await page.goto(base + '?open=' + id, { waitUntil: 'domcontentloaded' });
  await page.waitForSelector(`[data-bid="${id}-t"]`, { timeout: 20000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 20000 });
  await wait(300);
  await page.click(`[data-bid="${id}-t"]`);
  await wait(250);
  if (pos === 'head') await page.keyboard.press('Home');
  else if (pos === 'mid') { await page.keyboard.press('Home'); await page.keyboard.press('ArrowRight'); await page.keyboard.press('ArrowRight'); }
  else await page.keyboard.press('End');
  await wait(150);
  await page.keyboard.type('/');
  await wait(400);
  const row = await page.$(`#slash-panel .slash-row[data-act="${act}"]`);
  if (!row) { chk.ok(`${id} 斜杠行在场`, false, act); continue; }
  await row.click();
  await wait(800);
  let st = await caretState();
  if (st.panel) {
    await page.keyboard.type('甲');
    await wait(200);
    await page.keyboard.press('Enter');
    await wait(700);
    st = await caretState();
  }
  console.log(id, 'caret=', st.bid, 'off=', st.off, 'rect=', JSON.stringify(st.rect),
    'targetY=', (st.blocks.find((b) => b.bid === `${id}-t`) || {}).y,
    'blocks=', JSON.stringify(st.blocks.map((b) => b.bid.replace(id + '-', '') + ':' + b.text)));
  // 光标几何恒在目标段行内（元素边界锚无几何、WebKit
  // 绘到上行行首的真机形态以 rect 不在目标段为判据）
  const tY = (st.blocks.find((b) => b.bid === `${id}-t`) || {}).y;
  chk.ok(`${id} 光标几何在目标段`,
    st.bid === `${id}-t` && st.rect && st.rect.y >= tY - 4 && st.rect.y <= tY + 60 && st.rect.x > 0,
    `caret=${st.bid} rect=${JSON.stringify(st.rect)} targetY=${tY}`);
  // 续打标记：应落目标段（同行续打位）
  await page.keyboard.type('续打标记');
  await wait(600);
  st = await caretState();
  const tgt = st.blocks.find((b) => b.bid === `${id}-t`);
  const elsewhere = st.blocks.filter((b) => b.bid !== `${id}-t` && b.text.includes('续打标记'));
  console.log(id, 'after-type caret=', st.bid, 'target=', JSON.stringify(tgt),
    'elsewhere=', JSON.stringify(elsewhere.map((b) => b.bid)));
  chk.ok(`${id} 续打落目标段同行`,
    !!tgt && tgt.text.includes('续打标记') && elsewhere.length === 0,
    `caret=${st.bid} target=${tgt && tgt.text} elsewhere=${elsewhere.map((b) => b.bid)}`);
  await page.screenshot({ path: `${SHOTDIR}/${id}.png` });
}

// 撤销恢复落点（扩大审计）：插入引用后撤销/重做，
// 光标几何恒在某正文段行内（非 0,0 边界锚）
{
  const id = 'mid-text-quote';
  await page.goto(base + '?open=' + id, { waitUntil: 'domcontentloaded' });
  await page.waitForSelector(`[data-bid="${id}-t"]`, { timeout: 20000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 20000 });
  await wait(300);
  await page.click(`[data-bid="${id}-t"]`);
  await wait(250);
  await page.keyboard.press('End');
  await page.keyboard.type('/');
  await wait(400);
  await page.click('#slash-panel .slash-row[data-act="quote"]');
  await wait(800);
  await page.keyboard.press('Control+z');
  await wait(800);
  let st = await caretState();
  console.log('undo caret=', st.bid, JSON.stringify(st.rect));
  chk.ok('撤销恢复光标几何在段内',
    !!st.bid && st.rect && st.rect.y > 100 && st.rect.x > 0,
    `caret=${st.bid} rect=${JSON.stringify(st.rect)}`);
  await page.keyboard.press('Control+Shift+z');
  await wait(800);
  st = await caretState();
  console.log('redo caret=', st.bid, JSON.stringify(st.rect));
  chk.ok('重做恢复光标几何在段内',
    !!st.bid && st.rect && st.rect.y > 100 && st.rect.x > 0,
    `caret=${st.bid} rect=${JSON.stringify(st.rect)}`);
}

// 多行粘贴落点（扩大审计）：目标段尾粘贴两行文本，
// 光标落粘贴尾同段行内、续打同段
{
  const id = 'mid-text-callout';
  await page.goto(base + '?open=' + id, { waitUntil: 'domcontentloaded' });
  await page.waitForSelector(`[data-bid="${id}-t"]`, { timeout: 20000 });
  await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 20000 });
  await wait(300);
  // 目标段含 callout 原子：点段中会命中原子面开子编辑
  // 面板（单击原子直开面板裁定），粘贴须落在段落文本
  // 面——点段首文本区落焦，面板若开先 Esc 取消。
  const tBox = await page.locator(`[data-bid="${id}-t"]`).boundingBox();
  await page.mouse.click(tBox.x + 8, tBox.y + tBox.height / 2);
  await wait(250);
  if (await page.$('.mn-atom-editor')) {
    await page.keyboard.press('Escape');
    await page.waitForFunction(() => !document.querySelector('.mn-atom-editor'), null, { timeout: 8000 });
    await page.mouse.click(tBox.x + 8, tBox.y + tBox.height / 2);
    await wait(250);
  }
  await page.keyboard.press('End');
  await page.evaluate(() => {
    const dt = new DataTransfer();
    dt.setData('text/plain', '粘贴首行\n粘贴次行');
    document.activeElement.dispatchEvent(new ClipboardEvent('paste',
      { bubbles: true, cancelable: true, clipboardData: dt }));
  });
  await wait(900);
  let st = await caretState();
  console.log('paste caret=', st.bid, JSON.stringify(st.rect),
    JSON.stringify(st.blocks.map((b) => b.bid.replace(id + '-', '') + ':' + b.text)));
  chk.ok('粘贴后光标几何在段内',
    !!st.bid && st.rect && st.rect.y > 100 && st.rect.x > 0,
    `caret=${st.bid} rect=${JSON.stringify(st.rect)}`);
  await page.keyboard.type('续打标记');
  await wait(600);
  st = await caretState();
  chk.ok('粘贴后续打落粘贴段',
    st.blocks.some((b) => b.text.includes('粘贴次行') && b.text.includes('续打标记')),
    JSON.stringify(st.blocks.map((b) => b.text)));
}

// ── 光标乱跳判别格：selection 锚 + caret 矩形 + 续打
// 标记落点三账对账（真移 vs 画错行以标记落点为准）。
{
  const openJump = async (id) => {
    await page.goto(base + '?open=' + id, { waitUntil: 'domcontentloaded' });
    await page.waitForSelector(`[data-bid="${id}-t"]`, { timeout: 20000 });
    await page.waitForFunction(() => !document.querySelector('#mn-splash'), null, { timeout: 20000 });
    await wait(300);
    await page.click(`[data-bid="${id}-t"]`);
    await wait(250);
  };
  const pasteText = (t) => page.evaluate((text) => {
    const dt = new DataTransfer();
    dt.setData('text/plain', text);
    document.activeElement.dispatchEvent(new ClipboardEvent('paste',
      { bubbles: true, cancelable: true, clipboardData: dt }));
  }, t);
  // A 块首多行粘贴首行命中智能前缀：转换保真、终局
  // 光标归粘贴末行（旧口径夺焦回首行末、续打串标题）。
  await openJump('jumpA');
  await pasteText('# 标题行\n正文行');
  await wait(900);
  let st = await caretState();
  console.log('jumpA caret=', st.bid, JSON.stringify(st.rect),
    JSON.stringify(st.blocks.map((b) => b.text)));
  await page.keyboard.type('MARK');
  await wait(600);
  st = await caretState();
  chk.ok('jumpA 智能前缀不夺粘贴落点',
    st.blocks.some((b) => b.text.includes('正文行MARK'))
      && !st.blocks.some((b) => b.text.includes('标题行MARK')),
    JSON.stringify(st.blocks.map((b) => b.text)));
  // B run-host 边界选区规范化：段前边界恒落段首，
  // 不误计整段长跳段尾。
  await openJump('jumpB');
  await page.evaluate(() => {
    const t = document.querySelector('[data-bid="jumpB-t"]');
    const host = t.closest('.run-host');
    const idx = [...host.childNodes].indexOf(t);
    const r = document.createRange();
    r.setStart(host, idx); r.collapse(true);
    const sel = window.getSelection();
    sel.removeAllRanges(); sel.addRange(r);
  });
  await wait(500);
  await page.keyboard.type('MARK');
  await wait(600);
  st = await caretState();
  chk.ok('jumpB 宿主边界规范化落段首',
    st.blocks.some((b) => b.bid === 'jumpB-t' && b.text.startsWith('MARK目标段文字')),
    JSON.stringify(st.blocks.map((b) => b.text)));
  // C 多行粘贴末行 MD 形：目标预览面激活落点，续打
  // 落末行不串上行。
  await openJump('jumpC');
  await pasteText('首行文字\n# 末行标题');
  await wait(1200);
  st = await caretState();
  console.log('jumpC caret=', st.bid, JSON.stringify(st.rect),
    JSON.stringify(st.blocks.map((b) => b.text)));
  await page.keyboard.type('MARK');
  await wait(600);
  st = await caretState();
  chk.ok('jumpC 粘贴末行预览激活落点',
    st.blocks.some((b) => b.text.includes('末行标题') && b.text.includes('MARK'))
      && !st.blocks.some((b) => b.text.includes('首行文字MARK')),
    JSON.stringify(st.blocks.map((b) => b.text)));
  // D 单行粘贴智能前缀 + 光标后原文：caret 按剥离量
  // 映射停粘贴末，不跳段尾越过后文。
  await openJump('jumpD');
  await page.keyboard.press('Home');
  await pasteText('# 标题');
  await wait(900);
  await page.keyboard.type('MARK');
  await wait(600);
  st = await caretState();
  chk.ok('jumpD 单行粘贴智能前缀 caret 映射',
    st.blocks.some((b) => b.text.includes('标题MARK原有后文')),
    JSON.stringify(st.blocks.map((b) => b.text)));
  // E 负对照：手打智能前缀转换后光标仍落转换文末
  // （粘贴保落点不误伤打字路）。
  await openJump('jumpE');
  await page.keyboard.type('# 手打标题');
  await wait(900);
  await page.keyboard.type('MARK');
  await wait(600);
  st = await caretState();
  chk.ok('jumpE 手打智能前缀落点不变',
    st.blocks.some((b) => b.text.includes('手打标题MARK')),
    JSON.stringify(st.blocks.map((b) => b.text)));
  // F 整段填入（DOM 直写 + input，走 inputSync 非 paste
  // 路）多行首行智能前缀：尾行保全拆段、续打落尾行末，
  // 不丢正文行不串标题（内置 fill 形态实证）。
  await openJump('jumpF');
  await page.evaluate(() => {
    const el = document.querySelector('[data-bid="jumpF-t"]');
    el.focus();
    el.innerText = '# 标题行\n正文行';
    const r = document.createRange();
    r.selectNodeContents(el); r.collapse(false);
    const s = getSelection(); s.removeAllRanges(); s.addRange(r);
    el.dispatchEvent(new InputEvent('input',
      { bubbles: true, inputType: 'insertText', data: '# 标题行\n正文行' }));
  });
  await wait(900);
  await page.keyboard.type('MARK');
  await wait(600);
  st = await caretState();
  chk.ok('jumpF 整段填入尾行保全续打落尾行',
    st.blocks.some((b) => b.text.includes('正文行MARK'))
      && !st.blocks.some((b) => b.text.includes('标题行MARK')),
    JSON.stringify(st.blocks.map((b) => b.text)));
  // G 段首逐字打智能前缀于后文前：转换保 caret 相对位
  // 置，续打停标题后后文前，不跳段尾（内置逐字实证）。
  await openJump('jumpG');
  await page.keyboard.press('Home');
  await page.keyboard.type('# 标题');
  await wait(900);
  await page.keyboard.type('MARK');
  await wait(600);
  st = await caretState();
  chk.ok('jumpG 段首逐字智能前缀 caret 映射',
    st.blocks.some((b) => b.text.includes('标题MARK后文段落')),
    JSON.stringify(st.blocks.map((b) => b.text)));
}

await browser.close();
chk.finish('probe_insert_caret_multiline');

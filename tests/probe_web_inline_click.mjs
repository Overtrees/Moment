// Web 同行混排点按进编辑探针（2026-12-14 用户真机图）：
// 一行 Ttt + 引用原子 + 粗体 + 高亮 + 公式 + #标签 + 公式
// + 脚注，红箭头指粗体/高亮、#标签、脚注 7 点击进不了
// 编辑态。两形态同测：
//  A MD 源段（[[moment-…]] 原子语法 + 字面标记，md-hit 预览）
//  B 结构化 children（原子节点 + bool 标记，编辑面涂装）
// 扩大矩阵：普通/粗/斜/删/码/高亮/下划线/链接/标签/脚注/
// 公式/引用/提示/代码/标题/待办/列表原子，逐面真触摸 tap
// （坐标命中，非程序化 dispatch），判读进编辑/落光标/开面板。
// 用法：node tests/probe_web_inline_click.mjs [distDir] [webkit|chromium]
import { webkit, chromium } from 'playwright-core';
import { makeChecker } from './lib/harness.mjs';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

const root = path.dirname(fileURLToPath(import.meta.url));
let distDir = path.join(root, '..', 'rust', 'apps', 'web', 'dist');
if (process.argv[2] && !process.argv[2].startsWith('http')) {
  distDir = path.resolve(process.argv[2]);
}
const ENGINE = process.argv[3] || 'webkit';
const PORT = 8163;
const BASE = `http://localhost:${PORT}/`;
const chk = makeChecker();
const ok = chk.ok;
const L = chk.L;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const T = (text, extra = {}) => ({ text, ...extra });
const atom = (id, type, text, extra = {}) => ({
  id, type, children: [T(text)], ...extra,
});
// A：MD 源段（与图同形 + 扩大项分段）
const mdFig = 'Ttt [[moment-quote:The most]] **文字**==文字== '
  + '[[moment-formula:{}\\nYy]] #文字 [[moment-formula:{}\\nx]] [^7]\n\n[^7]: 脚注文';
const mdMarks = '普文 **粗体** *斜体* ~~删线~~ `代码` ==高亮== '
  + '[链接](https://example.com) #标签 [^1]\n\n[^1]: 注一';
const mdAtoms = '前 [[moment-callout:note:提示文]] [[moment-code:code1]] '
  + '[[moment-heading:{\"attrs\":{\"level\":2}}\\n标题文]] 后';
// B：结构化 children
const structFig = [
  T('Ttt '), atom('a-q', 'quote', 'The most'), T(' '),
  T('文字', { bold: true }), T('文字', { highlight: true }), T(' '),
  atom('a-f1', 'formula', 'Yy'), T(' #文字 '),
  atom('a-f2', 'formula', 'x'), T(' [^7]'),
];
const structMarks = [
  T('普文 '), T('粗体', { bold: true }), T(' '),
  T('斜体', { italic: true }), T(' '),
  T('删线', { strikethrough: true }), T(' '),
  T('代码', { code: true }), T(' '),
  T('高亮', { highlight: true }), T(' '),
  T('下划', { underline: true }), T(' '),
  { type: 'link', url: 'https://example.com', children: [T('链接')] },
  T(' #标签 '), atom('a-q2', 'quote', '引'),
];
const structAtoms = [
  T('前 '), atom('a-c', 'callout', '提示文', { calloutType: 'note' }),
  T(' '), atom('a-code', 'codeBlock', 'code1'), T(' '),
  atom('a-h', 'heading', '标题文', { attrs: { level: 2 } }), T(' '),
  atom('a-todo', 'todo', '待办文'), T(' 后'),
];
const P = (id, children) => ({ id, type: 'paragraph', children });
const FIXTURE = {
  version: 2,
  memos: [{
    id: 'click1', title: '混排点按', pinned: false,
    createdAt: Date.now(), updatedAt: Date.now(),
    doc: [
      P('p-mdfig', [T(mdFig)]),
      P('p-mdmarks', [T(mdMarks)]),
      P('p-mdatoms', [T(mdAtoms)]),
      P('p-stfig', structFig),
      P('p-stmarks', structMarks),
      P('p-statoms', structAtoms),
      P('p-tail', [T('尾段')]),
      P('p-empty', [T('')]),
    ],
  }],
};
const MANIFEST = '{"version":1,"attachments":{}}';
const MIME = { '.html': 'text/html', '.js': 'text/javascript',
  '.wasm': 'application/wasm', '.json': 'application/json',
  '.png': 'image/png', '.css': 'text/css' };
const SEED_HTML = `<!doctype html><meta charset="utf-8"><script>
localStorage.setItem('moment_backend_v1', 'idb');
localStorage.setItem('moment_diag_trace_v1', '1');
const memos = ${JSON.stringify(JSON.stringify(FIXTURE))};
const manifest = ${JSON.stringify(MANIFEST)};
const req = indexedDB.open('moment-web', 1);
req.onupgradeneeded = () => { const db = req.result;
  db.createObjectStore('kv'); db.createObjectStore('attachments'); };
req.onsuccess = () => {
  const db = req.result;
  const tx = db.transaction('kv', 'readwrite');
  tx.objectStore('kv').put(memos, 'memos_json');
  tx.objectStore('kv').put(manifest, 'manifest_raw');
  tx.oncomplete = () => location.replace('/?open=click1');
};
</script>seeding`;
const server = http.createServer((req, res) => {
  let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
  res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');
  res.setHeader('Cross-Origin-Resource-Policy', 'same-origin');
  res.setHeader('Cache-Control', 'no-store');
  if (p === '/__seed.html') {
    res.writeHead(200, { 'Content-Type': 'text/html' });
    res.end(SEED_HTML); return;
  }
  if (p === '/') p = '/index.html';
  const fp = path.join(distDir, p);
  if (!fp.startsWith(distDir) || !fs.existsSync(fp)
    || fs.statSync(fp).isDirectory()) {
    res.writeHead(404); res.end('nf'); return;
  }
  res.writeHead(200, {
    'Content-Type': MIME[path.extname(fp)] || 'application/octet-stream',
  });
  fs.createReadStream(fp).pipe(res);
});
await new Promise((r) => server.listen(PORT, r));

const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'mn-click-'));
const launch = ENGINE === 'chromium' ? chromium : webkit;
const ctx = await launch.launchPersistentContext(dir, {
  viewport: { width: 393, height: 852 },
  hasTouch: true,
  userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) '
    + 'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 '
    + 'Mobile/15E148 Safari/604.1',
});
const page = ctx.pages()[0] || (await ctx.newPage());
page.on('pageerror', (e) => L('[pageerror]', String(e).slice(0, 200)));
await page.goto(BASE + '__seed.html', { waitUntil: 'load' });
await page.waitForFunction(
  () => document.body && document.body.innerText.includes('The most'),
  null, { timeout: 30000, polling: 500 }).catch(() => {});
await sleep(2000);

const dump = await page.evaluate(() => {
  const body = document.querySelector('.editor-body');
  return body ? body.innerHTML.slice(0, 6000) : 'NO BODY';
});
L('DOM:', dump.replace(/\s+/g, ' ').slice(0, 3000));

// 目标定位：按 bid 容器内文本/选择器找中心坐标
async function targetPoint(bid, sel, text) {
  return page.evaluate(({ bid, sel, text }) => {
    const hit = document.querySelector(`.md-hit[data-bids="${bid}"]`);
    const el = document.querySelector(`[data-bid="${bid}"]`);
    const scope = hit || el;
    if (!scope) return { err: 'no scope' };
    let node = null;
    if (sel) {
      const cands = [...scope.querySelectorAll(sel)];
      node = cands.find((c) => !text || c.textContent.includes(text))
        || cands[0] || null;
    }
    if (!node && text) {
      const walker = document.createTreeWalker(scope, NodeFilter.SHOW_TEXT);
      let n;
      while ((n = walker.nextNode())) {
        if (n.textContent.includes(text)) {
          const r = document.createRange();
          const i = n.textContent.indexOf(text);
          r.setStart(n, i); r.setEnd(n, i + text.length);
          const rect = r.getBoundingClientRect();
          return { x: rect.left + rect.width / 2,
            y: rect.top + rect.height / 2,
            tag: n.parentElement.tagName,
            cls: n.parentElement.className };
        }
      }
      return { err: 'text not found' };
    }
    if (!node) return { err: 'sel not found' };
    const rect = node.getBoundingClientRect();
    return { x: rect.left + rect.width / 2, y: rect.top + rect.height / 2,
      tag: node.tagName, cls: String(node.className) };
  }, { bid, sel, text });
}
async function state() {
  return page.evaluate(() => {
    const ae = document.activeElement;
    const sel = window.getSelection();
    const anchor = sel && sel.anchorNode
      ? (sel.anchorNode.nodeType === 1 ? sel.anchorNode
        : sel.anchorNode.parentElement) : null;
    const bidEl = anchor && anchor.closest
      ? anchor.closest('[data-bid]') : null;
    return {
      ae: ae ? ae.tagName + '.' + String(ae.className).slice(0, 40) : '-',
      aeBid: ae && ae.dataset ? (ae.dataset.bid || '-') : '-',
      anchorBid: bidEl ? bidEl.dataset.bid : '-',
      anchorText: anchor ? anchor.textContent.slice(0, 30) : '-',
      collapsed: sel ? sel.isCollapsed : null,
      panel: !!document.querySelector('.mn-atom-editor-wrap'),
      mdsrc: [...document.querySelectorAll('[data-btype="mdsrc"]')]
        .map((e) => e.dataset.bid),
    };
  });
}
async function resetFocus() {
  // 点尾段落焦，再点空白收起，回到未编辑态
  const pt = await targetPoint('p-tail', null, '尾段');
  if (pt.x) await page.touchscreen.tap(pt.x, pt.y);
  await sleep(500);
  await page.keyboard.press('Escape').catch(() => {});
  await sleep(300);
}

const CASES = [
  // [bid, sel, text, 期望: edit|panel]
  ['p-mdfig', null, 'Ttt', 'edit'],
  ['p-mdfig', 'strong', '文字', 'panel'],
  ['p-mdfig', '.moment-highlight', '文字', 'panel'],
  ['p-mdfig', '.mn-tag-text', '#文字', 'panel'],
  ['p-mdfig', '.footnote-ref a', '1', 'panel'],
  ['p-mdfig', '.mn-atom-quote', 'The most', 'panel'],
  ['p-mdfig', '.mn-atom-formula', 'Yy', 'panel'],
  ['p-mdmarks', null, '普文', 'edit'],
  ['p-mdmarks', 'strong', '粗体', 'panel'],
  ['p-mdmarks', 'em', '斜体', 'panel'],
  ['p-mdmarks', 'del, s', '删线', 'panel'],
  ['p-mdmarks', 'code', '代码', 'panel'],
  ['p-mdmarks', '.moment-highlight', '高亮', 'panel'],
  ['p-mdmarks', 'a', '链接', 'panel'],
  ['p-mdmarks', '.mn-tag-text', '#标签', 'panel'],
  ['p-mdmarks', '.footnote-ref a', '1', 'panel'],
  ['p-mdatoms', '.mn-atom-callout', '提示文', 'panel'],
  ['p-mdatoms', '.mn-atom-code', 'code1', 'panel'],
  ['p-mdatoms', '.mn-atom-heading', '标题文', 'panel'],
  ['p-stfig', null, 'Ttt', 'edit'],
  ['p-stfig', 'strong', '文字', 'panel'],
  ['p-stfig', 'mark.moment-highlight', '文字', 'panel'],
  ['p-stfig', '.mn-tag-text', '#文字', 'panel'],
  ['p-stfig', '.mn-atom-quote', 'The most', 'panel'],
  ['p-stfig', '.mn-atom-formula', 'Yy', 'panel'],
  ['p-stmarks', null, '普文', 'edit'],
  ['p-stmarks', 'strong', '粗体', 'panel'],
  ['p-stmarks', 'em', '斜体', 'panel'],
  ['p-stmarks', 's', '删线', 'panel'],
  ['p-stmarks', 'code', '代码', 'panel'],
  ['p-stmarks', 'mark.moment-highlight', '高亮', 'panel'],
  ['p-stmarks', 'u', '下划', 'panel'],
  ['p-stmarks', 'a', '链接', 'panel'],
  ['p-stmarks', '.mn-tag-text', '#标签', 'panel'],
  ['p-statoms', '.mn-atom-callout', '提示文', 'panel'],
  ['p-statoms', '.mn-atom-code', 'code1', 'panel'],
  ['p-statoms', '.mn-atom-heading', '标题文', 'panel'],
  ['p-statoms', '.mn-atom-todo', '待办文', 'panel'],
];

const shotDir = process.env.SHOTDIR || '';
if (shotDir) {
  fs.mkdirSync(shotDir, { recursive: true });
  await page.screenshot({ path: path.join(shotDir, 'before.png') });
}
for (const [bid, sel, text, want] of CASES) {
  await resetFocus();
  const pt = await targetPoint(bid, sel, text);
  if (!pt.x) {
    ok(`${bid} ${sel || text}`, false, JSON.stringify(pt));
    continue;
  }
  await page.touchscreen.tap(pt.x, pt.y);
  await sleep(700);
  const st = await state();
  const entered = want === 'panel' ? st.panel
    : (st.mdsrc.includes(bid) || st.anchorBid === bid
      || st.aeBid === bid);
  ok(`${bid} 点「${text}」(${pt.tag}.${pt.cls}) -> ${want}`, entered,
    JSON.stringify(st));
}
// 保存回写：预览粗体改文保定界、取消不改、编辑面高亮改文
await resetFocus();
{
  const pt = await targetPoint('p-mdfig', 'strong', '文字');
  await page.touchscreen.tap(pt.x, pt.y);
  await sleep(600);
  await page.keyboard.type('粗改');
  await page.keyboard.press('Enter');
  await sleep(800);
  const txt = await page.evaluate(() =>
    document.querySelector('.md-hit[data-bids="p-mdfig"]')?.textContent || '');
  ok('预览粗体面板保存回写', txt.includes('粗改'), txt.slice(0, 60));
}
await resetFocus();
{
  const pt = await targetPoint('p-mdfig', '.mn-tag-text', '#文字');
  await page.touchscreen.tap(pt.x, pt.y);
  await sleep(600);
  await page.keyboard.type('#改标');
  await page.keyboard.press('Escape');
  await sleep(600);
  const txt = await page.evaluate(() =>
    document.querySelector('.md-hit[data-bids="p-mdfig"]')?.textContent || '');
  ok('预览标签面板取消不改', txt.includes('#文字') && !txt.includes('#改标'),
    txt.slice(0, 60));
}
await resetFocus();
{
  const pt = await targetPoint('p-stfig', 'mark.moment-highlight', '文字');
  await page.touchscreen.tap(pt.x, pt.y);
  await sleep(600);
  await page.keyboard.type('亮改');
  await page.keyboard.press('Enter');
  await sleep(900);
  const txt = await page.evaluate(() =>
    document.querySelector('[data-bid="p-stfig"]')?.textContent || '');
  ok('编辑面高亮面板保存回写', txt.includes('亮改'), txt.slice(0, 60));
}
if (shotDir) {
  await page.screenshot({ path: path.join(shotDir, 'after.png') });
}
await ctx.close();
server.close();
chk.finish();

// 线 V：同行原子续打光标几何探针（fix/web-caret-cover-text）
// 真机图：/插入引用→面板保存→同行打 h，蓝色光标约两倍行高
// 压在 h 上。原生光标高度由落点节点行盒决定：落点停在原子
// span 后的元素边界（无后续文本节点）时 WebKit 以原子
// inline-block 面高+行高 strut 绘光标（过高）；落入文本节点
// （ZWSP 锚/续打文本）则为正文行高。本探针以真实样式表夹具
// 量折叠选区矩形（=光标几何）逐型逐落点断言。
import { webkit } from 'playwright-core';
import fs from 'fs';
import { mkdirSync } from 'node:fs';
import { homedir } from 'node:os';
const root = new URL('../rust/apps/web/styles/', import.meta.url).pathname;
const css = ['tokens.css', 'base.css', 'editor.css', 'panels.css'].map(f => fs.readFileSync(root + f, 'utf8')).join('\n');
const SHOTDIR = process.env.SHOTDIR || `${homedir()}/workspace/your_files/web-caret-cover`;
mkdirSync(SHOTDIR, { recursive: true });
const TYPES = [
  ['quote', 'mn-atom mn-atom-quote', '引用文字'],
  ['callout', 'mn-atom mn-atom-callout mn-atom-callout-note', '提示内容'],
  ['code', 'mn-atom mn-atom-code', 'code'],
  ['formula', 'mn-atom mn-atom-formula', 'x+1'],
  ['math', 'mn-atom mn-atom-math', 'x+1'],
  ['heading1', 'mn-atom mn-atom-heading mn-atom-heading1', '标题'],
  ['todo', 'mn-atom mn-atom-todo', '列表项'],
  ['bullet', 'mn-atom mn-atom-bullet', '列表项'],
  ['number', 'mn-atom mn-atom-number', '列表项'],
];
const rows = TYPES.map(([n, cls, t]) =>
  `<div class="row" data-row="${n}"><div class="lbl">${n}</div><p class="host" contenteditable><span class="${cls}" contenteditable="false">${t}</span></p></div>`).join('');
const html = `<!doctype html><meta charset=utf8><style>${css}
body{margin:0;background:#000;font-family:-apple-system,sans-serif}
.editor-body{width:393px;box-sizing:border-box;padding:0 20px;color:var(--text-main);font-size:16px;line-height:1.625}
.row{border-bottom:1px dashed #555;padding:10px 0}.lbl{font-size:11px;color:#f66}
.host{margin:0;outline:none;caret-color:#0a84ff}
</style><div class="editor-body"><div class="row" data-row="plain"><div class="lbl">plain</div><p class="host" contenteditable>普通文本h</p></div>${rows}</div>`;
const b = await webkit.launch();
const p = await b.newPage({ viewport: { width: 430, height: 1200 }, deviceScaleFactor: 2 });
await p.setContent(html); await p.waitForTimeout(400);
// 直测修复后 rangePoint（抽 selection.js 锚+映射函数段注入）：
// 原子尾偏移落点须文本节点（ZWSP 锚/续打正文）、矩形高=行高。
const selJs = fs.readFileSync(new URL('../rust/apps/web/src/editor/js/selection.js', import.meta.url).pathname, 'utf8');
const seg = selJs.slice(selJs.indexOf('function caretAnchorAfterEl'), selJs.indexOf('function posFromNode'));
const rp = await p.evaluate((seg) => {
  eval(seg + ';window.__rp = rangePoint;');
  const out = [];
  for (const row of document.querySelectorAll('.row[data-row]:not([data-row="plain"])')) {
    const host = row.querySelector('.host');
    const atom = host.querySelector('span.mn-atom');
    const plainLen = atom.textContent.length;
    for (const [form, off] of [['atom-end', plainLen], ['atom-start', 0]]) {
      const [n, o] = window.__rp(host, off);
      const r = document.createRange(); r.setStart(n, o); r.collapse(true);
      const rects = [...r.getClientRects()];
      out.push({ name: row.dataset.row, form, nodeType: n.nodeType,
        text: n.nodeType === 3 ? JSON.stringify(n.textContent) : n.nodeName,
        off: o, nRects: rects.length,
        h: rects.length ? Math.round(rects[0].height) : 0 });
    }
  }
  // 标记面尾/空文原子/<br> 两侧同机制
  const extra = document.createElement('div');
  extra.innerHTML = '<p class="host" contenteditable><strong>粗体</strong></p>'
    + '<p class="host" contenteditable><span class="mn-atom mn-atom-divider"></span></p>'
    + '<p class="host" contenteditable>甲<br>乙</p>';
  document.querySelector('.editor-body').appendChild(extra);
  const hosts = extra.querySelectorAll('.host');
  for (const [name, host, off] of [['mark-end', hosts[0], 2], ['empty-atom', hosts[1], 1],
      ['br-before', hosts[2], 1], ['br-after', hosts[2], 2]]) {
    const [n, o] = window.__rp(host, off);
    const r = document.createRange(); r.setStart(n, o); r.collapse(true);
    const rects = [...r.getClientRects()];
    out.push({ name, form: 'rangePoint', nodeType: n.nodeType,
      text: n.nodeType === 3 ? JSON.stringify(n.textContent) : n.nodeName,
      off: o, nRects: rects.length, h: rects.length ? Math.round(rects[0].height) : 0 });
  }
  return out;
}, seg);
console.table(rp);
const rpBad = rp.filter(r => r.nodeType !== 3 || r.nRects < 1 || r.h > 26);
if (rpBad.length) { console.error('FAIL rangePoint anchor', rpBad); process.exitCode = 1; }
else console.log('PASS rangePoint anchors: all text-node, caret h<=26');
const res = await p.evaluate(() => {
  const rectOf = (node, off) => {
    const r = document.createRange(); r.setStart(node, off); r.collapse(true);
    const rects = [...r.getClientRects()];
    const sel = getSelection(); sel.removeAllRanges(); sel.addRange(r);
    const sr = sel.getRangeAt(0).getBoundingClientRect();
    return { n: rects.length, h: Math.round(sr.height * 10) / 10, w: Math.round(sr.width * 10) / 10,
      top: Math.round(sr.top * 10) / 10, left: Math.round(sr.left * 10) / 10 };
  };
  const out = [];
  for (const row of document.querySelectorAll('.row')) {
    const host = row.querySelector('.host'); host.focus();
    const name = row.dataset.row;
    if (name === 'plain') {
      const t = host.firstChild;
      out.push({ name, form: 'text-after-h', ...rectOf(t, t.length), hostH: host.getBoundingClientRect().height });
      continue;
    }
    const atom = host.querySelector('span.mn-atom');
    const atomR = atom.getBoundingClientRect();
    // A 元素边界（现行 rangePoint 原子尾落点）
    out.push({ name, form: 'elem-boundary', ...rectOf(host, 1), atomH: Math.round(atomR.height), atomTop: Math.round(atomR.top) });
    // B ZWSP 锚文本节点
    const zw = document.createTextNode('\u200b'); host.appendChild(zw);
    out.push({ name, form: 'zwsp-0', ...rectOf(zw, 0), atomH: Math.round(atomR.height) });
    out.push({ name, form: 'zwsp-1', ...rectOf(zw, 1), atomH: Math.round(atomR.height) });
    // C 续打 h（ZWSP 前插入，caretAnchor 口径打字落锚前）
    const h = document.createTextNode('h'); host.insertBefore(h, zw);
    out.push({ name, form: 'h-before', ...rectOf(h, 0), atomH: Math.round(atomR.height) });
    out.push({ name, form: 'h-after', ...rectOf(h, 1), atomH: Math.round(atomR.height) });
    const hr = document.createRange(); hr.selectNodeContents(h);
    const hRect = hr.getBoundingClientRect();
    out[out.length - 1].hLeft = Math.round(hRect.left); out[out.length - 1].hRight = Math.round(hRect.right);
    out[out.length - 1].hTop = Math.round(hRect.top); out[out.length - 1].hH = Math.round(hRect.height);
  }
  return out;
});
console.table(res);
await p.screenshot({ path: SHOTDIR + '/caret-fixture.png', fullPage: true });
await b.close();
const plain = res.find(r => r.name === 'plain');
console.log('plain caret h=', plain.h);
const bad = res.filter(r => r.form !== 'elem-boundary' && r.h > plain.h + 2);
if (bad.length) { console.error('FAIL caret too tall', bad); process.exitCode = 1; }
else console.log('PASS caret geometry: text-node anchors = body line height');

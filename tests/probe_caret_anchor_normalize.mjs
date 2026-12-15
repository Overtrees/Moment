// 线 C：选区锚规范化夹具探针（fix/web-head-atom-caret-cover）。
// 真机 Safari：行首引用原子后打字光标盖字、删空后光标跳行末。
// 定因：原生点按落 [ZWSP,1] 锚后，续打落锚后亲和贴原子面；
// 删空后再退格删隐形 ZWSP 本体，锚坠元素边界绘行末。
// 本探针抽 selection.js 锚/映射/规范化函数段注入真实样式夹具，
// 五型逐型模拟三原生形态（锚后/元素边界/原子内）断言规范化
// 回文本锚、光标高<=26、left 贴原子右缘不跳行末；再真打字/
// 真删除（execCommand）验续打落锚前、删空锚不坠边界。
import { webkit } from 'playwright-core';
import fs from 'fs';
const root = new URL('../rust/apps/web/styles/', import.meta.url).pathname;
const css = ['tokens.css', 'base.css', 'editor.css', 'panels.css']
  .map((f) => fs.readFileSync(root + f, 'utf8')).join('\n');
const TYPES = [
  ['quote', 'mn-atom mn-atom-quote', 'The'],
  ['callout', 'mn-atom mn-atom-callout mn-atom-callout-note', '提示内容'],
  ['code', 'mn-atom mn-atom-code', 'code'],
  ['formula', 'mn-atom mn-atom-formula', 'x+1'],
  ['math', 'mn-atom mn-atom-math', 'x+1'],
];
const rows = TYPES.map(([n, cls, t]) =>
  `<div class="run-host" contenteditable><div data-bid="p-${n}"><span class="${cls}" contenteditable="false">${t}</span>\u200b</div></div>`).join('');
const html = `<!doctype html><meta charset=utf8><style>${css}
body{margin:0;background:#000;font-family:-apple-system,sans-serif}
.editor-body{width:393px;box-sizing:border-box;padding:0 20px;color:var(--text-main);font-size:16px;line-height:1.625}
.run-host{outline:none;caret-color:#0a84ff;margin:8px 0}
</style><div class="editor-body">${rows}</div>`;
const selJs = fs.readFileSync(
  new URL('../rust/apps/web/src/editor/js/selection.js', import.meta.url).pathname, 'utf8');
// 抽锚单点+rangePoint+posFromNode+nodeBlockEl+placeNativeAt+normalize 段
// （至 beforeinput 钩注释前，钩子本体由静态锁 §115 锁）。
const seg = selJs.slice(selJs.indexOf('function caretAnchorAfterEl'),
  selJs.indexOf('// 输入前规范化'));
const b = await webkit.launch();
const p = await b.newPage({ viewport: { width: 430, height: 900 } });
await p.setContent(html);
await p.waitForTimeout(300);
const out = await p.evaluate((seg) => {
  // 桥全局桩（与桥内同语义最小面）：root/composing/mnNote/hostOf/
  // isSrcBlock/mdTextUpto（源码坐标：文本剥 ZWSP、<br> 计 1）。
  window.root = document.querySelector('.editor-body');
  window.composing = false;
  window.__notes = [];
  window.mnNote = (s) => window.__notes.push(s);
  window.hostOf = (el) => el.closest('.run-host') || el;
  window.isSrcBlock = () => false;
  window.mdTextUpto = (el, node, off) => {
    let s = '';
    const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT);
    let n;
    while ((n = walker.nextNode())) {
      if (n === node) {
        if (n.nodeType === 3) s += n.textContent.slice(0, off).replace(/\u200b/g, '');
        else {
          // 元素边界：offset 前子节点全文
          let sub = '';
          for (let i = 0; i < off && i < n.childNodes.length; i++) {
            sub += n.childNodes[i].textContent.replace(/\u200b/g, '');
          }
          s = sub;
        }
        return s;
      }
      if (n.nodeType === 3) s += n.textContent.replace(/\u200b/g, '');
      else if (n.tagName === 'BR') s += '\n';
    }
    return s;
  };
  eval(seg + ';window.__norm = normalizeCaretAnchor;');
  const res = [];
  const snap = (name, form) => {
    const sel = getSelection();
    const r = sel.rangeCount ? sel.getRangeAt(0) : null;
    const rects = r ? [...r.getClientRects()] : [];
    const blk = document.querySelector(`[data-bid="p-${name}"]`);
    const atom = blk.querySelector('span.mn-atom');
    res.push({ name, form, anchorType: sel.anchorNode?.nodeType,
      anchorText: sel.anchorNode?.nodeType === 3 ? JSON.stringify(sel.anchorNode.textContent) : sel.anchorNode?.nodeName,
      anchorOff: sel.anchorOffset, nRects: rects.length,
      h: rects.length ? Math.round(rects[0].height) : 0,
      left: rects.length ? Math.round(rects[0].left) : -1,
      atomRight: atom ? Math.round(atom.getBoundingClientRect().right) : null,
      blkRight: Math.round(blk.getBoundingClientRect().right),
      kids: [...blk.childNodes].map((n) => n.nodeType === 3 ? 'T:' + JSON.stringify(n.textContent) : 'E:' + n.className) });
  };
  const setSel = (node, off) => {
    const r = document.createRange(); r.setStart(node, off); r.collapse(true);
    const sel = getSelection(); sel.removeAllRanges(); sel.addRange(r);
  };
  for (const blk of document.querySelectorAll('[data-bid]')) {
    const name = blk.dataset.bid.slice(2);
    blk.closest('.run-host').focus();
    const atom = blk.querySelector('span.mn-atom');
    const zw = blk.lastChild;
    // 形态①点按落锚后 [ZWSP,1]
    setSel(zw, 1); window.__norm('fixture');
    snap(name, 'after-zwsp->norm');
    // 真打字续打（execCommand insertText 原生落字）
    document.execCommand('insertText', false, 'abcd');
    snap(name, 'typed');
    // 逐字真删除至空
    for (let i = 0; i < 4; i++) document.execCommand('delete');
    snap(name, 'deleted-empty');
    window.__norm('fixture');
    snap(name, 'deleted-empty->norm');
    // 形态②元素边界 [div,1]（删锚坠落形态）
    setSel(blk, 1); window.__norm('fixture');
    snap(name, 'boundary->norm');
    // 形态③原子内文本锚（面内尾）
    setSel(atom.firstChild, atom.firstChild.textContent.length);
    window.__norm('fixture');
    snap(name, 'in-face->norm');
  }
  return { res, notes: window.__notes };
}, seg);
for (const r of out.res) console.log(JSON.stringify(r));
console.log('notes:', out.notes.length, out.notes[0] || '');
await b.close();
const bad = out.res.filter((r) => r.anchorType !== 3 || r.nRects < 1 || r.h > 26
  || r.left > r.blkRight - 40
  || (r.form.endsWith('->norm') && r.anchorOff !== 0 && !r.anchorText.includes('abcd')));
if (bad.length) { console.error('FAIL normalize', JSON.stringify(bad)); process.exitCode = 1; }
else console.log('PASS caret anchor normalize: five types, no boundary/after-zwsp caret');

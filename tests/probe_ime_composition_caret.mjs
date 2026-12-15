// 九宫格拼音组词预览光标压文本探针
// （fix_web_ime_composition_caret，用户真机 2026-12-15
// 12:23 Web 生产戳 110893374d：混排引用原子后长拼音
// 组词折行，蓝光标压第二行末字字形中间差一字）。
// 定因口径：桌面双引擎同景不复现，差异面为 iOS Safari
// IME 对 marked text 与尾随 ZWSP 锚同节点的选区亲和；
// 根治 = compositionstart 摘除光标正后方 ZWSP 锚、
// compositionend 空节点恢复。本探针抽 selection.js 全段
// 注入真实样式夹具，四落点（原子后/段首锚/文本尾锚/
// 无锚负对照）逐拍真组字：Chromium 走 CDP
// Input.imeSetComposition 真组字序列，WebKit 走合成
// composition 事件 + insertText 替换（既有组字探针口
// 径）；断言组字中 marked 节点无 ZWSP、光标贴末字右
// 缘不压字、选词上屏文本保真、取消组字锚恢复。
import { webkit, chromium } from 'playwright-core';
import { exe } from './lib/launch.mjs';
import fs from 'fs';
const root = new URL('../rust/apps/web/styles/', import.meta.url).pathname;
const css = ['tokens.css', 'base.css', 'editor.css', 'panels.css']
  .map((f) => fs.readFileSync(root + f, 'utf8')).join('\n');
const PINYIN = 'ji jing de ge ge gei de heng ming min';
const STEPS = ['ji', 'ji jing de ge', 'ji jing de ge ge gei de heng ming',
  'ji jing de ge ge gei de heng ming mi', PINYIN];
const html = `<!doctype html><meta charset=utf8><style>${css}
body{margin:0;font-family:-apple-system,sans-serif}
.editor-body{width:393px;box-sizing:border-box;padding:0 16px;font-size:17px;line-height:1.625}
.run-host{outline:none;caret-color:#0a84ff;margin:10px 0}
</style><div class="editor-body">
<div class="run-host" contenteditable id="h-atom"><div data-bid="p-atom">你定你的<span class="mn-atom mn-atom-quote" contenteditable="false">“ hey</span>​</div></div>
<div class="run-host" contenteditable id="h-head"><div data-bid="p-head">​</div></div>
<div class="run-host" contenteditable id="h-tail"><div data-bid="p-tail">普通文本​</div></div>
<div class="run-host" contenteditable id="h-plain"><div data-bid="p-plain">普通文本</div></div>
</div>`;
const selJs = fs.readFileSync(
  new URL('../rust/apps/web/src/editor/js/selection.js', import.meta.url).pathname, 'utf8');
const fails = [];
const ok = (name, cond, extra = '') => {
  console.log(cond ? '✓' : '✗ FAIL', name, extra);
  if (!cond) fails.push(name);
};
async function snap(page) {
  return page.evaluate(() => {
    const sel = getSelection();
    const r = sel.rangeCount ? sel.getRangeAt(0) : null;
    const rects = r ? [...r.getClientRects()] : [];
    const an = sel.anchorNode;
    let lastChar = null;
    if (an && an.nodeType === 3) {
      const t = an.textContent.replace(/​+$/, '');
      if (t.length) {
        const rr = document.createRange();
        rr.setStart(an, t.length - 1); rr.setEnd(an, t.length);
        const q = rr.getClientRects();
        if (q.length) lastChar = { left: q[0].left, right: q[0].right, top: q[0].top };
      }
    }
    return { collapsed: sel.isCollapsed,
      anchor: an && an.nodeType === 3 ? an.textContent : (an ? an.nodeName : null),
      aOff: sel.anchorOffset,
      caret: rects.length
        ? { left: rects[rects.length - 1].left, top: rects[rects.length - 1].top,
            h: rects[rects.length - 1].height } : null,
      lastChar, notes: window.__notes.slice() };
  });
}
async function setup(page) {
  await page.setContent(html);
  await page.waitForTimeout(250);
  await page.evaluate((selJs) => {
    window.root = document.querySelector('.editor-body');
    window.__notes = [];
    window.mnNote = (s) => window.__notes.push(s);
    window.onGlobal = (t, ev, fn, opts) => t.addEventListener(ev, fn, opts);
    window.dioxus = { send: () => {} };
    window.hostOf = (el) => el.closest('.run-host') || el;
    window.isSrcBlock = () => false;
    window.editableBlocks = () => [...document.querySelectorAll('[data-bid]')];
    window.unitOf = () => null;
    window.resetComposing = () => {};
    window.mdTextUpto = (el, node, off) => {
      let s = '';
      const w = document.createTreeWalker(el, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT);
      let n;
      while ((n = w.nextNode())) {
        if (n === node) {
          if (n.nodeType === 3) s += n.textContent.slice(0, off).replace(/​/g, '');
          return s;
        }
        if (n.nodeType === 3) s += n.textContent.replace(/​/g, '');
        else if (n.tagName === 'BR') s += '\n';
      }
      return s;
    };
    // 桥组字标志桩：core.js 的 composing/composingBid/
    // lastFocusBid/focusUnit/slashFollowBid 自由变量面。
    eval('var composing = false; var composingBid = null;'
      + 'var lastFocusBid = null; var focusUnit = null; var slashFollowBid = null;'
      + 'window.__setComposing = (v) => { composing = v; };'
      + selJs);
    // core 组字标志监听同构（先于 selection 钩注册序在
    // 真桥由 core 先行，此处补注册于后不影响摘锚判据）。
    window.root.addEventListener('compositionstart', () => window.__setComposing(true));
    window.root.addEventListener('compositionend', () => window.__setComposing(false));
  }, selJs);
}
async function focusEnd(page, hid) {
  await page.evaluate((hid) => {
    const host = document.getElementById(hid);
    host.focus();
    const blk = host.firstElementChild;
    const sel = getSelection();
    const r = document.createRange();
    const last = blk.lastChild;
    if (last.nodeType === 3) {
      const vis = last.textContent.replace(/​+$/, '').length;
      r.setStart(last, vis);
    } else r.setStartAfter(last);
    r.collapse(true);
    sel.removeAllRanges(); sel.addRange(r);
  }, hid);
}
async function runCase(engineName, hid, label, expectDetach) {
  const browser = engineName === 'chromium'
    ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
    : await webkit.launch();
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
  const page = await ctx.newPage();
  await setup(page);
  await focusEnd(page, hid);
  if (engineName === 'chromium') {
    const cdp = await ctx.newCDPSession(page);
    for (const s of STEPS) {
      await cdp.send('Input.imeSetComposition',
        { text: s, selectionStart: s.length, selectionEnd: s.length });
      await page.waitForTimeout(70);
      const st = await snap(page);
      ok(`${engineName} ${label} 组字「${s.slice(-8)}」marked 无 ZWSP`,
        st.anchor !== null && !st.anchor.includes('​'), JSON.stringify(st.anchor));
      ok(`${engineName} ${label} 组字「${s.slice(-8)}」光标贴末字右缘不压字`,
        st.caret && st.lastChar && st.caret.left >= st.lastChar.right - 1.5
          && Math.abs(st.caret.top - st.lastChar.top) < 2,
        `caret=${JSON.stringify(st.caret)} last=${JSON.stringify(st.lastChar)}`);
    }
    await cdp.send('Input.insertText', { text: '基金的哥哥给的很命名' });
    await page.waitForTimeout(120);
    const st = await snap(page);
    ok(`${engineName} ${label} 选词上屏文本保真`,
      st.anchor !== null && st.anchor.endsWith('基金的哥哥给的很命名'),
      JSON.stringify(st.anchor));
    ok(`${engineName} ${label} 摘锚 Diag 在册`,
      st.notes.some((n) => n.includes('ime caret anchor detach')) === expectDetach,
      st.notes.filter((n) => n.includes('ime caret')).join(' | '));
  } else {
    await page.evaluate(() => document.activeElement.dispatchEvent(
      new CompositionEvent('compositionstart', { bubbles: true, data: '' })));
    let prev = '';
    for (const s of STEPS) {
      await page.evaluate((s) => document.activeElement.dispatchEvent(
        new CompositionEvent('compositionupdate', { bubbles: true, data: s })), s);
      if (prev) for (let i = 0; i < prev.length; i++) await page.keyboard.press('Backspace');
      await page.keyboard.insertText(s);
      prev = s;
      await page.waitForTimeout(70);
      const st = await snap(page);
      ok(`${engineName} ${label} 组字「${s.slice(-8)}」marked 无 ZWSP`,
        st.anchor !== null && !st.anchor.includes('​'), JSON.stringify(st.anchor));
      ok(`${engineName} ${label} 组字「${s.slice(-8)}」光标贴末字右缘不压字`,
        st.caret && st.lastChar && st.caret.left >= st.lastChar.right - 1.5
          && Math.abs(st.caret.top - st.lastChar.top) < 2,
        `caret=${JSON.stringify(st.caret)} last=${JSON.stringify(st.lastChar)}`);
    }
    for (let i = 0; i < prev.length; i++) await page.keyboard.press('Backspace');
    await page.keyboard.insertText('基金的哥哥给的很命名');
    await page.evaluate(() => document.activeElement.dispatchEvent(
      new CompositionEvent('compositionend', { bubbles: true, data: '基金的哥哥给的很命名' })));
    await page.waitForTimeout(120);
    const st = await snap(page);
    ok(`${engineName} ${label} 选词上屏文本保真`,
      st.anchor !== null && st.anchor.endsWith('基金的哥哥给的很命名'),
      JSON.stringify(st.anchor));
    ok(`${engineName} ${label} 摘锚 Diag 在册`,
      st.notes.some((n) => n.includes('ime caret anchor detach')) === expectDetach,
      st.notes.filter((n) => n.includes('ime caret')).join(' | '));
  }
  await browser.close();
}
// 取消组字：段首锚摘除后删空 marked、compositionend
// 空节点恢复 ZWSP 锚、光标回锚前几何落点。
async function runCancel() {
  const browser = await webkit.launch();
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
  const page = await ctx.newPage();
  await setup(page);
  await focusEnd(page, 'h-head');
  await page.evaluate(() => document.activeElement.dispatchEvent(
    new CompositionEvent('compositionstart', { bubbles: true, data: '' })));
  await page.keyboard.insertText('ji');
  await page.waitForTimeout(70);
  await page.keyboard.press('Backspace');
  await page.keyboard.press('Backspace');
  await page.evaluate(() => document.activeElement.dispatchEvent(
    new CompositionEvent('compositionend', { bubbles: true, data: '' })));
  await page.waitForTimeout(120);
  const st = await snap(page);
  ok('webkit 取消组字锚恢复', st.anchor === '​' && st.aOff === 0 && !!st.caret,
    JSON.stringify(st));
  await browser.close();
}
for (const engine of ['chromium', 'webkit']) {
  await runCase(engine, 'h-atom', '原子后', true);
  await runCase(engine, 'h-head', '段首锚', true);
  await runCase(engine, 'h-tail', '文本尾锚', true);
  await runCase(engine, 'h-plain', '无锚负对照', false);
}
await runCancel();
if (fails.length) { console.error('FAIL ime composition caret', fails.join('; ')); process.exitCode = 1; }
else console.log('PASS ime composition caret: detach/restore + caret at marked end, both engines');

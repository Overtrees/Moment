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
// 标题骨架嵌套形态（md-heading-line 包裹 span 内
// md-skel+独立锚节点，bc-ime-confirm 回归）：分段
// 上屏 biao→标、ti→题 须落骨架后成「# 标题」
// （骨架尾空格 nbsp 承载、与真 DOM 同形），摘锚
// form=node 不得误入空段 br 占位（选区复位骨架前
// 致 marked 落段首、首段上屏丢）。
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
<div class="run-host" contenteditable id="h-headskel"><div data-bid="p-headskel" data-btype="mdsrc"><span class="md-heading-line md-heading-h1"><span class="md-skel" contenteditable="false">#&nbsp;</span>​</span></div></div>
<div class="run-host" contenteditable id="h-plain"><div data-bid="p-plain">普通文本</div></div>
<div class="run-host" contenteditable id="h-sibling"><div data-bid="p-sibling">普通文本<!--x-->\u200b</div></div>
<div class="run-host" contenteditable id="h-double"><div data-bid="p-double">普通文本\u200b\u200b</div></div>
<div class="run-host" contenteditable id="h-select"><div data-bid="p-select">普通文本\u200b</div></div>
<div class="run-host" contenteditable id="h-srcbound"><div data-bid="p-srcbound" data-btype="mdsrc">\u200b</div></div>
<div class="run-host" contenteditable id="h-longmid"><div data-bid="p-longmid">${'超长段落正文反复铺陈用于折行量测'.repeat(6)}<span class="mn-atom mn-atom-quote" contenteditable="false">“ hey</span>\u200b</div></div>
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
      lastChar, notes: window.__notes.slice(),
      block: an && an.parentElement && an.parentElement.closest('[data-bid]')
        ? an.parentElement.closest('[data-bid]').textContent : null,
      docSel: document.querySelector('.editor-body').classList.contains('mn-doc-selected') };
  });
}
async function setup(page) {
  await page.setContent(html);
  await page.waitForTimeout(250);
  await page.evaluate((selJs) => {
    document.body.addEventListener('compositionstart', () => window.__setComposing && window.__setComposing(true));
    document.body.addEventListener('compositionend', () => window.__setComposing && window.__setComposing(false));
    window.root = document.body;
    window.__notes = [];
    window.mnNote = (s) => window.__notes.push(s);
    window.onGlobal = (t, ev, fn, opts) => t.addEventListener(ev, fn, opts);
    window.dioxus = { send: () => {} };
    window.hostOf = (el) => el.closest('.run-host') || el;
    window.isSrcBlock = () => false;
    window.editableBlocks = () => [...document.querySelectorAll('[data-bid]')];
    window.unitOf = () => null;
    window.resetComposing = () => {};
    window.allUnits = () => [...document.querySelectorAll('[data-bid]')];
    window.unitBids = (el) => (el.dataset && el.dataset.bid ? [el.dataset.bid] : null);
    window.clipSpanIsDocWide = () => false;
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
    // core 组字标志监听同构：真桥 core 先于 selection
    // 注册，夹具同序（先注册、运行时 __setComposing 已
    // 定义），composing 标志在 selection 钩前置位。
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
async function focusMode(page, hid, mode) {
  if (!mode) return focusEnd(page, hid);
  await page.evaluate(([hid, mode]) => {
    const host = document.getElementById(hid);
    host.focus();
    const blk = host.firstElementChild;
    const sel = getSelection();
    const r = document.createRange();
    if (mode === 'sibling') {
      const first = blk.firstChild;
      r.setStart(first, first.textContent.length);
    } else if (mode === 'select') {
      const t = blk.firstChild;
      r.setStart(t, 2); r.setEnd(t, 4);
      sel.removeAllRanges(); sel.addRange(r); return;
    } else if (mode === 'boundary') {
      r.setStart(blk, 0);
    }
    r.collapse(true);
    sel.removeAllRanges(); sel.addRange(r);
  }, [hid, mode]);
}
async function runCase(engineName, hid, label, expectDetach, mode) {
  const browser = engineName === 'chromium'
    ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
    : await webkit.launch();
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
  const page = await ctx.newPage();
  await setup(page);
  await focusMode(page, hid, mode);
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
  await runCase(engine, 'h-sibling', '独立锚节点', true, 'sibling');
  await runCase(engine, 'h-double', '双锚串', true);
  await runCase(engine, 'h-select', '选区替换组字', true, 'select');
  await runCase(engine, 'h-srcbound', '源码态边界光标', true, 'boundary');
  await runCase(engine, 'h-longmid', '超长段原子后', true);
}
await runCancel();
// 标题骨架嵌套形态分段上屏（bc-ime-confirm 回归锁）：
// 块内唯一子节点是 .md-heading-line 包裹 span，旧 br
// 判据误判空段、选区复位包裹起点，组字落段首。
async function focusHeadSkel(page) {
  await page.evaluate(() => {
    const host = document.getElementById('h-headskel');
    host.focus();
    const zwsp = host.querySelector('.md-heading-line').lastChild;
    const sel = getSelection();
    const r = document.createRange();
    r.setStart(zwsp, 0); r.collapse(true);
    sel.removeAllRanges(); sel.addRange(r);
  });
}
const headState = (page) => page.evaluate(() => {
  const blk = document.querySelector('[data-bid="p-headskel"]');
  const sel = getSelection();
  return { text: blk.textContent, brs: blk.querySelectorAll('br').length,
    anchor: sel.anchorNode && sel.anchorNode.nodeType === 3 ? sel.anchorNode.textContent : null,
    aOff: sel.anchorOffset, notes: window.__notes.slice() };
});
async function runHeadSkel(engineName) {
  const browser = engineName === 'chromium'
    ? await chromium.launch({ executablePath: exe, args: ['--no-sandbox'] })
    : await webkit.launch();
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
  const page = await ctx.newPage();
  await setup(page);
  await focusHeadSkel(page);
  if (engineName === 'chromium') {
    const cdp = await ctx.newCDPSession(page);
    await cdp.send('Input.imeSetComposition',
      { text: 'biao', selectionStart: 4, selectionEnd: 4 });
    await page.waitForTimeout(120);
    let st = await headState(page);
    ok('chromium 标题骨架组字落骨架后（marked 无 ZWSP、无 br）',
      st.text === '#\u00a0biao' && st.brs === 0 && st.anchor === 'biao' && st.aOff === 4,
      JSON.stringify(st));
    await cdp.send('Input.insertText', { text: '标' });
    await page.waitForTimeout(120);
    st = await headState(page);
    ok('chromium 标题骨架首段上屏落点（# 标、光标字后）',
      st.text === '#\u00a0标' && st.anchor !== null && st.anchor.endsWith('标')
        && st.aOff === st.anchor.length, JSON.stringify(st));
    await cdp.send('Input.imeSetComposition',
      { text: 'ti', selectionStart: 2, selectionEnd: 2 });
    await page.waitForTimeout(120);
    await cdp.send('Input.insertText', { text: '题' });
    await page.waitForTimeout(120);
  } else {
    const seg = async (pinyin, ch) => {
      await page.evaluate((p) => {
        const ae = document.activeElement;
        ae.dispatchEvent(new CompositionEvent('compositionstart', { bubbles: true, data: '' }));
        ae.dispatchEvent(new CompositionEvent('compositionupdate', { bubbles: true, data: p }));
      }, pinyin);
      await page.keyboard.insertText(pinyin);
      await page.waitForTimeout(70);
      for (let i = 0; i < pinyin.length; i++) await page.keyboard.press('Backspace');
      await page.keyboard.insertText(ch);
      await page.evaluate((c) => document.activeElement.dispatchEvent(
        new CompositionEvent('compositionend', { bubbles: true, data: c })), ch);
      await page.waitForTimeout(70);
    };
    await seg('biao', '标');
    let st = await headState(page);
    ok('webkit 标题骨架首段上屏落点（# 标、光标字后）',
      st.text === '#\u00a0标' && st.anchor !== null && st.anchor.endsWith('标')
        && st.aOff === st.anchor.length, JSON.stringify(st));
    await seg('ti', '题');
  }
  const st = await headState(page);
  ok(engineName + ' 标题骨架分段上屏内容完整（# 标题、无 ZWSP/br）',
    st.text === '#\u00a0标题' && st.brs === 0, JSON.stringify(st));
  ok(engineName + ' 标题骨架摘锚 form=node（不误入 br 占位）',
    st.notes.some((n) => n.includes('ime caret anchor detach') && n.includes('form=node'))
      && !st.notes.some((n) => n.includes('form=br')),
    st.notes.filter((n) => n.includes('ime caret')).join(' | '));
  await browser.close();
}
// 标题骨架取消组字：空节点恢复 ZWSP 锚、光标回锚前、
// 骨架不破、无 br 残留。
async function runHeadSkelCancel() {
  const browser = await webkit.launch();
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
  const page = await ctx.newPage();
  await setup(page);
  await focusHeadSkel(page);
  await page.evaluate(() => document.activeElement.dispatchEvent(
    new CompositionEvent('compositionstart', { bubbles: true, data: '' })));
  await page.keyboard.insertText('ji');
  await page.waitForTimeout(70);
  await page.keyboard.press('Backspace');
  await page.keyboard.press('Backspace');
  await page.evaluate(() => document.activeElement.dispatchEvent(
    new CompositionEvent('compositionend', { bubbles: true, data: '' })));
  await page.waitForTimeout(120);
  const st = await headState(page);
  ok('webkit 标题骨架取消组字锚恢复（# +ZWSP、光标锚前、无 br）',
    st.text === '#\u00a0\u200b' && st.anchor === '\u200b' && st.aOff === 0 && st.brs === 0,
    JSON.stringify(st));
  await browser.close();
}
await runHeadSkel('chromium');
await runHeadSkel('webkit');
await runHeadSkelCancel();

// 跨块涂装类组字期撤除：全选后直接组字，marked 预览
// 不被 ::selection 背景盖（compositionstart 同拍清类）。
{
  const browser = await webkit.launch();
  const ctx = await browser.newContext({ viewport: { width: 393, height: 852 } });
  const page = await ctx.newPage();
  await setup(page);
  await focusEnd(page, 'h-plain');
  await page.evaluate(() => {
    document.querySelector('.editor-body').classList.add('mn-doc-selected');
    document.activeElement.dispatchEvent(
      new CompositionEvent('compositionstart', { bubbles: true, data: '' }));
  });
  const st = await snap(page);
  ok('webkit 组字开始撤跨块涂装类', st.docSel === false, JSON.stringify(st.docSel));
  await browser.close();
}
if (fails.length) { console.error('FAIL ime composition caret', fails.join('; ')); process.exitCode = 1; }
else console.log('ALL PASS ime composition caret: detach/restore + caret at marked end, both engines');

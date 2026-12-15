// 云端拼音组词验证注入脚本（用户 2026-12-15「那就补上」）。
//
// 云端浏览器是桌面 Chrome、无输入法插件，无法产生真
// 九宫格 marked text。本脚本在页面内模拟 Safari 组字
// 形态，供云端浏览器 agent 粘贴/求值后驱动：
//   1. 事件序按 UI Events 规范：compositionstart →
//      (compositionupdate → beforeinput → input)* →
//      beforeinput(insertText) → input → compositionend；
//      beforeinput/input 为 InputEvent，inputType 分别
//      insertCompositionText / insertText，isComposing
//      组字中恒 true、上屏拍 false。
//   2. marked text 以带下划线的 span 承载（Safari 由
//      系统绘制下划线、DOM 为纯文本节点；此处 span 是
//      可视模拟，collect 读 textContent 不受影响，上屏
//      时整替为纯文本节点并还原选区）。
//   3. 九宫格按键→拼音：KEYMAP 给每键候选字母，
//      pinyinToKeys 反查按键串；组词步骤由调用方给
//      渐进拼音串（九宫格歧义消解属输入法内部，不模拟）。
//
// 证据层级：注入模拟 ≠ 真 IME。它锁的是应用侧事件
// 处理与光标几何（caret rect vs 末字 rect）；真九宫格
// marked text 亲和形态仍归真机终判（WORKFLOW §8.17）。
(function () {
  'use strict';
  var KEYMAP = { 2: 'abc', 3: 'def', 4: 'ghi', 5: 'jkl',
    6: 'mno', 7: 'pqrs', 8: 'tuv', 9: 'wxyz', 0: ' ' };
  var log = [];
  var marked = null; // 当前 marked span
  var host = null;

  function pinyinToKeys(pinyin) {
    return pinyin.toLowerCase().split('').map(function (c) {
      for (var k in KEYMAP) if (KEYMAP[k].indexOf(c) >= 0) return k;
      return c;
    }).join('');
  }
  function fire(type, init) {
    var ev;
    if (type.indexOf('composition') === 0) {
      ev = new CompositionEvent(type, { bubbles: true, data: init.data || '' });
    } else {
      ev = new InputEvent(type, { bubbles: true, cancelable: true,
        inputType: init.inputType, data: init.data,
        isComposing: !!init.isComposing });
    }
    log.push(type + ':' + (init.inputType || init.data || '')
      + ':comp=' + !!init.isComposing);
    return host.dispatchEvent(ev);
  }
  function placeCaretAfter(node) {
    // 光标落 marked 文本节点末尾（元素边界无几何 rect，
    // 与真缺陷同族；真 IME 选区亦在 marked 文本内）。
    var sel = getSelection();
    var r = document.createRange();
    if (node.firstChild && node.firstChild.nodeType === 3) {
      r.setStart(node.firstChild, node.firstChild.length);
    } else r.setStartAfter(node);
    r.collapse(true);
    sel.removeAllRanges(); sel.addRange(r);
  }
  function snapshot() {
    var sel = getSelection();
    var caret = null, lastChar = null;
    if (sel.rangeCount) {
      var rects = sel.getRangeAt(0).getClientRects();
      if (rects.length) {
        var q = rects[rects.length - 1];
        caret = { left: q.left, top: q.top, height: q.height };
      }
    }
    if (marked && marked.firstChild && marked.textContent.length) {
      var rr = document.createRange();
      var t = marked.firstChild;
      rr.setStart(t, t.length - 1); rr.setEnd(t, t.length);
      var cr = rr.getClientRects();
      if (cr.length) lastChar = { left: cr[0].left, right: cr[0].right, top: cr[0].top };
    }
    return { markedText: marked ? marked.textContent : null,
      caret: caret, lastChar: lastChar,
      // 判据：光标贴末字右缘（容差 1.5px）且同行，不压字。
      caretAtMarkedEnd: !!(caret && lastChar
        && caret.left >= lastChar.right - 1.5
        && Math.abs(caret.top - lastChar.top) < 2),
      log: log.slice() };
  }
  // steps: 渐进拼音串数组，如 ['ji','ji jing',...]；
  // commit: 上屏文本；opts.delay 每拍间隔 ms（截图判读
  // 时拉长停在预览态）；opts.keepPreview=true 时停在
  // 组词预览不选词，返回 snapshot 供截图。
  async function compose(steps, commit, opts) {
    opts = opts || {};
    host = opts.target || document.activeElement;
    if (!host || !host.isContentEditable) {
      throw new Error('cloud-ime: 目标非 contenteditable，先聚焦编辑区');
    }
    log = [];
    fire('compositionstart', { data: '', isComposing: true });
    // marked span 插在当前选区处（compositionstart 钩已
    // 先行摘锚，顺序与真 IME 一致）。
    var sel = getSelection();
    marked = document.createElement('span');
    marked.className = 'mn-cloud-ime-marked';
    marked.style.textDecoration = 'underline';
    marked.style.textUnderlineOffset = '3px';
    if (sel.rangeCount) {
      var r = sel.getRangeAt(0);
      r.deleteContents(); r.insertNode(marked);
    } else host.appendChild(marked);
    var snaps = [];
    for (var i = 0; i < steps.length; i++) {
      var s = steps[i];
      fire('compositionupdate', { data: s, isComposing: true });
      var go = fire('beforeinput', { inputType: 'insertCompositionText',
        data: s, isComposing: true });
      if (go) { marked.textContent = s; placeCaretAfter(marked); }
      fire('input', { inputType: 'insertCompositionText',
        data: s, isComposing: true });
      snaps.push(snapshot());
      if (opts.delay) await new Promise(function (res) {
        setTimeout(res, opts.delay); });
    }
    if (opts.keepPreview) return { preview: snapshot(), steps: snaps };
    return finish(commit || '');
  }
  function finish(commit) {
    var go = fire('beforeinput', { inputType: commit ? 'insertText' : 'deleteCompositionText',
      data: commit || null, isComposing: false });
    if (go && marked) {
      if (commit) {
        var node = document.createTextNode(commit);
        marked.replaceWith(node);
        var sel = getSelection();
        var r = document.createRange();
        r.setStart(node, commit.length); r.collapse(true);
        sel.removeAllRanges(); sel.addRange(r);
      } else marked.remove();
    }
    fire('input', { inputType: commit ? 'insertText' : 'deleteCompositionText',
      data: commit || null, isComposing: false });
    fire('compositionend', { data: commit || '', isComposing: false });
    var out = { committed: commit || '', log: log.slice(),
      hostText: host ? host.textContent : null };
    marked = null;
    return out;
  }
  window.__mnCloudIme = { KEYMAP: KEYMAP, pinyinToKeys: pinyinToKeys,
    compose: compose, commit: finish, cancel: function () { return finish(''); },
    snapshot: snapshot,
    // 长拼音折行标准景（2026-12-15 真机报障串）。
    LONG_PINYIN_STEPS: ['ji', 'ji jing de ge',
      'ji jing de ge ge gei de heng ming',
      'ji jing de ge ge gei de heng ming mi',
      'ji jing de ge ge gei de heng ming min'],
    LONG_COMMIT: '基金的哥哥给的很命名' };
  return 'cloud-ime ready: __mnCloudIme.compose(steps, commit, {keepPreview:true})';
})();

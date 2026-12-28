  // 兜底全量同步（批 4 B-4 后口径）：打字已由 inputSync
  // 80ms 防抖实时落模型，本定时器只兜底漏网路径（桥外改
  // 动 DOM 等），Rust 侧影子比对无变化即无操作；hidden
  // 补发同理。
  const syncTimer = setInterval(() => {
    if (document.visibilityState === 'visible') {
      dioxus.send(JSON.stringify({ op: 'sync', map: collectSync() }));
    }
  }, 20000);
  bridgeDisposers.push(() => clearInterval(syncTimer));
  onGlobal(document, 'visibilitychange', () => {
    if (document.visibilityState === 'hidden') {
      dioxus.send(JSON.stringify({ op: 'sync', map: collectSync() }));
    }
  });

  const INLINE_ACTS = window.__mnInlineActs || [];
  let savedRange = null;
  onGlobal(document, 'selectionchange', () => {
    const sel = window.getSelection();
    if (sel.rangeCount) {
      const r = sel.getRangeAt(0);
      if (root.contains(r.startContainer)) savedRange = r.cloneRange();
    }
  });

  function restoreSel(el) {
    if (savedRange && el.contains(savedRange.startContainer)) {
      const sel = window.getSelection();
      sel.removeAllRanges();
      sel.addRange(savedRange);
      // 存档选区可为原生边界/锚后形态（线 C）：恢复即
      // 规范化回文本锚，不把边界亲和带回编辑面。
      normalizeCaretAnchor('restore-sel');
      return true;
    }
    return false;
  }
  function caretBack(n) {
    const sel = window.getSelection();
    try { for (let i = 0; i < n; i++) sel.modify('move', 'backward', 'character'); } catch (_) {}
  }
  // 偏移坐标单源（任务19 根治）：全桥源码坐标（<br> 计 1，
  // posFromNode/rangePoint 互逆）为唯一口径。旧
  // rangeOffsets 以 Range.toString() 计长不计 <br>、
  // selectRange 只走文本节点，同为「文本坐标」自洽一对，
  // 但消费方跨界即错位：__mnPaint 捕获光标后经
  // __mnFocus/rangePoint（<br> 计 1）复位，软换行后首字
  // 光标落字前、后续输入插到首字之前致文本重排（标签段
  // Shift+Enter 后打字实证）；__mnInlineCaret 回 Rust 后
  // 同经 __mnFocus 复位、__mnStrip.pos 本就是源码坐标，
  // 三处同病。改两函数直走 posFromNode/rangePoint，
  // 坐标系整替为源码坐标，不在消费方逐处加 <br> 修正。
  function rangeOffsets(el, range) {
    const start = posFromNode(el, range.startContainer, range.startOffset);
    const end = posFromNode(el, range.endContainer, range.endOffset);
    return { start, len: Math.max(0, end - start) };
  }
  function selectRange(el, start, len) {
    const [sn, so] = rangePoint(el, start);
    const [en, eo] = rangePoint(el, start + len);
    const r = document.createRange();
    r.setStart(sn, so);
    r.setEnd(en, eo);
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
    return true;
  }
  // 选区含既有原子保身份（I4）：标记/链接包裹前
  // 把与原子面部分重叠的选区扩至整原子——半罩
  // extractContents 会克隆半枚 data-mn-atom span，
  // 回收成双原子/压平；整罩时 core 解析分段保身
  // 份（mark/link 不吞原子）。折叠选区不动。
  function expandRangeToAtoms(el) {
    const sel = window.getSelection();
    if (!sel.rangeCount || sel.getRangeAt(0).collapsed) return;
    let r = sel.getRangeAt(0);
    if (!el.contains(r.startContainer)) return;
    let changed = true;
    let expanded = false;
    while (changed) {
      changed = false;
      for (const sp of el.querySelectorAll('span.mn-atom')) {
        const ar = document.createRange();
        ar.selectNode(sp);
        const intersects = r.compareBoundaryPoints(Range.START_TO_END, ar) > 0
          && r.compareBoundaryPoints(Range.END_TO_START, ar) < 0;
        if (!intersects) continue;
        if (r.compareBoundaryPoints(Range.START_TO_START, ar) > 0) {
          r.setStartBefore(sp); changed = true; expanded = true;
        }
        if (r.compareBoundaryPoints(Range.END_TO_END, ar) < 0) {
          r.setEndAfter(sp); changed = true; expanded = true;
        }
      }
    }
    sel.removeAllRanges();
    sel.addRange(r);
    if (expanded) mnNote('inline sel expand-to-atom');
  }
  function applyInline(act, el) {
    // 行内命令（斜杠审计 S3）：旧实现先 strip 再靠 execCommand
    // + savedRange 包裹——strip 改了文本节点后选区失效，包裹
    // 经常落空；无选区时加粗/斜体更是空转。新实现：剥离前先
    // 按偏移捕获选区，剥离后按偏移差重建选区，再手工包裹元素；
    // 无选区则插入带原版占位文（种子文，语言包键
    // editor.inline_seed，桥装载时由 Rust 按当前语言解析
    // 注入 window.__mnSeedInline，fix_factory_seed_
    // i18n_2）的包裹，光标落其后。
    focusHost(el);
    const sel = window.getSelection();
    let range = null;
    if (sel.rangeCount && el.contains(sel.getRangeAt(0).startContainer)) {
      range = sel.getRangeAt(0);
    } else if (savedRange && el.contains(savedRange.startContainer)) {
      range = savedRange;
    }
    let start = -1, len = 0;
    if (range) {
      const o = rangeOffsets(el, range);
      start = o.start;
      len = o.len;
    }
    stripSlash(el);
    const strip = el.__mnStrip || { pos: 0, len: 0 };
    // 整块撤销边界（线 BM）：剥离后、包裹前的
    // HTML 即令牌剥离态，暂存供 Rust 侧收口令牌
    // 生长态快照（一次撤销整块退回此态）。
    window.__mnInlineStrip = { html: el.innerHTML, pos: strip.pos, len: strip.len };
    if (start >= 0) {
      if (start >= strip.pos + strip.len) start -= strip.len;
      else if (start > strip.pos) { len = Math.max(0, len - (strip.pos + strip.len - start)); start = strip.pos; }
      if (!selectRange(el, start, len) && len > 0) return el.innerHTML;
      // 选区首尾空白外置（批 1 MD-C5，斜杠审计 §2-④）：选区
      // 文本形如 " ab " 时直接包裹会存出 ** ab **——标记内
      // 侧带空白、预览不渲染粗体（斜/删/高亮/代码同病）。
      // 包裹前把选区收缩到实义核心，空白留在包裹元素之外；
      // 核心为空（全空白选区）时不收缩、回退原包裹。
      if (len > 0) {
        const selNow = window.getSelection();
        if (selNow.rangeCount && !selNow.getRangeAt(0).collapsed) {
          const selText = selNow.getRangeAt(0).toString();
          const lead = selText.length - selText.replace(/^\s+/, '').length;
          const trail = selText.length - selText.replace(/\s+$/, '').length;
          if ((lead > 0 || trail > 0) && lead + trail < selText.length) {
            selectRange(el, start + lead, len - lead - trail);
          }
        }
      }
    }
    expandRangeToAtoms(el);
    if (act === 'hashtag') {
      // 标签（2026-12-04 用户裁定恢复，原版 inline_hashtag
      // ['#','']）：字面前缀族——不造元素，只在选区首插
      // 入 '#' 纯文本（无选区插入 '#'+种子文），产出与
      // 列表标签扫描（list.rs scan_tags）渲染口径一致的
      // 纯文本 #标签，不引入元素/标记第二格式。落点全
      // 走既有偏移口径（selectRange/rangeOffsets），不
      // 依赖 insertNode 对非折叠选区的范围调整语义。
      const hsel = window.getSelection();
      let hRange = null;
      if (hsel.rangeCount
        && el.contains(hsel.getRangeAt(0).startContainer)) {
        hRange = hsel.getRangeAt(0);
      }
      if (hRange) {
        const o = rangeOffsets(el, hRange);
        if (o.len > 0) {
          if (selectRange(el, o.start, 0)) {
            window.getSelection().getRangeAt(0)
              .insertNode(document.createTextNode('#'));
            selectRange(el, o.start + 1 + o.len, 0);
          }
        } else if (selectRange(el, o.start, 0)) {
          const seed = '#' + (window.__mnSeedInline || '');
          window.getSelection().getRangeAt(0)
            .insertNode(document.createTextNode(seed));
          // 种子落点根治（2026-12-08 用户裁定）：选中
          // 种子文（# 后），打字直接替换，不再「#文字X」
          selectRange(el, o.start + 1, seed.length - 1);
          mnNote('slash inline seed selected act=hashtag len=' + (seed.length - 1));
        }
      } else {
        const seedNode = document
          .createTextNode('#' + (window.__mnSeedInline || ''));
        el.appendChild(seedNode);
        const after = document.createRange();
        after.setStart(seedNode, 1);
        after.setEnd(seedNode, seedNode.length);
        hsel.removeAllRanges();
        hsel.addRange(after);
        mnNote('slash inline seed selected act=hashtag len=' + (seedNode.length - 1));
      }
      return el.innerHTML;
    }
    const tag = act === 'bold' ? 'b'
      : act === 'italic' ? 'i'
      : act === 'strikethrough' ? 's'
      : act === 'code' ? 'code'
      : act === 'highlight' ? 'mark' : null;
    if (!tag) return el.innerHTML;
    const node = document.createElement(tag);
    if (tag === 'mark') node.className = 'moment-highlight';
    const sel2 = window.getSelection();
    let seeded = false;
    if (sel2.rangeCount && !sel2.getRangeAt(0).collapsed) {
      const r0 = sel2.getRangeAt(0);
      try { r0.surroundContents(node); }
      catch (_) { node.appendChild(r0.extractContents()); r0.insertNode(node); }
    } else if (sel2.rangeCount) {
      node.textContent = window.__mnSeedInline || '';
      sel2.getRangeAt(0).insertNode(node);
      seeded = true;
    } else {
      node.textContent = window.__mnSeedInline || '';
      el.appendChild(node);
      seeded = true;
    }
    const r = document.createRange();
    if (seeded && node.firstChild) {
      // 种子落点根治（2026-12-08 用户裁定）：选中种子
      // 文，打字直接替换（与源码态 applyInlineSource
      // 选中占位同口径），不再「文字X」手动删种子
      r.selectNodeContents(node);
      mnNote('slash inline seed selected act=' + act + ' len=' + node.textContent.length);
    } else {
      const [an, ao] = caretAnchorAfterEl(node);
      r.setStart(an, ao);
      r.collapse(true);
    }
    sel2.removeAllRanges();
    sel2.addRange(r);
    return el.innerHTML;
  }
  window.__mnInline = (act, bid) => {
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return '';
    const html = applyInline(act, el);
    // 落点回传（批七修复线）：applyInline 收尾已把光标置
    // 于包裹/插入点之后，此处按块内文本偏移量出并暂存，
    // 供 Rust 写回后以 (bid, off) 复位——写回重渲染会替
    // 换该块 DOM，不复位则光标随旧节点一起丢失、块翻预
    // 览后键入落空（斜杠高亮实证）。直调契约不变（仍返
    // HTML 串），落点走旁路全局。
    try {
      const sel = window.getSelection();
      if (sel.rangeCount && el.contains(sel.getRangeAt(0).startContainer)) {
        const o = rangeOffsets(el, sel.getRangeAt(0));
        window.__mnInlineCaret = { bid, off: o.start, len: o.len };
      } else {
        window.__mnInlineCaret = { bid, off: 0, len: 0 };
      }
    } catch (_) { window.__mnInlineCaret = { bid, off: 0, len: 0 }; }
    return html;
  };
  // 源码态行内包裹（双态套用批 §2.8③）：mdsrc 里行
  // 内命令的载体是字面标记（**粗** 等）而非元素——
  // 以与 applyInline 同一偏移口径（剥令牌前捕获选
  // 区、剥后按令牌差重建）在选区两端插标记文本；
  // 无选区插标记 + 占位文「文字」并选中占位（与
  // applyInline 无选区口径同形）。只做 DOM 操作，
  // 落模型由调用方经 mdText/__mnInlineSrc 回读
  // innerText 承接。hashtag 的 # 前缀在源码与普通
  // 段同为纯文本插入、__mnInlineSrc 内仍走
  // applyInline 原路。
  const SRC_MARKS = window.__mnSrcMarks || {};
  function applyInlineSource(act, el) {
    const mark = SRC_MARKS[act];
    if (!mark) return;
    focusHost(el);
    const sel = window.getSelection();
    let range = null;
    if (sel.rangeCount && el.contains(sel.getRangeAt(0).startContainer)) {
      range = sel.getRangeAt(0);
    } else if (savedRange && el.contains(savedRange.startContainer)) {
      range = savedRange;
    }
    let start = -1, len = 0;
    if (range) {
      const o = rangeOffsets(el, range);
      start = o.start;
      len = o.len;
    }
    stripSlash(el);
    const strip = el.__mnStrip || { pos: 0, len: 0 };
    // 整块撤销边界（线 BM）：剥离后、插标记前的
    // 源码文本即令牌剥离态，暂存供 Rust 侧收口。
    window.__mnInlineStrip = { text: (el.innerText || '').replace(/\u00a0/g, ' '), pos: strip.pos, len: strip.len };
    if (start < 0) return;
    if (start >= strip.pos + strip.len) start -= strip.len;
    else if (start > strip.pos) { len = Math.max(0, len - (strip.pos + strip.len - start)); start = strip.pos; }
    if (len > 0) {
      // 先插尾标记再插首标记（首偏移不受尾插影响）
      if (!selectRange(el, start + len, 0)) return;
      window.getSelection().getRangeAt(0).insertNode(document.createTextNode(mark));
      if (!selectRange(el, start, 0)) return;
      window.getSelection().getRangeAt(0).insertNode(document.createTextNode(mark));
      selectRange(el, start + mark.length, len);
    } else {
      if (!selectRange(el, start, 0)) return;
      // 种子文走语言包注入（__mnSeedInline，FS200 口径）
      const seed = window.__mnSeedInline || '';
      window.getSelection().getRangeAt(0).insertNode(document.createTextNode(mark + seed + mark));
      selectRange(el, start + mark.length, seed.length);
    }
  }
  window.__mnInlineSrc = (act, bid) => {
    resetComposing('slash-apply-inline-src', bid);
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return '';
    if (act === 'hashtag') applyInline(act, el);
    else applyInlineSource(act, el);
    // 骨架 nbsp 归一回普通空格（与 dispatch mdText 同口径）
    return (el.innerText || '').replace(/\u00a0/g, ' ');
  };
  window.__mnApplyLink = (url, bid) => {
    // D-10（原版 use-slash.js applyLink 同点位）：URL 里的
    // 括号先转义，避免拼进 Markdown 链接语法时截断目标。
    url = String(url).replace(/\(/g, '%28').replace(/\)/g, '%29');
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return '';
    focusHost(el);
    let had = restoreSel(el);
    if (!had) {
      // W1 link 落点根治：表单获焦+strip 令牌后 savedRange
      // 失效时旧实现无兜底，选区停宿主起点、链接落前段。
      // 按 strip 令牌起点坐标显式落点（与 applyInlineSource
      // 同口径），无令牌记录则落段末。
      const pos = el.__mnStrip ? el.__mnStrip.pos : (el.innerText || '').length;
      had = selectRange(el, pos, 0);
      if (!had) {
        // 空宿段无文本节点：零宽文本锚（元素边界无几何
        // 锚，扩大审计同族）
        const t = document.createTextNode('\u200b');
        el.appendChild(t);
        const r = document.createRange();
        r.setStart(t, 0); r.collapse(true);
        const s2 = window.getSelection();
        s2.removeAllRanges(); s2.addRange(r);
        had = true;
      }
      mnNote('link apply fallback caret bid=' + bid + ' pos=' + pos + ' src=editor-js-bridge');
    }
    const sel = window.getSelection();
    let linkLiteral = false;
    if (had && sel.rangeCount && !sel.getRangeAt(0).collapsed) {
      expandRangeToAtoms(el);
      document.execCommand('createLink', false, url);
    } else {
      linkLiteral = true;
      // 无选区（斜杠审计 S8，原版口径）：插入字面 Markdown
      // 链接（文本取种子文，语言包键 editor.link_seed，
      // 桥装载时注入 window.__mnSeedLink，同 applyInline
      // 注记），不造以 URL 为文本的 <a>
      // insertNode 而非 execCommand insertText：落点在行内
      // 标记元素尾边界时 insertText 被浏览器吸入标记元素
      // （strikethrough×link 链接字面进 <s>、涂装不成形），
      // insertNode 恒落边界外同级。
      const lit = document.createTextNode(
        '[' + (window.__mnSeedLink || '') + '](' + url + ')');
      const r = sel.getRangeAt(0);
      r.insertNode(lit);
      // 字面尾落点锚文本节点内（线 C 扩大审计：setStartAfter
      // 元素边界无几何锚，同族整替）。
      r.setStart(lit, lit.textContent.length);
      r.collapse(true);
      sel.removeAllRanges();
      sel.addRange(r);
    }
    // 落点回传（link×B 菜单无行根治）：写回重渲染换 DOM
    // 后光标丢失、续打 / 无处落。按源码坐标量出链接后
    // 光标供 Rust focus_req 复位（与 __mnInlineCaret 同路）。
    try {
      const sel2 = window.getSelection();
      if (sel2.rangeCount && el.contains(sel2.getRangeAt(0).startContainer)) {
        window.__mnLinkCaret = { bid, off: rangeOffsets(el, sel2.getRangeAt(0)).start, literal: linkLiteral };
      }
    } catch (_) { window.__mnLinkCaret = null; }
    return el.innerHTML;
  };
  window.__mnFocus = (bid, offset, len) => {
    let tries = 0;
    // 落点可见性走 core 单源 ensureCaretVisible（vv 带判
    // 界+差值滚动，fix_web_keyboard_caret_visibility）：
    // 旧内联 ensureVisible 拿 innerHeight 判界+scrollIntoView
    // nearest，键盘覆盖式升起时恒判可见、光标被键盘盖住
    // 不上推；不给块插入加高度动画（会与 contenteditable
    // 光标打架）。
    const attempt = () => {
      const el = root.querySelector('[data-bid="' + bid + '"]');
      if (!el) {
        if (tries++ < 10) { setTimeout(attempt, 50); }
        else { mnNote('focus retry exhausted bid=' + bid + ' src=editor-js-bridge'); }
        return;
      }
      // 陷阱 2（S2）：先聚焦宿主、再在段落内以文本游走置
      // Range——段落自身非 contenteditable 时 el.focus()
      // 是空转（焦点不入、键盘不达）。
      focusHost(el);
      // 落点换算走 rangePoint 单点（源码坐标、<br> 计 1、
      // 空行落元素边界）：旧文本游走不计 <br> 且无法表达
      // 空行位置，/code 落点 4 被映射进闭合围栏第 1 字后，
      // 首字即切碎围栏（fix_md_p0_fence_hr_20261207）。
      // offset=usize::MAX（源码末尾口径）由 rangePoint
      // 越界钳到末文本节点尾，同旧行为。
      const [pn, po] = rangePoint(el, offset, len > 0);
      if (pn.nodeType === 1) {
        mnNote('focus boundary bid=' + bid + ' off=' + offset);
      }
      const range = document.createRange();
      range.setStart(pn, po);
      if (len > 0) {
        // 选区落点（种子选中复位）：终点同走 rangePoint
        const [en, eo] = rangePoint(el, offset + len);
        range.setEnd(en, eo);
      } else {
        range.collapse(true);
      }
      const sel = window.getSelection();
      sel.removeAllRanges();
      sel.addRange(range);
      requestCaretVisible('focus');
    };
    attempt();
  };
  // 行内原子面装饰（引用+callout+二期短代码）：core 编辑对只
  // 出 span.mn-atom + data-mn-atom 原节点 JSON（形状单
  // 源在 core），面类名由本桥按 type/calloutType 派生
  // ——与只读面 blocks::atom_face_class 同名同口径，
  // CSS 在 editor.css .mn-atom-*（MdFace 令牌）。装饰
  // 只加类、不动文本/属性，回收序列化不受影响。
  function decorateAtoms(scope) {
    (scope || root).querySelectorAll('span.mn-atom[data-mn-atom]').forEach((sp) => {
      if (sp.dataset.mnAtomFace) return;
      let node = null;
      try { node = JSON.parse(sp.getAttribute('data-mn-atom')); } catch (e) { mnErr('atom-decorate', e); }
      if (!node) { sp.dataset.mnAtomFace = 'base'; return; }
      const labels = window.__mnAtomLabels || {};
      if (node.type === 'quote') sp.classList.add('mn-atom-quote');
      else if (node.type === 'codeBlock') {
        sp.classList.add('mn-atom-code');
        // 语言 chip 面（I2）：attrs.lang → data-lang。
        const lang = node.attrs && node.attrs.lang ? node.attrs.lang : '';
        if (lang) sp.setAttribute('data-lang', lang);
      }
      else if (node.type === 'callout') {
        const v = ['note', 'warning', 'tip', 'important', 'caution']
          .includes(node.calloutType) ? node.calloutType : 'note';
        sp.classList.add('mn-atom-callout', 'mn-atom-callout-' + v);
      } else if (node.type === 'heading' || /^heading[123]$/.test(node.type || '')) {
        const lv = node.attrs && node.attrs.level ? node.attrs.level
          : (node.type.slice(-1) || '2');
        sp.classList.add('mn-atom-heading', 'mn-atom-heading' + Math.min(3, Math.max(1, lv)));
      } else if (node.type === 'todo') {
        sp.classList.add('mn-atom-todo');
        if (node.attrs && node.attrs.checked) sp.classList.add('mn-atom-todo-done');
      } else if (['bulleted-list', 'bulletList', 'bullet'].includes(node.type)) sp.classList.add('mn-atom-bullet');
      else if (['numbered-list', 'numberList', 'number'].includes(node.type)) {
        sp.classList.add('mn-atom-number');
        // 编号面认 attrs.start（多项升格逐项递增，缺省 1）
        sp.setAttribute('data-num', String((node.attrs && node.attrs.start) || 1));
      }
      else if (node.type === 'divider') sp.classList.add('mn-atom-divider');
      else if (node.type === 'mathBlock') sp.classList.add('mn-atom-math');
      else if (node.type === 'formula') sp.classList.add('mn-atom-formula');
      else if (node.type === 'image' || node.type === 'gallery') {
        sp.classList.add(node.type === 'image' ? 'mn-atom-image' : 'mn-atom-gallery');
        sp.setAttribute('data-label', labels[node.type] || '');
        sp.setAttribute('role', 'img');
        sp.setAttribute('aria-label', labels[node.type] || '');
      } else if (node.type === 'imageTextRow') sp.classList.add('mn-atom-imagetextrow');
      sp.dataset.mnAtomFace = node.type || 'base';
    });
  }
  // 公式超宽缩放（2026-12-28 与 iOS 同构）：块级
  // 公式自然宽超栏宽时按比例缩字号整式入栏，
  // 不横滚截断；未超宽恒 1em（负对照）。量测认
  // math 本体 scrollWidth 与面内宽，重置后量
  // 自然宽防缩放叠乘；resize 同步重算。
  function fitMathBlocks(scope) {
    (scope || root).querySelectorAll('.math-block math').forEach((m) => {
      const box = m.closest('.math-block');
      if (!box || !box.clientWidth) return;
      m.style.fontSize = '';
      const cs = getComputedStyle(box);
      const avail = box.clientWidth
        - parseFloat(cs.paddingLeft) - parseFloat(cs.paddingRight);
      const natural = m.scrollWidth;
      if (natural > avail && avail > 0) {
        m.style.fontSize = Math.max(0.5, avail / natural) + 'em';
      }
    });
  }
  decorateAtoms(root);
  fitMathBlocks(root);
  const atomObserver = new MutationObserver(() => {
    decorateAtoms(root);
    fitMathBlocks(root);
  });
  atomObserver.observe(root, { childList: true, subtree: true });
  const fitMathOnResize = () => fitMathBlocks(root);
  addEventListener('resize', fitMathOnResize);
  bridgeDisposers.push(() => {
    atomObserver.disconnect();
    removeEventListener('resize', fitMathOnResize);
  });
  // 原子点选/子编辑：单击直开子编辑（2026-12-13 裁定）；键盘/拖选整选
  // 仍一格语义（退格整删、整选打字/组字/粘贴进子编
  // 辑不替换销毁，见下方 selectedAtom 拦截）；双击同路开
  // 子编辑浮层改子文本，提交经 atomEdit op 回 Rust
  // 只换 children 文本（callout 另可换变体）、身份
  // 全保（空文本删原子）。浮层形态与 iOS
  // atomEditPanel 同序同规（体检线2 用户裁定最优
  // 形态）：标题认型→callout 五变体 chip→编辑区→
  // 取消/保存双钮（76×44 胶囊、语言键同源、桥装载
  // 时 Rust 注入 window.__mnAtomLabels）；确认路 =
  // 保存钮/Enter/失焦离开浮层，取消路 = 取消钮/Esc
  // （触屏无 Esc 亦可取消）；几何钳入视口（宽封顶
  // vw-16、left 右界钳制、底溢翻至原子上方）。
  let atomEditorEl = null;
  const closeAtomEditor = () => {
    if (atomEditorEl) { atomEditorEl.remove(); atomEditorEl = null; }
  };
  bridgeDisposers.push(closeAtomEditor);
  // 子编辑面板定位单点（原子/标记两面板共用）：宽取
  // 锚宽夹 [220,420] 再钳视口、left 钳 [8, vw-宽-8]
  // 同旧口径；高/顶钳认键盘带底——带底取 vvBand 与
  // innerHeight - --mn-kb-h 两真值之小者（旧定位只钳
  // 顶、面板高认 100dvh 不认键盘，高超带时顶钳带顶
  // 后底仍沉键盘下、双钮不可达）。面板先落锚下方、
  // 底溢翻锚上方、再钳带内；高超带先压编辑区
  // min-height（下限 36、框内自滚），仍超则面板内滚
  // （editor.css overflow-y），双钮恒在带内。预览面
  // 触发时键盘在开面板后才升起，vv resize 复钳同单
  // 点（只上拉不回跳锚位）；面板摘除即撤监听。
  const placeAtomPanel = (wrap, rect, anchorEl) => {
    const vw = window.innerWidth;
    const safe = safeInsets();
    // 面板认栏钳制（2026-12-28 裁定）：双栏下宽/左钳在
    // 锚所在栏内、不溢入另一栏；单列无栏容器认视口旧账。
    const col = anchorEl && anchorEl.closest
      ? anchorEl.closest('.editor-column') : null;
    const colRect = col ? col.getBoundingClientRect() : null;
    const boundL = colRect ? colRect.left + 8 : 8 + safe.left;
    const boundR = colRect ? colRect.right - 8 : vw - 8 - safe.right;
    const width = Math.min(420, Math.max(220, rect.width),
      vw - 16 - safe.left - safe.right, Math.max(160, boundR - boundL));
    wrap.style.width = width + 'px';
    wrap.style.left = Math.min(Math.max(boundL, rect.left),
      Math.max(boundL, boundR - width)) + 'px';
    wrap.style.top = (rect.bottom + 6) + 'px';
    document.body.appendChild(wrap);
    const ta = wrap.querySelector('.mn-atom-editor');
    const clamp = (flip) => {
      const band = vvBand();
      const kbVar = parseFloat(getComputedStyle(document.documentElement)
        .getPropertyValue('--mn-kb-h')) || 0;
      const bandBottom = Math.min(band.bottom, window.innerHeight - kbVar);
      const avail = Math.max(0, bandBottom - band.top - 16);
      // 自然高量测须先撤高钳（内联与 CSS 变量钳同撤，
      // 同步量测无中间绘制），再按带高回钳。
      wrap.style.maxHeight = 'none';
      if (ta) ta.style.minHeight = '';
      let h = wrap.getBoundingClientRect().height;
      if (ta && h > avail) {
        const cur = ta.getBoundingClientRect().height;
        ta.style.minHeight = Math.max(36, cur - (h - avail)) + 'px';
      }
      wrap.style.maxHeight = avail + 'px';
      h = wrap.getBoundingClientRect().height;
      let top = parseFloat(wrap.style.top) || (rect.bottom + 6);
      if (top + h > bandBottom - 8) {
        top = flip ? rect.top - h - 6 : bandBottom - h - 8;
      }
      top = Math.max(band.top + 8,
        Math.min(top, Math.max(band.top + 8, bandBottom - h - 8)));
      wrap.style.top = top + 'px';
    };
    clamp(true);
    const vv = window.visualViewport;
    if (!vv) return;
    const onResize = () => clamp(false);
    vv.addEventListener('resize', onResize);
    const mo = new MutationObserver(() => {
      if (!wrap.isConnected) {
        vv.removeEventListener('resize', onResize);
        mo.disconnect();
      }
    });
    mo.observe(document.body, { childList: true });
  };
  // 点面直开子编辑（2026-12-13 用户裁定，统一 iOS
  // 口径）：可编辑原子单击即开对应面板，不先整选文本
  // （旧首点整选/再点编辑致用户见选中块上文本、且同文
  // 相邻原子键以 textContent 兜底会串键）；命中认
  // e.target.closest 的 DOM 身份，不经坐标/文本反查，
  // 点哪面开哪面。无文型（divider/image/gallery）无
  // 面板，保留整选供退格整删/打字落邻文。
  root.addEventListener('click', (e) => {
    const sp = e.target && e.target.closest ? e.target.closest('span.mn-atom') : null;
    if (!sp || !root.contains(sp)) return;
    const node = atomNodeOf(sp);
    if (node && ATOM_EDIT_TYPES.includes(node.type)) {
      e.preventDefault();
      // mousedown 原生整选（user-select:all）须清掉，
      // 面板后不留选中文本（2026-12-13 用户实报形态）。
      // 清选区须在开面板前：开面板已聚焦并全选文本框，
      // 其后再 removeAllRanges 会连带杀掉文本框编辑选区
      // （WebKit 实测光标钉 0、键入无响应，须再点框才活）。
      const sel = window.getSelection();
      if (sel) sel.removeAllRanges();
      openAtomEditor(e);
      return;
    }
    const sel = window.getSelection();
    const r = document.createRange();
    r.selectNode(sp);
    sel.removeAllRanges();
    sel.addRange(r);
    mnNote('inline atom selected type=' + (node && node.type));
  });
  const openAtomEditor = (e, initialText) => {
    const sp = (e && e.target && e.target.closest ? e.target.closest('span.mn-atom') : null) || (e && e.classList && e.classList.contains('mn-atom') ? e : null);
    if (!sp || !root.contains(sp)) return;
    if (atomEditorEl && atomEditorEl.dataset.atomId
        && sp.getAttribute('data-mn-atom')
        && atomEditorEl.dataset.atomId === (JSON.parse(sp.getAttribute('data-mn-atom')) || {}).id) return;
    const host = sp.closest('[data-bid]');
    if (!host) return;
    let node = null;
    try { node = JSON.parse(sp.getAttribute('data-mn-atom')); } catch (err) { mnErr('atom-edit-parse', err); }
    if (!node || !['quote','callout','codeBlock','heading','heading1','heading2','heading3','todo','bulleted-list','numbered-list','bulletList','numberList','formula','mathBlock','imageTextRow'].includes(node.type)) return;
    if (e && e.preventDefault) e.preventDefault();
    closeAtomEditor();
    if (!node.id) {
      node.id = 'atom' + Math.random().toString(36).slice(2, 10);
      sp.setAttribute('data-mn-atom', JSON.stringify(node));
    }
    const labels = window.__mnAtomLabels || {};
    const isCode = ['codeBlock','heading','heading1','heading2','heading3','formula'].includes(node.type);
    const variants = ['note', 'tip', 'warning', 'important', 'caution'];
    let variant = variants.includes(node.calloutType) ? node.calloutType : 'note';
    // 代码语言 chip（I2）：当前值（集外原样承接）+
    // 无语言 + core chip 集（桥注入单源序）。
    let codeLang = node.type === 'codeBlock' && node.attrs && node.attrs.lang
      ? node.attrs.lang : '';
    const wrap = document.createElement('div');
    wrap.className = 'mn-atom-editor-wrap';
    wrap.setAttribute('role', 'dialog');
    const form = document.createElement('div');
    form.className = 'slash-link-form';
    const title = document.createElement('div');
    title.className = 'slash-link-title';
    title.textContent = labels[node.type] || '';
    wrap.setAttribute('aria-label', title.textContent);
    form.appendChild(title);
    const chipRow = document.createElement('div');
    chipRow.className = 'mn-atom-variants';
    if (node.type === 'callout') {
      variants.forEach((v) => {
        const chip = document.createElement('button');
        chip.type = 'button';
        chip.textContent = (labels.variants || {})[v] || v;
        chip.className = v === variant ? 'sel' : '';
        chip.setAttribute('aria-pressed', v === variant ? 'true' : 'false');
        // pointerdown 压焦点转移：点 chip 不触发 textarea
        // 失焦提交（触屏 tap 同），草稿与焦点全程在浮层内。
        chip.addEventListener('pointerdown', (pe) => pe.preventDefault());
        chip.addEventListener('click', () => {
          variant = v;
          chipRow.querySelectorAll('button').forEach((b) => {
            const on = b === chip;
            b.className = on ? 'sel' : '';
            b.setAttribute('aria-pressed', on ? 'true' : 'false');
          });
          mnNote('inline atom edit variant=' + v);
        });
        chipRow.appendChild(chip);
      });
      form.appendChild(chipRow);
    }
    if (node.type === 'codeBlock') {
      const langs = ['', ...(labels.codeLangs || [])];
      if (codeLang && !langs.includes(codeLang)) langs.splice(1, 0, codeLang);
      // 语言 chip 单行横滚：基类 flex-wrap:wrap 会击败
      // overflowX，17 chip 在 220 宽面板内折成多行、
      // 面板高 416 盖住下方十余段，点下方段误触 chip
      // 改语言（2026-12-14 W4 实测）；nowrap+chip 不
      // 收缩才是横滚真形态，面板只占一行 chip 高。
      chipRow.style.overflowX = 'auto';
      chipRow.style.flexWrap = 'nowrap';
      langs.forEach((l) => {
        const chip = document.createElement('button');
        chip.type = 'button';
        chip.style.flex = '0 0 auto';
        chip.textContent = l || labels.codeLangNone || 'Plain';
        chip.className = l === codeLang ? 'sel' : '';
        chip.setAttribute('aria-pressed', l === codeLang ? 'true' : 'false');
        chip.addEventListener('pointerdown', (pe) => pe.preventDefault());
        chip.addEventListener('click', () => {
          codeLang = l;
          chipRow.querySelectorAll('button').forEach((b) => {
            const on = b === chip;
            b.className = on ? 'sel' : '';
            b.setAttribute('aria-pressed', on ? 'true' : 'false');
          });
          mnNote('inline atom edit lang=' + (l || '-'));
        });
        chipRow.appendChild(chip);
      });
      form.appendChild(chipRow);
    }
    const ta = document.createElement('textarea');
    ta.className = 'mn-atom-editor';
    ta.value = initialText !== undefined ? initialText
      : (sp.getAttribute('data-mn-atom-draft') ?? sp.textContent);
    ta.setAttribute('aria-label', title.textContent);
    // 短代码单行：等宽字，Enter（含 Shift）恒提交不
    // 换行；粘入换行由 Rust atomEdit 单点折空格。
    ta.rows = isCode ? 1 : Math.min(6, Math.max(1, ta.value.split('\n').length));
    if (isCode) ta.style.fontFamily = 'var(--font-family-mono)';
    form.appendChild(ta);
    const actions = document.createElement('div');
    actions.className = 'slash-link-actions';
    const cancelBtn = document.createElement('button');
    cancelBtn.type = 'button';
    cancelBtn.textContent = labels.cancel || '';
    const saveBtn = document.createElement('button');
    saveBtn.type = 'button';
    saveBtn.className = 'slash-link-submit';
    saveBtn.textContent = labels.save || '';
    actions.appendChild(cancelBtn);
    actions.appendChild(saveBtn);
    form.appendChild(actions);
    wrap.appendChild(form);
    // 几何定位认 placeAtomPanel 单点（宽/左钳与高/顶
    // 键盘带钳同账）。
    const rect = sp.getBoundingClientRect();
    wrap.dataset.atomId = node.id || '';
    placeAtomPanel(wrap, rect, sp);
    atomEditorEl = wrap;
    // 开启前光标快照（线X 项4）：选区在宿主内认其
    // 偏移，否则认原子后位；取消回焦此快照。
    const preSel = window.getSelection();
    let preCaret = null;
    if (preSel && preSel.rangeCount
        && host.contains(preSel.getRangeAt(0).startContainer)) {
      preCaret = caretInfo(host).offset;
    } else {
      // 原子后位认源码坐标单点（§77：Range 计长
      // 不计 <br> 与源码坐标分叉，mdTextUpto 同口径）。
      preCaret = mdTextUpto(host, sp, sp.childNodes.length).length;
    }
    focusHost(ta);
    if (initialText !== undefined) {
      ta.setSelectionRange(ta.value.length, ta.value.length);
    } else ta.select();
    let done = false;
    // 回焦判据（线X 项4）：焦点仍在浮层域内（事件目
    // 标在 wrap 内或焦点已落 body）才回焦；用户已点
    // 他段（relatedTarget/activeElement 为他可编辑
    // 宿主）不抢——保存路经 __mnNoStealBid 令后续
    // dom_set 只换 HTML 不落焦。
    const focusInPanel = (target) => {
      if (target && wrap.contains(target)) return true;
      const ae = document.activeElement;
      if (!ae || ae === document.body || wrap.contains(ae)) return true;
      return !(ae.isContentEditable && ae !== host);
    };
    const restoreCaret = () => {
      focusHost(host);
      const [pn, po] = rangePoint(host, preCaret ?? 0);
      const r = document.createRange();
      r.setStart(pn, po);
      r.collapse(true);
      const s2 = window.getSelection();
      s2.removeAllRanges();
      s2.addRange(r);
    };
    const commit = (save, via, target) => {
      if (done) return;
      done = true;
      const text = ta.value;
      const refocus = focusInPanel(target);
      closeAtomEditor();
      if (save) {
        if (!refocus) window.__mnNoStealBid = host.dataset.bid;
        dioxus.send(JSON.stringify({
          op: 'atomEdit', id: host.dataset.bid, atomId: node.id, text,
          ...(node.type === 'callout' ? { calloutType: variant } : {}),
          ...(node.type === 'codeBlock' ? { lang: codeLang } : {}),
        }));
        mnNote('inline atom edit save via=' + via + ' type=' + node.type
          + (node.type === 'callout' ? ' variant=' + variant : '')
          + (node.type === 'codeBlock' ? ' lang=' + (codeLang || '-') : '')
          + ' refocus=' + (refocus ? 1 : 0));
      } else {
        if (refocus) restoreCaret();
        mnNote('inline atom edit cancelled via=' + via
          + ' refocus=' + (refocus ? 1 : 0));
      }
    };
    // 双钮 pointerdown 压焦点转移，同 chip：取消钮
    // 点击不得先被 textarea 失焦提交抢走（触屏按钮
    // tap 不落焦、relatedTarget 为空的竞速同压）。
    [cancelBtn, saveBtn].forEach((b) => b.addEventListener(
      'pointerdown', (pe) => pe.preventDefault()));
    cancelBtn.addEventListener('click', () => commit(false, 'button'));
    saveBtn.addEventListener('click', () => commit(true, 'button'));
    ta.addEventListener('keydown', (ke) => {
      ke.stopPropagation();
      // 编辑框内 Ctrl/Cmd+A 全选焦点游程（textarea 吞键
      // 只选框内文）：先提交关框，再以宿主段为焦点接管；
      // rAF 复施防提交重渲染塌选区。
      if ((ke.ctrlKey || ke.metaKey) && !ke.altKey
          && (ke.key === 'a' || ke.key === 'A')) {
        ke.preventDefault();
        commit(true, 'select-all');
        selectAllFocusRun(host);
        requestAnimationFrame(() => selectAllFocusRun(host));
      } else if (ke.key === 'Enter' && (!ke.shiftKey || isCode) && !ke.isComposing) {
        ke.preventDefault();
        commit(true, 'enter');
      } else if (ke.key === 'Escape') {
        ke.preventDefault();
        commit(false, 'esc');
      }
    });
    // 失焦离开浮层即提交（旧口径保留）；焦点在浮层
    // 内（双钮/chip 键盘落焦）不提交。
    ta.addEventListener('blur', (be) => {
      if (be.relatedTarget && wrap.contains(be.relatedTarget)) return;
      commit(true, 'blur', be.relatedTarget);
    });
    mnNote('inline atom edit open type=' + node.type);
  };
  root.addEventListener('dblclick', openAtomEditor);
  // 行内面面板统一（2026-12-14 用户裁定）：同行混排
  // 原子/标记型单击预览面统一开编辑框面板（引用/提示
  // 既有面板同形同语义）。覆盖粗/斜/粗斜/删/高亮/
  // 行内代码/标签/链接/脚注/wiki/公式面 + 预览态原子
  // 面（data-moment-atom，无 JSON 旧靠整选+冒泡进源码）。
  // 命中判据单源 faceOf：认 DOM 身份与型，不经坐标反
  // 查；触发主路 pointerup 手势内（iOS click 合成事件
  // 非可信激活、进编辑链未达的同族根治，与画布落焦/
  // 斜杠行激活同口径），click 兜底去重。回写双路：
  // 预览面 markEdit op 按型+同型序位+旧文定位源码跨
  // 度（core replace_inline_face 单源）；编辑面改面
  // 文本节点后派 input 同步（标记元素保形、读回折字
  // 面）。面外普通文本不经此路（预览进源码/编辑落光
  // 标，canvas tapLand 显式兜底）。
  const FACE_SEL = 'strong, em, s, del, code, u, '
    + 'mark.moment-highlight, span.moment-highlight, '
    + 'span.mn-tag-text, a, sup.footnote-ref, .math-inline, '
    + 'span.mn-atom[data-moment-atom]';
  function faceKind(el) {
    if (!el || !el.tagName) return null;
    const cls = el.classList;
    if (cls.contains('mn-atom') && el.hasAttribute('data-moment-atom')) {
      return 'atom:' + el.getAttribute('data-moment-atom');
    }
    if (cls.contains('mn-tag-text')) return 'hashtag';
    if (cls.contains('moment-highlight')) return 'highlight';
    if (cls.contains('footnote-ref')) return 'footnote';
    if (cls.contains('math-inline')) return 'formula';
    switch (el.tagName) {
      case 'STRONG': {
        const em = el.querySelector(':scope > em');
        return em && em.textContent === el.textContent
          ? 'boldItalic' : 'bold';
      }
      case 'EM': {
        const st = el.querySelector(':scope > strong');
        if (st && st.textContent === el.textContent) return 'boldItalic';
        const p = el.parentElement;
        if (p && p.tagName === 'STRONG'
            && p.textContent === el.textContent) return null;
        return 'italic';
      }
      case 'S': case 'DEL': return 'strikethrough';
      case 'CODE': return 'code';
      case 'U': return 'underline';
      case 'A': {
        if (el.closest('.footnote-ref')) return 'footnote';
        if (cls.contains('moment-wiki-link')) return 'wiki';
        if (cls.contains('footnote-backref')) return null;
        return 'link';
      }
      default: return null;
    }
  }
  function faceOf(target) {
    if (!target || !target.closest) return null;
    if (target.closest('#slash-panel, .mn-atom-editor-wrap, '
        + 'button, input, textarea, .todo-checkbox, [role="checkbox"]')) {
      return null;
    }
    const el = target.closest(FACE_SEL);
    if (!el || !root.contains(el)) return null;
    // 编辑面 typed 原子归既有 atom 面板（data-mn-atom
    // JSON 身份），本路只接预览原子与标记面。
    if (el.classList.contains('mn-atom')
        && el.hasAttribute('data-mn-atom')) return null;
    if (el.closest('span.mn-atom[data-mn-atom]')) return null;
    if (el.closest('pre')) return null;
    const hit = el.closest('.md-hit');
    const host = el.closest('[data-bid]');
    if (!hit && !host) return null;
    if (host && ['mdsrc', 'codeBlock', 'musicInput']
        .includes(host.dataset.btype)) return null;
    if (!el.closest('.editor-body')) return null;
    let faceEl = el;
    let kind = faceKind(el);
    if (!kind && el.tagName === 'EM' && el.parentElement
        && el.parentElement.tagName === 'STRONG') {
      faceEl = el.parentElement;
      kind = 'boldItalic';
    }
    if (!kind) return null;
    // 脚注面认 sup 本体（内层 a 同面不重复计数）。
    if (kind === 'footnote') {
      faceEl = el.closest('.footnote-ref') || el;
    }
    const scope = hit || host;
    const faces = Array.from(scope.querySelectorAll(FACE_SEL))
      .filter((f) => faceKind(f) === kind
        && !(kind === 'footnote' && f.tagName === 'A'));
    const occurrence = faces.indexOf(faceEl);
    let oldInner = faceEl.textContent;
    if (kind === 'footnote') {
      const a = faceEl.querySelector('a') || faceEl;
      const href = a.getAttribute && a.getAttribute('href') || '';
      const m = href.match(/^#fn-(.+)$/);
      if (m) oldInner = decodeURIComponent(m[1]);
    }
    if (kind === 'formula' && faceEl.dataset && faceEl.dataset.tex) {
      oldInner = faceEl.dataset.tex;
    }
    return { el: faceEl, kind, occurrence, oldInner,
      bid: hit ? (hit.dataset.bids || '').split(',')[0]
        : host.dataset.bid,
      preview: !!hit, host };
  }
  let facePanelEl = null;
  const closeFacePanel = () => {
    if (facePanelEl) { facePanelEl.remove(); facePanelEl = null; }
  };
  bridgeDisposers.push(closeFacePanel);
  function openFacePanel(face) {
    closeFacePanel();
    closeAtomEditor();
    const labels = window.__mnAtomLabels || {};
    const titleText = labels[face.kind]
      || labels[face.kind.replace('atom:', '')] || '';
    const isCode = ['code', 'formula'].includes(face.kind)
      || face.kind === 'atom:codeBlock';
    const wrap = document.createElement('div');
    wrap.className = 'mn-atom-editor-wrap';
    wrap.setAttribute('role', 'dialog');
    wrap.dataset.faceKind = face.kind;
    const form = document.createElement('div');
    form.className = 'slash-link-form';
    const title = document.createElement('div');
    title.className = 'slash-link-title';
    title.textContent = titleText;
    wrap.setAttribute('aria-label', titleText);
    form.appendChild(title);
    const ta = document.createElement('textarea');
    ta.className = 'mn-atom-editor';
    ta.value = face.oldInner;
    ta.setAttribute('aria-label', titleText);
    ta.rows = isCode ? 1
      : Math.min(6, Math.max(1, ta.value.split('\n').length));
    if (isCode) ta.style.fontFamily = 'var(--font-family-mono)';
    form.appendChild(ta);
    const actions = document.createElement('div');
    actions.className = 'slash-link-actions';
    const cancelBtn = document.createElement('button');
    cancelBtn.type = 'button';
    cancelBtn.textContent = labels.cancel || '';
    const saveBtn = document.createElement('button');
    saveBtn.type = 'button';
    saveBtn.className = 'slash-link-submit';
    saveBtn.textContent = labels.save || '';
    actions.appendChild(cancelBtn);
    actions.appendChild(saveBtn);
    form.appendChild(actions);
    wrap.appendChild(form);
    // 几何定位认 placeAtomPanel 单点（与原子面板同
    // 键盘带钳）。
    const rect = face.el.getBoundingClientRect();
    placeAtomPanel(wrap, rect, face.el);
    facePanelEl = wrap;
    focusHost(ta);
    ta.select();
    let done = false;
    const commit = (save, via) => {
      if (done) return;
      done = true;
      const text = ta.value;
      closeFacePanel();
      if (!save) {
        mnNote('inline face edit cancelled kind=' + face.kind
          + ' via=' + via);
        return;
      }
      if (text === face.oldInner) {
        mnNote('inline face edit unchanged kind=' + face.kind);
        return;
      }
      if (face.preview) {
        dioxus.send(JSON.stringify({
          op: 'markEdit', id: face.bid, kind: face.kind,
          occurrence: face.occurrence, old: face.oldInner, text,
        }));
      } else if (face.el.isConnected) {
        if (text === '') face.el.remove();
        else face.el.textContent = text;
        const host = face.host;
        if (host && host.isConnected) {
          host.dispatchEvent(new InputEvent('input', {
            bubbles: true, inputType: 'insertText', data: text,
          }));
        }
      }
      mnNote('inline face edit save kind=' + face.kind
        + ' occ=' + face.occurrence + ' via=' + via
        + ' preview=' + (face.preview ? 1 : 0));
    };
    [cancelBtn, saveBtn].forEach((b) => b.addEventListener(
      'pointerdown', (pe) => pe.preventDefault()));
    cancelBtn.addEventListener('click', () => commit(false, 'button'));
    saveBtn.addEventListener('click', () => commit(true, 'button'));
    ta.addEventListener('keydown', (ke) => {
      ke.stopPropagation();
      // 编辑框内 Ctrl/Cmd+A 全选焦点游程（同原子编辑框）。
      if ((ke.ctrlKey || ke.metaKey) && !ke.altKey
          && (ke.key === 'a' || ke.key === 'A')) {
        ke.preventDefault();
        commit(true, 'select-all');
        selectAllFocusRun(host);
        requestAnimationFrame(() => selectAllFocusRun(host));
      } else if (ke.key === 'Enter' && (!ke.shiftKey || isCode)
          && !ke.isComposing) {
        ke.preventDefault();
        commit(true, 'enter');
      } else if (ke.key === 'Escape') {
        ke.preventDefault();
        commit(false, 'esc');
      }
    });
    const openedAt = Date.now();
    ta.addEventListener('blur', (be) => {
      if (be.relatedTarget && wrap.contains(be.relatedTarget)) return;
      // pointerup 开面板后合成 click 的焦点转移会抢走
      // textarea 焦点（落 md-hit/宿主），开后 600ms 内
      // 的 blur 是该回声、不是用户离开：回焦不提交。
      if (Date.now() - openedAt < 600) {
        setTimeout(() => { if (facePanelEl === wrap) focusHost(ta); }, 0);
        return;
      }
      commit(true, 'blur');
    });
    mnNote('inline face edit open kind=' + face.kind
      + ' occ=' + face.occurrence
      + ' preview=' + (face.preview ? 1 : 0));
  }
  let facePress = null;
  let faceTapDone = null;
  root.addEventListener('pointerdown', (e) => {
    facePress = null;
    if ((e.isPrimary !== undefined && !e.isPrimary)
        || (e.pointerType === 'mouse' && e.button !== 0)
        || e.ctrlKey || e.metaKey) return;
    const face = faceOf(e.target);
    if (!face) return;
    facePress = { face, x: e.clientX, y: e.clientY,
      t: Date.now(), id: e.pointerId };
  }, true);
  root.addEventListener('pointerup', (e) => {
    const p = facePress;
    facePress = null;
    if (!p || e.pointerId !== p.id) return;
    const dx = e.clientX - p.x, dy = e.clientY - p.y;
    if (dx * dx + dy * dy > 100 || Date.now() - p.t > 600) return;
    const sel = window.getSelection();
    if (sel && sel.rangeCount && !sel.isCollapsed) return;
    faceTapDone = { x: e.clientX, y: e.clientY, t: Date.now() };
    e.preventDefault();
    openFacePanel(p.face);
  }, true);
  root.addEventListener('pointercancel', () => { facePress = null; }, true);
  root.addEventListener('click', (e) => {
    if (e.ctrlKey || e.metaKey) return;
    const face = faceOf(e.target);
    if (!face) return;
    e.preventDefault();
    e.stopPropagation();
    if (faceTapDone && Date.now() - faceTapDone.t <= 1000) {
      const dx = e.clientX - faceTapDone.x;
      const dy = e.clientY - faceTapDone.y;
      if (dx * dx + dy * dy <= 4) {
        // pointerup 已开面板：合成 click 只回焦编辑框，
        // 不二次开、不让焦点落回面宿主触发 blur 提交。
        const ta = facePanelEl
          && facePanelEl.querySelector('textarea');
        if (ta) { focusHost(ta); ta.select(); }
        return;
      }
    }
    openFacePanel(face);
  }, true);
  // 空段首插原子开面板（fix/web-slash-head-mix）：Rust
  // op_convert 产原子后经 dom_set 回写活 DOM，面板须等
  // 原子面落地再开——rAF 有界重试认 data-mn-atom id 身
  // 份，不按文本/坐标反查（同文相邻不串面）。
  window.__mnOpenAtomEditorById = (bid, atomId) => {
    let tries = 0;
    const attempt = () => {
      const host = root.querySelector('[data-bid="' + bid + '"]');
      const sp = host ? [...host.querySelectorAll('span.mn-atom')].find((s) => {
        try { return JSON.parse(s.getAttribute('data-mn-atom')).id === atomId; }
        catch (_) { return false; }
      }) : null;
      if (sp) {
        openAtomEditor(sp);
        mnNote('inline atom edit open via slash-head-insert id=' + atomId);
        return;
      }
      if (++tries < 90) requestAnimationFrame(attempt);
      else mnNote('inline atom edit open via slash-head-insert missed id=' + atomId + ' src=editor-js-bridge');
    };
    attempt();
  };
  // 编辑面链接点按落光标不导航（混排矩阵点不进根治）：
  // contenteditable 内 <a> 点击各引擎默认不一（Chromium
  // 导航），preventDefault 只压导航、mousedown 已落光标；
  // Ctrl/Cmd+点保留打开。只读预览面（无 data-bid 宿主）
  // 不干预。
  root.addEventListener('click', (e) => {
    if (e.ctrlKey || e.metaKey) return;
    const a = e.target && e.target.closest ? e.target.closest('a') : null;
    if (!a || !root.contains(a)) return;
    // 编辑页正文内链接恒落光标/进源码不导航（含 md-hit
    // 预览面：点击本就进源码编辑，导航是竞速误跳）。
    if (!a.closest('.editor-body')) return;
    e.preventDefault();
    mnNote('editor link click caret (no navigate)');
  }, true);
  // 整选输入拦截（2026-12-12 云浏览器实测：点引用整选
  // 后打 Q9，选区被原生替换、胶囊销毁变纯文本不恢复）。
  // 语义：整选 + 打字/组字/粘贴 = 进子编辑（型保真、
  // 输入为子编辑初值、提交才落 children）；整选 + 退格/
  // Delete = 整删原子（显式删除、邻文保真、光标落原
  // 位）；整选 + Enter = 开子编辑。无文型（divider/
  // image/gallery）无子编辑：打字落原子后文本、不销毁。
  const ATOM_EDIT_TYPES = ['quote','callout','codeBlock','heading','heading1','heading2','heading3','todo','bulleted-list','numbered-list','bulletList','numberList','formula','mathBlock','imageTextRow'];
  function selectedAtom() {
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || sel.isCollapsed) return null;
    const r = sel.getRangeAt(0);
    for (const sp of root.querySelectorAll('span.mn-atom')) {
      if (!sp.parentNode) continue;
      // 整选判据认 DOM 身份：选区两端与 selectNode(sp)
      // 两端逐点相等才算整选该面。旧源码坐标相等口径在
      // 同文/空文相邻原子间坐标可重合、反查串面（点错
      // 相邻同病）；边界点比较无坐标换算、多一字少一字
      // 亦不算。重涂恢复的文本端点与元素边界同点等价。
      const ar = document.createRange();
      ar.selectNode(sp);
      if (r.compareBoundaryPoints(Range.START_TO_START, ar) === 0
          && r.compareBoundaryPoints(Range.END_TO_END, ar) === 0) return sp;
    }
    return null;
  }
  function atomNodeOf(sp) {
    try { return JSON.parse(sp.getAttribute('data-mn-atom')); } catch (_) { return null; }
  }
  function deleteSelectedAtom(sp, via) {
    // 整删单点：不走原生选区删除（跨 ce=false 边界各
    // 引擎行为不一），删 span 后光标落原位、同步落模型。
    const node = atomNodeOf(sp);
    const parent = sp.parentNode;
    const idx = Array.prototype.indexOf.call(parent.childNodes, sp);
    const host = sp.closest('[data-bid]');
    sp.remove();
    // 原位落点走文本锚（扩大审计同族）：元素边界无几何
    // 锚、光标绘上行行首。认删除点紧邻节点形态落锚。
    const next = parent.childNodes[Math.min(idx, parent.childNodes.length)] || null;
    const prev = parent.childNodes[Math.min(idx, parent.childNodes.length) - 1] || null;
    let pn, po;
    if (next && next.nodeType === 3) { pn = next; po = 0; }
    else if (next) { [pn, po] = caretAnchorBeforeEl(next); }
    else if (prev && prev.nodeType === 3) { pn = prev; po = visEndOfTextNode(prev); }
    else if (prev) { [pn, po] = caretAnchorAfterEl(prev); }
    else {
      const t = document.createTextNode('\u200b');
      parent.appendChild(t); pn = t; po = 0;
    }
    const r = document.createRange();
    r.setStart(pn, po);
    r.collapse(true);
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
    if (host) scheduleInputSync(host);
    mnNote('inline atom deleted via ' + via + ' type=' + (node && node.type));
  }
  root.addEventListener('keydown', (e) => {
    if (atomEditorEl) return;
    // 组字进行中选区恒为 marked、整选原子形态不存在，
    // 逐键全原子扫描纯属组字热路径重活（iOS 229 lag
    // 同族：逐键全量只认必要拍）。首键 229 时 composing
    // 标志未起、仍走扫描拦截，compositionstart 兜底同在。
    if (composing) return;
    const sp = selectedAtom();
    if (!sp) return;
    const node = atomNodeOf(sp);
    const editable = node && ATOM_EDIT_TYPES.includes(node.type);
    if (e.key === 'Backspace' || e.key === 'Delete') {
      e.preventDefault();
      e.stopPropagation();
      deleteSelectedAtom(sp, e.key);
      return;
    }
    if (e.key === 'Enter' && editable) {
      e.preventDefault();
      e.stopPropagation();
      openAtomEditor(sp);
      mnNote('inline atom edit open via enter-selected type=' + node.type);
      return;
    }
    const composingKey = e.key === 'Process' || e.keyCode === 229;
    if (editable && (composingKey || (e.key.length === 1 && !e.ctrlKey && !e.metaKey && !e.altKey))) {
      e.preventDefault();
      e.stopPropagation();
      // 整选打字/组字/粘贴不销毁原内容（2026-12-12 生产域
      // 实测改判）：初值=原内文+输入、光标落尾追加；显式
      // 双击/Enter 进子编辑才全选种子。
      openAtomEditor(sp, sp.textContent + (composingKey ? '' : e.key));
      mnNote('inline atom edit open via ' + (composingKey ? 'composition' : 'typing')
        + '-selected type=' + node.type);
      return;
    }
    if (!editable && e.key.length === 1 && !e.ctrlKey && !e.metaKey && !e.altKey) {
      // 无文型整选打字：字手工落原子后邻文（原生插入在
      // ce=false 边界各引擎会替换原子/吸入面内，实测
      // Chromium 把整选空原子替换成带面样式的文本）。
      e.preventDefault();
      e.stopPropagation();
      insertTextAfterAtom(sp, e.key);
      mnNote('inline atom typing-after type=' + (node && node.type));
    }
  }, true);
  // beforeinput 路（insertText 无 keydown 的引擎/自动
  // 化输入、移动端软键盘）：与 keydown 同语义拦截，
  // 整选输入不走原生选区替换。
  root.addEventListener('beforeinput', (e) => {
    if (atomEditorEl) return;
    // 组字拍（insertCompositionText）同 keydown 口径跳扫描；
    // 上屏拍 isComposing=false 照常拦截整选输入。
    if (e.isComposing) return;
    const sp = selectedAtom();
    if (!sp) return;
    const node = atomNodeOf(sp);
    const editable = node && ATOM_EDIT_TYPES.includes(node.type);
    if (e.inputType === 'deleteContentBackward' || e.inputType === 'deleteContentForward') {
      e.preventDefault();
      e.stopPropagation();
      deleteSelectedAtom(sp, e.inputType);
      return;
    }
    if (e.inputType === 'insertParagraph' || e.inputType === 'insertLineBreak') {
      if (editable) {
        e.preventDefault();
        e.stopPropagation();
        openAtomEditor(sp);
        mnNote('inline atom edit open via beforeinput-enter type=' + node.type);
      }
      return;
    }
    if ((e.inputType === 'insertText' || e.inputType === 'insertCompositionText')
        && e.data) {
      e.preventDefault();
      e.stopPropagation();
      if (editable) {
        openAtomEditor(sp, sp.textContent + e.data);
        mnNote('inline atom edit open via beforeinput-' + e.inputType + ' type=' + node.type);
      } else {
        insertTextAfterAtom(sp, e.data);
        mnNote('inline atom beforeinput-after type=' + (node && node.type));
      }
    }
  }, true);
  root.addEventListener('compositionstart', (e) => {
    if (atomEditorEl) return;
    const sp = selectedAtom();
    if (!sp) return;
    const node = atomNodeOf(sp);
    if (!node || !ATOM_EDIT_TYPES.includes(node.type)) return;
    // keydown 229 未先行拦截的引擎兜底：开子编辑承接，
    // 不 preventDefault（组字已在宿主起、取消即丢字；
    // 焦点移 textarea 后 IME 续组字落编辑区）。
    openAtomEditor(sp, sp.textContent);
    mnNote('inline atom edit open via compositionstart-selected type=' + node.type);
  }, true);
  function insertTextAfterAtom(sp, text) {
    const host = sp.closest('[data-bid]');
    const tn = document.createTextNode(text);
    sp.parentNode.insertBefore(tn, sp.nextSibling);
    const r = document.createRange();
    r.setStart(tn, text.length);
    r.collapse(true);
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
    if (host) scheduleInputSync(host);
  }
  root.addEventListener('paste', (e) => {
    if (atomEditorEl) return;
    // 结构化载荷粘贴（I5）不进原子子编辑草稿，
    // 放行 canvas paste splice 恢复身份（选区罩
    // 原子时 before/after 切分即替换该原子）。
    if (clipReadPayload(e.clipboardData)) return;
    const sp = selectedAtom();
    if (!sp) return;
    const node = atomNodeOf(sp);
    if (!node) return;
    const text = e.clipboardData ? e.clipboardData.getData('text/plain') : '';
    e.preventDefault();
    e.stopPropagation();
    if (!ATOM_EDIT_TYPES.includes(node.type)) {
      insertTextAfterAtom(sp, text);
      mnNote('inline atom paste-after type=' + node.type + ' len=' + text.length);
      return;
    }
    openAtomEditor(sp, sp.textContent + text);
    mnNote('inline atom edit open via paste-selected type=' + node.type + ' len=' + text.length);
  }, true);
  window.__mnSetHtml = (bid, html, offset) => {
    resetComposing('slash-apply-set-html', bid);
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return;
    el.innerHTML = html;
    decorateAtoms(el);
    // 失焦提交防抢回（线X 项4）：用户已点他段时
    // dom_set 只换 HTML、不落焦（一次性旗消费即清）。
    if (window.__mnNoStealBid === bid) {
      window.__mnNoStealBid = null;
      mnNote('dom set no-steal bid=' + bid);
      return;
    }
    // 落点守卫已武装他块（粘贴/拆分双投递：dom_set 回
    // 写首块、focus 守卫落末块）：dom_set 附带聚焦不得
    // 抢回首块——投递序反转时光标被拽回上行且守卫随
    // focusin 他块撤防、无人拉回。只换 HTML，终局落点
    // 归守卫（fix_web_caret_jump_insert_paste）。
    if (mnMdFocusGuard && mnMdFocusGuard.bid !== bid) {
      mnNote('dom set no-steal guard bid=' + bid
        + ' guardBid=' + mnMdFocusGuard.bid + ' src=editor-js-bridge');
      return;
    }
    window.__mnFocus(bid, offset);
  };
  // 行内派生重涂（web-editor-text-run S1）：Rust 在同步
  // 落模型后把 core 派生涂装版 HTML 回推至此。涂装纯显
  // 示层（span.mn-tag-text 蓝字标签 / mark.moment-highlight），本函数
  // 只决定「是否值得换 DOM」：组字中不换（marked 文本
  // 不可重构）、候选文本与现 DOM 文本（剥零宽锚后）不
  // 恒等不换（同步后又有新键入、本候选已过时，等下一
  // 拍）、涂装签名（元素种类+文本序）已一致不换（成形
  // 态未变、免扰光标）、块内有非折叠选区不换。真换时
  // 按字符偏移保光标（与 __mnSetHtml 同口径）。跳过原
  // 因与已涂各经 mnNote 回传 Diag（决策记行）。
  window.__mnPaint = (bid, html) => {
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return;
    if (composing) { mnNote('inline paint skip composing bid=' + bid + ' src=editor-js-bridge'); return; }
    const tpl = document.createElement('template');
    tpl.innerHTML = html;
    const norm = (s) => (s || '').replace(/\u200b/g, '').replace(/\u00a0/g, ' ');
    // 模型等价文本：涂装元素的字面定界符不在元素文本
    // 内，须回裹再比（mark ==、strong/b **、em/i *、
    // s ~~/code `，与 core emit_painted 派生同表）；
    // 两侧同式（DOM 已涂装时同样回裹），<br> 记 \n。
    // 裸 textContent 对比会让任何含涂装的候选恒
    // stale（S1 探针实证）。嵌套元素递归回裹
    // （strong>em → ***…*** 与模型字面同形）。
    const WRAP = { STRONG: '**', B: '**', EM: '*', I: '*', S: '~~', STRIKE: '~~', DEL: '~~', CODE: '`' };
    const modelText = (node) => {
      let out = '';
      const walk = (n) => {
        n.childNodes.forEach((c) => {
          if (c.nodeType === 3) out += c.textContent;
          else if (c.nodeType === 1) {
            if (c.tagName === 'BR') out += '\n';
            else if (c.tagName === 'A') {
              out += '['; walk(c); out += '](' + (c.getAttribute('href') || '') + ')';
            } else if (c.tagName === 'MARK' && c.classList.contains('moment-highlight')) {
              out += '=='; walk(c); out += '==';
            } else if (WRAP[c.tagName]) {
              out += WRAP[c.tagName]; walk(c); out += WRAP[c.tagName];
            } else walk(c);
          }
        });
      };
      walk(node);
      return out;
    };
    const candText = norm(modelText(tpl.content));
    const domText = norm(modelText(el));
    if (candText !== domText) {
      mnNote('inline paint skip stale bid=' + bid +
        ' cand=' + JSON.stringify(candText.slice(-16)) +
        ' dom=' + JSON.stringify(domText.slice(-16)) + ' src=editor-js-bridge');
      return;
    }
    const sig = (n) => [...n.querySelectorAll('span.mn-tag-text, mark.moment-highlight, span.mn-atom, strong, em, s, code, b, i, a')]
      .map((e) => e.tagName + ':' + e.textContent + ':' + (e.getAttribute('data-mn-atom') || e.getAttribute('href') || '')).join('|');
    if (sig(tpl.content) === sig(el)) {
      mnNote('inline paint skip same bid=' + bid + ' src=editor-js-bridge');
      return;
    }
    const sel = window.getSelection();
    let caret = -1;
    let caretLen = 0;
    if (sel.rangeCount) {
      const r = sel.getRangeAt(0);
      if (el.contains(r.startContainer)) {
        // 选区保真重涂（fix_web_slash_tag_paint）：旧口径
        // 非折叠选区直接跳过，斜杠 hashtag 种子选中态
        // 推涂恒被吞、标签恒黑。改捕获偏移+长度、换
        // DOM 后同口径复位选区（__mnFocus 带 len）。
        const o = rangeOffsets(el, r);
        caret = o.start;
        caretLen = o.len;
      }
    }
    el.innerHTML = html;
    decorateAtoms(el);
    if (caret >= 0) window.__mnFocus(bid, caret, caretLen);
    mnNote('inline paint applied bid=' + bid);
  };
  // md 预览→源码的落点守卫（M9 复核）：目标源码块由 Dioxus
  // 在点击后异步挂载，且合并路径的 persist/物化 effect 会再
  // 触发重渲染换掉节点，固定延时（如旧实现 setTimeout 60ms）
  // 与之竞速、整段丢失聚焦（list-group 实测选区为空、active
  // 为 BODY）。改走确定性挂载信号：MutationObserver 守到可
  // 编辑目标出现即经 __mnFocus 落点，目标被重挂载替换则对
  // 新节点重落；守卫不按时间/帧数撤防（落点后一帧看似落稳、
  // 其后仍有重挂载的实测教训），只在用户接管时撤防——按键/
  // 点按/开始组字（capture 阶段先于本次输入的 DOM 变更，绝
  // 不与输入抢光标）、焦点转到其他块、或桥清理。全程无定时器。
  let mnMdFocusGuard = null;
  const disarmMdFocusGuard = (reason) => {
    if (!mnMdFocusGuard) return;
    // 撤防原因回传（feat_web_diag_decision_coverage）：
    // 此前四路撤防（按键/点按/组字/焦点转他块）不可分。
    mnNote('focus guard disarmed reason=' + (reason || 'cleanup') + ' bid=' + mnMdFocusGuard.bid + ' src=editor-js-bridge');
    mnMdFocusGuard.observer.disconnect();
    mnMdFocusGuard = null;
  };
  bridgeDisposers.push(() => disarmMdFocusGuard('cleanup'));
  root.addEventListener('keydown', () => disarmMdFocusGuard('keydown'), true);
  root.addEventListener('pointerdown', () => disarmMdFocusGuard('pointerdown'), true);
  root.addEventListener('compositionstart', () => disarmMdFocusGuard('composition'), true);
  root.addEventListener('focusin', (e) => {
    if (!mnMdFocusGuard) return;
    const el = e.target && e.target.closest ? e.target.closest('[data-bid]') : null;
    if (el && el.dataset.bid !== mnMdFocusGuard.bid) disarmMdFocusGuard('focus-other');
  }, true);
  window.__mnFocusAtMount = (bid, offset, len, auth) => {
    disarmMdFocusGuard('replace');
    const findTarget = () => {
      const el = root.querySelector('[data-bid="' + bid + '"]');
      return el && el.isContentEditable ? el : null;
    };
    const guard = { bid, observer: null, appliedEl: null, activated: false };
    // 目标渲染为 MD 预览（.md-hit 无 data-bid）/原子块时
    // 可编辑目标永不出现，守卫旧口径恒等、光标滞留上行
    // （粘贴末行 # 标题实证）：预览面经 mdEnter/focusBlock
    // 激活为源码编辑态后由 observer 落点（与方向键
    // landPreview 同路）；原子面落相邻可编辑条目
    // （placeNativeAt 同口径）后撤防，不留陈旧守卫抢焦。
    const tryFallback = () => {
      if (guard.activated) return;
      const hit = [...root.querySelectorAll('.md-hit')]
        .find((n) => (n.dataset.bids || '').split(',').includes(bid));
      if (hit) {
        guard.activated = true;
        const bids = (hit.dataset.bids || '').split(',').filter(Boolean);
        if (bids.length >= 2) {
          dioxus.send(JSON.stringify({ op: 'mdEnter', id: bids[0], bids, off: offset }));
        } else {
          dioxus.send(JSON.stringify({ op: 'focusBlock', id: bid, collapsed: true }));
        }
        mnNote('focus guard preview-activate bid=' + bid + ' off=' + offset
          + ' group=' + bids.length + ' src=editor-js-bridge');
        return;
      }
      const entries = docEntries();
      const i = entryIndexOfBid(entries, bid);
      if (i >= 0 && entries[i].kind === 'atomic') {
        guard.activated = true;
        mnNote('focus guard atomic-land bid=' + bid + ' off=' + offset
          + ' src=editor-js-bridge');
        placeNativeAt({ bid, off: offset });
        disarmMdFocusGuard('atomic-land');
      }
    };
    const apply = (el) => {
      guard.appliedEl = el;
      // 守卫只救援、不覆盖原生落点（fix_web_tap_caret_jump，
      // 用户 2026-12-22 真机：点「的」右侧光标先落对、不到
      // 一秒右跳一字，偶发左跳）：武装偏移来自 pointerdown
      // caretRangeFromPoint 估算，与 Safari 触摸原生落点亲和
      // 可差一字；旧口径挂载/重挂载即无条件 __mnFocus 覆
      // 写，focusBlock 重渲换节点时把已落对的原生光标拽到
      // 估算位。整替为救援语义：目标内已有折叠光标（原生
      // 已落）恒不干预，只记决策行；选区丢失（落 BODY/他
      // 块）才以武装偏移救援落点。len 选区形不走此守卫
      // 口径（显式选区意图照常落）。
      const sel = window.getSelection();
      // 权威落点（auth，结构操作 focus_req）：武装偏移是
      // 模型真值，同块旧光标在场不构成 native-hold——只
      // 认偏移已对齐才 hold，否则落武装位（插入块后同
      // 节点换 innerHTML 光标塌段首、守卫因元素未变不
      // 救援的同族面）。点按估算武装（auth 缺席）维持
      // 原生落点优先口径不变。
      if (!len && sel && sel.rangeCount && sel.isCollapsed
          && sel.anchorNode && el.contains(sel.anchorNode)
          && (!auth || posFromNode(el, sel.anchorNode, sel.anchorOffset) === offset)) {
        mnNote('focus guard native-hold bid=' + bid + ' off=' + offset
          + ' src=editor-js-bridge');
        return;
      }
      mnNote('focus guard rescue-apply bid=' + bid + ' off=' + offset
        + ' src=editor-js-bridge');
      window.__mnFocus(bid, offset, len);
    };
    guard.observer = new MutationObserver(() => {
      if (mnMdFocusGuard !== guard) return;
      const el = findTarget();
      if (el && el !== guard.appliedEl) apply(el);
      else if (!el) tryFallback();
    });
    mnMdFocusGuard = guard;
    const now = findTarget();
    if (now) apply(now);
    else tryFallback();
    guard.observer.observe(root, { childList: true, subtree: true });
  };
  // ---------- 块排序（iOS 桌面式长按拾起，新增能力） ----------
  // 原版 editor.js 有一套从未接线的拖拽实现（无元素被设
  // draggable、三个处理函数无引用、活体不可用）；这里以指
  // 针事件自建引擎，无拖柄：拾起的单元本体即浮块。触屏
  // 长按 480ms 拾起（文本族不拾起恒认原生选区，
  // pickupAllowed 单点；codeBlock/胶囊光标在本块内时
  // 不武装、选词接管）；桌面原子/组合块按下移动 ≥6px
  // 拾起、codeBlock/胶囊静止 hold 280ms 拾起（移动
  // >6px 视为选词、本次按下放弃）。拾起同帧震动反馈
  // + 玻璃抬升（.mn-lifted，
  // 拾起框按块自身视觉面动态定形、视觉面等距外扩轻微
  // 缩小，见 resolveLiftSurface/LIFT_INSET）；
  // 拖动由单一 rAF 循环驱动：浮块以 translate 属性跟指
  // （transform 只管拾起/落位的 scale 弹簧；拾起缩放以
  // 视觉面中心为原点、抓握点位移由 translate 补偿，见
  // LIFT_INSET），落点按缓
  // 存 rect + 累计滚动量以最近中点规则判定，兄弟以
  // FLIP 链让位（--motion-reorder），边缘自动滚动同由
  // rAF 循环每帧步进（旧引擎只在 pointermove 时滚、手
  // 指停在边缘不滚）。松手浮块弹簧落位，落定同帧发
  // moveBlock{ids,to,sync} 给 Rust 重排落盘并清全部
  // transform（撤销栈由消息循环按结构性变化压栈）；取
  // 消（pointercancel/blur/Esc）走 --motion-reorder 曲
  // 线复位、不发 moveBlock。单元 = 栏/
  // 正文容器的直子元素；ids 解析序：data-bids（预览/列表
  // 组）> data-bid/data-wrapbid（直子自带）> 内嵌 [data-bid]
  // （todo 行/列表/标注的内层可编辑区，其 id 由 Rust
  // find_loc 解析到顶层块）。
  function unitBids(unit) {
    if (!unit || !unit.getAttribute) return null;
    const multi = unit.getAttribute('data-bids');
    if (multi) return multi.split(',').filter(Boolean);
    // 列表宿主本体即顶层块（data-listbid）：内层首项 id
    // 不是顶层块，拾起/菜单/排序的 ids 须为列表块本身。
    const listBid = unit.getAttribute('data-listbid');
    if (listBid) return [listBid];
    const own = unit.getAttribute('data-bid') || unit.getAttribute('data-wrapbid');
    if (own) return [own];
    const inner = unit.querySelector ? unit.querySelector('[data-bid]') : null;
    if (inner) return [inner.getAttribute('data-bid')];
    return null;
  }
  function unitOf(node) {
    const body = root.querySelector('.editor-body');
    if (!body || !node) return null;
    let el = node.nodeType === 1 ? node : node.parentElement;
    while (el && el !== body && el !== root) {
      const p = el.parentElement;
      if (!p) return null;
      // 游程段落即单元（S2）：上行到 .run-host 直子即停，
      // 不把整宿主当一个单元（段落自身形状/拖拽口径与逐
      // 块时代的块单元一致）。
      if (p.classList && p.classList.contains('run-host')) {
        return unitBids(el) ? el : null;
      }
      if (p === body || (p.classList && p.classList.contains('editor-column'))) {
        return unitBids(el) ? el : null;
      }
      el = p;
    }
    return null;
  }
  function allUnits() {
    const body = root.querySelector('.editor-body');
    if (!body) return [];
    const out = [];
    const collect = (parent) => {
      for (const child of parent.children) {
        if (child.classList && child.classList.contains('editor-column')) { collect(child); continue; }
        // 游程宿主展开为段落单元（S2）：宿主本体不是单元。
        if (child.classList && child.classList.contains('run-host')) {
          for (const p of child.children) { if (unitBids(p)) out.push(p); }
          continue;
        }
        if (unitBids(child)) out.push(child);
      }
    };
    collect(body);
    return out;
  }

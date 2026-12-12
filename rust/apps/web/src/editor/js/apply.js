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
  function applyInline(act, el) {
    // 行内命令（斜杠审计 S3）：旧实现先 strip 再靠 execCommand
    // + savedRange 包裹——strip 改了文本节点后选区失效，包裹
    // 经常落空；无选区时加粗/斜体更是空转。新实现：剥离前先
    // 按偏移捕获选区，剥离后按偏移差重建选区，再手工包裹元素；
    // 无选区则插入带原版占位文（种子文，语言包键
    // editor.inline_seed，桥装载时由 Rust 按当前语言解析
    // 注入 window.__mnSeedInline，fix_factory_seed_
    // i18n_2）的包裹，光标落其后。
    hostOf(el).focus();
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
      r.setStartAfter(node);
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
    hostOf(el).focus();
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
    hostOf(el).focus();
    let had = restoreSel(el);
    if (!had) {
      // W1 link 落点根治：表单获焦+strip 令牌后 savedRange
      // 失效时旧实现无兜底，选区停宿主起点、链接落前段。
      // 按 strip 令牌起点坐标显式落点（与 applyInlineSource
      // 同口径），无令牌记录则落段末。
      const pos = el.__mnStrip ? el.__mnStrip.pos : (el.innerText || '').length;
      had = selectRange(el, pos, 0);
      if (!had) {
        // 空宿段无文本节点：range 直落元素内
        const r = document.createRange();
        r.setStart(el, 0); r.collapse(true);
        const s2 = window.getSelection();
        s2.removeAllRanges(); s2.addRange(r);
        had = true;
      }
      mnNote('link apply fallback caret bid=' + bid + ' pos=' + pos);
    }
    const sel = window.getSelection();
    if (had && sel.rangeCount && !sel.getRangeAt(0).collapsed) {
      document.execCommand('createLink', false, url);
    } else {
      // 无选区（斜杠审计 S8，原版口径）：插入字面 Markdown
      // 链接（文本取种子文，语言包键 editor.link_seed，
      // 桥装载时注入 window.__mnSeedLink，同 applyInline
      // 注记），不造以 URL 为文本的 <a>
      document.execCommand('insertText', false, '[' + (window.__mnSeedLink || '') + '](' + url + ')');
    }
    return el.innerHTML;
  };
  window.__mnFocus = (bid, offset, len) => {
    let tries = 0;
    // 聚焦平滑（调优评估衔接项）：落点后一帧检查光标 rect，
    // 出视口才做 block:'nearest' 最小滚动——原生 focus 滚动在
    // 本应用的 Safari 标签页几何下有帧级闪烁/不到位风险；不给
    // 块插入加高度动画（会与 contenteditable 光标打架）。
    const ensureVisible = (el, range) => {
      requestAnimationFrame(() => {
        const rects = range.getClientRects();
        const r = rects && rects.length ? rects[rects.length - 1] : el.getBoundingClientRect();
        if (r && (r.bottom > window.innerHeight - 8 || r.top < 8)) {
          el.scrollIntoView({ block: 'nearest', inline: 'nearest' });
        }
      });
    };
    const attempt = () => {
      const el = root.querySelector('[data-bid="' + bid + '"]');
      if (!el) {
        if (tries++ < 10) { setTimeout(attempt, 50); }
        else { mnNote('focus retry exhausted bid=' + bid); }
        return;
      }
      // 陷阱 2（S2）：先聚焦宿主、再在段落内以文本游走置
      // Range——段落自身非 contenteditable 时 el.focus()
      // 是空转（焦点不入、键盘不达）。
      hostOf(el).focus();
      // 落点换算走 rangePoint 单点（源码坐标、<br> 计 1、
      // 空行落元素边界）：旧文本游走不计 <br> 且无法表达
      // 空行位置，/code 落点 4 被映射进闭合围栏第 1 字后，
      // 首字即切碎围栏（fix_md_p0_fence_hr_20261207）。
      // offset=usize::MAX（源码末尾口径）由 rangePoint
      // 越界钳到末文本节点尾，同旧行为。
      const [pn, po] = rangePoint(el, offset);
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
      ensureVisible(el, range);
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
      if (node.type === 'quote') sp.classList.add('mn-atom-quote');
      else if (node.type === 'codeBlock') sp.classList.add('mn-atom-code');
      else if (node.type === 'callout') {
        const v = ['note', 'warning', 'tip', 'important', 'caution']
          .includes(node.calloutType) ? node.calloutType : 'note';
        sp.classList.add('mn-atom-callout', 'mn-atom-callout-' + v);
      }
      sp.dataset.mnAtomFace = node.type || 'base';
    });
  }
  decorateAtoms(root);
  const atomObserver = new MutationObserver(() => decorateAtoms(root));
  atomObserver.observe(root, { childList: true, subtree: true });
  bridgeDisposers.push(() => atomObserver.disconnect());
  // 原子点选/子编辑：单击整选原子（一格语义，退格整
  // 删、打字替换、方向键收拢均走原生选区）；双击开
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
  root.addEventListener('click', (e) => {
    const sp = e.target && e.target.closest ? e.target.closest('span.mn-atom') : null;
    if (!sp || !root.contains(sp)) return;
    // 已整选再点开子编辑（触屏无 dblclick 可达性，
    // 2026-12-12 混排矩阵定因）：首点整选、再点编辑，
    // 与 iOS 点按入口对齐；桌面双击同路（open 守卫防重开）。
    const cur = window.getSelection();
    if (cur && cur.rangeCount && String(cur) === sp.textContent
        && cur.getRangeAt(0).commonAncestorContainer.parentNode === sp.parentNode
        && cur.anchorNode && sp.parentNode.contains(cur.anchorNode)) {
      openAtomEditor(e);
      return;
    }
    const sel = window.getSelection();
    const r = document.createRange();
    r.selectNode(sp);
    sel.removeAllRanges();
    sel.addRange(r);
    mnNote('inline atom selected');
  });
  const openAtomEditor = (e) => {
    const sp = e.target && e.target.closest ? e.target.closest('span.mn-atom') : null;
    if (!sp || !root.contains(sp)) return;
    if (atomEditorEl && atomEditorEl.dataset.atomId
        && sp.getAttribute('data-mn-atom')
        && atomEditorEl.dataset.atomId === (JSON.parse(sp.getAttribute('data-mn-atom')) || {}).id) return;
    const host = sp.closest('[data-bid]');
    if (!host) return;
    let node = null;
    try { node = JSON.parse(sp.getAttribute('data-mn-atom')); } catch (err) { mnErr('atom-edit-parse', err); }
    if (!node || (node.type !== 'quote' && node.type !== 'callout' && node.type !== 'codeBlock')) return;
    e.preventDefault();
    closeAtomEditor();
    if (!node.id) {
      node.id = 'atom' + Math.random().toString(36).slice(2, 10);
      sp.setAttribute('data-mn-atom', JSON.stringify(node));
    }
    const labels = window.__mnAtomLabels || {};
    const isCode = node.type === 'codeBlock';
    const variants = ['note', 'tip', 'warning', 'important', 'caution'];
    let variant = variants.includes(node.calloutType) ? node.calloutType : 'note';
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
    const ta = document.createElement('textarea');
    ta.className = 'mn-atom-editor';
    ta.value = sp.textContent;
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
    // 几何封顶：宽取原子宽夹 [220,420] 再钳视口，
    // left 钳 [8, vw-宽-8]（旧口径无右界钳制、行中
    // 右部原子浮层右溢裁切）；top 先落原子下方，底
    // 溢翻上方、再钳 [8, vh-高-8]。
    const rect = sp.getBoundingClientRect();
    const vw = window.innerWidth;
    const vh = window.innerHeight;
    const width = Math.min(420, Math.max(220, rect.width), vw - 16);
    wrap.style.width = width + 'px';
    wrap.style.left = Math.min(Math.max(8, rect.left), Math.max(8, vw - width - 8)) + 'px';
    wrap.style.top = (rect.bottom + 6) + 'px';
    wrap.dataset.atomId = node.id || '';
    document.body.appendChild(wrap);
    atomEditorEl = wrap;
    const wrapH = wrap.getBoundingClientRect().height;
    if (rect.bottom + 6 + wrapH > vh - 8) {
      wrap.style.top = Math.max(8, Math.min(rect.top - wrapH - 6, vh - wrapH - 8)) + 'px';
    }
    ta.focus();
    ta.select();
    let done = false;
    const commit = (save, via) => {
      if (done) return;
      done = true;
      const text = ta.value;
      closeAtomEditor();
      if (save) {
        dioxus.send(JSON.stringify({
          op: 'atomEdit', id: host.dataset.bid, atomId: node.id, text,
          ...(node.type === 'callout' ? { calloutType: variant } : {}),
        }));
        mnNote('inline atom edit save via=' + via + ' type=' + node.type
          + (node.type === 'callout' ? ' variant=' + variant : ''));
      } else {
        mnNote('inline atom edit cancelled via=' + via);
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
      if (ke.key === 'Enter' && (!ke.shiftKey || isCode) && !ke.isComposing) {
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
      commit(true, 'blur');
    });
    mnNote('inline atom edit open type=' + node.type);
  };
  root.addEventListener('dblclick', openAtomEditor);
  window.__mnSetHtml = (bid, html, offset) => {
    resetComposing('slash-apply-set-html', bid);
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return;
    el.innerHTML = html;
    decorateAtoms(el);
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
    if (composing) { mnNote('inline paint skip composing bid=' + bid); return; }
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
            else if (c.tagName === 'MARK' && c.classList.contains('moment-highlight')) {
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
        ' dom=' + JSON.stringify(domText.slice(-16)));
      return;
    }
    const sig = (n) => [...n.querySelectorAll('span.mn-tag-text, mark.moment-highlight, span.mn-atom, strong, em, s, code, b, i')]
      .map((e) => e.tagName + ':' + e.textContent + ':' + (e.getAttribute('data-mn-atom') || '')).join('|');
    if (sig(tpl.content) === sig(el)) {
      mnNote('inline paint skip same bid=' + bid);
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
    mnNote('focus guard disarmed reason=' + (reason || 'cleanup') + ' bid=' + mnMdFocusGuard.bid);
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
  window.__mnFocusAtMount = (bid, offset, len) => {
    disarmMdFocusGuard('replace');
    const findTarget = () => {
      const el = root.querySelector('[data-bid="' + bid + '"]');
      return el && el.isContentEditable ? el : null;
    };
    const guard = { bid, observer: null, appliedEl: null };
    const apply = (el) => {
      guard.appliedEl = el;
      window.__mnFocus(bid, offset, len);
    };
    guard.observer = new MutationObserver(() => {
      if (mnMdFocusGuard !== guard) return;
      const el = findTarget();
      if (el && el !== guard.appliedEl) apply(el);
    });
    mnMdFocusGuard = guard;
    const now = findTarget();
    if (now) apply(now);
    guard.observer.observe(root, { childList: true, subtree: true });
  };
  // ---------- 块排序（iOS 桌面式长按拾起，新增能力） ----------
  // 原版 editor.js 有一套从未接线的拖拽实现（无元素被设
  // draggable、三个处理函数无引用、活体不可用）；这里以指
  // 针事件自建引擎，无拖柄：拾起的单元本体即浮块。触屏
  // 长按 480ms 拾起（文本块光标在本块内时不武装、选词
  // 接管）；桌面原子/组合块按下移动 ≥6px 拾起、文本块
  // 静止 hold 280ms 拾起（移动 >6px 视为选词、本次按下
  // 放弃）。拾起同帧震动反馈 + 玻璃抬升（.mn-lifted，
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

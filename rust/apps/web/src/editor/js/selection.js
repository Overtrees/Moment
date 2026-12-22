  // ═══ 跨段选区（原生 Selection 单轨）═══
  // 原版 .editor-body 是单个 contentEditable 宿主，浏览器原生
  // 选区可跨任意块（拖拽 / Shift+方向 / Ctrl+A / 编程 Range 均
  // 已活体实测）。S2 游程宿主化后宿主内原生选区同样可跨段：
  // 跨段编辑守卫（S3）直读原生端点（nativeSpan）驱动
  // replaceRange；选区的生成（鼠标拖拽 / Shift+方向 /
  // 触摸手柄）与呈现自 S4 起归浏览器原生——逐块 CE 宿主时
  // 代的桥内虚拟选区（端点表 + CSS Custom Highlight 涂装 +
  // 拖拽接管 / Shift 跨块步进）整段退役。原生口径的作用域
  // 以宿主为界（= 本游程，W 登记口径；与原生线 D-2 同构）。
  // Ctrl/Cmd+A 例外（fix_web_select_all_doc，用户
  // 2026-12-22 点名双列全选只覆盖左栏）：全选语义是全篇，
  // 栏界与游程界都是呈现/宿主切分、不得改变全选范围——
  // 桥接管全选、端点落首/末可编辑块（selectAllDoc），选区
  // 本体仍是原生 Range，复制/删除/覆打/粘贴全经既有
  // nativeSpan 守卫消费（跨宿主序列化 spanText 单点）。
  // D-3「全选限本游程」自此只约束拖选/Shift 扩展的原生
  // 生成面，不再约束全选命令。源码态块（mdsrc/codeBlock/
  // musicInput）不作全选端点（焦点在源码块内时全选归原生
  // 限本块）；其在选区内部时随端点定义入选——collectSync
  // 先行同步（mdsrc 带源码前缀），模型 replaceRange 感知
  // 全文，不再钳制跨越（旧 guardSpan 退役）。
  const isSrcBlock = (el) => !!el && (el.dataset.btype === 'mdsrc' || el.dataset.btype === 'codeBlock' || el.dataset.btype === 'musicInput');
  function blockText(el) {
    const r = document.createRange();
    r.selectNodeContents(el);
    return r.toString();
  }
  // 骨架 span 后的光标锚点（fix_heading_caret_jump）：落点
  // 恰在锁定骨架（标题/引用零宽标记）末尾时，端点不能停
  // 在 span 外的元素边界——其后无文本节点时 WebKit 无几何
  // 锚（range.getClientRects 为空、真机光标绘在行末），首
  // 字落入新建文本节点后光标才跳回行首。锚点恒落骨架后
  // 首个文本节点起点（正文在场即其首字前）；无文本节点
  // （空骨架）则建零宽空格锚节点——空文本节点同样无几何
  // （range.getClientRects 为空、真机光标不绘，用户
  // 2026-12-09 报三级标题插入无光标，WebKit 实测 rects
  // []；零宽空格锚 rect 高=行高，与 core 行内尾锚同机制）。
  // 零宽空格不入源码真值：mdTextUpto 偏移剥除、Rust 侧
  // normalize_md_src_text 落模型剥除，打字落其前、落点
  // 全程连续。
  // 元素后光标锚（fix_web_caret_cover_text 扩围同机制）：
  // 原子/标记面尾落点同骨架——停元素边界无几何锚，真机
  // Safari 按含原子面的行盒绘光标（约两倍行高、压续打
  // 首字，用户 2026-12-14 图）；锚恒落紧邻文本节点起点
  // （涂装尾锚 ZWSP/续打正文在场即用），紧邻是元素或无
  // 兄弟则建 ZWSP 锚——不越过相邻元素找文本（位置错位）。
  function caretAnchorAfterEl(elm) {
    let n = elm.nextSibling;
    while (n && n.nodeType === 3 && n.textContent === '') n = n.nextSibling;
    if (n && n.nodeType === 3) return [n, 0];
    const t = document.createTextNode('\u200b');
    elm.parentNode.insertBefore(t, elm.nextSibling);
    return [t, 0];
  }
  // 线 T 同根（插入后光标跳行首）与上同机制单源。
  function caretAnchorAfterSkel(span) { return caretAnchorAfterEl(span); }
  // 文本节点可见末尾的原始下标（尾随 ZWSP 锚之前）：
  // 可见偏移映射的规范落点恒在锚前——落锚后则空段落焦
  // 停锚后、打字把锚留在段首吃一次方向键（Home+→→ 只
  // 过一字），选区尾重建越锚把锚包进标记面（highlight
  // WRAPPED 实证，verify_live 3e24b7449e 五红定因）。
  function visEndOfTextNode(n) {
    let e = n.textContent.length;
    while (e > 0 && n.textContent[e - 1] === '\u200b') e--;
    return e;
  }
  // 元素前光标锚：紧邻文本节点可见末尾；紧邻元素/无兄弟
  // 建 ZWSP 锚落锚前（打字落锚前、原子前，偏移剥锚同口
  // 径）。旧口径落锚后 [t,1]：锚成可删字符，删空续打文
  // 后再退格先删隐形锚、光标坠元素边界绘行末（线 C，
  // 与 caretAnchorAfterEl 落锚前同口径整替）。
  function caretAnchorBeforeEl(elm) {
    let n = elm.previousSibling;
    while (n && n.nodeType === 3 && n.textContent === '') n = n.previousSibling;
    if (n && n.nodeType === 3) return [n, visEndOfTextNode(n)];
    const t = document.createTextNode('\u200b');
    elm.parentNode.insertBefore(t, elm);
    return [t, 0];
  }
  // 块内 UTF-16 偏移（口径同 caretInfo：文本长度 + <br> 计 1）
  // → Range 端点 [node, off]
  function rangePoint(el, off, forStart) {
    let rem = Math.max(0, off);
    let lastText = null;
    const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT);
    let n;
    while ((n = walker.nextNode())) {
      if (n.nodeType === 3) {
        lastText = n;
        // 行内原子内部不落光标（ce=false 一格语义）：
        // 偏移落原子文本内时钳到近侧元素边界——落
        // span 内打字会改原子文本且回收丢弃（data-
        // mn-atom 为真值），边界落点打字入相邻文本。
        const atom = n.parentElement && n.parentElement.closest
          ? n.parentElement.closest('span.mn-atom') : null;
        if (atom && atom.parentNode && rem <= n.textContent.length) {
          return rem * 2 <= n.textContent.length
            ? caretAnchorBeforeEl(atom) : caretAnchorAfterEl(atom);
        }
        // 零宽光标锚不入源码坐标（mdTextUpto 剥除口径）：
        // 本映射须同口径跳锚计数、落点换回原始下标——
        // 旧口径计锚，骨架段斜杠剥离区间错位一格只删锚、
        // '/' 与组字尾末字残留（首行混排矩阵 E/J/K/A 实证）。
        const visLen = n.textContent.replace(/\u200b/g, '').length;
        if (rem < visLen) {
          let raw = 0;
          let seen = 0;
          while (raw < n.textContent.length && seen < rem) {
            if (n.textContent[raw] !== '\u200b') seen++;
            raw++;
          }
          return [n, raw];
        }
        if (rem === visLen) {
          // 空文原子（divider/image/gallery）占一格但文本
          // 长 0：其前文本末尾偏移与原子后偏移同值，规范
          // 落点取原子后（插入后光标在原子后、续打不落
          // 原子前）——继续游走到原子元素分支落其后边界。
          let sib = n.nextSibling;
          while (sib && sib.nodeType === 3 && sib.textContent === '') sib = sib.nextSibling;
          if (sib && sib.nodeType === 1 && sib.classList
              && sib.classList.contains('mn-atom') && sib.textContent === '') {
            rem = 0;
            continue;
          }
          // 落点恰在骨架 span 文本末尾（标题/引用空骨架
          // 光标居标记后）：端点须落 span 外边界——落
          // span 内打字会继承骨架样式，标题/引用骨架
          // font-size:0 致正文不可见（2026-12-08 全项
          // 量测实证：DOM 有字、截图空白）。
          const p = n.parentElement;
          if (p && p.classList && p.classList.contains('md-skel')
              && p.parentNode) {
            return caretAnchorAfterSkel(p);
          }
          // 行内标记元素尾偏移落元素外边界（混排矩阵样式
          // 丢根治）：偏移恰在 mark/code/strong/em/s 等面
          // 尾时，落面内会让续插的 B 嵌套进 A 面、涂装派
          // 生不成形。逐层上行到仍是标记且为父末子的面，
          // 落其后边界；面后无兄弟亦落父边界（续打不吸入）。
          if (p && /^(MARK|CODE|STRONG|EM|S|B|I|U|A)$/.test(p.tagName)
              && n === p.lastChild) {
            let outer = p;
            while (outer.parentElement && outer.parentElement !== el
                && /^(MARK|CODE|STRONG|EM|S|B|I|U|A)$/.test(outer.parentElement.tagName)
                && outer === outer.parentElement.lastChild) {
              outer = outer.parentElement;
            }
            if (forStart) {
              // 选区起点亲和入后文：落前一标记外边界会把
              // 零宽锚与后一标记面整段包进选区，打字替换
              // 时后一面被删、字被前一面吸入（混排矩阵
              // 样式丢B 实证）。起点改落偏移处首个可见
              // 文本节点（跳零宽锚节点）。
              const w2 = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
              let m;
              let past = false;
              while ((m = w2.nextNode())) {
                if (m === n) { past = true; continue; }
                if (!past) continue;
                const vis = m.textContent.replace(/\u200b/g, '');
                if (vis.length > 0) {
                  let raw = 0;
                  while (raw < m.textContent.length && m.textContent[raw] === '\u200b') raw++;
                  return [m, raw];
                }
              }
            }
            if (outer.parentNode) return caretAnchorAfterEl(outer);
          }
          return [n, visEndOfTextNode(n)];
        }
        rem -= visLen;
      } else if (n.classList && n.classList.contains('mn-atom')
          && n.textContent === '' && n.parentNode) {
        // 空文原子占一格：偏移 0（规范落原子后）/1 均锚
        // 原子后文本；更后偏移扣一格继续游走。
        if (rem <= 1) return caretAnchorAfterEl(n);
        rem -= 1;
      } else if (n.tagName === 'BR') {
        // BR 两侧同为元素边界无几何锚（扩大审计同族）。
        if (rem === 0) return caretAnchorBeforeEl(n);
        rem -= 1;
        if (rem === 0) return caretAnchorAfterEl(n);
      }
    }
    if (lastText) {
      const atom = lastText.parentElement && lastText.parentElement.closest
        ? lastText.parentElement.closest('span.mn-atom') : null;
      if (atom && atom.parentNode) return caretAnchorAfterEl(atom);
      return [lastText, visEndOfTextNode(lastText)];
    }
    // 空段无文本节点：元素边界 [el,0] 无几何锚（日志
    // focus boundary off=0 实证），建零宽锚落其首。
    const t = document.createTextNode('\u200b');
    el.appendChild(t);
    return [t, 0];
  }
  function posFromNode(el, node, off) {
    // 与 rangePoint 互逆的源码坐标（<br> 计 1）：旧口径
    // Range.toString() 不计 <br>，跨段选区端点回 Rust
    // 后与 plain_text 坐标分叉（fix_md_p0_fence_hr）。
    try { return mdTextUpto(el, node, off).length; } catch (_) { return 0; }
  }
  function nodeBlockEl(node) {
    if (!node) return null;
    const el = node.nodeType === 1 ? node : node.parentElement;
    return el && el.closest ? el.closest('[data-bid]') : null;
  }
  // 原生选区的锚/焦两端（bid + UTF-16 偏移）
  function nativeEnds() {
    const sel = window.getSelection();
    if (!sel.rangeCount) return null;
    const aEl = nodeBlockEl(sel.anchorNode);
    const fEl = nodeBlockEl(sel.focusNode);
    if (!aEl || !fEl) return null;
    return {
      a: { bid: aEl.dataset.bid, off: posFromNode(aEl, sel.anchorNode, sel.anchorOffset) },
      f: { bid: fEl.dataset.bid, off: posFromNode(fEl, sel.focusNode, sel.focusOffset) },
      collapsed: sel.isCollapsed,
    };
  }
  function placeNativeAt(pos) {
    const el = root.querySelector('[data-bid="' + pos.bid + '"]');
    if (!el) return;
    focusHost(el);
    const p = rangePoint(el, pos.off);
    const r = document.createRange();
    r.setStart(p[0], p[1]);
    r.collapse(true);
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
  }
  // 选区锚规范化单点（线 C，2026-12-15 真机 Safari 复现：
  // 行首引用原子后打字光标盖字、删空续打文后光标跳行末
  // 右缘）。线 T/V/Y 只治程序落点（rangePoint 恒文本锚），
  // 浏览器原生生成的折叠选区不在其内：点按原子后空白
  // Safari/WebKit 落 [ZWSP 锚,1]（锚后），续打文落锚后、
  // 光标亲和贴原子面绘盖字；删空后再退格删掉隐形 ZWSP
  // 本体，锚坠 [段落 DIV,1] 元素边界无几何锚，Safari
  // 按行盒绘行末（桌面 WebKit 实测 del-5 anchorType=1
  // nRects=0 复刻）。原生删除/方向键/caretRangeFromPoint
  // 同可产元素边界或原子内锚。规范化三形态恒回文本锚：
  // ①元素边界→posFromNode+rangePoint 同坐标重落；②原子/
  // 骨架面内文本锚→同坐标 rangePoint 钳近侧面外；③光标
  // 恰在 ZWSP 锚后→移锚前（锚不可删、续打恒落锚前与
  // 程序落点同形）。非折叠选区（整选原子）/源码态块/组
  // 字中不干预；决策经 mnNote 记 Diag（形态+坐标+矩形）。
  let caretNormBusy = false;
  function normalizeCaretAnchor(why, force) {
    if (caretNormBusy || (composing && !force)) return false;
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !sel.isCollapsed || !sel.anchorNode) return false;
    const an = sel.anchorNode;
    if (!root.contains(an)) return false;
    let el = nodeBlockEl(an);
    if (!el && an.nodeType === 1 && an.classList && an.classList.contains('run-host')) {
      const kid = an.childNodes[Math.min(sel.anchorOffset, an.childNodes.length - 1)];
      el = kid ? nodeBlockEl(kid) : null;
    }
    if (!el || !el.isContentEditable || isSrcBlock(el)) return false;
    const host = hostOf(el);
    if (!host || document.activeElement !== host) return false;
    let pn = null, po = 0, form = null;
    if (an.nodeType === 1) {
      form = 'boundary';
      const off = posFromNode(el, an, sel.anchorOffset);
      [pn, po] = rangePoint(el, off);
    } else if (an.nodeType === 3) {
      const face = an.parentElement && an.parentElement.closest
        ? an.parentElement.closest('span.mn-atom, .md-skel') : null;
      if (face && el.contains(face)) {
        form = 'in-face';
        const off = posFromNode(el, an, sel.anchorOffset);
        [pn, po] = rangePoint(el, off);
      } else if (sel.anchorOffset > 0 && an.textContent[sel.anchorOffset - 1] === '\u200b') {
        form = 'after-zwsp';
        po = sel.anchorOffset;
        while (po > 0 && an.textContent[po - 1] === '\u200b') po--;
        pn = an;
      } else if (an.textContent === '') {
        form = 'empty-text';
        const off = posFromNode(el, an, 0);
        [pn, po] = rangePoint(el, off);
      }
    }
    if (!form || (pn === an && po === sel.anchorOffset)) return false;
    const fromOff = sel.anchorOffset;
    caretNormBusy = true;
    try {
      const r = document.createRange();
      r.setStart(pn, po);
      r.collapse(true);
      sel.removeAllRanges();
      sel.addRange(r);
      const rects = r.getClientRects();
      const b = rects && rects.length ? rects[0] : null;
      mnNote('caret anchor normalize why=' + why + ' form=' + form
        + ' bid=' + el.dataset.bid + ' from=' + an.nodeName + '@' + fromOff
        + ' rect=' + (b ? Math.round(b.left) + ',' + Math.round(b.top)
          + ' h=' + Math.round(b.height) : 'none'));
    } finally { caretNormBusy = false; }
    return true;
  }
  // 输入前规范化（捕获相先于各 beforeinput 守卫）：点按
  // 落锚后/边界后首字输入前先回文本锚，续打不落锚后、
  // 删除不先删隐形锚。组字中 beforeinput 是 IME 自有，
  // 不干预（组字起点由 compositionstart 钩规范化）。
  // 事件 isComposing 在部分 Safari 组字更新拍可为 false，
  // inputType 带 Composition 的一律按组字自有放行——误
  // 规范化会动 marked text 选区（九宫格组词光标压字
  // 排查同族守卫，fix_web_ime_composition_caret）。
  root.addEventListener('beforeinput', (e) => {
    if (!e.isComposing && !/Composition/.test(e.inputType || '')) {
      normalizeCaretAnchor('beforeinput:' + e.inputType);
    }
  }, true);
  // 组字锚摘除（fix_web_ime_composition_caret，用户真机
  // 2026-12-15 九宫格拼音组词预览：混排引用原子后长拼
  // 音折行，蓝光标压第二行末字字形中间、差一字）。桌面
  // Chromium CDP 真组字与 WebKit 合成组字同景均不复现
  // （光标恒贴末字右缘），差异面只剩 iOS Safari IME：
  // marked text 与尾随 ZWSP 锚同居一文本节点时，Safari
  // 组字选区/光标亲和把 ZWSP 计入组字尾、光标绘在末字
  // 之前。机制整替：组字开始即摘除光标正后方的 ZWSP 锚
  // （marked 节点不带尾锚、与普通文本组字同形），组字
  // 结束节点仍空（取消组字）才恢复锚保几何落点；已上
  // 屏文本自身即锚、不恢复。摘除只动锚字符本身、光标
  // 偏移不变；决策记 Diag 供真机日志判读。
  let compAnchorNode = null;
  let compAnchorParent = null;
  // node 形态锚节点的父/后兄弟：取消组字时 WebKit 会
  // 把删空的锚节点一并摘出 DOM（标题骨架取消实证），
  // 恢复须按原位重建，不能只认活节点。
  let compAnchorHost = null;
  let compAnchorNext = null;
  function detachCompAnchor() {
    compAnchorNode = null;
    compAnchorParent = null;
    compAnchorHost = null;
    compAnchorNext = null;
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !sel.isCollapsed || !sel.anchorNode) return;
    const an = sel.anchorNode;
    if (an.nodeType !== 3 || !root.contains(an)) return;
    if (an.textContent[sel.anchorOffset] !== '\u200b') return;
    const el = nodeBlockEl(an);
    const off = sel.anchorOffset;
    // deleteData 而非 data 整赋：整赋会把节点内选区复位
    // 到 0（双引擎探针实证，文本尾锚组字落段首）。
    an.deleteData(off, 1);
    // br 占位只许真空段：锚节点是块的唯一直接子节点。
    // 标题骨架形态块内只有一个 .md-heading-line 包裹
    // span（内含 md-skel + 独立 ZWSP 锚节点），旧判据
    // 只看块子节点数=1 把它误判空段：锚换 br 后选区
    // 复位到包裹 span 起点（骨架之前），marked text 落
    // 段首、首段上屏丢失（bc-ime-confirm 回归实证）。
    // 嵌套形态摘后留空文本节点、光标原地不动，与原子
    // 后锚同形，IME 附着该节点组字。
    const brForm = an.data === '' && el && an.parentNode === el
      && el.childNodes.length === 1;
    if (brForm) {
      // 空段唯一内容摘后只剩空文本节点：Chromium IME 在
      // 其上/空块上组字丢选区（探针实证），换 br 占位让
      // IME 附着（marked 落 br 前），结束恢复重建锚节点。
      compAnchorParent = an.parentNode;
      an.replaceWith(document.createElement('br'));
      const r = document.createRange();
      r.setStart(compAnchorParent, 0);
      r.collapse(true);
      sel.removeAllRanges();
      sel.addRange(r);
    } else {
      compAnchorNode = an;
      compAnchorHost = an.parentNode;
      compAnchorNext = an.nextSibling;
    }
    mnNote('ime caret anchor detach bid=' + (el ? el.dataset.bid : '-')
      + ' off=' + off + ' nodeLen=' + an.data.length
      + ' form=' + (brForm ? 'br' : 'node'));
  }
  function restoreCompAnchor(e) {
    const an = compAnchorNode;
    const parent = compAnchorParent;
    const host = compAnchorHost;
    const next = compAnchorNext;
    compAnchorNode = null;
    compAnchorParent = null;
    compAnchorHost = null;
    compAnchorNext = null;
    const sel = window.getSelection();
    if (parent && root.contains(parent)) {
      // br 占位恒摘（上屏后残留会入同步 HTML 成尾换行）。
      parent.querySelectorAll(':scope > br').forEach((b) => b.remove());
      if (parent.textContent.replace(/\u200b/g, '') !== '') {
        mnNote('ime caret anchor restore skip committed src=editor-js-bridge');
        return;
      }
      const t = document.createTextNode('\u200b');
      parent.insertBefore(t, parent.firstChild);
      if (sel && sel.anchorNode && parent.contains(sel.anchorNode)) {
        const r = document.createRange();
        r.setStart(t, 0);
        r.collapse(true);
        sel.removeAllRanges();
        sel.addRange(r);
      }
      mnNote('ime caret anchor restore empty');
      return;
    }
    if (!an) return;
    // 上屏/取消以 compositionend data 为准：非空 = 已上
    // 屏（落点文本自身即锚），不在空节点/原位再塞 ZWSP
    // 分隔正文；空 = 取消，恢复锚保几何落点。
    if (e && e.data) {
      mnNote('ime caret anchor restore skip committed dataLen=' + e.data.length + ' src=editor-js-bridge');
      return;
    }
    if (root.contains(an)) {
      if (an.data !== '') {
        mnNote('ime caret anchor restore skip committed len=' + an.data.length + ' src=editor-js-bridge');
        return;
      }
      an.insertData(0, '\u200b');
      if (sel && sel.anchorNode === an) {
        const r = document.createRange();
        r.setStart(an, 0);
        r.collapse(true);
        sel.removeAllRanges();
        sel.addRange(r);
      }
      mnNote('ime caret anchor restore empty');
      return;
    }
    // 锚节点已被引擎摘出（取消删空）：按摘除时记录的
    // 父/后兄弟原位重建 ZWSP 锚，光标在该父内才回锚前
    // （失焦提交路径光标已去他处，不抢）。
    if (!host || !root.contains(host)) return;
    const t = document.createTextNode('\u200b');
    host.insertBefore(t, next && next.parentNode === host ? next : null);
    if (sel && sel.anchorNode && host.contains(sel.anchorNode)) {
      const r = document.createRange();
      r.setStart(t, 0);
      r.collapse(true);
      sel.removeAllRanges();
      sel.addRange(r);
    }
    mnNote('ime caret anchor restore empty detached');
  }
  // 端点排序（文档序 = editableBlocks 阅读序）：原生跨段
  // 选区（nativeSpan）的唯一排序点，不另立第二套。
  function orderPair(a, f) {
    const blocks = editableBlocks();
    const ai = blocks.findIndex((b) => b.dataset.bid === a.bid);
    const fi = blocks.findIndex((b) => b.dataset.bid === f.bid);
    if (ai < 0 || fi < 0) return null;
    if (ai < fi || (ai === fi && a.off <= f.off)) return [a, f];
    return [f, a];
  }
  // 原生跨段选区（S3 守卫的驱动源，选区读面单点）：原生
  // Selection 两端落在不同段落时给出 {a, f, ord}——a/f 为
  // 选区原锚/焦，ord 为文档序端点（orderPair）。端点映射
  // 走 nativeEnds（nodeBlockEl → data-bid + posFromNode 的
  // UTF-16 偏移），与 S2 的 hostOf/段落口径同源、不新造
  // 映射。选区范围由端点定义、内部块（含源码态块）随之
  // 入选，不钳制（fix_web_select_all_doc：旧 guardSpan
  // 跨源码块钳制使全选复制/删除在源码块处截断，与全选
  // 全篇语义冲突，整段退役；拖选/Shift 生成面仍受宿主界
  // 约束、产不出跨源码块选区）。返回 null 的情形（放行
  // 原生块内/宿主自有行为）：无选区、折叠、同段、端点不
  // 在正文或不在可编辑块列、锚点落源码态块（源码块自有
  // 原生编辑、守卫不接管）。
  function nativeSpan() {
    const ends = nativeEnds();
    if (!ends || ends.collapsed || ends.a.bid === ends.f.bid) return null;
    const aEl = root.querySelector('[data-bid="' + ends.a.bid + '"]');
    const fEl = root.querySelector('[data-bid="' + ends.f.bid + '"]');
    if (!aEl || !fEl || isSrcBlock(aEl)) return null;
    const ord = orderPair(ends.a, ends.f);
    if (!ord) return null;
    return { a: ends.a, f: ends.f, ord };
  }
  // 全选全篇（fix_web_select_all_doc）：Ctrl/Cmd+A 接管单
  // 点。端点 = 首/末非源码态可编辑块（editableBlocks 文档
  // 序 = 左栏后右栏，双列与单列同口径、与栏界/游程界无
  // 关）；焦点在源码态块（mdsrc/codeBlock/musicInput）或
  // 无可编辑块时返回 false 放行原生（源码块全选限本块）。
  // 选区本体是原生 Range 跨宿主架设，呈现归浏览器，消费
  // 全经 nativeSpan 守卫（复制 spanText 跨栏完整、删除/
  // 覆打/粘贴 replaceRange 原子存活 K5 契约）。首/末块外
  // 侧的双态预览块（.md-hit，非可编辑）不作端点、不入选
  // 区，登记残留（见 v1.4 账）；内部预览块经 spanPartsEx
  // 并入复制。决策记 Diag（端点 + 块数 + src）。
  function selectAllDoc(el) {
    if (!el || isSrcBlock(el)) return false;
    const blocks = editableBlocks().filter((b) => !isSrcBlock(b));
    if (!blocks.length) return false;
    const first = blocks[0];
    const last = blocks[blocks.length - 1];
    const sp = rangePoint(first, 0, true);
    const ep = rangePoint(last, Number.MAX_SAFE_INTEGER);
    const r = document.createRange();
    r.setStart(sp[0], sp[1]);
    r.setEnd(ep[0], ep[1]);
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
    mdNote('sel select-all doc a=' + first.dataset.bid
      + ' f=' + last.dataset.bid + ' blocks=' + blocks.length
      + ' src=editor-selection');
    return true;
  }
  // 已排序端点间的逐段文本（spanText 用）；crossedHit =
  // 端点间并入了双态预览块渲染文（dragstart 覆写判据）。
  function spanPartsEx(ord) {
    const s = ord[0];
    const en = ord[1];
    const blocks = editableBlocks();
    const si = blocks.findIndex((b) => b.dataset.bid === s.bid);
    const ei = blocks.findIndex((b) => b.dataset.bid === en.bid);
    if (si < 0 || ei < 0) return { parts: [], crossedHit: false };
    const parts = [];
    let crossedHit = false;
    for (let i = si; i <= ei; i++) {
      const t = blockText(blocks[i]);
      const from = i === si ? s.off : 0;
      const to = i === ei ? en.off : t.length;
      parts.push(t.slice(from, to));
      // W1 跨态选区：双态预览块（.md-hit，非 contenteditable）
      // 不在 editableBlocks 列，旧实现跨预览块复制静默丢其
      // 渲染文。端点间 DOM 序的预览块按序并入（渲染文口径，
      // 与选文呈现一致）；删除面模型层同含预览块，复制与
      // 删除自此对称、不再静默丢数据。
      if (i < ei) {
        const cur = blocks[i];
        const nxt = blocks[i + 1];
        root.querySelectorAll('.md-hit').forEach((hit) => {
          const afterCur = cur.compareDocumentPosition(hit) & Node.DOCUMENT_POSITION_FOLLOWING;
          const beforeNxt = hit.compareDocumentPosition(nxt) & Node.DOCUMENT_POSITION_FOLLOWING;
          if (afterCur && beforeNxt) { crossedHit = true; parts.push((hit.innerText || '').trim()); }
        });
      }
    }
    return { parts, crossedHit };
  }
  function spanParts(ord) {
    return spanPartsEx(ord).parts;
  }
  // 跨预览块选区的拖放序列化（fix_selection_serialization）：
  // 原生 Selection.toString() 跨 contenteditable 宿主剪掉
  // 预览块（且只剩锚宿主段），产品内无消费方——复制/剪切
  // 两路（keydown + cut/copy 事件）全经 spanText 全量；唯
  // 已成形选区的原生文本拖放由浏览器填充 dataTransfer，
  // 是该剪损唯一的用户可达面。跨预览块时以 spanParts 同
  // 口径覆写 plain + html（逐段 div、转义后段内换行转
  // <br>）；未跨预览块返回 null 放行原生数据（富文本
  // html 保真不降级）。
  function spanDragData(ord) {
    const ex = spanPartsEx(ord);
    if (!ex.crossedHit) return null;
    const esc = (t) => t.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
    return {
      text: ex.parts.join('\n'),
      html: ex.parts.map((p) => '<div>' + (esc(p).replace(/\n/g, '<br>') || '<br>') + '</div>').join(''),
    };
  }
  // 原生跨段选区的文本：段间单 '\n'——原生线 D-1 裁定的段
  // 间真值（与浏览器对原生跨段选区的纯文本序列化同口
  // 径）。虚拟选区时代的 '\n\n' 拼接已随 S4 退役消失，全
  // 仓复制口径单点于此。
  function spanText(ord) {
    return spanParts(ord).join('\n');
  }
  function copySpan(span) {
    const t = spanText(span.ord);
    // 含原子跨段复制（I5）：ClipboardItem 双通道
    // （web 自定义 MIME + html 载体 + plain），不
    // 支持的引擎逐级回落 html/plain、纯文本。
    const payload = clipPayloadFromSelection();
    if (payload && navigator.clipboard && navigator.clipboard.write
      && typeof ClipboardItem !== 'undefined') {
      const json = JSON.stringify(payload);
      const items = {
        'text/plain': new Blob([payload.plain], { type: 'text/plain' }),
        'text/html': new Blob([clipHtmlCarrier(payload)], { type: 'text/html' }),
      };
      items['web ' + CLIP_MIME] = new Blob([json], { type: CLIP_MIME });
      navigator.clipboard.write([new ClipboardItem(items)])
        .then(() => mnNote('clip copy structured atoms=' + payload.atoms
          + ' plainLen=' + payload.plain.length + ' via=clipboard-item'))
        .catch(() => {
          delete items['web ' + CLIP_MIME];
          navigator.clipboard.write([new ClipboardItem(items)])
            .catch((e) => mnErr('clipboard', e));
        });
      return;
    }
    if (t && navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(t).catch((e) => mnErr('clipboard', e));
    }
  }
  // replaceRange 发送单点（K5 契约不变）：端点 + 插入文本
  // + 回车标记 + 全文标记 + 先行全量同步。原生跨段选区驱
  // 动源的唯一发送点，op 字段逐字同形。
  function sendReplaceOrd(ord, text, enter, fromStart, toEnd, payload) {
    dioxus.send(JSON.stringify({
      op: 'replaceRange', aBid: ord[0].bid, aOff: ord[0].off, fBid: ord[1].bid, fOff: ord[1].off,
      text: text || '', enter: !!enter, fromStart: !!fromStart, toEnd: !!toEnd, sync: collectSync(),
      payload: payload || undefined,
    }));
  }
  // 原生跨段选区的 replaceRange 发送：端点已由 nativeSpan
  // 给全，fromStart/toEnd 恒假——端点外侧块存活判定
  // （outside_survives）未顶到该侧恒保留，与端点全指定时
  // 的可达状态逐字同果（model.rs 契约注）。决策记行走
  // mnNote（红线 9）：动作 + ord 端点 + 插入长度。
  function sendReplaceSpan(span, text, why, enter, payload) {
    const ord = span.ord;
    mnNote('sel native-span edit ' + why + ' a=' + ord[0].bid + '@' + ord[0].off
      + ' f=' + ord[1].bid + '@' + ord[1].off + ' len=' + (text ? text.length : 0));
    sendReplaceOrd(ord, text, enter, false, false, payload);
  }
  // ═══ 跨段编辑守卫（S3：原生选点驱动）═══
  // 原生跨段选区在场时的编辑动作拦截：删除 / 回车 / 单字
  // 键覆打 / 剪切 / 复制 / 粘贴（paste 监听内）/ 虚拟键盘
  // 与系统编辑菜单的 beforeinput 与 cut/copy 事件——全部
  // 直读 nativeSpan 端点经 sendReplaceSpan 落 replaceRange。
  // 拦截面与退役前的虚拟选区分支逐项对齐（见 S3 报
  // 告等价账）；未拦截的键（纯方向键收拢、Shift+方向扩
  // 展、Esc 等）放行原生/既有分支——选区本体是浏览器自
  // 有选区，收拢与扩展由浏览器原生完成，与原版单宿主行
  // 为同形。
  // keydown 入口：仅编辑性按键才读选区（方向/修饰/功能键
  // 零读、零副作用）。返回 true = 已处理。
  function nativeEditSpan(e) {
    const k = e.key;
    const mod = e.ctrlKey || e.metaKey;
    const actionable = k === 'Backspace' || k === 'Delete' || k === 'Enter'
      || (mod && (k === 'c' || k === 'C' || k === 'x' || k === 'X'))
      || (k.length === 1 && !mod && !e.altKey);
    if (!actionable) return false;
    const span = nativeSpan();
    if (!span) return false;
    if (mod) {
      e.preventDefault();
      copySpan(span);
      if (k === 'x' || k === 'X') sendReplaceSpan(span, '', 'cut');
      return true;
    }
    if (k === 'Backspace' || k === 'Delete') { e.preventDefault(); sendReplaceSpan(span, '', 'del'); return true; }
    if (k === 'Enter') { e.preventDefault(); sendReplaceSpan(span, '', 'enter', true); return true; }
    e.preventDefault();
    sendReplaceSpan(span, k, 'type');
    return true;
  }
  // beforeinput 入口（虚拟键盘 / 系统编辑菜单 / IME 直送
  // 的编辑动作不经可识别 keydown——iOS 虚拟键盘字母键的
  // keydown 恒为 Unidentified、触摸选区后的覆打走本路）：
  // 与 keydown 同拦截面。keydown 已取消的按键不会再产生
  // beforeinput，两路不双发。insertFromPaste 不在此处理
  // （paste 事件先行、由 paste 监听的守卫臂拦截）。
  function nativeSpanBeforeInput(e) {
    const t = e.inputType;
    const isDel = t === 'deleteContentBackward' || t === 'deleteContentForward' || t === 'deleteByCut';
    const isEnter = t === 'insertParagraph' || t === 'insertLineBreak';
    const isText = (t === 'insertText' || t === 'insertReplacementText') && typeof e.data === 'string' && e.data.length > 0;
    if (!isDel && !isEnter && !isText) return false;
    const span = nativeSpan();
    if (!span) return false;
    e.preventDefault();
    if (isDel) sendReplaceSpan(span, '', 'del-bi');
    else if (isEnter) sendReplaceSpan(span, '', 'enter-bi', true);
    else sendReplaceSpan(span, e.data, 'type-bi');
    return true;
  }
  // 鼠标拖拽 / Shift+点按扩展自 S4 起归浏览器原生（宿主内
  // 跨段原生拖选；旧桥内指针接管整段退役）——本节不再注册
  // 任何 pointer 选区监听，点按落焦与长按拾起各有专属监听
  // 在下文（画布落焦节 / 按压状态机节），互不相干。
  // 组合输入开始前先收拢选区（删除会与 IME 抢占同一块 DOM）
  root.addEventListener('compositionstart', () => {
    // 组字起点锚规范化（线 C）：marked text 落地前把锚后/
    // 边界锚回文本锚，组字不落 ZWSP 锚后贴原子面。core
    // 组字标志监听先行已置 composing，此处 force 放行本
    // 拍（选区仍是组字前形态、移动安全）。
    normalizeCaretAnchor('compositionstart', true);
    // 原生跨段选区（S3）：组字前收拢到焦端（焦点段 = 组
    // 字落点），防 IME 在跨段选区上直改 DOM 与模型分叉。
    const cspan = nativeSpan();
    if (cspan) {
      mnNote('sel native-span compose-collapse f=' + cspan.f.bid + '@' + cspan.f.off);
      placeNativeAt(cspan.f);
    }
    // 锚摘除在规范化/收拢后：光标已回锚前，摘正后方
    // ZWSP，marked text 落无尾锚节点（detachCompAnchor）。
    detachCompAnchor();
  });
  // 组字结束恢复空锚（取消组字保几何落点）；组字更新拍
  // 若光标后仍现 ZWSP（摘除漏网/IME 自带）记 Diag 决策
  // 行，真机日志可判读锚是否计入组字尾。
  root.addEventListener('compositionend', (e) => restoreCompAnchor(e));
  root.addEventListener('compositionupdate', (e) => {
    const sel = window.getSelection();
    if (!sel || !sel.anchorNode || sel.anchorNode.nodeType !== 3) return;
    const an = sel.anchorNode;
    if (an.textContent[sel.anchorOffset] === '\u200b'
        || an.textContent[sel.focusOffset] === '\u200b') {
      mnNote('ime caret zwsp-after-caret dataLen=' + (e.data ? e.data.length : 0)
        + ' aOff=' + sel.anchorOffset + ' fOff=' + sel.focusOffset
        + ' nodeLen=' + an.textContent.length);
    }
  });

  // 光标段跟踪器（S2 陷阱 3）：游程宿主下 focusin 只到宿
  // 主、不再逐段触发——活动段改由此跟踪：原生选区锚点段
  // 变化即发 focusBlock（与旧 focusin 同语义：活动段 =
  // 光标所在段），lastFocusBid / focusUnit（拾起的「光标
  // 在本块」守卫）同拍更新。焦点不在正文宿主内（标题坞 /
  // 点原子块后焦点落 body 等）不跟踪。
  // 本监听不兼跨段转换：跨段选区的守卫在编辑动作点直读
  // 原生端点（nativeEditSpan / nativeSpanBeforeInput /
  // paste 守卫臂），选区保持原生形态存续——本监听对跨段
  // 选区只做锚点段跟踪（活动段 = 选区锚点段，编辑落点
  // 所在段），不改选区本体。
  let caretBid = null;
  onGlobal(document, 'selectionchange', () => {
    if (composing) return;
    // 锚规范化（线 C）：点按/原生删除/方向键产出的边界/
    // 锚后折叠选区即时回文本锚，不等首字输入才纠。
    normalizeCaretAnchor('selectionchange');
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !sel.anchorNode || !root.contains(sel.anchorNode)) return;
    const aEl = nodeBlockEl(sel.anchorNode);
    if (!aEl) return;
    const host = hostOf(aEl);
    if (!host || document.activeElement !== host) return;
    const bid = aEl.dataset.bid;
    if (bid !== caretBid) {
      caretBid = bid;
      lastFocusBid = bid;
      focusUnit = unitOf(aEl);
      dioxus.send(JSON.stringify({ op: 'focusBlock', id: bid, collapsed: sel.isCollapsed }));
    }
  });

  // 斜杠面板行保焦（fix_md_enter_blur_commit_20261207）：
  // pointerdown preventDefault 压掉焦点转移，套用全程
  // 焦点留在原编辑块（mdsrc）、iOS 键盘不收——旧口径
  // 点选先 blur、套用后异步 __mnFocus 不在手势链内，
  // iOS 不拉键盘且组字标志卡死。同拍强制复位组字标志。
  // 链接表单 input 不在 .slash-row 内、不受影响。
  // 激活单点在 pointerup（fix_web_e2e_banner_slash_
  // click）：pointerdown 已 preventDefault，兼容 click
  // 是否派发随引擎而异（生产域端到端实报点「待办」只
  // 高亮不插入、回车才插入；本地 Chromium/WebKit 合成
  // 点按 click 均到达未复现）——菜单激活不押在 click
  // 上：同行按下抬起、位移 ≤10px、时长 ≤600ms 即在
  // pointerup 合成 click 套用（Dioxus onclick 入口不
  // 变），紧随的原生 click 同行同窗去重防二次套用；
  // 面板内拖滚（位移超限/pointercancel）不激活，键盘
  // Enter 路不变，程序化 click（探针）直达不变。
  let slashPress = null;
  let slashApplied = null;
  root.addEventListener('pointerdown', (e) => {
    const row = e.target && e.target.closest ? e.target.closest('.slash-row') : null;
    if (!row || !document.getElementById('slash-panel')) { slashPress = null; return; }
    e.preventDefault();
    resetComposing('slash-row-pointerdown', slashFollowBid);
    slashPress = { row, x: e.clientX, y: e.clientY, t: Date.now(), id: e.pointerId };
  }, true);
  root.addEventListener('pointerup', (e) => {
    const p = slashPress;
    slashPress = null;
    if (!p || e.pointerId !== p.id) return;
    const row = e.target && e.target.closest ? e.target.closest('.slash-row') : null;
    if (row !== p.row || !document.getElementById('slash-panel')) return;
    const dx = e.clientX - p.x, dy = e.clientY - p.y;
    if (dx * dx + dy * dy > 100 || Date.now() - p.t > 600) return;
    slashApplied = { row, t: Date.now() };
    mnNote('slash row pointerup apply act=' + (row.dataset.act || ''));
    row.click();
  }, true);
  root.addEventListener('pointercancel', () => { slashPress = null; }, true);
  root.addEventListener('click', (e) => {
    // pointerup 已套用的同行原生 click 去重：合成 click
    // （isTrusted=false）放行、原生 click（isTrusted）在
    // 套用后 500ms 内同行到达即吞，防二次套用。
    if (!e.isTrusted || !slashApplied) return;
    const row = e.target && e.target.closest ? e.target.closest('.slash-row') : null;
    if (row === slashApplied.row && Date.now() - slashApplied.t <= 500) {
      slashApplied = null;
      e.stopPropagation();
      e.preventDefault();
    }
  }, true);

  // 斜杠行悬停同步选中（D-7，原版 onPointerEnter/onMouseEnter
  // 即 setSlashSelectedIndex）：悬停行即 sel，Enter 分支读
  // .slash-row.sel 应用的随之是悬停项；已是 sel 的行不重复
  // 置位（避免在行内子节点间穿行时反复 scrollIntoView）。
  root.addEventListener('pointerover', (e) => {
    const row = e.target && e.target.closest ? e.target.closest('.slash-row') : null;
    if (!row || row.classList.contains('sel')) return;
    const panel = document.getElementById('slash-panel');
    if (!panel || !panel.contains(row)) return;
    const items = Array.from(panel.querySelectorAll('.slash-row'));
    const i = items.indexOf(row);
    if (i >= 0) setSel(panel, i);
  });


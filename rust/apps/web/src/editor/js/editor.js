
  const root = document.getElementById('editor-root');
  if (!root || root.__mnBound) return null;
  root.__mnBound = true;

  // 桥错误统一回传口（批 10 P-D8）：桥内被捕获但不应静默
  // 的异常一律经此口发 mn-bridge-err 事件，Rust 侧 diag
  // 全局监听记 ERR 行——此前桥内 catch 全部静默吞掉，剪贴
  // 板失败、清理器异常这类问题在 Diag 里毫无踪迹。未捕获
  // 异常由 window.onerror 全局钩兜底，不走本口。本口自身
  // 绝不抛（回传失败静默）；同 where+msg 本代桥内只报一
  // 次，防热路径刷屏。控制流兜底型 catch（量测/选区数学
  // 的 try 探针）不是错误，不经本口。
  const mnErrSeen = new Set();
  const mnErr = (where, e) => {
    try {
      const msg = (e && e.message) ? String(e.message) : String(e);
      const key = where + '|' + msg;
      if (mnErrSeen.has(key)) return;
      mnErrSeen.add(key);
      window.dispatchEvent(new CustomEvent('mn-bridge-err', { detail: { where, msg } }));
    } catch (_) {}
  };
  window.__mnErr = mnErr;

  // 桥内决策回传口（feat_web_diag_decision_coverage）：桥
  // 内仲裁/守卫否决（聚焦重试耗尽、MD 落点守卫撤防、拖
  // 拽拾起否决、卡片加图门禁拦截）此前在 JS 内静默、Rust
  // 侧收不到 op 即无痕；经 diagNote op 回传，Rust 侧记
  // EDIT js note 行。同 note 本代桥内只报一次（与 mnErr
  // 同口径防刷屏）；本口绝不抛。
  const mnNoteSeen = new Set();
  const mnNote = (note) => {
    try {
      if (mnNoteSeen.has(note)) return;
      mnNoteSeen.add(note);
      dioxus.send(JSON.stringify({ op: 'diagNote', note }));
    } catch (_) {}
  };
  window.__mnNote = mnNote;

  // 桥的全局登记册（页面副作用审计·泄漏 2 根治）：本桥除
  // root 元素级监听外，还挂 document/window/visualViewport
  // 级监听与 20s 同步定时器。root.__mnBound 是元素级守卫，
  // 跨挂载（新 root）不防重复装——旧实现全部匿名登记、无任
  // 何恢复路径，进出编辑页 N 次净计数线性累积（实测
  // visibilitychange 1→2→3、selectionchange 2→4→6、
  // setInterval 1→2→3），残留处理器还会对已摘除 root 周期
  // 性跑 collectSync 向死通道发送。故全部全局登记改走
  // onGlobal 记入 bridgeDisposers，并安装幂等清理
  // window.__mnBridgeCleanup：挂载入口先调上一代清理（任意
  // 时刻至多一套全局监听存活），编辑器卸载时 Rust 侧
  // sync_editor_cleanup 同步直调本清理——监听/定时器摘除、
  // 桥的 window 入口（__mnInline 等）一并置 null。
  if (typeof window.__mnBridgeCleanup === 'function') window.__mnBridgeCleanup();
  const bridgeDisposers = [];
  const onGlobal = (target, type, fn, opts) => {
    target.addEventListener(type, fn, opts);
    bridgeDisposers.push(() => target.removeEventListener(type, fn, opts));
  };
  window.__mnBridgeCleanup = () => {
    window.__mnBridgeCleanup = null;
    window.__mnErr = null;
    window.__mnNote = null;
    for (const d of bridgeDisposers) { try { d(); } catch (e) { mnErr('cleanup', e); } }
    bridgeDisposers.length = 0;
    window.__mnInline = null;
    window.__mnApplyLink = null;
    window.__mnSeedInline = null;
    window.__mnSeedLink = null;
    window.__mnFocus = null;
    window.__mnFocusAtMount = null;
    window.__mnSetHtml = null;
    window.__mnPaint = null;
    window.__mnSyncAll = null;
    window.__mnStripSlash = null;
    window.__mnSlashAnchor = null;
  };

  let composing = false;
  // 回车/焦点决策行序号：mnNote 同串去重会吞重复决策，
  // 决策行带 bid + 单调 seq 保证每行可达 Diag（2026-12-07
  // 真机日志 md enter 决策行 0 次的可见性根治之一）。
  let mdSeq = 0;
  const mdNote = (note) => mnNote(note + ' seq=' + (++mdSeq));
  // 组字标志强制复位单点（fix_md_enter_blur_commit_20261207）：
  // iOS 斜杠点选失焦后可能不补发 compositionend，标志卡
  // true 会吞 keydown/input 全链。focusout 与斜杠套用时
  // 无条件复位——组字会话随失焦/套用必然终结，残留标志
  // 只可能是陈旧态。复位决策记行（带 bid 防去重）。
  const resetComposing = (why, bid) => {
    if (!composing && !composingBid) return;
    mdNote('md链 组字标志复位（因 ' + why + '）→ 后续键入不再被组字守卫吞 bid=' + (bid || composingBid || '-'));
    composing = false;
    composingBid = null;
  };
  // 组字段落（S2）：compositionstart 时的选区锚点段——全量
  // 同步的组字延后判定以它为准（宿主口径，见 collectSync）。
  let composingBid = null;
  root.addEventListener('compositionstart', () => {
    composing = true;
    const sel = window.getSelection();
    const aEl = sel && sel.anchorNode && root.contains(sel.anchorNode)
      ? nodeBlockEl(sel.anchorNode) : null;
    composingBid = aEl ? aEl.dataset.bid : null;
  });
  root.addEventListener('compositionend', (e) => {
    composing = false;
    composingBid = null;
    // 组字结束显式重放输入管线（批 1 B-11，原版双跑口径）：
    // 组字期间的 input 被 composing 守卫挡下，部分 WebKit 在
    // compositionend 后不补发 input——斜杠检测/智能前缀/音乐
    // 复检会漏掉已提交文本。这里以组字目标块直调 processInput
    // （具名函数声明、前向引用靠提升）；浏览器随后补发的
    // input 再跑一遍同管线，各项均为幂等复检（原版同为双跑）。
    // 目标块经 editableOf 解析（游程下事件 target 是宿主、
    // 靠选区锚点段回落）。
    const el = editableOf(e);
    if (el) processInput(el);
  });

  // 音乐胶囊粘贴事务（批 1 B-9）与最近聚焦块：beforeinput
  // 快照、paste 分流、input 回收三处共用，声明在此聚合。
  let lastFocusBid = null;
  let musicPasteTx = null;

  const editableOf = (e) => {
    const t = e.target;
    if (t && t.closest) {
      const el = t.closest('[data-bid]');
      if (el) return el;
    }
    // 游程宿主下事件 target 是宿主（自身无 data-bid）：活动
    // 段 = 原生选区锚点所在段落（与光标段跟踪器同源）。
    const sel = window.getSelection();
    if (sel && sel.anchorNode && root.contains(sel.anchorNode)) return nodeBlockEl(sel.anchorNode);
    return null;
  };

  // 宿主口径（S2，设计 §2.4 的 DOM 侧映射单点）：段落的
  // 可编辑宿主 = 最近的 [contenteditable] 祖先——游程段
  // 落 → .run-host / .list-wrap；自带宿主块（codeBlock /
  // mdsrc / 音乐胶囊）→ 自身。聚焦一律先聚焦宿主、再在
  // 段落内以 Range 置光标（陷阱 2）。
  function hostOf(el) {
    if (!el || !el.closest) return el;
    return el.closest('[contenteditable]') || el;
  }

  function fragHtml(range) {
    const d = document.createElement('div');
    d.appendChild(range.cloneContents());
    return d.innerHTML;
  }
  function caretInfo(el) {
    const sel = window.getSelection();
    if (!sel.rangeCount) return { offset: 0, collapsed: true, beforeHtml: '', afterHtml: el.innerHTML };
    const range = sel.getRangeAt(0);
    if (!el.contains(range.startContainer)) {
      return { offset: 0, collapsed: range.collapsed, beforeHtml: '', afterHtml: el.innerHTML };
    }
    const pre = range.cloneRange();
    pre.selectNodeContents(el);
    pre.setEnd(range.startContainer, range.startOffset);
    const post = range.cloneRange();
    post.selectNodeContents(el);
    post.setStart(range.endContainer, range.endOffset);
    // offset 坐标系 = 源码文本（<br> 计 1，与 innerText /
    // Rust plain_text / rangePoint 同口径）：旧口径走
    // Range.toString() 不计 <br>，多行块越往后偏越多，
    // /code 落点（源码坐标 4）经 __mnFocus 文本游走落进
    // 闭合围栏内即此分叉（fix_md_p0_fence_hr_20261207）。
    // mdTextUpto 为具名函数声明、前向引用靠提升。
    const offset = mdTextUpto(el, range.startContainer, range.startOffset).length;
    return { offset, collapsed: range.collapsed, beforeHtml: fragHtml(pre), afterHtml: fragHtml(post) };
  }
  // 可编辑块序列（DOM 序 = 阅读序：单栏自上而下、双栏左栏
  // 后右栏，与原版 getBlocks 同序）。原子块不是
  // contenteditable，天然不在列内——原版单宿主里方向键同样
  // 跳过不可编辑岛。
  function editableBlocks() {
    return Array.from(root.querySelectorAll('[data-bid]')).filter((n) => n.isContentEditable);
  }
  function setCaretEdge(el, toEnd) {
    hostOf(el).focus();
    const r = document.createRange();
    r.selectNodeContents(el);
    r.collapse(!toEnd);
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
  }
  function setCaretByPoint(el, x, y) {
    hostOf(el).focus();
    if (!document.caretRangeFromPoint) return false;
    const range = document.caretRangeFromPoint(x, y);
    if (!range || !el.contains(range.startContainer)) return false;
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(range);
    return true;
  }
  // 光标所在行的矩形：折叠 range 在块尾（元素偏移形）时
  // getBoundingClientRect 可能全零，借相邻字符/子节点的矩
  // 形兜底（字符矩形高 ≈ 行高，x 差至多一个字宽）。
  function caretLineRect(el) {
    const sel = window.getSelection();
    if (!sel.rangeCount) return null;
    const range = sel.getRangeAt(0);
    let rect = range.getBoundingClientRect();
    if (rect && (rect.height || rect.top)) return rect;
    try {
      const probe = range.cloneRange();
      const node = range.endContainer;
      if (node.nodeType === 3) {
        if (range.endOffset > 0) probe.setStart(node, range.endOffset - 1);
        else if (node.textContent.length) probe.setEnd(node, 1);
        else return null;
      } else {
        const kids = el.childNodes;
        if (!kids.length) return null;
        probe.selectNode(kids[range.endOffset > 0 ? range.endOffset - 1 : 0]);
      }
      rect = probe.getBoundingClientRect();
      if (rect && (rect.height || rect.top)) return rect;
    } catch (_) {}
    return null;
  }
  // 斜杠锚点统一量测（原版 computeSlashAnchor 口径）：以选区
  // 焦点处新建的折叠 Range 取第一个 client rect；rect 全零/
  // 缺失时插入零宽 marker 量测、量完移除并恢复原选区；再兜
  // 底块 rect。开面板（processInput）与跟随重锚
  // （__mnSlashAnchor / slashPos）共用同一把尺，不再三处各量
  // 各的（旧实现取最后一个 rect、选区离开时兜底块 rect，是
  // 面板脱锚与链接表单飞出视口的源头）。
  function slashCaretAnchor(el) {
    const sel = window.getSelection();
    if (sel && sel.rangeCount && sel.focusNode && el.contains(sel.focusNode)) {
      const range = sel.getRangeAt(0);
      try {
        const cr = document.createRange();
        cr.setStart(sel.focusNode, sel.focusOffset);
        cr.collapse(true);
        const rects = cr.getClientRects();
        let r = rects && rects.length ? rects[0] : cr.getBoundingClientRect();
        if (!r || (!r.left && !r.top && !r.right && !r.bottom)) {
          const marker = document.createElement('span');
          marker.textContent = '\u200b';
          marker.style.cssText = 'display:inline-block;width:1px;height:1em;line-height:1;overflow:hidden;pointer-events:none;';
          cr.insertNode(marker);
          r = marker.getBoundingClientRect();
          if (marker.parentNode) marker.parentNode.removeChild(marker);
          sel.removeAllRanges();
          sel.addRange(range);
        }
        if (r && (r.left || r.top || r.right || r.bottom)) {
          return { x: r.left, y: r.top, b: r.bottom };
        }
      } catch (_) {}
    }
    const br = el.getBoundingClientRect();
    return { x: br.left, y: br.top, b: br.bottom };
  }
  function textAfterCaret(el) {
    const sel = window.getSelection();
    if (!sel.rangeCount) return '';
    const range = sel.getRangeAt(0);
    if (!el.contains(range.endContainer)) return '';
    const post = range.cloneRange();
    post.selectNodeContents(el);
    post.setStart(range.endContainer, range.endOffset);
    return post.toString();
  }
  // 方向键跨块（原版单宿主天然跨块 + editor.js:55 的跨栏
  // Left/Right；分块架构在此补齐，调优评估候选 1 口径）：
  // Left/Right 只在块首/块尾触发，落到相邻可编辑块的尾/首；
  // Up/Down 只在首行/末行触发，按光标 x 在目标块末/首行
  // hit-test 落点。修饰键/选区/斜杠面板时一律放行原生。
  // 块内视觉行盒（批 1 B-12）：全内容 Range 的逐行矩形，
  // 同 top 的片段合并为一行；空块/无矩形时以块自身 rect
  // 兜底一行。首/末行判定与 hit-test 纵坐标都以此为准，
  // 不再用行高比例阈值猜测、也不借源块行高量目标块。
  function lineBoxes(el) {
    const r = document.createRange();
    r.selectNodeContents(el);
    const rects = r.getClientRects();
    const boxes = [];
    for (let i = 0; i < rects.length; i++) {
      const rc = rects[i];
      if (!rc.height && !rc.width) continue;
      const last = boxes[boxes.length - 1];
      if (last && Math.abs(rc.top - last.top) < 2) {
        last.bottom = Math.max(last.bottom, rc.bottom);
      } else {
        boxes.push({ top: rc.top, bottom: rc.bottom });
      }
    }
    if (!boxes.length) {
      const er = el.getBoundingClientRect();
      boxes.push({ top: er.top, bottom: er.bottom });
    }
    return boxes;
  }
  // 纵向移动的目标列会话（B-12）：原版单宿主里浏览器在连续
  // Up/Down 间保持起始列（desired-x），分块架构下每次跨块
  // 跳跃的编程式落点都会把浏览器目标列重置为落点 x——实测
  // 「长-短-长」连按两次 Up：原版第二跳落首块末行行尾（目
  // 标列超出行宽取行尾），旧桥落短块落点 x 对应的中段。故
  // 桥内记会话目标列：序列首按以当前光标 x 立列，跨块跳跃
  // 后续按全程手动按此列 hit-test；非方向键/点按/输入即散。
  let arrowGoalX = null;
  let arrowManual = false;
  function resetArrowGoal() { arrowGoalX = null; arrowManual = false; }

  function crossBlockArrow(e, el) {
    if (e.altKey || e.ctrlKey || e.metaKey || e.shiftKey) return false;
    if (document.getElementById('slash-panel')) return false;
    const sel = window.getSelection();
    if (!sel.rangeCount || !sel.isCollapsed) return false;
    const blocks = editableBlocks();
    const idx = blocks.indexOf(el);
    if (idx < 0) return false;
    const key = e.key;
    if (key === 'ArrowLeft' || key === 'ArrowRight') {
      if (key === 'ArrowLeft') {
        if (caretInfo(el).offset !== 0 || idx === 0) return false;
        e.preventDefault();
        setCaretEdge(blocks[idx - 1], true);
      } else {
        if (textAfterCaret(el) !== '' || idx === blocks.length - 1) return false;
        e.preventDefault();
        setCaretEdge(blocks[idx + 1], false);
      }
      dioxus.send(JSON.stringify({ op: 'caretMove', dir: key === 'ArrowLeft' ? 'left' : 'right', id: el.dataset.bid }));
      return true;
    }
    const rect = caretLineRect(el);
    if (!rect) return false;
    const up = key === 'ArrowUp';
    const boxes = lineBoxes(el);
    let li = boxes.findIndex((b) => rect.top >= b.top - 1 && rect.top < b.bottom + 1);
    if (li < 0) li = rect.top < boxes[0].top ? 0 : boxes.length - 1;
    if (arrowGoalX === null) arrowGoalX = rect.left;
    const gx = arrowGoalX;
    const inBlock = up ? li > 0 : li < boxes.length - 1;
    if (inBlock) {
      // 块内行间移动：未跳跃过时放行原生（浏览器目标列与
      // gx 同值、结果等价）；已跳跃过则按会话目标列手动
      // 落点，防止以跳跃落点 x 为新目标列逐跳漂移。
      if (!arrowManual) return false;
      e.preventDefault();
      const b = boxes[up ? li - 1 : li + 1];
      if (!setCaretByPoint(el, gx, (b.top + b.bottom) / 2)) setCaretEdge(el, !up);
      return true;
    }
    const ti = up ? idx - 1 : idx + 1;
    if (ti < 0 || ti >= blocks.length) return false;
    e.preventDefault();
    const target = blocks[ti];
    const tb = lineBoxes(target);
    const line = up ? tb[tb.length - 1] : tb[0];
    if (!setCaretByPoint(target, gx, (line.top + line.bottom) / 2)) setCaretEdge(target, !up);
    arrowManual = true;
    dioxus.send(JSON.stringify({ op: 'caretMove', dir: up ? 'up' : 'down', id: el.dataset.bid }));
    return true;
  }
  function stripSlash(el) {
    // 剥离整个斜杠令牌：从 '/' 所在位置起、令牌长度内的全部
    // 文字（斜杠审计 S1/S2：原版 token 模型整体剥离；只删 '/'
    // 会把过滤词残留在正文里落库）。位置与长度由输入监听在开
    // 面板时记在 dataset（块内任意位置可触发）；缺失时兜底用
    // 「块首到光标」。剥离结果记在 el.__mnStrip 供行内命令按
    // 偏移修正选区（选区是在剥离前捕获的）。
    // 入口③（顶栏钮开菜单，双态套用批）无令牌：唤起方
    // 预置 slashNone，此处直接不剥——否则下方回溯兜底
    // 会把正文里手打的 '/'（如日期 12/05）误作令牌吃掉。
    if (el.dataset.slashNone) {
      delete el.dataset.slashNone;
      el.__mnStrip = { pos: 0, len: 0 };
      return;
    }
    let start = parseInt(el.dataset.slashPos || 'NaN', 10);
    let len = parseInt(el.dataset.slashLen || 'NaN', 10);
    if (isNaN(start) || isNaN(len) || start < 0 || len <= 0) {
      // 无令牌记录时按输入监听同口径在光标前找令牌；找不到就
      // 不剥离——旧兜底「块首到光标」会在无斜杠场景误删正文
      // （__mnInline 直调时实测吃掉首字、包裹整体偏移一字）。
      const c = caretInfo(el);
      const before = (el.innerText || '').replace(/\n$/, '').slice(0, c.offset);
      const at = before.lastIndexOf('/');
      if (at < 0 || /\s/.test(before.slice(at + 1))) {
        el.__mnStrip = { pos: 0, len: 0 };
        return;
      }
      start = at;
      len = c.offset - at;
    }
    // start/len 为源码坐标（slashDetect 以 innerText 计）：
    // 经 rangePoint 单点换算端点再删区间——旧文本游走不
    // 计 <br>，多行源码态内令牌在换行之后时删错位
    // （fix_md_p0_fence_hr_20261207 同机制）。
    const total = (el.innerText || '').replace(/\n$/, '').length;
    const deleted = Math.max(0, Math.min(len, total - start));
    if (deleted > 0) {
      const [sn, so] = rangePoint(el, start);
      const [en, eo] = rangePoint(el, start + deleted);
      const range = document.createRange();
      range.setStart(sn, so);
      range.setEnd(en, eo);
      range.deleteContents();
    }
    el.__mnStrip = { pos: start, len: deleted };
    delete el.dataset.slashPos;
    delete el.dataset.slashLen;
  }
  function setSel(panel, i) {
    const items = Array.from(panel.querySelectorAll('.slash-row'));
    if (!items.length) return;
    const n = ((i % items.length) + items.length) % items.length;
    items.forEach((x, k) => {
      x.classList.toggle('sel', k === n);
      // D-6/D-7：aria-selected 与面板 aria-activedescendant
      // 随导航同步（原版以 slashSelectedIndex 单源渲染，
      // Rust 侧 sel 是 DOM 态、由桥在此单点维护）
      x.setAttribute('aria-selected', k === n ? 'true' : 'false');
    });
    panel.setAttribute('aria-activedescendant', items[n].id);
    items[n].scrollIntoView({ block: 'nearest' });
  }
  function moveSel(panel, dir) {
    const items = Array.from(panel.querySelectorAll('.slash-row'));
    if (!items.length) return;
    let i = items.findIndex((x) => x.classList.contains('sel'));
    setSel(panel, i + dir);
  }
  function selEdge(panel, last) {
    const items = Array.from(panel.querySelectorAll('.slash-row'));
    if (!items.length) return;
    setSel(panel, last ? items.length - 1 : 0);
  }
  function collectSync() {
    const map = {};
    root.querySelectorAll('[data-bid]').forEach((el) => {
      // md 源编辑态由 mdText 消息单独同步（innerText），不走 HTML 同步
      if (el.dataset.btype === 'mdsrc') return;
      // 音乐输入胶囊的文本是占位/待解析 URL，不落模型（节点无 children）
      if (el.dataset.btype === 'musicInput') return;
      // 组字段落延后（S2 陷阱 1）：组字中 innerHTML 是未
      // 提交的组字中间态、绝不入模型；延后 ≠ 丢弃——
      // compositionend 重放 processInput、随后的 inputSync
      // 与下一拍全量自然收。设计 §1.4 记述的 data-ime-defer
      // 延后在代码中从未存在（全仓 grep 零命中），本段按
      // 其意图以宿主口径补齐：焦点恒在宿主、段落身份只能
      // 由组字起点段（compositionstart 锚点段）给出。
      if (composing && composingBid && el.dataset.bid === composingBid) {
        mnNote('sync defer composing bid=' + composingBid);
        return;
      }
      map[el.dataset.bid] = el.innerHTML;
    });
    return map;
  }

  // ═══ 跨段选区（原生 Selection 单轨）═══
  // 原版 .editor-body 是单个 contentEditable 宿主，浏览器原生
  // 选区可跨任意块（拖拽 / Shift+方向 / Ctrl+A / 编程 Range 均
  // 已活体实测）。S2 游程宿主化后宿主内原生选区同样可跨段：
  // 跨段编辑守卫（S3）直读原生端点（nativeSpan）驱动
  // replaceRange；选区的生成（鼠标拖拽 / Shift+方向 / Ctrl+A /
  // 触摸手柄）与呈现自 S4 起全归浏览器原生——逐块 CE 宿主时
  // 代的桥内虚拟选区（端点表 + CSS Custom Highlight 涂装 +
  // 拖拽接管 / Shift 跨块步进 / Ctrl+A 接管）整段退役。原生
  // 口径的作用域以宿主为界（= 本游程，W 登记口径；与原生线
  // D-2/D-3 同构）。源码态块（mdsrc/codeBlock/musicInput）
  // 不作端点、不可被跨越（guardSpan 钳制）：其内容是瞬时编
  // 辑态、模型 op 不感知未同步文本。
  const isSrcBlock = (el) => !!el && (el.dataset.btype === 'mdsrc' || el.dataset.btype === 'codeBlock' || el.dataset.btype === 'musicInput');
  function blockText(el) {
    const r = document.createRange();
    r.selectNodeContents(el);
    return r.toString();
  }
  // 块内 UTF-16 偏移（口径同 caretInfo：文本长度 + <br> 计 1）
  // → Range 端点 [node, off]
  function rangePoint(el, off) {
    let rem = Math.max(0, off);
    let lastText = null;
    const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT);
    let n;
    while ((n = walker.nextNode())) {
      if (n.nodeType === 3) {
        lastText = n;
        if (rem <= n.textContent.length) return [n, rem];
        rem -= n.textContent.length;
      } else if (n.tagName === 'BR') {
        const parent = n.parentNode;
        const idx = Array.prototype.indexOf.call(parent.childNodes, n);
        if (rem === 0) return [parent, idx];
        rem -= 1;
        if (rem === 0) return [parent, idx + 1];
      }
    }
    return lastText ? [lastText, lastText.textContent.length] : [el, 0];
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
    hostOf(el).focus();
    const p = rangePoint(el, pos.off);
    const r = document.createRange();
    r.setStart(p[0], p[1]);
    r.collapse(true);
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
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
  // 选区不得跨越源码态块：焦点端钳到源码块近侧边界
  function guardSpan(anchor, focus) {
    const blocks = editableBlocks();
    const ai = blocks.findIndex((b) => b.dataset.bid === anchor.bid);
    const fi = blocks.findIndex((b) => b.dataset.bid === focus.bid);
    if (ai < 0 || fi < 0 || ai === fi) return focus;
    const step = ai < fi ? 1 : -1;
    for (let i = ai + step; step > 0 ? i <= fi : i >= fi; i += step) {
      if (isSrcBlock(blocks[i])) {
        const nb = blocks[i - step];
        return step > 0
          ? { bid: nb.dataset.bid, off: blockText(nb).length }
          : { bid: nb.dataset.bid, off: 0 };
      }
    }
    return focus;
  }
  // 原生跨段选区（S3 守卫的驱动源，选区读面单点）：原生
  // Selection 两端落在不同段落时给出 {a, f, ord}——a/f 为
  // 选区原锚/焦（焦点经 guardSpan 钳制），ord 为文档序
  // 端点（orderPair）。端点映射走
  // nativeEnds（nodeBlockEl → data-bid + posFromNode 的
  // UTF-16 偏移），与 S2 的 hostOf/段落口径同源、不新造
  // 映射。返回 null 的情形（放行原生块内/宿主自有行为）：
  // 无选区、折叠、同段、端点不在正文或不在可编辑块列、
  // 锚点落源码态块（源码块自有原生编辑、守卫不接管）、
  // 钳制后与锚点重合（选区实跨源码块被钳为空）。
  function nativeSpan() {
    const ends = nativeEnds();
    if (!ends || ends.collapsed || ends.a.bid === ends.f.bid) return null;
    const aEl = root.querySelector('[data-bid="' + ends.a.bid + '"]');
    const fEl = root.querySelector('[data-bid="' + ends.f.bid + '"]');
    if (!aEl || !fEl || isSrcBlock(aEl)) return null;
    const f = guardSpan(ends.a, ends.f);
    if (f.bid === ends.a.bid && f.off === ends.a.off) return null;
    const ord = orderPair(ends.a, f);
    if (!ord) return null;
    return { a: ends.a, f, ord };
  }
  // 已排序端点间的逐段文本（spanText 用）。
  function spanParts(ord) {
    const s = ord[0];
    const en = ord[1];
    const blocks = editableBlocks();
    const si = blocks.findIndex((b) => b.dataset.bid === s.bid);
    const ei = blocks.findIndex((b) => b.dataset.bid === en.bid);
    if (si < 0 || ei < 0) return [];
    const parts = [];
    for (let i = si; i <= ei; i++) {
      const t = blockText(blocks[i]);
      const from = i === si ? s.off : 0;
      const to = i === ei ? en.off : t.length;
      parts.push(t.slice(from, to));
    }
    return parts;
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
    if (t && navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(t).catch((e) => mnErr('clipboard', e));
    }
  }
  // replaceRange 发送单点（K5 契约不变）：端点 + 插入文本
  // + 回车标记 + 全文标记 + 先行全量同步。原生跨段选区驱
  // 动源的唯一发送点，op 字段逐字同形。
  function sendReplaceOrd(ord, text, enter, fromStart, toEnd) {
    dioxus.send(JSON.stringify({
      op: 'replaceRange', aBid: ord[0].bid, aOff: ord[0].off, fBid: ord[1].bid, fOff: ord[1].off,
      text: text || '', enter: !!enter, fromStart: !!fromStart, toEnd: !!toEnd, sync: collectSync(),
    }));
  }
  // 原生跨段选区的 replaceRange 发送：端点已由 nativeSpan
  // 给全，fromStart/toEnd 恒假——端点外侧块存活判定
  // （outside_survives）未顶到该侧恒保留，与端点全指定时
  // 的可达状态逐字同果（model.rs 契约注）。决策记行走
  // mnNote（红线 9）：动作 + ord 端点 + 插入长度。
  function sendReplaceSpan(span, text, why, enter) {
    const ord = span.ord;
    mnNote('sel native-span edit ' + why + ' a=' + ord[0].bid + '@' + ord[0].off
      + ' f=' + ord[1].bid + '@' + ord[1].off + ' len=' + (text ? text.length : 0));
    sendReplaceOrd(ord, text, enter, false, false);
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
    // 原生跨段选区（S3）：组字前收拢到焦端（焦点段 = 组
    // 字落点），防 IME 在跨段选区上直改 DOM 与模型分叉。
    const cspan = nativeSpan();
    if (cspan) {
      mnNote('sel native-span compose-collapse f=' + cspan.f.bid + '@' + cspan.f.off);
      placeNativeAt(cspan.f);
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
  // iOS 不拉键盘且组字标志卡死。click 照常派发（套用
  // 入口不变）；同拍强制复位组字标志。链接表单 input
  // 不在 .slash-row 内、不受影响。
  root.addEventListener('pointerdown', (e) => {
    const row = e.target && e.target.closest ? e.target.closest('.slash-row') : null;
    if (!row || !document.getElementById('slash-panel')) return;
    e.preventDefault();
    resetComposing('slash-row-pointerdown', slashFollowBid);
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

  // ═══ MD 双态回车分界（web-md-bistate 甲线 §2.3）═══
  // 源码编辑态（mdsrc）的回车语义单点：kind 取元素
  // data-mdkind（Rust 侧按 md_classify 下传、随重渲刷
  // 新）。路由四值：
  //   commit     整块提交（mdDone、退出编辑态）
  //   newline    源码内换行（放行原生续行/软换行）
  //   next-item  列表续下一项（insertText \n + 同型骨架）
  //   drop-commit 删空项行后提交（列表空项退出）
  // 分界（主线裁决 AL-3/AL-4）：code 非空行续行、空行
  // 提交；list 非空项续项、空项删行提交；余 kind 一律
  // 提交（与光标位置无关）。Shift+Enter 恒 newline
  // （源码内软换行、留在编辑态）。AL-5 2026-12-07
  // 用户改判：焦点转移即提交（焦点落不同 bid/新建段/
  // 离页提交原块；同块内移动、斜杠面板/工具栏交互、
  // Shift+Enter 不提交）——提交路 = 本节回车两路
  // （keydown 辅 / beforeinput 主，共用 mdEnterKey）+
  // focusout 判定 + Rust dispatch focusBlock/insertPara
  // 臂兜底，mdDone 在 Rust 侧幂等（MdEdit==id 为门），
  // 多路不双发。
  // 光标前源码文本（mdCaretLine / caretInfo / posFromNode
  // 共用单点）：按文档序累积文本节点、<br> 与块边界折
  // \n，与 mdText 用的 innerText 同口径。偏移坐标系全桥
  // 统一为源码文本（<br> 计 1，fix_md_p0_fence_hr）。
  function mdTextUpto(el, node, offset) {
    let out = '';
    let done = false;
    const walk = (n) => {
      if (done) return;
      if (n === node) {
        if (n.nodeType === 3) out += n.data.slice(0, offset);
        else for (let i = 0; i < offset && i < n.childNodes.length; i++) walk(n.childNodes[i]);
        done = true;
        return;
      }
      if (n.nodeType === 3) { out += n.data; return; }
      if (n.nodeName === 'BR') { out += '\n'; return; }
      const isBlock = n.nodeType === 1 && /^(DIV|P|LI)$/.test(n.nodeName);
      const before = out.length;
      // 与 innerText 同口径：块级前若上文未折行则先补 \n。
      // 缺此步时，列表续项 insertText 生成的「首行 inline +
      // 后续 <div> 行」会把第二行光标误判回首行，空项
      // drop-commit 永远走不成、只会反复 next-item（W2
      // 「待办提交后不渲染」本机根因，2026-12-06）。
      if (isBlock && out.length > 0 && !out.endsWith('\n')) out += '\n';
      for (const ch of n.childNodes) { walk(ch); if (done) break; }
      // 光标在本块内（done）时不补块尾 \n：补了会把行首
      // 光标误读成上一行行尾，空行回车提交永不成立
      // （fix_md_p0_fence_hr_20261207）。
      if (!done && isBlock && out.length > before && !out.endsWith('\n')) out += '\n';
    };
    // 光标在 el 本身的元素边界（空行落点 rangePoint 产
    // [el, idx] 形）：只累积 offset 之前的子节点——旧走
    // 法只遍历子节点、永不命中 el 本身，整块文本被误计
    // 为光标前文本（fix_md_p0_fence_hr_20261207）。
    if (node === el) {
      for (let i = 0; i < offset && i < el.childNodes.length; i++) walk(el.childNodes[i]);
      return out;
    }
    for (const ch of el.childNodes) { walk(ch); if (done) break; }
    return out;
  }
  function mdCaretLine(el) {
    const text = (el.innerText || '').replace(/\n$/, '');
    const lines = text.split('\n');
    let li = lines.length - 1;
    let offInLine = (lines[li] || '').length;
    const sel = window.getSelection();
    if (sel && sel.rangeCount && el.contains(sel.anchorNode)) {
      const upto = mdTextUpto(el, sel.anchorNode, sel.anchorOffset);
      li = Math.min(upto.split('\n').length - 1, lines.length - 1);
      offInLine = upto.length - (upto.lastIndexOf('\n') + 1);
    }
    return { lines, li, line: lines[li] || '', offInLine };
  }
  // 列表项行解析：命中返回 {nextPrefix, body}（任务项
  // 的 nextPrefix 恒未勾选；有序项序号自增）；不合项
  // 形（编辑中间态）返回 null。
  function mdItemOf(line) {
    let m = line.match(/^\s*- \[[ xX]\]\s?(.*)$/);
    if (m) return { nextPrefix: '- [ ] ', body: m[1] };
    m = line.match(/^\s*-\s?(.*)$/);
    if (m) return { nextPrefix: '- ', body: m[1] };
    m = line.match(/^\s*(\d+)\.\s?(.*)$/);
    if (m) return { nextPrefix: (parseInt(m[1], 10) + 1) + '. ', body: m[2] };
    return null;
  }
  function mdEnterRoute(el, shiftKey) {
    if (shiftKey) return 'newline';
    const kind = el.dataset.mdkind || 'none';
    if (kind === 'code') {
      return mdCaretLine(el).line.trim() === '' ? 'commit' : 'newline';
    }
    if (kind === 'list') {
      const item = mdItemOf(mdCaretLine(el).line);
      if (!item) return 'newline';
      return item.body.trim() === '' ? 'drop-commit' : 'next-item';
    }
    return 'commit';
  }
  // 正在提交的块：mdCommit 自行 blur 触发的 focusout 不
  // 得再走焦点转移提交（防同块重复 mdText/mdDone）。
  const mdCommitting = new Set();
  function mdCommit(el, via) {
    // 提交前以当前 DOM 文本终同步一次（mdText 逐事件
    // 已同步、此为恒等保险），再发 mdDone；退出焦点
    // 令块按态谓词重渲。
    mdCommitting.add(el.dataset.bid);
    dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: el.innerText || '' }));
    dioxus.send(JSON.stringify({ op: 'mdDone', id: el.dataset.bid }));
    mdNote('md链 提交（via ' + via + '）→ mdDone 发出、原块转渲染 bid=' + el.dataset.bid);
    if (el.blur) el.blur();
    setTimeout(() => mdCommitting.delete(el.dataset.bid), 0);
  }
  function mdDropItemAndCommit(el, via) {
    const cl = mdCaretLine(el);
    const kept = cl.lines.filter((_, i) => i !== cl.li);
    dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: kept.join('\n') }));
    mdCommitting.add(el.dataset.bid);
    dioxus.send(JSON.stringify({ op: 'mdDone', id: el.dataset.bid }));
    mdNote('md链 空项回车（via ' + via + '）→ 删空项行后提交、转渲染 bid=' + el.dataset.bid);
    if (el.blur) el.blur();
    setTimeout(() => mdCommitting.delete(el.dataset.bid), 0);
  }
  // 回车执行单点：keydown 与 beforeinput 两路共用。
  // 返回 true = 已处理（已 preventDefault）；newline
  // 路由返回 false、放行原生续行。
  function mdEnterKey(el, shiftKey, via, ev) {
    const route = mdEnterRoute(el, shiftKey);
    const routeWhy = { commit: '整块提交', 'drop-commit': '删空项提交',
      'next-item': '列表续下一项、不提交', newline: '源码内续行/软换行、不提交' }[route] || route;
    mdNote('md链 回车到达（via ' + via + '）→ 路由判定 ' + route + '（' + routeWhy + '）'
      + ' kind=' + (el.dataset.mdkind || 'none') + ' shift=' + !!shiftKey + ' bid=' + el.dataset.bid);
    if (route === 'newline') {
      // 代码/公式围栏内续行由桥 insertLineBreak 插 <br>（与列表
      // next-item 同机制），不放行原生 insertParagraph：
      // 原生在围栏末行回车生成 <div><br>闭合围栏</div> 且
      // 光标停在原行尾，空行位置不可达、空行提交永不
      // 成立（fix_md_p0_fence_hr_20261207 实测）。
      if ((el.dataset.mdkind || '') === 'code') {
        ev.preventDefault();
        document.execCommand('insertLineBreak');
        return true;
      }
      return false;
    }
    ev.preventDefault();
    if (route === 'commit') { mdCommit(el, via); return true; }
    if (route === 'drop-commit') { mdDropItemAndCommit(el, via); return true; }
    // next-item：insertText 在光标处插入换行 + 下一
    // 项骨架（其后文本随之成新项正文），input 事件
    // 随后经 processInput 的 mdText 同步落模型。
    const item = mdItemOf(mdCaretLine(el).line);
    if (!item) return false;
    document.execCommand('insertText', false, '\n' + item.nextPrefix);
    return true;
  }

  root.addEventListener('keydown', (e) => {
    // MD 双态渲染态热区（.md-hit）键盘进入归 Dioxus onkeydown
    // 单点（enter_md_source）：热区已聚焦时击键不得经选区回落
    // 劫给上一编辑段（2026-12-06 双态合流批探针实证：聚焦
    // 代码预览按回车，列表编辑态被续项、代码态进不去）。
    if (e.target && e.target.closest && e.target.closest('.md-hit')) return;
    const el = editableOf(e);
    if (!el) return;
    // 组合输入守卫必须最先（原版 editor.js:2026 同口径）：面板
    // 开着时用拼音打过滤词，组合中的回车/方向键是给输入法的，
    // 绝不能被面板分支抢走应用命令（编辑态审计 D3）。keyCode
    // 229 是 IME 处理中击键的兜底信号（批 1 B-11：部分 WebKit
    // isComposing 缺失时靠它识别组字击键）。
    // 陈旧标志自愈：桥标志 true 而事件 isComposing=false
    // 且 key 可识别（Enter）= compositionend 已丢、标志
    // 与事件不一致——复位后放行本键（回车辅路），不再
    // 一票吞键。Unidentified/229 仍吞（iOS 回车主路在
    // beforeinput insertParagraph）。
    if (composing && !e.isComposing && e.key === 'Enter' && e.keyCode !== 229) {
      resetComposing('keydown-stale', el.dataset.bid);
    }
    if (composing || e.isComposing || e.keyCode === 229) {
      if (el.dataset.btype === 'mdsrc') {
        mdNote('md链 keydown key=' + e.key + ' → 组字守卫吞键、不提交'
          + '（原因：组字中 keyCode=' + e.keyCode + ' isComposing=' + !!e.isComposing
          + ' composing=' + composing + '）bid=' + el.dataset.bid);
      }
      return;
    }
    // 纵向目标列会话（B-12）：非 Up/Down 的击键即散会话。
    if (e.key !== 'ArrowUp' && e.key !== 'ArrowDown') resetArrowGoal();
    const panel = document.getElementById('slash-panel');
    if (panel) {
      if (e.key === 'ArrowDown') { e.preventDefault(); moveSel(panel, 1); return; }
      if (e.key === 'ArrowUp') { e.preventDefault(); moveSel(panel, -1); return; }
      if (e.key === 'Home') { e.preventDefault(); selEdge(panel, false); return; }
      if (e.key === 'End') { e.preventDefault(); selEdge(panel, true); return; }
      if (e.key === 'Enter') {
        e.preventDefault();
        const sel = panel.querySelector('.slash-row.sel') || panel.querySelector('.slash-row');
        if (sel) {
          const act = sel.dataset.act;
          if (act === 'link') {
            slashFollowBid = el.dataset.bid;
            dioxus.send(JSON.stringify({ op: 'slashLink', id: el.dataset.bid }));
          } else if (INLINE_ACTS.indexOf(act) >= 0) {
            if (el.dataset.btype === 'mdsrc') {
              // 源码态行内命令（双态套用批 §2.8③）：
              // 字面标记包裹、经 mdText 落源码模型
              // （元素包裹 + pasteSync 会把标记解析成
              // 行内节点、腐蚀源码形态）。
              applyInlineSource(act, el);
              dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: el.innerText || '' }));
            } else {
              // applyInline 内部先捕获选区再剥离令牌（顺序反了选区会失效）
              const html = applyInline(act, el);
              dioxus.send(JSON.stringify({ op: 'pasteSync', id: el.dataset.bid, html }));
            }
            dioxus.send(JSON.stringify({ op: 'slashClose' }));
          } else {
            resetComposing('slash-apply-keydown', el.dataset.bid);
            stripSlash(el);
            // D-11：令牌起点随消息带回，转换后落点 = 起点
            //（原版 commandCaretOffset = tokenStart），不再
            // 恒落全文末尾。__mnStrip.pos 是剥离切分点。
            const spos = el.__mnStrip ? el.__mnStrip.pos : 0;
            dioxus.send(JSON.stringify({ op: 'slashApply', id: el.dataset.bid, act, html: el.innerHTML, pos: spos }));
          }
        }
        return;
      }
      // Esc 关斜杠面板归 Rust 全局 Esc 优先级链单一路径
      // （审计 E-15：一次只关一层），桥侧只吞键、防落入
      // 下方选区/编辑处理，不再另发 slashClose。
      if (e.key === 'Escape') { return; }
    }
    // 选区浮条 Esc 关闭（双态套用批入口②）：只关浮
    // 条、不动选区（负对照口径：关条后原生选区端点
    // 逐字不变，探针锁此面）。
    if (e.key === 'Escape' && mdBarShown) { closeMdBar(); return; }
    // 原生跨段选区守卫（S3）：原生选区跨段在场时编辑键直
    // 读原生端点走 replaceRange（nativeEditSpan），置于其
    // 余编辑分支之前判定。
    if (nativeEditSpan(e)) return;
    // Shift+方向扩展与 Ctrl+A 全选自 S4 起归浏览器原生：
    // 宿主内原生扩展/全选的作用域即本游程（W 登记口径）；
    // 跨段编辑动作仍由上方守卫在动作点拦截。纯方向键对
    // 非折叠选区的收拢亦原生（crossBlockArrow 只对折叠
    // 选区生效、非折叠恒放行），Esc 不再清跨段选区（与原
    // 版单宿主同形，S3 对照账已登记）。
    if ((e.metaKey || e.ctrlKey) && !composing && !e.isComposing) {
      const k = e.key.toLowerCase();
      if (k === 'z' || k === 'y') {
        // 撤销/重做必须由应用接管（编辑态审计 D2）：放行浏览器
        // 原生 undo 只会改当前块 DOM、与模型脱节，随后 autosync
        // 还会把脱节结果落库。随消息带上全量同步与当前光标，
        // Rust 侧压栈回退并恢复焦点（D4）。事件打标供 doc 级
        // 兜底监听（B-10）防双发。
        e.preventDefault();
        e.__mnUndoHandled = true;
        const c = caretInfo(el);
        dioxus.send(JSON.stringify({
          op: (k === 'y' || e.shiftKey) ? 'redo' : 'undo',
          id: el.dataset.bid, off: c.offset, sync: collectSync(),
        }));
        return;
      }
      let cmd = null;
      if (k === 'b') cmd = 'bold';
      else if (k === 'i') cmd = 'italic';
      else if (k === 'u') cmd = 'underline';
      else if (k === 's' && e.shiftKey) cmd = 'strikeThrough';
      if (cmd) { e.preventDefault(); document.execCommand(cmd); return; }
    }
    if (e.key === 'ArrowLeft' || e.key === 'ArrowRight' || e.key === 'ArrowUp' || e.key === 'ArrowDown') {
      // 块边界处跨块（见 crossBlockArrow）；块内/首末行之外
      // 返回 false 放行原生行内移动
      if (crossBlockArrow(e, el)) return;
    }
    // 游程宿主内原生 Home/End 会落到整宿主首/末（邻块），
    // 收口为当前 [data-bid] 段首/段末（AL-7 旁路；w3 夹具
    // caretToBlockEnd 仍可保留作稳定锚点）。
    if ((e.key === 'End' || e.key === 'Home') && !e.shiftKey && !e.altKey && !e.ctrlKey && !e.metaKey) {
      e.preventDefault();
      setCaretEdge(el, e.key === 'End');
      return;
    }
    if (el.dataset.btype === 'musicInput') {
      // 音乐输入胶囊（原版 resolvePendingMusicUrl 口径）：单行
      // URL 入口。回车 = 以当前文本尝试解析；段首退格 = 只把
      // 焦点移回上一可编辑块末尾、胶囊保留（键盘删块收口
      // K4：键盘永不直接删除非文本块，删胶囊走卡片菜单）；
      // 其余按键一律原生编辑，输入事件走 musicInput 复检
      // （含 URL 即解析），绝不落 split/merge。
      if (e.key === 'Enter') {
        e.preventDefault();
        dioxus.send(JSON.stringify({ op: 'musicInput', id: el.dataset.bid, text: el.innerText || '' }));
      } else if (e.key === 'Backspace') {
        const c = caretInfo(el);
        if (c.collapsed && c.offset === 0) {
          e.preventDefault();
          dioxus.send(JSON.stringify({ op: 'musicFocusPrev', id: el.dataset.bid }));
        }
      } else if (e.key === 'Delete') {
        // 块末前向删除（K4 镜像）：只把焦点移到下一可
        // 编辑块块首、胶囊保留，绝不落 merge。
        const c = caretInfo(el);
        if (c.collapsed && textAfterCaret(el) === '') {
          e.preventDefault();
          dioxus.send(JSON.stringify({ op: 'musicFocusNext', id: el.dataset.bid }));
        }
      }
      return;
    }
    if (el.dataset.btype === 'codeBlock' || el.dataset.btype === 'mdsrc') {
      // md 源码/代码块（编辑态审计 B11）：段首退格要能合并/删块
      //（与普通段一致），不能被「直接放行原生」吞掉——原生在
      // 块首无前文可删只会无操作。回车分界：codeBlock 真型块
      // 恒块内换行（存量形态、不入双态）；mdsrc 走双态分界单
      // 点 mdEnterKey（提交/续项，newline 路由不拦截、由本臂
      // return 时放行原生续行）。
      if (el.dataset.btype === 'mdsrc' && e.key === 'Enter') {
        mdEnterKey(el, e.shiftKey, 'keydown', e);
        return;
      }
      if (e.key === 'Backspace') {
        const c = caretInfo(el);
        if (c.collapsed && c.offset === 0) {
          e.preventDefault();
          const esc = (el.innerText || '')
            .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
            .replace(/\n/g, '<br>');
          dioxus.send(JSON.stringify({ op: 'merge', id: el.dataset.bid, html: esc }));
        }
      }
      if (e.key === 'Delete') {
        // 块末前向删除同理（B-05）：原生在块末无后文
        // 可删只会无操作，须在此发 mergeForward。
        const c = caretInfo(el);
        if (c.collapsed && textAfterCaret(el) === '') {
          e.preventDefault();
          const esc = (el.innerText || '')
            .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
            .replace(/\n/g, '<br>');
          dioxus.send(JSON.stringify({ op: 'mergeForward', id: el.dataset.bid, html: esc }));
        }
      }
      return;
    }
    if (e.key === 'Enter') {
      e.preventDefault();
      if (e.shiftKey) {
        // Shift+Enter = 块内软换行（原版口径）：插入 <br> 后把
        // 本块 HTML 同步进模型（\n 落文本，见 core 的 Br 处理）
        document.execCommand('insertLineBreak');
        dioxus.send(JSON.stringify({ op: 'pasteSync', id: el.dataset.bid, html: el.innerHTML }));
        return;
      }
      const c = caretInfo(el);
      dioxus.send(JSON.stringify({ op: 'split', id: el.dataset.bid, before: c.beforeHtml, after: c.afterHtml }));
    } else if (e.key === 'Backspace') {
      const c = caretInfo(el);
      if (c.collapsed && c.offset === 0) {
        e.preventDefault();
        dioxus.send(JSON.stringify({ op: 'merge', id: el.dataset.bid, html: el.innerHTML }));
      }
    } else if (e.key === 'Delete') {
      // 块末前向删除并块（B-05，与段首退格对称）：
      // 折叠光标且其后无文才发 mergeForward；块内
      // 有后文时放行原生删下一字。
      const c = caretInfo(el);
      if (c.collapsed && textAfterCaret(el) === '') {
        e.preventDefault();
        dioxus.send(JSON.stringify({ op: 'mergeForward', id: el.dataset.bid, html: el.innerHTML }));
      }
    }
  });

  // 实时高亮（realtimeHighlight 事件包元素路）已退役
  // （web-editor-text-run S1）：==高亮== 与 #标签胶囊改
  // 由 core 派生涂装单点产出——inputSync 落模型后 Rust
  // 经 __mnPaint 回推涂装版 HTML，成形不再依赖 input
  // 事件时机；本桥不再就地包任何行内元素。

  // 标题编辑会话已整段迁至 Rust 侧 TitleController
  // （title_controller.rs，web-sys 直注监听）：桥不再持有
  // 任何标题状态/监听，标题输入事件在本桥 input 处理里经
  // editableOf 落空（无 data-bid）自然跳过。

  // 打字增量同步（批 4 B-4，与原版 handleEditorInput 的
  // 80ms 防抖落模型同构）：processInput 每次调用把该块标
  // 脏并重置全编辑器单例防抖，停顿 80ms 后只把脏块的当前
  // innerHTML 以 inputSync 增量 map 发出（Rust 侧落真 doc
  // 信号 + coalesce 合并压栈，doc 派生随之即时刷新）。增
  // 量而非全量：未动块不经 apply_sync_map 重解析（其对 md
  // 相关块的归一非幂等前科，少碰即少风险）。不预置基线：
  // 只发真打过字的块；发火时块已不存在或已转源码态则跳
  // 过（排除口径同 collectSync）；结构 op / 撤销自带全量
  // sync 对齐模型，脏块迟发只会恒等 no-op。
  const inputDirty = new Set();
  let inputSyncTimer = null;
  // 待发尾巴的卸载保险丝（批 4 链尾产品红根治）：整页卸
  // 载（刷新/导航/关页）时消息通道与异步落盘都赶不上卸
  // 载，最后 <80ms 的键入只能同步落 localStorage，等下
  // 次启动 / 打开备忘时由 Rust 侧 recover_pending_input
  // 按块 id 落回模型并落盘（editor.rs，键名/格式两端同
  // 约定：{bid: innerHTML} 的 JSON 对象）。
  const PENDING_INPUT_KEY = 'moment_pending_input_v1';
  function collectInputSyncMap() {
    const map = {};
    inputDirty.forEach((dbid) => {
      const cur = root.querySelector('[data-bid="' + dbid + '"]');
      if (!cur) return;
      if (cur.dataset.btype === 'mdsrc') return;
      if (cur.dataset.btype === 'musicInput') return;
      // 组字段落延后与 collectSync 同口径（S2 陷阱 1）。
      if (composing && composingBid && dbid === composingBid) return;
      map[dbid] = cur.innerHTML;
    });
    return map;
  }
  // 保险丝按块 id 分条持有（多篇备忘可各存其尾）：本代
  // 只动自己脏块的条目——送达即摘除、暂存即合并，他篇
  // 条目原样保留，等其本篇打开 / 下次启动时恢复。
  function dropStashedBids(bids) {
    try {
      const raw = localStorage.getItem(PENDING_INPUT_KEY);
      if (!raw) return;
      const stash = JSON.parse(raw) || {};
      let changed = false;
      for (const b of bids) {
        if (b in stash) { delete stash[b]; changed = true; }
      }
      if (!changed) return;
      if (Object.keys(stash).length) {
        localStorage.setItem(PENDING_INPUT_KEY, JSON.stringify(stash));
      } else {
        localStorage.removeItem(PENDING_INPUT_KEY);
      }
    } catch (_) {}
  }
  function flushInputSync() {
    if (inputSyncTimer) clearTimeout(inputSyncTimer);
    inputSyncTimer = null;
    if (!inputDirty.size) return;
    const bids = [...inputDirty];
    const map = collectInputSyncMap();
    inputDirty.clear();
    // 正常通道已送达（含元素已消失的删除尾）：本代条目
    // 同步作废，防下次恢复旧尾巴
    dropStashedBids(bids);
    if (Object.keys(map).length) {
      dioxus.send(JSON.stringify({ op: 'inputSync', map }));
    }
  }
  function stashPendingInput() {
    if (!inputDirty.size) return;
    const map = collectInputSyncMap();
    try {
      let stash = {};
      try { stash = JSON.parse(localStorage.getItem(PENDING_INPUT_KEY) || '{}') || {}; } catch (_) {}
      inputDirty.forEach((dbid) => {
        if (dbid in map) stash[dbid] = map[dbid];
        else delete stash[dbid];
      });
      if (Object.keys(stash).length) {
        localStorage.setItem(PENDING_INPUT_KEY, JSON.stringify(stash));
      } else {
        localStorage.removeItem(PENDING_INPUT_KEY);
      }
    } catch (_) {}
  }
  bridgeDisposers.push(() => {
    // 桥拆除时仍有未发尾巴 → 落保险丝（go_back 已先行
    // __mnSyncAll 全量落盘，此处同内容重写无害，恢复时
    // apply 恒等）。
    stashPendingInput();
    if (inputSyncTimer) clearTimeout(inputSyncTimer);
    inputSyncTimer = null;
    inputDirty.clear();
  });
  // 离页保险丝：pagehide 是整页卸载的同步最后时机；
  // hidden 同写一份（部分浏览器卸载前只给
  // visibilitychange，且移动端切后台后页面可能被回收、
  // 不再给 pagehide）。
  onGlobal(window, 'pagehide', stashPendingInput);
  onGlobal(document, 'visibilitychange', () => {
    if (document.visibilityState === 'hidden') stashPendingInput();
  });
  function scheduleInputSync(el) {
    const bid = el.dataset.bid;
    if (!bid) return;
    inputDirty.add(bid);
    if (inputSyncTimer) clearTimeout(inputSyncTimer);
    inputSyncTimer = setTimeout(flushInputSync, 80);
  }

  root.addEventListener('input', (e) => {
    resetArrowGoal();
    const el = editableOf(e);
    if (!el) return;
    // 陈旧组字标志自愈：input 事件 isComposing=false 而
    // 桥标志 true = compositionend 已丢，复位后照常同步
    // （旧口径在此吞掉全部后续输入同步）。
    if (composing && e.isComposing === false) resetComposing('input-stale', el.dataset.bid);
    if (composing) return;
    processInput(el);
  });

  // 输入管线本体（批 1 B-11 起具名化）：input 监听与组字
  // 结束重放共用同一入口。先走 B-9 错位粘贴回收（命中即
  // 还原该块并转交胶囊、跳过常规管线，与原版 resolve 后
  // return 同口径），其余分支与原监听同序。
  // 斜杠令牌侦测单点（普通段与 MD 源码段共用，双态
  // 套用批 §2.8③ 起 mdsrc 同路）：触发面（斜杠审计
  // S2，原版 token 模型）——光标之前最后一个 '/' 起、
  // 到光标为止不含空白，即为斜杠令牌，块内任意位置
  // 可触发、不限块首；锚点用光标 rect 而非块 rect
  // （长块里面板要贴着光标，不是贴着块底）。触发抑
  // 制（批 1 D-1，原版 use-slash 口径）：含当前 '/'
  // 的非空白 token（剥前导括号引号）以 http(s)://
  // 或 www. 开头时，该 '/' 是手打 URL 的一部分、不
  // 是命令触发；查询超过 30 字同样不触发。
  function slashDetect(el) {
    // 真实打字上下文恒清入口③的无令牌标记（防残留
    // 标记压掉真令牌的剥离）。
    delete el.dataset.slashNone;
    const t = (el.innerText || '').replace(/\n$/, '');
    const panel = document.getElementById('slash-panel');
    const c = caretInfo(el);
    const before = t.slice(0, c.offset);
    const slashAt = before.lastIndexOf('/');
    const query = slashAt >= 0 ? before.slice(slashAt + 1) : null;
    let urlToken = false;
    if (slashAt >= 0) {
      const tokMatch = before.slice(0, slashAt + 1).match(/\S+$/);
      const tok = tokMatch ? tokMatch[0].replace(/^[([{<"'"‘]+/, '') : '';
      urlToken = /^(?:https?:\/\/|www\.)\S*$/i.test(tok);
    }
    if (query !== null && !/\s/.test(query) && query.length <= 30 && !urlToken) {
      el.dataset.slashPos = String(slashAt);
      el.dataset.slashLen = String(query.length + 1);
      const a = slashCaretAnchor(el);
      slashFollowBid = el.dataset.bid;
      slashFollowLast = a;
      dioxus.send(JSON.stringify({ op: 'slash', id: el.dataset.bid, filter: query, x: a.x, y: a.y, b: a.b }));
      // 面板入树触发 Dioxus 重渲时，mdsrc 可能短暂失焦并
      // 落到邻接 .run-host；后续过滤词打进错块、面板被关
      // （MB-C「编辑态内打 / 开菜单」失败根因）。双 rAF 等
      // 重渲落定后夺回令牌末光标。
      const keepBid = el.dataset.bid;
      const keepOff = slashAt + 1 + query.length;
      requestAnimationFrame(() => {
        requestAnimationFrame(() => {
          const cur = root.querySelector('[data-bid="' + keepBid + '"]');
          if (!cur || document.activeElement === cur) return;
          if (typeof window.__mnFocus === 'function') window.__mnFocus(keepBid, keepOff);
          else cur.focus();
        });
      });
    } else if (panel) {
      delete el.dataset.slashPos;
      dioxus.send(JSON.stringify({ op: 'slashClose' }));
    }
  }

  function processInput(el) {
    if (musicPasteRecover(el)) return;
    if (el.dataset.btype === 'mdsrc') {
      dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: el.innerText || '' }));
      // 编辑态内再套用（双态套用批 §2.8③）：源码块
      // 内打 / 同开斜杠菜单——换项经 op_convert 的
      // strip-then-wrap 换骨架、paragraph 脱骨架、
      // 行内命令走字面标记包裹（keydown 面板分支与
      // __mnInlineSrc 分流）。
      slashDetect(el);
      return;
    }
    if (el.dataset.btype === 'musicInput') {
      // 音乐输入胶囊：文本只作待解析 URL 复检，绝不进斜杠
      // 检测（URL 里的 '/' 会误触面板）也不落模型
      dioxus.send(JSON.stringify({ op: 'musicInput', id: el.dataset.bid, text: el.innerText || '' }));
      return;
    }
    // 批 4 B-4：自此以下分支（代码块早退 / 常规打字）全
    // 部纳入打字增量同步调度——标脏 + 80ms 防抖，停顿后
    // 落模型。mdsrc（逐键 mdText）与 musicInput（不落模
    // 型）已在上方各自通道返回，不经此点。高亮/胶囊成形
    // 自 S1 起由落模型后的派生重涂承担（__mnPaint），本
    // 处不再有事件成形分支。
    scheduleInputSync(el);
    if (el.dataset.btype === 'codeBlock') return;
    slashDetect(el);
    // 智能前缀不在桥侧单独触发（批 4 笔 3 清理）：打字已
    // 由上方 scheduleInputSync 以同一 80ms 防抖落模型，
    // Rust 侧在 inputSync 消息尾以 apply_smart_prefix 扫
    // 全文转换（与原版「落模型后同尾扫前缀」同构，面板/
    // 链接表单守卫在 Rust 侧）。旧桥侧模式门控 pasteSync
    // 防抖与之同内容重复，已删。
  }

  root.addEventListener('focusin', (e) => {
    const el = editableOf(e);
    if (el) {
      // 游程段落的 focusin 只到宿主、活动段由光标段跟踪
      // 器发 focusBlock（陷阱 3）；本监听只接管自带宿主
      // 的块（hostOf(el) === el：codeBlock/mdsrc/胶囊）。
      if (hostOf(el) !== el) return;
      lastFocusBid = el.dataset.bid;
      dioxus.send(JSON.stringify({ op: 'focusBlock', id: el.dataset.bid }));
    }
  });

  // 最近一次指针是否落在编辑区内（S8 判定用）：分块架构下
  // 点原子块会让焦点落到 body，单看 activeElement 分不清
  // 「还在编辑区里点按」与「点外面收键盘」；原版单宿主靠焦
  // 点包含关系区分，这里用最近指针位置合成同一判定。
  let lastPointerInEditor = 0;
  root.addEventListener('pointerdown', (e) => {
    resetArrowGoal();
    lastPointerInEditor = e.target && e.target.closest && e.target.closest('.editor-body, .editor-title-dock') ? Date.now() : 0;
    // 点原子块同样刷新「最近聚焦」标记（B-9 engaged 判定用：
    // 点别的块即解除音乐胶囊的 engaged，与原版点击清
    // activeMusicInputId 同口径；点胶囊本尊经其 blk-wrap
    // 刷新为胶囊自身 bid，与 focusin 的落值一致、engaged
    // 不解除）。
    const wrap = e.target && e.target.closest ? e.target.closest('.blk-wrap') : null;
    if (wrap) lastFocusBid = wrap.getAttribute('data-wrapbid');
  }, true);

  root.addEventListener('focusout', (e) => {
    let el = editableOf(e);
    if (!el && caretBid && e.target && e.target.closest && e.target.closest('[contenteditable]')) {
      // 宿主失焦且选区已撤（部分 WebKit blur 后选区即空，
      // editableOf 无从解析）：离焦段 = 跟踪器记的光标段，
      // blurBlock 与下方失焦回顶判定以它为准（陷阱 3 的
      // 失焦侧）。
      el = root.querySelector('[data-bid="' + caretBid + '"]');
      if (el) mnNote('focus host-focusout bid=' + caretBid);
    }
    if (el) {
      if (el.dataset.bid === caretBid) caretBid = null;
      // 结构性卸载不算用户失焦（批七修复线，与下方回顶判
      // 定同口径整段对齐）：宿主/块被重渲染替换时浏览器对
      // 脱离文档的节点补发 focusout，若照发 blurBlock 会把
      // active_edit 误清——焦点存续由落点守卫
      // （__mnFocusAtMount）与随后的 focusBlock 记账，不靠
      // 这次伪失焦。判据 = 事件目标已不在文档内（真失焦时
      // 目标恒在文档内、blur 先于任何结构变更发生）。
      // 组字标志随失焦强制复位（iOS 失焦可能不补发
      // compositionend，卡 true 会吞后续全链）。
      resetComposing('focusout', el.dataset.bid);
      // AL-5 改判（用户 2026-12-07）：焦点转移即提交。
      // 桥侧判定面：relatedTarget 明确落不同 bid / 他块
      // md-hit / 离开编辑面（null、标题 input 等）→ 提
      // 交原 mdsrc 块；同块内移动、斜杠面板/工具栏
      // （.md-apply-bar）交互不提交；落游程宿主
      // （relatedTarget 无 bid 的 contenteditable）时桥
      // 判不出目标段， defer 给 Rust focusBlock 臂按新
      // 焦点 bid 兜底（面板开着时该臂有守卫，见
      // dispatch.rs）。结构性卸载（目标已脱离文档）不
      // 算用户失焦、不提交。mdCommit 自行 blur 以
      // mdCommitting 标记防重复提交。
      if (!document.contains(e.target)) {
        mnNote('focus focusout structural-skip bid=' + el.dataset.bid);
      } else {
        dioxus.send(JSON.stringify({ op: 'blurBlock', id: el.dataset.bid }));
        if (el.dataset.btype === 'mdsrc' && !mdCommitting.has(el.dataset.bid)) {
          const rt = e.relatedTarget;
          const inPanel = rt && rt.closest && rt.closest('#slash-panel, .md-apply-bar, [role="toolbar"]');
          const rtBidEl = rt && rt.closest ? rt.closest('[data-bid]') : null;
          const rtHit = rt && rt.closest ? rt.closest('.md-hit') : null;
          const rtHitBids = rtHit ? (rtHit.dataset.bids || '').split(',') : [];
          const panelOpenForEl = !!document.getElementById('slash-panel')
            && slashFollowBid === el.dataset.bid;
          let verdict = null;
          if (inPanel) verdict = 'keep-panel-toolbar';
          else if (rtBidEl && rtBidEl.dataset.bid === el.dataset.bid) verdict = 'keep-same-block';
          else if (rtHitBids.includes(el.dataset.bid)) verdict = 'keep-same-block';
          // 落他块 md-hit：不先行提交——点击进入单点
          // （enter_md_source）以 MdEdit 单槽移交完成原
          // 块转渲染；先行 mdDone 会重渲摘掉 click 目
          // 标节点、进入动作丢失（单槽移交探针实证）。
          else if (rtHit) verdict = 'keep-slot-transfer';
          else if (rtBidEl) verdict = 'commit-other-block';
          else if (!rt && panelOpenForEl) verdict = 'keep-panel-transient';
          else if (!rt) verdict = 'commit-leave';
          else if (rt.closest && rt.closest('[contenteditable]')) verdict = 'defer-host';
          else verdict = 'commit-leave';
          const verdictWhy = {
            'keep-panel-toolbar': '焦点进斜杠面板/工具栏、不提交',
            'keep-same-block': '同块内移动、不提交',
            'keep-panel-transient': '面板开着的瞬时失焦、不提交',
            'keep-slot-transfer': '焦点落他块渲染热区、单槽移交由点击进入完成、不先行提交',
            'commit-other-block': '焦点落他块、提交原块',
            'commit-leave': '焦点离开编辑面、提交原块',
            'defer-host': '落游程宿主、桥判不出目标段、交 Rust focusBlock 兜底判定',
          }[verdict] || verdict;
          mdNote('md链 focusout → 判定 ' + verdict + '（' + verdictWhy + '）'
            + ' bid=' + el.dataset.bid + ' rtBid=' + (rtBidEl ? rtBidEl.dataset.bid : '-'));
          if (verdict === 'commit-leave') {
            // relatedTarget 为空含瞬时重挂载失焦（单槽
            // 移交后新 mdsrc 挂载即 blur 的实证）：延后
            // 复核，焦点回到本块则取消提交，真离开才提
            // 交。明确落他块（commit-other-block）不延后。
            const leaveBid = el.dataset.bid;
            setTimeout(() => {
              const cur = root.querySelector('[data-bid="' + leaveBid + '"]');
              if (!cur || cur.dataset.btype !== 'mdsrc' || mdCommitting.has(leaveBid)) return;
              const ae = document.activeElement;
              const sel = window.getSelection();
              const anchorIn = sel && sel.anchorNode && cur.contains(sel.anchorNode);
              if (ae === cur || anchorIn) {
                mdNote('md链 focusout 延后复核 → 焦点已回本块、取消提交 bid=' + leaveBid);
                return;
              }
              mdNote('md链 focusout 延后复核 → 焦点确已离开、提交原块 bid=' + leaveBid);
              mdCommit(cur, 'focus-transfer-leave');
            }, 150);
          } else if (verdict.startsWith('commit')) mdCommit(el, 'focus-transfer');
        }
      }
      // 失焦回顶（滚动审计 S8，原版 use-editor-dom.js:425-450）：
      // 焦点真正离开编辑区（不在正文、不在标题坞、也不是刚
      // 点了编辑区内的原子块）时 scrollTo(0,0) 回顶，并以
      // 80ms × 6 次重发 forceTop 压住 iOS 的异步滚动恢复
      // （原版同机制：scrollTo 一次 + setEditorScrolled(false)
      // 重试六次；标题重新获焦即停）。
      requestAnimationFrame(() => {
        // 结构性卸载（块被重渲染替换，如音乐胶囊解析后换成
        // 骨架）不是用户失焦：节点已脱离文档时不回顶，否则
        // 骨架期会被 forceTop 拽着滚。
        if (!document.contains(el)) return;
        const active = document.activeElement;
        if (active && active.closest && (active.closest('.editor-body') || active.closest('.editor-title-dock'))) return;
        if (Date.now() - lastPointerInEditor < 500) return;
        // 回顶是应用编排滚动、不是用户滚动：先给滚动订阅打
        // 标（__mnProgScroll 窗口内的上报带 prog 标记），免
        // Rust 侧「滚动即关菜单」把刚打开的菜单（fab 点按正
        // 是失焦来源）或在飞的菜单→底表链误关——BgSheet 挂
        // 载丢失的确诊与口径见 diagnose_bgsheet_after_att.md。
        // 窗口 600ms 覆盖滚动事件派发与平滑滚动尾流；窗口级
        // 编排滚动今后新增时同打此标。
        window.__mnProgScroll = { y: 0, until: Date.now() + 600 };
        if (window.visualViewport) window.scrollTo(0, 0);
        dioxus.send(JSON.stringify({ op: 'forceTop' }));
        let retries = 0;
        const force = () => {
          const cur = document.activeElement;
          if (cur && cur.closest && (cur.closest('.editor-body') || cur.closest('.editor-title-dock'))) return;
          dioxus.send(JSON.stringify({ op: 'forceTop' }));
          retries++;
          if (retries < 6) setTimeout(force, 80);
        };
        setTimeout(force, 80);
      });
    }
  });

  // 画布空白点按落焦（原版 .editor-body 单一 contentEditable
  // 宿主的原生落焦在分块架构下的等价路由）：原版点在 body
  // 本体（未命中任何块）时，浏览器把光标放到最近文本位——
  // 正文下方空白即最后一个块的末尾（空备忘即唯一空段、亦
  // 即首行；双栏独立模式下每栏各自成宿主、同理按栏落焦）。
  // 分块架构下 body/栏本体不是可编辑元素，这类点击原本无
  // 人接管成死区（实测：空备忘只有首行约 28px 可点、body
  // 盒内其余空白与有内容备忘文末下方空白点按皆无落焦）。
  // 路由口径：命中 body/栏本体，且点位在该栏最后一个单元
  // 的顶边之下（尾部空白区；块间空隙在末单元顶边之上、不
  // 干预）→ 聚焦该栏最后一个可编辑文本单元、光标落其末
  // 尾（文末尾随空段恒物化，落点即其 0 位）。栏内无可编
  // 辑单元时回退全 doc 最后一个可编辑单元（空备忘点在空
  // 右栏区域也落首段）。命中任何块（wrap/[data-bid]）一
  // 律不走本路由，由调用点守卫。
  // 触发时机（真机定案后重构）：v1 仅在 click 阶段触发，
  // 真机失效——iOS 的 click 是 touchend 后合成的兼容事
  // 件、非可信用户激活，click 阶段的编程式 focus/选区不
  // 带键盘（路由触发与目标经 Diag 证实无误，失效在执行
  // 时机）。现行主路前移到 pointerup 手势内同步执行（真
  // 实手势事件，与选区点按手势内同步聚焦同款约束）：
  // pointerdown 捕获记画布点按，pointerup 同指针位移
  // ≤10px 即路由；pointerdown 本身不落焦（按下时点按/滚
  // 动/长按意图未定，免污染按压状态机判据）。click 降为
  // 兜底（无 Pointer Events 的环境与键盘/程序化 click），
  // 主路已落焦的点按在 1s/≤2px 内去重跳过。滚动手势位
  // 移超阈或经 pointercancel 清记录，均不触发；长按拾起
  // 走 pointerdown 链，其按下点在块内、本就不记画布点按。
  // 关键区分：跨段拖拽选区（及一切起于块内的拖拽）在异元
  // 素上释放时，click 的 target 是共同祖先 body 本体——与
  // 真空白点按同形。故路由另以两道守卫定性：手势起点必须
  // 同在画布本体（按下点不在任何块内），且 click 时刻原
  // 生选区已收拢（真点按落下时浏览器先收拢选区；拖拽选
  // 区未收拢则不是点按）。缺一即不是空白点按，不路由
  // （B-8 回归实证：无此守卫时拖拽收尾的 click 会把选区
  // 拽塌到文末）。
  // 落焦区域扩展（用户 2026-11-23 新规，覆盖原先与原版一
  // 致的盒边界）：受理区域从 .editor-body 盒扩为头部以下
  // 全屏——.detail 背景区（body 盒外的 .editor-pad/.detail
  // 本体、反链区背景）点按同走本路由：同一 canvasTap 记
  // 录、同一位移与选区守卫、同一目标解析（背景落点以点
  // 位 X 在 body 各栏间解析 scope，与点在 body 本体同分
  // 支；落点按 below-mid 改判（2026-12-07）：块下方空白
  // → 下一单元行首、无下一单元 → 文末新建段，末块已是
  // 空文本块则只聚焦它防堆积）。头部区域
  // （标题胶囊坞所在的上部）排除：坞是 .detail 的兄弟、
  // fixed 且 pointer-events:none，点头部带穿透落到
  // .editor-pad、落点元素判不出头部，故以坞下缘为几何边
  // 界在 pointerdown 守（地标 = .editor-title-dock 下
  // 缘）。背景区来源记入 below 决策行 via=detailbg 与画
  // 布口径区分（兜底 canvasFocus 路径仍记 canvas focus
  // -> {bid} (detailbg)）。
  let canvasPressOnCanvas = false;
  let canvasPressDetailBg = false;
  // 背景区落点判定：target 在 .detail 内且不在
  // .editor-body 内（body/栏本体走画布口径）、不命中任何
  // 块（[data-bid]/.blk-wrap）与交互元素（button/a/
  // input/textarea/select/label/contenteditable——反链条
  // 目是真 button 归此排除；斜杠面板单独排除），即点在
  // 背景层本身。头部排除不在此判定内，由 pointerdown 的
  // 几何边界单独守。
  function isDetailBgTarget(t) {
    return !!t && !!t.closest
      && !!t.closest('.detail')
      && !t.closest('.editor-body')
      && !t.closest('[data-bid]') && !t.closest('.blk-wrap')
      && !t.closest('button, a, input, textarea, select, label, [contenteditable="true"]')
      && !t.closest('#slash-panel');
  }
  // 手势内落焦的点按记录：canvasTap 记画布本体按下的主指
  // 针与按下坐标，pointerup 主路据此在手势内同步落焦；
  // canvasTapDone 记主路已落焦的点位与时刻，供紧随其后
  // 的合成 click 兜底去重。
  // canvasEcho 是触摸手势的兼容回声抑制记录：触摸点按在
  // pointerup 之后还有 touchend，浏览器据未取消的
  // touchend 生成兼容 mousedown/mouseup/click——其中
  // mousedown 的默认动作（焦点移向按下点）会把主路刚落
  // 进可编辑单元的焦点 blur 掉、选区随之塌陷（box 微探
  // 针 trace 实证：focusin 于 pointerup 内发生、选区在
  // 兼容 mousedown 后 focusout 丢失；鼠标手势的真
  // mousedown 在 pointerup 之前、合成 PointerEvent 无
  // 回声，均不受此病）。故主路对触摸落焦成功时武装本记
  // 录，由紧随其后同手势的 touchend 取消（见下方监听），
  // 从源头掐断整串回声：该手势已被指针路径完整处理，
  // click 兜底对触摸点按不再到达（去重逻辑保留给鼠标与
  // 程序化 click）。记录一次性：命中/取消/新按下即清。
  let canvasTap = null;
  let canvasTapDone = null;
  let canvasEcho = null;
  root.addEventListener('pointerdown', (e) => {
    const t = e.target;
    canvasPressOnCanvas = !!t && !!t.closest
      && !t.closest('[data-bid]') && !t.closest('.blk-wrap')
      && (t.classList && (t.classList.contains('editor-body')
          || t.classList.contains('editor-column')
          || t.classList.contains('editor-pad')));
    canvasPressDetailBg = false;
    if (!canvasPressOnCanvas && isDetailBgTarget(t)) {
      // 头部排除（几何口径）：头部坞 .editor-title-dock 是
      // .detail 的兄弟节点、position:fixed 且 pointer-
      // events:none，点头部带会穿透落到 .editor-pad 上、
      // 落点元素判不出头部——以坞的下缘为界（坞缺失时以
      // body 顶边为界、再缺失则不受理），按下点在界线之
      // 上不记背景点按。
      const dock = root.querySelector('.editor-title-dock');
      const bodyEl = root.querySelector('.editor-body');
      const boundary = dock ? dock.getBoundingClientRect().bottom
        : (bodyEl ? bodyEl.getBoundingClientRect().top : Infinity);
      canvasPressDetailBg = e.clientY >= boundary;
    }
    canvasTap = null;
    canvasEcho = null;
    if ((canvasPressOnCanvas || canvasPressDetailBg)
      && (e.isPrimary === undefined || e.isPrimary)
      && (e.pointerType !== 'mouse' || e.button === 0)) {
      canvasTap = { id: e.pointerId, x: e.clientX, y: e.clientY };
    }
  }, true);
  // AL-7：单元下方空白 → 下一单元行首。渲染态 MD 块与
  // 普通块统一（2026-12-07 实测修正）。
  //
  // 旧口径只认 .md-hit：普通段落（run-host）下缘点击落
  // 空，canvasFocusRoute 末尾 return false，浏览器默认
  // 把焦点清到 body（实测 act=BODY、anchor 无 data-bid
  // 祖先、off=9）。用户侧表现为「点正文空白，光标没了」。
  // 现按「顶层单元」统一解析：md-hit（data-bids）与承载
  // data-bid 的 run-host 同权，落点复用 focusBlock +
  // __mnFocus(AtMount) / insertPara after。
  function unitEls(scope) {
    const host = scope || root.querySelector('.editor-body');
    if (!host) return [];
    const out = [];
    for (const el of Array.from(host.children)) {
      if (el.nodeType !== 1) continue;
      if (el.classList.contains('md-hit')
          || el.hasAttribute('data-bid')
          || el.querySelector('[data-bid]')) out.push(el);
    }
    return out;
  }
  // 命名须与拖拽引擎的 unitBids 区分：同名 function 声明
  // 同作用域后者覆盖前者（hoisting），below 落点曾因此
  // 实际跑的是拖拽版（run-host 只取首 bid），点文末空白
  // 锚到宿主首段、焦点落已存在的第二段而非新建段
  // （probe_canvas_focus 存量红 36 定因之一，2026-12-07）。
  function gapUnitBids(unit) {
    if (!unit || !unit.getAttribute) return [];
    const raw = unit.getAttribute('data-bids')
      || unit.getAttribute('data-bid') || '';
    if (raw) {
      return raw.split(',').map((s) => s.trim()).filter(Boolean);
    }
    // 一个 run-host 可承载多段（同一宿主的连续行），须取
    // 全部——fromBid 用末个，否则 insertPara 会锚到宿主首
    // 段、把焦点打到已存在的段而非新建。
    return Array.from(unit.querySelectorAll('[data-bid]'))
      .map((e) => e.getAttribute('data-bid'))
      .filter(Boolean);
  }
  function unitNext(unit) {
    if (!unit || !unit.parentElement) return null;
    const list = unitEls(unit.parentElement);
    const i = list.indexOf(unit);
    return i >= 0 && i + 1 < list.length ? list[i + 1] : null;
  }
  function focusBidHead(bid) {
    dioxus.send(JSON.stringify({ op: 'focusBlock', id: bid }));
    if (typeof window.__mnFocusAtMount === 'function') window.__mnFocusAtMount(bid, 0);
    else if (typeof window.__mnFocus === 'function') window.__mnFocus(bid, 0);
  }
  // via 记落点来源（canvas/detailbg/mdhit）：below 路由
  // 不再走 canvasFocus op，来源只剩本决策行可读；mdNote
  // 带 seq 防同串去重吞重复决策（恰 +1 的去重判据靠它）。
  function focusBelowUnit(unit, via) {
    const bids = gapUnitBids(unit);
    const fromBid = bids.length ? bids[bids.length - 1] : null;
    if (!fromBid) return false;
    const next = unitNext(unit);
    if (next) {
      const nb = gapUnitBids(next);
      const atomic = !!(next.closest('.atomic')
          || (next.classList.contains('blk-wrap')
              && !next.isContentEditable));
      if (!atomic && nb.length) {
        focusBidHead(nb[0]);
        mdNote('md below ' + fromBid + ' -> ' + nb[0] + ' via=' + (via || 'canvas'));
        return true;
      }
      // 下一单元无文本面（卡片等原子块）：卡后插段（对齐 iOS trailing）
      dioxus.send(JSON.stringify({ op: 'insertPara', id: fromBid, where: 'after', kind: 'card' }));
      mdNote('md below ' + fromBid + ' -> new (before atomic) via=' + (via || 'canvas'));
      return true;
    }
    // 无下一单元：锚块已是空文本块时只聚焦锚块防空段堆
    // 积（iOS focusHotZone 同口径）。判据先认 DOM 所见：
    // 打字后退格删空的同步回模型有滞后，只认模型会在
    // 「删空后立刻点下方」误判非空而新建（探针实测）；
    // DOM 无锚元素（md-hit 渲染态）时交 Rust insertPara
    // 臂以模型判据兜底（dispatch 同守卫）。
    const anchorEl = root.querySelector('[data-bid="' + fromBid + '"]');
    const anchorType = anchorEl && anchorEl.getAttribute('data-btype');
    if (anchorEl
      && ['paragraph', 'heading', 'quote', 'todo'].indexOf(anchorType) >= 0
      && (anchorEl.innerText || '').replace(/\u00a0/g, ' ').trim() === '') {
      focusBidHead(fromBid);
      mdNote('md below ' + fromBid + ' -> ' + fromBid + ' (empty) via=' + (via || 'canvas'));
      return true;
    }
    dioxus.send(JSON.stringify({ op: 'insertPara', id: fromBid, where: 'after' }));
    mdNote('md below ' + fromBid + ' -> insertPara via=' + (via || 'canvas'));
    return true;
  }
  function unitGapAt(scope, clientY) {
    if (!scope) return null;
    const units = unitEls(scope);
    let best = null;
    let bestBottom = -Infinity;
    for (const u of units) {
      const r = u.getBoundingClientRect();
      if (r.height <= 0) continue;
      if (r.bottom <= clientY + 0.5 && r.bottom > bestBottom) {
        best = u;
        bestBottom = r.bottom;
      }
    }
    if (!best) return null;
    const next = unitNext(best);
    if (next) {
      const nt = next.getBoundingClientRect().top;
      if (clientY >= nt - 0.5) return null;
    }
    return best;
  }
  function canvasFocusRoute(e) {
    if (!canvasPressOnCanvas && !canvasPressDetailBg) return false;
    const selNow = window.getSelection();
    if (selNow && selNow.rangeCount && !selNow.isCollapsed) return false;
    const body = root.querySelector('.editor-body');
    if (!body) return false;
    const t = e.target;
    const viaDetailBg = isDetailBgTarget(t);
    // 末块下方空白落在 .editor-pad（body 的外层 padding 带），
    // 不含 .editor-body/.editor-column——2026-12-07 实测：
    // 该点位早退导致「末块下缘点击不新建段、焦点落回末块首」。
    const onPad = !!(t.classList && t.classList.contains('editor-pad'));
    let scope = null;
    if (t === body || viaDetailBg || onPad) {
      const cols = Array.from(body.querySelectorAll(':scope > .editor-column'));
      if (!cols.length) {
        scope = body;
      } else {
        scope = cols.find((c) => {
          const r = c.getBoundingClientRect();
          return e.clientX >= r.left && e.clientX <= r.right;
        }) || null;
        if (!scope) {
          // 横向落在栏间/栏外：取水平距离最近的栏
          let bestD = Infinity;
          for (const c of cols) {
            const r = c.getBoundingClientRect();
            const d = e.clientX < r.left ? r.left - e.clientX : e.clientX - r.right;
            if (d < bestD) { bestD = d; scope = c; }
          }
        }
      }
    } else if (t.classList && t.classList.contains('editor-column')) {
      scope = t;
    }
    if (!scope) return false;
    // AL-7 块间空白：落在某 .md-hit 底缘与下一单元顶缘之间
    // → 下方一行行首（不再误走文末末单元）。
    const gapHit = unitGapAt(scope, e.clientY);
    if (gapHit) {
      focusBelowUnit(gapHit, viaDetailBg ? 'detailbg' : 'canvas');
      return true;
    }
    let units = Array.from(scope.querySelectorAll('[data-bid]'));
    let editables = units.filter((n) => n.isContentEditable);
    if (!editables.length && scope !== body) {
      // 本栏无可编辑单元（如空备忘的空右栏）：回退全 doc
      units = Array.from(body.querySelectorAll('[data-bid]'));
      editables = units.filter((n) => n.isContentEditable);
    }
    if (!editables.length) return false;
    const lastUnit = units[units.length - 1];
    if (!lastUnit) return false;
    if (e.clientY < lastUnit.getBoundingClientRect().top) return false;
    const target = editables[editables.length - 1];
    setCaretEdge(target, true);
    dioxus.send(JSON.stringify({ op: 'canvasFocus', id: target.dataset.bid, via: viaDetailBg ? 'detailbg' : 'canvas' }));
    return true;
  }

  // AL-7：.md-hit 下半 Y 命中 → focusBelow；上半放行 Dioxus
  // enter_md_source。待办 checkbox 不归本路（进编辑/落下方
  // 均不做；另一线负责可点与 stopPropagation）。
  root.addEventListener('click', (e) => {
    const t = e.target;
    if (!t || !t.closest) return;
    const hit = t.closest('.md-hit');
    if (!hit || !root.contains(hit)) return;
    if (t.closest('input[type="checkbox"], .todo-checkbox, [role="checkbox"]')) return;
    const rect = hit.getBoundingClientRect();
    if (!(rect.height > 0)) return;
    const mid = rect.top + rect.height / 2;
    if (e.clientY <= mid) return;
    e.preventDefault();
    e.stopPropagation();
    if (typeof e.stopImmediatePropagation === 'function') e.stopImmediatePropagation();
    focusBelowUnit(hit, 'mdhit');
  }, true);

  // pointerup 主路（手势内同步落焦）：pointerdown 记下的
  // 画布点按在抬起时同指针、位移 ≤10px（与按压机触摸取
  // 消武装的 d2>100 同阈值）即判为点按，在 pointerup 事
  // 件内同步走落焦路由——落焦全程在真实手势内完成。触摸
  // 隐式指针捕获使抬起 target 恒为按下元素（body/栏本
  // 体），与路由入参形态恰合；桌面鼠标无捕获、target 为
  // 释放点元素，命中块时路由的 scope 解析自行早退。本监
  // 听注册序在按压状态机的 pointerup 清理之前，路由读取
  // 的 canvasPressOnCanvas 仍为本次手势的按下判据。
  root.addEventListener('pointerup', (e) => {
    if (!canvasTap || e.pointerId !== canvasTap.id) return;
    const tap = canvasTap;
    canvasTap = null;
    const dx = e.clientX - tap.x, dy = e.clientY - tap.y;
    if (dx * dx + dy * dy > 100) return;
    if (canvasFocusRoute(e)) {
      canvasTapDone = { x: e.clientX, y: e.clientY, t: Date.now() };
      // 触摸手势另武装回声抑制（见 canvasEcho 注释）：
      // pen 的鼠标事件与真鼠标同序（mousedown 先于
      // pointerup）、无 pointerup 后回声，不武装。
      if (e.pointerType === 'touch') {
        canvasEcho = { x: e.clientX, y: e.clientY, t: Date.now() };
      }
    }
  });

  // 兼容回声掐断（捕获相、显式非被动）：武装在场且本次
  // touchend 是同手势的收尾（活动触点归零、抬起坐标与
  // 落焦位 ≤2px、1s 内，与 click 去重同口径）时取消它——
  // 兼容 mousedown/mouseup/click 随之不生成，主路落下的
  // 焦点与选区不再被回声默认动作冲掉。未命中（滚动等其
  // 他手势的 touchend）不干预；记录在命中、过期或手势取
  // 消时清除，不跨手势残留。
  root.addEventListener('touchend', (e) => {
    if (!canvasEcho) return;
    if (Date.now() - canvasEcho.t > 1000) { canvasEcho = null; return; }
    if (e.touches && e.touches.length > 0) return;
    for (const t of e.changedTouches) {
      const ddx = t.clientX - canvasEcho.x, ddy = t.clientY - canvasEcho.y;
      if (ddx * ddx + ddy * ddy <= 4) {
        canvasEcho = null;
        e.preventDefault();
        return;
      }
    }
  }, { capture: true, passive: false });
  root.addEventListener('touchcancel', () => { canvasEcho = null; }, true);

  // 原子块点击（原版 use-editor-dom.js 的边缘区语义）：插段
  // 边带按块型分档（卡片类右 15%、附件/链接卡左右 28px，
  // 见处理内 B-13 注）；点中央 = 选中该块（块操作钮只在
  // 选中后出现）。按钮/链接/图片（开图片页）/图文文本区
  // （开面板）各自的行为优先，不发消息。
  root.addEventListener('click', (e) => {
    const t = e.target;
    if (!t || !t.closest) return;
    // 点面板外关闭斜杠面板（斜杠审计 S9，原版口径；点别的块
    // 同样关闭，不再把面板钉在旧块上）。
    const sp = document.getElementById('slash-panel');
    if (sp && !t.closest('#slash-panel')) {
      dioxus.send(JSON.stringify({ op: 'slashClose' }));
    }
    if (t.closest('button, input, label')) return;
    const wrap = t.closest('.blk-wrap');
    if (!wrap) {
      if (t.closest('[contenteditable="true"]')) {
        dioxus.send(JSON.stringify({ op: 'clearSelect' }));
      } else if (!t.closest('[data-bid]')) {
        // 画布空白点按（body/栏本体）：落焦路由（见
        // canvasFocusRoute）；命中任何块状元素（含 md 预
        // 览等无 wrap 的 [data-bid]）不走此路。此处仅为兜
        // 底：主路已在 pointerup 手势内落焦的点按，其合
        // 成 click 在 1s 内且坐标差 ≤2px 时去重跳过（免
        // Diag 双记与二次落点扰动）；未命中去重才调用
        // （无 Pointer Events 的环境、键盘/程序化 click）。
        let dup = false;
        if (canvasTapDone && Date.now() - canvasTapDone.t <= 1000) {
          const ddx = e.clientX - canvasTapDone.x, ddy = e.clientY - canvasTapDone.y;
          dup = ddx * ddx + ddy * ddy <= 4;
        }
        if (!dup) canvasFocusRoute(e);
      }
      return;
    }
    const bid = wrap.getAttribute('data-wrapbid');
    if (!bid) return;
    const r = wrap.getBoundingClientRect();
    const x = e.clientX - r.left;
    // 插段区按块型分档（批 1 B-13，原版 use-editor-dom 口径）：
    // 卡片类（imgTextCard/imageTextRow/image/gallery/
    // musicCard/divider）只有右侧 15% 插段区、无左侧区——
    // 旧实现统一 28px 时宽卡左侧误触插段、右侧 15% 区内
    // （28px 之外）又点不中；附件/链接卡类维持左右 28px；
    // 其余类型维持既有 28px 双侧口径。块型由渲染侧写在
    // blk-wrap 的 data-wtype 上。卡片右区判定先于图文文本
    // 区/可编辑区早退（原版同序：先几何区、后图区/文本
    // 区）——否则右区落在 .itc-text 上被开面板吞掉、整区
    // 失效。
    const wtype = wrap.getAttribute('data-wtype') || '';
    const CARD_TYPES = ['imgTextCard', 'imageTextRow', 'image', 'gallery', 'musicCard', 'divider'];
    const isCard = CARD_TYPES.indexOf(wtype) >= 0;
    // 画廊操作条整条即追加入口（原生 addBar 整条可点同
    // 口径）：条上点按不走右 15% 插段区，下方 gallery 分
    // 支的 .gallery-add-bar 路由接住。
    if (isCard && x > r.width * 0.85 && !t.closest('.gallery-add-bar')) {
      // kind=card 标记供 Rust 侧区分落段语义：卡片右区恒
      // 新插一段（原版「新增一行」），附件右区才是聚焦既有
      // 下一段（见 editor.rs insertPara 臂）。
      dioxus.send(JSON.stringify({ op: 'insertPara', id: bid, where: 'after', kind: 'card' }));
      return;
    }
    // 卡片编辑门禁（卡片交互专项）：带内部可编辑子区域的
    // 卡（图文卡/左图右字/图片/画廊）按编辑态分流子区域
    // 点按——非编辑态：文本区拦下开表（stopPropagation 阻
    // 断 Dioxus 委托，本处理在 #editor-root 冒泡先于委托
    // 触发）、只选中卡片（图文文本区原 clearSelect 口径就
    // 此统一为选中，与左图右字卡既有落点一致）；图片区不
    // 干预（开图片页/选中照旧）。编辑态：文本区放行开表；
    // 图片区拦下图片页、直调系统选图（cardPick）。右 15% 插
    // 段区判定在前，本段不改变其落点。
    const cardEditing = wrap.classList.contains('card-editing');
    // 加图门禁拦截回传（feat_web_diag_decision_coverage）：
    // 常态点图面按定案不开选图器（防误触），此前该路无
    // 任何行、Diag 读不出门禁拦下过；只记行、不改落点。
    if (!cardEditing && t.closest('.itc-img-wrap, .itr-img, .gallery-grid img, .atomic-placeholder')) {
      mnNote('card gate: image tap in normal state, picker blocked bid=' + bid);
    }
    if (wtype === 'imgTextCard' || wtype === 'imageTextRow') {
      if (t.closest('.itc-text, .itr-text')) {
        if (cardEditing) return;
        e.stopPropagation();
        dioxus.send(JSON.stringify({ op: 'selectBlock', id: bid }));
        return;
      }
      if (cardEditing && t.closest('.itc-img-wrap, .itr-img')) {
        e.stopPropagation();
        dioxus.send(JSON.stringify({ op: 'cardPick', id: bid, kind: 'set' }));
        return;
      }
    } else if (wtype === 'image') {
      if (cardEditing && t.closest('img, .atomic-placeholder')) {
        e.stopPropagation();
        dioxus.send(JSON.stringify({ op: 'cardPick', id: bid, kind: 'set' }));
        return;
      }
    } else if (wtype === 'gallery') {
      if (cardEditing) {
        // 有图态追加入口 = 格网下方整宽操作条（2026-11-28
        // 改判，与原生 addBar 同形）：整条直达 galleryAdd
        // 追加链（index=None），与空态瓦同链同 op。
        if (t.closest('.gallery-add-bar')) {
          e.stopPropagation();
          dioxus.send(JSON.stringify({ op: 'cardPick', id: bid, kind: 'galleryAdd' }));
          return;
        }
        if (t.closest('.gallery-empty-tile')) {
          e.stopPropagation();
          dioxus.send(JSON.stringify({ op: 'cardPick', id: bid, kind: 'galleryAdd' }));
          return;
        }
        const gimg = t.closest('.gallery-grid img');
        if (gimg) {
          const gimgs = wrap.querySelectorAll('.gallery-grid img');
          const gix = Array.prototype.indexOf.call(gimgs, gimg);
          e.stopPropagation();
          dioxus.send(JSON.stringify({ op: 'cardPick', id: bid, kind: 'galleryItem', index: gix }));
          return;
        }
        // 格网内非图区（含末行空格）同归添加链：原版画廊点按
        // 语义即「非图区点按打开选图器追加」（use-editor-dom
        // pendingImageBlock 路）；有图态追加入口已改格网下
        // 方操作条（.gallery-add-bar、上方分支接住），此处
        // 兜住格网内图外空白，消除编辑态格网死区。
        if (t.closest('.gallery-grid')) {
          e.stopPropagation();
          dioxus.send(JSON.stringify({ op: 'cardPick', id: bid, kind: 'galleryAdd' }));
          return;
        }
      }
    }
    if (t.closest('[contenteditable="true"], .itc-text')) {
      dioxus.send(JSON.stringify({ op: 'clearSelect' }));
      return;
    }
    if (!isCard) {
      if (x < 28) {
        dioxus.send(JSON.stringify({ op: 'insertPara', id: bid, where: 'before' }));
        return;
      }
      if (x > r.width - 28) {
        dioxus.send(JSON.stringify({ op: 'insertPara', id: bid, where: 'after' }));
        return;
      }
    }
    // C-11：link-card 容器为 div + data-url（原版委托口
    // 径，容器不再是整卡 <a>）——命中卡且 data-url 非空
    // 时新窗打开并收口；data-url 为空（URL 被 C-30 白名
    // 单拦下）时落到下方 selectBlock，只选中不打开。左
    // 右插段区判定在前，本段不改变其落点。
    const lc = t.closest('.link-card-block[data-url], .link-card-err[data-url]');
    if (lc) {
      const u = lc.getAttribute('data-url') || '';
      if (u) { window.open(u, '_blank'); return; }
    }
    // 链接（音乐成品卡）保持跳转；图片保持开图片页（图片块
    // 的既有行为，BlobMedia 自有 onclick），同时选中该
    // 块——回编辑页后块操作钮就在原地。
    if (t.closest('a')) return;
    dioxus.send(JSON.stringify({ op: 'selectBlock', id: bid }));
  });

  // 桌面右键菜单（卡片交互专项）：覆盖卡右键 → 同一浮层
  // 菜单（点锚定位），preventDefault 压掉系统菜单；可编
  // 辑区与非覆盖块不干预（保留系统菜单与文本行为）。
  root.addEventListener('contextmenu', (e) => {
    const t = e.target;
    if (!t || !t.closest) return;
    if (t.closest('[contenteditable="true"], input, textarea')) return;
    const wrap = t.closest('.blk-wrap');
    if (!wrap) return;
    const wtype = wrap.getAttribute('data-wtype') || '';
    if (CARD_MENU_TYPES.indexOf(wtype) < 0) return;
    const bid = wrap.getAttribute('data-wrapbid');
    if (!bid) return;
    e.preventDefault();
    const r = wrap.getBoundingClientRect();
    dioxus.send(JSON.stringify({ op: 'cardMenu', id: bid, wtype, anchor: 'point', x: e.clientX, y: e.clientY, rect: [r.left, r.top, r.width, r.height] }));
  });

  // 选中态的键盘收口（键盘删块不变量 K1）：焦点不在可编辑
  // 区时，Backspace/Delete 对选中块一律无操作——键盘输入永
  // 不直接删除非文本块，删卡只走长按/右键菜单一条明路；
  // Escape 取消选中保留。监听挂 document 级：块被点选后焦
  // 点落 body（不在 root 子树内），root 级监听收不到。
  onGlobal(document, 'keydown', (e) => {
    if (e.key !== 'Backspace' && e.key !== 'Delete' && e.key !== 'Escape') return;
    const t = e.target;
    if (t && t.closest && t.closest('[contenteditable="true"], input, textarea')) return;
    if (e.key === 'Escape') {
      dioxus.send(JSON.stringify({ op: 'clearSelect' }));
    } else {
      e.preventDefault();
    }
  });

  // 撤销快捷键作用域兜底（批 1 B-10，原版 use-history 的
  // window 级 keydown）：焦点不在任何可编辑块内（点过原子
  // 块后焦点落 body 是典型场景）时 Ctrl/Cmd+Z、Ctrl+Shift+Z、
  // Ctrl+Y 仍由应用接管；目标是 input/textarea（含标题原生
  // input 与链接表单）时绝不劫持其原生撤销。根级块内路径
  // 已处理同一事件时带 __mnUndoHandled 标记、此处跳过防
  // 双发（目标判定本身亦互斥）。op 带 collectSync 与空 id，
  // Rust 侧空 bid 走 focus_hint 恢复焦点。
  onGlobal(document, 'keydown', (e) => {
    if (e.__mnUndoHandled) return;
    if (!(e.ctrlKey || e.metaKey)) return;
    const k = (e.key || '').toLowerCase();
    if (k !== 'z' && k !== 'y') return;
    const t = e.target;
    if (t && t.closest && t.closest('[contenteditable="true"], input, textarea')) return;
    e.preventDefault();
    dioxus.send(JSON.stringify({
      op: (k === 'y' || e.shiftKey) ? 'redo' : 'undo',
      id: '', off: 0, sync: collectSync(),
    }));
  });

  // 音乐胶囊 engaged 判定（批 1 B-9，原版 activeMusicInputId
  // 的桥内等价）：胶囊存在，且焦点或选区在胶囊内，或最近
  // 一次聚焦/点按落在胶囊上（点别的块、聚焦别的块都会把
  // lastFocusBid 换走、自然解除）。
  function engagedMusicInput() {
    const mi = root.querySelector('[data-btype="musicInput"]');
    if (!mi) return null;
    const ae = document.activeElement;
    if (ae && (ae === mi || mi.contains(ae))) return mi;
    const sel = window.getSelection();
    if (sel && sel.focusNode && mi.contains(sel.focusNode)) return mi;
    if (lastFocusBid === mi.dataset.bid) return mi;
    return null;
  }

  // beforeinput 总线（批 1）：
  // B-5 iOS 三指撤销/重做（原版 use-history 在 beforeinput
  // 拦 historyUndo/historyRedo）：preventDefault 并发与键盘
  // 路径同形的 undo/redo op（collectSync + 当前块 id/off；
  // 焦点不在块内时 id 为空、走 focus_hint）。
  // B-9 音乐胶囊粘贴事务快照：insertFromPaste 且胶囊
  // engaged 时，按原版 captureMusicPasteTransaction 口径
  // 快照——落点块可编辑且非胶囊本尊则只快照该块；落点不
  // 明时快照全部可编辑块（排除胶囊本尊与不可编辑块），供
  // input 阶段 diff 回收错位粘贴的 URL 段。非粘贴的
  // beforeinput 一律作废旧事务，防陈旧快照误回收。
  root.addEventListener('beforeinput', (e) => {
    if (e.inputType === 'historyUndo' || e.inputType === 'historyRedo') {
      e.preventDefault();
      const el = editableOf(e);
      const c = el ? caretInfo(el) : { offset: 0 };
      dioxus.send(JSON.stringify({
        op: e.inputType === 'historyUndo' ? 'undo' : 'redo',
        id: el ? el.dataset.bid : '', off: c.offset, sync: collectSync(),
      }));
      return;
    }
    // MD 双态回车主路（fix_md_enter_blur_commit_20261207）：
    // iOS 虚拟键盘 keydown key=Unidentified，只剩
    // beforeinput insertParagraph 一路可达——作回车主
    // 路、keydown 为辅。mdsrc 内不再 isComposing 一票
    // 否决：桥组字会话在本块 = marked text 在场，让
    // IME 先确认、不提交；桥无会话（标志陈旧已复位/
    // 事件独报组字）按提交处理。
    // insertLineBreak（Shift+Enter 软换行）不拦截、放
    // 行原生留在编辑态。newline 路由（code/list 续行
    // 续项）由 mdEnterKey 内部分界、不冲突。
    if (e.inputType === 'insertParagraph' || e.inputType === 'insertLineBreak') {
      const biEl = editableOf(e);
      if (biEl && biEl.dataset.btype === 'mdsrc') {
        if (e.inputType === 'insertParagraph') {
          // marked text 在场判据 = 桥组字会话在本块
          // （composing + composingBid 命中）：事件
          // isComposing 在 IME 确认回车的 beforeinput
          // 上可为 false（CDP 真组字实证：keydown
          // isComposing=true 被吞、紧随 insertParagraph
          // isComposing=false），单看事件会把确认回车
          // 误判提交。反之事件独报组字而桥无会话 =
          // 无 marked text，按提交（iOS 陈旧标志形态）。
          const markedText = composing
            && composingBid === biEl.dataset.bid;
          if (markedText) {
            // 让 IME 先确认候选：取消本次 insertParagraph
            // 的原生落字（确认回车不该在源码里插段落断）。
            e.preventDefault();
            mdNote('md链 beforeinput 回车 → marked text 在场 → 让 IME 先确认、不提交 bid=' + biEl.dataset.bid);
          } else {
            if (composing) resetComposing('beforeinput-enter', biEl.dataset.bid);
            if (mdEnterKey(biEl, false, 'beforeinput', e)) {
              musicPasteTx = null;
              return;
            }
          }
        }
      }
    }
    // 原生跨段选区守卫（S3）：虚拟键盘 / 系统编辑菜单直送
    // 的编辑动作在此拦截（keydown 口径见 nativeEditSpan）；
    // 组字中的 beforeinput 是输入法自有，不接管。命中守卫
    // 同属非粘贴 beforeinput，旧粘贴事务一并作废。
    if (!e.isComposing && nativeSpanBeforeInput(e)) { musicPasteTx = null; return; }
    if (e.inputType !== 'insertFromPaste') { musicPasteTx = null; return; }
    const mi = engagedMusicInput();
    if (!mi) { musicPasteTx = null; return; }
    const sel = window.getSelection();
    const focusEl = sel && sel.focusNode ? (sel.focusNode.nodeType === 1 ? sel.focusNode : sel.focusNode.parentElement) : null;
    const targetBlock = (e.target && e.target.closest && e.target.closest('[data-bid]'))
      || (focusEl && focusEl.closest ? focusEl.closest('[data-bid]') : null);
    const snaps = [];
    if (targetBlock && targetBlock !== mi && targetBlock.isContentEditable) {
      snaps.push({ el: targetBlock, html: targetBlock.innerHTML, text: targetBlock.textContent || '' });
    } else if (!targetBlock) {
      root.querySelectorAll('[data-bid]').forEach((b) => {
        if (b === mi || !b.isContentEditable) return;
        snaps.push({ el: b, html: b.innerHTML, text: b.textContent || '' });
      });
    }
    musicPasteTx = { miBid: mi.dataset.bid, snaps, at: Date.now() };
  });

  // B-9 错位回收（processInput 首行调用）：按快照对本次
  // input 的块做前后缀 diff，插入段含 URL 时还原该块到粘
  // 贴前 HTML、把插入段转交胶囊解析（消息带 via 供 Rust
  // 侧 Diag 区分来源），返回 true 表示已回收、跳过常规
  // 管线。事务只对粘贴后 1s 内的首次对应 input 有效，其
  // 他情形顺延作废（防陈旧快照误伤后续正常编辑）。
  function musicPasteRecover(el) {
    const tx = musicPasteTx;
    if (!tx) return false;
    if (Date.now() - tx.at > 1000) { musicPasteTx = null; return false; }
    if (el.dataset.bid === tx.miBid) { musicPasteTx = null; return false; }
    const snap = tx.snaps.find((s) => s.el === el) || null;
    if (!snap) return false;
    musicPasteTx = null;
    const before = snap.text;
    const after = el.textContent || '';
    if (after === before) return false;
    let prefix = 0;
    while (prefix < before.length && prefix < after.length && before.charAt(prefix) === after.charAt(prefix)) prefix++;
    let bEnd = before.length, aEnd = after.length;
    while (bEnd > prefix && aEnd > prefix && before.charAt(bEnd - 1) === after.charAt(aEnd - 1)) { bEnd--; aEnd--; }
    const inserted = after.slice(prefix, aEnd);
    if (!/https?:\/\/\S+/i.test(inserted)) return false;
    el.innerHTML = snap.html;
    dioxus.send(JSON.stringify({ op: 'musicInput', id: tx.miBid, text: inserted, via: 'paste-recover' }));
    return true;
  }

  // 系统编辑菜单的 cut/copy 事件（S3 守卫臂）：原生跨段
  // 选区在场时，剪切 = spanText 直供剪贴板 + replaceRange
  // 清空、复制 = spanText 直供剪贴板数据；均 preventDefault
  // 防浏览器原生改 DOM 与模型分叉。keydown 的 Ctrl+C/X
  // 已先行拦截时不会再产生本事件，两路不双发。
  root.addEventListener('cut', (e) => {
    const span = nativeSpan();
    if (!span) return;
    e.preventDefault();
    const t = spanText(span.ord);
    if (t && e.clipboardData) e.clipboardData.setData('text/plain', t);
    sendReplaceSpan(span, '', 'cut-ev');
  });
  root.addEventListener('copy', (e) => {
    const span = nativeSpan();
    if (!span) return;
    const t = spanText(span.ord);
    if (!t || !e.clipboardData) return;
    e.preventDefault();
    e.clipboardData.setData('text/plain', t);
    mnNote('sel native-span edit copy-ev a=' + span.ord[0].bid + '@' + span.ord[0].off
      + ' f=' + span.ord[1].bid + '@' + span.ord[1].off + ' len=' + t.length);
  });

  root.addEventListener('paste', (e) => {
    const el = editableOf(e);
    if (!el) return;
    const cd = e.clipboardData;
    if (!cd) return;
    // 原生跨段选区在场时粘贴 = 整段替换（S3 守卫臂）：纯
    // 文本走 replaceRange（多行在模型侧成块）；无纯文本
    // （图片粘贴等）时先把原生选区收拢到选区起点再放行
    // 下行既有分流（防带跨段选区进 caret 口径的粘贴路径）。
    const nspan = nativeSpan();
    if (nspan) {
      const pt = cd.getData('text/plain');
      if (pt) { e.preventDefault(); sendReplaceSpan(nspan, pt, 'paste'); return; }
      placeNativeAt(nspan.ord[0]);
    }
    const text = cd.getData('text/plain');
    const trimmed = (text || '').trim();
    const URL_RE = /^https?:\/\/(www\.)?[-\u4e00-\u9fa5a-zA-Z0-9@:%._+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-\u4e00-\u9fa5a-zA-Z0-9()@:%_+.~#?&\/=]*)$/i;
    const URL_INLINE_RE = /https?:\/\/[-\u4e00-\u9fa5a-zA-Z0-9@:%._+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b[-a-zA-Z0-9()@:%_+.~#?&\/=]*/i;
    const MEDIA_RE = /music\.163\.com|163cn\.tv|y\.qq\.com|i\.y\.qq\.com|open\.spotify\.com|music\.apple\.com|b23\.tv|xiaohongshu\.com|xhslink\.com/i;
    const looksMd = (t) => /(^|\n)#{1,6}\s|(^|\n)[-*+]\s|(^|\n)\d+\.\s|(^|\n)>\s|`{1,3}|\*\*[^*]+\*\*|(^|[^*])\*[^*\n]+\*($|[^*])|__[^_]+__|~~[^~]+~~|!\[[^\]]*\]\([^)]+\)|\[[^\]]+\]\([^)]+\)|(^|\n)---+($|\n)|==[^=]+==|\[\[[^\]]+\]\]|\$\$[\s\S]+?\$\$|\$[^$\n]+\$/m.test(t);
    const inlineM = trimmed.match(URL_INLINE_RE);
    const embeddedUrl = inlineM ? inlineM[0] : null;
    const sendCard = (url, remain) => {
      const c = caretInfo(el);
      dioxus.send(JSON.stringify({ op: 'pasteCard', id: el.dataset.bid, url: url, remain: remain, before: c.beforeHtml, after: c.afterHtml }));
    };
    // B-9 分流（原版 handleEditorPaste 先于纯 URL 分支检查
    // 胶囊 engaged）：胶囊 engaged 而粘贴目标不是胶囊本尊、
    // 剪贴板含 URL 时，错位粘贴直接转交胶囊解析、不落邻块
    // 成文本；未被分流拦截而原生落地的粘贴由 beforeinput
    // 快照 + input 阶段回收兜底（见 musicPasteRecover）。
    if (el.dataset.btype !== 'musicInput') {
      const miEl = engagedMusicInput();
      if (miEl && trimmed && URL_INLINE_RE.test(trimmed)) {
        e.preventDefault();
        musicPasteTx = null;
        dioxus.send(JSON.stringify({ op: 'musicInput', id: miEl.dataset.bid, text: trimmed, via: 'paste-divert' }));
        return;
      }
    }
    if (el.dataset.btype === 'musicInput') {
      // 粘贴进音乐输入胶囊（原版 handleEditorPaste 口径）：含
      // URL 即拦截并走解析（胶囊随即被骨架替换）；不含 URL
      // 不拦截，原生粘贴落字后由 input 事件复检全文。
      const m = trimmed.match(URL_INLINE_RE);
      if (m) {
        e.preventDefault();
        dioxus.send(JSON.stringify({ op: 'musicInput', id: el.dataset.bid, text: trimmed, via: 'direct' }));
      }
      return;
    }
    if (trimmed && URL_RE.test(trimmed)) {
      e.preventDefault();
      sendCard(trimmed, '');
      return;
    }
    if (trimmed && embeddedUrl && MEDIA_RE.test(embeddedUrl)) {
      e.preventDefault();
      sendCard(embeddedUrl, '');
      return;
    }
    if (trimmed && embeddedUrl && !looksMd(trimmed)) {
      e.preventDefault();
      sendCard(embeddedUrl, trimmed.replace(embeddedUrl, '').trim());
      return;
    }
    const imgItems = cd.items ? Array.from(cd.items).filter((it) => it.kind === 'file' && it.type && it.type.indexOf('image/') === 0) : [];
    if (imgItems.length) {
      e.preventDefault();
      imgItems.forEach((it) => {
        const f = it.getAsFile();
        if (!f) return;
        const reader = new FileReader();
        reader.onload = () => {
          const b64 = String(reader.result || '').split(',')[1] || '';
          dioxus.send(JSON.stringify({ op: 'pasteImage', id: el.dataset.bid, name: f.name || 'image.png', mime: f.type || 'image/png', b64: b64 }));
        };
        reader.readAsDataURL(f);
      });
      return;
    }
    if (text) {
      e.preventDefault();
      // 粘贴只取纯文本、格式一律不带（有 text/html 也只用其
      // text/plain）——此点与原版同口径（editor.js:2147、
      // 2262-2270）。多行口径此前注释自述「进当前块成块内
      // 换行、不拆块」，与原版实测不符（audit_markdown_
      // slash §3.1 双侧实证）：原版按行拆块、换行零丢失；
      // 且旧路径 insertText 在 Chromium 把换行生成 <div>
      // 行元素、pasteSync 的 HTML 回读只映射 <br>→\n，
      // <div> 边界丢换行（首个 \n 黏连、预览坏死）。
      // 现口径：普通块多行走模型侧 pasteText 按行拆块
      // （首行并入当前块保其类型、余行成新段、末行接
      // 光标后内容；智能前缀随后只作用于首行所在块，
      // 「# 标题行\n正文」首块成标题、次块仍段落）；
      // 单行维持 insertText + pasteSync。md 源码态的
      // 换行是源码数据本身、不拆块，维持原通道。
      const btype = el.dataset.btype;
      if (btype !== 'mdsrc' && btype !== 'codeBlock') {
        const lines = text.replace(/\r\n?/g, '\n').split('\n');
        if (lines.length >= 2) {
          const c = caretInfo(el);
          dioxus.send(JSON.stringify({ op: 'pasteText', id: el.dataset.bid, before: c.beforeHtml, after: c.afterHtml, lines: lines }));
          return;
        }
      }
      document.execCommand('insertText', false, text);
      if (btype === 'mdsrc') {
        dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: el.innerText || '' }));
      } else if (btype !== 'codeBlock') {
        dioxus.send(JSON.stringify({ op: 'pasteSync', id: el.dataset.bid, html: el.innerHTML }));
      }
    }
  });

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

  const INLINE_ACTS = ['bold', 'italic', 'highlight', 'code', 'strikethrough', 'hashtag'];
  let savedRange = null;
  onGlobal(document, 'selectionchange', () => {
    const sel = window.getSelection();
    if (sel.rangeCount) {
      const r = sel.getRangeAt(0);
      if (root.contains(r.startContainer)) savedRange = r.cloneRange();
    }
  });

  // ── 选区套用浮条（双态套用批三入口矩阵入口②）──
  // 非折叠选区两端落在普通文本块（非源码/代码/胶囊）
  // 时唤起浮条：在场判定经 selectionchange 去抖
  // 120ms（避开拖选中间态），在场期间每拍重报锚点
  // 让浮条跟随选区（与斜杠面板跟随同口径）；选区收
  // 拢/离开编辑区/斜杠面板打开即关。项集与套用分
  // 发全在 Rust 侧（MdApplyBar / mdApply op），本节
  // 只承接选区在场判定与锚点量测。
  let mdBarShown = false;
  let mdBarTimer = 0;
  function closeMdBar() {
    if (!mdBarShown) return;
    mdBarShown = false;
    dioxus.send(JSON.stringify({ op: 'mdBarClose' }));
  }
  function mdBarSync() {
    if (document.getElementById('slash-panel')) { closeMdBar(); return; }
    const sel = window.getSelection();
    let rect = null;
    if (sel.rangeCount && !sel.isCollapsed) {
      const r = sel.getRangeAt(0);
      if (root.contains(r.startContainer) && root.contains(r.endContainer)) {
        const aEl = nodeBlockEl(sel.anchorNode);
        const fEl = nodeBlockEl(sel.focusNode);
        if (aEl && fEl && !isSrcBlock(aEl) && !isSrcBlock(fEl)) {
          rect = r.getBoundingClientRect();
        }
      }
    }
    if (rect && (rect.width > 0 || rect.height > 0)) {
      mdBarShown = true;
      dioxus.send(JSON.stringify({ op: 'mdBar', x: rect.left + rect.width / 2, y: rect.top, b: rect.bottom }));
    } else {
      closeMdBar();
    }
  }
  onGlobal(document, 'selectionchange', () => {
    clearTimeout(mdBarTimer);
    mdBarTimer = setTimeout(mdBarSync, 120);
  });
  // 选区套用分发（浮条点项的桥出口）：以当时的原生
  // 选区端点（nativeEnds，与 S3 编辑守卫同读法；焦
  // 点经 guardSpan 钳制不跨源码块）+ 全量同步图发
  // mdApply，Rust 侧 op_md_apply_span 逐段套用。端
  // 点取不到（选区已撤/落在源码块）记行放弃——浮
  // 条点按已 preventDefault 保选区，正常路径恒可取。
  window.__mnMdApply = (act) => {
    // 浮条点项：pointerdown 后宿主重渲/按钮抢焦可能收拢
    // 选区，nativeEnds 读空（MB-A 逐段套用失败）。先回退
    // selectionchange 缓存的 savedRange 再读端点。
    let ends = nativeEnds();
    if ((!ends || ends.collapsed) && savedRange && root.contains(savedRange.startContainer)) {
      const sel = window.getSelection();
      sel.removeAllRanges();
      sel.addRange(savedRange.cloneRange());
      ends = nativeEnds();
    }
    if (!ends || ends.collapsed) { mnNote('md apply dropped: no span act=' + act); return; }
    const ord = orderPair(ends.a, ends.f);
    if (!ord) { mnNote('md apply dropped: unordered act=' + act); return; }
    const f2 = guardSpan(ord[0], ord[1]);
    dioxus.send(JSON.stringify({
      op: 'mdApply', act,
      aBid: ord[0].bid, aOff: ord[0].off,
      fBid: f2.bid, fOff: f2.off,
      sync: collectSync(),
    }));
  };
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
  function rangeOffsets(el, range) {
    const pre = document.createRange();
    pre.selectNodeContents(el);
    pre.setEnd(range.startContainer, range.startOffset);
    return { start: pre.toString().length, len: range.toString().length };
  }
  function selectRange(el, start, len) {
    const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    let n = walker.nextNode();
    let acc = 0, sNode = null, sOff = 0, eNode = null, eOff = 0;
    while (n) {
      const L = n.textContent.length;
      if (sNode === null && acc + L >= start) { sNode = n; sOff = start - acc; }
      if (acc + L >= start + len) { eNode = n; eOff = start + len - acc; break; }
      acc += L;
      n = walker.nextNode();
    }
    if (!sNode) return false;
    if (!eNode) { eNode = sNode; eOff = sOff; }
    const r = document.createRange();
    r.setStart(sNode, Math.min(sOff, sNode.textContent.length));
    r.setEnd(eNode, Math.min(eOff, eNode.textContent.length));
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
          selectRange(el, o.start + seed.length, 0);
        }
      } else {
        const seedNode = document
          .createTextNode('#' + (window.__mnSeedInline || ''));
        el.appendChild(seedNode);
        const after = document.createRange();
        after.setStartAfter(seedNode);
        after.collapse(true);
        hsel.removeAllRanges();
        hsel.addRange(after);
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
    if (sel2.rangeCount && !sel2.getRangeAt(0).collapsed) {
      const r0 = sel2.getRangeAt(0);
      try { r0.surroundContents(node); }
      catch (_) { node.appendChild(r0.extractContents()); r0.insertNode(node); }
    } else if (sel2.rangeCount) {
      node.textContent = window.__mnSeedInline || '';
      sel2.getRangeAt(0).insertNode(node);
    } else {
      node.textContent = window.__mnSeedInline || '';
      el.appendChild(node);
    }
    const r = document.createRange();
    r.setStartAfter(node);
    r.collapse(true);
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
        window.__mnInlineCaret = { bid, off: rangeOffsets(el, sel.getRangeAt(0)).start };
      } else {
        window.__mnInlineCaret = { bid, off: 0 };
      }
    } catch (_) { window.__mnInlineCaret = { bid, off: 0 }; }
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
    const had = restoreSel(el);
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
  window.__mnFocus = (bid, offset) => {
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
      range.collapse(true);
      const sel = window.getSelection();
      sel.removeAllRanges();
      sel.addRange(range);
      ensureVisible(el, range);
    };
    attempt();
  };
  window.__mnSetHtml = (bid, html, offset) => {
    resetComposing('slash-apply-set-html', bid);
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return;
    el.innerHTML = html;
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
    // 模型等价文本：涂装 mark 的字面定界符 == 不在元素
    // 文本内，须回裹再比；两侧同式（DOM 已涂装时同样
    // 回裹），<br> 记 \n。裸 textContent 对比会让任何
    // 含高亮的候选恒 stale（S1 探针实证）。
    const modelText = (node) => {
      let out = '';
      const walk = (n) => {
        n.childNodes.forEach((c) => {
          if (c.nodeType === 3) out += c.textContent;
          else if (c.nodeType === 1) {
            if (c.tagName === 'BR') out += '\n';
            else if (c.tagName === 'MARK' && c.classList.contains('moment-highlight')) {
              out += '==' + c.textContent + '==';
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
    const sig = (n) => [...n.querySelectorAll('span.mn-tag-text, mark.moment-highlight')]
      .map((e) => e.tagName + ':' + e.textContent).join('|');
    if (sig(tpl.content) === sig(el)) {
      mnNote('inline paint skip same bid=' + bid);
      return;
    }
    const sel = window.getSelection();
    let caret = -1;
    if (sel.rangeCount) {
      const r = sel.getRangeAt(0);
      if (el.contains(r.startContainer)) {
        if (!r.collapsed) { mnNote('inline paint skip selection bid=' + bid); return; }
        caret = caretInfo(el).offset;
      }
    }
    el.innerHTML = html;
    if (caret >= 0) window.__mnFocus(bid, caret);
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
  window.__mnFocusAtMount = (bid, offset) => {
    disarmMdFocusGuard('replace');
    const findTarget = () => {
      const el = root.querySelector('[data-bid="' + bid + '"]');
      return el && el.isContentEditable ? el : null;
    };
    const guard = { bid, observer: null, appliedEl: null };
    const apply = (el) => {
      guard.appliedEl = el;
      window.__mnFocus(bid, offset);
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
  // ---------- 震动反馈（拾起/落位各一次，取消不调） ----------
  // Android 等有 navigator.vibrate 直接用；iOS Safari 无
  // vibrate，17.4 ≤ 版本 < 26.5 可借 switch 元素切换触
  // 发 Taptic（元素桥内惰性建一个常驻、视觉隐藏）；
  // iOS 27（用户设备）预期无震动，属平台限制。UA 解析
  // 失败静默。
  let hapticSwitch = null;
  function hapticTap() {
    try {
      if (navigator.vibrate) { navigator.vibrate(10); return; }
      const m = /CPU (?:iPhone )?OS (\d+)_(\d+)/.exec(navigator.userAgent || '');
      if (!m) return;
      const ver = parseFloat(m[1] + '.' + m[2]);
      if (!(ver >= 17.4 && ver < 26.5)) return;
      if (!hapticSwitch) {
        hapticSwitch = document.createElement('input');
        hapticSwitch.type = 'checkbox';
        hapticSwitch.setAttribute('switch', '');
        hapticSwitch.setAttribute('aria-hidden', 'true');
        hapticSwitch.tabIndex = -1;
        hapticSwitch.style.cssText = 'position:fixed;left:0;top:0;width:0;height:0;opacity:0;pointer-events:none;';
        document.body.appendChild(hapticSwitch);
        bridgeDisposers.push(() => { if (hapticSwitch) { hapticSwitch.remove(); hapticSwitch = null; } });
      }
      hapticSwitch.click();
    } catch (_) { /* 平台不支持时静默 */ }
  }

  let focusUnit = null;
  let drag = null;
  // focusUnit 只作「光标在本块内」判定（触屏文本块长按
  // 不武装的依据）；旧拖柄的 hover/click/scroll 刷新监听
  // 已随拖柄删除。
  root.addEventListener('focusin', (e) => {
    // .run-host 的 focusUnit 由光标段跟踪器按锚点段给出
    //（宿主本体不是段落单元）；其余沿旧口径。
    if (e.target && e.target.classList && e.target.classList.contains('run-host')) return;
    focusUnit = unitOf(e.target);
  });
  // 单元分类：data-bids 多块组与 todo/标注/列表等含内嵌
  // 可编辑区的为组合块；blk-wrap（data-wrapbid）为原子
  // 块；单元本体即 contenteditable 文本的为文本块；其
  // 余无可编辑内容的按原子块。例外：wrap 的内层可编辑
  // 区与 wrap 同 id 时（音乐输入胶囊——输入面即块本体）
  // 按文本块分类，使「光标在本块内长按 = 文本选择」的
  // 既有守卫覆盖它；拾起/菜单的 wrap 命中不依赖本分类
  // （pickup 按 blk-wrap + data-wtype 开卡片菜单），故
  // 光标不在胶囊内时拾起、拖动、菜单与原子块完全一致。
  function unitKind(u) {
    if (u.getAttribute('data-bids')) return 'composite';
    if (u.getAttribute('data-wrapbid')) {
      const inner = u.querySelector('[data-bid][contenteditable]');
      if (inner && inner.isContentEditable
        && inner.getAttribute('data-bid') === u.getAttribute('data-wrapbid')) return 'text';
      return 'atomic';
    }
    if (u.isContentEditable && u.getAttribute('data-bid')) return 'text';
    if (!u.querySelector('[data-bid]')) return 'atomic';
    return 'composite';
  }
  function caretInUnit(u) {
    if (focusUnit !== u) return false;
    const sel = window.getSelection();
    return !!(sel && sel.rangeCount && u.contains(sel.anchorNode));
  }

  function unitMetas() {
    let acc = 0;
    return allUnits().map((u) => {
      const bids = unitBids(u);
      const m = { u, bids, start: acc, count: bids.length, r: u.getBoundingClientRect() };
      acc += bids.length;
      return m;
    });
  }
  // 有效边距：单元自身边距与首/尾在流子元素的边距折叠
  // 穿透（祖先链无 padding/border 阻断时子边距 protrude
  // 到单元外，如音乐卡内层链接的 8px 上下边距穿透无
  // padding 的 wrap）取最大值——走查必须用有效边距，
  // 否则带卡片的单元落位会差一个穿透量。
  function inFlowEl(el) {
    const cs = getComputedStyle(el);
    return cs.display !== 'none' && cs.position !== 'absolute' && cs.position !== 'fixed' && cs.float === 'none';
  }
  function effMargin(el, top) {
    const prop = top ? 'marginTop' : 'marginBottom';
    let m = parseFloat(getComputedStyle(el)[prop]) || 0;
    let cur = el;
    while (cur) {
      const cs = getComputedStyle(cur);
      const pad = parseFloat(top ? cs.paddingTop : cs.paddingBottom) || 0;
      const bor = parseFloat(top ? cs.borderTopWidth : cs.borderBottomWidth) || 0;
      if (pad > 0 || bor > 0) break;
      const kids = cur.children;
      let child = null;
      if (top) { for (let i = 0; i < kids.length; i++) { if (inFlowEl(kids[i])) { child = kids[i]; break; } } }
      else { for (let i = kids.length - 1; i >= 0; i--) { if (inFlowEl(kids[i])) { child = kids[i]; break; } } }
      if (!child) break;
      const cm = parseFloat(getComputedStyle(child)[prop]) || 0;
      if (cm > m) m = cm;
      cur = child;
    }
    return m;
  }
  // 拾起时一次性缓存：全部单元 rect（视口坐标）、栏归
  // 属、上下有效边距、栏内容顶。拖动全程不逐帧量测单
  // 元，位置由缓存 + 累计滚动量（winDy/colDy）平移。栏
  // 内相邻间隙的成因（边距折叠 max / 边距相加 sum）逐
  // 栏以原始相邻对实测判定，落位走查据此精确复现提交
  // 后布局。
  function unitMetasExt() {
    const metas = unitMetas();
    const body = root.querySelector('.editor-body');
    const lists = new Map();
    let prev = null;
    for (const m of metas) {
      m.colEl = m.u.closest('.editor-column');
      const key = m.colEl || body;
      let list = lists.get(key);
      if (!list) {
        const kr = key.getBoundingClientRect();
        const padTop = parseFloat(getComputedStyle(key).paddingTop) || 0;
        list = { id: lists.size, el: m.colEl, colRect: kr, stackTop: kr.top + padTop, items: [] };
        lists.set(key, list);
      }
      m.list = list;
      m.mt = effMargin(m.u, true);
      m.mb = effMargin(m.u, false);
      m.leadGap = (prev && prev.list === list) ? (m.r.top - prev.r.bottom) : (m.r.top - list.stackTop);
      list.items.push(m);
      prev = m;
    }
    for (const list of lists.values()) {
      let maxScore = 0, sumScore = 0;
      for (let i = 1; i < list.items.length; i++) {
        const a = list.items[i - 1], b = list.items[i];
        const actual = b.r.top - (a.r.top + a.r.height);
        if (Math.abs(actual - Math.max(a.mb, b.mt)) <= 0.75) maxScore++;
        if (Math.abs(actual - (a.mb + b.mt)) <= 0.75) sumScore++;
      }
      list.gapMode = sumScore > maxScore ? 'sum' : 'max';
      const f = list.items[0];
      list.firstMode = !f ? 'mt' : (Math.abs(f.leadGap - f.mt) <= 0.75 ? 'mt' : (Math.abs(f.leadGap) <= 0.75 ? 'zero' : 'lead'));
    }
    return metas;
  }
  // FLIP 走查：算某栏在给定插入位下的新顶层位置（拾起
  // 时视口坐标）。items 内部排除拖块；insertPos<0 表示
  // 拖块不进本栏。相邻间隙按栏的实测边距模型计算（首
  // 元间隙按 firstMode：边距计入 / 折叠穿透为零 / 兜底
  // 用其实测 leadGap），使走查终点与提交后真实布局一致。
  function columnWalk(list, dragMeta, insertPos) {
    const items = list.items.filter((m) => m !== dragMeta);
    const order = [];
    for (let i = 0; i <= items.length; i++) {
      if (i === insertPos) order.push(dragMeta);
      if (i < items.length) order.push(items[i]);
    }
    const tops = new Map();
    let cursor = list.stackTop;
    let prev = null;
    for (const m of order) {
      let gap;
      if (!prev) gap = list.firstMode === 'zero' ? 0 : (list.firstMode === 'mt' ? m.mt : m.leadGap);
      else gap = list.gapMode === 'sum' ? (prev.mb + m.mt) : Math.max(prev.mb, m.mt);
      const top = cursor + gap;
      tops.set(m, top);
      cursor = top + m.r.height;
      prev = m;
    }
    return tops;
  }
  function metaRectNow(m) {
    const dy = drag.winDy + (m.colEl ? (drag.colDy.get(m.colEl) || 0) : 0);
    return { left: m.r.left, right: m.r.right, top: m.r.top - dy, bottom: m.r.bottom - dy, width: m.r.width, height: m.r.height };
  }
  // 落点：最近单元中点规则（与旧 dragTargetAt 同判定），
  // rect 吃缓存 + 累计滚动量。返回文档序插入下标与栏内
  // 插入位（不含拖块的该栏序）。
  function computeTarget(x, y) {
    if (!drag || !drag.metas.length) return null;
    let best = null;
    let bestDist = Infinity;
    let bestRect = null;
    for (const m of drag.metas) {
      const r = metaRectNow(m);
      const dx = x < r.left ? r.left - x : x > r.right ? x - r.right : 0;
      const dy = y < r.top ? r.top - y : y > r.bottom ? y - r.bottom : 0;
      const d = dx * dx + dy * dy;
      if (d < bestDist) { bestDist = d; best = m; bestRect = r; }
    }
    if (best === drag.meta) {
      const pos = best.list.items.indexOf(best);
      return { index: best.start, list: best.list, insertPos: pos, key: best.list.id + '|' + pos };
    }
    const before = y < bestRect.top + bestRect.height / 2;
    const items = best.list.items.filter((mm) => mm !== drag.meta);
    const refIdx = items.indexOf(best);
    const insertPos = before ? refIdx : refIdx + 1;
    return {
      index: before ? best.start : best.start + best.count,
      list: best.list,
      insertPos,
      key: best.list.id + '|' + insertPos,
    };
  }
  // 兄弟 FLIP 链：目标插入位变化时，对原栏与目标栏（同
  // 栏则一栏）走查，位移兄弟的 transform 更新为新旧顶
  // 差；过渡由 .mn-shift 类的 --motion-reorder 承担。
  function applyFlip(t) {
    const origin = drag.meta.list;
    const cols = t.list === origin ? [origin] : [origin, t.list];
    for (const col of cols) {
      const tops = columnWalk(col, drag.meta, col === t.list ? t.insertPos : -1);
      if (col === t.list) {
        drag.settleTopPickup = tops.get(drag.meta);
        drag.settleList = col;
        drag.settleLeft = col.items.length ? col.items[0].r.left : drag.meta.r.left;
      }
      for (const m of col.items) {
        if (m === drag.meta) continue;
        const dy = Math.round((tops.get(m) - m.r.top) * 10) / 10;
        if (drag.shifted.get(m) === dy) continue;
        drag.shifted.set(m, dy);
        m.u.classList.add('mn-shift');
        m.u.style.transform = dy ? 'translateY(' + dy + 'px)' : '';
      }
    }
  }
  // 边缘自动滚动（rAF 循环每帧调用）：栏判定与步进沿
  // 旧口径（独立滚动栏优先、64px 边缘带、每帧 12px），
  // 实际滚动量累积进 winDy/colDy 供缓存 rect 平移。
  function autoScrollStep(y, t) {
    const body = root.querySelector('.editor-body');
    const step = 12, edge = 64;
    if (t && t.list.el && body && body.classList.contains('is-independent-scroll')) {
      const col = t.list.el;
      if (col.scrollHeight > col.clientHeight) {
        const cr = { top: t.list.colRect.top - drag.winDy, bottom: t.list.colRect.bottom - drag.winDy };
        const before = col.scrollTop;
        if (y < cr.top + edge) col.scrollTop -= step;
        else if (y > cr.bottom - edge) col.scrollTop += step;
        const d = col.scrollTop - before;
        if (d) drag.colDy.set(col, (drag.colDy.get(col) || 0) + d);
        return !!d;
      }
    }
    const beforeY = window.scrollY;
    if (y < edge) window.scrollBy(0, -step);
    else if (y > window.innerHeight - edge) window.scrollBy(0, step);
    const dy = window.scrollY - beforeY;
    if (dy) drag.winDy += dy;
    return !!dy;
  }
  let suppressClickUntil = 0;
  // 拖动结束后的合成 click 抑制（捕获相先于既有块点击处理）：
  // 触摸长按拖完松手会再派 click，不拦会误触原子块的选中/
  // 边缘插段。
  root.addEventListener('click', (e) => {
    if (Date.now() < suppressClickUntil) {
      e.stopPropagation();
      e.preventDefault();
    }
  }, true);
  // ---------- 拾起 ----------
  // 拾起定形：视觉面驱动的动态适配（用户 2026-11-23 裁
  // 定，supersede b311293 的盒级等距内收）——用户看到
  // 的「本体」是包裹单元盒内的视觉面（图片本体、画廊
  // 格网、卡面……）：盒级四边相等 ≠ 视觉面四边相等
  // （空图片块胶囊在盒内有 36px 侧边距、画廊格网在单
  // 元内有自身内距，盒级等距时视觉面四边悬殊且左右不
  // 对称，真机复核实证）。故拾起瞬间按
  // resolveLiftSurface 解析该块视觉面：拾起框 = 视觉
  // 面四边外扩同一 LIFT_INSET、框半径 = 视觉面半径 +
  // LIFT_INSET（同心嵌套）；缩放原点/双轴 scale/抓握
  // 补偿全部以视觉面为基准（抓握点不漂移靠平移补偿解
  // 耦：补偿量 = 抓握点因面心缩放产生的位移，见
  // pickup）。拾起框由单元 ::before 按 CSS 变量几何绘
  // 制（applyLiftFrame + editor.css .mn-lifted）：::before
  // 在单元局部坐标系内、随单元 transform 同步变换，框
  // 几何以局部量逆映射表达，渲染后恰为「视觉面 ⊕ d」
  // ——与缩放钳制无关、四边恒等。单点常量，手感调整
  // 只改这里。
  const LIFT_INSET = 4;
  const liftScaleFor = (dim) => dim > 0
    ? Math.max((dim - 2 * LIFT_INSET) / dim, 0.9) : 1;
  // 卡片浮层菜单覆盖面（卡片交互专项）：含可点子区域或
  // 后果动作的卡片类块。长按拾起/右键/悬停钮三路同开一
  // 个菜单（编辑 + 删除）；纯文本类块不入列。
  const CARD_MENU_TYPES = ['imgTextCard', 'imageTextRow', 'image', 'gallery', 'musicCard', 'link-card', 'attachment', 'video', 'divider'];
  // 视觉面解析（一条通用规则，不逐块型写死特例）：拾
  // 起瞬间定该块承载可见背景与圆角的面——
  // ① 显式标记优先：单元内 [data-liftsurface] 元素
  // （画廊格网/空态格等「整体才是面、单格不是」的复合
  // 面由渲染层标记整体；启发式按单元素取最大面积必然
  // 选错单格），多个取并集矩形、半径取首个；
  // ② 否则启发式：单元后代中带可见面（背景/背景滤镜/
  // 图片视频本体）且带圆角的块级元素，面积最大且 ≥
  // 单元 15% 者（卡片本体、图片、文件行等由此命中）；
  // 应用铬件（菜单面板）不是块的视觉面，显式排除
  // （分割线单元仅 1px 高，历史上 28px 悬停钮——已整
  // 体移除——曾被旧启发式误选为面）；
  // ③ 再否则单元自身（纯文本/待办/列表/分割线等：面
  // 即单元盒，半径取单元自身圆角，多为 0）。
  // 返回相对单元边框盒的局部几何 {x, y, w, h, hs, vs}
  // （四角半径的水平/垂直分量，% 已按面自身宽高解析
  // 为 px）。
  function resolveLiftSurface(unit) {
    const ur = unit.getBoundingClientRect();
    const parseCorners = (el, w, h) => {
      const cs = getComputedStyle(el);
      const res = (tok, base) => tok.endsWith('%')
        ? parseFloat(tok) / 100 * base : parseFloat(tok) || 0;
      const hs = [], vs = [];
      for (const c of [cs.borderTopLeftRadius, cs.borderTopRightRadius,
        cs.borderBottomRightRadius, cs.borderBottomLeftRadius]) {
        const toks = (c || '0px').trim().split(/\s+/);
        hs.push(res(toks[0], w));
        vs.push(res(toks.length > 1 ? toks[1] : toks[0], h));
      }
      return { hs, vs };
    };
    const marked = unit.querySelectorAll('[data-liftsurface]');
    if (marked.length) {
      let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
      let first = null;
      marked.forEach((el) => {
        const r = el.getBoundingClientRect();
        if (!first) first = { el, r };
        x0 = Math.min(x0, r.left); y0 = Math.min(y0, r.top);
        x1 = Math.max(x1, r.right); y1 = Math.max(y1, r.bottom);
      });
      const cn = parseCorners(first.el, first.r.width, first.r.height);
      return { x: x0 - ur.left, y: y0 - ur.top, w: x1 - x0, h: y1 - y0, hs: cn.hs, vs: cn.vs };
    }
    let best = null, bestArea = 0;
    const uArea = ur.width * ur.height;
    const consider = (el) => {
      if (el.closest('.card-menu-panel')) return;
      const cs = getComputedStyle(el);
      if (cs.display === 'inline') return;
      const bg = cs.backgroundColor;
      const bf = (cs.backdropFilter || cs.getPropertyValue('-webkit-backdrop-filter') || '').trim();
      const hasFace = (bg && bg !== 'rgba(0, 0, 0, 0)' && bg !== 'transparent')
        || (bf !== '' && bf !== 'none')
        || el.tagName === 'IMG' || el.tagName === 'VIDEO';
      if (!hasFace) return;
      const r = el.getBoundingClientRect();
      const area = r.width * r.height;
      if (area < uArea * 0.15 || area <= bestArea) return;
      const cn = parseCorners(el, r.width, r.height);
      if (!cn.hs.some((v, i) => v > 0 || cn.vs[i] > 0)) return;
      bestArea = area;
      best = { x: r.left - ur.left, y: r.top - ur.top, w: r.width, h: r.height, hs: cn.hs, vs: cn.vs };
    };
    unit.querySelectorAll('*').forEach(consider);
    if (best) return best;
    const cn = parseCorners(unit, ur.width, ur.height);
    return { x: 0, y: 0, w: ur.width, h: ur.height, hs: cn.hs, vs: cn.vs };
  }
  // 拾起框落形：把「视觉面 ⊕ LIFT_INSET」换算到单元局
  // 部坐标写入 CSS 变量，.mn-lifted::before 据此绘制玻
  // 璃框。::before 随单元以 transform-origin（视觉面中
  // 心）双轴缩放 (sx, sy)：局部点 p 渲染为 O + s·(p−O)，
  // 要渲染框恰为视觉面 ⊕ d，局部框须按 (d/sx, d/sy)
  // 逆映射外扩；角半径同理局部取 (r + d/s)，渲染后恰
  // 为 r + d（同心嵌套）。局部原点须减单元边框宽
  // （clientLeft/Top：::before 定位相对内边距盒、局部
  // 几何相对边框盒；blk-wrap 边框恒 0、仍按通式做对）。
  // 不用 clip-path 裁剪（会裁掉框外子内容，如分割线悬
  // 停钮）、不用 overflow（边距折叠变包含、拾起瞬间单
  // 元增高的前科，见 b311293）、不另建覆盖元素（须与
  // 单元同一 transform/过渡帧且跟随落位弹簧）。
  function applyLiftFrame(unit, surf, sx, sy) {
    const d = LIFT_INSET;
    const cl = unit.clientLeft || 0, ct = unit.clientTop || 0;
    const hs = surf.hs.map((v) => v + d / sx);
    const vs = surf.vs.map((v) => v + d / sy);
    const rad = hs.map((v) => v.toFixed(2) + 'px').join(' ')
      + ' / ' + vs.map((v) => v.toFixed(2) + 'px').join(' ');
    unit.style.setProperty('--mn-lift-x', (surf.x - d / sx - cl).toFixed(2) + 'px');
    unit.style.setProperty('--mn-lift-y', (surf.y - d / sy - ct).toFixed(2) + 'px');
    unit.style.setProperty('--mn-lift-w', (surf.w + 2 * d / sx).toFixed(2) + 'px');
    unit.style.setProperty('--mn-lift-h', (surf.h + 2 * d / sy).toFixed(2) + 'px');
    unit.style.setProperty('--mn-lift-r', rad);
  }
  function pickup(unit, pointerId, x, y) {
    const bids = unitBids(unit);
    if (!bids || !bids.length) return false;
    const metas = unitMetasExt();
    const meta = metas.find((m) => m.u === unit);
    if (!meta) return false;
    teardownDrag();
    drag = {
      unit, bids, pointerId, sx: x, sy: y, x, y,
      start: meta.start, count: meta.count,
      metas, meta,
      phase: 'drag', targetIndex: meta.start, target: null,
      insertKey: meta.list.id + '|' + meta.list.items.indexOf(meta),
      settleTopPickup: meta.r.top, settleList: meta.list, settleLeft: meta.r.left,
      winDy: 0, colDy: new Map(), shifted: new Map(), raf: 0,
      settleTimer: 0, returnTimer: 0,
      liftComp: { x: 0, y: 0 }, menuShown: false,
    };
    hapticTap();
    // 视觉面定形（见 LIFT_INSET 注）：解析视觉面 →
    // ::before 拾起框（视觉面 ⊕ LIFT_INSET、半径同心）
    // + 以视觉面中心为原点的双轴 scale（面宽高分别取
    // 值，极小面按轴钳制 ≥ 0.9 防压扁）；抓握点（钳制
    // 在单元盒内）因面心缩放产生的位移由 liftComp 平移
    // 补偿——translate 与 transform 同弹簧同帧推进，补
    // 偿量随缩放进度成比例，抓握点全程不漂移（位移公
    // 式 (g−c)·(1−s)，c 为视觉面中心）。
    const surf = resolveLiftSurface(unit);
    const gw = meta.r.width, gh = meta.r.height;
    const lsx = liftScaleFor(surf.w), lsy = liftScaleFor(surf.h);
    const scx = surf.x + surf.w / 2, scy = surf.y + surf.h / 2;
    const gx = Math.min(Math.max(x - meta.r.left, 0), gw);
    const gy = Math.min(Math.max(y - meta.r.top, 0), gh);
    const compX = (gx - scx) * (1 - lsx);
    const compY = (gy - scy) * (1 - lsy);
    drag.liftComp = { x: compX, y: compY };
    applyLiftFrame(unit, surf, lsx, lsy);
    unit.style.transformOrigin = scx + 'px ' + scy + 'px';
    unit.classList.add('mn-lifted');
    unit.style.transition = 'translate var(--motion-pop) var(--motion-spring), transform var(--motion-pop) var(--motion-spring)';
    unit.style.translate = compX + 'px ' + compY + 'px';
    unit.style.transform = 'scale(' + lsx + ', ' + lsy + ')';
    // 卡片浮层菜单（卡片交互专项）：覆盖面内的原子单元
    // 拾起即贴卡弹出菜单；手指转入拖动（位移 >10px）由
    // dragMove 收起，原地松手留存待点选。非覆盖单元拾起
    // 时关掉可能残留的菜单。
    const wtype0 = unit.getAttribute('data-wtype') || '';
    if (unit.classList.contains('blk-wrap') && CARD_MENU_TYPES.indexOf(wtype0) >= 0) {
      drag.menuShown = true;
      dioxus.send(JSON.stringify({ op: 'cardMenu', id: bids[0], wtype: wtype0, anchor: 'card', rect: [meta.r.left, meta.r.top, meta.r.width, meta.r.height] }));
    } else {
      dioxus.send(JSON.stringify({ op: 'cardMenuHide' }));
    }
    document.body.classList.add('mn-drag-active');
    dioxus.send(JSON.stringify({ op: 'drag', note: 'pickup' }));
    window.addEventListener('pointermove', dragMove, true);
    window.addEventListener('pointerup', dragUp, true);
    window.addEventListener('pointercancel', dragCancelEv, true);
    window.addEventListener('keydown', dragEsc, true);
    window.addEventListener('blur', dragBlur);
    drag.raf = requestAnimationFrame(dragFrame);
    return true;
  }
  function dragMove(e) {
    if (!drag || e.pointerId !== drag.pointerId || drag.phase !== 'drag') return;
    drag.x = e.clientX; drag.y = e.clientY;
    // 手指转入拖动：拾起时弹出的卡片菜单自动收起，排序
    // 照常（卡片交互专项；阈值与触屏按压取消同量级）。
    if (drag.menuShown
      && (Math.abs(drag.x - drag.sx) > 10 || Math.abs(drag.y - drag.sy) > 10)) {
      drag.menuShown = false;
      dioxus.send(JSON.stringify({ op: 'cardMenuHide' }));
    }
    e.preventDefault();
  }
  // 单一 rAF 循环：落点（先按当前滚动算、滚动后同帧重
  // 算）→ FLIP 链 → 浮块跟指（translate 属性，无过渡、
  // 逐帧精确；transform 的 scale 弹簧只在拾起/落位动）。
  function stepDrag() {
    let t = computeTarget(drag.x, drag.y);
    if (autoScrollStep(drag.y, t)) {
      const t2 = computeTarget(drag.x, drag.y);
      if (t2) t = t2;
    }
    if (!t) return;
    drag.targetIndex = t.index;
    drag.target = t;
    if (t.key !== drag.insertKey) {
      drag.insertKey = t.key;
      applyFlip(t);
    }
    // 跟随 = 拾起补偿（恒定）+ 指针位移：缩放归中心、跟
    // 随归平移，两者解耦（卡片交互专项，见 pickup）。
    drag.unit.style.translate = (drag.liftComp.x + drag.x - drag.sx) + 'px ' + (drag.liftComp.y + drag.y - drag.sy) + 'px';
  }
  function dragFrame() {
    if (!drag || drag.phase !== 'drag') return;
    stepDrag();
    drag.raf = requestAnimationFrame(dragFrame);
  }
  // ---------- 落位（提交） ----------
  function dragUp(e) {
    if (!drag || e.pointerId !== drag.pointerId) return;
    if (drag.phase === 'drag') settleDrag();
  }
  function settleDrag() {
    const d = drag;
    d.phase = 'settle';
    // 尾随 click 在 pointerup 后立即派发，抑制窗口须此刻
    // 武装；等落位完成（220ms 后）再武装会漏掉它，图片
    // 块会被误开图。
    suppressClickUntil = Date.now() + 400;
    cancelAnimationFrame(d.raf);
    window.removeEventListener('pointermove', dragMove, true);
    const originDy = d.meta.colEl ? (d.colDy.get(d.meta.colEl) || 0) : 0;
    const settleDy = d.settleList.el ? (d.colDy.get(d.settleList.el) || 0) : 0;
    const layoutTop = d.meta.r.top - d.winDy - originDy;
    const desiredTop = d.settleTopPickup - d.winDy - settleDy;
    d.settleDesiredTop = desiredTop;
    const fx = d.settleLeft - d.meta.r.left;
    const fy = desiredTop - layoutTop;
    d.unit.style.transition = 'translate 220ms var(--motion-spring), transform 220ms var(--motion-spring)';
    d.unit.style.translate = fx + 'px ' + fy + 'px';
    d.unit.style.transform = 'scale(1)';
    d.unit.addEventListener('transitionend', onSettleEnd);
    d.settleTimer = setTimeout(() => settleFallback(0), 300);
  }
  function onSettleEnd(e) {
    if (e.propertyName !== 'translate' && e.propertyName !== 'transform') return;
    finishCommit();
  }
  // 兜底：transitionend 未达时不硬提交——先量浮块是否已
  // 收敛到目标位（帧钟慢于墙钟的环境里过渡会晚于定时
  // 器），未收敛则续等，收敛或续等超限才提交。
  function settleFallback(n) {
    const d = drag;
    if (!d || d.phase !== 'settle') return;
    const r = d.unit.getBoundingClientRect();
    if (Math.abs(r.top - d.settleDesiredTop) <= 1 || n >= 5) { finishCommit(); return; }
    d.settleTimer = setTimeout(() => settleFallback(n + 1), 120);
  }
  function finishCommit() {
    const d = drag;
    if (!d || d.phase !== 'settle') return;
    d.phase = 'done';
    clearTimeout(d.settleTimer);
    d.unit.removeEventListener('transitionend', onSettleEnd);
    removeDragListeners();
    // 下标未变不发（目标仍在自身跨度内即原地落位）。
    if (d.targetIndex < d.start || d.targetIndex > d.start + d.count) {
      dioxus.send(JSON.stringify({ op: 'moveBlock', ids: d.bids, to: d.targetIndex, sync: collectSync() }));
    }
    dioxus.send(JSON.stringify({ op: 'drag', note: 'drop' }));
    hapticTap();
    teardownDragVisual();
    drag = null;
  }
  // ---------- 取消（复位，不发 moveBlock） ----------
  function dragCancelEv() { cancelDrag(); }
  function dragBlur() { cancelDrag(); }
  function dragEsc(e) { if (e.key === 'Escape') cancelDrag(); }
  function cancelDrag() {
    const d = drag;
    if (!d || (d.phase !== 'drag' && d.phase !== 'settle')) return;
    d.phase = 'return';
    if (d.menuShown) {
      d.menuShown = false;
      dioxus.send(JSON.stringify({ op: 'cardMenuHide' }));
    }
    cancelAnimationFrame(d.raf);
    clearTimeout(d.settleTimer);
    d.unit.removeEventListener('transitionend', onSettleEnd);
    window.removeEventListener('pointermove', dragMove, true);
    d.unit.style.transition = 'translate 260ms var(--motion-reorder), transform 260ms var(--motion-reorder)';
    d.unit.style.translate = '0px 0px';
    d.unit.style.transform = 'scale(1)';
    for (const [m] of d.shifted) { m.u.style.transform = ''; }
    dioxus.send(JSON.stringify({ op: 'drag', note: 'cancel' }));
    suppressClickUntil = Date.now() + 400;
    d.unit.addEventListener('transitionend', onReturnEnd);
    d.returnTimer = setTimeout(finishCancel, 340);
  }
  function onReturnEnd(e) {
    if (e.propertyName !== 'translate' && e.propertyName !== 'transform') return;
    finishCancel();
  }
  function finishCancel() {
    const d = drag;
    if (!d || d.phase !== 'return') return;
    d.phase = 'done';
    clearTimeout(d.returnTimer);
    d.unit.removeEventListener('transitionend', onReturnEnd);
    removeDragListeners();
    teardownDragVisual();
    drag = null;
  }
  function removeDragListeners() {
    window.removeEventListener('pointermove', dragMove, true);
    window.removeEventListener('pointerup', dragUp, true);
    window.removeEventListener('pointercancel', dragCancelEv, true);
    window.removeEventListener('keydown', dragEsc, true);
    window.removeEventListener('blur', dragBlur);
  }
  function teardownDragVisual() {
    const d = drag;
    if (!d) return;
    d.unit.style.transition = 'none';
    d.unit.style.transform = '';
    d.unit.style.translate = '';
    d.unit.style.transformOrigin = '';
    d.unit.style.removeProperty('--mn-lift-x');
    d.unit.style.removeProperty('--mn-lift-y');
    d.unit.style.removeProperty('--mn-lift-w');
    d.unit.style.removeProperty('--mn-lift-h');
    d.unit.style.removeProperty('--mn-lift-r');
    d.unit.style.transition = '';
    d.unit.classList.remove('mn-lifted');
    for (const [m] of d.shifted) {
      m.u.style.transform = '';
      m.u.classList.remove('mn-shift');
    }
    document.body.classList.remove('mn-drag-active');
  }
  function teardownDrag() {
    if (!drag) return;
    cancelAnimationFrame(drag.raf);
    clearTimeout(drag.settleTimer);
    clearTimeout(drag.returnTimer);
    drag.unit.removeEventListener('transitionend', onSettleEnd);
    drag.unit.removeEventListener('transitionend', onReturnEnd);
    removeDragListeners();
    teardownDragVisual();
    drag = null;
  }
  bridgeDisposers.push(() => { teardownDrag(); clearPress(); });
  // ---------- 按压状态机（起拖手势） ----------
  let press = null;
  function clearPress() {
    if (!press) return;
    if (press.timer) clearTimeout(press.timer);
    if (press.noSelectEl) press.noSelectEl.style.userSelect = '';
    // 武装呈现收口（tune_longpress_feel）：拾起/取
    // 消/松手诸路同经本点摘 .mn-pressing；拾起路由
    // 在 clearPress 之后另挂 .mn-lifted 接棒呈现。
    press.unit.classList.remove('mn-pressing');
    press.unit.style.removeProperty('--mn-press-dur');
    press = null;
  }
  // 武装呈现挂载：充能时长 = 本次武装规格（触摸
  // 480 / 桌面文本 280），editor.css .mn-pressing
  // 消费 --mn-press-dur 与 --press-p。
  function armPressVisual(unit, ms) {
    unit.style.setProperty('--mn-press-dur', ms + 'ms');
    unit.classList.add('mn-pressing');
  }
  // 按压机决策回传（红线第 9 条）：武装/移动取消/
  // 系统取消经 drag op 逐事件记行（dispatch.rs 收
  // 口记 drag 行），与 pickup/drop/cancel 同通道；
  // 不走 mnNote——其同代去重口径会吞重复决策。
  function pressNote(note) {
    dioxus.send(JSON.stringify({ op: 'drag', note }));
  }
  root.addEventListener('pointerdown', (e) => {
    // 卡片编辑态退出（卡片交互专项）：点编辑卡之外的区
    // 域即退出编辑态（点菜单面板本身不退——点「编辑」进
    // 入另一卡由菜单处理覆盖同一信号；点编辑卡自身不
    // 退）。卡自身的会话层（图文底表——从该卡打开、关
    // 后应回到该卡的编辑会话）不算卡外。与按压状态机
    // 相互独立，先于其判定。
    const edEl = root.querySelector('.blk-wrap.card-editing');
    if (edEl && e.target && !edEl.contains(e.target)
      && !(e.target.closest && e.target.closest('.card-menu-panel, .image-text-sheet, .image-text-sheet-backdrop'))) {
      dioxus.send(JSON.stringify({ op: 'cardEditExit' }));
    }
    clearPress();
    if (drag || composing || e.isPrimary === false) return;
    if (e.pointerType === 'mouse' && e.button !== 0) return;
    const t = e.target;
    if (!t || !t.closest) return;
    if (t.closest('button, input, textarea, select, label, .todo-checkbox')) return;
    const u = unitOf(t);
    if (!u) return;
    const kind = unitKind(u);
    if (e.pointerType === 'mouse') {
      press = { unit: u, pointerId: e.pointerId, x: e.clientX, y: e.clientY, type: 'mouse', kind, timer: 0 };
      if (kind === 'text') {
        armPressVisual(u, 280);
        pressNote('press arm mouse');
        // 文本块静止 hold 280ms 拾起；拾起瞬间选区锚在
        // 本块则清选区（浮块不带选区走）。
        press.timer = setTimeout(() => {
          const p = press;
          clearPress();
          if (!p || composing) return;
          const sel = window.getSelection();
          if (sel && sel.rangeCount && p.unit.contains(sel.anchorNode)) sel.removeAllRanges();
          pickup(p.unit, p.pointerId, p.x, p.y);
        }, 280);
      }
    } else {
      // touch / pen 长按 480ms：文本块光标在本块内不武
      // 装（选词接管）；光标不在本块时按下即给该单元临
      // 时 user-select:none，防系统选区抢跑（仅本次按压，
      // 双击选词不受影响）。
      if (kind === 'text' && caretInUnit(u)) {
        mnNote('drag veto: caret in text unit (touch)');
        return;
      }
      press = { unit: u, pointerId: e.pointerId, x: e.clientX, y: e.clientY, type: 'touch', kind, timer: 0 };
      if (kind === 'text') { u.style.userSelect = 'none'; press.noSelectEl = u; }
      armPressVisual(u, 480);
      pressNote('press arm touch');
      press.timer = setTimeout(() => {
        const p = press;
        clearPress();
        if (!p || composing) return;
        pickup(p.unit, p.pointerId, p.x, p.y);
      }, 480);
    }
  });
  root.addEventListener('pointermove', (e) => {
    if (!press || e.pointerId !== press.pointerId) return;
    const dx = e.clientX - press.x, dy = e.clientY - press.y;
    const d2 = dx * dx + dy * dy;
    if (press.type === 'touch') {
      if (d2 > 100) { pressNote('press cancel move'); clearPress(); }
      return;
    }
    // 桌面：原子/组合块移动 ≥6px 即拾起；文本块 hold 中
    // 移动 >6px = 选词，本次按下永久放弃（不再武装，待
    // 下次 pointerdown）。
    if (press.kind === 'text') {
      if (d2 > 36) {
        mnNote('drag veto: text press moved >6px (selection)');
        pressNote('press cancel move');
        clearPress();
      }
    } else if (d2 >= 36) {
      const p = press;
      clearPress();
      if (pickup(p.unit, p.pointerId, p.x, p.y) && drag) {
        drag.x = e.clientX; drag.y = e.clientY;
      }
    }
  });
  root.addEventListener('pointerup', clearPress);
  // 手势被滚动接管/系统打断时同步清画布点按记录，不留陈
  // 旧 canvasTap 给后续 pointerup 误用（位移判据为第二道）。
  root.addEventListener('pointercancel', (e) => { canvasTap = null; canvasEcho = null; if (press) pressNote('press cancel sys'); clearPress(); });
  // 触摸拖动期间禁滚（非被动 touchmove 的 preventDefault 是
  // 指针事件下唯一可靠的止滚手段）。
  root.addEventListener('touchmove', (e) => {
    if (drag) e.preventDefault();
  }, { passive: false });
  // 原生拖拽拦截：press 武装或拖动中时，图片/链接的浏
  // 览器原生拖拽会以 pointercancel 抢走手势，编辑区内一
  // 律拦下；无 press 的场合（如已成形的选区被直接拖动）
  // 不拦，保留原生文本拖放。外部文件拖入走 dragover/
  // drop，不受 dragstart 拦截影响。
  root.addEventListener('dragstart', (e) => {
    if ((drag || press) && e.target && e.target.closest && e.target.closest('.editor-body')) e.preventDefault();
  });

  // 斜杠面板跟随重锚（原版面板在场期间的全局监听同构）：面
  // 板（含链接表单，同 id）在场时，滚动（capture 阶段——独
  // 立双栏的栏内容器滚动不冒泡到 window，旧 S3 只认 window
  // 滚动、栏内滚动实测脱节 gap 210）、窗口与 visualViewport
  // 的 scroll/resize、document selectionchange 都经 rAF 节流
  // 重算锚点，发 slashPos 只更新坐标。守卫（S6 根治点）：当
  // 前选区必须仍在调用块内才重锚——选区已离开（焦点落链接
  // 表单 input）时锚点保持不动，失焦回顶的滚动不得再改写
  // 表单锚点。坐标未变不发（Diag 只记真实更新）。
  let slashFollowBid = null;
  let slashFollowRaf = 0;
  let slashFollowLast = null;
  function requestSlashFollow() {
    if (slashFollowRaf) return;
    slashFollowRaf = requestAnimationFrame(() => {
      slashFollowRaf = 0;
      if (!slashFollowBid || !document.getElementById('slash-panel')) return;
      const el = root.querySelector('[data-bid="' + slashFollowBid + '"]');
      if (!el) return;
      const sel = window.getSelection();
      if (!sel || !sel.rangeCount || !sel.focusNode || !el.contains(sel.focusNode)) return;
      const a = slashCaretAnchor(el);
      if (slashFollowLast
        && Math.abs(a.x - slashFollowLast.x) < 0.5
        && Math.abs(a.y - slashFollowLast.y) < 0.5
        && Math.abs(a.b - slashFollowLast.b) < 0.5) return;
      slashFollowLast = a;
      dioxus.send(JSON.stringify({ op: 'slashPos', id: slashFollowBid, x: a.x, y: a.y, b: a.b }));
    });
  }
  onGlobal(document, 'scroll', requestSlashFollow, true);
  onGlobal(window, 'resize', requestSlashFollow);
  onGlobal(document, 'selectionchange', requestSlashFollow);
  if (window.visualViewport) {
    onGlobal(window.visualViewport, 'scroll', requestSlashFollow);
    onGlobal(window.visualViewport, 'resize', requestSlashFollow);
  }
  bridgeDisposers.push(() => {
    if (slashFollowRaf) cancelAnimationFrame(slashFollowRaf);
    slashFollowRaf = 0;
  });

  window.__mnSyncAll = () => collectSync();
  window.__mnStripSlash = (bid) => {
    resetComposing('slash-apply-strip', bid);
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return '';
    stripSlash(el);
    // D-11：除剥离后 HTML 外带回令牌起点 pos（点击路径的
    // 转换落点用）；只用副作用的调用方（链接提交）忽略
    // 返回值，形状变更无碍。
    return JSON.stringify({ html: el.innerHTML, pos: el.__mnStrip ? el.__mnStrip.pos : 0 });
  };
  // 斜杠面板滚动跟随（滚动审计 S3）：返回光标当前视口 rect。
  // 与 slashPos 跟随同守卫：选区不在调用块内返回 null（消费
  // 端跳过），绝不用块 rect 兜底改写锚点（S6 根治点）；量测
  // 走统一 helper slashCaretAnchor。
  window.__mnSlashAnchor = (bid) => {
    const el = root.querySelector('[data-bid="' + bid + '"]');
    if (!el) return null;
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !sel.focusNode || !el.contains(sel.focusNode)) return null;
    slashFollowBid = bid;
    const a = slashCaretAnchor(el);
    slashFollowLast = a;
    return a;
  };
  return null;

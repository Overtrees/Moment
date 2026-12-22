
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
    // 全选 Range 锚在首单元外侧（预览/原子边界，线 M）时
    // 锚点无 data-bid：回落选区内首个可编辑块作守卫入口
    // 块，否则 keydown/paste 守卫因 el 落空整段失效。
    const sel = window.getSelection();
    if (sel && sel.anchorNode && root.contains(sel.anchorNode)) {
      const b = nodeBlockEl(sel.anchorNode);
      if (b) return b;
      if (sel.rangeCount && !sel.isCollapsed) {
        const r = sel.getRangeAt(0);
        const hit = editableBlocks().find((e) => r.intersectsNode(e));
        if (hit) return hit;
      }
    }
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

  // ── 光标可见性单源（fix_web_keyboard_caret_visibility）──
  // 病灶（2026-12-15 同族审计实测）：软键盘升起只缩
  // visualViewport、innerHeight 不变（无 interactive-widget
  // 的覆盖式键盘），旧 ensureVisible 拿 innerHeight 判界恒
  // 判「可见」、vv resize 无任何光标避让监听——点正文下半
  // 屏进编辑后键盘盖住打字行，页面不上推（探针量测：vv
  // 852→500 后光标底缘超 vv 底缘 +44、scrollY 不动，续打
  // 仍 +44）；文末行更无滚动余量（底距仅 safe+32，滚到
  // 底光标底缘仍在 innerHeight-113、键盘顶之下）。且程序
  // focus() 无 preventScroll 时浏览器把整游程宿主顶滚入
  // 视口（scrollY 301→0），兼容 click 随之串到邻段。
  // 机制整替：①程序聚焦恒 preventScroll（focusHost 单
  // 点），滚动只归本机制按光标行几何决策；②判界恒走
  // visualViewport 带 [offsetTop, offsetTop+height]（与斜
  // 杠面板定位同口径），光标底缘越带底-12 / 顶缘越带顶
  // +8 才按差值滚正确滚动器（独立双栏栏容器 / window）；
  // 带底先扣 iOS 系统表单附件栏悬浮占用（vvBand 单源，
  // fix_web_ios_accessory_caret_occlusion，见下）；
  // ③键盘高同步为 --mn-kb-h 撑编辑页底距（editor.css 消
  // 费），文末行也有上推余量；④触发面 = 程序落焦
  // （__mnFocus）+ vv/window resize（键盘升降）+ 折叠光
  // 标 selectionchange（打字换行/回车续行跟随）+ 内容几
  // 何落定 geom-settle（fix_web_geom_settle_reveal：键盘
  // 在位时上方内容异步定高——图片载入/占位转正/卡片骨架
  // 转正/字体落定——把光标行顶出 vv 带，旧三触发面无一
  // 覆盖、续打才恢复；ResizeObserver 守内容面高度、尾缘
  // 防抖后单点重裁决）。用户手势滚走后 geom-settle 不强
  // 拉回（手势分类守卫，见下），选区/落焦/键盘升降属光
  // 标意图、清账后仍按既有触发面跟随；scroll 本身不在触
  // 发面、非折叠选区不抢，平台已自行揭示时差值 ≤0 恒空
  // 转、不与 Safari 双推。
  function focusHost(el) {
    const host = hostOf(el);
    if (!host || !host.focus) return host;
    try { host.focus({ preventScroll: true }); }
    catch (_) { host.focus(); }
    return host;
  }
  // iOS 系统表单附件栏遮挡预留（fix_web_ios_accessory_
  // caret_occlusion，用户 2026-12-22 真机照片：输入态光
  // 标行基本都被键盘上方白胶囊栏 ^∨✓ 挡住；线 F 定性栏
  // 为 WKFormAccessoryView、Web 侧去不掉）。定因：vv 高
  // 度只扣键盘本体，iOS 26+ 悬浮胶囊栏（约 44pt 栏体+
  // 上下边距）浮在键盘上方、覆盖 vv 带底部内容区——旧
  // 判界把光标底缘停在 vv 底-12，光标行（行高约 26）整
  // 行落在胶囊栏后。栏高无 Web API 可量（vv 不含其占
  // 用、safe-area 不报），故判据认实测占用：软键盘实测
  // 升起（vv 扣减 kbRaw>=120，工具栏伸缩的数十 px 抖动
  // 不触发）且平台为 iOS（iPhone/iPad/iPod UA，或 iPad
  // 桌面 UA 的 Macintosh+多点触摸；版本可读且 <26 时栏
  // 为贴键盘附着式、vv 带底已在其上，不预留）才扣预留
  // 量；预留量 56 为栏体+边距下限（iPad 附着带实报
  // 56pt 同量级），决策行 acc= 留账供真机校准。桌面/
  // Android 无此栏恒 0、不误伤。键盘升起判据认 vv 带
  // 底相对无键盘基线的收缩量而非 innerHeight 差：真机
  // 2026-12-22 13:03 日志实证 iOS Safari 为 resize 型
  // 键盘（innerHeight 与 vv 同缩、kbRaw 恒 0，vvBottom
  // 695→632/603 决策行 kb=0 acc=0），旧判据预留永不
  // 触发。基线按宽度认历史最大带底（旋转/分屏换宽即
  // 重学，工具栏数十 px 伸缩低于阈值不入账），编辑聚
  // 焦期收缩 >=120 才判键盘升起。扣减在 vvBand 单源：
  // 光标判界、落点复检、原子/面面板钳制（apply 双消费
  // 方）与 --mn-kb-h 底距（kb 含预留，文末行上推余量
  // 同步够高）全走有效带底，不在消费方各加常数。
  const IOS_ACCESSORY_RESERVE = 56;
  function accessoryReserve(kbRaw) {
    if (kbRaw < 120) return 0;
    const ua = navigator.userAgent || '';
    const isIos = /iPhone|iPad|iPod/.test(ua)
      || (/Macintosh/.test(ua) && (navigator.maxTouchPoints || 0) > 1);
    if (!isIos) return 0;
    const m = /CPU (?:iPhone )?OS (\d+)[_.]/.exec(ua);
    if (m && parseInt(m[1], 10) < 26) return 0;
    return IOS_ACCESSORY_RESERVE;
  }
  let vvBase = { w: 0, bottom: 0 };
  function vvBand() {
    const vv = window.visualViewport;
    if (vv && vv.height > 0) {
      const rawBottom = (vv.offsetTop || 0) + vv.height;
      const kbRaw = Math.max(0, window.innerHeight - rawBottom);
      const w = window.innerWidth;
      if (vvBase.w !== w) vvBase = { w, bottom: rawBottom };
      const editing = document.activeElement
        && root.contains(document.activeElement);
      if (rawBottom > vvBase.bottom) vvBase.bottom = rawBottom;
      const shrink = Math.max(kbRaw, vvBase.bottom - rawBottom);
      const acc = accessoryReserve(editing ? shrink : kbRaw);
      return { top: vv.offsetTop || 0, bottom: rawBottom - acc,
        kb: kbRaw + acc, acc };
    }
    return { top: 0, bottom: window.innerHeight, kb: 0, acc: 0 };
  }
  let kbVarLast = -1;
  function syncKbVar() {
    const kb = Math.round(vvBand().kb);
    if (Math.abs(kb - kbVarLast) <= 1) return kb;
    kbVarLast = kb;
    if (kb > 0) document.documentElement.style.setProperty('--mn-kb-h', kb + 'px');
    else document.documentElement.style.removeProperty('--mn-kb-h');
    return kb;
  }
  bridgeDisposers.push(() => {
    document.documentElement.style.removeProperty('--mn-kb-h');
    kbVarLast = -1;
  });
  function caretFocusRect() {
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !sel.focusNode || !root.contains(sel.focusNode)) return null;
    try {
      const probe = document.createRange();
      probe.setStart(sel.focusNode, sel.focusOffset);
      probe.collapse(true);
      const rects = probe.getClientRects();
      if (rects && rects.length) return rects[rects.length - 1];
      const r = probe.getBoundingClientRect();
      if (r && (r.height || r.top || r.bottom)) return r;
      // 无矩形兜底只认同文本节点相邻字符的行矩形
      // （fix_web_selection_reveal_conflict）：旧口径回落
      // 父元素矩形（整块高），reveal 按元素顶算 delta 过
      // 冲大位移（真机 19:36:09 delta=-1687、光标落键盘
      // 下 gapAfter=-157）。元素矩形不是光标行几何，量
      // 不到行矩形就不滚（下一次 selectionchange/落焦
      // 重量），绝不拿块几何冒充光标行。
      const fn = sel.focusNode;
      if (fn.nodeType === 3 && fn.textContent.length) {
        const cp = document.createRange();
        if (sel.focusOffset > 0) cp.setStart(fn, sel.focusOffset - 1);
        else cp.setEnd(fn, 1);
        const cr = cp.getBoundingClientRect();
        if (cr && (cr.height || cr.top || cr.bottom)) return cr;
      }
    } catch (_) {}
    return null;
  }
  // 手动滚动守卫（geom-settle 专用，与 iOS KBAVOID 手势
  // 分类同义）：只认手势期位移为手动滚动——滚轮、触摸纵
  // 移、指针按压拖动、非编辑态翻页键；程序滚动与浏览器
  // 滚动锚定不记账。按滚动器（window / 栏）记账，几何补
  // 推只查光标所在滚动器；选区变化/落焦/键盘升降是光标
  // 意图，清账后既有触发面照常跟随。
  const geomManualScrollers = new Set();
  const scrollerKeyOf = (el) => {
    const col = el && el.closest ? el.closest('.editor-column') : null;
    return col ? 'col:' + (col.dataset.editorColumn || 'col') : 'window';
  };
  const markManualScroll = (target) => {
    if (target && root.contains(target)) geomManualScrollers.add(scrollerKeyOf(target));
  };
  onGlobal(window, 'wheel', (e) => markManualScroll(e.target), { passive: true });
  // 选区拖动状态（fix_web_selection_reveal_conflict）：
  // 指针/触摸在编辑区内按下且已位移（或选区已非折叠）
  // 即拖选进行中——reveal 在手指下滚动会与原生选区拖动
  // 互搏（内容在指针下移位、选区终点漂移、键盘振荡期
  // vv 触发连发大位移，2026-12-19 真机 19:36:09
  // delta=-1687）。拖选期 reveal 全抑制（skip-selecting
  // 决策行）、选区变化不认光标意图不清手动账；松手后
  // 一次落点复检补推（selReleasePending）。按下未位移
  // 的静止按压（长按成选前）同样抑制：按下即落折叠光
  // 标，reveal 在长按等待期滚动会带偏成选锚点。
  let selPtrDown = false;
  let selPtrMoved = false;
  let selReleasePending = false;
  const selPtrDownAt = (target) => {
    if (target && root.contains(target)) { selPtrDown = true; selPtrMoved = false; }
  };
  const selPtrMoveMark = () => { if (selPtrDown) selPtrMoved = true; };
  const selPtrUp = () => {
    if (!selPtrDown) return;
    selPtrDown = false;
    selPtrMoved = false;
    const sel = window.getSelection();
    // 松手复检只认松手时选区非折叠（拖选/长按成选落点）。
    // 块拖动拾起清选区、落点时选区折叠，不触发复检滚动
    // （落位帧差门）；拖选回折叠的落点由折叠光标意图路径
    // 覆盖，不需复检。
    const rangeNow = !!(sel && sel.rangeCount && !sel.isCollapsed
      && sel.focusNode && root.contains(sel.focusNode));
    if (rangeNow) {
      selReleasePending = true;
      requestCaretVisible('selection');
    }
  };
  function selectionDragActive() {
    if (!selPtrDown) return false;
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !sel.focusNode || !root.contains(sel.focusNode)) return false;
    return true;
  }
  // 指针会话终止单点（fix_web_caret_follow_stuck_drag，
  // 2026-12-22 真机 18:25:27）：长按调系统粘贴菜单时
  // touchend/pointerup 被系统面吞掉不达页面，selPtrDown
  // 永久滞留——粘贴后光标落键盘下（caretBottom=659>
  // vvBottom=506）reveal 仍 skip selection-drag，后续
  // 打字/selection/vv 全被同一滞留态挡住不跟随。拖选是
  // 指针会话：内容事件（粘贴/输入/按键）与焦点离开
  // （失焦/切后台）发生即会话必已结束，清账；内容事件
  // 后补一次落点复检（粘贴插入的 focus reveal 随后到，
  // 本复检只兜插入已落、光标在带外的情形）。
  const endSelPtrSession = (reason, reveal) => {
    if (!selPtrDown) return;
    selPtrDown = false;
    selPtrMoved = false;
    mnNote('caret drag session end reason=' + reason);
    if (reveal) requestCaretVisible('focus');
  };
  onGlobal(document, 'paste', (e) => {
    if (e.target && root.contains(e.target)) endSelPtrSession('paste', true);
  }, true);
  onGlobal(document, 'input', (e) => {
    if (e.target && root.contains(e.target)) endSelPtrSession('input', false);
  }, true);
  onGlobal(document, 'keydown', (e) => {
    if (e.target && root.contains(e.target)) endSelPtrSession('keydown', false);
  }, true);
  onGlobal(document, 'focusout', (e) => {
    if (!e.relatedTarget || !root.contains(e.relatedTarget)) {
      endSelPtrSession('focusout', false);
    }
  }, true);
  onGlobal(window, 'blur', () => endSelPtrSession('window-blur', false));
  onGlobal(document, 'visibilitychange', () => {
    if (document.hidden) endSelPtrSession('hidden', false);
  });
  let geomTouchY = null;
  onGlobal(window, 'touchstart', (e) => {
    geomTouchY = e.touches && e.touches[0] ? e.touches[0].clientY : null;
    selPtrDownAt(e.target);
  }, { passive: true });
  onGlobal(window, 'touchmove', (e) => {
    const y = e.touches && e.touches[0] ? e.touches[0].clientY : null;
    if (y !== null && geomTouchY !== null && Math.abs(y - geomTouchY) > 8) {
      markManualScroll(e.target);
      selPtrMoveMark();
    }
  }, { passive: true });
  onGlobal(window, 'touchend', () => { geomTouchY = null; selPtrUp(); }, { passive: true });
  onGlobal(window, 'touchcancel', () => { geomTouchY = null; selPtrUp(); }, { passive: true });
  let geomPtr = null;
  onGlobal(window, 'pointerdown', (e) => {
    geomPtr = { y: e.clientY, t: e.target };
    selPtrDownAt(e.target);
  }, { passive: true });
  onGlobal(window, 'pointermove', (e) => {
    if (geomPtr && e.buttons && Math.abs(e.clientY - geomPtr.y) > 8) {
      markManualScroll(geomPtr.t);
      selPtrMoveMark();
    }
  }, { passive: true });
  onGlobal(window, 'pointerup', () => { geomPtr = null; selPtrUp(); }, { passive: true });
  onGlobal(window, 'pointercancel', () => { geomPtr = null; selPtrUp(); }, { passive: true });
  onGlobal(window, 'keydown', (e) => {
    if (e.key !== 'PageDown' && e.key !== 'PageUp' && e.key !== 'Home' && e.key !== 'End') return;
    const a = document.activeElement;
    if (a && (a.isContentEditable || a.tagName === 'INPUT' || a.tagName === 'TEXTAREA')) return;
    geomManualScrollers.add('window');
  });
  // geom-settle 决策行（L1 编辑会话裁决单点，2026-12-07
  // 分级）：只记裁决结果一行、同结果 1 秒限频，不记几何
  // 流水、不扩相邻面。
  let geomNoteLastAt = 0;
  let geomNoteLastOutcome = '';
  function geomDecisionNote(outcome, text) {
    const now = Date.now();
    if (outcome === geomNoteLastOutcome && now - geomNoteLastAt < 1000) return;
    geomNoteLastOutcome = outcome;
    geomNoteLastAt = now;
    mnNote(text);
  }
  // 滚动仲裁（fix_web_kb_dismiss_scroll_jitter）：reveal 只认
  // 光标意图触发——程序落焦、选区光标位移（点按/打字）、
  // 键盘升起跃迁（kb 升 >60，或同宽 vv 高骤降 >120 覆盖
  // resize 型键盘）、旋转（宽变）。工具栏伸缩的 vv 抖动、
  // 收键盘的 vv 回涨、转场期 resize 都不是光标意图：手动
  // 滚动账在位时一律不抢滚（skip-manual）；失焦真离开
  // （S8 回顶已执行）后会话结束、reveal 全抑制
  // （skip-session）；转场 leaving 期抑制（skip-transition）。
  // 旧口径 vv-resize 清手动账且自身无守卫：收键盘 vv 回涨
  // 把 S8 回顶拽回光标处与 forceTop 重试互搏、手动滚动期
  // 工具栏 vv 连发把页面反复拽回光标（2026-12-18 真机
  // 日志 delta 递减链 306/235/138/1/104…）。
  let editSessionEnded = false;
  let editSessionEndedAt = 0;
  let arbLastKb = -1;
  let arbLastVvH = -1;
  let arbLastVvW = -1;
  let arbLastCaretNode = null;
  let arbLastCaretOffset = -1;
  function caretIntentOf(why) {
    const band = vvBand();
    const vv = window.visualViewport;
    const vvH = vv ? vv.height : window.innerHeight;
    const vvW = vv ? vv.width : window.innerWidth;
    let intent = false;
    if (why === 'focus') intent = true;
    else if (why === 'selection') {
      const sel = window.getSelection();
      // 选区意图只认折叠光标位移（点按/打字）：非折叠选
      // 区变化是选区操纵（拖选扩展/手柄调整），不是光标
      // 意图——旧口径拖选期焦点位移认意图清手动账，随后
      // vv/geom 触发在手指下滚页（fix_web_selection_
      // reveal_conflict）。拖选进行中折叠位移同样不认。
      if (sel && sel.isCollapsed && sel.focusNode && !selectionDragActive()
        && (sel.focusNode !== arbLastCaretNode || sel.focusOffset !== arbLastCaretOffset)) intent = true;
    } else if (why === 'vv-resize' || why === 'win-resize') {
      if (arbLastKb >= 0 && band.kb - arbLastKb > 60) intent = true;
      else if (arbLastVvW >= 0 && vvW !== arbLastVvW) intent = true;
      else if (arbLastVvH > 0 && arbLastVvH - vvH > 120) intent = true;
    }
    arbLastKb = band.kb;
    arbLastVvH = vvH;
    arbLastVvW = vvW;
    const sel2 = window.getSelection();
    if (sel2 && sel2.focusNode) {
      arbLastCaretNode = sel2.focusNode;
      arbLastCaretOffset = sel2.focusOffset;
    }
    return intent;
  }
  function ensureCaretVisible(why, intent, allowRange) {
    if (composing) return;
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || (!sel.isCollapsed && why !== 'focus' && !allowRange)) return;
    const rect = caretFocusRect();
    if (!rect || (!rect.height && !rect.top && !rect.bottom)) return;
    // 拖选抑制（fix_web_selection_reveal_conflict）：手指
    // 按下拖选期间 reveal 不滚页——原生选区拖动自带边缘
    // 自动滚动，程序滚动只会让内容在指针下移位、选区终
    // 点漂移。松手落点复检（allowRange）不在抑制内。
    if (!allowRange && selectionDragActive()) {
      geomDecisionNote('skip-selecting', 'caret visible skip why=' + why + ' reason=selection-drag'
        + ' caretBottom=' + Math.round(rect.bottom)
        + ' vvBottom=' + Math.round(vvBand().bottom)
        + ' kb=' + Math.round(vvBand().kb));
      return;
    }
    const band = vvBand();
    const anchorEl = sel.focusNode.nodeType === 1
      ? sel.focusNode : sel.focusNode.parentElement;
    const col = anchorEl && anchorEl.closest
      ? anchorEl.closest('.editor-column') : null;
    const colScrolls = col && col.scrollHeight > col.clientHeight + 1
      && /auto|scroll/.test(getComputedStyle(col).overflowY);
    // 固定面光标守卫：光标落在 position:fixed 祖先内
    // （底表/弹窗输入面）时窗口滚动移不动它，推滚只
    // 累积偏移、关表焦点回落再叠加 overshoot 把卡片
    // 图推出视口（probe_card_menu ③ 实证：sheet 关
    // 闭 selection/settle 各推 12px gapAfter 恒 0，
    // focus_return 后 img 落 y=-268）。固定面光标不
    // 推滚、留决策行。
    let fixedCaret = false;
    for (let n = anchorEl; n && n !== root; n = n.parentElement) {
      if (getComputedStyle(n).position === 'fixed') { fixedCaret = true; break; }
    }
    if (fixedCaret) {
      geomDecisionNote('skip-fixed', 'caret visible skip why=' + why + ' reason=fixed-caret'
        + ' caretBottom=' + Math.round(rect.bottom)
        + ' vvBottom=' + Math.round(band.bottom)
        + ' kb=' + Math.round(band.kb));
      return;
    }
    if (document.querySelector('.editor-stage.leaving')) {
      geomDecisionNote('skip-transition', 'caret visible skip why=' + why + ' reason=transition'
        + ' caretBottom=' + Math.round(rect.bottom)
        + ' vvBottom=' + Math.round(band.bottom)
        + ' kb=' + Math.round(band.kb));
      return;
    }
    if (editSessionEnded) {
      const ae = document.activeElement;
      if (ae && root.contains(ae)) editSessionEnded = false;
      else {
        // 转运例外（fix_web_slash_insert_reveal）：斜杠面板
        // 点按失焦后焦点恢复前的窗口里卡片定高，geom-settle
        // 仍须补推——面板在位或失焦后 1200ms 内、选区仍在
        // root 时放行 geom-settle；vv/win/selection 拽回源
        // 一律抑制。窗口外定高不抢滚动（会话真结束）。
        const transit = why === 'geom-settle'
          && sel.focusNode && root.contains(sel.focusNode)
          && (document.getElementById('slash-panel')
            || Date.now() - editSessionEndedAt < 1200);
        if (!transit) {
          geomDecisionNote('skip-session', 'caret visible skip why=' + why + ' reason=session-ended'
            + ' caretBottom=' + Math.round(rect.bottom)
            + ' vvBottom=' + Math.round(band.bottom)
            + ' kb=' + Math.round(band.kb));
          return;
        }
      }
    }
    if (!intent && geomManualScrollers.has(scrollerKeyOf(anchorEl))) {
      geomDecisionNote('skip-manual', 'caret visible skip why=' + why + ' reason=user-scrolled'
        + ' caretBottom=' + Math.round(rect.bottom)
        + ' vvBottom=' + Math.round(band.bottom)
        + ' gap=' + Math.round(band.bottom - rect.bottom)
        + ' kb=' + Math.round(band.kb)
        + ' scroller=' + (colScrolls ? 'column' : 'window'));
      return;
    }
    if (why === 'geom-settle') {
      // 几何补推只在编辑会话中裁决：覆盖式键盘在位
      // （kb>0）、编辑宿主聚焦（resize 型键盘 vv 与
      // innerHeight 同缩、kb 恒 0，靠聚焦判编辑会话），
      // 或选区仍在编辑器内（焦点转运期：斜杠面板点按
      // 失焦、键盘下落、focus_req 未落的窗口里选区仍在
      // root 内——fix_web_slash_insert_reveal 定因：转运
      // 期卡片定高被本门静默丢弃、焦点恢复又因
      // caret-in-block 跳过落焦触发，光标行被推出带外
      // 无补推）；会话外（选区与焦点都已离开）定高不抢
      // 滚动，丢弃留决策行不静默。
      const editing = band.kb > 0
        || (document.activeElement && root.contains(document.activeElement))
        || (sel.focusNode && root.contains(sel.focusNode));
      if (!editing) {
        geomDecisionNote('skip-noedit', 'caret visible skip why=geom-settle reason=no-editing'
          + ' caretBottom=' + Math.round(rect.bottom)
          + ' vvBottom=' + Math.round(band.bottom)
          + ' gap=' + Math.round(band.bottom - rect.bottom)
          + ' kb=' + Math.round(band.kb)
          + ' scroller=' + (colScrolls ? 'column' : 'window'));
        return;
      }
      // 手动滚动守卫已由仲裁单点统一裁决（上 skip-manual），
      // 本处只留编辑会话门。
    }
    // 独立滚动栏的可见区是栏 rect 与 vv 带的交集：只认 vv
    // 带时光标落在栏折叠外、vv 带内会误判可见不补推（线 P
    // 双栏面）。栏滚动时判界收紧至交集，滚动量仍按差值。
    let effTop = band.top;
    let effBottom = band.bottom;
    if (colScrolls) {
      const cr = col.getBoundingClientRect();
      effTop = Math.max(effTop, cr.top);
      effBottom = Math.min(effBottom, cr.bottom);
    }
    let delta = 0;
    if (rect.bottom > effBottom - 12) delta = rect.bottom - (effBottom - 12);
    else if (rect.top < effTop + 8) delta = rect.top - (effTop + 8);
    if (!delta) return;
    // 滚动量向外取整：分数像素布局（图片自然高折算等）
    // 下原样滚动会被滚动器钳到整数、终局边距差 1px
    // （gap=11 实测）；下滚 ceil / 上滚 floor 使终局边距
    // 恒达令牌值（底 12 / 顶 8）。
    delta = delta > 0 ? Math.ceil(delta) : Math.floor(delta);
    if (colScrolls) {
      col.scrollTop += delta;
    } else {
      // 编排滚动打标（与失焦回顶同口径）：免 Rust 侧
      // 「滚动即关菜单」把斜杠/菜单链误关。
      window.__mnProgScroll = { y: (window.scrollY || 0) + delta, until: Date.now() + 600 };
      window.scrollBy(0, delta);
    }
    const after = caretFocusRect();
    const noteText = 'caret visible scroll why=' + why + (allowRange ? ' rel=1' : '')
      + ' delta=' + Math.round(delta)
      + ' caretBottom=' + Math.round(rect.bottom)
      + ' vvBottom=' + Math.round(band.bottom)
      + ' gapAfter=' + (after ? Math.round(effBottom - after.bottom) : -999)
      + ' kb=' + Math.round(band.kb) + ' acc=' + Math.round(band.acc || 0)
      + ' scroller=' + (colScrolls ? 'column' : 'window');
    if (why === 'geom-settle') geomDecisionNote('scroll', noteText);
    else mnNote(noteText);
    scheduleRevealRecheck(why, !!intent, !!allowRange);
  }
  // 落点复检（fix_web_slash_insert_reveal，与 iOS 线 G
  // scheduleRevealRecheck 同语义）：reveal 量测时卡片高
  // 度未落定（骨架→落定）或滚动锚定补偿会使实际落点
  // 仍在带外且无后续触发面——滚动后 150ms 复量、仍在
  // 带外再推，至多 3 轮；reveal 后用户手势滚走（手动
  // 账新增）即停，不强拉。达标留 L1 行认落点事实。
  let revealRecheckTimer = 0;
  let revealRecheckLeft = 0;
  let revealManualMarkAtStart = 0;
  let revealRecheckRange = false;
  function scheduleRevealRecheck(why, fresh, allowRange) {
    revealRecheckRange = !!allowRange;
    if (fresh) {
      revealManualMarkAtStart = geomManualScrollers.size;
      revealRecheckLeft = 3;
    } else if (revealRecheckLeft < 1) {
      revealRecheckLeft = 1;
    }
    if (revealRecheckTimer) clearTimeout(revealRecheckTimer);
    revealRecheckTimer = setTimeout(() => {
      revealRecheckTimer = 0;
      if (geomManualScrollers.size > revealManualMarkAtStart) return;
      // 锚定补偿的程序性回滚不算用户接管（复检正是为它
      // 设的）；用户接管恒有手势账，上行已停链。
      const sel = window.getSelection();
      if (!sel || !sel.rangeCount || (!sel.isCollapsed && !revealRecheckRange)) return;
      const rect = caretFocusRect();
      if (!rect || (!rect.height && !rect.top && !rect.bottom)) return;
      const band = vvBand();
      if (rect.bottom <= band.bottom - 12 && rect.top >= band.top + 8) {
        geomDecisionNote('verified', 'caret visible verified why=' + why
          + ' caretBottom=' + Math.round(rect.bottom)
          + ' vvBottom=' + Math.round(band.bottom)
          + ' gap=' + Math.round(band.bottom - rect.bottom)
          + ' kb=' + Math.round(band.kb) + ' acc=' + Math.round(band.acc || 0));
        return;
      }
      if (revealRecheckLeft <= 0) return;
      revealRecheckLeft -= 1;
      ensureCaretVisible('geom-settle', false, revealRecheckRange);
    }, 150);
  }
  let caretVisRaf = 0;
  let caretVisWhy = '';
  let caretVisIntent = false;
  let caretVisRange = false;
  function requestCaretVisible(why) {
    // 只有光标意图触发清手动守卫账并复活编辑会话；工具栏
    // vv 抖动、收键盘 vv 回涨、geom-settle 都不清账。拖选
    // 松手复检是一次性光标意图：认焦点端落点补推（含非
    // 折叠选区），消费后即失效。
    let intent = caretIntentOf(why);
    let range = false;
    if (why === 'selection' && selReleasePending) {
      selReleasePending = false;
      intent = true;
      range = true;
    }
    if (intent) {
      geomManualScrollers.clear();
      editSessionEnded = false;
    }
    caretVisWhy = why;
    caretVisIntent = caretVisIntent || intent;
    caretVisRange = caretVisRange || range;
    if (caretVisRaf) return;
    caretVisRaf = requestAnimationFrame(() => {
      caretVisRaf = 0;
      const w = caretVisWhy;
      const it = caretVisIntent;
      const rg = caretVisRange;
      caretVisWhy = '';
      caretVisIntent = false;
      caretVisRange = false;
      syncKbVar();
      ensureCaretVisible(w, it, rg);
    });
  }
  bridgeDisposers.push(() => {
    if (caretVisRaf) cancelAnimationFrame(caretVisRaf);
    caretVisRaf = 0;
    caretVisWhy = '';
    caretVisRange = false;
    selPtrDown = false;
    selPtrMoved = false;
    selReleasePending = false;
    revealRecheckRange = false;
    if (revealRecheckTimer) clearTimeout(revealRecheckTimer);
    revealRecheckTimer = 0;
    revealRecheckLeft = 0;
  });
  if (window.visualViewport) {
    onGlobal(window.visualViewport, 'resize', () => requestCaretVisible('vv-resize'));
  }
  onGlobal(window, 'resize', () => requestCaretVisible('win-resize'));
  onGlobal(document, 'selectionchange', () => requestCaretVisible('selection'));
  // 内容几何落定观察（fix_web_geom_settle_reveal）：观察面
  // = .editor-body + 其直子 + 各栏直子——单栏/流式双栏
  // 由体与直子高度变化捕获，独立双栏栏高恒定、由栏直子
  // （run-host/blk-wrap/list-wrap）高度变化捕获；图卡、
  // 媒体、MD 预览、表格等异步定高最终都落到某个直子高
  // 度上。图片自然尺寸预留（imgsize）只覆盖已知尺寸，
  // 首次载入/解析失败/非图几何变化仍靠本机制兜底，故补
  // 推为根治、预留为减负。高度变化经尾缘防抖（50ms 静
  // 默、250ms 封顶）触发单点重裁决，补推只滚不改高、
  // 无自激环。观察集随 DOM 增删由 MutationObserver 刷
  // 新；无 ResizeObserver 的旧 WebKit 回落 MutationObserver
  // + load 捕获同触发。
  let geomSettleTimer = 0;
  let geomSettleFirstAt = 0;
  function scheduleGeomSettle() {
    const now = Date.now();
    if (!geomSettleFirstAt) geomSettleFirstAt = now;
    if (geomSettleTimer) clearTimeout(geomSettleTimer);
    const waitMs = Math.max(0, Math.min(50, 250 - (now - geomSettleFirstAt)));
    geomSettleTimer = setTimeout(() => {
      geomSettleTimer = 0;
      geomSettleFirstAt = 0;
      requestCaretVisible('geom-settle');
    }, waitMs);
  }
  const geomHeights = new Map();
  const geomObserved = new Set();
  let geomRO = null;
  let geomMO = null;
  let geomRefreshRaf = 0;
  function geomSurfaces() {
    const out = [];
    const body = root.querySelector('.editor-body');
    if (!body) return out;
    out.push(body);
    for (const child of body.children) out.push(child);
    body.querySelectorAll(':scope > .editor-column').forEach((colEl) => {
      for (const child of colEl.children) out.push(child);
    });
    return out;
  }
  function refreshGeomSurfaces() {
    if (!geomRO) return;
    const next = new Set(geomSurfaces());
    for (const el of Array.from(geomObserved)) {
      if (!next.has(el) || !el.isConnected) {
        geomRO.unobserve(el);
        geomObserved.delete(el);
        geomHeights.delete(el);
      }
    }
    for (const el of next) {
      if (!geomObserved.has(el)) {
        geomObserved.add(el);
        geomRO.observe(el);
      }
    }
  }
  if ('ResizeObserver' in window) {
    geomRO = new ResizeObserver((entries) => {
      let changed = false;
      for (const en of entries) {
        const h = en.borderBoxSize && en.borderBoxSize[0]
          ? en.borderBoxSize[0].blockSize : en.contentRect.height;
        const prev = geomHeights.get(en.target);
        geomHeights.set(en.target, h);
        if (prev === undefined || Math.abs(h - prev) >= 1) changed = true;
      }
      if (changed) scheduleGeomSettle();
    });
    refreshGeomSurfaces();
    if ('MutationObserver' in window) {
      geomMO = new MutationObserver(() => {
        if (geomRefreshRaf) return;
        geomRefreshRaf = requestAnimationFrame(() => {
          geomRefreshRaf = 0;
          refreshGeomSurfaces();
        });
      });
      geomMO.observe(root, { subtree: true, childList: true });
    }
  } else if ('MutationObserver' in window) {
    geomMO = new MutationObserver(() => scheduleGeomSettle());
    geomMO.observe(root, {
      subtree: true, childList: true, attributes: true,
      attributeFilter: ['style', 'class', 'src'],
    });
    root.addEventListener('load', scheduleGeomSettle, true);
  }
  bridgeDisposers.push(() => {
    if (geomRO) geomRO.disconnect();
    if (geomMO) geomMO.disconnect();
    if (geomRefreshRaf) cancelAnimationFrame(geomRefreshRaf);
    if (geomSettleTimer) clearTimeout(geomSettleTimer);
    geomRO = null;
    geomMO = null;
    geomRefreshRaf = 0;
    geomSettleTimer = 0;
    geomSettleFirstAt = 0;
    geomObserved.clear();
    geomHeights.clear();
    geomManualScrollers.clear();
    root.removeEventListener('load', scheduleGeomSettle, true);
  });
  syncKbVar();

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
  // ── 结构化剪贴板（I5 登记①）：含原子选区复制此前
  // 只供展开纯文本，粘回身份丢失。载荷 schema 与 iOS
  // ClipboardInlines 同形 {v,kind,plain,inlines}；
  // 双通道写：自定义 MIME（copy 事件 setData /
  // ClipboardItem 的 web 前缀形）+ text/html 属性载
  // 体（data-moment-inlines=base64，正文可见展开面，
  // 跨 App 粘贴只见正文不损毁），text/plain 恒同供。
  const CLIP_MIME = 'application/x-moment-inlines+json';
  function clipPlainOf(inlines) {
    return (inlines || []).map((n) => {
      if (n.type === 'link') return clipPlainOf(n.children || []);
      if (n.type === 'divider') return (n.attrs && n.attrs.text) || n.text || '';
      if (n.type === 'image' || n.type === 'gallery') {
        if (n.caption) return n.caption;
      }
      if (n.type) {
        return (n.text || '') + clipPlainOf(n.children || []);
      }
      return n.text || '';
    }).join('');
  }
  // 选区 DOM → 行内列：span.mn-atom 认 data-mn-atom
  // 原节点（身份真值），标记元素落 bool 键（高亮无
  // Node 字段回裹 ==字面== 存储口径），链接落 link
  // 节点，跨段 data-bid 边界落单 \n（D-1 口径）。
  // 无原子回 null 走原生复制（富文本面不变）。
  function clipPayloadFromSelection() {
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || sel.isCollapsed) return null;
    const frag = sel.getRangeAt(0).cloneContents();
    if (!frag.querySelector || !frag.querySelector('span.mn-atom')) return null;
    const out = [];
    let atoms = 0;
    let seenBlock = false;
    const pushText = (text, marks) => {
      const t = (text || '').replace(/\u200b/g, '');
      if (!t) return;
      const node = Object.assign({ text: t }, marks);
      const last = out[out.length - 1];
      if (last && !last.type
        && JSON.stringify(Object.keys(last).sort())
          === JSON.stringify(Object.keys(node).sort())
        && Object.keys(marks).every((k) => last[k] === node[k])) {
        last.text += t;
      } else out.push(node);
    };
    const walk = (node, marks) => {
      if (node.nodeType === 3) { pushText(node.textContent, marks); return; }
      if (node.nodeType !== 1) return;
      // UI 铬不入结构化复制（线 M：全选含原子占位/音乐胶
      // 囊占位，引导文非内容）；分隔 hr 回源码形、表格格/
      // 行边界补分隔，与 spanText 条目序列化同口径。
      if (node.classList && (node.classList.contains('atomic-placeholder')
        || node.classList.contains('music-input-pill'))) return;
      if (node.tagName === 'HR') { pushText('\n---\n', {}); return; }
      if (node.classList && node.classList.contains('mn-atom')) {
        try {
          const atom = JSON.parse(node.getAttribute('data-mn-atom') || 'null');
          if (atom && atom.type) { out.push(atom); atoms += 1; return; }
        } catch (e) { mnErr('clip-atom-parse', e); }
        pushText(node.textContent, marks);
        return;
      }
      if (node.tagName === 'BR') { pushText('\n', {}); return; }
      if (node.dataset && node.dataset.bid) {
        if (seenBlock) pushText('\n', {});
        seenBlock = true;
      }
      if (node.tagName === 'A') {
        const kids = [];
        const save = out.length;
        node.childNodes.forEach((c) => walk(c, marks));
        kids.push(...out.splice(save));
        out.push({ type: 'link', attrs: { url: node.getAttribute('href') || '' }, children: kids });
        return;
      }
      const next = Object.assign({}, marks);
      if (node.tagName === 'B' || node.tagName === 'STRONG') next.bold = true;
      else if (node.tagName === 'EM' || node.tagName === 'I') next.italic = true;
      else if (node.tagName === 'S' || node.tagName === 'DEL' || node.tagName === 'STRIKE') next.strikethrough = true;
      else if (node.tagName === 'CODE') next.code = true;
      else if (node.tagName === 'U') next.underline = true;
      else if (node.tagName === 'MARK' && node.classList.contains('moment-highlight')) next.highlight = true;
      node.childNodes.forEach((c) => walk(c, next));
      if (node.tagName === 'TH' || node.tagName === 'TD') pushText('\t', {});
      else if (node.tagName === 'TR') pushText('\n', {});
    };
    frag.childNodes.forEach((c) => walk(c, {}));
    if (!atoms || !out.length) return null;
    const plain = clipPlainOf(out);
    return { v: 1, kind: 'moment-inlines', plain, inlines: out, atoms };
  }
  function clipHtmlCarrier(payload) {
    const b64 = btoa(unescape(encodeURIComponent(JSON.stringify(payload))));
    const esc = payload.plain.replace(/&/g, '&amp;').replace(/</g, '&lt;')
      .replace(/>/g, '&gt;').replace(/\n/g, '<br>');
    return '<span data-moment-inlines="' + b64 + '">' + esc + '</span>';
  }
  // copy/cut 事件 DataTransfer 双通道写；回原子数。
  function clipWriteData(dt, payload) {
    dt.setData('text/plain', payload.plain);
    try { dt.setData(CLIP_MIME, JSON.stringify(payload)); } catch (e) { mnErr('clip-mime', e); }
    try { dt.setData('text/html', clipHtmlCarrier(payload)); } catch (e) { mnErr('clip-html', e); }
    mnNote('clip copy structured atoms=' + payload.atoms + ' plainLen=' + payload.plain.length);
    return payload.atoms;
  }
  // 全篇块载荷写回（跨端 B）：块节点真值在 Rust
  // doc，copy 事件先发 op copyBlocks，Rust 回调本
  // 函数以 ClipboardItem 三面写（html 载体跨端面
  // + web MIME + plain）；写失败回落纯文本不丢文。
  window.__mnClipWriteBlocks = (payload) => {
    try {
      const items = {
        'text/plain': new Blob([payload.plain], { type: 'text/plain' }),
        'text/html': new Blob([clipHtmlCarrier(payload)], { type: 'text/html' }),
      };
      items['web ' + CLIP_MIME] = new Blob([JSON.stringify(payload)], { type: CLIP_MIME });
      navigator.clipboard.write([new ClipboardItem(items)])
        .then(() => mnNote('clip copy blocks=' + payload.blocks.length
          + ' plainLen=' + payload.plain.length + ' via=clipboard-item'))
        .catch((e) => {
          mnErr('clip-blocks-write', e);
          if (navigator.clipboard.writeText) navigator.clipboard.writeText(payload.plain);
        });
    } catch (e) {
      mnErr('clip-blocks-write', e);
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(payload.plain);
      }
    }
  };
  // 选区是否覆盖全篇首尾块（全篇复制走块载荷，
  // 局部跨段仍走行内 v1）。
  function clipSpanIsDocWide(span) {
    const bids = Array.from(root.querySelectorAll('[data-bid]'))
      .map((n) => n.dataset.bid);
    return bids.length > 0 && span && span.ord
      && span.ord[0].bid === bids[0]
      && span.ord[1].bid === bids[bids.length - 1];
  }
  // 粘贴读载荷：自定义 MIME 优先、html 载体兜底；
  // plain 对账不过回 null 回落纯文本（Rust 复验）。
  function clipReadPayload(cd) {
    if (!cd) return null;
    // 跨端通道实证转储（2026-12-22 用户裁定先实证
    // 后载荷 v2）：粘贴记 DataTransfer 类型全表 +
    // HTML 载体在场否，App 复制→Safari 粘贴一趟
    // 日志即判通道透传。
    try {
      const html0 = cd.getData('text/html') || '';
      mnNote('clip paste types=['
        + Array.from(cd.types || []).join(',')
        + '] htmlCarrier='
        + (html0.includes('data-moment-inlines') ? 1 : 0)
        + ' src=editor-js-bridge');
    } catch (_) {}
    let raw = '';
    try { raw = cd.getData(CLIP_MIME) || cd.getData('web ' + CLIP_MIME) || ''; } catch (_) {}
    if (!raw) {
      const html = cd.getData('text/html') || '';
      const m = html.match(/data-moment-(?:inlines|blocks)="([A-Za-z0-9+/=]+)"/);
      if (m) {
        try { raw = decodeURIComponent(escape(atob(m[1]))); } catch (e) { mnErr('clip-carrier', e); }
      }
    }
    if (!raw) return null;
    try {
      const p = JSON.parse(raw);
      // 跨端 B 块载荷 v2（iOS 全篇复制 HTML 载体
      // 到达）：plain 对账与块校验在 Rust sanitize
      // 复验，JS 只判 schema 形。
      if (p.v === 2 && p.kind === 'moment-blocks'
        && typeof p.plain === 'string' && Array.isArray(p.blocks)
        && p.blocks.length) return p;
      if (p.v !== 1 || p.kind !== 'moment-inlines'
        || typeof p.plain !== 'string' || !Array.isArray(p.inlines)
        || clipPlainOf(p.inlines) !== p.plain) {
        mnNote('clip paste reject why=js-schema src=editor-js-bridge');
        return null;
      }
      return p;
    } catch (e) { mnErr('clip-parse', e); return null; }
  }
  // 可编辑块序列（DOM 序 = 阅读序：单栏自上而下、双栏左栏
  // 后右栏，与原版 getBlocks 同序）。原子块不是
  // contenteditable，天然不在列内——原版单宿主里方向键同样
  // 跳过不可编辑岛。
  function editableBlocks() {
    return Array.from(root.querySelectorAll('[data-bid]')).filter((n) => n.isContentEditable);
  }
  function setCaretEdge(el, toEnd) {
    focusHost(el);
    const r = document.createRange();
    // 混合渲染：标题/引用标记零宽隐藏，段首落点钳到
    // 标记后（文字起点），防打字插到标记前破骨架。
    const skel = !toEnd && el.classList && (el.classList.contains('md-edit-heading') || el.classList.contains('md-edit-quote'))
      ? el.querySelector(':scope > .md-skel') : null;
    if (skel && skel === el.firstChild) {
      // 锚点走 caretAnchorAfterSkel 单点（selection.js，
      // 函数声明提升同脚本可达）：元素边界落点无几何锚、
      // 真机光标绘行末后首字跳回（fix_heading_caret_jump）。
      const [an, ao] = caretAnchorAfterSkel(skel);
      r.setStart(an, ao);
      r.collapse(true);
    } else if (toEnd && el.lastChild && el.lastChild.nodeType === 1) {
      // 段尾是原子/标记面：锚面后文本（元素边界无几何
      // 锚、真机光标过高，fix_web_caret_cover_text）。
      const [an, ao] = caretAnchorAfterEl(el.lastChild);
      r.setStart(an, ao);
      r.collapse(true);
    } else if (!toEnd && el.firstChild && el.firstChild.nodeType === 1) {
      const [an, ao] = caretAnchorBeforeEl(el.firstChild);
      r.setStart(an, ao);
      r.collapse(true);
    } else {
      // 段首/段尾落点走 rangePoint 文本锚单点（扩大审
      // 计同族）：selectNodeContents 折叠在段尾原子后/
      // 段首原子前/空段均为元素边界无几何锚。
      const [pn, po] = rangePoint(el, toEnd ? 1000000000 : 0);
      r.setStart(pn, po);
      r.collapse(true);
    }
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(r);
  }
  function setCaretByPoint(el, x, y) {
    focusHost(el);
    if (!document.caretRangeFromPoint) return false;
    const range = document.caretRangeFromPoint(x, y);
    if (!range || !el.contains(range.startContainer)) return false;
    const sel = window.getSelection();
    sel.removeAllRanges();
    sel.addRange(range);
    // hit-test 可产元素边界/锚后锚（线 C）：落点即时规
    // 范化回文本锚，方向键跨块落点不留边界亲和。
    normalizeCaretAnchor('caret-by-point');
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

  // 方向键导航序列（线 P 异常1）：可编辑块 + md 预览段
  // （.md-hit）按文档序。预览段不在 editableBlocks 内，旧
  // 序列跨段跳跃恒跳过预览段——链接段源码 ArrowDown 跳过
  // md 光标行段落入后段、续打随之错段（2026-12-17 云端
  // 双栏验证实证）。预览段落点：单段预览经 focusBlock 激
  // 活为普通段落形（active 渲染回可编辑面、焦点转移提交
  // 链同拍收口）+ 预览映射偏移落点（mdPreviewSrcOffset
  // 单点、与点按同账）；列表组预览走 mdEnter 合并单点
  // （与点按同路）。落点决策记 Diag（L1 编辑会话面）。
  function navTargets() {
    const out = [];
    root.querySelectorAll('[data-bid], .md-hit').forEach((n) => {
      if (n.classList && n.classList.contains('md-hit')) {
        const bids = (n.dataset.bids || '').split(',').filter(Boolean);
        if (bids.length) out.push({ el: n, bid: bids[0], bids, preview: true });
      } else if (n.isContentEditable) {
        out.push({ el: n, bid: n.dataset.bid, preview: false });
      }
    });
    return out;
  }
  function landPreview(t, off, dir) {
    if (t.bids.length >= 2) {
      const msg = { op: 'mdEnter', id: t.bid, bids: t.bids };
      if (off !== null && off !== undefined) msg.off = off;
      dioxus.send(JSON.stringify(msg));
    } else {
      dioxus.send(JSON.stringify({ op: 'focusBlock', id: t.bid, collapsed: true }));
      if (typeof window.__mnFocusAtMount === 'function') {
        window.__mnFocusAtMount(t.bid, off === null || off === undefined ? 0 : off);
      }
    }
    mnNote('caret nav preview land bid=' + t.bid + ' dir=' + dir
      + ' off=' + (off === null || off === undefined ? '-' : off)
      + ' group=' + t.bids.length);
  }
  function crossBlockArrow(e, el) {
    if (e.altKey || e.ctrlKey || e.metaKey || e.shiftKey) return false;
    if (document.getElementById('slash-panel')) return false;
    const sel = window.getSelection();
    if (!sel.rangeCount || !sel.isCollapsed) return false;
    const nav = navTargets();
    const idx = nav.findIndex((t) => !t.preview && t.bid === el.dataset.bid);
    if (idx < 0) return false;
    const key = e.key;
    if (key === 'ArrowLeft' || key === 'ArrowRight') {
      if (key === 'ArrowLeft') {
        if (caretInfo(el).offset !== 0 || idx === 0) return false;
        e.preventDefault();
        const t = nav[idx - 1];
        if (t.preview) landPreview(t, t.bids.length >= 2 ? undefined : 1000000000, 'left');
        else setCaretEdge(t.el, true);
      } else {
        if (textAfterCaret(el) !== '' || idx === nav.length - 1) return false;
        e.preventDefault();
        const t = nav[idx + 1];
        if (t.preview) landPreview(t, 0, 'right');
        else setCaretEdge(t.el, false);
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
    if (ti < 0 || ti >= nav.length) return false;
    e.preventDefault();
    const t = nav[ti];
    const tb = lineBoxes(t.el);
    const line = up ? tb[tb.length - 1] : tb[0];
    const y = (line.top + line.bottom) / 2;
    if (t.preview) {
      landPreview(t, mdPreviewSrcOffset(t.el, gx, y), up ? 'up' : 'down');
    } else if (!setCaretByPoint(t.el, gx, y)) setCaretEdge(t.el, !up);
    arrowManual = true;
    dioxus.send(JSON.stringify({ op: 'caretMove', dir: up ? 'up' : 'down', id: el.dataset.bid }));
    return true;
  }
  // 可见偏移 → 源码偏移（混排矩阵 code×formula 根治）：
  // slashPos 以 innerText 可见文本计，Rust op_convert 以
  // 折字面源码 plain 计（code 元素折 `A文`、高亮折
  // ==A文==、链接折 [文](url)）。不换算时原子劈进标记
  // 内部（`A<atom>文`）。按 DOM 元素逐段建可见/源码双
  // 坐标段表：标记开闭定界只进源码坐标，原子面可见长
  // 对 children 纯文本长。边界恰在标记尾时取后段起点
  // （含闭定界），与 rangePoint 标记尾落面外同口径。
  function srcOffsetOf(el, visPos) {
    const segs = [];
    let vis = 0;
    let src = 0;
    const atomPlainLen = (node) => {
      try {
        const data = JSON.parse(node.getAttribute('data-mn-atom') || '{}');
        const lenOf = (n) => (n.text ? n.text.length : 0)
          + (n.children || []).reduce((a, c) => a + lenOf(c), 0);
        return lenOf(data);
      } catch (_) { return node.textContent.length; }
    };
    const walk = (node) => {
      if (node.nodeType === 3) {
        const len = node.textContent.replace(/\u200b/g, '').length;
        segs.push({ v0: vis, v1: vis + len, s0: src, s1: src + len });
        vis += len; src += len;
        return;
      }
      if (node.nodeType !== 1) return;
      if (node.classList && node.classList.contains('mn-atom')) {
        const vlen = node.textContent.length;
        const slen = atomPlainLen(node);
        segs.push({ v0: vis, v1: vis + vlen, s0: src, s1: src + slen, atom: true });
        vis += vlen; src += slen;
        return;
      }
      if (node.tagName === 'BR') {
        segs.push({ v0: vis, v1: vis + 1, s0: src, s1: src + 1 });
        vis += 1; src += 1;
        return;
      }
      const wrap = { CODE: '`', STRONG: '**', B: '**', EM: '*', I: '*', S: '~~', MARK: '==' }[node.tagName];
      if (node.tagName === 'A') {
        src += 1;
        for (const ch of node.childNodes) walk(ch);
        src += 2 + (node.getAttribute('href') || '').length + 1;
        return;
      }
      if (wrap) src += wrap.length;
      for (const ch of node.childNodes) walk(ch);
      if (wrap) src += wrap.length;
    };
    for (const ch of el.childNodes) walk(ch);
    let best = null;
    for (const seg of segs) {
      if (visPos >= seg.v0 && visPos <= seg.v1) best = seg;
    }
    if (!best) return src;
    if (best.atom) {
      return visPos * 2 <= best.v0 + best.v1 ? best.s0 : best.s1;
    }
    return best.s0 + (visPos - best.v0);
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
      el.__mnStrip = { pos: 0, len: 0, srcPos: 0, compTail: 0 };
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
        el.__mnStrip = { pos: 0, len: 0, srcPos: 0, compTail: 0 };
        return;
      }
      start = at;
      len = c.offset - at;
    }
    // 组字尾识别（fix/web-atomize-2red）：组字期间 input
    // 被 composing 守卫挡下、slashDetect 不跑，slashLen
    // 只记已上屏过滤词，未上屏组字文本（marked text）滞
    // 在令牌末与光标之间且不计入令牌长。已上屏过滤词恒
    // 经 slashDetect 计入 slashLen，故「令牌末→光标间无
    // 空白尾巴」即组字尾——它不是段内他文。分流按令牌
    // 外真内容判（fix/slash-insert-atom-mix）：段内已有
    // 他文/原子时组字尾只是过滤词，随令牌一并剥离、套
    // 用走原子同行混排（旧口径恒落块级骨架整行接管，
    // 真机/云端「文本/标题→引用→待办逐次整行替换」即
    // 此）；段内除令牌+组字尾无他文时维持旧口径落块级
    // 骨架保尾巴为正文。尾巴长度记 __mnStrip.compTail
    // 随套用消息透传 Rust（已剥离时记 0）。
    const compText = (el.innerText || '').replace(/\u200b/g, '').replace(/\n$/, '');
    const compTailText = compText.slice(start + len, caretInfo(el).offset);
    let compTail = compTailText && !/\s/.test(compTailText)
      ? compTailText.length : 0;
    let stripLen = len;
    if (compTail > 0) {
      const outside = compText.slice(0, start)
        + compText.slice(start + len + compTail);
      if (outside.trim()) {
        stripLen = len + compTail;
        mdNote('md链 组字尾随令牌剥离（段内有他文 tail=' + compTail
          + '）→ 套用走原子混排 bid=' + el.dataset.bid);
        compTail = 0;
      } else {
        mdNote('md链 组字尾在场（令牌后未上屏文本 tail=' + compTail
          + '）→ 套用落块级骨架不走原子 bid=' + el.dataset.bid);
      }
    }
    // start/len 为 innerText/mdTextUpto 坐标（空原子计 0）：
    // 删区间端点须同口径换算——rangePoint 坐标空原子计
    // 1 格，两口径在空原子（divider 等）前错位一格，
    // 令牌剥离删错字、'/' 残留（混排矩阵 divider×B 实证）。
    // 按可见文本游走（文本节点计长、ZWSP 剥除、BR 计 1）
    // 直接定位端点。
    const srcPos = srcOffsetOf(el, start);
    const total = (el.innerText || '').replace(/\n$/, '').length;
    const deleted = Math.max(0, Math.min(stripLen, total - start));
    if (deleted > 0) {
      const textPoint = (off) => {
        let rem = off;
        const walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT);
        let n;
        let last = null;
        while ((n = walker.nextNode())) {
          if (n.nodeType === 3) {
            last = n;
            const vis = n.textContent.replace(/\u200b/g, '');
            if (rem < vis.length) {
              let raw = 0;
              let seen = 0;
              while (raw < n.textContent.length && seen < rem) {
                if (n.textContent[raw] !== '\u200b') seen++;
                raw++;
              }
              return [n, raw];
            }
            if (rem === vis.length) {
              let raw = n.textContent.length;
              while (raw > 0 && n.textContent[raw - 1] === '\u200b') raw--;
              return [n, raw];
            }
            rem -= vis.length;
          } else if (n.tagName === 'BR') {
            if (rem === 0) return [n.parentNode, [...n.parentNode.childNodes].indexOf(n)];
            rem -= 1;
          }
        }
        return last ? [last, last.textContent.length] : [el, 0];
      };
      const [sn, so] = textPoint(start);
      const [en, eo] = textPoint(start + deleted);
      const range = document.createRange();
      range.setStart(sn, so);
      range.setEnd(en, eo);
      range.deleteContents();
    }
    el.__mnStrip = { pos: start, len: deleted, srcPos, compTail };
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
        mnNote('sync defer composing bid=' + composingBid + ' src=editor-js-bridge');
        return;
      }
      map[el.dataset.bid] = el.innerHTML;
    });
    return map;
  }


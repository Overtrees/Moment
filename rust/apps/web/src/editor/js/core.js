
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
  // 光标可见判读决策行序号（2026-12-24 云端实测：同
  // caretBottom 二次落焦只有 focus 行、无 caret visible
  // 行）：判读行值全同（同位置 inband/skip）时 mnNote
  // 同串去重跨落焦吞行，违判读必记、责任面判不了。
  // 判读决策行带单调 seq 恒可达；去重只剩
  // requestCaretVisible rAF 合并同帧重复触发（同一次
  // 判读），不跨判读吞行。kb dismiss anchor keep 同族
  // （同 scrollY/residual 重复收键盘同串）同走本口。
  let cvSeq = 0;
  const cvNote = (note) => mnNote(note + ' seq=' + (++cvSeq));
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
    // 组字期 selectionchange 跳过锚规范化，上屏后选区可停
    // 在元素边界/ZWSP 后形态、光标绘在文本中间——结束拍
    // 强制规范化回文本锚（与 selectionchange 同单点）。
    if (typeof normalizeCaretAnchor === 'function') {
      normalizeCaretAnchor('compositionend', true);
    }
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

  // ── 原生滚动单源（fix_web_native_scroll，用户 2026-12-22
  // 裁定按原生重构；真机日志 20:48 实证旧轨互搏：键盘升降
  // 期 vv/win-resize 连发程序滚动 delta 链 357/-46/195×3/
  // 129/63…，收键盘后 kb=0 仍 delta=433/438 把页面拽回
  // 光标——多触发面（vv resize/geom-settle/落点复检）+
  // 手动账/会话仲裁与 Safari 原生滚动锚定、键盘上推互搏，
  // 收键盘上滚来回。整替为原生口径：
  // ①滚动只归浏览器：CSS scroll-padding-block（html 与独立
  // 栏，editor.css）认 --mn-kb-h，Safari 聚焦/打字原生揭示
  // 光标行时自动避键盘与附件栏；②JS 永不因 resize/几何
  // 变化滚页——vv/win resize 只同步 --mn-kb-h 底距变量；
  // ③系统层面对齐（2026-12-23 裁定）：打字/组字/拖选
  // 揭示恒归系统，selectionchange 不驱动滚页；程序只在
  // 落焦与键盘升起落定各对齐一次，光标行整行在 vv 带
  // 外才差值滚最近滚动器（长块内行对齐、非块对齐），
  // 无复检链、无仲裁账；④程序聚焦恒 preventScroll，
  // 免宿主顶滚串段。
  function focusHost(el) {
    const host = hostOf(el);
    if (!host || !host.focus) return host;
    try { host.focus({ preventScroll: true }); }
    catch (_) { host.focus(); }
    return host;
  }
  // iOS 附件栏预留与 vv 带：同旧口径（栏高无 API、认实测
  // 收缩量），只供 --mn-kb-h 与面板钳制，不再驱动滚页。
  const IOS_ACCESSORY_RESERVE = 56;
  function accessoryReserve(kbRaw) {
    if (kbRaw < 120) return 0;
    // 附件栏全 iOS 版本都在（26+ 改悬浮胶囊、旧版附着
    // 栏同样覆盖 vv 带底）；UA 版本口径与真机不符实证
    // （21_36 日志 acc=0 全程）——不认版本门，只认
    // iOS 设备面（UA/平台/触摸 Mac），预留恒生效，
    // 多留边距不遮挡（fix_web_accessory_caret_band）。
    const ua = navigator.userAgent || '';
    const plat = navigator.platform || '';
    const isIos = /iPhone|iPad|iPod/.test(ua)
      || /iPhone|iPad|iPod/.test(plat)
      || (/Macintosh|MacIntel/.test(ua + plat)
        && (navigator.maxTouchPoints || 0) > 1);
    if (!isIos) return 0;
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
  // 横向安全区真值（2026-12-25 横屏安全区补齐）：
  // env() 在自定义属性 computed 值中不保证解析为
  // px，故以探针元素 padding 实测单源读取；浮层
  // 横向钳制（斜杠认 --mn-safe-* 变量、原子直读
  // 本函数）同认此真值，竖屏恒 0 逐值不变。
  function safeInsets() {
    const probe = document.createElement('div');
    probe.style.cssText = 'position:fixed;visibility:hidden;'
      + 'padding-left:env(safe-area-inset-left,0px);'
      + 'padding-right:env(safe-area-inset-right,0px)';
    document.body.appendChild(probe);
    const cs = getComputedStyle(probe);
    const left = parseFloat(cs.paddingLeft) || 0;
    const right = parseFloat(cs.paddingRight) || 0;
    probe.remove();
    return { left, right };
  }
  let kbVarLast = -1;
  let kbShrinkTimer = 0;
  let kbShrinkForce = false;
  function syncKbVar() {
    let kb = Math.round(vvBand().kb);
    // 底距余量只服务编辑态上推：非编辑态恒撤变量。
    // 此前只认 vv/win resize 同步，收键盘动画被打断
    // （深浅翻转/失焦路径）时末帧 resize 缺席，--mn-kb-h
    // 滞留键盘高，文末拖出整屏可滚空白（2026-12-23
    // 真机 scroll=2202、内容下大片空白）。编辑态单源
    // 判据与 vvBand 同口径，失焦由下方 focusout 触发。
    const editing = document.activeElement
      && root.contains(document.activeElement);
    if (!editing) kb = 0;
    // 滞回：候选栏上屏/收起使 kb 高频 ±数十 px 抖动，
    // --mn-kb-h 直驱 editor-pad 底距与 scroll-padding，
    // 逐帧改变量致整页重排+玻璃 backdrop 重绘闪烁
    // （图卡在上方时明显，22:01 真机）。键盘在位期
    // 小幅回落不跟随（只涨不缩），大回落=收键盘才放行。
    if (kb > 120 && kbVarLast > kb && kbVarLast - kb < 80
        && !kbShrinkForce) {
      // 滞回只挡抖动拍：候选栏收起后 kb 真回落若恒不跟随，
      // scroll-padding 残留至多 79px 过量、原生揭示上推
      // 过大留距（2026-12-24 真机卡下组字第二形）。静默
      // 400ms 后强制跟随一次，抖动期不逐帧改变量。
      if (!kbShrinkTimer) {
        kbShrinkTimer = setTimeout(() => {
          kbShrinkTimer = 0;
          kbShrinkForce = true;
          syncKbVar();
          kbShrinkForce = false;
        }, 400);
      }
      kb = kbVarLast;
    }
    // 收键盘锚定保持（2026-12-24 真机：收键盘后停留
    // 位置被重置、须重新滚动回输入处）：底距随 kb 一次
    // 撤净使文档高骤缩 kb px，scrollY 超新上限被浏览器
    // 钳制上跳——重置写者是钳制、非程序滚页。收键盘只
    // 改可视区：底距只缩到不钳制当前 scrollY 的量，
    // 残余底距在用户上滚时随 scroll 衰减（下方监听），
    // 停留位置恒不变、文末空白不常驻。
    if (kb < kbVarLast && kbVarLast > 0) {
      const docH = document.documentElement.scrollHeight;
      const need = Math.ceil((window.scrollY || 0) + window.innerHeight
        - (docH - kbVarLast));
      if (need > kb) {
        const residual = Math.min(need, kbVarLast);
        if (kb === 0 && residual > 1 && kbVarLast - residual > 1) {
          cvNote('kb dismiss anchor keep scrollY='
            + Math.round(window.scrollY || 0)
            + ' residual=' + residual + ' src=editor-js-bridge');
        }
        kb = residual;
      }
    }
    const safe = safeInsets();
    // 横屏输入态标记（2026-12-28 双栏打字可见带根治）：
    // 正文键盘在位写 html.mn-kb-open，横屏段据此隐标题
    // 坞、回收内容顶 90→14；标题输入不入（坞须在位）。
    const titleEditing = document.activeElement
      && document.activeElement.closest
      && document.activeElement.closest('.editor-title-dock');
    document.documentElement.classList.toggle(
      'mn-kb-open', kb > 120 && !!editing && !titleEditing);
    document.documentElement.style.setProperty('--mn-safe-left', safe.left + 'px');
    document.documentElement.style.setProperty('--mn-safe-right', safe.right + 'px');
    if (Math.abs(kb - kbVarLast) <= 1) return kb;
    kbVarLast = kb;
    if (kb > 0) document.documentElement.style.setProperty('--mn-kb-h', kb + 'px');
    else document.documentElement.style.removeProperty('--mn-kb-h');
    return kb;
  }
  bridgeDisposers.push(() => {
    document.documentElement.style.removeProperty('--mn-kb-h');
    document.documentElement.classList.remove('mn-kb-open');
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
  // 对齐单点：光标行在 vv 带内恒空转（浏览器已揭示）；
  // 整行带外才差值滚一次。固定面（底表/弹窗）光标
  // 不滚窗。决策行认落点事实。
  function ensureCaretVisible(why) {
    // 组字期恒归原生揭示，唯折行盖行拍例外（2026-12-24
    // 真机：卡块下方快速组字行被附件条盖、纯文本段无此
    // 形——卡在上方时 Safari 滚动锚定认卡面、marked 折行
    // 向下生长不触发原生揭示）。只认盖行判据差值滚一次，
    // 同行逐键不触发（229 折行拍口径）。
    if (composing && why !== 'compose-fold') {
      cvNote('caret visible skip why=' + why + ' reason=composing'
        + ' src=editor-js-bridge');
      return;
    }
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount
        || (!sel.isCollapsed && why !== 'focus' && why !== 'compose-fold')) {
      cvNote('caret visible skip why=' + why + ' reason=no-caret'
        + ' src=editor-js-bridge');
      return;
    }
    if (document.querySelector('.editor-stage.leaving')) {
      cvNote('caret visible skip why=' + why + ' reason=leaving'
        + ' src=editor-js-bridge');
      return;
    }
    const rect = caretFocusRect();
    if (!rect || (!rect.height && !rect.top && !rect.bottom)) {
      cvNote('caret visible skip why=' + why + ' reason=no-rect'
        + ' src=editor-js-bridge');
      return;
    }
    const band = vvBand();
    // 顶界认固定坞底（2026-12-28 双栏审计：原生揭示过推
    // 把光标压坞下时旧判据只认 vv 带顶、判 inband 永不
    // 拉回）：坞实测底缘入顶界，横屏输入态坞隐藏时
    // visibility 判退、顶界回带顶；钳制防带窄倒置。
    const dockEl = document.querySelector('.editor-title-dock');
    const dockBottom = dockEl
      && getComputedStyle(dockEl).visibility !== 'hidden'
      ? dockEl.getBoundingClientRect().bottom : band.top;
    const topFloor = Math.max(band.top,
      Math.min(dockBottom, band.bottom - 40));
    // 顶边只认整行在带外：iOS 原生上推期 vv offsetTop 抬升、
    // 光标行顶边部分越带顶是浏览器自身揭示过程，光标距带底
    // 数百 px 仍逐 selectionchange 顶对齐滚页与原生互搏即
    // 组字上推抖（2026-12-23 PWA 日志 13 次滚动 11 次
    // gapAfter 326–382 全为顶边触发）；部分可见即视为可见，
    // 整行在带顶之上才滚回。
    if (rect.bottom <= band.bottom - 12 && rect.bottom > topFloor
        && (rect.top >= topFloor - 2
          || topFloor <= band.top + 1)) {
      // 带内空转也留决策行（2026-12-24 真机胶囊盖行：
      // 新戳两段输入态无任何 caret visible 行，落焦对齐
      // 是带内空转还是未触发不可分，责任面判不了）。
      cvNote('caret visible inband why=' + why
        + ' caretBottom=' + Math.round(rect.bottom)
        + ' vvBottom=' + Math.round(band.bottom)
        + ' gap=' + Math.round(band.bottom - rect.bottom)
        + ' kb=' + Math.round(band.kb) + ' acc=' + Math.round(band.acc || 0)
        + ' topFloor=' + Math.round(topFloor)
        + ' src=editor-js-bridge');
      return;
    }
    const anchorEl = sel.focusNode.nodeType === 1
      ? sel.focusNode : sel.focusNode.parentElement;
    if (!anchorEl) {
      cvNote('caret visible skip why=' + why + ' reason=no-anchor'
        + ' caretBottom=' + Math.round(rect.bottom)
        + ' vvBottom=' + Math.round(band.bottom)
        + ' src=editor-js-bridge');
      return;
    }
    for (let n = anchorEl; n && n !== root; n = n.parentElement) {
      if (getComputedStyle(n).position === 'fixed') {
        cvNote('caret visible skip why=' + why + ' reason=fixed-caret'
          + ' caretBottom=' + Math.round(rect.bottom)
          + ' vvBottom=' + Math.round(band.bottom)
          + ' src=editor-js-bridge');
        return;
      }
    }
    // 光标行差值滚动（非块对齐）：长块内光标行在带外时
    // scrollIntoView nearest 只对齐块缘、行仍被附件栏
    // 盖；按光标矩形与 vv 带（含附件栏预留）差值滚
    // 最近滚动器（独立栏/窗口），一次到位不复检。
    let delta = 0;
    if (rect.bottom > band.bottom - 12) delta = rect.bottom - (band.bottom - 12);
    else if (rect.bottom <= topFloor
        || rect.top < topFloor - 2) delta = rect.top - (topFloor + 8);
    if (!delta) {
      cvNote('caret visible skip why=' + why + ' reason=zero-delta'
        + ' caretBottom=' + Math.round(rect.bottom)
        + ' vvBottom=' + Math.round(band.bottom)
        + ' src=editor-js-bridge');
      return;
    }
    delta = delta > 0 ? Math.ceil(delta) : Math.floor(delta);
    let scroller = null;
    for (let n = anchorEl.parentElement; n && n !== root; n = n.parentElement) {
      const oy = getComputedStyle(n).overflowY;
      if ((oy === 'auto' || oy === 'scroll') && n.scrollHeight > n.clientHeight) {
        scroller = n; break;
      }
    }
    window.__mnProgScroll = { y: window.scrollY || 0, until: Date.now() + 600 };
    if (scroller) scroller.scrollBy({ top: delta, behavior: 'instant' });
    else window.scrollBy({ top: delta, behavior: 'instant' });
    const after = caretFocusRect();
    cvNote('caret visible scroll why=' + why + ' native=1'
      + ' caretBottom=' + Math.round(rect.bottom)
      + ' vvBottom=' + Math.round(band.bottom)
      + ' gapAfter=' + (after ? Math.round(band.bottom - after.bottom) : -999)
      + ' kb=' + Math.round(band.kb) + ' acc=' + Math.round(band.acc || 0)
      + ' src=editor-js-bridge');
  }
  // 组字折行盖行拍：compositionupdate 后 rAF 量光标行，
  // 整行底越 vv 带底（含附件预留）才对齐；带内恒空转。
  let composeFoldRaf = 0;
  root.addEventListener('compositionupdate', () => {
    if (composeFoldRaf) return;
    composeFoldRaf = requestAnimationFrame(() => {
      composeFoldRaf = 0;
      if (!composing) return;
      const rect = caretFocusRect();
      if (!rect) return;
      if (rect.bottom > vvBand().bottom - 12) {
        ensureCaretVisible('compose-fold');
      }
    });
  });
  let caretVisRaf = 0;
  function requestCaretVisible(why) {
    // 系统层面对齐（2026-12-23 裁定）：打字/组字/拖选的
    // 光标揭示恒归系统原生，selectionchange 不驱动滚页；
    // 程序只在落焦与键盘升起落定各对齐一次。
    if (caretVisRaf) return;
    caretVisRaf = requestAnimationFrame(() => {
      caretVisRaf = 0;
      syncKbVar();
      ensureCaretVisible(why);
    });
  }
  bridgeDisposers.push(() => {
    if (caretVisRaf) cancelAnimationFrame(caretVisRaf);
    caretVisRaf = 0;
  });
  // 键盘升起落定单次对齐：动画期 resize 连发只同步变量，
  // 带底骤降（键盘升起）后静默 350ms 才原生对齐一次；
  // 收键盘带底回涨永不滚页（20:48 日志 kb=0 delta=433
  // 拽回即此面），手动上滚无触发面、轨迹归用户。
  let kbSettleTimer = 0;
  // 带底峰值基线：键盘升起判据认相对峰值的累计跌幅，
  // 不认单步跌幅——旧口径 lastBandBottom 随每步 resize
  // 跟随下移，键盘动画分步收缩（每步 <120）时累计跌
  // 数百 px 也永不触发 kb-settle（2026-12-24 真机新戳
  // 两段输入态无 kb-settle 行、输入行被胶囊盖；早段
  // 单步大跳时同机制正常触发，acc=56 gapAfter=12）。
  // 峰值只涨不跌（收键盘/浏览器铬面回涨时抬升），
  // settle 落定后以当前带底重锚，候选栏 ±数十 px
  // 抖动不重复触发。
  let bandBottomPeak = vvBand().bottom;
  function onViewportResize() {
    syncKbVar();
    const band = vvBand();
    if (band.bottom > bandBottomPeak) bandBottomPeak = band.bottom;
    const editing = document.activeElement
      && root.contains(document.activeElement);
    if (editing && bandBottomPeak - band.bottom > 120) {
      if (kbSettleTimer) clearTimeout(kbSettleTimer);
      kbSettleTimer = setTimeout(() => {
        kbSettleTimer = 0;
        bandBottomPeak = vvBand().bottom;
        ensureCaretVisible('kb-settle');
      }, 350);
    }
  }
  bridgeDisposers.push(() => {
    if (kbSettleTimer) clearTimeout(kbSettleTimer);
    kbSettleTimer = 0;
  });
  if (window.visualViewport) {
    onGlobal(window.visualViewport, 'resize', onViewportResize);
  }
  onGlobal(window, 'resize', onViewportResize);
  // 失焦同拍撤底距余量（activeElement 已更新后判编辑
  // 态；焦点在编辑器内迁移时 editing 恒真、不误撤）。
  onGlobal(root, 'focusout', () => {
    requestAnimationFrame(() => syncKbVar());
  });
  // 落焦对齐触发收敛 focusin 单源（2026-12-24 胶囊盖
  // 行链路脆弱性）：旧触发面只有 __mnFocus 一处，点按
  // 原生落焦/守卫 native-hold/宿主迁移等不经 __mnFocus
  // 的落焦路径全漏。focusin 覆盖全部焦点变更路径；
  // 同宿主内选区迁移（insertPara 等无 focusin）仍由
  // __mnFocus 触发，两路经 requestCaretVisible rAF 去重
  // 汇入 ensureCaretVisible 单点判读，每次判读必记
  // 决策行（scroll/inband/skip+原因+带底/acc 真值）。
  onGlobal(root, 'focusin', (e) => {
    if (e.target && e.target.closest
        && e.target.closest('[contenteditable]')) {
      requestCaretVisible('focus');
    }
  });
  // 残余底距衰减：非编辑态用户上滚后 scrollY 下降，
  // 锚定保持所需的残余量同步缩小直至撤净。
  onGlobal(window, 'scroll', () => {
    if (kbVarLast > 0
        && !(document.activeElement
          && root.contains(document.activeElement))) {
      syncKbVar();
    }
  }, { passive: true });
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
  // href 冗余载体：Safari 粘贴面净化 HTML 剥
  // data-* 属性（215 真机 htmlCarrier=0 实证），
  // a[href] 为净化保留面，载荷 base64url 入
  // fragment 与属性面双写，读侧任一命中恢复。
  const CLIP_HREF = 'https://moment.invalid/clip#';
  function clipHtmlCarrier(payload) {
    const b64 = btoa(unescape(encodeURIComponent(JSON.stringify(payload))));
    const esc = payload.plain.replace(/&/g, '&amp;').replace(/</g, '&lt;')
      .replace(/>/g, '&gt;').replace(/\n/g, '<br>');
    const span = '<span data-moment-inlines="' + b64 + '">' + esc + '</span>';
    if (b64.length > 60000) return span;
    const url = b64.replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
    return '<a href="' + CLIP_HREF + url + '">' + span + '</a>';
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
        + (html0.includes('data-moment-inlines') ? 'attr'
          : html0.includes(CLIP_HREF) ? 'href' : 'none')
        + ' htmlLen=' + html0.length
        + ' src=editor-js-bridge');
    } catch (_) {}
    let raw = '';
    try { raw = cd.getData(CLIP_MIME) || cd.getData('web ' + CLIP_MIME) || ''; } catch (_) {}
    if (!raw) {
      const html = cd.getData('text/html') || '';
      const m = html.match(/data-moment-(?:inlines|blocks)="([A-Za-z0-9+/=]+)"/)
        || html.match(/moment\.invalid\/clip#([A-Za-z0-9_-]+)/);
      if (m) {
        let b64 = m[1].replace(/-/g, '+').replace(/_/g, '/');
        while (b64.length % 4) b64 += '=';
        try { raw = decodeURIComponent(escape(atob(b64))); } catch (e) { mnErr('clip-carrier', e); }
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


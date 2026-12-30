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
  // 移超阈或经 pointercancel 清记录，均不触发；长按空白
  // 超 480ms（与卡拾起同口径）松手不落焦/插段，合成
  // click 同手势抑制；长按拾起走 pointerdown 链，其按
  // 下点在块内、本就不记画布点按。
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
  // 长按空白抑制记录：按下超 480ms（与卡拾起同口径）
  // 松手不落焦/插段，合成 click 兜底同手势亦不路由
  // （见 pointerup 时长门与 click 去重）。
  let canvasTapLong = null;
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
    canvasTapLong = null;
    canvasEcho = null;
    if ((canvasPressOnCanvas || canvasPressDetailBg)
      && (e.isPrimary === undefined || e.isPrimary)
      && (e.pointerType !== 'mouse' || e.button === 0)) {
      canvasTap = { id: e.pointerId, x: e.clientX, y: e.clientY, t: Date.now() };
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
    // 面外侧空白（2026-12-12 命中收窄）：热区随内容宽
    // 后，点面左右空白落该行文本光标（右→行末、左→行
    // 首），不串邻段/文末。md-hit 渲染段经 focusBlock
    // 标活动段翻可编辑面再挂载落点；可编辑单元按 y 找
    // 段落落边。空行（空段）同路落其光标、不新建。
    for (const u of unitEls(scope)) {
      const r = u.getBoundingClientRect();
      if (r.height <= 0 || e.clientY < r.top || e.clientY > r.bottom) continue;
      if (e.clientX <= r.right + 2 && e.clientX >= r.left - 2) break;
      const toEnd = e.clientX > r.right + 2;
      const bids = gapUnitBids(u);
      if (!bids.length) break;
      if (u.classList.contains('md-hit')) {
        dioxus.send(JSON.stringify({ op: 'focusBlock', id: bids[0] }));
        if (typeof window.__mnFocusAtMount === 'function') {
          window.__mnFocusAtMount(bids[0], toEnd ? 1000000000 : 0);
        }
        mdNote('md side-blank ' + bids[0] + ' -> ' + (toEnd ? 'end' : 'head'));
        return true;
      }
      const paras = Array.from(u.querySelectorAll('[data-bid]'))
        .filter((n) => n.isContentEditable);
      const para = paras.find((n) => {
        const pr = n.getBoundingClientRect();
        return e.clientY >= pr.top && e.clientY <= pr.bottom;
      }) || (toEnd ? paras[paras.length - 1] : paras[0]);
      if (para) {
        setCaretEdge(para, toEnd);
        dioxus.send(JSON.stringify({ op: 'focusBlock', id: para.dataset.bid }));
        mdNote('side-blank ' + para.dataset.bid + ' -> ' + (toEnd ? 'end' : 'head'));
        return true;
      }
      break;
    }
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

  // AL-7（任务28 改判内容底缘判据，与 iOS 同口径）：
  // 落点在内容底缘内（含标题字形下半）放行 Dioxus
  // enter_md_source；尾部空白带 → focusBelow。旧
  // 「过半即下」下单行标题半界落在字形中部，自然
  // 点按恒跳下方行首、预览态难进编辑。待办
  // checkbox 不归本路（进编辑/落下方均不做；另一
  // 线负责可点与 stopPropagation）。
  root.addEventListener('click', (e) => {
    const t = e.target;
    if (!t || !t.closest) return;
    const hit = t.closest('.md-hit');
    if (!hit || !root.contains(hit)) return;
    if (t.closest('input[type="checkbox"], .todo-checkbox, [role="checkbox"]')) return;
    const rect = hit.getBoundingClientRect();
    if (!(rect.height > 0)) return;
    let contentBottom = rect.top;
    for (const child of hit.children) {
      contentBottom = Math.max(
        contentBottom, child.getBoundingClientRect().bottom);
    }
    if (contentBottom <= rect.top) contentBottom = rect.bottom;
    if (e.clientY <= contentBottom) {
      // pointerup 主路已发 mdEnter（映射落点在
      // 飞）：抑制同手势合成 click，防 Dioxus
      // onclick 无坐标进入覆盖落点（线 X 项5）。
      // 坐标差 ≤2px 且 1s 内同手势（与 canvasTap
      // 去重同口径）；键盘/程序化 click 无已发
      // 记录、照常放行走无坐标入口。
      if (mdEnterSent && Date.now() - mdEnterSent.t <= 1000) {
        const ddx = e.clientX - mdEnterSent.x;
        const ddy = e.clientY - mdEnterSent.y;
        if (ddx * ddx + ddy * ddy <= 4) {
          mdEnterSent = null;
          e.preventDefault();
          e.stopPropagation();
          if (typeof e.stopImmediatePropagation === 'function') e.stopImmediatePropagation();
          mdNote('md preview click suppressed after pointerup enter');
        }
      }
      return;
    }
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
    // 长按门（与卡拾起 480ms 同口径）：长按空白松手
    // 不是点按，不落焦/插段；抑制记录供同手势合成
    // click 兜底去重，短按行为不变。
    if (Date.now() - tap.t > 480) {
      canvasTapLong = { x: e.clientX, y: e.clientY, t: Date.now() };
      return;
    }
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

  // 点按落焦守卫（fix/web-atomize-2red）：点可编辑段时
  // 原生落焦先行，选区跟踪器随即发 focusBlock 换活动段
  // ——原活动段翻 md-hit 渲染态、游程宿主拆分重渲，被
  // 点段节点被替换，选区随旧节点丢失、焦点落 BODY（首
  // 点被吞；原段编辑/渲染高差一档时同坐标重点还会串到
  // 邻段，probe_seed_placeholder 八红实证）。机制整替：
  // pointerdown（重排前几何）记点按意图（bid + 源码偏
  // 移），pointerup 判为点按（位移 ≤10px、时长 ≤600ms，
  // 与斜杠行激活同阈值）即武装既有落点守卫
  // __mnFocusAtMount——目标节点被重挂载即对新节点重落
  // 焦点+光标，用户按键/点按/组字/焦点转他块即撤防，
  // 不与用户抢光标。拖选（位移超限或抬起时非折叠选
  // 区）、长按拾起（超时长）、原子面整选、checkbox/按
  // 钮不武装，各走既有路。空段点按同路落本段（偏移 0），
  // 面外空白不串邻段。
  let tapLand = null;
  root.addEventListener('pointerdown', (e) => {
    tapLand = null;
    if ((e.isPrimary !== undefined && !e.isPrimary)
      || (e.pointerType === 'mouse' && e.button !== 0)) return;
    const t = e.target;
    if (!t || !t.closest) return;
    if (t.closest('.mn-atom, button, input, .todo-checkbox, [role="checkbox"], #slash-panel')) return;
    const el = t.closest('[data-bid]');
    if (!el || !el.isContentEditable || !root.contains(el)) return;
    let off = null;
    if (document.caretRangeFromPoint) {
      // 首视觉行中间落段首根治：WKWebView 在首行行盒上
      // 缘/涂装面命中时 caretRangeFromPoint 可回块首边
      // 界（off=0），守卫/显式落焦拿假 0 把光标拽段首
      // （第二视觉行无此面、定位准确）。多 y 采样取首
      // 个非零落点；仍为 0 且点击远离文本左缘时判估算
      // 失效（off=null 不武装、不显式落焦，认原生落点）。
      for (const dy of [0, 4, -4, 8, -8]) {
        const r = document.caretRangeFromPoint(e.clientX, e.clientY + dy);
        if (r && el.contains(r.startContainer)) {
          const v = posFromNode(el, r.startContainer, r.startOffset);
          if (v > 0) { off = v; break; }
          if (off === null) off = v;
        }
      }
      if (off === 0) {
        const rect = el.getBoundingClientRect();
        const padL = parseFloat(getComputedStyle(el).paddingLeft) || 0;
        if (e.clientX > rect.left + padL + 24) off = null;
      }
    }
    if (off === null && (el.innerText || '').replace(/\u200b/g, '').trim() === '') off = 0;
    tapLand = {
      id: e.pointerId, bid: el.dataset.bid, off,
      x: e.clientX, y: e.clientY, t: Date.now(),
    };
  }, true);
  root.addEventListener('pointerup', (e) => {
    const p = tapLand;
    tapLand = null;
    if (!p || e.pointerId !== p.id) return;
    const dx = e.clientX - p.x, dy = e.clientY - p.y;
    if (dx * dx + dy * dy > 100 || Date.now() - p.t > 600) return;
    const sel = window.getSelection();
    if (sel && sel.rangeCount && !sel.isCollapsed) return;
    let off = p.off;
    const el = root.querySelector('[data-bid="' + p.bid + '"]');
    // 触摸 pointerup 时 Safari 原生落点尚未投递（落点在
    // touchend/click 阶段），此时 caretInfo 读到的是点按前
    // 旧光标——以它覆盖 pointerdown 几何估算，守卫救援时
    // 会把光标拽回旧位（与落点差一字即跳一字，
    // fix_web_tap_caret_jump）。仅鼠标/笔（mousedown 已落
    // 点）才认 caretInfo 实测值。
    if (e.pointerType !== 'touch' && el && sel && sel.rangeCount
        && el.contains(sel.anchorNode)) {
      off = caretInfo(el).offset;
    }
    if (off === null || typeof window.__mnFocusAtMount !== 'function') return;
    window.__mnFocusAtMount(p.bid, off);
    // 显式落焦兜底（2026-12-14，与 iOS handleEditTap
    // 同口径）：原生点按未把选区落进本段（iOS Safari
    // 涂装元素 strong/mark/span/code 上未聚焦宿主）
    // 时手势内同步落焦，不依赖原生 caret 投递；原生
    // 已落本段则不干预（守卫只防重挂载丢焦）。
    const anchorIn = sel && sel.rangeCount && sel.anchorNode
      && el && el.contains(sel.anchorNode)
      && document.activeElement
      && (document.activeElement === el
        || document.activeElement.contains(el));
    if (!anchorIn && typeof window.__mnFocus === 'function') {
      window.__mnFocus(p.bid, off);
      mnNote('tap land explicit focus bid=' + p.bid + ' off=' + off);
    }
    mnNote('tap land guard armed bid=' + p.bid + ' off=' + off);
  }, true);
  root.addEventListener('pointercancel', () => { tapLand = null; }, true);

  // 预览面普通文本 pointerup 进源码（2026-12-14 面板
  // 统一同批）：.md-hit 进入旧只挂 Dioxus onclick
  // （click 阶段合成事件，iOS 非可信激活不带键盘/未
  // 达同族），主路前移 pointerup 手势内发 mdEnter op
  // （Rust 与 enter_md_source 同单点、幂等）。面面板
  // （apply.js faceOf 命中）/checkbox/wiki 导航/链接
  // 面不经此路；尾部空白带仍归上方捕获 click 的
  // focusBelow 分流（内容底缘判据同口径先行）。
  let mdHitPress = null;
  // 最近一次 mdEnter 已发记录（线 X 项5）：pointerup
  // 主路进源码后，同手势合成 click 须抑制——Dioxus
  // onclick 的无坐标进入（恒末尾）不得覆盖映射落点。
  let mdEnterSent = null;
  // 预览点按源码偏移（线 X 项5）：caretRangeFromPoint
  // 取被点段（data-src-start/end，UTF-16）+ 段内
  // 偏移（段首至落点的文本长，钳段界）；无标注段
  // 回 null（Rust 回落末尾）。pre 段文本含换行、
  // Range 文本长天然按行列累计，不另算行列。
  function mdPreviewSrcOffset(hit, x, y) {
    if (!document.caretRangeFromPoint) return null;
    const r = document.caretRangeFromPoint(x, y);
    if (!r || !hit.contains(r.startContainer)) return null;
    let el = r.startContainer.nodeType === 1
      ? r.startContainer : r.startContainer.parentElement;
    let start = null, end = null;
    while (el && el !== hit) {
      if (el.dataset && el.dataset.srcStart !== undefined) {
        const s = parseInt(el.dataset.srcStart, 10);
        const e2 = parseInt(el.dataset.srcEnd, 10);
        if (Number.isFinite(s) && s >= 0
            && Number.isFinite(e2) && e2 >= s) {
          start = s; end = e2; break;
        }
      }
      el = el.parentElement;
    }
    if (start === null) return null;
    const intra = document.createRange();
    intra.setStart(el, 0);
    intra.setEnd(r.startContainer, r.startOffset);
    // 段内偏移按文本节点逐段计长（Range.toString
    // 不计 <br> 等非文本节点、与源码坐标分叉，
    // §77 锁）：intersectsNode 认部分相交节点，
    // 终点文本节点按 endOffset 截取。
    let intraLen = 0;
    const walker = document.createTreeWalker(
      el, NodeFilter.SHOW_TEXT);
    let tn;
    while ((tn = walker.nextNode())) {
      if (!intra.intersectsNode(tn)) {
        if (intraLen > 0) break;
        continue;
      }
      if (tn === intra.endContainer) {
        intraLen += intra.endOffset;
        break;
      }
      intraLen += tn.textContent.length;
    }
    const off = start + Math.min(intraLen, end - start);
    return off;
  }
  root.addEventListener('pointerdown', (e) => {
    mdHitPress = null;
    if ((e.isPrimary !== undefined && !e.isPrimary)
        || (e.pointerType === 'mouse' && e.button !== 0)) return;
    const t = e.target;
    if (!t || !t.closest) return;
    const hit = t.closest('.md-hit');
    if (!hit || !root.contains(hit)) return;
    const excl = t.closest(
      'input[type="checkbox"], .todo-checkbox, '
      + '[role="checkbox"], a, strong, em, s, del, code, u, '
      + 'mark.moment-highlight, span.moment-highlight, '
      + 'span.mn-tag-text, sup.footnote-ref, .math-inline, '
      + 'span.mn-atom');
    // 块代码 pre>code 不入标记排除（线 X 项5：块
    // 代码点按走映射落行列位；行内 code 仍走面
    // 板排除）。
    if (excl && !(excl.tagName === 'CODE'
        && excl.closest('pre'))) return;
    // 落点在重排前几何上记账（pointerdown 坐标），
    // 与 tapLand 同口径。
    const off = mdPreviewSrcOffset(hit, e.clientX, e.clientY);
    mdHitPress = { hit, x: e.clientX, y: e.clientY,
      t: Date.now(), id: e.pointerId, off };
  }, true);
  root.addEventListener('pointerup', (e) => {
    const p = mdHitPress;
    mdHitPress = null;
    if (!p || e.pointerId !== p.id) return;
    const dx = e.clientX - p.x, dy = e.clientY - p.y;
    if (dx * dx + dy * dy > 100 || Date.now() - p.t > 600) return;
    const rect = p.hit.getBoundingClientRect();
    let contentBottom = rect.top;
    for (const child of p.hit.children) {
      contentBottom = Math.max(
        contentBottom, child.getBoundingClientRect().bottom);
    }
    if (contentBottom <= rect.top) contentBottom = rect.bottom;
    if (e.clientY > contentBottom) return;
    const bids = (p.hit.dataset.bids || '').split(',')
      .filter(Boolean);
    if (!bids.length) return;
    // 组身份随 op 下传：列表组（多 bid）须经 Rust
    // merged_list_enter 合并回首块再进源码，只置首块
    // MdEdit 会单行进源码、组员留预览（2026-12-14 合
    // 流红定因：pointerup 先于 click 卸载 md-hit，
    // onclick 合并路永不达）。映射偏移 off 随 op
    // 下传（线 X 项5，无标注段不带 off、Rust 回落
    // 末尾）；已发记录供 click 抑制对账。
    const msg = { op: 'mdEnter', id: bids[0], bids };
    if (p.off !== null && p.off !== undefined) msg.off = p.off;
    dioxus.send(JSON.stringify(msg));
    mdEnterSent = { x: e.clientX, y: e.clientY, t: Date.now() };
    mdNote('md preview pointerup enter bid=' + bids[0]
      + ' group=' + bids.length + ' off=' + p.off);
  }, true);
  root.addEventListener('pointercancel', () => { mdHitPress = null; }, true);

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
        // 长按空白的合成 click 同手势抑制（pointerup
        // 时长门已判非点按，兜底不得绕门落焦/插段）。
        if (!dup && canvasTapLong && Date.now() - canvasTapLong.t <= 1000) {
          const ddx = e.clientX - canvasTapLong.x, ddy = e.clientY - canvasTapLong.y;
          if (ddx * ddx + ddy * ddy <= 4) { dup = true; canvasTapLong = null; }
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
      mnNote('card gate: image tap in normal state, picker blocked bid=' + bid + ' src=editor-js-bridge');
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

  // 桌面右键菜单：非编辑面块（blk-wrap 全类型 + MD 预览
  // 热区）右键 → 同一浮层菜单（点锚定位），preventDefault
  // 压掉系统菜单；可编辑区不干预（保留系统菜单与文本行
  // 为，文本块删除走键盘、MD 预览删除走本右键菜单）。
  root.addEventListener('contextmenu', (e) => {
    const t = e.target;
    if (!t || !t.closest) return;
    if (t.closest('[contenteditable="true"], input, textarea')) return;
    const wrap = t.closest('.blk-wrap');
    const hit = wrap ? null : t.closest('.md-hit');
    const el = wrap || hit;
    if (!el) return;
    const wtype = wrap ? (wrap.getAttribute('data-wtype') || 'block') : 'md';
    const ids = wrap
      ? [wrap.getAttribute('data-wrapbid')].filter(Boolean)
      : (hit.getAttribute('data-bids') || '').split(',').filter(Boolean);
    if (!ids.length) return;
    e.preventDefault();
    const r = el.getBoundingClientRect();
    dioxus.send(JSON.stringify({ op: 'cardMenu', id: ids[0], ids, wtype, anchor: 'point', x: e.clientX, y: e.clientY, rect: [r.left, r.top, r.width, r.height] }));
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
    // 多行 insertText/drop 路由（线 AU 2026-12-20 定因）：
    // 直送多行文本（CDP insertText、听写、拖放）不经 paste
    // 事件，浏览器原生插入把游程段元素逐行克隆成同
    // data-bid 多元素，bid 键同步只取首段，其余行静默丢
    // 失且 DOM 与模型分叉（56 行填充实测：DOM 56 元素共
    // 1 bid、盘上仅首行）。多行文本在输入边界收口：普通
    // 段走 pasteText 模型侧按行拆块（与粘贴多行同路），
    // 源码/代码块走 Range 直插保 \n 数据；跨段选区已由
    // 上方 nativeSpanBeforeInput 收口，不在此重复。
    if (!e.isComposing && (e.inputType === 'insertText'
        || e.inputType === 'insertReplacementText'
        || e.inputType === 'insertFromDrop')) {
      const raw = e.inputType === 'insertFromDrop'
        ? (e.dataTransfer ? e.dataTransfer.getData('text/plain') : '')
        : e.data;
      if (typeof raw === 'string' && /[\r\n]/.test(raw)) {
        const el = editableOf(e);
        if (el) {
          const text = raw.replace(/\r\n?/g, '\n');
          const btype = el.dataset.btype;
          e.preventDefault();
          musicPasteTx = null;
          if (btype === 'mdsrc' || btype === 'codeBlock') {
            mdInsertTextRange(el, text);
            processInput(el);
          } else if (btype !== 'musicInput') {
            const c = caretInfo(el);
            dioxus.send(JSON.stringify({
              op: 'pasteText', id: el.dataset.bid,
              before: c.beforeHtml, after: c.afterHtml,
              lines: text.split('\n'),
            }));
            mnNote('multiline insert routed pasteText bid=' + el.dataset.bid
              + ' lines=' + text.split('\n').length + ' src=editor-js-bridge');
          }
          return;
        }
      }
    }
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
    if (!span) {
      // 单宿主含原子选区剪切（I5）：结构化双写后
      // 原生删除（beforeinput/input 同步漏斗承接）。
      const payload = clipPayloadFromSelection();
      if (!payload || !e.clipboardData) return;
      e.preventDefault();
      clipWriteData(e.clipboardData, payload);
      document.execCommand('delete');
      return;
    }
    e.preventDefault();
    const payload = clipPayloadFromSelection();
    if (payload && e.clipboardData) {
      clipWriteData(e.clipboardData, payload);
    } else {
      const t = spanText(span.ord);
      if (t && e.clipboardData) e.clipboardData.setData('text/plain', t);
    }
    sendReplaceSpan(span, '', 'cut-ev');
  });
  root.addEventListener('copy', (e) => {
    const span = nativeSpan();
    if (!span) {
      // 单宿主含原子选区复制（I5）：结构化载荷 +
      // 展开纯文本双写；无原子放行原生富文本。
      const payload = clipPayloadFromSelection();
      if (!payload || !e.clipboardData) return;
      e.preventDefault();
      clipWriteData(e.clipboardData, payload);
      return;
    }
    if (clipSpanIsDocWide(span)) {
      e.preventDefault();
      dioxus.send(JSON.stringify({ op: 'copyBlocks' }));
      return;
    }
    const payload = clipPayloadFromSelection();
    if (payload && e.clipboardData) {
      e.preventDefault();
      clipWriteData(e.clipboardData, payload);
      return;
    }
    const t = spanText(span.ord);
    if (!t || !e.clipboardData) return;
    e.preventDefault();
    e.clipboardData.setData('text/plain', t);
    mnNote('sel native-span edit copy-ev a=' + span.ord[0].bid + '@' + span.ord[0].off
      + ' f=' + span.ord[1].bid + '@' + span.ord[1].off + ' len=' + t.length);
  });
  // 已成形选区的原生文本拖放（fix_selection_serialization）：
  // 浏览器填充的 dataTransfer 走原生跨宿主序列化、跨预览
  // 块时剪掉其渲染文——与 cut/copy 同守卫臂，跨预览块时
  // 以 spanDragData 全量覆写 plain + html。press 武装/
  // 卡块拖动中的 dragstart 仍归 drag.js 拦截取消（本监听
  // 先注册、只写数据不取消，两路不冲突）；未跨预览块
  // spanDragData 返回 null、原生数据原样放行。
  root.addEventListener('dragstart', (e) => {
    const span = nativeSpan();
    if (!span || !e.dataTransfer) return;
    const d = spanDragData(span.ord);
    if (!d) return;
    e.dataTransfer.setData('text/plain', d.text);
    e.dataTransfer.setData('text/html', d.html);
    mnNote('sel native-span dragstart a=' + span.ord[0].bid + '@' + span.ord[0].off
      + ' f=' + span.ord[1].bid + '@' + span.ord[1].off + ' len=' + d.text.length);
  });

  // 图片粘贴发送单点：逐项读 b64 发 pasteImage op
  // （锚块 id 由调用方定——普通粘贴为目标块、跨段
  // 选区粘贴为删后接合块；外部文件拖入同路，见下）。
  function pasteImageFiles(files, bid) {
    files.forEach((f) => {
      if (!f) return;
      const reader = new FileReader();
      reader.onload = () => {
        const b64 = String(reader.result || '').split(',')[1] || '';
        dioxus.send(JSON.stringify({ op: 'pasteImage', id: bid, name: f.name || 'image.png', mime: f.type || 'image/png', b64: b64 }));
      };
      reader.readAsDataURL(f);
    });
  }
  function pasteImageItems(items, bid) {
    pasteImageFiles(items.map((it) => it.getAsFile()), bid);
  }

  // 外部文件拖入路由（用户 2026-12-23 裁定）：桌面把文件
  // 拖进页面此前无人拦截，浏览器默认导航打开文件、离开
  // 笔记丢编辑态。document 级单装（__mnFileDropBound 防
  // 编辑器多次挂载叠监听），只认 dataTransfer 带 Files
  // 的外部拖入——内部文本/块拖拽不带 Files、原样放行。
  // dragover 必须 preventDefault 才允许 drop 且不导航；
  // drop 图片走 pasteImage 既有导入路（锚 = 落点块，无
  // 落点块认最近聚焦块、再无认末个可编辑块），非图片
  // 发 fileDropReject 走 attach.image_only 提示不静默。
  // 路由闭包每代桥刷新（__mnFileDropRoute），编辑器已
  // 卸载（root 不在文档）时只拦截不导入。
  window.__mnFileDropRoute = (e) => {
    const dt = e.dataTransfer;
    if (!dt || !dt.types || Array.from(dt.types).indexOf('Files') < 0) return false;
    e.preventDefault();
    if (e.type === 'dragover') { dt.dropEffect = 'copy'; return true; }
    if (!root.isConnected) return true;
    const files = dt.files ? Array.from(dt.files) : [];
    const imgs = files.filter((f) => f.type && f.type.indexOf('image/') === 0);
    const rest = files.length - imgs.length;
    if (imgs.length) {
      // 锚块解析：落点块（预览面 md-hit 认 data-bids 首
      // 员）> 光标块 > 最近聚焦块 > 文末块，恒有锚不丢图。
      const t = e.target && e.target.closest ? e.target : null;
      const hit = t && t.closest('.md-hit[data-bids]');
      const hitBid = hit ? (hit.dataset.bids || '').split(',')[0] : null;
      const el = editableOf(e)
        || (lastFocusBid && root.querySelector('[data-bid="' + lastFocusBid + '"]'))
        || editableBlocks().slice(-1)[0]
        || root.querySelectorAll('[data-bid]').item(root.querySelectorAll('[data-bid]').length - 1);
      const bid = hitBid || (el && el.dataset.bid);
      if (bid) pasteImageFiles(imgs, bid);
      mnNote('file drop images=' + imgs.length + ' bid=' + (bid || 'none') + ' src=editor-canvas');
    }
    if (rest > 0) {
      dioxus.send(JSON.stringify({ op: 'fileDropReject', count: rest }));
      mnNote('file drop reject count=' + rest + ' src=editor-canvas');
    }
    return true;
  };
  if (!window.__mnFileDropBound) {
    window.__mnFileDropBound = true;
    document.addEventListener('dragover', (e) => { if (window.__mnFileDropRoute) window.__mnFileDropRoute(e); });
    document.addEventListener('drop', (e) => { if (window.__mnFileDropRoute) window.__mnFileDropRoute(e); });
  }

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
    // 结构化载荷粘贴（I5）：恢复原子身份。音乐胶
    // 囊/代码块宿主恒字面回落下方纯文本分流；跨段
    // 选区随 replaceRange 载荷列恢复，单段走
    // pasteInlines splice。
    const clipPayload = clipReadPayload(cd);
    if (clipPayload && clipPayload.kind === 'moment-blocks'
      && el.dataset.btype !== 'musicInput'
      && el.dataset.btype !== 'codeBlock') {
      // 块载荷粘贴（跨端 B）：锚块后 splice 块列，
      // 校验/续号在 Rust sanitize 复验。非空选区在场
      // 时先删选区再粘（与图片粘贴同序：replaceRange
      // 单点删、锚认删后接合块，空锚段由 Rust 整替；
      // 全选复制粘回原文不再整篇保留再插一份）；跨段
      // 选区认 nspan、单段选区认 nativeEnds 端点排序，
      // 无选区/折叠光标行为不变。
      e.preventDefault();
      let anchorBid = el.dataset.bid;
      let delSpan = nspan;
      if (!delSpan) {
        const ends = nativeEnds();
        if (ends && !ends.collapsed) {
          const ord = orderPair(ends.a, ends.f);
          if (ord && (ord[0].bid !== ord[1].bid || ord[0].off !== ord[1].off)) {
            delSpan = { ord };
          }
        }
      }
      if (delSpan) {
        sendReplaceSpan(delSpan, '', 'paste-blocks');
        anchorBid = delSpan.ord[0].bid;
      }
      dioxus.send(JSON.stringify({
        op: 'pasteBlocks', id: anchorBid,
        plain: clipPayload.plain, payload: clipPayload,
      }));
      mnNote('clip paste blocks=' + clipPayload.blocks.length
        + ' bid=' + anchorBid + ' selDel=' + (delSpan ? 1 : 0));
      return;
    }
    if (clipPayload && el.dataset.btype !== 'musicInput'
      && el.dataset.btype !== 'codeBlock') {
      e.preventDefault();
      if (nspan) {
        sendReplaceSpan(nspan, clipPayload.plain, 'paste-structured', false, clipPayload);
      } else {
        const c = caretInfo(el);
        dioxus.send(JSON.stringify({
          op: 'pasteInlines', id: el.dataset.bid,
          before: c.beforeHtml, after: c.afterHtml,
          plain: clipPayload.plain, payload: clipPayload,
        }));
        mnNote('clip paste structured bid=' + el.dataset.bid
          + ' plainLen=' + clipPayload.plain.length);
      }
      return;
    }
    if (nspan) {
      const pt = cd.getData('text/plain');
      if (pt) { e.preventDefault(); sendReplaceSpan(nspan, pt, 'paste'); return; }
      // 无纯文本（线X C2 项6 Web 残留格）：图片粘贴先经
      // replaceRange 删跨段选区再成块（锚 = 选区首端块、
      // 即删后接合块），选中文本不残留；无图片时维持选
      // 区收拢到起点放行下行分流（无插入物时不删选区）。
      const spanImgItems = cd.items ? Array.from(cd.items).filter((it) => it.kind === 'file' && it.type && it.type.indexOf('image/') === 0) : [];
      if (spanImgItems.length) {
        e.preventDefault();
        sendReplaceSpan(nspan, '', 'paste-image');
        pasteImageItems(spanImgItems, nspan.ord[0].bid);
        return;
      }
      placeNativeAt(nspan.ord[0]);
    }
    const text = cd.getData('text/plain');
    const trimmed = (text || '').trim();
    const URL_RE = /^https?:\/\/(www\.)?[-\u4e00-\u9fa5a-zA-Z0-9@:%._+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-\u4e00-\u9fa5a-zA-Z0-9()@:%_+.~#?&\/=]*)$/i;
    const URL_INLINE_RE = /https?:\/\/[-\u4e00-\u9fa5a-zA-Z0-9@:%._+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b[-a-zA-Z0-9()@:%_+.~#?&\/=]*/i;
    // 注册表 host 集（与 cards.rs CARD_PLATFORMS
    // 同源，Rust 锁逐 host 对账）：内嵌分享文案
    // 成卡判定认 host 精确/子域后缀，旧子串正则
    // 子串正则漏抖音/微信/微博/B站长链且路径含
    // 域名串误判，退役。
    const CARD_HOSTS = ['music.163.com','163cn.tv','y.qq.com','qqmusic.qq.com','music.apple.com','spotify.com','spotify.app.link','bilibili.com','b23.tv','b23bb.tv','vxb23.tv','bilibilibb.com','vxbilibili.com','xiaohongshu.com','xhslink.com','xhslink.cn','rednote.com','douyin.com','iesdouyin.com','mp.weixin.qq.com','weibo.com','weibo.cn','t.cn'];
    const isCardHost = (u) => {
      try {
        const h = new URL(u).hostname.toLowerCase();
        return CARD_HOSTS.some((d) => h === d || h.endsWith('.' + d));
      } catch (e) { return false; }
    };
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
    if (trimmed && embeddedUrl && isCardHost(embeddedUrl)) {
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
      pasteImageItems(imgItems, el.dataset.bid);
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
      // 源码/代码块粘贴改 Range 直插（mdInsertTextRange）：
      // execCommand insertText 含 \n 在 WebKit 同步派发
      // insertParagraph 重入 mdEnterKey 递归爆栈
      // （2026-12-08 真机同因面）。普通段单行维持原通道。
      if (btype === 'mdsrc' || btype === 'codeBlock') {
        mdInsertTextRange(el, text.replace(/\r\n?/g, '\n'));
      } else {
        document.execCommand('insertText', false, text);
      }
      if (btype === 'mdsrc') {
        dioxus.send(JSON.stringify({ op: 'mdText', id: el.dataset.bid, text: el.innerText || '' }));
      } else if (btype !== 'codeBlock') {
        // caret 随行：智能前缀转换后按剥离量映射落点，
        // 不落转换文末越过光标后原文（dispatch 同账）。
        dioxus.send(JSON.stringify({ op: 'pasteSync', id: el.dataset.bid, html: el.innerHTML, caret: caretInfo(el).offset }));
      }
    }
  });

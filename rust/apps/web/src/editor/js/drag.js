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
  // 单元分类：MD 双态预览面（.md-hit，data-bids 单块/
  // 列表组）是文本面、按文本块分类（线 L 定因：旧口径
  // data-bids 一律组合块，桌面鼠标在预览文上拖选全篇
  // 时移动 ≥6px 即拾起首块重排——选区未成、块序已改
  // 落盘，离开重开文字错序且新会话撤销灰；与普通文本
  // 段同口径后拖选归浏览器原生选区；文本族拾起已全删
  // 见 pickupAllowed）；todo/标注/列表等含
  // 内嵌可编辑区的为组合块；blk-wrap（data-wrapbid）
  // 为原子块；单元本体即 contenteditable 文本的为文本
  // 块；其余无可编辑内容的按原子块。例外：wrap 的内层可编辑
  // 区与 wrap 同 id 时（音乐输入胶囊——输入面即块本体）
  // 按文本块分类，使「光标在本块内长按 = 文本选择」的
  // 既有守卫覆盖它；拾起/菜单的 wrap 命中不依赖本分类
  // （pickup 按 blk-wrap + data-wtype 开卡片菜单），故
  // 光标不在胶囊内时拾起、拖动、菜单与原子块完全一致。
  function unitKind(u) {
    if (u.getAttribute('data-bids')) return 'text';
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
  // 拾起资格单点（2026-12-23 用户裁定 Web 同步 iOS
  // 2026-12-22 口径）：文本族（段落/标题/引用/callout/
  // 待办/列表/列表项/MD 预览与源码态）长按恒认原生
  // 选区、不拾起不排序，接受无拖拽排序；卡块保留自身
  // 拾起拖拽，codeBlock/divider 归卡族保留，未知型
  // 保留拾起（保真删除路）。音乐输入胶囊属 musicCard
  // 卡族保留（光标在胶囊内仍走文本选择，见按压机）。
  // 判定认块型单源：data-bids（MD 预览/列表组）与
  // data-listbid（列表宿主）恒文本族；blk-wrap 恒卡族；
  // 其余认 data-btype（单元本体或内层行）。
  const TEXT_FAMILY = new Set([
    'paragraph', 'heading', 'quote', 'callout', 'todo',
    'bulleted-list', 'numbered-list', 'list-item', 'mdsrc',
  ]);
  function pickupAllowed(u) {
    if (u.getAttribute('data-bids') || u.getAttribute('data-listbid')) return false;
    if (u.getAttribute('data-wrapbid')) return true;
    const inner = u.querySelector ? u.querySelector('[data-btype]') : null;
    const btype = u.getAttribute('data-btype')
      || (inner ? inner.getAttribute('data-btype') : '');
    return !TEXT_FAMILY.has(btype);
  }
  function caretInUnit(u) {
    // 直读选区锚点 + 活动元素包含关系，不认 focusUnit 节
    // 点身份：块 DOM 在删除/重排后重挂、旧节点脱离文档，
    // 身份比对会把「光标在本块」误判为否、长按拾起抢走
    // 选词（任务33 探针⑫实证）。宿主统辖形态下活动元素
    // 是 run-host/list-wrap（包含单元），自带宿主块活动
    // 元素即单元本体。
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || !sel.anchorNode || !u.contains(sel.anchorNode)) return false;
    const ae = document.activeElement;
    return !!ae && (ae === u || ae.contains(u) || u.contains(ae));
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
  // LIFT_INSET（同心嵌套）；缩放原点/单因子 scale/抓握
  // 补偿全部以视觉面为基准（抓握点不漂移靠平移补偿解
  // 耦：补偿量 = 抓握点因面心缩放产生的位移，见
  // pickup）。拾起框由单元 ::before 按 CSS 变量几何绘
  // 制（applyLiftFrame + editor.css .mn-lifted）：::before
  // 在单元局部坐标系内、随单元 transform 同步变换，框
  // 几何以局部量逆映射表达，渲染后恰为「视觉面 ⊕ d」
  // ——与缩放钳制无关、四边恒等。单点常量，手感调整
  // 只改这里。
  const LIFT_INSET = 4;
  // 无面块拾起预览留白归一（iOS DragLift 同值同式，
  // 2026-12-09 用户真机图证待办预览贴底/顶大/右空）：
  // 有面块面内已有内距、框恒面 ⊕ LIFT_INSET；无面块
  // （文本/标题/待办/列表/分隔线/公式）面即单元盒、
  // 墨迹四边内距不对称，框按墨迹界归一到恒定留白、
  // 短行随墨收宽。半径 previewRadius 同 iOS。
  const PREVIEW_PAD_H = 12, PREVIEW_PAD_V = 10;
  const PREVIEW_RADIUS = 14;
  // 单元墨迹界（相对单元边框盒）：文本 Range 矩形并集
  // + 勾选钮/图标等非文本墨迹元素矩形；量不到回 null
  // （框回落等距外扩，确定性回落）。
  function inkRectOf(unit) {
    const ur = unit.getBoundingClientRect();
    let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
    const eat = (r) => {
      if (!r || r.width <= 0 || r.height <= 0) return;
      x0 = Math.min(x0, r.left); y0 = Math.min(y0, r.top);
      x1 = Math.max(x1, r.right); y1 = Math.max(y1, r.bottom);
    };
    try {
      const range = document.createRange();
      range.selectNodeContents(unit);
      for (const r of range.getClientRects()) eat(r);
    } catch (e) { /* 量测失败走回落 */ }
    unit.querySelectorAll('input, svg, img').forEach((el) => {
      if (!el.closest('.card-menu-panel')) eat(el.getBoundingClientRect());
    });
    if (!isFinite(x0)) return null;
    return { x: x0 - ur.left, y: y0 - ur.top, w: x1 - x0, h: y1 - y0 };
  }
  // 墨迹界 → 框四边外扩量（正外扩/负内收进空白带，
  // 同 iOS frameInsets）：内收恒放开——旧钳制下限
  // -pad*4（横 -48）使短行右空白 225 只内收 48、
  // 框右缘距墨 177px 成椭圆长条（2026-12-10 实报）。
  // 墨迹先裁进面盒防异常界翻转，其后四边恒 pad-空白
  // 带精确值，框宽恒 = 墨宽+2*PAD_H 由构造保证。
  function frameInsetsOf(surf, ink) {
    if (!surf.faceless || !ink) return null;
    const x0 = Math.max(0, ink.x), y0 = Math.max(0, ink.y);
    const x1 = Math.min(surf.w, ink.x + ink.w);
    const y1 = Math.min(surf.h, ink.y + ink.h);
    if (x1 <= x0 || y1 <= y0) return null;
    return {
      top: Math.min(PREVIEW_PAD_V - y0, PREVIEW_PAD_V),
      left: Math.min(PREVIEW_PAD_H - x0, PREVIEW_PAD_H),
      bottom: Math.min(PREVIEW_PAD_V - (surf.h - y1), PREVIEW_PAD_V),
      right: Math.min(PREVIEW_PAD_H - (surf.w - x1), PREVIEW_PAD_H),
      ink: { x: x0, y: y0, w: x1 - x0, h: y1 - y0 },
    };
  }
  const liftScaleFor = (dim) => dim > 0
    ? Math.max((dim - 2 * LIFT_INSET) / dim, 0.9) : 1;
  // 拾起浮层菜单覆盖面：卡族拾起单元（2026-12-23
  // 文本族拾起全删后，菜单编辑+删除仅卡族；MD 预览
  // 右键删除菜单不经拾起，见 canvas contextmenu）。
  // 项构成由 Rust 按 wtype 判定，桥只报单元类型与
  // 覆盖 bid 集。键盘管文本流删除、永不删非文本块
  // （K4），卡族拾起管整块删除。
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
    return { x: 0, y: 0, w: ur.width, h: ur.height, hs: cn.hs, vs: cn.vs, faceless: true };
  }
  // 拾起框落形：把「视觉面 ⊕ LIFT_INSET」换算到单元局
  // 部坐标写入 CSS 变量，.mn-lifted::before 据此绘制玻
  // 璃框。::before 随单元以 transform-origin（视觉面中
  // 心）单因子等比缩放 (sx = sy)：局部点 p 渲染为 O + s·(p−O)，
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
    const ins = frameInsetsOf(surf, surf.faceless ? inkRectOf(unit) : null);
    const it = ins ? ins.top : d, ib = ins ? ins.bottom : d;
    const il = ins ? ins.left : d, ir = ins ? ins.right : d;
    const cl = unit.clientLeft || 0, ct = unit.clientTop || 0;
    const hs = ins
      ? surf.hs.map(() => PREVIEW_RADIUS / sx)
      : surf.hs.map((v) => v + d / sx);
    const vs = ins
      ? surf.vs.map(() => PREVIEW_RADIUS / sy)
      : surf.vs.map((v) => v + d / sy);
    const rad = hs.map((v) => v.toFixed(2) + 'px').join(' ')
      + ' / ' + vs.map((v) => v.toFixed(2) + 'px').join(' ');
    if (ins) {
      // 无面块框几何按墨迹界逆映射（fix_plain_text_
      // enter_sync）：渲染框恒墨渲染界 ⊕ PAD，局部
      // 框 = 墨界 - PAD/s、宽 = 墨宽 + 2*PAD/s。
      // 旧式 surf.w+(il+ir)/s 把盒内空白带也除以
      // s，内收放开后短行局部框宽被空白/s 吃穿
      // （337+(12-265)/0.9≈56 < 墨宽），框右缘
      // 落进墨内；空白带是局部量恒不缩放、只有
      // PAD 是渲染量须逆映射，两者不可同除。
      unit.style.setProperty('--mn-lift-x',
        (ins.ink.x - PREVIEW_PAD_H / sx - cl).toFixed(2) + 'px');
      unit.style.setProperty('--mn-lift-y',
        (ins.ink.y - PREVIEW_PAD_V / sy - ct).toFixed(2) + 'px');
      unit.style.setProperty('--mn-lift-w',
        (ins.ink.w + 2 * PREVIEW_PAD_H / sx).toFixed(2) + 'px');
      unit.style.setProperty('--mn-lift-h',
        (ins.ink.h + 2 * PREVIEW_PAD_V / sy).toFixed(2) + 'px');
    } else {
      unit.style.setProperty('--mn-lift-x', (surf.x - il / sx - cl).toFixed(2) + 'px');
      unit.style.setProperty('--mn-lift-y', (surf.y - it / sy - ct).toFixed(2) + 'px');
      unit.style.setProperty('--mn-lift-w', (surf.w + (il + ir) / sx).toFixed(2) + 'px');
      unit.style.setProperty('--mn-lift-h', (surf.h + (it + ib) / sy).toFixed(2) + 'px');
    }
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
    // + 以视觉面中心为原点的单因子等比 scale（双轴取
    // 小者——双轴异因子时矮块纵轴恒钳 0.9、横轴约
    // 0.98，字形相对压扁约 8%，任务31 iOS 同病同修）；
    // 抓握点（钳制在单元盒内）因面心缩放产生的位移由
    // liftComp 平移补偿——translate 与 transform 同弹
    // 簧同帧推进，补偿量随缩放进度成比例，抓握点全程
    // 不漂移（位移公式 (g−c)·(1−s)，c 为视觉面中心）。
    const surf = resolveLiftSurface(unit);
    const gw = meta.r.width, gh = meta.r.height;
    const ls = Math.min(liftScaleFor(surf.w), liftScaleFor(surf.h));
    const lsx = ls, lsy = ls;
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
    // 拾起浮层菜单：卡族单元拾起即贴块弹出（编辑+删除，
    // 项构成 Rust 按 wtype 判）；手指转入拖动（位移
    // >10px）由 dragMove 收起，原地松手留存待点选。
    // wtype 取值：blk-wrap 自带 data-wtype；codeBlock
    // 段 data-btype（段本体或内层 ed-line）。
    const innerType = unit.querySelector ? unit.querySelector('[data-btype]') : null;
    const wtype0 = unit.getAttribute('data-wtype')
      || unit.getAttribute('data-btype')
      || (innerType ? innerType.getAttribute('data-btype') : '')
      || (unit.classList.contains('md-hit') ? 'md' : '')
      || (unit.classList.contains('list-wrap') ? 'list' : '')
      || 'block';
    drag.menuShown = true;
    dioxus.send(JSON.stringify({ op: 'cardMenu', id: bids[0], ids: bids, wtype: wtype0, anchor: 'card', rect: [meta.r.left, meta.r.top, meta.r.width, meta.r.height] }));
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
      // 菜单淡出 150ms（任务34 参数表）：先挂淡出类、
      // 延时发 hide 摘 DOM，不瞬消。
      const panel = document.querySelector('.card-menu-panel');
      if (panel) panel.classList.add('mn-menu-fading');
      setTimeout(() => dioxus.send(JSON.stringify({ op: 'cardMenuHide' })), 150);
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
      // 落点跨位触感刻度（任务34 参数表 selection tick；
      // 让位空档即指示、不另加指示线）。
      hapticTap();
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
    // 落位/取消同弹簧回落（任务34：response .26/damping
    // .82 以 260ms 弹簧令牌等效，取消不瞬跳）。
    d.unit.style.transition = 'translate 260ms var(--motion-spring), transform 260ms var(--motion-spring)';
    d.unit.style.translate = fx + 'px ' + fy + 'px';
    d.unit.style.transform = 'scale(1)';
    d.unit.addEventListener('transitionend', onSettleEnd);
    d.settleTimer = setTimeout(() => settleFallback(0), 340);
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
    d.unit.style.transition = 'translate 260ms var(--motion-spring), transform 260ms var(--motion-spring)';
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
  // 480 / 桌面 codeBlock·胶囊 hold 280），editor.css .mn-pressing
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
  // 选区模式判据（fix_web_selection_longpress_conflict，
  // 用户 2026-12-22 真机报全选/拖动选择与长按偶尔冲突）：
  // 非折叠选区与被按单元相交 = 用户已在选区流程（全选、
  // 拖选成选、长按选词后调整），本次按压归选区（系统
  // 菜单/手柄），长按拾起不得武装。旧仲裁只在按下瞬间
  // 按「光标是否在本块」快照判定：全选锚点在首块、长按
  // 后段块时 caretInUnit 为否 → 武装 + user-select:none
  // （可塌缩既有选区）→ 480ms 拾起销毁选区；拖选成选
  // 发生在武装窗内时选区形成无人取消按压、计时到期无
  // 复检照样拾起——冲突随锚点位置与成选时序偶发。根治
  // 为连续仲裁同判据三点：按下否决、武装窗内选区形成
  // 取消、计时到期复检；选区不与被按单元相交（他处选
  // 文、按卡片拾起）不干预。
  function selectionIntersectsUnit(u) {
    const sel = window.getSelection();
    if (!sel || !sel.rangeCount || sel.isCollapsed) return false;
    try { return sel.getRangeAt(0).intersectsNode(u); }
    catch (_) { return false; }
  }
  onGlobal(document, 'selectionchange', () => {
    if (!press) return;
    if (selectionIntersectsUnit(press.unit)) {
      pressNote('press cancel selection');
      mnNote('drag veto: selection formed during press src=editor-js-bridge');
      clearPress();
    }
  });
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
    // 文本族不武装：长按/拖选恒归原生选区（pickupAllowed
    // 单点），不挂 user-select:none、不出按压呈现。
    if (!pickupAllowed(u)) {
      mnNote('drag veto: text-family pickup retired (' + e.pointerType + ') src=editor-js-bridge');
      return;
    }
    const kind = unitKind(u);
    if (selectionIntersectsUnit(u)) {
      mnNote('drag veto: selection active on unit (' + e.pointerType + ') src=editor-js-bridge');
      return;
    }
    if (e.pointerType === 'mouse') {
      press = { unit: u, pointerId: e.pointerId, x: e.clientX, y: e.clientY, type: 'mouse', kind, timer: 0 };
      if (kind === 'text') {
        armPressVisual(u, 280);
        pressNote('press arm mouse');
        // codeBlock/胶囊静止 hold 280ms 拾起；与本块相交的非
        // 折叠选区在场则归选区模式不武装（见选区模式
        // 判据注），到期复检同判据。
        press.timer = setTimeout(() => {
          const p = press;
          clearPress();
          if (!p || composing) return;
          // 到期复检（连续仲裁第三点）：武装窗内成选且
          // selectionchange 被引擎合并/延迟时在此兜住，
          // 不再清选区强行拾起。
          if (selectionIntersectsUnit(p.unit)) {
            pressNote('press cancel selection');
            mnNote('drag veto: selection at pickup deadline (mouse) src=editor-js-bridge');
            return;
          }
          pickup(p.unit, p.pointerId, p.x, p.y);
        }, 280);
      }
    } else {
      // touch / pen 长按 480ms：codeBlock/胶囊光标在本块内不武
      // 装（选词接管）；光标不在本块时按下即给该单元临
      // 时 user-select:none，防系统选区抢跑（仅本次按压，
      // 双击选词不受影响）。
      if (kind === 'text' && caretInUnit(u)) {
        mnNote('drag veto: caret in text unit (touch) src=editor-js-bridge');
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
        if (selectionIntersectsUnit(p.unit)) {
          pressNote('press cancel selection');
          mnNote('drag veto: selection at pickup deadline (touch) src=editor-js-bridge');
          return;
        }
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
    // 桌面：原子/组合块移动 ≥6px 即拾起；codeBlock/胶囊 hold 中
    // 移动 >6px = 选词，本次按下永久放弃（不再武装，待
    // 下次 pointerdown）。
    if (press.kind === 'text') {
      if (d2 > 36) {
        mnNote('drag veto: text press moved >6px (selection) src=editor-js-bridge');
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
    return JSON.stringify({ html: el.innerHTML, pos: el.__mnStrip ? (el.__mnStrip.srcPos ?? el.__mnStrip.pos) : 0, vpos: el.__mnStrip ? el.__mnStrip.pos : 0, comp: el.__mnStrip && el.__mnStrip.compTail > 0 ? 1 : 0 });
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

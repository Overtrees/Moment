//! 每笔记滚动位置恢复（用户 2026-12-26 裁定，与 iOS
//! MomentEditorScrollRestore 同构）：锚 = 面 + 块 ID +
//! 块内偏移比例 + 块顶内容 Y，不存裸 offset——内容增
//! 删、字号/形态变化改块高时锚仍指同一块同一相对位
//! 置。离开写、进入首布局有界重试恢复；新建/初始落
//! 焦不恢复走原路径；锚块已删确定性回落顶部并记行。
//! 面集与 iOS 同名：单列 single、宽屏 flow 整页一面、
//! independent 左右栏 col0/col1 各一面；跨形态按锚块
//! 所在栏映射。存储 localStorage 单键 JSON 映射
//! noteId -> "surface|block|frac|topY;..."（与 iOS
//! UserDefaults 同形串），上限 500 篇截最旧。
//!
//! 纯判据（pick/target/parse/面映射）在本文件 Rust 侧
//! 单源并配单元断言；JS 安装器是其 DOM 执行面（量测
//! 块表、读写存储、滚动），判据式与 Rust 逐式对应、
//! 静态锁 §141 双认。捕获触发：滚动停稳去抖 500ms +
//! pagehide/visibilitychange hidden + 卸载清理前补捕，
//! 任一退出路径（返回/wiki/删篇/整页关闭）锚恒为最
//! 近停稳位，不依赖离页动画期 DOM 存活。Diag 决策行
//! info 级（diag::log / 桥 __mnNote 同级）带
//! src=editor-scroll，锁 L2 编辑会话恢复决策。

use super::super::*;

/// 锚（与 iOS ScrollRestoreStore.Anchor 同形）。
#[derive(Clone, Debug, PartialEq)]
pub(in crate::editor) struct ScrollAnchor {
    pub surface: String,
    pub block_id: String,
    pub frac: f64,
    pub top_y: f64,
}

/// 当前形态滚动面集（iOS surfaces 同判据）。
pub(in crate::editor) fn surfaces(wide: bool, independent: bool) -> Vec<&'static str> {
    if !wide {
        return vec!["single"];
    }
    if independent {
        vec!["col0", "col1"]
    } else {
        vec!["flow"]
    }
}

/// 锚面→当前面映射（iOS restoreSurface 同判据）：同形
/// 态直认；跨形态按锚块所在栏落面。
pub(in crate::editor) fn restore_surface(
    anchor_surface: &str,
    wide: bool,
    independent: bool,
    boundary: usize,
    block_index: usize,
) -> &'static str {
    let cur = surfaces(wide, independent);
    if let Some(s) = cur.iter().find(|s| **s == anchor_surface) {
        return s;
    }
    if !wide {
        return "single";
    }
    if !independent {
        return "flow";
    }
    if block_index < boundary {
        "col0"
    } else {
        "col1"
    }
}

/// 锚串解析（旧形 block|frac|topY 认 single，与 iOS
/// loadAll 同口径；坏段丢弃不挡其余面）。
pub(in crate::editor) fn parse_anchors(raw: &str) -> Vec<ScrollAnchor> {
    raw.split(';')
        .filter_map(|seg| {
            let p: Vec<&str> = seg.split('|').collect();
            if p.len() == 3 {
                let f: f64 = p[1].parse().ok()?;
                let y: f64 = p[2].parse().ok()?;
                return Some(ScrollAnchor {
                    surface: "single".to_string(),
                    block_id: p[0].to_string(),
                    frac: f.max(0.0),
                    top_y: y,
                });
            }
            if p.len() != 4 {
                return None;
            }
            let f: f64 = p[2].parse().ok()?;
            let y: f64 = p[3].parse().ok()?;
            Some(ScrollAnchor {
                surface: p[0].to_string(),
                block_id: p[1].to_string(),
                frac: f.max(0.0),
                top_y: y,
            })
        })
        .collect()
}

/// 选锚纯判据（iOS pick 同式，2026-12-26 平铺根治）：
/// 块表不平铺内容线——块间间隙与文末尾区不在块高
/// 内。顶线落间隙/尾区锚上方最近块、frac>1 同式编
/// 码越界量，恢复一式原样复现顶线；仅首块之上（页
/// 眉区）回 None=合法不存。
pub(in crate::editor) fn pick(
    blocks: &[(String, f64, f64)],
    top_line: f64,
) -> Option<ScrollAnchor> {
    let live: Vec<&(String, f64, f64)> = blocks.iter().filter(|b| b.2 > 0.0).collect();
    let mut above: Option<&(String, f64, f64)> = None;
    for b in &live {
        if b.1 <= top_line {
            above = Some(b);
        }
    }
    above.map(|b| ScrollAnchor {
        surface: "single".to_string(),
        block_id: b.0.clone(),
        frac: (top_line - b.1) / b.2,
        top_y: b.1,
    })
}

/// 恢复目标 offset 纯判据一式（iOS targetOffset 同
/// 式）：锚块当前内容顶 + 比例内偏移 − 顶线内距。
pub(in crate::editor) fn target_offset(
    anchor: &ScrollAnchor,
    cur_top: f64,
    cur_h: f64,
    top_pad: f64,
) -> f64 {
    cur_top + anchor.frac * cur_h - top_pad
}

/// JS 安装器（DOM 执行面）：捕获/恢复/清理三入口挂
/// window.__mnScrollRestoreCleanup（幂等、重挂先摘旧
/// 代，与 __mnWideCleanup/__mnBridgeCleanup 同口径；
/// 卸载由 sync_editor_cleanup 同步直调）。恢复结果经
/// dioxus.send 回 Rust 记 info 行；捕获行经桥
/// __mnNote 回传（dispatch 记 info 级 js note）。
const INSTALL_JS: &str = r#"
(() => {
  if (window.__mnScrollRestoreCleanup) window.__mnScrollRestoreCleanup();
  const NOTE = __NOTE_ID__, IS_NEW = __IS_NEW__;
  const KEY = 'moment_scroll_anchors_v1';
  const note = (s) => { try { if (window.__mnNote) window.__mnNote(s); } catch (_) {} };
  // 形态谓词与 columns.rs pane_form 同账（线E F4）：
  // Large 通用式或手机横屏（长边>=844、高<=560），
  // 旧宽屏式漏手机横屏致双栏锚恒按单列错存。
  const paneWide = () => {
    const w = innerWidth, h = innerHeight;
    return (w >= 768 && h >= 600) || w >= 1100
      || (w >= 600 && !(w > h && h <= 560))
      || (w > h && w >= 844 && h <= 560 && h > 0);
  };
  const bodyEl = () => document.querySelector('#editor-root .editor-body');
  const surfaces = () => {
    const body = bodyEl(); if (!body) return null;
    if (paneWide() && body.classList.contains('is-independent-scroll')) {
      const cols = [...body.querySelectorAll(':scope > .editor-column')];
      if (cols.length === 2 && getComputedStyle(cols[0]).overflowY === 'auto')
        return [{ name: 'col0', el: cols[0] }, { name: 'col1', el: cols[1] }];
    }
    if (paneWide() && body.classList.contains('is-flow-columns')) return [{ name: 'flow', el: null }];
    return [{ name: 'single', el: null }];
  };
  // 块表（内容坐标单源）：window 面 top=rect.top+scrollY；
  // 栏面 top=rect.top-栏rect.top+栏scrollTop。同 bid 多
  // 节点（游程宿主/卡包裹）认高者。flow 左栏后右栏拼
  // 表（iOS flow 两切片同序）。
  const table = (surf) => {
    let roots;
    if (surf.el) roots = [surf.el];
    else {
      const body = bodyEl(); if (!body) return [];
      const cols = [...body.querySelectorAll(':scope > .editor-column')];
      roots = cols.length ? cols : [body];
    }
    const seen = new Map();
    for (const root of roots) {
      for (const el of root.querySelectorAll('[data-bid]')) {
        const bid = el.dataset.bid; if (!bid) continue;
        const r = el.getBoundingClientRect(); if (r.height <= 0) continue;
        const top = surf.el
          ? r.top - surf.el.getBoundingClientRect().top + surf.el.scrollTop
          : r.top + (window.scrollY || 0);
        const prev = seen.get(bid);
        if (!prev || r.height > prev.h) seen.set(bid, { id: bid, top, h: r.height });
      }
    }
    return [...seen.values()];
  };
  // 静息顶距口径（线E F4，iOS editorRestingTopPad
  // 同账）：输入带 mn-kb-open 期 padding-top 回收
  // 至 chrome-top，锚恒按静息 content-top 换算，
  // 差值认令牌单源不写死数值。
  const topPad = (surf) => {
    let base;
    if (surf.el) base = parseFloat(getComputedStyle(surf.el).paddingTop) || 0;
    else {
      const pad = document.querySelector('#editor-root .editor-pad');
      base = pad ? (parseFloat(getComputedStyle(pad).paddingTop) || 0) : 0;
    }
    if (!document.documentElement.classList.contains('mn-kb-open')) return base;
    const root = getComputedStyle(document.documentElement);
    const rest = parseFloat(root.getPropertyValue('--landscape-content-top')) || 0;
    const band = parseFloat(root.getPropertyValue('--landscape-chrome-top')) || 0;
    return base + Math.max(0, rest - band);
  };
  const offsetOf = (surf) => surf.el ? surf.el.scrollTop : (window.scrollY || 0);
  // pick 与 Rust 纯判据逐式对应（§141 双认）。
  const pick = (blocks, topLine) => {
    // 平铺内容线（iOS 同式）：间隙/尾区锚上方最近块，
    // frac>1 编码越界量；仅页眉区回 null。
    let above = null;
    for (const b of blocks) {
      if (b.h > 0 && b.top <= topLine) above = b;
    }
    return above
      ? { block: above.id, frac: (topLine - above.top) / above.h, topY: above.top }
      : null;
  };
  const loadStore = () => {
    try { const v = JSON.parse(localStorage.getItem(KEY) || '{}'); return (v && typeof v === 'object') ? v : {}; }
    catch (_) { return {}; }
  };
  const capture = (why) => {
    const surfs = surfaces(); if (!surfs) return;
    const anchors = [];
    let captured = 0;
    for (const surf of surfs) {
      const t = table(surf);
      if (!t.some((b) => b.h > 0)) {
        // 逐面独立 capture（线E F4）：一面缺失
        // 只跳该面，余面照写（iOS 同口径）。
        note(`scroll-restore save note=${NOTE} surface=${surf.name} block=none why=geom-missing via=${why} src=editor-scroll`);
        continue;
      }
      captured++;
      const off = offsetOf(surf);
      const topLine = off + topPad(surf);
      const a = pick(t, topLine);
      if (a) anchors.push(`${surf.name}|${a.block}|${a.frac}|${a.topY}`);
      note(`scroll-restore save note=${NOTE} surface=${surf.name} block=${a ? a.block : 'none'} frac=${a ? Math.round(a.frac * 100) : -1} why=${a ? 'ok' : 'header'} via=${why} offset=${Math.round(off)} src=editor-scroll`);
    }
    if (!captured) return; // 全面缺失不写不删旧锚
    try {
      const store = loadStore();
      if (anchors.length) store[NOTE] = anchors.join(';'); else delete store[NOTE];
      const keys = Object.keys(store);
      while (keys.length > 500) delete store[keys.shift()];
      localStorage.setItem(KEY, JSON.stringify(store));
    } catch (_) {}
  };
  let timer = 0;
  const schedule = () => { clearTimeout(timer); timer = setTimeout(() => capture('scroll'), 500); };
  const onScroll = () => schedule();
  const onHide = () => capture('hide');
  const onVis = () => { if (document.visibilityState === 'hidden') capture('hide'); };
  window.addEventListener('scroll', onScroll, { passive: true });
  document.addEventListener('scroll', onScroll, { passive: true, capture: true });
  window.addEventListener('pagehide', onHide);
  document.addEventListener('visibilitychange', onVis);
  window.__mnScrollRestoreCleanup = () => {
    clearTimeout(timer);
    window.removeEventListener('scroll', onScroll);
    document.removeEventListener('scroll', onScroll, { capture: true });
    window.removeEventListener('pagehide', onHide);
    document.removeEventListener('visibilitychange', onVis);
    capture('drop');
    window.__mnScrollRestoreCleanup = null;
  };
  // 恢复：新建/初始落焦不恢复（iOS 同口径）；无锚静默
  // 回顶部即原位。首布局有界重试 30x50ms（iOS 同界）。
  if (IS_NEW) { dioxus.send('scroll-restore skip why=new-note src=editor-scroll'); return; }
  const raw = loadStore()[NOTE];
  if (!raw) { dioxus.send('scroll-restore skip why=no-anchor src=editor-scroll'); return; }
  const anchors = String(raw).split(';').map((seg) => {
    const p = seg.split('|');
    if (p.length === 3) return { surface: 'single', block: p[0], frac: Math.max(parseFloat(p[1]) || 0, 0) };
    if (p.length === 4) return { surface: p[0], block: p[1], frac: Math.max(parseFloat(p[2]) || 0, 0) };
    return null;
  }).filter(Boolean);
  if (!anchors.length) { dioxus.send('scroll-restore skip why=bad-anchor src=editor-scroll'); return; }
  let left = 30;
  const attempt = () => {
    const surfs = surfaces();
    const body = bodyEl();
    if (!surfs || !body) {
      if (--left > 0) { setTimeout(attempt, 50); return; }
      dioxus.send(`scroll-restore giveup block=${anchors[0].block} why=geom-missing src=editor-scroll`);
      return;
    }
    // 文档序与分界：栏面认左栏块数，单列/flow 认拼表序。
    const all = table(surfs[0].el ? { name: 'flow', el: null } : surfs[0]);
    if (!all.length) {
      if (--left > 0) { setTimeout(attempt, 50); return; }
      dioxus.send(`scroll-restore giveup block=${anchors[0].block} why=geom-missing src=editor-scroll`);
      return;
    }
    const boundary = surfs[0].el ? table(surfs[0]).length : all.length;
    const curNames = surfs.map((s) => s.name);
    const plan = [];
    let missing = 0;
    for (const a of anchors) {
      const idx = all.findIndex((b) => b.id === a.block);
      if (idx < 0) { missing++; continue; } // 锚块已删丢弃，不挡其余面
      let name;
      if (curNames.includes(a.surface)) name = a.surface;
      else if (curNames[0] === 'single') name = 'single';
      else if (curNames[0] === 'flow') name = 'flow';
      else name = idx < boundary ? 'col0' : 'col1';
      if (plan.some((p) => p.name === name)) continue; // 同面多锚认首锚
      plan.push({ name, anchor: a });
    }
    if (!plan.length) {
      // 块表已就绪而锚块全缺：确定性回落顶部（不重试
      // 到界，删块是终态非布局未就绪）。
      dioxus.send(`scroll-restore giveup block=${anchors[0].block} why=block-deleted src=editor-scroll`);
      return;
    }
    const lines = [];
    for (const p of plan) {
      const surf = surfs.find((s) => s.name === p.name);
      const row = table(surf).find((b) => b.id === p.anchor.block);
      if (!row || row.h <= 0) continue;
      const target = row.top + p.anchor.frac * row.h - topPad(surf);
      const max = surf.el
        ? Math.max(0, surf.el.scrollHeight - surf.el.clientHeight)
        : Math.max(0, document.documentElement.scrollHeight - window.innerHeight);
      const y = Math.min(Math.max(target, 0), max);
      window.__mnProgScroll = { y, until: Date.now() + 600 };
      if (surf.el) surf.el.scrollTop = y; else window.scrollTo(0, y);
      lines.push(`scroll-restore apply surface=${p.name} block=${p.anchor.block} target=${Math.round(target)} offset=${Math.round(offsetOf(surf))} src=editor-scroll`);
    }
    if (missing) lines.push(`scroll-restore giveup why=block-deleted n=${missing} src=editor-scroll`);
    dioxus.send(lines.join('\n') || `scroll-restore giveup block=${anchors[0].block} why=geom-missing src=editor-scroll`);
  };
  requestAnimationFrame(() => requestAnimationFrame(attempt));
})();
"#;

/// 挂载安装：恢复决策行回 Rust 记 info；捕获行经桥
/// __mnNote。is_new 锁定挂载值（新建不恢复）。
pub(in crate::editor) fn use_scroll_restore(memo_id: String, is_new: bool) {
    use_effect(move || {
        let js = INSTALL_JS
            .replace(
                "__NOTE_ID__",
                &serde_json::to_string(&memo_id).unwrap_or_default(),
            )
            .replace("__IS_NEW__", if is_new { "true" } else { "false" });
        spawn(async move {
            let mut eval = document::eval(&js);
            if let Ok(v) = eval.recv::<String>().await {
                for line in v.lines() {
                    diag::log("EDIT", line);
                }
            }
        });
    });
}

#[cfg(test)]
mod tests {
    use super::*;

    fn blocks() -> Vec<(String, f64, f64)> {
        vec![
            ("a".into(), 155.0, 100.0),
            ("b".into(), 255.0, 200.0),
            ("c".into(), 455.0, 50.0),
        ]
    }

    #[test]
    fn pick_hits_block_and_frac() {
        let a = pick(&blocks(), 355.0).unwrap();
        assert_eq!(a.block_id, "b");
        assert!((a.frac - 0.5).abs() < 1e-9);
        assert_eq!(a.top_y, 255.0);
    }

    #[test]
    fn pick_header_none_gap_and_tail_tile() {
        // 页眉区合法不存（负对照：顶线在首块之上不锚首块）
        assert!(pick(&blocks(), 100.0).is_none());
        // 间隙（b 底 455 与 c 顶 455 相接处上方块内）与
        // 文末尾区：锚上方最近块 frac>1 编码越界量，
        // 不钳 1（负对照：钳 1 即恢复系统性偏低）。
        let gapped = vec![
            ("a".into(), 155.0, 100.0),
            ("b".into(), 300.0, 100.0),
        ];
        let a = pick(&gapped, 280.0).unwrap();
        assert_eq!(a.block_id, "a");
        assert!((a.frac - 1.25).abs() < 1e-9);
        let a = pick(&blocks(), 9999.0).unwrap();
        assert_eq!(a.block_id, "c");
        assert!(a.frac > 1.0);
        // frac>1 锚串解析不钳（旧锚 frac<=1 兼容）
        let v = parse_anchors("single|c|2.5|455");
        assert_eq!(v[0].frac, 2.5);
    }

    #[test]
    fn target_offset_one_formula() {
        let a = ScrollAnchor {
            surface: "single".into(),
            block_id: "b".into(),
            frac: 0.5,
            top_y: 255.0,
        };
        // 块高翻倍（形态/字号变化）比例不变：新顶 300
        // 高 400，目标 = 300+200-155。
        assert_eq!(target_offset(&a, 300.0, 400.0, 155.0), 345.0);
    }

    #[test]
    fn parse_new_and_legacy_forms() {
        let v = parse_anchors("col0|b1|0.25|900;col1|b9|1|2400");
        assert_eq!(v.len(), 2);
        assert_eq!(v[1].surface, "col1");
        // 旧形认 single；坏段丢弃不挡其余
        let v = parse_anchors("bad;b2|0.5|300");
        assert_eq!(v.len(), 1);
        assert_eq!(v[0].surface, "single");
        assert_eq!(v[0].block_id, "b2");
    }

    #[test]
    fn surface_mapping_cross_form() {
        assert_eq!(surfaces(false, true), vec!["single"]);
        assert_eq!(surfaces(true, false), vec!["flow"]);
        assert_eq!(surfaces(true, true), vec!["col0", "col1"]);
        // 同形态直认
        assert_eq!(restore_surface("col1", true, true, 10, 3), "col1");
        // 单列锚进双栏按锚块所在栏
        assert_eq!(restore_surface("single", true, true, 10, 3), "col0");
        assert_eq!(restore_surface("single", true, true, 10, 12), "col1");
        // 双栏锚回单列/flow
        assert_eq!(restore_surface("col1", false, true, 10, 12), "single");
        assert_eq!(restore_surface("col0", true, false, 10, 3), "flow");
    }
}

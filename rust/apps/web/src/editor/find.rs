//! 页内查找（feat_web_find，与 iOS 轻量版同口径）：
//! 更多菜单「查找」行 / Cmd/Ctrl+F 唤起查找栏；临时
//! 呈现层——不写正文、不碰选区。匹配认编辑面可见
//! 文本（.editor-body 文本节点，按块拼接跨行内标记），
//! 大小写不敏感（trim + Unicode 小写折叠，与首页
//! 搜索 core::search 规范化同口径）；高亮走 CSS
//! Custom Highlight API（::highlight(mn-find*)），
//! 不支持时降级仅滚动定位 + 计数；跳转滚动命中至
//! 视口偏上（35%），关闭/Esc 清高亮恢复。

use super::*;

/// 查找引擎 JS：入参经占位替换（查询 JSON 串 + 步进
/// 方向 -1/0/1），回送 "n/m/hl"（hl=高亮 API 在位）。
/// 状态（查询/当前序）存 window.__mnFindState，逐次
/// 重算范围（DOM 编辑后旧 Range 不复用）；同查询步进
/// 才沿用序，新查询恒回首命中（iOS 同口径）。
const FIND_JS: &str = r#"
const qRaw = __QUERY__;
const dir = __DIR__;
const clearHl = () => { try { CSS.highlights.delete('mn-find'); CSS.highlights.delete('mn-find-current'); } catch (e) {} };
const q = qRaw.trim().toLowerCase();
const root = document.querySelector('.editor-body');
if (!root || !q) { clearHl(); window.__mnFindState = null; dioxus.send('0/0/0'); }
else {
  const blocks = new Map();
  const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
  let node;
  while ((node = walker.nextNode())) {
    const p = node.parentElement;
    if (!p || !node.nodeValue) continue;
    if (p.closest('.editor-find-bar, script, style, textarea, input, select')) continue;
    const host = p.closest('[data-bid]') || p;
    if (!blocks.has(host)) blocks.set(host, []);
    blocks.get(host).push(node);
  }
  const ranges = [];
  for (const segs of blocks.values()) {
    let folded = '';
    const map = [];
    let orig = 0;
    const segStart = [];
    for (const seg of segs) {
      segStart.push(orig);
      for (const ch of seg.nodeValue) {
        const f = ch.toLowerCase();
        for (let k = 0; k < f.length; k++) map.push(orig);
        folded += f;
        orig += ch.length;
      }
    }
    map.push(orig);
    const locate = (pos) => {
      let lo = 0, hi = segs.length - 1, ans = 0;
      while (lo <= hi) { const mid = (lo + hi) >> 1; if (segStart[mid] <= pos) { ans = mid; lo = mid + 1; } else hi = mid - 1; }
      return [segs[ans], Math.min(pos - segStart[ans], segs[ans].nodeValue.length)];
    };
    let at = 0;
    while (true) {
      const hit = folded.indexOf(q, at);
      if (hit < 0) break;
      const s = map[hit], e = map[hit + q.length];
      const [sn, so] = locate(s), [en, eo] = locate(e);
      const r = document.createRange();
      r.setStart(sn, so); r.setEnd(en, eo);
      ranges.push(r);
      at = hit + Math.max(q.length, 1);
    }
  }
  const m = ranges.length;
  if (!m) { clearHl(); window.__mnFindState = { q, idx: 0 }; dioxus.send('0/0/0'); }
  else {
    const prev = window.__mnFindState;
    let idx = 0;
    // 同查询 dir=0（重开恢复/原地重算）保留当前序，
    // 步进才移动；新查询恒回首命中。
    if (prev && prev.q === q) { idx = Math.min(prev.idx, m - 1); if (dir !== 0) idx = ((idx + dir) % m + m) % m; }
    window.__mnFindState = { q, idx };
    let hl = 0;
    try {
      const all = new Highlight(...ranges); all.priority = 1;
      const cur = new Highlight(ranges[idx]); cur.priority = 2;
      CSS.highlights.set('mn-find', all);
      CSS.highlights.set('mn-find-current', cur);
      hl = 1;
    } catch (e) { clearHl(); }
    const rect = ranges[idx].getBoundingClientRect();
    const anchor = ranges[idx].startContainer.parentElement;
    let scroller = anchor;
    while (scroller && scroller !== document.body) {
      const cs = getComputedStyle(scroller);
      if ((cs.overflowY === 'auto' || cs.overflowY === 'scroll') && scroller.scrollHeight > scroller.clientHeight + 1) break;
      scroller = scroller.parentElement;
    }
    if (scroller && scroller !== document.body) {
      const sr = scroller.getBoundingClientRect();
      scroller.scrollBy({ top: rect.top - sr.top - scroller.clientHeight * 0.35, behavior: 'smooth' });
    } else {
      window.scrollBy({ top: rect.top - window.innerHeight * 0.35, behavior: 'smooth' });
    }
    dioxus.send((idx + 1) + '/' + m + '/' + hl);
  }
}
"#;

// 关闭只清高亮、保留 __mnFindState（查询+当前序）：
// 重开时栏挂载重跑 dir=0 据此恢复高亮与计数序位
// （2026-12-27 云端实跑：重开计数在、高亮不在）。
const FIND_CLEAR_JS: &str = "try { CSS.highlights.delete('mn-find'); CSS.highlights.delete('mn-find-current'); } catch (e) {} dioxus.send(null);";

/// Cmd/Ctrl+F 唤起（编辑页在场期间常驻）：capture
/// 段拦截并 preventDefault（不落浏览器原生查找），
/// 只认编辑器实例生命周期——卸载经 sync_editor_
/// cleanup 摘 __mnFindKey，不劫持其他页面。Alt 组合
/// 与组字中不拦（系统/输入法保留）。
pub(super) fn use_find_shortcut(mut find_open: Signal<bool>) {
    use_effect(move || {
        spawn(async move {
            let mut eval = document::eval(
                "if (window.__mnFindKey) document.removeEventListener('keydown', window.__mnFindKey, true); \
                 const f = (e) => { \
                   if (!(e.metaKey || e.ctrlKey) || e.altKey || e.isComposing) return; \
                   if (!e.key || e.key.toLowerCase() !== 'f') return; \
                   e.preventDefault(); dioxus.send('find'); \
                 }; \
                 window.__mnFindKey = f; document.addEventListener('keydown', f, true);",
            );
            while let Ok(msg) = eval.recv::<String>().await {
                if msg == "find" {
                    if !*find_open.peek() {
                        find_open.set(true);
                    }
                    diag::log("EDIT", "find open src=shortcut");
                    // 已开时再按 = 回焦输入并全选（原生
                    // 查找栏同语义）；首开聚焦归栏挂载。
                    spawn(async move {
                        let mut eval = document::eval(
                            "const i = document.querySelector('.editor-find-input'); if (i) { i.focus({ preventScroll: true }); i.select(); } dioxus.send(null);",
                        );
                        let _ = eval.recv::<Value>().await;
                    });
                }
            }
        });
    });
}


/// 执行一次查找（dir -1/0/1）：重算范围+高亮+计数
/// 回填。栏挂载（首开/重开）与输入/步进共用单源。
fn run_find(query: Signal<String>, mut count: Signal<(usize, usize)>, dir: i32) {
    let q = query.read().clone();
    spawn(async move {
        let js = FIND_JS
            .replace("__QUERY__", &serde_json::to_string(&q).unwrap_or_else(|_| "\"\"".into()))
            .replace("__DIR__", &dir.to_string());
        let mut eval = document::eval(&js);
        if let Ok(s) = eval.recv::<String>().await {
            let parts: Vec<usize> = s
                .split('/')
                .map(|p| p.parse().unwrap_or(0))
                .collect();
            if parts.len() == 3 {
                count.set((parts[0], parts[1]));
                diag::log(
                    "EDIT",
                    &format!(
                        "find n={}/{} hl={} dir={dir} src=editor-find",
                        parts[0], parts[1], parts[2]
                    ),
                );
            }
        }
    });
}

/// 查找栏：输入 + 命中计数 n/m + 上/下一个 + 关闭。
/// Esc 在输入内关栏（stopPropagation 防 Esc 关闭链
/// 连关下层浮层）；Enter 下一个、Shift+Enter 上一个。
#[component]
pub(super) fn FindBar(mut open: Signal<bool>) -> Element {
    let mut query = use_signal(String::new);
    let mut count = use_signal(|| (0usize, 0usize));
    if !*open.read() {
        return rsx! {};
    }
    let run = move |dir: i32| run_find(query, count, dir);
    fn close_find(mut open: Signal<bool>) {
        open.set(false);
        diag::log("EDIT", "find close src=editor-find");
        spawn(async move {
            let mut eval = document::eval(FIND_CLEAR_JS);
            let _ = eval.recv::<Value>().await;
        });
    }
    let (n, m) = *count.read();
    let count_text = crate::i18n::tf(
        "editor.find_count",
        &[("n", &n.to_string()), ("m", &m.to_string())],
    );
    rsx! {
        div {
            class: "editor-find-bar",
            role: "search",
            onmounted: move |_| {
                // 重开恢复：查询留存时重跑 dir=0 重建
                // 高亮（序位认 __mnFindState 保留值）。
                if !query.peek().trim().is_empty() {
                    run_find(query, count, 0);
                }
                spawn(async move {
                    let mut eval = document::eval(
                        "const i = document.querySelector('.editor-find-input'); if (i) { i.focus({ preventScroll: true }); i.select(); } dioxus.send(null);",
                    );
                    let _ = eval.recv::<Value>().await;
                });
            },
            span { class: "editor-find-icon",
                crate::icons::Icon { name: "search".to_string(), size: 18, stroke_width: "2.2".to_string(), stroke: "var(--panel-glyph-muted)".to_string() }
            }
            input {
                class: "editor-find-input",
                r#type: "text",
                value: "{query}",
                placeholder: "{crate::i18n::t(\"editor.find\")}",
                aria_label: "{crate::i18n::t(\"editor.find\")}",
                oninput: move |e| {
                    query.set(e.value());
                    run(0);
                },
                onkeydown: move |e: Event<KeyboardData>| {
                    match e.key() {
                        Key::Enter => {
                            e.prevent_default();
                            run(if e.modifiers().shift() { -1 } else { 1 });
                        }
                        Key::Escape => {
                            e.prevent_default();
                            e.stop_propagation();
                            close_find(open);
                        }
                        _ => {}
                    }
                },
            }
            span { class: "editor-find-count", "{count_text}" }
            button {
                class: "editor-find-btn",
                aria_label: "{crate::i18n::t(\"editor.find_prev\")}",
                onclick: move |_| run(-1),
                crate::icons::Icon { name: "chevron-up".to_string(), size: 18, stroke_width: "2.2".to_string(), stroke: "var(--panel-glyph-muted)".to_string() }
            }
            button {
                class: "editor-find-btn",
                aria_label: "{crate::i18n::t(\"editor.find_next\")}",
                onclick: move |_| run(1),
                crate::icons::Icon { name: "chevron-down".to_string(), size: 18, stroke_width: "2.2".to_string(), stroke: "var(--panel-glyph-muted)".to_string() }
            }
            button {
                class: "editor-find-btn",
                aria_label: "{crate::i18n::t(\"editor.find_close\")}",
                onclick: move |_| close_find(open),
                crate::icons::Icon { name: "x".to_string(), size: 18, stroke_width: "2.2".to_string(), stroke: "var(--panel-glyph-muted)".to_string() }
            }
        }
    }
}

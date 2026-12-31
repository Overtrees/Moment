//! 斜杠执行组 hooks（批 14 三轮自 editor.rs 拆出）：
//! 斜杠面板点击的命令分流执行与链接表单提交。段内代码
//! 逐字搬移，只做文件组织，行为不变。

use super::super::*;
use dioxus_core::spawn_forever;

/// 行内斜杠命令单源在 editor/session.rs（W1），此处转引。
pub(in crate::editor) use super::super::session::INLINE_ACTS;

pub(in crate::editor) fn use_slash_click(
    mut doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    mut slash_click: Signal<Option<(String, String)>>,
    focus_req: Signal<Option<(String, usize)>>,
    md_edit: Signal<Option<String>>,
    mut dom_set: Signal<Option<(String, String, usize)>>,
    persist: PersistHandle,
    mut active_edit: Signal<Option<String>>,
    hist: Signal<Vec<HistSnap>>,
    hist_idx: Signal<usize>,
    hist_clock: Signal<(f64, bool)>,
    layout_sig: Signal<Option<moment_core::MemoLayout>>,
    manifest: Signal<String>,
    memo_id: String,
) {
// 斜杠面板的点击在 Editor 作用域里执行（SlashPanel 点击后
// 立即卸载，它自己 spawn 的异步会被一并取消——踩过）。
// 按命令类别分流：行内命令走 __mnInline 就地执行；图片/画廊
// 走文件选择替换当前块；其余走 strip + op_convert。
{
    let persist = persist.clone();
    use_effect(move || {
        let click = slash_click.read().clone();
        if let Some((bid, act)) = click {
            slash_click.set(None);
            // 插件命令位点击（PHASE3 §3）：剥斜杠
            // 令牌落盘后无头运行对应 commandId，
            // 不入最近使用、不走内置命令分流；
            // 命令门在面板执行前复核声明∩授权。
            if let Some(rest) =
                act.strip_prefix("plugin\u{1f}")
            {
                let mut parts = rest.split('\u{1f}');
                if let (Some(pid), Some(cid)) =
                    (parts.next(), parts.next())
                {
                    let (pid, cid) =
                        (pid.to_string(), cid.to_string());
                    let persist = persist.clone();
                    let memo_id = memo_id.clone();
                    spawn_forever(async move {
                        let js = format!(
                            "dioxus.send(window.__mnStripSlash ? window.__mnStripSlash({}) : '');",
                            serde_json::to_string(&bid)
                                .unwrap_or_default()
                        );
                        let mut eval =
                            document::eval(&js);
                        let raw = eval
                            .recv::<String>().await
                            .unwrap_or_default();
                        let html =
                            serde_json::from_str::<Value>(
                                &raw)
                            .ok()
                            .and_then(|v| v.get("html")
                                .and_then(|h| h.as_str())
                                .map(|h| h.to_string()))
                            .unwrap_or(raw);
                        let mut d = doc.read().clone();
                        if let Some(loc) =
                            find_loc(&d, &bid)
                        {
                            node_at_mut(&mut d, loc)
                                .children = Some(
                                editor_html_to_inlines(
                                    &html));
                            doc.set(d.clone());
                            persist.call(
                                d,
                                title.read().clone(),
                                data);
                        }
                        crate::diag::log("PLUGIN",
                            &format!(
                            "command click plugin={pid} \
                             command={cid} note={memo_id} \
                             block={bid} src=editor-slash"));
                        crate::plugin_host::run_command(
                            data, manifest, pid, cid,
                            "slash".to_string(),
                            memo_id, bid,
                            String::new(), false);
                    });
                }
                return;
            }
            slash_record_recent(&act);
            let persist = persist.clone();
            if INLINE_ACTS.contains(&act.as_str()) {
                // 源码编辑态宿主（双态套用批 §2.8③）：行
                // 内命令在源码里是字面标记（** 等），走
                // __mnInlineSrc 以纯文本口径包裹、回源码
                // 文本整块落单文本节点——元素包裹路
                // （__mnInline + editor_html_to_inlines）
                // 会把标记解析成行内节点、腐蚀源码形态。
                let in_src = md_edit.read().as_deref() == Some(bid.as_str());
                // spawn_forever：slash_click.set(None) 会再入
                // 本 effect 并 cancel 普通 spawn，strip 已做
                // 完 convert 却被掐掉 → 编辑态内再套用表观
                // 「只剥 /、骨架不换」（MB-C，2026-12-06）。
                spawn_forever(async move {
                    if in_src {
                        let js = format!(
                            "const t = window.__mnInlineSrc ? window.__mnInlineSrc({}, {}) : ''; dioxus.send(JSON.stringify({{ text: t, strip: window.__mnInlineStrip || null }}));",
                            serde_json::to_string(&act).unwrap_or_default(),
                            serde_json::to_string(&bid).unwrap_or_default()
                        );
                        let mut eval = document::eval(&js);
                        let raw = eval.recv::<String>().await.unwrap_or_default();
                        let parsed: Value = serde_json::from_str(&raw).unwrap_or(Value::Null);
                        let text = parsed
                            .get("text")
                            .and_then(|t| t.as_str())
                            .unwrap_or("")
                            .to_string();
                        let mut d = doc.read().clone();
                        if let Some(loc) = find_loc(&d, &bid) {
                            // 斜杠令牌整块撤销（线 BM）：源码
                            // 态行内命令同口径收口。
                            if let Some(strip_text) = parsed
                                .get("strip")
                                .and_then(|s| s.get("text"))
                                .and_then(|t| t.as_str())
                            {
                                let strip_pos = parsed
                                    .get("strip")
                                    .and_then(|s| s.get("pos"))
                                    .and_then(|p| p.as_u64())
                                    .unwrap_or(0) as usize;
                                let mut stripped = doc.read().clone();
                                if let Some(sloc) = find_loc(&stripped, &bid) {
                                    node_at_mut(&mut stripped, sloc).children =
                                        Some(vec![text_node(&normalize_md_src_text(strip_text))]);
                                    hist_collapse_slash_token(
                                        hist,
                                        hist_idx,
                                        hist_clock,
                                        &bid,
                                        strip_pos,
                                        &stripped,
                                        layout_json(&layout_sig.read().clone()),
                                    );
                                }
                            }
                            node_at_mut(&mut d, loc).children =
                                Some(vec![text_node(&text)]);
                            doc.set(d.clone());
                            persist.call(d, title.read().clone(), data);
                            diag::log("EDIT", &format!("slash inline src {act} {bid} src=editor-slash-fx"));
                        } else {
                            diag::log_warn(
                                "EDIT",
                                &format!("slash inline src {act} discarded: block {bid} gone src=editor-slash-fx"),
                            );
                        }
                        return;
                    }
                    // 回包带 __mnInline 收尾落点（批七修复
                    // 线）：写回后须先把块标回编辑中再 set
                    // doc——面板点击的 blurBlock 已清
                    // active_edit，不标回则含 MD 语法的块在
                    // 写回重渲染时翻成预览（游程成员门
                    // para_md×active）、光标随旧 DOM 丢失；
                    // 标回后按落点发 focus_req 复位光标。
                    let js = format!(
                        "const h = window.__mnInline ? window.__mnInline({}, {}) : ''; dioxus.send(JSON.stringify({{ html: h, caret: window.__mnInlineCaret || null, strip: window.__mnInlineStrip || null }}));",
                        serde_json::to_string(&act).unwrap_or_default(),
                        serde_json::to_string(&bid).unwrap_or_default()
                    );
                    let mut eval = document::eval(&js);
                    let raw = eval.recv::<String>().await.unwrap_or_default();
                    let parsed: Value = serde_json::from_str(&raw).unwrap_or(Value::Null);
                    let html = parsed
                        .get("html")
                        .and_then(|h| h.as_str())
                        .unwrap_or("")
                        .to_string();
                    let caret = parsed
                        .get("caret")
                        .and_then(|c| c.get("off"))
                        .and_then(|o| o.as_u64())
                        .map(|o| o as usize);
                    let caret_len = parsed
                        .get("caret")
                        .and_then(|c| c.get("len"))
                        .and_then(|o| o.as_u64())
                        .map(|o| o as usize)
                        .unwrap_or(0);
                    let mut d = doc.read().clone();
                    if let Some(loc) = find_loc(&d, &bid) {
                        node_at_mut(&mut d, loc).children =
                            Some(editor_html_to_inlines(&html));
                        active_edit.set(Some(bid.clone()));
                        // 派生重涂（fix_web_slash_tag_paint）：
                        // hashtag 只插纯文本 #种子、样式靠
                        // core 派生涂装（mn-tag-text 蓝字），
                        // 活 DOM 非受控不随 doc.set 回写，
                        // 此前本路不推重涂 → 插入后恒黑，
                        // 手输经 inputSync 推涂才蓝。落模型
                        // 后同拍推涂，与打字路同口径；
                        // __mnPaint 保选区（种子选中不跳过）。
                        queue_inline_paints(&d, std::slice::from_ref(&bid));
                        // 斜杠令牌整块撤销（线 BM）：行内命
                        // 令同口径——以 __mnInline 剥离后
                        // HTML 构造剥离态收口令牌生长态，
                        // 再落最终 doc（history_watch 压插
                        // 入后快照）。
                        if let Some(strip_html) = parsed
                            .get("strip")
                            .and_then(|s| s.get("html"))
                            .and_then(|h| h.as_str())
                        {
                            let strip_pos = parsed
                                .get("strip")
                                .and_then(|s| s.get("pos"))
                                .and_then(|p| p.as_u64())
                                .unwrap_or(0) as usize;
                            let mut stripped = doc.read().clone();
                            if let Some(sloc) = find_loc(&stripped, &bid) {
                                node_at_mut(&mut stripped, sloc).children =
                                    Some(editor_html_to_inlines(strip_html));
                                hist_collapse_slash_token(
                                    hist,
                                    hist_idx,
                                    hist_clock,
                                    &bid,
                                    strip_pos,
                                    &stripped,
                                    layout_json(&layout_sig.read().clone()),
                                );
                            }
                        }
                        doc.set(d.clone());
                        persist.call(d, title.read().clone(), data);
                        if let Some(off) = caret {
                            if caret_len > 0 {
                                // 种子选中复位（2026-12-08 裁定）：
                                // focus_req 只带折叠光标会吞选区，
                                // 改直发挂载守卫带选区长度落点
                                let js = format!(
                                    "if (window.__mnFocusAtMount) {{ window.__mnFocusAtMount({}, {}, {}); }}",
                                    serde_json::to_string(&bid).unwrap_or_default(),
                                    off,
                                    caret_len
                                );
                                document::eval(&js);
                            } else {
                                let mut focus_req = focus_req;
                                focus_req.set(Some((bid.clone(), off)));
                            }
                        }
                        diag::log(
                            "EDIT",
                            &format!("slash inline {act} {bid} seed_sel={caret_len} src=editor-slash-fx"),
                        );
                    } else {
                        // 目标块已消失（feat_web_diag_decision_coverage）
                        diag::log_warn(
                            "EDIT",
                            &format!("slash inline {act} discarded: block {bid} gone src=editor-slash-fx"),
                        );
                    }
                });
            } else {
                spawn_forever(async move {
                    let js = format!(
                        "dioxus.send(window.__mnStripSlash ? window.__mnStripSlash({}) : '');",
                        serde_json::to_string(&bid).unwrap_or_default()
                    );
                    let mut eval = document::eval(&js);
                    let raw = eval.recv::<String>().await.unwrap_or_default();
                    // __mnStripSlash 返回 {html, pos, comp} JSON
                    //（D-11 + 组字尾标志）；解析失败时整串作
                    // html、pos=0、comp=false
                    let (html, pos, comp, vpos) = serde_json::from_str::<Value>(&raw)
                        .ok()
                        .and_then(|v| {
                            v.get("html")
                                .and_then(|h| h.as_str())
                                .map(|h| (h.to_string(), v.get("pos").and_then(|p| p.as_u64()).unwrap_or(0) as usize, v.get("comp").and_then(|c| c.as_u64()).unwrap_or(0) != 0, v.get("vpos").and_then(|p| p.as_u64()).unwrap_or(0) as usize))
                        })
                        .unwrap_or((raw, 0, false, 0));
                    // 斜杠令牌整块撤销（线 BM）：面板点击
                    // 路与键盘 slashApply 同口径——转换落
                    // 模型前以剥离后 html 构造剥离态，令
                    // 牌生长态快照整组弹出、剥离态入栈为
                    // 边界；随后 history_watch 压插入后快
                    // 照。无令牌入口恒 no-op。
                    {
                        let mut stripped = doc.read().clone();
                        if let Some(loc) = find_loc(&stripped, &bid) {
                            node_at_mut(&mut stripped, loc).children =
                                Some(editor_html_to_inlines(&html));
                            hist_collapse_slash_token(
                                hist,
                                hist_idx,
                                hist_clock,
                                &bid,
                                vpos,
                                &stripped,
                                layout_json(&layout_sig.read().clone()),
                            );
                        }
                    }
                    let mut doc = doc;
                    let mut focus_req = focus_req;
                    let mut md_edit = md_edit;
                    match op_convert(&mut doc, &bid, &act, &html, pos, comp, &mut focus_req, &mut md_edit, &mut dom_set) {
                        Some(ConvertOutcome::Md(target, src, off)) => {
                            // MD 双态：非受控 mdsrc 换骨架须
                            // dom_set 回写（与 dispatch slashApply
                            // 同口径；仅 focus arm 不够，MB-C）。
                            // target 为源码段 id（表格拆段时非触发 bid）。
                            sync_arm_md_focus_sel(&target, off, md_seed_sel_len(&act, &src, off));
                            if md_edit.read().as_deref() == Some(target.as_str()) {
                                push_md_src_dom(&mut dom_set, &target, &src, off);
                            }
                        }
                        Some(ConvertOutcome::AtomPanel(host, atom_id)) => {
                            // 空段首插原子：开子编辑面板改种子
                            // （fix/web-slash-head-mix）。
                            let js = format!(
                                "if (window.__mnOpenAtomEditorById) window.__mnOpenAtomEditorById({}, {});",
                                serde_json::to_string(&host).unwrap_or_default(),
                                serde_json::to_string(&atom_id).unwrap_or_default()
                            );
                            document::eval(&js);
                        }
                        None => {}
                    }
                    persist.call(doc.read().clone(), title.read().clone(), data);
                });
            }
        }
    });
}
}

pub(in crate::editor) fn use_link_submit(
    mut doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    mut link_click: Signal<Option<(String, String)>>,
    mut link_for: Signal<Option<String>>,
    persist: PersistHandle,
    focus_req: Signal<Option<(String, usize)>>,
    mut active_edit: Signal<Option<String>>,
    mut panel: Signal<Option<(String, String, f64, f64, f64)>>,
    hist: Signal<Vec<HistSnap>>,
    hist_idx: Signal<usize>,
    hist_clock: Signal<(f64, bool)>,
    layout_sig: Signal<Option<moment_core::MemoLayout>>,
) {
// 链接表单提交：__mnStripSlash 后 __mnApplyLink（桥内恢复
// 打开表单前保存的选区），返回的 HTML 对齐模型
{
    let persist = persist.clone();
    use_effect(move || {
        let click = link_click.read().clone();
        if let Some((bid, url)) = click {
            link_click.set(None);
            link_for.set(None);
            // 提交恒关斜杠面板（hashtag×link 面板残留根
            // 治）：表单输入/落点恢复期间 slash op 可能把
            // 面板重开，残留面板挡完成点按、段落不转预览。
            panel.set(None);
            slash_record_recent("link");
            let persist = persist.clone();
            spawn(async move {
                let js = format!(
                    "const s = window.__mnStripSlash ? JSON.parse(window.__mnStripSlash({0}) || '{{}}') : {{}}; const h = window.__mnApplyLink ? window.__mnApplyLink({1}, {0}) : ''; dioxus.send(JSON.stringify({{ html: h, stripHtml: s.html || '', stripPos: s.vpos ?? s.pos ?? 0, caret: window.__mnLinkCaret || null }}));",
                    serde_json::to_string(&bid).unwrap_or_default(),
                    serde_json::to_string(&url).unwrap_or_default()
                );
                let mut eval = document::eval(&js);
                let raw = eval.recv::<String>().await.unwrap_or_default();
                let parsed: Value = serde_json::from_str(&raw).unwrap_or(Value::Null);
                let html = parsed
                    .get("html")
                    .and_then(|h| h.as_str())
                    .unwrap_or("")
                    .to_string();
                let caret = parsed
                    .get("caret")
                    .and_then(|c| c.get("off"))
                    .and_then(|o| o.as_u64())
                    .map(|o| o as usize)
                    .map(|off| {
                        // 字面链接落点源码坐标→可见坐标
                        // （link×italic 根治）：涂装面 <a>
                        // 只显链接文字，focus rangePoint 按
                        // 可见长落点；字面定界开销 = url+4
                        // （[ ]( )），createLink 路已是可见
                        // 坐标不扣。
                        let literal = parsed
                            .get("caret")
                            .and_then(|c| c.get("literal"))
                            .and_then(|l| l.as_bool())
                            .unwrap_or(false);
                        if literal {
                            off.saturating_sub(url.len() + 4)
                        } else {
                            off
                        }
                    });
                let mut d = doc.read().clone();
                if let Some(loc) = find_loc(&d, &bid) {
                    node_at_mut(&mut d, loc).children =
                        Some(editor_html_to_inlines(&html));
                    // 链接落段后保持编辑态并复位光标（link×B
                    // 菜单无行根治）：表单获焦已 blur 清
                    // active_edit，写回后段落转 md 预览、无
                    // 可编辑面续打。caret 为源码坐标，涂装
                    // DOM 字面长同口径，rangePoint 钳制落点。
                    active_edit.set(Some(bid.clone()));
                    queue_inline_paints(&d, std::slice::from_ref(&bid));
                    // 斜杠令牌整块撤销（线 BM）：链接提交
                    // 同口径收口令牌生长态。
                    if let Some(strip_html) = parsed
                        .get("stripHtml")
                        .and_then(|h| h.as_str())
                        .filter(|h| !h.is_empty())
                    {
                        let strip_pos = parsed
                            .get("stripPos")
                            .and_then(|p| p.as_u64())
                            .unwrap_or(0) as usize;
                        let mut stripped = doc.read().clone();
                        if let Some(sloc) = find_loc(&stripped, &bid) {
                            node_at_mut(&mut stripped, sloc).children =
                                Some(editor_html_to_inlines(strip_html));
                            hist_collapse_slash_token(
                                hist,
                                hist_idx,
                                hist_clock,
                                &bid,
                                strip_pos,
                                &stripped,
                                layout_json(&layout_sig.read().clone()),
                            );
                        }
                    }
                    doc.set(d.clone());
                    persist.call(d, title.read().clone(), data);
                    if let Some(off) = caret {
                        let mut focus_req = focus_req;
                        focus_req.set(Some((bid.clone(), off)));
                    }
                    diag::log(
                        "EDIT",
                        &format!("slash link {bid} caret={caret:?}"),
                    );
                } else {
                    diag::log_warn(
                        "EDIT",
                        &format!("slash link discarded: block {bid} gone src=editor-slash-fx"),
                    );
                }
            });
        }
    });
}
}

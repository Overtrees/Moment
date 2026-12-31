//! 浮层渲染组（批 14 二轮自 editor.rs 拆出）：Editor 的
//! 页头坞（头像 + 标题胶囊）、卡片浮层菜单、编辑菜单层
//! （含导出面板）、背景色底表、图文全文底表五个 rsx 段
//! 拆为子组件——段内计算与 handler 闭包随段迁入，信号
//! 经 props 原样穿线，渲染输出与求值口径不变。rsx 段保
//! 持拆分前的缩进（逐字搬移，不做重排）。

use super::*;

/// 笔记锁定验证面安全标记（安全面注册表双端
/// 同 id，host.js SAFETY_SURFACES）：锁定验证
/// 呈现整面以 data-safety=本值标记，界面操控
/// tap/scroll/input 命中即拒，不得代点验证面。
/// 验证面 UI 落地时整面套用，不得只标按钮。
#[allow(dead_code)]
pub(crate) const NOTE_LOCK_VERIFY_SAFETY: &str =
    "moment.safety.note-lock-verify";

/// 页头坞：返回/菜单 fab 之间的头像钮 + 标题胶囊行。
#[component]
pub(super) fn TitleDock(
    memo_id: String,
    initial_title: String,
    meta_line: String,
    scrolled: bool,
    avatar_state: Option<String>,
    avatar_url: Signal<Option<String>>,
    data: Signal<BackupFile>,
    title_commit: EventHandler<String>,
    title_session: EventHandler<bool>,
) -> Element {
    // 头像选择：读为 data URL 存入 backup.avatars[memoId]（原版
    // saveAvatarToDB 的备份等价物），整包落库
    let pick_avatar = {
        let memo_id = memo_id.clone();
        move |_| {
            let memo_id = memo_id.clone();
            spawn(async move {
                let mut eval = document::eval(
                    // file 捕获后立即复位 input 值：常驻 input 不复位则
                    // 同一头像文件二次选择不触发 change、静默无反应
                    // （与 #file-media / #file-attach 同口径收口）。
                    "const f = document.getElementById('file-avatar'); const file = f && f.files && f.files[0]; if (f) { f.value = ''; } if (!file) { dioxus.send(''); } else { const r = new FileReader(); r.onload = () => dioxus.send(String(r.result || '')); r.onerror = () => dioxus.send(''); r.readAsDataURL(file); }",
                );
                if let Ok(url) = eval.recv::<String>().await {
                    if !url.is_empty() {
                        avatar_url.set(Some(url.clone()));
                        // 信封笔：只动 avatars（就地写回数据
                        // 信号），落盘走单篇差量的信封面。
                        let envelope = {
                            let mut d = data.write();
                            let mut av = d
                                .avatars
                                .take()
                                .filter(|v| v.is_object())
                                .unwrap_or_else(|| json!({}));
                            if let Some(obj) = av.as_object_mut() {
                                obj.insert(memo_id.clone(), Value::String(url));
                            }
                            d.avatars = Some(av);
                            persist::Envelope::of(&d)
                        };
                        let delta = persist::MemoDelta {
                            upsert: None,
                            delete: None,
                            avatars_changed: true,
                            envelope,
                        };
                        save_memo_delta(&delta).await;
                        diag::log("EDIT", &format!("avatar set memo={memo_id}"));
                    }
                }
            });
        }
    };
    rsx! {
            div {
                class: if scrolled { "editor-title-dock scrolled" } else { "editor-title-dock" },
                // 审计 E-8(b)：头像形态复原为 button（原版
                // editor.js 口径，此前为 label）；点击经 eval
                // 唤起 #file-avatar（与 #file-media 唤起同
                // 路径，input 移出 button 作同级）。Safari
                // 瞬时激活是否成立以 probe_avatar_button
                // 链尾实跑为关单条件——不过则回退 label +
                // aria-label 等价收口并登记。
                button {
                    class: "editor-avatar-button",
                    r#type: "button",
                    aria_label: "{crate::i18n::t(\"editor.avatar_aria\")}",
                    style: if avatar_state.is_some() { "border:none;background:transparent;-webkit-backdrop-filter:none;backdrop-filter:none" } else { "" },
                    onclick: move |_| {
                        spawn(async move {
                            let mut eval = document::eval(
                                "const i = document.getElementById('file-avatar'); if (i) i.click(); dioxus.send(null);",
                            );
                            let _ = eval.recv::<Value>().await;
                        });
                    },
                    if let Some(u) = &avatar_state {
                        img { src: "{u}", style: "width:100%;height:100%;object-fit:cover;border-radius:50%;display:block" }
                    } else {
                        span {
                            class: "dino-avatar-face",
                            dangerous_inner_html: "{crate::icons::dino_avatar_markup(\"var(--chrome-avatar)\")}"
                        }
                    }
                }
                input {
                    id: "file-avatar",
                    r#type: "file",
                    accept: "image/*",
                    class: "hidden-input",
                    onchange: pick_avatar,
                }
                TitleCapsule {
                    key: "{memo_id}",
                    memo_id: memo_id.clone(),
                    initial_title: initial_title.clone(),
                    meta_line: meta_line.clone(),
                    on_commit: title_commit,
                    on_session: title_session,
                }
            }
    }
}

/// 卡片浮层菜单（长按/右键）：定位视图计算 + 菜单面板。
#[component]
pub(super) fn CardMenuLayer(
    card_menu: Signal<Option<crate::blocks::CardMenuState>>,
    card_edit: Signal<Option<String>>,
    sel_block: Signal<Option<String>>,
    doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    persist: PersistHandle,
) -> Element {
    // 卡片浮层菜单视图（卡片交互专项）：定位与斜杠面板同
    // 口径——卡锚优先贴卡下方、放不下翻上方；点锚贴点下
    // 方、同理上翻；横向 12px 视口钳制。面板宽 216
    // （.card-menu-panel）、高 = 项数×50 + 内距 14。
    let card_menu_state = card_menu.read().clone();
    let card_menu_view = card_menu_state.as_ref().map(|cm| {
        let (vw, vh) = web_sys::window()
            .map(|w| {
                (
                    w.inner_width().ok().and_then(|v| v.as_f64()).unwrap_or(0.0),
                    w.inner_height().ok().and_then(|v| v.as_f64()).unwrap_or(0.0),
                )
            })
            .unwrap_or((0.0, 0.0));
        let has_edit = matches!(
            cm.wtype.as_str(),
            "imgTextCard" | "imageTextRow" | "image" | "gallery" | "musicCard"
        );
        let h = if has_edit { 114.0 } else { 64.0 };
        let (base_x, below_y, above_y) = if let Some((px, py)) = cm.anchor_point {
            (px, py + 8.0, py - h - 8.0)
        } else {
            (cm.rect.0, cm.rect.1 + cm.rect.3 + 8.0, cm.rect.1 - h - 8.0)
        };
        let top = if below_y + h > vh - 12.0 { above_y } else { below_y }.max(12.0);
        let left = base_x.max(12.0).min((vw - 216.0 - 12.0).max(12.0));
        (format!("left:{left}px;top:{top}px"), has_edit)
    });
    let cm_bid = card_menu_state
        .as_ref()
        .map(|c| c.bid.clone())
        .unwrap_or_default();
    let cm_wtype = card_menu_state
        .as_ref()
        .map(|c| c.wtype.clone())
        .unwrap_or_default();
    let cm_bids = card_menu_state
        .as_ref()
        .map(|c| c.bids.clone())
        .unwrap_or_default();
    // 删除文本/MD 块时其编辑会话信号须同清（卡族无此面）：
    // MdEdit/ActiveEdit 指向已删块会让后续提交/落焦寻址
    // 空块。上下文缺席（非编辑器挂载）时跳过。
    let md_ctx = try_use_context::<crate::blocks::MdEdit>();
    let act_ctx = try_use_context::<crate::blocks::ActiveEdit>();
    if let Some((cm_style, cm_has_edit)) = card_menu_view.clone() {
        rsx! {
                // 卡片浮层菜单（卡片交互专项）：样式与「更多
                // 菜单」同源（.menu-inner/.menu-item + 玻璃面
                // 令牌），项 = 编辑（有内部可编辑子区域的卡才
                // 有）+ 删除（危险色）。点遮罩关菜单并退出编
                // 辑态（点卡外区域退出的口径）。
                div {
                    class: "card-menu-scrim",
                    onclick: move |_| {
                        card_menu.set(None);
                        let ce = card_edit.read().clone();
                        if let Some(b) = ce {
                            card_edit.set(None);
                            diag::log("EDIT", &format!("card edit exit {b} (scrim)"));
                        }
                    },
                }
                div { class: "card-menu-panel", style: "{cm_style}",
                    div { class: "menu-inner",
                        if cm_has_edit {
                            button {
                                class: "menu-item",
                                onclick: {
                                    let b = cm_bid.clone();
                                    let wt = cm_wtype.clone();
                                    let persist_m = persist.clone();
                                    move |_| {
                                        card_menu.set(None);
                                        if wt == "musicCard" {
                                            // 音乐卡「编辑」= 设链接即时
                                            // 动作（无内部子区域可门禁，
                                            // 不设持续编辑态）：原悬浮钮
                                            // 的 prompt 流程原样移入。
                                            let bid2 = b.clone();
                                            let persist2 = persist_m.clone();
                                            spawn(async move {
                                                let mut eval = document::eval(&format!(
                                                    "dioxus.send(window.prompt({}, '') || '');",
                                                    serde_json::to_string(&crate::i18n::t("music.url_prompt")).unwrap_or_default()
                                                ));
                                                if let Ok(raw) = eval.recv::<String>().await {
                                                    // 编辑链接保存走
                                                    // extract_card_url
                                                    // 单点提取
                                                    // （fix_qq_card_url_
                                                    // extract，iOS 同
                                                    // 口径）：粘分享
                                                    // 文案只留链接；
                                                    // 提取不到不写坏
                                                    // url、保持原值
                                                    // 不保存（与
                                                    // op_music_input
                                                    // 口径一致）。
                                                    let extracted = extract_card_url(&raw);
                                                    if extracted.is_none() && !raw.trim().is_empty() {
                                                        diag::log("EDIT", &format!("music url set rejected {bid2} no-url src=editor-card-edit"));
                                                    }
                                                    if let Some(url) = extracted {
                                                        let mut d = doc.read().clone();
                                                        if let Some(loc) = find_loc(&d, &bid2) {
                                                            let n = node_at_mut(&mut d, loc);
                                                            n.url = Some(url.clone());
                                                            n.meta = Some(serde_json::Value::Null);
                                                            n.status = Some("loading".to_string());
                                                            doc.set(d.clone());
                                                            persist2.call(d, title.read().clone(), data);
                                                            diag::log("EDIT", &format!("music url set {bid2}"));
                                                            spawn_resolve_card(doc, bid2.clone(), url, title, data, persist2.clone(), None, None);
                                                        }
                                                    }
                                                }
                                            });
                                        } else {
                                            card_edit.set(Some(b.clone()));
                                            diag::trace("EDIT", &format!("card edit enter {b} ({wt})"));
                                        }
                                    }
                                },
                                span { class: "menu-icon", crate::icons::Icon { name: "edit".to_string(), size: 20, stroke_width: "2.5".to_string(), stroke: "var(--icon-create)".to_string() } }
                                span { class: "menu-copy",
                                    span { class: "menu-title", "{crate::i18n::t(\"cardmenu.edit\")}" }
                                }
                            }
                        }
                        button {
                            class: "menu-item danger",
                            onclick: {
                                let b = cm_bid.clone();
                                let bids = cm_bids.clone();
                                let persist_d = persist.clone();
                                move |_| {
                                    // 整块删除覆盖集（合并列表组
                                    // 多块、余单块）：顶层块按 id
                                    // 集一次摘除、落盘一次，历史
                                    // 由消息循环压栈可撤销。
                                    let mut d = doc.read().clone();
                                    let before = d.len();
                                    d.retain(|n| {
                                        n.id.as_deref()
                                            .is_none_or(|id| !bids.iter().any(|x| x == id))
                                    });
                                    if d.len() != before {
                                        let removed = before - d.len();
                                        doc.set(d.clone());
                                        persist_d.call(d, title.read().clone(), data);
                                        diag::log(
                                            "EDIT",
                                            &format!("card menu delete {b} n={removed}"),
                                        );
                                        // 删除触感（任务34 参数表
                                        // warning 分档）：vibrate
                                        // 双拍渐进增强，无能力静默
                                        // （iOS Safari 不假装）。
                                        spawn(async move {
                                            let mut eval = document::eval(
                                                "dioxus.send(typeof navigator.vibrate === 'function' ? (navigator.vibrate([30, 40, 30]), 1) : 0);",
                                            );
                                            let _ = eval.recv::<i64>().await;
                                        });
                                    }
                                    card_menu.set(None);
                                    let in_set = |v: &Option<String>| {
                                        v.as_deref()
                                            .is_some_and(|id| bids.iter().any(|x| x == id))
                                    };
                                    if in_set(&sel_block.read().clone()) {
                                        sel_block.set(None);
                                    }
                                    if in_set(&card_edit.read().clone()) {
                                        card_edit.set(None);
                                    }
                                    if let Some(mut ctx) = md_ctx {
                                        if in_set(&ctx.0.read().clone()) {
                                            ctx.0.set(None);
                                        }
                                    }
                                    if let Some(mut ctx) = act_ctx {
                                        if in_set(&ctx.0.read().clone()) {
                                            ctx.0.set(None);
                                        }
                                    }
                                }
                            },
                            span { class: "menu-icon", crate::icons::Icon { name: "del".to_string(), size: 20, stroke_width: "2.5".to_string(), stroke: "var(--panel-icon-danger)".to_string() } }
                            span { class: "menu-copy",
                                span { class: "menu-title", "{crate::i18n::t(\"editor.delete_block\")}" }
                            }
                        }
                    }
                }
        }
    } else {
        rsx! {}
    }
}

/// 内容卡分享失败后的剪贴板回落（激活可能已失效，
/// 失败如实提示不假成功）。
async fn copy_card_fallback(text: &str, ed_status: crate::settings::Toast) {
    let promise = web_sys::window()
        .map(|w| w.navigator())
        .and_then(|n| crate::share::begin_copy_text(&n, text));
    match promise {
        Some(p) => match crate::share::copy_outcome(p).await {
            Ok(()) => {
                diag::log("EDIT", "export card copied src=export");
                ed_status.show("success", crate::i18n::t("export.card_copied"));
            }
            Err(name) => {
                diag::log(
                    "EDIT",
                    &format!("export card copy failed {name} src=export"),
                );
                crate::failtoast::notice_warn(
                    &crate::i18n::t("export.card_copy_failed"),
                    None,
                );
            }
        },
        None => {
            diag::log("EDIT", "export card no copy api src=export");
            crate::failtoast::notice_warn(
                &crate::i18n::t("export.card_copy_failed"),
                None,
            );
        }
    }
}

/// 编辑菜单层：遮罩 + 导出面板 / 菜单面板（二选一）。
#[component]
#[allow(clippy::too_many_arguments)]
pub(super) fn MenuLayer(
    memo_id: String,
    memo_updated: moment_core::model::Timestamp,
    doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    manifest: Signal<String>,
    persist: PersistHandle,
    menu_open: Signal<bool>,
    menu_closing: Signal<bool>,
    menu_gen: Signal<u32>,
    show_export: Signal<bool>,
    export_closing: Signal<bool>,
    export_gen: Signal<u32>,
    export_anim: Signal<u8>,
    export_to_menu: Signal<bool>,
    bg_open: Signal<bool>,
    twopane: Signal<bool>,
    hist: Signal<Vec<HistSnap>>,
    hist_idx: Signal<usize>,
    hist_clock: Signal<(f64, bool)>,
    epoch: Signal<u32>,
    avatar_url: Signal<Option<String>>,
    bg: Signal<Option<String>>,
    focus_req: Signal<Option<(String, usize)>>,
    focus_hint: Signal<Option<(String, usize)>>,
    ed_msg: Signal<String>,
    ed_seq: Signal<u64>,
    ed_kind: Signal<&'static str>,
    layout_sig: Signal<Option<moment_core::MemoLayout>>,
    find_open: Signal<bool>,
    locked: Signal<bool>,
) -> Element {
    let ed_status = crate::settings::Toast {
        msg: ed_msg,
        seq: ed_seq,
        kind: ed_kind,
        tag: "EDIT",
    };
    let menu_state = *menu_open.read();
    let menu_closing_state = *menu_closing.read();
    let export_open = *show_export.read();
    let export_is_closing = *export_closing.read();
    // 单文件 MD 体积引导（线 AO）：面板打开时经
    // core 估算单源判定，MD 行明细文案据此引导
    // 资产包；判定记 Diag 决策行。
    let mut md_recommend = use_signal(|| false);
    let mut export_sub = use_signal(|| 0u8);
    let mut img_opts = use_signal(|| {
        crate::editor::export::load_export_image_options()
    });
    let mut md_form_bundle = use_signal(|| false);
    let mut md_form_user = use_signal(|| false);
    let mut set_img_opts = move |opts: moment_core::ExportImageOptions| {
        crate::editor::export::store_export_image_options(opts);
        img_opts.set(opts);
    };

    {
        let doc_sig = doc;
        use_effect(move || {
            if *show_export.read() {
                export_sub.set(0);
                let d = doc_sig.read().clone();
                spawn(async move {
                    let (bytes, recommend) =
                        crate::editor::export::md_single_file_recommend(&d).await;
                    crate::diag::log(
                        "EDIT",
                        &format!(
                            "export md estimate bytes={bytes} recommend={} src=export",
                            if recommend { "bundle" } else { "single" }
                        ),
                    );
                    md_recommend.set(recommend);
                });
            }
        });
    }
    let md_detail_text = crate::i18n::t("export.md_detail");
    // 导出子面板（线 AS）：MD/HTML 入口合并——
    // 点格式进子面板选形态/压缩/格式再导出；
    // 选项持久化同源（load/store 单点），超阈
    // 值时形态默认资产包（用户改选记 src=user）。
    // 全关关闭中（遮挡续修）：命中即刻释放——遮罩在卸载
    // 计时落定前不再拦截点按，计时停摆也锁不住页面；回
    // 菜单的关闭不释放（菜单仍在场，遮罩归菜单所有）。
    let export_releasing = export_is_closing
        && *export_anim.read() == EXPORT_ANIM_CLOSING
        && !*export_to_menu.read();
    let can_undo = *hist_idx.read() > 0;
    let can_redo = *hist_idx.read() + 1 < hist.read().len();
    let twopane_state = *twopane.read();
    // 撤销/重做：与键盘路径共用 step_undo/step_redo（先全量同步
    // 当前 DOM 并压栈，再回退快照整体重挂载，并恢复焦点到最近
    // 编辑块——编辑态审计 D2/D4）。菜单从鼠标打开、桥不在场，
    // 同步串靠一次 eval 向桥索取。
    let do_undo = {
        let persist = persist.clone();
        let memo_id = memo_id.clone();
        move |_| {
            animate_menu_close(menu_open, menu_closing, menu_gen, MenuAfter::None, show_export, export_closing, export_gen, export_anim, bg_open);
            let persist = persist.clone();
            let memo_id = memo_id.clone();
            spawn(async move {
                let mut eval = document::eval(
                    "dioxus.send(window.__mnSyncAll ? JSON.stringify(window.__mnSyncAll()) : '{}');",
                );
                let sync = eval.recv::<String>().await.ok();
                step_undo(
                    &mut doc, &mut hist, &mut hist_idx, &mut hist_clock, &mut epoch, &mut focus_req,
                    &persist, data, &title, &memo_id, sync.as_deref(), focus_hint.read().clone(), layout_sig,
                );
            });
        }
    };

    let do_redo = {
        let persist = persist.clone();
        let memo_id = memo_id.clone();
        move |_| {
            animate_menu_close(menu_open, menu_closing, menu_gen, MenuAfter::None, show_export, export_closing, export_gen, export_anim, bg_open);
            let persist = persist.clone();
            let memo_id = memo_id.clone();
            spawn(async move {
                let mut eval = document::eval(
                    "dioxus.send(window.__mnSyncAll ? JSON.stringify(window.__mnSyncAll()) : '{}');",
                );
                let sync = eval.recv::<String>().await.ok();
                step_redo(
                    &mut doc, &mut hist, &mut hist_idx, &mut hist_clock, &mut epoch, &mut focus_req,
                    &persist, data, &title, &memo_id, sync.as_deref(), focus_hint.read().clone(), layout_sig,
                );
            });
        }
    };

    // 导出笔记：语义 Markdown 下载（原版 export 的 MD 路径；
    // 附件先解析为 data: URL 再生成，原版 files 表口径）
    let export_md = {
        let memo_id = memo_id.clone();
        move |_| {
            // 原版 handleExportFormat：先关面板（动画）再导出
            animate_export_close(show_export, export_closing, menu_open, export_gen, export_anim, export_to_menu, false);
            let t = title.read().clone();
            let d = doc.read().clone();
            let manifest_raw = manifest.read().clone();
            let ed_status2 = ed_status;
            let memo_id = memo_id.clone();
            // 原版 noteTitle 口径：空标题以「无标题」参与内容与文件名
            let eff_title = if t.trim().is_empty() {
                crate::i18n::t("editor.untitled")
            } else {
                t.trim().to_string()
            };
            let image_opts = *img_opts.read();
            let form_src = if *md_form_user.read() { "user" } else { "default" };
            // 可视化进度（线 BP）：进行中条先行（附
            // 件解析为异步长段），完成态 success 顶替。
            ed_status2.show_progress(crate::i18n::t("export.exporting"));
            spawn(async move {
                // 进行中条先落帧再进生成（线 BP）。
                crate::settings::yield_frame().await;
                let files = collect_export_files(&d, &manifest_raw).await;
                let md = memo_to_markdown(&eff_title, &d, &files, &manifest_raw, image_opts);
                diag::log("EDIT", &format!("export md form=single src={form_src} tier={} format={} src=export", image_opts.tier.as_str(), image_opts.format.as_str()));
                download_text(
                    &moment_core::export_filename(&eff_title, "md", &crate::i18n::t("export.filename_fallback")),
                    &md,
                    "text/markdown;charset=utf-8",
                );
                // 成功 toast 保留（用户 2026-11-24 裁定：
                // 增强型调优，iOS 下载反馈近乎不可见）
                ed_status2.show("success", crate::i18n::t("export.done"));
                diag::log("EDIT", &format!("export md memo={memo_id} {}B", md.len()));
            });
        }
    };
    // 导出 MD 资产包（线 AM）：正文相对引用 +
    // assets/ 图片原件整包 zip 下载（GitHub 等
    // 相对引用渲染器显图；单文件面保留并列）。
    let export_md_bundle = {
        let memo_id = memo_id.clone();
        move |_| {
            animate_export_close(show_export, export_closing, menu_open, export_gen, export_anim, export_to_menu, false);
            let t = title.read().clone();
            let d = doc.read().clone();
            let manifest_raw = manifest.read().clone();
            let ed_status2 = ed_status;
            let memo_id = memo_id.clone();
            let eff_title = if t.trim().is_empty() {
                crate::i18n::t("editor.untitled")
            } else {
                t.trim().to_string()
            };
            let image_opts = *img_opts.read();
            let form_src = if *md_form_user.read() { "user" } else { "default" };
            ed_status2.show_progress(crate::i18n::t("export.exporting"));
            spawn(async move {
                // 进行中条先落帧再进生成（线 BP）。
                crate::settings::yield_frame().await;
                let files = collect_export_files(&d, &manifest_raw).await;
                let bundle = memo_to_markdown_asset_bundle(&eff_title, &d, &files, &manifest_raw, "assets/", image_opts);
                diag::log("EDIT", &format!("export md form=bundle src={form_src} tier={} format={} src=export", image_opts.tier.as_str(), image_opts.format.as_str()));
                let md_name = moment_core::export_filename(&eff_title, "md", &crate::i18n::t("export.filename_fallback"));
                match md_bundle_zip(&md_name, &bundle) {
                    Some(zip) => {
                        download_bytes(
                            &moment_core::export_filename(&eff_title, "zip", &crate::i18n::t("export.filename_fallback")),
                            &zip,
                            "application/zip",
                        );
                        ed_status2.show("success", crate::i18n::t("export.done"));
                        diag::log("EDIT", &format!("export md bundle memo={memo_id} assets={} {}B src=md-bundle", bundle.assets.len(), zip.len()));
                    }
                    None => {
                        ed_status2.dismiss();
                        crate::failtoast::notice_warn(&crate::i18n::t("export.bundle_failed"), None);
                        diag::log("EDIT", &format!("export md bundle failed memo={memo_id} reason=zip src=md-bundle"));
                    }
                }
            });
        }
    };
    // 双栏开关（原版 toggleIndependentColumns 口径）：layout
    // 写原版形状 {version:1, mode, left, right}（归一化后
    // left/right 即分界点前后），并记 localStorage 默认值
    // 供无 layout 的备忘下次打开沿用。
    let toggle_twopane = {
        let memo_id = memo_id.clone();
        let mut layout_sig = layout_sig;
        move |_| {
            let next = !*twopane.read();
            twopane.set(next);
            if let Some(st) = web_sys::window()
                .and_then(|w| w.local_storage().ok().flatten())
            {
                let _ = st.set_item(
                    "sj_editor_independent_scroll",
                    if next { "1" } else { "0" },
                );
            }
            // 分界按实例 layout 现值算（与总数据同值，写点
            // 全镜像），不回查总表副本。
            let cur_layout = layout_sig.read().clone();
            let mut memo = persist::memo_clone(&data.read(), &memo_id);
            if let Some(m) = memo.as_mut() {
                let d = doc.read().clone();
                let b = column_boundary(&d, cur_layout.as_ref());
                let ids: Vec<String> = d
                    .iter()
                    .map(|n| n.id.as_ref().map(|i| i.to_string()).unwrap_or_default())
                    .collect();
                let (left, right) = ids.split_at(b.min(ids.len()));
                let new_layout = moment_core::MemoLayout {
                    version: Some(1),
                    mode: Some(if next { "independent" } else { "flow" }.to_string()),
                    left: Some(left.to_vec()),
                    right: Some(right.to_vec()),
                };
                m.layout = Some(new_layout.clone());
                layout_sig.set(Some(new_layout));
            }
            if let Some(m) = &memo {
                apply_memo_to_data(data, m);
            }
            diag::trace("EDIT", &format!("twopane -> {next}"));
            let envelope = persist::Envelope::of(&data.read());
            spawn(async move {
                if let Some(m) = memo {
                    let delta = persist::MemoDelta {
                        upsert: Some(m),
                        delete: None,
                        avatars_changed: false,
                        envelope,
                    };
                    save_memo_delta(&delta).await;
                }
            });
        }
    };
    // 导出 HTML / PDF（原版导出面板的另两条路径）
    let export_html = {
        let memo_id = memo_id.clone();
        let memo_upd_ts = memo_updated.clone();
        move |_| {
            animate_export_close(show_export, export_closing, menu_open, export_gen, export_anim, export_to_menu, false);
            let t = title.read().clone();
            let d = doc.read().clone();
            // 副标题时间口径与原版导出一致：相对标签 timeAgo
            //（与应用内 meta_line 同函数），不是时钟标签
            let subtitle = format!(
                "{} · {}",
                crate::list::time_ago(&memo_upd_ts),
                crate::i18n::tf("editor.words", &[("n", &export_char_count(&d).to_string())])
            );
            let av = avatar_url.read().clone();
            let bgc = bg.read().clone();
            let page_bg = effective_bg(&bgc);
            let manifest_raw = manifest.read().clone();
            let ed_status2 = ed_status;
            let memo_id = memo_id.clone();
            let layout_anchor = layout_sig.read().clone();
            let image_opts = *img_opts.read();
            diag::log("EDIT", &format!("export html form=html tier={} format={} src=export", image_opts.tier.as_str(), image_opts.format.as_str()));
            ed_status2.show_progress(crate::i18n::t("export.exporting"));
            spawn(async move {
                // 进行中条先落帧再进生成（线 BP）。
                crate::settings::yield_frame().await;
                let assets = collect_export_assets(&subtitle, &t).await;
                // 快照缺失才需要附件表走模型渲染 fallback
                let files = if assets.snapshot_html.is_none() {
                    collect_export_files(&d, &manifest_raw).await
                } else {
                    std::collections::HashMap::new()
                };
                let html = doc_to_html(
                    &t,
                    &d,
                    &subtitle,
                    av.as_deref(),
                    &page_bg,
                    &assets,
                    &files,
                    &manifest_att_names(&manifest_raw),
                    layout_anchor.as_ref(),
                    image_opts,
                );
                let untitled = crate::i18n::t("editor.untitled");
                let eff_title = if t.trim().is_empty() {
                    untitled.as_str()
                } else {
                    t.trim()
                };
                download_text(
                    &moment_core::export_filename(eff_title, "html", &crate::i18n::t("export.filename_fallback")),
                    &html,
                    "text/html;charset=utf-8",
                );
                // 成功 toast 保留（用户 2026-11-24 裁定，
                // 同 export_md；HTML 用专属键 done_html，
                // 勿与 MD 的 done 混用）
                ed_status2.show("success", crate::i18n::t("export.done_html"));
                diag::log("EDIT", &format!("export html memo={memo_id} {}B", html.len()));
            });
        }
    };
    let export_pdf = {
        let memo_id = memo_id.clone();
        let memo_upd_ts = memo_updated.clone();
        move |_| {
            animate_export_close(show_export, export_closing, menu_open, export_gen, export_anim, export_to_menu, false);
            let t = title.read().clone();
            let d = doc.read().clone();
            // 副标题时间口径同 export_html：原版 timeAgo 相对标签
            let subtitle = format!(
                "{} · {}",
                crate::list::time_ago(&memo_upd_ts),
                crate::i18n::tf("editor.words", &[("n", &export_char_count(&d).to_string())])
            );
            let av = avatar_url.read().clone();
            let bgc = bg.read().clone();
            let page_bg = effective_bg(&bgc);
            let manifest_raw = manifest.read().clone();
            diag::log("EDIT", &format!("export pdf memo={memo_id}"));
            // 原版 handleExportFormat 口径：window.open 必须在点击
            // 处理函数的同步执行段内调用。WebKit 的用户激活在任何
            // 异步跳跃（spawn/await）之后即失效——旧实现把开窗 eval
            // 放在 spawn 的 future 里、等 collect 之前才执行，真机
            // （iPhone 内置浏览器）实测被弹窗拦截直接失败（Diag 只
            // 有 memo= 与 blocked 两行、无 doc 行）。dioxus-web
            // 0.7.10 的 document::eval 在创建瞬间同步执行 JS
            // （WebEvaluator::create 直接 call1，JS 无 await 时
            // 同步跑完），故开窗 eval 在此同步创建、句柄存
            // window.__mnPrintWin；recv 留到 spawn 内等待（Channel
            // 内部有 pending 缓冲，send 先于 recv 不丢消息）。
            let mut open_eval = document::eval(
                "const w = window.open('', '_blank'); window.__mnPrintWin = w || null; window.__mnPrintOpenOk = w ? 1 : 0; dioxus.send(w ? 1 : 0);",
            );
            let layout_anchor = layout_sig.read().clone();
            let ed_status2 = ed_status;
            ed_status2.show_progress(crate::i18n::t("export.exporting"));
            spawn(async move {
                // 进行中条先落帧再进生成（线 BP）。
                crate::settings::yield_frame().await;
                let mut opened = open_eval.recv::<i64>().await.unwrap_or(-1);
                if opened < 0 {
                    // 通道异常时以同步 eval 留下的窗口标志为准，
                    // 不把通道故障误报成弹窗拦截
                    let mut flag_eval = document::eval(
                        "dioxus.send(window.__mnPrintOpenOk ? 1 : 0);",
                    );
                    opened = flag_eval.recv::<i64>().await.unwrap_or(0);
                }
                if opened == 0 {
                    ed_status2.dismiss();
                    crate::failtoast::notice_warn(&crate::i18n::t("export.pdf_blocked"), None);
                    diag::log("EDIT", "export pdf blocked by popup blocker src=editor-layers");
                    return;
                }
                diag::log("EDIT", "export pdf window opened");
                let assets = collect_export_assets(&subtitle, &t).await;
                // 收集失败（快照 eval 无回传时 css/快照/chrome 全
                // 空）：关掉已开的空白窗并提示，不留空白页签、
                // 不写残缺文档
                if assets.css.is_empty()
                    && assets.snapshot_html.is_none()
                    && assets.chrome_html.is_none()
                {
                    let mut close_eval = document::eval(
                        "const w = window.__mnPrintWin; if (w && !w.closed) w.close(); window.__mnPrintWin = null; dioxus.send(null);",
                    );
                    let _ = close_eval.recv::<Value>().await;
                    ed_status2.dismiss();
                    crate::failtoast::notice_warn(&crate::i18n::t("export.pdf_failed"), None);
                    diag::log("EDIT", "export pdf collect failed, window closed src=editor-layers");
                    return;
                }
                let files = if assets.snapshot_html.is_none() {
                    collect_export_files(&d, &manifest_raw).await
                } else {
                    std::collections::HashMap::new()
                };
                // PDF 恒原图保真（线 AS）：打印链传关。
                let html = doc_to_html(
                    &t,
                    &d,
                    &subtitle,
                    av.as_deref(),
                    &page_bg,
                    &assets,
                    &files,
                    &manifest_att_names(&manifest_raw),
                    layout_anchor.as_ref(),
                    moment_core::ExportImageOptions::default(),
                );
                diag::log("EDIT", &format!("export pdf doc {}B", html.len()));
                // 原版 printAfterImages 口径：document.open 后
                // 写入，等全部图片就绪（单图 2.5s 上限）再隔
                // 120ms 聚焦并打印，不用固定延时赌图片加载。
                // 回传 wrote：收集期间用户把空白页签关掉时写入
                // 目标已消失，要提示而不是静默无声。
                let js = super::export::print_onepage_js(&serde_json::to_string(&html).unwrap_or_default());
                let mut eval = document::eval(&js);
                let wrote = eval.recv::<i64>().await.unwrap_or(0);
                if wrote == 0 {
                    ed_status2.dismiss();
                    crate::failtoast::notice_warn(&crate::i18n::t("export.pdf_failed"), None);
                    diag::log("EDIT", "export pdf window gone before write src=editor-layers");
                } else {
                    // 打印窗已写入 = 完成反馈本体，进行
                    // 中条收起（不冒充已保存 PDF）。
                    ed_status2.dismiss();
                    diag::log("EDIT", "export pdf ok src=editor-layers");
                }
            });
        }
    };

    // 内容卡分享（导出面内容卡行）：标题 + 140 字摘要
    // + 来源纯文本经 navigator.share；canShare 不过
    // （或 API 缺失）回落复制剪贴板 + 提示。发起必须
    // 在点击调用栈内同步完成保用户激活，故先 begin
    // 再关面板、结局 spawn 收口。Diag 只记字数与结局，
    // 不记标题/正文。
    let export_card = move |_| {
        let t = title.read().clone();
        let eff_title = if t.trim().is_empty() {
            crate::i18n::t("editor.untitled")
        } else {
            t.trim().to_string()
        };
        let summary = crate::share::content_card_summary(&doc.read());
        let text = crate::share::content_card_text(
            &eff_title,
            &summary,
            &crate::i18n::t("export.card_source"),
        );
        let nav = web_sys::window().map(|w| w.navigator());
        let share_promise = nav
            .as_ref()
            .and_then(|n| crate::share::begin_share_text(n, &eff_title, &text));
        let copy_promise = if share_promise.is_none() {
            nav.as_ref()
                .and_then(|n| crate::share::begin_copy_text(n, &text))
        } else {
            None
        };
        diag::log(
            "EDIT",
            &format!(
                "export card begin route={} summary_chars={} src=export",
                if share_promise.is_some() {
                    "share"
                } else if copy_promise.is_some() {
                    "copy"
                } else {
                    "none"
                },
                summary.chars().count()
            ),
        );
        animate_export_close(show_export, export_closing, menu_open, export_gen, export_anim, export_to_menu, false);
        let ed_status2 = ed_status;
        spawn(async move {
            if let Some(promise) = share_promise {
                match crate::share::share_outcome(promise).await {
                    crate::share::ShareOutcome::Shared => {
                        diag::log("EDIT", "export card shared src=export");
                    }
                    crate::share::ShareOutcome::Cancelled => {
                        diag::log("EDIT", "export card share cancelled src=export");
                    }
                    crate::share::ShareOutcome::Failed(name) => {
                        diag::log(
                            "EDIT",
                            &format!("export card share failed {name} fallback=copy src=export"),
                        );
                        copy_card_fallback(&text, ed_status2).await;
                    }
                }
            } else if let Some(promise) = copy_promise {
                match crate::share::copy_outcome(promise).await {
                    Ok(()) => {
                        diag::log("EDIT", "export card copied src=export");
                        ed_status2.show("success", crate::i18n::t("export.card_copied"));
                    }
                    Err(name) => {
                        diag::log(
                            "EDIT",
                            &format!("export card copy failed {name} src=export"),
                        );
                        crate::failtoast::notice_warn(
                            &crate::i18n::t("export.card_copy_failed"),
                            None,
                        );
                    }
                }
            } else {
                diag::log("EDIT", "export card no share/copy api src=export");
                crate::failtoast::notice_warn(
                    &crate::i18n::t("export.card_copy_failed"),
                    None,
                );
            }
        });
    };

    // 笔记锁定验证门（feat_note_lock）：1=锁定/移除锁定、
    // 2=导出/分享。锁定先验证、移除锁定先验证、锁定篇
    // 导出分享先验证（免二次认会话30s/票据60s）；
    // 验证取消零副作用、菜单保持原样。
    let mut auth_purpose = use_signal(|| Option::<u8>::None);
    let locked_state = *locked.read();
    // noteMenu 位插件命令（PHASE3 §3）：声明
    // ∩授权∩启用，锁定未解锁恒空；可见集
    // 单点 plugin_host::command_rows。
    let plugin_menu_rows = crate::plugin_host::command_rows(
        "noteMenu", "",
        locked_state
            && !crate::note_lock::session_unlocked(
                &memo_id));
    let apply_lock_toggle = {
        let memo_id = memo_id.clone();
        move || {
            let next = !*locked.read();
            let mut memo = persist::memo_clone(&data.read(), &memo_id);
            if let Some(m) = memo.as_mut() {
                m.locked = if next { Some(true) } else { None };
            }
            if let Some(m) = &memo {
                apply_memo_to_data(data, m);
            }
            let mut locked_sig = locked;
            locked_sig.set(next);
            // 会话集同笔写（Editor 门订阅面）：锁定后本
            // 会话续看、离开/切后台重锁；移除锁定清会话
            // 条目。次序在数据写后，门派生 peek 见新值。
            if next {
                crate::note_lock::session_unlock(&memo_id);
            } else {
                crate::note_lock::session_relock(&memo_id, "remove-lock");
            }
            diag::log(
                "EDIT",
                &format!(
                    "note lock {} memo={memo_id} src=note-lock",
                    if next { "locked" } else { "removed" }
                ),
            );
            ed_status.show(
                "success",
                crate::i18n::t(if next { "lock.done_locked" } else { "lock.done_removed" }),
            );
            let envelope = persist::Envelope::of(&data.read());
            spawn(async move {
                if let Some(m) = memo {
                    let delta = persist::MemoDelta {
                        upsert: Some(m),
                        delete: None,
                        avatars_changed: false,
                        envelope,
                    };
                    save_memo_delta(&delta).await;
                }
            });
        }
    };

    // 打开导出面板（原版 openExportPanel 时序）：先让菜
    // 单播满 220ms 出场，完成后才由 begin_export_open 挂
    // 面板并弹簧入场（面板侧开场见 export.rs）。锁定篇
    // 先过验证门，验证通过才走同一开面板路（内容卡
    // 分享在面板内、同门覆盖）。
    let proceed_export = move || {
        animate_menu_close(
            menu_open,
            menu_closing,
            menu_gen,
            MenuAfter::Export,
            show_export,
            export_closing,
            export_gen,
            export_anim,
            bg_open,
        );
    };
    let export_memo_id = memo_id.clone();
    let open_export = move |_| {
        // 导出免二次（与 iOS 同档）：会话解锁 ≤30s
        // 或 60s 票据覆盖即直通，否则先过验证门。
        let skip = *locked.read()
            && crate::note_lock::export_skip(
                &std::collections::HashSet::from([export_memo_id.clone()]),
            );
        if *locked.read() && !skip {
            diag::log("EDIT", "export auth gate src=note-lock");
            auth_purpose.set(Some(2));
        } else {
            proceed_export();
        }
    };
    if menu_state {
        rsx! {
                div {
                    class: "menu-scrim",
                    style: if export_releasing { "pointer-events:none" } else { "" },
                    onclick: move |_| {
                        if *show_export.read() {
                            animate_export_close(show_export, export_closing, menu_open, export_gen, export_anim, export_to_menu, false);
                        } else {
                            animate_menu_close(menu_open, menu_closing, menu_gen, MenuAfter::None, show_export, export_closing, export_gen, export_anim, bg_open);
                        }
                    },
                }
                if export_open {
                    // 导出面板（原版 editor.js 内联样式口径）：dialog
                    // 语义、内层 padding 7 纵列（头部固定/选项滚动/
                    // 尾注固定）、每项带 RowChevron 小圆、PDF 尾注、进出场走
                    // closing 态 + CSS transition（度量覆盖在
                    // panels.css 的导出面板修正段）
                    div { class: "editor-export-panel",
                        role: "dialog",
                        aria_modal: "true",
                        aria_label: "{crate::i18n::t(\"export.title\")}",
                        // pointer-events 两态都显式给值：Dioxus 的
                        // style 补丁不摘除消失的属性，只给 none 不
                        // 给 auto 会让关闭态的值残留到打开态、面板
                        // 整体点不动（出场链探针实证）。
                        style: if export_is_closing { "opacity:0;transform:translateY(-10px) scale(0.94);transition:opacity 180ms ease,transform 220ms cubic-bezier(0.34,1.56,0.64,1);will-change:opacity,transform;pointer-events:none" } else { "opacity:1;transform:translateY(0) scale(1);transition:opacity 180ms ease,transform 220ms cubic-bezier(0.34,1.56,0.64,1);will-change:opacity,transform;pointer-events:auto" },
                        div { class: "export-inner", "data-safety": "moment.safety.share",
                            div { class: "export-head",
                                button {
                                    class: "export-back",
                                    aria_label: "{crate::i18n::t(\"export.back_aria\")}",
                                    onclick: move |_| {
                                        if *export_sub.read() > 0 {
                                            export_sub.set(0);
                                        } else {
                                            animate_export_close(show_export, export_closing, menu_open, export_gen, export_anim, export_to_menu, true);
                                        }
                                    },
                                    dangerous_inner_html: "{crate::icons::back_markup()}",
                                }
                                div { class: "export-title", "{crate::i18n::t(\"export.title\")}" }
                            }
                            if *export_sub.read() == 0 {
                            div { class: "export-choices",
                                button { class: "editor-export-choice",
                                    onclick: move |_| {
                                        md_form_bundle.set(*md_recommend.read());
                                        md_form_user.set(false);
                                        export_sub.set(1);
                                    },
                                    "data-export-format": "markdown",
                                    aria_label: "{crate::i18n::tf(\"export.as\", &[(\"label\", &crate::i18n::t(\"export.md\"))])}",
                                    span { class: "export-glyph cat-diag", dangerous_inner_html: "{crate::icons::svg_markup(\"export-markdown\", 22, \"2\", \"currentColor\")}" }
                                    span { class: "export-copy",
                                        span { class: "export-label", "{crate::i18n::t(\"export.md\")}" }
                                        span { class: "export-detail", "{md_detail_text}" }
                                    }
                                    crate::icons::RowChevron {}
                                }
                                button { class: "editor-export-choice",
                                    onclick: move |_| export_sub.set(2),
                                    "data-export-format": "html",
                                    aria_label: "{crate::i18n::tf(\"export.as\", &[(\"label\", &crate::i18n::t(\"export.html\"))])}",
                                    span { class: "export-glyph cat-connector", dangerous_inner_html: "{crate::icons::svg_markup(\"export-html\", 22, \"2\", \"currentColor\")}" }
                                    span { class: "export-copy",
                                        span { class: "export-label", "{crate::i18n::t(\"export.html\")}" }
                                        span { class: "export-detail", "{crate::i18n::t(\"export.html_detail\")}" }
                                    }
                                    crate::icons::RowChevron {}
                                }
                                button { class: "editor-export-choice", onclick: export_pdf,
                                    "data-export-format": "pdf",
                                    aria_label: "{crate::i18n::tf(\"export.as\", &[(\"label\", &crate::i18n::t(\"export.pdf\"))])}",
                                    span { class: "export-glyph cat-create", dangerous_inner_html: "{crate::icons::svg_markup(\"export-pdf\", 22, \"2\", \"currentColor\")}" }
                                    span { class: "export-copy",
                                        span { class: "export-label", "{crate::i18n::t(\"export.pdf\")}" }
                                        span { class: "export-detail", "{crate::i18n::t(\"export.pdf_detail\")}" }
                                    }
                                }
                                button { class: "editor-export-choice", onclick: export_card,
                                    "data-export-format": "card",
                                    aria_label: "{crate::i18n::tf(\"export.as\", &[(\"label\", &crate::i18n::t(\"export.card\"))])}",
                                    span { class: "export-glyph cat-safe", dangerous_inner_html: "{crate::icons::svg_markup(\"export-card\", 22, \"2\", \"currentColor\")}" }
                                    span { class: "export-copy",
                                        span { class: "export-label", "{crate::i18n::t(\"export.card\")}" }
                                        span { class: "export-detail", "{crate::i18n::t(\"export.card_detail\")}" }
                                    }
                                }
                            }
                            } else {
                            div { class: "export-choices",
                                if *export_sub.read() == 1 && *md_recommend.read() {
                                    span { class: "export-opt-guide", "{crate::i18n::t(\"export.large_guide\")}" }
                                }
                                if *export_sub.read() == 1 {
                                div { class: "export-opt-group",
                                    span { class: "export-opt-title", "{crate::i18n::t(\"export.md\")}" }
                                    div { class: "seg-row export-seg-wrap",
                                        button {
                                            class: if !*md_form_bundle.read() { "seg-btn sel" } else { "seg-btn" },
                                            onclick: move |_| { md_form_bundle.set(false); md_form_user.set(true); },
                                            "{crate::i18n::t(\"export.form_single\")}"
                                        }
                                        button {
                                            class: if *md_form_bundle.read() { "seg-btn sel" } else { "seg-btn" },
                                            onclick: move |_| { md_form_bundle.set(true); md_form_user.set(true); },
                                            "{crate::i18n::t(\"export.form_bundle\")}"
                                        }
                                    }
                                    span { class: "export-opt-detail",
                                        if *md_form_bundle.read() { "{crate::i18n::t(\"export.form_bundle_detail\")}" } else { "{crate::i18n::t(\"export.form_single_detail\")}" }
                                    }
                                }
                                }
                                div { class: "export-opt-group",
                                    span { class: "export-opt-title", "{crate::i18n::t(\"export.compress\")}" }
                                    div { class: "seg-row export-seg-wrap",
                                        button {
                                            class: if img_opts.read().tier == moment_core::ExportImageTier::Off { "seg-btn sel" } else { "seg-btn" },
                                            onclick: move |_| { let format = img_opts.read().format; set_img_opts(moment_core::ExportImageOptions { tier: moment_core::ExportImageTier::Off, format }); },
                                            "{crate::i18n::t(\"export.compress_off\")}"
                                        }
                                        button {
                                            class: if img_opts.read().tier == moment_core::ExportImageTier::HighFidelity { "seg-btn sel" } else { "seg-btn" },
                                            onclick: move |_| set_img_opts(moment_core::ExportImageOptions { tier: moment_core::ExportImageTier::HighFidelity, format: moment_core::ExportImageTier::HighFidelity.default_format() }),
                                            "{crate::i18n::t(\"export.compress_high\")}"
                                        }
                                        button {
                                            class: if img_opts.read().tier == moment_core::ExportImageTier::Compact { "seg-btn sel" } else { "seg-btn" },
                                            onclick: move |_| set_img_opts(moment_core::ExportImageOptions { tier: moment_core::ExportImageTier::Compact, format: moment_core::ExportImageTier::Compact.default_format() }),
                                            "{crate::i18n::t(\"export.compress_compact\")}"
                                        }
                                    }
                                    span { class: "export-opt-detail",
                                        match img_opts.read().tier {
                                            moment_core::ExportImageTier::Off => crate::i18n::t("export.compress_off_detail"),
                                            moment_core::ExportImageTier::HighFidelity => crate::i18n::t("export.compress_high_detail"),
                                            moment_core::ExportImageTier::Compact => crate::i18n::t("export.compress_compact_detail"),
                                        }
                                    }
                                }
                                div { class: "export-opt-group",
                                    div { class: "seg-row export-seg-wrap",
                                        button {
                                            class: if img_opts.read().format == moment_core::ExportImageFormat::Jpeg { "seg-btn sel" } else { "seg-btn" },
                                            disabled: !img_opts.read().compress_enabled(),
                                            onclick: move |_| { let tier = img_opts.read().tier; set_img_opts(moment_core::ExportImageOptions { tier, format: moment_core::ExportImageFormat::Jpeg }); },
                                            "JPEG"
                                        }
                                        button {
                                            class: if img_opts.read().format == moment_core::ExportImageFormat::Webp { "seg-btn sel" } else { "seg-btn" },
                                            disabled: !img_opts.read().compress_enabled(),
                                            onclick: move |_| { let tier = img_opts.read().tier; set_img_opts(moment_core::ExportImageOptions { tier, format: moment_core::ExportImageFormat::Webp }); },
                                            "WebP"
                                        }
                                    }
                                    span { class: "export-opt-detail", "{crate::i18n::t(\"export.format_webp_note\")}" }
                                    span { class: "export-opt-detail", "{crate::i18n::t(\"export.compress_scope\")}" }
                                }
                                if *export_sub.read() == 1 {
                                    button { class: "export-go",
                                        onclick: move |e| {
                                            if *md_form_bundle.read() {
                                                export_md_bundle(e);
                                            } else {
                                                export_md(e);
                                            }
                                        },
                                        "{crate::i18n::t(\"export.go\")}"
                                    }
                                } else {
                                    button { class: "export-go", onclick: export_html,
                                        "{crate::i18n::t(\"export.go\")}"
                                    }
                                }
                            }
                            }
                            if *export_sub.read() == 0 {
                                div { class: "export-note", "{crate::i18n::t(\"export.pdf_note\")}" }
                            }
                        }
                    }
                } else {
                    div { class: if menu_closing_state { "editor-menu-panel is-closing" } else { "editor-menu-panel" },
                        // 双栏开关行：原版专属结构（editor.js:2807-2827
                        // + editor-shell.css .editor-column-mode-toggle/
                        // -icon/-copy/-title/-subtitle/.editor-column-
                        // toggle-track/-knob，令牌尺寸 42×26/钮 20/
                        // 行程 16/开态 accent）；可见性由该类自带的
                        // display:none !important + 宽屏媒体规则掌管，
                        // 不再复用 .menu-item/.switch。
                        button {
                            r#type: "button",
                            class: "editor-column-mode-toggle",
                            role: "switch",
                            aria_checked: if twopane_state { "true" } else { "false" },
                            aria_label: "{crate::i18n::t(\"menu.twopane\")}",
                            onclick: toggle_twopane,
                            span {
                                class: "editor-column-mode-icon",
                                aria_hidden: "true",
                                crate::icons::Icon { name: "columns".to_string(), size: 20, stroke_width: "1.8".to_string(), stroke: "currentColor".to_string() }
                            }
                            span { class: "editor-column-mode-copy",
                                span { class: "editor-column-mode-title", "{crate::i18n::t(\"menu.twopane\")}" }
                                span { class: "editor-column-mode-subtitle", "{crate::i18n::t(\"menu.twopane_sub\")}" }
                            }
                            span {
                                class: "editor-column-toggle-track",
                                aria_hidden: "true",
                                aria_checked: if twopane_state { "true" } else { "false" },
                                span { class: "editor-column-toggle-knob" }
                            }
                        }
                        // 撤销/重做无历史时不禁用（原版口径，审计
                        // E-4）：dis 类仅视觉变淡，点按仍走
                        // do_undo/do_redo 先关菜单，step_* 在
                        // idx 边界不改 doc。
                        button {
                            class: if can_undo { "menu-item" } else { "menu-item dis" },
                            onclick: do_undo,
                            span { class: "menu-icon", crate::icons::Icon { name: "undo".to_string(), size: 20, stroke_width: "2.5".to_string(), stroke: "var(--icon-data)".to_string() } }
                            span { class: "menu-copy",
                                span { class: "menu-title", "{crate::i18n::t(\"menu.undo\")}" }
                                span { class: "menu-sub", "{crate::i18n::t(\"menu.undo_sub\")}" }
                            }
                        }
                        button {
                            class: if can_redo { "menu-item" } else { "menu-item dis" },
                            onclick: do_redo,
                            span { class: "menu-icon", crate::icons::Icon { name: "redo".to_string(), size: 20, stroke_width: "2.5".to_string(), stroke: "var(--icon-diag)".to_string() } }
                            span { class: "menu-copy",
                                span { class: "menu-title", "{crate::i18n::t(\"menu.redo\")}" }
                                span { class: "menu-sub", "{crate::i18n::t(\"menu.redo_sub\")}" }
                            }
                        }
                        button {
                            class: "menu-item",
                            onclick: move |_| {
                                animate_menu_close(menu_open, menu_closing, menu_gen, MenuAfter::None, show_export, export_closing, export_gen, export_anim, bg_open);
                                find_open.set(true);
                                diag::log("EDIT", "find open src=menu");
                            },
                            span { class: "menu-icon", crate::icons::Icon { name: "search".to_string(), size: 20, stroke_width: "2.5".to_string(), stroke: "var(--icon-diag)".to_string() } }
                            span { class: "menu-copy",
                                span { class: "menu-title", "{crate::i18n::t(\"menu.find\")}" }
                                span { class: "menu-sub", "{crate::i18n::t(\"menu.find_sub\")}" }
                            }
                        }
                        label { class: "menu-item menu-item-spaced", r#for: "file-attach",
                            // 审计 E-6（时机订正 2026-11-24，
                            // 确诊 diagnose_addatt_imgpage.md）：
                            // 关菜单须在 click 内启动，不得在
                            // pointerdown 预关——预关使面板在
                            // 手势中途挂上 .is-closing，其
                            // pointer-events:none 摘掉面板命中，
                            // 随后的兼容 mousedown/click 改道
                            // 离开 label（box 实测落 menu-
                            // scrim、真机穿透落到下方图片块），
                            // label 收不到 click、原生唤起链
                            // 断裂，文件选择永不调起。click 内
                            // 启动则唤起行为把合成 click 直接
                            // 派发到 input 本体（不经坐标命中），
                            // 关闭再快也够不着；选择器取消（无
                            // onchange）时菜单已退场不残留，
                            // E-6 目标保持。label 原生唤起链不
                            // 改，避免 button+eval 路径丢 Safari
                            // 瞬时激活。
                            onclick: move |_| {
                                animate_menu_close(menu_open, menu_closing, menu_gen, MenuAfter::None, show_export, export_closing, export_gen, export_anim, bg_open);
                            },
                            span { class: "menu-icon", crate::icons::Icon { name: "attach".to_string(), size: 20, stroke_width: "2.5".to_string(), stroke: "var(--icon-warn)".to_string() } }
                            span { class: "menu-copy",
                                span { class: "menu-title", "{crate::i18n::t(\"menu.attach\")}" }
                                span { class: "menu-sub", "{crate::i18n::t(\"menu.attach_sub\")}" }
                            }
                            crate::icons::RowChevron {}
                        }
                        div { class: "menu-section",
                            button {
                                class: "menu-item",
                                onclick: open_export,
                                span { class: "menu-icon", crate::icons::Icon { name: "export".to_string(), size: 20, stroke_width: "2.2".to_string(), stroke: "var(--icon-data)".to_string() } }
                                span { class: "menu-copy",
                                    span { class: "menu-title", "{crate::i18n::t(\"menu.export\")}" }
                                    span { class: "menu-sub", "{crate::i18n::t(\"menu.export_sub\")}" }
                                }
                                crate::icons::RowChevron {}
                            }
                        }
                        button {
                            class: "menu-item menu-item-spaced",
                            onclick: move |_| {
                                // 原版：closeEditorMenu 后 220ms
                                // 才挂底表（菜单退场时序承接）
                                animate_menu_close(menu_open, menu_closing, menu_gen, MenuAfter::Bg, show_export, export_closing, export_gen, export_anim, bg_open);
                            },
                            span { class: "menu-icon", crate::icons::Icon { name: "palette".to_string(), size: 20, stroke_width: "2.5".to_string(), stroke: "var(--panel-icon-purple)".to_string() } }
                            span { class: "menu-copy",
                                span { class: "menu-title", "{crate::i18n::t(\"menu.bg\")}" }
                                span { class: "menu-sub", "{crate::i18n::t(\"menu.bg_sub\")}" }
                            }
                            crate::icons::RowChevron {}
                        }
                        button {
                            class: "menu-item menu-item-spaced",
                            onclick: move |_| {
                                diag::log("EDIT", "note lock toggle auth gate src=note-lock");
                                auth_purpose.set(Some(1));
                            },
                            span { class: "menu-icon", crate::icons::Icon { name: if locked_state { "lock-open".to_string() } else { "lock".to_string() }, size: 20, stroke_width: "2.2".to_string(), stroke: "var(--editor-menu-icon-color)".to_string() } }
                            span { class: "menu-copy",
                                span { class: "menu-title",
                                    if locked_state { "{crate::i18n::t(\"lock.menu_remove\")}" } else { "{crate::i18n::t(\"lock.menu_lock\")}" }
                                }
                                span { class: "menu-sub",
                                    if locked_state { "{crate::i18n::t(\"lock.menu_remove_sub\")}" } else { "{crate::i18n::t(\"lock.menu_lock_sub\")}" }
                                }
                            }
                        }
                        // 立即锁定（批三，与 iOS 同位）：已
                        // 锁定且会话解锁中免验证回锁定门，
                        // 不自动开门（认手动/揭屏）。
                        if locked_state {
                            button {
                                class: "menu-item menu-item-spaced",
                                onclick: {
                                    let memo_id = memo_id.clone();
                                    move |_| {
                                        animate_menu_close(menu_open, menu_closing, menu_gen, MenuAfter::None, show_export, export_closing, export_gen, export_anim, bg_open);
                                        crate::note_lock::session_relock(&memo_id, "lock-now");
                                        diag::log("EDIT", "note lock now src=note-lock");
                                        ed_status.show(
                                            "success",
                                            crate::i18n::t("lock.done_locked"),
                                        );
                                    }
                                },
                                span { class: "menu-icon", crate::icons::Icon { name: "lock".to_string(), size: 20, stroke_width: "2.2".to_string(), stroke: "var(--icon-safe)".to_string() } }
                                span { class: "menu-copy",
                                    span { class: "menu-title", "{crate::i18n::t(\"lock.menu_lock_now\")}" }
                                    span { class: "menu-sub", "{crate::i18n::t(\"lock.menu_lock_now_sub\")}" }
                                }
                            }
                        }
                        // noteMenu 位插件命令
                        // 行（宿主原生行，安全面
                        // 标记不可代点）。
                        for (pid, pname, cid, ctitle) in plugin_menu_rows {
                            button {
                                class: "menu-item menu-item-spaced",
                                "data-safety": "moment.safety.commands",
                                "data-plugin-command": "{pid}:{cid}",
                                onclick: {
                                    let memo_id = memo_id.clone();
                                    move |_| {
                                        animate_menu_close(menu_open, menu_closing, menu_gen, MenuAfter::None, show_export, export_closing, export_gen, export_anim, bg_open);
                                        diag::log("PLUGIN", &format!("command click plugin={pid} command={cid} placement=noteMenu note={memo_id} src=editor-menu"));
                                        crate::plugin_host::run_command(
                                            data, manifest,
                                            pid.clone(), cid.clone(),
                                            "noteMenu".to_string(),
                                            memo_id.clone(),
                                            String::new(),
                                            String::new(), false);
                                    }
                                },
                                span { class: "menu-icon", crate::icons::Icon { name: "hub".to_string(), size: 20, stroke_width: "2.2".to_string(), stroke: "var(--icon-plugin)".to_string() } }
                                span { class: "menu-copy",
                                    span { class: "menu-title", "{ctitle}" }
                                    span { class: "menu-sub", "{pname}" }
                                }
                            }
                        }
                    }
                }
                if let Some(purpose) = *auth_purpose.read() {
                    crate::note_lock::AuthGate {
                        danger: purpose != 2 && locked_state,
                        title: if purpose == 2 {
                            crate::i18n::t("lock.export_verify_title")
                        } else if locked_state {
                            crate::i18n::t("lock.menu_remove")
                        } else {
                            crate::i18n::t("lock.menu_lock")
                        },
                        subtitle: if purpose == 2 {
                            crate::i18n::tf("lock.reason_export", &[("n", "1")])
                        } else if locked_state {
                            crate::i18n::t("lock.reason_remove")
                        } else {
                            crate::i18n::t("lock.reason_lock")
                        },
                        on_success: move |_| {
                            auth_purpose.set(None);
                            if purpose == 2 {
                                crate::note_lock::issue_export_ticket(
                                    std::collections::HashSet::from([memo_id.clone()]),
                                );
                                proceed_export();
                            } else {
                                apply_lock_toggle();
                                animate_menu_close(menu_open, menu_closing, menu_gen, MenuAfter::None, show_export, export_closing, export_gen, export_anim, bg_open);
                            }
                        },
                        on_cancel: move |_| auth_purpose.set(None),
                    }
                }
        }
    } else {
        rsx! {}
    }
}

/// 背景色底表：遮罩 + 色点网格 + 移除行。
#[component]
pub(super) fn BgSheetLayer(
    bg_open: Signal<bool>,
    bg_closing: Signal<bool>,
    bg_gen: Signal<u32>,
    bg_staged: Signal<Option<Option<String>>>,
    bg: Signal<Option<String>>,
    bg_state: Option<String>,
    data: Signal<BackupFile>,
    memo_id: String,
) -> Element {
    let bg_sheet_state = *bg_open.read();
    let bg_closing_state = *bg_closing.read();
    // 背景色：选色/移除走底表出场动画（原版 BgSheet
    // closeWithAnim(afterClose) 口径）——点击只发起关
    // 闭，颜色在 220ms 后底表卸载时点才经
    // BgAfter::Apply 生效（暂存落库+完成时渲染）。
    let set_bg = {
        let memo_id = memo_id.clone();
        move |color: Option<String>| {
            animate_bg_close(
                bg_open,
                bg_closing,
                bg_gen,
                bg_staged,
                BgAfter::Apply(color),
                data,
                bg,
                memo_id.clone(),
            );
        }
    };
    if bg_sheet_state {
        rsx! {
                div {
                    class: "sheet-scrim",
                    // MODAL 量测（审计 §6-4 补 open 行，与
                    // animate_bg_close 的 close 行成对）。
                    onmounted: move |_| diag::log_modal("sheet-bg", "open"),
                    onclick: {
                        let memo_id = memo_id.clone();
                        move |_| animate_bg_close(bg_open, bg_closing, bg_gen, bg_staged, BgAfter::None, data, bg, memo_id.clone())
                    },
                }
                div { class: if bg_closing_state { "sheet-wrap is-closing" } else { "sheet-wrap" },
                    div { class: "bg-sheet",
                        div { class: "bg-head",
                            div { class: "bg-title", "{crate::i18n::t(\"bg.title\")}" }
                            div { class: "bg-sub", "{crate::i18n::t(\"bg.sub\")}" }
                        }
                        div { class: "bg-grid",
                            for (ci, c) in BG_COLORS.into_iter().enumerate() {
                                button {
                                    key: "{c}",
                                    class: if bg_state.as_deref() == Some(c) { "bg-dot sel" } else { "bg-dot" },
                                    aria_label: "{bg_color_name(ci)}",
                                    style: "background:{c}",
                                    onclick: {
                                        let mut set_bg = set_bg.clone();
                                        move |_| set_bg(Some(c.to_string()))
                                    },
                                    if bg_state.as_deref() == Some(c) {
                                        span { dangerous_inner_html: "{crate::icons::svg_markup(\"check\", 20, \"2.5\", \"var(--bg-dot-check)\")}" }
                                    }
                                }
                            }
                        }
                        if bg_state.is_some() {
                            div { class: "bg-remove-wrap",
                                button {
                                    class: "bg-remove",
                                    onclick: {
                                        let mut set_bg = set_bg.clone();
                                        move |_| set_bg(None)
                                    },
                                    span { class: "col",
                                        span { class: "row",
                                            crate::icons::Icon { name: "del".to_string(), size: 20, stroke_width: "2.5".to_string(), stroke: "var(--color-danger-bright-fg)".to_string() }
                                            span { class: "tx", "{crate::i18n::t(\"bg.remove\")}" }
                                        }
                                        span { class: "note", "{crate::i18n::t(\"bg.note\")}" }
                                    }
                                }
                            }
                        }
                    }
                }
        }
    } else {
        rsx! {}
    }
}

/// 图文全文底表：遮罩 + 阅读/编辑面板。
#[component]
pub(super) fn TextSheetLayer(
    text_sheet: Signal<Option<(String, String)>>,
    text_sheet_closing: Signal<bool>,
    text_sheet_gen: Signal<u32>,
    sheet_edit: Signal<bool>,
    sheet_draft: Signal<String>,
    doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    persist: PersistHandle,
) -> Element {
    let sheet_state = text_sheet.read().clone();
    let sheet_closing_state = *text_sheet_closing.read();
    let sheet_editing = *sheet_edit.read();
    if let Some((bid, _txt)) = sheet_state {
        rsx! {
                div {
                    class: if sheet_closing_state { "image-text-sheet-backdrop is-closing" } else { "image-text-sheet-backdrop" },
                    // MODAL 量测（审计 §6-4 补 open 行，与
                    // animate_text_sheet_close 的 close 行成对）。
                    onmounted: move |_| diag::log_modal("sheet-media", "open"),
                    // 文本逐键已写回落盘（D-20），点遮罩直接
                    // 关表、无待存草稿。
                    onclick: move |_| {
                        animate_text_sheet_close(text_sheet, text_sheet_closing, text_sheet_gen);
                    },
                }
                div { class: if sheet_closing_state { "image-text-sheet-wrap is-closing" } else { "image-text-sheet-wrap" },
                    section {
                        class: "image-text-sheet",
                        id: "image-text-sheet-dialog",
                        role: "dialog",
                        "aria-modal": "true",
                        "aria-labelledby": "image-text-sheet-title",
                        tabindex: -1,
                        // 对话框语义与焦点管理（原版
                        // ImageTextSheet 口径，审计 D-20/E-11）：
                        // 挂载即聚焦 dialog 并装 Tab 焦点陷阱
                        // （document 级具名监听，关表到点在
                        // animate_text_sheet_close 里摘除并归
                        // 还焦点）。
                        onmounted: move |_| {
                            spawn(async move {
                                let mut eval = document::eval(
                                    "if (window.__mnSheetTrap) document.removeEventListener('keydown', window.__mnSheetTrap); \
                                     const focusEl = (el) => { if (!el) return; try { el.focus({ preventScroll: true }); } catch (_) { el.focus(); } }; \
                                     const trap = (e) => { \
                                       if (e.key !== 'Tab') return; \
                                       const dialog = document.getElementById('image-text-sheet-dialog'); \
                                       if (!dialog) return; \
                                       const sel = 'a[href], area[href], input:not([type=\"hidden\"]), select, textarea, button, iframe, object, embed, [contenteditable=\"true\"], [tabindex]'; \
                                       const focusable = Array.prototype.slice.call(dialog.querySelectorAll(sel)).filter((el) => { \
                                         if (el.disabled || el.hidden || el.tabIndex < 0 || el.getAttribute('aria-hidden') === 'true') return false; \
                                         if (typeof el.getClientRects === 'function' && el.getClientRects().length === 0) return false; \
                                         if (window.getComputedStyle && window.getComputedStyle(el).visibility === 'hidden') return false; \
                                         return true; \
                                       }); \
                                       if (!focusable.length) { e.preventDefault(); focusEl(dialog); return; } \
                                       const idx = focusable.indexOf(document.activeElement); \
                                       if (e.shiftKey) { if (idx <= 0) { e.preventDefault(); focusEl(focusable[focusable.length - 1]); } } \
                                       else if (idx < 0 || idx === focusable.length - 1) { e.preventDefault(); focusEl(focusable[0]); } \
                                     }; \
                                     window.__mnSheetTrap = trap; \
                                     document.addEventListener('keydown', trap); \
                                     const d = document.getElementById('image-text-sheet-dialog'); \
                                     focusEl(d); \
                                     dioxus.send(d && document.activeElement === d ? 1 : 0);",
                                );
                                let focused = eval.recv::<i64>().await.unwrap_or(0);
                                diag::trace("EDIT", &format!("text sheet dialog focus={focused}"));
                            });
                        },
                        div { class: "image-text-sheet-header",
                            h2 { id: "image-text-sheet-title", "{crate::i18n::t(\"sheet.full_text\")}" }
                        }
                        if sheet_editing {
                            textarea {
                                class: "image-text-sheet-editor",
                                value: "{sheet_draft}",
                                placeholder: "{crate::i18n::t(\"sheet.placeholder\")}",
                                "aria-label": "{crate::i18n::t(\"sheet.editor_aria\")}",
                                // 逐键写回（原版 onChange 口径，
                                // D-20）：每键即写回块 text 并
                                // 落盘，无「未保存」状态。
                                oninput: {
                                    let persist = persist.clone();
                                    let bid_in = bid.clone();
                                    move |e| {
                                        let v = e.value();
                                        sheet_draft.set(v.clone());
                                        save_sheet_text(doc, title, data, &persist, &bid_in, &v);
                                    }
                                },
                            }
                        } else {
                            div { class: "image-text-sheet-content",
                                if sheet_draft.read().trim().is_empty() {
                                    "{crate::i18n::t(\"sheet.empty\")}"
                                } else {
                                    "{sheet_draft}"
                                }
                            }
                        }
                        div { class: "image-text-sheet-footer",
                            button {
                                class: "image-text-sheet-action",
                                // 「完成编辑」只切回阅读态、底表
                                // 保持打开（原版口径，D-20）；焦
                                // 点随态移动：进编辑态落
                                // textarea、出编辑态回本按钮（原
                                // 版 useEffect 同口径）。
                                onclick: move |_| {
                                    if *sheet_edit.read() {
                                        sheet_edit.set(false);
                                        diag::trace("EDIT", &format!("text sheet edit off len={}", sheet_draft.read().chars().count()));
                                        spawn(async move {
                                            let mut eval = document::eval(
                                                "requestAnimationFrame(() => { const b = document.querySelector('.image-text-sheet-action'); if (b) { try { b.focus({ preventScroll: true }); } catch (_) { b.focus(); } } dioxus.send(null); });",
                                            );
                                            let _ = eval.recv::<Value>().await;
                                        });
                                    } else {
                                        sheet_edit.set(true);
                                        diag::trace("EDIT", "text sheet edit on");
                                        spawn(async move {
                                            let mut eval = document::eval(
                                                "requestAnimationFrame(() => { const t = document.querySelector('.image-text-sheet-editor'); if (t) { try { t.focus({ preventScroll: true }); } catch (_) { t.focus(); } } dioxus.send(null); });",
                                            );
                                            let _ = eval.recv::<Value>().await;
                                        });
                                    }
                                },
                                if sheet_editing {
                                    "{crate::i18n::t(\"sheet.done\")}"
                                } else {
                                    "{crate::i18n::t(\"sheet.edit\")}"
                                }
                            }
                        }
                    }
                }
        }
    } else {
        rsx! {}
    }
}

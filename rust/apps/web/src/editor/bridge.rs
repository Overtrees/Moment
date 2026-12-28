//! JS 桥清理接线（sync_editor_cleanup）。桥本体
//! （contenteditable 事件采集、光标数学、全局监听登记
//! 册 __mnBridgeCleanup）按作用拆于 js/ 六文件（W1：
//! core/selection/md-session/canvas/apply/drag，单文件
//! ≤1,000 行；drag 为卡块拾起面，冻结原样），B 件分
//! 片后由 build.sh 按序拼接外置为指纹资产
//! editor-asset.<hash>.js（window.__mnEditorBridge
//! 函数形态，桥本体逐字不变），开编辑器前 fetch 注入
//! （见 editor_asset.rs）。

use super::*;

/// 编辑器卸载的同步清理（use_drop 闭包内直调，绝不 spawn）：
/// ① 调 JS 侧 __mnSchemeCleanup（摘 scheme matchMedia 监听，
/// 幂等自清）；② 摘除具名全局监听
/// __mnEdScroll（window scroll）/__mnEsc（document keydown
/// capture）/__mnTypedMark（document input capture）/
/// __mnResume（visibilitychange/pageshow/focus 回前台补完）
/// 并置 null；
/// ③ 调桥的 __mnBridgeCleanup（摘 document/window/
/// visualViewport 全部桥监听、清 20s 同步定时器、桥 window
/// 入口置 null，幂等自清）；④ 调 __mnWideCleanup（摘 wide
/// matchMedia 监听）。③④ 是页面副作用审计泄漏 2/3 的根治：
/// 桥与两处 matchMedia 旧实现全是匿名登记、跨挂载线性累积。
/// 全部 web_sys/js_sys 同步执行——卸载后组件作用域消失，任何
/// 异步清理（spawn+eval）都会被取消、永不落地（实测教训）。
/// html/body 根背景不在此处处理：已改由 App 外壳派生（main.rs）。
/// 清理实证（CLEAN 行，诊断覆盖补齐）：逐项记删前类型与删
/// 后复查——原末尾「cleanup sync done」是无条件打印、证明
/// 不了任何一项真被摘掉。__mnBgCleanup 已随渐变改写装置移
/// 除、不再有清理职责，只列入普查作恒 null 的见证；
/// #body-before-bg 在否（bbbg）同理。
pub(super) fn sync_editor_cleanup() {
    let Some(w) = web_sys::window() else { return };
    let wv: &wasm_bindgen::JsValue = w.as_ref();
    let null = wasm_bindgen::JsValue::NULL;
    // CLEAN 实证：具名全局的删前类型（fn/null/other），清理
    // 后同表复查，末尾成行（见函数头注）。
    fn kind_of(wv: &wasm_bindgen::JsValue, name: &str) -> &'static str {
        match js_sys::Reflect::get(wv, &name.into()) {
            Ok(v) => {
                if v.is_null() || v.is_undefined() {
                    "null"
                } else if v.dyn_ref::<js_sys::Function>().is_some() {
                    "fn"
                } else {
                    "other"
                }
            }
            Err(_) => "err",
        }
    }
    const NAMES: [&str; 10] = [
        "__mnBgCleanup",
        "__mnSchemeCleanup",
        "__mnBridgeCleanup",
        "__mnWideCleanup",
        "__mnScrollRestoreCleanup",
        "__mnEdScroll",
        "__mnEsc",
        "__mnResume",
        "__mnTypedMark",
        "__mnFindKey",
    ];
    let census = |wv: &wasm_bindgen::JsValue| -> String {
        NAMES
            .iter()
            .map(|n| format!("{n}={}", kind_of(wv, n)))
            .collect::<Vec<_>>()
            .join(" ")
    };
    let pre = census(wv);
    // ⓪ 滚动锚捕获+监听摘除（2026-12-26）：须在桥清理
    // 前——捕获决策行经桥 __mnNote 回传，桥先摘则记行
    // 丢失（锚落盘本身不依赖桥）。
    if let Ok(f) = js_sys::Reflect::get(wv, &"__mnScrollRestoreCleanup".into()) {
        if let Some(func) = f.dyn_ref::<js_sys::Function>() {
            let _ = func.call0(wv);
        }
    }
    let _ = js_sys::Reflect::set(wv, &"__mnScrollRestoreCleanup".into(), &null);
    // ① scheme mq 监听清理（瘦身 scheme effect 登记，幂等自清）
    if let Ok(f) = js_sys::Reflect::get(wv, &"__mnSchemeCleanup".into()) {
        if let Some(func) = f.dyn_ref::<js_sys::Function>() {
            let _ = func.call0(wv);
        }
    }
    let _ = js_sys::Reflect::set(wv, &"__mnSchemeCleanup".into(), &null);
    // ③ JS 桥全局登记清理（幂等：调用后自置 null）
    if let Ok(f) = js_sys::Reflect::get(wv, &"__mnBridgeCleanup".into()) {
        if let Some(func) = f.dyn_ref::<js_sys::Function>() {
            let _ = func.call0(wv);
        }
    }
    let _ = js_sys::Reflect::set(wv, &"__mnBridgeCleanup".into(), &null);
    // ④ wide matchMedia 监听清理（幂等：调用后自置 null）
    if let Ok(f) = js_sys::Reflect::get(wv, &"__mnWideCleanup".into()) {
        if let Some(func) = f.dyn_ref::<js_sys::Function>() {
            let _ = func.call0(wv);
        }
    }
    let _ = js_sys::Reflect::set(wv, &"__mnWideCleanup".into(), &null);
    // ② window scroll + document capture 栏 scroll 监听
    if let Ok(f) = js_sys::Reflect::get(wv, &"__mnEdScroll".into()) {
        if let Some(func) = f.dyn_ref::<js_sys::Function>() {
            let _ = w.remove_event_listener_with_callback("scroll", func);
            if let Some(d) = w.document() {
                let _ = d.remove_event_listener_with_callback_and_bool("scroll", func, true);
            }
        }
    }
    let _ = js_sys::Reflect::set(wv, &"__mnEdScroll".into(), &null);
    // ③ document capture 监听（Esc / typed 标记）
    if let Some(d) = w.document() {
        if let Ok(f) = js_sys::Reflect::get(wv, &"__mnEsc".into()) {
            if let Some(func) = f.dyn_ref::<js_sys::Function>() {
                let _ = d.remove_event_listener_with_callback_and_bool("keydown", func, true);
            }
        }
        let _ = js_sys::Reflect::set(wv, &"__mnEsc".into(), &null);
        if let Ok(f) = js_sys::Reflect::get(wv, &"__mnResume".into()) {
            if let Some(func) = f.dyn_ref::<js_sys::Function>() {
                let _ = d.remove_event_listener_with_callback("visibilitychange", func);
                let _ = w.remove_event_listener_with_callback("pageshow", func);
                let _ = w.remove_event_listener_with_callback("focus", func);
            }
        }
        let _ = js_sys::Reflect::set(wv, &"__mnResume".into(), &null);
        if let Ok(f) = js_sys::Reflect::get(wv, &"__mnTypedMark".into()) {
            if let Some(func) = f.dyn_ref::<js_sys::Function>() {
                let _ = d.remove_event_listener_with_callback_and_bool("input", func, true);
            }
        }
        let _ = js_sys::Reflect::set(wv, &"__mnTypedMark".into(), &null);
        // 查找面（feat_web_find）：摘 Cmd+F capture 监听
        // + 清 Custom Highlight（临时呈现不残留到列表页）。
        if let Ok(f) = js_sys::Reflect::get(wv, &"__mnFindKey".into()) {
            if let Some(func) = f.dyn_ref::<js_sys::Function>() {
                let _ = d.remove_event_listener_with_callback_and_bool("keydown", func, true);
            }
        }
        let _ = js_sys::Reflect::set(wv, &"__mnFindKey".into(), &null);
        if let Ok(css) = js_sys::Reflect::get(wv, &"CSS".into()) {
            if let Ok(hl) = js_sys::Reflect::get(&css, &"highlights".into()) {
                if let Ok(del) = js_sys::Reflect::get(&hl, &"delete".into()) {
                    if let Some(func) = del.dyn_ref::<js_sys::Function>() {
                        let _ = func.call1(&hl, &"mn-find".into());
                        let _ = func.call1(&hl, &"mn-find-current".into());
                    }
                }
            }
        }
        let _ = js_sys::Reflect::set(wv, &"__mnFindState".into(), &null);
    }
    let post = census(wv);
    let bbbg = w
        .document()
        .and_then(|d| d.get_element_by_id("body-before-bg"))
        .is_some();
    diag::trace(
        "EDIT",
        &format!("CLEAN pre[{pre}] post[{post}] bbbg={bbbg}"),
    );
    diag::trace("EDIT", "editor cleanup sync done");
}

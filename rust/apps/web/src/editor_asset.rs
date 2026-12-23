//! 编辑器资产分片（B 件，2026-12-23 冷启体积审计）：
//! JS 桥（约 350KB）与 editor CSS（约 139KB）；panels
//! CSS 为子页首帧关键样式、内嵌主 wasm 不延后
//! 不再内嵌主 wasm，构建期外置为指纹资产
//! editor-asset.<hash>.js（build.sh 生成，hash = 资产
//! 内容 md5 前 10 位、同时是世代号），SW BIG idle 预
//! 缓存；开编辑器前 fetch 注入（open_memo 门控）。
//! 版本同代锁定：资产内嵌世代号与
//! wasm 编译期世代逐字核对，错代有界刷新一次
//! （sessionStorage 旗标防刷新环），仍错/离线未预
//! 缓存/超时走失败 toast、不开无桥编辑器。
//! CSS 注入 App 根占位 style#mn-editor-css（级联序
//! 在 tokens/base/splash 之后，splash 类名与 editor/
//! panels 零交集，序变无消费面）；桥以
//! window.__mnEditorBridge(dioxus) 函数形态供桥接线
//! 调用，桥本体逐字不变。

use dioxus::prelude::*;

/// 指纹资产文件名（build.sh 生成资产后经环境变量注入
/// 编译；无注入的本地构建落 dev 名，资产缺失时走
/// 失败提示面、不静默）。
pub(crate) const ASSET: &str = env!("MOMENT_EDITOR_ASSET");

/// 世代号 = 文件名中段 hash（editor-asset.<gen>.js）。
pub(crate) fn generation() -> &'static str {
    ASSET
        .strip_prefix("editor-asset.")
        .and_then(|s| s.strip_suffix(".js"))
        .unwrap_or("dev")
}

/// 已注入且同代（同步直读，开编辑器稳态零延迟直开）。
pub(crate) fn is_loaded() -> bool {
    let Some(w) = web_sys::window() else {
        return false;
    };
    let wv: &wasm_bindgen::JsValue = w.as_ref();
    let gen_ok = js_sys::Reflect::get(wv, &"__mnEditorAssetGen".into())
        .ok()
        .and_then(|v| v.as_string())
        .as_deref()
        == Some(generation());
    let bridge_ok = js_sys::Reflect::get(wv, &"__mnEditorBridge".into())
        .map(|v| v.is_function())
        .unwrap_or(false);
    gen_ok && bridge_ok
}

/// 有界等待上限：慢链路（37KB/s）资产 wire 约 100KB
/// 需约 3 秒，20 秒界覆盖劣化链路又不无界挂起；
/// 离线未预缓存 fetch 立即拒绝、快速失败提示。
const LOAD_TIMEOUT_MS: u32 = 20_000;

/// 确保资产已注入（单飞：并发调用共用同一 Promise）。
/// 返回 true = 同代资产在位可开编辑器；false = 失败
/// 已提示（错代刷新中亦 false，本启不开、刷新后重走）。
pub(crate) async fn ensure_loaded(src: &str) -> bool {
    if is_loaded() {
        return true;
    }
    let js = format!(
        r#"(async () => {{
          const GEN = {gen:?};
          const URL_ = './' + {asset:?};
          const ready = () => window.__mnEditorAssetGen === GEN
            && typeof window.__mnEditorBridge === 'function';
          if (ready()) {{ dioxus.send('ready:cached'); return; }}
          if (!window.__mnEditorAssetPromise) {{
            window.__mnEditorAssetPromise = (async () => {{
              const ctl = new AbortController();
              const timer = setTimeout(() => ctl.abort(), {timeout});
              try {{
                const r = await fetch(URL_, {{ cache: 'force-cache', signal: ctl.signal }});
                if (!r.ok) throw new Error('http ' + r.status);
                const text = await r.text();
                (0, eval)(text);
              }} finally {{ clearTimeout(timer); }}
              if (!ready()) throw new Error('gen-mismatch:' + window.__mnEditorAssetGen);
            }})();
          }}
          try {{
            await window.__mnEditorAssetPromise;
            dioxus.send('ready:fetched');
          }} catch (e) {{
            window.__mnEditorAssetPromise = null;
            const msg = String((e && e.message) || e);
            if (msg.indexOf('gen-mismatch') === 0) {{
              const key = 'mn-asset-refresh-' + GEN;
              let done = false;
              try {{ done = sessionStorage.getItem(key) === '1'; }} catch (_) {{}}
              if (!done) {{
                try {{ sessionStorage.setItem(key, '1'); }} catch (_) {{}}
                dioxus.send('refresh:' + msg);
                location.reload();
                return;
              }}
            }}
            dioxus.send('fail:' + msg);
          }}
        }})();"#,
        gen = generation(),
        asset = ASSET,
        timeout = LOAD_TIMEOUT_MS,
    );
    let mut eval = document::eval(&js);
    let verdict = eval
        .recv::<String>()
        .await
        .unwrap_or_else(|_| "fail:eval-channel".to_string());
    crate::diag::log(
        "APP",
        &format!(
            "EDITOR-ASSET verdict={verdict} gen={} src={src}",
            generation()
        ),
    );
    if verdict.starts_with("ready") {
        true
    } else {
        if verdict.starts_with("fail") {
            crate::failtoast::notice_warn(&crate::i18n::t("lang.failed"), Some(&verdict));
        }
        false
    }
}

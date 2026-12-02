//! 开屏页（Dioxus 页面，feat_web_splash_rust_page）：首页前的
//! 正式页面状态，结构与首页同类——内容层透明（logo/标语/呼吸
//! 动效），背景由根机制持有（派生 effect 在本页在场时调
//! apply_root_gradient，**body** 持根渐变——与单值态
//! apply_root_bg 同构的 body 根模型，fix_web_splash_body_
//! model 改判；与静态背板同源同值）；进首页同拍派生翻根
//! 色、背景只过一只手。
//!
//! 时序逐值保留外壳时代定案：呼吸 = 500ms 静止 + 1s progress
//! （styles/splash.css），退出 = 动效结束 ∧ 数据就绪（App 的
//! boot_ready：持久状态加载 effect 收尾置位，含失败结局），
//! 退出拍 260ms ease-out 淡出后卸载；减动效即时退。Diag
//! SPLASH 相位行由本页直接记（show/data/timeline/exit/end，
//! 与外壳时代 drain 折叠的行式同格），并带 theme 面状态：
//! 开屏期 theme-color meta 缺席（absent，浏览器逐边采样根
//! 渐变）、claim 落地后为 claimed。?rescue=1 时跳过开屏
//! （phase skip，与外壳时代同义：救援面板本身在外壳层）。

use dioxus::prelude::*;

use crate::diag;
use crate::splash_art::SPLASH_SVG_HTML;

fn perf_now() -> f64 {
    web_sys::window()
        .and_then(|w| w.performance())
        .map(|p| p.now())
        .unwrap_or(0.0)
}

fn reduced_motion() -> bool {
    web_sys::window()
        .and_then(|w| {
            w.match_media("(prefers-reduced-motion: reduce)")
                .ok()
                .flatten()
        })
        .map(|m| m.matches())
        .unwrap_or(false)
}

fn rescue_requested() -> bool {
    web_sys::window()
        .and_then(|w| w.location().search().ok())
        .map(|q| {
            q.split('&')
                .any(|kv| kv == "?rescue=1" || kv == "rescue=1")
        })
        .unwrap_or(false)
}

fn theme_state() -> &'static str {
    let has = web_sys::window()
        .and_then(|w| w.document())
        .and_then(|d| d.query_selector("meta[name=\"theme-color\"]").ok().flatten())
        .is_some();
    if has {
        "claimed"
    } else {
        "absent"
    }
}

async fn sleep_ms(ms: u32) {
    let mut eval = document::eval(&format!("setTimeout(() => dioxus.send(1), {ms})"));
    let _ = eval.recv::<i32>().await;
}

/// 前景多端规则（外壳 applyFgMode 逐值移植）：几何源 = 画布
/// 盒实测；宽视口（vw/vh > 0.62）时前景按原生 iPad 封顶规则
/// 的 Web 推导重锚（logo 锚 (0.5, 0.35)、标语锚 (0.5, 0.69)、
/// 缩放封顶 min(0.72, vw/1200)），窄长视口走画布锚点（无
/// transform）。监听清理照全站纪律（fix_web_splash_body_
/// model 补齐）：具名清理槽 `__mnSplashFgCleanup`、重挂先
/// 调上一代清理、本页卸载 use_drop 同步直调摘除——此前
/// 匿名监听无清理、开屏卸载后永久残留（靠查不到元素空
/// 转），与编辑器 __mnSchemeCleanup/__mnEdScroll 同口径。
fn install_fg_mode() {
    let _ = document::eval(
        r##"if (window.__mnSplashFgCleanup) window.__mnSplashFgCleanup();
        if (!window.__mnSplashFg) {
          window.__mnSplashFg = 1;
          var applyFgMode = function () {
            var art = document.querySelector('#mn-splash .mn-splash-art');
            var box = art ? art.getBoundingClientRect() : null;
            var vw = box ? box.width : window.innerWidth, vh = box ? box.height : window.innerHeight;
            if (!vw || !vh) return;
            var logo = document.getElementById('mn-splash-fg-logo');
            var tag = document.getElementById('mn-splash-fg-tag');
            if (!logo || !tag) return;
            if (vw / vh <= 0.62) {
              logo.removeAttribute('transform');
              tag.removeAttribute('transform');
              return;
            }
            var s = Math.max(vw / 1179, vh / 2556);
            var f = Math.min(s, Math.min(0.72, vw / 1200));
            var k = f / s;
            var ox = (vw - 1179 * s) / 2, oy = (vh - 2556 * s) / 2;
            function wrap(el2, cx, cy, fx, fy) {
              var tx = (fx * vw - ox) / s, ty = (fy * vh - oy) / s;
              el2.setAttribute('transform', 'translate(' + tx.toFixed(2) + ' ' + ty.toFixed(2) + ') scale(' + k.toFixed(5) + ') translate(' + (-cx) + ' ' + (-cy) + ')');
            }
            wrap(logo, 589.5, 1113.5, 0.5, 0.35);
            wrap(tag, 589, 1640, 0.5, 0.69);
          };
          applyFgMode();
          window.addEventListener('resize', applyFgMode);
          if (window.visualViewport) window.visualViewport.addEventListener('resize', applyFgMode);
          window.__mnSplashFgCleanup = function () {
            window.removeEventListener('resize', applyFgMode);
            if (window.visualViewport) window.visualViewport.removeEventListener('resize', applyFgMode);
            window.__mnSplashFg = 0;
            window.__mnSplashFgCleanup = null;
          };
        }"##,
    );
}

/// 卸载清理（同步直调，与编辑器 sync_editor_cleanup 同
/// 纪律）：document::eval 在创建瞬间同步执行 JS（dioxus-
/// web 0.7 口径），use_drop 闭包内建 eval 即同步摘除 fg
/// 监听——不走 spawn（卸载即取消、清理永不执行是页面色
/// 泄漏线的实证教训）。根色不在此处碰（归 App 派生：
/// 卸载前 phase 已翻 ≥1、apply_root_bg 同拍收走渐变态）。
fn sync_splash_cleanup() {
    let _ = document::eval(
        "if (window.__mnSplashFgCleanup) window.__mnSplashFgCleanup();",
    );
}

#[component]
pub fn SplashPage(
    ready: Signal<bool>,
    on_exit_start: EventHandler<()>,
    on_done: EventHandler<()>,
) -> Element {
    let mut data_at = use_signal(|| Option::<f64>::None);
    let mut timeline_at = use_signal(|| Option::<f64>::None);
    let mut exited = use_signal(|| false);
    let mut fading = use_signal(|| false);
    let mut skipped = use_signal(|| false);

    // 卸载清理：fg 监听同步摘除（见 sync_splash_cleanup）。
    use_drop(move || {
        sync_splash_cleanup();
    });

    // 挂载单拍：skip 判定 / show 记行 / fg 规则 / 时间线驱动。
    use_effect(move || {
        if rescue_requested() {
            skipped.set(true);
            diag::log(
                "SPLASH",
                &format!("phase skip t={} r=rescue", perf_now() as i64),
            );
            data_at.set(Some(perf_now()));
            timeline_at.set(Some(perf_now()));
            return;
        }
        diag::log(
            "SPLASH",
            &format!("phase show t={} theme=absent", perf_now() as i64),
        );
        install_fg_mode();
        if reduced_motion() {
            let t = perf_now();
            timeline_at.set(Some(t));
            // timeline 收敛路记 reason（feat_web_diag_decision_coverage）：
            // 此前 reduced/animationend/镜像兜底三路同锚不可分辨。
            diag::log(
                "SPLASH",
                &format!("phase timeline t={} reason=reduced", t as i64),
            );
            return;
        }
        spawn(async move {
            // 时间线主通道 = 呼吸动画 animationend；镜像兜底 =
            // getTiming 名义终点 +60ms（与外壳时代同构：动画被
            // 掐断/未起时镜像保证退出门不永挂）。回送带路标
            // （anim/mirror/noel），记行 reason 分项。
            let mut eval = document::eval(
                r##"const el = document.querySelector('.mn-splash-breath-logo');
                    if (!el) { dioxus.send('noel:' + performance.now()); } else {
                      let sent = false;
                      const send = (via) => { if (!sent) { sent = true; dioxus.send(via + ':' + performance.now()); } };
                      el.addEventListener('animationend', () => send('anim'));
                      let endMs = 1500;
                      const anims = el.getAnimations ? el.getAnimations() : [];
                      if (anims && anims[0] && anims[0].effect && anims[0].effect.getTiming) {
                        const tm = anims[0].effect.getTiming();
                        endMs = (tm.delay || 0) + (tm.duration || 0);
                      }
                      const t0 = performance.now();
                      setTimeout(() => send('mirror'), Math.max(0, endMs - (performance.now() - t0)) + 60);
                    }"##,
            );
            if let Ok(s) = eval.recv::<String>().await {
                let (via, t) = match s.split_once(':') {
                    Some((v, n)) => (v.to_string(), n.parse::<f64>().unwrap_or(0.0)),
                    None => ("unknown".to_string(), s.parse::<f64>().unwrap_or(0.0)),
                };
                timeline_at.set(Some(t));
                diag::log(
                    "SPLASH",
                    &format!("phase timeline t={} reason={via}", t as i64),
                );
            }
        });
    });

    // 就绪记行（boot_ready 置位拍）。
    use_effect(move || {
        if *ready.read() && data_at.read().is_none() && !*skipped.read() {
            let t = perf_now();
            data_at.set(Some(t));
            diag::log("SPLASH", &format!("phase data t={}", t as i64));
        }
    });

    // 退出门：动效结束 ∧ 就绪 → 同拍翻页（on_exit_start 令
    // App 挂载首页、派生翻根色并 claim）+ 本层淡出，淡出毕
    // 卸载（on_done）并记 end（theme 面读 DOM 实值）。
    use_effect(move || {
        let d = *data_at.read();
        let tl = *timeline_at.read();
        if let (Some(dv), Some(tv)) = (d, tl) {
            if !*exited.read() {
                exited.set(true);
                diag::log(
                    "SPLASH",
                    &format!(
                        "phase exit t={} data={} timeline={} theme=absent",
                        perf_now() as i64,
                        dv as i64,
                        tv as i64
                    ),
                );
                on_exit_start.call(());
                fading.set(true);
                let fade = if *skipped.read() || reduced_motion() {
                    0
                } else {
                    260
                };
                spawn(async move {
                    sleep_ms(fade).await;
                    diag::log(
                        "SPLASH",
                        &format!(
                            "phase end t={} theme={}",
                            perf_now() as i64,
                            theme_state()
                        ),
                    );
                    on_done.call(());
                });
            }
        }
    });

    rsx! {
        div {
            id: "mn-splash",
            class: if *fading.read() { "mn-splash-leaving" } else { "" },
            "aria-hidden": "true",
            dangerous_inner_html: SPLASH_SVG_HTML,
        }
    }
}

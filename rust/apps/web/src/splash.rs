//! 开屏页（Dioxus 页面）：首页前的正式页面状态，形态照
//! Rust Web 既有页面惯例（fix_web_splash_single_file 收拢，
//! 2026-12-02）——组件 .rs 管组件/时序/常量、样式归全局
//! 样式表开屏分节（styles/splash.css，不内联）、根交接走
//! 共用单点 apply_root_bg。本文件即开屏的单一事实源：标
//! 记结构（SplashPage）、开屏根色常量（SPLASH_COLOR_*，
//! 单色单源）、开屏 SVG（SPLASH_SVG_HTML，文末：只承载
//! 脸/标语前景）、开屏期根手（apply_root_splash）全在此
//! 一处；原 splash_art.rs 已并入本文件删除。
//!
//! 根色结构（fix_web_splash_single_color 改判，用户
//! 2026-12-02 拍板）：开屏根页面色 = **单色**——与其它页
//! 面同一种东西：html/body 持有的一个 background-color，
//! 开屏期取开屏的值（浅 #1462C4 / 深 #131315，用户点选
//! 渐变下端深蓝、深色同口径取深端）。此前两代形态均已
//! 排除：① body 两层叠（平色 + CSS 渐变图像层，盒外露
//! 平色 =「两个底色」）；② 场并入 SVG 单件 + 根清零
//! （fixed 层够不到 Safari 上下 chrome 区、根无色可传
//! 播 → 实心白栏）。本形态下背板根段（gen-index 产出）
//! body 先持单色（html 不指定 background、传播门开、
//! color 向 canvas 传播涂满含 chrome 区），应用挂载后
//! App 派生 effect 调 apply_root_splash 以同一只手写同
//! 一单色（与 apply_root_bg 同口径），SVG 退回只承载
//! fg（场底矩形/场渐变 defs 已删、logo 自身渐变是图标
//! 本体保留）；静态背板 = 同一 SVG 的生成器同源片段
//! （index #mn-splash-static，gen-index --check 全等
//! 锁），挂载同拍摘除；进首页同拍派生翻根色
//! （apply_root_bg 单点交接）。
//!
//! 时序逐值保留外壳时代定案：呼吸 = 500ms 静止 + 1s progress
//! （styles/splash.css），退出 = 动效结束 ∧ 数据就绪（App 的
//! boot_ready：持久状态加载 effect 收尾置位，含失败结局），
//! 退出拍 260ms ease-out 淡出后卸载；减动效即时退。节奏改
//! 判（opt_web_splash_pacing，2026-12-02）：呼吸与驻留门
//! 自**背板首帧**起算——背板静态件同参同播呼吸（gen-index
//! 静态 CSS），片段后锚点脚本记 __mnSplashT0；本页挂载时
//! 按已过时长位移自身动画延迟、相位接续背板，驻留不再叠
//! 加挂载耗时（此前背板期静止 + 挂载后从零重跑 1500ms、
//! 用户实报「图标看着没动效」与节奏拖沓同源于此）。Diag
//! SPLASH 相位行由本页直接记（show/data/timeline/exit/end，
//! 与外壳时代 drain 折叠的行式同格），并带 theme 面状态：
//! 开屏期 theme-color meta 缺席（absent，根单色由画布
//! 传播承载）、claim 落地后为 claimed。?rescue=1 时跳过开屏
//! （phase skip，与外壳时代同义：救援面板本身在外壳层）。

use dioxus::prelude::*;
use wasm_bindgen::JsCast;

use crate::diag;

/// 开屏根页面色（浅）：单色 #1462C4（用户 2026-12-02
/// 点选：原渐变端点中的下端深蓝，字面一色、无第二色）。
/// 定性（fix_web_splash_single_color）：本常量即开屏相
/// 位根页面色之值，与其它页面的根页面色同一种东西——
/// 由 html/body 以 background-color 持有：背板根段
/// （gen-index 读本常量派生、@media 深浅分工）先行持
/// 色，应用期 apply_root_splash 同值直写。本常量为唯
/// 一事实源（生成器 --check 对账根段取值逐值同）。
pub const SPLASH_COLOR_LIGHT: &str = "#1462C4";

/// 开屏根页面色（深）：单色 #131315（同口径取原深色
/// 渐变的深端点；浅色由用户点选、深色同口径推定，待
/// 用户目检可翻——翻值只改本常量一处）。
pub const SPLASH_COLOR_DARK: &str = "#131315";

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
          var lastDy = null;
          var applyFgMode = function () {
            var art = document.querySelector('#mn-splash-static .mn-splash-art, #mn-splash .mn-splash-art');
            var box = art ? art.getBoundingClientRect() : null;
            var vw = box ? box.width : window.innerWidth, vh = box ? box.height : window.innerHeight;
            if (!vw || !vh) return;
            var logo = document.getElementById('mn-splash-fg-logo');
            var tag = document.getElementById('mn-splash-fg-tag');
            if (!logo || !tag) return;
            var s = Math.max(vw / 1179, vh / 2556);
            // 呼吸承载精修（fix_web_splash_anim_root）：呼吸
            // 挂在两件 svg 元素本体，缩放中心/标语纵移的精
            // 确值随 slice（与 fg 重锚）走——窄屏 = slice 映
            // 射的 logo 中心 + 23.004·s；宽视口 fg 后 = 锚
            // 点 (0.5vw, 0.35vh) + 23.004·f（f 为封顶缩放、
            // 组上 scale(k) 与元素纵移同帧叠加）。标语动态
            // 关键帧仅在 dy 变化 >0.5px 时改写（改名/改帧
            // 会重启该动画、防 resize 抖动反复重启）。
            var refineBreath = function (wide, f) {
              var artLogo = document.querySelector('#mn-splash-static .mn-splash-art-logo, #mn-splash .mn-splash-art-logo');
              var artTag = document.querySelector('#mn-splash-static .mn-splash-art-tag, #mn-splash .mn-splash-art-tag');
              if (!artLogo || !artTag) return;
              var oy = wide ? 0.35 * vh : vh / 2 + (1113.5 - 1278) * s;
              var dy = -23.004 * (wide ? f : s);
              artLogo.style.transformOrigin = (vw / 2).toFixed(2) + 'px ' + oy.toFixed(2) + 'px';
              if (lastDy === null || Math.abs(dy - lastDy) > 0.5) {
                lastDy = dy;
                var st = document.getElementById('mn-splash-dyn');
                if (!st) { st = document.createElement('style'); st.id = 'mn-splash-dyn'; document.head.appendChild(st); }
                st.textContent = '@keyframes mnSplashBreathTagDyn { 0% { transform: translateY(0px); animation-timing-function: cubic-bezier(0.4, 0, 0.2, 1); } 46% { transform: translateY(' + dy.toFixed(3) + 'px); animation-timing-function: cubic-bezier(0.4, 0, 0.2, 1); } 100% { transform: translateY(0px); } }';
                artTag.style.animationName = 'mnSplashBreathTagDyn';
              }
            };
            if (vw / vh <= 0.62) {
              logo.removeAttribute('transform');
              tag.removeAttribute('transform');
              refineBreath(false, 0);
              return;
            }
            var f = Math.min(s, Math.min(0.72, vw / 1200));
            var k = f / s;
            var ox = (vw - 1179 * s) / 2, oy = (vh - 2556 * s) / 2;
            function wrap(el2, cx, cy, fx, fy) {
              var tx = (fx * vw - ox) / s, ty = (fy * vh - oy) / s;
              el2.setAttribute('transform', 'translate(' + tx.toFixed(2) + ' ' + ty.toFixed(2) + ') scale(' + k.toFixed(5) + ') translate(' + (-cx) + ' ' + (-cy) + ')');
            }
            wrap(logo, 589.5, 1113.5, 0.5, 0.35);
            wrap(tag, 589, 1640, 0.5, 0.69);
            refineBreath(true, f);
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
/// 卸载前 phase 已翻 ≥1、apply_root_bg 同拍收走开屏根色）。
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
    // 背板首帧锚（performance.now 同钟）：挂载时自
    // __mnSplashT0 回算（anchor = now − elapsed），供
    // exit 拍 pace 节奏记账（dwell/purewait/lag）。
    let mut anchor_at = use_signal(|| Option::<f64>::None);
    // 静态背板保留（2026-12-24 开屏衔接排查）：背板件
    // 在场时本页不重渲染同件、不摘除——换件重播呼吸是
    // 挂载拍跳帧源（新件首帧 scale=1、位移 delay 后才
    // 接续相位）。静态件动画自首帧连续，退出淡出后移除；
    // 背板缺席（旧缓存）回落本页渲染旧路。
    let keep_static = use_signal(|| {
        web_sys::window()
            .and_then(|w| w.document())
            .map(|d| d.get_element_by_id("mn-splash-static").is_some())
            .unwrap_or(false)
    });
    let mut exited = use_signal(|| false);
    let mut fading = use_signal(|| false);
    let mut skipped = use_signal(|| false);

    // 卸载清理：fg 监听同步摘除（见 sync_splash_cleanup）。
    use_drop(move || {
        sync_splash_cleanup();
    });

    // 挂载单拍：静态背板件摘除 / skip 判定 / show 记行 /
    // fg 规则 / 时间线驱动。静态件（index #mn-splash-
    // static）与本页 SVG 逐字节同件同值：挂载同拍摘除、
    // 视觉无缝（本页件已在同帧渲染于其上）。
    use_effect(move || {
        // 动效门硬截止（卡开屏根治）：animationend/镜像 eval
        // 任一不回（后台节流、eval 通道失效）时 timeline 永
        // 不置位、退出门永不开。挂载 +2.5s 无条件收敛。
        spawn(async move {
            sleep_ms(2500).await;
            if timeline_at.peek().is_none() {
                let t = perf_now();
                timeline_at.set(Some(t));
                diag::trace(
                    "SPLASH",
                    &format!("phase timeline t={} reason=deadline", t as i64),
                );
            }
        });
        if !*keep_static.peek() {
            let _ = document::eval(
                "var n = document.getElementById('mn-splash-static'); if (n) n.remove();",
            );
        }
        if rescue_requested() {
            let _ = document::eval(
                "var n = document.getElementById('mn-splash-static'); if (n) n.remove();",
            );
            skipped.set(true);
            diag::trace(
                "SPLASH",
                &format!("phase skip t={} r=rescue", perf_now() as i64),
            );
            data_at.set(Some(perf_now()));
            timeline_at.set(Some(perf_now()));
            return;
        }
        diag::trace(
            "SPLASH",
            &format!("phase show t={} theme=absent", perf_now() as i64),
        );
        install_fg_mode();
        if reduced_motion() {
            let t = perf_now();
            timeline_at.set(Some(t));
            // timeline 收敛路记 reason（feat_web_diag_decision_coverage）：
            // 此前 reduced/animationend/镜像兜底三路同锚不可分辨。
            diag::trace(
                "SPLASH",
                &format!("phase timeline t={} reason=reduced", t as i64),
            );
            return;
        }
        // 锚点对齐（opt_web_splash_pacing）：eval 创建即同步
        // 执行——按背板已过时长位移本页呼吸的 animation-
        // delay（500 − elapsed，可为负），相位与背板动画接
        // 续、驻留门自背板首帧起算。锚缺失（旧缓存 index）
        // → elapsed=0、不位移、回落挂载起算（改前行为）。
        let mut anchor_eval = document::eval(
            r##"var t0 = (typeof window.__mnSplashT0 === 'number') ? window.__mnSplashT0 : -1;
                var elapsed = t0 >= 0 ? Math.max(0, performance.now() - t0) : 0;
                if (elapsed > 0 && !document.getElementById('mn-splash-static')) {
                  var d = (500 - elapsed) + 'ms';
                  document.querySelectorAll('.mn-splash-art-logo, .mn-splash-art-tag').forEach(function (el) { el.style.animationDelay = d; });
                }
                dioxus.send(elapsed);"##,
        );
        spawn(async move {
            let elapsed = anchor_eval.recv::<f64>().await.unwrap_or(0.0);
            anchor_at.set(Some(perf_now() - elapsed));
            // 动画承载记行（红线 8 决策点）：位移接续的实
            // 测 elapsed 与写入 delay——真机 Diag 凭此行判
            // 读「背板起跑 → 应用接续」的相位账（承载 =
            // svg 元素本体 art-logo/art-tag）。
            diag::trace(
                "SPLASH",
                &format!(
                    "phase anim t={} elapsed={} delay={}",
                    perf_now() as i64,
                    elapsed as i64,
                    (500.0 - elapsed) as i64
                ),
            );
            if elapsed >= 1500.0 {
                // 呼吸整拍（500 静止 + 1000 progress）已在背
                // 板期走完：驻留门即刻满足、不再重播。收敛路
                // = 动画在背板期完成，reason 归 anim（分类集
                // {reduced|anim|mirror|noel} 不扩，feat_web_
                // diag_decision_coverage 合流口径）。
                let t = perf_now();
                timeline_at.set(Some(t));
                diag::trace(
                    "SPLASH",
                    &format!("phase timeline t={} reason=anim", t as i64),
                );
                return;
            }
            // 时间线主通道 = 呼吸动画 animationend（位移后在
            // 锚 +1500 拍响）；镜像兜底 = getTiming 名义终点
            // +60ms（与外壳时代同构：动画被掐断/未起时镜像
            // 保证退出门不永挂）；动画已 finished（位移过冲
            // /后台节流）→ 快路即刻回送。回送带路标（anim/
            // mirror/noel），记行 reason 分项（合流口径）。
            let mut eval = document::eval(
                r##"const el = document.querySelector('.mn-splash-art-logo');
                    if (!el) { dioxus.send('noel:' + performance.now()); } else {
                      let sent = false;
                      const send = (via) => { if (!sent) { sent = true; dioxus.send(via + ':' + performance.now()); } };
                      const anims0 = el.getAnimations ? el.getAnimations() : [];
                      if (anims0 && anims0[0] && anims0[0].playState === 'finished') { send('anim'); }
                      else {
                        el.addEventListener('animationend', () => send('anim'));
                        let endMs = 1500;
                        const anims = el.getAnimations ? el.getAnimations() : [];
                        if (anims && anims[0] && anims[0].effect && anims[0].effect.getTiming) {
                          const tm = anims[0].effect.getTiming();
                          endMs = (tm.delay || 0) + (tm.duration || 0);
                        }
                        const t0 = performance.now();
                        setTimeout(() => send('mirror'), Math.max(0, endMs - (performance.now() - t0)) + 60);
                      }
                    }"##,
            );
            if let Ok(s) = eval.recv::<String>().await {
                let (via, t) = match s.split_once(':') {
                    Some((v, n)) => (v.to_string(), n.parse::<f64>().unwrap_or(0.0)),
                    None => ("unknown".to_string(), s.parse::<f64>().unwrap_or(0.0)),
                };
                timeline_at.set(Some(t));
                diag::trace(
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
            diag::trace("SPLASH", &format!("phase data t={}", t as i64));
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
                diag::trace(
                    "SPLASH",
                    &format!(
                        "phase exit t={} data={} timeline={} theme=absent",
                        perf_now() as i64,
                        dv as i64,
                        tv as i64
                    ),
                );
                // 节奏记账（opt_web_splash_pacing）：dwell =
                // 退出 − 背板锚（品牌总驻留）；purewait = 就
                // 绪后被驻留门压住的时长（timeline 晚于 data
                // 的部分，data 更晚则 0——此时退出由就绪门
                // 定）；lag = 双门齐备 → 退出拍的调度滞后。
                // 锚缺失（救援/减动效/旧缓存）不记本行。
                if let Some(a) = *anchor_at.read() {
                    let now = perf_now();
                    diag::trace(
                        "SPLASH",
                        &format!(
                            "phase pace t={} anchor={} dwell={} purewait={} lag={}",
                            now as i64,
                            a as i64,
                            (now - a) as i64,
                            (tv - dv).max(0.0) as i64,
                            (now - dv.max(tv)) as i64
                        ),
                    );
                }
                on_exit_start.call(());
                fading.set(true);
                if *keep_static.peek() {
                    let _ = document::eval(
                        "var n = document.getElementById('mn-splash-static'); if (n) n.classList.add('mn-splash-leaving');",
                    );
                }
                let fade = if *skipped.read() || reduced_motion() {
                    0
                } else {
                    260
                };
                spawn(async move {
                    sleep_ms(fade).await;
                    diag::trace(
                        "SPLASH",
                        &format!(
                            "phase end t={} theme={}",
                            perf_now() as i64,
                            theme_state()
                        ),
                    );
                    let _ = document::eval(
                        "var n = document.getElementById('mn-splash-static'); if (n) n.remove();",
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
            dangerous_inner_html: if *keep_static.read() { "" } else { SPLASH_SVG_HTML },
        }
    }
}

/// 开屏期根手（apply_root_bg 体系里开屏相位的那一态、
/// 同一只手）：开屏相位的根页面色之值 = 开屏单色常量
/// （SPLASH_COLOR_*，按当前 scheme 取浅/深）——与
/// apply_root_bg 的单值色路径同口径：html/body 内联
/// background-color 直写单色 + background-image:none
/// （根上无图像层、字面一层一色）+ --mn-root-bg/
/// --mn-root-rgb 镜像同值。背板根段在 WASM 未到时已
/// 以同值持色（body 规则、传播涂满画布），本函数是同
/// 一只手在应用期的同值重申——两相位根色逐值恒等、无
/// 交接跳变。theme-color 在此态**不**分发（沿既有结
/// 构：开屏期 meta 缺席、根色由画布传播承载；进首页
/// 派生翻 apply_root_bg 时同拍 claim 并整套接替根层，
/// 交接拍既有口径不变、无独立清理步）。开屏专属形态
/// 归开屏文件（fix_web_splash_single_file 自 main.rs
/// 迁入），main.rs 派生 effect 只留调用点。此前两代形
/// 态（body 两层叠 / 根双清零）均已退役，见文件头改判
/// 注（fix_web_splash_single_color）。
pub(crate) fn apply_root_splash() {
    let Some(w) = web_sys::window() else { return };
    let Some(d) = w.document() else { return };
    let Some(el) = d.document_element() else { return };
    let Ok(html) = el.dyn_into::<web_sys::HtmlElement>() else {
        return;
    };
    let color = if crate::scheme_is_dark() {
        SPLASH_COLOR_DARK
    } else {
        SPLASH_COLOR_LIGHT
    };
    let style = html.style();
    // 与 apply_root_bg 单值路径同口径：先压图像层（根上
    // 字面一层），再双写单色 + 镜像同值。
    crate::root_err(
        style.set_property("background-image", "none"),
        "set html background-image",
        "none",
    );
    crate::root_err(
        style.set_property("background-color", color),
        "set html background-color",
        color,
    );
    crate::root_err(style.set_property("--mn-root-bg", color), "set --mn-root-bg", color);
    match crate::color_to_rgb_triplet(color) {
        Some(t) => {
            crate::root_err(style.set_property("--mn-root-rgb", &t), "set --mn-root-rgb", &t);
        }
        None => {
            crate::root_err(style.remove_property("--mn-root-rgb"), "remove --mn-root-rgb", "");
        }
    }
    if let Some(bs) = d.body().map(|b| b.style()) {
        crate::root_err(
            bs.set_property("background-image", "none"),
            "set body background-image",
            "none",
        );
        crate::root_err(
            bs.set_property("background-color", color),
            "set body background-color",
            color,
        );
    }
}

/// 开屏 SVG（只承载 fg：logo + 标语，viewBox 1179×2556）：
/// 自原生矢量源生成的常量，原 splash_art.rs 并入本文件后
/// 在此单源持有；defs 只剩 logo 自身渐变（mn-splash-
/// logo-l/d，图标本体）+ logo 基路径/裁剪，其后脸/标语。
/// 场已整体退出本件（fix_web_splash_single_color：场底
/// 矩形与场渐变 defs 删除——根页面色改由 html/body 的
/// background-color 单色持有，见文件头改判注；本件内
/// 不得再有场形态（field 类），§53 负锁守）。
/// 呈现由 SplashPage 以 dangerous_inner_html 注入，fg 多
/// 端规则按画布锚点重锚（见 install_fg_mode）。生成器
/// face::build_fragment 与本常量逐字节同源（gen-index
/// --check 全等锁），静态背板即此件。
pub const SPLASH_SVG_HTML: &str = r####"<svg class="mn-splash-art mn-splash-art-logo" viewBox="0 0 1179 2556" preserveAspectRatio="xMidYMid slice" aria-hidden="true" focusable="false"><defs><linearGradient id="mn-splash-logo-l" gradientUnits="userSpaceOnUse" x1="746.271" y1="1212.86" x2="431.563" y2="1013.401"><stop offset="0" stop-color="#2076D9"/><stop offset="0.0625" stop-color="#054BDA"/><stop offset="0.125" stop-color="#024CDD"/><stop offset="0.1875" stop-color="#0554E1"/><stop offset="0.25" stop-color="#055AE4"/><stop offset="0.3125" stop-color="#0762E7"/><stop offset="0.375" stop-color="#0C6AEA"/><stop offset="0.4375" stop-color="#0E71EC"/><stop offset="0.5" stop-color="#147AF0"/><stop offset="0.5625" stop-color="#1A83F3"/><stop offset="0.625" stop-color="#1F8CF5"/><stop offset="0.6875" stop-color="#2595F7"/><stop offset="0.75" stop-color="#2A9DF9"/><stop offset="0.8125" stop-color="#2EA5FA"/><stop offset="0.875" stop-color="#32ADFB"/><stop offset="0.9375" stop-color="#33AAF7"/><stop offset="1" stop-color="#247CE0"/></linearGradient><linearGradient id="mn-splash-logo-d" gradientUnits="userSpaceOnUse" x1="590.086" y1="1248.581" x2="588.909" y2="977.414"><stop offset="0" stop-color="#1B1B1D"/><stop offset="0.0625" stop-color="#1B1B1D"/><stop offset="0.125" stop-color="#1C1C1E"/><stop offset="0.1875" stop-color="#1E1E20"/><stop offset="0.25" stop-color="#1F1F21"/><stop offset="0.3125" stop-color="#212123"/><stop offset="0.375" stop-color="#232325"/><stop offset="0.4375" stop-color="#252527"/><stop offset="0.5" stop-color="#272729"/><stop offset="0.5625" stop-color="#29292B"/><stop offset="0.625" stop-color="#2B2B2D"/><stop offset="0.6875" stop-color="#2E2E2F"/><stop offset="0.75" stop-color="#303032"/><stop offset="0.8125" stop-color="#323234"/><stop offset="0.875" stop-color="#353537"/><stop offset="0.9375" stop-color="#373739"/><stop offset="1" stop-color="#39393B"/></linearGradient><path id="mn-splash-logo-base" d="M725.09 1113.5 L725.08 1139.72 L725.07 1144.41 L725.01 1154.45 L724.92 1161.76 L724.88 1163.87 L724.73 1169.5 L724.55 1174.4 L724.41 1177.36 L724.25 1180.12 L724.07 1182.72 L723.77 1186.36 L723.44 1189.72 L723.32 1190.79 L722.93 1193.87 L722.65 1195.81 L722.2 1198.59 L722.04 1199.48 L721.71 1201.22 L721.36 1202.9 L720.99 1204.52 L720.8 1205.31 L720.2 1207.61 L719.78 1209.09 L719.34 1210.52 L718.65 1212.59 L718.16 1213.92 L717.66 1215.21 L717.4 1215.84 L716.86 1217.08 L716.31 1218.28 L716.03 1218.87 L715.45 1220.03 L714.85 1221.15 L714.23 1222.25 L713.59 1223.31 L712.93 1224.35 L712.25 1225.36 L711.54 1226.34 L710.82 1227.3 L710.08 1228.23 L709.7 1228.69 L708.92 1229.58 L708.12 1230.45 L706.87 1231.71 L706.45 1232.12 L705.58 1232.92 L704.69 1233.7 L703.77 1234.45 L703.3 1234.82 L701.85 1235.9 L701.36 1236.25 L700.35 1236.93 L699.31 1237.59 L698.25 1238.23 L697.15 1238.85 L696.03 1239.45 L694.87 1240.03 L693.68 1240.59 L691.84 1241.4 L691.21 1241.66 L689.92 1242.16 L688.59 1242.65 L686.52 1243.34 L685.09 1243.78 L683.61 1244.2 L681.31 1244.8 L680.52 1244.99 L678.9 1245.36 L677.22 1245.71 L675.48 1246.04 L674.59 1246.2 L671.81 1246.65 L669.87 1246.93 L666.79 1247.32 L665.72 1247.44 L662.36 1247.77 L658.72 1248.07 L656.12 1248.25 L653.36 1248.41 L650.4 1248.55 L645.5 1248.73 L639.87 1248.88 L637.76 1248.92 L630.45 1249.01 L620.41 1249.07 L615.72 1249.08 L589.5 1249.09 L563.28 1249.08 L558.59 1249.07 L548.55 1249.01 L541.24 1248.92 L539.13 1248.88 L533.5 1248.73 L528.6 1248.55 L525.64 1248.41 L522.88 1248.25 L520.28 1248.07 L516.64 1247.77 L513.28 1247.44 L512.21 1247.32 L509.13 1246.93 L507.19 1246.65 L504.41 1246.2 L503.52 1246.04 L501.78 1245.71 L500.1 1245.36 L498.48 1244.99 L497.69 1244.8 L495.39 1244.2 L493.91 1243.78 L492.48 1243.34 L490.41 1242.65 L489.08 1242.16 L487.79 1241.66 L487.16 1241.4 L485.92 1240.86 L484.72 1240.31 L484.13 1240.03 L482.97 1239.45 L481.85 1238.85 L480.75 1238.23 L479.69 1237.59 L478.65 1236.93 L477.64 1236.25 L476.66 1235.54 L475.7 1234.82 L474.77 1234.08 L474.31 1233.7 L473.42 1232.92 L472.55 1232.12 L471.29 1230.87 L470.88 1230.45 L470.08 1229.58 L469.3 1228.69 L468.55 1227.77 L468.18 1227.3 L467.1 1225.85 L466.75 1225.36 L466.07 1224.35 L465.41 1223.31 L464.77 1222.25 L464.15 1221.15 L463.55 1220.03 L462.97 1218.87 L462.41 1217.68 L461.6 1215.84 L461.34 1215.21 L460.84 1213.92 L460.35 1212.59 L459.66 1210.52 L459.22 1209.09 L458.8 1207.61 L458.2 1205.31 L458.01 1204.52 L457.64 1202.9 L457.29 1201.22 L456.96 1199.48 L456.8 1198.59 L456.35 1195.81 L456.07 1193.87 L455.68 1190.79 L455.56 1189.72 L455.23 1186.36 L454.93 1182.72 L454.75 1180.12 L454.59 1177.36 L454.45 1174.4 L454.27 1169.5 L454.12 1163.87 L454.08 1161.76 L453.99 1154.45 L453.93 1144.41 L453.92 1139.72 L453.91 1113.5 L453.92 1087.28 L453.93 1082.59 L453.99 1072.55 L454.08 1065.24 L454.12 1063.13 L454.27 1057.5 L454.45 1052.6 L454.59 1049.64 L454.75 1046.88 L454.93 1044.28 L455.23 1040.64 L455.56 1037.28 L455.68 1036.21 L456.07 1033.13 L456.35 1031.19 L456.8 1028.41 L456.96 1027.52 L457.29 1025.78 L457.64 1024.1 L458.01 1022.48 L458.2 1021.69 L458.8 1019.39 L459.22 1017.91 L459.66 1016.48 L460.35 1014.41 L460.84 1013.08 L461.34 1011.79 L461.6 1011.16 L462.14 1009.92 L462.69 1008.72 L462.97 1008.13 L463.55 1006.97 L464.15 1005.85 L464.77 1004.75 L465.41 1003.69 L466.07 1002.65 L466.75 1001.64 L467.46 1000.66 L468.18 999.7 L468.92 998.77 L469.3 998.31 L470.08 997.42 L470.88 996.55 L472.13 995.29 L472.55 994.88 L473.42 994.08 L474.31 993.3 L475.23 992.55 L475.7 992.18 L477.15 991.1 L477.64 990.75 L478.65 990.07 L479.69 989.41 L480.75 988.77 L481.85 988.15 L482.97 987.55 L484.13 986.97 L485.32 986.41 L487.16 985.6 L487.79 985.34 L489.08 984.84 L490.41 984.35 L492.48 983.66 L493.91 983.22 L495.39 982.8 L497.69 982.2 L498.48 982.01 L500.1 981.64 L501.78 981.29 L503.52 980.96 L504.41 980.8 L507.19 980.35 L509.13 980.07 L512.21 979.68 L513.28 979.56 L516.64 979.23 L520.28 978.93 L522.88 978.75 L525.64 978.59 L528.6 978.45 L533.5 978.27 L539.13 978.12 L541.24 978.08 L548.55 977.99 L558.59 977.93 L563.28 977.92 L589.5 977.91 L615.72 977.92 L620.41 977.93 L630.45 977.99 L637.76 978.08 L639.87 978.12 L645.5 978.27 L650.4 978.45 L653.36 978.59 L656.12 978.75 L658.72 978.93 L662.36 979.23 L665.72 979.56 L666.79 979.68 L669.87 980.07 L671.81 980.35 L674.59 980.8 L675.48 980.96 L677.22 981.29 L678.9 981.64 L680.52 982.01 L681.31 982.2 L683.61 982.8 L685.09 983.22 L686.52 983.66 L688.59 984.35 L689.92 984.84 L691.21 985.34 L691.84 985.6 L693.08 986.14 L694.28 986.69 L694.87 986.97 L696.03 987.55 L697.15 988.15 L698.25 988.77 L699.31 989.41 L700.35 990.07 L701.36 990.75 L702.34 991.46 L703.3 992.18 L704.23 992.92 L704.69 993.3 L705.58 994.08 L706.45 994.88 L707.71 996.13 L708.12 996.55 L708.92 997.42 L709.7 998.31 L710.45 999.23 L710.82 999.7 L711.9 1001.15 L712.25 1001.64 L712.93 1002.65 L713.59 1003.69 L714.23 1004.75 L714.85 1005.85 L715.45 1006.97 L716.03 1008.13 L716.59 1009.32 L717.4 1011.16 L717.66 1011.79 L718.16 1013.08 L718.65 1014.41 L719.34 1016.48 L719.78 1017.91 L720.2 1019.39 L720.8 1021.69 L720.99 1022.48 L721.36 1024.1 L721.71 1025.78 L722.04 1027.52 L722.2 1028.41 L722.65 1031.19 L722.93 1033.13 L723.32 1036.21 L723.44 1037.28 L723.77 1040.64 L724.07 1044.28 L724.25 1046.88 L724.41 1049.64 L724.55 1052.6 L724.73 1057.5 L724.88 1063.13 L724.92 1065.24 L725.01 1072.55 L725.07 1082.59 L725.08 1087.28 L725.08 1093.71Z"/><clipPath id="mn-splash-logo-clip"><use href="#mn-splash-logo-base"/></clipPath></defs><g id="mn-splash-fg-logo"><g clip-path="url(#mn-splash-logo-clip)"><g transform="translate(589.5 1113.5)"><g transform="translate(-589.5 -1113.5)"><use class="mn-splash-logo-l" href="#mn-splash-logo-base" fill="url(#mn-splash-logo-l)"/><use class="mn-splash-logo-d" href="#mn-splash-logo-base" fill="url(#mn-splash-logo-d)"/><path d="M5305 6009 c-456 -17 -925 -86 -1435 -210 -250 -61 -352 -91 -433 -128 -34 -16 -98 -36 -141 -45 -44 -9 -100 -26 -125 -37 -25 -11 -79 -29 -119 -40 -41 -10 -95 -30 -120 -43 -26 -14 -70 -29 -97 -35 -48 -9 -110 -34 -165 -66 -14 -8 -34 -15 -45 -15 -10 0 -53 -15 -95 -34 -41 -18 -108 -46 -149 -62 -72 -28 -101 -46 -101 -64 0 -10 121 30 185 62 22 11 70 28 107 39 36 10 81 27 100 38 18 11 61 27 94 36 34 8 99 31 145 49 46 19 102 38 124 42 22 4 60 16 85 26 24 11 87 30 140 44 52 13 118 33 145 43 28 11 95 27 150 36 55 9 161 31 235 50 771 192 1557 259 2105 180 486 -71 755 -260 755 -532 0 -171 -150 -409 -387 -614 -164 -141 -312 -248 -782 -562 -676 -452 -923 -645 -1163 -911 -213 -237 -324 -452 -354 -691 -8 -66 12 -193 42 -275 169 -448 742 -712 1679 -771 451 -28 1030 26 1580 147 468 104 1004 272 1407 441 163 68 538 257 571 287 31 29 33 39 11 60 -21 21 -56 20 -112 -4 -64 -26 -451 -173 -587 -222 -137 -49 -485 -154 -670 -203 -608 -158 -1284 -255 -1785 -255 -394 0 -777 42 -1047 115 -307 84 -481 174 -630 328 -110 113 -153 217 -153 366 1 363 278 687 1045 1223 83 57 267 185 410 283 296 203 453 317 575 418 297 247 484 495 535 709 59 251 -70 479 -350 620 -194 98 -475 162 -764 174 -70 3 -151 6 -181 7 -30 1 -136 -1 -235 -4z" transform="matrix(0.026481400000000002 0.0 0.0 -0.026481400000000002 453.915 1249.0845359999998)" fill="#FFFFFF" opacity="0.12"/><path d="M5120 5999 c-453 -38 -868 -109 -1341 -228 -222 -56 -349 -100 -349 -122 0 -5 -13 -9 -29 -9 -40 0 -171 -30 -205 -47 -20 -10 -25 -18 -18 -25 15 -15 114 5 212 42 41 15 113 33 160 39 47 6 139 25 205 42 301 76 717 150 1095 194 78 10 263 19 435 22 236 4 335 2 462 -11 372 -37 616 -119 767 -257 89 -82 130 -164 135 -270 11 -252 -197 -524 -654 -856 -60 -44 -292 -201 -515 -350 -403 -269 -677 -466 -862 -622 -184 -154 -367 -350 -466 -498 -152 -225 -213 -474 -166 -673 35 -152 146 -321 279 -429 281 -226 716 -362 1309 -411 164 -14 624 -14 766 0 170 16 428 48 567 70 533 86 1259 296 1778 516 171 73 464 219 531 264 48 34 57 62 24 80 -23 13 -42 8 -175 -43 -49 -19 -191 -73 -315 -120 -744 -280 -1536 -459 -2295 -517 -77 -6 -239 -11 -360 -11 -462 0 -806 43 -1134 141 -324 98 -552 255 -641 443 -50 103 -65 192 -50 293 34 246 184 472 485 731 207 179 374 303 820 608 551 377 728 512 912 694 131 130 221 250 284 378 66 134 88 236 71 337 -38 223 -216 399 -507 499 -114 39 -249 69 -415 93 -136 19 -636 27 -800 13z" transform="matrix(0.026481400000000002 0.0 0.0 -0.026481400000000002 453.915 1249.0845359999998)" fill="#FFFFFF" opacity="0.148"/><path d="M5390 5993 c-239 -7 -506 -33 -655 -64 -27 -5 -81 -14 -120 -19 -79 -9 -215 -37 -223 -45 -11 -11 5 -12 58 -4 164 24 226 32 330 39 63 5 178 13 255 19 255 20 596 10 844 -24 141 -20 318 -65 418 -107 98 -40 212 -116 263 -176 65 -75 93 -144 98 -239 5 -99 -6 -152 -58 -258 -92 -188 -280 -380 -605 -616 -49 -36 -279 -192 -510 -346 -596 -398 -829 -576 -1065 -813 -251 -251 -374 -449 -422 -678 -52 -251 29 -486 231 -674 270 -249 712 -394 1365 -449 210 -17 707 -7 926 20 658 79 1257 225 1885 458 270 100 636 270 755 351 59 40 77 72 40 72 -25 0 -169 -50 -435 -150 -970 -365 -2090 -572 -2878 -530 -466 24 -778 79 -1062 187 -175 66 -334 169 -431 276 -52 58 -105 158 -123 232 -15 59 -16 185 -2 247 15 66 45 147 79 213 125 247 449 547 992 922 80 55 255 175 390 268 285 197 398 279 531 386 337 272 527 530 569 772 9 51 9 83 0 133 -52 301 -350 497 -866 569 -97 14 -427 37 -469 33 -11 -1 -58 -3 -105 -5z" transform="matrix(0.026481400000000002 0.0 0.0 -0.026481400000000002 453.915 1249.0845359999998)" fill="#FFFFFF" opacity="0.307"/><path d="M5841 5941 c-11 -7 -5 -12 25 -20 21 -6 46 -11 54 -11 21 0 189 -43 275 -70 199 -64 375 -191 437 -317 28 -56 33 -79 36 -157 3 -74 0 -103 -18 -156 -81 -244 -303 -479 -737 -781 -77 -54 -268 -183 -424 -285 -543 -358 -834 -579 -1064 -809 -224 -224 -357 -431 -410 -636 -22 -84 -30 -221 -17 -291 27 -140 125 -314 235 -413 242 -220 599 -352 1152 -426 152 -21 212 -23 555 -24 406 0 505 7 895 66 627 94 1428 331 1950 576 184 87 217 108 213 136 -2 18 -8 21 -33 18 -16 -1 -73 -19 -125 -38 -906 -332 -1734 -512 -2545 -553 -390 -20 -881 23 -1206 105 -312 79 -518 182 -670 334 -117 116 -169 236 -169 386 0 233 135 485 388 723 203 191 407 346 934 710 595 411 731 515 913 698 390 393 445 737 157 996 -68 60 -221 138 -347 176 -164 48 -423 85 -454 63z" transform="matrix(0.026481400000000002 0.0 0.0 -0.026481400000000002 453.915 1249.0845359999998)" fill="#FFFFFF" opacity="0.519"/><path d="M6330 5820 c0 -5 21 -21 48 -37 74 -43 187 -138 226 -192 20 -27 46 -76 57 -108 17 -47 20 -76 17 -158 -4 -87 -9 -110 -37 -175 -90 -203 -270 -399 -583 -633 -51 -38 -280 -194 -508 -346 -420 -280 -617 -419 -790 -556 -415 -330 -660 -635 -731 -912 -42 -164 -35 -292 22 -430 168 -403 705 -649 1558 -714 220 -16 668 -7 896 20 273 32 453 60 675 106 408 85 901 229 1225 358 126 50 161 68 163 84 2 11 -4 26 -13 33 -19 16 8 22 -360 -84 -707 -204 -1267 -304 -1885 -336 -407 -21 -915 22 -1236 105 -305 80 -512 184 -665 336 -119 119 -172 243 -171 399 1 94 26 203 66 295 45 101 155 255 261 364 216 223 452 405 1090 841 456 311 644 456 815 630 202 203 297 358 336 543 29 138 -18 279 -133 399 -71 73 -95 88 -227 144 -82 34 -116 42 -116 24z" transform="matrix(0.026481400000000002 0.0 0.0 -0.026481400000000002 453.915 1249.0845359999998)" fill="#FFFFFF" opacity="0.98"/></g></g></g></g></svg><svg class="mn-splash-art mn-splash-art-tag" viewBox="0 0 1179 2556" preserveAspectRatio="xMidYMid slice" aria-hidden="true" focusable="false"><g id="mn-splash-fg-tag"><path class="mn-splash-tagline" d="M342 547H535V444H342ZM302 847H412V48L302 36ZM113 640H217V22L113 7ZM37 34Q100 44 181.5 57Q263 70 353 85.5Q443 101 530 117L538 11Q454 -5 367 -21Q280 -37 200 -51.5Q120 -66 55 -79ZM865 630 951 542Q907 511 856 481Q805 451 752 424.5Q699 398 649 374Q644 393 631.5 417.5Q619 442 608 458Q655 482 702 511Q749 540 791.5 571Q834 602 865 630ZM575 847H687V105Q687 64 694 53Q701 42 727 42Q733 42 747 42Q761 42 778 42Q795 42 809.5 42Q824 42 831 42Q849 42 857.5 56Q866 70 870 107Q874 144 876 211Q896 196 925.5 183Q955 170 978 164Q972 82 958.5 32Q945 -18 917.5 -40.5Q890 -63 841 -63Q833 -63 814.5 -63Q796 -63 775 -63Q754 -63 736 -63Q718 -63 710 -63Q657 -63 628 -48Q599 -33 587 4Q575 41 575 107Z M1288.5333333333333 829 1389.5333333333333 854Q1409.5333333333333 824 1428.0333333333333 786Q1446.5333333333333 748 1452.5333333333333 720L1346.5333333333333 693Q1340.5333333333333 721 1324.5333333333333 759Q1308.5333333333333 797 1288.5333333333333 829ZM1092.5333333333333 728H1650.5333333333333V630H1092.5333333333333ZM1407.5333333333333 127 1479.5333333333333 188Q1510.5333333333333 164 1546.0333333333333 133.5Q1581.5333333333333 103 1614.0333333333333 73Q1646.5333333333333 43 1667.5333333333333 20L1590.5333333333333 -50Q1571.5333333333333 -26 1540.0333333333333 5Q1508.5333333333333 36 1473.5333333333333 68Q1438.5333333333333 100 1407.5333333333333 127ZM1143.5333333333333 376Q1141.5333333333333 387 1135.5333333333333 404Q1129.5333333333333 421 1123.0333333333333 440.5Q1116.5333333333333 460 1110.5333333333333 473Q1125.5333333333333 476 1139.5333333333333 487Q1153.5333333333333 498 1171.5333333333333 515Q1182.5333333333333 526 1208.0333333333333 555.5Q1233.5333333333333 585 1262.5333333333333 624Q1291.5333333333333 663 1313.5333333333333 705L1411.5333333333333 659Q1366.5333333333333 595 1310.5333333333333 533Q1254.5333333333333 471 1198.5333333333333 426V424Q1198.5333333333333 424 1190.0333333333333 419Q1181.5333333333333 414 1170.5333333333333 407Q1159.5333333333333 400 1151.5333333333333 391.5Q1143.5333333333333 383 1143.5333333333333 376ZM1143.5333333333333 376 1141.5333333333333 451 1190.5333333333333 481 1451.5333333333333 493Q1451.5333333333333 473 1452.0333333333333 448Q1452.5333333333333 423 1454.5333333333333 407Q1361.5333333333333 402 1304.0333333333333 397.5Q1246.5333333333333 393 1215.0333333333333 389.5Q1183.5333333333333 386 1168.0333333333333 383Q1152.5333333333333 380 1143.5333333333333 376ZM1489.5333333333333 588 1586.5333333333333 556Q1540.5333333333333 464 1474.5333333333333 384Q1408.5333333333333 304 1330.0333333333333 239.5Q1251.5333333333333 175 1164.5333333333333 129Q1158.5333333333333 140 1146.5333333333333 157Q1134.5333333333333 174 1122.5333333333333 190Q1110.5333333333333 206 1100.5333333333333 217Q1224.5333333333333 275 1328.0333333333333 370.5Q1431.5333333333333 466 1489.5333333333333 588ZM1555.5333333333333 399 1653.5333333333333 362Q1597.5333333333333 263 1519.0333333333333 179Q1440.5333333333333 95 1347.5333333333333 27.5Q1254.5333333333333 -40 1154.5333333333333 -88Q1148.5333333333333 -76 1137.0333333333333 -58.5Q1125.5333333333333 -41 1112.5333333333333 -24Q1099.5333333333333 -7 1089.5333333333333 4Q1186.5333333333333 44 1275.0333333333333 103Q1363.5333333333333 162 1435.0333333333333 236.5Q1506.5333333333333 311 1555.5333333333333 399ZM1877.5333333333333 835H1983.5333333333333V41Q1983.5333333333333 -4 1972.5333333333333 -28Q1961.5333333333333 -52 1934.5333333333333 -65Q1906.5333333333333 -77 1862.5333333333333 -80.5Q1818.5333333333333 -84 1753.5333333333333 -84Q1750.5333333333333 -63 1740.0333333333333 -32.5Q1729.5333333333333 -2 1718.5333333333333 19Q1761.5333333333333 17 1800.5333333333333 16.5Q1839.5333333333333 16 1853.5333333333333 17Q1866.5333333333333 18 1872.0333333333333 23Q1877.5333333333333 28 1877.5333333333333 41ZM1700.5333333333333 736H1802.5333333333333V174H1700.5333333333333Z M2226.0666666666666 -129 2197.0666666666666 -56Q2260.0666666666666 -35 2293.0666666666666 1Q2326.0666666666666 37 2326.0666666666666 84L2316.0666666666666 179L2371.0666666666666 93Q2359.0666666666666 81 2344.0666666666666 76Q2329.0666666666666 71 2313.0666666666666 71Q2278.0666666666666 71 2250.5666666666666 93Q2223.0666666666666 115 2223.0666666666666 155Q2223.0666666666666 196 2250.5666666666666 218Q2278.0666666666666 240 2315.0666666666666 240Q2365.0666666666666 240 2391.0666666666666 204.5Q2417.0666666666666 169 2417.0666666666666 109Q2417.0666666666666 25 2366.0666666666666 -38Q2315.0666666666666 -101 2226.0666666666666 -129Z M3222.6 753H3829.6V660H3222.6ZM3178.6 25H3854.6V-65H3178.6ZM3268.6 584H3774.6V7H3675.6V505H3363.6V7H3268.6ZM3338.6 442H3694.6V367H3338.6ZM3336.6 302H3717.6V229H3336.6ZM3334.6 164H3696.6V90H3334.6ZM3478.6 845 3592.6 841Q3584.6 790 3573.6 736Q3562.6 682 3551.6 633.5Q3540.6 585 3529.6 549L3435.6 557Q3445.6 595 3454.1 646Q3462.6 697 3469.1 749.5Q3475.6 802 3478.6 845ZM3133.6 844 3232.6 813Q3201.6 728 3160.1 643.5Q3118.6 559 3070.1 484Q3021.6 409 2969.6 351Q2965.6 365 2955.1 385.5Q2944.6 406 2933.6 427.5Q2922.6 449 2913.6 462Q2957.6 509 2998.6 570.5Q3039.6 632 3074.1 702Q3108.6 772 3133.6 844ZM3033.6 571 3132.6 673V672V-86H3033.6Z M4445.133333333333 610V551H4726.133333333333V610ZM4445.133333333333 741V682H4726.133333333333V741ZM4342.133333333333 817H4834.133333333333V474H4342.133333333333ZM4288.133333333333 423H4871.133333333333V335H4288.133333333333ZM4263.133333333333 270H4891.133333333333V178H4263.133333333333ZM4642.133333333333 346H4750.133333333333V22Q4750.133333333333 -16 4740.633333333333 -37.5Q4731.133333333333 -59 4704.133333333333 -71Q4678.133333333333 -82 4640.133333333333 -84.5Q4602.133333333333 -87 4549.133333333333 -87Q4546.133333333333 -65 4536.133333333333 -38Q4526.133333333333 -11 4516.133333333333 9Q4550.133333333333 8 4581.633333333333 8Q4613.133333333333 8 4623.133333333333 8Q4635.133333333333 9 4638.633333333333 12.5Q4642.133333333333 16 4642.133333333333 24ZM4336.133333333333 128 4411.133333333333 179Q4443.133333333333 149 4479.133333333333 111Q4515.133333333333 73 4534.133333333333 44L4453.133333333333 -13Q4442.133333333333 7 4422.133333333333 31.5Q4402.133333333333 56 4379.633333333333 81.5Q4357.133333333333 107 4336.133333333333 128ZM4197.133333333333 625 4291.133333333333 586Q4256.133333333333 526 4208.133333333333 464.5Q4160.133333333333 403 4107.133333333333 349Q4054.133333333333 295 4003.133333333333 254Q3999.133333333333 266 3990.133333333333 287Q3981.133333333333 308 3970.633333333333 329Q3960.133333333333 350 3951.133333333333 363Q3996.133333333333 395 4041.633333333333 437.5Q4087.133333333333 480 4127.633333333333 528Q4168.133333333333 576 4197.133333333333 625ZM4173.133333333333 845 4275.133333333333 804Q4243.133333333333 759 4200.633333333333 713Q4158.133333333333 667 4111.133333333333 626.5Q4064.133333333333 586 4017.133333333333 556Q4012.133333333333 569 4002.133333333333 585.5Q3992.133333333333 602 3981.633333333333 618.5Q3971.133333333333 635 3963.133333333333 646Q4003.133333333333 671 4043.133333333333 704.5Q4083.133333333333 738 4117.633333333333 774.5Q4152.133333333333 811 4173.133333333333 845ZM4101.133333333333 415 4201.133333333333 515 4205.133333333333 512V-86H4101.133333333333Z M5140.666666666666 352 5240.666666666666 484V-86H5140.666666666666ZM5330.666666666666 481 5392.666666666666 423Q5364.666666666666 396 5337.666666666666 369Q5310.666666666666 342 5288.666666666666 324L5244.666666666666 368Q5264.666666666666 390 5290.166666666666 423.5Q5315.666666666666 457 5330.666666666666 481ZM5022.666666666666 675H5293.666666666666V578H5022.666666666666ZM5226.666666666666 419Q5236.666666666666 410 5257.166666666666 387.5Q5277.666666666666 365 5301.166666666666 338Q5324.666666666666 311 5344.166666666666 288Q5363.666666666666 265 5371.666666666666 255L5317.666666666666 172Q5306.666666666666 192 5289.166666666666 219Q5271.666666666666 246 5251.166666666666 275Q5230.666666666666 304 5211.666666666666 330Q5192.666666666666 356 5179.666666666666 372ZM5260.666666666666 675H5280.666666666666L5295.666666666666 680L5348.666666666666 637Q5317.666666666666 548 5268.666666666666 462Q5219.666666666666 376 5162.166666666666 303Q5104.666666666666 230 5047.666666666666 180Q5043.666666666666 195 5035.666666666666 215.5Q5027.666666666666 236 5018.666666666666 255Q5009.666666666666 274 5002.666666666666 284Q5054.666666666666 325 5105.166666666666 385.5Q5155.666666666666 446 5196.666666666666 516Q5237.666666666666 586 5260.666666666666 655ZM5110.666666666666 804 5191.666666666666 846Q5213.666666666666 815 5236.666666666666 777.5Q5259.666666666666 740 5272.666666666666 714L5187.666666666666 663Q5176.666666666666 691 5153.666666666666 731Q5130.666666666666 771 5110.666666666666 804ZM5452.666666666666 708H5872.666666666666V609H5452.666666666666ZM5839.666666666666 708H5855.666666666666L5871.666666666666 712L5946.666666666666 695Q5932.666666666666 639 5915.666666666666 581Q5898.666666666666 523 5882.666666666666 482L5792.666666666666 502Q5804.666666666666 539 5817.666666666666 592.5Q5830.666666666666 646 5839.666666666666 694ZM5610.666666666666 847H5710.666666666666V412H5610.666666666666ZM5399.666666666666 708H5497.666666666666V441Q5497.666666666666 382 5492.666666666666 313.5Q5487.666666666666 245 5473.166666666666 174Q5458.666666666666 103 5430.666666666666 37Q5402.666666666666 -29 5357.666666666666 -82Q5349.666666666666 -71 5335.166666666666 -57.5Q5320.666666666666 -44 5305.666666666666 -31.5Q5290.666666666666 -19 5280.666666666666 -13Q5320.666666666666 35 5345.166666666666 92.5Q5369.666666666666 150 5381.166666666666 210.5Q5392.666666666666 271 5396.166666666666 330.5Q5399.666666666666 390 5399.666666666666 442ZM5461.666666666666 459H5827.666666666666V365H5461.666666666666ZM5810.666666666666 459H5828.666666666666L5846.666666666666 463L5910.666666666666 438Q5879.666666666666 298 5818.166666666666 196Q5756.666666666666 94 5670.666666666666 25Q5584.666666666666 -44 5479.666666666666 -85Q5470.666666666666 -66 5454.166666666666 -40Q5437.666666666666 -14 5422.666666666666 1Q5516.666666666666 33 5595.666666666666 93.5Q5674.666666666666 154 5730.166666666666 241.5Q5785.666666666666 329 5810.666666666666 441ZM5568.666666666666 398Q5599.666666666666 304 5652.666666666666 226Q5705.666666666666 148 5782.666666666666 93Q5859.666666666666 38 5958.666666666666 9Q5947.666666666666 -2 5935.166666666666 -18Q5922.666666666666 -34 5911.666666666666 -51.5Q5900.666666666666 -69 5893.666666666666 -83Q5734.666666666666 -28 5635.666666666666 89Q5536.666666666666 206 5482.666666666666 375Z M6137.199999999999 763 6209.199999999999 829Q6237.199999999999 805 6269.199999999999 776.5Q6301.199999999999 748 6330.199999999999 720Q6359.199999999999 692 6377.199999999999 670L6300.199999999999 593Q6284.199999999999 617 6256.199999999999 646.5Q6228.199999999999 676 6196.699999999999 707Q6165.199999999999 738 6137.199999999999 763ZM6226.199999999999 -73 6203.199999999999 28 6228.199999999999 64 6411.199999999999 191Q6416.199999999999 169 6425.699999999999 141Q6435.199999999999 113 6443.199999999999 96Q6380.199999999999 50 6340.199999999999 20.5Q6300.199999999999 -9 6277.199999999999 -26.5Q6254.199999999999 -44 6243.199999999999 -54.5Q6232.199999999999 -65 6226.199999999999 -73ZM6070.199999999999 538H6298.199999999999V435H6070.199999999999ZM6226.199999999999 -73Q6221.199999999999 -62 6210.699999999999 -46.5Q6200.199999999999 -31 6189.199999999999 -17Q6178.199999999999 -3 6169.199999999999 5Q6184.199999999999 18 6201.699999999999 45.5Q6219.199999999999 73 6219.199999999999 112V538H6326.199999999999V49Q6326.199999999999 49 6315.699999999999 40.5Q6305.199999999999 32 6290.199999999999 18Q6275.199999999999 4 6260.699999999999 -12.5Q6246.199999999999 -29 6236.199999999999 -45Q6226.199999999999 -61 6226.199999999999 -73ZM6509.199999999999 457H6886.199999999999V355H6509.199999999999ZM6464.199999999999 457H6575.199999999999V82Q6575.199999999999 50 6587.199999999999 41Q6599.199999999999 32 6643.199999999999 32Q6651.199999999999 32 6669.199999999999 32Q6687.199999999999 32 6709.699999999999 32Q6732.199999999999 32 6754.699999999999 32Q6777.199999999999 32 6795.699999999999 32Q6814.199999999999 32 6824.199999999999 32Q6853.199999999999 32 6867.199999999999 43.5Q6881.199999999999 55 6887.199999999999 89.5Q6893.199999999999 124 6896.199999999999 192Q6909.199999999999 183 6927.199999999999 174Q6945.199999999999 165 6964.199999999999 158Q6983.199999999999 151 6998.199999999999 148Q6992.199999999999 63 6975.699999999999 15Q6959.199999999999 -33 6925.699999999999 -52Q6892.199999999999 -71 6832.199999999999 -71Q6823.199999999999 -71 6803.199999999999 -71Q6783.199999999999 -71 6757.699999999999 -71Q6732.199999999999 -71 6706.199999999999 -71Q6680.199999999999 -71 6660.199999999999 -71Q6640.199999999999 -71 6632.199999999999 -71Q6569.199999999999 -71 6532.199999999999 -58Q6495.199999999999 -45 6479.699999999999 -12Q6464.199999999999 21 6464.199999999999 82ZM6444.199999999999 780H6935.199999999999V305H6827.199999999999V674H6444.199999999999Z M7622.733333333332 817 7720.733333333332 851Q7744.733333333332 815 7768.233333333332 770.5Q7791.733333333332 726 7801.733333333332 693L7697.733333333332 655Q7688.733333333332 687 7667.233333333332 733Q7645.733333333332 779 7622.733333333332 817ZM7336.733333333332 843 7439.733333333332 810Q7407.733333333332 726 7363.733333333332 640.5Q7319.733333333332 555 7268.233333333332 480Q7216.733333333332 405 7160.733333333332 347Q7156.733333333332 361 7145.733333333332 382.5Q7134.733333333332 404 7123.233333333332 426Q7111.733333333332 448 7101.733333333332 461Q7148.733333333332 507 7192.233333333332 568.5Q7235.733333333332 630 7272.733333333332 700Q7309.733333333332 770 7336.733333333332 843ZM7233.733333333332 572 7341.733333333332 680V679V-85H7233.733333333332ZM7420.733333333332 656H8030.733333333332V554H7420.733333333332ZM7453.733333333332 365H8002.733333333332V263H7453.733333333332ZM7396.733333333332 48H8045.733333333332V-54H7396.733333333332ZM7670.733333333332 621H7779.733333333332V-17H7670.733333333332Z M8266.266666666665 247Q8310.266666666665 247 8346.266666666665 225.5Q8382.266666666665 204 8403.766666666665 168Q8425.266666666665 132 8425.266666666665 88Q8425.266666666665 44 8403.766666666665 8Q8382.266666666665 -28 8346.266666666665 -49.5Q8310.266666666665 -71 8266.266666666665 -71Q8222.266666666665 -71 8186.266666666665 -49.5Q8150.266666666665 -28 8128.766666666665 8Q8107.266666666665 44 8107.266666666665 88Q8107.266666666665 132 8128.766666666665 168Q8150.266666666665 204 8186.266666666665 225.5Q8222.266666666665 247 8266.266666666665 247ZM8266.266666666665 -5Q8305.266666666665 -5 8332.266666666665 22Q8359.266666666665 49 8359.266666666665 88Q8359.266666666665 113 8346.766666666665 134.5Q8334.266666666665 156 8313.266666666665 168.5Q8292.266666666665 181 8266.266666666665 181Q8241.266666666665 181 8219.766666666665 168.5Q8198.266666666665 156 8185.766666666665 134.5Q8173.266666666665 113 8173.266666666665 88Q8173.266666666665 62 8185.766666666665 40.5Q8198.266666666665 19 8219.266666666665 7Q8240.266666666665 -5 8266.266666666665 -5Z" transform="matrix(0.030519 0.0 0.0 -0.030519 459.871 1651.063)"/></g></svg>"####;

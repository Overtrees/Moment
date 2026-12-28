//! 外壳样式源（构建期由 moment-gen-index 写入 index.html）：
//! 更新提示条 / 救援层 / 玻璃底色级联复刻。数值与应用令牌的
//! 同值关系由 verify_rustweb §13/§47/§48 对产物 index.html 锁守。

pub const BODY_RULE: &str = r#"  body { margin: 0; font-family: -apple-system, "PingFang SC", sans-serif; }"#;

/// 静态开屏（背板首帧）样式：#mn-splash-static 承载与应
/// 用开屏页同一件 SVG（生成器同源片段，只承载 fg——
/// 场已退出 SVG、根色在根段 body 单色，见 gen-index
/// main.rs 根段注），几何与深浅显示规则与应用
/// styles/splash.css 同值复刻（§51/§53 锁对账）。定尺
/// 寸锚点 = 视口而非 body 盒：position:fixed; inset:0
/// （index 已声明 viewport-fit=cover，锚最大视口），
/// art 在盒内 inset:0 满铺——不依赖 html/body 高度链。
/// 呼吸动效与应用件同值同参（opt_web_splash_pacing
/// 改判，此前静态帧无动效、呼吸只在挂载后从零起跑、
/// 背板期整段静止——用户实报「图标看着没动效」的相
/// 位面断点）：同名关键帧同值复刻、同样
/// prefers-reduced-motion 门；背板动画自背板首帧起
/// 跑（锚点脚本 __mnSplashT0 同拍），应用挂载时按已
/// 过时长位移自身动画延迟、相位无缝接续（splash.rs
/// 挂载 effect），同拍摘除本节点。故本样式只在 WASM
/// 未到窗口内生效、动效在该窗口内已完整在播。
/// 承载改判（fix_web_splash_anim_root）：呼吸挂两件
/// `<svg>` 元素本体（.mn-splash-art-logo / -tag）而非
/// SVG 内 `<g>`——WebKit 下 `<g>` 的 CSS transform
/// 动画是主线程帧驱动、开屏加载长任务一堵整段吞帧
/// （真机复发实报），元素本体动画走合成路径不依赖
/// 主线程帧供给。logo origin 静态值 = 参考画幅竖屏精
/// 确点（50% / 43.56%）；标语纵移 CSS 口径 −0.9%（=
/// 23.004/2556 参考画幅精确）；非参考画幅由锚点脚本
/// refine-lite 与应用 fg 脚本按 slice 实测一次性精修
/// （动态关键帧 mnSplashBreathTagDyn）。
pub const STATIC_SPLASH_CSS: &str = r#"  /* 静态开屏（背板首帧，应用挂载即摘除）+ 应用开屏
     首帧罩（fix_web_splash_icon_race）：选择器双罩
     #mn-splash-static 与 #mn-splash 两容器——应用 CSS
     经 document::Style 的 queue_effect 延迟插入、静态
     背板摘除同为 effect，两者与首帧绘制的先后不保证；
     此前外壳只罩静态容器，竞态帧应用件无任何开屏规则
     （双 logo 同显、深者在上，浅色偶发深图标实报）。
     外壳样式在 head 解析期即在位，双罩后应用件挂载帧
     即按 scheme 正确显隐，不依赖应用 CSS 到达时序；
     应用 styles/splash.css 同值规则随后到达不改判。 */
  #mn-splash-static, #mn-splash { position: fixed; inset: 0; z-index: 5900; overflow: hidden; }
  #mn-splash-static .mn-splash-art, #mn-splash .mn-splash-art { position: absolute; display: block; inset: 0; width: 100%; height: 100%; }
  #mn-splash-static .mn-splash-logo-d, #mn-splash .mn-splash-logo-d { display: none; }
  #mn-splash-static .mn-splash-tagline, #mn-splash .mn-splash-tagline { fill: #FFFFFF; }
  @media (prefers-reduced-motion: no-preference) {
    #mn-splash-static .mn-splash-art-logo, #mn-splash .mn-splash-art-logo { transform-origin: 50% 43.56%; will-change: transform; animation: mnSplashBreathLogo 1000ms linear 500ms both; }
    #mn-splash-static .mn-splash-art-tag, #mn-splash .mn-splash-art-tag { will-change: transform; animation: mnSplashBreathTagCss 1000ms linear 500ms both; }
    @keyframes mnSplashBreathLogo { 0% { transform: scale(1); animation-timing-function: cubic-bezier(0.4, 0, 0.2, 1); } 46% { transform: scale(1.035); animation-timing-function: cubic-bezier(0.4, 0, 0.2, 1); } 100% { transform: scale(1); } }
    @keyframes mnSplashBreathTagCss { 0% { transform: translateY(0); animation-timing-function: cubic-bezier(0.4, 0, 0.2, 1); } 46% { transform: translateY(-0.9%); animation-timing-function: cubic-bezier(0.4, 0, 0.2, 1); } 100% { transform: translateY(0); } }
  }
  @media (prefers-color-scheme: dark) {
    #mn-splash-static .mn-splash-logo-l, #mn-splash .mn-splash-logo-l { display: none; }
    #mn-splash-static .mn-splash-logo-d, #mn-splash .mn-splash-logo-d { display: block; }
    #mn-splash-static .mn-splash-tagline, #mn-splash .mn-splash-tagline { fill: #F5F5F7; }
  }
  /* 窄屏横屏锁竖屏呈现双罩（fix_splash_portrait_narrow）：与 styles/splash.css 同值同谓词，背板首帧即竖屏画幅居中，不等应用 CSS。 */
  @media (orientation: landscape) and (max-height: 560px) and (pointer: coarse) {
    #mn-splash-static .mn-splash-art, #mn-splash .mn-splash-art { aspect-ratio: 1179 / 2556; width: auto; height: calc(100% * 2556 / 1179); left: 50%; right: auto; transform: translateX(-50%); top: calc(50% - 100% * 2556 / 2358); bottom: auto; }
  }
"#;

pub const SHELL_CSS: &str = r#"  /* 新版本提示条（外壳脚本独立渲染，与 Dioxus 应用解耦：
     应用 JS 上下文异常时仍能工作）。样式向应用 toast
     （.backup-toast）收敛（2026-11-24 用户指示）：外壳
     须在应用未启动/已死时也能出条，不能引用应用令牌
     与组件，故按 toast 视觉规格同值复刻——底色/滤镜/
     边框取 --glass-overlay-* 全级联（tokens.css 基础
     实色 + @supports 玻璃值、base.css @supports-not
     与 reduced-transparency 提实值，级联段在本文件末
     尾）、圆角 --radius-28、文字 --text-main、动作钮
     与 .undo-toast-btn 同值、进场与 toastSlideUpBar
     同曲线同时长（关键帧体同值、名仍 mnSwupdIn）；
     逐值由 verify_rustweb.sh 第 13 节 (v) 静态锁守。
     按下态亦自带（2026-11-25 真机报「点击更新」按下
     呈方形）：钮自带 -webkit-tap-highlight-color:
     transparent（不借应用 base.css 全局 * 规则——外
     壳须在应用未挂载时也成立，box 量测证外壳单态下
     UA 默认值为 rgba(0,0,0,0.18) 非透明）、圆角
     999px（--radius-999 同值）、:active 底——动作钮
     rgba(0,122,255,0.10)（--fill-accent-10 同值，
     应用 .undo-toast-btn 同步同口径）、关闭钮
     rgba(127,127,127,0.10)（--fill-hover-strong 同
     值）；救援条两钮与救援面板动作钮同理自带（面板
     钮已有 14px 圆角、:active 取 opacity 0.75）。
     与 toast 的功能性差异只剩：层级 6000 在应用
     toast(5000) 之上、斜杠面板(9999) 之下（外壳条须
     压得住应用浮层），以及常驻 + 关闭钮（toast 为瞬
     时文本、无关闭钮）。 */
  #mn-swupd { position: fixed; left: max(16px, env(safe-area-inset-left)); right: max(16px, env(safe-area-inset-right)); bottom: calc(env(safe-area-inset-bottom) + 16px); z-index: 6000; display: flex; align-items: center; gap: 10px; padding: 14px 16px; border-radius: 28px; background: #ffffff; -webkit-backdrop-filter: blur(28px) saturate(1.8); backdrop-filter: blur(28px) saturate(1.8); border: 0.5px solid rgba(0, 0, 0, 0.18); font-size: 14px; color: #1a1a1a; box-sizing: border-box; overflow: hidden; animation: mnSwupdIn 220ms cubic-bezier(0.34, 1.56, 0.64, 1) both; }
  #mn-swupd .mn-swupd-text { flex: 1; min-width: 0; font-weight: 400; line-height: 1.35; }
  #mn-swupd .mn-swupd-btn { flex-shrink: 0; background: none; border: none; padding: 6px 10px; margin: -6px -4px -6px 0; font-size: 14px; font-weight: 700; color: #007aff; cursor: pointer; font-family: inherit; border-radius: 999px; -webkit-tap-highlight-color: transparent; }
  #mn-swupd .mn-swupd-btn:active { background: rgba(0, 122, 255, 0.10); }
  #mn-swupd .mn-swupd-close { flex-shrink: 0; background: none; border: none; padding: 6px 8px; margin-right: -8px; font-size: 16px; line-height: 1; color: #8e8e93; cursor: pointer; font-family: inherit; border-radius: 999px; -webkit-tap-highlight-color: transparent; }
  #mn-swupd .mn-swupd-close:active { background: rgba(127, 127, 127, 0.10); }
  @keyframes mnSwupdIn { from { opacity: 0; transform: translateY(12px) scale(0.94); } to { opacity: 1; transform: translateY(0) scale(1); } }
  @media (prefers-color-scheme: dark) {
    #mn-swupd { background: #1c1c1e; -webkit-backdrop-filter: blur(28px) saturate(1.35); backdrop-filter: blur(28px) saturate(1.35); border-color: rgba(255, 255, 255, 0.2); color: #ffffff; }
  }
  /* 救援层（外壳脚本独立渲染，与 Dioxus 应用解耦：应用
     死了也能出条、开面板、导出诊断、修复启动）。小条观
     感与更新提示条同向应用 toast 收敛同值、层级在其之上；面板全屏、层级
     10000 在应用一切浮层之上（冻屏时应用浮层皆不可
     点，面板必须压得住）。呈现与应用机制收敛（2026-
     11-24）：遮罩与备份确认弹窗同口径——透明、无压暗；
     面板底色取确认弹窗底表同款（用户同日晚改判，不再
     取页根色）——即 .backup-modal 的 background:
     var(--glass-overlay-bg)，同值复刻其 tokens.css
     级联：基础实色浅 #ffffff / 深 #1c1c1e，支持背景
     模糊时浅 rgba(255, 255, 255, 0.72) / 深 rgba(28,
     28, 30, 0.78)（2026-12-28 菜单压图卡可读改判值：
     overlay 染层 alpha 浅0.72/深0.78，透28/22保磨砂，外壳以
     同套 prefers-color-scheme +
     @supports 判定取值）；卡与底表同口径带
     backdrop-filter（2026-11-25 用户指示补模糊）：
     --glass-overlay-filter 同值复刻——玻璃段浅
     blur(28px) saturate(1.8) / 深 saturate(1.35)，
     基础段与降级段（@supports-not / reduced-
     transparency）为 none，与底色级联一一对应）；
     进场与确认底表单一口径——250ms
     （--motion-sheet）+ 弹簧曲线（--motion-spring）
     仅 opacity 淡入、无位移（mnRescueIn）。外壳不能
     引用应用令牌，数值在此同值复刻、由
     verify_rustweb.sh 第 13 节静态锁与令牌逐值对齐。
     安全区口径（fix_rescue_safearea_census）：面板与
     救援条的安全距四边一律 env(safe-area-inset-*)
     运行时取值 + 设计常量——面板四边 env+20、救援
     条底 env+16、两侧 max(16px, env)。此前两侧写死
     （面板 20 / 条 16）：竖屏左右 inset 恒 0 无感，
     横屏挖孔侧 inset 约 59 时卡/条钻入挖孔区（本
     线定因）。swupd 条与应用内浮层（toast/只读横
     幅/底表等）两侧同为写死值——不在救援层内、本
     线只登记不改（报告 §3），待另线按同式收口；
     本口径由第 13 节 (vii) 锁守。 */
  #mn-rescue-bar { position: fixed; left: max(16px, env(safe-area-inset-left)); right: max(16px, env(safe-area-inset-right)); bottom: calc(env(safe-area-inset-bottom) + 16px); z-index: 6001; display: flex; align-items: center; gap: 10px; padding: 14px 16px; border-radius: 28px; background: #ffffff; -webkit-backdrop-filter: blur(28px) saturate(1.8); backdrop-filter: blur(28px) saturate(1.8); border: 0.5px solid rgba(0, 0, 0, 0.18); font-size: 14px; color: #1a1a1a; box-sizing: border-box; overflow: hidden; animation: mnSwupdIn 220ms cubic-bezier(0.34, 1.56, 0.64, 1) both; }
  #mn-rescue-bar .mn-rescue-bar-text { flex: 1; min-width: 0; font-weight: 400; line-height: 1.35; }
  #mn-rescue-bar .mn-rescue-bar-btn { flex-shrink: 0; background: none; border: none; padding: 6px 10px; margin: -6px -4px -6px 0; font-size: 14px; font-weight: 700; color: #007aff; cursor: pointer; font-family: inherit; border-radius: 999px; -webkit-tap-highlight-color: transparent; }
  #mn-rescue-bar .mn-rescue-bar-btn:active { background: rgba(0, 122, 255, 0.10); }
  #mn-rescue-bar .mn-rescue-bar-close { flex-shrink: 0; background: none; border: none; padding: 6px 8px; margin-right: -8px; font-size: 16px; line-height: 1; color: #8e8e93; cursor: pointer; font-family: inherit; border-radius: 999px; -webkit-tap-highlight-color: transparent; }
  #mn-rescue-bar .mn-rescue-bar-close:active { background: rgba(127, 127, 127, 0.10); }
  #mn-rescue { position: fixed; inset: 0; z-index: 10000; background: transparent; display: flex; align-items: center; justify-content: center; padding-top: calc(env(safe-area-inset-top) + 20px); padding-right: calc(env(safe-area-inset-right) + 20px); padding-bottom: calc(env(safe-area-inset-bottom) + 20px); padding-left: calc(env(safe-area-inset-left) + 20px); box-sizing: border-box; }
  #mn-rescue .mn-rescue-card { width: 100%; max-width: 520px; max-height: 100%; overflow-y: auto; border-radius: 24px; background: #ffffff; border: 0.5px solid rgba(0, 0, 0, 0.08); box-shadow: 0 18px 48px rgba(0, 0, 0, 0.28); padding: 22px 20px; box-sizing: border-box; color: #1c1c1e; font-size: 14px; animation: mnRescueIn 0.25s cubic-bezier(0.34, 1.56, 0.64, 1) both; -webkit-backdrop-filter: none; backdrop-filter: none; }
  @keyframes mnRescueIn { from { opacity: 0; } to { opacity: 1; } }
  #mn-rescue .mn-rescue-title { font-size: 17px; font-weight: 700; margin: 0 0 10px; }
  #mn-rescue .mn-rescue-boundary { margin: 0 0 14px; line-height: 1.55; color: #3a3a3c; }
  #mn-rescue .mn-rescue-snap-title { font-size: 12px; font-weight: 700; color: #626267; margin: 0 0 6px; letter-spacing: 0.3px; }
  #mn-rescue .mn-rescue-snap { margin: 0 0 16px; padding: 10px 12px; border-radius: 12px; background: rgba(0, 0, 0, 0.04); font-family: ui-monospace, Menlo, monospace; font-size: 11px; line-height: 1.5; white-space: pre-wrap; word-break: break-all; max-height: 180px; overflow-y: auto; }
  #mn-rescue .mn-rescue-actions { display: flex; flex-direction: column; gap: 10px; }
  #mn-rescue .mn-rescue-actions button { width: 100%; padding: 12px 16px; border-radius: 14px; border: none; font-size: 15px; font-weight: 700; cursor: pointer; font-family: inherit; -webkit-tap-highlight-color: transparent; }
  #mn-rescue .mn-rescue-actions button:active { opacity: 0.75; }
  #mn-rescue .mn-rescue-repair { background: #007aff; color: #ffffff; }
  #mn-rescue .mn-rescue-repair:disabled { opacity: 0.5; }
  #mn-rescue .mn-rescue-export { background: rgba(0, 122, 255, 0.12); color: #007aff; }
  #mn-rescue .mn-rescue-close { background: rgba(0, 0, 0, 0.05); color: #1c1c1e; }
  @media (prefers-color-scheme: dark) {
    #mn-rescue-bar { background: #1c1c1e; -webkit-backdrop-filter: blur(28px) saturate(1.35); backdrop-filter: blur(28px) saturate(1.35); border-color: rgba(255, 255, 255, 0.2); color: #ffffff; }
    #mn-rescue .mn-rescue-card { background: #1c1c1e; border-color: rgba(255, 255, 255, 0.12); color: #f2f2f7; -webkit-backdrop-filter: none; backdrop-filter: none; }
    #mn-rescue .mn-rescue-boundary { color: #d1d1d6; }
    #mn-rescue .mn-rescue-snap-title { color: #98989d; }
    #mn-rescue .mn-rescue-snap { background: rgba(255, 255, 255, 0.07); }
    #mn-rescue .mn-rescue-export { background: rgba(0, 122, 255, 0.22); }
    #mn-rescue .mn-rescue-close { background: rgba(255, 255, 255, 0.09); color: #f2f2f7; }
  }
  /* 玻璃底色级联复刻（应用 --glass-overlay-bg 全级联同
     序）：@supports 段——支持背景模糊时呈半透明玻璃底
     色，面板卡与两条提示条同值；其后 @supports-not 与
     reduced-transparency 两段是 base.css 对该变量的提
     实口径（滤镜 none + 更实底色），涉带滤镜的提示
     条与面板卡（卡在降级段只置滤镜 none、底色仍取
     基础实色不另复刻）。 */
  @supports (backdrop-filter: blur(1px)) or (-webkit-backdrop-filter: blur(1px)) {
    #mn-rescue .mn-rescue-card { background: rgba(255, 255, 255, 0.72); -webkit-backdrop-filter: blur(28px) saturate(1.8); backdrop-filter: blur(28px) saturate(1.8); }
    #mn-swupd { background: rgba(255, 255, 255, 0.72); }
    #mn-rescue-bar { background: rgba(255, 255, 255, 0.72); }
    @media (prefers-color-scheme: dark) {
      #mn-rescue .mn-rescue-card { background: rgba(28, 28, 30, 0.78); -webkit-backdrop-filter: blur(28px) saturate(1.35); backdrop-filter: blur(28px) saturate(1.35); }
      #mn-swupd { background: rgba(28, 28, 30, 0.78); }
      #mn-rescue-bar { background: rgba(28, 28, 30, 0.78); }
    }
  }
  @supports not (backdrop-filter: blur(1px)) and not (-webkit-backdrop-filter: blur(1px)) {
    #mn-rescue .mn-rescue-card { -webkit-backdrop-filter: none; backdrop-filter: none; }
    #mn-swupd { background: rgba(255, 255, 255, 0.97); -webkit-backdrop-filter: none; backdrop-filter: none; }
    #mn-rescue-bar { background: rgba(255, 255, 255, 0.97); -webkit-backdrop-filter: none; backdrop-filter: none; }
    @media (prefers-color-scheme: dark) {
      #mn-swupd { background: rgba(28, 28, 30, 0.98); }
      #mn-rescue-bar { background: rgba(28, 28, 30, 0.98); }
    }
  }
  @media (prefers-reduced-transparency: reduce) {
    #mn-rescue .mn-rescue-card { -webkit-backdrop-filter: none; backdrop-filter: none; }
    #mn-swupd { background: rgba(255, 255, 255, 0.98); -webkit-backdrop-filter: none; backdrop-filter: none; }
    #mn-rescue-bar { background: rgba(255, 255, 255, 0.98); -webkit-backdrop-filter: none; backdrop-filter: none; }
    @media (prefers-color-scheme: dark) {
      #mn-swupd { background: rgba(28, 28, 30, 0.99); }
      #mn-rescue-bar { background: rgba(28, 28, 30, 0.99); }
    }
  }
"#;

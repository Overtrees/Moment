//! 图标集（全仓 UI 图标的唯一出处）：与原版 src/utils/svg.js 的
//! SvgIcon 同源——同一套 path 数据、同样的描边参数（strokeWidth 2.5、
//! round cap/join、fill none），避免用 emoji/字符冒充图标造成视觉走样。
//! UI 层禁止再散落内联 SVG 或 emoji 图标字面：新增图标一律先进本文件。
//!
//! 命名规范：全小写 kebab-case，按域分组（见 paths() 内分段注释）；
//! 同义图标只留一个名（如来源行链接图标统一叫 link，不另立 link-2）。
//! 描边口径：paths() 表内图标统一 24×24 viewBox、stroke 由调用方传
//! （currentColor 或既有令牌）、stroke-width 主流 2.5（callout 系 2.2、
//! 备份行图标 2，见各专用函数注）。尺寸由调用方以 size 参数定，
//! 不在图标内写死第二套尺寸。
//!
//! 图标清单（名 → 用途）：
//! - 通用：pin 置顶 / del 删除（垃圾桶）/ edit 编辑 / back 返回 /
//!   check 对勾 / palette 底色 / undo 撤销 / redo 重做 /
//!   warning 三角叹号（空状态·加载失败、失败 toast 警告）/
//!   check-circle 成功（toast）/ x-circle 失败（toast）/
//!   file-text 备忘（空库空状态）/ search 搜索（空状态、手势页）/
//!   clock 时钟（存储独占空状态）/ export 导出·分享（编辑器
//!   导出菜单、日志视窗页导出钮）。
//! - 编辑器块/格式：heading / heading2 / heading3 / paragraph /
//!   quote / todo / divider / bold / italic / highlight / codeBlock /
//!   list / olist / callout / code / strikethrough / columns 双栏。
//! - 媒体与卡片：music 音乐 / video 视频 / image 图片 / gallery 图库 /
//!   camera 相机（图文行无图占位）/ imgTextCard / imageTextRow /
//!   link 链接 / attach 回形针（附件文件行）。
//! - 手势页：swipe 左滑 / press 长按 / keyboard 键盘（斜杠命令）/
//!   avatar 头像（长按换头像）/ columns 双栏 / search 快速搜索
//!   （与通用 search 同名复用）。
//! - 专用函数（非 paths 表）：dino_avatar_markup 恐龙头像（DINO_PATHS 与
//!   导出文档共用同一份 path 数据）/ search_markup 搜索胶囊 /
//!   dots_markup ••• 菜单 / back_markup 返回箭头 /
//!   callout_icon_markup MD 与独立块共用的 Callout 五变体 /
//!   export_back_markup / export_dots_markup 导出 HTML 文档专用形态
//!   （无 xmlns、显式闭合标签，与导出快照口径逐字一致，勿与应用内
//!   back/dots 混用）。

use dioxus::prelude::*;

/// 原版 PATHS（svg.js）+ 编辑器内联图标，name → path d（| 分隔多段）。
pub(crate) fn paths(name: &str) -> Option<&'static str> {
    Some(match name {
        "pin" => "M12 17v5|M5 17h14v-1.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.76V6h1a2 2 0 0 0 0-4H8a2 2 0 0 0 0 4h1v4.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24Z",
        // 已置顶态斜杠变体（线 I：与 iOS
        // pin.slash.fill 同义，左滑钮去文字后
        // 状态只认图标形；lucide pin-off 同形）。
        "pin-off" => "M12 17v5|M15 9.34V6h1a2 2 0 0 0 0-4H8a2 2 0 0 0-1.35.52|m2 2 20 20|M9 9v1.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24V17h11.76",
        "del" => "M3 6h18|M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6|M10 11v6|M14 11v6|M9 6V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2",
        // 卡片浮层菜单「编辑」项（卡片交互专项新增）：与上表
        // 同描边口径的铅笔形（feather edit-2 同形）。
        "edit" => "M17 3a2.828 2.828 0 1 1 4 4L7.5 20.5 2 22l1.5-5.5L17 3z",
        "back" => "M15 18l-6-6 6-6",
        // 卡片行 chevron（272 批）：只经 RowChevron
        // 小圆包裹组件消费，禁散用裸字形。
        "chevron-right" => "M9 5l7 7-7 7",
        "check" => "M5.5 12.3 10 16.7 18.8 7.8",
        "palette" => "M12 3.5a8.5 8.5 0 1 0 8.5 8.5c0-1.1-.9-2-2-2h-1.6a1.8 1.8 0 0 1-1.8-1.8V6.5A3 3 0 0 0 12 3.5Z",
        "undo" => "M1 4v6h6|M3.51 15a9 9 0 1 0 2.13-9.36L1 10",
        "redo" => "M23 4v6h-6|M20.49 15a9 9 0 1 1-2.12-9.36L23 10",
        "attach" => "M8.2 11.8l4.9-4.9a3 3 0 1 1 4.2 4.2l-6.5 6.5a5 5 0 1 1-7.1-7.1l7.1-7.1",
        "export" => "M12 15V3m0 0 4 4m-4-4-4 4|M5 17v3h14v-3",
        // 导出格式字形（2026-12-27 重设计去框，
        // 与 iOS ExportGlyph 同路径同色、描边 2）：
        // markdown M+下箭头 / html </> / pdf 折角页
        // +版式线 / card 横卡+标题正文线 / zip 归档
        // 盒 / merge 叠页（多选打包同族）。
        "export-markdown" => "M3.5 18V6l4.5 5L12.5 6v12|M17.5 6v9|M14 12l3.5 3.5L21 12",
        "export-html" => "M8.5 7L4 12l4.5 5|M15.5 7L20 12l-4.5 5|M13.5 5.5l-3 13",
        "export-pdf" => "M7 3.5h6L18 8.5v12H7z|M13 3.5v5h5|M9.5 13h5|M9.5 16.5h5",
        "export-card" => "M5.5 5h13A1.5 1.5 0 0 1 20 6.5v11a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 17.5v-11A1.5 1.5 0 0 1 5.5 5z|M7.5 9.5h6|M7.5 13h9|M7.5 16.5h5",
        "export-zip" => "M4 9v11h16V9|M3 4h18v5H3z|M10 13h4",
        "export-merge" => "M9 4h10v12|M5 8v12h11|M8.5 13h5|M8.5 16.5h5",
        "columns" => "M3 4h18v16H3z|M12 4v16",
        // 标题三档（2026-11-30 用户裁定，覆盖原版 svg.js
        // 原形；2026-12-11 裁定4梯度比随现行标题字阶
        // 更新）：三者同槽同号渲染时无别，按编辑器标题
        // 字号梯度（--md-heading-h1/h2/h3 = 26/21/18）
        // 绕 viewBox 中心 (12,12) 成比例缩放同一字形——
        // heading 为梯度顶原形逐字不变，heading2
        // ×21/26、heading3 ×18/26，单调递减、肉眼可
        // 辨（旧比 23/28、20/28 系 28/23/20 旧字阶残
        // 留，本批同批改判）。三名仅斜杠面板消费
        // （SLASH_CMDS icon 字段），改形不外溢。原生同
        // 口径见 SlashCmd.iconScale（斜杠行与选中工具
        // 栏共用，字形字号成比例）。
        "heading" => "M5 5v14|M19 5v14|M5 12h14|M5 19h8",
        "heading2" => "M6.35 6.35v11.31|M17.65 6.35v11.31|M6.35 12h11.31|M6.35 17.65h6.46",
        "heading3" => "M7.15 7.15v9.69|M16.85 7.15v9.69|M7.15 12h9.69|M7.15 16.85h5.54",
        "paragraph" => "M10 6h10|M4 10h16|M4 14h16|M4 18h8",
        "quote" => "M6 17h5v-6H7v-1a2 2 0 0 1 2-2V6a5 5 0 0 0-5 5v6zm8 0h5v-6h-4v-1a2 2 0 0 1 2-2V6a5 5 0 0 0-5 5v6z",
        "todo" => "M5 5h14v14H5z|m8 12 3 3 5-6",
        "divider" => "M3 12h18",
        "bold" => "M7 4h6a4 4 0 0 1 0 8H7z|M7 12h7a4 4 0 0 1 0 8H7z",
        "italic" => "M15 4H9|M15 4l-6 16|M15 20H9",
        "highlight" => "M4 16 14 6l4 4L8 20H4z|M12 8l4 4|M3 21h14",
        // 标签（2026-12-04 恢复原版 hashtag 图标语义，feather hash 同形、描边口径同上）。
        "hashtag" => "M4 9h16|M4 15h16|M10 3l-2 18|M16 3l-2 18",
        "codeBlock" => "M4 4h16v16H4z|m9 9-3 3 3 3|m15 9 3 3-3 3",
        "list" => "M9 6h12|M9 12h12|M9 18h12|M4 6h.01|M4 12h.01|M4 18h.01",
        "olist" => "M3 7h2V4H3m0 5h2|M3 12h2v3H3m0 0 1.5-1.5|M3 20h2v-3H3m0 0 1.5 1.5|M9 5h12|M9 12h12|M9 19h12",
        "table" => "M4 4h16v16H4z|M4 9h16|M4 15h16|M12 4v16",
        "callout" => "M4 4h16v16H4z|M8 9h8|M8 13h6|M6 7v10",
        "imgTextCard" => "M4 4h16v16H4z|M6 6h12v7H6z|M7 16h10",
        "imageTextRow" => "M3 5h8v14H3z|M14 5h7v14h-7z|M5 9h4",
        "link" => "M10 13a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1.7 1.7|M14 11a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1.7-1.7",
        "code" => "m8 8-4 4 4 4|m16 8 4 4-4 4",
        // 公式（双态套用批新增）：Σ 折线形，与本表描边口径同。
        "formula" => "M18 5H8l6 7-6 7h10",
        "strikethrough" => "M14 7a3 3 0 0 0-3-2H9a3 3 0 0 0-1 5.8|M5 12h14|M8 16a3 3 0 0 0 3 3h2a3 3 0 0 0 3-3",
        "music" => "M8 19a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z|M17 17a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z|M10.5 16V5l9-2v11",
        "image" => "M4 5h16v14H4z|M8 10a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3z|m4 16 5-5 3 3 3-4 5 6",
        "gallery" => "M5 7h15v14H5z|M4 17H3V3h15v2",
        "warning" => "M12 2L2 20h20L12 2z|M12 10v4|M12 17h.01",
        // —— 以下为图标集统一批新增（feather 同形、描边口径同上）——
        // 媒体：视频（卡片来源行）、相机（图文行无图占位）。
        "video" => "M14 5H3a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h11a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2Z|M23 7l-7 5 7 5Z",
        "camera" => "M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2Z|M12 17a4 4 0 1 0 0-8 4 4 0 0 0 0 8Z",
        // 通用：搜索、文件文本（空库空状态）、时钟（存储
        // 独占空状态）、成功/失败圆圈（toast 反馈）。
        "search" => "M11 19a8 8 0 1 0 0-16 8 8 0 0 0 0 16Z|M21 21l-4.35-4.35",
        // 查找栏：上/下跳与关闭（feather chevron/x 同形）。
        "chevron-up" => "M18 15l-6-6-6 6",
        "chevron-down" => "M6 9l6 6 6-6",
        "x" => "M18 6L6 18|M6 6l12 12",
        "file-text" => "M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8Z|M14 2v6h6|M16 13H8|M16 17H8|M10 9H8",
        "clock" => "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M12 7v5l3 2",
        "check-circle" => "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M9 12l2 2 4-4",
        "circle" => "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z",
        "x-circle" => "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M15 9l-6 6|M9 9l6 6",
        // 手势页：左滑（箭头抵右界）、长按（同心圆+中心点）、
        // 键盘（键点+空格条）、头像（人像居圆，与原生
        // person.crop.circle 同义）。
        "swipe" => "M21 12H9|M14 5l-7 7 7 7|M21 6v12",
        "press" => "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M12 17a5 5 0 1 0 0-10 5 5 0 0 0 0 10Z|M12 12h.01",
        "keyboard" => "M4 5h16a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2Z|M6 9h.01|M10 9h.01|M14 9h.01|M18 9h.01|M6 13h.01|M18 13h.01|M9 13h6",
        "lock" => "M5 11h14v10H5z|M8 11V7a4 4 0 0 1 8 0v4",
        // 锁定卡面方案 A：会话已解锁开锁形（与
        // iOS lock.open 同义），弱色由调用方给。
        "lock-open" => "M5 11h14v10H5z|M8 11V7a4 4 0 0 1 7.8-1.2",
        // 扩展融合（2026-12-27）：设置行/权限四层正式符号，
        // 与 iOS 同路径同色（色由调用方令牌给）：bell 通知 /
        // shield 应用权限 / hub 扩展 / cloud 天气 /
        // navigation 定位与界面操控 / book 指南 / info 关于 /
        // eye 查看 / wrench 维护 / activity 记录与诊断。
        "bell" => "M18 8a6 6 0 1 0-12 0c0 7-3 9-3 9h18s-3-2-3-9|M13.7 21a2 2 0 0 1-3.4 0",
        "shield" => "M12 22s8-3.6 8-10V5l-8-3-8 3v7c0 6.4 8 10 8 10z|m9 11.5 2 2 4-4.5",
        // 扩展枢纽（2026-12-27 重设计，与 iOS
        // PermGlyph.hub 同几何）：中心核三臂连
        // 节点，拼图只归插件面不与扩展同形。
        "hub" => "M9.1 9.4 7 7.4|M14.9 9.4 17 7.4|M12 15.9v1.2|M8.1 12a3.9 3.9 0 1 0 7.8 0a3.9 3.9 0 1 0-7.8 0|M2.3 5.6a2.7 2.7 0 1 0 5.4 0a2.7 2.7 0 1 0-5.4 0|M16.3 5.6a2.7 2.7 0 1 0 5.4 0a2.7 2.7 0 1 0-5.4 0|M9.3 19.8a2.7 2.7 0 1 0 5.4 0a2.7 2.7 0 1 0-5.4 0|M11.1 12a.9.9 0 1 0 1.8 0a.9.9 0 1 0-1.8 0",
        "cloud" => "M17.5 19a4.5 4.5 0 0 0 .4-8.98 6 6 0 0 0-11.6 1.4A4 4 0 0 0 7 19z",
        "navigation" => "M22 2 11 13|M22 2l-7 20-4-9-9-4z",
        "book" => "M4 19.5A2.5 2.5 0 0 1 6.5 17H20V2H6.5A2.5 2.5 0 0 0 4 4.5z|M4 19.5A2.5 2.5 0 0 0 6.5 22H20v-5",
        "info" => "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M12 16v-5|M12 8h.01",
        "eye" => "M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7-10-7-10-7Z|M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6Z",
        "wrench" => "M14.7 6.3a4.5 4.5 0 0 0-6 6L3 18l3 3 5.7-5.7a4.5 4.5 0 0 0 6-6L14 13l-3-3z",
        "activity" => "M22 12h-4l-3 9L9 3l-3 9H2",
        // 语言行 globe（feather 同形，设置语言行前导）。
        "globe" => "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M3 12h18|M12 3a15 15 0 0 1 0 18|M12 3a15 15 0 0 0 0 18",
        // 批四补齐：联系 mail / 备份 import /
        // 指南 zap / 插件 puzzle·stethoscope 等
        // JS 面图标同源入表（对账锁 §175）。
        "mail" => "M4 6h16v12H4z|m4 7 8 6 8-6",
        "import" => "M12 3v12m0 0 4-4m-4 4-4-4|M5 17v3h14v-3",
        "zap" => "M13 2 4 14h6l-1 8 9-12h-6z",
        "puzzle" => "M14 7V4a2 2 0 0 0-4 0v3H7a2 2 0 0 0-2 2v3H2a2 2 0 0 0 0 4h3v3a2 2 0 0 0 2 2h3v-3a2 2 0 0 0 4 0v3h3a2 2 0 0 0 2-2v-3h3a2 2 0 0 0 0-4h-3V9a2 2 0 0 0-2-2z",
        "stethoscope" => "M5 3v6a5 5 0 0 0 10 0V3|M5 3H3m2 0h2m8 0h2m-2 0h-2|M10 14v3a5 5 0 0 0 10 0v-1|M20 13a2 2 0 1 0 0 4 2 2 0 0 0 0-4z",
        "calendar" => "M5 5h14v15H5z|M5 10h14|M9 3v4|M15 3v4",
        "bulb" => "M9 18h6|M10 22h4|M12 2a7 7 0 0 0-4 12.7c.6.5 1 1.4 1 2.3h6c0-.9.4-1.8 1-2.3A7 7 0 0 0 12 2z",
        "message" => "M21 12a8 8 0 0 1-8 8H4l2-3a8 8 0 1 1 15-5z",
        "copy" => "M9 9h11v11H9z|M5 15H4V4h11v1",
        "scissors" => "M6 6a3 3 0 1 0 0.01 0z|M6 18a3 3 0 1 0 0.01 0z|M8.5 7.5 20 19|M8.5 16.5 20 5",
        // 权限四格字形（309 光学等大校准，
        // 与 iOS PermGlyph 段坐标同几何；
        // panel CAP_ICONS 同路径对账 §178）。
        "perm-eye" => "M3 12 6 7.5 12 5.5 18 7.5 21 12|M21 12 18 16.5 12 18.5 6 16.5 3 12|M9 12a3 3 0 1 0 6 0a3 3 0 1 0-6 0",
        "perm-pencil" => "M5 19 6.2 14.8 16.5 4.5 19.5 7.5 9.2 17.8 5 19|M14.8 6.2 17.8 9.2",
        "perm-wrench" => "M18.5 4.8 19.7 6.2 20.4 7.9 20.5 9.7 19.9 11.4 18.9 12.9 17.4 13.9 15.7 14.5 13.9 14.4 12.2 13.7 10.8 12.5 6 19|M17.5 4.8 14.8 8.2 18 10.5",
        "perm-cursor" => "M6 3.5 18 11 12.8 12.3 15.5 19 12.5 20.3 9.8 13.8 6 17 6 3.5",
        "avatar" => "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18Z|M12 12.5a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5Z|M7.3 17.8a5.2 5.2 0 0 1 9.4 0",
        _ => return None,
    })
}

/// 生成与原版 SvgIcon 等价的 <svg> 标记字符串。
pub(crate) fn svg_markup(name: &str, size: u32, stroke_width: &str, stroke: &str) -> String {
    let Some(d) = paths(name) else { return String::new() };
    let mut out = format!(
        "<svg viewBox=\"0 0 24 24\" width=\"{size}\" height=\"{size}\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\">"
    );
    for p in d.split('|') {
        out.push_str(&format!(
            "<path d=\"{p}\" stroke=\"{stroke}\" stroke-width=\"{stroke_width}\" stroke-linecap=\"round\" stroke-linejoin=\"round\" fill=\"none\"/>"
        ));
    }
    out.push_str("</svg>");
    out
}

/// iconPack 槽位解析单点（docs/ICON-PACK.md）：
/// 字形属 30 语义槽位且生效声明在位时换宿主
/// 字形+tint 档；无生效包/未声明槽逐字不变。
/// todo 字形是待办勾选标记（功能面）不入替换，
/// 锁/权限/危险字形不在槽位表恒不替换。
fn pack_resolve(name: &str, stroke: &str)
-> (String, String) {
    if name == "todo" {
        return (name.to_string(), stroke.to_string());
    }
    let Some(slot) = crate::icon_pack::slot_of_glyph(name)
    else {
        return (name.to_string(), stroke.to_string());
    };
    let Some(decl) =
        crate::icon_pack::effective_from_storage()
    else {
        return (name.to_string(), stroke.to_string());
    };
    match crate::icon_pack::resolve_slot(&decl, slot) {
        Some((glyph, tint)) => (
            glyph,
            tint.unwrap_or_else(|| stroke.to_string()),
        ),
        None => (name.to_string(), stroke.to_string()),
    }
}

/// 描边图标组件（dangerous_inner_html 注入与原版一致的 SVG）。
#[component]
pub(crate) fn Icon(name: String, size: u32, stroke_width: String, stroke: String) -> Element {
    let (name, stroke) = pack_resolve(&name, &stroke);
    let markup = svg_markup(&name, size, &stroke_width, &stroke);
    rsx! {
        span {
            style: "display:inline-flex;align-items:center;justify-content:center;",
            dangerous_inner_html: "{markup}",
        }
    }
}

/// 卡片行 chevron 单源组件（272 批用户
/// 22:57/22:58 裁定，与 iOS RowChevron 同形态）：
/// 直径 24 弱底小圆 + 次级色箭头，字形按视觉
/// 中心光学偏移居中于圆内，槽 28 与旧 glyph
/// 档同宽同高（行高/标题左缘/整行热区不变）。
/// 展开态旋转 90°。文本 › 与裸字形全退役。
#[component]
pub(crate) fn RowChevron(expanded: Option<bool>) -> Element {
    let cls = if expanded.unwrap_or(false) {
        "row-chevron expanded"
    } else {
        "row-chevron"
    };
    rsx! {
        span { class: "{cls}", aria_hidden: "true",
            span { class: "row-chevron-circle",
                dangerous_inner_html: "{svg_markup(\"chevron-right\", 18, \"2.5\", \"currentColor\")}"
            }
        }
    }
}

/// 恐龙线稿 path 数据（viewBox 512）：应用内头像与导出 HTML 文档
/// 共用同一份，禁止在导出侧另存副本。
pub(crate) const DINO_PATHS: [&str; 10] = [
        "M 90,460 L 90,170 C 90,110 140,70 210,70 L 380,95 C 440,95 470,130 470,185 C 470,225 450,240 410,245 C 350,250 280,230 210,265 C 190,275 190,295 210,310 C 270,350 350,380 410,360 C 435,350 440,325 410,315",
        "M 160,330 C 180,380 230,440 280,460",
        "M 240,365 C 220,400 240,440 310,460",
        "M 90,460 L 310,460",
        "M 415,135 C 425,140 435,150 435,160",
        "M 230,115 C 260,95 310,120 355,140",
        "M 255,140 C 255,170 290,195 320,185 C 345,175 350,150 335,135",
        "M 290,145 C 290,165 315,165 315,150",
        "M 250,243 L 255,265 L 265,243 M 275,245 L 282,270 L 292,245 M 302,246 L 310,273 L 320,247 M 330,248 L 340,275 L 350,248 M 360,249 L 370,274 L 380,248 M 390,248 L 400,270 L 408,246 M 415,244 L 425,263 L 432,240 M 438,235 L 448,252 L 452,228",
        "M 250,323 L 255,305 L 263,326 M 273,329 L 280,308 L 288,333 M 298,336 L 306,313 L 314,340 M 324,343 L 333,318 L 341,346 M 351,348 L 361,323 L 369,351 M 379,352 L 389,328 L 396,353 M 404,351 L 413,330 L 418,348",
];

/// 圆内恐龙构图常数（相对圆径 D，与 iOS AvatarView
/// dinoCanvasScale/dinoOffsetX/dinoOffsetY 同值同源，
/// 用户 2026-11-28 参考图定案、2026-12-11 裁定 Web
/// 首页/编辑页对齐 iOS）：画布 0.8891D、偏移
/// (0.0538D, 0.2346D)，描边外接框宽 0.698D、左距
/// 0.191D、顶距 0.337D、底边越圆底 0.052D 由圆
/// 裁切。旧口径（size-8 底对齐+translateY 10）顶距
/// 仅约 0.214D、底悬空，与 iOS 分叉，整替退役。
pub(crate) const DINO_CANVAS_SCALE: f64 = 0.8891;
pub(crate) const DINO_OFFSET_X: f64 = 0.0538;
pub(crate) const DINO_OFFSET_Y: f64 = 0.2346;

/// 恐龙线稿头像（首页/编辑页共用单点，viewBox 512，
/// stroke 图标弱色）：diameter 为圆径 CSS 表达式
/// （含 chrome-scale），画布尺寸与偏移按上方常数以
/// calc 派生，父圆 overflow:hidden+圆角裁切。svg
/// display:block 自父圆左上原点起摆，不靠 flex 对齐；
/// 偏移减 1px 抵父圆玻璃边框占位（0.5px 边框布局取整
/// 1px，内容原点内移），使构图原点与圆外框左上重合，
/// 同 iOS frame 原点口径。
/// 恐龙双层描边组（线 N 同步 iOS 定版）：白边组先画、
/// 主线组覆上，色/线宽全走 tokens 双档令牌（浅灰蓝
/// #8A9BB0/22+白边 4 即白线 30，深近白 #E5E7EB/12
/// 白边透明同宽）；var 回退值即浅档，导出独立文档无
/// 钉死变量时亦成立。应用内头像与导出兜底共用单点。
pub(crate) fn dino_stroke_groups() -> String {
    let mut paths = String::new();
    for p in DINO_PATHS {
        paths.push_str(&format!("<path d=\"{p}\"/>"));
    }
    format!(
        "<g style=\"stroke:var(--dino-outline-color,#fff);stroke-width:var(--dino-outline-width,30px)\">{paths}</g><g style=\"stroke:var(--color-icon-muted,#8A9BB0);stroke-width:var(--dino-stroke-width,22px)\">{paths}</g>"
    )
}

pub(crate) fn dino_avatar_markup(diameter: &str) -> String {
    format!(
        "<svg viewBox=\"0 0 512 512\" fill=\"none\" stroke-linecap=\"round\" stroke-linejoin=\"round\" style=\"display:block;width:calc({diameter} * {DINO_CANVAS_SCALE});height:calc({diameter} * {DINO_CANVAS_SCALE});transform:translate(calc({diameter} * {DINO_OFFSET_X} - 1px),calc({diameter} * {DINO_OFFSET_Y} - 1px))\">{}",
        dino_stroke_groups()
    ) + "</svg>"
}

#[cfg(test)]
mod dino_avatar_tests {
    use super::{dino_avatar_markup, DINO_CANVAS_SCALE, DINO_OFFSET_X, DINO_OFFSET_Y};

    #[test]
    fn composition_matches_ios_constants() {
        // 与 iOS AvatarView 三常数逐值同值（负对照：
        // 旧 size-8/translateY 口径不得回归）。
        assert_eq!(DINO_CANVAS_SCALE, 0.8891);
        assert_eq!(DINO_OFFSET_X, 0.0538);
        assert_eq!(DINO_OFFSET_Y, 0.2346);
        let m = dino_avatar_markup("72px");
        assert!(m.contains("calc(72px * 0.8891)"));
        assert!(m.contains("calc(72px * 0.0538 - 1px)"));
        assert!(m.contains("calc(72px * 0.2346 - 1px)"));
        assert!(!m.contains("translateY"));
        // 双档令牌消费（线 N）：白边组在主线组之前，
        // 线宽不硬编码 22 属性（深档须 12）。
        let outline = m.find("--dino-outline-width,30px").unwrap();
        let main = m.find("--dino-stroke-width,22px").unwrap();
        assert!(outline < main);
        assert!(m.contains("--dino-outline-color,#fff"));
        assert!(m.contains("--color-icon-muted,#8A9BB0"));
        assert!(!m.contains("stroke-width=\"22\""));
    }
}

/// 搜索放大镜（原版 memo-list 内联 SVG：circle + line，stroke 次级色）。
pub(crate) fn search_markup(size: u32) -> String {
    // search 槽位认 iconPack 生效声明（同 Icon
    // 单点）；无生效包逐字不变。
    let (glyph, stroke) =
        pack_resolve("search", "var(--icon-diag)");
    if glyph != "search"
        || stroke != "var(--icon-diag)"
    {
        return svg_markup(&glyph, size, "2.5", &stroke);
    }
    format!(
        "<svg viewBox=\"0 0 24 24\" width=\"{size}\" height=\"{size}\" fill=\"none\" stroke=\"var(--icon-diag)\" stroke-width=\"2.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><circle cx=\"11\" cy=\"11\" r=\"8\"/><line x1=\"21\" y1=\"21\" x2=\"16.65\" y2=\"16.65\"/></svg>"
    )
}

/// ••• 圆点（原版 editor-fab.right：三个 fill currentColor 圆）。
pub(crate) fn dots_markup() -> String {
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\" width=\"22\" height=\"22\" fill=\"currentColor\"><circle cx=\"5\" cy=\"12\" r=\"2\"/><circle cx=\"12\" cy=\"12\" r=\"2\"/><circle cx=\"19\" cy=\"12\" r=\"2\"/></svg>".to_string()
}



/// Callout 图标（五变体与 iOS SF Symbol 同语义，
/// fix_seed_web_parity：tip 灯泡 lightbulb.fill、
/// warning 三角、important 感叹圆、caution 感叹
/// 八角、note 信息圆；旧原版星/旗/X 圆与 iOS 分叉
/// 退役。stroke 走 --md-callout-*-icon 令牌，18px）。
pub(crate) fn callout_icon_markup(style: &str) -> String {
    let inner = match style {
        "warning" => "<path d=\"M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z\"/><line x1=\"12\" y1=\"9\" x2=\"12\" y2=\"13\"/><line x1=\"12\" y1=\"17\" x2=\"12.01\" y2=\"17\"/>",
        "tip" => "<path d=\"M9 18h6\"/><path d=\"M10 22h4\"/><path d=\"M12 2a7 7 0 0 0-4 12.7c.6.5 1 1.4 1 2.3h6c0-.9.4-1.8 1-2.3A7 7 0 0 0 12 2z\"/>",
        "important" => "<circle cx=\"12\" cy=\"12\" r=\"10\"/><line x1=\"12\" y1=\"8\" x2=\"12\" y2=\"12\"/><line x1=\"12\" y1=\"16\" x2=\"12.01\" y2=\"16\"/>",
        "caution" => "<polygon points=\"7.86 2 16.14 2 22 7.86 22 16.14 16.14 22 7.86 22 2 16.14 2 7.86 7.86 2\"/><line x1=\"12\" y1=\"8\" x2=\"12\" y2=\"12\"/><line x1=\"12\" y1=\"16\" x2=\"12.01\" y2=\"16\"/>",
        _ => "<circle cx=\"12\" cy=\"12\" r=\"10\"/><path d=\"M12 16v-4\"/><path d=\"M12 8h.01\"/>",
    };
    format!(
        "<svg width=\"18\" height=\"18\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"var(--md-callout-{style}-icon)\" stroke-width=\"2.2\" stroke-linecap=\"round\" stroke-linejoin=\"round\">{inner}</svg>"
    )
}

/// 导出 HTML 文档专用返回箭头：与应用内 back_markup 同形，但按
/// 导出快照口径逐字输出（无 xmlns、polyline 显式闭合），勿混用。
pub(crate) fn export_back_markup() -> String {
    "<svg viewBox=\"0 0 24 24\" width=\"22\" height=\"22\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><polyline points=\"15 18 9 12 15 6\"></polyline></svg>".to_string()
}

/// 导出 HTML 文档专用 ••• 圆点：同 export_back_markup 注。
pub(crate) fn export_dots_markup() -> String {
    "<svg viewBox=\"0 0 24 24\" width=\"22\" height=\"22\" fill=\"currentColor\"><circle cx=\"5\" cy=\"12\" r=\"2\"></circle><circle cx=\"12\" cy=\"12\" r=\"2\"></circle><circle cx=\"19\" cy=\"12\" r=\"2\"></circle></svg>".to_string()
}

/// 返回箭头（原版 editor-fab：polyline 15 18 9 12 15 6）。
pub(crate) fn back_markup() -> String {
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\" width=\"22\" height=\"22\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><polyline points=\"15 18 9 12 15 6\"/></svg>".to_string()
}

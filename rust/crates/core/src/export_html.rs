//! HTML 导出块渲染模板单源（导出整链分臂批）：
//! 双端逐字等价的块臂模板归一至此——Web
//! editor/export.rs block_html 直消费、iOS
//! MomentExportBlocks 经 FFI 消费。模板只收
//! 已渲染的 inner（行内 HTML 由各端行内面产出：
//! Web inlines_to_html / iOS ExportInlines）与
//! 已本地化的标签词，块派生（level / checked /
//! 变体白名单 / 文件表 / 语言键）留在各端。
//!
//! 分叉登记（参数承接、呈现逐字不变，统一须另行
//! 裁定）：
//! - todo 勾形：Web 裸「✓」、iOS
//!   span.todo-check 包裹——check_html 入参承接；
//!   正文 Web 纯文本+<br>、iOS runs 行内，inner
//!   入参承接。
//! - codeBlock：Web <pre> 直包、iOS <pre><code>
//!   ——nested_code 入参承接。
//! - divider：Web 裸 <hr>、iOS hr.note-divider
//!   渐变类——note_class 入参承接；MD 树嵌套形
//!   无外层 div——wrapped 入参承接。
//! - quote 正文同 todo 分叉，inner 承接；MD 树
//!   嵌套形无外层 div，wrapped 承接。
//! - callout 变体卡模板现仅 iOS 双消费（typed 臂
//!   与 MD 树臂各一份副本归一）；Web callout 仍
//!   note-markdown 臂，未统一、登记待裁。
//! - 卡块臂（link-card / musicCard / imgTextCard /
//!   imageTextRow / attachment 文件卡 / video）
//!   已下沉本模块（导出下沉 A，2026-12-17 用户
//!   裁定）：模板与统一判定（哔哩哔哩副标题隐、
//!   文件卡 meta 拼法、图文文件→URL→占位链、
//!   video 文件优先 + http(s) 白名单）单源于此，
//!   块派生（文件表查取、meta 字段抽取、URL 原
//!   始串来源、本地化标签）留在各端。统一项与
//!   下沉前双端金值的逐项 diff 见
//!   `card_arms_golden` 测试与下沉线报告；卡块
//!   判定/编辑/拾起机制不动。
//! - musicCard 未解析（loading 骨架）态的导出
//!   判定与骨架模板同在本模块单源（用户
//!   2026-12-09 裁定）。

use crate::escape::{escape_attr, escape_text};

/// 标题臂：div 包 hN，level 钳 1..6（双端同钳；
/// 缺省 level 由各端派生面给：Web heading_level /
/// iOS BlockState.level 均缺省 2）。class 承接
/// typed 形（note-text note-heading）与 MD 树形
/// （顶层加 md-tree、嵌套仅 md-tree）。
pub fn export_heading_html(
    level: i64,
    class: &str,
    inner: &str,
) -> String {
    let lv = level.clamp(1, 6);
    format!("<div class=\"{class}\"><h{lv}>{inner}</h{lv}></div>")
}

/// 段落臂：div 包 inner。空 inner 是否出壳由调用
/// 方裁（Web 恒出、iOS 空跳过）；class 承接
/// typed 形（note-text note-paragraph）与 MD 树
/// 嵌套形（md-para）。
pub fn export_paragraph_html(
    class: &str,
    inner: &str,
) -> String {
    format!("<div class=\"{class}\">{inner}</div>")
}

/// 引用臂：blockquote 包 inner，wrapped 时再包
/// div.note-text（typed / MD 树顶层形），嵌套形
/// 裸 blockquote。
pub fn export_quote_html(
    inner: &str,
    wrapped: bool,
) -> String {
    if wrapped {
        format!(
            "<div class=\"note-text\"><blockquote>{inner}</blockquote></div>"
        )
    } else {
        format!("<blockquote>{inner}</blockquote>")
    }
}

/// 待办臂：勾选圆 + 正文。check_html 为已办时的
/// 勾形（分叉见模块头），未办恒空、不读入参。
pub fn export_todo_html(
    checked: bool,
    check_html: &str,
    inner: &str,
) -> String {
    let c = if checked { " is-checked" } else { "" };
    let mark = if checked { check_html } else { "" };
    format!(
        "<div class=\"note-text note-todo{c}\"><span class=\"todo-checkbox{c}\" aria-hidden=\"true\">{mark}</span><span class=\"todo-text\">{inner}</span></div>"
    )
}

/// 装饰分隔线臂：hr + 中央文字（text 在此转义；
/// 文字派生——attrs.text 与横线剥除回退——留在
/// 各端，两端口径有细差、登记未统一）。
pub fn export_decorative_divider_html(
    text: &str,
) -> String {
    format!(
        "<div class=\"note-text note-decorative-divider\"><hr><span>{}</span></div>",
        escape_text(text)
    )
}

/// 列表臂：ol 的 start>1 出 start 属性（marked
/// 口径，start=1/缺失只出 <ol>）；items 为逐项
/// 已渲染内容（行内 HTML，iOS 另含嵌套子列表
/// 递归结果），逐项 li 包裹。
pub fn export_list_html(
    ordered: bool,
    start: i64,
    items: &[String],
) -> String {
    let tag = if ordered { "ol" } else { "ul" };
    let mut s = if ordered && start > 1 {
        format!("<ol start=\"{start}\">")
    } else {
        format!("<{tag}>")
    };
    for item in items {
        s.push_str("<li>");
        s.push_str(item);
        s.push_str("</li>");
    }
    s.push_str(&format!("</{tag}>"));
    s
}

/// 图片元素：src 为已净化值原样入位（data: 内嵌
/// 或过白名单并转义后的 URL，由调用方承接——双
/// 端现行口径如此），alt 在此属性转义。
pub fn export_img_html(
    class: &str,
    src: &str,
    alt: &str,
) -> String {
    format!(
        "<img class=\"{class}\" src=\"{src}\" alt=\"{}\">",
        escape_attr(alt)
    )
}

/// 媒体占位：label 为已本地化文案，在此转义。
pub fn export_media_placeholder_html(
    label: &str,
) -> String {
    format!(
        "<div class=\"media-placeholder\">{}</div>",
        escape_text(label)
    )
}

/// callout 变体图标字形（导出面字形等价物单源：
/// 与 iOS 原子 chip / Web ::before 同字形集；
/// 编辑页 SF 符号无跨端等价物、导出以字形
/// chip 承接，用户 2026-12-18 实报图标缺失/
/// 偏下改判入模板）。
pub fn callout_glyph(variant: &str) -> &'static str {
    match variant {
        "tip" => "✓",
        "warning" => "!",
        "important" => "★",
        "caution" => "✕",
        _ => "i",
    }
}

/// 标注变体卡（iOS typed / MD 树双消费归一）：
/// variant 须已过五变体白名单（各端派生面承接），
/// title 在此转义，inner 为已渲染正文。头行 =
/// 圆形图标 chip + 标题（CSS .callout-header
/// flex 居中、chip 与标题同轴；正文空时头行
/// 独存、图标恒在位——单行标注不丢图标）。
pub fn export_callout_html(
    variant: &str,
    title: &str,
    inner: &str,
) -> String {
    let body = if inner.is_empty() {
        String::new()
    } else {
        format!("<div class=\"callout-body\">{inner}</div>")
    };
    format!(
        "<div class=\"note-callout\" style=\"background:var(--callout-{variant}-bg)\"><div class=\"callout-header\"><span class=\"callout-icon\" aria-hidden=\"true\" style=\"color:var(--callout-{variant}-icon)\">{}</span><span class=\"callout-title\">{}</span></div>{body}</div>",
        callout_glyph(variant),
        escape_text(title)
    )
}

/// 代码块臂：text 在此转义；nested_code 承接
/// 双端分叉（见模块头）。lang 归一后落 pre
/// data-lang（CSS chip 单源 pre[data-lang]::after）
/// + language- 类（高亮器面）；无语言恒旧形逐字
/// 不变。FFI 旧签名暂传 None（bindgen 批加参，
/// iOS 侧有界注入同形、登记见 I2 报告）。
pub fn export_code_block_html(
    text: &str,
    nested_code: bool,
    lang: Option<&str>,
) -> String {
    let lang = crate::inline_atom::normalize_code_lang(lang);
    match (nested_code, lang) {
        (true, Some(l)) => format!(
            "<pre data-lang=\"{l}\"><code class=\"language-{l}\">{}</code></pre>",
            escape_text(text)
        ),
        (false, Some(l)) => format!(
            "<pre data-lang=\"{l}\" class=\"language-{l}\">{}</pre>",
            escape_text(text)
        ),
        (true, None) => {
            format!("<pre><code>{}</code></pre>", escape_text(text))
        }
        (false, None) => format!("<pre>{}</pre>", escape_text(text)),
    }
}

/// 分隔线臂：note_class / wrapped 承接双端与
/// MD 树嵌套分叉（见模块头）。
pub fn export_divider_html(
    note_class: bool,
    wrapped: bool,
) -> String {
    let hr = if note_class {
        "<hr class=\"note-divider\">"
    } else {
        "<hr>"
    };
    if wrapped {
        format!("<div class=\"note-text\">{hr}</div>")
    } else {
        hr.to_string()
    }
}

/// figure 包裹（图片块 note-media note-image
/// 双端同形；卡面 figure 冻结不在此列）。
pub fn export_figure_html(
    class: &str,
    inner: &str,
) -> String {
    format!("<figure class=\"{class}\">{inner}</figure>")
}

/// 画廊网格包裹：aria_label 为已本地化文案、在
/// 此属性转义（双端语言键不同、入参承接）；inner
/// 为逐图元素或空占位（条目派生留在各端）。
pub fn export_gallery_html(
    aria_label: &str,
    inner: &str,
) -> String {
    format!(
        "<div class=\"note-media gallery-grid\" aria-label=\"{}\">{inner}</div>",
        escape_attr(aria_label)
    )
}

/// musicCard 未解析（骨架）态导出判定单源
/// （用户 2026-12-09 裁定）：与编辑页骨架面同
/// 判——status=loading ∧ meta.title 空（未解
/// 析出标题；name 兜底不算解析、编辑页 ready
/// 面只认 title）∧ url 非空 ∧ 无 fileId（带
/// fileId 是音频附件文件行）。已解析（title
/// 非空）恒假、导出走既有卡臂不回退；error /
/// input / 空态胶囊等其余未解析面不在本判、
/// 维持既有导出臂（本裁定只对齐骨架面）。
/// 双端导出（Web block_html / iOS HTML+PDF
/// 自绘）共消费本判，不各写一份。
pub fn music_card_export_is_skeleton(
    status: &str,
    meta_title: &str,
    url: &str,
    has_file: bool,
) -> bool {
    !has_file
        && status == "loading"
        && meta_title.is_empty()
        && !url.trim().is_empty()
}

/// musicCard 未解析骨架导出模板单源：与编辑
/// 页骨架（Web blocks.rs .link-card-skeleton /
/// iOS CardBlockView.skeleton）逐项同构——
/// 2.4:1 封面占位面（接缝发丝线由 CSS 承担）
/// + 三行字形占位 75%/50%/35%、体垫
/// 10/14/12、行高 12、行距 8（几何在各端导
/// 出 CSS 同值落点）；无 URL 文本、无标题、
/// 无来源行（旧臂以 URL 充标题即本裁定要收
/// 的分叉）。链接本体不丢：安全 http(s) URL
/// 以整卡锚保留（视觉无字、点按/注释仍达，
/// 与已解析卡整卡链同口径）；URL 不过白名单
/// 则纯骨架无锚。脉冲动画不入导出（静态文
/// 档，编辑页 1.4s 脉冲为活面动效）。
pub fn export_music_skeleton_html(url: &str) -> String {
    let skeleton = "<span class=\"link-card-skeleton\">\
        <span class=\"link-card-skeleton-cover\"></span>\
        <span class=\"link-card-skeleton-body\">\
        <span class=\"link-card-skeleton-line\" style=\"width:75%\"></span>\
        <span class=\"link-card-skeleton-line\" style=\"width:50%\"></span>\
        <span class=\"link-card-skeleton-line\" style=\"width:35%\"></span>\
        </span></span>";
    let safe = crate::inline_html::safe_http_only_url(url.trim());
    let inner = if safe.is_empty() {
        skeleton.to_string()
    } else {
        format!(
            "<a class=\"lkc-link\" href=\"{}\" target=\"_blank\" rel=\"noopener noreferrer\" aria-label=\"{}\">{skeleton}</a>",
            escape_attr(&safe),
            escape_attr(&safe)
        )
    };
    format!(
        "<div class=\"note-media note-link-card note-music-card\">{inner}</div>"
    )
}

/// 链接/音乐卡臂（下沉 A）：url 原始串在此过
/// http(s) 收紧白名单（`safe_http_only_url`，
/// 相对引用/mailto 不成卡链）；标题回退链
/// meta.title → meta.name → 安全 URL → 类型回
/// 退标签（`music_label`/`web_label` 平台本地
/// 化注入）；副标题哔哩哔哩隐双端统一（来源
/// 「哔哩哔哩」或 video 型 bilibili/b23.tv 链，
/// 与编辑页卡面同规——Web 旧导出不隐、与自家
/// 编辑面漂移，本统一收口）；封面过图片白名
/// 单、在位时 body 带 `has-cover` 类（Web 编
/// 辑/导出同形，iOS 旧导出无此类、统一补齐）；
/// 来源行图标按 is_music 分 🎵/🔗、来源空不
/// 强造；安全 URL 非空整卡成锚。未解析音乐卡
/// 骨架判定在调用方先行（`music_card_export_
/// is_skeleton`），本臂只出已解析卡。
#[allow(clippy::too_many_arguments)]
pub fn export_link_card_html(
    is_music: bool,
    url: &str,
    meta_title: &str,
    meta_name: &str,
    subtitle: &str,
    source: &str,
    meta_type: &str,
    cover: &str,
    music_label: &str,
    web_label: &str,
) -> String {
    export_link_card_html_styled(
        is_music, url, meta_title, meta_name, subtitle,
        source, meta_type, cover, music_label, web_label,
        "[]",
    )
}

/// 链接/音乐卡臂认 cardLayout 声明（二期导出）：
/// `card_layouts_json` 为已装启用插件声明
/// （manifest.cardLayout）JSON 数组串，core
/// `resolve_card_layouts_json` 按卡型+域名族解
/// 析令牌；全默认令牌类串为空、输出与
/// `export_link_card_html` 逐字不变，非默认在
/// 外层 div 追加令牌类（几何认
/// EXPORT_CARD_LAYOUT_CSS、结构零改）。副题
/// 只认作者单点 `card_subtitle_author_only`
/// （平台名/与来源同词/bili 隐，与编辑面同规）。
#[allow(clippy::too_many_arguments)]
pub fn export_link_card_html_styled(
    is_music: bool,
    url: &str,
    meta_title: &str,
    meta_name: &str,
    subtitle: &str,
    source: &str,
    meta_type: &str,
    cover: &str,
    music_label: &str,
    web_label: &str,
    card_layouts_json: &str,
) -> String {
    let url = crate::inline_html::safe_http_only_url(url.trim());
    let title = if !meta_title.is_empty() {
        meta_title.to_string()
    } else if !meta_name.is_empty() {
        meta_name.to_string()
    } else if !url.is_empty() {
        url.clone()
    } else if is_music {
        music_label.to_string()
    } else {
        web_label.to_string()
    };
    let subtitle = crate::card_layout::card_subtitle_author_only(
        subtitle, source, meta_type, &url,
    );
    let cover = crate::inline_html::safe_image_url(cover);
    let mut card = String::from("<span class=\"lkc-card\">");
    if !cover.is_empty() {
        card.push_str(&format!(
            "<span class=\"lkc-cover\"><img class=\"lkc-cover-image\" src=\"{}\" alt=\"\"></span>",
            escape_attr(&cover)
        ));
    }
    card.push_str(&format!(
        "<span class=\"lkc-body{}\"><span class=\"lkc-title\">{}</span>",
        if cover.is_empty() { "" } else { " has-cover" },
        escape_text(&title)
    ));
    if !subtitle.is_empty() {
        card.push_str(&format!(
            "<span class=\"lkc-subtitle\">{}</span>",
            escape_text(&subtitle)
        ));
    }
    card.push_str(&format!(
        "<span class=\"lkc-source\"><span class=\"lkc-source-icon\">{}</span>",
        if is_music { "🎵" } else { "🔗" }
    ));
    if !source.is_empty() {
        card.push_str(&format!(
            "<span class=\"lkc-source-dot\"></span><span class=\"lkc-source-text\">{}</span>",
            escape_text(source)
        ));
    }
    card.push_str("</span></span></span>");
    let inner = if url.is_empty() {
        card
    } else {
        format!(
            "<a class=\"lkc-link\" href=\"{}\" target=\"_blank\" rel=\"noopener noreferrer\">{}</a>",
            escape_attr(&url),
            card
        )
    };
    let tokens = crate::card_layout::resolve_card_layouts_json(
        card_layouts_json,
        if is_music { "musicCard" } else { "link-card" },
        &crate::card_layout::card_layout_host(&url),
    );
    format!(
        "<div class=\"note-media note-link-card{}{}{}\">{}</div>",
        if is_music { " note-music-card" } else { "" },
        tokens.classes(),
        // 有封面显式类门（overlay 叠字/封面胶囊
        // 认此类不认 :has，打印面 :has 失效致
        // 文区落图下黑带）；全默认不挂保逐字不变。
        if !cover.is_empty() && !tokens.is_default() {
            " lkc-has-cover"
        } else {
            ""
        },
        inner
    )
}

/// 文件卡臂（下沉 A；附件非图片形与带 fileId
/// 的 musicCard 音频文件行共用，图片形 figure
/// 分发留在各端）：名回退 文件名 → 节点名 →
/// 本地化回退词（`fallback_name` 平台注入，
/// Web `export.att_name` / iOS `media.
/// attachment` 五语同值）；meta 拼法统一——
/// mime 与大小双在出「mime · 大小」、仅 mime
/// 出 mime、仅大小出大小、双缺不出 meta 行
/// （Web 旧 size=0 出空 span / mime 空出前导
/// 分隔、iOS 旧 size=0 出「mime · 0 B」，均
/// 收口）；文件在位整卡下载锚（data: 原样入
/// 位、download 名属性转义），缺失纯卡无链。
#[allow(clippy::too_many_arguments)]
pub fn export_file_card_html(
    has_file: bool,
    file_name: &str,
    mime: &str,
    size: i64,
    data_url: &str,
    node_name: &str,
    fallback_name: &str,
    download_label: &str,
) -> String {
    let name = if has_file {
        file_name
    } else if !node_name.is_empty() {
        node_name
    } else {
        fallback_name
    };
    let meta_text = if !has_file {
        String::new()
    } else if !mime.is_empty() && size > 0 {
        format!("{} · {}", mime, crate::fmt::format_bytes(size as u64))
    } else if !mime.is_empty() {
        mime.to_string()
    } else if size > 0 {
        crate::fmt::format_bytes(size as u64)
    } else {
        String::new()
    };
    let meta = if meta_text.is_empty() {
        String::new()
    } else {
        format!(
            "<span class=\"attachment-meta\">{}</span>",
            escape_text(&meta_text)
        )
    };
    let card = format!(
        "<span class=\"attachment-icon\">📎</span><span class=\"attachment-info\"><span class=\"attachment-name\">{}</span>{}</span><span class=\"attachment-hint\">{}</span>",
        escape_text(name),
        meta,
        escape_text(download_label)
    );
    let inner = if has_file {
        format!(
            "<a href=\"{}\" download=\"{}\">{}</a>",
            data_url,
            escape_attr(file_name),
            card
        )
    } else {
        format!("<span class=\"attachment-card-inner\">{}</span>", card)
    };
    format!("<div class=\"note-media attachment-card\">{}</div>", inner)
}

/// 图文卡/行臂（下沉 A）：图片链双端统一——
/// 文件在位出 data: 图（alt=文件名）、无文件
/// 过图片白名单出 URL 图（alt 空）、皆无出本
/// 地化占位（Web 旧无 URL 回退、跨端存量
/// URL 图在 Web 导出丢图，本统一补齐；iOS 旧
/// 链同此序）；正文空出 muted 空文案（标签平
/// 台注入），非空转义直出。`url` 原始串来源
/// 留各端派生面（Web attrs.url / iOS
/// attrs.url→attrs.src）。
#[allow(clippy::too_many_arguments)]
pub fn export_img_text_html(
    is_row: bool,
    text: &str,
    empty_label: &str,
    img_failed_label: &str,
    file_data_url: &str,
    file_name: &str,
    url: &str,
) -> String {
    let cls = if is_row { "itr-image" } else { "itc-image" };
    let img = if !file_data_url.is_empty() {
        export_img_html(cls, file_data_url, file_name)
    } else {
        let safe = crate::inline_html::safe_image_url(url);
        if safe.is_empty() {
            export_media_placeholder_html(img_failed_label)
        } else {
            export_img_html(cls, &escape_attr(&safe), "")
        }
    };
    let caption = if text.is_empty() {
        format!(
            "<span class=\"muted\">{}</span>",
            escape_text(empty_label)
        )
    } else {
        escape_text(text)
    };
    if is_row {
        format!(
            "<figure class=\"note-media img-text-row\"><div class=\"itr-img\">{}</div><figcaption class=\"itr-text\">{}</figcaption></figure>",
            img, caption
        )
    } else {
        format!(
            "<figure class=\"note-media img-text-card\">{img}<figcaption class=\"itc-text\">{caption}</figcaption></figure>"
        )
    }
}

/// 视频臂（下沉 A）：文件优先（data: 内嵌、
/// aria-label=文件名）、URL 形过 http(s) 收紧
/// 白名单（iOS 旧全集白名单放行 mailto/相对
/// 引用，本统一收紧；aria-label=安全 URL）、
/// 双形恒 `preload="metadata"`（Web 旧无
/// preload、统一补齐）；皆无出本地化无源占位
/// （标签平台注入）。`url` 原始串来源留各端
/// （Web node.url / iOS node.url→attrs 面）。
pub fn export_video_html(
    has_file: bool,
    file_name: &str,
    data_url: &str,
    url: &str,
    placeholder_label: &str,
) -> String {
    if has_file {
        return format!(
            "<div class=\"note-media note-video\"><video controls preload=\"metadata\" src=\"{}\" aria-label=\"{}\"></video></div>",
            data_url,
            escape_attr(file_name)
        );
    }
    let safe = crate::inline_html::safe_http_only_url(url.trim());
    if !safe.is_empty() {
        return format!(
            "<div class=\"note-media note-video\"><video controls preload=\"metadata\" src=\"{}\" aria-label=\"{}\"></video></div>",
            escape_attr(&safe),
            escape_attr(&safe)
        );
    }
    export_media_placeholder_html(placeholder_label)
}

/// MD 解析树导出标签（平台语言包注入）：图片失败
/// 占位词 + callout 标题表（键 = 变体名或解析树
/// 给出的 `md.callout.*` 键，平台双键同填）。
#[derive(Debug, Clone, Default)]
pub struct ExportMdTreeLabels {
    pub img_failed: String,
    pub callout_titles: std::collections::HashMap<String, String>,
}

/// MD 源段落 → HTML（双态 MD 内容的导出面单源，
/// 线 AE）：解析走 core `parse_md_document`（与
/// 编辑页预览同树），块形逐项对 iOS
/// ExportMdTree（标题梯/段落/代码/块公式/引用
/// 递归/标注变体/列表任务项/表格/脚注/分隔
/// 线）；行内段经 Node 转换复用 `inlines_to_html`
/// 单源，图片段独立成图（attachment:// 经文件
/// 表出 data:、URL 过图片白名单、皆无出占位，
/// 不留死引用），display 公式段独立成块。任务
/// 项出 li>input[type=checkbox]（Web 编辑面
/// MdPreview 同形；iOS 圆形勾选面为其编辑面
/// 同形、双端分叉登记）。折叠标注恒展开（静
/// 态文档内容完整优先，与 iOS 同口径）。
pub fn export_md_tree_html(
    text: &str,
    files: &std::collections::HashMap<
        String,
        crate::export_md::ExportMdFile,
    >,
    nested_code: bool,
    note_class: bool,
    labels: &ExportMdTreeLabels,
) -> String {
    export_md_tree_html_with_options(
        text,
        files,
        nested_code,
        note_class,
        labels,
        crate::export_image::ExportImageOptions::default(),
    )
}

/// 带图片选项版（线 AS）：HTML 与 MD 同享重
/// 压缩单点（选项开同压、关时逐字节不变）；
/// PDF 路径不经本面。
pub fn export_md_tree_html_with_options(
    text: &str,
    files: &std::collections::HashMap<
        String,
        crate::export_md::ExportMdFile,
    >,
    nested_code: bool,
    note_class: bool,
    labels: &ExportMdTreeLabels,
    image_opts: crate::export_image::ExportImageOptions,
) -> String {
    let ctx = MdTreeCtx {
        files,
        nested_code,
        note_class,
        labels,
        image_opts,
    };
    crate::md::parse_md_document(text)
        .iter()
        .map(|b| md_block_html(b, &ctx, false))
        .collect()
}

struct MdTreeCtx<'a> {
    files: &'a std::collections::HashMap<
        String,
        crate::export_md::ExportMdFile,
    >,
    nested_code: bool,
    note_class: bool,
    labels: &'a ExportMdTreeLabels,
    image_opts: crate::export_image::ExportImageOptions,
}

fn md_block_html(
    b: &crate::md::MdBlock,
    ctx: &MdTreeCtx,
    nested: bool,
) -> String {
    use crate::md::MdBlock;
    match b {
        MdBlock::Heading { level, segs, .. } => {
            export_heading_html(
                *level as i64,
                if nested {
                    "md-tree"
                } else {
                    "note-text note-heading md-tree"
                },
                &md_segs_html(segs, ctx),
            )
        }
        MdBlock::Para { segs } => {
            let inner = md_segs_html(segs, ctx);
            if inner.is_empty() {
                String::new()
            } else {
                export_paragraph_html(
                    if nested {
                        "md-para"
                    } else {
                        "note-text note-paragraph"
                    },
                    &inner,
                )
            }
        }
        MdBlock::Code { lang, code } => export_code_block_html(
            code,
            ctx.nested_code,
            lang.as_deref(),
        ),
        MdBlock::Math { tex } => {
            let m = export_math_html(tex, true);
            if nested {
                m
            } else {
                format!("<div class=\"note-text\">{m}</div>")
            }
        }
        MdBlock::Quote { blocks } => {
            let inner: String = blocks
                .iter()
                .map(|b| md_block_html(b, ctx, true))
                .collect();
            export_quote_html(&inner, !nested)
        }
        MdBlock::Callout {
            style,
            title,
            blocks,
            ..
        } => {
            let v = crate::inline_atom::normalize_callout_variant(
                Some(style),
            );
            let title = if title.is_empty() {
                ctx.labels
                    .callout_titles
                    .get(v)
                    .cloned()
                    .unwrap_or_default()
            } else if let Some(t) =
                ctx.labels.callout_titles.get(title)
            {
                t.clone()
            } else if title.starts_with("md.callout.") {
                // 解析树默认标题键未入表：回变体默认
                // 标题，不泄漏键名。
                ctx.labels
                    .callout_titles
                    .get(v)
                    .cloned()
                    .unwrap_or_default()
            } else {
                title.clone()
            };
            let inner: String = blocks
                .iter()
                .map(|b| md_block_html(b, ctx, true))
                .collect();
            export_callout_html(v, &title, &inner)
        }
        MdBlock::List {
            ordered,
            start,
            items,
        } => md_list_html(*ordered, *start, items, ctx),
        MdBlock::Table { head, align, rows } => {
            md_table_html(head, align, rows, ctx)
        }
        MdBlock::Divider => {
            export_divider_html(ctx.note_class, !nested)
        }
        MdBlock::Footnotes { items } => {
            let mut s =
                String::from("<div class=\"md-footnotes\">");
            for (i, item) in items.iter().enumerate() {
                s.push_str("<div class=\"md-fn\">");
                s.push_str(&format!(
                    "<span class=\"md-fn-num\">{}. </span>",
                    i + 1
                ));
                s.push_str("<span class=\"md-fn-body\">");
                for b in &item.blocks {
                    s.push_str(&md_block_html(b, ctx, true));
                }
                s.push_str("</span>");
                if !item.ref_ids.is_empty() {
                    s.push(' ');
                    s.push_str(
                        &item
                            .ref_ids
                            .iter()
                            .map(|_| {
                                "<span class=\"md-fn-back\">↩</span>"
                            })
                            .collect::<Vec<_>>()
                            .join(" "),
                    );
                }
                s.push_str("</div>");
            }
            s.push_str("</div>");
            s
        }
    }
}

fn md_list_html(
    ordered: bool,
    start: u64,
    items: &[crate::md::MdItem],
    ctx: &MdTreeCtx,
) -> String {
    let tag = if ordered { "ol" } else { "ul" };
    let mut s = if ordered && start > 1 {
        format!("<ol start=\"{start}\">")
    } else {
        format!("<{tag}>")
    };
    for item in items {
        let mut body = md_segs_html(&item.segs, ctx);
        for b in &item.sub {
            body.push_str(&md_block_html(b, ctx, true));
        }
        match item.checked {
            Some(c) => {
                s.push_str(&format!(
                    "<li><input type=\"checkbox\" disabled{}>{}</li>",
                    if c { " checked" } else { "" },
                    body
                ));
            }
            None => {
                s.push_str("<li>");
                s.push_str(&body);
                s.push_str("</li>");
            }
        }
    }
    s.push_str(&format!("</{tag}>"));
    s
}

fn md_table_html(
    head: &[Vec<crate::md::InlineSeg>],
    align: &[u8],
    rows: &[Vec<Vec<crate::md::InlineSeg>>],
    ctx: &MdTreeCtx,
) -> String {
    let align = |ci: usize| match align.get(ci) {
        Some(1) => "center",
        Some(2) => "right",
        _ => "left",
    };
    let mut s = String::from(
        "<div class=\"md-table-wrap\"><table class=\"md-table\"><thead><tr>",
    );
    for (ci, cell) in head.iter().enumerate() {
        s.push_str(&format!(
            "<th style=\"text-align:{}\">{}</th>",
            align(ci),
            md_segs_html(cell, ctx)
        ));
    }
    s.push_str("</tr></thead><tbody>");
    for row in rows {
        s.push_str("<tr>");
        for (ci, cell) in row.iter().enumerate() {
            s.push_str(&format!(
                "<td style=\"text-align:{}\">{}</td>",
                align(ci),
                md_segs_html(cell, ctx)
            ));
        }
        s.push_str("</tr>");
    }
    s.push_str("</tbody></table></div>");
    s
}

/// 公式面单源：MathML（render_mathml），硬错
/// 误回退原码面（$ 定界保留，与编辑器失败呈
/// 现同为可见原码）。typed mathBlock/formula
/// 块臂与 MD 解析树共用。
pub fn export_math_html(tex: &str, display: bool) -> String {
    match crate::mathml::render_mathml(tex, display) {
        Ok(ml) => format!(
            "<span class=\"{}\">{}</span>",
            if display { "math-display" } else { "math-inline" },
            ml
        ),
        Err(_) => {
            let src = if display {
                format!("$${tex}$$")
            } else {
                format!("${tex}$")
            };
            format!(
                "<span class=\"math-source\">{}</span>",
                escape_text(&src)
            )
        }
    }
}

fn md_image_html(src: &str, ctx: &MdTreeCtx) -> String {
    let fid = src.strip_prefix("attachment://").unwrap_or(src);
    if let Some(f) = ctx.files.get(fid) {
        return export_img_html(
            "md-image",
            &crate::export_image::recompress_data_url(
                &f.data_url,
                ctx.image_opts,
            ),
            &f.name,
        );
    }
    let safe = crate::inline_html::safe_image_url(src);
    if safe.is_empty() {
        export_media_placeholder_html(&ctx.labels.img_failed)
    } else {
        export_img_html(
            "md-image",
            &escape_attr(&crate::export_image::recompress_data_url(
                &safe,
                ctx.image_opts,
            )),
            "",
        )
    }
}

/// 段内分组（与 iOS segsHTML 同规）：Image 段
/// 独立成图、display 公式独立成块、Wiki/脚注
/// 引用/上下标/硬换行直出，余者聚成 Node 组经
/// inlines_to_html 单源渲染。
fn md_segs_html(
    segs: &[crate::md::InlineSeg],
    ctx: &MdTreeCtx,
) -> String {
    use crate::md::InlineSeg;
    let mut out = String::new();
    let mut cur: Vec<crate::model::Node> = Vec::new();
    let mut flush = |cur: &mut Vec<crate::model::Node>,
                     out: &mut String| {
        if !cur.is_empty() {
            out.push_str(&crate::inline_html::inlines_to_html(cur));
            cur.clear();
        }
    };
    for seg in segs {
        match seg {
            InlineSeg::Image { src, .. } => {
                flush(&mut cur, &mut out);
                out.push_str(&md_image_html(src, ctx));
            }
            InlineSeg::Math { tex, display, .. }
                if *display =>
            {
                flush(&mut cur, &mut out);
                out.push_str(&export_math_html(tex, true));
            }
            InlineSeg::Wiki { label, .. } => {
                flush(&mut cur, &mut out);
                out.push_str(&format!(
                    "<span class=\"wiki-link\">{}</span>",
                    escape_text(label)
                ));
            }
            InlineSeg::FootRef {
                id,
                ref_id,
                number,
            } => {
                flush(&mut cur, &mut out);
                out.push_str(&format!(
                    "<sup class=\"footnote-ref\"><a href=\"#{}\" id=\"{}\">{}</a></sup>",
                    escape_attr(id),
                    escape_attr(ref_id),
                    number
                ));
            }
            InlineSeg::Sup(s) => {
                flush(&mut cur, &mut out);
                out.push_str(&format!(
                    "<sup>{}</sup>",
                    escape_text(s)
                ));
            }
            InlineSeg::Sub(s) => {
                flush(&mut cur, &mut out);
                out.push_str(&format!(
                    "<sub>{}</sub>",
                    escape_text(s)
                ));
            }
            InlineSeg::Break => {
                flush(&mut cur, &mut out);
                out.push_str("<br>");
            }
            _ => {
                md_seg_to_nodes(seg, MdMarks::default(), &mut cur);
            }
        }
    }
    flush(&mut cur, &mut out);
    out
}

#[derive(Clone, Copy, Default)]
struct MdMarks {
    bold: bool,
    italic: bool,
    underline: bool,
    strikethrough: bool,
    code: bool,
    highlight: bool,
}

fn md_text_node(text: &str, m: MdMarks) -> crate::model::Node {
    crate::model::Node {
        text: Some(text.to_string()),
        bold: m.bold.then_some(true),
        italic: m.italic.then_some(true),
        underline: m.underline.then_some(true),
        strikethrough: m.strikethrough.then_some(true),
        code: m.code.then_some(true),
        highlight: m.highlight.then_some(true),
        ..Default::default()
    }
}

/// InlineSeg → Node（标记累积；字面段 Del/
/// Highlight/Code 内容不作嵌套解析，与解析层
/// stash 口径同）。
fn md_seg_to_nodes(
    seg: &crate::md::InlineSeg,
    m: MdMarks,
    out: &mut Vec<crate::model::Node>,
) {
    use crate::md::InlineSeg;
    match seg {
        InlineSeg::Text(s) => out.push(md_text_node(s, m)),
        InlineSeg::Code(s) => out.push(md_text_node(
            s,
            MdMarks { code: true, ..m },
        )),
        InlineSeg::Strong(kids) => {
            for k in kids {
                md_seg_to_nodes(
                    k,
                    MdMarks { bold: true, ..m },
                    out,
                );
            }
        }
        InlineSeg::Em(kids) => {
            for k in kids {
                md_seg_to_nodes(
                    k,
                    MdMarks { italic: true, ..m },
                    out,
                );
            }
        }
        InlineSeg::Underline(kids) => {
            for k in kids {
                md_seg_to_nodes(
                    k,
                    MdMarks { underline: true, ..m },
                    out,
                );
            }
        }
        InlineSeg::Del(s) => out.push(md_text_node(
            s,
            MdMarks { strikethrough: true, ..m },
        )),
        InlineSeg::Highlight(s) => out.push(md_text_node(
            s,
            MdMarks { highlight: true, ..m },
        )),
        InlineSeg::Link { href, children } => {
            let mut kids = Vec::new();
            for k in children {
                md_seg_to_nodes(k, m, &mut kids);
            }
            out.push(crate::model::Node {
                node_type: Some("link".to_string()),
                url: Some(href.clone()),
                children: Some(kids),
                ..Default::default()
            });
        }
        InlineSeg::Math { tex, display, .. } => {
            out.push(crate::model::Node {
                node_type: Some(
                    if *display { "mathBlock" } else { "formula" }
                        .to_string(),
                ),
                children: Some(vec![md_text_node(
                    tex,
                    MdMarks::default(),
                )]),
                ..Default::default()
            });
        }
        InlineSeg::Atom {
            kind,
            callout_type,
            attrs,
            children,
        } => {
            let mut kids = Vec::new();
            for k in children {
                md_seg_to_nodes(k, MdMarks::default(), &mut kids);
            }
            let node_attrs: crate::model::Attrs = attrs
                .get("attrs")
                .and_then(|a| {
                    serde_json::from_value(a.clone()).ok()
                })
                .unwrap_or_default();
            out.push(crate::model::Node {
                node_type: Some(kind.clone()),
                callout_type: callout_type.clone(),
                attrs: node_attrs,
                url: attrs
                    .get("url")
                    .and_then(|v| v.as_str())
                    .map(str::to_string),
                children: Some(kids),
                ..Default::default()
            });
        }
        // 直出面段（Image/Wiki/FootRef/Sup/Sub/
        // Break）顶层由 md_segs_html 分组承接；
        // 嵌标记容器内出现时以文本面保字不丢。
        InlineSeg::Image { alt, .. } => {
            out.push(md_text_node(alt, m))
        }
        InlineSeg::Wiki { label, .. } => {
            out.push(md_text_node(label, m))
        }
        InlineSeg::FootRef { number, .. } => {
            out.push(md_text_node(&number.to_string(), m))
        }
        InlineSeg::Sup(s) | InlineSeg::Sub(s) => {
            out.push(md_text_node(s, m))
        }
        InlineSeg::Break => out.push(md_text_node("\n", m)),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// 金值表：逐臂与下沉前双端模板逐字对照
    /// （Web block_html / iOS ExportBlocks 现行形）。
    #[test]
    fn arm_templates_golden() {
        assert_eq!(
            export_heading_html(3, "note-text note-heading", "标题"),
            "<div class=\"note-text note-heading\"><h3>标题</h3></div>"
        );
        // level 钳 1..6 双向。
        assert_eq!(
            export_heading_html(9, "note-text note-heading", "超界"),
            "<div class=\"note-text note-heading\"><h6>超界</h6></div>"
        );
        assert_eq!(
            export_heading_html(0, "md-tree", "低"),
            "<div class=\"md-tree\"><h1>低</h1></div>"
        );
        assert_eq!(
            export_paragraph_html("note-text note-paragraph", "正文"),
            "<div class=\"note-text note-paragraph\">正文</div>"
        );
        assert_eq!(
            export_paragraph_html("md-para", "嵌套"),
            "<div class=\"md-para\">嵌套</div>"
        );
        assert_eq!(
            export_quote_html("引<br>言", true),
            "<div class=\"note-text\"><blockquote>引<br>言</blockquote></div>"
        );
        assert_eq!(
            export_quote_html("嵌套引", false),
            "<blockquote>嵌套引</blockquote>"
        );
        // todo 双勾形分叉参数承接；未办不读 check_html。
        assert_eq!(
            export_todo_html(true, "✓", "待办"),
            "<div class=\"note-text note-todo is-checked\"><span class=\"todo-checkbox is-checked\" aria-hidden=\"true\">✓</span><span class=\"todo-text\">待办</span></div>"
        );
        assert_eq!(
            export_todo_html(
                true,
                "<span class=\"todo-check\">✓</span>",
                "待办"
            ),
            "<div class=\"note-text note-todo is-checked\"><span class=\"todo-checkbox is-checked\" aria-hidden=\"true\"><span class=\"todo-check\">✓</span></span><span class=\"todo-text\">待办</span></div>"
        );
        assert_eq!(
            export_todo_html(false, "✓", "未办"),
            "<div class=\"note-text note-todo\"><span class=\"todo-checkbox\" aria-hidden=\"true\"></span><span class=\"todo-text\">未办</span></div>"
        );
        assert_eq!(
            export_decorative_divider_html("节<一>"),
            "<div class=\"note-text note-decorative-divider\"><hr><span>节&lt;一&gt;</span></div>"
        );
        assert_eq!(
            export_list_html(true, 3, &["甲".into(), "乙".into()]),
            "<ol start=\"3\"><li>甲</li><li>乙</li></ol>"
        );
        assert_eq!(
            export_list_html(true, 1, &["首".into()]),
            "<ol><li>首</li></ol>"
        );
        assert_eq!(
            export_list_html(false, 5, &[]),
            "<ul></ul>"
        );
        assert_eq!(
            export_img_html(
                "standalone-image",
                "data:image/png;base64,AAA=",
                "图\"1\".png"
            ),
            "<img class=\"standalone-image\" src=\"data:image/png;base64,AAA=\" alt=\"图&quot;1&quot;.png\">"
        );
        assert_eq!(
            export_media_placeholder_html("图片未能导出"),
            "<div class=\"media-placeholder\">图片未能导出</div>"
        );
        assert_eq!(
            export_callout_html("warning", "警告", "正文"),
            "<div class=\"note-callout\" style=\"background:var(--callout-warning-bg)\"><div class=\"callout-header\"><span class=\"callout-icon\" aria-hidden=\"true\" style=\"color:var(--callout-warning-icon)\">!</span><span class=\"callout-title\">警告</span></div><div class=\"callout-body\">正文</div></div>"
        );
        // code / divider 分叉双形；lang 落 data-lang
        // chip + language- 类，无语言/非法恒旧形。
        assert_eq!(
            export_code_block_html("a<b", false, None),
            "<pre>a&lt;b</pre>"
        );
        assert_eq!(
            export_code_block_html("a<b", true, None),
            "<pre><code>a&lt;b</code></pre>"
        );
        assert_eq!(
            export_code_block_html("a<b", true, Some("rust")),
            "<pre data-lang=\"rust\"><code class=\"language-rust\">a&lt;b</code></pre>"
        );
        assert_eq!(
            export_code_block_html("a<b", false, Some("rust ignore")),
            "<pre data-lang=\"rust\" class=\"language-rust\">a&lt;b</pre>"
        );
        assert_eq!(
            export_code_block_html("a<b", true, Some("`x`")),
            "<pre><code>a&lt;b</code></pre>"
        );
        assert_eq!(
            export_divider_html(false, true),
            "<div class=\"note-text\"><hr></div>"
        );
        assert_eq!(
            export_divider_html(true, true),
            "<div class=\"note-text\"><hr class=\"note-divider\"></div>"
        );
        assert_eq!(
            export_divider_html(true, false),
            "<hr class=\"note-divider\">"
        );
        assert_eq!(
            export_figure_html(
                "note-media note-image",
                "<img class=\"standalone-image\" src=\"data:,\" alt=\"\">"
            ),
            "<figure class=\"note-media note-image\"><img class=\"standalone-image\" src=\"data:,\" alt=\"\"></figure>"
        );
        assert_eq!(
            export_gallery_html("画廊", "<img>"),
            "<div class=\"note-media gallery-grid\" aria-label=\"画廊\"><img></div>"
        );
    }

    /// 种子音乐卡未解析骨架（用户 2026-12-09 裁
    /// 定）：判定锁行为——种子形（loading +
    /// meta 空 + URL）恒骨架；已解析（title 在）
    /// / error / input / fileId / 无 URL 逐项负
    /// 对照不入骨架（已解析不回退、其余面维持
    /// 既有臂）。模板锁形态：封面占位 + 三行
    /// 75/50/35 与编辑页骨架逐项同构，URL 只
    /// 入锚属性、不作标题文本出现（旧 URL 卡
    /// 分叉的负对照）。
    #[test]
    fn music_skeleton_predicate_and_template() {
        // 种子四卡形（dm3/dm5/dm7/dm9 同构）。
        assert!(music_card_export_is_skeleton(
            "loading",
            "",
            "https://163cn.tv/7ceoWN8",
            false
        ));
        for (status, title, url, has_file) in [
            // 已解析：title 在、哪怕 status 仍
            // loading 也不回退骨架。
            ("loading", "月亮代表谁的心", "https://x.example/s", false),
            ("ready", "歌名", "https://x.example/s", false),
            // 其余未解析面不入本判。
            ("error", "", "https://x.example/s", false),
            ("input", "", "https://x.example/s", false),
            ("", "", "https://x.example/s", false),
            // 无 URL / 音频附件文件行。
            ("loading", "", "", false),
            ("loading", "", "  ", false),
            ("loading", "", "https://x.example/s", true),
        ] {
            assert!(
                !music_card_export_is_skeleton(
                    status, title, url, has_file
                ),
                "{status}/{title}/{url}/{has_file}"
            );
        }
        let html = export_music_skeleton_html(
            "https://163cn.tv/7ceoWN8",
        );
        for want in [
            "note-media note-link-card note-music-card",
            "link-card-skeleton-cover",
            "link-card-skeleton-body",
            "style=\"width:75%\"",
            "style=\"width:50%\"",
            "style=\"width:35%\"",
            "href=\"https://163cn.tv/7ceoWN8\"",
        ] {
            assert!(html.contains(want), "missing {want}: {html}");
        }
        assert_eq!(
            html.matches("link-card-skeleton-line").count(),
            3,
            "{html}"
        );
        // 负对照：无标题/来源/URL 文本面（旧 URL
        // 卡形态复现即红）；URL 只在锚属性出现。
        for banned in ["lkc-title", "lkc-source", "🎵", ">https://"] {
            assert!(!html.contains(banned), "leaked {banned}: {html}");
        }
        // 不安全 URL：纯骨架无锚（白名单同卡臂）。
        let bad = export_music_skeleton_html("javascript:alert(1)");
        assert!(bad.contains("link-card-skeleton"), "{bad}");
        assert!(!bad.contains("<a "), "{bad}");
        assert!(!bad.contains("javascript:"), "{bad}");
    }

    /// 卡臂金值（下沉 A）：统一输出逐字钉值；
    /// 与下沉前双端模板的 diff 逐项由
    /// `card_arms_unification_diffs` 对照转写账
    /// 锁定（统一项：哔哩哔哩隐双端、has-cover
    /// 双端、meta 拼法、图文 URL 回退、video
    /// 文件优先/白名单收紧/preload/aria-label）。
    #[test]
    fn card_arms_golden() {
        // 链接卡：封面在位 has-cover + 哔哩哔哩
        // 副标题隐（统一项双生效）。
        assert_eq!(
            export_link_card_html(
                false,
                "https://www.bilibili.com/video/BV1",
                "视频题",
                "",
                "副标题",
                "哔哩哔哩",
                "video",
                "https://img.example/c.png",
                "音乐链接",
                "网页链接",
            ),
            "<div class=\"note-media note-link-card\"><a class=\"lkc-link\" href=\"https://www.bilibili.com/video/BV1\" target=\"_blank\" rel=\"noopener noreferrer\"><span class=\"lkc-card\"><span class=\"lkc-cover\"><img class=\"lkc-cover-image\" src=\"https://img.example/c.png\" alt=\"\"></span><span class=\"lkc-body has-cover\"><span class=\"lkc-title\">视频题</span><span class=\"lkc-source\"><span class=\"lkc-source-icon\">🔗</span><span class=\"lkc-source-dot\"></span><span class=\"lkc-source-text\">哔哩哔哩</span></span></span></span></a></div>"
        );
        // 音乐卡：无封面、无来源、标题回退 URL；
        // 非哔哩哔哩副标题保留。
        assert_eq!(
            export_link_card_html(
                true,
                "https://music.example/s",
                "",
                "",
                "歌手",
                "",
                "",
                "",
                "音乐链接",
                "网页链接",
            ),
            "<div class=\"note-media note-link-card note-music-card\"><a class=\"lkc-link\" href=\"https://music.example/s\" target=\"_blank\" rel=\"noopener noreferrer\"><span class=\"lkc-card\"><span class=\"lkc-body\"><span class=\"lkc-title\">https://music.example/s</span><span class=\"lkc-subtitle\">歌手</span><span class=\"lkc-source\"><span class=\"lkc-source-icon\">🎵</span></span></span></span></a></div>"
        );
        // URL 不过白名单：无锚、标题回退类型词。
        assert_eq!(
            export_link_card_html(
                false,
                "javascript:alert(1)",
                "",
                "",
                "",
                "",
                "",
                "",
                "音乐链接",
                "网页链接",
            ),
            "<div class=\"note-media note-link-card\"><span class=\"lkc-card\"><span class=\"lkc-body\"><span class=\"lkc-title\">网页链接</span><span class=\"lkc-source\"><span class=\"lkc-source-icon\">🔗</span></span></span></span></div>"
        );
        // 文件卡：双在 meta、下载锚。
        assert_eq!(
            export_file_card_html(
                true,
                "报告.pdf",
                "application/pdf",
                2048,
                "data:application/pdf;base64,AAA=",
                "",
                "附件",
                "下载",
            ),
            "<div class=\"note-media attachment-card\"><a href=\"data:application/pdf;base64,AAA=\" download=\"报告.pdf\"><span class=\"attachment-icon\">📎</span><span class=\"attachment-info\"><span class=\"attachment-name\">报告.pdf</span><span class=\"attachment-meta\">application/pdf · 2.0 KB</span></span><span class=\"attachment-hint\">下载</span></a></div>"
        );
        // 文件卡：size=0 仅 mime（统一拼法）；
        // 文件缺失走节点名、无锚无 meta。
        assert_eq!(
            export_file_card_html(
                true,
                "空.bin",
                "application/octet-stream",
                0,
                "data:,",
                "",
                "附件",
                "下载",
            ),
            "<div class=\"note-media attachment-card\"><a href=\"data:,\" download=\"空.bin\"><span class=\"attachment-icon\">📎</span><span class=\"attachment-info\"><span class=\"attachment-name\">空.bin</span><span class=\"attachment-meta\">application/octet-stream</span></span><span class=\"attachment-hint\">下载</span></a></div>"
        );
        assert_eq!(
            export_file_card_html(
                false,
                "",
                "",
                0,
                "",
                "节点名.pdf",
                "附件",
                "下载",
            ),
            "<div class=\"note-media attachment-card\"><span class=\"attachment-card-inner\"><span class=\"attachment-icon\">📎</span><span class=\"attachment-info\"><span class=\"attachment-name\">节点名.pdf</span></span><span class=\"attachment-hint\">下载</span></span></div>"
        );
        // 图文卡：URL 回退（统一补齐）+ 空文案。
        assert_eq!(
            export_img_text_html(
                false,
                "",
                "暂无文字",
                "图片未能导出",
                "",
                "",
                "https://img.example/a.png",
            ),
            "<figure class=\"note-media img-text-card\"><img class=\"itc-image\" src=\"https://img.example/a.png\" alt=\"\"><figcaption class=\"itc-text\"><span class=\"muted\">暂无文字</span></figcaption></figure>"
        );
        // 图文行：文件图 + 正文转义。
        assert_eq!(
            export_img_text_html(
                true,
                "图<文>",
                "暂无文字",
                "图片未能导出",
                "data:image/png;base64,AAA=",
                "图.png",
                "",
            ),
            "<figure class=\"note-media img-text-row\"><div class=\"itr-img\"><img class=\"itr-image\" src=\"data:image/png;base64,AAA=\" alt=\"图.png\"></div><figcaption class=\"itr-text\">图&lt;文&gt;</figcaption></figure>"
        );
        // 图文卡皆无：占位。
        assert_eq!(
            export_img_text_html(
                false,
                "文",
                "暂无文字",
                "图片未能导出",
                "",
                "",
                "javascript:alert(1)",
            ),
            "<figure class=\"note-media img-text-card\"><div class=\"media-placeholder\">图片未能导出</div><figcaption class=\"itc-text\">文</figcaption></figure>"
        );
        // video：文件优先于 URL、preload +
        // aria-label 双在。
        assert_eq!(
            export_video_html(
                true,
                "录像.mp4",
                "data:video/mp4;base64,BBBB",
                "https://example.com/clip.mp4",
                "视频无来源",
            ),
            "<div class=\"note-media note-video\"><video controls preload=\"metadata\" src=\"data:video/mp4;base64,BBBB\" aria-label=\"录像.mp4\"></video></div>"
        );
        assert_eq!(
            export_video_html(
                false,
                "",
                "",
                "https://example.com/clip.mp4",
                "视频无来源",
            ),
            "<div class=\"note-media note-video\"><video controls preload=\"metadata\" src=\"https://example.com/clip.mp4\" aria-label=\"https://example.com/clip.mp4\"></video></div>"
        );
        // video：mailto/相对引用收紧后占位
        // （统一项负对照）。
        assert_eq!(
            export_video_html(
                false,
                "",
                "",
                "mailto:a@b.c",
                "视频无来源",
            ),
            "<div class=\"media-placeholder\">视频无来源</div>"
        );
    }

    /// cardLayout 导出认声明（二期）：非默认令
    /// 牌挂类、结构不变；无声明/未知令牌/apply
    /// 不命中与默认臂逐字相等（逐像素不变负对
    /// 照）；副题平台名隐、作者保留。
    #[test]
    fn link_card_styled_recognizes_declaration() {
        let args = (
            true,
            "https://y.qq.com/song/1",
            "歌名",
            "",
            "周杰伦",
            "QQ音乐",
            "",
            "https://img.example/c.png",
            "音乐链接",
            "网页链接",
        );
        let plain = export_link_card_html(
            args.0, args.1, args.2, args.3, args.4, args.5,
            args.6, args.7, args.8, args.9,
        );
        let styled = |layouts: &str| {
            export_link_card_html_styled(
                args.0, args.1, args.2, args.3, args.4,
                args.5, args.6, args.7, args.8, args.9,
                layouts,
            )
        };
        // 方图变体 E：令牌类全挂、副题作者保留。
        let square = styled(
            r#"[{"version":1,"variants":[{"apply":{"cardTypes":["musicCard"],"hosts":["qq.com"]},"layout":"top","coverRatio":"1:1","source":"badge","radius":"m","density":"compact","tone":"platform"}]}]"#,
        );
        assert!(square.starts_with(
            "<div class=\"note-media note-link-card \
             note-music-card lkc-layout-top lkc-ratio-1-1 \
             lkc-source-badge lkc-radius-m \
             lkc-density-compact lkc-tone-platform lkc-has-cover\">"
        ), "{square}");
        assert!(square.contains("lkc-subtitle\">周杰伦<"), "{square}");
        // 负对照组：无声明/坏 JSON/未知令牌全降
        // 级/卡型不命中/域名不命中 → 逐字默认。
        for layouts in [
            "[]",
            "not json",
            r#"[{"version":1,"variants":[{"layout":"diagonal","coverRatio":"3:2"}]}]"#,
            r#"[{"version":1,"variants":[{"apply":{"cardTypes":["link-card"]},"layout":"row"}]}]"#,
            r#"[{"version":1,"variants":[{"apply":{"hosts":["xiaohongshu.com"]},"layout":"row"}]}]"#,
            r#"[{"version":99,"variants":[{"layout":"row"}]}]"#,
        ] {
            assert_eq!(styled(layouts), plain, "{layouts}");
        }
        // 副题只认作者：平台占位名不入导出。
        let platform_sub = export_link_card_html(
            true, args.1, "歌名", "", "QQ音乐分享",
            "QQ音乐", "", "", args.8, args.9,
        );
        assert!(
            !platform_sub.contains("lkc-subtitle"),
            "{platform_sub}"
        );
    }

    /// 往返探针（cargo 面）：行内渲染 → 块模板 →
    /// 行内回读，标记与文本不丢；模板壳不吞 inner
    /// （负对照：inner 原样出现在输出中恰一次）。
    #[test]
    fn inner_roundtrip_through_templates() {
        let nodes: Vec<crate::model::Node> =
            serde_json::from_str(
                r#"[{"text":"普通 "},{"text":"加粗","bold":true},{"text":" 尾"}]"#,
            )
            .unwrap();
        let inner = crate::inline_html::inlines_to_html(&nodes);
        for html in [
            export_heading_html(2, "note-text note-heading", &inner),
            export_paragraph_html("note-text note-paragraph", &inner),
            export_quote_html(&inner, true),
            export_todo_html(true, "✓", &inner),
            export_list_html(false, 1, std::slice::from_ref(&inner)),
        ] {
            assert_eq!(html.matches(&inner).count(), 1, "{html}");
        }
        let back = crate::inline_html::html_to_inlines(&inner);
        let text: String = back
            .iter()
            .filter_map(|n| n.text.clone())
            .collect();
        assert_eq!(text, "普通 加粗 尾");
        assert!(back.iter().any(|n| n.bold == Some(true)));
    }

    /// MD 解析树导出（线 AE）：表格/块公式/标注/
    /// 任务列表/脚注/图片段逐块成形，顺序与源
    /// 一致；负对照：源符号（| 分隔、$$ 定界、
    /// [!WARNING] 标记）不字面泄漏、死引用
    /// attachment:// 不残留。
    #[test]
    fn md_tree_export_golden() {
        let mut files = std::collections::HashMap::new();
        files.insert(
            "img1".to_string(),
            crate::export_md::ExportMdFile {
                name: "图.png".into(),
                mime: "image/png".into(),
                data_url: "data:image/png;base64,AAA=".into(),
            },
        );
        let mut titles = std::collections::HashMap::new();
        titles.insert("warning".to_string(), "警告".to_string());
        let labels = ExportMdTreeLabels {
            img_failed: "图片未能导出".into(),
            callout_titles: titles,
        };
        let src = "## 树标题\n\n正文 **粗** 与 $x^2$ 式\n\n\
                   | 名称 | 数值 |\n| --- | ---: |\n| 甲 | 1 |\n\n\
                   $$E=mc^2$$\n\n> [!WARNING]\n> 注意这行\n\n\
                   - [x] 已办\n- [ ] 未办\n\n\
                   ![图](attachment://img1)\n\n\
                   脚注引用[^a]\n\n[^a]: 脚注体";
        let html = export_md_tree_html(src, &files, false, false, &labels);
        for want in [
            "<h2>树标题</h2>",
            "<b>粗</b>",
            "mn-atom-formula",
            "<msup><mi>x</mi><mn>2</mn></msup>",
            "<table class=\"md-table\">",
            "<th style=\"text-align:left\">名称</th>",
            "<td style=\"text-align:right\">1</td>",
            "math-display",
            "note-callout",
            "<span class=\"callout-title\">警告</span>",
            "注意这行",
            "<input type=\"checkbox\" disabled checked>",
            "<input type=\"checkbox\" disabled>",
            "src=\"data:image/png;base64,AAA=\"",
            "footnote-ref",
            "md-footnotes",
            "脚注体",
        ] {
            assert!(html.contains(want), "missing {want}: {html}");
        }
        for banned in ["| ---", "$$", "[!WARNING]", "attachment://"] {
            assert!(!html.contains(banned), "leaked {banned}: {html}");
        }
        // 顺序守恒：标题 < 表格 < 公式 < 标注 < 列表。
        let pos = |n: &str| html.find(n).unwrap();
        assert!(pos("树标题") < pos("md-table"));
        assert!(pos("md-table") < pos("math-display"));
        assert!(pos("math-display") < pos("note-callout"));
        assert!(pos("note-callout") < pos("已办"));
    }
}

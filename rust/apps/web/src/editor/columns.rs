//! 双栏分界：规范估高 + layout 锚归一（原版 editorBlockHeight
//! 回退表与 normalizeColumnLayout 口径）。分界是文档内容
//! 的确定性纯函数，不依赖实测高、加载状态或会话。

use super::*;

/// 文本显示宽（全角=1、ASCII=0.5）：规范栏宽下正文
/// 16px、栏内文本宽约 640px（1440 桌面双栏实测），
/// 一行约 40 个全角字。估高只求与渲染高同量级同序，
/// 不追求逐像素——但种类间的高差必须真实：旧表把一切
/// 非卡块按源码字数/44 折行，表格源码 70 字估 78px、
/// 渲染 197px，公式/代码/引用/callout/标题/分隔线
/// 全估成一段短文 53px，分界遂按假高平衡——种子混搭
/// 篇左栏实高 371、右栏 496，右栏顶还压着一截尾随空
/// 段（云端实测两列错位）。现按 editor.css/tokens 的
/// 渲染几何逐类估高（行高/内距/面框与 CSS 同源数值，
/// 改几何须同步此处），仍为内容纯函数、不读 layout。
fn display_width(text: &str) -> f64 {
    text.chars()
        .map(|c| if c.is_ascii() { 0.5 } else { 1.0 })
        .sum()
}

/// 按每行全角字数折行（显式换行逐段折、空段占一行）。
fn wrapped_lines(text: &str, per_line: f64) -> f64 {
    text.split('\n')
        .map(|seg| (display_width(seg) / per_line).ceil().max(1.0))
        .sum()
}

/// 正文段估高：行高 27.5（16px×1.72 宽屏行距）+ 段后
/// 距 8（.blk-p/.md-hit margin-bottom 0.5em）。空段
/// （尾随落点）同式一行 35.5，不再按 53 虚报。
fn text_est(text: &str) -> f64 {
    wrapped_lines(text, 40.0) * 27.5 + 8.0
}

/// 标题估高：字阶 26/21/18/17（--md-heading-*）、行高
/// 1.28（h1 1.2）+ 容器上下距 8（.md-preview.block
/// margin 4+4，子标题 margin 被首末清零）。
fn heading_est(level: u8, text: &str) -> f64 {
    let (font, lh) = match level {
        1 => (26.0, 1.2),
        2 => (21.0, 1.28),
        3 => (18.0, 1.28),
        _ => (17.0, 1.28),
    };
    wrapped_lines(text, 640.0 / font) * font * lh + 8.0
}

/// MD 源段估高（paragraph 承载源码、渲染成预览面）：
/// 逐类对齐渲染几何，尾距 4 = .md-preview.block
/// margin-bottom（与下一块 margin 折叠取大，此处按
/// 自身份计入、平衡口径足够）。
fn md_est(kind: &crate::blocks::MdKind, source: &str) -> f64 {
    use crate::blocks::MdKind;
    match kind {
        // 代码面：13px×1.6=20.8/行 + 上下内距 10×2
        // （宽屏 pre padding）+ 描边 1 + 尾距 4。
        MdKind::Code { code, .. } => code.lines().count().max(1) as f64 * 20.8 + 25.0,
        MdKind::Heading { level, text } => heading_est(*level, text),
        // 引用面：15px×1.6=24/行 + 上下内距 9×2
        // （宽屏 blockquote padding）+ 描边 1 + 尾距 4。
        MdKind::Quote(paras) => {
            paras.iter().map(|p| wrapped_lines(p, 38.0)).sum::<f64>() * 24.0 + 23.0
        }
        // Callout 面：内距 12×2 + 题头 24+5 + 正文
        // 14px×1.65=23.1/行 + 尾距 4。
        MdKind::Callout { body, .. } => {
            57.0 + body.iter().map(|p| wrapped_lines(p, 40.0)).sum::<f64>() * 23.1
        }
        // 列表：项行高同正文 + li 上下距 4，容器距 8。
        MdKind::List { items, .. } => {
            items.iter().map(|i| wrapped_lines(i, 38.0) * 27.5 + 4.0).sum::<f64>() + 8.0
        }
        // 表格：表头行 13px×1.75+内距 7×2+分隔 1
        // ≈37.8，正文行 14px×1.75+14+1≈39.5（末行无
        // 分隔）；格内折行按格宽约 20 全角字估行数。
        MdKind::Table { head, rows, .. } => {
            let row_lines = |cells: &[String]| {
                cells
                    .iter()
                    .map(|c| wrapped_lines(c, 20.0))
                    .fold(1.0f64, f64::max)
            };
            let head_h = row_lines(head) * 22.75 + 15.0;
            let body_h: f64 = rows.iter().map(|r| row_lines(r) * 24.5 + 15.0).sum();
            head_h + body_h + 4.0
        }
        // 分隔线：线 1 + 上下距 0.85em×2≈27（间距归
        // 容器，见 editor.css .md-preview.block:has(>hr)）。
        MdKind::Divider => 28.0,
        // 富文本段：块级公式面（内距 12×2 + math 上下
        // 距 11 + 式高约 18 + 尾距 4 ≈ 57，式内多行
        // 每行 +20）；余文按正文段计。
        MdKind::Rich(_) => {
            let t = source.trim();
            if t.starts_with("$$") && t.ends_with("$$") && t.len() > 4 {
                let inner = &t[2..t.len() - 2];
                let extra = inner.matches("\\\\").count() as f64 * 20.0;
                57.0 + extra
            } else {
                text_est(source)
            }
        }
    }
}

/// 块的规范估高：卡类沿用原版回退表（图片/画廊/图文
/// 卡 280，音乐/链接/嵌入卡与附件文件卡 120，带图
/// 附件 280——卡块冻结、估值不动）；文本/MD 类按上
/// 逐类几何。原版优先实测高，但实测依赖加载状态与
/// 会话，分界随之漂移；规范表使分界成为文档内容的
/// 确定性纯函数（编辑态源码与预览态同口径）。
fn est_block_height(node: &Node) -> f64 {
    match node.block_type().unwrap_or("") {
        "image" | "gallery" | "imgTextCard" | "imageTextRow" => 280.0,
        "musicCard" | "link-card" | "embedCard" => 120.0,
        "attachment" => {
            if node.image.unwrap_or(false) {
                280.0
            } else {
                120.0
            }
        }
        "divider" => 28.0,
        "heading" => heading_est(
            node.attrs.level.unwrap_or(2).clamp(1, 6) as u8,
            &node.plain_text(),
        ),
        // 待办行 min-height 34、margin 0；折行每行约 28。
        "todo" => (wrapped_lines(&node.plain_text(), 38.0) * 28.0 + 6.0).max(34.0),
        "paragraph" => {
            let text = node.plain_text();
            match moment_core::md::md_classify(&text) {
                Some(kind) => md_est(&kind, &text),
                None => text_est(&text),
            }
        }
        _ => text_est(&node.plain_text()),
    }
}

/// 无锚时的规范分界（原版 setIndependentScroll 首次启用
/// 的分法）：在 [1, len-1] 中取使左右估高最接近的分界；
/// 不足两块时全归左栏。
pub(super) fn canonical_boundary(doc: &[Node]) -> usize {
    if doc.len() < 2 {
        return doc.len();
    }
    let weights: Vec<f64> = doc.iter().map(est_block_height).collect();
    let total: f64 = weights.iter().sum();
    let mut running = 0.0f64;
    let mut split = 1usize;
    let mut best = f64::INFINITY;
    for i in 1..doc.len() {
        running += weights[i - 1];
        let diff = (total - running * 2.0).abs();
        if diff < best {
            best = diff;
            split = i;
        }
    }
    split
}

/// 锚归一化（原版 normalizeColumnLayout 的边界口径）：
/// layout.right 中按文档序第一个仍存在的块即右栏起点；
/// right 全灭时取最后一个仍存在的 left 块之后。layout
/// 形状不合（left/right 任一缺失）或两边都无存活 id 时
/// 返回 None（视同无锚，走规范分界——原版此情形会把全部
/// 块判入右栏，属病理输出，这里不从）。§2.2 类型化后名单
/// 恒为字符串数组，形状不合只余缺失一态。
pub(super) fn normalize_boundary(
    doc: &[Node],
    layout: &moment_core::MemoLayout,
) -> Option<usize> {
    let left = layout.left.as_ref()?;
    let right = layout.right.as_ref()?;
    let ids: Vec<String> = doc
        .iter()
        .map(|n| n.id.as_ref().map(|i| i.to_string()).unwrap_or_default())
        .collect();
    let positions = |arr: &[String]| -> Vec<usize> {
        arr.iter()
            .filter_map(|s| ids.iter().position(|i| i == s))
            .collect()
    };
    if let Some(first) = positions(right).iter().min() {
        return Some(*first);
    }
    if let Some(last) = positions(left).iter().max() {
        return Some((last + 1).min(doc.len()));
    }
    None
}

/// 双栏分界：有 layout 锚时成员由锚决定（与编辑、加载
/// 状态、会话无关）；无锚时按规范估高分界（文档内容的
/// 确定性纯函数）。独立滚动首次渲染会把规范分界落锚
/// （见 Editor 的 column anchor capture），此后走锚路径。
/// 此前实现无锚时按纯文本字数分半：卡片/图片字数≈0 而
/// 长文本字数独大，分界既偏离栏高均衡、又随每次编辑改
/// 变字数而漂移（回来再进来块跨栏迁移的根源）。
pub(super) fn column_boundary(doc: &[Node], layout: Option<&moment_core::MemoLayout>) -> usize {
    if let Some(l) = layout {
        if let Some(b) = normalize_boundary(doc, l) {
            return b;
        }
    }
    canonical_boundary(doc)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn para(id: &str, text: &str) -> Node {
        Node {
            node_type: Some("paragraph".to_string()),
            id: Some(id.to_string()),
            children: Some(vec![Node {
                text: Some(text.to_string()),
                ..Default::default()
            }]),
            ..Default::default()
        }
    }
    fn todo(id: &str, text: &str) -> Node {
        let mut n = para(id, text);
        n.node_type = Some("todo".to_string());
        n
    }

    /// 种子混搭篇（demo_mix + 打开时物化的尾随空段）：
    /// 分界须落在表格之前——右栏以表格起头与左栏顶对
    /// 齐，尾随空段归左栏末。旧估高（全块 53、表格
    /// 78）把分界切在「预算」标题后、空段压右栏顶，
    /// 两栏实高差 125px（1440 实测）。
    #[test]
    fn seed_mix_boundary_starts_right_column_at_table() {
        let doc = vec![
            para("mx1", "把想去的地方、要带的东西和预算写在同一页里，各种块混在一起排版。#旅行"),
            para("mx2", "## 出发前"),
            para("t1", ""),
            para("mx3", "> 旅行不是赶路，是把日子过成值得回看的样子。"),
            todo("mx4", "订好往返车票，靠窗座"),
            todo("mx5", "相机电池充满，存储卡清空"),
            todo("mx6", "查好目的地周末天气，决定带不带伞"),
            para("mx7", "> [!TIP] 提前一天把行李装好，第二天早上只管出门。"),
            para("t2", ""),
            para("mx8", "### 预算"),
            para("t3", ""),
            para("mx9", "| 项目 | 预算 |\n| --- | ---: |\n| 车票 | 320 |\n| 住宿 | 450 |\n| 吃喝 | 300 |\n| **总计** | **1070** |"),
            para("t4", ""),
            para("mx10", "$$\n320 + 450 + 300 = 1070\n$$"),
            para("t5", ""),
            para("mx11", "```text\n周六 09:12 出发 → 11:40 到达\n周日 17:05 返程 → 19:33 到家\n```"),
            para("t6", ""),
            para("mx12", "---"),
            para("mx13", "回来之后把照片和票根补进这一页，==这一趟就完整了==。"),
        ];
        assert_eq!(doc[canonical_boundary(&doc)].id.as_deref(), Some("mx9"));
    }

    /// 种类高差真实（负对照：旧表下四者同为 53/78，
    /// 本断言必红）：表格≫代码>分隔线，空段=一行正文。
    #[test]
    fn md_kind_heights_reflect_render_geometry() {
        let table = para("a", "| 项目 | 预算 |\n| --- | ---: |\n| 车票 | 320 |\n| 住宿 | 450 |\n| 吃喝 | 300 |\n| **总计** | **1070** |");
        let code = para("b", "```text\n周六 09:12 出发\n周日 17:05 返程\n```");
        let divider = para("c", "---");
        let empty = para("d", "");
        let short = para("e", "短段");
        assert!(est_block_height(&table) > 180.0, "table {}", est_block_height(&table));
        assert!(est_block_height(&code) > est_block_height(&short));
        assert!(est_block_height(&divider) < est_block_height(&short));
        assert_eq!(est_block_height(&empty), est_block_height(&short));
    }

    /// 纯短段文档仍均分（估高改版不扰普通文本分界）。
    #[test]
    fn plain_paragraphs_split_evenly() {
        let doc: Vec<Node> = (0..8).map(|i| para(&format!("p{i}"), "短段文字")).collect();
        assert_eq!(canonical_boundary(&doc), 4);
    }
}

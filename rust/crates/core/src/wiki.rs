//! Wiki 链接与反向链接单源（Phase 3b A4 下沉）：原
//! Web `apps/web/src/wiki.rs` 管线（目标提取/剥除）+
//! `editor/model.rs` 反链指纹 + `main.rs` 导航匹配，与
//! iOS `MomentLibraryLinks.swift` 逐趟移植副本（wikiKey/
//! wikiTargets/strip*/scan*）归一至此。纯按标题的文本
//! 链接，文档里永远只存 `[[标题]]` 字面文本，零新增存
//! 储字段；目标解析与反向链接全部运行时现算，无索引、
//! 无 id 引用。扫描全部手写，不引入 regex。Web 直消费、
//! iOS 经 FFI 批量派生消费；Diag 留痕、反链指纹缓存、
//! 候选集过滤（待删排除等）、导航未命中新建、UI 呈现
//! 留平台层。
//!
//! 分叉裁定（注账，单测带裁定例与负对照）：
//! - 键归一取 Web 口径：首个 `#` 前段 → Rust
//!   Pattern_White_Space trim → Unicode 小写。iOS 旧
//!   `wikiKey` 用 Swift `split`（吞首位空段，`#x` 旧键
//!   `x`、新键空串）+ `CharacterSet.whitespaces` trim
//!   （不含 `\n\r`、U+000B/C、U+0085、U+2028/29，新判
//!   一并 trim）；小写个别码位以 Rust 为准。
//! - 「无标题」守卫只在反链键（Web 旧调用方守卫与
//!   iOS 旧 wikiKey 同义，收为 [`wiki_backlink_key`]）；
//!   导航不设守卫取 Web 口径：`[[无标题]]` 可命中同名
//!   篇（iOS 旧为 miss），`[[#x]]` 键空不命中（iOS 旧
//!   键 `x` 可命中）。
//! - 导航标题侧键不剥 `#`（Web `main.rs` 旧口径：
//!   trim + 小写全等），iOS 旧经 wikiKey 剥 `#`：标题
//!   `A#B` 新判不被 `[[A]]` 命中（与 Web 未命中新建
//!   同名篇口径一致）。反链键仍剥 `#`（标题 `A#B` 的
//!   反链键为 `a`）——两键分工为存量 Web 定义单源化，
//!   非新分叉。
//! - 源文本收集只走 `children` + `text` 叶、字面型
//!   （code 系 + mathBlock/formula 原子，tex 内
//!   `[[…]]` 非链接）子树整棵跳过（Web typed 口
//!   径）；文本型原子（heading/todo/列表等）下钻收
//!   集。iOS 旧另递归
//!   `attrs.items`，其条目 text/children 曾计入源文本，
//!   新判不计（typed `GalleryEntry` 无 text 面）。
//! - 候选集口径（2026-12-08 收敛）：导航与反链候选
//!   双端统一排除待删篇（deletedAt 在册），与列表/
//!   搜索排除口径同向——待删篇不作导航落点、不作
//!   反链源。旧分叉：Web 导航已排除、iOS 全集、
//!   双端反链源含待删源。过滤在消费方入参前完成
//!   （本模块派生只见候选集），双端适配层同规。

use std::collections::HashSet;

use crate::hash::{fnv1a_64_update, FNV1A_64_OFFSET};
use crate::model::Node;

/// 目标/标题键归一（原 Web wiki_title_key）：剥
/// `#锚点`（取首个 `#` 前段，`#` 在首位时为空串）→
/// trim → 小写。
pub fn wiki_title_key(value: &str) -> String {
    value.split('#').next().unwrap_or("").trim().to_lowercase()
}

/// 反链键：标题 trim 后恰为「无标题」（占位标题）或归
/// 一后为空时回空串（无反链），余同 [`wiki_title_key`]。
pub fn wiki_backlink_key(title: &str) -> String {
    if title.trim() == "无标题" {
        return String::new();
    }
    wiki_title_key(title)
}

/// 导航请求串（Web openWikiTarget 口径）：剥 `#锚点`
/// → trim，保留原大小写（未命中新建同名篇的标题源）；
/// 空串 = 无导航目标。
pub fn wiki_nav_requested(target: &str) -> String {
    target.split('#').next().unwrap_or("").trim().to_string()
}

/// 导航标题侧键：trim → 小写，不剥 `#`（见模块头分叉
/// 注账，与反链键分工）。
pub(crate) fn wiki_nav_title_key(title: &str) -> String {
    title.trim().to_lowercase()
}

/// 字面类节点判定（code 系 + 公式原子；收集与指纹
/// 走查共用同一口径，两处
/// 跳过的子树集合必须逐字一致，指纹才与源文本同义）。
/// PERF：ASCII 类型走 eq_ignore_ascii_case 免分配（与
/// to_lowercase 对 ASCII 输入结果 identical），非
/// ASCII 才回落 Unicode 小写——每节点一次 String 分配
/// 在全库走查里是实测大头（300 篇 × 每篇数十节点 ×
/// 每次渲染）。
pub(crate) fn is_code_node_type(t: &str) -> bool {
    if t.is_ascii() {
        [
            "code",
            "codeblock",
            "fencedcode",
            "inlinecode",
            "mathblock",
            "formula",
        ]
            .iter()
            .any(|k| t.eq_ignore_ascii_case(k))
    } else {
        matches!(
            t.to_lowercase().as_str(),
            "code"
                | "codeblock"
                | "fencedcode"
                | "inlinecode"
                | "mathblock"
                | "formula"
        )
    }
}

/// wiki 源文本走查单点：递归收 text 叶，字面型子树整
/// 棵跳过。收集（拼源）与指纹（流式哈希）共用本走
/// 查，跳过集合恒同口径。
fn walk_wiki_text_leaves(node: &Node, visit: &mut impl FnMut(&str)) {
    if let Some(t) = &node.node_type {
        if is_code_node_type(t) {
            return;
        }
    }
    if let Some(text) = &node.text {
        visit(text);
    }
    if let Some(children) = &node.children {
        for c in children {
            walk_wiki_text_leaves(c, visit);
        }
    }
}

/// doc → wiki 源文本：全部 text 叶（字面型子树跳过）以
/// '\n' 拼接。PERF：直接拼进单个 String（与先收集
/// Vec<String> 再 join("\n") 逐字等价），省去逐叶克隆
/// 与 join 的二次拷贝。
pub fn wiki_source_text(doc: &[Node]) -> String {
    let mut out = String::new();
    let mut first = true;
    for block in doc {
        walk_wiki_text_leaves(block, &mut |text| {
            if !first {
                out.push('\n');
            }
            first = false;
            out.push_str(text);
        });
    }
    out
}

/// wiki 源指纹：源文本的 FNV-1a 64（流式逐段续喂，
/// 与对 [`wiki_source_text`] 整串哈希逐值相等，单测
/// 锁）。Web 反链缓存以此判 targets 是否须重算；缓存
/// 本体留消费方。
pub fn wiki_source_fingerprint(doc: &[Node]) -> u64 {
    let mut h = FNV1A_64_OFFSET;
    let mut first = true;
    for block in doc {
        walk_wiki_text_leaves(block, &mut |text| {
            if !first {
                h = fnv1a_64_update(h, b"\n");
            }
            first = false;
            h = fnv1a_64_update(h, text.as_bytes());
        });
    }
    h
}

/// 剥反引号对包裹的内容（原版 /(`+)([\s\S]*?)\1/g →
/// ''）：一段反引号 run 与其后同形 run 之间的内容整
/// 段删除。PERF：字节级单趟——定界符只有 ASCII '`'，
/// 字节出现位置与 char 出现位置一一对应，str::find
/// （memchr 加速）替代 Vec<char> + 朴素滑窗比对；字面
/// 段以 seg 切片整段拷入，不逐字 push。语义与旧 char
/// 版逐项等价（同 run 无闭合时逐个吐出反引号、以下一
/// 位的较短 run 重试），由单测旧实现对照用例钉住。
fn strip_backtick_spans(s: &str) -> String {
    let bytes = s.as_bytes();
    let n = bytes.len();
    let mut out = String::with_capacity(s.len());
    let mut seg = 0usize;
    let mut i = 0usize;
    while i < n {
        if bytes[i] == b'`' {
            let mut run = 1usize;
            while i + run < n && bytes[i + run] == b'`' {
                run += 1;
            }
            if let Some(rel) = s[i + run..].find(&s[i..i + run]) {
                out.push_str(&s[seg..i]);
                i = i + run + rel + run;
                seg = i;
                continue;
            }
        }
        i += 1;
    }
    out.push_str(&s[seg..]);
    out
}

/// 删转义写法（原版 /\[\[[^\]\r\n]*\]\]/g → ''）：
/// `\[[...]]` 不计为链接。PERF：同
/// strip_backtick_spans 的字节级单趟化，定界符（\、
/// [、]、换行）全为 ASCII，语义与旧 char 版等价。
fn remove_escaped_wiki(s: &str) -> String {
    let bytes = s.as_bytes();
    let n = bytes.len();
    let mut out = String::with_capacity(s.len());
    let mut seg = 0usize;
    let mut i = 0usize;
    while i < n {
        if bytes[i] == b'\\' && i + 2 < n && bytes[i + 1] == b'[' && bytes[i + 2] == b'[' {
            let mut j = i + 3;
            let mut ok = true;
            while j < n {
                if bytes[j] == b']' {
                    if j + 1 < n && bytes[j + 1] == b']' {
                        break;
                    }
                    ok = false;
                    break;
                }
                if bytes[j] == b'\n' || bytes[j] == b'\r' {
                    ok = false;
                    break;
                }
                j += 1;
            }
            if ok && j < n {
                out.push_str(&s[seg..i]);
                i = j + 2;
                seg = i;
                continue;
            }
        }
        i += 1;
    }
    out.push_str(&s[seg..]);
    out
}

/// 源文本 → 目标键集合：两趟剥离 + 目标扫描。语法
/// /\[\[([^\]\r\n|]+)(?:\|[^\]\r\n]+)?\]\]/：target 禁
/// `]`/换行/`|`；带 `|` 时别名段必须非空，否则整体不
/// 成立。PERF：① 两趟剥离只在触发字节存在时才跑——
/// 无 '`' 时反引号趟恒等、无 "\[[" 时转义趟恒等（删
/// 除动作以触发前缀为必要条件），跳过整趟与其输出分
/// 配；检查点与管线顺序一致（转义趟看的是反引号趟的
/// 产物）。② 目标扫描字节级进行，inner 取 &str 切片
/// （定界符全 ASCII、切点必在字符边界），不 collect
/// Vec<char>。语义与旧实现逐项等价，由单测对照钉住。
pub fn wiki_targets_of_source(joined: &str) -> HashSet<String> {
    if joined.contains('`') {
        let no_code = strip_backtick_spans(joined);
        if no_code.contains("\\[[") {
            let clean = remove_escaped_wiki(&no_code);
            return wiki_targets_of_clean(&clean);
        }
        return wiki_targets_of_clean(&no_code);
    }
    if joined.contains("\\[[") {
        let clean = remove_escaped_wiki(joined);
        return wiki_targets_of_clean(&clean);
    }
    wiki_targets_of_clean(joined)
}

/// 在已剥离的文本上扫描 `[[目标]]`（字节级，见上注）。
fn wiki_targets_of_clean(clean: &str) -> HashSet<String> {
    let bytes = clean.as_bytes();
    let n = bytes.len();
    let mut out = HashSet::new();
    let mut i = 0usize;
    while i + 1 < n {
        if bytes[i] == b'[' && bytes[i + 1] == b'[' {
            let mut j = i + 2;
            let mut ok = true;
            while j < n {
                if bytes[j] == b']' {
                    if j + 1 < n && bytes[j + 1] == b']' {
                        break;
                    }
                    ok = false;
                    break;
                }
                if bytes[j] == b'\n' || bytes[j] == b'\r' {
                    ok = false;
                    break;
                }
                j += 1;
            }
            if ok && j < n {
                let inner = &clean[i + 2..j];
                let mut parts = inner.splitn(2, '|');
                let target = parts.next().unwrap_or("");
                let label_ok = match parts.next() {
                    Some(label) => !label.is_empty(),
                    None => true,
                };
                if label_ok && !target.is_empty() {
                    let key = wiki_title_key(target);
                    if !key.is_empty() {
                        out.insert(key);
                    }
                }
                i = j + 2;
                continue;
            }
        }
        i += 1;
    }
    out
}

/// doc 里全部 `[[目标]]` 的归一化键集合（收集拼源 +
/// 剥离扫描管线）。
pub fn wiki_targets(doc: &[Node]) -> HashSet<String> {
    wiki_targets_of_source(&wiki_source_text(doc))
}

/// 反链派生：候选篇（id, doc）中正文目标集含本篇反链
/// 键者，按候选序回 id 集；排除 exclude_id 本篇；反链
/// 键为空（空标题/「无标题」/`#` 首位）回空集。候选集
/// 过滤（待删等）由消费方在入参前完成。
pub fn wiki_backlink_ids<'a>(
    candidates: impl IntoIterator<Item = (&'a str, &'a [Node])>,
    title: &str,
    exclude_id: &str,
) -> Vec<String> {
    let key = wiki_backlink_key(title);
    if key.is_empty() {
        return Vec::new();
    }
    candidates
        .into_iter()
        .filter(|(id, doc)| *id != exclude_id && wiki_targets(doc).contains(&key))
        .map(|(id, _)| id.to_string())
        .collect()
}

/// 导航命中派生：候选篇（id, title）中首篇标题侧键与
/// 目标键全等者回 id；目标键为空（空/`#` 首位）回
/// None。候选集过滤与未命中处置（新建/miss 留痕）留
/// 消费方。
pub fn wiki_nav_match_id<'a>(
    candidates: impl IntoIterator<Item = (&'a str, &'a str)>,
    target: &str,
) -> Option<String> {
    let key = wiki_title_key(target);
    if key.is_empty() {
        return None;
    }
    candidates
        .into_iter()
        .find(|(_, title)| wiki_nav_title_key(title) == key)
        .map(|(id, _)| id.to_string())
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::hash::fnv1a_64;
    use crate::model::Memo;

    // ---- 旧实现（Vec<char> 三趟版）原样保留作对照参考
    // （自 Web wiki.rs wiki_tests 随迁）----
    fn old_find_run(chars: &[char], from: usize, pat: &[char]) -> Option<usize> {
        if pat.is_empty() || chars.len() < pat.len() || from > chars.len() - pat.len() {
            return None;
        }
        (from..=chars.len() - pat.len()).find(|&k| &chars[k..k + pat.len()] == pat)
    }

    fn old_strip_backtick_spans(s: &str) -> String {
        let chars: Vec<char> = s.chars().collect();
        let n = chars.len();
        let mut out = String::with_capacity(s.len());
        let mut i = 0usize;
        while i < n {
            if chars[i] == '`' {
                let mut run = 1usize;
                while i + run < n && chars[i + run] == '`' {
                    run += 1;
                }
                let pat: Vec<char> = chars[i..i + run].to_vec();
                if let Some(close) = old_find_run(&chars, i + run, &pat) {
                    i = close + run;
                    continue;
                }
            }
            out.push(chars[i]);
            i += 1;
        }
        out
    }

    fn old_remove_escaped_wiki(s: &str) -> String {
        let chars: Vec<char> = s.chars().collect();
        let n = chars.len();
        let mut out = String::with_capacity(s.len());
        let mut i = 0usize;
        while i < n {
            if chars[i] == '\\' && i + 2 < n && chars[i + 1] == '[' && chars[i + 2] == '[' {
                let mut j = i + 3;
                let mut ok = true;
                while j < n {
                    if chars[j] == ']' {
                        if j + 1 < n && chars[j + 1] == ']' {
                            break;
                        }
                        ok = false;
                        break;
                    }
                    if chars[j] == '\n' || chars[j] == '\r' {
                        ok = false;
                        break;
                    }
                    j += 1;
                }
                if ok && j < n {
                    i = j + 2;
                    continue;
                }
            }
            out.push(chars[i]);
            i += 1;
        }
        out
    }

    fn old_scan(clean: &str) -> HashSet<String> {
        let chars: Vec<char> = clean.chars().collect();
        let n = chars.len();
        let mut out = HashSet::new();
        let mut i = 0usize;
        while i + 1 < n {
            if chars[i] == '[' && chars[i + 1] == '[' {
                let mut j = i + 2;
                let mut ok = true;
                while j < n {
                    if chars[j] == ']' {
                        if j + 1 < n && chars[j + 1] == ']' {
                            break;
                        }
                        ok = false;
                        break;
                    }
                    if chars[j] == '\n' || chars[j] == '\r' {
                        ok = false;
                        break;
                    }
                    j += 1;
                }
                if ok && j < n {
                    let inner: String = chars[i + 2..j].iter().collect();
                    let mut parts = inner.splitn(2, '|');
                    let target = parts.next().unwrap_or("");
                    let label_ok = match parts.next() {
                        Some(label) => !label.is_empty(),
                        None => true,
                    };
                    if label_ok && !target.is_empty() {
                        let key = wiki_title_key(target);
                        if !key.is_empty() {
                            out.insert(key);
                        }
                    }
                    i = j + 2;
                    continue;
                }
            }
            i += 1;
        }
        out
    }

    fn old_pipeline(text: &str) -> HashSet<String> {
        old_scan(&old_remove_escaped_wiki(&old_strip_backtick_spans(text)))
    }

    const CORPUS: &[&str] = &[
        "",
        "plain text, no links",
        "[[目标]]",
        "前 [[a]] 中 [[b|别名]] 后",
        "[[a|]]",
        "[[|b]]",
        "[[a#锚点]]",
        "[[Ab C]]",
        "`[[x]]`",
        "`code` [[x]]",
        "`unclosed [[x]]",
        "`` `[[x]]` ``",
        "```x``",
        "[`c`[x]]",
        "\\[[x]]",
        "\\[[x]] and [[y]]",
        "\\[[`x`]]",
        "`\\[[x]]`",
        "[[a\nb]]",
        "[[a]b]]",
        "[[abc",
        "[[a]]]]",
        "[[[a]]]",
        "[[目标🎯]]",
        "a `x` b `y` [[t]] `z",
        "``[[x]]``",
        "`a``b` [[x]]",
        "\\[[a]]\\[[b]]",
        "[[a|b|c]]",
        "[[ a ]]",
        "[[#x]]",
        "text [[one]] and `[[two]]` and \\[[three]] and [[four|四]]",
        "[[a]]\n[[b]]",
        "`",
        "``",
        "```",
        "[[a]]`[[b]]`[[c]]",
        "\\[[abc",
        "\\[ [x]]",
        "`a`b`c` [[x]]",
        "第1段 **重点** 这是压测内容 `code0` 公式 $x_0+y^2$ 普通文本继续填充长度 [[链接甲]] 与 \\[[链接乙]]",
    ];

    #[test]
    fn pipeline_matches_old_on_corpus() {
        for case in CORPUS {
            assert_eq!(
                old_strip_backtick_spans(case),
                strip_backtick_spans(case),
                "strip differs: {case:?}"
            );
            let stripped = old_strip_backtick_spans(case);
            assert_eq!(
                old_remove_escaped_wiki(&stripped),
                remove_escaped_wiki(&stripped),
                "escape-remove differs: {case:?}"
            );
            assert_eq!(
                old_pipeline(case),
                wiki_targets_of_source(case),
                "targets differ: {case:?}"
            );
        }
    }

    fn memo_from_doc(doc_json: &str) -> Memo {
        serde_json::from_str(&format!(
            r#"{{"id":"t1","title":"T","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":{doc_json}}}"#
        ))
        .expect("memo json")
    }

    #[test]
    fn targets_skip_code_subtree_and_backtick_spans() {
        let memo = memo_from_doc(
            r#"[
                {"type":"paragraph","id":"b1","children":[{"text":"见 [[目标]] 与 `[[代码内]]`"}]},
                {"type":"code","id":"b2","children":[{"text":"[[代码块]]"}]},
                {"type":"CodeBlock","id":"b3","children":[{"text":"[[大小写代码块]]"}]}
            ]"#,
        );
        assert_eq!(
            wiki_source_text(&memo.doc),
            "见 [[目标]] 与 `[[代码内]]`"
        );
        assert_eq!(
            wiki_targets(&memo.doc),
            HashSet::from(["目标".to_string()])
        );
        // 负对照：code 子树文本改动不入源、不改指纹；
        // 正文改动必改指纹。
        let memo2 = memo_from_doc(
            r#"[
                {"type":"paragraph","id":"b1","children":[{"text":"见 [[目标]] 与 `[[代码内]]`"}]},
                {"type":"code","id":"b2","children":[{"text":"[[改过的代码块]]"}]}
            ]"#,
        );
        assert_eq!(
            wiki_source_fingerprint(&memo.doc),
            wiki_source_fingerprint(&memo2.doc)
        );
        let memo3 = memo_from_doc(
            r#"[{"type":"paragraph","id":"b1","children":[{"text":"见 [[别的目标]]"}]}]"#,
        );
        assert_ne!(
            wiki_source_fingerprint(&memo.doc),
            wiki_source_fingerprint(&memo3.doc)
        );
    }

    #[test]
    fn fingerprint_equals_whole_source_hash() {
        // 指纹流式喂入 == 源文本整串 FNV（缓存与提取同
        // 源同义的定义性不变量）；空 doc = 偏移基。
        for doc_json in [
            "[]",
            r#"[{"type":"paragraph","children":[{"text":"甲"}]}]"#,
            r#"[{"type":"paragraph","children":[{"text":"甲"},{"text":"乙"}]},{"type":"code","children":[{"text":"丙"}]},{"type":"paragraph","children":[{"text":""}]}]"#,
        ] {
            let memo = memo_from_doc(doc_json);
            assert_eq!(
                wiki_source_fingerprint(&memo.doc),
                fnv1a_64(wiki_source_text(&memo.doc).as_bytes()),
                "{doc_json}"
            );
        }
        assert_eq!(wiki_source_fingerprint(&[]), FNV1A_64_OFFSET);
        assert_eq!(wiki_source_text(&[]), "");
    }

    #[test]
    fn title_key_rules_and_fork_cases() {
        assert_eq!(wiki_title_key(" Ab C#锚点 "), "ab c");
        assert_eq!(wiki_title_key("目标"), "目标");
        // 分叉裁定：# 首位键空（iOS 旧 wikiKey 经 Swift
        // split 吞空段得 "x"，负对照）。
        assert_eq!(wiki_title_key("#x"), "");
        assert_ne!(wiki_title_key("#x"), "x");
        // 分叉裁定：trim 取 Pattern_White_Space，\n 与
        // U+0085 一并剥（iOS 旧 .whitespaces 不剥）。
        assert_eq!(wiki_title_key("\nFoo\u{85}"), "foo");
        assert_eq!(wiki_title_key("  "), "");
        // 反链键守卫：无标题/空/# 首位无反链；带锚的
        // 「无标题 #x」trim 后不恰为无标题，键为无标题
        // （双端旧口径同）。
        assert_eq!(wiki_backlink_key("无标题"), "");
        assert_eq!(wiki_backlink_key(" 无标题 "), "");
        assert_eq!(wiki_backlink_key(""), "");
        assert_eq!(wiki_backlink_key("#x"), "");
        assert_eq!(wiki_backlink_key("无标题 #x"), "无标题");
        assert_eq!(wiki_backlink_key("A#B"), "a");
        // 导航请求串保留大小写、剥锚 trim。
        assert_eq!(wiki_nav_requested(" Ab #锚 "), "Ab");
        assert_eq!(wiki_nav_requested("#x"), "");
        // 导航标题侧键不剥 #（分叉裁定负对照）。
        assert_eq!(wiki_nav_title_key(" A#B "), "a#b");
        assert_ne!(wiki_nav_title_key("A#B"), wiki_title_key("A#B"));
    }

    #[test]
    fn backlink_ids_derivation() {
        let src = memo_from_doc(
            r#"[{"type":"paragraph","children":[{"text":"见 [[目标]] 与 [[Other|别名]]"}]}]"#,
        );
        let code_only = memo_from_doc(
            r#"[{"type":"code","children":[{"text":"[[目标]]"}]}]"#,
        );
        let plain = memo_from_doc(
            r#"[{"type":"paragraph","children":[{"text":"无链接"}]}]"#,
        );
        let cands: Vec<(&str, &[Node])> = vec![
            ("self", &src.doc),
            ("a", &src.doc),
            ("b", &code_only.doc),
            ("c", &plain.doc),
        ];
        // 命中按候选序、排除本篇、code 内不计（负对照）。
        assert_eq!(
            wiki_backlink_ids(cands.clone(), "目标", "self"),
            vec!["a".to_string()]
        );
        assert_eq!(
            wiki_backlink_ids(cands.clone(), " other #锚", "self"),
            vec!["a".to_string()]
        );
        // 守卫键回空集（无标题/# 首位，负对照：源中确
        // 有 [[目标]] 也不派生）。
        assert!(wiki_backlink_ids(cands.clone(), "无标题", "self").is_empty());
        assert!(wiki_backlink_ids(cands, "#目标", "self").is_empty());
    }

    #[test]
    fn nav_match_derivation_and_fork_cases() {
        let cands: Vec<(&str, &str)> = vec![
            ("1", "A#B"),
            ("2", "无标题"),
            ("3", "Target"),
            ("4", "target"),
        ];
        // 首篇全等命中、大小写不敏感。
        assert_eq!(
            wiki_nav_match_id(cands.clone(), "TARGET#锚"),
            Some("3".to_string())
        );
        // 分叉裁定：标题 A#B 不被 [[A]] 命中（iOS 旧经
        // wikiKey 剥 # 命中 "1"，负对照）；[[A#B]] 目标
        // 键为 a，亦不命中标题侧键 a#b（Web 旧口径）。
        assert_eq!(wiki_nav_match_id(cands.clone(), "A"), None);
        assert_eq!(wiki_nav_match_id(cands.clone(), "A#B"), None);
        // 分叉裁定：[[无标题]] 可命中同名篇（iOS 旧
        // wikiKey 守卫 miss）；[[#x]] 键空不命中（iOS
        // 旧键 x）。
        assert_eq!(
            wiki_nav_match_id(cands.clone(), "无标题"),
            Some("2".to_string())
        );
        assert_eq!(wiki_nav_match_id(cands, "#x"), None);
    }
}

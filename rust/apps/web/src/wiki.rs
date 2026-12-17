//! Wiki 平台适配（Phase 3b A4 下沉后）：链接解析/剥
//! 除/键归一/反链派生/指纹纯逻辑单源在
//! `moment_core::wiki`，本文件只留 Web 平台面——目标
//! 提取的 Diag 留痕与冷开预热入口。反链缓存与呈现
//! 在 editor/model.rs、导航处置（未命中新建）在
//! main.rs，均直消费 core 派生。

use std::collections::HashSet;

use moment_core::model::Memo;

use crate::diag;

/// 本篇 doc 全部 `[[目标]]` 的归一化键集合（core
/// `wiki_targets` 管线）+ Diag 留痕：源含 `[[` 却提
/// 取为零 = 目标全被跳过（code 子树/反引号/转义/空
/// 目标/未闭合），与「本无链接」分离记行；命中按
/// （篇，目标数）log_once 去重，渲染反复触发不刷屏。
pub fn memo_wiki_targets(memo: &Memo) -> HashSet<String> {
    let joined = moment_core::wiki_source_text(&memo.doc);
    let out = moment_core::wiki_targets_of_source(&joined);
    if out.is_empty() && joined.contains("[[") {
        diag::log_once(
            &format!("wiki-targets-skipped:{}", memo.id),
            "WIKI",
            &format!("memo {} wiki targets 0 (all skipped) src=wiki", memo.id),
        );
    }
    if !out.is_empty() {
        diag::log_once(
            &format!("wiki-targets:{}:{}", memo.id, out.len()),
            "WIKI",
            &format!("memo {} wiki targets {} src=wiki", memo.id, out.len()),
        );
    }
    out
}

/// 冷开预热（列表页空闲期由 warmup 模块以合成备忘调
/// 用）：预跑 core 目标提取管线（collect 拼源 + 两趟
/// 剥离 + 目标扫描），把首次执行成本前移到空闲期；
/// 省去 Diag 留痕（合成数据不入诊断），不读真实备
/// 忘、不写任何状态。返回提取到的目标总数（供预热
/// 方记 Diag 读数、防优化消除）。
pub fn warm_extract_paths(memos: &[Memo]) -> usize {
    memos
        .iter()
        .map(|memo| moment_core::wiki_targets(&memo.doc).len())
        .sum()
}

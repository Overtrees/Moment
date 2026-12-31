//! 编辑器块样式声明 blockLayout v1 解释器
//! （docs/BLOCK-LAYOUT.md）：manifest.blockLayout
//! 纯数据声明、宿主令牌枚举，与 iOS
//! BlockLayoutSchema / Web MomentBlockLayout /
//! conformance 参考解析同口径同向量
//! （bridge/contract/block-layout-vectors.json）
//! ——version 只认 1、variants ≤16、逐块型首个
//! apply 命中变体生效、未知令牌逐字段降级
//! 默认、坏声明整表回默认，永不拒包不白屏。
//! 导出不消费本模块（编辑器面限定）。

use serde_json::Value;

pub const MAX_VARIANTS: usize = 16;
pub const BLOCK_TYPES: [&str; 5] = [
    "callout", "todo", "quote", "codeBlock", "table",
];

/// 五型令牌集（缺省 = 现行默认逐像素不变）。
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct BlockLayoutTokens {
    pub callout_tone: &'static str,
    pub todo_marker: &'static str,
    pub quote_edge: &'static str,
    pub code_surface: &'static str,
    pub table_density: &'static str,
}

impl Default for BlockLayoutTokens {
    fn default() -> Self {
        Self {
            callout_tone: "soft",
            todo_marker: "circle",
            quote_edge: "mark",
            code_surface: "subtle",
            table_density: "regular",
        }
    }
}

impl BlockLayoutTokens {
    pub fn is_default(&self) -> bool {
        *self == Self::default()
    }

    /// 逐型令牌类（类名与 Web block-layout.js
    /// classes() 同形）；该型令牌为缺省回空串，
    /// 默认标记逐字不变。类只挂对应块型元素，
    /// CSS 认类渲染（editor.css bls- 段）。
    pub fn class_for(&self, block_type: &str) -> String {
        let d = Self::default();
        match block_type {
            "callout" if self.callout_tone != d.callout_tone => {
                format!(" bls-callout-{}", self.callout_tone)
            }
            "todo" if self.todo_marker != d.todo_marker => {
                format!(" bls-todo-{}", self.todo_marker)
            }
            "quote" if self.quote_edge != d.quote_edge => {
                format!(" bls-quote-{}", self.quote_edge)
            }
            "codeBlock"
                if self.code_surface != d.code_surface =>
            {
                format!(" bls-code-{}", self.code_surface)
            }
            "table"
                if self.table_density != d.table_density =>
            {
                format!(" bls-table-{}", self.table_density)
            }
            _ => String::new(),
        }
    }
}

const CALLOUT_TONES: [&str; 3] = ["soft", "vivid", "neutral"];
const TODO_MARKERS: [&str; 3] = ["circle", "square", "diamond"];
const QUOTE_EDGES: [&str; 3] = ["mark", "bar", "none"];
const CODE_SURFACES: [&str; 3] =
    ["subtle", "contrast", "tinted"];
const TABLE_DENSITIES: [&str; 3] =
    ["compact", "regular", "roomy"];

fn pick(
    v: &Value,
    key: &str,
    allowed: &[&'static str],
    fallback: &'static str,
) -> &'static str {
    v.get(key)
        .and_then(Value::as_str)
        .and_then(|s| allowed.iter().find(|a| **a == s))
        .copied()
        .unwrap_or(fallback)
}

/// 声明结构有效性（入列/生效派生同判，与
/// iOS BlockStyleDeclaration.parse 同口径）：
/// version=1、variants 1..=16 且逐条为对象。
pub fn block_declaration_valid(raw: &Value) -> bool {
    raw.get("version").and_then(Value::as_i64) == Some(1)
        && raw
            .get("variants")
            .and_then(Value::as_array)
            .is_some_and(|v| {
                !v.is_empty()
                    && v.len() <= MAX_VARIANTS
                    && v.iter().all(Value::is_object)
            })
}

/// 逐块型解析：首个 apply 命中的变体逐字段
/// 取值（apply.blockTypes 空/缺席=全型，未知
/// 块型限定恒不命中、不得过滤成空=全型）；
/// 无命中/坏声明回默认令牌集。
pub fn resolve_block_layout(
    raw: &Value,
    block_type: &str,
) -> BlockLayoutTokens {
    let d = BlockLayoutTokens::default();
    if raw.get("version").and_then(Value::as_i64) != Some(1) {
        return d;
    }
    let Some(variants) =
        raw.get("variants").and_then(Value::as_array)
    else {
        return d;
    };
    for v in variants.iter().take(MAX_VARIANTS) {
        if !v.is_object() {
            continue;
        }
        let types: Vec<&str> = v
            .get("apply")
            .and_then(|a| a.get("blockTypes"))
            .and_then(Value::as_array)
            .map(|a| {
                a.iter().filter_map(Value::as_str).collect()
            })
            .unwrap_or_default();
        if !types.is_empty() && !types.contains(&block_type) {
            continue;
        }
        return BlockLayoutTokens {
            callout_tone: pick(
                v, "calloutTone", &CALLOUT_TONES,
                d.callout_tone),
            todo_marker: pick(
                v, "todoMarker", &TODO_MARKERS,
                d.todo_marker),
            quote_edge: pick(
                v, "quoteEdge", &QUOTE_EDGES, d.quote_edge),
            code_surface: pick(
                v, "codeSurface", &CODE_SURFACES,
                d.code_surface),
            table_density: pick(
                v, "tableDensity", &TABLE_DENSITIES,
                d.table_density),
        };
    }
    d
}

/// 五型生效令牌集单点：逐型独立首命中，
/// 热路径消费方只读本集（解析只在选择/已装
/// 集变化时跑，见 Web block_layout_hosts）。
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub struct BlockStyleSet {
    pub callout: BlockLayoutTokens,
    pub todo: BlockLayoutTokens,
    pub quote: BlockLayoutTokens,
    pub code_block: BlockLayoutTokens,
    pub table: BlockLayoutTokens,
}

impl BlockStyleSet {
    pub fn class_for(&self, block_type: &str) -> String {
        match block_type {
            "callout" => self.callout.class_for(block_type),
            "todo" => self.todo.class_for(block_type),
            "quote" => self.quote.class_for(block_type),
            "codeBlock" => {
                self.code_block.class_for(block_type)
            }
            "table" => self.table.class_for(block_type),
            _ => String::new(),
        }
    }
}

pub fn resolve_block_style_set(
    raw: &Value,
) -> BlockStyleSet {
    BlockStyleSet {
        callout: resolve_block_layout(raw, "callout"),
        todo: resolve_block_layout(raw, "todo"),
        quote: resolve_block_layout(raw, "quote"),
        code_block: resolve_block_layout(raw, "codeBlock"),
        table: resolve_block_layout(raw, "table"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn vectors_match() {
        // 向量真源与 conformance 同文件：逐格
        // 宿主同判（expect 五词全集）。
        let vec: Value = serde_json::from_str(include_str!(
            "../../../../bridge/contract/\
             block-layout-vectors.json"
        ))
        .expect("vectors json");
        for c in vec["cases"].as_array().unwrap() {
            let raw = if c["blockLayout"].is_null() {
                json!(null)
            } else {
                c["blockLayout"].clone()
            };
            let got = resolve_block_layout(
                &raw,
                c["blockType"].as_str().unwrap(),
            );
            let e = &c["expect"];
            assert_eq!(
                got.callout_tone,
                e["calloutTone"].as_str().unwrap(),
                "{}",
                c["name"]
            );
            assert_eq!(
                got.todo_marker,
                e["todoMarker"].as_str().unwrap(),
                "{}",
                c["name"]
            );
            assert_eq!(
                got.quote_edge,
                e["quoteEdge"].as_str().unwrap(),
                "{}",
                c["name"]
            );
            assert_eq!(
                got.code_surface,
                e["codeSurface"].as_str().unwrap(),
                "{}",
                c["name"]
            );
            assert_eq!(
                got.table_density,
                e["tableDensity"].as_str().unwrap(),
                "{}",
                c["name"]
            );
        }
    }

    #[test]
    fn default_class_empty_and_typed_class() {
        let d = BlockStyleSet::default();
        for t in BLOCK_TYPES {
            assert_eq!(d.class_for(t), "");
        }
        let raw = json!({"version":1,"variants":[
            {"apply":{"blockTypes":["todo"]},
             "todoMarker":"square",
             "calloutTone":"vivid"},
            {"calloutTone":"neutral"}]});
        let set = resolve_block_style_set(&raw);
        assert_eq!(set.class_for("todo"), " bls-todo-square");
        assert_eq!(
            set.class_for("callout"),
            " bls-callout-neutral"
        );
        assert_eq!(set.class_for("quote"), "");
        assert!(block_declaration_valid(&raw));
        assert!(!block_declaration_valid(
            &json!({"version":2,"variants":[{}]})
        ));
    }
}

// 包体积线性能对照 bench（scratch，不入仓）：
// MD 解析 / 导出 MD / 导出 HTML / 搜索四热路径，
// 固定样本多轮取中位。opt3 与 opt-s 两构建同机对照。
use std::collections::HashMap;
use std::time::Instant;

fn sample_md() -> String {
    let mut s = String::new();
    for i in 0..60 {
        s.push_str(&format!(
            "# 标题 {i} 性能样本\n\n段落文本 with **粗体** 与 *斜体*、`code`、[链接](https://example.com/{i}) 与公式 $x^2+\\frac{{1}}{{2}}$ 行内。\n\n- 列表项甲 {i}\n- 列表项乙\n  - 嵌套项\n\n- [ ] 待办未完 {i}\n- [x] 待办完成\n\n> 引用段落 {i}，含 #标签 与 @提及。\n\n```rust\nfn f_{i}() -> i32 {{ {i} }}\n```\n\n| 列甲 | 列乙 |\n|---|---|\n| 值 {i} | 值乙 |\n\n$$\n\\int_0^1 x^{i} dx = \\frac{{1}}{{{}}}\n$$\n\n---\n\n",
            i + 1
        ));
    }
    s
}

fn median(mut v: Vec<f64>) -> f64 {
    v.sort_by(|a, b| a.partial_cmp(b).unwrap());
    v[v.len() / 2]
}

fn bench<F: FnMut() -> usize>(name: &str, rounds: usize, mut f: F) {
    // 预热 3 轮
    let mut sink = 0usize;
    for _ in 0..3 {
        sink += f();
    }
    let mut times = Vec::new();
    for _ in 0..rounds {
        let t = Instant::now();
        sink += f();
        times.push(t.elapsed().as_secs_f64() * 1000.0);
    }
    println!(
        "{name}: median={:.3}ms min={:.3} max={:.3} sink={sink}",
        median(times.clone()),
        times.iter().cloned().fold(f64::MAX, f64::min),
        times.iter().cloned().fold(0.0, f64::max)
    );
}

fn main() {
    let md = sample_md();
    println!("sample bytes={}", md.len());
    let rounds = 15;

    bench("md_parse", rounds, || {
        let blocks = moment_core::md::parse_md_document(&md);
        serde_json::to_string(&blocks).unwrap().len()
    });

    let blocks = moment_core::md::parse_md_document(&md);
    let doc: serde_json::Value =
        serde_json::to_value(&blocks).unwrap();
    let labels = moment_core::ExportMdLabels {
        image_named: "图片 {name}".into(),
        image_plain: "图片".into(),
        img_alt: "图片".into(),
        att_name: "附件 {name}".into(),
        caption: "图注".into(),
        callout_note: "提示".into(),
        callout_tip: "技巧".into(),
        callout_warning: "警告".into(),
        callout_important: "重要".into(),
        callout_caution: "注意".into(),
    };
    let files: HashMap<String, moment_core::ExportMdFile> =
        HashMap::new();
    let att: HashMap<String, String> = HashMap::new();
    bench("export_md", rounds, || {
        moment_core::memo_to_markdown(
            "性能样本", &doc, &files, &att, &labels,
        )
        .len()
    });

    let tree_labels = moment_core::ExportMdTreeLabels {
        img_failed: "图片加载失败".into(),
        callout_titles: HashMap::new(),
    };
    bench("export_html", rounds, || {
        moment_core::export_md_tree_html(
            &md, &files, false, false, &tree_labels,
        )
        .len()
    });

    // 搜索：2000 篇内存库，固定查询。
    let mut store =
        moment_storage::Store::open_in_memory().unwrap();
    for i in 0..2000 {
        let memo: moment_core::Memo = serde_json::from_str(
            &format!(
                r#"{{"id":"m{i}","title":"样本标题 {i} 松针","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-02T00:00:00.000Z","doc":[{{"type":"paragraph","id":"m{i}-p1","children":[{{"text":"松针泉水 性能 样本 文本 {i} 搜索 热路径 数据填充"}}]}}]}}"#
            ),
        )
        .unwrap();
        store.upsert_memo(&memo).unwrap();
    }
    bench("search_fts", rounds, || {
        store.search("松针泉水").unwrap().len()
    });
    bench("search_like", rounds, || {
        store.search("松针").unwrap().len()
    });
}

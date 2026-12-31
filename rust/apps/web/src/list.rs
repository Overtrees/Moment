//! 列表页：分组/相对时间/标签/封面/行组件。
//! 口径全部对原版源码：preview.js（摘要与标签）、time.js（timeAgo）、
//! memo-list.js（分组与图片判定）、SwipeRow.js / ImageCard.js（行结构）。

use dioxus::prelude::*;
use moment_core::Memo;

use crate::{diag, icons, i18n};

/// 摘要结果（原版 summarizeMemoDoc 的返回值）。
#[derive(Clone)]
pub(crate) struct Summary {
    pub preview: String,
    pub tags: Vec<String>,
}

/// 扫描文本中的 #标签（含 # 前缀），去重保序。文法经
/// core::tag_spans 单点派生（web-editor-text-run S1 收
/// 敛：本函数旧手写扫描与原生 HashtagScan、编辑面涂装
/// 三处同文法，自此只此一份实现）。
fn scan_tags(text: &str, tags: &mut Vec<String>) {
    let chars: Vec<char> = text.chars().collect();
    for (s, e) in moment_core::tag_spans(text) {
        let tag: String = chars[s..e].iter().collect();
        if !tags.contains(&tag) {
            tags.push(tag);
        }
    }
}

/// 胶囊呈现文本（impl_card_tag_no_hash_20261204，
/// 用户 2026-12-04 评估后裁定）：扫描值带 # 前缀是
/// 本体（编辑输入语法与搜索值映射都以 #标签 字面
/// 为据），卡面呈现时剥 #——「这是标签」的信号已
/// 由蓝色胶囊本体承担、# 是重复标记且白占一字宽；
/// 剥后文本即截断对象（.item-tag 的 max-width +
/// ellipsis 对呈现文本咬合、每枚多显一字）。呈现
/// 单点 = TagList，全卡共用；原生同规在
/// MomentHomeGrid 两呈现点（锁 verify_ios
/// [227] TH227），本端锁 verify_rustweb §70。
fn tag_label(tag: &str) -> &str {
    tag.strip_prefix('#').unwrap_or(tag)
}

thread_local! {
    static SUMMARY_CACHE: std::cell::RefCell<std::collections::HashMap<String, Summary>> =
        std::cell::RefCell::new(std::collections::HashMap::new());
}

/// 摘要缓存（与搜索 haystack 缓存同口径的 (id, updatedAt) 键）：strip_markdown
/// 是约 25 趟全文本扫描，列表重渲染时逐行重算纯属浪费；键带当前语言
/// （空摘要回退文案随语言变）与 max_len（图片卡 60 / 文本卡 80）。
pub(crate) fn summarize(memo: &Memo, max_len: usize) -> Summary {
    let key = format!(
        "{}|{}|{}|{}",
        memo.id,
        memo.updated_at.to_millis().unwrap_or(0),
        max_len,
        i18n::current()
    );
    if let Some(hit) = SUMMARY_CACHE.with(|c| c.borrow().get(&key).cloned()) {
        return hit;
    }
    let sum = summarize_uncached(memo, max_len);
    SUMMARY_CACHE.with(|c| {
        let mut map = c.borrow_mut();
        if map.len() > 1024 {
            map.clear();
        }
        map.insert(key, sum.clone());
    });
    sum
}

/// 摘要/标签取材双走 core 单源（2026-12-10 列表
/// 预览修复）：预览 = paragraph_summary_source 全
/// 段递归纯文本（文本/link/行内原子按序全含——旧
/// 首子取材在原子混排下截断原子后内容、段首原子
/// 整段丢失）；标签 = paragraph_tag_source 直属文
/// 本 + 原子下钻（link 不下钻，对 run 分段不敏感，
/// 原子内 #标签可检）。本端旧 para_inline_text 直
/// 属拼接副本退役，与 iOS 经 FFI paragraphSources
/// Json 消费同两点、双端逐字同口径。
fn summarize_uncached(memo: &Memo, max_len: usize) -> Summary {
    let mut paras: Vec<String> = Vec::new();
    let mut tags: Vec<String> = Vec::new();
    for node in &memo.doc {
        if node.node_type.as_deref() == Some("paragraph") {
            let tag_source = moment_core::paragraph_tag_source(node);
            if !tag_source.trim().is_empty() {
                scan_tags(&tag_source, &mut tags);
            }
            let text = moment_core::paragraph_summary_source(node);
            let text = text.trim();
            if !text.is_empty() {
                paras.push(text.to_string());
            }
        }
    }
    let tags: Vec<String> = tags.into_iter().take(3).collect();
    // 摘要剥除单源在 core preview（Phase 3 A2）：围栏
    // 占位词传 slash.code_block 本地化词（旧 Web 硬
    // 编码中文、归一后非中文随语言，中文逐字不变）；
    // 截断标量口径与缓存/消费面不变。段落全空时
    // joined 为空、cut 为空，与剥后为空同走 core
    // summary_fallback 回退序（首标签→空文案，双端
    // 单源；标签集不随预览为空被弃）。段间以换行拼
    // 接（旧空格拼接令后续段落的行首标记失去行锚、
    // 「## 标题」「> 引用」原样露在卡面；剥除链末
    // 折叠换行为单空格，最终间距不变，iOS 同改）。
    let joined = paras.join("\n");
    let cut = moment_core::strip_markdown_preview(
        &joined,
        &i18n::t("slash.code_block"),
        max_len,
    );
    let preview = moment_core::summary_fallback(
        &cut,
        tags.first().map(String::as_str),
        &i18n::t("list.no_more_text"),
    );
    Summary { preview, tags }
}

/// 分组（原版 groupedItems）：置顶组在前，其余按
/// createdAt||updatedAt 的日期标签分桶；组内图片在前。
#[derive(PartialEq)]
pub(crate) struct MemoGroup {
    pub label: String,
    pub images: Vec<Memo>,
    pub texts: Vec<Memo>,
}

/// 原版 hasImageAttachment：含 image/gallery/imgTextCard/
/// imageTextRow 块，或 attachment 块且 image 为真。
/// 2026-11-24 封面统一派生并入：再 ∪ cover_source 命中——增量
/// 仅 attachment 图片文件一类（image 标志为假、但 manifest
/// 类型/扩展名判为图片，即经「添加附件」选入的照片；与编辑
/// 器内 att_file_is_image 图片页扩围同判据），使样式门与封面
/// 派生同源：凡派生得出封面的备忘必为图文卡。
pub(crate) fn has_image(memo: &Memo, manifest_raw: &str) -> bool {
    memo.doc.iter().any(|n| match n.node_type.as_deref() {
        Some("image") | Some("gallery") | Some("imgTextCard") | Some("imageTextRow") => true,
        Some("attachment") => n.image.unwrap_or(false),
        _ => false,
    }) || cover_source(memo, manifest_raw).is_some()
}

fn local_ymd(ms: i64) -> (i64, i64, i64) {
    let d = js_sys::Date::new(&wasm_bindgen::JsValue::from_f64(ms as f64));
    (
        d.get_full_year() as i64,
        d.get_month() as i64 + 1,
        d.get_date() as i64,
    )
}

thread_local! {
    static TODAY_CACHE: std::cell::Cell<Option<(i64, i32, i64, i64)>> =
        std::cell::Cell::new(None);
}

/// 今日 (days_from_civil 日序数, 年)：按分钟分桶缓存——旧实现每行/每备忘都新建
/// 多个 JS Date 对象重算今日，列表一渲染就是数百次跨界调用；
/// 分桶键取 Date::now() 本身，跨分钟自动失效，标签口径不变。
/// 键并入时区偏移（fix_timezone_list_detail）：今日的全部
/// 输入含本地时区，跨时区后分钟桶可不变、旧键命中旧时区
/// 日界，列表分组/ago 分支与详情时刻分叉一个时区偏移；
/// 偏移变即失效重算（同偏移换区显示同值）。
fn today_info() -> (i64, i64) {
    let bucket = (js_sys::Date::now() / 60_000.0) as i64;
    let tz = js_sys::Date::new_0().get_timezone_offset() as i32;
    TODAY_CACHE.with(|c| {
        if let Some((b, t, day, year)) = c.get() {
            if b == bucket && t == tz {
                return (day, year);
            }
        }
        let (y, m, d) = local_ymd(js_sys::Date::now() as i64);
        let day = crate::timeutil::days_from_civil(y, m, d);
        c.set(Some((bucket, tz, day, y)));
        (day, y)
    })
}

fn today_day() -> i64 {
    today_info().0
}

/// 原版 getSectionLabel（日期边界与原版一致）。
fn section_label(ms: i64) -> String {
    let (y, m, dd) = local_ymd(ms);
    // today_info 返回 (日序数, 年)：年比较必须取第二分量
    // （W-2：此前误取日序数，y == ty 永假，同年旧月份全落
    // 「YYYY年」分支、月份粒度丢失；time_ago 取分量本来就对）
    let (_, ty) = today_info();
    let diff = today_day() - crate::timeutil::days_from_civil(y, m, dd);
    if diff <= 0 {
        i18n::t("group.today")
    } else if diff == 1 {
        i18n::t("group.yesterday")
    } else if diff <= 7 {
        i18n::t("group.week")
    } else if diff <= 30 {
        i18n::t("group.month")
    } else if y == ty {
        i18n::tf("group.month_of_year", &[("m", &m.to_string())])
    } else {
        i18n::tf("group.year", &[("y", &y.to_string())])
    }
}

/// 搜索命中判定：core 单源（moment_core::search，
/// fix_search_dual_unify——双形态 haystack 精确并集
/// 旧 Web 空格拼接与旧存储 plain 无分隔拼接，D1
/// 跨段短语自此 Web 亦命中；字段面/邻接口径见
/// core::search 模块头注，本端不再持副本）。
/// 性能：haystack 按 (id, updatedAt) 缓存——旧实现
/// 每次按键都把全部备忘的 doc 序列化成 Value 再遍
/// 历，300 条备忘实测搜索 600ms；缓存后每键只需在
/// 已拼好的双形态小写文本里做子串匹配。
pub(crate) fn matches_search(memo: &Memo, q: &str) -> bool {
    if q.is_empty() {
        return true;
    }
    // 搜索动作留痕（只记词长不记原词，锁定批三：
    // 搜索词可含锁定正文片段，原词入日志即侧信
    // 道；log_once 键同只认词长，避免逐键刷屏）
    diag::log_once(
        &format!("search:qlen={}", q.chars().count()),
        "APP",
        &format!("search qlen={}", q.chars().count()),
    );
    search_hit(memo, q, crate::note_lock::session_unlocked(memo.id.as_str()))
}

/// 搜索命中纯谓词（feat_note_lock）：锁定未解锁篇只认
/// 标题命中——正文/标签命中会经「搜得到」泄漏正文
/// 存在性，与卡面遮蔽同口径；标题本就明示、照常可搜。
/// 负对照：会话解锁后正文命中恢复（断言锁）。
pub(crate) fn search_hit(memo: &Memo, q: &str, unlocked: bool) -> bool {
    if crate::note_lock::is_masked(memo, unlocked) {
        return memo
            .title
            .as_deref()
            .unwrap_or("")
            .to_lowercase()
            .contains(&q.to_lowercase());
    }
    // 未遮蔽路分两形：锁定且会话解锁走 core 解锁
    // 形（正文命中恢复，索引面 search_haystack 恒
    // 遮蔽不经此路）；未锁定走常规形（本就全文）。
    let reveal_locked_body = memo.locked == Some(true) && unlocked;
    search_haystack_cached(memo, reveal_locked_body).matches(q)
}

/// 卡面派生单点（feat_note_lock）：首页/搜索 MemoRow
/// 与回收页 RecycleCard 共用——同现行卡片布局系统、
/// 同格同列数公式，遮蔽态只换内容面不另套布局：
/// 锁定未解锁时 preview 换锁定占位、tags 清空（标签
/// 源自正文）、cover 不派生（缩略图遮蔽，呈现面以
/// 同几何 .img-cover 占位），标题与卡型（图文/文本，
/// 决定格子形态）保留。遮蔽时不调 summarize/cover_
/// source，正文不进卡面任何字段（零泄漏断言锁本函数
/// 输出，带解锁负对照）。
pub(crate) struct CardFace {
    pub masked: bool,
    pub is_image_card: bool,
    pub title: String,
    pub preview: String,
    pub tags: Vec<String>,
    pub cover: Option<CoverSource>,
}

pub(crate) fn card_face(memo: &Memo, manifest_raw: &str, unlocked: bool) -> CardFace {
    let masked = crate::note_lock::is_masked(memo, unlocked);
    let is_image_card = has_image(memo, manifest_raw);
    let title = memo
        .title
        .clone()
        .filter(|s| !s.trim().is_empty())
        .unwrap_or_else(|| i18n::t("list.untitled"));
    if masked {
        return CardFace {
            masked,
            is_image_card,
            title,
            preview: i18n::t("lock.masked_preview"),
            tags: Vec::new(),
            cover: None,
        };
    }
    let summary = summarize(memo, if is_image_card { 60 } else { 80 });
    CardFace {
        masked,
        is_image_card,
        title,
        preview: summary.preview,
        tags: summary.tags,
        cover: cover_source(memo, manifest_raw),
    }
}

/// 搜索 haystack 缓存容量（条）。单条 = 一篇备忘的
/// 双形态全文小写拼接（KB 级，plain 形态与 spaced
/// 的正文面重叠、约增半量），2048 条约数 MB、浏览
/// 器可承受；且 >1000 档全库
/// 文本可全量驻留，另留约一倍余量给编辑产生的旧键（键含
/// updatedAt，编辑即新键、旧键不再命中）自然沉降淘汰。
const SEARCH_CACHE_CAP: usize = 2048;

/// 有界 LRU（P-W1 根治）：旧实现 HashMap + `len > 512 全清`，
/// 超 512 篇后每次 miss 整表清空、规模档下每键回退全库逐篇
/// 重建搜索文本（旧「300 篇 600ms/键」病灶的复活路径）。改
/// 为逐条淘汰：每条带访问戳，命中只更新戳（O(1)，热路径零
/// 扫描——逐键要对全库逐篇命中，任何每命中线性扫描都会反
/// 成新的热路径税）；仅插入溢出时全表扫最小戳逐出最久未用
/// 条目。热集恒在位、冷条目（旧版本键）戳旧、先被回收。
struct SearchCache {
    /// key → (双形态 haystack, 最近访问戳)
    map: std::collections::HashMap<String, (moment_core::SearchHaystack, u64)>,
    clock: u64,
}

impl SearchCache {
    fn new() -> Self {
        SearchCache {
            map: std::collections::HashMap::new(),
            clock: 0,
        }
    }

    fn tick(&mut self) -> u64 {
        self.clock += 1;
        self.clock
    }

    fn get(&mut self, key: &str) -> Option<moment_core::SearchHaystack> {
        let stamp = self.tick();
        let entry = self.map.get_mut(key)?;
        entry.1 = stamp;
        Some(entry.0.clone())
    }

    fn insert(&mut self, key: String, text: moment_core::SearchHaystack) {
        let stamp = self.tick();
        self.map.insert(key, (text, stamp));
        while self.map.len() > SEARCH_CACHE_CAP {
            let oldest = self
                .map
                .iter()
                .min_by_key(|(_, (_, stamp))| *stamp)
                .map(|(k, _)| k.clone());
            match oldest {
                Some(old) => {
                    self.map.remove(&old);
                }
                None => break,
            }
        }
    }

    #[cfg(test)]
    fn len(&self) -> usize {
        self.map.len()
    }

    #[cfg(test)]
    fn contains(&self, key: &str) -> bool {
        self.map.contains_key(key)
    }
}

thread_local! {
    static SEARCH_CACHE: std::cell::RefCell<SearchCache> =
        std::cell::RefCell::new(SearchCache::new());
}

/// 双形态 haystack 的缓存取用（构造单源在 core：
/// 常规形 search_haystack、锁定会话解锁形
/// search_haystack_unlocked；缓存键含 title——标
/// 题改动不 bump updatedAt 的路径亦不吃旧
/// haystack；键尾分索引/解锁两形——解锁形全文
/// 不得串回遮蔽面、索引形不得顶掉解锁命中）。
fn search_haystack_cached(
    memo: &Memo,
    reveal_locked_body: bool,
) -> moment_core::SearchHaystack {
    let key = format!(
        "{}|{}|{}|{}",
        memo.id,
        memo.updated_at.to_millis().unwrap_or(0),
        memo.title.as_deref().unwrap_or(""),
        if reveal_locked_body { "unlocked" } else { "index" }
    );
    if let Some(hit) = SEARCH_CACHE.with(|c| c.borrow_mut().get(&key)) {
        return hit;
    }
    let haystack = if reveal_locked_body {
        moment_core::search_haystack_unlocked(memo)
    } else {
        moment_core::search_haystack(memo)
    };
    SEARCH_CACHE.with(|c| c.borrow_mut().insert(key, haystack.clone()));
    haystack
}

pub(crate) fn build_groups(memos: &[&Memo], manifest_raw: &str) -> Vec<MemoGroup> {
    let mut pinned = MemoGroup {
        label: i18n::t("group.pinned"),
        images: Vec::new(),
        texts: Vec::new(),
    };
    let mut groups: Vec<MemoGroup> = Vec::new();
    for m in memos {
        let m = *m;
        let is_img = has_image(m, manifest_raw);
        if m.pinned.unwrap_or(false) {
            if is_img { pinned.images.push(m.clone()) } else { pinned.texts.push(m.clone()) }
            continue;
        }
        // 归组更新口径（2026-12-26 裁定，双端同改）。
        let stamp = m.updated_at.to_millis().unwrap_or(0);
        let label = section_label(stamp);
        // 按标签归并而非连续成组：入参按 updatedAt 排序、标签按
        // createdAt 派生，任一备忘被编辑过，两序分叉即可让同一
        // 标签在序列中复现（如 过去7天…过去30天…过去7天）。连续
        // 成组会产出同标签的两个分组，而列表以标签为键控 key
        // （g-{label}）——兄弟键重复违反 Dioxus 键控 diff 的键
        // 唯一不变量，diff 损坏 mount 表后 panic（invalid key，
        // 2026-11-24 真机定因）。归并后每标签至多一组、键唯一
        // 由构造保证；标签单调时输出与连续成组逐项一致。
        let gi = match groups.iter().position(|g| g.label == label) {
            Some(i) => i,
            None => {
                groups.push(MemoGroup { label, images: Vec::new(), texts: Vec::new() });
                groups.len() - 1
            }
        };
        let g = &mut groups[gi];
        if is_img { g.images.push(m.clone()) } else { g.texts.push(m.clone()) }
    }
    let mut out = Vec::new();
    if !pinned.images.is_empty() || !pinned.texts.is_empty() {
        out.push(pinned);
    }
    out.extend(groups);
    out
}

/// 原版 time.js is24hFormat：Intl formatToParts 无 dayPeriod
/// 即 24 小时制（结果缓存，进程内只探一次）。
pub(crate) fn is_24h() -> bool {
    use std::sync::OnceLock;
    static CACHE: OnceLock<bool> = OnceLock::new();
    *CACHE.get_or_init(|| {
        js_sys::eval("(()=>{try{return !new Intl.DateTimeFormat(undefined,{hour:'numeric'}).formatToParts(new Date(2024,0,1,13)).some(function(p){return p.type==='dayPeriod'})}catch(e){return false}})()")
            .ok()
            .and_then(|v| v.as_bool())
            .unwrap_or(false)
    })
}

/// 原版 time.js timeAgo：今天→（24h 时 HH:MM，时分均补零，
/// time.js:23；否则上午/下午 h:MM）；昨天→昨天；同年 M/D；
/// 否则 Y/M/D。
pub(crate) fn time_ago(ts: &moment_core::model::Timestamp) -> String {
    let Some(ms) = ts.to_millis() else {
        return i18n::t("list.now");
    };
    if ms <= 0 {
        return i18n::t("list.now");
    }
    let (y, m, d) = local_ymd(ms);
    let diff = today_day() - crate::timeutil::days_from_civil(y, m, d);
    if diff <= 0 {
        let date = js_sys::Date::new(&wasm_bindgen::JsValue::from_f64(ms as f64));
        let h = date.get_hours();
        let min = date.get_minutes();
        if is_24h() {
            return format!("{h:02}:{min:02}");
        }
        let (ampm, h12) = if h < 12 {
            (i18n::t("time.am"), h % 12)
        } else {
            (i18n::t("time.pm"), h % 12)
        };
        let h12 = if h12 == 0 { 12 } else { h12 };
        format!("{ampm} {h12}:{min:02}")
    } else if diff == 1 {
        i18n::t("group.yesterday")
    } else {
        let (_, ty) = today_info();
        if y == ty {
            format!("{m}/{d}")
        } else {
            format!("{y}/{m}/{d}")
        }
    }
}

/// 封面来源（2026-11-24 用户定案的统一派生，supersede 原版
/// ImageCard「只认第一个 attachment 块」口径——该口径与样式
/// 门 hasImageAttachment 认五种块形分裂，图只存在于 image/
/// gallery/图文卡块中的备忘恒空封面，见 diagnose_list_cover.md）：
/// 封面 = 备忘内**按文档序最靠前的那张自有图**，渲染时按现行
/// doc 动态派生、不落库——删除/新增/换序自动跟随（删首图顺
/// 位次图、拖拽换序跟随新首图）。
/// File = IDB 附件 id（CoverImg 取字节出图）；Url = 已过
/// safe_image_url 的直链（与编辑器内 URL 图同口径、直出 img）。
#[derive(Clone, Debug, PartialEq)]
pub(crate) enum CoverSource {
    File(String),
    Url(String),
}

/// 文档序 = doc 块序深度优先（节点自身先于其 children；双栏
/// layout 下按数据序而非视觉栏序——layout 只是分界点、doc 本
/// 身一份有序表）。逐块候选（命中即停、派生廉价）：
/// - image：fileId（blocks::file_id 双位读）→ File；否则 url
///   过白名单非空 → Url；皆无（空占位块）不算图、继续后找。
/// - gallery：items 序首个可用项（File 恒可用；Url 须过白
///   名单——被拦项在编辑器内亦是空 src，不作封面、看下一项）。
/// - imgTextCard / imageTextRow：fileId → File。
/// - attachment：fileId 且（image 标志为真，或 att_file_is_
///   image_raw 判为图片类文件——manifest 类型优先、文件名扩
///   展名兜底，与编辑器图片页扩围同一判据）→ File。非图附件
///   （PDF 等）跳过、继续后找。
/// 不纳入：musicCard / link-card 的 meta.cover（外部站点封面
/// 图、非备忘自有图，且 has_image 样式门同样不认）；video
/// （非静态图）；MD 段内嵌图（段落按文本卡呈现、样式门不
/// 认，且其图为外链文本的一部分、非块级自有图）。
pub(crate) fn cover_source(memo: &Memo, manifest_raw: &str) -> Option<CoverSource> {
    let hit = memo.doc.iter().find_map(|n| cover_in_node(n, manifest_raw));
    if hit.is_none() {
        // 派生跳过记行（feat_web_diag_decision_coverage）：
        // 候选块存在却全被跳过（白名单/类型/清单判定）时
        // 此前零 Diag、空封面读不出是「本无图」还是「有图
        // 被跳」；log_once 按篇去重，渲染热路径稳态零行。
        let has_candidate = memo.doc.iter().any(|n| {
            matches!(
                n.node_type.as_deref(),
                Some("image" | "gallery" | "imgTextCard" | "imageTextRow" | "attachment")
            )
        });
        if has_candidate {
            // cfg 守卫：本函数有宿主单测，Diag 时钟依赖
            // js_sys、宿主下不可调用；记行只在 wasm 生效。
            #[cfg(target_arch = "wasm32")]
            crate::diag::log_once(
                &format!("cover-none-{}", memo.id),
                "APP",
                &format!(
                    "cover none {}: candidates present, none usable src=home-cover",
                    memo.id
                ),
            );
        }
    }
    hit
}

fn cover_in_node(node: &moment_core::Node, manifest_raw: &str) -> Option<CoverSource> {
    let hit = match node.node_type.as_deref() {
        Some("image") => {
            if let Some(fid) = crate::blocks::file_id(node) {
                Some(CoverSource::File(fid))
            } else {
                node.url
                    .as_deref()
                    .map(moment_core::safe_image_url)
                    .filter(|s| !s.is_empty())
                    .map(CoverSource::Url)
            }
        }
        Some("gallery") => crate::blocks::gallery_items(node)
            .into_iter()
            .find_map(|item| match item {
                crate::blocks::GalleryItem::File(fid) => Some(CoverSource::File(fid)),
                crate::blocks::GalleryItem::Url(u) => {
                    let s = moment_core::safe_image_url(&u);
                    if s.is_empty() {
                        None
                    } else {
                        Some(CoverSource::Url(s))
                    }
                }
            }),
        Some("imgTextCard") | Some("imageTextRow") => {
            crate::blocks::file_id(node).map(CoverSource::File)
        }
        Some("attachment") => crate::blocks::file_id(node).and_then(|fid| {
            let is_inline_image = node.image.unwrap_or(false);
            if is_inline_image {
                return Some(CoverSource::File(fid));
            }
            let name = crate::blocks::att_name_in_manifest(manifest_raw, &fid)
                .or_else(|| node.name.clone())
                .unwrap_or_default();
            if crate::blocks::att_file_is_image_raw(manifest_raw, &fid, &name) {
                Some(CoverSource::File(fid))
            } else {
                None
            }
        }),
        _ => None,
    };
    if hit.is_some() {
        return hit;
    }
    node.children
        .as_ref()?
        .iter()
        .find_map(|k| cover_in_node(k, manifest_raw))
}

/// 待删标记（回收页两态模型，feat_web_recycle_bin）：
/// 备忘 deletedAt 字段 = 删除时刻（毫秒）。标记在 =
/// 该篇在回收页：列表分组、搜索、深链、Wiki 命中与
/// 备份导出等一切消费面都排除该篇；持久保留、无到
/// 期、无自动真删——恢复摘标记回列表，定删只经回收
/// 页漏斗（recycle::commit_pending_deletion）。标记
/// 随备忘落盘持久化，杀进程重开全量再水化进回收集
/// （见 main.rs 加载效应与 recycle 模块头注）。
pub(crate) fn pending_deleted_at(memo: &Memo) -> Option<i64> {
    memo.deleted_at
}

pub(crate) fn is_pending_deleted(memo: &Memo) -> bool {
    pending_deleted_at(memo).is_some()
}

pub(crate) fn ptr_xy(e: &Event<PointerData>) -> (f64, f64) {
    let p = e.data.client_coordinates();
    (p.x, p.y)
}

/// 原版卡片键盘口径：Enter / Space 为打开键（ImageCard.js /
/// SwipeRow.js 的 onKeyDown 同款判定）。
fn is_open_key(e: &Event<KeyboardData>) -> bool {
    match e.key() {
        Key::Enter => true,
        Key::Character(ref c) => c == " ",
        _ => false,
    }
}

/// setTimeout 延时（封面重试节拍用，与原版 300ms 同值）。
async fn sleep_ms(ms: i32) {
    let promise = js_sys::Promise::new(&mut |resolve, _| {
        if let Some(w) = web_sys::window() {
            let _ = w.set_timeout_with_callback_and_timeout_and_arguments_0(&resolve, ms);
        }
    });
    let _ = wasm_bindgen_futures::JsFuture::from(promise).await;
}

/// 封面图（D-21 基线，2026-11-24 随统一派生修订）：候选由
/// cover_source 派生时已定性（块形即图、或附件经 manifest
/// 类型/扩展名判为图片类文件），本组件只负责取图——manifest
/// 登记 type 明确非图片即停（数据冲突时的最后闸门）；字节在
/// 库即出图（与编辑器 BlobMedia 取数对齐：此前 type 未登记
/// 时恒重试至空白，与编辑页同附件可见性分裂）；type 登记为
/// 图时按登记 type 建 Blob（SVG 等格式在 <img> 中拿到正确
/// MIME 才能解码），未登记时无类型建 Blob 靠浏览器嗅探解码
/// （PNG/JPEG/GIF/WebP 均可嗅探）；type 已知为图而字节未到
/// （导入/入仓在途）时按原版 5 次 × 300ms 重试，两侧皆无
/// （附件不存在）即停、渲染空封面占位（.img-cover 无图态）。
/// 管线并入（feat_home_b_tuning_coverimg，承 fix_image_
/// card_skeleton_flash 留账 3）：此前本组件自立管线——信
/// 号恒空起步、每次挂载自行取字节新铸 URL、不入共享缓
/// 存，列表每次呈现封面必先出空占位、图随后才到（与编
/// 辑器图面同形异步）。现与 BlobMedia 共用 MEDIA_URL_
/// CACHE 单点：信号以缓存同步种子初值、effect 先探查
/// 后取字节、成功回填——封面与块内图互为预热，代际内
/// 重呈首帧即带 src 的 img。D-21 取图语义（type 闸门 /
/// typed 建 URL / 5×300ms 重试）逐项保留、只换管线；
/// fid 反应式重载与代际守卫与 BlobMedia 同式（封面派
/// 生随删图/换序变 fid 时不留陈旧图）。
#[component]
pub(crate) fn CoverImg(file_id: String, gen: Signal<u32>, manifest: Signal<String>) -> Element {
    // 同步种子：代际内已解析过的 fid 首帧即图面。
    let mut url = use_signal(|| {
        crate::blocks::cached_media(&file_id, *gen.peek())
            .map(|(u, _)| u)
    });
    // 加载代际（换 fid 竞态守卫，与 BlobMedia 的
    // load_serial 同义）：晚到的旧 fid 结果不覆新封面。
    let mut load_serial = use_signal(|| 0u32);
    use_effect(use_reactive((&file_id,), move |(fid,)| {
        let serial = *load_serial.peek() + 1;
        load_serial.set(serial);
        let g = *gen.peek();
        if let Some((hit, _)) = crate::blocks::cached_media(&fid, g) {
            url.set(Some(hit));
            return;
        }
        spawn(async move {
            // 封面终局记行（feat_web_diag_decision_coverage）：
            // 此前类型闸门停/字节缺失停/重试耗尽/代际弃置
            // 全静默，空封面在 Diag 读不出断点；终局各记一
            // 行（log_once 按 fid+因去重，稳态零新增行）。
            let mut resolved = false;
            for attempt in 0..5 {
                // 重试间隙他面（块内图）可能已解析
                // 同 fid：先探共享缓存、命中即落定。
                if attempt > 0 {
                    if let Some((hit, _)) =
                        crate::blocks::cached_media(&fid, g)
                    {
                        if *load_serial.peek() == serial {
                            url.set(Some(hit));
                        }
                        return;
                    }
                }
                let raw = manifest.read().clone();
                let ty = crate::blocks::att_type_in_manifest(&raw, &fid);
                // 封面 Blob 本体直出对象 URL（任务36），
                // 整图不整读。
                let blob = crate::persist::get_attachment_blob(&fid).await;
                match (ty.as_deref(), blob) {
                    (Some(t), _) if !t.starts_with("image/") => {
                        crate::diag::log_once(
                            &format!("cover-gate-{fid}"),
                            "APP",
                            &format!("cover stop {fid}: manifest type {t} not image src=home-cover"),
                        );
                        resolved = true;
                        break;
                    }
                    (_, Some(b)) => {
                        let u = match ty.as_deref() {
                            Some(t) => crate::idb::blob_url_typed(&b, t),
                            None => crate::idb::blob_url(&b),
                        };
                        if let Some(u) = u {
                            // 成功回填共享缓存（与
                            // BlobMedia 同点同式）：同
                            // 代际内封面/块面互达；失
                            // 败不入、沿重试/停语义。
                            // 尺寸同次解析回填（线 Q）：
                            // 旧形态恒记 None，封面先行
                            // 解析的 fid 在块面命中缓存
                            // 即无预留几何（BlobMedia 命
                            // 中支不重解析），图高随载
                            // 入跳变、补推位移失据。
                            let size = crate::blobio::image_size_blob(&b).await;
                            if let Some((w, h)) = size {
                                crate::imgsize::record_fid_size(&fid, w, h);
                            }
                            crate::blocks::record_media(
                                &fid, g, u.clone(), size);
                            if *load_serial.peek() == serial {
                                url.set(Some(u));
                            } else {
                                crate::diag::log_once(
                                    &format!("cover-stale-{fid}"),
                                    "APP",
                                    &format!("cover discarded: stale serial for {fid} src=home-cover"),
                                );
                            }
                        }
                        resolved = true;
                        break;
                    }
                    (None, None) => {
                        crate::diag::log_once(
                            &format!("cover-missing-{fid}"),
                            "APP",
                            &format!("cover stop {fid}: no manifest type, bytes missing src=home-cover"),
                        );
                        resolved = true;
                        break;
                    }
                    _ => {
                        if attempt < 4 {
                            sleep_ms(300).await;
                        }
                    }
                }
            }
            if !resolved {
                crate::diag::log_once(
                    &format!("cover-retries-{fid}"),
                    "APP",
                    &format!("cover stop {fid}: bytes missing after 5 retries src=home-cover"),
                );
            }
        });
    }));
    let _ = gen.read();
    // 渲染体同步探查（fix_web_firstframe_sync_seed，
    // 与 BlobMedia 同点同理）：信号为空时在渲染体以
    // 现行 (fid, gen) 直查共享缓存，命中即首帧带 src
    // 的 img、不先行提交空占位 div（probe_img_first-
    // frame ④ 红态：回列先插 div.img-cover、约 3ms
    // 后才被 img 替换）。
    let url_state = url.read().clone().or_else(|| {
        crate::blocks::cached_media(&file_id, *gen.peek())
            .map(|(u, _)| u)
    });
    rsx! {
        if let Some(u) = url_state.as_ref() {
            // draggable=false：封面为真实 IMG 后，鼠标按下拖动会触发
            // 浏览器原生图片拖拽（dragstart+pointercancel）劫持行左滑
            // 手势；禁原生拖拽使指针事件完整归行手势（probe_root_dim ③ 锁）。
            img { class: "img-cover", src: "{u}", alt: "", draggable: "false" }
        } else {
            div { class: "img-cover" }
        }
    }
}

/// 标签 chips（原版 .glass-tag.item-tag：10px/18px 行高，
/// 全部渲染，>2 时多一个 +N，与原版一致）。
#[component]
pub(crate) fn TagList(tags: Vec<String>) -> Element {
    if tags.is_empty() {
        return rsx! {};
    }
    rsx! {
        div { class: "item-tag-list",
            for (i, tag) in tags.iter().enumerate() {
                span {
                    class: "glass-tag item-tag",
                    // W-1：原版每标签带 data-tag-index，宽屏
                    // CSS 据此只露前 2 个（base.css 宽屏块规
                    // 则），其余归 +N；缺此属性隐藏永不命中、
                    // 第 3 个与 +N 重复计数。
                    "data-tag-index": "{i}",
                    key: "{tag}-{i}",
                    // 呈现剥 #（tag_label 单点，值本体
                    // 不动；key 仍用原值保身份稳定）。
                    "{tag_label(tag)}"
                }
            }
            if tags.len() > 2 {
                span {
                    class: "glass-tag item-tag item-tag-more",
                    "+{tags.len() - 2}"
                }
            }
        }
    }
}

/// 一行笔记（原版 SwipeRow / ImageCard 的合一实现）：
/// .swipe-wrapper > .swipe-actions（进度揭示） + .list-item / .img-card。
/// 多选进入单点（行长按与探针/桥面同出此点，
/// impl_list_multiselect）：该篇即勾选；已在多选
/// 态不重入（点按切换承担勾选变更）。
pub(crate) fn multi_enter(
    mut active: Signal<bool>,
    mut sel: Signal<std::collections::HashSet<String>>,
    mid: &str,
) {
    if *active.read() {
        return;
    }
    active.set(true);
    let mut s = std::collections::HashSet::new();
    s.insert(mid.to_string());
    sel.set(s);
    diag::trace("APP", &format!("multi enter {mid}"));
}

/// 勾选切换单点（多选态行点按）。
pub(crate) fn multi_toggle(
    mut sel: Signal<std::collections::HashSet<String>>,
    mid: &str,
) {
    let mut s = sel.read().clone();
    if !s.remove(mid) {
        s.insert(mid.to_string());
    }
    diag::trace("APP", &format!("multi toggle {mid} n={}", s.len()));
    sel.set(s);
}

/// 长按计时臂（MemoRow 两卡共用）：450ms 后令牌
/// 仍有效（未抬手/未移动接管/未滑动）且行未滑开
/// → 触发多选进入并置 suppress 吞尾随 click。
/// 450ms 与原生同值；与编辑器块拾起 480ms 有意
/// 区分（列表无拾起、呈现不混淆）。
#[allow(clippy::too_many_arguments)]
fn arm_longpress(
    token: Signal<u64>,
    my: u64,
    mut suppress: Signal<bool>,
    mut pressing: Signal<bool>,
    off: Signal<i32>,
    moved: Signal<bool>,
    mid: String,
    on_longpress: EventHandler<String>,
) {
    spawn(async move {
        sleep_ms(450).await;
        if *token.read() != my {
            return;
        }
        pressing.set(false);
        if *off.read() != 0 || *moved.read() {
            return;
        }
        suppress.set(true);
        // 触发确认反馈（tune_longpress_feel 具名项）：
        // navigator.vibrate 按平台能力渐进增强——有能
        // 力即震 10ms；无能力（iOS Safari 已知不支持）
        // 不假装，确认由多选呈现本身承担（勾选框与操
        // 作栏进场）。eval 回值即本次能力实证、记行留
        // 痕（haptic=vibrate/none 两分）。
        let mut vib_eval = document::eval(
            "dioxus.send(typeof navigator.vibrate === 'function' ? (navigator.vibrate(10), 1) : 0);",
        );
        let vib = vib_eval.recv::<i64>().await.unwrap_or(0);
        diag::trace("APP", &format!("row longpress multi {mid}"));
        diag::trace(
            "APP",
            &format!(
                "row longpress haptic {}",
                if vib == 1 { "vibrate" } else { "none" }
            ),
        );
        on_longpress.call(mid);
    });
}

/// 勾选框（多选态行呈现，impl_multiselect_check_
/// left_20261203 改位）：形态复用回收页勾选框单
/// 点口径（.recycle-check：20px circle/check-
/// circle 图标、stroke 2、未选次级色/已选 accent、
/// 无底盘——与 recycle.rs 同字面同类名）；位置在
/// 卡片本体左侧外（.swipe-wrapper 左内边、垂直
/// 居中），卡片经 wrapper padding-left 32（框
/// 20 + 间隙 12，回收页行内 gap 同值）内缩让位，
/// 定位/动画在 base.css .multi-check（与原生
/// MultiCheckCircle 同语义）。旧右上盘形圈已退役。
#[component]
fn MultiCheck(selected: bool) -> Element {
    rsx! {
        span {
            class: if selected { "recycle-check multi-check on" } else { "recycle-check multi-check" },
            dangerous_inner_html: if selected {
                "{icons::svg_markup(\"check-circle\", 20, \"2\", \"currentColor\")}"
            } else {
                "{icons::svg_markup(\"circle\", 20, \"2\", \"currentColor\")}"
            },
        }
    }
}

/// 揭示宽量测单点（线 AJ；线 I 三钮缩小
/// 去文字）：网格方卡认卡面宽派生圆钮揭示
/// 宽，列表行恒 180（三钮 48 圆钮+隙+
/// 内距）。挂载与
/// 按下两时点调用（旋转/缩放后按下即校准）。
fn measure_swipe_reveal(mid: String, mut reveal: Signal<i32>) {
    spawn(async move {
        let js = format!(
            "const w=document.querySelector('[data-mid=\"{mid}\"]');\
             if(!w){{dioxus.send(180);}}else{{\
             const c=w.querySelector('.list-item,.img-card');\
             const r=(c||w).getBoundingClientRect();\
             const grid=!!w.closest('.container')&&Math.abs(r.height-r.width)<3;\
             if(!grid){{dioxus.send(180);}}else{{\
             const d=Math.min(52,Math.max(44,r.width*0.23));\
             dioxus.send(Math.round(d+18));}}}}"
        );
        let mut ev = document::eval(&js);
        if let Ok(v) = ev.recv::<i64>().await {
            if v > 0 {
                reveal.set(v as i32);
            }
        }
    });
}

#[component]
pub(crate) fn MemoRow(
    memo: Memo,
    expand_text: Option<String>,
    on_open: EventHandler<String>,
    on_pin: EventHandler<String>,
    on_delete: EventHandler<String>,
    on_lock: EventHandler<String>,
    on_expand: EventHandler<()>,
    on_longpress: EventHandler<String>,
    multi_active: bool,
    multi_selected: bool,
    gen: Signal<u32>,
    manifest: Signal<String>,
) -> Element {
    let mid = memo.id.to_string();
    let pinned = memo.pinned.unwrap_or(false);
    let locked = memo.is_locked();
    let manifest_raw = manifest.read().clone();
    // 卡面单源派生（含锁定遮蔽，见 card_face）：布局
    // 形态（卡型/格子/列数）与未锁定逐格一致，只换
    // 正文/标签/缩略图为遮蔽态。
    let face = card_face(
        &memo,
        &manifest_raw,
        crate::note_lock::session_unlocked(&mid),
    );
    let is_image_card = face.is_image_card;
    let cover_el = if face.masked {
        rsx! {
            div { class: "img-cover img-cover-locked", aria_hidden: "true",
                span { class: "lock-cover-orb",
                    { icons::Icon(icons::IconProps { name: "lock".to_string(), size: 18, stroke_width: "1.8".to_string(), stroke: "var(--text-secondary)".to_string() }) }
                }
            }
        }
    } else {
        match &face.cover {
            Some(CoverSource::File(fid)) => rsx! {
                CoverImg { file_id: fid.clone(), gen, manifest }
            },
            Some(CoverSource::Url(u)) => rsx! {
                img { class: "img-cover", src: "{u}", alt: "", draggable: "false" }
            },
            None => rsx! {
                div { class: "img-cover" }
            },
        }
    };
    let summary = Summary {
        preview: face.preview.clone(),
        tags: face.tags.clone(),
    };
    let ago = time_ago(&memo.updated_at);
    let title_text = face.title.clone();

    let mut off = use_signal(|| 0i32);
    let mut drag = use_signal(|| Option::<(f64, f64, i32, bool)>::None);
    let mut moved = use_signal(|| false);
    // 长按进多选（impl_list_multiselect）：令牌
    // （按下递增、抬手/接管再递增作废）、按下态
    // （.pressing 呈现驱动）、尾随 click 吞咽。
    let mut press_token = use_signal(|| 0u64);
    let mut pressing = use_signal(|| false);
    let mut suppress = use_signal(|| false);
    let press_cls = if *pressing.read() { " pressing" } else { "" };
    let wrapper_sel = if multi_selected { "multi-selected" } else { "" };
    // 多选态 wrapper 让位（勾选框改位）：padding-
    // left 内缩驱动在 base.css .multi-active。
    let wrapper_multi = if multi_active { " multi-active" } else { "" };
    let offset = *off.read();
    // 揭示宽动态单点（线 AJ；线 I 缩小）：
    // 列表行恒 180（三钮 48 圆钮）；网格方
    // 卡按卡面宽派生圆钮径
    // clamp(44, 卡宽×0.23, 52)+18（与 iOS
    // GridSwipeMetrics 同公式同值）。卡面宽
    // 经 eval 量测（挂载与按下时刷新，旋转/
    // 缩放后按下即校准），CSS 钮径认 cqw
    // 同公式、探针锁两值一致。
    let reveal = use_signal(|| 180i32);
    {
        let mid = mid.clone();
        use_effect(move || {
            measure_swipe_reveal(mid.clone(), reveal);
        });
    }
    let reveal_w = *reveal.read();
    // 吸附阈：揭示半宽与 55 取小（列表旧
    // 240/新 180 恒 55、网格恒半宽，线 I
    // 缩小后行为逐值不变）。
    let snap_t = (reveal_w / 2).min(55);
    let p = (offset.unsigned_abs() as f64 / reveal_w as f64).min(1.0);
    let pin_p = ((p - 0.35) / 0.65).clamp(0.0, 1.0);
    let del_p = (p / 0.55).clamp(0.0, 1.0);
    let dragging = drag.read().is_some();
    let pe = if offset == -reveal_w { "auto" } else { "none" };
    let trans = if dragging {
        "none"
    } else {
        "transform 0.22s cubic-bezier(0.25,0.46,0.45,0.94)"
    };
    // aria-label 锁定态（锁定批三）：遮蔽态明示
    // 已锁定+点按验证后打开，会话已解锁明示已
    // 解锁，未锁定不缀。
    let lock_aria = if face.masked {
        format!(", {}", i18n::t("lock.aria_masked"))
    } else if locked {
        format!(", {}", i18n::t("lock.aria_unlocked"))
    } else {
        String::new()
    };
    let aria_img = format!(
        "{}{}",
        i18n::tf("aria.image_note_open", &[("title", &title_text)]),
        lock_aria
    );
    let aria_text = format!(
        "{}{}",
        i18n::tf("aria.note_open", &[("title", &title_text)]),
        lock_aria
    );

    rsx! {
        div { class: "swipe-wrapper {wrapper_sel}{wrapper_multi}",
            "data-mid": "{mid}",
            style: "--swipe-off:{offset}px;",
            if multi_active {
                MultiCheck { selected: multi_selected }
            }
            // 线 I：三钮去可见文字、图标居中，
            // 五语键转 aria-label/title 保留。
            div { class: "swipe-actions",
                button {
                    class: "swipe-action-btn act-pin",
                    "aria-label": if pinned { i18n::t("action.unpin") } else { i18n::t("action.pin") },
                    title: if pinned { i18n::t("action.unpin") } else { i18n::t("action.pin") },
                    style: "transform:translateX({(1.0 - pin_p) * 60.0}px);opacity:{pin_p};pointer-events:{pe};",
                    onclick: {
                        let mid = mid.clone();
                        move |_| {
                            off.set(0);
                            diag::log("APP", &format!("row pin tap {mid}"));
                            on_pin.call(mid.clone());
                        }
                    },
                    { icons::Icon(icons::IconProps { name: if pinned { "pin-off".to_string() } else { "pin".to_string() }, size: 20, stroke_width: "2.2".to_string(), stroke: "var(--color-white)".to_string() }) }
                }
                // 左滑锁定钮（锁定批三）：置顶/锁定/
                // 删除三钮，锁定先验证（on_lock 单点）。
                button {
                    class: "swipe-action-btn act-lock",
                    "aria-label": if locked { i18n::t("lock.bar_remove") } else { i18n::t("lock.bar_lock") },
                    title: if locked { i18n::t("lock.bar_remove") } else { i18n::t("lock.bar_lock") },
                    style: "transform:translateX({(1.0 - pin_p) * 45.0}px);opacity:{pin_p};pointer-events:{pe};",
                    onclick: {
                        let mid = mid.clone();
                        move |_| {
                            off.set(0);
                            diag::log("APP", &format!("row lock tap {mid} src=note-lock"));
                            on_lock.call(mid.clone());
                        }
                    },
                    { icons::Icon(icons::IconProps { name: if locked { "lock-open".to_string() } else { "lock".to_string() }, size: 20, stroke_width: "2.2".to_string(), stroke: "var(--color-white)".to_string() }) }
                }
                button {
                    class: "swipe-action-btn act-del",
                    "aria-label": "{i18n::t(\"action.delete\")}",
                    title: "{i18n::t(\"action.delete\")}",
                    style: "transform:translateX({(1.0 - del_p) * 30.0}px);opacity:{del_p};pointer-events:{pe};",
                    onclick: {
                        let mid = mid.clone();
                        move |_| {
                            off.set(0);
                            diag::log("APP", &format!("row delete tap {mid}"));
                            on_delete.call(mid.clone());
                        }
                    },
                    { icons::Icon(icons::IconProps { name: "del".to_string(), size: 20, stroke_width: "2.2".to_string(), stroke: "var(--color-white)".to_string() }) }
                }
            }
            if is_image_card {
                div {
                    class: "img-card{press_cls}",
                    // D-21：原版 ImageCard 键盘可达性逐值——
                    // role=group、tabIndex=0、aria-label 硬编码
                    // 中文与原版一致（blocks.rs 既有 aria 先例）。
                    role: "group",
                    tabindex: 0,
                    "aria-label": "{aria_img}",
                    style: "transform:translateX({offset}px);transition:{trans};touch-action:pan-y;",
                    onkeydown: {
                        let mid = mid.clone();
                        move |e: Event<KeyboardData>| {
                            if !is_open_key(&e) { return; }
                            e.prevent_default();
                            // 原版 onKeyDown：左滑开启态下无操作，
                            // 未开启才打开（与文本卡的开启态收起
                            // 不同，原版两组件本就如此）。
                            if *off.read() == 0 && !*moved.read() {
                                diag::log("APP", &format!("row open key {mid}"));
                                on_open.call(mid.clone());
                            }
                        }
                    },
                    onpointerdown: {
                        let mid = mid.clone();
                        move |e: Event<PointerData>| {
                            measure_swipe_reveal(mid.clone(), reveal);
                            let (x, y) = ptr_xy(&e);
                            drag.set(Some((x, y, *off.read(), false)));
                            let my = *press_token.read() + 1;
                            press_token.set(my);
                            pressing.set(true);
                            arm_longpress(press_token, my, suppress, pressing, off, moved, mid.clone(), on_longpress);
                        }
                    },
                    onpointermove: move |e: Event<PointerData>| {
                        let drag_cur = *drag.read();
                        if let Some((sx, sy, base, engaged)) = drag_cur {
                            let (x, y) = ptr_xy(&e);
                            let dx = x - sx;
                            let dy = y - sy;
                            let mut eng = engaged;
                            if !eng && dy.abs() > dx.abs() + 8.0 {
                                // 纵向接管 = 滚动意图：长按
                                // 武装在此取消（决策记行，
                                // tune_longpress_feel）。
                                diag::trace("APP", "row longpress cancel scroll");
                                drag.set(None);
                                off.set(0);
                                { let t = *press_token.read() + 1; press_token.set(t); }
                                pressing.set(false);
                                return;
                            }
                            if !eng && dx.abs() > 5.0 {
                                // 横向接管 = 左滑意图：长按
                                // 武装在此取消（决策记行，
                                // tune_longpress_feel）。
                                diag::trace("APP", "row longpress cancel swipe");
                                eng = true;
                                { let t = *press_token.read() + 1; press_token.set(t); }
                                pressing.set(false);
                            }
                            if eng {
                                if dx.abs() > 8.0 { moved.set(true); }
                                off.set((base + dx as i32).clamp(-reveal_w, 0));
                                drag.set(Some((sx, sy, base, true)));
                            }
                        }
                    },
                    onpointerup: move |_| {
                        { let t = *press_token.read() + 1; press_token.set(t); }
                        pressing.set(false);
                        if drag.read().is_some() {
                            let cur = *off.read();
                            off.set(if cur < -snap_t { -reveal_w } else { 0 });
                            drag.set(None);
                        }
                    },
                    onpointercancel: move |_| {
                        { let t = *press_token.read() + 1; press_token.set(t); }
                        pressing.set(false);
                        drag.set(None);
                        off.set(0);
                    },
                    onclick: {
                        let mid = mid.clone();
                        move |_| {
                            // 原版 ImageCard 点按：左滑开启态下无
                            // 操作——不收起、不打开（与上方键盘路
                            // 径同口径；文本卡开启态点按收起是
                            // SwipeRow 的另一口径，不在此列）。
                            // 开启态判定读信号现值不用渲染快照：
                            // 手势尾随的 click 可能赶在手势写信号
                            // 后的重渲染之前派发，快照滞后会误判
                            // 未开启、走下方 moved 吞掉路径而漏记
                            // 本行（原版同理读 gesture ref 现值）。
                            if *suppress.read() { suppress.set(false); return; }
                            if *off.read() != 0 {
                                diag::log("APP", &format!("row open-state tap noop {mid} src=home"));
                                return;
                            }
                            if *moved.read() { moved.set(false); return; }
                            diag::trace("APP", &format!("row open {mid}"));
                            on_open.call(mid.clone());
                        }
                    },
                    {cover_el}
                    div { class: "img-body",
                        div { class: "img-text",
                            div { class: "t",
                                // 置顶圆点图文卡默认不显
                                // （现行），noteCardLayout
                                // pinPosition trailing/corner
                                // 才显（base.css ncl 规则）。
                                if pinned { span { class: "pin-dot pin-dot-img" } }
                                // 图文卡遮蔽态只留封面中央锁，
                                // 内联锁仅会话已解锁显（单锁）。
                                if locked && !face.masked {
                                    span { class: "lock-badge lock-badge-open", aria_hidden: "true",
                                        { icons::Icon(icons::IconProps { name: "lock-open".to_string(), size: 13, stroke_width: "2.2".to_string(), stroke: "var(--text-secondary)".to_string() }) }
                                    }
                                }
                                span { class: "img-card-title-text", "{title_text}" }
                                TagList { tags: summary.tags.clone() }
                            }
                            div { class: "m",
                                if face.masked {
                                    span { class: "lock-skel lock-skel-row", aria_hidden: "true", span { class: "lock-skel-bar" } }
                                    span { "{ago}" }
                                } else {
                                    span { "{ago}" }
                                    span { class: "glass-label card-meta-text", "· {summary.preview}" }
                                }
                                if let Some(et) = expand_text.clone() {
                                    button {
                                        class: "expand-btn",
                                        // D-21：aria-label 与原版同值；
                                        // keydown 阻断冒泡等价于原版
                                        // onKeyDown 的 target===currentTarget
                                        // 守卫（按钮是卡内唯一可聚焦后代，
                                        // 其回车/空格只触发自身 click）。
                                        "aria-label": "{et}",
                                        onkeydown: move |e: Event<KeyboardData>| e.stop_propagation(),
                                        onclick: {
                                            let mid = mid.clone();
                                            move |e| {
                                                e.stop_propagation();
                                                diag::trace("APP", &format!("row expand tap {mid}"));
                                                on_expand.call(());
                                            }
                                        },
                                        "{et}"
                                    }
                                }
                            }
                        }
                    }
                }
            } else {
                div {
                    class: "list-item{press_cls}",
                    // D-21：原版 SwipeRow 键盘可达性逐值——
                    // role=group、tabIndex=0、aria-label 硬编码
                    // 中文与原版一致。
                    role: "group",
                    tabindex: 0,
                    "aria-label": "{aria_text}",
                    style: "transform:translateX({offset}px);transition:{trans};touch-action:pan-y;",
                    onkeydown: {
                        let mid = mid.clone();
                        move |e: Event<KeyboardData>| {
                            if !is_open_key(&e) { return; }
                            e.prevent_default();
                            // 原版 onKeyDown：左滑开启态下先收起，
                            // 否则打开（与 onclick 同路）。
                            if *off.read() != 0 {
                                off.set(0);
                                diag::trace("APP", &format!("row close key {mid}"));
                            } else if !*moved.read() {
                                diag::log("APP", &format!("row open key {mid}"));
                                on_open.call(mid.clone());
                            }
                        }
                    },
                    onpointerdown: {
                        let mid = mid.clone();
                        move |e: Event<PointerData>| {
                            measure_swipe_reveal(mid.clone(), reveal);
                            let (x, y) = ptr_xy(&e);
                            drag.set(Some((x, y, *off.read(), false)));
                            let my = *press_token.read() + 1;
                            press_token.set(my);
                            pressing.set(true);
                            arm_longpress(press_token, my, suppress, pressing, off, moved, mid.clone(), on_longpress);
                        }
                    },
                    onpointermove: move |e: Event<PointerData>| {
                        let drag_cur = *drag.read();
                        if let Some((sx, sy, base, engaged)) = drag_cur {
                            let (x, y) = ptr_xy(&e);
                            let dx = x - sx;
                            let dy = y - sy;
                            let mut eng = engaged;
                            if !eng && dy.abs() > dx.abs() + 8.0 {
                                // 纵向接管 = 滚动意图：长按
                                // 武装在此取消（决策记行，
                                // tune_longpress_feel）。
                                diag::trace("APP", "row longpress cancel scroll");
                                drag.set(None);
                                off.set(0);
                                { let t = *press_token.read() + 1; press_token.set(t); }
                                pressing.set(false);
                                return;
                            }
                            if !eng && dx.abs() > 5.0 {
                                // 横向接管 = 左滑意图：长按
                                // 武装在此取消（决策记行，
                                // tune_longpress_feel）。
                                diag::trace("APP", "row longpress cancel swipe");
                                eng = true;
                                { let t = *press_token.read() + 1; press_token.set(t); }
                                pressing.set(false);
                            }
                            if eng {
                                if dx.abs() > 8.0 { moved.set(true); }
                                off.set((base + dx as i32).clamp(-reveal_w, 0));
                                drag.set(Some((sx, sy, base, true)));
                            }
                        }
                    },
                    onpointerup: move |_| {
                        { let t = *press_token.read() + 1; press_token.set(t); }
                        pressing.set(false);
                        if drag.read().is_some() {
                            let cur = *off.read();
                            off.set(if cur < -snap_t { -reveal_w } else { 0 });
                            drag.set(None);
                        }
                    },
                    onpointercancel: move |_| {
                        { let t = *press_token.read() + 1; press_token.set(t); }
                        pressing.set(false);
                        drag.set(None);
                        off.set(0);
                    },
                    onclick: {
                        let mid = mid.clone();
                        move |_| {
                            // 手势尾随 click 必须先于开启态收起
                            // 分支判定：本次手势有过有效位移时，
                            // 这记 click 是拖拽的尾随事件、不是
                            // 点按——桌面鼠标路径没有触摸的 click
                            // 抑制、必然尾随，若先走收起分支，
                            // 左滑刚打开的动作层会被它立即收起
                            // （桌面左滑删除/置顶不可用）；触摸
                            // 路径同口径、行为不变。无位移的普
                            // 通点按仍走下方开启态收起 / 打开备
                            // 忘两分支，语义逐字不变。
                            if *suppress.read() { suppress.set(false); return; }
                            if *moved.read() { moved.set(false); return; }
                            if *off.read() != 0 { off.set(0); return; }
                            diag::trace("APP", &format!("row open {mid}"));
                            on_open.call(mid.clone());
                        }
                    },
                    div { class: "item-left",
                        div { class: "item-title", style: "display:flex;align-items:center;gap:6px;width:100%;",
                            div { class: "item-title-main",
                                if pinned { span { class: "pin-dot" } }
                                if locked {
                                    span { class: if face.masked { "lock-badge" } else { "lock-badge lock-badge-open" }, aria_hidden: "true",
                                        { icons::Icon(icons::IconProps { name: if face.masked { "lock".to_string() } else { "lock-open".to_string() }, size: 13, stroke_width: "2.2".to_string(), stroke: "var(--text-secondary)".to_string() }) }
                                    }
                                }
                                span { class: "item-title-text", "{title_text}" }
                            }
                            TagList { tags: summary.tags.clone() }
                        }
                        div { class: "item-meta lock-meta",
                            if face.masked {
                                span { class: "lock-skel", aria_hidden: "true",
                                    span { class: "lock-skel-bar" }
                                    span { class: "lock-skel-bar" }
                                    span { class: "lock-skel-bar" }
                                }
                                span { "{ago}" }
                            } else {
                                span { class: "card-meta-text", "{ago}\u{00a0}\u{00a0}{summary.preview}" }
                            }
                            if let Some(et) = expand_text.clone() {
                                button {
                                    class: "expand-btn",
                                    // D-21：同图片卡展开按钮——
                                    // aria-label 与原版同值，keydown
                                    // 阻断冒泡等价于原版目标守卫。
                                    "aria-label": "{et}",
                                    onkeydown: move |e: Event<KeyboardData>| e.stop_propagation(),
                                    onclick: {
                                        let mid = mid.clone();
                                        move |e| {
                                            e.stop_propagation();
                                            diag::trace("APP", &format!("row expand tap {mid}"));
                                            on_expand.call(());
                                        }
                                    },
                                    "{et}"
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

/// 新建笔记卡（原版列表首行虚拟 SwipeRow：无滑动操作，
/// 标题新建笔记（弱色）、副行「现在  点击记录你的瞬间」）。
#[component]
pub(crate) fn NewCard(
    on_new: EventHandler<()>,
    /// 天气（W-3）：有数据时在 .list-item 末尾追加天气块
    /// （原版 SwipeRow isNewCard 分支同位）；宽屏下 base.css
    /// 的 last-child 规则把它排成方卡底部行。
    weather: Option<crate::weather::WeatherData>,
) -> Element {
    let weather_el = weather.as_ref().map(|w| {
        // 呈现本地化（G-5）：城市名/状况文本经
        // WeatherData 呈现单点按当前语言解析。
        let city = w.display_city();
        let condition = w.display_condition();
        let city_line = if condition.is_empty() {
            city
        } else if city.is_empty() {
            condition
        } else {
            format!("{city} {condition}")
        };
        rsx! {
            div { class: "newcard-weather",
                span { class: "weather-temp", "{w.temp}°" }
                span { class: "weather-city", "{city_line}" }
            }
        }
    });
    rsx! {
        div { class: "swipe-wrapper",
            div {
                // new-card 标记供 noteCardLayout
                // 样式排除新建卡（非笔记卡）。
                class: "list-item new-card",
                // D-21：原版 SwipeRow 新建卡同款键盘可达性——
                // role=group、tabIndex=0、aria-label 硬编码
                // 中文与原版一致。
                role: "group",
                tabindex: 0,
                "aria-label": "{i18n::t(\"aria.new_note_open\")}",
                onkeydown: move |e: Event<KeyboardData>| {
                    if !is_open_key(&e) { return; }
                    e.prevent_default();
                    diag::log("APP", "row new key");
                    on_new.call(());
                },
                onclick: move |_| {
                    diag::log("APP", "row new tap");
                    on_new.call(());
                },
                div { class: "item-left",
                    div { class: "item-title new-card-title", style: "display:flex;align-items:center;gap:6px;width:100%;",
                        div { class: "item-title-main",
                            span { class: "item-title-text", "{i18n::t(\"list.new_note\")}" }
                        }
                    }
                    div { class: "item-meta",
                        span { "{i18n::t(\"list.now\")}\u{00a0}\u{00a0}{i18n::t(\"list.new_note_sub\")}" }
                    }
                }
                {weather_el}
            }
        }
    }
}

/// 三态空状态（批 12 P-U2）：空库 / 搜索零结果 / 加载失败
/// 的统一呈现。原版三态皆近空白（空库仅一行弱文案、搜索
/// 零结果与加载失败完全无呈现），本组件为行为补齐：大图
/// 标（弱化）+ 标题 + 说明 + 单一动作按钮，三态动作分别
/// 为新建备忘 / 清除搜索 / 重新加载。呈现打点在 App 侧
/// （empty state shown: <kind>，种类变化才记）。
#[component]
pub(crate) fn EmptyState(
    icon: String,
    title: String,
    sub: String,
    action_label: String,
    on_action: EventHandler<()>,
) -> Element {
    rsx! {
        div { class: "empty-state",
            // icon 入参为图标集名（icons::paths），渲染为 SVG（弃 emoji）。
            div { class: "empty-state-icon", dangerous_inner_html: "{crate::icons::svg_markup(&icon, 44, \"2.5\", \"currentColor\")}" }
            div { class: "empty-state-title", "{title}" }
            div { class: "empty-state-sub", "{sub}" }
            button {
                class: "empty-state-btn",
                onclick: move |_| on_action.call(()),
                "{action_label}"
            }
        }
    }
}

/// 个人头像来源三级（impl_home_avatar_20261204，与原生
/// ProfileAvatarCore 同规）：① 用户编辑头像（localStorage
/// profile_avatar）② 账号头像（Google，localStorage
/// google_avatar）③ 恐龙。编辑恒最高——账号侧更新只在
/// 未编辑时可见（编辑后账号换图不覆盖，由本派生构造
/// 保证）。派生纯函数单点，呈现与手势面只读其结果。
#[derive(Debug, PartialEq)]
pub(crate) enum HomeAvatarSource {
    Edited(String),
    Account(String),
    Dino,
}

pub(crate) fn home_avatar_source(
    edited: Option<String>,
    account: Option<String>,
) -> HomeAvatarSource {
    let keep = |v: Option<String>| v.filter(|s| !s.is_empty());
    if let Some(u) = keep(edited) {
        return HomeAvatarSource::Edited(u);
    }
    if let Some(u) = keep(account) {
        return HomeAvatarSource::Account(u);
    }
    HomeAvatarSource::Dino
}

/// localStorage 读单点（头像两键与其余消费面共用形态）。
pub(crate) fn local_storage_item(key: &str) -> Option<String> {
    web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
        .and_then(|s| s.get_item(key).ok().flatten())
}

/// localStorage 写单点（None = 摘键，与读侧空串同义
/// 皆为「无」；个人头像写入/清除只经本点）。
pub(crate) fn set_local_storage_item(key: &str, value: Option<&str>) {
    if let Some(s) = web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
    {
        match value {
            Some(v) => {
                let _ = s.set_item(key, v);
            }
            None => {
                let _ = s.remove_item(key);
            }
        }
    }
}

/// 头像内容：个人头像派生（编辑 > Google 账号 > 恐龙）。
/// remount_gen = 方案代际：根元素以其为键，翻转时在本组件模板内
/// 重挂（玻璃背板层在新方案下首次合成）。键不能挂在组件调用处
/// ——本框架下组件键变化不重挂子组件根节点（探针实证），必须
/// 落到根元素上（与 SearchCapsule 的元素键同一机制）。
/// src_gen = 头像代际（编辑写入/清除时由 App 递增）：本组件
/// 订阅其变化重读 localStorage 派生（编辑即时收敛）。
#[component]
pub(crate) fn AvatarContent(remount_gen: u32, src_gen: u32) -> Element {
    let _ = src_gen;
    let source = home_avatar_source(
        local_storage_item("profile_avatar"),
        local_storage_item("google_avatar"),
    );
    let google = match &source {
        HomeAvatarSource::Edited(u) | HomeAvatarSource::Account(u) => {
            Some(u.clone())
        }
        HomeAvatarSource::Dino => None,
    };
    // 圆径单源 --home-avatar（竖屏 72×scale、横屏
    // 竖栏 56，tokens/base 两处定义）：圆与恐龙构图
    // 同消费，横竖比例恒一致。
    let dino = icons::dino_avatar_markup("var(--home-avatar)");
    rsx! {
        if let Some(src) = google {
            img {
                key: "{remount_gen}",
                src: "{src}",
                alt: "",
                style: "width:var(--home-avatar);height:var(--home-avatar);border-radius:var(--radius-circle);display:block;object-fit:cover;",
            }
        } else {
            div {
                key: "{remount_gen}",
                // -webkit- 版字面量前置（fix_web_glass_frost：
                // WebKit 前缀版 backdrop-filter 对 var() 静默
                // 失效，字面量 = --glass-control-filter 浅色
                // 首定义，verify §24 锁逐值；标准版 var 后置
                // 认令牌深浅）。
                style: "width:var(--home-avatar);height:var(--home-avatar);-webkit-backdrop-filter:blur(16px) saturate(1.5);backdrop-filter:var(--glass-control-filter);border-radius:var(--radius-circle);background:var(--glass-control-bg);border:0.5px solid var(--glass-control-border);display:block;overflow:hidden;",
                span {
                    class: "dino-avatar-face",
                    dangerous_inner_html: "{dino}"
                }
            }
        }
    }
}

#[cfg(test)]
mod home_avatar_tests {
    use super::{home_avatar_source, HomeAvatarSource};

    fn s(v: &str) -> Option<String> {
        Some(v.to_string())
    }

    #[test]
    fn edited_beats_account() {
        // 编辑恒最高：账号值无论为何都不覆盖（负对照）。
        assert_eq!(
            home_avatar_source(s("data:edited"), s("https://acc")),
            HomeAvatarSource::Edited("data:edited".into())
        );
        assert_eq!(
            home_avatar_source(s("data:edited"), None),
            HomeAvatarSource::Edited("data:edited".into())
        );
    }

    #[test]
    fn account_then_dino_fallback() {
        assert_eq!(
            home_avatar_source(None, s("https://acc")),
            HomeAvatarSource::Account("https://acc".into())
        );
        assert_eq!(
            home_avatar_source(None, None),
            HomeAvatarSource::Dino
        );
    }

    #[test]
    fn empty_string_is_absent() {
        // 清除编辑 = 空串/缺键同义：回落账号级，再回落恐龙。
        assert_eq!(
            home_avatar_source(s(""), s("https://acc")),
            HomeAvatarSource::Account("https://acc".into())
        );
        assert_eq!(
            home_avatar_source(s(""), s("")),
            HomeAvatarSource::Dino
        );
    }
}

#[cfg(test)]
mod cover_tests {
    use super::{cover_source, has_image, CoverSource};

    fn memo(doc: serde_json::Value) -> moment_core::Memo {
        serde_json::from_value(serde_json::json!({
            "id": "t1", "title": "t", "pinned": false,
            "createdAt": "2026-11-24T00:00:00+08:00",
            "updatedAt": "2026-11-24T00:00:00+08:00",
            "doc": doc,
        }))
        .expect("memo json")
    }

    fn manifest(entries: serde_json::Value) -> String {
        serde_json::json!({ "version": 1, "attachments": entries }).to_string()
    }

    fn file(fid: &str) -> Option<CoverSource> {
        Some(CoverSource::File(fid.to_string()))
    }

    #[test]
    fn image_block_only_is_cover() {
        // 用户复现形：图只在 image 块（attrs 形）
        let m = memo(serde_json::json!([
            { "id": "p", "type": "paragraph", "children": [{ "text": "正文" }] },
            { "id": "i", "type": "image", "attrs": { "fileId": "f-red" } },
        ]));
        assert_eq!(cover_source(&m, ""), file("f-red"));
        // 顶层 fileId 旧形主线不再认（去兼容第四步收紧）：未经
        // 迁移通道归一的顶层形不作封面。
        let m2 = memo(serde_json::json!([
            { "id": "i", "type": "image", "fileId": "f-top" },
        ]));
        assert_eq!(cover_source(&m2, ""), None);
    }

    #[test]
    fn image_block_url_forms() {
        let m = memo(serde_json::json!([
            { "id": "i", "type": "image", "url": "https://example.com/a.png" },
        ]));
        assert_eq!(
            cover_source(&m, ""),
            Some(CoverSource::Url("https://example.com/a.png".to_string()))
        );
        // 被白名单拦的 url 不作封面、继续后找
        let m2 = memo(serde_json::json!([
            { "id": "i", "type": "image", "url": "javascript:alert(1)" },
            { "id": "g", "type": "gallery", "attrs": { "items": [{ "fileId": "f-b" }] } },
        ]));
        assert_eq!(cover_source(&m2, ""), file("f-b"));
    }

    #[test]
    fn gallery_first_item_and_forms() {
        let m = memo(serde_json::json!([
            { "id": "g", "type": "gallery",
              "attrs": { "items": [{ "fileId": "f-b" }, { "fileId": "f-g" }] } },
            { "id": "i", "type": "image", "attrs": { "fileId": "f-y" } },
        ]));
        assert_eq!(cover_source(&m, ""), file("f-b"));
        let m2 = memo(serde_json::json!([
            { "id": "g", "type": "gallery",
              "attrs": { "items": [{ "url": "https://example.com/u.png" }] } },
        ]));
        assert_eq!(
            cover_source(&m2, ""),
            Some(CoverSource::Url("https://example.com/u.png".to_string()))
        );
    }

    #[test]
    fn non_image_attachment_skipped() {
        let man = manifest(serde_json::json!({
            "f-pdf": { "name": "a.pdf", "type": "application/pdf" },
        }));
        let m = memo(serde_json::json!([
            { "id": "a", "type": "attachment", "attrs": { "fileId": "f-pdf" } },
            { "id": "i", "type": "image", "attrs": { "fileId": "f-img" } },
        ]));
        assert_eq!(cover_source(&m, &man), file("f-img"));
        assert!(has_image(&m, &man));
    }

    #[test]
    fn attachment_image_forms() {
        // image:true 内联图
        let m = memo(serde_json::json!([
            { "id": "a", "type": "attachment", "image": true, "attrs": { "fileId": "f-a" } },
        ]));
        assert_eq!(cover_source(&m, ""), file("f-a"));
        // 文件行图片（image 标志缺失、manifest 类型为图）
        let man = manifest(serde_json::json!({
            "f-p": { "name": "photo.png", "type": "image/png" },
            "f-d": { "name": "doc.pdf", "type": "application/pdf" },
        }));
        let m2 = memo(serde_json::json!([
            { "id": "a", "type": "attachment", "attrs": { "fileId": "f-p" } },
        ]));
        assert_eq!(cover_source(&m2, &man), file("f-p"));
        assert!(has_image(&m2, &man));
        // 文件行非图：无封面、非图文卡
        let m3 = memo(serde_json::json!([
            { "id": "a", "type": "attachment", "attrs": { "fileId": "f-d" } },
        ]));
        assert_eq!(cover_source(&m3, &man), None);
        assert!(!has_image(&m3, &man));
        // 类型未登记、靠文件名扩展名兜底（节点 name）
        let m4 = memo(serde_json::json!([
            { "id": "a", "type": "attachment", "name": "shot.jpg",
              "attrs": { "fileId": "f-x" } },
        ]));
        assert_eq!(cover_source(&m4, ""), file("f-x"));
    }

    #[test]
    fn card_blocks_and_externals() {
        let m = memo(serde_json::json!([
            { "id": "c", "type": "imgTextCard", "attrs": { "fileId": "f-c" } },
        ]));
        assert_eq!(cover_source(&m, ""), file("f-c"));
        let m = memo(serde_json::json!([
            { "id": "r", "type": "imageTextRow", "attrs": { "fileId": "f-r" } },
        ]));
        assert_eq!(cover_source(&m, ""), file("f-r"));
        // 外部封面（musicCard / link-card 的 meta.cover）不纳入
        let m = memo(serde_json::json!([
            { "id": "mu", "type": "musicCard", "url": "https://music.example/x",
              "meta": { "title": "歌", "cover": "https://example.com/c.jpg" } },
            { "id": "lk", "type": "link-card", "url": "https://example.com",
              "meta": { "title": "站", "cover": "https://example.com/l.jpg" } },
        ]));
        assert_eq!(cover_source(&m, ""), None);
        assert!(!has_image(&m, ""));
    }

    #[test]
    fn order_shift_and_placeholder() {
        // 删首图后的 doc（派生顺位）与换序后的 doc（跟随新首图）
        let before = memo(serde_json::json!([
            { "id": "i1", "type": "image", "attrs": { "fileId": "f-1" } },
            { "id": "i2", "type": "image", "attrs": { "fileId": "f-2" } },
        ]));
        assert_eq!(cover_source(&before, ""), file("f-1"));
        let after_delete = memo(serde_json::json!([
            { "id": "i2", "type": "image", "attrs": { "fileId": "f-2" } },
        ]));
        assert_eq!(cover_source(&after_delete, ""), file("f-2"));
        let after_swap = memo(serde_json::json!([
            { "id": "i2", "type": "image", "attrs": { "fileId": "f-2" } },
            { "id": "i1", "type": "image", "attrs": { "fileId": "f-1" } },
        ]));
        assert_eq!(cover_source(&after_swap, ""), file("f-2"));
        // 空占位 image 块（无 fid/url）不算图：样式门仍判图文
        // 卡（原版谓词），封面派生为 None（渲染空封面位）
        let ph = memo(serde_json::json!([
            { "id": "i", "type": "image", "attrs": { "fileId": "" } },
        ]));
        assert_eq!(cover_source(&ph, ""), None);
        assert!(has_image(&ph, ""));
        // 纯文本：无封面、非图文卡
        let txt = memo(serde_json::json!([
            { "id": "p", "type": "paragraph", "children": [{ "text": "只有文字" }] },
        ]));
        assert_eq!(cover_source(&txt, ""), None);
        assert!(!has_image(&txt, ""));
    }

    #[test]
    fn nested_children_depth_first() {
        // 容器块 children 内的图按深度优先命中（在后续兄弟块之前）
        let m = memo(serde_json::json!([
            { "id": "w", "type": "callout", "children": [
                { "id": "i", "type": "image", "attrs": { "fileId": "f-in" } },
            ] },
            { "id": "i2", "type": "image", "attrs": { "fileId": "f-out" } },
        ]));
        assert_eq!(cover_source(&m, ""), file("f-in"));
    }
}

/// 退出多选单点（取消钮/动作完成同出此点）：
/// 清勾选集与面板阶段，模式退场。
pub(crate) fn multi_exit(
    mut active: Signal<bool>,
    mut sel: Signal<std::collections::HashSet<String>>,
    mut stage: Signal<u8>,
) {
    if *active.read() {
        diag::trace("APP", "multi exit");
    }
    active.set(false);
    sel.set(std::collections::HashSet::new());
    stage.set(0);
}

/// 多选导出完成 toast（列表面反馈，与编辑页导出
/// 成功 toast 同裁定）：Toast success 态（勾选
/// 图标、3s 收），顶替进行中条（线 BP）。
fn multi_export_toast(toast: crate::settings::Toast, msg: String) {
    toast.show("success", msg);
}

/// 多选导出管线（impl_list_multiselect；面板行点
/// 击同步段进入——PDF 打印窗的 window.open 必须
/// 在本同步段内建 eval，同 editor export_pdf 口
/// 径）：目标集 = 库序实存勾选篇；逐篇原料与编辑
/// 页导出同派生（副行 time_ago + 字数、per-note
/// 头像、effective_bg、附件表 collect_export_
/// files），生成走 editor::export 同出口（doc_to_
/// html / memo_to_markdown / doc_section_html /
/// merged_doc_to_html），不另写生成路径。列表路
/// 径无实时 DOM 快照：assets 恒走回退支（fallback
/// CSS + 手工页眉），与编辑页快照缺失时同口径。
#[allow(clippy::too_many_arguments)]
pub(crate) fn multi_export_go(
    data: Signal<moment_core::BackupFile>,
    manifest: Signal<String>,
    active: Signal<bool>,
    sel: Signal<std::collections::HashSet<String>>,
    stage: Signal<u8>,
    toast: crate::settings::Toast,
    format: String,
    package: &'static str,
    image_opts: moment_core::ExportImageOptions,
) {
    // PDF 恒原图保真（线 AS）：打印链不经重压缩。
    let image_opts = if format == "pdf" {
        moment_core::ExportImageOptions::default()
    } else {
        image_opts
    };
    use crate::editor::export as ex;
    let backup = data.read().clone();
    let sel_now = sel.read().clone();
    let memos: Vec<Memo> = backup
        .memos
        .iter()
        .filter(|m| sel_now.contains(&m.id.to_string()) && m.deleted_at.is_none())
        .cloned()
        .collect();
    if memos.is_empty() {
        return;
    }
    multi_exit(active, sel, stage);
    diag::log(
        "APP",
        &format!("multi export start format={format} package={package} n={}", memos.len()),
    );
    // 可视化进度（线 BP）：进行中条先行呈现（逐
    // 篇附件解析为异步长段），完成态 success 顶
    // 替、失败路径 dismiss 后走 failtoast。
    toast.show_progress(i18n::t("export.exporting"));
    let manifest_raw = manifest.read().clone();
    let avatars = backup.avatars.clone();
    let mut open_eval = if format == "pdf" {
        Some(document::eval(
            "const w = window.open('', '_blank'); window.__mnPrintWin = w || null; window.__mnPrintOpenOk = w ? 1 : 0; dioxus.send(w ? 1 : 0);",
        ))
    } else {
        None
    };
    spawn(async move {
        // 进行中条先落帧再进生成（线 BP）。
        crate::settings::yield_frame().await;
        struct Item {
            title: String,
            eff: String,
            html: String,
            md: String,
            section: String,
            bundle: moment_core::MdAssetBundle,
            files: std::collections::HashMap<String, ex::ExportFile>,
        }
        let mut items: Vec<Item> = Vec::new();
        for memo in &memos {
            let title = memo.title.clone().unwrap_or_default();
            let eff = if title.trim().is_empty() {
                i18n::t("list.untitled")
            } else {
                title.trim().to_string()
            };
            let subtitle = format!(
                "{} · {}",
                time_ago(&memo.updated_at),
                i18n::tf(
                    "editor.words",
                    &[("n", &ex::export_char_count(&memo.doc).to_string())],
                )
            );
            let avatar = avatars
                .as_ref()
                .and_then(|a| a.get(&memo.id.to_string()))
                .and_then(|v| v.as_str())
                .map(|s| s.to_string());
            let page_bg = crate::editor::effective_bg(&memo.bg_color);
            let files = ex::collect_export_files(&memo.doc, &manifest_raw).await;
            let assets = ex::ExportAssets {
                css: String::new(),
                snapshot_html: None,
                chrome_html: None,
                header_height: 0.0,
                dark: crate::scheme_is_dark(),
                vars: Vec::new(),
                root_font_size: String::new(),
                layout: "single".to_string(),
            };
            let html = ex::doc_to_html(
                &title,
                &memo.doc,
                &subtitle,
                avatar.as_deref(),
                &page_bg,
                &assets,
                &files,
                &ex::manifest_att_names(&manifest_raw),
                memo.layout.as_ref(),
                image_opts,
            );
            let md = ex::memo_to_markdown(&title, &memo.doc, &files, &manifest_raw, image_opts);
            let bundle = ex::memo_to_markdown_asset_bundle(&title, &memo.doc, &files, &manifest_raw, "assets/", image_opts);
            let section = ex::doc_section_html(
                &title,
                &memo.doc,
                &subtitle,
                avatar.as_deref(),
                &page_bg,
                crate::scheme_is_dark(),
                &files,
                &ex::manifest_att_names(&manifest_raw),
                image_opts,
            );
            items.push(Item { title, eff, html, md, section, bundle, files });
        }
        let first_eff = items.first().map(|i| i.eff.clone()).unwrap_or_default();
        let titles: Vec<String> = items.iter().map(|i| i.title.clone()).collect();
        match (package, format.as_str()) {
            ("single", "md") => {
                let name = moment_core::export_filename(&first_eff, "md", &i18n::t("export.filename_fallback"));
                ex::download_text(&name, &items[0].md, "text/markdown;charset=utf-8");
                multi_export_toast(toast, i18n::t("export.done"));
                diag::log("APP", &format!("multi export ok format=md package=single entries={name}"));
            }
            ("single", "html") => {
                let name = moment_core::export_filename(&first_eff, "html", &i18n::t("export.filename_fallback"));
                ex::download_text(&name, &items[0].html, "text/html;charset=utf-8");
                multi_export_toast(toast, i18n::t("export.done_html"));
                diag::log("APP", &format!("multi export ok format=html package=single entries={name}"));
            }
            ("zip", "md") | ("zip", "html") => {
                let ext = format.as_str();
                let names = moment_core::dedupe_filenames(
                    items.iter().map(|i| moment_core::export_filename(&i.eff, ext, &i18n::t("export.filename_fallback"))).collect(),
                );
                let entries: Vec<(String, Vec<u8>)> = items
                    .iter()
                    .zip(names.iter())
                    .map(|(i, n)| {
                        (
                            n.clone(),
                            (if ext == "md" { &i.md } else { &i.html })
                                .as_bytes()
                                .to_vec(),
                        )
                    })
                    .collect();
                match moment_core::zip_store::build_zip(&entries) {
                    Ok(bytes) => {
                        ex::download_bytes(
                            &moment_core::export_filename(&first_eff, "zip", &i18n::t("export.filename_fallback")),
                            &bytes,
                            "application/zip",
                        );
                        multi_export_toast(
                            toast,
                            i18n::t(if ext == "md" {
                                "export.done"
                            } else {
                                "export.done_html"
                            }),
                        );
                        diag::log(
                            "APP",
                            &format!(
                                "multi export ok format={ext} package=zip entries={}",
                                names.join(",")
                            ),
                        );
                    }
                    Err(e) => {
                        toast.dismiss();
                        crate::failtoast::notice_warn(&i18n::t("export.failed"), None);
                        diag::log("APP", &format!("multi export zip failed: {e} src=home-multi"));
                    }
                }
            }
            ("merge", "md") => {
                let docs: Vec<String> =
                    items.iter().map(|i| i.md.clone()).collect();
                let merged = moment_core::merged_markdown(&docs);
                ex::download_text(
                    &moment_core::export_filename(&first_eff, "md", &i18n::t("export.filename_fallback")),
                    &merged,
                    "text/markdown;charset=utf-8",
                );
                multi_export_toast(toast, i18n::t("export.done"));
                diag::log(
                    "APP",
                    &format!("multi export ok format=md package=merge entries={}", titles.join(",")),
                );
            }
            // 线 AM 资产包三打包形：单篇根 MD+assets；
            // ZIP 每篇一文件夹；合并根 MD + assets/note-<n>/ 分篇前缀。
            ("single", "md-bundle") => {
                let md_name = moment_core::export_filename(&first_eff, "md", &i18n::t("export.filename_fallback"));
                match ex::md_bundle_zip(&md_name, &items[0].bundle) {
                    Some(bytes) => {
                        ex::download_bytes(
                            &moment_core::export_filename(&first_eff, "zip", &i18n::t("export.filename_fallback")),
                            &bytes,
                            "application/zip",
                        );
                        multi_export_toast(toast, i18n::t("export.done"));
                        diag::log("APP", &format!("multi export ok format=md-bundle package=single assets={} entries={md_name} src=md-bundle", items[0].bundle.assets.len()));
                    }
                    None => {
                        toast.dismiss();
                        crate::failtoast::notice_warn(&i18n::t("export.bundle_failed"), None);
                        diag::log("APP", "multi export md bundle failed reason=zip src=md-bundle");
                    }
                }
            }
            ("zip", "md-bundle") => {
                let names = moment_core::dedupe_filenames(
                    items.iter().map(|i| moment_core::export_filename(&i.eff, "md", &i18n::t("export.filename_fallback"))).collect(),
                );
                let mut entries: Vec<(String, Vec<u8>)> = Vec::new();
                let mut entry_names: Vec<String> = Vec::new();
                for (i, n) in items.iter().zip(names.iter()) {
                    let stem = n.strip_suffix(".md").unwrap_or(n);
                    entries.push((format!("{stem}/{n}"), i.bundle.markdown.clone().into_bytes()));
                    entry_names.push(format!("{stem}/{n}"));
                    for asset in &i.bundle.assets {
                        entries.push((format!("{stem}/{}", asset.path), asset.bytes.clone()));
                    }
                }
                match moment_core::zip_store::build_zip(&entries) {
                    Ok(bytes) => {
                        ex::download_bytes(
                            &moment_core::export_filename(&first_eff, "zip", &i18n::t("export.filename_fallback")),
                            &bytes,
                            "application/zip",
                        );
                        multi_export_toast(toast, i18n::t("export.done"));
                        diag::log("APP", &format!("multi export ok format=md-bundle package=zip entries={} src=md-bundle", entry_names.join(",")));
                    }
                    Err(e) => {
                        toast.dismiss();
                        crate::failtoast::notice_warn(&i18n::t("export.bundle_failed"), None);
                        diag::log("APP", &format!("multi export md bundle zip failed: {e} src=md-bundle"));
                    }
                }
            }
            ("merge", "md-bundle") => {
                let mut docs: Vec<String> = Vec::new();
                let mut entries: Vec<(String, Vec<u8>)> = Vec::new();
                for (idx, (memo, item)) in memos.iter().zip(items.iter()).enumerate() {
                    let prefix = format!("assets/note-{}/", idx + 1);
                    let bundle = ex::memo_to_markdown_asset_bundle(&item.title, &memo.doc, &item.files, &manifest_raw, &prefix, image_opts);
                    docs.push(bundle.markdown.clone());
                    for asset in &bundle.assets {
                        entries.push((asset.path.clone(), asset.bytes.clone()));
                    }
                }
                let merged = moment_core::merged_markdown(&docs);
                let md_name = moment_core::export_filename(&first_eff, "md", &i18n::t("export.filename_fallback"));
                entries.insert(0, (md_name, merged.into_bytes()));
                match moment_core::zip_store::build_zip(&entries) {
                    Ok(bytes) => {
                        ex::download_bytes(
                            &moment_core::export_filename(&first_eff, "zip", &i18n::t("export.filename_fallback")),
                            &bytes,
                            "application/zip",
                        );
                        multi_export_toast(toast, i18n::t("export.done"));
                        diag::log("APP", &format!("multi export ok format=md-bundle package=merge entries={} src=md-bundle", titles.join(",")));
                    }
                    Err(e) => {
                        toast.dismiss();
                        crate::failtoast::notice_warn(&i18n::t("export.bundle_failed"), None);
                        diag::log("APP", &format!("multi export md bundle zip failed: {e} src=md-bundle"));
                    }
                }
            }
            ("merge", "html") => {
                let assets = ex::ExportAssets {
                    css: String::new(),
                    snapshot_html: None,
                    chrome_html: None,
                    header_height: 0.0,
                    dark: crate::scheme_is_dark(),
                    vars: Vec::new(),
                    root_font_size: String::new(),
                    layout: "single".to_string(),
                };
                let merged = ex::merged_doc_to_html(
                    &first_eff,
                    &items.iter().map(|i| i.section.clone()).collect::<Vec<_>>(),
                    &crate::editor::effective_bg(&memos[0].bg_color),
                    &assets,
                );
                ex::download_text(
                    &moment_core::export_filename(&first_eff, "html", &i18n::t("export.filename_fallback")),
                    &merged,
                    "text/html;charset=utf-8",
                );
                multi_export_toast(toast, i18n::t("export.done_html"));
                diag::log(
                    "APP",
                    &format!("multi export ok format=html package=merge entries={}", titles.join(",")),
                );
            }
            ("single", "pdf") | ("merge", "pdf") => {
                let html = if package == "single" {
                    items[0].html.clone()
                } else {
                    let assets = ex::ExportAssets {
                        css: String::new(),
                        snapshot_html: None,
                        chrome_html: None,
                        header_height: 0.0,
                        dark: crate::scheme_is_dark(),
                        vars: Vec::new(),
                        root_font_size: String::new(),
                        layout: "single".to_string(),
                    };
                    ex::merged_doc_to_html(
                        &first_eff,
                        &items.iter().map(|i| i.section.clone()).collect::<Vec<_>>(),
                        &crate::editor::effective_bg(&memos[0].bg_color),
                        &assets,
                    )
                };
                let mut opened = -1i64;
                if let Some(ev) = open_eval.as_mut() {
                    opened = ev.recv::<i64>().await.unwrap_or(-1);
                }
                if opened < 0 {
                    let mut flag_eval =
                        document::eval("dioxus.send(window.__mnPrintOpenOk ? 1 : 0);");
                    opened = flag_eval.recv::<i64>().await.unwrap_or(0);
                }
                if opened == 0 {
                    toast.dismiss();
                    crate::failtoast::notice_warn(&i18n::t("export.pdf_blocked"), None);
                    diag::log("APP", "multi export pdf blocked by popup blocker src=home-multi");
                    return;
                }
                let js = ex::print_onepage_js(&serde_json::to_string(&html).unwrap_or_default());
                let mut eval = document::eval(&js);
                let wrote = eval.recv::<i64>().await.unwrap_or(0);
                if wrote == 0 {
                    toast.dismiss();
                    crate::failtoast::notice_warn(&i18n::t("export.pdf_failed"), None);
                    diag::log("APP", "multi export pdf window gone before write src=home-multi");
                    return;
                }
                // 打印窗已写入 = 完成反馈本体，进行中条收起。
                toast.dismiss();
                diag::log(
                    "APP",
                    &format!("multi export ok format=pdf package={package} entries={}", titles.join(",")),
                );
            }
            _ => {
                toast.dismiss();
                crate::failtoast::notice_warn(&i18n::t("export.failed"), None);
                diag::log("APP", &format!("multi export unknown combo format={format} package={package}"));
            }
        }
    });
}

#[cfg(test)]
mod note_lock_face_tests {
    use super::{card_face, search_hit};

    /// 锁定篇夹具：标题明示、正文含机密串 + 标签 +
    /// URL 图（封面派生面），三面皆须遮蔽。
    fn locked_memo() -> moment_core::Memo {
        serde_json::from_value(serde_json::json!({
            "id": "lock1", "title": "公开标题", "locked": true,
            "createdAt": "2026-11-24T00:00:00+08:00",
            "updatedAt": "2026-11-24T00:00:00+08:00",
            "doc": [
                { "id": "p", "type": "paragraph",
                  "children": [{ "text": "机密正文串 #机密标签" }] },
                { "id": "i", "type": "image",
                  "url": "https://example.com/secret-cover.png" }
            ],
        }))
        .expect("memo json")
    }

    /// 遮蔽零泄漏：锁定未解锁卡面只保标题与卡型，
    /// preview/tags/cover 不含正文、标签、图 URL 任一；
    /// 负对照：会话解锁后三面恢复派生（同一函数、
    /// 同一夹具，证明遮蔽非派生失效）。
    #[test]
    fn masked_face_leaks_nothing_unlocked_face_derives() {
        let memo = locked_memo();
        let masked = card_face(&memo, "{}", false);
        assert!(masked.masked);
        assert!(masked.is_image_card, "卡型保留：同格同布局只换遮蔽态");
        assert_eq!(masked.title, "公开标题");
        assert!(!masked.preview.contains("机密"), "preview 泄漏: {}", masked.preview);
        assert!(masked.tags.is_empty(), "tags 泄漏: {:?}", masked.tags);
        assert!(masked.cover.is_none(), "cover 泄漏: {:?}", masked.cover);

        let open = card_face(&memo, "{}", true);
        assert!(!open.masked);
        assert!(open.preview.contains("机密正文串"), "负对照 preview 应派生");
        assert_eq!(open.tags, vec!["#机密标签".to_string()]);
        assert!(open.cover.is_some(), "负对照 cover 应派生");
    }

    /// 文本卡遮蔽同口径（无图篇）：卡型仍文本、preview
    /// 占位不含正文；未锁定篇负对照照常派生。
    #[test]
    fn masked_text_card_and_unlocked_negative_control() {
        let mut memo = locked_memo();
        memo.doc.retain(|n| n.node_type.as_deref() == Some("paragraph"));
        let masked = card_face(&memo, "{}", false);
        assert!(masked.masked && !masked.is_image_card);
        assert!(!masked.preview.contains("机密"));
        memo.locked = None;
        let open = card_face(&memo, "{}", false);
        assert!(!open.masked);
        assert!(open.preview.contains("机密正文串"));
    }

    /// 搜索遮蔽：锁定未解锁只认标题——正文/标签词
    /// 不命中（负对照：解锁后命中、标题恒命中）。
    #[test]
    fn masked_search_title_only() {
        let memo = locked_memo();
        assert!(search_hit(&memo, "公开", false), "标题恒可搜");
        assert!(!search_hit(&memo, "机密正文串", false), "正文不得命中");
        assert!(!search_hit(&memo, "机密标签", false), "标签不得命中");
        assert!(search_hit(&memo, "机密正文串", true), "解锁后正文命中恢复");
        assert!(search_hit(&memo, "机密标签", true), "解锁后标签命中恢复");
        // 缓存两形不串：解锁形已入缓存后重锁，正文
        // 仍不得命中；再解锁仍命中（遮蔽形未顶掉）。
        assert!(!search_hit(&memo, "机密正文串", false), "重锁后解锁缓存不得串回");
        assert!(search_hit(&memo, "机密正文串", true), "再解锁正文仍命中");
    }
}

#[cfg(test)]
mod search_cache_tests {
    use super::{SearchCache, SEARCH_CACHE_CAP};

    fn key(id: &str, ver: u64) -> String {
        format!("{id}|{ver}|title-{id}")
    }

    fn hay(text: &str) -> moment_core::SearchHaystack {
        moment_core::SearchHaystack {
            spaced: text.to_string(),
            plain: String::new(),
        }
    }

    // P-W1 回归：超限只逐条淘汰最久未用、绝不整表清空——填满
    // 后再插入一条，最旧一条出局、其余全部在位（旧实现此处
    // 全清，命中集归零）。
    #[test]
    fn overflow_evicts_only_oldest() {
        let mut c = SearchCache::new();
        for i in 0..SEARCH_CACHE_CAP {
            c.insert(key(&format!("m{i}"), 1), hay(&format!("text-{i}")));
        }
        assert_eq!(c.len(), SEARCH_CACHE_CAP);
        c.insert(key("new", 1), hay("text-new"));
        assert_eq!(c.len(), SEARCH_CACHE_CAP);
        assert!(!c.contains(&key("m0", 1)), "最久未用应被逐出");
        assert!(c.contains(&key("m1", 1)), "次旧条目必须保留（旧实现全清即红）");
        assert!(c.contains(&key(&format!("m{}", SEARCH_CACHE_CAP - 1), 1)));
        assert!(c.contains(&key("new", 1)));
    }

    // 命中刷新近用序：触碰最旧条目后，它不再是淘汰首选。
    #[test]
    fn hit_refreshes_recency() {
        let mut c = SearchCache::new();
        for i in 0..SEARCH_CACHE_CAP {
            c.insert(key(&format!("m{i}"), 1), hay(&format!("text-{i}")));
        }
        assert_eq!(c.get(&key("m0", 1)).map(|h| h.spaced), Some("text-0".to_string()));
        c.insert(key("new", 1), hay("text-new"));
        assert!(c.contains(&key("m0", 1)), "刚命中的热键必须保留");
        assert!(!c.contains(&key("m1", 1)), "淘汰应落在未触碰的最旧条目");
    }

    // 编辑换版形态：同 id 旧键（旧 updatedAt）不再命中后自然
    // 沉降，新键在位；同键重插只更新值、不增条数。
    #[test]
    fn stale_version_sinks_and_reinsert_updates() {
        let mut c = SearchCache::new();
        c.insert(key("a", 1), hay("old"));
        c.insert(key("a", 1), hay("old2"));
        assert_eq!(c.len(), 1);
        assert_eq!(c.get(&key("a", 1)).map(|h| h.spaced), Some("old2".to_string()));
        // 灌入近满后继续编辑 a 至新版：旧版键先被逐出，新版保留。
        for i in 0..SEARCH_CACHE_CAP {
            c.insert(key(&format!("x{i}"), 1), hay("t"));
        }
        c.insert(key("a", 2), hay("new"));
        assert!(c.contains(&key("a", 2)));
        assert!(!c.contains(&key("a", 1)), "旧版键应已被逐出");
        assert_eq!(c.len(), SEARCH_CACHE_CAP);
    }
}

#[cfg(test)]
mod hashtag_search_tests {
    use super::{scan_tags, search_haystack_cached, tag_label};

    fn memo(id: &str, body: &str) -> moment_core::Memo {
        serde_json::from_value(serde_json::json!({
            "id": id, "title": "t", "pinned": false,
            "createdAt": "2026-11-24T00:00:00+08:00",
            "updatedAt": "2026-11-24T00:00:00+08:00",
            "doc": [
                { "id": "p", "type": "paragraph",
                  "children": [{ "text": body }] }
            ],
        }))
        .expect("memo json")
    }

    /// 与 matches_search 同谓词（其本体 = diag 留痕
    /// 一行 + 本谓词，判定单源在 core::search）：宿
    /// 主测试不直调 matches_search——diag 的日期面
    /// 走 js_sys、非 wasm 目标必 panic（该 crate 宿
    /// 主测试的既有约束，纯函数面才可测）。
    fn hit(m: &moment_core::Memo, q: &str) -> bool {
        search_haystack_cached(m, false).matches(q)
    }

    /// 标签值搜索映射（Web 面，2026-12-04 hashtag
    /// 恢复线实测坐实并锁）：Web 搜索是 core 双形态
    /// haystack 子串口径——正文 text 含 #标签 原文，带 #
    /// 与不带 # 两形态都命中带标签篇；纯提及篇（有
    /// 值无 #）不被带 # 查询误命中（负对照），与存
    /// 储层 FTS 口径（storage hashtag_search_tests）
    /// 双端同义。
    #[test]
    fn hashtag_value_search_mapping_web() {
        let tagged = memo("w-tag", "周末去爬山 #标签 好天气");
        assert!(hit(&tagged, "#标签"));
        assert!(hit(&tagged, "标签"));
        assert!(!hit(&tagged, "#旅行"));
        let plain = memo("w-plain", "标签在句中无井号");
        assert!(!hit(&plain, "#标签"));
        assert!(hit(&plain, "标签"));
        let latin = memo("w-latin", "trip notes #travel2024 end");
        assert!(hit(&latin, "#travel2024"));
        assert!(hit(&latin, "travel2024"));
        assert!(!hit(&latin, "#标签"));
    }

    /// 卡面胶囊去 #（impl_card_tag_no_hash_20261204）：
    /// 扫描值本体带 # 不变、呈现函数 tag_label 剥 #
    /// ——胶囊文本与截断对象都是剥后文本（每枚多显
    /// 一字）；负对照：正文里孤立的 #（后无标签字
    /// 符）不产生标签、不上卡面；搜索映射与上测同
    /// 篇复证不受呈现改动影响。
    #[test]
    fn card_tag_label_no_hash() {
        // 值本体：scan_tags 产出仍带 #（编辑/搜索面
        // 的依据不动）。
        let mut tags: Vec<String> = Vec::new();
        scan_tags("周末 #标签一 与 #travel2024 同行", &mut tags);
        assert_eq!(tags, vec!["#标签一".to_string(), "#travel2024".to_string()]);
        // 呈现：剥 # 后的文本即胶囊文本与截断对象。
        let labels: Vec<&str> = tags.iter().map(|t| tag_label(t)).collect();
        assert_eq!(labels, vec!["标签一", "travel2024"]);
        assert!(labels.iter().all(|l| !l.starts_with('#')));
        // 无前缀值直通（防御口径，不造第二格式）。
        assert_eq!(tag_label("标签"), "标签");
        assert_eq!(tag_label("#"), "");
        // 负对照：孤立 #（后接空格/行尾）不产生标签。
        let mut none: Vec<String> = Vec::new();
        scan_tags("价格 # 5 元 #", &mut none);
        assert!(none.is_empty());
        // 搜索映射同篇复证：呈现改动不扰值映射。
        let tagged = memo("w-tag2", "周末去爬山 #标签 好天气");
        assert!(hit(&tagged, "#标签"));
        assert!(hit(&tagged, "标签"));
    }
}

#[cfg(test)]
mod tag_derive_segmented_tests {
    use super::summarize_uncached;

    /// 以原始 children 形态造篇（分段形夹具须逐 run
    /// 给 children，不能走单 text 简写）。
    fn memo_doc(id: &str, doc: serde_json::Value) -> moment_core::Memo {
        serde_json::from_value(serde_json::json!({
            "id": id, "title": "t", "pinned": false,
            "createdAt": "2026-11-24T00:00:00+08:00",
            "updatedAt": "2026-11-24T00:00:00+08:00",
            "doc": doc,
        }))
        .expect("memo json")
    }

    fn para(id: &str, children: serde_json::Value) -> serde_json::Value {
        serde_json::json!({ "id": id, "type": "paragraph", "children": children })
    }

    fn tags_of(m: &moment_core::Memo) -> Vec<String> {
        summarize_uncached(m, 80).tags
    }

    /// 分段形三变体（原生 hashtag 全链线宿主实测同
    /// 表，fix_hashtag_fullchain_20261204 §二）：斜杠
    /// 插入令 # 独立成 run、落盘不合并——首子取材对
    /// 此形漏检或呈截断错值，全段拼接取材须全命中。
    #[test]
    fn tag_derive_segmented_variants() {
        // 变体 1：# 独立 run。
        let m = memo_doc("seg-hash-run", serde_json::json!([
            para("p1", serde_json::json!([{ "text": "#" }, { "text": "旅行" }]))
        ]));
        assert_eq!(tags_of(&m), vec!["#旅行".to_string()]);
        // 变体 2：标签中途被 run 边界截断——不得呈错值。
        let m = memo_doc("seg-mid-split", serde_json::json!([
            para("p1", serde_json::json!([{ "text": "#旅" }, { "text": "行" }]))
        ]));
        assert_eq!(tags_of(&m), vec!["#旅行".to_string()]);
        // 变体 3：首 run 空串、标签在后续 run。
        let m = memo_doc("seg-empty-first", serde_json::json!([
            para("p1", serde_json::json!([{ "text": "" }, { "text": "#旅行" }]))
        ]));
        assert_eq!(tags_of(&m), vec!["#旅行".to_string()]);
    }

    /// 单 run 对照：既有命中形态不回归；预览取材
    /// 全段（2026-12-10 改判：旧首子口径分段形预览
    /// 只剩首 run「#」，现全段拼接后标签令牌剥除、
    /// 回退首标签）。
    #[test]
    fn tag_derive_single_run_control() {
        let m = memo_doc("ctl-single", serde_json::json!([
            para("p1", serde_json::json!([{ "text": "周末去爬山 #旅行 好天气" }]))
        ]));
        let s = summarize_uncached(&m, 80);
        assert_eq!(s.tags, vec!["#旅行".to_string()]);
        // 基点实值钉死（标签令牌剥除后两侧空格并存，
        // 无二次折叠——行为等价的判据面）。
        assert_eq!(s.preview, "周末去爬山  好天气");
        let m = memo_doc("ctl-seg-preview", serde_json::json!([
            para("p1", serde_json::json!([{ "text": "#" }, { "text": "旅行" }]))
        ]));
        let s = summarize_uncached(&m, 80);
        assert_eq!(s.tags, vec!["#旅行".to_string()]);
        assert_eq!(s.preview, "旅行");
    }

    /// 列表预览原子混排不截断（2026-12-10 修复锁）：
    /// [文本, quote 原子, 文本] 与段首 callout 原子
    /// 全段入预览；原子内标签可检。负对照：非段落
    /// 块（todo）文本不入预览面（既有口径不变）。
    #[test]
    fn summary_preview_atom_mixed_not_truncated() {
        let m = memo_doc("atom-mid", serde_json::json!([
            para("p1", serde_json::json!([
                { "text": "前文甲 " },
                { "type": "quote", "children": [{ "text": "引用乙" }] },
                { "text": " 后文丙 #尾签" }
            ]))
        ]));
        let s = summarize_uncached(&m, 80);
        assert_eq!(s.preview, "前文甲 引用乙 后文丙");
        assert_eq!(s.tags, vec!["#尾签".to_string()]);
        let m = memo_doc("atom-head", serde_json::json!([
            para("p1", serde_json::json!([
                { "type": "callout", "calloutType": "warning",
                  "children": [{ "text": "标注甲 #原子签" }] },
                { "text": " 后文乙" }
            ]))
        ]));
        let s = summarize_uncached(&m, 80);
        assert_eq!(s.preview, "标注甲  后文乙");
        assert_eq!(s.tags, vec!["#原子签".to_string()]);
        let m = memo_doc("atom-neg-todo", serde_json::json!([
            { "id": "t1", "type": "todo",
              "attrs": { "checked": false },
              "children": [{ "text": "待办文本" }] },
            para("p1", serde_json::json!([{ "text": "段落正文" }]))
        ]));
        assert_eq!(summarize_uncached(&m, 80).preview, "段落正文");
    }

    /// 列表预览 MD 源段不露语法（2026-12-10 修复
    /// 锁）：多段拼接行锚保留（标题/引用/callout/
    /// 表格/分隔线段），种子混搭篇同形。负对照：散
    /// 文管道与行中分隔符保留字面。
    #[test]
    fn summary_preview_md_source_no_leak() {
        let m = memo_doc("md-mix", serde_json::json!([
            para("p1", serde_json::json!([{ "text": "把想去的地方写在同一页。#旅行" }])),
            para("p2", serde_json::json!([{ "text": "## 出发前" }])),
            para("p3", serde_json::json!([{ "text": "> 旅行不是赶路。" }])),
            para("p4", serde_json::json!([{ "text": "> [!TIP] 提前装好行李" }])),
            para("p5", serde_json::json!([{ "text": "| 项目 | 预算 |\n| --- | ---: |\n| 车票 | 320 |" }])),
            para("p6", serde_json::json!([{ "text": "---" }])),
            para("p7", serde_json::json!([{ "text": "回来补照片，==这一趟就完整了==。" }]))
        ]));
        let s = summarize_uncached(&m, 200);
        assert_eq!(
            s.preview,
            "把想去的地方写在同一页。 出发前 旅行不是赶路。 \
             提前装好行李 项目 预算 车票 320 回来补照片，这一趟就完整了。"
        );
        assert_eq!(s.tags, vec!["#旅行".to_string()]);
        let m = memo_doc("md-neg", serde_json::json!([
            para("p1", serde_json::json!([{ "text": "甲 | 乙 --- 丙" }]))
        ]));
        assert_eq!(summarize_uncached(&m, 80).preview, "甲 | 乙 --- 丙");
    }

    /// 跨 run 多标签 + 去重保序 + 上限 3（扫描本体
    /// 口径不动，只换取材基面）。
    #[test]
    fn tag_derive_multi_run_dedup_cap() {
        let m = memo_doc("multi", serde_json::json!([
            para("p1", serde_json::json!([{ "text": "去 #甲 和 #" }, { "text": "乙 同行" }])),
            para("p2", serde_json::json!([{ "text": "#甲 重现 #丙 #丁" }]))
        ]));
        assert_eq!(
            tags_of(&m),
            vec!["#甲".to_string(), "#乙".to_string(), "#丙".to_string()]
        );
    }

    /// 负对照：非段落块不入扫描面；孤立 # 不成标签；
    /// link 子节点不下钻（其内文本不在直接子节点
    /// text 上，与原生 paraPlainTexts 同口径）。
    #[test]
    fn tag_derive_negative_controls() {
        // 待办块含 #：不在段落扫描面。
        let m = memo_doc("neg-todo", serde_json::json!([
            { "id": "t1", "type": "todo",
              "attrs": { "checked": false },
              "children": [{ "text": "#待办标签" }] },
            para("p1", serde_json::json!([{ "text": "普通正文" }]))
        ]));
        assert!(tags_of(&m).is_empty());
        // 孤立 #（后接空格）不成标签。
        let m = memo_doc("neg-lone-hash", serde_json::json!([
            para("p1", serde_json::json!([{ "text": "价格 # 5 元" }]))
        ]));
        assert!(tags_of(&m).is_empty());
        // link 子节点内 # 不下钻；同段后续 run 的 # 命中。
        let m = memo_doc("neg-link", serde_json::json!([
            para("p1", serde_json::json!([
                { "text": "看 " },
                { "type": "link", "url": "https://example.com",
                  "children": [{ "text": "#链接内" }] },
                { "text": " 与 #段面" }
            ]))
        ]));
        assert_eq!(tags_of(&m), vec!["#段面".to_string()]);
    }
}

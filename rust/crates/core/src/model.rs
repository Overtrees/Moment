//! 文档模型：逐字段镜像现有块 JSON 格式（原版 Web 应用与 Flutter 版
//! 共用的那一份），不新造格式。§2.2 模型类型化（refactor_remove_
//! compat）收尾起，模型即格式的全部承载：备忘/节点/attrs 的已知
//! 字段全部类型化，未知键不再经 `extra` 透传往返（解析时忽略、
//! 序列化不产出）；旧形态（字段位置/类型/旧名）只在迁移通道
//! （core::migrate，模型解析前的 Value 级）归一。唯一保留的
//! 不建模透传是 BackupFile.avatars（头像功能数据通道，用户
//! 硬约束，见 backup.rs）。

use serde::{Deserialize, Serialize};
use serde_json::Value;

/// 笔记 id：只认字符串形（去兼容第四步单形化，
/// refactor_remove_compat §2.1）。数字形只在迁移通道
/// （core::migrate，作用于模型解析前的 serde_json::Value）
/// 归一为字符串；模型解析期遇到数字 id 直接失败，旧备份/
/// 旧存量必须先过通道，不再双形保真。
#[derive(Debug, Clone, Default, PartialEq, Eq, Hash, Serialize, Deserialize)]
pub struct Id(pub String);

impl Id {
    pub fn as_str(&self) -> &str {
        &self.0
    }
}

impl std::fmt::Display for Id {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "{}", self.0)
    }
}

/// 时间戳：只认 ISO-8601 字符串形（同 §2.1 单形化）。毫秒数
/// 只在迁移通道归一；`from_millis` 是全仓唯一的毫秒入口，
/// 供迁移通道与种子/新建路径把毫秒换算为 ISO（毫秒精度、
/// Z 后缀，与原版 `Date::toISOString()` 同形）。
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
pub struct Timestamp(pub String);

impl Timestamp {
    pub fn as_str(&self) -> &str {
        &self.0
    }

    /// 换算为毫秒 epoch；ISO 解析失败时返回 None（不猜）。
    pub fn to_millis(&self) -> Option<i64> {
        chrono::DateTime::parse_from_rfc3339(&self.0)
            .ok()
            .map(|dt| dt.timestamp_millis())
    }

    /// 毫秒 epoch → ISO 时间戳；超出 chrono 可表范围返回
    /// None（调用方保留原值/自行处置，不销毁）。
    pub fn from_millis(millis: i64) -> Option<Self> {
        use chrono::TimeZone;
        chrono::Utc
            .timestamp_millis_opt(millis)
            .single()
            .map(|dt| Timestamp(dt.to_rfc3339_opts(chrono::SecondsFormat::Millis, true)))
    }
}

impl std::fmt::Display for Timestamp {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "{}", self.0)
    }
}

/// 一条笔记。`doc` 是块数组；备忘级字段（layout/deletedAt/
/// bgColor/bgImage）已全部类型化（§2.2），未知键不再透传。
/// Default 仅供结构体更新语法补齐可选字段（id/时间戳的
/// 空默认不作真实值使用，构造点恒显式赋值）。
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
pub struct Memo {
    pub id: Id,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub title: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub pinned: Option<bool>,
    /// 笔记锁定标记（访问门，非加密；同 pinned
    /// 形可选布尔，缺失 = 未锁定、缺省不落键、
    /// 存量字节不变）：true 时各端列表保标题遮
    /// 正文与缩略图、搜索 haystack 只收标题
    /// （search 单源），打开与导出分享先经本机
    /// 验证，桥/插件默认不可读正文（回
    /// note_locked）；解锁只认设备验证的单篇
    /// 会话态、不落盘，core 只承载与搜索口径、
    /// 验证在平台层。标记本身随备忘整篇序列化
    /// 进同步与备份、跨端一致；验证凭据不入
    /// 备忘、不随同步/备份走。备份不加密。
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub locked: Option<bool>,
    #[serde(rename = "createdAt")]
    pub created_at: Timestamp,
    #[serde(rename = "updatedAt")]
    pub updated_at: Timestamp,
    #[serde(default)]
    pub doc: Vec<Node>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub layout: Option<MemoLayout>,
    /// 软删待删标记（回收页两态模型）：删除时刻（毫秒
    /// epoch）。在位 = 该篇在回收页，各消费面排除该篇；
    /// 持久保留、无到期，恢复摘标记、定删经回收页漏斗。
    #[serde(rename = "deletedAt", default, skip_serializing_if = "Option::is_none")]
    pub deleted_at: Option<i64>,
    /// 编辑页背景色（原版备忘级 bgColor 字段）。
    #[serde(rename = "bgColor", default, skip_serializing_if = "Option::is_none")]
    pub bg_color: Option<String>,
    /// 编辑页背景图引用（feat_bg_image_option 方案 A）：
    /// `{"fileId": …}` 形态——fileId 键使原始 JSON 普查
    /// （attachment_refs_in_memo_json 全树递归）零改动
    /// 覆盖：在用时引用保留、定删后同漏斗回收；裸串
    /// 形态普查不认、禁用。与 bgColor 并存：图在位时
    /// 图优先、移除图回落颜色/默认（优先级派生在呈现
    /// 单点，core 只承载、不判读）。
    #[serde(rename = "bgImage", default, skip_serializing_if = "Option::is_none")]
    pub bg_image: Option<BgImageRef>,
}

/// 背景图引用载体：只承载附件 id（与 GalleryEntry
/// 的 fileId 词汇同族；url 不入——背景图恒为本地
/// 附件，经选图落盘得 fileId）。
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
pub struct BgImageRef {
    #[serde(rename = "fileId", default, skip_serializing_if = "Option::is_none")]
    pub file_id: Option<String>,
}

/// 备忘双栏布局锚：`{version, mode, left, right}`——left/right
/// 为两栏的块 id 名单（数据骨架是一份有序文档 + 名单归一为
/// 前缀/后缀分界）。写入方（编辑器落锚）只产此形；旧形
/// （twoPane、名单含非字符串、未知键）只在迁移通道归一。
/// left/right 用 Option 承载：分界归一的旧口径要求两键都在
/// 才认锚，缺失与空名单须可区分（缺失不落键）。
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
pub struct MemoLayout {
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub version: Option<u32>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub mode: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub left: Option<Vec<String>>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub right: Option<Vec<String>>,
}

/// 节点 attrs（原版节点工厂的字段位）：heading 的 level、
/// todo 的 checked、媒体的 fileId、gallery 的 items、有序
/// 列表的 start、行内链接的 href、图片直链的 url、代码块
/// （块级与行内原子同形）的 lang。§2.2 类
/// 型化：主线只认本结构；未知键解析时忽略、不再往返，
/// 类型不合值只在迁移通道归一。空 attrs 不落键（与编辑器
/// 既有「attrs 删空整键移除」口径一致）。
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
pub struct Attrs {
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub level: Option<i64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub checked: Option<bool>,
    #[serde(rename = "fileId", default, skip_serializing_if = "Option::is_none")]
    pub file_id: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub items: Option<Vec<GalleryEntry>>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub start: Option<u64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub href: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub url: Option<String>,
    /// 装饰分割线的文字（decorative_divider 的 attrs.text，
    /// 原版形态；导出侧读取，本应用编辑器无此块的写路径）。
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub text: Option<String>,
    /// 代码语言（codeBlock 的 attrs.lang，块级与短代码原
    /// 子同位；围栏 info 首词归一形，归一单源
    /// inline_atom::normalize_code_lang）。存量无此键双读
    /// 不迁移、缺失恒无语言；旧端不识此键时经不透明占位/
    /// 原节点往返保真（iOS _atom 字典、Web Node 字段面），
    /// 不落键时序列化与存量逐字一致。
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub lang: Option<String>,
}

impl Attrs {
    pub fn is_empty(&self) -> bool {
        self.level.is_none()
            && self.checked.is_none()
            && self.file_id.is_none()
            && self.items.is_none()
            && self.start.is_none()
            && self.href.is_none()
            && self.url.is_none()
            && self.text.is_none()
            && self.lang.is_none()
    }
}

/// gallery 条目（归一形态）：`{fileId}` / `{url}` 对象
/// （读者口径 fileId 优先，与原版解析序一致）。裸字符串
/// 等旧形只在迁移通道归一。
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
pub struct GalleryEntry {
    #[serde(rename = "fileId", default, skip_serializing_if = "Option::is_none")]
    pub file_id: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub url: Option<String>,
}

/// 文档节点：行内文本与块共用一个形状，与线上 JSON 一致。
/// 有 `text` 而无 `type` 的是行内文本节点；有 `type` 的是块。
/// 块的专有字段已全部类型化（§2.2）：attrs 见 [`Attrs`]；
/// 卡片的 url/status/meta、附件的 name/image、callout 的
/// calloutType、行内标记（bold 等）与行内链接 url 都在本
/// 结构上，未知键不再透传。
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
pub struct Node {
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub text: Option<String>,
    #[serde(rename = "type", default, skip_serializing_if = "Option::is_none")]
    pub node_type: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub id: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub children: Option<Vec<Node>>,
    #[serde(default, skip_serializing_if = "Attrs::is_empty")]
    pub attrs: Attrs,
    #[serde(rename = "calloutType", default, skip_serializing_if = "Option::is_none")]
    pub callout_type: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub url: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub status: Option<String>,
    /// 卡片元数据（音乐/链接卡的 provider 载荷）：产品数据
    /// 本体，内容随来源服务变化、不逐键建模；字段本身的
    /// 在位与值由模型承载。
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub meta: Option<Value>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub name: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub title: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub caption: Option<String>,
    /// 附件块的图片标记（image:true 时按图片行渲染/派生封面）。
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub image: Option<bool>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub bold: Option<bool>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub italic: Option<bool>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub underline: Option<bool>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub strikethrough: Option<bool>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub code: Option<bool>,
    /// 行内高亮标记（I1 双端同批，2026-12-14）：与
    /// bold 等同族的类型化标记字段，JSON 键与 iOS
    /// runs 键同名 `highlight`（单源对账）。存量字面
    /// `==重点==` 双读不迁移：渲染/导出面字段与字面
    /// 任一为真即高亮，物化/斜杠新形态落字段。旧端
    /// （无字段 Web）解析丢键、文本不丢——双端同批
    /// 上线承接，见 I1 报告登记。
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub highlight: Option<bool>,
}

impl Node {
    pub fn is_text(&self) -> bool {
        self.node_type.is_none() && self.text.is_some()
    }

    pub fn is_block(&self) -> bool {
        self.node_type.is_some()
    }

    /// 块类型名（paragraph / heading / todo / image / link-card …）。
    pub fn block_type(&self) -> Option<&str> {
        self.node_type.as_deref()
    }

    /// 节点的纯文本（行内节点取自身，块递归拼接子节点）。
    pub fn plain_text(&self) -> String {
        let mut out = String::new();
        if let Some(t) = &self.text {
            out.push_str(t);
        }
        if let Some(children) = &self.children {
            for c in children {
                out.push_str(&c.plain_text());
            }
        }
        out
    }

    /// 内容载荷字节（回收页占用口径的内容面，
    /// fix_recycle_footprint_content）：只计实际
    /// 内容——文本串的 UTF-8 字节（行内文本与代
    /// 码块文本同面）、卡片 meta 载荷的序列化字
    /// 节、链接/直链/题注/附件名/卡题等内容串、
    /// gallery 的 url 条目；结构包装不计（id /
    /// type / 行内标记 / calloutType / status /
    /// 层级·勾选·序号类 attrs），附件引用 fileId
    /// 不计（其数据字节在附件面计、引串只是寻
    /// 址）。空节点（空段落）恰为 0。
    pub fn content_payload_bytes(&self) -> i64 {
        let mut n: i64 = 0;
        if let Some(t) = &self.text {
            n += t.len() as i64;
        }
        if let Some(u) = &self.url {
            n += u.len() as i64;
        }
        if let Some(s) = &self.name {
            n += s.len() as i64;
        }
        if let Some(s) = &self.title {
            n += s.len() as i64;
        }
        if let Some(s) = &self.caption {
            n += s.len() as i64;
        }
        if let Some(m) = &self.meta {
            n += serde_json::to_string(m)
                .map(|s| s.len() as i64)
                .unwrap_or(0);
        }
        if let Some(h) = &self.attrs.href {
            n += h.len() as i64;
        }
        if let Some(u) = &self.attrs.url {
            n += u.len() as i64;
        }
        if let Some(t) = &self.attrs.text {
            n += t.len() as i64;
        }
        // 代码语言是内容元数据（同 href/url 面计），
        // 非层级/勾选/序号类结构位。
        if let Some(l) = &self.attrs.lang {
            n += l.len() as i64;
        }
        if let Some(items) = &self.attrs.items {
            for e in items {
                if let Some(u) = &e.url {
                    n += u.len() as i64;
                }
            }
        }
        if let Some(children) = &self.children {
            for c in children {
                n += c.content_payload_bytes();
            }
        }
        n
    }
}

impl Memo {
    /// 锁定判定单点：仅 locked==true 为锁定，
    /// 缺失/false 均未锁定。
    pub fn is_locked(&self) -> bool {
        self.locked == Some(true)
    }

    /// 全文纯文本（搜索索引与摘要用）。
    pub fn plain_text(&self) -> String {
        self.doc.iter().map(|n| n.plain_text()).collect()
    }

    /// 全篇内容载荷字节：标题文本 + 全部块载荷
    /// （口径见 Node::content_payload_bytes）。
    /// 空篇（无标题 + 单空段落）恰为 0——回收页
    /// 占用对空篇显 0 是真值、非漏算。
    pub fn content_payload_bytes(&self) -> i64 {
        let mut n: i64 = 0;
        if let Some(t) = &self.title {
            n += t.len() as i64;
        }
        for node in &self.doc {
            n += node.content_payload_bytes();
        }
        n
    }
}

/// 附件引用普查单点（fix_orphan_attachment_gc）：
/// 给一篇备忘的原始 JSON（Value 形），返回它引用
/// 的全部附件 id。回收判据（定删时全库零引用才
/// 回收）的引用面清单以本函数为唯一定义——漏扫
/// 一面即可能误删活数据，故走原始 JSON 全树递
/// 归、不经类型化模型（模型对未知键不透传，坏篇
/// 的原文也须能被扫到）。引用面全集：
/// 1. 任意层级对象上的 `fileId` 字符串键——现行
///    归一形态的 attrs.fileId（image/video/
///    attachment/imgTextCard/音乐文件行等一切带
///    fileId 的块）、gallery/attachment 的
///    items 条目内 fileId、旧形顶层 fileId、旧形
///    children 载体内的 fileId、备忘级 bgImage
///    背景图引用（`{"fileId": …}` 形态，
///    feat_bg_image_option），都收敛于此一条；
/// 2. `items` 数组内的裸字符串条目——gallery 旧
///    形条目（归一通道转 {fileId} 对象前的存量
///    形态），裸串在 items 内只可能是 fileId。
/// 空串不算引用（归一口径：空 fileId 已清键）。
/// 头像不在引用面内：头像值是 avatars_json 里的
/// data URL 字符串、从不经 attachments 表（与本
/// 普查的附件 id 空间无关）。封面派生不另列：封
/// 面是渲染时从上述块引用按文档序派生的首图，
/// 无独立存储引用。
pub fn attachment_refs_in_memo_json(
    memo: &Value,
) -> std::collections::BTreeSet<String> {
    fn walk(
        v: &Value,
        out: &mut std::collections::BTreeSet<String>,
    ) {
        match v {
            Value::Object(map) => {
                for (k, val) in map {
                    if k == "fileId" {
                        if let Some(s) = val.as_str() {
                            if !s.is_empty() {
                                out.insert(s.to_string());
                            }
                        }
                    } else if k == "items" {
                        if let Some(arr) = val.as_array() {
                            for el in arr {
                                if let Some(s) = el.as_str() {
                                    if !s.is_empty() {
                                        out.insert(
                                            s.to_string(),
                                        );
                                    }
                                }
                            }
                        }
                    }
                    walk(val, out);
                }
            }
            Value::Array(arr) => {
                for el in arr {
                    walk(el, out);
                }
            }
            _ => {}
        }
    }
    let mut out = std::collections::BTreeSet::new();
    walk(memo, &mut out);
    out
}

#[cfg(test)]
mod payload_tests {
    use super::*;

    fn memo_of(json: &str) -> Memo {
        serde_json::from_str(json).unwrap()
    }

    /// 空篇正对照（用户 2026-12-03 口径细化）：
    /// 无标题 + 单空段落的载荷恰为 0——算入正文
    /// 后空篇仍显 0、结构包装不许凑出非零。
    #[test]
    fn empty_memo_payload_is_zero() {
        let m = memo_of(
            r#"{"id":"m-empty","createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z",
                "doc":[{"id":"b1","type":"paragraph",
                         "children":[{"text":""}]}]}"#,
        );
        assert_eq!(m.content_payload_bytes(), 0);
        // 无 doc 的缺省空篇同为 0。
        let m2 = memo_of(
            r#"{"id":"m-bare","createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z"}"#,
        );
        assert_eq!(m2.content_payload_bytes(), 0);
    }

    /// 文本面：标题 + 段落文本按 UTF-8 字节计
    /// （多字节字按字节不按字数）。
    #[test]
    fn text_payload_counts_utf8_bytes() {
        let m = memo_of(
            r#"{"id":"m-t","title":"题",
                "createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z",
                "doc":[{"id":"b1","type":"paragraph",
                         "children":[{"text":"中文ab"}]}]}"#,
        );
        // 题 3B + 中文 6B + ab 2B = 11B。
        assert_eq!(m.content_payload_bytes(), 11);
    }

    /// 引用不计、载荷计：纯图片块（只有 fileId）
    /// 载荷 0（图字节在附件面计）；链接卡 url 与
    /// 卡片 meta 载荷按其值计。
    #[test]
    fn refs_excluded_payloads_counted() {
        let img = memo_of(
            r#"{"id":"m-i","createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z",
                "doc":[{"id":"b1","type":"image",
                         "attrs":{"fileId":"att-1234567890"}}]}"#,
        );
        assert_eq!(img.content_payload_bytes(), 0);
        let card = memo_of(
            r#"{"id":"m-c","createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z",
                "doc":[{"id":"b1","type":"link-card",
                         "url":"https://example.com",
                         "meta":{"k":"v"}}]}"#,
        );
        // url 19B + meta 序列化 {"k":"v"} 9B。
        assert_eq!(card.content_payload_bytes(), 19 + 9);
    }

    /// I1 highlight 字段：JSON 往返不丢、缺省不落
    /// 键（存量字节不变）、存量字面 == 原样保留
    /// 双读、不透明原子内 highlight 随节点保真。
    #[test]
    fn highlight_field_roundtrip_and_dual_read() {
        let m = memo_of(
            r#"{"id":"m-h","createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z",
                "doc":[{"id":"b1","type":"paragraph","children":[
                    {"text":"重点","highlight":true},
                    {"text":"==字面=="},
                    {"type":"futureAtom","children":[
                        {"text":"内","highlight":true}]}]}]}"#,
        );
        let kids = m.doc[0].children.as_deref().unwrap();
        assert_eq!(kids[0].highlight, Some(true));
        assert_eq!(kids[1].highlight, None);
        assert_eq!(kids[1].text.as_deref(), Some("==字面=="));
        assert_eq!(
            kids[2].children.as_deref().unwrap()[0].highlight,
            Some(true)
        );
        let back = serde_json::to_string(&m).unwrap();
        assert_eq!(back.matches("\"highlight\":true").count(), 2);
        let plain = memo_of(
            r#"{"id":"m-p","createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z",
                "doc":[{"id":"b1","type":"paragraph",
                         "children":[{"text":"文"}]}]}"#,
        );
        assert!(!serde_json::to_string(&plain)
            .unwrap()
            .contains("highlight"));
    }

    /// locked 字段（feat_note_lock）：与 pinned 同形往返、
    /// 缺省不落键（存量字节不变）、false 在位保留、
    /// is_locked 只认在位真值（负对照：缺失/false 皆未锁）。
    #[test]
    fn locked_field_roundtrip_and_default_absent() {
        let locked = memo_of(
            r#"{"id":"m-l","locked":true,"pinned":false,
                "createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z",
                "doc":[{"id":"b1","type":"paragraph",
                         "children":[{"text":"文"}]}]}"#,
        );
        assert!(locked.is_locked());
        let back = serde_json::to_string(&locked).unwrap();
        assert!(back.contains("\"locked\":true"), "{back}");
        let reparsed = memo_of(&back);
        assert_eq!(reparsed.locked, Some(true));
        let unlocked = memo_of(
            r#"{"id":"m-u","locked":false,
                "createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z"}"#,
        );
        assert!(!unlocked.is_locked());
        assert!(serde_json::to_string(&unlocked)
            .unwrap()
            .contains("\"locked\":false"));
        let plain = memo_of(
            r#"{"id":"m-p2",
                "createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z"}"#,
        );
        assert!(!plain.is_locked());
        assert!(!serde_json::to_string(&plain)
            .unwrap()
            .contains("locked"));
        // 随同步/备份：BackupFile 整包往返 locked 不丢
        // （同步与备份都以备忘整篇为单位，无字段清单）。
        let mut backup: crate::BackupFile =
            serde_json::from_str(r#"{"version":1,"memos":[]}"#).unwrap();
        backup.memos = vec![locked, plain];
        let raw = serde_json::to_string(&backup).unwrap();
        let back: crate::BackupFile = serde_json::from_str(&raw).unwrap();
        assert_eq!(back.memos[0].locked, Some(true));
        assert_eq!(back.memos[1].locked, None);
    }

    /// 代码块文本与 gallery url 条目同计入；
    /// gallery 的 fileId 条目不计。
    #[test]
    fn code_and_gallery_payloads() {
        let m = memo_of(
            r#"{"id":"m-g","createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z",
                "doc":[{"id":"b1","type":"code",
                         "children":[{"text":"fn main() {}"}]},
                        {"id":"b2","type":"gallery",
                         "attrs":{"items":[{"fileId":"a1"},
                                            {"url":"https://x.co"}]}}]}"#,
        );
        // 代码 12B + url 条目 12B。
        assert_eq!(m.content_payload_bytes(), 24);
    }

    /// locked 契约：true 往返保真且 is_locked；
    /// 负对照缺失/false 均未锁定、缺失不落键
    /// （存量字节不变）。
    #[test]
    fn locked_optional_bool_roundtrip() {
        let m = memo_of(
            r#"{"id":"m-l","locked":true,
                "createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#,
        );
        assert!(m.is_locked());
        assert!(serde_json::to_string(&m)
            .unwrap()
            .contains("\"locked\":true"));
        let plain = memo_of(
            r#"{"id":"m-u",
                "createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#,
        );
        assert!(!plain.is_locked());
        assert!(!serde_json::to_string(&plain)
            .unwrap()
            .contains("locked"));
        let off = memo_of(
            r#"{"id":"m-f","locked":false,
                "createdAt":"2026-01-01T00:00:00.000Z",
                "updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}"#,
        );
        assert!(!off.is_locked());
    }
}

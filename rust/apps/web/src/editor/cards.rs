//! 链接/音乐卡片：元数据解析回填（hydrate/retry/设链公共
//! 路径）与音乐输入胶囊的解析、删除。

use super::*;

// ── 多平台分流注册表（单源，与 iOS 同构）──────────────
// iOS 侧同数据分两处：musicHosts（分流）+ failTitles
// （占位判别，MomentEditorModelCards）；Web 收敛为一张
// 注册表：每平台一行 {域名集, 块型, meta.type, 占位标题
// 集, 占位前缀集}，新增平台只加一行，分流/占位/纠型
// 三消费方同读本表、零散落子串判定。域名匹配认主机名
// 全等或子域后缀（host == h 或 host 以 .h 结尾），不认
// URL 子串——evil.com/music.163.com、music.163.com.evil
// .com 一类冒充域名不再误判成卡（审计缺格）。
pub(super) struct CardPlatform {
    pub(super) name: &'static str,
    pub(super) hosts: &'static [&'static str],
    pub(super) block_type: &'static str,
    pub(super) meta_type: Option<&'static str>,
    pub(super) placeholder_titles: &'static [&'static str],
    pub(super) placeholder_prefixes: &'static [&'static str],
}

pub(super) const CARD_PLATFORMS: &[CardPlatform] = &[
    CardPlatform {
        name: "netease",
        hosts: &["music.163.com", "163cn.tv"],
        block_type: "musicCard",
        meta_type: Some("music"),
        placeholder_titles: &[],
        placeholder_prefixes: &[],
    },
    CardPlatform {
        name: "qqmusic",
        hosts: &["y.qq.com", "qqmusic.qq.com"],
        block_type: "musicCard",
        meta_type: Some("music"),
        placeholder_titles: &["QQ音乐分享"],
        placeholder_prefixes: &[],
    },
    CardPlatform {
        name: "spotify",
        hosts: &["spotify.com", "spotify.app.link"],
        block_type: "musicCard",
        meta_type: Some("music"),
        placeholder_titles: &[],
        placeholder_prefixes: &[],
    },
    CardPlatform {
        name: "applemusic",
        hosts: &["music.apple.com"],
        block_type: "musicCard",
        meta_type: Some("music"),
        placeholder_titles: &[],
        placeholder_prefixes: &[],
    },
    CardPlatform {
        name: "bilibili",
        hosts: &["bilibili.com", "b23.tv", "b23bb.tv", "vxb23.tv", "bilibilibb.com", "vxbilibili.com"],
        block_type: "link-card",
        meta_type: Some("video"),
        placeholder_titles: &["Bilibili视频"],
        placeholder_prefixes: &["B站视频 BV"],
    },
    CardPlatform {
        name: "xiaohongshu",
        hosts: &["xiaohongshu.com", "xhslink.com", "xhslink.cn", "rednote.com"],
        block_type: "link-card",
        meta_type: None,
        placeholder_titles: &["小红书"],
        placeholder_prefixes: &["rednote (小红书)"],
    },
    CardPlatform {
        name: "douyin",
        hosts: &["douyin.com", "iesdouyin.com"],
        block_type: "link-card",
        meta_type: Some("video"),
        placeholder_titles: &["抖音视频", "抖音", "在抖音，记录美好生活"],
        placeholder_prefixes: &[],
    },
    CardPlatform {
        name: "wechat",
        hosts: &["mp.weixin.qq.com"],
        block_type: "link-card",
        meta_type: None,
        placeholder_titles: &["微信公众号", "微信公众号文章", "微信文章 (需验证)"],
        placeholder_prefixes: &[],
    },
    CardPlatform {
        name: "weibo",
        hosts: &["weibo.com", "weibo.cn", "t.cn"],
        block_type: "link-card",
        meta_type: None,
        placeholder_titles: &["微博正文", "微博"],
        placeholder_prefixes: &[],
    },
    // 无域名归属的通用占位（Worker 兜底标题，iOS
    // failTitles 同集）：只参与占位判别、不参与分流。
    CardPlatform {
        name: "generic",
        hosts: &[],
        block_type: "link-card",
        meta_type: None,
        placeholder_titles: &["未命名页面"],
        placeholder_prefixes: &[],
    },
];

/// URL 主机名（小写、去 userinfo/端口/尾点）；无 scheme
/// 时认首段为 host（粘贴裸域名口径）。解析不出回空串。
pub(super) fn card_host_of(url: &str) -> String {
    let rest = url
        .strip_prefix("https://")
        .or_else(|| url.strip_prefix("http://"))
        .unwrap_or(url);
    let host = rest.split(['/', '?', '#']).next().unwrap_or("");
    let host = host.rsplit('@').next().unwrap_or(host);
    let host = host.split(':').next().unwrap_or(host);
    host.trim_end_matches('.').to_ascii_lowercase()
}

/// URL 所属注册平台（主机名全等/子域后缀匹配）。
pub(super) fn card_platform_of(url: &str) -> Option<&'static CardPlatform> {
    let host = card_host_of(url);
    if host.is_empty() {
        return None;
    }
    CARD_PLATFORMS.iter().find(|p| {
        p.hosts
            .iter()
            .any(|h| host == *h || host.ends_with(&format!(".{h}")))
    })
}

/// 粘贴分流单点：注册平台认其块型，未注册一律 link-card。
pub(super) fn card_block_type_for_url(url: &str) -> &'static str {
    match card_platform_of(url) {
        Some(p) if p.meta_type == Some("music") => "musicCard",
        Some(p) => p.block_type,
        None => "link-card",
    }
}

fn meta_str<'a>(meta: Option<&'a serde_json::Value>, key: &str) -> &'a str {
    meta.and_then(|m| m.get(key))
        .and_then(|v| v.as_str())
        .unwrap_or("")
}

/// 占位元信息判别（iOS genericFail 同口径）：标题命中
/// 注册表占位前缀恒判占位；命中占位标题集且无封面判
/// 占位（同名真内容带封面不误杀）。占位不是真元信息，
/// 判 error 走重试面，不再 ready 永挂（审计缺格）。
pub(super) fn meta_is_placeholder(meta: Option<&serde_json::Value>) -> bool {
    let title = meta_str(meta, "title").trim();
    if title.is_empty() {
        return false;
    }
    if CARD_PLATFORMS
        .iter()
        .flat_map(|p| p.placeholder_prefixes.iter())
        .any(|pre| title.starts_with(pre))
    {
        return true;
    }
    let cover = meta_str(meta, "cover").trim();
    cover.is_empty()
        && CARD_PLATFORMS
            .iter()
            .flat_map(|p| p.placeholder_titles.iter())
            .any(|t| *t == title)
}

/// meta 是否可判 ready：标题去空白非空且非占位。
pub(super) fn meta_is_ready(meta: Option<&serde_json::Value>) -> bool {
    !meta_str(meta, "title").trim().is_empty() && !meta_is_placeholder(meta)
}

/// 纠型单点：meta.type 是解析后的真类型（短链分流时
/// 域名未知、只能先落 link-card，meta 回来认 type 纠
/// 型）；meta 无 type 时认注册平台块型（存量误判自愈）；
/// 两者皆无保持现型。music→musicCard，video/link/
/// article/website→link-card，未知 type 不猜。
pub(super) fn corrected_card_type(
    current: &str,
    url: &str,
    meta: Option<&serde_json::Value>,
) -> &'static str {
    match meta_str(meta, "type").trim() {
        "music" => return "musicCard",
        "video" | "link" | "article" | "website" => return "link-card",
        _ => {}
    }
    if let Some(p) = card_platform_of(url) {
        return p.block_type;
    }
    if current == "musicCard" {
        "musicCard"
    } else {
        "link-card"
    }
}

/// hydrate 补拉目标普查（递归全树：列表项/callout 等
/// 嵌套子块内的卡同样补拉，旧形态只扫顶层、嵌套卡
/// 永挂 loading/占位）。回 (待解析 (id,url) 名单, 卡总
/// 数, 跳过-已有真meta 数, 跳过-无url 数)。跳过条件：
/// meta 可判 ready、非 loading、且现型与纠型结果一致
/// （占位 meta/型不符的存量卡重新解析自愈，不再恒跳
/// 过）。带 fileId 的音乐附件不是链接卡、不入普查。
pub(super) fn hydrate_targets(
    doc: &[Node],
) -> (Vec<(String, String)>, usize, usize, usize) {
    fn walk(
        nodes: &[Node],
        seen: &mut std::collections::HashSet<String>,
        out: &mut Vec<(String, String)>,
        counts: &mut (usize, usize, usize),
    ) {
        for n in nodes {
            let ty = n.node_type.as_deref().unwrap_or("");
            if (ty == "musicCard" || ty == "link-card") && n.attrs.file_id.is_none() {
                counts.0 += 1;
                let url = n.url.as_deref().unwrap_or("");
                if url.is_empty() {
                    counts.2 += 1;
                } else {
                    let status = n.status.as_deref().unwrap_or("");
                    let settled = meta_is_ready(n.meta.as_ref())
                        && status != "loading"
                        && corrected_card_type(ty, url, n.meta.as_ref()) == ty;
                    if settled {
                        counts.1 += 1;
                    } else if let Some(bid) = n.id.clone() {
                        if seen.insert(bid.clone()) {
                            out.push((bid, url.to_string()));
                        }
                    }
                }
            }
            if let Some(kids) = &n.children {
                walk(kids, seen, out, counts);
            }
        }
    }
    let mut seen = std::collections::HashSet::new();
    let mut out = Vec::new();
    let mut counts = (0usize, 0usize, 0usize);
    walk(doc, &mut seen, &mut out, &mut counts);
    (out, counts.0, counts.1, counts.2)
}

/// 解析一张卡片（原版 hydrate / retry / 设链后的公共路径）：
/// 拉元数据 → 回写 meta + status（有 title=ready，否则 error）；
/// 期间 URL 已被改掉则放弃（防竞态，同原版守卫）。
/// card_caret/focus_req 仅音乐输入解析路径传 Some：该卡落定
/// 后按原版 focusCaretBelowResolvedCard 把光标放到卡片下方
/// 一行的开头；其余路径（hydrate/retry/设链）传 None，不抢光标。
#[allow(clippy::too_many_arguments)]
pub(super) fn spawn_resolve_card(
    mut doc: Signal<Vec<Node>>,
    bid: String,
    mut url: String,
    title: Signal<String>,
    data: Signal<BackupFile>,
    persist: PersistHandle,
    card_caret: Option<Signal<Option<String>>>,
    focus_req: Option<Signal<Option<(String, usize)>>>,
) {
    // 解析入口归一自愈（fix_qq_card_url_extract，
    // iOS startResolveCard 同口径）：存量卡 url 被
    // 写坏（分享文案整段入 url、无 host；或
    // @QQ音乐 署名粘连污染）时，发起前先经
    // extract_card_url 单点提取，提取到干净链回
    // 写 node 再解析；提取不到直接 error、不打
    // Worker（旧形态 host 空打 /meta 回 http 400
    // 空转）。合法链零触碰。决策行记分叉点归一。
    let hostless = !(url.starts_with("http://") || url.starts_with("https://"))
        || !card_host_of(&url).contains('.');
    let extracted = extract_card_url(&url);
    let polluted = extracted
        .as_deref()
        .map(|ex| ex != url && url.starts_with(&format!("{ex}@")))
        .unwrap_or(false);
    if hostless || polluted {
        let clean = extracted.filter(|ex| card_host_of(ex).contains('.'));
        match clean {
            Some(clean) => {
                if clean != url {
                    let mut d = doc.read().clone();
                    if let Some(loc) = find_loc(&d, &bid) {
                        node_at_mut(&mut d, loc).url = Some(clean.clone());
                        doc.set(d.clone());
                        persist.call(d, title.read().clone(), data);
                    }
                    diag::log(
                        "CARD",
                        &format!(
                            "url normalize {bid} hostless={} polluted={} src=editor-cards",
                            hostless as u8, polluted as u8
                        ),
                    );
                }
                url = clean;
            }
            None => {
                let mut d = doc.read().clone();
                if let Some(loc) = find_loc(&d, &bid) {
                    let n = node_at_mut(&mut d, loc);
                    n.meta = Some(serde_json::Value::Null);
                    n.status = Some("error".to_string());
                    doc.set(d.clone());
                    persist.call(d, title.read().clone(), data);
                }
                diag::log(
                    "CARD",
                    &format!(
                        "url normalize {bid} failed hostless={} -> error src=editor-cards",
                        hostless as u8
                    ),
                );
                return;
            }
        }
    }
    spawn(async move {
        let meta = fetch_link_meta(&url).await;
        let mut d = doc.read().clone();
        if let Some(loc) = find_loc(&d, &bid) {
            let cur_url = {
                let n = node_at_mut(&mut d, loc);
                n.url.as_deref().unwrap_or("").to_string()
            };
            if cur_url != url {
                // 防竞态放弃时同步清掉本卡的待落点标记，免得
                // 残留标记被后续无关解析误触发
                if let Some(mut cc) = card_caret {
                    if cc.read().as_deref() == Some(bid.as_str()) {
                        cc.set(None);
                    }
                }
                return;
            }
            // ready 判别认占位集（meta_is_ready 单点）：
            // 占位标题不再判 ready 永挂无重试入口。
            let ready = meta_is_ready(meta.as_ref());
            let n = node_at_mut(&mut d, loc);
            if ready {
                // 纠型：meta.type/注册平台与现型不符时
                // 改型（短链先落 link-card、解析出音乐
                // 后转 musicCard，反之亦然）；带 fileId
                // 的附件卡不纠（非链接卡形态）。
                if n.attrs.file_id.is_none() {
                    let cur = n.node_type.clone().unwrap_or_default();
                    let fixed = corrected_card_type(&cur, &url, meta.as_ref());
                    if fixed != cur {
                        diag::log(
                            "CARD",
                            &format!("retype {bid} {cur}->{fixed} src=editor-cards"),
                        );
                        n.node_type = Some(fixed.to_string());
                    }
                }
                // 副题只认作者昵称：平台名入库前清掉
                // （2026-12-30 裁定，显示面再清存量）。
                let mut meta = meta.clone();
                if let Some(obj) = meta
                    .as_mut()
                    .and_then(|m| m.as_object_mut())
                {
                    let sub = obj
                        .get("subtitle")
                        .and_then(|v| v.as_str())
                        .unwrap_or("")
                        .to_string();
                    let src = obj
                        .get("source")
                        .and_then(|v| v.as_str())
                        .unwrap_or("")
                        .to_string();
                    let cleaned =
                        crate::blocks::clean_card_subtitle(&sub, &src);
                    obj.insert(
                        "subtitle".to_string(),
                        serde_json::Value::String(cleaned),
                    );
                }
                n.meta = meta;
                n.status = Some("ready".to_string());
            } else {
                n.meta = Some(serde_json::Value::Null);
                n.status = Some("error".to_string());
            }
            doc.set(d.clone());
            persist.call(d, title.read().clone(), data);
            diag::log(
                "CARD",
                &format!(
                    "resolve {bid} -> {} platform={} src=editor-cards",
                    if ready { "ready" } else { "error" },
                    card_platform_of(&url).map(|p| p.name).unwrap_or("unregistered")
                ),
            );
            // 音乐输入解析路径的光标落点（原版
            // focusCaretBelowResolvedCard）：卡片下方不是现成
            // 的可编辑文本块就补一个空段落，光标落其开头。
            if let (Some(mut cc), Some(mut fr)) = (card_caret, focus_req) {
                if cc.read().as_deref() == Some(bid.as_str()) {
                    cc.set(None);
                    let mut d2 = doc.read().clone();
                    if let Some(Loc::Top(i)) = find_loc(&d2, &bid) {
                        let next_is_text = d2
                            .get(i + 1)
                            .map(|n| is_text_block(n.block_type().unwrap_or("")))
                            .unwrap_or(false);
                        let target = if next_is_text {
                            d2[i + 1].id.clone().unwrap_or_default()
                        } else {
                            let p = new_block("paragraph");
                            let pid = p.id.clone().unwrap_or_default();
                            d2.insert(i + 1, p);
                            doc.set(d2.clone());
                            persist.call(d2, title.read().clone(), data);
                            pid
                        };
                        if !target.is_empty() {
                            fr.set(Some((target.clone(), 0)));
                            diag::log("CARD", &format!("caret below {bid} -> {target}"));
                        }
                    }
                }
            }
            if ready {
                if let Some(cover) = meta
                    .as_ref()
                    .and_then(|m| m.get("cover"))
                    .and_then(|v| v.as_str())
                {
                    if !cover.is_empty() {
                        diag::trace(
                            "CARD",
                            &format!("cover {bid} -> {}", crate::blocks::proxy_img(cover)),
                        );
                    }
                }
            }
        }
    });
}

/// 从任意文本里提第一个 http(s) URL（原版 extractUrlFromText
/// 的 URL_INLINE_REGEX 口径）：定位 scheme 后按 URL 字符集
/// 延伸，再用 Url 解析校验协议；无 scheme 时整段须是裸域名
/// 形态（原版 resolvePendingMusicUrl 的兜底正则）才补 https://。
/// 分享后缀终止（fix_qq_card_url_extract，2026-12-31 真机
/// 定因）：QQ 分享文案无空格粘连「…u?__=xxx@QQ音乐」时，
/// 旧字符集 @ 与 CJK 双放行把署名吞进 url、Worker 对污染
/// 链连接失败。@ 只在 authority（scheme 后首个 /?# 之前，
/// userinfo 位）合法续扫；进入 path/query 后遇 @ 且其后至
/// 空白段含 CJK（分享署名形）即终止——/@user 一类合法
/// @ 路径（无 CJK）不误截。iOS extractCardURL 同判据。
/// 纯扫描与 Url 校验分层：scan 无 web_sys 依赖、可单测。
fn extract_card_url_scan(candidate: &str) -> Option<String> {
    let lower = candidate.to_lowercase();
    let start = lower.find("http://").or_else(|| lower.find("https://"));
    if let Some(pos) = start {
        let scheme_len = if lower[pos..].starts_with("https://") { 8 } else { 7 };
        let authority_end = candidate[pos + scheme_len..]
            .find(['/', '?', '#'])
            .map(|i| pos + scheme_len + i)
            .unwrap_or(candidate.len());
        let mut end = candidate.len();
        for (i, ch) in candidate[pos..].char_indices() {
            let ok = ch.is_ascii_alphanumeric()
                || matches!(ch, '-' | '@' | ':' | '%' | '.' | '_' | '+' | '~' | '#' | '=' | '?' | '&' | '/' | '(' | ')')
                || ('\u{4e00}'..='\u{9fa5}').contains(&ch);
            if !ok {
                end = pos + i;
                break;
            }
            if ch == '@' && pos + i >= authority_end {
                let suffix = &candidate[pos + i + 1..];
                let seg = suffix.split_whitespace().next().unwrap_or("");
                if seg.chars().any(|c| ('\u{4e00}'..='\u{9fa5}').contains(&c)) {
                    end = pos + i;
                    break;
                }
            }
        }
        return Some(candidate[pos..end].to_string());
    }
    let t = candidate.trim();
    if t.is_empty() || t.chars().any(|c| c.is_whitespace()) {
        return None;
    }
    let host = t.split(['/', '?', '#']).next().unwrap_or(t);
    let mut parts = host.rsplitn(2, '.');
    let tld = parts.next().unwrap_or("");
    let name = parts.next().unwrap_or("");
    if name.is_empty()
        || tld.len() < 2
        || !tld.chars().all(|c| c.is_ascii_alphabetic())
        || !host
            .chars()
            .all(|c| c.is_ascii_alphanumeric() || matches!(c, '-' | '.'))
    {
        return None;
    }
    Some(format!("https://{t}"))
}

pub(super) fn extract_card_url(candidate: &str) -> Option<String> {
    let url = extract_card_url_scan(candidate)?;
    let parsed = web_sys::Url::new(&url).ok()?;
    if parsed.protocol() == "http:" || parsed.protocol() == "https:" {
        Some(url)
    } else {
        None
    }
}

/// 音乐输入胶囊的文本复检（原版 resolvePendingMusicUrl）：
/// 剥掉占位提示文案后能提出 URL 才动作——节点转 loading
/// （胶囊随重渲染被骨架替换、焦点随卸载消失 = 加载期无光
/// 标），登记待落点标记并走公共解析路径；提不出 URL 时
/// 什么都不做（用户还在输入）。返回是否发生了文档变更。
#[allow(clippy::too_many_arguments)]
pub(super) fn op_music_input(
    doc: &mut Signal<Vec<Node>>,
    bid: &str,
    raw_text: &str,
    card_caret: &mut Signal<Option<String>>,
    focus_req: &mut Signal<Option<(String, usize)>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    persist: &PersistHandle,
) -> bool {
    let mut d = doc.read().clone();
    let Some(loc) = find_loc(&d, bid) else {
        return false;
    };
    {
        let n = node_at(&d, loc);
        if n.block_type() != Some("musicCard") || n.status.as_deref() != Some("input") {
            return false;
        }
    }
    let hint = crate::i18n::t("media.music_paste_hint");
    let candidate = raw_text.replace(&hint, " ");
    let Some(url) = extract_card_url(candidate.trim()) else {
        return false;
    };
    {
        let n = node_at_mut(&mut d, loc);
        n.children = None;
        n.url = Some(url.clone());
        n.meta = Some(serde_json::Value::Null);
        n.status = Some("loading".to_string());
    }
    doc.set(d.clone());
    persist.call(d, title.read().clone(), data);
    diag::log("CARD", &format!("music input resolve {bid} <- {url} src=editor-cards"));
    diag::trace("CARD", &format!("skeleton {bid}"));
    card_caret.set(Some(bid.to_string()));
    spawn_resolve_card(
        *doc,
        bid.to_string(),
        url,
        title,
        data,
        persist.clone(),
        Some(*card_caret),
        Some(*focus_req),
    );
    true
}


/// 拉取链接元数据（原版 fetchLinkMeta：GET Worker /meta?url=，
/// 非 2xx 或解析失败返回 None）。带 20s 超时（weather.rs
/// AbortSignal.timeout 先例同形；iOS fetchLinkMeta
/// timeoutInterval=20 同值——QQ 短链活探 15.6s 才落定，
/// 不得照 weather 的 4s 误杀健康端点）：旧形态无超时，
/// 端点挂起时卡片永挂 loading 无 error 面（审计缺格）。
async fn fetch_link_meta(url: &str) -> Option<serde_json::Value> {
    let api = format!(
        "https://mynote.overtrees.workers.dev/meta?url={}",
        crate::blocks::url_encode(url)
    );
    let js = format!(
        "fetch({api:?}, {{signal: AbortSignal.timeout(20000)}}) \
         .then(function(r){{ return r.ok ? r.json() : null; }}) \
         .then(function(d){{ dioxus.send(d); }}) \
         .catch(function(){{ dioxus.send(null); }})"
    );
    let mut eval = document::eval(&js);
    eval.recv::<serde_json::Value>()
        .await
        .ok()
        .filter(|v| !v.is_null())
}

// ===== 卡片分流/占位/纠型/hydrate 行为锁（负对照在内）=====
#[cfg(test)]
mod card_registry_tests {
    use super::*;

    fn meta(v: serde_json::Value) -> Option<serde_json::Value> {
        Some(v)
    }

    #[test]
    fn platform_routing_by_host_not_substring() {
        // 正：注册域名与子域分流。
        assert_eq!(card_block_type_for_url("https://music.163.com/song?id=1"), "musicCard");
        assert_eq!(card_block_type_for_url("https://c6.y.qq.com/base/fcgi-bin/u?x=1"), "musicCard");
        assert_eq!(card_block_type_for_url("https://163cn.tv/abc"), "musicCard");
        assert_eq!(card_block_type_for_url("https://www.bilibili.com/video/BV1"), "link-card");
        assert_eq!(card_platform_of("https://xhslink.cn/a").map(|p| p.name), Some("xiaohongshu"));
        // 负对照：子串冒充域名不误判（旧 url.contains 形态恰红）。
        assert_eq!(card_block_type_for_url("https://evil.com/music.163.com"), "link-card");
        assert_eq!(card_block_type_for_url("https://music.163.com.evil.com/x"), "link-card");
        assert_eq!(card_block_type_for_url("https://notmusic.163.com.evil.com/"), "link-card");
        assert_eq!(card_block_type_for_url("https://example.com/?u=y.qq.com"), "link-card");
        // userinfo/端口不串域名。
        assert_eq!(card_block_type_for_url("https://music.163.com@evil.com/"), "link-card");
        assert_eq!(card_block_type_for_url("https://music.163.com:443/song"), "musicCard");
    }

    #[test]
    fn canvas_hosts_match_registry() {
        // canvas.js CARD_HOSTS 与注册表逐 host 对账：
        // 新增平台只加注册表一行时本锁恰红提醒同步
        // canvas；旧子串正则形态回潮恰红。
        let js = include_str!("js/canvas.js");
        assert!(!js.contains("MEDIA_RE"), "MEDIA_RE 回潮");
        for p in CARD_PLATFORMS {
            for h in p.hosts {
                assert!(
                    js.contains(&format!("'{h}'")),
                    "canvas 缺 host {h}"
                );
            }
        }
        // 负对照：微博/抖音内嵌分享成卡分流在位。
        assert_eq!(
            card_platform_of("https://v.douyin.com/abc/")
                .map(|p| p.name),
            Some("douyin")
        );
        assert_eq!(
            card_platform_of("https://t.cn/abc")
                .map(|p| p.name),
            Some("weibo")
        );
    }

    #[test]
    fn extract_share_suffix_terminates_at_at() {
        // fix_qq_card_url_extract：分享文案只留链接。
        // 无空格粘连署名（真机样本形）、带空格、文首、
        // 文尾四格同认干净链。
        let clean = "https://c6.y.qq.com/base/fcgi-bin/u?__=oPmyMZjwUqRp";
        for s in [
            format!("She Her Her Hers《Arrows》{clean}@QQ音乐"),
            format!("She Her Her Hers《Arrows》 {clean} @QQ音乐"),
            format!("{clean}@QQ音乐"),
            format!("分享单曲 Arrows: {clean}@QQ音乐 "),
            clean.to_string(),
        ] {
            assert_eq!(extract_card_url_scan(&s).as_deref(), Some(clean), "{s}");
        }
        // 负对照：authority userinfo 的 @ 不截断；
        // 合法 @ 路径（/@user，无 CJK）不误截；
        // 无链接文本提不出。
        assert_eq!(
            extract_card_url_scan("https://user@example.com/a").as_deref(),
            Some("https://user@example.com/a")
        );
        assert_eq!(
            extract_card_url_scan("https://medium.com/@someone/post-1").as_deref(),
            Some("https://medium.com/@someone/post-1")
        );
        assert_eq!(extract_card_url_scan("没有链接的分享文案@QQ音乐"), None);
    }

    #[test]
    fn placeholder_titles_not_ready() {
        // 占位集全平台判 error（iOS failTitles 同集）。
        for t in ["QQ音乐分享", "小红书", "未命名页面", "抖音视频", "Bilibili视频", "微信公众号"] {
            assert!(!meta_is_ready(meta(serde_json::json!({"title": t})).as_ref()), "{t}");
            assert!(!meta_is_ready(meta(serde_json::json!({"title": t, "cover": ""})).as_ref()), "{t}");
        }
        assert!(!meta_is_ready(meta(serde_json::json!({"title": "rednote (小红书) 某笔记", "cover": "https://x/y.jpg"})).as_ref()));
        // 负对照：同名真内容带封面不误杀；真标题 ready；空白标题不 ready。
        assert!(meta_is_ready(meta(serde_json::json!({"title": "小红书", "cover": "https://x/y.jpg"})).as_ref()));
        assert!(meta_is_ready(meta(serde_json::json!({"title": "晴天", "cover": ""})).as_ref()));
        assert!(!meta_is_ready(meta(serde_json::json!({"title": "   "})).as_ref()));
        assert!(!meta_is_ready(None));
    }

    #[test]
    fn meta_type_corrects_block_type() {
        let music = meta(serde_json::json!({"title": "歌", "type": "music"}));
        assert_eq!(corrected_card_type("link-card", "https://t.cn/abc", music.as_ref()), "musicCard");
        let video = meta(serde_json::json!({"title": "片", "type": "video"}));
        assert_eq!(corrected_card_type("musicCard", "https://t.cn/abc", video.as_ref()), "link-card");
        // meta 无 type 认注册平台；皆无保持现型（负对照不乱纠）。
        let plain = meta(serde_json::json!({"title": "歌"}));
        assert_eq!(corrected_card_type("link-card", "https://y.qq.com/n/ryqq/songDetail/1", plain.as_ref()), "musicCard");
        assert_eq!(corrected_card_type("musicCard", "https://example.com/x", plain.as_ref()), "musicCard");
        let unknown = meta(serde_json::json!({"title": "x", "type": "podcast"}));
        assert_eq!(corrected_card_type("link-card", "https://example.com/x", unknown.as_ref()), "link-card");
    }

    fn card(id: &str, ty: &str, url: &str, status: &str, meta: serde_json::Value) -> Node {
        Node {
            node_type: Some(ty.to_string()),
            id: Some(id.to_string()),
            url: Some(url.to_string()),
            status: Some(status.to_string()),
            meta: Some(meta),
            ..Default::default()
        }
    }

    #[test]
    fn hydrate_scans_nested_and_placeholder_stock() {
        let nested = card("n1", "link-card", "https://example.com/a", "loading", serde_json::Value::Null);
        let list = Node {
            node_type: Some("bulleted-list".to_string()),
            id: Some("l1".to_string()),
            children: Some(vec![Node {
                node_type: Some("list-item".to_string()),
                id: Some("li1".to_string()),
                children: Some(vec![nested]),
                ..Default::default()
            }]),
            ..Default::default()
        };
        // 存量占位 ready 卡须重解析（旧 has_title 恒跳过恰红）。
        let stock = card("s1", "link-card", "https://xhslink.com/a", "ready",
            serde_json::json!({"title": "小红书"}));
        // 型不符存量（meta.type=music 落 link-card）须重解析纠型。
        let mistyped = card("m1", "link-card", "https://t.cn/a", "ready",
            serde_json::json!({"title": "歌", "type": "music"}));
        // 负对照：真 ready 且型符跳过；无 url 跳过。
        let settled = card("ok1", "musicCard", "https://y.qq.com/x", "ready",
            serde_json::json!({"title": "晴天", "type": "music"}));
        let nourl = card("e1", "link-card", "", "error", serde_json::Value::Null);
        let (targets, cards, skip_meta, skip_url) =
            hydrate_targets(&[list, stock, mistyped, settled, nourl]);
        let ids: Vec<&str> = targets.iter().map(|(i, _)| i.as_str()).collect();
        assert_eq!(ids, ["n1", "s1", "m1"]);
        assert_eq!((cards, skip_meta, skip_url), (5, 1, 1));
    }
}

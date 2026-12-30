import Foundation

// ── 块型分类表单点（补丁债偿还批二 A-3）────────
// 「原子/已知块型」名单此前三处各写一份字面集且
// 成员互不一致（audit_patch_debt A-3）：文末尾随
// 集（旧 EditorModel.isAtomicType）、MD 预览尾随
// 的后继集（旧 materializeMdTrails 内 atomicNext
// 局部表）、打开普查的已知集（旧 init 内 census
// Known 局部表）——新增块型漏改一处即静默分叉、
// 无断言拦截，其中尾随两集直达落盘文档结构。
// 本表收口为唯一登记处：一型一行、分类维作列，
// 三消费方各取派生子集，不再各写字面名单。
//
// 逐维对账结论（2026-11-28 偿还批二，代码实证）：
// · trailAfterNext 与 Web trail_after（rust/apps
//   /web/src/editor/model.rs 的 matches! 名单）
//   逐字同集——系 Web 口径的忠实移植，其与文末
//   集的出入（无 video、有 embedCard）在 Web 侧
//   同样存在、为两语义刻意不同，非漂移。
// · trailEnd 与 Web TRAIL_END_ATOMIC 的三成员
//   出入（旧 +video +divider −todo）已于 2026-11-29
//   经用户拍板另行立项统一：todo 入集、video 与
//   divider 出集，现两端逐成员恒等。依据 = 原版
//   规格双证——init 字面表（原版 editor.js:428）
//   含 todo、不含 video/divider，且渲染 data-
//   type 交叉核定（todo 带 data-type="todo" 触
//   发推入；divider 裸 <hr> 无 data-type、video
//   无渲染 case 落 <p> 兜底，均不触发）。原生插
//   入路径 trailingParagraph 不经本集、行为不
//   变；对账全表与行为后果见 docs/reports/fix_
//   trailing_atomic_weather_archive.md。两端恒
//   等由 verify_ios PD72-1 与 verify_rustweb
//   §34 双锁、改一成员恰红。
// · censusKnown 取全宇宙：普查 unknown 过滤先
//   以 isText/isList 短路、后查本集，故文本/列表
//   型在集内与否对计数恒无影响（旧 11 成员表中
//   的 callout 即此理、属惰性成员）；语义由此
//   字面化为「已知 = 在本表内」，未知型（如他
//   端未来新块型）才计 unknown。
// isText/isList 回答「内容可否打字编辑」、isStru
// cturalAtomic 回答「结构可否合并溶解」，均为
// BlockState 上的独立单点（问题不同），不在本
// 表收口范围。

enum BlockKind {
    struct Row {
        let type: String
        /// 文末尾随物化：打开时末块属此集则补一
        /// 真实空段落（会落盘）。
        let trailEnd: Bool
        /// 预览尾随后继：块级预览段之后紧邻此集
        /// （或列表段/另一预览段/文末）时补尾随
        /// 空段（会落盘）。
        let trailAfterNext: Bool
    }

    static let rows: [Row] = [
        Row(type: "paragraph",     trailEnd: false, trailAfterNext: false),
        Row(type: "heading",       trailEnd: false, trailAfterNext: false),
        Row(type: "todo",          trailEnd: true,  trailAfterNext: false),
        Row(type: "quote",         trailEnd: false, trailAfterNext: false),
        Row(type: "callout",       trailEnd: false, trailAfterNext: false),
        Row(type: "codeBlock",     trailEnd: false, trailAfterNext: false),
        Row(type: "bulleted-list", trailEnd: false, trailAfterNext: false),
        Row(type: "numbered-list", trailEnd: false, trailAfterNext: false),
        Row(type: "image",         trailEnd: true,  trailAfterNext: true),
        Row(type: "gallery",       trailEnd: true,  trailAfterNext: true),
        Row(type: "video",         trailEnd: false, trailAfterNext: false),
        Row(type: "musicCard",     trailEnd: true,  trailAfterNext: true),
        Row(type: "link-card",     trailEnd: true,  trailAfterNext: true),
        Row(type: "attachment",    trailEnd: true,  trailAfterNext: true),
        Row(type: "imgTextCard",   trailEnd: true,  trailAfterNext: true),
        Row(type: "imageTextRow",  trailEnd: true,  trailAfterNext: true),
        Row(type: "divider",       trailEnd: false, trailAfterNext: true),
        Row(type: "embedCard",     trailEnd: false, trailAfterNext: true),
    ]

    /// 块型宇宙（普查已知集与新块型登记面）。
    static let allTypes: Set<String> = Set(rows.map(\.type))
    /// 文末尾随集（派生，勿另写字面）。
    static let trailEndAtomic: Set<String> =
        Set(rows.filter(\.trailEnd).map(\.type))
    /// 预览尾随后继集（派生，勿另写字面）。
    static let trailAfterAtomic: Set<String> =
        Set(rows.filter(\.trailAfterNext).map(\.type))
    /// 普查已知集 = 全宇宙（对账结论见文件头）。
    static let censusKnown: Set<String> = allTypes

    static func isTrailEndAtomic(_ t: String) -> Bool {
        trailEndAtomic.contains(t)
    }

    // ── 行内原子型集（2026-12-12 用户裁定：除
    // 表格外全型原子化同行混排）────────────
    // 规范型 = 块级既有节点型（heading+attrs.
    // level、todo+attrs.checked、bulleted/
    // numbered-list、mathBlock、formula、
    // divider、image/imageTextRow/gallery +
    // 既有 quote/callout/codeBlock）；table
    // 恒块级（段中走拆段保文本，不入本集），
    // 卡块（imgTextCard/musicCard/link-card/
    // attachment/video/embedCard）冻结不入。
    // core 白名单并行扩集（本线不改 core 文
    // 件）；读面别名兼容 core 可能的 act 形
    // （heading1/bulletList/math_block 等），
    // 写面恒产规范型，合流时以 core 定形对账。
    static let inlineAtomTypes: Set<String> = [
        "quote", "callout", "codeBlock",
        "heading", "todo",
        "bulleted-list", "numbered-list",
        "mathBlock", "formula", "divider",
        "image", "imageTextRow", "gallery",
    ]

    /// 别名 → 规范型（读面兼容，写面不产）。
    static let inlineAtomAliases: [String: String] = [
        "heading1": "heading", "heading2": "heading",
        "heading3": "heading",
        "bulletList": "bulleted-list",
        "bullet": "bulleted-list",
        "numberList": "numbered-list",
        "number": "numbered-list",
        "math_block": "mathBlock",
        "inline_formula": "formula",
        "decorative_divider": "divider",
    ]

    /// 节点规范原子型（非原子回 nil；table/
    /// 卡块/未知型恒 nil，走不透明保真或块级）。
    static func canonicalAtomType(
        _ node: [String: Any]) -> String? {
        guard let t = node["type"] as? String
        else { return nil }
        if inlineAtomTypes.contains(t) { return t }
        return inlineAtomAliases[t]
    }
}

// ── 卡平台定型注册表（2026-12-30 用户定调：
// 多平台核心创意持续拓展，域名定型单源）──
// 平台判定此前散在三处子串表（musicHosts、
// pasteCardTarget mediaHosts、musicPlatformTag
// 的 qq.com 子串）：内嵌分享文案只认音乐+b23+
// 小红书，抖音/微信/微博/bilibili 长链不成卡；
// 子串判定令 evil-music.163.com.attacker 与
// 路径含域名串误判成卡，c6.y.qq.com 与
// spotify.app.link 反落 link-card；占位标题清
// 单又在解析链内另写一份且漏微博正文/微信公
// 众号文章/微信文章 (需验证)/微博/Apple
// Music/B站视频 BV 前缀，假 ready 永挂。本表
// 收口为唯一登记处：一平台一行（id/hosts/卡
// 型/占位标题），新增平台只加一条，成卡判定、
// 卡型、音乐标签、占位判定全派生自本表。
// hosts 认 host 本体精确/子域后缀匹配，恒不
// 认 URL 子串；短链域（163cn.tv/b23.tv/t.cn
// /xhslink/spotify.app.link）与长链域同行登
// 记。骨架契约容纳新字段：Row 新维带默认值
// 入列、旧行零改动；meta 合并认开放字典，新
// 字段透传、空值不覆盖既有（mergedMeta）。
enum CardPlatform {
    struct Row {
        let id: String
        let hosts: [String]
        let cardType: String
        var placeholderTitles: [String] = []
        var placeholderPrefixes: [String] = []
        /// 平台来源名（含别名）：副题同名恒去重
        /// （副题只认作者/歌手昵称，[436]）。
        var sourceNames: [String] = []
    }

    static let rows: [Row] = [
        Row(id: "netease",
            hosts: ["music.163.com", "163cn.tv"],
            cardType: "musicCard",
            sourceNames: ["网易云音乐"]),
        // y.qq.com 后缀覆盖 i/c/c6 子域分享链。
        Row(id: "qq",
            hosts: ["y.qq.com", "qqmusic.qq.com"],
            cardType: "musicCard",
            placeholderTitles: ["QQ音乐分享"],
            sourceNames: ["QQ音乐", "QQ音乐分享"]),
        Row(id: "apple",
            hosts: ["music.apple.com"],
            cardType: "musicCard",
            placeholderTitles: ["Apple Music"],
            sourceNames: ["Apple Music"]),
        // spotify.com 后缀覆盖 open 子域；app.link
        // 为分享短链域，与长链同卡型。
        Row(id: "spotify",
            hosts: ["spotify.com", "spotify.app.link"],
            cardType: "musicCard",
            sourceNames: ["Spotify"]),
        Row(id: "bilibili",
            hosts: ["bilibili.com", "b23.tv",
                    "b23bb.tv", "vxb23.tv",
                    "bilibilibb.com",
                    "vxbilibili.com"],
            cardType: "link-card",
            placeholderTitles: ["Bilibili视频"],
            placeholderPrefixes: ["B站视频 BV"],
            sourceNames: ["哔哩哔哩", "Bilibili"]),
        Row(id: "xiaohongshu",
            hosts: ["xiaohongshu.com", "xhslink.com",
                    "xhslink.cn", "rednote.com"],
            cardType: "link-card",
            placeholderTitles: ["小红书"],
            placeholderPrefixes: ["rednote (小红书)"],
            sourceNames: ["小红书", "rednote",
                          "rednote.com"]),
        // douyin.com 后缀覆盖 v 子域短链；
        // iesdouyin.com 为分享长链域（旧子串表靠
        // 误伤命中、后缀判定须显式登记）。
        Row(id: "douyin",
            hosts: ["douyin.com", "iesdouyin.com"],
            cardType: "link-card",
            placeholderTitles: ["抖音视频"],
            sourceNames: ["抖音"]),
        Row(id: "wechat",
            hosts: ["mp.weixin.qq.com"],
            cardType: "link-card",
            placeholderTitles: ["微信公众号",
                                "微信公众号文章",
                                "微信文章 (需验证)"],
            sourceNames: ["微信公众号"]),
        // weibo.cn 后缀覆盖 m 子域；t.cn 为微博
        // 短链域（Worker isWeiboUrl 同口径）。
        Row(id: "weibo",
            hosts: ["weibo.com", "weibo.cn", "t.cn"],
            cardType: "link-card",
            placeholderTitles: ["微博正文", "微博"],
            sourceNames: ["微博"]),
        // 无平台通用占位（Worker 通用解析兜底题）。
        Row(id: "generic", hosts: [],
            cardType: "link-card",
            placeholderTitles: ["未命名页面"]),
    ]

    /// URL 的 host（小写、去尾点）；无 scheme
    /// 按裸域名补 https 解析。判定只认 host，
    /// 路径/查询串含域名样文本恒不命中。
    static func host(of url: String) -> String? {
        let s = url.contains("://")
            ? url : "https://" + url
        guard let h = URL(string: s)?.host?
            .lowercased(), !h.isEmpty else {
            return nil
        }
        return h.hasSuffix(".")
            ? String(h.dropLast()) : h
    }

    /// host 精确或子域后缀命中登记域才算该平
    /// 台（music.163.com.evil.com 与
    /// evilmusic.163.com 恒不命中）。
    static func platform(forURL url: String)
        -> Row? {
        guard let h = host(of: url) else {
            return nil
        }
        return rows.first { row in
            row.hosts.contains {
                h == $0 || h.hasSuffix("." + $0)
            }
        }
    }

    /// 定型卡型：登记平台认行内卡型，未登记
    /// 域名恒 link-card。
    static func cardType(forURL url: String)
        -> String {
        platform(forURL: url)?.cardType
            ?? "link-card"
    }

    /// 内嵌分享文案成卡判定：登记平台（音乐/
    /// 视频/图文/文章全族）内嵌即成卡，未登记
    /// 链接内嵌恒留字面。
    static func isShareCardURL(_ url: String)
        -> Bool {
        platform(forURL: url) != nil
    }

    /// 音乐平台标（Diag 用）：音乐行认 id，
    /// 其余恒 other。
    static func musicTag(forURL url: String)
        -> String {
        guard let p = platform(forURL: url),
              p.cardType == "musicCard" else {
            return "other"
        }
        return p.id
    }

    /// 占位标题判定（全表并集：短链跳转后
    /// meta 平台可与原 URL 平台不同行，如
    /// t.cn→微博、b23→哔哩哔哩）。恒不认封面
    /// 在位与否——Apple Music 占位可带 og 封
    /// 面、旧 cover 闸令其假 ready 永挂；占位
    /// 题恒判解析失败走 error 重试面，链接本
    /// 体仍可点开。
    static func isPlaceholderTitle(
        _ title: String) -> Bool {
        let t = title.trimmingCharacters(
            in: .whitespacesAndNewlines)
        if t.isEmpty { return false }
        return rows.contains { row in
            row.placeholderTitles.contains(t)
                || row.placeholderPrefixes.contains {
                    t.hasPrefix($0)
                }
        }
    }

    /// 可用标题 = 非空且非占位（ready/面型/
    /// hydrate 补拉共认本判据）。
    static func isUsableTitle(_ title: String)
        -> Bool {
        !title.trimmingCharacters(
            in: .whitespacesAndNewlines).isEmpty
            && !isPlaceholderTitle(title)
    }

    /// 副题去重：副题与来源同文（去空白、不
    /// 分大小写）恒不显——Worker 多平台回
    /// subtitle=source（Apple Music/QQ音乐/微
    /// 博/哔哩哔哩），旧面副题行与来源行重复
    /// 两行同字。存量卡同经本点去重。
    /// 平台名副题集（派生自各行 sourceNames，
    /// 入库清与显示清共认；[436] platformSubs。
    /// feat/card-layout 硬编表独有三词 QQ音乐
    /// 分享/Bilibili/rednote.com 已并入各行
    /// sourceNames，消费方不留硬编表）。
    static let platformSubtitles: Set<String> =
        Set(rows.flatMap(\.sourceNames))

    static func displaySubtitle(
        subtitle: String, source: String)
        -> String {
        let s = subtitle.trimmingCharacters(
            in: .whitespacesAndNewlines)
        if s.isEmpty
            || platformSubtitles.contains(s) {
            return ""
        }
        let src = source.trimmingCharacters(
            in: .whitespacesAndNewlines)
        return s.caseInsensitiveCompare(src)
            == .orderedSame ? "" : s
    }

    /// 解析落定决策（hydrate 失败不清既有
    /// meta）：新题可用认新 meta；新拉失败/
    /// 占位而既有题可用恒保既有 ready；既有
    /// meta 在位但题不可用保 meta 判 error
    /// （重试面、封面/来源不丢）；无既有才清。
    enum ResolveOutcome: Equatable {
        case readyNew
        case keepExisting
        case errorKeepExisting
        case errorClear
    }

    static func resolveOutcome(
        newTitle: String?,
        existingTitle: String?,
        hasExistingMeta: Bool) -> ResolveOutcome {
        if let newTitle, isUsableTitle(newTitle) {
            return .readyNew
        }
        if let existingTitle,
           isUsableTitle(existingTitle) {
            return .keepExisting
        }
        return hasExistingMeta
            ? .errorKeepExisting : .errorClear
    }

    /// meta 开放合并：新字段透传登记、未知键
    /// 不丢；新值空串/NSNull 恒不覆盖既有同
    /// 键（新拉缺封面不抹旧封面）。
    static func mergedMeta(
        existing: [String: Any]?,
        new: [String: Any]) -> [String: Any] {
        var m = existing ?? [:]
        for (k, v) in new {
            if v is NSNull { continue }
            if let s = v as? String,
               s.trimmingCharacters(
                   in: .whitespacesAndNewlines)
                   .isEmpty {
                continue
            }
            m[k] = v
        }
        return m
    }
}

// ── 卡片面型派生（补丁债偿还批二 A-2）─────────
// 音乐/链接卡与附件的「当前呈现哪张面」此前在
// 拾起面整链复制一份判别（旧 musicLiftFace /
// attachmentLiftFace 与呈现分支同判据手写同步，
// audit_patch_debt A-2）：呈现一改、拾起框半径
// 即静默漂移（圆角三处漂移有真机前科）。本派
// 生为唯一判别点：呈现分发（BlockRow）、呈现
// 本体（CardBlockView / AttachmentBlockView）
// 与拾起面半径三方共消费同一 CardFace 值，判
// 别序即呈现有效序（行分发先于卡视图本体）：
//   musicCard+input 胶囊（行分发 MusicPillView）
//   → fileId 文件行 → loading 骨架（音乐恒、
//   链接须无可用标题）→ 音乐 error 卡（须有
//   URL、占位标题同认）→ 有可用标题内容卡 →
//   链接无可用标题 err 卡 → 音乐 URL 胶囊 →
//   音乐空态
//   胶囊；attachment 独立序：单图面（node.image
//   且恰一文件）→ 空态纯文本（零文件）→ 文件行。
// 收口时坐实的两处旧拾起漂移（呈现为真源、拾
// 起向呈现对齐，呈现行为本身不变）：
// · 音乐尾支（无 fileId/标题/URL、status 非
//   input/loading，含 error 而 URL 为空者）呈
//   现为空态胶囊（pill 面），旧拾起派生却返回
//   0（无面）——拾起框与真面不符。
// · 音乐 input 态与 fileId 并存、及 fileId 卡
//   挂 image 旗的拾起旧序（fileId 先行且套用
//   附件单图判）与呈现有效序不符（input 由行
//   分发先行截走、卡 fileId 恒走文件行面）。
// 本派生只对 musicCard / link-card / attachment
// 三型有定义；其余块型的面由类型令牌直给（拾
// 起面 switch 的类型支），不经此派生。

struct CardFaceInput {
    var type: String
    var status: String
    var url: String
    var title: String
    var hasFileId: Bool
    var nodeImage: Bool
    /// 文件数（AttachmentBlockView.files 同口
    /// 径：items 中带 fileId 者计数、无 items
    /// 时 attrs.fileId 兜底一件）。
    var fileCount: Int
}

enum CardFace: Equatable {
    case inputPill
    case fileRow
    case skeleton
    case errorCard
    case readyCard
    case errCard
    case urlPill
    case emptyPill
    case singleImage
    case plainNote

    /// 拾起框面半径令牌（符号量；与 Radius 的
    /// 数值绑定在 MomentApp 侧的 liftRadius 扩
    /// 展单点，本文件不引 UI 量）。
    enum RadiusToken: Equatable {
        case pill
        case cardL
        case attachmentFile
    }

    var radiusToken: RadiusToken {
        switch self {
        case .inputPill, .urlPill, .emptyPill:
            return .pill
        case .skeleton, .errorCard, .readyCard,
             .errCard, .singleImage:
            return .cardL
        case .fileRow, .plainNote:
            return .attachmentFile
        }
    }

    static func derive(_ i: CardFaceInput) -> CardFace {
        if i.type == "attachment" {
            if i.nodeImage && i.fileCount == 1 {
                return .singleImage
            }
            return i.fileCount == 0 ? .plainNote : .fileRow
        }
        let isMusic = i.type == "musicCard"
        if isMusic && i.status == "input" {
            return .inputPill
        }
        if i.hasFileId { return .fileRow }
        // 可用标题认注册表占位判据：占位题恒不
        // 成 ready 面（存量假 ready 打开即落
        // error/err 面待 hydrate 补拉）。
        let usableTitle =
            CardPlatform.isUsableTitle(i.title)
        // link-card loading 骨架对称（cardLayout
        // 一期；旧形态只音乐有骨架、链接 loading
        // 与 error 同落 errCard 面不可分辨）：链接
        // 无可用标题 loading 认骨架；链接有可用
        // 标题的 hydrate 刷新恒保 ready 面不闪
        // 骨架（审计精化，feat 无条件骨架不取）。
        if i.status == "loading"
            && (isMusic || !usableTitle) {
            return .skeleton
        }
        if isMusic
            && (i.status == "error"
                || CardPlatform.isPlaceholderTitle(
                    i.title))
            && !i.url.isEmpty {
            return .errorCard
        }
        if usableTitle { return .readyCard }
        if !isMusic { return .errCard }
        if !i.url.isEmpty { return .urlPill }
        return .emptyPill
    }
}

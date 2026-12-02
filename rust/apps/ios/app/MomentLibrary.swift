// 数据层（上帝文件拆分 B12 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。BlockState + MemoItem +
// BootMode + Library（库门面：加载/持久化/种子/
// 备份导入导出/只读模式/启动判定）整段迁出。本段
// 为全仓消费面最广的数据层，同模块引用恒等、
// 段哈希为等价据。
import Foundation
import SwiftUI
import UIKit

// ── 块状态：包着原始节点字典，编辑只改 text/checked ──
final class BlockState: ObservableObject, Identifiable {
    let id: String
    var node: [String: Any]
    @Published var text: String
    @Published var checked: Bool
    /// 行盒高（单点口径，fix_drag_pickup_quote_face
    /// 定案）：BlockRow 行盒 GeometryReader 全块型
    /// 无条件喂入——含行竖向 padding 与块内非文
    /// 构件（标题顶距/提示标题行）的整槽高。全仓
    /// 消费方同此口径：拖拽 pitch 累加（commitDrag/
    /// dragShift 的 height + 6）、菜单层贴面定位
    /// （frameMinY + height + 8）、liftScale 纵轴
    /// 输入、UITest rowFrame。旧双喂（文本块由
    /// UITextView 内容高喂入）令含 padding 块型
    /// （quote/callout/codeBlock/heading）整列少
    /// 算 padding 量、face==row 断言逐值差 20，
    /// 已废。
    @Published var height: CGFloat = 24
    /// UITextView 内容高（仅 BlockTextView.
    /// sizeThatFits 自守卫记录：同签名重复量测的
    /// 写抑制判据）：不喂 height——内容高 ≠ 行盒
    /// 高（差 = 行 padding + 非文构件），混喂即
    /// 上条双喂回潮。
    var contentH: CGFloat = 0
    /// 块顶在 editorScroll 坐标中的位置（斜杠面板锚定
    /// 用；非 Published——滚动每帧变化不触发重演算，
    /// 面板打开时读当前值）。
    var frameMinY: CGFloat = 0
    /// 行实测宽（非 Published；拾起双轴缩放的宽度基
    /// 准，与 height 同路由 GeometryReader 回报）。
    var rowW: CGFloat = 0
    /// 块左缘在 editorScroll 坐标中的位置（面板横向
    /// 锚栏用；independent 右栏为该栏自身空间坐标）。
    var frameMinX: CGFloat = 0
    /// 卡面量测通道（U2 地基，矩阵 §6.1）：卡面在
    /// editorScroll 坐标中的帧（minX/minY/W/H）与
    /// 面半径派生回读。回报分工：行级面块型（面 ≡
    /// 行槽）由 BlockRow 行盒 GeometryReader 与
    /// frameMinX 同点回报；image/gallery 的面在行
    /// 内分支（内缩后卡槽）由分支面 GeometryReader
    /// 回报。非 Published（量测面不触发重演算，与
    /// frameMinX 同口径）。未回报判据：faceW == 0
    /// （帧未到）；faceRadius 哨兵：−2 = 未回报、
    /// −1 = 面在子视图（image/gallery，半径在子视
    /// 图 LiftFrame 调用点、无行级单值）、0 = 无面
    /// （纯文本行）、>0 = 面半径派生值。探针据哨兵
    /// 回 surface_missing 语义，不拿旧值充数。
    var faceMinX: CGFloat = 0
    var faceMinY: CGFloat = 0
    var faceW: CGFloat = 0
    var faceH: CGFloat = 0
    var faceRadius: CGFloat = -2
    @Published var nodeVersion = 0
    /// 图文块「编辑」信号（长按菜单 → ImgTextBlockView 开
    /// 全文编辑面板）。
    @Published var imgTextEditSignal = 0
    /// MD 预览缓存（按源码文本键，文本变即失效）：分类
    /// 标识与解析树（core 同一解析器产物）。
    var mdCacheText: String?
    var mdCacheKind = "none"
    var mdCacheBlocks: [Any] = []
    /// R10：空解析结果也是有效缓存（此前以数组非空兼
    /// 任命中判定，空结果每次重解析）。
    var mdCacheDone = false
    /// 缓存失效单点（fix_md_cache_stale）：解析树与
    /// 完成标记必须同点作废。不变量：mdCacheDone
    /// == true ⟹ mdCacheBlocks 是 mdCacheText 的解
    /// 析树。只清树不复位 done，后继 mdBlocks 会把
    /// 空树当有效缓存命中返回、预览恒落原文兜底。
    /// 一切失效只许经此函数，不许散点直写两字段。
    func invalidateMdCache() {
        mdCacheBlocks = []
        mdCacheDone = false
    }
    let originalText: String

    var type: String { node["type"] as? String ?? "paragraph" }
    var isText: Bool {
        type == "paragraph" || type == "heading" || type == "todo"
            || type == "quote" || type == "callout"
            || type == "codeBlock"
    }
    var isList: Bool {
        type == "bulleted-list" || type == "numbered-list"
    }
    /// 列表块的子项状态（list-item 节点逐个成状态）。
    var itemStates: [BlockState] = []
    /// 列表项内的嵌套列表（list-item 的子列表块）。
    var nestedList: BlockState?
    static func isListNode(_ n: [String: Any]) -> Bool {
        let t = n["type"] as? String ?? ""
        return t == "bulleted-list" || t == "numbered-list"
    }
    /// 结构原子性（卡片防误触机制的分类单点，
    /// impl_card_guard_unify）：合并/选中面按原子块
    /// 对待——非文本块恒是；文本块中仅卡片机制成员
    /// （cardMenuTypes，当前为 codeBlock：源码态字
    /// 面内容、结构溶解即内容损毁）入列。纯文本流
    /// 块（段落/标题/待办/引用/提示与列表项）不入：
    /// 跨块合并即其编辑模型本身。isText 回答「内容
    /// 可否打字编辑」，本谓词回答「结构可否被键盘
    /// 合并/溶解」，两问分立、勿混用。
    var isStructuralAtomic: Bool {
        !isText || EditorModel.cardMenuTypes.contains(type)
    }
    var fileId: String? {
        (node["attrs"] as? [String: Any])?["fileId"] as? String
    }
    /// 卡片面型（补丁债偿还批二 A-2）：判别收口
    /// CardFace.derive 单点（MomentBlockKind），
    /// 本适配只按呈现侧口径喂字段——status/url/
    /// title 取 node 顶层与 meta（CardBlockView
    /// 同源读法）、fileCount 与 AttachmentBlock
    /// View.files 同口径（items 中带 fileId 者
    /// 计数、无 items 时 attrs.fileId 兜底一
    /// 件）。呈现分发/本与拾起面三方共消费。
    var cardFace: CardFace {
        let attrs = node["attrs"] as? [String: Any]
        var fileCount = 0
        if let items = attrs?["items"]
            as? [[String: Any]] {
            fileCount = items.filter {
                ($0["fileId"] as? String) != nil
            }.count
        } else if fileId != nil {
            fileCount = 1
        }
        return CardFace.derive(CardFaceInput(
            type: type,
            status: node["status"] as? String ?? "",
            url: node["url"] as? String ?? "",
            title: (node["meta"] as? [String: Any])?[
                "title"] as? String ?? "",
            hasFileId: fileId != nil,
            nodeImage: (node["image"] as? Bool) == true,
            fileCount: fileCount))
    }
    var imageURL: String? {
        let attrs = node["attrs"] as? [String: Any]
        return attrs?["url"] as? String ?? attrs?["src"] as? String
    }
    var level: Int {
        (node["attrs"] as? [String: Any])?["level"] as? Int ?? 2
    }

    var calloutVariant: String {
        var v = node["calloutType"] as? String
        if v == nil,
           let attrs = node["attrs"] as? [String: Any] {
            v = attrs["calloutType"] as? String
        }
        let l = (v ?? "note").lowercased()
        return ["note", "warning", "tip", "important",
                "caution"].contains(l) ? l : "note"
    }
    var calloutTitle: String {
        switch calloutVariant {
        case "tip": return Lang.t("callout.tip")
        case "warning": return Lang.t("callout.warning")
        case "important": return Lang.t("callout.important")
        case "caution": return Lang.t("callout.caution")
        default: return Lang.t("callout.note")
        }
    }
    var calloutIcon: String {
        switch calloutVariant {
        case "tip": return Icons.lightbulbFill
        case "warning": return Icons.exclamationmarkTriangleFill
        case "important": return Icons.exclamationmarkCircleFill
        case "caution": return Icons.exclamationmarkOctagonFill
        default: return Icons.infoCircleFill
        }
    }
    var calloutAccent: Color { T.calloutAccent(calloutVariant) }
    var calloutBg: Color { T.calloutBg(calloutVariant) }

    init(node: [String: Any]) {
        self.node = node
        id = node["id"] as? String ?? UUID().uuidString
        let kids = node["children"] as? [[String: Any]] ?? []
        let joined = kids.compactMap {
            $0["text"] as? String
        }.joined()
        // 图文卡文本在 node.text/caption（core 口径），不在
        // children——读错源会让 Web 导入的图文卡显示为空。
        let ty = node["type"] as? String ?? ""
        if ty == "imgTextCard" || ty == "imageTextRow",
           let t = (node["text"] as? String)
            ?? (node["caption"] as? String) {
            text = t
            originalText = t
        } else {
            text = joined
            originalText = joined
        }
        runs = Self.runsFrom(children: kids)
        let attrs = node["attrs"] as? [String: Any]
        checked = attrs?["checked"] as? Bool ?? false
        if type == "heading" { height = 34 }
        // 列表结构：子项逐个成状态；列表项的 runs 只取
        // 行内子节点（嵌套列表单独成 nestedList 状态）。
        if isList {
            itemStates = kids.map { BlockState(node: $0) }
        } else if type == "list-item" {
            // runs/joined 天然只含行内子节点（嵌套列表节点
            // 无 text 键、非 link 型，解析时已跳过）。
            if let nested = kids.first(
                where: { Self.isListNode($0) }) {
                nestedList = BlockState(node: nested)
            }
        }
    }

    // 行内标记段：children 的文本节点序列（bool 标记键
    // bold/italic/underline/strikethrough/code）。link 子
    // 节点拍平成带下划线的文本段——未改动时走原样保留，
    // 改动后链接 url 丢失（已知口径差）。
    var runs: [[String: Any]] = []

    static func runsFrom(children: [[String: Any]])
        -> [[String: Any]] {
        var out: [[String: Any]] = []
        for c in children {
            if let t = c["text"] as? String {
                out.append(c)
            } else if c["type"] as? String == "link" {
                let lattrs = c["attrs"] as? [String: Any]
                let url = lattrs?["url"] as? String ?? ""
                let kids = c["children"] as? [[String: Any]] ?? []
                for k in kids {
                    if let t = k["text"] as? String {
                        var r = k
                        r["text"] = t
                        r["underline"] = true
                        r["_link"] = url
                        out.append(r)
                    }
                }
            }
        }
        return out
    }

    func flushedNode() -> [String: Any] {
        var n = node
        if isList {
            n["children"] = itemStates.map {
                $0.flushedNode()
            }
            return n
        }
        if type == "list-item" {
            let kids = node["children"] as? [[String: Any]]
                ?? []
            let inline = kids.filter {
                !Self.isListNode($0)
            }
            let original = Self.runsFrom(children: inline)
            var out: [[String: Any]] = Self.runsEqual(
                runs, original)
                ? inline : Self.childrenFrom(runs: runs)
            if let nl = nestedList {
                out.append(nl.flushedNode())
            } else if let orig = kids.first(
                where: { Self.isListNode($0) }) {
                out.append(orig)
            }
            n["children"] = out
            return n
        }
        guard isText else { return n }
        let original = Self.runsFrom(
            children: node["children"] as? [[String: Any]] ?? [])
        let runsChanged = !Self.runsEqual(runs, original)
        if runsChanged {
            n["children"] = Self.childrenFrom(runs: runs)
        }
        if type == "todo" {
            var attrs = n["attrs"] as? [String: Any] ?? [:]
            attrs["checked"] = checked
            n["attrs"] = attrs
        }
        return n
    }

    static func runsEqual(_ a: [[String: Any]],
                          _ b: [[String: Any]]) -> Bool {
        guard a.count == b.count else { return false }
        let keys = ["text", "bold", "italic", "underline",
                    "strikethrough", "code"]
        for i in a.indices {
            for k in keys {
                let av = a[i][k], bv = b[i][k]
                if k == "text" {
                    if (av as? String) != (bv as? String) {
                        return false
                    }
                } else if (av as? Bool ?? false)
                            != (bv as? Bool ?? false) {
                    return false
                }
            }
            if (a[i]["_link"] as? String)
                != (b[i]["_link"] as? String) {
                return false
            }
        }
        return true
    }

    /// runs → 模型 children：连续同 _link 段重组为 link
    /// 节点（attrs.url），其余段直出（剥 _link 私有键）。
    static func childrenFrom(runs: [[String: Any]])
        -> [[String: Any]] {
        var out: [[String: Any]] = []
        var i = 0
        while i < runs.count {
            let url = runs[i]["_link"] as? String
            if let url, !url.isEmpty {
                var kids: [[String: Any]] = []
                while i < runs.count
                        && (runs[i]["_link"] as? String) == url {
                    var r = runs[i]
                    r.removeValue(forKey: "_link")
                    kids.append(r)
                    i += 1
                }
                out.append([
                    "id": "l-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": "link",
                    "attrs": ["url": url],
                    "children": kids,
                ])
            } else {
                var r = runs[i]
                r.removeValue(forKey: "_link")
                out.append(r)
                i += 1
            }
        }
        return out
    }
}

struct MemoItem: Identifiable {
    let id: String
    var title: String
    var pinned: Bool
    var createdAt: String
    var updatedAt: String
    var blocks: [BlockState]
    /// 原始备忘 JSON 全量：persist 时以此为底覆写已知键，
    /// bgColor/layout 等未建模字段原样带回（防编辑丢字段）。
    var raw: [String: Any] = [:]

    var bgColor: String? { raw["bgColor"] as? String }

    /// 背景图引用（feat_bg_image_option）：raw
    /// `bgImage` = `{"fileId": …}` 形态（fileId
    /// 键使 core 普查覆盖、与 core BgImageRef 同
    /// 形）；呈现优先级（图 > 色 > 默认）派生在
    /// 编辑页背景合成单点，本读面只取引用。
    var bgImageFileId: String? {
        (raw["bgImage"] as? [String: Any])?["fileId"]
            as? String
    }

    /// 待删标记（epoch 毫秒，Web deletedAt 键）：
    /// 在 = 处于回收页内（feat_recycle_bin 两态
    /// 模型）。
    var deletedAtMs: Int64? {
        (raw["deletedAt"] as? NSNumber)?.int64Value
    }

    var snippet: String {
        blocks.first(where: { $0.isText && !$0.text.isEmpty })?.text
            ?? ""
    }
    var updatedDate: Date { Clock.parseISO(updatedAt) ?? Date() }
    var createdDate: Date { Clock.parseISO(createdAt) ?? Date() }
}

/// 启动模式（S2）：判定在 Library.init 同步完成，
/// 根 ZStack 按此分流——.safe 时先渲染 RescueView、
/// 不构建 ListView（拆 0.9.43 式确定性启动死循环）。
enum BootMode: Equatable {
    case normal
    /// source: "streak"（连续未完成）| "ops"（热更
    /// 新指令 forceSafeMode，S13）| "bridge"（桥
    /// 布防一次性标记，M2 §7.3 接线批）| "watchdog"
    /// （看门狗浮条入口，S8）| "manual"（Diag 页手
    /// 动入口，救援完整性批——注记补齐，原注记漏
    /// 记 watchdog 一值已与代码漂移）。
    case safe(streak: Int, step: String, source: String)
}

// ── 库门面 ──────────────────────────────────────────
final class Library: ObservableObject {
    @Published var memos: [MemoItem] = []
    /// 落盘态账本（fix_persist_premutation_leak）：
    /// 每篇最后落盘 doc 的单一真值源，直读面与写
    /// 失败回滚共用（本体见 MomentPersistedLedger
    /// .swift）。记账点：publishMirror 全量对齐 /
    /// persist 成功记新账 / 定删成功摘账。
    let persistedLedger = PersistedLedger()
    @Published var timing = "启动中…"
    /// 命中集以 Set 持有（audit_perf_data_20261130
    /// F1）：消费面只有成员判定（visibleMemos 过
    /// 滤）与计数/相等比较，无序消费——旧 [String]
    /// 令 visibleMemos 每次求值付 O(N×命中数) 线
    /// 性 contains（B-8）。有序结果仍由 compute-
    /// SearchHits 以 [String] 产出（桥口径不变），
    /// 本字段在赋值点转 Set。
    @Published var searchHits: Set<String>? = nil
    /// 搜索命中集失效账（P3）：searchQuery 记最
    /// 近一次 search 的查询串（沉到 Library，收
    /// 口重算的前提）；searchHitsVersion 记命中
    /// 集算出时的 memosVersion。两者与 searchHits
    /// 在 search 内三同步（空查询同清），版本不等
    /// 即陈旧——由 refreshSearchHitsIfStale 在
    /// touchMemos 的版本 bump 后单点重算替换；
    /// 不得置 nil 失效（会塌搜索态呈现且与视图
    /// 侧 query 失同步）。
    var searchQuery: String?
    var searchHitsVersion: Int = -1
    @Published var loadFailed = false
    /// 冷启加载已收尾（成功或失败均置位；开屏消散与
    /// 就绪判定用，retryLoad 成功路径亦经 load 收口）。
    @Published var didLoad = false
    /// 启动模式（S2）：init 内判定前移的结果，根
    /// ZStack 按此分流（.safe 先渲染 RescueView）。
    @Published var bootMode: BootMode = .normal
    /// 本次启动判定实际消费的 OPS 指令集快照：
    /// 启动判定入口落点（判定与消费同
    /// 一份），桥 ops_get_effective 的 bootApplied
    /// 层回读源——与 fetch 后更新的 current 严格
    /// 区分（三层回读口径，方案 §6.5）。
    private(set) var bootAppliedOps = OpsDirectiveSet()
    /// 判定留痕：上次启动停步与连续未完成次数（判
    /// 定后值），RescueView 状态区消费。
    @Published var prevLaunchStep: String = ""
    @Published var prevLaunchStreak: Int = 0
    /// 判定留痕（LCH-02 根治批）：prevLaunchStreak
    /// 的锚步——判定点与上两字段同点赋值，救援页
    /// streak 行附带呈现（F2 呈现销账面）。
    @Published var prevLaunchStreakStep: String = ""
    /// streak == 1 时本次正常启动成功后提示一次
    /// （notice.launch_once），判定点只置标、load
    /// 成功后兑现（防与隔离 notice 互踩：空才写）。
    var launchOnceNoticePending = false

    var bootIsSafe: Bool {
        if case .safe = bootMode { return true }
        return false
    }

    /// 库是否已打开（RescueView 的 ZIP 置灰判据；
    /// 只读句柄 R2 落地后只读态亦为 true）。
    var isDbOpen: Bool { lib != nil }

    /// 库打开模式（S4，R2）：只读态经门面拒写层
    /// 拦全部写路径（writeBlocked），呈现走只读横
    /// 幅；退出只读唯一路径 = 回安全模式页点「尝试
    /// 正常启动」（prepareNormalStart 复位）。
    enum OpenMode: Equatable {
        case none, readWrite, readOnly, readOnlyCopy
    }
    @Published var openMode: OpenMode = .none
    var isReadOnly: Bool {
        openMode == .readOnly || openMode == .readOnlyCopy
    }
    /// 进只读前的安全模式来源（横幅「进入救援」
    /// 回页时原样恢复 bootMode 的 safe 上下文）。
    private var rescueReturnSource = "streak"
    /// 看门狗（S8，R3）：冷启 12 秒未 didLoad 时置
    /// 真出救援浮条；didLoad 变真自动撤（根视图
    /// onChange 调 dismissWatchdog）。
    @Published var watchdogFired = false
    private var watchdogWork: DispatchWorkItem?
    /// 两段式复查项与代际（fix_image_first_
    /// entry_flash）：首响只记 pending、宽限后
    /// 复查仍未 didLoad 才正式响；代际令重布
    /// 防/取消后的旧项自弃（与图片代际闸同式）。
    private var watchdogRecheckWork: DispatchWorkItem?
    private var watchdogGen = 0
    /// 看门狗阈值单一定义点（S8，与 Web 救援层
    /// 12 秒口径对齐）。
    static let watchdogSeconds: Double = 12
    /// 两段式宽限（同上批）：挂起回前台的逾期
    /// 响与加载完成同窗（真机实证 250ms 级）—
    /// 2 秒足够真挂死与假阳性分流、浮条至多
    /// 迟响 2 秒。
    static let watchdogGraceSeconds: Double = 2
    /// 待删集 = 回收集（feat_recycle_bin，用户
    /// 2026-11-30 裁定两态模型）：id → (备忘, 删
    /// 除时刻 epoch 毫秒)。软删打标落盘 + 登记进
    /// 集即完成，持久保留、无到期、无自动真删；
    /// 杀进程重开按落盘标记再水化全量登记。集是
    /// 回收页列表、设置行计数、桥 pending 计数三
    /// 面的同源单点。旧窗模型（每篇各自 8 秒到期
    /// 真删 + 单槽前身）整套退役，见
    /// MomentPendingDeletion.swift 头注。
    @Published var pendingDeletions:
        [String: (item: MemoItem, atMs: Int64)] = [:]

    /// 撤销 toast 呈现面（同裁定）：纯反馈 + 快
    /// 捷撤销——在屏期间点撤销走
    /// restorePendingDeletion（与回收页恢复同一
    /// 核心操作）；到时只是 toast 退场、零状态
    /// 迁移。呈现 id 独立于待删集：集是持久状
    /// 态、toast 是瞬时呈现，混同即旧窗模型「在
    /// 册即在屏」的耦合来源。
    @Published var undoToastId: String?
    var undoToastWork: DispatchWorkItem?
    /// toast 待呈现调度（fix_delete_crash_0981
    /// 呈现段重构）：呈现请求先落待呈现 work、
    /// 下一主拍才真置 undoToastId——软删的模型
    /// 变更（摘行/登记）与 toast 插入分属两个更
    /// 新周期，List 行阵 diff 不再与 toast 插入
    /// 同周期叠加（定因见该报告）。token 是呈
    /// 现轮次：新请求/收起都递增，过期闭包自弃。
    var undoToastPresentWork:
        DispatchWorkItem?
    var undoToastPresentToken = 0
    /// 待呈现目标 id（fix_cover_fid_follow）：
    /// 呈现请求落记、真呈现（置 undoToastId）
    /// 时清——收起判据据此覆盖「已 arm 未呈
    /// 现」窗：旧判据只认 undoToastId，同拍
    /// 「软删 → 定删/恢复」（内部清扫路径）下
    /// 定删先行、检查落空，下一拍 toast 照弹
    /// 且撤销已死（0.9.98/0.9.99 首启各一
    /// 次）。收起一律经 dismissUndoToast
    /// (ifTargeting:) 单点判此二态。
    var undoToastPendingId: String?

    /// 撤销条绑定面：最近一篇待删（toast 撤销
    /// 动作与桥旧口径的目标派生）。派生经待删核
    /// 心（fix_consecutive_delete_crash）：同值
    /// 时刻按 id 定序，不随字典迭代序漂移。
    var pendingDeletion: MemoItem? {
        guard let id = PendingDeletionCore.latestId(
            in: pendingDeletions.mapValues { $0.atMs })
        else { return nil }
        return pendingDeletions[id]?.item
    }

    /// toast 在屏时长（纯呈现量，沿旧窗 8 秒的
    /// 视觉节奏；与任何删除语义无关——到时不触
    /// 发任何状态迁移）。
    static let undoToastMs: Int64 = 8_000

    static func epochMs() -> Int64 {
        Int64(Date().timeIntervalSince1970 * 1000)
    }
    var lib: MomentLibrary?
    var firstFrameMs: Int?

    /// 首帧渲染时刻量测（ListView 探针调用）：与哨
    /// 兵「首帧」步痕（load 收尾面包屑）是两个口径，
    /// 区分见 load() 内步痕处注记（§5.1 b）。
    func markFirstFrame() {
        if firstFrameMs == nil { firstFrameMs = Clock.ms() }
    }

    var storeDir: String {
        let d = FileManager.default.urls(
            for: .applicationSupportDirectory, in: .userDomainMask
        )[0].appendingPathComponent("library").path
        try? FileManager.default.createDirectory(
            atPath: d, withIntermediateDirectories: true)
        return d
    }

    // ── 启动守卫（批 B + S1/S2 加密前移）──
    // 哨兵落 diag 域文件直写（LaunchSentinelStore）；
    // 判定在 init 同步执行（S2 前移——旧判定点埋在
    // load() 内、由 ListView.onAppear 触发，ListView
    // 构建不出来时判定根本不执行、提示永远看不到，
    // 是 0.9.43 确定性启动死循环的一环）。load 开始
    // 逐步落面包屑，成功收尾推进「会话中」不清标记
    // （G2 全会话口径）；打开库失败属已留痕的已知
    // 失败，清标记不计入连续次数。
    var mirrorPublishGeneration = 0
    static let stagedFirstCount = 48
    var memosVersion = 0
    var manifestVersion = 0
    var createTraceActive = false
    var createTraceListPasses = 0
    var createTraceListMs = 0
    var createTraceAvatarMs = -1
    var createTrace:
        (id: String, start: CFAbsoluteTime,
         end: CFAbsoluteTime)?
    @Published var attachmentNames: [String: String] = [:]
    @Published var attachmentTypes: [String: String] = [:]
    @Published var notice = ""
    var lastExportError: String?
    let backupQueue = DispatchQueue(
        label: "moment.backup", qos: .userInitiated)
    var pickedImportName: String?
    @Published var avatarCache: [String: String] = [:]
    var avatarLoadsInFlight: Set<String> = []
    var haystackCacheVersion: Int = -1
    var haystackCache: [String: String] = [:]
    var searchIndexVersion: Int = -1
    var searchIndexUnigram: [Character: Set<String>] = [:]
    var searchIndexBigram: [String: Set<String>] = [:]
    var searchNarrowVersion: Int = -1
    var searchNarrowNeedle: String = ""
    var searchNarrowResult: Set<String> = []
    var lastSearchPath:
        (ftsMs: Double, scanMs: Double, candidates: Int)
        = (0, 0, 0)
    init() {
        // Clock 原点锚定（fix_image_first_entry_
        // flash）：Clock.t0 是惰性静态、首触才起
        // 算——无人触碰时 SMOKE/SPLASH 的「进程
        // 起算」ms 整体漂移（0.9.75 真机实证：
        // 首触迟至回前台排队窗才发生，「数据
        // 98ms」与墙钟 20 秒静默并存、误导判
        // 读）。Library 是 App 最早构造的单例
        // 之一，init 首行触碰即锚、口径回归注
        // 释自述（SplashHost 相位行「进程起算」）。
        _ = Clock.ms()
        judgePreviousLaunch()
        writeBootSnapshot()
        // 看门狗 arm 前移至此（救援完整性批，P2-2）：
        // 原 arm 只在 load() 起点、load() 由 ListView
        // .onAppear 触发——根视图构建期挂死时看门狗
        // 从未 arm、救援浮条永不出。init 末尾恒 arm
        // 使其独立于任何视图出现；load() 起点保留调
        // 用只作续期（armWatchdog 自带取消旧项）。
        armWatchdog()
        // MCP 桥启动接线（M1）：异步派发出 init 同
        // 步链（守 0.9.43 单例 init 纪律）；安全模
        // 式下亦启动——桥分发器转受限形态，
        // rescue_status 仍可回读。
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            BridgeCoordinator.shared.start(library: self)
        }
    }

    func launchMark(_ step: String) {
        // 读-改-写经哨兵串行 update（救援完整性批，
        // §5.2 c：无锁 RMW 交错可致步名回退/丢失）。
        if !LaunchSentinelStore.update({ s in
            s.busy = true
            s.step = step
        }) {
            // 留痕层自身失效也要留痕（S1）。
            DiagLog.shared.logOnce(
                "sentinel-write", .warn,
                "LAUNCH sentinel write failed")
        }
    }

    /// reload 内步点专用：只在哨兵处于加载态（未置
    /// 或加载步）时记——会话中触发的 reload（导入换
    /// 库）不得把步从「会话中」倒退回加载步，否则前
    /// 台死亡会被误判成启动死亡。
    func loadStepMark(_ step: String) {
        let s = LaunchSentinelStore.load()
        if s.busy && !LaunchStep.isLoadStep(s.step) {
            return
        }
        launchMark(step)
    }

    func launchDone() {
        // G2 全会话哨兵：加载完成不清标记，步骤推进
        // 到「会话中」——前台使用中进程终止（崩溃/
        // 被杀）时下次启动能留痕；正常退后台由
        // launchSuspend 清除，不误报。streak 与锚步
        // 一并清零（LCH-02 根治批：成功收尾 = 证据
        // 链断开，锚不残留）。
        LaunchSentinelStore.update {
            $0.streak = 0
            $0.streakStep = ""
        }
        launchMark(LaunchStep.session)
    }

    /// 场景标记（首页/编辑页/救援页出现时更新哨兵
    /// 步骤，崩溃留痕能定位到场景）。哨兵未置时不动。
    static func markScene(_ scene: String) {
        LaunchSentinelStore.update { s in
            guard s.busy else { return }
            s.step = scene
        }
    }

    /// 正常退后台：清哨兵（不算未收尾）。清标前
    /// 先把当前步名记为墓碑（LCH-02 根治批 F3，
    /// 与 launchResume 成保存/恢复对）：加载未完
    /// 即挂起、其后被后台回收时，下次判定凭墓碑
    /// 留痕（只记 warn、不计数，G2「退后台不误
    /// 报」守恒）；会话中挂起的墓碑为非加载步、
    /// 判定不消费、无痕。
    static func launchSuspend() {
        LaunchSentinelStore.update { s in
            s.suspendedStep = s.step
            s.busy = false
        }
    }

    /// 从后台回前台：续上哨兵（若已清）。步名恢
    /// 复挂起前步（LCH-02 根治批 F4）：加载中挂
    /// 起恢复回原加载步，在途 load 的步痕自然接
    /// 续、不再被伪造为「会话中」错分；无墓碑时
    /// 沿用「会话中」。恢复后清墓碑。
    static func launchResume() {
        LaunchSentinelStore.update { s in
            if !s.busy {
                s.busy = true
                s.step = s.suspendedStep.isEmpty
                    ? LaunchStep.session : s.suspendedStep
                s.suspendedStep = ""
            }
        }
    }

    func launchFailed() {
        LaunchSentinelStore.update { $0.busy = false }
    }

    /// S6：救援动作跨启动留痕（RescueView 各动作调
    /// 用）：写哨兵 lastRescueAction，下次启动 LAUNCH
    /// 行尾附 lastRescue=。R3 起同步给快照环打标
    /// （S5 折行面：下次启动 RESCUE log 行的来源）。
    static func recordRescueAction(_ action: String) {
        LaunchSentinelStore.update { s in
            s.lastRescueAction = action
            s.lastRescueAt = Date().timeIntervalSince1970
        }
        RescueLogStore.markAction(action)
    }

    /// 状态快照环记账（S5，R3；init 内判定后调）：
    /// 先折上次启动快照上的救援动作标（有动作才记
    /// RESCUE log 行，纯快照静默——对位 Web W8），
    /// 再追加本次启动的判定点快照（计数面开库后由
    /// load 成功段 updateLatest 补写）。只读文件元
    /// 数据，不开库。
    private func writeBootSnapshot() {
        let drained = RescueLogStore.drainActionMarks()
        if !drained.actions.isEmpty {
            let last = drained.snap
            let desc = last.map {
                "mode=\($0.bootMode) db=\($0.dbBytes) "
                + "memos="
                + ($0.memoCount.map(String.init) ?? "-")
            } ?? "-"
            DiagLog.shared.log(.info,
                "RESCUE log actions="
                + drained.actions.joined(separator: ",")
                + " lastSnap=\(desc)")
        }
        DiagLog.shared.loadIfNeeded()
        let fm = FileManager.default
        let dbPath = storeDir + "/moment.db"
        let dbBytes = ((try? fm.attributesOfItem(
            atPath: dbPath))?[.size] as? NSNumber)?
            .int64Value ?? -1
        let fsAttrs = try? fm.attributesOfFileSystem(
            forPath: NSHomeDirectory())
        let diskFree = (fsAttrs?[.systemFreeSize]
            as? NSNumber)?.int64Value ?? -1
        let info = Bundle.main.infoDictionary
        let ver = (info?["CFBundleShortVersionString"]
            as? String ?? "?")
            + " (" + (info?["CFBundleVersion"]
                      as? String ?? "?") + ")"
        var mode = "normal"
        if case .safe = bootMode { mode = "safe" }
        RescueLogStore.append(RescueSnapshot(
            ts: Date().timeIntervalSince1970,
            appVersion: ver,
            systemVersion: ProcessInfo.processInfo
                .operatingSystemVersionString,
            prevStep: prevLaunchStep,
            streak: prevLaunchStreak,
            streakStep: prevLaunchStreakStep,
            bootMode: mode,
            dbBytes: dbBytes,
            diagToday: DiagLog.shared.today.count,
            diagArchives: DiagLog.shared.archives.count,
            diskFreeBytes: diskFree))
    }

    // ── 只读门面（S4，R2）──────────────────────
    // 只读态全部写入口首行经此拦截：记 READONLY
    // 行（同 kind 进程内只记一行）+ notice 告知，
    // 返回 true = 已拦截、调用方立即收手。写入口
    // 全集：persist / persistDeletionMark /
    // softRemove / restorePendingDeletion /
    // undoDeletion / commitPendingDeletion
    // （kind=persist|delete）、种子（seed）、
    // putAttachment / setAvatar（attach）、导入
    // （import）。reload 再水化只登记不写，不经
    // 此（feat_recycle_bin：两态模型无启动真
    // 删，只读态同登记进回收集）。
    func writeBlocked(_ kind: String) -> Bool {
        guard isReadOnly else { return false }
        DiagLog.shared.logOnce(
            "readonly-block-\(kind)", .warn,
            "READONLY write-blocked kind=\(kind)")
        let text = Lang.t("rescue.readonly_write_blocked")
        if Thread.isMainThread {
            notice = text
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.notice = text
            }
        }
        return true
    }

    /// 只读态编辑入口守卫（救援完整性批，P2-5 用
    /// 户裁定落码）：UI 进编辑页的两条漏斗
    /// （ListView 的 openMemo / createAndOpen）在只
    /// 读态首行经此拦截——记行 + notice（文案与只
    /// 读横幅同源 rescue.readonly_banner），返回
    /// true = 已拦截、入口立即收手。消除「能进编
    /// 辑页打字、persist 时才被 writeBlocked 拦下、
    /// 编辑成果当场丢失」；门面拒写仍是最终兜底。
    func readonlyEntryBlocked(_ kind: String) -> Bool {
        guard isReadOnly else { return false }
        DiagLog.shared.logOnce(
            "readonly-entry-\(kind)", .warn,
            "READONLY entry-blocked kind=\(kind)")
        let text = Lang.t("rescue.readonly_banner")
        if Thread.isMainThread {
            notice = text
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.notice = text
            }
        }
        return true
    }

    /// 只读打开资料库（S4；RescueView 动作 3 调
    /// 用，动作记行在 RescueView 侧）：先直开只读
    /// 句柄，失败回退副本模式——db 三件套拷到 tmp
    /// 救援目录后以可写方式打开副本、门面按只读
    /// 对待（源库零触碰、副本可弃）。成功后进
    /// ListView 只读态（bootMode 切 .normal），退
    /// 出唯一路径 = 横幅回安全模式页点正常启动。
    func enterReadOnly() -> Bool {
        if case .safe(_, _, let source) = bootMode {
            rescueReturnSource = source
        }
        if openMode == .readOnlyCopy {
            removeReadOnlyCopyDir()
        }
        let dbPath = storeDir + "/moment.db"
        do {
            let ro = try MomentLibrary.openReadonly(
                path: dbPath)
            lib = ro
            openMode = .readOnly
            try reload(lib: ro)
            finishEnterReadOnly(mode: "direct")
            return true
        } catch {
            DiagLog.shared.log(.warn,
                "RESCUE readonly direct failed: \(error)")
        }
        do {
            let dir = readOnlyCopyDir()
            let fm = FileManager.default
            try? fm.removeItem(atPath: dir)
            try fm.createDirectory(
                atPath: dir, withIntermediateDirectories: true)
            for suffix in ["", "-wal", "-shm"] {
                let src = dbPath + suffix
                if fm.fileExists(atPath: src) {
                    try fm.copyItem(
                        atPath: src,
                        toPath: dir + "/moment.db" + suffix)
                }
            }
            let cp = try MomentLibrary.open(
                path: dir + "/moment.db")
            lib = cp
            openMode = .readOnlyCopy
            try reload(lib: cp)
            finishEnterReadOnly(mode: "copy")
            return true
        } catch {
            DiagLog.shared.log(.error,
                "RESCUE readonly open fail err=\(error)")
            lib = nil
            openMode = .none
            return false
        }
    }

    private func finishEnterReadOnly(mode: String) {
        didLoad = true
        DiagLog.shared.log(.info,
            "RESCUE readonly open ok mode=\(mode)")
        DiagLog.shared.log(.info, "RESCUE exit to=readonly")
        bootMode = .normal
    }

    /// 只读副本目录名单点（救援完整性批）：救援页
    /// 清缓存须按此名跳过该目录（P2-4），名字只许
    /// 在此定义、消费方引用常量不散写字面。
    static let readOnlyCopyDirName = "moment-rescue-ro"

    /// 只读副本目录（tmp 域；退出/重进时可删）。
    private func readOnlyCopyDir() -> String {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(
                Self.readOnlyCopyDirName).path
    }

    private func removeReadOnlyCopyDir() {
        try? FileManager.default.removeItem(
            atPath: readOnlyCopyDir())
    }

    /// 横幅「进入救援」：回安全模式页（只读句柄
    /// 保留打开——救援页 ZIP 动作可继续用它导
    /// 出；正常启动时由 prepareNormalStart 复位）。
    func exitReadOnlyToRescue() {
        bootMode = .safe(streak: prevLaunchStreak,
                         step: prevLaunchStep,
                         source: rescueReturnSource)
    }

    /// 尝试正常启动前复位（RescueView.tryNormal
    /// 调用）：只读句柄关停、副本清掉、列表与待删
    /// 集清空——ListView 重建后 onAppear 以空列表
    /// 触发常规 load()。非只读态无操作。
    func prepareNormalStart() {
        guard isReadOnly else { return }
        if openMode == .readOnlyCopy {
            removeReadOnlyCopyDir()
        }
        lib = nil
        openMode = .none
        didLoad = false
        dismissUndoToast()
        pendingDeletions.removeAll()
        memos = []
        touchMemos()
    }

    // ── 看门狗（S8，R3）────────────────────────
    // 只管「活着但挂住」：Library.init 末尾恒 arm
    // （救援完整性批前移，P2-2——独立于任何视图出
    // 现，根视图构建期挂死亦有覆盖）、load() 起点
    // 调用只作续期（armWatchdog 自带取消旧项）；
    // didLoad（成功/失败两路）即取消；进程已死由
    // S2 哨兵在下次启动管。OPS 可点名禁用本步（热
    // 修面：浮条自身异常时远程关停，步名
    // OpsStep.watchdog 已在 MomentOps 登记）。
    func armWatchdog() {
        watchdogWork?.cancel()
        watchdogWork = nil
        watchdogRecheckWork?.cancel()
        watchdogRecheckWork = nil
        watchdogGen += 1
        let gen = watchdogGen
        guard !bootIsSafe else { return }
        if OpsDirectives.cached().isDisabled(
            OpsStep.watchdog) {
            DiagLog.shared.logOnce(
                "ops-skip-watchdog", .info,
                "OPS skip step=" + OpsStep.watchdog)
            return
        }
        let work = DispatchWorkItem { [weak self] in
            guard let self, !self.didLoad,
                  !self.bootIsSafe,
                  gen == self.watchdogGen else { return }
            let step = LaunchSentinelStore.load().step
            // 两段式（fix_image_first_entry_
            // flash）：首响只记 pending + 宽限复
            // 查——进程被系统挂起（后台启动/启
            // 动即切后台）时墙钟期限在挂起中流
            // 逝、回前台排队首拍即「逾期」，而加
            // 载随即数百 ms 内走完（0.9.75 真机
            // 实证：逾期响与 SEED/BOOT/SMOKE 同
            // 在回前台 250ms 窗内）——直接置位
            // 出浮条是假阳性。真前台挂死在宽限
            // 后仍未 didLoad、复查才正式响
            // （fired 行格式不变）；前台计时另
            // 由 scenePhase 钩子停/续（见
            // watchdogSceneSuspended/Resumed）。
            DiagLog.shared.log(.warn,
                "RESCUE watchdog pending step="
                + (step.isEmpty ? "-" : step))
            let recheck = DispatchWorkItem {
                [weak self] in
                guard let self, !self.didLoad,
                      !self.bootIsSafe,
                      gen == self.watchdogGen
                else { return }
                let step2 = LaunchSentinelStore
                    .load().step
                DiagLog.shared.log(.error,
                    "RESCUE watchdog fired step="
                    + (step2.isEmpty ? "-" : step2))
                self.watchdogFired = true
            }
            self.watchdogRecheckWork = recheck
            DispatchQueue.main.asyncAfter(
                deadline: .now()
                    + Self.watchdogGraceSeconds,
                execute: recheck)
        }
        watchdogWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + Self.watchdogSeconds,
            execute: work)
    }

    func cancelWatchdog() {
        watchdogWork?.cancel()
        watchdogWork = nil
        watchdogRecheckWork?.cancel()
        watchdogRecheckWork = nil
    }

    /// 看门狗前台计时（fix_image_first_entry_
    /// flash）：退后台取消待响——挂起期墙钟流
    /// 逝不计入「前台挂死」窗；回前台未 didLoad
    /// 时重布防满窗。与 launchSuspend/launch-
    /// Resume 同点调用（根视图 scenePhase）。
    /// 已 fired 的浮条自撤仍走 dismissWatchdog
    /// 旧路、本钩子不碰。
    func watchdogSceneSuspended() {
        watchdogWork?.cancel()
        watchdogWork = nil
        watchdogRecheckWork?.cancel()
        watchdogRecheckWork = nil
        watchdogGen += 1
    }

    func watchdogSceneResumed() {
        guard !didLoad, !bootIsSafe else { return }
        armWatchdog()
    }

    /// 应用晚到就绪（didLoad 变真）时浮条自撤
    /// （根视图 onChange 调用，对位 Web 轮询自撤）。
    func dismissWatchdog() {
        if watchdogFired { watchdogFired = false }
    }

    /// 浮条「进入救援」：切安全模式页（来源标
    /// watchdog，RESCUE enter 行在此补记——判定点
    /// 的同名行只覆盖启动判定来源）。
    func enterRescueFromWatchdog() {
        watchdogFired = false
        let step = LaunchSentinelStore.load().step
        bootMode = .safe(streak: prevLaunchStreak,
                         step: step,
                         source: "watchdog")
        DiagLog.shared.log(.error,
            "RESCUE enter streak=\(prevLaunchStreak) "
            + "step=\(step.isEmpty ? "-" : step) "
            + "src=watchdog")
    }

    /// 手动进入救援（救援完整性批，P2-3）：Diag 页
    /// 入口调用——正常模式的手动通道，与 Web
    /// ?rescue=1 等价（App 能跑但劣化时用户可达救
    /// 援页，不必等 streak 攒满）。机制与看门狗入
    /// 口同：直接切 bootMode、根分流即时呈现
    /// RescueView；不写哨兵、不动数据。RESCUE
    /// enter 行在此补记（src=manual）。
    func enterRescueManually() {
        let step = LaunchSentinelStore.load().step
        bootMode = .safe(streak: prevLaunchStreak,
                         step: step,
                         source: "manual")
        DiagLog.shared.log(.error,
            "RESCUE enter streak=\(prevLaunchStreak) "
            + "step=\(step.isEmpty ? "-" : step) "
            + "src=manual")
    }

    /// 上次启动判定（S2，init 内同步执行）：停在加
    /// 载步 = 启动期死亡，streak 按锚步落盘（LCH-02
    /// 根治批：同一步复现才递增、异步换锚重计）；
    /// ≥2 进安全模式、≥3 沿用 notice、==1 本次成功
    /// 后提示一次。停在会话/场景/首帧步 = 前台终
    /// 止，warn 留痕不计数、永不触发安全模式。
    /// busy 已清但墓碑停在加载步 = 加载未完即挂起
    /// 后被回收，只留痕不计数（同批 F3）。判定同时读热更
    /// 新指令缓存（S13）：forceSafeMode 在位直接进
    /// 安全模式（来源标 ops）。第三路读桥布防一次
    /// 性标记（M2 §7.3）：判定点无条件消费恰一次，
    /// 前两路未定 safe 时由它定源（来源标
    /// bridge）。三路互不覆盖、任一成立即 safe。
    /// LAUNCH 行在此记（行文沿旧格式 + 附
    /// lastRescue）。
    private func judgePreviousLaunch() {
        bootAppliedOps = OpsDirectives.cached()
        // 桥运维命令合并（M3c，方案 §6.2b 消费
        // 点前移）：启动判定读合并指令（源头缓
        // 存 ∪ 未到期桥命令，合并单点在
        // BridgeOpsCommandStore.merged，只能收
        // 紧）；在位即记消费账 + LAUNCH 摘要行
        // （与 lastRescue 并列可查）。命令文件
        // 已在本地时断网照样生效，无网络依赖。
        if let bcmd = BridgeOpsCommandStore
            .noteAppliedAtLaunch() {
            bootAppliedOps = BridgeOpsCommandStore
                .merged(bootAppliedOps, bcmd)
            DiagLog.shared.log(.info,
                "LAUNCH bridgeOps=\(bcmd.commandId)")
        }
        var s = LaunchSentinelStore.load()
        if s.busy {
            let prevStep = s.step.isEmpty ? "?" : s.step
            let rescueSuffix = s.lastRescueAction.isEmpty
                ? "" : " lastRescue=\(s.lastRescueAction)"
            if LaunchStep.isLoadStep(prevStep) {
                // streak 同一步锚定（LCH-02 根治批
                // F1）：计数语义是「同一步确定性死
                // 亡循环」，故同一步复现才递增；停
                // 步与锚步不同 = 换锚重计为 1，旧锚
                // 证据作废——跨步散射的外部终止
                // （强杀/jetsam 各一）不再合并凑满
                // 阈值。落盘经串行 update（救援完整
                // 性批，§5.2 c；判定在 init 同步段、
                // 无并发写者，此处与全批同口径）。
                let sameStep = prevStep == s.streakStep
                let newStreak = sameStep
                    ? s.streak + 1 : 1
                LaunchSentinelStore.update {
                    $0.streak = newStreak
                    $0.streakStep = prevStep
                }
                prevLaunchStep = prevStep
                prevLaunchStreak = newStreak
                prevLaunchStreakStep = prevStep
                DiagLog.shared.log(.error,
                    "LAUNCH 上次启动未完成（停在步骤："
                    + "\(prevStep)），"
                    + (sameStep
                        ? "同一步连续第 \(newStreak) 次"
                        : "锚步变更、本步第 1 次")
                    + rescueSuffix
                    + "（注：同一步内强杀/系统回收与"
                    + "崩溃不可分，平台事实）")
                if newStreak >= 3 {
                    notice = Lang.tf(
                        "notice.launch_streak",
                        ["n": "\(newStreak)"])
                }
                if newStreak == 1 {
                    launchOnceNoticePending = true
                }
                if newStreak >= 2 {
                    bootMode = .safe(streak: newStreak,
                                     step: prevStep,
                                     source: "streak")
                }
            } else {
                DiagLog.shared.log(.warn,
                    "LAUNCH 上次会话未正常收尾（停在："
                    + "\(prevStep)），疑似前台崩溃或被系统终止"
                    + rescueSuffix)
            }
        } else if !s.suspendedStep.isEmpty,
                  LaunchStep.isLoadStep(s.suspendedStep) {
            // 墓碑留痕（LCH-02 根治批 F3）：上次加
            // 载未完即退后台、其后未回前台收尾
            // （挂起后被系统回收或直接冷启）——只
            // 记 warn 留痕并清墓碑，不计数、不定
            // bootMode：后台回收不是死亡证据（升
            // 级计数会反向制造误报面）。busy 在位
            // 时不走此支（resume 已清墓碑或已被
            // launchMark 链覆盖，防重复记行）。
            DiagLog.shared.log(.warn,
                "LAUNCH 上次加载未完成即退后台（停在："
                + "\(s.suspendedStep)），其后未回前台收尾"
                + "——后台回收不计数")
            LaunchSentinelStore.update {
                $0.suspendedStep = ""
            }
        }
        if bootMode == .normal,
           bootAppliedOps.forceSafeMode {
            bootMode = .safe(streak: prevLaunchStreak,
                             step: prevLaunchStep,
                             source: "ops")
        }
        // 第三路（桥布防，M2 §7.3 接线批）：diag
        // 域一次性标记——判定点无条件消费恰一次
        // （take 取走即清、随后转审计留痕），防
        // 「布防→进安全→尝试正常→下次启动被旧标
        // 记拽回」的循环布防；仅当前两路未定
        // safe 时由布防定源，已 safe 时只消费不
        // 改源（效果已达、标记不跨启动残留）。
        // 与 OPS forceSafeMode 分工：源头指令持
        // 续型（每启必读、改源头才放松），桥布防
        // 一次型（消费即清），互不覆盖。
        if let arm = BridgeSafeModeArmStore.take() {
            let applied = bootMode == .normal
            if applied {
                bootMode = .safe(
                    streak: prevLaunchStreak,
                    step: prevLaunchStep,
                    source: "bridge")
            }
            let auditOk = BridgeSafeModeArmStore
                .recordAudit(arm, applied: applied)
            DiagLog.shared.log(.info,
                "RESCUE arm consumed id="
                + "\(arm.commandId) applied="
                + (applied ? "1" : "0"))
            DiagLog.shared.log(.info,
                "RESCUE arm cleared id="
                + "\(arm.commandId) audit="
                + (auditOk ? "1" : "0"))
        }
        if case .safe(let n, let step, let source)
            = bootMode {
            DiagLog.shared.log(.error,
                "RESCUE enter streak=\(n) "
                + "step=\(step.isEmpty ? "-" : step) "
                + "src=\(source)")
        }
    }

    static let seedMemos: [String] = [
        """
        {"id":"guide","title":"使用指南","pinned":true,
         "createdAt":"2026-11-30T00:00:00.000Z",
         "updatedAt":"2026-11-30T00:00:00.000Z",
         "doc":[
          {"id":"g1","type":"heading","attrs":{"level":2},
           "children":[{"text":"欢迎来到此刻"}]},
          {"id":"g2","type":"paragraph",
           "children":[{"text":"这篇指南可以边看边试，下面的操作都能直接在本篇上练，试完删掉也没关系。所有修改自动保存，数据只存在这台设备上。"}]},
          {"id":"g3","type":"heading","attrs":{"level":2},
           "children":[{"text":"写字与排版"}]},
          {"id":"g4","type":"todo","attrs":{"checked":false},
           "children":[{"text":"试一试：点开任意一篇，用拼音打一行字"}]},
          {"id":"g5","type":"paragraph",
           "children":[{"text":"在空段落输入 / ，可以插入标题、待办、图片、音乐卡片等各种块；长按任意一块约半秒把它拾起，拖到目标位置放下即可排序。正在编辑的块长按是选择文字，不会拾起。"}]},
          {"id":"g6","type":"heading","attrs":{"level":2},
           "children":[{"text":"撤销与重做"}]},
          {"id":"g7","type":"paragraph",
           "children":[{"text":"三指左右滑动可以撤销和重做，三指点按会呼出顶部的快捷条（撤销、剪切、复制、粘贴、重做）；重做后光标会回到文字末尾。"}]},
          {"id":"g8","type":"heading","attrs":{"level":2},
           "children":[{"text":"图片与卡片"}]},
          {"id":"g9","type":"paragraph",
           "children":[{"text":"给卡片添加图片，要先长按卡片进入编辑态，再点按添加（防误触）；空卡片上会提示「长按编辑添加」。点开图片进入图片页，双击或双指捏合可以缩放查看，GIF 会自动播放。"}]},
          {"id":"g10","type":"heading","attrs":{"level":2},
           "children":[{"text":"删除与回收页"}]},
          {"id":"g11","type":"paragraph",
           "children":[{"text":"删掉的笔记先进回收页（设置 → 回收页），不会马上消失：可以恢复，确认不要了再彻底删除，彻底删除会连同不再被任何笔记引用的附件一起回收。刚删完时点屏幕底部提示里的「撤销」，也能立刻找回。"}]},
          {"id":"g12","type":"paragraph",
           "children":[{"text":"在回收页点右上角的编辑按钮进入多选，可以勾选多篇一起恢复或彻底删除，也可以用左上角的全选一次全勾上。"}]},
          {"id":"g13","type":"heading","attrs":{"level":2},
           "children":[{"text":"首页与设置"}]},
          {"id":"g14","type":"todo","attrs":{"checked":false},
           "children":[{"text":"试一试：长按首页头像，给自己换一张头像"}]},
          {"id":"g15","type":"paragraph",
           "children":[{"text":"首页按日期分组，点顶部的搜索胶囊可以按标题和正文搜索。设置里可以调文字大小（默认跟随系统，也可以在 App 内选档）和语言；到「备份」里导出 ZIP，换设备时导入即可恢复。宽屏下打开编辑页菜单里的双栏开关，左右两栏可以各自独立编辑和滚动。"}]}]}
        """,
    ]
    // 种子集改判（2026-12-02 用户裁定）：《第一篇
    // 备忘》（welcome）退出种子集，基础种子只余
    // guide；全集 = guide + demo 5 条 = 6 篇，与
    // Web sample_data_at 同集。存量库中已有的
    // welcome 篇是普通备忘、不动（非空零播种）。

    /// 原版示例 5 条的一次性补入标记。键名沿革：旧形
    /// 态存 UserDefaults（与 Web 侧 localStorage 同
    /// 名键、各存各的）——设备级标记与库分家，导入
    /// 换库后与新库语义错位（导入空库冷启被首灌、
    /// 旧库欠账旗漏进导入库等）。现行居所 = 库内
    /// meta（同名键，经 FFI getMeta/setMeta），与库
    /// 同生共死、随导入 swap 同事务收口（storage
    /// swap_library）；UserDefaults 同名键仅作收编
    /// 来源（adoptSeedMarkers 过户后退役）。判定单
    /// 点 = seedMarker(_:lib:)（fix_demo_backfill_
    /// after_import）。触发改判注（2026-12-02）：
    /// 播种触发已改判为「记录数为零即播」（见 load
    /// 首灌支），本标记不再作播种门控——只余收口
    /// 记账与 swap 同事务收口面（[208] 机制不变）；
    /// 当年「导入空库冷启被首灌」自本裁起为预期行
    /// 为（空库即播种），非缺陷。
    static let demoBackfillKey = "moment_seed_demo_backfill_v1"

    /// 首灌未竟旗（audit_full_20261129 E-6）：空库
    /// 播种逐篇容错后仍有失败时落此旗记账。与
    /// demoBackfillKey 分工——标记表「播种已收
    /// 口」，此旗表「首灌欠账未清」，SEED gate 决
    /// 策行逐趟呈报。修复面改判（2026-12-02）：
    /// 原全量修复支（backfillAllSeeds）已随「非空
    /// 零播种」退役，本旗不再触发任何插入——部分
    /// 落盘的库即非空、保持原样；全败仍空库时下
    /// 次启动整集重播（与旗无关）。居所同 demo
    /// BackfillKey（库内 meta，旧 UserDefaults 键
    /// 收编过户）。
    static let seedIncompleteKey = "moment_seed_incomplete_v1"

    /// 种子标记判定（库内 meta 为准）：meta 在位即
    /// 按其值判；meta 缺失时回退读旧 UserDefaults
    /// 标记——收编未落前的兜底（只读句柄期 adopt 写
    /// 不进时，判定仍以旧标记为准、不误补不误灌）。
    static func seedMarker(
        _ key: String, lib: MomentLibrary
    ) -> Bool {
        if let v = (try? lib.getMeta(key: key)) ?? nil {
            return v == "1"
        }
        return UserDefaults.standard.bool(forKey: key)
    }

    /// 旧设备标记收编：库内 meta 缺失而 UserDefaults
    /// 标记在位 → 把结论写进本库 meta 并退役旧键。
    /// 三键逐个过；写入失败即停（下次启动重试，已迁
    /// 的键 meta 在位、不重复）。只在可写态调用
    /// （load 在写阻断时跳过、判定走 seedMarker 兜
    /// 底读）。
    static func adoptSeedMarkers(lib: MomentLibrary) {
        for key in [demoBackfillKey, seedIncompleteKey,
                    guideRefreshKey] {
            let inMeta = (try? lib.getMeta(key: key)) ?? nil
            if inMeta != nil { continue }
            guard UserDefaults.standard.bool(forKey: key)
            else { continue }
            do {
                try lib.setMeta(key: key, value: "1")
                UserDefaults.standard.removeObject(
                    forKey: key)
            } catch {
                DiagLog.shared.log(.error,
                    "SEED marker adopt failed: \(error)")
                return
            }
        }
    }

    /// 落库内种子标记（收编后旧键若仍在位一并退役）。
    static func setSeedMarker(
        _ key: String, lib: MomentLibrary
    ) {
        try? lib.setMeta(key: key, value: "1")
        if UserDefaults.standard.object(forKey: key)
            != nil {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }

    /// 清库内种子标记（欠账旗专用；旧键同清）。
    static func clearSeedMarker(
        _ key: String, lib: MomentLibrary
    ) {
        try? lib.removeMeta(key: key)
        if UserDefaults.standard.object(forKey: key)
            != nil {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }

    /// 基础种子（现行仅 guide）的 id 集：自种子
    /// JSON 本体解析，与 seedMemos 同源、防两处手
    /// 写 id 漂移。
    static var baseSeedIds: [String] {
        seedMemos.compactMap { json in
            guard let d = json.data(using: .utf8),
                  let o = try? JSONSerialization
                    .jsonObject(with: d),
                  let dict = o as? [String: Any]
            else { return nil }
            return dict["id"] as? String
        }
    }

    /// 原版示例 5 条的 id 集（demo-memos.js
    /// buildBuiltinMemos 固定 id，与 Web 种子集同源）。
    static let demoSeedIds: [String] = [
        "demo_exhibit", "demo_home", "demo_tools",
        "demo_book", "demo_music",
    ]

    /// 原版示例 5 条（2026-11-29 用户指示补齐）：原生
    /// 种子集此前只有 guide/welcome 两篇（阶段 2 首版
    /// 欢迎集，welcome 已于 2026-12-02 退出种子集），
    /// demo 5 条只在 Web 种子集里。本函数按
    /// 写入时刻生成：时间戳相对偏移 0/−1/−3/−7/−14
    /// 天（与原版及 Web sample_data_at 同分布，created
    /// 与 updated 同刻）；内容逐字以原版 demo-memos.js
    /// 为准，块 id 与 Web 种子集同名（de/dh/dt/db/dm）。
    /// demo_home 原版 pinned=true，但种子置顶只留
    /// guide（2026-11-25 pin-guide 定案，与 Web 现行
    /// 种子同口径），此处恒 false、不推翻定案。
    /// 高亮沿现行模型口径：字面 == 住在文本里（core
    /// split_highlight 渲染时切 <mark>），与 Web 种子
    /// de2 逐字一致。musicCard 的 meta 恒 null、status
    /// 恒 loading（现行模型等价编码，url 逐字保留）。
    static func demoSeedMemos(now: Date) -> [String] {
        let day: TimeInterval = 86_400
        func ts(_ back: Double) -> String {
            Clock.iso(now.addingTimeInterval(-back * day))
        }
        let t0 = ts(0), t1 = ts(1), t3 = ts(3),
            t7 = ts(7), t14 = ts(14)
        return [
            """
            {"id":"demo_exhibit","title":"周末看展记录","pinned":false,
             "createdAt":"\(t0)","updatedAt":"\(t0)",
             "doc":[
              {"id":"de1","type":"paragraph",
               "children":[{"text":"今天去了 UCCA 的「非物质再现」展。光线透过亚克力板投射在墙上的影子会随着人的移动变化，站久了会忘记时间。"}]},
              {"id":"de2","type":"paragraph",
               "children":[{"text":"想起上周看的书里那句话：==所谓的边界，只是我们还没习惯的过渡带=="}]},
              {"id":"de3","type":"heading","attrs":{"level":2},
               "children":[{"text":"实用信息"}]},
              {"id":"de4","type":"paragraph",
               "children":[{"text":"地址：798 艺术区 UCCA。票价 100 元。"}]}]}
            """,
            """
            {"id":"demo_home","title":"装修踩坑清单","pinned":false,
             "createdAt":"\(t1)","updatedAt":"\(t1)",
             "doc":[
              {"id":"dh1","type":"todo","attrs":{"checked":true},
               "children":[{"text":"厨房插座至少留 6 个，台面要带开关"}]},
              {"id":"dh2","type":"todo","attrs":{"checked":true},
               "children":[{"text":"卫生间防水刷到 1.8m，闭水试验做满 48h"}]},
              {"id":"dh3","type":"todo","attrs":{"checked":false},
               "children":[{"text":"地板和瓷砖之间用极窄收边条，不要过门石"}]},
              {"id":"dh4","type":"todo","attrs":{"checked":false},
               "children":[{"text":"衣柜做到顶，不要成品柜，顶部积灰严重"}]}]}
            """,
            """
            {"id":"demo_tools","title":"好用的工具网站","pinned":false,
             "createdAt":"\(t3)","updatedAt":"\(t3)",
             "doc":[
              {"id":"dt1","type":"paragraph",
               "children":[{"text":"几个日常高频用到的小工具，免费无广告。"}]},
              {"id":"dt2","type":"paragraph",
               "children":[{"text":"Excalidraw — 画架构图和流程图最顺手的白板。"}]},
              {"id":"dt3","type":"paragraph",
               "children":[{"text":"Carbon — 把代码生成漂亮的分享图，支持 20+ 主题。"}]}]}
            """,
            """
            {"id":"demo_book","title":"读书笔记｜设计的觉醒","pinned":false,
             "createdAt":"\(t7)","updatedAt":"\(t7)",
             "doc":[
              {"id":"db1","type":"paragraph",
               "children":[{"text":"田中一光的随笔集，断断续续读了一个月。"}]},
              {"id":"db2","type":"paragraph",
               "children":[{"text":"「设计不是一种技能，而是捕捉事物本质的感觉和洞察力。」"}]},
              {"id":"db3","type":"paragraph",
               "children":[{"text":"「整理、排布、思考——设计的本质就是这三件事的循环。」"}]}]}
            """,
            """
            {"id":"demo_music","title":"最近在听的歌","pinned":false,
             "createdAt":"\(t14)","updatedAt":"\(t14)",
             "doc":[
              {"id":"dm1","type":"heading","attrs":{"level":2},
               "children":[{"text":"上周循环最多的几首"}]},
              {"id":"dm2","type":"paragraph",
               "children":[{"text":"She Her Her Hers — Arrows — 吉他前奏一响整个人都松下来了。适合下雨天窝在沙发上单曲循环。"}]},
              {"id":"dm3","type":"musicCard",
               "url":"https://c6.y.qq.com/base/fcgi-bin/u?__=1RE7gOYaMZgO",
               "meta":null,"status":"loading"},
              {"id":"dm4","type":"paragraph",
               "children":[{"text":"陶喆 — 月亮代表谁的心 — 晚上十一点半的地铁上听到这首歌，老歌新唱居然听出了不一样的味道。原来有些旋律不管过多少年都不会过期。"}]},
              {"id":"dm5","type":"musicCard",
               "url":"https://music.apple.com/cn/album/%E6%9C%88%E4%BA%AE%E4%BB%A3%E8%A1%A8%E8%B0%81%E7%9A%84%E5%BF%83/914664926?i=914664941",
               "meta":null,"status":"loading"},
              {"id":"dm6","type":"paragraph",
               "children":[{"text":"黑裙子 — Our Own Summer — 前奏的鼓点一出来就感觉回到了某个无所事事的夏天傍晚，风吹在脸上是热的，但心里是凉的。"}]},
              {"id":"dm7","type":"musicCard",
               "url":"https://163cn.tv/7ceoWN8",
               "meta":null,"status":"loading"},
              {"id":"dm8","type":"paragraph",
               "children":[{"text":"落日飞车 — My Jinji — 适合晚上开车听，吉他音色软软的，像夏天的风从车窗缝里吹进来。"}]},
              {"id":"dm9","type":"musicCard",
               "url":"https://open.spotify.com/track/7npPPrZEDmeHMk6mxvIeFa?si=zp0-QuSsTBWvhaGVKVUfjg",
               "meta":null,"status":"loading"}]}
            """,
        ]
    }

    /// 使用指南刷新一次性标记（feat_guide_refresh）：
    /// 在 = 本库指南刷新已收口（首灌自带现行版同落、
    /// 存量刷新执行后落；失败不落、下次启动重试）。
    /// 居所同 demoBackfillKey（库内 meta，旧
    /// UserDefaults 键收编过户；fix_demo_backfill_
    /// after_import）。
    static let guideRefreshKey = "moment_guide_refresh_v1"

    // GUIDE-REFRESH-PURE-BEGIN（verify [161] GR161-1
    // 表驱动抽段面：本段只许 Foundation 依赖——判
    // 据常量与纯函数，禁引 Clock/DiagLog/FFI）
    /// 旧版指南种子整篇 JSON（2026-11-26 阶段 2 首
    /// 版文案）：刷新判据的参照系，只读、永不播种。
    static let legacyGuideSeedJson: String = """
        {"id":"guide","title":"使用指南","pinned":true,
         "createdAt":"2026-11-26T00:00:00.000Z",
         "updatedAt":"2026-11-26T00:00:00.000Z",
         "doc":[
          {"id":"g1","type":"heading","attrs":{"level":2},
           "children":[{"text":"欢迎来到此刻（原生版）"}]},
          {"id":"g2","type":"paragraph",
           "children":[{"text":"这是原生阶段 2 首版：数据存在 Rust Core 的 SQLite 库里，与 Web 版同一套格式，ZIP 可互通（导入导出在后续轮）。"}]},
          {"id":"g3","type":"todo","attrs":{"checked":true},
           "children":[{"text":"列表：日期分组、搜索、下拉外手势都已接"}]},
          {"id":"g4","type":"todo","attrs":{"checked":false},
           "children":[{"text":"编辑页：点开任意一篇，试拼音组字与长按拖块排序"}]},
          {"id":"g5","type":"paragraph",
           "children":[{"text":"图片、附件等非文本块本版先只读占位，后续轮补齐。"}]}]}
        """

    /// 种子篇 JSON → doc 值（判据取数单点）。
    static func seedDocValue(in memoJson: String) -> Any? {
        guard let d = memoJson.data(using: .utf8),
              let o = try? JSONSerialization
                .jsonObject(with: d),
              let dict = o as? [String: Any]
        else { return nil }
        return dict["doc"]
    }

    /// 规范 JSON 字节：键排序序列化（与桥 docHash
    /// 同口径——键序无关的逐值等价面；core 回读的
    /// 键序漂移不影响判定）。
    static func canonicalJSONData(_ value: Any) -> Data? {
        try? JSONSerialization.data(
            withJSONObject: value, options: [.sortedKeys])
    }

    /// 指南刷新判定（纯函数）：present=false（缺篇
    /// 或待删中）→ "absent"；doc 与旧种子规范等价
    /// （未被改过）→ "refreshed"；与现行种子规范等
    /// 价 → "current"（首灌未竟修复支补入现行版等
    /// 防御态，无动作）；其余（用户改过）→
    /// "skipped-edited"。
    static func guideRefreshVerdict(
        present: Bool, doc: Any?,
        legacyDoc: Any?, currentDoc: Any?
    ) -> String {
        guard present, let doc = doc,
              let canon = canonicalJSONData(doc)
        else { return "absent" }
        if let legacyDoc,
           canon == canonicalJSONData(legacyDoc) {
            return "refreshed"
        }
        if let currentDoc,
           canon == canonicalJSONData(currentDoc) {
            return "current"
        }
        return "skipped-edited"
    }
    // GUIDE-REFRESH-PURE-END

    /// 现行种子 guide 的 doc 值（自 seedMemos 同源
    /// 解析，与 baseSeedIds 同法、防两处手写漂移）。
    static func currentGuideDocValue() -> Any? {
        for (id, json) in zip(Self.baseSeedIds,
                              Self.seedMemos) where id == "guide" {
            return Self.seedDocValue(in: json)
        }
        return nil
    }

    /// 使用指南一次性刷新执行面（feat_guide_refresh）：
    /// 判定走 guideRefreshVerdict 纯函数；仅
    /// refreshed 动手——以库内 raw 为底只换 doc 与
    /// updatedAt（id/title/pinned/createdAt 及未建模
    /// 字段逐字不动，persistDeletionMark 同形；
    /// updatedAt 取 Clock.isoNow 与 persist 同口径）。
    /// 待删中的 guide 与缺篇同判 absent（删掉绝不
    /// 复活、绝不触碰）。三态各落一行 Diag；解析/
    /// 序列化/落盘失败抛错（E-7 口径：调用方不落标
    /// 记、下次启动重试）。
    static func refreshGuideSeed(
        lib: MomentLibrary
    ) throws {
        guard let (items, _) = Self.parseStrict(
            try lib.listMemosJson()) else {
            throw NSError(
                domain: "MomentLibrary", code: 7,
                userInfo: [NSLocalizedDescriptionKey:
                    "guide refresh aborted: "
                    + "memo list parse failed"])
        }
        let item = items.first { $0.id == "guide" }
        // 待删中（在回收页里）与缺篇同等：用户已表
        // 态删篇，刷新绝不触碰。
        let live = item.flatMap {
            $0.deletedAtMs == nil ? $0 : nil
        }
        let legacyDoc = Self.seedDocValue(
            in: Self.legacyGuideSeedJson)
        let currentDoc = Self.currentGuideDocValue()
        let verdict = Self.guideRefreshVerdict(
            present: live != nil,
            doc: live?.raw["doc"],
            legacyDoc: legacyDoc,
            currentDoc: currentDoc)
        if verdict == "refreshed", let item = live,
           let newDoc = currentDoc {
            var memo = item.raw
            memo["id"] = item.id
            memo["doc"] = newDoc
            memo["updatedAt"] = Clock.isoNow()
            guard let data = try? JSONSerialization
                    .data(withJSONObject: memo),
                  let s = String(data: data,
                                 encoding: .utf8)
            else {
                throw NSError(
                    domain: "MomentLibrary", code: 7,
                    userInfo: [NSLocalizedDescriptionKey:
                        "guide refresh serialize failed"])
            }
            try lib.upsertMemoJson(json: s)
        }
        DiagLog.shared.log(.info,
            "SEED guide refresh state=\(verdict)")
    }
}

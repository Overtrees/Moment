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
    private(set) var searchQuery: String?
    private(set) var searchHitsVersion: Int = -1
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
    private var launchOnceNoticePending = false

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
    private var undoToastWork: DispatchWorkItem?
    /// toast 待呈现调度（fix_delete_crash_0981
    /// 呈现段重构）：呈现请求先落待呈现 work、
    /// 下一主拍才真置 undoToastId——软删的模型
    /// 变更（摘行/登记）与 toast 插入分属两个更
    /// 新周期，List 行阵 diff 不再与 toast 插入
    /// 同周期叠加（定因见该报告）。token 是呈
    /// 现轮次：新请求/收起都递增，过期闭包自弃。
    private var undoToastPresentWork:
        DispatchWorkItem?
    private var undoToastPresentToken = 0
    /// 待呈现目标 id（fix_cover_fid_follow）：
    /// 呈现请求落记、真呈现（置 undoToastId）
    /// 时清——收起判据据此覆盖「已 arm 未呈
    /// 现」窗：旧判据只认 undoToastId，同拍
    /// 「软删 → 定删/恢复」（内部清扫路径）下
    /// 定删先行、检查落空，下一拍 toast 照弹
    /// 且撤销已死（0.9.98/0.9.99 首启各一
    /// 次）。收起一律经 dismissUndoToast
    /// (ifTargeting:) 单点判此二态。
    private var undoToastPendingId: String?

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
    private var lib: MomentLibrary?
    private var firstFrameMs: Int?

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

    private func launchMark(_ step: String) {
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
    private func loadStepMark(_ step: String) {
        let s = LaunchSentinelStore.load()
        if s.busy && !LaunchStep.isLoadStep(s.step) {
            return
        }
        launchMark(step)
    }

    private func launchDone() {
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

    private func launchFailed() {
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
    private func writeBlocked(_ kind: String) -> Bool {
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
    private func armWatchdog() {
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

    private func cancelWatchdog() {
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

    func load() {
        // 只读态守卫（S4）：只读句柄在位时常规加载
        // 不得顶替（ListView 以空列表 onAppear 触发
        // 本函数，只读空库会误入）——退出只读只经
        // prepareNormalStart 复位后由此重走。
        guard openMode == .none else { return }
        // 面包屑分步：先让首帧把当前步显示出来，再走 FFI；
        // 若某步硬崩，列表头会停在该步文案上（或下次启动
        // 能看到），不至于黑箱。开库延迟一拍同理。上次
        // 启动判定已前移 init（S2），此处不再重复判定。
        // 加载链 Diag 括号（fix_image_first_entry_
        // flash）：旧形态 load 入口至 reload 收尾
        // 全程无行——开库/计数/种子任一段堵住时
        // 日志只有静默（0.9.75 首启 20 秒静默无
        // 从归因的实证缺口）。begin/open ok/
        // reload ok 三行括住三段、ms 为本链墙钟
        // （CFAbsoluteTime 直量、不经 Clock 相对
        // 原点），下次静默按缺行位置定段。
        DiagLog.shared.log(.info, "LAUNCH load begin")
        armWatchdog()
        launchMark(LaunchStep.open)
        timing = "启动中 · 开库…"
        let loadT0 = CFAbsoluteTimeGetCurrent()
        DispatchQueue.global(qos: .userInitiated).asyncAfter(
            deadline: .now() + 0.05) {
            do {
                self.launchMark(LaunchStep.openFFI)
                let lib = try MomentLibrary.open(
                    path: self.storeDir + "/moment.db")
                self.lib = lib
                self.openMode = .readWrite
                let openMs = Int(
                    (CFAbsoluteTimeGetCurrent()
                     - loadT0) * 1000)
                DiagLog.shared.log(.info,
                    "LAUNCH open ok ms=\(openMs)")
                DispatchQueue.main.async {
                    self.timing = "启动中 · 已开库，读数据…"
                }
                let memoCount = try lib.memoCount()
                // 种子标记收编（fix_demo_backfill_
                // after_import）：旧设备标记过户进库
                // 内 meta，判定自此只认库内（与库同生
                // 共死）；写阻断时跳过、判定走
                // seedMarker 的 meta??旧标记兜底读。
                if !self.writeBlocked("seed") {
                    Self.adoptSeedMarkers(lib: lib)
                }
                // 种子门裁定行（audit_diag_
                // decision_coverage）：播与不播
                // 此前零记行、「演示篇为何没出现」
                // 无从审计——每趟加载先落门的全部
                // 输入（记录数/收口标记/欠账旗/只
                // 读态），判定（记录数为零才播）可
                // 逐行读出。
                let seedGateMarker = Self.seedMarker(
                    Self.demoBackfillKey, lib: lib)
                let seedGateIncomplete = Self.seedMarker(
                    Self.seedIncompleteKey, lib: lib)
                let seedGateReadonly = self.isReadOnly
                DiagLog.shared.log(.info,
                    "SEED gate count=\(memoCount)"
                    + " marker=\(seedGateMarker ? 1 : 0)"
                    + " incomplete="
                    + "\(seedGateIncomplete ? 1 : 0)"
                    + " readonly="
                    + "\(seedGateReadonly ? 1 : 0)")
                if memoCount == 0 {
                    // 播种触发（2026-12-02 用户改
                    // 判，supersede [208] 的收口门
                    // 控）：首次启动或空库（备忘记
                    // 录为零——删光定删后重启、导
                    // 入空备份同在此面）整集播种，
                    // 不再认收口标记；非空库绝不播
                    // 种（存量补入支已退役）。删光
                    // 重播是本裁明示后果。
                    // 种子写入是写面（S4 拒写清单）：
                    // 只读态本函数已被入口守卫拦下，
                    // 此处再经 writeBlocked 双保险。
                    if !self.writeBlocked("seed") {
                        self.launchMark(LaunchStep.seed)
                        // 逐篇容错（audit_full_
                        // 20261129 E-6）：任一 upsert
                        // 抛错不整支走 load catch，逐
                        // 篇记败整轮收口：全成才落补
                        // 入标记；有败落 incomplete
                        // 旗记账（修复面已随非空零播
                        // 种退役——部分落盘即非空、不
                        // 再补入；全败仍是空库、下次
                        // 启动整集重播）。
                        var seedFailures = 0
                        for m in Self.seedMemos {
                            do {
                                try lib.upsertMemoJson(json: m)
                            } catch {
                                seedFailures += 1
                                DiagLog.shared.log(.error,
                                    "SEED first fill failed:"
                                    + " \(error)")
                            }
                        }
                        for m in Self.demoSeedMemos(now: Date()) {
                            do {
                                try lib.upsertMemoJson(json: m)
                            } catch {
                                seedFailures += 1
                                DiagLog.shared.log(.error,
                                    "SEED first fill failed:"
                                    + " \(error)")
                            }
                        }
                        if seedFailures == 0 {
                            Self.setSeedMarker(
                                Self.demoBackfillKey, lib: lib)
                            // 指南自首灌即现行版：刷新
                            // 标记同落，存量刷新支永不
                            // 触及本库（feat_guide_
                            // refresh）。
                            Self.setSeedMarker(
                                Self.guideRefreshKey, lib: lib)
                            let plantedCount =
                                Self.seedMemos.count
                                + Self.demoSeedIds.count
                            DiagLog.shared.log(.info,
                                "SEED plant empty library"
                                + " count=\(plantedCount)")
                        } else {
                            Self.setSeedMarker(
                                Self.seedIncompleteKey, lib: lib)
                            DiagLog.shared.log(.error,
                                "SEED first fill incomplete"
                                + " failures=\(seedFailures)")
                        }
                    }
                }
                // 非空库零播种（2026-12-02 改判）：
                // 存量一次性补入支（backfillDemo
                // Seeds）与首灌未竟修复支（backfill
                // AllSeeds）同批退役——非空即绝不
                // 插入任何种子篇，导入非空库恰为备
                // 份内容（[208] 零回填由触发面本身
                // 保证，不再靠收口标记）。
                // 使用指南一次性刷新（feat_guide_refresh，
                // 用户 2026-11-30 拍板）：存量库且标记未落
                // 才跑；只读态跳过且不落标记（下次可写启动
                // 重试）。判定/执行在 refreshGuideSeed——
                // 未改过（doc 与旧种子逐值等价）才原地换新
                // 版，改过/已删一律不碰；失败只记 Diag、不
                // 落标记、不拦加载。
                if memoCount > 0,
                   !Self.seedMarker(
                    Self.guideRefreshKey, lib: lib),
                   !self.writeBlocked("seed") {
                    do {
                        try Self.refreshGuideSeed(lib: lib)
                        Self.setSeedMarker(
                            Self.guideRefreshKey, lib: lib)
                    } catch {
                        DiagLog.shared.log(.error,
                            "SEED guide refresh failed:"
                            + " \(error)")
                    }
                }
                // 分阶 reload（fix_scroll_arch_
                // debt D3）：第一段（排序前缀）发
                // 布后即走首帧收尾，全量发布后走
                // 完备收尾——两回调都在主队列、且
                // 各自在其段发布块之后（FIFO）。
                try self.reloadStaged(lib: lib,
                    onFirst: {
                        // 「首帧」步痕口径注记（救援
                        // 完整性批，§5.1 b）：此步痕
                        // 是加载链收尾面包屑（数据就
                        // 绪后写），与 ListView 量测
                        // 的 firstFrameMs（真实首帧
                        // 渲染时刻）是两个口径——
                        // Diag 并读时勿混（步痕看进
                        // 度、firstFrameMs 看耗时）。
                        self.launchMark(
                            LaunchStep.firstFrame)
                        self.didLoad = true
                        self.cancelWatchdog()
                        self.launchDone()
                        if self.launchOnceNoticePending,
                           self.notice.isEmpty {
                            self.notice = Lang.t(
                                "notice.launch_once")
                        }
                        self.launchOnceNoticePending =
                            false
                    },
                    completion: {
                        let reloadMs = Int(
                            (CFAbsoluteTimeGetCurrent()
                             - loadT0) * 1000)
                        DiagLog.shared.log(.info,
                            "LAUNCH reload ok ms=\(reloadMs)")
                        let ready = Clock.ms()
                        // S5 快照补写：判定点快照回
                        // 填篇数/附件数 + BOOT snap
                        // 证据行（全量发布后取数，
                        // 篇数为全库口径）。
                        RescueLogStore.updateLatest { s in
                            s.memoCount = self.memos.count
                            s.attachCount =
                                self.attachmentCount()
                        }
                        let snapDb = ((try?
                            FileManager.default
                            .attributesOfItem(
                                atPath: self.storeDir
                                    + "/moment.db"))?[.size]
                            as? NSNumber)?.int64Value
                            ?? -1
                        DiagLog.shared.logOnce(
                            "boot-snap", .info,
                            "BOOT snap db=\(snapDb) memos="
                            + "\(self.memos.count) diag="
                            + "\(DiagLog.shared.today.count)")
                        // S9/S13 收尾：Diag 结构写盘
                        // 提前 flush；热更新指令后台
                        // 刷新一次备下次启动缓存
                        // （fire-and-forget）。
                        DiagLog.shared
                            .flushStructuralPersist()
                        OpsDirectives.refreshInBackground()
                        // 孤儿兜底扫（feat_orphan_
                        // reclamation）：启动后一
                        // 趟——编辑内删块/换图滞留
                        // 的失引字节、死篇头像条
                        // 目、端侧派生图与 UITest
                        // 夹具残留在此收口（回收
                        // 单点在存储层，本处只调
                        // 度与端侧账，见
                        // MomentLaunch.swift 的
                        // OrphanSweep）。
                        OrphanSweep.runAtLaunch(
                            library: self, ffi: lib)
                        self.timing = "冷启 首帧 "
                            + "\(self.firstFrameMs ?? -1)ms"
                            + " · 数据 \(ready)ms · "
                            + "\(self.memos.count) 篇"
                        // 真机冒烟证据行：冷启全程走
                        // 完才记，带版本号——导出日
                        // 志一看便知该版在真机冷启成
                        // 功、数据篇数与耗时。
                        let ver = Bundle.main
                            .infoDictionary?[
                                "CFBundleShortVersionString"]
                            as? String ?? "?"
                        DiagLog.shared.log(.info,
                            "SMOKE 冷启完成 v=\(ver) memos="
                            + "\(self.memos.count)"
                            + " 首帧"
                            + "\(self.firstFrameMs ?? -1)ms"
                            + " 数据\(ready)ms")
                    })
            } catch {
                self.launchFailed()
                DispatchQueue.main.async {
                    self.didLoad = true
                    self.cancelWatchdog()
                    self.timing = "打开库失败: \(error)"
                    self.loadFailed = true
                    DiagLog.shared.log(.error,
                        "打开库失败: \(error)")
                    // SMOKE 失败行（救援完整性批，
                    // §5.1 a）：与成功行同前缀同格式，
                    // 发版清单按 SMOKE 检索不漏计失败
                    // 冷启（此前失败路只有 error 行）。
                    let ver = Bundle.main.infoDictionary?[
                        "CFBundleShortVersionString"]
                        as? String ?? "?"
                    DiagLog.shared.log(.error,
                        "SMOKE 冷启失败 v=\(ver) "
                        + "err=\(error)")
                    ErrBadge.shared.addError(
                        Lang.t("errbadge.open_db"),
                        detail: "\(error)")
                }
            }
        }
    }

    private func reload(lib: MomentLibrary) throws {
        loadStepMark(LaunchStep.readList)
        let json = try lib.listMemosJson()
        loadStepMark(LaunchStep.readParse)
        let (items, quarantined) = Self.parse(json)
        if quarantined > 0 {
            DiagLog.shared.log(.warn,
                "加载隔离：\(quarantined) 篇数据损坏已隔离"
                + "（原文保存在库内隔离区，导出备份随包附出）")
            DispatchQueue.main.async {
                self.notice = Lang.tf(
                    "notice.quarantine",
                    ["n": "\(quarantined)"])
            }
        }
        // 待删再水化（feat_recycle_bin 两态模型）：
        // 标记随备忘落盘，杀进程重开标记仍在——全
        // 部登记进回收集、不进列表，无到期、无启
        // 动真删；只读态同登记（集以落盘标记为唯
        // 一真相，写路径各自被 writeBlocked 拦）。
        // 旧窗模型在此按剩余窗分流（过期真删 / 未
        // 过期重 arm），随到期机制整套退役。
        loadStepMark(LaunchStep.rehydrate)
        var visible: [MemoItem] = []
        var marked: [(item: MemoItem, atMs: Int64)] = []
        for it in items {
            if let at = it.deletedAtMs {
                marked.append((it, at))
            } else {
                visible.append(it)
            }
        }
        publishMirror(visible: visible, marked: marked)
    }

    /// 镜像发布代次（fix_scroll_arch_debt D3）：
    /// 每次 publishMirror 执行点自增——分阶
    /// reload 的第二段发布以此判定窗口内镜像
    /// 是否已被整量发布顶替（是则自弃，见
    /// reloadStaged）。
    private var mirrorPublishGeneration = 0

    /// 镜像发布单点（自 reload 提炼，行为逐字
    /// 不变）：登记序经待删核心单点（确定性：
    /// atMs 升序、同值 id 升序），本函数据序
    /// 执行。主线程调用方（桥恢复/导入提交/重
    /// 试/只读进入）在此同步落定，后台调用方
    /// （开库链）仍异步——旧形态恒异步派发时，
    /// 恢复返回后同回合的同步消费方（场景步断
    /// 言、收尾清理）读到的仍是换库前镜像，且
    /// 迟到的发布块会反手覆盖清理结果把已删夹
    /// 具在列表里复活。不变量：主线程上 reload
    /// 返回 ⇒ memos/pendingDeletions 已与库
    /// 一致。
    private func publishMirror(
        visible: [MemoItem],
        marked: [(item: MemoItem, atMs: Int64)]) {
        let registration =
            PendingDeletionCore.registrationOrder(
                marks: marked.map {
                    (id: $0.item.id, atMs: $0.atMs)
                })
        let rehydrated: [(item: MemoItem, atMs: Int64)] =
            registration.compactMap { r in
                guard let m = marked.first(
                    where: { $0.item.id == r.id })
                else { return nil }
                return (m.item, r.atMs)
            }
        let block = {
            self.mirrorPublishGeneration += 1
            self.memos = visible
            // 落盘态账本全量对齐（fix_persist_
            // premutation_leak）：发布集（可见 +
            // 待删）即落盘全集，集外旧账不留
            // （换库零残留）。
            self.persistedLedger.align(
                items: visible
                    + rehydrated.map { $0.item })
            self.touchMemos()
            self.loadFailed = false
            self.loadStepMark(LaunchStep.attachNames)
            self.refreshAttachmentNames()
            // S9 延后：附件类型表非首帧必需（列表先
            // 出、类型回填后刷行），移出首帧前同步段。
            self.deferRefreshAttachmentTypes()
            // 待删集以本次落盘标记为唯一真相重建
            // （导入换库后旧 id 不得残留在新库集
            // 内）；toast 呈现随镜像换代一并收起
            // （呈现绑定的篇可能已不在新库）。
            self.dismissUndoToast()
            self.pendingDeletions.removeAll()
            for entry in rehydrated {
                let it = entry.item
                self.pendingDeletions[it.id] =
                    (it, entry.atMs)
                DiagLog.shared.log(.info,
                    "待删再水化 id=\(it.id)（回收页）")
            }
        }
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }

    /// 冷启分阶 reload（fix_scroll_arch_debt
    /// D3）：只供 load() 开库链——其余 reload
    /// 调用方（桥恢复/导入/重试/只读进入）依
    /// 赖「主线程返回即镜像一致」不变量，仍走
    /// 整量 reload 不分阶。分阶两段：
    /// 第一段——原始阵按 rawMemoOrder 排序后
    /// 取首 stagedFirstCount 篇建 Item 并发布
    /// （排序后前缀 = 整量 parse 序的前缀，首
    /// 屏行集与整量逐项一致、不缺行），onFirst
    /// 在第一段发布块之后经主队列派发（FIFO
    /// 同队列 ⇒ 回调时首段已落镜像）；
    /// 第二段——余篇在后台建完后整量发布：发
    /// 布前以代次判定窗口内是否有整量发布顶
    /// 替（有则自弃——顶替者已以库为真相整量
    /// 发布，镜像完备），未被顶替则以现行镜
    /// 像为准合并（窗口内编辑过的篇以镜像版
    /// 本为准、窗口内软删的篇以现行待删集为
    /// 准），completion 在第二段发布块之后派
    /// 发。两段各记 LAUNCH staged 行（篇数/两
    /// 段墙钟），整量口径由景 staged 等价步逐
    /// id 对照 Library.parse 锁。窗口语义：
    /// publishMirror 以传入 marked 重建待删登
    /// 记——第一段窗口内 rest 段的待删登记暂
    /// 缺（回收页该窗内少列），finish 发布以
    /// 全集补齐；发布纯镜像面、不动盘面，窗
    /// 口内进程终止下次冷启整量重 parse 自愈。
    private func reloadStaged(
        lib: MomentLibrary,
        onFirst: @escaping () -> Void,
        completion: @escaping () -> Void) throws {
        loadStepMark(LaunchStep.readList)
        let json = try lib.listMemosJson()
        loadStepMark(LaunchStep.readParse)
        let t0 = CFAbsoluteTimeGetCurrent()
        guard let (raws, quarantined) =
            Self.parseRawArray(json) else {
            // 本体解析失败与 parse 的「失败即空
            // 集」口径同收口：单段发布空集、两
            // 回调同轮派发，不另立分叉。
            publishMirror(visible: [], marked: [])
            DispatchQueue.main.async {
                onFirst()
                completion()
            }
            return
        }
        if quarantined > 0 {
            DiagLog.shared.log(.warn,
                "加载隔离：\(quarantined) 篇数据损坏已隔离"
                + "（原文保存在库内隔离区，导出备份随包附出）")
            DispatchQueue.main.async {
                self.notice = Lang.tf(
                    "notice.quarantine",
                    ["n": "\(quarantined)"])
            }
        }
        loadStepMark(LaunchStep.rehydrate)
        let sorted = raws.sorted(by: Self.rawMemoOrder)
        // 全序单阵：两段同源于已排序原始阵的建
        // Item 序——第一段为其前缀、第二段续建
        // 拼接，拼接序即整量 parse 序（等价的
        // 结构前提，景逐 id 锁）。
        var allItems: [MemoItem] = []
        allItems.reserveCapacity(sorted.count)
        for raw in sorted.prefix(Self.stagedFirstCount) {
            allItems.append(Self.makeItem(raw))
        }
        let firstCount = allItems.count
        // 第一段：首屏前缀待删分流后发布。
        var firstVisible: [MemoItem] = []
        var firstMarked: [(item: MemoItem,
                           atMs: Int64)] = []
        for it in allItems {
            if let at = it.deletedAtMs {
                firstMarked.append((it, at))
            } else {
                firstVisible.append(it)
            }
        }
        let firstMs = Int(
            (CFAbsoluteTimeGetCurrent() - t0) * 1000)
        publishMirror(visible: firstVisible,
                      marked: firstMarked)
        // 代次基线盒：基线只能在主队列上、第一
        // 段发布块执行后读（发布块与下方两块同
        // 队列 FIFO，盒的读写全在主队列、无竞
        // 态）；第二段以基线判定窗口内顶替。
        final class GenBox { var value = -1 }
        let genBox = GenBox()
        DispatchQueue.main.async {
            genBox.value = self.mirrorPublishGeneration
            DiagLog.shared.log(.info,
                "LAUNCH staged first "
                + "n=\(firstVisible.count) "
                + "ms=\(firstMs)")
            onFirst()
        }
        // 第二段：余篇续建（本函数在开库链的后
        // 台队列上执行，就地续建即后台段）。
        for raw in sorted.dropFirst(
            Self.stagedFirstCount) {
            allItems.append(Self.makeItem(raw))
        }
        let totalMs = Int(
            (CFAbsoluteTimeGetCurrent() - t0) * 1000)
        let restCount = sorted.count - firstCount
        // 整量发布块（主队列）：代次已被顶替则
        // 自弃；否则按全序单阵分流发布，分流以
        // 执行点的现行镜像为准合并——窗口内被
        // 软删的篇以现行待删登记为准、窗口内编
        // 辑过的篇以镜像版本为准（persist 已写
        // 库并同步镜像，旧解析版不得回滚它）。
        let finish = {
            if genBox.value < 0
                || self.mirrorPublishGeneration
                    != genBox.value {
                DiagLog.shared.log(.info,
                    "LAUNCH staged rest skipped "
                    + "(mirror superseded)")
            } else {
                let mirrorById = Dictionary(
                    self.memos.map { ($0.id, $0) },
                    uniquingKeysWith: { first, _ in
                        first })
                var visible: [MemoItem] = []
                var marked: [(item: MemoItem,
                               atMs: Int64)] = []
                for it in allItems {
                    if let reg = self.pendingDeletions[
                        it.id] {
                        marked.append((reg.0, reg.1))
                    } else if let at = it.deletedAtMs {
                        marked.append((it, at))
                    } else if let live =
                        mirrorById[it.id] {
                        visible.append(live)
                    } else {
                        visible.append(it)
                    }
                }
                self.publishMirror(visible: visible,
                                   marked: marked)
                DiagLog.shared.log(.info,
                    "LAUNCH staged rest "
                    + "n=\(restCount) "
                    + "ms=\(totalMs)")
            }
            completion()
        }
        // finish 恒异步派发：与第一段发布块、
        // onFirst 块同队列 FIFO 串行——基线盒
        // 必在 finish 前就绪，与调用线程无关
        // （主线程同步调用时若在此直执 finish，
        // 基线未设会令第二段恒自弃）。
        DispatchQueue.main.async(execute: finish)
    }

    /// 分阶首段规模：排序后前缀篇数（首屏约
    /// 十余行含组头，48 篇覆盖多屏且保证首屏
    /// 所属组在前缀内成形）。
    static let stagedFirstCount = 48

    /// 场景判读入口（D3）：以现行句柄走分阶
    /// reload（与 load() 同路、同为后台队列执
    /// 行——分阶的段间 FIFO 协议以主队列串行
    /// 为前提，调用线程同步执行会令第二段基
    /// 线未设恒自弃，故入口整段派发后台）。
    /// 库未开回 false；读失败记行后仍派发
    /// completion（调用方以对账断言判读）。
    func reloadStagedFromBridge(
        onFirst: @escaping () -> Void,
        completion: @escaping () -> Void) -> Bool {
        guard let lib else { return false }
        DispatchQueue.global(qos: .userInitiated)
            .async {
                do {
                    try self.reloadStaged(
                        lib: lib,
                        onFirst: onFirst,
                        completion: completion)
                } catch {
                    DiagLog.shared.log(.error,
                        "分阶重载失败: \(error)")
                    DispatchQueue.main.async {
                        completion()
                    }
                }
            }
        return true
    }

    func retryLoad() {
        // 按结局置位：失败如实回到失败态并记行，不再
        // 先清标志再 try? 吞错跌落假空态。
        if lib == nil { load(); return }
        guard let lib else { return }
        do {
            try reload(lib: lib)
        } catch {
            loadFailed = true
            DiagLog.shared.log(.error,
                "重试加载失败: \(error)")
        }
    }

    /// 待删标记落盘：以 raw 为底只改 deletedAt 键
    /// （置值 = 打标、传 nil = 摘标），不碰
    /// updatedAt（Web soft_delete/undo 同——删与
    /// 撤销不影响排序和时间显示）。失败记 error
    /// 并回 false——软删入口据此中止（fix_
    /// consecutive_delete_crash：标记是软删的耐
    /// 久前提，落盘失败不得继续摘除/登记）。
    @discardableResult
    private func persistDeletionMark(_ item: MemoItem,
                                     atMs: Int64?) -> Bool {
        if writeBlocked("delete") { return false }
        var memo = item.raw
        memo["id"] = item.id
        if let atMs {
            memo["deletedAt"] = NSNumber(value: atMs)
        } else {
            memo.removeValue(forKey: "deletedAt")
        }
        guard let lib,
              let data = try? JSONSerialization.data(
                withJSONObject: memo),
              let s = String(data: data, encoding: .utf8)
        else {
            DiagLog.shared.log(.error,
                "待删标记落盘失败 id=\(item.id)")
            return false
        }
        do {
            try lib.upsertMemoJson(json: s)
            return true
        } catch {
            DiagLog.shared.log(.error,
                "待删标记落盘失败 id=\(item.id): \(error)")
            return false
        }
    }

    /// toast 呈现 arm（纯呈现计时，用户
    /// 2026-11-30 裁定）：收起闭包只收起 toast
    /// 本身——不提交、不摘登记、不触任何删除
    /// 状态；过期零副作用是两态模型的硬约束，
    /// 此处是其唯一执行点。
    /// 呈现时序（fix_delete_crash_0981 重构）：
    /// 本函数只登记呈现请求，真呈现（置
    /// undoToastId + 起收起计时）延到下一主
    /// 拍——调用方 softRemove 的同步段刚改完
    /// memos/pendingDeletions，List 行阵 diff
    /// 在本周期内先行独占完成，toast 插入落
    /// 后续周期，呈现段复合度收敛为每周期一
    /// 件事（两次真机删除死亡同死于该复合周
    /// 期，定界见该报告）。呈现轮次 token 防
    /// 过期：连删时旧请求被新请求取消 + 轮次
    /// 不符自弃；待呈现期被收起（恢复/定删/
    /// reload）则永不呈现——终点与旧同步形
    /// 态同为「toast 不在屏、状态正确」。
    private func presentUndoToast(id: String) {
        undoToastPresentWork?.cancel()
        undoToastPresentToken += 1
        undoToastPendingId = id
        let token = undoToastPresentToken
        let work = DispatchWorkItem { [weak self] in
            guard let self,
                  self.undoToastPresentToken == token
            else { return }
            self.undoToastPresentWork = nil
            self.undoToastPendingId = nil
            self.undoToastWork?.cancel()
            self.undoToastId = id
            // 呈现段终点耐久行（fix_delete_
            // crash_0981 分段打点 P3）：呈现执
            // 行点同点记行 + 刷盘——与首页派生
            // 段 P1、对账段 P2（rows sync）三
            // 行把软删后的呈现段钉成三段，下
            // 次同类事故读盘上最后一行即死亡
            // 段上界（普通行 1s 节流、进程死即
            // 丢，故本行走 flushNow 耐久口径，
            // DC120-2 落点改判 4→5 注沿革）。
            DiagLog.shared.log(.info,
                "APP home toast present id=\(id)")
            DiagLog.shared.flushNow()
            let dismiss = DispatchWorkItem {
                [weak self] in
                guard let self,
                      self.undoToastId == id
                else { return }
                self.undoToastId = nil
                self.undoToastWork = nil
            }
            self.undoToastWork = dismiss
            DispatchQueue.main.asyncAfter(
                deadline: .now() + .milliseconds(
                    Int(Self.undoToastMs)),
                execute: dismiss)
        }
        undoToastPresentWork = work
        DispatchQueue.main.async(execute: work)
    }

    /// toast 收起（恢复命中呈现篇 / 定删命中 /
    /// 镜像换代时）：取消待呈现 + 收已呈现，只
    /// 清呈现态，待删集分毫不动。
    private func dismissUndoToast() {
        undoToastPresentWork?.cancel()
        undoToastPresentWork = nil
        undoToastPresentToken += 1
        undoToastPendingId = nil
        undoToastWork?.cancel()
        undoToastWork = nil
        undoToastId = nil
    }

    /// 按目标收起（fix_cover_fid_follow 收起单
    /// 点）：目标命中已呈现（undoToastId）或
    /// 待呈现（undoToastPendingId）任一态即收
    /// 起——定删/恢复的收起判据一律经此点，
    /// 待呈现窗内的同拍提交/恢复自此结构性覆
    /// 盖，不再依赖调用方与呈现拍的时序。
    func dismissUndoToast(ifTargeting id: String) {
        if undoToastId == id
            || undoToastPendingId == id {
            dismissUndoToast()
        }
    }

    /// 软删（feat_recycle_bin 两态模型）：打标落
    /// 盘 + 列表摘除 + 登记待删集（= 进回收页），
    /// 到此即完成——无计时、无到期；随后只起
    /// toast 呈现（纯反馈 + 快捷撤销）。连删多
    /// 篇互不影响（fix_consecutive_delete_crash
    /// 的身份键控/落盘前提沿用）。
    func softRemove(_ item: MemoItem) {
        if writeBlocked("delete") { return }
        // 删除点按意图行（G4），与定删结果行成对。
        DiagLog.shared.log(.info,
            "APP row delete tap \(item.id)")
        guard let staged = stagePendingDeletion(item)
        else { return }
        let now = staged.atMs
        presentUndoToast(id: item.id)
        // 提交点耐久行（fix_single_delete_
        // crash，0.9.81 合流保留）：模型层变更
        // （摘除/登记/toast 呈现）全部落定后记
        // 行 + 刷盘——与变更前的意图/落盘两行
        // 把死亡窗二分：2026-11-29 连删与
        // 2026-11-30 单删两次事故都只见落盘
        // 行、不见 rows sync 行，死亡点在「落
        // 盘后、呈现同步前」的整段里不可再
        // 分；本行在位后，后续事故若本行在盘
        // 而 rows sync 缺失，死亡点即钉在呈现
        // 同步（List diff）一段，反之在本函数
        // 变更尾段。旧 arm 调用随撤销窗整套退
        // 役（feat_recycle_bin 两态模型）。
        DiagLog.shared.log(.info,
            "软删提交 id=\(staged.item.id) at=\(now)")
        DiagLog.shared.flushNow()
    }

    /// 待删登记核心（用户软删与内部静默删除的
    /// 共享单点）：身份键控回现行项 → 打标 →
    /// 落盘（失败整支中止）→ 摘列表 → 登记待
    /// 删集。呈现（意图行/toast/提交行）不入
    /// 核心——由两条通道各自在核心外侧承担，
    /// 语义自此分开（fix_cover_fid_follow）。
    /// - Returns: 登记后的项与登记时刻；只读
    ///   拦截/落盘失败为 nil（调用方据此中止）。
    private func stagePendingDeletion(
        _ item: MemoItem
    ) -> (item: MemoItem, atMs: Int64)? {
        if writeBlocked("delete") { return nil }
        // 身份键控（fix_consecutive_delete_
        // crash）：以 id 回模型现行项为准——调用
        // 方传入的是视图/桥读时刻的快照，其 raw
        // 过期时 persistDeletionMark 的整篇
        // upsert 会把存量文档静默回滚；Web
        // soft_delete_memo 按 id 在模型内解析、
        // 原生旧形态独吞快照，此分叉在此收口。
        let live = memos.first { $0.id == item.id }
            ?? item
        var it = live
        let now = Self.epochMs()
        it.raw["deletedAt"] = NSNumber(value: now)
        // 标记落盘是软删的耐久前提：失败即中止
        // （列表不动、待删不登记、错误行已记）——
        // 旧形态吞失败继续摘除登记，杀进程重开
        // 无标记、本篇静默复活（与 remove 失败保
        // 留列表项同口径）。
        guard persistDeletionMark(it, atMs: now)
        else { return nil }
        DiagLog.shared.log(.info,
            "软删落盘 id=\(it.id) at=\(now)")
        // 落盘行在列表变更前刷盘（fix_
        // consecutive_delete_crash）：进程若死
        // 于变更后的 UI 更新窗，磁盘日志仍能还
        // 原删除链走到哪一步——2026-11-29 事故
        // 中第 4 篇的 tap 行正是被普通行 1s 节流
        // 吞没、死后无从稽考。
        DiagLog.shared.flushNow()
        memos.removeAll { $0.id == item.id }
        touchMemos()
        pendingDeletions[item.id] = (it, now)
        return (it, now)
    }

    /// 静默内部删除（fix_cover_fid_follow 语义
    /// 解耦）：内部清扫专用入口——与 softRemove
    /// 共享登记核心，但不发用户意图行、不 arm
    /// 撤销 toast、不经任何待删呈现语义；调用
    /// 方随后以 commitPendingDeletion 定删（删
    /// 除漏斗与回收账与用户通道同体）。消费方
    /// 限内部清扫：OrphanSweep.sweepFixtures、
    /// 场景 sweep、UITest 夹具清理与定删步。
    /// 账行以 internal 前缀自记，与用户删除链
    /// 在 Diag 中可分。
    func removeSilently(_ item: MemoItem) {
        guard let staged = stagePendingDeletion(item)
        else { return }
        DiagLog.shared.log(.info,
            "APP internal delete staged "
            + "id=\(staged.item.id) at=\(staged.atMs)")
        DiagLog.shared.flushNow()
    }

    /// 恢复回收集内任意一篇（feat_recycle_bin 核
    /// 心操作单点）：摘标落盘 + 摘登记 + 回列表。
    /// 消费方三处同体——首页撤销 toast（经
    /// undoDeletion 取最近一篇）、回收页单项恢
    /// 复、桥 notes_restore_deleted。摘标落盘是
    /// 恢复的耐久前提（audit_full_20261129 E-1
    /// 沿革，旧 undoDeletion 同口径）：先落盘成
    /// 功才摘登记/回列表，失败整支中止——盘上
    /// deletedAt 仍在而会话内已「恢复」即静默分
    /// 叉。旧形态只有 undoDeletion 一路、只认最
    /// 近一篇；任意篇恢复的能力缺口在此补齐，
    /// undoDeletion 降为取最近一篇的薄包装。
    /// - Returns: 是否恢复成功（未登记 / 只读拦
    ///   截 / 落盘失败均 false，消费方据此如实回
    ///   执）。
    @discardableResult
    func restorePendingDeletion(id: String) -> Bool {
        if writeBlocked("delete") { return false }
        guard let entry = pendingDeletions[id]
        else { return false }
        var it = entry.item
        it.raw.removeValue(forKey: "deletedAt")
        guard persistDeletionMark(it, atMs: nil)
        else { return false }
        pendingDeletions[id] = nil
        dismissUndoToast(ifTargeting: id)
        memos.append(it)
        memos.sort(by: Self.memoOrder)
        touchMemos()
        // 恢复结果行（fix_consecutive_delete_
        // crash：删除链全程可稽——tap/落盘/定删/
        // 再水化/恢复各一步一行）。
        DiagLog.shared.log(.info,
            "撤销删除 id=\(id)")
        DiagLog.shared.flushNow()
        return true
    }

    /// 撤销最近一篇待删（首页 toast 与桥旧口径
    /// 的绑定面）：目标经待删核心 latestId 派
    /// 生，本体走 restorePendingDeletion 同一核
    /// 心操作。
    func undoDeletion() {
        guard let target = pendingDeletion else { return }
        restorePendingDeletion(id: target.id)
    }

    /// 直接提交入口（桥永删 / 回收页删除与清空
    /// / 场景清理 / 夹具收尾）：提交当前登记轮
    /// 次——以现行登记时刻作捕获时刻走值键控同
    /// 路；未登记即无操作。
    func commitPendingDeletion(id: String) {
        guard let at = pendingDeletions[id]?.atMs
        else { return }
        commitPendingDeletion(id: id, armedAtMs: at)
    }

    /// 定删漏斗的回收收口点（fix_orphan_
    /// attachment_gc）：FFI removeMemo 是全库
    /// 唯一定删通道——删行与孤儿附件回收在
    /// storage 同一事务内落定（回收判据/失败
    /// 口径见 storage reclaim_orphans_tx）；
    /// 本函数收口回收的端侧账：派生缩略图
    /// （MediaThumbStore 同 fid）随源一并清、
    /// 名册/类型注册表缓存（attachmentNames /
    /// attachmentTypes）按回收 id 集同摘（磁
    /// 盘清单条目已在事务内摘除，端侧缓存是其
    /// 会话镜像，不摘则会话内持续报已回收附
    /// 件 present——fix_gc_scene_step5_
    /// adjudicate 定界的产品面残留）、回收
    /// 件数/字节数记 Diag 行、扫描未成
    /// （skipped）记 warn 留待下次定删。定删
    /// 唯一漏斗 commitPendingDeletion 经此点
    /// 落盘（回收页删除/清空、桥永删、场景清
    /// 理同出漏斗；0.9.81 合流注：旧窗模型下
    /// 的启动再水化过期清理与 remove 直删两
    /// 路已随两态模型退役），不许任何调用方
    /// 直调 lib.removeMemo。
    func removeMemoWithReclaim(id: String,
                               via lib: MomentLibrary)
        throws {
        let line = try lib.removeMemo(id: id)
        let r = Self.parseReclaim(line)
        if r.skipped {
            DiagLog.shared.log(.warn,
                "ATTACH reclaim skipped memo=\(id)"
                + "（引用扫描未成，孤儿保留"
                + "待下次定删）")
        } else if r.count > 0 {
            // 端侧派生/注册面随回收 id 集同摘：
            // 缩略图磁盘缓存 + 名册/类型注册表
            // 内存缓存（摘除键严格等于 FFI 回
            // 串的实回收集——skipped 时回收未
            // 发生、零摘除，保留待下次定删）。
            var registryChanged = false
            for fid in r.ids {
                MediaThumbStore.remove(fid: fid)
                // 呈现真值同摘（feat_media_
                // scheduling_4dim）：字节已被回
                // 收、内存解码层（双池/驻留/背
                // 景派生）不得再供该图回呈——经
                // MediaDecode 失效单点同摘 + 广
                // 播，已挂载面收敛到占位/无图。
                // 回收 id 集恒为已无备忘引用的孤
                // 儿 fid、摘除不误伤在用图。
                MediaDecode.invalidate(fid: fid)
                if attachmentNames.removeValue(forKey: fid) != nil {
                    registryChanged = true
                }
                if attachmentTypes.removeValue(forKey: fid) != nil {
                    registryChanged = true
                }
            }
            if registryChanged {
                touchManifest()
            }
            DiagLog.shared.log(.info,
                "ATTACH reclaim memo=\(id) "
                + "n=\(r.count) bytes=\(r.bytes) "
                + "ids=\(r.ids.joined(separator: ","))")
        }
    }

    /// 回收统计行解析（FFI removeMemo 结果串
    /// `reclaimed=N bytes=B skipped=S ids=a,b,c`，
    /// 按键扫描、未知键忽略，与 import 统计行同
    /// 纪律）。解析不出按零回收对待——删除已落
    /// 定，账面缺失不反转成败（缩略图残留由其
    /// LRU 自行收口）。
    static func parseReclaim(_ s: String)
        -> (count: Int, bytes: Int,
            skipped: Bool, ids: [String]) {
        var count = 0
        var bytes = 0
        var skipped = false
        var ids: [String] = []
        for part in s.split(separator: " ") {
            let kv = part.split(
                separator: "=", maxSplits: 1)
            guard kv.count == 2 else { continue }
            switch kv[0] {
            case "reclaimed":
                count = Int(kv[1]) ?? 0
            case "bytes":
                bytes = Int(kv[1]) ?? 0
            case "skipped":
                skipped = kv[1] == "1"
            case "ids":
                ids = kv[1]
                    .split(separator: ",")
                    .map(String.init)
            default:
                break
            }
        }
        return (count, bytes, skipped, ids)
    }

    /// 单篇定删（全定删的唯一漏斗——回收页删除/
    /// 清空、桥永删、场景清理同出此口；孤儿回
    /// 收线 fix/orphan-attachment-gc 锚在此口内
    /// 收附件）。批 C 结果口径沿用：删成功才记
    /// 已删除，失败/lib 未开记 error。提交先经
    /// 待删核心值键控裁定（fix_consecutive_
    /// delete_crash）：登记时刻与捕获时刻不一
    /// 致 = 已恢复后重删的新一轮，旧提交无权动
    /// 新轮（不摘登记）。登记只在真删成功后摘
    /// 除（audit_full_20261129 E-2）：失败/只读
    /// 拦截/库未开三路均保留登记并如实记行——
    /// 篇留在回收集内可重试（回收页再点删除、
    /// 或重启按落盘标记再水化），不落「不在列
    /// 表、不在集、标记在盘」的悬空态。旧窗模
    /// 型在此三路重 arm 整窗自愈，arm 机制退役
    /// 后自愈面即「登记 + 标记」本身，无需计时。
    func commitPendingDeletion(id: String,
                               armedAtMs: Int64) {
        switch PendingDeletionCore.commitVerdict(
            registeredAt: pendingDeletions[id]?.atMs,
            armedAt: armedAtMs) {
        case .absent:
            return
        case .stale:
            DiagLog.shared.log(.info,
                "定删跳过（轮次已变）id=\(id)")
            return
        case .commit:
            break
        }
        if writeBlocked("delete") {
            DiagLog.shared.logOnce(
                "commit-blocked-\(id)", .warn,
                "定删被只读拦截（保留待删登记）"
                + "id=\(id)")
            return
        }
        if let lib {
            do {
                try removeMemoWithReclaim(id: id, via: lib)
                pendingDeletions[id] = nil
                // 落盘态摘账（fix_persist_
                // premutation_leak）：篇已定删、
                // 无落盘态可言，账本不留残账。
                persistedLedger.forget(id: id)
                dismissUndoToast(ifTargeting: id)
                DiagLog.shared.log(.info,
                    "备忘已删除（定删）id=\(id)")
                // 定删是删除链的破坏性落点：结果
                // 行立即刷盘，进程随后死亡也不丢
                // 这条事实（同 softRemove 口径）。
                DiagLog.shared.flushNow()
            } catch {
                DiagLog.shared.log(.error,
                    "删除失败 id=\(id): \(error)")
            }
        } else {
            DiagLog.shared.log(.error,
                "删除失败（库未打开）id=\(id)")
        }
    }

    /// 列表序单点（audit_full_20261129 B-9）：置顶
    /// 优先、其余按 updatedAt 的解析时刻降序。旧形
    /// 态按 ISO 字符串字面降序——带/不带毫秒、Z 与
    /// 时区偏移混排时字符串序 ≠ 时间序（导入/Web
    /// 同步数据格式不齐即触发，归组与组内序同吃此
    /// 序）。解析失败回退字符串比较兜底（相对序仍
    /// 确定）。parse 与撤销回列表共用此点。
    static func memoOrder(_ a: MemoItem,
                          _ b: MemoItem) -> Bool {
        if a.pinned != b.pinned { return a.pinned }
        let da = Clock.parseISO(a.updatedAt)
        let db = Clock.parseISO(b.updatedAt)
        if let da, let db, da != db { return da > db }
        return a.updatedAt > b.updatedAt
    }

    /// 无 id 记录的确定性身份（audit_full_20261129
    /// B-10）：旧形态每次 load 随机 UUID——行身份、
    /// 待删集、注册表键全部漂移，落盘即换篇。改按
    /// 内容（排序键序列化）的 FNV-1a 哈希派生：同
    /// 内容恒同 id、跨重载稳定。
    static func derivedId(for memo: [String: Any])
        -> String {
        guard let data = try? JSONSerialization.data(
            withJSONObject: memo, options: [.sortedKeys]),
              let s = String(data: data, encoding: .utf8)
        else { return "det-0" }
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in s.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return "det-\(String(hash, radix: 16))"
    }

    /// 双形兼容：现行包装形 {"memos":[...],
    /// "quarantined":n} 与旧数组形（隔离数恒 0）。
    /// 本体解析失败按空集收口（显示面口径）；须区
    /// 分失败与真空的消费方走 parseStrict。
    static func parse(_ json: String)
        -> (items: [MemoItem], quarantined: Int) {
        parseStrict(json) ?? ([], 0)
    }

    /// parse 的可失败形（audit_full_20261129
    /// E-7）：JSON 本体解析失败返回 nil，与真空库
    /// 分开。旧补入支吃 parse 的「失败即空集」曾
    /// 让 existing 恒空 → 种子全量 upsert 覆盖用
    /// 户已改的 demo 篇（静默回滚）；补入支已退
    /// 役（2026-12-02 非空零播种），本区分仍是
    /// 指南刷新等消费方的判据纪律。
    static func parseStrict(_ json: String)
        -> (items: [MemoItem], quarantined: Int)? {
        guard let (arr, quarantined) = parseRawArray(json)
        else { return nil }
        var items = arr.map { makeItem($0) }
        items.sort(by: Self.memoOrder)
        return (items, quarantined)
    }

    /// 原始字典阵解析（fix_scroll_arch_debt D3
    /// 分阶共用）：JSON 本体 → 备忘原始字典阵 +
    /// 隔离数；本体失败回 nil（与 parseStrict
    /// 的失败口径同源）。parseStrict 与分阶
    /// reload 同源于此，解析口径全仓一份。
    static func parseRawArray(_ json: String)
        -> (raws: [[String: Any]], quarantined: Int)? {
        guard let data = json.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(
                with: data) else { return nil }
        if let wrap = obj as? [String: Any],
           let m = wrap["memos"] as? [[String: Any]] {
            return (m, wrap["quarantined"] as? Int ?? 0)
        }
        if let a = obj as? [[String: Any]] {
            return (a, 0)
        }
        return nil
    }

    /// 单篇原始字典 → MemoItem（parseStrict 的
    /// map 本体逐字迁出，分阶两段同源调用）。
    static func makeItem(_ m: [String: Any]) -> MemoItem {
        MemoItem(
            id: m["id"] as? String
                ?? Self.derivedId(for: m),
            title: m["title"] as? String ?? "",
            pinned: m["pinned"] as? Bool ?? false,
            createdAt: m["createdAt"] as? String ?? "",
            updatedAt: m["updatedAt"] as? String ?? "",
            blocks: (m["doc"] as? [[String: Any]] ?? [])
                .map { BlockState(node: $0) },
            raw: m)
    }

    /// 原始字典序（memoOrder 的字典形）：分阶
    /// reload 先按本序排原始阵再分段建 Item——
    /// 比较键（pinned / updatedAt 解析值 / 原
    /// 串）与 memoOrder 逐项同源、稳定排序同
    /// 输入序，故分段拼接与整量 parse 的序逐
    /// 项等价（景的 staged 等价步逐 id 锁）。
    static func rawMemoOrder(_ a: [String: Any],
                             _ b: [String: Any]) -> Bool {
        let pa = a["pinned"] as? Bool ?? false
        let pb = b["pinned"] as? Bool ?? false
        if pa != pb { return pa }
        let ua = a["updatedAt"] as? String ?? ""
        let ub = b["updatedAt"] as? String ?? ""
        let da = Clock.parseISO(ua)
        let db = Clock.parseISO(ub)
        if let da, let db, da != db { return da > db }
        return ua > ub
    }

    func persist(_ item: MemoItem) {
        if writeBlocked("persist") { return }
        var it = item
        it.updatedAt = Clock.isoNow()
        // 以原始 JSON 为底覆写：未建模字段（bgColor/layout 等）
        // 原样保留，避免原生编辑一字就抹掉 Web 侧数据。
        var memo = it.raw
        memo["id"] = it.id
        memo["title"] = it.title
        memo["pinned"] = it.pinned
        memo["createdAt"] = it.createdAt
        memo["updatedAt"] = it.updatedAt
        memo["doc"] = it.blocks.map { $0.flushedNode() }
        it.raw = memo
        // 结果回路（批 A）：三段失败各自记 error 并经
        // notice 告知——不再 guard 静默 return、try? 吞
        // 错后照常更新内存列表装作已保存。写入成功后
        // 才同步内存列表（列表 = 库的镜像）。
        guard let data = try? JSONSerialization.data(
                withJSONObject: memo),
              let s = String(data: data, encoding: .utf8)
        else {
            DiagLog.shared.log(.error,
                "保存失败（序列化）id=\(it.id)")
            ErrBadge.shared.addError(
                Lang.t("errbadge.save_serialize"))
            notice = Lang.t("notice.save_serialize")
            rollbackToPersisted(id: it.id)
            return
        }
        guard let lib else {
            DiagLog.shared.log(.error,
                "保存失败（库未打开）id=\(it.id)")
            ErrBadge.shared.addError(
                Lang.t("errbadge.save_db_closed"))
            notice = Lang.t("notice.save_db_closed")
            rollbackToPersisted(id: it.id)
            return
        }
        do {
            try lib.upsertMemoJson(json: s)
        } catch {
            DiagLog.shared.log(.error,
                "保存失败（写入）id=\(it.id): \(error)")
            ErrBadge.shared.addError(
                Lang.t("errbadge.save_write"),
                detail: "\(error)")
            notice = Lang.t("notice.save_write")
            rollbackToPersisted(id: it.id)
            return
        }
        // 最近编辑时刻（备份新鲜度判定：超 7 天且有
        // 新编辑）：落盘成功后才推进（audit_perf_
        // data F7 C-7）——旧形态在函数头先行写，
        // 序列化/库未开/写入三条失败路全都冒充已
        // 编辑，备份过期提醒被失败保存污染。
        UserDefaults.standard.set(
            Date().timeIntervalSince1970, forKey: "lastEditTs")
        if !notice.isEmpty { notice = "" }
        // 落盘 doc 单点（账本记新账与封面对账同
        // 源）：it.raw 即本次实写字典，其 doc 为
        // flushedNode 规范形节点序。
        let writtenDoc = it.raw["doc"]
            as? [[String: Any]] ?? []
        if let idx = memos.firstIndex(where: { $0.id == it.id }) {
            // 封面源变更记行（fix_cover_register_
            // forensics 取证面 + fix_persist_
            // premutation_leak S11 根治）：旧对取
            // 落盘态账本（变异前落盘快照）——旧形
            // 态直读 memos 活块，编辑器同体变异已
            // 入、oldKey 恒等 newKey、记行恒不触
            // 发；新对取本次实写 doc 节点序，两端
            // 同为落盘真值、对账恢复取证能力。仅
            // 封面源（fid/URL）真变时记一行，编辑
            // 高频路径恒静默。账本无此篇（首落
            // 盘）回退现行项活块口径（彼时无编辑
            // 变异源、两口径同值）。
            let oldPair = persistedLedger.doc(
                id: it.id).map {
                    MemoItem.coverPair(
                        nodes: $0,
                        names: attachmentNames,
                        types: attachmentTypes)
                } ?? memos[idx].coverPair(
                    names: attachmentNames,
                    types: attachmentTypes)
            let newPair = MemoItem.coverPair(
                nodes: writtenDoc,
                names: attachmentNames,
                types: attachmentTypes)
            let oldKey = oldPair.0 ?? oldPair.1 ?? "-"
            let newKey = newPair.0 ?? newPair.1 ?? "-"
            memos[idx] = it
            memos.sort(by: Self.memoOrder)
            touchMemos()
            if oldKey != newKey {
                DiagLog.shared.log(.info,
                    "MEMO persist coverchg "
                    + "id=\(it.id) "
                    + "\(oldKey)->\(newKey)")
            }
        }
        persistedLedger.record(id: it.id,
                               doc: writtenDoc)
    }

    /// 落盘态视图（fix_persist_premutation_leak）：
    /// 标量与 raw 取镜像现值（镜像标量恒落盘成功
    /// 后才变、本身即落盘真值），块取账本落盘块
    /// 集。直读面（首页派生 / 桥 notes 读面）一律
    /// 经此读，不读可能被编辑器共享变异的活块。
    /// 账本无此篇（未落过盘的新篇）时回退镜像本
    /// 体——其块即初建态、无分叉源。
    func persistedView(_ item: MemoItem) -> MemoItem {
        guard let blocks = persistedLedger.blocks(
            id: item.id) else { return item }
        var v = item
        v.blocks = blocks
        return v
    }

    /// 落盘封面对（rowsync 呈报专用）：账本节点
    /// 序直算、不建块实例；无账回 nil（调用方回
    /// 退现行项口径）。
    func persistedCoverPair(_ item: MemoItem)
        -> (String?, String?)? {
        persistedLedger.doc(id: item.id).map {
            MemoItem.coverPair(
                nodes: $0,
                names: attachmentNames,
                types: attachmentTypes)
        }
    }

    /// persist 写失败的确定性回落（fix_persist_
    /// premutation_leak）：镜像的块按账本回滚到
    /// 落盘态——失败后派生/直读面恒呈 DB 真值、
    /// 分歧不驻留至下次成功 persist 或重载。编
    /// 辑器自持的工作副本不在回滚面（其下一次
    /// 成功 persist 仍以编辑终态覆写镜像，用户
    /// 输入不因一次写失败被吞）。账本无此篇或
    /// 镜像无此篇时无可回滚（新篇写失败：镜像
    /// 本无其落盘镜像），不动并如实记行区分。
    private func rollbackToPersisted(id: String) {
        guard let idx = memos.firstIndex(
                where: { $0.id == id }),
              let blocks = persistedLedger.blocks(
                id: id) else {
            DiagLog.shared.log(.warn,
                "MEMO persist rollback skip "
                + "id=\(id)（无落盘账）")
            return
        }
        memos[idx].blocks = blocks
        touchMemos()
        DiagLog.shared.log(.warn,
            "MEMO persist rollback id=\(id)")
    }

    /// 派生数据版本（0.9.48，治 S1 趟基数）：memos 与
    /// 附件清单是列表归组（ListView.groups）的全部输
    /// 入面，两者的每个写点同步 bump 对应版本，归组
    /// 按版本读缓存——版本即失效真值源，漏 bump 即
    /// 归组过期，故写点全集由 verify [15] 计数锁定。
    /// 写点：memos = reload/create/persist/remove/
    /// softRemove/undoDeletion 六处 + persist 写
    /// 失败回滚一处（fix_persist_premutation_leak
    /// 改判：回滚换块即内容变更、不 bump 则归组
    /// 缓存持回滚前块集）；manifest = 名表刷新/
    /// 类型表刷新/putAttachment 登记三处。
    private(set) var memosVersion = 0
    private(set) var manifestVersion = 0
    func touchMemos() {
        memosVersion += 1
        // 搜索命中集失效触发单点（P3）：版本 bump
        // 后顺带核新鲜度——六写点与桥写同经本漏
        // 斗，消费方零补刷。
        refreshSearchHitsIfStale()
    }
    func touchManifest() { manifestVersion += 1 }

    /// 搜索命中集陈旧重算（P3）：仅由 touchMemos
    /// 在版本 bump 后调用（全仓唯一调用点）。守
    /// 卫三条件：命中集在位（未搜索/空查询恒空
    /// 转）、查询串非空、命中集版本与现行
    /// memosVersion 不等。重算失败（库未开/FFI
    /// 错）保持原集且不对齐版本——下个写点自动
    /// 重试，不把暂态失败钉成陈旧集。命中集实
    /// 际变化才记一行（结果侧量测，静默刷新不
    /// 记行）。
    func refreshSearchHitsIfStale() {
        guard searchHits != nil,
              let query = searchQuery, !query.isEmpty,
              searchHitsVersion != memosVersion
        else { return }
        guard let newHits = try? computeSearchHits(query: query)
        else { return }
        let newSet = Set(newHits)
        let oldHits = searchHits
        searchHits = newSet
        searchHitsVersion = memosVersion
        if newSet != oldHits {
            DiagLog.shared.log(.info,
                "APP search refresh "
                + "hits=\(newSet.count) src=libchange"
                + searchPathSuffix)
        }
    }

    /// CREATE 分段量测汇（0.9.48）：create() 置
    /// createTraceActive 并清零累计，列表归组趟与头
    /// 像 FFI 读在在位时累计并逐趟记行；EditorModel
    /// 在 settle 汇总时读取并清 active。纯量测。
    var createTraceActive = false
    var createTraceListPasses = 0
    var createTraceListMs = 0
    var createTraceAvatarMs = -1

    /// 最近一次新建的计时痕（CREATE timing）：create
    /// 入口/出口时刻，同篇 EditorModel 在 init 时按
    /// id 认领（认领即清），量测新建→首帧分段耗时。
    /// 纯量测，不参与任何业务判定。
    private(set) var createTrace:
        (id: String, start: CFAbsoluteTime,
         end: CFAbsoluteTime)?

    /// 按 id 认领并清除新建计时痕（非本篇返回 nil）。
    func consumeCreateTrace(for id: String)
        -> (start: CFAbsoluteTime,
            end: CFAbsoluteTime)? {
        guard let tr = createTrace, tr.id == id else {
            return nil
        }
        createTrace = nil
        return (tr.start, tr.end)
    }

    @discardableResult
    func create() -> MemoItem {
        let traceStart = CFAbsoluteTimeGetCurrent()
        // CREATE 分段量测开账（0.9.48）：本回合的归
        // 组趟/头像读开始累计，settle 时收口。
        createTraceActive = true
        createTraceListPasses = 0
        createTraceListMs = 0
        createTraceAvatarMs = -1
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "m-" + UUID().uuidString.prefix(12).lowercased(),
            title: "", pinned: false, createdAt: now,
            updatedAt: now,
            blocks: [BlockState(node: [
                "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
                "type": "paragraph", "children": [["text": ""]],
            ])])
        persist(item)
        // 只读态（S4）：persist 已被门面拦截，不得
        // 再把未落库的新篇插进内存列表造假象。
        if memos.firstIndex(where: { $0.id == item.id }) == nil
            && !isReadOnly {
            memos.insert(item, at: 0)
            touchMemos()
        }
        DiagLog.shared.log(.info, "APP row new \(item.id)")
        createTrace = (id: item.id, start: traceStart,
                       end: CFAbsoluteTimeGetCurrent())
        return item
    }

    func togglePin(_ item: MemoItem) {
        var it = item
        it.pinned.toggle()
        // 置顶同步刷新 updatedAt（H5，Web togglePin
        // 同口径）：刷新点在 persist 内——其无条件
        // it.updatedAt = Clock.isoNow() 并按 pinned/
        // updatedAt 重排内存列表，故本函数只翻标记
        // 即已达成（ago 变「现在」、置顶组内按更新
        // 序置前）。审计二轮曾因只读本函数误判未刷，
        // 特此明示；verify [10] 对此机制设断言。
        persist(it)
        DiagLog.shared.log(.info,
            "APP row pin tap \(item.id) pinned=\(it.pinned)")
    }

    func attachmentData(_ id: String) -> Data {
        // 失败诚实（audit_perf_data_20261130
        // K-4）：旧形态 try? 把 FFI 抛错（库故
        // 障）与「无此附件」（FFI 以空 Data 表
        // 达）一并吞成空——故障在消费面伪装成
        // 图片解码失败、零留痕无从稽考。现抛错
        // 经 logErrorOnce 留痕（同文去重防刷
        // 屏），返回值口径不变（仍回空、消费
        // 面失败形态不动）。
        do {
            return try lib?.attachmentData(id: id)
                ?? Data()
        } catch {
            DiagLog.shared.logErrorOnce(
                "ATTACH read failed id=\(id): \(error)")
            return Data()
        }
    }

    /// 附件清单文件名表缓存（fid → 真实文件名）：清
    /// 单是文件名的唯一真值源（Web 口径），load 时经
    /// FFI 拉全表、put 成功后同步增补、定删回收时经
    /// 漏斗收口点按实回收集同摘（fix_gc_scene_
    /// step5_adjudicate）。
    @Published var attachmentNames: [String: String] = [:]

    func refreshAttachmentNames() {
        guard let json = try? lib?.attachmentNamesJson(),
              let data = json.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(
                with: data) as? [String: String] else { return }
        attachmentNames = dict
        touchManifest()
    }

    /// 附件清单 MIME 表缓存（fid → type，仅非空条
    /// 目）：判图清单优先的真值源（Web att_type_in_
    /// manifest 口径）——type 在位时以其为准（image/
    /// 开头即图、非图否决），缺失才回落扩展名判定。
    /// 原生 put 登记 type 恒空，本表通常只含导入项；
    /// load/导入后随文件名表一并刷新。
    @Published var attachmentTypes: [String: String] = [:]

    /// S9 延后入口：didLoad 后 0.3s 再刷类型表（首
    /// 帧先出列表）。reload 收尾统一经此，不再在首
    /// 帧前同步段直调 refreshAttachmentTypes。
    private func deferRefreshAttachmentTypes() {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.3) { [weak self] in
            self?.refreshAttachmentTypes()
        }
    }

    func refreshAttachmentTypes() {
        // S13 guard 点：指令点名「附件类型」即跳过
        // 本步（判图回落扩展名口径，列表照常出）。
        if OpsDirectives.cached().isDisabled(
            LaunchStep.attachTypes) {
            DiagLog.shared.logOnce(
                "ops-skip-attachtypes", .info,
                "OPS skip step=\(LaunchStep.attachTypes)")
            return
        }
        // 步痕只在加载期记（loadStepMark 守卫）：
        // didLoad 后本步是会话内刷新，再记会把哨兵
        // 步从「会话中」倒退回加载步、前台死亡被误
        // 判启动死亡。
        loadStepMark(LaunchStep.attachTypes)
        guard let json = try? lib?.attachmentTypesJson(),
              let data = json.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(
                with: data) as? [String: String] else { return }
        attachmentTypes = dict
        touchManifest()
    }

    /// 附件写入结果回路（批 A）：失败记 error 并回
    /// false 供调用点留痕——不再 try? 静默吞掉（块引
    /// 用着不存在的 fileId、附件永久缺失的源头）。
    /// name = 真实文件名（选图器/文件导入给出），非
    /// 空时随写入登记进清单（图片页标题查名来源）；
    /// 无名来源（粘贴图）传空串不登记。
    @discardableResult
    func putAttachment(_ id: String, _ data: Data,
                       name: String = "") -> Bool {
        if writeBlocked("attach") { return false }
        guard let lib else {
            DiagLog.shared.log(.error,
                "附件写入失败（库未打开）id=\(id)")
            ErrBadge.shared.addError(
                Lang.t("errbadge.attach_db_closed"))
            return false
        }
        do {
            try lib.putAttachment(id: id, data: data, name: name)
            if !name.isEmpty {
                attachmentNames[id] = name
                touchManifest()
            }
            // 选图回程预热（fix_card_edit_image_
            // transitions）：全部选图/导入流都经
            // 本写入单点——字节在手边时先解码入
            // 呈现缓存，呈现层呈新 fid 时缓存直
            // 达、首帧即图面（机制在 MediaDecode
            // .prime；非图字节解码失败不入缓存、
            // 无副作用）。
            MediaDecode.prime(fileId: id, data: data)
            return true
        } catch {
            DiagLog.shared.log(.error,
                "附件写入失败 id=\(id): \(error)")
            ErrBadge.shared.addError(
                Lang.t("errbadge.attach_failed"),
                detail: "\(error)")
            return false
        }
    }

    func attachmentCount() -> Int {
        guard let json = try? lib?.attachmentIdsJson(),
              let data = json.data(using: .utf8),
              let arr = try? JSONSerialization.jsonObject(
                with: data) as? [String] else { return 0 }
        return arr.count
    }

    func libraryHash() -> String {
        if let h = try? lib?.libraryHash() { return String(h) }
        return "-"
    }

    /// 只读校验（G14）：经 FFI 重读全库并重解析计数，
    /// 与内存列表篇数对照；纯读不写库。库未打开或读
    /// 失败返回 nil。计数口径（audit_perf_data
    /// F7 A-1）：count 为库内全量（含待删标记篇）——
    /// 内存列表 memos 不含待删篇，待删窗内两数恒差
    /// pending 数、曾被误读为数据不一致；现同回
    /// pending 拆分，消费方对照时先扣 pending。
    func verifyStore() -> (count: Int, pending: Int,
                           hash: String)? {
        guard let lib,
              let json = try? lib.listMemosJson()
        else { return nil }
        let (items, _) = Self.parse(json)
        let pending = items.filter {
            $0.deletedAtMs != nil
        }.count
        return (items.count, pending, libraryHash())
    }

    /// storage 直读全量 parse（fix_adjudicate_
    /// 0993_cells 格三）：与 reload/reloadStaged
    /// 同源（listMemosJson → parse）的真值面——
    /// 等价判读的参考集必须取被测路径的同一输
    /// 入；镜像派生集（BridgeReadTools.allMemos
    /// 的 memos+待删集 raw 重组）与 storage 可
    /// 静默分叉（镜像项 raw 的 deletedAt 标记与
    /// 落盘不一致时，镜像口径的「可见集」少数
    /// 于 storage 口径、等价步假红——0.9.93 装
    /// 机判读步 8 实证 17 vs 19）。库未开/读失
    /// 败回 nil，消费方如实判读不冒充空集。
    func storageParsedItems() -> [MemoItem]? {
        guard let lib,
              let json = try? lib.listMemosJson()
        else { return nil }
        return Self.parse(json).items
    }

    @Published var notice = ""

    /// 最近一次导出失败的原因（供备份页 toast 拼
    /// 「导出失败：{e}」，Web status.export_error
    /// 口径）；成功时清空。
    var lastExportError: String?

    /// 导出文件名（Web 口径）：此刻备份_<UTC 日期>.zip。
    func exportZip() -> URL? {
        // 实况挂点（权限批 §5.3）：整库导出起实况，
        // 函数出口统一收口（下方 defer 覆盖全部
        // return 路径，含库未打开的失败路）。
        let liveId = MomentLiveOps.shared.start(
            kind: .export, title: Lang.t("liveops.export"),
            step: Lang.t("liveops.running"), total: nil)
        defer {
            MomentLiveOps.shared.end(
                id: liveId,
                result: lastExportError == nil ? .ok : .failed,
                step: lastExportError == nil
                    ? Lang.t("liveops.done")
                    : Lang.t("liveops.failed"))
        }
        let dir = storeDir + "/exports"
        try? FileManager.default.createDirectory(
            atPath: dir, withIntermediateDirectories: true)
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "yyyy-MM-dd"
        // 文件名带时分秒（audit_full_20261129
        // C-3/E-14）：旧形态日粒度——同日两次导出
        // 同名覆写（先导出已分享/已存档的那份被
        // 悄悄换内容），且 exports 目录只增不减。
        // 现名含时刻、同日多份并存，成功出口再按
        // 名序（= 时序）只保留最近 3 份回收旧包。
        let tf = DateFormatter()
        tf.calendar = Calendar(identifier: .gregorian)
        tf.timeZone = TimeZone(secondsFromGMT: 0)
        tf.dateFormat = "HHmmss"
        let now = Date()
        let path = dir + "/此刻备份_\(f.string(from: now))"
            + "-\(tf.string(from: now)).zip"
        // lib == nil 守卫（批 A）：旧路 try lib?. 可选
        // 链不抛错、直落成功分支记 ok 并返回不存在的
        // 文件 URL——开库失败时救援导出恰不可用。
        guard let lib else {
            lastExportError = Lang.t("status.db_not_open")
            recordOp(kind: "export", ok: false, detail: "")
            DiagLog.shared.log(.error, "导出失败: 库未打开")
            ErrBadge.shared.addError(
                Lang.t("errbadge.export_failed"))
            return nil
        }
        do {
            try lib.exportBackup(zipPath: path)
            lastExportError = nil
            UserDefaults.standard.set(
                Date().timeIntervalSince1970,
                forKey: "lastExportTs")
            let url = URL(fileURLWithPath: path)
            recordOp(kind: "export", ok: true,
                     detail: url.lastPathComponent)
            DiagLog.shared.log(.info,
                "导出备份 \(url.lastPathComponent)")
            // 旧包回收（C-3）：同前缀 zip 按名序
            // 保留最近 3 份（含本份），余者删除；
            // 回收失败不扰导出成败、只记一行。
            let fm = FileManager.default
            let names = ((try? fm.contentsOfDirectory(
                atPath: dir)) ?? [])
                .filter { $0.hasPrefix("此刻备份_")
                    && $0.hasSuffix(".zip") }
                .sorted()
            if names.count > 3 {
                var pruned = 0
                for old in names.dropLast(3) {
                    if (try? fm.removeItem(
                        atPath: dir + "/" + old)) != nil {
                        pruned += 1
                    }
                }
                if pruned > 0 {
                    DiagLog.shared.log(.info,
                        "EXPORT prune old=\(pruned) keep=3")
                }
            }
            return url
        } catch {
            lastExportError = "\(error)"
            recordOp(kind: "export", ok: false, detail: "")
            DiagLog.shared.log(.error, "导出失败: \(error)")
            ErrBadge.shared.addError(
                Lang.t("errbadge.export_failed"),
                detail: "\(error)")
            return nil
        }
    }

    /// 备份操作记录（Web 口径）：存 20 条、成功失败都记；
    /// 条目 = 状态 + 类型 + 时刻 + 详情（成功为文件名）。
    struct BackupOp: Codable {
        var ts: Double
        var ok: Bool
        var kind: String  // export | import
        var detail: String
    }

    func recordOp(kind: String, ok: Bool, detail: String) {
        var ops = Self.loadOps()
        ops.insert(BackupOp(ts: Date().timeIntervalSince1970,
                            ok: ok, kind: kind, detail: detail),
                   at: 0)
        if let data = try? JSONEncoder().encode(
            Array(ops.prefix(20))) {
            UserDefaults.standard.set(data, forKey: "backupOpsV2")
        }
    }

    static func loadOps() -> [BackupOp] {
        guard let data = UserDefaults.standard.data(
                forKey: "backupOpsV2"),
              let ops = try? JSONDecoder().decode(
                [BackupOp].self, from: data) else { return [] }
        return ops
    }

    /// FFI 统计行 `memos=N attachments=M` 解析。
    static func parseStats(_ s: String) -> (Int, Int)? {
        var m: Int?
        var a: Int?
        for part in s.split(separator: " ") {
            let kv = part.split(separator: "=")
            guard kv.count == 2, let v = Int(kv[1]) else {
                continue
            }
            if kv[0] == "memos" { m = v }
            if kv[0] == "attachments" { a = v }
        }
        guard let m, let a else { return nil }
        return (m, a)
    }

    private var pendingImportPath: String {
        storeDir + "/import-pending.zip"
    }

    /// 暂存清理单点（audit_full_20261129 C-2）：
    /// 暂存包是用户整库数据的完整副本，旧形态只
    /// 在下一次 stage 开头顺手删——导入完成/失
    /// 败/确认取消后恒在盘上滞留到下次导入。现
    /// commit 全出口与确认取消点都经此收口。
    func discardStagedImport() {
        try? FileManager.default.removeItem(
            atPath: pendingImportPath)
    }

    /// 导入第一步（Web 口径）：先把所选文件暂存并整包
    /// 校验，校验通过才进入确认；失败直接报错、数据未动。
    /// 返回值只表达校验成败（BK-1 契约拆分）：校验统计
    /// 是附带产物，解析不出不许反转成败——旧契约以
    /// parseStats 的 nil 判失败，合法文件只因计数解析
    /// 失败被误报无效。stage 侧计数无人读、不设承载
    /// 字段（BK-2 清理）；计数对账在 commit 回读面。
    func stageImport(from picked: URL) -> Bool {
        let scoped = picked
            .startAccessingSecurityScopedResource()
        defer {
            if scoped {
                picked.stopAccessingSecurityScopedResource()
            }
        }
        try? FileManager.default.removeItem(
            atPath: pendingImportPath)
        do {
            // lib == nil 显式守卫（AUD-C-01，与
            // exportZip 同口径）：旧路可选链
            // 短路回空串、直落 return true——库未打
            // 开时任何包都「校验通过」，假成功。抛
            // 既有「库未打开」文案走下方 catch 的失
            // 败收口（Diag + ErrBadge + false）。
            guard let lib else {
                throw NSError(
                    domain: "Moment.Backup", code: 1,
                    userInfo: [
                        NSLocalizedDescriptionKey:
                            Lang.t("status.db_not_open")])
            }
            try FileManager.default.copyItem(
                at: picked,
                to: URL(fileURLWithPath: pendingImportPath))
            _ = try lib.validateBackup(
                zipPath: pendingImportPath)
            return true
        } catch {
            DiagLog.shared.log(.error,
                "导入校验失败: \(error)")
            ErrBadge.shared.addError(
                Lang.t("errbadge.import_failed"),
                detail: "\(error)")
            return false
        }
    }

    /// 导入提交结果（BK-1 契约拆分）：成败只由
    /// importBackup 本体决定；统计计数是附带产物，
    /// 解析不出时降级为「计数未知」（stats = nil），
    /// 不许反转成败。旧契约把两者耦合在 (Int, Int)?
    /// 里：计数解析失败（边沿 A）或提交后重载失败
    /// （边沿 B）都整体回 nil，消费方误报「导入失败
    /// （现有数据未动）」——数据其实已换。
    enum ImportOutcome {
        case success(stats: (Int, Int)?)
        case failure
    }

    /// 导入第二步：确认后整库替换（校验已过）。
    func commitStagedImport() -> ImportOutcome {
        // 暂存收口（C-2）：全出口（只读拦截/库未
        // 开/提交失败/成功）统一清暂存副本。
        defer { discardStagedImport() }
        if writeBlocked("import") { return .failure }
        // 实况挂点（权限批 §5.3）：整库替换（恢复
        // 类）起实况，成功/失败出口收口。
        let liveId = MomentLiveOps.shared.start(
            kind: .restore, title: Lang.t("liveops.import"),
            step: Lang.t("liveops.running"), total: nil)
        var importOk = false
        defer {
            MomentLiveOps.shared.end(
                id: liveId,
                result: importOk ? .ok : .failed,
                step: importOk
                    ? Lang.t("liveops.done")
                    : Lang.t("liveops.failed"))
        }
        // lib == nil 显式守卫（AUD-C-01，与
        // exportZip 同口径）：旧路可选链回
        // 空串直落成功收口——库未打开时整库根本
        // 没换却弹恢复成功，假成功。如实失败（与
        // 下方 catch 同形态三件：记账 + Diag +
        // ErrBadge）；位置在 liveId 建立后，defer
        // 以 importOk=false 收 .failed。
        guard let lib else {
            recordOp(kind: "import", ok: false, detail: "")
            DiagLog.shared.log(.error, "导入失败: 库未打开")
            ErrBadge.shared.addError(
                Lang.t("errbadge.import_failed"))
            return .failure
        }
        let result: String
        do {
            result = try lib.importBackup(
                zipPath: pendingImportPath)
        } catch {
            recordOp(kind: "import", ok: false, detail: "")
            DiagLog.shared.log(.error, "导入失败: \(error)")
            ErrBadge.shared.addError(
                Lang.t("errbadge.import_failed"),
                detail: "\(error)")
            return .failure
        }
        // 提交点：importBackup 成功即整库已换，成败、
        // 操作记录与实况收口都以此为准。其后的计数
        // 解析与呈现重载不在成败域内（BK-1 根治）。
        importOk = true
        // 媒体整库失效（feat_media_scheduling_
        // 4dim）：整库已换、旧库解码产物（双池/
        // 驻留/派生盘）整层作废 + 广播收敛，须在
        // 呈现重载前——新库同 fid 不同字节时各面
        // 不得呈旧库图（串图）。失效本身不入成败
        // 域（纯内存/派生层操作、无失败面）。
        MediaDecode.invalidateAllMedia(
            reason: "import")
        recordOp(kind: "import", ok: true,
                 detail: pickedImportName ?? "")
        DiagLog.shared.log(.info, "导入备份 \(result)")
        let stats = Self.parseStats(result)
        if stats == nil {
            DiagLog.shared.log(.warn,
                "IMPORT stats unparsed: \(result)")
        }
        // 呈现重载是提交后的独立故障面：失败只记
        // Diag + notice（数据已换、列表可能不是最新），
        // 不回滚成败、不再记 ok:false 覆盖真值。
        // lib 已由上方 AUD-C-01 守卫确立非空，
        // 直接重载（旧 if let 包装随守卫收敛）。
        do {
            try reload(lib: lib)
        } catch {
            DiagLog.shared.log(.error,
                "导入后重载失败: \(error)")
            DispatchQueue.main.async {
                self.notice = Lang.t(
                    "notice.import_reload_failed")
            }
        }
        return .success(stats: stats)
    }

    /// 备份重活队列（audit_perf_data_20261130
    /// F5）：导出/导入的整包 FFI（全篇解析 + 全
    /// 部附件字节 + 整 zip 组装）与暂存拷贝旧形
    /// 态在设置页点按里主线程同步执行——57MB
    /// 库下整包驻留与解析冻结数秒（E-4 线程
    /// 面）。三同步本体保留（救援页导出与契约
    /// 不动），设置页改走下列异步入口：本体在
    /// 本串行队列执行（两笔备份操作不并发——
    /// 防同秒导出同名覆写、导入换库与导出读
    /// 交叉），结果回主线程收口。本体内主线程
    /// 亲和面已逐一核过：DiagLog 自带跳板、
    /// ErrBadge add 已补主线程收口（MomentDiag
    /// F5）、实况走 ActivityKit 队列无关、记账
    /// 走 UserDefaults、reload 本就后台可跑
    /// （load 同路）、notice 自带 main 跳。
    private let backupQueue = DispatchQueue(
        label: "moment.backup", qos: .userInitiated)

    func exportZipAsync(
        completion: @escaping (URL?) -> Void) {
        backupQueue.async { [weak self] in
            let url = self?.exportZip()
            DispatchQueue.main.async {
                completion(url)
            }
        }
    }

    func stageImportAsync(
        from picked: URL,
        completion: @escaping (Bool) -> Void) {
        backupQueue.async { [weak self] in
            let ok = self?.stageImport(from: picked)
                ?? false
            DispatchQueue.main.async {
                completion(ok)
            }
        }
    }

    func commitStagedImportAsync(
        completion: @escaping (ImportOutcome) -> Void) {
        backupQueue.async { [weak self] in
            let outcome = self?.commitStagedImport()
                ?? .failure
            DispatchQueue.main.async {
                completion(outcome)
            }
        }
    }

    /// 桥快照恢复的结局（M3 backup_restore_
    /// snapshot）：restored 载恢复后对账值（在册
    /// 未删篇数 + libraryHash，FFI 直读口径，与
    /// 快照清单 appendManifest 的记账口径同
    /// 源）；failed 的 reason 只回阶段名（closed/
    /// readonly/validate/import/verify），细节
    /// 在 Diag 行。
    enum BridgeRestoreOutcome {
        case restored(count: Int, hash: String)
        case failed(reason: String)
    }

    /// 桥快照恢复提交点（M3，与用户导入同一条
    /// 链的内部同路：validateBackup 整包校验 →
    /// importBackup validate-then-swap 换库 →
    /// reload 呈现重载 → FFI 直读对账）。与用户
    /// 导入同一读取面：导入已无体积门、自产专用
    /// 面随裁定退役（fix_backup_zip_cap §六）。与
    /// commitStagedImport 的分工：后者吃暂存路
    /// 径 + 备份页记账/实况/统计回执；本路吃桥快
    /// 照 zip 路径，回执只走对账值，记账以
    /// recordOp(kind: import) 同账留痕。成败口
    /// 径沿 BK-1：换库成功即已恢复，其后 reload
    /// 失败只是呈现面故障、单独记行不反转成败
    /// （对账走 FFI 直读、不依赖 reload 后的内
    /// 存镜像）。
    func bridgeRestoreFromSnapshot(
        zipPath: String) -> BridgeRestoreOutcome {
        if writeBlocked("import") {
            return .failed(reason: "readonly")
        }
        guard let lib else {
            DiagLog.shared.log(.error,
                "BRIDGE restore failed: 库未打开")
            return .failed(reason: "closed")
        }
        do {
            _ = try lib.validateBackup(
                zipPath: zipPath)
        } catch {
            DiagLog.shared.log(.error,
                "BRIDGE restore validate failed: "
                + "\(error)")
            return .failed(reason: "validate")
        }
        let result: String
        do {
            result = try lib.importBackup(
                zipPath: zipPath)
        } catch {
            recordOp(kind: "import", ok: false,
                     detail: "bridge-snapshot")
            DiagLog.shared.log(.error,
                "BRIDGE restore import failed: "
                + "\(error)")
            return .failed(reason: "import")
        }
        recordOp(kind: "import", ok: true,
                 detail: "bridge-snapshot")
        DiagLog.shared.log(.info,
            "BRIDGE restore import \(result)")
        // 媒体整库失效（feat_media_scheduling_
        // 4dim）：与导入漏斗同点——快照恢复整库
        // 已换，旧库解码产物整层作废 + 广播收敛
        // 后再重载呈现，新库同 fid 不串旧图。
        MediaDecode.invalidateAllMedia(
            reason: "restore")
        do {
            try reload(lib: lib)
        } catch {
            DiagLog.shared.log(.error,
                "BRIDGE restore reload failed: "
                + "\(error)")
        }
        guard let json = try? lib.listMemosJson()
        else {
            return .failed(reason: "verify")
        }
        let (items, _) = Self.parse(json)
        let active = items.filter {
            $0.deletedAtMs == nil
        }.count
        return .restored(count: active,
                         hash: libraryHash())
    }

    var pickedImportName: String?

    /// 附件计数（Web 口径）：全部备忘 doc 顶层 attachment
    /// 块引用的 fileId 去重（不含库内孤儿附件）。
    func referencedAttachmentCount() -> Int {
        var ids = Set<String>()
        for m in memos {
            for b in m.blocks where b.type == "attachment" {
                let attrs = b.node["attrs"] as? [String: Any]
                    ?? [:]
                if let f = attrs["fileId"] as? String {
                    ids.insert(f)
                }
                let items = attrs["items"]
                    as? [[String: Any]] ?? []
                for it in items {
                    if let f = it["fileId"] as? String {
                        ids.insert(f)
                    }
                }
            }
        }
        return ids.count
    }

    /// 按 fileId 查真实文件名（图片页标题口径）：查
    /// 名序 = 附件清单（manifest）优先（Web att_
    /// name_in_manifest 同序）→ 扫各备忘块节点
    /// （attachment/gallery）带的名字 → 都无回
    /// nil（AUD-D-03 注释对齐：旧注「唯一真值源」
    /// 与实序不符——清单只是第一顺位）。
    func attachmentName(for fid: String?) -> String? {
        guard let fid else { return nil }
        if let n = attachmentNames[fid], !n.isEmpty {
            return n
        }
        for m in memos {
            for b in m.blocks {
                let attrs = b.node["attrs"] as? [String: Any]
                    ?? [:]
                if b.type == "attachment" {
                    if attrs["fileId"] as? String == fid,
                       let n = attrs["name"] as? String {
                        return n
                    }
                    let items = attrs["items"]
                        as? [[String: Any]] ?? []
                    for it in items
                        where it["fileId"] as? String == fid {
                        if let n = it["name"] as? String {
                            return n
                        }
                    }
                }
                if b.type == "gallery" {
                    let items = attrs["items"]
                        as? [[String: Any]] ?? []
                    for it in items
                        where it["fileId"] as? String == fid {
                        if let n = it["name"] as? String {
                            return n
                        }
                    }
                }
                if b.fileId == fid,
                   let n = b.node["name"] as? String {
                    return n
                }
            }
        }
        return nil
    }

    // ── 反向链接（Web wiki 口径）：他篇正文（跳过代码
    // 块子树、剥反引号段）出现 [[标题]] 即引用本篇；键 =
    // 标题去 # 后缀、去空白、小写；标题空/「无标题」无链。
    static func wikiKey(_ title: String) -> String {
        let t = title.trimmingCharacters(in: .whitespaces)
        if t.isEmpty || t == "无标题" { return "" }
        return (t.split(separator: "#").first
            .map(String.init) ?? t)
            .trimmingCharacters(in: .whitespaces)
            .lowercased()
    }

    /// 反链目标提取（Web wiki.rs 管线逐趟移植，二
    /// 轮 F12 整段重写）：① collect——递归收 text
    /// 叶，code 系子树（code/codeblock/fencedcode/
    /// inlinecode）整棵跳过，叶以 "\n" 拼源；② 反
    /// 引号 run 配对整段剥；③ 转义 \[[…]] 整段剔
    /// 除；④ 扫描 [[…]]。旧实现四分叉已除：管道式
    /// 不拆 |、转义未剔、反引号单字奇偶切分（双反
    /// 引号段内仍计、落单后全文被吞）、inner 含单
    /// ]/换行仍成键另加 200 字上限——全按 Web 语义
    /// 收口（200 字上限删除）。
    static func wikiTargets(
        inDoc doc: [[String: Any]]) -> Set<String> {
        var texts: [String] = []
        func walk(_ node: [String: Any]) {
            let ty = (node["type"] as? String ?? "")
                .lowercased()
            if ["code", "codeblock", "fencedcode",
                "inlinecode"].contains(ty) { return }
            if let t = node["text"] as? String {
                texts.append(t)
            }
            if let kids = node["children"]
                as? [[String: Any]] {
                kids.forEach(walk)
            }
            if let items = (node["attrs"]
                as? [String: Any])?["items"]
                as? [[String: Any]] {
                items.forEach(walk)
            }
        }
        doc.forEach(walk)
        let joined = texts.joined(separator: "\n")
        let clean = stripEscapedWiki(
            stripBacktickSpans(joined))
        return scanWikiTargets(clean)
    }

    /// 反引号 run 配对剥离（Web strip_backtick_spans
    /// 逐字移植）：i 处量 run 长、其后找同形 run 子
    /// 串——命中则 [i, 闭合 run 末) 整段删、从闭合
    /// 处续扫；未命中 i 前进 1（下一位以更短 run 重
    /// 试）。定界符只有 ASCII '`'，字符级与 Web 字
    /// 节级等价。
    private static func stripBacktickSpans(
        _ s: String) -> String {
        let chars = Array(s)
        let n = chars.count
        var out: [Character] = []
        var seg = 0
        var i = 0
        while i < n {
            if chars[i] == "`" {
                var run = 1
                while i + run < n && chars[i + run] == "`" {
                    run += 1
                }
                var close: Int? = nil
                var k = i + run
                while k + run <= n {
                    if Array(chars[k..<(k + run)])
                        == Array(chars[i..<(i + run)]) {
                        close = k
                        break
                    }
                    k += 1
                }
                if let close {
                    out.append(contentsOf: chars[seg..<i])
                    i = close + run
                    seg = i
                    continue
                }
            }
            i += 1
        }
        out.append(contentsOf: chars[seg..<n])
        return String(out)
    }

    /// 转义 \[[…]] 剔除（Web remove_escaped_wiki
    /// 逐字移植）：\[[ 起、inner 禁单 ]/换行、]] 闭
    /// 合才整段删；不成立则逐字保留。
    private static func stripEscapedWiki(
        _ s: String) -> String {
        let chars = Array(s)
        let n = chars.count
        var out: [Character] = []
        var seg = 0
        var i = 0
        while i < n {
            if chars[i] == "\\", i + 2 < n,
               chars[i + 1] == "[", chars[i + 2] == "[" {
                var j = i + 3
                var ok = true
                while j < n {
                    if chars[j] == "]" {
                        if j + 1 < n && chars[j + 1] == "]" {
                            break
                        }
                        ok = false
                        break
                    }
                    if chars[j] == "\n" || chars[j] == "\r" {
                        ok = false
                        break
                    }
                    j += 1
                }
                if ok && j < n {
                    out.append(contentsOf: chars[seg..<i])
                    i = j + 2
                    seg = i
                    continue
                }
            }
            i += 1
        }
        out.append(contentsOf: chars[seg..<n])
        return String(out)
    }

    /// [[…]] 目标扫描（Web wiki_targets_of_clean
    /// 逐字移植）：inner 禁单 ]/换行；拆 | 取目标、
    /// 带 | 时标签须非空、目标须非空（不成立也整段
    /// 消费）；键经 wikiTargetKey 归一。
    private static func scanWikiTargets(
        _ clean: String) -> Set<String> {
        let chars = Array(clean)
        let n = chars.count
        var out = Set<String>()
        var i = 0
        while i + 1 < n {
            if chars[i] == "[" && chars[i + 1] == "[" {
                var j = i + 2
                var ok = true
                while j < n {
                    if chars[j] == "]" {
                        if j + 1 < n && chars[j + 1] == "]" {
                            break
                        }
                        ok = false
                        break
                    }
                    if chars[j] == "\n" || chars[j] == "\r" {
                        ok = false
                        break
                    }
                    j += 1
                }
                if ok && j < n {
                    let inner = String(chars[(i + 2)..<j])
                    let parts = inner.split(
                        separator: "|", maxSplits: 1,
                        omittingEmptySubsequences: false)
                    let target = parts.first
                        .map(String.init) ?? ""
                    let labelOk = parts.count < 2
                        || !parts[1].isEmpty
                    if labelOk && !target.isEmpty {
                        let key = wikiTargetKey(target)
                        if !key.isEmpty {
                            out.insert(key)
                        }
                    }
                    i = j + 2
                    continue
                }
            }
            i += 1
        }
        return out
    }

    /// 目标键归一（Web wiki_title_key）：取首个 #
    /// 之前段 → trim → 小写。# 在首位时首段为空串
    /// （Rust split 语义）——与标题侧 wikiKey 分开
    /// 实现，后者的 Swift split 会吞首位空段。
    private static func wikiTargetKey(
        _ target: String) -> String {
        let head = target.firstIndex(of: "#")
            .map { String(target[..<$0]) } ?? target
        return head.trimmingCharacters(in: .whitespaces)
            .lowercased()
    }

    /// wiki 目标 → 备忘（标题经 wikiKey 归一后全等
    /// 匹配；MD 预览内 wiki 点按跳篇用）。
    func memo(forWikiTarget target: String) -> MemoItem? {
        let key = Self.wikiKey(target)
        guard !key.isEmpty else { return nil }
        return memos.first {
            Self.wikiKey($0.title) == key
        }
    }

    func backlinks(forTitle title: String,
                   excludeId: String) -> [MemoItem] {
        let key = Self.wikiKey(title)
        guard !key.isEmpty else { return [] }
        return memos.filter { m in
            m.id != excludeId
                && Self.wikiTargets(
                    inDoc: m.raw["doc"]
                        as? [[String: Any]] ?? [])
                    .contains(key)
        }
    }

    // ── 备忘头像（avatars 通道，值 = data URL 字符串，
    // 与 Web/ZIP 互通；空串缓存表示无头像） ──
    @Published var avatarCache: [String: String] = [:]

    func avatarDataURL(for id: String) -> String? {
        guard let v = avatarCache[id], !v.isEmpty else {
            return nil
        }
        return v
    }

    /// 头像首读在途集（同 id 去重：列表多行与编辑页
    /// 页眉可同篇并发首读，只走一趟 FFI）。
    private var avatarLoadsInFlight: Set<String> = []

    /// 头像加载（0.9.48 根治 S1 触发源）：FFI 读改
    /// 后台队列、主线程只回写缓存——旧实现是主线程
    /// 同步 FFI + 写 avatarCache（@Published），新
    /// 篇头像必未缓存，列表新行/编辑页页眉的
    /// onAppear 在转场中段同步付一趟 FFI 并引爆
    /// ListView 整趟归组重算。异步化后首帧只出占位
    /// （恐龙线稿），回写发布仍会引 ListView 一趟
    /// body，但归组已按版本缓存、是廉价读缓存（见
    /// fix_new_note_transition_round2）。在途期间被
    /// setAvatar 写过的值不覆盖；读到非空头像时经
    /// 既有 .momentAvatarChanged 通道通知 AvatarView
    /// 回读（空头像不发，避免无谓刷新）。
    func loadAvatar(for id: String) {
        if avatarCache[id] != nil { return }
        if avatarLoadsInFlight.contains(id) { return }
        avatarLoadsInFlight.insert(id)
        let lib = self.lib
        DispatchQueue.global(qos: .userInitiated).async {
            let t0 = CFAbsoluteTimeGetCurrent()
            let data = (try? lib?.avatarData(memoId: id))
                ?? Data()
            let ms = Int((CFAbsoluteTimeGetCurrent()
                - t0) * 1000)
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.avatarLoadsInFlight.remove(id)
                if self.createTraceActive {
                    self.createTraceAvatarMs = ms
                    DiagLog.shared.log(.info,
                        "CREATE avatar ms=\(ms)")
                }
                if self.avatarCache[id] != nil { return }
                let url = String(data: data,
                                 encoding: .utf8) ?? ""
                self.avatarCache[id] = url
                if !url.isEmpty {
                    NotificationCenter.default.post(
                        name: .momentAvatarChanged,
                        object: id)
                }
            }
        }
    }

    func setAvatar(for id: String, dataURL: String?) {
        if writeBlocked("attach") { return }
        let bytes = dataURL.map { Data($0.utf8) } ?? Data()
        // 结果侧（批 C）：写入成功才更新缓存/发通知/
        // 记成功行，失败记 error——不再 try? 后无条件
        // 记成功（意图冒充结果）。
        guard let lib else {
            DiagLog.shared.log(.error,
                "头像写入失败（库未打开）\(id)")
            return
        }
        do {
            try lib.setAvatar(memoId: id, data: bytes)
            avatarCache[id] = dataURL ?? ""
            NotificationCenter.default.post(
                name: .momentAvatarChanged, object: id)
            DiagLog.shared.log(.info, dataURL == nil
                ? "头像恢复默认 \(id)" : "头像已设置 \(id)")
        } catch {
            DiagLog.shared.log(.error,
                "头像写入失败 \(id): \(error)")
        }
    }

    /// haystack 缓存（audit_perf_data_20261130
    /// F1，G-12 余量根治）：补充扫描的拼装文本只
    /// 随备忘内容变——旧形态每键对全库非命中篇
    /// 现建一遍（递归 walk + join + 整串 lower-
    /// cased，O(全库文本量) 的构建开销逐键重付）。
    /// 本缓存以 memosVersion 为代：版本一变整表
    /// 作废（与归组缓存同据——内容变更必经
    /// touchMemos bump 是既有不变量），同代内每
    /// 篇至多建一次、跨查询复用；扫描本体仍逐篇
    /// contains（Web 子串口径不变，结果逐项等
    /// 价）。
    private var haystackCacheVersion: Int = -1
    private var haystackCache: [String: String] = [:]

    private func haystack(of memo: MemoItem) -> String {
        if haystackCacheVersion != memosVersion {
            haystackCacheVersion = memosVersion
            haystackCache = [:]
        }
        if let cached = haystackCache[memo.id] {
            return cached
        }
        let built = Self.searchHaystack(of: memo)
        haystackCache[memo.id] = built
        return built
    }

    /// 补充扫描候选索引（fix_scroll_arch_debt
    /// D1）：F1 缓存只免了 haystack 的逐键重建，
    /// 扫描本体仍逐篇 contains、每击键 O(全库
    /// 文本) 主线程同步——规模档下单键扫 ~MB
    /// 级文本。本索引把「可能命中集」先收窄到
    /// 候选再逐篇以同一 contains 验证：结果与
    /// 全扫逐项等价的构造论证——haystack 含
    /// needle ⇒ 含 needle 的每个字符（单字路）
    /// 与每个相邻字对（双字路），故真命中必在
    /// 候选内；候选逐一以原谓词 contains 复验，
    /// 假阳性全滤。索引以 memosVersion 为代
    /// （与 haystack 缓存同据），首查惰性全建
    /// （O(全库文本) 一次/代，与旧首扫建缓存
    /// 同量级），此后逐键只付候选验证。
    private var searchIndexVersion: Int = -1
    private var searchIndexUnigram: [Character: Set<String>] = [:]
    private var searchIndexBigram: [String: Set<String>] = [:]

    private func ensureSearchIndex() {
        if searchIndexVersion == memosVersion { return }
        searchIndexVersion = memosVersion
        searchIndexUnigram = [:]
        searchIndexBigram = [:]
        for m in memos {
            let chars = Array(haystack(of: m))
            for c in Set(chars) {
                searchIndexUnigram[c, default: []]
                    .insert(m.id)
            }
            if chars.count >= 2 {
                var grams = Set<String>()
                for i in 0..<(chars.count - 1) {
                    grams.insert(String(
                        [chars[i], chars[i + 1]]))
                }
                for g in grams {
                    searchIndexBigram[g, default: []]
                        .insert(m.id)
                }
            }
        }
    }

    /// 增量收窄账（同线 D1）：上一查询（同代）
    /// 的完整结果集。新查询以上一查询为前缀
    /// 时，补充命中必在旧结果内——haystack 含
    /// 新针 ⇒ 含旧针 ⇒ 该篇旧轮已命中（FTS 或
    /// 补充任一路），故只须在旧结果内验证，逐
    /// 键成本随结果集收缩。版本一变即弃（与
    /// 索引同据）；非前缀查询走索引路。
    private var searchNarrowVersion: Int = -1
    private var searchNarrowNeedle: String = ""
    private var searchNarrowResult: Set<String> = []

    /// 搜索路耗时账（同线 D1 量测面）：最近一
    /// 次 computeSearchHits 的 FTS 段 / 补充段
    /// 墙钟（ms）与补充候选规模，由 search()
    /// 与失效刷新的结果行同点带出（桥路静默
    /// 不读、不另记行）。
    private(set) var lastSearchPath:
        (ftsMs: Double, scanMs: Double, candidates: Int)
        = (0, 0, 0)

    /// 搜索路耗时后缀（结果行同点带出，D1 量测
    /// 面）：fts = FFI 命中路段、scan = 补充候
    /// 选验证段、cand = 实际逐篇验证篇数。
    private var searchPathSuffix: String {
        let p = lastSearchPath
        return " fts="
            + String(format: "%.1f", p.ftsMs) + "ms"
            + " scan="
            + String(format: "%.1f", p.scanMs) + "ms"
            + " cand=\(p.candidates)"
    }

    /// 补充扫描候选集（id 集；nil = 全集——空
    /// 针的旧口径 contains("") 恒真、全篇皆候
    /// 选）。收窄路优先（前缀扩展），否则索引
    /// 路（单字查 unigram、双字以上查 bigram
    /// 交集，任一 gram 无帖即空集）。
    private func supplementalCandidateIds(
        needle: String) -> Set<String>? {
        if searchNarrowVersion == memosVersion,
           !searchNarrowNeedle.isEmpty,
           needle.hasPrefix(searchNarrowNeedle) {
            return searchNarrowResult
        }
        let chars = Array(needle)
        if chars.isEmpty { return nil }
        ensureSearchIndex()
        if chars.count == 1 {
            return searchIndexUnigram[chars[0]] ?? []
        }
        var acc: Set<String>?
        for i in 0..<(chars.count - 1) {
            let g = String([chars[i], chars[i + 1]])
            guard let posting = searchIndexBigram[g]
            else { return [] }
            acc = acc.map { $0.intersection(posting) }
                ?? posting
            if acc?.isEmpty == true { return [] }
        }
        return acc ?? []
    }

    /// 搜索命中计算单点（P3）：FTS 加已加载
    /// memos 的 haystack 补充扫描，结果按 memos
    /// 序。库未开回 nil；FFI 失败抛错，由调用方
    /// 决定呈现（search 层记行/徽标，桥与失效刷
    /// 新静默收口）。匹配逻辑全仓一份，search、
    /// bridgeSearchIds、失效刷新三路共用。
    func computeSearchHits(query: String) throws -> [String]? {
        guard let lib else { return nil }
        let ftsT0 = CFAbsoluteTimeGetCurrent()
        let json = try lib.searchIdsJson(query: query)
        let data = json.data(using: .utf8)
        var hits = Set((try? JSONSerialization.jsonObject(
            with: data ?? Data())) as? [String] ?? [])
        let ftsMs = (CFAbsoluteTimeGetCurrent()
            - ftsT0) * 1000
        // 补充扫描（Web matches_search 口径）：FTS 只覆
        // 盖标题+正文 text，卡片 meta 白名单字段、attrs
        // 与条目的 url 不在其中——对已加载备忘的 raw 按
        // 同口径提取拼装文本做整串子串匹配，并入结果。
        // 注：附件文件名与卡片顶层 url Web 亦不匹配，
        // 不扩入（等价而非超过）。
        // 候选收窄（fix_scroll_arch_debt D1）：全扫改
        // 候选验证——候选由索引/增量收窄给出（真命中
        // 必在候选内的论证见 supplementalCandidateIds
        // 上方），逐篇仍以同一 contains 复验，结果与
        // 旧全扫逐项等价；等价由 home_scroll_perf 景
        // 的全扫对照探针在真机逐针锁（computeSearch-
        // HitsFullScan 为其对照源）。
        let needle = query.lowercased()
        let scanT0 = CFAbsoluteTimeGetCurrent()
        let candidates = supplementalCandidateIds(
            needle: needle)
        var verified = 0
        for m in memos where !hits.contains(m.id) {
            if let candidates,
               !candidates.contains(m.id) { continue }
            verified += 1
            if haystack(of: m).contains(needle) {
                hits.insert(m.id)
            }
        }
        let scanMs = (CFAbsoluteTimeGetCurrent()
            - scanT0) * 1000
        lastSearchPath = (ftsMs: ftsMs, scanMs: scanMs,
                          candidates: verified)
        let result = memos.map(\.id).filter {
            hits.contains($0)
        }
        // 增量收窄账更新：本轮（针，结果）为下轮
        // 前缀扩展的收窄源（空针不记——空针结果
        // 为全集、无收窄义）。
        if !needle.isEmpty {
            searchNarrowVersion = memosVersion
            searchNarrowNeedle = needle
            searchNarrowResult = Set(result)
        }
        return result
    }

    /// 全扫参考实现（fix_scroll_arch_debt D1 的
    /// 等价对照源）：computeSearchHits 在 D1 前
    /// 的原算法逐字保留（FTS + 全篇 haystack
    /// contains），只供 home_scroll_perf 景的等
    /// 价探针逐针比对——产品路径不走本函数。
    func computeSearchHitsFullScan(
        query: String) throws -> [String]? {
        guard let lib else { return nil }
        let json = try lib.searchIdsJson(query: query)
        let data = json.data(using: .utf8)
        var hits = Set((try? JSONSerialization.jsonObject(
            with: data ?? Data())) as? [String] ?? [])
        let needle = query.lowercased()
        for m in memos where !hits.contains(m.id) {
            if haystack(of: m).contains(needle) {
                hits.insert(m.id)
            }
        }
        return memos.map(\.id).filter {
            hits.contains($0)
        }
    }

    func search(_ q: String) {
        let query = q.trimmingCharacters(in: .whitespaces)
        // 命中集三同步（P3）：每条置 hits 的路径
        // 同步记 query 与当时 memosVersion，失效
        // 判定才有据；空查询三者同清。
        if query.isEmpty {
            searchHits = nil
            searchQuery = nil
            searchHitsVersion = -1
            return
        }
        guard let lib else {
            searchHits = []
            searchQuery = query
            searchHitsVersion = memosVersion
            DiagLog.shared.log(.error,
                "搜索失败（库未打开）")
            ErrBadge.shared.addWarn(
                Lang.t("errbadge.search_failed"))
            return
        }
        do {
            // 计算单点共用（P3）：lib 在位时不回
            // nil（nil 仅库未开，已由上方守卫排
            // 除），?? [] 仅作可选收口。
            searchHits = Set(try computeSearchHits(query: query) ?? [])
            searchQuery = query
            searchHitsVersion = memosVersion
            // 结果侧（批 C）：0 命中记一行（排障关键
            // 信号）；有命中走 logOnce 同查询只记首行
            // （G4/G7，Web log_once("search:{q}") 口
            // 径），逐键调用不刷屏。
            if searchHits?.isEmpty == true {
                DiagLog.shared.log(.info,
                    "搜索无结果 qlen=\(query.count)"
                    + searchPathSuffix)
            } else {
                DiagLog.shared.logOnce(
                    "search:\(query)", .info,
                    "APP search '\(query)' "
                    + "hits=\(searchHits?.count ?? 0)"
                    + searchPathSuffix)
            }
        } catch {
            // FFI 失败不再静默吞成空结果（批 C）。
            searchHits = []
            searchQuery = query
            searchHitsVersion = memosVersion
            DiagLog.shared.log(.error,
                "搜索失败: \(error)")
            ErrBadge.shared.addWarn(
                Lang.t("errbadge.search_failed"),
                detail: "\(error)")
        }
    }

    /// 桥只读搜索访问器（M1）：与 search(_:) 同口
    /// 径（FTS + raw 补充扫描、结果按 memos 序），
    /// 但不写 searchHits、不记 UI 侧日志/徽标——桥
    /// 调用不扰动界面状态。库未开或 FFI 失败回
    /// nil（与「搜过、无命中」的空数组区分）。
    func bridgeSearchIds(_ q: String) -> [String]? {
        let query = q.trimmingCharacters(
            in: .whitespaces)
        if query.isEmpty { return [] }
        // 计算单点共用（P3）：库未开回 nil、FFI
        // 失败抛错——桥口径两者同归 nil，try? 收口。
        return try? computeSearchHits(query: query)
    }

    /// Web walk_node/walk_value 口径的拼装文本：标题 +
    /// 节点 text（递归）+ attrs.text + attrs.url（非
    /// data:）+ attrs.items[].url/text + meta 白名单键。
    static func searchHaystack(of memo: MemoItem) -> String {
        var parts: [String] = [memo.title]
        func walkNode(_ n: [String: Any]) {
            if let t = n["text"] as? String { parts.append(t) }
            if let kids = n["children"] as? [[String: Any]] {
                kids.forEach(walkNode)
            }
            if let attrs = n["attrs"] as? [String: Any] {
                if let t = attrs["text"] as? String {
                    parts.append(t)
                }
                if let u = attrs["url"] as? String,
                   !u.hasPrefix("data:") {
                    parts.append(u)
                }
                if let items = attrs["items"]
                    as? [[String: Any]] {
                    for it in items {
                        if let u = it["url"] as? String,
                           !u.hasPrefix("data:") {
                            parts.append(u)
                        }
                        walkNode(it)
                    }
                }
            }
            if let meta = n["meta"] as? [String: Any] {
                for key in ["text", "title", "subtitle",
                            "source", "name", "label", "alt",
                            "description", "content", "url"] {
                    if let s = meta[key] as? String {
                        // url 键与 attrs 两处同口径滤
                        // data:（AUD-A-02 附记）：内嵌
                        // 数据 URL 非可搜文本且体积巨
                        // 大、会污染 haystack；meta 循
                        // 环原为唯一漏滤面。
                        if key == "url",
                           s.hasPrefix("data:") { continue }
                        parts.append(s)
                    }
                }
            }
        }
        (memo.raw["doc"] as? [[String: Any]] ?? [])
            .forEach(walkNode)
        return parts.joined(separator: "\n").lowercased()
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

// 数据层类型族（上帝文件拆分第二轮二次拆分自
// MomentLibrary.swift 迁出，纯搬移零行为变更）。
// BlockState + MemoItem + BootMode 整段迁出。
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
    /// 定案）：BlockRow 行盒 onGeometryChange 全块型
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
    /// 块顶在 editorContent 内容坐标中的位置（线E
    /// F4 单系，滚动恢复块顶表直认；非 Published——滚动每帧变化不触发重演算，
    /// 面板打开时读当前值）。
    var frameMinY: CGFloat = 0
    /// 行已物化实测旗（287 W13 Lazy 窗口化）：
    /// 行盒量测写点置位、恒不复位（height/帧
    /// 账随块存活）；未测行滚动恢复认估高派生
    /// 表，不拿默认 height/零帧冒充实测。
    var rowMeasured = false
    /// 窗帧活回报旗（滚动低风险批）：位置路
    /// winMin 非 nil 派发且几何门开时置位、
    /// 门关派发清位；nil→非 nil 开门拍据此
    /// 判（替代 onChange(rowGeometryLive)
    /// 刷新拍，逐帧不重复 bump 代次）。
    var geoWinLive = false
    /// 行实测宽（非 Published；拾起双轴缩放的宽度基
    /// 准，与 height 同路由 onGeometryChange 回报）。
    var rowW: CGFloat = 0
    /// 块左缘在 editorContent 内容坐标中的位置
    /// （independent 右栏为该栏自身空间坐标）。
    var frameMinX: CGFloat = 0
    /// 块左缘/顶在窗口（.global）坐标中的位置（跨栏
    /// 拖拽几何面，P-08）：editorScroll 空间只左栏
    /// 有祖先、两栏不可比，跨栏落点判定须全行同一
    /// 坐标系；由 BlockRow 行盒位置路与
    /// frameMinX 同点以 frame(in: .global) 回报
    /// （几何门开期/首帧，门关不查 global）。
    /// 非 Published（量测面不触发重演算，同口径）。
    /// 未回报判据：!rowMeasured（首帧位置路
    /// 同点置位；rowW 只认行宽、不再兼任窗帧
    /// 有效哨兵——尺寸路与位置路分派发后两值
    /// 到达序不定，旧哨兵会误认陈旧 winMin）。
    var winMinX: CGFloat = 0
    var winMinY: CGFloat = 0
    /// 卡面量测通道（U2 地基，矩阵 §6.1）：卡面在
    /// editorContent 内容坐标中的帧（minX/minY/W/H）与
    /// 面半径派生回读。回报分工：行级面块型（面 ≡
    /// 行槽）由 BlockRow 行盒两路与 frameMinX
    /// 同点回报（半径入尺寸快照、面型切换随
    /// 变）；image/gallery 的面在行内分支
    /// （内缩后卡槽）由分支面两路回报。
    /// 非 Published（量测面不触发重演算，与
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
    /// MD 预览墨迹界（预览坐标系，非 Published
    /// 量测面）：拾起框留白归一的墨迹界——子块
    /// 墨迹并集（MdPreviewView 单点入账：无面
    /// 型 heading/rich/list 经 fitWidth 随文本
    /// 收宽、math 认居中面帧、divider 认线本
    /// 体，体检线3 A6；旧账以子块满宽帧 maxX
    /// 入账，满宽型框满宽罩面）。未回报判据：
    /// mdContentW == 0。
    var mdContentMinX: CGFloat = 0
    var mdContentMinY: CGFloat = 0
    var mdContentW: CGFloat = 0
    var mdContentH: CGFloat = 0
    /// 公式面帧账（mdPreview 坐标系，键 =
    /// tex+源起点）：MdMathView 面本体几何回
    /// 写，MdPreviewView 入账时以面帧替满宽
    /// 居中帧。非 Published 量测面。
    @Published var mdMathFaceFrames:
        [String: CGRect] = [:]
    /// 表格 cell 帧账（mdPreview 坐标系，键 =
    /// cell 序位行主序）：MdTableCellView 几何
    /// 回写，块级点按按 cell 帧定 cell（线 X
    /// 项5）。量测面、非 Published（只在点按
    /// 时读）。
    var mdTableCellFrames: [Int: CGRect] = [:]
    /// 预览子块帧账（mdPreview 坐标系，键 =
    /// 顶层子块序位）+ 预览盒窗原点：MdPreview-
    /// View FrameStore 几何回写（与 cell 帧同
    /// 形），模拟器景按产品几何算点按目标
    /// （代码面 SwiftUI Text 无 UIKit 承载可
    /// 寻）。量测面、非 Published。
    var mdPreviewSubFrames: [Int: CGRect] = [:]
    /// 预览盒宿主视图（弱引用，A 案删几何
    /// 回调群）：窗原点点按/景读时现 convert，
    /// 不再 onGeometryChange 逐帧回写。
    weak var mdPreviewHostView: UIView?
    var mdPreviewGlobalOrigin: CGPoint {
        guard let v = mdPreviewHostView else {
            return .zero
        }
        return v.convert(CGPoint.zero, to: nil)
    }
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
    /// 文本族（2026-12-22 用户裁定全删长按拾起，
    /// 推翻 2026-12-09 两套分工）：内容可打字/成列
    /// 且非代码块——长按归原生选区、删除只经键盘；
    /// codeBlock/divider 归卡族保留拾起，未知型不
    /// 入本族保留拾起（保真兜底删除路）。
    var isTextFamily: Bool {
        ((isText && type != "codeBlock") || isList
            || type == "list-item")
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
    /// 块级代码语言（attrs.lang 归一读，I2）。
    var codeLang: String? { Self.atomLang(node) }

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
    var calloutBg: Color {
        T.mdFaceCalloutBg(
            calloutVariant,
            tone: BlockStyleStore.shared.tokens
                .callout.calloutTone)
    }

    init(node: [String: Any]) {
        self.node = node
        id = node["id"] as? String ?? UUID().uuidString
        let kids = node["children"] as? [[String: Any]] ?? []
        // joined 坐标账（行内原子）：quote/
        // callout/codeBlock 行内原子在 text/runs/attributed
        // 三面恒占一格 U+FFFC（attachment 占位
        // 字），光标跨原子/删除/拆并/斜杠偏移全
        // 按一格计；原子正文只活在 _atom 原节点
        // 与 plainText 展开面。未知 typed 节点仍
        // 按任务32不透明占位显纯文本（保真降级、
        // 不冒充真面）；link 子文本仍按既有口径
        // 不入（行为等价不动）。
        let joined = kids.map { c -> String in
            if Self.isInlineAtom(c) {
                return Self.atomPlaceholder
            }
            if let t = c["text"] as? String,
               !Self.isOpaqueAtom(c) {
                return t
            }
            return Self.isOpaqueAtom(c)
                ? Self.atomPlainText(c) : ""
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

    /// 不透明原子判定（旧端保真，任务32，与 core
    /// is_opaque_atom 同口径）：行内序列里带 type
    /// 且非 link 的子节点——本端不理解其语义，恒
    /// 以占位 run 承载（显纯文本、原节点随 _atom
    /// 往返），编辑保存不丢节点不丢字。
    static func isOpaqueAtom(_ c: [String: Any]) -> Bool {
        guard let t = c["type"] as? String else {
            return false
        }
        return t != "link"
    }

    /// 行内原子一格占位字（attachment 载体字，
    /// 与行内公式同字）：text/runs/attributed
    /// 三面同账，禁止把原子正文展开进任一面
    /// （展开即偏移账分叉，见 init joined 注）。
    static let atomPlaceholder = "\u{FFFC}"

    /// 行内原子判定（2026-12-12 用户裁定除表
    /// 格外全型原子化，型集单源 BlockKind.
    /// inlineAtomTypes + 别名读面）：集内子节
    /// 点升真渲染面（InlineAtomFace 逐型）；
    /// table 恒块级、卡块冻结、其余 typed 子
    /// 节点维持不透明占位保真。代码臂内容门：
    /// 单行才升格（core validate 同判、无语言
    /// 字段）——多行嵌段 codeBlock 维持不透明
    /// 占位显纯文本保真，不冒充短代码面、不
    /// 丢字；空内文升格（面可见可点删改，斜
    /// 杠种子/子编辑恒非空、空只来自导入）。
    /// core 白名单并行扩集未合入前，本判定即
    /// iOS 面型集，合流以 core 定形对账。
    static func isInlineAtom(_ c: [String: Any])
        -> Bool {
        guard let t = BlockKind.canonicalAtomType(c)
        else { return false }
        // 字面型单行门（core validate 同判）：
        // codeBlock/mathBlock/formula 多行不升
        // 格、不透明保真（多行归块级）。
        guard t == "codeBlock" || t == "mathBlock"
                || t == "formula"
        else { return true }
        let body = atomPlainText(c)
        return !body.contains("\n")
            && !body.contains("\r")
    }

    /// 含原子 run 判据单点（F1，Web has_inline_
    /// atom 同口径：任意 typed 非 link 子节点，
    /// 真原子与不透明原子同入）：mdKind 预览门
    /// 与导出 isMdSource 共用——含原子段 text
    /// 只剩占位/展开面，MD 解析树无 runs/_atom
    /// 通道，进树即原子正文丢只剩 U+FFFC。
    var hasAtomRun: Bool {
        runs.contains {
            $0["_atom"] as? [String: Any] != nil
        }
    }

    /// 原子 callout 变体（节点形单点：顶层
    /// calloutType 优先、attrs 兜底，与块级
    /// calloutVariant 同读法；非法值回 note）。
    static func atomVariant(_ c: [String: Any])
        -> String {
        var v = c["calloutType"] as? String
        if v == nil,
           let attrs = c["attrs"] as? [String: Any] {
            v = attrs["calloutType"] as? String
        }
        let l = (v ?? "note").lowercased()
        return ["note", "warning", "tip",
                "important", "caution"].contains(l)
            ? l : "note"
    }

    /// 代码语言归一单点（core normalize_code_lang
    /// 同口径镜像，静态锁对账）：info 首词、大小写
    /// 保留；空/反引号/引号尖括号/控制字符/超 64
    /// 回 nil 无语言。
    static func normalizeCodeLang(
        _ raw: String?) -> String? {
        guard let tok = raw?.split(
            whereSeparator: { $0.isWhitespace })
            .first.map(String.init),
              !tok.isEmpty, tok.count <= 64,
              !tok.contains(where: {
                  $0.unicodeScalars.contains {
                      CharacterSet.controlCharacters
                          .contains($0)
                  } || "`\"'<>&".contains($0)
              })
        else { return nil }
        return tok
    }

    /// 节点代码语言（attrs.lang 归一读；存量无键
    /// 恒 nil，块级与原子同读法）。
    static func atomLang(
        _ c: [String: Any]) -> String? {
        normalizeCodeLang(
            (c["attrs"] as? [String: Any])?["lang"]
                as? String)
    }

    /// 子编辑语言 chip 集（core CODE_LANG_CHIPS
    /// 同序镜像，静态锁对账；集外当前值面板承接）。
    static let codeLangChips = [
        "rust", "swift", "python", "javascript",
        "typescript", "go", "java", "c", "cpp",
        "html", "css", "json", "markdown", "bash",
        "sql", "kotlin",
    ]

    /// 行内原子节点构造单点（斜杠插入共用）：
    /// act → 规范节点形逐型映射在
    /// MomentAtomKind.makeAtomNode（heading
    /// attrs.level/todo attrs.checked/列表
    /// list-item/媒体空源/divider 装饰字/codeBlock
    /// attrs.lang），旧端以不透明占位保真读之。
    static func makeInlineAtom(type: String,
                               text: String = "",
                               variant: String = "note",
                               id: String? = nil,
                               children: [[String: Any]]? = nil,
                               lang: String? = nil)
        -> [String: Any] {
        makeAtomNode(act: type, body: text,
                     variant: variant, id: id,
                     children: children, lang: lang)
    }

    /// 原子 run 构造单点：text 恒一格占位字、
    /// 原节点随 _atom 往返（childrenFrom 见占
    /// 位字逐字还原原节点）。
    static func inlineAtomRun(_ node: [String: Any])
        -> [String: Any] {
        ["text": atomPlaceholder, "_atom": node]
    }

    /// 纯文本展开面（摘要/系统面/估高消费）：
    /// runs 逐段展开，原子段以原子正文代占位
    /// 字；runs 空（卡面等）回 text 摘占位字。
    /// 编辑坐标面恒用 text，本面禁止入偏移账。
    var expandedText: String {
        if runs.isEmpty {
            return text.replacingOccurrences(
                of: Self.atomPlaceholder, with: "")
        }
        return runs.map { r in
            if let a = r["_atom"] as? [String: Any] {
                return Self.atomBodyText(a)
            }
            return (r["text"] as? String ?? "")
                .replacingOccurrences(
                    of: Self.atomPlaceholder, with: "")
        }.joined()
    }

    /// 原子纯文本（递归 children，与 core
    /// Node.plain_text 同形：自身 text + 子递归）。
    static func atomPlainText(_ c: [String: Any]) -> String {
        var out = c["text"] as? String ?? ""
        for k in c["children"] as? [[String: Any]] ?? [] {
            out += atomPlainText(k)
        }
        return out
    }

    static func runsFrom(children: [[String: Any]])
        -> [[String: Any]] {
        var out: [[String: Any]] = []
        for (ci, c) in children.enumerated() {
            if isInlineAtom(c) {
                // 真原子：一格占位 + 原节点（面由
                // Marks.attributed 以 attachment
                // 渲染，坐标账见 atomPlaceholder）。
                // 无 id 原子（core MD 导入形 id 由
                // 导入方补、存量可缺）：确定性补 id
                // （位序+正文哈希，同输入同 id，子
                // 编辑按 id 定位不串原子；落盘后即
                // 恒定身份）。
                var node = c
                if (node["id"] as? String ?? "")
                    .isEmpty {
                    var h: UInt64 = 1469598103934665603
                    for u in atomPlainText(c).utf8 {
                        h = (h ^ UInt64(u))
                            &* 1099511628211
                    }
                    node["id"] = "a-imp-\(ci)-"
                        + String(h, radix: 16)
                }
                out.append(inlineAtomRun(node))
            } else if isOpaqueAtom(c) {
                out.append([
                    "text": atomPlainText(c),
                    "_atom": c,
                ])
            } else if let t = c["text"] as? String {
                _ = t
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
        // 键全集（F1）：highlight/wiki/sup/sub
        // 曾缺席——斜杠/物化只改高亮时误判未改、
        // flushedNode 带回旧 children 不落盘。
        let keys = ["text", "bold", "italic", "underline",
                    "strikethrough", "code", "highlight",
                    "wiki", "sup", "sub"]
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
            // 原子占位身份比对（任务32）：一方有
            // _atom 另一方无、或原节点不等，即变更
            // （防 flushedNode 误判未改而带回旧
            // children 吞编辑）。
            let aa = a[i]["_atom"] as? [String: Any]
            let ba = b[i]["_atom"] as? [String: Any]
            if (aa == nil) != (ba == nil) {
                return false
            }
            if let aa, let ba,
               !NSDictionary(dictionary: aa)
                .isEqual(to: ba) {
                return false
            }
        }
        return true
    }

    /// runs → 模型 children：连续同 _link 段重组为 link
    /// 节点（attrs.url），不透明原子占位段还原原节点
    /// （任务32），其余段直出（剥私有键）。
    static func childrenFrom(runs: [[String: Any]])
        -> [[String: Any]] {
        // 原子段预合并：编辑穿过占位文本时回读可能
        // 把同一原子拆成「原子段+普通段+原子段」
        // （键入属性不继承 _atom）——同身份原子段
        // 夹普通段时普通段文本并回原子，不复制节
        // 点不丢字。身份 = type+id（无 id 时 type+
        // 原文）。
        func atomKey(_ r: [String: Any]) -> String? {
            guard let a = r["_atom"] as? [String: Any]
            else { return nil }
            let t = a["type"] as? String ?? ""
            let id = a["id"] as? String ?? atomPlainText(a)
            return t + "|" + id
        }
        var merged: [[String: Any]] = []
        var j = 0
        while j < runs.count {
            if let key = atomKey(runs[j]) {
                var text = runs[j]["text"] as? String ?? ""
                var k = j + 1
                while k < runs.count {
                    if atomKey(runs[k]) == key {
                        text += runs[k]["text"] as? String ?? ""
                        k += 1
                    } else if atomKey(runs[k]) == nil,
                              k + 1 < runs.count,
                              atomKey(runs[k + 1]) == key {
                        text += runs[k]["text"] as? String ?? ""
                        k += 1
                    } else {
                        break
                    }
                }
                var r = runs[j]
                r["text"] = text
                merged.append(r)
                j = k
            } else {
                merged.append(runs[j])
                j += 1
            }
        }
        let runs = merged
        var out: [[String: Any]] = []
        var i = 0
        while i < runs.count {
            if let atom = runs[i]["_atom"] as? [String: Any] {
                // 占位字不入数据：真原子段 text 恒
                // 一格占位（未改）；预合并夹入的普
                // 通文本与占位字混排时摘占位字后
                // 按改过文本回收（不把 FFFC 落盘）。
                let raw = runs[i]["text"] as? String ?? ""
                let text = raw == atomPlaceholder
                    ? atomPlainText(atom)
                    : raw.replacingOccurrences(
                        of: atomPlaceholder, with: "")
                if !text.isEmpty
                    || raw == atomPlaceholder {
                    if text == atomPlainText(atom) {
                        // 未改：原节点逐字带回
                        // （calloutType/attrs/id 全保）。
                        out.append(atom)
                    } else {
                        // 改过占位文本：身份字段全保，
                        // 正文位逐型写回单点（媒体
                        // items/divider 装饰位不被
                        // children 覆写冲掉）。
                        out.append(atomWithBody(
                            atom, body: text))
                    }
                }
                // 占位文本删空 = 用户整删原子，节点
                // 随删（与 Web contenteditable=false
                // 整删同口径）。
                i += 1
                continue
            }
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
    /// 笔记锁定（Memo JSON `locked` 可选布尔同
    /// pinned 形，缺失=false，访问门非加密）：
    /// 存储字段为单一真源——makeItem 解析入、
    /// 编辑器翻转写、persist 落键/摘键回 raw
    /// （不另设 raw 计算形双声明）。遮蔽判据认
    /// NoteLockSession.isMasked 单点（会话解锁
    /// 态不入本字段、不落盘）；桥/插件读面据
    /// 此拒绝正文（note_locked），列表只回标题
    /// 与锁定标记。
    var locked: Bool = false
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
        // 展开面：原子占位字不入摘要（plainText
        // 单点展开原子正文）。
        blocks.first(where: {
            $0.isText && !$0.expandedText.isEmpty
        })?.expandedText ?? ""
    }
    var updatedDate: Date { Clock.parseISO(updatedAt) ?? Date() }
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

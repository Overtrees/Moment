// MomentSingleHostProto.swift：波0 单宿主判
// 别原型（系统行为整替方案 §10/波0，用户
// 2026-12-29 裁定单宿主主轴、p95≤16.7
// 门）。整篇编译、整篇回退、只读判别面：
// 种子 mix/studio 同构篇整篇属性串+附件入
// 单 UITextView 自滚动（TextKit2 视口布局
// 显式构造），与现行多宿主逐块子树同篇
// ABBA 量帧判别。双键默认关、桥白名单：
// moment.singleHostProto 手动开单宿主面；
// moment.singleHostMeasure 与
// moment.scrollArmMeasure 同置驱动 ABBA
// 自动翻 proto 键（MomentScrollArm 驱动），
// 跑完/abort 强制关 proto 键。资格三重：
// 开关 ∧ seedKind∈{mix,studio} ∧ 单列
// !wide；编译期型别资格不过整篇回退记
// Diag SINGLEHOST fallback（编译面）；非
// 种子永不入。只读面不涉 reveal/选区/组
// 字（波3 整替面），不为光标下扩 2 行
// target 留账（妥协退役、纯系统揭示口径）。
// 真机量帧待判别包，本文件不冒充达标。
import Foundation
import SwiftUI
import UIKit

enum SingleHostGate {
    static let protoKey = "moment.singleHostProto"
    static let measureKey =
        "moment.singleHostMeasure"
    static var protoOn: Bool {
        UserDefaults.standard.bool(forKey: protoKey)
    }
    static var measureOn: Bool {
        UserDefaults.standard.bool(forKey: measureKey)
    }
    static func setProto(_ v: Bool) {
        UserDefaults.standard.set(v, forKey: protoKey)
    }
    static func setMeasure(_ v: Bool) {
        UserDefaults.standard.set(
            v, forKey: measureKey)
    }
    /// 种子资格单点：mix/studio 同构篇才入
    /// 原型（量帧判据认此两篇），余篇永不入。
    static func seedEligible(_ seedKind: String)
        -> Bool {
        seedKind == "mix" || seedKind == "studio"
    }
}

/// 原型面登记表：量帧驱动逐会话重捕获表
/// 面与读会话行字段（faceN/attrLen/
/// mathPending/rebuilds/fallback/hostKind/
/// tk2/viewportLen/contentH）的单点。弱引
/// 用表面，臂切换旧面自失效不悬空。
final class SingleHostRegistry {
    static let shared = SingleHostRegistry()
    weak var surface: UITextView?
    var faceN = 0
    var attrLen = 0
    var mathPending = 0
    var foldingN = 0
    var fallback = "-"
    var hostKind = "tk2"

    /// 编译账登记单点：资格判与承载更新同
    /// 认本点。回退时原型面不入席、承载
    /// apply 不触发，旧账只在 apply 登记致
    /// 驱动会话行 fallback/hostKind 读陈
    /// 旧值（295 判读红伴生缺陷）；资格判
    /// 当拍登记回退账，hostKind 标 fallback
    /// 与 tk2 真面分账，驱动认回退宿主滚。
    func noteCompile(
        _ result: SingleHostCompile.Result) {
        faceN = result.faceN
        mathPending = result.mathPending
        foldingN = result.foldingN
        fallback = result.fallback ?? "-"
        attrLen = result.attr.length
        hostKind = result.fallback == nil
            ? "tk2" : "fallback"
    }

    /// 表面登记（noteSurface）：承载创建/
    /// 更新时登记当前单宿主面，驱动认此面
    /// 滚（不沿 superview 链猜滚动面）。
    func noteSurface(_ tv: UITextView) {
        surface = tv
    }

    /// 会话行快照（驱动 report 消费）：tk2
    /// 认 textLayoutManager 在位（显式 TK2
    /// 构造的运行时见证），viewportLen 认
    /// 视口布局控制器可见字符长（视口布局
    /// 真在工作的判读面），contentH 认滚动
    /// 内容高。
    func snapshot() -> (
        hostKind: String, tk2: Int,
        viewportLen: Int, contentH: Int,
        faceN: Int, attrLen: Int,
        mathPending: Int, foldingN: Int,
        fallback: String) {
        guard let tv = surface else {
            return (hostKind, 0, -1, 0, faceN,
                    attrLen, mathPending, foldingN,
                    fallback)
        }
        let lm = tv.textLayoutManager
        var viewportLen = -1
        if let lm,
           let range = lm.textViewportLayoutController
               .viewportRange,
           let storage = lm.textContentManager
               as? NSTextContentStorage {
            let doc = storage.documentRange
            viewportLen = storage.offset(
                from: range.location,
                to: range.endLocation)
            _ = doc
        }
        return (hostKind, lm != nil ? 1 : 0,
                viewportLen,
                Int(tv.contentSize.height),
                faceN, attrLen, mathPending,
                foldingN, fallback)
    }
}

extension EditorView {
    /// 单宿主资格三重 + 编译资格：开关 ∧
    /// 种子 ∧ 单列 ∧ 整篇编译无回退。编译认
    /// 签名缓存，body 逐轮判读命中零重编
    /// 译；文宽认视口宽扣左右内距令牌（与
    /// 承载 textContainerInset 同账）。
    var singleHostEligible: Bool {
        guard singleHostProto, !ui.wide,
              SingleHostGate.seedEligible(
                  Library.seedKind(
                      for: editor.item.id)),
              ui.viewW > 0 else { return false }
        let result = SingleHostCompile.compile(
            editor: editor,
            textWidth: singleHostTextWidth,
            dark: colorScheme == .dark)
        SingleHostRegistry.shared
            .noteCompile(result)
        return result.fallback == nil
    }

    var singleHostTextWidth: CGFloat {
        max(40, ui.viewW
            - duoChrome.editorContentLeadingPad
            - duoChrome.editorContentTrailingPad)
    }

    /// 单宿主判别面（只读）：整篇单串入单
    /// UITextView 自滚动，几何认现行顶/底
    /// 距与左右内距令牌；滚动回报喂
    /// updateScrollY 同单点（页眉紧凑/帧量
    /// 测同账），表面登记进 scrollViewByKey
    /// 与原型登记表供驱动重捕获。
    var singleHostArea: some View {
        SingleHostAreaView(
            mathVersion: MathImageStore.shared.version,
            content: SingleHostProtoView(
            editor: editor,
            textWidth: singleHostTextWidth,
            dark: colorScheme == .dark,
            topInset: editorTopPadNow + 7,
            bottomInset: duoChrome
                .editorBottomPad(dual: false),
            leadingPad: duoChrome
                .editorContentLeadingPad,
            trailingPad: duoChrome
                .editorContentTrailingPad,
            onScrollY: { y in updateScrollY(y) },
            mathVersion: MathImageStore.shared.version,
            onSurface: { [weak ui] tv in
                SingleHostRegistry.shared
                    .noteSurface(tv)
                guard let ui else { return }
                if ui.scrollViewByKey["single"]?.sv
                    !== tv {
                    let box = EditorUI.WeakScrollBox()
                    box.sv = tv
                    ui.scrollViewByKey["single"] = box
                }
            }))
        .transition(.identity)
    }
}

/// 单宿主承载：显式 TextKit2 三件套
/// （NSTextContentStorage +
/// NSTextLayoutManager + NSTextContainer
/// widthTracksTextView）喂
/// UITextView(frame:textContainer:)；禁触
/// tv.layoutManager（触即回退 TextKit1、
/// 视口布局判别作废）。只读：isEditable/
/// isSelectable 恒关，自滚动恒开。不预跑
/// ensureLayout 全文——视口布局只排可见
/// 段正是判别对象，预排全文即自毁判据。
struct SingleHostProtoView: UIViewRepresentable {
    var editor: EditorModel
    var textWidth: CGFloat
    var dark: Bool
    var topInset: CGFloat
    var bottomInset: CGFloat
    var leadingPad: CGFloat
    var trailingPad: CGFloat
    var onScrollY: (CGFloat) -> Void
    var mathVersion: Int
    var onSurface: (UITextView) -> Void

    final class Coordinator: NSObject,
        UITextViewDelegate {
        let storage = NSTextContentStorage()
        let layoutManager = NSTextLayoutManager()
        let container: NSTextContainer
        weak var tv: UITextView?
        var onScrollY: (CGFloat) -> Void = { _ in }
        var lastTextWidth: CGFloat = 0
        var lastDark: Bool?
        var lastAttrLen = -1
        var lastMathVersion = -1

        override init() {
            container = NSTextContainer(
                size: CGSize(
                    width: 0,
                    height: CGFloat
                        .greatestFiniteMagnitude))
            super.init()
            container.widthTracksTextView = true
            container.lineFragmentPadding = 0
            layoutManager.textContainer = container
            storage.addTextLayoutManager(
                layoutManager)
        }

        func scrollViewDidScroll(
            _ scrollView: UIScrollView) {
            // 探针口径换算：updateScrollY 认探
            // 针 minY（随下滚减小），单宿主认
            // -contentOffset.y 同向同账，基线
            // 捕获制吸收恒定差。
            onScrollY(-scrollView.contentOffset.y)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UITextView {
        let coord = context.coordinator
        let tv = UITextView(
            frame: .zero,
            textContainer: coord.container)
        tv.isEditable = false
        tv.isSelectable = false
        tv.isScrollEnabled = true
        tv.backgroundColor = .clear
        tv.textContainerInset = .zero
        tv.delegate = coord
        tv.accessibilityIdentifier =
            "editor.singleHostProto"
        coord.tv = tv
        coord.onScrollY = onScrollY
        apply(tv, coord: coord)
        return tv
    }

    func updateUIView(_ tv: UITextView,
                      context: Context) {
        let coord = context.coordinator
        coord.onScrollY = onScrollY
        apply(tv, coord: coord)
    }

    /// 几何与编译喂入单点：contentInset 顶
    /// editorTopPadNow+7、底 editorBottomPad
    /// （调用面传入同令牌），左右内距认
    /// textContainerInset；文宽/明暗变重编
    /// 译（签名缓存内判真重编），串变才写
    /// storage（滚动期零存储写）。
    private func apply(_ tv: UITextView,
                       coord: Coordinator) {
        let inset = UIEdgeInsets(
            top: topInset, left: 0,
            bottom: bottomInset, right: 0)
        if tv.contentInset != inset {
            tv.contentInset = inset
            tv.verticalScrollIndicatorInsets = inset
        }
        let tcInset = UIEdgeInsets(
            top: 0, left: leadingPad,
            bottom: 0, right: trailingPad)
        if tv.textContainerInset != tcInset {
            tv.textContainerInset = tcInset
        }
        onSurface(tv)
        let widthChanged = abs(
            textWidth - coord.lastTextWidth) > 0.5
        guard widthChanged || dark != coord.lastDark
            || coord.lastAttrLen < 0
            || mathVersion != coord.lastMathVersion
        else {
            return
        }
        coord.lastMathVersion = mathVersion
        coord.lastTextWidth = textWidth
        coord.lastDark = dark
        let result = SingleHostCompile.compile(
            editor: editor, textWidth: textWidth,
            dark: dark)
        SingleHostRegistry.shared
            .noteCompile(result)
        if result.attr.length != coord.lastAttrLen
            || widthChanged {
            coord.lastAttrLen = result.attr.length
            coord.storage.attributedString =
                result.attr
        }
        DiagLog.shared.logOnce(
            "single-host-active-\(editor.item.id)-"
                + "\(Int(textWidth))-\(dark ? 1 : 0)",
            .info,
            "SINGLEHOST active seedKind="
            + "\(Library.seedKind(for: editor.item.id)) "
            + "faceN=\(result.faceN) "
            + "attrLen=\(result.attr.length) "
            + "mathPending=\(result.mathPending) "
            + "foldingN=\(result.foldingN) "
            + "fallback=\(result.fallback ?? "-") "
            + "rebuilds=\(SingleHostCompile.rebuilds) "
            + "src=single-host-proto")
        // 量帧驱动触发（与 MdPreview onAppear
        // 同单点）：measure 双键同置才起，
        // 驱动内单实例守卫+表面重捕获。
        ScrollArmMeasure.shared.maybeStart(
            host: tv,
            seedKind: Library.seedKind(
                for: editor.item.id),
            matRows: { [weak editor] in
                editor?.blocks.filter(
                    \.rowMeasured).count ?? 0
            },
            blocks: editor.blocks.count)
    }

    static func dismantleUIView(
        _ tv: UITextView, coordinator: Coordinator) {
        if SingleHostRegistry.shared.surface === tv {
            SingleHostRegistry.shared.surface = nil
        }
    }
}

/// 公式就绪观察包装：MathImageStore 版本
/// 推进重演算本面，pending 占位换真面
/// （编译缓存认版本、真重编才计 rebuilds）；
/// 观察只挂原型面不挂编辑器整树。
struct SingleHostAreaView: View {
    @ObservedObject private var mathStore =
        MathImageStore.shared
    var mathVersion: Int
    var content: SingleHostProtoView
    var body: some View {
        var c = content
        c.mathVersion = mathStore.version
        return c
    }
}

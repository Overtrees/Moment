// ── 导出上下文（整链重写 impl_export_snapshot_
// rewrite_20261203）：单篇导出三格式共用的输入真值
// ——在入口一次性把编辑页当下页面状态（标题/副行/
// 头像/背景/明暗/双栏/文件表）收齐，生成器只读本
// 上下文、不再各自回模型/库派生。旧生成器只
// 传 title+blocks、六面在入口即丢弃的定性（审计
// S1-b/S2-a）由此收口。
//
// 同源纪律：派生全走编辑页现有单点——副行 =
// EditorHeader metaLine 同式（item.ago +
// wordCount 经 Lang.tf editor.meta_line）；背景色
// = T.memoBgUI（压暗单点）；面纱 = BgVeilPolicy +
// StatusBarPixel.imageLuminance；头像 = 库头像通
// 道 FFI 直读（不依赖异步缓存收敛，防冷缓存误判
// 恐龙）；双栏 = EditorModel.columnBoundaryIndex
// （EditorViewContent 两模式同一切分单点）。
import Foundation
import UIKit

/// 导出上下文（三格式共用输入）。
struct ExportContext {
    /// 文档标题原文（可空串）。
    let title: String
    /// 呈现标题：trim 后非空取原文、空回退未命名
    /// 文案（Lang，与编辑页占位同键）。
    let displayTitle: String
    /// 页眉 meta 副行（相对时间 · 字数）。
    let subtitle: String
    /// 自定义头像 data URL（库头像通道原值）；nil
    /// = 无自定义头像，页眉走恐龙兜底。
    let avatarDataURL: String?
    /// 导出模式（编辑页当下明暗）：true = 深色。
    let dark: Bool
    /// 页面底色 CSS 值（自定义色经 memoBgUI 压暗
    /// 解析 / 默认根色），按导出模式解析后的字面
    /// 值钉入文档；有背景图时作图下衬底。
    let pageBgCSS: String
    /// 背景图 data: URL（有背景图时）。
    let bgImageDataURL: String?
    /// 背景面纱：色 = 根背景（编辑页面纱色源），
    /// alpha = BgVeilPolicy 按图亮度与模式派生。
    let bgVeilCSS: String
    let bgVeilAlpha: Double
    /// 双栏结构：nil = 单栏（数据序）；非 nil =
    /// [左栏, 右栏]（columnBoundaryIndex 切分）。
    let columns: [[BlockState]]?
    /// 全部块（数据序，单栏与 MD 的真值）。
    let blocks: [BlockState]
    /// 本地文件表（fileId → 条目）。
    let files: [String: ExportFileEntry]
    /// 附件清单名表全量（缺失文件占位名回退用，
    /// 与清单同源）。
    let fileNames: [String: String]
    /// 解析缺失的 fileId（Diag 审计账）。
    let missingFiles: [String]
    /// 文档语言（App 当下语言码）。
    let langCode: String

    func file(for block: BlockState) -> ExportFileEntry? {
        guard let fid = block.fileId else { return nil }
        return files[fid]
    }
}

enum ExportContextBuilder {
    /// 模式判定单点：编辑页当下 trait 的明暗。
    static var currentDark: Bool {
        UITraitCollection.current.userInterfaceStyle
            == .dark
    }

    /// 构建输入（编辑器面与首页多选面同构）：两
    /// 入口各自把当下真值收齐到本形，派生本体单
    /// 点——背景三级/面纱/双栏切分/副行口径全仓
    /// 一份，不许入口各写一份（impl_list_
    /// multiselect 双入口同链）。
    struct Input {
        let item: MemoItem
        let title: String
        let blocks: [BlockState]
        let bgColor: String?
        let bgImageFileId: String?
        let columnsActive: Bool
        let boundary: Int
        let wordCount: Int
        let library: Library
    }

    /// 自 EditorModel 当下状态构建（导出入口与桥
    /// 探针共用本点，保证检测面与用户面同链）。
    static func build(editor: EditorModel) -> ExportContext {
        build(input: Input(
            item: editor.item,
            title: editor.title,
            blocks: editor.blocks,
            bgColor: editor.bgColor,
            bgImageFileId: editor.bgImageFileId,
            columnsActive: editor.columnsActive,
            boundary: editor.columnBoundaryIndex,
            wordCount: editor.wordCount,
            library: editor.library))
    }

    /// 自备忘本体构建（首页多选导出面）：不构造
    /// EditorModel——其 init 对空/原子尾文档有补
    /// 块 + 调度落盘的副作用，导出是只读路径不得
    /// 触发。全部派生经编辑器同名单点（twoPane-
    /// Independent / columnBoundary / wordCount
    /// (of:)）；双栏在位按编辑页宽屏公式（Editor-
    /// ViewContent.syncWide 同式）以当前窗口尺寸
    /// 代入——即「此刻打开该篇」的同值。
    static func build(memo: MemoItem,
                      library: Library) -> ExportContext {
        let layout = memo.raw["layout"]
            as? [String: Any]
        let independent = EditorModel
            .twoPaneIndependent(for: memo)
        return build(input: Input(
            item: memo,
            title: memo.title,
            blocks: memo.blocks,
            bgColor: memo.bgColor,
            bgImageFileId: memo.bgImageFileId,
            columnsActive: windowColumnsActive,
            boundary: EditorModel.columnBoundary(
                blocks: memo.blocks, layout: layout,
                independent: independent),
            wordCount: EditorModel.wordCount(
                of: memo.blocks),
            library: library))
    }

    /// 编辑页宽屏判定（syncWide 同式）以当前窗口
    /// 尺寸代入：全屏应用的编辑页尺寸即窗口尺寸。
    static var windowColumnsActive: Bool {
        let size = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.screen.bounds.size ?? .zero
        return (size.width >= 768 && size.height >= 600)
            || size.width >= 1100
    }

    /// 派生本体（双入口单点）：背景三级（图 >
    /// 色 > 默认，与编辑页 MemoBackgroundLayer-
    /// View 同序）/面纱/双栏切分/副行在此一份。
    private static func build(
        input: Input) -> ExportContext {
        let library = input.library
        let dark = currentDark
        let (files, missing) = ExportFiles.collect(
            blocks: input.blocks,
            bgImageFileId: input.bgImageFileId,
            library: library)
        var bgImageDataURL: String? = nil
        var veilAlpha: Double = 0
        if let fid = input.bgImageFileId,
           let e = files[fid] {
            bgImageDataURL = e.dataURL
            let decoded = ExportFiles.decodedImage(
                fileId: fid, library: library)
            let lum = decoded.flatMap {
                StatusBarPixel.imageLuminance($0)
            } ?? 0.5
            veilAlpha = BgVeilPolicy.veilAlpha(
                luminance: lum, dark: dark)
            // 背景决策记行（红线第 9 条）：图在位
            // 的导出以此对账——源图像素尺寸（填
            // 充判定的输入面）/采样亮度/面纱 alpha
            // 全量，覆盖异常时与渲染行 bg 标记 +
            // 探针采样三方定分。
            let px = decoded.map {
                "\(Int($0.size.width * $0.scale))x"
                    + "\(Int($0.size.height * $0.scale))"
            } ?? "none"
            DiagLog.shared.log(.trace,
                "EXPORT bg fid=\(fid) px=\(px)"
                + " lum=" + String(format: "%.3f", lum)
                + " veil=" + String(format: "%.3f",
                    veilAlpha))
        } else if let fid = input.bgImageFileId {
            // 背景图声明在位但文件未解析（收集缺
            // 失）：静默退平色即形态无声丢失——决
            // 策记行留账（红线第 9 条），导出按平
            // 色续行、不阻断。
            DiagLog.shared.log(.error,
                "EXPORT bg missing fid=\(fid)")
        }
        let traits = UITraitCollection(
            userInterfaceStyle: dark ? .dark : .light)
        let pageBg = T.memoBgUI(input.bgColor)
            .resolvedColor(with: traits)
        let veil = T.bgUI.resolvedColor(with: traits)
        // 双栏：编辑页分界单点（两模式同源）。
        var columns: [[BlockState]]? = nil
        if input.columnsActive,
           input.blocks.count > 1 {
            let b = min(max(input.boundary,
                            0), input.blocks.count)
            columns = [Array(input.blocks[..<b]),
                       Array(input.blocks[b...])]
        }
        let trimmed = input.title
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let pageBgCSS = cssColor(pageBg)
        // 导出形态与有效底色决策记行（红线第 9
        // 条）：三格式、两入口（编辑页/多选）共
        // 用本构建单点——形态（图/自定义色/默
        // 认）与按导出模式解析后的有效底色在此
        // 一锤，背景绘画异常时与渲染行/探针采样
        // 三方定分（纯色形态此前无上下文侧记
        // 行、定因无账可查）。
        let form = bgImageDataURL != nil ? "image"
            : (input.bgColor != nil ? "color"
               : "default")
        DiagLog.shared.log(.trace,
            "EXPORT ctx form=\(form) bg=\(pageBgCSS)"
            + " dark=\(dark ? 1 : 0)"
            + " cols=\(columns != nil ? 1 : 0)"
            + " missing=\(missing.count)")
        return ExportContext(
            title: input.title,
            displayTitle: trimmed.isEmpty
                ? Lang.t("editor.untitled") : trimmed,
            subtitle: Lang.tf("editor.meta_line",
                ["ago": input.item.ago,
                 "n": String(input.wordCount)]),
            avatarDataURL: library.exportAvatarDataURL(
                for: input.item.id),
            dark: dark,
            pageBgCSS: pageBgCSS,
            bgImageDataURL: bgImageDataURL,
            bgVeilCSS: cssColor(veil),
            bgVeilAlpha: veilAlpha,
            columns: columns,
            blocks: input.blocks,
            files: files,
            fileNames: library.attachmentNames,
            missingFiles: missing,
            langCode: LangStore.shared.code)
    }

    /// UIColor → CSS 色字面（不透明出 #rrggbb、
    /// 带 alpha 出 rgba()）。
    static func cssColor(_ c: UIColor) -> String {
        var r: CGFloat = 0, g: CGFloat = 0,
            b: CGFloat = 0, a: CGFloat = 0
        guard c.getRed(&r, green: &g, blue: &b,
                       alpha: &a) else { return "#000000" }
        func h(_ v: CGFloat) -> String {
            String(format: "%02x",
                   Int((min(max(v, 0), 1) * 255).rounded()))
        }
        if a >= 0.999 {
            return "#\(h(r))\(h(g))\(h(b))"
        }
        return "rgba(\(Int((r * 255).rounded())),"
            + "\(Int((g * 255).rounded())),"
            + "\(Int((b * 255).rounded())),"
            + String(format: "%.3f", a) + ")"
    }
}

extension Library {
    /// 导出用头像直读：缓存命中直取；未命中走
    /// FFI 同步直读（导出是离散用户动作，一次直
    /// 读保证当刻真值，不依赖 loadAvatar 的异步
    /// 收敛——冷缓存误判恐龙即准确性事故）。
    func exportAvatarDataURL(for id: String) -> String? {
        if let v = avatarDataURL(for: id) { return v }
        guard let data = try? lib?.avatarData(memoId: id),
              let s = String(data: data, encoding: .utf8),
              !s.isEmpty else { return nil }
        return s
    }
}

/// 转义（core escape 单点口径：文本面 & < > \"、
/// 属性面再加 '；与 Web 导出逐字同集，勿本地改集）。
enum ExportEsc {
    static func text(_ s: String) -> String {
        s.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
    }

    static func attr(_ s: String) -> String {
        text(s).replacingOccurrences(
            of: "'", with: "&#39;")
    }
}

/// URL 白名单（core safe_http_url / safe_image_url
/// 逐字口径的 Swift 落点：协议判定前剥全部空白/
/// 控制字符防混淆；图片只许 http(s) 与受检
/// data:image)。
enum ExportURLGuard {
    static func safeHttp(_ value: String) -> String {
        let url = value.trimmingCharacters(
            in: .whitespacesAndNewlines)
        if url.isEmpty { return "" }
        let compact = url.filter { $0 > " " }
            .lowercased()
        if compact.hasPrefix("http://")
            || compact.hasPrefix("https://")
            || compact.hasPrefix("mailto:") {
            return url
        }
        let colon = compact.firstIndex(of: ":")
        let sep = compact.firstIndex(where: {
            $0 == "/" || $0 == "?" || $0 == "#"
        })
        switch (colon, sep) {
        case (let c?, let s?) where c > s: return url
        case (_?, _): return ""
        case (nil, _): return url
        }
    }

    static func safeImage(_ value: String) -> String {
        let url = value.trimmingCharacters(
            in: .whitespacesAndNewlines)
        let lower = url.lowercased()
        if lower.hasPrefix("http://")
            || lower.hasPrefix("https://") {
            return url
        }
        if isSafeDataImage(lower) { return url }
        return ""
    }

    private static func isSafeDataImage(
        _ lower: String) -> Bool {
        guard lower.hasPrefix("data:image/") else {
            return false
        }
        let rest = String(lower.dropFirst(
            "data:image/".count))
        guard let idx = rest.range(of: ";base64,")
        else { return false }
        let ty = String(rest[..<idx.lowerBound])
        let b64 = String(rest[idx.upperBound...])
        guard ["png", "jpeg", "gif", "webp", "bmp",
               "avif"].contains(ty), !b64.isEmpty
        else { return false }
        return b64.allSatisfy {
            $0.isLetter || $0.isNumber
                || $0 == "+" || $0 == "/" || $0 == "="
        }
    }
}

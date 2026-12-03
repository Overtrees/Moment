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

    /// 自 EditorModel 当下状态构建（导出入口与桥
    /// 探针共用本点，保证检测面与用户面同链）。
    static func build(editor: EditorModel) -> ExportContext {
        let library = editor.library
        let dark = currentDark
        let (files, missing) = ExportFiles.collect(
            blocks: editor.blocks,
            bgImageFileId: editor.bgImageFileId,
            library: library)
        // 背景三级派生（图 > 色 > 默认，与编辑页
        // MemoBackgroundLayerView 同序）。
        var bgImageDataURL: String? = nil
        var veilAlpha: Double = 0
        if let fid = editor.bgImageFileId,
           let e = files[fid] {
            bgImageDataURL = e.dataURL
            let lum = decodedImage(e).flatMap {
                StatusBarPixel.imageLuminance($0)
            } ?? 0.5
            veilAlpha = BgVeilPolicy.veilAlpha(
                luminance: lum, dark: dark)
        }
        let traits = UITraitCollection(
            userInterfaceStyle: dark ? .dark : .light)
        let pageBg = T.memoBgUI(editor.bgColor)
            .resolvedColor(with: traits)
        let veil = T.bgUI.resolvedColor(with: traits)
        // 双栏：编辑页分界单点（两模式同源）。
        var columns: [[BlockState]]? = nil
        if editor.columnsActive,
           editor.blocks.count > 1 {
            let b = min(max(editor.columnBoundaryIndex,
                            0), editor.blocks.count)
            columns = [Array(editor.blocks[..<b]),
                       Array(editor.blocks[b...])]
        }
        let trimmed = editor.title
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return ExportContext(
            title: editor.title,
            displayTitle: trimmed.isEmpty
                ? Lang.t("editor.untitled") : trimmed,
            subtitle: Lang.tf("editor.meta_line",
                ["ago": editor.item.ago,
                 "n": String(editor.wordCount)]),
            avatarDataURL: library.exportAvatarDataURL(
                for: editor.item.id),
            dark: dark,
            pageBgCSS: cssColor(pageBg),
            bgImageDataURL: bgImageDataURL,
            bgVeilCSS: cssColor(veil),
            bgVeilAlpha: veilAlpha,
            columns: columns,
            blocks: editor.blocks,
            files: files,
            fileNames: library.attachmentNames,
            missingFiles: missing,
            langCode: LangStore.shared.code)
    }

    /// 文件条目字节的图像解码（亮度采样用）：从
    /// data: URL 的 base64 段还原。
    static func decodedImage(
        _ e: ExportFileEntry) -> UIImage? {
        guard let comma = e.dataURL.firstIndex(of: ",")
        else { return nil }
        let b64 = String(e.dataURL[
            e.dataURL.index(after: comma)...])
        guard let data = Data(base64Encoded: b64)
        else { return nil }
        return UIImage(data: data)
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

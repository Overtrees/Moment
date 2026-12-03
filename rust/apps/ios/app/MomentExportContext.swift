// ── 导出上下文（整链重写 impl_export_snapshot_
// rewrite_20261203）：单篇导出三格式共用的输入真值
// ——在入口一次性把编辑页当下页面状态（标题/副行/
// 头像/背景/明暗/双栏/附件文件表）收齐，生成器只
// 读本上下文、不再各自回模型/库派生。旧 ExportGen
// 只传 title+blocks、六面在入口即丢弃的定性（审计
// S1-b/S2-a）由此收口。
//
// 同源纪律：派生全走编辑页现有单点——副行 =
// EditorHeader metaLine 同式（item.ago +
// wordCount 经 Lang.tf editor.meta_line）；背景色
// = T.memoBgUI（压暗单点）；面纱 = BgVeilPolicy +
// StatusBarPixel.imageLuminance；头像 = 库头像通
// 道 FFI 直读（不依赖异步缓存收敛，防冷缓存误判
// 恐龙）；文件名/类型 = attachmentNames /
// attachmentTypes 清单双表（与附件块同源）。
import Foundation
import UIKit

/// 导出文件表条目（Web ExportFile 等价物）：文档
/// 引用的本地文件解析为自包含 data: URL；解析不
/// 到的 id 不入表，渲染侧走占位口径并经上下文
/// missing 账回传 Diag（不静默丢图）。
struct ExportFileEntry {
    let name: String
    let mime: String
    let size: Int
    let dataURL: String
    var isImage: Bool { mime.hasPrefix("image/") }
}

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
    /// 页面底色 CSS 值（无背景图时）：自定义色经
    /// memoBgUI 压暗解析 / 默认根色，按导出模式
    /// 解析后的字面值钉入文档。
    let pageBgCSS: String
    /// 背景图 data: URL（有背景图时）；与 pageBgCSS
    /// 互斥优先：图在位时底色仍作图下衬底。
    let bgImageDataURL: String?
    /// 背景面纱：色 = 根背景（编辑页面纱色源），
    /// alpha = BgVeilPolicy 按图亮度与模式派生。
    let bgVeilCSS: String
    let bgVeilAlpha: Double
    /// 双栏结构：nil = 单栏（数据序）；非 nil =
    /// [左栏, 右栏]（按 EditorModel.columnBoundary
    /// Index 单点切分，与编辑页分界同源）。
    let columns: [[BlockState]]?
    /// 全部块（数据序，单栏与 MD 的真值）。
    let blocks: [BlockState]
    /// 本地文件表（fileId → 条目）。
    let files: [String: ExportFileEntry]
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
        // 文件表：文档引用全量收集（七面：image /
        // gallery / imgTextCard / imageTextRow /
        // attachment / video / 背景图）。
        var ids: [String] = []
        var seen = Set<String>()
        func push(_ fid: String?) {
            guard let fid, !fid.isEmpty,
                  !seen.contains(fid) else { return }
            seen.insert(fid)
            ids.append(fid)
        }
        for b in editor.blocks {
            switch b.type {
            case "image", "imgTextCard", "imageTextRow",
                 "attachment", "video":
                push(b.fileId)
            case "gallery":
                for item in galleryItems(b) {
                    push(item["fileId"] as? String)
                }
            default:
                break
            }
        }
        push(editor.bgImageFileId)
        var files: [String: ExportFileEntry] = [:]
        var missing: [String] = []
        for fid in ids {
            if let e = resolve(fid, library: library) {
                files[fid] = e
            } else {
                missing.append(fid)
            }
        }
        // 背景三级派生（图 > 色 > 默认，与编辑页
        // MemoBackgroundLayerView 同序）。
        var bgImageDataURL: String? = nil
        var veilAlpha: Double = 0
        if let fid = editor.bgImageFileId,
           let e = files[fid] {
            bgImageDataURL = e.dataURL
            let lum = UIImage(data: Data(
                base64Encoded: e.dataURL
                    .components(separatedBy: ",").last
                    ?? "") ?? Data())
                .flatMap {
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
        // 双栏：编辑页分界单点。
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
            pageBgCSS: Self.cssColor(pageBg),
            bgImageDataURL: bgImageDataURL,
            bgVeilCSS: Self.cssColor(veil),
            bgVeilAlpha: veilAlpha,
            columns: columns,
            blocks: editor.blocks,
            files: files,
            missingFiles: missing,
            langCode: LangStore.shared.code)
    }

    /// 画廊条目（结构面：attrs.items 原始字典，
    /// 与 BlockState.cardFace 的 fileCount 读法
    /// 同位）。
    static func galleryItems(
        _ b: BlockState) -> [[String: Any]] {
        (b.node["attrs"] as? [String: Any])?["items"]
            as? [[String: Any]] ?? []
    }

    /// 单文件解析：字节经库附件通道、名/型经清
    /// 单双表；字节为空 = 缺失（回 nil 入 missing
    /// 账）。类型缺失时按文件头嗅探 + 扩展名兜底
    /// （Web collect 的 blob 嗅探同口径）。
    static func resolve(_ fid: String,
                        library: Library)
        -> ExportFileEntry? {
        let data = library.attachmentData(fid)
        guard !data.isEmpty else { return nil }
        let name = library.attachmentNames[fid] ?? fid
        var mime = library.attachmentTypes[fid] ?? ""
        if mime.isEmpty {
            mime = sniffMime(data) ?? mimeByExt(name)
                ?? "application/octet-stream"
        }
        return ExportFileEntry(
            name: name, mime: mime, size: data.count,
            dataURL: "data:\(mime);base64,"
                + data.base64EncodedString())
    }

    static func sniffMime(_ d: Data) -> String? {
        let b = [UInt8](d.prefix(12))
        guard b.count >= 3 else { return nil }
        if b[0] == 0x89, b[1] == 0x50, b[2] == 0x4E,
           b[3] == 0x47 { return "image/png" }
        if b[0] == 0xFF, b[1] == 0xD8 { return "image/jpeg" }
        if b[0] == 0x47, b[1] == 0x49, b[2] == 0x46 {
            return "image/gif"
        }
        if b.count >= 12, b[0] == 0x52, b[1] == 0x49,
           b[8] == 0x57, b[9] == 0x45 {
            return "image/webp"
        }
        if b[0] == 0x42, b[1] == 0x4D { return "image/bmp" }
        if b[0] == 0x25, b[1] == 0x50, b[2] == 0x44,
           b[3] == 0x46 { return "application/pdf" }
        if b.count >= 8, b[4] == 0x66, b[5] == 0x74,
           b[6] == 0x79, b[7] == 0x70 { return "video/mp4" }
        return nil
    }

    static func mimeByExt(_ name: String) -> String? {
        let ext = (name as NSString).pathExtension
            .lowercased()
        switch ext {
        case "png": return "image/png"
        case "jpg", "jpeg": return "image/jpeg"
        case "gif": return "image/gif"
        case "webp": return "image/webp"
        case "heic": return "image/heic"
        case "mp4": return "video/mp4"
        case "mov": return "video/quicktime"
        case "mp3": return "audio/mpeg"
        case "m4a": return "audio/mp4"
        case "pdf": return "application/pdf"
        case "txt", "md": return "text/plain"
        case "zip": return "application/zip"
        default: return nil
        }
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

/// 字节数格式（Web formatBytes 口径）。
enum ExportFormat {
    static func bytes(_ n: Int) -> String {
        if n < 1024 { return "\(n) B" }
        if n < 1024 * 1024 {
            return String(format: "%.1f KB",
                          Double(n) / 1024.0)
        }
        return String(format: "%.1f MB",
                      Double(n) / (1024.0 * 1024.0))
    }

    /// 导出文件名（Web export_filename 口径：非法
    /// 字符转 _、去尾部点/空格、按 UTF-16 码元截
    /// 80、空回退「笔记」——回退文案走当下语言的
    /// 未命名键，与呈现标题同源）。
    static func fileName(title: String,
                         ext: String) -> String {
        var base = title.trimmingCharacters(
            in: .whitespacesAndNewlines).map { c -> Character in
            if "\\/:*?\"<>|".contains(c)
                || c.unicodeScalars.contains(
                    where: { $0.value < 0x20 }) {
                return "_"
            }
            return c
        }
        while base.last == "." || base.last == " " {
            base.removeLast()
        }
        var units = 0
        var out = ""
        for c in base {
            let w = String(c).utf16.count
            if units + w > 80 { break }
            units += w
            out.append(c)
        }
        let name = out.isEmpty
            ? Lang.t("editor.untitled") : out
        return "\(name).\(ext)"
    }
}

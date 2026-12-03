// ── 导出资源内嵌（整链重写）：文档引用的本地
// 文件解析为自包含 data: URL 的文件表单点（Web
// collect_export_files 等价物）。名/型经清单双表
// （attachmentNames / attachmentTypes，与附件块
// 呈现同源），字节经库附件通道；解析不到的 id
// 不入表——渲染侧走占位口径、并经 missing 账回
// 传 Diag 审计（不静默丢图，审计 S1-a 收口）。
import Foundation
import UIKit

/// 导出文件表条目（Web ExportFile 等价物）。
struct ExportFileEntry {
    let name: String
    let mime: String
    let size: Int
    let dataURL: String
    var isImage: Bool { mime.hasPrefix("image/") }
}

enum ExportFiles {
    /// 收集文档全部本地引用并解析（七面：image /
    /// gallery / imgTextCard / imageTextRow /
    /// attachment / video / 背景图）。
    static func collect(blocks: [BlockState],
                        bgImageFileId: String?,
                        library: Library)
        -> (files: [String: ExportFileEntry],
            missing: [String]) {
        var ids: [String] = []
        var seen = Set<String>()
        func push(_ fid: String?) {
            guard let fid, !fid.isEmpty,
                  !seen.contains(fid) else { return }
            seen.insert(fid)
            ids.append(fid)
        }
        for b in blocks {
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
        push(bgImageFileId)
        var files: [String: ExportFileEntry] = [:]
        var missing: [String] = []
        for fid in ids {
            if let e = resolve(fid, library: library) {
                files[fid] = e
            } else {
                missing.append(fid)
            }
        }
        return (files, missing)
    }

    /// 画廊条目（结构面：attrs.items 原始字典，
    /// 与 BlockState.cardFace 的 fileCount 读法
    /// 同位）。
    static func galleryItems(
        _ b: BlockState) -> [[String: Any]] {
        (b.node["attrs"] as? [String: Any])?["items"]
            as? [[String: Any]] ?? []
    }

    /// 单文件解析：字节为空 = 缺失（回 nil 入
    /// missing 账）。类型缺失时按文件头嗅探 +
    /// 扩展名兜底（Web collect 的 blob 嗅探同
    /// 口径）。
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

    /// 背景图亮度采样解码：字节经库附件通道
    /// 直读、解码走 MediaDecode 单点（媒体调度
    /// 契约「解码单点」——导出侧不自持
    /// UIImage(data:) 直解，MS205 普查面）。
    /// 失败回 nil、调用方以 0.5 兜底（与编辑
    /// 页 bg 派生同兜底值）。
    static func decodedImage(fileId: String,
                             library: Library)
        -> UIImage? {
        let data = library.attachmentData(fileId)
        guard !data.isEmpty else { return nil }
        return MediaDecode.image(
            for: ImageSourceKey(fileId: fileId),
            data: data, maxPixel: nil)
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
}

/// 导出格式工具（Web formatBytes / export_filename
/// 口径）。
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
    /// 80、空回退未命名文案——回退走当下语言未命
    /// 名键，与呈现标题同源）。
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

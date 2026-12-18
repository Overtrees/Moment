// ── 导出 Markdown 出口门面（导出整链下沉批）：
// 文档拼装单源在 core export_md（经 FFI
// exportMarkdownJson 消费，分叉裁定见 core
// 模块头），本面只做平台注入——块 JSON
// （flushedNode 当下真值）/文件表/附件名表/
// 本地化文案。卡臂已下沉 core（下沉 A），
// 平台预渲染注入面退役。
// MD 无 chrome/背景属形态必然（Web MD 同）。
import Foundation

enum ExportMarkdown {
    static func document(ctx: ExportContext) -> String {
        let doc: [[String: Any]] = ctx.blocks.map {
            $0.flushedNode()
        }
        var files: [String: [String: String]] = [:]
        for (fid, f) in ctx.files {
            files[fid] = [
                "name": f.name,
                "mime": f.mime,
                "dataUrl": f.dataURL,
            ]
        }
        let labels: [String: String] = [
            "imageNamed": Lang.t("export.md_image_named"),
            "imagePlain": Lang.t("export.md_image_plain"),
            "imgAlt": Lang.t("export.img_alt"),
            "attName": Lang.t("export.att_name"),
            "caption": Lang.t("export.md_caption"),
            "calloutNote": Lang.t("callout.note"),
            "calloutTip": Lang.t("callout.tip"),
            "calloutWarning": Lang.t("callout.warning"),
            "calloutImportant": Lang.t("callout.important"),
            "calloutCaution": Lang.t("callout.caution"),
        ]
        guard let docJson = jsonString(doc),
              let filesJson = jsonString(files),
              let attNamesJson = jsonString(ctx.fileNames),
              let labelsJson = jsonString(labels)
        else {
            // 注入序列化失败即整篇无从导出：决策
            // 记行、以空文档面回落，不静默丢篇。
            DiagLog.shared.log(.error,
                "EXPORT md inject serialize failed src=export")
            return "\n"
        }
        let out = exportMarkdownJson(
            title: ctx.title,
            docJson: docJson,
            filesJson: filesJson,
            attNamesJson: attNamesJson,
            labelsJson: labelsJson)
        if out.isEmpty {
            // core 合法文档恒非空（至少一换行）：
            // 空串 = FFI 入参被拒，记行留账。
            DiagLog.shared.log(.error,
                "EXPORT md core rejected inject src=export")
            return "\n"
        }
        return out
    }

    private static func jsonString(_ obj: Any) -> String? {
        guard JSONSerialization.isValidJSONObject(obj),
              let data = try? JSONSerialization.data(
                withJSONObject: obj)
        else { return nil }
        return String(data: data, encoding: .utf8)
    }
}

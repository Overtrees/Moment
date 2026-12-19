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
    /// optionsJSON 缺省关（探针/回落面恒原图）；
    /// 生产导出面传 ExportImagePrefs.json。
    static func document(
        ctx: ExportContext,
        optionsJSON: String = "{}"
    ) -> String {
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
            labelsJson: labelsJson,
            optionsJson: optionsJSON)
        if out.isEmpty {
            // core 合法文档恒非空（至少一换行）：
            // 空串 = FFI 入参被拒，记行留账。
            DiagLog.shared.log(.error,
                "EXPORT md core rejected inject src=export")
            return "\u{FEFF}\n"
        }
<<<<<<< HEAD
        // UniFFI String lift（String(bytes:encoding:
        // .utf8)）会把 core 文件头 BOM 当字节序标记
        // 吞掉——运输面丢失在此单点恢复，core 恒
        // 带 BOM 的口径不变（线 AS CI 景实证）。
        return out.hasPrefix("\u{FEFF}")
=======
        // core 文件头恒 UTF-8 BOM（线 AO 编码可
        // 探测），但 UniFFI Swift 提升走
        // String(bytes:encoding:.utf8)，Foundation
        // 解码吞首 BOM——平台边界单点恢复，
        // 使落盘字节与 core 单源一致（CI
        // 50497008885 md_bom 红定因）。
        return out.utf8.first == 0xEF
>>>>>>> origin/main
            ? out : "\u{FEFF}" + out
    }

    /// 单文件体积引导（线 AO）：core 估算单源
    /// （mdSingleFileEstimateJson，阈值与谓词在
    /// core），本面只注入块 JSON 与附件字节数
    /// 表。估算失败按无引导回落并记决策行（不
    /// 静默）；判定行带 src 分面。
    /// 编辑页单篇入口（面板呈现时评估，src=export）。
    static func recommendBundle(editor: EditorModel) -> Bool {
        recommendBundle(
            docs: [editor.blocks.map { $0.flushedNode() }],
            library: editor.library, src: "export")
    }

    static func recommendBundle(
        docs: [[[String: Any]]],
        library: Library,
        src: String
    ) -> Bool {
        guard let docJson = jsonString(docs),
              let sizesJson = library.attachmentSizesJson()
        else {
            DiagLog.shared.log(.error,
                "EXPORT md estimate inject failed src=\(src)")
            return false
        }
        let out = mdSingleFileEstimateJson(
            docJson: docJson, sizesJson: sizesJson)
        guard let data = out.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(
                with: data) as? [String: Any],
              let bytes = obj["bytes"] as? NSNumber,
              let recommend = obj["recommendBundle"] as? Bool
        else {
            DiagLog.shared.log(.error,
                "EXPORT md estimate core rejected src=\(src)")
            return false
        }
        DiagLog.shared.log(.info,
            "EXPORT md estimate bytes=\(bytes.int64Value)"
            + " recommend=\(recommend ? "bundle" : "single")"
            + " src=\(src)")
        return recommend
    }

    /// 资产包清单（线 AM）：core 单源出正文 +
    /// 资产表（相对引用、内容哈希稳定名、去重），
    /// 本面只做平台注入与 JSON 解包。失败回 nil
    /// 并记决策行（不静默回落单文件冒充资产包）。
    struct AssetBundle {
        let markdown: String
        let assets: [(path: String, name: String,
                      mime: String, data: Data)]
    }

    static func assetBundle(
        ctx: ExportContext,
        prefix: String = "assets/",
        optionsJSON: String = "{}"
    ) -> AssetBundle? {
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
            DiagLog.shared.log(.error,
                "EXPORT md bundle inject serialize failed src=md-bundle")
            return nil
        }
        let out = exportMarkdownAssetBundleJson(
            title: ctx.title,
            docJson: docJson,
            filesJson: filesJson,
            attNamesJson: attNamesJson,
            labelsJson: labelsJson,
            assetPrefix: prefix,
            optionsJson: optionsJSON)
        guard !out.isEmpty,
              let data = out.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(
                with: data) as? [String: Any],
              let markdown = obj["markdown"] as? String,
              let rawAssets = obj["assets"] as? [[String: Any]]
        else {
            DiagLog.shared.log(.error,
                "EXPORT md bundle core rejected inject src=md-bundle")
            return nil
        }
        var assets: [(path: String, name: String,
                      mime: String, data: Data)] = []
        for raw in rawAssets {
            guard let path = raw["path"] as? String,
                  let name = raw["name"] as? String,
                  let mime = raw["mime"] as? String,
                  let b64 = raw["dataBase64"] as? String,
                  let bytes = Data(base64Encoded: b64)
            else {
                DiagLog.shared.log(.error,
                    "EXPORT md bundle asset decode failed src=md-bundle")
                return nil
            }
            assets.append((path, name, mime, bytes))
        }
        // 同 document 面：文件头 BOM 运输面恢复。
        let md = markdown.hasPrefix("\u{FEFF}")
            ? markdown : "\u{FEFF}" + markdown
        return AssetBundle(markdown: md, assets: assets)
    }

    /// 资产包 zip 字节：MD 在前、资产按首次引用
    /// 序（core buildZip 确定性单源）。
    static func bundleZipData(
        ctx: ExportContext,
        prefix: String = "assets/",
        mdName: String,
        optionsJSON: String = "{}"
    ) -> Data? {
        guard let bundle = assetBundle(
            ctx: ctx, prefix: prefix,
            optionsJSON: optionsJSON)
        else { return nil }
        var entries: [(name: String, data: Data)] = [
            (mdName, Data(bundle.markdown.utf8)),
        ]
        for asset in bundle.assets {
            entries.append((asset.path, asset.data))
        }
        let zip = MultiExportCore.zipData(entries: entries)
        return zip.isEmpty ? nil : zip
    }

    private static func jsonString(_ obj: Any) -> String? {
        guard JSONSerialization.isValidJSONObject(obj),
              let data = try? JSONSerialization.data(
                withJSONObject: obj)
        else { return nil }
        return String(data: data, encoding: .utf8)
    }
}

// ── MD 资产包导入（线 AM）：与备份导入分流的
// 独立链——picker 多选（zip/文件夹/散文件）→
// 暂存 zip 组装（文件夹递归保相对路径、散文件
// 以 basename 入包、单 zip 直拷）→ FFI 两段
// （plan 只读计数 → 确认 → commit 落库新增
// 笔记）。永不替换/合并整库；备份暂存链
// （import-pending.zip）不触碰。
import Foundation

extension Library {
    /// MD 导入确认计数（FFI plan JSON 镜像）。
    struct MdImportPlanInfo {
        var notes: Int
        var images: Int
        var missing: Int
        var assets: Int
    }

    enum MdImportOutcome {
        case success(notes: Int, images: Int, missing: Int)
        case storageFull
        case failure
    }

    var mdImportPendingPath: String {
        storeDir + "/md-import-pending.zip"
    }

    func discardMdImport() {
        try? FileManager.default.removeItem(
            atPath: mdImportPendingPath)
    }

    func stageMdImportAsync(
        from urls: [URL],
        completion: @escaping (MdImportPlanInfo?) -> Void) {
        backupQueue.async { [weak self] in
            let info = self?.stageMdImport(from: urls)
            DispatchQueue.main.async {
                completion(info)
            }
        }
    }

    func commitMdImportAsync(
        completion: @escaping (MdImportOutcome) -> Void) {
        backupQueue.async { [weak self] in
            let outcome = self?.commitMdImport() ?? .failure
            DispatchQueue.main.async {
                completion(outcome)
            }
        }
    }

    /// 第一段：组装暂存 zip 并解析计划计数。解析
    /// 拒绝（无 MD 文档/路径穿越/非 UTF-8）回 nil
    /// 并清暂存，数据未动。
    private func stageMdImport(
        from urls: [URL]) -> MdImportPlanInfo? {
        guard let lib else {
            DiagLog.shared.log(.error,
                "IMPORT md stage failed: 库未打开 src=md-import")
            return nil
        }
        guard buildMdPendingZip(from: urls) else {
            discardMdImport()
            return nil
        }
        let json: String
        do {
            json = try lib.mdImportPlanZipJson(
                zipPath: mdImportPendingPath)
        } catch {
            DiagLog.shared.log(.error,
                "IMPORT md plan rejected: \(error) src=md-import")
            discardMdImport()
            return nil
        }
        guard let data = json.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(
                with: data) as? [String: Any],
              let docs = obj["documents"] as? [[String: Any]]
        else {
            DiagLog.shared.log(.error,
                "IMPORT md plan unparsed src=md-import")
            discardMdImport()
            return nil
        }
        let images = docs.reduce(0) {
            $0 + (($1["images"] as? NSNumber)?.intValue ?? 0)
        }
        let missing = docs.reduce(0) {
            $0 + (($1["missing"] as? NSNumber)?.intValue ?? 0)
        }
        let assets = (obj["assets"] as? NSNumber)?.intValue ?? 0
        DiagLog.shared.log(.info,
            "IMPORT md plan notes=\(docs.count)"
            + " images=\(images) missing=\(missing)"
            + " assets=\(assets) src=md-import")
        return MdImportPlanInfo(
            notes: docs.count, images: images,
            missing: missing, assets: assets)
    }

    /// 暂存 zip 组装：单 zip 直拷；多文件/文件夹
    /// 逐条目组装（文件夹递归相对路径、散文件
    /// basename，内层 zip 由 core 一层展开）。
    private func buildMdPendingZip(from urls: [URL]) -> Bool {
        let fm = FileManager.default
        if urls.count == 1,
           urls[0].pathExtension.lowercased() == "zip" {
            do {
                let data = try Data(contentsOf: urls[0])
                try data.write(
                    to: URL(fileURLWithPath: mdImportPendingPath),
                    options: .atomic)
                return true
            } catch {
                DiagLog.shared.log(.error,
                    "IMPORT md stage copy failed: \(error) src=md-import")
                return false
            }
        }
        var entries: [(name: String, data: Data)] = []
        for url in urls {
            var isDir: ObjCBool = false
            guard fm.fileExists(
                atPath: url.path, isDirectory: &isDir)
            else { continue }
            if isDir.boolValue {
                guard let enumerator = fm.enumerator(
                    at: url,
                    includingPropertiesForKeys: [.isRegularFileKey])
                else { continue }
                for case let fileURL as URL in enumerator {
                    let isFile = (try? fileURL.resourceValues(
                        forKeys: [.isRegularFileKey]))?
                        .isRegularFile ?? false
                    guard isFile,
                          let data = try? Data(
                            contentsOf: fileURL)
                    else { continue }
                    let rel = String(fileURL.path.dropFirst(
                        url.path.count + 1))
                    entries.append((name: rel, data: data))
                }
            } else if let data = try? Data(contentsOf: url) {
                entries.append((
                    name: url.lastPathComponent, data: data))
            }
        }
        guard !entries.isEmpty else {
            DiagLog.shared.log(.error,
                "IMPORT md stage empty selection src=md-import")
            return false
        }
        let zip = MultiExportCore.zipData(entries: entries)
        guard !zip.isEmpty else {
            DiagLog.shared.log(.error,
                "IMPORT md stage zip failed src=md-import")
            return false
        }
        do {
            try zip.write(
                to: URL(fileURLWithPath: mdImportPendingPath),
                options: .atomic)
            return true
        } catch {
            DiagLog.shared.log(.error,
                "IMPORT md stage write failed: \(error) src=md-import")
            return false
        }
    }

    /// 第二段：确认后落库（FFI 重解析 → 资产入店
    /// → 新增笔记）。提交点为 FFI 成功；其后呈现
    /// 重载失败只记账不反转成败（与备份提交同
    /// 纪律）。全出口清暂存。
    private func commitMdImport() -> MdImportOutcome {
        defer { discardMdImport() }
        if writeBlocked("import") { return .failure }
        guard let lib else {
            DiagLog.shared.log(.error,
                "IMPORT md commit failed: 库未打开 src=md-import")
            return .failure
        }
        let nowMs = Int64(
            Date().timeIntervalSince1970 * 1000)
        let stats: String
        do {
            stats = try lib.importMdBundleZip(
                zipPath: mdImportPendingPath, nowMs: nowMs)
        } catch {
            DiagLog.shared.log(.error,
                "IMPORT md commit failed: \(error) src=md-import")
            return Self.isStorageFull(error)
                ? .storageFull : .failure
        }
        recordOp(kind: "import", ok: true,
                 detail: pickedImportName ?? "")
        DiagLog.shared.log(.info,
            "IMPORT md ok \(stats) src=md-import")
        do {
            try reload(lib: lib)
        } catch {
            DiagLog.shared.log(.error,
                "IMPORT md reload failed: \(error) src=md-import")
            DispatchQueue.main.async {
                self.notice = Lang.t(
                    "notice.import_reload_failed")
            }
        }
        let kv = Self.parseKeyedStats(stats)
        return .success(
            notes: kv["notes"] ?? 0,
            images: kv["images"] ?? 0,
            missing: kv["missing"] ?? 0)
    }
}

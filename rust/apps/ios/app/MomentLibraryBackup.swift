// 备份导入导出（上帝文件第二轮拆分自
// MomentLibrary.swift 迁出，纯搬移零行为变更）：
// Library extension——export/import/桥快照恢复。
// 存储属性恒住 MomentLibrary.swift 类体（extension
// 不能含存储属性），本文件只含方法与计算属性。
import Foundation
import SwiftUI
import UIKit

extension Library {
    /// 导出文件名（Web 口径）：此刻备份_<UTC 日期>.zip。
    func exportZip() -> URL? {
        // 实况挂点（权限批 §5.3）：整库导出起实况，
        // 函数出口统一收口（下方 defer 覆盖全部
        // return 路径，含库未打开的失败路）。
        // 混合分档长面：备份认 BG 系统面保续跑。
        let liveId = MomentContinuedProcessing.shared.begin(
            kind: .export, title: Lang.t("liveops.export"),
            subtitle: Lang.t("liveops.running"),
            total: 100, onCancel: {})
        defer {
            MomentContinuedProcessing.shared.finish(
                id: liveId,
                success: lastExportError == nil,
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
            FailToast.shared.showError(
                Lang.t("failtoast.export_failed"))
            return nil
        }
        do {
            try lib.exportBackup(zipPath: path)
            lastExportError = nil
            UserDefaults.standard.set(
                Date().timeIntervalSince1970,
                forKey: "lastExportTs")
            // 备份提醒重排：新鲜度已更新，旧排程
            // 取消/按新账重判（分发单点）。
            MomentNotify.refreshBackupReminder()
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
            FailToast.shared.showError(
                Lang.t("failtoast.export_failed"),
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
        // 旧格式孤儿键一次性清理（audit_diag_web_
        // remnants_20261204）：0.6.x 的最近操作存
        // UserDefaults "backupOps" 字符串数组，
        // 0.8.0 结构化 V2 落地后其读方退役、旧键
        // 只剩残值跨版本留在设备上。本面是备份操
        // 作记录的唯一读口，在位即删（删后恒缺、
        // 后续调用无 op），与 V2 账面互不相干。
        let d = UserDefaults.standard
        if d.object(forKey: "backupOps") != nil {
            d.removeObject(forKey: "backupOps")
        }
        guard let data = d.data(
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
            // 败收口（Diag + FailToast + false）。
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
            FailToast.shared.showError(
                Lang.t("failtoast.import_failed"),
                detail: "\(error)")
            return false
        }
    }

    /// 存储不足判定（与 core::attach 同口径的
    /// Swift 面）：介质满信号归一，导入失败面
    /// 明确报存储不足、现有数据未动。
    static func isStorageFull(_ error: Error) -> Bool {
        let m = "\(error)".lowercased()
        return m.contains("sqlite_full")
            || m.contains("database or disk is full")
            || m.contains("no space left")
            || m.contains("disk full")
            || m.contains("storage full")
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
        // 混合分档长面：导入认 BG 系统面保续跑。
        let liveId = MomentContinuedProcessing.shared.begin(
            kind: .restore, title: Lang.t("liveops.import"),
            subtitle: Lang.t("liveops.running"),
            total: 100, onCancel: {})
        var importOk = false
        defer {
            MomentContinuedProcessing.shared.finish(
                id: liveId, success: importOk,
                step: importOk
                    ? Lang.t("liveops.done")
                    : Lang.t("liveops.failed"))
        }
        // lib == nil 显式守卫（AUD-C-01，与
        // exportZip 同口径）：旧路可选链回
        // 空串直落成功收口——库未打开时整库根本
        // 没换却弹恢复成功，假成功。如实失败（与
        // 下方 catch 同形态三件：记账 + Diag +
        // FailToast）；位置在 liveId 建立后，defer
        // 以 importOk=false 收 .failed。
        guard let lib else {
            recordOp(kind: "import", ok: false, detail: "")
            DiagLog.shared.log(.error, "导入失败: 库未打开" + " src=library-backup")
            FailToast.shared.showError(
                Lang.t("failtoast.import_failed"))
            return .failure
        }
        let result: String
        do {
            result = try lib.importBackup(
                zipPath: pendingImportPath)
        } catch {
            recordOp(kind: "import", ok: false, detail: "")
            DiagLog.shared.log(.error, "导入失败: \(error)" + " src=library-backup")
            FailToast.shared.showError(
                Lang.t(Self.isStorageFull(error)
                    ? "status.import_storage_full"
                    : "failtoast.import_failed"),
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

    /// FFI 键值统计行通用解析（`k=v k=v` 形态，
    /// parseStats 的键值面版）：未知键自带入字典、
    /// 消费方按需取键。
    static func parseKeyedStats(_ s: String) -> [String: Int] {
        var out: [String: Int] = [:]
        for part in s.split(separator: " ") {
            let kv = part.split(separator: "=")
            if kv.count == 2, let v = Int(kv[1]) {
                out[String(kv[0])] = v
            }
        }
        return out
    }

    /// 合并预览的 Swift 镜像（P-05）：与 core
    /// MergePreview 的 JSON 逐字段对齐（camelCase，
    /// FFI preview_merge_backup 直出）。title 可空
    /// （无标题篇），呈现层以 id 兜底。
    struct MergeMemoRefInfo: Decodable {
        var id: String
        var title: String?
    }

    struct MergeConflictInfo: Decodable {
        var id: String
        var title: String?
        var copyId: String
        var copyTitle: String?
    }

    struct MergePreviewInfo: Decodable {
        var newMemos: [MergeMemoRefInfo]
        var identicalCount: Int
        var conflicts: [MergeConflictInfo]
        var newAttachmentIds: [String]
    }

    /// 合并提交结果：成败只由 apply 本体决定（与
    /// ImportOutcome 同纪律）；计数取统计行三键。
    enum MergeOutcome {
        case success(added: Int, copies: Int, atts: Int)
        case failure
    }

    /// 合并导入第一步半（stage 校验通过后）：对暂
    /// 存包做差异预览——流式重解析 + 与现库分类对
    /// 账，只读不落库，计划挂 FFI store 待决面。
    /// 失败回 nil（Diag + FailToast 已记），消费方
    /// 回落替换单钮确认（包已过 stage 整包校验、
    /// 替换链完好，合并只是增项）。
    func previewStagedMerge() -> MergePreviewInfo? {
        guard let lib else {
            DiagLog.shared.log(.error,
                "合并预览失败: 库未打开")
            FailToast.shared.showError(
                Lang.t("failtoast.import_failed"))
            return nil
        }
        do {
            let json = try lib.previewMergeBackup(
                zipPath: pendingImportPath,
                copyTitleSuffix: Lang.t(
                    "backup.merge_copy_suffix"))
            let info = try JSONDecoder().decode(
                MergePreviewInfo.self,
                from: Data(json.utf8))
            DiagLog.shared.log(.info,
                "IMPORT merge preview new=\(info.newMemos.count) "
                + "identical=\(info.identicalCount) "
                + "conflicts=\(info.conflicts.count) "
                + "attsNew=\(info.newAttachmentIds.count)" + " src=library-backup")
            return info
        } catch {
            DiagLog.shared.log(.error,
                "合并预览失败: \(error)")
            FailToast.shared.showError(
                Lang.t("failtoast.import_failed"),
                detail: "\(error)")
            return nil
        }
    }

    /// 合并导入第二步：落库待决计划（单事务）。
    /// 与 commitStagedImport 同收口纪律：全出口
    /// 清暂存、实况挂点、提交点后计数/重载不入
    /// 成败域；记账 kind = "merge"（历史面单独
    /// 映射「已合并导入」）。
    func commitStagedMerge() -> MergeOutcome {
        defer { discardStagedImport() }
        if writeBlocked("import") { return .failure }
        // 混合分档长面：导入认 BG 系统面保续跑。
        let liveId = MomentContinuedProcessing.shared.begin(
            kind: .restore, title: Lang.t("liveops.import"),
            subtitle: Lang.t("liveops.running"),
            total: 100, onCancel: {})
        var mergeOk = false
        defer {
            MomentContinuedProcessing.shared.finish(
                id: liveId, success: mergeOk,
                step: mergeOk
                    ? Lang.t("liveops.done")
                    : Lang.t("liveops.failed"))
        }
        guard let lib else {
            recordOp(kind: "merge", ok: false, detail: "")
            DiagLog.shared.log(.error, "合并导入失败: 库未打开" + " src=library-backup")
            FailToast.shared.showError(
                Lang.t("failtoast.import_failed"))
            return .failure
        }
        let result: String
        do {
            result = try lib.applyMergeBackup()
        } catch {
            recordOp(kind: "merge", ok: false, detail: "")
            DiagLog.shared.log(.error, "合并导入失败: \(error)" + " src=library-backup")
            FailToast.shared.showError(
                Lang.t(Self.isStorageFull(error)
                    ? "status.import_storage_full"
                    : "failtoast.import_failed"),
                detail: "\(error)")
            return .failure
        }
        mergeOk = true
        // 媒体整库失效：与替换导入同点——新篇/新
        // 附件并入后旧解码产物不得跨库呈现（合并
        // 只插新 id、字节不换，失效是保守收口）。
        MediaDecode.invalidateAllMedia(
            reason: "import")
        recordOp(kind: "merge", ok: true,
                 detail: pickedImportName ?? "")
        DiagLog.shared.log(.info, "合并导入 \(result)")
        let stats = Self.parseKeyedStats(result)
        do {
            try reload(lib: lib)
        } catch {
            DiagLog.shared.log(.error,
                "合并导入后重载失败: \(error)")
            DispatchQueue.main.async {
                self.notice = Lang.t(
                    "notice.import_reload_failed")
            }
        }
        return .success(
            added: stats["added"] ?? 0,
            copies: stats["copies"] ?? 0,
            atts: stats["atts_added"] ?? 0)
    }

    /// 合并导入取消：弃 FFI 待决计划（暂存回收在
    /// storage 侧）+ 清本地暂存包，活库零触碰。
    func cancelStagedMerge() {
        try? lib?.cancelMergeBackup()
        discardStagedImport()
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
    /// FailToast show 已补主线程收口（MomentDiag
    /// F5）、实况走 ActivityKit 队列无关、记账
    /// 走 UserDefaults、reload 本就后台可跑
    /// （load 同路）、notice 自带 main 跳。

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

    func previewStagedMergeAsync(
        completion: @escaping (MergePreviewInfo?) -> Void) {
        backupQueue.async { [weak self] in
            let info = self?.previewStagedMerge()
            DispatchQueue.main.async {
                completion(info)
            }
        }
    }

    func commitStagedMergeAsync(
        completion: @escaping (MergeOutcome) -> Void) {
        backupQueue.async { [weak self] in
            let outcome = self?.commitStagedMerge()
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
                "BRIDGE restore failed: 库未打开 src=library-backup")
            return .failed(reason: "closed")
        }
        do {
            _ = try lib.validateBackup(
                zipPath: zipPath)
        } catch {
            DiagLog.shared.log(.error,
                "BRIDGE restore validate failed: "
                + "\(error) src=library-backup")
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
                + "\(error) src=library-backup")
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
                + "\(error) src=library-backup")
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

}

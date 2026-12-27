// 桥工具能力集（SZ216 体量拆分自 MomentBridgeTools.swift
// 迁出，纯搬移零行为变更）：分发器门集单源。
import Foundation

extension BridgeDispatcher {
    /// write 层工具（方案 §7.2：write 层覆盖笔
    /// 记/编辑器语义写）：须 write 能力位。在席
    /// 三件（open/focus_block/save_now）为编辑
    /// 器语义写、同层；editor_get_state 为只读
    /// 语义状态，不入此集。
    static let writeScopeTools: Set<String> = [
        "settings_set_language",
        "settings_set_toggle",
        "settings_clear_weather_key",
        "notes_soft_delete",
        "notes_restore_deleted",
        "editor_delete_block",
        "editor_move_block",
        "editor_open",
        "editor_focus_block",
        "editor_save_now",
        // 阶段三正文写四件 + 批量事务（write 层，
        // 配对勾选默认不授；另强制加密帧，见
        // BridgeE2E.requiredTools）。
        "notes_create",
        "editor_insert_block",
        "editor_update_block",
        "editor_set_block_type",
        "notes_batch",
    ]
    /// ops 层工具：须 ops 能力位。M3c 增补：
    /// 运维命令签发/撤销与救援两件（清缓存/
    /// 只读打开）；preview/status 为 read 级
    /// 不入本集（与 ops_validate 同口径）。
    static let opsScopeTools: Set<String> = [
        "ops_refresh",
        "notes_delete_permanent",
        "rescue_try_normal_start",
        "rescue_arm_safe_mode",
        "backup_restore_snapshot",
        "ops_command_issue",
        "ops_command_revoke",
        "rescue_clear_caches",
        "rescue_open_readonly",
        // 诊断联动快照（2026-12-26）：诊断含
        // 隐私面，归维护层与 diag.stream 主题
        // 同门；未授回 scope_denied。
        "diag_stream_snapshot",
    ]
    /// 诊断回读两件（一期⑥）：含隐私面归
    /// ops 层（安全模式救援豁免）；不入
    /// opsScopeTools 四方对账集，本地门与
    /// 声明交集同认此集。
    static let diagOpsTools: Set<String> = [
        "diag_tail", "diag_search",
    ]
    /// UI 自检驱动工具（U 批，方案
    /// plan_ui_selftest_driver.md §2.2）：全件
    /// 归 ops 层（现配对已授，落地即用）；安全
    /// 模式受限集不收（编辑器不在位，一律
    /// safe_mode_limited）。
    static let uiTestScopeTools: Set<String> = [
        "uitest_list_surfaces",
        "uitest_run",
        "uitest_get_result",
        "uitest_measure",
    ]
    /// Bridge 测试面工具全集（隔离门判据）：uitest
    /// 四件 + scenarios 三件 + metrics 四件 +
    /// export_probe 两件，实现住测试面文件。
    static let bridgeTestTools: Set<String> = [
        "uitest_list_surfaces", "uitest_run",
        "uitest_get_result", "uitest_measure",
        "scenarios_list", "scenarios_run",
        "scenarios_get_result",
        "metrics_create_settle", "metrics_drag_trace",
        "metrics_open_settle", "metrics_input_latency",
        "export_probe", "export_fail_probe",
    ]
    /// 数据写全集（快照/幂等/只读门/OPS 禁桥深查
    /// 的辖面）。布防安全模式不写库、不走快照，
    /// 入集只取幂等回放 + 只读门 + 禁桥门三项辖
    /// 面（与永删同为 ops 高危两段件的管线口径）。
    static let dataWriteTools: Set<String> =
        writeScopeTools.union([
            "notes_delete_permanent",
            "rescue_arm_safe_mode",
            "backup_restore_snapshot",
            // M3c：运维命令签发写 diag 域命令
            // 文件（不写库），入集只取幂等回放
            // + 只读门 + 禁桥门三项辖面（与布
            // 防同为 ops 高危两段件的管线口径；
            // 快照先行对 diag 域写无意义，记账
            // 走 operations.jsonl 同账）。
            "ops_command_issue",
        ])
    /// 两段提交工具（方案 §7.3）：先 dryRun 取得
    /// 绑定工具名 + 参数哈希的一次性 actionToken，
    /// 60 秒内回带执行；缺/错/过期一律
    /// confirmation_required。M3c 增补运维命令
    /// 签发/撤销与救援两件（方案 §6.2b/§6.3
    /// 逐件标两段）。
    static let twoStageTools: Set<String> = [
        "notes_delete_permanent",
        "rescue_try_normal_start",
        "rescue_arm_safe_mode",
        "backup_restore_snapshot",
        "uitest_run",
        "ops_command_issue",
        "ops_command_revoke",
        "rescue_clear_caches",
        "rescue_open_readonly",
    ]
    /// 实况长操作集（权限批 §5.3）：快照/恢复/硬删
    /// 类在执行开始起 Live Activity、回执时收口；
    /// 其余桥工具（读类、短写类）一律不启——判据是
    /// 操作集成员资格，不以运行时长猜测。
    static let liveLongOpTools: Set<String> = [
        "notes_delete_permanent",
        "notes_restore_deleted",
        "backup_restore_snapshot",
    ]
    /// 受限分发器可用集（方案 §9.6 八件 +
    /// M3c 增补一件）：rescue_open_readonly
    /// 是出安全模式方向的救援动作（安全模式
    /// →只读浏览态），与 rescue_try_normal_
    /// start 同族——其使用语境只在安全模式，
    /// 不入集则工具永不可达，故随 M3c 入集
    /// （九件，B16-14 同步改判）。运维命令签
    /// 发/撤销与清缓存不入集：签发/撤销在安
    /// 全模式内属救援面禁区 5（远程解除/放
    /// 松），清缓存的安全模式语境由本地救援
    /// 页覆盖。
    static let safeLimitedTools: Set<String> = [
        "bridge_status",
        "app_state",
        "diag_tail",
        "diag_search",
        "ops_get_effective",
        "ops_refresh",
        "rescue_status",
        "rescue_try_normal_start",
        "rescue_open_readonly",
    ]
}

// ── 附件句柄（宿主 API 二期线 D，契约
// bridge/contract/ATTACHMENT-HANDLES.md）：
// 不透明句柄供 net/share/ai 面消费，字节不
// 进脚本；确需字节走 readChunk 分块，写入
// begin/chunk/commit 原子落块。与 Web
// attachment-handles.js 同形同码同上限。
// featureEnabled 默认关：未启用一切入口回
// attachment_feature_disabled，不查存在性；
// 脚本注入与真实存储接线待启用批。
enum BridgeAttachmentHandles {
    static let featureEnabled = false
    static let chunkBytes = 65536
    static let maxBytes = 33554432
    static let handleTtlMs = 300000
    static let maxHandles = 16
    static let maxUploads = 4
    static let purposes: Set<String> = [
        "net", "share", "ai", "read",
    ]
    static let errorCodes: [String] = [
        "attachment_feature_disabled",
        "scope_denied", "note_locked",
        "attachment_not_found",
        "attachment_handle_not_found",
        "attachment_handle_expired",
        "attachment_purpose_mismatch",
        "attachment_too_large",
        "attachment_chunk_too_large",
        "attachment_upload_not_found",
        "attachment_upload_incomplete",
        "invalid_params",
        "plugin_quota_exceeded",
    ]
    struct Failure: Error { let code: String }
    struct Context {
        let pluginId: String
        let runId: String
        let declared: Bool
        let grants: Set<String>
    }
    struct Resolved {
        let name: String
        let mime: String
        let bytes: Data
        let locked: Bool
    }
    struct Meta {
        let handle: String
        let name: String
        let mime: String
        let bytes: Int
        let purpose: String
        let expiresAtMs: Int64
    }
    final class Registry {
        private struct Handle {
            let id, pluginId, runId: String
            let noteId, attachmentId: String
            let purpose: String
            let expiresAtMs: Int64
        }
        private struct Upload {
            let id, pluginId, runId: String
            let noteId, name, mime: String
            let totalBytes: Int
            var nextSeq = 0
            var received = Data()
            let expiresAtMs: Int64
        }
        private let enabled: Bool
        private let nowMs: () -> Int64
        private let resolve:
            (String, String) -> Resolved?
        private let commit: (String, String,
            String, Data) -> (String, String)
        private let noteLocked: (String) -> Bool
        private var handles: [String: Handle] = [:]
        private var uploads: [String: Upload] = [:]
        init(enabled: Bool = BridgeAttachmentHandles
                .featureEnabled,
             nowMs: @escaping () -> Int64 = {
                 Int64(Date().timeIntervalSince1970
                     * 1000)
             },
             resolve: @escaping (String, String)
                 -> Resolved?,
             commit: @escaping (String, String,
                 String, Data) -> (String, String),
             noteLocked: @escaping (String) -> Bool) {
            self.enabled = enabled
            self.nowMs = nowMs
            self.resolve = resolve
            self.commit = commit
            self.noteLocked = noteLocked
        }
        private func gate() throws {
            if !enabled {
                throw Failure(
                    code: "attachment_feature_disabled")
            }
        }
        private func check(_ ctx: Context,
                           _ layer: String) throws {
            if ctx.pluginId.isEmpty {
                throw Failure(code: "invalid_params")
            }
            if !ctx.declared
                || !ctx.grants.contains(layer) {
                throw Failure(code: "scope_denied")
            }
        }
        private func liveHandle(
            _ id: String, _ ctx: Context
        ) throws -> Handle {
            guard let r = handles[id],
                  r.pluginId == ctx.pluginId,
                  r.runId == ctx.runId else {
                throw Failure(
                    code: "attachment_handle_not_found")
            }
            if nowMs() >= r.expiresAtMs {
                handles[id] = nil
                throw Failure(
                    code: "attachment_handle_expired")
            }
            return r
        }
        private func liveUpload(
            _ id: String, _ ctx: Context
        ) throws -> Upload {
            guard let r = uploads[id],
                  r.pluginId == ctx.pluginId,
                  r.runId == ctx.runId else {
                throw Failure(
                    code: "attachment_upload_not_found")
            }
            if nowMs() >= r.expiresAtMs {
                uploads[id] = nil
                throw Failure(
                    code: "attachment_handle_expired")
            }
            return r
        }
        private func resolveLive(
            _ r: Handle) throws -> Resolved {
            guard let att = resolve(
                r.noteId, r.attachmentId) else {
                throw Failure(
                    code: "attachment_not_found")
            }
            if att.locked {
                handles[r.id] = nil
                throw Failure(code: "note_locked")
            }
            return att
        }
        private func meta(_ r: Handle,
                          _ att: Resolved) -> Meta {
            Meta(handle: r.id, name: att.name,
                 mime: att.mime,
                 bytes: att.bytes.count,
                 purpose: r.purpose,
                 expiresAtMs: r.expiresAtMs)
        }
        func open(_ ctx: Context, noteId: String,
                  attachmentId: String,
                  purpose: String) throws -> Meta {
            try gate(); try check(ctx, "read")
            guard BridgeAttachmentHandles.purposes
                .contains(purpose) else {
                throw Failure(code: "invalid_params")
            }
            let mine = handles.values.filter {
                $0.pluginId == ctx.pluginId
                    && $0.runId == ctx.runId
            }.count
            if mine >= BridgeAttachmentHandles
                .maxHandles {
                throw Failure(
                    code: "plugin_quota_exceeded")
            }
            let rec = Handle(
                id: "att_" + UUID().uuidString
                    .replacingOccurrences(
                        of: "-", with: "")
                    .lowercased(),
                pluginId: ctx.pluginId,
                runId: ctx.runId, noteId: noteId,
                attachmentId: attachmentId,
                purpose: purpose,
                expiresAtMs: nowMs()
                    + Int64(BridgeAttachmentHandles
                        .handleTtlMs))
            let att = try resolveLive(rec)
            if att.bytes.count
                > BridgeAttachmentHandles.maxBytes {
                throw Failure(
                    code: "attachment_too_large")
            }
            handles[rec.id] = rec
            return meta(rec, att)
        }
        func stat(_ ctx: Context,
                  handle: String) throws -> Meta {
            try gate(); try check(ctx, "read")
            let rec = try liveHandle(handle, ctx)
            return meta(rec, try resolveLive(rec))
        }
        func readChunk(
            _ ctx: Context, handle: String,
            offset: Int, maxBytes: Int
        ) throws -> (data: Data, nextOffset: Int?) {
            try gate(); try check(ctx, "read")
            let rec = try liveHandle(handle, ctx)
            if rec.purpose != "read" {
                throw Failure(
                    code: "attachment_purpose_mismatch")
            }
            if offset < 0 || maxBytes <= 0 {
                throw Failure(code: "invalid_params")
            }
            if maxBytes > BridgeAttachmentHandles
                .chunkBytes {
                throw Failure(
                    code: "attachment_chunk_too_large")
            }
            let att = try resolveLive(rec)
            if offset > att.bytes.count {
                throw Failure(code: "invalid_params")
            }
            let end = min(offset + maxBytes,
                          att.bytes.count)
            let slice = att.bytes.subdata(
                in: offset..<end)
            return (slice,
                    end < att.bytes.count ? end : nil)
        }
        /// host-only：net/share/ai 内部解析，
        /// 不注入脚本；purpose 须与铸造一致。
        func consume(
            _ ctx: Context, handle: String,
            purpose: String
        ) throws -> (noteId: String,
                     attachmentId: String,
                     resolved: Resolved) {
            try gate(); try check(ctx, "read")
            let rec = try liveHandle(handle, ctx)
            if rec.purpose != purpose {
                throw Failure(
                    code: "attachment_purpose_mismatch")
            }
            return (rec.noteId, rec.attachmentId,
                    try resolveLive(rec))
        }
        func close(_ ctx: Context,
                   handle: String) throws -> Bool {
            try gate()
            guard let r = handles[handle],
                  r.pluginId == ctx.pluginId,
                  r.runId == ctx.runId else {
                return false
            }
            handles[handle] = nil
            return true
        }
        func beginWrite(
            _ ctx: Context, noteId: String,
            name: String, mime: String,
            totalBytes: Int
        ) throws -> (uploadId: String,
                     expiresAtMs: Int64) {
            try gate(); try check(ctx, "write")
            if name.isEmpty || totalBytes < 0 {
                throw Failure(code: "invalid_params")
            }
            if totalBytes > BridgeAttachmentHandles
                .maxBytes {
                throw Failure(
                    code: "attachment_too_large")
            }
            if noteLocked(noteId) {
                throw Failure(code: "note_locked")
            }
            let mine = uploads.values.filter {
                $0.pluginId == ctx.pluginId
                    && $0.runId == ctx.runId
            }.count
            if mine >= BridgeAttachmentHandles
                .maxUploads {
                throw Failure(
                    code: "plugin_quota_exceeded")
            }
            let rec = Upload(
                id: "upl_" + UUID().uuidString
                    .replacingOccurrences(
                        of: "-", with: "")
                    .lowercased(),
                pluginId: ctx.pluginId,
                runId: ctx.runId, noteId: noteId,
                name: name, mime: mime,
                totalBytes: totalBytes,
                expiresAtMs: nowMs()
                    + Int64(BridgeAttachmentHandles
                        .handleTtlMs))
            uploads[rec.id] = rec
            return (rec.id, rec.expiresAtMs)
        }
        func writeChunk(
            _ ctx: Context, uploadId: String,
            seq: Int, data: Data
        ) throws -> Int {
            try gate(); try check(ctx, "write")
            var rec = try liveUpload(uploadId, ctx)
            if seq != rec.nextSeq {
                throw Failure(code: "invalid_params")
            }
            if data.count > BridgeAttachmentHandles
                .chunkBytes {
                throw Failure(
                    code: "attachment_chunk_too_large")
            }
            if rec.received.count + data.count
                > rec.totalBytes {
                throw Failure(code: "invalid_params")
            }
            rec.received.append(data)
            rec.nextSeq += 1
            uploads[uploadId] = rec
            return rec.received.count
        }
        func commitWrite(
            _ ctx: Context, uploadId: String
        ) throws -> (attachmentId: String,
                     blockId: String) {
            try gate(); try check(ctx, "write")
            let rec = try liveUpload(uploadId, ctx)
            if rec.received.count != rec.totalBytes {
                throw Failure(
                    code: "attachment_upload_incomplete")
            }
            if noteLocked(rec.noteId) {
                uploads[uploadId] = nil
                throw Failure(code: "note_locked")
            }
            uploads[uploadId] = nil
            let out = commit(rec.noteId, rec.name,
                             rec.mime, rec.received)
            return (out.0, out.1)
        }
        func abortWrite(
            _ ctx: Context, uploadId: String
        ) throws -> Bool {
            try gate()
            guard let r = uploads[uploadId],
                  r.pluginId == ctx.pluginId,
                  r.runId == ctx.runId else {
                return false
            }
            uploads[uploadId] = nil
            return true
        }
        /// 运行结束/停用/卸载/吊销全清。
        @discardableResult
        func revokeAll(pluginId: String) -> Int {
            let h = handles.filter {
                $0.value.pluginId == pluginId
            }.keys
            let u = uploads.filter {
                $0.value.pluginId == pluginId
            }.keys
            h.forEach { handles[$0] = nil }
            u.forEach { uploads[$0] = nil }
            return h.count + u.count
        }
    }

    /// 系统分享面衔接单点（宿主面唯一入口）：
    /// UIActivityViewController 拉起、目标由用户
    /// 选；安全面标记 moment.safety.share 使界面
    /// 操控不可驱动；iPad popover 锚点防崩。完成
    /// 回 {presented,completed,target}（target 为
    /// activity rawValue，无则 null，与 Web 同形）。
    static func present(
        _ payload: Payload, from top: UIViewController,
        completion: @escaping ([String: Any]) -> Void
    ) {
        var items: [Any] = []
        if !payload.title.isEmpty {
            items.append(payload.title) }
        if !payload.text.isEmpty {
            items.append(payload.text) }
        if let url = payload.url { items.append(url) }
        let vc = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil)
        vc.view.accessibilityIdentifier =
            "moment.safety.share"
        vc.completionWithItemsHandler = {
            activity, completed, _, _ in
            completion(["presented": true,
                "completed": completed,
                "target": activity?.rawValue ?? NSNull()])
        }
        vc.popoverPresentationController?.sourceView =
            top.view
        vc.popoverPresentationController?.sourceRect =
            CGRect(x: top.view.bounds.midX,
                   y: top.view.bounds.midY,
                   width: 1, height: 1)
        top.present(vc, animated: true)
    }
}

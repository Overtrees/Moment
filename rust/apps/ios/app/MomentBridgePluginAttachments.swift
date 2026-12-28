// ── moment.attachments iOS 注入（宿主 API
// 二期附件句柄启用批，2026-12-28 线 K
// 编辑页 census 真缺口根治）：脚本面与 Web
// host.js Worker 注入同形（open/stat/
// readChunk/close/beginWrite/writeChunk/
// commitWrite/abortWrite），状态机认既有
// BridgeAttachmentHandles.Registry 同形同码
// 同上限（契约 bridge/contract/
// ATTACHMENT-HANDLES.md），本文件只做宿主
// 接线：声明（manifest attachments:true，
// 签名 att 段绑定）∩ 配对勾选 read/write
// 分层授权、真存储 resolve/commit、锁定篇
// 拒读拒写、在席编辑守卫。字节不进脚本，
// readChunk 分块为唯一例外；写入三段原子
// 落块（image mime 落 image 块、余落
// attachment 块，与 Web commit 同判、节点
// 形认 iOS 既有块形）。确认面不可驱动口
// 径不变：本面无确认弹窗，uiDrive 安全面
// 与预授权门（kind=attachments 默认拒）
// 不变。类型面与 Web 同账：无 mime 白名单
// （任意类型落 attachment 块惰性呈现，
// image/* 落 image 块），访问范围认篇属主
// 引用校验（附件须被该篇引用），大小/句
// 柄/上传/TTL 上限认 Registry 常量。
// featureEnabled 常量翻转在 G2 在飞文件
// MomentBridgeToolSets.swift，本批以显式
// enabled:true 构造注册表翻开 iOS 面，常
// 量与 conformance 断言改判随 G2 合并停报
// 协调者（不碰其 dirty 文件）。

import Foundation
import JavaScriptCore
import UniformTypeIdentifiers

enum BridgePluginAttachments {
    /// iOS 注入开关：本批翻开。capabilities
    /// features.attachments 认本开关∩声明。
    static let enabled = true

    /// 节点树附件引用全集：任意层级 fileId
    /// 字符串值（core attachment_refs 普查
    /// 同口径，含 gallery items/图文/背景图
    /// 载体形）。
    static func fileRefs(
        in value: Any
    ) -> Set<String> {
        var out = Set<String>()
        func walk(_ v: Any) {
            if let d = v as? [String: Any] {
                for (k, sub) in d {
                    if k == "fileId",
                       let fid = sub as? String,
                       !fid.isEmpty {
                        out.insert(fid)
                    } else {
                        walk(sub)
                    }
                }
            } else if let a = v as? [Any] {
                a.forEach(walk)
            }
        }
        walk(value)
        return out
    }

    /// 篇引用全集：块树 + 背景图引用。
    static func memoRefs(
        _ item: MemoItem
    ) -> Set<String> {
        var out = Set<String>()
        for b in item.blocks {
            out.formUnion(fileRefs(
                in: b.flushedNode()))
        }
        if let bg = item.bgImageFileId {
            out.insert(bg)
        }
        return out
    }

    /// 在店附件 id 集（FFI 清单真源；拉取
    /// 失败回 nil，调用方按名/型表回落判存
    /// 在，不把故障伪装成不存在）。
    static func storedIds(
        _ library: Library
    ) -> Set<String>? {
        guard let json = try? library.lib?
                .attachmentIdsJson(),
              let data = json.data(using: .utf8),
              let ids = try? JSONSerialization
                .jsonObject(with: data)
                as? [String]
        else { return nil }
        return Set(ids)
    }

    /// mime 回落：清单类型优先；原生入店
    /// mime 恒空（判图回落扩展名既有口径），
    /// 按文件名扩展名经 UTType 补真值，仍无
    /// 回 octet-stream（Web resolve 同回落）。
    static func mime(
        stored: String, name: String
    ) -> String {
        if !stored.isEmpty { return stored }
        let ext = (name as NSString)
            .pathExtension.lowercased()
        if !ext.isEmpty,
           let t = UTType(filenameExtension: ext),
           let m = t.preferredMIMEType {
            return m
        }
        return "application/octet-stream"
    }

    /// resolve 真存储面（Web plugin_host
    /// attachment_resolve 同账）：篇不存在/
    /// 附件未被该篇引用/不在店回 nil（注册
    /// 表回 attachment_not_found，不作存在性
    /// 探针）；锁定篇只回 locked 不回名/字
    /// 节；超限由注册表按字节数回
    /// attachment_too_large。
    static func resolve(
        library: Library, noteId: String,
        attachmentId: String
    ) -> BridgeAttachmentHandles.Resolved? {
        guard let item = BridgeReadTools
            .allMemos(library)
            .first(where: { $0.id == noteId })
        else { return nil }
        if item.locked {
            return .init(name: "", mime: "",
                         bytes: Data(),
                         locked: true)
        }
        guard memoRefs(item).contains(attachmentId)
        else { return nil }
        if let ids = storedIds(library),
           !ids.contains(attachmentId) {
            return nil
        }
        let name = library
            .attachmentNames[attachmentId]
            ?? attachmentId
        return .init(
            name: name,
            mime: mime(
                stored: library
                    .attachmentTypes[attachmentId]
                    ?? "",
                name: name),
            bytes: library.attachmentData(
                attachmentId),
            locked: false)
    }

    /// commit 真落块（Web attachment_commit
    /// 同账）：字节经入店漏斗 storeAttachment
    /// （去重/存储不足/只读守卫同原生入口），
    /// image mime 落 image 块、余落
    /// attachment 块追加篇末并 persist；落
    /// 盘后回读块在册才算成，任一步失败回
    /// 空对（调用方映射回码，不假成功）。
    static func commit(
        library: Library, noteId: String,
        name: String, mime: String, data: Data
    ) -> (String, String) {
        guard var item = BridgeReadTools
            .allMemos(library)
            .first(where: { $0.id == noteId }),
              !item.locked,
              item.deletedAtMs == nil,
              let fid = library.storeAttachment(
                data, name: name)
        else { return ("", "") }
        let blockId = "b-" + UUID().uuidString
            .prefix(8).lowercased()
        let node: [String: Any] =
            mime.hasPrefix("image/")
            ? ["id": blockId, "type": "image",
               "attrs": ["fileId": fid],
               "children": [[String: Any]]()]
            : ["id": blockId, "type": "attachment",
               "attrs": ["fileId": fid,
                         "name": name,
                         "size": data.count],
               "children": [[String: Any]]()]
        item.blocks.append(BlockState(node: node))
        library.persist(item)
        guard library.memos.first(
                where: { $0.id == noteId })?
                .blocks.contains(
                    where: { $0.id == blockId })
                == true
        else { return ("", "") }
        DiagLog.shared.log(.info,
            "PLUGIN attachment commit "
            + "note=\(noteId) fid=\(fid) "
            + "bytes=\(data.count) src=plugin")
        return (fid, blockId)
    }

    static func noteLocked(
        library: Library, noteId: String
    ) -> Bool {
        BridgeReadTools.allMemos(library)
            .first(where: { $0.id == noteId })?
            .locked ?? false
    }
}

extension PluginRunSession {
    /// 原生块注册：__momentAttachments(op,
    /// argsJSON) 与 data/config 同信封形，
    /// JS 包装面在 injectMoment 字面量内与
    /// Web Worker 注入同形。脚本直调原生名
    /// 亦同门（声明/授权/锁定全在原生判）。
    func injectAttachmentsNative(
        into context: JSContext
    ) {
        let block: @convention(block)
            (String, String) -> String = {
            [weak self] op, argsJSON in
            guard let self else {
                return Self.envelopeError(
                    code: "plugin_host_unavailable",
                    message: "host session ended")
            }
            return self.attachmentsOp(
                op, argsJSON: argsJSON)
        }
        context.setObject(
            block,
            forKeyedSubscript:
                "__momentAttachments" as NSString)
    }

    /// 运行结束全清句柄/上传（契约生命周
    /// 期：句柄不超本次运行）。
    func revokeAttachments() {
        let n = attachmentRegistry?
            .revokeAll(pluginId: package.id) ?? 0
        attachmentRegistry = nil
        attachmentUploadNotes = [:]
        if n > 0 {
            DiagLog.shared.log(.info,
                "PLUGIN attachments revoked "
                + "count=\(n) "
                + "src=plugin:\(package.id)")
        }
    }

    /// moment.attachments 原生侧：门序与 Web
    /// dispatcher 同式——预授权（默认拒）/
    /// 取消/deadline/配额计入 call 共用账 →
    /// 主队列执行注册表（Library 主队列口
    /// 径与 moment.call 分发同式）→ 信封回
    /// 执。声明∩授权∩属主∩锁定门认注册表。
    func attachmentsOp(
        _ op: String, argsJSON: String
    ) -> String {
        if let denied = preauthGate(
            kind: "attachments") { return denied }
        if cancelled {
            return Self.envelopeError(
                code: "plugin_cancelled",
                message: "plugin run cancelled "
                    + "by user or system")
        }
        guard Date() < currentDeadline else {
            return Self.envelopeError(
                code: "plugin_timeout",
                message: "plugin execution "
                    + "deadline exceeded")
        }
        callCount += 1
        onProgress?(callCount)
        guard callCount
                <= BridgePluginHost.maxCallsPerRun
        else {
            return Self.envelopeError(
                code: "plugin_quota_exceeded",
                message: "call quota exceeded")
        }
        guard let args = BridgeJSON
            .parseObject(argsJSON) else {
            return Self.envelopeError(
                code: "invalid_params",
                message: "args must be a JSON object")
        }
        let sem = DispatchSemaphore(value: 0)
        var envelope: String?
        DispatchQueue.main.async { [weak self] in
            envelope = self?.performAttachments(
                op, args: args)
            sem.signal()
        }
        let remain = currentDeadline
            .timeIntervalSinceNow
        guard remain > 0,
              sem.wait(timeout: .now() + remain)
                == .success,
              let envelope
        else {
            return Self.envelopeError(
                code: "plugin_timeout",
                message: "attachments op exceeded "
                    + "plugin deadline")
        }
        return envelope
    }

    /// 主队列本体：注册表懒构造（enabled
    /// 显式翻开，resolve/commit/noteLocked
    /// 认 coordinator 当前 Library，库未就
    /// 绪回 attachment_feature_disabled 与
    /// Web 无钩子同码不假成功）。
    private func performAttachments(
        _ op: String, args: [String: Any]
    ) -> String {
        func fail(_ code: String,
                  _ msg: String) -> String {
            DiagLog.shared.log(.warn,
                "PLUGIN attachments_refused "
                + "op=\(op) code=\(code) "
                + "src=plugin:\(package.id)")
            return Self.envelopeError(
                code: code, message: msg)
        }
        guard BridgePluginAttachments.enabled,
              let library = coordinator.library
        else {
            return fail(
                "attachment_feature_disabled",
                "moment.attachments is disabled")
        }
        if attachmentRegistry == nil {
            let coordinator = self.coordinator
            attachmentRegistry =
                BridgeAttachmentHandles.Registry(
                    enabled: true,
                    resolve: { noteId, attId in
                        guard let lib =
                                coordinator.library
                        else { return nil }
                        return BridgePluginAttachments
                            .resolve(
                                library: lib,
                                noteId: noteId,
                                attachmentId: attId)
                    },
                    commit: { noteId, name,
                              mime, data in
                        guard let lib =
                                coordinator.library
                        else { return ("", "") }
                        return BridgePluginAttachments
                            .commit(
                                library: lib,
                                noteId: noteId,
                                name: name,
                                mime: mime,
                                data: data)
                    },
                    noteLocked: { noteId in
                        guard let lib =
                                coordinator.library
                        else { return false }
                        return BridgePluginAttachments
                            .noteLocked(
                                library: lib,
                                noteId: noteId)
                    })
        }
        guard let reg = attachmentRegistry else {
            return fail(
                "attachment_feature_disabled",
                "moment.attachments is disabled")
        }
        let ctx = BridgeAttachmentHandles.Context(
            pluginId: package.id,
            runId: attachmentRunId,
            declared: package.manifest.attachments,
            grants: Set(coordinator.scopes)
                .intersection(["read", "write"]))
        func str(_ k: String) -> String? {
            args[k] as? String
        }
        func int(_ k: String) -> Int? {
            guard let n = args[k] as? NSNumber,
                  String(cString: n.objCType) != "c",
                  n.doubleValue
                    == n.doubleValue.rounded()
            else { return nil }
            return n.intValue
        }
        func metaDict(
            _ m: BridgeAttachmentHandles.Meta
        ) -> [String: Any] {
            ["handle": m.handle, "name": m.name,
             "mime": m.mime, "bytes": m.bytes,
             "purpose": m.purpose,
             "expiresAt": m.expiresAtMs]
        }
        do {
            let result: [String: Any]
            switch op {
            case "open":
                guard let noteId = str("noteId"),
                      let attId =
                        str("attachmentId"),
                      let purpose = str("purpose")
                else {
                    return fail("invalid_params",
                        "noteId/attachmentId/"
                        + "purpose required")
                }
                result = metaDict(try reg.open(
                    ctx, noteId: noteId,
                    attachmentId: attId,
                    purpose: purpose))
            case "stat":
                guard let handle = str("handle")
                else {
                    return fail("invalid_params",
                        "handle required")
                }
                result = metaDict(try reg.stat(
                    ctx, handle: handle))
            case "readChunk":
                guard let handle = str("handle")
                else {
                    return fail("invalid_params",
                        "handle required")
                }
                let offset = args["offset"] == nil
                    ? 0 : int("offset")
                let maxBytes = args["maxBytes"] == nil
                    ? BridgeAttachmentHandles
                        .chunkBytes
                    : int("maxBytes")
                guard let offset, let maxBytes
                else {
                    return fail("invalid_params",
                        "offset/maxBytes invalid")
                }
                let chunk = try reg.readChunk(
                    ctx, handle: handle,
                    offset: offset,
                    maxBytes: maxBytes)
                var out: [String: Any] = [
                    "dataB64": chunk.data
                        .base64EncodedString(),
                    "offset": offset,
                    "returnedBytes": chunk.data.count,
                ]
                if let next = chunk.nextOffset {
                    out["nextOffset"] = next
                }
                result = out
            case "close":
                guard let handle = str("handle")
                else {
                    return fail("invalid_params",
                        "handle required")
                }
                result = ["closed": try reg.close(
                    ctx, handle: handle)]
            case "beginWrite":
                guard let noteId = str("noteId"),
                      let name = str("name"),
                      let total = int("totalBytes")
                else {
                    return fail("invalid_params",
                        "noteId/name/totalBytes "
                        + "required")
                }
                // 篇存在性与在席守卫先于铸造：
                // 不存在回 attachment_not_found
                // （Web commit 同码提前到 begin，
                // 不铸死上传）；在席编辑篇拒写
                // 同正文写 memo_busy（编辑会话
                // 保存会覆盖篇末追加块）。
                guard BridgeReadTools
                    .allMemos(library)
                    .contains(where: {
                        $0.id == noteId
                            && $0.deletedAtMs == nil
                    })
                else {
                    return fail(
                        "attachment_not_found",
                        "note not found")
                }
                if let busy = BridgeEditorSeat
                    .seatedConflict(
                        memoId: noteId,
                        library: library,
                        purpose: "attachment "
                            + "commit on the "
                            + "library path") {
                    return fail(busy.code,
                                busy.message)
                }
                let up = try reg.beginWrite(
                    ctx, noteId: noteId, name: name,
                    mime: str("mime")
                        ?? "application/octet-stream",
                    totalBytes: total)
                attachmentUploadNotes[up.uploadId] =
                    noteId
                result = ["uploadId": up.uploadId,
                          "expiresAt": up.expiresAtMs]
            case "writeChunk":
                guard let uploadId = str("uploadId"),
                      let seq = int("seq"),
                      let b64 = str("dataB64"),
                      b64.count % 4 == 0,
                      b64.allSatisfy({
                          $0.isLetter || $0.isNumber
                              || $0 == "+" || $0 == "/"
                              || $0 == "="
                      }),
                      let data = Data(
                        base64Encoded: b64)
                else {
                    return fail("invalid_params",
                        "uploadId/seq/dataB64 "
                        + "required")
                }
                result = ["receivedBytes":
                    try reg.writeChunk(
                        ctx, uploadId: uploadId,
                        seq: seq, data: data)]
            case "commitWrite":
                guard let uploadId = str("uploadId")
                else {
                    return fail("invalid_params",
                        "uploadId required")
                }
                // 在席守卫不消费上传：关编辑页
                // 后 TTL 内可重试提交。
                if let noteId =
                    attachmentUploadNotes[uploadId],
                   let busy = BridgeEditorSeat
                    .seatedConflict(
                        memoId: noteId,
                        library: library,
                        purpose: "attachment "
                            + "commit on the "
                            + "library path") {
                    return fail(busy.code,
                                busy.message)
                }
                let out = try reg.commitWrite(
                    ctx, uploadId: uploadId)
                let noteId =
                    attachmentUploadNotes[uploadId]
                attachmentUploadNotes[uploadId] = nil
                guard !out.attachmentId.isEmpty,
                      !out.blockId.isEmpty
                else {
                    // 入店/落块失败诚实回码：篇已
                    // 消失回 not_found，余（存储
                    // 满/只读）回 quota 同 Web
                    // StorageFull 口径。
                    let gone = noteId.map { id in
                        !BridgeReadTools
                            .allMemos(library)
                            .contains(where: {
                                $0.id == id
                            })
                    } ?? false
                    return fail(
                        gone
                            ? "attachment_not_found"
                            : "plugin_quota_exceeded",
                        "attachment commit failed")
                }
                result = [
                    "attachmentId": out.attachmentId,
                    "blockId": out.blockId,
                ]
            case "abortWrite":
                guard let uploadId = str("uploadId")
                else {
                    return fail("invalid_params",
                        "uploadId required")
                }
                attachmentUploadNotes[uploadId] = nil
                result = ["aborted":
                    try reg.abortWrite(
                        ctx, uploadId: uploadId)]
            default:
                return fail("invalid_params",
                    "unknown attachments op: " + op)
            }
            return BridgeJSON.stringify([
                "ok": true, "result": result,
            ]) ?? fail("internal",
                       "result encode failed")
        } catch let e
            as BridgeAttachmentHandles.Failure {
            return fail(e.code, e.code)
        } catch {
            return fail("internal",
                        "attachments op failed")
        }
    }
}

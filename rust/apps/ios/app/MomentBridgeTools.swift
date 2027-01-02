// ── MCP 桥工具分发 + 工具集（M1 只读 + M2 写面）──
// 分发器边界（方案 §4/§7）：能力分层判定（write
// /ops 未授回 scope_denied、绝不静默放行）；数据
// 写一律经快照先行 + 幂等去重 + docHash 乐观并
// 发（BridgeWriteSupport/BridgeWriteTools）；高
// 危三件（永久删除/尝试正常启动/布防安全模式）
// 另加两段提交。
// 安全模式下分发器转受限形态（可用集见 safe
// LimitedTools），其余一律 safe_mode_limited，
// 不假成功。全部工具走 App 内部模型（Library/
// DiagLog/Ops），不做合成触摸（搜索走只读访问
// 器；块级结构写走 Library 文档路径，见
// BridgeWriteTools 的口径注记）。

import Foundation
import UIKit

final class BridgeDispatcher {
    static let shared = BridgeDispatcher()

    private var actionTokens: [String: (
        tool: String, hash: String, expiresAt: Date)] = [:]

    /// 参数哈希（两段提交与幂等共用口径）：规范
    /// JSON 的 sha256，剔除 dryRun/actionToken 两
    /// 个流程字段，其余参数全量入哈希。
    static func paramsHash(_ args: [String: Any]) -> String {
        var a = args
        a.removeValue(forKey: "dryRun")
        a.removeValue(forKey: "actionToken")
        return BridgeCanonical.sha256Hex(a) ?? ""
    }

    /// 已执行队列 id 集（档3 去重真源，落盘
    /// UserDefaults，上限 100 滚动丢最旧）。
    static var queueExecutedIds: [String] {
        UserDefaults.standard.stringArray(
            forKey: "bridgeQueueExecutedIds") ?? []
    }

    static func markQueueExecuted(_ id: String) {
        var ids = queueExecutedIds
        guard !ids.contains(id) else { return }
        ids.append(id)
        if ids.count > 100 {
            ids.removeFirst(ids.count - 100)
        }
        UserDefaults.standard.set(
            ids, forKey: "bridgeQueueExecutedIds")
    }

    func dispatch(
        name: String, rawArgs: [String: Any],
        library: Library?,
        coordinator: BridgeCoordinator,
        declaredTools: Set<String>? = nil,
        localCall: Bool = false,
        source: String = "ai",
        completion: @escaping ([String: Any]) -> Void) {
        var args = rawArgs
        // 档3 队列去重：中继下发带 _queueId，剥离
        // 后查已执行集——回包丢失重下发不重复执行
        // （回 deduped 诚实标记）；执行收口（done）
        // 时落账，上限 100 枚滚动。
        let queueId = args.removeValue(
            forKey: "_queueId") as? String
        // 插件自检探针保留标记：剥离后不入调用
        // 记录（故意失败路径验证回码，如导出核对
        // failPath），Diag 仍留决策行。只认插件
        // 本地调用，AI 路带标记不生效防藏记录。
        let isProbe = localCall
            && (args.removeValue(forKey: "_probe")
                as? Bool) == true
        if !localCall {
            args.removeValue(forKey: "_probe")
        }
        if let queueId,
           Self.queueExecutedIds.contains(queueId) {
            DiagLog.shared.log(.info,
                "BRIDGE queue deduped id=\(queueId) "
                + "tool=\(name) src=bridge-queue")
            completion(BridgeResult.ok([
                "queued": true, "deduped": true,
                "queueId": queueId,
            ]))
            return
        }
        // 加密会话（阶段三）：解帧后置位，回包
        // 同会话封帧；解帧前错误恒明文码。
        var e2eSession: BridgeE2E.Session?
        let t0 = Date()
        var liveOpId: String? = nil
        // 桥实况调度钩子（fix_live_activity_
        // scheduling）：调用入/出单点——began 在
        // 分发入口、ended 在 done 唯一出口漏斗
        // （下方），活动只覆盖真实调用区间；异步
        // 工具（editor_open 等）的 done 在其
        // completion 收口时才走，在飞期同样在覆
        // 盖内。判据是「有调用到达」本身，不以工
        // 具名/结果/时长过滤（连接与心跳不经分发
        // 器，天然不在覆盖内）。
        // 诊断回读/测试面不挂岛：内部轮询
        // （diag_tail 进度报每轮拉日志）不是
        // 用户工作，挂岛只剩「后台任务/已完
        // 成」尾驻噪音（2026-12-31 真机照片
        // 定因：连接本身不挂岛，挂岛的是诊
        // 断调用）。真实工作照常按调用触发。
        let presentIsland =
            !Self.diagOpsTools.contains(name)
            && !Self.bridgeTestTools.contains(name)
        if presentIsland {
            MomentLiveOps.shared.bridgeWorkBegan(
                label: name,
                title: MomentLiveOps.toolTitle(name))
        }
        func done(_ result: [String: Any], code: String) {
            if let queueId {
                Self.markQueueExecuted(queueId)
            }
            let ms = Int(Date().timeIntervalSince(t0) * 1000)
            if isProbe {
                DiagLog.shared.log(.info,
                    "BRIDGE probe tool=\(name) "
                    + "ms=\(ms) code=\(code) "
                    + "src=\(source)")
            } else {
                coordinator.recordCall(
                    tool: name, code: code,
                    ms: ms, source: source)
            }
            // 呈现成败认真实失败判据单源（诊断/
            // 探针/参数类不翻岛失败态）；记录账
            // 面上方已记真码。
            let presentOk = !BridgeLiveScheduler
                .countsAsFailure(
                    code: code, isProbe: isProbe,
                    isDiagnostic:
                        Self.diagOpsTools.contains(name)
                        || Self.bridgeTestTools
                            .contains(name))
            if presentIsland {
                MomentLiveOps.shared.bridgeWorkEnded(
                    success: presentOk, label: name)
            }
            if let liveOpId {
                MomentContinuedProcessing.shared.finish(
                    id: liveOpId,
                    success: presentOk, step: name)
            }
            completion(result)
        }
        func fail(_ e: BridgeToolError) {
            if let e2eSession,
               let sealed = BridgeE2E.seal(
                payload: [
                    "code": e.code,
                    "message": e.message,
                    "retryable": e.retryable,
                ], session: e2eSession) {
                var r = BridgeResult.ok(sealed)
                r["isError"] = true
                done(r, code: e.code)
                return
            }
            done(BridgeResult.error(e), code: e.code)
        }
        guard BridgeProto.toolNames.contains(name) else {
            fail(BridgeToolError(
                code: "unknown_tool",
                message: "tool not in manifest: \(name)"))
            return
        }
        // ops_get_sources 由中继侧执行（origin=relay）；
        // 若帧误达 App，诚实回 unknown_tool。
        // events_poll 同为中继执行（事件环在中继）。
        if BridgeToolDeclaration
            .relayExecutedTools.contains(name) {
            fail(BridgeToolError(
                code: "unknown_tool",
                message: "\(name) is relay-executed"))
            return
        }
        // Bridge 测试面隔离（波次 2）：uitest/scenarios/
        // metrics/export_probe 工具实现仅在
        // MOMENT_BRIDGE_TESTS 包内编入；生产包工具名
        // 仍在清单（清单哈希双 flavor 同值），调用诚
        // 实回 bridge_tests_disabled，不假成功。
        #if !MOMENT_BRIDGE_TESTS
        if Self.bridgeTestTools.contains(name) {
            fail(BridgeToolError(
                code: "bridge_tests_disabled",
                message: "bridge test tools are not "
                    + "compiled into this build"))
            return
        }
        #endif
        // 受限形态：安全模式，或合并指令（源头缓
        // 存 ∪ 未到期桥命令，M3c 合并单点）已置
        // forceSafeMode（写面先于读面收紧，方案
        // §9.6 纵深防御——§9.6 明文分发前复查合
        // 并指令，本批起三处深查同走合并口径）。
        let limited = (library?.bootIsSafe ?? false)
            || BridgeOpsCommandStore.effectiveNow()
                .forceSafeMode
        if limited, !Self.safeLimitedTools.contains(name) {
            fail(BridgeToolError(
                code: "safe_mode_limited",
                message: "safe mode: tool not in the "
                    + "limited dispatcher set"))
            return
        }
        // 能力门（分层、明确回码，不静默放行）。
        // 查看层 read 门（2026-12-26 裁定）：非
        // write/ops/测试面工具须 read，未配对
        // 不可跑只读插件。
        if !Self.writeScopeTools.contains(name),
           !Self.opsScopeTools.contains(name),
           !Self.diagOpsTools.contains(name),
           !Self.uiTestScopeTools.contains(name),
           !Self.uiDriveScopeTools.contains(name),
           !Self.bridgeTestTools.contains(name),
           !coordinator.scopes.contains("read") {
            fail(BridgeToolError(
                code: "scope_denied",
                message: "\(name) requires read scope"))
            return
        }
        if Self.writeScopeTools.contains(name),
           !coordinator.scopes.contains("write") {
            fail(BridgeToolError(
                code: "scope_denied",
                message: "\(name) requires write scope"))
            return
        }
        if Self.opsScopeTools.contains(name),
           !coordinator.scopes.contains("ops") {
            fail(BridgeToolError(
                code: "scope_denied",
                message: "\(name) requires ops scope"))
            return
        }
        if Self.uiTestScopeTools.contains(name),
           !coordinator.scopes.contains("ops") {
            fail(BridgeToolError(
                code: "scope_denied",
                message: "\(name) requires ops scope"))
            return
        }
        if Self.uiDriveScopeTools.contains(name),
           !coordinator.scopes.contains("ui") {
            fail(BridgeToolError(
                code: "scope_denied",
                message: "\(name) requires ui scope"))
            return
        }
        // 诊断回读核 ops（一期⑥，救援豁免）。
        if Self.diagOpsTools.contains(name),
           !limited,
           !coordinator.scopes.contains("ops") {
            fail(BridgeToolError(
                code: "scope_denied",
                message: "\(name) requires ops scope"))
            return
        }
        // 工具级声明门（裁定 C 地基）：插件宿主
        // 传入声明集时，集外工具一律拒绝（声明
        // 校验在安装面，运行时只认交集结果）。
        if let declaredTools,
           !declaredTools.contains(name) {
            fail(BridgeToolError(
                code: "scope_denied",
                message: "\(name) not in declared "
                    + "tool set"))
            return
        }
        // 端到端加密帧（裁定 A）：带 _e2e 先解帧
        // （篡改/坏帧回 e2e_decrypt_failed，不回
        // 退明文）；正文写+批量无帧一律
        // e2e_required。解帧在 scope 门后、两段/
        // 幂等哈希前——哈希认明文真参数。本地
        // 插件调用（阶段四）不经 relay、正文不
        // 出设备，localCall 豁免帧面——仅宿主单
        // 点传入（锁 [304] 核传入点唯一），远程
        // 路径恒 false 不降级。
        if !localCall {
        switch BridgeE2E.open(
            args: args, tool: name,
            pairingId: coordinator.pairingId ?? "") {
        case .failure(let e):
            fail(e)
            return
        case .success(let opened):
            if let opened {
                args = opened.args
                e2eSession = opened.session
            } else if BridgeE2E.requiredTools
                .contains(name) {
                fail(BridgeToolError(
                    code: "e2e_required",
                    message: "\(name) requires an "
                        + "end-to-end encrypted "
                        + "frame (_e2e v"
                        + "\(BridgeE2E.version))"))
                return
            }
        }
        }
        // 场景受理门（M3a，plan_bridge_m3.md
        // §5.1）：scenarios_run 不入任何 scope 集
        // 合——逐景 scope 由场景注册表声明、在此
        // 一次验足并点名缺层（中继侧同理不设集
        // 合门，声明制裁定在 App）；参数面只许声
        // 明的标量键；数据写前置门与 uitest_run
        // 同序同码在此补齐（本工具不入 dataWrite
        // Tools——其写步在场景内经快照纪律自管）。
        #if MOMENT_BRIDGE_TESTS
        var scenarioDesc: BridgeScenarioDescriptor?
        if name == "scenarios_run" {
            guard let sid = args["scenario"]
                    as? String, !sid.isEmpty else {
                fail(.invalidParams(
                    "scenario required"))
                return
            }
            guard let desc = BridgeScenarioRegistry
                .descriptor(sid) else {
                fail(.invalidParams(
                    "unknown scenario: \(sid)"))
                return
            }
            scenarioDesc = desc
            let params = args["params"]
                as? [String: Any] ?? [:]
            if let e = BridgeScenarioRegistry
                .validateParams(desc, params) {
                fail(e)
                return
            }
            let missing = desc.requiredScopes.filter {
                !coordinator.scopes.contains($0)
            }
            if let layer = missing.first {
                fail(BridgeToolError(
                    code: "scope_denied",
                    message: "scenario \(sid) "
                        + "requires \(layer) scope"))
                return
            }
            guard let library else {
                fail(.libraryUnavailable)
                return
            }
            if library.isReadOnly {
                fail(BridgeToolError(
                    code: "read_only_mode",
                    message: "library is open "
                        + "read-only; scenarios_run "
                        + "is unavailable"))
                return
            }
            if BridgeOpsCommandStore.effectiveNow()
                .isDisabled(OpsStep.bridge) {
                fail(BridgeToolError(
                    code: "ops_disabled",
                    message: "bridge disabled by ops "
                        + "directive in current cache"))
                return
            }
        }
        #endif
        let ctx: [String: Any] = [
            "appSessionId": coordinator.appSessionId,
            "bootSessionId": coordinator.bootSessionId,
            "bootMode": (library?.bootIsSafe ?? false)
                ? "safe" : "normal",
            "manifestHash": BridgeProto.manifestHash,
        ]
        // 数据写前置门：库在位、非只读打开态、桥未
        // 被 OPS 指令点名禁用（当前会话深查）。
        if Self.dataWriteTools.contains(name) {
            guard let library else {
                fail(.libraryUnavailable); return
            }
            if library.isReadOnly {
                fail(BridgeToolError(
                    code: "read_only_mode",
                    message: "library is open read-only; "
                        + "write tools are unavailable"))
                return
            }
            if BridgeOpsCommandStore.effectiveNow()
                .isDisabled(OpsStep.bridge) {
                fail(BridgeToolError(
                    code: "ops_disabled",
                    message: "bridge disabled by ops "
                        + "directive in current cache"))
                return
            }
        }
        // 两段提交（先于幂等回放：令牌一次性，丢失
        // 响应后以新令牌 + 同幂等键重试得首次结果）。
        // 场景场级形态（plan_bridge_m3.md §5.2）：
        // scenarios_run 仅当目标场景声明
        // containsHighRisk 时整场入两段——令牌绑
        // 工具名 + 全参数哈希（scenario 与 params
        // 均在哈希内，即绑景绑参）；M3a 四景均未
        // 标高危，机制先行在位，M3b 高危景入册即
        // 生效。
        #if MOMENT_BRIDGE_TESTS
        let scenarioHighRisk =
            scenarioDesc?.containsHighRisk ?? false
        #else
        let scenarioHighRisk = false
        #endif
        // 批量含删块同入两段（阶段三合流）：令
        // 牌绑工具名 + 全参数（含 ops）哈希。
        let batchDestructive = name == "notes_batch"
            && BridgeBatchTools
                .containsDestructive(args)
        if Self.twoStageTools.contains(name)
            || batchDestructive
            || (name == "scenarios_run"
                && scenarioHighRisk) {
            let hash = Self.paramsHash(args)
            if (args["dryRun"] as? Bool) == true {
                let token = UUID().uuidString
                actionTokens[token] = (
                    tool: name, hash: hash,
                    expiresAt: Date()
                        .addingTimeInterval(60))
                var p: [String: Any] = [
                    "dryRun": true,
                    "tool": name,
                    "actionToken": token,
                    "paramsHash": hash,
                    "expiresInSec": 60,
                ]
                p["ctx"] = ctx
                done(BridgeResult.ok(p), code: "dry_run")
                return
            }
            guard let token = args["actionToken"]
                    as? String,
                  let rec = actionTokens[token],
                  rec.tool == name, rec.hash == hash,
                  Date() < rec.expiresAt else {
                fail(BridgeToolError(
                    code: "confirmation_required",
                    message: "two-stage confirmation "
                        + "required: dryRun first to "
                        + "obtain an actionToken bound "
                        + "to these params"))
                return
            }
            actionTokens.removeValue(forKey: token)
        }
        // 幂等回放（数据写）：同 key 同参数回首次
        // 结果；同 key 异参数回 idempotency_conflict。
        var idemKey: String? = nil
        var idemHash = ""
        if Self.dataWriteTools.contains(name),
           let key = args["idempotencyKey"] as? String,
           !key.isEmpty {
            idemKey = key
            idemHash = Self.paramsHash(args)
            switch BridgeWriteSupport.shared.replay(
                tool: name, source: source,
                key: key, hash: idemHash) {
            case .hit(let prior):
                var p = prior
                p["ctx"] = ctx
                p["idempotentReplay"] = true
                done(BridgeResult.ok(p), code: "ok")
                return
            case .conflict:
                fail(BridgeToolError(
                    code: "idempotency_conflict",
                    message: "same idempotencyKey with "
                        + "different params"))
                return
            case .miss:
                break
            }
        }
        // 实况挂点（权限批 §5.3）：长操作集在两段提
        // 交第二段执行开始时起实况（dryRun 与幂等回
        // 放命中都在上方已返回、不会误起），done
        // 收口见上方。
        if Self.liveLongOpTools.contains(name)
            && !MomentLiveOps.shared.bridgeLiveActive {
            // 混合分档长面：BG 系统面保续跑、不起
            // 自有卡；同突发自有面已在位（短任务
            // 先行定面）则不另起 BG 防双卡，面不
            // 中途切换。取消只断续跑面（同步在飞
            // 调用不可强杀，见 Continued 文件头）。
            liveOpId = MomentContinuedProcessing
                .shared.begin(
                    kind: .bridgeOp,
                    title: Lang.t(
                        "liveops.bridge_op"),
                    subtitle: name, total: 100,
                    onCancel: {})
        }
        func ok(_ payload: [String: Any]) {
            var p = payload
            p["ctx"] = ctx
            if Self.dataWriteTools.contains(name) {
                BridgeWriteSupport.shared
                    .recordCompletion(
                        tool: name, source: source,
                        idemKey: idemKey,
                        idemHash: idemHash, payload: payload)
            }
            if let e2eSession,
               let sealed = BridgeE2E.seal(
                payload: p, session: e2eSession) {
                done(BridgeResult.ok(sealed),
                     code: "ok")
                return
            }
            done(BridgeResult.ok(p), code: "ok")
        }
        switch name {
        case "bridge_status":
            ok(BridgeReadTools.bridgeStatus(
                coordinator: coordinator))
        case "app_state":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            ok(BridgeReadTools.appState(library: library))
        case "diag_tail":
            if let p = BridgeReadTools.diagTail(args) {
                ok(p)
            } else {
                fail(.invalidParams("archive not found"))
            }
        case "live_style_check":
            ok(LiveStyleChannel.selfCheck())
        case "diag_search":
            switch BridgeReadTools.diagSearch(args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        #if MOMENT_BRIDGE_TESTS
        case "export_probe":
            // 导出保真探针（read 级）：合成夹具经
            // 真链生成三格式并逐项断言回传。
            BridgeExportProbe.run { payload in
                ok(payload)
            }
        case "export_fail_probe":
            // PDF 失败支桥路（diag-gap S1，read 级）：
            // 受控注入并断言 create/nav/draw 失败决策行。
            BridgeExportFailProbe.run { payload in
                ok(payload)
            }
        #endif
        case "notes_list":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            ok(BridgeReadTools.notesList(
                args, library: library))
        case "notes_search":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeReadTools.notesSearch(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "notes_get":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeReadTools.notesGet(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "ops_get_effective":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            ok(BridgeOpsTools.opsGetEffective(
                library: library))
        case "ops_refresh":
            BridgeOpsTools.opsRefresh { result in
                switch result {
                case .success(let p): ok(p)
                case .failure(let e): fail(e)
                }
            }
        case "rescue_status":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            ok(BridgeOpsTools.rescueStatus(
                library: library, coordinator: coordinator))
        case "ops_validate":
            switch BridgeOpsTools.opsValidate(args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "rescue_try_normal_start":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeOpsTools.rescueTryNormalStart(
                library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "rescue_arm_safe_mode":
            // 库在位已由 dataWriteTools 前置门守
            // （布防标记落 diag 域，不经库）。
            switch BridgeOpsTools.rescueArmSafeMode(
                args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "ops_command_preview":
            switch BridgeOpsCommandTools.preview(
                args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "ops_command_issue":
            // 库在位已由 dataWriteTools 前置门守
            // （命令文件落 diag 域，不经库）。
            switch BridgeOpsCommandTools.issue(
                args,
                pairingId: coordinator.pairingId
                    ?? "") {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "ops_command_revoke":
            switch BridgeOpsCommandTools.revoke(
                args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "ops_command_status":
            ok(BridgeOpsCommandTools.status(args))
        case "rescue_clear_caches":
            ok(BridgeOpsTools.rescueClearCaches())
        case "rescue_open_readonly":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeOpsTools.rescueOpenReadonly(
                library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "settings_get":
            ok(BridgeSettingsTools.settingsGet(
                coordinator: coordinator))
        case "settings_set_language":
            switch BridgeSettingsTools.setLanguage(args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "settings_set_toggle":
            switch BridgeSettingsTools.setToggle(args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "settings_clear_weather_key":
            switch BridgeSettingsTools
                .clearWeatherKey(args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "notes_soft_delete":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeWriteTools.softDelete(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "notes_restore_deleted":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeWriteTools.restoreDeleted(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "notes_delete_permanent":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeWriteTools.deletePermanent(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "editor_delete_block":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeWriteTools.deleteBlock(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "editor_move_block":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeWriteTools.moveBlock(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "editor_open":
            // 导航通道自持接线与只读判定，错误走
            // nav 错误域（nav_unavailable /
            // read_only_mode / memo_not_found /
            // memo_busy / nav_timeout，均已登记
            // 进错误表）。
            BridgeEditorTools.open(
                args, library: library) { result in
                switch result {
                case .success(let p): ok(p)
                case .failure(let e): fail(e)
                }
            }
        case "editor_get_state":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeEditorTools.getState(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "editor_focus_block":
            switch BridgeEditorTools.focusBlock(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "editor_save_now":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeEditorTools.saveNow(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        #if MOMENT_BRIDGE_TESTS
        case "uitest_list_surfaces":
            ok(BridgeUITestTools.listSurfaces(
                library: library))
        case "uitest_run":
            switch BridgeUITestTools.run(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "uitest_get_result":
            switch BridgeUITestTools.getResult(
                args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "uitest_measure":
            switch BridgeUITestTools.measure(
                args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "scenarios_list":
            ok(BridgeScenarioTools.list(
                library: library,
                coordinator: coordinator))
        case "scenarios_run":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeScenarioTools.run(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "scenarios_get_result":
            switch BridgeScenarioTools.getResult(
                args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "metrics_create_settle":
            switch BridgeMetricsTools.createSettle(
                args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "metrics_drag_trace":
            switch BridgeMetricsTools.dragTrace(
                args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "metrics_open_settle":
            switch BridgeMetricsTools.openSettle(
                args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "metrics_input_latency":
            switch BridgeMetricsTools.inputLatency(
                args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        #endif
        case "backup_restore_snapshot":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeBackupTools.restoreSnapshot(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "notes_create":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeBodyTools.createNote(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "editor_insert_block":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeBodyTools.insertBlock(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "editor_update_block":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeBodyTools.updateBlock(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "editor_set_block_type":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeBodyTools.setBlockType(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "notes_batch":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeBatchTools.runBatch(
                args, library: library,
                declaredTools: declaredTools) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "export_note":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            // ids 在场走多篇合并面（md/html，
            // 同上限/分块），缺席单篇原路不变。
            if args["ids"] != nil {
                BridgeReadTools.exportNotesMulti(
                    args, library: library
                ) { result in
                    switch result {
                    case .success(let p): ok(p)
                    case .failure(let e): fail(e)
                    }
                }
            } else {
                BridgeReadTools.exportNote(
                    args, library: library
                ) { result in
                    switch result {
                    case .success(let p): ok(p)
                    case .failure(let e): fail(e)
                    }
                }
            }
        case "events_subscribe":
            switch BridgeEventHub.shared.subscribe(
                args: args, owner: source) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "events_unsubscribe":
            switch BridgeEventHub.shared
                .unsubscribe(args: args,
                             owner: source) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "diag_stream_snapshot":
            switch BridgeEventHub.shared
                .diagSnapshot(args: args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "plugins_list":
            ok(BridgePluginTools.pluginsList())
        case "plugin_config_get":
            switch BridgePluginTools
                .pluginConfigGet(args) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "plugins_run":
            // ops 门在分发器能力门（opsScope
            // Tools 集）；宿主专属声明门另拒插
            // 件套娃。异步登记回读见
            // BridgePluginTools.pluginsRun。
            BridgePluginTools.pluginsRun(
                args, coordinator: coordinator,
                source: source) { result in
                switch result {
                case .success(let p): ok(p)
                case .failure(let e): fail(e)
                }
            }
        case "plugins_manage":
            // ops 门 + 两段令牌门在分发器前段
            // （opsScopeTools/twoStageTools
            // 集）；宿主专属声明门另拒插件自管。
            BridgePluginTools.pluginsManage(
                args, coordinator: coordinator,
                source: source) { result in
                switch result {
                case .success(let p): ok(p)
                case .failure(let e): fail(e)
                }
            }
        case "notes_update_meta":
            guard let library else {
                fail(.libraryUnavailable); return
            }
            switch BridgeWriteTools.updateMeta(
                args, library: library) {
            case .success(let p): ok(p)
            case .failure(let e): fail(e)
            }
        case "backup_snapshots_list":
            ok(BridgeBackupTools.snapshotsList())
        case "ui_drive_tap", "ui_drive_scroll",
             "ui_drive_input", "ui_drive_compose":
            // ui 层门在分发器能力门
            // （uiDriveScopeTools 集）；横幅
            // 会话+安全面在 BridgeUIDriveTools。
            BridgeUIDriveTools.handle(
                name: name, args: args) { result in
                switch result {
                case .success(let p): ok(p)
                case .failure(let e): fail(e)
                }
            }
        default:
            fail(BridgeToolError(
                code: "unknown_tool",
                message: "unhandled tool: \(name)"))
        }
    }
}
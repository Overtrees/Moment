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
        MomentLiveOps.shared.bridgeWorkBegan(
            label: name,
            title: Lang.t("liveops.bridge_session"),
            detail: coordinator.bridgeLiveDetail)
        func done(_ result: [String: Any], code: String) {
            if let queueId {
                Self.markQueueExecuted(queueId)
            }
            let ms = Int(Date().timeIntervalSince(t0) * 1000)
            coordinator.recordCall(tool: name, code: code,
                                   ms: ms, source: source)
            MomentLiveOps.shared.bridgeWorkEnded()
            if let liveOpId {
                MomentContinuedProcessing.shared.finish(
                    id: liveOpId,
                    success: code == "ok", step: name)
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
        if Self.liveLongOpTools.contains(name) {
            // 持续处理+实况：前台发起登记续跑，
            // 取消只断续跑面（同步在飞调用不可
            // 强杀，诚实边界见 Continued 文件头）。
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
            BridgeReadTools.exportNote(
                args, library: library) { result in
                switch result {
                case .success(let p): ok(p)
                case .failure(let e): fail(e)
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
        default:
            fail(BridgeToolError(
                code: "unknown_tool",
                message: "unhandled tool: \(name)"))
        }
    }
}
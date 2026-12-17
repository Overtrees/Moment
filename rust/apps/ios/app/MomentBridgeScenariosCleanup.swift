// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── MCP 桥场景库 · 附件卫生与夹具清理 ──
// 自 MomentBridgeScenarios.swift 按作用拆分迁入（只移不改）；
// 执行引擎见 MomentBridgeScenariosEngine.swift。

import Foundation
import UIKit

// ── 场景附件卫生（fix_scenario_fixture_
// hygiene）──
// 普查与回收对账的共享口径。引用普查与
// core attachment_refs_in_memo_json 逐项同
// 语义（备忘 raw JSON 递归：fileId 键的字
// 符串值 + items 数组的字符串元素）；在册
// 集 = 名册 ∪ 类型表（端侧注册表是磁盘清
// 单的会话镜像，OG150-7 后同摘同登）。
// 缺口实证（2026-11-30 桥验）：定删漏斗的
// 孤儿回收是全库扫描式（storage reclaim_
// orphans_tx——删行后全库无引用即收），场
// 景每次定删都连带清掉库内既存孤儿（本次
// 为用户换掉的两张背景图副本约 14MB），而
// 回收的实际作用域从不入场景断言、静默发
// 生。对账三分（以 run 起点普查为基线）：
// 起点已被引用的附件被回收 = 越界（硬红/
// 记 error——「碰到仍被引用的面」的落点）；
// 起点存量孤儿被回收 = 连带（点名申报、
// 不许静默）；run 内新铸附件被回收 = 夹
// 具自有（正常）。对账读当日内存 Diag 环
// （2000 行上限）：环溢出只会少计连带，步
// 窗口内的硬锁不依赖全 run 对账。
enum ScenarioAttachmentHygiene {

    /// 任意 JSON 值递归引用普查（core 同
    /// 语义：fileId 键 + items 字符串元素）。
    static func collectRefs(
        _ v: Any, into out: inout Set<String>
    ) {
        if let dict = v as? [String: Any] {
            for (k, val) in dict {
                if k == "fileId",
                   let s = val as? String,
                   !s.isEmpty {
                    out.insert(s)
                } else if k == "items",
                          let arr = val as? [Any] {
                    for el in arr {
                        if let s = el as? String,
                           !s.isEmpty {
                            out.insert(s)
                        }
                    }
                }
                collectRefs(val, into: &out)
            }
        } else if let arr = v as? [Any] {
            for el in arr {
                collectRefs(el, into: &out)
            }
        }
    }

    static func refs(of item: MemoItem)
        -> Set<String> {
        var out = Set<String>()
        collectRefs(item.raw, into: &out)
        return out
    }

    /// 全库普查：在册附件集与被引用集（全
    /// 集口径——列表 + 待删集，与回收扫描
    /// 的存续域同面：待删篇行在位仍算引用
    /// 方，回收在删行后重算）。
    static func census(library: Library)
        -> (all: Set<String>,
            referenced: Set<String>) {
        let all = Set(library.attachmentNames.keys)
            .union(library.attachmentTypes.keys)
        var referenced = Set<String>()
        for m in BridgeReadTools
            .allMemos(library) {
            referenced.formUnion(refs(of: m))
        }
        return (all, referenced)
    }

    /// Diag 回收行（ATTACH reclaim memo=…
    /// ids=a,b,c）的实回收 id 集（解析走
    /// Library.parseReclaim 同口径）。
    static func reclaimedIds(
        in entries: [DiagEntry]) -> Set<String> {
        var out = Set<String>()
        for e in entries
        where e.text.hasPrefix(
            "ATTACH reclaim memo=") {
            out.formUnion(
                Library.parseReclaim(e.text).ids)
        }
        return out
    }
}

// ── 夹具收尾清理（M3b，方案 §4.3）──
// 与驱动清理同链：夹具正在编辑器在席时先经
// 导航通道关编辑器，再逐篇走库级清理（待删
// 集内 → 直接真删；在册 → 软删后立即真删），
// 最后注销登记集。引擎 finish 对带夹具的 run
// 无论成败都先走本链再对账（卫生口径的落点）。
// 逐篇验净（快照线缺陷一补）：清理后回读全集
// 确认消失才注销登记；残留点名记入 ctx 并由
// finish 升级终态 hygiene_failed。

enum BridgeScenarioFixtureCleanup {

    static func run(
        ctx: BridgeScenarioContext,
        completion: @escaping () -> Void) {
        let seated = EditorSeatRegistry.shared
            .currentMemoId
        if let seated,
           ctx.fixtureIds.contains(seated) {
            BridgeNavigationChannel.shared
                .requestClose { _ in
                    sweep(ctx: ctx)
                    completion()
                }
        } else {
            sweep(ctx: ctx)
            completion()
        }
    }

    static func sweep(ctx: BridgeScenarioContext) {
        for id in ctx.fixtureIds {
            if ctx.library
                .pendingDeletions[id] != nil {
                ctx.library
                    .commitPendingDeletion(id: id)
            } else if let item = ctx.library.memos
                .first(where: { $0.id == id }) {
                ctx.library.removeSilently(item)
                ctx.library
                    .commitPendingDeletion(id: id)
            }
            // 验净（快照线缺陷一，与驱动清理
            // cleanupFixture 同口径）：删除动作做
            // 过 ≠ 夹具已消失——逐篇以全集回读验
            // 净，确认消失才注销登记 + 记清理行；
            // 仍在者记残留（ctx.cleanupResidue，
            // 终态升级 hygiene_failed 的判据）且
            // 不注销登记，残留对夹具卫生网保持
            // 可见。旧形态无条件注销 + 恒记成功
            // 行，残留自此不可见、静默留库。
            let gone = !BridgeReadTools
                .allMemos(ctx.library)
                .contains { $0.id == id }
            if gone {
                UITestFixture.unregister(id)
                DiagLog.shared.log(.info,
                    "SCENARIO fixture cleanup "
                    + "id=\(id)")
            } else {
                ctx.cleanupResidue.append(id)
                DiagLog.shared.log(.error,
                    "SCENARIO fixture cleanup "
                    + "RESIDUE id=\(id)")
            }
        }
        // 卫生对账（fix_scenario_fixture_
        // hygiene）：以 run 起点普查（引擎
        // begin 落 scratch）为基线，把本
        // run 全部回收行三分入账——连带
        // （存量孤儿）点名记行、越界（起
        // 点已被引用）记 error + 入
        // detail，不许静默。续跑段 scratch
        // 无普查时集合为空、自然降级为只
        // 记 run 内新铸（无假红）。
        let runEntries = DiagLog.shared.today
            .filter {
                $0.ts >= ctx.startedAt
                    .timeIntervalSince1970
            }
        let reclaimed = ScenarioAttachmentHygiene
            .reclaimedIds(in: runEntries)
        let referenced0 = Set(
            ctx.scratch["hygieneReferenced"]
                as? [String] ?? [])
        let preOrphans = Set(
            ctx.scratch["hygienePreOrphans"]
                as? [String] ?? [])
        let collateral = reclaimed
            .intersection(preOrphans)
        let outOfBound = reclaimed
            .intersection(referenced0)
        if !collateral.isEmpty {
            DiagLog.shared.log(.info,
                "SCENARIO cleanup collateral "
                + "reclaim n=\(collateral.count) "
                + "ids=" + collateral.sorted()
                    .joined(separator: ","))
            ctx.detail["cleanupCollateral"] =
                collateral.sorted()
        }
        if !outOfBound.isEmpty {
            DiagLog.shared.log(.error,
                "SCENARIO cleanup OUT-OF-BOUND "
                + "reclaim ids=" + outOfBound
                    .sorted()
                    .joined(separator: ","))
            ctx.detail["hygieneOutOfBound"] =
                outOfBound.sorted()
        }
    }
}

// ── 场景实装（M3a 四景 + M3b 写景，方案
// §2.1/§2.2）──

enum BridgeScenarios {

    static func mainSteps(
        for id: String) -> [BridgeScenarioStep] {
        switch id {
        case "drag_trace_review":
            return dragTraceReviewSteps()
        case "weather_settings_flow":
            return weatherSettingsFlowSteps()
        case "weather_lang_roundtrip":
            return weatherLangRoundtripSteps()
        case "ops_convergence":
            return opsConvergenceMainSteps()
        case "language_roundtrip":
            return languageRoundtripSteps()
        case "delete_restore_roundtrip":
            return deleteRestoreSteps()
        case "multiselect_export":
            return multiselectExportSteps()
        case "multiselect_delete":
            return multiselectDeleteSteps()
        case "delete_burst_roundtrip":
            return deleteBurstSteps()
        case "attachment_gc_roundtrip":
            return attachmentGcSteps()
        case "recycle_bin_roundtrip":
            return recycleBinSteps()
        case "drag_semantic_reorder":
            return dragSemanticReorderSteps()
        case "editor_selection_crossline":
            return editorSelectionCrosslineSteps()
        case "create_transition":
            return createTransitionSteps()
        case "bg_apply_instant":
            return bgApplyInstantSteps()
        case "persist_snapshot_isolation":
            return persistSnapshotIsolationSteps()
        case "snapshot_restore_drill":
            return snapshotRestoreDrillSteps()
        case "snapshot_pending_window_restore":
            return snapshotPendingWindowRestoreSteps()
        case "snapshot_deleted_rows_restore":
            return snapshotDeletedRowsRestoreSteps()
        case "safe_mode_drill":
            return safeModeDrillMainSteps()
        case "ops_command_drill":
            return opsCommandDrillMainSteps()
        case "cache_clear_drill":
            return cacheClearDrillSteps()
        case "home_scroll_perf":
            return homeScrollPerfSteps()
        default:
            return []
        }
    }

    static func resumeSteps(
        for id: String) -> [BridgeScenarioStep] {
        switch id {
        case "ops_convergence":
            return opsConvergenceResumeSteps()
        case "safe_mode_drill":
            return safeModeDrillResumeSteps()
        case "ops_command_drill":
            return opsCommandDrillResumeSteps()
        default:
            return []
        }
    }

    /// settingsGet 的天气段（双 key 的 state/
    /// source，永不含 key 值——沿 settings_get
    /// 既定口径）。
    static func weatherDict(
    ) -> [String: Any] {
        BridgeSettingsTools.settingsGet(
            coordinator: BridgeCoordinator.shared
        )["weather"] as? [String: Any] ?? [:]
    }

    static func setHash(
        _ set: [String: Any]) -> String {
        BridgeCanonical.sha256Hex(set) ?? ""
    }

    // ── M3b 写景共用件 ──

    /// 写前快照步（写景共用，方案 §4.3）：经写
    /// 底座会话级快照入口取一份，reason 记场景
    /// id；失败即停场。各写工具内部同路亦经同
    /// 一入口（同会话同前缀复用一份）。
    static func snapshotStep(
        _ scenarioId: String) -> BridgeScenarioStep {
        BridgeScenarioStep(
            kind: "invokeService",
            label: "snapshot before write"
        ) { ctx, done in
            var out = BridgeScenarioStepOutcome()
            switch BridgeWriteSupport.shared
                .ensureSnapshot(
                    library: ctx.library,
                    args: ["idempotencyKey":
                        "scenario:\(ctx.runId)"],
                    reason: "scenario:\(scenarioId)",
                    force: false) {
            case .success(let snap):
                ctx.snapshotId = snap
            case .failure(let e):
                out.ok = false
                out.note = "snapshot failed: "
                    + e.code
            }
            done(out)
        }
    }

    /// 夹具建篇（与驱动 setup 同路，方案 §4.3
    /// 共用登记集）：create() 建篇（内置空模
    /// 板）→ 标题打自检标记 → 可选模板块集替
    /// 换 → persist → 登记集登记。模板正文为
    /// App 内置（UITestFixtureTemplate），永不
    /// 经中继（方案 §5.3）。
    @discardableResult
    static func createFixture(
        _ ctx: BridgeScenarioContext,
        kind: UITestFixtureKind?,
        suffix: String) -> String? {
        let item = ctx.library.create()
        guard ctx.library.memos.contains(
            where: { $0.id == item.id }) else {
            return nil
        }
        var titled = item
        titled.title = UITestFixture.titleMark
            + String(ctx.runId.prefix(4)) + suffix
        if let kind,
           let built = UITestFixtureTemplate
            .build(kind) {
            titled.blocks = built.blocks
        }
        ctx.library.persist(titled)
        UITestFixture.register(item.id)
        ctx.fixtureIds.append(item.id)
        DiagLog.shared.log(.info,
            "SCENARIO fixture create id=\(item.id)")
        return item.id
    }

    /// 夹具当前条目（全集口径：列表 + 待删集，
    /// 与桥读面同一全集函数）。
    static func fixtureItem(
        _ ctx: BridgeScenarioContext,
        _ memoId: String) -> MemoItem? {
        BridgeReadTools.allMemos(ctx.library)
            .first { $0.id == memoId }
    }

    static func fixtureDocHash(
        _ ctx: BridgeScenarioContext,
        _ memoId: String) -> String {
        fixtureItem(ctx, memoId).flatMap {
            BridgeDocHash.of($0)
        } ?? ""
    }

    /// 场景驱动 UI 面的单点（impl_list_multi-
    /// select 首用）：经 UITestRegistry 取在册条
    /// 目调用具名动作——与桥 uitest 工具同一注册
    /// 面，场景不直调视图本体；条目不在册（目标
    /// 行未呈现）回 false，步据此如实失败。
    static func surfaceInvoke(
        _ id: String, instance: String,
        action: String) -> Bool {
        guard let entry = UITestRegistry.shared
                .entry(id: id, instance: instance),
              let fn = entry.actions[action]
        else { return false }
        fn(nil)
        return true
    }

    /// UI 面状态回读（同注册面）：键缺失/条目不
    /// 在册回空串，断言据此判负。
    static func surfaceState(
        _ id: String, instance: String,
        key: String) -> String {
        UITestRegistry.shared
            .entry(id: id, instance: instance)?
            .state[key]?() ?? ""
    }

    /// 行面动作（折叠感知，fix_scenario_row_
    /// lookup）：目标行在册直达；不在册且被子
    /// 列折叠隐藏时，先经 home.sublist 展开动
    /// 作走 app 展开单点（与手指点按同一机制、
    /// Diag 同行），再轮询注册表待行入册后调
    /// 动作。既不在册又不属任何折叠子列（搜
    /// 索过滤在位等）如实失败 + 记 error 行，
    /// 不硬编码跳过、不假成功。调用方须在主
    /// 队列（各写步既有纪律）；轮询走 ctx.poll
    /// 同口径（100ms 一轮、3s 上限）。
    static func surfaceInvokeRow(
        _ ctx: BridgeScenarioContext,
        memoId: String, action: String,
        done: @escaping (Bool) -> Void) {
        if surfaceInvoke("home.row",
                         instance: memoId,
                         action: action) {
            done(true)
            return
        }
        let folded = UITestRegistry.shared.all()
            .first { e in
                guard e.id == "home.sublist",
                      let hidden = e
                        .state["hiddenIds"]?()
                else { return false }
                return hidden
                    .split(separator: ",")
                    .map(String.init)
                    .contains(memoId)
            }
        guard let folded,
              surfaceInvoke("home.sublist",
                            instance: folded.instance,
                            action: "expand") else {
            DiagLog.shared.log(.error,
                "SCENARIO rowlookup missing "
                + "memo=\(memoId) src=bridge-scenario")
            done(false)
            return
        }
        DiagLog.shared.log(.info,
            "SCENARIO rowlookup expand "
            + "memo=\(memoId) "
            + "key=\(folded.instance)")
        ctx.poll(timeoutMs: 3_000) {
            UITestRegistry.shared.entry(
                id: "home.row",
                instance: memoId) != nil
        } done: { presented in
            guard presented else {
                DiagLog.shared.log(.error,
                    "SCENARIO rowlookup timeout "
                    + "memo=\(memoId) src=bridge-scenario")
                done(false)
                return
            }
            done(surfaceInvoke("home.row",
                               instance: memoId,
                               action: action))
        }
    }

    /// 行面动作序（surfaceInvokeRow 的多行
    /// 串行形）：逐行保呈现后调用，结果逐行
    /// 回报（序与入参同）。
    static func surfaceInvokeRows(
        _ ctx: BridgeScenarioContext,
        memoIds: [String], action: String,
        done: @escaping ([Bool]) -> Void) {
        var results: [Bool] = []
        func next() {
            guard results.count < memoIds.count
            else {
                done(results)
                return
            }
            surfaceInvokeRow(
                ctx,
                memoId: memoIds[results.count],
                action: action) { ok in
                results.append(ok)
                next()
            }
        }
        next()
    }

    /// 块序证据（只 id/type 序列，方案 §5.3）：
    /// 经库镜像回读——与桥块序回读同一资料源。
    static func fixtureBlockOrder(
        _ ctx: BridgeScenarioContext,
        _ memoId: String) -> [[String: Any]] {
        fixtureItem(ctx, memoId)?.blocks.map {
            ["id": $0.id, "type": $0.type]
                as [String: Any]
        } ?? []
    }

    static func orderIds(
        _ order: [[String: Any]]) -> [String] {
        order.map { $0["id"] as? String ?? "" }
    }

    /// 软删步（删除恢复景主链共用）：expected
    /// DocHash 以调用前回读为准（docHash 守卫
    /// 同路），成功后断言待删登记 + 列表摘除。
    static func softDeleteStep(
        label: String, keySuffix: String,
        detailKey: String) -> BridgeScenarioStep {
        BridgeScenarioStep(
            kind: "callInternal", label: label
        ) { ctx, done in
            let id = ctx.scratch["fixtureId"]
                as? String ?? ""
            var out = BridgeScenarioStepOutcome()
            switch BridgeWriteTools.softDelete(
                ["memoId": id,
                 "idempotencyKey":
                    "scenario:\(ctx.runId)"
                    + ":\(keySuffix)",
                 "expectedDocHash":
                    fixtureDocHash(ctx, id)],
                library: ctx.library) {
            case .success(let p):
                ctx.detail[detailKey] = [
                    "deletedAtMs":
                        p["deletedAtMs"] ?? NSNull(),
                    "postDocHash":
                        p["postDocHash"] ?? "",
                ]
                let pending = ctx.library
                    .pendingDeletions[id] != nil
                let absent = !ctx.library.memos
                    .contains { $0.id == id }
                out.assertions = [
                    UITestAssertion(
                        name: "pending_registered",
                        pass: pending,
                        expected: "in pending set",
                        actual: pending
                            ? "pending" : "missing"),
                    UITestAssertion(
                        name: "absent_from_list",
                        pass: absent,
                        expected: "not in memos",
                        actual: absent
                            ? "absent" : "present"),
                ]
                out.ok = pending && absent
            case .failure(let e):
                out.ok = false
                out.note = "softDelete failed: "
                    + e.code
            }
            done(out)
        }
    }

    /// 关编辑器步（导航通道同路）：无在席即现状
    /// 成功；通道失败如实回码，不假成功。
    static func closeEditorStep(
        label: String) -> BridgeScenarioStep {
        BridgeScenarioStep(
            kind: "invokeService", label: label
        ) { ctx, done in
            BridgeNavigationChannel.shared
                .requestClose { result in
                var out = BridgeScenarioStepOutcome()
                switch result {
                case .success:
                    let seated = EditorSeatRegistry
                        .shared.currentMemoId
                    out.assertions = [
                        UITestAssertion(
                            name: "editor_unseated",
                            pass: seated == nil,
                            expected: "none",
                            actual: seated ?? "none"),
                    ]
                    out.ok = seated == nil
                case .failure(let e):
                    out.ok = false
                    out.note = "requestClose "
                        + "failed: \(e.code)"
                }
                done(out)
            }
        }
    }

    static let settleMsGuard = 2_000
    static let settlePassGuard = 5
    static let settleBodyPassGuard = 10
}
#endif

// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── MCP 桥场景库 · run 日志与执行引擎 ──
// 自 MomentBridgeScenarios.swift 按作用拆分迁入（只移不改）；
// 描述符与注册表见 MomentBridgeScenarios.swift。

import Foundation
import UIKit

// 落点 Application Support/bridge-scenarios/
// runs.json（与快照同域、独立目录；不进用户备
// 份 ZIP、不进 Diag 域）。每 run 一条，保留最
// 近 10 个；scenarios_get_result 只读 journal
// 组装证据包（进程重启后仍可回读——跨重启景
// 的必需口径，方案 §4.2）。

struct BridgeScenarioRun: Codable {
    var runId: String
    var scenarioId: String
    var paramsHash: String
    /// running / awaiting_manual_reopen / done /
    /// failed / expired。
    var status: String
    /// 终态码（ok / step_failed / run_timeout /
    /// hygiene_failed / language_left_changed /
    /// resume_condition_mismatch / expired /
    /// scenario_missing；运行中为 running，挂起
    /// 中为 awaiting_manual_reopen）。
    var code: String
    var stepCursor: Int = 0
    var fixtureIds: [String] = []
    var preLibraryHash: String = ""
    var postLibraryHash: String = ""
    var originBootSessionId: String = ""
    var createdAtMs: Int64 = 0
    var updatedAtMs: Int64 = 0
    /// 步记录与证据以 JSON 串落盘（[String: Any]
    /// 不直接 Codable；组装口径与 UITestJob
    /// payload 同形）。
    var stepsJSON: String = "[]"
    var evidenceJSON: String = "{}"
}

enum BridgeScenarioJournal {
    static var dirPath: String {
        let base = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask)[0]
        let d = base.appendingPathComponent(
            "bridge-scenarios").path
        try? FileManager.default.createDirectory(
            atPath: d, withIntermediateDirectories: true)
        return d
    }

    static var filePath: String {
        dirPath + "/runs.json"
    }

    static func load() -> [BridgeScenarioRun] {
        guard let data = try? Data(contentsOf:
                URL(fileURLWithPath: filePath)),
              let runs = try? JSONDecoder().decode(
                [BridgeScenarioRun].self, from: data)
        else { return [] }
        return runs
    }

    @discardableResult
    static func save(
        _ runs: [BridgeScenarioRun]) -> Bool {
        let sorted = runs.sorted {
            $0.createdAtMs < $1.createdAtMs
        }
        let kept = Array(sorted.suffix(10))
        if kept.count < sorted.count {
            DiagLog.shared.log(.info,
                "SCENARIO journal prune dropped="
                + "\(sorted.count - kept.count) src=bridge-scenario")
        }
        guard let data = try? JSONEncoder()
            .encode(kept) else { return false }
        do {
            try data.write(
                to: URL(fileURLWithPath: filePath),
                options: .atomic)
            return true
        } catch { return false }
    }

    @discardableResult
    static func upsert(
        _ run: BridgeScenarioRun) -> Bool {
        var all = load()
        if let i = all.firstIndex(
            where: { $0.runId == run.runId }) {
            all[i] = run
        } else {
            all.append(run)
        }
        return save(all)
    }

    static func run(
        _ runId: String) -> BridgeScenarioRun? {
        load().first { $0.runId == runId }
    }
}

// ── 步模型与运行上下文 ──
// 步类型封闭集（方案 §4.1）：callInternal（调
// 已有工具的内部实现函数——分发器 case 背后同
// 一函数，不经中继往返、不重复过门，门在 run
// 受理时按描述符一次验足）、invokeService（调
// 内部服务）、waitDiag、assert、suspend、
// measureInternal（Diag 内部解析）。不接受桥
// 上传任意步序列/代码/方法名。

struct BridgeScenarioStepOutcome {
    var ok = true
    var assertions: [UITestAssertion] = []
    var note: String?
    /// true → 本步后挂起（跨重启景的 suspend 步）。
    var suspend = false
}

struct BridgeScenarioStep {
    let kind: String
    let label: String
    let body: (BridgeScenarioContext,
               @escaping (BridgeScenarioStepOutcome)
                -> Void) -> Void
}

final class BridgeScenarioContext {
    let runId: String
    let descriptor: BridgeScenarioDescriptor
    let params: [String: Any]
    let library: Library
    let startedAt = Date()
    /// 单会话段总时长硬顶 120 秒（方案 §4.2）；
    /// 跨重启景的挂起段不计时（7 天过期兜底）。
    let deadline: Date
    var stepStart = Date()
    /// 步间传递面（before 态/中间回读）。须跨重
    /// 启保留的内容由场景步显式写进 evidence 的
    /// phaseA 段（journal 落盘），scratch 只活
    /// 本段进程内。
    var scratch: [String: Any] = [:]
    var measurements: [String: Any] = [:]
    var detail: [String: Any] = [:]
    var conclusion: [String: Any] = [:]
    var stepRecords: [[String: Any]] = []
    /// 写步前已取的快照 id（收尾记账判据）。
    var snapshotId: String?
    /// 场景自定义终态码（优先于 step_failed，如
    /// language_left_changed）。
    var forcedCode: String?
    /// 本 run 建的夹具 id 集（M3b 写景）：收尾
    /// 清理链与 journal fixture.ids 的单一来源。
    var fixtureIds: [String] = []
    /// 收尾清理验净后仍残留的夹具 id（快照线缺
    /// 陷一）：清理链逐篇验净、残留在此点名，终
    /// 态据此升级 hygiene_failed——不许静默残留
    /// （旧形态清理只按镜像查找、无验净、恒注销
    /// 登记，残留对后续卫生网不可见）。
    var cleanupResidue: [String] = []

    init(runId: String,
         descriptor: BridgeScenarioDescriptor,
         params: [String: Any], library: Library) {
        self.runId = runId
        self.descriptor = descriptor
        self.params = params
        self.library = library
        self.deadline = Date()
            .addingTimeInterval(120)
    }

    var shortId: String { String(runId.prefix(8)) }

    /// 本步窗口内的 Diag 行（ts ≥ 步起始）。
    func windowEntries() -> [DiagEntry] {
        let from = stepStart.timeIntervalSince1970
        return DiagLog.shared.today.filter {
            $0.ts >= from
        }
    }

    /// 轮询原语（与驱动同口径：100ms 一轮、总
    /// 截止在此收口）。
    func poll(timeoutMs: Int,
              _ cond: @escaping () -> Bool,
              done: @escaping (Bool) -> Void) {
        let limit = Date().addingTimeInterval(
            Double(timeoutMs) / 1000)
        func tick() {
            if Date() > deadline {
                done(false)
                return
            }
            if cond() { done(true); return }
            if Date() >= limit { done(false); return }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.1) { tick() }
        }
        tick()
    }

    /// 写步目标守卫（方案 §4.3）：场景的一切写
    /// 步先验目标 id ∈ 夹具登记集，不在集内以
    /// fixture_guard 中止——结构上够不到用户既
    /// 有笔记的写面。M3a 四景无夹具写步，本守
    /// 卫为 M3b 写景的引擎内单点，先行在位。
    func fixtureGuard(_ memoId: String) -> Bool {
        UITestFixture.isFixture(memoId)
    }
}

// ── 引擎 ──

final class BridgeScenarioEngine {
    static let shared = BridgeScenarioEngine()

    private var activeCtx: BridgeScenarioContext?
    private var activeRun: BridgeScenarioRun?

    var activeRunId: String? { activeCtx?.runId }
    /// 引擎或驱动任一在跑（scenarios_list 回读）。
    var anyRunBusy: Bool {
        activeCtx != nil || UITestDriver.shared.isBusy
    }

    static var runConflictError: BridgeToolError {
        BridgeToolError(
            code: "run_conflict",
            message: "another uitest/scenario run "
                + "is in progress")
    }

    private func makeRunId() -> String {
        UUID().uuidString.prefix(8).lowercased()
            + "-" + String(UUID().uuidString
                .prefix(4)).lowercased()
    }

    // ── 受理（分发器已过声明制 scope 门、参数
    // 面校验与数据写前置门）──

    func begin(
        descriptor: BridgeScenarioDescriptor,
        args: [String: Any], library: Library
    ) -> Result<String, BridgeToolError> {
        guard activeCtx == nil else {
            return .failure(Self.runConflictError)
        }
        let runId = makeRunId()
        guard UITestDriver.shared
            .tryClaimExternalRun(runId) else {
            return .failure(Self.runConflictError)
        }
        let params = args["params"]
            as? [String: Any] ?? [:]
        var run = BridgeScenarioRun(
            runId: runId,
            scenarioId: descriptor.id,
            paramsHash: BridgeDispatcher
                .paramsHash(args),
            status: "running", code: "running")
        run.preLibraryHash = library.libraryHash()
        run.originBootSessionId =
            BridgeCoordinator.shared.bootSessionId
        run.createdAtMs = Library.epochMs()
        run.updatedAtMs = run.createdAtMs
        guard BridgeScenarioJournal.upsert(run) else {
            UITestDriver.shared
                .releaseExternalRun(runId)
            return .failure(BridgeToolError(
                code: "journal_write_failed",
                message: "scenario journal is not "
                    + "writable; run not started",
                retryable: true))
        }
        let ctx = BridgeScenarioContext(
            runId: runId, descriptor: descriptor,
            params: params, library: library)
        activeCtx = ctx
        activeRun = run
        DiagLog.shared.log(.info,
            "SCENARIO run begin run=\(ctx.shortId) "
            + "scenario=\(descriptor.id)")
        // 场景卫生普查（fix_scenario_fixture_
        // hygiene）：run 起点全库附件普查落
        // scratch——收尾对账与 GC 景步内硬
        // 锁的基线（在册集/引用集/存量孤儿
        // 集）。每个 run 起点恰一份，续跑段
        // 不复铸（其 ctx 另建、对账自然降
        // 级，见收尾对账注）。
        let hygieneCensus =
            ScenarioAttachmentHygiene.census(
                library: library)
        ctx.scratch["hygieneAll"] =
            Array(hygieneCensus.all)
        ctx.scratch["hygieneReferenced"] =
            Array(hygieneCensus.referenced)
        ctx.scratch["hygienePreOrphans"] =
            Array(hygieneCensus.all.subtracting(
                hygieneCensus.referenced))
        DiagLog.shared.log(.info,
            "SCENARIO hygiene census "
            + "run=\(ctx.shortId) "
            + "attachments="
            + "\(hygieneCensus.all.count) "
            + "referenced="
            + "\(hygieneCensus.referenced.count) "
            + "preOrphans="
            + "\(hygieneCensus.all.subtracting(hygieneCensus.referenced).count)")
        // 桥实况调度钩子（fix_live_activity_
        // scheduling）：场景 run 是异步工作区间
        // ——受理成功点记 began、releaseClaim 收
        // 敛点记 ended（续跑入口同例），活动覆
        // 盖 run 全程而非 scenarios_run 调用本
        // 身的一瞬。
        MomentLiveOps.shared.bridgeWorkBegan(
            label: "scenario:\(descriptor.id)",
            title: Lang.t("liveops.bridge_session"),
            detail: BridgeCoordinator.shared
                .bridgeLiveDetail)
        execute(run: run, ctx: ctx,
                steps: BridgeScenarios.mainSteps(
                    for: descriptor.id),
                index: 0)
        return .success(runId)
    }

    // ── 步进 ──

    private func execute(
        run: BridgeScenarioRun,
        ctx: BridgeScenarioContext,
        steps: [BridgeScenarioStep], index: Int) {
        guard index < steps.count else {
            finish(run: run, ctx: ctx, code: "ok")
            return
        }
        if Date() > ctx.deadline {
            finish(run: run, ctx: ctx,
                   code: "run_timeout")
            return
        }
        let step = steps[index]
        ctx.stepStart = Date()
        let t0 = Date()
        step.body(ctx) { [weak self] outcome in
            guard let self else { return }
            let ms = Int(Date()
                .timeIntervalSince(t0) * 1000)
            var record: [String: Any] = [
                "n": ctx.stepRecords.count + 1,
                "kind": step.kind,
                "label": step.label,
                "waitMs": ms,
                "ok": outcome.ok,
                "assertions": outcome.assertions
                    .map { $0.dict },
                "diag": ctx.windowEntries()
                    .filter { e in
                        e.text.hasPrefix("SCENARIO ")
                            || e.text.hasPrefix(
                                "BRIDGE ")
                            || e.text.hasPrefix(
                                "WEATHER ")
                            || e.text.hasPrefix(
                                "OPS ")
                            || e.text.hasPrefix(
                                "DRAG ")
                            || e.text.hasPrefix(
                                "LANG ")
                    }
                    .map { $0.line },
            ]
            if let note = outcome.note {
                record["note"] = note
            }
            ctx.stepRecords.append(record)
            for a in outcome.assertions where !a.pass {
                DiagLog.shared.log(.warn,
                    "SCENARIO assert fail run="
                    + "\(ctx.shortId) "
                    + "name=\(a.name)")
            }
            DiagLog.shared.log(.info,
                "SCENARIO step run=\(ctx.shortId) "
                + "n=\(ctx.stepRecords.count) "
                + "ok=\(outcome.ok ? 1 : 0) "
                + "ms=\(ms)")
            var run = run
            run.stepCursor = ctx.stepRecords.count
            run.updatedAtMs = Library.epochMs()
            self.persist(run: run, ctx: ctx)
            self.activeRun = run
            if outcome.suspend {
                self.suspend(run: run, ctx: ctx)
                return
            }
            guard outcome.ok else {
                self.finish(
                    run: run, ctx: ctx,
                    code: ctx.forcedCode
                        ?? "step_failed")
                return
            }
            DispatchQueue.main.async {
                self.execute(run: run, ctx: ctx,
                             steps: steps,
                             index: index + 1)
            }
        }
    }

    /// journal 写穿：步界/状态迁移即落盘（证据
    /// 累积体随行），进程被杀后 journal 仍是真源。
    private func persist(
        run: BridgeScenarioRun,
        ctx: BridgeScenarioContext) {
        var run = run
        run.fixtureIds = ctx.fixtureIds
        run.stepsJSON = BridgeJSON.stringify(
            ctx.stepRecords) ?? "[]"
        let evidence: [String: Any] = [
            "measurements": ctx.measurements,
            "detail": ctx.detail,
            "conclusion": ctx.conclusion,
        ]
        run.evidenceJSON = BridgeJSON.stringify(
            evidence) ?? "{}"
        BridgeScenarioJournal.upsert(run)
    }

    // ── 挂起与收尾 ──

    private func suspend(
        run: BridgeScenarioRun,
        ctx: BridgeScenarioContext) {
        var run = run
        run.status = "awaiting_manual_reopen"
        run.code = "awaiting_manual_reopen"
        run.updatedAtMs = Library.epochMs()
        persist(run: run, ctx: ctx)
        DiagLog.shared.log(.info,
            "SCENARIO suspend run=\(ctx.shortId) "
            + "phase=awaiting_manual_reopen")
        releaseClaim(ctx, success: false)
    }

    private func finish(
        run: BridgeScenarioRun,
        ctx: BridgeScenarioContext, code: String) {
        // M3b 收尾链（方案 §4.1/§4.3）：带夹具
        // 的 run 无论成败先走夹具清理（关在席 →
        // 软删 → 立即真删 → 注销登记），清理落
        // 定后才算 postHash 对账——与驱动清理同
        // 链；无夹具景（M3a）直达收尾，行为不变。
        guard !ctx.fixtureIds.isEmpty else {
            finishAfterCleanup(run: run, ctx: ctx,
                               code: code)
            return
        }
        BridgeScenarioFixtureCleanup.run(ctx: ctx) {
            [weak self] in
            self?.finishAfterCleanup(
                run: run, ctx: ctx, code: code)
        }
    }

    private func finishAfterCleanup(
        run: BridgeScenarioRun,
        ctx: BridgeScenarioContext, code: String) {
        var run = run
        var code = code
        // 清理残留升级（快照线缺陷一）：收尾清
        // 理验净未过（夹具仍在库）是卫生事故，
        // 按终态码优先级（hygiene_failed 高于
        // aborted_user_active/run_timeout/
        // step_failed/ok）升级；场景自定义终态
        // 码（如 language_left_changed）是本场
        // 首要结局、不覆盖，残留仍记 detail +
        // Diag 点名。
        if !ctx.cleanupResidue.isEmpty {
            ctx.detail["cleanupResidue"] =
                ctx.cleanupResidue
            DiagLog.shared.log(.error,
                "SCENARIO hygiene run=\(ctx.shortId) "
                + "cleanupResidue="
                + "\(ctx.cleanupResidue.count)")
            if ["ok", "step_failed", "run_timeout",
                "aborted_user_active"].contains(code) {
                code = "hygiene_failed"
            }
        }
        let postHash = ctx.library.libraryHash()
        run.postLibraryHash = postHash
        // 卫生对账（方案 §4.3）：单会话景全程库
        // 哈希应守恒（M3a 四景均不写库数据），漂
        // 移即全场降格 hygiene_failed；跨重启景
        // 的挂起窗含用户正常使用，只记账不降格。
        if ctx.descriptor.phases == "single" {
            let match = postHash
                == run.preLibraryHash
            DiagLog.shared.log(.info,
                "SCENARIO hygiene run=\(ctx.shortId) "
                + "hashMatch=\(match ? 1 : 0)")
            if !match, code == "ok" {
                code = "hygiene_failed"
            }
        }
        run.code = code
        run.status = code == "ok" ? "done" : "failed"
        run.updatedAtMs = Library.epochMs()
        persist(run: run, ctx: ctx)
        if ctx.snapshotId != nil {
            BridgeWriteSupport.shared
                .recordCompletion(
                    tool: "scenarios_run",
                    idemKey: nil, idemHash: "",
                    payload: [
                        "preDocHash":
                            run.preLibraryHash,
                        "postDocHash": postHash,
                    ])
        }
        DiagLog.shared.log(
            code == "ok" ? .info : .warn,
            "SCENARIO run end run=\(ctx.shortId) "
            + "code=\(code) src=bridge-scenario")
        releaseClaim(ctx, success: code == "ok")
    }

    private func releaseClaim(
        _ ctx: BridgeScenarioContext,
        success: Bool) {
        // 桥实况调度钩子出口（与 begin/续跑受理
        // 点成对）：run 终局（完成/挂起）收敛于
        // 此，工作区间到此为止。成败认 run 真码
        // （挂起非完成恒非成功），不恒报成功。
        MomentLiveOps.shared.bridgeWorkEnded(
            success: success)
        UITestDriver.shared.releaseExternalRun(
            ctx.runId)
        if activeCtx?.runId == ctx.runId {
            activeCtx = nil
            activeRun = nil
        }
    }

    // ── 跨重启续跑（双钩子，方案 §4.2）──
    // 钩子一：BridgeCoordinator.start 尾（via=
    // boot，新进程扫 journal）；钩子二：
    // rescue_try_normal_start 模式翻转点（via=
    // modeflip，同进程回 normal 后通知）。续跑
    // 前先验条件（库就绪/bootMode 与场景预期相
    // 符/会话关系），不符标 failed 并保留证据，
    // 不强行收尾出假结论。

    func resumePendingRuns(
        library: Library, via: String) {
        resumeWhenReady(library: library, via: via,
                        attempt: 0)
    }

    func noteModeFlippedToNormal(library: Library) {
        resumePendingRuns(library: library,
                          via: "modeflip")
    }

    private func resumeWhenReady(
        library: Library, via: String, attempt: Int) {
        // OPS 点名禁桥时桥不启动、场景面不在位：
        // 挂起 run 留待后续钩子，不在此消费。
        guard !BridgeCoordinator.shared.opsDisabled
        else { return }
        guard library.isDbOpen, library.didLoad else {
            if attempt < 120 {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.5) {
                    [weak self] in
                    self?.resumeWhenReady(
                        library: library, via: via,
                        attempt: attempt + 1)
                }
            }
            return
        }
        let awaiting = BridgeScenarioJournal.load()
            .filter {
                $0.status == "awaiting_manual_reopen"
            }
        for run in awaiting {
            evaluateResume(run: run,
                           library: library, via: via,
                           claimTries: 0)
        }
    }

    private func evaluateResume(
        run: BridgeScenarioRun, library: Library,
        via: String, claimTries: Int) {
        var run = run
        let boot = BridgeCoordinator.shared
            .bootSessionId
        if via == "boot",
           run.originBootSessionId == boot {
            return // 同进程，非重开
        }
        if via == "modeflip",
           run.originBootSessionId != boot,
           run.scenarioId != "safe_mode_drill" {
            return // 非本进程挂起的 run
        }
        // safe_mode_drill 例外（M3c）：run 在布
        // 防前的正常会话挂起、用户重开进安全模
        // 式是另一 boot 会话，try_normal 的模式
        // 翻转发生在安全会话进程内——origin 与
        // 当前 boot 天然不同，跨模式景按场景豁
        // 免同会话要求，续跑条件由收尾步回读布
        // 防审计逐项验（审计不在/ id 不符即步
        // 失败，不在此处先行放行结论）。
        guard let desc = BridgeScenarioRegistry
            .descriptor(run.scenarioId) else {
            run.status = "failed"
            run.code = "scenario_missing"
            run.updatedAtMs = Library.epochMs()
            BridgeScenarioJournal.upsert(run)
            DiagLog.shared.log(.warn,
                "SCENARIO run end run="
                + "\(String(run.runId.prefix(8))) "
                + "code=scenario_missing src=bridge-scenario")
            return
        }
        // 挂起超 7 天自动过期关单（方案 §2.1）。
        if Library.epochMs() - run.updatedAtMs
            > 7 * 86_400_000 {
            run.status = "expired"
            run.code = "expired"
            run.updatedAtMs = Library.epochMs()
            BridgeScenarioJournal.upsert(run)
            DiagLog.shared.log(.warn,
                "SCENARIO run end run="
                + "\(String(run.runId.prefix(8))) "
                + "code=expired src=bridge-scenario")
            return
        }
        // bootMode 预期：M3a 跨重启景恒预期
        // normal 重开（ops_convergence 的 boot
        // Applied 在安全模式判定下不构成收敛证
        // 据）；modeflip 路径到达此处即已 normal。
        // safe_mode_drill 例外（M3c）：重开进安
        // 全模式正是本景的预期中段（布防就是为
        // 此）——不判 mismatch、不消费 run，留
        // awaiting 待模式翻转/下次正常启动的钩
        // 子续跑（引擎在安全模式本就不执行，留
        // 待是唯一诚实形态）。
        if via == "boot", library.bootIsSafe,
           run.scenarioId == "safe_mode_drill" {
            DiagLog.shared.log(.info,
                "SCENARIO resume deferred run="
                + "\(String(run.runId.prefix(8))) "
                + "reason=safe_mode_expected src=bridge-scenario")
            return
        }
        if via == "boot", library.bootIsSafe {
            run.status = "failed"
            run.code = "resume_condition_mismatch"
            run.updatedAtMs = Library.epochMs()
            var evidence = BridgeJSON.parseObject(
                run.evidenceJSON) ?? [:]
            var conclusion = evidence["conclusion"]
                as? [String: Any] ?? [:]
            conclusion["resumeNote"] =
                "reopened in safe mode; scenario "
                + "expected a normal reopen"
            evidence["conclusion"] = conclusion
            run.evidenceJSON = BridgeJSON.stringify(
                evidence) ?? run.evidenceJSON
            BridgeScenarioJournal.upsert(run)
            DiagLog.shared.log(.warn,
                "SCENARIO run end run="
                + "\(String(run.runId.prefix(8))) "
                + "code=resume_condition_mismatch src=bridge-scenario")
            return
        }
        guard activeCtx == nil else {
            retryResumeLater(run: run,
                             library: library, via: via,
                             claimTries: claimTries)
            return
        }
        guard UITestDriver.shared
            .tryClaimExternalRun(run.runId) else {
            retryResumeLater(run: run,
                             library: library, via: via,
                             claimTries: claimTries)
            return
        }
        run.status = "running"
        run.code = "running"
        run.updatedAtMs = Library.epochMs()
        BridgeScenarioJournal.upsert(run)
        let params: [String: Any] = [:]
        let ctx = BridgeScenarioContext(
            runId: run.runId, descriptor: desc,
            params: params, library: library)
        // 证据与步记录从 journal 恢复续排（步号
        // 跨段连续）。
        let evidence = BridgeJSON.parseObject(
            run.evidenceJSON) ?? [:]
        ctx.measurements = evidence["measurements"]
            as? [String: Any] ?? [:]
        ctx.detail = evidence["detail"]
            as? [String: Any] ?? [:]
        ctx.conclusion = evidence["conclusion"]
            as? [String: Any] ?? [:]
        if let data = run.stepsJSON
            .data(using: .utf8),
           let steps = try? JSONSerialization
            .jsonObject(with: data)
            as? [[String: Any]] {
            ctx.stepRecords = steps
        }
        activeCtx = ctx
        activeRun = run
        DiagLog.shared.log(.info,
            "SCENARIO resume run=\(ctx.shortId) "
            + "via=\(via)")
        // 桥实况调度钩子（与 begin 受理点同例）：
        // 续跑 run 重新进入工作区间，releaseClaim
        // 出口与之成对。
        MomentLiveOps.shared.bridgeWorkBegan(
            label: "scenario:\(desc.id)",
            title: Lang.t("liveops.bridge_session"),
            detail: BridgeCoordinator.shared
                .bridgeLiveDetail)
        execute(run: run, ctx: ctx,
                steps: BridgeScenarios.resumeSteps(
                    for: desc.id),
                index: 0)
    }

    /// 互斥被占（驱动/另一景在跑）时延迟重试，
    /// 有界（15 次 × 2s）后留待下个钩子。
    private func retryResumeLater(
        run: BridgeScenarioRun, library: Library,
        via: String, claimTries: Int) {
        guard claimTries < 15 else {
            DiagLog.shared.log(.warn,
                "SCENARIO resume deferred run="
                + "\(String(run.runId.prefix(8))) "
                + "reason=busy src=bridge-scenario")
            return
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2) { [weak self] in
            self?.evaluateResume(
                run: run, library: library, via: via,
                claimTries: claimTries + 1)
        }
    }
}

#else
import Foundation

// 生产桩（Bridge 测试面隔离）：场景引擎不进生产
// 包，续跑钩子为空操作；journal 读面回空集——
// 生产包无引擎可续跑，夹具扫不设保护集，内部包
// 残留夹具一律按孤儿清（Launch sweep 口径）。
struct BridgeScenarioRun {
    var status: String = ""
    var fixtureIds: [String] = []
}

enum BridgeScenarioJournal {
    static func load() -> [BridgeScenarioRun] { [] }
}

final class BridgeScenarioEngine {
    static let shared = BridgeScenarioEngine()
    func resumePendingRuns(library: Library,
                           via: String) {}
    func noteModeFlippedToNormal(
        library: Library) {}
}
#endif

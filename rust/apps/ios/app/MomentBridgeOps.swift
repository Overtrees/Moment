// ── MCP 桥运维面（M1 只读回读 + M2 动作）──
// OPS 三层回读（bootApplied/本启判定消费快照、
// currentCache/当前缓存文件、lastFetch/最近拉取
// 结果）+ 收敛判定；ops_refresh 只触发既有双源
// 拉取链落缓存。生效为双轴口径（全述见两回报
// 共用的 effectiveScope，构造单点在
// OpsDirectives.effectiveScopeDict）：启动判定
// 轴恒下次启动，会话消费轴（步 guard/分发紧
// 缩/桥写面深查）实时兑现；回报内 effectiveFrom
// 保留 next_launch，语义收窄为启动判定轴速记
// ——桥不改 OPS 消费语义，源头内容由中继侧
// ops_get_sources 证明。
// M2 增：ops_validate（发布前纯校验、不落盘不
// 下发）与 rescue_try_normal_start（运维高危、
// 两段提交；与 RescueView 主按钮同一调用序列，
// 经公开 Library API 落地，不模拟点按钮）。
// rescue_status 与救援页同源组装（哨兵/DB/Diag
// 计数/启动模式），救援页独立性不破。
// 布防批增（M2 §7.3 接线）：rescue_arm_safe_
// mode——diag 域一次性布防标记（BridgeSafeMode
// ArmStore，本文件尾）+ 启动判定第三路消费
// （Library.judgePreviousLaunch，消费恰一次转
// 审计留痕）；与 OPS forceSafeMode 分工：源头
// 指令是持续型（改源头才放松），桥布防是一次
// 型（下次启动消费即清），互不覆盖、并存取并。
// M3c 增（本文件尾两段）：救援两件桥适配
// （rescue_clear_caches / rescue_open_readonly，
// R3/R2 本地动作同面）+ 桥运维命令
// （BridgeOpsCommandStore + 四件工具，方案
// §6.2b：单机限时、只能收紧、合并单点）。
// 运维命令段体量已独立成段，日后拆分点 =
// BridgeOpsCommandStore 起整段移出为
// MomentBridgeOpsCommand.swift（须同步构建
// 登记 37 遍名单，本批未拆以免无编译器动构
// 建面，见 feat_bridge_m3c.md）。

import Foundation

enum BridgeOpsFormat {
    static func setDict(
        _ set: OpsDirectiveSet) -> [String: Any] {
        [
            "version": set.version,
            "disableSteps": set.disableSteps,
            "forceSafeMode": set.forceSafeMode,
        ]
    }
}

enum BridgeOpsTools {

    static func opsGetEffective(
        library: Library) -> [String: Any] {
        let boot = library.bootAppliedOps
        let cache = OpsDirectives.cached()
        let current = OpsDirectives.shared.current
        var cacheInfo: [String: Any] = [
            "exists": false,
            "set": BridgeOpsFormat.setDict(cache),
        ]
        let path = OpsDirectives.cachePath
        if let attrs = try? FileManager.default
            .attributesOfItem(atPath: path) {
            cacheInfo["exists"] = true
            if let mtime = attrs[.modificationDate]
                as? Date {
                cacheInfo["mtimeMs"] = Int64(
                    mtime.timeIntervalSince1970 * 1000)
            }
            if let data = try? Data(contentsOf:
                URL(fileURLWithPath: path)) {
                cacheInfo["sha256"] =
                    BridgeHash.sha256Hex(data)
            }
        }
        return [
            "bootApplied": BridgeOpsFormat.setDict(boot),
            "currentCache": cacheInfo,
            "lastFetch": [
                "set": BridgeOpsFormat.setDict(current),
                "source": OpsDirectives.shared.lastSource,
            ],
            "converged": boot == cache && cache == current,
            "effectiveScope":
                OpsDirectives.effectiveScopeDict(),
            // M3c 桥命令层（单机限时收紧面）：
            // 与源头三层并列回读，合并口径单点
            // 在 BridgeOpsCommandStore.merged；
            // converged 仍只判源头三层（命令是
            // 投递面不是源头，混入会污染收敛
            // 语义），合并全量另以 effective
            // Merged 给出。
            "bridgeCommand": BridgeOpsCommandStore
                .statusDict(),
            "effectiveMerged": BridgeOpsFormat
                .setDict(BridgeOpsCommandStore
                    .merged(cache,
                            BridgeOpsCommandStore
                                .active())),
        ]
    }

    static func opsRefresh(
        completion: @escaping (
            Result<[String: Any], BridgeToolError>) -> Void) {
        OpsDirectives.shared.fetchWithOutcome { outcome in
            DispatchQueue.main.async {
                // effectiveFrom 保留原值：语义收窄为
                // 启动判定轴速记，权威全述走
                // effectiveScope（与 ops_get_effective
                // 同名同形、共用同一构造单点）。
                var payload: [String: Any] = [
                    "successSource": outcome.successSource,
                    "failures": outcome.failures,
                    "effectiveFrom": "next_launch",
                    "effectiveScope":
                        OpsDirectives.effectiveScopeDict(),
                ]
                if let data = try? Data(contentsOf:
                    URL(fileURLWithPath:
                        OpsDirectives.cachePath)) {
                    payload["cacheSha256"] =
                        BridgeHash.sha256Hex(data)
                }
                if let line = DiagLog.shared.today.last(
                    where: {
                        $0.text.hasPrefix(
                            "OPS directives fetched")
                    }) {
                    payload["fetchedLine"] = line.text
                }
                DiagLog.shared.log(.info,
                    "BRIDGE ops_refresh source="
                    + (outcome.successSource.isEmpty
                       ? "-" : outcome.successSource)
                    + " failures=\(outcome.failures.count)")
                completion(.success(payload))
            }
        }
    }

    static func rescueStatus(
        library: Library,
        coordinator: BridgeCoordinator) -> [String: Any] {
        let sentinel = LaunchSentinelStore.load()
        var sentinelInfo: [String: Any] = [
            "exists": FileManager.default.fileExists(
                atPath: LaunchSentinelStore.filePath),
            "busy": sentinel.busy,
            "step": sentinel.step,
            "streak": sentinel.streak,
            "lastRescueAction": sentinel.lastRescueAction,
            "lastRescueAtMs": Int64(
                sentinel.lastRescueAt * 1000),
        ]
        if let attrs = try? FileManager.default
            .attributesOfItem(
                atPath: LaunchSentinelStore.filePath),
           let mtime = attrs[.modificationDate] as? Date {
            sentinelInfo["mtimeMs"] = Int64(
                mtime.timeIntervalSince1970 * 1000)
        }
        var dbBytes: Int64 = -1
        let dbPath = library.storeDir + "/moment.db"
        if let attrs = try? FileManager.default
            .attributesOfItem(atPath: dbPath),
           let size = attrs[.size] as? NSNumber {
            dbBytes = size.int64Value
        }
        DiagLog.shared.loadIfNeeded()
        return [
            "bootMode": BridgeReadTools.bootModeDict(library),
            "safeModeArm": BridgeSafeModeArmStore
                .statusDict(),
            "sentinel": sentinelInfo,
            "dbOpen": library.isDbOpen,
            "dbBytes": dbBytes,
            "diagTodayCount": DiagLog.shared.today.count,
            "diagArchiveCount":
                DiagLog.shared.archives.count,
            "dispatcherForm": coordinator.dispatcherForm,
            "readOnlyOpen": library.isReadOnly,
        ]
    }

    // ── M2：指令预检 ──

    /// 已登记步名全集（LaunchStep ∪ OpsStep）：
    /// ops_validate 判非法步名的唯一口径。
    static let knownOpsSteps: Set<String> = [
        LaunchStep.open, LaunchStep.openFFI,
        LaunchStep.readList, LaunchStep.readParse,
        LaunchStep.seed, LaunchStep.rehydrate,
        LaunchStep.attachNames, LaunchStep.attachTypes,
        LaunchStep.firstFrame, LaunchStep.session,
        LaunchStep.sceneHome, LaunchStep.sceneEditor,
        OpsStep.diagFreezePersist,
        OpsStep.weatherRefresh, OpsStep.mathPreheat,
        OpsStep.bridge, OpsStep.watchdog,
    ]

    /// 可 guard 步集（AUD-E-02 拆集）：OpsStep 六
    /// 步——每步在消费面有真实 isDisabled 判定点
    /// （附件类型/Diag 冻结写盘/天气刷新/看门狗/
    /// MCP 桥）或登记口径（公式预热：执行前必查、
    /// 现无调用点）；与 effectiveScopeDict 的
    /// steps 键集同集，两处同源对账。
    static let guardableOpsSteps: Set<String> = [
        OpsStep.attachTypes,
        OpsStep.diagFreezePersist,
        OpsStep.weatherRefresh, OpsStep.mathPreheat,
        OpsStep.bridge, OpsStep.watchdog,
    ]

    /// 不可 guard 步集（全集 − 可 guard 集派生，
    /// 禁手抄第二份名单）：LaunchStep 核心步（开
    /// 库/读数据/解析/种子/再水化/附件名表/首帧/
    /// 会话/场景）——MomentOps 红线明示核心步不
    /// 设 guard、指令点名无效。点名这些步的指令
    /// 预检必须如实报不可禁，不得给 valid 的错
    /// 误预期（LCH-14 残余子项根治）。
    static let unguardedOpsSteps: Set<String> =
        knownOpsSteps.subtracting(guardableOpsSteps)

    /// 发布前预检（纯校验）：以 OpsDirectives
    /// .sanitize 同口径解析待校验指令，回被接受
    /// 字段/被忽略的未知字段/非法步名/规范形与
    /// 哈希。不落盘、不下发、不改缓存。
    static func opsValidate(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let directive = args["directive"]
                as? [String: Any] else {
            return .failure(.invalidParams(
                "directive object required"))
        }
        guard let data = try? JSONSerialization.data(
                withJSONObject: directive),
              let set = OpsDirectives.sanitize(data)
        else {
            return .success([
                "valid": false,
                "reason": "unparseable directive",
            ])
        }
        let whitelist: Set<String> = [
            "version", "disableSteps", "forceSafeMode",
        ]
        let keys = Set(directive.keys)
        let invalidSteps = set.disableSteps.filter {
            !knownOpsSteps.contains($0)
        }
        // AUD-E-02：已登记但不可 guard 的核心步单
        // 列——点名即预检不过（valid=false），防
        // 发布者误以为能禁开库/读数据等步。规范
        // 形/哈希口径不变（仍按 sanitize 产物计）。
        let unguardedSteps = set.disableSteps.filter {
            unguardedOpsSteps.contains($0)
        }
        let normalized = BridgeOpsFormat.setDict(set)
        var payload: [String: Any] = [
            "valid": invalidSteps.isEmpty
                && unguardedSteps.isEmpty,
            "acceptedFields": keys
                .intersection(whitelist).sorted(),
            "ignoredFields": keys
                .subtracting(whitelist).sorted(),
            "invalidSteps": invalidSteps,
            "unguardedSteps": unguardedSteps,
            "normalized": normalized,
            "sha256": BridgeCanonical
                .sha256Hex(normalized) ?? "",
        ]
        if !unguardedSteps.isEmpty {
            payload["note"] = "core steps cannot be "
                + "disabled by directives "
                + "(unguardedSteps are never skipped)"
        }
        return .success(payload)
    }

    // ── M2：救援动作 ──

    /// 尝试正常启动（运维高危；分发器已验 ops
    /// 能力位与两段提交令牌）。仅当前处于安全模
    /// 式时可调；动作序列与 RescueView.tryNormal
    /// 逐点一致（RESCUE action 行 + recordRescue
    /// Action 留痕 + prepareNormalStart 复位 +
    /// bootMode 切回 normal 触发常规 load），远
    /// 程动作以 via=bridge 标记区分来源。源头/
    /// 缓存的 forceSafeMode 仍在位时如实回
    /// forceSafeStillArmed，不报假成功。
    static func rescueTryNormalStart(
        library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        guard library.bootIsSafe else {
            return .failure(BridgeToolError(
                code: "not_in_safe_mode",
                message: "rescue_try_normal_start is "
                    + "only callable in safe mode"))
        }
        let forceArmed = library.bootAppliedOps
            .forceSafeMode
            || OpsDirectives.cached().forceSafeMode
        DiagLog.shared.log(.info,
            "RESCUE action normal-retry via=bridge")
        Library.recordRescueAction("normal-retry")
        DiagLog.shared.log(.info,
            "RESCUE exit to=normal")
        library.prepareNormalStart()
        library.bootMode = .normal
        // 场景 journal 续跑钩子二（M3a，
        // plan_bridge_m3.md §4.2）：模式翻转回
        // normal 后通知引擎续跑挂起 run（跨模式
        // 景的进程内收尾腿）；引擎自行等常规加载
        // 落定后判定条件，此处只通知。
        BridgeScenarioEngine.shared
            .noteModeFlippedToNormal(library: library)
        var payload: [String: Any] = [
            "attempted": true,
            "normalLoadSemantics": true,
            "forceSafeStillArmed": forceArmed,
            "appState": BridgeReadTools.appState(
                library: library),
        ]
        if forceArmed {
            payload["note"] = "forceSafeMode still "
                + "armed (bootApplied or cache); the "
                + "next launch returns to safe mode"
        }
        return .success(payload)
    }

    /// 布防下次启动进安全模式（运维高危；分发器
    /// 已验 ops 能力位、两段提交令牌与幂等管线）。
    /// 单机版 forceSafeMode：在 diag 域写桥专用
    /// 一次性标记（不碰 OPS 缓存、不碰哨兵
    /// streak），启动判定在 streak / OPS 两路之
    /// 外以第三路消费（Library.judgePrevious
    /// Launch）。App 不能被远程重启——本工具只
    /// 布防，生效等用户下次打开 App，返回与
    /// Diag 均如实写明。已有未消费标记时以后到
    /// 者为准（同一权威通道，Diag 记 replaced）。
    static func rescueArmSafeMode(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        let reason = (args["reason"] as? String ?? "")
            .trimmingCharacters(
                in: .whitespacesAndNewlines)
        guard !reason.isEmpty, reason.count <= 120
        else {
            return .failure(.invalidParams(
                "reason required (1-120 chars)"))
        }
        let key = (args["idempotencyKey"] as? String)
            ?? ""
        let commandId = key.isEmpty
            ? UUID().uuidString : key
        let previous = BridgeSafeModeArmStore.load()
        let arm = BridgeSafeModeArm(
            commandId: commandId,
            armedAtMs: Library.epochMs(),
            reason: reason)
        guard BridgeSafeModeArmStore.arm(arm) else {
            return .failure(BridgeToolError(
                code: "arm_write_failed",
                message: "arm marker write failed",
                retryable: true))
        }
        let diagReason = reason
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\r", with: " ")
        DiagLog.shared.log(.info,
            "RESCUE arm set id=\(commandId) "
            + "reason=\(diagReason)"
            + (previous != nil ? " replaced=1" : ""))
        let sentinel = LaunchSentinelStore.load()
        var payload: [String: Any] = [
            "armed": true,
            "commandId": commandId,
            "armedAtMs": arm.armedAtMs,
            "effectiveFrom": "next_launch",
            "note": "takes effect at the next app "
                + "launch; the app cannot be "
                + "restarted remotely",
            "sentinel": [
                "busy": sentinel.busy,
                "step": sentinel.step,
                "streak": sentinel.streak,
            ],
        ]
        if let previous {
            payload["replacedCommandId"] =
                previous.commandId
        }
        return .success(payload)
    }

    // ── M3c：救援两件（R3/R2 本地动作的桥适配）──

    /// 清除可再生缓存（运维高危；分发器已验 ops
    /// 能力位与两段提交令牌）。与 RescueView 动
    /// 作 5 走同一清理面（RescueCacheCleaner 单
    /// 点，清单与 plan_native_rescue.md S7 逐字
    /// 一致：URLCache / Library/Caches / tmp 内
    /// 本 App 残留，只读副本目录跳过），桥不自
    /// 行扩大清单。动作留痕与本地路径同名
    /// （cache-clear），来源以 via=bridge 区分。
    static func rescueClearCaches() -> [String: Any] {
        let before = RescueCacheCleaner.measure()
        DiagLog.shared.log(.info,
            "RESCUE action cache-clear via=bridge "
            + "bytes=\(before)")
        Library.recordRescueAction("cache-clear")
        RescueCacheCleaner.clear()
        let after = RescueCacheCleaner.measure()
        return [
            "cleared": true,
            "beforeBytes": before,
            "afterBytes": after,
            "freedBytes": before - after,
            "scope": ["URLCache", "Library/Caches",
                      "tmp"],
        ]
    }

    /// 只读打开资料库（运维高危；分发器已验 ops
    /// 能力位与两段提交令牌；安全模式受限集收
    /// 本工具）。仅当前处于安全模式时可调（与
    /// RescueView 动作 3 同语境），走 Library
    /// .enterReadOnly 同一路径（direct 直开只读
    /// 句柄 → copy 副本回退，源库零触碰）；打开
    /// 模式以落定后的 RESCUE readonly open ok
    /// 行回读（与 ops_refresh 的 fetchedLine 同
    /// 式，不另造状态面）。进入只读态后全部写
    /// 工具回 read_only_mode（分发器既有门）。
    static func rescueOpenReadonly(
        library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        guard library.bootIsSafe else {
            return .failure(BridgeToolError(
                code: "not_in_safe_mode",
                message: "rescue_open_readonly is "
                    + "only callable in safe mode"))
        }
        DiagLog.shared.log(.info,
            "RESCUE action readonly via=bridge")
        Library.recordRescueAction("readonly")
        guard library.enterReadOnly() else {
            return .failure(BridgeToolError(
                code: "readonly_open_failed",
                message: "read-only open failed "
                    + "(direct and copy both failed; "
                    + "see RESCUE readonly Diag lines)",
                retryable: true))
        }
        var mode = "unknown"
        if let line = DiagLog.shared.today.last(
            where: {
                $0.text.hasPrefix(
                    "RESCUE readonly open ok mode=")
            }) {
            mode = String(line.text.dropFirst(
                "RESCUE readonly open ok mode="
                    .count))
        }
        return .success([
            "opened": true,
            "mode": mode,
            "readOnlyOpen": library.isReadOnly,
            "note": "library is now open "
                + "read-only; write tools return "
                + "read_only_mode until a normal "
                + "start",
        ])
    }
}

// ── 布防标记存储（M2 §7.3 接线批）─────────────
// diag 域文件直写（与哨兵同隔离域、同 .atomic
// 口径）：bridge-safe-mode-arm.json 为活动标记
// （至多一份），启动判定 take() 取走即清、随后
// recordAudit 转审计留痕 bridge-safe-mode-arm-
// audit.json（只记最近一次消费，含 commandId 与
// 双时刻，不再强制）。本存储只做文件 IO（叶子
// 层，无单例回读），供 Library.init 判定链与桥
// 分发器共用。
struct BridgeSafeModeArm: Codable {
    var commandId: String = ""
    var armedAtMs: Int64 = 0
    var reason: String = ""
}

struct BridgeSafeModeArmAudit: Codable {
    var commandId: String = ""
    var armedAtMs: Int64 = 0
    var consumedAtMs: Int64 = 0
    var reason: String = ""
    /// 本次消费是否即为定源路径（前两路未定
    /// safe 时 true；已 safe 时只消费不改源）。
    var applied: Bool = false
}

enum BridgeSafeModeArmStore {
    static var markerPath: String {
        DiagLog.diagDirPath()
            + "/bridge-safe-mode-arm.json"
    }
    static var auditPath: String {
        DiagLog.diagDirPath()
            + "/bridge-safe-mode-arm-audit.json"
    }

    static func load() -> BridgeSafeModeArm? {
        guard let data = try? Data(contentsOf:
                URL(fileURLWithPath: markerPath)),
              let arm = try? JSONDecoder().decode(
                BridgeSafeModeArm.self, from: data)
        else { return nil }
        return arm
    }

    @discardableResult
    static func arm(
        _ arm: BridgeSafeModeArm) -> Bool {
        guard let data = try? JSONEncoder()
            .encode(arm) else { return false }
        do {
            try data.write(
                to: URL(fileURLWithPath: markerPath),
                options: .atomic)
            return true
        } catch { return false }
    }

    /// 消费第一步：读标记并立即删文件（取走即
    /// 清——进程在审计落盘前死掉也至多丢审计，
    /// 绝不二次强制）。无标记回 nil。
    static func take() -> BridgeSafeModeArm? {
        guard let arm = load() else { return nil }
        try? FileManager.default.removeItem(
            atPath: markerPath)
        return arm
    }

    /// 消费第二步：审计留痕（最近一次消费的
    /// commandId/双时刻/原因/定源与否）。
    @discardableResult
    static func recordAudit(
        _ arm: BridgeSafeModeArm,
        applied: Bool) -> Bool {
        let audit = BridgeSafeModeArmAudit(
            commandId: arm.commandId,
            armedAtMs: arm.armedAtMs,
            consumedAtMs: Library.epochMs(),
            reason: arm.reason,
            applied: applied)
        guard let data = try? JSONEncoder()
            .encode(audit) else { return false }
        do {
            try data.write(
                to: URL(fileURLWithPath: auditPath),
                options: .atomic)
            return true
        } catch { return false }
    }

    static func loadAudit()
        -> BridgeSafeModeArmAudit? {
        guard let data = try? Data(contentsOf:
                URL(fileURLWithPath: auditPath)),
              let audit = try? JSONDecoder().decode(
                BridgeSafeModeArmAudit.self, from: data)
        else { return nil }
        return audit
    }

    /// rescue_status 回读面：活动标记 + 最近审
    /// 计（均为元数据，不含笔记内容）。
    static func statusDict() -> [String: Any] {
        let pending = load()
        var dict: [String: Any] = [
            "armed": pending != nil,
        ]
        if let pending {
            dict["pending"] = [
                "commandId": pending.commandId,
                "armedAtMs": pending.armedAtMs,
                "reason": pending.reason,
            ]
        }
        if let audit = loadAudit() {
            dict["lastConsumed"] = [
                "commandId": audit.commandId,
                "armedAtMs": audit.armedAtMs,
                "consumedAtMs": audit.consumedAtMs,
                "reason": audit.reason,
                "applied": audit.applied,
            ]
        }
        return dict
    }
}

// ── 桥运维命令（M3c，方案 §6.2b）────────────
// 单机、限时、只能收紧不能放松的第三条投递路
// 径（不是第三条源）：命令落 diag/bridge-ops-
// command.json，永不改写 ops-directives.json；
// 生效 = 源头指令 ∪ 桥命令（disableSteps 并
// 集、forceSafeMode 取或），合并单点 merged。
// 消费点：启动判定（Library.judgePrevious
// Launch，bootApplied 取合并集 + LAUNCH
// bridgeOps= 摘要 + applied 记账）与分发器深
// 查（effectiveNow）。TTL ≤ 1440 分钟、同一
// 设备至多一条活动命令、到期自动失效转审计。
// 签发/投递/应用/撤销/到期各记一行 BRIDGEOPS。
// 投递信任链（本批口径）：issue 帧经配对鉴权
// 通道（设备私钥挑战 + 中继 scope 门 + App
// 两段令牌）到达 App 后本地落盘，与 rescue_
// arm_safe_mode 的标记落盘同链；中继离线暂存
// + 信封签名验签的投递腿未落（缺配对级共享
// 密钥的既定来源，见 feat_bridge_m3c.md 留
// 账），status 的 deliveryState 只报设备侧
// 事实（delivered = 已落盘、applied = 已被
// 启动判定消费 ≥1 次）。

struct BridgeOpsCommand: Codable {
    var commandId: String = ""
    var pairingId: String = ""
    var issuedAtMs: Int64 = 0
    var expiresAtMs: Int64 = 0
    var directive: OpsDirectiveSet =
        OpsDirectiveSet()
    var idempotencyKey: String = ""
}

/// 投递记账旁车（命令本体不可变，记账独立成
/// 文件）：投递时刻 + 被启动判定消费的次数。
struct BridgeOpsCommandBook: Codable {
    var commandId: String = ""
    var deliveredAtMs: Int64 = 0
    var appliedLaunches: Int = 0
    var lastAppliedAtMs: Int64 = 0
}

/// 终态审计（最近一条 revoked / expired）。
struct BridgeOpsCommandAudit: Codable {
    var commandId: String = ""
    var terminalState: String = ""
    var atMs: Int64 = 0
    var appliedLaunches: Int = 0
}

enum BridgeOpsCommandStore {
    static var filePath: String {
        DiagLog.diagDirPath()
            + "/bridge-ops-command.json"
    }
    static var bookPath: String {
        DiagLog.diagDirPath()
            + "/bridge-ops-command-book.json"
    }
    static var auditPath: String {
        DiagLog.diagDirPath()
            + "/bridge-ops-command-audit.json"
    }

    static func loadRaw() -> BridgeOpsCommand? {
        guard let data = try? Data(contentsOf:
                URL(fileURLWithPath: filePath)),
              let cmd = try? JSONDecoder().decode(
                BridgeOpsCommand.self, from: data)
        else { return nil }
        return cmd
    }

    @discardableResult
    static func save(
        _ cmd: BridgeOpsCommand) -> Bool {
        guard let data = try? JSONEncoder()
            .encode(cmd) else { return false }
        do {
            try data.write(
                to: URL(fileURLWithPath: filePath),
                options: .atomic)
            return true
        } catch { return false }
    }

    static func loadBook() -> BridgeOpsCommandBook? {
        guard let data = try? Data(contentsOf:
                URL(fileURLWithPath: bookPath)),
              let book = try? JSONDecoder().decode(
                BridgeOpsCommandBook.self,
                from: data)
        else { return nil }
        return book
    }

    @discardableResult
    static func saveBook(
        _ book: BridgeOpsCommandBook) -> Bool {
        guard let data = try? JSONEncoder()
            .encode(book) else { return false }
        do {
            try data.write(
                to: URL(fileURLWithPath: bookPath),
                options: .atomic)
            return true
        } catch { return false }
    }

    static func loadAudit()
        -> BridgeOpsCommandAudit? {
        guard let data = try? Data(contentsOf:
                URL(fileURLWithPath: auditPath)),
              let audit = try? JSONDecoder().decode(
                BridgeOpsCommandAudit.self,
                from: data)
        else { return nil }
        return audit
    }

    @discardableResult
    static func recordAudit(
        _ audit: BridgeOpsCommandAudit) -> Bool {
        guard let data = try? JSONEncoder()
            .encode(audit) else { return false }
        do {
            try data.write(
                to: URL(fileURLWithPath: auditPath),
                options: .atomic)
            return true
        } catch { return false }
    }

    static func clearActive() {
        try? FileManager.default.removeItem(
            atPath: filePath)
        try? FileManager.default.removeItem(
            atPath: bookPath)
    }

    /// 活动命令（未到期）；已到期在此收口：转
    /// 审计 + 清活动文件 + BRIDGEOPS expired
    /// 行，恒回 nil——过期命令不进任何合并。
    static func active() -> BridgeOpsCommand? {
        guard let cmd = loadRaw() else { return nil }
        if Library.epochMs() >= cmd.expiresAtMs {
            let launches = loadBook()?
                .appliedLaunches ?? 0
            recordAudit(BridgeOpsCommandAudit(
                commandId: cmd.commandId,
                terminalState: "expired",
                atMs: Library.epochMs(),
                appliedLaunches: launches))
            clearActive()
            DiagLog.shared.log(.info,
                "BRIDGEOPS expired id="
                + "\(cmd.commandId) launches="
                + "\(launches)")
            return nil
        }
        return cmd
    }

    /// 合并单点（方案 §6.2b「落成单一真源函
    /// 数」）：生效指令 = 源头 ∪ 命令——
    /// disableSteps 取并集（源头序在前、命令
    /// 新增步续后）、forceSafeMode 取或；
    /// version 沿源头。命令只能收紧：本函数
    /// 构造上无任何移除/放松路径。
    static func merged(
        _ source: OpsDirectiveSet,
        _ cmd: BridgeOpsCommand?) -> OpsDirectiveSet {
        guard let cmd else { return source }
        var out = source
        for step in cmd.directive.disableSteps
        where !out.disableSteps.contains(step) {
            out.disableSteps.append(step)
        }
        out.forceSafeMode = source.forceSafeMode
            || cmd.directive.forceSafeMode
        return out
    }

    /// 会话深查口径：当前合并生效集（源头缓存
    /// ∪ 活动命令）。
    static func effectiveNow() -> OpsDirectiveSet {
        merged(OpsDirectives.cached(), active())
    }

    /// 启动判定消费记账：活动命令在位时消费
    /// 次数 +1 并记 BRIDGEOPS applied 行，回该
    /// 命令供判定点合并与 LAUNCH 摘要；无活动
    /// 命令回 nil（判定点零副作用）。
    static func noteAppliedAtLaunch()
        -> BridgeOpsCommand? {
        guard let cmd = active() else { return nil }
        var book = loadBook()
            ?? BridgeOpsCommandBook(
                commandId: cmd.commandId,
                deliveredAtMs: cmd.issuedAtMs)
        book.commandId = cmd.commandId
        book.appliedLaunches += 1
        book.lastAppliedAtMs = Library.epochMs()
        saveBook(book)
        DiagLog.shared.log(.info,
            "BRIDGEOPS applied id=\(cmd.commandId) "
            + "launches=\(book.appliedLaunches)")
        return cmd
    }

    static func commandDict(
        _ cmd: BridgeOpsCommand) -> [String: Any] {
        let book = loadBook()
        let launches = (book?.commandId
            == cmd.commandId)
            ? (book?.appliedLaunches ?? 0) : 0
        return [
            "commandId": cmd.commandId,
            "pairingId": cmd.pairingId,
            "issuedAtMs": cmd.issuedAtMs,
            "expiresAtMs": cmd.expiresAtMs,
            "directive": BridgeOpsFormat.setDict(
                cmd.directive),
            "deliveryState": launches > 0
                ? "applied" : "delivered",
            "appliedLaunches": launches,
            "lastAppliedAtMs": (book?.commandId
                == cmd.commandId)
                ? (book?.lastAppliedAtMs ?? 0) : 0,
        ]
    }

    /// ops_get_effective / ops_command_status
    /// 共用回读面：活动命令 + 最近终态审计。
    static func statusDict() -> [String: Any] {
        var dict: [String: Any] = ["active": false]
        if let cmd = active() {
            dict["active"] = true
            dict["command"] = commandDict(cmd)
        }
        if let audit = loadAudit() {
            dict["lastTerminal"] = [
                "commandId": audit.commandId,
                "state": audit.terminalState,
                "atMs": audit.atMs,
                "appliedLaunches":
                    audit.appliedLaunches,
            ]
        }
        return dict
    }
}

enum BridgeOpsCommandTools {

    /// 指令校验共用口径（与 ops_validate 同判
    /// 定）：sanitize 规范化 + 非法步名 + 不可
    /// guard 核心步两分。命令面从严：两类问题
    /// 步都使命令不可签发（核心步点名无效，不
    /// 许静默丢弃后给 valid 的错误预期）。
    private static func validate(
        _ raw: [String: Any]
    ) -> (set: OpsDirectiveSet,
          invalid: [String],
          unguarded: [String])? {
        guard let data = try? JSONSerialization
            .data(withJSONObject: raw),
              let set = OpsDirectives.sanitize(data)
        else { return nil }
        let invalid = set.disableSteps.filter {
            !BridgeOpsTools.knownOpsSteps.contains($0)
        }
        let unguarded = set.disableSteps.filter {
            BridgeOpsTools.unguardedOpsSteps
                .contains($0)
        }
        return (set, invalid, unguarded)
    }

    private static func ttlMinutes(
        _ args: [String: Any]) -> Int? {
        guard let n = args["ttlMinutes"]
                as? NSNumber else { return 1440 }
        let v = n.intValue
        return (1...1440).contains(v) ? v : nil
    }

    /// 只读预检：规范形/哈希/到期时刻 + 与当前
    /// 合并生效集的差异（将新增禁用哪些步 /
    /// 是否新增 forceSafe）。不落盘不下发。
    static func preview(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let raw = args["directive"]
                as? [String: Any] else {
            return .failure(.invalidParams(
                "directive object required"))
        }
        guard let ttl = ttlMinutes(args) else {
            return .failure(.invalidParams(
                "ttlMinutes must be 1...1440"))
        }
        guard let v = validate(raw) else {
            return .success([
                "valid": false,
                "reason": "unparseable directive",
            ])
        }
        let now = Library.epochMs()
        let current = BridgeOpsCommandStore
            .effectiveNow()
        let normalized = BridgeOpsFormat.setDict(
            v.set)
        return .success([
            "valid": v.invalid.isEmpty
                && v.unguarded.isEmpty,
            "normalized": normalized,
            "sha256": BridgeCanonical
                .sha256Hex(normalized) ?? "",
            "expiresAtMs": now
                + Int64(ttl) * 60_000,
            "invalidSteps": v.invalid,
            "unguardedSteps": v.unguarded,
            "newlyDisabledSteps": v.set.disableSteps
                .filter {
                    !current.disableSteps
                        .contains($0)
                },
            "forceSafeModeNew": v.set.forceSafeMode
                && !current.forceSafeMode,
            "activeCommandId": BridgeOpsCommandStore
                .active()?.commandId
                ?? NSNull(),
        ])
    }

    /// 签发（运维高危；分发器已验 ops + 两段 +
    /// 幂等管线）：校验从严（非法/核心步拒签）、
    /// 同一设备至多一条活动命令（在位拒签、先
    /// 撤销再签）。命令落 diag 域本地文件，投
    /// 递态 delivered；生效走合并口径（会话深
    /// 查即时、启动判定下次启动）。
    static func issue(
        _ args: [String: Any],
        pairingId: String
    ) -> Result<[String: Any], BridgeToolError> {
        guard let raw = args["directive"]
                as? [String: Any] else {
            return .failure(.invalidParams(
                "directive object required"))
        }
        guard let key = args["idempotencyKey"]
                as? String, !key.isEmpty else {
            return .failure(.invalidParams(
                "idempotencyKey required"))
        }
        guard let ttl = ttlMinutes(args) else {
            return .failure(.invalidParams(
                "ttlMinutes must be 1...1440"))
        }
        guard let v = validate(raw) else {
            return .failure(.invalidParams(
                "unparseable directive"))
        }
        guard v.invalid.isEmpty else {
            return .failure(.invalidParams(
                "unknown steps: "
                + v.invalid.joined(separator: ",")))
        }
        guard v.unguarded.isEmpty else {
            return .failure(.invalidParams(
                "core steps cannot be disabled: "
                + v.unguarded.joined(
                    separator: ",")))
        }
        if let existing = BridgeOpsCommandStore
            .active() {
            return .failure(BridgeToolError(
                code: "ops_command_active",
                message: "an ops command is already "
                    + "active: \(existing.commandId)"
                    + "; revoke it before issuing "
                    + "another"))
        }
        let now = Library.epochMs()
        let cmd = BridgeOpsCommand(
            commandId: "bcmd-" + UUID().uuidString
                .prefix(12).lowercased(),
            pairingId: pairingId,
            issuedAtMs: now,
            expiresAtMs: now + Int64(ttl) * 60_000,
            directive: v.set,
            idempotencyKey: key)
        guard BridgeOpsCommandStore.save(cmd) else {
            return .failure(BridgeToolError(
                code: "command_write_failed",
                message: "ops command file write "
                    + "failed", retryable: true))
        }
        BridgeOpsCommandStore.saveBook(
            BridgeOpsCommandBook(
                commandId: cmd.commandId,
                deliveredAtMs: now))
        DiagLog.shared.log(.info,
            "BRIDGEOPS issued id=\(cmd.commandId) "
            + "steps=\(v.set.disableSteps.count) "
            + "forceSafe="
            + (v.set.forceSafeMode ? "1" : "0")
            + " ttlMin=\(ttl)")
        let normalized = BridgeOpsFormat.setDict(
            v.set)
        return .success([
            "commandId": cmd.commandId,
            "issuedAtMs": cmd.issuedAtMs,
            "expiresAtMs": cmd.expiresAtMs,
            "deliveryState": "delivered",
            "normalized": normalized,
            "sha256": BridgeCanonical
                .sha256Hex(normalized) ?? "",
        ])
    }

    /// 撤销（运维高危；分发器已验 ops + 两段；
    /// 安全模式受限集不收——禁区 5：安全模式
    /// 内不得远程撤销桥命令）。只认活动命令
    /// 本人 id，撤销转审计留痕。
    static func revoke(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let id = args["commandId"] as? String,
              !id.isEmpty else {
            return .failure(.invalidParams(
                "commandId required"))
        }
        guard let cmd = BridgeOpsCommandStore
            .active(), cmd.commandId == id else {
            return .failure(BridgeToolError(
                code: "command_not_found",
                message: "no active ops command "
                    + "with id \(id)"))
        }
        let launches = BridgeOpsCommandStore
            .loadBook()?.appliedLaunches ?? 0
        BridgeOpsCommandStore.recordAudit(
            BridgeOpsCommandAudit(
                commandId: id,
                terminalState: "revoked",
                atMs: Library.epochMs(),
                appliedLaunches: launches))
        BridgeOpsCommandStore.clearActive()
        DiagLog.shared.log(.info,
            "BRIDGEOPS revoked id=\(id) launches="
            + "\(launches)")
        return .success([
            "revoked": true,
            "commandId": id,
            "appliedLaunches": launches,
        ])
    }

    /// 状态回读（read 级）：活动命令清单（至多
    /// 一条）+ 最近终态；带 commandId 时附
    /// found 判定（活动/终态/皆无三态如实）。
    static func status(
        _ args: [String: Any]) -> [String: Any] {
        var payload = BridgeOpsCommandStore
            .statusDict()
        if let id = args["commandId"] as? String,
           !id.isEmpty {
            let activeId = BridgeOpsCommandStore
                .active()?.commandId
            let auditId = BridgeOpsCommandStore
                .loadAudit()?.commandId
            payload["queriedId"] = id
            payload["found"] = activeId == id
                ? "active"
                : (auditId == id ? "terminal"
                   : "none")
        }
        return payload
    }
}

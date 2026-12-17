// ── 桥运维命令（M3c）──
// 自 MomentBridgeOps.swift 按作用拆分迁出（只移不改）：
// BridgeOpsCommand / Book / Audit / CommandStore / CommandTools。

import Foundation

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
                + "\(launches) src=bridge-ops")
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

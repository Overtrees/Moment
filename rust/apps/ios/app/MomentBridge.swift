// ── MCP 桥协调器 + 设备身份（M1）──
// 设备身份 = Keychain P-256 密钥对（私钥不出
// Keychain），连接时对中继挑战签名；配对元数据
// （pairingId/能力位）同存 Keychain——凭据类数据
// 绝不进 UserDefaults/Diag/备份。协调器管状态机
// （开关/配对/连接/退避/吊销/OPS 禁用）、控制帧
// （挑战/心跳/在场）、JSON-RPC 入口与调用留痕。
// 桥只在前台在线：后台不假装可用，断开即离线
// 语义（方案 §3 纪律）。
import Foundation
import Combine
import Network
import Security
import UIKit
// ── 设备身份（Keychain） ──
final class BridgeIdentity {
    private let keyTag = Data(
        "com.canopies.moment.bridge.devicekey".utf8)
    private let service = "com.canopies.moment.bridge"
    // 设备私钥（P-256，永久驻 Keychain）。
    private func loadPrivateKey() -> SecKey? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassKey,
            kSecAttrApplicationTag as String: keyTag,
            kSecReturnRef as String: true,
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(
            query as CFDictionary, &item) == errSecSuccess,
            let item else { return nil }
        return (item as! SecKey)
    }
    private func createPrivateKey() -> SecKey? {
        let attrs: [String: Any] = [
            kSecAttrKeyType as String:
                kSecAttrKeyTypeECSECPrimeRandom,
            kSecAttrKeySizeInBits as String: 256,
            kSecPrivateKeyAttrs as String: [
                kSecAttrIsPermanent as String: true,
                kSecAttrApplicationTag as String: keyTag,
                kSecAttrAccessible as String:
                    kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
            ],
        ]
        var error: Unmanaged<CFError>?
        return SecKeyCreateRandomKey(
            attrs as CFDictionary, &error)
    }
    func privateKey() -> SecKey? {
        loadPrivateKey() ?? createPrivateKey()
    }
    /// 公钥原始表示（65 字节 X9.63 未压缩点）。
    func publicKeyRaw() -> Data? {
        guard let priv = privateKey(),
              let pub = SecKeyCopyPublicKey(priv)
        else { return nil }
        var error: Unmanaged<CFError>?
        return SecKeyCopyExternalRepresentation(
            pub, &error) as Data?
    }
    /// 设备指纹 = sha256(公钥原始表示) 前 16 hex
    /// 大写、四位分组（与中继侧同算式，配对核对面）。
    func fingerprint() -> String? {
        guard let raw = publicKeyRaw() else { return nil }
        let hex = BridgeHash.sha256Hex(raw).uppercased()
        let head = String(hex.prefix(16))
        var out = ""
        for (i, ch) in head.enumerated() {
            if i > 0 && i % 4 == 0 { out += " " }
            out.append(ch)
        }
        return out
    }
    /// ECDSA P-256/SHA-256 签名（X9.62 DER 编码，
    /// 中继侧转 raw 后以 WebCrypto 验签）。
    func sign(_ data: Data) -> Data? {
        guard let priv = privateKey() else { return nil }
        var error: Unmanaged<CFError>?
        return SecKeyCreateSignature(
            priv, .ecdsaSignatureMessageX962SHA256,
            data as CFData, &error) as Data?
    }
    func deleteDeviceKey() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassKey,
            kSecAttrApplicationTag as String: keyTag,
        ]
        SecItemDelete(query as CFDictionary)
    }
    // 配对元数据（Keychain 泛型密码项）。
    private func kcSet(_ account: String, _ value: String) {
        let base: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        SecItemDelete(base as CFDictionary)
        var add = base
        add[kSecValueData as String] = Data(value.utf8)
        add[kSecAttrAccessible as String] =
            kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(add as CFDictionary, nil)
    }
    private func kcGet(_ account: String) -> String? {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(
            query as CFDictionary, &item) == errSecSuccess,
            let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
    private func kcDelete(_ account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        SecItemDelete(query as CFDictionary)
    }
    var pairingId: String? {
        get { kcGet("pairingId") }
        set {
            if let newValue { kcSet("pairingId", newValue) }
            else { kcDelete("pairingId") }
        }
    }
    var scopes: [String] {
        get {
            (kcGet("scopes") ?? "")
                .split(separator: ",")
                .map { String($0) }
                .filter { !$0.isEmpty }
        }
        set { kcSet("scopes", newValue.joined(separator: ",")) }
    }
    // 待配对会话落盘（配对状态根治，定案
    // fix_bridge_pairing_state.md）：pid 与过期时刻
    // 同存 Keychain——配对流程大部分时间用户在
    // App 外（浏览器确认 + 凭据录入），App 被挂起
    // 甚至杀死后冷启必须能凭落盘记录向中继校准，
    // 只存内存等于把收敛押在前台轮询单点上。
    var pendingPairingId: String? {
        get { kcGet("pendingPairingId") }
        set {
            if let newValue {
                kcSet("pendingPairingId", newValue)
            } else { kcDelete("pendingPairingId") }
        }
    }
    var pendingExpiresAtMs: Int64 {
        get { Int64(kcGet("pendingExpiresAtMs") ?? "") ?? 0 }
        set { kcSet("pendingExpiresAtMs", String(newValue)) }
    }
    func clearPendingPairing() {
        kcDelete("pendingPairingId")
        kcDelete("pendingExpiresAtMs")
    }
    // 会话恢复令牌（fix_bridge_reconnect_flow
    // R1）：welcome 下发、与设备私钥同级落
    // Keychain（AfterFirstUnlockThisDeviceOnly，
    // kcSet 统一口径）；中继只存其 sha256。每次
    // 成功恢复即轮换，本地恒存最新一枚；过期判
    // 定只作「不发恢复帧」的本地预检，中继侧校
    // 验为准（未命中无感回退全量挑战）。
    var resumeToken: String? {
        get { kcGet("resumeToken") }
        set {
            if let newValue { kcSet("resumeToken", newValue) }
            else { kcDelete("resumeToken") }
        }
    }
    var resumeExpMs: Int64 {
        get { Int64(kcGet("resumeExpMs") ?? "") ?? 0 }
        set { kcSet("resumeExpMs", String(newValue)) }
    }
    func clearResumeToken() {
        kcDelete("resumeToken")
        kcDelete("resumeExpMs")
    }
    func clearPairing() {
        kcDelete("pairingId")
        kcDelete("scopes")
        kcDelete("pairedAtMs")
        clearPendingPairing()
        // 吊销/解配对同步清令牌：已下发令牌在中继
        // 侧随吊销清哈希，本地副本一并清零，不留
        // 「解配对后仍持活凭据」的尾巴。
        clearResumeToken()
    }
}
// ── 协调器 ──
struct BridgePairingSession: Equatable {
    var id: String
    var fingerprint: String
    var expiresAtMs: Int64
}
struct BridgeCallRecord: Identifiable {
    var id = UUID()
    var tool: String
    var code: String
    var ms: Int
    var atMs: Int64
    /// 来源面（状态优先批）：ai / plugin:<名>，
    /// 存量记录无此字段时默认 ai 兼容。
    var source: String = "ai"
}
/// 吊销回执三态（桥呈现小批 ①，定案
/// fix_bridge_presentation_trio.md）：pending =
/// 吊销请求已发、待中继回执；confirmed = 中继
/// 回 200 且 body state=revoked；unconfirmed =
/// 未确认（含非 200/传输错误/body 不符，以及
/// 无 pid/签名失败无请求可发的 skipped 情形）。
enum BridgeRevokeOutcome {
    case pending, confirmed, unconfirmed
}
final class BridgeCoordinator: ObservableObject {
    static let shared = BridgeCoordinator()
    @Published private(set) var linkState: String = "off"
    @Published var enabled: Bool = false
    @Published var pendingPairing:
        BridgePairingSession?
    @Published var scopes: [String] = []
    /// 中继回带的配对授权上限（welcome scopes）：
    /// 原地补授/收回只动本地期望集，有效集 =
    /// 期望 ∩ 上限，不换密钥（2026-12-26 裁定）。
    private(set) var relayScopes: [String] = []
    func updateScopes(_ desired: [String]) {
        identity.scopes = desired
        scopes = relayScopes.isEmpty ? desired
            : desired.filter {
                relayScopes.contains($0) }
        DiagLog.shared.log(.info,
            "BRIDGE scopes_update desired="
            + desired.joined(separator: ",")
            + " effective="
            + scopes.joined(separator: ",")
            + " src=bridge-settings")
    }
    /// 吊销回执（桥呈现小批 ①）：本次吊销动作的
    /// 中继确认结果，进程内状态、不落盘——重启
    /// 后不陈列旧回执。写点单点 =
    /// disconnectAndRevoke 的收口段；清除点 =
    /// beginPairing 起新一轮 / finishPairing
    /// 成功时置 nil，别处零写。
    @Published var revokeOutcome:
        BridgeRevokeOutcome?
    /// 配对确认回执的客户端密钥（配对 App 内确
    /// 认批）：确认成功后中继一次性回带，仅存进
    /// 程内内存供设置页展示一次——永不落盘
    /// （Keychain/UserDefaults/文件零写）、永不
    /// 入 Diag。写点单点 = confirmPairing 成功
    /// 支；清除点 = dismissClientKey（用户点
    /// 「我已保存」）/ disconnectAndRevoke，别处
    /// 零写。
    @Published var oneTimeClientKey:
        String?
    /// App 内确认在途标记与失败码（同批）：失
    /// 败码为中继 error token 原文，呈现层映射
    /// 文案；起新一轮/取消时清，确认成功随会话
    /// 收敛自然失效。
    @Published var pairConfirming = false
    @Published var pairConfirmError:
        String?
    /// 配对发起失败呈现态（2026-12-26 配对链
    /// 排查）：pair/start 非 200 或身份不可用
    /// 时置真，设置页未配对卡显失败行可重试；
    /// 起新一轮/取消/配对成功清。旧形态失败
    /// 静默回未配对，用户无从判读。
    @Published var pairStartFailed = false
    /// 最近一次状态迁移的 reason（桥呈现小批
    /// ③）：setState 唯一迁移点内留存（每次调用
    /// 都更新，同态重复进入亦取最近一次），呈现
    /// 层经 stateReasonKey 映射取用，不另设第二
    /// 状态源。
    @Published private(set) var lastStateReason: String = ""
    @Published var recentCalls:
        [BridgeCallRecord] = []
    /// 档3 指令队列计数（中继 queue_status 控制
    /// 帧真源，扩展页呈现；nil=本会话未收到）。
    @Published var queueStatus:
        (pending: Int, done: Int, failed: Int,
         expired: Int)?
    /// 队列计数截至时刻（新鲜度三件套）。
    @Published var queueStatusAt: Date?
    /// 状态迁移时刻 + 最近 pong（相对时间呈现）。
    @Published var stateChangedAt = Date()
    @Published var lastPongAtPub: Date?
    /// 本进程启动会话 id（每次冷启新生成）与中继
    /// 授予的连接会话 id（welcome 回带）。
    let bootSessionId = UUID().uuidString
    var appSessionId: String = ""
    private(set) var opsDisabled = false
    var started = false
    weak var library: Library?
    let identity = BridgeIdentity()
    let transport = BridgeWssTransport()
    private var backoffAttempt = 0
    private var reconnectWork: DispatchWorkItem?
    private var heartbeatTimer: Timer?
    var pollTimer: Timer?
    private var lastPongAt = Date()
    // 稳定性量测与探活（fix_bridge_stability）：
    // sessionUpAt 记本次 connected 的起点，断开时
    // 打 session down 带时长；probeToken 使每次探
    // 活自带令牌，新连接/新探活使旧探活结论失效；
    // pathMonitor 盯网络路径签名（接口集 + 可达）。
    var sessionUpAt: Date?
    // 切后台时刻（回前台时与 sessionUpAt 在位与否
    // 拼成驻留成对量测行 BRIDGE bg return，见
    // observeScene；impl_bridge_live_keepalive）。
    private var backgroundAt: Date?
    private var probeToken: UUID?
    private var probeWork: DispatchWorkItem?
    private var probePongBaseline: Date?
    private var pathMonitor: NWPathMonitor?
    private var pathSignature = ""
    // 会话恢复在飞标记（R1）：本连接已发 resume
    // 帧待中继裁决——其间到达的 challenge 先持留
    // 不答（中继帧序有序：命中回 welcome、未命中
    // 回 resume_rejected 后再答持留的 challenge，
    // 全量回退零额外往返）。heldChallengeNonce
    // 只存最近一枚。
    private var resumeInFlight = false
    private var heldChallengeNonce: String?
    var isPaired: Bool { identity.pairingId != nil }
    /// 当前配对 id（M3c 运维命令签发面记账用：
    /// 命令信封记签发 pairing，状态回读同源）。
    var pairingId: String? { identity.pairingId }
    var deviceFingerprint: String? { identity.fingerprint() }
    /// 分发器形态：安全模式 = 受限（可用集见
    /// BridgeDispatcher.safeLimitedTools），
    /// 正常 = 完整工具集（M1 只读 + M2 写面）。
    var dispatcherForm: String {
        (library?.bootIsSafe ?? false) ? "limited" : "full"
    }
    var linkStateKey: String {
        switch linkState {
        case "connected": return "bridge.state_connected"
        case "connecting": return "bridge.state_connecting"
        case "backoff": return "bridge.state_backoff"
        case "pairing": return "bridge.state_pairing"
        case "unpaired": return "bridge.state_unpaired"
        case "revoked": return "bridge.state_revoked"
        case "opsDisabled": return "bridge.state_ops_disabled"
        default: return "bridge.state_off"
        }
    }
    /// 规范 scope 集单点（桥呈现小批 ②）：顺序
    /// 即呈现顺序；与分发器能力门的检查名集同
    /// 名同集（MomentBridgeTools 侧 contains 判
    /// 定），改集须两处同改。
    static let scopeUniverse = ["read", "write", "ops", "ui"]
    /// 未授 scope 派生单点（桥呈现小批 ②）：设
    /// 置页只渲染本派生，不在 View 内做集合运
    /// 算。scopes 空集是「未回带授权」的未知态，
    /// 语义独立于「全未授」，呈现由设置页分开
    /// 处理（空集不显未授行）。
    var ungrantedScopes: [String] {
        Self.scopeUniverse.filter {
            !scopes.contains($0)
        }
    }
    /// 断开原因呈现映射单点（桥呈现小批 ③）：
    /// 仅 linkState ∈ {backoff, connecting} 且
    /// reason 非空时映射——已连接等状态返 nil，
    /// 在已连接时显断开原因只是粉饰性噪音。未
    /// 知 token 归 unknown 兜底，不露原始
    /// token、不臆测细分。
    var stateReasonKey: String? {
        guard linkState == "backoff"
                || linkState == "connecting",
              !lastStateReason.isEmpty
        else { return nil }
        switch lastStateReason {
        case "receive_error", "send_error":
            return "bridge.reason_network"
        case "heartbeat_timeout", "probe_timeout":
            return "bridge.reason_timeout"
        default:
            return "bridge.reason_unknown"
        }
    }
    func setState(_ s: String, reason: String) {
        let from = linkState
        linkState = s
        // reason 留存单点（桥呈现小批 ③）：每次
        // 迁移调用都更新，呈现恒取最近一次。
        lastStateReason = reason
        if from != s {
            stateChangedAt = Date()
            // 终局态计数清零：断开/未配对/关桥后
            // 队列计数不再冒充当前值。
            if ["off", "unpaired", "revoked"]
                .contains(s) {
                queueStatus = nil
                queueStatusAt = nil
            }
            DiagLog.shared.log(.info,
                "BRIDGE state \(from)->\(s) reason=\(reason)")
            // 桥实况会话终局收口（fix_live_activity
            // _scheduling）：终局态（关桥/未配对/吊
            // 销/OPS 禁用）迁移即通知调度壳层即刻
            // 收口在位活动；连接态族迁移一律不碰
            // 实况——起落只归实际调用（分发器/引
            // 擎工作钩子），连接、心跳、重连不启
            // 动不续命（旧 syncBridgeLive 连接态收
            // 敛整组退役）。
            if s == "off" || s == "unpaired"
                || s == "revoked"
                || s == "opsDisabled" {
                MomentLiveOps.shared.bridgeSessionEnded()
            }
        }
    }
    /// 桥实况呈现短记（设备指纹首尾组，供锁屏面
    /// 区分配对轮次；只放公开寻址信息）：调度壳
    /// 层起条时由工作钩子调用方经此取用——呈现定
    /// 格随首个实际调用走，不再有连接态定格面。
    var bridgeLiveDetail: String {
        guard let fp = deviceFingerprint else {
            return ""
        }
        let groups = fp.split(separator: " ")
        guard let first = groups.first,
              let last = groups.last else { return "" }
        return "\(first)…\(last)"
    }
    // ── 启动与开关 ──
    func start(library: Library) {
        guard !started else { return }
        started = true
        self.library = library
        // 桥实况启动清扫（fix_live_activity_
        // scheduling）：活动不随进程消亡，上个进
        // 程遗留的桥实况在本进程调度在管集恒空、
        // 现存皆遗留——start 单点全清，常驻存量
        // 首启即灭。置于 opsDisabled 早退路之
        // 前：清扫不依赖桥功能可用性。
        MomentLiveOps.shared
            .sweepBridgeActivitiesAtLaunch()
        enabled = UserDefaults.standard.bool(
            forKey: "bridgeEnabled")
        scopes = identity.scopes
        opsDisabled = OpsDirectives.cached()
            .isDisabled(OpsStep.bridge)
        DiagLog.shared.log(.info,
            "BRIDGE start enabled=\(enabled ? 1 : 0) "
            + "paired=\(isPaired ? 1 : 0) "
            + "opsDisabled=\(opsDisabled ? 1 : 0)")
        if opsDisabled {
            DiagLog.shared.log(.warn,
                "BRIDGE tools_rejected reason=ops_disabled src=bridge")
            setState("opsDisabled", reason: "ops")
            return
        }
        wireTransport()
        // 事件订阅源接线（阶段五）：memos 差分 +
        // 在席变更，产事件门在 hub 内（桥关/未配
        // 对不产）。
        BridgeEventHub.shared.attach(
            library: library, coordinator: self)
        observeScene()
        observePath()
        if !enabled {
            setState("off", reason: "start")
        } else if !isPaired {
            // 冷启恢复落盘待配对会话并校准：上个
            // 进程可能在用户于 App 外确认配对后被
            // 杀，收敛不能只靠当时的前台轮询。
            if restorePendingIfNeeded() != nil {
                setState("pairing", reason: "start")
                revalidatePairing()
            } else {
                setState("unpaired", reason: "start")
            }
        } else {
            connectNow(reason: "start")
        }
        // 场景 journal 续跑钩子一（M3a，
        // plan_bridge_m3.md §4.2）：新启动扫挂起
        // run，条件满足者自动续跑收尾段；引擎内
        // 自行等库就绪与条件判定，此处只触发。
        // opsDisabled 早退路在上文已 return——禁
        // 桥时场景面不在位，挂起 run 留待后续钩子。
        BridgeScenarioEngine.shared.resumePendingRuns(
            library: library, via: "boot")
    }
    func setEnabled(_ on: Bool) {
        UserDefaults.standard.set(on, forKey: "bridgeEnabled")
        enabled = on
        DiagLog.shared.log(.info,
            "BRIDGE enable set=\(on ? 1 : 0)")
        if opsDisabled {
            DiagLog.shared.log(.warn,
                "BRIDGE tools_rejected reason=ops_disabled src=bridge")
            setState("opsDisabled", reason: "toggle")
            return
        }
        if on {
            if isPaired {
                connectNow(reason: "toggle")
            } else if restorePendingIfNeeded() != nil {
                revalidatePairing()
            } else {
                setState("unpaired", reason: "toggle")
            }
        } else {
            cancelReconnect()
            stopHeartbeat()
            sessionUpAt = nil
            transport.close(suppressNotify: true)
            setState("off", reason: "toggle")
        }
    }
    // ── 连接管理 ──
    private func wireTransport() {
        transport.onText = { [weak self] text in
            self?.handleFrame(text)
        }
        transport.onSocketDown = { [weak self] reason in
            DispatchQueue.main.async {
                self?.handleSocketDown(reason: reason)
            }
        }
    }
    func connectNow(reason: String) {
        guard let pid = identity.pairingId else {
            setState("unpaired", reason: reason)
            return
        }
        cancelReconnect()
        invalidateProbe()
        // 用户可见触发（启动/回前台/路径恢复/开关/
        // 配对完成）开新一轮退避周期：旧实现计数只
        // 在 welcome 清零，前台手动重连失败后仍背
        // 着最高 30s 的旧档位，用户盯着界面干等。
        if reason != "backoff" { backoffAttempt = 0 }
        DiagLog.shared.log(.info,
            "BRIDGE connect reason=\(reason) "
            + "attempt=\(backoffAttempt)")
        setState("connecting", reason: reason)
        stateChangedAt = Date()
        // connecting 15s 看门狗：超时未 welcome
        // 转退避并可立即重连，不无限转圈。
        let watchdog = DispatchWorkItem { [weak self] in
            guard let self,
                  linkState == "connecting" else { return }
            DiagLog.shared.log(.warn,
                "BRIDGE connecting_watchdog src=bridge")
            handleSocketDown(reason: "connect_timeout")
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 15, execute: watchdog)
        resumeInFlight = false
        heldChallengeNonce = nil
        transport.connect(pairingId: pid)
        // 会话恢复（R1）：本地令牌未过期即连接后
        // 首帧呈递（URLSession 在连接建立前排队，
        // 帧序不乱）。无令牌/已过期则不发，照旧等
        // challenge 走全量签名路径。
        if let token = identity.resumeToken,
           identity.resumeExpMs > Library.epochMs() {
            let frame: [String: Any] = [
                "moment.control": "resume",
                "token": token,
            ]
            if let text = BridgeJSON.stringify(frame),
               transport.send(text) {
                resumeInFlight = true
            }
        }
    }
    private func handleSocketDown(reason: String) {
        stopHeartbeat()
        invalidateProbe()
        if let up = sessionUpAt {
            sessionUpAt = nil
            DiagLog.shared.log(.warn,
                "BRIDGE session down reason=\(reason) "
                + "dur=\(Int(Date().timeIntervalSince(up)))s src=bridge")
        }
        guard enabled, !opsDisabled, isPaired else {
            setState(enabled ? "unpaired" : "off",
                     reason: reason)
            return
        }
        backoffAttempt += 1
        setState("backoff", reason: reason)
        let base = min(30.0, pow(2.0, Double(backoffAttempt - 1)))
        let delay = base + Double.random(in: 0..<1)
        DiagLog.shared.log(.warn,
            "BRIDGE reconnect_scheduled attempt="
            + "\(backoffAttempt) delay=\(Int(delay))s")
        let work = DispatchWorkItem { [weak self] in
            self?.connectNow(reason: "backoff")
        }
        reconnectWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + delay, execute: work)
    }
    /// 硬重连单点（心跳超时/探活失败共用）：关当前
    /// 连接并立即走断开处置（其内排退避重连）。
    private func forceReconnect(reason: String) {
        stopHeartbeat()
        transport.close()
        handleSocketDown(reason: reason)
    }

    func cancelReconnect() {
        reconnectWork?.cancel()
        reconnectWork = nil
    }

    private func startHeartbeat() {
        stopHeartbeat()
        lastPongAt = Date()
        heartbeatTimer = Timer.scheduledTimer(
            withTimeInterval: 20, repeats: true) {
            [weak self] _ in
            guard let self else { return }
            if Date().timeIntervalSince(self.lastPongAt) > 50 {
                DiagLog.shared.log(.warn,
                    "BRIDGE error code=heartbeat_timeout "
                    + "where=transport")
                self.forceReconnect(
                    reason: "heartbeat_timeout")
                return
            }
            _ = self.transport.send(
                "{\"moment.control\":\"ping\"}")
        }
    }

    func stopHeartbeat() {
        heartbeatTimer?.invalidate()
        heartbeatTimer = nil
    }

    // ── 前台探活与路径看门狗（fix_bridge_stability）──
    //
    // 半死连接（挂起期底层链路已断、URLSession 却
    // 未报失败）下 isOpen 与 linkState 都停在旧值：
    // 旧前台钩子只看 isOpen 发 presence，永不重连，
    // 只能等心跳 50s 陈旧 + 20s  tick（最长 ~70s）
    // 才自愈，且该窗内中继侧 socket 在册、调用全
    // 部超时。探活把判定压到前台数秒：发一帧
    // ping，pong 到达即结案（见
    // finishProbeIfSatisfied），2s 仍无 pong 推
    // 进才判死硬重连。路径变化（Wi-Fi/蜂窝切
    // 换、断网恢复）同理：已连先探活、未连立即重
    // 连，不再干等 socket 自己报错。
    //
    // 续连修正（fix_bridge_reconnect_flow A2，
    // 针对稳定性批探活的三笔账）：① 入口加
    // connected 门——旧实现对 connecting 在飞连
    // 接同样探活，冷启 didBecomeActive 同触发，
    // 首连超窗（慢网/DO 冷唤醒 >5s）即误杀健康
    // 连接、平添一轮退避+全量握手；② 结论改事
    // 件驱动——旧实现判定 work 固定在 +5s 才跑
    // 一次，pong 提前到达也不能提前结案，死连接
    // 的假在线窗被这 5s 占满；③ 判定窗 5s→2s，
    // 与 ①② 合并后温启死亡发现 ≤2s，弱网误判
    // 代价仅一次无害重连。

    private func invalidateProbe() {
        probeToken = nil
        probeWork?.cancel()
        probeWork = nil
        probePongBaseline = nil
    }

    private func probeLiveness() {
        guard enabled, !opsDisabled, isPaired,
              linkState == "connected",
              transport.isOpen else { return }
        let token = UUID()
        probeToken = token
        probeWork?.cancel()
        probePongBaseline = lastPongAt
        _ = transport.send(
            "{\"moment.control\":\"ping\"}")
        let work = DispatchWorkItem { [weak self] in
            guard let self, self.probeToken == token
            else { return }
            self.probeToken = nil
            self.probePongBaseline = nil
            DiagLog.shared.log(.warn,
                "BRIDGE probe fail state="
                + "\(self.linkState)")
            self.forceReconnect(reason: "probe_timeout")
        }
        probeWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2, execute: work)
    }

    /// pong 到达即结案：探活基线之后 lastPongAt
    /// 有推进 = 连接活证，立即取消待判 work 并记
    /// probe ok（心跳 pong 同样算活证——它证明的
    /// 是同一条连接的往返）。无探活在飞时空转。
    private func finishProbeIfSatisfied() {
        guard probeToken != nil,
              let base = probePongBaseline,
              lastPongAt > base else { return }
        probeToken = nil
        probePongBaseline = nil
        probeWork?.cancel()
        probeWork = nil
        DiagLog.shared.log(.info, "BRIDGE probe ok")
    }

    private func observePath() {
        let monitor = NWPathMonitor()
        pathMonitor = monitor
        monitor.pathUpdateHandler = { [weak self] path in
            let sig = path.availableInterfaces
                .map { String(describing: $0.type) }
                .joined(separator: ",")
                + (path.status == .satisfied ? "|up" : "|down")
            let satisfied = path.status == .satisfied
            DispatchQueue.main.async {
                self?.handlePath(sig: sig,
                                 satisfied: satisfied)
            }
        }
        monitor.start(queue: DispatchQueue(
            label: "moment.bridge.path"))
    }

    private func handlePath(sig: String, satisfied: Bool) {
        let prev = pathSignature
        pathSignature = sig
        // 首报只建基线（启动流程自会连接）；未启用
        // /未配对不动作。
        guard !prev.isEmpty, prev != sig,
              enabled, !opsDisabled, isPaired else { return }
        DiagLog.shared.log(.info,
            "BRIDGE path changed sig=\(sig)")
        guard satisfied else { return }
        if transport.isOpen {
            probeLiveness()
        } else {
            connectNow(reason: "path")
        }
    }

    private func observeScene() {
        NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil, queue: .main) { [weak self] _ in
            // 实况后台组合点（权限批 §5.4）：有 active
            // 实况时申请宽限 + 续提 BGTask 调度（与
            // 下方 presence 发送相互独立、先行执行）。
            // 桥实况在位时 sessions 恒非空，宽限
            // 组合自动覆盖桥（见 MomentLiveOps 桥
            // 实况调度段注）；驻留量测的起表在此
            // 同点落。
            self?.backgroundAt = Date()
            MomentLiveOps.shared.appDidEnterBackground()
            guard let self, self.transport.isOpen else { return }
            _ = self.transport.send(
                "{\"moment.control\":\"presence\","
                + "\"state\":\"background\"}")
            DiagLog.shared.log(.info,
                "BRIDGE presence state=background")
        }
        NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            DiagLog.shared.log(.info,
                "BRIDGE presence state=foreground")
            // 驻留成对量测（impl_bridge_live_
            // keepalive）：驻留时长 × 回前台瞬间套接
            // 字是否已有 down 记录 × 实况是否在位。
            // socket=up 只陈述「驻留期间无 session
            // down 落账」，真伪由紧随的 probe ok/
            // fail 结案（半死连接在此显形）。
            if let bg = self.backgroundAt {
                self.backgroundAt = nil
                DiagLog.shared.log(.info,
                    "BRIDGE bg return dur="
                    + "\(Int(Date().timeIntervalSince(bg)))s"
                    + " socket="
                    + (self.sessionUpAt != nil
                       ? "up" : "down")
                    + " live="
                    + (MomentLiveOps.shared.bridgeLiveActive
                       ? "on" : "off"))
            }
            if self.transport.isOpen {
                _ = self.transport.send(
                    "{\"moment.control\":\"presence\","
                    + "\"state\":\"foreground\"}")
            } else if self.enabled, !self.opsDisabled {
                if self.isPaired {
                    self.connectNow(reason: "foreground")
                } else {
                    // 回前台校准：配对确认多发生在
                    // App 外（浏览器页），回来时按
                    // 中继事实收敛待配对会话。
                    self.revalidatePairing()
                }
            }
            // 回前台不碰桥实况（fix_live_activity_
            // scheduling）：实况起落只归实际调用，
            // 前台返回既不刷新也不续命；连通收敛
            // 本身仍走上方既有 presence/connectNow
            // 与 didBecomeActive 探活，不另起重连链。
        }
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil, queue: .main) { [weak self] _ in
            // 回到前台且 socket 名义在位：探活定生
            // 死（半死连接的唯一快速通道，见
            // probeLiveness 注；仅已连接态探活，
            // connecting 在飞连接不归它管）。
            guard let self, self.transport.isOpen
            else { return }
            self.probeLiveness()
        }
    }

    // ── 帧处理 ──

    private func handleFrame(_ text: String) {
        // 帧超限回码不静默丢（一期契约）：能从
        // 帧首取 id 时以同 id 小错误帧回代。
        if text.utf8.count > BridgeProto.maxFrameBytes {
            DiagLog.shared.log(.warn,
                "BRIDGE frame_too_large inbound bytes="
                + "\(text.utf8.count) src=bridge-frame")
            let head = String(text.prefix(4096))
            if let r = head.range(
                of: "\"id\"\\s*:\\s*\"([^\"]+)\"",
                options: .regularExpression) {
                let frag = String(head[r])
                if let q1 = frag.lastIndex(of: "\""),
                   let q0 = frag[..<q1]
                    .lastIndex(of: "\"") {
                    let fid = String(
                        frag[frag.index(after: q0)..<q1])
                    sendFrameError(id: fid)
                }
            }
            return
        }
        guard let obj = BridgeJSON.parseObject(text)
        else { return }
        DispatchQueue.main.async { [weak self] in
            self?.handleFrameOnMain(obj)
        }
    }

    private func sendFrameError(id: String) {
        let resp: [String: Any] = [
            "jsonrpc": "2.0", "id": id,
            "error": [
                "code": -32000,
                "message": "frame exceeds "
                    + "\(BridgeProto.maxFrameBytes) bytes",
                "data": ["code": "frame_too_large"],
            ],
        ]
        if let text = BridgeJSON.stringify(resp) {
            _ = transport.send(text)
        }
    }

    private func handleFrameOnMain(_ obj: [String: Any]) {
        if let control = obj["moment.control"] as? String {
            handleControl(control, obj)
            return
        }
        guard let method = obj["method"] as? String else {
            return // 响应/通知帧：M1 设备侧不消费
        }
        let id = obj["id"] ?? NSNull()
        if method == "tools/call" {
            let params = obj["params"] as? [String: Any] ?? [:]
            let name = params["name"] as? String ?? ""
            let args = params["arguments"]
                as? [String: Any] ?? [:]
            BridgeDispatcher.shared.dispatch(
                name: name, rawArgs: args,
                library: library, coordinator: self) {
                [weak self] result in
                let resp: [String: Any] = [
                    "jsonrpc": "2.0", "id": id,
                    "result": result,
                ]
                if let text = BridgeJSON.stringify(resp) {
                    if text.utf8.count
                        > BridgeProto.maxFrameBytes {
                        // 出帧超限不静默丢：同 id 小
                        // 错误帧回代 frame_too_large。
                        DiagLog.shared.log(.warn,
                            "BRIDGE frame_too_large "
                            + "outbound bytes="
                            + "\(text.utf8.count) "
                            + "src=bridge-frame")
                        if let fid = id as? String {
                            self?.sendFrameError(id: fid)
                        }
                    } else {
                        _ = self?.transport.send(text)
                    }
                }
            }
        } else if obj["id"] != nil {
            let resp: [String: Any] = [
                "jsonrpc": "2.0", "id": id,
                "error": [
                    "code": -32601,
                    "message": "method not found: \(method)",
                    "data": ["code": "unknown_tool"],
                ],
            ]
            if let text = BridgeJSON.stringify(resp) {
                _ = transport.send(text)
            }
        }
    }

    /// 挑战应答单点（直答与恢复回退补答共用）。
    private func answerChallenge(nonce: String) {
        guard let nonceData = Data(base64Encoded: nonce),
              let sig = identity.sign(nonceData) else {
            DiagLog.shared.log(.error,
                "BRIDGE error code=sign_failed "
                + "where=challenge")
            return
        }
        let resp: [String: Any] = [
            "moment.control": "challenge_response",
            "signature": sig.base64EncodedString(),
        ]
        if let text = BridgeJSON.stringify(resp) {
            _ = transport.send(text)
        }
    }

    private func handleControl(
        _ control: String, _ obj: [String: Any]) {
        switch control {
        case "challenge":
            // 恢复在飞时先持留不答：中继对 resume
            // 的裁决（welcome / resume_rejected）
            // 在同一 socket 上有序到达——命中则本
            // challenge 自然作废，未命中随即补答，
            // 回退不白付签名与往返（R1）。
            if resumeInFlight {
                heldChallengeNonce =
                    obj["nonce"] as? String
                return
            }
            if let nonce = obj["nonce"] as? String {
                answerChallenge(nonce: nonce)
            }
        case "resume_rejected":
            resumeInFlight = false
            DiagLog.shared.log(.info,
                "BRIDGE resume fallback src=bridge")
            if let nonce = heldChallengeNonce {
                heldChallengeNonce = nil
                answerChallenge(nonce: nonce)
            }
        case "welcome":
            let resumed = resumeInFlight
            resumeInFlight = false
            heldChallengeNonce = nil
            appSessionId = obj["appSessionId"] as? String ?? ""
            sessionUpAt = Date()
            // 恢复令牌落盘（全量/恢复两路 welcome
            // 均下发）：轮换新令牌覆盖旧枚，旧枚
            // 已在中继侧失效。resumeExpMs 以 JSON
            // 数字到达（NSNumber 口径读取）。
            if let token = obj["resumeToken"] as? String {
                identity.resumeToken = token
                if let exp = obj["resumeExpMs"]
                    as? NSNumber {
                    identity.resumeExpMs = exp.int64Value
                }
            }
            if resumed {
                DiagLog.shared.log(.info,
                    "BRIDGE resume ok")
            }
            if let granted = obj["scopes"] as? [String] {
                relayScopes = granted
                // 有效集 = 本地期望 ∩ 配对上限；
                // 本地未设期望（首连）认上限全集。
                let desired = identity.scopes
                if desired.isEmpty {
                    identity.scopes = granted
                    scopes = granted
                } else {
                    scopes = desired.filter {
                        granted.contains($0) }
                }
            }
            backoffAttempt = 0
            setState("connected", reason: "welcome")
            // 断线重连：离线期事件队列冲发中继环。
            BridgeEventHub.shared.flush()
            DiagLog.shared.log(.info,
                "BRIDGE session up appSession="
                + "\(appSessionId) scopes="
                + "\(scopes.joined(separator: ","))")
            startHeartbeat()
        case "queue_status":
            func n(_ k: String) -> Int {
                (obj[k] as? NSNumber)?.intValue ?? 0
            }
            queueStatus = (n("pending"), n("done"),
                           n("failed"), n("expired"))
            queueStatusAt = Date()
            DiagLog.shared.log(.info,
                "BRIDGE queue status pending="
                + "\(queueStatus?.pending ?? 0) done="
                + "\(queueStatus?.done ?? 0) failed="
                + "\(queueStatus?.failed ?? 0) "
                + "src=bridge-queue")
        case "pong":
            lastPongAt = Date()
            lastPongAtPub = lastPongAt
            finishProbeIfSatisfied()
        case "revoke-notice":
            identity.clearPairing()
            BridgeEventHub.shared.clearAll()
            scopes = []
            stopHeartbeat()
            transport.close(suppressNotify: true)
            DiagLog.shared.log(.warn,
                "BRIDGE revoked via=relay")
            setState("revoked", reason: "relay")
        default:
            break
        }
    }

}

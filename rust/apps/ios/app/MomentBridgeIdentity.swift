// ── 设备身份（Keychain，SZ216 自 MomentBridge 拆册）──
// 私钥不出 Keychain；配对元数据同存 Keychain，
// 凭据类数据绝不进 UserDefaults/Diag/备份。
import Foundation
import Security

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

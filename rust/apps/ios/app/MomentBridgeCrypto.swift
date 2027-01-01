// ── Moment 扩展端到端加密帧 + 工具级声明地基 ──
// 阶段三（裁定 A/C，docs/MCP-BRIDGE-UPGRADE.md）：
// 正文写四件 + notes_batch 强制加密帧，relay 只
// 见工具名与密文；读面同帧可选覆盖（旧客户端明
// 文读路不变，正文写明文一律 e2e_required 拒）。
//
// 帧形：arguments = {"_e2e": {"v":1, "epk":b64,
// "nonce":b64, "ct":b64}}，明文 = 真参数 JSON；
// 回包 content[0].text = {"_e2e":{v,nonce,ct}}，
// 明文 = 结果载荷 JSON（成功/工具错误同帧）。
// 密钥：客户端每调用生成临时 P-256 密钥对，与
// 设备 E2E 公钥 ECDH → HKDF-SHA256（salt =
// sha256(pairingId)，info = "moment-bridge-e2e-v1"）
// → AES-256-GCM；AAD = "moment-e2e-v1|<tool>|
// <pairingId>" 绑工具与配对，篡改/串帧必拒。
// 设备 E2E 密钥对与签名密钥分离（P256.KeyAgreement，
// 私钥 raw 存 Keychain、公钥经 pair/start 注册、
// confirm 回带与 bridge_status 公布）；吊销清私
// 钥。协议协商：bridge_status.e2eVersion=1 明示，
// 旧 App 无此键、旧客户端调正文写得 e2e_required，
// 互不假成功。

import Foundation
import CryptoKit
import Security

enum BridgeE2E {
    static let version = 1
    /// 强制加密帧工具集（正文写 + 批量）：明文
    /// 调用一律拒绝，不降级。
    static let requiredTools: Set<String> = [
        "notes_create",
        "editor_insert_block",
        "editor_update_block",
        "editor_set_block_type",
        "notes_batch",
        // 阶段五事件订阅：订阅参数含客户端公钥、
        // 事件载荷逐件封帧，明文订阅一律拒绝。
        "events_subscribe",
        "events_unsubscribe",
        // 标题/置顶写（2026-12-28 缺口补齐）：
        // 标题属正文面，同正文写强制加密帧。
        "notes_update_meta",
    ]

    private static let service =
        "com.canopies.moment.bridge"
    private static let account = "e2ePrivateKeyRaw"

    // ── 设备 E2E 密钥（Keychain 私钥 raw） ──

    private static func loadPrivateKey()
        -> P256.KeyAgreement.PrivateKey? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(
            query as CFDictionary, &item) == errSecSuccess,
            let data = item as? Data
        else { return nil }
        return try? P256.KeyAgreement.PrivateKey(
            rawRepresentation: data)
    }

    private static func privateKey()
        -> P256.KeyAgreement.PrivateKey? {
        if let k = loadPrivateKey() { return k }
        let k = P256.KeyAgreement.PrivateKey()
        let base: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        SecItemDelete(base as CFDictionary)
        var add = base
        add[kSecValueData as String] = k.rawRepresentation
        add[kSecAttrAccessible as String] =
            kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        guard SecItemAdd(add as CFDictionary, nil)
                == errSecSuccess else { return nil }
        return k
    }

    /// 设备 E2E 公钥（65 字节 X9.63）base64：
    /// pair/start 注册、bridge_status 公布单点。
    static func publicKeyB64() -> String? {
        privateKey()?.publicKey.x963Representation
            .base64EncodedString()
    }

    /// 吊销清 E2E 私钥（与签名密钥同收口）。
    static func deleteKey() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        SecItemDelete(query as CFDictionary)
    }

    // ── 会话密钥派生与帧编解码 ──

    /// 一次调用的加密会话：派生密钥 + AAD 绑定。
    struct Session {
        let key: SymmetricKey
        let aad: Data
    }

    private static func derive(
        epkRaw: Data, pairingId: String, tool: String
    ) -> Session? {
        guard let priv = privateKey(),
              let epk = try? P256.KeyAgreement
                .PublicKey(x963Representation: epkRaw),
              let shared = try? priv
                .sharedSecretFromKeyAgreement(with: epk)
        else { return nil }
        let salt = SHA256.hash(
            data: Data(pairingId.utf8))
        let key = shared.hkdfDerivedSymmetricKey(
            using: SHA256.self,
            salt: Data(salt),
            sharedInfo: Data(
                "moment-bridge-e2e-v1".utf8),
            outputByteCount: 32)
        return Session(
            key: key,
            aad: Data(
                "moment-e2e-v1|\(tool)|\(pairingId)"
                    .utf8))
    }

    /// 解帧：args 带 _e2e 时解密真参数并回会话
    /// （回包同会话加密）；无 _e2e 回 (nil, nil)
    /// 由调用方按 requiredTools 裁定；帧坏/篡改
    /// 回 e2e_decrypt_failed，绝不回退明文。
    static func open(
        args: [String: Any], tool: String,
        pairingId: String
    ) -> Result<(args: [String: Any],
                 session: Session)?, BridgeToolError> {
        guard let frame = args["_e2e"]
                as? [String: Any] else {
            return .success(nil)
        }
        let bad = BridgeToolError(
            code: "e2e_decrypt_failed",
            message: "encrypted frame rejected "
                + "(bad version/key/nonce/ciphertext)")
        guard (frame["v"] as? NSNumber)?.intValue
                == version,
              let epkB64 = frame["epk"] as? String,
              let epk = Data(base64Encoded: epkB64),
              let nonceB64 = frame["nonce"] as? String,
              let nonceData = Data(
                base64Encoded: nonceB64),
              nonceData.count == 12,
              let ctB64 = frame["ct"] as? String,
              let ct = Data(base64Encoded: ctB64),
              ct.count > 16,
              let session = derive(
                epkRaw: epk, pairingId: pairingId,
                tool: tool),
              let nonce = try? AES.GCM.Nonce(
                data: nonceData)
        else { return .failure(bad) }
        let sealed: AES.GCM.SealedBox
        do {
            sealed = try AES.GCM.SealedBox(
                nonce: nonce,
                ciphertext: ct.dropLast(16),
                tag: ct.suffix(16))
        } catch { return .failure(bad) }
        guard let plain = try? AES.GCM.open(
                sealed, using: session.key,
                authenticating: session.aad),
              let obj = try? JSONSerialization
                .jsonObject(with: plain)
                as? [String: Any]
        else { return .failure(bad) }
        return .success((args: obj, session: session))
    }

    /// 封帧：结果载荷 JSON → _e2e 帧字典（随机
    /// nonce；同会话密钥、AAD 同绑定）。
    static func seal(
        payload: [String: Any], session: Session
    ) -> [String: Any]? {
        guard let plain = BridgeCanonical.data(payload),
              let sealed = try? AES.GCM.seal(
                plain, using: session.key,
                authenticating: session.aad)
        else { return nil }
        var ct = Data(sealed.ciphertext)
        ct.append(sealed.tag)
        return ["_e2e": [
            "v": version,
            "nonce": Data(sealed.nonce)
                .base64EncodedString(),
            "ct": ct.base64EncodedString(),
        ] as [String: Any]]
    }
}

/// 工具级声明地基（裁定 C，阶段四插件宿主消费）：
/// 插件 manifest 逐工具声明，运行时有效集 =
/// 声明 ∩ 配对 scope 可调集 ∩ 清单，只收紧不放
/// 宽；测试专用工具永不入声明集。校验纯函数，
/// 安装确认页与分发器 declaredTools 门共用。
enum BridgeToolDeclaration {
    /// 中继执行四件（宿主 API 一期②）：App 本地
    /// 不可调（分发器回 unknown_tool），插件
    /// 声明集与 capabilities.tools 不虚报。
    static let relayExecutedTools: Set<String> = [
        "ops_get_sources", "events_poll",
        "queue_list", "queue_result",
    ]

    /// 宿主专属四件（2026-12-28）：AI 桥可
    /// 调、插件不可声明——防插件枚举全部插
    /// 件与他插件非密配置、防插件套娃运行他
    /// 插件（plugins_run）、防插件自装/自卸/
    /// 改他插件配置（plugins_manage）。
    /// plugins_run/plugins_manage 归 ops 集
    /// （分发器维护门），余两件 read。
    static let hostOnlyTools: Set<String> = [
        "plugins_list", "plugin_config_get",
        "plugins_run", "plugins_manage",
        // 直达界面操控四件同宿主专属：插件
        // 走 moment.ui 逐项声明门，不经直达
        // 工具绕声明（2026-12-30 裁定 A）。
        "ui_drive_tap", "ui_drive_scroll",
        "ui_drive_input", "ui_drive_compose",
        // 岛面样式自检宿主专属（诊断面）。
        "live_style_check",
    ]

    /// 某 scope 集下可调工具集（与分发器能力门
    /// 同口径：read 恒可调，write/ops 须授）。
    static func callableTools(
        scopes: [String]) -> Set<String> {
        BridgeProto.toolNames.filter { name in
            if BridgeDispatcher.bridgeTestTools
                .contains(name) { return false }
            if relayExecutedTools.contains(name)
                || hostOnlyTools.contains(name) {
                return false
            }
            if BridgeDispatcher.writeScopeTools
                .contains(name) {
                return scopes.contains("write")
            }
            if BridgeDispatcher.opsScopeTools
                .contains(name)
                || BridgeDispatcher.diagOpsTools
                    .contains(name)
                || BridgeDispatcher.uiTestScopeTools
                    .contains(name) {
                return scopes.contains("ops")
            }
            // 查看层 read 门（2026-12-26 裁定）：
            // 未配对/未授 read 不可跑只读工具，
            // 与配对授权上限一致。
            return scopes.contains("read")
        }.reduce(into: Set<String>()) { $0.insert($1) }
    }

    /// 声明所需 scope 集（有序 read/write/ops）：
    /// 安装确认页明示与配对授权关系用。
    static func requiredScopes(
        declared: [String]) -> [String] {
        var out = ["read"]
        if declared.contains(where: {
            BridgeDispatcher.writeScopeTools
                .contains($0) }) { out.append("write") }
        if declared.contains(where: {
            BridgeDispatcher.opsScopeTools
                .contains($0)
                || BridgeDispatcher.diagOpsTools
                    .contains($0)
                || BridgeDispatcher.uiTestScopeTools
                    .contains($0) }) {
            out.append("ops")
        }
        return out
    }

    /// 声明校验（2026-12-26 裁定：插件权限统一
    /// 跟随配对页，首次配对候选权限即上限）：
    /// 未知工具/测试专用逐项点名拒绝；声明
    /// write/ops 不因插件身份钳只读、不在安装
    /// 时因当前未授拒绝——有效集 = 声明 ∩ 配对
    /// 授权，未授部分运行时经 scope 门拒绝，
    /// 配对授后即生效。
    static func validate(
        declared: [String], scopes: [String]
    ) -> Result<Set<String>, BridgeToolError> {
        let callable = callableTools(scopes: scopes)
        for name in declared {
            if !BridgeProto.toolNames.contains(name) {
                return .failure(.invalidParams(
                    "declared tool not in manifest: "
                    + name))
            }
            if BridgeDispatcher.bridgeTestTools
                .contains(name) {
                return .failure(BridgeToolError(
                    code: "scope_denied",
                    message: "test-only tool cannot "
                        + "be declared: \(name)"))
            }
            if relayExecutedTools.contains(name) {
                return .failure(BridgeToolError(
                    code: "scope_denied",
                    message: "relay-executed tool "
                        + "cannot be declared: "
                        + name))
            }
            if hostOnlyTools.contains(name) {
                return .failure(BridgeToolError(
                    code: "scope_denied",
                    message: "host-only tool "
                        + "cannot be declared: "
                        + name))
            }
        }
        return .success(
            Set(declared).intersection(callable))
    }
}

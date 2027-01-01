// ── MCP 桥协调器·配对段（自 MomentBridge.swift 拆分）──
// BridgeCoordinator 的 extension：配对 URL/挂起恢复/轮询/确认/吊销/调用留痕/HTTP 小工具。
// 行为等价、只移不改；本段跨文件访问所需的访问级放宽逐处登记于拆分报告（F 道总账）。

import Foundation
import Combine
import Network
import Security
import UIKit

extension BridgeCoordinator {
    // ── 配对 ──

    func pairingURL() -> URL? {
        guard let p = pendingPairing else { return nil }
        var comps = URLComponents(string: BridgeProto.relayBase + "/pair")
        comps?.queryItems = [
            URLQueryItem(name: "pid", value: p.id),
            URLQueryItem(name: "fp", value: p.fingerprint),
        ]
        return comps?.url
    }

    // 待配对会话的落盘/恢复/清除三件套：会话身份
    // 在整个配对流程内稳定，进程死亡、切后台、
    // 本地过期都不得让它凭空消失或被换新。
    private func persistPending(
        _ session: BridgePairingSession) {
        identity.pendingPairingId = session.id
        identity.pendingExpiresAtMs = session.expiresAtMs
    }

    @discardableResult
    func restorePendingIfNeeded()
        -> BridgePairingSession? {
        if let p = pendingPairing { return p }
        guard let pid = identity.pendingPairingId,
              let fp = identity.fingerprint()
        else { return nil }
        let session = BridgePairingSession(
            id: pid, fingerprint: fp,
            expiresAtMs: identity.pendingExpiresAtMs)
        pendingPairing = session
        return session
    }

    private func dropPending() {
        pollTimer?.invalidate()
        pendingPairing = nil
        identity.clearPendingPairing()
    }

    func beginPairing() {
        // 起新一轮配对：上轮吊销回执清除（桥呈
        // 现小批 ① 清除点之一），不陈列旧回执。
        revokeOutcome = nil
        pairConfirmError = nil
        pairStartFailed = false
        if !enabled { setEnabled(true) }
        guard !opsDisabled else { return }
        // 已配对不得被开始动作冲掉：旧实现无条件
        // 新铸 pid，用户见「未配对」再点一次即把
        // 中继已 paired、密钥已注册的旧 pid 孤儿化。
        if isPaired {
            connectNow(reason: "begin_guard")
            return
        }
        // 已有待配对会话则复用同一 pid：未过期续
        // 轮询，已过期先校准定夺（中继可能已
        // paired，本地时钟无权判死）。
        if let p = restorePendingIfNeeded() {
            if Library.epochMs() <= p.expiresAtMs {
                setState("pairing", reason: "begin_resume")
                startPairingPoll()
            } else {
                setState("pairing", reason: "begin_recheck")
            }
            revalidatePairing()
            return
        }
        guard let pub = identity.publicKeyRaw(),
              let fp = identity.fingerprint() else {
            DiagLog.shared.log(.error,
                "BRIDGE error code=identity_unavailable "
                + "where=pairing")
            pairStartFailed = true
            return
        }
        let pid = UUID().uuidString
        let session = BridgePairingSession(
            id: pid, fingerprint: fp,
            expiresAtMs: Library.epochMs() + 600_000)
        pendingPairing = session
        persistPending(session)
        setState("pairing", reason: "begin")
        DiagLog.shared.log(.info,
            "BRIDGE pairing_started fp=\(fp)")
        let body: [String: Any] = [
            "pairingId": pid,
            "pubKeyB64": pub.base64EncodedString(),
            "fingerprint": fp,
            "label": "Moment iOS",
            "scopes": ["read"],
            // 设备 E2E 公钥随配对注册（阶段三）：
            // 中继存公钥、confirm 回带客户端，
            // 私钥不出 Keychain。
            "e2ePubKeyB64":
                BridgeE2E.publicKeyB64() ?? "",
        ]
        httpJSON(method: "POST", path: "/pair/start",
                 body: body) { [weak self] status, _ in
            guard let self else { return }
            if status != 200 {
                DiagLog.shared.log(.error,
                    "BRIDGE error code=pair_start_failed "
                    + "where=relay http=\(status)")
                self.dropPending()
                self.pairStartFailed = true
                self.setState("unpaired",
                              reason: "pair_start_failed")
                return
            }
            self.startPairingPoll()
        }
    }

    /// 状态校准单点（启动/回前台/开启开关/设置页
    /// 出现时调用）：未配对但有待配对会话时向中继
    /// 查一次并按中继事实收敛——收敛不再押在配对
    /// 当时的前台轮询窗口上。
    func revalidatePairing() {
        guard started, enabled, !opsDisabled,
              !isPaired,
              let p = restorePendingIfNeeded()
        else { return }
        DiagLog.shared.log(.info, "BRIDGE revalidate")
        queryPairingStatus(p)
        startPairingPoll()
    }

    private func startPairingPoll() {
        pollTimer?.invalidate()
        pollTimer = Timer.scheduledTimer(
            withTimeInterval: 2.5, repeats: true) {
            [weak self] _ in
            guard let self,
                  let p = self.pendingPairing else {
                self?.pollTimer?.invalidate()
                return
            }
            self.queryPairingStatus(p)
        }
    }

    /// 向中继查一次待配对会话并按中继事实处置
    /// （轮询与校准共用）：先问中继再谈过期——
    /// 中继对 pending 的过期在 status 读取时自行
    /// 翻转回 expired、对 paired 不设过期，本地
    /// 时钟抢先判定曾把已成功的配对误杀。
    private func queryPairingStatus(
        _ p: BridgePairingSession) {
        httpJSON(method: "GET",
                 path: "/pair/status?pid=" + p.id,
                 body: nil) { [weak self] status, obj in
            guard let self else { return }
            // 会话已被清除/替换则弃答。
            guard self.pendingPairing?.id == p.id
            else { return }
            guard status == 200,
                  let state = obj?["state"] as? String
            else {
                if status == 404 {
                    self.dropPending()
                    self.setState("unpaired",
                                  reason: "pair_unknown")
                } else if Library.epochMs()
                            > p.expiresAtMs {
                    // 无答复且本地已过期：只停轮询、
                    // 内存会话放下，落盘记录保留待
                    // 下次校准定夺（不凭本地时钟判死）。
                    self.pollTimer?.invalidate()
                    self.pendingPairing = nil
                    DiagLog.shared.log(.warn,
                        "BRIDGE pairing_expired")
                    self.setState("unpaired",
                                  reason: "expired")
                }
                return
            }
            switch state {
            case "paired":
                // status 缺 scopes 字段时不虚构
                // read（桥呈现小批 ② 源头兜底改
                // 判，主线已批准）：落空集如实呈
                // 现，连接建立后 welcome 以中继实
                // 授覆盖；分发器能力门以 contains
                // 判定，空集天然全闭（fail-
                // closed）。
                let granted = obj?["scopes"]
                    as? [String] ?? []
                self.finishPairing(granted: granted)
            case "expired", "revoked", "unknown":
                self.dropPending()
                self.setState("unpaired",
                              reason: "pair_\(state)")
            default:
                break // pending：继续轮询
            }
        }
    }

    private func finishPairing(granted: [String]) {
        guard let p = pendingPairing else { return }
        dropPending()
        // 配对成功：吊销回执清除（桥呈现小批 ①
        // 清除点之二）。
        revokeOutcome = nil
        pairStartFailed = false
        identity.pairingId = p.id
        identity.scopes = granted
        scopes = granted
        DiagLog.shared.log(.info,
            "BRIDGE paired scopes="
            + "\(granted.joined(separator: ","))")
        connectNow(reason: "paired")
    }

    func cancelPairing() {
        dropPending()
        pairConfirmError = nil
        pairStartFailed = false
        DiagLog.shared.log(.info, "BRIDGE pairing_cancelled")
        setState(enabled ? "unpaired" : "off",
                 reason: "pair_cancel")
    }

    /// App 内确认配对（配对 App 内确认批，去
    /// Safari 跳转）：机主在设置页勾选 scopes 后
    /// 点确认，本机以待配对会话的 pid + 指纹直
    /// 调中继 JSON confirm 通道（与旧网页表单通
    /// 道同入 DO pair-confirm 单点、同校验：指
    /// 纹须与 pairStart 记录一致、state 须
    /// pending、过期即拒）。成功回带的
    /// clientKey 只存进程内内存展示一次（见
    /// oneTimeClientKey 声明注），Diag 只记
    /// scopes、永不记密钥本体。配对状态收敛仍
    /// 走 queryPairingStatus 单点（轮询同路），
    /// 本函数不自设第二收敛路径。
    func confirmPairing(scopes selected: [String]) {
        guard let p = pendingPairing,
              !pairConfirming else { return }
        pairConfirming = true
        pairConfirmError = nil
        var granted = ["read"]
        if selected.contains("write") {
            granted.append("write")
        }
        if selected.contains("ops") {
            granted.append("ops")
        }
        // 第四层界面操控（uiDrive）：独立勾
        // 选才授，默认不勾、注销重配算首次。
        if selected.contains("ui") {
            granted.append("ui")
        }
        // 通知独立勾选（与点触同级）：默认不勾，
        // 插件声明 notify 且勾选才可发。
        if selected.contains("notify") {
            granted.append("notify")
        }
        let body: [String: Any] = [
            "pairingId": p.id,
            "fingerprint": p.fingerprint,
            "scopes": granted,
        ]
        httpJSON(method: "POST", path: "/pair/confirm",
                 body: body) { [weak self] status, obj in
            guard let self else { return }
            self.pairConfirming = false
            // 会话已被清除/替换则弃答（与状态查
            // 询同纪律）。
            guard self.pendingPairing?.id == p.id
            else { return }
            if status == 200,
               let key = obj?["clientKey"] as? String,
               !key.isEmpty {
                self.oneTimeClientKey = key
                let grantedNow = obj?["scopes"]
                    as? [String] ?? granted
                DiagLog.shared.log(.info,
                    "BRIDGE pairing_confirmed scopes="
                    + grantedNow.joined(
                        separator: ","))
                self.queryPairingStatus(p)
                return
            }
            let code = obj?["error"] as? String
                ?? "http_\(status)"
            DiagLog.shared.log(.error,
                "BRIDGE error code=pair_confirm_failed "
                + "where=relay http=\(status) "
                + "err=\(code)")
            switch code {
            case "expired":
                self.dropPending()
                self.setState("unpaired",
                              reason: "pair_expired")
            case "already_paired":
                // 中继已 paired（可能经另一设备确
                // 认）：按中继事实收敛。
                self.queryPairingStatus(p)
            default:
                self.pairConfirmError = code
            }
        }
    }

    /// 密钥卡关闭（用户点「我已保存」）：进程内
    /// 密钥即清，此后无任何面可再显示。
    func dismissClientKey() {
        guard oneTimeClientKey != nil else { return }
        oneTimeClientKey = nil
        DiagLog.shared.log(.info,
            "BRIDGE client_key_dismissed")
    }

    /// 断开并吊销：本地先行（删配对记录与设备密
    /// 钥），中继吊销尽力而为（设备签名授权）。
    /// 回执收口（桥呈现小批 ①）：吊销请求的回执
    /// 在此单点判定并留痕——回主队列后，200 且
    /// body state=revoked 为 confirmed，其余
    /// （非 200/传输错误/body 不符）为
    /// unconfirmed；无 pid 或签名失败（无请求可
    /// 发）直接 unconfirmed 并记 skipped。回执
    /// 纯属事后可见性：本地清除不等回执、无等
    /// 待无重试，安全姿态与旧实现一字不变。
    /// 吊销本地收口单点（宿主 API 一期⑨）：
    /// App 主动吊销与中继 revoke-notice 双
    /// 路径同走此点——事件订阅、密钥卡、心
    /// 跳/重连/传输、配对记录（含恢复令牌）、
    /// 设备签名钥、E2E 私钥、scope/会话全
    /// 清，不再双路径不一致（旧中继路径漏
    /// 删设备钥/E2E 钥）。状态词由调用方按
    /// 路径置（unpaired/off vs revoked）。
    func revokeLocalCleanup() {
        BridgeEventHub.shared.clearAll()
        oneTimeClientKey = nil
        stopHeartbeat()
        cancelReconnect()
        sessionUpAt = nil
        transport.close(suppressNotify: true)
        identity.clearPairing()
        identity.deleteDeviceKey()
        BridgeE2E.deleteKey()
        scopes = []
        appSessionId = ""
    }

    func disconnectAndRevoke() {
        dropPending()
        if let pid = identity.pairingId,
           let sig = identity.sign(
               Data("revoke:\(pid)".utf8)) {
            revokeOutcome = .pending
            var req = URLRequest(
                url: URL(string: BridgeProto.relayBase
                         + "/pair/revoke")!)
            req.httpMethod = "POST"
            req.setValue("application/json",
                         forHTTPHeaderField: "Content-Type")
            req.setValue(sig.base64EncodedString(),
                         forHTTPHeaderField: "X-Device-Signature")
            req.httpBody = BridgeJSON.stringify(
                ["pairingId": pid])?.data(using: .utf8)
            URLSession.shared.dataTask(with: req) {
                [weak self] data, resp, _ in
                let status = (resp as? HTTPURLResponse)?
                    .statusCode ?? 0
                var obj: [String: Any]?
                if let data {
                    obj = try? JSONSerialization
                        .jsonObject(with: data)
                        as? [String: Any]
                }
                DispatchQueue.main.async {
                    guard let self else { return }
                    if status == 200,
                       obj?["state"] as? String
                        == "revoked" {
                        self.revokeOutcome = .confirmed
                        DiagLog.shared.log(.info,
                            "BRIDGE revoke relay=confirmed "
                            + "status=200")
                    } else {
                        self.revokeOutcome = .unconfirmed
                        DiagLog.shared.log(.warn,
                            "BRIDGE revoke relay=unconfirmed status=\(status)")
                    }
                }
            }.resume()
        } else {
            revokeOutcome = .unconfirmed
            let why = identity.pairingId == nil
                ? "no_pid" : "sign_failed"
            DiagLog.shared.log(.warn,
                "BRIDGE revoke relay=skipped "
                + "reason=\(why) src=bridge-pairing")
        }
        revokeLocalCleanup()
        DiagLog.shared.log(.warn, "BRIDGE revoked via=app")
        setState(enabled ? "unpaired" : "off",
                 reason: "revoke")
    }

    // ── 调用留痕（分发器回写） ──

    func recordCall(tool: String, code: String, ms: Int,
                    source: String = "ai") {
        DiagLog.shared.log(.info,
            "BRIDGE tool \(tool) ms=\(ms) code=\(code)"
            + " src=\(source)")
        recentCalls.insert(
            BridgeCallRecord(tool: tool, code: code,
                             ms: ms, atMs: Library.epochMs(),
                             source: source),
            at: 0)
        if recentCalls.count > 20 {
            recentCalls.removeLast(
                recentCalls.count - 20)
        }
    }

    // ── HTTP 小工具（配对面） ──

    private func httpJSON(
        method: String, path: String,
        body: [String: Any]?,
        completion: @escaping (Int, [String: Any]?) -> Void) {
        guard let url = URL(
            string: BridgeProto.relayBase + path) else {
            completion(0, nil)
            return
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.timeoutInterval = 10
        if let body {
            req.setValue("application/json",
                         forHTTPHeaderField: "Content-Type")
            req.httpBody = BridgeJSON.stringify(body)?
                .data(using: .utf8)
        }
        URLSession.shared.dataTask(with: req) {
            data, resp, _ in
            let status = (resp as? HTTPURLResponse)?
                .statusCode ?? 0
            var obj: [String: Any]?
            if let data {
                obj = try? JSONSerialization.jsonObject(
                    with: data) as? [String: Any]
            }
            DispatchQueue.main.async {
                completion(status, obj)
            }
        }.resume()
    }
}

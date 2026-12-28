// 笔记锁定（feat/note-lock-ios）：单篇会话解锁
// 单点 + 设备验证 + 编辑页锁定门 + 卡面遮蔽派生。
// 契约：Memo JSON `locked` 可选布尔（同 pinned
// 形，core model 承载）；锁定态落盘、解锁态只
// 在本单例内存（离开编辑页/切后台即重锁，永不
// 落盘）。验证走 LocalAuthentication 系统口径
// .deviceOwnerAuthentication——Face ID/Touch ID
// 优先、失败系统自动回退设备密码，一次系统提
// 示完成，不自研密码面。无设备密码时该策略不
// 可评估：锁定动作先验证、不可评估即拒绝锁定
// （防锁死无路），已锁定篇在无密码设备上保持
// 遮蔽（fail-closed）。
import Foundation
import LocalAuthentication
import SwiftUI
import UIKit

/// 会话解锁态单点：unlockedIds = 本会话已验证
/// 解锁的篇 id 集。卡面遮蔽/编辑门/导出守卫全
/// 读本点，零第二口径。privacyShield = 非活跃
/// 期遮屏（任务切换器快照面），与重锁分工：
/// inactive 只遮屏不清会话（Face ID 提示本身
/// 触发 inactive，清会话会自锁），background
/// 才重锁全部。
@MainActor
final class NoteLockSession: ObservableObject {
    static let shared = NoteLockSession()
    @Published private(set) var unlockedIds: Set<String> = []
    /// 非隔离读面存储（派生层 HomeCardDerivations
    /// 为 nonisolated，遮蔽判据须同步可读）：NSLock
    /// 守 idsStorage，写者恒主线程经 setIds 同步
    /// @Published 镜像驱动 SwiftUI 重演算。
    private let idsLock = NSLock()
    nonisolated(unsafe) private var idsStorage: Set<String> = []

    private func setIds(_ new: Set<String>) {
        idsLock.lock()
        idsStorage = new
        idsLock.unlock()
        unlockedIds = new
    }
    @Published private(set) var privacyShield = false
    /// 过渡节拍单源（锁定过渡优化批一）：遮屏
    /// 回前台 120ms 淡完才触发自动验证（单时
    /// 钟，不与淡出同拍）；编辑门自动验证等
    /// push 落定后 +60ms 再弹系统提示（push
    /// 与提示串行）。两值行为常数、断言锁 360。
    static let shieldFadeDuration = 0.12
    static let gateSettleDelayMs = 60
    /// 验证代次（批一竞态防护）：切后台/离开
    /// 重锁递增；authenticate 发起时捕获、成
    /// 功落账前校验——Face ID 成功回调迟到于
    /// relock-all 时转 .stale 丢弃，解锁入会
    /// 话/导出票据/批量落锁全消费方同经此门、
    /// 零免验证揭示。inactive（提示本身）不
    /// 递增，不自锁。
    private(set) var authEpoch = 0
    /// 遮屏呈现态（锁定批一）：mounted/opacity
    /// 与 privacyShield 分工——inactive 当拍零
    /// 动画 mounted+opacity=1（任务切换器快照
    /// 前落定），回 active 后 120ms 淡出再卸
    /// 载（后台已重锁、编辑门验证在淡出之后，
    /// 淡出不放行正文）。根视图专用面消费。
    @Published private(set) var shieldMounted = false
    @Published private(set) var shieldOpacity = 0.0
    private var shieldFadeToken = 0
    /// 验证在飞防重入（双点/自动+手动同触发只
    /// 出一次系统提示）；Published 供门/菜单/
    /// 导出面验证中禁用+转圈同读。
    @Published private(set) var authInFlight = false
    /// 会话解锁时刻账（批二）：导出免二次认
    /// 「锁定篇全在会话且解锁 ≤30s」；重锁/
    /// 切后台同清，不落盘。
    private var unlockedAt: [String: Date] = [:]
    /// 导出验证票据（批二）：验证成功发 60s
    /// 票据覆盖当次锁定篇集，窗内再导出免二
    /// 次；切后台/单篇重锁即失效，不落盘。
    private var exportTicketIds: Set<String> = []
    private var exportTicketExpiry: Date?
    /// 切后台待自动验证标记（批二）：background
    /// 置位、回 active 由编辑门消费一次并复位
    /// 自动验证标记；Face ID 提示的 inactive
    /// 不置位，取消后不循环弹提示。
    private var pendingBackgroundAutoVerify = false
    func consumeBackgroundAutoVerify() -> Bool {
        defer { pendingBackgroundAutoVerify = false }
        return pendingBackgroundAutoVerify
    }
    /// 成功触感单点（批二）：解锁/锁定/移除/
    /// 导出验证成功同走通知成功震。
    func successHaptic(src: String) {
        UINotificationFeedbackGenerator()
            .notificationOccurred(.success)
        DiagLog.shared.log(.info,
            "LOCK haptic success src=\(src)")
    }

    nonisolated func isUnlocked(_ id: String) -> Bool {
        idsLock.lock()
        defer { idsLock.unlock() }
        return idsStorage.contains(id)
    }

    /// 遮蔽判据单点：锁定且未会话解锁 ⇒ 遮蔽。
    /// 卡面（首页/搜索/回收站同 HomeMemoCard）、
    /// 派生层（封面/摘要/标签）共读。
    nonisolated func isMasked(_ memo: MemoItem) -> Bool {
        memo.locked && !isUnlocked(memo.id)
    }

    /// 验证场景（批二文案分义）：系统提示理由
    /// 按锁定/解锁/移除/导出含 N 分文，不再共
    /// 用泛化「验证以继续」；generic 供整库备
    /// 份/定删等批一守卫保原口径。
    enum AuthPurpose {
        case lock, unlock, remove
        case export(lockedCount: Int)
        case generic
        var reason: String {
            switch self {
            case .lock: return Lang.t("lock.reason_lock")
            case .unlock:
                return Lang.t("lock.reason_unlock")
            case .remove:
                return Lang.t("lock.reason_remove")
            case .export(let n):
                return Lang.tf("lock.reason_export",
                               ["n": "\(n)"])
            case .generic: return Lang.t("lock.reason")
            }
        }
        var diagName: String {
            switch self {
            case .lock: return "lock"
            case .unlock: return "unlock"
            case .remove: return "remove"
            case .export(let n): return "export-\(n)"
            case .generic: return "generic"
            }
        }
    }
    /// 失败分型（批二）：cancelled=用户/系统取
    /// 消（静默）、failed=验证失败（红字/红
    /// 条）、unavailable=无设备密码不可评估
    /// （常驻说明+去设置）、busy=已有验证在飞
    /// （静默，防双点误报失败）、stale=验证期
    /// 间已切后台/离开、代次不符成功作废（批
    /// 一，静默不落账；编辑门据此在前台重排
    /// 自动验证一次）。
    enum AuthResult {
        case success, cancelled, failed
        case unavailable, busy, stale
    }
    /// 无设备密码判据（门常驻说明面）：只查可
    /// 评估性、不弹系统提示。
    func canAuthenticate() -> Bool {
        LAContext().canEvaluatePolicy(
            .deviceOwnerAuthentication, error: nil)
    }
    /// 验证钮图标认 biometryType（锁定批三）：
    /// Face ID 设备显 faceid、Touch ID 显
    /// touchid、无生物识别（仅密码）显 lock——
    /// 不再恒 faceid 误示。canEvaluatePolicy
    /// 后 biometryType 才有真值。
    /// 图标恒定单值（进入闪根治）：生物型别
    /// 设备恒定，首读缓存——旧实现每帧重算，
    /// 验证期 inactive 时 canEvaluate 暂不可
    /// 评估、biometryType 回落 none，图标在
    /// faceid↔lock 间翻转闪烁。
    private var cachedAuthIcon: String?
    var authIcon: String {
        if let cachedAuthIcon { return cachedAuthIcon }
        let ctx = LAContext()
        let evaluable = ctx.canEvaluatePolicy(
            .deviceOwnerAuthentication, error: nil)
        let icon: String
        switch ctx.biometryType {
        case .faceID: icon = Icons.faceid
        case .touchID: icon = Icons.touchid
        default: icon = Icons.lock
        }
        // 不可评估期不缓存回落值，恢复后重读
        // 真型别再恒定。
        if evaluable { cachedAuthIcon = icon }
        return icon
    }
    /// 首次锁定改锁定前确认（过渡批二）：首
    /// 个锁定动作验证前弹一次，确认才继续、
    /// 取消不锁定；确认落标记永不再弹，成功
    /// 只出 toast 不叠 alert。根 alert 认
    /// firstConfirmPending，resolve 续行。
    @Published private(set) var firstConfirmPending = false
    private var firstConfirmContinuation:
        CheckedContinuation<Bool, Never>?
    private static let firstNoticeKey =
        "noteLockFirstNoticeShown"
    func confirmFirstLockIfNeeded(src: String) async -> Bool {
        if UserDefaults.standard.bool(
            forKey: Self.firstNoticeKey) { return true }
        guard firstConfirmContinuation == nil
        else { return false }
        DiagLog.shared.log(.info,
            "LOCK first confirm ask src=\(src)")
        return await withCheckedContinuation { cont in
            firstConfirmContinuation = cont
            firstConfirmPending = true
        }
    }
    func resolveFirstConfirm(_ ok: Bool) {
        guard let cont = firstConfirmContinuation else {
            firstConfirmPending = false; return
        }
        firstConfirmContinuation = nil
        firstConfirmPending = false
        if ok {
            UserDefaults.standard.set(true,
                forKey: Self.firstNoticeKey)
        }
        DiagLog.shared.log(.info,
            "LOCK first confirm ok=\(ok ? 1 : 0)")
        cont.resume(returning: ok)
    }
    /// 设备验证（系统口径）：Face ID 优先、失败
    /// 回退设备密码。逐态记 Diag 决策行（src
    /// 来源面 + purpose 场景 + 结果，不记任何
    /// 凭据值）。不可评估（无设备密码）单独回
    /// .unavailable，调用方据此拒绝锁定/保持遮
    /// 蔽并提示，不静默放行。
    func authenticate(src: String,
                      purpose: AuthPurpose = .generic)
        async -> AuthResult {
        guard !authInFlight else { return .busy }
        let ctx = LAContext()
        var err: NSError?
        guard ctx.canEvaluatePolicy(
            .deviceOwnerAuthentication, error: &err)
        else {
            DiagLog.shared.log(.warn,
                "LOCK auth unavailable src=\(src)"
                + " purpose=\(purpose.diagName)"
                + " code=\(err?.code ?? 0)")
            return .unavailable
        }
        authInFlight = true
        defer { authInFlight = false }
        // 代次捕获（批一）：发起拍记 authEpoch，
        // 成功回账前与现值比对（见下方 stale）。
        let epochAtStart = authEpoch
        let outcome = await withCheckedContinuation {
            (cont: CheckedContinuation<
                (Bool, Int?), Never>) in
            ctx.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: purpose.reason
            ) { success, error in
                cont.resume(returning:
                    (success, (error as? LAError)?
                        .code.rawValue))
            }
        }
        let result: AuthResult
        if outcome.0, epochAtStart != authEpoch {
            // 成功迟到于切后台/离开重锁：作废不
            // 落账（会话入集/票据/批量翻标记全
            // 在消费方 success 支，stale 同取消
            // 静默），决策行带双代次可判读。
            DiagLog.shared.log(.info,
                "LOCK auth discard epoch"
                + " start=\(epochAtStart)"
                + " now=\(authEpoch) src=\(src)"
                + " purpose=\(purpose.diagName)")
            result = .stale
        } else if outcome.0 {
            result = .success
        } else {
            // 分型不误报（批三）：回落/未呈现归
            // 取消，生物识别不可用归 unavailable。
            switch outcome.1 ?? -1 {
            case LAError.userCancel.rawValue, LAError.systemCancel.rawValue,
                 LAError.appCancel.rawValue, LAError.userFallback.rawValue,
                 LAError.notInteractive.rawValue:
                result = .cancelled
            case LAError.passcodeNotSet.rawValue, LAError.biometryNotAvailable.rawValue,
                 LAError.biometryNotEnrolled.rawValue:
                result = .unavailable
            default:
                result = .failed
            }
        }
        DiagLog.shared.log(.info,
            "LOCK auth \(result) src=\(src)"
            + " purpose=\(purpose.diagName)"
            + " code=\(outcome.1 ?? 0)")
        return result
    }

    /// 解锁进会话（验证成功才入集）：结果分
    /// 型回调用方；成功不弹 toast（过渡批
    /// 二：触感+220ms 揭示已表意、Web 同定
    /// 档），批三播报补位。已解锁直回成功。
    func unlock(_ id: String, src: String) async -> AuthResult {
        if isUnlocked(id) { return .success }
        let result = await authenticate(
            src: src, purpose: .unlock)
        if result == .success {
            setIds(unlockedIds.union([id]))
            unlockedAt[id] = Date()
            DiagLog.shared.log(.info,
                "LOCK session unlock id=\(id) src=\(src)")
            FailToast.announce(Lang.t("lock.done_unlocked"))
            successHaptic(src: src)
        }
        return result
    }

    /// 导出/分享守卫（批二）：含锁定篇先验证
    /// （不入会话解锁集——导出验证不等于打开
    /// 解锁，卡面/编辑门仍遮蔽）；无锁定直通。
    /// 免二次两路：①锁定篇全在会话且解锁
    /// ≤30s；②60s 导出票据覆盖当次锁定集。
    /// 验证成功发/续票据；取消静默、失败红
    /// 条、无密码警告条，调用方保留原阶段。
    func verifyForExport(memos: [MemoItem],
                         src: String) async -> Bool {
        let locked = memos.filter { $0.locked }
        guard !locked.isEmpty else { return true }
        let ids = Set(locked.map { $0.id })
        let now = Date()
        if ids.allSatisfy({ id in
            unlockedAt[id].map {
                now.timeIntervalSince($0) <= 30
            } ?? false
        }) {
            DiagLog.shared.log(.info,
                "LOCK export skip session30"
                + " n=\(ids.count) src=\(src)")
            return true
        }
        if let expiry = exportTicketExpiry,
           expiry > now,
           ids.isSubset(of: exportTicketIds) {
            DiagLog.shared.log(.info,
                "LOCK export skip ticket60"
                + " n=\(ids.count) src=\(src)")
            return true
        }
        switch await authenticate(
            src: src,
            purpose: .export(lockedCount: ids.count)) {
        case .success:
            exportTicketIds = ids
            exportTicketExpiry =
                now.addingTimeInterval(60)
            DiagLog.shared.log(.info,
                "LOCK export ticket issue"
                + " n=\(ids.count) ttl=60 src=\(src)")
            successHaptic(src: src)
            return true
        case .cancelled, .busy, .stale:
            return false
        case .failed:
            FailToast.shared.showError(
                Lang.t("lock.failed"))
            return false
        case .unavailable:
            FailToast.shared.showWarn(
                Lang.t("lock.unavailable"))
            return false
        }
    }

    /// 含锁定先验证单点（锁定批一）：导出/整库
    /// 备份/定删共读——含锁定篇先设备验证、不
    /// 入会话解锁集，无锁定直通，不可评估拒绝。
    func verifyForLockedAction(memos: [MemoItem],
                               src: String) async -> Bool {
        guard memos.contains(where: { $0.locked })
        else { return true }
        switch await authenticate(src: src) {
        case .success: return true
        case .cancelled, .busy, .stale: return false
        case .failed:
            FailToast.shared.showError(
                Lang.t("lock.failed"))
            return false
        case .unavailable:
            FailToast.shared.showWarn(
                Lang.t("lock.unavailable"))
            return false
        }
    }

    /// 锁定动作收口：刚验证锁定本篇的用户仍在
    /// 编辑会话内，标记会话解锁至离开重锁（不
    /// 立即把自己关在门外）。
    func markSessionUnlocked(_ id: String) {
        setIds(unlockedIds.union([id]))
        unlockedAt[id] = Date()
    }

    /// 重锁单篇（真正离开编辑页/菜单立即锁
    /// 定）：会话集、解锁时刻、导出票据同清
    /// 该篇；代次递增作废在飞验证的迟到成功
    /// （批一，未入会话集也递增——门面验证中
    /// 离开同防）。
    func relock(_ id: String, src: String) {
        authEpoch += 1
        unlockedAt[id] = nil
        exportTicketIds.remove(id)
        guard unlockedIds.contains(id) else { return }
        setIds(unlockedIds.subtracting([id]))
        DiagLog.shared.log(.info,
            "LOCK session relock id=\(id) src=\(src)")
    }

    /// 遮屏收窄（2026-12-27 裁定，与 Web
    /// shield_worthy 同口径）：仅会话非空——
    /// 锁定正文在屏才遮，首页/设置不遮。
    static func shieldWorthy(sessionCount: Int) -> Bool {
        sessionCount > 0
    }

    /// 切后台重锁全部 + 遮屏（仅正文在屏）；
    /// 回前台遮屏 120ms 淡出（会话已清，编辑
    /// 门验证挂淡完拍、单时钟，淡出只揭门面
    /// 不揭正文）。inactive 当拍零动画上屏：
    /// mounted/opacity 同拍落定、无过渡，快照
    /// 面零正文帧。
    func noteScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .background:
            // 代次递增先于 relock-all（批一）：
            // 在飞验证成功回调无论落在哪拍都与
            // 新代次不符、stale 丢弃不塞回会话。
            authEpoch += 1
            raiseShield()
            // 批二：后台失效票据+解锁时刻；待
            // 自动验证仅正文在屏才置（收窄）。
            pendingBackgroundAutoVerify = Self.shieldWorthy(
                sessionCount: unlockedIds.count)
            unlockedAt = [:]
            if exportTicketExpiry != nil {
                DiagLog.shared.log(.info,
                    "LOCK export ticket invalidate"
                    + " src=background")
            }
            exportTicketIds = []
            exportTicketExpiry = nil
            if !unlockedIds.isEmpty {
                DiagLog.shared.log(.info,
                    "LOCK session relock-all"
                    + " n=\(unlockedIds.count)"
                    + " src=background")
                setIds([])
            }
        case .inactive:
            // 验证在飞不升遮屏（进入闪根治）：
            // Face ID 系统提示本身触发 inactive
            // 且覆盖画面，升遮屏会在门面锁图标
            // 上再叠第二枚锁图标、回 active 淡
            // 出，双图标闪。真切后台走
            // background 支照常升屏，快照面不漏。
            if !authInFlight { raiseShield() }
        case .active:
            privacyShield = false
            shieldFadeToken += 1
            let token = shieldFadeToken
            withAnimation(.easeOut(
                duration: Self.shieldFadeDuration)) {
                shieldOpacity = 0
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now()
                    + Self.shieldFadeDuration) {
                [weak self] in
                guard let self,
                      self.shieldFadeToken == token,
                      !self.privacyShield else { return }
                self.shieldMounted = false
            }
        @unknown default:
            raiseShield()
        }
    }

    private func raiseShield() {
        // 收窄单点：会话空不升屏，三路同门。
        guard Self.shieldWorthy(
            sessionCount: unlockedIds.count) else { return }
        privacyShield = true
        shieldFadeToken += 1
        var txn = Transaction()
        txn.disablesAnimations = true
        withTransaction(txn) {
            shieldMounted = true
            shieldOpacity = 1
        }
    }
}

/// 编辑页锁定门：整页只呈本面（正文不构建），保标题+锁形+验证钮+返回。
struct NoteLockGateView: View {
    let title: String
    let failed: Bool
    let unavailable: Bool
    let onUnlock: () -> Void
    let onBack: () -> Void
    @ObservedObject private var lockSession = NoteLockSession.shared
    @ObservedObject private var duo = DuoChrome.shared
    @EnvironmentObject private var langStore: LangStore
    @ScaledMetric(relativeTo: .title3) private var f20: CGFloat = 20
    @ScaledMetric(relativeTo: .body) private var f17: CGFloat = 17
    @ScaledMetric(relativeTo: .footnote) private var f13: CGFloat = 13
    @ScaledMetric(relativeTo: .subheadline) private var f15Gate: CGFloat = 15

    // 类型推断分段（body 只拼子视图）。
    /// 横屏适配（2026-12-28）：返回入右竖栏、内容玻璃卡、钮浅蓝。
    private var railForm: Bool { duo.homeForm != .inline }
    private var landscape: Bool {
        duo.homeForm == .phoneLandscapeRail }
    var body: some View {
        ZStack(alignment: railForm
               ? .topTrailing : .topLeading) {
            T.bg.ignoresSafeArea()
            gateContent
            backButton
        }
    }
    private var statusVisible: Bool { unavailable || failed }
    private var statusText: String { (unavailable
        ? Lang.t("lock.unavailable")
        : failed ? Lang.t("lock.failed") : " ") }
    private var backButton: some View {
        // 返回钮文案认通用「返回」（锁定批三：
        // 旧 export.back_aria 与门面语义不符）。
        Button(action: onBack) {
            Image(systemName: Icons.chevronLeft)
                .font(FontFactory.font(size: f20, weight: .bold))
                .foregroundStyle(T.textMain)
                .frame(width: 46, height: 46)
                .glassControl(radius: Radius.pill)
                .accessibilityHidden(true) // 批三图标统一
        }
        .accessibilityLabel(Lang.t("common.back_aria"))
        .modifier(RailBackPlacement(
            railForm: railForm, duo: duo))
    }
    private var gateContent: some View {
        VStack(spacing: landscape ? 12 : 14) {
            lockHeader
            statusLine
            unlockButton
            if unavailable { settingsButton }
        }
        .padding(.horizontal, landscape ? 36 : 32)
        .padding(.vertical, landscape ? 24 : 28)
        .frame(maxWidth: 460)
        .glassCard()
        .padding(.horizontal, 24)
        .padding(.top, landscape ? DuoChrome.landscapeChromeTopPad : 0)
        .padding(.bottom, landscape ? DuoChrome.landscapeBottomPad : 0)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    @ViewBuilder private var lockHeader: some View {
        Image(systemName: Icons.lockFill)
            .font(FontFactory.font(size: 44, weight: .regular))
            .foregroundStyle(T.iconSafe)
            .accessibilityHidden(true)
        Text(title.isEmpty ? Lang.t("list.untitled") : title)
            .font(FontFactory.font(size: f20, weight: .bold))
            .foregroundStyle(T.textMain)
            .lineLimit(2)
            .multilineTextAlignment(.center)
        Text(Lang.t("lock.gate_sub"))
            .font(FontFactory.font(size: f13, weight: .regular))
            .foregroundStyle(T.glassSubtitle)
            .multilineTextAlignment(.center)
    }
    private var statusLine: some View {
        // 红字防跳（过渡批二）：恒占一行高，出现
        // 只 180ms 淡入不推挤钮。
        Text(statusText)
            .font(FontFactory.font(size: f13, weight: .bold))
            .foregroundStyle(T.iconDanger)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .opacity(statusVisible ? 1.0 : 0.0)
            .animation(.easeOut(duration: 0.18), value: statusVisible)
            .accessibilityHidden(!statusVisible)
    }
    @ViewBuilder private var unlockIcon: some View {
        if lockSession.authInFlight {
            ProgressView().tint(T.onAccent).transition(.opacity)
        } else {
            Image(systemName: lockSession.authIcon)
                .transition(.opacity)
        }
    }
    private var unlockButton: some View {
        Button(action: onUnlock) {
            HStack(spacing: 8) {
                // 图标槽恒定同位：转圈只换槽内、文案
                // 恒定不跳宽；切换 150ms 淡入淡出不
                // 瞬切（过渡批二），整钮变暗同拍。
                ZStack { unlockIcon }
                    .frame(width: 20, height: 20)
                    .accessibilityHidden(true) // 批三图标统一
                Text(Lang.t("lock.gate_unlock"))
            }
            .font(FontFactory.font(size: f17, weight: .bold))
            .foregroundStyle(T.onAccent)
            .padding(.horizontal, 22)
            .frame(minHeight: 48)
            .dialogButtonGlass(tint: T.switchOn)
            .opacity(lockSession.authInFlight
                     || unavailable ? 0.55 : 1.0)
            .animation(.easeOut(duration: 0.15),
                       value: lockSession.authInFlight)
            .animation(.easeOut(duration: 0.15), value: unavailable)
        }
        .buttonStyle(.plain)
        .disabled(lockSession.authInFlight || unavailable)
        .padding(.top, 6)
    }
    private var settingsButton: some View {
        Button(Lang.t("lock.open_settings")) {
            if let url = URL(string:
                UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        }
        .font(FontFactory.font(size: f15Gate, weight: .bold))
        .foregroundStyle(T.iconSafe)
        .buttonStyle(.plain)
    }
}

/// 隐私遮屏面：不透明整面挂根视图，任务切换器快照零正文零标题；
/// 居中锁图标+通用文案表意（2026-12-28 真机图纯底色后台卡空白，
/// 与 Web lock-shield 同构），图标认门面同形同色同尺寸淡出不跳位。
struct NoteLockPrivacyShieldView: View {
    @EnvironmentObject private var langStore: LangStore
    @ScaledMetric(relativeTo: .footnote) private var f13: CGFloat = 13
    var body: some View {
        ZStack {
            T.bg.ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: Icons.lockFill)
                    .font(FontFactory.font(size: 44, weight: .regular)).foregroundStyle(T.iconSafe)
                Text(Lang.t("lock.shield_note"))
                    .font(FontFactory.font(size: f13, weight: .regular)).foregroundStyle(T.glassSubtitle)
                    .multilineTextAlignment(.center)
            }.padding(.horizontal, 32)
        }.accessibilityHidden(true)
    }
}

/// 卡面锁定占位（封面区同格替换）：同帧同圆角
/// 只换内容——锁形图标居中于玻璃面，布局/列
/// 数/格高零变更（各形态同卡同公式）。
struct NoteLockCoverFace: View {
    var body: some View {
        ZStack {
            // 方案 A（2026-12-27 敲定）：accent
            // 8% 浅染 + 45° 斜纹（纹距 28、线
            // 宽 5、accent 6%），密度接近照片面
            // 不再像加载失败；斜纹纯装饰零泄漏，
            // 色走主题令牌派生、深色自动跟随。
            T.accent.opacity(0.08)
            Canvas { ctx, size in
                var path = Path()
                var x = -size.height
                while x < size.width {
                    path.move(to: CGPoint(
                        x: x, y: size.height))
                    path.addLine(to: CGPoint(
                        x: x + size.height, y: 0))
                    x += 28
                }
                ctx.stroke(path,
                    with: .color(
                        T.accent.opacity(0.06)),
                    lineWidth: 5)
            }
            // 44pt 玻璃小圆（chevron 小圆同族）
            // 内嵌 18pt 锁。
            Image(systemName: Icons.lockFill)
                .font(FontFactory.font(
                    size: 18, weight: .regular))
                .foregroundStyle(T.glassSubtitle)
                .frame(width: 44, height: 44)
                .glassControl(radius: Radius.pill)
        }
        .accessibilityHidden(true)
    }
}

/// 标题前内联锁标（方案 A 单锁语言）：13pt、
/// 占布局格标题自动让位，与 Web lock-badge
/// 同位同值；遮蔽态实锁、会话已解锁开锁形弱
/// 色常显（双端统一按 locked 显、形态分态）。
struct NoteLockBadge: View {
    let masked: Bool
    var body: some View {
        Image(systemName: masked
              ? Icons.lockFill : Icons.lockOpen)
            .font(FontFactory.font(
                size: 13, weight: .bold))
            .foregroundStyle(masked
                ? T.glassSubtitle
                : T.glassSubtitle.opacity(0.55))
            .frame(width: 13)
            .accessibilityHidden(true)
    }
}

/// 遮蔽骨架条（方案 A）：摘要区占位与普通卡
/// 同区同高——方卡 3 条（高 10、圆角 5、宽
/// 92/78/54%、行距 14），行卡 1 条宽 46%。
/// 纯装饰不含正文信息。
struct NoteLockSkeleton: View {
    let bars: [CGFloat]
    var body: some View {
        GeometryReader { geo in
            VStack(alignment: .leading, spacing: 14) {
                ForEach(Array(bars.enumerated()),
                        id: \.offset) { _, frac in
                    RoundedRectangle(cornerRadius: 5)
                        .fill(T.fillSubtle)
                        .frame(
                            width: geo.size.width * frac,
                            height: 10)
                }
            }
        }
        .frame(height: CGFloat(bars.count) * 10
            + CGFloat(max(0, bars.count - 1)) * 14)
        // 卡面翻转 crossfade 分支（过渡批二）。
        .transition(.opacity)
        .accessibilityHidden(true)
    }
}

extension EditorView {
    /// 更多菜单锁定行：未锁定=「锁定笔记」；
    /// 已锁定=「移除锁定」+「立即锁定」。首
    /// 次先确认再验证；成功冻结快照关毕
    /// （220ms）再翻标记+toast+触感，立即
    /// 锁定同序关毕重锁、160ms 交叉门全亮。
    var noteLockMenuRow: some View {
        VStack(spacing: 0) {
            menuItem(
                icon: editor.locked
                    ? Icons.lockOpen : Icons.lock,
                title: Lang.t(editor.locked
                    ? "lock.menu_remove" : "lock.menu_lock"),
                sub: ui.lockVerifying
                    ? Lang.t("lock.verifying")
                    : Lang.t(editor.locked
                        ? "lock.menu_remove_sub"
                        : "lock.menu_lock_sub"),
                dimmed: ui.lockVerifying) {
                guard !ui.lockVerifying else { return }
                let target = !editor.locked
                ui.lockVerifying = true
                Task { @MainActor in
                    let session = NoteLockSession.shared
                    if target {
                        let ok = await session
                            .confirmFirstLockIfNeeded(
                                src: "editor-menu")
                        guard ok else {
                            ui.lockVerifying = false
                            return
                        }
                    }
                    let result = await session.authenticate(
                        src: target ? "editor-lock"
                            : "editor-remove",
                        purpose: target ? .lock : .remove)
                    switch result {
                    case .success:
                        // 冻结快照：verifying/locked
                        // 关菜单动画内恒定，关毕再翻。
                        ui.showMenu = false
                        DispatchQueue.main.asyncAfter(
                            deadline: .now() + 0.22) {
                            [editor, ui] in
                            editor.locked = target
                            if target {
                                // 已离开不入会话防误揭示。
                                if EditorSeatRegistry.shared
                                    .currentMemoId
                                    == editor.item.id {
                                    session.markSessionUnlocked(
                                        editor.item.id)
                                }
                            } else {
                                session.relock(
                                    editor.item.id,
                                    src: "editor-remove")
                            }
                            editor.saveNow()
                            DiagLog.shared.log(.info,
                                "LOCK set id=\(editor.item.id)"
                                + " locked=\(target)"
                                + " src=editor-menu")
                            FailToast.shared.showSuccess(
                                Lang.t(target
                                    ? "lock.done_locked"
                                    : "lock.done_removed"))
                            session.successHaptic(src: "editor-menu")
                            ui.lockVerifying = false
                        }
                    case .cancelled, .busy, .stale:
                        ui.lockVerifying = false
                    case .failed:
                        ui.lockVerifying = false
                        FailToast.shared.showError(
                            Lang.t("lock.failed"))
                    case .unavailable:
                        ui.lockVerifying = false
                        FailToast.shared.showWarn(
                            Lang.t("lock.unavailable"))
                    }
                }
            }
            if editor.locked {
                // 立即锁定同形 lock（批三）。
                menuItem(
                    icon: Icons.lock,
                    title: Lang.t("lock.menu_lock_now"),
                    sub: Lang.t("lock.menu_lock_now_sub"),
                    dimmed: ui.lockVerifying) {
                    guard !ui.lockVerifying else { return }
                    // 关毕再重锁（不自动验证先置标记）。
                    ui.lockVerifying = true
                    ui.showMenu = false
                    ui.lockAutoTried = true
                    ui.lockGateFailed = false
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.22) {
                        [editor, ui] in
                        ui.lockGateCrossfade = true
                        NoteLockSession.shared.relock(
                            editor.item.id,
                            src: "editor-menu-now")
                        FailToast.shared.showSuccess(
                            Lang.t("lock.done_locked"))
                        NoteLockSession.shared.successHaptic(
                            src: "editor-menu-now")
                        ui.lockVerifying = false
                        DispatchQueue.main.asyncAfter(
                            deadline: .now() + 0.20) {
                            ui.lockGateCrossfade = false
                        }
                    }
                }
            }
        }
    }
}

extension ListView {
    /// 多选导出/分享入口守卫（批二）：选集含
    /// 锁定篇先设备验证（面板已预告含 N），验
    /// 证过才关面板进生成管线
    /// （runMultiExportVerified）；验证不过面
    /// 板阶段与勾选态全保留可重试，取消静默/
    /// 失败红条（分型在 verifyForExport 单
    /// 点）。面板路与桥路同经本点，桥路无面板
    /// 阶段时关阶段为 no-op。
    func runMultiExport(package: MultiPackage) {
        let memos = multiSelectedMemos
        guard !memos.isEmpty,
              !multiSelect.lockVerifying else { return }
        guard memos.contains(where: { $0.locked })
        else {
            multiSelect.sheetStage = .none
            runMultiExportVerified(package: package)
            return
        }
        multiSelect.lockVerifying = true
        Task { @MainActor in
            let ok = await NoteLockSession.shared
                .verifyForExport(
                    memos: memos,
                    src: "home-multi-export")
            multiSelect.lockVerifying = false
            if ok {
                multiSelect.sheetStage = .none
                runMultiExportVerified(
                    package: package)
            } else {
                DiagLog.shared.log(.info,
                    "LOCK export retained stage="
                    + "\(multiSelect.sheetStage)"
                    + " src=home-multi-export")
            }
        }
    }

    /// 多选锁定目标派生（锁定批三）：选集全锁
    /// 定 → 移除锁定（目标=全部）；否则锁定
    /// 未锁定篇（已锁定篇不重复计）。栏钮文案
    /// 与动作同认本派生。
    var multiLockPlan: (target: Bool,
                        memos: [MemoItem]) {
        let memos = multiSelectedMemos
        if !memos.isEmpty,
           memos.allSatisfy({ $0.locked }) {
            return (false, memos)
        }
        return (true, memos.filter { !$0.locked })
    }

    /// 多选栏锁定/移除入口：一次验证覆盖 N
    /// 篇，成功逐篇翻标记落盘 + toast 明示
    /// 篇数 + 退出多选；失败/取消勾选保留。
    func multiLockToggle() {
        let plan = multiLockPlan
        guard !plan.memos.isEmpty else { return }
        applyLock(memos: plan.memos,
                  target: plan.target,
                  src: "home-multi-lock") { ok in
            if ok { exitMultiSelect() }
        }
    }

    /// 左滑锁定钮（列表行/网格卡同出此点）：
    /// 单篇锁定/移除，先验证后翻标记。
    func swipeLockToggle(_ memo: MemoItem) {
        applyLock(memos: [memo],
                  target: !memo.locked,
                  src: "home-swipe-lock") { _ in }
    }

    /// 列表面锁定单点：一次验证覆盖全部目
    /// 标；首次先确认，验证中冻结整栏+勾
    /// 选；成功按现行库项只翻 locked——旧
    /// 快照不落锁、已删跳过，toast 带实翻 N。
    private func applyLock(
        memos: [MemoItem], target: Bool,
        src: String,
        done: @escaping (Bool) -> Void) {
        guard !multiSelect.lockVerifying else {
            done(false); return
        }
        multiSelect.lockVerifying = true
        Task { @MainActor in
            let session = NoteLockSession.shared
            var ok = false
            defer {
                multiSelect.lockVerifying = false
                done(ok)
            }
            if target {
                guard await session.confirmFirstLockIfNeeded(
                    src: src) else { return }
            }
            switch await session.authenticate(
                src: src,
                purpose: target ? .lock : .remove) {
            case .success:
                var flipped = 0
                for memo in memos {
                    guard var cur = library.memos.first(
                        where: { $0.id == memo.id })
                    else { continue }
                    if cur.locked != target {
                        cur.locked = target
                        library.persist(cur)
                        flipped += 1
                    }
                    if !target {
                        session.relock(
                            memo.id, src: src)
                    }
                }
                DiagLog.shared.log(.info,
                    "LOCK set n=\(flipped)"
                    + " locked=\(target) src=\(src)")
                FailToast.shared.showSuccess(
                    Lang.tf(target
                        ? "lock.done_locked_n"
                        : "lock.done_removed_n",
                        ["n": "\(flipped)"]))
                session.successHaptic(src: src)
                ok = true
            case .cancelled, .busy, .stale:
                break
            case .failed:
                FailToast.shared.showError(
                    Lang.t("lock.failed"))
            case .unavailable:
                FailToast.shared.showWarn(
                    Lang.t("lock.unavailable"))
            }
        }
    }
}

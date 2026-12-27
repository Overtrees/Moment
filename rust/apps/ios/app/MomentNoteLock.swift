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
    /// 遮屏呈现态（锁定批一）：mounted/opacity
    /// 与 privacyShield 分工——inactive 当拍零
    /// 动画 mounted+opacity=1（任务切换器快照
    /// 前落定），回 active 后 160ms 淡出再卸
    /// 载（后台已重锁、编辑门验证在淡出之后，
    /// 淡出不放行正文）。根视图专用面消费。
    @Published private(set) var shieldMounted = false
    @Published private(set) var shieldOpacity = 0.0
    private var shieldFadeToken = 0
    /// 验证在飞防重入（双点/自动+手动同触发只
    /// 出一次系统提示）。
    private var authInFlight = false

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

    /// 设备验证（系统口径）：Face ID 优先、失败
    /// 回退设备密码。成功/失败/不可评估逐态记
    /// Diag 决策行（src 来源面 + 结果，不记任何
    /// 凭据值）。不可评估（无设备密码）单独回
    /// .unavailable，调用方据此拒绝锁定/保持遮
    /// 蔽并提示，不静默放行。
    enum AuthResult { case success, failed, unavailable }
    func authenticate(src: String) async -> AuthResult {
        guard !authInFlight else { return .failed }
        let ctx = LAContext()
        var err: NSError?
        guard ctx.canEvaluatePolicy(
            .deviceOwnerAuthentication, error: &err)
        else {
            DiagLog.shared.log(.warn,
                "LOCK auth unavailable src=\(src)"
                + " code=\(err?.code ?? 0)")
            return .unavailable
        }
        authInFlight = true
        defer { authInFlight = false }
        let ok = await withCheckedContinuation { cont in
            ctx.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: Lang.t("lock.reason")
            ) { success, _ in
                cont.resume(returning: success)
            }
        }
        DiagLog.shared.log(.info,
            "LOCK auth \(ok ? "ok" : "fail") src=\(src)")
        return ok ? .success : .failed
    }

    /// 解锁一篇进会话（验证成功才入集）。
    func unlock(_ id: String, src: String) async -> Bool {
        if isUnlocked(id) { return true }
        switch await authenticate(src: src) {
        case .success:
            setIds(unlockedIds.union([id]))
            DiagLog.shared.log(.info,
                "LOCK session unlock id=\(id) src=\(src)")
            return true
        case .failed:
            return false
        case .unavailable:
            FailToast.shared.showWarn(
                Lang.t("lock.unavailable"))
            return false
        }
    }

    /// 导出/分享守卫：目标含锁定篇时先验证（不
    /// 入会话解锁集——导出验证不等于打开解锁，
    /// 卡面/编辑门仍遮蔽）。无锁定篇直通。整库
    /// 备份/定删同认 verifyForLockedAction 单点。
    func verifyForExport(memos: [MemoItem],
                         src: String) async -> Bool {
        await verifyForLockedAction(
            memos: memos, src: src)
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
        case .failed: return false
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
    }

    /// 离开编辑页重锁单篇。
    func relock(_ id: String, src: String) {
        guard unlockedIds.contains(id) else { return }
        setIds(unlockedIds.subtracting([id]))
        DiagLog.shared.log(.info,
            "LOCK session relock id=\(id) src=\(src)")
    }

    /// 切后台重锁全部 + 遮屏；回前台遮屏 160ms
    /// 淡出（会话已清，编辑门重新验证，淡出只
    /// 揭门面不揭正文）。inactive 当拍零动画上
    /// 屏：mounted/opacity 同拍落定、无过渡，
    /// 快照面零正文帧。
    func noteScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .background:
            raiseShield()
            if !unlockedIds.isEmpty {
                DiagLog.shared.log(.info,
                    "LOCK session relock-all"
                    + " n=\(unlockedIds.count)"
                    + " src=background")
                setIds([])
            }
        case .inactive:
            raiseShield()
        case .active:
            privacyShield = false
            shieldFadeToken += 1
            let token = shieldFadeToken
            withAnimation(.easeOut(duration: 0.16)) {
                shieldOpacity = 0
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.16) { [weak self] in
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

/// 编辑页锁定门：锁定且未会话解锁时整页只呈
/// 本面（正文子树不构建，零泄漏非遮罩盖字）。
/// 保标题（卡面同口径）+ 锁形图标 + 解锁钮 +
/// 返回钮。出现即自动验证一次，失败留钮重试，
/// 不循环弹系统提示。
struct NoteLockGateView: View {
    let title: String
    let onUnlock: () -> Void
    let onBack: () -> Void
    @EnvironmentObject private var langStore: LangStore
    @ScaledMetric(relativeTo: .title3)
    private var f20: CGFloat = 20
    @ScaledMetric(relativeTo: .body)
    private var f17: CGFloat = 17
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13

    var body: some View {
        ZStack(alignment: .topLeading) {
            T.bg.ignoresSafeArea()
            Button(action: onBack) {
                Image(systemName: Icons.chevronLeft)
                    .font(FontFactory.font(
                        size: f20, weight: .bold))
                    .foregroundStyle(T.textMain)
                    .frame(width: 46, height: 46)
                    .glassControl(radius: Radius.pill)
            }
            .accessibilityLabel(Lang.t("export.back_aria"))
            .padding(.leading, 16)
            .padding(.top, 7)
            VStack(spacing: 14) {
                Image(systemName: Icons.lockFill)
                    .font(FontFactory.font(
                        size: 44, weight: .regular))
                    .foregroundStyle(T.panelIcon)
                    .accessibilityHidden(true)
                Text(title.isEmpty
                     ? Lang.t("list.untitled") : title)
                    .font(FontFactory.font(
                        size: f20, weight: .bold))
                    .foregroundStyle(T.textMain)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                Text(Lang.t("lock.masked"))
                    .font(FontFactory.font(
                        size: f13, weight: .regular))
                    .foregroundStyle(T.glassSubtitle)
                Button(action: onUnlock) {
                    HStack(spacing: 8) {
                        Image(systemName: Icons.faceid)
                        Text(Lang.t("lock.action_unlock"))
                    }
                    .font(FontFactory.font(
                        size: f17, weight: .bold))
                    .foregroundStyle(T.onAccent)
                    .padding(.horizontal, 22)
                    .frame(minHeight: 48)
                    .dialogButtonGlass(tint: T.accent)
                }
                .buttonStyle(.plain)
                .padding(.top, 6)
            }
            .padding(.horizontal, 32)
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity)
        }
    }
}

/// 隐私遮屏专用面（锁定批一）：不透明整面挂
/// 根视图全屏——任务切换器快照/非活跃期零正
/// 文零标题透出（取代编辑页半透明斜纹层，
/// 首页/设置等任一面同遮）。纯装饰面、VO 隐
/// 藏，根内容 VO 树由挂载点同拍隐藏。
struct NoteLockPrivacyShieldView: View {
    var body: some View {
        ZStack {
            T.bg
            Image(systemName: Icons.lockFill)
                .font(FontFactory.font(
                    size: 44, weight: .regular))
                .foregroundStyle(T.panelIcon)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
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
                size: 13, weight: .semibold))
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
        .accessibilityHidden(true)
    }
}

extension EditorView {
    /// 更多菜单锁定行：锁定/解锁均先设备验证
    /// （Face ID 优先回退密码），验证过才翻标
    /// 记落盘；锁定后本会话保持解锁至离开重
    /// 锁。行形态认 menuItem 同族（图标/副文/
    /// 50 行高），不另套菜单布局。
    var noteLockMenuRow: some View {
        menuItem(
            icon: editor.locked
                ? Icons.lockOpen : Icons.lock,
            title: Lang.t(editor.locked
                ? "lock.action_unlock"
                : "lock.action_lock"),
            sub: Lang.t(editor.locked
                ? "lock.sub_unlock"
                : "lock.sub_lock")) {
            ui.showMenu = false
            let target = !editor.locked
            Task { @MainActor in
                let session = NoteLockSession.shared
                switch await session.authenticate(
                    src: target
                        ? "editor-lock" : "editor-unlock") {
                case .success:
                    editor.locked = target
                    if target {
                        session.markSessionUnlocked(
                            editor.item.id)
                    }
                    // 落盘认 saveNow 单漏斗
                    // （preparedItem 带现行块集 +
                    // locked，索引差分随
                    // updatedAt 重供遮蔽面）。
                    editor.saveNow()
                    DiagLog.shared.log(.info,
                        "LOCK set id=\(editor.item.id)"
                        + " locked=\(target)"
                        + " src=editor-menu")
                case .failed:
                    break
                case .unavailable:
                    FailToast.shared.showWarn(
                        Lang.t("lock.unavailable"))
                }
            }
        }
    }
}

extension ListView {
    /// 多选导出/分享入口守卫：选集含锁定篇先
    /// 设备验证，验证过才进生成管线
    /// （runMultiExportVerified）；面板路与桥
    /// 路同经本点。验证不过不生成、不分享，
    /// 勾选态保留可重试。
    func runMultiExport(package: MultiPackage) {
        let memos = multiSelectedMemos
        guard !memos.isEmpty else { return }
        guard memos.contains(where: { $0.locked })
        else {
            runMultiExportVerified(package: package)
            return
        }
        Task { @MainActor in
            if await NoteLockSession.shared
                .verifyForExport(
                    memos: memos,
                    src: "home-multi-export") {
                runMultiExportVerified(
                    package: package)
            }
        }
    }
}

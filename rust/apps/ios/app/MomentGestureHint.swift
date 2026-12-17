import Foundation
import SwiftUI

// ── 一次性手势提示（impl_image_gesture_hint，
// 审计 P-09 落地）──
// 职责：加图门禁（长按进卡编辑态才可加图/换头
// 像，2026-11-29/30 定案、门禁本身零变更）的发
// 现路径补强——用户首次遇到图片类卡空态、或首
// 次见到标题坞头像时，编辑页底部浮出一枚小提
// 示胶囊点明长按手势；每类只出一次（呈现即落
// 持久标记），看过即收、永不重复打扰。
//
// 构成：判定与持久化收口 GestureHintCenter 单
// 点（触发面只报到 encounter、呈现/跳过/收起
// 全在此裁决）；呈现面 GestureHintOverlay 挂
// EditorView 根 ZStack 尾（浮层不占位、空白区
// 不命中）；触发点 = 四处图片类卡空态（画廊/
// 图块/图文卡/图文行，均以「非卡编辑态」为启
// 用条件——编辑态内文案已是动作属实的「点击
// 添加图片」、无所教）+ 标题坞头像钮（非头像
// 编辑态时）。头像面不设常驻引导词的定案不变
// （MomentEditorHeader avatarButton 登记），本
// 提示是一次性浮层、与常驻文案口径有意分叉
// （P-09 裁定登记于此）。
//
// 持久标记居所 = UserDefaults 设备级键（与语
// 言偏好同级）：提示是「这台设备上的人学没学
// 会」的事、非库数据——换库/导入不重置、清库
// 不重出。决策记行（红线第 9 条）：呈现 HINT
// show、跳过 HINT skip（已示 shown / 他提示在
// 位 busy，每类每启动至多一行防刷屏）、收起
// HINT hide；桥侧判读面 = editor.gestureHint
// 注册面（两旗 + 在位类）。

/// 提示类：图卡空态 / 标题坞头像各一类、各一
/// 旗、互不连坐（一类已示不影响另一类首出）。
enum GestureHintKind: String {
    case imageCard
    case avatar

    /// 持久标记键（设备级，版本后缀防口径变更
    /// 后旧旗误吞新提示）。
    var defaultsKey: String {
        switch self {
        case .imageCard: return "moment_hint_image_card_v1"
        case .avatar: return "moment_hint_avatar_v1"
        }
    }

    /// 提示文案键（五语包 hint.* 命名空间）。
    /// 名避 langKey：深检动态值域解析按属性名跨
    /// 文件取首个声明，PermKind.langKey（perm.
    /// status_ 拼接）同名会被本声明抢值域——
    /// 2026-12-03 本线实测 14 键误判僵尸后改名。
    var hintTextKey: String {
        switch self {
        case .imageCard: return "hint.image_add_longpress"
        case .avatar: return "hint.avatar_longpress"
        }
    }
}

/// 提示中心（判定单点）：报到 → 查旗 → 占位呈
/// 现 → 计时/点按收起。呈现即落旗（出过即消费，
/// 与「出现一次后不再扰」逐字对应——呈现后用
/// 户是否细读不追踪）；他类在位时本次报到不消
/// 费（busy 跳过、下次遇到仍可首出）。
final class GestureHintCenter: ObservableObject {
    static let shared = GestureHintCenter()

    /// 当前在位提示（至多一枚）。
    @Published private(set) var active: GestureHintKind?
    /// 收起世代：呈现/收起/复位各进一格，计时回
    /// 调只认自己那一格（防旧计时误收新提示）。
    private var generation = 0
    /// 跳过记行节流（每类每启动至多一行）。
    private var skipLogged: Set<GestureHintKind> = []

    /// 在位时长（秒）：够读完一行短文案、又不
    /// 久悬遮挡正文。
    static let dwell: TimeInterval = 4.0

    static func hasShown(_ kind: GestureHintKind) -> Bool {
        UserDefaults.standard.bool(forKey: kind.defaultsKey)
    }

    /// 触发面报到（主线程调用，SwiftUI 出现事件
    /// 天然主线程）。
    func encounter(_ kind: GestureHintKind) {
        if Self.hasShown(kind) {
            logSkip(kind, reason: "shown")
            return
        }
        if active != nil {
            logSkip(kind, reason: "busy")
            return
        }
        UserDefaults.standard.set(true,
                                  forKey: kind.defaultsKey)
        DiagLog.shared.log(.trace,
            "HINT show kind=\(kind.rawValue)")
        generation += 1
        let gen = generation
        active = kind
        DispatchQueue.main.asyncAfter(
            deadline: .now() + Self.dwell) { [weak self] in
                guard let self,
                      self.generation == gen,
                      self.active == kind
                else { return }
                self.dismiss(via: "timeout")
            }
    }

    /// 点按胶囊收起（呈现面单点）。
    func dismissByTap() {
        dismiss(via: "tap")
    }

    private func dismiss(via: String) {
        guard let kind = active else { return }
        generation += 1
        active = nil
        DiagLog.shared.log(.trace,
            "HINT hide kind=\(kind.rawValue) via=\(via)")
    }

    private func logSkip(_ kind: GestureHintKind,
                         reason: String) {
        guard !skipLogged.contains(kind) else { return }
        skipLogged.insert(kind)
        DiagLog.shared.log(.info,
            "HINT skip kind=\(kind.rawValue) "
            + "reason=\(reason) src=hint")
    }

    /// 自检复位（editor.gestureHint 面 reset 动
    /// 作专用）：清两旗 + 收在位 + 清节流账，使
    /// 桥场景可复跑「只出一次」的全程判读。
    func resetForProbe() {
        for kind in [GestureHintKind.imageCard, .avatar] {
            UserDefaults.standard.removeObject(
                forKey: kind.defaultsKey)
        }
        generation += 1
        active = nil
        skipLogged.removeAll()
        DiagLog.shared.log(.info, "HINT reset probe")
    }
}

/// 触发点修饰：视图出现且 enabled 时报到。启
/// 用条件由各触发面自供（图卡空态 = 真空态且
/// 非卡编辑态；头像 = 非头像编辑态）——条件不
/// 成立时连报到都不发生（编辑态内的出现与本
/// 提示无关、不落 skip 行）。
extension View {
    func gestureHintTrigger(_ kind: GestureHintKind,
                            enabled: Bool) -> some View {
        onAppear {
            if enabled {
                GestureHintCenter.shared.encounter(kind)
            }
        }
    }
}

/// 呈现面（EditorView 根 ZStack 尾子级）：底
/// 部居中胶囊（手势图标 + 一行文案），Spacer
/// 撑底、空白区不命中（无背景面、命中只落胶
/// 囊本体，点按即收）。进出场随 reduceMotion
/// 降级（与编辑器其余浮层同口径）。
struct GestureHintOverlay: View {
    @ObservedObject private var center =
        GestureHintCenter.shared
    // 语言观察（文案随 LangStore 即时跟随，与
    // 编辑器整树同口径）。
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            if let kind = center.active {
                HStack(spacing: 8) {
                    Image(systemName: Icons.handTap)
                        .font(FontFactory.font(
                            size: f14, weight: .regular))
                    Text(Lang.t(kind.hintTextKey))
                        .font(FontFactory.font(
                            size: f14, weight: .regular))
                }
                .foregroundStyle(T.textMain)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .overlayCard(radius: Radius.pill)
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
                .onTapGesture {
                    center.dismissByTap()
                }
                .transition(reduceMotion
                    ? .opacity
                    : .move(edge: .bottom)
                        .combined(with: .opacity))
            }
        }
        .animation(reduceMotion
                       ? nil
                       : .spring(response: 0.3,
                                 dampingFraction: 0.85),
                   value: center.active)
    }
}

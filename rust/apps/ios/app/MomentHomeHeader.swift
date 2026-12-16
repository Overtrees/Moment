import Foundation
import SwiftUI
import UIKit

// ── 首页浮动页眉（fix_home_scroll_perf 结构根治）──
// 页眉（头像 + 搜索胶囊 + 紧凑小标题）原为 ListView
// 的成员计算属性：ListView 以 @ObservedObject 观察
// NavState，而 @Published 的订阅粒度是整个对象——
// 滚动每送达一帧 scrollOffset，ListView 全 body
// （含列表行阵派生）随之重演，页眉只是顺带。根治 =
// 把距顶量拆到独立的 HomeScrollOffset 对象、页眉抽
// 为只观察该对象的子视图：滚动帧的重演面收敛到页
// 眉一棵小树，列表 body 不再进滚动关键路径。页眉本
// 体（布局/口径/打点）自 ListView 逐字迁入，行为等
// 价；两个 compact 迁移 Diag 钩随页眉同迁（其观察
// 值 compactP 只在此树内变化，挂点随迁后触发面不
// 变）。

/// 距顶滚动量专属对象（页眉紧凑进度 compactP 的唯
/// 一输入）：由 HomeScrollProbe 直读承载滚动视图的
/// contentOffset + adjustedContentInset 写入
/// （fix_home_regressions_0957 替代旧基线捕获制——
/// 基线字段 firstRowMinY 已退役删除，零残留）。独
/// 立成对象是订阅粒度根治：NavState 其余 @Published
/// （导航/编辑器态）变化不惊动页眉，滚动送达也不惊
/// 动 ListView。
final class HomeScrollOffset: ObservableObject {
    @Published var offset: CGFloat = 0
}

/// 首页浮动页眉：左侧 72 头像即标题区（点进设置，
/// 无大文本标题）+ 右侧 66 高两态搜索胶囊；滚动紧
/// 凑时头像渐缩淡出、搜索隐藏、中央出现「此刻」胶
/// 囊。观察面 = scroll（每帧）+ nav/library（交互频
/// 度）+ FontHub（字号代次）+ langStore（语言）。
struct HomeFloatingHeader: View {
    @ObservedObject var nav: ListView.NavState
    @ObservedObject var library: Library
    @ObservedObject var scroll: HomeScrollOffset
    var searchFocused: FocusState<Bool>.Binding
    var onResignSearch: () -> Void
    var onActivateSearch: () -> Void
    @EnvironmentObject private var langStore: LangStore
    // 字体代次观察（与 ListView 同式）：字号喂点由
    // FontHub 显式 traits 派生，epoch 一变本树重演。
    @ObservedObject private var fontHub = FontHub.shared
    // Duo 竖栏在位（fix_duo_folded_immersive）：
    // 头像/搜索迁竖栏竖排，紧凑标题留内容区。
    @ObservedObject private var duo = DuoChrome.shared

    private var f15: CGFloat {
        FontFactory.scaledSize(15, style: .subheadline)
    }
    private var groupFontSize: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var searchIconOut: CGFloat {
        groupFontSize * duo.chromeScale
    }

    /// 紧凑进度：scrollY/30（Web 口径）；纯函数单
    /// 源 HomeHeaderMath（fix_home_header_vanish：
    /// 硬不变量与逐档期望见其定义处）。
    private var compactP: CGFloat {
        HomeHeaderMath.compactP(forOffset: scroll.offset)
    }

    /// 竖栏圆钮边长单点：头像与搜索钮同值同喂
    /// （用户 2026-12-10 实报搜索钮小于头像）；
    /// 任一钮单独改尺寸即分叉，锁 RD253-56。
    private var railButtonSize: CGFloat {
        56 * duo.chromeScale
    }
    /// 搜索图标随钮径等比（56/46 原比例）：只放大
    /// 圆面不放大字形会显空、与头像满面不融；
    /// 图标/圆面留白比恒定才是同调性适配。
    private var railSearchIcon: CGFloat {
        searchIconOut * 56 / 46
    }

    /// 竖栏形态（Duo 系统竖栏 / 手机横屏右侧
    /// 竖栏，用户 2026-12-11 分流）：头像 + 搜
    /// 索圆钮（同 railButtonSize）竖排于右侧，
    /// 玻璃面与顶栏同档；Duo 钮列进系统簇下
    /// 方安全区，手机横屏钮列在安全区内右距
    /// 20、顶距 20（旧紧凑顶栏横排缩小+顶距
    /// 4 贴顶退役）；搜索展开走贴键盘胶囊，
    /// 钮列淡出；紧凑「此刻」胶囊同既有口径。
    private var railBody: some View {
        ZStack(alignment: .topTrailing) {
            if compactP >= 1 && !searchFocused.wrappedValue {
                Button {
                    onResignSearch()
                    nav.openSettings()
                } label: {
                    CompactTitle(text: Lang.t("app.title"))
                }
                .frame(maxWidth: .infinity,
                       alignment: .center)
                .padding(.top, duo.chromeTopPad)
                .transition(.opacity)
            }
            VStack(spacing: DuoChrome.railSpacing) {
                HomeAvatarButton(size: railButtonSize) {
                    onResignSearch()
                    nav.openSettings()
                }
                .accessibilityLabel(
                    Lang.t("a11y.home_avatar"))
                Button {
                    onActivateSearch()
                } label: {
                    Image(systemName: Icons.magnifyingglass)
                        .font(FontFactory.font(
                            size: railSearchIcon,
                            weight: .bold))
                        .foregroundStyle(T.textMain)
                        .frame(width: railButtonSize,
                               height: railButtonSize)
                        .glassControl(radius: Radius.pill)
                }
                .accessibilityLabel(
                    Lang.t("search.trigger"))
            }
            .frame(width: duo.homeForm == .duoRail
                   ? duo.barTrailing : railButtonSize)
            .padding(.top, duo.homeForm == .duoRail
                     ? DuoChrome.railTop
                     : DuoChrome.landscapeRailTopPad)
            .padding(.trailing,
                     duo.homeForm == .duoRail ? 0
                     : DuoChrome
                        .landscapeRailTrailingPad)
            .offset(x: duo.homeForm == .duoRail
                    ? duo.barTrailing
                        + duo.railCenterOffsetX : 0)
            .opacity(searchFocused.wrappedValue ? 0 : 1)
            .allowsHitTesting(
                !searchFocused.wrappedValue)
        }
        .frame(maxWidth: .infinity, alignment: .topTrailing)
        // 竖栏列高 = 系统簇下顶距 188 + 头像 +
        // 间距 14 + 搜索钮（两钮同 railButtonSize
        // 含大屏缩放），与编辑页竖栏同口径顶对
        // 齐；旧 82 高框居中溢出列，钮位上移不在
        // 系统簇下方（用户 2026-12-09 实报）。
        .frame(height: (duo.homeForm == .duoRail
                        ? DuoChrome.railTop
                        : DuoChrome
                            .landscapeRailTopPad)
               + railButtonSize
               + DuoChrome.railSpacing + railButtonSize,
               alignment: .top)
    }

    @ViewBuilder
    var body: some View {
      if duo.homeForm != .inline {
        railBody
      } else {
        ZStack {
            HStack(alignment: .top, spacing: 12) {
                // 首页头像钮（impl_home_avatar
                // _20261204）：个人头像面 + 同款编辑
                // （长按门禁换图）收编 HomeAvatar
                // Button；常态点按仍进设置（回调即
                // 旧钮 action 逐字）。
                HomeAvatarButton(size: 72 * duo.chromeScale) {
                    onResignSearch()
                    nav.openSettings()
                }
                // P-06：头像钮补无障碍标签。
                .accessibilityLabel(
                    Lang.t("a11y.home_avatar"))
                // 头像淡出口径（Web 真值）：区间内只降
                // 至 0.7 + 上移 4，进度满才整隐——此前
                // 全程淡没与小标题浮现叠加成整块顶栏
                // 被「换掉」的硬切感。
                .scaleEffect(1 - 0.45 * compactP,
                             anchor: .leading)
                .offset(y: -4 * compactP)
                .opacity(compactP >= 1
                         ? 0 : 1 - 0.3 * compactP)
                // 命中阈值对齐 Web（AUD-A-04）：
                // 头像/搜索在 p<1 全程可点、紧凑
                // 胶囊 p≥1 接管——旧阈值 0.5 令
                // p∈[0.5,1) 三件皆不可点成死区；
                // Sanitizer 命中门带同步改判 30
                // （两处同值联动，见彼处注）。
                .allowsHitTesting(compactP < 1)
                Spacer()
                searchCapsule
                    .opacity(1 - compactP)
                    .allowsHitTesting(compactP < 1)
                    // 搜索展开/收起交叉淡入（M5）：动
                    // 画值 = 焦点派生展开态（单一真相）。
                    .animation(.easeInOut(duration: 0.2),
                               value: searchFocused.wrappedValue)
            }
            // 「此刻」小标题（Web 真值）：进度满才出现
            // （Web 为 visibility 阈值切换），呈现加
            // 180ms 淡入（系统惯例）；此前全程半透明
            // 淡入，玻璃胶囊半透态最显「脏」，是硬切
            // 感知的落点。
            Button {
                onResignSearch()
                nav.openSettings()
            } label: {
                CompactTitle(text: Lang.t("app.title"))
            }
            // 纵向顶对齐（C-A2）：Web 胶囊 fixed top =
            // safe+7 与头像行顶同线；原先在 82 高页眉
            // 框内双轴居中、低约 21–25pt。
            .frame(maxHeight: .infinity, alignment: .top)
            .opacity(compactP >= 1 ? 1 : 0)
            .allowsHitTesting(compactP >= 1)
            .animation(.easeOut(duration: 0.18),
                       value: compactP >= 1)
        }
        // ≥1280 页眉同轴（C-A4，Web W-4 定案）：横内
        // 距 = (W−1240)/2 与网格容器边框盒同轴；未满
        // 或未量测时 20（1280 时恰 20、无缝衔接）。
        .padding(.horizontal, nav.homeW >= 1280
            ? (nav.homeW - 1240) / 2 : 20)
        .padding(.top, duo.chromeTopPad)
        // 框高随大屏令牌：82 基准框装不下放大后
        // 头像+顶距（iPad 93.6+22）会居中溢出吃
        // 掉顶距增量，框高取两者大者。
        .frame(height: max(82, 72 * duo.chromeScale
                           + duo.chromeTopPad))
        // 页眉紧凑态迁移打点（fix_home_regres-
        // sions_0957，与编辑页 dockflip 同式）：
        // 头像/胶囊的可见与命中全由 compactP 决
        // 定，其迁移必须在 Diag 可判读——旧基线
        // 制下紧凑态为何卡死无一行证据。此后判
        // 读：静止于顶应恒为 compact 0；出现
        // compact 1 先看同窗 scrollprobe attach
        // 行与 offset 值再定性。本钩原挂 ListView
        // 根，fix_home_scroll_perf 随页眉迁入
        // （观察值只在本树内变化，触发面不变）。
        .onChange(of: compactP >= 1) { c in
            DiagLog.shared.log(.info,
                "APP home compact \(c ? 1 : 0) "
                + "offset=\(Int(scroll.offset))")
        }
        // 静止带边沿打点（fix_home_header_van-
        // ish 补全判读面）：旧打点只有满紧凑
        // 0↔1 一条边，中间带（距顶 1–29、消毒
        // 两读确认区；AUD-A-04 前此带后半段
        // 为命中死区）迁移无任何留痕——用户
        // 复报「偶尔不见」时无从分型。本行记
        // compactP 离/入 0 的边沿（带当时距顶
        // 量）：静止于顶应恒无本行；出现 0->p
        // 先看同窗 scrollprobe spike discarded
        // 行有无再定性（有 = 毛刺已被消毒挡下、
        // 呈现异常另有其因；无且 offset 大 =
        // 真滚动或探针目标漂移）。
        .onChange(of: compactP == 0) { atTop in
            DiagLog.shared.log(.trace,
                "APP home compactband "
                + (atTop ? "->0" : "0->p")
                + " offset=\(Int(scroll.offset))")
        }
      }
    }

    /// 搜索胶囊二态（inline 形态：手机竖屏/
    /// iPad，用户 2026-12-11 分流恢复原有原地
    /// 向左展开）：展开 ⟺ 字段持焦单一真相派
    /// 生，字段宽 0↔140 向左长、头像不动、命
    /// 中/空态同屏；回车辞焦收起查询词保留、
    /// 清除钮清词+辞焦（1.0.4 前原交互，字段
    /// 行抽 HomeSearchFieldRow 与键盘胶囊共用
    /// 一份，防两面字段/图标/清除分叉）。结构
    /// 纪律（fix_search_tap_dead）：常驻层字段
    /// 恒在层级 + 触发层真 Button 覆盖，分支
    /// 条件不得是焦点本身；形态分支在 body 层
    /// （inline 才入本面），旋转切形态时字段随
    /// 面迁移、查询词在 nav 不丢、FocusState
    /// 真值施加于新面字段。
    private var searchCapsule: some View {
        ZStack(alignment: .leading) {
            HomeSearchFieldRow(
                nav: nav, library: library,
                searchFocused: searchFocused,
                fieldWidth: searchFocused.wrappedValue
                    ? 140 * duo.chromeScale : 0)
                .padding(.horizontal, 14)
                .frame(height: 66 * duo.chromeScale)
                .glassControl(radius: Radius.pill)
                .opacity(searchFocused.wrappedValue
                         ? 1 : 0)
                .allowsHitTesting(
                    searchFocused.wrappedValue)
            if !searchFocused.wrappedValue {
                Button {
                    onActivateSearch()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: Icons.magnifyingglass)
                            .font(FontFactory.font(
                                size: searchIconOut,
                                weight: .bold))
                            .frame(width: searchIconOut,
                                   height: searchIconOut)
                        Text(Lang.t("search.trigger"))
                            .font(FontFactory.font(size: searchIconOut, weight: .regular))
                            .tracking(-0.1)
                            .foregroundStyle(T.glassLabel)
                    }
                    .foregroundStyle(T.glassSubtitle)
                    .padding(.horizontal, 18)
                    .frame(height: 66 * duo.chromeScale)
                    .glassControl(radius: Radius.pill)
                }
                .buttonStyle(CardPressStyle())
                .transition(.opacity)
            }
        }
    }
}

/// 搜索字段行单点（inline 展开面与键盘胶囊共
/// 用）：图标/字段/清除钮一份实现，字段恒在所
/// 属面层级（fix_search_tap_dead 常驻纪律），
/// 宽由调用面派生（inline 焦点派生 0↔140 向左
/// 展开、键盘胶囊弹性满胶囊）。清除 = 清词 +
/// 辞焦同收；回车辞焦查询词保留续滤。
struct HomeSearchFieldRow: View {
    @ObservedObject var nav: ListView.NavState
    @ObservedObject var library: Library
    var searchFocused: FocusState<Bool>.Binding
    var fieldWidth: CGFloat?
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var duo = DuoChrome.shared
    private var f15: CGFloat {
        FontFactory.scaledSize(15, style: .subheadline)
            * duo.chromeScale
    }
    private var searchIconIn: CGFloat { f15 }
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: Icons.magnifyingglass)
                .font(FontFactory.font(size: searchIconIn, weight: .bold))
                .foregroundStyle(T.textMain)
                .frame(width: searchIconIn, height: searchIconIn)
            TextField("", text: Binding(
                get: { nav.query },
                set: { nav.query = $0
                       library.search($0) }),
                prompt: Text(Lang.t("search.placeholder"))
                    .foregroundStyle(T.glassSubtitle))
                .font(FontFactory.font(size: f15, weight: .regular))
                .frame(width: fieldWidth,
                       height: 40 * duo.chromeScale)
                .focused(searchFocused)
                .submitLabel(.search)
                // 字段重挂验证（旋转/折展形态迁移新
                // 面字段入层）：焦点意图在而键盘被迁移
                // 吞掉时同路自愈，见 SearchFocusGate。
                .onAppear {
                    guard searchFocused.wrappedValue
                    else { return }
                    SearchFocusGate.shared.arm {
                        searchFocused.wrappedValue = $0
                    }
                }
                .onSubmit {
                    nav.searchCloseSrc = "submit"
                    SearchFocusGate.shared.cancel()
                    searchFocused.wrappedValue = false
                }
                .accessibilityHidden(!searchFocused.wrappedValue)
            if !nav.query.isEmpty {
                Button {
                    nav.query = ""
                    library.search("")
                    nav.searchCloseSrc = "clear"
                    SearchFocusGate.shared.cancel()
                    searchFocused.wrappedValue = false
                } label: {
                    Image(systemName: Icons.xmarkCircleFill)
                        .foregroundStyle(T.glassSubtitle)
                }
                .accessibilityLabel(
                    Lang.t("empty.clear_search"))
            }
        }
    }
}

/// 第一响应者捕获盒：sendAction(to:nil) 沿
/// 响应链找实现者，方法须挂 UIResponder 扩
/// 展、self 即第一响应者。旧探针把 capture
/// 定义在 NSObject 子类 Probe 上且读 sender
/// ——实现者不在响应链、sender 恒为传入的
/// probe 本身，双重恒假，第一响应者实查从
/// 未生效（2026-12-16 真机自动收起定因件
/// 一：verify 只剩 didShow 单源，冷升起超
/// 0.5s 即误判吞焦、重试辞焦杀升起中键盘）。
final class FirstResponderCapture {
    static var current: UIResponder?
}
extension UIResponder {
    @objc func momentCaptureFirstResponder(
        _ sender: Any?) {
        FirstResponderCapture.current = self
    }
}

/// 搜索置焦验证门（fix_search_focus_occasional，
/// 用户 2026-12-11 真机偶发点搜索弹不出键盘）：
/// 旧机制置焦单发无验证——FocusState=true 发出后
/// 若系统在转场/动画/字段重挂窗内吞掉 first
/// Responder 请求（或状态与实际第一响应者脱钩），
/// 无任何回读纠正，点按即死、且展开态由焦点派生
/// 连触发钮都可能不回来。根治 = 置焦后有界验证：
/// 0.5s 内键盘真升起（willShow 见证）判 ok；从未
/// 升起判请求被吞，自动辞焦→再置焦重试一次并记
/// verdict；升起后又落下是用户主动收起（滚动/
/// 回车），不重试不与用户抢键盘。字段重挂（旋转/
/// 折展形态迁移新面字段 onAppear 且焦点意图在）
/// 同样 arm 验证，迁移吞焦同路自愈。代际计数使
/// 连点/辞焦后的旧验证自动失效。
final class SearchFocusGate {
    static let shared = SearchFocusGate()
    private var generation = 0
    // 键盘在位账（审计 2026-12-15）：旧账只认
    // willShow/willHide 通知单源——久置期间
    // willHide 丢失（切后台/系统收键盘/转场吞
    // 通知）后 keyboardVisible 陈旧恒真，arm
    // 后 verify 误判 ok 不重试，点按死且无账；
    // 杀 App 重进单例重置即恢复，与用户实报
    // 形态吻合。根治三件：①见证改 didShow
    // （willShow 只记升起意图、呈现中断不算
    // 在位）；②切后台清账（回前台键盘若真在
    // 位 didShow 重记，不在位不留陈旧真）；
    // ③verify 认第一响应者实查（UITextField
    // 持焦即 ok），通知账只作辅助——陈旧账
    // 再也冒充不了置焦成功。
    private(set) var keyboardVisible = false
    private var keyboardSeen = false
    /// 验证在途账：arm 起至终局 verdict 止。
    /// 键盘落下同步路凭此识别内部辞焦窗（重试
    /// 辞焦的 willHide 不得在 attempt2 升起窗
    /// 内误收胶囊——旧窄标记只盖 0.05s 间
    /// 隙，attempt2 升起期无防，2026-12-16
    /// 真机自动收起放大器）。
    private(set) var verifying = false
    private init() {
        let nc = NotificationCenter.default
        nc.addObserver(forName: UIResponder
            .keyboardDidShowNotification,
            object: nil, queue: .main) { [weak self] _ in
            self?.keyboardVisible = true
            self?.keyboardSeen = true
        }
        nc.addObserver(forName: UIResponder
            .keyboardWillHideNotification,
            object: nil, queue: .main) { [weak self] _ in
            self?.keyboardVisible = false
        }
        nc.addObserver(forName: UIApplication
            .didEnterBackgroundNotification,
            object: nil, queue: .main) { [weak self] _ in
            self?.keyboardVisible = false
            self?.keyboardSeen = false
        }
    }
    /// 第一响应者实查：sendAction 沿响应链找
    /// 当前持焦者（公开 API 惯用法）。搜索字段
    /// 底层 UITextField 持焦 = 置焦真成功，通知
    /// 账陈旧/丢失都不影响判读。
    private static func searchFieldHoldsFocus()
        -> Bool {
        FirstResponderCapture.current = nil
        UIApplication.shared.sendAction(
            #selector(UIResponder
                .momentCaptureFirstResponder(_:)),
            to: nil, from: nil, for: nil)
        return FirstResponderCapture.current
            is UITextField
    }
    /// 置焦后调用（activateSearch 与字段重挂）：
    /// setFocused 为焦点真值写入口单点注入。
    func arm(setFocused: @escaping (Bool) -> Void) {
        DiagLog.shared.log(.info,
            "APP search focus arm kbVisible="
            + "\(keyboardVisible ? 1 : 0)")
        generation += 1
        let gen = generation
        // 见证只认 arm 后新升起：arm 前的在位账
        // 可能陈旧，不得预置 seen 冒充用户收起。
        keyboardSeen = false
        verifying = true
        verify(gen: gen, attempt: 1,
               setFocused: setFocused)
    }
    /// 辞焦路径调用：作废在途验证，防收起后重试
    /// 把键盘抢回来。
    func cancel() {
        generation += 1
        verifying = false
    }
    private func verify(gen: Int, attempt: Int,
                        setFocused: @escaping (Bool) -> Void) {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.5) { [weak self] in
            guard let self, gen == self.generation
            else { return }
            let holds = Self.searchFieldHoldsFocus()
            if holds
                || (self.keyboardVisible
                    && self.keyboardSeen) {
                self.verifying = false
                DiagLog.shared.log(.info,
                    "APP search focus verdict=ok"
                    + " attempt=\(attempt)"
                    + " holds=\(holds ? 1 : 0)"
                    + " kb=\(self.keyboardVisible ? 1 : 0)"
                    + " seen=\(self.keyboardSeen ? 1 : 0)")
                return
            }
            if self.keyboardSeen {
                self.verifying = false
                DiagLog.shared.log(.info,
                    "APP search focus "
                    + "verdict=userDismiss")
                return
            }
            if attempt >= 2 {
                // 两试皆吞：辞焦复原触发钮自愈状态
                // （旧机制留展开态死胶囊、触发钮不
                // 回来，用户无从再点）；下一次点按
                // 走全新置焦链。
                self.verifying = false
                DiagLog.shared.log(.info,
                    "APP search focus "
                    + "verdict=failed-reset "
                    + "reason=noKeyboard")
                setFocused(false)
                return
            }
            DiagLog.shared.log(.info,
                "APP search focus verdict=retry"
                + " reason=noKeyboard")
            // 同值再置 true 可能被焦点系统当无变化
            // 吞掉；先辞后置跨 runloop 强制重施加。
            // attempt2 见证清账：attempt1 的
            // didShow 不得污染 attempt2 判读
            // （seen 残留+visible 落下误判
            // userDismiss、焦点残留键盘不在）。
            self.keyboardSeen = false
            setFocused(false)
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.05) { [weak self] in
                guard let self, gen == self.generation
                else { return }
                setFocused(true)
                self.verify(gen: gen, attempt: 2,
                            setFocused: setFocused)
            }
        }
    }
}

/// 搜索键盘胶囊（手机横屏/Duo 形态，用户
/// 2026-12-11 分流；inline 形态本面不入层级，
/// 字段只在页眉原地展开面一份）：点击搜索后
/// 胶囊跟随键盘出现/消失，贴键盘上方间距约
/// 1pt。挂点 = 首页 ZStack 底对齐 overlay +
/// UIKit 键盘帧单点量测（keyboardWillChange-
/// Frame）：safeAreaInset 在手机横屏紧凑高下
/// 键盘安全区不收缩、胶囊落键盘后（2026-12-11
/// 模拟器实证），帧量测双形态同账。字段常驻
/// 层级（分支条件是形态非焦点），宽 maxWidth
/// 560 居中；辞焦高度归零、键盘落下帧归零。
/// 键盘帧量测盒（@State 宏插件缺失，须
/// ObservableObject 持有，同 HomeScrollOffset 例）。
final class KeyboardFrameBox: ObservableObject {
    @Published var bottom: CGFloat = 0
}
struct HomeSearchKeyboardCapsule: View {
    @ObservedObject var nav: ListView.NavState
    @ObservedObject var library: Library
    var searchFocused: FocusState<Bool>.Binding
    @ObservedObject private var duo = DuoChrome.shared
    @StateObject private var kb = KeyboardFrameBox()
    var body: some View {
        if duo.searchUsesKeyboardCapsule {
            GeometryReader { geo in
            HomeSearchFieldRow(
                nav: nav, library: library,
                searchFocused: searchFocused,
                fieldWidth: nil)
                .padding(.horizontal, 16)
                .frame(maxWidth: 560)
                .frame(height: searchFocused.wrappedValue
                       ? 52 * duo.chromeScale : 0)
                .glassControl(radius: Radius.pill)
                .padding(.horizontal, 16)
                // 贴键盘间距 1：kb.bottom 为键盘帧高
                // （含底安全区），容器在安全区内，
                // 扣除底安全区后 +1（2026-12-11 横
                // 屏实证 UIScreen bounds 恒竖屏高、
                // h−minY 把胶囊顶出屏顶，帧高同编
                // 辑页 kbHeight 口径）。
                .padding(.bottom, searchFocused.wrappedValue
                         ? max(0, kb.bottom
                               - geo.safeAreaInsets.bottom)
                           + 1 : 0)
                .opacity(searchFocused.wrappedValue ? 1 : 0)
                .allowsHitTesting(searchFocused.wrappedValue)
                .animation(.easeInOut(duration: 0.2),
                           value: searchFocused.wrappedValue)
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity,
                       alignment: .bottom)
                .onReceive(NotificationCenter.default
                    .publisher(for: UIResponder
                        .keyboardWillChangeFrameNotification)) { n in
                    guard let f = n.userInfo?[
                        UIResponder
                            .keyboardFrameEndUserInfoKey]
                        as? CGRect else { return }
                    kb.bottom = f.height
                    DiagLog.shared.log(.trace,
                        "APP search kb frame bottom="
                        + "\(Int(kb.bottom))")
                }
                .onReceive(NotificationCenter.default
                    .publisher(for: UIResponder
                        .keyboardWillHideNotification)) { _ in
                    kb.bottom = 0
                }
            }
        }
    }
}

/// 键盘落下状态收敛修饰器（审计 2026-12-15）：
/// scrollDismissesKeyboard(.interactively) 与
/// 系统收键盘只辞第一响应者、不保证回写
/// FocusState——焦点真值残留 true 时胶囊停展
/// 开态、触发钮不回来，久置后点胶囊无键盘
/// （杀 App 重进恢复）。键盘落下后宽限 0.4s
/// （旋转重挂/重试内部辞焦除外）焦点仍 true
/// 且键盘未回升，即认状态脱钩、经 resign
/// 单点收敛复原触发钮，查询词保留。回车/
/// 清除/导航辞焦在先时本路恒无操作。
extension View {
    func searchKeyboardHideSync(
        focused: Bool,
        resign: @escaping () -> Void) -> some View {
        onReceive(NotificationCenter.default
            .publisher(for: UIResponder
                .keyboardWillHideNotification)) { _ in
            guard focused else { return }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.4) {
                guard focused,
                      !SearchFocusGate.shared
                          .keyboardVisible,
                      !SearchFocusGate.shared.verifying
                else { return }
                resign()
            }
        }
    }
}

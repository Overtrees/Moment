// ── 首页头像（DinoView/AvatarHolder/AvatarView/头像变更通知名）（上帝文件第二轮拆分 自 MomentHome.swift 迁出，
// 纯搬移零行为变更；访问级变更与只移证明见本线交付报告） ──
import Foundation
import SwiftUI
import UIKit

// ── 恐龙线稿头像（与 Web icons.rs DINO_PATHS 同一份
// path 数据，viewBox 512，描边 icon-muted/圆头；线宽
// 深12/浅22、白边浅4/深0 见 DinoView 令牌单源） ──
struct DinoView: View {
    var size: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    /// 描边线宽单源（viewBox 512 单位，用户
    /// 2026-12-14 选模拟④）：深色现状色 #E5E7EB
    /// 不变、线宽 22→12（近白高对比光晕下牙列/
    /// 眼部糊并，收线救细节）；浅色灰蓝/22 完全
    /// 不动。各尺寸档（首页/编辑页/Duo/大屏）皆
    /// 按画布比例缩放本值，导出 PDF drawDino 同
    /// 消费本单点，勿逐处硬编码。
    static func strokeWidth(dark: Bool) -> CGFloat {
        dark ? 12 : 22
    }

    /// 白色描边宽单源（viewBox 512 单位，用户
    /// 2026-12-14 18:54 定版浅色 white 4）：浅色
    /// 原灰蓝 #8A9BB0/22 外加白边 4（白线先画
    /// 22+2×4=30、原色覆上，照片底上分离轮廓/
    /// 牙列）；深色已定近白/12 不变、白边 0。
    /// 头像面与导出 PDF drawDino 同消费本单点。
    static func whiteOutlineWidth(dark: Bool)
        -> CGFloat {
        dark ? 0 : 4
    }

    static let paths: [String] = [
        "M 90,460 L 90,170 C 90,110 140,70 210,70 L 380,95 C 440,95 470,130 470,185 C 470,225 450,240 410,245 C 350,250 280,230 210,265 C 190,275 190,295 210,310 C 270,350 350,380 410,360 C 435,350 440,325 410,315",
        "M 160,330 C 180,380 230,440 280,460",
        "M 240,365 C 220,400 240,440 310,460",
        "M 90,460 L 310,460",
        "M 415,135 C 425,140 435,150 435,160",
        "M 230,115 C 260,95 310,120 355,140",
        "M 255,140 C 255,170 290,195 320,185 C 345,175 350,150 335,135",
        "M 290,145 C 290,165 315,165 315,150",
        "M 250,243 L 255,265 L 265,243 M 275,245 L 282,270 L 292,245 M 302,246 L 310,273 L 320,247 M 330,248 L 340,275 L 350,248 M 360,249 L 370,274 L 380,248 M 390,248 L 400,270 L 408,246 M 415,244 L 425,263 L 432,240 M 438,235 L 448,252 L 452,228",
        "M 250,323 L 255,305 L 263,326 M 273,329 L 280,308 L 288,333 M 298,336 L 306,313 L 314,340 M 324,343 L 333,318 L 341,346 M 351,348 L 361,323 L 369,351 M 379,352 L 389,328 L 396,353 M 404,351 L 413,330 L 418,348",
    ]

    /// 极简 SVG path 解析（仅 M/L/C，与 DINO_PATHS 实际
    /// 用到的命令集一致），坐标按 viewBox 512 缩放。
    static func parse(_ d: String, scale s: CGFloat) -> Path {
        var path = Path()
        let tokens = d.replacingOccurrences(of: ",", with: " ")
            .split(whereSeparator: { $0 == " " || $0 == "\n" })
            .map(String.init)
        var i = 0
        var cmd = ""
        func num() -> CGFloat {
            defer { i += 1 }
            return (CGFloat(Double(tokens[i]) ?? 0)) * s
        }
        while i < tokens.count {
            if tokens[i].allSatisfy({ $0.isLetter }) {
                cmd = tokens[i]
                i += 1
                if cmd == "M" {
                    let x = num(), y = num()
                    path.move(to: CGPoint(x: x, y: y))
                    cmd = "L"
                }
                continue
            }
            switch cmd {
            case "L":
                let x = num(), y = num()
                path.addLine(to: CGPoint(x: x, y: y))
            case "C":
                let x1 = num(), y1 = num()
                let x2 = num(), y2 = num()
                let x = num(), y = num()
                path.addCurve(
                    to: CGPoint(x: x, y: y),
                    control1: CGPoint(x: x1, y: y1),
                    control2: CGPoint(x: x2, y: y2))
            default:
                i += 1
            }
        }
        return path
    }

    var body: some View {
        let s = size / 512
        let dark = colorScheme == .dark
        let line = Self.strokeWidth(dark: dark)
        let outline = Self.whiteOutlineWidth(dark: dark)
        ZStack {
            // 白边层（仅浅色 outline=4）：白线
            // 22+2×4=30 先画，原色层覆上留 4 边。
            if outline > 0 {
                ForEach(0..<Self.paths.count,
                        id: \.self) { i in
                    Self.parse(Self.paths[i], scale: s)
                        .stroke(Color.white,
                                style: StrokeStyle(
                                    lineWidth: (line + 2 * outline) * s,
                                    lineCap: .round,
                                    lineJoin: .round))
                }
            }
            ForEach(0..<Self.paths.count, id: \.self) { i in
                Self.parse(Self.paths[i], scale: s)
                    .stroke(T.iconMuted,
                            style: StrokeStyle(
                                lineWidth: line * s,
                                lineCap: .round,
                                lineJoin: .round))
            }
        }
        .frame(width: size, height: size)
    }
}

/// 头像面：玻璃圆 + 恐龙线稿；备忘有自定义头像
/// （avatars 通道，data URL）时整圆贴图（Web 同口径）。
final class AvatarHolder: ObservableObject {
    @Published var custom: UIImage?

    func refresh(memoId: String?, library: Library?) {
        guard let id = memoId, let library else {
            custom = nil
            return
        }
        library.loadAvatar(for: id)
        if let url = library.avatarDataURL(for: id) {
            // 解码收口 MediaDecode 头像单点
            // （feat_media_scheduling）：旧形
            // 消费方直解全尺寸、每 holder 各
            // 解一份、无缓存无记账——现经头
            // 像桶解码 + 头像池（调度契约
            // ②③）。
            custom = MediaDecode.avatarImage(
                fromDataURL: url)
        } else {
            custom = nil
        }
    }
}

struct AvatarView: View {
    var size: CGFloat
    var memoId: String? = nil
    var library: Library? = nil
    @StateObject private var holder = AvatarHolder()

    // 圆内恐龙构图常数（相对圆径 D，用户
    // 2026-11-28 参考图定案，fix_avatar_dino_
    // position）：恐龙描边外接框在 viewBox
    // 512 口径为 x 79…481（宽 402）/ y 59…471
    // （路径坐标 ± 描边半宽 11）；目标占 D 比
    // 例——描边宽 0.698、左距 0.191、顶距
    // 0.337、底边越圆底 0.052 由圆裁切（下巴/
    // 颈部贴圆下缘）。画布 = 0.698÷402×512 =
    // 0.8891；offsetX = 0.191 − 79×0.698÷402
    // = 0.0538；offsetY = 0.337 − 59×0.698÷
    // 402 = 0.2346。首页/编辑页共用本组件，
    // 常数单点、两处同值同源。
    static let dinoCanvasScale: CGFloat = 0.8891
    static let dinoOffsetX: CGFloat = 0.0538
    static let dinoOffsetY: CGFloat = 0.2346

    var body: some View {
        Group {
            if let custom = holder.custom {
                Image(uiImage: custom)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                // 回退恐龙：圆框本体（尺寸/glass/
                // 点按）零改动，只按上方构图常数
                // 摆圆内绘图。旧 Web 口径（size−8
                // 底对齐，list.rs:1599-1652）下绘
                // 图顶距仅 0.214D、底悬空 0.071D，
                // 与参考图（顶距 0.337D、底贴圆
                // 下缘裁切）分叉，本批改判；Web
                // 侧未动、分叉登记于报告。
                DinoView(size: size * Self.dinoCanvasScale)
                    .offset(x: size * Self.dinoOffsetX,
                            y: size * Self.dinoOffsetY)
                    .frame(width: size, height: size,
                           alignment: .topLeading)
                    // 恐龙底边按构图越圆底 0.052D，
                    // 须圆裁切（fix_ios_glass_avatar_
                    // clip）：控件玻璃直挂不裁切后
                    // 下半露出，裁切归内容本体。
                    .clipShape(Circle())
                    .glassControl(radius: Radius.pill)
            }
        }
        .onAppear {
            holder.refresh(memoId: memoId, library: library)
        }
        .onReceive(
            NotificationCenter.default.publisher(
                for: .momentAvatarChanged)) { note in
            if (note.object as? String) == memoId {
                holder.refresh(memoId: memoId,
                               library: library)
            }
        }
    }
}

extension Notification.Name {
    static let momentAvatarChanged =
        Notification.Name("momentAvatarChanged")
}

// ── 个人头像（首页头像，impl_home_avatar_20261204）──
// 定案（用户 2026-12-04）：首页头像补上与编辑页标
// 题坞头像同款的编辑（长按门禁 + 同一换图链），显
// 示按三级优先派生：① 用户编辑头像 ② iCloud 账
// 号头像 ③ 默认恐龙；编辑级恒最高——账号侧更新
// 只在未编辑时跟随。个人头像是「给自己」的身份数
// 据、非库内容：存储走设备级 UserDefaults 单点
// （与 Web google_avatar 的 localStorage 同型），
// 不进 avatars 通道（那是逐篇笔记头像、随库走），
// 不随导库/换库变化。派生只经 ProfileAvatarCore
// .resolve 单点，呈现层只读 ProfileAvatarStore 的
// 派生结果，不自判来源。

// PROFILE-CORE-BEGIN
/// 个人头像来源三级（呈现与 Diag 同名，勿改字面）。
enum ProfileAvatarSource: String {
    case edited
    case account
    case dino
}

/// 优先级派生纯核心（Foundation-only、夹具直测）：
/// 编辑恒最高、账号次之、皆无回落恐龙。账号级只
/// 在未编辑时可达——「编辑后账号更新永不覆盖」由
/// 本函数构造保证（hasEdited 为真时不看 hasAccount）。
enum ProfileAvatarCore {
    static func resolve(hasEdited: Bool,
                        hasAccount: Bool) -> ProfileAvatarSource {
        if hasEdited { return .edited }
        if hasAccount { return .account }
        return .dino
    }
}
// PROFILE-CORE-END

/// 账号头像来源面（能力位）：派生只问本面要「当
/// 前账号头像 data URL」与可用性，来源实现可替换，
/// 派生与呈现不随实现变。
protocol AccountAvatarProviding {
    /// 账号头像读取通道是否成立（不成立时派生把账
    /// 号级视为不可达、刷新记行 result=unavailable）。
    var isAvailable: Bool { get }
    func accountAvatarDataURL() -> String?
}

/// iCloud 账号头像来源（现行实现 = 能力位占位）。
/// 可行性实证（2026-12-04，报告 impl_home_avatar
/// _20261204）：① 系统无公开 API 返回 Apple ID 头
/// 像图——CloudKit 只给用户记录标识、不含照片；
/// GameKit 照片是游戏中心身份、非 Apple ID 头像，
/// 不采用；② 本应用 entitlements 无 iCloud 容器
/// 键、现行 TEST SIGNING 授权零 iCloud 容器，
/// CloudKit 通道本身亦不可用。故本实现恒回 nil、
/// isAvailable=false（账号级暂不可达、派生回落恐
/// 龙），正规读取路径出现时只换本类实现。不许以
/// 假数据充数。
final class ICloudAccountAvatarProvider: AccountAvatarProviding {
    var isAvailable: Bool { false }
    func accountAvatarDataURL() -> String? { nil }
}

/// 个人头像单点（FontHub 同式全局单例）：编辑头像
/// 存 UserDefaults 单键（data URL），账号头像经
/// provider 面读取；任一输入变化即经 resolve 重派
/// 生并发布。Diag 决策面三行：来源迁移（source
/// A->B）、账号刷新（account refresh via/result）、
/// 编辑写入（edited set/reset）——非事件（该刷新未
/// 收敛、账号级不可达）皆可由行读出断点。实时跟随
/// 走事件驱动两信号面：NSUbiquityIdentityDidChange
/// （iCloud 账号变更系统通知）+ 回前台 didBecome
/// Active 重读账号级；无轮询、无 TTL。账号刷新只
/// 改账号级输入——编辑级在位时派生恒 edited，账号
/// 更新不覆盖（resolve 构造保证）。
final class ProfileAvatarStore: ObservableObject {
    static let shared = ProfileAvatarStore()

    /// 编辑头像存储键（全仓唯一字面，PA224 锁）。
    static let editedKey = "moment_profile_avatar_v1"

    @Published private(set) var source: ProfileAvatarSource = .dino
    @Published private(set) var displayImage: UIImage?

    private var editedDataURL: String?
    private var accountDataURL: String?
    private let provider: AccountAvatarProviding
    private var observers: [NSObjectProtocol] = []

    var hasEdited: Bool {
        !(editedDataURL ?? "").isEmpty
    }
    private var hasAccount: Bool {
        !(accountDataURL ?? "").isEmpty
    }

    init(provider: AccountAvatarProviding =
        ICloudAccountAvatarProvider()) {
        self.provider = provider
        editedDataURL = UserDefaults.standard
            .string(forKey: Self.editedKey)
        accountDataURL = provider.accountAvatarDataURL()
        recompute(logTransition: false)
        let nc = NotificationCenter.default
        observers.append(nc.addObserver(
            forName: .NSUbiquityIdentityDidChange,
            object: nil, queue: .main) { [weak self] _ in
            self?.refreshAccount(via: "ubiquity")
        })
        observers.append(nc.addObserver(
            forName: UIApplication
                .didBecomeActiveNotification,
            object: nil, queue: .main) { [weak self] _ in
            self?.refreshAccount(via: "foreground")
        })
    }

    /// 派生重算单点：来源与呈现图只在此写。来源迁
    /// 移记行（init 首算不记，避免启动噪声冒充迁移）。
    private func recompute(logTransition: Bool) {
        let next = ProfileAvatarCore.resolve(
            hasEdited: hasEdited, hasAccount: hasAccount)
        let url = hasEdited ? editedDataURL : accountDataURL
        displayImage = url.flatMap {
            MediaDecode.avatarImage(fromDataURL: $0)
        }
        if next != source {
            if logTransition {
                DiagLog.shared.log(.trace,
                    "HOME avatar source \(source.rawValue)"
                    + "->\(next.rawValue)"
                    + " edited=\(hasEdited ? 1 : 0)"
                    + " account=\(hasAccount ? 1 : 0)")
            }
            source = next
        }
    }

    /// 账号级重读（事件驱动两信号面 + init 共用）：
    /// 结果四态记行——unavailable（通道不成立）/
    /// empty（通道成立但无头像）/ updated（值变）/
    /// same（值未变）；该刷新而没刷新、刷新而没收
    /// 敛皆可由本行与 source 迁移行对读判读。
    func refreshAccount(via: String) {
        let fresh = provider.accountAvatarDataURL()
        let result: String
        if !provider.isAvailable {
            result = "unavailable"
        } else if (fresh ?? "").isEmpty {
            result = "empty"
        } else if fresh != accountDataURL {
            result = "updated"
        } else {
            result = "same"
        }
        DiagLog.shared.log(.trace,
            "HOME avatar account refresh via=\(via)"
            + " result=\(result)")
        if fresh != accountDataURL {
            accountDataURL = fresh
        }
        recompute(logTransition: true)
    }

    /// 编辑头像写入单点（结果侧纪律同 Library
    /// .setAvatar：写成功才改内存态与记成功行）：
    /// 非空 = 设编辑头像；nil/空 = 清除编辑、派生
    /// 回落账号级或恐龙（回落目标一并记行）。
    func setEdited(_ dataURL: String?) {
        if let url = dataURL, !url.isEmpty {
            UserDefaults.standard.set(url,
                forKey: Self.editedKey)
            editedDataURL = url
            DiagLog.shared.log(.info,
                "HOME avatar edited set bytes=\(url.count)")
        } else {
            UserDefaults.standard.removeObject(
                forKey: Self.editedKey)
            editedDataURL = nil
            let fallback = ProfileAvatarCore.resolve(
                hasEdited: false, hasAccount: hasAccount)
            DiagLog.shared.log(.info,
                "HOME avatar edited reset"
                + " fallback=\(fallback.rawValue) src=home-avatar")
        }
        recompute(logTransition: true)
    }
}

/// 个人头像面（首页呈现）：派生图整圆贴图、无图
/// 回落恐龙面本体 AvatarView（同组件复用、构图与
/// 玻璃圆不另起第二实现）。
struct ProfileAvatarFace: View {
    var size: CGFloat
    @ObservedObject private var store =
        ProfileAvatarStore.shared

    var body: some View {
        Group {
            if let img = store.displayImage {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                AvatarView(size: size)
            }
        }
    }
}

/// 首页头像钮（impl_home_avatar_20261204）：与编
/// 辑页标题坞头像同款编辑——常态点按进设置（既有
/// 行为不变）；长按（AvatarPressAnchor 与编辑页同
/// 器同参 0.48s/10pt、tag=HOME 分面记行）进编辑
/// 态（EditStroke 蓝环、面半径同坞头像）；编辑态
/// 点按才走换图链（有编辑头像先出选择、无则直达
/// 选图），防误触门禁与卡块/坞头像同规（用户
/// 2026-11-30 裁定 D-7 的首页延伸、2026-12-04
/// 定案补齐）。进入收尾抬手以时戳吞噬（与 Editor
/// Model.avatarTapIsEnterTail 同口径 0.3s，押时戳
/// 不押手势仲裁次序）。退出汇聚：选图完成/选图面
/// 关闭/恢复默认/钮离树四点，皆记 exit 行。
/// 首页头像钮的 UI 态（现行工具链下 @State 宏插件
/// 不可用、全仓零 @State 的既有纪律——编辑态/换图
/// 面旗收编 ObservableObject，与 EditorView 的
/// UIState 同式）。
final class HomeAvatarUIState: ObservableObject {
    @Published var editing = false
    @Published var showChoice = false
    @Published var showPicker = false
    var enteredAt: Date?
}

struct HomeAvatarButton: View {
    var size: CGFloat = 72
    var onOpenSettings: () -> Void
    @ObservedObject private var store =
        ProfileAvatarStore.shared
    @StateObject private var ui = HomeAvatarUIState()
    // 语言观察（IL197 口径）：本钮消费 Lang.t（换
    // 图选择面文案），须持 LangStore 观察使语言切换
    // 即时收敛（与 HomeFloatingHeader 同式）。
    @EnvironmentObject private var langStore: LangStore

    var body: some View {
        Button {
            tapAction()
        } label: {
            ProfileAvatarFace(size: size)
        }
        .buttonStyle(.plain)
        // 长按进入面：与坞头像同一识别器、命中走头
        // 像帧过滤（MomentAvatarPress.swift），tag
        // 分面使 Diag 与编辑页各读各行。
        .background(AvatarPressAnchor(tag: "HOME") {
            longPressFired()
        })
        .overlay {
            if ui.editing {
                EditStroke(faceRadius: size / 2)
            }
        }
        // 自检驱动注册（与 editor.avatar 同式）：
        // longPress/tap 与手指同体两单点，状态回读
        // 编辑态/换图面旗/当前来源三级。
        .background(UITestAnchor {
            UITestSurfaceEntry(
                id: "home.avatar", kind: "avatar",
                instance: "-",
                actions: [
                    "longPress": { _ in
                        longPressFired()
                    },
                    "tap": { _ in tapAction() },
                    "dismiss": { _ in
                        ui.showPicker = false
                        ui.showChoice = false
                    },
                ],
                state: [
                    "editing": {
                        ui.editing ? "on" : "off"
                    },
                    "picker": {
                        ui.showPicker ? "on" : "off"
                    },
                    "choice": {
                        ui.showChoice ? "on" : "off"
                    },
                    "source": { store.source.rawValue },
                ])
        })
        .confirmationDialog(
            Lang.t("editor.avatar_title"),
            isPresented: Binding(
                get: { ui.showChoice },
                set: { ui.showChoice = $0 }),
            titleVisibility: .visible) {
            Button(Lang.t("editor.avatar_change")) {
                ui.showPicker = true
            }
            Button(Lang.t("editor.avatar_reset"),
                   role: .destructive) {
                store.setEdited(nil)
                exitEdit(via: "reset")
            }
            Button(Lang.t("action.cancel"),
                   role: .cancel) {}
        }
        .sheet(isPresented: Binding(
            get: { ui.showPicker },
            set: { ui.showPicker = $0 }), onDismiss: {
            if ui.editing { exitEdit(via: "pickerDismiss") }
        }) {
            PhotoPicker { data, _ in
                // 与坞头像同链同果（JPEG data URL 存
                // 头像单点）：解码不直解——经头像解码
                // 单点 MediaDecode.avatarImage（桶内
                // 限像素解码、MS205 解码收敛口径）得
                // 限尺寸图再转 JPEG，与编辑页直转的
                // 落盘形态等价、字节更省。
                let raw = "data:image/jpeg;base64,"
                    + data.base64EncodedString()
                if let img = MediaDecode.avatarImage(
                    fromDataURL: raw),
                   let jpg = img.jpegData(
                    compressionQuality: 0.85) {
                    store.setEdited(
                        "data:image/jpeg;base64,"
                        + jpg.base64EncodedString())
                }
                exitEdit(via: "pick")
            }
        }
        .onDisappear {
            if ui.editing { exitEdit(via: "disappear") }
        }
    }

    /// 长按进入投递（单点）：识别器 .began 与自检
    /// 驱动面 longPress 动作同体调用本点。
    private func longPressFired() {
        guard !ui.editing else { return }
        ui.editing = true
        ui.enteredAt = Date()
        DiagLog.shared.log(.trace,
            "HOME avatar edit enter")
    }

    /// 点按分流（单点）：非编辑态进设置（既有行
    /// 为）；编辑态内才走换图链——收尾抬手吞噬、
    /// 有编辑头像先出选择、无则直接选图（与坞头像
    /// avatarTapAction 同构）。
    private func tapAction() {
        guard ui.editing else {
            onOpenSettings()
            return
        }
        if let t = ui.enteredAt,
           Date().timeIntervalSince(t) < 0.3 {
            DiagLog.shared.log(.trace,
                "HOME avatar tap enter-tail")
            return
        }
        if store.hasEdited {
            ui.showChoice = true
        } else {
            ui.showPicker = true
        }
    }

    private func exitEdit(via: String) {
        guard ui.editing else { return }
        ui.editing = false
        ui.enteredAt = nil
        DiagLog.shared.log(.trace,
            "HOME avatar edit exit (\(via))")
    }
}

// ── 列表 ───────────────────────────────────────────
/// 首页滚动探针（fix_home_regressions_0957）：直读
/// 承载滚动视图的 contentOffset + adjustedContent-
/// Inset 得「距顶滚动量」，替代旧基线捕获制（旧制
/// 以 spacerRow 几何首读定基线 firstRowMinY：基线
/// 本应在静止于顶时采，却在启动首帧/导航转场等几
/// 何未定帧被首读毒化——误差 ≥30pt 令 compactP
/// 满格、头像与胶囊整隐且命中关死（关门点 = 满
/// 格点，AUD-A-04 阈值对齐后两事同点），
/// 且基线终生不重采、无任何恢复路径，0.9.57 真机
/// 实报 S2/S3）。本探针量测对象即所需量本身：距
/// 顶量 = max(0, offset.y + inset.top)，静止于顶
/// 恒 0、下拉过冲钳 0，无基线、无捕获窗、无可毒
/// 化状态。探针视图挂根 ZStack 背景（与 Editor-
/// NavProbe 同点位族），入窗后经响应链定位自身宿
/// 主控制器、自其视图向下找到首页子树唯一的滚动
/// 视图（窄屏 List / 宽屏 ScrollView 二选一恒在，
/// 编辑器等其它控制器的滚动视图不在本子树内）并
/// KVO 观察；形态切换换滚动视图时经 updateUIView
/// 与有界重试重找；被编辑器覆盖期间探针离窗自动
///  detach、返回时重挂并直读现值（返回瞬间的紧凑
/// 态由滚动视图真值决定，不靠历史状态）。找不到
/// 时只留待后续重试、scrollOffset 保持 0（页眉恒
/// 展开，无害降级），不猜基线。
/// 改判补注（fix_home_header_vanish，0.9.58 用户
/// 装机复报头像/胶囊仍偶尔不见）：直读本身无误，
/// 但旧出口零消毒——attach 同步首读与 KVO 单帧读
/// 数直达呈现层，滚动视图首帧/重挂瞬间 content-
/// Offset 尚未落到静止值（−inset.top）时首读即假
/// 偏移（inset.top≈59 → 距顶量 ≈59，整隐/命中关
/// 死皆可达），且 15–29 的命中带无 Diag 留痕、无
/// 从下手。本批在探针出口加消毒单点（Scroll-
/// OffsetSanitizer：未落定不发布、静止带跨入命中

// 语言（上帝文件拆分 B5 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。LangStore（语言包
// 查表/偏好/跟随系统解析）+ Lang（查表门面）
// 整段迁出（含原节注释头）。
import Foundation
import SwiftUI

// ── 语言（原生 i18n 路线 c 的应用内部分，立项见
// docs/reports/plan_native_i18n.md）：真源 = Web 语
// 言包 rust/apps/web/lang/*.json，构建时原样拷入
// bundle 的 lang/ 目录、五语全内置；查表回退链与
// Web 逐字一致（当前包 → zh-CN → 键名），占位符沿
// 用 {name} 语法（Web tf 同义）。用户内容（备忘标
// 题/正文/标签、附件名、备份内容）永不走语言包，
// 语言包只覆盖 UI 壳；Diag 日志行不本地化（证据
// 可对读性，立项 §3），仅本类 LANG 打点随语言走。
final class LangStore: ObservableObject {
    static let shared = LangStore()
    static let codes = ["zh-CN", "zh-TW", "en-US",
                        "ja-JP", "ko-KR"]
    /// 偏好键：值 "system" = 跟随系统、语言码 = 手
    /// 动选定；缺省 = 从未裁定（见 init 判据）。
    private static let kPref = "langPref"

    /// 当前生效语言码（手动选定或解析结果）。
    @Published private(set) var code: String
    /// 三态之「跟随系统」在位（手动五语时 false）。
    @Published private(set) var followSystem: Bool
    private var pack: [String: String]
    private let base: [String: String]
    /// 系统 locale 变更监听句柄（T-4）：init 注册、
    /// 随单例存活，不手动注销。
    private var localeObserver: NSObjectProtocol?

    init() {
        let basePack = Self.loadPack("zh-CN")
        base = basePack
        let d = UserDefaults.standard
        var resolved = "zh-CN"
        var follow = false
        if let pref = d.string(forKey: Self.kPref) {
            if pref == "system" {
                follow = true
                resolved = Self.systemCode()
            } else if Self.codes.contains(pref) {
                resolved = pref
            }
        } else if Self.hasExistingState() {
            // 存量用户（用户裁定 2026-11-26）：无偏
            // 好按 zh-CN 解析、零突变；裁定结果落盘，
            // 判据只跑一次（否则全新装第二启会被自家
            // 已建的库误判为存量）。
            d.set("zh-CN", forKey: Self.kPref)
        } else {
            // 全新安装（同裁定）：默认跟随系统，裁定
            // 同样落盘为 "system"。
            follow = true
            resolved = Self.systemCode()
            d.set("system", forKey: Self.kPref)
        }
        followSystem = follow
        code = resolved
        pack = resolved == "zh-CN"
            ? basePack : Self.loadPack(resolved)
        DiagLog.shared.log(.info, "LANG init \(resolved)")
        // T-4：跟随系统时运行中改系统语言即时重解
        // 析——监听 locale 变更，回调仅 followSystem
        // 在位时沿 applyFollowSystem 单点重解析（既
        // 有 LANG follow-system 打点随之落行）；手动
        // 模式零动作。
        localeObserver = NotificationCenter.default
            .addObserver(
                forName: NSLocale
                    .currentLocaleDidChangeNotification,
                object: nil, queue: .main) { [weak self] _ in
                    guard let self, self.followSystem
                    else { return }
                    self.applyFollowSystem()
                }
    }

    /// 点选具体语言（语言页 E4）：写偏好 + 即时换
    /// 包，全界面经观察本 store 反应式重渲染。
    func apply(_ newCode: String) {
        guard Self.codes.contains(newCode) else { return }
        UserDefaults.standard.set(newCode,
                                  forKey: Self.kPref)
        followSystem = false
        code = newCode
        pack = newCode == "zh-CN" ? base
            : Self.loadPack(newCode)
        DiagLog.shared.log(.info,
            "LANG applied \(newCode) src=settings-lang")
    }

    /// 点选「跟随系统」：写偏好 + 按系统语言解析。
    func applyFollowSystem() {
        UserDefaults.standard.set("system",
                                  forKey: Self.kPref)
        followSystem = true
        let resolved = Self.systemCode()
        code = resolved
        pack = resolved == "zh-CN" ? base
            : Self.loadPack(resolved)
        DiagLog.shared.log(.info,
            "LANG follow-system -> \(resolved)")
    }

    /// 查表（回退链：当前包 → zh-CN → 键名本身）。
    func lookup(_ key: String) -> String {
        pack[key] ?? base[key] ?? key
    }

    /// 带 {name} 占位符的查表（Web tf 同语义）。
    func lookupf(_ key: String,
                 _ args: [String: String]) -> String {
        var s = lookup(key)
        for (k, v) in args {
            s = s.replacingOccurrences(
                of: "{" + k + "}", with: v)
        }
        return s
    }

    /// 系统语言 → 五语映射（立项 §3 映射表）：zh 按
    /// script/地区分简繁，en/ja/ko 直映，其余回退
    /// zh-CN（与 Web 默认底一致）。
    static func systemCode() -> String {
        let id = Locale.preferredLanguages.first
            ?? "zh-Hans"
        if id.hasPrefix("zh") {
            if id.contains("Hant") || id.contains("TW")
                || id.contains("HK")
                || id.contains("MO") {
                return "zh-TW"
            }
            return "zh-CN"
        }
        if id.hasPrefix("en") { return "en-US" }
        if id.hasPrefix("ja") { return "ja-JP" }
        if id.hasPrefix("ko") { return "ko-KR" }
        return "zh-CN"
    }

    /// 存量状态判据（用户裁定）：库文件已存在，或
    /// 既有偏好键任一在位。路径与 Library.storeDir
    /// 同构但不经其访问——storeDir 访问会顺手建目
    /// 录，且本判定须赶在 Library.load 开库之前。
    private static func hasExistingState() -> Bool {
        let fm = FileManager.default
        if let sup = fm.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask).first {
            let db = sup.appendingPathComponent(
                "library/moment.db").path
            if fm.fileExists(atPath: db) { return true }
        }
        let d = UserDefaults.standard
        let sentinels = ["launchInProgress", "launchStep",
                         "lastExportTs", "lastEditTs",
                         "diagAutodel", "diagLevel"]
        return sentinels.contains {
            d.object(forKey: $0) != nil
        }
    }

    private static func loadPack(
        _ code: String) -> [String: String] {
        guard let url = Bundle.main.url(
                forResource: code,
                withExtension: "json",
                subdirectory: "lang"),
              let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: String]
        else { return [:] }
        return obj
    }

    /// 语言本名（语言页行名与设置行 meta 用；本名
    /// 不随界面语言变化）。
    static func nativeName(_ code: String) -> String {
        switch code {
        case "zh-TW": return "繁體中文"
        case "en-US": return "English"
        case "ja-JP": return "日本語"
        case "ko-KR": return "한국어"
        default: return "简体中文"
        }
    }

    /// 英文名（语言页副文案，Web 行形态同款）。
    static func englishName(_ code: String) -> String {
        switch code {
        case "zh-TW": return "Traditional Chinese"
        case "en-US": return "English"
        case "ja-JP": return "Japanese"
        case "ko-KR": return "Korean"
        default: return "Simplified Chinese"
        }
    }
}

/// 渲染串探针（fix_i18n_live_refresh，自检面回读
/// 专用）：消费面在 body 演算时把本帧实际渲染的
/// 本地化串写入此处——普通存储、无发布，写入不
/// 触发任何视图更新（与 ListView 归组缓存在求值
/// 期写账同式）；UITest 面状态据此回读「真正渲染
/// 过的值」，与查表现值（Lang.t 现读）对账即得分
/// 「渲染是否随语言即时跟随」。槽位由消费面自名，
/// 场景按槽读取。
enum RenderedLangProbe {
    private static var values: [String: String] = [:]

    static func record(_ slot: String,
                       _ value: String) {
        values[slot] = value
    }

    static func read(_ slot: String) -> String {
        values[slot] ?? ""
    }
}

/// 查表门面（各 View 经 Lang.t / Lang.tf 取文案；
/// 响应式刷新由 View 观察 LangStore 触发）。
enum Lang {
    static func t(_ key: String) -> String {
        LangStore.shared.lookup(key)
    }

    static func tf(_ key: String,
                   _ args: [String: String]) -> String {
        LangStore.shared.lookupf(key, args)
    }
}

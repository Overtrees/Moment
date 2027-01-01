// ── 岛面样式下发通道（样式扩展，
// 2027-01-01）：生效样式变更单点三面同发——
// 共享钥匙串写编码串（小组件 appex 读）、
// WidgetCenter 时间线重载、在飞实况重推
// ContentState.style（灵动岛/锁屏）。通道
// 选型实证见 docs/THEME-LAYOUT.md 岛面样式
// 节：App Group 定调不加、UserDefaults
// suite 无共享组不可达 appex，钥匙串组为
// 两端现行 entitlements 同声明面。
import Foundation
import Security
import WidgetKit

/// 共享钥匙串写单点（样式/小组件内容同
/// 形态）：更新优先、缺失新增，afterFirstUnlock
/// 使锁屏/主屏小组件可读。
func writeSharedKeychain(
    service: String, account: String,
    value: String
) {
    let base: [String: Any] = [
        kSecClass as String:
            kSecClassGenericPassword,
        kSecAttrService as String: service,
        kSecAttrAccount as String: account,
    ]
    let data = Data(value.utf8)
    let status = SecItemUpdate(
        base as CFDictionary,
        [kSecValueData as String: data]
            as CFDictionary)
    if status == errSecItemNotFound {
        var add = base
        add[kSecValueData as String] = data
        add[kSecAttrAccessible as String] =
            kSecAttrAccessibleAfterFirstUnlock
        SecItemAdd(add as CFDictionary, nil)
    }
}

/// 岛面声明（manifest.liveOps v1，开发者面
/// 2027-01-01）：插件自报步名/计数总量/图标，
/// 运行时与桥操作同账上岛；无声明认现行派生
/// （步名「插件运行」、总量调用配额、图标认
/// manifest.icon）。严校验：未知键/坏版本/
/// 越界整包拒，规范 JSON 哈希入签名 live 段。
struct BridgePluginLiveOpsDecl: Equatable {
    var step: String = ""
    var total: Int? = nil
    var icon: String = ""
    var tint: String = ""
    var isEmpty: Bool {
        step.isEmpty && total == nil
            && icon.isEmpty && tint.isEmpty
    }
    /// 严解析：nil = 不合规整包拒；缺席回空声明。
    static func parse(
        _ raw: Any?
    ) -> BridgePluginLiveOpsDecl? {
        guard let raw, !(raw is NSNull) else {
            return BridgePluginLiveOpsDecl()
        }
        guard let d = raw as? [String: Any],
              Set(d.keys).isSubset(of: [
                  "version", "step", "total",
                  "icon", "tint"]),
              (d["version"] as? NSNumber)?
                  .intValue == 1
        else { return nil }
        var out = BridgePluginLiveOpsDecl()
        if let step = d["step"] {
            guard let s = step as? String,
                  !s.isEmpty, s.count <= 40,
                  s.unicodeScalars.allSatisfy({
                      $0.value >= 0x20
                          && $0.value != 0x7f
                  })
            else { return nil }
            out.step = s
        }
        if let total = d["total"] {
            guard let n = total as? NSNumber,
                  CFGetTypeID(total as CFTypeRef)
                      != CFBooleanGetTypeID(),
                  n.doubleValue
                      == Double(n.intValue),
                  (1...100000).contains(n.intValue)
            else { return nil }
            out.total = n.intValue
        }
        if let icon = d["icon"] {
            guard let s = icon as? String,
                  !s.isEmpty, s.count <= 60,
                  s.allSatisfy({
                      $0.isLowercase || $0.isNumber
                          || $0 == "."
                  })
            else { return nil }
            out.icon = s
        }
        if let tint = d["tint"] {
            guard let s = tint as? String,
                  BridgePluginIconTint.all
                      .contains(s)
            else { return nil }
            out.tint = s
        }
        // 图标半声明拒（同 icon 段口径）。
        guard out.icon.isEmpty == out.tint.isEmpty
        else { return nil }
        return out
    }
}

enum LiveStyleChannel {
    static func publish(_ spec: LiveStyleSpec) {
        writeSharedKeychain(
            service: LiveStyleSpec.keychainService,
            account: LiveStyleSpec.keychainAccount,
            value: spec.encoded)
        WidgetCenter.shared.reloadAllTimelines()
        MomentLiveOps.shared.restyleAll()
        DiagLog.shared.log(.info,
            "OPS live style publish "
            + spec.encoded
            + " src=theme-layout")
    }

    /// 共享钥匙串读回（自检判小组件面）：
    /// 缺失/坏串回 nil，不冒充一致。
    static func readKeychain() -> String? {
        let query: [String: Any] = [
            kSecClass as String:
                kSecClassGenericPassword,
            kSecAttrService as String:
                LiveStyleSpec.keychainService,
            kSecAttrAccount as String:
                LiveStyleSpec.keychainAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String:
                kSecMatchLimitOne,
        ]
        var out: CFTypeRef?
        guard SecItemCopyMatching(
            query as CFDictionary, &out)
            == errSecSuccess,
            let data = out as? Data
        else { return nil }
        return String(data: data, encoding: .utf8)
    }

    /// 三面样式自检单点（桥 live_style_check）：
    /// 生效规格 vs 钥匙串读回（小组件面）vs
    /// 在飞实况样式串（岛/锁屏面）逐值对账；
    /// 回落内建单独判读不算不一致。决策行
    /// 分责：keychain 面/实况面/回落态。
    static func selfCheck() -> [String: Any] {
        let effective = ThemeLayoutStore.shared
            .effectiveLive
        let audit = MomentLiveOps.shared
            .liveStyleAudit()
        let keychain = readKeychain()
        let keychainOk = keychain == effective.encoded
        let liveOk = audit.style == effective.encoded
        let fallenBack = effective.isDefault
        let verdict = keychainOk && liveOk
            ? (fallenBack ? "fallback" : "consistent")
            : "mismatch"
        DiagLog.shared.log(.info,
            "OPS live style check verdict=\(verdict) "
            + "keychainOk=\(keychainOk) "
            + "liveOk=\(liveOk) "
            + "sessions=\(audit.sessions) "
            + "style=\(effective.encoded) "
            + "src=live-style-check")
        return [
            "verdict": verdict,
            "effective": effective.encoded,
            "keychain": keychain ?? "",
            "keychainOk": keychainOk,
            "liveStyle": audit.style,
            "liveOk": liveOk,
            "sessions": audit.sessions,
            "fallenBack": fallenBack,
        ]
    }
}

// ── 小组件内容通道（内容型，2027-01-01）：
// app 内选择单源（后台任务页通知组），快照
// 经共享钥匙串下发 appex（与样式同形态）；
// 发布认 touchMemos 漏斗+天气变化+选择变更
// 三点，内容不变不重写不重载（防钥匙串与
// 时间线空转）。锁定篇与待删篇不入快照。
enum WidgetContentChannel {
    static let kindKey = "moment.widgetContentKind"
    static var selectedKind: String {
        let raw = UserDefaults.standard
            .string(forKey: kindKey) ?? "recent"
        return WidgetContentSnapshot.kinds
            .contains(raw) ? raw : "recent"
    }
    static func select(
        _ kind: String, library: Library?
    ) {
        guard WidgetContentSnapshot.kinds
            .contains(kind) else { return }
        UserDefaults.standard.set(
            kind, forKey: kindKey)
        if let library { publish(library: library) }
    }

    /// 快照组装单源：小组件下发与插件详情
    /// 预览同认此函数，所见即所得。
    static func snapshot(
        library: Library?
    ) -> WidgetContentSnapshot {
        let kind = selectedKind
        var s = WidgetContentSnapshot(kind: kind)
        let visible = (library?.memos ?? [])
            .filter { $0.deletedAtMs == nil }
        switch kind {
        case "recent":
            s.heading = Lang.t(
                "bridge.widget_recent")
            s.emptyText = Lang.t(
                "bridge.widget_recent_empty")
            let recent = visible
                .filter { !$0.locked }
                .sorted {
                    $0.updatedDate > $1.updatedDate
                }
            if let first = recent.first {
                s.title = first.title
                s.noteId = first.id
                s.lines = recent.dropFirst()
                    .prefix(3).map(\.title)
            }
        case "todo":
            s.heading = Lang.t("bridge.widget_todo")
            s.emptyText = Lang.t(
                "bridge.widget_todo_empty")
            var items: [(String, String)] = []
            for memo in visible where !memo.locked {
                for block in memo.blocks
                where block.type == "todo"
                    && !block.checked
                    && !block.text.isEmpty {
                    items.append((block.text, memo.id))
                }
            }
            if let first = items.first {
                s.title = first.0
                s.noteId = first.1
                s.lines = items.dropFirst()
                    .prefix(3).map(\.0)
            }
            if items.count > 4 {
                s.footer = Lang.tf(
                    "bridge.widget_todo_more",
                    ["n": "\(items.count - 4)"])
            }
        case "weather":
            s.heading = Lang.t(
                "bridge.widget_weather")
            s.emptyText = Lang.t(
                "bridge.widget_weather_empty")
            if let now = WeatherService.shared.now {
                s.temp = now.temp
                s.city = now.city
                s.condition = now.displayText
                s.title = now.city
            }
        default:
            s.heading = "Moment"
            s.footer = Lang.t(
                "bridge.widget_new_note")
        }
        return s
    }

    /// 小组件图库注册判别行（2027-01-01
    /// 314 真机图库无 Moment，前缀对齐已做
    /// 仍不见）：每启动首发时一行定责——
    /// appex 在装机包内在位与否（签名通道
    /// 剥离）、appex/main bundle id 实值
    /// （签名改写）、WidgetCenter 已装配置
    /// 数（系统已注册且用户已添加）。三值
    /// 齐读：appex 缺=签名剥离；appex 在位
    /// 且 id 前缀齐而配置恒 0 且图库无=
    /// 系统未注册/图库缓存未刷新。
    private static var probed = false
    private static func probeRegistration() {
        guard !probed else { return }
        probed = true
        let mainId = Bundle.main
            .bundleIdentifier ?? "?"
        let plugIns = Bundle.main.bundleURL
            .appendingPathComponent("PlugIns")
        let appexURL = plugIns
            .appendingPathComponent(
                "MomentLiveOpsWidget.appex")
        let appex = Bundle(url: appexURL)
        let appexId = appex?.bundleIdentifier
            ?? "absent"
        let appexVer = appex?.infoDictionary?[
            "CFBundleVersion"] as? String ?? "?"
        WidgetCenter.shared
            .getCurrentConfigurations { result in
            let n = (try? result.get())?.count
                ?? -1
            DiagLog.shared.log(.info,
                "OPS widget register probe"
                + " main=\(mainId)"
                + " appex=\(appexId)"
                + " appexVer=\(appexVer)"
                + " installed=\(n)"
                + " src=widget-register")
        }
    }

    private static var lastEncoded = ""
    static func publish(library: Library) {
        probeRegistration()
        let snap = snapshot(library: library)
        let raw = snap.encoded
        guard raw != lastEncoded else { return }
        lastEncoded = raw
        writeSharedKeychain(
            service: WidgetContentSnapshot
                .keychainService,
            account: WidgetContentSnapshot
                .keychainAccount,
            value: raw)
        WidgetCenter.shared.reloadAllTimelines()
        DiagLog.shared.log(.info,
            "OPS widget content publish kind="
            + snap.kind
            + " empty=\(snap.isEmpty)"
            + " src=widget-content")
    }
}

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

enum LiveStyleChannel {
    static func publish(_ spec: LiveStyleSpec) {
        writeKeychain(spec.encoded)
        WidgetCenter.shared.reloadAllTimelines()
        MomentLiveOps.shared.restyleAll()
        DiagLog.shared.log(.info,
            "OPS live style publish "
            + spec.encoded
            + " src=theme-layout")
    }

    private static func writeKeychain(
        _ value: String
    ) {
        let base: [String: Any] = [
            kSecClass as String:
                kSecClassGenericPassword,
            kSecAttrService as String:
                LiveStyleSpec.keychainService,
            kSecAttrAccount as String:
                LiveStyleSpec.keychainAccount,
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
}

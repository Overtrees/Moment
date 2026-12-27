import Foundation

// 主 App -> 扩展：运行插件脚本。mode: normal / loop / memory
@objc protocol SpikeExtensionProtocol {
    func run(mode: String, withReply reply: @escaping (String) -> Void)
    func ping(withReply reply: @escaping (String) -> Void)
}

// 扩展 -> 主 App：宿主工具面（moment.call 的跨进程形态）
@objc protocol SpikeHostProtocol {
    func call(tool: String, argsJSON: String, withReply reply: @escaping (String) -> Void)
    func log(message: String)
}

enum SpikeIDs {
    static let hostBundleID = "com.canopies.moment.spike"
    static let pointName = "PluginHost"
}

func physFootprintMB() -> Double {
    var info = task_vm_info_data_t()
    var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<integer_t>.size)
    let kr = withUnsafeMutablePointer(to: &info) {
        $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
            task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
        }
    }
    guard kr == KERN_SUCCESS else { return -1 }
    return Double(info.phys_footprint) / 1_048_576.0
}

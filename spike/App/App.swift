import SwiftUI
import ExtensionFoundation

extension AppExtensionPoint {
    @Definition
    static var pluginHost: AppExtensionPoint {
        Name("PluginHost")
    }
}

@main
struct SpikeApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

final class HostService: NSObject, SpikeHostProtocol {
    var onLog: ((String) -> Void)?
    func call(tool: String, argsJSON: String, withReply reply: @escaping (String) -> Void) {
        reply(argsJSON) // echo 工具：原样回，验往返完整性
    }
    func log(message: String) { onLog?(message) }
}

@MainActor
final class Model: ObservableObject {
    @Published var lines: [String] = []
    private var process: AppExtensionProcess?
    private var connection: NSXPCConnection?
    private var proxy: SpikeExtensionProtocol?
    private let hostService = HostService()

    init() {
        hostService.onLog = { [weak self] msg in
            Task { @MainActor in self?.add("ext log: \(msg)") }
        }
        add("host bundleID=\(Bundle.main.bundleIdentifier ?? "?")")
        add("先点「发现并拉起」，再依次测正常/死循环/内存")
    }

    func add(_ s: String) {
        let t = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
        lines.append("[\(t)] \(s)")
    }

    func discover() async {
        do {
            let monitor = try await AppExtensionPoint.Monitor(appExtensionPoint: .pluginHost)
            let identities = monitor.identities
            add("发现 identities=\(identities.count) \(identities.map { $0.bundleIdentifier }.joined(separator: ","))")
            guard let identity = identities.first else {
                add("FAIL 扩展未被发现（签名/改名绑定判据）")
                return
            }
            let start = Date()
            let proc = try await AppExtensionProcess(configuration: .init(appExtensionIdentity: identity, onInterruption: { [weak self] in
                Task { @MainActor in self?.add("onInterruption 扩展进程已终止") }
            }))
            process = proc
            let conn = try proc.makeXPCConnection()
            conn.exportedObject = hostService
            conn.exportedInterface = NSXPCInterface(with: SpikeHostProtocol.self)
            conn.remoteObjectInterface = NSXPCInterface(with: SpikeExtensionProtocol.self)
            conn.resume()
            connection = conn
            proxy = conn.remoteObjectProxyWithErrorHandler { [weak self] err in
                Task { @MainActor in self?.add("proxy error: \(err.localizedDescription)") }
            } as? SpikeExtensionProtocol
            add("拉起成功 coldMs=\(String(format: "%.0f", Date().timeIntervalSince(start) * 1000))")
            ping()
        } catch {
            add("FAIL 发现/拉起 error: \(error)")
        }
    }

    func ping() {
        proxy?.ping { [weak self] r in Task { @MainActor in self?.add("ping \(r)") } }
    }

    func run(_ mode: String) {
        guard let proxy else { add("未拉起，先发现"); return }
        let start = Date()
        add("run \(mode) 开始")
        proxy.run(mode: mode) { [weak self] r in
            Task { @MainActor in
                self?.add("run 回 \(r) wallMs=\(String(format: "%.0f", Date().timeIntervalSince(start) * 1000))")
            }
        }
        if mode == "loop" {
            Task {
                try? await Task.sleep(for: .seconds(5))
                add("watchdog 5s 到，执行 invalidate")
                invalidate()
            }
        }
    }

    func invalidate() {
        let start = Date()
        connection?.invalidate()
        process?.invalidate()
        connection = nil; process = nil; proxy = nil
        add("invalidate 已调用 ms=\(String(format: "%.0f", Date().timeIntervalSince(start) * 1000))，观察 onInterruption 与发热，再点发现重跑正常")
    }
}

struct ContentView: View {
    @StateObject var model = Model()
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("插件进程隔离 Spike").font(.title2).bold()
            HStack {
                Button("发现并拉起") { Task { await model.discover() } }
                Button("Ping") { model.ping() }
            }
            HStack {
                Button("正常 200 次") { model.run("normal") }
                Button("死循环") { model.run("loop") }
            }
            HStack {
                Button("内存探针") { model.run("memory") }
                Button("Invalidate") { model.invalidate() }
            }
            ScrollView {
                Text(model.lines.joined(separator: "\n"))
                    .font(.system(.footnote, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
        }
        .padding()
    }
}

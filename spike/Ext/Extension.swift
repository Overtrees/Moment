import Foundation
import ExtensionFoundation
import JavaScriptCore

@main
struct SpikePluginExtension: AppExtension {
    @AppExtensionPoint.Bind
    var boundAppExtensionPoint: AppExtensionPoint {
        AppExtensionPoint.Identifier(host: "com.canopies.moment.spike", name: "PluginHost")
    }

    var configuration: some AppExtensionConfiguration {
        ConnectionHandler(onConnection: { connection in
            let service = ExtensionService()
            service.connection = connection
            connection.exportedObject = service
            connection.exportedInterface = NSXPCInterface(with: SpikeExtensionProtocol.self)
            connection.remoteObjectInterface = NSXPCInterface(with: SpikeHostProtocol.self)
            connection.resume()
            return true
        })
    }
}

final class ExtensionService: NSObject, SpikeExtensionProtocol, @unchecked Sendable {
    var connection: NSXPCConnection?
    private var held: [Data] = []

    func ping(withReply reply: @escaping (String) -> Void) {
        reply("pid=\(ProcessInfo.processInfo.processIdentifier) footprintMB=\(String(format: "%.1f", physFootprintMB()))")
    }

    func run(mode: String, withReply reply: @escaping (String) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async { [self] in
            let start = Date()
            let before = physFootprintMB()
            let result: String
            switch mode {
            case "loop":
                result = runScript("moment.log('loop start'); while (true) {}")
            case "memory":
                result = memoryProbe()
            default:
                result = runScript("""
                let n = 0;
                for (let i = 0; i < 200; i++) {
                  const r = moment.call('echo', JSON.stringify({i: i}));
                  if (JSON.parse(r).i === i) n++;
                }
                moment.log('normal done n=' + n);
                'ok n=' + n;
                """)
            }
            let ms = Date().timeIntervalSince(start) * 1000
            reply("mode=\(mode) pid=\(ProcessInfo.processInfo.processIdentifier) ms=\(String(format: "%.1f", ms)) footprintMB \(String(format: "%.1f", before))->\(String(format: "%.1f", physFootprintMB())) result=\(result)")
        }
    }

    private func memoryProbe() -> String {
        var steps: [String] = []
        for step in 1...20 {
            var chunk = Data(count: 10 * 1_048_576)
            chunk.withUnsafeMutableBytes { ptr in
                if let base = ptr.baseAddress { memset(base, Int32(step), ptr.count) }
            }
            held.append(chunk)
            steps.append("\(step * 10)MB:\(String(format: "%.0f", physFootprintMB()))")
        }
        return "held200MB " + steps.joined(separator: " ")
    }

    private func runScript(_ source: String) -> String {
        guard let ctx = JSContext() else { return "no-jscontext" }
        let host = connection?.remoteObjectProxyWithErrorHandler { _ in } as? SpikeHostProtocol
        let moment = JSValue(newObjectIn: ctx)!
        let callBlock: @convention(block) (String, String) -> String = { tool, args in
            let sem = DispatchSemaphore(value: 0)
            var out = "no-host"
            host?.call(tool: tool, argsJSON: args) { r in out = r; sem.signal() }
            _ = sem.wait(timeout: .now() + 10)
            return out
        }
        let logBlock: @convention(block) (String) -> Void = { msg in host?.log(message: msg) }
        let confirmBlock: @convention(block) (String) -> Bool = { _ in true }
        moment.setObject(callBlock, forKeyedSubscript: "call" as NSString)
        moment.setObject(logBlock, forKeyedSubscript: "log" as NSString)
        moment.setObject(confirmBlock, forKeyedSubscript: "confirm" as NSString)
        ctx.setObject(moment, forKeyedSubscript: "moment" as NSString)
        let value = ctx.evaluateScript(source)
        if let exc = ctx.exception { return "exception: \(exc)" }
        return value?.toString() ?? "nil"
    }
}

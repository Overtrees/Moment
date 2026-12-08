// ── 多选导出核心（impl_list_multiselect）：条目名
// 去重、MD 合并与 ZIP 写出规则全单源在 core（Phase
// 3 A3 去重/合并；低风险消融 ZIP 写出下沉），本文件
// 只留 FFI 适配。ZIP 口径：STORED 条目、UTF-8 名
// 旗、固定时间戳——同输入同字节，清单可逐项对账
// （core zip_store::build_zip，金值字节由 core 单测
// 锁原手写段实跑形）。
import Foundation

enum MultiExportCore {

    /// 条目名去重适配（Phase 3 A3 单源）：规则在
    /// core dedupe_filenames，经 FFI JSON 数组往返；
    /// 解码失败/条数不符回退原名序（不丢条目）。
    static func dedupeFileNames(
        _ names: [String]) -> [String] {
        guard let data = try? JSONEncoder().encode(names),
              let json = String(data: data, encoding: .utf8),
              let outData = dedupeFilenamesJson(
                namesJson: json).data(using: .utf8),
              let out = try? JSONDecoder().decode(
                [String].self, from: outData),
              out.count == names.count
        else { return names }
        return out
    }

    /// MD 合并适配（Phase 3 A3 单源）：规则在 core
    /// merged_markdown，经 FFI JSON 数组入参。
    static func mergedMarkdown(
        documents: [String]) -> String {
        guard let data = try? JSONEncoder()
                .encode(documents),
              let json = String(data: data, encoding: .utf8)
        else { return "" }
        return mergedMarkdownJson(documentsJson: json)
    }

    /// ZIP 写出适配（低风险消融单源）：规则在 core
    /// zip_store::build_zip，经 FFI 平行数组入参；
    /// 写出失败（越界）回空 Data 并记 Diag（决策记
    /// 行：空包断点可读，不静默；合法空包为 22 字
    /// 节结束记录、非空）。
    static func zipData(
        entries: [(name: String, data: Data)]) -> Data {
        let out = multiExportZip(
            names: entries.map(\.name),
            datas: entries.map(\.data))
        if out.isEmpty {
            DiagLog.shared.log(.error,
                "APP multi export zip failed "
                + "entries=\(entries.count)")
        }
        return out
    }
}

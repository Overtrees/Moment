// ── 多选导出核心（impl_list_multiselect）：条目名
// 去重、MD 合并与 ZIP 容器写出规则单源全在 core
// （Phase 3 A3 去重/合并、A6 ZIP 写出下沉），本
// 文件只留 FFI 适配。ZIP 产物形态随 core 口径：
// deflate 压缩、条目序 = 入参序（旧本地 STORED
// 写出与 CRC 表已退役，解压内容逐值等价）。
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

    /// ZIP 写出适配（A6 单源）：规则在 core
    /// zip_store::build_zip，经 FFI 平行数组入参；
    /// 写失败回空 Data 并记 Diag（旧本地写出恒成
    /// 功、无失败面；core 失败只剩内存/条目异常，
    /// 空包出口由消费方 finishMultiExport 呈现，
    /// 不静默产半包）。
    static func zipData(
        entries: [(name: String, data: Data)]) -> Data {
        do {
            return try buildZip(
                names: entries.map { $0.name },
                datas: entries.map { $0.data })
        } catch {
            DiagLog.shared.log(.error,
                "多选导出 zip 写出失败 entries="
                + "\(entries.count)")
            return Data()
        }
    }
}

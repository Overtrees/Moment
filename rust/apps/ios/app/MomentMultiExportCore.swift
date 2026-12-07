// ── 多选导出核心（impl_list_multiselect）：ZIP 写
// 出（STORED 条目、UTF-8 名旗、固定时间戳——同输
// 入同字节，清单可逐项对账）本体在本文件；条目名
// 去重与 MD 合并规则单源在 core（Phase 3 A3），
// 本文件只留 FFI JSON 适配。verify [218] 宿主表
// 驱动只断言 ZIP 面（去重/合并由 core 单测守）。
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
}

// ── ZIP-CORE-BEGIN ──
// ZIP 写出纯核心段（verify [218] MS218-11 抽段宿主
// 实跑：本段只依赖 Foundation，抽段时门禁补 enum
// 声明；去重/合并适配在上段、规则在 core）。
extension MultiExportCore {
    /// ZIP 写出（STORED 无压缩）：本地头 + 中央目
    /// 录 + 结束记录；时间戳钉 1980-01-01（DOS 纪
    /// 元）令产物字节只由条目名与内容决定。条目名
    /// 以 UTF-8 写并置 bit 11 旗。MD/HTML 条目是文
    /// 本、PDF 条目已是压缩流，STORED 的体积代价可
    /// 接受；备份 ZIP 是另一条链（core 侧），本写出
    /// 只服务多选导出容器，不复用备份格式。
    static func zipData(
        entries: [(name: String, data: Data)]) -> Data {
        var out = Data()
        var central = Data()
        for entry in entries {
            let nameBytes = [UInt8](entry.name.utf8)
            let crc = crc32(entry.data)
            let size = UInt32(entry.data.count)
            let offset = UInt32(out.count)
            // 本地文件头。
            appendU32(&out, 0x0403_4b50)
            appendU16(&out, 20)          // 解压版本
            appendU16(&out, 0x0800)      // UTF-8 名旗
            appendU16(&out, 0)           // STORED
            appendU16(&out, 0)           // 时间
            appendU16(&out, 0x21)        // 日期 1980-01-01
            appendU32(&out, crc)
            appendU32(&out, size)        // 压缩后
            appendU32(&out, size)        // 原始
            appendU16(&out, UInt16(nameBytes.count))
            appendU16(&out, 0)           // 扩展字段长
            out.append(contentsOf: nameBytes)
            out.append(entry.data)
            // 中央目录条目。
            appendU32(&central, 0x0201_4b50)
            appendU16(&central, 20)      // 制作版本
            appendU16(&central, 20)      // 解压版本
            appendU16(&central, 0x0800)
            appendU16(&central, 0)
            appendU16(&central, 0)
            appendU16(&central, 0x21)
            appendU32(&central, crc)
            appendU32(&central, size)
            appendU32(&central, size)
            appendU16(&central, UInt16(nameBytes.count))
            appendU16(&central, 0)       // 扩展字段
            appendU16(&central, 0)       // 注释
            appendU16(&central, 0)       // 磁盘号
            appendU16(&central, 0)       // 内部属性
            appendU32(&central, 0)       // 外部属性
            appendU32(&central, offset)  // 本地头偏移
            central.append(contentsOf: nameBytes)
        }
        let centralOffset = UInt32(out.count)
        out.append(central)
        // 结束记录。
        appendU32(&out, 0x0605_4b50)
        appendU16(&out, 0)
        appendU16(&out, 0)
        appendU16(&out, UInt16(entries.count))
        appendU16(&out, UInt16(entries.count))
        appendU32(&out, UInt32(central.count))
        appendU32(&out, centralOffset)
        appendU16(&out, 0)               // 注释长
        return out
    }

    /// CRC-32（IEEE，zip/备份同表）：查表法，表在
    /// 首次调用时构建（静态常量，线程安全初始化）。
    static func crc32(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xFFFF_FFFF
        for byte in data {
            let idx = Int((crc ^ UInt32(byte)) & 0xFF)
            crc = multiExportCrcTable[idx] ^ (crc >> 8)
        }
        return crc ^ 0xFFFF_FFFF
    }

    private static func appendU16(
        _ data: inout Data, _ value: UInt16) {
        data.append(UInt8(value & 0xFF))
        data.append(UInt8((value >> 8) & 0xFF))
    }

    private static func appendU32(
        _ data: inout Data, _ value: UInt32) {
        data.append(UInt8(value & 0xFF))
        data.append(UInt8((value >> 8) & 0xFF))
        data.append(UInt8((value >> 16) & 0xFF))
        data.append(UInt8((value >> 24) & 0xFF))
    }
}

/// CRC-32 查表（文件域常量：extension 不许存
/// 储属性，表本体移此、首次访问构建）。
private let multiExportCrcTable: [UInt32] = {
    (0..<256).map { i -> UInt32 in
        var c = UInt32(i)
        for _ in 0..<8 {
            c = (c & 1) != 0
                ? 0xEDB8_8320 ^ (c >> 1) : c >> 1
        }
        return c
    }
}()
// ── ZIP-CORE-END ──

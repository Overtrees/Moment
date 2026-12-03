// ── 多选导出的纯核心（impl_list_multiselect）：
// ZIP 写出（STORED 条目、UTF-8 名旗、固定时间戳
// ——同输入同字节，清单可逐项对账）、条目名去重
// （同名后篇加「 (n)」后缀，Finder 同式）、MD 合
// 并拼接（逐篇文档以 --- 分隔、顺序不移）。本文件
// 只依赖 Foundation：verify [218] 以宿主表驱动直
// 接编译本文件断言三面（清单/去重/合并），不经 UI。
import Foundation

enum MultiExportCore {

    /// 条目名去重：输入为已过 ExportFormat.fileName
    /// 的成品名（含扩展名）；首个同名原样，其后同
    /// 名在扩展名前插「 (2)」「 (3)」…，与已用名冲
    /// 突则继续递增——输出与输入同序、同数、互异。
    static func dedupeFileNames(
        _ names: [String]) -> [String] {
        var used = Set<String>()
        var out: [String] = []
        out.reserveCapacity(names.count)
        for name in names {
            if used.insert(name).inserted {
                out.append(name)
                continue
            }
            let (base, ext) = splitExt(name)
            var n = 2
            var candidate = "\(base) (\(n))\(ext)"
            while !used.insert(candidate).inserted {
                n += 1
                candidate = "\(base) (\(n))\(ext)"
            }
            out.append(candidate)
        }
        return out
    }

    /// 扩展名切分（最后一个点后为扩展名；无点或点
    /// 在首位时整体为 base）。
    static func splitExt(
        _ name: String) -> (base: String, ext: String) {
        guard let idx = name.lastIndex(of: "."),
              idx != name.startIndex else {
            return (name, "")
        }
        return (String(name[..<idx]), String(name[idx...]))
    }

    /// MD 合并：逐篇完整文档（各自以标题分段）顺
    /// 序拼接，篇间 --- 分隔行，文末恰一个换行。
    static func mergedMarkdown(
        documents: [String]) -> String {
        let parts = documents.map {
            $0.trimmingCharacters(
                in: .whitespacesAndNewlines)
        }.filter { !$0.isEmpty }
        guard !parts.isEmpty else { return "" }
        return parts.joined(separator: "\n\n---\n\n")
            + "\n"
    }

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
            crc = crcTable[idx] ^ (crc >> 8)
        }
        return crc ^ 0xFFFF_FFFF
    }

    private static let crcTable: [UInt32] = {
        (0..<256).map { i -> UInt32 in
            var c = UInt32(i)
            for _ in 0..<8 {
                c = (c & 1) != 0
                    ? 0xEDB8_8320 ^ (c >> 1) : c >> 1
            }
            return c
        }
    }()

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

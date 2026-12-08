//! 通用 ZIP 写出单源（多选导出容器，impl_list_multiselect；
//! 低风险消融下沉）：条目名 + 字节 → 确定性 ZIP 字节，
//! 双端共用同一写出——Web 直调 [`build_zip`]，iOS 经 FFI
//! `multi_export_zip` 消费。原 iOS `MultiExportCore.zipData`
//! 手写 STORED 段（~95 行）与 Web zip crate deflate 写出
//! 双实现退役，口径同步为 iOS 现行确定性形：STORED 无
//! 压缩、UTF-8 名旗（bit 11）、时间戳钉 1980-01-01
//! （DOS 纪元）——同输入同字节，清单可逐项对账，产物
//! 字节只由条目名与内容决定。MD/HTML 条目是文本、PDF
//! 条目已是压缩流，STORED 的体积代价可接受（iOS 现行
//! 裁定，Web 同步此口径）。
//! 备份 ZIP 是另一条链（backup_zip 的格式/校验/清单语
//! 义专属备份），本模块只做无语义的容器写出，不复用
//! 备份格式；读回校验由消费方（解压工具 / 探针
//! zipfile）承担。条目顺序 = 入参顺序（清单对账以此
//! 为准）。

/// CRC-32（IEEE，zip/备份同表）：查表法，表在编译期
/// 构建。校验向量 "123456789" → 0xCBF43926。
pub fn crc32(data: &[u8]) -> u32 {
    const TABLE: [u32; 256] = {
        let mut table = [0u32; 256];
        let mut i = 0;
        while i < 256 {
            let mut c = i as u32;
            let mut k = 0;
            while k < 8 {
                c = if c & 1 != 0 {
                    0xEDB8_8320 ^ (c >> 1)
                } else {
                    c >> 1
                };
                k += 1;
            }
            table[i] = c;
            i += 1;
        }
        table
    };
    let mut crc: u32 = 0xFFFF_FFFF;
    for &byte in data {
        let idx = ((crc ^ u32::from(byte)) & 0xFF) as usize;
        crc = TABLE[idx] ^ (crc >> 8);
    }
    crc ^ 0xFFFF_FFFF
}

/// 把条目集写成确定性 ZIP 字节（STORED）：本地头 +
/// 中央目录 + 结束记录，逐字节与原 iOS 手写段同形。
/// 任一条目越界（条目数/名长超 u16、数据/偏移超
/// u32）整体失败（不产半包）：消费方只会拿到完整容
/// 器或错误。原 Swift 段越界时 UInt16/UInt32 转换
/// trap，下沉后改错误回落（行为收紧、非放宽）。
pub fn build_zip(entries: &[(String, Vec<u8>)]) -> Result<Vec<u8>, String> {
    let count = u16::try_from(entries.len())
        .map_err(|_| format!("zip entries {} over u16", entries.len()))?;
    let mut out: Vec<u8> = Vec::new();
    let mut central: Vec<u8> = Vec::new();
    for (name, data) in entries {
        let name_bytes = name.as_bytes();
        let name_len = u16::try_from(name_bytes.len())
            .map_err(|_| format!("zip name {name} over u16"))?;
        let size = u32::try_from(data.len())
            .map_err(|_| format!("zip entry {name} over u32"))?;
        let offset = u32::try_from(out.len())
            .map_err(|_| "zip offset over u32".to_string())?;
        let crc = crc32(data);
        // 本地文件头。
        out.extend_from_slice(&0x0403_4b50u32.to_le_bytes());
        out.extend_from_slice(&20u16.to_le_bytes()); // 解压版本
        out.extend_from_slice(&0x0800u16.to_le_bytes()); // UTF-8 名旗
        out.extend_from_slice(&0u16.to_le_bytes()); // STORED
        out.extend_from_slice(&0u16.to_le_bytes()); // 时间
        out.extend_from_slice(&0x21u16.to_le_bytes()); // 日期 1980-01-01
        out.extend_from_slice(&crc.to_le_bytes());
        out.extend_from_slice(&size.to_le_bytes()); // 压缩后
        out.extend_from_slice(&size.to_le_bytes()); // 原始
        out.extend_from_slice(&name_len.to_le_bytes());
        out.extend_from_slice(&0u16.to_le_bytes()); // 扩展字段长
        out.extend_from_slice(name_bytes);
        out.extend_from_slice(data);
        // 中央目录条目。
        central.extend_from_slice(&0x0201_4b50u32.to_le_bytes());
        central.extend_from_slice(&20u16.to_le_bytes()); // 制作版本
        central.extend_from_slice(&20u16.to_le_bytes()); // 解压版本
        central.extend_from_slice(&0x0800u16.to_le_bytes());
        central.extend_from_slice(&0u16.to_le_bytes());
        central.extend_from_slice(&0u16.to_le_bytes());
        central.extend_from_slice(&0x21u16.to_le_bytes());
        central.extend_from_slice(&crc.to_le_bytes());
        central.extend_from_slice(&size.to_le_bytes());
        central.extend_from_slice(&size.to_le_bytes());
        central.extend_from_slice(&name_len.to_le_bytes());
        central.extend_from_slice(&0u16.to_le_bytes()); // 扩展字段
        central.extend_from_slice(&0u16.to_le_bytes()); // 注释
        central.extend_from_slice(&0u16.to_le_bytes()); // 磁盘号
        central.extend_from_slice(&0u16.to_le_bytes()); // 内部属性
        central.extend_from_slice(&0u32.to_le_bytes()); // 外部属性
        central.extend_from_slice(&offset.to_le_bytes()); // 本地头偏移
        central.extend_from_slice(name_bytes);
    }
    let central_offset =
        u32::try_from(out.len()).map_err(|_| "zip offset over u32".to_string())?;
    let central_len =
        u32::try_from(central.len()).map_err(|_| "zip central over u32".to_string())?;
    out.extend_from_slice(&central);
    // 结束记录。
    out.extend_from_slice(&0x0605_4b50u32.to_le_bytes());
    out.extend_from_slice(&0u16.to_le_bytes());
    out.extend_from_slice(&0u16.to_le_bytes());
    out.extend_from_slice(&count.to_le_bytes());
    out.extend_from_slice(&count.to_le_bytes());
    out.extend_from_slice(&central_len.to_le_bytes());
    out.extend_from_slice(&central_offset.to_le_bytes());
    out.extend_from_slice(&0u16.to_le_bytes()); // 注释长
    Ok(out)
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Read;

    fn hex(bytes: &[u8]) -> String {
        bytes.iter().map(|b| format!("{b:02x}")).collect()
    }

    #[test]
    fn zip_crc32_vector() {
        // IEEE CRC-32 标准校验向量 + 空输入（负对照：
        // 改一字节 CRC 必变）。
        assert_eq!(crc32(b"123456789"), 0xCBF4_3926);
        assert_eq!(crc32(b""), 0);
        assert_ne!(crc32(b"123456788"), 0xCBF4_3926);
    }

    #[test]
    fn zip_golden_bytes_match_retired_swift_writer() {
        // 金值 = 下沉前 iOS MultiExportCore.zipData 抽段
        // 宿主实跑字节（2026-12-08 消融批抓取）：core
        // 写出须逐字节相等，确定性口径同步以此为准。
        assert_eq!(
            hex(&build_zip(&[]).unwrap()),
            "504b0506000000000000000000000000000000000000"
        );
        let two = vec![
            ("甲.md".to_string(), "# 甲\n".as_bytes().to_vec()),
            ("b.html".to_string(), b"<p>x</p>".to_vec()),
        ];
        assert_eq!(
            hex(&build_zip(&two).unwrap()),
            concat!(
                "504b030414000008000000002100b6b5af76060000000600",
                "000006000000e794b22e6d642320e794b20a504b03041400",
                "00080000000021003aa648cb080000000800000006000000",
                "622e68746d6c3c703e783c2f703e504b0102140014000008",
                "000000002100b6b5af760600000006000000060000000000",
                "000000000000000000000000e794b22e6d64504b01021400",
                "140000080000000021003aa648cb08000000080000000600",
                "0000000000000000000000002a000000622e68746d6c504b",
                "0506000000000200020068000000560000000000",
            )
        );
        let one_empty = vec![("e.txt".to_string(), Vec::new())];
        assert_eq!(
            hex(&build_zip(&one_empty).unwrap()),
            concat!(
                "504b03041400000800000000210000000000000000000000",
                "000005000000652e747874504b0102140014000008000000",
                "002100000000000000000000000000050000000000000000",
                "000000000000000000652e747874504b0506000000000100",
                "010033000000230000000000",
            )
        );
    }

    #[test]
    fn zip_roundtrip_names_contents_order() {
        let entries = vec![
            ("甲.md".to_string(), "# 甲\n".as_bytes().to_vec()),
            ("b.html".to_string(), b"<p>x</p>".to_vec()),
        ];
        let bytes = build_zip(&entries).expect("build");
        // 确定性：同输入二次写出逐字节相等（时间戳钉
        // 死、无随机面）。
        assert_eq!(bytes, build_zip(&entries).expect("rebuild"));
        let mut archive =
            zip::ZipArchive::new(std::io::Cursor::new(bytes)).expect("open");
        assert_eq!(archive.len(), 2);
        let names: Vec<String> = archive.file_names().map(|s| s.to_string()).collect();
        assert_eq!(names, vec!["甲.md".to_string(), "b.html".to_string()]);
        let mut s = String::new();
        archive
            .by_name("甲.md")
            .expect("entry")
            .read_to_string(&mut s)
            .expect("read");
        assert_eq!(s, "# 甲\n");
        // STORED 口径锁：条目压缩法恒 Stored（Web 原
        // deflate 口径已同步退役，复活即红）。
        assert_eq!(
            archive.by_name("b.html").unwrap().compression(),
            zip::CompressionMethod::Stored
        );
    }

    #[test]
    fn zip_empty_entries_yield_valid_empty_archive() {
        let bytes = build_zip(&[]).expect("build");
        let archive =
            zip::ZipArchive::new(std::io::Cursor::new(bytes)).expect("open");
        assert_eq!(archive.len(), 0);
    }

    #[test]
    fn zip_oversize_name_fails_whole_package() {
        // 名长超 u16 整体失败不产半包（负对照：恰
        // u16 上限名可写）。
        let long = "a".repeat(usize::from(u16::MAX) + 1);
        assert!(build_zip(&[(long, Vec::new())]).is_err());
        let max = "a".repeat(usize::from(u16::MAX));
        assert!(build_zip(&[(max, Vec::new())]).is_ok());
    }
}

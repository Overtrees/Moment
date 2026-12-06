//! 通用 ZIP 写出（多选导出容器，impl_list_multiselect）：
//! 条目名 + 字节 → 标准 ZIP（deflate），供 Web 多选导出
//! 把每篇成品文件打包为一个容器。备份 ZIP 是另一条链
//! （backup_zip 的格式/校验/清单语义专属备份），本模块
//! 只做无语义的容器写出，不复用备份格式；读回校验由
//! 消费方（浏览器下载后解压 / 探针 zipfile）承担。
//! 与 backup_zip 写侧同用 zip crate 的 deflate 后端
//! （纯 Rust、wasm 可用），条目顺序 = 入参顺序（清单
//! 对账以此为准）。

use std::io::Write;

/// 把条目集写成 ZIP 字节。任一条目写失败整体失败
/// （不产半包）：消费方只会拿到完整容器或错误。
pub fn build_zip(entries: &[(String, Vec<u8>)]) -> Result<Vec<u8>, String> {
    let mut writer = zip::ZipWriter::new(std::io::Cursor::new(Vec::new()));
    let opts = zip::write::SimpleFileOptions::default()
        .compression_method(zip::CompressionMethod::Deflated);
    for (name, data) in entries {
        writer
            .start_file(name.as_str(), opts)
            .map_err(|e| format!("zip start {name}: {e}"))?;
        writer
            .write_all(data)
            .map_err(|e| format!("zip write {name}: {e}"))?;
    }
    let cursor = writer.finish().map_err(|e| format!("zip finish: {e}"))?;
    Ok(cursor.into_inner())
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Read;

    #[test]
    fn zip_roundtrip_names_contents_order() {
        let entries = vec![
            ("甲.md".to_string(), "# 甲\n".as_bytes().to_vec()),
            ("b.html".to_string(), b"<p>x</p>".to_vec()),
        ];
        let bytes = build_zip(&entries).expect("build");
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
    }

    #[test]
    fn zip_empty_entries_yield_valid_empty_archive() {
        let bytes = build_zip(&[]).expect("build");
        let archive =
            zip::ZipArchive::new(std::io::Cursor::new(bytes)).expect("open");
        assert_eq!(archive.len(), 0);
    }
}

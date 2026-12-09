//! 附件真流式入店/回读（任务36，任务35 登记
//! 尾巴收尾）：入口字节不整份驻留内存。
//!
//! 机制：入店先边读边落暂存 spool 文件并增量
//! 指纹（64KiB 有界缓冲）→ 去重候选与 spool
//! 双流逐块复核 → 新存以 zeroblob 占位 +
//! blob_open 增量写同事务落库（SQLite blob
//! 本体按页分片落盘，即分块存储；另建 chunk
//! 表只会与页机制重复）。回读经 blob_open
//! 增量流出。存量整块附件同表同形、天然双
//! 读，无迁移。存储满：spool 写失败或事务
//! SQLITE_FULL 均回滚零改动、投 StorageFull。

use std::io::Write as _;

use moment_core::attach::{self, ContentHasher};
use rusqlite::params;

use super::{
    Result, StagedAttachment, StagingArea, Store,
    StoreAttachmentOutcome,
};

const CHUNK: usize = 64 * 1024;

/// spool 结果：暂存文件 + 增量指纹 + 字节数。
struct Spooled {
    staged: StagedAttachment,
    hash: String,
}

impl Store {
    /// 边读边 spool + 增量指纹。spool 落系统
    /// 临时区（StagingArea Drop 整目录回收，
    /// 成败均不留尾巴）。
    fn spool(
        reader: &mut dyn std::io::Read,
    ) -> Result<(StagingArea, Spooled)> {
        let area = StagingArea::in_temp()?;
        let path = area.dir.join("att-spool");
        let mut file = std::fs::File::create(&path)?;
        let mut hasher = ContentHasher::new();
        let mut buf = vec![0u8; CHUNK];
        loop {
            let n = reader.read(&mut buf)?;
            if n == 0 {
                break;
            }
            file.write_all(&buf[..n])?;
            hasher.update(&buf[..n]);
        }
        file.flush()?;
        let len = hasher.len();
        Ok((
            area,
            Spooled {
                staged: StagedAttachment { path, len },
                hash: hasher.finish(),
            },
        ))
    }

    /// 候选字节与 spool 双流逐块复核：长度先
    /// 判，异长不读；等长逐块比、首异即停。
    fn candidate_equals_spool(
        &self,
        cand: &str,
        spooled: &Spooled,
    ) -> Result<bool> {
        let rowid: Option<i64> = self
            .conn
            .query_row(
                "SELECT rowid FROM attachments \
                 WHERE id = ?1 AND length(data) = ?2",
                params![cand, spooled.staged.len as i64],
                |r| r.get(0),
            )
            .ok();
        let Some(rowid) = rowid else {
            return Ok(false);
        };
        let mut blob = self.conn.blob_open(
            "main",
            "attachments",
            "data",
            rowid,
            true,
        )?;
        let mut file =
            std::fs::File::open(&spooled.staged.path)?;
        let mut a = vec![0u8; CHUNK];
        let mut b = vec![0u8; CHUNK];
        loop {
            let na = read_full(&mut blob, &mut a)?;
            let nb = read_full(&mut file, &mut b)?;
            if na != nb || a[..na] != b[..nb] {
                return Ok(false);
            }
            if na == 0 {
                return Ok(true);
            }
        }
    }

    /// 流式入店漏斗：store_attachment 的真流式
    /// 本体（整字节面委托本口）。去重/登记/存
    /// 储满结局与整字节面逐值同口径。
    pub fn store_attachment_stream(
        &self,
        new_id: &str,
        reader: &mut dyn std::io::Read,
        name: &str,
        mime: &str,
    ) -> Result<StoreAttachmentOutcome> {
        let (_area, spooled) = match Self::spool(reader) {
            Ok(v) => v,
            Err(e)
                if attach::is_storage_full_msg(
                    &e.to_string(),
                ) =>
            {
                return Ok(
                    StoreAttachmentOutcome::StorageFull,
                );
            }
            Err(e) => return Err(e),
        };
        let size = spooled.staged.len;
        let mut manifest = self
            .meta("manifest_json")?
            .and_then(|s| {
                moment_core::manifest_parse_lenient(&s)
            })
            .unwrap_or_default();
        for cand in attach::dedup_candidates(
            &manifest.attachments,
            name,
            mime,
            &spooled.hash,
            size as usize,
        ) {
            if self
                .candidate_equals_spool(&cand, &spooled)?
            {
                if let Some(e) =
                    manifest.attachments.get_mut(&cand)
                {
                    e.hash = spooled.hash.clone();
                    e.size = size;
                }
                let manifest_json =
                    serde_json::to_string(&manifest)?;
                self.conn.execute(
                    "INSERT OR REPLACE INTO meta \
                     (key, value) VALUES \
                     ('manifest_json', ?1)",
                    params![manifest_json],
                )?;
                return Ok(
                    StoreAttachmentOutcome::Reused(cand),
                );
            }
        }
        manifest.attachments.insert(
            new_id.to_string(),
            moment_core::AttachmentMeta {
                name: name.to_string(),
                mime: mime.to_string(),
                hash: spooled.hash.clone(),
                size,
            },
        );
        let manifest_json = serde_json::to_string(&manifest)?;
        let write = (|| -> Result<()> {
            let tx = self.conn.unchecked_transaction()?;
            // 覆盖同 id 与旧整写 ON CONFLICT 同
            // 语义：删+插同事务原子。
            tx.execute(
                "DELETE FROM attachments WHERE id = ?1",
                params![new_id],
            )?;
            Self::insert_attachment(
                &tx,
                new_id,
                &spooled.staged,
            )?;
            tx.execute(
                "INSERT OR REPLACE INTO meta (key, \
                 value) VALUES ('manifest_json', ?1)",
                params![manifest_json],
            )?;
            tx.commit()?;
            Ok(())
        })();
        match write {
            Ok(()) => Ok(StoreAttachmentOutcome::New(
                new_id.to_string(),
            )),
            Err(e)
                if attach::is_storage_full_msg(
                    &e.to_string(),
                ) =>
            {
                Ok(StoreAttachmentOutcome::StorageFull)
            }
            Err(e) => Err(e),
        }
    }

    /// 流式直写（put_attachment 的真流式本体）：
    /// spool 后 zeroblob 增量写 + manifest 登记
    /// 同事务，覆盖既有 id 时先删旧行（blob
    /// 增量写要求定长占位，覆盖走删+插同事务
    /// 原子）。
    pub fn put_attachment_stream(
        &self,
        id: &str,
        reader: &mut dyn std::io::Read,
        name: Option<&str>,
    ) -> Result<()> {
        let named = name.filter(|n| !n.trim().is_empty());
        let manifest_json = if let Some(name) = named {
            let mut manifest = self
                .meta("manifest_json")?
                .and_then(|s| {
                    moment_core::manifest_parse_lenient(&s)
                })
                .unwrap_or_default();
            let mut entry = manifest
                .attachments
                .get(id)
                .cloned()
                .unwrap_or_default();
            entry.name = name.to_string();
            manifest
                .attachments
                .insert(id.to_string(), entry);
            Some(serde_json::to_string(&manifest)?)
        } else {
            None
        };
        let (_area, spooled) = Self::spool(reader)?;
        let tx = self.conn.unchecked_transaction()?;
        tx.execute(
            "DELETE FROM attachments WHERE id = ?1",
            params![id],
        )?;
        Self::insert_attachment(&tx, id, &spooled.staged)?;
        if let Some(manifest_json) = manifest_json {
            tx.execute(
                "INSERT OR REPLACE INTO meta (key, \
                 value) VALUES ('manifest_json', ?1)",
                params![manifest_json],
            )?;
        }
        tx.commit()?;
        Ok(())
    }

    /// 流式回读：附件字节增量写出到 writer
    /// （分享落文件/导出喂包），不整份驻留。
    /// 不存在回 false。
    pub fn attachment_copy_to(
        &self,
        id: &str,
        writer: &mut dyn std::io::Write,
    ) -> Result<bool> {
        let rowid: Option<i64> = self
            .conn
            .query_row(
                "SELECT rowid FROM attachments \
                 WHERE id = ?1",
                params![id],
                |r| r.get(0),
            )
            .ok();
        let Some(rowid) = rowid else {
            return Ok(false);
        };
        let mut blob = self.conn.blob_open(
            "main",
            "attachments",
            "data",
            rowid,
            true,
        )?;
        std::io::copy(&mut blob, writer)?;
        Ok(true)
    }
}

/// 读满缓冲或至 EOF（双流比对块界对齐）。
fn read_full(
    reader: &mut dyn std::io::Read,
    buf: &mut [u8],
) -> std::io::Result<usize> {
    let mut filled = 0;
    while filled < buf.len() {
        let n = reader.read(&mut buf[filled..])?;
        if n == 0 {
            break;
        }
        filled += n;
    }
    Ok(filled)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// 生成式读者：逐块产字节不驻留本体
    /// （100MiB 级构造的内存峰值量测输入）。
    struct GenReader {
        remaining: u64,
        pos: u64,
    }
    impl std::io::Read for GenReader {
        fn read(
            &mut self,
            buf: &mut [u8],
        ) -> std::io::Result<usize> {
            let n = (buf.len() as u64)
                .min(self.remaining) as usize;
            for (i, b) in buf[..n].iter_mut().enumerate() {
                *b = ((self.pos + i as u64) % 251) as u8;
            }
            self.pos += n as u64;
            self.remaining -= n as u64;
            Ok(n)
        }
    }

    fn peak_rss_kb() -> u64 {
        std::fs::read_to_string("/proc/self/status")
            .ok()
            .and_then(|s| {
                s.lines()
                    .find(|l| l.starts_with("VmHWM:"))
                    .and_then(|l| {
                        l.split_whitespace()
                            .nth(1)
                            .and_then(|v| v.parse().ok())
                    })
            })
            .unwrap_or(0)
    }

    #[test]
    fn stream_store_100mib_bounded_memory() {
        // 峰值 RSS 是进程级量：全量并行跑时他
        // 测分配污染增量。子进程隔离单跑本体。
        if std::env::var_os("MOMENT_STREAM_MEASURE")
            .is_none()
        {
            let exe = std::env::current_exe().unwrap();
            let status = std::process::Command::new(exe)
                .args([
                    "--exact",
                    "attach_stream::tests::stream_store_100mib_bounded_memory",
                    "--nocapture",
                ])
                .env("MOMENT_STREAM_MEASURE", "1")
                .status()
                .unwrap();
            assert!(status.success());
            return;
        }
        // 落盘库量测：内存库 blob 页驻 RAM，
        // 不代表生产落盘形态。
        let dir = std::env::temp_dir().join(format!(
            "moment-stream-test-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let store =
            Store::open(&dir.join("t.sqlite3")).unwrap();
        let size = 100 * 1024 * 1024u64;
        let before = peak_rss_kb();
        let out = store
            .store_attachment_stream(
                "big1",
                &mut GenReader {
                    remaining: size,
                    pos: 0,
                },
                "big.bin",
                "application/octet-stream",
            )
            .unwrap();
        assert_eq!(
            out,
            StoreAttachmentOutcome::New("big1".into())
        );
        // 去重：同流再入复用（双流复核）。
        let out2 = store
            .store_attachment_stream(
                "big2",
                &mut GenReader {
                    remaining: size,
                    pos: 0,
                },
                "big.bin",
                "application/octet-stream",
            )
            .unwrap();
        assert_eq!(
            out2,
            StoreAttachmentOutcome::Reused("big1".into())
        );
        // 流式回读计数校验，不驻留。
        struct CountWriter(u64);
        impl std::io::Write for CountWriter {
            fn write(
                &mut self,
                buf: &[u8],
            ) -> std::io::Result<usize> {
                self.0 += buf.len() as u64;
                Ok(buf.len())
            }
            fn flush(&mut self) -> std::io::Result<()> {
                Ok(())
            }
        }
        let mut w = CountWriter(0);
        assert!(store
            .attachment_copy_to("big1", &mut w)
            .unwrap());
        assert_eq!(w.0, size);
        let after = peak_rss_kb();
        eprintln!(
            "100MiB stream peak RSS delta: {} KiB",
            after.saturating_sub(before)
        );
        // 峰值增量远小于本体（spool+blob 页
        // 缓存有界）；整驻留路径增量约本体量级。
        // SQLite 页缓存默认约 2MB，留 32MiB 余量。
        drop(store);
        let _ = std::fs::remove_dir_all(&dir);
        if before > 0 {
            assert!(
                after.saturating_sub(before) < 32 * 1024,
                "peak RSS grew {} KiB for 100MiB stream",
                after.saturating_sub(before)
            );
        }
    }

    #[test]
    fn legacy_whole_blob_dual_read_and_overwrite() {
        let store = Store::open_in_memory().unwrap();
        // 存量形态：整 blob 直插（旧版落盘形）。
        store
            .conn
            .execute(
                "INSERT INTO attachments (id, data) \
                 VALUES ('old', ?1)",
                params![vec![7u8; 1000]],
            )
            .unwrap();
        let mut out = Vec::new();
        assert!(store
            .attachment_copy_to("old", &mut out)
            .unwrap());
        assert_eq!(out, vec![7u8; 1000]);
        // 流式覆盖同 id 后回读新字节。
        store
            .put_attachment_stream(
                "old",
                &mut std::io::Cursor::new(vec![9u8; 10]),
                Some("n.bin"),
            )
            .unwrap();
        assert_eq!(
            store.attachment_data("old").unwrap(),
            Some(vec![9u8; 10])
        );
        assert!(!store
            .attachment_copy_to("missing", &mut Vec::new())
            .unwrap());
    }

    #[test]
    fn storage_full_rolls_back_zero_change() {
        let dir = std::env::temp_dir().join(format!(
            "moment-stream-full-{}",
            std::process::id()
        ));
        std::fs::create_dir_all(&dir).unwrap();
        let store =
            Store::open(&dir.join("t.sqlite3")).unwrap();
        // 钳页数上限模拟介质满：现有页数 +2 页。
        let pages: i64 = store
            .conn
            .query_row("PRAGMA page_count", [], |r| r.get(0))
            .unwrap();
        store
            .conn
            .execute_batch(&format!(
                "PRAGMA max_page_count = {}",
                pages + 2
            ))
            .unwrap();
        let out = store
            .store_attachment_stream(
                "toobig",
                &mut GenReader {
                    remaining: 8 * 1024 * 1024,
                    pos: 0,
                },
                "big.bin",
                "application/octet-stream",
            )
            .unwrap();
        assert_eq!(
            out,
            StoreAttachmentOutcome::StorageFull
        );
        // 零改动：无字节行、无清单登记。
        assert_eq!(store.attachment_count().unwrap(), 0);
        assert!(store
            .attachment_names()
            .unwrap()
            .is_empty());
        drop(store);
        let _ = std::fs::remove_dir_all(&dir);
    }
}

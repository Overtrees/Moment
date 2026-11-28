//! 对账哈希单点（补丁债 B-9 收口）：fnv1a_64 与
//! library_hash 此前 storage 一份真源、web persist 在
//! sqlite-backend 特征下逐字复刻一份（web 包不依赖
//! storage——避免把 rusqlite 拉进主 wasm——的约束不
//! 变；两边共同依赖的 core 才是单点归属）。一侧改动
//! 哈希口径会让 IDB↔SQLite 对账全量误报且静默，故实
//! 现只许在此：storage 以 pub use 保名再出口（ffi /
//! storage-worker / 测试的 moment_storage:: 路径不
//! 变），web 改直调本模块。金值由搬家前 storage 实现
//! 实测捕获（见 tests），搬家后逐值不变。

/// FNV-1a 64 位哈希（对账专用，非安全用途）：跨进程/
/// 跨语言可复算（JS 侧探针以同算法独立核验），供迁移
/// 对账的逐篇内容哈希与全库聚合哈希使用。
pub fn fnv1a_64(bytes: &[u8]) -> u64 {
    let mut h: u64 = 0xcbf2_9ce4_8422_2325;
    for b in bytes {
        h ^= *b as u64;
        h = h.wrapping_mul(0x0000_0100_0000_01b3);
    }
    h
}

/// 全库聚合哈希：逐篇 (id, memo_json 哈希) 按 id 排序
/// 后再 FNV 串联——顺序无关、内容敏感，对账两侧同口
/// 径。
pub fn library_hash(per_memo: &[(String, u64)]) -> u64 {
    let mut sorted: Vec<&(String, u64)> = per_memo.iter().collect();
    sorted.sort_by(|a, b| a.0.cmp(&b.0));
    let mut buf = Vec::new();
    for (id, h) in sorted {
        buf.extend_from_slice(id.as_bytes());
        buf.push(0);
        buf.extend_from_slice(&h.to_le_bytes());
    }
    fnv1a_64(&buf)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// 标准 FNV-1a 向量 + 搬家前 storage 实现实测金值。
    #[test]
    fn fnv_golden_vectors() {
        assert_eq!(fnv1a_64(b""), 0xcbf2_9ce4_8422_2325);
        assert_eq!(fnv1a_64(b"a"), 0xaf63_dc4c_8601_ec8c);
        assert_eq!(fnv1a_64(b"moment"), 0x54b9_0f6e_b361_56fd);
        assert_eq!(fnv1a_64("备忘".as_bytes()), 0x3c48_4a2d_2ae3_f793);
    }

    #[test]
    fn library_hash_golden_and_order_free() {
        assert_eq!(library_hash(&[]), 0xcbf2_9ce4_8422_2325);
        let ab = vec![("a".to_string(), 1u64), ("b".to_string(), 2u64)];
        let ba = vec![("b".to_string(), 2u64), ("a".to_string(), 1u64)];
        assert_eq!(library_hash(&ab), 0x5330_c2c7_3635_bb9d);
        assert_eq!(library_hash(&ba), library_hash(&ab));
        let changed = vec![("a".to_string(), 1u64), ("b".to_string(), 3u64)];
        assert_ne!(library_hash(&changed), library_hash(&ab));
    }
}

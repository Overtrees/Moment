//! base64 编解码单源（Phase 4 消融批，2026-12-07）：
//! encode 此前 Web export.rs 一份 + imgsize 测试副本
//! 一份，decode（宽容）ops.rs 一份，decode_prefix
//! （严格）imgsize.rs 一份。现唯一实现在此，三入口
//! 语义逐字保全旧实现（宽容/严格两口径不合并——消
//! 费面不同：粘贴字节通路容错、图片头解析须拒坏
//! 串）。无第三方依赖。

const TABLE: &[u8; 64] =
    b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

/// 标准 base64 编码（带 `=` 填充）。
pub fn encode(bytes: &[u8]) -> String {
    let mut out = String::with_capacity(bytes.len().div_ceil(3) * 4);
    for chunk in bytes.chunks(3) {
        push_group(chunk, chunk.len(), &mut out);
    }
    out
}

/// base64 增量编码器（任务36）：流块逐段喂入、
/// 编码文本逐段产出，尾部不足 3 字节的残组在
/// 器内暂存（≤2B），finish 补 `=` 填充。任意
/// 切分与整段 encode 逐字等（单测锁）；Web
/// 导出 data: URL 由此分块组装，附件字节不整
/// 份驻留（产出文本本体是导出物固有形态）。
#[derive(Default)]
pub struct Encoder {
    carry: [u8; 2],
    carry_len: usize,
}

impl Encoder {
    pub fn new() -> Self {
        Self::default()
    }

    /// 喂入一段字节，编码文本追加进 out（只产
    /// 完整 3 字节组，残组留待下段/finish）。
    pub fn push(&mut self, bytes: &[u8], out: &mut String) {
        let mut rest = bytes;
        if self.carry_len > 0 {
            let need = 3 - self.carry_len;
            let take = need.min(rest.len());
            let mut group = [0u8; 3];
            group[..self.carry_len]
                .copy_from_slice(&self.carry[..self.carry_len]);
            group[self.carry_len..self.carry_len + take]
                .copy_from_slice(&rest[..take]);
            if take < need {
                self.carry[self.carry_len..self.carry_len + take]
                    .copy_from_slice(&rest[..take]);
                self.carry_len += take;
                return;
            }
            push_group(&group, 3, out);
            self.carry_len = 0;
            rest = &rest[take..];
        }
        let whole = rest.len() / 3 * 3;
        for chunk in rest[..whole].chunks(3) {
            push_group(chunk, 3, out);
        }
        let tail = &rest[whole..];
        self.carry[..tail.len()].copy_from_slice(tail);
        self.carry_len = tail.len();
    }

    /// 收尾：残组按 encode 同口径补填充产出。
    pub fn finish(&mut self, out: &mut String) {
        if self.carry_len > 0 {
            let group = [self.carry[0], self.carry[1], 0];
            push_group(&group, self.carry_len, out);
            self.carry_len = 0;
        }
    }
}

fn push_group(chunk: &[u8], len: usize, out: &mut String) {
    let b = [
        chunk[0] as u32,
        *chunk.get(1).unwrap_or(&0) as u32,
        *chunk.get(2).unwrap_or(&0) as u32,
    ];
    let n = (b[0] << 16) | (b[1] << 8) | b[2];
    out.push(TABLE[(n >> 18) as usize & 63] as char);
    out.push(TABLE[(n >> 12) as usize & 63] as char);
    out.push(if len > 1 {
        TABLE[(n >> 6) as usize & 63] as char
    } else {
        '='
    });
    out.push(if len > 2 {
        TABLE[n as usize & 63] as char
    } else {
        '='
    });
}

/// 宽容解码（粘贴图片字节通路旧口径）：非字母表字
/// 符跳过、遇 `=` 即止、尾部不足一字节的残位丢弃。
/// 坏串不报错、只产出可解前缀字节。
pub fn decode(s: &str) -> Vec<u8> {
    let mut table = [255u8; 256];
    for (i, c) in TABLE.iter().enumerate() {
        table[*c as usize] = i as u8;
    }
    let mut out = Vec::with_capacity(s.len() * 3 / 4);
    let mut acc: u32 = 0;
    let mut nbits = 0u32;
    for &b in s.as_bytes() {
        if b == b'=' {
            break;
        }
        let v = table[b as usize];
        if v == 255 {
            continue;
        }
        acc = (acc << 6) | v as u32;
        nbits += 6;
        if nbits >= 8 {
            nbits -= 8;
            out.push((acc >> nbits) as u8);
        }
    }
    out
}

/// 严格前缀解码（图片头解析旧口径）：按四字符组解
/// 码、任一字符不在字母表（`=` 除外，按 0 解、多出
/// 的尾字节由后续签名校验兜底）即整串拒绝 None；
/// 尾部不足四字符的残组丢弃。
pub fn decode_prefix(s: &str) -> Option<Vec<u8>> {
    fn val(c: u8) -> Option<u32> {
        match c {
            b'A'..=b'Z' => Some((c - b'A') as u32),
            b'a'..=b'z' => Some((c - b'a') as u32 + 26),
            b'0'..=b'9' => Some((c - b'0') as u32 + 52),
            b'+' => Some(62),
            b'/' => Some(63),
            b'=' => Some(0),
            _ => None,
        }
    }
    let mut out = Vec::with_capacity(s.len() / 4 * 3);
    for quad in s.as_bytes().chunks_exact(4) {
        let n = (val(quad[0])? << 18)
            | (val(quad[1])? << 12)
            | (val(quad[2])? << 6)
            | val(quad[3])?;
        out.push((n >> 16) as u8);
        out.push((n >> 8) as u8);
        out.push(n as u8);
    }
    Some(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn encoder_arbitrary_splits_equal_whole() {
        // 流块界任意（含空段/1B 残组跨段）：增量
        // 编码与整段 encode 逐字等。
        let data: Vec<u8> = (0..10_007u32)
            .map(|i| ((i * 17) % 256) as u8)
            .collect();
        for steps in [
            vec![1usize; 10],
            vec![2, 0, 5, 3, 4096, 1],
            vec![usize::MAX],
        ] {
            let mut enc = Encoder::new();
            let mut out = String::new();
            let mut off = 0usize;
            for step in steps {
                let end = off.saturating_add(step).min(data.len());
                enc.push(&data[off..end], &mut out);
                off = end;
            }
            enc.push(&data[off..], &mut out);
            enc.finish(&mut out);
            assert_eq!(out, encode(&data));
        }
        // 残组 1/2 字节填充口径与整段同；负对照：
        // 未 finish 的残组不提前产出填充。
        let mut enc = Encoder::new();
        let mut out = String::new();
        enc.push(b"f", &mut out);
        assert_eq!(out, "");
        enc.finish(&mut out);
        assert_eq!(out, encode(b"f"));
        let mut enc = Encoder::new();
        let mut out = String::new();
        enc.push(b"fo", &mut out);
        enc.finish(&mut out);
        assert_eq!(out, encode(b"fo"));
    }

    #[test]
    fn encode_rfc4648_vectors() {
        // RFC 4648 §10 金值表。
        assert_eq!(encode(b""), "");
        assert_eq!(encode(b"f"), "Zg==");
        assert_eq!(encode(b"fo"), "Zm8=");
        assert_eq!(encode(b"foo"), "Zm9v");
        assert_eq!(encode(b"foob"), "Zm9vYg==");
        assert_eq!(encode(b"fooba"), "Zm9vYmE=");
        assert_eq!(encode(b"foobar"), "Zm9vYmFy");
        assert_eq!(encode(&[0x89, 0x50, 0x4e, 0x47]), "iVBORw==");
        assert_eq!(encode(&[0xff, 0xff, 0xff]), "////");
        assert_eq!(encode(&[0x00, 0x00, 0x00]), "AAAA");
    }

    #[test]
    fn decode_tolerant_vectors() {
        assert_eq!(decode(""), Vec::<u8>::new());
        assert_eq!(decode("Zg=="), b"f");
        assert_eq!(decode("Zm8="), b"fo");
        assert_eq!(decode("Zm9v"), b"foo");
        assert_eq!(decode("Zm9vYmFy"), b"foobar");
        // 宽容面：空白/换行/非法字符跳过，= 后内容不读。
        assert_eq!(decode("Zm9v\n YmFy"), b"foobar");
        assert_eq!(decode("!!Zm9v!!"), b"foo");
        assert_eq!(decode("Zg==Zm9v"), b"f");
        // 无填充残组照解（粘贴通路旧口径）。
        assert_eq!(decode("Zg"), b"f");
        assert_eq!(decode("Zm8"), b"fo");
        // 负对照：全非法串产空、不 panic。
        assert_eq!(decode("@@@@"), Vec::<u8>::new());
        assert_eq!(decode("===="), Vec::<u8>::new());
    }

    #[test]
    fn decode_prefix_strict_vectors() {
        assert_eq!(decode_prefix(""), Some(Vec::new()));
        assert_eq!(decode_prefix("Zm9v"), Some(b"foo".to_vec()));
        assert_eq!(decode_prefix("Zm9vYmFy"), Some(b"foobar".to_vec()));
        // = 按 0 解、多出尾字节（签名校验兜底，旧口径）。
        assert_eq!(decode_prefix("Zg=="), Some(vec![b'f', 0, 0]));
        // 残组丢弃：不足四字符不产字节。
        assert_eq!(decode_prefix("Zm9"), Some(Vec::new()));
        assert_eq!(decode_prefix("Zm9vYg"), Some(b"foo".to_vec()));
        // 负对照：严格面坏字符整串拒绝（与宽容面分叉
        // 点——同一坏串 decode 跳过、decode_prefix 拒）。
        assert_eq!(decode_prefix("@@@="), None);
        assert_eq!(decode_prefix("Zm9v@@@="), None);
        assert_eq!(decode_prefix("Zm9 "), None);
        assert_eq!(decode("Zm9 "), b"fo");
    }

    #[test]
    fn roundtrip_all_byte_values() {
        let data: Vec<u8> = (0u16..=255).map(|v| v as u8).collect();
        let enc = encode(&data);
        assert_eq!(decode(&enc), data);
        // 前缀面：整串四字符对齐时逐字节等价，末组 =
        // 填充多出尾字节按旧口径保留（此处 256 字节
        // 编码长 344、末组带填充，前 256 字节恒等）。
        let pre = decode_prefix(&enc).unwrap();
        assert_eq!(&pre[..256], &data[..]);
    }
}

//! 备份文件格式：ZIP 内的 memos.json（version 2）与 manifest.json
//! （version 1）。去兼容第五步（D1，用户拍板）起备份格式定为
//! Rust 原生形：模型即格式——导出由模型直出序列化，导入先经
//! core::migrate 迁移通道把旧形态归一再入模型（入口见
//! backup_zip::read_backup_zip_migrated_from）。avatars 的结构不
//! 建模、原样透传——它是首页/编辑页头像功能的数据通道，不属
//! 兼容层（用户硬约束，不得误伤）。

use std::collections::BTreeMap;

use serde::{Deserialize, Serialize};
use serde_json::Value;

use crate::model::{Memo, Timestamp};

/// memos.json 根对象。`exported_at` 已类型化为 Timestamp
/// （§2.2 模型类型化）：毫秒数形只在迁移通道归一，模型解析
/// 期只认 ISO 字符串。根级未知键不再透传（§2.2 收尾）：
/// 解析时忽略、序列化不产出。avatars 例外保留不建模透传
/// （头像功能数据通道，用户硬约束，见文件头注）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct BackupFile {
    pub version: u32,
    #[serde(rename = "exportedAt", default, skip_serializing_if = "Option::is_none")]
    pub exported_at: Option<Timestamp>,
    #[serde(default)]
    pub memos: Vec<Memo>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub avatars: Option<Value>,
    /// 种子补入收口标记（fix_demo_backfill_after_import）：
    /// 「本库的 demo 5 条补入问题已终结」——证据随库同
    /// 生共死（导出携带、SQLite 侧落 meta、IDB 侧落信
    /// 封），取代旧设备级标记（Web localStorage / 原生
    /// UserDefaults 的 moment_seed_demo_backfill_v1：
    /// 标记与库分家，导入换库后冷启误判未补、把演示篇
    /// 回填进导入库）。true 的来源只有三处：首装种子集
    /// 本体（出生即全集）、加载期一次性补入/旧标记收编
    /// 后的落盘、导入动作本身（apply_import 强制置真：
    /// 换入的库恰为备份内容，不存在待补问题）。旧备份
    /// 无此键 → default false（未收口），由上述路径逐
    /// 库收口；序列化 false 不产出（存量字节不变）。
    #[serde(
        rename = "seedDemoBackfilled",
        default,
        skip_serializing_if = "is_false"
    )]
    pub seed_demo_backfilled: bool,
    /// 块混搭种子篇一次性追加收口标记
    /// （feat_seed_mix_note）：混搭篇 demo_mix 随
    /// 本版纳入种子集——首灌自带、存量库加载期
    /// 幂等追加一次（id 在册含待删即只盖戳不
    /// 覆盖、不复活）。标记随库同生共死（导出
    /// 携带、SQLite meta moment_seed_mix_v1、
    /// IDB 信封），删篇后导出再导入不重播；旧
    /// 备份无此键 → 未收口，存量非空库追加一
    /// 次。false 不产出（存量字节不变）。
    #[serde(
        rename = "seedMixAppended",
        default,
        skip_serializing_if = "is_false"
    )]
    pub seed_mix_appended: bool,
    /// 同行混排种子篇一次性追加收口标记
    /// （feat_seed_studio_note，2026-12-11 用户
    /// 裁定新增）：demo_studio 随本版纳入种子
    /// 集——首灌自带、存量库加载期幂等追加一
    /// 次（id 在册含待删即只盖戳不覆盖、不复
    /// 活）。标记随库同生共死（导出携带、
    /// SQLite meta moment_seed_studio_v1、IDB
    /// 信封），删篇后导出再导入不重播；旧备份
    /// 无此键 → 未收口，存量非空库追加一次。
    /// false 不产出（存量字节不变）。
    #[serde(
        rename = "seedStudioAppended",
        default,
        skip_serializing_if = "is_false"
    )]
    pub seed_studio_appended: bool,
}

fn is_false(b: &bool) -> bool {
    !*b
}

/// manifest.json 根对象（原生形）：version + attachments 字典
/// （附件 id → 条目）。旧形态（attachments 数组形、根级多余键）
/// 只在迁移通道归一，主线模型不承载、manifest 原文透传已退役
/// （refactor_remove_compat §2.10/§2.12、第五步）。
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Manifest {
    pub version: u32,
    #[serde(default)]
    pub attachments: BTreeMap<String, AttachmentMeta>,
}

impl Default for Manifest {
    /// 空清单的原生形：`{"version":1,"attachments":{}}`。
    fn default() -> Self {
        Manifest {
            version: 1,
            attachments: BTreeMap::new(),
        }
    }
}

#[cfg(test)]
mod seed_flag_tests {
    use super::*;

    /// 旧备份（无 seedDemoBackfilled 键）解析回未收口：
    /// 导入/加载路径据此走收口流程，不误判已收口。
    #[test]
    fn seed_flag_defaults_false_for_legacy_backup() {
        let b: BackupFile = serde_json::from_str(
            r#"{"version":2,"memos":[]}"#,
        )
        .unwrap();
        assert!(!b.seed_demo_backfilled);
    }

    /// 收口标记往返：true 产出键、解析回 true；false
    /// 不产出键（存量序列化字节与旧形态逐字一致）。
    #[test]
    fn seed_flag_roundtrip_and_false_omitted() {
        let mut b = BackupFile {
            version: 2,
            exported_at: None,
            memos: Vec::new(),
            avatars: None,
            seed_demo_backfilled: true,
            seed_mix_appended: false,
            seed_studio_appended: false,
        };
        let s = serde_json::to_string(&b).unwrap();
        assert!(s.contains(r#""seedDemoBackfilled":true"#), "{s}");
        let back: BackupFile = serde_json::from_str(&s).unwrap();
        assert!(back.seed_demo_backfilled);
        b.seed_demo_backfilled = false;
        let s = serde_json::to_string(&b).unwrap();
        assert!(!s.contains("seedDemoBackfilled"), "{s}");
        // 混搭追加标记同口径：true 产出键往返、
        // false 不产出、旧备份缺键回未收口。
        assert!(!s.contains("seedMixAppended"), "{s}");
        b.seed_mix_appended = true;
        let s = serde_json::to_string(&b).unwrap();
        assert!(s.contains(r#""seedMixAppended":true"#), "{s}");
        let back: BackupFile = serde_json::from_str(&s).unwrap();
        assert!(back.seed_mix_appended);
        // 同行混排追加标记同口径。
        assert!(!s.contains("seedStudioAppended"), "{s}");
        b.seed_studio_appended = true;
        let s = serde_json::to_string(&b).unwrap();
        assert!(s.contains(r#""seedStudioAppended":true"#), "{s}");
        let back: BackupFile = serde_json::from_str(&s).unwrap();
        assert!(back.seed_studio_appended);
    }
}

/// manifest 的单个附件条目：name / type 为呈现面
/// （三方同形，proven：真实备份普查原版与 Flutter
/// 两份验收包各 17 条目全为 {name, type}），hash /
/// size 为入店去重指纹（批一 Web 先行、ios_sync
/// 双端同规，口径见 attach 模块）：存量条目无指纹
/// 时两字段缺省且序列化不写出（旧形态逐字节不
/// 变），新入店条目登记 {name, type, hash, size}。
/// 条目多余键、name/type 缺失或非字符串等旧形态
/// 只在迁移通道归一。
#[derive(Debug, Clone, Default, PartialEq, Serialize, Deserialize)]
pub struct AttachmentMeta {
    #[serde(default)]
    pub name: String,
    #[serde(default, rename = "type")]
    pub mime: String,
    #[serde(default, skip_serializing_if = "String::is_empty")]
    pub hash: String,
    #[serde(default, skip_serializing_if = "is_zero_u64")]
    pub size: u64,
}

fn is_zero_u64(v: &u64) -> bool {
    *v == 0
}

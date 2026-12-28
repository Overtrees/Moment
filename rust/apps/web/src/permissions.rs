//! 应用权限声明表（分期二骨架化，Web 面）：
//! 与 iOS `PermItem.table`
//! （rust/apps/ios/app/MomentPermissions.swift）
//! 同表同序——授权组 12 项 + 已声明 2 项，逐行
//! {id,title_key,note_key,icon,tone,group,probe,
//! request,gate,note_rule,unused,consequence_key}
//! 字段与 iOS 表行一一对应（probe/request 认
//! iOS 枚举 case 的蛇形 token），另加 Web 平台
//! 支撑标注 support。Web 只有通知/定位两项有
//! 浏览器真权限面（Notification.permission /
//! permissions.query + geolocation 请求），其余
//! 12 项平台无对应物：表内标注 NoCounterpart、
//! 渲染不假行（设置页只呈 supported_rows，
//! 行为/文案/顺序与骨架化前逐字不变）。新增
//! 权限项只加表行（双端同加、PU60-9 对账），
//! Web 新获浏览器权限面时把该行 support 改
//! Supported 并补 icon 与请求分发，不改渲染。

/// 分组（iOS PermGroup 基准组：授权组 request、
/// 已声明 declared；Web 无摘要卡分组渲染，
/// 只作跨端对账字段）。
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum PermGroup {
    Request,
    Declared,
}

/// 行图标分类色（iOS PermIconTone 同名同义；
/// 色值映射认 icon_color 单点）。
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum PermTone {
    Create,
    Diag,
    Connector,
    Danger,
    LocationDiag,
    Data,
}

impl PermTone {
    pub(crate) fn icon_color(self) -> &'static str {
        match self {
            PermTone::Create => "var(--icon-create)",
            PermTone::Diag => "var(--icon-diag)",
            PermTone::Connector => "var(--icon-connect)",
            PermTone::Danger => "var(--icon-danger)",
            PermTone::LocationDiag => "var(--icon-diag)",
            PermTone::Data => "var(--icon-data)",
        }
    }
}

/// 请求钮状态门（iOS PermRequestGate 同名同义；
/// Web 两支持行恒可点按请求、无门控渲染，
/// 只作跨端对账字段）。
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum PermGate {
    NotDetermined,
    Unavailable,
    NotProbing,
}

/// 行注显示规则（iOS PermNoteRule 同名同义；
/// Web 设置行不呈行注，只作跨端对账字段）。
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum PermNoteRule {
    Always,
    AfterRequest,
    AfterProbe,
}

/// Web 平台支撑标注：Supported 有浏览器真权限
/// 面、进设置页渲染；NoCounterpart 平台无对
/// 应物，表内留行对账、渲染跳过不假行。
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(crate) enum PermSupport {
    Supported,
    NoCounterpart,
}

// 表行字段为跨端对账面：Web 渲染只消费支持行
// 的 id/title_key/icon/tone，余字段由 PU60-9
// 与本文件单测对账，不逐字段进渲染。
#[allow(dead_code)]
#[derive(Debug)]
pub(crate) struct PermRow {
    pub(crate) id: &'static str,
    pub(crate) title_key: &'static str,
    pub(crate) note_key: &'static str,
    /// Web 图标名（icons::svg_markup 认此）；
    /// 无对应物行为 None，不为假行造图标。
    pub(crate) icon: Option<&'static str>,
    pub(crate) tone: PermTone,
    pub(crate) group: PermGroup,
    pub(crate) probe: &'static str,
    pub(crate) request: &'static str,
    pub(crate) gate: PermGate,
    pub(crate) note_rule: PermNoteRule,
    pub(crate) unused: bool,
    pub(crate) consequence_key: &'static str,
    pub(crate) support: PermSupport,
}

use PermGate as Gate;
use PermGroup as Group;
use PermNoteRule as NoteRule;
use PermSupport as Support;
use PermTone as Tone;

/// 声明表全集（顺序即 iOS 呈现顺序：授权组
/// 12 项在前、已声明 2 项在后）。
pub(crate) const PERM_TABLE: [PermRow; 14] = [
    PermRow {
        id: "notifications",
        title_key: "perm.item_notifications",
        note_key: "perm.note_notifications",
        icon: Some("bell"),
        tone: Tone::Danger,
        group: Group::Request,
        probe: "notifications",
        request: "notifications",
        gate: Gate::NotDetermined,
        note_rule: NoteRule::Always,
        unused: false,
        consequence_key: "perm.consequence_notifications",
        support: Support::Supported,
    },
    PermRow {
        id: "location",
        title_key: "perm.item_location",
        note_key: "perm.note_location",
        icon: Some("navigation"),
        tone: Tone::LocationDiag,
        group: Group::Request,
        probe: "location",
        request: "location",
        gate: Gate::NotDetermined,
        note_rule: NoteRule::Always,
        unused: false,
        consequence_key: "perm.consequence_location",
        support: Support::Supported,
    },
    PermRow {
        id: "camera",
        title_key: "perm.item_camera",
        note_key: "perm.note_camera",
        icon: None,
        tone: Tone::Create,
        group: Group::Request,
        probe: "camera",
        request: "camera",
        gate: Gate::NotDetermined,
        note_rule: NoteRule::AfterRequest,
        unused: true,
        consequence_key: "perm.consequence_generic",
        support: Support::NoCounterpart,
    },
    PermRow {
        id: "photo_read",
        title_key: "perm.item_photo_read",
        note_key: "perm.note_photo_read",
        icon: None,
        tone: Tone::Create,
        group: Group::Request,
        probe: "photo_read",
        request: "photo_read",
        gate: Gate::NotDetermined,
        note_rule: NoteRule::AfterRequest,
        unused: true,
        consequence_key: "perm.consequence_generic",
        support: Support::NoCounterpart,
    },
    PermRow {
        id: "photo_add",
        title_key: "perm.item_photo_add",
        note_key: "perm.note_photo_add",
        icon: None,
        tone: Tone::Create,
        group: Group::Request,
        probe: "photo_add",
        request: "photo_add",
        gate: Gate::NotDetermined,
        note_rule: NoteRule::AfterRequest,
        unused: true,
        consequence_key: "perm.consequence_generic",
        support: Support::NoCounterpart,
    },
    PermRow {
        id: "microphone",
        title_key: "perm.item_microphone",
        note_key: "perm.note_microphone",
        icon: None,
        tone: Tone::Create,
        group: Group::Request,
        probe: "microphone",
        request: "microphone",
        gate: Gate::NotDetermined,
        note_rule: NoteRule::AfterRequest,
        unused: true,
        consequence_key: "perm.consequence_generic",
        support: Support::NoCounterpart,
    },
    PermRow {
        id: "faceid",
        title_key: "perm.item_faceid",
        note_key: "perm.note_faceid",
        icon: None,
        tone: Tone::Diag,
        group: Group::Request,
        probe: "face_id",
        request: "face_id",
        gate: Gate::Unavailable,
        note_rule: NoteRule::Always,
        unused: false,
        consequence_key: "perm.consequence_generic",
        support: Support::NoCounterpart,
    },
    PermRow {
        id: "local_network",
        title_key: "perm.item_local_network",
        note_key: "perm.note_local_network",
        icon: None,
        tone: Tone::Diag,
        group: Group::Request,
        probe: "local_network",
        request: "local_network",
        gate: Gate::NotProbing,
        note_rule: NoteRule::AfterProbe,
        unused: true,
        consequence_key: "perm.consequence_generic",
        support: Support::NoCounterpart,
    },
    PermRow {
        id: "calendar",
        title_key: "perm.item_calendar",
        note_key: "perm.note_calendar",
        icon: None,
        tone: Tone::Data,
        group: Group::Request,
        probe: "calendar",
        request: "calendar",
        gate: Gate::NotDetermined,
        note_rule: NoteRule::AfterRequest,
        unused: true,
        consequence_key: "perm.consequence_generic",
        support: Support::NoCounterpart,
    },
    PermRow {
        id: "reminders",
        title_key: "perm.item_reminders",
        note_key: "perm.note_reminders",
        icon: None,
        tone: Tone::Data,
        group: Group::Request,
        probe: "reminders",
        request: "reminders",
        gate: Gate::NotDetermined,
        note_rule: NoteRule::AfterRequest,
        unused: true,
        consequence_key: "perm.consequence_generic",
        support: Support::NoCounterpart,
    },
    PermRow {
        id: "live_activities",
        title_key: "perm.item_live_activities",
        note_key: "perm.note_live_activities",
        icon: None,
        tone: Tone::Data,
        group: Group::Request,
        probe: "live_activities",
        request: "open_settings",
        gate: Gate::NotDetermined,
        note_rule: NoteRule::Always,
        unused: false,
        consequence_key: "perm.consequence_live",
        support: Support::NoCounterpart,
    },
    PermRow {
        id: "siri",
        title_key: "perm.item_siri",
        note_key: "perm.note_siri",
        icon: None,
        tone: Tone::Connector,
        group: Group::Request,
        probe: "siri",
        request: "siri",
        gate: Gate::NotDetermined,
        note_rule: NoteRule::Always,
        unused: false,
        consequence_key: "perm.consequence_generic",
        support: Support::NoCounterpart,
    },
    PermRow {
        id: "background",
        title_key: "perm.item_background",
        note_key: "perm.note_background",
        icon: None,
        tone: Tone::Data,
        group: Group::Declared,
        probe: "declared",
        request: "none",
        gate: Gate::NotDetermined,
        note_rule: NoteRule::Always,
        unused: false,
        consequence_key: "perm.consequence_generic",
        support: Support::NoCounterpart,
    },
    PermRow {
        id: "push_env",
        title_key: "perm.item_push_env",
        note_key: "perm.note_push_env",
        icon: None,
        tone: Tone::Data,
        group: Group::Declared,
        probe: "declared",
        request: "none",
        gate: Gate::NotDetermined,
        note_rule: NoteRule::Always,
        unused: false,
        consequence_key: "perm.consequence_generic",
        support: Support::NoCounterpart,
    },
];

/// 设置页渲染行集：表序内只取有浏览器真权限
/// 面的支持行（现通知/定位两行），无对应物
/// 行跳过不假行。
pub(crate) fn supported_rows(
) -> impl Iterator<Item = &'static PermRow> {
    PERM_TABLE
        .iter()
        .filter(|r| r.support == PermSupport::Supported)
}

#[cfg(test)]
mod tests {
    use super::*;

    /// 表骨架负对照（分期二）：表序/分组/unused
    /// 与 iOS 表同值，支持行恰通知/定位且带
    /// icon，无对应物行 icon 恒 None 不假行；
    /// 任一行序漂移、支持集扩缩、已声明组位移
    /// 即红（跨端逐字段对账认 PU60-9）。
    #[test]
    fn perm_table_is_single_source() {
        let ids: Vec<&str> =
            PERM_TABLE.iter().map(|r| r.id).collect();
        assert_eq!(
            ids,
            [
                "notifications",
                "location",
                "camera",
                "photo_read",
                "photo_add",
                "microphone",
                "faceid",
                "local_network",
                "calendar",
                "reminders",
                "live_activities",
                "siri",
                "background",
                "push_env",
            ]
        );
        let supported: Vec<&str> =
            supported_rows().map(|r| r.id).collect();
        assert_eq!(supported, ["notifications", "location"]);
        for row in PERM_TABLE.iter() {
            assert_eq!(
                row.title_key,
                format!("perm.item_{}", row.id)
            );
            assert_eq!(
                row.note_key,
                format!("perm.note_{}", row.id)
            );
            match row.support {
                PermSupport::Supported => {
                    assert!(row.icon.is_some(), "{}", row.id)
                }
                PermSupport::NoCounterpart => {
                    assert!(row.icon.is_none(), "{}", row.id)
                }
            }
        }
        let declared: Vec<&str> = PERM_TABLE
            .iter()
            .filter(|r| r.group == PermGroup::Declared)
            .map(|r| r.id)
            .collect();
        assert_eq!(declared, ["background", "push_env"]);
        let unused: Vec<&str> = PERM_TABLE
            .iter()
            .filter(|r| r.unused)
            .map(|r| r.id)
            .collect();
        assert_eq!(
            unused,
            [
                "camera",
                "photo_read",
                "photo_add",
                "microphone",
                "local_network",
                "calendar",
                "reminders",
            ]
        );
    }
}

// ── MCP 桥协议层（M1，方案 plan_app_mcp_bridge.md）──
// 常量、工具清单、清单哈希、规范 JSON 与哈希、
// JSON-RPC 编解码小工具。纯函数层：不碰 UI、不碰
// Library；Diag 只经协调器/分发器记（本文件不记）。
// 设备面承载原始 MCP JSON-RPC 帧（自定义设备传
// 输，非标准 MCP 传输）；协议版本钉 2025-06-18。

import Foundation
import CryptoKit

enum BridgeProto {
    /// 中继（Cloudflare Worker + DO 会话室，与
    /// moment-ops 不同域、互不复用）。
    static let relayHost = "moment-bridge.overtrees.workers.dev"
    static let relayBase = "https://" + relayHost
    static let protocolVersion = "2025-06-18"
    /// 单帧上限 1MiB（收发双向守卫）。
    static let maxFrameBytes = 1 << 20
    /// Diag 回读字节上限（diag_tail/diag_search）。
    static let maxDiagBytes = 256 << 10
    /// 读面载荷预算（一期契约）：插件回包上限
    /// 256KiB 减 1KiB 信封余量，list/search/
    /// get 裁页认此值并回续读游标。
    static let maxPayloadBytes = 261120
    /// export_note 不带分块参数的单回上限。
    static let maxExportBytes = 512 << 10

    /// 工具清单（M1 只读集 + M2 落地集；ops_get_
    /// sources 由中继侧执行、清单在册是为哈希对
    /// 齐）。与中继 worker.js 的 TOOLS、连接器
    /// manifest 逐字一致——manifestHash 三方对
    /// 账，任一处改名/增删都会在桥状态里现形。
    /// 阶段三入册（2026-12-26，裁定 A 端到端
    /// 加密帧）：正文写四件（notes_create、
    /// editor_insert_block、editor_update_block、
    /// editor_set_block_type）+ notes_batch
    /// 批量事务，write 层 + 强制加密帧（明文
    /// 调用回 e2e_required）；清单合计 52 件，
    /// manifestHash 随之更新，中继 TOOLS 与
    /// 连接器 manifest 同批对齐。
    /// U1 批入册：编辑器在席四件（editor_open、
    /// editor_get_state、editor_focus_block、
    /// editor_save_now，接 U0 在席注册表 + 导航
    /// 通道）；UI 自检驱动四件（uitest_list_
    /// surfaces、uitest_run、uitest_get_result、
    /// uitest_measure，归 ops 层另账）。
    /// 布防批入册（M2 §7.3 接线）：rescue_arm_
    /// safe_mode（ops 层 + 两段提交 + 幂等管
    /// 线；diag 域一次性标记、启动判定第三路
    /// 消费；安全模式受限集不收——已在安全模
    /// 式时回 safe_mode_limited）。
    /// M3a 入册：场景库三件（scenarios_list /
    /// scenarios_run / scenarios_get_result，
    /// MomentBridgeScenarios.swift）+ 量测一件
    /// （metrics_create_settle，CREATE settle
    /// 解析（量测工具单源）
    /// 析器）——清单合计 35 件。U3 批入册：量测
    /// 一件（metrics_drag_trace，DRAG 轨迹归组
    /// 解析（量测工具单源）
    /// BridgeDragTraceParser 单一收集/解析，
    /// 矩阵 §5 切换点）——清单合计 36 件，门归
    /// 属同 metrics_create_settle 为 read 级。
    /// 量测口径统一批入册（2026-12-03）：量测
    /// 两件（metrics_open_settle，TRANSITION
    /// 行解析——开篇 firstblock 首块可见段与
    /// Web 同口径；metrics_input_latency，
    /// INPUTLAT 行解析——输入延迟时间戳对聚
    /// 合、不依赖正文回传）——清单合计 46 件，
    /// 门归属同为 read 级，manifestHash 随之
    /// 更新（5dc82322…，同式复算，待下版装机
    /// 桥自办实读复核，与历批改法一致）。
    /// diag-gap S1（2026-12-06）：export_fail_
    /// probe（PDF 失败支桥路，read 级）——清单
    /// 合计 47 件，manifestHash 随之更新
    /// （da581170…，同式复算，待下版装机实读
    /// 复核，同上）。
    /// 快照恢复批入册（M3 §9.3）：backup_
    /// restore_snapshot（按快照 id 全库恢复；
    /// ops 层 + 两段提交 + 事前用户指令 + 恢复
    /// 前强制再快照，本体在 MomentBridgeRestore
    /// .swift）——清单合计 37 件，manifestHash
    /// 随之更新（1c2fe22e…）。M3c 入册：运维
    /// 命令四件（ops_command_preview / issue /
    /// revoke / status——单机限时、只能收紧的
    /// 桥命令投递面，本体在 MomentBridgeOps
    /// .swift 的 BridgeOpsCommandStore；issue /
    /// revoke 为 ops 层 + 两段提交，preview /
    /// status 为 read 级）+ 救援两件（rescue_
    /// clear_caches / rescue_open_readonly——
    /// R3/R2 本地动作的桥适配，ops 层 + 两段
    /// 提交；open_readonly 仅安全模式可调、入
    /// 安全模式受限集，与 rescue_try_normal_
    /// start 同族）——清单合计 43 件，
    /// manifestHash 随之更新（f03d9c45…，规
    /// 范式复算值，待下版装机桥自办实读复核，
    /// 与快照批改法一致）。新错误码：
    /// snapshot_not_found（目标快照不在清单或
    /// 已被保留策略清掉）；恢复链失败复用既有
    /// snapshot_failed。安全模式受限集不收本
    /// 工具（§9.6：快照恢复一律 safe_mode_
    /// limited）。
    /// 门归属：list/
    /// get_result/metrics 为 read 级；run 不入
    /// 任何 scope 集合，逐景 scope 由场景注册
    /// 表声明、分发器受理时一次验足并点名缺层
    /// （方案 plan_bridge_m3.md §5.1）；三件场
    /// 景工具均不入安全模式受限集。新增错误域
    /// （场景）：run_conflict（与驱动共用互斥
    /// 被占）、journal_write_failed（journal 不
    /// 可写、run 未启动，retryable）；场景终态
    /// 码 hygiene_failed / language_left_
    /// changed / resume_condition_mismatch 只
    /// 出现在 scenarios_get_result 的 code 字
    /// 段，非工具错误。
    /// 导航错误域（U1 正式登记，桥方案 §3.4 错
    /// 误表同步补行、三方同名）：nav_unavailable
    /// （导航通道未接线/编辑器不在位，
    /// retryable）、nav_timeout（等在席落定超
    /// 时，retryable）——由 BridgeNavError 映射
    /// （MomentBridgeTools 的 BridgeEditorTools.
    /// navError）；在席他篇复用 memo_busy，通道
    /// 只读拒绝复用 read_only_mode，目标篇不在
    /// 册复用 memo_not_found。
    static let toolNames: [String] = [
        "bridge_status",
        "app_state",
        "diag_tail",
        "diag_search",
        "export_probe",
        "export_fail_probe",
        "notes_list",
        "notes_search",
        "notes_get",
        "ops_get_effective",
        "ops_get_sources",
        "ops_refresh",
        "ops_validate",
        "ops_command_preview",
        "ops_command_issue",
        "ops_command_revoke",
        "ops_command_status",
        "rescue_status",
        "rescue_try_normal_start",
        "rescue_arm_safe_mode",
        "rescue_clear_caches",
        "rescue_open_readonly",
        "settings_get",
        "settings_set_language",
        "settings_set_toggle",
        "settings_clear_weather_key",
        "notes_soft_delete",
        "notes_restore_deleted",
        "notes_delete_permanent",
        "editor_delete_block",
        "editor_move_block",
        "editor_open",
        "editor_get_state",
        "editor_focus_block",
        "editor_save_now",
        "uitest_list_surfaces",
        "uitest_run",
        "uitest_get_result",
        "uitest_measure",
        "scenarios_list",
        "scenarios_run",
        "scenarios_get_result",
        "metrics_create_settle",
        "metrics_drag_trace",
        "metrics_open_settle",
        "metrics_input_latency",
        "backup_restore_snapshot",
        "notes_create",
        "editor_insert_block",
        "editor_update_block",
        "editor_set_block_type",
        "notes_batch",
        // 阶段五入册（2026-12-26）：export_note
        // 导出生产化 + 事件订阅三件（subscribe/
        // unsubscribe 强制加密帧、poll 中继执行），
        // 清单合计 56 件，manifestHash 随之更新，
        // 中继 TOOLS 同批对齐。
        "export_note",
        "events_subscribe",
        "events_unsubscribe",
        "events_poll",
        // 诊断联动+档3 入册（2026-12-26 整批）：
        // diag_stream_snapshot 维护（ops）层；
        // queue_list/queue_result read 级中继
        // 执行。清单合计 59 件，中继 TOOLS 同批。
        "diag_stream_snapshot",
        "queue_list",
        "queue_result",
        // 插件盘点只读两件（2026-12-28 补齐
        // 批）：read 层、宿主专属不可声明。
        // 清单合计 61 件，中继 TOOLS 同批，
        // manifestHash 随之更新（配对不失效）。
        "plugins_list",
        "plugin_config_get",
        // 远程运行已安装插件（2026-12-28 用
        // 户质疑补齐：权限勾选只决定插件能用
        // 什么工具、桥面缺运行入口本身）：
        // ops 维护层、宿主专属不可声明（防
        // 插件套娃运行）；被运行插件工具仍认
        // 其声明∩配对勾选逐项门，plugins_run
        // 本身不绕权限。清单合计 62 件，中继
        // TOOLS 同批，manifestHash 随之更新。
        "plugins_run",
        // 宿主缺口补齐批（2026-12-28，线 G
        // census §8.2）：plugins_manage（ops
        // +两段+宿主专属）、notes_update_meta
        // （write+加密帧）、backup_snapshots_
        // list（ops 只读）。清单合计 65 件，
        // 中继 TOOLS 同批，manifestHash 更新。
        "plugins_manage",
        "notes_update_meta",
        "backup_snapshots_list",
        // 直达界面操控四件（2026-12-30 用户
        // 裁定 A）：认配对 ui 层+横幅+安全面
        // 同门，宿主专属插件不可声明。清单
        // 合计 69 件，中继 TOOLS 同批，
        // manifestHash 随之更新。
        "ui_drive_tap",
        "ui_drive_scroll",
        "ui_drive_input",
        "ui_drive_compose",
        // 岛面样式自检（2027-01-01 开发者面）：
        // ops 维护层、宿主专属不可声明。清单
        // 合计 70 件，中继 TOOLS 同批。
        "live_style_check",
    ]

    /// manifestHash = sha256(protocolVersion + "|"
    /// + 工具名排序后逗号连接)，小写 hex。
    static var manifestHash: String {
        let joined = toolNames.sorted().joined(separator: ",")
        return BridgeHash.sha256Hex(
            Data((protocolVersion + "|" + joined).utf8))
    }
}

enum BridgeHash {
    static func sha256Hex(_ data: Data) -> String {
        SHA256.hash(data: data)
            .map { String(format: "%02x", $0) }
            .joined()
    }
}

/// 规范 JSON：键排序序列化（docHash/集合比较的唯
/// 一口径）。值域须为 JSON 安全类型（字典/数组/
/// 字符串/数字/布尔/NSNull）——备忘 raw 与
/// flushedNode 天然满足（源头即 JSON 解析产物）。
enum BridgeCanonical {
    static func data(_ obj: Any) -> Data? {
        try? JSONSerialization.data(
            withJSONObject: obj, options: [.sortedKeys])
    }

    static func sha256Hex(_ obj: Any) -> String? {
        guard let d = data(obj) else { return nil }
        return BridgeHash.sha256Hex(d)
    }
}

/// JSON 小工具（桥帧编解码）。
enum BridgeJSON {
    static func parseObject(_ text: String) -> [String: Any]? {
        guard let data = text.data(using: .utf8),
              let obj = try? JSONSerialization
                .jsonObject(with: data) as? [String: Any]
        else { return nil }
        return obj
    }

    /// 任意顶层 JSON（对象/数组/字符串/数字/
    /// 布尔/null）：插件回读 detail 认此口径
    /// 回嵌（锁 [410]），非 JSON 回 nil 由
    /// 调用方认原文串。
    static func parseAny(_ text: String) -> Any? {
        guard let data = text.data(using: .utf8)
        else { return nil }
        return try? JSONSerialization.jsonObject(
            with: data, options: [.allowFragments])
    }

    static func stringify(_ obj: Any) -> String? {
        guard let data = try? JSONSerialization
            .data(withJSONObject: obj) else { return nil }
        return String(data: data, encoding: .utf8)
    }
}

/// 工具错误（回 MCP isError 结果的载荷口径）：
/// code 取方案错误码全集，message 人读，retryable
/// 标可重试性。
struct BridgeToolError: Error {
    let code: String
    let message: String
    var retryable: Bool = false

    static func invalidParams(_ what: String) -> BridgeToolError {
        BridgeToolError(code: "invalid_params",
                        message: "invalid params: \(what)")
    }
    static let libraryUnavailable = BridgeToolError(
        code: "library_unavailable",
        message: "library not open", retryable: true)
}

/// MCP 结果构造（App 侧产物与中继/标准 MCP 同形）：
/// content[0].text 为 JSON 字符串。
enum BridgeResult {
    static func ok(_ payload: [String: Any]) -> [String: Any] {
        [
            "content": [[
                "type": "text",
                "text": BridgeJSON.stringify(payload) ?? "{}",
            ]],
            "isError": false,
        ]
    }

    static func error(_ e: BridgeToolError) -> [String: Any] {
        let payload: [String: Any] = [
            "code": e.code,
            "message": e.message,
            "retryable": e.retryable,
        ]
        return [
            "content": [[
                "type": "text",
                "text": BridgeJSON.stringify(payload) ?? "{}",
            ]],
            "isError": true,
        ]
    }
}

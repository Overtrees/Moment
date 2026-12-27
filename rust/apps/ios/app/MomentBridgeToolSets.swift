// 桥工具能力集（SZ216 体量拆分自 MomentBridgeTools.swift
// 迁出，纯搬移零行为变更）：分发器门集单源。
import Foundation

extension BridgeDispatcher {
    /// write 层工具（方案 §7.2：write 层覆盖笔
    /// 记/编辑器语义写）：须 write 能力位。在席
    /// 三件（open/focus_block/save_now）为编辑
    /// 器语义写、同层；editor_get_state 为只读
    /// 语义状态，不入此集。
    static let writeScopeTools: Set<String> = [
        "settings_set_language",
        "settings_set_toggle",
        "settings_clear_weather_key",
        "notes_soft_delete",
        "notes_restore_deleted",
        "editor_delete_block",
        "editor_move_block",
        "editor_open",
        "editor_focus_block",
        "editor_save_now",
        // 阶段三正文写四件 + 批量事务（write 层，
        // 配对勾选默认不授；另强制加密帧，见
        // BridgeE2E.requiredTools）。
        "notes_create",
        "editor_insert_block",
        "editor_update_block",
        "editor_set_block_type",
        "notes_batch",
    ]
    /// ops 层工具：须 ops 能力位。M3c 增补：
    /// 运维命令签发/撤销与救援两件（清缓存/
    /// 只读打开）；preview/status 为 read 级
    /// 不入本集（与 ops_validate 同口径）。
    static let opsScopeTools: Set<String> = [
        "ops_refresh",
        "notes_delete_permanent",
        "rescue_try_normal_start",
        "rescue_arm_safe_mode",
        "backup_restore_snapshot",
        "ops_command_issue",
        "ops_command_revoke",
        "rescue_clear_caches",
        "rescue_open_readonly",
        // 诊断联动快照（2026-12-26）：诊断含
        // 隐私面，归维护层与 diag.stream 主题
        // 同门；未授回 scope_denied。
        "diag_stream_snapshot",
    ]
    /// 诊断回读两件（一期⑥）：含隐私面归
    /// ops 层（安全模式救援豁免）；不入
    /// opsScopeTools 四方对账集，本地门与
    /// 声明交集同认此集。
    static let diagOpsTools: Set<String> = [
        "diag_tail", "diag_search",
    ]
    /// UI 自检驱动工具（U 批，方案
    /// plan_ui_selftest_driver.md §2.2）：全件
    /// 归 ops 层（现配对已授，落地即用）；安全
    /// 模式受限集不收（编辑器不在位，一律
    /// safe_mode_limited）。
    static let uiTestScopeTools: Set<String> = [
        "uitest_list_surfaces",
        "uitest_run",
        "uitest_get_result",
        "uitest_measure",
    ]
    /// Bridge 测试面工具全集（隔离门判据）：uitest
    /// 四件 + scenarios 三件 + metrics 四件 +
    /// export_probe 两件，实现住测试面文件。
    static let bridgeTestTools: Set<String> = [
        "uitest_list_surfaces", "uitest_run",
        "uitest_get_result", "uitest_measure",
        "scenarios_list", "scenarios_run",
        "scenarios_get_result",
        "metrics_create_settle", "metrics_drag_trace",
        "metrics_open_settle", "metrics_input_latency",
        "export_probe", "export_fail_probe",
    ]
    /// 数据写全集（快照/幂等/只读门/OPS 禁桥深查
    /// 的辖面）。布防安全模式不写库、不走快照，
    /// 入集只取幂等回放 + 只读门 + 禁桥门三项辖
    /// 面（与永删同为 ops 高危两段件的管线口径）。
    static let dataWriteTools: Set<String> =
        writeScopeTools.union([
            "notes_delete_permanent",
            "rescue_arm_safe_mode",
            "backup_restore_snapshot",
            // M3c：运维命令签发写 diag 域命令
            // 文件（不写库），入集只取幂等回放
            // + 只读门 + 禁桥门三项辖面（与布
            // 防同为 ops 高危两段件的管线口径；
            // 快照先行对 diag 域写无意义，记账
            // 走 operations.jsonl 同账）。
            "ops_command_issue",
        ])
    /// 两段提交工具（方案 §7.3）：先 dryRun 取得
    /// 绑定工具名 + 参数哈希的一次性 actionToken，
    /// 60 秒内回带执行；缺/错/过期一律
    /// confirmation_required。M3c 增补运维命令
    /// 签发/撤销与救援两件（方案 §6.2b/§6.3
    /// 逐件标两段）。
    static let twoStageTools: Set<String> = [
        "notes_delete_permanent",
        "rescue_try_normal_start",
        "rescue_arm_safe_mode",
        "backup_restore_snapshot",
        "uitest_run",
        "ops_command_issue",
        "ops_command_revoke",
        "rescue_clear_caches",
        "rescue_open_readonly",
    ]
    /// 实况长操作集（权限批 §5.3）：快照/恢复/硬删
    /// 类在执行开始起 Live Activity、回执时收口；
    /// 其余桥工具（读类、短写类）一律不启——判据是
    /// 操作集成员资格，不以运行时长猜测。
    static let liveLongOpTools: Set<String> = [
        "notes_delete_permanent",
        "notes_restore_deleted",
        "backup_restore_snapshot",
    ]
    /// 受限分发器可用集（方案 §9.6 八件 +
    /// M3c 增补一件）：rescue_open_readonly
    /// 是出安全模式方向的救援动作（安全模式
    /// →只读浏览态），与 rescue_try_normal_
    /// start 同族——其使用语境只在安全模式，
    /// 不入集则工具永不可达，故随 M3c 入集
    /// （九件，B16-14 同步改判）。运维命令签
    /// 发/撤销与清缓存不入集：签发/撤销在安
    /// 全模式内属救援面禁区 5（远程解除/放
    /// 松），清缓存的安全模式语境由本地救援
    /// 页覆盖。
    static let safeLimitedTools: Set<String> = [
        "bridge_status",
        "app_state",
        "diag_tail",
        "diag_search",
        "ops_get_effective",
        "ops_refresh",
        "rescue_status",
        "rescue_try_normal_start",
        "rescue_open_readonly",
    ]
}

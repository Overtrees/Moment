# 官方插件首批与 Scenarios 可改写盘点

2026-12-26 裁定：场景逻辑改写为官方脚本插件
经 Git 索引下载复用；测试专用工具（uitest/
scenarios/metrics/export_probe 13 件）保持隔离
服务判定门，不进插件生态。

## 首批四件（索引在册）

| 插件 | id | 声明工具 | 来源 |
|---|---|---|---|
| 批量打标签 | `app.moment.example.batch-tag` | notes_list、editor_insert_block | 阶段四示例 |
| 导出核对 | `app.moment.official.export-audit` | notes_list、export_note | multiselect_export 纯工具面 |
| 标签审计 | `app.moment.official.tag-audit` | notes_list | 新增只读审计 |
| 空笔记清理 | `app.moment.official.empty-cleanup` | notes_list、notes_soft_delete | delete_restore_roundtrip 纯工具面 |

删除类口径：`moment.confirm(标题, 预览清单)`
宿主单点两段确认——预览清单由用户确认后才
执行，取消/无呈现面/超时未答一律零删除；
软删进回收站可恢复，非永久删除。confirm
等待期顺延执行 deadline，标题带插件名防冒充。

签名：三件官方插件同作者密钥（公钥见索引），
私钥不入仓；后续改版须同钥重签，换钥走
INDEX.md 重新评审口径。

## Scenarios 可改写清单（盘点结论）

纯工具调用、可改写为插件（后续批次候选）：
multiselect_export（已改写）、delete_restore_
roundtrip（已改写）、multiselect_delete、
delete_burst_roundtrip、recycle_bin_roundtrip、
language_roundtrip、weather_settings_flow、
ops_convergence（只读面）。

不可改写（依赖 UI 驱动/内部指标/系统面，
保持测试面隔离）：drag_semantic_reorder、
editor_selection_crossline、bg_apply_instant、
attachment_gc_roundtrip、snapshot_* 三件、
safe_mode_drill、ops_command_drill、
cache_clear_drill、persist_snapshot_isolation。

## 运维续批三件（2026-12-26 档1裁定）

AI 链接跑运维走插件面，不开放测试工具
scope。续批全只读、最小声明：

| 插件 | id | 声明工具 |
|---|---|---|
| 健康检查 | `app.moment.official.health-check` | bridge_status、app_state、rescue_status、notes_list |
| 数据审计 | `app.moment.official.data-audit` | notes_list、notes_get |
| 备份核对 | `app.moment.official.backup-audit` | notes_list、export_note、app_state |

索引合计七件。续批签名用新官方密钥
（首批私钥已丢弃，换钥如实登记于此；
公钥见索引条目），私钥不入仓。备份核对
工具面无备份文件清单，核导出完整性与
回收站恢复点，不冒充备份文件校验。

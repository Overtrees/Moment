// ── MCP 桥场景库（M3a，方案 plan_bridge_m3.md）──
// 场景库内置于 App：编译期场景注册表 + 引擎 +
// run 日志（journal）。分发器（MomentBridge
// Tools）只做受理门（场景声明制 scope 验足 +
// 数据写前置门 + 高危场级两段），执行、证据组
// 装、跨重启续跑都在本文件。
// 共用件纪律（方案 §4.2/§4.3/§8.5）：run 互斥
// 用 UITestDriver 的 activeRunId 单锁（先落地的
// 驱动核持有，引擎只经 tryClaim/release 引用，
// 不另造第二把）；夹具登记集用 UITestFixture
// （M3a 四景均无夹具，写步守卫先行在位，夹具
// 本体随 M3b 写景落地）。
// 正文红线（方案 §5.3）：场景参数只许注册表声
// 明的标量/id/哈希，表外键一律 invalid_params；
// 正文级四件（notes_create / editor_insert_
// block / editor_update_block / editor_set_
// block_type）在本文件零出现（verify B27-4
// 守）；证据包只载 id/哈希/计数/Diag 行/量测，
// 不载正文。
// M3b 追加（同方案 §2.2）：写景四景全实装
// （delete_restore_roundtrip / drag_semantic_
// reorder / create_transition / snapshot_
// restore_drill——快照恢复景随 backup_restore_
// snapshot 工具批落地，武装门 arm_required 取
// 代原 wiring_missing 现形，见 impl_bridge_
// backup_restore.md）。
// M3c 追加（同方案 §2.3）：运维打通三景
// （safe_mode_drill 跨模式 / ops_command_
// drill 运维命令全链 / cache_clear_drill
// 条件项转正）随运维命令四件 + 救援两件工具
// 批落地；safe_mode_drill 的只读打开腿仍为
// 条件项（退出只读的景内收口口径未定，见
// feat_bridge_m3c.md 留账），本景先落布防→
// 安全模式→尝试正常启动→留痕回读主链。

import Foundation
import UIKit

// ── 场景描述符与注册表 ──

struct BridgeScenarioParam {
    let key: String
    /// string | bool | number（JSON 标量三类）。
    let kind: String
    let required: Bool
}

struct BridgeScenarioDescriptor {
    let id: String
    /// run 受理时一次验足（方案 §5.1 场景声明
    /// 制）：缺层回 scope_denied 并点名缺哪层。
    let requiredScopes: [String]
    /// true → scenarios_run 整场入两段提交（场
    /// 级令牌绑工具名 + 全参数哈希，方案 §5.2）。
    let containsHighRisk: Bool
    /// true → 含事前用户指令段（执行者是助手侧
    /// 纪律，标记让其机器可见，方案 §5.2）。
    let requiresUserDirective: Bool
    /// single | crossRestart。
    let phases: String
    /// none | template（是否建夹具）。
    let fixture: String
    let params: [BridgeScenarioParam]
    /// 证据等级上限声明（方案 §8：报告不得升级）。
    let grades: [String: String]
    let summary: String
    /// 前置工具/接线未落（方案 §2 可用性
    /// wiring_missing）：清单里现形、run 受理
    /// 即拒，绝不空跑假成功。
    let wiringMissing: Bool

    /// 显式初始化器：let + 默认值不进成员
    /// 初始化器（Swift 规则），wiringMissing
    /// 的缺省 false 只能在此处给（M3b 落码时
    /// 以属性默认值声明、tree 首轮构建实证
    /// 调用点 extra argument，组版根治）。
    init(id: String,
         requiredScopes: [String],
         containsHighRisk: Bool,
         requiresUserDirective: Bool,
         phases: String,
         fixture: String,
         params: [BridgeScenarioParam],
         grades: [String: String],
         summary: String,
         wiringMissing: Bool = false) {
        self.id = id
        self.requiredScopes = requiredScopes
        self.containsHighRisk = containsHighRisk
        self.requiresUserDirective =
            requiresUserDirective
        self.phases = phases
        self.fixture = fixture
        self.params = params
        self.grades = grades
        self.summary = summary
        self.wiringMissing = wiringMissing
    }

    var dict: [String: Any] {
        [
            "id": id,
            "requiredScopes": requiredScopes,
            "containsHighRisk": containsHighRisk,
            "requiresUserDirective":
                requiresUserDirective,
            "phases": phases,
            "fixture": fixture,
            "params": params.map {
                ["key": $0.key, "kind": $0.kind,
                 "required": $0.required]
                    as [String: Any]
            },
            "grades": grades,
            "summary": summary,
            "wiringMissing": wiringMissing,
        ]
    }
}

enum BridgeScenarioRegistry {
    /// 全库恢复类场景的武装门集合（方案 §8 风
    /// 险 3）：可用性面以 arm_required 现形、run
    /// 受理未带 armRestore: true 即拒——集合单
    /// 点，availability 与受理层共消费。
    static let armGatedIds: Set<String> = [
        "snapshot_restore_drill",
        "snapshot_pending_window_restore",
        "snapshot_deleted_rows_restore",
    ]

    /// M3a 首批四景（方案 §2.1）：只读/低危三景
    /// 现配对（read+ops）可跑；language_roundtrip
    /// 须 write 重配对（用户动作前置，非代码缺
    /// 口——清单里以 scope_missing 现形）。
    /// M3b 写景四景（方案 §2.2）：四景全实装；
    /// 快照恢复景随工具批真接线（可用性以
    /// arm_required 现形武装门，run 未武装即
    /// 拒）。
    static let all: [BridgeScenarioDescriptor] = [
        BridgeScenarioDescriptor(
            id: "drag_trace_review",
            requiredScopes: ["read"],
            containsHighRisk: false,
            requiresUserDirective: false,
            phases: "single",
            fixture: "none",
            params: [
                BridgeScenarioParam(
                    key: "sinceTs", kind: "number",
                    required: false),
                BridgeScenarioParam(
                    key: "blockId", kind: "string",
                    required: false),
                BridgeScenarioParam(
                    key: "limit", kind: "number",
                    required: false),
            ],
            grades: [
                "chainIntegrity": "proven",
                "gestureFeel": "unknown",
            ],
            summary: "回读 DRAG 归组行判拖拽链路"
                + "完整性（成链/缺环点名）+ 原始行"),
        BridgeScenarioDescriptor(
            id: "weather_settings_flow",
            requiredScopes: ["read"],
            containsHighRisk: false,
            requiresUserDirective: false,
            phases: "single",
            fixture: "none",
            params: [
                BridgeScenarioParam(
                    key: "provider", kind: "string",
                    required: false),
            ],
            grades: [
                "stateReadback": "proven",
                "refreshSuccess": "unknown",
            ],
            summary: "天气 key 状态前后回读 + 内部"
                + "触发刷新验状态迁移（key 值不经桥）"),
        BridgeScenarioDescriptor(
            id: "weather_lang_roundtrip",
            requiredScopes: ["read", "write"],
            containsHighRisk: false,
            requiresUserDirective: false,
            phases: "single",
            fixture: "none",
            params: [
                BridgeScenarioParam(
                    key: "code", kind: "string",
                    required: false),
            ],
            grades: [
                "langParamChain": "proven",
                "cityScriptForm": "unknown",
                "providerOutcome": "unknown",
            ],
            summary: "切目标语言→触发天气刷新→以"
                + " WEATHER fetched 行 lang 字段断言"
                + "提供方语言与映射表一致（和风成功"
                + "时另验城市名脚本形态：en 纯拉丁/"
                + "ko 含谚文，ja 与 zh-TW 仅映射口"
                + "径）→切回原语言并再刷新落定；"
                + "provider 失败单列 outcome 不判"
                + "红、切回失败红标 language_left_"
                + "changed"),
        BridgeScenarioDescriptor(
            id: "ops_convergence",
            requiredScopes: ["ops"],
            containsHighRisk: false,
            requiresUserDirective: false,
            phases: "crossRestart",
            fixture: "none",
            params: [
                BridgeScenarioParam(
                    key: "expectedHash", kind: "string",
                    required: false),
            ],
            grades: [
                "hashChain": "proven",
            ],
            summary: "OPS 收敛确认链：拉源→刷新落"
                + "缓存→挂起→用户重开后续验 "
                + "bootApplied 三层哈希一致"),
        BridgeScenarioDescriptor(
            id: "language_roundtrip",
            requiredScopes: ["write"],
            containsHighRisk: false,
            requiresUserDirective: false,
            phases: "single",
            fixture: "none",
            params: [
                BridgeScenarioParam(
                    key: "code", kind: "string",
                    required: false),
            ],
            grades: [
                "preference": "proven",
                "resolution": "proven",
                "uiPresentation": "unknown",
            ],
            summary: "切语言→验生效码→切回原码"
                + "（桥腿；UI 呈现腿归 U5）"),
        BridgeScenarioDescriptor(
            id: "delete_restore_roundtrip",
            requiredScopes: ["write"],
            containsHighRisk: true,
            requiresUserDirective: true,
            phases: "single",
            fixture: "template",
            params: [
                BridgeScenarioParam(
                    key: "includePermanent",
                    kind: "bool", required: false),
            ],
            grades: [
                "data": "proven",
                "persistence": "proven",
            ],
            summary: "夹具软删→恢复回读→再软删"
                + "→跨旧窗时长仍在回收集（负对"
                + "照）→回收漏斗定删（可选永删"
                + "段：另一夹具软删后永删，段内另"
                + "验 ops；整场两段从严，见报告；"
                + "feat_recycle_bin 改判窗语义）"),
        BridgeScenarioDescriptor(
            id: "delete_burst_roundtrip",
            requiredScopes: ["write"],
            containsHighRisk: true,
            requiresUserDirective: true,
            phases: "single",
            fixture: "template",
            params: [],
            grades: [
                "data": "proven",
                "persistence": "proven",
            ],
            summary: "连删压测：4 夹具同回合软删"
                + "（多待删并存）→撤销最近一篇→"
                + "同篇再删（轮次更替 + 旧轮时刻直"
                + "提须被值键控拒）→直提一篇→余篇"
                + "跨旧窗时长不自动删（负对照）→"
                + "逐篇直提定删，全程待删集与库计"
                + "数对账（fix_consecutive_"
                + "delete_crash；feat_recycle_bin "
                + "改判到期腿）"),
        BridgeScenarioDescriptor(
            id: "recycle_bin_roundtrip",
            requiredScopes: ["write"],
            containsHighRisk: true,
            requiresUserDirective: true,
            phases: "single",
            fixture: "template",
            params: [],
            grades: [
                "data": "proven",
                "persistence": "proven",
            ],
            summary: "回收页全环（feat_recycle_"
                + "bin）：两夹具软删进回收集可回"
                + "读→恢复非最近一篇回库（旧仅最"
                + "近一篇能力的补齐断言）→再软删"
                + "→跨旧窗时长不自动删（负对照）"
                + "→经回收漏斗逐篇定删→库计数与"
                + "全集对账回基线（附件字节收敛"
                + "归孤儿回收线，本景只断言备忘"
                + "面）"),
        BridgeScenarioDescriptor(
            id: "attachment_gc_roundtrip",
            requiredScopes: ["write"],
            containsHighRisk: true,
            requiresUserDirective: true,
            phases: "single",
            fixture: "template",
            params: [],
            grades: [
                "data": "proven",
                "persistence": "proven",
            ],
            summary: "孤儿附件回收：三夹具（独有"
                + "/共享/待删附件）→软删入回收"
                + "集→经回收漏斗显式定删→回收"
                + "对账（独有件回收、共享件留至"
                + "最后一份引用消失、集内未定"
                + "删保留、恢复后仍在；fix_"
                + "orphan_attachment_gc；旧「窗"
                + "口定删」驱动随 0.9.81 两态模"
                + "型退役，fix_gc_scene_step4 "
                + "改判显式定删、判据不变）"),
        BridgeScenarioDescriptor(
            id: "drag_semantic_reorder",
            requiredScopes: ["write"],
            containsHighRisk: false,
            requiresUserDirective: false,
            phases: "single",
            fixture: "template",
            params: [],
            grades: [
                "blockOrder": "proven",
                "persistence": "proven",
                "gestureFeel": "unknown",
            ],
            summary: "多块夹具经移块内部路径两次"
                + "重排→回读块序→导航通道重开再"
                + "回读（语义序与落盘面）"),
        BridgeScenarioDescriptor(
            id: "create_transition",
            requiredScopes: ["write"],
            containsHighRisk: false,
            requiresUserDirective: false,
            phases: "single",
            fixture: "template",
            params: [],
            grades: [
                "settleData": "proven",
                "smoothness": "unknown",
            ],
            summary: "经新建同路建夹具并打开，解"
                + "析 CREATE settle 分段对基线护"
                + "栏（超护栏标 degraded 不判红）"),
        BridgeScenarioDescriptor(
            id: "bg_apply_instant",
            requiredScopes: ["write"],
            containsHighRisk: false,
            requiresUserDirective: false,
            phases: "single",
            fixture: "template",
            params: [],
            grades: [
                "propagation": "proven",
                "renderReadback": "proven",
            ],
            summary: "背景换图即时生效真实路径"
                + "（fix_bg_apply_instant）：夹具"
                + "经导航通道真开编辑器→在席编辑"
                + "器经选图回调同一落值入口连换三"
                + "图（fill/stretch/extend 三态）"
                + "→全程不关编辑器，断言层判读面"
                + "（editor.background）与 BGAPPLY"
                + " trig=change/BGFILL 账即时换新"
                + " fid→换色与清除同断（0.9.84–"
                + "0.9.87 四轮返工的真实路径防回"
                + "归；坏构建下层恒旧值、轮询超时"
                + "判红）"),
        BridgeScenarioDescriptor(
            id: "snapshot_restore_drill",
            requiredScopes: ["ops"],
            containsHighRisk: true,
            requiresUserDirective: true,
            phases: "single",
            fixture: "template",
            params: [
                BridgeScenarioParam(
                    key: "armRestore",
                    kind: "bool", required: false),
            ],
            grades: [
                "persistence": "proven",
            ],
            summary: "快照→变更→恢复→verifyStore"
                + " 对账（恢复目标恒为本景自取快"
                + "照；须 armRestore 武装 + 整场"
                + "两段 + 用户指令三重门，见 §8 "
                + "风险 3）"),
        BridgeScenarioDescriptor(
            id: "snapshot_pending_window_restore",
            requiredScopes: ["ops"],
            containsHighRisk: true,
            requiresUserDirective: true,
            phases: "single",
            fixture: "template",
            params: [
                BridgeScenarioParam(
                    key: "armRestore",
                    kind: "bool", required: false),
            ],
            grades: [
                "persistence": "proven",
            ],
            summary: "回收集铸快照回归格（快照线"
                + "缺陷二）：夹具软删入回收集→集"
                + "非空时铸快照→经回收漏斗定删"
                + "→恢复该快照→清单哈希/计数同域"
                + "对账（旧全行哈希域下此链必挂 "
                + "snapshot_failed）；武装门与 "
                + "drill 同集（armGatedIds）；"
                + "feat_recycle_bin 改判到期腿为"
                + "显式定删，景 id 沿革保留"),
        BridgeScenarioDescriptor(
            id: "snapshot_deleted_rows_restore",
            requiredScopes: ["ops"],
            containsHighRisk: true,
            requiresUserDirective: true,
            phases: "single",
            fixture: "template",
            params: [
                BridgeScenarioParam(
                    key: "armRestore",
                    kind: "bool", required: false),
            ],
            grades: [
                "persistence": "proven",
            ],
            summary: "已删态行快照回归格（fix_"
                + "snapshot_zip_domain，四方同源"
                + "的计数面）：三夹具（存活/软删"
                + "留回收集/软删后显式定删）→铸"
                + "快照→zip 条目数/清单计数/活篇"
                + "数三面对账→恢复→已删两态均不"
                + "复活、哈希/计数与清单逐值一致"
                + "；武装门与 drill 同集"
                + "（armGatedIds）；feat_recycle_"
                + "bin 改判真删腿为显式定删"),
        BridgeScenarioDescriptor(
            id: "safe_mode_drill",
            requiredScopes: ["ops"],
            containsHighRisk: true,
            requiresUserDirective: true,
            phases: "crossRestart",
            fixture: "none",
            params: [],
            grades: [
                "launchStateMachine": "proven",
            ],
            summary: "布防→人工重开进安全模式"
                + "→（安全模式内自检腿为助手侧"
                + "编排，引擎不执行）→尝试正常"
                + "启动→模式翻转/下次正常启动后"
                + "引擎续跑回读布防消费留痕关单"
                + "（跨模式景；只读打开腿为条"
                + "件项未含）"),
        BridgeScenarioDescriptor(
            id: "ops_command_drill",
            requiredScopes: ["ops"],
            containsHighRisk: true,
            requiresUserDirective: true,
            phases: "crossRestart",
            fixture: "none",
            params: [
                BridgeScenarioParam(
                    key: "stepName",
                    kind: "string", required: false),
                BridgeScenarioParam(
                    key: "awaitReopen",
                    kind: "bool", required: false),
            ],
            grades: [
                "opsChain": "proven",
            ],
            summary: "桥运维命令全链演练：预检"
                + "→签发→状态回读→撤销→失效确"
                + "认（点名对象恒为无影响非核心"
                + "步，缺省公式预热）；await"
                + "Reopen=true 时签发后挂起，重"
                + "开后验合并生效（bootApplied "
                + "+ LAUNCH bridgeOps 摘要 + 消"
                + "费计数）再撤销关单"),
        BridgeScenarioDescriptor(
            id: "cache_clear_drill",
            requiredScopes: ["ops"],
            containsHighRisk: true,
            requiresUserDirective: true,
            phases: "single",
            fixture: "none",
            params: [],
            grades: [
                "cacheBytes": "proven",
            ],
            summary: "清缓存演练（M3c 条件项转"
                + "正）：经 rescue_clear_caches "
                + "内部同路清可再生缓存，回清"
                + "前/清后字节 + 动作留痕断言"
                + "（清单 S7 口径，不动数据）"),
        BridgeScenarioDescriptor(
            id: "home_scroll_perf",
            requiredScopes: ["write"],
            containsHighRisk: true,
            requiresUserDirective: true,
            phases: "single",
            fixture: "template",
            params: [
                BridgeScenarioParam(
                    key: "count",
                    kind: "number", required: false),
            ],
            grades: [
                "frameMetrics": "proven",
                "gestureFeel": "unknown",
                "coldLoad": "inferred",
            ],
            summary: "首页滚动性能与规模量测"
                + "（fix_home_scroll_perf）："
                + "count 篇合成夹具（~4% 置顶、"
                + "~45% 图篇、createdAt 散 400 "
                + "天、~10% 含搜索针词、图片为"
                + "场景内新铸真实 JPEG 共享 fid）"
                + "→ 全量解析量测 → 首帧落定 → "
                + "定距定速程序化滚动（帧量测器"
                + "强制会话：帧分布/长帧/分桶构"
                + "成 + 状态栏 flip 序列账）→ 搜"
                + "索两针 → 开篇 → 内存驻留；"
                + "count 缺省/0 = 只量现库不播"
                + "种。程序化滚动与真手指差在输"
                + "入面、帧构成同路可判读"),
        BridgeScenarioDescriptor(
            id: "persist_snapshot_isolation",
            requiredScopes: ["write"],
            containsHighRisk: false,
            requiresUserDirective: false,
            phases: "single",
            fixture: "template",
            params: [],
            grades: [
                "isolation": "proven",
                "coverDiag": "proven",
            ],
            summary: "落盘态隔离（fix_persist_"
                + "premutation_leak）：夹具（图块"
                + " fidA + 段落）经导航通道真开编"
                + "辑器 → 在席经换图命名入口换 "
                + "fidB（防抖窗内未落盘）→ 桥 "
                + "落盘态读面回读恒 A（docHash"
                + " / 封面 = A；负对照：活态哈希已"
                + "变、直读活态即红）→ saveNow 落"
                + "盘 → 回读收敛 B + MEMO persist "
                + "coverchg A->B 记行在位（S11 取"
                + "证面恢复）"),
    ]

    static func descriptor(
        _ id: String) -> BridgeScenarioDescriptor? {
        all.first { $0.id == id }
    }

    /// 参数面校验（方案 §5.3）：只许声明表内的
    /// 标量键，表外键/类型不符/必填缺失一律
    /// invalid_params；声明表本身零正文键（B27-4
    /// 断言守）。值域校验只做注册表可判定的：
    /// language_roundtrip 的 code 须为五语码。
    static func validateParams(
        _ desc: BridgeScenarioDescriptor,
        _ params: [String: Any]) -> BridgeToolError? {
        let declared = Dictionary(
            uniqueKeysWithValues:
                desc.params.map { ($0.key, $0) })
        for key in params.keys
        where declared[key] == nil {
            return .invalidParams(
                "scenario \(desc.id): undeclared "
                + "param \(key)")
        }
        for p in desc.params {
            guard let v = params[p.key] else {
                if p.required {
                    return .invalidParams(
                        "scenario \(desc.id): param "
                        + "\(p.key) required")
                }
                continue
            }
            switch p.kind {
            case "string":
                if !(v is String) {
                    return .invalidParams(
                        "scenario \(desc.id): param "
                        + "\(p.key) must be string")
                }
            case "bool":
                if !(v is Bool) {
                    return .invalidParams(
                        "scenario \(desc.id): param "
                        + "\(p.key) must be bool")
                }
            case "number":
                if !(v is NSNumber) || v is Bool {
                    return .invalidParams(
                        "scenario \(desc.id): param "
                        + "\(p.key) must be number")
                }
            default:
                break
            }
        }
        if desc.id == "language_roundtrip",
           let code = params["code"] as? String,
           !LangStore.codes.contains(code) {
            return .invalidParams(
                "scenario language_roundtrip: code "
                + "must be one of "
                + LangStore.codes.joined(
                    separator: "/"))
        }
        if desc.id == "weather_lang_roundtrip",
           let code = params["code"] as? String,
           !LangStore.codes.contains(code) {
            return .invalidParams(
                "scenario weather_lang_roundtrip: "
                + "code must be one of "
                + LangStore.codes.joined(
                    separator: "/"))
        }
        // 运维命令演练的点名步必须是可 guard
        // 步（方案 §2.3：点名对象选对当前验证
        // 无影响的非核心步）——核心步/未登记步
        // 在受理层即拒，不许演练景把命令签到
        // 无效步上假成功。
        if desc.id == "ops_command_drill",
           let step = params["stepName"] as? String,
           !BridgeOpsTools.guardableOpsSteps
            .contains(step) {
            return .invalidParams(
                "scenario ops_command_drill: "
                + "stepName must be a guardable "
                + "non-core step")
        }
        return nil
    }

    /// 可用性（scenarios_list 逐景计算，方案
    /// §2）：不可用的场景在清单里就现形，不等
    /// 跑起来才拒。
    static func availability(
        _ desc: BridgeScenarioDescriptor,
        library: Library?,
        coordinator: BridgeCoordinator) -> String {
        guard let library else {
            return "library_unavailable"
        }
        if library.bootIsSafe {
            return "safe_mode_limited"
        }
        if library.isReadOnly {
            return "read_only_mode"
        }
        if desc.wiringMissing {
            return "wiring_missing"
        }
        // 快照恢复景的武装门（方案 §8 风险 3）：
        // 全库恢复演练默认不标 available，须
        // run 时 params 显式 armRestore: true
        // 才可跑——可用性面先以 arm_required
        // 现形，受理层同口径拒绝未武装的 run。
        if BridgeScenarioRegistry.armGatedIds
            .contains(desc.id) {
            return "arm_required"
        }
        let missing = desc.requiredScopes.filter {
            !coordinator.scopes.contains($0)
        }
        if let layer = missing.first {
            return "scope_missing:\(layer)"
        }
        return "available"
    }
}

// ── run 日志（journal）──
// 落点 Application Support/bridge-scenarios/
// runs.json（与快照同域、独立目录；不进用户备
// 份 ZIP、不进 Diag 域）。每 run 一条，保留最
// 近 10 个；scenarios_get_result 只读 journal
// 组装证据包（进程重启后仍可回读——跨重启景
// 的必需口径，方案 §4.2）。

struct BridgeScenarioRun: Codable {
    var runId: String
    var scenarioId: String
    var paramsHash: String
    /// running / awaiting_manual_reopen / done /
    /// failed / expired。
    var status: String
    /// 终态码（ok / step_failed / run_timeout /
    /// hygiene_failed / language_left_changed /
    /// resume_condition_mismatch / expired /
    /// scenario_missing；运行中为 running，挂起
    /// 中为 awaiting_manual_reopen）。
    var code: String
    var stepCursor: Int = 0
    var fixtureIds: [String] = []
    var preLibraryHash: String = ""
    var postLibraryHash: String = ""
    var originBootSessionId: String = ""
    var createdAtMs: Int64 = 0
    var updatedAtMs: Int64 = 0
    /// 步记录与证据以 JSON 串落盘（[String: Any]
    /// 不直接 Codable；组装口径与 UITestJob
    /// payload 同形）。
    var stepsJSON: String = "[]"
    var evidenceJSON: String = "{}"
}

enum BridgeScenarioJournal {
    static var dirPath: String {
        let base = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask)[0]
        let d = base.appendingPathComponent(
            "bridge-scenarios").path
        try? FileManager.default.createDirectory(
            atPath: d, withIntermediateDirectories: true)
        return d
    }

    static var filePath: String {
        dirPath + "/runs.json"
    }

    static func load() -> [BridgeScenarioRun] {
        guard let data = try? Data(contentsOf:
                URL(fileURLWithPath: filePath)),
              let runs = try? JSONDecoder().decode(
                [BridgeScenarioRun].self, from: data)
        else { return [] }
        return runs
    }

    @discardableResult
    static func save(
        _ runs: [BridgeScenarioRun]) -> Bool {
        let sorted = runs.sorted {
            $0.createdAtMs < $1.createdAtMs
        }
        let kept = Array(sorted.suffix(10))
        if kept.count < sorted.count {
            DiagLog.shared.log(.info,
                "SCENARIO journal prune dropped="
                + "\(sorted.count - kept.count)")
        }
        guard let data = try? JSONEncoder()
            .encode(kept) else { return false }
        do {
            try data.write(
                to: URL(fileURLWithPath: filePath),
                options: .atomic)
            return true
        } catch { return false }
    }

    @discardableResult
    static func upsert(
        _ run: BridgeScenarioRun) -> Bool {
        var all = load()
        if let i = all.firstIndex(
            where: { $0.runId == run.runId }) {
            all[i] = run
        } else {
            all.append(run)
        }
        return save(all)
    }

    static func run(
        _ runId: String) -> BridgeScenarioRun? {
        load().first { $0.runId == runId }
    }
}

// ── 步模型与运行上下文 ──
// 步类型封闭集（方案 §4.1）：callInternal（调
// 已有工具的内部实现函数——分发器 case 背后同
// 一函数，不经中继往返、不重复过门，门在 run
// 受理时按描述符一次验足）、invokeService（调
// 内部服务）、waitDiag、assert、suspend、
// measureInternal（Diag 内部解析）。不接受桥
// 上传任意步序列/代码/方法名。

struct BridgeScenarioStepOutcome {
    var ok = true
    var assertions: [UITestAssertion] = []
    var note: String?
    /// true → 本步后挂起（跨重启景的 suspend 步）。
    var suspend = false
}

struct BridgeScenarioStep {
    let kind: String
    let label: String
    let body: (BridgeScenarioContext,
               @escaping (BridgeScenarioStepOutcome)
                -> Void) -> Void
}

final class BridgeScenarioContext {
    let runId: String
    let descriptor: BridgeScenarioDescriptor
    let params: [String: Any]
    let library: Library
    let startedAt = Date()
    /// 单会话段总时长硬顶 120 秒（方案 §4.2）；
    /// 跨重启景的挂起段不计时（7 天过期兜底）。
    let deadline: Date
    var stepStart = Date()
    /// 步间传递面（before 态/中间回读）。须跨重
    /// 启保留的内容由场景步显式写进 evidence 的
    /// phaseA 段（journal 落盘），scratch 只活
    /// 本段进程内。
    var scratch: [String: Any] = [:]
    var measurements: [String: Any] = [:]
    var detail: [String: Any] = [:]
    var conclusion: [String: Any] = [:]
    var stepRecords: [[String: Any]] = []
    /// 写步前已取的快照 id（收尾记账判据）。
    var snapshotId: String?
    /// 场景自定义终态码（优先于 step_failed，如
    /// language_left_changed）。
    var forcedCode: String?
    /// 本 run 建的夹具 id 集（M3b 写景）：收尾
    /// 清理链与 journal fixture.ids 的单一来源。
    var fixtureIds: [String] = []
    /// 收尾清理验净后仍残留的夹具 id（快照线缺
    /// 陷一）：清理链逐篇验净、残留在此点名，终
    /// 态据此升级 hygiene_failed——不许静默残留
    /// （旧形态清理只按镜像查找、无验净、恒注销
    /// 登记，残留对后续卫生网不可见）。
    var cleanupResidue: [String] = []

    init(runId: String,
         descriptor: BridgeScenarioDescriptor,
         params: [String: Any], library: Library) {
        self.runId = runId
        self.descriptor = descriptor
        self.params = params
        self.library = library
        self.deadline = Date()
            .addingTimeInterval(120)
    }

    var shortId: String { String(runId.prefix(8)) }

    /// 本步窗口内的 Diag 行（ts ≥ 步起始）。
    func windowEntries() -> [DiagEntry] {
        let from = stepStart.timeIntervalSince1970
        return DiagLog.shared.today.filter {
            $0.ts >= from
        }
    }

    /// 轮询原语（与驱动同口径：100ms 一轮、总
    /// 截止在此收口）。
    func poll(timeoutMs: Int,
              _ cond: @escaping () -> Bool,
              done: @escaping (Bool) -> Void) {
        let limit = Date().addingTimeInterval(
            Double(timeoutMs) / 1000)
        func tick() {
            if Date() > deadline {
                done(false)
                return
            }
            if cond() { done(true); return }
            if Date() >= limit { done(false); return }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.1) { tick() }
        }
        tick()
    }

    /// 写步目标守卫（方案 §4.3）：场景的一切写
    /// 步先验目标 id ∈ 夹具登记集，不在集内以
    /// fixture_guard 中止——结构上够不到用户既
    /// 有笔记的写面。M3a 四景无夹具写步，本守
    /// 卫为 M3b 写景的引擎内单点，先行在位。
    func fixtureGuard(_ memoId: String) -> Bool {
        UITestFixture.isFixture(memoId)
    }
}

// ── 引擎 ──

final class BridgeScenarioEngine {
    static let shared = BridgeScenarioEngine()

    private var activeCtx: BridgeScenarioContext?
    private var activeRun: BridgeScenarioRun?

    var activeRunId: String? { activeCtx?.runId }
    /// 引擎或驱动任一在跑（scenarios_list 回读）。
    var anyRunBusy: Bool {
        activeCtx != nil || UITestDriver.shared.isBusy
    }

    static var runConflictError: BridgeToolError {
        BridgeToolError(
            code: "run_conflict",
            message: "another uitest/scenario run "
                + "is in progress")
    }

    private func makeRunId() -> String {
        UUID().uuidString.prefix(8).lowercased()
            + "-" + String(UUID().uuidString
                .prefix(4)).lowercased()
    }

    // ── 受理（分发器已过声明制 scope 门、参数
    // 面校验与数据写前置门）──

    func begin(
        descriptor: BridgeScenarioDescriptor,
        args: [String: Any], library: Library
    ) -> Result<String, BridgeToolError> {
        guard activeCtx == nil else {
            return .failure(Self.runConflictError)
        }
        let runId = makeRunId()
        guard UITestDriver.shared
            .tryClaimExternalRun(runId) else {
            return .failure(Self.runConflictError)
        }
        let params = args["params"]
            as? [String: Any] ?? [:]
        var run = BridgeScenarioRun(
            runId: runId,
            scenarioId: descriptor.id,
            paramsHash: BridgeDispatcher
                .paramsHash(args),
            status: "running", code: "running")
        run.preLibraryHash = library.libraryHash()
        run.originBootSessionId =
            BridgeCoordinator.shared.bootSessionId
        run.createdAtMs = Library.epochMs()
        run.updatedAtMs = run.createdAtMs
        guard BridgeScenarioJournal.upsert(run) else {
            UITestDriver.shared
                .releaseExternalRun(runId)
            return .failure(BridgeToolError(
                code: "journal_write_failed",
                message: "scenario journal is not "
                    + "writable; run not started",
                retryable: true))
        }
        let ctx = BridgeScenarioContext(
            runId: runId, descriptor: descriptor,
            params: params, library: library)
        activeCtx = ctx
        activeRun = run
        DiagLog.shared.log(.info,
            "SCENARIO run begin run=\(ctx.shortId) "
            + "scenario=\(descriptor.id)")
        // 场景卫生普查（fix_scenario_fixture_
        // hygiene）：run 起点全库附件普查落
        // scratch——收尾对账与 GC 景步内硬
        // 锁的基线（在册集/引用集/存量孤儿
        // 集）。每个 run 起点恰一份，续跑段
        // 不复铸（其 ctx 另建、对账自然降
        // 级，见收尾对账注）。
        let hygieneCensus =
            ScenarioAttachmentHygiene.census(
                library: library)
        ctx.scratch["hygieneAll"] =
            Array(hygieneCensus.all)
        ctx.scratch["hygieneReferenced"] =
            Array(hygieneCensus.referenced)
        ctx.scratch["hygienePreOrphans"] =
            Array(hygieneCensus.all.subtracting(
                hygieneCensus.referenced))
        DiagLog.shared.log(.info,
            "SCENARIO hygiene census "
            + "run=\(ctx.shortId) "
            + "attachments="
            + "\(hygieneCensus.all.count) "
            + "referenced="
            + "\(hygieneCensus.referenced.count) "
            + "preOrphans="
            + "\(hygieneCensus.all.subtracting(hygieneCensus.referenced).count)")
        // 桥实况调度钩子（fix_live_activity_
        // scheduling）：场景 run 是异步工作区间
        // ——受理成功点记 began、releaseClaim 收
        // 敛点记 ended（续跑入口同例），活动覆
        // 盖 run 全程而非 scenarios_run 调用本
        // 身的一瞬。
        MomentLiveOps.shared.bridgeWorkBegan(
            label: "scenario:\(descriptor.id)",
            title: Lang.t("liveops.bridge_session"),
            detail: BridgeCoordinator.shared
                .bridgeLiveDetail)
        execute(run: run, ctx: ctx,
                steps: BridgeScenarios.mainSteps(
                    for: descriptor.id),
                index: 0)
        return .success(runId)
    }

    // ── 步进 ──

    private func execute(
        run: BridgeScenarioRun,
        ctx: BridgeScenarioContext,
        steps: [BridgeScenarioStep], index: Int) {
        guard index < steps.count else {
            finish(run: run, ctx: ctx, code: "ok")
            return
        }
        if Date() > ctx.deadline {
            finish(run: run, ctx: ctx,
                   code: "run_timeout")
            return
        }
        let step = steps[index]
        ctx.stepStart = Date()
        let t0 = Date()
        step.body(ctx) { [weak self] outcome in
            guard let self else { return }
            let ms = Int(Date()
                .timeIntervalSince(t0) * 1000)
            var record: [String: Any] = [
                "n": ctx.stepRecords.count + 1,
                "kind": step.kind,
                "label": step.label,
                "waitMs": ms,
                "ok": outcome.ok,
                "assertions": outcome.assertions
                    .map { $0.dict },
                "diag": ctx.windowEntries()
                    .filter { e in
                        e.text.hasPrefix("SCENARIO ")
                            || e.text.hasPrefix(
                                "BRIDGE ")
                            || e.text.hasPrefix(
                                "WEATHER ")
                            || e.text.hasPrefix(
                                "OPS ")
                            || e.text.hasPrefix(
                                "DRAG ")
                            || e.text.hasPrefix(
                                "LANG ")
                    }
                    .map { $0.line },
            ]
            if let note = outcome.note {
                record["note"] = note
            }
            ctx.stepRecords.append(record)
            for a in outcome.assertions where !a.pass {
                DiagLog.shared.log(.warn,
                    "SCENARIO assert fail run="
                    + "\(ctx.shortId) "
                    + "name=\(a.name)")
            }
            DiagLog.shared.log(.info,
                "SCENARIO step run=\(ctx.shortId) "
                + "n=\(ctx.stepRecords.count) "
                + "ok=\(outcome.ok ? 1 : 0) "
                + "ms=\(ms)")
            var run = run
            run.stepCursor = ctx.stepRecords.count
            run.updatedAtMs = Library.epochMs()
            self.persist(run: run, ctx: ctx)
            self.activeRun = run
            if outcome.suspend {
                self.suspend(run: run, ctx: ctx)
                return
            }
            guard outcome.ok else {
                self.finish(
                    run: run, ctx: ctx,
                    code: ctx.forcedCode
                        ?? "step_failed")
                return
            }
            DispatchQueue.main.async {
                self.execute(run: run, ctx: ctx,
                             steps: steps,
                             index: index + 1)
            }
        }
    }

    /// journal 写穿：步界/状态迁移即落盘（证据
    /// 累积体随行），进程被杀后 journal 仍是真源。
    private func persist(
        run: BridgeScenarioRun,
        ctx: BridgeScenarioContext) {
        var run = run
        run.fixtureIds = ctx.fixtureIds
        run.stepsJSON = BridgeJSON.stringify(
            ctx.stepRecords) ?? "[]"
        let evidence: [String: Any] = [
            "measurements": ctx.measurements,
            "detail": ctx.detail,
            "conclusion": ctx.conclusion,
        ]
        run.evidenceJSON = BridgeJSON.stringify(
            evidence) ?? "{}"
        BridgeScenarioJournal.upsert(run)
    }

    // ── 挂起与收尾 ──

    private func suspend(
        run: BridgeScenarioRun,
        ctx: BridgeScenarioContext) {
        var run = run
        run.status = "awaiting_manual_reopen"
        run.code = "awaiting_manual_reopen"
        run.updatedAtMs = Library.epochMs()
        persist(run: run, ctx: ctx)
        DiagLog.shared.log(.info,
            "SCENARIO suspend run=\(ctx.shortId) "
            + "phase=awaiting_manual_reopen")
        releaseClaim(ctx)
    }

    private func finish(
        run: BridgeScenarioRun,
        ctx: BridgeScenarioContext, code: String) {
        // M3b 收尾链（方案 §4.1/§4.3）：带夹具
        // 的 run 无论成败先走夹具清理（关在席 →
        // 软删 → 立即真删 → 注销登记），清理落
        // 定后才算 postHash 对账——与驱动清理同
        // 链；无夹具景（M3a）直达收尾，行为不变。
        guard !ctx.fixtureIds.isEmpty else {
            finishAfterCleanup(run: run, ctx: ctx,
                               code: code)
            return
        }
        BridgeScenarioFixtureCleanup.run(ctx: ctx) {
            [weak self] in
            self?.finishAfterCleanup(
                run: run, ctx: ctx, code: code)
        }
    }

    private func finishAfterCleanup(
        run: BridgeScenarioRun,
        ctx: BridgeScenarioContext, code: String) {
        var run = run
        var code = code
        // 清理残留升级（快照线缺陷一）：收尾清
        // 理验净未过（夹具仍在库）是卫生事故，
        // 按终态码优先级（hygiene_failed 高于
        // aborted_user_active/run_timeout/
        // step_failed/ok）升级；场景自定义终态
        // 码（如 language_left_changed）是本场
        // 首要结局、不覆盖，残留仍记 detail +
        // Diag 点名。
        if !ctx.cleanupResidue.isEmpty {
            ctx.detail["cleanupResidue"] =
                ctx.cleanupResidue
            DiagLog.shared.log(.error,
                "SCENARIO hygiene run=\(ctx.shortId) "
                + "cleanupResidue="
                + "\(ctx.cleanupResidue.count)")
            if ["ok", "step_failed", "run_timeout",
                "aborted_user_active"].contains(code) {
                code = "hygiene_failed"
            }
        }
        let postHash = ctx.library.libraryHash()
        run.postLibraryHash = postHash
        // 卫生对账（方案 §4.3）：单会话景全程库
        // 哈希应守恒（M3a 四景均不写库数据），漂
        // 移即全场降格 hygiene_failed；跨重启景
        // 的挂起窗含用户正常使用，只记账不降格。
        if ctx.descriptor.phases == "single" {
            let match = postHash
                == run.preLibraryHash
            DiagLog.shared.log(.info,
                "SCENARIO hygiene run=\(ctx.shortId) "
                + "hashMatch=\(match ? 1 : 0)")
            if !match, code == "ok" {
                code = "hygiene_failed"
            }
        }
        run.code = code
        run.status = code == "ok" ? "done" : "failed"
        run.updatedAtMs = Library.epochMs()
        persist(run: run, ctx: ctx)
        if ctx.snapshotId != nil {
            BridgeWriteSupport.shared
                .recordCompletion(
                    tool: "scenarios_run",
                    idemKey: nil, idemHash: "",
                    payload: [
                        "preDocHash":
                            run.preLibraryHash,
                        "postDocHash": postHash,
                    ])
        }
        DiagLog.shared.log(
            code == "ok" ? .info : .warn,
            "SCENARIO run end run=\(ctx.shortId) "
            + "code=\(code)")
        releaseClaim(ctx)
    }

    private func releaseClaim(
        _ ctx: BridgeScenarioContext) {
        // 桥实况调度钩子出口（与 begin/续跑受理
        // 点成对）：run 终局（完成/挂起）收敛于
        // 此，工作区间到此为止。
        MomentLiveOps.shared.bridgeWorkEnded()
        UITestDriver.shared.releaseExternalRun(
            ctx.runId)
        if activeCtx?.runId == ctx.runId {
            activeCtx = nil
            activeRun = nil
        }
    }

    // ── 跨重启续跑（双钩子，方案 §4.2）──
    // 钩子一：BridgeCoordinator.start 尾（via=
    // boot，新进程扫 journal）；钩子二：
    // rescue_try_normal_start 模式翻转点（via=
    // modeflip，同进程回 normal 后通知）。续跑
    // 前先验条件（库就绪/bootMode 与场景预期相
    // 符/会话关系），不符标 failed 并保留证据，
    // 不强行收尾出假结论。

    func resumePendingRuns(
        library: Library, via: String) {
        resumeWhenReady(library: library, via: via,
                        attempt: 0)
    }

    func noteModeFlippedToNormal(library: Library) {
        resumePendingRuns(library: library,
                          via: "modeflip")
    }

    private func resumeWhenReady(
        library: Library, via: String, attempt: Int) {
        // OPS 点名禁桥时桥不启动、场景面不在位：
        // 挂起 run 留待后续钩子，不在此消费。
        guard !BridgeCoordinator.shared.opsDisabled
        else { return }
        guard library.isDbOpen, library.didLoad else {
            if attempt < 120 {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.5) {
                    [weak self] in
                    self?.resumeWhenReady(
                        library: library, via: via,
                        attempt: attempt + 1)
                }
            }
            return
        }
        let awaiting = BridgeScenarioJournal.load()
            .filter {
                $0.status == "awaiting_manual_reopen"
            }
        for run in awaiting {
            evaluateResume(run: run,
                           library: library, via: via,
                           claimTries: 0)
        }
    }

    private func evaluateResume(
        run: BridgeScenarioRun, library: Library,
        via: String, claimTries: Int) {
        var run = run
        let boot = BridgeCoordinator.shared
            .bootSessionId
        if via == "boot",
           run.originBootSessionId == boot {
            return // 同进程，非重开
        }
        if via == "modeflip",
           run.originBootSessionId != boot,
           run.scenarioId != "safe_mode_drill" {
            return // 非本进程挂起的 run
        }
        // safe_mode_drill 例外（M3c）：run 在布
        // 防前的正常会话挂起、用户重开进安全模
        // 式是另一 boot 会话，try_normal 的模式
        // 翻转发生在安全会话进程内——origin 与
        // 当前 boot 天然不同，跨模式景按场景豁
        // 免同会话要求，续跑条件由收尾步回读布
        // 防审计逐项验（审计不在/ id 不符即步
        // 失败，不在此处先行放行结论）。
        guard let desc = BridgeScenarioRegistry
            .descriptor(run.scenarioId) else {
            run.status = "failed"
            run.code = "scenario_missing"
            run.updatedAtMs = Library.epochMs()
            BridgeScenarioJournal.upsert(run)
            DiagLog.shared.log(.warn,
                "SCENARIO run end run="
                + "\(String(run.runId.prefix(8))) "
                + "code=scenario_missing")
            return
        }
        // 挂起超 7 天自动过期关单（方案 §2.1）。
        if Library.epochMs() - run.updatedAtMs
            > 7 * 86_400_000 {
            run.status = "expired"
            run.code = "expired"
            run.updatedAtMs = Library.epochMs()
            BridgeScenarioJournal.upsert(run)
            DiagLog.shared.log(.warn,
                "SCENARIO run end run="
                + "\(String(run.runId.prefix(8))) "
                + "code=expired")
            return
        }
        // bootMode 预期：M3a 跨重启景恒预期
        // normal 重开（ops_convergence 的 boot
        // Applied 在安全模式判定下不构成收敛证
        // 据）；modeflip 路径到达此处即已 normal。
        // safe_mode_drill 例外（M3c）：重开进安
        // 全模式正是本景的预期中段（布防就是为
        // 此）——不判 mismatch、不消费 run，留
        // awaiting 待模式翻转/下次正常启动的钩
        // 子续跑（引擎在安全模式本就不执行，留
        // 待是唯一诚实形态）。
        if via == "boot", library.bootIsSafe,
           run.scenarioId == "safe_mode_drill" {
            DiagLog.shared.log(.info,
                "SCENARIO resume deferred run="
                + "\(String(run.runId.prefix(8))) "
                + "reason=safe_mode_expected")
            return
        }
        if via == "boot", library.bootIsSafe {
            run.status = "failed"
            run.code = "resume_condition_mismatch"
            run.updatedAtMs = Library.epochMs()
            var evidence = BridgeJSON.parseObject(
                run.evidenceJSON) ?? [:]
            var conclusion = evidence["conclusion"]
                as? [String: Any] ?? [:]
            conclusion["resumeNote"] =
                "reopened in safe mode; scenario "
                + "expected a normal reopen"
            evidence["conclusion"] = conclusion
            run.evidenceJSON = BridgeJSON.stringify(
                evidence) ?? run.evidenceJSON
            BridgeScenarioJournal.upsert(run)
            DiagLog.shared.log(.warn,
                "SCENARIO run end run="
                + "\(String(run.runId.prefix(8))) "
                + "code=resume_condition_mismatch")
            return
        }
        guard activeCtx == nil else {
            retryResumeLater(run: run,
                             library: library, via: via,
                             claimTries: claimTries)
            return
        }
        guard UITestDriver.shared
            .tryClaimExternalRun(run.runId) else {
            retryResumeLater(run: run,
                             library: library, via: via,
                             claimTries: claimTries)
            return
        }
        run.status = "running"
        run.code = "running"
        run.updatedAtMs = Library.epochMs()
        BridgeScenarioJournal.upsert(run)
        let params: [String: Any] = [:]
        let ctx = BridgeScenarioContext(
            runId: run.runId, descriptor: desc,
            params: params, library: library)
        // 证据与步记录从 journal 恢复续排（步号
        // 跨段连续）。
        let evidence = BridgeJSON.parseObject(
            run.evidenceJSON) ?? [:]
        ctx.measurements = evidence["measurements"]
            as? [String: Any] ?? [:]
        ctx.detail = evidence["detail"]
            as? [String: Any] ?? [:]
        ctx.conclusion = evidence["conclusion"]
            as? [String: Any] ?? [:]
        if let data = run.stepsJSON
            .data(using: .utf8),
           let steps = try? JSONSerialization
            .jsonObject(with: data)
            as? [[String: Any]] {
            ctx.stepRecords = steps
        }
        activeCtx = ctx
        activeRun = run
        DiagLog.shared.log(.info,
            "SCENARIO resume run=\(ctx.shortId) "
            + "via=\(via)")
        // 桥实况调度钩子（与 begin 受理点同例）：
        // 续跑 run 重新进入工作区间，releaseClaim
        // 出口与之成对。
        MomentLiveOps.shared.bridgeWorkBegan(
            label: "scenario:\(desc.id)",
            title: Lang.t("liveops.bridge_session"),
            detail: BridgeCoordinator.shared
                .bridgeLiveDetail)
        execute(run: run, ctx: ctx,
                steps: BridgeScenarios.resumeSteps(
                    for: desc.id),
                index: 0)
    }

    /// 互斥被占（驱动/另一景在跑）时延迟重试，
    /// 有界（15 次 × 2s）后留待下个钩子。
    private func retryResumeLater(
        run: BridgeScenarioRun, library: Library,
        via: String, claimTries: Int) {
        guard claimTries < 15 else {
            DiagLog.shared.log(.warn,
                "SCENARIO resume deferred run="
                + "\(String(run.runId.prefix(8))) "
                + "reason=busy")
            return
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2) { [weak self] in
            self?.evaluateResume(
                run: run, library: library, via: via,
                claimTries: claimTries + 1)
        }
    }
}

// ── 场景附件卫生（fix_scenario_fixture_
// hygiene）──
// 普查与回收对账的共享口径。引用普查与
// core attachment_refs_in_memo_json 逐项同
// 语义（备忘 raw JSON 递归：fileId 键的字
// 符串值 + items 数组的字符串元素）；在册
// 集 = 名册 ∪ 类型表（端侧注册表是磁盘清
// 单的会话镜像，OG150-7 后同摘同登）。
// 缺口实证（2026-11-30 桥验）：定删漏斗的
// 孤儿回收是全库扫描式（storage reclaim_
// orphans_tx——删行后全库无引用即收），场
// 景每次定删都连带清掉库内既存孤儿（本次
// 为用户换掉的两张背景图副本约 14MB），而
// 回收的实际作用域从不入场景断言、静默发
// 生。对账三分（以 run 起点普查为基线）：
// 起点已被引用的附件被回收 = 越界（硬红/
// 记 error——「碰到仍被引用的面」的落点）；
// 起点存量孤儿被回收 = 连带（点名申报、
// 不许静默）；run 内新铸附件被回收 = 夹
// 具自有（正常）。对账读当日内存 Diag 环
// （2000 行上限）：环溢出只会少计连带，步
// 窗口内的硬锁不依赖全 run 对账。
enum ScenarioAttachmentHygiene {

    /// 任意 JSON 值递归引用普查（core 同
    /// 语义：fileId 键 + items 字符串元素）。
    static func collectRefs(
        _ v: Any, into out: inout Set<String>
    ) {
        if let dict = v as? [String: Any] {
            for (k, val) in dict {
                if k == "fileId",
                   let s = val as? String,
                   !s.isEmpty {
                    out.insert(s)
                } else if k == "items",
                          let arr = val as? [Any] {
                    for el in arr {
                        if let s = el as? String,
                           !s.isEmpty {
                            out.insert(s)
                        }
                    }
                }
                collectRefs(val, into: &out)
            }
        } else if let arr = v as? [Any] {
            for el in arr {
                collectRefs(el, into: &out)
            }
        }
    }

    static func refs(of item: MemoItem)
        -> Set<String> {
        var out = Set<String>()
        collectRefs(item.raw, into: &out)
        return out
    }

    /// 全库普查：在册附件集与被引用集（全
    /// 集口径——列表 + 待删集，与回收扫描
    /// 的存续域同面：待删篇行在位仍算引用
    /// 方，回收在删行后重算）。
    static func census(library: Library)
        -> (all: Set<String>,
            referenced: Set<String>) {
        let all = Set(library.attachmentNames.keys)
            .union(library.attachmentTypes.keys)
        var referenced = Set<String>()
        for m in BridgeReadTools
            .allMemos(library) {
            referenced.formUnion(refs(of: m))
        }
        return (all, referenced)
    }

    /// Diag 回收行（ATTACH reclaim memo=…
    /// ids=a,b,c）的实回收 id 集（解析走
    /// Library.parseReclaim 同口径）。
    static func reclaimedIds(
        in entries: [DiagEntry]) -> Set<String> {
        var out = Set<String>()
        for e in entries
        where e.text.hasPrefix(
            "ATTACH reclaim memo=") {
            out.formUnion(
                Library.parseReclaim(e.text).ids)
        }
        return out
    }
}

// ── 夹具收尾清理（M3b，方案 §4.3）──
// 与驱动清理同链：夹具正在编辑器在席时先经
// 导航通道关编辑器，再逐篇走库级清理（待删
// 集内 → 直接真删；在册 → 软删后立即真删），
// 最后注销登记集。引擎 finish 对带夹具的 run
// 无论成败都先走本链再对账（卫生口径的落点）。
// 逐篇验净（快照线缺陷一补）：清理后回读全集
// 确认消失才注销登记；残留点名记入 ctx 并由
// finish 升级终态 hygiene_failed。

enum BridgeScenarioFixtureCleanup {

    static func run(
        ctx: BridgeScenarioContext,
        completion: @escaping () -> Void) {
        let seated = EditorSeatRegistry.shared
            .currentMemoId
        if let seated,
           ctx.fixtureIds.contains(seated) {
            BridgeNavigationChannel.shared
                .requestClose { _ in
                    sweep(ctx: ctx)
                    completion()
                }
        } else {
            sweep(ctx: ctx)
            completion()
        }
    }

    static func sweep(ctx: BridgeScenarioContext) {
        for id in ctx.fixtureIds {
            if ctx.library
                .pendingDeletions[id] != nil {
                ctx.library
                    .commitPendingDeletion(id: id)
            } else if let item = ctx.library.memos
                .first(where: { $0.id == id }) {
                ctx.library.removeSilently(item)
                ctx.library
                    .commitPendingDeletion(id: id)
            }
            // 验净（快照线缺陷一，与驱动清理
            // cleanupFixture 同口径）：删除动作做
            // 过 ≠ 夹具已消失——逐篇以全集回读验
            // 净，确认消失才注销登记 + 记清理行；
            // 仍在者记残留（ctx.cleanupResidue，
            // 终态升级 hygiene_failed 的判据）且
            // 不注销登记，残留对夹具卫生网保持
            // 可见。旧形态无条件注销 + 恒记成功
            // 行，残留自此不可见、静默留库。
            let gone = !BridgeReadTools
                .allMemos(ctx.library)
                .contains { $0.id == id }
            if gone {
                UITestFixture.unregister(id)
                DiagLog.shared.log(.info,
                    "SCENARIO fixture cleanup "
                    + "id=\(id)")
            } else {
                ctx.cleanupResidue.append(id)
                DiagLog.shared.log(.error,
                    "SCENARIO fixture cleanup "
                    + "RESIDUE id=\(id)")
            }
        }
        // 卫生对账（fix_scenario_fixture_
        // hygiene）：以 run 起点普查（引擎
        // begin 落 scratch）为基线，把本
        // run 全部回收行三分入账——连带
        // （存量孤儿）点名记行、越界（起
        // 点已被引用）记 error + 入
        // detail，不许静默。续跑段 scratch
        // 无普查时集合为空、自然降级为只
        // 记 run 内新铸（无假红）。
        let runEntries = DiagLog.shared.today
            .filter {
                $0.ts >= ctx.startedAt
                    .timeIntervalSince1970
            }
        let reclaimed = ScenarioAttachmentHygiene
            .reclaimedIds(in: runEntries)
        let referenced0 = Set(
            ctx.scratch["hygieneReferenced"]
                as? [String] ?? [])
        let preOrphans = Set(
            ctx.scratch["hygienePreOrphans"]
                as? [String] ?? [])
        let collateral = reclaimed
            .intersection(preOrphans)
        let outOfBound = reclaimed
            .intersection(referenced0)
        if !collateral.isEmpty {
            DiagLog.shared.log(.info,
                "SCENARIO cleanup collateral "
                + "reclaim n=\(collateral.count) "
                + "ids=" + collateral.sorted()
                    .joined(separator: ","))
            ctx.detail["cleanupCollateral"] =
                collateral.sorted()
        }
        if !outOfBound.isEmpty {
            DiagLog.shared.log(.error,
                "SCENARIO cleanup OUT-OF-BOUND "
                + "reclaim ids=" + outOfBound
                    .sorted()
                    .joined(separator: ","))
            ctx.detail["hygieneOutOfBound"] =
                outOfBound.sorted()
        }
    }
}

// ── 场景实装（M3a 四景 + M3b 写景，方案
// §2.1/§2.2）──

enum BridgeScenarios {

    static func mainSteps(
        for id: String) -> [BridgeScenarioStep] {
        switch id {
        case "drag_trace_review":
            return dragTraceReviewSteps()
        case "weather_settings_flow":
            return weatherSettingsFlowSteps()
        case "weather_lang_roundtrip":
            return weatherLangRoundtripSteps()
        case "ops_convergence":
            return opsConvergenceMainSteps()
        case "language_roundtrip":
            return languageRoundtripSteps()
        case "delete_restore_roundtrip":
            return deleteRestoreSteps()
        case "delete_burst_roundtrip":
            return deleteBurstSteps()
        case "attachment_gc_roundtrip":
            return attachmentGcSteps()
        case "recycle_bin_roundtrip":
            return recycleBinSteps()
        case "drag_semantic_reorder":
            return dragSemanticReorderSteps()
        case "create_transition":
            return createTransitionSteps()
        case "bg_apply_instant":
            return bgApplyInstantSteps()
        case "persist_snapshot_isolation":
            return persistSnapshotIsolationSteps()
        case "snapshot_restore_drill":
            return snapshotRestoreDrillSteps()
        case "snapshot_pending_window_restore":
            return snapshotPendingWindowRestoreSteps()
        case "snapshot_deleted_rows_restore":
            return snapshotDeletedRowsRestoreSteps()
        case "safe_mode_drill":
            return safeModeDrillMainSteps()
        case "ops_command_drill":
            return opsCommandDrillMainSteps()
        case "cache_clear_drill":
            return cacheClearDrillSteps()
        case "home_scroll_perf":
            return homeScrollPerfSteps()
        default:
            return []
        }
    }

    static func resumeSteps(
        for id: String) -> [BridgeScenarioStep] {
        switch id {
        case "ops_convergence":
            return opsConvergenceResumeSteps()
        case "safe_mode_drill":
            return safeModeDrillResumeSteps()
        case "ops_command_drill":
            return opsCommandDrillResumeSteps()
        default:
            return []
        }
    }

    /// settingsGet 的天气段（双 key 的 state/
    /// source，永不含 key 值——沿 settings_get
    /// 既定口径）。
    private static func weatherDict(
    ) -> [String: Any] {
        BridgeSettingsTools.settingsGet(
            coordinator: BridgeCoordinator.shared
        )["weather"] as? [String: Any] ?? [:]
    }

    private static func setHash(
        _ set: [String: Any]) -> String {
        BridgeCanonical.sha256Hex(set) ?? ""
    }

    // ── drag_trace_review（read，无夹具）──
    // 引擎内直读 DRAG 行归组判链路完整性；收集
    // 与归组解析与 metrics_drag_trace 工具共用
    // BridgeDragTraceParser.collect/parse 单一
    // 来源（矩阵 §5 禁双轨，U3 出货时切换点已
    // 兑现——景与工具同入参同解析，见 §4.13）。

    private static func dragTraceReviewSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "measureInternal",
                label: "collect + group DRAG lines"
            ) { ctx, done in
                let entries = BridgeDragTraceParser
                    .collect(ctx.params)
                let limit = min(500, max(1,
                    (ctx.params["limit"] as? NSNumber)?
                        .intValue ?? 200))
                let parsed = BridgeDragTraceParser
                    .parse(entries)
                ctx.measurements["drag"] =
                    parsed.summary
                ctx.detail["attempts"] =
                    parsed.attempts
                ctx.detail["rawLines"] =
                    BridgeDragTraceParser
                        .guardedRawLines(
                            entries, limit: limit)
                ctx.conclusion = parsed.conclusion
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "drag_lines_present",
                        pass: !entries.isEmpty,
                        expected: ">0",
                        actual: "\(entries.count)"),
                ]
                if entries.isEmpty {
                    out.note = "窗口内无拖拽记录"
                        + "（空结论，不判失败）"
                }
                done(out)
            },
        ]
    }

    // ── weather_settings_flow（read，无夹具）──
    // 前读 key 状态 → 既有刷新路径触发一次 →
    // 后读对比。刷新成败受外部额度/网络支配，
    // 与状态回读链分开判（方案 §2.1）：provider
    // 失败如实回签名，不把整场判红。

    private static func weatherSettingsFlowSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "read weather key states "
                    + "(before)") { ctx, done in
                let w = weatherDict()
                ctx.scratch["weatherBefore"] = w
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "weather_keys_present",
                        pass: w["qweather"] != nil
                            && w["caiyun"] != nil,
                        expected: "qweather+caiyun",
                        actual: "\(w.keys.sorted())"),
                ]
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "trigger refresh + observe "
                    + "terminal WEATHER event"
            ) { ctx, done in
                ctx.stepStart = Date()
                // 缓存命中路在 refreshIfNeeded 内
                // 同步落 now；抓调用前后的 now 在
                // 位与否判路径（fetch 路有 1.5s
                // 延迟 + 网络往返，now 不会同步出）。
                let hadNow = WeatherService.shared
                    .now != nil
                WeatherService.shared
                    .refreshIfNeeded()
                let cachePath = !hadNow
                    && WeatherService.shared.now != nil
                if cachePath {
                    ctx.measurements["weather"] = [
                        "refreshPath": "cache",
                        "refreshOutcome": "cache_hit",
                    ]
                    done(BridgeScenarioStepOutcome())
                    return
                }
                var terminal: String?
                ctx.poll(timeoutMs: 30_000) {
                    for e in ctx.windowEntries()
                    where e.text.hasPrefix("WEATHER ")
                    {
                        if e.text.hasPrefix(
                            "WEATHER fetched") {
                            terminal = e.text.contains(
                                "provider=qweather")
                                ? "fetched_qweather"
                                : "fetched_caiyun"
                        } else if e.text.hasPrefix(
                            "WEATHER provider=fail") {
                            terminal = "provider_fail"
                        } else if e.text.hasPrefix(
                            "WEATHER no api key") {
                            terminal = "no_api_key"
                        } else if e.text.hasPrefix(
                            "WEATHER locate failed") {
                            terminal = "locate_failed"
                        }
                        if terminal != nil {
                            return true
                        }
                    }
                    return false
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    let lines = ctx.windowEntries()
                        .filter {
                            $0.text.hasPrefix(
                                "WEATHER ")
                        }
                        .map { $0.line }
                    ctx.measurements["weather"] = [
                        "refreshPath": "fetch",
                        "refreshOutcome":
                            terminal ?? "unobserved",
                        "weatherLines": lines,
                    ]
                    if !ok {
                        out.ok = false
                        out.note = "30s 内无终局 "
                            + "WEATHER 事件（刷新链"
                            + "未落定）"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "read weather key states "
                    + "(after) + assert unchanged"
            ) { ctx, done in
                let after = weatherDict()
                let before = ctx.scratch[
                    "weatherBefore"]
                    as? [String: Any] ?? [:]
                let same = setHash(before)
                    == setHash(after)
                ctx.detail["weatherBefore"] = before
                ctx.detail["weatherAfter"] = after
                let m = ctx.measurements["weather"]
                    as? [String: Any] ?? [:]
                ctx.conclusion = [
                    "stateChain": "proven",
                    "refreshOutcome":
                        m["refreshOutcome"]
                        as? String ?? "unobserved",
                    "keyStatesUnchanged": same,
                ]
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "key_states_unchanged",
                        pass: same,
                        expected: "before == after",
                        actual: same ? "equal"
                            : "diverged"),
                ]
                done(out)
            },
        ]
    }

    // ── weather_lang_roundtrip（read+write，
    // 无夹具）──
    // 位置名语言活验（fix_native_weather_lang_
    // coverage）：写前快照 → 内部同路切目标语
    // 言 → 触发天气刷新 → 以 WEATHER fetched
    // 记行的 lang= 字段断言本趟取数实际所用的
    // 提供方语言与映射表一致（和风成功时另读
    // WeatherService.now 城市名验脚本形态：
    // en 纯拉丁、ko 含谚文；ja 与 zh-TW 的脚
    // 本与中文不可逐名分，形态只记不判、证据
    // 落在 lang 映射本身）→ 切回原偏好 → 再触
    // 发一次刷新落定（首页不留目标语言的天气
    // 串）。provider 失败与状态回读分开判（与
    // weather_settings_flow 同口径）：终局失
    // 败单列 outcome、不把整场判红；切回失败
    // 红标 language_left_changed（与 language_
    // roundtrip 同口径）。

    /// 场景自持的提供方语言期望表（与
    /// WeatherService.qweatherLang 同值，独立
    /// 写在此处作活验判据；表值恒等另由
    /// verify [204] 静态锁对双端源码守恒）。
    private static func expectedQWeatherLang(
        _ appCode: String) -> String {
        switch appCode {
        case "zh-TW": return "zh-hant"
        case "en-US": return "en"
        case "ja-JP": return "ja"
        case "ko-KR": return "ko"
        default: return "zh"
        }
    }

    private static func cityScalars(
        _ s: String, in ranges: [ClosedRange<UInt32>]
    ) -> Bool {
        s.unicodeScalars.contains { sc in
            ranges.contains { $0.contains(sc.value) }
        }
    }

    /// CJK 表意（扩 A + 正字）/假名/谚文任一
    /// 在位（en 形态判据：全不在位 = 拉丁形）。
    private static func cityHasCjkKanaHangul(
        _ s: String) -> Bool {
        cityScalars(s, in: [0x3400...0x4DBF,
                            0x4E00...0x9FFF,
                            0x3040...0x30FF,
                            0xAC00...0xD7A3])
    }

    private static func cityHasHangul(
        _ s: String) -> Bool {
        cityScalars(s, in: [0xAC00...0xD7A3])
    }

    private static func cityHasKana(
        _ s: String) -> Bool {
        cityScalars(s, in: [0x3040...0x30FF])
    }

    /// 终局 WEATHER 事件全窗扫描（步窗口
    /// 内）：fetched 须带期望 lang 才算本腿证
    /// 据——语言世代守卫下跨界旧趟不打点，窗
    /// 口内 fetched 行应恒为本语言趟，按 lang
    /// 值复核仍设防御（不符只记 staleSeen、
    /// 不作终局）；fail 族终局取窗口内首个。
    /// fetched 与 fail 分开回，判终局的宽限
    /// 逻辑在步内（fail 可能是在飞旧趟的迟到
    /// 终局、本腿刷新经 refreshPending 续跑
    /// 尚未落定，fetched 证据到达即优先）。
    private static func weatherWindowScan(
        _ ctx: BridgeScenarioContext,
        expectedLang: String
    ) -> (fetched: (String, String)?,
          fail: (String, String)?,
          staleSeen: Bool) {
        var fetched: (String, String)?
        var fail: (String, String)?
        var stale = false
        for e in ctx.windowEntries()
        where e.text.hasPrefix("WEATHER ") {
            if e.text.hasPrefix("WEATHER fetched") {
                if e.text.contains(
                    " lang=\(expectedLang)") {
                    if fetched == nil {
                        fetched = (e.text.contains(
                            "provider=qweather")
                            ? "fetched_qweather"
                            : "fetched_caiyun",
                            e.text)
                    }
                } else {
                    stale = true
                }
            } else if fail == nil {
                if e.text.hasPrefix(
                    "WEATHER provider=fail") {
                    fail = ("provider_fail", e.text)
                } else if e.text.hasPrefix(
                    "WEATHER no api key") {
                    fail = ("no_api_key", e.text)
                } else if e.text.hasPrefix(
                    "WEATHER locate failed") {
                    fail = ("locate_failed", e.text)
                }
            }
        }
        return (fetched, fail, stale)
    }

    private static func weatherLangRoundtripSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "read current language + "
                    + "target") { ctx, done in
                let lang = BridgeSettingsTools
                    .settingsGet(
                        coordinator:
                            BridgeCoordinator.shared
                    )["language"]
                    as? [String: Any] ?? [:]
                let origResolved = lang["resolved"]
                    as? String
                    ?? LangStore.shared.code
                ctx.scratch["origPreference"] =
                    lang["preference"] as? String
                        ?? "system"
                ctx.scratch["origResolved"] =
                    origResolved
                let target = ctx.params["code"]
                    as? String
                    ?? (origResolved == "en-US"
                        ? "zh-CN" : "en-US")
                ctx.scratch["target"] = target
                ctx.scratch["expectedLang"] =
                    expectedQWeatherLang(target)
                done(BridgeScenarioStepOutcome())
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "snapshot before write"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteSupport.shared
                    .ensureSnapshot(
                        library: ctx.library,
                        args: ["idempotencyKey":
                            "scenario:\(ctx.runId)"],
                        reason:
                            "scenario:weather_lang_"
                            + "roundtrip",
                        force: false) {
                case .success(let snap):
                    ctx.snapshotId = snap
                case .failure(let e):
                    out.ok = false
                    out.note = "snapshot failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "set target language + verify"
            ) { ctx, done in
                let target = ctx.scratch["target"]
                    as? String ?? "en-US"
                var out = BridgeScenarioStepOutcome()
                switch BridgeSettingsTools.setLanguage(
                    ["code": target,
                     "idempotencyKey":
                        "scenario:\(ctx.runId):set"]) {
                case .success(let p):
                    let resolved = p["resolved"]
                        as? String ?? ""
                    let appLang = BridgeReadTools
                        .appState(
                            library: ctx.library
                        )["lang"] as? String ?? ""
                    out.assertions = [
                        UITestAssertion(
                            name: "resolved_is_target",
                            pass: resolved == target,
                            expected: target,
                            actual: resolved),
                        UITestAssertion(
                            name: "app_state_lang_is"
                                + "_target",
                            pass: appLang == target,
                            expected: target,
                            actual: appLang),
                    ]
                    out.ok = resolved == target
                        && appLang == target
                case .failure(let e):
                    out.ok = false
                    out.note = "setLanguage failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "refresh weather under target "
                    + "+ assert lang evidence"
            ) { ctx, done in
                ctx.stepStart = Date()
                let hopStart = Date()
                let target = ctx.scratch["target"]
                    as? String ?? ""
                let expected = ctx.scratch[
                    "expectedLang"] as? String ?? ""
                WeatherService.shared
                    .refreshIfNeeded()
                var fetched: (String, String)?
                var failTerm: (String, String)?
                var failSeenAt: Date?
                ctx.poll(timeoutMs: 60_000) {
                    let scan = weatherWindowScan(
                        ctx, expectedLang: expected)
                    if let f = scan.fetched {
                        fetched = f
                        if f.0 == "fetched_caiyun" {
                            return true
                        }
                        // fetched 记行与 now 置
                        // 值分属两个主线程块：等
                        // 本趟 now 落定再读城市
                        // 名（qweather 腿）。
                        let ts = WeatherService
                            .shared.nowTs ?? 0
                        return ts >= hopStart
                            .timeIntervalSince1970
                    }
                    if let fl = scan.fail {
                        // fail 终局宽限 20s 再
                        // 认：在飞旧趟的迟到终局
                        // 不冒充本腿结果——本腿
                        // 刷新经 refreshPending
                        // 续跑落定的 fetched 证
                        // 据在宽限内到达即优先。
                        if failTerm == nil {
                            failTerm = fl
                            failSeenAt = Date()
                        }
                        return Date()
                            .timeIntervalSince(
                                failSeenAt ?? Date())
                            >= 20
                    }
                    return false
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    let term = fetched ?? failTerm
                    let outcome = term?.0
                        ?? "unobserved"
                    ctx.scratch["wlOutcome"] = outcome
                    ctx.measurements["weatherLang"] = [
                        "target": target,
                        "expectedLang": expected,
                        "outcome": outcome,
                        "fetchedLine": term?.1 ?? "",
                    ]
                    if outcome == "unobserved" {
                        out.ok = false
                        out.note = "60s 内无终局 "
                            + "WEATHER 事件（刷新链"
                            + "未落定）"
                        done(out)
                        return
                    }
                    if outcome == "fetched_qweather" {
                        let line = term?.1 ?? ""
                        out.assertions.append(
                            UITestAssertion(
                                name: "fetched_lang_"
                                    + "matches",
                                pass: line.contains(
                                    " lang=\(expected)"),
                                expected: "lang="
                                    + expected,
                                actual: line))
                        let city = WeatherService
                            .shared.now?.city ?? ""
                        ctx.scratch["wlCity"] = city
                        switch target {
                        case "en-US":
                            out.assertions.append(
                                UITestAssertion(
                                    name: "city_form_"
                                        + "latin",
                                    pass: !city.isEmpty
                                        && !cityHasCjkKanaHangul(
                                            city),
                                    expected: "latin "
                                        + "script city",
                                    actual: city))
                            ctx.scratch["wlCityForm"]
                                = "latin"
                        case "ko-KR":
                            out.assertions.append(
                                UITestAssertion(
                                    name: "city_form_"
                                        + "hangul",
                                    pass: cityHasHangul(
                                        city),
                                    expected: "hangul "
                                        + "city",
                                    actual: city))
                            ctx.scratch["wlCityForm"]
                                = "hangul"
                        default:
                            // ja（汉字共用）与
                            // zh-TW（繁简逐名不
                            // 可分）：形态只记不
                            // 判，证据在 lang 映
                            // 射断言本身。
                            out.assertions.append(
                                UITestAssertion(
                                    name: "city_present",
                                    pass: !city.isEmpty,
                                    expected: "non-empty"
                                        + " city",
                                    actual: city))
                            ctx.scratch["wlCityForm"]
                                = cityHasKana(city)
                                    ? "kana_seen"
                                    : "mapping_only"
                        }
                    } else if outcome
                                == "fetched_caiyun" {
                        let line = term?.1 ?? ""
                        out.assertions.append(
                            UITestAssertion(
                                name: "fetched_lang_"
                                    + "matches",
                                pass: line.contains(
                                    " lang=\(expected)"),
                                expected: "lang="
                                    + expected,
                                actual: line))
                        // 彩云城市名 = IP 城市原
                        // 文（双端同口径），脚本
                        // 形态非提供方语言产物、
                        // 不判。
                        ctx.scratch["wlCityForm"]
                            = "n/a_caiyun"
                    }
                    // provider_fail / no_api_key /
                    // locate_failed：终局失败单列
                    // outcome（measurements 与结
                    // 论），不断言、不判红（与
                    // weather_settings_flow 同
                    // 口径）。
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore original language "
                    + "+ verify") { ctx, done in
                let pref = ctx.scratch["origPreference"]
                    as? String ?? "system"
                let origResolved = ctx.scratch[
                    "origResolved"] as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeSettingsTools.setLanguage(
                    ["code": pref,
                     "idempotencyKey":
                        "scenario:\(ctx.runId):restore"]
                ) {
                case .success(let p):
                    let resolved = p["resolved"]
                        as? String ?? ""
                    let restored =
                        resolved == origResolved
                    out.assertions = [
                        UITestAssertion(
                            name: "resolved_restored",
                            pass: restored,
                            expected: origResolved,
                            actual: resolved),
                    ]
                    if !restored {
                        ctx.forcedCode =
                            "language_left_changed"
                        ctx.conclusion = [
                            "languageLeftChanged": true,
                            "currentCode": resolved,
                            "note": "切回原码未生效；"
                                + "请在设置页手动切回",
                        ]
                        out.ok = false
                    }
                case .failure(let e):
                    ctx.forcedCode =
                        "language_left_changed"
                    ctx.conclusion = [
                        "languageLeftChanged": true,
                        "note": "切回原码失败："
                            + e.code,
                    ]
                    out.ok = false
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "refresh after restore + "
                    + "conclude") { ctx, done in
                ctx.stepStart = Date()
                let origResolved = ctx.scratch[
                    "origResolved"] as? String ?? ""
                let expectedBack =
                    expectedQWeatherLang(origResolved)
                WeatherService.shared
                    .refreshIfNeeded()
                var term: (String, String)?
                ctx.poll(timeoutMs: 30_000) {
                    let scan = weatherWindowScan(
                        ctx, expectedLang: expectedBack)
                    if let f = scan.fetched {
                        term = f
                        return true
                    }
                    if let fl = scan.fail {
                        term = fl
                        return true
                    }
                    return false
                } done: { ok in
                    // 卫生腿：刷新链在飞未落定只
                    // 记不判（语言偏好已于上步复
                    // 原、缓存语言守卫兜底，迟到
                    // 的本语言趟会自行落定）。
                    let restoreOutcome = ok
                        ? (term?.0 ?? "unobserved")
                        : "unobserved"
                    let hopOutcome = ctx.scratch[
                        "wlOutcome"] as? String
                        ?? "unobserved"
                    ctx.conclusion = [
                        "langChain":
                            hopOutcome
                                == "fetched_qweather"
                                ? "proven"
                                : "unavailable_"
                                    + hopOutcome,
                        "refreshOutcome": hopOutcome,
                        "targetCode": ctx.scratch[
                            "target"] as? String ?? "",
                        "targetLang": ctx.scratch[
                            "expectedLang"]
                            as? String ?? "",
                        "cityForm": ctx.scratch[
                            "wlCityForm"] as? String
                            ?? "n/a",
                        "restoreRefresh":
                            restoreOutcome,
                    ]
                    done(BridgeScenarioStepOutcome())
                }
            },
        ]
    }

    // ── ops_convergence（ops，跨重启）──
    // A 段：读三层 → 直拉双源（与 ops_refresh 同
    // 一条 fetchWithOutcome 链——fetchFrom 为
    // OpsDirectives 私有，场景不另写拉取实现，
    // sanitize/落缓存口径天然同源）→ 校验缓存已
    // 收敛到源头 → 挂起。B 段（重开后）：boot
    // Applied 与源头哈希比对关单。

    private static func opsConvergenceMainSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "read effective (before)"
            ) { ctx, done in
                let eff = BridgeOpsTools
                    .opsGetEffective(
                        library: ctx.library)
                let cache = eff["currentCache"]
                    as? [String: Any] ?? [:]
                ctx.scratch["cacheBefore"] = cache
                ctx.scratch["bootAppliedBefore"] =
                    eff["bootApplied"]
                done(BridgeScenarioStepOutcome())
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "fetch dual sources"
            ) { ctx, done in
                ctx.stepStart = Date()
                OpsDirectives.shared
                    .fetchWithOutcome { outcome in
                    DispatchQueue.main.async {
                        let fetched =
                            OpsDirectives.shared
                                .current
                        let sourceHash = setHash(
                            BridgeOpsFormat.setDict(
                                fetched))
                        let fetchedLine = DiagLog
                            .shared.today.last(
                                where: {
                                    $0.text.hasPrefix(
                                        "OPS directives fetched")
                                })?.text ?? ""
                        var phaseA: [String: Any] = [
                            "sourceHash": sourceHash,
                            "successSource":
                                outcome.successSource,
                            "failures":
                                outcome.failures,
                            "fetchedLine": fetchedLine,
                        ]
                        if let expected =
                            ctx.params["expectedHash"]
                                as? String {
                            phaseA["expectedHash"] =
                                expected
                        }
                        ctx.detail["phaseA"] = phaseA
                        var out =
                            BridgeScenarioStepOutcome()
                        out.assertions = [
                            UITestAssertion(
                                name: "fetch_succeeded",
                                pass: !outcome
                                    .successSource
                                    .isEmpty,
                                expected: "a source",
                                actual: outcome
                                    .successSource
                                    .isEmpty
                                    ? "all failed: "
                                        + outcome
                                            .failures
                                            .joined(
                                                separator: ",")
                                    : outcome
                                        .successSource),
                        ]
                        if let expected =
                            ctx.params["expectedHash"]
                                as? String {
                            out.assertions.append(
                                UITestAssertion(
                                    name: "expected_hash"
                                        + "_matches",
                                    pass: sourceHash
                                        == expected,
                                    expected: expected,
                                    actual: sourceHash))
                        }
                        if !outcome.successSource
                            .isEmpty,
                           let expected =
                            ctx.params["expectedHash"]
                                as? String,
                           sourceHash != expected {
                            out.ok = false
                            out.note = "源头哈希与 "
                                + "expectedHash 不符，"
                                + "前提已破，不挂起"
                        }
                        if outcome.successSource
                            .isEmpty {
                            out.ok = false
                            out.note = "双源拉取全失败"
                        }
                        done(out)
                    }
                }
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "cache converged to source"
            ) { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let sourceHash = phaseA["sourceHash"]
                    as? String ?? ""
                let cacheHash = setHash(
                    BridgeOpsFormat.setDict(
                        OpsDirectives.cached()))
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "cache_matches_source",
                        pass: cacheHash == sourceHash,
                        expected: sourceHash,
                        actual: cacheHash),
                ]
                out.ok = cacheHash == sourceHash
                done(out)
            },
            BridgeScenarioStep(
                kind: "suspend",
                label: "suspend awaiting manual "
                    + "reopen") { _, done in
                var out = BridgeScenarioStepOutcome()
                out.suspend = true
                done(out)
            },
        ]
    }

    private static func opsConvergenceResumeSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "verify bootApplied after "
                    + "reopen") { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let sourceHash = phaseA["sourceHash"]
                    as? String ?? ""
                let eff = BridgeOpsTools
                    .opsGetEffective(
                        library: ctx.library)
                let bootSet = eff["bootApplied"]
                    as? [String: Any] ?? [:]
                let cacheSet = (eff["currentCache"]
                    as? [String: Any])?["set"]
                    as? [String: Any] ?? [:]
                let bootHash = setHash(bootSet)
                let cacheHash = setHash(cacheSet)
                let converged = eff["converged"]
                    as? Bool ?? false
                ctx.measurements["ops"] = [
                    "sourceHash": sourceHash,
                    "cacheHash": cacheHash,
                    "bootAppliedHash": bootHash,
                    "converged": converged,
                ]
                ctx.detail["launchLines"] =
                    DiagLog.shared.today
                        .filter {
                            $0.text.hasPrefix(
                                "LAUNCH ")
                        }
                        .suffix(10).map { $0.line }
                let allMatch = bootHash == sourceHash
                    && cacheHash == sourceHash
                ctx.conclusion = [
                    "verdict": allMatch
                        ? "converged" : "diverged",
                    "threeLayerHashMatch": allMatch,
                ]
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "boot_applied_matches"
                            + "_source",
                        pass: bootHash == sourceHash,
                        expected: sourceHash,
                        actual: bootHash),
                    UITestAssertion(
                        name: "cache_matches_source",
                        pass: cacheHash == sourceHash,
                        expected: sourceHash,
                        actual: cacheHash),
                ]
                out.ok = allMatch
                if !allMatch {
                    out.note = "三层哈希未一致（见 "
                        + "measurements.ops 对照表）"
                }
                done(out)
            },
        ]
    }

    // ── language_roundtrip（write，无夹具）──
    // 前读 → 写前快照（数据写纪律，方案 §4.3）
    // → 内部同路切目标码 → 生效码双路验 → 切回
    // 原码 → 再验。切回失败红标 language_left_
    // changed（不静默留改动，方案 §2.1）。

    private static func languageRoundtripSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "read current language"
            ) { ctx, done in
                let lang = BridgeSettingsTools
                    .settingsGet(
                        coordinator:
                            BridgeCoordinator.shared
                    )["language"]
                    as? [String: Any] ?? [:]
                ctx.scratch["origPreference"] =
                    lang["preference"] as? String
                        ?? "system"
                ctx.scratch["origResolved"] =
                    lang["resolved"] as? String
                        ?? LangStore.shared.code
                ctx.scratch["target"] =
                    ctx.params["code"] as? String
                        ?? "zh-CN"
                done(BridgeScenarioStepOutcome())
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "snapshot before write"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteSupport.shared
                    .ensureSnapshot(
                        library: ctx.library,
                        args: ["idempotencyKey":
                            "scenario:\(ctx.runId)"],
                        reason:
                            "scenario:language_roundtrip",
                        force: false) {
                case .success(let snap):
                    ctx.snapshotId = snap
                case .failure(let e):
                    out.ok = false
                    out.note = "snapshot failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "set target language + verify"
            ) { ctx, done in
                let target = ctx.scratch["target"]
                    as? String ?? "zh-CN"
                var out = BridgeScenarioStepOutcome()
                switch BridgeSettingsTools.setLanguage(
                    ["code": target,
                     "idempotencyKey":
                        "scenario:\(ctx.runId):set"]) {
                case .success(let p):
                    let resolved = p["resolved"]
                        as? String ?? ""
                    let appLang = BridgeReadTools
                        .appState(
                            library: ctx.library
                        )["lang"] as? String ?? ""
                    out.assertions = [
                        UITestAssertion(
                            name: "resolved_is_target",
                            pass: resolved == target,
                            expected: target,
                            actual: resolved),
                        UITestAssertion(
                            name: "app_state_lang_is"
                                + "_target",
                            pass: appLang == target,
                            expected: target,
                            actual: appLang),
                    ]
                    out.ok = resolved == target
                        && appLang == target
                case .failure(let e):
                    out.ok = false
                    out.note = "setLanguage failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore original language "
                    + "+ verify") { ctx, done in
                let pref = ctx.scratch["origPreference"]
                    as? String ?? "system"
                let origResolved = ctx.scratch[
                    "origResolved"] as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeSettingsTools.setLanguage(
                    ["code": pref,
                     "idempotencyKey":
                        "scenario:\(ctx.runId):restore"]
                ) {
                case .success(let p):
                    let resolved = p["resolved"]
                        as? String ?? ""
                    let restored =
                        resolved == origResolved
                    out.assertions = [
                        UITestAssertion(
                            name: "resolved_restored",
                            pass: restored,
                            expected: origResolved,
                            actual: resolved),
                    ]
                    if !restored {
                        ctx.forcedCode =
                            "language_left_changed"
                        ctx.conclusion = [
                            "languageLeftChanged": true,
                            "currentCode": resolved,
                            "note": "切回原码未生效；"
                                + "请在设置页手动切回",
                        ]
                        out.ok = false
                    }
                case .failure(let e):
                    ctx.forcedCode =
                        "language_left_changed"
                    ctx.conclusion = [
                        "languageLeftChanged": true,
                        "currentCode":
                            LangStore.shared.code,
                        "note": "切回失败（\(e.code)）；"
                            + "请在设置页手动切回",
                    ]
                    out.ok = false
                }
                done(out)
            },
        ]
    }

    // ── M3b 写景共用件 ──

    /// 写前快照步（写景共用，方案 §4.3）：经写
    /// 底座会话级快照入口取一份，reason 记场景
    /// id；失败即停场。各写工具内部同路亦经同
    /// 一入口（同会话同前缀复用一份）。
    private static func snapshotStep(
        _ scenarioId: String) -> BridgeScenarioStep {
        BridgeScenarioStep(
            kind: "invokeService",
            label: "snapshot before write"
        ) { ctx, done in
            var out = BridgeScenarioStepOutcome()
            switch BridgeWriteSupport.shared
                .ensureSnapshot(
                    library: ctx.library,
                    args: ["idempotencyKey":
                        "scenario:\(ctx.runId)"],
                    reason: "scenario:\(scenarioId)",
                    force: false) {
            case .success(let snap):
                ctx.snapshotId = snap
            case .failure(let e):
                out.ok = false
                out.note = "snapshot failed: "
                    + e.code
            }
            done(out)
        }
    }

    /// 夹具建篇（与驱动 setup 同路，方案 §4.3
    /// 共用登记集）：create() 建篇（内置空模
    /// 板）→ 标题打自检标记 → 可选模板块集替
    /// 换 → persist → 登记集登记。模板正文为
    /// App 内置（UITestFixtureTemplate），永不
    /// 经中继（方案 §5.3）。
    @discardableResult
    private static func createFixture(
        _ ctx: BridgeScenarioContext,
        kind: UITestFixtureKind?,
        suffix: String) -> String? {
        let item = ctx.library.create()
        guard ctx.library.memos.contains(
            where: { $0.id == item.id }) else {
            return nil
        }
        var titled = item
        titled.title = UITestFixture.titleMark
            + String(ctx.runId.prefix(4)) + suffix
        if let kind,
           let built = UITestFixtureTemplate
            .build(kind) {
            titled.blocks = built.blocks
        }
        ctx.library.persist(titled)
        UITestFixture.register(item.id)
        ctx.fixtureIds.append(item.id)
        DiagLog.shared.log(.info,
            "SCENARIO fixture create id=\(item.id)")
        return item.id
    }

    /// 夹具当前条目（全集口径：列表 + 待删集，
    /// 与桥读面同一全集函数）。
    private static func fixtureItem(
        _ ctx: BridgeScenarioContext,
        _ memoId: String) -> MemoItem? {
        BridgeReadTools.allMemos(ctx.library)
            .first { $0.id == memoId }
    }

    private static func fixtureDocHash(
        _ ctx: BridgeScenarioContext,
        _ memoId: String) -> String {
        fixtureItem(ctx, memoId).flatMap {
            BridgeDocHash.of($0)
        } ?? ""
    }

    /// 块序证据（只 id/type 序列，方案 §5.3）：
    /// 经库镜像回读——与桥块序回读同一资料源。
    private static func fixtureBlockOrder(
        _ ctx: BridgeScenarioContext,
        _ memoId: String) -> [[String: Any]] {
        fixtureItem(ctx, memoId)?.blocks.map {
            ["id": $0.id, "type": $0.type]
                as [String: Any]
        } ?? []
    }

    private static func orderIds(
        _ order: [[String: Any]]) -> [String] {
        order.map { $0["id"] as? String ?? "" }
    }

    /// 软删步（删除恢复景主链共用）：expected
    /// DocHash 以调用前回读为准（docHash 守卫
    /// 同路），成功后断言待删登记 + 列表摘除。
    private static func softDeleteStep(
        label: String, keySuffix: String,
        detailKey: String) -> BridgeScenarioStep {
        BridgeScenarioStep(
            kind: "callInternal", label: label
        ) { ctx, done in
            let id = ctx.scratch["fixtureId"]
                as? String ?? ""
            var out = BridgeScenarioStepOutcome()
            switch BridgeWriteTools.softDelete(
                ["memoId": id,
                 "idempotencyKey":
                    "scenario:\(ctx.runId)"
                    + ":\(keySuffix)",
                 "expectedDocHash":
                    fixtureDocHash(ctx, id)],
                library: ctx.library) {
            case .success(let p):
                ctx.detail[detailKey] = [
                    "deletedAtMs":
                        p["deletedAtMs"] ?? NSNull(),
                    "postDocHash":
                        p["postDocHash"] ?? "",
                ]
                let pending = ctx.library
                    .pendingDeletions[id] != nil
                let absent = !ctx.library.memos
                    .contains { $0.id == id }
                out.assertions = [
                    UITestAssertion(
                        name: "pending_registered",
                        pass: pending,
                        expected: "in pending set",
                        actual: pending
                            ? "pending" : "missing"),
                    UITestAssertion(
                        name: "absent_from_list",
                        pass: absent,
                        expected: "not in memos",
                        actual: absent
                            ? "absent" : "present"),
                ]
                out.ok = pending && absent
            case .failure(let e):
                out.ok = false
                out.note = "softDelete failed: "
                    + e.code
            }
            done(out)
        }
    }

    /// 关编辑器步（导航通道同路）：无在席即现状
    /// 成功；通道失败如实回码，不假成功。
    private static func closeEditorStep(
        label: String) -> BridgeScenarioStep {
        BridgeScenarioStep(
            kind: "invokeService", label: label
        ) { ctx, done in
            BridgeNavigationChannel.shared
                .requestClose { result in
                var out = BridgeScenarioStepOutcome()
                switch result {
                case .success:
                    let seated = EditorSeatRegistry
                        .shared.currentMemoId
                    out.assertions = [
                        UITestAssertion(
                            name: "editor_unseated",
                            pass: seated == nil,
                            expected: "none",
                            actual: seated ?? "none"),
                    ]
                    out.ok = seated == nil
                case .failure(let e):
                    out.ok = false
                    out.note = "requestClose "
                        + "failed: \(e.code)"
                }
                done(out)
            }
        }
    }

    // ── attachment_gc_roundtrip（write；
    // fix_orphan_attachment_gc 孤儿附件定删
    // 回收）──
    // 三夹具三附件：oa 仅 A 引用（image 块）、
    // ob 为 A（gallery items）与 B（image
    // 块）共享、oc 仅 C 引用（attachment
    // 块）。步序：建具落附件并验在位 → 软删
    // A → 经回收漏斗显式定删（定删前先验负
    // 对照：仍在集内、附件未回收）→ oa 回
    // 收（字节 + 名册同消、Diag ATTACH
    // reclaim 行含 oa）、ob/oc 保留 → 软删
    // B → 定删 → ob 回收 → 软删 C → 集内
    // oc 保留（负对照）→ 恢复 C → oc 仍在。
    // 收尾 sweep 删 C 时 oc 经同漏斗回收
    // （run 内不断言）。旧步序的「窗口定删」
    // （等窗到期自动提交）随 0.9.81 两态模
    // 型退役，fix_gc_scene_step4 改判。
    // 卫生批（fix_scenario_fixture_hygiene）：
    // 三 fid 改本 run 新铸（步表构建时随机
    // 后缀，固定 fid 退役——跨 run 同 fid 会
    // 与历史 run 残留种子别名互串）；种子步
    // 自检夹具落盘引用集恒等于新铸集；每步
    // 定删的实回收集按种子前普查三分入账
    // （越界硬红、连带点名申报），末步全
    // run 对账收口。

    private static func gcNode(
        _ type: String, fid: String
    ) -> [String: Any] {
        [
            "id": "b-gc-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": type,
            "attrs": ["fileId": fid],
            "children": [[String: Any]](),
        ]
    }

    private static func gcGalleryNode(
        _ fids: [String]
    ) -> [String: Any] {
        [
            "id": "b-gc-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "gallery",
            "attrs": ["items": fids.map {
                ["fileId": $0] as [String: Any]
            }],
            "children": [[String: Any]](),
        ]
    }

    /// 本景夹具建篇（createFixture 同路、块
    /// 集自定）：create() → 标题标记 → 自定
    /// 块集 → persist → 登记集登记。
    private static func gcFixture(
        _ ctx: BridgeScenarioContext,
        nodes: [[String: Any]], suffix: String
    ) -> String? {
        let item = ctx.library.create()
        guard ctx.library.memos.contains(
            where: { $0.id == item.id }) else {
            return nil
        }
        var titled = item
        titled.title = UITestFixture.titleMark
            + String(ctx.runId.prefix(4)) + suffix
        titled.blocks = nodes.map {
            BlockState(node: $0)
        }
        ctx.library.persist(titled)
        UITestFixture.register(item.id)
        ctx.fixtureIds.append(item.id)
        DiagLog.shared.log(.info,
            "SCENARIO fixture create id=\(item.id)")
        return item.id
    }

    /// 本景软删步（softDeleteStep 同路、目标
    /// id 走指定 scratch 键，多夹具口径）。
    private static func gcSoftDeleteStep(
        key: String, detailKey: String
    ) -> BridgeScenarioStep {
        BridgeScenarioStep(
            kind: "callInternal",
            label: "soft delete fixture \(key)"
        ) { ctx, done in
            let id = ctx.scratch[key]
                as? String ?? ""
            var out = BridgeScenarioStepOutcome()
            switch BridgeWriteTools.softDelete(
                ["memoId": id,
                 "idempotencyKey":
                    "scenario:\(ctx.runId)"
                    + ":\(detailKey)",
                 "expectedDocHash":
                    fixtureDocHash(ctx, id)],
                library: ctx.library) {
            case .success:
                let pending = ctx.library
                    .pendingDeletions[id] != nil
                let absent = !ctx.library.memos
                    .contains { $0.id == id }
                out.assertions = [
                    UITestAssertion(
                        name: "pending_registered",
                        pass: pending,
                        expected: "in pending set",
                        actual: pending
                            ? "pending" : "missing"),
                    UITestAssertion(
                        name: "absent_from_list",
                        pass: absent,
                        expected: "not in memos",
                        actual: absent
                            ? "absent" : "present"),
                ]
                out.ok = pending && absent
            case .failure(let e):
                out.ok = false
                out.note = "softDelete failed: "
                    + e.code
            }
            done(out)
        }
    }

    /// 显式定删步（两态模型现行路径）：先验
    /// 负对照——目标仍在待删集内、其附件尚未
    /// 回收（软删不自动提交、集内引用保留，
    /// 防自动提交回潮）；再经回收漏斗
    /// commitPendingDeletion 显式定删（与
    /// recycle_bin_roundtrip 定删步同一漏
    /// 斗、同步落定）；其后验原两断言——全
    /// 集无此篇 + 本步窗口内 ATTACH reclaim
    /// Diag 行含指定 fid（回收行在 commit 内
    /// 先于摘登记落行、本步窗口必含）。旧形
    /// 态为轮询等窗到期自动提交，窗模型随
    /// 0.9.81 两态模型退役，fix_gc_scene_
    /// step4 改判驱动、两断言逐字保留（断言
    /// 名 after_window 为沿革遗留词）。
    private static func gcExplicitCommitStep(
        key: String, expectReclaimedFid: String
    ) -> BridgeScenarioStep {
        BridgeScenarioStep(
            kind: "callInternal",
            label: "explicit commit via "
                + "recycle funnel \(key)"
        ) { ctx, done in
            let id = ctx.scratch[key]
                as? String ?? ""
            var out =
                BridgeScenarioStepOutcome()
            let stillPending = ctx.library
                .pendingDeletions[id] != nil
            let notReclaimed = !ctx.library
                .attachmentData(
                    expectReclaimedFid).isEmpty
                && ctx.library
                    .attachmentNames[
                        expectReclaimedFid]
                    != nil
            ctx.library.commitPendingDeletion(
                id: id)
            let gone = ctx.library
                .pendingDeletions[id] == nil
                && fixtureItem(ctx, id) == nil
            let reclaimLine = ctx
                .windowEntries()
                .first {
                    $0.text.hasPrefix(
                        "ATTACH reclaim")
                }?.text ?? ""
            out.assertions = [
                UITestAssertion(
                    name: "still_pending_before_commit",
                    pass: stillPending,
                    expected: "in pending set "
                        + "(no auto commit)",
                    actual: stillPending
                        ? "pending" : "missing"),
                UITestAssertion(
                    name: "attachment_not_yet_reclaimed",
                    pass: notReclaimed,
                    expected: "bytes + name "
                        + "present before "
                        + "commit",
                    actual: notReclaimed
                        ? "present" : "gone"),
                UITestAssertion(
                    name: "truly_deleted"
                        + "_after_window",
                    pass: gone,
                    expected: "absent "
                        + "everywhere",
                    actual: gone
                        ? "absent" : "present"),
                UITestAssertion(
                    name: "reclaim_diag_line",
                    pass: reclaimLine.contains(
                        expectReclaimedFid),
                    expected: "ATTACH reclaim "
                        + "line with "
                        + expectReclaimedFid,
                    actual: reclaimLine.isEmpty
                        ? "no reclaim line"
                        : reclaimLine),
            ]
            // 卫生边界（fix_scenario_fixture_
            // hygiene）：本步实回收集（窗口
            // 内全部回收行解析）只许 ⊆ 新铸
            // 集 ∪ 种子前存量孤儿集——命中
            // 种子前已被引用的附件、或来历
            // 不明（普查域外）即越界硬红；
            // 连带（存量孤儿）点名记行并累
            // 计入账，不许静默。
            let reclaimed =
                ScenarioAttachmentHygiene
                    .reclaimedIds(
                        in: ctx.windowEntries())
            let mintedSet = Set(
                ctx.scratch["gcMinted"]
                    as? [String] ?? [])
            let preOrphans = Set(
                ctx.scratch["gcPreOrphans"]
                    as? [String] ?? [])
            let outOfBound = reclaimed
                .subtracting(mintedSet)
                .subtracting(preOrphans)
            let collateral = reclaimed
                .intersection(preOrphans)
            if !collateral.isEmpty {
                DiagLog.shared.log(.info,
                    "SCENARIO gc collateral "
                    + "reclaim ids=" + collateral
                        .sorted()
                        .joined(separator: ","))
                var acc = ctx
                    .scratch["gcCollateral"]
                    as? [String] ?? []
                acc.append(
                    contentsOf: collateral)
                ctx.scratch["gcCollateral"] = acc
            }
            out.assertions.append(
                UITestAssertion(
                    name: "reclaim_within_hygiene_bounds",
                    pass: outOfBound.isEmpty,
                    expected: "reclaimed ⊆ "
                        + "run-minted ∪ "
                        + "pre-existing orphans",
                    actual: outOfBound.isEmpty
                        ? "in bounds (collateral "
                            + "\(collateral.count))"
                        : "OUT-OF-BOUND: "
                            + outOfBound.sorted()
                                .joined(
                                    separator: ",")))
            out.ok = stillPending && notReclaimed
                && gone && reclaimLine
                .contains(expectReclaimedFid)
                && outOfBound.isEmpty
            done(out)
        }
    }

    /// 场景附件 fid 新铸单点（fix_scenario_
    /// fixture_hygiene 口径、SH172-1 锁）：每
    /// run 随机后缀、新铸 fid 只属于本 run——
    /// 需新铸 fid 的场景（GC/背景即时/性能
    /// 量测）共用此点，字面全文件恰一
    /// （fix_bg_apply_instant 增景时抽取，
    /// 防第二铸造点漂移）。
    private static func scenarioFidMint()
        -> String {
        "att-uitest-"
            + UUID().uuidString
                .prefix(8).lowercased()
    }

    private static func attachmentGcSteps()
        -> [BridgeScenarioStep] {
        // 本 run 新铸 fid（fix_scenario_
        // fixture_hygiene）：步表每 run 构
        // 建一次，随机后缀令三 fid 只属于
        // 本 run——夹具引用面只许出自此集
        // （种子步 fixture_refs_run_minted
        // 自检锁），固定 fid 跨 run 复用退役。
        let mint = scenarioFidMint()
        let fidA = mint + "-oa"
        let fidShared = mint + "-ob"
        let fidC = mint + "-oc"
        return [
            snapshotStep(
                "attachment_gc_roundtrip"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create fixtures + seed "
                    + "attachments") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                // 卫生基线（fix_scenario_
                // fixture_hygiene）：夹具创建
                // 前普查——本景定删步的三分对
                // 账（引用集/存量孤儿集）以此
                // 为据，新铸集同时落账。
                let census =
                    ScenarioAttachmentHygiene
                        .census(library: ctx.library)
                ctx.scratch["gcReferenced0"] =
                    Array(census.referenced)
                ctx.scratch["gcPreOrphans"] =
                    Array(census.all.subtracting(
                        census.referenced))
                ctx.scratch["gcMinted"] =
                    [fidA, fidShared, fidC]
                ctx.scratch["gcCollateral"] =
                    [String]()
                let fa = gcFixture(
                    ctx,
                    nodes: [
                        gcNode("image", fid: fidA),
                        gcGalleryNode([fidShared]),
                    ],
                    suffix: "回收甲")
                let fb = gcFixture(
                    ctx,
                    nodes: [
                        gcNode("image",
                               fid: fidShared),
                    ],
                    suffix: "回收乙")
                let fc = gcFixture(
                    ctx,
                    nodes: [
                        gcNode("attachment",
                               fid: fidC),
                    ],
                    suffix: "回收丙")
                guard let a = fa, let b = fb,
                      let c = fc else {
                    out.ok = false
                    out.note = "fixture create "
                        + "did not land"
                    done(out)
                    return
                }
                ctx.scratch["gcA"] = a
                ctx.scratch["gcB"] = b
                ctx.scratch["gcC"] = c
                let putA = ctx.library.putAttachment(
                    fidA, Data("gc-a".utf8),
                    name: "gc-a.png")
                let putB = ctx.library.putAttachment(
                    fidShared, Data("gc-b".utf8),
                    name: "gc-b.png")
                let putC = ctx.library.putAttachment(
                    fidC, Data("gc-c".utf8),
                    name: "gc-c.png")
                let dataOk = [fidA, fidShared, fidC]
                    .allSatisfy {
                        !ctx.library
                            .attachmentData($0)
                            .isEmpty
                    }
                let namesOk = [fidA, fidShared, fidC]
                    .allSatisfy {
                        ctx.library
                            .attachmentNames[$0]
                            != nil
                    }
                out.assertions = [
                    UITestAssertion(
                        name: "fixtures_registered",
                        pass: ctx.fixtureGuard(a)
                            && ctx.fixtureGuard(b)
                            && ctx.fixtureGuard(c),
                        expected: "in fixture "
                            + "registry",
                        actual: "\(a)/\(b)/\(c)"),
                    UITestAssertion(
                        name: "attachments_seeded",
                        pass: putA && putB && putC
                            && dataOk && namesOk,
                        expected: "bytes + names "
                            + "present",
                        actual: "put=\(putA)/"
                            + "\(putB)/\(putC) "
                            + "data=\(dataOk) "
                            + "names=\(namesOk)"),
                ]
                // 卫生自检：三夹具落盘回读的
                // 引用集恒等于本 run 新铸集
                // ——混入既有 fid（引用面消费
                // 库内既有附件）即红。
                var fixtureRefs = Set<String>()
                for fid0 in [a, b, c] {
                    if let item = fixtureItem(
                        ctx, fid0) {
                        fixtureRefs.formUnion(
                            ScenarioAttachmentHygiene
                                .refs(of: item))
                    }
                }
                let mintedSet = Set(
                    [fidA, fidShared, fidC])
                let refsOk = fixtureRefs
                    == mintedSet
                out.assertions.append(
                    UITestAssertion(
                        name: "fixture_refs_run_minted",
                        pass: refsOk,
                        expected: "fixture refs "
                            + "== run-minted set",
                        actual: fixtureRefs
                            .sorted()
                            .joined(
                                separator: ",")))
                ctx.detail["gcHygiene"] = [
                    "minted": [fidA, fidShared,
                               fidC],
                    "preExistingOrphans":
                        census.all.subtracting(
                            census.referenced)
                            .sorted(),
                ]
                out.ok = ctx.fixtureGuard(a)
                    && ctx.fixtureGuard(b)
                    && ctx.fixtureGuard(c)
                    && putA && putB && putC
                    && dataOk && namesOk
                    && refsOk
                done(out)
            },
            gcSoftDeleteStep(
                key: "gcA", detailKey: "gcSoftA"),
            gcExplicitCommitStep(
                key: "gcA",
                expectReclaimedFid: fidA),
            BridgeScenarioStep(
                kind: "assert",
                label: "after A commit: own "
                    + "reclaimed, shared + C kept"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let aGone = ctx.library
                    .attachmentData(fidA).isEmpty
                    && ctx.library
                        .attachmentNames[fidA]
                        == nil
                let sharedKept = !ctx.library
                    .attachmentData(fidShared)
                    .isEmpty
                let cKept = !ctx.library
                    .attachmentData(fidC).isEmpty
                out.assertions = [
                    UITestAssertion(
                        name: "own_attachment"
                            + "_reclaimed",
                        pass: aGone,
                        expected: "bytes + name "
                            + "gone",
                        actual: aGone
                            ? "gone" : "present"),
                    UITestAssertion(
                        name: "shared_attachment"
                            + "_kept",
                        pass: sharedKept,
                        expected: "bytes present "
                            + "(B still cites)",
                        actual: sharedKept
                            ? "present" : "gone"),
                    UITestAssertion(
                        name: "c_attachment_kept",
                        pass: cKept,
                        expected: "bytes present",
                        actual: cKept
                            ? "present" : "gone"),
                ]
                out.ok = aGone && sharedKept
                    && cKept
                done(out)
            },
            gcSoftDeleteStep(
                key: "gcB", detailKey: "gcSoftB"),
            gcExplicitCommitStep(
                key: "gcB",
                expectReclaimedFid: fidShared),
            BridgeScenarioStep(
                kind: "assert",
                label: "after B commit: shared "
                    + "reclaimed, C kept"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let sharedGone = ctx.library
                    .attachmentData(fidShared)
                    .isEmpty
                    && ctx.library
                        .attachmentNames[fidShared]
                        == nil
                let cKept = !ctx.library
                    .attachmentData(fidC).isEmpty
                out.assertions = [
                    UITestAssertion(
                        name: "shared_attachment_reclaimed",
                        pass: sharedGone,
                        expected: "bytes + name "
                            + "gone",
                        actual: sharedGone
                            ? "gone" : "present"),
                    UITestAssertion(
                        name: "c_attachment_kept",
                        pass: cKept,
                        expected: "bytes present",
                        actual: cKept
                            ? "present" : "gone"),
                ]
                out.ok = sharedGone && cKept
                done(out)
            },
            gcSoftDeleteStep(
                key: "gcC", detailKey: "gcSoftC"),
            BridgeScenarioStep(
                kind: "assert",
                label: "in recycle bin: C "
                    + "attachment retained"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let id = ctx.scratch["gcC"]
                    as? String ?? ""
                let pending = ctx.library
                    .pendingDeletions[id] != nil
                let cKept = !ctx.library
                    .attachmentData(fidC).isEmpty
                    && ctx.library
                        .attachmentNames[fidC]
                        != nil
                out.assertions = [
                    UITestAssertion(
                        name: "c_in_pending_set",
                        pass: pending,
                        expected: "in pending set",
                        actual: pending
                            ? "pending" : "missing"),
                    UITestAssertion(
                        name: "pending_reference_retained",
                        pass: cKept,
                        expected: "bytes + name "
                            + "present in bin",
                        actual: cKept
                            ? "present" : "gone"),
                ]
                out.ok = pending && cKept
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore C + attachment "
                    + "intact") { ctx, done in
                let id = ctx.scratch["gcC"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                let latest = ctx.library
                    .pendingDeletion?.id ?? ""
                guard latest == id else {
                    out.ok = false
                    out.note = "最近待删非夹具 C，"
                        + "中止恢复段；夹具由收"
                        + "尾链清理"
                    done(out)
                    return
                }
                switch BridgeWriteTools
                    .restoreDeleted(
                        ["memoId": id,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":gcRestore"],
                        library: ctx.library) {
                case .success:
                    let back = ctx.library.memos
                        .contains { $0.id == id }
                    let cKept = !ctx.library
                        .attachmentData(fidC)
                        .isEmpty
                    out.assertions = [
                        UITestAssertion(
                            name: "c_back_in_list",
                            pass: back,
                            expected: "in memos",
                            actual: back
                                ? "present"
                                : "missing"),
                        UITestAssertion(
                            name: "c_attachment"
                                + "_intact",
                            pass: cKept,
                            expected: "bytes "
                                + "present",
                            actual: cKept
                                ? "present"
                                : "gone"),
                    ]
                    out.ok = back && cKept
                case .failure(let e):
                    out.ok = false
                    out.note = "restore failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "run hygiene accounting "
                    + "(minted / collateral / "
                    + "out-of-bound)"
            ) { ctx, done in
                // 全 run 对账收口（fix_
                // scenario_fixture_hygiene）：
                // 自 run 起全部回收行按种子
                // 前普查三分——越界（命中已
                // 引用/来历不明）在此终判硬
                // 红（步内边界锁的 run 级复
                // 核，覆盖步窗口外的回收行，
                // 如恢复步同回合的连带）；连
                // 带（存量孤儿）汇总入
                // detail 申报。
                var out =
                    BridgeScenarioStepOutcome()
                let entries = DiagLog.shared
                    .today.filter {
                        $0.ts >= ctx.startedAt
                            .timeIntervalSince1970
                    }
                let reclaimedAll =
                    ScenarioAttachmentHygiene
                        .reclaimedIds(in: entries)
                let mintedSet = Set(
                    ctx.scratch["gcMinted"]
                        as? [String] ?? [])
                let preOrphans = Set(
                    ctx.scratch["gcPreOrphans"]
                        as? [String] ?? [])
                let outOfBound = reclaimedAll
                    .subtracting(mintedSet)
                    .subtracting(preOrphans)
                let collateralAll = reclaimedAll
                    .intersection(preOrphans)
                ctx.detail[
                    "gcHygieneAccounting"] = [
                    "mintedReclaimed":
                        reclaimedAll
                            .intersection(mintedSet)
                            .sorted(),
                    "collateralReclaimed":
                        collateralAll.sorted(),
                    "outOfBound":
                        outOfBound.sorted(),
                ]
                DiagLog.shared.log(.info,
                    "SCENARIO gc hygiene "
                    + "accounting minted="
                    + "\(reclaimedAll.intersection(mintedSet).count) "
                    + "collateral="
                    + "\(collateralAll.count) "
                    + "outOfBound="
                    + "\(outOfBound.count)")
                out.assertions = [
                    UITestAssertion(
                        name: "run_reclaim_accounting",
                        pass: outOfBound.isEmpty,
                        expected: "whole-run "
                            + "reclaimed ⊆ minted "
                            + "∪ pre-orphans; "
                            + "collateral declared",
                        actual: "minted="
                            + "\(reclaimedAll.intersection(mintedSet).count) "
                            + "collateral="
                            + (collateralAll.isEmpty
                                ? "none"
                                : collateralAll
                                    .sorted()
                                    .joined(
                                        separator: ","))
                            + " outOfBound="
                            + (outOfBound.isEmpty
                                ? "none"
                                : outOfBound.sorted()
                                    .joined(
                                        separator: ","))),
                ]
                out.ok = outOfBound.isEmpty
                done(out)
            },
        ]
    }

    // ── delete_burst_roundtrip（write；fix_
    // consecutive_delete_crash 连删压测）──
    // 4 夹具同回合经 Library.softRemove 连删
    // （多待删并存——2026-11-29 真机连删事故的
    // 机制面复刻）→ 撤销最近一篇（守卫同删除
    // 恢复景：最近待删须为夹具之一，非夹具即
    // 跳过撤销/再删两腿、绝不替用户恢复错篇）
    // → 同篇再删（轮次更替：新登记时刻须推进，
    // 且以旧轮时刻直提须被值键控拒——本景的核
    // 心断言）→ 直提一篇 → 余篇跨过旧窗时长仍
    // 全在回收集（feat_recycle_bin 改判：到期
    // 自动真删退役，本腿由「等到期真删」改判
    // 为负对照——跨窗不删）→ 逐篇直提定删 →
    // 待删集与库计数（列表 + 全集）对账回基
    // 线。夹具收尾走引擎 sweep 兜底。

    private static func burstIds(_ ctx: BridgeScenarioContext)
        -> [String] {
        ctx.scratch["burstIds"] as? [String] ?? []
    }

    private static func burstPendingCount(
        _ ctx: BridgeScenarioContext) -> Int {
        burstIds(ctx).filter {
            ctx.library.pendingDeletions[$0] != nil
        }.count
    }

    private static func deleteBurstSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep("delete_burst_roundtrip"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create 4 fixtures + record "
                    + "baseline counts") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                ctx.scratch["burstMemos0"] =
                    ctx.library.memos.count
                ctx.scratch["burstAll0"] =
                    BridgeReadTools
                    .allMemos(ctx.library).count
                var ids: [String] = []
                for i in 0 ..< 4 {
                    guard let id = createFixture(
                        ctx, kind: nil,
                        suffix: "连删\(i + 1)")
                    else { break }
                    ids.append(id)
                }
                ctx.scratch["burstIds"] = ids
                let landed = ids.allSatisfy {
                    ctx.fixtureGuard($0)
                }
                out.assertions = [
                    UITestAssertion(
                        name: "fixtures_created",
                        pass: ids.count == 4 && landed,
                        expected: "4 registered",
                        actual: "\(ids.count)"),
                ]
                out.ok = ids.count == 4 && landed
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "burst soft delete x4 "
                    + "(same turn)") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = burstIds(ctx)
                var atMap: [String: Int64] = [:]
                for id in ids {
                    if let item = ctx.library.memos
                        .first(where: { $0.id == id }) {
                        ctx.library.softRemove(item)
                    }
                    if let p = ctx.library
                        .pendingDeletions[id] {
                        atMap[id] = p.atMs
                    }
                }
                ctx.scratch["burstAt1"] = atMap
                let memos0 = ctx.scratch["burstMemos0"]
                    as? Int ?? -1
                let pend = burstPendingCount(ctx)
                let stillInAll = ids.allSatisfy {
                    fixtureItem(ctx, $0) != nil
                }
                out.assertions = [
                    UITestAssertion(
                        name: "all_pending",
                        pass: pend == 4,
                        expected: "4 pending",
                        actual: "\(pend)"),
                    UITestAssertion(
                        name: "list_back_to_baseline",
                        pass: ctx.library.memos.count
                            == memos0,
                        expected: "\(memos0)",
                        actual: "\(ctx.library.memos.count)"),
                    UITestAssertion(
                        name: "marked_not_deleted",
                        pass: stillInAll,
                        expected: "all in full set",
                        actual: stillInAll
                            ? "present" : "missing"),
                ]
                out.ok = pend == 4
                    && ctx.library.memos.count == memos0
                    && stillInAll
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "undo latest (guarded) + "
                    + "re-delete (round 2) + stale "
                    + "commit must be refused"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = burstIds(ctx)
                let latest = ctx.library
                    .pendingDeletion?.id ?? ""
                guard ids.contains(latest) else {
                    ctx.scratch["burstUndone"] = ""
                    out.note = "最近待删非夹具（疑用户"
                        + "间隙软删了自己的笔记），跳"
                        + "过撤销/再删两腿；余腿按 4 篇"
                        + "待删继续"
                    done(out)
                    return
                }
                let at1 = (ctx.scratch["burstAt1"]
                    as? [String: Int64])?[latest] ?? -1
                ctx.library.undoDeletion()
                let backInList = ctx.library.memos
                    .contains { $0.id == latest }
                let pendAfterUndo =
                    burstPendingCount(ctx)
                var at2: Int64 = -1
                if let item = ctx.library.memos
                    .first(where: { $0.id == latest }) {
                    ctx.library.softRemove(item)
                    at2 = ctx.library
                        .pendingDeletions[latest]?.atMs
                        ?? -1
                }
                ctx.scratch["burstUndone"] = latest
                // 值键控核心断言：以旧轮时刻直提，
                // 新轮登记必须毫发无损（旧形态在位
                // 键控下此提即真删新轮——负面对照
                // 的真机形态）。
                var staleRefused: Bool? = nil
                if at2 > at1 {
                    ctx.library.commitPendingDeletion(
                        id: latest, armedAtMs: at1)
                    staleRefused =
                        ctx.library
                        .pendingDeletions[latest]
                        != nil
                        && fixtureItem(ctx, latest)
                        != nil
                }
                let pendFinal = burstPendingCount(ctx)
                out.assertions = [
                    UITestAssertion(
                        name: "undo_restored_latest",
                        pass: backInList
                            && pendAfterUndo == 3,
                        expected: "back + 3 pending",
                        actual: "back=\(backInList) "
                            + "pend=\(pendAfterUndo)"),
                    UITestAssertion(
                        name: "round2_registered",
                        pass: at2 >= at1 && at2 > 0
                            && pendFinal == 4,
                        expected: "round2 + 4 pending",
                        actual: "at1=\(at1) at2=\(at2) "
                            + "pend=\(pendFinal)"),
                    UITestAssertion(
                        name: "stale_commit_refused",
                        pass: staleRefused ?? true,
                        expected: "refused (or same-ms "
                            + "skip)",
                        actual: staleRefused.map {
                            $0 ? "refused" : "COMMITTED"
                        } ?? "skipped same-ms"),
                ]
                out.ok = backInList
                    && pendAfterUndo == 3
                    && at2 >= at1 && at2 > 0
                    && pendFinal == 4
                    && (staleRefused ?? true)
                if staleRefused == nil {
                    out.note = "再删与首删同毫秒，值键"
                        + "控探针跳过（轮次时刻未推进）"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "direct commit one fixture"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = burstIds(ctx)
                let undone = ctx.scratch["burstUndone"]
                    as? String ?? ""
                guard let target = ids.first(
                    where: { $0 != undone })
                else {
                    out.ok = false
                    out.note = "no commit target"
                    done(out)
                    return
                }
                ctx.scratch["burstCommitted"] = target
                ctx.library.commitPendingDeletion(
                    id: target)
                let gone = fixtureItem(ctx, target)
                    == nil
                let pend = burstPendingCount(ctx)
                out.assertions = [
                    UITestAssertion(
                        name: "committed_gone",
                        pass: gone,
                        expected: "absent everywhere",
                        actual: gone
                            ? "absent" : "present"),
                    UITestAssertion(
                        name: "pending_after_commit",
                        pass: pend == 3,
                        expected: "3 pending",
                        actual: "\(pend)"),
                ]
                out.ok = gone && pend == 3
                done(out)
            },
            BridgeScenarioStep(
                kind: "waitDiag",
                label: "no auto-delete past the "
                    + "old window span (negative "
                    + "control)") { ctx, done in
                // 改判（feat_recycle_bin）：旧腿等
                // 「窗口到期真删」；两态模型下到期
                // 不存在——跨过旧窗时长（8 秒）后
                // 余篇必须仍全在回收集。本腿即新
                // 模型的核心负对照：若任何自动真
                // 删回潮，条件永不成立、超时判红。
                let ids = burstIds(ctx)
                let start = Date()
                ctx.poll(timeoutMs: 20_000) {
                    Date().timeIntervalSince(start)
                        >= 9
                        && ids.allSatisfy {
                            ctx.library
                                .pendingDeletions[$0]
                                != nil
                            && fixtureItem(ctx, $0)
                                != nil
                        }
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    out.assertions = [
                        UITestAssertion(
                            name: "no_expiry_delete",
                            pass: ok,
                            expected: "all still in "
                                + "recycle bin",
                            actual: ok
                                ? "all pending"
                                : "something vanished"),
                    ]
                    out.ok = ok
                    if !ok {
                        out.note = "跨窗后仍有夹具"
                            + "消失（自动真删回潮）"
                            + "或登记丢失"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "direct commit the rest + "
                    + "counts reconcile"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = burstIds(ctx)
                for id in ids {
                    ctx.library.commitPendingDeletion(
                        id: id)
                }
                let allGone = ids.allSatisfy {
                    ctx.library
                        .pendingDeletions[$0] == nil
                    && fixtureItem(ctx, $0) == nil
                }
                let memos0 = ctx.scratch["burstMemos0"]
                    as? Int ?? -2
                let all0 = ctx.scratch["burstAll0"]
                    as? Int ?? -2
                let memosNow = ctx.library.memos.count
                let allNow = BridgeReadTools
                    .allMemos(ctx.library).count
                out.assertions = [
                    UITestAssertion(
                        name: "all_truly_deleted",
                        pass: allGone,
                        expected: "absent "
                            + "everywhere",
                        actual: allGone
                            ? "absent"
                            : "still present"),
                    UITestAssertion(
                        name: "counts_reconciled",
                        pass: memosNow == memos0
                            && allNow == all0,
                        expected: "memos=\(memos0) "
                            + "all=\(all0)",
                        actual: "memos=\(memosNow) "
                            + "all=\(allNow)"),
                ]
                out.ok = allGone
                    && memosNow == memos0
                    && allNow == all0
                done(out)
            },
        ]
    }

    // ── delete_restore_roundtrip（write，整场
    // 两段；夹具，方案 §2.2）──
    // 软删 → 恢复前置断言（夹具须在回收集登
    // 记在册；feat_recycle_bin 改判：恢复经桥
    // restoreDeleted 按 id 任意一篇直达，不再
    // 以「最近一篇」为能力前提——旧守卫步的
    // 意图是绝不替用户恢复错篇，现由显式 id
    // 定向恢复结构性保证，守卫步改判为登记在
    // 册断言）→ 恢复后 docHash 回读 → 再软删
    // → 跨过旧窗时长仍在回收集（负对照：到期
    // 自动真删已退役）→ 经回收漏斗直提定删 →
    // 回读全集确认。可选永删段：另一夹具软删
    // 后经永删内部同路真删，段内另验 ops
    // scope（描述符 scopes 只声明 write，ops
    // 为段级门，方案 §2.2 表注记）。

    private static func deleteRestoreSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep(
                "delete_restore_roundtrip"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create fixture (empty "
                    + "template)") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: nil, suffix: "删恢")
                else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId"] = id
                let hash = fixtureDocHash(ctx, id)
                ctx.scratch["docHash0"] = hash
                out.assertions = [
                    UITestAssertion(
                        name: "fixture_registered",
                        pass: ctx.fixtureGuard(id),
                        expected: "in fixture "
                            + "registry",
                        actual: id),
                    UITestAssertion(
                        name: "doc_hash_present",
                        pass: !hash.isEmpty,
                        expected: "non-empty",
                        actual: hash),
                ]
                out.ok = ctx.fixtureGuard(id)
                    && !hash.isEmpty
                done(out)
            },
            softDeleteStep(
                label: "soft delete fixture",
                keySuffix: "soft1",
                detailKey: "softDelete1"),
            BridgeScenarioStep(
                kind: "assert",
                label: "restore precheck: fixture "
                    + "registered in recycle bin"
            ) { ctx, done in
                // 改判（feat_recycle_bin）：旧守卫
                // 要求夹具为最近一篇（旧恢复只认
                // 最近一篇，守卫防误恢复用户篇）；
                // 现恢复按显式 id 定向任意一篇，
                // 误恢复由结构排除，前置断言只需
                // 登记在册。conclusion 的
                // restoreGuard 键保留（关单面不
                // 变），语义随此改判。
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let registered = ctx.library
                    .pendingDeletions[id] != nil
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "fixture_pending"
                            + "_registered",
                        pass: registered,
                        expected: "in pending set",
                        actual: registered
                            ? "pending" : "missing"),
                ]
                out.ok = registered
                if !registered {
                    ctx.conclusion["restoreGuard"] =
                        "blocked"
                    out.note = "夹具不在回收集（软"
                        + "删未登记），中止恢复段；"
                        + "夹具由收尾链清理"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore fixture + verify "
                    + "docHash") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let hash0 = ctx.scratch["docHash0"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteTools.restoreDeleted(
                        ["memoId": id,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":restore"],
                        library: ctx.library) {
                case .success(let p):
                    let post = p["postDocHash"]
                        as? String ?? ""
                    let back = ctx.library.memos
                        .contains { $0.id == id }
                    let hashBack = fixtureDocHash(
                        ctx, id)
                    ctx.detail["restore"] = [
                        "postDocHash": post,
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "back_in_list",
                            pass: back,
                            expected: "in memos",
                            actual: back
                                ? "present" : "missing"),
                        UITestAssertion(
                            name: "doc_hash_restored",
                            pass: post == hash0
                                && hashBack == hash0,
                            expected: hash0,
                            actual: hashBack),
                    ]
                    out.ok = back
                        && post == hash0
                        && hashBack == hash0
                case .failure(let e):
                    out.ok = false
                    out.note = "restore failed: "
                        + e.code
                }
                done(out)
            },
            softDeleteStep(
                label: "soft delete fixture again",
                keySuffix: "soft2",
                detailKey: "softDelete2"),
            BridgeScenarioStep(
                kind: "waitDiag",
                label: "no auto-delete past the "
                    + "old window span (negative "
                    + "control)") { ctx, done in
                // 改判（feat_recycle_bin）：旧腿
                // 等窗口过期自动真删；两态模型下
                // 跨过旧窗时长后夹具必须仍在回收
                // 集——自动真删回潮即判红。
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let start = Date()
                ctx.poll(timeoutMs: 20_000) {
                    Date().timeIntervalSince(start)
                        >= 9
                        && ctx.library
                            .pendingDeletions[id]
                            != nil
                        && fixtureItem(ctx, id)
                            != nil
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    out.assertions = [
                        UITestAssertion(
                            name: "still_in_bin"
                                + "_after_span",
                            pass: ok,
                            expected: "still in "
                                + "recycle bin",
                            actual: ok
                                ? "pending"
                                : "vanished"),
                    ]
                    out.ok = ok
                    if !ok {
                        out.note = "跨窗后夹具消失"
                            + "（自动真删回潮）或登"
                            + "记丢失"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "commit via recycle funnel "
                    + "+ verify gone") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                ctx.library.commitPendingDeletion(
                    id: id)
                let gone = ctx.library
                    .pendingDeletions[id] == nil
                    && fixtureItem(ctx, id) == nil
                out.assertions = [
                    UITestAssertion(
                        name: "truly_deleted"
                            + "_after_commit",
                        pass: gone,
                        expected: "absent "
                            + "everywhere",
                        actual: gone
                            ? "absent"
                            : "still present"),
                ]
                out.ok = gone
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "permanent segment: "
                    + "create fixture 2"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard permanentEnabled(ctx) else {
                    out.note = "permanent segment "
                        + "skipped (includePermanent"
                        + " not set)"
                    done(out)
                    return
                }
                guard let id = createFixture(
                    ctx, kind: nil, suffix: "永删")
                else {
                    out.ok = false
                    out.note = "fixture 2 create "
                        + "did not land"
                    done(out)
                    return
                }
                ctx.scratch["fixture2Id"] = id
                out.assertions = [
                    UITestAssertion(
                        name: "fixture2_registered",
                        pass: ctx.fixtureGuard(id),
                        expected: "in fixture "
                            + "registry",
                        actual: id),
                ]
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "permanent segment: soft "
                    + "delete fixture 2"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard permanentEnabled(ctx) else {
                    out.note = "permanent segment "
                        + "skipped"
                    done(out)
                    return
                }
                let id = ctx.scratch["fixture2Id"]
                    as? String ?? ""
                switch BridgeWriteTools.softDelete(
                    ["memoId": id,
                     "idempotencyKey":
                        "scenario:\(ctx.runId)"
                        + ":soft3",
                     "expectedDocHash":
                        fixtureDocHash(ctx, id)],
                    library: ctx.library) {
                case .success:
                    let pending = ctx.library
                        .pendingDeletions[id] != nil
                    out.assertions = [
                        UITestAssertion(
                            name: "fixture2_pending",
                            pass: pending,
                            expected: "in pending set",
                            actual: pending
                                ? "pending" : "missing"),
                    ]
                    out.ok = pending
                case .failure(let e):
                    out.ok = false
                    out.note = "softDelete (fixture"
                        + " 2) failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "permanent segment: delete "
                    + "permanently") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard permanentEnabled(ctx) else {
                    out.note = "permanent segment "
                        + "skipped"
                    done(out)
                    return
                }
                guard BridgeCoordinator.shared
                    .scopes.contains("ops") else {
                    out.ok = false
                    out.note = "permanent segment "
                        + "requires ops scope "
                        + "(segment-level gate)"
                    done(out)
                    return
                }
                let id = ctx.scratch["fixture2Id"]
                    as? String ?? ""
                guard let pending = ctx.library
                    .pendingDeletions[id] else {
                    out.ok = false
                    out.note = "fixture 2 not in "
                        + "pending set"
                    done(out)
                    return
                }
                let pendingHash = BridgeDocHash
                    .of(pending.item) ?? ""
                switch BridgeWriteTools.deletePermanent(
                        ["memoId": id,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":permdel",
                         "confirmMemoId": id,
                         "expectedDocHash":
                            pendingHash],
                        library: ctx.library) {
                case .success(let p):
                    let gone = fixtureItem(ctx, id)
                        == nil
                    ctx.detail["permanentDelete"] = [
                        "preDocHash": pendingHash,
                        "postDocHash":
                            p["postDocHash"] ?? "",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "gone_everywhere",
                            pass: gone,
                            expected: "absent "
                                + "everywhere",
                            actual: gone
                                ? "absent"
                                : "still present"),
                    ]
                    out.ok = gone
                case .failure(let e):
                    out.ok = false
                    out.note = "deletePermanent "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "compose conclusion"
            ) { ctx, done in
                ctx.conclusion = [
                    "verdict": "roundtrip_complete",
                    "permanentSegment":
                        permanentEnabled(ctx)
                            ? "executed" : "skipped",
                    "restoreGuard":
                        ctx.conclusion["restoreGuard"]
                            as? String ?? "passed",
                ]
                done(BridgeScenarioStepOutcome())
            },
        ]
    }

    private static func permanentEnabled(
        _ ctx: BridgeScenarioContext) -> Bool {
        (ctx.params["includePermanent"]
            as? Bool) == true
    }

    // ── recycle_bin_roundtrip（write；
    // feat_recycle_bin 回收页全环）──
    // 两夹具软删进回收集（全集可回读、列表摘
    // 除）→ 恢复**非最近一篇**回库（核心补齐
    // 断言：旧桥 restoreDeleted 对非最近一篇
    // 回「不支持」错误码，本景此腿在旧模型下
    // 必红）→ 再软删回集 → 跨过旧窗时长仍全
    // 在集（负对照：到期自动真删退役）→ 经回
    // 收漏斗逐篇定删 → 待删集与库计数对账回
    // 基线。附件字节收敛不在本景断言面（孤儿
    // 回收线在定删漏斗内收口，本景夹具为空模
    // 板无附件，只断言备忘面消失）。

    private static func recycleBinIds(
        _ ctx: BridgeScenarioContext) -> [String] {
        ctx.scratch["recycleIds"] as? [String] ?? []
    }

    private static func recycleBinSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep("recycle_bin_roundtrip"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create 2 fixtures + record "
                    + "baseline counts") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                ctx.scratch["recycleMemos0"] =
                    ctx.library.memos.count
                ctx.scratch["recycleAll0"] =
                    BridgeReadTools
                    .allMemos(ctx.library).count
                var ids: [String] = []
                for i in 0 ..< 2 {
                    guard let id = createFixture(
                        ctx, kind: nil,
                        suffix: "回收\(i + 1)")
                    else { break }
                    ids.append(id)
                }
                ctx.scratch["recycleIds"] = ids
                var hashes: [String: String] = [:]
                for id in ids {
                    hashes[id] = fixtureDocHash(ctx, id)
                }
                ctx.scratch["recycleHashes"] = hashes
                let landed = ids.allSatisfy {
                    ctx.fixtureGuard($0)
                }
                out.assertions = [
                    UITestAssertion(
                        name: "fixtures_created",
                        pass: ids.count == 2 && landed,
                        expected: "2 registered",
                        actual: "\(ids.count)"),
                ]
                out.ok = ids.count == 2 && landed
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "soft delete both into "
                    + "recycle bin") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = recycleBinIds(ctx)
                for id in ids {
                    if let item = ctx.library.memos
                        .first(where: { $0.id == id }) {
                        ctx.library.softRemove(item)
                    }
                }
                let memos0 =
                    ctx.scratch["recycleMemos0"]
                    as? Int ?? -1
                let inBin = ids.allSatisfy {
                    ctx.library
                        .pendingDeletions[$0] != nil
                }
                let readable = ids.allSatisfy {
                    fixtureItem(ctx, $0) != nil
                }
                let outOfList = ctx.library.memos
                    .count == memos0
                out.assertions = [
                    UITestAssertion(
                        name: "both_in_bin",
                        pass: inBin,
                        expected: "2 pending",
                        actual: inBin
                            ? "pending" : "missing"),
                    UITestAssertion(
                        name: "bin_readable_full_set",
                        pass: readable,
                        expected: "all in full set",
                        actual: readable
                            ? "present" : "missing"),
                    UITestAssertion(
                        name: "list_back_to_baseline",
                        pass: outOfList,
                        expected: "\(memos0)",
                        actual:
                            "\(ctx.library.memos.count)"),
                ]
                out.ok = inBin && readable && outOfList
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore the NON-latest "
                    + "fixture via bridge tool"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = recycleBinIds(ctx)
                let latest = ctx.library
                    .pendingDeletion?.id ?? ""
                guard let target = ids.first(
                    where: { $0 != latest }) else {
                    out.ok = false
                    out.note = "no non-latest "
                        + "fixture available"
                    done(out)
                    return
                }
                ctx.scratch["recycleRestored"] = target
                // 基线哈希 = 建篇时记录值（待删态
                // 现算会含 deletedAt 键、与恢复后
                // 哈希不同域——delete_restore 景
                // docHash0 同口径）。
                let hash0 = (ctx.scratch["recycleHashes"]
                    as? [String: String])?[target] ?? ""
                switch BridgeWriteTools.restoreDeleted(
                        ["memoId": target,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":restoreNonLatest"],
                        library: ctx.library) {
                case .success(let p):
                    let post = p["postDocHash"]
                        as? String ?? ""
                    let back = ctx.library.memos
                        .contains { $0.id == target }
                    let outOfBin = ctx.library
                        .pendingDeletions[target]
                        == nil
                    out.assertions = [
                        UITestAssertion(
                            name: "non_latest"
                                + "_restored",
                            pass: back && outOfBin,
                            expected: "back in list, "
                                + "out of bin",
                            actual: "back=\(back) "
                                + "out=\(outOfBin)"),
                        UITestAssertion(
                            name: "doc_hash_restored",
                            pass: post == hash0
                                && fixtureDocHash(
                                    ctx, target)
                                    == hash0,
                            expected: hash0,
                            actual: post),
                    ]
                    out.ok = back && outOfBin
                        && post == hash0
                case .failure(let e):
                    out.ok = false
                    out.note = "restore non-latest "
                        + "failed: \(e.code)（旧模型"
                        + "下此腿必回不支持错误码）"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "soft delete restored "
                    + "fixture again") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let target =
                    ctx.scratch["recycleRestored"]
                    as? String ?? ""
                switch BridgeWriteTools.softDelete(
                    ["memoId": target,
                     "idempotencyKey":
                        "scenario:\(ctx.runId)"
                        + ":softAgain",
                     "expectedDocHash":
                        fixtureDocHash(ctx, target)],
                    library: ctx.library) {
                case .success:
                    let pending = ctx.library
                        .pendingDeletions[target]
                        != nil
                    out.assertions = [
                        UITestAssertion(
                            name: "back_in_bin",
                            pass: pending,
                            expected: "in pending set",
                            actual: pending
                                ? "pending" : "missing"),
                    ]
                    out.ok = pending
                case .failure(let e):
                    out.ok = false
                    out.note = "softDelete (again) "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "waitDiag",
                label: "no auto-delete past the "
                    + "old window span (negative "
                    + "control)") { ctx, done in
                let ids = recycleBinIds(ctx)
                let start = Date()
                ctx.poll(timeoutMs: 20_000) {
                    Date().timeIntervalSince(start)
                        >= 9
                        && ids.allSatisfy {
                            ctx.library
                                .pendingDeletions[$0]
                                != nil
                            && fixtureItem(ctx, $0)
                                != nil
                        }
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    out.assertions = [
                        UITestAssertion(
                            name: "no_expiry_delete",
                            pass: ok,
                            expected: "all still in "
                                + "recycle bin",
                            actual: ok
                                ? "all pending"
                                : "something vanished"),
                    ]
                    out.ok = ok
                    if !ok {
                        out.note = "跨窗后仍有夹具"
                            + "消失（自动真删回潮）"
                            + "或登记丢失"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "commit both via recycle "
                    + "funnel + counts reconcile"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let ids = recycleBinIds(ctx)
                for id in ids {
                    ctx.library.commitPendingDeletion(
                        id: id)
                }
                let allGone = ids.allSatisfy {
                    ctx.library
                        .pendingDeletions[$0] == nil
                    && fixtureItem(ctx, $0) == nil
                }
                let memos0 =
                    ctx.scratch["recycleMemos0"]
                    as? Int ?? -2
                let all0 = ctx.scratch["recycleAll0"]
                    as? Int ?? -2
                let memosNow = ctx.library.memos.count
                let allNow = BridgeReadTools
                    .allMemos(ctx.library).count
                out.assertions = [
                    UITestAssertion(
                        name: "all_truly_deleted",
                        pass: allGone,
                        expected: "absent "
                            + "everywhere",
                        actual: allGone
                            ? "absent"
                            : "still present"),
                    UITestAssertion(
                        name: "counts_reconciled",
                        pass: memosNow == memos0
                            && allNow == all0,
                        expected: "memos=\(memos0) "
                            + "all=\(all0)",
                        actual: "memos=\(memosNow) "
                            + "all=\(allNow)"),
                ]
                out.ok = allGone
                    && memosNow == memos0
                    && allNow == all0
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "compose conclusion"
            ) { ctx, done in
                ctx.conclusion = [
                    "verdict":
                        "recycle_bin_roundtrip"
                        + "_verified",
                ]
                done(BridgeScenarioStepOutcome())
            },
        ]
    }

    // ── drag_semantic_reorder（write，夹具，
    // 方案 §2.2）──
    // 多块夹具（复用驱动多块模板，登记集共用）
    // → 移块内部同路两次（首块→尾、中间相邻
    // 两块互换）→ 库镜像回读块序逐字断言 → 关
    // 编辑器（保未在席）→ 导航通道重开 → 在席
    // 块序再回读 → 关编辑器。证据只载 id/type
    // 块序与 docHash 链；真实拾起/识别器不在
    // 本景证据面（grades 已声明 unknown）。

    private static func performMove(
        _ ctx: BridgeScenarioContext,
        keySuffix: String, blockId: String,
        toIndex: Int?, beforeBlockId: String?
    ) -> Result<[String: Any], BridgeToolError> {
        let id = ctx.scratch["fixtureId"]
            as? String ?? ""
        var args: [String: Any] = [
            "memoId": id,
            "idempotencyKey":
                "scenario:\(ctx.runId)"
                + ":\(keySuffix)",
            "expectedDocHash":
                fixtureDocHash(ctx, id),
            "blockId": blockId,
        ]
        if let toIndex { args["toIndex"] = toIndex }
        if let beforeBlockId {
            args["beforeBlockId"] = beforeBlockId
        }
        return BridgeWriteTools.moveBlock(
            args, library: ctx.library)
    }

    private static func dragSemanticReorderSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep("drag_semantic_reorder"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create multi-block fixture"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: .blocks,
                    suffix: "重排") else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId"] = id
                let order = fixtureBlockOrder(
                    ctx, id)
                ctx.detail["initialOrder"] = order
                let types = Set(order.map {
                    $0["type"] as? String ?? ""
                })
                out.assertions = [
                    UITestAssertion(
                        name: "block_count_ge_4",
                        pass: order.count >= 4,
                        expected: ">=4",
                        actual: "\(order.count)"),
                    UITestAssertion(
                        name: "multi_type",
                        pass: types.count >= 4,
                        expected: ">=4 types",
                        actual: "\(types.count)"),
                ]
                out.ok = order.count >= 4
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "move first block to tail"
            ) { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let ids = orderIds(
                    fixtureBlockOrder(ctx, id))
                var out = BridgeScenarioStepOutcome()
                guard ids.count >= 4 else {
                    out.ok = false
                    out.note = "fixture block "
                        + "count < 4"
                    done(out)
                    return
                }
                var expected = ids
                let first = expected.removeFirst()
                expected.append(first)
                switch performMove(
                    ctx, keySuffix: "move1",
                    blockId: first,
                    toIndex: ids.count - 1,
                    beforeBlockId: nil) {
                case .success(let p):
                    let got = p["blockOrder"]
                        as? [String] ?? []
                    ctx.scratch["expectedOrder"] =
                        expected
                    ctx.detail["docHashAfterMove1"] =
                        p["postDocHash"] ?? ""
                    out.assertions = [
                        UITestAssertion(
                            name: "order_after_move1",
                            pass: got == expected,
                            expected: expected.joined(
                                separator: ","),
                            actual: got.joined(
                                separator: ",")),
                    ]
                    out.ok = got == expected
                case .failure(let e):
                    out.ok = false
                    out.note = "moveBlock (first "
                        + "to tail) failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "swap middle pair"
            ) { ctx, done in
                let prev = ctx.scratch[
                    "expectedOrder"] as? [String]
                    ?? []
                var out = BridgeScenarioStepOutcome()
                guard prev.count >= 4 else {
                    out.ok = false
                    out.note = "no expected order "
                        + "from move 1"
                    done(out)
                    return
                }
                var expected = prev
                expected.swapAt(1, 2)
                // 把当前第 3 块移到第 2 块之前，
                // 即中间相邻两块互换（一次移动）。
                switch performMove(
                    ctx, keySuffix: "move2",
                    blockId: prev[2],
                    toIndex: nil,
                    beforeBlockId: prev[1]) {
                case .success(let p):
                    let got = p["blockOrder"]
                        as? [String] ?? []
                    ctx.scratch["expectedOrder"] =
                        expected
                    ctx.detail["docHashAfterMove2"] =
                        p["postDocHash"] ?? ""
                    out.assertions = [
                        UITestAssertion(
                            name: "order_after_move2",
                            pass: got == expected,
                            expected: expected.joined(
                                separator: ","),
                            actual: got.joined(
                                separator: ",")),
                    ]
                    out.ok = got == expected
                case .failure(let e):
                    out.ok = false
                    out.note = "moveBlock (swap) "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "readback order matches "
                    + "after moves") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let expected = ctx.scratch[
                    "expectedOrder"] as? [String]
                    ?? []
                let order = fixtureBlockOrder(
                    ctx, id)
                ctx.detail["afterMovesOrder"] =
                    order
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "readback_order"
                            + "_matches",
                        pass: orderIds(order)
                            == expected,
                        expected: expected.joined(
                            separator: ","),
                        actual: orderIds(order)
                            .joined(separator: ",")),
                ]
                out.ok = orderIds(order) == expected
                done(out)
            },
            closeEditorStep(
                label: "ensure editor closed "
                    + "before reopen"),
            BridgeScenarioStep(
                kind: "callInternal",
                label: "reopen via navigation "
                    + "channel + seat readback"
            ) { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                BridgeEditorTools.open(
                    ["memoId": id],
                    library: ctx.library) { result in
                    var out =
                        BridgeScenarioStepOutcome()
                    switch result {
                    case .success(let seat):
                        let blocks = seat["blocks"]
                            as? [[String: Any]] ?? []
                        ctx.detail["reopenedOrder"] =
                            blocks
                        let expected = ctx.scratch[
                            "expectedOrder"]
                            as? [String] ?? []
                        let got = blocks.map {
                            $0["id"] as? String ?? ""
                        }
                        out.assertions = [
                            UITestAssertion(
                                name: "seat_order"
                                    + "_matches",
                                pass: got == expected,
                                expected: expected
                                    .joined(
                                        separator: ","),
                                actual: got.joined(
                                    separator: ",")),
                        ]
                        out.ok = got == expected
                    case .failure(let e):
                        out.ok = false
                        out.note = "editor open "
                            + "failed: \(e.code)"
                    }
                    done(out)
                }
            },
            closeEditorStep(label: "close editor"),
            BridgeScenarioStep(
                kind: "assert",
                label: "compose conclusion"
            ) { ctx, done in
                ctx.conclusion = [
                    "verdict": "order_preserved",
                    "stages": ["initial",
                               "afterMoves",
                               "reopened"],
                ]
                done(BridgeScenarioStepOutcome())
            },
        ]
    }

    // ── bg_apply_instant（write，夹具；
    // fix_bg_apply_instant）──
    // 换图不即时生效四轮返工（0.9.84–0.9.87）
    // 的真实路径防回归：夹具经导航通道真开编
    // 辑器（与用户点开同一呈现路）→ 在席编辑
    // 器经 setBgImage 落值（选图回调的真实落
    // 值入口——PHPicker 系统面应用内驱不动，
    // 落值点起全链为产品本体：模型发布→承载
    // 合并跳→层 apply→派生落定）→ 编辑器全程
    // 不关、零 viewWillAppear，轮询层判读面
    // editor.background 的 appliedFid/
    // hasVisual 换新 + 窗口内 BGAPPLY trig=
    // change/BGFILL 行在位 + 窗口内无 trig=
    // initial 行（防重进自愈冒充即时）。三图
    // 覆盖填充三态（竖长 fill/中短 stretch/
    // 极端 extend），第二换专抓「慢一拍」（旧
    // 断点下第二换应用的是第一换的值）；末两
    // 步换色（applyBgSheetColor，底表选色行
    // 的提交入口）与清除同断。种子图为真 PNG
    // （纯色渲染——派生管线须真解码），fid 本
    // run 新铸（卫生口径同 GC 景）；夹具附件
    // 随夹具收尾经引擎卫生对账回收。

    /// 判读面状态读（面缺位回空串、轮询自然
    /// 不达）。
    private static func bgSurface(
        _ key: String) -> String {
        UITestRegistry.shared.entry(
            id: "editor.background",
            instance: "-")?.state[key]?() ?? ""
    }

    /// 纯色 PNG 种子（派生管线真解码所需的最
    /// 小真实图字节）：复用夹具模板的同名生成
    /// 器（尺寸显式——填充三态由宽高比决定）。
    private static func bgSolidPNG(
        width: Int, height: Int,
        _ rgb: (Int, Int, Int)) -> Data? {
        UITestFixtureTemplate.solidPNG(
            rgb.0, rgb.1, rgb.2,
            width: width, height: height)
    }

    /// 在席编辑器守卫（本景写步单点）：在席者
    /// 须为本夹具的编辑器本体——落值只许落它。
    private static func bgSeatedEditor(
        _ ctx: BridgeScenarioContext)
        -> EditorModel? {
        guard let ed = EditorSeatRegistry.shared
                .currentEditor,
              ed.item.id == (ctx.scratch["fixtureId"]
                as? String ?? "")
        else { return nil }
        return ed
    }

    /// 换图步（落值→轮询层应用面换新→账面断
    /// 言）：轮询超时即红——坏构建下层应用面
    /// 恒停旧值（负对照成立）。
    private static func bgSetImageStep(
        fidKey: String, label: String)
        -> BridgeScenarioStep {
        BridgeScenarioStep(
            kind: "callInternal", label: label
        ) { ctx, done in
            var out = BridgeScenarioStepOutcome()
            let fid = ctx.scratch[fidKey]
                as? String ?? ""
            guard let ed = bgSeatedEditor(ctx)
            else {
                out.ok = false
                out.note = "seated editor missing"
                    + " or not the fixture"
                done(out)
                return
            }
            ed.setBgImage(fid)
            ctx.poll(timeoutMs: 20_000) {
                bgSurface("appliedFid") == fid
                    && bgSurface("hasVisual")
                        == "true"
            } done: { landed in
                var out = BridgeScenarioStepOutcome()
                let texts = ctx.windowEntries()
                    .map(\.text)
                let applyOk = texts.contains {
                    $0.contains("BGAPPLY trig=change")
                        && $0.contains("fid=\(fid)")
                }
                let fillOk = texts.contains {
                    $0.contains("BGFILL fid=\(fid)")
                }
                let noInitial = !texts.contains {
                    $0.contains("BGAPPLY trig=initial")
                }
                let seated = EditorSeatRegistry
                    .shared.currentMemoId
                    == (ctx.scratch["fixtureId"]
                        as? String ?? "")
                let initialTag = noInitial
                    ? "none" : "seen"
                out.assertions = [
                    UITestAssertion(
                        name: "layer_applied_new_fid",
                        pass: landed,
                        expected: "appliedFid=\(fid)"
                            + " + visual",
                        actual: "appliedFid="
                            + bgSurface("appliedFid")
                            + " visual="
                            + bgSurface("hasVisual")),
                    UITestAssertion(
                        name: "bgapply_change_line",
                        pass: applyOk,
                        expected: "BGAPPLY trig="
                            + "change fid=\(fid)",
                        actual: applyOk ? "present"
                            : "missing"),
                    UITestAssertion(
                        name: "bgfill_line",
                        pass: fillOk,
                        expected: "BGFILL fid=\(fid)",
                        actual: fillOk ? "present"
                            : "missing"),
                    UITestAssertion(
                        name: "no_reentry_heal",
                        pass: noInitial && seated,
                        expected: "no trig=initial"
                            + " in window + editor"
                            + " still seated",
                        actual: "initial="
                            + initialTag
                            + " seated=\(seated)"),
                ]
                out.ok = landed && applyOk && fillOk
                    && noInitial && seated
                done(out)
            }
        }
    }

    private static func bgApplyInstantSteps()
        -> [BridgeScenarioStep] {
        let mint = scenarioFidMint()
        return [
            snapshotStep("bg_apply_instant"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create fixture + seed "
                    + "three real PNGs"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: nil, suffix: "背景")
                else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId"] = id
                // 三态种子（帧 393×852 口径）：
                // 竖长 100×220 → fill；中短
                // 200×180 → stretch（fy≈2.41）；
                // 横长 220×100 → extend
                // （fy≈4.77）。
                let seeds: [(String, Data?)] = [
                    (mint + "-ba", bgSolidPNG(
                        width: 100, height: 220,
                        (255, 0, 0))),
                    (mint + "-bb", bgSolidPNG(
                        width: 200, height: 180,
                        (0, 255, 0))),
                    (mint + "-bc", bgSolidPNG(
                        width: 220, height: 100,
                        (0, 0, 255))),
                ]
                var puts = true
                for (i, s) in seeds.enumerated() {
                    ctx.scratch["bgFid\(i)"] = s.0
                    guard let data = s.1 else {
                        puts = false
                        continue
                    }
                    puts = ctx.library.putAttachment(
                        s.0, data,
                        name: "bg-uitest-\(i).png")
                        && puts
                }
                let dataOk = seeds.allSatisfy {
                    !ctx.library
                        .attachmentData($0.0).isEmpty
                }
                out.assertions = [
                    UITestAssertion(
                        name: "fixture_registered",
                        pass: ctx.fixtureGuard(id),
                        expected: "in fixture "
                            + "registry",
                        actual: id),
                    UITestAssertion(
                        name: "pngs_seeded",
                        pass: puts && dataOk,
                        expected: "three decodable "
                            + "PNGs present",
                        actual: "put=\(puts) "
                            + "data=\(dataOk)"),
                ]
                out.ok = ctx.fixtureGuard(id)
                    && puts && dataOk
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "open via navigation "
                    + "channel") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                BridgeEditorTools.open(
                    ["memoId": id],
                    library: ctx.library) { result in
                    var out =
                        BridgeScenarioStepOutcome()
                    switch result {
                    case .success(let seat):
                        let seatedId = seat["memoId"]
                            as? String ?? ""
                        out.assertions = [
                            UITestAssertion(
                                name: "fixture_seated",
                                pass: seatedId == id,
                                expected: id,
                                actual: seatedId),
                        ]
                        out.ok = seatedId == id
                    case .failure(let e):
                        out.ok = false
                        out.note = "editor open "
                            + "failed: \(e.code)"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "waitState",
                label: "await background surface "
                    + "(pristine)") { ctx, done in
                ctx.poll(timeoutMs: 15_000) {
                    bgSurface("appliedFid") == "-"
                        && bgSurface("targetFid")
                            == "-"
                } done: { ready in
                    var out =
                        BridgeScenarioStepOutcome()
                    out.assertions = [
                        UITestAssertion(
                            name: "surface_pristine",
                            pass: ready,
                            expected: "editor."
                                + "background face "
                                + "with no image",
                            actual: "appliedFid="
                                + bgSurface(
                                    "appliedFid")),
                    ]
                    out.ok = ready
                    done(out)
                }
            },
            bgSetImageStep(
                fidKey: "bgFid0",
                label: "set bg image A (fill) "
                    + "in-session"),
            bgSetImageStep(
                fidKey: "bgFid1",
                label: "set bg image B (stretch) "
                    + "in-session"),
            bgSetImageStep(
                fidKey: "bgFid2",
                label: "set bg image C (extend) "
                    + "in-session"),
            BridgeScenarioStep(
                kind: "callInternal",
                label: "apply sheet color "
                    + "in-session") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let ed = bgSeatedEditor(ctx)
                else {
                    out.ok = false
                    out.note = "seated editor "
                        + "missing or not fixture"
                    done(out)
                    return
                }
                ed.applyBgSheetColor("#d4e8d0")
                ctx.poll(timeoutMs: 15_000) {
                    bgSurface("appliedColor")
                        == "#d4e8d0"
                        && bgSurface("appliedFid")
                            == "-"
                } done: { landed in
                    var out =
                        BridgeScenarioStepOutcome()
                    let lineOk = ctx.windowEntries()
                        .contains {
                            $0.text.contains(
                                "BGAPPLY trig=change")
                                && $0.text.contains(
                                    "fid=-")
                                && $0.text.contains(
                                    "color=#d4e8d0")
                                && $0.text.contains(
                                    "via=color")
                        }
                    out.assertions = [
                        UITestAssertion(
                            name: "layer_applied_color",
                            pass: landed,
                            expected: "appliedColor="
                                + "#d4e8d0, no image",
                            actual: "color="
                                + bgSurface(
                                    "appliedColor")
                                + " fid="
                                + bgSurface(
                                    "appliedFid")),
                        UITestAssertion(
                            name: "bgapply_color_line",
                            pass: lineOk,
                            expected: "BGAPPLY trig="
                                + "change fid=- color"
                                + "=#d4e8d0 via=color",
                            actual: lineOk ? "present"
                                : "missing"),
                    ]
                    out.ok = landed && lineOk
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "clear bg in-session"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let ed = bgSeatedEditor(ctx)
                else {
                    out.ok = false
                    out.note = "seated editor "
                        + "missing or not fixture"
                    done(out)
                    return
                }
                ed.applyBgSheetColor(nil)
                ctx.poll(timeoutMs: 15_000) {
                    bgSurface("appliedColor") == "-"
                        && bgSurface("appliedFid")
                            == "-"
                } done: { landed in
                    var out =
                        BridgeScenarioStepOutcome()
                    let lineOk = ctx.windowEntries()
                        .contains {
                            $0.text.contains(
                                "BGAPPLY trig=change")
                                && $0.text.contains(
                                    "via=default")
                        }
                    out.assertions = [
                        UITestAssertion(
                            name: "layer_cleared",
                            pass: landed,
                            expected: "default surface",
                            actual: "color="
                                + bgSurface(
                                    "appliedColor")),
                        UITestAssertion(
                            name: "bgapply_default_line",
                            pass: lineOk,
                            expected: "BGAPPLY trig="
                                + "change via=default",
                            actual: lineOk ? "present"
                                : "missing"),
                    ]
                    out.ok = landed && lineOk
                    done(out)
                }
            },
            closeEditorStep(label: "close editor"),
        ]
    }

    // ── persist_snapshot_isolation（write；
    // fix_persist_premutation_leak 落盘态隔离）──
    // 夹具（图块 fidA + 段落）落盘建账 → 导航
    // 通道真开编辑器 → 在席经换图命名入口
    // （replaceImageBlockId + replaceImage，
    // 与选图回程同一落值面）换 fidB：变异即时
    // 入活实例、防抖 0.6s 未落盘——同一步的同
    // 步段内断言读面隔离：活态 docHash 已变
    // （变异真实发生 = 负对照前提）、落盘态
    // 读面的 docHash 与块回读仍为落盘态 A、
    // 落盘封面对仍 A。saveNow 落盘后断言收
    // 敛：读面 docHash = 落盘后活态哈希、封
    // 面对 = B、且 MEMO persist coverchg
    // A->B 记行在窗内（S11：旧形态 oldPair
    // 直读活块恒等、该行对编辑路恒不触发）。

    private static func persistSnapshotIsolationSteps()
        -> [BridgeScenarioStep] {
        let mint = scenarioFidMint()
        return [
            snapshotStep("persist_snapshot_isolation"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create fixture + seed "
                    + "two real PNGs"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let fidA = mint + "-pa"
                let fidB = mint + "-pb"
                ctx.scratch["psFidA"] = fidA
                ctx.scratch["psFidB"] = fidB
                var puts = true
                for (i, fid) in [fidA, fidB]
                    .enumerated() {
                    guard let data = bgSolidPNG(
                        width: 60, height: 60,
                        i == 0 ? (255, 0, 0)
                            : (0, 0, 255)) else {
                        puts = false
                        continue
                    }
                    puts = ctx.library.putAttachment(
                        fid, data,
                        name: "ps-uitest-\(i).png")
                        && puts
                }
                let imgId = "b-ps-" + String(
                    UUID().uuidString.prefix(8)
                        .lowercased())
                ctx.scratch["psImageBlockId"] = imgId
                let imgNode: [String: Any] = [
                    "id": imgId,
                    "type": "image",
                    "attrs": ["fileId": fidA],
                    "children": [[String: Any]](),
                ]
                let paraNode: [String: Any] = [
                    "id": "b-ps-" + String(
                        UUID().uuidString.prefix(8)
                            .lowercased()),
                    "type": "paragraph",
                    "children": [
                        ["text": "persist snapshot "
                            + "isolation fixture"]
                            as [String: Any],
                    ],
                ]
                guard let id = gcFixture(
                    ctx, nodes: [imgNode, paraNode],
                    suffix: "落盘隔离") else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId"] = id
                let dataOk = [fidA, fidB].allSatisfy {
                    !ctx.library.attachmentData($0)
                        .isEmpty
                }
                let coverA = fixtureItem(ctx, id)
                    .flatMap {
                        ctx.library
                            .persistedCoverPair($0)
                    } ?? (nil, nil)
                // 落盘态哈希直算（persistedView +
                // BridgeDocHash，与 notes_get 读面
                // 同口径；场景层不直引该工具
                // 符号——B27-4 正文红线）。
                let hashA = fixtureItem(ctx, id)
                    .flatMap {
                        BridgeDocHash.of(
                            ctx.library
                                .persistedView($0))
                    } ?? ""
                ctx.scratch["psHashA"] = hashA
                out.assertions = [
                    UITestAssertion(
                        name: "fixture_registered",
                        pass: ctx.fixtureGuard(id),
                        expected: "in fixture "
                            + "registry",
                        actual: id),
                    UITestAssertion(
                        name: "pngs_seeded",
                        pass: puts && dataOk,
                        expected: "two decodable "
                            + "PNGs present",
                        actual: "put=\(puts) "
                            + "data=\(dataOk)"),
                    UITestAssertion(
                        name: "baseline_cover_a",
                        pass: coverA.0 == fidA,
                        expected: "persisted cover "
                            + "== fidA",
                        actual: coverA.0
                            ?? coverA.1 ?? "-"),
                    UITestAssertion(
                        name: "baseline_hash_read",
                        pass: !hashA.isEmpty,
                        expected: "persisted docHash "
                            + "present",
                        actual: hashA.isEmpty
                            ? "missing" : "present"),
                ]
                out.ok = ctx.fixtureGuard(id)
                    && puts && dataOk
                    && coverA.0 == fidA
                    && !hashA.isEmpty
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "open via navigation "
                    + "channel") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                BridgeEditorTools.open(
                    ["memoId": id],
                    library: ctx.library) { result in
                    var out =
                        BridgeScenarioStepOutcome()
                    switch result {
                    case .success(let seat):
                        let seatedId = seat["memoId"]
                            as? String ?? ""
                        out.assertions = [
                            UITestAssertion(
                                name: "fixture_seated",
                                pass: seatedId == id,
                                expected: id,
                                actual: seatedId),
                        ]
                        out.ok = seatedId == id
                    case .failure(let e):
                        out.ok = false
                        out.note = "editor open "
                            + "failed: \(e.code)"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "replace image in-session "
                    + "+ assert read isolation"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let fidA = ctx.scratch["psFidA"]
                    as? String ?? ""
                let fidB = ctx.scratch["psFidB"]
                    as? String ?? ""
                guard let ed = bgSeatedEditor(ctx)
                else {
                    out.ok = false
                    out.note = "seated editor "
                        + "missing or not fixture"
                    done(out)
                    return
                }
                // 基线刷新（同步段内、变异之前）：
                // 开篇若有物化落盘，读面哈希以当
                // 前落盘态为准，其后变异与断言同
                // 在本同步段内、防抖窗不关闭。
                if let h = fixtureItem(ctx, id)
                    .flatMap({
                        BridgeDocHash.of(
                            ctx.library
                                .persistedView($0))
                    }), !h.isEmpty {
                    ctx.scratch["psHashA"] = h
                }
                let base = ctx.scratch["psHashA"]
                    as? String ?? ""
                ed.replaceImageBlockId =
                    ctx.scratch["psImageBlockId"]
                        as? String
                ed.replaceImage(fileId: fidB)
                let liveHash = fixtureItem(ctx, id)
                    .flatMap { BridgeDocHash.of($0) }
                    ?? ""
                let readView = fixtureItem(ctx, id)
                    .map {
                        ctx.library.persistedView($0)
                    }
                let readHash = readView.flatMap {
                    BridgeDocHash.of($0)
                } ?? ""
                var readFid = ""
                if let first = readView?.blocks.first,
                   let attrs = first.node["attrs"]
                    as? [String: Any] {
                    readFid = attrs["fileId"]
                        as? String ?? ""
                }
                let coverNow = fixtureItem(ctx, id)
                    .flatMap {
                        ctx.library
                            .persistedCoverPair($0)
                    } ?? (nil, nil)
                out.assertions = [
                    UITestAssertion(
                        name: "live_mutated",
                        pass: !liveHash.isEmpty
                            && liveHash != base,
                        expected: "live docHash "
                            + "!= persisted baseline",
                        actual: liveHash == base
                            ? "unchanged" : "changed"),
                    UITestAssertion(
                        name: "read_hash_isolated",
                        pass: !base.isEmpty
                            && readHash == base,
                        expected: "persisted docHash "
                            + "== baseline A",
                        actual: readHash == base
                            ? "A" : "diverged"),
                    UITestAssertion(
                        name: "read_block_isolated",
                        pass: readFid == fidA,
                        expected: "persisted block "
                            + "fileId == fidA",
                        actual: readFid),
                    UITestAssertion(
                        name: "cover_still_a",
                        pass: coverNow.0 == fidA,
                        expected: "persisted cover "
                            + "== fidA in window",
                        actual: coverNow.0
                            ?? coverNow.1 ?? "-"),
                ]
                out.ok = out.assertions.allSatisfy {
                    $0.pass
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "saveNow + assert "
                    + "convergence + coverchg line"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let fidA = ctx.scratch["psFidA"]
                    as? String ?? ""
                let fidB = ctx.scratch["psFidB"]
                    as? String ?? ""
                guard let ed = bgSeatedEditor(ctx)
                else {
                    out.ok = false
                    out.note = "seated editor "
                        + "missing or not fixture"
                    done(out)
                    return
                }
                ed.saveNow()
                let liveHash = fixtureItem(ctx, id)
                    .flatMap { BridgeDocHash.of($0) }
                    ?? ""
                let readHash = fixtureItem(ctx, id)
                    .flatMap {
                        BridgeDocHash.of(
                            ctx.library
                                .persistedView($0))
                    } ?? ""
                let coverB = fixtureItem(ctx, id)
                    .flatMap {
                        ctx.library
                            .persistedCoverPair($0)
                    } ?? (nil, nil)
                let lineOk = ctx.windowEntries()
                    .contains {
                        $0.text.contains(
                            "MEMO persist coverchg")
                            && $0.text.contains(
                                "id=\(id)")
                            && $0.text.contains(
                                "\(fidA)->\(fidB)")
                    }
                out.assertions = [
                    UITestAssertion(
                        name: "read_converged",
                        pass: !liveHash.isEmpty
                            && readHash == liveHash,
                        expected: "persisted docHash "
                            + "== post-persist hash",
                        actual: readHash == liveHash
                            ? "converged"
                            : "diverged"),
                    UITestAssertion(
                        name: "cover_now_b",
                        pass: coverB.0 == fidB,
                        expected: "persisted cover "
                            + "== fidB",
                        actual: coverB.0
                            ?? coverB.1 ?? "-"),
                    UITestAssertion(
                        name: "coverchg_line",
                        pass: lineOk,
                        expected: "MEMO persist "
                            + "coverchg fidA->fidB",
                        actual: lineOk ? "present"
                            : "missing"),
                ]
                out.ok = out.assertions.allSatisfy {
                    $0.pass
                }
                done(out)
            },
            closeEditorStep(label: "close editor"),
        ]
    }

    // ── create_transition（write，夹具，方案
    // §2.2）──
    // 经新建同路（create() 开量测账 + 导航通
    // 道打开，EditorModel 按 id 认领计时痕）
    // → 等 CREATE settle 行落定 → 以共用解析
    // 器（与量测工具同一实现，单一来源）逐段
    // 解析 → 对基线护栏比对：settle 缺失/超时
    // = 场景失败；分段超护栏 = 结论 degraded
    // 并逐段列明，不整场判红（判读归助手侧）。
    // 护栏来源：fix_transition_refactor.md 真
    // 机十连实测（create 1–6ms、listpass
    // 1×3–8ms、avatar 0ms）与 round2 定案期望
    // （listpass 趟数 1、bodypass ≤3）；护栏取
    // 实测的宽放量级，只抓病理级回退，随版本
    // 修订。

    private static let settleMsGuard = 2_000
    private static let settlePassGuard = 5
    private static let settleBodyPassGuard = 10

    private static func createTransitionSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep("create_transition"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create fixture via "
                    + "new-note path") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: nil, suffix: "新建")
                else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId"] = id
                out.assertions = [
                    UITestAssertion(
                        name: "fixture_registered",
                        pass: ctx.fixtureGuard(id),
                        expected: "in fixture "
                            + "registry",
                        actual: id),
                ]
                out.ok = ctx.fixtureGuard(id)
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "open via navigation "
                    + "channel") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                BridgeEditorTools.open(
                    ["memoId": id],
                    library: ctx.library) { result in
                    var out =
                        BridgeScenarioStepOutcome()
                    switch result {
                    case .success(let seat):
                        let seatedId = seat["memoId"]
                            as? String ?? ""
                        out.assertions = [
                            UITestAssertion(
                                name: "fixture_seated",
                                pass: seatedId == id,
                                expected: id,
                                actual: seatedId),
                        ]
                        out.ok = seatedId == id
                    case .failure(let e):
                        out.ok = false
                        out.note = "editor open "
                            + "failed: \(e.code)"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "waitDiag",
                label: "await CREATE settle + "
                    + "parse vs baseline"
            ) { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                DiagLog.shared.loadIfNeeded()
                let prefix = "CREATE settle "
                    + "id=\(id) "
                ctx.poll(timeoutMs: 15_000) {
                    DiagLog.shared.today.contains {
                        $0.text.hasPrefix(prefix)
                    }
                } done: { found in
                    var out =
                        BridgeScenarioStepOutcome()
                    guard found,
                          let line = DiagLog.shared
                            .today.last(where: {
                                $0.text.hasPrefix(
                                    prefix)
                            })?.text,
                          let parsed =
                            BridgeCreateSettleParser.parseLine(line)
                    else {
                        out.ok = false
                        out.note = "15s 内无本夹具"
                            + "的 CREATE settle 行"
                        done(out)
                        return
                    }
                    let seg = parsed.segments
                    ctx.detail["settleRaw"] = line
                    ctx.measurements[
                        "createSettle"] = seg
                    let core = ["create", "model",
                                "dest", "appear"]
                    let corePresent = core
                        .allSatisfy {
                            (seg[$0] as? Int) != nil
                        }
                    var over: [String] = []
                    for k in ["create", "model",
                              "dest", "appear",
                              "avatar", "kb",
                              "listpassMs"]
                    where (seg[k] as? Int
                            ?? 0) > settleMsGuard {
                        over.append(k)
                    }
                    if (seg["listpassPasses"]
                        as? Int ?? 0)
                        > settlePassGuard {
                        over.append("listpassPasses")
                    }
                    if (seg["bodypass"] as? Int
                        ?? 0) > settleBodyPassGuard {
                        over.append("bodypass")
                    }
                    ctx.detail["settleOverGuard"] =
                        over
                    ctx.conclusion = [
                        "verdict": over.isEmpty
                            ? "within_baseline"
                            : "degraded",
                        "overGuardSegments": over,
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "settle_present",
                            pass: true,
                            expected: "CREATE "
                                + "settle line",
                            actual: "id="
                                + parsed.memoId),
                        UITestAssertion(
                            name: "settle_core"
                                + "_segments",
                            pass: corePresent,
                            expected: "create/model"
                                + "/dest/appear "
                                + "numeric",
                            actual: seg.keys.sorted()
                                .joined(
                                    separator: ",")),
                    ]
                    out.ok = corePresent
                    if !over.isEmpty {
                        out.note = "分段超护栏"
                            + "（degraded，不判红）："
                            + over.joined(
                                separator: ",")
                    }
                    done(out)
                }
            },
            closeEditorStep(label: "close editor"),
            // 同回合新建+打开窗扫（fix_create_
            // transition_flicker）：用户实报路径
            // 的场景同形——建篇与打开在一步内背
            // 靠背发出（模型发布与 push 同回合抵
            // 达首页派生点），转场窗（CREATE
            // dest → TRANSITION 落定）内断言两
            // 零：行派生零（冻结未立时新建的归
            // 组/行派生在窗内落 APP home rows
            // derived 行）、封面面注册零（窗内
            // 细胞换挂的直接签名）。窗外（落定
            // 后）的派生与注册是冻结释放/离窗的
            // 正常账、不在本断言面。
            BridgeScenarioStep(
                kind: "callInternal",
                label: "same-turn create+open "
                    + "window scan") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id2 = createFixture(
                    ctx, kind: nil, suffix: "同回合")
                else {
                    out.ok = false
                    out.note = "same-turn fixture "
                        + "create did not land"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId2"] = id2
                BridgeEditorTools.open(
                    ["memoId": id2],
                    library: ctx.library) { result in
                    if case .failure(let e) = result {
                        out.ok = false
                        out.note = "same-turn open "
                            + "failed: \(e.code)"
                        done(out)
                        return
                    }
                    ctx.poll(timeoutMs: 15_000) {
                        DiagLog.shared.today.contains {
                            $0.text.hasPrefix(
                                "TRANSITION id=\(id2) ")
                        }
                    } done: { found in
                        guard found,
                              let dest = DiagLog.shared
                                .today.last(where: {
                                    $0.text.hasPrefix(
                                        "CREATE dest "
                                        + "id=\(id2) ")
                                }),
                              let trans = DiagLog.shared
                                .today.last(where: {
                                    $0.text.hasPrefix(
                                        "TRANSITION "
                                        + "id=\(id2) ")
                                })
                        else {
                            out.ok = false
                            out.note = "dest/TRANSITION "
                                + "行缺失，窗无从界定"
                            done(out)
                            return
                        }
                        let win = DiagLog.shared.today
                            .filter {
                                $0.ts > dest.ts
                                    && $0.ts <= trans.ts
                            }
                        let derived = win.filter {
                            $0.text.hasPrefix(
                                "APP home rows derived")
                        }
                        let coverReg = win.filter {
                            $0.text.hasPrefix(
                                "UITEST face image.item "
                                + "register instance=cover:")
                        }
                        out.assertions = [
                            UITestAssertion(
                                name: "window_no_rows_derived",
                                pass: derived.isEmpty,
                                expected: "0 in (dest, "
                                    + "transition]",
                                actual: "\(derived.count)"),
                            UITestAssertion(
                                name: "window_no_cover_register",
                                pass: coverReg.isEmpty,
                                expected: "0 in (dest, "
                                    + "transition]",
                                actual: "\(coverReg.count)"),
                        ]
                        out.ok = derived.isEmpty
                            && coverReg.isEmpty
                        done(out)
                    }
                }
            },
            closeEditorStep(label: "close editor"),
        ]
    }

    // ── snapshot_restore_drill（ops，整场两
    // 段 + 用户指令 + armRestore 武装，夹具，
    // 方案 §2.2/§8 风险 3）──
    // 建夹具 → 本景自取快照（专用 takeSnapshot
    // 强制新取，不走会话复用——A 态必须恰为本
    // 景夹具建成后的库态，会话复用会把 A 错指
    // 到更早的快照）→ 软删夹具变更（hash B 须
    // ≠ A）→ 恢复守卫（当前哈希须恰为 B，快照
    // 后除本景外有任何变更即拒跑——恢复是全
    // 库替换语义，间隙里用户的真实编辑会被一
    // 并回滚）→ backup_restore_snapshot 内部
    // 同路恢复（目标 id 由引擎内定，不接受桥
    // 传 snapshotId，防恢复面变成任意回滚入
    // 口；工具内恢复前强制再快照即回滚路）→
    // 断言回到 A 态（哈希/计数/夹具回列表三
    // 面）→ 清理在恢复后的库上执行（引擎收尾
    // 链）。证据 = 快照清单 vs 对账表 + 三段哈
    // 希（A/B/恢复后）。

    private static func snapshotRestoreDrillSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create fixture (empty "
                    + "template)") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: nil, suffix: "快照")
                else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId"] = id
                out.assertions = [
                    UITestAssertion(
                        name: "fixture_registered",
                        pass: ctx.fixtureGuard(id),
                        expected: "in fixture "
                            + "registry",
                        actual: id),
                ]
                out.ok = ctx.fixtureGuard(id)
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "take snapshot of fixture "
                    + "state (hash A)") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteSupport.shared
                    .takeSnapshot(
                        library: ctx.library,
                        reason:
                            "scenario:"
                            + "snapshot_restore_drill") {
                case .success(let snap):
                    ctx.snapshotId = snap
                    ctx.scratch["snapId"] = snap
                    let hashA = ctx.library
                        .libraryHash()
                    ctx.scratch["hashA"] = hashA
                    let record = BridgeWriteSupport
                        .shared.snapshotRecord(
                            id: snap)
                    ctx.detail["snapshotTarget"] = [
                        "snapshotId": snap,
                        "libraryHash": hashA,
                        "memoCount":
                            record?.memoCount
                                ?? NSNull(),
                        "manifestHash":
                            record?.preHash ?? "",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "snapshot_recorded",
                            pass: record != nil
                                && record?.preHash
                                    == hashA,
                            expected: hashA,
                            actual: record?.preHash
                                ?? "missing"),
                    ]
                    out.ok = record != nil
                        && record?.preHash == hashA
                case .failure(let e):
                    out.ok = false
                    out.note = "snapshot failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "mutate fixture (soft "
                    + "delete, hash B)") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let hashA = ctx.scratch["hashA"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteTools.softDelete(
                    ["memoId": id,
                     "idempotencyKey":
                        "scenario:\(ctx.runId)"
                        + ":mutate",
                     "expectedDocHash":
                        fixtureDocHash(ctx, id)],
                    library: ctx.library) {
                case .success:
                    let hashB = ctx.library
                        .libraryHash()
                    ctx.scratch["hashB"] = hashB
                    let pending = ctx.library
                        .pendingDeletions[id] != nil
                    ctx.detail["mutation"] = [
                        "libraryHash": hashB,
                        "pending": pending,
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "fixture_pending",
                            pass: pending,
                            expected: "in pending set",
                            actual: pending
                                ? "pending" : "missing"),
                        UITestAssertion(
                            name: "hash_b_differs_a",
                            pass: !hashB.isEmpty
                                && hashB != hashA,
                            expected: "!= A",
                            actual: hashB),
                    ]
                    out.ok = pending && hashB != hashA
                case .failure(let e):
                    out.ok = false
                    out.note = "softDelete (mutate) "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "restore guard: current "
                    + "hash is exactly B") { ctx, done in
                let hashB = ctx.scratch["hashB"]
                    as? String ?? ""
                let now = ctx.library.libraryHash()
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "no_external_change",
                        pass: now == hashB,
                        expected: hashB,
                        actual: now),
                ]
                out.ok = now == hashB
                if now != hashB {
                    ctx.conclusion["restoreGuard"] =
                        "blocked"
                    out.note = "快照后库有本景之外"
                        + "的变更，拒跑恢复（全库替"
                        + "换会一并回滚用户编辑）"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore snapshot + verify "
                    + "back to A") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let snap = ctx.scratch["snapId"]
                    as? String ?? ""
                let hashA = ctx.scratch["hashA"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeBackupTools
                    .restoreSnapshot(
                        ["snapshotId": snap,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":restore"],
                        library: ctx.library) {
                case .success(let p):
                    let postHash = p[
                        "postLibraryHash"]
                        as? String ?? ""
                    let back = ctx.library.memos
                        .contains { $0.id == id }
                    ctx.detail["restore"] = [
                        "postLibraryHash": postHash,
                        "memoCount":
                            p["memoCount"]
                                ?? NSNull(),
                        "expectedMemoCount":
                            p["expectedMemoCount"]
                                ?? NSNull(),
                        "preRestoreSnapshotId":
                            p["preRestoreSnapshotId"]
                                ?? "",
                        "hashA": hashA,
                        "hashB": ctx.scratch["hashB"]
                            ?? "",
                    ]
                    let postCount = (p["memoCount"]
                        as? NSNumber)?.intValue ?? -1
                    let expectCount = (p[
                        "expectedMemoCount"]
                        as? NSNumber)?.intValue ?? -2
                    out.assertions = [
                        UITestAssertion(
                            name: "hash_back_to_a",
                            pass: postHash == hashA,
                            expected: hashA,
                            actual: postHash),
                        UITestAssertion(
                            name: "fixture_back_in_list",
                            pass: back,
                            expected: "in memos",
                            actual: back
                                ? "present" : "missing"),
                        UITestAssertion(
                            name: "count_matches"
                                + "_manifest",
                            pass: postCount
                                == expectCount,
                            expected: "\(expectCount)",
                            actual: "\(postCount)"),
                    ]
                    out.ok = postHash == hashA && back
                case .failure(let e):
                    out.ok = false
                    out.note = "restore failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "compose conclusion"
            ) { ctx, done in
                ctx.conclusion = [
                    "verdict": "restore_verified",
                    "restoreGuard":
                        ctx.conclusion["restoreGuard"]
                            as? String ?? "passed",
                    "hashA": ctx.scratch["hashA"]
                        ?? "",
                    "hashB": ctx.scratch["hashB"]
                        ?? "",
                ]
                done(BridgeScenarioStepOutcome())
            },
        ]
    }

    // ── snapshot_pending_window_restore
    // （ops，整场两段 + 用户指令 + armRestore
    // 武装，夹具，快照线缺陷二回归格）──
    // 夹具软删入回收集 → **集非空时**铸快照
    // （清单哈希的铸造时点恰在待删集非空时——
    // 缺陷二的触发条件）→ 经回收漏斗显式定删
    // → 恢复守卫（当前哈希须恰等于清单哈希：
    // 规范域下铸时与定删后同值；旧全行域下铸
    // 时含标记行、定删后不含，守卫先红）→ 内
    // 部同路恢复 → 断言恢复成功且哈希/计数与
    // 清单同域一致、夹具不复活（它从未进
    // ZIP）。feat_recycle_bin 改判：旧链的
    // 「等窗口过期真删」腿改为显式定删（到期
    // 机制退役），守卫的同域判据意图不变；景
    // id 沿用旧名（注册表身份与武装门集合不
    // 迁改，名中 window 为沿革词）。

    private static func
        snapshotPendingWindowRestoreSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create fixture (empty "
                    + "template)") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: nil, suffix: "窗恢")
                else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId"] = id
                out.assertions = [
                    UITestAssertion(
                        name: "fixture_registered",
                        pass: ctx.fixtureGuard(id),
                        expected: "in fixture "
                            + "registry",
                        actual: id),
                ]
                out.ok = ctx.fixtureGuard(id)
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "soft delete fixture "
                    + "(enters recycle bin)"
            ) { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteTools.softDelete(
                    ["memoId": id,
                     "idempotencyKey":
                        "scenario:\(ctx.runId)"
                        + ":mutate",
                     "expectedDocHash":
                        fixtureDocHash(ctx, id)],
                    library: ctx.library) {
                case .success:
                    let pending = ctx.library
                        .pendingDeletions[id] != nil
                    out.assertions = [
                        UITestAssertion(
                            name: "fixture_pending",
                            pass: pending,
                            expected: "in pending set",
                            actual: pending
                                ? "pending" : "missing"),
                    ]
                    out.ok = pending
                case .failure(let e):
                    out.ok = false
                    out.note = "softDelete (mutate) "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "take snapshot with "
                    + "fixture in recycle bin") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteSupport.shared
                    .takeSnapshot(
                        library: ctx.library,
                        reason:
                            "scenario:"
                            + "snapshot_pending_"
                            + "window_restore") {
                case .success(let snap):
                    ctx.snapshotId = snap
                    ctx.scratch["snapId"] = snap
                    let record = BridgeWriteSupport
                        .shared.snapshotRecord(
                            id: snap)
                    ctx.scratch["manifestHash"] =
                        record?.preHash ?? ""
                    ctx.scratch["manifestCount"] =
                        record?.memoCount ?? -1
                    ctx.detail["snapshotTarget"] = [
                        "snapshotId": snap,
                        "manifestHash":
                            record?.preHash ?? "",
                        "manifestCount":
                            record?.memoCount
                                ?? NSNull(),
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "snapshot_recorded",
                            pass: record != nil,
                            expected: "manifest entry",
                            actual: record != nil
                                ? "recorded" : "missing"),
                    ]
                    out.ok = record != nil
                case .failure(let e):
                    out.ok = false
                    out.note = "snapshot failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "commit fixture via "
                    + "recycle funnel") { ctx, done in
                // 改判（feat_recycle_bin）：旧腿
                // 等窗口过期真删；两态模型无到
                // 期，定删经回收漏斗显式提交，
                // 其后哈希守卫的同域判据不变。
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                ctx.library.commitPendingDeletion(
                    id: id)
                let gone = ctx.library
                    .pendingDeletions[id] == nil
                    && fixtureItem(ctx, id) == nil
                out.assertions = [
                    UITestAssertion(
                        name: "truly_deleted"
                            + "_after_commit",
                        pass: gone,
                        expected: "absent "
                            + "everywhere",
                        actual: gone
                            ? "absent"
                            : "still present"),
                ]
                out.ok = gone
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "restore guard: current "
                    + "hash equals manifest hash"
            ) { ctx, done in
                let manifestHash =
                    ctx.scratch["manifestHash"]
                        as? String ?? ""
                let now = ctx.library.libraryHash()
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "hash_stable_across"
                            + "_commit",
                        pass: now == manifestHash,
                        expected: manifestHash,
                        actual: now),
                ]
                out.ok = now == manifestHash
                if now != manifestHash {
                    ctx.conclusion["restoreGuard"] =
                        "blocked"
                    out.note = "定删前后哈希不同"
                        + "域（清单哈希与活库哈希口"
                        + "径不一致），拒跑恢复"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore snapshot + verify "
                    + "same domain") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let snap = ctx.scratch["snapId"]
                    as? String ?? ""
                let manifestHash =
                    ctx.scratch["manifestHash"]
                        as? String ?? ""
                let manifestCount =
                    ctx.scratch["manifestCount"]
                        as? Int ?? -1
                var out = BridgeScenarioStepOutcome()
                switch BridgeBackupTools
                    .restoreSnapshot(
                        ["snapshotId": snap,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":restore"],
                        library: ctx.library) {
                case .success(let p):
                    let postHash = p[
                        "postLibraryHash"]
                        as? String ?? ""
                    let postCount = (p["memoCount"]
                        as? NSNumber)?.intValue ?? -2
                    let back = fixtureItem(ctx, id)
                        != nil
                    ctx.detail["restore"] = [
                        "postLibraryHash": postHash,
                        "memoCount": postCount,
                        "manifestHash": manifestHash,
                        "manifestCount":
                            manifestCount,
                        "preRestoreSnapshotId":
                            p["preRestoreSnapshotId"]
                                ?? "",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "hash_matches"
                                + "_manifest",
                            pass: postHash
                                == manifestHash,
                            expected: manifestHash,
                            actual: postHash),
                        UITestAssertion(
                            name: "count_matches"
                                + "_manifest",
                            pass: postCount
                                == manifestCount,
                            expected:
                                "\(manifestCount)",
                            actual: "\(postCount)"),
                        UITestAssertion(
                            name: "fixture_stays"
                                + "_deleted",
                            pass: !back,
                            expected: "absent "
                                + "everywhere",
                            actual: back
                                ? "present" : "absent"),
                    ]
                    out.ok = postHash == manifestHash
                        && postCount == manifestCount
                        && !back
                case .failure(let e):
                    out.ok = false
                    out.note = "restore failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "compose conclusion"
            ) { ctx, done in
                ctx.conclusion = [
                    "verdict":
                        "pending_window_restore"
                        + "_verified",
                    "restoreGuard":
                        ctx.conclusion["restoreGuard"]
                            as? String ?? "passed",
                    "manifestHash":
                        ctx.scratch["manifestHash"]
                        ?? "",
                ]
                done(BridgeScenarioStepOutcome())
            },
        ]
    }

    // ── snapshot_deleted_rows_restore
    // （ops，整场两段 + 用户指令 + armRestore
    // 武装，夹具，fix_snapshot_zip_domain 的运
    // 行腿 / 矩阵 DAT-07）──
    // 三夹具分三态：存活对照 / 软删留回收集 /
    // 软删后经回收漏斗显式定删——两删态齐备后
    // 铸快照，先做四方对账（zip 实测条目数 ≡
    // 清单计数 ≡ 当前活篇数：0.9.67 桥自办
    // drill 步 5 的红恰在此面——清单计数旧出
    // 应用镜像、与 zip 的 DB 面分叉），再内部
    // 同路恢复，断言已删两态均不复活（全集回
    // 读无行）、存活夹具仍在、哈希/计数与清单
    // 逐值一致。feat_recycle_bin 改判：hard
    // 夹具旧经「等窗口过期真删」入真删态，到
    // 期机制退役后改显式定删，三态与四方对账
    // 判据不变。

    private static func
        snapshotDeletedRowsRestoreSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create three fixtures "
                    + "(keep / soft / hard)"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let keep = createFixture(
                        ctx, kind: nil, suffix: "存活"),
                      let soft = createFixture(
                        ctx, kind: nil, suffix: "软删"),
                      let hard = createFixture(
                        ctx, kind: nil, suffix: "真删")
                else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["keepId"] = keep
                ctx.scratch["softId"] = soft
                ctx.scratch["hardId"] = hard
                let allIn = ctx.fixtureGuard(keep)
                    && ctx.fixtureGuard(soft)
                    && ctx.fixtureGuard(hard)
                out.assertions = [
                    UITestAssertion(
                        name: "fixtures_registered",
                        pass: allIn,
                        expected: "all in fixture "
                            + "registry",
                        actual: allIn
                            ? "registered" : "missing"),
                ]
                out.ok = allIn
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "soft delete hard fixture "
                    + "(explicit commit next)"
            ) { ctx, done in
                let id = ctx.scratch["hardId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteTools.softDelete(
                    ["memoId": id,
                     "idempotencyKey":
                        "scenario:\(ctx.runId)"
                        + ":mutateHard",
                     "expectedDocHash":
                        fixtureDocHash(ctx, id)],
                    library: ctx.library) {
                case .success:
                    let pending = ctx.library
                        .pendingDeletions[id] != nil
                    out.assertions = [
                        UITestAssertion(
                            name: "hard_fixture"
                                + "_pending",
                            pass: pending,
                            expected: "in pending set",
                            actual: pending
                                ? "pending" : "missing"),
                    ]
                    out.ok = pending
                case .failure(let e):
                    out.ok = false
                    out.note = "softDelete (hard) "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "hard fixture truly "
                    + "deleted via recycle funnel"
            ) { ctx, done in
                // 改判（feat_recycle_bin）：旧腿
                // 等窗口过期真删；现经回收漏斗显
                // 式定删，三态构造意图不变。
                let id = ctx.scratch["hardId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                ctx.library.commitPendingDeletion(
                    id: id)
                let gone = ctx.library
                    .pendingDeletions[id] == nil
                    && fixtureItem(ctx, id) == nil
                out.assertions = [
                    UITestAssertion(
                        name: "hard_deleted"
                            + "_after_commit",
                        pass: gone,
                        expected: "absent "
                            + "everywhere",
                        actual: gone
                            ? "absent"
                            : "still present"),
                ]
                out.ok = gone
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "soft delete soft fixture "
                    + "(stays in recycle bin)"
            ) { ctx, done in
                let id = ctx.scratch["softId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteTools.softDelete(
                    ["memoId": id,
                     "idempotencyKey":
                        "scenario:\(ctx.runId)"
                        + ":mutateSoft",
                     "expectedDocHash":
                        fixtureDocHash(ctx, id)],
                    library: ctx.library) {
                case .success:
                    let pending = ctx.library
                        .pendingDeletions[id] != nil
                    out.assertions = [
                        UITestAssertion(
                            name: "soft_fixture"
                                + "_pending",
                            pass: pending,
                            expected: "in pending set",
                            actual: pending
                                ? "pending" : "missing"),
                    ]
                    out.ok = pending
                case .failure(let e):
                    out.ok = false
                    out.note = "softDelete (soft) "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "take snapshot + four-way "
                    + "count check") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                switch BridgeWriteSupport.shared
                    .takeSnapshot(
                        library: ctx.library,
                        reason:
                            "scenario:"
                            + "snapshot_deleted_"
                            + "rows_restore") {
                case .success(let snap):
                    ctx.snapshotId = snap
                    ctx.scratch["snapId"] = snap
                    let record = BridgeWriteSupport
                        .shared.snapshotRecord(
                            id: snap)
                    let zipCount = BridgeWriteSupport
                        .shared.snapshotZipMemoCount(
                            library: ctx.library,
                            id: snap) ?? -1
                    let activeCount = BridgeReadTools
                        .allMemos(ctx.library)
                        .filter {
                            $0.deletedAtMs == nil
                        }.count
                    let manifestCount =
                        record?.memoCount ?? -2
                    ctx.scratch["manifestHash"] =
                        record?.preHash ?? ""
                    ctx.scratch["manifestCount"] =
                        manifestCount
                    ctx.detail["snapshotTarget"] = [
                        "snapshotId": snap,
                        "manifestHash":
                            record?.preHash ?? "",
                        "manifestCount":
                            record?.memoCount
                                ?? NSNull(),
                        "zipCount": zipCount,
                        "activeCount": activeCount,
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "snapshot_recorded",
                            pass: record != nil,
                            expected: "manifest entry",
                            actual: record != nil
                                ? "recorded"
                                : "missing"),
                        UITestAssertion(
                            name: "zip_count_matches"
                                + "_manifest",
                            pass: zipCount
                                == manifestCount,
                            expected:
                                "\(manifestCount)",
                            actual: "\(zipCount)"),
                        UITestAssertion(
                            name: "active_count"
                                + "_matches_manifest",
                            pass: activeCount
                                == manifestCount,
                            expected:
                                "\(manifestCount)",
                            actual: "\(activeCount)"),
                    ]
                    out.ok = record != nil
                        && zipCount == manifestCount
                        && activeCount == manifestCount
                case .failure(let e):
                    out.ok = false
                    out.note = "snapshot failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "restore guard: current "
                    + "hash equals manifest hash"
            ) { ctx, done in
                let manifestHash =
                    ctx.scratch["manifestHash"]
                        as? String ?? ""
                let now = ctx.library.libraryHash()
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "no_external_change",
                        pass: now == manifestHash,
                        expected: manifestHash,
                        actual: now),
                ]
                out.ok = now == manifestHash
                if now != manifestHash {
                    ctx.conclusion["restoreGuard"] =
                        "blocked"
                    out.note = "快照后库有本景之外"
                        + "的变更，拒跑恢复（全库替"
                        + "换会一并回滚用户编辑）"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "restore snapshot + verify "
                    + "no revival") { ctx, done in
                let keep = ctx.scratch["keepId"]
                    as? String ?? ""
                let soft = ctx.scratch["softId"]
                    as? String ?? ""
                let hard = ctx.scratch["hardId"]
                    as? String ?? ""
                let snap = ctx.scratch["snapId"]
                    as? String ?? ""
                let manifestHash =
                    ctx.scratch["manifestHash"]
                        as? String ?? ""
                let manifestCount =
                    ctx.scratch["manifestCount"]
                        as? Int ?? -1
                var out = BridgeScenarioStepOutcome()
                switch BridgeBackupTools
                    .restoreSnapshot(
                        ["snapshotId": snap,
                         "idempotencyKey":
                            "scenario:\(ctx.runId)"
                            + ":restore"],
                        library: ctx.library) {
                case .success(let p):
                    let postHash = p[
                        "postLibraryHash"]
                        as? String ?? ""
                    let postCount = (p["memoCount"]
                        as? NSNumber)?.intValue ?? -2
                    let softBack = fixtureItem(
                        ctx, soft) != nil
                    let hardBack = fixtureItem(
                        ctx, hard) != nil
                    let keepBack = ctx.library.memos
                        .contains { $0.id == keep }
                    ctx.detail["restore"] = [
                        "postLibraryHash": postHash,
                        "memoCount": postCount,
                        "manifestHash": manifestHash,
                        "manifestCount":
                            manifestCount,
                        "preRestoreSnapshotId":
                            p["preRestoreSnapshotId"]
                                ?? "",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "hash_matches"
                                + "_manifest",
                            pass: postHash
                                == manifestHash,
                            expected: manifestHash,
                            actual: postHash),
                        UITestAssertion(
                            name: "count_matches"
                                + "_manifest",
                            pass: postCount
                                == manifestCount,
                            expected:
                                "\(manifestCount)",
                            actual: "\(postCount)"),
                        UITestAssertion(
                            name: "soft_deleted"
                                + "_not_revived",
                            pass: !softBack,
                            expected: "absent "
                                + "everywhere",
                            actual: softBack
                                ? "present" : "absent"),
                        UITestAssertion(
                            name: "hard_deleted"
                                + "_not_revived",
                            pass: !hardBack,
                            expected: "absent "
                                + "everywhere",
                            actual: hardBack
                                ? "present" : "absent"),
                        UITestAssertion(
                            name: "keep_fixture"
                                + "_present",
                            pass: keepBack,
                            expected: "in memos",
                            actual: keepBack
                                ? "present" : "missing"),
                    ]
                    out.ok = postHash == manifestHash
                        && postCount == manifestCount
                        && !softBack && !hardBack
                        && keepBack
                case .failure(let e):
                    out.ok = false
                    out.note = "restore failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "compose conclusion"
            ) { ctx, done in
                ctx.conclusion = [
                    "verdict":
                        "deleted_rows_restore"
                        + "_verified",
                    "restoreGuard":
                        ctx.conclusion["restoreGuard"]
                            as? String ?? "passed",
                    "manifestHash":
                        ctx.scratch["manifestHash"]
                            ?? "",
                ]
                done(BridgeScenarioStepOutcome())
            },
        ]
    }

    // ── safe_mode_drill（ops，跨模式，M3c）──
    // A 段（正常会话）：经 rescue_arm_safe_mode
    // 内部同路布防（场级两段令牌已在受理层验
    // 足，内部步不重复取令牌——方案 §5.2 场级
    // 继承）→ 验标记在位 → 挂起。安全模式内自
    // 检腿是助手侧编排（方案 §3.2 例外二，引擎
    // 在安全模式不执行），journal 只记挂起态；
    // 助手以受限集工具逐个回读后调 rescue_try_
    // normal_start 回正常模式。B 段（模式翻转
    // 或下次正常启动后续跑）：回读布防审计
    // （消费恰一次的留痕）+ RESCUE 留痕行 +
    // 哨兵 lastRescueAction 关单。

    private static func safeModeDrillMainSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "arm safe mode (internal "
                    + "rescue_arm_safe_mode)"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                switch BridgeOpsTools
                    .rescueArmSafeMode([
                        "reason": "safe_mode_drill "
                            + "run \(ctx.runId)",
                        "idempotencyKey":
                            "safedrill-\(ctx.runId)",
                    ]) {
                case .success(let p):
                    let cid = p["commandId"]
                        as? String ?? ""
                    ctx.detail["phaseA"] = [
                        "armCommandId": cid,
                        "armedAtMs":
                            p["armedAtMs"]
                                ?? NSNull(),
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "arm_armed",
                            pass: (p["armed"]
                                as? Bool) == true
                                && !cid.isEmpty,
                            expected: "armed + id",
                            actual: cid),
                    ]
                    out.ok = (p["armed"] as? Bool)
                        == true && !cid.isEmpty
                case .failure(let e):
                    out.ok = false
                    out.note = "arm failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "arm marker pending"
            ) { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let cid = phaseA["armCommandId"]
                    as? String ?? ""
                let pending = BridgeSafeModeArmStore
                    .load()
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "marker_matches_arm",
                        pass: pending?.commandId
                            == cid && !cid.isEmpty,
                        expected: cid,
                        actual: pending?.commandId
                            ?? "none"),
                ]
                out.ok = pending?.commandId == cid
                    && !cid.isEmpty
                done(out)
            },
            BridgeScenarioStep(
                kind: "suspend",
                label: "suspend for manual reopen "
                    + "into safe mode"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                out.suspend = true
                out.note = "布防已落：请用户手动重"
                    + "开 App 进安全模式；安全模式"
                    + "内自检腿由助手以受限集工具编"
                    + "排，其后 rescue_try_normal_"
                    + "start 回正常模式触发续跑"
                done(out)
            },
        ]
    }

    private static func safeModeDrillResumeSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "verify arm consumption "
                    + "audit") { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let cid = phaseA["armCommandId"]
                    as? String ?? ""
                let audit = BridgeSafeModeArmStore
                    .loadAudit()
                let pending = BridgeSafeModeArmStore
                    .load()
                var armInfo: [String: Any] = [
                    "commandId": cid,
                    "consumed": audit != nil,
                    "markerGone": pending == nil,
                ]
                if let audit {
                    armInfo["applied"] =
                        audit.applied
                }
                ctx.measurements["arm"] = armInfo
                ctx.detail["rescueLines"] =
                    DiagLog.shared.today
                        .filter {
                            $0.text.hasPrefix(
                                "RESCUE ")
                        }
                        .suffix(20).map { $0.line }
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "audit_matches_arm",
                        pass: audit != nil
                            && audit?.commandId
                                == cid
                            && !cid.isEmpty,
                        expected: cid,
                        actual: audit?.commandId
                            ?? "none"),
                    UITestAssertion(
                        name: "marker_consumed",
                        pass: pending == nil,
                        expected: "marker gone",
                        actual: pending == nil
                            ? "gone" : "pending"),
                ]
                out.ok = audit != nil
                    && audit?.commandId == cid
                    && !cid.isEmpty
                    && pending == nil
                if !out.ok {
                    out.note = "布防消费留痕与本景布"
                        + "防不一致（见 measurements"
                        + ".arm）"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "back in normal mode + "
                    + "normal-retry recorded"
            ) { ctx, done in
                let sentinel = LaunchSentinelStore
                    .load()
                ctx.measurements["resume"] = [
                    "bootIsSafe":
                        ctx.library.bootIsSafe,
                    "lastRescueAction":
                        sentinel.lastRescueAction,
                    "armApplied":
                        (ctx.measurements["arm"]
                            as? [String: Any])?[
                                "applied"]
                            ?? NSNull(),
                ]
                // 定源与否如实入结论：布防被
                // streak/OPS 抢先定源时 applied
                // =false，消费链仍 proven、定源
                // 归因降为 partial（不冒充）。
                let applied = (ctx.measurements[
                    "arm"] as? [String: Any])?[
                        "applied"] as? Bool
                ctx.conclusion = [
                    "chain": "proven",
                    "sourcedByBridgeArm":
                        applied ?? false,
                    "verdict": applied == true
                        ? "drill_complete"
                        : "drill_complete_partial"
                            + "_source",
                ]
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "boot_normal",
                        pass: !ctx.library.bootIsSafe,
                        expected: "normal",
                        actual: ctx.library.bootIsSafe
                            ? "safe" : "normal"),
                    UITestAssertion(
                        name: "normal_retry_recorded",
                        pass: sentinel
                            .lastRescueAction
                            == "normal-retry",
                        expected: "normal-retry",
                        actual: sentinel
                            .lastRescueAction),
                ]
                out.ok = !ctx.library.bootIsSafe
                    && sentinel.lastRescueAction
                        == "normal-retry"
                done(out)
            },
        ]
    }

    // ── ops_command_drill（ops，M3c）──
    // 预检→签发→状态→（默认）撤销→失效确认，
    // 全程经运维命令工具的内部实现函数（场级
    // 两段在受理层，内部步不重复取令牌）。
    // awaitReopen=true：签发后挂起，用户重开
    // 后续跑验合并生效三件（bootApplied 含点
    // 名步 / LAUNCH bridgeOps= 行 / 消费计数
    // ≥1），再撤销关单。点名步缺省公式预热
    // （无消费点、零影响；受理层已验可 guard）。

    private static func opsCommandDrillStepName(
        _ ctx: BridgeScenarioContext) -> String {
        if let s = ctx.params["stepName"]
            as? String, !s.isEmpty {
            return s
        }
        let phaseA = ctx.detail["phaseA"]
            as? [String: Any] ?? [:]
        return phaseA["stepName"] as? String
            ?? OpsStep.mathPreheat
    }

    private static func opsCommandDrillMainSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "preview command"
            ) { ctx, done in
                let step = opsCommandDrillStepName(
                    ctx)
                var out = BridgeScenarioStepOutcome()
                switch BridgeOpsCommandTools
                    .preview([
                        "directive": [
                            "disableSteps": [step],
                            "forceSafeMode": false,
                        ],
                        "ttlMinutes": 60,
                    ]) {
                case .success(let p):
                    let newly = p[
                        "newlyDisabledSteps"]
                        as? [String] ?? []
                    ctx.detail["phaseA"] = [
                        "stepName": step,
                        "previewHash":
                            p["sha256"] as? String
                                ?? "",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "preview_valid",
                            pass: (p["valid"]
                                as? Bool) == true,
                            expected: "valid",
                            actual: (p["valid"]
                                as? Bool) == true
                                ? "valid"
                                : "invalid"),
                        UITestAssertion(
                            name: "preview_diff_names"
                                + "_step",
                            pass: newly
                                .contains(step),
                            expected: step,
                            actual: newly.joined(
                                separator: ",")),
                    ]
                    out.ok = (p["valid"] as? Bool)
                        == true
                        && newly.contains(step)
                case .failure(let e):
                    out.ok = false
                    out.note = "preview failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "issue command"
            ) { ctx, done in
                let step = opsCommandDrillStepName(
                    ctx)
                var out = BridgeScenarioStepOutcome()
                switch BridgeOpsCommandTools.issue(
                    [
                        "directive": [
                            "disableSteps": [step],
                            "forceSafeMode": false,
                        ],
                        "ttlMinutes": 60,
                        "idempotencyKey":
                            "opscmd-drill-"
                            + "\(ctx.runId)",
                    ],
                    pairingId: BridgeCoordinator
                        .shared.pairingId ?? "") {
                case .success(let p):
                    let cid = p["commandId"]
                        as? String ?? ""
                    var phaseA = ctx.detail[
                        "phaseA"]
                        as? [String: Any] ?? [:]
                    phaseA["commandId"] = cid
                    ctx.detail["phaseA"] = phaseA
                    out.assertions = [
                        UITestAssertion(
                            name: "issued_delivered",
                            pass: !cid.isEmpty
                                && (p[
                                    "deliveryState"]
                                    as? String)
                                    == "delivered",
                            expected: "delivered + id",
                            actual: cid),
                    ]
                    out.ok = !cid.isEmpty
                case .failure(let e):
                    out.ok = false
                    out.note = "issue failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "status shows active command"
            ) { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let cid = phaseA["commandId"]
                    as? String ?? ""
                let st = BridgeOpsCommandTools
                    .status(["commandId": cid])
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "status_active",
                        pass: (st["active"]
                            as? Bool) == true
                            && (st["found"]
                                as? String)
                                == "active",
                        expected: "active",
                        actual: (st["found"]
                            as? String) ?? "none"),
                ]
                out.ok = (st["active"] as? Bool)
                    == true
                    && (st["found"] as? String)
                        == "active"
                if (ctx.params["awaitReopen"]
                    as? Bool) == true {
                    out.suspend = true
                    out.note = "命令已签发：请用户"
                        + "重开 App，续跑验合并生效"
                        + "后撤销关单"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "revoke + confirm inactive"
            ) { ctx, done in
                // awaitReopen 路径已在上一步挂起，
                // 本步只在单会话路径被执行到。
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let cid = phaseA["commandId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeOpsCommandTools
                    .revoke(["commandId": cid]) {
                case .success:
                    let st = BridgeOpsCommandTools
                        .status(
                            ["commandId": cid])
                    ctx.conclusion = [
                        "verdict":
                            "drill_complete",
                        "foundAfterRevoke":
                            (st["found"]
                                as? String)
                                ?? "none",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "revoked_terminal",
                            pass: (st["found"]
                                as? String)
                                == "terminal"
                                && (st["active"]
                                    as? Bool)
                                    != true,
                            expected: "terminal",
                            actual: (st["found"]
                                as? String)
                                ?? "none"),
                    ]
                    out.ok = (st["found"]
                        as? String) == "terminal"
                case .failure(let e):
                    out.ok = false
                    out.note = "revoke failed: "
                        + e.code
                }
                done(out)
            },
        ]
    }

    private static func opsCommandDrillResumeSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "assert",
                label: "merged directive applied "
                    + "at launch") { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let cid = phaseA["commandId"]
                    as? String ?? ""
                let step = opsCommandDrillStepName(
                    ctx)
                let inBoot = ctx.library
                    .bootAppliedOps
                    .isDisabled(step)
                let launchLine = DiagLog.shared
                    .today.contains {
                        $0.text.hasPrefix(
                            "LAUNCH bridgeOps=")
                            && $0.text.contains(cid)
                    }
                let st = BridgeOpsCommandTools
                    .status(["commandId": cid])
                let cmdDict = (st["command"]
                    as? [String: Any]) ?? [:]
                let launches = cmdDict[
                    "appliedLaunches"] as? NSNumber
                var appliedInfo: [String: Any] = [
                    "inBootApplied": inBoot,
                    "launchLinePresent": launchLine,
                    "deliveryState":
                        cmdDict["deliveryState"]
                            as? String ?? "none",
                ]
                if let launches {
                    appliedInfo["appliedLaunches"]
                        = launches
                }
                ctx.measurements["applied"] =
                    appliedInfo
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "boot_applied_merged",
                        pass: inBoot,
                        expected: step + " disabled",
                        actual: inBoot
                            ? "disabled" : "absent"),
                    UITestAssertion(
                        name: "launch_bridgeops_line",
                        pass: launchLine,
                        expected:
                            "LAUNCH bridgeOps="
                            + cid,
                        actual: launchLine
                            ? "present" : "missing"),
                    UITestAssertion(
                        name: "applied_counted",
                        pass: (launches?.intValue
                            ?? 0) >= 1,
                        expected: ">=1",
                        actual: launches.map {
                            "\($0.intValue)"
                        } ?? "none"),
                ]
                out.ok = inBoot && launchLine
                    && (launches?.intValue ?? 0)
                        >= 1
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "revoke after reopen + "
                    + "confirm inactive"
            ) { ctx, done in
                let phaseA = ctx.detail["phaseA"]
                    as? [String: Any] ?? [:]
                let cid = phaseA["commandId"]
                    as? String ?? ""
                var out = BridgeScenarioStepOutcome()
                switch BridgeOpsCommandTools
                    .revoke(["commandId": cid]) {
                case .success:
                    let st = BridgeOpsCommandTools
                        .status(
                            ["commandId": cid])
                    ctx.conclusion = [
                        "verdict":
                            "drill_complete",
                        "foundAfterRevoke":
                            (st["found"]
                                as? String)
                                ?? "none",
                    ]
                    out.assertions = [
                        UITestAssertion(
                            name: "revoked_terminal",
                            pass: (st["found"]
                                as? String)
                                == "terminal",
                            expected: "terminal",
                            actual: (st["found"]
                                as? String)
                                ?? "none"),
                    ]
                    out.ok = (st["found"]
                        as? String) == "terminal"
                case .failure(let e):
                    out.ok = false
                    out.note = "revoke failed: "
                        + e.code
                }
                done(out)
            },
        ]
    }

    // ── cache_clear_drill（ops，单会话，M3c
    // 条件项转正）──
    // 经 rescue_clear_caches 的内部实现函数同
    // 路清理（场级两段在受理层）；断言三件：
    // 清后字节不增、动作留痕同名、数据面零触
    // 碰（libraryHash 由引擎卫生对账兜底）。

    private static func cacheClearDrillSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "callInternal",
                label: "clear caches (internal "
                    + "rescue_clear_caches)"
            ) { ctx, done in
                let p = BridgeOpsTools
                    .rescueClearCaches()
                let before = (p["beforeBytes"]
                    as? NSNumber)?.int64Value ?? -1
                let after = (p["afterBytes"]
                    as? NSNumber)?.int64Value ?? -1
                ctx.measurements["cache"] = [
                    "beforeBytes": before,
                    "afterBytes": after,
                    "freedBytes":
                        (p["freedBytes"]
                            as? NSNumber)?
                            .int64Value ?? 0,
                ]
                let sentinel = LaunchSentinelStore
                    .load()
                ctx.conclusion = [
                    "verdict": "drill_complete",
                    "lastRescueAction":
                        sentinel.lastRescueAction,
                ]
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "cleared_flag",
                        pass: (p["cleared"]
                            as? Bool) == true,
                        expected: "true",
                        actual: (p["cleared"]
                            as? Bool) == true
                            ? "true" : "false"),
                    UITestAssertion(
                        name: "after_not_greater",
                        pass: before >= 0
                            && after >= 0
                            && after <= before,
                        expected: "after <= before",
                        actual: "\(after) <= "
                            + "\(before)"),
                    UITestAssertion(
                        name: "action_recorded",
                        pass: sentinel
                            .lastRescueAction
                            == "cache-clear",
                        expected: "cache-clear",
                        actual: sentinel
                            .lastRescueAction),
                ]
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
        ]
    }

    // ── 首页滚动性能量测景（fix_home_scroll_
    // perf）──
    // 步序与口径见注册表 summary。量测分级：
    // 帧指标 = 程序化驱动口径 proven（输入面与
    // 真手指不同、帧构成同路）；冷启 = parse 段
    // 实测 + LAUNCH 行（种子档真冷启须夹具驻留
    // 重启、本景收尾清理与之互斥，列报告协议）。

    private static func perfCount(
        _ ctx: BridgeScenarioContext) -> Int {
        let n = (ctx.params["count"]
            as? NSNumber)?.intValue ?? 0
        return min(max(n, 0), 1500)
    }

    private static func homeScrollPerfSteps()
        -> [BridgeScenarioStep] {
        [
            BridgeScenarioStep(
                kind: "invokeService",
                label: "snapshot (seed tiers) + "
                    + "baseline") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let count = perfCount(ctx)
                ctx.measurements["tierCount"] =
                    count
                ctx.measurements["baseCount"] =
                    ctx.library.memos.count
                ctx.scratch["baseCount"] =
                    ctx.library.memos.count
                ctx.measurements[
                    "footprintStartMB"] =
                    HomePerfMemory.footprintMB()
                // 当次启动的真冷启行（LAUNCH
                // 前缀，全日环回读、非本景窗口）。
                ctx.measurements["launchLines"] =
                    DiagLog.shared.today
                        .filter {
                            $0.text.hasPrefix("LAUNCH")
                        }
                        .map { $0.text }
                guard count > 0 else {
                    out.note = "count=0: current "
                        + "library only"
                    done(out)
                    return
                }
                switch BridgeWriteSupport.shared
                    .ensureSnapshot(
                        library: ctx.library,
                        args: ["idempotencyKey":
                            "scenario:\(ctx.runId)"],
                        reason:
                            "scenario:home_scroll_perf",
                        force: false) {
                case .success(let snap):
                    ctx.snapshotId = snap
                case .failure(let e):
                    out.ok = false
                    out.note = "snapshot failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "invokeService",
                label: "seed perf fixtures"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let count = perfCount(ctx)
                // 落定锚（fix_carryover_
                // adjudicate）：步 3 的 rows sync
                // 落定等待自本锚（播种动作起点 =
                // 本步起始）起读、不以步 3 自身的
                // 墙钟步窗为界——对账行是「呈现行
                // 集变化时才发」的事件行，播种的
                // 对账冲刷落点（步间跳/本步窗内）
                // 不定，锚在动作点两种落点都读得
                // 到（与 RA190 动作锚同式）。
                ctx.scratch["seedWindowStart"] =
                    ctx.stepStart
                        .timeIntervalSince1970
                guard count > 0 else {
                    out.note = "skipped (count=0)"
                    done(out)
                    return
                }
                let t0 = CFAbsoluteTimeGetCurrent()
                let seed = perfSeed(ctx, count: count)
                let ms = (CFAbsoluteTimeGetCurrent()
                    - t0) * 1000
                ctx.measurements["seedMs"] = ms
                ctx.measurements["seededCount"] =
                    ctx.fixtureIds.count
                // 瞬态口径（fix_scenario_
                // adjudicate）：此读紧贴快照组装 +
                // 种子渲染/编码 + 首页首轮重渲的
                // 峰值窗，phys_footprint 峰后不即
                // 释（0.9.89 真机 712.7 vs 基线
                // 79.1）——只作瞬态账，驻留判读以
                // 下一步落定后的 footprintAfter-
                // SettleMB 为准。
                ctx.measurements[
                    "footprintAfterSeedMB"] =
                    HomePerfMemory.footprintMB()
                out.ok = seed.ok
                out.note = seed.note
                out.assertions = [
                    UITestAssertion(
                        name: "seeded_all",
                        pass: ctx.fixtureIds.count
                            == count,
                        expected: "\(count)",
                        actual:
                            "\(ctx.fixtureIds.count)"),
                ]
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "full parse measure + "
                    + "first-frame settle"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                // 全量解析段实测：以镜像 raw 重
                // 组 FFI 同形 JSON → Library.
                // parse 计时（构成与 reload 的
                // 解析段逐字同路；FFI 读段以
                // LAUNCH reload 行另账）。
                let raws = BridgeReadTools
                    .allMemos(ctx.library)
                    .map { $0.raw }
                let wrap: [String: Any] =
                    ["memos": raws]
                let json = BridgeJSON.stringify(
                    wrap) ?? ""
                let t0 = CFAbsoluteTimeGetCurrent()
                let parsed = Library.parse(json)
                let parseMs =
                    (CFAbsoluteTimeGetCurrent()
                        - t0) * 1000
                ctx.measurements["parseMs"] =
                    parseMs
                ctx.measurements["parseCount"] =
                    parsed.items.count
                ctx.measurements["libraryBytes"] =
                    json.utf8.count
                // 首帧落定代理：等播种动作的呈现
                // 对账行（rows sync）落定。等待口
                // 径改判（fix_carryover_
                // adjudicate）：对账行只在呈现行
                // 集变化时发出、本步自身不产生变
                // 化——旧形以本步墙钟窗为界等待，
                // 靠的是步 2 同步播种阻塞主线程后
                // 对账积压溢入本步窗口（0.9.89 实
                // 测 settle 103ms 即此积压）；SD
                // 两层增量把组装压到毫秒级后积压
                // 排空不再可靠，且 count=0 空转时
                // 无任何变化、旧形必假红（0.9.92
                // run 37ce7d94 实红：步 1/2 ms=0
                // 空转、无快照行、步窗内零对账
                // 行）。改锚在播种动作起点（步 2
                // 记 seedWindowStart）：自锚起的
                // 首行对账行即落定证据；count=0
                // 无播种动作、本格明示豁免（与步
                // 4 行程退化豁免同式），不空等。
                // firstFrameSettleMs 锚同步改为播
                // 种起点——量的是播种→对账落定全
                // 程，与旧口径意图一致、锚点前移
                // 至动作点。
                let count = perfCount(ctx)
                let seedAnchor = ctx.scratch[
                    "seedWindowStart"] as? Double
                let settleExempt = count == 0
                func syncLine() -> DiagEntry? {
                    guard let seedAnchor else {
                        return nil
                    }
                    return DiagLog.shared.today
                        .first(where: {
                            $0.ts >= seedAnchor
                                && $0.text.hasPrefix(
                                    "APP home rows sync")
                        })
                }
                ctx.poll(timeoutMs: 10000) {
                    settleExempt || syncLine() != nil
                } done: { settled in
                    if settled, !settleExempt,
                       let e = syncLine(),
                       let seedAnchor {
                        ctx.measurements[
                            "firstFrameSettleMs"] =
                            (e.ts - seedAnchor) * 1000
                    }
                    // 落定复读（fix_scenario_
                    // adjudicate）：rows sync 落定
                    // 后进程驻留面——与 footprint-
                    // StartMB（首页静息基线）同口径
                    // 可比；若此值仍远超基线，种子
                    // 驻留即真实占用、按缺陷另判，
                    // 不许以瞬态读数为据结案。
                    ctx.measurements[
                        "footprintAfterSettleMB"] =
                        HomePerfMemory.footprintMB()
                    out.assertions = [
                        UITestAssertion(
                            name: "parse_count_match",
                            pass: parsed.items.count
                                == raws.count,
                            expected: "\(raws.count)",
                            actual:
                                "\(parsed.items.count)"),
                        UITestAssertion(
                            name: "rows_sync_settled",
                            pass: settled,
                            expected: "rows sync line",
                            actual: settled
                                ? (settleExempt
                                    ? "exempt (count=0: "
                                        + "no seed "
                                        + "action)"
                                    : "seen")
                                : "timeout"),
                    ]
                    out.ok = settled
                        && parsed.items.count
                            == raws.count
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "programmatic scroll "
                    + "drive (fixed distance)"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let sv = perfHomeScrollView()
                else {
                    out.ok = false
                    out.note = "home scroll view "
                        + "not found"
                    done(out)
                    return
                }
                let maxY = max(0,
                    sv.contentSize.height
                        - sv.bounds.height
                        + sv.adjustedContentInset
                            .bottom)
                let startY = sv.contentOffset.y
                let downDist = min(6000,
                                   max(0, maxY - startY))
                ctx.measurements[
                    "contentHeightPt"] =
                    Double(sv.contentSize.height)
                ctx.measurements["driveDownPt"] =
                    Double(downDist)
                let driveT0 =
                    CFAbsoluteTimeGetCurrent()
                ScrollFrameMeter.shared
                    .beginForcedSession(
                        source: "drive")
                let driveDeadline = min(
                    ctx.deadline
                        .addingTimeInterval(-10),
                    Date().addingTimeInterval(40))
                perfDrive(sv, distance: downDist,
                          velocity: 900, direction: 1,
                          deadline: driveDeadline) {
                    perfDrive(sv, distance: downDist,
                              velocity: 900,
                              direction: -1,
                              deadline: driveDeadline) {
                        let snap = ScrollFrameMeter
                            .shared
                            .endForcedSession()
                        // 帧率口径（fix_scenario_
                        // adjudicate）：旧断言帧数
                        // >50 为档位盲常量——驱动
                        // 按 16ms 步进（900pt/s ≈
                        // 14.4pt/步），13 档内容高
                        // 1035pt 仅 275.7pt 行程、
                        // 双向 ≈40 步 ≈0.64s，满帧
                        // 亦只 ≈39 帧（0.9.89 真机
                        // 实测、帧账无长帧构成）；
                        // 改判「驱动窗内显示链跟上
                        // 驱动节拍」= 帧数/驱动时长
                        // ≥50fps，跨档恒等口径；行
                        // 程过短（<50pt）驱动退化、
                        // 本格按 note 豁免（与
                        // count=0 档 skipped 同式）。
                        let driveElapsed =
                            CFAbsoluteTimeGetCurrent()
                            - driveT0
                        let driveFps = driveElapsed > 0
                            ? Double(snap.frames)
                                / driveElapsed
                            : 0
                        ctx.measurements[
                            "driveElapsedMs"] =
                            driveElapsed * 1000
                        ctx.measurements["driveFps"] =
                            driveFps
                        ctx.measurements["frames"] =
                            snap.frames
                        ctx.measurements["gt16"] =
                            snap.gt16
                        ctx.measurements["gt33"] =
                            snap.gt33
                        ctx.measurements["maxMs"] =
                            snap.maxMs
                        ctx.measurements["p95Ms"] =
                            snap.p95Ms
                        ctx.measurements[
                            "peakWorkMs"] =
                            snap.peakWorkMs
                        for (k, v) in snap.buckets {
                            ctx.measurements[
                                "bucket_\(k)_ms"] =
                                v.totalMs
                            ctx.measurements[
                                "bucket_\(k)_n"] =
                                v.count
                            ctx.measurements[
                                "bucket_\(k)_max"] =
                                v.maxMs
                        }
                        // 状态栏 flip 序列账（跨
                        // 版 A/B 对账面：同场景同
                        // 夹具下优化前后逐行比
                        // 对 style 序列）。
                        let flips = ctx
                            .windowEntries()
                            .filter {
                                $0.text.hasPrefix(
                                    "STATUSBAR flip")
                            }
                        ctx.measurements["sbFlipSeq"] =
                            flips.map {
                                perfFlipToken($0.text)
                            }
                        ctx.measurements["sbFlipN"] =
                            flips.count
                        ctx.measurements[
                            "footprintAfterScrollMB"] =
                            HomePerfMemory
                                .footprintMB()
                        let driveDegenerate =
                            downDist < 50
                        if driveDegenerate {
                            out.note = "drive "
                                + "degenerate (downDist "
                                + "< 50pt): frames "
                                + "gate exempt"
                        }
                        let flowed = driveDegenerate
                            || (driveFps >= 50
                                && snap.frames >= 20)
                        out.assertions = [
                            UITestAssertion(
                                name: "frames_flowed",
                                pass: flowed,
                                expected: "drive fps "
                                    + ">= 50 (frames/"
                                    + "driveElapsed)",
                                actual:
                                    "frames="
                                    + "\(snap.frames) "
                                    + "fps="
                                    + String(format:
                                        "%.1f",
                                        driveFps)),
                        ]
                        out.ok = flowed
                        done(out)
                    }
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "search needles"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let lib = ctx.library
                var t0 = CFAbsoluteTimeGetCurrent()
                lib.search("松针泉")
                ctx.measurements["searchHitMs"] =
                    (CFAbsoluteTimeGetCurrent()
                        - t0) * 1000
                ctx.measurements["searchHitCount"] =
                    lib.searchHits?.count ?? -1
                t0 = CFAbsoluteTimeGetCurrent()
                lib.search("绝不存在的词组qxq")
                ctx.measurements["searchMissMs"] =
                    (CFAbsoluteTimeGetCurrent()
                        - t0) * 1000
                ctx.measurements[
                    "searchMissCount"] =
                    lib.searchHits?.count ?? -1
                t0 = CFAbsoluteTimeGetCurrent()
                lib.search("")
                ctx.measurements["searchClearMs"] =
                    (CFAbsoluteTimeGetCurrent()
                        - t0) * 1000
                out.assertions = [
                    UITestAssertion(
                        name: "search_restored",
                        pass: lib.searchHits == nil,
                        expected: "hits nil (cleared)",
                        actual: lib.searchHits == nil
                            ? "nil" : "set"),
                ]
                out.ok = lib.searchHits == nil
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "search index equivalence (D1)"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let lib = ctx.library
                // 等价电池（fix_scroll_arch_debt
                // D1）：候选验证路与保留的全扫真值
                // 源逐针比对——同针结果集逐 id 相
                // 等（Set 恒等）；未命中长针的候选
                // 验证数应为 0（旧全扫口径恒为全
                // 库篇数——增量/索引生效的活证）。
                let needles = ["松", "松针",
                               "松针泉",
                               "绝不存在的词组qxq",
                               "的", ""]
                var mismatches: [String] = []
                var candMiss = -1
                var candHit = -1
                for n in needles {
                    let viaIndex =
                        try? lib.computeSearchHits(query: n)
                    let viaFull = try? lib
                        .computeSearchHitsFullScan(query: n)
                    if viaIndex != viaFull {
                        mismatches.append(
                            n.isEmpty ? "<empty>" : n)
                    }
                    if n == "绝不存在的词组qxq" {
                        candMiss = lib.lastSearchPath
                            .candidates
                    }
                    if n == "松针泉" {
                        candHit = lib.lastSearchPath
                            .candidates
                    }
                }
                ctx.measurements["searchCandMiss"] =
                    candMiss
                ctx.measurements["searchCandHit"] =
                    candHit
                out.assertions = [
                    UITestAssertion(
                        name: "search_equiv_all_needles",
                        pass: mismatches.isEmpty,
                        expected: "0 mismatches",
                        actual: mismatches.joined(
                            separator: ",")),
                    UITestAssertion(
                        name: "search_miss_candidates_zero",
                        pass: candMiss == 0,
                        expected: "0",
                        actual: "\(candMiss)"),
                ]
                out.ok = mismatches.isEmpty
                    && candMiss == 0
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "incremental regroup (D2)"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let fixtureId =
                    ctx.fixtureIds.first,
                      let fixture = ctx.library.memos
                        .first(where: {
                            $0.id == fixtureId
                        }) else {
                    out.note = "skipped (no "
                        + "fixtures; count=0 tier)"
                    done(out)
                    return
                }
                let lib = ctx.library
                // 组装行解析：facts=H/M groups=R/T。
                func parseAssemble(_ text: String)
                    -> (miss: Int, reused: Int,
                        total: Int)? {
                    func pair(_ key: String)
                        -> (Int, Int)? {
                        guard let r = text.range(
                            of: key) else {
                            return nil
                        }
                        let tail = text[r.upperBound...]
                        let nums = tail
                            .split(separator: " ")
                            .first?
                            .split(separator: "/")
                        guard let nums, nums.count == 2,
                              let a = Int(nums[0]),
                              let b = Int(nums[1]) else {
                            return nil
                        }
                        return (a, b)
                    }
                    guard let f = pair("facts="),
                          let g = pair("groups=")
                    else { return nil }
                    return (f.1, g.0, g.1)
                }
                func assembleLines() -> [String] {
                    ctx.windowEntries()
                        .map { $0.text }
                        .filter {
                            $0.hasPrefix(
                                "HOME groups assemble")
                        }
                }
                // 段读法改判（fix_adjudicate_
                // 0994_cells 格三）：① 行归因锚
                // 动作——窗口是步级的（步首至今
                // 全量、步首全量组装行也在窗内），
                // 旧形以绝对计数 >=1/2/3 同步 +
                // .last 取行，计数可被步内既有行
                // 提前满足、段行归属靠时序偶合；
                // 现每段动作前记基线行数、等
                // count > 基线后取 .last。② 期
                // 望由动作后实测状态派生——种子
                // 模板 i%25 置顶、夹具首篇（i=
                // 0）开局即 pinned，旧形「夹具
                // 未置顶 + 掀向固定」的假设在任
                // 一种子档都不成立（count=0 时
                // 本步跳过、从未被验过）；0.9.94
                // 真机实证：两段计数与「反向掀」
                // （先取消置顶、再置顶）逐值吻
                // 合（pin tap 记行 + 组装行全
                // 窗对读，见裁定报告）。机制本
                // 意与掀向无关：persist 只刷新
                // 被掀篇一篇的 updatedAt，其事
                // 实被咨询 iff 掀后它在 rest——
                // 期望 miss = 掀后在 rest ? 1 :
                // 0；组重建只许发生在它离开的
                // 组与加入的组（reused >=
                // total-2）。
                func assembleCount() -> Int {
                    assembleLines().count
                }
                func fixtureInRest() -> Bool {
                    !(lib.memos.first(where: {
                        $0.id == fixtureId
                    })?.pinned ?? true)
                }
                func reuseInvariant(
                    _ p: (miss: Int, reused: Int,
                          total: Int)?
                ) -> Bool {
                    guard let p else { return false }
                    return p.total < 3
                        || p.reused >= p.total - 2
                }
                // 第一段：搜索改变成员集 → 组装；
                // 事实层应全命中（本景此前的组装已
                // 把全库事实备齐、其间无内容突变）。
                let base1 = assembleCount()
                lib.search("松针泉")
                ctx.poll(timeoutMs: 10000) {
                    assembleCount() > base1
                } done: { settled1 in
                    let line1 = assembleLines().last
                    let p1 = line1.flatMap(
                        parseAssemble)
                    // 第二段：单篇置顶切换（产品
                    // 路 persist，updatedAt 刷新）；
                    // 掀向由夹具当下状态定（种子
                    // 首篇开局 pinned、本段实为取
                    // 消置顶亦通）——期望 miss 按
                    // 掀后 rest 成员资格派生。
                    let base2 = assembleCount()
                    lib.togglePin(fixture)
                    ctx.poll(timeoutMs: 10000) {
                        assembleCount() > base2
                    } done: { settled2 in
                        let line2 = assembleLines()
                            .last
                        let p2 = line2.flatMap(
                            parseAssemble)
                        let miss2 = fixtureInRest()
                            ? 1 : 0
                        // 第三段：切回——掀后状态
                        // 与第二段恰反，期望 miss
                        // 同式派生（切回 rest 时被
                        // 掀篇带新 updatedAt 重入、
                        // 事实恰 1 未命中 = 增量粒
                        // 度单篇的活证）。
                        let base3 = assembleCount()
                        if let cur = lib.memos.first(
                            where: {
                                $0.id == fixtureId
                            }) {
                            lib.togglePin(cur)
                        }
                        ctx.poll(timeoutMs: 10000) {
                            assembleCount() > base3
                        } done: { settled3 in
                            let line3 = assembleLines()
                                .last
                            let p3 = line3.flatMap(
                                parseAssemble)
                            let miss3 = fixtureInRest()
                                ? 1 : 0
                            lib.search("")
                            out.assertions = [
                                UITestAssertion(
                                    name: "regroup_facts_warm_on_membership_change",
                                    pass: settled1
                                        && p1?.miss == 0,
                                    expected: "facts miss 0",
                                    actual: line1
                                        ?? "no line"),
                                UITestAssertion(
                                    name: "regroup_pin_out_reuses_groups",
                                    pass: settled2
                                        && p2?.miss == miss2
                                        && reuseInvariant(p2),
                                    expected: "facts miss "
                                        + "\(miss2) "
                                        + "(toggled memo "
                                        + "in rest: "
                                        + "\(miss2 == 1)), "
                                        + "built<=2",
                                    actual: line2
                                        ?? "no line"),
                                UITestAssertion(
                                    name: "regroup_pin_back_facts_miss_one",
                                    pass: settled3
                                        && p3?.miss == miss3
                                        && reuseInvariant(p3),
                                    expected: "facts miss "
                                        + "\(miss3) "
                                        + "(toggled memo "
                                        + "in rest: "
                                        + "\(miss3 == 1)), "
                                        + "built<=2",
                                    actual: line3
                                        ?? "no line"),
                            ]
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    }
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "staged reload equivalence (D3)"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                let lib = ctx.library
                // 真值源改判（fix_adjudicate_
                // 0993_cells 格三）：被测路径
                // reloadStaged 的输入是 storage
                // （listMemosJson），参考集必须同
                // 源——旧形以镜像派生集（allMemos
                // 的 raw 重组重 parse）为真值，镜
                // 像项 raw 与落盘静默分叉时参考集
                // 本身少数（0.9.93 装机实证：镜像
                // 口径可见 17、storage 口径 19，
                // 分阶路径逐 id 与 storage 等价、
                // 假红在参考集）。改经 Library.
                // storageParsedItems（与 reload
                // 同路）取真值；镜像口径与
                // storage 口径的差集降为量测（不
                // 入断言——分叉属镜像一致性问
                // 题、非本步被测面，留账供归因）。
                guard let stored =
                    lib.storageParsedItems() else {
                    out.ok = false
                    out.note = "storage truth "
                        + "unavailable (core closed "
                        + "or read failed)"
                    done(out)
                    return
                }
                let visibleTruth = stored
                    .filter { $0.deletedAtMs == nil }
                    .map(\.id)
                let firstTruth = Array(
                    stored.prefix(
                        Library.stagedFirstCount)
                        .filter {
                            $0.deletedAtMs == nil
                        }
                        .map(\.id))
                let mirrorVisible = Library.parse(
                    BridgeJSON.stringify(
                        ["memos": BridgeReadTools
                            .allMemos(lib)
                            .map { $0.raw }]) ?? "")
                    .items
                    .filter { $0.deletedAtMs == nil }
                    .map(\.id)
                let mirrorDiff = Set(mirrorVisible)
                    .symmetricDifference(
                        Set(visibleTruth))
                ctx.measurements[
                    "mirrorDivergenceCount"] =
                    mirrorDiff.count
                ctx.measurements[
                    "mirrorDivergenceIds"] =
                    mirrorDiff.sorted()
                var firstIds: [String] = []
                let started = lib
                    .reloadStagedFromBridge(
                        onFirst: {
                            firstIds = lib.memos
                                .map(\.id)
                        },
                        completion: {
                            let finalIds = lib.memos
                                .map(\.id)
                            let lines = ctx
                                .windowEntries()
                                .map { $0.text }
                            let hasFirst = lines
                                .contains {
                                    $0.hasPrefix(
                                        "LAUNCH staged first")
                                }
                            let hasRest = lines
                                .contains {
                                    $0.hasPrefix(
                                        "LAUNCH staged rest n=")
                                }
                            ctx.measurements[
                                "stagedFirstCount"] =
                                firstIds.count
                            // 差集身份留账（格三改
                            // 判）：旧形只记计数、红
                            // 时无从归因（17 vs 19
                            // 的 2 id 身份在证据包
                            // 里永久丢失）；现逐 id
                            // 记两向差集，再红可定
                            // 罪到具体篇与方向。
                            ctx.measurements[
                                "stagedFirstDiffIds"] =
                                Set(firstIds)
                                    .symmetricDifference(
                                        Set(firstTruth))
                                    .sorted()
                            ctx.measurements[
                                "stagedFinalDiffIds"] =
                                Set(finalIds)
                                    .symmetricDifference(
                                        Set(visibleTruth))
                                    .sorted()
                            out.assertions = [
                                UITestAssertion(
                                    name: "staged_first_is_parse_prefix",
                                    pass: firstIds
                                        == firstTruth,
                                    expected:
                                        "\(firstTruth.count) ids",
                                    actual:
                                        "\(firstIds.count) ids"),
                                UITestAssertion(
                                    name: "staged_final_equals_full_parse",
                                    pass: finalIds
                                        == visibleTruth,
                                    expected:
                                        "\(visibleTruth.count) ids",
                                    actual:
                                        "\(finalIds.count) ids"),
                                UITestAssertion(
                                    name: "staged_diag_lines",
                                    pass: hasFirst
                                        && hasRest,
                                    expected: "first+rest lines",
                                    actual:
                                        "first=\(hasFirst) rest=\(hasRest)"),
                            ]
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        })
                if !started {
                    out.ok = false
                    out.note = "staged reload "
                        + "unavailable (core closed)"
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "open fixture memo"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard !ctx.fixtureIds.isEmpty else {
                    out.note = "skipped (no "
                        + "fixtures; count=0 tier)"
                    done(out)
                    return
                }
                let id = ctx.fixtureIds[
                    ctx.fixtureIds.count / 2]
                ctx.scratch["perfOpenId"] = id
                let t0 = Date()
                BridgeEditorTools.open(
                    ["memoId": id],
                    library: ctx.library) { result in
                    switch result {
                    case .failure(let e):
                        out.ok = false
                        out.note = "open failed: "
                            + e.code
                        done(out)
                    case .success:
                        // 落定判据（AJ196 格二改判）：
                        // CREATE settle 只为刚新建的那
                        // 篇发（Library.createTrace 单
                        // 槽、EditorModel.init 按 id 认
                        // 领即清，普通打开零命中——设
                        // 计注释在位）；种子经 create()
                        // 连铸 count 篇后槽内只剩末篇
                        // 痕，本步开 count/2 篇在
                        // count>=3 时构造上永等不到该
                        // 行（0.9.95 run fea89a0c 步 9
                        // 超时定罪在此，非开篇慢）。
                        // 普通开篇的落定证据 = 转场宿主
                        // 的 TRANSITION kind=open 行
                        // （每会话转场收口恰一行）+ 在
                        // 席登记为本篇，两面同至才算
                        // 落定；openMs 仍以证据行 ts
                        // 对开篇起点量，全档口径不变。
                        func openLine() -> DiagEntry? {
                            ctx.windowEntries()
                                .first(where: {
                                    $0.text.hasPrefix(
                                        "TRANSITION id="
                                        + "\(id) ")
                                        && $0.text
                                            .contains(
                                                "kind=open")
                                })
                        }
                        ctx.poll(timeoutMs: 10000) {
                            openLine() != nil
                                && EditorSeatRegistry
                                    .shared
                                    .currentMemoId == id
                        } done: { settled in
                            if settled,
                               let e = openLine() {
                                ctx.measurements[
                                    "openMs"] =
                                    (e.ts - t0
                                        .timeIntervalSince1970)
                                    * 1000
                            }
                            let seatNow =
                                EditorSeatRegistry
                                    .shared
                                    .currentMemoId == id
                            let failActual: String
                            if settled {
                                failActual = "seen"
                            } else if seatNow {
                                failActual =
                                    "seat only "
                                    + "(no transition line)"
                            } else if openLine() != nil {
                                failActual =
                                    "transition only "
                                    + "(seat moved)"
                            } else {
                                failActual = "timeout"
                            }
                            out.assertions = [
                                UITestAssertion(
                                    name: "editor_settled",
                                    pass: settled,
                                    expected:
                                        "TRANSITION kind=open"
                                        + " + seat",
                                    actual: failActual),
                            ]
                            out.ok = settled
                            done(out)
                        }
                    }
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "close editor + final "
                    + "footprint") { ctx, done in
                var out = BridgeScenarioStepOutcome()
                ctx.measurements[
                    "footprintEndMB"] =
                    HomePerfMemory.footprintMB()
                ctx.conclusion = [
                    "verdict": "measured",
                    "tierCount": perfCount(ctx),
                ]
                guard ctx.scratch["perfOpenId"]
                    != nil else {
                    done(out)
                    return
                }
                BridgeNavigationChannel.shared
                    .requestClose { _ in
                        done(out)
                    }
            },
        ]
    }

    /// 种子（gcFixture 同路）：K 张真实 JPEG 共
    /// 享 fid（解码面真实、铸造成本有界）+ count
    /// 篇分布夹具。图片 fid 经新铸单点
    /// scenarioFidMint 只属本 run，收尾经定删
    /// 漏斗回收（卫生三分对账同其余写景）。
    private static func perfSeed(
        _ ctx: BridgeScenarioContext, count: Int
    ) -> (ok: Bool, note: String) {
        let lib = ctx.library
        let imageCount = count <= 100 ? 12 : 24
        let mint = scenarioFidMint()
        var fids: [String] = []
        let renderer = UIGraphicsImageRenderer(
            size: CGSize(width: 1200, height: 900))
        for k in 0..<imageCount {
            let hue = CGFloat(k) / CGFloat(imageCount)
            let img = renderer.image { c in
                UIColor(hue: hue, saturation: 0.55,
                        brightness: 0.75, alpha: 1)
                    .setFill()
                c.fill(CGRect(x: 0, y: 0,
                              width: 1200, height: 900))
                for i in 0..<8 {
                    for j in 0..<6 {
                        UIColor(hue: hue
                                + CGFloat(i + j) * 0.02,
                                saturation: 0.7,
                                brightness: 0.45
                                    + CGFloat((i * j) % 5)
                                        * 0.09,
                                alpha: 1).setFill()
                        c.fill(CGRect(
                            x: CGFloat(i) * 150 + 8,
                            y: CGFloat(j) * 150 + 8,
                            width: 134, height: 134))
                    }
                }
            }
            guard let data = img.jpegData(
                compressionQuality: 0.82) else {
                return (false, "jpeg encode failed")
            }
            let fid = mint + "-img\(k)"
            lib.putAttachment(fid, data,
                              name: "perf-\(k).jpg")
            fids.append(fid)
        }
        ctx.measurements["sharedImageFids"] =
            fids.count
        let bodyText = "山川湖海与城市灯火交替出现，"
            + "记录每一次出发和抵达时的心情变化，"
            + "把沿途的风、雨和晚霞都收进这一页里。"
        for i in 0..<count {
            let item = lib.create()
            guard lib.memos.contains(
                where: { $0.id == item.id }) else {
                return (false,
                        "create did not land at \(i)")
            }
            var m = item
            m.title = UITestFixture.titleMark
                + String(ctx.runId.prefix(4))
                + " 性能样本 \(i)"
            m.pinned = (i % 25 == 0)
            let daysAgo = Double(i) * 400.0
                / Double(max(count, 1))
            let created = Date()
                .addingTimeInterval(
                    -daysAgo * 86400
                        - Double(i % 3600))
            m.createdAt = Clock.iso(created)
            m.updatedAt = Clock.iso(
                created.addingTimeInterval(3600))
            var nodes: [[String: Any]] = []
            if (i % 100) < 45 {
                let fid = fids[i % fids.count]
                if i % 3 == 0 {
                    nodes.append(gcGalleryNode(
                        [fid,
                         fids[(i + 1) % fids.count]]))
                } else {
                    nodes.append(
                        gcNode("image", fid: fid))
                }
            }
            let paras = 1 + (i % 3)
            for p in 0..<paras {
                var text = "性能样本正文 \(i)-\(p) "
                    + bodyText + bodyText
                if i % 10 == 0 && p == 0 {
                    text += " 松针泉"
                }
                if p == 0 && i % 5 == 0 {
                    text += " #性能 #样本"
                }
                nodes.append([
                    "id": "b-perf-" + UUID()
                        .uuidString.prefix(8)
                        .lowercased(),
                    "type": "paragraph",
                    "children": [["text": text]],
                ] as [String: Any])
            }
            m.blocks = nodes.map {
                BlockState(node: $0)
            }
            lib.persist(m)
            UITestFixture.register(item.id)
            ctx.fixtureIds.append(item.id)
        }
        return (true, "seeded \(count)")
    }

    /// 首页承载滚动视图（HomeScrollProbe.
    /// findScroll 同法：窗内面积最大且内容可滚
    /// 的 UIScrollView）。
    private static func perfHomeScrollView()
        -> UIScrollView? {
        let windows = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
        guard let root = windows
            .first(where: { $0.isKeyWindow })?
            .rootViewController?.view
            ?? windows.first?
                .rootViewController?.view
        else { return nil }
        var best: UIScrollView?
        var bestArea: CGFloat = 0
        func walk(_ v: UIView) {
            if let sv = v as? UIScrollView,
               sv.contentSize.height
                > sv.bounds.height * 1.2 {
                let area = sv.bounds.width
                    * sv.bounds.height
                if area > bestArea {
                    bestArea = area
                    best = sv
                }
            }
            v.subviews.forEach(walk)
        }
        walk(root)
        return best
    }

    /// 定距定速驱动：16ms 一拍推进 contentOffset
    /// （经承载视图 KVO 真值路径送达，与手指滚动
    /// 同送达面、输入面不同）。
    private static func perfDrive(
        _ sv: UIScrollView, distance: CGFloat,
        velocity: CGFloat, direction: CGFloat,
        deadline: Date,
        done: @escaping () -> Void) {
        var remaining = distance
        func step() {
            if remaining <= 0 || Date() > deadline {
                done()
                return
            }
            let adv = min(remaining, velocity * 0.016)
            let maxY = max(0,
                sv.contentSize.height
                    - sv.bounds.height
                    + sv.adjustedContentInset.bottom)
            let minY = -sv.adjustedContentInset.top
            var y = sv.contentOffset.y
                + direction * adv
            y = min(max(y, minY), maxY)
            sv.contentOffset = CGPoint(
                x: sv.contentOffset.x, y: y)
            remaining -= adv
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.016) { step() }
        }
        step()
    }

    /// flip 行对账令牌：surface + style + lum
    /// 分桶（0.05）——跨版 A/B 时逐枚比对，翻转
    /// 判定与时机不变的账面证据。
    private static func perfFlipToken(
        _ line: String) -> String {
        func field(_ key: String) -> String {
            guard let r = line.range(of: key)
            else { return "?" }
            let rest = line[r.upperBound...]
            return String(rest.prefix(
                while: { $0 != " " }))
        }
        let lum = Double(field("lum=")) ?? -1
        let bucket = lum < 0 ? "?"
            : String(format: "%.1f",
                     (lum * 20).rounded() / 20)
        return field("surface=")
            + "/" + field("style=")
            + "/lum" + bucket
    }
}

// ── DRAG 链归组解析（drag_trace_review 本体）──
// 事件分类与尝试（attempt）切分：press target
// 开新尝试，尝试内收 press state/pickup/
// converge/menu/drop/cancel；完整性 = 有 pickup
// 且有终局（drop 或 cancel），缺环逐项点名。
// press reject/disarmed/norow 是「按压未达目
// 标」的独立结局，不入尝试、只入汇总计数。

enum BridgeDragTraceParser {

    /// DRAG 行收集（景与 metrics_drag_trace 工
    /// 具共用单一来源，矩阵 §5/§4.13）：今日
    /// Diag 中 DRAG 前缀行，按 sinceTs（毫秒，
    /// 含界）与 blockId（行内 id= 匹配）过滤；
    /// limit 不在此钳（回行上限由消费方按各自
    /// 口径取，parse 吃全集保归组完整）。
    static func collect(
        _ params: [String: Any]) -> [DiagEntry] {
        DiagLog.shared.loadIfNeeded()
        var entries = DiagLog.shared.today
            .filter {
                $0.text.hasPrefix("DRAG ")
            }
        if let since = (params["sinceTs"]
            as? NSNumber)?.doubleValue {
            entries = entries.filter {
                $0.ts * 1000 >= since
            }
        }
        if let bid = params["blockId"] as? String {
            entries = entries.filter {
                $0.text.contains("id=\(bid)")
            }
        }
        return entries
    }

    struct Parsed {
        var attempts: [[String: Any]] = []
        var summary: [String: Any] = [:]
        var conclusion: [String: Any] = [:]
    }

    private static func kind(
        of text: String) -> String {
        switch true {
        case text.hasPrefix("DRAG engine attached"):
            return "attached"
        case text.hasPrefix("DRAG press target"):
            return "press_target"
        case text.hasPrefix("DRAG press reject"):
            return "press_reject"
        case text.hasPrefix("DRAG press disarmed"):
            return "press_disarmed"
        case text.hasPrefix("DRAG press norow"):
            return "press_norow"
        case text.hasPrefix("DRAG press state="):
            return "press_state"
        case text.hasPrefix("DRAG pickup"):
            return "pickup"
        case text.hasPrefix("DRAG converge"):
            return "converge"
        case text.hasPrefix("DRAG menu show"):
            return "menu_show"
        case text.hasPrefix("DRAG menu delete"):
            return "menu_delete"
        case text.hasPrefix("DRAG drop"):
            return "drop"
        case text.hasPrefix("DRAG cancel"):
            return "cancel"
        case text.hasPrefix("DRAG began orphan"):
            return "began_orphan"
        case text.hasPrefix(
            "DRAG anchor attach deferred"):
            return "anchor_deferred"
        default:
            return "other"
        }
    }

    private static func field(
        _ text: String, _ key: String) -> String? {
        guard let r = text.range(of: "\(key)=") else {
            return nil
        }
        let rest = text[r.upperBound...]
        return rest.split(separator: " ").first
            .map(String.init)
    }

    static func parse(
        _ entries: [DiagEntry]) -> Parsed {
        var parsed = Parsed()
        var attempts: [[String: Any]] = []
        var cur: [String: Any]?
        var counts: [String: Int] = [:]
        func flush() {
            if let c = cur { attempts.append(c) }
            cur = nil
        }
        for e in entries {
            let k = kind(of: e.text)
            counts[k, default: 0] += 1
            switch k {
            case "press_target":
                flush()
                cur = [
                    "blockId": field(e.text, "id")
                        ?? "",
                    "startTsMs": Int64(e.ts * 1000),
                    "events": ["press_target"],
                    "pressStates": [] as [String],
                    "hasPickup": false,
                    "terminal": "",
                ]
            case "press_state", "pickup",
                 "converge", "menu_show",
                 "menu_delete", "drop", "cancel":
                guard var c = cur else { continue }
                var events = c["events"]
                    as? [String] ?? []
                events.append(k)
                c["events"] = events
                if k == "press_state",
                   let s = field(e.text, "state") {
                    var states = c["pressStates"]
                        as? [String] ?? []
                    states.append(s)
                    c["pressStates"] = states
                }
                if k == "pickup" {
                    c["hasPickup"] = true
                }
                if k == "drop" || k == "cancel" {
                    c["terminal"] = k
                }
                cur = c
            default:
                continue
            }
        }
        flush()
        var incomplete: [[String: Any]] = []
        for i in attempts.indices {
            let hasPickup = attempts[i]["hasPickup"]
                as? Bool ?? false
            let terminal = attempts[i]["terminal"]
                as? String ?? ""
            var missing: [String] = []
            if !hasPickup { missing.append("pickup") }
            if terminal.isEmpty {
                missing.append("drop_or_cancel")
            }
            attempts[i]["missing"] = missing
            attempts[i]["complete"] = missing.isEmpty
            if !missing.isEmpty {
                incomplete.append([
                    "blockId": attempts[i]["blockId"]
                        as? String ?? "",
                    "missing": missing,
                ])
            }
        }
        parsed.attempts = attempts
        parsed.summary = [
            "totalLines": entries.count,
            "attempts": attempts.count,
            "completeAttempts":
                attempts.count - incomplete.count,
            "incompleteAttempts": incomplete.count,
            "pressRejects":
                counts["press_reject"] ?? 0,
            "pressDisarmed":
                counts["press_disarmed"] ?? 0,
            "pressNorow": counts["press_norow"] ?? 0,
            "pickups": counts["pickup"] ?? 0,
            "drops": counts["drop"] ?? 0,
            "cancels": counts["cancel"] ?? 0,
        ]
        let verdict: String
        if entries.isEmpty {
            verdict = "no_drag_records"
        } else if !attempts.isEmpty
                    && incomplete.isEmpty {
            verdict = "chains_complete"
        } else {
            verdict = "chains_incomplete"
        }
        parsed.conclusion = [
            "verdict": verdict,
            "incomplete": incomplete,
        ]
        return parsed
    }

    /// 原始行回传（字节守卫同 diag_tail 口径：
    /// 整包超 maxDiagBytes 从最旧端裁，保最新）。
    static func guardedRawLines(
        _ entries: [DiagEntry], limit: Int
    ) -> [[String: Any]] {
        var tail = Array(entries.suffix(limit))
        func dicts() -> [[String: Any]] {
            tail.map {
                ["ts": Int64($0.ts * 1000),
                 "level": $0.level, "text": $0.text]
                    as [String: Any]
            }
        }
        while tail.count > 1 {
            let payload: [String: Any] = [
                "entries": dicts(),
            ]
            let size = BridgeCanonical
                .data(payload)?.count ?? 0
            if size <= BridgeProto.maxDiagBytes {
                break
            }
            tail.removeFirst()
        }
        return dicts()
    }
}

// ── CREATE settle 解析（metrics_create_settle
// 本体；create_transition 景 M3b 复用同一解析
// 器，单一来源——矩阵 §5 裁定）──
// settle 行形态（EditorModel.logCreateSettle）：
// CREATE settle id=<id> create=<n|na>ms model=
// <n|na>ms dest=<n|na>ms appear=<n|na>ms list
// pass=<趟>x<ms>ms avatar=<n|na>ms bodypass=<n>
// claim=<ok<0|1>/inwindow<0|1>|na> kb=<n|na>ms。

enum BridgeCreateSettleParser {

    static func parseLine(
        _ text: String
    ) -> (memoId: String,
          segments: [String: Any])? {
        guard text.hasPrefix("CREATE settle ")
        else { return nil }
        var memoId = ""
        var segments: [String: Any] = [:]
        func msValue(_ raw: String) -> Any {
            let v = raw.hasSuffix("ms")
                ? String(raw.dropLast(2)) : raw
            if v == "na" { return NSNull() }
            return Int(v) ?? NSNull()
        }
        for token in text.split(separator: " ") {
            let parts = token.split(
                separator: "=", maxSplits: 1)
            guard parts.count == 2 else { continue }
            let key = String(parts[0])
            let raw = String(parts[1])
            switch key {
            case "id":
                memoId = raw
            case "create", "model", "dest",
                 "appear", "avatar", "kb":
                segments[key] = msValue(raw)
            case "listpass":
                let v = raw.hasSuffix("ms")
                    ? String(raw.dropLast(2)) : raw
                let xy = v.split(separator: "x")
                if xy.count == 2 {
                    segments["listpassPasses"] =
                        Int(xy[0]) ?? NSNull()
                    segments["listpassMs"] =
                        Int(xy[1]) ?? NSNull()
                }
            case "bodypass":
                segments["bodypass"] =
                    Int(raw) ?? NSNull()
            case "claim":
                segments["claim"] = raw == "na"
                    ? NSNull() : raw
            default:
                continue
            }
        }
        guard !memoId.isEmpty else { return nil }
        return (memoId, segments)
    }

}

// ── 场景工具面（分发器 case 背后）──

enum BridgeScenarioTools {

    static func list(
        library: Library?,
        coordinator: BridgeCoordinator
    ) -> [String: Any] {
        let scenarios = BridgeScenarioRegistry.all
            .map { desc -> [String: Any] in
                var d = desc.dict
                d["availability"] =
                    BridgeScenarioRegistry
                        .availability(
                            desc, library: library,
                            coordinator: coordinator)
                return d
            }
        return [
            "scenarios": scenarios,
            "activeRunId": BridgeScenarioEngine
                .shared.activeRunId ?? NSNull(),
            "runBusy": BridgeScenarioEngine.shared
                .anyRunBusy,
            "journalRuns": BridgeScenarioJournal
                .load().count,
        ]
    }

    /// 受理（分发器已按描述符验足 scope、校验参
    /// 数面并过数据写前置门）：引擎占互斥开跑，
    /// 立即回 runId（异步作业信封，方案 §3.3）。
    static func run(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        guard let sid = args["scenario"] as? String,
              let desc = BridgeScenarioRegistry
                .descriptor(sid) else {
            return .failure(.invalidParams(
                "unknown scenario"))
        }
        // 前置未落的景（wiring_missing）在清单
        // 现形、受理即拒——绝不进引擎空跑出假
        // 成功（步表恒为空只是第二道防线）。
        if desc.wiringMissing {
            return .failure(BridgeToolError(
                code: "wiring_missing",
                message: "scenario \(sid) is "
                    + "registered but its prerequisite"
                    + " tooling is not implemented "
                    + "yet"))
        }
        // 快照恢复景武装门（方案 §8 风险 3）：
        // 未显式 armRestore: true 的 run 受理即
        // 拒——与整场两段、事前用户指令三重叠
        // 加，防全库恢复演练被顺手触发。
        if BridgeScenarioRegistry.armGatedIds
            .contains(sid) {
            let params = args["params"]
                as? [String: Any] ?? [:]
            if (params["armRestore"] as? Bool)
                != true {
                return .failure(BridgeToolError(
                    code: "arm_required",
                    message: "scenario \(sid) "
                        + "requires params.armRestore"
                        + " = true (explicit arming "
                        + "for a full-library restore "
                        + "drill)"))
            }
        }
        switch BridgeScenarioEngine.shared.begin(
            descriptor: desc, args: args,
            library: library) {
        case .success(let runId):
            return .success([
                "runId": runId,
                "scenario": sid,
                "acceptedAtMs": Library.epochMs(),
            ])
        case .failure(let e):
            return .failure(e)
        }
    }

    /// 证据包只读 journal 组装（进程重启后仍可
    /// 回读）：只含 id/哈希/计数/Diag 行/量测，
    /// 不含正文（方案 §5.3）。
    static func getResult(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let runId = args["runId"] as? String,
              !runId.isEmpty else {
            return .failure(.invalidParams(
                "runId required"))
        }
        guard let run = BridgeScenarioJournal
            .run(runId) else {
            return .failure(.invalidParams(
                "unknown runId: \(runId)"))
        }
        let evidence = BridgeJSON.parseObject(
            run.evidenceJSON) ?? [:]
        var steps: [[String: Any]] = []
        if let data = run.stepsJSON
            .data(using: .utf8),
           let arr = try? JSONSerialization
            .jsonObject(with: data)
            as? [[String: Any]] {
            steps = arr
        }
        let desc = BridgeScenarioRegistry
            .descriptor(run.scenarioId)
        var payload: [String: Any] = [
            "runId": run.runId,
            "scenario": run.scenarioId,
            "status": run.status,
            "code": run.code,
            "paramsHash": run.paramsHash,
            "createdAtMs": run.createdAtMs,
            "updatedAtMs": run.updatedAtMs,
            "fixture": [
                "ids": run.fixtureIds,
                "preLibraryHash":
                    run.preLibraryHash,
                "postLibraryHash":
                    run.postLibraryHash,
            ] as [String: Any],
            "steps": steps,
            "measurements":
                evidence["measurements"]
                    as? [String: Any] ?? [:],
            "detail": evidence["detail"]
                as? [String: Any] ?? [:],
            "conclusion": evidence["conclusion"]
                as? [String: Any] ?? [:],
            "grades": desc?.grades ?? [:],
        ]
        if BridgeScenarioEngine.shared.activeRunId
            == run.runId {
            payload["live"] = true
        }
        return .success(payload)
    }
}

// ── 量测工具面：CREATE settle 解析 + DRAG
// 轨迹归组 ──
// 纯 Diag 读（read 级）：settle 回最近行的逐段
// 解析 + 原始行，供新建过渡基线对照；drag
// trace 回 DRAG 行的归组解析（尝试链完整性 +
// 汇总 + 结论）+ 原始行，与 drag_trace_review
// 景共用 BridgeDragTraceParser 单一收集/解析
// （矩阵 §5 切换点，U3 出货）。两工具都只出数
// 与解析结论，阈值判读在助手侧/场景侧。

enum BridgeMetricsTools {

    static func createSettle(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        DiagLog.shared.loadIfNeeded()
        let limit = min(100, max(1,
            (args["limit"] as? NSNumber)?.intValue
                ?? 20))
        var matched: [(entry: DiagEntry,
                       memoId: String,
                       segments: [String: Any])] = []
        for e in DiagLog.shared.today
        where e.text.hasPrefix("CREATE settle ") {
            guard let parsed = BridgeCreateSettleParser
                .parseLine(e.text) else {
                continue
            }
            if let want = args["memoId"] as? String,
               !want.isEmpty, parsed.memoId != want {
                continue
            }
            if let since = (args["sinceTs"]
                as? NSNumber)?.doubleValue,
               e.ts * 1000 < since {
                continue
            }
            matched.append((e, parsed.memoId,
                            parsed.segments))
        }
        let page = Array(matched.suffix(limit))
        return .success([
            "entries": page.map { m in
                [
                    "ts": Int64(m.entry.ts * 1000),
                    "memoId": m.memoId,
                    "segments": m.segments,
                    "raw": m.entry.text,
                ] as [String: Any]
            },
            "returned": page.count,
            "totalMatched": matched.count,
        ])
    }

    /// metrics_drag_trace（U3 出货，清单第 36
    /// 件）：入参与 drag_trace_review 景同名同
    /// 义（sinceTs 毫秒/blockId/limit），收集与
    /// 解析走 BridgeDragTraceParser.collect/
    /// parse 单一来源——景判链路完整性断言、本
    /// 工具回全量解析供真机轨迹复核（EDT-29）。
    static func dragTrace(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        let entries = BridgeDragTraceParser
            .collect(args)
        let limit = min(500, max(1,
            (args["limit"] as? NSNumber)?.intValue
                ?? 200))
        let parsed = BridgeDragTraceParser
            .parse(entries)
        return .success([
            "summary": parsed.summary,
            "conclusion": parsed.conclusion,
            "attempts": parsed.attempts,
            "rawLines": BridgeDragTraceParser
                .guardedRawLines(
                    entries, limit: limit),
            "totalLines": entries.count,
        ])
    }
}

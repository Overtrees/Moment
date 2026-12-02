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
    static func weatherDict(
    ) -> [String: Any] {
        BridgeSettingsTools.settingsGet(
            coordinator: BridgeCoordinator.shared
        )["weather"] as? [String: Any] ?? [:]
    }

    static func setHash(
        _ set: [String: Any]) -> String {
        BridgeCanonical.sha256Hex(set) ?? ""
    }

    // ── M3b 写景共用件 ──

    /// 写前快照步（写景共用，方案 §4.3）：经写
    /// 底座会话级快照入口取一份，reason 记场景
    /// id；失败即停场。各写工具内部同路亦经同
    /// 一入口（同会话同前缀复用一份）。
    static func snapshotStep(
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
    static func createFixture(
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
    static func fixtureItem(
        _ ctx: BridgeScenarioContext,
        _ memoId: String) -> MemoItem? {
        BridgeReadTools.allMemos(ctx.library)
            .first { $0.id == memoId }
    }

    static func fixtureDocHash(
        _ ctx: BridgeScenarioContext,
        _ memoId: String) -> String {
        fixtureItem(ctx, memoId).flatMap {
            BridgeDocHash.of($0)
        } ?? ""
    }

    /// 块序证据（只 id/type 序列，方案 §5.3）：
    /// 经库镜像回读——与桥块序回读同一资料源。
    static func fixtureBlockOrder(
        _ ctx: BridgeScenarioContext,
        _ memoId: String) -> [[String: Any]] {
        fixtureItem(ctx, memoId)?.blocks.map {
            ["id": $0.id, "type": $0.type]
                as [String: Any]
        } ?? []
    }

    static func orderIds(
        _ order: [[String: Any]]) -> [String] {
        order.map { $0["id"] as? String ?? "" }
    }

    /// 软删步（删除恢复景主链共用）：expected
    /// DocHash 以调用前回读为准（docHash 守卫
    /// 同路），成功后断言待删登记 + 列表摘除。
    static func softDeleteStep(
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
    static func closeEditorStep(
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

    static let settleMsGuard = 2_000
    static let settlePassGuard = 5
    static let settleBodyPassGuard = 10
}

// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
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
            id: "multiselect_export",
            requiredScopes: ["write"],
            containsHighRisk: false,
            requiresUserDirective: false,
            phases: "single",
            fixture: "template",
            params: [],
            grades: [
                "data": "proven",
                "uiPresentation": "proven",
            ],
            summary: "多选导出（impl_list_multi-"
                + "select）：两夹具经 home.row 动作"
                + "进入多选并勾选（视图态回读断言）"
                + "→ ZIP 导出清单逐项对账（名序=勾"
                + "选序）→ 合并 HTML 逐篇分段在位/"
                + "顺序/分段底色对账"),
        BridgeScenarioDescriptor(
            id: "multiselect_delete",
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
            summary: "多选删除（impl_list_multi-"
                + "select）：两夹具多选 → 批量软删"
                + "（待删登记逐篇对账 + 撤销组在册）"
                + "→ 整组撤销恢复（docHash 回读一"
                + "致）→ 再批量软删 → 回收漏斗定删"),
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
            id: "editor_selection_crossline",
            requiredScopes: ["write"],
            containsHighRisk: false,
            requiresUserDirective: false,
            phases: "single",
            fixture: "template",
            params: [],
            grades: [
                "gate": "proven",
                "selectionState": "proven",
                "gestureArbitration": "unknown",
                "touchFeel": "unknown",
            ],
            summary: "selGap 夹具开编辑器→段级"
                + "否决不变量（可选性恒开+触点段"
                + "裁决与编辑态逐值同值）→落焦放"
                + "行+EDIT sel run veto 记行→游"
                + "程内跨 3 行选区 0.8s 后逐值不"
                + "变+跨度记行→跨空段选区连续抵"
                + "达后续段+段间单 \\n（D-1）→焦"
                + "点迁移否决回关+记行→拾起负对"
                + "照不回归（文本层原生化重构 S5"
                + "重写；手指仲裁不在本景证据面、"
                + "靠段级否决构造与 Diag 对位判读）"),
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
#endif

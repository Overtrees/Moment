// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 驱动核（会话、目录与受理） ──
// 自 MomentBridgeUITest.swift 按作用拆分迁入（只移不改）；
// 执行机（setup/runSteps/finish/restore）见 MomentBridgeUITestDriverRun.swift。

import Foundation
import SwiftUI
import UIKit

final class UITestDriver {
    static let shared = UITestDriver()

    private var jobs: [String: UITestJob] = [:]
    private var jobOrder: [String] = []
    var activeRunId: String?

    var isBusy: Bool { activeRunId != nil }

    /// 场景目录：S1 + U4a 六景 + U4b 撤销景 + 媒体
    /// 两景（EDT-60/61）+ U3 拖拽景 + U5 五景。
    /// grades 口径恒守方案 §3.5——驱动证状态机/
    /// 几何/落盘，触摸投递与键盘呈现不升级表述。
    static let catalog: [String: UITestScenarioDef] = {
        func grades(_ note: String)
            -> [String: Any] {
            [
                "stateMachine": "proven",
                "persistence": "proven",
                "hitDelivery": "unknown",
                "keyboard": "unknown",
                "note": note,
            ]
        }
        let defs: [UITestScenarioDef] = [
            UITestScenarioDef(
                name: "title_capsule_reedit",
                fixture: .title,
                grades: grades(
                    "S1 证标题胶囊二次编辑的状态"
                    + "机回路与落盘回读（handler 以"
                    + "内）；手指点按能否到达入口、键"
                    + "盘呈现与光标落点不在证据面，仍"
                    + "以真机点按 + Diag 成对行终判。"),
                steps: UITestScenarioS1.steps),
            UITestScenarioDef(
                name: "title_capsule_reedit_compact",
                fixture: .tall,
                grades: grades(
                    "EDT-06：紧凑坞（横排）态下截断"
                    + "标题二次进入 + 会话期坞态锁存"
                    + "零翻转；滚动由驱动程序化驱动，"
                    + "滚动手感不在证据面。"),
                steps: UITestScenarioCompact.steps),
            UITestScenarioDef(
                name: "title_caret_assert",
                fixture: .title,
                grades: grades(
                    "EDT-07：落点算式与记号先行/施"
                    + "加回读在驱动面内对账；坐标投"
                    + "递到真机字段的精度仍一例真机"
                    + "终判。"),
                steps: UITestScenarioCaret.steps),
            UITestScenarioDef(
                name: "title_commit_escape",
                fixture: .title,
                grades: grades(
                    "EDT-08：标题提交口径（trim/空"
                    + "回退）与 Esc 还原草稿的状态机"
                    + "回路；硬件键盘 Esc 实键不在证"
                    + "据面。"),
                steps: UITestScenarioCommitEscape
                    .steps),
            UITestScenarioDef(
                name: "title_center_geometry",
                fixture: .title,
                grades: grades(
                    "标题居中设备量测（fix_title_"
                    + "center_short_text）：字段帧与"
                    + "字形块两缘为设备布局真读"
                    + "（caretRect/convert 窗口坐"
                    + "标），中心偏差数值即证据；字"
                    + "形像素栅格不在证据面，占位墨"
                    + "迹经帧偏差 + 插入点 + 段落样"
                    + "式（T24-11）合成判读。"),
                steps: UITestScenarioTitleCenter
                    .steps),
            UITestScenarioDef(
                name: "done_capsule_cycle",
                fixture: .title,
                grades: grades(
                    "EDT-09：完成胶囊两轮升降循环 + "
                    + "kb/done/collapse 三行序（键盘"
                    + "通知单点喂入口径）；键盘呈现"
                    + "手感不在证据面。"),
                steps: UITestScenarioDoneCapsule
                    .steps),
            UITestScenarioDef(
                name: "md_dual_state",
                fixture: .blocks,
                grades: grades(
                    "EDT-18/19 触发/过滤/导航段平移"
                    + "（行为未变）＋ MD 双态状态机"
                    + "（fix_editor_md_dual_state）："
                    + "forge 入编辑态/回车 commit 回"
                    + "渲染态/点渲染态回编辑/below "
                    + "下方落点/渲染态待办勾选三路与"
                    + "三入口分流（token/选区/浏览）"
                    + "的状态机回路；驱动经具名入口"
                    + "与手势同体、回车经委托链真发，"
                    + "触摸投递与键盘呈现不在证据面。"),
                steps: UITestScenarioMdDualState.steps),
            UITestScenarioDef(
                name: "editor_session",
                fixture: .blocks,
                grades: grades(
                    "I1 编辑会话显式化：斜杠会话"
                    + "开/失效单点、MD 双态派生、"
                    + "编辑中宿主稳定、认领耗尽收"
                    + "口的状态转移；键盘呈现不在"
                    + "证据面。"),
                steps: UITestScenarioEditorSession
                    .steps),
            UITestScenarioDef(
                name: "attach_store",
                fixture: .blocks,
                grades: grades(
                    "ios_sync 附件入店漏斗："
                    + "12MiB 界拒绝、内容去重"
                    + "复用、异名各存的状态转移；"
                    + "失败 toast 呈现不在证据面。"),
                steps: UITestScenarioAttachStore
                    .steps),
            UITestScenarioDef(
                name: "md_dual_state_cycles",
                fixture: .blocks,
                grades: grades(
                    "EDT-20 MD 双态逐项循环"
                    + "（audit_md_menu_census_"
                    + "20261205）：块级十项 forge/"
                    + "commit/回编辑全环 + 脱骨架/"
                    + "divider + strip 混合块往返 "
                    + "+ 同项幂等（callout 头/有序"
                    + "起始号/围栏语言）+ 勾选序号"
                    + "与解析对齐 + 行内八项套用 + "
                    + "多段逐段套用；驱动经具名入口"
                    + "与手势同体、回车经委托链真"
                    + "发，触摸投递与键盘呈现不在"
                    + "证据面。"),
                steps: UITestScenarioMdDualStateCycles
                    .steps),
            UITestScenarioDef(
                name: "enter_split",
                fixture: .blocks,
                grades: grades(
                    "回车拆段呈现收敛（fix_run_"
                    + "decor_carrier）：委托链真发"
                    + "回车 → 模型拆段 ∧ EDIT run "
                    + "present split 行 ∧ 游程串接"
                    + "合 ∧ 落点落尾块段首；负对照"
                    + " Shift 软换行不拆块。触摸投"
                    + "递与键盘呈现不在证据面。"),
                steps: UITestScenarioEnterSplit.steps),
            UITestScenarioDef(
                name: "math_render_roundtrip",
                fixture: .math,
                grades: grades(
                    "EDT-21 呈现面兑现（fix_math_"
                    + "render_chain）：MD 公式链的"
                    + "状态机/Diag/注册面回路——对"
                    + "照段（非聚焦块行内/块级/非公"
                    + "式 MD/纯文本五态）与 Done/回"
                    + "车/斜杠三路 × 编辑→预览迁移"
                    + "与公式终态；驱动经具名入口"
                    + "（beginMdEdit/finishEditing/"
                    + "splitBlock/slashApply"
                    + "Selected）与手势同体，触摸"
                    + "投递与键盘呈现不在证据面，"
                    + "像素形态归真机终判。"),
                steps: UITestScenarioMathRender
                    .steps),
            UITestScenarioDef(
                name: "math_capture_probe",
                fixture: .math,
                grades: grades(
                    "EDT-21 捕获层分判（fix_math_"
                    + "capture_device）：生产路新 "
                    + "tex 捕获终态 + 三承载 × 三"
                    + "捕获面双口径墨量 + ASCII "
                    + "墨图入 Diag——图空白/计数"
                    + "器/承载/捕获面的真机分判"
                    + "面；像素形态由墨图与墨量入"
                    + "账判读、非人眼直读原图。"),
                steps: UITestScenarioMathProbe
                    .steps),
            UITestScenarioDef(
                name: "block_type_matrix",
                fixture: .blocks,
                grades: grades(
                    "EDT-16/17：全块型在位/帧落定/"
                    + "待办勾选落盘/未知块保真（模型"
                    + "与回读面）；未知块降级呈现的"
                    + "像素形态不在证据面。原转换清"
                    + "字段步已随类型转换整面退役删"
                    + "除（fix_editor_md_dual_"
                    + "state §6.2）。"),
                steps: UITestScenarioBlockMatrix
                    .steps),
            UITestScenarioDef(
                name: "undo_redo_roundtrip",
                fixture: .blocks,
                grades: grades(
                    "EDT-14 撤销回路：漏斗合并/去重/"
                    + "钳制/选区恢复/清重做尾/单消费"
                    + "以模型与 Diag 面 proven；"
                    + "Cmd+Z 与三指的物理投递、识别"
                    + "器仲裁不在证据面（单轨接线由"
                    + "构建期 [47] 锁），选区在真实"
                    + "字段内的落点像素不在证据面。"),
                steps: UITestScenarioUndoRedo.steps),
            UITestScenarioDef(
                name: "image_block_seated_load",
                fixture: .media,
                grades: grades(
                    "EDT-60：斜杠建空图片块 → "
                    + "replaceImage 塞图后键控重载"
                    + "当场出图（全程不重进备忘）；"
                    + "状态机/注册面/Diag 面 proven，"
                    + "选图器内操作与像素呈现不在"
                    + "证据面。"),
                steps: UITestScenarioImageSeated
                    .steps),
            UITestScenarioDef(
                name: "gallery_items_follow",
                fixture: .media,
                grades: grades(
                    "EDT-61：gallery 删首项/换图后"
                    + "逐瓦图随项（项键身份 + 源键"
                    + "重载）；注册面 tone 判图身"
                    + "份，瓦面像素与点按投递不在"
                    + "证据面。"),
                steps: UITestScenarioGalleryFollow
                    .steps),
            UITestScenarioDef(
                name: "gallery_add_append",
                fixture: .media,
                grades: grades(
                    "EDT-63：gallery 有图态追加回路"
                    + "（fix_native_gallery_batch）："
                    + "夹具三项摘至 1 项 → 经选图 "
                    + "sheet 消费同路（putAttachment "
                    + "+ applyGalleryAdd 本体）追加 "
                    + "2 项，尾附序/新瓦出图/落盘回读"
                    + "/重进仍在以模型与注册面 "
                    + "proven；PHPicker 系统面与添加"
                    + "瓦点按投递不在证据面（瓦面接"
                    + "线由 verify [77] 源码锁、点按"
                    + "归真机终判）。"),
                steps: UITestScenarioGalleryAddAppend
                    .steps),
            UITestScenarioDef(
                name: "drag_pickup_statemachine",
                fixture: .blocks,
                grades: {
                    var g = grades(
                        "EDT-24/25/26/30 + EDT-27 "
                        + "景内段：拾起状态机/让位量/"
                        + "落位块序/取消复位以模型与"
                        + "注册面 proven；驱动经行面"
                        + "调 DragPress 四入口本体（与"
                        + "识别器回调同一组方法），但"
                        + "触摸投递与识别器仲裁不在证"
                        + "据面——长按触发/并行豁免/选"
                        + "区互斥恒归真机（EDT-28）。")
                    g["recognizer"] =
                        "unknown (by construction)"
                    g["geometry"] = "proven"
                    return g
                }(),
                steps: UITestScenarioDragPickup
                    .steps),
            UITestScenarioDef(
                name: "drag_cross_column",
                fixture: .blocks,
                grades: {
                    var g = grades(
                        "P-08 跨栏拖拽：independent "
                        + "落点/跨栏块序/layout 一刀"
                        + "切/锚同数维护/落盘序以模"
                        + "型与注册面 proven；景内强"
                        + "置双栏模型态 + 合成窗口帧"
                        + "（与行盒量测同点字段）驱"
                        + "动行面四入口本体。真实宽"
                        + "屏呈现与识别器投递不在证"
                        + "据面，归真机 iPad 终判。")
                    g["recognizer"] =
                        "unknown (by construction)"
                    g["geometry"] =
                        "synthetic-injected "
                        + "(same fields as row "
                        + "measurement)"
                    return g
                }(),
                steps: UITestScenarioDragCrossColumn
                    .steps),
            UITestScenarioDef(
                name: "home_search_cycle",
                fixture: .title,
                grades: grades(
                    "HOM-03/04 + HOM-18 扩展：搜索"
                    + "胶囊展开/提交回缩/辞焦退出与"
                    + "命中集回读以注册面 proven；"
                    + "键盘呈现与字段命中不在证据"
                    + "面。HOM-18 段断言编辑返回后"
                    + "命中集即时重算——若红即该缺"
                    + "陷的运行级证据（矩阵行口"
                    + "径），非场景自身失效。"),
                steps: UITestScenarioHomeSearch
                    .steps),
            UITestScenarioDef(
                name: "home_surface_roundtrip",
                fixture: .media,
                grades: grades(
                    "HOM-01/02/13/14：头像入口/紧"
                    + "凑派生一致性/行点开在席/无命"
                    + "中空态以注册面 proven；滚动"
                    + "手感与命中形状不在证据面。"
                    + "全库空态不可由夹具制造，本"
                    + "景只验无命中空态 + 结构在位"
                    + "（矩阵 §4.13 口径差登记）。"),
                steps: UITestScenarioHomeSurface
                    .steps),
            UITestScenarioDef(
                name: "home_card_tags",
                fixture: .tags,
                grades: grades(
                    "列表面标签派生（fix_hashtag_"
                    + "list_surface_20261204）：夹"
                    + "具段落标签集在行面状态/派生"
                    + "本体/桥读面三面同值 proven；"
                    + "待办含 # 不入集为负对照（口"
                    + "径 = 段落扫描、与 Web 同）；"
                    + "胶囊像素呈现不在证据面，归"
                    + "真机目检。"),
                steps: UITestScenarioHomeCardTags
                    .steps),
            UITestScenarioDef(
                name: "home_card_tagonly",
                fixture: .tagOnly,
                grades: grades(
                    "整段单标签形态派生（fix_"
                    + "hashtag_fullchain_20261204）"
                    + "：整段一标签的 run 分段三变"
                    + "体（# 独立 run/中途分段/首 "
                    + "run 空串）在行面状态/派生本"
                    + "体/桥读面三面同值 proven，"
                    + "首块标题位不免除呈现、待办"
                    + "含 # 不入集为负对照；胶囊像"
                    + "素呈现不在证据面，归真机目"
                    + "检。"),
                steps: UITestScenarioHomeCardTagOnly
                    .steps),
            UITestScenarioDef(
                name: "home_list_actions",
                fixture: .media,
                grades: grades(
                    "HOM-07/09/10 UI 腿 + HOM-17 "
                    + "采样：封面派生呈现/置顶/删"
                    + "除撤销链以注册面与模型回读 "
                    + "proven（动作与左滑菜单同"
                    + "体）；左滑手势本身与 toast "
                    + "像素呈现不在证据面。"),
                steps: UITestScenarioHomeActions
                    .steps),
            UITestScenarioDef(
                name: "home_row_delete_sync",
                fixture: .title,
                grades: grades(
                    "单删呈现同步回归（fix_single_"
                    + "delete_crash）：文本夹具行经"
                    + " home.row delete 动作（与左"
                    + "滑删除钮同一 softRemove 漏"
                    + "斗、仅快照新旧之差——身份键"
                    + "控后无语义差）删除后，判据"
                    + " = 待删登记在位 + 行注册摘"
                    + "除 + 注册行集与可见行集全"
                    + "集对账一致（呈现同步完成的"
                    + "应用内可观测等价物：2026-"
                    + "11-30 事故正是 rows sync 未"
                    + "及落行进程即死亡）；撤销恢"
                    + "复后再删 + 直提真删、计数"
                    + "回基线。左滑手势投递与像素"
                    + "呈现不在证据面。"),
                steps: UITestScenarioHomeRowDelete
                    .steps),
            UITestScenarioDef(
                name: "image_page_open",
                fixture: .media,
                grades: grades(
                    "IMG-01/02/03/06：gallery 项入"
                    + "口（路由单点 presentImagePage"
                    + "同体调用）→标题/适配几何/返"
                    + "回后在席未清以注册面 proven；"
                    + "返回恢复深度（焦点/光标/滚"
                    + "动）恒归人工（§7），瓦面点按"
                    + "投递不在证据面。"),
                steps: UITestScenarioImagePage
                    .steps),
            UITestScenarioDef(
                name: "image_page_open_cards",
                fixture: .mediaOpen,
                grades: grades(
                    "IMG-01 余入口（fix_image_tap_"
                    + "regression）：图块 fid 形/URL"
                    + "形 + 图文卡图区三腿经路由单点"
                    + "presentImagePage 与点按同体开"
                    + "页，呈页/标题/返回在席以注册"
                    + "面 proven；点按命中投递不在"
                    + "证据面——命中形由 verify [70]"
                    + "源码锁 + 真机真实 tap 终判"
                    + "（§7 命中类口径）。"),
                steps: UITestScenarioImageCards
                    .steps),
            UITestScenarioDef(
                name: "image_reentry_cache_direct",
                fixture: .mediaOpen,
                grades: grades(
                    "EDT-62（fix_image_card_"
                    + "skeleton_flash）：含本地图备忘"
                    + "首进预热后关篇重进——图块与图"
                    + "文卡两面 hasImage + viaCache"
                    + "（解码缓存同步直达机制键）+ "
                    + "tone 判身份，注册面 proven；"
                    + "首帧像素呈现（骨架可见帧数）"
                    + "不在证据面——机制键锁直达路"
                    + "径、可见帧由真机装机格终判。"
                    + "扩相（fix_editor_image_face_"
                    + "refactor）：整表逐出内存解码"
                    + "缓存后（内存冷、磁盘热的跨开"
                    + "篇条件）再重进——两面 hasImage"
                    + " + tone + 窗口内 IMG disk hit"
                    + "逐 fid 在位，派生层机制面 "
                    + "proven；磁盘解析耗时与可见帧"
                    + "同不在证据面。"),
                steps: UITestScenarioImageReentry
                    .steps),
            UITestScenarioDef(
                name: "image_bigset_pin_direct",
                fixture: .mediaBig,
                grades: grades(
                    "EDT-67（fix_img_skeleton_"
                    + "audit）：12 图大集（整集解"
                    + "码约 151MB、溢出共享缓存 "
                    + "96MB 上限）开篇——会话驻留"
                    + "层整集保证以呈现层同点探针"
                    + "（MediaDecode.cachedImage、"
                    + "探针先驻留后共享缓存）全集"
                    + "判读：温相（首进解析落定后）"
                    + "12/12 驻留 + 关篇重进后注册"
                    + "面经驻留/缓存同步直达（via "
                    + "∈ pin/cache）+ tone 判身"
                    + "份；逐出相（整表逐出后重进）"
                    + "磁盘层逐 fid 服务 + 落定后"
                    + "驻留回填全集，注册面 + Diag "
                    + "窗口 proven；首帧像素呈现"
                    + "（骨架可见帧数）不在证据面"
                    + "——机制键锁直达路径、可见帧"
                    + "由真机装机格（IMG present "
                    + "行）终判。"),
                steps: UITestScenarioBigsetPin
                    .steps),
            UITestScenarioDef(
                name: "cover_bucket_direct",
                fixture: .mediaBig,
                grades: grades(
                    "EDT-68（fix_cover_bucket）："
                    + "首页封面专用桶/池判读——夹具"
                    + "大图集篇封面（数据序首图 "
                    + "bigFids[0]）落定相探针命中"
                    + "层 = cover（池身份判读）+ "
                    + "开篇洪流（12 图约 151MB 块桶"
                    + "解码灌满共享池）后封面驻留"
                    + "不落 + 回首页封面面 hasImage"
                    + "/tone（±8/通道）+ 面重挂时 "
                    + "via=cover 同步直达；像素零闪"
                    + "的可见帧不在证据面——机制键"
                    + "锁驻留与直达路径、可见帧由"
                    + "真机装机格（IMG present 行）"
                    + "终判。"),
                steps: UITestScenarioCoverBucket
                    .steps),
            UITestScenarioDef(
                name: "bg_transition_flash",
                fixture: .blocks,
                grades: grades(
                    "fix_bg_transition_flash：自"
                    + "定义背景图笔记开/关过渡帧级"
                    + "判读——extend/fill 两形态深"
                    + "色夹具图 × 多轮双向转场，显"
                    + "示链逐 tick 采样背景层（渲"
                    + "染层亮度轮采 + 条带就绪/al"
                    + "pha 状态直读），苍白 tick "
                    + "恒零为门；量法负对照 = 校准"
                    + "步合成层摘盖恰一 tick 必须"
                    + "被抓 + 节拍中位 ≤10.5ms 自"
                    + "证（前提 = 目标机 120Hz）；"
                    + "渲染服务器合成帧本身不在证"
                    + "据面，可见帧终判归真机装机"
                    + "格。"),
                steps: UITestScenarioBgFlash.steps),
            UITestScenarioDef(
                name: "bg_sheet_remove_refresh",
                fixture: .blocks,
                grades: grades(
                    "fix_bg_sheet_remove_stale_"
                    + "r2：背景底表内移除背景图"
                    + "后按钮布局同拍翻支判读——"
                    + "驱动经 editor.bgSheet 面"
                    + "以与底表移除钮同一模型单"
                    + "点（setBg-Image）驱动移"
                    + "除，断言呈报分支通道（仅"
                    + "BgSheetView 完成含新派"
                    + "生的更新才推进）同会话内"
                    + "≤3s 翻 add、derive 记行"
                    + " branch=add 落于落值行之"
                    + "后，正反两轮；物理点按的"
                    + "命中与投递不在证据面（命"
                    + "中类口径），归真机装机格"
                    + "终判。"),
                steps: UITestScenarioBgSheetRemove
                    .steps),
            UITestScenarioDef(
                name: "bg_first_entry_flash",
                fixture: .blocks,
                grades: grades(
                    "fix_bg_first_entry_flash："
                    + "图背景篇冷首入帧级判读——"
                    + "派生缓存经 invalidate 全层"
                    + "摘除造冷态（跨会话冷启等"
                    + "价），大幅深色夹具图冷轮/"
                    + "热轮开/关转场逐 tick 采样"
                    + "背景层，苍白恒零为门；量级"
                    + "面 = BGTIME 分段账（冷派生"
                    + "窗口 total>0 实测在位）+ "
                    + "BGPREP 两路（async/cache）"
                    + "证就绪门真被走到；量法负"
                    + "对照 = 校准步合成一 tick "
                    + "缺口必被抓。渲染服务器合"
                    + "成帧本身不在证据面，可见"
                    + "帧终判归真机装机格。"),
                steps: UITestScenarioBgFirstEntry
                    .steps),
            UITestScenarioDef(
                name: "image_area_tap_matrix",
                fixture: .tapMatrix,
                grades: grades(
                    "EDT-65（fix_image_area_tap_"
                    + "matrix）：六图面 × 空/成图/"
                    + "失败 × 常态/卡编辑态共 24 "
                    + "腿，经 editor.blockRow 驱动"
                    + "面与手指同调分流入口（单一"
                    + "来源），断言选图旗/图片页在"
                    + "席/惰性三类可观测锚；命中投"
                    + "递不在证据面——命中形由 "
                    + "verify [85] TM85 源码锁 + "
                    + "真机逐格真实 tap 终判（§7 "
                    + "命中类口径）；加载态为时序"
                    + "态、与失败同容器同声明、由"
                    + "结构锁覆盖不入本景。"),
                steps: UITestScenarioTapMatrix
                    .steps),
            UITestScenarioDef(
                name: "card_edit_chrome_lifecycle",
                fixture: .mediaOpen,
                grades: grades(
                    "EDT-66（fix_card_edit_"
                    + "chrome_lifecycle）：卡编辑"
                    + "态三轴——进入真链（拾起→卡"
                    + "菜单 edit 同体）/蓝框出现谓"
                    + "词与实际半径回读（同心派生"
                    + "同源）/点他行退出（行面 tap "
                    + "与 simultaneousGesture 同"
                    + "体 noteRowTap），注册面 "
                    + "proven；手指点按的物理投递"
                    + "（手势越子面命中）不在证据"
                    + "面，归真机终判（§7）。"),
                steps: UITestScenarioCardEditChrome
                    .steps),
            UITestScenarioDef(
                name: "card_edit_chrome_gallery",
                fixture: .media,
                grades: grades(
                    "EDT-66 图库格：同主景步序"
                    + "（夹具仅 gallery 一卡，切"
                    + "换格不适用、步内注明），蓝"
                    + "框半径 25（格网面 22 + 同"
                    + "心 3）回读 proven；投递面"
                    + "同主景归真机终判。"),
                steps: UITestScenarioCardEditChrome
                    .steps),
            UITestScenarioDef(
                name: "avatar_longpress_gate",
                fixture: .blocks,
                grades: grades(
                    "fix_avatar_longpress_dead："
                    + "头像门禁全链——常态点按 "
                    + "gated/长按进入（与 UIKit "
                    + "识别器 .began 同体 "
                    + "avatarLongPressFired）/蓝"
                    + "环与哨兵回读/收尾窗后点按"
                    + "达选图器呈现旗/点他行退出"
                    + "/复归 gated，注册面 "
                    + "proven；手指在真实触摸下"
                    + "的识别器 began 投递不在证"
                    + "据面——由识别器全程 Diag "
                    + "打点（EDIT avatar press "
                    + "target/state 行）+ 真机终"
                    + "判覆盖。"),
                steps: UITestScenarioAvatarGate
                    .steps),
            UITestScenarioDef(
                name: "settings_surface_roundtrip",
                fixture: .title,
                grades: grades(
                    "SET-01/03/04/05/06/07/09/10/"
                    + "11/12 + GLB-04 抽样：分组/"
                    + "天气 UI 路径/开关 UI 腿/桥"
                    + "区/桥调用限高三态几何/语言"
                    + "呈现腿/备份状态腿/手"
                    + "势/诊断/日志结构读以注册面 "
                    + "proven；分享面与系统面板归"
                    + "人工。GLB-04 只抽设备现档"
                    + "（档位切换不可驱动）。天气"
                    + "自填腿在用户已有自填 key 时"
                    + "跳过写入段（不毁用户 key）。"),
                steps: UITestScenarioSettings
                    .steps),
            UITestScenarioDef(
                name: "seed_placeholder_roundtrip",
                fixture: .seedBank,
                grades: grades(
                    "feat_seed_placeholder_"
                    + "coverage：六串种子占位文"
                    + "的「新建写入值 == 当前语"
                    + "言包解析值」可执行面——夹"
                    + "具空段经斜杠面板具名动作"
                    + "（moveSel/applySelected，"
                    + "与键盘导航/回车同体）+ 链"
                    + "接表单提交同体 applyLink "
                    + "逐语言（五语 zh-CN/zh-"
                    + "TW/en-US/ja-JP/ko-KR）"
                    + "新建图文卡/图文行/高"
                    + "亮/加粗/链接，落盘镜像回"
                    + "读逐串对 Lang.t(键) proven；"
                    + "callout/list 原生无写点走"
                    + "负覆盖（转换保 runs/空项、"
                    + "不写种子串）proven；逐字"
                    + "输入/IME 与手指点按投递不"
                    + "在证据面，归真机终判。"),
                steps: UITestScenarioSeedPlaceholder
                    .steps),
            UITestScenarioDef(
                name: "hashtag_pill_roundtrip",
                fixture: .title,
                grades: grades(
                    "HT236：正文行内标签胶囊的真实"
                    + "输入路径回路——经注册表取真 "
                    + "UITextView、结构键与普通键入"
                    + "以真委托链驱动（typeViaDele-"
                    + "gateChain：shouldChange → 放"
                    + "行 replace → didChange；量法"
                    + "更正 fix_hashtag_enter_form_"
                    + "20261205——insertText 直写存"
                    + "储绕过 shouldChange、非键盘等"
                    + "价物，0.9.76 实证），证回车前"
                    + "字面/回车成形/标记段逐值/像素"
                    + "圆角判读/删 # 辞焦溶解/与高亮"
                    + "并存；IME 组字段经 setMarked-"
                    + "Text + insertText 提交模拟（组"
                    + "字投递本体，组字提交成形 + 无"
                    + "标签提交负对照在证据面，fix_"
                    + "hashtag_fullchain_20261204）；"
                    + "物理键投递与真 IME 词库行为不"
                    + "在证据面，归真机终判。"),
                steps: UITestScenarioHashtag
                    .steps),
            UITestScenarioDef(
                name: "editor_body_tap_focus",
                fixture: .longtext,
                grades: grades(
                    "TF239 续（fix_editor_tap_"
                    + "session）：正文点按落焦全链"
                    + "——机制替换后点按路径无应用"
                    + "代码（可选性恒开、原生落"
                    + "焦），本景以原生落焦等效动"
                    + "作序列驱动（closestPosi-"
                    + "tion 求落点→becomeFirst-"
                    + "Responder→selectedRange "
                    + "落点），证会话建立链（focus "
                    + "begin→在席编辑态→kb "
                    + "visible=1→落点逐值）+ 长"
                    + "按仲裁两态回读（非编辑否"
                    + "决/编辑放行）+ 真输入落模"
                    + "型 + 辞焦收口；物理触摸投"
                    + "递一段已由 0.9.115 真机 "
                    + "Diag 实证（触摸到达本视图 "
                    + "20 次），新机制下该段之后"
                    + "再无应用代码，不在本景证据"
                    + "面，归真机终判互补。"),
                steps: UITestScenarioBodyTapFocus
                    .steps),
            UITestScenarioDef(
                name: "media_content_convergence",
                fixture: .mediaOpen,
                grades: grades(
                    "feat_media_scheduling_4dim "
                    + "头号验收例实跑锚：同 fid "
                    + "换字节（编辑不关、块面红→"
                    + "蓝同会话收敛 + IMG "
                    + "invalidate 行）/换 fid 更"
                    + "新（黄）/删块后封面派生跟"
                    + "随（顺位 URL 图块、rowcover "
                    + "+ 登记在位）/定删回收后三 fid "
                    + "解码探针全 miss + 派生盘"
                    + "全无，注册面 proven；手指"
                    + "点按的物理投递不在证据"
                    + "面，归真机终判。"),
                steps: UITestScenarioMediaConvergence
                    .steps),
        ]
        var d: [String: UITestScenarioDef] = [:]
        for def in defs { d[def.name] = def }
        return d
    }()

    func job(_ runId: String) -> UITestJob? {
        jobs[runId]
    }

    /// 场景引擎共用互斥（M3a，plan_bridge_m3
    /// §4.2/§8.5）：run 互斥锁归先落地的驱动核
    /// 持有（activeRunId 单点），场景引擎经此
    /// 占/放，不另造第二把锁。引擎 run 在位时
    /// uitest_run 的 begin() 以 isBusy 回
    /// driver_busy，同口径互斥。
    func tryClaimExternalRun(_ runId: String) -> Bool {
        guard activeRunId == nil else { return false }
        activeRunId = runId
        return true
    }

    func releaseExternalRun(_ runId: String) {
        if activeRunId == runId {
            activeRunId = nil
        }
    }

    /// 受理：并发门（方案 §5.2）在此逐项查——
    /// 安全/只读/OPS 门已由分发器与工具面先行
    /// （检查序见 B25-9），此处只查呈现面并发：
    /// 前台 active、无在席编辑器（用户正编辑真
    /// 实笔记时绝不抢导航、不代保存）、浮层静
    /// 默、无其他 run。
    func begin(scenario: String,
               library: Library)
        -> Result<String, BridgeToolError> {
        guard let def = Self.catalog[scenario]
        else {
            return .failure(.invalidParams(
                "unknown scenario: \(scenario) "
                + "(registered: "
                + Self.catalog.keys.sorted()
                    .joined(separator: ", ")
                + ")"))
        }
        if isBusy {
            return .failure(BridgeToolError(
                code: "driver_busy",
                message: "another uitest run is "
                    + "in progress"))
        }
        guard UIApplication.shared.applicationState
                == .active else {
            return .failure(BridgeToolError(
                code: "device_busy",
                message: "app is not in the "
                    + "foreground-active state"))
        }
        if let seat = EditorSeatRegistry.shared
            .currentMemoId {
            return .failure(BridgeToolError(
                code: "device_busy",
                message: "memo \(seat) is open in "
                    + "the editor; the driver does "
                    + "not preempt user editing"))
        }
        if let menu = UITestRegistry.shared.entry(
            id: "editor.menuPanel", instance: "-"),
           menu.state["open"]?() == "true" {
            return .failure(BridgeToolError(
                code: "device_busy",
                message: "an editor overlay is open"))
        }
        let runId = UUID().uuidString
            .prefix(8).lowercased()
            + "-" + String(UUID().uuidString
                .prefix(4)).lowercased()
        let job = UITestJob(
            runId: runId, scenario: scenario)
        job.grades = def.grades
        jobs[runId] = job
        jobOrder.append(runId)
        while jobOrder.count > 5 {
            let old = jobOrder.removeFirst()
            if old != runId { jobs[old] = nil }
        }
        activeRunId = runId
        DiagLog.shared.log(.info,
            "UITEST run begin run=\(jobShort(runId)) "
            + "scenario=\(scenario)")
        // 实况挂点（权限批 §5.3）：驱动核执行开始
        // 起实况（非两段提交发 token 时），步进在
        // runSteps 更新、终态在 finish 收口。
        job.liveId = MomentLiveOps.shared.start(
            kind: .scenario,
            title: Lang.t("liveops.scenario"),
            step: scenario,
            total: def.steps().count)
        // 桥实况调度钩子（fix_live_activity_
        // scheduling）：UITest 作业是异步工作区
        // 间——受理点记 began、finish 入口记
        // ended（与场景引擎同例），桥实况覆盖
        // 作业全程而非 uitest_run 调用的一瞬。
        MomentLiveOps.shared.bridgeWorkBegan(
            label: "uitest:\(scenario)",
            title: Lang.t("liveops.bridge_session"),
            detail: BridgeCoordinator.shared
                .bridgeLiveDetail)
        setup(job: job, library: library, def: def)
        return .success(runId)
    }

    func jobShort(_ runId: String) -> String {
        String(runId.prefix(8))
    }

}
#endif

// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 设置场景步段族（桥/语言/备份手势）──
// 自 MomentBridgeUITestSettings.swift 按作用拆分迁入（只移不改）；
// UITestScenarioSettings 的 extension：桥区/语言/备份手势与 DT/退出步段。

import Foundation
import SwiftUI
import UIKit

extension UITestScenarioSettings {
    /// 桥区结构读（SET-06 抽样；P-07 后经
    /// 高级页两跳：根 openAdvanced → 高级页
    /// openBridge，回根两级 dismiss）。
    static func bridgeStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "bridge section read") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let settings = ctx.surface(
                "settings.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "settings.view"
                done(out)
                return
            }
            settings.actions["openAdvanced"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("settings.advanced")
                    != nil
            } done: { okA in
                out.assertions.append(a(
                    "advanced_page_present", okA,
                    "settings.advanced registered",
                    okA ? "present" : "missing"))
                guard okA, let advanced = ctx
                    .surface("settings.advanced")
                else {
                    out.ok = false
                    out.note = "advanced surface "
                        + "missing"
                    done(out)
                    return
                }
                advanced.actions["openBridge"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("settings.bridge")
                    != nil
            } done: { ok in
                out.assertions.append(a(
                    "bridge_page_present", ok,
                    "settings.bridge registered",
                    ok ? "present" : "missing"))
                out.assertions.append(a(
                    "bridge_state_readable",
                    ctx.state("settings.bridge",
                              "linkState") != nil
                        && ctx.state(
                            "settings.bridge",
                            "scopes") != nil,
                    "linkState + scopes keys",
                    "link="
                    + (ctx.state(
                        "settings.bridge",
                        "linkState") ?? "none")
                    + " scopes="
                    + (ctx.state(
                        "settings.bridge",
                        "scopes") ?? "none")))
                // 回根驱动改判（fix_bridge_
                // return_step4_adjudicate）：
                // 产品返回路径 = 目标页返回钮
                // 的 dismiss()（控制器先行、绑
                // 定随之为 nil）；根面 close-
                // Route 的 route=nil 直写不是
                // 产品路径（全仓产品码零直写
                // nil、唯一处即自检锚自身），
                // 前批「同驱动面」等价声明只
                // 对开页成立、关页自始虚构。
                // 0.9.79 装机实证：场景段三次
                // closeRoute 模型写全落（步
                // 2/3 以 106/207ms 快过、其模
                // 型读 poll 仅写落才成立）而
                // 呈现零回根——SET route 全
                // 段无 (root) 行、页间以直写
                // 覆盖切换、桥页全窗在席；真
                // 人同版逐页 dismiss 返回全
                // 通（每页 (root) 行成对）。
                // 前批 §五决策树首支（无
                // (root) 行 → 回驱动层续查）
                // 就此触发、前批 proven 驱动
                // 等价项撤销，定因全文见报告。
                // 驱动改经桥面条目 dismiss
                // 动作（与返回钮同闭包、单一
                // 来源规则）；判据不放宽：仍
                // 须 rootReached 真回根，另加
                // 同窗 Diag (root) 行见证断言
                // （呈现层事实、与真人成对行
                // 同式）——回根成败仍归本步
                // （fix_bridge_verify_
                // followups 口径沿用：在此红、
                // 不推下一步误报）。
                // P-07 随迁（2026-12-03）：桥面
                // 自根数据组收进高级页——开页改
                // 两跳（根 openAdvanced、高级页
                // openBridge），回根改两级 dis-
                // miss（桥面 dismiss 回高级页、
                // 高级面 dismiss 回根），恒经目
                // 的面 dismiss 本人（产品返回路
                // 径口径不变）；判据不放宽：仍须
                // rootReached 真回根 + 同窗
                // (root) 行见证，中段加高级页回
                // 席断言分账两级。
                guard let bridge = ctx.surface(
                    "settings.bridge") else {
                    out.ok = false
                    out.note = "bridge surface "
                        + "lost before return "
                        + "drive"
                    done(out)
                    return
                }
                bridge.actions["dismiss"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    ctx.surface("settings.advanced")
                        != nil
                        && ctx.surface(
                            "settings.bridge") == nil
                } done: { mid in
                    out.assertions.append(a(
                        "bridge_returned_to_advanced",
                        mid,
                        "back at advanced page "
                        + "after bridge leg",
                        witnessText(ctx)))
                    guard mid, let advancedBack =
                        ctx.surface(
                            "settings.advanced") else {
                        out.ok = false
                        out.note = "advanced surface "
                            + "lost before root "
                            + "return drive"
                        done(out)
                        return
                    }
                    advancedBack.actions["dismiss"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    rootReached(ctx)
                } done: { back in
                    out.assertions.append(a(
                        "bridge_returned_to_root",
                        back,
                        "returned to settings "
                        + "root after leg",
                        witnessText(ctx)))
                    let diagRoot = ctx
                        .windowEntries()
                        .contains {
                            $0.text
                                == "SET route ->(root)"
                        }
                    out.assertions.append(a(
                        "return_diag_witness",
                        diagRoot,
                        "SET route ->(root) "
                        + "in step window",
                        diagRoot ? "seen"
                            : "missing"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
                }
            }
            }
        }
    }

    /// 回根前置（fix_bridge_verify_
    /// followups）：根面不在席或 route 非空
    /// 时先经根面 closeRoute 驱动回根、轮询
    /// 落定（根面在席且 route="")才回 true；
    /// 供语言腿在前步停子页时自愈、失败归
    /// 本步而非误报 surface_missing。
    /// 判定不放宽（fix_settings_bridge_
    /// root_witness 续）：语言腿须经根面条
    /// 目本体驱动，故仍以面在席且 route=""
    /// 为准；但失败时把见证三元组与
    /// rootReached 判定一并留痕——已回根
    /// 而面缺席（仪器态）与未回根（app
    /// 态）在步记录里可分，不再同文混报。
    static func ensureSettingsRoot(
        _ ctx: UITestRunContext,
        done: @escaping (Bool) -> Void) {
        if ctx.surface("settings.view") != nil,
           ctx.state("settings.view", "route")
            == "" {
            done(true)
            return
        }
        ctx.surface("settings.view")?
            .actions["closeRoute"]?(nil)
        ctx.poll(timeoutMs: 5000) {
            ctx.surface("settings.view") != nil
                && ctx.state("settings.view",
                             "route") == ""
        } done: { ok in
            if !ok {
                DiagLog.shared.log(.warn,
                    "UITEST settings root "
                    + "unreached witness "
                    + witnessText(ctx)
                    + " rootReached="
                    + (rootReached(ctx)
                        ? "1" : "0"))
            }
            done(ok)
        }
    }

    /// 语言呈现腿（SET-09 UI 腿）：行本体即
    /// LangStore.apply —— 景内直调同体，切后
    /// 设置根面 lang 状态与文案查表同变，随
    /// 即按原态（跟随系统/固定）恢复。
    static func languageStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "language presentation leg") {
            ctx, done in
            var out = UITestStepOutcome()
            // 回根前置（fix_bridge_verify_
            // followups）：前步停在子页时先
            // 回根面再进语言腿——旧形态直取
            // 根面、缺失即以 surface_missing
            // 误报在本步（实为前步导航时序）。
            ensureSettingsRoot(ctx) { rooted in
            guard rooted, let settings = ctx
                .surface("settings.view") else {
                out.ok = false
                // note 带见证（fix_settings_
                // bridge_root_witness）：与
                // ensureSettingsRoot 的 Diag
                // 留痕同读——rootReached=1 而
                // 面缺席为仪器态、余为 app 未
                // 回根，两类不混报。
                out.note = "settings root not "
                    + "reached before language "
                    + "leg; witness: "
                    + witnessText(ctx)
                done(out)
                return
            }
            settings.actions["openLanguage"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("settings.view",
                          "route") == "language"
            } done: { ok in
                out.assertions.append(a(
                    "language_page", ok,
                    "route=language",
                    ctx.state("settings.view",
                        "route") ?? "none"))
                let store = LangStore.shared
                let origCode = store.code
                let origFollow = store.followSystem
                let origTitle = Lang.t(
                    "settings.title")
                let target = origCode == "en-US"
                    ? "zh-CN" : "en-US"
                store.apply(target)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("settings.view",
                              "lang") == target
                        && Lang.t("settings.title")
                            != origTitle
                } done: { ok2 in
                    out.assertions.append(a(
                        "lang_switch_renders", ok2,
                        "lang=\(target), title "
                        + "changed",
                        "lang="
                        + (ctx.state(
                            "settings.view",
                            "lang") ?? "none")
                        + " title="
                        + Lang.t(
                            "settings.title")))
                    if origFollow {
                        store.applyFollowSystem()
                    } else {
                        store.apply(origCode)
                    }
                    ctx.poll(timeoutMs: 5000) {
                        ctx.state("settings.view",
                                  "lang")
                            == origCode
                    } done: { ok3 in
                        out.assertions.append(a(
                            "lang_restored", ok3,
                            "lang=\(origCode)",
                            ctx.state(
                                "settings.view",
                                "lang") ?? "none"))
                        settings.actions[
                            "closeRoute"]?(nil)
                        ctx.poll(
                            timeoutMs: 5000) {
                            ctx.state(
                                "settings.view",
                                "route") == ""
                        } done: { _ in
                            out.ok = out.assertions
                                .allSatisfy {
                                    $0.pass
                                }
                            done(out)
                        }
                    }
                }
            }
            }
        }
    }

    /// 语言即时刷新腿（fix_i18n_live_refresh）：
    /// 展开文字大小块状态下经 LangStore.apply
    /// 直调两跳（现语言 → 异语言 → 回原），逐跳
    /// 以渲染探针回读断言（非查表对账）：展开块
    /// 七槽渲染串 = 当前语言值；手势页在页内直
    /// 切即时跟随；首页首组头渲染串经键映射对
    /// 账；FontHub 派生三读（legibility / 有效
    /// 类别 / App 档归属）两跳前后不漂移。收尾
    /// 恢复原语言态与原展开态。
    static func languageLiveRefreshStep()
        -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "language live refresh leg") {
            ctx, done in
            var out = UITestStepOutcome()
            ensureSettingsRoot(ctx) { rooted in
            guard rooted,
                  let settings = ctx.surface(
                    "settings.view"),
                  ctx.surface("settings.textsize")
                    != nil
            else {
                out.ok = false
                out.note = "settings root or "
                    + "textsize surface missing; "
                    + "witness: "
                    + witnessText(ctx)
                done(out)
                return
            }
            let store = LangStore.shared
            let origCode = store.code
            let origFollow = store.followSystem
            let hop = origCode == "ko-KR"
                ? "zh-CN" : "ko-KR"
            // 字体派生基线（FontHub 单点三读，
            // 挂 settings.textsize 面——[95] 引用
            // 面纪律，场景侧不直引 FontHub 档位）。
            let fontKeys = ["fontLegibility",
                            "fontCategory",
                            "fontOverride"]
            let fontBase = fontKeys.map {
                ctx.state("settings.textsize", $0)
                    ?? "none"
            }
            // 展开块七槽的期望键（value 槽随 App
            // 档归属派生，与 TextSizeRow.valueText
            // 同口径经 TextSizeLadder 映射）。
            let slots: [(slot: String, key: String)] = [
                ("title", "settings.font_size"),
                ("systemNote",
                 "settings.font_system_note"),
                ("appNote", "settings.font_app_note"),
                ("follow", "settings.follow_system"),
                ("more", "settings.font_more"),
                ("min", "settings.font_min_label"),
                ("max", "settings.font_max_label"),
            ]
            func expected(_ key: String) -> String {
                Lang.t(key)
            }
            func valueExpected() -> String {
                // App 档归属经面状态回读（rawValue
                // → 类别 → 档位名键，与行本体
                // valueText 同映射）。
                let ovrRaw = ctx.state(
                    "settings.textsize",
                    "fontOverride") ?? "system"
                // 显式 Optional 承接（与 FontHub
                // 复原同式：rawValue 初始化的可
                // 失败性随 SDK 口径）。
                let parsed: UIContentSizeCategory?
                    = UIContentSizeCategory(
                        rawValue: ovrRaw)
                if ovrRaw != "system",
                   let cat = parsed {
                    return Lang.t(TextSizeLadder
                        .nameKey(for: cat))
                }
                return Lang.t("settings.follow_system")
            }
            func slotsMatch() -> Bool {
                for s in slots {
                    if ctx.state("settings.textsize",
                                 s.slot)
                        != expected(s.key) {
                        return false
                    }
                }
                return ctx.state("settings.textsize",
                                 "value")
                    == valueExpected()
            }
            func slotAsserts(_ prefix: String) {
                for s in slots {
                    let rendered = ctx.state(
                        "settings.textsize", s.slot)
                        ?? "none"
                    out.assertions.append(a(
                        "\(prefix)_\(s.slot)",
                        rendered == expected(s.key),
                        expected(s.key), rendered))
                }
                let rv = ctx.state(
                    "settings.textsize", "value")
                    ?? "none"
                out.assertions.append(a(
                    "\(prefix)_value",
                    rv == valueExpected(),
                    valueExpected(), rv))
            }
            func fontAsserts(_ name: String) {
                let now = fontKeys.map {
                    ctx.state("settings.textsize", $0)
                        ?? "none"
                }
                out.assertions.append(a(
                    name, now == fontBase,
                    fontBase.joined(separator: "/"),
                    now.joined(separator: "/")))
            }
            // 首页首组头键映射（现语言下建表：
            // 渲染串 → 键/参数，跳后按同键在新
            // 语言求期望）。
            struct GroupCand {
                let key: String
                let arg: (String, String)?
            }
            var groupByRendered: [String: GroupCand]
                = [:]
            for k in ["group.pinned", "group.today",
                      "group.yesterday", "group.week",
                      "group.month"] {
                groupByRendered[Lang.t(k)]
                    = GroupCand(key: k, arg: nil)
            }
            for m in 1...12 {
                groupByRendered[Lang.tf(
                    "group.month_of_year",
                    ["m": "\(m)"])] = GroupCand(
                        key: "group.month_of_year",
                        arg: ("m", "\(m)"))
            }
            for y in 2019...2031 {
                groupByRendered[Lang.tf(
                    "group.year",
                    ["y": "\(y)"])] = GroupCand(
                        key: "group.year",
                        arg: ("y", "\(y)"))
            }
            let homeBase = ctx.state(
                "home.view",
                "firstGroupTitleRendered") ?? ""
            let wasExpanded = ctx.state(
                "settings.textsize", "expanded")
                == "true"
            if !wasExpanded {
                ctx.surface("settings.textsize")?
                    .actions["toggleExpand"]?(nil)
            }
            ctx.poll(timeoutMs: 5000) {
                ctx.state("settings.textsize",
                          "expanded") == "true"
                    && slotsMatch()
            } done: { ok0 in
                out.assertions.append(a(
                    "ts_expand_settled", ok0,
                    "expanded + slots at \(origCode)",
                    "expanded="
                    + (ctx.state("settings.textsize",
                                 "expanded") ?? "none")))
                slotAsserts("ts_base")
                store.apply(hop)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("settings.view",
                              "lang") == hop
                        && slotsMatch()
                } done: { ok1 in
                    out.assertions.append(a(
                        "ts_hop_settled", ok1,
                        "slots follow \(hop)",
                        "lang="
                        + (ctx.state("settings.view",
                                     "lang") ?? "none")))
                    slotAsserts("ts_hop")
                    fontAsserts("font_stable_hop")
                    // 首页首组头（跳后）：按基线
                    // 键映射在新语言求期望对账。
                    let homeHop = ctx.state(
                        "home.view",
                        "firstGroupTitleRendered")
                        ?? ""
                    if homeBase.isEmpty {
                        out.assertions.append(a(
                            "home_group_hop", true,
                            "no groups (absent)",
                            "absent"))
                    } else if let cand
                        = groupByRendered[homeBase] {
                        let exp = cand.arg.map {
                            Lang.tf(cand.key,
                                    [$0.0: $0.1])
                        } ?? Lang.t(cand.key)
                        out.assertions.append(a(
                            "home_group_hop",
                            homeHop == exp,
                            exp, homeHop))
                    } else {
                        out.assertions.append(a(
                            "home_group_hop", false,
                            "known group title form",
                            homeBase))
                    }
                    settings.actions[
                        "openGestures"]?(nil)
                    ctx.poll(timeoutMs: 5000) {
                        ctx.state("settings.view",
                                  "route")
                            == "gestures"
                            && ctx.state(
                                "settings.gestures",
                                "firstRowRendered")
                                == Lang.t(
                                    "gestures.swipe_name")
                    } done: { ok2 in
                        out.assertions.append(a(
                            "gestures_rendered_hop",
                            ok2,
                            Lang.t(
                                "gestures.swipe_name"),
                            ctx.state(
                                "settings.gestures",
                                "firstRowRendered")
                                ?? "none"))
                        if origFollow {
                            store.applyFollowSystem()
                        } else {
                            store.apply(origCode)
                        }
                        ctx.poll(timeoutMs: 5000) {
                            ctx.state("settings.view",
                                      "lang")
                                == origCode
                                && ctx.state(
                                    "settings.gestures",
                                    "firstRowRendered")
                                    == Lang.t(
                                        "gestures.swipe_name")
                        } done: { ok3 in
                            out.assertions.append(a(
                                "gestures_live_restore",
                                ok3,
                                Lang.t(
                                    "gestures.swipe_name"),
                                ctx.state(
                                    "settings.gestures",
                                    "firstRowRendered")
                                    ?? "none"))
                            settings.actions[
                                "closeRoute"]?(nil)
                            ctx.poll(
                                timeoutMs: 5000) {
                                ctx.state(
                                    "settings.view",
                                    "route") == ""
                                    && slotsMatch()
                            } done: { ok4 in
                                out.assertions.append(a(
                                    "ts_restore_settled",
                                    ok4,
                                    "slots back at "
                                    + origCode,
                                    "lang="
                                    + (ctx.state(
                                        "settings.view",
                                        "lang")
                                        ?? "none")))
                                slotAsserts(
                                    "ts_restored")
                                fontAsserts(
                                    "font_stable_restored")
                                let homeBack = ctx
                                    .state(
                                        "home.view",
                                        "firstGroupTitleRendered")
                                    ?? ""
                                out.assertions.append(a(
                                    "home_group_restored",
                                    homeBack == homeBase,
                                    homeBase, homeBack))
                                if !wasExpanded {
                                    ctx.surface(
                                        "settings.textsize")?
                                        .actions[
                                            "toggleExpand"]?(
                                                nil)
                                }
                                out.ok = out.assertions
                                    .allSatisfy {
                                        $0.pass
                                    }
                                done(out)
                            }
                        }
                    }
                }
            }
            }
        }
    }

    /// 备份状态腿（SET-07）+ 手势页抽样
    /// （SET-10）+ DT 现档抽样（GLB-04）。
    static func backupGesturesDtStep()
        -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "backup leg + gestures + DT "
                + "sampling") { ctx, done in
            var out = UITestStepOutcome()
            guard let settings = ctx.surface(
                "settings.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "settings.view"
                done(out)
                return
            }
            settings.actions["openBackup"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("settings.backup")
                    != nil
            } done: { ok in
                out.assertions.append(a(
                    "backup_page_leg", ok,
                    "settings.backup registered",
                    "memoCount="
                    + (ctx.state(
                        "settings.backup",
                        "memoCount") ?? "none")
                    + " lastExportTs="
                    + (ctx.state(
                        "settings.backup",
                        "lastExportTs")
                        ?? "none")))
                settings.actions[
                    "closeRoute"]?(nil)
                settings.actions[
                    "openGestures"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    (Int(ctx.state(
                        "settings.gestures",
                        "rows") ?? "") ?? 0) > 0
                } done: { ok2 in
                    out.assertions.append(a(
                        "gestures_rows", ok2,
                        "rows>0",
                        ctx.state(
                            "settings.gestures",
                            "rows") ?? "none"))
                    settings.actions[
                        "closeRoute"]?(nil)
                    // GLB-04 现档抽样：类目可
                    // 读 + 设置面在该档下仍可
                    // 达（帧关系深断言归真机
                    // 大档抽样，见 grades）。
                    let cat = UITraitCollection
                        .current
                        .preferredContentSizeCategory
                    out.assertions.append(a(
                        "dt_category_sampling",
                        !cat.rawValue.isEmpty
                            && ctx.surface(
                                "settings.view")
                                != nil,
                        "category readable",
                        cat.rawValue))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 退出设置回首页。
    static func exitStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "exit settings") { ctx, done in
            var out = UITestStepOutcome()
            guard let home = ctx.surface(
                "home.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "home.view"
                done(out)
                return
            }
            home.actions["closeDest"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("home.view", "dest")
                    == ""
            } done: { ok in
                out.assertions.append(a(
                    "back_home", ok,
                    "dest empty",
                    ctx.state("home.view",
                        "dest") ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}
#endif

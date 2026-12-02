// ── 桥内 UI 自检驱动 · 点按矩阵/设置场景与桥工具面 ──
// 自 MomentBridgeUITest.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

// ── image_area_tap_matrix（EDT-65，fix_image_
// area_tap_matrix；门禁统一改判 fix_image_
// edit_gate_uniform）──
// 六图面 × 状态（空/成图/失败）× 语境（常态/
// 卡编辑态）的可达格逐格一腿：经 editor.
// blockRow 注册面动作（tapFace/tapTile/
// tapEmptyTile/tapAddBar——与各图面手势同调
// MomentImageFace 分流入口，单一来源规则）触
// 发后轮询可观测锚：图片页在席（image.view）/
// 选图旗（replace/galleryAdd/galleryReplace
// 三组模型旗）/惰性（全旗落 + 无呈面）。失败
// 格先等图面落 failed 再触发（面未渲染时前
// 提记 not_rendered、不断言——惰性渲染下该格
// 的呈现面前提不在本景证据面，分流断言恒
// 立）。命中投递不在证据面（文件头纪律）：
// 本景证分流同体与锚，命中形归 verify [85]
// TM85 源码锁、真实 tap 归 §7 装机格终判。
enum UITestScenarioTapMatrix {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    enum Expect: Equatable {
        case page
        case replacePicker
        case galleryAdd
        case galleryReplace(Int)
        case none
    }

    static let missing = "att-uitest-missing"

    static func hasSrc(_ b: BlockState) -> Bool {
        b.fileId != nil || b.imageURL != nil
    }

    static func galleryItems(_ b: BlockState)
        -> [[String: Any]] {
        (b.node["attrs"] as? [String: Any])?["items"]
            as? [[String: Any]] ?? []
    }

    static func steps() -> [UITestStep] {
        let fids = UITestFixtureTemplate.mediaFids
        var out: [UITestStep] = [
            UITestShared.openStep(),
        ]
        // ── 单图块 ──
        out.append(leg(
            "image_ready_normal",
            find: { $0.type == "image"
                && $0.fileId == fids[0] },
            edit: false, action: "tapFace",
            expect: .page))
        out.append(leg(
            "image_ready_edit",
            find: { $0.type == "image"
                && $0.fileId == fids[0] },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "image_empty_normal",
            find: { $0.type == "image"
                && !hasSrc($0) },
            edit: false, action: "tapFace",
            expect: .none))
        out.append(leg(
            "image_empty_edit",
            find: { $0.type == "image"
                && !hasSrc($0) },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "image_failed_normal",
            find: { $0.type == "image"
                && $0.fileId == missing },
            edit: false, action: "tapFace",
            expect: .page, failedFace: "image.block"))
        out.append(leg(
            "image_failed_edit",
            find: { $0.type == "image"
                && $0.fileId == missing },
            edit: true, action: "tapFace",
            expect: .replacePicker,
            failedFace: "image.block"))
        // ── 画廊（瓦/空瓦/操作条）──
        out.append(leg(
            "gallery_tile0_normal",
            find: { $0.type == "gallery"
                && galleryItems($0).count == 2 },
            edit: false, action: "tapTile",
            param: 0, expect: .page))
        out.append(leg(
            "gallery_tile1_edit",
            find: { $0.type == "gallery"
                && galleryItems($0).count == 2 },
            edit: true, action: "tapTile",
            param: 1, expect: .galleryReplace(1)))
        out.append(leg(
            "gallery_empty_edit",
            find: { $0.type == "gallery"
                && galleryItems($0).isEmpty },
            edit: true, action: "tapEmptyTile",
            expect: .galleryAdd))
        out.append(leg(
            "gallery_empty_normal",
            find: { $0.type == "gallery"
                && galleryItems($0).isEmpty },
            edit: false, action: "tapEmptyTile",
            expect: .none))
        out.append(leg(
            "gallery_addbar_edit",
            find: { $0.type == "gallery"
                && galleryItems($0).count == 2 },
            edit: true, action: "tapAddBar",
            expect: .galleryAdd))
        // ── 图文卡 ──
        out.append(leg(
            "card_ready_normal",
            find: { $0.type == "imgTextCard"
                && $0.fileId == fids[1] },
            edit: false, action: "tapFace",
            expect: .page))
        out.append(leg(
            "card_ready_edit",
            find: { $0.type == "imgTextCard"
                && $0.fileId == fids[1] },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "card_empty_edit",
            find: { $0.type == "imgTextCard"
                && !hasSrc($0) },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "card_empty_normal",
            find: { $0.type == "imgTextCard"
                && !hasSrc($0) },
            edit: false, action: "tapFace",
            expect: .none))
        out.append(leg(
            "card_failed_edit",
            find: { $0.type == "imgTextCard"
                && $0.fileId == missing },
            edit: true, action: "tapFace",
            expect: .replacePicker,
            failedFace: "image.imgtext"))
        out.append(leg(
            "card_failed_normal",
            find: { $0.type == "imgTextCard"
                && $0.fileId == missing },
            edit: false, action: "tapFace",
            expect: .page,
            failedFace: "image.imgtext"))
        // ── 图文行（empty_edit = 用户实报格）──
        out.append(leg(
            "row_ready_normal",
            find: { $0.type == "imageTextRow"
                && $0.fileId == fids[2] },
            edit: false, action: "tapFace",
            expect: .page))
        out.append(leg(
            "row_ready_edit",
            find: { $0.type == "imageTextRow"
                && $0.fileId == fids[2] },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "row_empty_edit",
            find: { $0.type == "imageTextRow"
                && !hasSrc($0) },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "row_empty_normal",
            find: { $0.type == "imageTextRow"
                && !hasSrc($0) },
            edit: false, action: "tapFace",
            expect: .none))
        out.append(leg(
            "row_failed_edit",
            find: { $0.type == "imageTextRow"
                && $0.fileId == missing },
            edit: true, action: "tapFace",
            expect: .replacePicker,
            failedFace: "image.imgtext"))
        out.append(leg(
            "row_failed_normal",
            find: { $0.type == "imageTextRow"
                && $0.fileId == missing },
            edit: false, action: "tapFace",
            expect: .page,
            failedFace: "image.imgtext"))
        // ── 附件单图面（无卡编辑语境）──
        out.append(leg(
            "attachment_single_normal",
            find: { $0.type == "attachment" },
            edit: false, action: "tapFace",
            expect: .page))
        out.append(UITestShared.closeStep())
        return out
    }

    /// 一腿：置语境（卡编辑态按腿设/清）+ 清选
    /// 图旗 → （失败格先等面前提）→ 经注册面动
    /// 作触发分流入口 → 轮询期望锚。
    static func leg(
        _ label: String,
        find: @escaping (BlockState) -> Bool,
        edit: Bool,
        action: String,
        param: Double? = nil,
        expect: Expect,
        failedFace: String? = nil
    ) -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: label) { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let block = ed.blocks.first(
                    where: find)
            else {
                out.ok = false
                out.note = "leg target missing: "
                    + label
                done(out)
                return
            }
            ed.cardEditBlockId = edit
                ? block.id : nil
            ed.showReplacePicker = false
            ed.replaceImageBlockId = nil
            ed.showGalleryAddPicker = false
            ed.showGalleryReplacePicker = false
            ed.galleryPickBlockId = nil
            let invoke = {
                guard let row = UITestRegistry
                        .shared.entry(
                            id: "editor.blockRow",
                            instance: block.id),
                      let act = row.actions[action]
                else {
                    out.ok = false
                    out.note = "surface/action "
                        + "missing: " + action
                    done(out)
                    return
                }
                act(param)
                pollExpect(ctx, ed: ed, block: block,
                           expect: expect) {
                    ok, actual in
                    out.assertions.append(a(
                        label, ok,
                        expectText(expect),
                        actual))
                    if expect == .page {
                        closePage(ctx) { ok2 in
                            out.assertions.append(a(
                                label + "_close",
                                ok2,
                                "image.view gone",
                                ok2 ? "gone"
                                    : "present"))
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    } else {
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
            if let failedFace {
                // 失败前提：面已注册且落 failed；
                // 面未渲染（惰性布局未及）记
                // not_rendered 不断言、仍触发分
                // 流（分流不依赖呈现面）；面在册
                // 却恒不落 failed 为真红。
                let entry = UITestRegistry.shared
                    .entry(id: failedFace,
                           instance: block.id)
                guard let entry else {
                    out.assertions.append(a(
                        label + "_premise", true,
                        "failed or not_rendered",
                        "not_rendered"))
                    invoke()
                    return
                }
                ctx.poll(timeoutMs: 6000) {
                    entry.state["failed"]?()
                        == "true"
                } done: { okF in
                    out.assertions.append(a(
                        label + "_premise", okF,
                        "face failed=true",
                        okF ? "failed"
                            : "not_failed"))
                    if okF {
                        invoke()
                    } else {
                        out.ok = false
                        done(out)
                    }
                }
            } else {
                invoke()
            }
        }
    }

    static func expectText(_ e: Expect) -> String {
        switch e {
        case .page: return "image.view present"
        case .replacePicker:
            return "replace picker for block"
        case .galleryAdd:
            return "gallery add picker for block"
        case .galleryReplace(let ix):
            return "gallery replace picker ix=\(ix)"
        case .none:
            return "no picker, no page"
        }
    }

    static func pollExpect(
        _ ctx: UITestRunContext,
        ed: EditorModel,
        block: BlockState,
        expect: Expect,
        done: @escaping (Bool, String) -> Void
    ) {
        switch expect {
        case .page:
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("image.view") != nil
            } done: { ok in
                done(ok, ok ? "present" : "absent")
            }
        case .replacePicker:
            ctx.poll(timeoutMs: 5000) {
                ed.showReplacePicker
                    && ed.replaceImageBlockId
                        == block.id
            } done: { ok in
                done(ok,
                     "show=\(ed.showReplacePicker) "
                     + "target="
                     + (ed.replaceImageBlockId
                        ?? "nil"))
            }
        case .galleryAdd:
            ctx.poll(timeoutMs: 5000) {
                ed.showGalleryAddPicker
                    && ed.galleryPickBlockId
                        == block.id
            } done: { ok in
                done(ok,
                     "show=\(ed.showGalleryAddPicker) "
                     + "target="
                     + (ed.galleryPickBlockId
                        ?? "nil"))
            }
        case .galleryReplace(let ix):
            ctx.poll(timeoutMs: 5000) {
                ed.showGalleryReplacePicker
                    && ed.galleryPickBlockId
                        == block.id
                    && ed.galleryReplaceIndex == ix
            } done: { ok in
                done(ok,
                     "show="
                     + "\(ed.showGalleryReplacePicker) "
                     + "ix="
                     + (ed.galleryReplaceIndex
                        .map(String.init) ?? "nil"))
            }
        case .none:
            // 惰性腿：给分流一个充分窗口后读全旗
            // 与呈面——任一动作为红。
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.8) {
                let clean = !ed.showReplacePicker
                    && !ed.showGalleryAddPicker
                    && !ed.showGalleryReplacePicker
                    && ed.imageTarget == nil
                    && ctx.surface("image.view")
                        == nil
                done(clean,
                     clean ? "inert"
                        : "acted: imgTarget="
                          + "\(ed.imageTarget != nil)")
            }
        }
    }

    /// 图片页腿收尾：经 image.view 注册面 close
    /// 同体关页（与 ImagePage 景同路），等在席
    /// 注销。
    static func closePage(
        _ ctx: UITestRunContext,
        done: @escaping (Bool) -> Void
    ) {
        guard let page = ctx.surface("image.view")
        else {
            done(false)
            return
        }
        page.actions["close"]?(nil)
        ctx.poll(timeoutMs: 5000) {
            ctx.surface("image.view") == nil
        } done: { ok in done(ok) }
    }
}

// ── settings_surface_roundtrip（SET 群 + GLB-04）──

enum UITestScenarioSettings {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            enterStructureStep(),
            weatherStep(),
            diagStep(),
            bridgeStep(),
            languageStep(),
            languageLiveRefreshStep(),
            backupGesturesDtStep(),
            exitStep(),
        ]
    }

    /// 进设置（头像同体）+ 分组结构（SET-01）。
    static func enterStructureStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "enter settings + sections") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let home = ctx.surface(
                "home.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "home.view"
                done(out)
                return
            }
            home.actions["tapAvatar"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("settings.view")
                    != nil
                    && ctx.state("settings.view",
                                 "route") == ""
            } done: { ok in
                out.assertions.append(a(
                    "settings_root", ok,
                    "settings.view at root",
                    "route="
                    + (ctx.state("settings.view",
                        "route") ?? "none")))
                out.assertions.append(a(
                    "sections_present",
                    ctx.state("settings.view",
                              "sections")
                        == "appearance,data,"
                        + "gestures,about",
                    "4 sections",
                    ctx.state("settings.view",
                        "sections") ?? "none"))
                out.assertions.append(a(
                    "version_readable",
                    !(ctx.state("settings.view",
                        "version") ?? "").isEmpty,
                    "non-empty",
                    ctx.state("settings.view",
                        "version") ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 天气 UI 路径（SET-03/04）：两槽来源读；
    /// 自填腿只在 qweather 无用户自填 key 时
    /// 跑（有则跳过写入段——不毁用户 key）：
    /// setText 假 key → custom → clear → 回
    /// 初始来源。
    static func weatherStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "weather fields roundtrip") {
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
            settings.actions["openWeather"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("settings.view",
                          "route") == "weather"
                    && UITestRegistry.shared
                        .entry(
                            id: "settings.weather",
                            instance: "qweather")
                        != nil
            } done: { ok in
                out.assertions.append(a(
                    "weather_page", ok,
                    "route=weather + fields",
                    "route="
                    + (ctx.state("settings.view",
                        "route") ?? "none")))
                func wstate(
                    _ inst: String, _ key: String
                ) -> String? {
                    UITestRegistry.shared.entry(
                        id: "settings.weather",
                        instance: inst)?
                        .state[key]?()
                }
                let qw0 = wstate(
                    "qweather", "source") ?? ""
                let cy0 = wstate(
                    "caiyun", "source") ?? ""
                out.assertions.append(a(
                    "sources_readable",
                    !qw0.isEmpty && !cy0.isEmpty,
                    "both sources non-empty",
                    "qw=\(qw0) cy=\(cy0)"))
                func closeRoute(
                    _ finish: @escaping () -> Void
                ) {
                    settings.actions[
                        "closeRoute"]?(nil)
                    ctx.poll(timeoutMs: 5000) {
                        ctx.state("settings.view",
                                  "route") == ""
                    } done: { _ in finish() }
                }
                guard qw0 != "custom",
                      let field = UITestRegistry
                        .shared.entry(
                            id: "settings.weather",
                            instance: "qweather")
                else {
                    out.assertions.append(a(
                        "custom_key_leg",
                        true,
                        "skipped: user custom "
                        + "key present",
                        "source=\(qw0)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    closeRoute { done(out) }
                    return
                }
                field.setText?(
                    "uitestdummykey0000000000000000")
                ctx.poll(timeoutMs: 5000) {
                    wstate("qweather",
                           "hasCustom") == "true"
                } done: { ok2 in
                    out.assertions.append(a(
                        "set_custom_via_ui", ok2,
                        "hasCustom=true",
                        wstate("qweather",
                            "hasCustom") ?? "none"))
                    field.actions["clear"]?(nil)
                    ctx.poll(timeoutMs: 5000) {
                        wstate("qweather",
                               "source") == qw0
                    } done: { ok3 in
                        out.assertions.append(a(
                            "clear_restores_source",
                            ok3,
                            "source=\(qw0)",
                            wstate("qweather",
                                "source")
                                ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        closeRoute { done(out) }
                    }
                }
            }
        }
    }

    /// 诊断页（SET-05 UI 腿 + SET-11 状态腿）
    /// 与日志页抽样（SET-12）。
    static func diagStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "diag autodel + log page") {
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
            settings.actions["openDiag"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("settings.diag")
                    != nil
            } done: { ok in
                guard ok, let diag = ctx.surface(
                    "settings.diag") else {
                    out.ok = false
                    out.note = "diag page missing"
                    done(out)
                    return
                }
                let before = ctx.state(
                    "settings.diag", "autodel")
                    ?? ""
                out.assertions.append(a(
                    "diag_list_present",
                    (Int(ctx.state(
                        "settings.diag",
                        "todayCount") ?? "") ?? 0)
                        > 0,
                    "todayCount>0",
                    ctx.state("settings.diag",
                        "todayCount") ?? "none"))
                diag.actions["toggleAutodel"]?(
                    before == "true" ? 0 : 1)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("settings.diag",
                              "autodel")
                        == (before == "true"
                            ? "false" : "true")
                } done: { ok2 in
                    out.assertions.append(a(
                        "autodel_flips_via_ui", ok2,
                        "autodel != \(before)",
                        ctx.state("settings.diag",
                            "autodel") ?? "none"))
                    diag.actions["toggleAutodel"]?(
                        before == "true" ? 1 : 0)
                    ctx.poll(timeoutMs: 5000) {
                        ctx.state("settings.diag",
                                  "autodel")
                            == before
                    } done: { ok3 in
                        out.assertions.append(a(
                            "autodel_restored", ok3,
                            "autodel=\(before)",
                            ctx.state(
                                "settings.diag",
                                "autodel") ?? "none"))
                        diag.actions[
                            "openToday"]?(nil)
                        ctx.poll(
                            timeoutMs: 5000) {
                            ctx.state(
                                "settings.diag",
                                "route") == "today"
                                && ctx.surface(
                                    "settings.diaglog")
                                    != nil
                        } done: { ok4 in
                            out.assertions.append(a(
                                "log_page_present",
                                ok4,
                                "route=today + "
                                + "diaglog surface",
                                "route="
                                + (ctx.state(
                                    "settings.diag",
                                    "route")
                                    ?? "none")
                                + " lines="
                                + (ctx.state(
                                    "settings.diaglog",
                                    "lines")
                                    ?? "none")))
                            diag.actions[
                                "closeRoute"]?(nil)
                            settings.actions[
                                "closeRoute"]?(nil)
                            ctx.poll(
                                timeoutMs: 5000) {
                                ctx.state(
                                    "settings.view",
                                    "route") == ""
                            } done: { _ in
                                out.ok = out
                                    .assertions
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

    /// 路由三态读（fix_settings_bridge_
    /// root_witness）：面在席读 route 值；
    /// 面缺席回 surface_absent——与 route
    /// 值域（""/backup/gestures/language/
    /// diag/bridge/weather/permissions）不
    /// 相交的显式令牌。缺席不是路由状态：
    /// 根面条目的 route 闭包恒非空（注册点
    /// 单点），读 nil 只可能是条目缺席；
    /// 旧口径以 ?? "none" 渲染进 route 型
    /// 断言，把仪器缺席伪装成路由读数
    /// （0.9.71 步 5 误报、0.9.74 步 4
    /// route=none 皆此形态）。
    static func routeRead(
        _ ctx: UITestRunContext) -> String {
        guard ctx.surface("settings.view")
            != nil else {
            return "surface_absent"
        }
        return ctx.state("settings.view",
                         "route")
            ?? "surface_absent"
    }

    /// 回根见证（同上）：回根是导航事实，
    /// 须经寿命独立的通道判定，不再单押根
    /// 面条目一条通道——该条目在桥目标呈
    /// 现/退出时段持续缺席已两轮装机实见
    /// （0.9.71 步 5 guard 取不到面、
    /// 0.9.74 步 4 轮询 5s 全灭 + 末读
    /// nil），同跑天气腿覆盖下条目在席读
    /// 数正确，缺席专与桥腿绑定且先于一
    /// 卡式重构存在；导航模型层回根写入
    /// 权威、无回写者（定因全文见报告
    /// fix_settings_bridge_root_witness
    /// .md）。两支各自充分：支一 面在席
    /// 且 route=""（直读、原口径）；支二
    /// 面缺席时旁证合取——桥面已注销（不
    /// 在桥页）且 home dest 仍为 settings
    /// （未被整栈弹回首页）。面在席且
    /// route 非 "" 恒不成立（不放宽）。
    static func rootReached(
        _ ctx: UITestRunContext) -> Bool {
        let r = routeRead(ctx)
        if r == "" { return true }
        guard r == "surface_absent" else {
            return false
        }
        return ctx.surface("settings.bridge")
            == nil
            && ctx.state("home.view", "dest")
                == "settings"
    }

    /// 见证三元组（断言 actual 与失败留痕
    /// 共用）：红时自分类——bridgeSurface
    /// =present 即 app 停在桥页；dest=""
    /// 即设置整栈已被弹回首页；route=
    /// surface_absent 且余两元不指向前
    /// 两者 = 仪器缺席态，待复跑定界。
    static func witnessText(
        _ ctx: UITestRunContext) -> String {
        "route=" + routeRead(ctx)
            + " bridgeSurface="
            + (ctx.surface("settings.bridge")
                != nil ? "present" : "absent")
            + " dest="
            + (ctx.state("home.view", "dest")
                ?? "surface_absent")
    }

    /// 桥区结构读（SET-06 抽样）。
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
            settings.actions["openBridge"]?(nil)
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

// ── 桥工具面（uitest 四件）──

enum BridgeUITestTools {

    static func listSurfaces(
        library: Library?) -> [String: Any] {
        if let library {
            UITestFixtureSweep.noteOrphans(
                in: library)
        }
        let seat = EditorSeatRegistry.shared
        var editorInfo: [String: Any] = [
            "seated": seat.currentMemoId != nil,
        ]
        if let id = seat.currentMemoId {
            editorInfo["memoId"] = id
            if let library,
               let ed = seat.currentEditor {
                editorInfo["dirty"] =
                    BridgeEditorSeat.isDiverged(
                        editor: ed, library: library)
            }
        }
        let surfaces = UITestRegistry.shared.all()
            .sorted { $0.id < $1.id }
            .map { e -> [String: Any] in
                [
                    "id": e.id,
                    "kind": e.kind,
                    "instance": e.instance,
                    "hasFrame":
                        e.frameInWindow() != nil,
                    "actions": e.actions.keys
                        .sorted(),
                    "stateKeys": e.state.keys
                        .sorted(),
                ]
            }
        return [
            "surfaces": surfaces,
            "editor": editorInfo,
        ]
    }

    /// uitest_run 受理：数据面前置门与
    /// dataWriteTools 同序同码（库在位、非只
    /// 读、OPS 未禁桥）——分发器的数据写门只辖
    /// dataWriteTools 集合，本工具的门在此补齐
    /// 且先于驱动并发门（B25-9 检查序）。
    static func run(
        _ args: [String: Any], library: Library?
    ) -> Result<[String: Any], BridgeToolError> {
        guard let library else {
            return .failure(.libraryUnavailable)
        }
        if library.isReadOnly {
            return .failure(BridgeToolError(
                code: "read_only_mode",
                message: "library is open "
                    + "read-only; uitest_run is "
                    + "unavailable"))
        }
        if OpsDirectives.cached()
            .isDisabled(OpsStep.bridge) {
            return .failure(BridgeToolError(
                code: "ops_disabled",
                message: "bridge disabled by ops "
                    + "directive in current cache"))
        }
        guard let scenario = args["scenario"]
                as? String, !scenario.isEmpty else {
            return .failure(.invalidParams(
                "scenario required"))
        }
        switch UITestDriver.shared.begin(
            scenario: scenario, library: library) {
        case .success(let runId):
            return .success([
                "runId": runId,
                "scenario": scenario,
                "acceptedAtMs": Library.epochMs(),
            ])
        case .failure(let e):
            return .failure(e)
        }
    }

    static func getResult(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let runId = args["runId"] as? String,
              !runId.isEmpty else {
            return .failure(.invalidParams(
                "runId required"))
        }
        guard let job = UITestDriver.shared
            .job(runId) else {
            return .failure(.invalidParams(
                "unknown runId: \(runId)"))
        }
        return .success(job.payload())
    }

    /// 量测探针（U2 落地，矩阵 §6.1/§6.4）：
    /// id 校验后委托 UITestProbes（六件，几何
    /// 前提账在其头注）；未知 id 仍回
    /// invalid_params 并列出已装 id。
    static func measure(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let probe = args["probe"] as? String,
              !probe.isEmpty else {
            return .failure(.invalidParams(
                "probe required"))
        }
        guard UITestProbes.ids.contains(probe)
        else {
            return .failure(.invalidParams(
                "unknown probe: \(probe); "
                + "registered: "
                + UITestProbes.ids.joined(
                    separator: ",")))
        }
        let sub = args["args"] as? [String: Any]
            ?? [:]
        return UITestProbes.run(probe, args: sub)
    }
}


// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 首页场景族与拖拽拾起 ──
// 自 MomentBridgeUITest.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

// ── U3 场景：drag_pickup_statemachine ──
// 经 editor.blockRow 面调 DragPress 四入口本
// 体（与识别器回调同一组方法，S3 定案）；断言
// 面 = 模型状态 + 注册面回读 + Diag 行 + 落盘
// 块序。让位量期望以 dragShift 同源公式在景内
// 由实测高推导（期望侧），注册面 rowDragOffset
// 为渲染实值（实测侧），两边对读即机制锁。

enum UITestScenarioDragPickup {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func row(
        _ id: String) -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: "editor.blockRow", instance: id)
    }

    static func rowState(
        _ id: String, _ key: String) -> String? {
        row(id)?.state[key]?()
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            quotePickupFaceStep(),
            dragFlowStep(),
            dropOrderStep(),
            cancelResetStep(),
            menuRoutingStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 拾起引用块（行级面）：拾起态 face 与行盒
    /// 同值断言（P2 景内自给段，EDT-27）+ 菜单
    /// 骑拾起（EDT-30）+ cancel 复位（EDT-25）。
    /// EDT-30 语义改判（2026-12-04）：样式菜单退
    /// 役后 menuShown 所示为删除块单项菜单（转换
    /// 项已零），断言本体（菜单随拾起呈现）不变。
    static func quotePickupFaceStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "pickup quote: face + menu + "
                + "cancel") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let qid = (ctx.store[
                    "blockIdByType"] as? [String:
                        String])?["quote"],
                  let block = ed.blocks.first(
                    where: { $0.id == qid }),
                  let r = row(qid) else {
                out.ok = false
                out.note = "quote row missing"
                done(out)
                return
            }
            ctx.store["quoteId"] = qid
            r.actions["pickup"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ed.draggingId == qid
            } done: { ok in
                out.assertions.append(a(
                    "pickup_state", ok,
                    "draggingId=\(qid)",
                    ed.draggingId ?? "nil"))
                out.assertions.append(a(
                    "menu_rides_pickup",
                    rowState(qid, "menuShown")
                        == "true",
                    "true",
                    rowState(qid, "menuShown")
                        ?? "none"))
                // face 落定后对读（量测两轮一
                // 致由 poll 的连续成立近似：直
                // 读模型通道当前值，容差 0.5）。
                let faceOK =
                    abs(block.faceMinX
                        - block.frameMinX) <= 0.5
                    && abs(block.faceW
                        - block.rowW) <= 0.5
                    && abs(block.faceMinY
                        - block.frameMinY) <= 0.5
                    && abs(block.faceH
                        - block.height) <= 0.5
                out.assertions.append(a(
                    "face_equals_row",
                    faceOK,
                    "face==row ±0.5",
                    "face=(\(block.faceMinX),"
                    + "\(block.faceMinY),"
                    + "\(block.faceW),"
                    + "\(block.faceH)) row=("
                    + "\(block.frameMinX),"
                    + "\(block.frameMinY),"
                    + "\(block.rowW),"
                    + "\(block.height))"))
                out.assertions.append(a(
                    "face_radius_quote",
                    block.faceRadius
                        == Radius.quote,
                    "\(Radius.quote)",
                    "\(block.faceRadius)"))
                r.actions["cancel"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    ed.draggingId == nil
                        && ed.dragDy == 0
                } done: { ok2 in
                    out.assertions.append(a(
                        "cancel_resets", ok2,
                        "draggingId=nil dragDy=0",
                        "draggingId="
                        + (ed.draggingId ?? "nil")
                        + " dragDy=\(ed.dragDy)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 拾起段落 → 拖动：跟手量、菜单自动收起
    /// （>10）、下邻行让位量对读（EDT-26）。菜单
    /// = 删除块单项菜单（2026-12-04 改判，同
    /// quotePickupFaceStep 头注）。
    static func dragFlowStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "pickup paragraph + drag: "
                + "follow/menu/yield") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = (ctx.store[
                    "paragraphIds"]
                    as? [String])?.first,
                  let idx = ed.blocks.firstIndex(
                    where: { $0.id == pid }),
                  idx + 1 < ed.blocks.count,
                  let r = row(pid) else {
                out.ok = false
                out.note = "paragraph row missing"
                done(out)
                return
            }
            let next = ed.blocks[idx + 1]
            let orderBefore = ed.blocks.map {
                $0.id
            }
            ctx.store["dragId"] = pid
            ctx.store["orderBefore"] = orderBefore
            // 让位期望（dragShift 同源式）：dy
            // 过下邻行半高 → 下邻行让出被拖块
            // 全高（height + 6 间隙）。
            let dragH = (ed.blocks[idx].height
                > 0 ? ed.blocks[idx].height : 40)
                + 6
            let nextH = (next.height > 0
                ? next.height : 40) + 6
            let dy: CGFloat = 160
            let expectYield: CGFloat =
                dy > nextH / 2 ? -dragH : 0
            ctx.store["expectYield"] =
                Double(expectYield)
            r.actions["pickup"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ed.draggingId == pid
                    && rowState(pid, "menuShown")
                        == "true"
            } done: { ok in
                out.assertions.append(a(
                    "pickup_menu_shown", ok,
                    "dragging + menuShown=true",
                    "dragging="
                    + (ed.draggingId ?? "nil")
                    + " menu="
                    + (rowState(pid, "menuShown")
                        ?? "none")))
                r.actions["drag"]?(Double(dy))
                ctx.poll(timeoutMs: 5000) {
                    let off = Double(
                        rowState(pid, "dragOffset")
                            ?? "")
                    let yOff = Double(
                        rowState(next.id,
                                 "dragOffset")
                            ?? "")
                    return off != nil
                        && abs(off! - Double(dy))
                            <= 0.5
                        && yOff != nil
                        && abs(yOff!
                            - Double(expectYield))
                            <= 0.5
                        && rowState(pid,
                            "menuShown") == "false"
                } done: { ok2 in
                    out.assertions.append(a(
                        "drag_follow_yield_menu", ok2,
                        "offset=\(dy) yield="
                        + "\(expectYield) "
                        + "menu=false",
                        "offset="
                        + (rowState(pid,
                            "dragOffset") ?? "none")
                        + " yield="
                        + (rowState(next.id,
                            "dragOffset") ?? "none")
                        + " menu="
                        + (rowState(pid,
                            "menuShown") ?? "none")))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 落位：drop 后块序（被拖块下移、余块相对
    /// 序不变）+ 落盘回读一致 + settle 偏移归
    /// 零（EDT-24）。
    static func dropOrderStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "drop: order + persistence + "
                + "settle") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = ctx.store["dragId"]
                    as? String,
                  let before = ctx.store[
                    "orderBefore"] as? [String],
                  let r = row(pid) else {
                out.ok = false
                out.note = "drag state missing"
                done(out)
                return
            }
            r.actions["drop"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ed.draggingId == nil
            } done: { ok in
                let after = ed.blocks.map { $0.id }
                let oldIdx = before.firstIndex(
                    of: pid) ?? -1
                let newIdx = after.firstIndex(
                    of: pid) ?? -1
                out.assertions.append(a(
                    "drop_state_cleared", ok,
                    "draggingId=nil",
                    ed.draggingId ?? "nil"))
                out.assertions.append(a(
                    "order_moved_down",
                    newIdx > oldIdx,
                    "index > \(oldIdx)",
                    "\(oldIdx)->\(newIdx)"))
                out.assertions.append(a(
                    "others_relative_order",
                    after.filter { $0 != pid }
                        == before.filter {
                            $0 != pid
                        },
                    "others unchanged",
                    "see order"))
                ctx.store["orderAfter"] = after
                // 落盘回读：库内夹具篇块序与模
                // 型序一致（persist 防抖窗内轮
                // 询落定）。
                ctx.poll(timeoutMs: 8000) {
                    guard let item = ctx.library
                        .memos.first(where: {
                            $0.id == ctx.fixtureId
                        }) else { return false }
                    return item.blocks.map {
                        $0.id
                    } == after
                } done: { ok2 in
                    out.assertions.append(a(
                        "persisted_order", ok2,
                        "library order == model",
                        "poll timeout"))
                    ctx.poll(timeoutMs: 5000) {
                        Double(rowState(
                            pid, "dragOffset")
                            ?? "") == 0
                    } done: { ok3 in
                        out.assertions.append(a(
                            "settle_zero", ok3,
                            "dragOffset=0",
                            rowState(pid,
                                "dragOffset")
                                ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }

    /// 取消复位：拾起另一块 → 拖动 → cancel →
    /// 状态清零且块序不变（EDT-25）。
    static func cancelResetStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "pickup + drag + cancel: "
                + "order intact") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let after = ctx.store[
                    "orderAfter"] as? [String],
                  let target = ed.blocks.dropFirst()
                    .first,
                  let r = row(target.id) else {
                out.ok = false
                out.note = "cancel target missing"
                done(out)
                return
            }
            r.actions["pickup"]?(nil)
            r.actions["drag"]?(40)
            r.actions["cancel"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ed.draggingId == nil
                    && ed.dragDy == 0
            } done: { ok in
                out.assertions.append(a(
                    "cancel_state_cleared", ok,
                    "draggingId=nil dragDy=0",
                    "draggingId="
                    + (ed.draggingId ?? "nil")
                    + " dragDy=\(ed.dragDy)"))
                out.assertions.append(a(
                    "cancel_order_intact",
                    ed.blocks.map { $0.id } == after,
                    "order unchanged",
                    "order changed"))
                out.assertions.append(a(
                    "cancel_menu_cleared",
                    ed.cardMenuBlockId == nil,
                    "menu nil",
                    "card="
                    + (ed.cardMenuBlockId ?? "-")))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 菜单路由统一守（2026-12-04 形态 U 改
    /// 判）：文本块/列表块/卡片块拾起 → 一律只
    /// 置 cardMenuBlockId（统一拾起菜单单字
    /// 段）、取消后全清。文本/列表族菜单可达而
    /// 其块型不在结构原子分类集内（解耦负对
    /// 照）由 verify J14-6 静态锁守；面板构成
    /// （文本族只出删除项、删除标题逐族原值）
    /// 桥无视图树内省面、亦归 J14-6（与 EDT-30
    /// 先例同分工）；本步守运行时置位/收口面。
    static func menuRoutingStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "pickup menu routing: unified "
                + "all types") { ctx, done in
            var out = UITestStepOutcome()
            let byType = ctx.store["blockIdByType"]
                as? [String: String]
            // 卡/列表方向各取首个行面在册的块（夹
            // 具行注册随渲染到达、两候选互为兜底）。
            let lid = byType.flatMap { bt in
                ["bulleted-list", "numbered-list"]
                    .compactMap { bt[$0] }
                    .first(where: { row($0) != nil })
            }
            let did = byType.flatMap { bt in
                ["divider", "codeBlock"]
                    .compactMap { bt[$0] }
                    .first(where: { row($0) != nil })
            }
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = (ctx.store[
                    "paragraphIds"]
                    as? [String])?.first,
                  let lid, let did else {
                out.ok = false
                out.note = "routing fixture missing"
                done(out)
                return
            }
            let cases: [(id: String,
                          name: String)] = [
                (pid, "text"),
                (lid, "list"),
                (did, "card"),
            ]
            func runCase(_ i: Int) {
                if i >= cases.count {
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                    return
                }
                let c = cases[i]
                guard let r = row(c.id) else {
                    out.ok = false
                    out.note = "row missing \(c.id)"
                    done(out)
                    return
                }
                r.actions["pickup"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    ed.cardMenuBlockId == c.id
                } done: { ok in
                    out.assertions.append(a(
                        "\(c.name)_pickup_menu_routing",
                        ok,
                        "menu=\(c.id)",
                        "menu="
                        + (ed.cardMenuBlockId
                            ?? "nil")))
                    r.actions["cancel"]?(nil)
                    ctx.poll(timeoutMs: 5000) {
                        ed.draggingId == nil
                            && ed.cardMenuBlockId
                                == nil
                    } done: { ok2 in
                        out.assertions.append(a(
                            "\(c.name)_menu_cleared",
                            ok2, "all nil",
                            "drag="
                            + (ed.draggingId
                                ?? "nil")))
                        runCase(i + 1)
                    }
                }
            }
            runCase(0)
        }
    }
}

// ── U5 场景群：首页/设置/图片页回路 ──
// 注册面与手指同体口径逐面注于各注册点
// （MomentApp / MomentBridgeSettings）；场景
// 只组合注册面动作与状态读 + 模型直读，不新
// 造业务路径。行面（home.row）以 instance =
// memo.id 注册，ctx.state 只寻 "-"，故行面读
// 写经注册表直达（image.item 先例同）。

enum UITestHomeSurfaces {

    static func rowEntry(
        _ id: String) -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: "home.row", instance: id)
    }

    static func rowState(
        _ id: String, _ key: String) -> String? {
        rowEntry(id)?.state[key]?()
    }

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }
}

// ── home_search_cycle（HOM-03/04 + HOM-18）──

enum UITestScenarioHomeSearch {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            focusAndSearchStep(),
            submitExitStep(),
            // HOM-18 段：改题回首页查新鲜度
            // （共享三步 + 本景断言步）。
            UITestShared.openStep(),
            UITestShared.setLongTruncatedStep(),
            UITestShared.closeStep(),
            freshnessAssertStep(),
            blurExitStep(),
        ]
    }

    /// 展开 → 输入 → 命中集回读（HOM-03 前段）。
    static func focusAndSearchStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "focus + query + hits") {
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
            ctx.store["totalBefore"] =
                ctx.state("home.view",
                          "totalCount")
            home.actions["focusSearch"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("home.view",
                          "searchFocused") == "true"
            } done: { ok in
                out.assertions.append(a(
                    "capsule_expanded", ok,
                    "searchFocused=true",
                    ctx.state("home.view",
                        "searchFocused") ?? "none"))
                home.setText?(ctx.shortTitle)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("home.view",
                              "hitsActive") == "true"
                        && ctx.state("home.view",
                            "hitsCount") == "1"
                } done: { ok2 in
                    out.assertions.append(a(
                        "hits_exact_fixture", ok2,
                        "hits=1 (fixture only)",
                        "hits="
                        + (ctx.state("home.view",
                            "hitsCount") ?? "none")))
                    // 等发布（fix_home_row_
                    // registry）：命中集是模型级
                    // 同步量、行注册经呈现行集对
                    // 账随后一趟到达——旧式同步
                    // 直读把发布时间差记成行缺
                    // 失（0.9.64 二遍止步于此），
                    // 改与其余步同式 poll 等行面
                    // 标题落定再断言。
                    ctx.poll(timeoutMs: 5000) {
                        UITestHomeSurfaces
                            .rowState(ctx.fixtureId,
                                      "title")
                            == ctx.shortTitle
                    } done: { ok3 in
                        out.assertions.append(a(
                            "fixture_row_present",
                            ok3,
                            ctx.shortTitle,
                            UITestHomeSurfaces
                                .rowState(
                                    ctx.fixtureId,
                                    "title")
                                ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }

    /// 回车收键盘 → 胶囊回缩、命中保留
    /// （HOM-03 后段：用户实报障的正形）。
    static func submitExitStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "submit: capsule retracts, "
                + "hits stay") { ctx, done in
            var out = UITestStepOutcome()
            guard let home = ctx.surface(
                "home.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "home.view"
                done(out)
                return
            }
            home.actions["submitSearch"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.state("home.view",
                          "searchFocused") == "false"
            } done: { ok in
                out.assertions.append(a(
                    "capsule_retracted", ok,
                    "searchFocused=false",
                    ctx.state("home.view",
                        "searchFocused") ?? "none"))
                out.assertions.append(a(
                    "hits_retained",
                    ctx.state("home.view",
                              "hitsActive") == "true"
                        && ctx.state("home.view",
                            "hitsCount") == "1",
                    "hits=1",
                    "hits="
                    + (ctx.state("home.view",
                        "hitsCount") ?? "none")))
                let closed = ctx.windowEntries()
                    .contains {
                        $0.text.contains(
                            "APP search capsule "
                            + "close src=submit")
                    }
                out.assertions.append(a(
                    "close_src_submit", closed,
                    "close src=submit x1",
                    closed ? "found" : "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// HOM-18 扩展断言（前置 = steps() 中的共
    /// 享三步：开篇 → 置长标题截断态 → 关篇）：
    /// 返回首页（查询仍在）→ 命中集应即时重
    /// 算、夹具不再命中。若红即该缺陷的运行级
    /// 证据（searchHits 不随编辑返回重算）。
    static func freshnessAssertStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "hits recomputed after "
                + "edit return") { ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 5000) {
                ctx.state("home.view",
                          "hitsCount") == "0"
                    && UITestHomeSurfaces
                        .rowEntry(ctx.fixtureId)
                        == nil
            } done: { ok in
                out.assertions.append(a(
                    "hits_fresh_after_edit", ok,
                    "hits=0, fixture row gone",
                    "hits="
                    + (ctx.state("home.view",
                        "hitsCount") ?? "none")
                    + " row="
                    + (UITestHomeSurfaces
                        .rowEntry(ctx.fixtureId)
                        != nil
                        ? "present" : "gone")))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 辞焦退出（HOM-04 一路）：聚焦 → 设无命
    /// 中查询 → 辞焦 → 状态一致；收尾清查询。
    static func blurExitStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "blur exit + clear query") {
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
            home.actions["focusSearch"]?(nil)
            home.setText?("自检无命中zz")
            ctx.poll(timeoutMs: 5000) {
                ctx.state("home.view",
                          "hitsCount") == "0"
                    && ctx.state("home.view",
                        "emptyShown") == "true"
            } done: { ok in
                out.assertions.append(a(
                    "no_hit_empty_shown", ok,
                    "hits=0 emptyShown=true",
                    "hits="
                    + (ctx.state("home.view",
                        "hitsCount") ?? "none")))
                home.actions["blurSearch"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("home.view",
                        "searchFocused") == "false"
                } done: { ok2 in
                    out.assertions.append(a(
                        "blur_retracts", ok2,
                        "searchFocused=false",
                        ctx.state("home.view",
                            "searchFocused")
                            ?? "none"))
                    home.setText?("")
                    ctx.poll(timeoutMs: 5000) {
                        ctx.state("home.view",
                            "hitsActive") == "false"
                    } done: { ok3 in
                        out.assertions.append(a(
                            "query_cleared", ok3,
                            "hitsActive=false",
                            ctx.state("home.view",
                                "hitsActive")
                                ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }
}

// ── home_surface_roundtrip（HOM-01/02/13/14）──

enum UITestScenarioHomeSurface {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            surfaceStateStep(),
            openRowStep(),
            UITestShared.closeStep(),
            avatarRouteStep(),
        ]
    }

    /// 头像在位 + 紧凑派生一致性（状态读两轮
    /// 一致由 poll 连续成立近似）。
    static func surfaceStateStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "avatar + compact derivation") {
            ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("home.view") != nil
            } done: { _ in
                // 景自密封（fix_home_row_
                // registry）：导航态不跨 run
                // 继承——前序运行/用户手点可
                // 能把 dest 留在 settings，旧
                // 式只断言 dest 空、二遍开局
                // 即红（0.9.64 实跑）。断言
                // 前先经 home.view closeDest
                // 同体动作收 dest 并 poll 落
                // 定，本景只对密封后的状态
                // 负责；dest_home 断言保留为
                // 密封结果的验收读。
                if ctx.state("home.view", "dest")
                    != "" {
                    ctx.surface("home.view")?
                        .actions["closeDest"]?(nil)
                }
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("home.view", "dest")
                        == ""
                } done: { _ in
                out.assertions.append(a(
                    "avatar_shown",
                    ctx.state("home.view",
                              "avatarShown")
                        == "true",
                    "true",
                    ctx.state("home.view",
                        "avatarShown") ?? "none"))
                let off = Double(ctx.state(
                    "home.view", "scrollOffset")
                    ?? "") ?? -1
                let p = Double(ctx.state(
                    "home.view", "compactP")
                    ?? "") ?? -2
                let expect = Double(
                    HomeHeaderMath.compactP(
                        forOffset: CGFloat(off)))
                out.assertions.append(a(
                    "compact_derivation",
                    off >= 0
                        && abs(p - expect) <= 0.001,
                    "compactP == math(offset)",
                    "offset=\(off) p=\(p) "
                    + "expect=\(expect)"))
                out.assertions.append(a(
                    "dest_home",
                    ctx.state("home.view", "dest")
                        == "",
                    "dest empty",
                    ctx.state("home.view", "dest")
                        ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
                }
            }
        }
    }

    /// 行点开 → 编辑器在席（HOM-13，经行面
    /// open 同体）；关篇步由共享 closeStep 承。
    static func openRowStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "row open -> seated") {
            ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 5000) {
                UITestHomeSurfaces.rowEntry(
                    ctx.fixtureId) != nil
            } done: { ok in
                guard ok, let row =
                    UITestHomeSurfaces.rowEntry(
                        ctx.fixtureId) else {
                    out.ok = false
                    out.note = "fixture row "
                        + "missing"
                    done(out)
                    return
                }
                row.actions["open"]?(nil)
                ctx.poll(timeoutMs: 8000) {
                    EditorSeatRegistry.shared
                        .currentMemoId
                        == ctx.fixtureId
                } done: { ok2 in
                    ctx.expectSeat = ok2
                    out.assertions.append(a(
                        "seated_via_row", ok2,
                        "seat=\(ctx.fixtureId)",
                        EditorSeatRegistry.shared
                            .currentMemoId
                            ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 头像点按入口（HOM-01 动作腿）：同体进
    /// 设置 → 设置根面在位 → 返回。
    static func avatarRouteStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "avatar -> settings -> back") {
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
                ctx.state("home.view", "dest")
                    == "settings"
                    && ctx.surface(
                        "settings.view") != nil
            } done: { ok in
                out.assertions.append(a(
                    "settings_reached", ok,
                    "dest=settings + surface",
                    "dest="
                    + (ctx.state("home.view",
                        "dest") ?? "none")))
                home.actions["closeDest"]?(nil)
                ctx.poll(timeoutMs: 5000) {
                    ctx.state("home.view", "dest")
                        == ""
                } done: { ok2 in
                    out.assertions.append(a(
                        "back_home", ok2,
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
}



// ── home_card_tags（fix_hashtag_list_surface_
// 20261204）：列表面标签派生的桥侧收口景——
// 夹具（.tags：两段段落含标签 + 待办含 # 负
// 对照）的卡面标签集在三面同值：行面状态键
// （卡 body 同一派生缓存）、派生本体（落盘
// 态视图 MemoItem.tags）、桥读面 memoSummary
// .tags。任一面分叉即红；待办标签不入集由
// 期望集逐值相等守（多一枚即红）。

enum UITestScenarioHomeCardTags {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            UITestStep(
                kind: "assert",
                label: "card tags three-face") {
                ctx, done in
                var out = UITestStepOutcome()
                let want = ["标签", "旅行"]
                ctx.poll(timeoutMs: 5000) {
                    UITestHomeSurfaces.rowEntry(
                        ctx.fixtureId) != nil
                } done: { seated in
                    guard seated else {
                        out.ok = false
                        out.note = "fixture row "
                            + "missing"
                        done(out)
                        return
                    }
                    let rowTags = UITestHomeSurfaces
                        .rowState(ctx.fixtureId,
                                  "tags") ?? "none"
                    out.assertions.append(a(
                        "row_tags_state",
                        rowTags == want.joined(
                            separator: ","),
                        want.joined(separator: ","),
                        rowTags))
                    let memo = ctx.library.memos
                        .first(where: {
                            $0.id == ctx.fixtureId
                        })
                    let view = memo.map {
                        ctx.library.persistedView($0)
                    }
                    let derived = view?.tags ?? []
                    out.assertions.append(a(
                        "derive_tags",
                        derived == want,
                        "\(want)", "\(derived)"))
                    let summaryTags = view.flatMap {
                        BridgeReadTools.memoSummary(
                            $0)["tags"] as? [String]
                    } ?? []
                    out.assertions.append(a(
                        "readface_tags",
                        summaryTags == want,
                        "\(want)", "\(summaryTags)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
        ]
    }
}
#endif

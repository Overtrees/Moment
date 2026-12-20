// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── MCP 桥场景库·快照与背景景族（自 MomentBridgeScenarios.swift 拆分）──
// bg_apply_instant / persist_snapshot_isolation / snapshot 恢复三景的 BridgeScenarios 扩展。
// 行为等价、只移不改；跨册引用成员的访问级放宽逐处登记于拆分报告。

import Foundation
import UIKit

extension BridgeScenarios {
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

    static func bgApplyInstantSteps()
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
                ed.applyBgSheetColor("#d4e8d0", src: "bridge")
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
                ed.applyBgSheetColor(nil, src: "bridge")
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
            // 同回合新建+打开窗扫（fix_create_
            // transition_flicker；线 BU2 自移除
            // 的 create_transition 景迁入本景承
            // 接 CF202 窗扫行为锁）：用户实报路
            // 径的场景同形——建篇与打开在一步内背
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

    static func persistSnapshotIsolationSteps()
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


}
#endif

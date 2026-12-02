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

    static func snapshotRestoreDrillSteps()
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

    static func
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

    static func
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

}

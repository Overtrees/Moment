// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 种子占位与媒体收敛场景族 ──
// 自 MomentBridgeUITest.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

// ── 种子占位文可执行覆盖：seed_placeholder_roundtrip ──
// feat_seed_placeholder_coverage（用户 2026-12-01
// 「加入覆盖全」）：种子走键两批（[199]/[200]）只锁
// 静态面——写入点经键解析在位、字面量零残留、五包
// 键值齐备；「新建时实际写入值 == 当前语言包解析
// 值」此前无可执行面，0.9.97 装机判读只能人工抽验。
// 本景补齐：夹具空段（.seedBank）经与手指相同的入
// 口——斜杠面板具名动作 moveSel/applySelected（与
// 键盘导航/回车执行同体）+ 链接表单提交同体
// applyLink——逐语言（五语 zh-CN/zh-TW/en-US/
// ja-JP/ko-KR，序 = LangStore.codes）新建图文
// 卡/图文行/行内高亮/行内加粗/链接，落盘镜像回
// 读逐串断言 == Lang.t(键)。callout/list 两串原生
// 无写点（斜杠转换保 runs、逐行拆项/空项），走负
// 覆盖：空段转换后落盘正文为空、不含种子串、块形
// 如旧。断言只回传键名与包内常量串（种子串即语言
// 包常量），夹具正文不出桥。

enum UITestScenarioSeedPlaceholder {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            roundStep("zh-CN"),
            roundStep("zh-TW"),
            roundStep("en-US"),
            roundStep("ja-JP"),
            roundStep("ko-KR"),
            restoreLangStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 斜杠新建单点：喂 "/" 开会话 → 按当前行序
    /// 命令表动态定位 act（最近使用重排不影响）→
    /// moveSel 移选 → 断言选中 == act →
    /// applySelected 执行（与回车同体）。返回是
    /// 否全程成立（link 步据此决定是否续提交）。
    static func slashCreate(
        _ ctx: UITestRunContext, _ ed: EditorModel,
        _ blockId: String, _ act: String,
        _ out: inout UITestStepOutcome) -> Bool {
        guard let block = ed.blocks.first(
                where: { $0.id == blockId }),
              let panel = ctx.surface(
                "editor.slashPanel") else {
            out.assertions.append(a(
                "\(act)_entry", false,
                "block + panel present",
                "missing"))
            return false
        }
        UITestShared.feedBlockText(ed, block, "/")
        let session = ed.slashBlockId == blockId
        out.assertions.append(a(
            "\(act)_session", session,
            "slash session on block",
            ed.slashBlockId ?? "none"))
        guard session else { return false }
        let cmds = SlashCmds.rowCommands(
            ed.slashQuery)
        guard let idx = cmds.firstIndex(
            where: { $0.act == act }) else {
            out.assertions.append(a(
                "\(act)_selected", false, act,
                "not in rows"))
            return false
        }
        panel.actions["moveSel"]?(
            Double(idx - ed.slashSel))
        let selAct = ctx.state(
            "editor.slashPanel", "selAct") ?? "none"
        out.assertions.append(a(
            "\(act)_selected", selAct == act,
            act, selAct))
        guard selAct == act else { return false }
        panel.actions["applySelected"]?(nil)
        let logged = ctx.windowEntries().contains {
            $0.text.contains("EDIT slash \(act) ")
        }
        out.assertions.append(a(
            "\(act)_applied", logged,
            "EDIT slash \(act) logged",
            logged ? "logged" : "none"))
        return logged
    }

    /// 镜像回读（落盘面）：persist 写库成功才同
    /// 步内存镜像，回读镜像即回读落盘态（与
    /// notesGet 同源，另以 editorDirty 缺席证
    /// 编辑器与镜像已收敛）。
    static func mirrorBlock(
        _ ctx: UITestRunContext, _ id: String
    ) -> BlockState? {
        ctx.library.memos.first {
            $0.id == ctx.fixtureId
        }?.blocks.first { $0.id == id }
    }

    /// 本轮期望形态（语言已应用后的包解析值）。
    static func expectations(
        _ ids: [String]
    ) -> [(id: String, type: String, text: String)] {
        [
            (ids[0], "imgTextCard",
             Lang.t("media.imgtext_seed")),
            (ids[1], "imageTextRow",
             Lang.t("media.imgtext_row_seed")),
            (ids[2], "paragraph",
             "==\(Lang.t("editor.inline_seed"))=="),
            (ids[3], "paragraph",
             Lang.t("editor.inline_seed")),
            (ids[4], "paragraph",
             "[\(Lang.t("editor.link_seed"))]"
                + "(https://example.com)"),
            (ids[5], "callout", ""),
            (ids[6], "bulleted-list", ""),
        ]
    }

    static func roundConverged(
        _ ctx: UITestRunContext, _ ids: [String]
    ) -> Bool {
        for e in expectations(ids) {
            guard let b = mirrorBlock(ctx, e.id),
                  b.type == e.type else {
                return false
            }
            if e.type == "bulleted-list" {
                guard b.itemStates.count == 1,
                      b.itemStates[0].text == ""
                else { return false }
            } else if b.text != e.text {
                return false
            }
        }
        switch BridgeReadTools.notesGet(
            ["id": ctx.fixtureId],
            library: ctx.library) {
        case .success(let p):
            return p["editorDirty"] == nil
        case .failure:
            return false
        }
    }

    static func roundStep(
        _ code: String) -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "seed round \(code)") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pids = ctx.store[
                    "paragraphIds"] as? [String]
            else {
                out.ok = false
                out.note = "seat/fixture missing"
                done(out)
                return
            }
            // 原语言态只在首轮捕获（收尾步恢复）。
            if ctx.store["seedOrigCode"] == nil {
                ctx.store["seedOrigCode"] =
                    LangStore.shared.code
                ctx.store["seedOrigFollow"] =
                    LangStore.shared.followSystem
            }
            LangStore.shared.apply(code)
            ctx.poll(timeoutMs: 5000) {
                LangStore.shared.code == code
            } done: { langOk in
                out.assertions.append(a(
                    "lang_applied", langOk, code,
                    LangStore.shared.code))
                guard langOk else {
                    out.ok = false
                    done(out)
                    return
                }
                let cursor = ctx.store["seedCursor"]
                    as? Int ?? 0
                guard cursor + 7 <= pids.count else {
                    out.ok = false
                    out.note = "seedBank exhausted"
                    done(out)
                    return
                }
                let ids = Array(
                    pids[cursor..<cursor + 7])
                ctx.store["seedCursor"] = cursor + 7
                _ = slashCreate(ctx, ed, ids[0],
                                "imgTextCard", &out)
                _ = slashCreate(ctx, ed, ids[1],
                                "imageTextRow", &out)
                _ = slashCreate(ctx, ed, ids[2],
                                "highlight", &out)
                _ = slashCreate(ctx, ed, ids[3],
                                "bold", &out)
                if slashCreate(ctx, ed, ids[4],
                               "link", &out) {
                    out.assertions.append(a(
                        "link_form_open",
                        ed.linkFormBlockId == ids[4],
                        "form on block",
                        ed.linkFormBlockId ?? "none"))
                    let submitted = ed.applyLink(
                        url: "https://example.com")
                    out.assertions.append(a(
                        "link_submitted", submitted,
                        "true", "\(submitted)"))
                }
                _ = slashCreate(ctx, ed, ids[5],
                                "callout", &out)
                _ = slashCreate(ctx, ed, ids[6],
                                "bulletList", &out)
                ctx.poll(timeoutMs: 10000) {
                    roundConverged(ctx, ids)
                } done: { conv in
                    appendReadback(ctx, ids,
                                   converged: conv,
                                   into: &out)
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 落盘逐串断言：断言名 = 语言包键（负覆盖两
    /// 串断言「不写种子串 + 形态如旧」）。
    static func appendReadback(
        _ ctx: UITestRunContext, _ ids: [String],
        converged: Bool,
        into out: inout UITestStepOutcome) {
        out.assertions.append(a(
            "persist_converged", converged,
            "mirror == expectations, no editorDirty",
            converged ? "converged" : "diverged"))
        let keys = [
            "media.imgtext_seed",
            "media.imgtext_row_seed",
            "editor.inline_seed",
            "editor.inline_seed",
            "editor.link_seed",
            "editor.callout_seed",
            "editor.list_seed",
        ]
        for (i, e) in expectations(ids)
            .enumerated() {
            let b = mirrorBlock(ctx, e.id)
            let actualType = b?.type ?? "missing"
            if e.type == "bulleted-list" {
                let items = b?.itemStates ?? []
                let itemText = items.first?.text
                    ?? "missing"
                let seed = Lang.t("editor.list_seed")
                out.assertions.append(a(
                    keys[i],
                    actualType == "bulleted-list"
                        && items.count == 1
                        && itemText == ""
                        && itemText != seed,
                    "bulleted-list x1 empty item, "
                        + "no seed written",
                    "\(actualType) x\(items.count) "
                        + "item=\(itemText)"))
                continue
            }
            let actualText = b?.text ?? "missing"
            if e.type == "callout" {
                let seed = Lang.t(
                    "editor.callout_seed")
                out.assertions.append(a(
                    keys[i],
                    actualType == "callout"
                        && actualText == ""
                        && !actualText.contains(seed),
                    "callout empty, no seed written",
                    "\(actualType) text=\(actualText)"))
                continue
            }
            var pass = actualType == e.type
                && actualText == e.text
            var actualDesc = "\(actualType) "
                + "text=\(actualText)"
            if i == 3, let b {
                // 加粗腿：种子串须带 bold 标记落
                // 盘（裸文本同值不算命中写点）。
                let marked = b.runs.contains {
                    ($0["text"] as? String)
                        == Lang.t("editor.inline_seed")
                        && ($0["bold"] as? Bool)
                            == true
                }
                pass = pass && marked
                actualDesc += marked
                    ? " bold=1" : " bold=0"
            }
            out.assertions.append(a(
                keys[i], pass,
                "\(e.type) text=\(e.text)",
                actualDesc))
        }
    }

    /// 收尾：语言恢复原态（跟随系统/固定码），
    /// 与语言呈现腿同恢复口径。
    static func restoreLangStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "restore language") { ctx, done in
            var out = UITestStepOutcome()
            let origCode = ctx.store["seedOrigCode"]
                as? String
            let origFollow = ctx.store[
                "seedOrigFollow"] as? Bool ?? false
            guard let origCode else {
                out.ok = false
                out.note = "orig language not captured"
                done(out)
                return
            }
            if origFollow {
                LangStore.shared.applyFollowSystem()
            } else {
                LangStore.shared.apply(origCode)
            }
            ctx.poll(timeoutMs: 5000) {
                LangStore.shared.code == origCode
            } done: { ok in
                out.assertions.append(a(
                    "lang_restored", ok, origCode,
                    LangStore.shared.code))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── 场景：媒体内容收敛（feat_media_
// scheduling_4dim）──
/// 头号验收例实跑锚（用户 2026-12-01
/// 17:37 定）：同一笔记内图片更新（同 fid
/// 换字节 + 换 fid 两形）或删除后，同会话
/// 内全部呈现面即时收敛到新真值、不靠重
/// 进页面。失效经 MediaDecode 单一通道
/// （IMG invalidate 行 + 广播同键重载）、
/// 删块后封面派生跟随、定删回收后内存解
/// 码层与派生盘零回呈——逐腿以注册面
/// tone 与解码探针判读。夹具 .mediaOpen：
/// 图块 ga=红 ff0000、图文卡 gb=绿
/// 00ff00（封面派生序 = 图块先行）。
enum UITestScenarioMediaConvergence {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func faceState(
        _ id: String, _ instance: String,
        _ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: id, instance: instance)?
            .state[key]?()
    }

    static var ga: String {
        UITestFixtureTemplate.mediaFids[0]
    }

    static var gb: String {
        UITestFixtureTemplate.mediaFids[1]
    }

    /// 换 fid 形的目标 fid（本景写入、随夹
    /// 具篇定删回收）。
    static let gd = "att-uitest-gd"

    /// collect-all 形态（fix_cover_register_
    /// forensics）：单步失败只记不断——各步
    /// 自带前置守卫、失败各自落账，第 7–11
    /// 步自此每轮可判（旧形态第 6 步一红即
    /// 中止、三版未判）；终码仍 step_failed
    /// （runner 既有 continueOnFailure 语
    /// 义）。首步开夹具为 setup——失败即整
    /// 场无效、保持旧中断语义。
    private static func ca(
        _ step: UITestStep) -> UITestStep {
        var s = step
        s.continueOnFailure = true
        return s
    }

    static func steps() -> [UITestStep] {
        let raw: [UITestStep] = [
            UITestShared.openStep(),
            warmStep(),
            updateSameFidStep(),
            updateNewFidStep(),
            UITestShared.closeStep(),
            coverStep(
                label: "cover follows new-fid "
                    + "update",
                fid: gd, tone: "ffff00",
                name: "cover_newfid_yellow"),
            UITestShared.openStep(),
            deleteBlockStep(),
            UITestShared.closeStep(),
            coverAfterDeleteStep(),
            purgeStep(),
        ]
        return raw.enumerated().map { i, s in
            i == 0 ? s : ca(s)
        }
    }

    /// 预热：图块面呈夹具红（基线真值）。
    static func warmStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "warm: block face fixture red"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let img = ed.blocks.first(
                    where: { $0.type == "image"
                        && $0.fileId == ga })
            else {
                out.ok = false
                out.note = "fixture image block "
                    + "missing"
                done(out)
                return
            }
            ctx.store["mcImgId"] = img.id
            ctx.poll(timeoutMs: 8000) {
                UITestFixtureTemplate.toneMatches(
                    faceState("image.block", img.id,
                              "tone"),
                    UITestFixtureTemplate
                        .mediaTones[0])
            } done: { ok in
                out.assertions.append(a(
                    "warm_block_red", ok,
                    "tone="
                    + UITestFixtureTemplate
                        .mediaTones[0],
                    faceState("image.block", img.id,
                              "tone") ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 更新例·同 fid 换字节：编辑器不关不
    /// 重开，块面 tone 须由红收敛为新字节
    /// 的蓝；同窗 IMG invalidate 行证失效
    /// 经单点广播（旧形态：键不变、闸门恒
    /// skip、面永呈旧图至重进）。
    static func updateSameFidStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "same-fid byte swap converges "
                + "in place"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store["mcImgId"]
                    as? String,
                  let blue = UITestFixtureTemplate
                    .solidPNG(0, 0, 255)
            else {
                out.ok = false
                out.note = "warm state missing"
                done(out)
                return
            }
            let wrote = ctx.library
                .putAttachment(ga, blue)
            guard wrote else {
                out.ok = false
                out.note = "putAttachment failed"
                done(out)
                return
            }
            ctx.poll(timeoutMs: 8000) {
                UITestFixtureTemplate.toneMatches(
                    faceState("image.block", imgId,
                              "tone"),
                    "0000ff")
            } done: { ok in
                let inv = ctx.windowEntries()
                    .filter {
                        $0.text.contains(
                            "IMG invalidate fid="
                            + ga)
                    }
                out.assertions.append(a(
                    "samefid_tone_blue", ok,
                    "tone=0000ff",
                    faceState("image.block", imgId,
                              "tone") ?? "none"))
                out.assertions.append(a(
                    "samefid_invalidate_logged",
                    !inv.isEmpty,
                    "IMG invalidate fid=" + ga,
                    inv.first?.text ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 更新例·换 fid 形（回归锚）：选图回
    /// 程的既有收敛路径（新 fid 键变重载）
    /// 不因本线失效层回归——块面呈新 fid
    /// 的黄。
    static func updateNewFidStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "new-fid replace converges"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store["mcImgId"]
                    as? String,
                  let yellow = UITestFixtureTemplate
                    .solidPNG(255, 255, 0),
                  let ed = UITestShared
                    .seatedEditor(ctx)
            else {
                out.ok = false
                out.note = "warm state missing"
                done(out)
                return
            }
            let wrote = ctx.library
                .putAttachment(gd, yellow)
            guard wrote else {
                out.ok = false
                out.note = "putAttachment gd "
                    + "failed"
                done(out)
                return
            }
            ed.replaceImageBlockId = imgId
            ed.replaceImage(fileId: gd)
            ctx.poll(timeoutMs: 8000) {
                UITestFixtureTemplate.toneMatches(
                    faceState("image.block", imgId,
                              "tone"),
                    "ffff00")
            } done: { ok in
                out.assertions.append(a(
                    "newfid_tone_yellow", ok,
                    "tone=ffff00",
                    faceState("image.block", imgId,
                              "tone") ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 首页封面判读（两用）：回首页后把列
    /// 表滚回顶（夹具篇恒最新、在首组），
    /// 封面面 tone 须等于期望 fid 的色——
    /// 封面派生跟随内容变更的证据面。
    static func coverStep(
        label: String, fid: String,
        tone: String, name: String
    ) -> UITestStep {
        UITestStep(kind: "invoke", label: label) {
            ctx, done in
            var out = UITestStepOutcome()
            if let sv = UITestScenarioCoverBucket
                .homeScrollView() {
                sv.setContentOffset(
                    CGPoint(
                        x: sv.contentOffset.x,
                        y: -sv.adjustedContentInset
                            .top),
                    animated: false)
            }
            let instance = "cover:" + fid
            ctx.poll(timeoutMs: 8000) {
                UITestFixtureTemplate.toneMatches(
                    faceState("image.item", instance,
                              "tone"),
                    tone)
            } done: { ok in
                out.assertions.append(a(
                    name, ok,
                    "cover tone=" + tone,
                    faceState("image.item", instance,
                              "tone") ?? "none"))
                // 运行时形态断言（fix_cover_
                // register_forensics）：登记产
                // 物（注册表条目在位）独立于
                // tone 判读——「从未登记」与
                // 「登记了但 tone 不对」分开落
                // 账；第 6 步判据自此在场景内
                // 自证，不再只靠静态 verify 锁
                // （[210] 静态全绿、真机零变化
                // 的分叉教训）。
                let registered = UITestRegistry
                    .shared.entry(
                        id: "image.item",
                        instance: instance) != nil
                out.assertions.append(a(
                    name + "_register_present",
                    registered,
                    "face registered",
                    registered ? "registered"
                        : "missing"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 删除例·封面顺位（定案改判，fix_cover_
    /// register_forensics 报告 §五）：删首图
    /// 块后，封面按定案派生顺位——文档序 DFS、
    /// image 的 URL 过 core safeImageUrl 白名单
    /// （与 Web cover_in_node 单一口径，
    /// AUD-A-01），URL 图块在文档序先于
    /// imgTextCard，故封面顺位至 URL 而非
    /// gb。旧期望「gb 绿」与定案派生矛盾、
    /// 属场景期望错（0.9.101 取证轮实证：
    /// rowcover/rowsync 均顺位 URL），只修
    /// 场景不动产品。判据改机制面：派生记行
    /// rowcover gd->URL（本篇 id 限定、当日
    /// 日志内检索——该行在关编辑器步落盘时
    /// 已发，不在本步窗内）+ URL 封面面登记
    /// 在位；远端图加载在沙盒内不确定，tone
    /// 不作判据。
    static func coverAfterDeleteStep()
        -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "cover follows block "
                + "deletion"
        ) { ctx, done in
            var out = UITestStepOutcome()
            if let sv = UITestScenarioCoverBucket
                .homeScrollView() {
                sv.setContentOffset(
                    CGPoint(
                        x: sv.contentOffset.x,
                        y: -sv.adjustedContentInset
                            .top),
                    animated: false)
            }
            let url = "https://example.com/uitest.png"
            let instance = "cover:" + url
            func rowcoverLine() -> String? {
                DiagLog.shared.today.filter {
                    $0.text.contains(
                        "APP home rowcover memo="
                        + ctx.fixtureId)
                    && $0.text.contains(
                        gd + "->" + url)
                }.last?.text
            }
            ctx.poll(timeoutMs: 8000) {
                UITestRegistry.shared.entry(
                    id: "image.item",
                    instance: instance) != nil
                    && rowcoverLine() != nil
            } done: { ok in
                let registered = UITestRegistry
                    .shared.entry(
                        id: "image.item",
                        instance: instance) != nil
                out.assertions.append(a(
                    "cover_after_delete_url_"
                    + "register_present",
                    registered,
                    "face registered",
                    registered ? "registered"
                        : "missing"))
                out.assertions.append(a(
                    "cover_after_delete_"
                    + "rowcover_followed",
                    rowcoverLine() != nil,
                    "rowcover " + gd + "->"
                    + url,
                    rowcoverLine() ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 删除例·编辑内删块：块面注销（注册
    /// 条目消失）——呈现面不再显示该图。
    static func deleteBlockStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "delete image block unmounts "
                + "face"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store["mcImgId"]
                    as? String,
                  let ed = UITestShared
                    .seatedEditor(ctx),
                  let blk = ed.blocks.first(
                    where: { $0.id == imgId })
            else {
                out.ok = false
                out.note = "image block missing "
                    + "for delete"
                done(out)
                return
            }
            ed.deleteBlock(blk)
            ctx.poll(timeoutMs: 5000) {
                UITestRegistry.shared.entry(
                    id: "image.block",
                    instance: imgId) == nil
            } done: { ok in
                out.assertions.append(a(
                    "block_face_unmounted", ok,
                    "registry entry gone",
                    ok ? "gone" : "present"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 删除例·定删回收后零回呈：夹具篇软
    /// 删 + 定删（引擎清理同漏斗先行）后，
    /// 三 fid 的解码探针（驻留 + 池）全
    /// miss、派生盘文件全无——pin/池/派生
    /// 盘任何一层不得留旧图回呈。gb 为定
    /// 删时仍被引用的 fid（回收集必含）；
    /// ga/gd 为换形后已无引用的孤儿 fid
    /// （mark-sweep 集应含——若红即回收扫
    /// 描面证据、归 [206] 对账）。
    static func purgeStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "permanent delete purges all "
                + "media layers"
        ) { ctx, done in
            var out = UITestStepOutcome()
            let lib = ctx.library
            if let item = lib.memos.first(
                where: { $0.id == ctx.fixtureId }) {
                lib.removeSilently(item)
            }
            if lib.pendingDeletions[ctx.fixtureId]
                != nil {
                lib.commitPendingDeletion(
                    id: ctx.fixtureId)
            }
            func probeMiss(_ fid: String) -> Bool {
                MediaDecode.probeImage(
                    for: ImageSourceKey(
                        fileId: fid, urlString: nil),
                    maxPixel: MediaDecode
                        .blockMaxPixel) == nil
            }
            let bucket = Int(MediaDecode
                .blockMaxPixel)
            ctx.poll(timeoutMs: 8000) {
                probeMiss(ga) && probeMiss(gb)
                    && probeMiss(gd)
                    && !MediaThumbStore.exists(
                        fid: ga, bucket: bucket)
                    && !MediaThumbStore.exists(
                        fid: gb, bucket: bucket)
                    && !MediaThumbStore.exists(
                        fid: gd, bucket: bucket)
            } done: { ok in
                let reclaim = ctx.windowEntries()
                    .filter {
                        $0.text.contains(
                            "ATTACH reclaim")
                    }.last?.text ?? "none"
                out.assertions.append(a(
                    "purge_probes_miss", ok,
                    "all probes miss + thumbs "
                    + "gone",
                    "ga=\(probeMiss(ga)) "
                    + "gb=\(probeMiss(gb)) "
                    + "gd=\(probeMiss(gd)) "
                    + "reclaim: " + reclaim))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── 附件入店漏斗景：attach_store ──
// ios_sync 双端同规：原生入口漏斗行为锁——同
// (name,字节) 去重复用既有 fid、异名同字节各
// 存、超 12MiB 拒绝回 nil 且不入店。驱动经
// Library.storeAttachment 产品入口同体，用户
// 面失败 toast 呈现不在证据面。
enum UITestScenarioAttachStore {
    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            UITestStep(
                kind: "assert",
                label: "attach store funnel") {
                ctx, done in
                var out = UITestStepOutcome()
                func a(_ n: String, _ pass: Bool,
                       _ e: String, _ got: String) {
                    out.assertions.append(
                        UITestShared.a(n, pass, e, got))
                }
                let lib = ctx.library
                let token = "attach-store-"
                    + UUID().uuidString
                        .prefix(8).lowercased()
                let bytes = Data(
                    "dedup-bytes-\(token)".utf8)
                let first = lib.storeAttachment(
                    bytes, name: "\(token).bin")
                let again = lib.storeAttachment(
                    bytes, name: "\(token).bin")
                a("attach_dedup_reuse",
                  first != nil && again == first,
                  "same fid reused",
                  "\(first ?? "nil")/"
                      + "\(again ?? "nil")")
                let renamed = lib.storeAttachment(
                    bytes, name: "\(token)-2.bin")
                a("attach_diff_name_new",
                  renamed != nil
                      && renamed != first,
                  "new fid for diff name",
                  renamed ?? "nil")
                let countBefore =
                    lib.attachmentCount()
                let tooBig = lib.storeAttachment(
                    Data(count: 12 * 1024 * 1024 + 1),
                    name: "\(token)-big.bin")
                a("attach_too_large_rejected",
                  tooBig == nil
                      && lib.attachmentCount()
                          == countBefore,
                  "nil + count unchanged",
                  "fid=\(tooBig ?? "nil") count="
                      + "\(lib.attachmentCount())"
                      + "/\(countBefore)")
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            UITestShared.closeStep(),
        ]
    }
}
#endif

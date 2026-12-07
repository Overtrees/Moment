// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
import Foundation

// ── 背景底表移除刷新场景（fix_bg_sheet_remove_
// stale_r2 收口证据）────────────────────────────
// 判读对象：底表会话内第一次移除背景图后，按钮
// 布局派生（图片分支 ⇄ 添加分支）须同拍呈现——
// 0.9.115 真机签名为「第一次点移除不刷新、再点
// 一次（同值重复发布）才变」。驱动经编辑器根的
// editor.bgSheet 面：open 与菜单背景行同两写、
// removeImage 与底表移除钮同调模型单点 setBg-
// Image(nil)；判读读 BgSheetView 的呈报分支通
// 道（ui.bgSheetPresentedBranch，仅底表视图完
// 成含新派生的更新时才推进）与模型现值对读，
// 并核窗口内 derive 记行 branch=add 落于模型
// 落值行之后。正反两轮（移除→恢复→再移除）
// 防一-shot 侥幸。物理点按的命中与投递不在本
// 场景证据面（命中类口径），归真机装机格终判。
enum UITestScenarioBgSheetRemove {

    static let fid = "att-uitest-bgsheet"

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    /// 连续两轮成立才算落定（与 BgFlash 的落定
    /// 口径同形，防单拍抖动误判）。
    static func pollStable(
        _ ctx: UITestRunContext, timeoutMs: Int,
        _ cond: @escaping () -> Bool,
        done: @escaping (Bool) -> Void) {
        var streak = 0
        ctx.poll(timeoutMs: timeoutMs, {
            if cond() {
                streak += 1
                return streak >= 2
            }
            streak = 0
            return false
        }, done: done)
    }

    static func branch(_ ctx: UITestRunContext)
        -> String {
        ctx.state("editor.bgSheet",
                  "presentedBranch") ?? ""
    }

    static func modelFid(_ ctx: UITestRunContext)
        -> String {
        ctx.state("editor.bgSheet", "modelFid") ?? ""
    }

    static func steps() -> [UITestStep] {
        [
            // 步 1：夹具背景图附件落库。
            UITestStep(
                kind: "invoke",
                label: "setup bg attachment") {
                ctx, done in
                var out = UITestStepOutcome()
                let png = UITestFixtureTemplate
                    .solidPNG(30, 40, 60,
                              width: 120, height: 120)
                var ok = false
                if let png {
                    ok = ctx.library.putAttachment(
                        fid, png, name: fid + ".png")
                }
                out.assertions.append(a(
                    "bgs_put", ok, "1",
                    ok ? "1" : "0"))
                out.ok = ok
                done(out)
            },
            // 步 2：开夹具篇并置背景图（模型单点
            // setBgImage，与底表选图落值同路）。
            UITestStep(
                kind: "invoke",
                label: "open fixture + set bg") {
                ctx, done in
                var out = UITestStepOutcome()
                BridgeNavigationChannel.shared
                    .requestOpen(
                        memoId: ctx.fixtureId) {
                        result in
                        switch result {
                        case .failure(let e):
                            out.assertions.append(a(
                                "bgs_open", false,
                                "opened",
                                "rejected \(e.code)"))
                            out.ok = false
                            done(out)
                        case .success:
                            ctx.expectSeat = true
                            guard let editor =
                                EditorSeatRegistry
                                .shared.currentEditor
                            else {
                                out.assertions.append(a(
                                    "bgs_open", false,
                                    "seat", "missing"))
                                out.ok = false
                                done(out)
                                return
                            }
                            editor.setBgImage(fid)
                            pollStable(
                                ctx, timeoutMs: 5000, {
                                    modelFid(ctx) == fid
                                }) { ok in
                                out.assertions.append(a(
                                    "bgs_bg_set", ok,
                                    fid, modelFid(ctx)))
                                out.ok = ok
                                done(out)
                            }
                        }
                    }
            },
            // 步 3：开底表——呈报分支须落 image
            // （预览 + 换/移除钮形态）。
            UITestStep(
                kind: "invoke",
                label: "open sheet shows image") {
                ctx, done in
                var out = UITestStepOutcome()
                ctx.surface("editor.bgSheet")?
                    .actions["open"]?(nil)
                pollStable(ctx, timeoutMs: 5000, {
                    branch(ctx) == "image"
                }) { ok in
                    out.assertions.append(a(
                        "bgs_branch_image", ok,
                        "image", branch(ctx)))
                    out.ok = ok
                    done(out)
                }
            },
            // 步 4（核心判读）：同会话内第一次移
            // 除——呈报分支须 ≤3s 翻 add、模型已
            // 清，且窗口内 derive 记行 branch=add
            // 落于落值行之后（派生同拍到达的直
            // 接证据）。
            UITestStep(
                kind: "invoke",
                label: "remove once flips branch") {
                ctx, done in
                var out = UITestStepOutcome()
                ctx.markAction()
                ctx.surface("editor.bgSheet")?
                    .actions["removeImage"]?(nil)
                pollStable(ctx, timeoutMs: 3000, {
                    branch(ctx) == "add"
                        && modelFid(ctx) == "-"
                }) { ok in
                    out.assertions.append(a(
                        "bgs_flip_first", ok,
                        "add/-",
                        branch(ctx) + "/"
                            + modelFid(ctx)))
                    let entries = ctx.actionEntries()
                    let removeIdx = entries
                        .firstIndex {
                            $0.text.contains(
                                "EDIT bg image remove")
                        }
                    let deriveIdx = entries
                        .firstIndex {
                            $0.text.contains(
                                "EDIT bgsheet derive")
                                && $0.text.contains(
                                    "branch=add")
                        }
                    let ordered = removeIdx != nil
                        && deriveIdx != nil
                        && deriveIdx! > removeIdx!
                    out.assertions.append(a(
                        "bgs_derive_after_remove",
                        ordered,
                        "derive(branch=add) after "
                            + "remove entry",
                        "remove@"
                            + (removeIdx
                                .map { "\($0)" }
                                ?? "-")
                            + " derive@"
                            + (deriveIdx
                                .map { "\($0)" }
                                ?? "-")))
                    out.ok = ok && ordered
                    done(out)
                }
            },
            // 步 5：反向恢复背景图——分支须同拍
            // 回 image（双向同规，防单向侥幸）。
            UITestStep(
                kind: "invoke",
                label: "restore flips back") {
                ctx, done in
                var out = UITestStepOutcome()
                EditorSeatRegistry.shared
                    .currentEditor?
                    .setBgImage(fid)
                pollStable(ctx, timeoutMs: 3000, {
                    branch(ctx) == "image"
                        && modelFid(ctx) == fid
                }) { ok in
                    out.assertions.append(a(
                        "bgs_flip_back", ok,
                        "image/" + fid,
                        branch(ctx) + "/"
                            + modelFid(ctx)))
                    out.ok = ok
                    done(out)
                }
            },
            // 步 6：第二次移除同判（防一-shot：
            // 首轮的翻支不能靠「恰好赶上某次迟
            // 到更新」成立）。
            UITestStep(
                kind: "invoke",
                label: "remove again flips") {
                ctx, done in
                var out = UITestStepOutcome()
                ctx.surface("editor.bgSheet")?
                    .actions["removeImage"]?(nil)
                pollStable(ctx, timeoutMs: 3000, {
                    branch(ctx) == "add"
                        && modelFid(ctx) == "-"
                }) { ok in
                    out.assertions.append(a(
                        "bgs_flip_second", ok,
                        "add/-",
                        branch(ctx) + "/"
                            + modelFid(ctx)))
                    out.ok = ok
                    done(out)
                }
            },
            // 步 7：关底表 + 关篇收尾。
            UITestStep(
                kind: "invoke",
                label: "close sheet + editor") {
                ctx, done in
                var out = UITestStepOutcome()
                ctx.surface("editor.bgSheet")?
                    .actions["close"]?(nil)
                UITestScenarioBgFlash.closeEditor(
                    ctx) { ok in
                    out.assertions.append(a(
                        "bgs_close", ok, "1",
                        ok ? "1" : "0"))
                    out.ok = ok
                    done(out)
                }
            },
        ]
    }
}
#endif

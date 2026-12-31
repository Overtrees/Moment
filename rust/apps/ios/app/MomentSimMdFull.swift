// MomentSimMdFull.swift：MD 预览单宿主全
// 型景（md-full-types，308 B 件整替 L1）：
// 全块型+段型在单宿主内承载的行为断言——
// 编译账（面/点按段/overlay/定义锚/序号
// 推进）+活承载附件实态。负对照：空解析
// 原文兜底、未知型空段、folding 收起内文
// 不入面而序号照推进。仅 sim 编入。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    func planMdFullTypes() {
        func check(_ name: String, _ ok: Bool,
                   _ detail: String = "") {
            log("mdfull \(name) \(ok ? "PASS" : "FAIL")"
                + (detail.isEmpty ? "" : " \(detail)"))
        }
        let longCode = "let value = \""
            + String(repeating: "a", count: 90)
            + "\""
        let longCell = String(
            repeating: "长", count: 40)
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [
                self.para("mf-anchor", "上行对照甲"),
                self.para("mf-basic",
                    "# 标题甲\n\n正文乙"
                    + " [链接](https://example.com)"
                    + " $x^2$ 尾\n\n"
                    + "- [ ] 待办甲\n- [x] 待办乙\n"
                    + "- 普通项\n  - [ ] 子待办"),
                self.para("mf-quote",
                    "> 引用甲\n> - [ ] 引内待办\n\n"
                    + "> [!note]- 折叠题\n"
                    + "> 折内文丙\n> - [ ] 折内待办"),
                self.para("mf-code",
                    "```swift\n" + longCode
                    + "\nlet b = 2\n```"),
                self.para("mf-table",
                    "| 列甲 | 列乙 | 列丙 |\n"
                    + "| --- | --- | --- |\n"
                    + "| $x^2$ | 尾 | " + longCell
                    + " |"),
                self.para("mf-math",
                    "$$\\frac{a}{b}+\\sqrt{c}"
                    + "+\\sum_{i=1}^{n} x_i$$"),
                self.para("mf-foot",
                    "正文[^1]尾\n\n[^1]: 脚注文丁"),
                self.para("mf-image",
                    "图前 ![替代文]"
                    + "(https://example.com/x.png)"
                    + " 图后"),
                self.para("mf-divider",
                    "上段\n\n---\n\n下段"),
                self.para("mf-below", "下行对照乙"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(
                    UIResponder
                        .resignFirstResponder),
                to: nil, from: nil, for: nil)
        }
        step(1.6) {
            func compile(_ id: String,
                         width: CGFloat = 320)
                -> MdSingleHost.Result? {
                guard let b = self.ed.blocks.first(
                    where: { $0.id == id })
                else { return nil }
                return MdSingleHost.compile(
                    raws: self.ed.mdBlocks(for: b),
                    block: b, dark: false,
                    textWidth: width, wide: false,
                    library: self.library)
            }
            func taskOrdinals(
                _ taps: [MdSingleHost.TapSeg])
                -> [Int] {
                taps.compactMap {
                    if case .task(let n) = $0.kind {
                        return n
                    }
                    return nil
                }
            }
            // 基本型：标题/段落/列表原生串，
            // 待办先序含子项，行内公式入账。
            if let r = compile("mf-basic") {
                let s = r.attr.string
                check("basic-native",
                      s.contains("标题甲")
                          && s.contains("正文乙")
                          && s.contains("待办甲")
                          && taskOrdinals(r.taps)
                              == [0, 1, 2]
                          && r.inkWidth > 0,
                      "tasks=\(taskOrdinals(r.taps))")
                check("basic-math-tap",
                      !r.mathTaps.isEmpty,
                      "mathTaps=\(r.mathTaps.count)")
            } else {
                check("basic-native", false, "nil")
            }
            // 引用+folding callout：面在位、引
            // 内待办面内账、收起内文不入面、
            // 折内待办序号照推进（引内 0、折
            // 内隐藏占 1）。
            if let r = compile("mf-quote") {
                var calloutOk = false
                var innerTask: [Int] = []
                var innerText = ""
                for f in r.faces {
                    switch f.kind {
                    case .inner(let inner):
                        innerTask += taskOrdinals(
                            inner.taps)
                        innerText += inner.attr.string
                    case .callout(_, let folding,
                                  _, let inner):
                        calloutOk = folding == "-"
                            && inner == nil
                    default:
                        break
                    }
                }
                check("quote-face",
                      innerText.contains("引用甲")
                          && innerTask == [0],
                      "innerTasks=\(innerTask)")
                check("callout-folding-closed",
                      calloutOk
                          && !innerText
                              .contains("折内文丙"))
                // 开合后内文入面、折内待办序号
                // 续 1（隐藏期推进不漂移）。
                MdSingleHost.toggleFold(
                    blockId: "mf-quote", ordinal: 0,
                    folding: "-")
                if let r2 = compile("mf-quote") {
                    var openText = ""
                    var openTasks: [Int] = []
                    for f in r2.faces {
                        if case .callout(
                            _, _, _, let inner)
                            = f.kind,
                           let inner {
                            openText +=
                                inner.attr.string
                            openTasks +=
                                taskOrdinals(inner.taps)
                        }
                    }
                    check("callout-folding-open",
                          openText.contains("折内文丙")
                              && openTasks == [1],
                          "openTasks=\(openTasks)")
                } else {
                    check("callout-folding-open",
                          false, "nil")
                }
                MdSingleHost.toggleFold(
                    blockId: "mf-quote", ordinal: 0,
                    folding: "-")
            } else {
                check("quote-face", false, "nil")
            }
            // 超宽代码/表格：自然宽面+overlay
            // 横滚账，cell 账齐。
            if let r = compile("mf-code") {
                check("code-wide-overlay",
                      r.overlays.contains {
                          !$0.animated
                              && $0.natural.width > 320
                      } && r.faces.contains {
                          if case .code = $0.kind {
                              return true
                          }
                          return false
                      },
                      "overlays=\(r.overlays.count)")
            } else {
                check("code-wide-overlay", false, "nil")
            }
            if let r = compile("mf-table") {
                var cells = 0
                var cellMath = 0
                for f in r.faces {
                    if case .table(let cs, _)
                        = f.kind {
                        cells = cs.count
                        cellMath = cs.reduce(0) {
                            $0 + $1.mathTaps.count
                        }
                    }
                }
                check("table-wide-overlay",
                      cells == 6 && cellMath >= 1
                          && r.overlays.contains {
                              $0.natural.width > 320
                          },
                      "cells=\(cells) cellMath=\(cellMath)")
            } else {
                check("table-wide-overlay", false, "nil")
            }
            // 块公式面+脚注定义锚/回链+图面+
            // 分隔线面。
            if let r = compile("mf-math") {
                check("math-face",
                      r.faces.contains {
                          if case .math = $0.kind {
                              return true
                          }
                          return false
                      } && r.needsMath)
            } else {
                check("math-face", false, "nil")
            }
            if let r = compile("mf-foot") {
                let back = r.taps.contains {
                    if case .footBack = $0.kind {
                        return true
                    }
                    return false
                }
                check("footnotes",
                      !r.defs.isEmpty && back
                          && r.attr.string
                              .contains("脚注文丁")
                          && r.attr.string
                              .contains("↩"),
                      "defs=\(r.defs.count)")
            } else {
                check("footnotes", false, "nil")
            }
            if let r = compile("mf-image") {
                check("image-face",
                      r.faceN >= 1
                          && r.attr.string
                              .contains("图前")
                          && r.attr.string
                              .contains("图后"),
                      "faceN=\(r.faceN)")
            } else {
                check("image-face", false, "nil")
            }
            if let r = compile("mf-divider") {
                check("divider-face",
                      r.faceN >= 1
                          && r.attr.string
                              .contains("上段")
                          && r.attr.string
                              .contains("下段"))
            } else {
                check("divider-face", false, "nil")
            }
            // 负对照：空解析原文兜底、未知型
            // 空段不崩、窄宽不回退。
            if let b = self.ed.blocks.first(
                where: { $0.id == "mf-basic" }) {
                let empty = MdSingleHost.compile(
                    raws: [], block: b, dark: false,
                    textWidth: 320, wide: false,
                    library: self.library)
                let unknown = MdSingleHost.compile(
                    raws: [["Nope": ["x": 1]]],
                    block: b, dark: false,
                    textWidth: 320, wide: false,
                    library: self.library)
                let narrow = MdSingleHost.compile(
                    raws: self.ed.mdBlocks(for: b),
                    block: b, dark: true,
                    textWidth: 40, wide: true,
                    library: self.library)
                check("negctrl-empty-unknown-narrow",
                      empty.attr.string
                          .contains("标题甲")
                          && unknown.attr.length > 0
                          && narrow.attr.length > 0
                          && narrow.inkWidth > 0)
            }
            // 活承载实态：全型块各有承载且附
            // 件入串（面真上屏，非仅编译账）。
            let attach = MdDisplayRegistry.shared
            let live = ["mf-basic", "mf-quote",
                        "mf-code", "mf-table",
                        "mf-image", "mf-divider"]
                .map {
                    attach.attachTotal(blockId: $0)
                        ?? -1
                }
            check("live-carriers",
                  live.allSatisfy { $0 > 0 },
                  "attach=\(live)")
            self.snap("mdfull", "types")
        }
    }
}
#endif

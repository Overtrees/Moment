// 下期模拟器补验三景（2026-12-12 用户裁定排
// 下期）：附件多选/视频占位、光标全块型落位、
// 搜索横屏/Duo 胶囊贴合。仅 sim 构建编入，
// 生产包零残留（build-app2 不登记本文件）。
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    private func nextWrite(_ scene: String,
                           _ lines: [String]) {
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? (lines + ["DONE"]).joined(
            separator: "\n").write(
            to: dir.appendingPathComponent(
                "audit-md-\(scene).txt"),
            atomically: true, encoding: .utf8)
    }
    private func nextEditor(
        _ scene: String, _ texts: [String])
        -> (EditorModel, [BlockState]) {
        let blocks = texts.enumerated().map { i, t in
            BlockState(node: [
                "id": "sim-next-\(i)",
                "type": "paragraph",
                "children": [["text": t]],
            ])
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-\(scene)", title: scene,
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        return (ed, blocks)
    }

    /// 景 A 附件：真导入管线喂 3 合成文件（文
    /// 本/假 mp4/文本）验多文件并发入块；取消
    /// 一途验 pending 移除无块；末置合成进度
    /// 占位 job 供截图判占位面（进度值合成，
    /// 不冒充真拷贝进度）。picker 系统面另景。
    func openNextAttachScene() {
        let (ed, _) = nextEditor("next-attach", [
            "## SIM next-attach 附件导入",
            "下方应出现导入块与视频占位面。"])
        var lines: [String] = []
        let tmp = FileManager.default
            .temporaryDirectory
        func make(_ name: String, _ bytes: Int)
            -> URL {
            let u = tmp.appendingPathComponent(name)
            try? Data(repeating: 65, count: bytes)
                .write(to: u)
            return u
        }
        let urls = [make("sim-a.txt", 2048),
                    make("sim-v.mp4", 65536),
                    make("sim-b.txt", 1024)]
        let blocksBefore = ed.blocks.count
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2) {
            ed.startAttachImport(urls: urls)
            lines.append("start pending="
                + "\(ed.pendingImports.count) "
                + "video="
                + "\(ed.pendingImports.filter { $0.isVideo }.count)")
            func poll(_ left: Int) {
                if ed.pendingImports.isEmpty
                    || left <= 0 {
                    lines.append("imported pending="
                        + "\(ed.pendingImports.count) "
                        + "blocksDelta="
                        + "\(ed.blocks.count - blocksBefore) "
                        + "types="
                        + ed.blocks.map { $0.type }
                            .joined(separator: ","))
                    cancelPhase()
                    return
                }
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.5) {
                    poll(left - 1)
                }
            }
            func cancelPhase() {
                let big = make("sim-cancel.bin",
                               4_000_000)
                ed.startAttachImport(urls: [big])
                if let job = ed.pendingImports.first {
                    ed.cancelAttachImport(job)
                }
                let delta = ed.blocks.count
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 2) {
                    lines.append("cancel pending="
                        + "\(ed.pendingImports.count) "
                        + "blocksDeltaAfter="
                        + "\(ed.blocks.count - delta)")
                    // 合成占位面截图（进度/取消钮/
                    // 文件名体积判读）。
                    let job = AttachImportJob(
                        url: urls[1], name: "sim-v.mp4",
                        size: 65536, isVideo: true)
                    job.progress = 0.42
                    ed.pendingImports.append(job)
                    lines.append("placeholder "
                        + "syntheticProgress=0.42")
                    nextWrite("next-attach", lines)
                }
            }
            poll(40)
        }
    }

    /// 景 A2 picker 系统面：真 DocumentPicker
    /// （multi=true）呈现截图，多选形态判读；
    /// 系统面内选文件不可达，登记真机。
    func openNextPickerScene() {
        _ = nextEditor("next-picker", [
            "## SIM next-picker", "picker 呈现中"])
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2) {
            guard let win = UIApplication.shared
                .windows.first(where: { $0.isKeyWindow })
                ?? UIApplication.shared.windows.first,
                  let root = win.rootViewController
            else { return }
            var top = root
            while let p = top.presentedViewController {
                top = p
            }
            let host = UIHostingController(
                rootView: Color.clear.sheet(
                    isPresented: .constant(true)) {
                    DocumentPicker(
                        types: [.item], multi: true,
                        onPick: { _ in })
                })
            top.present(host, animated: true)
            nextWrite("next-picker",
                      ["picker presented multi=1"])
        }
    }

    /// 景 B 光标全块型：逐块合成点按走
    /// handleEditTap 真链（不冒充真触摸），
    /// MD 预览型先 beginMdEdit 入编辑面再点
    /// 按；记 kind/branch/sel 相对段偏移/
    /// firstResponder。已聚焦二次点按验移位。
    func openNextCaretScene() {
        let texts = [
            "普通文本段落光标落位对照行文字",
            "## 标题块光标落位对照",
            "- [ ] 待办项光标落位对照",
            "- 列表项光标落位对照文字",
            "```swift\nlet total = 320\n```",
            "$$\nE = mc^2 + 320\n$$",
            "> 引用块光标落位对照文字",
            "> [!TIP] 提示块光标落位对照",
        ]
        let names = ["plain", "heading", "todo",
                     "list", "code", "math",
                     "quote", "callout"]
        let (ed, blocks) = nextEditor(
            "next-caret", texts)
        var lines: [String] = []
        func tap(_ idx: Int, frac: CGFloat,
                 tag: String) {
            let b = blocks[idx]
            guard let tv = ed.tvForBlock(b.id) else {
                lines.append("\(names[idx]) \(tag) "
                    + "tv=nil kind="
                    + ed.mdKind(for: b))
                return
            }
            var segY: CGFloat = 14
            var segX: CGFloat = 0
            var segW = tv.bounds.width
            var segLoc = 0
            if let rc = tv.delegate
                as? RunCoordinator,
               let f = rc.segmentFrames[b.id] {
                segY = f.minY + f.height / 2
                segX = f.minX
                segW = f.width
            }
            if let rc = tv.delegate
                as? RunCoordinator,
               let s = rc.runMap.segment(
                   forBlockId: b.id) {
                segLoc = s.range.location
            }
            let g = SimTapGesture()
            g.pt = CGPoint(x: segX + segW * frac,
                           y: segY)
            tv.perform(
                Selector(("handleEditTap:")), with: g)
            let sel = tv.selectedRange
            lines.append("\(names[idx]) \(tag) kind="
                + ed.mdKind(for: b)
                + " branch=" + ed.mdBranch(for: b)
                + " fr="
                + "\(tv.isFirstResponder ? 1 : 0)"
                + " selRel=\(sel.location - segLoc)"
                + " selLen=\(sel.length)"
                + " segW=\(Int(segW))")
        }
        func step(_ idx: Int) {
            guard idx < blocks.count else {
                nextWrite("next-caret", lines)
                return
            }
            let b = blocks[idx]
            let kind = ed.mdKind(for: b)
            if kind != "plain" && kind != "rich" {
                ed.beginMdEdit(b)
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.9) {
                tap(idx, frac: 0.55, tag: "tap1")
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.5) {
                    tap(idx, frac: 0.2, tag: "tap2")
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.5) {
                        step(idx + 1)
                    }
                }
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 3) { step(0) }
    }

    /// 景 C 搜索胶囊贴合：activateSearch 升真
    /// 键盘，量键盘帧顶/搜索字段帧/胶囊底推
    /// 算间距（字段高40居中于52*scale胶囊）、
    /// homeForm/竖栏钮帧。横屏与 Duo 矩阵同景。
    func openNextSearchKbScene() {
        for i in 0..<12 {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.0
                    + Double(i) * 0.5) {
                activateSearch()
            }
        }
        var kbTop: CGFloat = -1
        var kbH: CGFloat = 0
        let obs = NotificationCenter.default
            .addObserver(
                forName: UIResponder
                    .keyboardDidChangeFrameNotification,
                object: nil, queue: .main) { n in
                if let v = n.userInfo?[UIResponder
                    .keyboardFrameEndUserInfoKey]
                    as? NSValue {
                    kbTop = v.cgRectValue.minY
                    kbH = v.cgRectValue.height
                }
            }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8) {
            NotificationCenter.default
                .removeObserver(obs)
            let duo = DuoChrome.shared
            var lines: [String] = []
            lines.append("win="
                + "\(Int(duo.winSize.width))x"
                + "\(Int(duo.winSize.height)) "
                + "form=" + duo.homeForm.rawValue
                + " capsule="
                + "\(duo.searchUsesKeyboardCapsule ? 1 : 0)"
                + " scale=\(duo.chromeScale) "
                + "kbTop=\(Int(kbTop)) kbH=\(Int(kbH))")
            func findField(_ v: UIView)
                -> UITextField? {
                if let f = v as? UITextField {
                    return f
                }
                for c in v.subviews {
                    if let r = findField(c) {
                        return r
                    }
                }
                return nil
            }
            var field: UITextField?
            for w in UIApplication.shared.windows
            where w.windowLevel == .normal {
                if let f = findField(w) {
                    field = f
                    break
                }
            }
            if let f = field {
                let fr = f.convert(f.bounds, to: nil)
                let capsuleH = 52 * duo.chromeScale
                let capsuleBottom = fr.maxY
                    + (capsuleH - fr.height) / 2
                lines.append("field x=\(Int(fr.minX)) "
                    + "y=\(Int(fr.minY)) "
                    + "w=\(Int(fr.width)) "
                    + "h=\(Int(fr.height)) "
                    + "fr=\(f.isFirstResponder ? 1 : 0) "
                    + "capsuleBottom="
                    + "\(Int(capsuleBottom)) "
                    + "gapToKb="
                    + "\(Int(kbTop - capsuleBottom))")
            } else {
                lines.append("field=nil")
            }
            // 竖栏钮帧（右上两钮：不贴顶判读）。
            var btns: [String] = []
            func hunt(_ v: UIView) {
                if v is UIButton {
                    let fr = v.convert(v.bounds,
                                       to: nil)
                    if fr.width >= 40
                        && fr.minX
                            > duo.winSize.width - 160
                        && fr.minY < 320 {
                        btns.append(
                            "btn x=\(Int(fr.minX)) "
                            + "y=\(Int(fr.minY)) "
                            + "w=\(Int(fr.width)) "
                            + "h=\(Int(fr.height))")
                    }
                }
                v.subviews.forEach(hunt)
            }
            UIApplication.shared.windows
                .filter { $0.windowLevel == .normal }
                .forEach(hunt)
            lines += btns
            nextWrite("next-search-kb", lines)
        }
    }
}
#endif

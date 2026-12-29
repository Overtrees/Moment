// MomentEditorModelDragExport.swift：EditorModel 作用域拆分（拖拽落点与单篇导出面）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    /// 行几何回报门（滚动优化 A）：位置类量测
    /// （frameMin/winMin/faceMin）仅在消费方在席
    /// 时逐帧回报——按压/拖拽（拾起原点、跨栏
    /// 快照）与浮层锚定（卡菜单/斜杠/原子/链接）；
    /// 平时零回报，滚动帧不跑逐行闭包。开门拍
    /// 行面以当刻几何刷新（见 BlockRow/RunRow），
    /// 尺寸类量测（height/rowW/face 尺寸）不入
    /// 门、恒随布局回报。
    var rowGeometryLive: Bool {
        pressingId != nil || draggingId != nil
            || cardMenuBlockId != nil
            || panelSessionActive
    }
    /// 锚行开门刷新后 bump 代次：浮层以新帧
    /// 重演算（非锚行刷新不触发）。
    func noteGeometryRefreshed(id: String) {
        if id == cardMenuBlockId
            || id == slashBlockId
            || id == slashAnchorBlockId
            || id == atomEdit?.blockId
            || id == linkFormBlockId {
            geometryEpoch += 1
        }
    }
    /// 拖拽态单点复位（M-10）：手势取消与行卸载两
    /// 路共用——除跟手量外，拾起骑乘的菜单（形态
    /// U 后单层单字段）一并按 id 清除，防取消后孤
    /// 儿菜单残留在已复位行上（Web 菜单会话随手势
    /// 终局消亡、无此残留面）。原地松手（onDrop →
    /// commitDrag）不经此路：菜单留待点选是定案
    /// 设计。
    /// 按压充能置位（引擎 arm 回调）：预热拾
    /// 起触感生成器，充能面随 pressingId 呈现。
    func pressArm(id: String) {
        // 编辑中段恒不 arm（线E 双守卫之二，引擎
        // arm 时刻复检为之一）：pressingId 只属
        // 拾起武装面，编辑会话内残留即孤儿呈现。
        guard editingBlockId != id else {
            DiagLog.shared.log(.trace,
                "DRAG press arm skip editing id=\(id)")
            return
        }
        pressingId = id
        DragLift.Haptics.preparePickup()
    }

    /// 按压充能终局（引擎 end 回调）：仅清自
    /// 己的充能态，不碰已交接的拖拽态。
    func pressEnd(id: String) {
        if pressingId == id { pressingId = nil }
    }

    func clearDragState(for id: String) {
        if pressingId == id { pressingId = nil }
        if draggingId == id {
            draggingId = nil
            dragDy = 0
            dragLiftComp = .zero
            // 跨栏几何会话同点清零（P-08）：快
            // 照/指针原点/打点已记值不跨会话残
            // 留，防下次拾起误用旧帧。
            dragDx = 0
            dragGeomRects = []
            dragGeomIds = []
            dragPointer0 = nil
            dragTargetLogged = -1
        }
        if cardMenuBlockId == id {
            cardMenuBlockId = nil
        }
    }

    /// 跨栏几何快照捕获（P-08）：independent 拾
    /// 起瞬间冻结各行窗口帧。任一行帧未回报
    /// （!rowMeasured 或 rowW/height 为 0）即
    /// 整快照放弃并记行
    /// ——落点回退 dy 累加路 + 栏内钳制，行为
    /// 不劣于旧口径（决策记行，红线第 9 条）。
    /// 指针原点：引擎拾起点优先；驱动面无点时
    /// 回退被拖块自身帧中心（场景以合成帧驱动
    /// 时落点仍由同一指针规则决定）。
    func captureDragGeom(pointer: CGPoint?) {
        dragGeomRects = []
        dragGeomIds = []
        dragPointer0 = nil
        dragTargetLogged = -1
        guard columnsActive, twoPaneIndependent,
              let did = draggingId,
              let from = blocks.firstIndex(
                  where: { $0.id == did })
        else { return }
        var rects: [DragTargetRect] = []
        rects.reserveCapacity(blocks.count)
        for b in blocks {
            guard b.rowMeasured, b.rowW > 0,
                  b.height > 0 else {
                DiagLog.shared.log(.warn,
                    "DRAG geom missing id=\(b.id) "
                    + "fallback=dy src=editor-drag")
                return
            }
            rects.append(DragTargetRect(
                x: Double(b.winMinX),
                y: Double(b.winMinY),
                w: Double(b.rowW),
                h: Double(b.height)))
        }
        dragGeomRects = rects
        dragGeomIds = blocks.map { $0.id }
        dragPointer0 = pointer ?? CGPoint(
            x: CGFloat(rects[from].x
                + rects[from].w / 2),
            y: CGFloat(rects[from].y
                + rects[from].h / 2))
        DiagLog.shared.log(.trace,
            "DRAG geom captured n=\(rects.count) "
            + "b=\(columnBoundaryIndex)")
    }

    /// 跨栏落点单点（P-08）：快照在位且拖拽期
    /// 间块集未变（ids 对账）时，以拾起原点 +
    /// 双轴位移为当前指针、经 DragTargetCore
    /// 指针规则求文档序落点；否则回 nil（调用
    /// 方走 dy 累加回退路）。commitDrag 与
    /// dragShift 同源消费本点，落点/让位不分叉。
    func dragTargetIndex() -> Int? {
        guard let did = draggingId,
              let from = blocks.firstIndex(
                  where: { $0.id == did }),
              dragGeomActive,
              dragGeomIds == blocks.map({ $0.id }),
              let p0 = dragPointer0
        else { return nil }
        return DragTargetCore.targetIndex(
            rects: dragGeomRects, from: from,
            px: Double(p0.x + dragDx),
            py: Double(p0.y + dragDy))
    }

    /// 落点变化打点（P-08）：dragMove 每帧调用，
    /// 落点下标变化才记行（目标栏一并记），逐
    /// 帧不刷屏；无快照恒不记。
    func logDragTargetIfChanged() {
        guard let t = dragTargetIndex(),
              t != dragTargetLogged,
              let p0 = dragPointer0
        else { return }
        dragTargetLogged = t
        let col = DragTargetCore.pointerColumn(
            rects: dragGeomRects,
            boundary: columnBoundaryIndex,
            px: Double(p0.x + dragDx))
        DiagLog.shared.log(.trace,
            "DRAG target to=\(t) col=\(col)")
    }

    /// 回退路落点单点（任务34 抽取）：dy 累加
    /// 过半换位 + 栏内钳制，commitDrag 与跟手
    /// 落点刻度同源消费——刻度响的位与落位
    /// 的位恒同账，不另算副本。
    func dragFallbackTarget(from: Int) -> Int {
        let gap: CGFloat = 6
        var to = from
        if dragDy > 0 {
            var acc: CGFloat = 0
            var j = from
            while j + 1 < blocks.count {
                let h = (blocks[j + 1].height > 0
                    ? blocks[j + 1].height : 40) + gap
                if dragDy > acc + h / 2 {
                    acc += h; j += 1; to = j
                } else { break }
            }
        } else if dragDy < 0 {
            var acc: CGFloat = 0
            var j = from
            while j - 1 >= 0 {
                let h = (blocks[j - 1].height > 0
                    ? blocks[j - 1].height : 40) + gap
                if -dragDy > acc + h / 2 {
                    acc += h; j -= 1; to = j
                } else { break }
            }
        }
        if columnsActive, twoPaneIndependent,
           blocks.count > 1 {
            let b = columnBoundaryIndex
            if from < b { to = min(to, b - 1) }
            else { to = max(to, b) }
        }
        return to
    }

    /// 当前落点（两路统一读面）：跨栏快照在
    /// 位走指针规则，余走回退账。跟手刻度与
    /// Diag target 行共消费。
    func dragCurrentTarget() -> Int? {
        guard let did = draggingId,
              let from = blocks.firstIndex(
                  where: { $0.id == did })
        else { return nil }
        if columnsActive, twoPaneIndependent,
           let t = dragTargetIndex() { return t }
        return dragFallbackTarget(from: from)
    }

    /// 拖拽落点两路（P-08）：independent 且跨栏
    /// 几何快照在位时走 DragTargetCore 指针规则
    /// （可跨栏，落点 = 文档序插入位）；否则回退
    /// 按各块实测高累加（Web 口径；固定步距对高
    /// 块必错位）+ 栏内钳制。行间隙 6 与 BlockRow
    /// 排版一致。
    func commitDrag() {
        guard let id = draggingId,
              let from = blocks.firstIndex(where: { $0.id == id })
        else {
            draggingId = nil; dragDy = 0; dragDx = 0
            dragGeomRects = []; dragGeomIds = []
            dragPointer0 = nil; dragTargetLogged = -1
            dragLiftComp = .zero
            return
        }
        var to = from
        // 跨栏标记（主路专用）：来源栏 ≠ 落点栏
        // 时为真；回退路恒 nil（落盘后记行区分）。
        var crossFlag: Bool? = nil
        if columnsActive, twoPaneIndependent,
           let target = dragTargetIndex() {
            to = target
            let b = columnBoundaryIndex
            crossFlag = DragTargetCore.column(
                of: from, boundary: b)
                != DragTargetCore.column(
                    of: to, boundary: b)
        } else {
            // 回退账单点（任务34）：与跟手刻度
            // 同源 dragFallbackTarget（含 M-09
            // 栏内钳制口径），旧内联副本整删。
            to = dragFallbackTarget(from: from)
        }
        // F-16 拖拽维护 layout 锚：重排前以现 layout
        // 记有效分界数（锚不存在则分界纯由内容决
        // 定、无锚可维护）；independent 锚在位时，
        // 重排后名单按新序以同一分界数切分重写、
        // mode 保留——否则窄屏休眠期跨锚拖拽令名
        // 单与新序脱钩、回宽屏时分界跳位（Web
        // move_block 拖拽维护同口径）。flow 不读不
        // 写 layout 分界，不在此列。
        let anchorMode = layout?["mode"] as? String
            ?? "independent"
        let anchorBoundary = layout.flatMap {
            Self.normalizeBoundary(blocks: blocks,
                                   layout: $0)
        }
        if to != from {
            pushHistory()
            let moved = blocks.remove(at: from)
            blocks.insert(moved, at: to)
            if anchorMode == "independent",
               let ab = anchorBoundary {
                let ids = blocks.map { $0.id }
                layout = ["version": 1,
                          "mode": anchorMode,
                          "left": Array(ids[..<ab]),
                          "right": Array(ids[ab...])]
                DiagLog.shared.log(.trace,
                    "EDIT drag anchor maintained "
                    + "boundary=\(ab)")
            }
            if let cross = crossFlag {
                // 跨栏落位记行（P-08）：trace 完
                // 整性面——拾起 geom captured →
                // target 变化行 → 本行 → 锚维护行
                // 四段可由 Diag 完整读出。
                DiagLog.shared.log(.info,
                    "DRAG commit from=\(from) "
                    + "to=\(to) cross=\(cross)" + " src=editor-drag")
            }
            scheduleSave()
        }
        draggingId = nil; dragDy = 0; dragDx = 0
        dragGeomRects = []; dragGeomIds = []
        dragPointer0 = nil; dragTargetLogged = -1
        dragLiftComp = .zero
    }

    // ── 单篇导出（整链重写 impl_export_snapshot_
    // rewrite：MD/HTML/PDF 三路共用 ExportContext
    // 当下真值——头像/背景/明暗/双栏/文件表全量入
    // 链，生成器为 ExportMarkdown / ExportHtml 新
    // 链；旧生成器整链已退役删除） ──

    func exportFile(format: String) -> URL? {
        let ctx = ExportContextBuilder.build(editor: self)
        if format == "md-bundle" {
            // 资产包形态（线 AM）：zip 字节落盘，
            // 文件名含笔记名；失败不回落单文件冒充。
            let mdName = ExportFormat.fileName(
                title: title, ext: "md")
            guard let zip = ExportMarkdown.bundleZipData(
                ctx: ctx, mdName: mdName,
                optionsJSON: ExportImagePrefs.json)
            else {
                DiagLog.shared.log(.error,
                    "单篇导出 md-bundle 失败 id=\(item.id)"
                    + " src=md-bundle")
                return nil
            }
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent(ExportFormat.fileName(
                    title: title, ext: "zip"))
            do {
                try zip.write(to: url, options: .atomic)
                DiagLog.shared.log(.info,
                    "单篇导出 md-bundle ok bytes=\(zip.count)"
                    + " id=\(item.id)"
                    + " embedded=\(ctx.files.count)"
                    + " missing=\(ctx.missingFiles.count)"
                    + " \(ExportImagePrefs.diagFace)"
                    + " src=md-bundle")
                return url
            } catch {
                DiagLog.shared.log(.error,
                    "单篇导出 md-bundle 失败: \(error)"
                    + " src=md-bundle")
                return nil
            }
        }
        let content = format == "md"
            ? ExportMarkdown.document(
                ctx: ctx,
                optionsJSON: ExportImagePrefs.json)
            : ExportHtml.document(
                ctx: ctx,
                imageOptionsJSON: ExportImagePrefs.json)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(ExportFormat.fileName(
                title: title, ext: format))
        do {
            try content.write(to: url, atomically: true,
                              encoding: .utf8)
            DiagLog.shared.log(.info,
                "单篇导出 \(format) ok bytes="
                + "\(content.utf8.count) id=\(item.id)"
                + " embedded=\(ctx.files.count)"
                + " missing=\(ctx.missingFiles.count)"
                + " \(ExportImagePrefs.diagFace)")
            return url
        } catch {
            DiagLog.shared.log(.error,
                "单篇导出 \(format) 失败: \(error)")
            return nil
        }
    }

    /// HTML 单篇导出分享（任务25）：落盘与
    /// exportFile 同口径，另以同一份文档渲染分享
    /// 预览首屏图（系统 QL 缩略图卡空白根治，
    /// SharePreviewItemSource）；预览失败回 nil
    /// 图、分享照常（裸 URL 回落）。
    func exportHTMLShare(
        completion: @escaping (URL?, String, UIImage?) -> Void) {
        let ctx = ExportContextBuilder.build(editor: self)
        let content = ExportHtml.document(
            ctx: ctx,
            imageOptionsJSON: ExportImagePrefs.json)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(ExportFormat.fileName(
                title: title, ext: "html"))
        do {
            try content.write(to: url, atomically: true,
                              encoding: .utf8)
        } catch {
            DiagLog.shared.log(.error,
                "单篇导出 html 失败: \(error)")
            completion(nil, ctx.displayTitle, nil)
            return
        }
        DiagLog.shared.log(.info,
            "单篇导出 html ok bytes="
            + "\(content.utf8.count) id=\(item.id)"
            + " embedded=\(ctx.files.count)"
            + " missing=\(ctx.missingFiles.count)")
        ExportSharePreviewRenderer.render(html: content) {
            image in completion(url, ctx.displayTitle, image)
        }
    }

    /// 内容卡图片生成（图片卡+文本双载）：干净
    /// 原生渲染（标题一次+摘要+正文摘录+来源，
    /// 首图 aspect-fit），绝不引导出 HTML 文档
    /// ——旧路缩略含编辑页眉 chrome 且居中裁切
    /// （2026-12-26 真机定因，见 ShareCard 合成
    /// 面注）。深浅/首图认导出上下文（ctx.dark/
    /// 文件表同源），合成失败回 nil，调用方回
    /// 落纯文本分享不阻断。Diag info 记
    /// image=1/0、dark 与两段字数真值（L2 决策：
    /// 双载与回落分叉点，src=export）。
    func shareCardImage(
        title: String, summary: String,
        body: String, source: String,
        completion: @escaping (UIImage?) -> Void) {
        let ctx = ExportContextBuilder.build(editor: self)
        // 首图：数据序首个带图块认文件表解码，
        // 缺失/解码失败为 nil 走纯文卡不阻断。
        var firstImage: UIImage?
        for block in ctx.blocks {
            guard ["image", "gallery", "imgTextCard",
                   "imageTextRow"].contains(block.type),
                  let fid = block.fileId
                    ?? (ExportFiles.galleryItems(block)
                        .first?["fileId"] as? String),
                  let entry = ctx.files[fid],
                  entry.isImage,
                  let comma = entry.dataURL
                    .firstIndex(of: ","),
                  let data = Data(base64Encoded: String(
                    entry.dataURL[
                        entry.dataURL.index(after: comma)...])),
                  let decoded = UIImage(data: data)
            else { continue }
            firstImage = decoded
            break
        }
        let image = ShareCardImageComposer.compose(
            title: title, summary: summary,
            body: body, source: source,
            dark: ctx.dark, image: firstImage)
        DiagLog.shared.log(
            image != nil ? .info : .warn,
            "EXPORT share card image="
            + (image != nil ? "1" : "0")
            + " dark=\(ctx.dark ? 1 : 0)"
            + " summary=\(summary.count)"
            + " body=\(body.count)"
            + " photo=\(firstImage != nil ? 1 : 0)"
            + " src=export")
        completion(image)
    }

    func exportPDF(completion: @escaping (URL?) -> Void) {
        // 阶段二换核：ctx 入口自绘优先、失败回落
        // html 打印链（路由记账在 PdfMaker 内）。
        let ctx = ExportContextBuilder.build(editor: self)
        let maker = PdfMaker()
        pdfMaker = maker
        maker.make(ctx: ctx,
                   fileName: ExportFormat.fileName(
                       title: title, ext: "pdf")) {
            [weak self] url in
            self?.pdfMaker = nil
            if url != nil {
                DiagLog.shared.log(.info,
                    "单篇导出 pdf ok id="
                    + "\(self?.item.id ?? "?")")
            } else {
                DiagLog.shared.log(.error,
                    "单篇导出 pdf 失败")
                FailToast.shared.showError(Lang.t("failtoast.pdf_failed"))
            }
            completion(url)
        }
    }

    // ── 双栏派生单点（SZ216 体量续拆自
    // MomentEditorModel.swift 迁入：核心文件合流
    // 后 1022 行超限，本段为编辑器与导出共用的
    // 纯派生面、与本文件导出作用域同族）──

    /// 双栏模式决议单点（init 与首页多选导出共用：
    /// mode 在位优先；有 layout 无 mode 默认
    /// independent（G-2）；无 layout 读用户级默认）。
    /// 自 init 逐字抽出——首页导出不构造 EditorModel
    /// （其 init 对空/原子尾文档有补块落盘副作用，
    /// 导出是只读路径不得触发），派生口径恒经此点，
    /// 不许出现第二份决议（impl_list_multiselect）。
    static func twoPaneIndependent(
        for item: MemoItem) -> Bool {
        let rawLayout = item.raw["layout"]
            as? [String: Any]
        if let mode = rawLayout?["mode"] as? String {
            return mode == "independent"
        }
        if rawLayout != nil { return true }
        // 无 layout：形态分档默认（手机关、
        // Duo/iPad 开）；用户手动开关按形态
        // 分键记忆，旧单键只作 Duo/iPad 存量
        // 承接，手机不被平板偏好带开。
        let form = DuoChrome.shared.twoPaneForm
        let key = "editorIndependentScroll."
            + form.rawValue
        if let v = UserDefaults.standard
            .object(forKey: key) as? Bool {
            return v
        }
        if form == .duoPad,
           let v = UserDefaults.standard.object(
               forKey: "editorIndependentScroll")
               as? Bool {
            return v
        }
        return DuoChrome.twoPaneDefaultOn(form)
    }

    /// 当前有效分界：independent 走锚优先、flow 恒走
    /// 规范估高（Web 口径：flow 不读不写 layout 分界）。
    var columnBoundaryIndex: Int {
        let canonical = Self.columnBoundary(
            blocks: blocks, layout: layout,
            independent: twoPaneIndependent)
        // flow 编辑期冻结（账见 Model 声明）：
        // 首读捕获右栏首块 id，会话内分界只认
        // 该 id 当前位置（插入/删除随块移），
        // 块被删或会话结束解冻回规范分界。
        // 冻结会话面扩（284）：组字/落焦/面板
        // 会话内块高随冻结帧变、规范分界随高
        // 翻转致内容栏间跳位、输入行换栏不
        // 可见；会话谓词认 editing∨focus∨
        // panel，任一在位分界只认捕获块 id。
        guard columnsActive, !twoPaneIndependent,
              editingBlockId != nil
                || focusBlockId != nil
                || panelSessionActive else {
            frozenFlowBoundaryActive = false
            frozenFlowBoundaryBlockId = nil
            return canonical
        }
        if !frozenFlowBoundaryActive {
            frozenFlowBoundaryActive = true
            frozenFlowBoundaryBlockId =
                canonical < blocks.count
                ? blocks[canonical].id : nil
            return canonical
        }
        guard let fid = frozenFlowBoundaryBlockId
        else { return blocks.count }
        guard let idx = blocks.firstIndex(
            where: { $0.id == fid }) else {
            frozenFlowBoundaryActive = false
            frozenFlowBoundaryBlockId = nil
            return canonical
        }
        return idx
    }

    /// 有效分界派生单点（实例面与首页多选导出共用：
    /// 导出不构造 EditorModel，分界口径恒经此点，
    /// impl_list_multiselect）。
    static func columnBoundary(
        blocks: [BlockState],
        layout: [String: Any]?,
        independent: Bool) -> Int {
        if independent, let l = layout,
           let b = normalizeBoundary(
               blocks: blocks, layout: l) {
            return b
        }
        return canonicalBoundary(blocks: blocks)
    }
}

// ── 首页列表多选模式（impl_list_multiselect，
// 用户 2026-12-03 定案 + 同日改判 + 交互细节追
// 加）：长按一篇进多选（该篇即勾选）→ 勾选后底
// 部操作栏（导出/删除）→ 导出选格式（MD/HTML/
// PDF），多篇再选打包（ZIP 每篇一文件 / 合并为
// 一份逐篇分段）；删除走批量软删单点 + 整组撤
// 销。导出生成全走现行导出链（ExportContext-
// Builder 双入口同体、ExportMarkdown/ExportHtml/
// PdfMaker 同出口），不另写生成路径；删除全走
// stagePendingDeletion 登记核心，不新开删除路
// 径。交互口径：长按按下态（0.98 缩放 + 按压底
// 色，0.22 弹簧——与编辑页按压同族、与拖拽拾起
// 的玻璃框+0.97 呈现有意区分）、勾选圈出现/填充
// 动画、操作栏 0.28/0.86 弹簧上滑淡入（与撤销
// toast/底表同族）、计数 numericText 过渡；全部
// 态值走 T 令牌与现行 ButtonStyle，不写裸值。
import Foundation
import SwiftUI
import UIKit

extension ListView {

    // MARK: - 状态操作（进/出/切换，决策点逐点记行）

    /// 进多选单点（列表行长按与网格卡长按同出此
    /// 点，桥 home.row 动作 multiSelect 亦经此）：
    /// 该篇即勾选；已在多选态时长按不重入（点按
    /// 切换承担勾选变更，长按无第二语义）。
    func enterMultiSelect(id: String) {
        multiSelect.enterFromRow(id: id)
    }

    /// 勾选切换（多选态点按行）：即时态变更——勾
    /// 选圈填充与计数过渡由呈现侧动画承担。
    func toggleMultiSelect(id: String) {
        multiSelect.toggleFromRow(id: id)
    }

    /// 退出多选单点（取消钮/动作完成/桥动作同出此
    /// 点）：清勾选集与全部呈现态。
    func exitMultiSelect() {
        // 锁定验证中不退出（过渡批二整栏冻
        // 结）：动作收口先复位 lockVerifying
        // 再经本点退出，不受此守卫。
        guard !multiSelect.lockVerifying else {
            return
        }
        guard multiSelect.active
                || !multiSelect.selection.isEmpty
        else { return }
        multiSelect.active = false
        multiSelect.selection = []
        multiSelect.pressingId = nil
        multiSelect.sheetStage = .none
        DiagLog.shared.log(.trace, "APP multi exit")
    }

    /// 当前勾选的实存篇（呈现序 = 库序，列表呈现
    /// 与库同序派生；已删/已恢复篇自动不在内——
    /// 计数与动作的目标集恒以本派生为准，不读
    /// selection 原始集）。
    var multiSelectedMemos: [MemoItem] {
        library.memos.filter {
            multiSelect.selection.contains($0.id)
        }
    }

    /// 选集锁定篇数（批二预告/验证含 N 单
    /// 源）：认实存派生同 multiSelectedMemos。
    var multiLockedCount: Int {
        multiSelectedMemos.filter { $0.locked }.count
    }

    // MARK: - 删除（批量软删单点）

    /// 多选删除：目标集先取实存派生 → 退出多选
    /// （栏先退场）→ softRemoveBatch 逐篇走登记
    /// 核心 + 一次撤销 toast（整组可撤销）。
    func multiDelete() {
        // 锁定验证中整栏冻结含删除（过渡批二，
        // 桥路同经本点不绕栏禁用）。
        guard !multiSelect.lockVerifying
        else { return }
        let items = multiSelectedMemos
        guard !items.isEmpty else { return }
        exitMultiSelect()
        library.softRemoveBatch(items)
    }

    // MARK: - 导出（格式 → 打包 → 生成 → 分享）

    /// 导出面板呈现绑定（两段共用一个 sheet）。
    var multiExportSheetPresented: Binding<Bool> {
        Binding(
            get: { multiSelect.sheetStage != .none },
            set: { presented in
                if !presented {
                    multiSelect.sheetStage = .none
                }
            })
    }

    /// 选格式：单篇直出（无打包段）；多篇进打
    /// 包段。批二：单篇含锁定先验证、阶段保
    /// 留至验证过（runMultiExport 关阶段），失
    /// 败不丢格式/选项段。
    func chooseMultiFormat(_ format: String) {
        guard !multiSelect.lockVerifying else { return }
        multiSelect.format = format
        if multiSelectedMemos.count > 1 {
            multiSelect.sheetStage = .package
            DiagLog.shared.log(.info,
                "APP multi export format=\(format) "
                + "→ package stage")
        } else {
            runMultiExport(package: .single)
        }
    }

    /// 选打包（打包段两钮）：阶段保留至锁定验
    /// 证过，失败留打包段重试（批二）。
    func chooseMultiPackage(_ package: MultiPackage) {
        guard !multiSelect.lockVerifying else { return }
        runMultiExport(package: package)
    }

    /// 生成管线（桥 home.view 动作 multiExport 与
    /// 面板同出此点——检测面与用户面同链）：上下
    /// 文经 ExportContextBuilder.build(memo:) 逐篇
    /// 构建（不构造 EditorModel），产物形态按
    /// format × package 分派到现行出口；完成后置
    /// 呈现分享（UIKit 呈现链）+ 记 manifest + 退出多选。
    // 入口 runMultiExport 在 MomentNoteLock
    // （锁定守卫包装），本点为验证后生成管线。
    func runMultiExportVerified(
        package: MultiPackage) {
        let memos = multiSelectedMemos
        guard !memos.isEmpty else { return }
        let format = multiSelect.format
        let ctxs = memos.map {
            ExportContextBuilder.build(
                memo: $0, library: library)
        }
        exitMultiSelect()
        DiagLog.shared.log(.info,
            "APP multi export start format=\(format) "
            + "package=\(package) n=\(ctxs.count) "
            + (format == "pdf"
                ? "tier=off"
                : ExportImagePrefs.diagFace)
            + " src=home-multi")
        // 可视化进度（线 BP）：进行中条先行呈现，
        // 生成段延后一拍 runloop——同步生成（MD/
        // HTML/ZIP）若同拍直跑，主线程被占、条无
        // 从上屏（用户以为失败的根因）；延后一拍
        // 让条与 sheet 退场先落帧。完成态由
        // finishMultiExport 顶替、失败态由各失败
        // 点 showError 顶替（同呈现面单条覆盖）。
        FailToast.shared.showProgress(
            Lang.t("export.exporting"))
        DispatchQueue.main.async { [self] in
            generateMultiExport(
                package: package, format: format,
                ctxs: ctxs)
        }
    }

    /// 生成段（runMultiExport 延后一拍进入）：
    /// 产物形态按 format × package 分派现行出口。
    private func generateMultiExport(
        package: MultiPackage, format: String,
        ctxs: [ExportContext]) {
        switch (package, format) {
        case (.single, "md"), (.single, "html"):
            let ctx = ctxs[0]
            let text = format == "md"
                ? ExportMarkdown.document(
                    ctx: ctx,
                    optionsJSON: ExportImagePrefs.json)
                : ExportHtml.document(
                    ctx: ctx,
                    imageOptionsJSON: ExportImagePrefs.json)
            finishMultiExport(
                data: Data(text.utf8),
                name: ExportFormat.fileName(
                    title: ctx.title, ext: format),
                format: format, package: package,
                entries: [ExportFormat.fileName(
                    title: ctx.title, ext: format)])
        case (.single, "pdf"):
            makeMultiPDF(
                ctxs: [ctxs[0]],
                name: ExportFormat.fileName(
                    title: ctxs[0].title, ext: "pdf"),
                package: package)
        case (.zip, "md"), (.zip, "html"):
            let names = MultiExportCore.dedupeFileNames(
                ctxs.map {
                    ExportFormat.fileName(
                        title: $0.title, ext: format)
                })
            let entries: [(name: String, data: Data)] =
                ctxs.indices.map { i in
                    (name: names[i],
                     data: Data((format == "md"
                        ? ExportMarkdown.document(
                            ctx: ctxs[i],
                            optionsJSON: ExportImagePrefs.json)
                        : ExportHtml.document(
                            ctx: ctxs[i],
                            imageOptionsJSON: ExportImagePrefs.json)).utf8))
                }
            finishMultiExport(
                data: MultiExportCore.zipData(
                    entries: entries),
                name: ExportFormat.fileName(
                    title: ctxs[0].title, ext: "zip"),
                format: format, package: package,
                entries: names)
        case (.zip, "pdf"):
            let names = MultiExportCore.dedupeFileNames(
                ctxs.map {
                    ExportFormat.fileName(
                        title: $0.title, ext: "pdf")
                })
            makeMultiPDFsZip(ctxs: ctxs, names: names)
        case (.merge, "md"):
            let merged = MultiExportCore.mergedMarkdown(
                documents: ctxs.map {
                    ExportMarkdown.document(
                        ctx: $0,
                        optionsJSON: ExportImagePrefs.json)
                })
            finishMultiExport(
                data: Data(merged.utf8),
                name: ExportFormat.fileName(
                    title: ctxs[0].title, ext: "md"),
                format: format, package: package,
                entries: ctxs.map { $0.displayTitle })
        case (.single, "md-bundle"):
            // 资产包单篇（线 AM）：根 MD + assets/。
            let ctx = ctxs[0]
            let mdName = ExportFormat.fileName(
                title: ctx.title, ext: "md")
            guard let zip = ExportMarkdown.bundleZipData(
                ctx: ctx, mdName: mdName,
                optionsJSON: ExportImagePrefs.json) else {
                DiagLog.shared.log(.error,
                    "多选导出 md-bundle 失败 src=md-bundle")
                FailToast.shared.showError(
                    Lang.t("export.bundle_failed"))
                return
            }
            finishMultiExport(
                data: zip,
                name: ExportFormat.fileName(
                    title: ctx.title, ext: "zip"),
                format: format, package: package,
                entries: [mdName])
        case (.zip, "md-bundle"):
            // 资产包 ZIP：每篇一文件夹（MD 内引用
            // 仍为 assets/，相对 MD 所在目录）。
            let names = MultiExportCore.dedupeFileNames(
                ctxs.map {
                    ExportFormat.fileName(
                        title: $0.title, ext: "md")
                })
            var entries: [(name: String, data: Data)] = []
            var entryNames: [String] = []
            for i in ctxs.indices {
                guard let bundle = ExportMarkdown.assetBundle(
                    ctx: ctxs[i],
                    optionsJSON: ExportImagePrefs.json) else {
                    DiagLog.shared.log(.error,
                        "多选导出 md-bundle 失败 src=md-bundle")
                    FailToast.shared.showError(
                        Lang.t("export.bundle_failed"))
                    return
                }
                let stem = (names[i] as NSString)
                    .deletingPathExtension
                entries.append((
                    name: "\(stem)/\(names[i])",
                    data: Data(bundle.markdown.utf8)))
                entryNames.append("\(stem)/\(names[i])")
                for asset in bundle.assets {
                    entries.append((
                        name: "\(stem)/\(asset.path)",
                        data: asset.data))
                }
            }
            finishMultiExport(
                data: MultiExportCore.zipData(
                    entries: entries),
                name: ExportFormat.fileName(
                    title: ctxs[0].title, ext: "zip"),
                format: format, package: package,
                entries: entryNames)
        case (.merge, "md-bundle"):
            // 资产包合并：根合并 MD + assets/note-<n>/。
            var docs: [String] = []
            var entries: [(name: String, data: Data)] = []
            for i in ctxs.indices {
                guard let bundle = ExportMarkdown.assetBundle(
                    ctx: ctxs[i],
                    prefix: "assets/note-\(i + 1)/",
                    optionsJSON: ExportImagePrefs.json) else {
                    DiagLog.shared.log(.error,
                        "多选导出 md-bundle 失败 src=md-bundle")
                    FailToast.shared.showError(
                        Lang.t("export.bundle_failed"))
                    return
                }
                docs.append(bundle.markdown)
                for asset in bundle.assets {
                    entries.append((
                        name: asset.path, data: asset.data))
                }
            }
            let merged = MultiExportCore.mergedMarkdown(
                documents: docs)
            entries.insert((
                name: ExportFormat.fileName(
                    title: ctxs[0].title, ext: "md"),
                data: Data(merged.utf8)), at: 0)
            finishMultiExport(
                data: MultiExportCore.zipData(
                    entries: entries),
                name: ExportFormat.fileName(
                    title: ctxs[0].title, ext: "zip"),
                format: format, package: package,
                entries: ctxs.map { $0.displayTitle })
        case (.merge, "html"):
            let merged = ExportHtml.mergedDocument(
                ctxs: ctxs, pageBreaks: false,
                imageOptionsJSON: ExportImagePrefs.json)
            finishMultiExport(
                data: Data(merged.utf8),
                name: ExportFormat.fileName(
                    title: ctxs[0].title, ext: "html"),
                format: format, package: package,
                entries: ctxs.map { $0.displayTitle })
        case (.merge, "pdf"):
            makeMultiPDF(
                ctxs: ctxs,
                name: ExportFormat.fileName(
                    title: ctxs[0].title, ext: "pdf"),
                package: package)
        default:
            DiagLog.shared.log(.error,
                "多选导出未知组合 format=\(format) "
                + "package=\(package)")
            FailToast.shared.showError(
                Lang.t("export.failed"))
        }
    }

    /// 单 PDF 生成（单篇与合并 PDF 同出此点，出口
    /// = PdfMaker ctx 入口：阶段二换核自绘优先、
    /// 失败回落 html 打印链，合并传 ctxs 逐篇起
    /// 新页）。
    private func makeMultiPDF(ctxs: [ExportContext],
                              name: String,
                              package: MultiPackage) {
        let maker = PdfMaker()
        multiSelect.pdfMaker = maker
        let done: (URL?) -> Void = {
            [self] url in
            multiSelect.pdfMaker = nil
            guard let url,
                  let data = try? Data(
                    contentsOf: url) else {
                DiagLog.shared.log(.error,
                    "多选导出 pdf 失败 name=\(name)" + " src=home-multiselect")
                FailToast.shared.showError(
                    Lang.t("failtoast.pdf_failed"))
                return
            }
            finishMultiExport(
                data: data, name: name, format: "pdf",
                package: package, entries: [name])
        }
        if ctxs.count > 1 {
            maker.makeMerged(ctxs: ctxs,
                             fileName: name,
                             completion: done)
        } else if let ctx = ctxs.first {
            maker.make(ctx: ctx, fileName: name,
                       completion: done)
        } else {
            done(nil)
        }
    }

    /// ZIP-of-PDF：逐篇顺序生成（PdfMaker 单实例
    /// 串行，篇序 = 勾选呈现序）→ 全成后打包。
    private func makeMultiPDFsZip(
        ctxs: [ExportContext], names: [String]) {
        var collected: [(name: String, data: Data)] = []
        func step(_ index: Int) {
            if index >= ctxs.count {
                finishMultiExport(
                    data: MultiExportCore.zipData(
                        entries: collected),
                    name: ExportFormat.fileName(
                        title: ctxs[0].title, ext: "zip"),
                    format: "pdf", package: .zip,
                    entries: names)
                return
            }
            let maker = PdfMaker()
            multiSelect.pdfMaker = maker
            maker.make(
                ctx: ctxs[index],
                fileName: names[index]) { [self] url in
                multiSelect.pdfMaker = nil
                guard let url,
                      let data = try? Data(
                        contentsOf: url) else {
                    DiagLog.shared.log(.error,
                        "多选导出 pdf 逐篇失败 "
                        + "name=\(names[index])（整包中止）")
                    FailToast.shared.showError(
                        Lang.t("failtoast.pdf_failed"))
                    return
                }
                collected.append(
                    (name: names[index], data: data))
                step(index + 1)
            }
        }
        step(0)
    }

    /// 生成收尾单点：落盘临时文件 → manifest 记账
    /// （条目名:字节，桥对账面）→ 分享呈现。
    private func finishMultiExport(
        data: Data, name: String, format: String,
        package: MultiPackage, entries: [String]) {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(name)
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            DiagLog.shared.log(.error,
                "多选导出落盘失败 name=\(name): \(error)")
            FailToast.shared.showError(
                Lang.t("export.failed"))
            return
        }
        multiSelect.lastManifest = entries
            .joined(separator: ",")
        DiagLog.shared.log(.info,
            "多选导出 ok format=\(format) "
            + "package=\(package) file=\(name) "
            + "bytes=\(data.count) "
            + "entries=\(entries.joined(separator: ","))")
        // 完成态（线 BP）：成功条顶替进行中条，
        // 文案按格式分流（与 Web done/done_html
        // 同口径，PDF 专属 done_pdf）。
        FailToast.shared.showSuccess(Lang.t(
            format == "html" ? "export.done_html"
                : format == "pdf" ? "export.done_pdf"
                : "export.done"))
        // HTML（单篇/合并）自备预览首屏图（任务
        // 25）：同一份文档离屏渲染后才呈现分享面；
        // 渲染失败回 nil 图裸 URL 回落、不阻断。
        if format == "html", package != .zip,
           let html = String(data: data, encoding: .utf8) {
            let title = (name as NSString)
                .deletingPathExtension
            ExportSharePreviewRenderer.render(html: html) {
                [self] image in
                presentMultiShare(MultiShareItem(
                    url: url, previewTitle: title,
                    previewImage: image))
            }
        } else {
            presentMultiShare(MultiShareItem(url: url))
        }
    }

    // MARK: - 操作栏与导出面板（呈现）

    /// 底部操作栏（多选态呈现）：取消 / 计数 / 导
    /// 出 / 删除。进出走 transition 上滑+淡入（本
    /// 体声明）、0.28/0.86 弹簧由 body 侧作用域提
    /// 供（与撤销 toast 同值同式）；两动作钮走
    /// CardPressStyle 按压态；计数以 numericText
    /// 过渡同步滚动。删除不二次确认——软删 + 撤
    /// 销窗即现行确认/撤销反馈链（定案）。
    var multiSelectBar: some View {
        HStack(spacing: 14) {
            Button(Lang.t("action.cancel")) {
                exitMultiSelect()
            }
            .font(FontFactory.font(
                size: groupFontSize, weight: .regular))
            .foregroundStyle(T.textMain)
            .buttonStyle(CardPressStyle())
            Text(Lang.tf("list.multi_selected_n",
                ["n": String(multiSelectedMemos.count)]))
                .font(FontFactory.font(
                    size: groupFontSize, weight: .regular))
                .foregroundStyle(T.glassSubtitle)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.28,
                                   dampingFraction: 0.86),
                           value: multiSelectedMemos.count)
            Spacer(minLength: 4)
            // 锁定/移除入口（锁定批三）：文案认
            // multiLockPlan 派生（全锁定→移除，
            // 否则锁定未锁定篇），一次验证 N 篇。
            // 验证中态（过渡批二）：固定 20pt 槽
            // 内转圈只换槽内容、文案恒定不跳宽；
            // 整栏禁用见栏尾 .disabled。
            Button {
                multiLockToggle()
            } label: {
                HStack(spacing: 6) {
                    ZStack {
                        if multiSelect.lockVerifying {
                            ProgressView()
                                .controlSize(.small)
                        } else {
                            Image(systemName:
                                multiLockPlan.target
                                    ? Icons.lock
                                    : Icons.lockOpen)
                        }
                    }
                    .frame(width: 20, height: 20)
                    // 图标槽纯装饰（批三统一）：
                    // 钮语义认锁定/移除文案。
                    .accessibilityHidden(true)
                    Text(Lang.t(multiLockPlan.target
                          ? "lock.bar_lock"
                          : "lock.bar_remove"))
                }
            }
            .font(FontFactory.font(
                size: groupFontSize, weight: .bold))
            .foregroundStyle(T.panelIcon)
            .buttonStyle(CardPressStyle())
            .disabled(multiLockPlan.memos.isEmpty
                      || multiSelect.lockVerifying)
            Button {
                multiSelect.sheetStage = .format
            } label: {
                Label(Lang.t("action.export"),
                      systemImage: Icons.squareAndArrowUp)
            }
            .font(FontFactory.font(
                size: groupFontSize, weight: .bold))
            // 玻璃面彩色字认 AT 面板档（线 BA 同
            // 类面扫：accent/danger 压玻璃不足档）。
            .foregroundStyle(T.panelIcon)
            .buttonStyle(CardPressStyle())
            .disabled(multiSelectedMemos.isEmpty)
            Button(role: .destructive) {
                multiDelete()
            } label: {
                Label(Lang.t("action.delete"),
                      systemImage: Icons.trash)
            }
            .font(FontFactory.font(
                size: groupFontSize, weight: .bold))
            .foregroundStyle(T.panelIconDanger)
            .buttonStyle(CardPressStyle())
            .disabled(multiSelectedMemos.isEmpty)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .overlayCard(radius: Radius.panel)
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        // 锁定验证中整栏禁用（过渡批二）：取
        // 消/导出/删除/锁定同冻，勾选冻结在
        // MultiSelectStore 进出/切换单点。
        .disabled(multiSelect.lockVerifying)
        // 进场与撤销 toast 同口径：上滑 + 淡入；
        // 退场反向（transition 双向同声明）。
        .transition(.move(edge: .bottom)
            .combined(with: .opacity))
    }

    /// 导出面板（格式 → 选项子面板 → 多篇打
    /// 包）：MD/HTML 点按进系统 Form 选项段
    /// （线 AS），PDF 直出；打包段仅多篇到达。
    /// 行按压态走 CardPressStyle。
    var multiExportSheet: some View {
        Group {
            if multiSelect.sheetStage == .mdOptions
                || multiSelect.sheetStage == .htmlOptions {
                // 选项段 detent 认共用子面板内容贴
                // 合高（线 BA），此处不叠加。
                multiExportOptionsForm
            } else {
                multiExportStageList
                    // 系统 sheet 面（iOS 27 玻璃/旧
                    // 系统材质）：不刷实心 T.bg 盖
                    // 系统面（fix_backup_dialog_glass）。
                    .presentationDetents([
                        .height(SubpageLayout.tier
                            .sheetDetentH)])
                    .presentationDragIndicator(.visible)
            }
        }
        .onAppear {
            multiSelect.mdRecommendBundle =
                ExportMarkdown.recommendBundle(
                    docs: multiSelectedMemos.map {
                        $0.blocks.map { $0.flushedNode() }
                    },
                    library: library,
                    src: "home-multi")
        }
    }

    @ViewBuilder
    private var multiExportTitle: some View {
        Text(multiSelect.sheetStage == .format
             ? Lang.t("export.title")
             : Lang.t("list.multi_package"))
            .font(FontFactory.font(
                size: groupFontSize + 2, weight: .bold))
            .foregroundStyle(T.textMain)
    }
    @ViewBuilder
    private var multiLockNotice: some View {
        if multiLockedCount > 0 {
            HStack(spacing: 6) {
                if multiSelect.lockVerifying {
                    ProgressView()
                        .accessibilityHidden(true)
                } else {
                    Image(systemName: Icons.lockFill)
                        .accessibilityHidden(true)
                }
                Text(multiSelect.lockVerifying
                     ? Lang.t("lock.verifying")
                     : Lang.tf(
                        "lock.export_notice",
                        ["n": "\(multiLockedCount)"]))
            }
            .font(FontFactory.font(
                size: groupFontSize - 2,
                weight: .regular))
            .foregroundStyle(T.glassSubtitle)
        }
    }
    @ViewBuilder
    private var multiLeftRows: some View {
        if multiSelect.sheetStage == .format {
            multiExportRow(
                glyph: .markdown,
                title: Lang.t("export.md"),
                detail: Lang.t("export.md_detail")) {
                multiSelect.mdFormBundle =
                    multiSelect.mdRecommendBundle
                multiSelect.mdFormUser = false
                multiSelect.sheetStage = .mdOptions
            }
            multiExportRow(
                glyph: .html,
                title: Lang.t("export.html"),
                detail: Lang.t("export.html_detail")) {
                multiSelect.sheetStage = .htmlOptions
            }
        } else {
            multiExportRow(
                glyph: .zip,
                title: Lang.t("list.multi_zip"),
                detail: Lang.t(multiSelect.format
                    == "md-bundle"
                    ? "list.multi_md_bundle_zip_detail"
                    : "list.multi_zip_detail")) {
                chooseMultiPackage(.zip)
            }
        }
    }
    @ViewBuilder
    private var multiRightRows: some View {
        if multiSelect.sheetStage == .format {
            multiExportRow(
                glyph: .pdf,
                title: Lang.t("export.pdf"),
                detail: Lang.t("export.pdf_detail")) {
                chooseMultiFormat("pdf")
            }
        } else {
            multiExportRow(
                glyph: .merge,
                title: Lang.t("list.multi_merge"),
                detail: Lang.t(multiSelect.format
                    == "md-bundle"
                    ? "list.multi_md_bundle_merge_detail"
                    : "list.multi_merge_detail")) {
                chooseMultiPackage(.merge)
            }
        }
    }
    var multiExportStageList: some View {
        ZStack(alignment: .top) {
            SheetDualColumn(padH: 0, topPad: 20,
                            bottomPad: 8) {
                if !SheetDualColumn<EmptyView,
                        EmptyView>.dual {
                    multiExportTitle
                        .padding(.horizontal, 20)
                        .padding(.bottom, 8)
                }
                multiLockNotice
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
                multiLeftRows
            } right: {
                multiRightRows
            }
            if SheetDualColumn<EmptyView,
                    EmptyView>.dual {
                CompactTitle(text:
                    multiSelect.sheetStage == .format
                    ? Lang.t("export.title")
                    : Lang.t("list.multi_package"))
                    .padding(.top,
                        DuoChrome.shared.chromeTopPad
                            + 4)
            }
        }
        .disabled(multiSelect.lockVerifying)
    }

    private func multiExportRow(
        glyph: ExportGlyph, title: String,
        detail: String,
        action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // 图标与编辑页导出选择同形同源
                // （ExportGlyph 格式字形无框，
                // 2026-12-27 重设计）；槽认
                // IconToken 行档 28、间距 12 与
                // 其他页面行档收敛，标题与副标
                // 题共同左缘随之左移 6。
                ExportFormatIcon(glyph: glyph)
                    .frame(
                        width: IconToken.row.slotSize(
                            scale: SubpageLayout.tier
                                .chromeScale),
                        height: IconToken.row.slotSize(
                            scale: SubpageLayout.tier
                                .chromeScale))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(FontFactory.font(
                            size: groupFontSize,
                            weight: .bold))
                        .foregroundStyle(T.textMain)
                    Text(detail)
                        .font(FontFactory.font(
                            size: groupFontSize - 2,
                            weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(CardPressStyle())
    }
}

// MARK: - 行呈现修饰（勾选框 / 按下态 / 选中态）

/// 列表行尾段修饰（自 memoRow 尾段迁入并加多选
/// 增量，存量行为逐项不变）：点按（普通态=展开
/// 提示/打开；多选态=切换勾选）、长按进多选
/// （按下态驱动 pressingId）、左滑删除/置顶、行
/// 帧通道；多选增量 = 左让位勾选框 + 按下缩放
/// + 选中底色。左滑在多选态保留（动作与栏内删
/// 除同出 softRemove 单点，语义不冲突）。
struct MultiListRowTail: ViewModifier {
    let memo: MemoItem
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject var store: MultiSelectStore
    let library: Library
    let expandHint: (Int, () -> Void)?
    let onOpen: () -> Void
    let onResignSearch: () -> Void
    let onLock: () -> Void
    let frameStore: ListView.RowFrameStore

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .onTapGesture {
                if store.active {
                    store.toggleFromRow(id: memo.id)
                } else if let hint = expandHint {
                    hint.1()
                } else {
                    onOpen()
                }
            }
            .onLongPressGesture(
                minimumDuration: 0.45,
                maximumDistance: 12) {
                if !store.active {
                    store.enterFromRow(id: memo.id)
                }
            } onPressingChanged: { pressing in
                if !store.active {
                    store.pressingId = pressing
                        ? memo.id : nil
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(
                top: 3, leading: 16,
                bottom: 3, trailing: 16))
            // 线 I：竖屏列表认系统 swipeActions
            // （钮径系统定、不自研缩小），三钮
            // 与网格同口径去可见文字只显实心
            // 图标居中（labelStyle iconOnly），
            // Label 标题转无障碍标签保留。
            .swipeActions(edge: .trailing,
                          allowsFullSwipe: false) {
                Button(role: .destructive) {
                    onResignSearch()
                    library.softRemove(memo)
                } label: {
                    Label(Lang.t("action.delete"),
                          systemImage: Icons.trashFill)
                        .labelStyle(.iconOnly)
                }
                .tint(T.dangerFg)
                Button {
                    onResignSearch()
                    library.togglePin(memo)
                } label: {
                    Label(memo.pinned
                          ? Lang.t("action.unpin")
                          : Lang.t("action.pin"),
                          systemImage: memo.pinned
                            ? Icons.pinSlashFill
                            : Icons.pinFill)
                        .labelStyle(.iconOnly)
                }
                .tint(T.iconWarn)
                // 左滑锁定钮（锁定批三）：锁定/
                // 移除先验证（swipeLockToggle
                // 单点），钮序删除/置顶/锁定。
                Button {
                    onResignSearch()
                    onLock()
                } label: {
                    Label(memo.locked
                          ? Lang.t("lock.bar_remove")
                          : Lang.t("lock.bar_lock"),
                          systemImage: memo.locked
                            ? Icons.lockOpenFill
                            : Icons.lockFill)
                        .labelStyle(.iconOnly)
                }
                .tint(T.accentFg)
            }
            .background(FrameReporter(
                store: frameStore, id: memo.id))
            // 选中高亮挂卡面形状层（Selection-
            // Tint 单点、行卡半径 cardL 与卡面
            // glassCard 同值；旧裸 Color 矩形底
            // 四角直角突出已退役，fix_square_
            // highlight_corners_20261204）。
            .selectionTint(
                store.selection.contains(memo.id),
                radius: Radius.cardL)
            // 勾选框改位让位（impl_multiselect_
            // check_left）：多选态卡片本体左内缩
            // 32（框 20 + 间隙 12，回收页行内口径
            // 同值）、右缘不动；勾选框落在让位带
            // 内（行左缘起、垂直居中）；让位与勾
            // 选框进场同弹簧（value: store.active）。
            // 帧通道 background 在让位 padding 之
            // 前取帧——记的是卡本体帧（未让位口
            // 径），多选态下与视觉帧差一个让位量，
            // 消费方（行帧探针）不依赖多选态帧。
            .padding(.leading, store.active ? 32 : 0)
            .overlay(alignment: .leading) {
                if store.active {
                    MultiCheckCircle(
                        selected: store.selection
                            .contains(memo.id))
                }
            }
            .scaleEffect(
                store.pressingId == memo.id ? 0.98 : 1)
            .animation(.spring(response: 0.22,
                               dampingFraction: 0.8),
                       value: store.pressingId)
            .animation(.spring(response: 0.22,
                               dampingFraction: 0.8),
                       value: store.selection)
            .animation(.spring(response: 0.22,
                               dampingFraction: 0.8),
                       value: store.active)
    }
}

/// 网格卡手势修饰（自 squareCard 迁入并加多选
/// 增量）：与竖屏 List 原生 swipeActions 同
/// 口径——左滑揭示置顶/删除双圆钮竖排（钮径
/// 按卡宽动态派生、揭示占宽 ≤ 约 40%，见
/// GridSwipeMetrics；钮随揭示进度缩放渐显；
/// 拖拽 1:1 跟指、超揭示宽橡皮筋阻尼、松手
/// 过半或 flick 吸附、全滑不触发；横向占优
/// 约 10pt 判向、纵向滚动不误触；滚动/点按
/// 他处收起、单开互斥）、长按 0.45s 进多选、
/// 点按打开/勾选。原 contextMenu 长按呈现已退役
/// （系统菜单赢长按、多选被遮蔽不可达）；菜
/// 单三项由点按（打开）与左滑（置顶/删除）
/// 覆盖，辅助功能等价入口经
/// accessibilityActions 保留。状态走
/// ObservableObject（@State 宏插件缺失口径）。
struct MultiGridCardTail: ViewModifier {
    let memo: MemoItem
    @ObservedObject var store: MultiSelectStore
    let onOpen: () -> Void
    let onPin: () -> Void
    let onDelete: () -> Void
    let onLock: () -> Void

    func body(content: Content) -> some View {
        MultiGridCardFace(
            memo: memo, store: store,
            onOpen: onOpen,
            onPin: onPin, onDelete: onDelete,
            onLock: onLock,
            swipe: store.gridSwipeState(
                for: memo.id)) {
            content
        }
    }
}

extension MultiSelectStore {
    /// 长按识别点的进入动作（行修饰器共用）：与
    /// ListView.enterMultiSelect 同语义——修饰器
    /// 不持 ListView 本体，进出/切换的呈现无关部
    /// 分收在本点，ListView 侧入口转调本点（桥动
    /// 作亦经 ListView 入口）。
    func enterFromRow(id: String) {
        // 锁定验证中勾选冻结（过渡批二）。
        guard !active, !lockVerifying else { return }
        active = true
        selection = [id]
        pressingId = nil
        DiagLog.shared.log(.trace,
            "APP multi enter id=\(id)")
        // 触发确认触感（tune_longpress_feel 具名
        // 项）：离散触发事件独立于拖拽语境——编辑
        // 页拾起/落位已用同一生成器（.medium/
        // .light，MomentEditorBlockRowDrag 同式），
        // 本点同式接入 .medium；调用事实记行，设备
        // 体感终判归用户真机（生成器无回执 API、
        // 不假装已感知）。
        UIImpactFeedbackGenerator(style: .medium)
            .impactOccurred()
        DiagLog.shared.log(.trace,
            "APP multi haptic impact medium")
    }

    /// 勾选切换单点（行点按与桥 home.row 动作同
    /// 出此点）。
    func toggleFromRow(id: String) {
        // 锁定验证中不可改勾选（过渡批二）：
        // 目标集在验证发起拍冻结，改勾选会使
        // 落锁集与所见选集分叉。
        guard !lockVerifying else { return }
        if selection.contains(id) {
            selection.remove(id)
        } else {
            selection.insert(id)
        }
        DiagLog.shared.log(.trace,
            "APP multi toggle id=\(id) "
            + "n=\(selection.count)")
    }
}

extension ListView {
    func expandSublist(key: String) {
        nav.expandedKeys.insert(key)
        DiagLog.shared.log(.trace,
            "APP row expand tap \(key)")
    }
    /// 子列收起单点（与展开单点成对）。
    func collapseSublist(key: String) {
        nav.expandedKeys.remove(key)
        DiagLog.shared.log(.trace,
            "APP row collapse tap \(key)")
    }
    /// 展开提示重建（派生数据 → 旧同体闭包）：
}

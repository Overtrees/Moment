// ── Moment 命令位启用段（宿主 API 三期，
// 规格 bridge/contract/PHASE3.md §3/§6）：
// 宿主渲染声明命令、点击运行对应 commandId、
// 授权默认关逐插件勾选。四位全开：slash
// （编辑中检索 title+keywords）、toolbar
// （mdBar 胶囊）、noteMenu（••• 菜单行）、
// home（首页页眉胶囊），capabilities.
// commands.placements 如实回四位。可见集
// = 声明 ∩ 逐插件授权 ∩ 插件启用 ∩ 本端
// 可达位；锁定篇 slash/noteMenu 恒空，
// toolbar/home 照常但不带选区（phase3-
// host 契约参照同口径）；features.
// commands 认同一交集。插件禁自绘：行面
// 认宿主原生渲染（斜杠面板/mdBar/菜单/
// 页眉钩子），授权勾选认插件
// 详情原生 Toggle。点击/勾选面安全标记
// moment.safety.commands，界面操控不可代点
// （BridgeSafetySurface 登记）。触发/AI 面
// 不在本文件，features.triggers/ai 不动。
import Foundation
import SwiftUI
import UIKit

enum BridgePluginCommands {
    /// 本端可达位（启用段逐面开，扩面同批改
    /// 双端 + capabilities 形态明细）。
    static let reachable = ["slash", "toolbar",
        "noteMenu", "home"]
    static let safetySurface =
        "moment.safety.commands"
    static let selectionMaxBytes = 8192

    /// 可见命令一项（斜杠面板行面真值）。
    struct Entry: Identifiable {
        let pluginId: String
        let pluginName: String
        let command: BridgePluginCommand
        var id: String {
            pluginId + "/" + command.id
        }
    }

    // ── 逐插件授权存储（本机账，默认全关）──
    // 形 {<pluginId>:{commands:bool}} 与 Web
    // moment_web_command_grants_v1 同形；详情
    // 页勾选经 saveGrant 写、卸载 clearGrant
    // 随删、更新改声明清授权不沿用（store
    // install 判），无远程开启面。
    private static let grantsKey =
        "bridgePluginCommandGrantsV1"
    private static func grantBook()
        -> [String: Any] {
        guard let raw = UserDefaults.standard
                .string(forKey: grantsKey),
              let book = BridgeJSON.parseObject(raw)
        else { return [:] }
        return book
    }
    static func granted(pluginId: String) -> Bool {
        guard let rec = grantBook()[pluginId]
                as? [String: Any],
              let num = rec["commands"] as? NSNumber
        else { return false }
        return num.boolValue
            && String(cString: num.objCType) == "c"
    }
    static func saveGrant(
        pluginId: String, on: Bool) {
        var book = grantBook()
        book[pluginId] = ["commands": on]
        if let raw = BridgeJSON.stringify(book) {
            UserDefaults.standard.set(
                raw, forKey: grantsKey)
        }
        DiagLog.shared.log(.info,
            "PLUGIN command grant "
            + (on ? "on" : "off")
            + " id=\(pluginId) src=plugin:\(pluginId)")
    }
    static func clearGrant(pluginId: String) {
        var book = grantBook()
        guard book.removeValue(forKey: pluginId)
                != nil
        else { return }
        if let raw = BridgeJSON.stringify(book) {
            UserDefaults.standard.set(
                raw, forKey: grantsKey)
        }
    }

    /// 斜杠检索：title+keywords 小写包含，空
    /// 查询全显（与 Web commands.js 同口径）。
    static func matches(
        _ command: BridgePluginCommand,
        query: String) -> Bool {
        let q = query.trimmingCharacters(
            in: .whitespaces).lowercased()
        if q.isEmpty { return true }
        if command.title.lowercased().contains(q) {
            return true
        }
        return command.keywords.contains {
            $0.lowercased().contains(q)
        }
    }

    /// 可见集单点：声明 ∩ 授权 ∩ 启用 ∩
    /// 可达位 ∩ 检索；锁定篇 slash/noteMenu
    /// 恒空（不泄标题与选区），toolbar/home
    /// 照常；未授权/已停用不呈现。
    static func visible(
        installed: [BridgePluginInstalled],
        placement: String = "slash",
        query: String = "",
        locked: Bool = false) -> [Entry] {
        if !reachable.contains(placement)
            || (locked && (placement == "slash"
                || placement == "noteMenu")) {
            return []
        }
        var out: [Entry] = []
        for item in installed.sorted(
            by: { $0.id < $1.id }) {
            guard item.enabled,
                  granted(pluginId: item.id)
            else { continue }
            for command in item.package.manifest
                .phase3.commands
            where command.placements
                .contains(placement)
                && matches(command, query: query) {
                out.append(Entry(
                    pluginId: item.id,
                    pluginName: item.package
                        .manifest.name,
                    command: command))
            }
        }
        return out
    }

    /// capabilities 形态（双端同形）：features
    /// 认声明（可达位）∩授权，明细回可达位/
    /// 声明 id 集/授权现值。
    static func featuresCommands(
        manifest: BridgePluginManifest) -> Bool {
        granted(pluginId: manifest.id)
            && manifest.phase3.commands.contains {
                $0.placements.contains {
                    reachable.contains($0)
                }
            }
    }
    static func capability(
        manifest: BridgePluginManifest)
        -> [String: Any] {
        [
            "placements": reachable,
            "declared": manifest.phase3.commands
                .map { $0.id },
            "granted": granted(
                pluginId: manifest.id),
        ]
    }

    /// 运行门（点击后、执行前复核）：未声明/
    /// 位不可达回 command_not_declared，未
    /// 授权/已停用回 command_not_granted，
    /// 双端同码（PHASE3.md §3 登记）。
    static func assertRun(
        item: BridgePluginInstalled,
        commandId: String,
        placement: String) -> String? {
        guard let command = item.package.manifest
                .phase3.commands.first(
                    where: { $0.id == commandId }),
              reachable.contains(placement),
              command.placements.contains(placement)
        else { return "command_not_declared" }
        guard item.enabled,
              granted(pluginId: item.id)
        else { return "command_not_granted" }
        return nil
    }

    /// 选区截断：≤8192B、UTF-8 码点边界，
    /// 超限明示 truncated（PHASE3.md §3）。
    static func truncateSelection(
        _ text: String)
        -> (text: String, truncated: Bool) {
        let bytes = Array(text.utf8)
        guard bytes.count > selectionMaxBytes
        else { return (text, false) }
        var end = selectionMaxBytes
        while end > 0
            && (bytes[end] & 0xC0) == 0x80 {
            end -= 1
        }
        return (String(decoding: bytes[..<end],
                        as: UTF8.self), true)
    }

    /// 命令点击运行单点：复核门后认既有单
    /// 并发闸/5 秒超时/配额（host.run），
    /// invocation 冻结注入 kind:"command"；
    /// 锁定篇不带选区（呈现面已恒空，此处
    /// 纵深再守）。
    static func run(
        entry: Entry,
        placement: String = "slash",
        noteId: String,
        blockId: String,
        selectionText: String,
        locked: Bool) {
        guard let item = BridgePluginStore.shared
                .installed.first(
                    where: { $0.id == entry.pluginId })
        else {
            DiagLog.shared.log(.warn,
                "PLUGIN command run_rejected "
                + "id=\(entry.pluginId) "
                + "code=plugin_not_installed "
                + "src=plugin:\(entry.pluginId)")
            return
        }
        if let code = assertRun(
            item: item,
            commandId: entry.command.id,
            placement: placement) {
            DiagLog.shared.log(.warn,
                "PLUGIN command run_rejected "
                + "id=\(entry.pluginId) "
                + "command=\(entry.command.id) "
                + "code=\(code) "
                + "src=plugin:\(entry.pluginId)")
            return
        }
        var invocation = BridgeTriggerInvocation(
            kind: "command",
            runId: "run-" + String(
                Int(Date().timeIntervalSince1970),
                radix: 36))
        invocation.commandId = entry.command.id
        invocation.placement = placement
        invocation.noteId = noteId
        invocation.blockId = blockId
        if !locked, !selectionText.isEmpty {
            let cut = truncateSelection(
                selectionText)
            invocation.selectionText = cut.text
            invocation.selectionTruncated =
                cut.truncated
        }
        BridgePluginHost.shared.run(
            item,
            coordinator: BridgeCoordinator.shared,
            invocation: invocation) { result in
            DiagLog.shared.log(
                result.ok ? .info : .warn,
                "PLUGIN command run_end "
                + "id=\(entry.pluginId) "
                + "command=\(entry.command.id) "
                + "ok=\(result.ok) "
                + "calls=\(result.calls) "
                + "ms=\(result.ms) "
                + "src=plugin:\(entry.pluginId)")
        }
    }
}

/// 插件详情命令位段：逐插件授权勾选（默认
/// 关）+ 声明命令清单（标题/位）。安全面
/// 标记 moment.safety.commands，界面操控
/// 不可代勾。无声明不呈现。
struct BridgePluginCommandGrantView: View {
    @EnvironmentObject private var langStore: LangStore
    let manifest: BridgePluginManifest
    var embedded = false
    final class GrantUI: ObservableObject {
        @Published var on = false
    }
    @StateObject private var ui = GrantUI()
    var f13: CGFloat {
        FontFactory.scaledSize(
            13, style: .footnote)
    }
    var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    var f16: CGFloat {
        FontFactory.scaledSize(
            16, style: .callout)
    }

    init(manifest: BridgePluginManifest,
         embedded: Bool = false) {
        self.manifest = manifest
        self.embedded = embedded
        _ui = StateObject(wrappedValue: {
            let box = GrantUI()
            box.on = BridgePluginCommands.granted(
                pluginId: manifest.id)
            return box
        }())
    }

    var body: some View {
        if !manifest.phase3.commands.isEmpty {
            VStack(alignment: .leading,
                   spacing: 8) {
                Text(Lang.t(
                    "bridge.plugin_commands"))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                ForEach(manifest.phase3.commands) {
                    command in
                    Text(command.title + "（"
                        + command.placements.map {
Lang.t("bridge.plugin_placement_\($0)")
                        }.joined(separator: "/")
                        + "）")
                        .font(FontFactory.font(
                            size: f13,
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                }
                HStack {
                    Text(Lang.t(
                        "bridge.plugin_commands_note"))
                        .font(FontFactory.font(
                            size: f13,
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                    Spacer()
                    Toggle("", isOn: $ui.on)
                        .momentSwitch()
                        .accessibilityLabel(Lang.t(
                            "bridge.plugin_commands"))
                        .onChange(of: ui.on) { value in
                            BridgeHaptics.toggle()
                            BridgePluginCommands
                                .saveGrant(
                                    pluginId:
                                        manifest.id,
                                    on: value)
                        }
                }
            }
            .modifier(PluginDetailEmbedded(
                embedded: embedded))
            .accessibilityIdentifier(
                BridgePluginCommands.safetySurface)
        }
    }
}

extension EditorModel {
    /// 插件命令点击消费斜杠会话：剥令牌（整
    /// 块撤销边界同内置命令）、回选区文本
    /// （浏览入口选区，令牌入口为空）与块 id；
    /// 目标消失/浏览活选区不符回 nil 不运行。
    func consumeSlashForPluginCommand()
        -> (blockId: String,
            selectionText: String)? {
        guard let bid = slashBlockId else {
            return nil
        }
        var target: BlockState?
        if let b = blocks.first(
            where: { $0.id == bid }) {
            target = b
        } else {
            for list in blocks where list.isList {
                if let item = list.itemStates.first(
                    where: { $0.id == bid }) {
                    target = item
                    break
                }
            }
        }
        guard let target else {
            invalidateSlashSession(
                reason: "targetMissing")
            return nil
        }
        guard browseLiveRefreshOrClose()
        else { return nil }
        var selection = ""
        if slashSession.selLen > 0 {
            let chars = Array(target.text)
            let lo = max(0, min(
                slashSession.selStart, chars.count))
            let hi = max(lo, min(
                lo + slashSession.selLen,
                chars.count))
            selection = String(chars[lo..<hi])
        }
        if let tv = tvForBlock(target.id),
           tv.markedTextRange != nil {
            tv.setMarkedText(
                "", selectedRange: NSRange(
                    location: 0, length: 0))
        }
        consumeSlashTriggerIfNeeded(target)
        invalidateSlashSession(reason: "execute")
        if slashTokenLen > 0 {
            pushHistoryForSlashToken(
                target: target)
        }
        removeRunRange(
            target, start: slashTokenStart,
            len: slashTokenLen)
        focusBlockId = target.id
        focusCaretEnd = false
        pendingCaretOffset = min(
            slashTokenStart, target.text.count)
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT slash plugin command "
            + "\(target.id) src=editor-slash")
        return (target.id, selection)
    }
}

extension EditorView {
    /// 斜杠面板插件命令段（宿主原生行）：
    /// 组头 + 逐行标题/插件名，点击剥令牌后
    /// 运行对应 commandId；安全面标记使界面
    /// 操控不可代点。无可见命令整段不呈现。
    @ViewBuilder
    var pluginSlashSection: some View {
        let locked = editor.locked
            && !NoteLockSession.shared
                .isUnlocked(editor.item.id)
        let entries = BridgePluginCommands.visible(
            installed: BridgePluginStore.shared
                .installed,
            query: editor.slashQuery,
            locked: locked)
        if !entries.isEmpty {
            Text(Lang.t("bridge.plugin_commands"))
                .font(FontFactory.font(
                    size: f11, weight: .bold))
                .tracking(0.385)
                .textCase(.uppercase)
                .foregroundStyle(
                    T.glassSubtitle.opacity(0.8))
                .padding(.horizontal, 8)
                .padding(.top, 6)
                .padding(.bottom, 4)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
            ForEach(entries) { entry in
                Button {
                    let noteId = editor.item.id
                    guard let consumed = editor
                        .consumeSlashForPluginCommand()
                    else { return }
                    BridgePluginCommands.run(
                        entry: entry,
                        noteId: noteId,
                        blockId: consumed.blockId,
                        selectionText:
                            consumed.selectionText,
                        locked: locked)
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName:
                            pluginCommandIcon(
                                entry.command.icon))
                            .font(FontFactory.font(
                                size: min(f20, 24),
                                weight: .regular))
                            .foregroundStyle(
                                T.iconPlugin)
                            .frame(width: 24,
                                   height: 24)
                        VStack(alignment: .leading,
                               spacing: 2) {
                            Text(entry.command.title)
                                .font(FontFactory.font(
                                    size: f14,
                                    weight: .bold))
                                .foregroundStyle(
                                    T.textMain)
                            Text(entry.pluginName)
                                .font(FontFactory.font(
                                    size: f12,
                                    weight: .regular))
                                .foregroundStyle(
                                    T.glassSubtitle)
                                .lineLimit(1)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 7)
                    .frame(minHeight: 48)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PluginPressStyle())
                .accessibilityIdentifier(
                    BridgePluginCommands
                        .safetySurface)
                .padding(.vertical, 1)
            }
        }
    }

    /// 声明 icon 为 SF Symbol 形；本端无此
    /// 符号回落统一徽章，不冒充同图。
    private func pluginCommandIcon(
        _ icon: String) -> String {
        if !icon.isEmpty,
           UIImage(systemName: icon) != nil {
            return icon
        }
        return "puzzlepiece.extension"
    }
}

extension EditorView {
    /// 当前篇有效锁定（与斜杠段同口径：锁
    /// 定且本会话未解锁）。
    var pluginCommandLocked: Bool {
        editor.locked
            && !NoteLockSession.shared
                .isUnlocked(editor.item.id)
    }

    /// toolbar 位可见集（mdBar 消费）：锁定
    /// 篇照常呈现、运行不带选区。
    var pluginToolbarEntries:
        [BridgePluginCommands.Entry] {
        BridgePluginCommands.visible(
            installed: BridgePluginStore.shared
                .installed,
            placement: "toolbar",
            locked: pluginCommandLocked)
    }

    /// toolbar 点击运行：活选区现取（块 id +
    /// 选区文本，锁定不带），认 run 单点复核
    /// 声明∩授权∩启用。
    func runPluginToolbarCommand(
        _ entry: BridgePluginCommands.Entry) {
        var blockId = editor.focusBlockId
            ?? editor.editingBlockId ?? ""
        var selection = ""
        if let sel = editor.liveTextSelection() {
            blockId = sel.block.id
            if sel.len > 0 {
                let chars = Array(sel.block.text)
                let lo = max(0, min(sel.start,
                                    chars.count))
                let hi = max(lo, min(
                    lo + sel.len, chars.count))
                selection = String(chars[lo..<hi])
            }
        }
        BridgePluginCommands.run(
            entry: entry, placement: "toolbar",
            noteId: editor.item.id,
            blockId: blockId,
            selectionText: selection,
            locked: pluginCommandLocked)
    }

    /// 选中态工具栏插件胶囊（mdBar 横滑行
    /// 内，内置套用项之后）：图标+标题定宽
    /// 槽与内置同几何，安全面标记不可代点。
    @ViewBuilder
    func pluginToolbarCapsules(
        slotW: CGFloat) -> some View {
        ForEach(pluginToolbarEntries) { entry in
            Button {
                runPluginToolbarCommand(entry)
            } label: {
                HStack(spacing: 4) {
                    Image(systemName:
                        pluginCommandIcon(
                            entry.command.icon))
                        .font(FontFactory.font(
                            size: f13
                                * duoChrome
                                    .chromeScale,
                            weight: .regular))
                        .foregroundStyle(
                            T.iconPlugin)
                    Text(entry.command.title)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .font(FontFactory.font(
                    size: f13
                        * duoChrome.chromeScale,
                    weight: .regular))
                .foregroundStyle(T.textMain)
                .padding(.horizontal, 10)
                .padding(.vertical,
                         6 * duoChrome.chromeScale)
                .frame(width: slotW)
                .glassControl(radius: Radius.pill)
            }
            .buttonStyle(PluginPressStyle(
                        radius: Radius.pill))
            .accessibilityLabel(
                entry.command.title + "，"
                + entry.pluginName)
            .accessibilityIdentifier(
                BridgePluginCommands.safetySurface)
        }
    }

    /// 光标态工具栏插件圆钮（mdBar 斜杠胶
    /// 囊旁）：纯图标圆钮同胶囊高，标题认
    /// 无障碍标签。
    @ViewBuilder
    var pluginToolbarButtons: some View {
        ForEach(pluginToolbarEntries) { entry in
            Button {
                runPluginToolbarCommand(entry)
            } label: {
                Image(systemName:
                    pluginCommandIcon(
                        entry.command.icon))
                    .font(FontFactory.font(
                        size: f13
                            * duoChrome.chromeScale,
                        weight: .regular))
                    .foregroundStyle(T.iconPlugin)
                    .frame(
                        width: 40
                            * duoChrome.chromeScale,
                        height: duoChrome
                            .mdBarCapsuleH)
                    .glassControl(
                        radius: Radius.pill)
            }
            .buttonStyle(PluginPressStyle(
                        radius: Radius.pill))
            .accessibilityLabel(
                entry.command.title + "，"
                + entry.pluginName)
            .accessibilityIdentifier(
                BridgePluginCommands.safetySurface)
            .padding(.trailing, 8)
        }
    }

    /// noteMenu 位可见集（••• 菜单消费）：
    /// 锁定篇恒空。
    var pluginNoteMenuEntries:
        [BridgePluginCommands.Entry] {
        BridgePluginCommands.visible(
            installed: BridgePluginStore.shared
                .installed,
            placement: "noteMenu",
            locked: pluginCommandLocked)
    }

    /// noteMenu 菜单行（宿主 menuItem 原生
    /// 行）：标题+插件名副文，点击关菜单后
    /// 运行；安全面标记不可代点。
    @ViewBuilder
    var pluginNoteMenuRows: some View {
        ForEach(pluginNoteMenuEntries) { entry in
            menuItem(
                icon: pluginCommandIcon(
                    entry.command.icon),
                title: entry.command.title,
                sub: entry.pluginName,
                iconColor: T.iconPlugin) {
                ui.showMenu = false
                BridgePluginCommands.run(
                    entry: entry,
                    placement: "noteMenu",
                    noteId: editor.item.id,
                    blockId: editor.focusBlockId
                        ?? editor.editingBlockId
                        ?? "",
                    selectionText: "",
                    locked: pluginCommandLocked)
            }
            .accessibilityIdentifier(
                BridgePluginCommands.safetySurface)
        }
    }
}

/// home 位插件命令面（首页页眉消费）：inline
/// 形态横排图标+标题胶囊，竖栏形态圆钮竖
/// 排（与头像/搜索钮同径由调用方给 size）。
/// 无可见命令整面不呈现；点击运行认 run
/// 单点，无当前篇不带 noteId/选区。安全面
/// 标记 moment.safety.commands 不可代点。
struct BridgePluginHomeCommandsView: View {
    var railSize: CGFloat? = nil
    @ObservedObject private var store =
        BridgePluginStore.shared
    private var entries:
        [BridgePluginCommands.Entry] {
        BridgePluginCommands.visible(
            installed: store.installed,
            placement: "home")
    }
    private func iconName(_ icon: String) -> String {
        if !icon.isEmpty,
           UIImage(systemName: icon) != nil {
            return icon
        }
        return "puzzlepiece.extension"
    }
    private func run(
        _ entry: BridgePluginCommands.Entry) {
        BridgePluginCommands.run(
            entry: entry, placement: "home",
            noteId: "", blockId: "",
            selectionText: "", locked: false)
    }
    var body: some View {
        if let size = railSize {
            VStack(spacing: DuoChrome.railSpacing) {
                ForEach(entries) { entry in
                    Button {
                        run(entry)
                    } label: {
                        Image(systemName: iconName(
                            entry.command.icon))
                            .font(FontFactory.font(
                                size: size * 0.36,
                                weight: .regular))
                            .foregroundStyle(
                                T.iconPlugin)
                            .frame(width: size,
                                   height: size)
                            .glassControl(
                                radius: Radius.pill)
                    }
                    .buttonStyle(PluginPressStyle(
                        radius: Radius.pill))
                    .accessibilityLabel(
                        entry.command.title + "，"
                        + entry.pluginName)
                    .accessibilityIdentifier(
                        BridgePluginCommands
                            .safetySurface)
                }
            }
        } else if !entries.isEmpty {
            ScrollView(.horizontal,
                       showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(entries) { entry in
                        Button {
                            run(entry)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName:
                                    iconName(entry
                                        .command.icon))
                                    .foregroundStyle(
                                        T.iconPlugin)
                                Text(entry.command.title)
                                    .lineLimit(1)
                            }
                            .font(FontFactory.font(
                                size: FontFactory
                                    .scaledSize(
                                        13,
                                        style: .footnote),
                                weight: .bold))
                            .foregroundStyle(T.textMain)
                            .padding(.horizontal, 12)
                            .frame(height: 40)
                            .glassControl(
                                radius: Radius.pill)
                        }
                        .buttonStyle(PluginPressStyle(
                        radius: Radius.pill))
                        .accessibilityLabel(
                            entry.command.title + "，"
                            + entry.pluginName)
                        .accessibilityIdentifier(
                            BridgePluginCommands
                                .safetySurface)
                    }
                }
            }
            .frame(maxWidth: 320)
        }
    }
}

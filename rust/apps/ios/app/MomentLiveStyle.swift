// ── 岛面样式下发通道（样式扩展，
// 2027-01-01）：生效样式变更单点三面同发——
// App Group 快照写编码串（小组件 appex
// 只读）、WidgetCenter 时间线重载、在飞
// 实况重推 ContentState.style（灵动岛/
// 锁屏）。通道认指南实测：App Groups 通、
// 扩展禁读 ubiquity KV；样式串另经
// ubiquity KV 主 App 同步（非敏感枚举串，
// 内容快照不入 KV）。
import Foundation
import WidgetKit

/// App Group 快照写单点（样式/小组件内容
/// 同形态）：主 App 写、appex 只读。
func writeWidgetSnapshot(key: String, value: String) {
    UserDefaults(suiteName: WidgetSnapshotStore.suiteName)?
        .set(value, forKey: key)
}

/// ubiquity KV 样式同步（主 App 面）：发布
/// 写 KV，外端变更回写快照+重载时间线；
/// 只认样式枚举串，内容快照不入 KV。
enum LiveStyleKVSync {
    static let kvKey = "live-style.v1"
    private static var observing = false
    static func publish(_ encoded: String) {
        let kv = NSUbiquitousKeyValueStore.default
        kv.set(encoded, forKey: kvKey)
        kv.synchronize()
    }
    static func startObserving() {
        guard !observing else { return }
        observing = true
        NotificationCenter.default.addObserver(
            forName: NSUbiquitousKeyValueStore
                .didChangeExternallyNotification,
            object: NSUbiquitousKeyValueStore.default,
            queue: .main) { _ in
            guard let raw = NSUbiquitousKeyValueStore
                .default.string(forKey: kvKey),
                LiveStyleSpec.decode(raw).encoded == raw
            else { return }
            writeWidgetSnapshot(
                key: LiveStyleSpec.snapshotKey,
                value: raw)
            WidgetCenter.shared.reloadAllTimelines()
            DiagLog.shared.log(.info,
                "OPS live style kv external apply"
                + " src=live-style-kv")
        }
        NSUbiquitousKeyValueStore.default.synchronize()
    }
}

/// 岛面声明（manifest.liveOps v1，开发者面
/// 2027-01-01）：插件自报步名/计数总量/图标，
/// 运行时与桥操作同账上岛；无声明认现行派生
/// （步名「插件运行」、总量调用配额、图标认
/// manifest.icon）。严校验：未知键/坏版本/
/// 越界整包拒，规范 JSON 哈希入签名 live 段。
struct BridgePluginLiveOpsDecl: Equatable {
    var step: String = ""
    var total: Int? = nil
    var icon: String = ""
    var tint: String = ""
    var isEmpty: Bool {
        step.isEmpty && total == nil
            && icon.isEmpty && tint.isEmpty
    }
    /// 严解析：nil = 不合规整包拒；缺席回空声明。
    static func parse(
        _ raw: Any?
    ) -> BridgePluginLiveOpsDecl? {
        guard let raw, !(raw is NSNull) else {
            return BridgePluginLiveOpsDecl()
        }
        guard let d = raw as? [String: Any],
              Set(d.keys).isSubset(of: [
                  "version", "step", "total",
                  "icon", "tint"]),
              (d["version"] as? NSNumber)?
                  .intValue == 1
        else { return nil }
        var out = BridgePluginLiveOpsDecl()
        if let step = d["step"] {
            guard let s = step as? String,
                  !s.isEmpty, s.count <= 40,
                  s.unicodeScalars.allSatisfy({
                      $0.value >= 0x20
                          && $0.value != 0x7f
                  })
            else { return nil }
            out.step = s
        }
        if let total = d["total"] {
            guard let n = total as? NSNumber,
                  CFGetTypeID(total as CFTypeRef)
                      != CFBooleanGetTypeID(),
                  n.doubleValue
                      == Double(n.intValue),
                  (1...100000).contains(n.intValue)
            else { return nil }
            out.total = n.intValue
        }
        if let icon = d["icon"] {
            guard let s = icon as? String,
                  !s.isEmpty, s.count <= 60,
                  s.allSatisfy({
                      $0.isLowercase || $0.isNumber
                          || $0 == "."
                  })
            else { return nil }
            out.icon = s
        }
        if let tint = d["tint"] {
            guard let s = tint as? String,
                  BridgePluginIconTint.all
                      .contains(s)
            else { return nil }
            out.tint = s
        }
        // 图标半声明拒（同 icon 段口径）。
        guard out.icon.isEmpty == out.tint.isEmpty
        else { return nil }
        return out
    }
}

enum LiveStyleChannel {
    static func publish(_ spec: LiveStyleSpec) {
        writeWidgetSnapshot(
            key: LiveStyleSpec.snapshotKey,
            value: spec.encoded)
        LiveStyleKVSync.publish(spec.encoded)
        WidgetCenter.shared.reloadAllTimelines()
        MomentLiveOps.shared.restyleAll()
        DiagLog.shared.log(.info,
            "OPS live style publish "
            + spec.encoded
            + " src=theme-layout")
    }

    /// App Group 快照读回（自检判小组件面）：
    /// 缺失/坏串回 nil，不冒充一致。
    static func readSnapshot() -> String? {
        WidgetSnapshotStore.read(
            LiveStyleSpec.snapshotKey)
    }

    /// 三面样式自检单点（桥 live_style_check）：
    /// 生效规格 vs 快照读回（小组件面）vs
    /// 在飞实况样式串（岛/锁屏面）逐值对账；
    /// 回落内建单独判读不算不一致。决策行
    /// 分责：快照面/实况面/回落态。
    static func selfCheck() -> [String: Any] {
        let effective = ThemeLayoutStore.shared
            .effectiveLive
        let audit = MomentLiveOps.shared
            .liveStyleAudit()
        let snapshot = readSnapshot()
        let snapshotOk = snapshot == effective.encoded
        let liveOk = audit.style == effective.encoded
        let fallenBack = effective.isDefault
        let verdict = snapshotOk && liveOk
            ? (fallenBack ? "fallback" : "consistent")
            : "mismatch"
        DiagLog.shared.log(.info,
            "OPS live style check verdict=\(verdict) "
            + "snapshotOk=\(snapshotOk) "
            + "liveOk=\(liveOk) "
            + "sessions=\(audit.sessions) "
            + "style=\(effective.encoded) "
            + "src=live-style-check")
        return [
            "verdict": verdict,
            "effective": effective.encoded,
            "snapshot": snapshot ?? "",
            "snapshotOk": snapshotOk,
            "liveStyle": audit.style,
            "liveOk": liveOk,
            "sessions": audit.sessions,
            "fallenBack": fallenBack,
        ]
    }
}

// ── 小组件内容通道（内容型，2027-01-01；
// 2027-01-02 全型进图库）：四型各独立
// Widget，快照按型经 App Group 下发 appex
// （与样式同形态），app 内无内容源选型；
// 发布认 touchMemos 漏斗+天气变化两点、
// 全型同发，内容不变不重写不重载（防快照
// 与时间线空转）。锁定篇与待删篇不入快照。
enum WidgetContentChannel {
    /// 快照组装单源：小组件下发与插件详情
    /// 预览同认此函数，所见即所得。
    /// 相对时间文案（小组件行细节）：认当前
    /// 语言 Locale，发布时定格。
    private static func relativeLabel(
        _ date: Date
    ) -> String {
        let f = RelativeDateTimeFormatter()
        f.locale = Locale(
            identifier: LangStore.shared.code)
        f.unitsStyle = .short
        return f.localizedString(
            for: date, relativeTo: Date())
    }

    static func snapshot(
        library: Library?, kind: String
    ) -> WidgetContentSnapshot {
        var s = WidgetContentSnapshot(kind: kind)
        let visible = (library?.memos ?? [])
            .filter { $0.deletedAtMs == nil }
        switch kind {
        case "recent":
            s.heading = Lang.t(
                "bridge.widget_recent")
            s.emptyText = Lang.t(
                "bridge.widget_recent_empty")
            let recent = visible
                .filter { !$0.locked }
                .sorted {
                    $0.updatedDate > $1.updatedDate
                }
            s.countLabel = Lang.tf(
                "bridge.widget_count_notes",
                // 计数位数限制认 ExpandCount
                // 语言单位单源（123456→12.3万/
                // 123.5k，恒 1 位小数）。
                ["n": ExpandCount.format(recent.count)])
            s.emptyAction = Lang.t(
                "bridge.widget_empty_action_new")
            s.emptyLink = "moment://new-note"
            s.rows = recent.prefix(6).map {
                WidgetRow(title: $0.title,
                    detail: relativeLabel(
                        $0.updatedDate),
                    noteId: $0.id,
                    excerpt: $0.snippet == $0.title
                        ? "" : $0.snippet)
            }
            if let first = recent.first {
                s.title = first.title
                s.noteId = first.id
                s.lines = recent.dropFirst()
                    .prefix(5).map(\.title)
            }
        case "pinned":
            s.heading = Lang.t(
                "bridge.widget_pinned")
            s.emptyText = Lang.t(
                "bridge.widget_pinned_empty")
            let pinned = visible
                .filter { $0.pinned && !$0.locked }
                .sorted {
                    let a = $0.raw["pinnedAt"]
                        as? String ?? ""
                    let b = $1.raw["pinnedAt"]
                        as? String ?? ""
                    return a != b ? a > b
                        : $0.updatedDate
                            > $1.updatedDate
                }
            s.countLabel = Lang.tf(
                "bridge.widget_count_notes",
                ["n": ExpandCount.format(pinned.count)])
            s.emptyAction = Lang.t(
                "bridge.widget_empty_action_pinned")
            s.emptyLink = "moment://home"
            s.rows = pinned.prefix(6).map {
                WidgetRow(title: $0.title,
                    detail: Lang.t(
                        "bridge.widget_pinned_mark"),
                    noteId: $0.id,
                    excerpt: $0.snippet == $0.title
                        ? "" : $0.snippet)
            }
            if let first = pinned.first {
                s.title = first.title
                s.noteId = first.id
                s.lines = pinned.dropFirst()
                    .prefix(5).map(\.title)
            }
        case "todo":
            s.heading = Lang.t("bridge.widget_todo")
            s.emptyText = Lang.t(
                "bridge.widget_todo_empty")
            var items: [(String, String, String)] = []
            // 队列叠加（2027-01-02 勾选双向
            // 同步）：已入队未认领的勾选在发布
            // 面即视为已勾，防 publish 把 appex
            // 乐观置位覆写回未勾（回前台认领
            // 前任何 touchMemos 都会触发）。
            let queued = Set(
                WidgetTodoCommand.peek().map {
                    "\($0.0)|\($0.1)" })
            // 种子指南（id=guide）4 条练习待办
            // 不入待办源（2027-01-02 真机占位）：
            // 篇内仍可勾选练习，用户自建篇不受
            // 影响；计数/行/更多同认 items 收敛。
            for memo in visible
            where !memo.locked && memo.id != "guide" {
                for block in memo.blocks {
                    if block.type == "todo"
                        && !block.checked
                        && !block.text.isEmpty {
                        items.append((block.text,
                            memo.id, block.id))
                    } else if block.type
                        == "paragraph" {
                        // MD 源码待办段（种子与
                        // /待办产物同构）：逐行认
                        // - [ ] 未勾行，块 id 带
                        // 行号供勾选认领回写。
                        for (i, line) in block.text
                            .components(
                                separatedBy: "\n")
                            .enumerated() {
                            let t = line.trimmingCharacters(
                                in: .whitespaces)
                            guard t.hasPrefix("- [ ] ")
                            else { continue }
                            let title = String(
                                t.dropFirst(6))
                                .trimmingCharacters(
                                    in: .whitespaces)
                            guard !title.isEmpty
                            else { continue }
                            items.append((title,
                                memo.id,
                                "\(block.id)#\(i)"))
                        }
                    }
                    // 混排原子待办（直接文本同行
                    // 原子块）：runs _atom 认
                    // canonical todo 未勾，块 id
                    // 带 @原子id 供回写。
                    for run in block.runs {
                        guard let atom = run["_atom"]
                            as? [String: Any],
                            BlockKind
                                .canonicalAtomType(atom)
                                == "todo",
                            !BlockState
                                .atomChecked(atom)
                        else { continue }
                        let title = BlockState
                            .atomBodyText(atom)
                            .trimmingCharacters(
                                in: .whitespaces)
                        guard !title.isEmpty,
                            let aid = atom["id"]
                                as? String,
                            !aid.isEmpty
                        else { continue }
                        items.append((title,
                            memo.id,
                            "\(block.id)@\(aid)"))
                    }
                }
            }
            items.removeAll {
                queued.contains("\($0.1)|\($0.2)") }
            s.countLabel = Lang.tf(
                "bridge.widget_todo_open",
                ["n": ExpandCount.format(items.count)])
            s.emptyAction = Lang.t(
                "bridge.widget_empty_action_todo")
            s.emptyLink = "moment://new-note"
            s.rows = items.prefix(6).map {
                WidgetRow(title: $0.0,
                    detail: "", noteId: $0.1,
                    blockId: $0.2)
            }
            if let first = items.first {
                s.title = first.0
                s.noteId = first.1
                s.lines = items.dropFirst()
                    .prefix(5).map(\.0)
            }
            if items.count > 6 {
                s.footer = Lang.tf(
                    "bridge.widget_todo_more",
                    ["n": "\(items.count - 6)"])
            }
        case "weather":
            s.heading = Lang.t(
                "bridge.widget_weather")
            s.emptyText = Lang.t(
                "bridge.widget_weather_empty")
            s.emptyAction = Lang.t(
                "bridge.widget_empty_action_weather")
            s.emptyLink = "moment://home"
            if let now = WeatherService.shared.now {
                s.temp = now.temp
                s.city = now.city
                s.condition = now.displayText
                s.title = now.city
                s.countLabel = "\(now.temp)°"
                s.weatherSymbol = now.symbol
                s.high = now.high
                s.low = now.low
                s.hourly = now.hourly.prefix(6).map {
                    WidgetHour(
                        label: "\($0.hour)",
                        temp: $0.temp,
                        symbol: $0.symbol)
                }
                if let ts = WeatherService.shared
                    .nowTs {
                    let f = DateFormatter()
                    f.locale = Locale(identifier:
                        LangStore.shared.code)
                    f.dateFormat = "HH:mm"
                    s.updatedLabel = Lang.tf(
                        "bridge.widget_updated",
                        ["time": f.string(from:
                            Date(timeIntervalSince1970:
                                ts))])
                }
                switch WeatherService.shared
                    .activeProvider {
                case "qweather":
                    s.sourceLabel = Lang.t(
                        "bridge.widget_source_qweather")
                case "caiyun":
                    s.sourceLabel = Lang.t(
                        "bridge.widget_source_caiyun")
                case "weatherkit":
                    s.sourceLabel = Lang.t(
                        "bridge.widget_source_weatherkit")
                default: break
                }
            }
        default:
            s.heading = WidgetContentSnapshot
                .typeName(kind)
        }
        return s
    }

    /// 小组件图库注册判别行（2027-01-01
    /// 314 真机图库无 Moment，前缀对齐已做
    /// 仍不见）：每启动首发时一行定责——
    /// appex 在装机包内在位与否（签名通道
    /// 剥离）、appex/main bundle id 实值
    /// （签名改写）、WidgetCenter 已装配置
    /// 数（系统已注册且用户已添加）。三值
    /// 齐读：appex 缺=签名剥离；appex 在位
    /// 且 id 前缀齐而配置恒 0 且图库无=
    /// 系统未注册/图库缓存未刷新。
    private static var probed = false
    private static func probeRegistration() {
        guard !probed else { return }
        probed = true
        let mainId = Bundle.main
            .bundleIdentifier ?? "?"
        let plugIns = Bundle.main.bundleURL
            .appendingPathComponent("PlugIns")
        let appexURL = plugIns
            .appendingPathComponent(
                "MomentLiveOpsWidget.appex")
        let appex = Bundle(url: appexURL)
        let appexId = appex?.bundleIdentifier
            ?? "absent"
        let appexVer = appex?.infoDictionary?[
            "CFBundleVersion"] as? String ?? "?"
        // 319 appex=absent 分责：目录被签名
        // 通道整剥（dir=0）与目录在位但
        // Bundle 解析失败（dir=1 appex=absent）
        // 两面分开，PlugIns 清单同行留痕。
        let fm = FileManager.default
        var isDir: ObjCBool = false
        let dirOK = fm.fileExists(
            atPath: appexURL.path,
            isDirectory: &isDir) && isDir.boolValue
        let listing = (try? fm.contentsOfDirectory(
            atPath: plugIns.path))?
            .sorted().joined(separator: ",")
            ?? "no-plug-ins"
        WidgetCenter.shared
            .getCurrentConfigurations { result in
            let n = (try? result.get())?.count
                ?? -1
            DiagLog.shared.log(.info,
                "OPS widget register probe"
                + " main=\(mainId)"
                + " appex=\(appexId)"
                + " appexVer=\(appexVer)"
                + " dir=\(dirOK ? 1 : 0)"
                + " plugIns=[\(listing)]"
                + " installed=\(n)"
                + " src=widget-register")
        }
    }

    /// 待办勾选指令认领（2027-01-02 A+B）：
    /// appex 入队、主 App 回前台认领——认
    /// 篇+块双键、只翻未勾选待办（已勾/已
    /// 删/锁定/篇不存在即摘除不重试），经
    /// 既有 persist 落盘+touchMemos 发布面
    /// 收敛；在席编辑同篇时留队下轮（防与
    /// 编辑保存双写）。决策行分责认领/留队/
    /// 摘除。
    static func drainTodoCommands(
        library: Library
    ) {
        let cmds = WidgetTodoCommand.peek()
        // 库未加载/加载失败留队不摘除（冷启
        // 认领竞态防误摘）。
        guard !cmds.isEmpty, library.didLoad,
              !library.loadFailed else { return }
        var applied = 0, dropped = 0, kept = 0
        for (noteId, blockId) in cmds {
            if EditorSeatRegistry.shared
                .currentMemoId == noteId {
                kept += 1
                continue
            }
            let atomParts = blockId.split(
                separator: "@", maxSplits: 1)
            let atomId = atomParts.count == 2
                ? String(atomParts[1]) : nil
            let mdParts = String(
                atomParts.first ?? "").split(
                separator: "#", maxSplits: 1)
            let rawBlockId = String(
                mdParts.first ?? "")
            let mdLine = mdParts.count == 2
                ? Int(mdParts[1]) : nil
            guard let memo = library.memos.first(
                where: { $0.id == noteId }),
                memo.deletedAtMs == nil,
                !memo.locked,
                let block = memo.blocks.first(
                    where: { $0.id == rawBlockId })
            else {
                WidgetTodoCommand.remove(
                    noteId: noteId, blockId: blockId)
                dropped += 1
                continue
            }
            if let atomId {
                // 混排原子回写：runs _atom
                // attrs.checked=true，persist
                // flushedNode 带回 children。
                guard let ri = block.runs
                    .firstIndex(where: {
                        let a = $0["_atom"]
                            as? [String: Any]
                        return a?["id"] as? String
                            == atomId
                            && a.map {
                                BlockKind
                                    .canonicalAtomType($0)
                            } == "todo"
                            && a.map {
                                !BlockState
                                    .atomChecked($0)
                            } == true
                    }),
                    var atom = block.runs[ri]["_atom"]
                        as? [String: Any]
                else {
                    WidgetTodoCommand.remove(
                        noteId: noteId,
                        blockId: blockId)
                    dropped += 1
                    continue
                }
                var attrs = atom["attrs"]
                    as? [String: Any] ?? [:]
                attrs["checked"] = true
                atom["attrs"] = attrs
                block.runs[ri]["_atom"] = atom
                block.invalidateMdCache()
                block.nodeVersion += 1
            } else if let mdLine {
                // MD 段勾选回写：该行 - [ ]
                // 改 - [x]，children 同步。
                var lines = block.text.components(
                    separatedBy: "\n")
                guard block.type == "paragraph",
                      lines.indices.contains(mdLine),
                      lines[mdLine]
                        .trimmingCharacters(
                            in: .whitespaces)
                        .hasPrefix("- [ ] ")
                else {
                    WidgetTodoCommand.remove(
                        noteId: noteId,
                        blockId: blockId)
                    dropped += 1
                    continue
                }
                lines[mdLine] = lines[mdLine]
                    .replacingOccurrences(
                        of: "- [ ] ",
                        with: "- [x] ",
                        range: lines[mdLine]
                            .range(of: "- [ ] "))
                block.text = lines.joined(
                    separator: "\n")
                var n = block.node
                n["children"] = [[
                    "text": block.text]]
                block.node = n
                block.invalidateMdCache()
                block.nodeVersion += 1
            } else {
                guard block.type == "todo",
                      !block.checked
                else {
                    WidgetTodoCommand.remove(
                        noteId: noteId,
                        blockId: blockId)
                    dropped += 1
                    continue
                }
                block.checked = true
                var n = block.node
                var attrs = n["attrs"]
                    as? [String: Any] ?? [:]
                attrs["checked"] = true
                n["attrs"] = attrs
                block.node = n
                block.nodeVersion += 1
            }
            library.persist(memo)
            WidgetTodoCommand.remove(
                noteId: noteId, blockId: blockId)
            applied += 1
        }
        DiagLog.shared.log(.info,
            "OPS widget todo drain applied=\(applied)"
            + " dropped=\(dropped) kept=\(kept)"
            + " src=widget-todo")
        if applied > 0 {
            publish(library: library)
        }
    }

    private static var lastEncoded:
        [String: String] = [:]
    /// 时间线重载合流（2027-01-02 用户
    /// 裁定操作后立即更新、四型全是）：
    /// 首拍立即 reloadAllTimelines，1s
    /// 窗内连发只排一记尾拍（取消旧尾拍、
    /// 快照已即时落 App Group，尾拍读到
    /// 的必是末态）——防抖不丢末拍，也不
    /// 逐键烧 WidgetKit 重载预算。
    private static var lastReloadAt:
        Date = .distantPast
    private static var pendingReload:
        DispatchWorkItem?
    private static func requestReload(
        force: Bool = false
    ) {
        let now = Date()
        let wait = 1.0 - now
            .timeIntervalSince(lastReloadAt)
        if force || wait <= 0 {
            pendingReload?.cancel()
            pendingReload = nil
            lastReloadAt = now
            WidgetCenter.shared
                .reloadAllTimelines()
            return
        }
        pendingReload?.cancel()
        let work = DispatchWorkItem {
            pendingReload = nil
            lastReloadAt = Date()
            WidgetCenter.shared
                .reloadAllTimelines()
        }
        pendingReload = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + wait,
            execute: work)
    }

    /// 发布单点：四型快照即时写 App
    /// Group（写后读回对账才记账，写失败
    /// 不记账、下拍重试不静默陈旧），有变
    /// 即请求全型时间线重载。force 认退
    /// 后台收口：内容无变也重写+立即重载，
    /// 用户回桌面所见必是末态。
    /// 认领重入守卫：drain→persist→
    /// touchMemos→publish 递归只走一层。
    private static var draining = false
    static func publish(
        library: Library, force: Bool = false
    ) {
        // 认领触发面（2027-01-02 勾选不通
        // 定因）：旧面只认 scenePhase 转
        // active——冷启不触发、转 active 时
        // 库未加载完 didLoad=false 直接返回
        // 且无人重试、在席编辑留队后亦无人
        // 再认领。发布漏斗每拍先认领（队列
        // 空恒零成本），冷启加载 touch 与
        // 离席后 touch 自然补认领。
        if !draining {
            draining = true
            drainTodoCommands(library: library)
            draining = false
        }
        publishKinds(
            library: library,
            kinds: WidgetSkeleton.contentSources,
            force: force)
    }

    /// 天气型直发（取数/失效单点调用，
    /// 不认首页在席与三值签名——高低温/
    /// 逐时/来源/更新时刻任一变都即时发）。
    static func publishWeather() {
        publishKinds(
            library: nil, kinds: ["weather"],
            force: false)
    }

    private static func publishKinds(
        library: Library?, kinds: [String],
        force: Bool
    ) {
        LiveStyleKVSync.startObserving()
        probeRegistration()
        var changed: [String] = []
        for kind in kinds {
            let raw = snapshot(
                library: library, kind: kind)
                .encoded
            guard force
                || raw != lastEncoded[kind]
            else { continue }
            let key = WidgetContentSnapshot
                .snapshotKey(kind)
            writeWidgetSnapshot(
                key: key, value: raw)
            guard WidgetSnapshotStore.read(key)
                == raw else {
                DiagLog.shared.log(.warn,
                    "OPS widget publish writeback"
                    + " mismatch kind=" + kind
                    + " src=widget-content")
                continue
            }
            lastEncoded[kind] = raw
            changed.append(kind)
        }
        guard !changed.isEmpty else { return }
        requestReload(force: force)
        DiagLog.shared.log(.info,
            "OPS widget content publish kinds="
            + changed.joined(separator: ",")
            + " src=widget-content")
    }
}

// ── 小组件声明通道（widget v1，
// 2027-01-02 开放骨架）：当前生效插件的
// 降级后声明经 App Group 快照发布 appex
// （只读填充通用槽位型，插件代码不进
// appex）；无生效声明发布空对象，槽位显
// 空态指路扩展页。内容认既有四型内容
// 快照，声明快照只带型/源/版式/字段。
enum WidgetDeclChannel {
    static let snapshotKey = "widget-decl.v1"
    private static var lastEncoded: String?

    static func encoded(
        _ option: WidgetDeclOption?
    ) -> String {
        guard let option else { return "{}" }
        let kinds: [[String: Any]] =
            option.decl.kinds.map { k in
                ["id": k.id, "title": k.title,
                 "description": k.description,
                 "icon": k.icon,
                 "source": k.source,
                 "layout": k.layout,
                 "fields": k.fields,
                 "sizes": k.sizes]
            }
        let obj: [String: Any] = [
            "pluginId": option.id,
            "pluginName": option.name,
            "kinds": kinds]
        let data = (try? JSONSerialization.data(
            withJSONObject: obj,
            options: [.sortedKeys])) ?? Data()
        return String(data: data, encoding: .utf8)
            ?? "{}"
    }

    /// 发布单点：内容不变不重写不重载；写后
    /// 读回对账才记账，写失败不记账、下拍
    /// 重试不静默陈旧（同内容通道口径）。
    static func publish(
        _ option: WidgetDeclOption?
    ) {
        let raw = encoded(option)
        guard raw != lastEncoded else { return }
        writeWidgetSnapshot(
            key: snapshotKey, value: raw)
        guard WidgetSnapshotStore.read(snapshotKey)
            == raw else {
            DiagLog.shared.log(.warn,
                "OPS widget decl publish writeback"
                + " mismatch src=widget-decl")
            return
        }
        lastEncoded = raw
        WidgetCenter.shared.reloadAllTimelines()
        DiagLog.shared.log(.info,
            "OPS widget decl publish plugin="
            + (option?.id ?? "none")
            + " kinds=\(option?.decl.kinds.count ?? 0)"
            + " src=widget-decl")
    }
}

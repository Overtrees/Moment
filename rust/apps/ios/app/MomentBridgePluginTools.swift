// ── 桥工具 plugins_list / plugin_config_get
// / plugins_run / plugins_manage（2026-12-28
// 补齐批）：AI
// 桥盘点面 read 层配对即授；plugins_run
// 远程运行已安装插件归 ops 维护层（权限
// 勾选只决定插件能用什么工具、桥面原缺
// 运行入口本身，用户质疑补齐）。三件宿
// 主专属（BridgeToolDeclaration
// .hostOnlyTools，插件不可声明，防枚举
// 他插件配置与套娃运行）。被运行插件工
// 具仍认其声明∩配对勾选逐项门、uiDrive
// 仍认第四层勾选+逐插件声明+横幅指示+
// 安全面免疫，plugins_run 不绕权限。数
// 据认 BridgePluginStore /
// BridgePluginConfigStore 单源，与扩展页
// 同源计数；secret 只回 hasValue 布尔，
// 明文无出口。索引认缓存+新鲜度字段，
// 首调触发后台拉取不假装已新。

import Foundation

enum BridgePluginTools {
    static func pluginsList() -> [String: Any] {
        let store = BridgePluginStore.shared
        store.reload()
        store.refreshIndex()
        let slimById = Dictionary(
            uniqueKeysWithValues:
                (store.indexMeta?.slim ?? [])
                .map { ($0.id, $0) })
        let loadedById = store.loadedEntriesById
        let installed: [[String: Any]] =
            store.installed.map { item in
                let m = item.package.manifest
                let entry = slimById[item.id]
                let update = entry.map {
                    BridgePluginIndex.compareVersion(
                        $0.version, m.version) > 0
                } ?? false
                var row: [String: Any] = [
                    "id": m.id, "name": m.name,
                    "version": m.version,
                    "author": m.author,
                    "apiVersion": m.apiVersion,
                    "enabled": item.enabled,
                    "unsigned": item.unsigned,
                    "signed": m.isSigned,
                    "tools": m.tools,
                    "hasConfig": !m.config.isEmpty,
                    "configFieldCount": m.config.count,
                    "updateAvailable": update,
                ]
                if update, let entry {
                    row["storeVersion"] = entry.version
                }
                // 授权态读面（2026-12-28 缺口补
                // 齐 §8.1）：触发/命令/联网/AI
                // 声明与逐面授权现值同行回，认各
                // 面授权存储单源现读；只读不代勾
                // （勾选故意不开放，确认面）。
                let netGrant = BridgePluginNet
                    .loadGrants(pluginId: m.id)
                let aiGrant = BridgePluginAIHost
                    .loadGrant(pluginId: m.id)
                let aiEffective = BridgePluginAIHost
                    .effectiveModes(
                        manifest: m, grant: aiGrant)
                let cmdGranted = BridgePluginCommands
                    .granted(pluginId: m.id)
                let trgGrant = BridgePluginTriggerStore
                    .grantOf(m.id)
                row["commands"] = m.phase3.commands
                    .map { c in
                        ["id": c.id, "title": c.title,
                         "placements": c.placements]
                            as [String: Any]
                    }
                row["triggers"] = m.phase3.triggers
                    .map { t in
                        ["id": t.id, "kind": t.kind,
                         "commandId": t.commandId,
                         "confirmPolicy":
                            trgGrant.policies[t.id]
                                ?? t.confirmPolicy]
                            as [String: Any]
                    }
                row["net"] = [
                    "declared": m.net.map { e in
                        ["host": e.host,
                         "methods": e.methods,
                         "paths": e.paths,
                         "credentialSlot":
                            e.credentialSlot,
                         "entryKey": e.entryKey]
                            as [String: Any]
                    },
                    "granted": netGrant.net,
                    "grantedEntries": netGrant.entries,
                ] as [String: Any]
                row["ai"] = [
                    "declaredModes":
                        m.phase3.ai?.modes ?? [],
                    "grantedModes": aiEffective,
                    "granted": !aiEffective.isEmpty,
                ] as [String: Any]
                row["grants"] = [
                    "commands": cmdGranted,
                    "triggers": trgGrant.granted,
                    "net": netGrant.net,
                    "ai": !aiEffective.isEmpty,
                ]
                // 样式族与当前态回读（set_current
                // 判据面）：族认各 store options 单
                // 源，current 认选择键单源派生，
                // 与详情段状态词同账。
                let fams = styleFamilies(
                    of: item,
                    installed: store.installed)
                if !fams.isEmpty {
                    row["style"] = [
                        "families": fams,
                        "current": fams.filter {
                            styleSelectedId($0)
                                == item.id
                        },
                    ] as [String: Any]
                }
                return row
            }
        // 商店行认 slim 全账（真分页）：id/name/
        // version + installed/updateAvailable 恒
        // 在；author/description/apiVersion/
        // minHost 仅已加载条目有则带、无则省略
        // （不为盘点拉全量，与 Web 同形）。
        let storeRows: [[String: Any]] =
            (store.indexMeta?.slim ?? []).map { slim in
                let item = store.installed
                    .first(where: { $0.id == slim.id })
                let update = item.map {
                    BridgePluginIndex.compareVersion(
                        slim.version,
                        $0.package.manifest.version) > 0
                } ?? false
                let loaded = loadedById[slim.id]
                var row: [String: Any] = [
                    "id": slim.id,
                    "name": loaded?.displayName
                        ?? slim.name,
                    "version": slim.version,
                    "installed": item != nil,
                    "updateAvailable": update,
                ]
                if let loaded {
                    row["author"] = loaded.author
                    row["description"] =
                        loaded.displayDescription
                    row["apiVersion"] =
                        loaded.apiVersion
                    if !loaded.minHost.isEmpty {
                        row["minHost"] =
                            loaded.minHost
                        row["hostGateSatisfied"] =
                            loaded.hostGateSatisfied
                    }
                }
                if let item {
                    row["installedVersion"] =
                        item.package.manifest.version
                }
                return row
            }
        let state = store.indexLoading
            ? "loading"
            : store.indexFailed
                && store.indexMeta == nil
                ? "failed"
                : store.indexMeta == nil
                    ? "not_loaded" : "loaded"
        var index: [String: Any] = [
            "state": state,
            "count": store.indexMeta?.total ?? 0,
            "loadedCount": loadedById.count,
        ]
        if let at = store.indexUpdatedAt {
            index["updatedAtMs"] = Int(
                at.timeIntervalSince1970 * 1000)
        }
        return [
            "installed": installed,
            "store": storeRows,
            "counts": [
                "installed": installed.count,
                "enabled": store.installed
                    .filter(\.enabled).count,
                "store": store.indexMeta?.total ?? 0,
                "updates": store.updateCount,
            ],
            "updateCount": store.updateCount,
            "index": index,
        ]
    }

    static func pluginConfigGet(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let pluginId = args["pluginId"]
                as? String,
              !pluginId.isEmpty
        else {
            return .failure(.invalidParams(
                "pluginId required"))
        }
        let store = BridgePluginStore.shared
        store.reload()
        guard let item = store.installed
            .first(where: { $0.id == pluginId })
        else {
            return .failure(BridgeToolError(
                code: "plugin_not_found",
                message: "plugin not installed: "
                    + pluginId,
                retryable: false))
        }
        let m = item.package.manifest
        let fields: [[String: Any]] =
            BridgePluginConfigStore
                .fieldStates(m).map { state in
                    var row: [String: Any] = [
                        "key": state.field.key,
                        "type": state.field.type
                            .rawValue,
                        "label": state.field.label,
                        "required":
                            state.field.required,
                        "hasValue": state.hasValue,
                        // secret 恒 null（fieldStates
                        // 已保证），非密回有效值。
                        "value": state.value?
                            .jsonValue ?? NSNull(),
                    ]
                    if state.field.type == .select {
                        row["options"] =
                            state.field.options
                    }
                    return row
                }
        return .success([
            "pluginId": m.id, "name": m.name,
            "version": m.version,
            "enabled": item.enabled,
            "fields": fields,
            "missingRequired":
                BridgePluginConfigStore
                    .missingRequired(m),
        ])
    }

    // ── plugins_run 远程运行 + 结果回读 ──
    // {pluginId, waitMs?} 启动（waitMs 钳
    // 0..15000，缺省 0 立即回 runId）；
    // {runId} 轮询回读。插件 confirm 等待
    // 可逾桥单调超时，故异步登记不阻塞分
    // 发；登记保留最近 20 次。运行本体认
    // BridgePluginHost.run 同路（启用态/
    // 配置/签名/单并发/声明∩勾选/uiDrive
    // 横幅全门不变），本面只做登记与回读。
    private struct RunRecord {
        let runId: String
        let pluginId: String
        let startedAtMs: Int
        var status = "running"
        var ok: Bool?
        var detail = ""
        var calls = 0
        var ms = 0
    }
    private static let runLock = NSLock()
    private static var runRecords:
        [String: RunRecord] = [:]
    private static var runOrder: [String] = []

    private static func runPayload(
        _ r: RunRecord
    ) -> [String: Any] {
        var d: [String: Any] = [
            "runId": r.runId,
            "pluginId": r.pluginId,
            "status": r.status,
            "startedAtMs": r.startedAtMs,
            "calls": r.calls, "ms": r.ms,
        ]
        if let ok = r.ok {
            d["ok"] = ok
            if ok {
                // 脚本返回值认任意顶层 JSON 解析
                // 回嵌（对象/数组/数字/布尔，锁
                // [410]；非 JSON 认原文串），远程
                // 直读报告不二次解码。
                if let obj = BridgeJSON
                    .parseAny(r.detail) {
                    d["result"] = obj
                } else if !r.detail.isEmpty {
                    d["result"] = r.detail
                }
            } else {
                d["code"] = r.detail
            }
        }
        return d
    }

    static func pluginsRun(
        _ args: [String: Any],
        coordinator: BridgeCoordinator,
        source: String,
        completion: @escaping (
            Result<[String: Any], BridgeToolError>)
            -> Void) {
        // 套娃纵深：声明门已拒插件声明本工
        // 具，本地插件调用再拒一层。
        if source.hasPrefix("plugin:") {
            completion(.failure(BridgeToolError(
                code: "scope_denied",
                message: "plugins_run is "
                    + "host-only; plugins cannot "
                    + "run other plugins")))
            return
        }
        if let runId = args["runId"] as? String,
           !runId.isEmpty {
            runLock.lock()
            let rec = runRecords[runId]
            runLock.unlock()
            guard let rec else {
                completion(.failure(BridgeToolError(
                    code: "plugin_run_not_found",
                    message: "no plugin run with "
                        + "id \(runId) (records keep "
                        + "last 20)")))
                return
            }
            completion(.success(runPayload(rec)))
            return
        }
        guard let pluginId = args["pluginId"]
                as? String, !pluginId.isEmpty
        else {
            completion(.failure(.invalidParams(
                "pluginId or runId required")))
            return
        }
        let store = BridgePluginStore.shared
        store.reload()
        guard let item = store.installed
            .first(where: { $0.id == pluginId })
        else {
            completion(.failure(BridgeToolError(
                code: "plugin_not_found",
                message: "plugin not installed: "
                    + pluginId)))
            return
        }
        let waitMs = min(15000, max(0,
            (args["waitMs"] as? NSNumber)?
                .intValue ?? 0))
        let runId = "prun_" + UUID().uuidString
            .replacingOccurrences(of: "-", with: "")
            .lowercased()
        let rec = RunRecord(
            runId: runId, pluginId: pluginId,
            startedAtMs: Int(
                Date().timeIntervalSince1970
                    * 1000))
        runLock.lock()
        runRecords[runId] = rec
        runOrder.append(runId)
        while runOrder.count > 20 {
            runRecords.removeValue(
                forKey: runOrder.removeFirst())
        }
        runLock.unlock()
        DiagLog.shared.log(.info,
            "PLUGIN remote_run id=\(pluginId) "
            + "runId=\(runId) waitMs=\(waitMs) "
            + "src=\(source)")
        // waitMs 内完成即同调回结果，逾时回
        // running+runId 轮询（confirm 等待
        // 不占桥单调）。
        var replied = false
        let replyLock = NSLock()
        func reply() {
            replyLock.lock()
            let first = !replied
            replied = true
            replyLock.unlock()
            guard first else { return }
            runLock.lock()
            let cur = runRecords[runId] ?? rec
            runLock.unlock()
            completion(.success(runPayload(cur)))
        }
        BridgePluginHost.shared.run(
            item, coordinator: coordinator) { r in
            runLock.lock()
            if var cur = runRecords[runId] {
                cur.status = "done"
                cur.ok = r.ok
                cur.detail = r.detail
                cur.calls = r.calls
                cur.ms = r.ms
                runRecords[runId] = cur
            }
            runLock.unlock()
            DiagLog.shared.log(.info,
                "PLUGIN remote_run_done "
                + "id=\(pluginId) runId=\(runId) "
                + "ok=\(r.ok ? 1 : 0) "
                + "calls=\(r.calls) ms=\(r.ms) "
                + "src=\(source)")
            reply()
        }
        if waitMs > 0 {
            DispatchQueue.global().asyncAfter(
                deadline: .now()
                    + .milliseconds(waitMs)) {
                reply()
            }
        } else {
            reply()
        }
    }
}

// ── 样式族单点（set_current/plugins_list
// 共用）：七族认各 store options 声明有效
// 口径，不另造判定；选择键认各 store
// selectedId 单源，详情段状态词同账。
extension BridgePluginTools {
    static func styleFamilies(
        of item: BridgePluginInstalled,
        installed: [BridgePluginInstalled]
    ) -> [String] {
        var fams: [String] = []
        if ThemeLayoutStore.options(
            installed: installed)
            .contains(where: { $0.id == item.id }) {
            fams.append("theme")
        }
        if BlockStyleStore.options(
            installed: installed)
            .contains(where: { $0.id == item.id }) {
            fams.append("block")
        }
        if NoteCardStyleStore.options(
            installed: installed)
            .contains(where: { $0.id == item.id }) {
            fams.append("noteCard")
        }
        if CardStyleStore.options(
            installed: installed)
            .contains(where: { $0.id == item.id }) {
            fams.append("card")
        }
        if ExportThemeStore.options(
            installed: installed)
            .contains(where: { $0.id == item.id }) {
            fams.append("export")
        }
        if IconPackStore.options(
            installed: installed)
            .contains(where: { $0.id == item.id }) {
            fams.append("icon")
        }
        if WidgetDeclStore.options(
            installed: installed)
            .contains(where: { $0.id == item.id }) {
            fams.append("widget")
        }
        return fams
    }

    static func styleSelectedId(
        _ family: String
    ) -> String? {
        switch family {
        case "theme":
            return ThemeLayoutStore.shared.selectedId
        case "block":
            return BlockStyleStore.shared.selectedId
        case "noteCard":
            return NoteCardStyleStore.shared
                .selectedId
        case "card":
            return CardStyleStore.shared.selectedId
        case "export":
            return ExportThemeStore.shared.selectedId
        case "icon":
            return IconPackStore.shared.selectedId
        case "widget":
            return WidgetDeclStore.shared.selectedId
        default: return nil
        }
    }

    /// 设为当前/恢复默认分发：只写各族选择
    /// 键单源（旧件自动回未设置、状态共享），
    /// 主题族经 refresh 派生并强制 publish
    /// 三面（小组件快照/时间线/在飞实况），
    /// 生效规格与缺省同值也不跳过下发。
    static func styleSelect(
        family: String, id: String?,
        installed: [BridgePluginInstalled]
    ) {
        switch family {
        case "theme":
            ThemeLayoutStore.shared.select(
                id, installed: installed,
                src: "bridge")
            LiveStyleChannel.publish(
                ThemeLayoutStore.shared
                    .effectiveLive)
        case "block":
            BlockStyleStore.shared.select(
                id, src: "bridge")
        case "noteCard":
            NoteCardStyleStore.shared.select(
                id, src: "bridge")
        case "card":
            CardStyleStore.shared.select(
                id, src: "bridge")
        case "export":
            ExportThemeStore.shared.select(
                id, src: "bridge")
        case "icon":
            IconPackStore.shared.select(
                id, src: "bridge")
        case "widget":
            // 设为当前即发布声明快照填充通用
            // 槽位（refresh 内 publish 单点）。
            WidgetDeclStore.shared.select(
                id, installed: installed,
                src: "bridge")
        default: break
        }
    }
}

// ── plugins_manage 插件管理（2026-12-28
// 缺口补齐 §8.2）：ops 维护层 + 两段提交
// （分发器令牌门）+ 宿主专属防套娃。
// install/update 仅商店索引件：索引条目
// → BridgePluginIndex.download（sha256
// 对账 + preview 验签/声明 + 全字段对账
// 单源）→ 权限 diff/换钥门 → store
// .install 单源落盘。首装无已装基线不算
// diff（有效集仍声明∩配对勾选，net/ai/
// 命令/触发/界面授权默认关不随装开启）；
// 更新任一权限面变更回
// plugin_permission_diff_confirmation_
// required、换钥回 store 既有
// plugin_key_change_confirmation_
// required，均须用户在扩展页 UI 确认，
// 桥面不代确认。侧载链接/文件导入、逐
// 插件授权勾选、secret 写入故意不开放
// （§8.1 矩阵），本面无此 op。
// uninstall/set_enabled 认 store 单源；
// set_current 认七族选择键单源（见上）；
// config_set 只认非密字段，整批校验零写
// 入语义认 ConfigStore.save，secret 键
// 在场整批拒 plugin_config_secret_ui_
// only（只回 hasValue 的读面不变）。
extension BridgePluginTools {
    static func pluginsManage(
        _ args: [String: Any],
        coordinator: BridgeCoordinator,
        source: String,
        completion: @escaping (
            Result<[String: Any], BridgeToolError>)
            -> Void) {
        if source.hasPrefix("plugin:") {
            completion(.failure(BridgeToolError(
                code: "scope_denied",
                message: "plugins_manage is "
                    + "host-only; plugins cannot "
                    + "manage plugins")))
            return
        }
        guard let op = args["op"] as? String,
              ["install", "update", "uninstall",
               "set_enabled", "config_set",
               "set_current"]
                .contains(op),
              let pluginId = args["pluginId"]
                as? String, !pluginId.isEmpty
        else {
            completion(.failure(.invalidParams(
                "op (install|update|uninstall|"
                + "set_enabled|config_set|"
                + "set_current) and "
                + "pluginId required")))
            return
        }
        guard let idem = args["idempotencyKey"]
                as? String, !idem.isEmpty
        else {
            completion(.failure(.invalidParams(
                "idempotencyKey required")))
            return
        }
        let store = BridgePluginStore.shared
        store.reload()
        let existing = store.installed.first(
            where: { $0.id == pluginId })
        func done(
            _ r: Result<[String: Any],
                         BridgeToolError>) {
            let code: String
            switch r {
            case .success: code = "ok"
            case .failure(let e): code = e.code
            }
            DiagLog.shared.log(
                code == "ok" ? .info : .warn,
                "PLUGIN manage op=\(op) "
                + "id=\(pluginId) code=\(code) "
                + "src=\(source)")
            completion(r)
        }
        func notFound() {
            done(.failure(BridgeToolError(
                code: "plugin_not_found",
                message: "plugin not installed: "
                    + pluginId)))
        }
        switch op {
        case "uninstall":
            guard existing != nil else {
                notFound(); return
            }
            store.uninstall(pluginId)
            done(.success([
                "op": op, "pluginId": pluginId,
                "installed": false,
            ]))
        case "set_enabled":
            guard let item = existing else {
                notFound(); return
            }
            guard let on = args["enabled"]
                    as? NSNumber,
                  String(cString: on.objCType) == "c"
            else {
                done(.failure(.invalidParams(
                    "enabled(bool) required")))
                return
            }
            store.setEnabled(pluginId, on.boolValue)
            done(.success([
                "op": op, "pluginId": pluginId,
                "version":
                    item.package.manifest.version,
                "enabled": on.boolValue,
            ]))
        case "set_current":
            // 样式/主题设为当前（ops+两段同门，
            // 不走 ui_drive 第四层、不驱动确认
            // 面）：只写选择键单源，权限勾选/
            // secret/侧载仍不开放。current 缺省
            // true；false=恢复该族默认（只清本
            // 件所指族选择键）。
            guard let item = existing else {
                notFound(); return
            }
            let want: Bool
            if let raw = args["current"] {
                guard let n = raw as? NSNumber,
                      String(cString: n.objCType)
                          == "c"
                else {
                    done(.failure(.invalidParams(
                        "current(bool) required")))
                    return
                }
                want = n.boolValue
            } else { want = true }
            let fams = styleFamilies(
                of: item, installed: store.installed)
            guard !fams.isEmpty else {
                done(.failure(BridgeToolError(
                    code: "plugin_not_style",
                    message: "plugin declares no "
                        + "style family: "
                        + pluginId)))
                return
            }
            if want, !item.enabled {
                done(.failure(BridgeToolError(
                    code: "plugin_disabled",
                    message: "disabled plugin "
                        + "cannot be current: "
                        + pluginId)))
                return
            }
            for fam in fams {
                styleSelect(
                    family: fam,
                    id: want ? pluginId : nil,
                    installed: store.installed)
            }
            var selected: [String: Any] = [:]
            for fam in fams {
                selected[fam] =
                    styleSelectedId(fam) ?? NSNull()
            }
            var out: [String: Any] = [
                "op": op, "pluginId": pluginId,
                "families": fams,
                "current": want,
                "selected": selected,
            ]
            if fams.contains("theme") {
                out["liveStyle"] =
                    ThemeLayoutStore.shared
                        .effectiveLive.encoded
            }
            done(.success(out))
        case "config_set":
            guard let item = existing else {
                notFound(); return
            }
            guard let values = args["values"]
                    as? [String: Any],
                  !values.isEmpty
            else {
                done(.failure(.invalidParams(
                    "values(object, non-empty) "
                    + "required")))
                return
            }
            let m = item.package.manifest
            var converted:
                [String: BridgePluginConfigDefault?]
                = [:]
            for (key, raw) in values {
                guard let field = m.config.first(
                    where: { $0.key == key })
                else {
                    // 未声明键整批拒（save 同口
                    // 径，先于任何写入）。
                    done(.failure(.invalidParams(
                        "plugin config key "
                        + "undeclared: " + key)))
                    return
                }
                if field.type == .secret {
                    done(.failure(BridgeToolError(
                        code: "plugin_config_secret_ui_only",
                        message: "secret config "
                            + "is UI-only and "
                            + "cannot be written "
                            + "or cleared via "
                            + "the bridge: " + key)))
                    return
                }
                if raw is NSNull {
                    converted[key] = .some(nil)
                } else if let s = raw as? String {
                    converted[key] = .string(s)
                } else if let n = raw as? NSNumber {
                    converted[key] =
                        String(cString: n.objCType)
                            == "c"
                        ? .boolean(n.boolValue)
                        : .number(n.doubleValue)
                } else {
                    done(.failure(.invalidParams(
                        "plugin config value "
                        + "invalid: " + key)))
                    return
                }
            }
            switch BridgePluginConfigStore.save(
                m, values: converted) {
            case .failure(let e):
                done(.failure(e))
            case .success(let r):
                done(.success([
                    "op": op, "pluginId": pluginId,
                    "saved": r.saved,
                    "cleared": r.cleared,
                    "missingRequired":
                        BridgePluginConfigStore
                            .missingRequired(m),
                ]))
            }
        default: // install / update
            if op == "update", existing == nil {
                notFound(); return
            }
            // 索引现读（真分页）：已加载命中直
            // 用，未加载认 slim.page 拉单页定位，
            // 不拿陈旧/空索引假报无此件、不拉全量。
            func withEntry(
                _ entry: BridgePluginIndexEntry
            ) {
                if !entry.hostGateSatisfied {
                    done(.failure(BridgeToolError(
                        code: "plugin_host_gate_unmet",
                        message: "plugin requires "
                            + "host API "
                            + entry.minHost)))
                    return
                }
                if let item = existing {
                    let cmp = BridgePluginIndex
                        .compareVersion(
                            entry.version,
                            item.package.manifest
                                .version)
                    if cmp <= 0 {
                        done(.failure(BridgeToolError(
                            code: cmp == 0
                                ? "plugin_already_installed"
                                : "plugin_downgrade_rejected",
                            message: "installed "
                                + item.package
                                    .manifest.version
                                + ", index "
                                + entry.version)))
                        return
                    }
                }
                BridgePluginIndex.download(
                    entry: entry,
                    scopes: coordinator.scopes
                ) { result in
                    switch result {
                    case .failure(let e):
                        done(.failure(e))
                    case .success(let pkg):
                        // 权限 diff 门（更新）：任
                        // 一权限面变更须 UI 确认
                        // 页呈现 diff 后由用户点
                        // 按，桥面回码拒不代确认。
                        if let item = existing {
                            let faces =
                                permissionDiffFaces(
                                    old: item.package
                                        .manifest,
                                    new: pkg.manifest)
                            if !faces.isEmpty {
                                done(.failure(
                                    BridgeToolError(
                                        code: "plugin_permission_diff_confirmation_required",
                                        message:
                                            "permission "
                                            + "diff ("
                                            + faces
                                                .joined(
                                                    separator:
                                                        ",")
                                            + ") requires "
                                            + "in-app UI "
                                            + "confirmation")))
                                return
                            }
                        }
                        // 换钥门认 store.install
                        // 单源（confirmKeyChange
                        // 恒 false，桥面不代确认
                        // 指纹）。
                        switch store.install(pkg) {
                        case .failure(let e):
                            done(.failure(e))
                        case .success:
                            done(.success([
                                "op": op,
                                "pluginId": pluginId,
                                "version": pkg
                                    .manifest.version,
                                "installed": true,
                                "enabled": true,
                                "update": existing
                                    != nil,
                            ]))
                        }
                    }
                }
            }
            // meta 在位先走 TTL 刷新口径；缺位由
            // resolve 自拉 meta，不双拉。
            if store.indexMeta != nil {
                store.refreshIndex()
            }
            store.resolveIndexEntry(id: pluginId) {
                result in
                switch result {
                case .failure(let e):
                    done(.failure(e))
                case .success(let entry):
                    withEntry(entry)
                }
            }
        }
    }

    /// 更新权限 diff 面清单（与安装确认页
    /// 呈现面同集）：工具/界面/联网域名/分
    /// 享/net 条目/附件/三期声明/配置 schema
    /// 任一变更即 diff。纯函数供锁负对照。
    static func permissionDiffFaces(
        old: BridgePluginManifest,
        new: BridgePluginManifest) -> [String] {
        var faces: [String] = []
        if Set(old.tools) != Set(new.tools) {
            faces.append("tools")
        }
        if Set(old.uiDrive) != Set(new.uiDrive) {
            faces.append("uiDrive")
        }
        if Set(old.network) != Set(new.network) {
            faces.append("network")
        }
        if Set(old.share) != Set(new.share) {
            faces.append("share")
        }
        if BridgePluginNet.canonicalSegment(old.net)
            != BridgePluginNet
                .canonicalSegment(new.net) {
            faces.append("net")
        }
        if old.attachments != new.attachments {
            faces.append("attachments")
        }
        if old.phase3.canonicalForm
            != new.phase3.canonicalForm {
            faces.append("phase3")
        }
        if BridgePluginConfigSchema
            .schemaHash(old.config)
            != BridgePluginConfigSchema
                .schemaHash(new.config) {
            faces.append("config")
        }
        return faces
    }
}

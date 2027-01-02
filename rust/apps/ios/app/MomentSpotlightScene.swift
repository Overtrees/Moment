// Spotlight 景判读与系统侧诊断（线 CM 自
// MomentSpotlight 拆分守 1000 行红线，线 CO
// 系统侧判别诊断同归本文件）：sys27-spotlight
// 景双通道判读+系统侧回执（签名身份/委托节
// 流回调/系统枚举/活动保存回执），索引机制
// 面在 MomentSpotlight。
import Foundation
import CoreSpotlight
import Intents

extension SpotlightIndexer {
    #if MOMENT_SIM_SCREENSHOTS
    /// 景判读（线 CJ/CL，sys27-spotlight 景）：
    /// 双通道查景篇——CSSearchQuery 认索引物化
    /// 面、CSUserQuery 认系统面同路；读回须认经
    /// 典标识原形与 title/textContent 逐字对账，
    /// 水合回供同账。每通道单试 8s 超时（模拟
    /// 器系统查询服务可能不回调，超时不堵重
    /// 试），detail 带可用性与各通道结果供定
    /// 性。回调主线程恰一次。
    func sceneProbe(
        id: String, title: String,
        done: @escaping (Bool, String) -> Void) {
        let avail = CSSearchableIndex
            .isIndexingAvailable()
        // 对照组（线 CJ 定性）：普通条目同路索
        // 引+回查——对照命中而景篇不命中=景篇物
        // 化面问题；对照亦不命中=模拟器索引管线
        // 不可查，景改认提交证据。
        let ctrlAttr = CSSearchableItemAttributeSet(
            contentType: .text)
        ctrlAttr.title = "雾淞桥对照组"
        let ctrlItem = CSSearchableItem(
            uniqueIdentifier: "sim-spotlight-control",
            domainIdentifier: Self.domain,
            attributeSet: ctrlAttr)
        enqueueOp { [weak self] in
            _ = try? await self?.searchIndex
                .indexSearchableItems([ctrlItem])
        }
        var cssHit: Bool?
        var uiHit: Bool?
        var ctrlHit: Bool?
        var hydrateOK: Bool?
        var readbackOK = false
        var found0 = "none"
        var finished = false
        func finish() {
            if finished { return }
            finished = true
            // 判读（线 CL）：读回面认经典标识原形
            // +title/textContent 逐字对账+水合回供
            // 同账——命名索引实物与系统回供面可
            // 证，不认提交回执单证。模拟器查询管
            // 线不可查时（对照组普通条目同路亦不
            // 命中，线 CJ 实证）读回面不存在，改
            // 认提交证据链：账本在位+投影与关联自
            // 检 attr=ok+条目提交回执 item-index=ok
            // +水合回供逐字对账四证齐备才 PASS，
            // detail 标 ev=submit 与读回面
            // ev=readback 分账。
            let queryOK = ((cssHit ?? false)
                || (uiHit ?? false)) && readbackOK
                && (hydrateOK ?? false)
            let submitOK = ctrlHit == false
                && indexed[id] != nil
                && sceneDiag.contains("attr=ok")
                && sceneDiag.contains(
                    "item-index=ok")
                && (hydrateOK ?? false)
            let ok = queryOK || submitOK
            done(ok,
                "avail=\(avail ? 1 : 0) "
                + "ledger=\(indexed[id] != nil ? 1 : 0) "
                + "diag=[\(sceneDiag)] "
                + "css=\(cssHit.map { $0 ? 1 : 0 } ?? -1) "
                + "ui=\(uiHit.map { $0 ? 1 : 0 } ?? -1) "
                + "ctrl=\(ctrlHit.map { $0 ? 1 : 0 } ?? -1) "
                + "hyd=\(hydrateOK.map { $0 ? 1 : 0 } ?? -1) "
                + "rb=\(readbackOK ? 1 : 0) "
                + "ev=\(queryOK ? "readback" : "submit") "
                + "f0=\(found0)")
        }
        func maybeFinish() {
            if cssHit != nil && uiHit != nil
                && ctrlHit != nil
                && hydrateOK != nil {
                finish()
            }
        }
        // 水合回供对账（线 CL）：系统索取面同路
        // 构造，标识原形+标题+正文逐字认景篇。
        Task { [weak self] in
            let items = await self?
                .hydrationItems(ids: [id]) ?? []
            let ok = items.contains {
                $0.uniqueIdentifier == id
                    && $0.attributeSet.title == title
                    && ($0.attributeSet.textContent?
                        .contains("系统搜索面判读")
                        ?? false)
            }
            DispatchQueue.main.async {
                hydrateOK = ok
                maybeFinish()
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8) {
            if hydrateOK == nil {
                hydrateOK = false
                maybeFinish()
            }
        }
        // 对照组回查
        let cctx = CSSearchQueryContext()
        cctx.fetchAttributes = ["title"]
        let cq = CSSearchQuery(
            queryString: "title == \"*雾淞桥对照组*\"",
            queryContext: cctx)
        var cFound: [String] = []
        cq.foundItemsHandler = { hits in
            cFound.append(contentsOf:
                hits.map(\.uniqueIdentifier))
        }
        cq.completionHandler = { _ in
            DispatchQueue.main.async {
                ctrlHit = cFound.contains(
                    "sim-spotlight-control")
                maybeFinish()
            }
        }
        cq.start()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8) {
            if ctrlHit == nil {
                ctrlHit = cFound.contains(
                    "sim-spotlight-control")
                maybeFinish()
            }
        }
        // CSSearchQuery 通道（线 CL 读回对账：
        // fetch title+textContent，命中条目认经
        // 典标识原形且两字段逐字认景篇真值）
        let sctx = CSSearchQueryContext()
        sctx.fetchAttributes = ["title", "textContent"]
        let token = title
            .replacingOccurrences(of: "\"", with: "")
            .replacingOccurrences(of: "\\", with: "")
        let sq = CSSearchQuery(
            queryString: "title == \"*\(token)*\"",
            queryContext: sctx)
        var sFound: [(id: String, title: String?)] = []
        var sText: String?
        sq.foundItemsHandler = { hits in
            sFound.append(contentsOf: hits.map {
                ($0.uniqueIdentifier,
                 $0.attributeSet.title)
            })
            if sText == nil {
                sText = hits.first {
                    $0.uniqueIdentifier == id
                }?.attributeSet.textContent
            }
        }
        func settleCSS() {
            cssHit = sFound.contains {
                $0.id == id || $0.title == title
            }
            if let first = sFound.first {
                found0 = "\(first.id)|"
                    + "\(first.title ?? "-")"
            }
            readbackOK = sFound.contains {
                $0.id == id && $0.title == title
            } && (sText?.contains(
                "系统搜索面判读") ?? false)
            maybeFinish()
        }
        sq.completionHandler = { _ in
            DispatchQueue.main.async { settleCSS() }
        }
        sq.start()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8) {
            if cssHit == nil { settleCSS() }
        }
        // CSUserQuery 通道
        let ctx = CSUserQueryContext()
        ctx.fetchAttributes = ["title"]
        let query = CSUserQuery(
            userQueryString: title,
            userQueryContext: ctx)
        var found: [(id: String, title: String?)] = []
        query.foundItemsHandler = { hits in
            found.append(contentsOf: hits.map {
                ($0.uniqueIdentifier,
                 $0.attributeSet.title)
            })
        }
        func settleUI() {
            uiHit = found.contains {
                $0.id == id || $0.title == title
            }
            maybeFinish()
        }
        query.completionHandler = { [weak self] _ in
            DispatchQueue.main.async {
                self?.liveQueries.removeAll {
                    $0 === query
                }
                settleUI()
            }
        }
        liveQueries.append(query)
        query.start()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8) {
            if uiHit == nil { settleUI() }
        }
    }
    #endif
}

extension SpotlightIndexer {
    // ── 系统侧判别诊断（线 CO）────────────────
    // 判据写死：委托被系统调起或 activity-save
    // 出现且 sysenum 含条目=系统已登记，问题在
    // 呈现面；三件系统回执全无=系统未登记，问
    // 题在注册触发面。自查探针不作系统面判据。

    /// 签名身份留痕（线 CO）：真机日志逐项读重
    /// 签后身份面——bundle 标识与安装态描述文
    /// 件（embedded.mobileprovision）内的
    /// TeamIdentifier / application-identifier
    /// 对账，索引归属与系统登记认此身份；买证
    /// 重签改动 bundle 或丢 application-id 时本
    /// 行直接显形，不再靠推断判签名格。描述文
    /// 件为 CMS 签名包裹的 plist，截取 plist
    /// 段解析；无描述文件（ad-hoc/巨魔类安装）
    /// 记 profile=none。
    /// 二进制实签 application-identifier（线
    /// CP）：描述文件内的 appid 是授权面，二进制
    /// 实际签入的 entitlement 才是系统认的身份
    /// 面——全能签类重签可使两面分叉（201 真机
    /// profile appid 后缀 app.tiger4240.
    /// lychee1720 与 bundle com.canopies.
    /// moment 不一致），只读 profile 会误判身份
    /// 格。读本进程可执行文件的代码签名
    /// entitlements 槽（Mach-O LC_CODE_SIGNATURE
    /// → CS_SuperBlob CSSLOT_ENTITLEMENTS XML
    /// plist），与 profile 面同行对账：signed
    /// 后缀与 bundle 一致=身份对齐、profile 异
    /// 名只是授权面留痕；signed 后缀异名=系统
    /// 身份与 LaunchServices bundle 分叉，索引
    /// 归属与内容提供方登记认分叉身份。纯
    /// Foundation 解析不依赖 Security 模块面
    /// （Linux 工具链 SDK 无 SecTask 声明）。
    static func signedAppID() -> String {
        signedEntitlements()[
            "application-identifier"]
            as? String ?? "none"
    }

    /// 实签 entitlements 全集（线 J 泛化：原
    /// signedAppID 只取 application-identifier
    /// 一键，Siri 授权守卫需同源读
    /// com.apple.developer.siri 是否实签在位，
    /// 故解析面整替为全集、signedAppID 退为
    /// 取键包装，identity 行口径逐字不变）。
    static func signedEntitlements()
        -> [String: Any] {
        guard let exe = Bundle.main.executableURL,
              let data = try? Data(contentsOf: exe),
              data.count > 32 else { return [:] }
        func u32le(_ off: Int) -> UInt32 {
            data.withUnsafeBytes {
                $0.loadUnaligned(
                    fromByteOffset: off,
                    as: UInt32.self)
            }.littleEndian
        }
        func u32be(_ off: Int) -> UInt32 {
            data.withUnsafeBytes {
                $0.loadUnaligned(
                    fromByteOffset: off,
                    as: UInt32.self)
            }.bigEndian
        }
        // Mach-O 64 头：magic + ncmds（offset 16）
        guard u32le(0) == 0xfeedfacf else {
            return [:]
        }
        let ncmds = Int(u32le(16))
        var off = 32
        var sigOff = 0
        var sigSize = 0
        for _ in 0..<ncmds {
            guard off + 8 <= data.count else {
                return [:]
            }
            let cmd = u32le(off)
            let size = Int(u32le(off + 4))
            guard size >= 8 else { return [:] }
            if cmd == 0x1d {  // LC_CODE_SIGNATURE
                sigOff = Int(u32le(off + 8))
                sigSize = Int(u32le(off + 12))
                break
            }
            off += size
        }
        guard sigOff > 0, sigSize > 12,
              sigOff + sigSize <= data.count,
              u32be(sigOff) == 0xfade0cc0
        else { return [:] }
        // CS_SuperBlob（大端）：count 后为
        // (type, offset) 索引对，找
        // CSSLOT_ENTITLEMENTS=5。
        let count = Int(u32be(sigOff + 8))
        for i in 0..<count {
            let eOff = sigOff + 12 + i * 8
            guard eOff + 8 <= data.count else {
                return [:]
            }
            guard u32be(eOff) == 5 else { continue }
            let blobOff = sigOff + Int(u32be(eOff + 4))
            guard blobOff + 8 <= data.count,
                  u32be(blobOff) == 0xfade7171
            else { return [:] }
            let blobLen = Int(u32be(blobOff + 4))
            let xmlStart = blobOff + 8
            let xmlLen = blobLen - 8
            guard xmlLen > 0,
                  xmlStart + xmlLen <= data.count,
                  let obj = try? PropertyListSerialization
                    .propertyList(
                        from: data.subdata(
                            in: xmlStart
                                ..< xmlStart + xmlLen),
                        options: [], format: nil),
                  let dict = obj as? [String: Any]
            else { return [:] }
            return dict
        }
        return [:]
    }

    static func identityDiag() -> String {
        let bundle = Bundle.main.bundleIdentifier
            ?? "?"
        let signed = signedAppID()
        guard let path = Bundle.main.path(
            forResource: "embedded",
            ofType: "mobileprovision"),
            let data = try? Data(
                contentsOf: URL(
                    fileURLWithPath: path))
        else {
            return "bundle=\(bundle) "
                + "profile=none appid=none "
                + "signed=\(signed)"
        }
        let text = String(decoding: data,
                          as: UTF8.self)
        guard let start = text.range(of: "<?xml"),
              let end = text.range(of: "</plist>"),
              let plistData = String(
                  text[start.lowerBound
                      ..< end.upperBound])
                  .data(using: .utf8),
              let obj = try? PropertyListSerialization
                  .propertyList(
                      from: plistData,
                      options: [], format: nil),
              let dict = obj as? [String: Any]
        else {
            return "bundle=\(bundle) "
                + "profile=unparsed appid=none "
                + "signed=\(signed)"
        }
        let team = (dict["TeamIdentifier"]
            as? [String])?.first ?? "?"
        let ent = dict["Entitlements"]
            as? [String: Any]
        let appID = ent?["application-identifier"]
            as? String ?? "none"
        return "bundle=\(bundle) "
            + "profile=present team=\(team) "
            + "appid=\(appID) signed=\(signed)"
    }


    /// 系统节流回调（线 CO 系统侧回执）：系统
    /// 因资源约束节流索引时调起 delegate——本
    /// 回调由系统发起，出现即证明系统已登记本
    /// app 并在调度其索引（判据见文件头系统侧
    /// 判别诊断段）。
    func searchableIndexDidThrottle(
        _ searchableIndex: CSSearchableIndex) {
        DiagLog.shared.log(.info,
            "SYS27 spotlight delegate-callback "
            + "kind=throttle state=on src=sys27")
    }

    func searchableIndexDidFinishThrottle(
        _ searchableIndex: CSSearchableIndex) {
        DiagLog.shared.log(.info,
            "SYS27 spotlight delegate-callback "
            + "kind=throttle state=off src=sys27")
    }

    /// 系统枚举回执（线 CO 立、线 CP 根治）：
    /// 枚举系统实际持有的条目标识全集，与 app
    /// 账本对账——sys 为系统持有数、missing 为
    /// 账本认已索引而系统无、extra 为系统有而
    /// 账本无（活动自带条目等），donated 认最
    /// 近捐赠篇在系统集内。iOS 27.2 SDK 的
    /// CSSearchableIndex 无
    /// fetchAllSearchableItemIdentifiers，以
    /// CSSearchQuery 枚举替代（查询走系统索引
    /// 存储、返回系统持有集，与按标题探针的命
    /// 中判读分账）。
    /// 查询式根治（线 CP，201 真机定因）：
    /// CSSearchQuery 查询串认属性谓词形
    /// （attributeName operator value，官方
    /// 《Searching for information in your
    /// app》），裸通配 "*" 不是合法谓词——201
    /// 日志 sysenum 全程
    /// CSSearchQueryErrorDomain Code=-2002
    /// （CSSearchQueryErrorCodeInvalidQuery，
    /// SDK 头文件定性）即此因，sys=0
    /// missing=29 是诊断自身查错面、不是系统
    /// 持有集证据。枚举谓词改 title 通配等值
    /// （条目 title 恒非空，属性自检同账），与
    /// 三探针同形只差通配全集。8s 超时结算认
    /// err=timeout 显式标记，不再以 err=nil
    /// 掩盖未完成（201 日志曾出现超时假
    /// nil）。提交记账后系统处理有秒级窗口，
    /// 故枚举两轮（即时+3s 复核）分处理窗与真
    /// 缺席；二轮 missing>0 且查询无误即账本
    /// 与系统持有集分叉，触发有界自愈（判据
    /// 认系统回执，线 CP 用户裁定③）；二轮
    /// missing=0 即系统回执确认收敛，自愈轮次
    /// 清零。
    /// 升级延迟复验（线 CR）：版本重置的
    /// deleteAll 可能超时晚到并在索引收敛后抹
    /// 除条目（203 覆盖升级真机实证 named=
    /// timeout 后同会话条目消失）；重置后首轮
    /// 索引成功排两轮延迟系统枚举，missing>0
    /// 经既有分叉自愈整集补供，收敛即止。
    func scheduleResetReverify() {
        for delay in [25.0, 90.0] {
            queue.asyncAfter(
                deadline: .now() + delay) {
                [weak self] in
                DiagLog.shared.log(.info,
                    "SYS27 spotlight reverify "
                    + "delay=\(Int(delay)) src=sys27")
                self?.systemEnumeration(round: 1)
            }
        }
    }

    func systemEnumeration(round: Int) {
        let ctx = CSSearchQueryContext()
        ctx.fetchAttributes = ["title"]
        let query = CSSearchQuery(
            queryString: "title == \"*\"",
            queryContext: ctx)
        var ids: [String] = []
        var settled = false
        func settle(errorText: String) {
            if settled { return }
            settled = true
            queue.async { [weak self] in
                guard let self else { return }
                self.liveEnumQueries.removeAll {
                    $0 === query
                }
                self.loadLedgerLocked()
                let sysSet = Set(
                    ids.map(Self.memoID(from:)))
                let ledgerSet = Set(self.indexed.keys)
                let missing = ledgerSet
                    .subtracting(sysSet).count
                let extra = sysSet
                    .subtracting(ledgerSet).count
                let donated = self.lastDonatedID.map {
                    sysSet.contains($0) ? 1 : 0
                } ?? -1
                DiagLog.shared.log(.info,
                    "SYS27 spotlight sysenum "
                    + "round=\(round) sys=\(ids.count) "
                    + "ledger=\(ledgerSet.count) "
                    + "missing=\(missing) "
                    + "extra=\(extra) "
                    + "donated=\(donated) "
                    + "err=\(errorText) "
                    + "src=sys27")
                if round == 1 {
                    self.queue.asyncAfter(
                        deadline: .now() + 3) {
                        [weak self] in
                        self?.systemEnumeration(round: 2)
                    }
                } else if errorText == "nil" {
                    if missing > 0 {
                        self.healIfLedgerDiverged(
                            source: "sysenum")
                    } else {
                        self.noteSystemEnumConverged()
                    }
                }
            }
        }
        query.foundItemsHandler = { hits in
            ids.append(contentsOf:
                hits.map(\.uniqueIdentifier))
        }
        query.completionHandler = { error in
            settle(errorText: error.map {
                String(describing: $0)
            } ?? "nil")
        }
        liveEnumQueries.append(query)
        query.start()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8) {
            settle(errorText: "timeout")
        }
    }


    /// 活动保存回执（线 CO 系统侧回执）：系统
    /// 保存当前活动时调起——本回调由系统发起，
    /// activity-save 行出现即证明系统已消费捐
    /// 赠活动（与 app 侧 activity-donate 行分
    /// 账）；捐赠后无此行=系统未消费活动，问题
    /// 在注册触发面（判据见文件头系统侧判别诊
    /// 断段）。
    func userActivityWillSave(
        _ userActivity: NSUserActivity) {
        DiagLog.shared.log(.info,
            "SYS27 spotlight activity-save "
            + "id=\(userActivity.persistentIdentifier ?? "?") "
            + "src=sys27")
    }

    /// 活动续接回执（线 CO）：活动在其他设备
    /// 被续接时系统调起，出现即证明活动已进系
    /// 统活动面并被回读。
    func userActivityWasContinued(
        _ userActivity: NSUserActivity) {
        DiagLog.shared.log(.info,
            "SYS27 spotlight activity-continued "
            + "id=\(userActivity.persistentIdentifier ?? "?") "
            + "src=sys27")
    }

    // ── 批量提交与手动诊断（线 CP 自
    // MomentSpotlight 拆分守 1000 行红线）：
    // 防抖批量提交/落盘批量点/手动探针/分叉
    // 自愈单点/愈合重索引，索引机制面在
    // MomentSpotlight。
    /// 防抖批量提交（线 CP 用户裁定⑤）：编辑期
    /// 写漏斗每落盘一拍即触发本路，旧 1.5s 窗
    /// 在连续编辑下仍逐拍出 index-run（201 日
    /// 志 18:14:07–18:14:23 六轮 index-run+
    /// 探针穿插实证）。防抖窗放宽至 5s 且只认
    /// 最新快照：编辑过程零提交，停笔 5s 或离
    /// 开编辑器/退后台（flushIndex）才批量提
    /// 交一次。差分语义不变（账本戳差分），提
    /// 交点后移不丢更新——待提交快照恒认最新
    /// 全量集。
    func scheduleIndex(memos: [MemoItem],
                       complete: Bool = true) {
        let live = memos.filter {
            $0.deletedAtMs == nil
        }
        // 待提交快照只在索引队列内读写（调用面
        // 线程不一，串行队列定序防竞态）。
        queue.async { [weak self] in
            self?.pendingLive = live
            self?.pendingComplete = complete
        }
        work?.cancel()
        let item = DispatchWorkItem { [weak self] in
            guard let self,
                  let pending = self.pendingLive
            else { return }
            self.pendingLive = nil
            self.index(live: pending,
                       complete: self.pendingComplete)
        }
        work = item
        queue.asyncAfter(
            deadline: .now() + 5, execute: item)
    }

    /// 立即批量提交（线 CP）：离开编辑器与退后
    /// 台的落盘批量点——取消防抖窗、认待提交最
    /// 新快照立即索引；无待提交时零动作不记
    /// 行。src 认触发面（editor-exit/background）
    /// 供日志判读提交点。
    func flushIndex(src: String) {
        queue.async { [weak self] in
            guard let self,
                  let pending = self.pendingLive
            else { return }
            self.work?.cancel()
            self.work = nil
            self.pendingLive = nil
            DiagLog.shared.log(.info,
                "SYS27 spotlight flush src=\(src) "
                + "live=\(pending.count)")
            self.index(live: pending,
                       complete: self.pendingComplete)
        }
    }

    /// 手动诊断探针（线 CP 用户裁定③⑤）：诊断
    /// 页按钮触发——身份留痕重记+三探针+系统
    /// 枚举一轮全出，判读认系统回执面
    /// （sysenum/activity-save/委托回调），探
    /// 针行只作诊断留痕、不再承载验收语义。
    func runDiagnosticProbes(memos: [MemoItem]) {
        let live = memos.filter {
            $0.deletedAtMs == nil
        }
        queue.async { [weak self] in
            guard let self else { return }
            self.installDelegateLocked()
            DiagLog.shared.log(.info,
                "SYS27 spotlight probe-manual "
                + "src=diag-view")
            DiagLog.shared.log(.info,
                "SYS27 spotlight identity "
                + Self.identityDiag() + " src=sys27")
            self.selfQuery(live: live)
            self.systemEnumeration(round: 1)
        }
    }

    /// 分叉自愈单点（线 CP）：系统回执
    /// （sysenum）或诊断探针证伪账本时失效整
    /// 集补供，有界三轮；source 认触发面供判读
    /// 分叉来源。
    func healIfLedgerDiverged(source: String) {
        queue.async { [weak self] in
            guard let self else { return }
            if self.healRounds < 3 {
                self.healRounds += 1
                DiagLog.shared.log(.warn,
                    "SYS27 spotlight heal-trigger "
                    + "src=\(source) "
                    + "round=\(self.healRounds)")
                self.healIndex()
            } else {
                DiagLog.shared.log(.warn,
                    "SYS27 spotlight heal "
                    + "exhausted src=\(source)")
            }
        }
    }

    /// 系统收敛回执（线 CP）：sysenum 二轮
    /// missing=0 即系统持有集与账本一致，自愈
    /// 轮次清零——收敛判据认系统回执，不认探
    /// 针命中。
    func noteSystemEnumConverged() {
        queue.async { [weak self] in
            self?.healRounds = 0
        }
    }


    /// 愈合重索引（线 CM）：账本失效后以最新快
    /// 照整集补供——迟到清理抹掉条目时账本若仍
    /// 认已索引，差分恒零、愈合空转（198 真机
    /// 实证）。失效即全量 changed，补供不依赖
    /// 清理是否晚到。
    func healIndex() {
        queue.async { [weak self] in
            guard let self else { return }
            self.loadLedgerLocked()
            self.indexed.removeAll()
            self.persistLedgerLocked()
            DiagLog.shared.log(.info,
                "SYS27 spotlight heal "
                + "round=\(self.healRounds) "
                + "src=sys27")
            self.index(live: self.lastLive,
                       complete: self.lastComplete)
        }
    }
    /// 索引自查（线 BR）：全量索引成功后以最近
    /// 修改的活笔记标题回查，Diag 记 found/hit
    /// ——日志面可分「条目不在索引」（found=0，
    /// 索引链故障）与「在索引但系统搜索不浮出」
    /// （hit=1，系统面/设置面问题），不再靠猜。
    /// 双探针（线 CF）：CSSearchQuery 认 app 索
    /// 引物化面，CSUserQuery 认系统搜索同路查
    /// 询（词法+语义+排序）。
    /// 探针命中判读（线 CL）：经典条目标识认
    /// memo.id 原形；复合标识与标题逐字等两式
    /// 保留作迁移期旧物化面兼容判读。日志记首
    /// 条 identifier+title，判读面可复算。
    private static func probeHit(
        found: [(id: String, title: String?)],
        probe: MemoItem) -> Bool {
        found.contains {
            $0.id == probe.id
                || $0.id.hasSuffix(probe.id)
                || $0.title == probe.systemTitle
        }
    }

    private static func probeFound0(
        _ found: [(id: String, title: String?)])
        -> String {
        guard let first = found.first else {
            return "f0=none"
        }
        return "f0=\(first.id)|\(first.title ?? "-")"
    }

    func selfQuery(live: [MemoItem]) {
        guard let probe = live
            .filter({ !$0.systemTitle.isEmpty })
            .max(by: {
                $0.updatedDate < $1.updatedDate
            }) else { return }
        uiQuery(probe: probe)
        entityProbe(probe: probe)
        let token = probe.systemTitle
            .replacingOccurrences(of: "\"", with: "")
            .replacingOccurrences(of: "\\", with: "")
        guard !token.isEmpty else { return }
        let ctx = CSSearchQueryContext()
        ctx.fetchAttributes = ["title"]
        let query = CSSearchQuery(
            queryString: "title == \"*\(token)*\"",
            queryContext: ctx)
        var found: [(id: String, title: String?)] = []
        query.foundItemsHandler = { items in
            found.append(contentsOf: items.map {
                ($0.uniqueIdentifier,
                 $0.attributeSet.title)
            })
        }
        query.completionHandler = { [weak self] e in
            let hit = Self.probeHit(
                found: found, probe: probe)
            DiagLog.shared.log(.info,
                "SYS27 spotlight selfquery "
                + "found=\(found.count) "
                + "hit=\(hit ? 1 : 0) "
                + Self.probeFound0(found) + " "
                + "err=\(String(describing: e)) "
                + "src=sys27")
            // 账本真值自愈（线 CM 立、线 CP 改判
            // 据）：探针查无探针篇即诊断发现账本
            // 与索引分叉（迟到清理抹除/系统丢索
            // 引），经分叉自愈单点失效整集补供；
            // 收敛清零认 sysenum 系统回执（线
            // CP），探针命中不再清零轮次、不再承
            // 载验收语义。
            if !hit {
                self?.healIfLedgerDiverged(
                    source: "probe")
            }
        }
        query.start()
    }

    /// 系统搜索面探针（线 CF）：以探针篇标题作
    /// 用户查询走 CSUserQuery（系统下拉搜索同
    /// 路：词元匹配+排序+语义），hit=1 才证条
    /// 目在系统面可达；selfquery hit=1 而
    /// uiquery hit=0 即系统面注册/词元面故障。
    private func uiQuery(probe: MemoItem) {
        let ctx = CSUserQueryContext()
        ctx.fetchAttributes = ["title"]
        let query = CSUserQuery(
            userQueryString: probe.systemTitle,
            userQueryContext: ctx)
        var found: [(id: String, title: String?)] = []
        query.foundItemsHandler = { items in
            found.append(contentsOf: items.map {
                ($0.uniqueIdentifier,
                 $0.attributeSet.title)
            })
        }
        query.completionHandler = { [weak self] e in
            DispatchQueue.main.async {
                self?.liveQueries.removeAll {
                    $0 === query
                }
            }
            DiagLog.shared.log(.info,
                "SYS27 spotlight uiquery "
                + "found=\(found.count) "
                + "hit=\(Self.probeHit(found: found, probe: probe) ? 1 : 0) "
                + Self.probeFound0(found) + " "
                + "err=\(String(describing: e)) "
                + "src=sys27")
        }
        liveQueries.append(query)
        query.start()
    }

    /// 经典面物化探针（线 CJ/CL/CN）：用户查询
    /// 命中即条目已物化进系统索引（线 CN 起条
    /// 目为纯经典面，探针名保留 entityprobe 供
    /// 日志口径连续）。真机日志认 item-index
    /// err=nil + entityprobe hit=1 + uiquery
    /// hit=1 三行，系统面浮出另认设置注册与下
    /// 拉实证（CN 定因报告新判据）。
    private func entityProbe(probe: MemoItem) {
        guard #available(iOS 18.0, *) else { return }
        let ctx = CSUserQueryContext()
        ctx.fetchAttributes = ["title"]
        let query = CSUserQuery(
            userQueryString: probe.systemTitle,
            userQueryContext: ctx)
        var found: [(id: String, title: String?)] = []
        query.foundItemsHandler = { items in
            found.append(contentsOf: items.map {
                ($0.uniqueIdentifier,
                 $0.attributeSet.title)
            })
        }
        query.completionHandler = { [weak self] e in
            DispatchQueue.main.async {
                self?.liveQueries.removeAll {
                    $0 === query
                }
            }
            DiagLog.shared.log(.info,
                "SYS27 spotlight entityprobe "
                + "found=\(found.count) "
                + "hit=\(Self.probeHit(found: found, probe: probe) ? 1 : 0) "
                + Self.probeFound0(found) + " "
                + "err=\(String(describing: e)) "
                + "src=sys27")
        }
        liveQueries.append(query)
        query.start()
    }

}

// ── Siri 授权（线 J，用户 2026-12-22 裁定引入、
// 不造成异常回归）：INPreferences 授权面与
// AppShortcuts 短语面是两套注册表——短语调用
// 不依赖 Siri 授权（194 真机三句已通），授权
// 只登记 SiriKit 面（设置「通过 Siri 请求使
// 用」开关）。Apple 口径：授权成功须 Siri
// capability（com.apple.developer.siri 实签
// entitlement）+ NSSiriUsageDescription；
// 无 capability 时 INPreferences 调用抛异常
// 崩溃。故触发点收权限中心点按（不打扰冷启
// 与核心路径、与权限页点按才请求口径同），
// 且调用前以实签 entitlements 守卫：不在位
// 恒 unavailable、绝不触 INPreferences（现行
// 全能签2 profile 未证覆盖 Siri entitlement，
// Moment.entitlements 不预加该键防装机回归；
// profile 确认覆盖后同批加键激活，守卫自动
// 放行）。拒绝/受限/未定/已授权全分支映射
// PermStatus 呈现，决策行带 src。
enum SiriAuth {
    /// Siri capability 是否实签在位（认二进制
    /// entitlements 槽真值，不认 profile 授权
    /// 面——系统判据同此面）。
    static var entitlementPresent: Bool {
        SpotlightIndexer.signedEntitlements()[
            "com.apple.developer.siri"]
            as? Bool == true
    }

    private static func map(
        _ s: INSiriAuthorizationStatus
    ) -> PermStatus {
        switch s {
        case .authorized: return .granted
        case .denied: return .denied
        case .restricted: return .restricted
        case .notDetermined:
            return .notDetermined
        @unknown default: return .notDetermined
        }
    }

    /// 状态真读：无 capability 不触系统面
    /// （状态读 API 同抛异常），
    /// 如实 unavailable；决策行记 entitlement
    /// 与结果，src=settings-perm（唯一消费方
    /// 权限中心）。
    static func status() -> PermStatus {
        guard entitlementPresent else {
            DiagLog.shared.log(.info,
                "SYS27 siri-auth status=unavailable"
                + " entitlement=0 src=settings-perm")
            return .unavailable
        }
        let s = map(INPreferences
            .siriAuthorizationStatus())
        DiagLog.shared.log(.info,
            "SYS27 siri-auth status=\(s.token)"
            + " entitlement=1 src=settings-perm")
        return s
    }

    /// 点按请求：守卫同 status；系统弹窗只在
    /// notDetermined 时出现（已拒绝/受限系统
    /// 不再弹，回调回现状态如实呈现）。回调
    /// 队列不定，收口回主线程再交消费方。
    static func request(
        _ done: @escaping (PermStatus) -> Void
    ) {
        guard entitlementPresent else {
            DiagLog.shared.log(.info,
                "SYS27 siri-auth request=skipped"
                + " entitlement=0 src=settings-perm")
            done(.unavailable)
            return
        }
        INPreferences.requestSiriAuthorization {
            status in
            let s = map(status)
            DiagLog.shared.log(.info,
                "SYS27 siri-auth request=\(s.token)"
                + " entitlement=1 src=settings-perm")
            DispatchQueue.main.async { done(s) }
        }
    }
}

// ── SiriKit 笔记域登记（320 真机：Siri 短句
// 命中通过、设置详情仍无「通过 Siri 请求
// 使用」开关）。定因分面：AppShortcuts 短语
// 面不需 Siri entitlement、命中只证短语面；
// 设置开关认 SiriKit 请求面登记——官方口径
// 须 Siri capability 实签 + NSSiriUsage
// Description + INIntentsSupported 声明应用
// 支持的 SiriKit intent + handlerFor 交处理
// 者。前三件中声明面缺失（Info.plist 无
// INIntentsSupported、委托无 handlerFor），
// 系统无 SiriKit 请求面可登记，开关不出现。
// 补笔记域 INCreateNoteIntent 应用内处理
// （iOS 14+ in-app handling，不加扩展）：
// 内容经 SystemNoteBridge create 漏斗同
// AppIntent 路，不开第二写通道。类型 iOS
// 27 标 deprecated（官方指引迁 Notes
// AppSchema 域，宏插件不在 Linux 链、手动
// 展开未证），现行 SDK 仍在席可用。
final class SiriNoteIntentHandler: NSObject,
    INCreateNoteIntentHandling {
    func handle(
        intent: INCreateNoteIntent,
        completion: @escaping (
            INCreateNoteIntentResponse) -> Void) {
        let title = intent.title?.spokenPhrase
        let body = (intent.content
            as? INTextNoteContent)?.text
        let text = [title, body]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: "\n")
        SystemNoteBridge.shared.enqueue(
            .create(text: text.isEmpty ? nil : text))
        DiagLog.shared.log(.info,
            "SYS27 sirikit create-note chars="
            + "\(text.count) src=sirikit")
        completion(INCreateNoteIntentResponse(
            code: .success, userActivity: nil))
    }
}

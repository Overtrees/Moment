// 解析与持久化（上帝文件第二轮拆分自
// MomentLibrary.swift 迁出，纯搬移零行为变更）：
// Library extension——parse/persist/新建/附件/校验。
// 存储属性恒住 MomentLibrary.swift 类体（extension
// 不能含存储属性），本文件只含方法与计算属性。
import Foundation
import SwiftUI
import UIKit

extension Library {
    /// 列表序单点（audit_full_20261129 B-9）：置顶
    /// 优先、其余按 updatedAt 的解析时刻降序。旧形
    /// 态按 ISO 字符串字面降序——带/不带毫秒、Z 与
    /// 时区偏移混排时字符串序 ≠ 时间序（导入/Web
    /// 同步数据格式不齐即触发，归组与组内序同吃此
    /// 序）。解析失败回退字符串比较兜底（相对序仍
    /// 确定）。parse 与撤销回列表共用此点。
    static func memoOrder(_ a: MemoItem,
                          _ b: MemoItem) -> Bool {
        if a.pinned != b.pinned { return a.pinned }
        let da = Clock.parseISO(a.updatedAt)
        let db = Clock.parseISO(b.updatedAt)
        if let da, let db, da != db { return da > db }
        return a.updatedAt > b.updatedAt
    }

    /// 无 id 记录的确定性身份（audit_full_20261129
    /// B-10）：旧形态每次 load 随机 UUID——行身份、
    /// 待删集、注册表键全部漂移，落盘即换篇。改按
    /// 内容（排序键序列化）的 FNV-1a 哈希派生：同
    /// 内容恒同 id、跨重载稳定。
    static func derivedId(for memo: [String: Any])
        -> String {
        guard let data = try? JSONSerialization.data(
            withJSONObject: memo, options: [.sortedKeys]),
              let s = String(data: data, encoding: .utf8)
        else { return "det-0" }
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in s.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return "det-\(String(hash, radix: 16))"
    }

    /// 双形兼容：现行包装形 {"memos":[...],
    /// "quarantined":n} 与旧数组形（隔离数恒 0）。
    /// 本体解析失败按空集收口（显示面口径）；须区
    /// 分失败与真空的消费方走 parseStrict。
    static func parse(_ json: String)
        -> (items: [MemoItem], quarantined: Int) {
        parseStrict(json) ?? ([], 0)
    }

    /// parse 的可失败形（audit_full_20261129
    /// E-7）：JSON 本体解析失败返回 nil，与真空库
    /// 分开。旧补入支吃 parse 的「失败即空集」曾
    /// 让 existing 恒空 → 种子全量 upsert 覆盖用
    /// 户已改的 demo 篇（静默回滚）；补入支已退
    /// 役（2026-12-02 非空零播种），本区分仍是
    /// 指南刷新等消费方的判据纪律。
    static func parseStrict(_ json: String)
        -> (items: [MemoItem], quarantined: Int)? {
        guard let (arr, quarantined) = parseRawArray(json)
        else { return nil }
        var items = arr.map { makeItem($0) }
        items.sort(by: Self.memoOrder)
        return (items, quarantined)
    }

    /// 原始字典阵解析（fix_scroll_arch_debt D3
    /// 分阶共用）：JSON 本体 → 备忘原始字典阵 +
    /// 隔离数；本体失败回 nil（与 parseStrict
    /// 的失败口径同源）。parseStrict 与分阶
    /// reload 同源于此，解析口径全仓一份。
    static func parseRawArray(_ json: String)
        -> (raws: [[String: Any]], quarantined: Int)? {
        guard let data = json.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(
                with: data) else { return nil }
        if let wrap = obj as? [String: Any],
           let m = wrap["memos"] as? [[String: Any]] {
            return (m, wrap["quarantined"] as? Int ?? 0)
        }
        if let a = obj as? [[String: Any]] {
            return (a, 0)
        }
        return nil
    }

    /// 单篇原始字典 → MemoItem（parseStrict 的
    /// map 本体逐字迁出，分阶两段同源调用）。
    static func makeItem(_ m: [String: Any]) -> MemoItem {
        MemoItem(
            id: m["id"] as? String
                ?? Self.derivedId(for: m),
            title: m["title"] as? String ?? "",
            pinned: m["pinned"] as? Bool ?? false,
            locked: m["locked"] as? Bool ?? false,
            createdAt: m["createdAt"] as? String ?? "",
            updatedAt: m["updatedAt"] as? String ?? "",
            blocks: (m["doc"] as? [[String: Any]] ?? [])
                .map { BlockState(node: $0) },
            raw: m)
    }

    /// 原始字典序（memoOrder 的字典形）：分阶
    /// reload 先按本序排原始阵再分段建 Item——
    /// 比较键（pinned / updatedAt 解析值 / 原
    /// 串）与 memoOrder 逐项同源、稳定排序同
    /// 输入序，故分段拼接与整量 parse 的序逐
    /// 项等价（景的 staged 等价步逐 id 锁）。
    static func rawMemoOrder(_ a: [String: Any],
                             _ b: [String: Any]) -> Bool {
        let pa = a["pinned"] as? Bool ?? false
        let pb = b["pinned"] as? Bool ?? false
        if pa != pb { return pa }
        let ua = a["updatedAt"] as? String ?? ""
        let ub = b["updatedAt"] as? String ?? ""
        let da = Clock.parseISO(ua)
        let db = Clock.parseISO(ub)
        if let da, let db, da != db { return da > db }
        return ua > ub
    }

    func persist(_ item: MemoItem) {
        if writeBlocked("persist") { return }
        // C2 世代推进（同步串行=单飞 FIFO，见
        // core::save_gen 语义）：失败笔世代同样推进，
        // 后续笔以更高 gen 覆盖终态。
        saveGeneration += 1
        let gen = saveGeneration
        DiagLog.shared.log(.trace,
            "SAVE savegen run key=\(item.id) gen=\(gen)")
        var it = item
        it.updatedAt = Clock.isoNow()
        // 以原始 JSON 为底覆写：未建模字段（bgColor/layout 等）
        // 原样保留，避免原生编辑一字就抹掉 Web 侧数据。
        var memo = it.raw
        memo["id"] = it.id
        memo["title"] = it.title
        memo["pinned"] = it.pinned
        // locked 同 pinned 形落盘：true 落键、
        // false 摘键（缺失=未锁定，存量字节不变）。
        if it.locked {
            memo["locked"] = true
        } else {
            memo.removeValue(forKey: "locked")
        }
        memo["createdAt"] = it.createdAt
        memo["updatedAt"] = it.updatedAt
        memo["doc"] = it.blocks.map { $0.flushedNode() }
        it.raw = memo
        // 结果回路（批 A）：三段失败各自记 error 并经
        // notice 告知——不再 guard 静默 return、try? 吞
        // 错后照常更新内存列表装作已保存。写入成功后
        // 才同步内存列表（列表 = 库的镜像）。
        guard let data = try? JSONSerialization.data(
                withJSONObject: memo),
              let s = String(data: data, encoding: .utf8)
        else {
            DiagLog.shared.log(.error,
                "保存失败（序列化）id=\(it.id)" + " src=library-persist")
            FailToast.shared.showError(
                Lang.t("failtoast.save_serialize"))
            notice = Lang.t("notice.save_serialize")
            rollbackToPersisted(id: it.id)
            return
        }
        guard let lib else {
            DiagLog.shared.log(.error,
                "保存失败（库未打开）id=\(it.id)" + " src=library-persist")
            FailToast.shared.showError(
                Lang.t("failtoast.save_db_closed"))
            notice = Lang.t("notice.save_db_closed")
            rollbackToPersisted(id: it.id)
            return
        }
        do {
            try lib.upsertMemoJson(json: s)
        } catch {
            DiagLog.shared.log(.error,
                "保存失败（写入）id=\(it.id): \(error)" + " src=library-persist")
            FailToast.shared.showError(
                Lang.t("failtoast.save_write"),
                detail: "\(error)")
            notice = Lang.t("notice.save_write")
            rollbackToPersisted(id: it.id)
            return
        }
        // 最近编辑时刻（备份新鲜度判定：超 7 天且有
        // 新编辑）：落盘成功后才推进（audit_perf_
        // data F7 C-7）——旧形态在函数头先行写，
        // 序列化/库未开/写入三条失败路全都冒充已
        // 编辑，备份过期提醒被失败保存污染。
        UserDefaults.standard.set(
            Date().timeIntervalSince1970, forKey: "lastEditTs")
        if !notice.isEmpty { notice = "" }
        // 落盘 doc 单点（账本记新账与封面对账同
        // 源）：it.raw 即本次实写字典，其 doc 为
        // flushedNode 规范形节点序。
        let writtenDoc = it.raw["doc"]
            as? [[String: Any]] ?? []
        if let idx = memos.firstIndex(where: { $0.id == it.id }) {
            // 封面源变更记行（fix_cover_register_
            // forensics 取证面 + fix_persist_
            // premutation_leak S11 根治）：旧对取
            // 落盘态账本（变异前落盘快照）——旧形
            // 态直读 memos 活块，编辑器同体变异已
            // 入、oldKey 恒等 newKey、记行恒不触
            // 发；新对取本次实写 doc 节点序，两端
            // 同为落盘真值、对账恢复取证能力。仅
            // 封面源（fid/URL）真变时记一行，编辑
            // 高频路径恒静默。账本无此篇（首落
            // 盘）回退现行项活块口径（彼时无编辑
            // 变异源、两口径同值）。
            let oldPair = persistedLedger.doc(
                id: it.id).map {
                    MemoItem.coverPair(
                        nodes: $0,
                        names: attachmentNames,
                        types: attachmentTypes)
                } ?? memos[idx].coverPair(
                    names: attachmentNames,
                    types: attachmentTypes)
            let newPair = MemoItem.coverPair(
                nodes: writtenDoc,
                names: attachmentNames,
                types: attachmentTypes)
            let oldKey = oldPair.0 ?? oldPair.1 ?? "-"
            let newKey = newPair.0 ?? newPair.1 ?? "-"
            memos[idx] = it
            memos.sort(by: Self.memoOrder)
            touchMemos()
            if oldKey != newKey {
                DiagLog.shared.log(.info,
                    "MEMO persist coverchg "
                    + "id=\(it.id) "
                    + "\(oldKey)->\(newKey) src=library-persist")
            }
        }
        persistedLedger.record(id: it.id,
                               doc: writtenDoc)
    }

    /// 落盘态视图（fix_persist_premutation_leak）：
    /// 标量与 raw 取镜像现值（镜像标量恒落盘成功
    /// 后才变、本身即落盘真值），块取账本落盘块
    /// 集。直读面（首页派生 / 桥 notes 读面）一律
    /// 经此读，不读可能被编辑器共享变异的活块。
    /// 账本无此篇（未落过盘的新篇）时回退镜像本
    /// 体——其块即初建态、无分叉源。
    func persistedView(_ item: MemoItem) -> MemoItem {
        guard let blocks = persistedLedger.blocks(
            id: item.id) else { return item }
        var v = item
        v.blocks = blocks
        return v
    }

    /// 落盘封面对（rowsync 呈报专用）：账本节点
    /// 序直算、不建块实例；无账回 nil（调用方回
    /// 退现行项口径）。
    func persistedCoverPair(_ item: MemoItem)
        -> (String?, String?)? {
        persistedLedger.doc(id: item.id).map {
            MemoItem.coverPair(
                nodes: $0,
                names: attachmentNames,
                types: attachmentTypes)
        }
    }

    /// persist 写失败的确定性回落（fix_persist_
    /// premutation_leak）：镜像的块按账本回滚到
    /// 落盘态——失败后派生/直读面恒呈 DB 真值、
    /// 分歧不驻留至下次成功 persist 或重载。编
    /// 辑器自持的工作副本不在回滚面（其下一次
    /// 成功 persist 仍以编辑终态覆写镜像，用户
    /// 输入不因一次写失败被吞）。账本无此篇或
    /// 镜像无此篇时无可回滚（新篇写失败：镜像
    /// 本无其落盘镜像），不动并如实记行区分。
    private func rollbackToPersisted(id: String) {
        guard let idx = memos.firstIndex(
                where: { $0.id == id }),
              let blocks = persistedLedger.blocks(
                id: id) else {
            DiagLog.shared.log(.warn,
                "MEMO persist rollback skip "
                + "id=\(id)（无落盘账） src=library-persist")
            return
        }
        memos[idx].blocks = blocks
        touchMemos()
        DiagLog.shared.log(.warn,
            "MEMO persist rollback id=\(id) src=library-persist")
    }

    /// 派生数据版本（0.9.48，治 S1 趟基数）：memos 与
    /// 附件清单是列表归组（ListView.groups）的全部输
    /// 入面，两者的每个写点同步 bump 对应版本，归组
    /// 按版本读缓存——版本即失效真值源，漏 bump 即
    /// 归组过期，故写点全集由 verify [15] 计数锁定。
    /// 写点：memos = reload/create/persist/remove/
    /// softRemove/undoDeletion 六处 + persist 写
    /// 失败回滚一处（fix_persist_premutation_leak
    /// 改判：回滚换块即内容变更、不 bump 则归组
    /// 缓存持回滚前块集）；manifest = 名表刷新/
    /// 类型表刷新/putAttachment 登记三处。
    func touchMemos() {
        memosVersion += 1
        // 搜索命中集失效触发单点（P3）：版本 bump
        // 后顺带核新鲜度——六写点与桥写同经本漏
        // 斗，消费方零补刷。
        refreshSearchHitsIfStale()
        // Spotlight 索引同漏斗（任务37）：防抖差分，
        // 写点零补刷。完整性随镜像（线 AY）：子
        // 集快照只增改不删。
        SpotlightIndexer.shared.scheduleIndex(
            memos: memos, complete: mirrorComplete)
        // 小组件内容快照同漏斗（内容型）：写点
        // 零补刷，内容不变通道内自抑制。
        WidgetContentChannel.publish(library: self)
    }
    func touchManifest() { manifestVersion += 1 }

    /// 搜索命中集陈旧重算（P3）：仅由 touchMemos
    /// 在版本 bump 后调用（全仓唯一调用点）。守
    /// 卫三条件：命中集在位（未搜索/空查询恒空
    /// 转）、查询串非空、命中集版本与现行
    /// memosVersion 不等。重算失败（库未开/FFI
    /// 错）保持原集且不对齐版本——下个写点自动
    /// 重试，不把暂态失败钉成陈旧集。命中集实
    /// 际变化才记一行（结果侧量测，静默刷新不
    /// 记行）。
    func refreshSearchHitsIfStale() {
        guard searchHits != nil,
              let query = searchQuery, !query.isEmpty,
              searchHitsVersion != memosVersion
        else { return }
        guard let newHits = try? computeSearchHits(
            query: query,
            includeSessionUnlocked: true)
        else { return }
        let newSet = Set(newHits)
        let oldHits = searchHits
        searchHits = newSet
        searchHitsVersion = memosVersion
        if newSet != oldHits {
            DiagLog.shared.log(.trace,
                "APP search refresh "
                + "hits=\(newSet.count) src=libchange"
                + searchPathSuffix)
        }
    }

    /// CREATE 分段量测汇（0.9.48）：create() 置
    /// createTraceActive 并清零累计，列表归组趟与头
    /// 像 FFI 读在在位时累计并逐趟记行；EditorModel
    /// 在 settle 汇总时读取并清 active。纯量测。

    /// 最近一次新建的计时痕（CREATE timing）：create
    /// 入口/出口时刻，同篇 EditorModel 在 init 时按
    /// id 认领（认领即清），量测新建→首帧分段耗时。
    /// 纯量测，不参与任何业务判定。

    /// 按 id 认领并清除新建计时痕（非本篇返回 nil）。
    func consumeCreateTrace(for id: String)
        -> (start: CFAbsoluteTime,
            end: CFAbsoluteTime)? {
        guard let tr = createTrace, tr.id == id else {
            return nil
        }
        createTrace = nil
        return (tr.start, tr.end)
    }

    @discardableResult
    func create() -> MemoItem {
        let traceStart = CFAbsoluteTimeGetCurrent()
        // CREATE 分段量测开账（0.9.48）：本回合的归
        // 组趟/头像读开始累计，settle 时收口。
        createTraceActive = true
        createTraceListPasses = 0
        createTraceListMs = 0
        createTraceAvatarMs = -1
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "m-" + UUID().uuidString.prefix(12).lowercased(),
            title: "", pinned: false, createdAt: now,
            updatedAt: now,
            blocks: [BlockState(node: [
                "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
                "type": "paragraph", "children": [["text": ""]],
            ])])
        persist(item)
        // 只读态（S4）：persist 已被门面拦截，不得
        // 再把未落库的新篇插进内存列表造假象。
        if memos.firstIndex(where: { $0.id == item.id }) == nil
            && !isReadOnly {
            memos.insert(item, at: 0)
            touchMemos()
        }
        DiagLog.shared.log(.info, "APP row new \(item.id)")
        createTrace = (id: item.id, start: traceStart,
                       end: CFAbsoluteTimeGetCurrent())
        return item
    }

    func togglePin(_ item: MemoItem) {
        var it = item
        it.pinned.toggle()
        // pinnedAt 独立记置顶时刻（2026-12-26
        // 裁定），不借 updatedAt 冒充。
        if it.pinned {
            it.raw["pinnedAt"] = Clock.isoNow()
        } else {
            it.raw.removeValue(forKey: "pinnedAt")
        }
        // 置顶同步刷新 updatedAt（H5，Web togglePin
        // 同口径）：刷新点在 persist 内——其无条件
        // it.updatedAt = Clock.isoNow() 并按 pinned/
        // updatedAt 重排内存列表，故本函数只翻标记
        // 即已达成（ago 变「现在」、置顶组内按更新
        // 序置前）。审计二轮曾因只读本函数误判未刷，
        // 特此明示；verify [10] 对此机制设断言。
        persist(it)
        DiagLog.shared.log(.info,
            "APP row pin tap \(item.id) pinned=\(it.pinned)")
    }

    func attachmentData(_ id: String) -> Data {
        // 失败诚实（audit_perf_data_20261130
        // K-4）：旧形态 try? 把 FFI 抛错（库故
        // 障）与「无此附件」（FFI 以空 Data 表
        // 达）一并吞成空——故障在消费面伪装成
        // 图片解码失败、零留痕无从稽考。现抛错
        // 经 logErrorOnce 留痕（同文去重防刷
        // 屏），返回值口径不变（仍回空、消费
        // 面失败形态不动）。
        do {
            return try lib?.attachmentData(id: id)
                ?? Data()
        } catch {
            DiagLog.shared.logErrorOnce(
                "ATTACH read failed id=\(id): \(error) src=library-attach")
            return Data()
        }
    }

    /// 附件字节数表 JSON（fid → 字节数，只读长
    /// 度不取字节本体）：导出面板单文件体积估
    /// 算（线 AO）消费；库未开/FFI 失败回 nil，
    /// 消费面按无引导回落并记 Diag。
    func attachmentSizesJson() -> String? {
        guard let lib else { return nil }
        return try? lib.attachmentSizesJson()
    }

    /// 附件清单文件名表缓存（fid → 真实文件名）：清
    /// 单是文件名的唯一真值源（Web 口径），load 时经
    /// FFI 拉全表、put 成功后同步增补、定删回收时经
    /// 漏斗收口点按实回收集同摘（fix_gc_scene_
    /// step5_adjudicate）。

    func refreshAttachmentNames() {
        guard let json = try? lib?.attachmentNamesJson(),
              let data = json.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(
                with: data) as? [String: String] else { return }
        attachmentNames = dict
        touchManifest()
    }

    /// 附件清单 MIME 表缓存（fid → type，仅非空条
    /// 目）：判图清单优先的真值源（Web att_type_in_
    /// manifest 口径）——type 在位时以其为准（image/
    /// 开头即图、非图否决），缺失才回落扩展名判定。
    /// 原生 put 登记 type 恒空，本表通常只含导入项；
    /// load/导入后随文件名表一并刷新。

    /// S9 延后入口：didLoad 后 0.3s 再刷类型表（首
    /// 帧先出列表）。reload 收尾统一经此，不再在首
    /// 帧前同步段直调 refreshAttachmentTypes。
    func deferRefreshAttachmentTypes() {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.3) { [weak self] in
            self?.refreshAttachmentTypes()
        }
    }

    func refreshAttachmentTypes() {
        // S13 guard 点：指令点名「附件类型」即跳过
        // 本步（判图回落扩展名口径，列表照常出）。
        if OpsDirectives.cached().isDisabled(
            LaunchStep.attachTypes) {
            DiagLog.shared.logOnce(
                "ops-skip-attachtypes", .info,
                "OPS skip step=\(LaunchStep.attachTypes) src=ops")
            return
        }
        // 步痕只在加载期记（loadStepMark 守卫）：
        // didLoad 后本步是会话内刷新，再记会把哨兵
        // 步从「会话中」倒退回加载步、前台死亡被误
        // 判启动死亡。
        loadStepMark(LaunchStep.attachTypes)
        guard let json = try? lib?.attachmentTypesJson(),
              let data = json.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(
                with: data) as? [String: String] else { return }
        attachmentTypes = dict
        touchManifest()
    }

    /// 附件直写面（导入/桥种子既有 fid 落位；
    /// 原生新增入口走 storeAttachment 漏斗）：
    /// 失败记 error 并回
    /// false 供调用点留痕——不再 try? 静默吞掉（块引
    /// 用着不存在的 fileId、附件永久缺失的源头）。
    /// name = 真实文件名（选图器/文件导入给出），非
    /// 空时随写入登记进清单（图片页标题查名来源）；
    /// 无名来源（粘贴图）传空串不登记。
    @discardableResult
    func putAttachment(_ id: String, _ data: Data,
                       name: String = "") -> Bool {
        if writeBlocked("attach") { return false }
        guard let lib else {
            DiagLog.shared.log(.error,
                "附件写入失败（库未打开）id=\(id)" + " src=library-persist")
            FailToast.shared.showError(
                Lang.t("failtoast.attach_db_closed"))
            return false
        }
        do {
            try lib.putAttachment(id: id, data: data, name: name)
            if !name.isEmpty {
                attachmentNames[id] = name
                touchManifest()
            }
            // 选图回程预热（fix_card_edit_image_
            // transitions）：全部选图/导入流都经
            // 本写入单点——字节在手边时先解码入
            // 呈现缓存，呈现层呈新 fid 时缓存直
            // 达、首帧即图面（机制在 MediaDecode
            // .prime；非图字节解码失败不入缓存、
            // 无副作用）。
            MediaDecode.prime(fileId: id, data: data)
            return true
        } catch {
            DiagLog.shared.log(.error,
                "附件写入失败 id=\(id): \(error)" + " src=library-persist")
            FailToast.shared.showError(
                Lang.t("failtoast.attach_failed"),
                detail: "\(error)")
            return false
        }
    }

    /// 附件入店漏斗（ios_sync 双端同规）：原生
    /// 新增入口（选图/选片/文件/粘贴/图库/背
    /// 景/换图）恒经本口——策略单源 core::attach
    /// 经 FFI storeAttachment 执行：无单文件门
    /// （Apple 备忘录标准，存储不足报
    /// attach.storage_full 与 Web 同键同式）、
    /// 内容去重（同 hash/size/
    /// name/type 回读复核复用既有 fid）、新存登
    /// 记指纹。回实际 fid（复用时为既有 fid，
    /// 调用方以此成块）；失败/拒绝回 nil 且不
    /// 成块。mime 原生入口恒空（判图回落扩展名
    /// 口径不变），去重键即 (hash,size,name,"")。
    func storeAttachment(
        _ data: Data, name: String = ""
    ) -> String? {
        if writeBlocked("attach") { return nil }
        guard let lib else {
            DiagLog.shared.log(.error,
                "附件写入失败（库未打开）" + " src=library-persist")
            FailToast.shared.showError(
                Lang.t("failtoast.attach_db_closed"))
            return nil
        }
        let newId = "att-" + UUID().uuidString
            .prefix(12).lowercased()
        do {
            let outcome = try lib.storeAttachment(
                newId: newId, data: data,
                name: name, mime: "")
            if outcome == "storage_full" {
                DiagLog.shared.log(.warn,
                    "ATTACH storage full: "
                    + "\(name) \(data.count)B" + " src=attach-store")
                FailToast.shared.showWarn(
                    Lang.t("attach.storage_full"))
                return nil
            }
            let fid = outcome
                .split(separator: ":", maxSplits: 1)
                .last.map(String.init) ?? newId
            if outcome.hasPrefix("reused:") {
                DiagLog.shared.log(.info,
                    "ATTACH dedup hit: reuse \(fid) "
                    + "for \(name) \(data.count)B" + " src=attach-store")
            }
            if !name.isEmpty {
                attachmentNames[fid] = name
                touchManifest()
            }
            MediaDecode.prime(fileId: fid, data: data)
            return fid
        } catch {
            DiagLog.shared.log(.error,
                "附件写入失败: \(error)" + " src=library-persist")
            FailToast.shared.showError(
                Lang.t("failtoast.attach_failed"),
                detail: "\(error)")
            return nil
        }
    }

    /// 文件流式入店（任务36）：文件选择器
    /// 入口恒经本口——源文件分块读入不整文件
    /// 驻留（大视频/大文件），结局/去重/存储
    /// 不足口径与 storeAttachment 同。调用方
    /// 须在安全域内调用。呈现预热只对小文件
    /// 整读（图面首帧），大文件不驻留。
    func storeAttachmentFile(
        _ url: URL, name: String = ""
    ) -> String? {
        if writeBlocked("attach") { return nil }
        guard let lib else {
            DiagLog.shared.log(.error,
                "附件写入失败（库未打开）" + " src=library-persist")
            FailToast.shared.showError(
                Lang.t("failtoast.attach_db_closed"))
            return nil
        }
        let displayName = name.isEmpty
            ? url.lastPathComponent : name
        let size = (try? url.resourceValues(
            forKeys: [.fileSizeKey]))?.fileSize ?? 0
        let newId = "att-" + UUID().uuidString
            .prefix(12).lowercased()
        do {
            let outcome = try lib.storeAttachmentFile(
                newId: newId, path: url.path,
                name: displayName, mime: "")
            if outcome == "storage_full" {
                DiagLog.shared.log(.warn,
                    "ATTACH storage full: "
                    + "\(displayName) \(size)B" + " src=attach-storefile")
                FailToast.shared.showWarn(
                    Lang.t("attach.storage_full"))
                return nil
            }
            let fid = outcome
                .split(separator: ":", maxSplits: 1)
                .last.map(String.init) ?? newId
            if outcome.hasPrefix("reused:") {
                DiagLog.shared.log(.info,
                    "ATTACH dedup hit: reuse \(fid) "
                    + "for \(displayName) \(size)B" + " src=attach-storefile")
            }
            attachmentNames[fid] = displayName
            touchManifest()
            if size <= 8 * 1024 * 1024,
               let data = try? Data(contentsOf: url) {
                MediaDecode.prime(fileId: fid, data: data)
            }
            return fid
        } catch {
            DiagLog.shared.log(.error,
                "附件写入失败: \(error)" + " src=library-persist")
            FailToast.shared.showError(
                Lang.t("failtoast.attach_failed"),
                detail: "\(error)")
            return nil
        }
    }

    /// 后台流式入店（附件异步管线）：只跑 FFI
    /// 入店，不碰 @Published 面；名字登记回主
    /// 线程 registerAttachmentName 单点。
    func storeAttachmentFileBackground(
        _ url: URL, name: String
    ) -> String? {
        if writeBlocked("attach") { return nil }
        guard let lib else { return nil }
        let newId = "att-" + UUID().uuidString
            .prefix(12).lowercased()
        do {
            let outcome = try lib.storeAttachmentFile(
                newId: newId, path: url.path,
                name: name, mime: "")
            if outcome == "storage_full" {
                DispatchQueue.main.async {
                    FailToast.shared.showWarn(
                        Lang.t("attach.storage_full"))
                }
                return nil
            }
            return outcome.split(separator: ":",
                maxSplits: 1).last.map(String.init)
                ?? newId
        } catch {
            DiagLog.shared.log(.error,
                "附件后台入店失败: \(error)")
            return nil
        }
    }

    func registerAttachmentName(_ fid: String,
                                _ name: String) {
        attachmentNames[fid] = name
        touchManifest()
    }

    func attachmentCount() -> Int {
        guard let json = try? lib?.attachmentIdsJson(),
              let data = json.data(using: .utf8),
              let arr = try? JSONSerialization.jsonObject(
                with: data) as? [String] else { return 0 }
        return arr.count
    }

    func libraryHash() -> String {
        if let h = try? lib?.libraryHash() { return String(h) }
        return "-"
    }

    /// 只读校验（G14）：经 FFI 重读全库并重解析计数，
    /// 与内存列表篇数对照；纯读不写库。库未打开或读
    /// 失败返回 nil。计数口径（audit_perf_data
    /// F7 A-1）：count 为库内全量（含待删标记篇）——
    /// 内存列表 memos 不含待删篇，待删窗内两数恒差
    /// pending 数、曾被误读为数据不一致；现同回
    /// pending 拆分，消费方对照时先扣 pending。
    func verifyStore() -> (count: Int, pending: Int,
                           hash: String)? {
        guard let lib,
              let json = try? lib.listMemosJson()
        else { return nil }
        let (items, _) = Self.parse(json)
        let pending = items.filter {
            $0.deletedAtMs != nil
        }.count
        return (items.count, pending, libraryHash())
    }

    /// storage 直读全量 parse（fix_adjudicate_
    /// 0993_cells 格三）：与 reload/reloadStaged
    /// 同源（listMemosJson → parse）的真值面——
    /// 等价判读的参考集必须取被测路径的同一输
    /// 入；镜像派生集（BridgeReadTools.allMemos
    /// 的 memos+待删集 raw 重组）与 storage 可
    /// 静默分叉（镜像项 raw 的 deletedAt 标记与
    /// 落盘不一致时，镜像口径的「可见集」少数
    /// 于 storage 口径、等价步假红——0.9.93 装
    /// 机判读步 8 实证 17 vs 19）。库未开/读失
    /// 败回 nil，消费方如实判读不冒充空集。
    func storageParsedItems() -> [MemoItem]? {
        guard let lib,
              let json = try? lib.listMemosJson()
        else { return nil }
        return Self.parse(json).items
    }


    /// 最近一次导出失败的原因（供备份页 toast 拼
    /// 「导出失败：{e}」，Web status.export_error
    /// 口径）；成功时清空。

}

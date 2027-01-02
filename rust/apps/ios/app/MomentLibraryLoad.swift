// 库加载与分级发布（上帝文件第二轮拆分自
// MomentLibrary.swift 迁出，纯搬移零行为变更）：
// Library extension——load/reload/镜像分级发布。
// 存储属性恒住 MomentLibrary.swift 类体（extension
// 不能含存储属性），本文件只含方法。
import Foundation
import SwiftUI
import UIKit

extension Library {
    /// 系统面确保加载（线 AY）：App Intents 实体
    /// 查询/Summarize 在后台启动时 ListView 未必
    /// onAppear、load 无人触发，memos 恒空致实体
    /// 解析全空。系统面取数前经此触发（load 入口
    /// openMode 守卫防重入，只读态同路不顶替）。
    func ensureLoadForSystemSurface() {
        if openMode == .none && !loadSettled {
            load()
        }
    }

    func load() {
        // 只读态守卫（S4）：只读句柄在位时常规加载
        // 不得顶替（ListView 以空列表 onAppear 触发
        // 本函数，只读空库会误入）——退出只读只经
        // prepareNormalStart 复位后由此重走。
        guard openMode == .none else { return }
        // 面包屑分步：先让首帧把当前步显示出来，再走 FFI；
        // 若某步硬崩，列表头会停在该步文案上（或下次启动
        // 能看到），不至于黑箱。开库延迟一拍同理。上次
        // 启动判定已前移 init（S2），此处不再重复判定。
        // 加载链 Diag 括号（fix_image_first_entry_
        // flash）：旧形态 load 入口至 reload 收尾
        // 全程无行——开库/计数/种子任一段堵住时
        // 日志只有静默（0.9.75 首启 20 秒静默无
        // 从归因的实证缺口）。begin/open ok/
        // reload ok 三行括住三段、ms 为本链墙钟
        // （CFAbsoluteTime 直量、不经 Clock 相对
        // 原点），下次静默按缺行位置定段。
        DiagLog.shared.log(.info, "LAUNCH load begin")
        armWatchdog()
        launchMark(LaunchStep.open)
        timing = "启动中 · 开库…"
        let loadT0 = CFAbsoluteTimeGetCurrent()
        DispatchQueue.global(qos: .userInitiated).asyncAfter(
            deadline: .now() + 0.05) {
            do {
                self.launchMark(LaunchStep.openFFI)
                let lib = try MomentLibrary.open(
                    path: self.storeDir + "/moment.db")
                self.lib = lib
                self.openMode = .readWrite
                let openMs = Int(
                    (CFAbsoluteTimeGetCurrent()
                     - loadT0) * 1000)
                DiagLog.shared.log(.info,
                    "LAUNCH open ok ms=\(openMs)")
                // 开库归一账（C3-4）：ffi open 内已做整库
                // 重归一（戳过期时），报告落库内 meta；
                // 此处读回记行——归一变更/隔离/失败降级
                // 均可由 Diag 读出，不静默。读不到只记
                // 缺行因，不阻断加载。
                if let report = (try? lib.getMeta(
                    key: "renormalize_last_report")) ?? nil {
                    DiagLog.shared.log(.info,
                        "LAUNCH renormalize \(report)")
                } else {
                    DiagLog.shared.log(.warn,
                        "LAUNCH renormalize report missing src=library-launch")
                }
                DispatchQueue.main.async {
                    self.timing = "启动中 · 已开库，读数据…"
                }
                let memoCount = try lib.memoCount()
                // 种子标记收编（fix_demo_backfill_
                // after_import）：旧设备标记过户进库
                // 内 meta，判定自此只认库内（与库同生
                // 共死）；写阻断时跳过、判定走
                // seedMarker 的 meta??旧标记兜底读。
                if !self.writeBlocked("seed") {
                    Self.adoptSeedMarkers(lib: lib)
                }
                // 种子门裁定行（audit_diag_
                // decision_coverage）：播与不播
                // 此前零记行、「演示篇为何没出现」
                // 无从审计——每趟加载先落门的全部
                // 输入（记录数/收口标记/欠账旗/只
                // 读态），判定（记录数为零且标记
                // 缺失才播，2026-12-03 改判）可
                // 逐行读出。
                let seedGateMarker = Self.seedMarker(
                    Self.demoBackfillKey, lib: lib)
                let seedGateIncomplete = Self.seedMarker(
                    Self.seedIncompleteKey, lib: lib)
                let seedGateReadonly = self.isReadOnly
                DiagLog.shared.log(.info,
                    "SEED gate count=\(memoCount)"
                    + " marker=\(seedGateMarker ? 1 : 0)"
                    + " incomplete="
                    + "\(seedGateIncomplete ? 1 : 0)"
                    + " readonly="
                    + "\(seedGateReadonly ? 1 : 0) src=library-seed")
                if memoCount == 0 && !seedGateMarker {
                    // 播种触发（2026-12-03 用户改
                    // 判，supersede 2026-12-02 的
                    // 「空库即播」）：记录为零且收
                    // 口标记缺失（真首启/全新数据）
                    // 才整集播种。标记 = 本库已完
                    // 成初始化（播种收口落、存量经
                    // 现行版加载盖戳、导入 swap 同
                    // 事务收口三路同归，见
                    // MomentLibrarySeed 的
                    // demoBackfillKey 注）：删光定
                    // 删后重启、导入空备份均是「空
                    // 库 + 标记在位」→ 零重播；非空
                    // 库绝不播种（存量补入支已退
                    // 役）。标记异值/缺失按未收口
                    // 回落（seedMarker 判定口径），
                    // 全败未收口的空库下次启动重
                    // 播即此面。
                    // 种子写入是写面（S4 拒写清单）：
                    // 只读态本函数已被入口守卫拦下，
                    // 此处再经 writeBlocked 双保险。
                    if !self.writeBlocked("seed") {
                        self.launchMark(LaunchStep.seed)
                        // 逐篇容错（audit_full_
                        // 20261129 E-6）：任一 upsert
                        // 抛错不整支走 load catch，逐
                        // 篇记败整轮收口：全成才落补
                        // 入标记；有败落 incomplete
                        // 旗记账（修复面已随非空零播
                        // 种退役——部分落盘即非空、不
                        // 再补入；全败仍是空库、下次
                        // 启动整集重播）。
                        var seedFailures = 0
                        for m in Self.seedMemos {
                            do {
                                try lib.upsertMemoJson(json: m)
                            } catch {
                                seedFailures += 1
                                DiagLog.shared.log(.error,
                                    "SEED first fill failed:"
                                    + " \(error) src=library-seed")
                            }
                        }
                        for m in [Self.mixSeedMemo(now: Date()),
                                  Self.studioSeedMemo(now: Date())]
                            + Self.demoSeedMemos(now: Date()) {
                            do {
                                try lib.upsertMemoJson(json: m)
                            } catch {
                                seedFailures += 1
                                DiagLog.shared.log(.error,
                                    "SEED first fill failed:"
                                    + " \(error) src=library-seed")
                            }
                        }
                        if seedFailures == 0 {
                            Self.setSeedMarker(
                                Self.demoBackfillKey, lib: lib)
                            // 指南自首灌即现行版：刷新
                            // 标记同落，存量刷新支永不
                            // 触及本库（feat_guide_
                            // refresh）。
                            Self.setSeedMarker(
                                Self.guideRefreshKey, lib: lib)
                            Self.setSeedMarker(
                                Self.demoBoldRefreshKey,
                                lib: lib)
                            Self.setSeedMarker(
                                Self.mixAppendKey, lib: lib)
                            Self.setSeedMarker(
                                Self.mixTodoRefreshKey,
                                lib: lib)
                            Self.setSeedMarker(
                                Self.studioAppendKey, lib: lib)
                            // dm3 种子自首灌即长链：定向
                            // 修复标记同落，存量修复支
                            // 永不触及本库
                            // （fix_qq_card_url_extract）。
                            Self.setSeedMarker(
                                Self.dm3QQRepairKey, lib: lib)
                            let plantedCount =
                                Self.seedMemos.count
                                + 2
                                + Self.demoSeedIds.count
                            DiagLog.shared.log(.info,
                                "SEED plant empty library"
                                + " count=\(plantedCount)")
                        } else {
                            Self.setSeedMarker(
                                Self.seedIncompleteKey, lib: lib)
                            DiagLog.shared.log(.error,
                                "SEED first fill incomplete"
                                + " failures=\(seedFailures)")
                        }
                    }
                }
                // 存量盖戳（2026-12-03 改判配套）：
                // 非空库而标记缺失（旧库标记未落
                // 的残面）→ 本趟加载即盖戳：本库
                // 已有存量、按定义不是真首启，盖
                // 后用户日后删光也不重播。只写标
                // 记、不动备忘；只读/写阻断跳过
                // （下次可写启动补盖，期间非空本
                // 就不播、无风险窗）。
                if memoCount > 0 && !seedGateMarker,
                   !self.writeBlocked("seed") {
                    Self.setSeedMarker(
                        Self.demoBackfillKey, lib: lib)
                    DiagLog.shared.log(.info,
                        "SEED gate stamp stock library src=library-seed")
                }
                // 非空库零播种（2026-12-02 改判，
                // 2026-12-03 续存）：存量一次性补
                // 入支（backfillDemoSeeds）与首灌
                // 未竟修复支（backfillAllSeeds）
                // 同批退役——非空即绝不插入任何
                // 种子篇，导入非空库恰为备份内容
                // （[208] 零回填由触发面本身保
                // 证，不再靠收口标记）。
                // 使用指南一次性刷新（feat_guide_refresh，
                // 用户 2026-11-30 拍板）：存量库且标记未落
                // 才跑；只读态跳过且不落标记（下次可写启动
                // 重试）。判定/执行在 refreshGuideSeed——
                // 未改过（doc 与旧种子逐值等价）才原地换新
                // 版，改过/已删一律不碰；失败只记 Diag、不
                // 落标记、不拦加载。
                if memoCount > 0,
                   !Self.seedMarker(
                    Self.guideRefreshKey, lib: lib),
                   !self.writeBlocked("seed") {
                    do {
                        try Self.refreshGuideSeed(lib: lib)
                        Self.setSeedMarker(
                            Self.guideRefreshKey, lib: lib)
                    } catch {
                        DiagLog.shared.log(.error,
                            "SEED guide refresh failed:"
                            + " \(error) src=library-seed")
                    }
                }
                // demo 五篇正文常规粗体一次性刷新
                // （2026-12-09 种子全集裁定）：口径
                // 同指南刷新——未改动才换、改过/已
                // 删不碰、失败不落标记重试。
                if memoCount > 0,
                   !Self.seedMarker(
                    Self.demoBoldRefreshKey, lib: lib),
                   !self.writeBlocked("seed") {
                    do {
                        _ = try Self.refreshDemoSeeds(
                            lib: lib)
                        Self.setSeedMarker(
                            Self.demoBoldRefreshKey,
                            lib: lib)
                    } catch {
                        DiagLog.shared.log(.error,
                            "SEED demo bold refresh "
                            + "failed: \(error) src=library-seed")
                    }
                }
                // demo_music dm3 QQ 死短链定向修复
                // （fix_qq_card_url_extract）：口径同
                // 指南刷新——标记未落才跑、失败不落
                // 标记重试；只认 dm3 恰旧死链一格，
                // 用户已改篇其余内容零触碰（判定/执
                // 行在 repairDemoMusicDm3）。
                if memoCount > 0,
                   !Self.seedMarker(
                    Self.dm3QQRepairKey, lib: lib),
                   !self.writeBlocked("seed") {
                    do {
                        try Self.repairDemoMusicDm3(
                            lib: lib)
                        Self.setSeedMarker(
                            Self.dm3QQRepairKey, lib: lib)
                    } catch {
                        DiagLog.shared.log(.error,
                            "SEED dm3 qq repair failed: "
                            + "\(error) src=library-seed")
                    }
                }
                // 块混搭种子篇存量一次性追加
                // （feat_seed_mix_note）：非空未收口
                // 才跑，id 在册只盖戳不覆盖、待删不
                // 复活；失败不盖戳重试（判定/执行在
                // appendMixSeed，Diag 决策行同落）。
                if memoCount > 0,
                   !Self.seedMarker(
                    Self.mixAppendKey, lib: lib),
                   !self.writeBlocked("seed") {
                    do {
                        try Self.appendMixSeed(
                            lib: lib, memoCount: Int(memoCount))
                    } catch {
                        DiagLog.shared.log(.error,
                            "SEED mix append failed:"
                            + " \(error) src=library-seed")
                    }
                }
                if memoCount > 0,
                   !Self.seedMarker(
                    Self.mixTodoRefreshKey, lib: lib),
                   !self.writeBlocked("seed") {
                    do {
                        try Self.refreshMixSeed(lib: lib)
                        Self.setSeedMarker(
                            Self.mixTodoRefreshKey, lib: lib)
                    } catch {
                        DiagLog.shared.log(.error,
                            "SEED mix refresh failed:"
                            + " \(error) src=library-seed")
                    }
                }
                // 同行混排种子篇存量一次性追加
                // （feat_seed_studio_note）：口径同
                // 混搭篇追加。
                if memoCount > 0,
                   !Self.seedMarker(
                    Self.studioAppendKey, lib: lib),
                   !self.writeBlocked("seed") {
                    do {
                        try Self.appendStudioSeed(
                            lib: lib, memoCount: Int(memoCount))
                    } catch {
                        DiagLog.shared.log(.error,
                            "SEED studio append failed:"
                            + " \(error) src=library-seed")
                    }
                }
                // 分阶 reload（fix_scroll_arch_
                // debt D3）：第一段（排序前缀）发
                // 布后即走首帧收尾，全量发布后走
                // 完备收尾——两回调都在主队列、且
                // 各自在其段发布块之后（FIFO）。
                try self.reloadStaged(lib: lib,
                    onFirst: {
                        // 「首帧」步痕口径注记（救援
                        // 完整性批，§5.1 b）：此步痕
                        // 是加载链收尾面包屑（数据就
                        // 绪后写），与 ListView 量测
                        // 的 firstFrameMs（真实首帧
                        // 渲染时刻）是两个口径——
                        // Diag 并读时勿混（步痕看进
                        // 度、firstFrameMs 看耗时）。
                        self.launchMark(
                            LaunchStep.firstFrame)
                        self.didLoad = true
                        self.cancelWatchdog()
                        self.launchDone()
                        if self.launchOnceNoticePending,
                           self.notice.isEmpty {
                            self.notice = Lang.t(
                                "notice.launch_once")
                        }
                        self.launchOnceNoticePending =
                            false
                    },
                    completion: {
                        let reloadMs = Int(
                            (CFAbsoluteTimeGetCurrent()
                             - loadT0) * 1000)
                        DiagLog.shared.log(.info,
                            "LAUNCH reload ok ms=\(reloadMs)")
                        let ready = self.foregroundMs()
                        // S5 快照补写：判定点快照回
                        // 填篇数/附件数 + BOOT snap
                        // 证据行（全量发布后取数，
                        // 篇数为全库口径）。
                        RescueLogStore.updateLatest { s in
                            s.memoCount = self.memos.count
                            s.attachCount =
                                self.attachmentCount()
                        }
                        let snapDb = ((try?
                            FileManager.default
                            .attributesOfItem(
                                atPath: self.storeDir
                                    + "/moment.db"))?[.size]
                            as? NSNumber)?.int64Value
                            ?? -1
                        DiagLog.shared.logOnce(
                            "boot-snap", .info,
                            "BOOT snap db=\(snapDb) memos="
                            + "\(self.memos.count) diag="
                            + "\(DiagLog.shared.today.count)")
                        // S9/S13 收尾：Diag 结构写盘
                        // 提前 flush；热更新指令后台
                        // 刷新一次备下次启动缓存
                        // （fire-and-forget）。
                        DiagLog.shared
                            .flushStructuralPersist()
                        OpsDirectives.refreshInBackground()
                        // 孤儿兜底扫（feat_orphan_
                        // reclamation）：启动后一
                        // 趟——编辑内删块/换图滞留
                        // 的失引字节、死篇头像条
                        // 目、端侧派生图与 UITest
                        // 夹具残留在此收口（回收
                        // 单点在存储层，本处只调
                        // 度与端侧账，见
                        // MomentLaunch.swift 的
                        // OrphanSweep）。
                        // 新建空笔记启动清理：上次死于
                        // 新建会话内的未编辑篇在此收口
                        // （孤儿扫之前，死篇头像同趟清）。
                        self.runEmptyNewNoteStartupCleanup()
                        OrphanSweep.runAtLaunch(
                            library: self, ffi: lib)
                        // 回收自动清理（impl_recycle_
                        // autopurge，P-11）：与孤儿扫
                        // 同点——待删集已按落盘标记全
                        // 量再水化，超 30 天者经定删
                        // 漏斗收口（开关默认开、决策
                        // 行在执行面）。
                        self.runRecycleAutopurge()
                        self.timing = "冷启 首帧 "
                            + "\(self.firstFrameMs ?? -1)ms"
                            + " · 数据 \(ready)ms · "
                            + "\(self.memos.count) 篇"
                        // 真机冒烟证据行：冷启全程走
                        // 完才记，带版本号——导出日
                        // 志一看便知该版在真机冷启成
                        // 功、数据篇数与耗时。
                        let ver = Bundle.main
                            .infoDictionary?[
                                "CFBundleShortVersionString"]
                            as? String ?? "?"
                        DiagLog.shared.log(.info,
                            "SMOKE 冷启完成 v=\(ver) memos="
                            + "\(self.memos.count)"
                            + " 首帧"
                            + "\(self.firstFrameMs ?? -1)ms"
                            + " 数据\(ready)ms")
                        // 全量收尾旗（线 AY）：系统面
                        // 等待与 Spotlight 全量对账的
                        // 触发点（全量镜像已发布）。
                        self.loadSettled = true
                        // 冷启认领小组件待办勾选
                        // 队列（scenePhase 冷启不
                        // 触发、库加载完才可认领）。
                        WidgetContentChannel
                            .drainTodoCommands(
                                library: self)
                        SystemNoteBridge.shared
                            .noteLibraryLoaded(
                                memos: self.memos)
                    })
            } catch {
                self.launchFailed()
                DispatchQueue.main.async {
                    self.didLoad = true
                    self.loadSettled = true
                    self.cancelWatchdog()
                    self.timing = "打开库失败: \(error)"
                    self.loadFailed = true
                    DiagLog.shared.log(.error,
                        "打开库失败: \(error)")
                    // SMOKE 失败行（救援完整性批，
                    // §5.1 a）：与成功行同前缀同格式，
                    // 发版清单按 SMOKE 检索不漏计失败
                    // 冷启（此前失败路只有 error 行）。
                    let ver = Bundle.main.infoDictionary?[
                        "CFBundleShortVersionString"]
                        as? String ?? "?"
                    DiagLog.shared.log(.error,
                        "SMOKE 冷启失败 v=\(ver) "
                        + "err=\(error)")
                    FailToast.shared.showError(
                        Lang.t("failtoast.open_db"),
                        detail: "\(error)")
                }
            }
        }
    }

    func reload(lib: MomentLibrary) throws {
        loadStepMark(LaunchStep.readList)
        let json = try lib.listMemosJson()
        loadStepMark(LaunchStep.readParse)
        let (items, quarantined) = Self.parse(json)
        if quarantined > 0 {
            DiagLog.shared.log(.warn,
                "加载隔离：\(quarantined) 篇数据损坏已隔离"
                + "（原文保存在库内隔离区，导出备份随包附出）")
            DispatchQueue.main.async {
                self.notice = Lang.tf(
                    "notice.quarantine",
                    ["n": "\(quarantined)"])
            }
        }
        // 待删再水化（feat_recycle_bin 两态模型）：
        // 标记随备忘落盘，杀进程重开标记仍在——全
        // 部登记进回收集、不进列表，无到期、无启
        // 动真删；只读态同登记（集以落盘标记为唯
        // 一真相，写路径各自被 writeBlocked 拦）。
        // 旧窗模型在此按剩余窗分流（过期真删 / 未
        // 过期重 arm），随到期机制整套退役。
        loadStepMark(LaunchStep.rehydrate)
        var visible: [MemoItem] = []
        var marked: [(item: MemoItem, atMs: Int64)] = []
        for it in items {
            if let at = it.deletedAtMs {
                marked.append((it, at))
            } else {
                visible.append(it)
            }
        }
        publishMirror(visible: visible, marked: marked)
    }

    /// 镜像发布代次（fix_scroll_arch_debt D3）：
    /// 每次 publishMirror 执行点自增——分阶
    /// reload 的第二段发布以此判定窗口内镜像
    /// 是否已被整量发布顶替（是则自弃，见
    /// reloadStaged）。

    /// 镜像发布单点（自 reload 提炼，行为逐字
    /// 不变）：登记序经待删核心单点（确定性：
    /// atMs 升序、同值 id 升序），本函数据序
    /// 执行。主线程调用方（桥恢复/导入提交/重
    /// 试/只读进入）在此同步落定，后台调用方
    /// （开库链）仍异步——旧形态恒异步派发时，
    /// 恢复返回后同回合的同步消费方（场景步断
    /// 言、收尾清理）读到的仍是换库前镜像，且
    /// 迟到的发布块会反手覆盖清理结果把已删夹
    /// 具在列表里复活。不变量：主线程上 reload
    /// 返回 ⇒ memos/pendingDeletions 已与库
    /// 一致。
    func publishMirror(
        visible: [MemoItem],
        marked: [(item: MemoItem, atMs: Int64)],
        complete: Bool = true) {
        let registration =
            PendingDeletionCore.registrationOrder(
                marks: marked.map {
                    (id: $0.item.id, atMs: $0.atMs)
                })
        let rehydrated: [(item: MemoItem, atMs: Int64)] =
            registration.compactMap { r in
                guard let m = marked.first(
                    where: { $0.item.id == r.id })
                else { return nil }
                return (m.item, r.atMs)
            }
        let block = {
            self.mirrorPublishGeneration += 1
            self.memos = visible
            // 落盘态账本全量对齐（fix_persist_
            // premutation_leak）：发布集（可见 +
            // 待删）即落盘全集，集外旧账不留
            // （换库零残留）。
            self.persistedLedger.align(
                items: visible
                    + rehydrated.map { $0.item })
            // 快照完整性（线 AY）：分阶第一段为前
            // 缀子集，Spotlight 差分删除只认全量
            // 快照，子集发布不得触发删域。
            self.mirrorComplete = complete
            self.touchMemos()
            self.loadFailed = false
            self.loadStepMark(LaunchStep.attachNames)
            self.refreshAttachmentNames()
            // S9 延后：附件类型表非首帧必需（列表先
            // 出、类型回填后刷行），移出首帧前同步段。
            self.deferRefreshAttachmentTypes()
            // 待删集以本次落盘标记为唯一真相重建
            // （导入换库后旧 id 不得残留在新库集
            // 内）；toast 呈现随镜像换代一并收起
            // （呈现绑定的篇可能已不在新库）。
            self.dismissUndoToast()
            self.pendingDeletions.removeAll()
            for entry in rehydrated {
                let it = entry.item
                self.pendingDeletions[it.id] =
                    (it, entry.atMs)
                DiagLog.shared.log(.info,
                    "待删再水化 id=\(it.id)（回收页）")
            }
        }
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }

    /// 冷启分阶 reload（fix_scroll_arch_debt
    /// D3）：只供 load() 开库链——其余 reload
    /// 调用方（桥恢复/导入/重试/只读进入）依
    /// 赖「主线程返回即镜像一致」不变量，仍走
    /// 整量 reload 不分阶。分阶两段：
    /// 第一段——原始阵按 rawMemoOrder 排序后
    /// 取首 stagedFirstCount 篇建 Item 并发布
    /// （排序后前缀 = 整量 parse 序的前缀，首
    /// 屏行集与整量逐项一致、不缺行），onFirst
    /// 在第一段发布块之后经主队列派发（FIFO
    /// 同队列 ⇒ 回调时首段已落镜像）；
    /// 第二段——余篇在后台建完后整量发布：发
    /// 布前以代次判定窗口内是否有整量发布顶
    /// 替（有则自弃——顶替者已以库为真相整量
    /// 发布，镜像完备），未被顶替则以现行镜
    /// 像为准合并（窗口内编辑过的篇以镜像版
    /// 本为准、窗口内软删的篇以现行待删集为
    /// 准），completion 在第二段发布块之后派
    /// 发。两段各记 LAUNCH staged 行（篇数/两
    /// 段墙钟），整量口径由景 staged 等价步逐
    /// id 对照 Library.parse 锁。窗口语义：
    /// publishMirror 以传入 marked 重建待删登
    /// 记——第一段窗口内 rest 段的待删登记暂
    /// 缺（回收页该窗内少列），finish 发布以
    /// 全集补齐；发布纯镜像面、不动盘面，窗
    /// 口内进程终止下次冷启整量重 parse 自愈。
    func reloadStaged(
        lib: MomentLibrary,
        onFirst: @escaping () -> Void,
        completion: @escaping () -> Void) throws {
        loadStepMark(LaunchStep.readList)
        let json = try lib.listMemosJson()
        loadStepMark(LaunchStep.readParse)
        let t0 = CFAbsoluteTimeGetCurrent()
        guard let (raws, quarantined) =
            Self.parseRawArray(json) else {
            // 本体解析失败与 parse 的「失败即空
            // 集」口径同收口：单段发布空集、两
            // 回调同轮派发，不另立分叉。
            publishMirror(visible: [], marked: [],
                          complete: false)
            DispatchQueue.main.async {
                onFirst()
                completion()
            }
            return
        }
        if quarantined > 0 {
            DiagLog.shared.log(.warn,
                "加载隔离：\(quarantined) 篇数据损坏已隔离"
                + "（原文保存在库内隔离区，导出备份随包附出）")
            DispatchQueue.main.async {
                self.notice = Lang.tf(
                    "notice.quarantine",
                    ["n": "\(quarantined)"])
            }
        }
        loadStepMark(LaunchStep.rehydrate)
        let sorted = raws.sorted(by: Self.rawMemoOrder)
        // 全序单阵：两段同源于已排序原始阵的建
        // Item 序——第一段为其前缀、第二段续建
        // 拼接，拼接序即整量 parse 序（等价的
        // 结构前提，景逐 id 锁）。
        var allItems: [MemoItem] = []
        allItems.reserveCapacity(sorted.count)
        for raw in sorted.prefix(Self.stagedFirstCount) {
            allItems.append(Self.makeItem(raw))
        }
        let firstCount = allItems.count
        // 第一段：首屏前缀待删分流后发布。
        var firstVisible: [MemoItem] = []
        var firstMarked: [(item: MemoItem,
                           atMs: Int64)] = []
        for it in allItems {
            if let at = it.deletedAtMs {
                firstMarked.append((it, at))
            } else {
                firstVisible.append(it)
            }
        }
        let firstMs = Int(
            (CFAbsoluteTimeGetCurrent() - t0) * 1000)
        publishMirror(visible: firstVisible,
                      marked: firstMarked,
                      complete: false)
        // 代次基线盒：基线只能在主队列上、第一
        // 段发布块执行后读（发布块与下方两块同
        // 队列 FIFO，盒的读写全在主队列、无竞
        // 态）；第二段以基线判定窗口内顶替。
        final class GenBox { var value = -1 }
        let genBox = GenBox()
        DispatchQueue.main.async {
            genBox.value = self.mirrorPublishGeneration
            DiagLog.shared.log(.info,
                "LAUNCH staged first "
                + "n=\(firstVisible.count) "
                + "ms=\(firstMs)")
            onFirst()
        }
        // 第二段：余篇续建（本函数在开库链的后
        // 台队列上执行，就地续建即后台段）。
        for raw in sorted.dropFirst(
            Self.stagedFirstCount) {
            allItems.append(Self.makeItem(raw))
        }
        let totalMs = Int(
            (CFAbsoluteTimeGetCurrent() - t0) * 1000)
        let restCount = sorted.count - firstCount
        // 整量发布块（主队列）：代次已被顶替则
        // 自弃；否则按全序单阵分流发布，分流以
        // 执行点的现行镜像为准合并——窗口内被
        // 软删的篇以现行待删登记为准、窗口内编
        // 辑过的篇以镜像版本为准（persist 已写
        // 库并同步镜像，旧解析版不得回滚它）。
        let finish = {
            if genBox.value < 0
                || self.mirrorPublishGeneration
                    != genBox.value {
                DiagLog.shared.log(.info,
                    "LAUNCH staged rest skipped "
                    + "(mirror superseded) src=library-launch")
            } else {
                let mirrorById = Dictionary(
                    self.memos.map { ($0.id, $0) },
                    uniquingKeysWith: { first, _ in
                        first })
                var visible: [MemoItem] = []
                var marked: [(item: MemoItem,
                               atMs: Int64)] = []
                for it in allItems {
                    if let reg = self.pendingDeletions[
                        it.id] {
                        marked.append((reg.0, reg.1))
                    } else if let at = it.deletedAtMs {
                        marked.append((it, at))
                    } else if let live =
                        mirrorById[it.id] {
                        visible.append(live)
                    } else {
                        visible.append(it)
                    }
                }
                self.publishMirror(visible: visible,
                                   marked: marked)
                DiagLog.shared.log(.info,
                    "LAUNCH staged rest "
                    + "n=\(restCount) "
                    + "ms=\(totalMs)")
            }
            completion()
        }
        // finish 恒异步派发：与第一段发布块、
        // onFirst 块同队列 FIFO 串行——基线盒
        // 必在 finish 前就绪，与调用线程无关
        // （主线程同步调用时若在此直执 finish，
        // 基线未设会令第二段恒自弃）。
        DispatchQueue.main.async(execute: finish)
    }

    /// 分阶首段规模：排序后前缀篇数（首屏约
    /// 十余行含组头，48 篇覆盖多屏且保证首屏
    /// 所属组在前缀内成形）。

    /// 场景判读入口（D3）：以现行句柄走分阶
    /// reload（与 load() 同路、同为后台队列执
    /// 行——分阶的段间 FIFO 协议以主队列串行
    /// 为前提，调用线程同步执行会令第二段基
    /// 线未设恒自弃，故入口整段派发后台）。
    /// 库未开回 false；读失败记行后仍派发
    /// completion（调用方以对账断言判读）。
    func reloadStagedFromBridge(
        onFirst: @escaping () -> Void,
        completion: @escaping () -> Void) -> Bool {
        guard let lib else { return false }
        DispatchQueue.global(qos: .userInitiated)
            .async {
                do {
                    try self.reloadStaged(
                        lib: lib,
                        onFirst: onFirst,
                        completion: completion)
                } catch {
                    DiagLog.shared.log(.error,
                        "分阶重载失败: \(error)")
                    DispatchQueue.main.async {
                        completion()
                    }
                }
            }
        return true
    }

    func retryLoad() {
        // 按结局置位：失败如实回到失败态并记行，不再
        // 先清标志再 try? 吞错跌落假空态。
        if lib == nil { load(); return }
        guard let lib else { return }
        do {
            try reload(lib: lib)
        } catch {
            loadFailed = true
            DiagLog.shared.log(.error,
                "重试加载失败: \(error)")
        }
    }

}

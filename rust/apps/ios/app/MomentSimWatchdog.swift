// 看门狗前台感知景（线 W，2026-12-18 真机
// 日志后台唤醒误响）：复查裁决表 + 前台累计
// 计时 + 真钩子时序（挂起不响/回前台宽限未
// 满不响/前台真挂死仍响），仅 sim 编入。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS

extension AuditMdRunner {
    func planWatchdogFg() {
        step(0.5) {
            // 裁决表（纯函数单点）：后台复查不响
            // 是本线判别行（旧内联复查只看
            // didLoad、挂起流逝宽限即误响）。
            let now: CFAbsoluteTime = 10_000
            // 宽限/期限认产品令牌现算，景侧不
            // 复刻秒数（令牌改值步长同步）。
            let grace = Library.watchdogGraceSeconds
            func dec(_ didLoad: Bool, _ safe: Bool,
                     _ genOK: Bool,
                     _ since: CFAbsoluteTime?)
                -> Library.WatchdogRecheckDecision {
                Library.watchdogRecheckDecision(
                    didLoad: didLoad, bootIsSafe: safe,
                    genOK: genOK,
                    foregroundSince: since,
                    now: now, grace: grace)
            }
            func row(_ name: String,
                     _ got: Library
                         .WatchdogRecheckDecision,
                     _ want: Library
                         .WatchdogRecheckDecision) {
                self.log("watchdogfg \(name) "
                    + "\(got == want ? "PASS" : "FAIL")"
                    + " got=\(got) want=\(want)")
            }
            row("loaded-drop", dec(true, false, true,
                                   now - grace * 5),
                .drop)
            row("safe-drop", dec(false, true, true,
                                 now - grace * 5),
                .drop)
            row("gen-drop", dec(false, false, false,
                                now - grace * 5),
                .drop)
            row("bg-reschedule",
                dec(false, false, true, nil),
                .reschedule(after: grace))
            row("grace-reschedule",
                dec(false, false, true,
                    now - grace / 2),
                .reschedule(after: grace / 2))
            row("fg-fire",
                dec(false, false, true,
                    now - grace - 1),
                .fire)
            // 前台累计计时：挂起跨度剔除。
            let fg1 = Library.foregroundMs(
                uptime: 160, t0: 100,
                suspendedAccumMs: 20_000,
                suspendStartUptime: 150)
            self.log("watchdogfg fgmath-suspended "
                + "\(fg1 == 30_000 ? "PASS" : "FAIL")"
                + " ms=\(fg1)")
            let fg2 = Library.foregroundMs(
                uptime: 160, t0: 100,
                suspendedAccumMs: 0,
                suspendStartUptime: nil)
            self.log("watchdogfg fgmath-plain "
                + "\(fg2 == 60_000 ? "PASS" : "FAIL")"
                + " ms=\(fg2)")
        }
        step(0.5) {
            // 真钩子时序：伪造未加载态布防后挂起，
            // 12s 期限在挂起中流逝不得响。
            self.library.didLoad = false
            self.library.watchdogFired = false
            self.library.armWatchdog()
            self.library.watchdogSceneSuspended()
            self.log("watchdogfg armed-suspended")
        }
        step(Library.watchdogSeconds
            + Library.watchdogGraceSeconds) {
            let fired = self.library.watchdogFired
            self.log("watchdogfg suspended-nofire "
                + "\(!fired ? "PASS" : "FAIL")"
                + " fired=\(fired ? 1 : 0)")
            self.library.watchdogSceneResumed()
        }
        step(Library.watchdogGraceSeconds + 1) {
            // 回前台重布防满窗：宽限+1 内不得响
            // （宽限与期限窗均未满）。
            let fired = self.library.watchdogFired
            self.log("watchdogfg resumed-nofire "
                + "\(!fired ? "PASS" : "FAIL")"
                + " fired=\(fired ? 1 : 0)")
        }
        step(Library.watchdogSeconds) {
            // 前台真挂死：期限+宽限满（本步与
            // 上步合计）仍未加载必须响。
            let fired = self.library.watchdogFired
            self.log("watchdogfg fg-hang-fire "
                + "\(fired ? "PASS" : "FAIL")"
                + " fired=\(fired ? 1 : 0)")
            self.library.didLoad = true
            self.library.dismissWatchdog()
            self.library.cancelWatchdog()
        }
    }
}

// wave0-proto 波0 原型开态冒烟景（L2 登记）：
// 原型逐项开态冒烟——单宿主/scrollPosition/
// 内容玻璃默认/组字零写两档/三指/transform 桶/
// callout 底角/量帧驱动。逐项 PASS/FAIL/SKIP
// 分开记（SKIP 不入 tally、不假绿；真三指
// 模拟器无投递面明标 SKIP），帧时不作判据。
// 行前缀 wave0，DONE tally 与 workflow grep
// "wave0 .* PASS|FAIL" 同式（SimCheckTally）。
// 逐段落盘（2026-12-30 两轮单景 INCONCLUSIVE
// 定因修复）：每子项 start/done 带 t= 秒戳
// wave0-note 逐段 flush（note 不入 tally），
// 主队列心跳证主线程存活；各 wait 有界、
// 超时记 wait-timeout 行后继续既有链（chk
// 判红不静默）；后台看门狗在量测 budget
// （注册表 600）内 480s 收尾 DONE-FAIL——
// 主线程挂死时 main 队列定时器全停，旧形
// 只剩起账行烧满 600 判 measure-missing，
// 新形 DONE 必达、末段 phase 一行定责。
extension ListView {
    func openWave0ProtoScene() {
        let runner = Wave0ProtoRunner(
            library: library)
        Wave0ProtoRunner.retained = runner
        runner.start { ed in
            nav.editorHost.pushEditor(
                ed, kind: "open") { item in
                openLinkedMemo(item)
            }
        }
    }
}

final class Wave0ProtoRunner {
    static var retained: Wave0ProtoRunner?
    let library: Library
    var ed: EditorModel!
    var pushEditor: ((EditorModel) -> Void)?
    var lines: [String] = []
    var diagBase = 0
    // 逐段账（后台看门狗与主队列共写，锁单点
    // 串行化 lines/phase/finished 与落盘快照）。
    let lock = NSLock()
    var t0 = Date()
    var phaseName = "boot"
    var finishedFlag = false

    init(library: Library) {
        self.library = library
    }

    var elapsed: Int {
        Int(Date().timeIntervalSince(t0))
    }
    func log(_ s: String) {
        lock.lock()
        lines.append(s)
        let snap = lines
        lock.unlock()
        DiagLog.shared.log(.info, "WAVE0 " + s)
        dump(snap)
    }
    // 子项逐段 note：start/done/wait-timeout
    // 均即时 flush 带 t= 秒戳，停滞点认末行。
    func note(_ s: String) {
        log("wave0-note \(s) t=\(elapsed)")
    }
    func begin(_ name: String) {
        lock.lock()
        phaseName = name
        lock.unlock()
        note("\(name) start")
    }
    func endPhase(_ name: String) {
        note("\(name) done")
    }
    // 主队列心跳：note 停更即主线程挂死，
    // 与后台看门狗 DONE-FAIL 的 phase 对账。
    func heartbeat() {
        after(30) {
            self.lock.lock()
            let done = self.finishedFlag
            let ph = self.phaseName
            self.lock.unlock()
            if done { return }
            self.note("heartbeat phase=\(ph)")
            self.heartbeat()
        }
    }
    // 后台看门狗：480s（量测 budget 600 内）
    // 未 finish 即收尾 DONE-FAIL。只写量测
    // 文件不碰 DiagLog（@Published 非后台
    // 安全）；finish 先行则恒 no-op。
    func armWatchdog() {
        DispatchQueue.global(qos: .utility)
            .asyncAfter(deadline: .now() + 480) {
                self.lock.lock()
                if self.finishedFlag {
                    self.lock.unlock()
                    return
                }
                self.finishedFlag = true
                let ph = self.phaseName
                self.lines.append(
                    "wave0 watchdog FAIL "
                    + "phase=\(ph) "
                    + "elapsed=\(self.elapsed) "
                    + "reason=no-finish-in-480s")
                self.lines.append(
                    "DONE lines=\(self.lines.count) "
                    + SimCheckTally.suffix(
                        lines: self.lines,
                        prefix: "wave0")
                    + " t=\(self.elapsed)")
                let snap = self.lines
                self.lock.unlock()
                self.dump(snap)
            }
    }
    func chk(_ name: String, _ ok: Bool,
             _ detail: String) {
        log("wave0 \(name) "
            + "\(ok ? "PASS" : "FAIL") \(detail)")
    }
    func skip(_ name: String, _ detail: String) {
        log("wave0 \(name) SKIP \(detail)")
    }
    func dump(_ snap: [String]) {
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? snap.joined(separator: "\n").write(
            to: dir.appendingPathComponent(
                "audit-md-wave0-proto.txt"),
            atomically: true, encoding: .utf8)
    }
    func finish() {
        // 幂等：看门狗已收尾 DONE-FAIL 后
        // 主队列迟到 finish 不覆写终局账。
        lock.lock()
        if finishedFlag {
            lock.unlock()
            return
        }
        finishedFlag = true
        lock.unlock()
        // 收口关全部原型键，不留开态污染同装
        // 后续景（驱动仍在跑会话时 measure 键
        // 已清，finishAll 自清余键）。
        ScrollPositionProtoGate.set(false)
        SystemUndoGestureGate.set(false)
        ComposeZeroWriteGate.set(0)
        SingleHostGate.setProto(false)
        SingleHostGate.setMeasure(false)
        UserDefaults.standard.set(
            false,
            forKey: ScrollArmGate.measureKey)
        lock.lock()
        let doneLine = "DONE lines=\(lines.count) "
            + SimCheckTally.suffix(
                lines: lines, prefix: "wave0")
            + " t=\(elapsed)"
        lock.unlock()
        log(doneLine)
    }

    // Diag 决策行读面：只认本景起账后行，
    // 不拿启动期/先行景行充数。
    func diagLines(since mark: Int? = nil)
        -> [String] {
        let today = DiagLog.shared.today
        let from = min(mark ?? diagBase,
                       today.count)
        return today[from...].map(\.text)
    }
    func diagHas(_ needle: String,
                 since mark: Int? = nil) -> Bool {
        diagLines(since: mark).contains {
            $0.contains(needle)
        }
    }
    func diagField(_ needle: String,
                   _ field: String,
                   since mark: Int? = nil) -> Int {
        for line in diagLines(since: mark)
        where line.contains(needle) {
            for part in line.split(separator: " ")
            where part.hasPrefix(field + "=") {
                return Int(part.dropFirst(
                    field.count + 1)) ?? -1
            }
        }
        return -1
    }

    func after(_ delay: Double,
               _ body: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + delay) { body() }
    }
    // 等待点有界单点：超时记 wait-timeout
    // 行（label+budget）后 body(false) 继续
    // 既有链判红/收尾，不静默吞、不无限等。
    func wait(_ label: String, _ timeout: Double,
              _ cond: @escaping () -> Bool,
              _ body: @escaping (Bool) -> Void) {
        waitInner(label, timeout, budget: timeout,
                  cond, body)
    }
    func waitInner(_ label: String,
                   _ timeout: Double,
                   budget: Double,
                   _ cond: @escaping () -> Bool,
                   _ body: @escaping (Bool) -> Void) {
        if cond() { body(true); return }
        if timeout <= 0 {
            note("\(label) wait-timeout "
                + "budget=\(Int(budget))")
            body(false)
            return
        }
        after(0.25) {
            self.waitInner(label, timeout - 0.25,
                           budget: budget,
                           cond, body)
        }
    }
    var ui: EditorView.EditorUI? {
        EditorView.EditorUI.simCurrent
    }
    var scrollView: UIScrollView? {
        ui?.scrollViewByKey["single"]?.sv
    }
    func para(_ id: String, _ text: String)
        -> BlockState {
        BlockState(node: [
            "id": id, "type": "paragraph",
            "children": [[ "text": text ]],
        ])
    }

    func start(push: @escaping (EditorModel) -> Void) {
        pushEditor = push
        t0 = Date()
        // 起账即落盘：dispatch 到达与否可判读，
        // 不与量测缺失同形。看门狗+心跳同拍
        // 起账，后续每段停滞都有末行定责。
        log("wave0-note start t=0")
        armWatchdog()
        heartbeat()
        begin("setup")
        diagBase = DiagLog.shared.today.count
        // 开态置键（开篇前）：scrollPosition/
        // 三指/单宿主三键开，组字档与
        // 量帧驱动后置逐项翻。非种子合成篇
        // 先行：单宿主资格不入、余原型同篇验。
        UserDefaults.standard.set(
            false,
            forKey: ScrollArmGate.measureKey)
        UserDefaults.standard.set(
            false, forKey: ScrollRestoreGate.offKey)
        ScrollLazyGate.set(false)
        SingleHostGate.setMeasure(false)
        ComposeZeroWriteGate.set(0)
        ScrollPositionProtoGate.set(true)
        SystemUndoGestureGate.set(true)
        SingleHostGate.setProto(true)
        // scrollPosition 落位锚预置：单列面
        // 锚 w0-p30，开篇 restore 入口+apply
        // 决策行与终 offset 同判。
        var anchors = UserDefaults.standard
            .dictionary(forKey: "scrollRestoreAnchors")
            as? [String: String] ?? [:]
        anchors["sim-wave0-proto"] =
            "single|w0-p30|0|0"
        UserDefaults.standard.set(
            anchors, forKey: "scrollRestoreAnchors")
        var blocks: [BlockState] = [
            para("w0-anchor", "波0冒烟对照行"),
            para("w0-compose", ""),
            BlockState(node: [
                "id": "w0-callout",
                "type": "callout",
                "calloutType": "info",
                "children": [[ "text": "卡面：" ]],
            ]),
            BlockState(node: [
                "id": "w0-code",
                "type": "codeBlock",
                "children": [[ "text": "let x = " ]],
            ]),
        ]
        for i in 0..<60 {
            blocks.append(para(
                "w0-p\(i)",
                "波0冒烟第\(i)段：滚动与落位"
                + "量测撑高文本，逐段同构。"))
        }
        let item = MemoItem(
            id: "sim-wave0-proto",
            title: "wave0-proto", pinned: false,
            createdAt: Clock.isoNow(),
            updatedAt: Clock.isoNow(),
            blocks: blocks)
        note("setup gates-set")
        ed = EditorModel(item: item,
                         library: library)
        ed.wantsInitialFocus = false
        note("setup model-built")
        push(ed)
        note("setup pushed")
        endPhase("setup")
        after(1.0) { self.phaseEntry() }
    }

    // 内容玻璃默认 + scrollPosition 入口/落位 +
    // 单宿主非种子不入，三项同拍判读。
    func phaseEntry() {
        begin("entry")
        GlassFace.logDecision()
        wait("entry", 20, {
            self.diagHas(
                "scroll-pos-proto apply")
                && (self.scrollView?
                    .contentOffset.y ?? 0) > 300
        }) { _ in
            let entry = self.diagHas(
                "scroll-pos-proto entry=restore on=1")
            let apply = self.diagHas(
                "scroll-pos-proto apply")
            let offset = Int(
                self.scrollView?.contentOffset.y
                    ?? -1)
            self.chk(
                "scrollpos",
                entry && apply && offset > 300,
                "entry=\(entry ? 1 : 0) "
                + "apply=\(apply ? 1 : 0) "
                + "offset=\(offset)")
            // 内容层玻璃默认终态（2026-12-30
            // 加回裁定）：GLASS 决策行在位且无
            // 去玻璃开关字段、正文面渲染在位。
            let glassLine = self.diagHas(
                "GLASS branch=")
                && !self.diagHas("contentGlass=")
            self.chk(
                "glass",
                glassLine
                    && self.scrollView != nil
                    && self.ed.blocks.count > 0,
                "line=\(glassLine ? 1 : 0) "
                + "blocks=\(self.ed.blocks.count)")
            // 非种子篇单宿主永不入：无 active
            // 行且正文面照常物化（回退现行）。
            let activeOther = self.diagHas(
                "SINGLEHOST active seedKind=other")
            self.chk(
                "singlehost-nonseed",
                !activeOther
                    && self.ed.tvForBlock(
                        "w0-compose") != nil,
                "seedKind=other "
                + "active=\(activeOther ? 1 : 0)")
            if let sv = self.scrollView {
                sv.contentOffset.y =
                    -sv.adjustedContentInset.top
            }
            self.endPhase("entry")
            self.after(1.2) { self.phaseCallout() }
        }
    }

    // callout 底角：游程末段面底入界，
    // 与 atom-overflow 同口径 overflow≤-1
    // 且面底距段帧底=bottomPad 令牌派生。
    func phaseCallout() {
        begin("callout")
        wait("callout", 10, {
            guard let tv = self.ed.tvForBlock(
                    "w0-callout"),
                  let rc = tv.delegate
                    as? RunCoordinator
            else { return false }
            return rc.faceLayers["w0-callout"]
                != nil
                && rc.segmentFrames["w0-callout"]
                    != nil
        }) { _ in
            var ok = false
            var detail = "notv"
            if let b = self.ed.blocks.first(
                    where: { $0.id == "w0-callout" }),
               let tv = self.ed.tvForBlock(b.id),
               let rc = tv.delegate
                    as? RunCoordinator,
               let seg = rc.segmentFrames[b.id],
               let face = rc.faceLayers[b.id] {
                let overflow = face.frame.maxY
                    - tv.bounds.height
                let pad = RunStyle.bottomPad(b)
                ok = overflow <= -1
                    && abs(face.frame.maxY
                           - seg.maxY - pad) <= 1
                detail = "overflow="
                    + String(format: "%.1f",
                             Double(overflow))
                    + " pad="
                    + String(format: "%.1f",
                             Double(pad))
                    + " tvH=\(Int(tv.bounds.height))"
            }
            self.chk("callout-tail", ok, detail)
            self.endPhase("callout")
            self.phaseCompose(mode: 1) {
                self.phaseCompose(mode: 2) {
                    self.phaseUndo()
                }
            }
        }
    }

    // 组字零写两档：半拟真 setMarkedText
    // 逐字增长后 unmarkText 提交，认
    // compose-proto 汇总行 proto/keys/
    // markedMax（真 IME 时序不冒充）。
    func phaseCompose(mode: Int,
                      next: @escaping () -> Void) {
        begin("compose-\(mode)")
        ComposeZeroWriteGate.set(mode)
        after(1.2) {
            self.wait("compose-\(mode)-tv", 10, {
                self.ed.tvForBlock("w0-compose")?
                    .window != nil
            }) { _ in
                guard let tv = self.ed.tvForBlock(
                        "w0-compose") else {
                    self.chk(
                        "compose-\(mode)", false,
                        "reason=no-tv")
                    self.endPhase("compose-\(mode)")
                    next()
                    return
                }
                _ = tv.becomeFirstResponder()
                var marked = ""
                for ch in "ni ding ding ni" {
                    marked.append(ch)
                    tv.setMarkedText(
                        marked,
                        selectedRange: NSRange(
                            location: marked.count,
                            length: 0))
                }
                self.after(0.6) {
                    tv.unmarkText()
                    self.wait(
                        "compose-\(mode)-round", 10, {
                        self.diagLines().contains {
                            $0.contains(
                                "compose-proto round=")
                            && $0.contains(
                                "proto=\(mode) ")
                        }
                    }) { found in
                        let keys = self.diagField(
                            "proto=\(mode) keys=",
                            "keys")
                        let markedMax = self.diagField(
                            "proto=\(mode) keys=",
                            "markedMax")
                        self.chk(
                            "compose-\(mode)",
                            found && keys > 0
                                && markedMax > 0,
                            "keys=\(keys) "
                            + "markedMax=\(markedMax)")
                        self.endPhase(
                            "compose-\(mode)")
                        next()
                    }
                }
            }
        }
    }

    // 三指：开态识别器退场（滚动面三指
    // swipe 零在席）+正文 .default +
    // undoManager 投递终点 route 分责行；
    // 真三指手势模拟器无投递面，SKIP 明标。
    func phaseUndo() {
        begin("undo")
        wait("undo", 10, {
            self.ed.tvForBlock("w0-compose")?
                .window != nil
                && self.scrollView != nil
        }) { _ in
            let tv = self.ed.tvForBlock("w0-compose")
            let swipe3 = (self.scrollView?
                .gestureRecognizers ?? []).filter {
                    ($0 as? UISwipeGestureRecognizer)?
                        .numberOfTouchesRequired == 3
                }.count
            let isDefault = tv?
                .editingInteractionConfiguration
                == .default
            self.chk(
                "undo-recognizers",
                SystemUndoGestureGate.on
                    && isDefault && swipe3 == 0,
                "gate=\(SystemUndoGestureGate.on ? 1 : 0) "
                + "default=\(isDefault ? 1 : 0) "
                + "swipe3=\(swipe3)")
            tv?.undoManager?.undo()
            self.after(0.5) {
                let engine = self.diagHas(
                    "undo route=engine-undo-manager")
                let swipe = self.diagHas(
                    "undo route=undo-swipe-engine")
                self.chk(
                    "undo-route-manager",
                    engine && !swipe,
                    "engine=\(engine ? 1 : 0) "
                    + "swipe=\(swipe ? 1 : 0)")
                self.skip(
                    "undo-gesture",
                    "reason=no-real-three-finger"
                    + "-in-simulator")
                self.endPhase("undo")
                self.phaseTransform()
            }
        }
    }

    // transform 桶：程序化滚动后帧会话行
    // geoTransformN>0（字段在位且求值入账；
    // 帧时数值不作判据）。
    func phaseTransform() {
        begin("transform")
        after(1.6) {
            let mark = DiagLog.shared.today.count
            guard let sv = self.scrollView else {
                self.chk("transform", false,
                         "reason=no-scroll-view")
                self.endPhase("transform")
                self.phaseStudio()
                return
            }
            sv.contentOffset.y =
                -sv.adjustedContentInset.top
            for i in 1...12 {
                self.after(Double(i) * 0.12) {
                    sv.contentOffset.y += 120
                }
            }
            self.after(1.8) {
                self.wait("transform", 15, {
                    self.diagField(
                        "geoTransformN=",
                        "geoTransformN",
                        since: mark) > 0
                }) { found in
                    let n = self.diagField(
                        "geoTransformN=",
                        "geoTransformN",
                        since: mark)
                    self.chk(
                        "transform", found && n > 0,
                        "geoTransformN=\(n)")
                    self.endPhase("transform")
                    self.phaseStudio()
                }
            }
        }
    }

    // 单宿主：demo_studio 单列开态，认
    // SINGLEHOST active 行 + registry
    // snapshot（attrLen>0/tk2=1/表面串长
    // 与 attrLen 恒等=内容完整）；编译
    // 回退记 fallback 字段判红不冒充。
    func phaseStudio() {
        begin("singlehost")
        ComposeZeroWriteGate.set(0)
        SystemUndoGestureGate.set(false)
        EditorHostingController.active?
            .navigationController?
            .popViewController(animated: false)
        wait("singlehost-pop", 10, {
            EditorHostingController.active == nil
        }) { _ in
            if !self.library.memos.contains(
                    where: {
                        $0.id == Library.studioSeedId
                    }),
               let (items, _) = Library.parseStrict(
                    "[" + Library.studioSeedMemo(
                        now: Date()) + "]"),
               let m = items.first {
                self.library.memos.insert(m, at: 0)
                self.library.touchMemos()
            }
            guard let item = self.library.memos
                    .first(where: {
                        $0.id == Library.studioSeedId
                    }) else {
                self.chk("singlehost", false,
                         "reason=studio-missing")
                self.skip(
                    "driver",
                    "reason=studio-missing")
                self.endPhase("singlehost")
                self.finish()
                return
            }
            SingleHostGate.setProto(true)
            let studio = EditorModel(
                item: item, library: self.library)
            studio.wantsInitialFocus = false
            self.ed = studio
            self.note("singlehost pushed")
            self.pushEditor?(studio)
            self.wait("singlehost", 25, {
                self.diagHas(
                    "SINGLEHOST active "
                    + "seedKind=studio")
                || self.diagHas(
                    "SINGLEHOST fallback")
            }) { _ in
                let snap = SingleHostRegistry
                    .shared.snapshot()
                let surfaceLen = SingleHostRegistry
                    .shared.surface?
                    .attributedText.length ?? -1
                let active = self.diagHas(
                    "SINGLEHOST active "
                    + "seedKind=studio")
                let wide = self.ui?.wide ?? true
                self.chk(
                    "singlehost",
                    active && !wide
                        && snap.tk2 == 1
                        && snap.attrLen > 0
                        && snap.fallback == "-"
                        && surfaceLen == snap.attrLen
                        && snap.contentH > 0,
                    "active=\(active ? 1 : 0) "
                    + "wide=\(wide ? 1 : 0) "
                    + "tk2=\(snap.tk2) "
                    + "attrLen=\(snap.attrLen) "
                    + "surfaceLen=\(surfaceLen) "
                    + "faceN=\(snap.faceN) "
                    + "foldingN=\(snap.foldingN) "
                    + "contentH=\(snap.contentH) "
                    + "fallback=\(snap.fallback)")
                self.endPhase("singlehost")
                self.phaseDriver()
            }
        }
    }

    // 量帧驱动：scrollArmMeasure 开 +
    // cycles=1，翻关单宿主使现行行物化
    // 触发 maybeStart，认首会话 settle/
    // scroll-start/session-done 三行。
    func phaseDriver() {
        begin("driver")
        UserDefaults.standard.set(
            1, forKey: ScrollArmGate.cyclesKey)
        UserDefaults.standard.set(
            true,
            forKey: ScrollArmGate.measureKey)
        SingleHostGate.setProto(false)
        wait("driver", 90, {
            self.diagHas("SCROLLARM session-done")
        }) { found in
            let settle = self.diagHas(
                "SCROLLARM settle")
            let start = self.diagHas(
                "SCROLLARM scroll-start")
            let done = self.diagHas(
                "SCROLLARM session-done")
            let abort = self.diagHas(
                "SCROLLARM abort")
            self.chk(
                "driver",
                found && settle && start && done,
                "settle=\(settle ? 1 : 0) "
                + "scrollStart=\(start ? 1 : 0) "
                + "sessionDone=\(done ? 1 : 0) "
                + "abort=\(abort ? 1 : 0)")
            self.endPhase("driver")
            self.finish()
        }
    }
}
#endif

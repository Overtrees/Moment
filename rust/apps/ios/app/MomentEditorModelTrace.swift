// MomentEditorModelTrace.swift：EditorModel 作用域拆分（CREATE 计时面）
// [216] 体量锁拆分（fix_sz216_split_20261205）：新建→首帧
// 分段量测的记点/收口方法自 MomentEditorModel.swift 迁出，
// 纯搬移、行为等价；计时戳字段（存储属性）留核心文件。
import Foundation
import SwiftUI
import UIKit

extension EditorModel {
    /// 分段毫秒（0.9.48 口径）：两端基点都已记且
    /// 后者晚于前者才出数，否则 "na"——取代旧 ms()
    /// 的 -1/巨值双缺陷（基点未记时旧实现以 0 为基
    /// 点返回 Int(now×1000) 量级假数，focus 段曾不
    /// 可作判据，第二轮排查第六节定案）。
    private func traceMs(_ a: CFAbsoluteTime,
                         _ b: CFAbsoluteTime) -> String {
        (a > 0 && b > a)
            ? "\(Int((b - a) * 1000))" : "na"
    }

    /// 置位点（四新建入口在 nav.dest 置位后调用）：
    /// 把 pre 段切成「建篇+模型」与「置位→出现」。
    func noteCreateDest() {
        guard traceCreateStart > 0, traceDest == 0
        else { return }
        traceDest = CFAbsoluteTimeGetCurrent()
        DiagLog.shared.log(.trace,
            "CREATE dest id=\(item.id) "
            + "model2dest=\(traceMs(traceInitEnd, traceDest))ms")
    }

    /// 认领收口点（成功或有界重试耗尽时调用）：ok
    /// 位 + 认领时刻，S4 脆弱点（静默丢失）据此与
    /// 「一次成功」分辨。
    func recordCreateClaim(ok: Bool, inWindow: Bool) {
        guard traceCreateStart > 0, !traceClaimLogged
        else { return }
        traceClaimLogged = true
        traceClaim = CFAbsoluteTimeGetCurrent()
        traceClaimOk = ok
        traceClaimInWindow = inWindow
        DiagLog.shared.log(.trace,
            "CREATE claim id=\(item.id) "
            + "ok=\(ok ? 1 : 0) "
            + "inwindow=\(inWindow ? 1 : 0)")
    }

    /// 首块可见记点（块行 onAppear 首达点调用，
    /// 两渲染路——单列/栏列——同点）：首达为准、
    /// 其后行出现不覆写。纯读时钟打点，不改业务
    /// 时序；TRANSITION 行 firstblock 段据此出数。
    func noteFirstBlockVisible() {
        guard traceFirstBlock == 0 else { return }
        traceFirstBlock = CFAbsoluteTimeGetCurrent()
    }

    /// 键盘落定近似点（EditorView 背景读数 safeArea
    /// Insets.bottom 首次由 0 变非零时调用）。
    func noteCreateKb() {
        guard traceCreateStart > 0, traceKb == 0
        else { return }
        traceKb = CFAbsoluteTimeGetCurrent()
        DiagLog.shared.log(.trace,
            "CREATE kb id=\(item.id) "
            + "dest2kb=\(traceMs(traceDest, traceKb))ms")
    }

    /// EditorView body 轮数（S2 量测）：body 入口
    /// 每轮 +1，settle 行汇总。
    func noteBodyPass() {
        bodyPassTotal += 1
        guard traceCreateStart > 0 else { return }
        traceBodyPasses += 1
    }

    /// 出现点（EditorView.onAppear 调用）：记出现
    /// 时刻，先出一行 create/pre 两段；并约 0.5s 后
    /// 出 settle 总账（转场 0.35s + 键盘落定都在窗
    /// 内，一行定案四嫌疑）。
    func markCreateAppear() {
        guard traceCreateStart > 0, traceAppear == 0
        else { return }
        traceAppear = CFAbsoluteTimeGetCurrent()
        let createMs = Int((traceCreateEnd
            - traceCreateStart) * 1000)
        let preMs = Int((traceAppear
            - traceCreateEnd) * 1000)
        DiagLog.shared.log(.trace,
            "CREATE appear id=\(item.id) "
            + "create=\(createMs)ms pre=\(preMs)ms")
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.5) { [weak self] in
            self?.logCreateSettle()
        }
    }

    /// 编辑页出现单点（线 CO 自 EditorView 抽出
    /// 守 1000 行红线）：打开留痕+搜索活动捐赠+
    /// 新建计时出现点，模型侧收敛——打开留痕认
    /// 全部入口（行点按/网格/右键菜单/wiki/反
    /// 向链接/系统回跳都经编辑页出现，一处记行
    /// 即全覆盖，Web row open 口径）；活动捐赠
    /// 同路触发（200 真机实证旧 openMemo 挂点
    /// 从未被用户路径触发），新建空篇由捐赠守
    /// 卫跳过、保存后经 saveNow 补捐。视图侧只
    /// 留菜单预建等 UI 面。
    func noteEditorAppear() {
        DiagLog.shared.log(.info,
            "APP row open \(item.id)")
        DiagLog.shared.log(.trace,
            "SCROLL open blocks=\(blocks.count) "
            + "types=\(blocks.map { $0.type }.joined(separator: ","))")
        SpotlightIndexer.shared
            .donateViewNoteActivity(memo: item)
        markCreateAppear()
    }

    /// 落焦收口（初始落焦认领成功点调用）：全程分
    /// 段一行出齐——create=建篇（落盘+入列）、model=
    /// 模型构造、appear=模型→出现、focus=置位→认
    /// 领（0.9.48 改基点：旧口径以出现点为基，认领
    /// 早于出现点时基点未记会算出巨值；现基点未记
    /// 一律 na）。
    func logCreateFocusTiming() {
        guard traceCreateStart > 0, !traceFocusLogged
        else { return }
        traceFocusLogged = true
        DiagLog.shared.log(.trace,
            "CREATE timing id=\(item.id) "
            + "create=\(traceMs(traceCreateStart, traceCreateEnd))ms "
            + "model=\(traceMs(traceCreateEnd, traceInitEnd))ms "
            + "appear=\(traceMs(traceInitEnd, traceAppear))ms "
            + "focus=\(traceMs(traceDest, traceClaim))ms")
    }

    /// settle 总账（onAppear 后 0.5s，markCreateAppear
    /// 约定）：create/model/dest/appear 分段 + 列表
    /// 归组趟数与总耗时 + 头像 FFI 耗时 + 编辑页
    /// body 轮数 + claim/kb 段，一行定案；收口后清
    /// Library 的量测开账旗。
    func logCreateSettle() {
        guard traceCreateStart > 0, !traceSettleLogged
        else { return }
        traceSettleLogged = true
        let lib = library
        let avatarSeg = lib.createTraceAvatarMs >= 0
            ? "\(lib.createTraceAvatarMs)" : "na"
        // claim 段口径（0.9.50 规范化）：与 CREATE
        // claim 行同形态 ok/inwindow；认领未达（戳未
        // 记）输出 na，不再印无判读意义的 ms 值。
        let claimSeg = traceClaim > 0
            ? "ok\(traceClaimOk ? 1 : 0)"
              + "/inwindow\(traceClaimInWindow ? 1 : 0)"
            : "na"
        DiagLog.shared.log(.trace,
            "CREATE settle id=\(item.id) "
            + "create=\(traceMs(traceCreateStart, traceCreateEnd))ms "
            + "model=\(traceMs(traceCreateEnd, traceInitEnd))ms "
            + "dest=\(traceMs(traceInitEnd, traceDest))ms "
            + "appear=\(traceMs(traceDest, traceAppear))ms "
            + "listpass=\(lib.createTraceListPasses)x"
            + "\(lib.createTraceListMs)ms "
            + "avatar=\(avatarSeg)ms "
            + "bodypass=\(traceBodyPasses) "
            + "claim=\(claimSeg) "
            + "kb=\(traceMs(traceDest, traceKb))ms")
        lib.createTraceActive = false
    }
}


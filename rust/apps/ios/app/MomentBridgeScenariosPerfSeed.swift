// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── MCP 桥场景库·性能量测景种子与驱动段（自 MomentBridgeScenariosPerf.swift 拆分）──
// BridgeScenarios 的 extension：perfSeed / perfHomeScrollView / perfDrive / perfFlipToken。
// 行为等价、只移不改；本段 4 处 private static 随迁放宽为 internal，逐处登记于拆分报告。

import Foundation
import UIKit

extension BridgeScenarios {
    static func perfSeed(
        _ ctx: BridgeScenarioContext, count: Int
    ) -> (ok: Bool, note: String) {
        let lib = ctx.library
        let imageCount = count <= 100 ? 12 : 24
        let mint = scenarioFidMint()
        var fids: [String] = []
        let renderer = UIGraphicsImageRenderer(
            size: CGSize(width: 1200, height: 900))
        for k in 0..<imageCount {
            let hue = CGFloat(k) / CGFloat(imageCount)
            let img = renderer.image { c in
                UIColor(hue: hue, saturation: 0.55,
                        brightness: 0.75, alpha: 1)
                    .setFill()
                c.fill(CGRect(x: 0, y: 0,
                              width: 1200, height: 900))
                for i in 0..<8 {
                    for j in 0..<6 {
                        UIColor(hue: hue
                                + CGFloat(i + j) * 0.02,
                                saturation: 0.7,
                                brightness: 0.45
                                    + CGFloat((i * j) % 5)
                                        * 0.09,
                                alpha: 1).setFill()
                        c.fill(CGRect(
                            x: CGFloat(i) * 150 + 8,
                            y: CGFloat(j) * 150 + 8,
                            width: 134, height: 134))
                    }
                }
            }
            guard let data = img.jpegData(
                compressionQuality: 0.82) else {
                return (false, "jpeg encode failed")
            }
            let fid = mint + "-img\(k)"
            lib.putAttachment(fid, data,
                              name: "perf-\(k).jpg")
            fids.append(fid)
        }
        ctx.measurements["sharedImageFids"] =
            fids.count
        let bodyText = "山川湖海与城市灯火交替出现，"
            + "记录每一次出发和抵达时的心情变化，"
            + "把沿途的风、雨和晚霞都收进这一页里。"
        for i in 0..<count {
            let item = lib.create()
            guard lib.memos.contains(
                where: { $0.id == item.id }) else {
                return (false,
                        "create did not land at \(i)")
            }
            var m = item
            m.title = UITestFixture.titleMark
                + String(ctx.runId.prefix(4))
                + " 性能样本 \(i)"
            m.pinned = (i % 25 == 0)
            let daysAgo = Double(i) * 400.0
                / Double(max(count, 1))
            let created = Date()
                .addingTimeInterval(
                    -daysAgo * 86400
                        - Double(i % 3600))
            m.createdAt = Clock.iso(created)
            m.updatedAt = Clock.iso(
                created.addingTimeInterval(3600))
            var nodes: [[String: Any]] = []
            if (i % 100) < 45 {
                let fid = fids[i % fids.count]
                if i % 3 == 0 {
                    nodes.append(gcGalleryNode(
                        [fid,
                         fids[(i + 1) % fids.count]]))
                } else {
                    nodes.append(
                        gcNode("image", fid: fid))
                }
            }
            let paras = 1 + (i % 3)
            for p in 0..<paras {
                var text = "性能样本正文 \(i)-\(p) "
                    + bodyText + bodyText
                if i % 10 == 0 && p == 0 {
                    text += " 松针泉"
                }
                if p == 0 && i % 5 == 0 {
                    text += " #性能 #样本"
                }
                nodes.append([
                    "id": "b-perf-" + UUID()
                        .uuidString.prefix(8)
                        .lowercased(),
                    "type": "paragraph",
                    "children": [["text": text]],
                ] as [String: Any])
            }
            m.blocks = nodes.map {
                BlockState(node: $0)
            }
            lib.persist(m)
            UITestFixture.register(item.id)
            ctx.fixtureIds.append(item.id)
        }
        return (true, "seeded \(count)")
    }

    /// 首页承载滚动视图（HomeScrollProbe.
    /// findScroll 同法：窗内面积最大且内容可滚
    /// 的 UIScrollView）。
    static func perfHomeScrollView()
        -> UIScrollView? {
        let windows = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
        guard let root = windows
            .first(where: { $0.isKeyWindow })?
            .rootViewController?.view
            ?? windows.first?
                .rootViewController?.view
        else { return nil }
        var best: UIScrollView?
        var bestArea: CGFloat = 0
        func walk(_ v: UIView) {
            if let sv = v as? UIScrollView,
               sv.contentSize.height
                > sv.bounds.height * 1.2 {
                let area = sv.bounds.width
                    * sv.bounds.height
                if area > bestArea {
                    bestArea = area
                    best = sv
                }
            }
            v.subviews.forEach(walk)
        }
        walk(root)
        return best
    }

    /// 定距定速驱动：16ms 一拍推进 contentOffset
    /// （经承载视图 KVO 真值路径送达，与手指滚动
    /// 同送达面、输入面不同）。
    static func perfDrive(
        _ sv: UIScrollView, distance: CGFloat,
        velocity: CGFloat, direction: CGFloat,
        deadline: Date,
        done: @escaping () -> Void) {
        var remaining = distance
        func step() {
            if remaining <= 0 || Date() > deadline {
                done()
                return
            }
            let adv = min(remaining, velocity * 0.016)
            let maxY = max(0,
                sv.contentSize.height
                    - sv.bounds.height
                    + sv.adjustedContentInset.bottom)
            let minY = -sv.adjustedContentInset.top
            var y = sv.contentOffset.y
                + direction * adv
            y = min(max(y, minY), maxY)
            sv.contentOffset = CGPoint(
                x: sv.contentOffset.x, y: y)
            remaining -= adv
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.016) { step() }
        }
        step()
    }

    /// flip 行对账令牌：surface + style + lum
    /// 分桶（0.05）——跨版 A/B 时逐枚比对，翻转
    /// 判定与时机不变的账面证据。
    static func perfFlipToken(
        _ line: String) -> String {
        func field(_ key: String) -> String {
            guard let r = line.range(of: key)
            else { return "?" }
            let rest = line[r.upperBound...]
            return String(rest.prefix(
                while: { $0 != " " }))
        }
        let lum = Double(field("lum=")) ?? -1
        let bucket = lum < 0 ? "?"
            : String(format: "%.1f",
                     (lum * 20).rounded() / 20)
        return field("surface=")
            + "/" + field("style=")
            + "/lum" + bucket
    }

    /// SI 步体（搜索索引增量电池，[218]）：四变更类
    /// 逐类后双路 audit 对账 + 首搜量测。自 Perf 迁出
    /// （[216] 体量锁：Perf 步表只留一行委托）。
    static func perfSearchIndexIncremental(
        _ ctx: BridgeScenarioContext,
        _ done: @escaping (BridgeScenarioStepOutcome)
            -> Void
    ) {
        var out = BridgeScenarioStepOutcome()
        let lib = ctx.library
        guard let fixtureId =
            ctx.fixtureIds.first,
              let fixture = lib.memos
                .first(where: {
                    $0.id == fixtureId
                }) else {
            out.note = "skipped (no "
                + "fixtures; count=0 tier)"
            done(out)
            return
        }
        // 增量电池（D-A1 根治）：基线先
        // 搜一次令索引同步落定（冷态/整
        // 库替换走 full、不入增量账）；
        // 其后四变更类逐类经产品写点落
        // 定、每类后以维护态 vs 现建参考
        // 帖表双路对账（audit）——任一类
        // 登记缺位即该类后 audit 分歧。
        _ = try? lib.computeSearchHits(
            query: "松针泉")
        // 类一·编辑：标题追加唯一标记
        // 词，经 persist 产品路落盘。
        let token = "增量标记qx7"
        var edited = fixture
        edited.title = fixture.title + token
        lib.persist(edited)
        // 编辑后首搜（本步主量测）：墙
        // 钟 + 同步账 + 命中落位。
        let t0 = CFAbsoluteTimeGetCurrent()
        let hitsAfterEdit = try? lib
            .computeSearchHits(query: token)
        ctx.measurements[
            "searchFirstAfterEditMs"] =
            (CFAbsoluteTimeGetCurrent()
                - t0) * 1000
        let stats = lib.searchIndexSyncStats
        ctx.measurements["searchIncrMode"] =
            stats.mode
        ctx.measurements[
            "searchIncrRebuilt"] =
            stats.rebuilt
        ctx.measurements[
            "searchIncrSyncMs"] = stats.ms
        let auditEdit = lib
            .searchIndexEquivalenceAudit()
        // 类二·新建：铸新篇带唯一词，
        // create + persist 产品路。
        let tmp = lib.create()
        var tmpItem = tmp
        tmpItem.title = "增量新篇qx7"
        lib.persist(tmpItem)
        // 自建必登记（清理泄漏根治）：
        // 本步自建篇与种子夹具同籍——
        // 登记名册 + ctx.fixtureIds，run
        // 收尾无论成败经夹具清理漏斗定
        // 删验净。旧形未登记：清理漏斗
        // 只扫登记集，本篇跑后留库（留
        // 篇形态泄漏，0.9.107 装机卫生
        // 账实证 memoCount 8→9、终态靠
        // 哈希对账降格 hygiene_failed
        // 事后检出、篇本身靠人工桥删；
        // verify_0.9.107_install §六）。
        UITestFixture.register(tmp.id)
        ctx.fixtureIds.append(tmp.id)
        DiagLog.shared.log(.info,
            "SCENARIO fixture create "
            + "id=\(tmp.id)")
        _ = try? lib.computeSearchHits(
            query: "增量新篇qx7")
        let auditCreate = lib
            .searchIndexEquivalenceAudit()
        // 类三·软删摘除：夹具篇走待删
        // 核心离库，审计后类四·恢复回
        // 库再审计。
        var auditRemove = (mismatches: -1,
                           first: "not run")
        var auditRestore = (mismatches: -1,
                            first: "not run")
        if let live = lib.memos.first(
            where: { $0.id == fixtureId }) {
            lib.softRemove(live)
            _ = try? lib.computeSearchHits(
                query: token)
            auditRemove = lib
                .searchIndexEquivalenceAudit()
            _ = lib.restorePendingDeletion(
                id: fixtureId)
            _ = try? lib.computeSearchHits(
                query: token)
            auditRestore = lib
                .searchIndexEquivalenceAudit()
        }
        let audits = [auditEdit, auditCreate,
                      auditRemove, auditRestore]
        let auditBad = audits.filter {
            $0.mismatches != 0
        }
        ctx.measurements[
            "searchIncrAuditMax"] =
            audits.map { $0.mismatches }.max()
            ?? -1
        out.assertions = [
            UITestAssertion(
                name: "search_incr_first_hit",
                pass: hitsAfterEdit?
                    .contains(fixtureId)
                    == true,
                expected: "edited fixture "
                    + "hit by new token",
                actual: hitsAfterEdit == nil
                    ? "nil"
                    : "\(hitsAfterEdit!.count) "
                    + "hits"),
            UITestAssertion(
                name: "search_incr_single_rebuild",
                pass: stats.mode == "incr"
                    && stats.rebuilt == 1,
                expected: "mode=incr "
                    + "rebuilt=1",
                actual: "mode=\(stats.mode) "
                    + "rebuilt="
                    + "\(stats.rebuilt)"),
            UITestAssertion(
                name: "search_incr_equiv_all_classes",
                pass: auditBad.isEmpty,
                expected: "0 mismatches x4 "
                    + "classes",
                actual: auditBad.first
                    .map {
                        "\($0.mismatches): "
                            + $0.first
                    } ?? "all zero"),
        ]
        out.ok = out.assertions
            .allSatisfy { $0.pass }
        done(out)
    }
}
#endif

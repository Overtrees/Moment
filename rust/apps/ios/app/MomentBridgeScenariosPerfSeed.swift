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

    /// SI 步体（搜索新鲜度电池，ios_sync 改判，
    /// 血统：旧步锁 gram 索引增量维护与整库重建
    /// 等价，补充扫描退役后索引面不存在）：四变
    /// 更类逐类经产品写点落定后，搜索命中随现
    /// 行库态收敛——编辑新词可搜、新建可搜、软
    /// 删不可搜、恢复可搜。自 Perf 迁出（[216]
    /// 体量锁：Perf 步表只留一行委托）。
    static func perfSearchFreshness(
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
        // 类一·编辑：标题追加唯一标记词，经
        // persist 产品路落盘后首搜命中。
        let token = "增量标记qx7"
        var edited = fixture
        edited.title = fixture.title + token
        lib.persist(edited)
        let t0 = CFAbsoluteTimeGetCurrent()
        let hitsAfterEdit = try? lib
            .computeSearchHits(query: token)
        ctx.measurements[
            "searchFirstAfterEditMs"] =
            (CFAbsoluteTimeGetCurrent()
                - t0) * 1000
        // 类二·新建：铸新篇带唯一词，create +
        // persist 产品路后可搜。自建必登记（清
        // 理泄漏根治）：登记名册 + fixtureIds，
        // run 收尾经夹具清理漏斗定删验净。
        let tmp = lib.create()
        var tmpItem = tmp
        tmpItem.title = "增量新篇qx7"
        lib.persist(tmpItem)
        UITestFixture.register(tmp.id)
        ctx.fixtureIds.append(tmp.id)
        DiagLog.shared.log(.info,
            "SCENARIO fixture create "
            + "id=\(tmp.id)")
        let hitsAfterCreate = try? lib
            .computeSearchHits(query: "增量新篇qx7")
        // 类三·软删摘除：夹具篇走待删核心离库
        // 后不可搜；类四·恢复回库再可搜。
        var hitAfterRemove: Bool? = nil
        var hitAfterRestore: Bool? = nil
        if let live = lib.memos.first(
            where: { $0.id == fixtureId }) {
            lib.softRemove(live)
            hitAfterRemove = (try? lib
                .computeSearchHits(query: token))?
                .contains(fixtureId)
            _ = lib.restorePendingDeletion(
                id: fixtureId)
            hitAfterRestore = (try? lib
                .computeSearchHits(query: token))?
                .contains(fixtureId)
        }
        out.assertions = [
            UITestAssertion(
                name: "search_fresh_edit_hit",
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
                name: "search_fresh_create_hit",
                pass: hitsAfterCreate?
                    .contains(tmp.id) == true,
                expected: "created memo hit",
                actual: hitsAfterCreate == nil
                    ? "nil"
                    : "\(hitsAfterCreate!.count) "
                    + "hits"),
            UITestAssertion(
                name: "search_fresh_remove_miss",
                pass: hitAfterRemove == false,
                expected: "soft-removed not hit",
                actual: "\(String(describing: hitAfterRemove))"),
            UITestAssertion(
                name: "search_fresh_restore_hit",
                pass: hitAfterRestore == true,
                expected: "restored hit",
                actual: "\(String(describing: hitAfterRestore))"),
        ]
        out.ok = out.assertions
            .allSatisfy { $0.pass }
        done(out)
    }

}
#endif

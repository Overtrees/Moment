// 库种子族（上帝文件拆分第二轮二次拆分自
// MomentLibrary.swift 迁出，纯搬移零行为变更）。
// Library 种子标记/种子集/指南刷新静态面整段迁出
// （extension Library）。
import Foundation
import SwiftUI
import UIKit

extension Library {
    // 种子集改判（2026-12-02 用户裁定）：《第一篇
    // 备忘》（welcome）退出种子集，基础种子只余
    // guide；全集 = guide + demo 5 条 = 6 篇，与
    // Web sample_data_at 同集。存量库中已有的
    // welcome 篇是普通备忘、不动（非空零播种）。

    /// 原版示例 5 条的一次性补入标记。键名沿革：旧形
    /// 态存 UserDefaults（与 Web 侧 localStorage 同
    /// 名键、各存各的）——设备级标记与库分家，导入
    /// 换库后与新库语义错位（导入空库冷启被首灌、
    /// 旧库欠账旗漏进导入库等）。现行居所 = 库内
    /// meta（同名键，经 FFI getMeta/setMeta），与库
    /// 同生共死、随导入 swap 同事务收口（storage
    /// swap_library）；UserDefaults 同名键仅作收编
    /// 来源（adoptSeedMarkers 过户后退役）。判定单
    /// 点 = seedMarker(_:lib:)（fix_demo_backfill_
    /// after_import）。触发改判注（2026-12-03，
    /// supersede 2026-12-02 的「记录数为零即
    /// 播」）：本标记 = 「本库已完成初始化」，与
    /// 记录数同为播种门两输入——记录为零且标记
    /// 缺失（真首启/全新数据）才播种（见 load 首
    /// 灌支）；标记在位而库空（删光定删、导入空
    /// 备份）零重播。标记落点三路：播种收口、存
    /// 量非空加载盖戳、导入 swap 同事务收口
    /// （[208] 居所机制不变）。
    static let demoBackfillKey = "moment_seed_demo_backfill_v1"

    /// 首灌未竟旗（audit_full_20261129 E-6）：空库
    /// 播种逐篇容错后仍有失败时落此旗记账。与
    /// demoBackfillKey 分工——标记表「播种已收
    /// 口」，此旗表「首灌欠账未清」，SEED gate 决
    /// 策行逐趟呈报。修复面改判（2026-12-02）：
    /// 原全量修复支（backfillAllSeeds）已随「非空
    /// 零播种」退役，本旗不再触发任何插入——部分
    /// 落盘的库即非空、保持原样；全败仍空库时下
    /// 次启动整集重播（与旗无关）。居所同 demo
    /// BackfillKey（库内 meta，旧 UserDefaults 键
    /// 收编过户）。
    static let seedIncompleteKey = "moment_seed_incomplete_v1"

    /// 种子标记判定（库内 meta 为准）：meta 在位即
    /// 按其值判；meta 缺失时回退读旧 UserDefaults
    /// 标记——收编未落前的兜底（只读句柄期 adopt 写
    /// 不进时，判定仍以旧标记为准、不误补不误灌）。
    static func seedMarker(
        _ key: String, lib: MomentLibrary
    ) -> Bool {
        if let v = (try? lib.getMeta(key: key)) ?? nil {
            return v == "1"
        }
        return UserDefaults.standard.bool(forKey: key)
    }

    /// 旧设备标记收编：库内 meta 缺失而 UserDefaults
    /// 标记在位 → 把结论写进本库 meta 并退役旧键。
    /// 三键逐个过；写入失败即停（下次启动重试，已迁
    /// 的键 meta 在位、不重复）。只在可写态调用
    /// （load 在写阻断时跳过、判定走 seedMarker 兜
    /// 底读）。
    static func adoptSeedMarkers(lib: MomentLibrary) {
        for key in [demoBackfillKey, seedIncompleteKey,
                    guideRefreshKey] {
            let inMeta = (try? lib.getMeta(key: key)) ?? nil
            if inMeta != nil { continue }
            guard UserDefaults.standard.bool(forKey: key)
            else { continue }
            do {
                try lib.setMeta(key: key, value: "1")
                UserDefaults.standard.removeObject(
                    forKey: key)
            } catch {
                DiagLog.shared.log(.error,
                    "SEED marker adopt failed: \(error)")
                return
            }
        }
    }

    /// 落库内种子标记（收编后旧键若仍在位一并退役）。
    static func setSeedMarker(
        _ key: String, lib: MomentLibrary
    ) {
        try? lib.setMeta(key: key, value: "1")
        if UserDefaults.standard.object(forKey: key)
            != nil {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }

    /// 清库内种子标记（欠账旗专用；旧键同清）。
    static func clearSeedMarker(
        _ key: String, lib: MomentLibrary
    ) {
        try? lib.removeMeta(key: key)
        if UserDefaults.standard.object(forKey: key)
            != nil {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }

    /// 基础种子（现行仅 guide）的 id 集：自种子
    /// JSON 本体解析，与 seedMemos 同源、防两处手
    /// 写 id 漂移。
    static var baseSeedIds: [String] {
        seedMemos.compactMap { json in
            guard let d = json.data(using: .utf8),
                  let o = try? JSONSerialization
                    .jsonObject(with: d),
                  let dict = o as? [String: Any]
            else { return nil }
            return dict["id"] as? String
        }
    }

    /// 原版示例 5 条的 id 集（demo-memos.js
    /// buildBuiltinMemos 固定 id，与 Web 种子集同源）。
    static let demoSeedIds: [String] = [
        "demo_exhibit", "demo_home", "demo_tools",
        "demo_book", "demo_music",
    ]

    /// 原版示例 5 条（2026-11-29 用户指示补齐）：原生
    /// 种子集此前只有 guide/welcome 两篇（阶段 2 首版
    /// 欢迎集，welcome 已于 2026-12-02 退出种子集），
    /// demo 5 条只在 Web 种子集里。本函数按
    /// 写入时刻生成：时间戳相对偏移 0/−1/−3/−7/−14
    /// 天（与原版及 Web sample_data_at 同分布，created
    /// 与 updated 同刻）；内容逐字以原版 demo-memos.js
    /// 为准，块 id 与 Web 种子集同名（de/dh/dt/db/dm）。
    /// demo_home 原版 pinned=true，但种子置顶只留
    /// guide（2026-11-25 pin-guide 定案，与 Web 现行
    /// 种子同口径），此处恒 false、不推翻定案。
    /// 高亮沿现行模型口径：字面 == 住在文本里（core
    /// split_highlight 渲染时切 <mark>），与 Web 种子
    /// de2 逐字一致。musicCard 的 meta 恒 null、status
    /// 恒 loading（现行模型等价编码，url 逐字保留）。
    static func demoSeedMemos(now: Date) -> [String] {
        let day: TimeInterval = 86_400
        func ts(_ back: Double) -> String {
            Clock.iso(now.addingTimeInterval(-back * day))
        }
        let t0 = ts(0), t1 = ts(1), t3 = ts(3),
            t7 = ts(7), t14 = ts(14)
        return [
            """
            {"id":"demo_exhibit","title":"周末看展记录","pinned":false,
             "createdAt":"\(t0)","updatedAt":"\(t0)",
             "doc":[
              {"id":"de1","type":"paragraph",
               "children":[{"text":"今天去了 UCCA 的「非物质再现」展。光线透过亚克力板投射在墙上的影子会随着人的移动变化，站久了会忘记时间。"}]},
              {"id":"de2","type":"paragraph",
               "children":[{"text":"想起上周看的书里那句话：==所谓的边界，只是我们还没习惯的过渡带=="}]},
              {"id":"de3","type":"heading","attrs":{"level":2},
               "children":[{"text":"实用信息"}]},
              {"id":"de4","type":"paragraph",
               "children":[{"text":"地址：798 艺术区 UCCA。票价 100 元。"}]}]}
            """,
            """
            {"id":"demo_home","title":"装修踩坑清单","pinned":false,
             "createdAt":"\(t1)","updatedAt":"\(t1)",
             "doc":[
              {"id":"dh1","type":"todo","attrs":{"checked":true},
               "children":[{"text":"厨房插座至少留 6 个，台面要带开关"}]},
              {"id":"dh2","type":"todo","attrs":{"checked":true},
               "children":[{"text":"卫生间防水刷到 1.8m，闭水试验做满 48h"}]},
              {"id":"dh3","type":"todo","attrs":{"checked":false},
               "children":[{"text":"地板和瓷砖之间用极窄收边条，不要过门石"}]},
              {"id":"dh4","type":"todo","attrs":{"checked":false},
               "children":[{"text":"衣柜做到顶，不要成品柜，顶部积灰严重"}]}]}
            """,
            """
            {"id":"demo_tools","title":"好用的工具网站","pinned":false,
             "createdAt":"\(t3)","updatedAt":"\(t3)",
             "doc":[
              {"id":"dt1","type":"paragraph",
               "children":[{"text":"几个日常高频用到的小工具，免费无广告。"}]},
              {"id":"dt2","type":"paragraph",
               "children":[{"text":"Excalidraw — 画架构图和流程图最顺手的白板。"}]},
              {"id":"dt3","type":"paragraph",
               "children":[{"text":"Carbon — 把代码生成漂亮的分享图，支持 20+ 主题。"}]}]}
            """,
            """
            {"id":"demo_book","title":"读书笔记｜设计的觉醒","pinned":false,
             "createdAt":"\(t7)","updatedAt":"\(t7)",
             "doc":[
              {"id":"db1","type":"paragraph",
               "children":[{"text":"田中一光的随笔集，断断续续读了一个月。"}]},
              {"id":"db2","type":"paragraph",
               "children":[{"text":"「设计不是一种技能，而是捕捉事物本质的感觉和洞察力。」"}]},
              {"id":"db3","type":"paragraph",
               "children":[{"text":"「整理、排布、思考——设计的本质就是这三件事的循环。」"}]}]}
            """,
            """
            {"id":"demo_music","title":"最近在听的歌","pinned":false,
             "createdAt":"\(t14)","updatedAt":"\(t14)",
             "doc":[
              {"id":"dm1","type":"heading","attrs":{"level":2},
               "children":[{"text":"上周循环最多的几首"}]},
              {"id":"dm2","type":"paragraph",
               "children":[{"text":"She Her Her Hers — Arrows — 吉他前奏一响整个人都松下来了。适合下雨天窝在沙发上单曲循环。"}]},
              {"id":"dm3","type":"musicCard",
               "url":"https://c6.y.qq.com/base/fcgi-bin/u?__=1RE7gOYaMZgO",
               "meta":null,"status":"loading"},
              {"id":"dm4","type":"paragraph",
               "children":[{"text":"陶喆 — 月亮代表谁的心 — 晚上十一点半的地铁上听到这首歌，老歌新唱居然听出了不一样的味道。原来有些旋律不管过多少年都不会过期。"}]},
              {"id":"dm5","type":"musicCard",
               "url":"https://music.apple.com/cn/album/%E6%9C%88%E4%BA%AE%E4%BB%A3%E8%A1%A8%E8%B0%81%E7%9A%84%E5%BF%83/914664926?i=914664941",
               "meta":null,"status":"loading"},
              {"id":"dm6","type":"paragraph",
               "children":[{"text":"黑裙子 — Our Own Summer — 前奏的鼓点一出来就感觉回到了某个无所事事的夏天傍晚，风吹在脸上是热的，但心里是凉的。"}]},
              {"id":"dm7","type":"musicCard",
               "url":"https://163cn.tv/7ceoWN8",
               "meta":null,"status":"loading"},
              {"id":"dm8","type":"paragraph",
               "children":[{"text":"落日飞车 — My Jinji — 适合晚上开车听，吉他音色软软的，像夏天的风从车窗缝里吹进来。"}]},
              {"id":"dm9","type":"musicCard",
               "url":"https://open.spotify.com/track/7npPPrZEDmeHMk6mxvIeFa?si=zp0-QuSsTBWvhaGVKVUfjg",
               "meta":null,"status":"loading"}]}
            """,
        ]
    }

    /// 使用指南刷新一次性标记（feat_guide_refresh）：
    /// 在 = 本库指南刷新已收口（首灌自带现行版同落、
    /// 存量刷新执行后落；失败不落、下次启动重试）。
    /// 居所同 demoBackfillKey（库内 meta，旧
    /// UserDefaults 键收编过户；fix_demo_backfill_
    /// after_import）。
    static let guideRefreshKey = "moment_guide_refresh_v1"

    // GUIDE-REFRESH-PURE-BEGIN（verify [161] GR161-1
    // 表驱动抽段面：本段只许 Foundation 依赖——判
    // 据常量与纯函数，禁引 Clock/DiagLog/FFI）
    /// 旧版指南种子整篇 JSON（2026-11-26 阶段 2 首
    /// 版文案）：刷新判据的参照系，只读、永不播种。
    static let legacyGuideSeedJson: String = """
        {"id":"guide","title":"使用指南","pinned":true,
         "createdAt":"2026-11-26T00:00:00.000Z",
         "updatedAt":"2026-11-26T00:00:00.000Z",
         "doc":[
          {"id":"g1","type":"heading","attrs":{"level":2},
           "children":[{"text":"欢迎来到此刻（原生版）"}]},
          {"id":"g2","type":"paragraph",
           "children":[{"text":"这是原生阶段 2 首版：数据存在 Rust Core 的 SQLite 库里，与 Web 版同一套格式，ZIP 可互通（导入导出在后续轮）。"}]},
          {"id":"g3","type":"todo","attrs":{"checked":true},
           "children":[{"text":"列表：日期分组、搜索、下拉外手势都已接"}]},
          {"id":"g4","type":"todo","attrs":{"checked":false},
           "children":[{"text":"编辑页：点开任意一篇，试拼音组字与长按拖块排序"}]},
          {"id":"g5","type":"paragraph",
           "children":[{"text":"图片、附件等非文本块本版先只读占位，后续轮补齐。"}]}]}
        """

    /// 种子篇 JSON → doc 值（判据取数单点）。
    static func seedDocValue(in memoJson: String) -> Any? {
        guard let d = memoJson.data(using: .utf8),
              let o = try? JSONSerialization
                .jsonObject(with: d),
              let dict = o as? [String: Any]
        else { return nil }
        return dict["doc"]
    }

    /// 规范 JSON 字节：键排序序列化（与桥 docHash
    /// 同口径——键序无关的逐值等价面；core 回读的
    /// 键序漂移不影响判定）。
    static func canonicalJSONData(_ value: Any) -> Data? {
        try? JSONSerialization.data(
            withJSONObject: value, options: [.sortedKeys])
    }

    /// 指南刷新判定（纯函数）：present=false（缺篇
    /// 或待删中）→ "absent"；doc 与旧种子规范等价
    /// （未被改过）→ "refreshed"；与现行种子规范等
    /// 价 → "current"（首灌未竟修复支补入现行版等
    /// 防御态，无动作）；其余（用户改过）→
    /// "skipped-edited"。
    static func guideRefreshVerdict(
        present: Bool, doc: Any?,
        legacyDoc: Any?, currentDoc: Any?
    ) -> String {
        guard present, let doc = doc,
              let canon = canonicalJSONData(doc)
        else { return "absent" }
        if let legacyDoc,
           canon == canonicalJSONData(legacyDoc) {
            return "refreshed"
        }
        if let currentDoc,
           canon == canonicalJSONData(currentDoc) {
            return "current"
        }
        return "skipped-edited"
    }
    // GUIDE-REFRESH-PURE-END

    /// 现行种子 guide 的 doc 值（自 seedMemos 同源
    /// 解析，与 baseSeedIds 同法、防两处手写漂移）。
    static func currentGuideDocValue() -> Any? {
        for (id, json) in zip(Self.baseSeedIds,
                              Self.seedMemos) where id == "guide" {
            return Self.seedDocValue(in: json)
        }
        return nil
    }

    /// 使用指南一次性刷新执行面（feat_guide_refresh）：
    /// 判定走 guideRefreshVerdict 纯函数；仅
    /// refreshed 动手——以库内 raw 为底只换 doc 与
    /// updatedAt（id/title/pinned/createdAt 及未建模
    /// 字段逐字不动，persistDeletionMark 同形；
    /// updatedAt 取 Clock.isoNow 与 persist 同口径）。
    /// 待删中的 guide 与缺篇同判 absent（删掉绝不
    /// 复活、绝不触碰）。三态各落一行 Diag；解析/
    /// 序列化/落盘失败抛错（E-7 口径：调用方不落标
    /// 记、下次启动重试）。
    static func refreshGuideSeed(
        lib: MomentLibrary
    ) throws {
        guard let (items, _) = Self.parseStrict(
            try lib.listMemosJson()) else {
            throw NSError(
                domain: "MomentLibrary", code: 7,
                userInfo: [NSLocalizedDescriptionKey:
                    "guide refresh aborted: "
                    + "memo list parse failed"])
        }
        let item = items.first { $0.id == "guide" }
        // 待删中（在回收页里）与缺篇同等：用户已表
        // 态删篇，刷新绝不触碰。
        let live = item.flatMap {
            $0.deletedAtMs == nil ? $0 : nil
        }
        let legacyDoc = Self.seedDocValue(
            in: Self.legacyGuideSeedJson)
        let currentDoc = Self.currentGuideDocValue()
        let verdict = Self.guideRefreshVerdict(
            present: live != nil,
            doc: live?.raw["doc"],
            legacyDoc: legacyDoc,
            currentDoc: currentDoc)
        if verdict == "refreshed", let item = live,
           let newDoc = currentDoc {
            var memo = item.raw
            memo["id"] = item.id
            memo["doc"] = newDoc
            memo["updatedAt"] = Clock.isoNow()
            guard let data = try? JSONSerialization
                    .data(withJSONObject: memo),
                  let s = String(data: data,
                                 encoding: .utf8)
            else {
                throw NSError(
                    domain: "MomentLibrary", code: 7,
                    userInfo: [NSLocalizedDescriptionKey:
                        "guide refresh serialize failed"])
            }
            try lib.upsertMemoJson(json: s)
        }
        DiagLog.shared.log(.info,
            "SEED guide refresh state=\(verdict)")
    }
}

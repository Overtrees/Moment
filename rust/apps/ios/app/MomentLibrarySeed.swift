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
    // guide；全集 = guide + 混搭 1 篇 + 同行混
    // 排 1 篇 + demo 5 条 = 8 篇，与 Web
    // sample_data_at 同集（混搭篇 2026-12-09
    // 纳入见 mixSeedMemo，同行混排篇
    // 2026-12-11 纳入见 studioSeedMemo）。
    // 存量库中已有的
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
                    guideRefreshKey, demoBoldRefreshKey,
                    mixAppendKey, mixTodoRefreshKey,
                    studioAppendKey, dm3QQRepairKey] {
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
                    "SEED marker adopt failed: \(error) src=library-seed")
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

    /// 种子形态判定单源（A 案判别闭环）：
    /// 认种子 id 集真源，不认 demo_ 前缀
    /// 粗判（guide 假阴性、复制换 id 假阴
    /// 性均由此消除判读歧义，行内直读
    /// mix/studio）。mix/studio id 常量在
    /// 本文件后段，同 extension 可见。
    static func seedKind(for id: String) -> String {
        if id == mixSeedId { return "mix" }
        if id == studioSeedId { return "studio" }
        if demoSeedIds.contains(id) { return "demo" }
        if baseSeedIds.contains(id) { return "guide" }
        return "other"
    }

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
               "children":[{"text":"今天去了 UCCA 的「非物质再现」展。光线透过亚克力板投射在墙上的影子会随着人的移动变化，站久了会忘记时间。","bold":true}]},
              {"id":"de2","type":"paragraph",
               "children":[{"text":"想起上周看的书里那句话：==所谓的边界，只是我们还没习惯的过渡带==","bold":true}]},
              {"id":"de3","type":"heading","attrs":{"level":2},
               "children":[{"text":"实用信息"}]},
              {"id":"de4","type":"paragraph",
               "children":[{"text":"地址：798 艺术区 UCCA。票价 100 元。","bold":true}]}]}
            """,
            """
            {"id":"demo_home","title":"装修踩坑清单","pinned":false,
             "createdAt":"\(t1)","updatedAt":"\(t1)",
             "doc":[
              {"id":"dh1","type":"paragraph",
               "children":[{"text":"- [x] 厨房插座至少留 6 个，台面要带开关"}]},
              {"id":"dh2","type":"paragraph",
               "children":[{"text":"- [x] 卫生间防水刷到 1.8m，闭水试验做满 48h"}]},
              {"id":"dh3","type":"paragraph",
               "children":[{"text":"- [ ] 地板和瓷砖之间用极窄收边条，不要过门石"}]},
              {"id":"dh4","type":"paragraph",
               "children":[{"text":"- [ ] 衣柜做到顶，不要成品柜，顶部积灰严重"}]}]}
            """,
            """
            {"id":"demo_tools","title":"好用的工具网站","pinned":false,
             "createdAt":"\(t3)","updatedAt":"\(t3)",
             "doc":[
              {"id":"dt1","type":"paragraph",
               "children":[{"text":"几个日常高频用到的小工具，免费无广告。","bold":true}]},
              {"id":"dt2","type":"paragraph",
               "children":[{"text":"Excalidraw — 画架构图和流程图最顺手的白板。","bold":true}]},
              {"id":"dt3","type":"paragraph",
               "children":[{"text":"Carbon — 把代码生成漂亮的分享图，支持 20+ 主题。","bold":true}]}]}
            """,
            """
            {"id":"demo_book","title":"读书笔记｜设计的觉醒","pinned":false,
             "createdAt":"\(t7)","updatedAt":"\(t7)",
             "doc":[
              {"id":"db1","type":"paragraph",
               "children":[{"text":"田中一光的随笔集，断断续续读了一个月。","bold":true}]},
              {"id":"db2","type":"paragraph",
               "children":[{"text":"「设计不是一种技能，而是捕捉事物本质的感觉和洞察力。」","bold":true}]},
              {"id":"db3","type":"paragraph",
               "children":[{"text":"「整理、排布、思考——设计的本质就是这三件事的循环。」","bold":true}]}]}
            """,
            """
            {"id":"demo_music","title":"最近在听的歌","pinned":false,
             "createdAt":"\(t14)","updatedAt":"\(t14)",
             "doc":[
              {"id":"dm1","type":"heading","attrs":{"level":2},
               "children":[{"text":"上周循环最多的几首"}]},
              {"id":"dm2","type":"paragraph",
               "children":[{"text":"She Her Her Hers — Arrows — 吉他前奏一响整个人都松下来了。适合下雨天窝在沙发上单曲循环。","bold":true}]},
              {"id":"dm3","type":"musicCard",
               "url":"https://y.qq.com/n/ryqq/songDetail/002UCKuk0dYPns",
               "meta":null,"status":"loading"},
              {"id":"dm4","type":"paragraph",
               "children":[{"text":"陶喆 — 月亮代表谁的心 — 晚上十一点半的地铁上听到这首歌，老歌新唱居然听出了不一样的味道。原来有些旋律不管过多少年都不会过期。","bold":true}]},
              {"id":"dm5","type":"musicCard",
               "url":"https://music.apple.com/cn/album/%E6%9C%88%E4%BA%AE%E4%BB%A3%E8%A1%A8%E8%B0%81%E7%9A%84%E5%BF%83/914664926?i=914664941",
               "meta":null,"status":"loading"},
              {"id":"dm6","type":"paragraph",
               "children":[{"text":"黑裙子 — Our Own Summer — 前奏的鼓点一出来就感觉回到了某个无所事事的夏天傍晚，风吹在脸上是热的，但心里是凉的。","bold":true}]},
              {"id":"dm7","type":"musicCard",
               "url":"https://163cn.tv/7ceoWN8",
               "meta":null,"status":"loading"},
              {"id":"dm8","type":"paragraph",
               "children":[{"text":"落日飞车 — My Jinji — 适合晚上开车听，吉他音色软软的，像夏天的风从车窗缝里吹进来。","bold":true}]},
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
    /// after_import）。v2（2026-12-09 用户裁定指南
    /// 小节标题改常规粗体）：v1 已落的存量库须再跑
    /// 一趟刷新把未改动的 H2 形指南换新，故升键；
    /// 判定参照系扩为旧形集（见 prevGuideSeedJson）。
    static let guideRefreshKey = "moment_guide_refresh_v4"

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


    /// 上一版指南种子整篇 JSON（2026-11-30 文案、
    /// 小节为 H2 标题块）：v2 刷新判据参照系，只读、
    /// 永不播种。与现行种子逐字同文、仅小节块型
    /// 不同（heading level2 ↔ paragraph 粗体）。
    static let prevGuideSeedJson: String = """
        {"id":"guide","title":"使用指南","pinned":true,
         "createdAt":"2026-11-30T00:00:00.000Z",
         "updatedAt":"2026-11-30T00:00:00.000Z",
         "doc":[
          {"id":"g1","type":"heading","attrs":{"level":2},
           "children":[{"text":"欢迎来到此刻"}]},
          {"id":"g2","type":"paragraph",
           "children":[{"text":"这篇指南可以边看边试，下面的操作都能直接在本篇上练，试完删掉也没关系。所有修改自动保存，数据只存在这台设备上。"}]},
          {"id":"g3","type":"heading","attrs":{"level":2},
           "children":[{"text":"写字与排版"}]},
          {"id":"g4","type":"todo","attrs":{"checked":false},
           "children":[{"text":"试一试：点开任意一篇，用拼音打一行字"}]},
          {"id":"g5","type":"paragraph",
           "children":[{"text":"在空段落输入 / ，可以插入标题、待办、图片、音乐卡片等各种块；长按卡片块约半秒把它拾起，拖到目标位置放下即可排序。文本块长按是选择文字，删除文本块用键盘退格。"}]},
          {"id":"g6","type":"heading","attrs":{"level":2},
           "children":[{"text":"撤销与重做"}]},
          {"id":"g7","type":"paragraph",
           "children":[{"text":"三指左右滑动可以撤销和重做，三指点按会呼出顶部的快捷条（撤销、剪切、复制、粘贴、重做）；重做后光标会回到文字末尾。"}]},
          {"id":"g8","type":"heading","attrs":{"level":2},
           "children":[{"text":"图片与卡片"}]},
          {"id":"g9","type":"paragraph",
           "children":[{"text":"给卡片添加图片，要先长按卡片进入编辑态，再点按添加（防误触）；空卡片上会提示「长按编辑添加」。点开图片进入图片页，双击或双指捏合可以缩放查看，GIF 会自动播放。"}]},
          {"id":"g16","type":"todo","attrs":{"checked":false},
           "children":[{"text":"试一试：长按任意一张图片卡进入编辑态，再点按它添加一张图片；标题旁的头像也是先长按进入编辑态、再点按更换"}]},
          {"id":"g10","type":"heading","attrs":{"level":2},
           "children":[{"text":"删除与回收页"}]},
          {"id":"g11","type":"paragraph",
           "children":[{"text":"删掉的笔记先进回收页（设置 → 回收页），不会马上消失：可以恢复，确认不要了再彻底删除，彻底删除会连同不再被任何笔记引用的附件一起回收。刚删完时点屏幕底部提示里的「撤销」，也能立刻找回。"}]},
          {"id":"g12","type":"paragraph",
           "children":[{"text":"在回收页点右上角的编辑按钮进入多选，可以勾选多篇一起恢复或彻底删除，也可以用左上角的全选一次全勾上。"}]},
          {"id":"g13","type":"heading","attrs":{"level":2},
           "children":[{"text":"首页与设置"}]},
          {"id":"g14","type":"todo","attrs":{"checked":false},
           "children":[{"text":"试一试：长按首页头像进入编辑态，再点按头像，给自己换一张头像"}]},
          {"id":"g15","type":"paragraph",
           "children":[{"text":"首页按日期分组，点顶部的搜索胶囊可以按标题和正文搜索。设置里可以调文字大小（默认跟随系统，也可以在 App 内选档）和语言；到「备份」里导出 ZIP，换设备时导入即可恢复。宽屏下打开编辑页菜单里的双栏开关，左右两栏可以各自独立编辑和滚动。"}]},
          {"id":"g17","type":"todo","attrs":{"checked":false},
           "children":[{"text":"试一试：长按列表里任意一篇笔记进入多选，勾选几篇一起导出或删除"}]}]}
        """

    /// 上一版指南种子整篇 JSON（2026-11-30 文案
    /// 17 块段落粗体形）：2027-01-02 精简保留裁定
    /// 换 6 块试一试清单后，v4 刷新判据参照系，
    /// 只读、永不播种。
    static let slimPrevGuideSeedJson: String = """
        {"id":"guide","title":"使用指南","pinned":true,
         "createdAt":"2026-11-30T00:00:00.000Z",
         "updatedAt":"2026-11-30T00:00:00.000Z",
         "doc":[
          {"id":"g1","type":"paragraph",
           "children":[{"text":"欢迎来到此刻","bold":true}]},
          {"id":"g2","type":"paragraph",
           "children":[{"text":"这篇指南可以边看边试，下面的操作都能直接在本篇上练，试完删掉也没关系。所有修改自动保存，数据只存在这台设备上。","bold":true}]},
          {"id":"g3","type":"paragraph",
           "children":[{"text":"写字与排版","bold":true}]},
          {"id":"g4","type":"paragraph",
           "children":[{"text":"- [ ] 试一试：点开任意一篇，用拼音打一行字"}]},
          {"id":"g5","type":"paragraph",
           "children":[{"text":"在空段落输入 / ，可以插入标题、待办、图片、音乐卡片等各种块；长按卡片块约半秒把它拾起，拖到目标位置放下即可排序。文本块长按是选择文字，删除文本块用键盘退格。","bold":true}]},
          {"id":"g6","type":"paragraph",
           "children":[{"text":"撤销与重做","bold":true}]},
          {"id":"g7","type":"paragraph",
           "children":[{"text":"三指左右滑动可以撤销和重做，三指点按会呼出顶部的快捷条（撤销、剪切、复制、粘贴、重做）；重做后光标会回到文字末尾。","bold":true}]},
          {"id":"g8","type":"paragraph",
           "children":[{"text":"图片与卡片","bold":true}]},
          {"id":"g9","type":"paragraph",
           "children":[{"text":"给卡片添加图片，要先长按卡片进入编辑态，再点按添加（防误触）；空卡片上会提示「长按编辑添加」。点开图片进入图片页，双击或双指捏合可以缩放查看，GIF 会自动播放。","bold":true}]},
          {"id":"g16","type":"paragraph",
           "children":[{"text":"- [ ] 试一试：长按任意一张图片卡进入编辑态，再点按它添加一张图片；标题旁的头像也是先长按进入编辑态、再点按更换"}]},
          {"id":"g10","type":"paragraph",
           "children":[{"text":"删除与回收页","bold":true}]},
          {"id":"g11","type":"paragraph",
           "children":[{"text":"删掉的笔记先进回收页（设置 → 回收页），不会马上消失：可以恢复，确认不要了再彻底删除，彻底删除会连同不再被任何笔记引用的附件一起回收。刚删完时点屏幕底部提示里的「撤销」，也能立刻找回。","bold":true}]},
          {"id":"g12","type":"paragraph",
           "children":[{"text":"在回收页点右上角的编辑按钮进入多选，可以勾选多篇一起恢复或彻底删除，也可以用左上角的全选一次全勾上。","bold":true}]},
          {"id":"g13","type":"paragraph",
           "children":[{"text":"首页与设置","bold":true}]},
          {"id":"g14","type":"paragraph",
           "children":[{"text":"- [ ] 试一试：长按首页头像进入编辑态，再点按头像，给自己换一张头像"}]},
          {"id":"g15","type":"paragraph",
           "children":[{"text":"首页按日期分组，点顶部的搜索胶囊可以按标题和正文搜索。设置里可以调文字大小（默认跟随系统，也可以在 App 内选档）和语言；到「备份」里导出 ZIP，换设备时导入即可恢复。宽屏下打开编辑页菜单里的双栏开关，左右两栏可以各自独立编辑和滚动。","bold":true}]},
          {"id":"g17","type":"paragraph",
           "children":[{"text":"- [ ] 试一试：长按列表里任意一篇笔记进入多选，勾选几篇一起导出或删除"}]}]}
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
    /// 或待删中）→ "absent"；doc 与任一旧种子形
    /// 规范等价（未被改过）→ "refreshed"；与现行
    /// 种子规范等价 → "current"（首灌未竟修复支补
    /// 入现行版等防御态，无动作）；其余（用户改
    /// 过）→ "skipped-edited"。
    static func guideRefreshVerdict(
        present: Bool, doc: Any?,
        legacyDocs: [Any?], currentDoc: Any?
    ) -> String {
        guard present, let doc = doc,
              let canon = canonicalJSONData(doc)
        else { return "absent" }
        for legacyDoc in legacyDocs {
            if let legacyDoc,
               canon == canonicalJSONData(legacyDoc) {
                return "refreshed"
            }
        }
        if let currentDoc,
           canon == canonicalJSONData(currentDoc) {
            return "current"
        }
        return "skipped-edited"
    }
    // GUIDE-REFRESH-PURE-END

    /// MD 待办段 → 真型 todo 旧形派生（2026-12-10
    /// 种子待办 MD 化刷新判据参照系单源派生）。
    static func legacyTodoDoc(_ doc: Any?) -> Any? {
        guard var nodes = doc as? [[String: Any]]
        else { return nil }
        for i in nodes.indices {
            guard var children = nodes[i]["children"]
                as? [[String: Any]],
                  let text = children.first?["text"]
                    as? String else { continue }
            let checked: Bool
            let rest: String
            if text.hasPrefix("- [x] ") {
                checked = true
                rest = String(text.dropFirst(6))
            } else if text.hasPrefix("- [ ] ") {
                checked = false
                rest = String(text.dropFirst(6))
            } else { continue }
            nodes[i]["type"] = "todo"
            nodes[i]["attrs"] = ["checked": checked]
            children[0]["text"] = rest
            children[0]["bold"] = true
            nodes[i]["children"] = children
        }
        return nodes
    }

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
        let legacyDocs = [
            Self.seedDocValue(
                in: Self.legacyGuideSeedJson),
            Self.seedDocValue(
                in: Self.prevGuideSeedJson),
            Self.seedDocValue(
                in: Self.slimPrevGuideSeedJson),
            Self.legacyTodoDoc(Self.seedDocValue(
                in: Self.slimPrevGuideSeedJson)),
            Self.legacyTodoDoc(
                Self.currentGuideDocValue()),
        ]
        let currentDoc = Self.currentGuideDocValue()
        let verdict = Self.guideRefreshVerdict(
            present: live != nil,
            doc: live?.raw["doc"],
            legacyDocs: legacyDocs,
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

    /// demo 五篇正文常规粗体刷新标记（2026-12-09
    /// 用户裁定种子全集）：与 guideRefreshKey 同居
    /// 所/同口径，首灌自带现行版同落、存量刷新后
    /// 落、失败不落重试。
    static let demoBoldRefreshKey =
        "moment_seed_demo_bold_v2"

    /// 旧形派生：现行种子 doc 剥除段落/待办粗体
    /// 标记 = 改判前旧原形（判据参照系单源派生，
    /// 不另存一份旧 JSON 防漂移）。
    static func legacyDemoDoc(_ doc: Any?) -> Any? {
        guard var nodes = Self.legacyTodoDoc(doc)
            as? [[String: Any]]
        else { return nil }
        for i in nodes.indices {
            let t = nodes[i]["type"] as? String
            guard t == "paragraph" || t == "todo",
                  var children = nodes[i]["children"]
                    as? [[String: Any]] else { continue }
            for j in children.indices {
                children[j].removeValue(forKey: "bold")
            }
            nodes[i]["children"] = children
        }
        return nodes
    }

    /// demo 五篇存量刷新：未改动（doc 与旧原形规
    /// 范等价）才原地换新 doc（raw 为底只换
    /// doc/updatedAt，同 refreshGuideSeed 口径）；
    /// 改过/待删/缺篇不碰。返回换新篇数。
    static func refreshDemoSeeds(
        lib: MomentLibrary
    ) throws -> Int {
        guard let (items, _) = Self.parseStrict(
            try lib.listMemosJson()) else {
            throw NSError(
                domain: "MomentLibrary", code: 7,
                userInfo: [NSLocalizedDescriptionKey:
                    "demo refresh aborted: "
                    + "memo list parse failed"])
        }
        var changed = 0
        for json in Self.demoSeedMemos(now: Date()) {
            guard let seedDoc = Self.seedDocValue(
                    in: json),
                  let legacyDoc = Self.legacyDemoDoc(
                    seedDoc),
                  let id = (try? JSONSerialization
                    .jsonObject(
                        with: Data(json.utf8)))
                    as? [String: Any],
                  let seedId = id["id"] as? String,
                  let item = items.first(
                    where: { $0.id == seedId }),
                  item.deletedAtMs == nil,
                  let canon = Self.canonicalJSONData(
                    item.raw["doc"] as Any),
                  canon == Self.canonicalJSONData(
                    legacyDoc)
                    || canon == Self.canonicalJSONData(
                        Self.legacyTodoDoc(seedDoc))
            else { continue }
            var memo = item.raw
            memo["id"] = item.id
            memo["doc"] = seedDoc
            memo["updatedAt"] = Clock.isoNow()
            guard let data = try? JSONSerialization
                    .data(withJSONObject: memo),
                  let str = String(data: data,
                                   encoding: .utf8)
            else {
                throw NSError(
                    domain: "MomentLibrary", code: 7,
                    userInfo: [NSLocalizedDescriptionKey:
                        "demo refresh serialize failed"])
            }
            try lib.upsertMemoJson(json: str)
            changed += 1
        }
        DiagLog.shared.log(.info,
            "SEED demo bold refresh n=\(changed)")
        return changed
    }

    /// demo_music dm3 QQ 死短链定向修复标记
    /// （fix_qq_card_url_extract，2026-12-31）：
    /// 居所/口径同 guideRefreshKey（库内 meta、
    /// 首灌同落、失败不落重试）。种子 dm3 原为
    /// QQ 分享短链，已过期失效（Worker 回占位
    /// 「QQ音乐分享」、卡恒 loading→error）；分享
    /// 短链会过期，种子改存标准长链
    /// songDetail/MID。存量 demo_music 已被用户
    /// 改过时 refreshDemoSeeds 未改动才换的口径
    /// 救不了，故定向修复只认 dm3 节点恰为旧死
    /// 短链一格、其余零触碰。
    static let dm3QQRepairKey =
        "moment_seed_dm3_qq_v1"
    /// 旧死短链（修复判据参照系，只读匹配、
    /// 永不播种；全仓仅此与 Web 等值函数各一
    /// 处为判据残留）。
    static let dm3DeadQQShareURL =
        "https://c6.y.qq.com/base/fcgi-bin/u?__=1RE7gOYaMZgO"
    /// 现行种子长链（与 demoSeedMemos dm3 同值，
    /// 锁 [444] 对账防漂移）。
    static let dm3QQSongDetailURL =
        "https://y.qq.com/n/ryqq/songDetail/002UCKuk0dYPns"

    /// dm3 定向修复执行面：demo_music 在册非待删
    /// 且 doc 内 id=dm3 节点 url 恰为旧死短链时，
    /// 只换该节点 url=长链、status=loading、
    /// meta=null（回解析链重新拉元信息）；其余
    /// 节点/标题/时间戳/用户改动逐字不动。缺篇/
    /// 待删/已换/用户已改链一律不碰。解析/序列化
    /// /落盘失败抛错（调用方不落标记重试）。
    static func repairDemoMusicDm3(
        lib: MomentLibrary
    ) throws {
        guard let (items, _) = Self.parseStrict(
            try lib.listMemosJson()) else {
            throw NSError(
                domain: "MomentLibrary", code: 7,
                userInfo: [NSLocalizedDescriptionKey:
                    "dm3 qq repair aborted: "
                    + "memo list parse failed"])
        }
        var verdict = "skipped"
        if let item = items.first(
               where: { $0.id == "demo_music" }),
           item.deletedAtMs == nil,
           var nodes = item.raw["doc"]
               as? [[String: Any]],
           let i = nodes.firstIndex(where: {
               $0["id"] as? String == "dm3"
                   && $0["url"] as? String
                       == Self.dm3DeadQQShareURL
           }) {
            nodes[i]["url"] = Self.dm3QQSongDetailURL
            nodes[i]["status"] = "loading"
            nodes[i]["meta"] = NSNull()
            var memo = item.raw
            memo["id"] = item.id
            memo["doc"] = nodes
            guard let data = try? JSONSerialization
                    .data(withJSONObject: memo),
                  let str = String(data: data,
                                   encoding: .utf8)
            else {
                throw NSError(
                    domain: "MomentLibrary", code: 7,
                    userInfo: [NSLocalizedDescriptionKey:
                        "dm3 qq repair serialize failed"])
            }
            try lib.upsertMemoJson(json: str)
            verdict = "repaired"
        }
        DiagLog.shared.log(.info,
            "SEED dm3 qq repair state=\(verdict) "
            + "src=library-seed")
    }

    /// 块混搭种子篇一次性追加标记
    /// （feat_seed_mix_note）：居所同
    /// demoBackfillKey（库内 meta
    /// moment_seed_mix_v1，与 Web 模型字段
    /// seedMixAppended 双桥同行）。
    static let mixAppendKey = "moment_seed_mix_v1"
    static let mixTodoRefreshKey =
        "moment_seed_mix_todo_md_v1"
    static let mixSeedId = "demo_mix"

    /// 块混搭种子篇（2026-12-09 用户裁定纳入种子
    /// 集）：标题/引用/待办/代码/callout/公式/
    /// 表格/标签同页混排，块形态与 / 功能产物同
    /// 构（MD 源码段 + 真型待办，渲染走
    /// md_classify 同路）；行内原子未上线，不写
    /// 原子语法。双端同 id 同文（Web
    /// sample_data_at demo_mix，逐字对账见报告）。
    static func mixSeedMemo(now: Date) -> String {
        let t = Clock.iso(now)
        return """
        {"id":"demo_mix","title":"周末小旅行计划","pinned":false,
         "createdAt":"\(t)","updatedAt":"\(t)",
         "doc":[
          {"id":"mx1","type":"paragraph",
           "children":[{"text":"把想去的地方、要带的东西和预算写在同一页里，各种块混在一起排版。#旅行","bold":true}]},
          {"id":"mx2","type":"paragraph",
           "children":[{"text":"## 出发前"}]},
          {"id":"mx3","type":"paragraph",
           "children":[{"text":"> 旅行不是赶路，是把日子过成值得回看的样子。"}]},
          {"id":"mx4","type":"paragraph",
           "children":[{"text":"- [x] 订好往返车票，靠窗座"}]},
          {"id":"mx5","type":"paragraph",
           "children":[{"text":"- [ ] 相机电池充满，存储卡清空"}]},
          {"id":"mx6","type":"paragraph",
           "children":[{"text":"- [ ] 查好目的地周末天气，决定带不带伞"}]},
          {"id":"mx7","type":"paragraph",
           "children":[{"text":"> [!TIP] 提前一天把行李装好，第二天早上只管出门。"}]},
          {"id":"mx8","type":"paragraph",
           "children":[{"text":"### 预算"}]},
          {"id":"mx9","type":"paragraph",
           "children":[{"text":"| 项目 | 预算 |\\n| --- | ---: |\\n| 车票 | 320 |\\n| 住宿 | 450 |\\n| 吃喝 | 300 |\\n| **总计** | **1070** |"}]},
          {"id":"mx10","type":"paragraph",
           "children":[{"text":"$$\\n320 + 450 + 300 = 1070\\n$$"}]},
          {"id":"mx11","type":"paragraph",
           "children":[{"text":"```text\\n周六 09:12 出发 → 11:40 到达\\n周日 17:05 返程 → 19:33 到家\\n```"}]},
          {"id":"mx12","type":"paragraph",
           "children":[{"text":"---"}]},
          {"id":"mx13","type":"paragraph",
           "children":[{"text":"回来之后把照片和票根补进这一页，==这一趟就完整了==。","bold":true}]}]}
        """
    }

    /// 混搭篇存量一次性追加判定（纯函数，表驱动
    /// 抽段面同 guideRefreshVerdict 口径）：
    /// settled → "settled"；空库 → "empty"；id
    /// 在册（含待删/改过）→ "present"（只盖
    /// 戳）；缺失 → "append"。
    static func mixAppendVerdict(
        settled: Bool, memoCount: Int, present: Bool
    ) -> String {
        if settled { return "settled" }
        if memoCount == 0 { return "empty" }
        return present ? "present" : "append"
    }

    /// 混搭篇存量追加执行面：判定走
    /// mixAppendVerdict；append 才插入种子原
    /// 形，present/append 均盖戳，settled/
    /// empty 零动作。失败抛错（调用方不盖戳、
    /// 下次启动重试）。Diag 决策行逐趟落。
    static func appendMixSeed(
        lib: MomentLibrary, memoCount: Int
    ) throws {
        let settled = Self.seedMarker(
            Self.mixAppendKey, lib: lib)
        var present = false
        if !settled, memoCount > 0 {
            guard let (items, _) = Self.parseStrict(
                try lib.listMemosJson()) else {
                throw NSError(
                    domain: "MomentLibrary", code: 7,
                    userInfo: [NSLocalizedDescriptionKey:
                        "mix append aborted: "
                        + "memo list parse failed"])
            }
            present = items.contains {
                $0.id == Self.mixSeedId
            }
        }
        let verdict = Self.mixAppendVerdict(
            settled: settled, memoCount: memoCount,
            present: present)
        if verdict == "append" {
            try lib.upsertMemoJson(
                json: Self.mixSeedMemo(now: Date()))
        }
        if verdict == "append" || verdict == "present" {
            Self.setSeedMarker(Self.mixAppendKey, lib: lib)
        }
        DiagLog.shared.log(.info,
            "SEED mix append state=\(verdict)")
    }

    /// 混搭篇待办 MD 化存量刷新：未改动（doc 与
    /// 真型待办旧形规范等价）才换新 doc，口径同
    /// refreshDemoSeeds。
    static func refreshMixSeed(
        lib: MomentLibrary
    ) throws {
        guard let (items, _) = Self.parseStrict(
            try lib.listMemosJson()) else {
            throw NSError(
                domain: "MomentLibrary", code: 7,
                userInfo: [NSLocalizedDescriptionKey:
                    "mix refresh aborted: "
                    + "memo list parse failed"])
        }
        let seedDoc = Self.seedDocValue(
            in: Self.mixSeedMemo(now: Date()))
        var verdict = "skipped"
        if let seedDoc,
           let item = items.first(
               where: { $0.id == Self.mixSeedId }),
           item.deletedAtMs == nil,
           let canon = Self.canonicalJSONData(
               item.raw["doc"] as Any),
           canon == Self.canonicalJSONData(
               Self.legacyTodoDoc(seedDoc)) {
            var memo = item.raw
            memo["id"] = item.id
            memo["doc"] = seedDoc
            memo["updatedAt"] = Clock.isoNow()
            guard let data = try? JSONSerialization
                    .data(withJSONObject: memo),
                  let str = String(data: data,
                                   encoding: .utf8)
            else {
                throw NSError(
                    domain: "MomentLibrary", code: 7,
                    userInfo: [NSLocalizedDescriptionKey:
                        "mix refresh serialize failed"])
            }
            try lib.upsertMemoJson(json: str)
            verdict = "refreshed"
        }
        DiagLog.shared.log(.info,
            "SEED mix todo md refresh state=\(verdict)")
    }

    /// 同行混排种子篇一次性追加标记
    /// （feat_seed_studio_note）：居所同
    /// demoBackfillKey（库内 meta
    /// moment_seed_studio_v1，与 Web 模型字段
    /// seedStudioAppended 双桥同行）。
    static let studioAppendKey = "moment_seed_studio_v1"
    static let studioSeedId = "demo_studio"

    /// 同行混排种子篇（2026-12-11 用户裁定新
    /// 增）：同页块与块、块与块同行（callout+
    /// 短代码原子同段）、普通文本与块混排（文
    /// 本节点与引用原子同段），块形态与 / 功能
    /// 产物同构（MD 源码段 + 行内原子规范
    /// 形）。双端同 id 同文（Web sample_data_at
    /// demo_studio，逐字对账见报告）。
    static func studioSeedMemo(now: Date) -> String {
        let t = Clock.iso(now)
        return """
        {"id":"demo_studio","title":"阳台小花园手记","pinned":false,
         "createdAt":"\(t)","updatedAt":"\(t)",
         "doc":[
          {"id":"st1","type":"paragraph",
           "children":[{"text":"阳台上这几盆是今年春天开始养的，照料的节奏和踩过的坑都记在这一页。#阳台","bold":true}]},
          {"id":"st2","type":"paragraph",
           "children":[{"text":"## 本周照料"}]},
          {"id":"st3","type":"paragraph",
           "children":[{"text":"早上先摸土，干了再浇；记住 "},{"id":"st3q","type":"quote","children":[{"text":"见干见湿"}]},{"text":"，别一高兴就浇透。"}]},
          {"id":"st4","type":"paragraph",
           "children":[{"id":"st4c","type":"callout","calloutType":"tip","children":[{"text":"新芽怕晒"}]},{"text":"，"},{"id":"st4k","type":"codeBlock","children":[{"text":"dry?water:wait"}]},{"text":"贴盆边"}]},
          {"id":"st5","type":"paragraph",
           "children":[{"text":"- [x] 薄荷掐了顶，侧芽已经冒出来"}]},
          {"id":"st6","type":"paragraph",
           "children":[{"text":"- [ ] 给番茄搭架子，绑的时候别勒太紧"}]},
          {"id":"st7","type":"paragraph",
           "children":[{"text":"> 植物不会说话，但叶子会把答案写在脸上。"}]},
          {"id":"st8","type":"paragraph",
           "children":[{"text":"> [!WARNING] 连着阴雨就停肥，盆底积水先倒掉。"}]},
          {"id":"st9","type":"paragraph",
           "children":[{"text":"### 浇水记录"}]},
          {"id":"st10","type":"paragraph",
           "children":[{"text":"| 植物 | 频率 |\\n| --- | ---: |\\n| 薄荷 | 2 天 |\\n| 番茄 | 3 天 |\\n| 多肉 | **10 天** |"}]},
          {"id":"st11","type":"paragraph",
           "children":[{"text":"$$\\n2 + 3 + 10 = 15\\n$$"}]},
          {"id":"st12","type":"paragraph",
           "children":[{"text":"```text\\n周一 浇水 + 转盆\\n周四 查虫 + 掐顶\\n周日 拍照记长势\\n```"}]},
          {"id":"st13","type":"paragraph",
           "children":[{"text":"- 工具：小铲、喷壶、园艺剪\\n- 肥料：缓释肥一小把\\n- 备用：陶粒垫盆底"}]},
          {"id":"st14","type":"paragraph",
           "children":[{"text":"1. 先看土\\n2. 再看叶\\n3. 最后才动手"}]},
          {"id":"st15","type":"paragraph",
           "children":[{"text":"这周的重点是**控水**和*通风*，==新芽长势不错==，~~天天浇~~的习惯改掉，行内公式 $h = 12\\\\,cm$ 记一下。"}]},
          {"id":"st16","type":"paragraph",
           "children":[{"text":"---"}]},
          {"id":"st17","type":"paragraph",
           "children":[{"text":"等番茄红了，把第一颗果子的照片补进这一页，==这个夏天就完整了==。","bold":true}]}]}
        """
    }

    /// 同行混排篇存量追加执行面：判定走
    /// mixAppendVerdict 同口径；append 才插入
    /// 种子原形，present/append 均盖戳，
    /// settled/empty 零动作。失败抛错（调用方
    /// 不盖戳、下次启动重试）。Diag 逐趟落。
    static func appendStudioSeed(
        lib: MomentLibrary, memoCount: Int
    ) throws {
        let settled = Self.seedMarker(
            Self.studioAppendKey, lib: lib)
        var present = false
        if !settled, memoCount > 0 {
            guard let (items, _) = Self.parseStrict(
                try lib.listMemosJson()) else {
                throw NSError(
                    domain: "MomentLibrary", code: 7,
                    userInfo: [NSLocalizedDescriptionKey:
                        "studio append aborted: "
                        + "memo list parse failed"])
            }
            present = items.contains {
                $0.id == Self.studioSeedId
            }
        }
        let verdict = Self.mixAppendVerdict(
            settled: settled, memoCount: memoCount,
            present: present)
        if verdict == "append" {
            try lib.upsertMemoJson(
                json: Self.studioSeedMemo(now: Date()))
        }
        if verdict == "append" || verdict == "present" {
            Self.setSeedMarker(
                Self.studioAppendKey, lib: lib)
        }
        DiagLog.shared.log(.info,
            "SEED studio append state=\(verdict)")
    }
}

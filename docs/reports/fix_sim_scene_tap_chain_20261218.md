# 线 S 收口：景真点链改齐与焦点链根治

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-18
> 结论状态：现行

已合入 main（merge 402f035e，分支头 5e266e1f），整档双绿。含一处产品码改动（面板焦点重试链），待下版包带出，不触发重出包。

## 改动面

相对 main 合入前（6b1c9a4d）共 5 文件、+315/−36：

- `MomentSimLineXB.swift`：逐面新鲜目标点、面等待窗锚 120、逐面首 tap 落空补 tap、面预算 240 tick+字形偏置、code 面点按认 b 字形左四分位、末面完成即记总账落盘。
- `MomentSimLineXC1.swift`：真点驱动恢复（合流合并丢失）、持焦量测认活 TV、save-focus 失败详情与 diag 取证。
- `MomentSimSelfVerify.swift`：selfverify-avatar 长按等待预算 120s→360s+补长按。
- `MomentEditorPanelFocus.swift`（产品码）：面板关闭焦点有界重试链，0.35/0.9/1.8/3.5s 逐拍复判；焦点意图认 focusBlockId/editingBlockId/slashBlockId 任一同块；持焦也续链至有界拍末；重试决策行 `EDIT panel focus … retry=… n=… src=panel`。

审计账 A/B/C 三类改齐（估式坐标改认实测帧通道、回落显式 FAIL、等待窗锚派发停滞实证 120s、workflow wait_done 同步放大）已随 189 合流（9fab689a）进入 main，本线余量为其后的 linex-b/c1 定向迭代。

## 红项定性与根治

| 红项 | 定性 | 根治 |
|---|---|---|
| linex-b DONE 超时 90s（#867/#868/#875） | 景面：面间布局切换陈旧目标+派发停滞 94s 吃穿面预算+总账落盘被 900 tick 尾巴挡 | 逐面新鲜点、预算 240 tick、末面即记总账 |
| linex-b code 面 caret 20 过冲 | 景面：点按认字形中心落字后，期望位在字前 | 点按认 b 字形左四分位 |
| linex-c1 DONE 超时 600s（#875） | 景面：真点驱动在合流合并中丢失，atom 坐标无人 tap | 恢复驱动+补 idb 名单+atom 补 tap |
| linex-c1 save-focus caret=-1（#876） | 景面：handoff 重建后注册表失配，产品焦已恢复而景读 fr=0 | 持焦量测认活 TV |
| linex-c1 link-cancel fr=0（#879/#883/#885/#887/#888 五轮） | 产品面：面板关闭夺焦后被移除落定/handoff 重建辞焦，单拍重试见第一响应者在位而跳过、辞焦后无人再夺；handoff 清编辑态后守卫误杀重试 | 有界重试链逐拍复判、持焦续链、意图认斜杠在位 |
| selfverify-avatar 长按失败（#895） | 景面：idb 长按派发停滞 113s 超景预算 120s | 预算 360s+补长按 |
| KB-AVOID-TAIL blank-create 未建成 | 景面：Duo 矮屏滚位写死越界+点按段帧底与行底差 | 滚位认 kbTop 相对量、点按认行底带（随 189 合流） |
| #872/#891–#893 失败 | 基础设施：runner 未获取、零步骤执行 | 补派接续，不计产品红 |

断言口径不变：全部修复只动坐标来源、等待窗与量测认领面，未削任何断言期望值。

## 整档结论（头 5e266e1f，严格 27.2）

| 轮次 | 范围 | 结论 |
|---|---|---|
| 50185767865（push） | 核心景 | success |
| 50185770224 | selfverify-avatar 定向 | 6/6 PASS（press-began ms=937） |
| 50188959124 | linex-a/b/c1/c2、kb-avoid-tail、kb-card-blank、kb-slash-insert、selfverify-avatar/dark/export-fail、home-grid-cols | 全 PASS：LINEX-A 11/11、LINEXB ALL PASS、LINEX-C1 7/7、LINEX-C2 46、KB-AVOID-TAIL 7/7、KB-CARD-BLANK 7/7、KB-SLASH-INSERT 3/3、SELFVERIFY-AVATAR 6/6、SELFVERIFY-EXPORT-FAIL 20/20 |
| 50194103138 | bg-color-hold、kb-corner2 四景、launch-underlay-top | BG-COLOR-HOLD 33/33、kb-corner2 四景 whitesegs=0、LAUNCH-TOP 负对照 PASS |

以上均为模拟器/CI 层结论，不等于真机终判。

## 真机终判点（待下版包带出后测）

面板焦点重试链为本线唯一产品码改动，189 不含。真机判据：

1. 链接面板点取消后焦点回编辑、光标位不变，可立即续打；日志见 `EDIT panel focus … src=panel`，重试拍见 `retry=1 n=…`。
2. 斜杠唤起面板后点色取消，焦点不丢、斜杠态保持。
3. 色板/图片等其余面板关闭后同上，不出现键盘收起且光标消失。

## 遗留

- idb 派发停滞上界（实证 48s/94s/108s/113s）无平台保证，景等待窗锚 120s/360s 为实证锚；再现超窗按景面定性迭代，不放宽断言。
- Duo 展开景补景登记不变（展开竖二列证据为景行断言）。

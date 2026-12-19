# 存量 4 红根治（2026-12-07）

> 状态：证据层历史记录 · 适用端 Web · 最近核对 2026-12-07
> 结论状态：历史证据

`tests/l1_known_red.txt` 登记 4 支全修绿并删行，基线现
无登记红。真缺陷 3 处、探针期望/量法漂移 4 支，卡块
机制零触碰。

## 1. probe_bridge_input（B-12 红 1）——量法错

产品目标列是像素 desired-x（桥 `arrowGoalX` 会话 +
hit-test），探针旧期望按字符列推导，比例字体下必假红：
起始列 7 个 `a` 宽 62.28px，末行窄字同 x 最近字界
col17（61.31px）落 off105，像素不变量本就成立。改锁
目标列像素不变量（容差 0.6em，旧病灶差 26.7px 仍被
锁死）+ 跨短块不重置断言 + 场景间点按散会话（旧
Down 靠会话泄漏假绿）。单跑 29/29。

## 2. probe_canvas_focus（红 36）——期望漂移 + 真缺陷 2

- 期望对齐 below-mid 裁定（块下方→下一单元行首、无下
  一→新建段），注血统。
- 真缺陷①：`editor.js` below 路由 `unitBids` 与拖拽
  引擎同名同作用域被 hoisting 覆盖，run-host 只取首
  bid，点文末空白锚错段。改名 `gapUnitBids` 解覆盖。
- 真缺陷②：Web 缺 iOS「末块已空段只聚焦」防堆积守
  卫，空备忘/尾随空段点下方每次新建。JS DOM 判空快
  路 + `dispatch.rs` insertPara 模型守卫兜底；below
  决策 Diag 带 via 来源。卡块分支未动。
- 单跑 66/66，邻接 probe_gap_below 6/6。

## 3. probe_slash_anchor（K5 红 6）——期望漂移 + 真缺陷 1

选区根本没跨图片：裁定 D-3/S4 游程口径，Ctrl+A/拖选
作用域为焦点文本游程，旧期望是虚拟选区引擎时代口径。
K5a–f 按游程改判并新增选区文本断言锁作用域，尾随空
段（materialize_trails）入精确序列。真缺陷：删空块
占位 `<br>` 被 `editor_html_to_inlines` 读成软换行落
盘 `"\n"`，唯一 `<br>` 归一为空文本 + core 断言含负
对照（27/27）。竞态改落定轮询。单跑 43/43 两遍。

## 4. probe_b_group（B-7 红 9）——量法缺陷

S2 游程渲染每栏三段同属一个 `.run-host`，探针把宿主
当一单元只取首 bid，DOM 栏序恒只量到首段、拖拽目标
无从定位；产品桥 `allUnits()` 早已展开。探针量法展开
run-host 与桥同口径，断言未放宽；拖/撤销/重做与 B-3
改落定轮询。单跑 22/22 两遍。遗留：probe_drag_sort
同型量法建议后续同步。

## 5. 验证账

本树干净 dist（戳 d3e1cc9bb6，wasm 4,439,683 B）复跑
4 支：canvas_focus 66/66、slash_anchor 43/43、b_group
22/22、bridge_input 29/29（首跑 B-10/11/13 负载时序
假红、B-12 绿，单跑复跑全绿）。verify_rustweb ALL
PASS、verify_docs 全绿。verify_live deploy 档零登记红
口径由主线部署时整档复跑定账。

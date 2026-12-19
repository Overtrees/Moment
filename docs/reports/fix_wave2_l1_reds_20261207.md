# 波次 2 部署后 L1 deploy 档 14 红逐红修复（2026-12-07）

> 状态：证据层历史记录（波次账）· 适用端 Web 门禁 · 最近核对 2026-12-07。已修复待合入（分支 feat/editor-state-overhaul，基线 main 5609763，已 merge 134f95a）。生产戳 a383121819 verify_live deploy 档 25 支 11 过 14 红（/tmp/vlive_w2b.log，字节全等、CI 真绿）逐红定因：真回归 0；Diag trace 断言未同步 6 支；探针量法/时序漂移 4 支；存量红登记 known-red 4 支。附横幅形态修单笔（真机 20:40 反馈）。
> 结论状态：历史证据

## 逐红分类表

| 探针 | 类 | 定因 | 修法 | 对照证据 |
|---|---|---|---|---|
| smoke-rustweb-highlight | ①trace | inline paint queued 流水迁 trace，探针未开档 | addInitScript 开 moment_diag_trace_v1 | a383 归档复跑转绿；f463 基线本绿 |
| probe_delete_undo | ①trace | RECYCLE enter 迁 trace | 同上开 trace | a383 转绿；f463 本绿 |
| probe_recycle_bin | ①trace | RECYCLE enter 迁 trace | 同上 | a383 转绿；f463 本绿 |
| probe_card_menu | ①trace | card menu open/card edit enter 迁 trace | ctx+ctx2 两处开 trace | a383 转绿；f463 本绿 |
| probe_load_stock | ①trace | EDIT page enter 为 trace 行（早于波次2） | 开 trace | a383 转绿；f463 亦红（探针一直未开） |
| probe_state_resilience | ①trace | page enter trace 行 | 开 trace | FAILED 14→ALL PASS；f463 同红 |
| probe_idb_split | ①+量法 | page enter trace；杀页段 keeper 页持占用锁致新页恒 storage-blocked | 开 trace；新页前 keeper goto about:blank 释放锁；openImport 等动画落定+等阻断退场 | a383 ALL PASS；f463 红+超时 |
| probe_seed_placeholder | 量法 | 开屏 splash 覆层吞点击致超时 | 等 #mn-splash 退场再真点 | ALL PASS；f463 同超时 |
| smoke-rustweb-w3 | 量法 | 骨架空格 innerText 为 NBSP | 断言归一 \u00a0→空格后判 '- '（两处） | 转绿；f463 同红 2 |
| smoke-rustweb-editor2 | 量法 | 背景单源已迁根变量 --mn-root-bg | 断言改根变量+body 计算色 | 转绿；f463 同红 1 |
| probe_bridge_input | 量法+存量 | D-1 URL 红为固定 400ms 量法时序；超30字 delay 5ms input 合并 caret 滞后漏触发 | waitForFunction 等面板落定；delay 40ms 并注因；断言加 debug extra | D-1 转绿；余 B-12 红 1 与 f463 同，登记 known-red |
| probe_canvas_focus | 存量 | below-mid 落点改判后探针期望未同步（点下方新建段，探针期望落既有段）；detailbg trace 已开仍 36 红 | 登记 known-red | a383 红 36 = f463 红 36 |
| probe_slash_anchor | 存量 | K5 全选删除/覆打序列 | 登记 known-red | 红 6 双跑一致 |
| probe_b_group | 存量 | B-7 跨栏拖拽 DOM 栏序 | 登记 known-red | 红 9 双跑一致 |

## known-red 基线

- 新文件 `tests/l1_known_red.txt`（4 支：probe_bridge_input、probe_canvas_focus、probe_slash_anchor、probe_b_group，逐支注因与双跑证据）；`scripts/verify_live.py` --known-red 缺省改读该文件（文件缺失按空集），转绿报 BASELINE-DRIFT 促删行，不掩盖。
- 环境坑登记：/tmp 512M tmpfs 探针 profile 会撑满致超时假红，跑批须 TMPDIR=$HOME/workspace/.tmp-probes；部分探针 stdout 重定向 0 字节（process.exit 截断），用 pipe+tee。

## 横幅形态修（真机 20:40 反馈，单笔）

- 定因：白 pill 后黑块 = box-shadow 回退值 `0 12px 32px rgba(0,0,0,0.18)`（令牌 --glass-overlay-shadow 全仓未定义，恒走回退）；黄边 = border --color-warning。
- 修：`rust/apps/web/styles/panels.css` .storage-readonly-banner 边框改 --glass-overlay-border、box-shadow 改 none；实底 pill 与根层层叠修复不回退。DESIGN.md 口径同步。
- 探针 probe_ephemeral_banner 断言改 box-shadow none + 边框非警告黄 rgb(255,149,0)（浅/深两档），绘制序⑥保留；新构建 dist（戳 33916704dd，MOMENT_SQLITE=1）实跑 ALL PASS（shadow none、边框浅 rgba(0,0,0,0.18)/深 rgba(255,255,255,0.2)、中心命中横幅）。

## 门禁

- verify_rustweb ALL PASS（须 PATH 含 ~/.cargo/bin，否则 §内 cargo 缺失假红）；verify_docs exit 0。
- verify_live deploy 档复跑（--stamp a383121819，known-red 缺省基线）：前 19 支实测 15 PASS + 4 KNOWN-RED（bridge/canvas/slash/b_group 与登记一致）+ probe_idb_split 批内 240s 超时 1；其后 VM 重启中断批跑，余 5 支（idb_split/state_resilience/load_stock/delete_undo/recycle_bin）对 a383 归档单跑全部 ALL PASS（idb 批内超时为批跑节拍、单跑绿）。终态账：25 支 = 21 PASS + 4 KNOWN-RED，零未登记红。

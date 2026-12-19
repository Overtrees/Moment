# Web 首页搜索恢复原有形态（2026-12-11）

状态：证据 · 已修复待合入部署；本地 dist 真浏览器探针验证，线上端到端归合入部署后。
> 结论状态：现行

用户裁定（2026-12-11 11:26）：Web 首页搜索仍是 1.0.6 底部胶囊形态，恢复成原有。iOS 搜索形态分流（竖屏/iPad 原地展开、横屏/Duo 键盘胶囊）不动，本批 iOS 文件零改动。

## 原有形态（ebe4e62f 之前，git 历史实证）

- 触发钮右上（absolute right 20/top 7），点击后展开面板同锚右上原地展开：`position:absolute; right:20px; top:7px; height:var(--chrome-capsule-h)`，overlay 玻璃面（--glass-overlay-*），内距 14×chrome-scale。
- 输入宽 `140px×chrome-scale`，挂载自动聚焦；输入即过滤（命中/空态走列表既有管线）；Esc 收起、失焦（onblur）收起回触发钮，query 保留。
- 无键盘跟随：不量 visualViewport，面板位置与软键盘无关（移动端键盘升起时面板仍在页眉原位）。

## 恢复（机制整替）

- `.glass-search-panel` 回原有 absolute 右上声明（逐值同 ebe4e62f 前），`.glass-search-input` 回 140 宽档。
- 退役底部胶囊：`--search-kb`/`__mnSearchKb` visualViewport 监听与 fixed 底部面板整删，Web 源码 grep 零残留；verify_rustweb 负对照锁两符号 + 面板 absolute 锚。
- 超宽（≥1280）right 居中列对齐与横屏紧凑高 48 两条既有媒体规则原样适用于恢复后面板（ebe4e62f 时未动，本批亦未动）。

## 双端一致性对账

Web 恢复后与 iOS 竖屏/iPad 同为「触发钮原地向左展开」语义；Web 无 Duo/横屏键盘胶囊分流（浏览器形态不分），与 iOS 分流裁定不冲突。原有已知口径保留登记：失焦即收起（点列表展开组会关面板、query 保留过滤不丢，probe_search_hits 既有注释同口径），不顺手改设计。

## 断言与验证

- 新探针 `tests/probe_web_search_restore.mjs`（l1_manifest nightly、L2、behavior 锁）：触发钮右上、面板 absolute 右上几何（top<40、右距 20、底距>300 非底部）、输入 140 档+自动聚焦、--search-kb 未写入负对照、命中种子《使用指南》、未命中空态、Esc 收起、失焦收起。
- verify_rustweb F-2 搜索输入断言改判回 140 宽（血统：ebe4e62f 改 flex:1，本批恢复），新增面板锚与底部符号负对照。
- 未验：合入部署后线上端到端（verify_live + 生产域搜索展开/命中/空态）；移动真机软键盘升起时面板原位观感归用户终判。

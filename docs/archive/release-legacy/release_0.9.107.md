# 0.9.107 发布报告（build 134，现行版）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

## 一、本版内容

基线 main `c0627e06`（0.9.106）。版本笔 0.9.107 / build 134 已落。本版为九分支合流组版（按 2026-12-03「验证合并跑」口径：各线只做落码 + 定向断言，全量门禁在合流树上统一跑）：

| 件 | 内容 |
|---|---|
| P-04 原生面（`fix/data-risk-note-native`） | 备份页常驻数据风险提示（Web 已上线同款），五语文案 + 警示色令牌 |
| PDF 文本层定叉探针（`fix/pdf-text-body-visual`） | export_probe 新增视觉 OCR 通道 `pdf_visual_body`（检查总数 56→57、EX217-17 扩锁、Diag 记 `EXPORT pdf layers` 计数行），为 0.9.106 唯一红 `pdf_text_body` 的甲/乙分叉装机定叉 |
| P-06 VoiceOver（`feat/voiceover-labels-20261203`） | 五语 a11y 键 +11、卡/行/图面无障碍收口、新锁 AX218；VoiceOver 行为归真机终判 |
| P-11 回收自动清理（`feat/recycle-autopurge`） | 待删超 30 天启动自动定删（纯核计划 + 现行定删漏斗执行、不新开删除路径）、开关默认开可关、回收页容量行；FFI 契约 +1（attachment_sizes） |
| P-05 合并导入（`feat/import-merge`） | 备份合并导入三方法（preview/apply/cancel）+ 冲突副本口径；FFI 契约 +3；落码中抓修真 bug：无 avatars 备份会抹现库头像，已根治 |
| P-08 跨栏拖拽（`feat/cross-column-drag`） | 双栏跨栏拖拽（数据序恒保一刀切、流式不跨栏不变），新锁 XC218 |
| P-02 列表多选 + 勾选框左置（`feat/list-multiselect`） | 长按进多选、底部操作栏导出（ZIP/合并双选）/删除（批量软删 + 整组撤销）；勾选框按 16:09 改判置卡片左侧外、卡片右内缩让位（右上圈退役） |
| 量测口径（`feat/metrics-caliber-20261203`） | 开篇 firstblock 埋点 + 输入延迟量测 + 桥工具 44→46 件、新锁 ML218；首组同口径数值待装机回填 |
| 脚本拆分（`refactor/build-scripts-split`） | build-app2.sh / verify_ios.sh 按族拆为入口 + 分段（机械纯切片 + 合读面回指），构建遍数与断言面逐项对账 |

合流后 FFI 契约合并态 **31 条**（27 基线 + P-11 1 + P-05 3），DB208-4 改锁 31；bindings 内嵌 checksum 与契约表逐值全等、冒烟步 1 契约测试实算通过（三方闭合）。

### 合流批跟进修（均在合流树上定因根治，非分支原样）

- **静态段 10 红全处置**：改判 5（B34-6/DT36-3/LV62-4/PD146-1/BS186 计数随新功能面实测对账）、取段随迁 2（BK40-4、CV210）、MD207 合并段接线改判；DT46-6+SZ216-2 构建接线根治（home_grid 遍清单漏多选两文件、两新遍自家 primary 重复登记）；IL197-1 落码（多选两尾巴补 LangStore 观察）；SZ216 体量根治（双栏派生单点迁 DragExport 分册，MomentEditorModel 1022→980 行）。静态段终局 **854 ✓ / 0 ✗ ALL PASS**。
- **P-06 网格卡 a11y 修饰合流错位**：accessibilityElement/AddTraits 被错位插进 onPin 闭包（多选尾巴重构与 P-06 插入点交叠），移出链回卡面本体（与列表侧同形）；同面 8 处插入点全量普查、余 7 处形态正常。
- **merge_import 测试夹具竞态**：四条测试同 pid 共用同一 pkg.zip 路径并行互覆写、全量负载下读半截包 UnexpectedEof（单跑彩票式漏过）；tmp_zip 加原子序号、每次调用独立目录，同型隐患普查（native_pipeline/pipeline/phase2_sync/storage lib）无同型。修复后连跑 6/6 + 全量步 1 复验绿。
- **全量 verify [218] 家族三组**：RP218 结构探针三判据改判对齐源码规范形（阈值/键跨行写、no-bypass 计数 1→2 = 本体定义 + 漏斗内唯一调用；机制逐项坐实、原判据未对真实形态跑过）；MS218-8 总遍数改判 176→178（血统对账：基 173 + 跨栏 2 + 多选 2 + 量测 1，构建产物实测一致）；AX218-3 真缺口落码（回收页自动清理 Toggle 补 accessibilityLabel）；AX218-4 三点登记豁免（多选两尾巴收口在组合点、备份遮罩收口落普查窗外、手势提示瞬态面，均逐点坐实）。

## 二、组版与冒烟账

- 本机段：静态段 ALL PASS（854 ✓）；本批改动 Swift 文件 primary 真类型检逐件零 error（多选/编辑模型/拖拽分册/首页网格/回收页五件）；本机内存未达 C 类开跑线，cargo 契约实算归 tree 步 1 承担。
- 正式全量冒烟（smoke_ios.sh）**第 7 次全绿**，`SMOKE ALL GREEN — 可出包`：cargo test --workspace 全过（23 套，FFI 契约 31 条在内）→ FFI 重建 ✓ → 构建 ✓（178 遍）→ verify_ios.sh **1171 ✓ / 0 ✗ ALL PASS**。
- 前 6 次未过逐项定因：①③⑥ 磁盘因（见第三节）；② 步 1/2 绿、步 3 抓出 P-06 合流错位（真代码伤，已修）；④ merge_import 竞态（真测试缺陷，已修）；⑤ 步 4 RP218 探针形态问题（已改判，步 4 单独补跑后续出 MS218/AX218 两组同批处置后，第 7 次完整四步一次全绿收口）。
- 产物：Moment-0.9.107.ipa（0.9.107 / build 134，bundle id com.canopies.moment），**14,563,907 B，md5 `64ced1da9760ff5c0bcc46050a297f6d`**，分片拉回、本地与 tree md5 逐值一致。

## 三、tree 磁盘事件（如实登记）

- 本批冒烟三次死于 /data（20G）耗尽，根因与 0.9.106 同族而形态不同：`moment-storage` 的 bomb 大夹具测试（120MiB 包）在 target/test-storage-bomb 落 staging，**失败即留残渣**（单次 ≈0.8–1.1G），三次失败叠加 2.4G；该测试起始空闲需 ≈2.4G（2.4G 过、2.2G 败实测临界）。
- 处置账（均按清理规矩：只清已收口线、清前核无在跑进程引用、工具链面禁清、逐项列账）：bomb 残渣两轮 ≈3.5G、B-5 只读线 target 1.4G + 其仓库副本 0.3G（分支已推送、git 内全量）、0.9.106 构建产物 0.14G、P-08/线E app build 各 ≈0.14G、勾选框线 storage-worker target 0.23G、本线 target 增量缓存 0.46G。
- 终局解法：本线 cargo target 整体迁根卷（余量较大）并软链回原路径——bomb staging 改吃根卷、app 构建吃 /data，两侧脱离临界；第 7 次步 1 一次过。**留账**：bomb 测试失败留残渣的卫生问题建议后续立项（staging 改临时目录 + 失败自清），本批未动测试语义。

## 四、装机后待验清单

- 桥 `export_probe` 装机实跑：期望 **57/57**——`pdf_text_body` 与新增 `pdf_visual_body` 对照定叉（视觉过 + 文本红 → 甲支：PdfMaker 改走 viewPrintFormatter 打印面；双红 → 乙支查绘制面）。
- 量测线首组同口径数值按其报告规程装机复跑回填（开篇 settle / 输入延迟三档）。
- 中继 46 件版部署 + `check_manifest_sync --live` 对账（现行线上 44 件）。
- P-02 桥场景实跑：`multiselect_export` / `multiselect_delete` 两场景。
- 线 G 搜索索引增量：改后首搜桥补跑（Diag invalidation 行 + 首搜耗时）。
- P-06 VoiceOver 三面真机走查（首页卡 / 编辑器图面 / 回收站，含本批新补的自动清理 Toggle 标签）。
- PDF 打印效果终判（用户手看打印预览）。
- 常规：冷启、首页、编辑保存、设置页版本号显示 0.9.107；P-11 自动清理开关与容量行目检；P-05 合并导入一篇冲突包手验。

# 卡面胶囊去 # 前缀（impl_card_tag_no_hash，2026-12-04）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

证据状态：落码与定向验证已实证（proven，本报告各节标注口径）；全量验证与真机/线上目检归合流批（未竟面如实登记于末节）。

## 一、裁定与评估

用户 2026-12-04 令评估「卡面有没有必要显示 #」，主线评估结论：没必要——「这是标签」的信号已由蓝色胶囊本体承担，# 是重复标记且白占一字宽；# 的真正作用面在编辑输入（语法标记）与搜索提示，两处保留。用户同日拍板「卡面去掉 #」。

## 二、现行真值（落码前通读，proven）

- **原生**：标签值由列表层扫描派生（MomentHomeDerive.swift `MemoItem.tags`，字符扫 `#` 后词面、去重保序、上限 3），**值本体不含 #**；卡面两呈现点各自在渲染时补前缀——MomentHomeGrid.swift 的 `squareTags`（方卡）与 `titleRow`（行卡）各一处 `Text("#\(tag)")`，全 app 仅此两处（grep 穷尽）。
- **Web**：`scan_tags`（list.rs）产出**带 # 前缀**的值（`Summary.tags`，上限 3），呈现单点 = `TagList` 组件（文本卡/图片卡两消费点同出此点），渲染 `"{tag}"` 直出带 # 文本；截断由 CSS `.item-tag { max-width: calc(50% - 2px); overflow: hidden; text-overflow: ellipsis }` 对呈现文本咬合（AF225 收敛口径）。
- 摘要回退面双端本就不带 #（Web summarize 回退 `trim_start_matches('#')`、原生 summary 回退 `tags.first` 值本体），非胶囊面、不在本线范围。

## 三、落码（只动呈现层）

**原生**（分支 `fix/card-tag-no-hash-20261204`，基点 release/0.9.110 @ e60a7639）：
- MomentHomeGrid.swift 两呈现点 `Text("#\(tag)")` → `Text(tag)`，各附裁定注（方卡处为口径全文、行卡处为摘要注）。标签值本体、扫描派生、chipCap/frame 宽度机制一字未动——截断由既有帧对无 # 文本本体咬合，每枚多显一字即裁定收益点。
- 新增机制锁 **verify_ios [227] TH227**（verify_ios.d/11 段尾）：TH227-1 补前缀形态 `"#\(tag)"` 代码行全 app 零残留；TH227-2 `Text(tag)` 恰 2 处且 squareTags/titleRow 两段各一（第三呈现面出现即红）；TH227-3 负面对照——斜杠 hashtag 无选区臂 `'#'+种子文` 产出在位、派生扫描 `if ch == "#"` 标记在位（编辑面与值本体不动的证据面）。

**Web**（分支 `fix/card-tag-no-hash-web-20261204`，基点 deploy/web-merge-batch4-20261204 @ 81248513）：
- list.rs 新增呈现单点 `tag_label(tag) = tag.strip_prefix('#').unwrap_or(tag)`（scan_tags 旁、口径注全文）；`TagList` 渲染改 `"{tag_label(tag)}"`，`key` 仍用原值保身份稳定。扫描值本体（含 Summary 缓存）不动。
- 新增单测 `card_tag_label_no_hash`（list.rs hashtag_search_tests 模块，use 补引 scan_tags/tag_label）：扫描值带 # 本体不变、呈现剥 # 且剥后文本即截断对象、无前缀值直通、**负对照**（正文孤立 # 后接空格/行尾不产生标签、不上卡面）、搜索双形态同篇复证。
- 新增机制锁 **verify_rustweb §70**：tag_label 定义恰一/渲染消费恰一、TagList 段无裸 `"{tag}"` 渲染、scan_tags 口径注在位、两单测在位。
- 对齐探针 `tests/probe_card_face_align.mjs` 的 harness 胶囊文本同步为剥 # 后形态（其 DOM 按生产 TagList 同构建模，§67 探针的同构前提随呈现口径更新；宽度判据不变）。

**不动面**（逐项核对）：编辑页正文 `#标签` 字面、斜杠菜单 hashtag 插入产出（双端）、搜索值映射（带 #/不带 # 均命中，storage FTS 与 Web 子串双面既有断言守恒）、导出保真面（hashtag = paragraph 行、无新块型，HT224 登记口径不变）。

## 四、验证账（定向；全量归合流批）

- **原生**：TH227 本体在修复树 OK；对 0.9.110 基线恰红 TH227-1/2 四子项（TH227-3 两边皆过，不动面守恒得到对照证明）。`verify_ios_static.sh` 修复树 **STATIC ALL PASS**（含 [223][224][225][227]）。改动文件 MomentHomeGrid.swift 以 build-app2.sh 同款参数（07-editor-lib 段 home_grid 遍原文命令块）本机 primary 真编译 **零 error、home_grid.o 产出**（仅一条既存 onChange 弃用警告、与本改动无关）。
- **Web**：§70 本体在修复树 PASS；对批四基线恰红 5 子项（单测缺失项除外皆机制项）。`cargo test -p moment-web -j2` **143 全过**（含新 `card_tag_label_no_hash` 与既有 `hashtag_value_search_mapping_web`）。`probe_card_face_align` **ALL PASS**（剥 # 文本下：窄屏两卡胶囊逐枚同宽 [70,70,59]、前两枚真截断、第三枚全显——去 # 的一字收益在量测面可见；宽屏同式全过；负对照克隆仍咬合）。`verify_rustweb.sh` 本机全量：§70 ✓、红项恰 14 项且全为「dist 缺失」环境项（与既往各线本机口径逐项一致、零新增回归；dist 面归 tree 合流批构建）。
- §8 wasm 预算：本线 Web 增量仅呈现函数与一处渲染调用（字节级），批四续更后顶 4,778,265、批四构建实测 4,772,590、余量约 5.7KB，本线远在其内；合流批构建时按例复核。

## 五、数据四维交代

- **实时性**：呈现为渲染时派生（原生 SwiftUI body / Web TagList 渲染点），无落盘副本；编辑改标签后列表重渲染即新形态，事件驱动收敛、不靠 TTL。
- **准确性**：呈现值 = 扫描值在呈现单点剥前缀，无第二真值源；Web SUMMARY_CACHE 缓存的是带 # 的值本体、剥离只发生在渲染点不入缓存，不存在缓存呈旧形态面。
- **完整性**：值本体、摘要、搜索、导出四面零变更（断言面：TH227-3、§70 ②③、搜索双单测）；胶囊枚数与 +N 口径不变。
- **可靠性**：双端各一呈现单点 + 机制锁带负对照（基线恰红已实证）；回潮路径（任一呈现点再补 #、或新呈现面绕过单点）均被计数型断言咬住。

## 六、合流序注

- 原生：与运行时复核线 `fix/card-align-native-runtime` 同改 MomentHomeGrid.swift——本线只动两处 Text 文本行与相邻注释，**不动 chipCap/titleCap/frame 任何宽度行**；合流时宽度段以复核线为准、本线文本改动叠加即可，冲突面仅注释相邻。
- Web：与下一轮 Web 批同入；§70 与 probe_card_face_align 的 harness 更新随行（§67 判据不变、仅建模文本随呈现口径更新）。

## 七、未竟面（归合流批）

- 全量 verify_ios / run_all 与组版冒烟：归 0.9.111 合流批（原生）与下一轮 Web 合流批（构建 dist 后 §1 等 dist 节转绿、线上探针复验）。
- 真机/线上目检：胶囊无 # 呈现、每枚多显一字、双卡同内容对照——随 0.9.111 装机批与 Web 部署后执行，本线未冒充已过。
- 编号沿革：[227] 为避让并行线基点自编组而取；§70 为批四 §65–§69 后的顺延号。0.9.111 合流定号 [227]（110 基点空位、保号）；并行线定号 PV228/SR229/PA230/AF226。合流改判（与 AF226 同改 Grid/Rows）：行卡呈现改经 HomeTitleRowMath 核心，TH227-2 判据改 Text(chip.text)、TH227-1 增核心段无 # 字面构造，判据不变。

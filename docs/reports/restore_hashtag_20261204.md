# 斜杠标签（hashtag）恢复 — restore_hashtag_20261204

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

日期：2026-12-04。范围：原版 2026-11-17 v2.2.7「旧语法清理」删除的 7 项斜杠命令中，只恢复 hashtag 一项，其余 6 项（装饰分割线、提示、问题、提及、居中、彩色标签）不动。双端落码：Web 分支 `feat/restore-hashtag-web-20261204`、原生分支 `feat/restore-hashtag-20261204`；全量验证归合流批（原生随 0.9.110 队列、Web 随下一轮 Web 合流批）。

## 一、现行真值核查（落码前逐项坐实）

1. **卡面标签机制与当年删除无关（proven）**：现行卡面标签是列表层对正文的文本扫描派生，与斜杠命令表、与原版 INLINE_MAP 均无关系，删除当年未触及此面。
   - Web：`list.rs` 的 `scan_tags` 扫描段落首个子节点的文本，标签 = `#` + 连续标签字符（字母数字、`_`、`-`、CJK 汉字），去重保序、上限 3 个，渲染为 `.glass-tag.item-tag` 胶囊（圆角 999、蓝色文本），呈现于文本卡与图片卡。
   - 原生：`MomentHome.swift` 有逐字同构的扫描（段落首子节点、上限 3、同字符集）。
   - 结论：编辑页手工输入纯文本 `#标签` 即被此扫描派生显示——恢复斜杠项只需让命令产出同样的纯文本，不需要、也不得新造标签数据格式。
2. **原版定义（考古，git `a40815f7^`）**：`commands.js` 中 hashtag 项为 id `hashtag`、标题「标签」、副题「插入 #标签」、keywords `tag 标签 #`、type `inline_hashtag`、拼音 `bq`、快捷键提示 `#`；`use-slash.js` 执行映射 `inline_hashtag: ['#', '']`——对选区文本加 `#` 前缀，无选区时以整块文本（或种子文）加前缀。产出即纯文本 `#标签`，与现行扫描口径天然一致。
3. **搜索覆盖（实测 proven，详见第三节）**：现行搜索索引对标签值的覆盖已完整，本线无需改索引实现，只把实测结论转成永久断言锁定。

## 二、落码

落位双端一致：**highlight 之后、codeBlock 之前**（原版邻位；原生表其后紧邻 codeBlock 的相对序与 Web 一致）。

### Web（`feat/restore-hashtag-web-20261204`）

- `editor/render.rs`：`SLASH_CMDS` 新增一项（act/oid `hashtag`、ty `inline_hashtag`、icon `hashtag`、文案键 `slash.hashtag`/`slash.hashtag_sub`、shortcut `#`、group 0、kw `tag hashtag 标签 #`、py `bq`）。表长 22 → 23。
- `icons.rs`：新增 `hashtag` 路径（hash 形四笔，与既有图标同描边口径、同为 path 单源）。
- `editor/hooks/slash.rs`：`INLINE_ACTS` 收编 `hashtag`，走既有 `__mnInline` 桥。
- `editor/js/editor.js`：`applyInline` 新增 hashtag 分支——字面前缀族（不造元素）：有选区时以既有偏移口径（`rangeOffsets`/`selectRange`）把光标折叠至选区首、插入 `#` 文本节点、光标落选区尾后一位；无选区插入 `#` + 种子文（`__mnSeedInline`），光标落其后；无可用选区时尾附兜底，与既有路径同式。
- 五语包各加 `slash.hashtag`、`slash.hashtag_sub` 两键（zh-CN 标签/插入 #标签；zh-TW 標籤/插入 #標籤；en-US Hashtag/Insert a #tag；ja-JP タグ/#タグを挿入；ko-KR 태그/#태그 삽입），键集 560 → 562、五包 parity 保持。

### 原生（`feat/restore-hashtag-20261204`）

- `MomentEditorModelSlashCmds.swift`：`SlashCmds.all` 新增同定义一项（icon `Icons.number`）。表长 24 → 25。
- `MomentIcons.swift`：新增 `static let number = "number"`（SF Symbol 井号，图标单源）。
- `MomentEditorModelSlash.swift`：`inlineActs` 收编 `hashtag`；`applyInlineSlash` 新增双臂——有选区在选区首插入纯文本 run `#`、光标落 `s + l + 1`（与行内公式同为字面标记族）；无选区插入 `#` + 种子文纯文本 run。**不走通例分支**：通例会给种子文打 `act: true` 标记键，hashtag 非标记型、打标即第二格式。Diag 由 `applySlash` 通用行 `EDIT slash {act}` 覆盖，无新增决策点。
- 五语包同 Web（原生构建时原样拷入）。

## 三、搜索值映射（实测结论：现行已覆盖，断言锁定）

标签以纯文本 `#值` 存在于正文，索引内容即正文纯文本（含 `#` 原文），无独立标签字段——值映射由文本索引天然成立：

- **存储层（原生 FFI 搜索）** `Store::search`：FTS5 trigram 把 `#` 纳入字符流三元组。实测：`#标签` 只命中带标签篇（纯提及篇——正文有「标签」二字而无 `#`——不命中，负对照成立）；`标签` 命中全部含值篇（标签篇与纯提及篇）；`#travel`/`#travel2024` 精确命中；标签紧贴前文（无空格）同样命中；不存在的值两形态皆空；upsert 改标签后旧值即时零命中、新值命中（FTS 先删后插的编辑收敛成立）。
- **原生应用层**：FFI 存储搜索 ∪ 补充 haystack 子串包含（`computeSearchHits`），查询仅 trim、无 `#` 预处理——`#` 原样参与匹配，结论同上。
- **Web**：`matches_search` 对 `search_text`（含段落 text 字段）做子串包含，查询仅 trim 后小写化——`#标签` 与 `标签` 均命中带标签篇，`#标签` 不误命中纯提及篇。
- **断言**：存储层 `hashtag_search_tests::hashtag_value_search_mapping`（六篇夹具，含负对照与编辑收敛）；Web 层 `list.rs` 的 `hashtag_value_search_mapping_web`（以与 `matches_search` 同谓词的 `search_text` 子串合成驱动——`matches_search` 本体含 diag 留痕一行，其日期面走 js_sys、非 wasm 宿主目标必 panic，是该 crate 宿主测试的既有约束，故测纯谓词本体）。索引实现零改动。

## 四、基线与清单同步

- 原生计数锁 I4（verify_ios.d/01）：斜杠表文案键计数 24 → 25，沿革注记在锁头。
- 原生新锁 [223] HT223（verify_ios.d/11）：条目全字段、分发与双臂执行、图标单源、五语键四子项。
- Web 新锁 §68（verify_rustweb.sh；本线原顺延 §67，合流批四按 §65 展开计数 / §66 选区冲突 / §67 卡面对齐 / §68 本线 / §69 直角高亮重排）：SLASH_CMDS 23 项 + 条目/落位、图标、INLINE_ACTS、editor.js 分支、五语键、搜索单测在位。
- README 功能清单「斜杠命令面板：22 种」→「23 种」（双分支同改）。
- 导出保真矩阵映射登记：hashtag 产出 = 段落字面文本，归 `impl_export_snapshot_rewrite_20261203.md` §3 矩阵的 paragraph 行（正文行内折回），无新块型、无新呈现面，导出链零改动（证据报告不回改，此行即映射登记）。
- 种子《使用指南》对手势/命令仅泛述、无逐项枚举，无需改。

## 五、四维交代

- **实时性**：插入即纯文本入正文，既有 persist 与列表派生链即时收敛；搜索索引随 upsert 先删后插，改标签当次可搜（断言覆盖）。
- **准确性**：产出格式与存量手输 `#标签` 逐字同形，卡面扫描与搜索都认同一真值；无第二格式、无标记键污染。
- **完整性**：存量纯文本 `#` 内容呈现零回归（扫描面未动）；其余 6 项删除项保持删除；五语键五包齐备（深检僵尸扫描净、新键双端有消费方）。
- **可靠性**：双端执行都走既有单点（Web `__mnInline` 桥/原生 `applyInlineSlash`），失败面与既有行内命令同级；Diag 决策行双端在位（Web slash 既有记行、原生 `EDIT slash hashtag`）。

## 六、验证账（本线定向，全量归合流批）

- `cargo test -p moment-storage`：全套绿，含新 `hashtag_value_search_mapping`。
- `cargo test -p moment-web`：138 项全绿，含新 `hashtag_value_search_mapping_web`；`node --check` editor.js 语法过。
- 原生 `verify_ios_static.sh`：STATIC ALL PASS，含 I4（25）与 HT223-1..4。
- Web `verify_rustweb.sh` 本机跑：除 dist 缺失类环境性红（新工作树未构建 dist）外零红；§1 五语 parity 与 §68 单独复跑均过（当时节号 §67、合流批四重排 §68）。
- i18n 深检（双工作树口径各一次）：562 键、僵尸扫描净；仅警告为既存 zh-TW 同值项，与本线无关。
- 改动 Swift 文件 `swiftc -parse` 三件全过；**真类型检（逐文件 primary 真编译）与全量 verify/冒烟归合流批构建面**，本线未在本机跑全量（合并跑口径）。
- 未竟面：插入 → 卡面渲染 → 搜索的浏览器/真机全链实测归合流批部署后探针与装机手验；Web 合流批构建时须先核 §8 wasm 预算余量（本线新增 editor.js 分支与 Rust 表项，余量在百字节级，超限先行体积治理再合流）。

## 六、合流与部署账（2026-12-04 批四回填，Web 面）

- 合流：本线 Web 面 3e612435 以合流笔 506117d1 入 deploy/web-merge-batch4-20261204，verify 节由 §67 重排为 §68（撞号让位卡面对齐）；wasm 增量归因 +1,954 B。
- 线上复验抓出一件本线真缺陷并当批根治：斜杠面板 Enter 键走 editor.js 的 JS 侧 INLINE_ACTS 表分发，该表漏收编 hashtag（点击走 Rust 侧表正常），Enter 应用标签行落块转换路径、无 `#` 产出。修复 854e7713：JS 表补齐与 Rust 侧双面同集、§68 锁新增 JS 表收编断言。复验：全链探针 v2（导入 → 胶囊 → 点击臂 → Enter 臂 → 搜索双形态 + 负对照）在中间戳抓红、在终戳生产域 ALL PASS。
- 部署：随批四上线，生产戳 8c4edbb84a（中间戳 9e3e6eead6 即上述缺陷承载戳，停留约 40 分钟后被终戳取代）。终局报告见 docs/reports/deploy_web_merge_batch4_20261204.md。

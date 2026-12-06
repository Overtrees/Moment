# 种子占位文可执行覆盖全（feat_seed_placeholder_coverage）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


用户 2026-12-01 17:05 裁定：六串种子占位文补齐可执行覆盖，消灭人工抽验格。
背景：种子走键两批（[199]/[200]）只锁「写入点经语言包键解析」这一静态事实；
「新建时实际写入值 == 当前语言包解析值」没有可执行验证面，0.9.97 装机判读时
只能人工抽验。本线只加覆盖，不动六串的键值与写入语义，不新增桥正文写入
工具，不出包——与 [201]/[202]/[204]/[205] 同乘 0.9.98 组版（合流序
[201]→[202]→[203]→[204]→[205]，本线组号 [203]）。

六串：media.imgtext_seed、media.imgtext_row_seed、editor.callout_seed、
editor.list_seed、editor.inline_seed、editor.link_seed。

## 门一 · 覆盖矩阵（普查定案）

| 串 | Web 写点 | Web 原有可执行覆盖 | 原生写点 | 原生原有覆盖 | 缺口与补法 |
|---|---|---|---|---|---|
| media.imgtext_seed | ops.rs apply_type（imgTextCard） | 无（仅 [199] 静态锁） | MomentEditorModel 斜杠建卡 | 仅 [199] 静态锁 | 双端补：Web 探针 + 原生场景 |
| media.imgtext_row_seed | ops.rs apply_type（imageTextRow） | 无（仅 [199] 静态锁） | MomentEditorModel 斜杠建行 | 仅 [199] 静态锁 | 双端补：Web 探针 + 原生场景 |
| editor.inline_seed | editor.js applyInline 无选区分支（桥注入 __mnSeedInline） | 无 | MomentEditorModel 行内命令 | 仅 [200] 静态锁 | 双端补：Web 探针（bold/highlight 两路）+ 原生场景 |
| editor.link_seed | editor.js __mnApplyLink（桥注入 __mnSeedLink） | 无 | MomentEditorModel 链接命令 | 仅 [200] 静态锁 | 双端补：Web 探针 + 原生场景 |
| editor.callout_seed | ops.rs apply_true_block_form 空正文臂 | **cargo 测已有**（true_form_callout_sets_note_and_strips_source 断言写入值 == 「提示内容」，与 FS200-4 包值锁链式闭合） | 无（斜杠转 callout 保 runs、空即空） | 无 | Web 只登记不重复造；原生走负覆盖（场景断言转换不写种子串） |
| editor.list_seed | ops.rs apply_true_block_form 空正文臂 | **cargo 测已有**（true_form_list_splits_per_line） | 无（转列表逐行拆项/空项） | 无 | 同上 |

DC181 核查结论：新场景不新增文件、判读面、探针文件或 Diag 记行锚，
MomentDiagCoverage.swift 无须登记；场景全集精确恒等普查在 verify B25-11，
want 集已同步扩入 seed_placeholder_roundtrip（普查抽跑 PASS、31 景）。

## 门二 · 原生场景 seed_placeholder_roundtrip

MomentBridgeUITest.swift 新增：

- 夹具 `.seedBank`（24 空段）+ 目录注册（scopes 与同类场景一致）；
- 场景枚举 UITestScenarioSeedPlaceholder：openStep → roundStep ×3
  （zh-CN / ko-KR / en-US，场景内 LangStore.apply 切语言、先例同
  settings_surface_roundtrip）→ restoreLangStep（恢复原语言态）→ closeStep；
- 每轮消耗 7 段、经与手指相同的内部入口依次走 imgTextCard / imageTextRow /
  highlight / bold / link（applyLink 提交，与表单提交钮同函数）/ callout
  负覆盖 / bulletList 负覆盖；轮询镜像收敛（Library.persist 写库成功才同步
  镜像，轮询镜像即轮询落盘态）+ notesGet editorDirty 缺席证收敛；
- 正串断言：写入值逐字 == 当轮语言包解析值（断言名只回传语言包键名，
  夹具内容不出桥）；bold 腿另断言 run 带 bold 标记；
- 负覆盖：callout/bulletList 转换后正文不含 editor.callout_seed /
  editor.list_seed 的任何语言解析值，runs/空项形态如旧；
- 收尾走场景框架自建自清链（关编辑器 + 软删 + 真删夹具 + 语言复原）。

## 门三 · Web 探针 probe_seed_placeholder（新增，入 run_all_tests + TESTING.md）

五语（zh-CN/zh-TW/en-US/ja-JP/ko-KR）逐语言：经 moment_lang 偏好 + 包缓存
落定后从列表点开夹具篇（30 空段），先断言桥注入 window.__mnSeedInline /
__mnSeedLink == 当语包解析值，再真跑斜杠命令读回落盘（IDB 组装读）对账：
bold 字面 `**seed**`、highlight 字面 `==seed==`、link 字面 `[seed](url)`、
imgTextCard/imageTextRow 块型 + text == 包值。期望值自 rust/apps/web/lang
五包直读、不转抄。

实跑账：本 worktree 自 main 97b390fd 现构建 dist（指纹 5a4f876961、
storage-worker 同批）+ 本机 headless Chromium，**五语 × 6 项 = 30/30
ALL PASS**。全量回归口径不变（run_all_tests 走 Simular Box，组版时随
0.9.98 一并跑）。

形态定性（源码 + 落盘双证）：
- Web bold 的规范落盘形态是 MD 字面 `**seed**`：桥 applyInline 造 `<b>`
  元素、回 Rust 序列化为字面，与 highlight 的 `==seed==` 同构；原生侧为
  带 bold 标记的 run。两端各自规范形态，种子值本身逐字对账——探针期望
  按 Web 本形立，不拿原生形态套 Web。
- link 落盘文本尾随一行 `\n` 是编辑行序列化形态（插入点后行尾），非种子
  写入值的一部分，探针比较时剥除尾随换行。

探针量法三坑（本轮实证，已在探针内治理，断言实质未放宽）：
1. 列表定位须跨卡形：夹具篇首轮编辑后首页卡由 `.list-item` 文本卡变为
   `.img-card` 图文卡（标题类 `.img-card-title-text`），按 `.list-item`
   定位必然落空；改经行容器 `.swipe-wrapper` 定位 + 标题叶节点坐标真点。
2. 冷启首帧先出演示态、落盘库随后换入，定位/开篇须轮询等夹具行进 DOM。
3. 多轮后编辑器滚动位恢复到中段，目标块可能在视口外，slashDo 先
   scrollIntoView 再取点击坐标。

附带观察（交主线判读，非本线定性）：导入备份替换全库后，冷启首启 Diag
有 `APP seed demo backfilled (5 memos)` 行——演示篇被回填进已导入的库
（夹具与演示篇共存，本线探针按 id 寻址不受影响）。该回填与导入「覆盖
全部数据」语义的交互是否合设计意图，请主线判读，本线未动产品码。

## 门四 · 断言与交付

- verify_ios.sh 新增 **[203]** 组（SP203-1..5）：场景三件在位、Web 探针
  在位 + run_all 登记 + 四串键名、callout/list 的 cargo 两测在位、原生侧
  callout/list 无写点（负覆盖前提）、六串覆盖矩阵完整性逐格对账（python
  逐串归属检查，缺格点名）。
- [203] 抽段实跑：正例 5/5 全过；负对照（影子树变异：场景注册名改名 +
  探针摘 editor.link_seed）SP203-1/2/5 如期红、SP203-5 精确报缺格
  `editor.link_seed:probe`，未变异的 SP203-3/4 保持绿。
- SP203-3 锚定的 cargo 两测本机实跑：true_form_callout_sets_note_and_
  strips_source、true_form_list_splits_per_line 均 ok（同批
  true_form_code_block_preserves_runs 亦 ok）。
- 改动 Swift 文件真类型检：MomentBridgeUITest.swift 以 build-app2.sh
  primary 编译块原参数（本机 ~/ios-native 工具链、全 69 文件同批、
  -primary-file 本文件）零 error。
- verify 总计数注记：[203] 新增 5 锁；0.9.98 合流后总数以组版冒烟实数
  为准（1107 基数 + [201] 4 + [202] 组 + [203] 5 + [204]/[205] 各组）。

## 判读序（销格条件）

0.9.98 装机后桥跑 seed_placeholder_roundtrip 全绿 → 六串人工抽验格全销：
四正串三语真跑读回 == 包解析值、callout/list 两串负覆盖成立、语言态
复原无残留。Web 侧以组版 run_all 全量（含 probe_seed_placeholder）全绿
为凭。

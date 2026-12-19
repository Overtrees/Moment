# Phase 0 编辑页特征测试：覆盖矩阵与实跑账（线 B）

> 状态：证据层历史记录（特征测试）· 适用端 Web · 最近核对 2026-12-07
> 结论状态：历史证据
> 执行环境：本机 Chromium headless（playwright-core 1.55.0 +
> chromium_headless_shell 140.0.7339.16，经兼容软链挂探针写死的
> `chromium_headless_shell-1255` 路径）；实跑对象 = 主检出
> `~/workspace/Moment/rust/apps/web/dist`（现行生产构建，含
> below-mid，生产戳 `a878793d7b`），只读静态服务
> `tools/serve_headers.py … 8096`；探针在 worktree
> `feat/editor-state-overhaul @ d6e784f` 的 `tests/` 下新增，
> 未改产品代码、未提交 git、未跑 gen_docs_index（协调者收口）。
> iOS 端不在本线范围，未执行。

## 一、方法与口径

- 仿既有探针口径：ZIP 备份夹具导入 → `?open=<id>` 打开 →
  真实鼠标点击 + 真实键盘输入；个别光标行定位用程序化选区
  （mdsrc 内行定位、跨段选区端点，与 probe_md_bistate
  `selectAcross` 同口径），动作键恒真实键盘。
- 判定口径同既有专用探针：`argv[2]` 接 baseURL，逐条
  `✓/✗ FAIL`，全绿打印 `ALL PASS` 退出 0，有红退出 1。
- 断言锁期望行为不迁就现行缺陷：红项逐条定性（真缺陷 /
  已知暴露面 / 量法），量法问题修探针，真缺陷登记不改
  产品代码（P0 两件归线 C）。
- 本机并行线负载高（load 曾达 11.5），启动类等待放宽到
  30–60s；落盘判据用 Diag `save_memo` 成功行轮询，不用
  固定睡眠猜时序。

## 二、现有探针盘点（编辑页相关）

入闸 = 在 `tests/run_all_tests.sh` 专用探针名单内（与冒烟
同列全量门禁）；场景 = `tests/run_scenarios.sh` 切片引用。

| 探针 | 行数 | 覆盖面 | 入闸 |
|---|---:|---|---|
| probe_md_bistate | 341 | MD 双态呈现面（两态标记/成品样式/点击回编辑/公式/列表组合并/键盘进入/尾随段/AL-7 下半落点）+ 套用面 MB 集（浮条逐段套用/公式包裹/编辑态再套用/不毁选区负对照）；文件头明示状态机本体不在断言面 | 是 |
| probe_gap_below | 228 | below-mid 六用例：普通段/待办/代码块下缘与块间中点 → 下一单元行首、末块下缘新建段、段内下半负对照 | **否**（run_all 与 run_scenarios 均未引用） |
| probe_md_todo_toggle | 113 | 预览态待办点钮翻勾仍停 preview、点文字进编辑（3 断言，用种子数据非夹具） | **否**（同上） |
| probe_slash_anchor | 529 | 斜杠面板锚定（上/中/下/翻转/滚动跟随/双栏/链接表单锚点）+ 键盘删块不变量 K1–K6（选中卡退格不删、跨块选区删除原子存活、Ctrl+A 首尾外侧原子） | 是 |
| probe_canvas_focus | 597 | 画布空白落焦（空备忘/文末/背景区/头部带负对照）、触摸 pointerup 主路与去重、跨段拖拽选区不被拽塌、图片块选中态留存 | 是 |
| probe_drag_pickup | 580 | 长按拾起跟指/FLIP 让位/取消复位/桌面分流/拾起框几何/覆盖卡拾起菜单 | 是 |
| probe_drag_sort | 399 | 拖拽排序（栏内/跨栏/双栏锚）、撤销重做、落盘重开序一致、触摸长按拖 | 是 |
| probe_run_host | 393 | 游程宿主结构/聚焦口径/光标段跟踪、跨段原生选区 replaceRange 落模型、跨段删除合并、跨源码块钳制、跨段粘贴、组字同步延后 | 是 |
| probe_bridge_input | 533 | 输入/组字/粘贴/选区九项（组字重放、三指撤销、跨段粘贴、音乐胶囊粘贴分流、原子块点击插段、方向键目标列、包裹空白外置、斜杠触发抑制） | 是 |
| probe_card_menu | 468 | 卡片交互深水面：长按菜单、编辑态门禁、换图落盘、图库格换图、菜单项构成、右键全流程 | 是 |
| probe_card_edit_swap | 256 | 编辑态选图换面轨迹普查（只取证，终态硬断言） | 否 |
| smoke-rustweb-w2 等冒烟 | — | 斜杠仅点 todo 一项；reload 保编辑 + 待办态一条 | 是（冒烟列） |

盘点结论：呈现/锚定/落焦/拖拽/宿主/桥输入面覆盖厚；
**状态机本体（回车提交分界、失焦语义）、斜杠逐项产出、
复制/剪切剪贴板产出、杀页恢复会话面**四面无探针，本线补齐。

## 三、新探针清单（tests/probe_char_*.mjs）

| 探针 | 覆盖 | 断言 | 实跑 |
|---|---|---:|---|
| probe_char_md_transitions | 双态进出全路径：通用回车提交、AL-5 失焦不提交+点回续编、MdEdit 单槽移交、Shift+Enter 软换行、骨架删尽回 Plain、AL-3 代码分界、AL-4 无序/待办/有序续项与空项提交、P0-2 打字 `---`、连续 MD 块打字跳焦钉 | 27 | 23 绿 4 红 |
| probe_char_slash_items | 斜杠 25 项逐项产出：面板全表普查、8 个 MD 双态项骨架+落点+续打、paragraph、divider 提交、5 行内包裹、hashtag、formula/mathBlock、codeBlock（P0-1 钉）、link 表单落点、5 卡片/媒体 wrap | 41 | 33 绿 8 红 |
| probe_char_selection_span | 选区跨段：真实拖拽端点、跨三段复制剪贴板形态+不塌负对照、跨卡复制、跨 MD 渲染块选区/复制、退格跨段删、跨段剪切 | 9 | 7 绿 2 红 |
| probe_char_kill_restore | 保存杀页恢复：普通段/标题改字落盘后 reload、MD 提交后 reload 呈渲染态、AL-5 未提交源码 reload | 9 | 8 绿 1 红 |
| probe_char_card_guard | 卡块冻结护栏：六类卡块+分隔线呈现普查、非编辑态点文本只选中不开表、图文/图库菜单编辑入态→点卡外退态、音乐菜单构成、Esc 关菜单 | 18 | 18 绿 |

合计 104 断言，89 绿 15 红（五支整批复跑一轮，红绿逐条一致）；红项全部定性为真缺陷或已知
暴露面（下节），无量法红残留。below-mid 六用例
（probe_gap_below）另在同一 dist 实跑 **6/6 全绿**，但
**未入闸**（run_all/run_scenarios 均未引用），建议协调者
收口时把 probe_gap_below、probe_md_todo_toggle 与本线
五支一并纳入 run_all 专用探针名单——特征集全绿门禁的
「全绿」须以红项修复或登记豁免为前提（见下节分级）。

## 四、红项定性（逐条）

### P0 两件（归线 C，待修复后转绿）

1. **P0-1 `/code` 光标落围栏内首字碎围栏**（slash_items
   红 1）：点选 codeBlock 后源码 ` ```\n\n``` ` 形态正确，
   但光标锚在闭围栏文本节点 offset 1（range 全偏移读数
   为 4，掩盖了锚点真相）；打 `let z = 9;` 后源码成
   ` ```\n\n`let z = 9;`` `，围栏碎、空行提交永不成立。
   与 audit_md_interaction_chain_20261207 P0-1 同现象
   （审计称开围栏，实测锚点在闭围栏，坏法同族）。
2. **P0-2 输入 `---` 段被清空**（transitions 绿）：
   现行生产构建（戳 a878793d7b）**未复现**——空段打字
   `---` 即产出 divider wrap + hr，邻段不丢；单段篇、
   篇中、斜杠 divider 回车提交三路皆然。审计构建为
   f900a221d2，疑 below-mid 批已顺带修复或构建差异。
   断言保留作护栏，线 C 可据此核销或复核。

### 新发现真缺陷（本线实测，建议登记分级）

3. **mdsrc 打字跳焦**（transitions 红 1，严重）：源码
   编辑态内打字，首字落本块后光标跳到文档中下一个 MD
   渲染块（普通段分隔不阻断），后续击键被吞/落他块；
   连打 `xyz` 只落 `x`。bistate 夹具同复现（MB-C 靠
   斜杠面板锚定绕过，故既有探针未暴露）。后果：任何含
   ≥2 个 MD 块的文档，改第一个 MD 块源码即跳焦。
4. **斜杠空骨架首字吞尾随空格**（slash_items 红 5）：
   heading1/2/3、quote、todo 选入后骨架形态与落点正确
   （`# ` 光标 offset 2），首字却替换尾随空格：
   `# `+题 → `#题`，回车不分类、不成型。bulletList/
   numberList/callout（骨架带占位正文）不受影响。
   与 P0-1 同族（落点/pending caret 偏移映射）。
5. **mathBlock 续打落围栏外**（slash_items 红 1）：
   `$$\n\n$$` 形态正确，续打 `x^2` 落闭合 `$$` 之后成
   `$$\n\n$x^2$`。与 P0-1 同族。
6. **link 提交落邻段**（slash_items 红 1）：宿段打 `/`
   选 link、填 URL 提交，链接 markdown 落到**前一段**
   开头（`[链接文字](url)标签段`），宿段仍空、斜杠令牌
   已剥。隔离单篇复现，非序列污染。
7. **AL-3 代码空行回车不提交**（transitions 红 1）：
   非空行回车续行正确；续出的空行上再回车不提交，反而
   再插入空行（源码空行累积）。续行后光标锚点为 DIV，
   疑 mdCaretLine 行判定读到闭围栏行。
8. **AL-4 空项提交残留空项**（transitions 红 2）：
   无序/有序空项回车能提交回渲染，但空项未删，渲染面
   残留 `- ` / `3. ` 字面项；待办同路干净。续项骨架
   尾随 NBSP（`- \u00a0`）疑与空项判定/删行索引有关。
9. **跨 MD 渲染块复制丢标题文本**（selection_span 红 2）：
   选区跨过 `.md-hit` 渲染块时，选文与剪贴板静默丢弃
   渲染块文本（`文字\n后段`，标题段消失），无任何提示。

### 已知暴露面（设计登记内）

10. **AL-5 未提交源码杀页丢失**（kill_restore 红 1）：
    编辑态改字不回车、等 2.5s 后 reload，改字丢失、回
    旧渲染态。plan_web_md_bistate_core §2.2 已登记此
    落盘口径后果（落盘点 = 提交/离页/后续 op）；断言按
    「内容不丢」期望钉住，是否改口径归主线裁量。

### 观察项（未设红断言）

- 标题 kind 编辑态 Shift+Enter 现行无动作（引用 kind
  软换行正常）；计划表「Shift+Enter 恒软换行」与现行
  单行标题行为不一致，登记待裁量。
- 斜杠 image/gallery 选入只产出空 wrap 块 + 尾随段，
  不触发系统选图（点 wrap 才选图）；musicCard 呈粘贴
  链接输入态。均为现行形态，护栏已锁。
- 列表组跨型合并：连续的无序/待办/有序源段合并为同一
  渲染组与同一编辑段（夹具须以普通段分隔）。

## 五、覆盖矩阵

| 行为面 | 现有探针 | 新探针 | 状态 |
|---|---|---|---|
| MD 渲染/编辑呈现、套用 | md_bistate、md_todo_toggle | — | 覆盖（todo_toggle 未入闸） |
| MD 回车提交/AL-3/AL-4/AL-5/单槽/脱骨架 | —（bistate 明示不在面内） | char_md_transitions | 覆盖，4 红登记 |
| 斜杠面板锚定/触发抑制 | slash_anchor、bridge_input D-1 | — | 覆盖 |
| 斜杠 25 项产出形态 | smoke w2 仅 todo | char_slash_items | 覆盖，8 红登记 |
| below-mid 落点六用例 | gap_below（未入闸） | —（实跑 6/6 绿） | 覆盖待入闸 |
| 画布落焦/触摸主路 | canvas_focus | — | 覆盖 |
| 跨段选区 replace/删/粘贴 | run_host、bridge_input、slash_anchor K5 | — | 覆盖 |
| 跨段复制/剪切剪贴板、跨渲染块选区 | — | char_selection_span | 覆盖，2 红登记 |
| 拖拽拾起/排序 | drag_pickup、drag_sort | — | 覆盖 |
| 卡块菜单/编辑门禁/换图 | card_menu、drag_pickup | char_card_guard（轻量护栏） | 覆盖全绿 |
| 保存落盘/杀 Worker | bridge_kill、drag_sort 重开、smoke w2 reload | char_kill_restore（会话面） | 覆盖，1 红登记 |
| 组字/撤销/方向键/智能前缀 | bridge_input、undo_granularity、shortcuts | —（`---` 一项在 transitions） | 覆盖 |

仍剩缺口（本线未补，建议后续）：

- IME 组字中的双态进出与斜杠触发（Chromium 合成组字
  口径有限，真机终判面）。
- 双栏（columns）形态下双态进出与斜杠产出（slash_anchor
  只锁锚定）。
- 长文档性能面特征（开篇/输入/保存耗时归线 A 基线表）。
- iOS 端同面特征（本线只 Web；双端卡块冻结护栏的 iOS
  对应面未钉）。

## 六、复跑方式

```bash
python3 tools/serve_headers.py ~/workspace/Moment/rust/apps/web/dist 8096 &
node tests/probe_char_md_transitions.mjs http://localhost:8096/
node tests/probe_char_slash_items.mjs    http://localhost:8096/
node tests/probe_char_selection_span.mjs http://localhost:8096/
node tests/probe_char_kill_restore.mjs   http://localhost:8096/
node tests/probe_char_card_guard.mjs     http://localhost:8096/
node tests/probe_gap_below.mjs           http://localhost:8096/
```

前置：`playwright-core` 可解析、Chromium headless shell
在探针写死路径（或 `CHROME` 环境变量覆盖，transitions/
slash/selection/kill/card 五支均支持）。

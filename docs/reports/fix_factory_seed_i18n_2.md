# 工厂种子文走键第二批（fix/factory-seed-i18n-2）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


基线 `fix/seed-placeholder-i18n`（46b8c3ac，叠第一批），分支 `fix/factory-seed-i18n-2`，本线只到分支收官、不出包，随 0.9.97 按序合流（i18n 线 → 种子第一批 → 本批）。来源：第一批附记列账的 Web ops.rs 同类工厂字面量两处（callout「提示内容」、列表项「列表项」）；用户 2026-12-01 15:52 裁定**同类两处也双端走键**，并按任务书先做双端工厂写入点普查、同类全集一并纳入。

## 门一 · 普查定形（源码证据）

**普查面**：原生 `MomentEditorModel.swift` 斜杠 apply 全 case + 行内命令/链接提交路径；Web `ops.rs` 工厂函数全集（apply_type / apply_true_block_form / op_insert_media_placeholder / op_convert）+ 桥内 `editor.js` 的 applyInline / __mnApplyLink（Web 行内命令的实际执行面在 JS 桥内）。

**纳入清单（「工厂写入字面量默认值」同类全集，共 4 串）**：

| # | 串（zh-CN） | 写入点 | 写入形态与消费链 |
|---|---|---|---|
| 1 | 提示内容 | 仅 Web：ops.rs `apply_true_block_form` callout 臂，空正文时 `text_node("提示内容")` | 斜杠/MD 转换把空段落转 callout 时的种子正文；落盘即文档内容，卡面直显、可编辑可导出 |
| 2 | 列表项 | 仅 Web：ops.rs `apply_true_block_form` 列表臂，空正文时首项 `text_node("列表项")` | 同上，空段落转无序/有序列表时的种子项 |
| 3 | 文字 | 双端：原生 `applyInlineSlash` 无选区分支（run `["text": "文字", act: true]`；highlight 形为字面 `==文字==`）；Web editor.js `applyInline` 无选区分支（`node.textContent = '文字'`，两处） | 行内命令（粗/斜/删/代码/高亮）无选区时的占位文，插入即带标记落盘、光标落其后 |
| 4 | 链接文字 | 双端：原生 `applyLink` 无选区分支字面 `"[链接文字](url)"`；Web editor.js `__mnApplyLink` 无选区分支 `'[链接文字](' + url + ')'` | 链接表单无选区提交时插入的字面 MD 链接文本，落盘即文档内容 |

**原生侧 callout/列表无同写点（普查定形，不强求双端同形）**：原生斜杠转 callout 走 `convert("callout")`、以当前 runs 重组 children——空即空，不写种子；转列表逐行拆项、行集为空时建 children 为空的列表项，同样不写种子。故第 1/2 串仅 Web 落码，原生行为逐字不变（两端此处的既有形态差异是原版口径，不在本批裁定面）。

**类外列账（普查见到、明确不碰）**：

- `$x$` / `$$` 围栏（mathInline/mathBlock 占位）：数学语法形态、非语言文案，语言无关。
- 双端演示/指南种子备忘整篇（原生 MomentLibrary、Web main.rs demo 集）：整篇用户内容类，i18n 普查已裁豁免。
- 「无标题」哨兵（MomentLibrary / Web 数据层同口径）：数据层哨兵值、非工厂默认文，已有 editor.untitled 提交时解析先例管辖其呈现面。
- Diag 记行 / failNote / 场景 summary：Diag 域不本地化（立项口径）。
- 天气城市名映射表（双端）：提供方英文名 → 中文回退表，已裁豁免类。
- Web blocks.rs / export.rs / list.rs 的 aria-label 与导出回退名：呈现/导出面、非工厂写入文档，不属本类（i18n 普查已分别列账）。
- musicCard `status: "input"`、callout `callout_type: "note"`：结构状态标记、非展示文案。

**可复用键普查**：五语包（各 518 键）按值全搜四串及各语等价文案——无等价键（`callout.tip` =「提示」是 callout 类型名、语义不同；「列表项」仅出现在 slash 子说明句中）。结论：新增 4 键，518 → 522。

**形态定形（与第一批同口径）**：四串均为**写入时经语言包解析落盘**——写入起即文档内容（可编辑/导出/检索），渲染期解析不取（理由同第一批：误换用户真打同串、渲染/导出/搜索语义分裂）。落盘仍纯文本、双端文档形态不变；存量文档已落盘字面量是用户内容，不迁移不改写。

- Web JS 桥写点（第 3/4 串的 Web 侧）定形：editor.js 是 `include_str!` 静态装载、无从查语言包，且 `applyInline` 有两条调用路径（Rust 驱动的 `__mnInline` 与桥内回车直调）。定形为**装载时注入**：bridge_wire 在编辑器挂载的同一 eval 串头部，先以当前语言解析 `editor.inline_seed` / `editor.link_seed` 置 `window.__mnSeedInline/__mnSeedLink`，桥内两路共用；语言在设置页切换、编辑器重挂载时按新语言重注。桥清理函数同步置 null 两全局（与既有 __mn* 入口同例）。

## 门二 · 落码

**新增键（五语齐补，置于各包 editor 段）**：

| 键 | zh-CN | zh-TW | en-US | ja-JP | ko-KR |
|---|---|---|---|---|---|
| `editor.callout_seed` | 提示内容 | 提示內容 | Tip content | ヒントの内容 | 팁 내용 |
| `editor.list_seed` | 列表项 | 清單項 | List item | リスト項目 | 목록 항목 |
| `editor.inline_seed` | 文字 | 文字 | Text | テキスト | 텍스트 |
| `editor.link_seed` | 链接文字 | 連結文字 | Link text | リンクテキスト | 링크 텍스트 |

译文按现行包风格拟（zh-TW 列表作清單、与 `slash.bullet_list`「無序清單」同式；en「Tip」承 `callout.tip`；ja 種子文用 テキスト、与 `media.imgtext_seed` 同式；ko 用 목록/텍스트、与包内既有同式）。**en/ja/ko 译文待用户抽核**。五语既有文案零改动。

**写入点改键**（解析点单一、与既有 i18n 机制同路）：

- Web ops.rs：callout 臂改 `crate::i18n::t("editor.callout_seed")`、列表臂改 `crate::i18n::t("editor.list_seed")`，各补走键注记；函数头注记同步改述（去字面量、指键名）。
- Web editor.js：`applyInline` 两处 `node.textContent` 改读 `window.__mnSeedInline`；`__mnApplyLink` 字面链接改以 `window.__mnSeedLink` 拼装；清理函数补两全局置 null。
- Web bridge_wire.rs：桥装载 eval 串头部注入两颗种子（`crate::i18n::t` 解析后 JSON 序列化），附定形注记。
- 原生 MomentEditorModel.swift：highlight 占位改 `"==\(Lang.t("editor.inline_seed"))=="`、通用行内占位改 `Lang.t("editor.inline_seed")`（两处落点偏移由写死 6/2 改为按解析串实际长度计，zh-CN 下逐值不变、他语言下光标仍落占位之后）；链接字面改 `"[\(Lang.t("editor.link_seed"))](…)"`（落点本就按 literal.count 计、不变）。三处各补走键注记，applyLink 头注改述。

**伴生根治（i18n.rs `t()` runtime 守）**：本批首次把 `i18n::t` 放上主机单测路径——`apply_true_block_form` 的既有单测在无 Dioxus runtime 环境调用 `t()`，其首行读 GlobalSignal PACK 经 `Runtime::current()` 直接 panic（2 测实红）。根治在单点：`t()` 先以 `Runtime::try_current()` 判 runtime 在场，在场行为逐字不变；不在场即无已应用语言包、直接走内嵌 zh-CN 保底（与在场回退链同序）。不在消费方（ops.rs/测试）打补丁的理由：`t()` 是全仓文案单点，任何 runtime 外调用方（单测、无头导出）同病，守立单点后全灭。改后该组 6 测全过、moment-web 全量 118 测全过。

**7c 豁免登记**：`editor.inline_seed` 的 zh-TW 值「文字」与 zh-CN 繁简同形（TW 用法成立），深检 7c 亮警告；按既有棘轮机制登记 `zh-TW:editor.inline_seed` 入 `scripts/i18n_7c_exemptions.txt`（字典序在位），登记后深检同值集与实算集对齐、警告消除。

行为等价：四串的出现时机（转换/命令触发即写）、消失方式（用户编辑改写）、焦点落点逐项不变；仅文案来源由字面量改为语言包、按写入时语言解析——修复的正是「恒中文」缺陷本身。

## 门三 · 断言

- **verify 新组 [200] FS200**（[199] 后顺位，结构与 SP199 同形）：FS200-1 ops.rs 生产面（首个 `#[cfg(test)]` 之前）两串引号字面量零残留 + 两写入点经键在位（测试段的期望值断言以 zh-CN 解析值为准、不在锁面）；FS200-2 editor.js 字面量零残留 + bridge_wire 经键注入在位；FS200-3 原生写形零残留（带引号 run 字面量与链接字面文本口径，注释中概念性提及不在锁面）+ 两写入点经键在位；FS200-4 四新键五包齐备（非空、zh-CN 逐字守恒）。抽段 harness 以 verify 内文逐字同源实跑：[199] 两锁 + FS200 四锁全绿。
- **负对照**（/tmp 镜像树变异实跑，逐变异恢复）：ops.rs 复原 `"提示内容"` → 仅 FS200-1 红；ko-KR 删 `editor.list_seed` → 仅 FS200-4 红；editor.js 复原 `'文字'` → 仅 FS200-2 红；MomentEditorModel 复原 `[链接文字]` → 仅 FS200-3 红。四组各恰红目标锁。
- **[198] 口径覆盖自查**（独立脚本同口径）：五包键集等集 522、逐值非空、无 value==key 残留、Swift 全域引用 ⊆ 包、Web rs 引用（含转义形态）⊆ 包——全过。
- **深检实跑**：`scripts/i18n_deep_check.py rust/apps/web .` 退出 0——占位符跨包齐平、僵尸键扫描 522 键全有引用（原生字面引用 336 → 338，恰 +2 为 editor.inline_seed / editor.link_seed；另两键由 Web 侧引用认领）、7c 同值集与豁免登记对齐（zh-TW 79 键全登记）。

## 门四 · 自检与收官

- **真类型检**：改动 Swift 文件 `MomentEditorModel.swift` 以 build-app2.sh 其 primary 编译块（脚本行 3868–3935）原参数在本机 ~/ios-native 工具链真编译，exit 0、零 error、editormodel.o 产出在位。
- **Web**：`cargo +1.99.0 check -p moment-web` 通过（27 warnings 与第一批基线同、为既有）；`cargo +1.99.0 test -p moment-web` 全量 118 测全过。本批 rs hunk 与 rustfmt 既有 diff 清单无交集（两文件存量 diff 为整块缩进风格面、非本批引入，未顺手重排）。
- **JS 语法**：`node --check editor.js` 通过。
- **边界核对**：未碰 web-safearea 在途线的 styles/tests 文件；本批 Web 改动面为 ops.rs / editor.js / bridge_wire.rs / i18n.rs，与该线（styles/base.css、tests 探针）无交叠。
- 改动面：lang 五包各 +4 键、MomentEditorModel.swift、ops.rs、editor.js、bridge_wire.rs、i18n.rs、scripts/i18n_7c_exemptions.txt（+1 登记）、verify_ios.sh [200]、本报告。随 0.9.97 第三序合流；语言表为追加型改动，冲突时以键并集解（522 = 518 + 本批 4）。

## 0.9.97 装机/Web 复判清单

1. Web：韩语（或英语）语言下空段落斜杠转 callout / 列表，种子文为该语言包文案（不再恒中文）；行内命令无选区应用粗体等，插入占位为该语言文案；链接表单无选区提交，链接文本为该语言文案。
2. 原生：同语言下行内命令无选区占位、链接无选区文本同值跟随；光标落占位之后（他语言长度下复核）。
3. 存量文档（旧中文字面量种子未改写者）双端打开呈现逐字不变、无迁移痕迹；两端 ZIP 互导后文档逐字不变。
4. [200] 随 tree 冒烟全量过门；Web 侧 verify_rustweb（含深检第 7 节）全绿。

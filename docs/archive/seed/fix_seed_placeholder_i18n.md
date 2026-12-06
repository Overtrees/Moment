# 图文卡种子占位文双端同改走键（fix/seed-placeholder-i18n）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


基线 main `b6bdf1b6`（0.9.96），分支 `fix/seed-placeholder-i18n`，本线只到分支收官、不出包，随 0.9.97 在 fix/i18n-live-refresh（fdf87782）之后合流。来源：fix/i18n-live-refresh 键值普查列账的唯一待裁项——图文卡种子占位文「点击输入文字」/「点击输入说明文字」双端硬编码且落进文档数据；用户 2026-12-01 15:44 裁定**双端同改走键**。

## 门一 · 通读定形（源码证据）

**写入点（双端各一，均为斜杠建卡/转型的工厂点）**：

- 原生 `MomentEditorModel.swift` 斜杠 apply 的 `case "imgTextCard", "imageTextRow"`：`let ph = act == "imgTextCard" ? "点击输入文字" : "点击输入说明文字"`，随即 `b.node = ["id":…, "type": act, "text": ph]`、`b.text = ph`、`scheduleSave()` 落盘。代码自注「占位文案落数据（原版口径）」。
- Web `rust/apps/web/src/editor/ops.rs` 的 `apply_type`（斜杠 apply 与 op_convert 转型共用单点）：`n.children = Some(vec![text_node("点击输入文字")])` / `text_node("点击输入说明文字")`，并置 `attrs.fileId=""`。注记为原版工厂口径（斜杠审计 S6：正文被固定占位文替换、不保留用户原文）。

**消费链（两端同构，全为逐字呈现）**：原生 `ImgTextBlockView.textLabel` 直显 `block.text`（空时才回退键 `sheet.view_full`），点按开 TextEditor 弹层（draft = block.text、保存回写 node["text"]）；Web `blocks.rs` 的 `img_text_of`（caption 优先、否则 plain_text）直显，点按开 TextSheet 编辑；Web 导出 HTML/MD（export.rs）以 plain_text 逐字输出；搜索索引同以存量文本为准。即：该串自写入起即是**可编辑、可导出、可检索的文档内容**，不是渲染层占位符。

**可复用键普查**：五语包（各 516 键）按值全搜「点击输入」及各语等价文案——无任何既有键与之等价。最近的 `sheet.placeholder`（「输入图片说明文字…」）是图片说明弹层的输入框占位，面与语义均不同，不复用。结论：新增 2 键，516 → 518。

**形态结论：写入时经语言包解析（非渲染期解析）**，依据：

1. **同仓先例**：落进数据的工厂串在本仓的既定走键形态就是写入时解析——原生标题回退在提交时写 `Lang.t("editor.untitled")` 的解析结果落盘（MomentEditorView.swift），本改与之同式。
2. **渲染期解析须以「存量文本恰等于种子串」为判据**，会把用户真打出的同串内容在切语言时误换呈现，且渲染/导出/搜索三面语义分裂（渲染换、导出不换），无先例、脆弱。
3. 写入时解析后落盘仍为纯文本：**双端文档形态逐字不变**（ZIP 互导、格式校验无感），种子在建卡时的当前语言下呈现——修复的正是「恒中文」这一缺陷本身（韩语用户建卡得韩文种子）。写入后它与一切用户内容同地位，用户改写后即普通文本。
4. **存量文档已落盘的字面量是用户内容，不迁移、不改写**（含旧种子未改写者，呈现逐字不变）。

## 门二 · 落码

**新增键（五语齐补，置于各包 media 段）**：

| 键 | zh-CN | zh-TW | en-US | ja-JP | ko-KR |
|---|---|---|---|---|---|
| `media.imgtext_seed` | 点击输入文字 | 點擊輸入文字 | Tap to enter text | タップしてテキストを入力 | 눌러서 텍스트 입력 |
| `media.imgtext_row_seed` | 点击输入说明文字 | 點擊輸入說明文字 | Tap to enter a description | タップして説明文を入力 | 눌러서 설명 입력 |

译文按现行包风格拟（en 用 Tap to… 与 `media.add_image`「Tap to add image」同式；ja 用 タップして…；ko 用 눌러서… 与 `media.open`「눌러서 열기」同式；zh-TW 为繁体对应形）。**en/ja/ko 译文待用户抽核**。五语既有文案零改动。

**双端写入点改键**（解析点单一、与既有 i18n 机制同路）：

- 原生：`Lang.t("media.imgtext_seed")` / `Lang.t("media.imgtext_row_seed")`，原位注释补走键沿革（落盘仍纯文本、存量不迁移）。
- Web：`crate::i18n::t("media.imgtext_seed")` / `crate::i18n::t("media.imgtext_row_seed")`，同补注记；本文件其余 `i18n::t` 用法同式。

行为等价：占位文案的出现时机（斜杠建卡/转型即写）、消失方式（用户在文本弹层改写）、样式、焦点落尾随空段等逐项不变；仅文案来源由字面量改为语言包、按建卡时语言解析。

## 门三 · 断言

- **verify 新组 [199] SP199**（`verify_ios.sh` 尾部，[197]/[198] 为先行合流的 i18n 线占用、本组顺延）：SP199-1/2 字面量双端落码文件零残留 + 双端写入点经键解析在位；SP199-3 两新键五包齐备（非空、zh-CN 逐字守恒）。抽段 harness 以 verify 内文逐字同源实跑全绿。
- **负对照**（/tmp 镜像树变异实跑）：原生文件复原一处字面量 → SP199-1/2 恰红；ko 包删 `media.imgtext_seed` → SP199-3 恰红。双变异均只红目标锁。
- **[198] 口径覆盖自查**（独立脚本同口径）：五包键集等集 518、逐值非空、无 value==key 残留、Swift 全域引用 ⊆ 包、Web rs 引用（含转义形态）⊆ 包——全过。
- **深检实跑**：`scripts/i18n_deep_check.py rust/apps/web .` 退出 0——占位符跨包齐平、僵尸键扫描 518 键全有引用（原生字面引用 334 → 336，恰 +2 为本批两键）、7c 疑似漏译全为已登记豁免。

## 门四 · 自检与收官

- **真类型检**：改动 Swift 文件 `MomentEditorModel.swift` 以 build-app2.sh 其 primary 编译块原参数（本机 ~/ios-native 工具链）真编译，exit 0、零 error。
- **Web**：`cargo +1.99.0 check -p moment-web` 通过（仅既有 27 warnings、与本改无关）；本改 hunk 经 rustfmt 口径对齐（改后 fmt --check 无本批 diff）。
- **边界核对**：未碰 Moment-web-safearea 在途线的 styles/tests 文件；ops.rs 与该线无交叠改动迹象（其改动面为 styles/base.css 与 tests 探针）。
- 改动面：lang 五包各 +2 键、MomentEditorModel.swift、ops.rs、verify_ios.sh [199]、本报告。随 0.9.97 在 i18n 线之后合流；语言表为追加型改动，冲突时以键并集解（518 = 516 + 本批 2）。

## 0.9.97 装机复判清单

1. 原生：韩语（或英语）语言下斜杠建图文卡/图文行，种子文案为该语言包文案（不再恒中文）；切回中文新建卡为中文种子。
2. Web：同语言下斜杠建卡，种子文案与原生同语言同值；两端 ZIP 互导后文档逐字不变。
3. 存量文档（旧中文种子未改写者）打开呈现逐字不变、无迁移痕迹。
4. `settings_surface_roundtrip` 等既有场景无回潮（[199] 随 tree 冒烟全量过门）。

## 附记（本线范围外、仅列账）

Web ops.rs 尚有同类工厂字面量两处：callout 的「提示内容」、列表项的「列表项」——不在本次裁定面（i18n 普查待裁项仅图文卡两串），未动；如需同式走键另行立项。

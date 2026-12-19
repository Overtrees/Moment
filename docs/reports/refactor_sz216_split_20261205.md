# SZ216 体量锁拆分报告（fix_sz216_split_20261205）

> 状态：证据层历史记录（拆分账）· 适用端 iOS 原生 · 最近核对 2026-12-05
> 结论状态：历史证据

## 一、缘起与口径

122 组版前清障：`MomentEditorModel.swift`（1009 行）与 `MomentEditorModelSlash.swift`（1093 行）超 [216] 单文件 1000 行上限（双态 forge 落码时未拆分所致），静态段 SZ216-1 红。本线按作用分类拆为独立文件，**行为等价、零逻辑改动**：只搬移声明、保访问级与调用面不变。基点 `fix/run-present-residuals-20261205 @ 255757cf`，落码分支 `fix/sz216-split-20261205`。

拆分边界的定法（通读后定）：两文件的 verify 钉文件令牌与私有调用网先行普查——

- Slash 面：`applyInlineSlash` 被 HT245-12/TH227 钉于原文件、`headingEnter` 被 RD250-1 钉于原文件；执行簇私有调用网（executeSlash→applyInlineSlash/forgeMd/promoteListItem、forgeMd→stripMdLineRuns/mdTaskChecks）跨文件搬移必破 `private` 访问级。故只搬**内部（internal）函数组**：触发检测面四件，其调用方本就跨文件、被查面走 EMODELALL 族合读面，零钉文件冲突、零访问级变更。
- Model 面：CREATE 计时方法组除 ML218-1 一腿钉 `noteFirstBlockVisible` 于核心文件外余皆走 EMODELALL；整组搬移 + 该腿改指新文件（改指沿革注记入锁旁，锁内容不变）。计时戳为存储属性、不可入 extension，留核心文件。

## 二、拆分映射表

### MomentEditorModel.swift（1009 → 871）→ 新文件 MomentEditorModelTrace.swift（148）

CREATE 计时面（extension EditorModel）：

| 符号 | 访问级 | 备注 |
|---|---|---|
| traceMs | private（不变） | 仅组内消费、随组同迁 |
| noteCreateDest / recordCreateClaim / noteFirstBlockVisible / noteCreateKb / noteBodyPass / markCreateAppear / logCreateFocusTiming / logCreateSettle | internal（不变） | 调用方（EditorView/块行/转场宿主）跨文件消费如旧 |

### MomentEditorModelSlash.swift（1093 → 891）→ 新文件 MomentEditorModelSlashDetect.swift（212）

斜杠触发检测面（extension EditorModel）：

| 符号 | 访问级 | 备注 |
|---|---|---|
| updateSlash | internal（不变） | 触发跟随（token 判读/URL 抑制/行锚写入） |
| openSlashBrowse | internal（不变） | 入口③浏览开面板 |
| liveTextSelection | internal（不变） | 活选区现取（游程/单块两路换算） |
| trailingParagraph | internal（不变） | 尾随空段（Blocks/Cards/Md 族跨文件消费如旧） |

搬移文本经机器提取逐字迁入，删除账与提取块逐行对账一致（Model −138 行、Slash −202 行，含每段一空行收尾整理）。

## 三、接线与登记（随拆同批）

- **构建接线**：两新文件登记入 build-app2.d 全 9 分段每遍输入列（紧随源文件后，逐文件登记数 195 与全仓同值）；08 分段各增一自有 primary 遍（`editormodel_trace.o` / `editormodel_slashdetect.o`，遍块自源文件遍复制、仅换 primary 与产出名）；10-tail 主链接行增两 .o。总遍数 197 → 199。
- **合读面**：verify_ios.sh 的 EMODELALL 族拼接增两册（核心后 Trace、斜杠后 SlashDetect），拆分图序注释同步。
- **诊断登记**：MomentDiagCoverage 编辑模块 files 增两册（模块 Diag 字面量集不变——搬移方法自带其 CREATE/SLASH 记行字面）。
- **计数锁改判（R51 同批、实测据实）**：逐文件基数 195 → 197（41 处文件计数锁：40 处 shell `grep -c … = 195` + GH219-1 python count）；MS218-8 总遍数 197 → 199（沿革注记入 [240] 锁旁）；TS95-7 与 SR-5 两处 `!= 195` 同步 197（沿革注记各入锁旁）；GS112-2 含于 41 处内。
- **改指**：ML218-1 的 `noteFirstBlockVisible` 腿自 MomentEditorModel.swift 改指 MomentEditorModelTrace.swift（戳字段腿仍指核心文件），改指沿革注记入锁旁、锁内容不变。

## 四、验证账

- **primary 真编译**：拆分涉及四文件以 build-app2 同款参数（接线后真实遍命令逐字执行）逐个 primary 编译——MomentEditorModel / MomentEditorModelTrace / MomentEditorModelSlash / MomentEditorModelSlashDetect 四遍全 exit 0、error 零、四 .o 全产出。
- **静态段**：`verify_ios_static.sh` 红集与基点逐项对照——基点 {AX218, FR191-1, RA190-5, SZ216} → 拆后 {AX218, FR191-1, RA190-5}，SZ216-1/2/3 全绿、零新红（首轮曾出 TS95/SR-5 两红，为同种计数锁漏改、已同批改判后复跑消清）；✓ 1083 → 1084。
- **定义单点**：13 个搬移符号逐个 grep 全仓，定义恰一处且全在新文件；源文件零残留。
- **行数账**：MomentEditorModel.swift 871、MomentEditorModelSlash.swift 891、MomentEditorModelTrace.swift 148、MomentEditorModelSlashDetect.swift 212——全 ≤1000。

## 五、四维与未竟面

纯搬移无数据面改动：实时/准确/完整/可靠四维不涉（行为等价由零逻辑改动 + 四遍真编译 + 静态段全面对账守）。全量 verify 与冒烟归 122 合流树合并跑（验证合并跑口径），本线不抢跑。

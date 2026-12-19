# 混排扩大根治 F1：iOS 数据丢失三项（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/mix-expand-f1`，基线 `fix/ios-mix-head-bold` `6ddb3a79`，不合 main。卡块冻结未碰，表格维持块级。

## 三项根治

1. **highlight 回读丢失**：物化/斜杠落 runs `highlight:true`，但 `Marks.runs(from:)` 不读高亮、下次打字同步即丢；`runsEqual` 键集缺 highlight/wiki/sup/sub，只改高亮误判未改不落盘。根治：专用属性键 `momentRunMarks`（值=标记名集，仿 momentInlineMark 同法分键，避开 code/strike 底色同键冲突）由 `Marks.attributed` 打标、`runs(from:)` 回读（highlight/wiki/sup/sub 四无可逆通道标记同路，wiki 在位不凭虚线误增 underline）；`runsEqual` 补键全集；`repaintHighlightTint` want 集并入 runs 高亮段（旧对账无 == 恒清其底、活存储打字即消失），清底改区间差。种子选中打字替换经 typingAttributes 采样（runs→attributed 重建）同路继承高亮。
2. **导出 HTML 原子门缺失**：`ExportMdTree.isMdSource` 只判 mdClassify，含原子+字面 MD 段走 MD 树、原子正文丢只剩 U+FFFC。根治：判据单点 `BlockState.hasAtomRun`（任意 _atom，Web has_inline_atom 同口径，真+不透明原子同门），mdKind 预览门与 isMdSource 共用，含原子恒 innerHtml 原子真面；HTML/PDF 独占公式 displayTex 同门防吞原子。PDF 附带同批根治：`attributedWithMathSplit` 旧形含 $ 整段 plain 重建（原子面压纯文本、runs 标记全丢）改逐 run 重建（原子/mathTex/code run 直通保面、文本 run 内切公式）；`cutHighlight` 扩字面标记剥定界涂装（**/* /~~/` 经 inlineMarkSpans 单点文法递归剥落 runs 标记，code 内文不剥不递归、$ / == 在 code run 不切），各 PDF 文本臂共用。
3. **callout 头行正文被物化吞**：`materializeMixSegment` callout 组只收续行，头行 `> [!TIP] 正文` 丢失（种子 mx7/st8 此形态）。core 核实：MD 头行尾巴为自定义标题，但 callout 节点无标题字段（calloutTitle 只回变体默认、Attrs 无 title 位），不入 attrs 冒充——头行正文入 body 首行保真（折叠符 +/- 同 core 剥，续行随后）。同查：numberList 起始号有 attrs.start 字段（core Attrs.start/atomStart/atomWithBody 同读法），物化起始号 >1 入 attrs 保真；围栏语言 codeBlock 节点无 lang 字段（core Attrs 无此位），登记不入原子、只保正文。

## 登记项

- 围栏语言（```swift）物化升 codeBlock 原子后语言丢失：无字段可入，待 core 模型加 lang 位后同批补（代码处登记注释）。
- Web 同病未修（本线 iOS 范围）：ops.rs 物化 callout 组同样只收续行丢头行正文、numberList 起始号恒传 1，待 Web 线同口径根治。
- core Node 模型无 highlight/sup/sub/wiki 字段（文本标记只 bold/italic/underline/strikethrough/code），highlight 键靠 iOS JSON 与 export_md Value 读面承载；跨端往返保真待 core 定形。

## 验证

- iOS 静态门禁 `verify_ios_static.sh` 与 `verify_docs.sh` 本地跑（结果见提交汇报）；新增 MIXHEAD-7..12 锁（highlight 回读键/runsEqual 全集/导出原子门/PDF 逐 run 剥定界/callout 头行/起始号与 lang 登记），MIX-1 改判 hasAtomRun 单点；负对照基线旧代码 MIXHEAD-7..12 全红。
- 未验：Swift 编译/模拟器真路径（Actions 严格 27.2 待合流整档测：原子段高亮打字同步与种子替换保高亮、含原子+字面 MD 段 HTML/PDF 导出原子面与字面标记涂装、mx7/st8 形态物化后 callout 正文、numberList 起始号面）、真机终判。

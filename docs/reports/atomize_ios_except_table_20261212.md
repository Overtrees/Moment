# 原子化混排 iOS 面（除表格外全型，2026-12-12）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

基线 main `716aadb2`，分支 `feat/atomize-ios-except-table`，
不合 main。卡块冻结未动，table 恒块级。core 提交
63c8487c 已 cherry-pick 入本支（705eefe2，零冲突），
节点形已按 core 定形对齐（divider 无内文、媒体说明
顶层 caption、imageTextRow children 正文、字面型
单行门、numbered start=1 不落键）。

## 逐型清单

型集单源 `BlockKind.inlineAtomTypes`（规范型 =
块级既有节点形）+ 别名读面（heading1/bulletList/
math_block 等兼容 core 可能 act 形，写面恒规范型）：

| 型 | 节点形 | 面 | 子编辑 |
|---|---|---|---|
| quote/callout/codeBlock | 既有 | 既有面不变 | 变体 chip（callout） |
| heading | attrs.level 1-3 | H 级标 + 级别字阶 26/21/18 | 级别 chip |
| todo | attrs.checked | 勾选框，勾选灰+删除线 | 勾选 chip |
| bulleted-list | list-item 子 | • 标记 | 正文 |
| numbered-list | attrs.start + list-item | N. 标记 | 起始号步进 |
| mathBlock | children tex | ∑ + tex 等宽 + 公式面底 | tex 等宽（允多行） |
| formula | children tex | ƒx + tex 等宽 | tex 等宽单行门 |
| divider | attrs.text 装饰 | 线—装饰—线，宽随装饰 | 装饰字（空=去装饰保留） |
| image | attrs fileId/url/caption | 图标 chip 型名+说明 | 说明（空保留） |
| gallery | attrs.items/caption | chip 型名·件数+说明 | 说明（空保留） |
| imageTextRow | text + attrs | chip 型名+说明 | 说明（空保留） |

负对照：table/imgTextCard/musicCard/link-card/
attachment/video/embedCard 不入集（块级/冻结/
不透明保真）；多行 codeBlock 不升格（内容门）。

## 机制

- 面随文宽：`InlineAtomFace` 逐型测量、封顶 320
  面内折行；缓存键含级别/勾选/起始号/件数。
- 热区随面收敛：点按矩形认附件实际帧、去 -2/-4
  扩边，面外空白落文本/空行不进子编辑。
- forge 分流（`atomSlashActs` 单源）：段内有他文/
  部分选区走原子，空段/整段选区回块级本体
  （forge/媒体块/formula 字面包裹）；列表项内
  bullet/number 整表换型优先。
- table 段中拆段保文本：前后段 runs 逐字保（原子
  身份随段）、中间插表格骨架段、选区文入表头。
- mdKind 含原子恒 none 门经 isInlineAtom 自动覆
  盖新集（逐型场景账）。
- 整选打字拦截（Web 戳 383abff617 生产域实测同
  查）：选区恰罩原子格时打字/组字首字/粘贴消费
  变更进子编辑（输入作草稿、取消恢复），不替换
  销毁；退格整删、回车拆段、罩原子+他文标准替
  换不拦。双协调器 shouldChange 共用单点。
- 斜杠触发消费守卫：零长 token 而落点前有词界
  / 时并入剥离，第二次插入尾随 / 不残留；词中
  / 不吞。
- 写回单点 `atomWithBody`：子编辑提交与占位合并
  回收共用，身份/媒体 items 等未编辑字段全保。
- 导出 HTML 逐型 `mn-atom-<型>` + CSS 同族；
  PDF 经 InlineAtomFace 通用面自动承接。
- 新文件 `MomentAtomKind.swift`（433 行）：全遍
  输入登记 + 自有 primary 遍 + 链接清单
  `atom_kind.o`（SZ216-2/3 绿）。

## 验证（分层）

- 本地 primary 真编译（构建同款参数）：AtomKind/
  SimNext（MOMENT_SIM_SCREENSHOTS）/MdFace/
  ViewPanels/ExportInlines 零 error。
- 定向锁：verify select 253 PASS、216 PASS；
  MIX-1..6 同段 python OK（select 不收 MIX 名）。
- Actions 严格 27.2（Xcode/SDK 27.2，iPhone
  18 Pro）：run 48939301876 success，atom-all +
  atom-all-b 两景。合成账全过：mdKindAllNone=1、
  slashAtom=1、tableSplitDelta=2 前后文保、
  todoEdit checked=1、tapIn edit=1/tapOut edit=0、
  enterSplitDelta=1、selType/selCompose/selPaste
  hit=1 进子编辑原子保留、selBackspace 整删占位
  零残留、slash2Browse/slash2Token trailingSlash=0。
  截图判读：A 景 quote/code/H1/H2 面在场（callout
  行因场景退格案已整删、heading3/todo/bullet 在
  键盘下折，前 run 48937146777 截图同面在场）；
  B 景 number/math/formula/divider/image/gallery/
  imageTextRow 七面全在场同行混排。截图
  ~/workspace/your_files/moment-atom-ios-sim27-{a,b}.png。
- 未验：真实触摸点按/组字邻接/真机终判（合成
  点按不冒充）；core 合入后型形对账、MD 扩展
  语法/导出压平归 core 线。

## core 对账

- `INLINE_ATOM_TYPES` 13 型与 iOS 型集逐型同集；
  scan_atom_md_at 新签名/InlineSeg::Atom attrs 头
  为 core 内部面，iOS 经 FFI 消费面无签名变更。
- divider 装饰子编辑按 core 定形退役（装饰维持
  块级），面仍兼容读存量 attrs.text 显示。

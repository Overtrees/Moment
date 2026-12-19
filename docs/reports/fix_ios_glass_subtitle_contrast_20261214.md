# iOS 玻璃胶囊/浮层副标题深色可读性（线 K，2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

用户真机图：编辑页标题玻璃胶囊副标题「18:05 · 共 117 字」深色下灰字几乎不可读，浅色没问题；「不止这处」扩大排查。

## 根因

浮动玻璃面（`glassControl`/`overlayCard`，系统玻璃压任意内容底）的副标题/次级文普遍消费实底次级色 `T.textSecondary`（浅 #68686D / 深 #98989D）。深色档 #98989D 在深底上对比约 5.1:1 本可读，但玻璃胶囊压中调备忘底（真机图胶囊面采样约 #798577）时对比仅约 1.35:1，近乎不可读；浅色玻璃面近白、#68686D 对比约 4.8:1，故浅色无感。玻璃药丸主标签已有专用令牌 `glassLabel`（深 #D1D1D6），副标题族无对应令牌、错借实底色是机制缺口。

## 统一根治

新增令牌单源 `T.glassSubtitle = dyn(0x68686D, 0xD8D8DE)`（MomentTokens）：

- 浅色与 `textSecondary` 同值，全部消费点浅色零变化（opacity 层级原样保留）。
- 深色提至 #D8D8DE：真机图同底对比 1.35→2.72:1，深玻璃底约 10.4:1，仍低于主标题白（同底 3.86:1）保层级、靠字号/字重分主次。
- 内容卡面（`glassCard` parity 面：首页卡面/设置卡）与实底（`contentCard`）次级文不走本令牌，负对照入断言。

## 审计清单（浮动玻璃面次级文，26 处消费）

| 面 | 次级文 | 处理 |
|---|---|---|
| 编辑页标题胶囊 | meta 行（时间·字数） | 换令牌 |
| 首页搜索胶囊（inline+键盘胶囊共用字段行） | 触发图标、清除图标、placeholder | 换令牌（placeholder 改 prompt 显式给色） |
| 斜杠面板 | 空态图标/无匹配/提示、分组头、行副文、快捷键丸 | 换令牌（opacity 保留） |
| 斜杠链接表单 | placeholder | prompt 给色 |
| 编辑菜单/卡菜单（menuItem） | 项副文、chevron | 换令牌 |
| 导出面板 | 选项 detail、PDF 尾注 | 换令牌 |
| 背景底表 | 说明文 | 换令牌 |
| 原子编辑面板 | 链接 placeholder | prompt 给色 |
| 备份弹窗（overlay） | 描述、冲突行 | 换令牌 |
| 备份历史类型徽章（glassControl 丸） | 徽章字 | 换令牌 |
| 回收定删确认 | 说明文 | 换令牌 |
| 首页多选浮条 | 已选计数 | 换令牌 |
| 代码语言 chip（块级+MD 预览） | 语言字 | 换令牌 |
| 音乐粘贴丸 | placeholder | 换令牌 |
| 键盘文本胶囊/选中工具栏 | 项字 textMain | 审计通过不改 |
| toast 族（失败/撤销/手势提示） | 主文 textMain | 审计通过不改 |
| 子页紧凑标题胶囊、头像、返回/更多钮 | textMain/无字 | 审计通过不改 |
| 首页卡面 meta、设置卡描述（glassCard 内容档） | glassLabel/textSecondary | parity 面不改（压页底深色对比充足） |
| 音乐兜底丸「预览不可用」（contentCard 实底） | textSecondary | 实底不改 |

## 验证

- 静态锁 GLASSSUB-1..5 入 verify_ios.d/11（令牌值/浅零回归/26 消费/内容面负对照/景登记），本体已单跑 OK。
- 模拟器景 `glass-subtitle-dark`/`glass-subtitle-light`：鼠尾草备忘底 #C9D6C0（深色压暗复刻真机中调底）+ 标题胶囊 meta + 斜杠面板副文同景，入整档 audit 判读。
- 未闭：整档静态/typecheck 靠合流 CI；模拟器截图与真机终判未报。导出 chevron `placeholderStrong`（装饰）与 BlockRow 链接输入 placeholder（内容面）登记不改。

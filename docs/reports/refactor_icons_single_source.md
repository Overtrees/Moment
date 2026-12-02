# 图标集单源批落地记录（refactor/icons-single-source）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


用户 2026-11-29 裁定：样式变量与图标集各独立成文件、做全局统一
环境，消费面全量引单源、不散落字面量。样式变量单源已由拆分 B7
立（MomentTokens.swift）；图标批经 B7 附带普查裁定排 B14 之后
独立成批（plan_godfile_split 批序补记 ⑤），本批在拆分链收官
基线 90d029e（构建登记 54 文件、verify 至 [112] GS112）上落码。

## 一、现行普查账（落码前重普查，54 文件口径）

B7 时点口径为粗普查（Image(systemName:) 55 处 / 8 文件、字面量
符号 17 种 + 变量驱动约 21 处、SF 符号名全仓约 122 个不同值）。
本批按「可改引面」逐项重普查销账：

- **直接消费点 43 点**：单字面 34 点（Image(systemName:) 31 +
  Label(systemImage:) 3）+ 三元双分支 9 点（加载失败/置顶/诊断
  徽章/todo 勾选/MD 任务/toast/天气显隐等，18 个字面）。
- **定义点 86 点**（icon 字段/返回值字面，喂变量消费面）：
  SlashCmds.all 24、EditorView menuItem 调用 15、PermKind.icon
  13、callout 图标开关两份（Library/MdViews 各 5）10、空态三态
  元组两份 6、Rescue SetRow 5、GesturesView rows 5、sourceIcon
  4、AttachmentRow 2、BackupRow 2。
- **合计 129 点 / 76 个不同符号值 / 13 个消费文件**，收编后
  Icons.* 引用 138 处（129 点 + 9 个双分支三元点的第二引用）。
- **判外自持（不动，理由逐项）**：① MomentLiveOpsWidget 的
  LiveOpStyle.symbol/kindSymbol（8 值）——小组件扩展单独编译
  （扩展遍只含 Widget + Attributes 两文件），跨进程不可引主
  App 文件；② 开屏 NativeFailureSplashIcon——Canvas 路径绘制、
  零 SF 字面；③ DinoView——SVG path 线稿、零 SF 字面。
- **非图标同形字面（判外）**：act/oid/ty 标识串、run 标记键
  （"bold"/"italic"/"strikethrough"）、PermKind.token 返回串、
  anchorScope 等数据面同形值，与图标语义无关，逐项核对后不动。

## 二、落码

- 新建 **MomentIcons.swift**（102 行）：`enum Icons` 静态常量
  76 个，命名 = 符号名点分段驼峰（如 photoBadgePlus、
  chevronLeftForwardslashChevronRight、rectangleSplit2x1、
  arrowTriangle2Circlepath）；文件头载明单源定位与判外三类。
- 消费面全量改引：只收编「符号名」一维，字号/字重/颜色/渲染
  模式等呈现参数留在消费点逐字不动（如搜索图标两面的字重喂
  点、callout 图标的 .bold 字重均未触）。改后普查：直接消费与
  icon 字段两形态字面量零残留（GS113-1b 普查口径恒锁）。
- 构建登记：build-app2.sh 纯增 110 行——54 遍次级输入 + 自有
  primary 遍（icons.o）+ 主链接行；计数 54→55（各文件 grep
  行数齐 55、55 遍文件集全一致，DT46-6 集合对账绿）。

## 三、verify

- 计数锁改判：29 个条件位 54→55、ok 串 23 行同步、TS95 python
  计数改判、CS88 沿革链尾续「图标批增 icons 遍 54→55」、B16-23
  沿革续注；历史沿革数字不动。
- 既有锁改指 5 组（锁值逐字不变、逐处注沿革、值腿改钉 $ICONS
  定义行且折入同行不增棘轮）：W18-4（eyeSlash）、M33-1
  （xmarkCircleFill）、DL59-1（squareAndArrowUp）、PU60-1
  （13 项计数腿改 return Icons. + 五抽查值双钉）、MD64-5
  （videoBadgeExclamationmark）。
- 补规三扫掠：基线 verify 全部符号字面模式逐一对账——5 组改指
  （上）、widget 判外 3 模式不动、非图标数据面 12 模式不动、无
  负腿符号模式；首跑新红恰 5 格（即 5 组改指对象），处置后
  终跑收口。
- 新组 **[113] GS113**：-1a 单源定义点 + 抽钉六值逐值在位；
  -1b 消费面零残留 python 普查（直接消费 + icon 字段两形态、
  主 App 全文件，排除 $ICONS 与判外 widget）；-2 判外三类仍
  自持；-3 构建接线（55 遍 + icons.o ×2 + primary）。ALL PASS
  清单同步增 [113]。
- 双跑对账：基线（B14 worktree）836 ✓ / 6 ✗（产物缺失类环境
  红）→ 终跑 **840 ✓ / 6 ✗**；红集逐字一致，绿差集恰 = 计数
  改判 ok 串 23 组 + GS113 四绿；棘轮同值 CNT=406 / FLOOR=34
  / PRES=1408（改指值腿全数同行折入、未抬帽）。
- 负对照三件（副本突变、副本还原、还原后 sha 复验）：① 消费
  点回植字面（VideoViews play.circle.fill）→ GS113-1b 恰红；
  ② 摘单源一定义（bellBadge）→ GS113-1a + PU60-1 恰红；
  ③ 摘一遍次级登记（55→54）→ GS113-3 + DT46-6 恰红。还原后
  终跑与处置后跑逐字一致。
- swiftc -parse：MomentIcons.swift + 13 个改引文件全过；Swift
  真编译归组版 smoke，同拆分链口径。

## 四、证据

~/workspace/.scratch/b15（落码前备份、普查脚本与四轮普查输出、
计数/改指/构建登记脚本、基线/三轮跑/负对照/终跑输出、sha 清单）。

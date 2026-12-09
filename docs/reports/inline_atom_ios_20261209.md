# 行内原子一期 iOS 路（引用+callout，2026-12-09）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

背景：止损门复跑过门（Web 补跑 11/11，分支
docs/atom-gate-web-report 22774b7f）后用户批准
一期三路并行。本路只做 iOS attachment 原子
面；core/Web 落点不在本批。代码/标题/表格
原子不做（评估结论），卡块冻结不动。

## 覆盖前提（旧端 ≥133-fix）

原子节点形状沿既有不透明原子（行内子节点
`{type:"quote"|"callout", id, children:[{text}],
calloutType?}`，零新字段）。已含任务 32 保真
改造的旧端（iOS ≥0.9.133-fix、第五合流生产
戳起的 Web）读原子文档以不透明占位显字、
编辑保存不丢节点。更旧版本（≤0.9.132）读
原子文档仍按任务 30 结论损毁（iOS 编辑该段
连文本删）——原子落盘后数据同步到未升级设
备并被编辑的存量覆盖风险，属产品裁定已认
账（止损门复跑报告覆盖前提）。

## 机制

- **一格坐标账**：quote/callout 原子在
  `BlockState.text` / runs / attributed 三面
  恒占一格 U+FFFC（`atomPlaceholder`），原
  子正文只活在 `_atom` 原节点与
  `BlockState.plainText` 展开面（摘要/系统
  面/估高）。光标跨原子、删除整删、拆块/
  并块、斜杠偏移、RunMap 段长全按一格计，
  无第二套偏移换算。未知 typed 子节点维持
  任务 32 不透明纯文本占位保真，不冒充真面。
- **attachment 真面**：`Marks.attributed` 给
  原子格挂 `NSTextAttachment`，面图由
  `InlineAtomFace`（MomentMdFace.swift）单点
  渲染——引用玻璃面+0.5 边+引号标、callout
  淡色面去描边+图标 chip+标题，与块级同
  MdFace 令牌；行内紧凑内距 10/6、面宽封顶
  320 面内折行、首行基线与正文对齐。栅格面
  使编辑游程/单块面/PDF 自绘共用同一图与度
  量，无附件视图与拾起/选区手势新耦合；深
  浅外观与字号入缓存键。键入属性继承恒剥
  attachment/atomKey，新字不复制原子面。
- **/插入行内**：`executeSlash` 分流——
  quote/callout 在段内有其他内容或部分选区
  时落行内原子（选区文本入原子正文、无选区
  落种子文，列表项/待办内不升格）；空段/整
  段选区维持块级 forge。落点在原子之后。
- **子编辑**：点按原子面（TextKit 2 行片段
  命中+字形区间核对，位移/时长判单点防长
  按拾起误开）开子编辑面板（slashLayer 同
  层锚触发块）：正文多行编辑、callout 五变
  体 chip、保存按 atomId 写回原节点（身份
  保）、草稿清空整删原子。
- **编辑保存保真**：`childrenFrom` 见占位字
  逐字还原原节点（calloutType/attrs/id 全
  保）；占位删空整删；预合并夹入文本摘占位
  字后按改过文本回收，FFFC 永不落盘。
- **复制/粘贴**：复制选区含原子时剪贴板写
  展开纯文本；粘贴含 FFFC 时摘占位字按纯文
  本粘贴，不走图片分流成图片块。
- **HTML 导出**：原子出 inline-block span 面
  （`.mn-atom-quote` / `.mn-atom-callout` +
  标题，CSS 在 ExportStyles、变量同 MdFace
  令牌），children 路与 runs 路同面单点。
- **PDF 导出**：`pdfAtomified` 把 attachment
  格换 CTRunDelegate 度量（面图按导出主题
  外观重渲）+ 正文不可见衬底（文本抽取保
  真，与公式 TeX 衬底同机制），flowText/
  measureText 共用变换、量测绘制同账。
- **Diag**：`EDIT atom insert/edit open/edit
  commit/edit delete/copy expand/paste strip`
  决策行，锚点登记 DiagCoverage。
- **静态锁**：RD253-57 入 verify_ios [253]
  组（机制面+负对照：白名单恒两型）。

## 验证

（构建/模拟器/静态数字见提交回报回填本节。）

## 未验/遗留

- 真机终判归用户（点按子编辑手感、光标跨
  原子体感、深浅外观切换后面图刷新）。
- 剪切（cut）走系统原生：剪贴板可能带面图
  +FFFC，粘回本应用由粘贴防线摘占位字保
  文本（原子身份不往返，与复制展开同口径）。
- 原子面图为栅格：面内文本不可选、VoiceOver
  读占位字（无障碍标签待后续批）。
- MD 导出/导入原子往返归 core 路；本路卡臂
  mdRuns 原子压平保字。

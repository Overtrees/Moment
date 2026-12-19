# 行内原子一期 core 路（2026-12-09）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/inline_atom_expand_core_20261212.md 取代

引用 + callout 行内原子先行，代码/标题/表格不做（维持
块级）。用户批准开三路，前提 Web 止损门补跑过门 11/11
（报告分支 docs/atom-gate-web-report 22774b7f）。本路只落
core 模型/往返/派生与接口约定，提交分支
feat/inline-atom-core，不合 main；卡块冻结未动。

## 旧端覆盖前提（入账）

过门只覆盖已含保真改造的旧端：**iOS ≥0.9.133-fix、Web
第五合流生产戳起**。更旧版本（≤0.9.132）读含原子文档
仍按任务 30 结论损毁——iOS 编辑该段连文本删、Web 编辑
丢原子身份。原子落盘后数据同步到未升级设备并被编辑，
损毁面相同；该存量覆盖风险已由用户批准开路时认账。

## 接口约定（Web/iOS 路对齐面，单源 core::inline_atom）

节点 JSON 零迁移、零新字段，原子 = 既有块节点形嵌段落
children 与文本/link 混排：

- 引用：`{"type":"quote","id":"<可选>","children":[行内节点…]}`
- callout：`{"type":"callout","id":"<可选>","calloutType":
  "note|tip|important|warning|caution","children":[…]}`；
  calloutType 顶层键为规范形，读面兼容 attrs.calloutType
  旧形，白名单外归一 note。
- 宿主段落 children 混排；原子无 text 字段、原子内不嵌
  原子（`validate_inline_atoms` 报账不拒读）；未知 typed
  子节点仍走任务 32 不透明占位保真，不在白名单内。
- 构造器 `make_quote_atom` / `make_callout_atom` 产规范形；
  判定 `is_inline_atom`（语义白名单）与
  `inline_editor::is_opaque_atom`（保真占位面）分工不变。

MD 扩展语法（导出/导入保真，他家工具显字面量不丢字）：

- `[[moment-quote:<内文 MD>]]`
- `[[moment-callout:<variant>:<内文 MD>]]`
- 内文 `\`、`]`、换行、回车转义为 `\\`、`\]`、`\n`、`\r`，
  内文含 `]]`/多行/标记无损往返；未闭合/裸换行/变体形
  态非法不成立原子、回落字面。`moment-` 前缀为保留族
  （同 wiki 保留语义，普通文本字面写出该形会被识别）。
- 导入两路同源：MD 源预览 `parse_md_document` 出
  `InlineSeg::Atom{kind,callout_type,children}`（序列化
  `{"Atom":{…}}`）；落节点 `md_line_to_children`（FFI
  `inline_atom_md_line_children_json`）整行 MD → children，
  原子 id 不生成、由导入方补。

导出与派生口径：

- MD 导出：原子出扩展语法保真（此前压平）；块级
  quote/callout 仍出块级形不变。
- HTML 导出（inlines_to_html）：原子出
  `<span class="mn-atom-inline mn-atom-quote"
  data-moment-atom="quote">…</span>`，callout 类
  `mn-atom-inline mn-atom-callout mn-atom-callout-<variant>`
  + `data-callout-type="<variant>"`；双端样式消费同一
  类名。未知 typed 节点仍压平显字。
- plain_text/搜索：递归已通，原子文本在序、跨边界可搜。
- 摘要/标签：`paragraph_summary_source`（首子递归下钻，
  段首原子不空摘要、其余首子口径不变）+
  `paragraph_tag_source`（直属文本 + 原子下钻、link 不
  下钻）；FFI `paragraph_sources_json` 出
  `{"summary":…,"tags":…}`。双端路改消费这两点，替换
  各自首子/直属取材（Web list.rs para_inline_text/首子、
  iOS paraFirstTexts/paraPlainTexts）。

Web 预览最小臂：blocks.rs InlineSegs 加 Atom 臂出同类名
span 保编译与内容在位；呈现细化/子编辑/光标跨格归 Web
路，iOS 附件面/RunMap/子编辑归 iOS 路。

## 验证

- 新行为锁：core 单测 4（形状零迁移/校验/下钻/语法转义，
  含负对照）+ 集成测 tests/inline_atom_core.rs 5（导出
  语法/往返语义+再导出幂等/MD 预览段+wiki 不吞/HTML
  保真+未知压平/plain+搜索下钻）。
- cargo 全量数字与门禁静态锁 §95 见提交说明/回报；
  FFI 新增两函，checksum 锁同步更新。

## 未验项

- 双端呈现/子编辑/光标跨格/斜杠段中插入：Web、iOS 路
  各自落点，本路未验。
- iOS 设备面（模拟器/真机原子呈现编辑删除）：待 iOS 路
  真实文档判读。
- 摘要/标签双端消费切换：接口已供，消费方改造归双端路，
  未切换前段首原子摘要仍按旧口径为空。

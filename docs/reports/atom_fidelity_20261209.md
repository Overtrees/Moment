# 旧端保真改造（任务 32，2026-12-09）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

行内原子一期前置：止损门（任务 30，
止损门报告）判不过——Web 编辑
保存丢原子节点、iOS 原子隐字且编辑保存连文本
删、iOS HTML 导出丢原子文本。用户裁定先做旧端
保真改造随版发出，再上原子。本批即保真改造，
不含原子落点（斜杠段中触发/子编辑不在本批）。

## 机制：不透明原子占位

判定单口径双端同构：行内序列里带 `type` 且非
`link` 的子节点 = 不透明原子（core
`is_opaque_atom` / iOS `BlockState.isOpaqueAtom`）。
本端不理解其语义，恒以占位承载：呈现纯文本
（显字不吞字）+ 原节点随占位往返，编辑保存不
丢节点不丢字。占位删除 = 整删原子（用户显式
删除语义）；占位文本被改（iOS）则身份字段全保、
子文本换编辑后文本。

- **Web/core**：编辑对写侧出
  `<span class="mn-atom" contenteditable="false"
  data-mn-atom="{原节点JSON}">纯文本</span>`，
  回收侧解析器解码校验 typed 且非 link 才原样
  还原，坏 JSON/伪造 link 形回落剥壳保字。
  `__mnPaint` 重涂签名含 `span.mn-atom`；只读
  `InlineNode` 递归子内容压平显字（门报告登记
  面一并收口）。
- **iOS**：`runsFrom` 产占位 run（`text`=递归
  纯文本、`_atom`=原节点），`joined` 含占位文
  本；`Marks` 以 `moment.atom` 属性携原节点
  JSON 穿 attributed ⇄ runs 回读，键入属性继
  承恒剥 `_atom`（新字不擅自并入原子）；
  `childrenFrom` 预合并同身份拆段、未改逐字
  带回、改过保身份换子文本、删空整删；
  `runsEqual` 比对 `_atom` 身份。
- **iOS HTML 导出**：文本臂改取 `flushedNode`
  原始 children 递归（`ExportInlines.html(
  children:)`，link 包锚、原子压平、列表项排
  除嵌套列表防重复），不再只读 runs 派生面。
  PDF 自绘回落走 runs，占位文本在场不丢字；
  MD 导出 runs 压平与 core 同口径。

## 验证（止损门构造复跑）

构造同门报告：段落五段「前文甲 + quote 原子 +
中段丙 + callout(warning) 原子 + 尾文戊」。

- core：`opaque_atom_roundtrip_fidelity` 测过
  （写→读五段逐节点恒等、尾追加 Z 回收全保、
  坏属性负对照保字不造节点）；inline_editor
  28 + inline_html 12 全过。
- Web：新 dist（wasm 4,518,278 B）探针
  `tools/atom_gate_probe.mjs` 复跑——编辑页五
  段全显占位面，尾键入 Z 保存后落盘 children
  五段全保（quote/callout/calloutType/两原子
  文本/尾文戊Z），`[fidelity] ALL PASS`。
  verify_rustweb §91 入闸；wasm 预算按实测
  +3,000 重定并注归因。
- iOS：Revyl 云构建 `0.9.132-fidelity2` 成功
  （真编译，2m14s）；静态锁 RD253-50 入闸
  SELECT PASS。模拟器注入未取得：原子文档无
  UI 造法、模拟器包无种子注入通道，占位呈现/
  编辑保存的设备面判读待一期落点或真机——
  代码层链（runsFrom→attributed→runs 回读→
  childrenFrom）逐段已核，登记未验不冒充。

## 遗留

- 摘要首子取材不含原子文本（既有口径，门报
  告判降级可接受），一期再议。
- 保真随下一正常版本发出、旧端覆盖后，复跑
  止损门再开原子三路（core/Web/iOS 落点）。

# 行内原子三期扩集 core 路（2026-12-12）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

用户 2026-12-12 裁定除表格外全型原子化同行混排，
行热区随面收敛、命中只认面本身、面外空白落文本/
空行不串（呈现/命中归双端路）。本路只落 core 面，
分支 `feat/atomize-core-except-table`，基线 main
`716aadb2`，不合 main；卡块 imgTextCard/musicCard
冻结未动，table 维持块级。

## 判读结论：core 止损门逐型过（双端未验）

扩集 10 型逐型过、无单型回退：heading1/2/3、todo、
bulletList、numberList、mathBlock、divider、image、
imageTextRow、gallery、formula。未验登记：Web/iOS
呈现、斜杠插入、子编辑、光标跨格、面外空白落点、
table 段中插入拆段、真机终判均未在本路取得，不得
记已验；双端路以本接口约定对齐后另行过门。旧端
覆盖前提同一期（不透明占位保真版本起；更旧版本
损毁面同任务 30，产品认账口径不变）。

## 接口约定（单源 core::inline_atom）

- 存储型名认既有块名、typed Node 嵌段 children 零
  迁移：heading（attrs.level 1..3）/ todo
  （attrs.checked）/ bulleted-list / numbered-list
  （attrs.start，children 为 list-item、项内可嵌子
  列表与混排原子）/ divider（无 children）/ image
  （attrs.fileId|url）/ gallery（attrs.items）/
  imageTextRow（attrs.fileId + children 文本）。
  mathBlock/formula 存量无 typed 块形（`$$…$$`/
  `$…$` MD 源形双读保留、不强制迁移），原子形取
  act 名为 type、children 单个纯文本 tex（单行字
  面，同 codeBlock）。白名单 `INLINE_ATOM_TYPES`
  13 型；负集 table/imgTextCard/musicCard/video/
  attachment/link-card 等维持块级，段内出现走不透
  明占位保真不损毁。构造器 `make_heading_atom` /
  `make_todo_atom` / `make_list_atom` /
  `make_list_item` / `make_math_block_atom` /
  `make_formula_atom` / `make_divider_atom` /
  `make_image_atom` / `make_gallery_atom` /
  `make_image_text_row_atom`。
- `validate_inline_atoms` 逐型报账不改写：嵌套
  （列表项行宿主除外）、level 越界、checked 缺失、
  列表项型/start、字面型多行/空/带标记、divider
  多余 children、媒体引用缺失。块级同型不报（双
  读存量），未知 typed 不报。
- MD 扩展语法：三期型
  `[[moment-<slug>:<头 JSON>\n<内文>]]`（内文空无
  分隔段），slug = heading/todo/bullet-list/
  number-list/math-block/formula/divider/image/
  gallery/image-text-row；头 JSON 为节点字段面
  （attrs 与顶层键，剥 type/id/children/text，附件
  fileId/items 随头往返），列表内文为逐项
  `[[moment-list-item:…]]` 拼接、子列表递归。头
  坏形/未知 slug 不成立、按字面保字。一二期
  quote/callout/code 旧形不变。`scan_atom_md_at`
  回 `(type, header, inner, consumed)`，header 为
  callout 变体/三期头 JSON/其余 None（签名演进，
  双端消费方须适配）。预览 `InlineSeg::Atom` 新增
  `attrs` 字段（头 JSON 对象，一二期恒 `{}`），
  序列化形随之加键。
- 导出：MD 行内臂出扩展语法、块级同型仍块级形；
  HTML `inlines_to_html` 逐型 span 面
  （mn-atom-heading/todo/list/math-block/formula/
  divider/image/gallery/image-text-row +
  data-moment-atom 与 level/checked/start/file-id
  数据属性；列表 ul/ol 语义、公式 MathML + data-tex、
  媒体直链出 img/fileId 占位待平台解析字节）。PDF
  自绘与文本面消费 plain_text/HTML 面同源，core 无
  独立 PDF 臂。
- 派生：plain_text/搜索/摘要递归全含（跨原子边界
  可搜）；标签下钻文本型原子、字面型与无内文型不
  下钻；wiki 目标下钻文本型、跳字面型子树；附件
  引用普查全树递归认段内 image/row/gallery 嵌套
  （复制去重、删段清零）；迁移通道对规范形零命中。

## 实测

探针 `rust/crates/core/tests/inline_atom_expand.rs`
（12 测，锁行为不锁实现）：白名单正负集、全型混
排模型/validate/plain/搜索/标签、MD 对称往返 +
再导出幂等 + 预览段 + 摘要剥离、HTML 逐型面、旧
端占位往返 + 附件引用复制/删除、存量块级双读、
逐型违例 12 项报账、table/未知型不吞字、坏头字
面回落、千原子线性面、wiki 下钻/跳过。

全量：`cargo test -p moment-core -p moment-storage
-p moment-ffi`（含测试编译）414 passed / 0 failed /
1 ignored；`cargo check -p moment-web` 过（仅既有
警告）。注：storage 100MiB 流测首跑因 /tmp tmpfs
512M 被并行线占满报 StorageFull，换 TMPDIR 落盘
复跑过（峰值 RSS 增量 2556 KiB），与本线无关。

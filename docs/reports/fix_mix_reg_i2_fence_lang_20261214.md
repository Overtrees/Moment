# 围栏语言 lang 字段全链（线 I2，2026-12-14）

> 状态：证据层记录（分支 `fix/mix-reg-i2-fence-lang`，基线 `fix/ios-mix-head-bold` 的
> `3cf44fad`），未合 main、未部署、未出包。证据层：静态门禁全绿 +
> core 定向单测绿；Swift 编译/模拟器/Web 探针/真机终判未验（见「未验项」）。
> 结论状态：现行
> 登记来源：`fix_ios_mix_head_bold_20261214.md`「登记未闭」——
> 「围栏语言 lang 无字段（core Attrs 无位）物化丢失登记；
> callout 自定义标题无字段入 body 首行保真。」

## 定性

登记属实：core `Attrs` 无 lang 位，围栏 info 串在物化（MD 源段落升格
为行内代码原子/块级 codeBlock）时被丢弃；`MdBlock::Code.lang` 只活在
MD 解析树预览面，不入节点。后果：用户打 ` ```rust ` 物化后语言消失，
导出围栏无语言、面无 chip、子编辑无从改语言。本线把 lang 字段化并
全链消费；callout 自定义标题评估后**不同批字段化**（见下节）。

## 设计

- **字段位**：`attrs.lang`（块级 codeBlock 与短代码原子同位）。
  serde default + skip-none：存量无键双读不迁移；无语言不落键，
  序列化与存量逐字一致。旧端：iOS 原子 `_atom` 字典逐字往返、
  Web Node 字段面透传，语言不透明保真（旧端编辑块级 codeBlock
  正文时 lang 可能被旧重建丢弃，正文不丢——与 level 等字段同族）。
- **归一单源** `normalize_code_lang`（core `inline_atom.rs`，双端镜像）：
  取 info 首个空白分隔词（与既有 `MdBlock::Code` 口径同），大小写
  保留；空/含反引号/引号/尖括号/`&`/控制字符/超 64 字符回 None
  （无语言形，正文恒保）。读面 `code_lang(node)`；payload 计入 lang。
- **chip 集单源** core `CODE_LANG_CHIPS` 16 项序（rust…kotlin）：
  Web 经桥注入、iOS Swift 镜像 + 静态锁 FENLANG-8 逐序对账；集外
  存量语言由面板当前值 chip 承接；「无语言」chip 新 i18n 键
  `editor.code_lang_none` 五语。任意语言经围栏打字收（物化归一），
  面板自由文本输入未做（登记）。
- **MD 原子扩展语法**：无语言恒旧形 `[[moment-code:<内文>]]` 逐字
  不变；带语言走头 JSON 形
  `[[moment-code:{"attrs":{"lang":"rust"}}\n<内文>]]`（导出 `\n`
  转义为字面两字符）。导入认头须首行恰为该形 JSON（单键 attrs、
  其内单键 lang 且归一成立），旧形内文首行 JSON/冒号形不误吞
  （单测负对照）。内文首行恰为此 JSON 且带续行者会被认头——
  保留语法同族边界，登记。
- **斜杠插入种子无语言**（双端不变），语言经子编辑 chip 或围栏
  打字物化收。
- **FFI 账**：`export_code_block_html(text, nested_code)` 签名与 doc
  注释均未动（改注释即变 uniffi checksum，本机内存不允许 bindgen
  重建；现 checksum 断言 31404 不变）。core 模板已加 `lang` 参数、
  FFI 委托传 None；iOS 导出侧 `ExportBlocks.codeHtml` 有界注入
  （`<pre><code>` → `<pre data-lang="…"><code class="language-…">`，
  与 core 带 lang 形逐字同构，lang 先归一故属性插值安全）。
  登记：合流 bindgen 批整替注入、FFI 透传 lang。

## 全链消费面

- 物化：iOS/Web 单行围栏升格收开行 info 首词（Diag 记
  `langs=<n>` / `mix materialize code lang=<l>`）；骨架升格
  （promote）双端收 lang（iOS 从 `strip.codeFence` 开行、
  Web `MdKind::Code{lang}`）；forge：iOS 原子化保既有代码原子
  lang、Web fence 重套保源语言（原不保，已修）。
- 子编辑：双端语言 chip 行（无语言 + 集外当前值 + 集），commit
  落/清字段，Diag 记 `lang=<l|->`。
- 面：iOS 原子面 lang 尾标（缓存键含 lang）、块级代码编辑面
  chip overlay；Web 原子 `data-lang` chip、块级 `pre[data-lang]`
  chip；MD 预览 Code 面 chip 双端原有（任务 39）不变。
- 导出：MD 块级围栏开行带 lang、原子头形；HTML 块级
  `pre data-lang` + `code.language-*`、原子 span 同形、CSS chip；
  PDF 块级 lang 右对齐小字行入框高账（跨页分帧同先绘）。

## 提交

- `c0874b6b` core：Attrs.lang/归一/chip 集/MD 头形/导出/FFI 账。
- `aa293ae3` Web：物化/promote/forge/子编辑/面/导出 + 五语键。
- `8c7a4e3d` iOS：物化/升格/forge 收 lang、子编辑 chip、面与
  导出/PDF lang。
- `6b77b269` 静态锁 FENLANG-1..9 + MIXHEAD-18 改判（lang 已
  字段化，旧「无 lang 字段」判据退役注血统）。

## 止损账（逐项）

- 保真零损毁：无语言形全链逐字旧形（序列化不落键、MD 旧形、
  HTML 旧形）——单测 `code_lang_field_roundtrip_and_stock_dual_read`
  / `code_lang_export_roundtrip` 断言 + 负对照（内文首行 JSON
  不误认头、非法 lang 回无语言形正文保）。
- 存量双读：无键节点读 None、旧形 MD 导入 lang=None 不迁移——
  同单测断言；payload 计入 lang（10+4）断言。
- 往返：围栏 MD→classify lang→导出围栏带 lang→reparse 回 lang；
  原子头形→`md_line_to_children` 回字段——单测断言。
- 实跑：core 定向单测 `code_lang` 2/2、`atom` 6/6、`export`
  16/16、`roundtrip` 9/9、`arm_templates_golden` 1/1 全绿
  （`cargo test -p moment-core --lib`，jobs=1；开工内存仅约
  193MiB available，后回升至约 1.5GiB 才跑）。
- 静态锁 FENLANG-1..9 新增（查撞号无占用）+ 负对照：同一判定
  python 在基线树 `3cf44fad` 9/9 全红、本树绿；
  `verify_ios_static.sh` STATIC ALL PASS（含 SZ216 体量、
  S23-2、EX217 改判后全绿）。
- Diag：物化收 lang、子编辑落 lang 双端记决策行（见上）。

## callout 自定义标题字段化结论：不同批，登记

止损判断：标题字段化与 lang 同量级的第二条全链（构造/MD 语法
头形/导出 MD·HTML/双端面/子编辑标题输入/forge/promote/物化/
PDF），且子编辑标题 UI 与面布局无编译/模拟器验证面；本机内存
约束下双链并行、再叠 I1 同触 Node/Attrs，冲突与误伤风险过高。
现状保真不丢字：自定义标题入 body 首行、forge 保头行原文、
导出块级 `> [!NOTE]` 头行（F1 锁 MIXHEAD-13..18 守）。

建议方案（下一批）：复用既有顶层 `Node.title`（卡片题位，
callout 未用；payload 已计入、plain_text 不含、旧端字段面已知，
零模型变更），优于新增 `attrs.title`；存量 body 首行旧形不
reinterpret 为标题、只新写字段化；折叠符 `+/-` 同样无字段
一并登记。消费点清单：core `make_callout_atom`/atom MD 语法
（现仅 variant）/`export_md` 块级头行/inline_html 原子面；
`MdKind::Callout.title` 与 `MdBlock::Callout.title` 已有标题
（promote 时丢弃）；iOS `calloutTitle` 只回变体默认、物化头行
尾巴入 body 首行、forge 保头行、MdFace 原子面、PDF
`drawCallout`、块行；Web blocks callout 标题、物化头行入
body、forge `callout_first_line` 保首行、atom editor 无标题
输入、导出。

## 未闭登记

- callout 自定义标题 + 折叠符字段化（上节方案）。
- FFI `export_code_block_html` 透传 lang + bindgen 重建整替
  iOS `codeHtml` 注入（合流批）。
- 子编辑面板自由文本输入任意语言（现 chip 集 + 围栏打字收）。
- MD 原子头形保留语法边界：内文首行恰为头 JSON 且带续行者
  认头（同族既有边界）。
- `MomentAtomKind.swift` 已 999 行贴顶，合流再加行须先拆/压。

## 与 I1 的冲突面（供协调合流）

`model.rs` Attrs 区、`inline_atom.rs`（make_code_atom 签名/
validate/atom_to_md/scan）、`md.rs` MdKind::Code 形状、
`export_html.rs` 模板签名、`lib.rs` 导出表；Swift 侧
`MomentAtomKind.swift` 999 行贴顶。

## 未验项

- Swift 编译（本机无 iOS 工具链；子编辑 chip 行 ViewBuilder
  语句形已静态复读、未编译证）。
- Web crate 编译/探针（内存约束只跑 core 定向单测 + JS 语法
  检；Web 单测已落码待 CI）。
- 模拟器真路径（物化/chip/面截图）、真机终判。
- 全量门禁（verify_live/整档 cargo/CI）未跑，不记全绿。

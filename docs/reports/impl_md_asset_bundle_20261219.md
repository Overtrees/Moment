# MD 资产包导出形态（线 AM）

> 状态：证据层线报告 · 适用端 iOS+Web · 最近核对 2026-12-19
> 结论状态：现行
> 证据层：代码层通读 + core/FFI 单测 + 三渲染器实测 + 双端静态门；真机终判待出包后按清单复测（见 §7）。

## 1. 背景与目标

线 AL 已证：GitHub 对 `data:` 内嵌图恒剥离（平台政策），单文件内嵌 MD 在 GitHub 不显图；单文件形态本身经 76 字符折行 HTML `<img>` 已在 iOS「文件」App 正常预览。用户 2026-12-19 13:01 裁定新增「资产包」导出形态：正文图片改相对引用、图片原件入 `assets/`、整包 zip 交付；单文件形态保留并列；导入侧相对引用解析回图片字节并往返等价。

目标三条：① 资产包在 GitHub/Obsidian 等相对引用渲染器显图；② 双端同改、core 单源出清单；③ 导入资产包新增笔记且往返等价（导出→导入→再导出正文语义与图片字节等价）。

## 2. 形态账

### 2.1 两种 MD 形态并列

| 形态 | 正文图片 | 交付 | 适用 |
|---|---|---|---|
| 单文件（既有，默认） | `data:` 内嵌（76 折行 `<img>`） | Markdown 文件 | 「文件」App 预览、单文件分发 |
| 资产包（新增） | Markdown 相对引用 `![alt](assets/img-…)` | ZIP 包（含 Markdown 正文 + `assets/`） | GitHub、Obsidian 等相对引用渲染器 |

导出面板两行并列，文案说清差别（`export.md_detail` 改单文件说明，新增 `export.md_bundle` / `export.md_bundle_detail`）。

### 2.2 zip 结构（条目序：MD 在前，资产按首次引用序；复用 core `zip_store::build_zip` 确定性 STORED）

- 单篇：`<笔记名>.md` 在 zip 根 + `assets/...`；外层 zip 文件名含笔记名（`export_filename(title,"zip")`）。
- 多选 ZIP 包：每篇一文件夹 `<笔记名>/<笔记名>.md` + `<笔记名>/assets/...`，正文引用仍为 `assets/...`（相对 MD 所在目录），跨篇无路径冲突。
- 多选合并包：合并 MD 在根，资产前缀 `assets/note-<序号>/`，引用与条目同前缀。

### 2.3 资产命名与去重

- 命名：`img-<fnv1a64 十六进制 16 位>-<字节数>.<ext>`（哈希单源 `core::hash::fnv1a_64`）。扩展名优先按字节魔数嗅探，其次 MIME 映射（jpeg→jpg、svg+xml→svg、tiff→tif、icon→ico 等），再次文件名扩展名，兜底 `bin`。
- 去重以解码后字节为键：同字节多引用共用一资产；资产序 = 首次引用序；同名不同字节（哈希碰撞）按首次引用序追加 `-2`、`-3` 消歧。
- URL 图保持 URL 不入包；非图片附件与视频文件保持 `📎 名` 不入包；背景图/头像不在 MD 内。

### 2.4 失败口径（不产悬空引用、不产损坏资产）

- 文件表图片 data URL 坏/空 → 本地化占位（与缺失文件同口径）。
- data URL 自建严格解码：支持 `;base64` 与百分号编码两形，校验字母表与填充；坏串不产资产。core `base64::decode` 为宽容解码，不用于资产落盘。
- MD 源文本内的 `data:` 图片语法（`![alt](data:...)`、引用式定义、`<img src="data:...">`）在资产模式下经扫描器外部化：跳过围栏代码与行内代码段、尊重转义与括号配平、保留标题尾巴；坏 data 串保留原文。代码块文本不改写。

## 3. Core 设计

### 3.1 资产包生成（`export_md.rs`）

- 新增 `MdAsset { path, name, mime, bytes }` 与 `MdAssetBundle { markdown, assets }`；API `memo_to_markdown_asset_bundle(title, doc, files, att_names, labels)` 及带前缀版 `memo_to_markdown_asset_bundle_prefixed(..., asset_prefix)`（前缀归一为安全相对路径，非法回落 `assets/`）。
- `Ctx` 增加图片模式（内嵌/资产）与 `RefCell` 资产收集器；内部图片出口（块级 image、attachment 图片形、imgTextCard/imageTextRow、gallery、原子图片、混排原子）统一经 ctx 分支；公开 `export_md_image` 保持内嵌行为不变。
- 资产形图片统一出 Markdown 相对引用（经 `md_alt`/`md_url`），不用 HTML `<img>`。

### 3.2 导入解析与转换（新增 `md_asset.rs`）

- 输入：`Vec<MdImportFile { path, bytes }>`。zip 文件（魔数或 zip 扩展名）逐个展开；散文件以 md/markdown 扩展名为文档、其余为资产（basename 匹配，兼容多选散文件目录结构丢失）。无 MD 文档整笔拒绝。
- Zip 安全：条目经 `enclosed_name` 归一（拒绝绝对路径与 `..` 越界），归一后重复路径拒绝；忽略 `__MACOSX/`、`.DS_Store` 与目录条目；md 条目为文档（多篇多文档），资产按 MD 所在目录解析（支持 `./`、`../` 不越根、根相对 `/`、百分号解码后归一）。
- 资产匹配：精确路径 → 唯一大小写不敏感 → 唯一 basename。引用形（内联/引用式/HTML `<img>`）经既有解析器统一成 `InlineSeg::Image` 后再解析。
- 转换 `md_document_to_nodes`：首块 H1 作标题并移出正文，无 H1 以文件名 stem 为标题；独占图片→image 块、多图独占段→gallery、混排→image 原子带 caption；data 图解码成内联资产；http(s) 图→URL 原子/块；相对图命中→临时 fileId `mdasset-asset-<n>`；缺失/非法图→占位文本并计 warning，不产悬空 fileId。
- 块转换：Heading→heading；全任务项 List→todo 块、混合→分段 list/todo；Quote/Callout→quote/callout（自定义标题与默认标题不一致时以文本保字）；Code→codeBlock（lang）；Math→mathBlock；Table→GFM 表源文本段落；Divider→divider；Footnotes→定义源文本段落、FootRef→`[^id]` 文本（标签归一为生成 id，语义等价）；Atom 段经既有原子转换并对 image/gallery/imageTextRow 的相对 url 做资产解析。节点 id 确定性生成 `b-md-<序号>`。
- 导入计划 `MdImportPlan { documents, assets, missing_refs, warnings }`：资产按字节全局去重（temp id 唯一）；显示名取首个引用 alt（文件名形优先）否则条目 basename，以保再导出 alt。`rewrite_md_import_file_ids(doc, map)` 全树改写临时 fileId（attrs.fileId 与 gallery items）。

### 3.3 FFI

- `export_markdown_asset_bundle_json(title, doc_json, files_json, att_names_json, labels_json, asset_prefix)` → JSON `{markdown, assets:[{path,name,mime,dataBase64}]}`；非法输入回空串。
- `MomentLibrary::md_import_plan_zip_json(zip_path)` 只解析出确认计数；`import_md_bundle_zip(zip_path, now_ms)` 在 storage 侧重解析、逐资产 `store_attachment` 去重入店、改写 fileId、生成 memo id `m-md-<now_ms>-<序号>-<hash8>` 并 upsert。资产入店失败（存储不足）整笔中止、不建篇，已入店资产成孤儿待 GC，Diag 留账。
- 导出面变更走 R37：bindgen 重生 bindings 回拷、checksum 契约表同步（104→107）、verify 双向核对。

## 4. 平台落点

### 4.1 iOS

- `ExportMarkdown.assetBundle(ctx, prefix)` 门面；编辑页导出面板加资产包行（徽章 ZIP）；`exportFile(format:"md-bundle")` 写 zip；多选格式 `md-bundle` 与 single/zip/merge 三打包形。
- 备份页新增「导入 Markdown」行与独立确认流，不动备份替换/合并链：picker 多选 zip/文件夹/散文件 → 临时 zip 组装（文件夹递归枚举保相对路径，散文件以 basename 入包）→ FFI 两段（plan 确认 → commit）→ reload + toast。导入只新增笔记，永不替换/合并整库，确认文案明说。
- Diag 决策行带来源面 `src=md-import` / `src=md-bundle`，并登记 `MomentDiagCoverage` export/import 模块。

### 4.2 Web

- `editor/export.rs` 资产包门面；编辑页导出面板加资产包行下载 zip；多选 `md-bundle` 三打包形（zip 经 core `build_zip` + `download_bytes`）。
- 备份页新增 Markdown 导入行（input `accept=".zip,.md,.markdown,image/*"` + `multiple`）：core 计划解析 → 确认弹窗（新增笔记、不替换）→ 逐资产 `attach::store_attachment` 入店 → 改写 fileId → 建 Memo 插入并 `save_memo_delta` 落盘 → toast 报篇数/图片数/缺失数。空库导入置 seed 旗防演示回填。

### 4.3 语言键（五语，Web 为真源，iOS 构建同步）

新增 `export.md_bundle`、`export.md_bundle_detail`、`list.multi_md_bundle_zip_detail`、`list.multi_md_bundle_merge_detail`、`backup.md_import_title`、`backup.md_import_desc`、`backup.md_import_msg`、`backup.md_import_confirm`、`status.md_imported`、`status.md_imported_missing`、`status.md_import_invalid`；改准 `export.md_detail` 为单文件说明。

## 5. 验证矩阵（代码层，出包时跑消费方景）

- Core 单测：资产包金值（去重、URL 保留、缺失占位、gallery/卡/原子面、源文本 data 图外部化与围栏负对照）、zip 结构回读与确定性、坏 data/路径穿越/重复路径负对照、往返等价（导出→zip→导入计划→假 fid 改写→再导出，正文语义与图片字节等价；脚注标签归一后比对）。
- 渲染验证：全矩阵样本资产包落 `/tmp`，CommonMark/GFM/python-markdown 三渲染器核相对引用显图与文件存在；GitHub GFM 相对路径规则核对。
- FFI 测试：资产包 JSON、导入 plan/commit 临时库往返。
- Web 定向 cargo 测试 + `verify_rustweb`；iOS bindgen 重生 + checksum 账 + 静态门定向；桥导出探针登记资产包断言随出包跑。
- `verify_docs` 全绿，DOCS 索引再生。

## 6. 落码结果

提交：`fix/md-asset-bundle` 分支本提交（基线 `e556de34`）。落码面与 §3/§4 设计账一致：core `md_asset.rs` 新增 + `export_md.rs` 资产模式、FFI 三面（checksum 104→107，bindgen 重生回拷）、iOS 导出三面 + `MomentLibraryMdImport.swift` 导入链 + 桥探针资产包断言（`md_bundle_*` 五项）、Web 导出/多选/导入三面、五语键、Diag 覆盖登记、构建入册（遍数 260→261，计数锁同步）。

实测账（2026-12-19 本机）：

- core：`cargo test -p moment-core` 全过 347 项（lib 228 + 集成册 119），含线 AM 锁 `am_asset_bundle_forms` 与 `md_asset` 六测（严格解码、导入去重、穿越拒绝、往返等价、块矩阵、嵌套 zip 展开）。
- FFI：`cargo test -p moment-ffi` 21 项全过，含 `md_asset_bundle_ffi_contract`（资产包 JSON 逐值、临时库 plan/commit 往返、fileId 改写零残留）与 checksum 契约表。
- Web：`cargo test -p moment-web` 206 项全过；生产构建（sqlite 旗标）dist 就绪，主 wasm 3,786,852 B；`verify_rustweb` ALL PASS。
- iOS：`verify_ios_static` STATIC ALL PASS（含 B16-1b 构建名单恒等、DT46-6 输入集、DC181/DD211 诊断覆盖）。
- 三渲染器证据（样本 = 线 AL 全矩阵 doc + 图片面，证据在 `~/workspace/your_files/md-asset-bundle-20261219/`）：资产包 MD 2,607 B、资产 2 件（428,502 B + 67 B，大图多引用去重）、zip 431,604 B、最大行 138、`data:` 引用 0、相对引用 11 处。CommonMark / GFM（cmarkgfm）/ python-markdown 三渲染器输出均含 14 个 img（11 相对 + 3 URL），相对引用文件全存在、URL 图保持 URL；浏览器实测 11/11 相对图解码成功（大图 naturalWidth=1800），截图 `gfm-shot-img.png` 在案。GitHub GFM 规则核对：引用为纯相对形 `assets/img-…`（无前导斜杠与点段），与 MD 同目录下 `assets/` 实体对应，合 GitHub 相对路径解析口径。
- 验证中顺带根治四处既有红：图片占位 caption 未经 `md_alt` 转义（core 断言 `literal_tex_and_caption_escape_roundtrip`）、FFI 契约断言仍锁旧 MD 图片式（改判线 AL 折行 HTML img 形）、`md_image_form` alt 本地转义链改走 `escape_attr` 单点、Web 导入 input 复位收单点 + MD input 改 `hidden-input` 类（verify_rustweb B-1/F-2/复位锁）。

## 7. 遗留与真机终判点

- 真机终判（出包时）：资产包导出分享到「文件」后解压显图；GitHub 网页打开资产包 MD 显图；导入资产包新增笔记且图片在编辑页可见；多选资产包三打包形各一。
- 已知降级（与线 AL 同账）：CommonMark 渲染器对表格/删除线/脚注字面、GitHub Alerts 字面、公式字面——渲染器扩展面差异，文本可见，非资产包引入。

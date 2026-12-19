> 状态：证据层历史记录（落码账）· 适用端· 最近核对 2026-12-07
> 结论状态：现行

# 重构 Phase 3 文本下沉（2026-12-07）

基线：worktree `~/workspace/Moment-p3`，分支
`feat/phase3-text` @ `fd5b2f0`。本批只改此 worktree，
未部署、未推送、未合 `main`。卡块冻结零触碰（卡片
URL / 粘贴成卡 / 封面 URL 归一 / 音乐卡未改；封面探针
仅换白名单判定核为 core `safe_image_url`，归一与取序
逻辑未动）；编辑会话状态机语义未改（斜杠高亮只换
分段纯函数，查询过滤 `normQuery` 保留原地）。

**口径差异明示**：执行方案 Phase 3 原指文档文本审计；
本批按派单做代码文本下沉（A1/A2/A3/A7），文档文本
审计未做，登记遗留（见 §7）。

## 一、原意图与消费方

审计结论：core 已有 `escape_text/attr`、`safe_http/
image_url`、`split_highlight`、`tag_spans` 但无 FFI，
iOS 自带副本；摘要剥除链 Web `list.rs` 与 iOS
`MomentHomeDerive.swift` 双份；格式化小件、判图、
斜杠高亮双份。本批把文本规则收为 core 单源：Web
直调 core，iOS 经 UniFFI 消费，平台适配（i18n 词、
fallback 词、负值防御、返回形/上限、manifest 查表）
留在消费方。

| 档 | 规则 | 原双份位置 | 新单源 | 消费方 |
|---|---|---|---|---|
| A1 | HTML 转义、图片 URL 白名单、高亮分段 | core 已有；iOS `ExportEsc`/`ExportURLGuard`/`safeCoverURL`/`splitHighlight` 副本 | core 既有 + 新 FFI | iOS 导出 HTML/PDF/封面探针（`safeHttp` 改调既有 `safeHttpUrl`） |
| A2 | 摘要 Markdown 剥除 + 标签剥除/区间 | Web `list.rs` 全链；iOS `MomentHomeDerive` strip* 移植 + 手写标签扫描、`HashtagScan` 手写扫描 | core `preview.rs`（`strip_markdown`/`strip_markdown_preview`/`strip_tag_tokens`/`tag_spans_utf16`） | Web 列表摘要（缓存与消费方不变）；iOS 摘要/tags/`HashtagScan.ranges` |
| A3 | 计数/字节紧缩、导出文件名/去重/合并、MD 转义 | Web `countfmt.rs`、`diag::count_label`、`recycle`/`editor/export` 两份 `format_bytes` 与 export 小件；iOS `ExpandCountCore`、`Fmt.count`、`ExportFormat`、`MultiExportCore` 去重/合并、`MomentExportMarkdown` MD 副本 | core `fmt.rs` + `export_text.rs` | Web 折叠计数/日期卡计数/回收容量/单篇与多选导出；iOS 同名门面改 FFI 适配 |
| A7 | 附件判图、斜杠高亮分段 | Web `blocks::att_file_is_image_raw`、iOS `attIsImage`/`attNameIsImage`；Web `editor/render::slash_hl_parts`、iOS `SlashCmds.hlParts` | core `text_rules.rs`（`att_is_image`/`slash_hl_parts`） | Web 附件渲染（manifest 查表留平台）/斜杠行；iOS 附件面/斜杠菜单 |

## 二、分叉裁定与注账

行为等价优先；以下分叉按派单裁定收敛，逐项注账，
core 单测各带裁定例与负对照：

1. `safe_image_url` 取 core ASCII base64 字符集。iOS
旧 `ExportURLGuard.safeImage` 用 Unicode
`isLetter/isNumber`，会放行
`data:image/png;base64,éé`；新口径收紧置空
（堵 Unicode 字母放行）。iOS 旧 `safeCoverURL`
本已 ASCII 检查，封面面无变化。
2. 摘要围栏词 `fence_label` 入参承接 i18n，双端传
`slash.code_block`。Web 旧全语言硬编码「代码块」；
新 Web 非中文随语言本地化，中文逐字不变；与 iOS
旧口径一致。
3. 摘要截断统一 Unicode 标量（Web 旧即标量；iOS 旧
`prefix` 为字素簇）。例 `e + U+0301`、max=1 新
结果 `"e"`，iOS 旧保留整簇。
4. 标签文法取 core `md::tag_spans` 标量口径。iOS 旧
字素簇 `allSatisfy` 对组合记号串漏检；新
`#e\u{301}` 识别为 `#e`（UTF-16 区间 (0,2)）。
5. `md_url` 取 Web 口径：任意 Unicode 空白 → `%20`。
iOS 旧只认空格/制表/换行/回车；NBSP、全角空格
现也编码。
6. `export_filename(title, ext, fallback)`：fallback
入参承接（Web `"笔记"`，iOS `editor.untitled`
本地化词）；trim 取 Rust Pattern_White_Space
（iOS 旧 CharacterSet 在 U+0085 等个别码位有
细差）；UTF-16 码元截 80，跨界星平面字符整字
丢弃。`md_heading_escape`：trim、换行折空格、
标点转义，空白标题回空串。
7. 判图 type/扩展名小写取 ASCII（iOS 旧 Unicode
lowercased 个别码位可异，MIME/扩展名域无实际
差）；type 非空以 type 为准且非图直接否决，
缺失/空回落按名。
8. 斜杠高亮小写取 core 标量口径；`slash_hl_parts`
收 raw query，内部 trim + Unicode 小写。`İ` 小写
展开两标量，文本 `İstanbul` 查询 `i` 或 `İ` 均
不命中，与 Web 旧口径一致；组合字按标量切分。
9. 格式化 core 只收非负 `u64`（中间量 `u128` 防
溢出）；iOS `ExpandCount`/`Fmt.count`/
`ExportFormat.bytes` 负值防御保留在 Swift 适配层，
原样回串。
10. 摘要回退分叉保留未强行统一：Web 段落全空可回
首标签；iOS 段落全空直接回 `list.no_more_text`，
剥后为空才回 `tags.first?? list.no_more_text`。
登记遗留，待裁定是否收敛。

## 三、FFI 33 → 52 账

新增 19 项（bindgen 对宿主 cdylib 重生回拷
`rust/apps/ios/bindings/`，diff 零删除、旧 33 项
checksum 逐值不变；契约表
`checksum_contract_matches_bindings` 补 19 项；
`text_sink_ffi_contract` 锁 FFI == core 及分叉例）：

| 导出 | checksum | 形 |
|---|---:|---|
| escapeText | 46407 | A1 |
| escapeAttr | 20495 | A1 |
| safeImageUrl | 3141 | A1 |
| splitHighlightJson | 39192 | A1，JSON `[{highlight,text}]` |
| stripMarkdownPreview | 11050 | A2，(text,fenceLabel,maxLen) |
| tagSpansUtf16Json | 59640 | A2，JSON `[[start,end]]` |
| compactFor | 17486 | A3，(n,lang) |
| countLabel | 34581 | A3 |
| formatBytes | 1634 | A3 |
| exportFilename | 10377 | A3，(title,ext,fallback) |
| dedupeFilenamesJson | 19103 | A3，JSON 数组往返，非法入参回 `[]` |
| mergedMarkdownJson | 6934 | A3，JSON 数组入，非法入参回空串 |
| mdAlt | 20066 | A3 |
| mdUrl | 13825 | A3 |
| mdFence | 59776 | A3 |
| mdLinkText | 1462 | A3 |
| mdHeadingEscape | 1498 | A3 |
| attIsImage | 36810 | A7，(name,mimeType?) |
| slashHlPartsJson | 54531 | A7，JSON `{pre,mid,post}` |

注：UniFFI checksum 含导出函数文档注释，改注释须
重跑 bindgen 并更新契约表（WORKFLOW 4.4）。

## 四、删行与复用率

同 Phase 0 口径（共核 src = core+storage+ffi 的
`src/**/*.rs`；双端产品面 = Web `src/**` 全文件 +
iOS 产品 Swift（非 `MomentBridge*`）+ Bridge
Swift），`fd5b2f0` 与本批 HEAD 实测：

| 面 | 前 | 后 | Δ |
|---|---:|---:|---:|
| core | 12,180 | 13,662 | +1,482 |
| storage | 4,036 | 4,036 | 0 |
| ffi | 1,062 | 1,449 | +387 |
| 共核 src | 17,278 | 19,147 | +1,869 |
| Web src | 42,804 | 41,823 | −981 |
| iOS 产品 Swift | 67,435 | 66,514 | −921 |
| Bridge Swift | 40,343 | 40,343 | 0 |
| 双端产品面 | 150,582 | 148,680 | −1,902 |
| 复用率 | 11.47% | 12.88% | +1.41pp |

派单基线记 17,278 / 150,704 = 11.5%；同口径实测
产品面 150,582（差 122，量测时点/口径差），共核
17,278 逐值一致。core 新增四模块 1,468 行
（preview 692 / export_text 327 / fmt 275 /
text_rules 174，含单测）；Web 删本地链净 −981
（`list.rs` −509、`countfmt.rs` 整删 −181、
`editor/export.rs` −192 等）；iOS 净 −921
（`MomentHomeDerive.swift` 923→309 行、
`MomentExportContext` −76、`MomentHomeRows` −74
等）。bindings 生成物 +512 行不计入产品面口径。
全批 diff（含门禁/文档）见提交账。

退役零残留（grep 实核）：iOS 无 `ExportEsc`/
`ExportURLGuard`/`safeCoverURL`/`ExpandCountCore`/
`attNameIsImage`/`stripTagTokens`/`hlParts`/
`PURE-CORE`/`MemoItem.attIsImage`/本地
`mdAlt/mdURL/mdFence/mdLinkText` 定义；Web 无
`countfmt.rs`/`mod countfmt`/本地 `strip_markdown`
链/`fn compact_for`。保留同名面：Web `settings.rs`
备份文件名 `export_filename()`（与导出标题文件名
无关）、`MomentLibraryLinks` wiki 剥除（A4 面）。

## 五、门禁改判

判据不放宽，改锁单源接线 + 旧面零残留负对照：

- `verify_rustweb` §26：`count_label` 定义/阈值/
整数式/边界表改读 core `fmt.rs`，消费锁改
`moment_core::count_label(a.lines.len() as u64)`，
diag 本地定义回潮判红。
- §54：`diag_coverage.manifest` 删 `countfmt` 行
（文件退役，纯函数迁 core）。
- §65：改锁 core `compact_for` 定义恰一 + 边界锚 +
Web 消费接线 + `countfmt` 零残留 + Web 定义零处。
- §77：卡面派生改锁 `tag_spans`（scan_tags）+
`strip_markdown_preview`（list）+ core preview 内
`crate::tag_spans` 同文法。
- `verify_ios` [6] checksum 文案 33→52；小差 7/10、
J1-8、K22-1、HM65-1（封面段 `safeImageUrl(url:`
恰 2）、DC81（`Fmt.count` FFI 适配 + 旧式零
残留）、PF118、DB208-4（断言计数 52）、EX217-6
（`highlightSegments`）、EX257-3 负锁 token 随迁。
- [222] CF222：宿主抽段表驱动退役（边界表随迁 core
单测），改静态接线锁并自 TREE 集除名入静态段
（`verify_ios_static_extract.py` 同步）。
- [240] MS218-10：增锁 `dedupeFilenamesJson`/
`mergedMarkdownJson` 接线 + `splitExt` 零残留。
- [259] MS218-11：只抽 `ZIP-CORE-BEGIN/END` 段宿主
实跑 CRC + ZIP zipfile 回读；去重/合并归 core
单测守。HT236-1 改锁 `tagSpansUtf16Json` 接线 +
手写扫描零残留。
- `tests/run_scenarios.sh`：countfmt 映射改指 core
`fmt.rs`。

## 六、验证结果

环境 `PATH` 含 `~/.cargo/bin`、
`TMPDIR=$HOME/workspace/.tmp-probes`，本机实测：

- `cargo test --workspace`：全绿（455 过 / 0 败 /
  1 ignored；core lib 117 过，含四模块边界与分叉
  裁定例、迁入的 math 门控表测；ffi checksum 契约
  52 项与 `text_sink_ffi_contract` 在内）。
- `scripts/verify_rustweb.sh`：ALL PASS（本地
  `build.sh` 生产口径构建 dist，主 wasm
  4,447,290 B；§8 预算按实测 +3,000 续更至
  4,450,290 B，归因见脚本注释）。
- `scripts/verify_docs.sh`：全绿（`gen_docs_index`
  已跑，DOCS §三 reports 543 份逐字一致）。
- `rust/apps/ios/app/verify_ios_static.sh`：STATIC
  ALL PASS（含 [222] 入静态段；PD73 存量
  CNT=895/895、PRES=2357/2359）。
- Swift 侧本机仅 `swiftc -parse` 语法检（改动文件
  全 rc=0），不等于 iOS 类型检/真编译；tree 出包
  与真机判读待后续（§七）。Web 线上验证未做
  （未部署）。

## 七、遗留

- A4 wiki、A5 任务翻转、A6 天气、B 档、导出整链：
本批不做，按派单登记。
- Phase 3 文档文本审计（方案原义）：未做，待另批。
- iOS 真编译/装机判读：待 tree 出包（本机仅 parse）。
- 摘要回退双端分叉（§二.10）：待裁定收敛与否。
- FFI JSON 适配性能观察：`HashtagScan.ranges`、斜杠
行、摘要改走 FFI + JSON 解码；文本小、规则单源
优先，每键重涂/行渲染成本待真机观察。
- 合入/部署/推送：不在本批范围，待协调者串行收口
（含 Web 部署与 iOS 出包验证）。

## 八、合流账（2026-12-08，merge main 0731cf6）

- 冲突 7 文件：DOCS.md（重生成）、verify_rustweb
  （wasm 预算取 Phase 3 实测续更 4,450,290；§65
  取 core 单源改判并并入 Phase 2 `gate` 统一出口）、
  iOS 静态门 01/02/04/05/11 五段。
- 解法：Phase 3 语义改判（core 单源/FFI 消费/旧面
  零残留）保留，Phase 2 census 集合恒等机制并入
  同锁（小差 7/10、J1-8、K22-1、SVG42-3、HM65-1
  改 census 形，判据不变）；微差 16 取 census 形。
- CF222-2 抽段真跑随 ExpandCountCore 退役删除，
  五语边界集由 core fmt cargo 单测守，段内注销账。
- 门禁复跑账见合流笔提交信息与协调者回报。

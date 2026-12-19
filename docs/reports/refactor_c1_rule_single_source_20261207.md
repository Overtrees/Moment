# 重构 C1：规则单源第一批（公式判定 / 斜杠规格表 / 链接白名单契约）

> 状态：证据层记录（重构波次 1 线 C1）· 适用端 双端 · 最近核对 2026-12-07
> 结论状态：现行
> 基线：分支 `feat/editor-state-overhaul` @ `2919623`；本线未提交、未部署、
> 未合 main（协调者串行收口）；iOS 改 Swift 只做静态核实，待 tree 出包。
> 卡块机制冻结：本线只搬斜杠规格数据，未触卡块判定/呈现/编辑/拾起/菜单。

## 一、looks_like_math 三处定性与归一

逐处通读三实现（core `mathml::looks_like_math_expression`、Web
`list.rs::looks_like_math`、iOS `MomentHomeDerive.stripLooksLikeMath`）：

- **规则主体同规**：trim 非空、整串全字母认定（2026-11-30 裁定放宽条）、
  数字条（ASCII 数字 + 无空白 + 无 CJK）、`\`+ASCII 字母命令、
  运算符集 `=+-*/^_{}<>`、希腊字母区间、CJK 排除区间，逐条一致。
- **Web 与 core 逐字等价**：同为 Rust 谓词（`is_alphabetic` /
  `is_whitespace` / `is_ascii_digit`）+ 同 CJK 区间，归一零行为变化。
- **iOS 有细差（定性为移植漂移，非平台有意分叉）**：Swift `isLetter`
  （仅 L 类）vs Rust `is_alphabetic`（L + Nl + Other_Alphabetic）；
  字素簇切分（`Array(v)`）vs Unicode 标量切分；多标量字素的 CJK
  判定恒假。差异只落在生僻字符（如罗马数字 Nl、组合记号串），
  常规公式/价格句/词形输入同判。归一采 core 语义——这正是单源
  目的：摘要剥除与渲染门控从此逐字同判，不再靠三处同步纪律。

归一形态：core 为唯一实现；Web `list.rs` 删除本地移植
（`looks_like_math` + `is_cjk_char`）直消费
`moment_core::looks_like_math_expression`；iOS
`stripLooksLikeMath` 保留调用面、函数体改经 FFI
`looksLikeMathExpression(expr:)` 消费，旧移植与专用助手
`stripIsCJK` 删除。

grep 证据（实现面只剩一处）：

- `pub fn looks_like_math_expression` 仅 `crates/core/src/mathml.rs`
  一处定义（ffi 同名函数为一行转发）；
- Web `list.rs` 仅消费行一处，无 `fn looks_like_math(`；
- iOS `MomentHomeDerive.swift` 仅 FFI 消费行，无
  `allSatisfy({ $0.isLetter })` 移植残留；
- 门禁 MG167 同批改判为单源锁（消费接线在位 + 移植零残留负对照）。

## 二、斜杠规格表单源

### 设计

新模块 `rust/crates/core/src/slash_spec.rs`，两张同序对齐表：

- `SLASH_SPECS`（面板规格）：act / oid / ty / title_key / sub_key /
  shortcut / group / kw / py，项序即面板默认序（25 项：基础 20 +
  媒体 5，hashtag 居 highlight 与 codeBlock 之间）。
- `SLASH_SOURCE_SPECS`（源码构造规格）：act / kind
  （md/inline/link/card/media 命令族）/ source_shape /
  source_prefix / source_suffix / seed_key。拆表原因：Web 面板不
  消费源码模板，合表使 wasm 超预算 1,461 B（表体 +4 字段×25 项）；
  拆表后未用数据不进 wasm，两表同序由 core 测试锁、ffi 序列化
  时按项序合并为一份 JSON。

消费形态：

- Web `editor/render.rs`：`SLASH_CMDS = moment_core::SLASH_SPECS`
  （类型别名 `SlashCmd = SlashSpec`），旧 25 行表删除；图标名为
  平台呈现，按 act 映射（同名直通 + 5 例外：heading1→heading、
  bulletList→list、numberList→olist、mathBlock→formula、
  musicCard→music）。
- iOS `MomentEditorModelSlashCmds.swift`：`SlashCmds.all` 由 FFI
  `slashSpecsJson()` 解码派生（字段逐一对应，含 kind/源码构造
  数据），旧 25 行表删除；SF Symbol 图标按 act 映射（平台呈现
  不入规格）；解码失败回空表并记 Diag
  `EDIT slash specs decode failed`、成功记
  `EDIT slash specs loaded <n>`（决策记行，面板为空可读断点）。
- FFI 新增两导出：`looks_like_math_expression`（checksum 21206）、
  `slash_specs_json`（checksum 61043）；bindgen 重生 bindings
  （`~/ios-native/tools/bindgen` 对宿主 cdylib generate，diff 仅
  新增 36+23 行、零漂移），契约表 33→35 项。

### 等价对照

落码前以脚本逐字段对账：新表 vs Web 旧表 vs iOS 旧表，
act/oid/ty/title/sub/shortcut/group/kw/py 九字段 × 25 项
**零差异**（图标名除外，平台映射：Web 自绘名 vs SF Symbol，
如 mathBlock Web `formula` / iOS `sum`，映射表逐项承接旧值）。

源码构造数据与双端执行层现行骨架同形抽锁（core 测试
`slash_spec_source_templates`）：heading 前缀、todo `- [ ] `、
divider `---`、codeBlock/mathBlock 围栏、callout `> [!NOTE] `、
行内标记 `**`/`==`/`#`/`$` 等；种子键归属（行内族
`editor.inline_seed`、link `editor.link_seed`、图文卡
`media.imgtext*_seed`；formula 占位字面 `$x$` 无种子键）。

**未归一面（如实登记）**：骨架构造执行层（Web `ops.rs`
`md_source_for`、iOS `forgeMd`/`applyInlineSlash`）不在本线
文件面内，本批未改消费规格表——规格已是规范数据、执行层仍
各写骨架字面。双端执行细节差异亦未强行归一：空正文种子文
仅 Web 有写点（`editor.list_seed`/`callout_seed`，FS200 定形）、
iOS 代码围栏保真（语言标记/~~~）、有序列表起始号保真、
heading 多行折行（Web）vs 首行前缀（iOS）、路由集差异
（Web MD_BISTATE_ACTS 不含 paragraph / INLINE_ACTS 不含
formula，iOS forge/行内集含之）。`kind` 为数据分类、非执行
路由，规格不冒充路由单源。下一波次可让执行层消费
`SLASH_SOURCE_SPECS` 逐项收口，差异项须逐条裁定。

## 三、链接白名单 FFI 契约测试

`safe_http_url` 本已单源（core 实现，Web 直消费、iOS 经 FFI）。
本批补 ffi 契约测 `safe_http_url_ffi_contract`：15 例正/负对照
（http/https/mailto/相对/锚点放行，javascript/data/vbscript/
file/tel/制表符混淆置空），并逐例断言 FFI 面 == core 面，
防 FFI 层日后加第二份规则分叉。同批另加
`looks_like_math_ffi_contract`（14 例 + FFI==core 逐值）与
`slash_specs_json_ffi_contract`（JSON 与 core 两表逐项逐字段
相等 + 旧漂移 act 名 `mathInline` 负对照 + hashtag 落位）。

## 四、断言与门禁改判账

新增断言（带负对照、接入现行门禁）：

- core `slash_spec` 三测：表形（25 项/分组/act·oid·title_key
  唯一，篡改副本造重复判假负对照）、项序全序快照 + 查表
  未命中 None、源码模板（kind/shape 值域封闭、两表同序对齐、
  骨架抽锁、种子键负对照）。
- ffi 三契约测（见上）+ checksum 表 +2。

既有锁改判（机制变更同批、判据意图不变）：

- verify_rustweb §68：改读 core `SLASH_SPECS`（计数/条目/落位
  不变）+ render 消费接线与图标映射锁；§83 公式项锚由旧表
  字面 `act: "formula"` 改 `c.act == "formula"` 套用条过滤。
- i18n 深检引用面补 core `slash_spec.rs`（斜杠文案键本体迁
  规格表，否则 slash.* 50 键误判僵尸）。
- verify_ios：[6] checksum 35 项文案、I4 改判 core 存键 +
  FFI 派生、MG167 改判单源、SL166 标题图标锚改 iconName
  单点、HT224-1 改判 core 条目 + 图标映射、RD253-8 由双表
  比对改判单源契约（core 25 三元组/标题键序 + 双端消费接线
  + 旧表零残留）、DB208-4 计数 33→35。

## 五、验证账（本机实测）

- `cargo test -p moment-core -p moment-ffi`：全绿（core lib
  90 测含 slash_spec 3 测；ffi lib 14 测含三契约 + checksum）。
- Web 构建：`build.sh` 生产旗标 dist ready，wasm 4,407,020 B
  ≤ 预算 4,407,296 B（余量 276 B；构建树含并行线在途改动，
  合流后须复测）。
- `verify_rustweb.sh`：本线相关节全绿（§68/§83/体积/i18n
  slash 键）；全门未 ALL PASS——仅剩 13 条 `perm.item_*`
  僵尸键红，属并行卫生线在途面（本线首跑即在、与 C1 无关，
  动态拼键 `perm.item_` + token 的认领面待该线收口）。
- 探针（本地 dist + serve_headers 8096，Chromium headless）：
  `probe_char_slash_items` **35 绿 6 红**，与基线逐项相同
  （红 = heading1/2/3、quote、todo 骨架空格被首字吞 5 项 +
  link 落点 1 项，本线不修、未新增、未掩盖）；
  `probe_md_bistate` **26 绿 ALL PASS**。
- iOS 静态核实（本机无 iOS 编译）：改判锁判据逐项模拟跑通
  （[6] bindings/ffi checksum 35 项双向相等、DB208 计数 35、
  I4 25/25 键 + 派生接线、MG167 单源、RD253-8 25 三元组、
  HT224-1、SL166 字形单点）；Swift 文件行数
  MomentHomeDerive 978→923、SlashCmds 208→275，均 ≤1000。

## 六、iOS 待 tree 出包项

1. `build-app2.sh` 全量构建（新 bindings + 两 Swift 文件真编译，
   R23 类型检账待 tree 回填）。
2. `verify_ios.sh` 静态段全量（本线改判锁 [6]/I4/MG167/SL166/
   HT224/RD253/DB208 在 tree 实跑判读）。
3. smoke 出包门 + 装机判读：斜杠面板 25 项序/图标/最近使用、
   首页摘要公式剥除（`$x$`/`$文字$`/`$5 和 $6` 三形）。

## 七、遗留

- 执行层骨架构造未消费 `SLASH_SOURCE_SPECS`（见二、未归一面
  清单），下一波次逐项收口并裁定双端细节差异。
- `docs/WORKFLOW.md` 4.4「33 项」文案待协调者收口改 35
  （该文自述项数以契约表为准）。
- wasm 预算余量仅 276 B（合流树口径），合流构建后复测；
  若并行线增量推超，按 §8 归因续加或再瘦身。
- `perm.item_*` 13 僵尸键红归并行卫生线，合流前须清零
  才有 verify_rustweb ALL PASS。

# 公式内容门控放宽（feat_math_gate_loosen）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-30 15:40 裁定：行内公式内容门控放宽，**纯字母词形也渲染**——明知与原版门控分叉、明知成对 `$词…$词` 误判面，仍裁定放宽。本批即斜杠菜单线报告（`fix_slash_menu_new_items.md` 第八节）留裁项的落地。基线 = 斜杠线尖 `f1b11aa7`，随 0.9.85 与斜杠线同车合流；未推送、未出包。

## 一、新谓词全表（core `looks_like_math_expression`）

trim 后非空，满足任一条即认定为公式（旧规各条逐项保留，仅新增第 2 条）：

| # | 认定条 | 沿革 |
|---|---|---|
| 1 | 单个 ASCII 字母 | 旧规（第 2 条子集，保留逐项对账） |
| 2 | **整串全由 Unicode 字母构成**（拉丁 / 希腊 / CJK 等，`char::is_alphabetic`） | **2026-11-30 用户裁定新增，与原版有意分叉** |
| 3 | 含 `\` + ASCII 字母（命令） | 旧规 |
| 4 | 含数字 | 旧规 |
| 5 | 含 `^ _ { } = + - * / < >` 之一 | 旧规 |
| 6 | 含希腊字母（α-ω / Α-Ω） | 旧规（第 2 条部分覆盖，保留） |

边界（逐项写入谓词注释与测试，超出此界不扩）：

- 整串须**全**字母：含空格即出局——`$hello world$`、`$a b$` 仍不认定（空格短语不是词形）；
- 纯标点不认定：`$!!!$` 仍字面；
- 空内容 / 空定界不认定：`$$` 不成式；
- 未闭合定界仍走原降级：`$abc` 保持字面（切分层口径未动）；
- display `$$…$$` 本不经内容门控，未动。

## 二、落点（三面同规，逐面验）

门控谓词全仓共三处同规实现，本批三处同步落第 2 条，不留无声分叉：

| 面 | 位置 | 角色 | 验证 |
|---|---|---|---|
| core 本体 | `crates/core/src/mathml.rs` `looks_like_math_expression` | 渲染门控：`has_math_syntax`（`md_classify`）+ `split_math`（`parse_inlines`）共用；原生经 FFI、Web 经 `blocks.rs` 直调 core——**渲染面双端一处生效** | core 单测全表（见第四节） |
| Web 摘要移植 | `apps/web/src/list.rs` `looks_like_math` | 首页列表摘要纯文本剥除（`strip_math_inline`：像公式才剥 `$`）——自有移植，非 core 直调，故同口径同步改 | 新增 `math_gate_tests` 单测（剥 / 不剥全表） |
| 原生摘要移植 | `apps/ios/app/MomentHome.swift` `stripLooksLikeMath` | 首页摘要剥除的 Swift 同规移植（`allSatisfy({ $0.isLetter })`） | verify_ios [167] MG167 源锁 + `swiftc -parse` 零诊断 |

若只改 core 本体：`$abc$` 在编辑器渲染成公式，但双端首页摘要仍把 `$abc$` 当普通文本保留 `$`（与 `$x$` 被剥除的既有口径分叉）——故两移植面必须同批。

占位口径不变：斜杠行内公式无选区占位仍为 `$x$`（SL166-1 锁不动）——插入即渲染的确定性口径不依赖放宽面；`$文字$` 经放宽现亦过门控，属裁定的自然结果，非占位回退。`MomentEditorModel.swift` 占位注释与 verify_ios SL166-1 注释均已加改判注（前提变更、锁值不动）。

## 三、已接受的误判面（裁定接受，写明备查）

放宽后，正文中成对出现的纯字母 `$…$` 将被认作公式渲染，例如：

- 「代号 $abc$ 保密」→ `abc` 成行内公式段（本批 `split_plain_letters_math_by_ruling` 锁定的正是此形态）；
- 英文正文里以 `$word$` 强调或引用的纯字母词形会成式；文中两个 `$` 恰夹住一段纯字母文本（如 `$abc 和 $def` 不触发——中间含空格与汉字；触发须两定界符间恰为全字母串，如行文写出 `$abc$def$` 类连排形态）时，第一对即按公式切分。

以上为用户明知并接受的代价；含空格的短语、金额数字式（`$5 和 $10`，旧规数字条本就认）不受本批影响。

## 四、改判台账（旧锁逐项改判、无一直接删除）

| 旧锁 | 原判 | 改判后 |
|---|---|---|
| core `gate_plain_letters_not_math`（mathml.rs） | `abc` / `$abc$` 不算公式 | 更名 `gate_plain_letters_math_by_ruling`：正例全表（`abc` / `$abc$` / `$jdjdjdj$`）+ 边界负例（空格 / 纯标点 / 空定界） |
| core `gate_expression_heuristic` 中 `"the"` 负例 | 纯字母词不认 | 翻正例，并加希腊字母串 `αβγ`、CJK `文字` 正例与 `a b` / `!!!` 负例 |
| core `split_plain_letters_plain`（mathml.rs） | 「代号 $abc$ 保密」整段字面 | 更名 `split_plain_letters_math_by_ruling`：切出 `Math(abc)` 段 + 含空格词组整段字面负对照 |
| core `slash_math_placeholder_contract`（md.rs）「与原版逐项同规」段 | `$jdjdjdj$` / `$abc$` / `$文字$` 为 None | 改判为新谓词全表锁：三者 Rich（`$abc$` 含 dump 形态）、旧规 `$a-b$` / `$3$` Rich 回归、新增 `$hello world$` / `$!!!$` None 负例；注释记裁定与日期 |
| verify_ios SL166-1 注释前提 | 「CJK 占位过不了门控」 | 加改判注：门控已放宽、占位口径与锁值不动 |
| `MomentEditorModel.swift` D2 占位注释前提 | 同上 | 同上改判注 |

## 五、断言与验证

- `cargo +1.99.0 test --workspace`：**297 passed / 0 failed**（基线 296；+1 = Web `math_gate_tests` 新增一条，改判测均为更名 / 扩表、计数守恒）。
- **负对照实测**：摘掉 core 第 2 条 → 恰红 4 条（`gate_plain_letters_math_by_ruling`、`gate_expression_heuristic`、`split_plain_letters_math_by_ruling`、`slash_math_placeholder_contract`），余 61 条 core lib 测全绿；还原复绿（65/65）。
- verify_ios：**955 ✓ / 6 ✗**，6 红与基线逐字同集（ipa / Assets.car / 开屏产物 ×2 / 产物语言包 / SG49-4，均为无产物环境红）；新增 **[167] MG167** 两项 ✓（MG167-1 三移植面同规锚点、MG167-2 改判锚点防无声回滚）；汇总行已续 [167]。MG167 负对照实测：将 Swift 面放宽条改坏 → 恰红「swift home gate port not synced」一条。
- verify_rustweb：**190 ✓ / 14 ✗**，14 红全为 dist 缺失环境红、与斜杠线尖基线同集，§45 ✓，零新红。
- Swift 两文件（MomentHome / MomentEditorModel）以 Swift 6.4.2 + iPhoneOS 27.2 SDK `swiftc -parse` 零诊断。类型级构建与 tree 冒烟留 0.9.85 组版段。

组号沿革：本组自编 **[167] MG167**（[166] 为斜杠线 SL166、本线基线已含），组版合流时汇总行组表已在本线续至 [167]，合流按实树对账。

## 六、装机目检格（随 0.9.85 装机）

- [ ] 段落手打 `$jdjdjdj$`（第八节截图同串）→ 失焦渲染为公式图（非原文外露）；点回该段可编辑字面；重开备忘仍渲染。
- [ ] `$abc$`、`$文字$`、希腊字母串 `$αβγ$` 同路渲染。
- [ ] 负例面：`$hello world$`（含空格）、`$!!!$`（纯标点）、未闭合 `$abc` 失焦保持字面原文。
- [ ] 首页列表摘要：含 `$abc$` 的备忘摘要中 `$` 已剥除（与 `$x$` 同口径），含 `$hello world$` 的摘要保留原文。
- [ ] 旧规回归抽查：`$E=mc^2$`、`$\frac{1}{2}$`、价格式 `$5 和 $10` 呈现与 0.9.84 一致。

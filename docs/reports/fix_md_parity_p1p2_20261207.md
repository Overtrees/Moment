# MD 预览双端对齐 P1/P2 四项根治（2026-12-07）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-07）
> 结论状态：现行
>
> 适用端：iOS 原生 × Rust Web。立项依据：编辑页 MD/UIUX 排查报告
>（2026-12-07，工作区交付件、未入仓）§四 P1-1/P1-2/P2-3/P2-4；用户
> 同日裁定「P1 按建议对齐 / 复用单源 / 按行为规范根治」。

## 一、背景

编辑页 MD 预览全面排查（语法矩阵 + UI/UX 矩阵）结论：语法层完好
（`cargo test -p moment-core --lib` 86/86、60+ 手工样例全过），
缺陷集中在两端行为不等价四项。本次逐项对齐到 Web 口径，且每项
都以「同一真源」而非「本地另写一份」落地。

## 二、四项改动

### P1-1 脚注双向可点（iOS 对齐 Web `<a href="#fn">`）

| 面 | 旧 | 新 |
|---|---|---|
| 正文 `[^n]` | 上标数字、无链接 | `_link: "mnfn:<ref_id>"` + `footRef`/`footDef` 两 run 键 |
| 脚注 `↩` | `Text` 视觉盒（注释自认"跳转存疑"） | `Button` → `MdAnchorRegistry.scrollToRef` |
| 落点 | 无 | 定义侧 window frame / 引用侧字符级行矩形 |

实现要点：

- `Marks` 新增 `footRefKey` / `footDefKey`（`NSAttributedString.Key`），
  只在 `MdRender` 产出的串上打标，编辑面 `runs(from:)` 回读不消费。
- `MdAnchorRegistry`（`MomentMdViews.swift`）与 `MdDisplayRegistry`
  同模式：承载 `make/update/dismantle` 驱动登记/注销，不新挂钩子。
- 引用侧定位不退化为块级：在承载串内按 `footRefKey` 反查字符区间，
  `layoutManager.boundingRect` 折算行矩形，与 Web 锚点同精度。
- 滚动面单源 `HostScroll`：沿 superview 链找外层 `UIScrollView`、
  排除 `UITextView` 自身（其 `isScrollEnabled=false` 但仍是
  `UIScrollView` 子类，不排除会滚错对象）；自检驱动
  `UITestScrollAnchor` 同步改调该单点，此前两份链查找合并为一。

### P1-2 代码块横滚（iOS 对齐 Web `pre`）

`Code` 分支改 `ScrollView(.horizontal)` + `fixedSize(horizontal: true,
vertical: false)`：不折行、超宽横滚；背景/边框/内距留在容器上，
与 `pre { overflow-x:auto; white-space:pre; padding:12px 14px }`
盒模型一致。轻点仍由预览根 `SpatialTapGesture` 承接回编辑态。

### P2-3 链接协议白名单（复用 core 单源，不写第二份规则）

- FFI 新增 `safe_http_url(url) -> String`，直接转调
  `moment_core::safe_http_url`；bindgen 0.28.3 重生三件回拷，
  契约表补 `60498`（其余 32 项逐值不变）。
- iOS 新增 `MdRender.openLink(_:via:)` 单点：先过白名单，空串
  即拦下并记 `MD link blocked scheme=`；段落组/表头/表体三处
  消费全部改走该单点。
- 判定面与 Web `blocks.rs` 六处消费同源（http/https/mailto/相对
  放行，其余 scheme 置空）。

### P2-4 斜杠表双端统一

- act/oid/ty：`mathInline`/`inline_math` → `formula`/`inline_formula`；
- 项序：`mathBlock` 自 `codeBlock` 后移至 `strikethrough` 后，24 项
  与 Web 表逐位一致；
- i18n：改用 `slash.formula`/`slash.formula_sub`（Web 同键），删除
  仅 iOS 消费的 `slash.math_inline` 两键（五语各 2 行）；
- 执行面：`applyInlineSlash` 两分支、`inlineActs`、`wrapPre`、
  UI 测试 act 字面共 7 处同步；
- 防漂移：`verify_ios.sh` 新增 RD253-8，直读两端源逐项比对
  act/oid/ty 三元组与标题键序列（icon 为平台映射差异，不入判据）。

## 三、门禁

| 门 | 结果 |
|---|---|
| `cargo test --workspace` | 全绿（core 86 + ffi 10 + 各 crate） |
| `cargo test -p moment-ffi` | 10/10（checksum 契约含新项） |
| `verify_ios.sh` | 源码面全绿；产物面两项待重建（见 §四） |
| `verify_rustweb.sh` | 源码面全绿；dist 缺失项为本机未构建 |
| Swift `-typecheck`（全模块） | 0 error（widget 主入口按 target 排除） |
| `verify_docs.sh` | 见提交前复跑 |

弱断言纪律：新增三条 J20 断言合为一个 python 精确普查（分段取 +
逐项含取），PD73 存量 PRES 1403 < 帽 1408、CNT 386 < 406，零增量。

## 四、未验证 / 待办

1. **产物面**：`verify_ios` 的「ipa 内缺 weather-keys.json」与
   「产物语言包与 Web 源不一致」只能由重新出包解决（本次已重建，
   见交付说明）。
2. **真机行为**：脚注滚动落点、代码块横滚手势、`mnfn:` 拦截在
   Linux 无模拟器，未做像素级验证；判据列为装机自检：
   - 点 `[^1]` → 视口滚到脚注条顶部（留 12pt）；
   - 点 `↩` → 视口滚回正文引用点所在行；
   - 长代码行不折行、可横拖，点击仍回编辑态；
   - `[x](javascript:alert(1))` 点击无反应且 Diag 有
     `MD link blocked scheme=javascript`。
3. **P3 边界已另行根治**：行末 `\` 字面、`$5 和 $6` 误判、Callout
   标题恒中文、`==` 误高亮四项已按用户同日裁定改判为「不留尾巴」，
   见 `fix_md_parity_p3_20261207.md`（本文写作时仍为边界）。

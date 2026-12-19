# IPA 包体积审计（188 / 189 / 190 三版）

状态：证据（已交付，只读审计，未改产品码、未重出包）。
> 结论状态：现行

用户 2026-12-19 10:49 派单：排查包体积为什么又大了、是否还有压缩空间。数字全部实测（`unzip -l` / zip 中央目录 / `llvm-size -m` / `llvm-otool -l` / `llvm-nm` + `swift-demangle` 对 190 未剥离件 `rust/apps/ios/app/build/Moment.unstripped` 的符号地址差分归因）；估算项逐项标注「估算」。

## 一、结论先行

- 增长全部来自主可执行文件 `Payload/Moment.app/Moment`，资源三版逐字节同量级（Assets.car 三版 sha256 相同，`b927603c…`）。无嵌入框架、无 PlugIns，单 arm64 切片（App Thinning 无额外收益）。
- 189→190：IPA +61,836 B（+1.02%），可执行文件未压缩 +118,736 B，其中 `__text` +91,376 B、Swift 元数据 +12,056 B。实测归因：线 AE `PdfDrawMd` 函数 23,176 B、线 V 网格左滑三类型 24,484 B，两项占 `__text` 增量 52%；其余约 43,700 B 分布在 S/U/W/Z/AA/AC/Y/AD/AH 各线产品改动与 Rust `export_md.rs`（+730 行）。
- 压缩空间（估算合计）：IPA 层面约 350–700 KB（约 6–11%），排序见 §五。最大三项：MathJax 定制裁剪、Rust iOS profile 改 `opt-level="s"`、Swift 全模块优化（WMO）。

## 二、逐包文件账（实测）

IPA 总量：188 = 5,990,073 B；189 = 6,047,720 B（+57,647，+0.96%）；190 = 6,109,556 B（+61,836，+1.02%）。

| 文件 | 188 未压缩 | 189 | 190 | 189−188 | 190−189 | 190 zip 后 |
|---|---:|---:|---:|---:|---:|---:|
| Moment（主可执行） | 9,412,353 | 9,529,873 | 9,648,609 | +117,520 | +118,736 | 4,641,581 |
| Assets.car | 802,040 | 802,040 | 802,040 | 0 | 0 | 766,842 |
| mathjax-svg.js.deflate | 615,354 | 615,354 | 615,354 | 0 | 0 | 615,310 |
| lang/*.json（5 份合计） | 170,484 | 170,268 | 170,452 | −216 | +184 | 51,859 |
| MomentSplash-*-vector.json（2 份） | 71,139 | 71,139 | 71,139 | 0 | 0 | 23,012 |
| 其余（Info.plist/strings/appintents 等） | 21,220 | 21,220 | 21,220 | 0 | 0 | — |
| **未压缩合计** | **11,092,590** | **11,209,894** | **11,328,814** | **+117,304** | **+118,920** | — |

可执行文件 zip 压缩比三版恒 0.48，故 IPA 增量 ≈ 可执行未压缩增量 × 0.52。lang JSON 每份 ±40 B 为版本串 churn，非内容增长。

## 三、Mach-O 段账（实测）

段大小三版：`__TEXT` 8,486,912 → 8,601,600 → 8,699,904；`__DATA_CONST`/`__DATA`/`__LINKEDIT` 三版逐字节不变（245,760 / 311,296 / 492,001）。增长全部在 `__TEXT`（页粒度）。

| 节 | 188 | 189 | 190 | 189−188 | 190−189 |
|---|---:|---:|---:|---:|---:|
| __text | 6,886,480 | 6,985,236 | 7,076,612 | +98,756 | +91,376 |
| __swift5_typeref | 495,215 | 501,195 | 510,787 | +5,980 | +9,592 |
| __cstring | 167,038 | 170,302 | 171,278 | +3,264 | +976 |
| __const（双段合计） | 445,860 | 449,676 | 453,236 | +3,816 | +3,560 |
| __swift5_fieldmd | 38,040 | 38,788 | 39,452 | +748 | +664 |
| __swift5_reflstr | 23,637 | 24,382 | 25,054 | +745 | +672 |
| __swift5_capture | 33,928 | 34,728 | 35,192 | +800 | +464 |
| __unwind_info | 104,356 | 104,604 | 108,696 | +248 | +4,092 |
| __eh_frame | 271,796 | 273,024 | 273,492 | +1,228 | +468 |
| Swift 元数据合计（__swift5_*+__constg_swiftt+__swift_as_*） | 636,572 | 645,533 | 657,589 | +8,961 | +12,056 |

符号表：`llvm-objcopy --strip-all` 已执行（build-app2.d/10-tail.sh，2026-12-15 落地），包内仅剩动态符号 2,169 个（188: 2,152；189: 2,154），本地符号已剥。`__LINKEDIT` 492,001 B 构成（190 实测）：代码签名 75,425、function starts 59,640、dyld 绑定/导出信息、动态符号表与字符串表。未剥离件 18,984,944 B，strip 已省约 9.3 MB，不再有大额 strip 空间。

编译选项现况（实测源码）：

- Swift：`swift-frontend -Osize`（build-app2.sh COMMON），10 段分段编译、**未开全模块优化（无 `-wmo`）**；链接 `-Wl,-dead_strip` 已开。
- Rust：`--profile ios` 继承 release（opt-level 3）但 `lto=false`、`codegen-units=16`（Cargo.toml 注明 fat LTO bitcode 与本机 lld 18 版本不匹配）；`panic` 未设（默认 unwind）。
- SQLite：rusqlite bundled，FTS5 trigram 在用（storage/src/lib.rs），不可删 FTS5。
- IPA 打包：`zip -qr` 默认压缩级。

190 `__text` 构成（未剥离件符号地址差分归因，实测）：

| 构成 | 字节 | 占比 |
|---|---:|---:|
| Swift 应用 + 标准库胶水 | 2,893,648 | 40.8% |
| Rust（moment_core 902,504 / moment_storage 308,308 / moment_ffi 293,648 / core+alloc+std 约 346,000 / 其余） | 1,967,644 | 27.7% |
| SQLite C | 635,448 | 9.0% |
| Swift outlined | 330,764 | 4.7% |
| 桥核心（BridgeCoordinator/Tools/Transport 等） | 219,612 | 3.1% |
| PdfDrawFlow（含 AE DrawMd 扩展） | 78,828 | 1.1% |
| 线 V 网格左滑三类型 | 24,484 | 0.3% |
| 其余 C/ObjC/blocks | 约 942,548 | 13.3% |

景文件与桥测试面在生产包内为 0 字节（`MomentSim*`、`BridgeUITest*`、`ExportProbe*` 符号零命中）：`MOMENT_SIM_SCREENSHOTS`/`MOMENT_BRIDGE_TESTS` 旗隔离 + dead_strip 双重成立，12-17 答复「景文件不进生产包」经符号账复证。

## 四、增长归因

### 190 相对 189（__text +91,376）

实测两项（190 未剥离件符号账）：

- 线 AE `MomentExportPdfDrawMd.swift`（新文件 955 行）：其 20 个函数合计 23,176 B。
- 线 V `MomentHomeGridSwipe.swift`（新文件 632 行）：`GridCardSwipeState` 4,376 + `MultiGridCardFace` 11,172 + `GridPanBridge` 9,252 = 24,484 B（同文件 ListView 扩展与 MultiSelect 改动另计入分布项）。

其余约 43,700 B（估算，按源码 diff 分布）：Rust `export_md.rs` 标准形改写 +730 行（AE 核心面）；线 S 面板焦点重试链（PanelFocus 改写）；线 W 上推双层修复（CaretFollow +153 行、RunLayoutFill 新文件、LibraryWatchdog 拆分 8,904 B）；线 U/AA 网格公式与平滑（HomeListRows、DuoRail +168 行）；线 Z/AC/AD/AH 栏形态与双列（DuoRail、SubpageLayout +125 行、Settings +176 行）；线 Y 产品单源修复（commit-form 发射、refocus 重发）；线 V 列表侧（MultiSelect +149 行）。Swift 元数据 +12,056 B 随新增类型/字段增长（typeref +9,592 为主），与代码增量同源。

### 189 相对 188（__text +98,756）与 12-17 答复对账

12-17 答复（用户问「怎么感觉包变大了」）：合流树本地包 6,039,457 B 较 188 大 49,384 B，归因 B3 双端 511 处 L1 `src` 字符串、导出下沉 core/FFI、线 G/H/N/X 修复代码，并承诺出包时报分项账。本审计补齐该分项账并核对：

- `__cstring` +3,264 B：B3 `src=` 字符串常量实证，归因成立。
- `__text` +98,756 B：导出下沉（core 新增 4 HTML 函数 + FFI +5，ffi crate +172 行）与 G/H/N/X 修复代码、Swift 绑定面（UniFFI 生成代码随 API 面增长）。
- 最终 189 包 6,047,720 B，较当时本地估算 6,039,457 B 再多 8,263 B（合流后 B 类门禁与线 R/S 后续提交入包），当时口径「最终以剥离后分项核账为准」已由本账兑现。

两版增量同型：每版约 +118 KB 未压缩（IPA 约 +60 KB），来源为当版新功能/修复代码 + 随附 Swift 元数据，资源侧零增长。无异常增长（无整库误入、无景文件泄漏、无架构重复）。

## 五、压缩空间（逐项：手段 / 预计节省 / 风险与验证）

节省量以 IPA 压缩后字节计（可执行文件按 0.52 折算）；标注「实测」的为本审计已跑对照，其余为估算，落地前须单项实测。

| # | 手段 | 预计节省（IPA） | 风险与验证 | 影响真机行为 |
|---|---|---|---|---|
| 1 | MathJax 定制裁剪：现为 mathjax-svg 全量包（JS 原始 1,819,747 B → deflate 615,354 B，含 TeX+SVG+mhchem）；按应用实际 TeX 包需求定制构建（去 mhchem/autoload 未用扩展、fontCache 口径核对） | 120–250 KB（估算） | 中：公式渲染回归面。验证：公式探针全集 + 导出 PDF 公式页像素对照 | 仅公式渲染面，验证后无差异 |
| 2 | Rust iOS profile 改 `opt-level="s"`（现继承 opt 3）：Rust __text 1,967,644 B 的 5–12% | 50–115 KB（估算） | 低–中：Rust 热路径为解析/导出/存储，非逐帧路径。验证：双 profile 构建比大小 + 导出/搜索探针 + 冷启计时 | 性能面需量测背书 |
| 3 | Swift 全模块优化 `-wmo`：现 10 段分段编译无 WMO；WMO 跨文件内联/特化/死消除，Swift 面约 3.22 MB 的 2–5% | 35–85 KB（估算） | 中：构建时长与内存上升、特化行为变化。验证：整档门禁 + 模拟器全景 + 真机终判清单 | 编译期优化，行为等价须门禁证明 |
| 4 | Assets.car 源图量化：legacy 三母版（any 202,529 / dark 123,530 / tintable 86,161 B 源 PNG）+ 图层栈 background-light 139,884 B，pngquant/中值去噪加深；car 内五大 ISTC 块合计约 781 KB | 60–150 KB（估算） | 低：图标视觉。验证：主屏图标像素差分 + 模拟器三外观截图 | 仅图标像素 |
| 5 | Rust `panic="abort"`（iOS profile）：省 Rust 份额 unwind 表（__eh_frame 273,492 + __gcc_except_tab 96,216 的 Rust 约 28%）与 landing-pad 代码 | 40–75 KB（估算） | 中：UniFFI 0.28 生成层靠 catch_unwind 把 panic 转 FFI 错误，abort 后 Rust panic 直接终止进程。验证：panic 路径审计 + FFI 错误面探针 + 全门禁 | 异常路径行为变化，须用户裁定 |
| 6 | 去 function starts：`LC_FUNCTION_STARTS` 59,640 B | 约 30 KB（估算） | 低：影响崩溃回溯地址定位精度（包内本无 dSYM，未剥离件本地归档可补）。验证：崩溃日志符号化抽查 | 无运行时行为影响 |
| 7 | Swift 反射元数据裁剪：`__swift5_fieldmd` 39,452 + `__swift5_reflstr` 25,054 等约 65 KB | 约 30 KB（估算） | 中：Mirror/反射消费方（Diag 视图、Codable 旁路）须逐个核。验证：反射消费方清单 + 全门禁 | 潜在反射面 |
| 8 | SQLite 编译裁剪：bundled 默认面中未用模块（RTREE/GEOPOLY 等，FTS5 trigram 在用不可删） | 10–30 KB（估算） | 低：验证 `PRAGMA compile_options` 对账 + 搜索探针 | 无（未用模块） |
| 9 | IPA zip 升 `-9`：实测 190 重打包 6,109,556 → 6,098,418 | 11,138 B（实测，0.18%） | 无：标准 deflate，安装兼容不变 | 无 |
| 10 | 桥核心 219,612 B：MCP 桥为生产功能（配对后 agent 调用），移除即功能裁剪 | 约 115 KB（估算） | 产品裁定项，不建议以体积为由移除 | 功能面，须用户裁定 |

合计（不含 #10 产品裁定项）：约 350–700 KB，约占 IPA 6–11%。无单项银弹：当前构建已在 -Osize + dead_strip + strip-all + 单架构 + Assets.car 瘦身（2026-12-15）的高位，剩余空间以编译档位（#2/#3）与资源定制（#1/#4）为主。

## 六、建议下一版落项

1. **#9 zip -9**：一行改动、零风险，本版后立即落。
2. **#2 Rust opt-level="s"**：单变量实测（双构建比大小 + 导出/冷启量测），达标即落。
3. **#1 MathJax 裁剪**：先盘点应用实际 TeX 扩展使用面，再定制构建，公式探针锁行为。
4. **#4 图标量化**：源图量化 + 像素差分门，顺带复核 legacy 母版与图层栈双轨的必要性（部署目标 17.0 下 legacy 仍需）。
5. **#3 WMO**：单独立项评估构建时长与门禁成本，收益确认后再落。
6. **#5 panic=abort、#6 function starts、#7 反射元数据**：收益中等、行为面需裁定，排在前五项实测之后再定。

体积门禁建议：出包固定包增 IPA 分项大小账（主二进制/Assets.car/mathjax 三项与上版差值），单版增量超 150 KB 未压缩须逐项归因入 release 文档——本审计表式可直接复用。

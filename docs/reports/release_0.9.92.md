# 0.9.92 发布报告（build 119）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


## 一、本版内容（公式机制整替单线）

单线合流 refactor/math-jsc-svg（基线 main 88eb7fdc / 0.9.91），fast-forward 零冲突。
组号 [65]–[189]（[183] 退役为存根回声、[189] 新立）；构建文件 70；场景名集 29 不变
（math_capture_probe 同名改指新链）。

| 线 | 内容 | 组 |
|---|---|---|
| refactor/math-jsc-svg | 公式成像机制整替：WKWebView 快照链整类退役 → JavaScriptCore + MathJax 3.2.2（SVG 输出）+ 原生 SVG 子集栅格（CGPath + CoreText 文本兜底）；行内/块级同换（用户 2026-12-01 08:55/08:56 双裁，阶段门六门逐门过） | MJ [189]，[183] 退役 |

- 新四文件（按作用独立成文件）：MomentMathEngine.swift（JSC 渲染面 + 裸 `&` 入链归一化）、
  MomentMathSvgRaster.swift（SVG 原生栅格面）、MomentMathStore.swift（store 适配面，entries/peek/
  验墨/看门狗骨架保留）、MomentMathViews.swift（块级呈现面）；MomentMdViews.swift 瘦身 2264 → 1163 行。
- 旧链退役零残留：托管 WKWebView 承载系、三面级联捕获（snap/full/draw）、裁切几何、JS 量测、
  块级 MdMathView/MathWebView/MathHeightBox、MathCaptureProbe 因子格探针、`renderMathml` 的 iOS
  调用点——五文件 grep 判据恒 0（MJ189-3 续锁）。
- 资产：mathjax-svg.js 1,819,747 B（mathjax-full 3.2.2、AllPackages + SVG 输出 fontCache=local +
  liteAdaptor，与门二语料验证配置逐项同值），sha256 `899e4d23711a02eb5137a574cfb949b430e55cc9e11978971bdd64a191b22379`，
  构建拷入 .app/mathjax/（包内实读 sha 一致）。
- 门五本地全验四账（摘要，详 refactor_math_jsc_svg.md）：语料 111 条全量复跑同渲 98 / 同败 10 /
  变更 3、零失败；逐文件 primary 真类型检 8 文件零 error；新组 [189] 全绿 + 负对照四项恰红；
  本地 verify 1065 ✓。
- **E0 数据层零变更**：文档/备份 ZIP/导出只承载 tex 原文，公式图为内存派生缓存、成像链零回写；
  core 切分/门控与 `render_mathml` 源码逐字保留（iOS 仅停调、Web 仍用），bindings 与 FFI 导出面
  不动。存量笔记装机后数据不动、仅呈现层按新排版重渲（换貌已随裁定 A 接受）。

## 二、冒烟与产物（tree 全量，smoke_ios.sh）

- cargo：**312 passed / 0 failed（22 suites）**（单独复跑计数）。
- verify：**1065 ✓ / 0 ✗，组 [65]–[189] ALL PASS**（与组版预期逐项对上：0.9.91 基线 1062
  + [189] 新立 9 − [183] 退役 6 = 1065）。
- 组版修复：**零笔**（合流 fast-forward、构建一次通过，无代码改判）。
- 环境账一笔（非代码问题）：首跑 cargo 红一条 `avatar_tests::bomb_package_imports_via_staging`，
  定罪为 tree /data 写满（`StorageFull code 28`；新 worktree 构建使 /data 83% → 96%）——本线零
  Rust 改动、与失败面无关。按自决口径清 tree 可再生内容 **4.9G 列账**：Moment-release-0990 的
  rust/target 2.9G + 主克隆 Moment 的 rust/target 2.0G（均构建产物，不动源码克隆/git 历史/
  用户数据），/data 回 71%（5.8G 空闲）后重跑全绿。
- ipa：13,911,120 B，md5 `36b4bfc39be4bc3ec1f73153fb337ec4`（分片拉取与 tree 原件双向一致）；
  包内实读 **0.9.92 / build 119 / com.canopies.moment / MinimumOSVersion 17.0**、无 PlugIns、
  mathjax 资产在位。落 ~/workspace/your_files/Moment-0.9.92.ipa。较 0.9.91（13,274,993 B）
  增 636,127 B（MathJax 资产 1.82MB 入包、旧捕获链代码退役相抵后的净增）。

## 三、装机判读序（门六，主线桥跑，未绿不宣布对应项收官）

- **① 公式探针三格（本版主判、置顶）**：跑 `math_capture_probe`（app 前台勿动）：
  生产格（唯一 tex 经新链 ready + ink>0 + ready 行 `via=jsc`）⇒ JSC 生产路定案；
  无宿主格（渲染前后窗口子树视图总数与网页视图数 delta == 0）⇒ 无承载泄漏面；
  度量格（ready 行 WxH/d 与 store 终态、SVG 度量自洽）。
- **② 公式五路 + 定界符七格 + 重进**：跑 `math_render_roundtrip`：五路独立门禁 +
  autoclose 七格 + reentry 重进格；run 总时 <90s、code 非 run_timeout
  （mathSettleMs 已改判 3000 新口径，实测回填见 ⑦）。
- **③ 普通语境 fresh 公式格**：打开一篇含**从未渲染过的新公式**的备忘（行内 + 块级各一），
  两路 ready、呈现正常——关闭 0.9.90 起「普通语境无 fresh 样本」的 unknown。
- **④ 存量换貌目检格**：开既有含公式笔记——字形换 MathJax TeX 字体、尺寸略增
  （门二量级：宽 +8~16%、高 +2~25%）、基线对齐正常、无错位/重叠；
  主线桥读截图 + 用户目检双确认。
- **⑤ 泄漏零残留格**：设置页左上角（0.9.91 泄漏点）与各页扫视无公式残影；
  渲染后窗口层级无公式链 WKWebView（与 ① 无宿主格同源互证）。
- **⑥ 明暗格**：切换深色模式 → 已渲公式按 dark 键重渲、currentColor 喂色正确、无白底/黑块。
- **⑦ 性能格**：含多公式备忘首开——首 ready 延迟（JSC init 首付）与整页全 ready 时长入账，
  回填 refactor_math_jsc_svg.md §3.7-2（与 0.9.91 旧链体感对比）+ mathSettleMs 3000 判读收口。
- **⑧ 0.9.91 结转格（顺延、不冒充已验）**：封面三相（`cover_bucket_direct`：落定/洪流/回首页，
  via=cover 对读）；滚动三档（`home_scroll_perf` 13/100/1000：fps≥50∧帧≥20、footprint 落定
  复读、SD 三步）；`recycle_bin_roundtrip` 结果补取（0.9.87 会话 runId `2523cf68-5867`，
  结果存设备端）；GC 场景 12 步复跑；BGBAND 三态/键盘两态、BGFILL fy 自洽、BGSEAM ok=1 回读；
  实况 `reason=system` 回读；权限页四景；空态三面；图片驻留逐出相 disk 全集回填；
  Web 对照探针（Simular Box 100/1000 档）。

## 四、bump 与合流

- bump：0.9.91 → 0.9.92、build 118 → 119（7f218632）。
- 合流：refactor/math-jsc-svg 三笔（52cac4b9 门一/门二、4fd480e4 门三、08df1017 门四/门五）
  fast-forward 合入；tree 同步走 git bundle 通道、冒烟先于推送。
- 合流尖：见 main 收口笔（本报告随收口笔合 main）。

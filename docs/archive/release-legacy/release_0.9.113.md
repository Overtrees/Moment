# 0.9.113 发布报告（build 140，现行版）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

## 一、本版内容

基线 `release/0.9.112` 尖 `04f414a5`。**紧急组版**：0.9.112 装机后用户先于 14:12 实报长篇备忘导出 PDF 直接报错（运行异常面板「PDF 导出失败」），14:25 再报短篇同样失败——现行 112 在用户手里 PDF 导出不可用。本版不等其余队列、先出修复：载荷为已收官的 PDF 定因修复线 + 组版追加的二分对照夹具。版本笔 0.9.113 / build 140 与本报告同笔落（D4 提交顺序不变量）。全量门禁按 R50 合流硬门在本机先行（静态段含普查面 + 文档门全绿才同步 tree），tree 冒烟四步合并跑一次（验证合并跑口径）。

| 件 | 内容 |
|---|---|
| PDF 导出失败根治 + 页底色（`fix/pdf-longdoc-settle-20261204` @ 9690382e → 合流笔 `8ecc62a8`） | 定因 proven（桥侧 Diag 与用户实报逐毫秒对齐）：`PdfMaker` 在 `didFinish` 回调内同步单读 `scrollView.contentSize`，该回调不保证首布局落定——读到 0 即落 `PDF make create failed: empty content size` 硬失败；短夹具布局恒早落定故冒烟/桥验从未覆盖，长篇必中、短篇在布局未落定时同样中（用户两报同源）。修法（机制替换）：量测改**落定等待**——挂窗前移后有界轮询（90ms/拍、上限 56 拍 ≈5s），宽高皆正且连续两拍等值才进原生成段；超时末值续行、恒零才落原失败行（AU54-4 两行保形）；决策记行加 `settle=<拍数>` 读数。同笔 (a) `pdf_bg_color` 根治：纯色页底唯一承载 body 内联色、打印面不做根背景传播——单篇根声明钉入 `--page-bg`（ctx 有效底色单点）+ @media print 壳背景规则（有背景图层时 `:has` 守卫让行、合并文档不定义变量不压平分段底色），新锁 PR234-9。探针补长夹具第二制（28 段长段落 + 引用/图片 + 尾标 todo），新检查 `pdf_long_made` / `pdf_long_pages` / `pdf_long_tail`，检查总数 57 → 60，新锁 PR234-7（落定等待，负对照实测）/ PR234-8（长夹具） |
| 二分对照夹具并入探针（组版追加笔 `9fe027f0`） | 承 fix 线报告 §3.2：(b) `pdf_text_body` 三缺（一级题 / 引言 / 图文说明，视觉在场、文本层独缺）经元素/字号/字重/颜色/位置/发射路径/包裹层/white-space 八轴普查**全轴证伪**、定因未闭合。本版把二分对照矩阵并入 export_probe：短夹具同文档同趟注入八个对照控件（甲 = h1 规格 28px/700 落 p 元素；乙 = h3 承 28px；丙 = h1 落 20px；丁 = blockquote 落正文 16px；戊 = 裸 div 正文规格；己 = 卡外 figure>figcaption；庚 = 卡外 span.itc-text；辛 = blockquote 内嵌 span），新检查 `pdf_text_controls` 首跑作**量测跑**（detail 回缺失集供二分判读，Diag 只记 `controlsMissing` 计数），检查总数 60 → **61**。新锁 PR234-10（夹具构造面）；改动文件以构建同款参数 primary 真编译零 error |

合流账：两笔均以 112 尖为基点、cherry-pick 干净入、无冲突。DOCS §三合流后重生成：reports 467 份 + archive 49 份（生成器逐字一致、文档门已验）。

## 二、组版与冒烟账

- **合流硬门终戳**：`MERGE GATE PASS head=148fa0e89e99a8ab9a76a9962405c84978316559 2026-12-04T06:52:56Z`（三检全绿：工作树干净 / STATIC ALL PASS（含普查面 [231][232] 与本版新锁组 [234] PR234）/ 文档门全 ✓——R50 第二验延续 112 首验的零登记遗漏）。
- tree 同步：增量 bundle（基点 = tree 现行 112 尖 `5a37cbe1`）分片传 tree，双侧 md5 `d3ecae9db18e1bdfb61d22ed32ee7169` 逐值一致；克隆 `/data/home/work/Moment-108` checkout `148fa0e8`、跟踪文件干净。令牌四查：开跑前 /data 余 1.9G 不达 2.5G 线 → 按已收口线清理规则回收 Web 批五工作树 `Moment-b5` 的构建产物（target 2.7G + dist + `/data/batch5.bundle`，逐目录核无在跑进程引用、工具链面未动，源码克隆保留）→ /data 余 4.6G ✓ / 根卷余 2.8G ✓ / 无同类进程 ✓ / 负载 0.42 ✓。
- tree 冒烟（2026-12-04，`smoke_ios.sh` 四步合并跑一次）：**四步全绿，`SMOKE ALL GREEN — 可出包`**——cargo test --workspace ✓ → FFI 重建 ✓ → ipa 构建 ✓ → verify_ios **ALL PASS**（含 [65]–[116] 组）。
- 产物：Moment-0.9.113.ipa（0.9.113 / build 140，bundle id com.canopies.moment），**14,642,555 B，md5 `b8997bca9707efd0312378c7888cc9c6`**，拉回 ~/workspace/your_files/、本地与 tree md5 逐值一致。

## 三、装机后待验清单

本版新增（第一判据在前）：
- **用户真机手验（第一判据）**：短篇与长篇备忘各点一次导出 PDF，均应成功出件（112 实报失败的两类各一）；原 14:10 失败长篇复导成功为长面终判。
- 浅色 export_probe 连跑 ≥3 次，**61 项**判读表分流：
  - `pdf_long_made` / `pdf_long_pages` / `pdf_long_tail` 全绿 + Diag `EXPORT pdf render path=print pages=1 settle=<小拍数>` → 长文档面闭合；settle 近上限（56）或长面红 → 按 Diag 失败行分流（恒零 = 布局未启查挂窗面；超时末值 = 布局慢查文档构成）。
  - `pdf_bg_color` 转绿（mode=#dae3f0、share 高位）→ (a) 闭合；仍红 → 壳绘画在打印布局不成立，升级 PdfMaker 纸面预填备选案。
  - `pdf_text_controls` 首跑量测：detail 缺失集与 `pdf_text_body` 原三段同趟对读，按四支判读——缺随**元素**走 → 生成侧标记面可修（打印面内根治）；随**规格**（字号/字重）走 → 样式面改判；控件全在、唯原三段缺 → 块构成/顺序面；控件与原三段同型缺 → 格式化器内在行为成立、自绘生成案升级待用户裁（成本/风险账见 fix 线报告 §3.3）。
  - 其余 57 项原口径回归不降为底线（`pdf_visual_body` 的「已办」OCR 阈值抖动按既有口径与文本层合看）。

0.9.112 存量顺延：PDF 打印效果手验（与本版手验合并）、手势页合并文案目检、回收页占用三查（打开一次 设置→回收站 停留，Diag `RECYCLE footprint` 对账）、头像全链手验面、标签全链、直角高亮四角像素终判、大计数折叠钮目检、P-06 VoiceOver 三面真机走查、手势页多选条目检。

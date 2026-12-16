# 背景图底部白带残存定界 + 承载结构重构（fix_bg_bottom_edge）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


基线：main `3a4efad6`（0.9.85，build 112）；分支 `fix/bg-bottom-edge`、worktree `Moment-bg-bottom`。不推送、不出包，随下一组版。

## 一、症状与证据

- 0.9.85 装机实报：设背景图的编辑页**底部仍有渲染异常**，屏幕最底部一条白带（用户标注箭头指向带区）。证据图 `161EC1EA-…-964C10C7….jpg`（1179×2556 @3x 全屏截图）。
- 分账排除：截图正文中的 `&;`/`/:` 碎片是键入的测试串、已裁定非缺陷，不在本线；BG170 模糊 + 自适应面纱在本截图观感正常，派生未动。

## 二、像素量测（定界起点，逐行扫描 + 列剖面两法互证）

| 量 | 值 |
|---|---|
| 照片内容下缘 | y≈2477px ≈ **825.7pt** |
| 其下白带 | 高 **≈26.3pt**，纯白 (255,255,255)、方差 0（带内非白像素仅标注箭头本体） |
| 顶部 | 照片达 y=0，状态栏带区已是背景面（BG168 顶缘生效） |
| 左右缘 | 满幅（照片行横贯全宽） |
| 0.9.84 旧值（fix_bg_image_edges.md） | 底带 ≈33.3pt → 本版 26.3pt：BG168 出血只换回约 7–8pt，底缘独存 |

## 三、属主定界（逐项查实，证据分级）

| 候选 | 结论 | 证据 |
|---|---|---|
| 编辑根树被钳安全区矩形 | **proven** | 桥 Diag 只读实查（本线，app 0.9.85 在线）：全部编辑会话 `SCROLL close` 行 `viewH=759` 恒定 = 852−59−34，根 ZStack 位于 [59, 818] |
| 白带高与几何缺口吻合 | **proven** | 818 + 底缘扩张 ≈8pt = 826 ≈ 照片下缘 825.7pt；缺口 852−826 = 26pt ≈ 白带 26.3pt |
| 窗口/导航容器被钳 | **排除（proven）** | 同一 UINavigationController 内首页截图底部末行恒 (218,226,239)=#DAE3F0 满幅——钳制只在编辑器宿主子树内 |
| 白色 = 窗口底色 | **排除（proven）** | LaunchChromeProbe 已把 `window.backgroundColor` 设为 T.bgUI（#DAE3F0，MomentSplashHost.swift）；白色为承载链默认底在合成面未达区的显形（归属 inferred） |
| 底部铬元件自带白面 | **排除（proven）** | 代码普查：全仓无 `additionalSafeAreaInsets`/`safeAreaRegions`（grep 零命中）；UndoGestureBar 为顶部 44pt 胶囊且非常驻；EditorHostingController 本体无底色/帧异常设置（通读） |
| 底缘为何只扩张约 8pt（微观机制） | **inferred，未 proven** | 候选：底部独有的键盘安全区域与 contentArea 的 `.ignoresSafeArea(.keyboard, edges:.bottom)` 包裹在区域代数中截断底缘扩张。本线重构使该问题失效（moot），如实登记不强分 |
| 结构判读 | **重构触发** | 同型第三次发作（0.9.67 根容器满幅 → BG168 背景层出血 → 本次底缘独存）：逐缘 ignoresSafeArea 出血依赖的安全区传播链已两度与模型不符（顶全达 59 / 底仅 8），结构本身即问题——按用户升级口径授权的承载重构执行 |

## 四、全面普查（背景合成/承载链逐格）

- **四缘**：顶满幅、左右满幅、底独存（量测见二）。
- **键盘两态**：本截图为落态；升态下带区被键盘覆盖、前景 kbPad 账在新旧结构下逐值不变（装机格验，见七）。
- **滚动回弹/过滚**：旧形态合成面挂在 ScrollView 的 `.background` 上、随内容树同钳；新结构背景为宿主层恒定帧、不随过滚位移——与「背景是页面底」的语义一致，且过滚露白面就此消失（行为差异登记在此，非回归）。
- **外观切换**：面纱两账派生全在 MemoBackgroundView 内，本线未动（BG170 四锁全绿）。
- **进出编辑页**：转场宿主预构建序不变（`loadViewIfNeeded` → 容器 `viewDidLoad` 内嵌两托管 → 帧预置 → 布局同步），首帧即含背景层。
- **其他承载面**：首页 = List 自身满幅 + T.bg 挂全帧 ZStack，无复合背景、无病（截图实证）；图片页（ImageHostingController）同型宿主，但根量测子是 GeometryReader（贪婪全帧）、无复合背景，潜伏风险低于编辑页——**登记观察、本线不动**（inferred；另注：用户所附另一图为 Safari/Web 版截图，不可作原生图片页证据）；设置族为系统推送 + List/Form 自带满幅，无同病结构。

## 五、根治：承载结构重构（Form B，宿主层专层）

`EditorHostingController` 由 `UIHostingController<EditorView>` 改为**纯 UIKit 容器**（先例 = MomentStatusBarRoot 的 ContainerViewController.embed），内嵌两托管：

- **bgHost** = `UIHostingController<MemoBackgroundView>`：置底先入、帧恒 = 容器 bounds（autoresizing + `viewDidLayoutSubviews` 确定性同步双保险）、禁命中。MemoBackgroundView 的 `.ignoresSafeArea()` 在此以**托管根视图**身份生效（根容器 0.9.67 已验机制），满幅由 UIKit 帧构造成立、不再依赖树内安全区逐缘传播。
- **editorHost** = `UIHostingController<EditorView>`：叠其上、同式满帧、**显式 `backgroundColor = .clear`**（StatusBarRoot embed 先例钉子：托管视图背景不显式 clear 会冒充露底——本线白带的白色来源同族）。
- 接线：`configure(editorView:)` 由唯一创建点 makeEditorController 调用（避开 init?(coder:) plumbing）；值传播由容器订 `editor.$bgColor`/`editor.$bgImageFileId`（与既有 bgSink 同式 Merge），变更即经**单一** `makeBgRoot` 以模型现值重建 bgHost.rootView，初值同点构造。
- Diag：容器尺寸落定/变化记 `BGHOST frame=<w>x<h>` 一行（装机判读面：应恒 393x852）。
- EditorView 侧：contentArea 的 `.background(MemoBackgroundView(...))` 挂载整组退役，内容树透明透出宿主层背景。

**行为等价账**：呈现派生单点（MemoBackgroundView 本体未动：三级派生/模糊/采样/面纱逐值不变）；即时生效语义（BG169 值输入形态由 body 遍呈递改为宿主单点构造 + 订阅重建，落值当场生效不变）；前景几何（EditorView 仍在自有托管内按安全区口径布局，viewH/kbPad/滚动账逐值不变——钳的只是前景，背景已下沉）；状态栏面（beginSurface 的 editor 对象同一实例、trait 钉改钉 editorHost 与旧形态同对象同值）。

**替代案否决账**：A 再逐缘出血（在合成面/滚动面叠 ignoresSafeArea）= 补丁叠加、违红线且底缘机制未 proven；C 承载底色改 T.bg = 只治纯色面、设图时照片仍止于 826，治标。

## 六、断言账

- **新组 [171]**：BG171-1 宿主专层结构（容器形态 + 双托管内嵌 + 背景禁命中）；BG171-2 满幅构造（帧 = bounds 同步 + editorHost clear + BGHOST 行在位）；BG171-3 旧挂载退役（EVIEW 零构造 + `.background(MemoBackgroundView(` 全应用零残留 + 宿主构造恰一）。
- **改判三锁（判据本体不变、量面随挂载点迁移，沿革注已入脚本）**：BG164-3、BG168-2、BG169-1 的挂载判据由 EVIEW `.background(...)` 恰一改为 TRANS `makeBgRoot` 构造恰一（BG169-1 另加 EVIEW 零构造）。
- **不受影响**：BG168-1/-3、BG169-2/-3、BG170-1..4（全查 MemoBackgroundView 本体，本线未动其实现）。
- **本机 verify 实跑**（无门副本仅为越过本地产物环境红的中间汇总门、脚本本体未改）：**979 ✓ = 基线 976 + [171] 三项**；红集 = 已知产物环境红 6 项（ipa/Assets.car/Splash×2/语言包/SG49-4）与基线同集、零新红。改过三 Swift 文件 swiftc -parse 全过。
- **负对照实跑**：NC-A 摘 bgHost 内嵌行 → BG171-1 恰红、余皆不动；NC-B 在 EVIEW 复挂旧 `.background` → BG169-1/BG171-3 恰红（BG168-2/BG164-3 的判据本体——宿主构造恰一——在该状态下仍成立而不红，属分账正确：双挂载由「EVIEW 零构造」的属主锁捕获）。
- 分工注：本机只做落码 + parse/verify 静态层；类型级编译与 tree 全量冒烟随下一组版段（容器形态的先例 ContainerViewController 已在根容器上线，`EditorHostingController()` 无参构造同式有先例）。

## 七、装机目检格（随下一组版，终判归真机）

- [ ] 设图篇编辑页底部带区满幅：键盘落下/升起两态各查
- [ ] 滚动回弹过滚时底缘不露白；顶部状态栏带保持已修
- [ ] 桥回读 Diag `BGHOST frame=393x852`
- [ ] 无图篇 / 纯色篇 / 设图篇三级同验底部
- [ ] 双栏（宽屏）编辑同查底部
- [ ] 换图/换色即时生效回归（BG169 语义不回退）

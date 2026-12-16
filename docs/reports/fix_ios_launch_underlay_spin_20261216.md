# iOS 启动盖层卡死根治（2026-12-16）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-16

真机验证发现（2026-12-16 14:57 CST，照片+复报）：上一构建打开不到两秒卡在纯页底色空白（无开屏、无首页、无看门狗浮条）；杀掉重开同样卡住；等 10 秒以上无看门狗浮条。修复包覆盖 1.3.7 版本号交付（build 187）。

## 定因（真机日志定案，H1 盖层成立）

真机日志 `2026-12-16_15-03.log`（iOS 27.3.0）七个会话（14:56:25–15:00:03）：

- 每会话 `APP kb underlay root-back frame=393x852 surface=window-root` 恰 1 行（行 1665/1717/1755/1792/1830/1868/1906），无重装环——**布局自旋假说（H2）被真机日志证伪**。
- 每会话 `LAUNCH load` 全完成（open ~60ms、reload ~90–122ms、`SMOKE 冷启完成` 首帧 84–109ms、memos=19），`HOME grid 393x653` 已算——App 在底下完全活着，数据与首页构建正常。
- 画面纯页底色（照片中心像素 (218,228,240)=T.bg、开屏蓝缺席）+ 状态栏白字（initialSurface=.splash 已落定）+ 无看门狗浮条（load 已完成，看门狗不触发）。

机制（线 B 模拟器复现闭环修正，run 49740655959）：`installKbUnderlay()` 向 `window.rootViewController.view`（SwiftUI 托管视图）`addSubview`+`sendSubviewToBack`。根视图子视图序恒为 `root[0]=UIKitPlatformViewHost`（平台托管视图恒居 index 0）、`root[1]=underlay`——`sendSubviewToBack` 的背部位置所有权不在安装方，盖层自首帧恒在位（六拍 dump 无翻转，非更新后顶上去）。underlay 为 opaque 满幅页底色，盖住全部 SwiftUI 内容；`isUserInteractionEnabled=false` 使触摸穿透（盲点搜索区键盘真升起、App 区仍纯底色），App 交互与数据照常。旧 `kbDecisionLog` coverage 只查 superview+frame、不查 z 序，且此前模拟器景从未做裸冷启像素判读——双门禁缺口使盖层在 27.2 模拟器内一直未被发现（旧「27.2 未触发」口径已推翻：27.2 裸冷启五拍内容区 100.0% 页底色、唯一色 1，与真机同象）。

包体排除（线 C 取证 proven）：IPA 组件与上一版对账仅主二进制+Info.plist 不同、FFI parity 100/100、开屏资源齐全、景标记零入包。

差异面：模拟器 27.2 与真机 27.3.0 同象复现，版本非触发条件；修复有效性以「病源面结构性移除+z 序断言+裸冷启像素对照+白带扫描」为模拟器层证据，真机终判为决定层。

## 采样面判别矩阵（安装面定案）

候选面满幅红+剥离其余满幅底色，角红=该面在键盘 backdrop 采样面内（搜索面，run 49759314974；天气面同矩阵复验）：

| 候选面 | 角区结果 | 结论 |
|---|---|---|
| UIWindow 背部（winred） | 无红；产品同位角区白三角（1638–1694px 纯白段，目视实锤） | 不采样 |
| 过渡视图背部（transred） | 无红 | 不采样 |
| 容器视图背部（conred） | 无红 | 不采样 |
| 根 VC view 背部（rootred2） | 角区纯红（total_red=2715） | **采样** |

序位稳定性：rootred2 三轮设置导航更新后 dump 序恒定 `root[0]=red underlay、root[1]=UIKitPlatformViewHost`——平台宿主插入后安装、SwiftUI 更新不重插宿主，序位稳定。上一构建盖层根因是布局期安装抢在平台宿主插入之前，宿主以 index 0 插入把 underlay 顶到内容之上。

## 修复（机制整替，不打补丁）

- `MomentStatusBarRoot.swift`：underlay 安装整替为**根背安装+入窗单点**——容器视图 `StatusBarContainerView.didMoveToWindow` 单点调用 `installKbUnderlay()`（此时平台宿主已插入），`rootView.addSubview`+`rootView.sendSubviewToBack`、帧=rootView.bounds 自适应、每窗一次（窗身份+在位校验，`kbInstallCount` 计数账，同窗重装记 anomaly 行，安装后校验 index 0、非 0 记 `anomaly zorder` 行，安装行带 `surface=root z=N installCount=N`）。双约束同时成立：根背在采样面内（矩阵实测），且入窗时序保证 underlay 恒在平台宿主之下、更新不翻转（rootred2 实测）。`viewDidLayoutSubviews` 零层级变更（只剩 applyBackdrop/noteLayout 既有只读/幂等项）。
- `kbDecisionLog` coverage 补 z 序判定：underlay index < 容器直子祖先（平台宿主）index 才报 `root-underlay`；盖住报 `covered:z-above-content`，被移除报 `none:removed`，帧不符 `none:frame`，无 underlay `none:no-underlay`；决策行带 `installCount=`。
- 不回退容器内 underlay 旧位（矩阵实测不采样）；不叠两层。

## 断言（锁行为，负对照双红）

- KBW-4 改判根背安装（窗级安装形态零残留）；KBW-13 改判每窗一次+安装计数；新增 KBW-15（全部 `viewDidLayoutSubviews` 段内无 installKbUnderlay/addSubview）、KBW-16（z 序判定在位）。负对照实测：把安装调用注入布局段→KBW-15 红；改掉 `covered:z-above-content`→KBW-16 红；安装改窗级→KBW-4 红；恢复→绿。
- 冷启景 `launch-underlay`（sim）：+3s dump 根视图子视图序，断言安装计数面（根内满幅不透明无子视图不交互大面恰 1 且 z=0）、z 在容器直子祖先之下、帧=根 bounds、load 已完成；判定全认序位事实不认类名子串（线 B 探针认 "Hosting" 子串漏 UIKitPlatformViewHost 假阴性前车）。workflow 门禁另加生产 Diag 根背安装行在位+零 anomaly+截屏内容像素断言（`scripts/launch_content_scan.py`，纯页底色转红；负对照=真机卡死照片 frac=0.0000 红、内容图 0.51 绿）。真序位负对照景 `launch-underlay-top`：把产品 underlay 顶到根顶层+开搜索升键盘，景判定须 FAIL、生产决策行须报 `covered:z-above-content`、截屏像素须纯页底色，三面同红才算 z 判定有效（run 49754774760 三面同红实证）。
- 键盘角区门禁（搜索/天气两面）：kb-corner2 景 coverage/host 双 PASS+生产决策行 `coverage=root-underlay`+白带扫描两面纯白段=0（`scripts/kb_pixel_scan.py` whitesegs 空）；采样判别 rootred2 两面红门禁（`scripts/kb_red_scan.py --gate`）。
- 裸冷启像素对照（线 B 口径）：修复前内容区 bg% 100.0%/唯一色 1（run 49740655959 五拍）；修复后 bg% 48.9/唯一色 3473（run 49744646464 冷启景截屏同口径复算），首页内容像素在场。
- 采样面判别景 `kb-corner2-search-winred`/`-rootred`：藏产品 underlay 后在候选面满幅红底，`scripts/kb_red_scan.py` 扫角区红像素；winred 角红=UIWindow 背部在键盘 backdrop 采样面内（窗级安装采样证据，门禁），rootred 只报数对照。

## 验证账

- primary 真编译（本地 swift-frontend，iPhoneOS27.2.sdk）：MomentStatusBarRoot / MomentSimScenes / MomentSimKbCornerScenes / MomentSimAuditPlain 四文件零 error（仅既有 traitCollectionDidChange 弃用 warning）。
- verify_ios 定向：`verify_ios_select.sh 264` SELECT PASS，KBW-1..16 全绿。
- Actions 模拟器景（严格 27.2）：待回填 run 号与白带扫描数值。
- 真机终判归用户：修复包冷启首页可见、键盘角区无白、Diag 决策行 coverage=window-underlay。

## 真机核查点

1. 冷启（杀进程重开×3）：开屏→首页正常呈现，无纯页底色卡住。
2. 首页搜索/天气 key 键盘升起：角区透页底无白块；Diag 决策行 `coverage=window-underlay`、安装行 `surface=window installCount=1`、无 anomaly 行。
3. 横屏/Duo 形态键盘角区同查。

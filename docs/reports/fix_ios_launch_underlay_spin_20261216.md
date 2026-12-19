# iOS 启动盖层卡死根治（2026-12-16）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-17
> 结论状态：现行
>
> 真机终判（2026-12-17）：1.3.7/188 真机日志 `2026-12-17_09-19.log` 11 行 kb decision 全 `coverage=repr-surface`、src 三路（search/weather/editor）对账成立，用户目视确认白角解决。可复用机制全账已沉淀 `docs/WORKFLOW.md` §8.18，本报告保留事件证据链。

真机验证发现（2026-12-16 14:57 CST，照片+复报）：上一构建打开不到两秒卡在纯页底色空白（无开屏、无首页、无看门狗浮条）；杀掉重开同样卡住；等 10 秒以上无看门狗浮条。修复包覆盖 1.3.7 版本号交付（build 187）。

## 定因（真机日志定案，H1 盖层成立）

真机日志 `2026-12-16_15-03.log`（iOS 27.3.0）七个会话（14:56:25–15:00:03）：

- 每会话 `APP kb underlay root-back frame=393x852 surface=window-root` 恰 1 行（行 1665/1717/1755/1792/1830/1868/1906），无重装环——**布局自旋假说（H2）被真机日志证伪**。
- 每会话 `LAUNCH load` 全完成（open ~60ms、reload ~90–122ms、`SMOKE 冷启完成` 首帧 84–109ms、memos=19），`HOME grid 393x653` 已算——App 在底下完全活着，数据与首页构建正常。
- 画面纯页底色（照片中心像素 (218,228,240)=T.bg、开屏蓝缺席）+ 状态栏白字（initialSurface=.splash 已落定）+ 无看门狗浮条（load 已完成，看门狗不触发）。

机制（线 B 模拟器复现闭环修正，run 49740655959）：`installKbUnderlay()` 向 `window.rootViewController.view`（SwiftUI 托管视图）`addSubview`+`sendSubviewToBack`。根视图子视图序恒为 `root[0]=UIKitPlatformViewHost`（平台托管视图恒居 index 0）、`root[1]=underlay`——`sendSubviewToBack` 的背部位置所有权不在安装方，盖层自首帧恒在位（六拍 dump 无翻转，非更新后顶上去）。underlay 为 opaque 满幅页底色，盖住全部 SwiftUI 内容；`isUserInteractionEnabled=false` 使触摸穿透（盲点搜索区键盘真升起、App 区仍纯底色），App 交互与数据照常。旧 `kbDecisionLog` coverage 只查 superview+frame、不查 z 序，且此前模拟器景从未做裸冷启像素判读——双门禁缺口使盖层在 27.2 模拟器内一直未被发现（旧「27.2 未触发」口径已推翻：27.2 裸冷启五拍内容区 100.0% 页底色、唯一色 1，与真机同象）。

包体排除（线 C 取证 proven）：IPA 组件与上一版对账仅主二进制+Info.plist 不同、FFI parity 100/100、开屏资源齐全、景标记零入包。

差异面：模拟器 27.2 与真机 27.3.0 同象复现，版本非触发条件；修复有效性以「病源面结构性移除+z 序断言+裸冷启像素对照+白带扫描」为模拟器层证据，真机终判为决定层。

## 采样面判别链（安装面定案，五轮实证）

候选面满幅红+剥离其余满幅底色，角红=该面在键盘 backdrop 采样面内：

| 轮次 | 候选 | 角区结果 | 结论 |
|---|---|---|---|
| 矩阵（搜索 run 49759314974、天气 run 49764924470） | 窗背/过渡背/容器背 | 无红（total_red=0） | 不采样 |
| 矩阵 | 根 VC view 背部（rootred2） | 搜索 2715、天气 5772 纯红 | 采样 |
| 根背产品化（run 49766797765、49772131056） | 根背外来子视图+序位复位 | 冷启景 z=1，复位后仍翻转 | SwiftUI 每趟重钉平台宿主 index0，序位战打不赢 |
| 判别 2（run 49781249856） | 祖先链全透明（容器→根托管） | 搜索角仍白（1638–1694px 纯白段） | 导航 HostingView 不透明底挡采样，透明链不通 |
| 判别 3（run 49783164399） | 内托管 index0 UIKit 红面（仿 representable 落位） | 搜索 2715/2652、天气 5772/5772（浅/深） | **采样定案** |

判别 3 与编辑页达标结构同构：UIKit 绘制面延展到键盘下即被采样；首页此前只有 SwiftUI 色层（随键盘安全区收缩），键盘下无 UIKit 绘制面。

## 修复（机制整替，不打补丁）

- 根 ZStack 背层 `T.bg` 色层整替为 **KbBackdropSurface representable**（`MomentApp.swift` 根组装+`MomentStatusBarRoot.swift` 定义）：UIKit 视图 `backgroundColor=T.bgUI`（动态色浅深自适应）、`isOpaque=true`、不交互、`ignoresSafeArea([.container, .keyboard])` 满幅延展到键盘下。放置与序位归 SwiftUI 所有（ZStack 背层恒在内容之下），结构上不可能盖内容——盖层病源面（外来子视图序位战争）整体移除。
- 采样链透明（终局修正，run 49788351853 实锤）：backdrop 自后向前取首个不透明面，祖先链任一不透明层（根托管白底/平台宿主/容器页底）挡住背景面采样（面在位、判定 PASS、角区仍白）。`applyBackdrop` 链走容器→窗（不含窗）+内托管视图全清底色+非不透明，布局期幂等重认；窗底页色与背景面同色，视觉零变化。判别 3 红面成立的前提正是链全清——面与链缺一即白。
- 容器零层级变更：`installKbUnderlay`/序位复位/orderOK/fail-safe 全退役（grep 零残留）；入窗单点只记背景面在位账（`APP kb backdrop surface=repr`，每窗一次窗身份守卫）；`viewDidLayoutSubviews` 只剩 applyBackdrop/noteLayout 既有只读/幂等项。
- `kbDecisionLog` coverage 改判背景面+采样链双事实：identifier 认面+帧底延展到键盘顶之下+可见+不透明+底色不透明+祖先链全透明→`repr-surface`；缺失 `none:no-surface`、隐藏 `none:hidden`、帧不足 `none:frame`、半透明 `none:translucent`、链挡 `none:chain-opaque:<类名>`；决策行带 `surfaceBottom=`。不认类名子串（线 B 探针认 "Hosting" 子串漏 UIKitPlatformViewHost 假阴性前车）。
- 不回退容器内 underlay 旧位（矩阵实测不采样）；不叠两层（色层已由 representable 整替，单源 T.bgUI）。

## 断言（锁行为，负对照双红）

- KBW-4 改判 representable 背景面（外来安装形态全零残留）；KBW-7 改判禁外来 underlay；KBW-11 改判 `repr-surface`；KBW-13 改判每窗一次入窗账；KBW-15 改判布局零层级变更（全部 `viewDidLayoutSubviews` 段内无 addSubview/insertSubview/removeFromSuperview）；KBW-16 改判背景面+链双事实判定（identifier 认面+chain-opaque）；KBW-1 改判链透明。负对照实测：布局段注入 addSubview→KBW-15 红；删 identifier 判定→KBW-16 红；链改不透明→KBW-1 红；恢复→绿。
- 冷启景 `launch-underlay`（sim）：+3s dump 根视图子视图序，断言 foreign=0（根内零外来满幅子视图，盖层形态结构性不存在）、surface=1（identifier 认面且帧满窗）、load 已完成；判定全认事实不认类名子串。workflow 门禁另加生产 Diag 背景面入窗行在位+截屏内容像素断言（`scripts/launch_content_scan.py`，纯页底色转红；负对照=真机卡死照片 frac=0.0000 红、内容图 0.51 绿）。负对照景 `launch-underlay-top`：藏背景面+开搜索升键盘，景判定须 FAIL、生产决策行须报 `none:hidden`、截屏角区须白，三面同红才算判定有效。
- 键盘角区门禁（搜索/天气两面×浅/深）：kb-corner2 景 coverage/host 双 PASS+生产决策行 `coverage=repr-surface`+白带扫描两面纯白段=0（`scripts/kb_pixel_scan.py` whitesegs 空）。
- 裸冷启像素对照（线 B 口径）：修复前内容区 bg% 100.0%/唯一色 1（run 49740655959 五拍）；修复后数字待终局回填。

## 验证账

- primary 真编译（本地 swift-frontend，iPhoneOS27.2.sdk）：MomentStatusBarRoot / MomentSimScenes / MomentSimKbCornerScenes / MomentSimAuditPlain 四文件零 error（仅既有 traitCollectionDidChange 弃用 warning）。
- verify_ios 定向：`verify_ios_select.sh 264` SELECT PASS，KBW-1..16 全绿。
- Actions 模拟器景（严格 27.2）：待回填 run 号与白带扫描数值。
- 真机终判归用户：修复包冷启首页可见、键盘角区无白、Diag 决策行 coverage=repr-surface。

## 真机核查点

1. 冷启（杀进程重开×3）：开屏→首页正常呈现，无纯页底色卡住。
2. 首页搜索/天气 key 键盘升起：角区透页底无白块；Diag 决策行 `coverage=repr-surface`、入窗行 `APP kb backdrop surface=repr` 每会话恰一行。
3. 横屏/Duo 形态键盘角区同查。

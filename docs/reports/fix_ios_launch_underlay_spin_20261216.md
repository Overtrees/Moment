# iOS 启动盖层卡死根治（2026-12-16）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-16

真机验证发现（2026-12-16 14:57 CST，照片+复报）：上一构建打开不到两秒卡在纯页底色空白（无开屏、无首页、无看门狗浮条）；杀掉重开同样卡住；等 10 秒以上无看门狗浮条。修复包覆盖 1.3.7 版本号交付（build 187）。

## 定因（真机日志定案，H1 盖层成立）

真机日志 `2026-12-16_15-03.log`（iOS 27.3.0）七个会话（14:56:25–15:00:03）：

- 每会话 `APP kb underlay root-back frame=393x852 surface=window-root` 恰 1 行（行 1665/1717/1755/1792/1830/1868/1906），无重装环——**布局自旋假说（H2）被真机日志证伪**。
- 每会话 `LAUNCH load` 全完成（open ~60ms、reload ~90–122ms、`SMOKE 冷启完成` 首帧 84–109ms、memos=19），`HOME grid 393x653` 已算——App 在底下完全活着，数据与首页构建正常。
- 画面纯页底色（照片中心像素 (218,228,240)=T.bg、开屏蓝缺席）+ 状态栏白字（initialSurface=.splash 已落定）+ 无看门狗浮条（load 已完成，看门狗不触发）。

机制：`installKbUnderlay()` 在 `viewDidLayoutSubviews` 内向 `window.rootViewController.view`（SwiftUI 托管视图 `_UIHostingView`）`addSubview`。托管视图子视图集归 SwiftUI 管理，更新重排/重插其托管子视图时，外来子视图被顶到内容之上；underlay 为 opaque 满幅页底色，盖住全部 SwiftUI 内容。`isUserInteractionEnabled=false` 使触摸穿透，App 交互与数据照常，画面只剩页底色。旧 `kbDecisionLog` coverage 只查 superview+frame、不查 z 序，盖层形态下仍报正常——门禁缺口。

包体排除（线 C 取证 proven）：IPA 组件与上一版对账仅主二进制+Info.plist 不同、FFI parity 100/100、开屏资源齐全、景标记零入包。

差异面：设备 iOS 27.3.0 触发托管视图重排，模拟器 27.2 未触发——模拟器复现不了旧盖层，修复有效性以「病源面结构性移除+z 序断言+白带扫描」为模拟器层证据，真机终判为决定层。

## 修复（机制整替，不打补丁）

- `MomentStatusBarRoot.swift`：underlay 安装整替为**窗口级安装**——容器视图 `StatusBarContainerView.didMoveToWindow` 单点调用 `installKbUnderlay()`，`window.addSubview`+`window.sendSubviewToBack`、帧=window.bounds 自适应、每窗一次（窗身份+在位校验，`kbInstallCount` 计数账，同窗重装记 `APP kb underlay anomaly reinstall` 行，安装行带 `surface=window installCount=N`）。窗口子视图序由 UIKit 管理、根 VC view 恒在 underlay 之上，结构上不可能盖内容。`viewDidLayoutSubviews` 零层级变更（只剩 applyBackdrop/noteLayout 既有只读/幂等项）。
- `kbDecisionLog` coverage 补 z 序判定：underlay index < 根 VC view index 才报 `window-underlay`；盖住报 `covered:z-above-content`，被移除报 `none:removed`，帧不符 `none:frame`，无 underlay `none:no-underlay`；决策行带 `installCount=`。
- 不回退容器内 underlay 旧位（真机已证伪：不在键盘 backdrop 采样面内）；不叠两层。

## 断言（锁行为，负对照双红）

- KBW-4 改判窗口背部安装（托管视图安装形态零残留）；KBW-13 改判每窗一次+安装计数（布局期重装形态 `u.superview === rootView` 零残留）；新增 KBW-15（全部 `viewDidLayoutSubviews` 段内无 installKbUnderlay/addSubview）、KBW-16（z 序判定在位）。负对照实测：把安装调用注入布局段→KBW-15 红；改掉 `covered:z-above-content`→KBW-16 红；恢复→绿。
- 冷启景 `launch-underlay`（sim）：+3s dump window.subviews 序，断言安装计数面（窗内满幅不透明无子视图不交互大面恰 1）、z 在根 VC view 之下、帧=窗 bounds、load 已完成；workflow 门禁另加生产 Diag 窗级安装行在位+零 anomaly+截屏内容像素断言（`scripts/launch_content_scan.py`，纯页底色转红；负对照=真机卡死照片 frac=0.0000 红、内容图 0.51 绿）。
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

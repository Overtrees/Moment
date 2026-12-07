# verify_ios 分段 05：组 [51] 至 [68]（编排入口
# verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/
# refactor_build_scripts_20261203.md）。
echo "[52] 装机根治：交付包不捆绑 appex（0.9.61，用户二分实测改判真阻因，定案 fix_install_signing_0958.md 附记）"
# INS52-1 捆绑开关在位且为关：BUNDLE_WIDGET_EXT=0
# 赋值恰一处（防第二出处改值漂移），且无置 1 赋值。
if [ "$(grep -c '^BUNDLE_WIDGET_EXT=0' "$SH")" = 1 ] \
   && [ "$(grep -c '^BUNDLE_WIDGET_EXT=1' "$SH")" = 0 ]; then
  ok "INS52-1 捆绑开关在位且为关（BUNDLE_WIDGET_EXT=0 恰一处）"
else
  bad "INS52-1 捆绑开关缺失或未关"
fi
# INS52-2 拷入步骤受开关门控 + 编译保持：门控判定
# 行在位（appex 拷入块以此开启），且 check-macho
# 校验行在门控外保持（appex 照常编译防腐烂）。
if grep -qF 'if [ "$BUNDLE_WIDGET_EXT" = 1 ]; then' "$SH" \
   && has 'check-macho.py' "$SH" \
   && has 'NOT bundled (BUNDLE_WIDGET_EXT=0' "$SH"; then
  ok "INS52-2 appex 拷入门控在位 + 编译/check-macho 保持"
else
  bad "INS52-2 appex 门控或编译保持缺失"
fi
# INS52-3 封包硬断言在位：开关关时 PlugIns 在场即
# 停构建的断言（判定行 + FATAL 行）两件齐备；判定
# 行含方括号、以 grep -F 定串匹配。
if grep -qF 'if [ "$BUNDLE_WIDGET_EXT" != 1 ] && [ -e "$APP/PlugIns" ]; then' "$SH" \
   && has 'FATAL: BUNDLE_WIDGET_EXT off but PlugIns present in app bundle' "$SH"; then
  ok "INS52-3 封包硬断言在位（PlugIns 在场即停构建）"
else
  bad "INS52-3 封包硬断言缺失"
fi

echo "[53] 状态栏原生适应（impl_statusbar_native_adaptation：数据自答 + 像素保底 + 回答者唯一；SB-1/SB-2 改判延续旧采样退役锁）+ 开屏单承载序列（fix_splash_flash_sequence）+ 方向锁（SB-8 改判：委托掩码门）"
# SB-1 旧采样家族零残留锁（改判，impl_
# statusbar_native_adaptation）：用户
# 2026-11-28 先裁定背景色采样整套去除（旧
# 符号集退役），同日改判以纯原生新架构重开
# 其唯一性），故本锁改判为：旧采样符号集
# （SB-13 锁单源），与旧名互不冒充。
sb1z=0
for s in 'StatusBarCore' \
         'registerCurrent' 'clearCurrent' \
         'prefersLightContent' 'lightnessThreshold' \
         'bandAverageColor' 'SplashBandColor' \
         'StatusBarTraitObserver' 'STATUSBAR bg=' \
         '61.65' \
         '0.1791' 'evaluateLightness' \
         'BandRenderSampler' 'renderedStyle'; do
  if grep -q -- "$s" ./*.swift 2>/dev/null; then
    sb1z=1
    echo "    SB-1 残留 $s: $(grep -l -- "$s" ./*.swift 2>/dev/null | tr '\n' ' ')"
  fi
done
if [ "$sb1z" = 0 ] \
   && [ ! -f MomentStatusBar.swift ] \
   && [ ! -f MomentStatusBarBridge.swift ]; then
  ok "SB-1 旧采样家族零残留（旧符号集全仓零命中 + 旧两文件不存在；新架构符号归 SB-11..14 锁）"
else
  bad "SB-1 旧采样家族残留（sb1z=$sb1z）"
fi
# SB-2 构建接线（改判）：开屏承载遍数随全
# 文件口径——采样去除后 29、偿还批一
# treewait 遍后 30、本批状态栏三文件各增
# 自有 primary 遍后 33；0.9.67 合并再入 blockkind 遍实测至 34
if [ "$(grep -c 'MomentSplashHost.swift' "$SH")" = 201 ] \
   && [ "$(grep -c 'splash_host.o' "$SH")" = 2 ] \
   && [ "$(grep -c 'MomentStatusBarEngine.swift' "$SH")" = 201 ] \
   && [ "$(grep -c 'MomentStatusBarRoot.swift' "$SH")" = 201 ] \
   && [ "$(grep -c 'MomentStatusBarPixel.swift' "$SH")" = 201 ] \
   && [ "$(grep -c 'statusbar_engine.o' "$SH")" = 2 ] \
   && [ "$(grep -c 'statusbar_root.o' "$SH")" = 2 ] \
   && [ "$(grep -c 'statusbar_pixel.o' "$SH")" = 2 ] \
   && [ "$(grep -c 'MomentStatusBarRender.swift' "$SH")" = 0 ] \
   && [ "$(grep -c 'MomentStatusBarImage.swift' "$SH")" = 0 ] \
   && [ "$(grep -c 'statusbar_render.o' "$SH")" = 0 ] \
   && [ "$(grep -c 'statusbar_image.o' "$SH")" = 0 ]; then
  ok "SB-2 构建接线（开屏承载 69 遍 + splash_host.o ×2、状态栏三文件各 69 遍 + 三 .o 各 ×2、两代采样器文件名零残留）"
else
  bad "SB-2 构建接线漂移（Splash=$(grep -c 'MomentSplashHost.swift' "$SH") Engine=$(grep -c 'MomentStatusBarEngine.swift' "$SH")）"
fi
# SB-8 开屏方向锁 + iPad 守卫（改判，fix_
# splash_flash_sequence）：单承载重构后承载
# override 退役，方向决定面迁至应用委托掩码
# 门——委托方法（supportedInterface
if [ "$(grep -c 'supportedInterfaceOrientationsFor' "$SPLASH")" = 1 ] \
   && [ "$(grep -l 'supportedInterfaceOrientations' ./*.swift 2>/dev/null)" = "./MomentSplashHost.swift" ] \
   && [ "$(grep -h 'override var supportedInterfaceOrientations' ./*.swift 2>/dev/null | wc -l | tr -d ' ')" = 0 ] \
   && has 'LaunchOrientationGate' "$SPLASH" \
   && has 'userInterfaceIdiom == .phone' "$SPLASH" \
   && has 'return .portrait' "$SPLASH" \
   && has 'setNeedsUpdateOfSupportedInterfaceOrientations' "$SPLASH" \
   && has 'UIApplicationDelegateAdaptor(MomentAppDelegate.self)' "$SRC" \
   && grep -qF 'UISupportedInterfaceOrientations~ipad</key><array><string>UIInterfaceOrientationPortrait</string><string>UIInterfaceOrientationLandscapeLeft</string><string>UIInterfaceOrientationLandscapeRight</string></array>' "$SH" \
   && [ "$(grep -c 'UISupportedInterfaceOrientations</key>' "$SH")" = 0 ] \
   && has 'min(0.72, size.width / 1200)' MomentSplash.swift \
   && has 'isPad ? size.height' MomentSplash.swift; then
  ok "SB-8 开屏方向锁单点（委托掩码门 + idiom 闸 + 重估入口、承载 override 已退役）+ iPad 守卫（plist 逐字/无全局键/画布 isPad 分支在位）"
else
  bad "SB-8 开屏方向锁/iPad 守卫漂移（Delegate=$(grep -c 'supportedInterfaceOrientationsFor' "$SPLASH") Holders=$(grep -l 'supportedInterfaceOrientations' ./*.swift 2>/dev/null | tr '\n' ' ')）"
fi
# SB-9 开屏序列不变量（fix_splash_flash_
# sequence）：① 退出门单点——beginExitIfReady
# 段内同含双条件且 gone 全仓（代码行）恰一
# 写；② 空态就绪门——两处空态呈现（emptyRow
# 只许开屏文件持有（入窗开屏色 + exited 后
GATESEG=$(awk '/private func beginExitIfReady/,/^    }/' "$SPLASH")
sb9z=0
for s in 'SplashPresenter' 'SplashHostingController' \
         'SplashHostedRootView' 'SplashGate' \
         'InlineSplashHost' \
         'modalPresentationCapturesStatusBarAppearance' \
         'SPLASH present vc'; do
  if cat ./*.swift | grep -v '^[[:space:]]*//' | grep -q -- "$s"; then
    sb9z=1
    echo "    SB-9 残留 $s"
  fi
done
if echo "$GATESEG" | grep -q 'library.didLoad' \
   && echo "$GATESEG" | grep -q 'state.timelineComplete' \
   && echo "$GATESEG" | grep -q 'gone = true' \
   && [ "$(for f in ./*.swift; do grep -v '^[[:space:]]*//' "$f"; done | grep -c 'gone = true')" = 1 ] \
   && [ "$(grep -c '&& library.didLoad' "$HOMEALL")" = 2 ] \
   && [ "$(grep -A1 'if visibleMemos.isEmpty {$' "$HOMEALL" | grep -c 'emptyRow\|gridEmpty')" = 0 ] \
   && [ "$sb9z" = 0 ] \
   && [ "$(grep -l 'window.backgroundColor' ./*.swift 2>/dev/null)" = "./MomentSplashHost.swift" ] \
   && [ "$(grep -c 'window.backgroundColor' "$SPLASH")" = 2 ] \
   && has 'SPLASH phase show' "$SPLASH" \
   && has 'SPLASH phase data' "$SPLASH" \
   && has 'SPLASH phase timeline' "$SPLASH" \
   && has 'SPLASH phase exit' "$SPLASH" \
   && has 'SPLASH phase end' "$SPLASH"; then
  ok "SB-9 开屏序列不变量（退出门单点双条件/gone 恰一写、空态就绪门 ×2、呈现式承载零残留、窗口底色单点 2 写、相位打点五点）"
else
  bad "SB-9 开屏序列不变量漂移（sb9z=$sb9z Gates=$(grep -c '&& library.didLoad' "$HOMEALL") WinBg=$(grep -l 'window.backgroundColor' ./*.swift 2>/dev/null | tr '\n' ' ')）"
fi
# SB-10 开屏节奏构成锁（用户 2026-11-28 裁
# 定：根治不动整体节奏）：节拍常数四件在位
# （静止 500ms / progress 线性 1.0s / 再等
# 1.0s / 淡出 0.26 或减弱动态时 0）；退出门
# 段内无第三条件、无睡眠/延时（不许以加等待
# Task.sleep/asyncAfter 均不得入段）。
if has '500_000_000' "$SPLASH" \
   && has '.linear(duration: 1.0)' "$SPLASH" \
   && has '1_000_000_000' "$SPLASH" \
   && has 'exitDuration = reduceMotion ? 0 : 0.26' "$SPLASH" \
   && ! echo "$GATESEG" | grep -q 'homeContentReady' \
   && ! echo "$GATESEG" | grep -q 'Task.sleep' \
   && ! echo "$GATESEG" | grep -q 'asyncAfter'; then
  ok "SB-10 开屏节奏构成未动（500ms 静止 + 线性 1.0s + 1.0s + 淡出 0.26/0、退出门无第三条件无延时）"
else
  bad "SB-10 开屏节奏构成漂移（节拍常数或退出门形态被改动）"
fi
# SB-11 回答者唯一性（impl_statusbar_native_
# adaptation，用户方案第三条）：preferred
# StatusBarStyle 的 override 实现全仓代码恰
# 一处且在根容器文件；childForStatusBar
SBCODE=$(for f in ./*.swift; do grep -v '^[[:space:]]*//' "$f"; done)
if [ "$(echo "$SBCODE" | grep -c 'override var preferredStatusBarStyle')" = 1 ] \
   && [ "$(grep -c 'override var preferredStatusBarStyle' MomentStatusBarRoot.swift)" = 1 ] \
   && [ "$(echo "$SBCODE" | grep -c 'childForStatusBarStyle')" = 1 ] \
   && has 'override var childForStatusBarStyle' MomentStatusBarRoot.swift \
   && [ "$(echo "$SBCODE" | grep -c 'setNeedsStatusBarAppearanceUpdate')" = 1 ] \
   && has 'setNeedsStatusBarAppearanceUpdate' MomentStatusBarEngine.swift \
   && has 'beginSurface(.editor' "$TRANS" \
   && has 'beginSurface(.image' "$TRANS" \
   && has 'endSurface(.editor' "$TRANS" \
   && has 'endSurface(.image' "$TRANS"; then
  ok "SB-11 回答者唯一（override 恰一@根容器 + child 恒 nil 恰一 + 重问请求恰一@引擎 + 两承载只登记面）"
else
  bad "SB-11 回答者唯一性漂移（ovr=$(echo "$SBCODE" | grep -c 'override var preferredStatusBarStyle') child=$(echo "$SBCODE" | grep -c 'childForStatusBarStyle') upd=$(echo "$SBCODE" | grep -c 'setNeedsStatusBarAppearanceUpdate')）"
fi
# SB-12 像素保底禁区与形态（用户方案第二
# 条）：状态栏三文件代码内整屏截图 API 零
# 命中（drawHierarchy / snapshotView /
# UIGraphicsImageRenderer / UIGraphics
# 波次 2 改判（2026-12-07）：视频帧采样器
# videoCenter 为零消费死件、线 A 退役删净
# （含 AVFoundation import），原两 AV 在位腿
# 改判零残留腿，禁区与现行采样器形态不变；
# 形态腿升级 python 精确计数（PD73 腾位）。
SB12OUT=$(python3 - <<'PYEOF'
import pathlib
pix = pathlib.Path("MomentStatusBarPixel.swift").read_text(encoding="utf-8")
code = "\n".join(
    ln for ln in pix.splitlines()
    if not ln.lstrip().startswith("//"))
want = [("cropping(", 1), ("render(in:", 4),
        ("videoCenter", 0), ("AVPlayerItemVideoOutput", 0),
        ("copyPixelBuffer", 0), ("import AVFoundation", 0)]
bad = [p for p, n in want if code.count(p) != n]
print("SB12 FAIL " + ";".join(bad) if bad else "SB12 OK")
PYEOF
)
if [ "$(for f in MomentStatusBarEngine.swift MomentStatusBarRoot.swift MomentStatusBarPixel.swift; do grep -v '^[[:space:]]*//' "$f"; done | grep -cE 'drawHierarchy|snapshotView|UIGraphicsImageRenderer|UIGraphicsBeginImageContext')" = 0 ] \
   && [ "$(grep -v '^[[:space:]]*//' MomentStatusBarPixel.swift | grep -c 'UIWindow')" = 0 ] \
   && [ "$SB12OUT" = "SB12 OK" ]; then
  ok "SB-12 采样禁区（三文件代码截图 API 零命中 + 像素文件无 UIWindow）+ 采样器形态在位 + 视频采样死件零残留"
else
  bad "SB-12 采样禁区/形态漂移（shot=$(for f in MomentStatusBarEngine.swift MomentStatusBarRoot.swift MomentStatusBarPixel.swift; do grep -v '^[[:space:]]*//' "$f"; done | grep -cE 'drawHierarchy|snapshotView|UIGraphicsImageRenderer|UIGraphicsBeginImageContext') win=$(grep -v '^[[:space:]]*//' MomentStatusBarPixel.swift | grep -c 'UIWindow')）"
fi
# SB-13 参数单源（用户给定四值：阈值 0.45 /
# 去抖 48ms / 驻留 120ms / 淡变 160ms；像素
# 未就绪超时 1.0 为 fix_statusbar_sampling_
# integrity 对照案 L3 口径补入、同单源）：
# 改判随迁、判据不变）；相对明度函数 func luminance(
if [ "$(grep -c 'luminanceThreshold: CGFloat = 0.45' MomentStatusBarEngine.swift)" = 1 ] \
   && [ "$(grep -c 'debounce: TimeInterval = 0.048' MomentStatusBarEngine.swift)" = 1 ] \
   && [ "$(grep -c 'minDwell: TimeInterval = 0.120' MomentStatusBarEngine.swift)" = 1 ] \
   && [ "$(grep -c 'fade: TimeInterval = 0.160' MomentStatusBarEngine.swift)" = 1 ] \
   && [ "$(grep -v '^[[:space:]]*//' MomentStatusBarEngine.swift | grep -c 'pixelReadyTimeout: TimeInterval = 1.0')" = 1 ] \
   && [ "$(grep -l 'luminanceThreshold' ./*.swift | tr '\n' ' ')" = "./MomentBridgeUITestProbes.swift ./MomentStatusBarEngine.swift " ] \
   && [ "$(for f in ./*.swift; do cat "$f"; done | grep -c 'func luminance(')" = 1 ]; then
  ok "SB-13 参数单源（五常数引擎各恰一 + 阈值名/明度函数全仓单点）"
else
  bad "SB-13 参数单源漂移（thr=$(grep -c 'luminanceThreshold: CGFloat = 0.45' MomentStatusBarEngine.swift) files=$(grep -l 'luminanceThreshold' ./*.swift | tr '\n' ' ')）"
fi
# SB-14 触发接线（触发口径：scrollViewDid
# Scroll / viewDidLayoutSubviews 节流 +
# 落定必实算）：图面段内像素源注册/滚动重
# 估/拆卸清源在位；MomentApp 根包装与底层
SBZOOM=$(awk '/struct ZoomableImageView/,/^struct ItemImageView/' "$IMGVALL")
if echo "$SBZOOM" | grep -q 'registerStatusBarSource' \
   && echo "$SBZOOM" | grep -q 'scrollViewDidScroll' \
   && echo "$SBZOOM" | grep -q 'setImagePixelSource(nil)' \
   && has 'StatusBarRootContainer(' "$SRC" \
   && has 'StatusBarEngine.shared.setBase(' "$SRC" \
   && has 'StatusBarPixel.imagePoint' "$IMGVALL" \
   && has 'SplashBandData.centerColor' MomentStatusBarEngine.swift \
   && has 'func centerColor(' MomentSplash.swift; then
  ok "SB-14 触发接线（图面注册/滚动/清源 + 根包装/底层报告 + 开屏数据输入在位）"
else
  bad "SB-14 触发接线漂移（zoomreg=$(echo "$SBZOOM" | grep -c 'registerStatusBarSource') zoomscroll=$(echo "$SBZOOM" | grep -c 'scrollViewDidScroll')）"
fi
# SB-15 外观切换确定性触发（补遗 fix_
# statusbar_appearance_trigger，用户
# 2026-11-28 15:02）：外观订阅点恰一——
# 根容器 traitCollectionDidChange 以
SBROOT=$(grep -v '^[[:space:]]*//' MomentStatusBarRoot.swift)
SBENG=$(grep -v '^[[:space:]]*//' MomentStatusBarEngine.swift)
if [ "$(echo "$SBROOT" | grep -c 'override func traitCollectionDidChange')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'previous?.userInterfaceStyle')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'noteAppearanceChanged')" = 1 ] \
   && [ "$(echo "$SBCODE" | grep -c 'noteAppearanceChanged')" = 2 ] \
   && [ "$(echo "$SBENG" | grep -c 'func noteAppearanceChanged')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'evaluate(deterministic: true)')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'trigger: "appearance"')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'STATUSBAR appearance')" = 1 ]; then
  ok "SB-15 外观确定性触发（订阅点恰一@根容器 style 过滤 + 引擎确定性入口/直落/证据行在位）"
else
  bad "SB-15 外观确定性触发漂移（rootCall=$(echo "$SBROOT" | grep -c 'noteAppearanceChanged') all=$(echo "$SBCODE" | grep -c 'noteAppearanceChanged') det=$(echo "$SBENG" | grep -c 'evaluate(deterministic: true)'))"
fi
# SB-16 数据面 trait 解析普查锁（补遗定
# 案二的防回潮：全数据面明度以当前 trait
# 解析的有效色算，不裸算存储色值）：引
# 擎内 resolvedColor(with: 恰四（根/救
# 行形入账），编辑承载闭包原一处不变；判据
if [ "$(echo "$SBENG" | grep -c 'resolvedColor(with:')" = 4 ] \
   && [ "$(echo "$SBENG" | grep -c 'userInterfaceStyle')" = 1 ] \
   && [ "$(grep -c 'resolvedColor(with:' "$TRANS")" = 3 ] \
   && [ "$(grep -c 'UIColor { traits in' "$TOKENS")" = 1 ] \
   && [ "$(grep -c 'traits.userInterfaceStyle == .dark' "$TOKENS")" = 1 ]; then
  ok "SB-16 数据面 trait 解析（引擎 resolved ×4 + 开屏 trait 选数 + 编辑闭包 resolved ×1 + 带区自量测 resolved ×2 + memoBgUI 动态色形态）"
else
  bad "SB-16 数据面 trait 解析漂移（eng=$(echo "$SBENG" | grep -c 'resolvedColor(with:') trans=$(grep -c 'resolvedColor(with:' "$TRANS") dyn=$(grep -c 'UIColor { traits in' "$TOKENS"))"
fi
# SB-18 采样完整性（fix_statusbar_sampling_
# integrity，对照壳 App 采样翻车案 L1–L4）：
# 采样三态在采样层成型（结果枚举 + 失败原因
# 码四枚 + imagePoint 回三态恰一签名）；引
SBPIX=$(grep -v '^[[:space:]]*//' MomentStatusBarPixel.swift)
if [ "$(echo "$SBPIX" | grep -c 'enum StatusBarPixelOutcome')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'enum StatusBarPixelFailure')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'case noRaster')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'case degenerate')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'case crop')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'case transparent')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'func imagePoint(')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'func readSinglePixel(')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c '\-> StatusBarPixelOutcome')" = 4 ] \
   && [ "$(echo "$SBPIX" | grep -c 'return .failed(.noRaster)')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'return .failed(.degenerate)')" = 2 ] \
   && [ "$(echo "$SBPIX" | grep -c 'return .failed(.crop)')" = 3 ] \
   && [ "$(echo "$SBPIX" | grep -c 'return .failed(.transparent)')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'return .notCovered')" = 2 ] \
   && [ "$(echo "$SBPIX" | grep -c 'return .measured(color)')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c '\-> StatusBarPixelOutcome')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'func imageInput(')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'case .measured(let color):')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'case .notCovered:')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'case .failed(let reason):')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'case .notReady:')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'STATUSBAR defer surface=')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'STATUSBAR fallback surface=')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'pixelDeferServed')" -ge 3 ] \
   && [ "$(echo "$SBENG" | grep -c 'px=\\(\$0)')" = 2 ] \
   && [ "$(echo "$SBZOOM" | grep -c 'intersection(sv.convert')" = 1 ] \
   && [ "$(echo "$SBZOOM" | grep -c 'return .notCovered')" = 2 ] \
   && [ "$(echo "$SBZOOM" | grep -c 'return .notReady')" = 2 ]; then
  ok "SB-18 采样完整性（三态成型 + 引擎四态消费 + 裁剪感知覆盖门 + 暂缓两行 + 读数 px 分账）"
else
  bad "SB-18 采样完整性漂移（outcome=$(echo "$SBPIX" | grep -c 'enum StatusBarPixelOutcome') imageInput=$(echo "$SBENG" | grep -c 'func imageInput(') gate=$(echo "$SBZOOM" | grep -c 'intersection(sv.convert') defer=$(echo "$SBENG" | grep -c 'STATUSBAR defer surface='))"
fi
# SB-19 带下内容采样（fix_statusbar_band_
# content）：带下可为媒体内容的面（root/
# editor）答案由带下实景驱动——条带采样器
# 在采样层成型（bandStrip + 节流持有类）；
SBAPP2=$(grep -v '^[[:space:]]*//' "$SRC")
SBAPP2H=$(grep -v '^[[:space:]]*//' "$HOMEALL")
# SBEDT/SBAPP2E 沿革：拆分 B13 后 updateScrollY
# 与 bandTriggerProbe 随 EditorView 迁
# MomentEditorView.swift——SBEDT 取段改指
# $EVIEW、bandTriggerProbe 两腿改自 SBAPP2E
SBAPP2E=$(grep -v '^[[:space:]]*//' "$EVIEWALL")
# SBEDT 段锚沿革：updateScrollY 随分道E二次
# 拆分 Content 分册放宽去 private，锚随改。
SBEDT=$(awk '/func updateScrollY/,/^    }$/' "$EVIEWALL")
if [ "$(echo "$SBPIX" | grep -c 'func bandStrip(')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'class StatusBarBandSampler')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'func sample(layer:')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'setBandContentSource')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'bandSampler')" = 2 ] \
   && [ "$(echo "$SBENG" | grep -c 'func setBandContentSource(')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'func consumeBandOutcome(')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'entry.surface == .root || entry.surface == .editor')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'bandDeferSurface')" = 4 ] \
   && [ "$(echo "$SBEDT" | grep -c 'StatusBarEngine.shared.inputChanged()')" = 1 ] \
   && [ "$(echo "$SBAPP2E" | grep -c 'var bandTriggerProbe')" = 1 ] \
   && [ "$(echo "$SBAPP2E" | grep -c '\.background(bandTriggerProbe)')" = 1 ] \
   && [ "$(echo "$SBAPP2H" | grep -c 'func noteHomeScrolled(')" = 1 ] \
   && [ "$(echo "$SBAPP2H" | grep -c 'noteHomeScrolled(d)')" = 1 ] \
   && [ "$(( $(echo "$SBAPP2" | grep -c 'StatusBarEngine.shared.inputChanged()') + $(echo "$SBAPP2E" | grep -c 'StatusBarEngine.shared.inputChanged()') + $(echo "$SBAPP2H" | grep -c 'StatusBarEngine.shared.inputChanged()') + $(grep -v '^[[:space:]]*//' "$IMGVALL" | grep -c 'StatusBarEngine.shared.inputChanged()') ))" = 8 ]; then
  ok "SB-19 带下内容采样（条带采样器 + 根容器登记 + 引擎带内容优先 + 滚动触发三线 + inputChanged 普查 8）"
else
  bad "SB-19 带下内容采样漂移（strip=$(echo "$SBPIX" | grep -c 'func bandStrip(') reg=$(echo "$SBROOT" | grep -c 'setBandContentSource') consume=$(echo "$SBENG" | grep -c 'func consumeBandOutcome(') trig=$(echo "$SBAPP2" | grep -c 'StatusBarEngine.shared.inputChanged()'))"
fi

# SB-20 落定收敛机制锁（fix_statusbar_
# appearance_toggle）：触发与内容落定解耦
# 的构造单点——评估单点武装收敛链
# （armSettle 出现 = 定义 + 评估入口 + 失
# 订阅、两件桥探针注册。负对照：摘评估入
SBUIT=$(grep -v '^[[:space:]]*//' "$UITESTALL")
if [ "$(echo "$SBENG" | grep -c 'func invalidate()')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'func noteForeground()')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'armSettle()')" = 3 ] \
   && [ "$(echo "$SBENG" | grep -c 'func settleTick()')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'StatusBarSettleDriver')" = 2 ] \
   && [ "$(echo "$SBENG" | grep -c 'settleBudget')" = 3 ] \
   && [ "$(echo "$SBENG" | grep -c 'settleCadence')" = 2 ] \
   && [ "$(echo "$SBENG" | grep -c 'pixelDeferPx')" = 6 ] \
   && [ "$(echo "$SBENG" | grep -c 'px: "failed:')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'cachedStyle')" = 3 ] \
   && [ "$(echo "$SBPIX" | grep -c 'style: UIUserInterfaceStyle')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'noteForeground()')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'StatusBarHostingController')" = 4 ] \
   && [ "$(echo "$SBROOT" | grep -c 'override func viewDidLayoutSubviews')" = 2 ] \
   && [ "$(echo "$SBROOT" | grep -c 'StatusBarEngine.shared.invalidate()')" = 1 ] \
   && [ "$(echo "$SBUIT" | grep -c '"statusbar_appearance"')" = 2 ] \
   && [ "$(echo "$SBUIT" | grep -c '"statusbar_band"')" = 2 ] \
   && [ "$(echo "$SBUIT" | grep -c 'func statusbarAppearance()')" = 1 ] \
   && [ "$(echo "$SBUIT" | grep -c 'func statusbarBand()')" = 1 ]; then
  ok "SB-20 settle-convergence wiring (evaluate-armed loop, hosting-layout invalidation, foreground entry, sampler style key, band-failure deferral, two probes)"
else
  bad "SB-20 settle-convergence lock broken (fix_statusbar_appearance_toggle)"
fi
# SB-17 根容器满幅锁（fix_statusbar_root_
# fullbleed）：根段 representable 须挂
# .ignoresSafeArea() 满幅承载（@main 段内
# 恰一——根内容树不被框架收进安全区矩形，
# 拼接类）同样判红（负对照实证）。
SBAPP=$(awk '/^@main/,0' "$SRC")
if [ "$(echo "$SBAPP" | grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'host\.view\.backgroundColor = \.clear[[:space:]]*$')" = 1 ]; then
  ok "SB-17 根容器满幅（根段 ignoresSafeArea 恰一 + embed 托管视图背景 clear 恰一）"
else
  bad "SB-17 根容器满幅漂移（app=$(echo "$SBAPP" | grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$') clear=$(echo "$SBROOT" | grep -c 'host\.view\.backgroundColor = \.clear[[:space:]]*$'))"
fi

echo "[54] 审计 0.9.62 收尾（批 1+2+7 余项：E-03 原子写 / E-05① 本体打点接线 / E-05③ PdfMaker / A-02 附记 / E-02 配套；定案 fix_audit_0962_b127.md）"
# AU54-1 DiagLog 原子写（AUD-E-03）：write 函
# 数体内 .atomic 恰 1——Diag 落盘改同目录临
# 时文件 + rename 替换，写盘中崩溃旧文件完
# 好（原为全家唯一非原子落盘面）。
DW54=$(awk '/    private func write<T: Encodable>/,/^    \}$/' "$DIAG")
if [ "$(echo "$DW54" | grep -c 'options: .atomic')" = 1 ]; then
  ok "AU54-1 DiagLog.write 原子写（.atomic 在位）"
else
  bad "AU54-1 DiagLog.write 原子写漂移（.atomic 缺失）"
fi
# AU54-2 撤销本体打点接线（AUD-E-05①）：
# EditorModel init 注入 eventSink 恰 1 处 +
# Diag 词形「EDIT undo core 」在位；代记收
# 敛——logHistoryFeed 与 clampedBefore 全文
if [ "$(grep -c 'history.eventSink = {' "$EMODELALL")" = 1 ] \
   && has 'EDIT undo core ' "$EMODELALL" \
   && [ "$(grep -c 'logHistoryFeed' "$SRC")" = 0 ] \
   && [ "$(grep -c 'clampedBefore' "$SRC")" = 0 ] \
   && [ "$(grep -c 'eventSink?("dedup' "$UNDO")" = 2 ] \
   && [ "$(grep -c 'eventSink?("clamp' "$UNDO")" = 2 ] \
   && [ "$(grep -c 'eventSink?("step-empty' "$UNDO")" = 2 ]; then
  ok "AU54-2 eventSink 接线单点 + 代记零残留 + 引擎三类出口各 2"
else
  bad "AU54-2 eventSink 接线/代记残留/引擎出口漂移（sink=$(grep -c 'history.eventSink = {' "$EMODELALL") 代记=$(grep -c 'logHistoryFeed' "$EMODELALL")）"
fi
# AU54-3 撤销引擎事件行为表驱动：MomentUndo
# 与内嵌断言体以宿主 swiftc 编译运行——捕获
# eventSink 断言事件序列：同键连馈出 dedup、
# 101 条馈入出 clamp（逐出 1）、空栈 undo/
E54D=$(mktemp -d)
cat > "$E54D/main.swift" <<'SINKEOF'
// AUD-E-05① 引擎事件序列表驱动（verify [54] AU54-3）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

// 同键连馈 → dedup 事件恰一（第二馈命中）
var events: [String] = []
var h = UndoHistoryCore<String>()
h.eventSink = { events.append($0) }
_ = h.recordOpBoundary(payload: "A", key: "A",
                       sel: nil)
_ = h.recordOpBoundary(payload: "A", key: "A",
                       sel: nil)
check(events.count == 1
      && events[0].hasPrefix("dedup side=undo"),
      "dedup event")

// 101 条相异馈入 → clamp 事件恰一（逐出 1）
events = []
var h2 = UndoHistoryCore<String>()
h2.eventSink = { events.append($0) }
for i in 0...100 {
    _ = h2.recordOpBoundary(payload: "k\(i)",
                            key: "k\(i)", sel: nil)
}
check(events.count == 1
      && events[0].hasPrefix("clamp side=undo n=1"),
      "clamp event")

// 空栈步进 → step-empty 事件（undo/redo 各一）
events = []
var h3 = UndoHistoryCore<String>()
h3.eventSink = { events.append($0) }
_ = h3.performUndo(currentPayload: "x",
                   currentKey: "x", currentSel: nil)
_ = h3.performRedo(currentPayload: "x",
                   currentKey: "x", currentSel: nil)
check(events == ["step-empty side=undo",
                 "step-empty side=redo"],
      "step-empty events")

if failures == 0 {
    print("UNDO_SINK_PASS")
} else {
    print("UNDO_SINK_FAIL \(failures)")
    exit(1)
}
SINKEOF
SWIFTC54=""
for c54 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c54" ] && [ -x "$c54" ]; then
    SWIFTC54="$c54"; break
  fi
done
if [ -n "$SWIFTC54" ] \
   && "$SWIFTC54" -O -o "$E54D/sink_test" \
        "$UNDO" "$E54D/main.swift" 2>"$E54D/err.log" \
   && [ "$("$E54D/sink_test" 2>/dev/null)" = "UNDO_SINK_PASS" ]; then
  ok "AU54-3 引擎事件序列表驱动全过（dedup/clamp/step-empty）"
else
  bad "AU54-3 引擎事件序列表驱动失败（swiftc=$SWIFTC54，详见编译/运行输出）"
fi
# AU54-4 PdfMaker 失败原因行（AUD-E-05③）：
# 两失败路径（导航失败 / createPDF 失败）各
# 一行带原因，全文件各恰 1——上层只报成败、
# 本体记因。沿革：上帝文件拆分 B2 后
if [ "$(grep -c 'PDF make nav failed' "$EXPORT")" = 1 ] \
   && [ "$(grep -c 'PDF make create failed' "$EXPORT")" = 1 ]; then
  ok "AU54-4 PdfMaker 两失败路径带原因 Diag 行（各 1）"
else
  bad "AU54-4 PdfMaker 失败原因行漂移"
fi
# AU54-5 haystack meta.url 滤 data:（AUD-
# A-02 附记）：searchHaystack 体内 url 键同
# 口径守卫在位（与 attrs 两处同形态：非
# data: 才入拼装文本）。
HS54=$(awk '/    static func searchHaystack\(of memo: MemoItem\) -> String \{/,/^    \}$/' "$LIBALL")
if [ "$(echo "$HS54" | grep -cF 'key == "url"')" = 1 ] \
   && [ "$(echo "$HS54" | grep -cF 's.hasPrefix("data:")')" = 1 ]; then
  ok "AU54-5 haystack meta.url data: 过滤在位"
else
  bad "AU54-5 haystack meta.url 过滤漂移"
fi
# AU54-6 opsValidate 拆集配套（AUD-E-02）：
# 可 guard 集显式声明 + 不可 guard 集以
# subtracting 派生（禁手抄第二份名单）+ 回
# 报含 unguardedSteps 字段且 valid 判据含
if has 'static let guardableOpsSteps' "$BOPSALL" \
   && has 'knownOpsSteps.subtracting(guardableOpsSteps)' "$BOPSALL" \
   && has '"unguardedSteps": unguardedSteps' "$BOPSALL" \
   && has '&& unguardedSteps.isEmpty' "$BOPSALL"; then
  ok "AU54-6 opsValidate 拆集（派生单源 + 回报/判据在位）"
else
  bad "AU54-6 opsValidate 拆集漂移"
fi

echo "[55] 图片加载键控（fix_image_card_load）"
# IMG55-1 键控单点：纯核心三符号在位 + loader
# 已接闸门、旧一次性闩锁（private var started）
# 零残留——闩锁回潮即红（本症根因本体）。
# 拆分 B6 沿革：loader 接闸门点（private var
if has 'struct ImageSourceKey' "$IMGCORE" \
   && has 'enum ImageLoadDecision' "$IMGCORE" \
   && has 'struct ImageLoadGate' "$IMGCORE" \
   && [ "$(grep -c 'private var started' "$SRC")" = 0 ] \
   && [ "$(grep -c 'ImageLoadGate' "$MDECALL")" -ge 1 ]; then
  ok "IMG55-1 键控单点（核心三符号 + loader 接闸门 + started 闩锁零残留）"
else
  bad "IMG55-1 键控单点漂移（核心符号/闸门接线/started 残留）"
fi
# IMG55-2 闸门行为表驱动：MomentImageLoad.swift
# 与内嵌断言体以宿主 swiftc 编译运行——呈键序
# 列（首呈/同键跳过/键变重载/nil↔fid↔url 迁
# 移）+ currentKey 跟踪 + hasSource/diagTag 形
IMG55D=$(mktemp -d)
cat > "$IMG55D/main.swift" <<'IMGEOF'
// 图片加载闸门纯核心表驱动（verify [54] IMG55-2）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

var g = ImageLoadGate()
check(g.offer(fileId: nil, urlString: nil)
        == .start, "first nil start")
check(g.offer(fileId: nil, urlString: nil)
        == .skip, "same nil skip")
check(g.offer(fileId: "att-a", urlString: nil)
        == .reload, "nil to fid reload")
check(g.offer(fileId: "att-a", urlString: nil)
        == .skip, "same fid skip")
check(g.offer(fileId: "att-b", urlString: nil)
        == .reload, "fid swap reload")
check(g.offer(fileId: nil, urlString: nil)
        == .reload, "fid to nil reload")
check(g.offer(fileId: nil,
              urlString: "https://x.test/a.png")
        == .reload, "nil to url reload")
check(g.offer(fileId: nil,
              urlString: "https://x.test/a.png")
        == .skip, "same url skip")
check(g.currentKey == ImageSourceKey(
        fileId: nil,
        urlString: "https://x.test/a.png"),
      "currentKey tracks last")
check(!ImageSourceKey(fileId: nil,
        urlString: nil).hasSource,
      "nosource hasSource false")
check(ImageSourceKey(fileId: "att-a",
        urlString: nil).hasSource,
      "fid hasSource true")
check(ImageSourceKey(fileId: "att-a",
        urlString: nil).diagTag == "fid=att-a",
      "diagTag fid")
check(ImageSourceKey(
        fileId: nil,
        urlString: "https://x.test/a.png")
        .diagTag == "url=x.test",
      "diagTag url host")
check(ImageSourceKey(fileId: nil,
        urlString: nil).diagTag == "none",
      "diagTag none")

if failures == 0 {
    print("IMGLOAD_GATE_PASS")
} else {
    print("IMGLOAD_GATE_FAIL \(failures)")
}
IMGEOF
SWIFTC55=""
for c54 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c54" ] && [ -x "$c54" ]; then
    SWIFTC55="$c54"; break
  fi
done
if [ -n "$SWIFTC55" ] \
   && "$SWIFTC55" -O -o "$IMG55D/img_test" \
        "$IMGCORE" "$IMG55D/main.swift" 2>"$IMG55D/err.log" \
   && [ "$("$IMG55D/img_test" 2>/dev/null)" = "IMGLOAD_GATE_PASS" ]; then
  ok "IMG55-2 闸门行为表驱动全过（呈键序列/键跟踪/标签形态）"
else
  bad "IMG55-2 闸门行为表驱动失败（swiftc=$SWIFTC55，详见编译/运行输出）"
  sed 's/^/    IMG55-2: /' "$IMG55D/err.log" | head -5
  "$IMG55D/img_test" 2>/dev/null | sed 's/^/    IMG55-2: /' | head -5
fi
rm -rf "$IMG55D"
# IMG55-3 变化钩子计数：三块视图（图片/图文/
# 视频）各有 fileId+imageURL 双钩、ItemImageView
# 有 fileId+urlString 双钩——只改闸门不补钩子
# 则重演算无人再呈、照样不刷（诊断 §6.2）。
if [ "$(( $(grep -c 'onChange(of: block.fileId)' "$SRC") + $(grep -c 'onChange(of: block.fileId)' "$BVIEWSALL") + $(grep -c 'onChange(of: block.fileId)' "$VIDEO") + $(grep -c 'onChange(of: block.fileId)' "$IMGVALL") ))" = 3 ] \
   && [ "$(( $(grep -c 'onChange(of: block.imageURL)' "$SRC") + $(grep -c 'onChange(of: block.imageURL)' "$BVIEWSALL") + $(grep -c 'onChange(of: block.imageURL)' "$VIDEO") + $(grep -c 'onChange(of: block.imageURL)' "$IMGVALL") ))" = 3 ] \
   && [ "$(grep -c 'onChange(of: fileId)' "$IMGVALL")" -ge 1 ] \
   && [ "$(grep -c 'onChange(of: urlString)' "$IMGVALL")" -ge 1 ]; then
  ok "IMG55-3 变化钩子（块三视图双钩 3+3、瓦面双钩在位）"
else
  bad "IMG55-3 变化钩子漂移（block.fileId=$(( $(grep -c 'onChange(of: block.fileId)' "$SRC") + $(grep -c 'onChange(of: block.fileId)' "$BVIEWSALL") + $(grep -c 'onChange(of: block.fileId)' "$VIDEO") )) block.imageURL=$(( $(grep -c 'onChange(of: block.imageURL)' "$SRC") + $(grep -c 'onChange(of: block.imageURL)' "$BVIEWSALL") + $(grep -c 'onChange(of: block.imageURL)' "$VIDEO") ))）"
fi
# IMG55-4 gallery 项键：GalleryBlockView 段内
# offset 身份零残留 + tileEntries 在位（定义 +
# ForEach 消费）。
# （取段沿革：拆分 B9 后 GalleryBlockView 随
IMG55SEG=$(sed -n '/^struct GalleryBlockView/,/^struct [A-Z]/p' "$BVIEWSALL")
if [ "$(printf '%s' "$IMG55SEG" | grep -c 'id: \.offset')" = 0 ] \
   && [ "$(printf '%s' "$IMG55SEG" | grep -c 'tileEntries')" -ge 2 ] \
   && has 'GalleryTileEntry' "$BVIEWSALL"; then
  ok "IMG55-4 gallery 项键（段内 offset 身份 0 + tileEntries 定义/消费在位）"
else
  bad "IMG55-4 gallery 项键漂移（offset 残留或 tileEntries 缺失）"
fi
# IMG55-5 Diag 行：重载起始/成功成对（IMG
# reload + IMG reload ok）、nil 源首行、视频
# 三静默出口 + 无源行（VIDEO prepare 四行）与
# prepare 键控（preparedKey）在位。沿革：拆
if [ "$(grep -c 'IMG reload ' "$MDECALL")" -ge 2 ] \
   && [ "$(grep -c 'IMG reload ok' "$MDECALL")" = 1 ] \
   && [ "$(grep -c 'IMG load nosource' "$MDECALL")" = 1 ] \
   && [ "$(grep -c 'VIDEO prepare ' "$VIDEO")" -ge 4 ] \
   && [ "$(grep -c 'preparedKey' "$VIDEO")" -ge 3 ]; then
  ok "IMG55-5 Diag 行（IMG 重载成对/nil 源首行 + VIDEO 出口四行/键控）"
else
  bad "IMG55-5 Diag 行漂移（IMG reload=$(grep -c 'IMG reload ' "$MDECALL") VIDEO=$(grep -c 'VIDEO prepare ' "$VIDEO") preparedKey=$(grep -c 'preparedKey' "$VIDEO")）"
fi
# IMG55-6 场景与矩阵：两景名 + 两场景体 + 媒
# 体夹具接线（mediaFids 多处）在位；覆盖矩阵
# EDT-60/EDT-61 已登记。
if has 'image_block_seated_load' "$UITESTALL" \
   && has 'gallery_items_follow' "$UITESTALL" \
   && has 'UITestScenarioImageSeated' "$UITESTALL" \
   && has 'UITestScenarioGalleryFollow' "$UITESTALL" \
   && [ "$(grep -c 'mediaFids' "$UITESTALL")" -ge 3 ] \
   && has 'EDT-60' ../../../../docs/archive/selftest/plan_selftest_coverage.md \
   && has 'EDT-61' ../../../../docs/archive/selftest/plan_selftest_coverage.md; then
  ok "IMG55-6 场景与矩阵（两景/两体/夹具接线 + EDT-60/61 登记）"
else
  bad "IMG55-6 场景与矩阵漂移（景名/场景体/夹具/矩阵登记任一缺失）"
fi
# IMG55-7 构建名单：新文件同名单全覆盖（计数
# 一致）+ imageload.o 恰 2 处（自有遍产出 +
# 链接行，仿 SB-5）。改判（0.9.119 合流，
# R51）：原锚 MomentXSel.swift 随文本层原生
# （同为全遍覆盖、DT46-6 集合恒等已证），
if [ "$(grep -c 'MomentImageLoad.swift' "$SH")" = "$(grep -c 'MomentBridgeExportProbePixel.swift' "$SH")" ] \
   && [ "$(grep -c 'imageload.o' "$SH")" = 2 ]; then
  ok "IMG55-7 构建名单（ImageLoad 与 ExportProbePixel 计数一致 + imageload.o ×2）"
else
  bad "IMG55-7 构建名单漂移（ImageLoad=$(grep -c 'MomentImageLoad.swift' "$SH") ExportProbePixel=$(grep -c 'MomentBridgeExportProbePixel.swift' "$SH") imageload.o=$(grep -c 'imageload.o' "$SH")）"
fi

echo "[56] 诊断/日志页宽屏收窄（AUD-C-02，用户 2026-11-28 裁定；定案 fix_diag_pages_narrow.md）"
# DG56-1 收窄钳单点：720 字面在主文件恰一处
# 且位于 wideNarrowClamp 定义内；钳调用共 2 =
# 定义行 1 + 设置族内容框本体 1。沿革：C-02
# 落码时视窗页终端卡直调钳（共 3）；同日续批
# （用户实报，fix_diaglog_header_spacing.md）
DGDEF=$(awk '/func wideNarrowClamp/,/^    }$/' "$TOKENS")
SCFDEF=$(awk '/func settingsContentFrame/,/^    }$/' "$TOKENS")
if [ "$(grep -cF '.frame(maxWidth: 720)' "$TOKENS")" = 1 ] \
   && echo "$DGDEF" | grep -qF '.frame(maxWidth: 720)' \
   && echo "$SCFDEF" | grep -q 'wideNarrowClamp()' \
   && [ "$(grep -c 'wideNarrowClamp()' "$TOKENS")" = 2 ]; then
  ok "DG56-1 收窄钳单点（720 字面恰一处 + 设置框单点入钳）"
else
  bad "DG56-1 收窄钳单点漂移（720 字面=$(grep -cF '.frame(maxWidth: 720)' "$TOKENS") 钳调用=$(grep -c 'wideNarrowClamp()' "$TOKENS")）"
fi
# DG56-2 诊断页经设置族内容框单点接入：Diag-
# View 段内含内容框调用、且原手抄顶距零残留
# （手抄三行已收敛，宽屏与六页同形态、窄屏
# 逐值等价零变化）。顶距改判 126→81 后（用
# 户 2026-11-28 裁定，fix_frame_top_inset_
# 81.md）同锁新值字面零残留，防按新值手抄。
DIAGSEG=$(awk '/^struct DiagView/,/^struct DiagLogPage/' "$DIAGVIEW")
if echo "$DIAGSEG" | grep -q 'settingsContentFrame()' \
   && [ "$(echo "$DIAGSEG" | grep -c 'padding(.top, 126)')" = 0 ] \
   && [ "$(echo "$DIAGSEG" | grep -c 'padding(.top, 81)')" = 0 ]; then
  ok "DG56-2 诊断页入收敛面（同框调用 + 手抄顶距零残留）"
else
  bad "DG56-2 诊断页收敛缺失（未接入或手抄回潮）"
fi
# DG56-3 日志视窗页终端卡入收敛面（改判）：
# C-02 时为「直调钳 + 自持三值（顶 126/横 20
# 手抄、底 40 + 安全区）」；同日续批（用户实
# 报，fix_diaglog_header_spacing.md）改整框
LOGSEG=$(sed -n '/^struct DiagLogPage/,$p' "$DIAGVIEW")
if echo "$LOGSEG" | grep -q 'settingsContentFrame()' \
   && echo "$LOGSEG" | grep -qF '.padding(.bottom, geo.safeAreaInsets.bottom)' \
   && ! echo "$LOGSEG" | grep -q '40 + geo.safeAreaInsets.bottom'; then
  ok "DG56-3 日志视窗页入收敛面（整框接入 + 安全区底距独立在位）"
else
  bad "DG56-3 日志视窗页收敛缺失或底距口径漂移"
fi

echo "[57] 首组头顶距动态适应（AUD-A-08，用户 2026-11-28 裁定；定案 fix_home_header_gap_adaptive.md）"
# HG57-1 动态规则单点：节奏字面只许 Home-
# HeaderMath 持有（groupRhythm 定义恰 1）；
# 规则函数定义恰 1、全文件调用面 3（定义 +
# gap 内调 + 组头调用点）；紧邻派生定义 +
if [ "$(grep -c 'groupRhythm: CGFloat = 28' "$HOMEALL")" = 1 ] \
   && [ "$(grep -c 'static func firstGroupTopInset' "$HOMEALL")" = 1 ] \
   && [ "$(grep -c 'firstGroupTopInset(' "$HOMEALL")" = 3 ] \
   && [ "$(grep -c 'firstGroupAboveBottomInset' "$HOMEALL")" = 2 ]; then
  ok "HG57-1 动态规则单点（节奏/函数/派生计数在位）"
else
  bad "HG57-1 动态规则单点漂移（节奏=$(grep -c 'groupRhythm: CGFloat = 28' "$HOMEALL") 函数面=$(grep -c 'firstGroupTopInset(' "$HOMEALL") 派生=$(grep -c 'firstGroupAboveBottomInset' "$HOMEALL")）"
fi
# HG57-2 两态量测（本组核心，锁量测值不锁
# 文本）：四种紧邻行的 bottom inset 一律从
# 各行定义段提取实测值（新建卡/横幅/notice
# 取 EdgeInsets bottom、占位行零 insets 记
HH57=$(awk '/^enum HomeHeaderMath \{/{f=1} f{print} f&&/^\}$/{exit}' "$HOMEALL")
NC57=$(awk '/var newCardRow/,/func groupHeader/' "$HOMEALL" | grep -oE 'bottom: [0-9]+' | head -1 | grep -oE '[0-9]+')
BN57=$(awk '/private var readonlyBannerRow/,/^    \}$/' "$HOMEALL" | grep -oE 'bottom: [0-9]+' | head -1 | grep -oE '[0-9]+')
NT57=$(awk '/private var noticeRow/,/^    \}$/' "$HOMEALL" | grep -oE 'bottom: [0-9]+' | head -1 | grep -oE '[0-9]+')
SP57=1
echo "$LV" | awk '/private var spacerRow/,/^    \}$/' | grep -qF '.listRowInsets(EdgeInsets())' && SP57=0
GS57=$(awk '/var gridHome/,/private var gridColumns/' "$HOMEALL" | awk '/VStack\(spacing: [0-9]+\)/ { match($0, /spacing: [0-9]+/); v = substr($0, RSTART + 9, RLENGTH - 9) } /if library\.isReadOnly/ { print v; exit }')
GP57=$(awk '/var gridHome/,/private var gridColumns/' "$HOMEALL" | grep -oE 'padding\(\.top, [0-9]+\)' | head -1 | grep -oE '[0-9]+')
HG57D=$(mktemp -d)
{ printf 'import Foundation\n'; printf '%s\n' "$HH57"; } > "$HG57D/core.swift"
cat > "$HG57D/main.swift" <<'HGEOF'
// 首组头顶距量测断言体（verify [57] HG57-2）：
// argv = [newCard, banner, notice, spacer,
//         gridSpacing, gridHeadTopPad]，均自源码
// 行定义段提取的实测几何（shell 侧提取）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}
let args = CommandLine.arguments
guard args.count == 7,
      let nc = Double(args[1]), let bn = Double(args[2]),
      let nt = Double(args[3]), let sp = Double(args[4]),
      let gs = Double(args[5]), let gp = Double(args[6])
else {
    print("HOME_GAP_FAIL argv")
    exit(1)
}
// 四态视觉间隔全 = 基准节奏 28（动态规则目标）。
for (name, b) in [("newCard", nc), ("banner", bn),
                  ("notice", nt), ("spacer", sp)] {
    check(HomeHeaderMath.firstGroupGap(
            aboveBottomInset: CGFloat(b)) == 28,
          "gap \(name) == 28")
    check(HomeHeaderMath.firstGroupGap(
            aboveBottomInset: CGFloat(b))
          >= HomeHeaderMath.groupRhythm,
          "gap \(name) >= rhythm")
}
// 常态（卡邻居）top = 25：原 28/6 账零变化。
check(HomeHeaderMath.firstGroupTopInset(
        aboveBottomInset: 3) == 25,
      "card neighbor top == 25")
// 下限钳不变量：b 达节奏时 top 钳 3、间隔仍
// = 28；b 超节奏时间隔随 b（> 28、不贴脸）。
check(HomeHeaderMath.firstGroupTopInset(
        aboveBottomInset: 25) == 3,
      "floor at b=25")
check(HomeHeaderMath.firstGroupGap(
        aboveBottomInset: 25) == 28,
      "gap at b=25 == 28")
check(HomeHeaderMath.firstGroupTopInset(
        aboveBottomInset: 40) == 3,
      "floor at b=40")
check(HomeHeaderMath.firstGroupGap(
        aboveBottomInset: 40) == 43,
      "gap at b=40 == 43")
// 网格两态：统一 spacing + 组头顶 padding 构
// 造恒等（横幅只增行不改 spacing）——两态同
// 输入同值 22，与窄屏各形态内节奏自洽。
check(gs + gp == 22, "grid gap == 22")

if failures == 0 {
    print("HOME_GAP_PASS")
} else {
    print("HOME_GAP_FAIL \(failures)")
    exit(1)
}
HGEOF
SWIFTC57=""
for c57 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c57" ] && [ -x "$c57" ]; then
    SWIFTC57="$c57"; break
  fi
done
if [ -n "$SWIFTC57" ] && [ -n "$NC57" ] && [ -n "$BN57" ] \
   && [ -n "$NT57" ] && [ -n "$GS57" ] && [ -n "$GP57" ] \
   && "$SWIFTC57" -O -o "$HG57D/hg_test" \
        "$HG57D/core.swift" "$HG57D/main.swift" 2>"$HG57D/err.log" \
   && [ "$("$HG57D/hg_test" "$NC57" "$BN57" "$NT57" "$SP57" "$GS57" "$GP57" 2>/dev/null)" = "HOME_GAP_PASS" ]; then
  ok "HG57-2 两态量测全过（四态间隔 28 / 常态 top 25 / 钳不变量 / 网格 22）"
else
  bad "HG57-2 两态量测失败（提取 nc=$NC57 bn=$BN57 nt=$NT57 sp=$SP57 gs=$GS57 gp=$GP57，swiftc=$SWIFTC57）"
  sed 's/^/    HG57-2: /' "$HG57D/err.log" | head -5
  "$HG57D/hg_test" "$NC57" "$BN57" "$NT57" "$SP57" "$GS57" "$GP57" 2>/dev/null | sed 's/^/    HG57-2: /' | head -5
fi
rm -rf "$HG57D"
# HG57-3 紧邻派生判定序：newCard 条件与 body
# 字面同源（!loadFailed && !isReadOnly）在
# 派生段内在位；notice 判定先于 banner 判定
# （行序 = body 行序，notice 在横幅之下紧邻
AB57=$(awk '/private var firstGroupAboveBottomInset/,/^    \}$/' "$HOMEALL")
n57a=$(echo "$AB57" | grep -nF 'notice.isEmpty' | head -1 | cut -d: -f1)
n57b=$(echo "$AB57" | grep -nF 'if library.isReadOnly { return 6 }' | head -1 | cut -d: -f1)
if echo "$AB57" | grep -qF '!library.loadFailed && !library.isReadOnly' \
   && [ -n "$n57a" ] && [ -n "$n57b" ] && [ "$n57a" -lt "$n57b" ]; then
  ok "HG57-3 紧邻派生判定序（newCard 同源 + notice 先于 banner）"
else
  bad "HG57-3 紧邻派生判定序漂移"
fi

echo "[61] 全页面内容框收敛（用户 2026-11-28 裁定：除编辑页/首页外全页对齐设置页口径；定案 fix_page_frame_align_all.md）"
# 沿革：本组原编 [58]（PF58-*），与前向删除
# 批 FD58 同号撞号；组版 0.9.63 定夺 FD 先到
# 留 [58]、本组顺延 [61] 并改断言名 PF61-*，
# 全文引用（定案报告与两批连带改判注）同步。
# page_frame_align_all.md §二）应接入页 8 页
PFSEG_SET=$(awk '/^struct SettingsView/,/^struct BackupView/' "$SETALL")
PFSEG_BAK=$(awk '/^struct BackupView/,/^struct GesturesView/' "$SETALL")
PFSEG_GES=$(awk '/^struct GesturesView/,/^struct WeatherView/' "$SETALL")
PFSEG_WEA=$(awk '/^struct WeatherView/,/^struct LanguageView/' "$SETALL")
# PFSEG_LAN 段尾锚沿革：拆分 B3 后
# ImagePageView 迁出、语言页后即 @main，
# 段尾锚改 @main（与 [13] LV 同步、段容不变）。
PFSEG_LAN=$(awk '/^struct LanguageView/,/^@main/' "$SETALL")
# PFSEG_DIA 沿革：拆分 B4 后 DiagView 迁
# MomentDiagView.swift，取段改指 $DIAGVIEW。
PFSEG_DIA=$(awk '/^struct DiagView/,/^struct DiagLogPage/' "$DIAGVIEW")
if echo "$PFSEG_SET" | grep -q 'settingsContentFrame()' \
   && echo "$PFSEG_BAK" | grep -q 'settingsContentFrame()' \
   && echo "$PFSEG_GES" | grep -q 'settingsContentFrame()' \
   && echo "$PFSEG_WEA" | grep -q 'settingsContentFrame()' \
   && echo "$PFSEG_LAN" | grep -q 'settingsContentFrame()' \
   && echo "$PFSEG_DIA" | grep -q 'settingsContentFrame()' \
   && [ "$(grep -c 'settingsContentFrame()' "$BSET")" = 1 ] \
   && [ "$(grep -c 'settingsContentFrame()' "$PERMF")" = 1 ]; then
  ok "PF61-1 内容框消费全集（应接入 8 页逐段在位）"
else
  bad "PF61-1 内容框消费全集缺页或漂移"
fi
# PF61-2 单点唯一 + 标准外字面零新增普查：
# 内容框/收窄钳定义全仓各恰一（无第二单
# 点）；判别字面全仓计数锁现状——顶 126 共
# 1（仅图片页呈现顶让，自持自分叉登记）、
# 同日续批（用户实报，fix_diaglog_header_
# spacing.md）整框入单点、自持字面清零——
# 改判「接入面」。同日顶距改判（用户
# 2026-11-28 裁定，fix_frame_top_inset_
# 81.md）：单点定义顶 126→81（上滑 ≈45pt
if [ "$(grep -h 'func settingsContentFrame' ./*.swift | wc -l)" = 1 ] \
   && [ "$(grep -h 'func wideNarrowClamp' ./*.swift | wc -l)" = 1 ] \
   && [ "$(grep -h 'padding(.top, 126)' ./*.swift | wc -l)" = 1 ] \
   && [ "$(grep -h 'padding(.top, 81)' ./*.swift | wc -l)" = 1 ] \
   && [ "$(grep -hF '.frame(maxWidth: 720)' ./*.swift | wc -l)" = 2 ] \
   && [ "$(grep -h 'padding(.horizontal, 20)' ./*.swift | wc -l)" = 6 ]; then
  ok "PF61-2 单点唯一 + 标准外字面零新增（定义 1/1 · 顶126=1 · 顶81=1 · 720框=2 · 横20=6）"
else
  bad "PF61-2 内容框普查漂移（定义=$(grep -h 'func settingsContentFrame' ./*.swift | wc -l)/$(grep -h 'func wideNarrowClamp' ./*.swift | wc -l) 顶126=$(grep -h 'padding(.top, 126)' ./*.swift | wc -l) 顶81=$(grep -h 'padding(.top, 81)' ./*.swift | wc -l) 720框=$(grep -hF '.frame(maxWidth: 720)' ./*.swift | wc -l) 横20=$(grep -h 'padding(.horizontal, 20)' ./*.swift | wc -l)）"
fi
# PF61-3 豁免/登记面守卫：盘点表非接入面保
# 持其登记形态——首页/编辑页（用户明示豁
# 免）段内零单点调用；图片页顶让 126 在位
# 且零单点调用（contain 可用区公式为既有
PFSEG_HOME=$(awk '/^struct ListView/,0' "$HOMEALL")
PFSEG_EDIT=$(awk '/^struct EditorView/,/^struct EditorHeaderView/' "$EVIEWALL")
# PFSEG_IMG 沿革：拆分 B3 后取段改指
# $IPAGE（段居新文件尾、抽至文件尾）。
PFSEG_IMG=$(awk '/^struct ImagePageView/,/^@main/' "$IPAGE")
if [ "$(echo "$PFSEG_HOME" | grep -c 'settingsContentFrame()')" = 0 ] \
   && [ "$(echo "$PFSEG_EDIT" | grep -c 'settingsContentFrame()')" = 0 ] \
   && echo "$PFSEG_IMG" | grep -q 'padding(.top, 126)' \
   && [ "$(echo "$PFSEG_IMG" | grep -c 'settingsContentFrame()')" = 0 ] \
   && [ "$(grep -c 'padding(.horizontal, 20)' "$RESCUE")" = 1 ] \
   && [ "$(grep -cF '.frame(maxWidth: 720)' "$RESCUE")" = 1 ] \
   && [ "$(grep -c 'settingsContentFrame()' "$RESCUE")" = 0 ]; then
  ok "PF61-3 豁免/登记面守卫（首页/编辑页豁免 · 图片页公式面 · 救援手抄隔离）"
else
  bad "PF61-3 豁免/登记面形态漂移"
fi

echo "[58] 前向删除块末合并（AUD-B-05，用户 2026-11-28 裁定；定案 fix_forward_delete_merge.md）"
# FD58-1 定义单点：两合并函数 + 向后最近文本
# 块 + 按键面入口各恰 1。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'func mergeBlockForward' "$EMODELALL")" = 1 ] \
  && [ "$(grep -c 'func mergeListItemForward' "$EMODELALL")" = 1 ] \
  && [ "$(grep -c 'func nearestTextBlock(after' "$EMODELALL")" = 1 ] \
  && [ "$(grep -c 'func mergeForwardFromKey' "$EMODELALL")" = 1 ]; then
  ok "FD58-1 前向合并定义四点齐全（顶层/列表项/向后查找/按键入口）"
else
  bad "FD58-1 前向合并定义缺失或重复"
fi
# FD58-2 触发两面：delegate 块末空变更支与
# handleKey 硬件 Delete 支；调用普查（两函数
# 名各 3 = 定义 + delegate + 按键入口）与
# keyboardDeleteForward 普查。改判（文本层
if [ "$(( $(grep -c 'mergeBlockForward(' "$EMODELALL") + $(grep -c 'mergeBlockForward(' "$ETEXTALL") ))" = 3 ] \
  && [ "$(( $(grep -c 'mergeListItemForward(' "$EMODELALL") + $(grep -c 'mergeListItemForward(' "$ETEXTALL") ))" = 3 ] \
  && [ "$(grep -c 'keyboardDeleteForward' "$EMODELALL")" = 1 ]; then
  ok "FD58-2 前向删除触发两面在位（delegate + 硬件按键）"
else
  bad "FD58-2 前向删除触发面漂移"
fi
# FD58-3 撤销单点：两函数段内 pushHistory 普
# 查（顶层 3 = 空支/文本/列表；列表项 5 = 表
# 内/空末项两支/末项两支），每条落变路径恰一
# 检查点 = 单撤销单元（E2 体系）。
FD58SEG_B=$(awk '/func mergeBlockForward/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
FD58SEG_L=$(awk '/func mergeListItemForward/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if [ "$(echo "$FD58SEG_B" | grep -c 'pushHistory()')" = 3 ] \
  && [ "$(echo "$FD58SEG_L" | grep -c 'pushHistory()')" = 5 ]; then
  ok "FD58-3 前向合并检查点普查（顶层 3 + 列表项 5，单撤销单元）"
else
  bad "FD58-3 前向合并检查点普查漂移"
fi
# FD58-4 原子守卫：两函数各一选中态落点 +
# Diag 同行（原子块永不被键盘删除，F-08 镜像）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'selectedBlockId = next.id' "$EMODELALL")" = 2 ] \
  && [ "$(grep -c 'EDIT merge fwd before atomic' "$EMODELALL")" = 2 ]; then
  ok "FD58-4 前向原子守卫两支（选中保留 + Diag）"
else
  bad "FD58-4 前向原子守卫漂移"
fi
# FD58-5 Diag 谱系：fwd 行恰 7（mergeBlock-
# Forward 六行：空支两行/文本/列表首项/原子/守
# 卫自身，+ 列表项原子行一行）、列表项 fwd 行
# 恰 5（表内两 case/末项两 case/空末项收敛一
if [ "$(grep -c 'EDIT merge fwd' "$EMODELALL")" = 7 ] \
  && [ "$(grep -c 'EDIT merge list-item fwd' "$EMODELALL")" = 5 ]; then
  ok "FD58-5 前向合并 Diag 谱系齐全（顶层 7 + 列表项 5）"
else
  bad "FD58-5 前向合并 Diag 谱系漂移"
fi

echo "[59] 日志视窗页页头图标钮 + 间距同源（用户 2026-11-28 实报；定案 fix_diaglog_header_spacing.md）"
# DL59-1 导出图标钮在位 + 文字胶囊零残留：
# DiagLogPage 段内含统一导出符号 + 无障碍标
# 签（diag.export 键转此一消费）；旧文字胶囊
# 构造（Text 直挂同键 + 生长式 minHeight 46）
# 单源 Icons.squareAndArrowUp，值腿改钉 $ICONS
DL59SEG=$(sed -n '/^struct DiagLogPage/,$p' "$DIAGVIEW")
if echo "$DL59SEG" | grep -qF 'Image(systemName: Icons.squareAndArrowUp)' && has 'static let squareAndArrowUp = "square.and.arrow.up"' "$ICONS" \
   && echo "$DL59SEG" | grep -qF '.accessibilityLabel(Lang.t("diag.export"))' \
   && ! echo "$DL59SEG" | grep -qF 'Text(Lang.t("diag.export"))' \
   && ! echo "$DL59SEG" | grep -qF 'frame(minHeight: 46)'; then
  ok "DL59-1 导出图标钮在位（统一符号 + 无障碍标签，文字胶囊零残留）"
else
  bad "DL59-1 导出钮形态漂移（图标缺失或文字胶囊回潮）"
fi
# DL59-2 黑卡间距同源机制锁：终端卡经设置族
# 内容框单点（settingsContentFrame）接入 +
# 安全区底距独立项在位；手抄间距字面（顶
# 126/81 / 横 20 / 底合成一行式）零残留——
# 定案报告 §二对照表）。81 为顶距改判新值
# （用户 2026-11-28 裁定，fix_frame_top_
# inset_81.md），同入零残留防按新值手抄。
if echo "$DL59SEG" | grep -q 'settingsContentFrame()' \
   && echo "$DL59SEG" | grep -qF '.padding(.bottom, geo.safeAreaInsets.bottom)' \
   && ! echo "$DL59SEG" | grep -q 'padding(.top, 126)' \
   && ! echo "$DL59SEG" | grep -q 'padding(.top, 81)' \
   && ! echo "$DL59SEG" | grep -q 'padding(.horizontal, 20)' \
   && ! echo "$DL59SEG" | grep -q '40 + geo.safeAreaInsets.bottom'; then
  ok "DL59-2 黑卡间距同源（内容框单点 + 安全区底距，手抄字面零残留）"
else
  bad "DL59-2 黑卡间距同源缺失（单点未接入或手抄回潮）"
fi

echo "[60] 权限页呈现/交互调优（fix_permissions_uiux：图标列/行距/状态色分组/胶囊标示/整行命中/切换过渡——功能与状态口径零改动，PC44 组全数不破；fix_permissions_feedback63 追加：行注请求后才显/未请求文本去除/动作标示统一图标/文案缩短与已声明组归类，PU60-3 改判、PU60-6..8 新增）"
# PU60-1 图标列锁：PermKind.icon 映射在位且
# 13 项符号齐全（段内逐字核对；符号选型口径
# 见 fix_permissions_uiux §二）。
PU60ICON=$(sed -n '/var icon: String/,/^    }/p' "$PERMF")
# （图标批沿革：13 项符号改引单源 Icons.*，段内
# 计数腿改 return Icons. 计数、抽查腿改 Icons 名
# + $ICONS 定义行逐值钉，锁值不变。）
if [ "$(grep -c 'var icon: String' "$PERMF")" = 1 ] \
   && [ "$(echo "$PU60ICON" | grep -c 'return Icons\.')" = 13 ] \
   && echo "$PU60ICON" | grep -qF 'Icons.bellBadge' && has 'static let bellBadge = "bell.badge"' "$ICONS" \
   && echo "$PU60ICON" | grep -qF 'Icons.photoOnRectangleAngled' && has 'static let photoOnRectangleAngled = "photo.on.rectangle.angled"' "$ICONS" \
   && echo "$PU60ICON" | grep -qF 'Icons.photoBadgePlus' && has 'static let photoBadgePlus = "photo.badge.plus"' "$ICONS" \
   && echo "$PU60ICON" | grep -qF 'Icons.arrowTriangle2Circlepath' && has 'static let arrowTriangle2Circlepath = "arrow.triangle.2.circlepath"' "$ICONS" \
   && echo "$PU60ICON" | grep -qF 'Icons.paperplane' && has 'static let paperplane = "paperplane"' "$ICONS"; then
  ok "PU60-1 权限行图标列（13 项符号映射齐全）"
else
  bad "PU60-1 图标列缺失或符号漂移"
fi
# PU60-2 状态色分组锁：可用态走成功令牌、受
# 阻态（已拒绝/受限制）统一警告色、成功/警告
# 令牌在呈现层各恰一处（statusTint 单点）。
if [ "$(grep -c 'case .granted, .enabled, .available, .lanOK,' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'case .denied, .restricted:' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'return T.success' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'return T.warning' "$PERMF")" = 1 ]; then
  ok "PU60-2 状态色分组（可用=成功/受阻=警告/余次级，单点）"
else
  bad "PU60-2 状态色分组漂移"
fi
# PU60-3 动作标示统一图标化锁（fix_permis-
# sions_feedback63 改判旧胶囊口径）：文字胶囊
# pillLabel 零残留、f13 喂点随胶囊退役删除；
# 标示收口 actionMark 单点（定义 1 + 调用 2：
# 改判（fix_permissions_page，用户 2026-11-
# 在位」同行改判 = 0，棘轮同行改字净 0）；
if [ "$(grep -c 'pillLabel' "$PERMF")" = 0 ] \
   && [ "$(grep -c 'private var f13' "$PERMF")" = 0 ] \
   && [ "$(grep -c 'func actionMark' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'actionMark(label: Lang.t(' "$PERMF")" = 2 ] \
   && [ "$(grep -c 'struct PermGuideGlyph: Shape' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'PermGuideGlyph()' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'accessibilityLabel(label)' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'glassControl(radius: Radius.pill)' "$PERMF")" = 0 ]; then
  ok "PU60-3 动作标示统一图标（文字胶囊零残留、字形单点一枚、圆形包裹已退役）"
else
  bad "PU60-3 动作标示形态漂移（文字胶囊回潮、字形不统一或圆形包裹回潮）"
fi
# PU60-4 整行命中锁：行动作收口单点 + 整行钮
# （RowPressStyle radius 0）恰一，胶囊不再自
# 成嵌套钮（Button { 零处）。
if [ "$(grep -c 'func rowAction' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'RowPressStyle(radius: 0)' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'Button(action: act)' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'Button {' "$PERMF")" = 0 ]; then
  ok "PU60-4 整行命中（动作行整行成钮、无嵌套钮）"
else
  bad "PU60-4 整行命中形态漂移"
fi
# PU60-5 行距与过渡锁：长文行距（intro + 行
# 注）两处同式、状态切换 0.15 easeOut 一处、
# 图标字形封顶（min(f16, 24)）一处。
if [ "$(grep -c 'lineSpacing(f12 \* 0.55)' "$PERMF")" = 2 ] \
   && [ "$(grep -c 'easeOut(duration: 0.15)' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'min(f16, 24)' "$PERMF")" = 1 ]; then
  ok "PU60-5 行距/切换过渡/字形封顶在位"
else
  bad "PU60-5 行距或过渡缺失"
fi
# PU60-6 无功能行注显示条件锁（fix_permis-
# sions_feedback63 ①⑥）：noteIsNoFeature 集
# 合恰八项（远程推送经已声明组归类改判移出、
# 注改真实状态说明），showsNote 谓词单点且
PU60NOTE=$(sed -n '/var noteIsNoFeature: Bool/,/^    }/p' "$PERMF")
if [ "$(grep -c 'var noteIsNoFeature: Bool' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'func showsNote' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'if showsNote(kind, status)' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'return status != .unknown' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'return status == .available' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'case .granted, .denied, .restricted, .writeOnly:' "$PERMF")" = 1 ] \
   && echo "$PU60NOTE" | grep -qF '.calendar' \
   && echo "$PU60NOTE" | grep -qF '.faceID' \
   && echo "$PU60NOTE" | grep -qF '.localNetwork' \
   && echo "$PU60NOTE" | grep -qF '.reminders' \
   && ! echo "$PU60NOTE" | grep -qF '.pushEnv'; then
  ok "PU60-6 无功能行注请求后才显（集合八项 + 谓词逐项条件）"
else
  bad "PU60-6 行注显示条件漂移"
fi
# PU60-7 「未请求」文本去除锁（fix_permis-
# sions_feedback63 ②）：trailing 段内状态词
# 渲染被「未定 + 请求标示在位」门挡恰一处；
# 状态词本体（Lang.t(status.langKey)）仍在
PU60TRAIL=$(sed -n '/private func trailing/,/^    }/p' "$PERMF")
if echo "$PU60TRAIL" | grep -qF 'if !(status == .notDetermined' \
   && echo "$PU60TRAIL" | grep -qF '&& showsRequest(kind, status)) {' \
   && echo "$PU60TRAIL" | grep -qF 'Text(Lang.t(status.langKey))'; then
  ok "PU60-7 未请求文本去除（与请求标示并置时隐去、余状态不动）"
else
  bad "PU60-7 未请求去除门缺失或状态词本体受损"
fi
# PU60-8 文案缩短/归类改写锁（fix_permis-
# sions_feedback63 ③⑥）：中英四键新文案逐字
# 在位、旧长文特征片段五包零残留、远程推送
# 注五语均已脱离无功能句（归类=声明+账号侧
if python3 - "$LANGDIR" <<'PYEOF'
import json, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
packs = {}
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        packs[c] = json.load(f)
new = {
  "zh-CN": {
    "perm.note_notifications": "桥接长操作完成时提醒",
    "perm.note_location": "天气使用：显示所在城市的天气",
    "perm.note_live_activities":
        "桥接长操作与场景运行正在使用",
    "perm.note_background":
        "系统调度中：热修复指令拉取与附件快照清理",
    "perm.note_push_env": "发送需账号配套"},
  "en-US": {
    "perm.note_notifications":
        "Notifies when bridge long operations finish",
    "perm.note_location":
        "In use by Weather: your city's weather",
    "perm.note_live_activities":
        "In use by bridge long operations and scenario runs",
    "perm.note_background":
        "System-scheduled: hot-fix fetch and "
        "attachment snapshot cleanup",
    "perm.note_push_env":
        "Sending requires account-side setup"},
}
for c, kv in new.items():
    for k, v in kv.items():
        if packs[c].get(k) != v:
            sys.exit(1)
old_frag = ["同一授权", "同一授權",
            "same authorization", "同じ許可です",
            "같은 권한입니다", "中开关", "中開關",
            "toggle in Settings", "で切り替えます",
            "에서 전환합니다", "已声明，系统调度",
            "已宣告，系統排程", "Declared and scheduled",
            "宣言済みでシステムがスケジュールします",
            "선언되었고 시스템이 예약합니다"]
for c in codes:
    blob = "\n".join(str(v) for v in packs[c].values())
    if any(fr in blob for fr in old_frag):
        sys.exit(1)
nofeat = {"暂无功能使用", "暫無功能使用",
          "No feature uses it yet",
          "まだ使う機能はありません",
          "아직 사용하는 기능이 없습니다"}
for c in codes:
    if packs[c]["perm.note_push_env"] in nofeat:
        sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "PU60-8 文案缩短 + 已声明组归类措辞（新文案在位、旧长文零残留）"
else
  bad "PU60-8 文案漂移（新文案缺失或旧长文回潮）"
fi

echo "[62] 实况按功能样式设计（impl_liveops_design：kind 图标/色单点 / phase 参与渲染 / 灵动岛成卡治长黑条 / 终态步名）"
# LV62-1 样式单点：LiveOpStyle 恰一处；五 kind
# 图标各恰一（映射本体）；五 kind 主题色以
# kindTint 分支在位。
if [ "$(grep -c 'enum LiveOpStyle' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c 'wrench.and.screwdriver.fill' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c '"checklist"' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c 'square.and.arrow.up.fill' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c 'square.and.arrow.down.fill' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c 'antenna.radiowaves.left.and.right' "$LIVEWIDGET")" = 1 ] \
   && has 'case .bridgeOp: return .indigo' "$LIVEWIDGET" \
   && has 'case .scenario: return .teal' "$LIVEWIDGET" \
   && has 'case .export: return .orange' "$LIVEWIDGET" \
   && has 'case .restore: return .purple' "$LIVEWIDGET" \
   && has 'case .bridge: return .blue' "$LIVEWIDGET"; then
  ok "LV62-1 kind 图标/主题色单点（五 kind 全映射）"
else
  bad "LV62-1 kind 样式单点缺失或映射漂移"
fi
# LV62-2 phase 参与渲染：三阶段覆盖图标各恰
# 一、symbol/tint 双函数以 (kind, phase) 入参
# 在位（终态/等待态覆盖 kind 本体的单点）。
if [ "$(grep -c 'checkmark.circle.fill' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c 'exclamationmark.circle.fill' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c 'pause.circle.fill' "$LIVEWIDGET")" = 1 ] \
   && has 'static func symbol(kind: LiveOpKind,' "$LIVEWIDGET" \
   && has 'static func tint(kind: LiveOpKind,' "$LIVEWIDGET"; then
  ok "LV62-2 phase 渲染分支在位（done/failed/waiting 覆盖）"
else
  bad "LV62-2 phase 渲染分支缺失"
fi
# LV62-3 minimal 态新形态：旧无色圆点零残留；
# minimal 段以 kind/阶段图标呈现；全文件经样
# 式单点取图标共五处（徽章 / 展开 trailing /
# compact 两态 / minimal）。
SEG62=$(awk '/} minimal: {/,/liveOpsKeylineTint/' "$LIVEWIDGET")
if [ "$(grep -c 'Circle()' "$LIVEWIDGET")" = 0 ] \
   && [ "$(grep -c 'Image(systemName: LiveOpStyle.symbol' "$LIVEWIDGET")" = 5 ] \
   && printf '%s' "$SEG62" | grep -q 'Image(systemName: LiveOpStyle.symbol'; then
  ok "LV62-3 minimal 态图标化（无色圆点零残留）"
else
  bad "LV62-3 minimal 态形态漂移"
fi
# LV62-4 终态步名接线：导出/导入 defer 与场
# 景 finish 的 end 步名走 liveops.done/failed
# 本地化键（机器词 export/import/finalCode
# 直传已退役）；桥操作 end 保留工具名作步名
if [ "$(grep -c 'liveops.done' "$LIBALL")" = 3 ] \
   && [ "$(grep -c 'liveops.failed' "$LIBALL")" = 3 ] \
   && [ "$(grep -c 'liveops.running' "$LIBALL")" = 3 ] \
   && [ "$(grep -c 'liveops.done' "$UITESTALL")" = 1 ] \
   && [ "$(grep -c 'liveops.failed' "$UITESTALL")" = 2 ] \
   && [ "$(( $(grep -c 'step: "export"' "$SRC") + $(grep -c 'step: "export"' "$LIBALL") ))" = 0 ] \
   && [ "$(( $(grep -c 'step: "import"' "$SRC") + $(grep -c 'step: "import"' "$LIBALL") ))" = 0 ] \
   && [ "$(grep -c 'step: finalCode)' "$UITESTALL")" = 0 ] \
   && [ "$(grep -c 'step: job.code)' "$UITESTALL")" = 0 ]; then
  ok "LV62-4 终态步名本地化接线（导出/导入/场景）"
else
  bad "LV62-4 终态步名接线漂移"
fi
# LV62-5 长黑条治法：展开三区在位、徽章锚两
# 处共用（锁屏 + 展开 leading）、背景淡染与
# keyline 着色齐备（keylineTint 为 DynamicIsland
# 自有方法直调——原 View 扩展包法类型不符，
# impl_liveops_design.md 组版附记）。
if [ "$(grep -c 'DynamicIslandExpandedRegion' "$LIVEWIDGET")" = 3 ] \
   && [ "$(grep -c 'LiveOpBadge(' "$LIVEWIDGET")" = 2 ] \
   && has 'activityBackgroundTint' "$LIVEWIDGET" \
   && has 'keylineTint' "$LIVEWIDGET" \
   && has 'struct LiveOpBadge' "$LIVEWIDGET"; then
  ok "LV62-5 灵动岛成卡 + 锁屏卡面着色在位"
else
  bad "LV62-5 展开成卡形态缺失"
fi

echo "[63] 全面审计批 4 编辑器遗留（fix_audit_batch4_editor.md：B-04/SL-16 校验/B-01/F-13/B-06/M-10/M-09/F-16/B-03）"
# EB63-1 URL 抑制逐字移植（B-04/m-03）：up-
# dateSlash 段内含剥前导集 + 大小写不敏感三前
# 缀判；旧口径两判（前字 : 或 / 抑制、所在词
# 词首 hasPrefix）段内零残留。
EB63SEG_US=$(awk '/func updateSlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if echo "$EB63SEG_US" | grep -q 'leadChars' \
  && echo "$EB63SEG_US" | grep -q 'tokLow.hasPrefix("http://")' \
  && echo "$EB63SEG_US" | grep -q 'tokLow.hasPrefix("https://")' \
  && echo "$EB63SEG_US" | grep -q 'tokLow.hasPrefix("www.")' \
  && ! echo "$EB63SEG_US" | grep -q 'chars\[ts - 1\] == ":"' \
  && ! echo "$EB63SEG_US" | grep -q 'word.hasPrefix'; then
  ok "EB63-1 斜杠 URL 抑制与 Web 逐字同面（剥前导 + 大小写不敏感）"
else
  bad "EB63-1 URL 抑制判定面漂移"
fi
# EB63-2 链接提交校验面（SL-16）：applyLink
# 段内为解析 + scheme 白名单 + host 非空；旧
# 前缀判段内零残留。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
EB63SEG_AL=$(awk '/func applyLink/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if echo "$EB63SEG_AL" | grep -q 'URL(string: trimmed)' \
  && echo "$EB63SEG_AL" | grep -q 'scheme == "http" || scheme == "https"' \
  && ! echo "$EB63SEG_AL" | grep -q 'trimmed.hasPrefix("http://")'; then
  ok "EB63-2 链接校验为解析 + 协议白名单（Web submit_slash_link 同面）"
else
  bad "EB63-2 链接校验面漂移"
fi
# EB63-3 公式块转换保内容（B-01）：mathBlock
# case 段内含空支（旧三行逐字产出）与非空支
# （围栏夹原 runs）；无条件整体替换式赋值消
# 失（段内 b.runs = 赋值恰 2 = 两支各一）。
# R51）：取段与判据随 forge 整替改判——forgeMd
EB63SEG_MB=$(awk '/func forgeMd/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if echo "$EB63SEG_MB" | grep -q 'case "codeBlock", "mathBlock":' \
  && echo "$EB63SEG_MB" | grep -qF 'for l in lines { wrap("", l.runs) }' \
  && echo "$EB63SEG_MB" | grep -q 'forged.append' \
  && [ "$(echo "$EB63SEG_MB" | grep -c 'b.runs = ')" = 1 ]; then
  ok "EB63-3 公式块 forge 围栏保正文（双态改判）"
else
  bad "EB63-3 公式块 forge 保内容形态漂移"
fi
# EB63-4 链接表单延迟剥离（F-13）：applyIn-
# lineSlash 段内 link 记账行号 < 首个 remove-
# RunRange 行号（打开不剥）；快照含 token 长；
# applyLink 段内提交剥除 + 同式换算在位；
EB63SEG_AIS=$(awk '/func applyInlineSlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
EB63_LN_LINK=$(echo "$EB63SEG_AIS" | grep -n 'if act == "link"' | head -1 | cut -d: -f1)
EB63_LN_RM=$(echo "$EB63SEG_AIS" | grep -n 'removeRunRange' | head -1 | cut -d: -f1)
EB63SEG_AS=$(awk '/func executeSlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if [ -n "$EB63_LN_LINK" ] && [ -n "$EB63_LN_RM" ] \
  && [ "$EB63_LN_LINK" -lt "$EB63_LN_RM" ] \
  && echo "$EB63SEG_AIS" | grep -q 'linkTokenLen = slashTokenLen' \
  && echo "$EB63SEG_AL" | grep -q 'removeRunRange(b, start: linkTokenStart' \
  && echo "$EB63SEG_AL" | grep -q 'adjustedSel(linkSelStart,' \
  && echo "$EB63SEG_AS" | grep -q 'if act != "link" { scheduleSave() }' \
  && grep -q 'var linkTokenLen = 0' "$EMODELALL"; then
  ok "EB63-4 链接打开不剥不压不落盘、提交才剥（取消零丢字）"
else
  bad "EB63-4 链接延迟剥离链漂移"
fi
# EB63-5 sheet 前清斜杠态（B-06/m-05）：三
# I1 改判：清法经 invalidateSlashSession 单点。
# sheet 呈现真值各有一枚 onChange 清面板态
# （计数 3）；清法只置 slashBlockId（token
# 文本与 linkForm 会话不动）。
if [ "$(grep -c 'reason: "sheet")' "$EVIEWALL")" = 3 ] \
  && grep -q '.onChange(of: ui.showPhotoPicker)' "$EVIEWALL" \
  && grep -q '.onChange(of: ui.showFilePicker)' "$EVIEWALL" \
  && grep -q '.onChange(of: editor.showReplacePicker)' "$EVIEWALL"; then
  ok "EB63-5 三 sheet 唤起前清斜杠面板态（幽灵面板根治）"
else
  bad "EB63-5 sheet 前清斜杠态漏斗漂移"
fi
# EB63-6 拾起取消清菜单（M-10）：clearDrag-
# State 单点定义在位（两菜单守卫清）；行侧调
# 用恰 2（onCancel + onDisappear）；commit-
# Drag 段不经此路（原地松手留菜单定案）。
EB63SEG_CD=$(awk '/func commitDrag/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
# 调用计数沿革：拆分 B13 后行侧两调用随
# BlockRow 迁 MomentEditorView.swift，计数
# 改指 $EVIEW（定义腿留 $SRC EditorModel）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if grep -q 'func clearDragState(for id: String)' "$EMODELALL" \
  && [ "$(grep -c 'editor.clearDragState(for: block.id)' "$EVIEWALL")" = 2 ] \
  && ! echo "$EB63SEG_CD" | grep -q 'clearDragState'; then
  ok "EB63-6 拖拽取消/卸载单点复位含拾起菜单（落位路不经）"
else
  bad "EB63-6 拖拽复位单点漂移"
fi
# EB63-7 flow 不钳（M-09）：commitDrag 落点钳
# 制与 dragShift 栏界门同源同式——两段均含
# twoPaneIndependent 条件（flow 下两门皆开）。
# 沿革（P-08，impl_cross_column_drag_
# XC218-6/7 另锁，判据本体不变。
EB63SEG_DS=$(awk '/var dragShift/ {f=1} f {print} f && /^    }$/ {exit}' "$EVIEWALL")
if echo "$EB63SEG_CD" | grep -q 'columnsActive, twoPaneIndependent,' \
  && echo "$EB63SEG_DS" | grep -q 'editor.twoPaneIndependent,'; then
  ok "EB63-7 拖拽钳制仅 independent（落点/让位两门同源）"
else
  bad "EB63-7 flow 钳制门漂移"
fi
# EB63-8 拖拽维护 layout 锚（F-16）：commit-
# Drag 段内含重排前分界数快照（normalize-
# Boundary）+ 同数切分重写 + Diag 打点。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if echo "$EB63SEG_CD" | grep -q 'Self.normalizeBoundary(blocks: blocks,' \
  && echo "$EB63SEG_CD" | grep -q '"left": Array(ids\[..<ab\])' \
  && echo "$EB63SEG_CD" | grep -q 'drag anchor maintained'; then
  ok "EB63-8 拖拽重排同数维护 independent 锚名单"
else
  bad "EB63-8 拖拽锚维护漂移"
fi
# EB63-9 面板锚改光标行（B-03）：行锚字段 +
# updateSlash 绑定写入 + 调用方同矩形传参 +
# slashLayer 锚优先（行底 +10）与异块回退门
# （slashAnchorBlockId == blk?.id）全在位。
EB63SEG_SL=$(awk '/var slashLayer/ {f=1} f {print} f && /^    }$/ {exit}' "$EVIEWALL")
if grep -q 'var slashAnchorBlockId: String?' "$EMODELALL" \
  && echo "$EB63SEG_US" | grep -q 'slashAnchorBlockId = block.id' \
  && grep -q 'caretLineTop: caretLineTop,' "$ETEXTALL" \
  && echo "$EB63SEG_SL" | grep -q 'editor.slashAnchorBlockId == blk?.id' \
  && echo "$EB63SEG_SL" | grep -q 'editor.slashAnchorBottomY + 10' \
  && echo "$EB63SEG_SL" | grep -q ': top + bh + 10'; then
  ok "EB63-9 斜杠面板纵向锚 = 光标行（缺失/异块回退块底）"
else
  bad "EB63-9 面板光标行锚漂移"
fi

echo "[64] 媒体解码管线收口（审计批 3；普查面 MD64-1/-3/-4/-5 已迁 [231] 前置静态段，本组只余 MD64-2 宿主实跑、归 TREE 类）"
# MD64-2 帧时长裁定表驱动：MomentImageLoad
# .swift 纯核心（MediaFrameTiming）以宿主
# swiftc 编译运行——候选序（GIF 双位/APNG
# 位/WebP 位）+ 零负跳过 + 下限钳 + 缺省回
MD64D=$(mktemp -d)
cat > "$MD64D/main.swift" <<'MDEOF'
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

check(MediaFrameTiming.resolve(candidates: [])
        == 0.1, "empty default")
check(MediaFrameTiming.resolve(candidates: [nil, nil])
        == 0.1, "nils default")
check(MediaFrameTiming.resolve(candidates: [0.05])
        == 0.05, "gif unclamped hit")
check(MediaFrameTiming.resolve(candidates: [nil, 0.2])
        == 0.2, "clamped fallback hit")
check(MediaFrameTiming.resolve(candidates: [0, 0.3])
        == 0.3, "zero skipped")
check(MediaFrameTiming.resolve(candidates: [-1, 0.4])
        == 0.4, "negative skipped")
check(MediaFrameTiming.resolve(candidates: [0.001])
        == 0.02, "floor clamp")
check(MediaFrameTiming.resolve(
        candidates: [nil, nil, nil, nil, 0.12, nil])
        == 0.12, "webp position hit")
check(MediaFrameTiming.resolve(
        candidates: [nil, nil, 0.08, nil, nil, nil])
        == 0.08, "apng position hit")
check(MediaDecodePolicy.blockMaxPixel == 2048,
      "block cap value")
check(MediaDecodePolicy.coverMaxPixel == 2048,
      "cover cap value")

if failures == 0 {
    print("MEDIA_TIMING_PASS")
} else {
    print("MEDIA_TIMING_FAIL \(failures)")
}
MDEOF
SWIFTC64=""
for c64 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c64" ] && [ -x "$c64" ]; then
    SWIFTC64="$c64"; break
  fi
done
if [ -n "$SWIFTC64" ] \
   && "$SWIFTC64" -O -o "$MD64D/media_test" \
        "$IMGCORE" "$MD64D/main.swift" 2>"$MD64D/err.log" \
   && [ "$("$MD64D/media_test" 2>/dev/null)" = "MEDIA_TIMING_PASS" ]; then
  ok "MD64-2 帧时长裁定表驱动全过（候选序/下限钳/缺省回落）"
else
  bad "MD64-2 帧时长裁定表驱动失败（swiftc=$SWIFTC64，详见编译/运行输出）"
  sed 's/^/    MD64-2: /' "$MD64D/err.log" | head -5
  "$MD64D/media_test" 2>/dev/null | sed 's/^/    MD64-2: /' | head -5
fi
rm -rf "$MD64D"

echo "[231] 媒体承载普查（2026-12-04 断言登记面前置治理：MD64-1/-3/-4/-5 自 [64] 逐字迁出——四项均纯源码扫描、原被同组 MD64-2 的宿主编译实跑拖入 TREE 类、只在组版冒烟第 4 步才跑，0.9.111 MD64-3 头像残留额度红即此漏；迁出后入本机静态段、合流前本地门禁可拦，判据逐字不变、全量 verify 仍按组序跑本组）"
# MD64-1 管线单点：MediaDecode 本体（解码/共
# 享缓存/帧时长取数）+ ImageIO 缩略图降采样
# 路 + 三字典（GIF/APNG/WebP）取数在位；旧
# decodeImage 零残留（与 SVG42-1 分工：彼锁
if has 'enum MediaDecode' "$MDECALL" \
   && has 'static func image(for key' "$MDECALL" \
   && has 'NSCache<NSString, UIImage>' "$MDECALL" \
   && has 'CGImageSourceCreateThumbnailAtIndex' "$MDECALL" \
   && has 'kCGImagePropertyAPNGDictionary' "$MDECALL" \
   && has 'kCGImagePropertyWebPDictionary' "$MDECALL" \
   && [ "$(grep -cF 'decodeImage(' "$SRC")" = 0 ]; then
  ok "MD64-1 解码管线单点（缓存 + 降采样 + 三字典帧时长、旧路零残留）"
else
  bad "MD64-1 解码管线漂移"
fi
# MD64-3 块内动图承载（AUD-D-01）：AnimImage-
# View 定义恰 1、五面消费恰 5（ItemImageView
# 瓦/封面共用、图块、MD 图、图文卡两面）；
# 块内媒体面 Image(uiImage: 代码残留恰 2 =
# 1→2（判据意图不变：媒体解码面仍走
if [ "$(grep -c 'struct AnimImageView' "$MDECALL")" = 1 ] \
   && [ "$(( $(grep -c 'AnimImageView(' "$SRC") + $(grep -c 'AnimImageView(' "$BVIEWSALL") + $(grep -c 'AnimImageView(' "$MDVIEWSALL") + $(grep -c 'AnimImageView(' "$IMGVALL") ))" = 5 ] \
   && [ "$(grep -cF 'Image(uiImage:' "$HOMEALL")" = 2 ]; then
  ok "MD64-3 动图承载五面统一（AnimImageView 定义 1 + 消费 5）"
else
  bad "MD64-3 动图承载漂移（AnimImageView=$(grep -c 'AnimImageView(' "$SRC") Image(uiImage:=$(grep -cF 'Image(uiImage:' "$HOMEALL")）"
fi
# MD64-4 降采样接线（AUD-E-04/D-06）：块内四
# 视图的 load 调用全带 blockMaxPixel 桶恰 10
# （Item 3 + 图块 3 + MD 1 + 图文 3）；load
# 双入口默认参数在位（图片页不传 = 全尺寸
if [ "$(( $(grep -c 'maxPixel: MediaDecode.blockMaxPixel' "$SRC") + $(grep -c 'maxPixel: MediaDecode.blockMaxPixel' "$BVIEWSALL") + $(grep -c 'maxPixel: MediaDecode.blockMaxPixel' "$MDVIEWSALL") + $(grep -c 'maxPixel: MediaDecode.blockMaxPixel' "$IMGVALL") ))" = 7 ] \
   && [ "$(grep -c 'maxPixel: faceMaxPixel' "$IMGVALL")" = 3 ] \
   && [ "$(grep -c 'maxPixel: CGFloat? = nil' "$MDECALL")" = 2 ]; then
  ok "MD64-4 降采样接线（块内 10 调用点带桶：块桶字面 7 + 面派生 3 + 双入口默认 nil）"
else
  bad "MD64-4 降采样接线漂移（带桶=$(grep -c 'maxPixel: MediaDecode.blockMaxPixel' "$SRC") 面派生=$(grep -c 'maxPixel: faceMaxPixel' "$IMGVALL") 默认=$(grep -c 'maxPixel: CGFloat? = nil' "$MDECALL")）"
fi
# MD64-5 视频自然比例 + 失败态（AUD-D-04）：
# holder 比例/失败双状态 + 轨道回填与失败观
# 察两方法 + 失败面符号 + 播放失败行 + 临时
# 名扩展名派生（恒名 .mov 字面零残留）。
# 图标批沿革：失败面符号改引单源 Icons
if has '@Published var aspect' "$VIDEO" \
   && has '@Published var failed' "$VIDEO" \
   && has 'private func resolveAspect' "$VIDEO" \
   && has 'private func watchItem' "$VIDEO" \
   && has 'Icons.videoBadgeExclamationmark' "$VIDEO" && has 'static let videoBadgeExclamationmark = "video.badge.exclamationmark"' "$ICONS" \
   && has 'VIDEO play failed' "$VIDEO" \
   && has 'preferredFilenameExtension' "$VIDEO" \
   && [ "$(( $(grep -cF 'video-\(fid).mov' "$SRC") + $(grep -cF 'video-\(fid).mov' "$VIDEO") ))" = 0 ]; then
  ok "MD64-5 视频自然比例 + 失败态 + 临时名派生在位"
else
  bad "MD64-5 视频形态漂移"
fi

# [65] 审计批 6 首页细项（fix_audit_batch6_home）
echo "[65] 审计批 6 首页细项（AUD-A-01/04/05/06/07）"
# HM65-1 封面 URL 白名单单点（AUD-A-01；Phase 3
# A1 改判：白名单单源迁 core safe_image_url，原生
# cover 段 image/gallery 两支过 FFI safeImageUrl、
# imgTextCard 支无 URL 路）。段界：coverPair 定义
# 至 attachment 支。
CV65=$(awk '/static func coverPair\(/,/case "attachment":/' "$HOMEALL")
ITC65=$(echo "$CV65" | awk '/case "imgTextCard", "imageTextRow":/,/case "gallery":/')
if [ "$(echo "$CV65" | grep -cF 'safeImageUrl(url:')" = 2 ] \
   && ! echo "$CV65" | grep -q 'safeCoverURL' \
   && ! echo "$ITC65" | grep -q 'url'; then
  ok "HM65-1 封面白名单单点（image/gallery 过检、图文卡无 URL 路）"
else
  bad "HM65-1 封面 URL 口径漂移（AUD-A-01）"
fi
# HM65-2 页眉命中阈值（AUD-A-04）：< 1 恰两处
# （头像/搜索胶囊）、< 0.5 零处（死区口径回潮
# 即红）；Sanitizer 门带由 F30-21 锚 30。
if [ "$(grep -cF 'allowsHitTesting(compactP < 1)' "$HHDR")" = 2 ] \
   && [ "$(grep -cF 'allowsHitTesting(compactP < 0.5)' "$HHDR")" = 0 ]; then
  ok "HM65-2 页眉命中阈值 p<1 ×2、死区阈值零回潮（改读 \$HHDR，fix_home_scroll_perf）"
else
  bad "HM65-2 页眉命中阈值漂移（AUD-A-04）"
fi
# HM65-3 网格组头大写（AUD-A-05）：组头段（至
# LazyVGrid）含 .textCase(.uppercase)。
GH65=$(awk '/Text\(group.title\)/,/LazyVGrid/' "$HOMEALL")
if echo "$GH65" | grep -qF '.textCase(.uppercase)'; then
  ok "HM65-3 网格组头大写呈现 在位"
else
  bad "HM65-3 网格组头缺大写呈现（AUD-A-05）"
fi
# HM65-4 图文方卡药丸单点（AUD-A-06）：段内走
# squareFoldPill、无内联自绘收起钮。段界至
# squareTags。
SI65=$(awk '/private func squareImageCard/,/private func squareTags/' "$HOMEALL")
if echo "$SI65" | grep -qF 'squareFoldPill(expand: expand,' \
   && ! echo "$SI65" | grep -qF 'Button(Lang.t("list.collapse"))'; then
  ok "HM65-4 图文方卡折叠药丸走 squareFoldPill 单点"
else
  bad "HM65-4 图文方卡药丸漂移（AUD-A-06）"
fi
# HM65-5 列表动作辞焦（AUD-A-07；有序配对
# 版，补丁债偿还批三改判，audit_patch_debt
# C-8 同型）：旧式以两段内 resignSearch()
# 计数锁基数（沿革 4→2：注册单点化后行同体
# 内每次辞焦的后继动作序列逐名恒等——左滑
# delete]；缺一、添一、换序皆红（负对照见
# repay_patch_debt_3.md）。
# 两段改指新家、序列判据逐名恒等不变。
HM65OUT=$(python3 - "$HOMEALL" MomentHomeMultiSelect.swift <<'PYEOF'
import sys
lines = open(sys.argv[1], encoding="utf-8").read().splitlines()
mlines = open(sys.argv[2], encoding="utf-8").read().splitlines()
def is_code_in(ls, i):
    return not ls[i].strip().startswith("//")
def find_in(ls, pat, start=0):
    for i in range(start, len(ls)):
        if pat in ls[i]:
            return i
    return -1
def seq_in(ls, a, b, marker):
    out = []
    for i in range(a, b):
        if marker in ls[i] and is_code_in(ls, i):
            j = i + 1
            while j < b and (not ls[j].strip() or not is_code_in(ls, j)):
                j += 1
            nxt = ls[j] if j < b else ""
            if "library.softRemove" in nxt:
                out.append("delete")
            elif "library.togglePin" in nxt:
                out.append("pin")
            else:
                out.append(f"?@{i + 1}")
    return out
sw = seq_in(mlines,
            find_in(mlines, "struct MultiListRowTail"),
            find_in(mlines, "struct MultiGridCardTail"),
            "onResignSearch()")
cm = seq_in(lines,
            find_in(lines, "private func squareCard"),
            find_in(lines, "private func squareTextCard"),
            "resignSearch()")
bad = []
if sw != ["delete", "pin"]:
    bad.append(f"swipe seq {sw} != [delete, pin]")
if cm != ["pin", "delete"]:
    bad.append(f"menu seq {cm} != [pin, delete]")
for x in bad:
    print("HM65-5:", x)
sys.exit(1 if bad else 0)
PYEOF
)
HM65CODE=$?
[ -n "$HM65OUT" ] && echo "$HM65OUT" | sed 's/^/  /'
if [ "$HM65CODE" = 0 ]; then
  ok "HM65-5 左滑/网格菜单四动作辞焦有序配对在位"
else
  bad "HM65-5 列表动作辞焦缺失（AUD-A-07）"
fi
# [66] 卡片防误触机制统一收口（impl_card_guard_unify：codeBlock/embedCard 接入 cardMenuTypes + 结构守卫）
echo "[66] 卡片防误触机制统一（impl_card_guard_unify.md：成员集单点 + 合并守卫 + 选中描边同点消费）"
# CG66-1 成员集：cardMenuTypes 恰 11 型且含 codeBlock/embedCard。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
CM66=$(awk '/static let cardMenuTypes/,/\]/' "$EMODELALL")
if [ "$(echo "$CM66" | grep -o '"[a-zA-Z-]*"' | sort -u | wc -l | tr -d ' ')" = 11 ] \
   && echo "$CM66" | grep -qF '"codeBlock"' \
   && echo "$CM66" | grep -qF '"embedCard"'; then
  ok "CG66-1 卡片机制成员集 11 型（基线 9 + codeBlock/embedCard）"
else
  bad "CG66-1 成员集漂移（应恰 11 型含 codeBlock/embedCard）"
fi
# CG66-2 非接入型不被误伤：纯文本流五型不在成员集内。
if ! echo "$CM66" | grep -qE '"(paragraph|heading|todo|quote|callout)"'; then
  ok "CG66-2 文本流五型（段落/标题/待办/引用/提示）不在成员集"
else
  bad "CG66-2 文本流块型误入成员集（合并模型被剥夺）"
fi
# CG66-3 editCardTypes 恒 5 型且不含新成员（新成员菜单只出删除）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
EC66=$(awk '/static let editCardTypes/,/\]/' "$EMODELALL")
if [ "$(echo "$EC66" | grep -o '"[a-zA-Z-]*"' | sort -u | wc -l | tr -d ' ')" = 5 ] \
   && ! echo "$EC66" | grep -qE '"(codeBlock|embedCard)"'; then
  ok "CG66-3 editCardTypes 恒 5 型、新成员无编辑项（删除单项菜单）"
else
  bad "CG66-3 editCardTypes 漂移（新成员应只出删除此块）"
fi
# CG66-4 分类单点：isStructuralAtomic 定义式恒为
# !isText || cardMenuTypes 成员判定，全文件 cardMenuTypes.contains 恰一处消费（本谓词单点）。
# 沿革：拆分 B12 后 isStructuralAtomic 定义
# 随 BlockState 迁 MomentLibrary.swift，两
if has 'var isStructuralAtomic: Bool' "$LIBALL" \
   && has '!isText || EditorModel.cardMenuTypes.contains(type)' "$LIBALL" \
   && [ "$(( $(grep -cF 'cardMenuTypes.contains' "$SRC") + $(grep -cF 'cardMenuTypes.contains' "$LIBALL") + $(grep -cF 'cardMenuTypes.contains' "$EVIEWALL") ))" = 1 ]; then
  ok "CG66-4 结构原子分类单点（isStructuralAtomic）+ 成员集恰一处消费"
else
  bad "CG66-4 分类单点漂移（定义式/消费点数不符）"
fi
# CG66-5 退格守卫：mergeBlockBackward 段含自身守卫支 + prev 分类 + 专属 Diag。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
MB66=$(awk '/func mergeBlockBackward/,/func mergeBlockForward/' "$EMODELALL")
if echo "$MB66" | grep -qF '} else if b.isStructuralAtomic {' \
   && echo "$MB66" | grep -qF 'prev.isText && !prev.isStructuralAtomic' \
   && echo "$MB66" | grep -qF 'EDIT merge backspace guarded self'; then
  ok "CG66-5 段首退格双向守卫（自身不并出 / 成员前驱落选中支）"
else
  bad "CG66-5 段首退格守卫缺件（mergeBlockBackward）"
fi
# CG66-6 前删守卫：mergeBlockForward 段含自身守卫支 + next 分类 + 专属 Diag。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
MF66=$(awk '/func mergeBlockForward/,/func mergeForwardFromKey/' "$EMODELALL")
if echo "$MF66" | grep -qF 'if b.isStructuralAtomic {' \
   && echo "$MF66" | grep -qF 'next.isText && !next.isStructuralAtomic' \
   && echo "$MF66" | grep -qF 'EDIT merge fwd guarded self'; then
  ok "CG66-6 块末前向删除双向守卫（自身不吸收 / 成员后继落选中支）"
else
  bad "CG66-6 前向删除守卫缺件（mergeBlockForward）"
fi
# CG66-7 列表镜像：首项退格两支与末项前删一支同点分类。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
LB66=$(awk '/func mergeListItemBackward/,/func mergeListItemForward/' "$EMODELALL")
LF66=$(awk '/func mergeListItemForward/,/func clearDragState/' "$EMODELALL")
if echo "$LB66" | grep -qF '!blocks[li - 1].isStructuralAtomic' \
   && echo "$LB66" | grep -qF 'blocks[li - 1].isStructuralAtomic,' \
   && echo "$LF66" | grep -qF 'next.isText && !next.isStructuralAtomic'; then
  ok "CG66-7 列表项合并镜像三支同点分类（代码块邻接不被项合并溶解）"
else
  bad "CG66-7 列表镜像守卫缺件"
fi
# CG66-8 选中描边：F-08 描边段走 isStructuralAtomic、旧 !block.isText 直判清零于该段。
# 取段沿革：拆分 B13 后描边段随 BlockRow 迁
# MomentEditorView.swift，OL66 改指 $EVIEW。
OL66=$(awk '/原子块选中态描边/,/lineWidth: 2/' "$EVIEWALL")
if echo "$OL66" | grep -qF 'block.isStructuralAtomic' \
   && ! echo "$OL66" | grep -qF '!block.isText'; then
  ok "CG66-8 选中描边与守卫同点（代码块被选中同显描边）"
else
  bad "CG66-8 选中描边分类漂移"
fi
echo "[67] 桥场景库 M3b 写景四景（plan_bridge_m3.md §2.2，定案 impl_bridge_m3b_scenarios.md）"
# B67-1 注册与现形：四景步表分发全在位；快照
# 恢复景随工具批真接线——wiringMissing 标记
# 清零、可用性 arm_required 现形 + run 受理
# 武装拒绝两点齐全（wiring 通用机制保留在位
if has 'case "delete_restore_roundtrip"' "$BSCENALL" \
   && has 'case "drag_semantic_reorder"' "$BSCENALL" \
   && has 'case "create_transition"' "$BSCENALL" \
   && has 'case "snapshot_restore_drill"' "$BSCENALL" \
   && ! has 'wiringMissing: true' "$BSCENALL" \
   && has 'return "arm_required"' "$BSCENALL" \
   && has 'code: "arm_required"' "$BSCENALL"; then
  ok "B67-1 M3b 四景注册（四景分发 + 快照景 arm 武装门现形/拒绝）"
else
  bad "B67-1 M3b 注册形态漂移"
fi
# B67-2 夹具链：建篇同路（create + 登记集）
# 与收尾清理链（softRemove + commitPending
# Deletion + 注销登记 + SCENARIO 打点）在位；
# journal fixture.ids 由 ctx 在 persist 同步。
if has 'UITestFixture.register' "$BSCENALL" \
   && has 'SCENARIO fixture create' "$BSCENALL" \
   && has 'SCENARIO fixture cleanup' "$BSCENALL" \
   && has 'softRemove' "$BSCENALL" \
   && has 'commitPendingDeletion' "$BSCENALL" \
   && has 'run.fixtureIds = ctx.fixtureIds' "$BSCENALL"; then
  ok "B67-2 夹具建篇/登记/收尾清理链 + journal 同步在位"
else
  bad "B67-2 夹具链缺失"
fi
# B67-3 删除恢复景：软删/恢复/永删内部同路 +
# 恢复前置（feat_recycle_bin 改判：旧「最近
# 待删比对」守卫随任意篇恢复落地改判为登记
# 在册前置断言；pendingDeletion?.id 在位腿
if has 'BridgeWriteTools.softDelete' "$BSCENALL" \
   && has 'BridgeWriteTools.restoreDeleted' "$BSCENALL" \
   && has 'BridgeWriteTools.deletePermanent' "$BSCENALL" \
   && has 'pendingDeletion?.id' "$BSCENALL" \
   && has 'key: "includePermanent"' "$BSCENALL"; then
  ok "B67-3 删除恢复景（内部同路/恢复前置/永删段参数）"
else
  bad "B67-3 删除恢复景形态漂移"
fi
# B67-4 重排景：移块内部同路 + 导航通道重开/
# 关闭在位（块序证据走库镜像 id/type 序）。
if has 'BridgeWriteTools.moveBlock' "$BSCENALL" \
   && has 'BridgeEditorTools.open' "$BSCENALL" \
   && has 'requestClose' "$BSCENALL"; then
  ok "B67-4 重排景（移块 + 导航重开腿）"
else
  bad "B67-4 重排景形态漂移"
fi
# B67-5 新建景：settle 解析复用单一解析器 +
# 基线护栏常量 + degraded 结论口径在位。
if has 'BridgeCreateSettleParser.parseLine' "$BSCENALL" \
   && has 'settleMsGuard' "$BSCENALL" \
   && has '"degraded"' "$BSCENALL"; then
  ok "B67-5 新建景（settle 解析/护栏/degraded）"
else
  bad "B67-5 新建景形态漂移"
fi
# B67-6 高危声明：整场两段的景恰十条（删除恢
# 复 + 快照恢复 drill + 待删窗恢复回归景 +
# 已删态行恢复回归景 + M3c 运维三景 + 连删
# 压测景 + 附件回收景 + 回收页全环景；分发
if [ "$(grep -c 'containsHighRisk: true' "$BSCENALL")" = 12 ]; then
  ok "B67-6 高危声明恰十二景（场级两段从严口径）"
else
  bad "B67-6 高危声明漂移（=$(grep -c 'containsHighRisk: true' "$BSCENALL")）"
fi
# B67-7 快照恢复景步表（工具批真接线，定案
# impl_bridge_backup_restore.md）：步表函数在
# 位 + 自取快照走 takeSnapshot 强制新取（非会
# 话复用）+ 恢复走 BridgeBackupTools 内部同
if has 'snapshotRestoreDrillSteps' "$BSCENALL" \
   && has 'takeSnapshot(' "$BSCENALL" \
   && has 'BridgeBackupTools' "$BSCENALL" \
   && has 'key: "armRestore"' "$BSCENALL" \
   && has '"restoreGuard"' "$BSCENALL"; then
  ok "B67-7 快照恢复景步表（自取快照/内部同路恢复/武装参数/守卫）"
else
  bad "B67-7 快照恢复景步表缺失"
fi

echo "[68] 自检覆盖 U2/U3/U5（矩阵 plan_selftest_coverage.md §6.1/§6.2/§6.4，定案 impl_selftest_u2u3u5.md）"
# U68-1 U2 地基：BlockState face 通道五字段 +
# 三处回报点（行槽同值 / image 子视图 −1 /
# gallery 子视图 −1）。
# 沿革：拆分 B12 后五字段定义随 BlockState
if has 'var faceMinX' "$LIBALL" \
   && has 'var faceRadius: CGFloat = -2' "$LIBALL" \
   && has 'block.faceMinX = block.frameMinX' "$EVIEWALL" \
   && [ "$(grep -c 'block.faceRadius = -1' "$EVIEWALL")" -ge 2 ]; then
  ok "U68-1 face 通道（字段 + 行槽/图/gallery 三回报点）"
else
  bad "U68-1 face 通道缺件"
fi
# U68-2 U2 斜杠 cap 通道：slashPanelMaxH 同点
# 回写 + 注册面两键。
# 沿革：拆分 B13 后回写点与注册面两键随
# EditorView 迁 MomentEditorView.swift，三
if has 'slashPanelMaxH' "$EVIEWALL" \
   && has '"panelH"' "$EVIEWALL" \
   && has '"panelMaxH"' "$EVIEWALL"; then
  ok "U68-2 slashPanelMaxH 回写 + panelH/panelMaxH 两键"
else
  bad "U68-2 斜杠 cap 通道缺件"
fi
# U68-3 U2 探针六件：ids 齐全 + 落定两读 +
# surface_missing 码 + U1 壳文案清零。
if has '"card_alignment", "lift_gaps",' "$UITESTALL" \
   && has '"radius_derivation", "home_geometry",' "$UITESTALL" \
   && has 'code: "surface_missing"' "$UITESTALL" \
   && has 'enum UITestProbes' "$UITESTALL" \
   && ! grep -q 'probes are registered in U1' "$UITESTALL"; then
  ok "U68-3 探针六件落地（UITestProbes + 壳替换）"
else
  bad "U68-3 探针落地不全或 U1 壳残留"
fi
# U68-4 U3 单点化：DragPress 四入口抽取为方
# 法 + 锚点/行面共用接线 + editor.blockRow 面。
# 沿革：拆分 B13 后四入口与行面注册随
# BlockRow 迁 MomentEditorView.swift，五腿
if has 'func dragPickup()' "$EVIEWALL" \
   && has 'func dragMove(_ dy: CGFloat)' "$EVIEWALL" \
   && has 'func dragDrop()' "$EVIEWALL" \
   && has 'func dragCancel()' "$EVIEWALL" \
   && has 'id: "editor.blockRow"' "$EVIEWALL"; then
  ok "U68-4 拖拽四入口单点化 + 行面接线"
else
  bad "U68-4 拖拽单点化缺件"
fi
# U68-5 U3 场景与证据上限：场景注册 + grades
# recognizer 恒 unknown 字面 + restore 步③ +
# drag_trace 收集单一来源与工具出货四方。
if has 'name: "drag_pickup_statemachine"' "$UITESTALL" \
   && has 'g["recognizer"] =' "$UITESTALL" \
   && has '"unknown (by construction)"' "$UITESTALL" \
   && has '驱动拾起态复位（U3 补实' "$UITESTALL" \
   && has 'BridgeDragTraceParser.collect' "$BSCENALL" \
   && has 'metrics_drag_trace' "$BTOOLSALL" \
   && has 'metrics_drag_trace' "$RELAY"; then
  ok "U68-5 U3 场景/证据上限/restore③/工具出货"
else
  bad "U68-5 U3 落地缺件"
fi
# U68-6 U5 注册面十件：首页两面 + 设置六面 +
# 桥面 + 图片页面 + RowFrameStore 存储盒。
# 沿革：拆分 B3 后 image.view 注册随
# ImagePageView 迁 MomentImagePage.swift，
if has 'id: "home.view"' "$HOMEALL" \
   && has 'id: "home.row"' "$HOMEALL" \
   && has 'final class RowFrameStore' "$HOMEALL" \
   && has 'id: "settings.view"' "$SETALL" \
   && has 'id: "settings.diag",' "$DIAGVIEW" \
   && has 'id: "settings.weather",' "$SETALL" \
   && has 'id: "image.view"' "$IPAGE" \
   && has 'id: "settings.bridge"' "$BSET"; then
  ok "U68-6 U5 注册面（home/settings/bridge/image）"
else
  bad "U68-6 U5 注册面缺件"
fi
# U68-7 U5 场景五件注册 + home_geometry 探针
# 在 ids 内（P4 与 P1–P5 同表）。
if has 'name: "home_search_cycle"' "$UITESTALL" \
   && has 'name: "home_surface_roundtrip"' "$UITESTALL" \
   && has 'name: "home_list_actions"' "$UITESTALL" \
   && has 'name: "image_page_open"' "$UITESTALL" \
   && has 'name: "settings_surface_roundtrip"' "$UITESTALL"; then
  ok "U68-7 U5 场景五件注册齐全"
else
  bad "U68-7 U5 场景注册缺件"
fi
# U68-8 行盒高单点口径（fix_drag_pickup_quote_
# face 定案）：BlockState.height 全仓恰两写、
# 同出 BlockRow 行盒 GeometryReader（onAppear
# 的 geo.size.height + onChange 的 h），无
if [ "$(grep -c 'block.height =' "$EVIEWALL")" -eq 2 ] \
   && has 'block.height = geo.size.height' "$EVIEWALL" \
   && has 'var contentH: CGFloat = 0' "$LIBALL" \
   && has 'async { block.contentH = h }' "$ETEXTALL" \
   && ! grep -q 'block.height = h }' "$SRC" "$EVIEWALL" \
   && has '- block.height) <= 0.5' "$UITESTALL"; then
  ok "U68-8 height 行盒单点（两写同源/contentH 分流/景对读口径）"
else
  bad "U68-8 height 双喂回潮或行盒单点漂移"
fi


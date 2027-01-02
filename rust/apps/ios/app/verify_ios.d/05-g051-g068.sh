# verify_ios 分段 05：组 [51] 至 [68]（编排入口verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/refactor_build_scripts_20261203.md）。
echo "[52] appex常驻捆绑+id认签名身份派生（2027-01-01用户裁定312起常驻，旧二分带appex不可装待真机复判）"
# INS52-1 捆绑开关在位且为开（312常驻）：BUNDLE_WIDGET_EXT=1赋值恰一处（防第二出处改值漂移），且无置 0 赋值。
if census @f "$SH" '^BUNDLE_WIDGET_EXT=1' =1 '^BUNDLE_WIDGET_EXT=0' =0; then
  ok "INS52-1 捆绑开关在位且为开（BUNDLE_WIDGET_EXT=1 恰一处，312常驻）"
else
  bad "INS52-1 捆绑开关缺失或未开"
fi
# INS52-2 拷入步骤受开关门控 + 编译保持：门控判定行在位（appex 拷入块以此开启），且
# check-macho校验行在门控外保持（appex 照常编译防腐烂）。
if census @f "$SH" 'if [ "$BUNDLE_WIDGET_EXT" = 1 ]; then' PF 'check-macho.py' P \
   'NOT bundled (BUNDLE_WIDGET_EXT=0' P; then
  ok "INS52-2 appex 拷入门控在位 + 编译/check-macho 保持"
else
  bad "INS52-2 appex 门控或编译保持缺失"
fi
# INS52-3 封包硬断言在位：开关关时 PlugIns 在场即停构建的断言（判定行 + FATAL 行）两件齐备；
# 判定行含方括号、以 grep -F 定串匹配。
if census @f "$SH" 'if [ "$BUNDLE_WIDGET_EXT" != 1 ] && [ -e "$APP/PlugIns" ]; then' PF \
   'FATAL: BUNDLE_WIDGET_EXT off but PlugIns present in app bundle' P; then
  ok "INS52-3 封包硬断言在位（PlugIns 在场即停构建）"
else
  bad "INS52-3 封包硬断言缺失"
fi

# INS52-4 主屏小组件代码落点（2026-12-10 iOS27 未验尾）：MomentHomeWidget 入同一
# WidgetBundle + accented/containerBackground 动态面在位；真机交付仍受 INS52-1
# 去捆绑门控（签名 profile 双规则，个人账号后置开关 1），代码先行防腐烂。
if census @f MomentLiveOpsWidget.swift 'MomentRecentWidget()' PF 'MomentPinnedWidget()' PF 'MomentTodoWidget()' PF 'MomentWeatherWidget()' PF @f MomentHomeWidgets.swift 'widgetAccentable' PF 'containerBackground' PF; then
  ok "INS52-4 主屏小组件入束 + 动态样式面在位（交付仍去捆绑门控）"
else
  bad "INS52-4 主屏小组件落点缺失"
fi

echo "[53] 状态栏原生适应（impl_statusbar_native_adaptation：数据自答 + 像素保底 + 回答者唯一；SB-1/SB-2 改判延续旧采样退役锁）+ 开屏单承载序列（fix_splash_flash_sequence）+ 方向锁（SB-8 改判：委托掩码门）"
# SB-1 旧采样家族零残留锁（改判，impl_statusbar_native_adaptation）：用户2026-11-28
# 先裁定背景色采样整套去除（旧符号集退役），同日改判以纯原生新架构重开其唯一性），故本锁改判为：
# 旧采样符号集（SB-13 锁单源），与旧名互不冒充。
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
# SB-2 构建接线（改判）：开屏承载遍数随全文件口径——采样去除后 29、偿还批一treewait 遍后 30、
# 本批状态栏三文件各增自有 primary 遍后 33；0.9.67 合并再入 blockkind 遍实测至 34
if census @f "$SH" 'MomentStatusBarRender.swift' =0 'MomentStatusBarImage.swift' =0 'statusbar_render.o' =0 \
   'statusbar_image.o' =0; then
  ok "SB-2 构建接线（开屏承载 69 遍 + splash_host.o ×2、状态栏三文件各 69 遍 + 三 .o 各 ×2、两代采样器文件名零残留）"
else
  bad "SB-2 构建接线漂移（Splash=$(grep -c 'MomentSplashHost.swift' "$SH") Engine=$(grep -c 'MomentStatusBarEngine.swift' "$SH")）"
fi
# SB-8 开屏方向锁 + iPad 守卫（改判，fix_splash_flash_sequence）：单承载重构后承载override 退役，
# 方向决定面迁至应用委托掩码门——委托方法（supportedInterface
if census @f "$SPLASH" 'supportedInterfaceOrientationsFor' =1 'LaunchOrientationGate' P \
   'userInterfaceIdiom == .phone' P 'isNarrow' P 'requestGeometryUpdate' P 'return .portrait' P 'setNeedsUpdateOfSupportedInterfaceOrientations' P \
   @f "$SRC" 'UIApplicationDelegateAdaptor(MomentAppDelegate.self)' P @f "$SH" \
   'UISupportedInterfaceOrientations~ipad</key><array><string>UIInterfaceOrientationPortrait</string><string>UIInterfaceOrientationLandscapeLeft</string><string>UIInterfaceOrientationLandscapeRight</string></array>' \
   PF 'UISupportedInterfaceOrientations</key>' =0 @f MomentSplash.swift 'min(0.72, size.width / 1200)' P \
   'isPad ? size.height' P \
   && [ "$(grep -l 'supportedInterfaceOrientations' ./*.swift 2>/dev/null)" = "./MomentSplashHost.swift" ] \
   && [ "$(grep -h 'override var supportedInterfaceOrientations' ./*.swift 2>/dev/null | wc -l | tr -d ' ')" = 0 ]; then
  ok "SB-8 开屏方向锁单点（委托掩码门 + idiom 闸 + 重估入口、承载 override 已退役）+ iPad 守卫（plist 逐字/无全局键/画布 isPad 分支在位）"
else
  bad "SB-8 开屏方向锁/iPad 守卫漂移（Delegate=$(grep -c 'supportedInterfaceOrientationsFor' "$SPLASH") Holders=$(grep -l 'supportedInterfaceOrientations' ./*.swift 2>/dev/null | tr '\n' ' ')）"
fi
# SB-9 开屏序列不变量（fix_splash_flash_sequence）：① 退出门单点——beginExitIfReady段内同含双条件且
# gone 全仓（代码行）恰一写；② 空态就绪门——两处空态呈现（emptyRow只许开屏文件持有（入窗开屏色 +
# exited 后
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
# 硬编清理 A 路：认空态门文件集/窗口底色双写分解派生。
ha_didload=$(partA eqf - '&& library.didLoad' MomentHomeListRows.swift MomentHomeGridSwipe.swift)
ha_winbg=$(( $(cntAE 'window.backgroundColor =$' "$SPLASH") + $(cntAF 'window.backgroundColor = T.bgUI' "$SPLASH") ))
if census @e GATESEG "$GATESEG" 'library.didLoad' P 'state.timelineComplete' P 'gone = true' P @f "$HOMEALL" \
   '&& library.didLoad' "=$ha_didload" @f "$SPLASH" 'window.backgroundColor' "=$ha_winbg" 'SPLASH phase show' P \
   'SPLASH phase data' P 'SPLASH phase timeline' P 'SPLASH phase exit' P 'SPLASH phase end' P \
   && [ "$(for f in ./*.swift; do grep -v '^[[:space:]]*//' "$f"; done | grep -c 'gone = true')" = 1 ] \
   && [ "$(grep -A1 'if visibleMemos.isEmpty {$' "$HOMEALL" | grep -c 'emptyRow\|gridEmpty')" = 0 ] \
   && [ "$sb9z" = 0 ] && [ "$ha_didload" -gt 1 ] && [ "$ha_winbg" -gt 1 ] \
   && [ "$(grep -l 'window.backgroundColor' ./*.swift 2>/dev/null)" = "./MomentSplashHost.swift" ]; then
  ok "SB-9 开屏序列不变量（退出门单点双条件/gone 恰一写、空态就绪门 ×2、呈现式承载零残留、窗口底色单点 2 写、相位打点五点）"
else
  bad "SB-9 开屏序列不变量漂移（sb9z=$sb9z Gates=$(grep -c '&& library.didLoad' "$HOMEALL") WinBg=$(grep -l 'window.backgroundColor' ./*.swift 2>/dev/null | tr '\n' ' ')）"
fi
# SB-10 开屏节奏构成锁（用户 2026-11-28 裁定：根治不动整体节奏）：节拍常数四件在位（静止 500ms /
# progress 线性 1.0s / 再等1.0s / 淡出 0.26 或减弱动态时 0）；退出门段内无第三条件、
# 无睡眠/延时（不许以加等待Task.sleep/asyncAfter 均不得入段）。
if census @f "$SPLASH" '500_000_000' P '.linear(duration: 1.0)' P '1_000_000_000' P \
   'exitDuration = reduceMotion ? 0 : 0.26' P @e GATESEG "$GATESEG" 'homeContentReady' A 'Task.sleep' A \
   'asyncAfter' A; then
  ok "SB-10 开屏节奏构成未动（500ms 静止 + 线性 1.0s + 1.0s + 淡出 0.26/0、退出门无第三条件无延时）"
else
  bad "SB-10 开屏节奏构成漂移（节拍常数或退出门形态被改动）"
fi
# SB-11 回答者唯一性（impl_statusbar_native_adaptation，用户方案第三条）：preferred StatusBarStyle
# 的 override 实现全仓代码恰一处且在根容器文件；childForStatusBar
SBCODE=$(for f in ./*.swift; do grep -v '^[[:space:]]*//' "$f"; done)
if census @e SBCODE "$SBCODE" 'override var preferredStatusBarStyle' =1 'childForStatusBarStyle' =1 \
   'setNeedsStatusBarAppearanceUpdate' =1 @f MomentStatusBarRoot.swift \
   'override var preferredStatusBarStyle' =1 'override var childForStatusBarStyle' P @f \
   MomentStatusBarEngine.swift 'setNeedsStatusBarAppearanceUpdate' P @f "$TRANS" 'beginSurface(.editor' P \
   'beginSurface(.image' P 'endSurface(.editor' P 'endSurface(.image' P; then
  ok "SB-11 回答者唯一（override 恰一@根容器 + child 恒 nil 恰一 + 重问请求恰一@引擎 + 两承载只登记面）"
else
  bad "SB-11 回答者唯一性漂移（ovr=$(echo "$SBCODE" | grep -c 'override var preferredStatusBarStyle') child=$(echo "$SBCODE" | grep -c 'childForStatusBarStyle') upd=$(echo "$SBCODE" | grep -c 'setNeedsStatusBarAppearanceUpdate')）"
fi
# SB-12 像素保底禁区与形态（用户方案第二条）：状态栏三文件代码内整屏截图 API 零命中（drawHierarchy
# / snapshotView /UIGraphicsImageRenderer / UIGraphics波次 2 改判（2026-12-07）：
# 视频帧采样器videoCenter 为零消费死件、线 A 退役删净（含 AVFoundation import），原两 AV
# 在位腿改判零残留腿，禁区与现行采样器形态不变；形态腿升级 python 精确计数（PD73 腾位）。
# render(in: 计数 4→3（256 fix_statusbar_band_prune：bandStrip 整树离屏整替带内剪枝渲染，余三处为 bottomStrip/verticalProfile/layerPoint）。
SB12OUT=$(python3 - <<'PYEOF'
import pathlib
pix = pathlib.Path("MomentStatusBarPixel.swift").read_text(encoding="utf-8")
code = "\n".join(
    ln for ln in pix.splitlines()
    if not ln.lstrip().startswith("//"))
want = [("cropping(", 1), ("render(in:", 3),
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
# SB-13 参数单源（用户给定四值：阈值 0.45 /去抖 48ms / 驻留 120ms / 淡变 160ms；像素未就绪超时 1.0
# 为 fix_statusbar_sampling_integrity 对照案 L3 口径补入、同单源）：改判随迁、判据不变）；
# 相对明度函数 func luminance(
if census @f MomentStatusBarEngine.swift 'luminanceThreshold: CGFloat = 0.45' =1 \
   'debounce: TimeInterval = 0.048' =1 'minDwell: TimeInterval = 0.120' =1 'fade: TimeInterval = 0.160' =1 \
   && [ "$(grep -v '^[[:space:]]*//' MomentStatusBarEngine.swift | grep -c 'pixelReadyTimeout: TimeInterval = 1.0')" = 1 ] \
   && [ "$(grep -l 'luminanceThreshold' ./*.swift | tr '\n' ' ')" = "./MomentBridgeUITestProbes.swift ./MomentStatusBarEngine.swift " ] \
   && [ "$(for f in ./*.swift; do cat "$f"; done | grep -c 'func luminance(')" = 1 ]; then
  ok "SB-13 参数单源（五常数引擎各恰一 + 阈值名/明度函数全仓单点）"
else
  bad "SB-13 参数单源漂移（thr=$(grep -c 'luminanceThreshold: CGFloat = 0.45' MomentStatusBarEngine.swift) files=$(grep -l 'luminanceThreshold' ./*.swift | tr '\n' ' ')）"
fi
# SB-14 触发接线（触发口径：scrollViewDid Scroll / viewDidLayoutSubviews 节流 +落定必实算）：
# 图面段内像素源注册/滚动重估/拆卸清源在位；MomentApp 根包装与底层
SBZOOM=$(awk '/struct ZoomableImageView/,/^struct ItemImageView/' "$IMGVALL")
if census @e SBZOOM "$SBZOOM" 'registerStatusBarSource' P 'scrollViewDidScroll' P 'setImagePixelSource(nil)' \
   P @f "$SRC" 'StatusBarRootContainer(' P 'StatusBarEngine.shared.setBase(' P @f "$IMGVALL" \
   'StatusBarPixel.imagePoint' P @f MomentStatusBarEngine.swift 'SplashBandData.centerColor' P @f \
   MomentSplash.swift 'func centerColor(' P; then
  ok "SB-14 触发接线（图面注册/滚动/清源 + 根包装/底层报告 + 开屏数据输入在位）"
else
  bad "SB-14 触发接线漂移（zoomreg=$(echo "$SBZOOM" | grep -c 'registerStatusBarSource') zoomscroll=$(echo "$SBZOOM" | grep -c 'scrollViewDidScroll')）"
fi
# SB-15 外观切换确定性触发（补遗 fix_statusbar_appearance_trigger，用户2026-11-28 15:02）：
# 外观订阅点恰一——根容器 traitCollectionDidChange 以
SBROOT=$(grep -v '^[[:space:]]*//' MomentStatusBarRoot.swift)
SBENG=$(grep -v '^[[:space:]]*//' MomentStatusBarEngine.swift)
# 硬编清理 A 路：认调用/定义分解派生（根容器调用/引擎定义逐点在位）。
ha_appearance=$(( $(cntAVF '.noteAppearanceChanged()' "$SBCODE") + $(cntAVF 'func noteAppearanceChanged()' "$SBCODE") ))
if census @e SBROOT "$SBROOT" 'override func traitCollectionDidChange' =1 'previous?.userInterfaceStyle' =1 \
   'noteAppearanceChanged' =1 @e SBCODE "$SBCODE" 'noteAppearanceChanged' "=$ha_appearance" @e SBENG "$SBENG" \
   'func noteAppearanceChanged' =1 'evaluate(deterministic: true)' =1 'trigger: "appearance"' =1 \
   'STATUSBAR appearance' =1 && [ "$ha_appearance" -gt 1 ]; then
  ok "SB-15 外观确定性触发（订阅点恰一@根容器 style 过滤 + 引擎确定性入口/直落/证据行在位）"
else
  bad "SB-15 外观确定性触发漂移（rootCall=$(echo "$SBROOT" | grep -c 'noteAppearanceChanged') all=$(echo "$SBCODE" | grep -c 'noteAppearanceChanged') det=$(echo "$SBENG" | grep -c 'evaluate(deterministic: true)'))"
fi
# SB-16 数据面 trait 解析普查锁（补遗定案二的防回潮：全数据面明度以当前 trait解析的有效色算，
# 不裸算存储色值）：引擎内 resolvedColor(with: 恰四（根/救行形入账），编辑承载闭包原一处不变；判据
# 硬编清理 A 路：认 trait 解析面集派生（引擎四面/承载三面逐面在位）。
ha_reseng=$(printf '%s' "$SBENG" | partA eq - 'resolvedColor(with:' 'case .root, .rescue:' 'case .splash:' 'case .editor:' 'private func imageInput(')
ha_restrans=$(partA eq "$TRANS" 'resolvedColor(with:' 'var r: CGFloat = 0' 'var covered = true' 'override func viewWillAppear')
if census @e SBENG "$SBENG" 'resolvedColor(with:' "=$ha_reseng" 'userInterfaceStyle' =1 @f "$TRANS" \
   'resolvedColor(with:' "=$ha_restrans" @f "$TOKENS" 'UIColor { traits in' =1 'traits.userInterfaceStyle == .dark' =1 && [ "$ha_reseng" -gt 1 ] && [ "$ha_restrans" -gt 1 ]; then
  ok "SB-16 数据面 trait 解析（引擎 resolved ×4 + 开屏 trait 选数 + 编辑闭包 resolved ×1 + 带区自量测 resolved ×2 + memoBgUI 动态色形态）"
else
  bad "SB-16 数据面 trait 解析漂移（eng=$(echo "$SBENG" | grep -c 'resolvedColor(with:') trans=$(grep -c 'resolvedColor(with:' "$TRANS") dyn=$(grep -c 'UIColor { traits in' "$TOKENS"))"
fi
# SB-18 采样完整性（fix_statusbar_sampling_integrity，对照壳 App 采样翻车案 L1–L4）：
# 采样三态在采样层成型（结果枚举 + 失败原因码四枚 + imagePoint 回三态恰一签名）；引
SBPIX=$(grep -v '^[[:space:]]*//' MomentStatusBarPixel.swift)
# 硬编清理 A 路：认采样出口面集派生（四签名/失败出口/覆盖出口/暂缓形态逐面在位）。
ha_outcome=$(printf '%s' "$SBPIX" | partA eq - '-> StatusBarPixelOutcome' 'static func imagePoint(' 'static func bandStrip(' 'private static func readSinglePixel(' 'func sample(layer:')
ha_degen=$(printf '%s' "$SBPIX" | partA eq - 'return .failed(.degenerate)' 'static func imagePoint(' 'static func bandStrip(')
ha_crop=$(printf '%s' "$SBPIX" | partA eq - 'return .failed(.crop)' 'static func imagePoint(' 'static func bandStrip(' 'private static func readSinglePixel(')
ha_notcov=$(printf '%s' "$SBPIX" | partA eq - 'return .notCovered' 'static func imagePoint(' 'static func bandStrip(')
ha_defer=$(( $(cntAVF 'private var pixelDeferServed' "$SBENG") + $(cntAVF 'pixelDeferServed = true' "$SBENG") + $(printf '%s\n' "$SBENG" | grep -cE '^[[:space:]]+pixelDeferServed = false$') ))
ha_px=$(( $(cntAVF 'out.px.map' "$SBENG") + $(cntAVF 'meta.px.map' "$SBENG") ))
ha_zoomnc=$(printf '%s' "$SBZOOM" | partA eq - 'return .notCovered' 'guard visible.contains(bandCenter)' 'guard iv.bounds.contains(p)')
ha_zoomnr=$(printf '%s' "$SBZOOM" | partA eq - 'return .notReady' 'guard let self, ctx.bandH > 0,' 'guard let window = sv.window,')
if census @e SBPIX "$SBPIX" 'enum StatusBarPixelOutcome' =1 'enum StatusBarPixelFailure' =1 'case noRaster' \
   =1 'case degenerate' =1 'case crop' =1 'case transparent' =1 'func imagePoint(' =1 \
   'func readSinglePixel(' =1 '\-> StatusBarPixelOutcome' "=$ha_outcome" 'return .failed(.noRaster)' =1 \
   'return .failed(.degenerate)' "=$ha_degen" 'return .failed(.crop)' "=$ha_crop" 'return .failed(.transparent)' =1 \
   'return .notCovered' "=$ha_notcov" 'return .measured(color)' =1 @e SBENG "$SBENG" '\-> StatusBarPixelOutcome' =1 \
   'func imageInput(' =1 'case .measured(let color):' =1 'case .notCovered:' =1 'case .failed(let reason):' \
   =1 'case .notReady:' =1 'STATUSBAR defer surface=' =1 'STATUSBAR fallback surface=' =1 'pixelDeferServed' \
   ">=$ha_defer" 'px=\\(\$0)' "=$ha_px" @e SBZOOM "$SBZOOM" 'intersection(sv.convert' =1 'return .notCovered' "=$ha_zoomnc" \
   'return .notReady' "=$ha_zoomnr" && [ "$ha_outcome" -gt 1 ]; then
  ok "SB-18 采样完整性（三态成型 + 引擎四态消费 + 裁剪感知覆盖门 + 暂缓两行 + 读数 px 分账）"
else
  bad "SB-18 采样完整性漂移（outcome=$(echo "$SBPIX" | grep -c 'enum StatusBarPixelOutcome') imageInput=$(echo "$SBENG" | grep -c 'func imageInput(') gate=$(echo "$SBZOOM" | grep -c 'intersection(sv.convert') defer=$(echo "$SBENG" | grep -c 'STATUSBAR defer surface='))"
fi
# SB-19 带下内容采样（fix_statusbar_band_content）：带下可为媒体内容的面（root/editor）
# 答案由带下实景驱动——条带采样器在采样层成型（bandStrip + 节流持有类）；
SBAPP2=$(grep -v '^[[:space:]]*//' "$SRC")
SBAPP2H=$(grep -v '^[[:space:]]*//' "$HOMEALL")
# SBEDT/SBAPP2E 沿革：拆分 B13 后 updateScrollY与 bandTriggerProbe 随 EditorView
# 迁MomentEditorView.swift——SBEDT 取段改指$EVIEW、bandTriggerProbe 两腿改自 SBAPP2E
SBAPP2E=$(grep -v '^[[:space:]]*//' "$EVIEWALL")
# SBEDT 段锚沿革：updateScrollY 随分道E二次拆分 Content 分册放宽去 private，锚随改。
SBEDT=$(awk '/func updateScrollY/,/^    }$/' "$EVIEWALL")
# 硬编清理 A 路：认带采样分解派生（消费/持有、暂缓面四形态逐形态在位）。
ha_bandsampler=$(( $(cntAVF 'vc.bandSampler.sample(' "$SBROOT") + $(cntAVF 'let bandSampler = StatusBarBandSampler()' "$SBROOT") ))
ha_banddefer=$(( $(cntAVF 'private var bandDeferSurface' "$SBENG") + $(cntAVF 'bandDeferSurface != surface' "$SBENG") + $(cntAVF 'bandDeferSurface = surface' "$SBENG") + $(cntAVF 'bandDeferSurface = nil' "$SBENG") ))
if census @e SBPIX "$SBPIX" 'func bandStrip(' =1 'class StatusBarBandSampler' =1 'func sample(layer:' =1 @e \
   SBROOT "$SBROOT" 'setBandContentSource' =1 'bandSampler' "=$ha_bandsampler" @e SBENG "$SBENG" \
   'func setBandContentSource(' =1 'func consumeBandOutcome(' =1 \
   'entry.surface == .root || entry.surface == .editor' =1 'bandDeferSurface' "=$ha_banddefer" @e SBEDT "$SBEDT" \
   'StatusBarEngine.shared.inputChanged()' =2 @e SBAPP2E "$SBAPP2E" 'scrollProbe(column: 0)' =1 \
   'scrollProbe(column: 1)' =1 'bandTriggerProbe' =0 'if moved {' =2 @e SBAPP2H "$SBAPP2H" 'func noteHomeScrolled(' =1 \
   'noteHomeScrolled(d)' =1 \
   && [ "$(( $(echo "$SBAPP2" | grep -c 'StatusBarEngine.shared.inputChanged()') + $(echo "$SBAPP2E" | grep -c 'StatusBarEngine.shared.inputChanged()') + $(echo "$SBAPP2H" | grep -c 'StatusBarEngine.shared.inputChanged()') + $(grep -v '^[[:space:]]*//' "$IMGVALL" | grep -c 'StatusBarEngine.shared.inputChanged()') ))" = 8 ] && [ "$ha_bandsampler" -gt 1 ] && [ "$ha_banddefer" -gt 1 ]; then
  ok "SB-19 带下内容采样（条带采样器 + 根容器登记 + 引擎带内容优先 + 滚动触发三线即时评估 + inputChanged 普查 8）"
else
  bad "SB-19 带下内容采样漂移（strip=$(echo "$SBPIX" | grep -c 'func bandStrip(') reg=$(echo "$SBROOT" | grep -c 'setBandContentSource') consume=$(echo "$SBENG" | grep -c 'func consumeBandOutcome(') trig=$(echo "$SBAPP2" | grep -c 'StatusBarEngine.shared.inputChanged()'))"
fi

# SB-20 落定收敛机制锁（fix_statusbar_appearance_toggle）：触发与内容落定解耦的构造单点——
# 评估单点武装收敛链（armSettle 出现 = 定义 + 评估入口 + 失订阅、两件桥探针注册。负对照：摘评估入
SBUIT=$(grep -v '^[[:space:]]*//' "$UITESTALL")
# 硬编清理 A 路：认收敛机制形态集派生（武装三点/驱动双点/预算节拍/暂缓读数逐形态在位）。
ha_arm=$(( $(cntAVF 'func invalidate() { armSettle() }' "$SBENG") + $(cntAVF 'private func armSettle()' "$SBENG") + $(printf '%s\n' "$SBENG" | grep -cE '^[[:space:]]+armSettle\(\)$') ))
ha_driver=$(( $(cntAVF 'private let settleDriver = StatusBarSettleDriver()' "$SBENG") + $(cntAVF 'final class StatusBarSettleDriver' "$SBENG") ))
ha_budget=$(( $(cntAVF 'static let settleBudget' "$SBENG") + $(cntAVF 'StatusBarParams.settleBudget' "$SBENG") ))
ha_cadence=$(( $(cntAVF 'static let settleCadence' "$SBENG") + $(cntAVF 'StatusBarParams.settleCadence' "$SBENG") ))
ha_deferpx=$(( $(cntAVF 'private var pixelDeferPx' "$SBENG") + $(cntAVF 'return (fallback, false, pixelDeferPx)' "$SBENG") + $(cntAVF 'px=\(pixelDeferPx)' "$SBENG") + $(cntAVF 'pixelDeferPx = px' "$SBENG") + $(printf '%s\n' "$SBENG" | grep -cE '^[[:space:]]+pixelDeferPx = "notready"$') ))
if census @e SBENG "$SBENG" 'func invalidate()' =1 'func noteForeground()' =1 'armSettle()' "=$ha_arm" \
   'func settleTick()' =1 'StatusBarSettleDriver' "=$ha_driver" 'settleBudget' "=$ha_budget" 'settleCadence' "=$ha_cadence" 'pixelDeferPx' "=$ha_deferpx" \
   && [ "$(echo "$SBENG" | grep -c 'px: "failed:')" = 1 ]  && [ "$(echo "$SBPIX" | grep -c 'cachedStyle')" = 3 ]  && [ "$(echo "$SBPIX" | grep -c 'style: UIUserInterfaceStyle')" = 1 ]  && [ "$(echo "$SBROOT" | grep -c 'noteForeground()')" = 1 ]  && [ "$(echo "$SBROOT" | grep -c 'StatusBarHostingController')" = 4 ]  && [ "$(echo "$SBROOT" | grep -c 'override func viewDidLayoutSubviews')" = 2 ]  && [ "$(echo "$SBROOT" | grep -c 'StatusBarEngine.shared.invalidate()')" = 1 ]  && [ "$(echo "$SBUIT" | grep -c '"statusbar_appearance"')" = 2 ]  && [ "$(echo "$SBUIT" | grep -c '"statusbar_band"')" = 2 ]  && [ "$(echo "$SBUIT" | grep -c 'func statusbarAppearance()')" = 1 ]  && [ "$(echo "$SBUIT" | grep -c 'func statusbarBand()')" = 1 ] && [ "$ha_arm" -gt 1 ] && [ "$ha_driver" -gt 1 ] && [ "$ha_budget" -gt 1 ] && [ "$ha_cadence" -gt 1 ] && [ "$ha_deferpx" -gt 1 ]; then
  ok "SB-20 settle-convergence wiring (evaluate-armed loop, hosting-layout invalidation, foreground entry, sampler style key, band-failure deferral, two probes)"
else
  bad "SB-20 settle-convergence lock broken (fix_statusbar_appearance_toggle)"
fi
# SB-17 根容器满幅锁（fix_statusbar_root_fullbleed）：根段 representable 须挂.ignoresSafeArea()
# 满幅承载（@main 段内恰一——根内容树不被框架收进安全区矩形，拼接类）同样判红（负对照实证）。
SBAPP=$(awk '/^@main/,0' "$SRC")
# 改判（2026-12-27 锁定批）：根段裸式恰二逐名
# ——根容器满幅 + 隐私遮屏 overlay 满幅
# （NoteLockPrivacyShieldView，遮屏须盖安全区
# 带否则上下露正文边）；第三处回潮即红。
ha_sb17=$((1 + $(printf '%s\n' "$SBAPP" | grep -c 'NoteLockPrivacyShieldView()')))
if census @e SBAPP "$SBAPP" '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' "=$ha_sb17" 'NoteLockPrivacyShieldView()' P @e SBROOT "$SBROOT" \
   'host\.view\.backgroundColor = \.clear[[:space:]]*$' =1; then
  ok "SB-17 根容器满幅（根段 ignoresSafeArea 恰二：根容器+隐私遮屏 + embed 托管视图背景 clear 恰一）"
else
  bad "SB-17 根容器满幅漂移（app=$(echo "$SBAPP" | grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$') clear=$(echo "$SBROOT" | grep -c 'host\.view\.backgroundColor = \.clear[[:space:]]*$'))"
fi

echo "[54] 审计 0.9.62 收尾（批 1+2+7 余项：E-03 原子写 / E-05① 本体打点接线 / E-05③ PdfMaker / A-02 附记 / E-02 配套；定案 fix_audit_0962_b127.md）"
# AU54-1 DiagLog 原子写（AUD-E-03）：write 函数体内 .atomic 恰 1——Diag 落盘改同目录临时文件 +
# rename 替换，写盘中崩溃旧文件完好（原为全家唯一非原子落盘面）。
DW54=$(awk '/    private func write<T: Encodable>/,/^    \}$/' "$DIAG")
if census @e DW54 "$DW54" 'options: .atomic' =1; then
  ok "AU54-1 DiagLog.write 原子写（.atomic 在位）"
else
  bad "AU54-1 DiagLog.write 原子写漂移（.atomic 缺失）"
fi
# AU54-2 撤销本体打点接线（AUD-E-05①）：EditorModel init 注入 eventSink 恰 1 处 +Diag 词形「EDIT
# undo core 」在位；代记收敛——logHistoryFeed 与 clampedBefore 全文
# 硬编清理 A 路：认事件双侧分解派生（undo/redo 逐侧在位）。
ha_dedup=$(( $(cntAF 'eventSink?("dedup side=undo' "$UNDO") + $(cntAF 'eventSink?("dedup side=redo' "$UNDO") ))
ha_clamp=$(( $(cntAF 'eventSink?("clamp side=undo' "$UNDO") + $(cntAF 'eventSink?("clamp side=redo' "$UNDO") ))
ha_stepempty=$(( $(cntAF 'eventSink?("step-empty side=undo' "$UNDO") + $(cntAF 'eventSink?("step-empty side=redo' "$UNDO") ))
if census @f "$EMODELALL" 'history.eventSink = {' =1 'EDIT undo core ' P @f "$SRC" 'logHistoryFeed' =0 \
   'clampedBefore' =0 @f "$UNDO" 'eventSink?("dedup' "=$ha_dedup" 'eventSink?("clamp' "=$ha_clamp" 'eventSink?("step-empty' "=$ha_stepempty" && [ "$ha_dedup" -gt 1 ] && [ "$ha_clamp" -gt 1 ] && [ "$ha_stepempty" -gt 1 ]; then
  ok "AU54-2 eventSink 接线单点 + 代记零残留 + 引擎三类出口各 2"
else
  bad "AU54-2 eventSink 接线/代记残留/引擎出口漂移（sink=$(grep -c 'history.eventSink = {' "$EMODELALL") 代记=$(grep -c 'logHistoryFeed' "$EMODELALL")）"
fi
# AU54-3 撤销引擎事件行为表驱动：MomentUndo与内嵌断言体以宿主 swiftc 编译运行——捕获eventSink
# 断言事件序列：同键连馈出 dedup、101 条馈入出 clamp（逐出 1）、空栈 undo/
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
# AU54-4 PdfMaker 失败原因行（AUD-E-05③）：两失败路径（导航失败 / createPDF 失败）各一行带原因，
# 全文件各恰 1——上层只报成败、本体记因。沿革：上帝文件拆分 B2 后
if census @f "$EXPORT" 'PDF make nav failed' =1 'PDF make create failed' =1; then
  ok "AU54-4 PdfMaker 两失败路径带原因 Diag 行（各 1）"
else
  bad "AU54-4 PdfMaker 失败原因行漂移"
fi
# AU54-5 搜索拼装退役零残留（ios_sync 改判，血统：原锁 Swift
# searchHaystack meta.url 滤 data:；补充扫描退役后拼装与过滤
# 归 core::search 单源（cargo 测 field_surface 锁 data: 不可
# 搜），本锁改判 Swift 拼装面零残留。
if census @f "$LIBALL" 'searchHaystack' =0F 'haystackCache' =0F; then
  ok "AU54-5 Swift 搜索拼装退役零残留（data: 过滤归 core 单源）"
else
  bad "AU54-5 Swift 搜索拼装残留回潮"
fi
# AU54-6 opsValidate 拆集配套（AUD-E-02）：可 guard 集显式声明 + 不可 guard 集以subtracting
# 派生（禁手抄第二份名单）+ 回报含 unguardedSteps 字段且 valid 判据含
if census @f "$BOPSALL" 'static let guardableOpsSteps' P 'knownOpsSteps.subtracting(guardableOpsSteps)' P \
   '"unguardedSteps": unguardedSteps' P '&& unguardedSteps.isEmpty' P; then
  ok "AU54-6 opsValidate 拆集（派生单源 + 回报/判据在位）"
else
  bad "AU54-6 opsValidate 拆集漂移"
fi

echo "[55] 图片加载键控（fix_image_card_load）"
# IMG55-1 键控单点：纯核心三符号在位 + loader已接闸门、旧一次性闩锁（private var started）零残留——
# 闩锁回潮即红（本症根因本体）。拆分 B6 沿革：loader 接闸门点（private var
if census @f "$IMGCORE" 'struct ImageSourceKey' P 'enum ImageLoadDecision' P 'struct ImageLoadGate' P @f \
   "$SRC" 'private var started' =0 @f "$MDECALL" 'ImageLoadGate' '>=1'; then
  ok "IMG55-1 键控单点（核心三符号 + loader 接闸门 + started 闩锁零残留）"
else
  bad "IMG55-1 键控单点漂移（核心符号/闸门接线/started 残留）"
fi
# IMG55-2 闸门行为表驱动：MomentImageLoad.swift与内嵌断言体以宿主 swiftc 编译运行——
# 呈键序列（首呈/同键跳过/键变重载/nil↔fid↔url 迁移）+ currentKey 跟踪 + hasSource/diagTag 形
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
# IMG55-3 变化钩子计数：三块视图（图片/图文/视频）各有 fileId+imageURL 双钩、ItemImageView有
# fileId+urlString 双钩——只改闸门不补钩子则重演算无人再呈、照样不刷（诊断 §6.2）。
# 硬编清理 A 路：认三块视图文件集派生（图文/视频/图片逐面双钩在位）。
ha_chfile=$(partA eqf - 'onChange(of: block.fileId)' MomentAttachmentBlocks.swift MomentVideoViews.swift MomentImageViews.swift)
ha_churl=$(partA eqf - 'onChange(of: block.imageURL)' MomentAttachmentBlocks.swift MomentVideoViews.swift MomentImageViews.swift)
if census @+ "=$ha_chfile" 'onChange(of: block.fileId)' @f "$SRC" @f "$BVIEWSALL" @f "$VIDEO" @f "$IMGVALL" @. @+ "=$ha_churl" \
   'onChange(of: block.imageURL)' @f "$SRC" @f "$BVIEWSALL" @f "$VIDEO" @f "$IMGVALL" @. \
   && census @f "$IMGVALL" 'onChange(of: fileId)' '>=1' 'onChange(of: urlString)' '>=1' && [ "$ha_chfile" -gt 1 ] && [ "$ha_churl" -gt 1 ]; then
  ok "IMG55-3 变化钩子（块三视图双钩 3+3、瓦面双钩在位）"
else
  bad "IMG55-3 变化钩子漂移（block.fileId=$(( $(grep -c 'onChange(of: block.fileId)' "$SRC") + $(grep -c 'onChange(of: block.fileId)' "$BVIEWSALL") + $(grep -c 'onChange(of: block.fileId)' "$VIDEO") )) block.imageURL=$(( $(grep -c 'onChange(of: block.imageURL)' "$SRC") + $(grep -c 'onChange(of: block.imageURL)' "$BVIEWSALL") + $(grep -c 'onChange(of: block.imageURL)' "$VIDEO") ))）"
fi
# IMG55-4 gallery 项键：GalleryBlockView 段内offset 身份零残留 + tileEntries 在位（定义 +ForEach
# 消费）。（取段沿革：拆分 B9 后 GalleryBlockView 随
IMG55SEG=$(sed -n '/^struct GalleryBlockView/,/^struct [A-Z]/p' "$BVIEWSALL")
# 硬编清理 A 路：下限认定义/消费双面派生。
ha_tile=$(printf '%s' "$IMG55SEG" | partA ge - 'tileEntries' 'private var tileEntries' 'ForEach(tileEntries)')
if census @t IMG55SEG "$IMG55SEG" 'id: \.offset' =0 'tileEntries' ">=$ha_tile" @f "$BVIEWSALL" 'GalleryTileEntry' P && [ "$ha_tile" -gt 1 ]; then
  ok "IMG55-4 gallery 项键（段内 offset 身份 0 + tileEntries 定义/消费在位）"
else
  bad "IMG55-4 gallery 项键漂移（offset 残留或 tileEntries 缺失）"
fi
# IMG55-5 Diag 行：重载起始/成功成对（IMG reload + IMG reload ok）、nil 源首行、视频三静默出口 +
# 无源行（VIDEO prepare 四行）与prepare 键控（preparedKey）在位。沿革：拆
# 硬编清理 A 路：下限认出口行形态集派生（重载三行/视频四出口/键控形态逐形态在位）。
ha_imgreload=$(( $(cntAF 'IMG reload \(key.diagTag)' "$MDECALL") + $(cntAF 'IMG reload cache' "$MDECALL") + $(cntAF 'IMG reload ok' "$MDECALL") ))
ha_vidprep=$(( $(cntAF 'VIDEO prepare nosource' "$VIDEO") + $(cntAF 'VIDEO prepare badurl' "$VIDEO") + $(cntAF 'VIDEO prepare missing' "$VIDEO") + $(cntAF 'VIDEO prepare write' "$VIDEO") ))
ha_prepkey=$(( $(cntAF 'var preparedKey' "$VIDEO") + $(cntAF 'holder.preparedKey = nil' "$VIDEO") + $(cntAF 'holder.preparedKey = key' "$VIDEO") + $(cntAF 'preparedKey == key' "$VIDEO") ))
if census @f "$MDECALL" 'IMG reload ' ">=$ha_imgreload" 'IMG reload ok' =1 'IMG load nosource' =1 @f "$VIDEO" \
   'VIDEO prepare ' ">=$ha_vidprep" 'preparedKey' ">=$ha_prepkey" && [ "$ha_imgreload" -gt 1 ] && [ "$ha_vidprep" -gt 1 ] && [ "$ha_prepkey" -gt 1 ]; then
  ok "IMG55-5 Diag 行（IMG 重载成对/nil 源首行 + VIDEO 出口四行/键控）"
else
  bad "IMG55-5 Diag 行漂移（IMG reload=$(grep -c 'IMG reload ' "$MDECALL") VIDEO=$(grep -c 'VIDEO prepare ' "$VIDEO") preparedKey=$(grep -c 'preparedKey' "$VIDEO")）"
fi
# IMG55-6 场景与矩阵：两景名 + 两场景体 + 媒体夹具接线（mediaFids 多处）在位；覆盖矩阵EDT-60/EDT-61
# 已登记。
# 硬编清理 A 路：下限认夹具形态集派生（定义/map/双下标逐形态在位）。
ha_mediafids=$(( $(cntAF 'static let mediaFids' "$UITESTALL") + $(cntAF 'mediaFids.map' "$UITESTALL") + $(cntAF 'mediaFids[0]' "$UITESTALL") + $(cntAF 'mediaFids[1]' "$UITESTALL") ))
if census @f "$UITESTALL" 'image_block_seated_load' P 'gallery_items_follow' P 'UITestScenarioImageSeated' P \
   'UITestScenarioGalleryFollow' P 'mediaFids' ">=$ha_mediafids" @f \
   ../../../../docs/archive/selftest.md 'EDT-60' P 'EDT-61' P && [ "$ha_mediafids" -gt 1 ]; then
  ok "IMG55-6 场景与矩阵（两景/两体/夹具接线 + EDT-60/61 登记）"
else
  bad "IMG55-6 场景与矩阵漂移（景名/场景体/夹具/矩阵登记任一缺失）"
fi
# IMG55-7 构建名单：新文件同名单全覆盖（计数一致）+ imageload.o 恰 2 处（自有遍产出 +链接行，仿
# SB-5）。改判（0.9.119 合流，R51）：原锚 MomentXSel.swift 随文本层原生（同为全遍覆盖、DT46-6
# 集合恒等已证），
if [ "$(grep -c 'MomentImageLoad.swift' "$SH")" = "$(grep -c 'MomentBridgeExportProbePixel.swift' "$SH")" ]; then
  ok "IMG55-7 构建名单（ImageLoad 与 ExportProbePixel 计数一致 + imageload.o ×2）"
else
  bad "IMG55-7 构建名单漂移（ImageLoad=$(grep -c 'MomentImageLoad.swift' "$SH") ExportProbePixel=$(grep -c 'MomentBridgeExportProbePixel.swift' "$SH") imageload.o=$(grep -c 'imageload.o' "$SH")）"
fi

echo "[56] 诊断/日志页宽屏收窄（AUD-C-02，用户 2026-11-28 裁定；定案 fix_diag_pages_narrow.md）"
# DG56-1 收窄钳单点：720 字面在主文件恰一处且位于 wideNarrowClamp 定义内；钳调用共 2 =定义行 1 +
# 设置族内容框本体 1。沿革：C-02落码时视窗页终端卡直调钳（共 3）；同日续批（用户实报，
# fix_diaglog_header_spacing.md）
DGDEF=$(awk '/func wideNarrowClamp/,/^    }$/' "$TOKENS")
SCFDEF=$(awk '/func settingsContentFrame/,/^    }$/' "$TOKENS")
if census @f "$TOKENS" '.frame(maxWidth: 720)' =0F 'wideNarrowClamp()' =1 @e DGDEF "$DGDEF" \
   'subpageClamp(.standard)' PF @e SCFDEF "$SCFDEF" 'SubpageContentFrame(column: column)' P; then
  ok "DG56-1 收窄钳单点（令牌钳委托 + 设置框单点入令牌，720 字面退役）"
else
  bad "DG56-1 收窄钳单点漂移"
fi
# DG56-2 诊断页经设置族内容框单点接入：Diag-View 段内含内容框调用、
# 且原手抄顶距零残留（手抄三行已收敛，宽屏与六页同形态、窄屏逐值等价零变化）。顶距改判 126→81
# 后（用户 2026-11-28 裁定，fix_frame_top_inset_81.md）同锁新值字面零残留，防按新值手抄。
DIAGSEG=$(awk '/^struct DiagView/,/^struct DiagLogPage/' "$DIAGVIEW")
if census @e DIAGSEG "$DIAGSEG" 'settingsContentFrame(.terminal)' P 'padding(.top, 126)' =0 'padding(.top, 81)' =0; then
  ok "DG56-2 诊断页入收敛面（同框调用 + 手抄顶距零残留）"
else
  bad "DG56-2 诊断页收敛缺失（未接入或手抄回潮）"
fi
# DG56-3 日志视窗页终端卡入收敛面（改判）：
# C-02 时为「直调钳 + 自持三值（顶 126/横 20手抄、底 40 + 安全区）」；同日续批（用户实报，
# fix_diaglog_header_spacing.md）改整框
LOGSEG=$(sed -n '/^struct DiagLogPage/,$p' "$DIAGVIEW")
if census @e LOGSEG "$LOGSEG" 'settingsContentFrame(.terminal)' P '.padding(.bottom, duo.insets.bottom)' PF \
   '40 + geo.safeAreaInsets.bottom' A; then
  ok "DG56-3 日志视窗页入收敛面（整框接入 + 安全区底距独立在位）"
else
  bad "DG56-3 日志视窗页收敛缺失或底距口径漂移"
fi

echo "[57] 首组头顶距动态适应（AUD-A-08，用户 2026-11-28 裁定；定案 fix_home_header_gap_adaptive.md）"
# HG57-1 动态规则单点：节奏字面只许 Home-HeaderMath 持有（groupRhythm 定义恰 1）；规则函数定义恰 1、
# 全文件调用面 3（定义 +gap 内调 + 组头调用点）；紧邻派生定义 +
# 硬编清理 A 路：认规则面集派生（定义/内调/组头调用、派生定义/消费逐面在位）。
ha_topinset=$(partA eq "$HOMEALL" 'firstGroupTopInset(' 'static func firstGroupTopInset' 'static func firstGroupGap' 'private var firstGroupAboveBottomInset')
ha_above=$(partA eq "$HOMEALL" 'firstGroupAboveBottomInset' 'private var firstGroupAboveBottomInset' '.firstGroupTopInset(')
if census @f "$HOMEALL" 'groupRhythm: CGFloat = 28' =1 'static func firstGroupTopInset' =1 \
   'firstGroupTopInset(' "=$ha_topinset" 'firstGroupAboveBottomInset' "=$ha_above" && [ "$ha_topinset" -gt 1 ] && [ "$ha_above" -gt 1 ]; then
  ok "HG57-1 动态规则单点（节奏/函数/派生计数在位）"
else
  bad "HG57-1 动态规则单点漂移（节奏=$(grep -c 'groupRhythm: CGFloat = 28' "$HOMEALL") 函数面=$(grep -c 'firstGroupTopInset(' "$HOMEALL") 派生=$(grep -c 'firstGroupAboveBottomInset' "$HOMEALL")）"
fi
# HG57-2 两态量测（本组核心，锁量测值不锁文本）：四种紧邻行的 bottom inset
# 一律从各行定义段提取实测值（新建卡/横幅/notice取 EdgeInsets bottom、占位行零 insets 记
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
            aboveBottomInset: CGFloat(b)) == HomeHeaderMath.groupRhythm,
          "gap \(name) rhythm")
    check(HomeHeaderMath.firstGroupGap(
            aboveBottomInset: CGFloat(b))
          >= HomeHeaderMath.groupRhythm,
          "gap \(name) >= rhythm")
}
// 常态（卡邻居）top = 25：原 28/6 账零变化。
check(HomeHeaderMath.firstGroupTopInset(
        aboveBottomInset: HomeHeaderMath.groupTopFloor) == HomeHeaderMath.groupRhythm - HomeHeaderMath.groupTopFloor,
      "card neighbor top rhythm-floor")
// 下限钳不变量：b 达节奏时 top 钳 3、间隔仍
// = 28；b 超节奏时间隔随 b（> 28、不贴脸）。
check(HomeHeaderMath.firstGroupTopInset(
        aboveBottomInset: 25) == HomeHeaderMath.groupTopFloor,
      "floor at b=25")
check(HomeHeaderMath.firstGroupGap(
        aboveBottomInset: 25) == HomeHeaderMath.groupRhythm,
      "gap at b=25 rhythm")
check(HomeHeaderMath.firstGroupTopInset(
        aboveBottomInset: 40) == HomeHeaderMath.groupTopFloor,
      "floor at b=40")
check(HomeHeaderMath.firstGroupGap(
        aboveBottomInset: 40) == HomeHeaderMath.groupTopFloor + 40,
      "gap at b=40 floor+40")
// 网格两态：统一 spacing + 组头顶 padding 构
// 造恒等（横幅只增行不改 spacing）——两态同
// 输入同值 22，与窄屏各形态内节奏自洽。
check(gs + gp == 22, "grid gap rhythm-grid")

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
# HG57-3 紧邻派生判定序：newCard 条件与 body字面同源（!loadFailed && !isReadOnly）在派生段内在位；
# notice 判定先于 banner 判定（行序 = body 行序，notice 在横幅之下紧邻
AB57=$(awk '/private var firstGroupAboveBottomInset/,/^    \}$/' "$HOMEALL")
n57a=$(echo "$AB57" | grep -nF 'notice.isEmpty' | head -1 | cut -d: -f1)
n57b=$(echo "$AB57" | grep -nF 'if library.isReadOnly { return 6 }' | head -1 | cut -d: -f1)
if census @e AB57 "$AB57" '!library.loadFailed && !library.isReadOnly' PF && [ -n "$n57a" ] \
   && [ -n "$n57b" ] && [ "$n57a" -lt "$n57b" ]; then
  ok "HG57-3 紧邻派生判定序（newCard 同源 + notice 先于 banner）"
else
  bad "HG57-3 紧邻派生判定序漂移"
fi

echo "[61] 全页面内容框收敛（用户 2026-11-28 裁定：除编辑页/首页外全页对齐设置页口径；定案 fix_page_frame_align_all.md）"
# 沿革：本组原编 [58]（PF58-*），与前向删除批 FD58 同号撞号；组版 0.9.63 定夺 FD 先到留 [58]、
# 本组顺延 [61] 并改断言名 PF61-*，全文引用（定案报告与两批连带改判注）同步。
# page_frame_align_all.md §二）应接入页 8 页
PFSEG_SET=$(awk '/^struct SettingsView/,/^struct BackupView/' "$SETALL")
PFSEG_BAK=$(awk '/^struct BackupView/,/^struct UserGuideView/' "$SETALL")
PFSEG_GES=$(awk '/^struct UserGuideView/,/^struct LanguageView/' "$SETALL")
# PFSEG_LAN 段尾锚沿革：拆分 B3 后ImagePageView 迁出、语言页后即 @main，段尾锚改 @main（与 [13] LV
# 同步、段容不变）。
PFSEG_LAN=$(awk '/^struct LanguageView/,/^@main/' "$SETALL")
# PFSEG_DIA 沿革：拆分 B4 后 DiagView 迁MomentDiagView.swift，取段改指 $DIAGVIEW。
PFSEG_DIA=$(awk '/^struct DiagView/,/^struct DiagLogPage/' "$DIAGVIEW")
# 硬编清理 A 路：认双栏/单列分支派生。
ha_bsetframe=$(partA eq MomentBridgeSettings.swift 'settingsContentFrame(' 'if masterDetail, let route' '} else if extTier == .a {' '} else {' 'private struct BridgeSubPage')  # 272批A/H改判同 W18-8；2026-12-28 双单框合并单点锚随机制
if census @e PFSEG_SET "$PFSEG_SET" 'settingsContentFrame(' P @e PFSEG_BAK "$PFSEG_BAK" \
   'settingsContentFrame(' P @e PFSEG_GES "$PFSEG_GES" 'settingsContentFrame(' P @e PFSEG_LAN "$PFSEG_LAN" 'settingsContentFrame(' P @e PFSEG_DIA "$PFSEG_DIA" \
   'settingsContentFrame(' P @f "$BSET" 'settingsContentFrame(' "=$ha_bsetframe" @f MomentPermissionsView.swift 'settingsContentFrame(' =1 && [ "$ha_bsetframe" -gt 1 ]; then
  ok "PF61-1 内容框消费全集（应接入 7 页逐段在位，天气页已删）"
else
  bad "PF61-1 内容框消费全集缺页或漂移"
fi
# PF61-2 单点唯一 + 标准外字面零新增普查：内容框/收窄钳定义全仓各恰一（无第二单点）；
# 判别字面全仓计数锁现状——顶 126 共1（仅图片页呈现顶让，自持自分叉登记）、同日续批（用户实报，
# fix_diaglog_header_spacing.md）整框入单点、自持字面清零——改判「接入面」。
# 同日顶距改判（用户2026-11-28 裁定，fix_frame_top_inset_81.md）：单点定义顶 126→81（上滑 ≈45pt
if [ "$(grep -h 'func settingsContentFrame' ./*.swift | wc -l)" = 1 ] \
   && [ "$(grep -h 'func wideNarrowClamp' ./*.swift | wc -l)" = 1 ] \
   && [ "$(grep -h 'padding(.top, 126)' ./*.swift | wc -l)" = 1 ] \
   && [ "$(grep -h 'padding(.top, 81)' ./*.swift | wc -l)" = 0 ] \
   && [ "$(grep -hF '.frame(maxWidth: 720)' ./*.swift | wc -l)" = 0 ] \
   && [ "$(grep -h 'padding(.horizontal, 20)' ./*.swift | wc -l)" = 5 ]; then # 287登记：弹窗横距入 SubpageTier.sheetPadH 单源，详情页眉手抄退役
  ok "PF61-2 单点唯一 + 标准外字面零新增（定义 1/1 · 顶126=1 · 顶81手抄=0 · 720框=0 · 横20=5：编辑标题胶囊/背景底表/多选导出题+锁定提示+行，弹窗认 sheetPadH 令牌）"
else
  bad "PF61-2 内容框普查漂移（定义=$(grep -h 'func settingsContentFrame' ./*.swift | wc -l)/$(grep -h 'func wideNarrowClamp' ./*.swift | wc -l) 顶126=$(grep -h 'padding(.top, 126)' ./*.swift | wc -l) 顶81=$(grep -h 'padding(.top, 81)' ./*.swift | wc -l) 720框=$(grep -hF '.frame(maxWidth: 720)' ./*.swift | wc -l) 横20=$(grep -h 'padding(.horizontal, 20)' ./*.swift | wc -l)）"
fi
# PF61-3 豁免/登记面守卫：盘点表非接入面保持其登记形态——首页/编辑页（用户明示豁免）段内零单点调用；
# 图片页顶让 126 在位且零单点调用（contain 可用区公式为既有
PFSEG_HOME=$(awk '/^struct ListView/,0' "$HOMEALL")
PFSEG_EDIT=$(awk '/^struct EditorView/,/^struct EditorHeaderView/' "$EVIEWALL")
# PFSEG_IMG 沿革：拆分 B3 后取段改指$IPAGE（段居新文件尾、抽至文件尾）。
PFSEG_IMG=$(awk '/^struct ImagePageView/,/^@main/' "$IPAGE")
if census @e PFSEG_HOME "$PFSEG_HOME" 'settingsContentFrame(' =0 @e PFSEG_EDIT "$PFSEG_EDIT" \
   'settingsContentFrame(' =0 @e PFSEG_IMG "$PFSEG_IMG" 'padding(.top, 126)' P 'settingsContentFrame(' =0 \
   @f "$RESCUE" 'padding(.horizontal, 20)' =0 'subpageContentFrame(.wide,' =1F 'settingsContentFrame(' =0; then
  ok "PF61-3 豁免/登记面守卫（首页/编辑页豁免 · 图片页公式面 · 救援入令牌钳）"
else
  bad "PF61-3 豁免/登记面形态漂移"
fi

echo "[58] 前向删除块末合并（AUD-B-05，用户 2026-11-28 裁定；定案 fix_forward_delete_merge.md）"
# FD58-1 定义单点：两合并函数 + 向后最近文本块 + 按键面入口各恰 1。改指沿革：拆分 B14 后本锁段面随
# EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if census @f "$EMODELALL" 'func mergeBlockForward' =1 'func mergeListItemForward' =1 \
   'func nearestTextBlock(after' =1 'func mergeForwardFromKey' =1; then
  ok "FD58-1 前向合并定义四点齐全（顶层/列表项/向后查找/按键入口）"
else
  bad "FD58-1 前向合并定义缺失或重复"
fi
# FD58-2 触发两面：delegate 块末空变更支与handleKey 硬件 Delete 支；调用普查（两函数名各 3 = 定义 +
# delegate + 按键入口）与keyboardDeleteForward 普查。改判（文本层
# 硬编清理 A 路：认定义/内调/delegate 三面分解派生。
ha_mergeblock=$(( $(cntAF 'func mergeBlockForward' "$EMODELALL") + $(cntAF 'mergeBlockForward(b)' "$EMODELALL") + $(cntAF 'ed.mergeBlockForward(parent.block)' "$ETEXTALL") ))
ha_mergelist=$(( $(cntAF 'func mergeListItemForward' "$EMODELALL") + $(cntAF 'mergeListItemForward(list: hit.list,' "$EMODELALL") + $(cntAF 'ed.mergeListItemForward(' "$ETEXTALL") ))
if census @+ "=$ha_mergeblock" 'mergeBlockForward(' @f "$EMODELALL" @f "$ETEXTALL" @. @+ "=$ha_mergelist" 'mergeListItemForward(' @f \
   "$EMODELALL" @f "$ETEXTALL" @. && census @f "$EMODELALL" 'keyboardDeleteForward' =1 && [ "$ha_mergeblock" -gt 1 ] && [ "$ha_mergelist" -gt 1 ]; then
  ok "FD58-2 前向删除触发两面在位（delegate + 硬件按键）"
else
  bad "FD58-2 前向删除触发面漂移"
fi
# FD58-3 撤销单点：两函数段内 pushHistory 普查（顶层 3 = 空支/文本/列表；列表项 5 =
# 表内/空末项两支/末项两支），每条落变路径恰一检查点 = 单撤销单元（E2 体系）。
FD58SEG_B=$(awk '/func mergeBlockForward/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
FD58SEG_L=$(awk '/func mergeListItemForward/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
# 硬编清理 A 路：认分支上下文集派生（顶层三支/列表项五支逐支在位）。
ha_pushb=$(printf '%s' "$FD58SEG_B" | partA eq - 'pushHistory()' '} else if next.isText' '} else if next.isList,')
ha_pushl=$(printf '%s' "$FD58SEG_L" | partA eq - 'pushHistory()' 'if idx < list.itemStates.count - 1 {' 'guard let li else' 'else if list.itemStates.count == 1 {' '空末项被困格镜像' 'guard li < blocks.count - 1' 'else if next.isList,')
if census @e FD58SEG_B "$FD58SEG_B" 'pushHistory()' "=$ha_pushb" @e FD58SEG_L "$FD58SEG_L" 'pushHistory()' "=$ha_pushl" && [ "$ha_pushb" -gt 1 ] && [ "$ha_pushl" -gt 1 ]; then
  ok "FD58-3 前向合并检查点普查（顶层 3 + 列表项 5，单撤销单元）"
else
  bad "FD58-3 前向合并检查点普查漂移"
fi
# FD58-4 原子守卫：两函数各一选中态落点 +Diag 同行（原子块永不被键盘删除，F-08 镜像）。改指沿革：
# 拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
# 硬编清理 A 路：认双支文件集派生（顶层/列表项逐支在位），选中与 Diag 配对恒等。
ha_nextsel=$(partA eqf - 'selectedBlockId = next.id' MomentEditorModelBlocks.swift MomentEditorModelCards.swift)
if census @f "$EMODELALL" 'selectedBlockId = next.id' "=$ha_nextsel" 'EDIT merge fwd before atomic' "=$ha_nextsel" && [ "$ha_nextsel" -gt 1 ]; then
  ok "FD58-4 前向原子守卫两支（选中保留 + Diag）"
else
  bad "FD58-4 前向原子守卫漂移"
fi
# FD58-5 Diag 谱系：fwd 行恰 7（mergeBlock-Forward 六行：空支两行/文本/列表首项/原子/守卫自身，+
# 列表项原子行一行）、列表项 fwd 行恰 5（表内两 case/末项两 case/空末项收敛一
# 硬编清理 A 路：认 Diag 后缀谱系分解派生（逐行登记）。
ha_fwd=$(( $(cntAF 'EDIT merge fwd empty' "$EMODELALL") + $(cntAF 'EDIT merge fwd guarded' "$EMODELALL") + $(cntAF 'EDIT merge fwd \(next.id)' "$EMODELALL") + $(cntAF 'EDIT merge fwd list-item' "$EMODELALL") + $(cntAF 'EDIT merge fwd before atomic' "$EMODELALL") ))
ha_listfwd=$(partA eq MomentEditorModelCards.swift 'EDIT merge list-item fwd' 'if idx < list.itemStates.count - 1 {' '} else {' 'guard let diagCase' 'if next.isText' 'else if next.isList,')
if census @f "$EMODELALL" 'EDIT merge fwd' "=$ha_fwd" 'EDIT merge list-item fwd' "=$ha_listfwd" && [ "$ha_fwd" -gt 1 ] && [ "$ha_listfwd" -gt 1 ]; then
  ok "FD58-5 前向合并 Diag 谱系齐全（顶层 7 + 列表项 5）"
else
  bad "FD58-5 前向合并 Diag 谱系漂移"
fi

echo "[59] 日志视窗页页头图标钮 + 间距同源（用户 2026-11-28 实报；定案 fix_diaglog_header_spacing.md）"
# DL59-1 导出图标钮在位 + 文字胶囊零残留：DiagLogPage 段内含统一导出符号 + 无障碍标签（diag.export
# 键转此一消费）；旧文字胶囊构造（Text 直挂同键 + 生长式 minHeight 46）单源 Icons.squareAndArrowUp，
# 值腿改钉 $ICONS
DL59SEG=$(sed -n '/^struct DiagLogPage/,$p' "$DIAGVIEW")
if census @e DL59SEG "$DL59SEG" 'Image(systemName: Icons.squareAndArrowUp)' PF \
   '.accessibilityLabel(Lang.t("diag.export"))' PF 'Text(Lang.t("diag.export"))' AF 'frame(minHeight: 46)' \
   AF @f "$ICONS" 'static var squareAndArrowUp: String' P @f MomentIconPack.swift '("share", "square.and.arrow.up")' P; then
  ok "DL59-1 导出图标钮在位（统一符号 + 无障碍标签，文字胶囊零残留）"
else
  bad "DL59-1 导出钮形态漂移（图标缺失或文字胶囊回潮）"
fi
# DL59-2 黑卡间距同源机制锁：终端卡经设置族内容框单点（settingsContentFrame）接入
# +安全区底距独立项在位；手抄间距字面（顶126/81 / 横 20 / 底合成一行式）零残留——定案报告 §二对照表）
# 。81 为顶距改判新值（用户 2026-11-28 裁定，fix_frame_top_inset_81.md），同入零残留防按新值手抄。
# 改判（2026-12-09 子页大屏批）：内容框单点带列形态参，终端卡走
# .terminal 列（宽列 cap），同源接入判据不变。
if census @e DL59SEG "$DL59SEG" 'settingsContentFrame(.terminal)' P '.padding(.bottom, duo.insets.bottom)' PF \
   'padding(.top, 126)' A 'padding(.top, 81)' A 'padding(.horizontal, 20)' A \
   '40 + geo.safeAreaInsets.bottom' A; then
  ok "DL59-2 黑卡间距同源（内容框单点 + 安全区底距，手抄字面零残留）"
else
  bad "DL59-2 黑卡间距同源缺失（单点未接入或手抄回潮）"
fi

echo "[60] 权限页呈现/交互调优（fix_permissions_uiux：图标列/行距/状态色分组/胶囊标示/整行命中/切换过渡——功能与状态口径零改动，PC44 组全数不破；fix_permissions_feedback63 追加：行注请求后才显/未请求文本去除/动作标示统一图标/文案缩短与已声明组归类，PU60-3 改判、PU60-6..8 新增）"
# PU60-1 图标列锁（分期二改判：图标认声明表
# 行 icon 字段，不再 PermKind.icon 映射）：表
# 内逐行符号齐全（行数派生、段内逐字核对；
# 符号选型口径见 fix_permissions_uiux §二），
# 旧映射 var icon 零残留为负对照。
PU60ICON=$(sed -n '/static let table: \[PermItem\]/,/^    \]/p' "$PERMF")
ha_permicon=$(grep -c 'PermItem(kind:' "$PERMF")
# （图标批沿革：符号改引单源 Icons.*，段内计数腿认 icon: Icons. 计数、抽查腿认 Icons 名+
# $ICONS 定义行逐值钉，锁值不变。）
if census @f "$PERMF" 'static let table: \[PermItem\]' =1 'var icon: String' =0 @e PU60ICON "$PU60ICON" 'icon: Icons\.' "=$ha_permicon" 'Icons.bellBadge' \
   PF 'Icons.photoOnRectangleAngled' PF 'Icons.photoBadgePlus' PF 'Icons.arrowTriangle2Circlepath' PF \
   'Icons.paperplane' PF @f "$ICONS" 'static let bellBadge = "bell.badge"' P \
   'static var photoOnRectangleAngled: String' P @f MomentIconPack.swift '("gallery", "photo.on.rectangle.angled")' P @f "$ICONS" \
   'static let photoBadgePlus = "photo.badge.plus"' P \
   'static let arrowTriangle2Circlepath = "arrow.triangle.2.circlepath"' P \
   'static let paperplane = "paperplane"' P && [ "$ha_permicon" -gt 1 ]; then
  ok "PU60-1 权限行图标列（声明表逐行符号映射齐全）"
else
  bad "PU60-1 图标列缺失或符号漂移"
fi
# PU60-2 状态色分组锁：可用态走成功令牌、受阻态（已拒绝/受限制）统一警告色、
# 成功/警告令牌在呈现层各恰一处（statusTint 单点）。
if census @f MomentPermissionsView.swift 'case .granted, .enabled, .available, .lanOK,' =1 'case .denied, .restricted, .disabled:' =1 \
   'return T.success' =1 'return T.warning' =1; then
  ok "PU60-2 状态色分组（可用=成功/受阻=警告/余次级，单点）"
else
  bad "PU60-2 状态色分组漂移"
fi
# PU60-3 动作标示统一图标化锁（fix_permis-sions_feedback63 改判旧胶囊口径）：文字胶囊pillLabel
# 零残留、f13 喂点随胶囊退役删除；标示收口 actionMark 单点（定义 1 + 调用 2：
# 改判（fix_permissions_page，用户 2026-11-在位」同行改判 = 0，棘轮同行改字净 0）；
# 改判（272 批 22:57）：自绘折线退役删除，动作标示认 RowChevron
# 小圆包裹单源（直径24弱底/次级色/光学偏移），定义在 $ICONS。
# 硬编清理 A 路：认双调用上下文集派生（请求标示/实况标示逐面在位）。
ha_actionmark=$(partA eq MomentPermissionsView.swift 'actionMark(label: Lang.t(' 'if item.showsRequest(status)')
if census @f MomentPermissionsView.swift 'pillLabel' =0 'private var f13' =0 'func actionMark' =1 'actionMark(label: Lang.t(' \
   "=$ha_actionmark" 'PermGuideGlyph' =0 'RowChevron(accessibilityLabel: label)' =1 \
   'glassControl(radius: Radius.pill)' =0 @f "$ICONS" 'struct RowChevron: View' =1 'PermGuideGlyph' =0 && [ "$ha_actionmark" -gt 0 ]; then
  ok "PU60-3 动作标示统一图标（文字胶囊零残留、RowChevron 小圆单源）"
else
  bad "PU60-3 动作标示形态漂移（文字胶囊/自绘折线回潮或小圆单源漂移）"
fi
# PU60-4 整行命中锁：行动作收口单点 + 整行钮（RowPressStyle radius 0）恰一，
# 胶囊不再自成嵌套钮。改判（2026-12-27 去互
# 链）：摘要跳转钮退役，Button { 裸形归零；
# 全文件钮恰一——整行 Button(action: act)，
# 新增嵌套钮/互链跳转即红。改判（CC368
# 描述保留）：退役的是 splitLineText 跳转
# 拼句，perm.split_line 纯文字描述保留恰
# 一；旧 'split_line'=0 子串过宽误伤语言键。
if census @f MomentPermissionsView.swift 'func rowAction' =1 'RowPressStyle(radius: 0)' =1 'Button(action: act)' =1 'Button {' \
   =0 'Button(action:' =1 'ui.showBridge' =0 'splitLineText' =0 'perm.split_line' =1; then
  ok "PU60-4 整行命中（动作行整行成钮、无嵌套钮）"
else
  bad "PU60-4 整行命中形态漂移"
fi
# PU60-5 行距与过渡锁：长文行距（行注一处，intro 2026-12-14 存废审计删除后由两处收敛）同式、状态切换 0.15 easeOut 一处、
# 图标字形封顶（min(f16, 24)）一处。
ha_glyphcap=$(python3 -c "print(open('MomentPermissionsView.swift').read().count('iconToken(.row,'))")
if census @f MomentPermissionsView.swift 'lineSpacing(f12' =1 'easeOut(duration: 0.15)' =1 'iconToken(.row,' "=$ha_glyphcap" 'min(f16, 24)' =0 && [ "$ha_glyphcap" -gt 0 ]; then
  ok "PU60-5 行距/切换过渡/字形封顶在位"
else
  bad "PU60-5 行距或过渡缺失"
fi
# PU60-6 无功能行注显示条件锁（分期二改判：
# 显示规则认声明表行 noteRule，不再
# noteIsNoFeature 集合+View 谓词）：无功能七
# 项 afterRequest 六项+本地网络 afterProbe
# 一项、功能说明 always 七项（Face ID 笔记
# 锁定用途注恒显、远程推送已声明归类恒显），
# 显示判定单点 PermItem.showsNote，View 只
# 认表行调用；旧集合/旧谓词零残留负对照。
if python3 - "$PERMF" <<'PYEOF'
import re, sys
perm = open(sys.argv[1], encoding="utf-8").read()
view = open("MomentPermissionsView.swift",
            encoding="utf-8").read()
rows = re.findall(
    r"PermItem\(kind: \.(\w+),.*?noteRule: \.(\w+),",
    perm, re.S)
rule = dict(rows)
exp = {
    "notifications": "always", "location": "always",
    "camera": "afterRequest",
    "photoRead": "afterRequest",
    "photoAdd": "afterRequest",
    "microphone": "afterRequest",
    "faceID": "always",
    "localNetwork": "afterProbe",
    "calendar": "afterRequest",
    "reminders": "afterRequest",
    "liveActivities": "always", "siri": "always",
    "background": "always", "pushEnv": "always",
}
ok = rule == exp \
    and perm.count("func showsNote(") == 1 \
    and "case .granted, .denied, .restricted," \
        in perm \
    and view.count("item.showsNote(status)") == 1 \
    and "func showsNote" not in view \
    and "noteIsNoFeature" not in view \
    and "var noteIsNoFeature" not in perm
# 负对照：任一行规则翻转（Face ID 改
# afterRequest/本地网络改 always）判据必假。
for kind, bad_rule in (("faceID", "afterRequest"),
                       ("localNetwork", "always"),
                       ("pushEnv", "afterRequest")):
    mut = dict(rule)
    mut[kind] = bad_rule
    if mut == exp:
        ok = False
sys.exit(0 if ok else 1)
PYEOF
then
  ok "PU60-6 无功能行注请求后才显（表行 noteRule 七项 + Face ID 用途注恒显 + 判定单点）"
else
  bad "PU60-6 行注显示条件漂移"
fi
# PU60-7 「未请求」文本去除锁（fix_permis-sions_feedback63 ②）：statusWord 段内状态词渲染被「未定 +
# 请求标示在位」门挡恰一处（272 批状态词抽单点、双列纵排与单列尾随共用）；状态词本体仍在
PU60TRAIL=$(sed -n '/private func statusWord/,/^    }/p' MomentPermissionsView.swift)
if census @e PU60TRAIL "$PU60TRAIL" 'if !(status == .notDetermined' PF '&& item.showsRequest(status)) {' PF \
   'Text(Lang.t(status.userWordKey))' PF; then
  ok "PU60-7 未请求文本去除（与请求标示并置时隐去、余状态不动）"
else
  bad "PU60-7 未请求去除门缺失或状态词本体受损"
fi
# PU60-8 文案缩短/归类改写锁（fix_permis-sions_feedback63 ③⑥）：中英四键新文案逐字在位、
# 旧长文特征片段五包零残留、远程推送注五语均已脱离无功能句（归类=声明+账号侧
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
    "perm.note_notifications": "长操作、队列与快捷指令自动化完成时提醒",
    "perm.note_location": "天气使用：显示所在城市的天气",
    "perm.note_live_activities":
        "长操作进度常驻显示",
    "perm.note_background":
        "系统调度中：热修复指令拉取与附件快照清理",
    "perm.note_push_env": "远程提醒需账号配套后才发送"},
  "en-US": {
    "perm.note_notifications":
        "Reminders when long tasks, queued commands and Shortcuts finish",
    "perm.note_location":
        "In use by Weather: your city's weather",
    "perm.note_live_activities":
        "Long-task progress stays visible",
    "perm.note_background":
        "System-scheduled: hot-fix fetch and "
        "attachment snapshot cleanup",
    "perm.note_push_env":
        "Remote reminders need an account setup before sending"},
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
    # 改判（2026-12-27）：旧长文片段只认 perm.*
    # 键值面——指南 guide.s4_body 合法含同片段
    # （双栏开关说明），全包扫描误红；perm 面
    # 回潮仍恰红。
    blob = "\n".join(str(v) for k, v
                      in packs[c].items()
                      if k.startswith("perm."))
    if any(fr in blob for fr in old_frag):
        sys.exit(1)
nofeat = {"暂无功能使用", "暫無功能使用",
          "No feature uses it yet",
          "まだ使う機能はありません",
          "아직 사용하는 기능이 없습니다"}
for c in codes:
    if packs[c]["perm.note_push_env"] in nofeat or packs[c]["perm.note_faceid"] in nofeat:
        sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "PU60-8 文案缩短 + 已声明组归类措辞（新文案在位、旧长文零残留）"
else
  bad "PU60-8 文案漂移（新文案缺失或旧长文回潮）"
fi

# PU60-9 权限项声明表骨架锁（分期二）：iOS
# PermItem.table 与 Web permissions.rs
# PERM_TABLE 同表同序逐字段对账（id/title/
# note/tone/group/probe/request/gate/
# noteRule/unused/consequence），Web 支持行
# 恰通知/定位（有浏览器真权限面）、余 12 项
# NoCounterpart 且 icon=None 不假行，设置页
# 渲染认 supported_rows 不硬编行键；iOS 视
# 图/设置行认表（分组解析/摘要计数单点），
# 旧 grantKinds/declaredKinds/unusedKinds
# 零残留。负对照：表序交换、支持集扩行、
# unused 翻转、文案键漂移、旧符号回潮任一
# 判据必假。
if python3 - "$PERMF" <<'PYEOF'
import copy, re, sys
perm = open(sys.argv[1], encoding="utf-8").read()
view = open("MomentPermissionsView.swift",
            encoding="utf-8").read()
root = open("MomentSettings.swift",
            encoding="utf-8").read()
web = open("../../web/src/permissions.rs",
           encoding="utf-8").read()
wset = open("../../web/src/settings.rs",
            encoding="utf-8").read()

def code(src):
    return "\n".join(
        ln for ln in src.split("\n")
        if not ln.lstrip().startswith("//"))

def snake(name):
    return re.sub(r"(?<!^)(?=[A-Z])", "_",
                  name).lower().replace(
                      "face_i_d", "face_id")

ios = []
for txt in re.findall(
        r"PermItem\(kind: .*?consequenceKey: "
        r'"[^"]+"\)', perm, re.S):
    g = lambda pat: re.search(pat, txt).group(1)
    ios.append({
        "id": g(r'id: "([^"]+)"'),
        "title": g(r'titleKey: "([^"]+)"'),
        "note": g(r'noteKey: "([^"]+)"'),
        "tone": g(r"tone: \.(\w+)"),
        "group": g(r"group: \.(\w+)"),
        "probe": snake(g(r"probe: \.(\w+)")),
        "request": snake(g(r"request: \.(\w+)")),
        "gate": g(r"gate: \.(\w+)"),
        "rule": g(r"noteRule: \.(\w+)"),
        "unused": g(r"unused: (\w+)") == "true",
        "cons": g(r'consequenceKey: "([^"]+)"'),
    })
webrows = []
for txt in re.findall(r"PermRow \{(.*?)\n    \},",
                      web, re.S):
    g = lambda pat: re.search(pat, txt).group(1)
    webrows.append({
        "id": g(r'id: "([^"]+)"'),
        "title": g(r'title_key: "([^"]+)"'),
        "note": g(r'note_key: "([^"]+)"'),
        "icon": g(r'icon: (Some\("[^"]+"\)|None)'),
        "tone": g(r"tone: Tone::(\w+)"),
        "group": g(r"group: Group::(\w+)"),
        "probe": g(r'probe: "([^"]+)"'),
        "request": g(r'request: "([^"]+)"'),
        "gate": g(r"gate: Gate::(\w+)"),
        "rule": g(r"note_rule: NoteRule::(\w+)"),
        "unused": g(r"unused: (\w+)") == "true",
        "cons": g(r'consequence_key: "([^"]+)"'),
        "support": g(r"support: Support::(\w+)"),
    })

def cap(name):
    return name[0].upper() + name[1:]

def parity(a, b):
    if len(a) != len(b) or not a:
        return False
    for x, y in zip(a, b):
        if not (x["id"] == y["id"]
                and x["title"] == y["title"]
                and x["note"] == y["note"]
                and cap(x["tone"]) == y["tone"]
                and cap(x["group"]) == y["group"]
                and x["probe"] == y["probe"]
                and x["request"] == y["request"]
                and cap(x["gate"]) == y["gate"]
                and cap(x["rule"]) == y["rule"]
                and x["unused"] == y["unused"]
                and x["cons"] == y["cons"]):
            return False
    supported = [r["id"] for r in b
                 if r["support"] == "Supported"]
    if supported != ["notifications", "location"]:
        return False
    for r in b:
        if (r["support"] == "Supported") \
                != r["icon"].startswith("Some"):
            return False
    return True

def wiring_ok(v, r, w):
    old = ("grantKinds", "declaredKinds",
           "unusedKinds")
    return all(o not in code(v) and o not in code(r)
               for o in old) \
        and "PermItem.items(in: .inUse" in v \
        and "PermItem.items(in: .request" in v \
        and "PermItem.declaredItems" in v \
        and "PermItem.summaryCounts(" in v \
        and "PermItem.summaryCounts(" in r \
        and "permissions::supported_rows()" in w \
        and '"perm.item_notifications"' not in w \
        and '"perm.item_location"' not in w

ok = parity(ios, webrows) \
    and wiring_ok(view, root, wset)
# 负对照：五类变异判据必假。
mut = copy.deepcopy(webrows)
mut[0], mut[1] = mut[1], mut[0]
ok = ok and not parity(ios, mut)
mut = copy.deepcopy(webrows)
mut[2]["support"] = "Supported"
mut[2]["icon"] = 'Some("camera")'
ok = ok and not parity(ios, mut)
mut = copy.deepcopy(ios)
mut[2]["unused"] = False
ok = ok and not parity(mut, webrows)
mut = copy.deepcopy(webrows)
mut[0]["title"] = "perm.item_location"
ok = ok and not parity(ios, mut)
ok = ok and not wiring_ok(
    view + "\nlet x = PermKind.grantKinds",
    root, wset)
sys.exit(0 if ok else 1)
PYEOF
then
  ok "PU60-9 权限声明表双端同表同序（Web 无对应物标注不假行、渲染认表、旧集合零残留）"
else
  bad "PU60-9 声明表双端漂移或渲染未认表"
fi

echo "[62] 实况按功能样式设计（impl_liveops_design：kind 图标/色单点 / phase 参与渲染 / 灵动岛成卡治长黑条 / 终态步名）"
# 定向选组（verify_ios_select）未 hoist 本变量时自含默认值，全量序下 [34] 已定义不覆盖。
LIVEWIDGET=${LIVEWIDGET:-MomentLiveOpsWidget.swift}
# LV62-1 样式单点：LiveOpStyle 恰一处；五 kind图标各恰一（映射本体）；五 kind 主题色以kindTint
# 分支在位。
if census @f MomentLiveOpsAttributes.swift 'enum LiveOpStyle' =1 'wrench.and.screwdriver.fill' =1 'case .scenario: return "checklist"' =1 \
   'square.and.arrow.up.fill' =1 'square.and.arrow.down.fill' =1 'antenna.radiowaves.left.and.right' =1 \
   'case .bridgeOp: return ops' P 'case .scenario: return diag' P 'case .export: return connector' P \
   'case .restore: return plugin' P 'case .bridge: return accentFg' P 'case .plugin: return create' P 'puzzlepiece.extension.fill' =1; then
  ok "LV62-1 kind 图标/主题色单点（五 kind 全映射）"
else
  bad "LV62-1 kind 样式单点缺失或映射漂移"
fi
# LV62-2 phase 参与渲染：三阶段覆盖图标各恰一、symbol/tint 双函数以 (kind, phase)
# 入参在位（终态/等待态覆盖 kind 本体的单点）。
if census @f MomentLiveOpsAttributes.swift 'checkmark.circle.fill' =1 'exclamationmark.circle.fill' =1 'pause.circle.fill' \
   =1 'static func symbol(kind: LiveOpKind,' P 'static func tint(kind: LiveOpKind,' P; then
  ok "LV62-2 phase 渲染分支在位（done/failed/waiting 覆盖）"
else
  bad "LV62-2 phase 渲染分支缺失"
fi
# LV62-3 紧凑/最小历史样式（2027-01-02 用户裁定用回之前样式）：
# compactLeading 环（18）中心 kind 图标无字、compactTrailing 恒计数
# liveOpsCount、minimal 环（22）独占；负对照标题步名零绑定。
RING62=$(awk '/private struct LiveOpRing/,/^}/' "$LIVEWIDGET")
CLEAD62=$(awk '/} compactLeading: {/,/} compactTrailing: {/' "$LIVEWIDGET")
CTRAIL62=$(awk '/} compactTrailing: {/,/} minimal: {/' "$LIVEWIDGET")
MIN62=$(awk '/} minimal: {/,/keylineTint/' "$LIVEWIDGET")
ha_symbol=$(grep -cF 'resolvedSymbol(' "$LIVEWIDGET" || true)
PROG62=$(awk '/private struct LiveOpProgressLine/,/private struct LiveOpProgressMark/' "$LIVEWIDGET")
ha_circle=$(( $(cntAVF 'Circle()' "$RING62") + $(cntAVF 'Circle()' "$PROG62") ))
if census @f "$LIVEWIDGET" 'Circle()' "=$ha_circle" 'resolvedSymbol(' "=$ha_symbol" \
   @t RING62 "$RING62" '.trim(from: 0, to: fraction)' PF 'Double(done) / Double(total)' PF \
   'phase == .done' PF 'resolvedSymbol(' P \
   '.inset(by: ringLine / 2)' =2 'lineWidth: 2.5' =0 \
   @t CLEAD62 "$CLEAD62" 'LiveOpProgressMark(' P 'size: 18' PF \
   'Text(' =0 'a.opTitle' =0 's.stepLabel' =0 \
   @t CTRAIL62 "$CTRAIL62" 'Text(liveOpsCount(s))' PF \
   'a.opTitle' =0 's.stepLabel' =0 'EmptyView()' =0 \
   @t MIN62 "$MIN62" 'LiveOpProgressMark(' P 'size: 22' PF 'Text(' =0 \
   && [ "$ha_symbol" -gt 1 ] && [ "$ha_circle" -gt 1 ]; then
  ok "LV62-3 紧凑只环+计数、最小环独占（无字恒满）"
else
  bad "LV62-3 minimal/compact 态形态漂移"
fi
# LV62-4 终态步名接线：导出/导入 defer 与场景 finish 的 end 步名走
# liveops.done/failed本地化键（机器词 export/import/finalCode直传已退役）；桥操作 end
# 保留工具名作步名
# 硬编清理 A 路：三键配对恒等 + 场景双面分解派生。
ha_liveops=$(cntAF 'liveops.done' "$LIBALL")
ha_uitestfailed=$(( $(cntAF 'step: Lang.t("liveops.failed"))' "$UITESTALL") + $(cntAE '^ +: Lang\.t\("liveops\.failed"\)\)' "$UITESTALL") ))
if census @+ =0 'step: "export"' @f "$SRC" @f "$LIBALL" @. @+ =0 'step: "import"' @f "$SRC" @f "$LIBALL" @. \
   && census @f "$LIBALL" 'liveops.done' "=$ha_liveops" 'liveops.failed' "=$ha_liveops" 'liveops.running' "=$ha_liveops" @f "$UITESTALL"  'liveops.done' =1 'liveops.failed' "=$ha_uitestfailed" 'step: finalCode)' =0 'step: job.code)' =0 && [ "$ha_liveops" -gt 1 ] && [ "$ha_uitestfailed" -gt 1 ]; then
  ok "LV62-4 终态步名本地化接线（导出/导入/场景）"
else
  bad "LV62-4 终态步名接线漂移"
fi
# LV62-5 展开四区历史样式（2027-01-02 用户裁定用回）：leading 无框
# 徽章 kind 图标、center 标题+步名、trailing 计数或阶段图标、bottom
# 百分比+ETA+进度线；锁屏多层徽章+标题行+步名 ETA+进度。
# 改判血统（2027-01-02 LV62-8）：center/锁屏标题认动态帧 title
# （失败归因），opTitle 只作回落；详情指纹短记退役不再渲染。
LEAD62=$(awk '/DynamicIslandExpandedRegion\(\.leading\)/,/DynamicIslandExpandedRegion\(\.center\)/' "$LIVEWIDGET")
CENTER62=$(awk '/DynamicIslandExpandedRegion\(\.center\)/,/DynamicIslandExpandedRegion\(\.trailing\)/' "$LIVEWIDGET")
TRAIL62=$(awk '/DynamicIslandExpandedRegion\(\.trailing\)/,/DynamicIslandExpandedRegion\(\.bottom\)/' "$LIVEWIDGET")
BOTTOM62=$(awk '/DynamicIslandExpandedRegion\(\.bottom\)/,/} compactLeading: {/' "$LIVEWIDGET")
if census @f "$LIVEWIDGET" 'DynamicIslandExpandedRegion(' =4 \
   'activityBackgroundTint' P 'keylineTint' P \
   'struct LiveOpBadge' P 'icon: icon,' P \
   @t LEAD62 "$LEAD62" 'LiveOpBadge(' P 'Text(a.opTitle)' =0 \
   @t CENTER62 "$CENTER62" 's.title.isEmpty' PF 'Text(s.stepLabel)' PF \
   @t TRAIL62 "$TRAIL62" 'Text("\(s.done)/\(total)")' PF 'resolvedSymbol(' P \
   @t BOTTOM62 "$BOTTOM62" 's.done * 100 / total' PF 's.etaLabel' PF 'LiveOpProgressLine(' P; then
  ok "LV62-5 灵动岛展开四区历史样式 + 锁屏多层在位"
else
  bad "LV62-5 展开成卡形态缺失"
fi

# LV62-6 动态适配运行插件图标（2027-01-02 用户裁定）：图标/分类色入
# ContentState 动态帧，start/update/send/end 同认会话现值，图标变化
# 不节流；插件宿主单点派生 liveOps>manifest>kind 回落，begin 与
# progress/心跳同传；岛/锁屏/展开认帧 icon 优先、属性定格次之。
# 负对照：帧字段或任一传参点缺失即红（静态属性定格冒充动态）。
if census @f MomentLiveOpsAttributes.swift 'var icon: String = ""' P 'var tint: String = ""' P \
   @f MomentLiveOps.swift 'iconFlip' P 'icon: s.icon, tint: s.tint' P \
   @f MomentBridgePluginHost.swift 'let liveIcon' P 'icon: liveIcon, tint: liveTint' P \
   @f MomentContinuedProcessing.swift 'face=bg kind=' P \
   @f "$LIVEWIDGET" 's.icon.isEmpty ? a.opIcon : s.icon' P 'icon: icon,' P; then
  ok "LV62-6 运行插件图标动态帧适配（切换即换、缺省回落 kind）"
else
  bad "LV62-6 动态图标帧接线缺失"
fi

# LV62-7 桥路径样式适配（2027-01-02 真机展开岛 app 图标+已失败白勾）：
# 工具族 icon/tint 单点派生、BG 先登记自有后起、start/refresh 同传帧；
# 终态成败账单源，待命收口/清退副题同认不翻成功。负对照：任一缺失即红。
if census @f MomentLiveOps.swift 'static func toolStyle(' P \
   'face=' P 'noted = true' P \
   @f MomentContinuedProcessing.swift 'bridgeLastSuccess' P \
   'coreOk && bridgeLastSuccess' P \
   'lastSuccess' P; then
  ok "LV62-7 桥触发样式适配（工具图标帧+登记序+终态成败同账）"
else
  bad "LV62-7 桥触发样式适配接线缺失"
fi

# LV62-8 锁屏/紧凑四点根治（2027-01-02 323 真机照片）：①指纹短记
# 退役——bridgeLiveDetail 全仓零、appex 零渲染 opDetail，锁屏右侧
# 认计数；②失败标题归因——调度 firstFailedLabel 单源、ended 传
# 工具名、动态标题帧 title 入 ContentState 且锁屏/展开同认；
# ③④单面呈现（2027-01-02 真机双卡改判）：持续/桥任务
# 单认 BG 系统面，Continued/LiveOps 桥路零自有 start、
# updateTitle 恒写（hasActive 门控零残留），Progress
# 执行账恒写（四面 completedUnitCount）；终态
# success 填满再回执（core 只成功填满+finish/bind 填满），
# 失败不填满。紧凑态认自有环+计数非空（LV62-3 同锁）。
# 负对照：Progress 被门控/失败填满/任一回退即红。
if census @+ =0 'bridgeLiveDetail' @f "$LIBALL" @. \
   @f "$LIVEWIDGET" 'Text(a.opDetail)' =0 's.title.isEmpty' P \
   @f MomentLiveActivity.swift 'firstFailedLabel' P \
   @f MomentLiveOps.swift 'firstFailedLabel' P 'title: presentTitle' P \
   'title: s.title' P \
   @f MomentBridgeTools.swift 'label: name' P \
   @f MomentContinuedProcessing.swift \
   'MomentLiveOps.shared.hasActive' =0 'MomentLiveOps.shared.start' =0 \
   'if success { done = total }' P \
   'prog?.completedUnitCount = Int64(d)' =2 \
   'finished && success' P \
   'prog?.completedUnitCount = Int64(progTotal)' P \
   'task.progress.completedUnitCount' P \
   'liveId == nil' =0 'liveId != nil' =0; then
  ok "LV62-8 锁屏去哈希+失败标题归因+长面BG/Progress恒写/成功填满"
else
  bad "LV62-8 锁屏/紧凑四点接线缺失或回退"
fi

# LV62-9 混合分档（2027-01-02 用户裁定）：LiveFace 单源
# 按 kind 定面（bridge/scenario=own，plugin/bridgeOp/
# export/restore=bg）；桥突发首拍按长操作集定面不中途
# 切换，own 起自有卡+宽限、bg 不起自有；noteBridgeTask
# own 只记快照不登记 BG 会话；长操作 begin 认自有面在
# 位守卫防双卡；备份三处认 Continued begin 零自有 start。
# 负对照：任一分流点回退（短任务登记 BG/长任务起自有/
# 备份回自有）即红。
if census @f MomentContinuedProcessing.swift 'enum LiveFace' P \
   'case .bridge, .scenario: return .own' P \
   'case .plugin, .bridgeOp, .export, .restore:' P \
   'face: LiveFace = .bg' P 'face == .bg' P \
   'MomentLiveOps.shared.start' =0 \
   @f MomentLiveOps.swift 'bridgeFace' P \
   'BridgeDispatcher.liveLongOpTools' P \
   'face: bridgeFace' P 'beginBackgroundTask' P \
   @f MomentBridgeTools.swift 'bridgeLiveActive' P \
   @f MomentLibraryBackup.swift \
   'MomentContinuedProcessing.shared.begin' =3 \
   'MomentLiveOps.shared.start' =0; then
  ok "LV62-9 混合分档短自有长BG/首拍定面/单面"
else
  bad "LV62-9 混合分档分流缺失或回退"
fi

echo "[63] 全面审计批 4 编辑器遗留（fix_audit_batch4_editor.md：B-04/SL-16 校验/B-01/F-13/B-06/M-10/M-09/F-16/B-03）"
# EB63-1 URL 抑制逐字移植（B-04/m-03）：up-dateSlash 段内含剥前导集 + 大小写不敏感三前缀判；
# 旧口径两判（前字 : 或 / 抑制、所在词词首 hasPrefix）段内零残留。
# 改判血统（fix/long-url-typing）：抑制面扩裸域名路径（domainPath）+ 半截
# scheme/www 拍，与 Web isUrlSlashToken 同口径；行为锁 probe_long_url_typing。
EB63SEG_US=$(awk '/func updateSlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if census @e EB63SEG_US "$EB63SEG_US" 'leadChars' P 'tokLow.hasPrefix("http://")' P \
   'tokLow.hasPrefix("https://")' P 'tokLow.hasPrefix("www.")' P 'domainPath' P \
   'tokLow.hasSuffix("https:/")' P 'chars\[ts - 1\] == ":"' A 'word.hasPrefix' \
   A; then
  ok "EB63-1 斜杠 URL 抑制与 Web 逐字同面（剥前导 + 大小写不敏感 + 裸域名路径）"
else
  bad "EB63-1 URL 抑制判定面漂移"
fi
# EB63-2 链接提交校验面（SL-16）：applyLink段内为解析 + scheme 白名单 + host 非空；
# 旧前缀判段内零残留。改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，
# 相关腿改指 $EMODEL（锁内容不变）。
EB63SEG_AL=$(awk '/func applyLink/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if census @e EB63SEG_AL "$EB63SEG_AL" 'URL(string: trimmed)' P 'scheme == "http" || scheme == "https"' P \
   'trimmed.hasPrefix("http://")' A; then
  ok "EB63-2 链接校验为解析 + 协议白名单（Web submit_slash_link 同面）"
else
  bad "EB63-2 链接校验面漂移"
fi
# EB63-3 公式块转换保内容（B-01）：mathBlock case 段内含空支（旧三行逐字产出）与非空支（围栏夹原
# runs）；无条件整体替换式赋值消失（段内 b.runs = 赋值恰 2 = 两支各一）。R51）：取段与判据随 forge
# 整替改判——forgeMd
EB63SEG_MB=$(awk '/func forgeMd/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if census @e EB63SEG_MB "$EB63SEG_MB" 'case "codeBlock", "mathBlock":' P \
   'for l in lines { wrap("", l.runs) }' PF 'forged.append' P 'b.runs = ' =1; then
  ok "EB63-3 公式块 forge 围栏保正文（双态改判）"
else
  bad "EB63-3 公式块 forge 保内容形态漂移"
fi
# EB63-4 链接表单延迟剥离（F-13）：applyIn-lineSlash 段内 link 记账行号 < 首个 remove-RunRange
# 行号（打开不剥）；快照含 token 长；applyLink 段内提交剥除 + 同式换算在位；
EB63SEG_AIS=$(awk '/func applyInlineSlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
EB63_LN_LINK=$(echo "$EB63SEG_AIS" | grep -n 'if act == "link"' | head -1 | cut -d: -f1)
EB63_LN_RM=$(echo "$EB63SEG_AIS" | grep -n 'removeRunRange' | head -1 | cut -d: -f1)
EB63SEG_AS=$(awk '/func executeSlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if census @e EB63SEG_AIS "$EB63SEG_AIS" 'linkTokenLen = slashTokenLen' P @e EB63SEG_AL "$EB63SEG_AL" \
   'removeRunRange(b, start: linkTokenStart' P 'adjustedSel(linkSelStart,' P @e EB63SEG_AS "$EB63SEG_AS" \
   'if act != "link" { scheduleSave() }' P @f "$EMODELALL" 'var linkTokenLen = 0' P \
   && [ -n "$EB63_LN_LINK" ] && [ -n "$EB63_LN_RM" ] && [ "$EB63_LN_LINK" -lt "$EB63_LN_RM" ]; then
  ok "EB63-4 链接打开不剥不压不落盘、提交才剥（取消零丢字）"
else
  bad "EB63-4 链接延迟剥离链漂移"
fi
# EB63-5 sheet 前清斜杠态（B-06/m-05）：三sheet 呈现真值各有一枚 onChange 清面板态（计数 3）；
# I1 改判：清法经 invalidateSlashSession 单点（token文本与 linkForm 会话不动）。
# 硬编清理 A 路：认三 sheet 集派生（逐 sheet onChange 在位）。
ha_sheet=$(( $(cntAF '.onChange(of: ui.showPhotoPicker)' "$EVIEWALL") + $(cntAF '.onChange(of: ui.showFilePicker)' "$EVIEWALL") + $(cntAF '.onChange(of: editor.showReplacePicker)' "$EVIEWALL") ))
if census @f "$EVIEWALL" 'reason: "sheet")' "=$ha_sheet" '.onChange(of: ui.showPhotoPicker)' P \
   '.onChange(of: ui.showFilePicker)' P '.onChange(of: editor.showReplacePicker)' P && [ "$ha_sheet" -gt 1 ]; then
  ok "EB63-5 三 sheet 唤起前清斜杠面板态（幽灵面板根治）"
else
  bad "EB63-5 sheet 前清斜杠态漏斗漂移"
fi
# EB63-6 拾起取消清菜单（M-10）：clearDrag-State 单点定义在位（两菜单守卫清）；行侧调用恰
# 2（onCancel + onDisappear）；commit-Drag 段不经此路（原地松手留菜单定案）。
# 改判（第五合流，任务34）：取消路改经 dragCancelCore 回落核心（核心内两支同清
# clearDragState、菜单同清），行侧直清只剩 onDisappear 恰 1 + dragCancelCore 调用恰 1；
# EVIEWALL 内 clearDragState(for: block.id) 总数恰 3（卸载 1 + 核心两支），判据不变。
EB63SEG_CD=$(awk '/func commitDrag/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
# 调用计数沿革：拆分 B13 后行侧两调用随BlockRow 迁 MomentEditorView.swift，计数改指
# $EVIEW（定义腿留 $SRC EditorModel）。改指沿革：拆分 B14 后本锁段面随 EditorModel 迁
# MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
# 硬编清理 A 路：认卸载/核心双支分解派生。
ha_cleardrag=$(( $(cntAF 'editor.clearDragState(for: block.id)' "$EVIEWALL") + $(cntAE '^[[:space:]]+clearDragState\(for: block\.id\)$' "$EVIEWALL") ))
if census @f "$EMODELALL" 'func clearDragState(for id: String)' P @f "$EVIEWALL" \
   'editor.clearDragState(for: block.id)' =1 'editor.dragCancelCore(block: block,' =1 \
   'func dragCancelCore' P 'clearDragState(for: block.id)' "=$ha_cleardrag" \
   @e EB63SEG_CD "$EB63SEG_CD" 'clearDragState' A && [ "$ha_cleardrag" -gt 1 ]; then
  ok "EB63-6 拖拽取消/卸载单点复位含拾起菜单（落位路不经）"
else
  bad "EB63-6 拖拽复位单点漂移"
fi
# EB63-7 flow 不钳（M-09）：commitDrag 落点钳制与 dragShift 栏界门同源同式——
# 两段均含twoPaneIndependent 条件（flow 下两门皆开）。沿革（P-08，impl_cross_column_drag_XC218-6/7
# 另锁，判据本体不变。
EB63SEG_DS=$(awk '/var dragShift/ {f=1} f {print} f && /^    }$/ {exit}' "$EVIEWALL")
if census @e EB63SEG_CD "$EB63SEG_CD" 'columnsActive, twoPaneIndependent,' P @e EB63SEG_DS "$EB63SEG_DS" \
   'editor.twoPaneIndependent,' P; then
  ok "EB63-7 拖拽钳制仅 independent（落点/让位两门同源）"
else
  bad "EB63-7 flow 钳制门漂移"
fi
# EB63-8 拖拽维护 layout 锚（F-16）：commit-Drag 段内含重排前分界数快照（normalize-Boundary）+
# 同数切分重写 + Diag 打点。改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，
# 相关腿改指 $EMODEL（锁内容不变）。
if census @e EB63SEG_CD "$EB63SEG_CD" 'Self.normalizeBoundary(blocks: blocks,' P \
   '"left": Array(ids\[..<ab\])' P 'drag anchor maintained' P; then
  ok "EB63-8 拖拽重排同数维护 independent 锚名单"
else
  bad "EB63-8 拖拽锚维护漂移"
fi
# EB63-9 面板锚改光标行（B-03）：行锚字段 +updateSlash 绑定写入 + 调用方同矩形传参 +slashLayer
# 锚优先（行底 +10）与异块回退门（slashAnchorBlockId == blk?.id）全在位。
EB63SEG_SL=$(awk '/var slashLayer/ {f=1} f {print} f && /^    }$/ {exit}' "$EVIEWALL")
if census @f "$EMODELALL" 'var slashAnchorBlockId: String?' P @e EB63SEG_US "$EB63SEG_US" \
   'notePanelAnchor(blockId: block.id,' P @f "$ETEXTALL" 'caretLineTop: caretLineTop,' P @e EB63SEG_SL \
   "$EB63SEG_SL" 'editor.slashAnchorBlockId == blk?.id' P 'anchorRect!.maxY + 10' P \
   ': top + bh + 10' P; then
  ok "EB63-9 斜杠面板纵向锚 = 光标行（缺失/异块回退块底）"
else
  bad "EB63-9 面板光标行锚漂移"
fi

echo "[64] 媒体解码管线收口（审计批 3；普查面 MD64-1/-3/-4/-5 已迁 [231] 前置静态段，本组只余 MD64-2 宿主实跑、归 TREE 类）"
# MD64-2 帧时长裁定表驱动：MomentImageLoad.swift 纯核心（MediaFrameTiming）以宿主swiftc 编译运行——
# 候选序（GIF 双位/APNG位/WebP 位）+ 零负跳过 + 下限钳 + 缺省回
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
check(MediaDecodePolicy.blockMaxPixel == MediaDecodePolicy.coverMaxPixel,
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
# MD64-1 管线单点：MediaDecode 本体（解码/共享缓存/帧时长取数）+ ImageIO 缩略图降采样路 +
# 三字典（GIF/APNG/WebP）取数在位；旧decodeImage 零残留（与 SVG42-1 分工：彼锁
if census @f "$MDECALL" 'enum MediaDecode' P 'static func image(for key' P 'NSCache<NSString, UIImage>' P \
   'CGImageSourceCreateThumbnailAtIndex' P 'kCGImagePropertyAPNGDictionary' P \
   'kCGImagePropertyWebPDictionary' P @f "$SRC" 'decodeImage(' =0F; then
  ok "MD64-1 解码管线单点（缓存 + 降采样 + 三字典帧时长、旧路零残留）"
else
  bad "MD64-1 解码管线漂移"
fi
# MD64-3 块内动图承载（AUD-D-01）：AnimImage-View 定义恰 1、五面消费恰 5（ItemImageView瓦/封面共用、
# 图块、MD 图、图文卡两面）；块内媒体面 Image(uiImage: 代码残留恰 2 =1→2（判据意图不变：
# 媒体解码面仍走
# 硬编清理 A 路：认动图五面/头像双面派生。
ha_anim=$(( $(partA eq MomentAttachmentBlocks.swift 'AnimImageView(' 'private func rowImageFace' 'private var imageArea') + $(partA eqf - 'AnimImageView(' MomentMdSingleHostPieces.swift) + $(partA eq MomentImageViews.swift 'AnimImageView(' 'struct ItemImageView' 'struct ImageBlockView') ))
ha_uiimage=$(partA eq MomentHomeAvatar.swift 'Image(uiImage:' 'struct AvatarView' 'struct ProfileAvatarFace')
if census @+ "=$ha_anim" 'AnimImageView(' @f "$SRC" @f "$BVIEWSALL" @f "$MDVIEWSALL" @f "$IMGVALL" @. \
   && census @f "$MDECALL" 'struct AnimImageView' =1 @f "$HOMEALL" 'Image(uiImage:' "=${ha_uiimage}F" && [ "$ha_anim" -gt 1 ] && [ "$ha_uiimage" -gt 1 ]; then
  ok "MD64-3 动图承载五面统一（AnimImageView 定义 1 + 消费 5）"
else
  bad "MD64-3 动图承载漂移（AnimImageView=$(grep -c 'AnimImageView(' "$SRC") Image(uiImage:=$(grep -cF 'Image(uiImage:' "$HOMEALL")）"
fi
# MD64-4 降采样接线（AUD-E-04/D-06）：块内四视图的 load 调用全带 blockMaxPixel 桶恰 10（Item 3 +
# 图块 3 + MD 1 + 图文 3）；load双入口默认参数在位（图片页不传 = 全尺寸
# 硬编清理 A 路：认桶调用面集派生（面桶三面/双入口/块桶七面逐面在位）。
ha_facepx=$(partA eq MomentImageViews.swift 'maxPixel: faceMaxPixel' '.onAppear {' '.onChange(of: fileId)' '.onChange(of: urlString)')
ha_nilpx=$(partA eq MomentImageLoader.swift 'maxPixel: CGFloat? = nil' 'func load(block:' 'func load(fileId:')
ha_blockpx=$(( $(partA eq MomentAttachmentBlocks.swift 'maxPixel: MediaDecode.blockMaxPixel' 'struct ImgTextBlockView' 'onChange(of: block.fileId)' 'onChange(of: block.imageURL)') + $(partA eqf - 'maxPixel: MediaDecode.blockMaxPixel' MomentMdSingleHostPieces.swift) + $(partA eq MomentImageViews.swift 'maxPixel: MediaDecode.blockMaxPixel' 'struct ImageBlockView' 'onChange(of: block.fileId)' 'onChange(of: block.imageURL)') ))
if census @f "$IMGVALL" 'maxPixel: faceMaxPixel' "=$ha_facepx" @f "$MDECALL" 'maxPixel: CGFloat? = nil' "=$ha_nilpx" @+ "=$ha_blockpx" \
   'maxPixel: MediaDecode.blockMaxPixel' @f "$SRC" @f "$BVIEWSALL" @f "$MDVIEWSALL" @f "$IMGVALL" @. && [ "$ha_facepx" -gt 1 ] && [ "$ha_nilpx" -gt 1 ] && [ "$ha_blockpx" -gt 1 ]; then
  ok "MD64-4 降采样接线（块内 10 调用点带桶：块桶字面 7 + 面派生 3 + 双入口默认 nil）"
else
  bad "MD64-4 降采样接线漂移（带桶=$(grep -c 'maxPixel: MediaDecode.blockMaxPixel' "$SRC") 面派生=$(grep -c 'maxPixel: faceMaxPixel' "$IMGVALL") 默认=$(grep -c 'maxPixel: CGFloat? = nil' "$MDECALL")）"
fi
# MD64-5 视频自然比例 + 失败态（AUD-D-04）：holder 比例/失败双状态 + 轨道回填与失败观察两方法 +
# 失败面符号 + 播放失败行 + 临时名扩展名派生（恒名 .mov 字面零残留）。图标批沿革：
# 失败面符号改引单源 Icons
if census @+ =0F 'video-\(fid).mov' @f "$SRC" @f "$VIDEO" @. \
   && census @f "$VIDEO" '@Published var aspect' P '@Published var failed' P 'private func resolveAspect' P  'private func watchItem' P 'Icons.videoBadgeExclamationmark' P 'VIDEO play failed' P  'preferredFilenameExtension' P @f "$ICONS"  'static let videoBadgeExclamationmark = "video.badge.exclamationmark"' P; then
  ok "MD64-5 视频自然比例 + 失败态 + 临时名派生在位"
else
  bad "MD64-5 视频形态漂移"
fi

# [65] 审计批 6 首页细项（fix_audit_batch6_home）
echo "[65] 审计批 6 首页细项（AUD-A-01/04/05/06/07）"
# HM65-1 封面 URL 白名单单点（AUD-A-01；Phase 3
# A1 改判：白名单单源迁 core safe_image_url，原生
# cover 段 image/gallery 两支过 FFI safeImageUrl、
# imgTextCard 支无 URL 路，合流并 census 机制）。段界：coverPair 定义
# 至 attachment 支。
CV65=$(awk '/static func coverPair\(/,/case "attachment":/' "$HOMEALL")
ITC65=$(echo "$CV65" | awk '/case "imgTextCard", "imageTextRow":/,/case "gallery":/')
# 硬编清理 A 路：认 image/gallery 双支派生。
ha_safeurl=$(printf '%s' "$CV65" | partA eq - 'safeImageUrl(url:' 'case "image":' 'case "gallery":')
if census @e CV65 "$CV65" 'safeImageUrl(url:' "=${ha_safeurl}F" 'safeCoverURL' A @e ITC65 "$ITC65" 'url' A && [ "$ha_safeurl" -gt 1 ]; then
  ok "HM65-1 封面白名单单点（image/gallery 过检、图文卡无 URL 路）"
else
  bad "HM65-1 封面 URL 口径漂移（AUD-A-01）"
fi
# HM65-2 页眉命中阈值（AUD-A-04）：< 1 恰两处（头像/搜索胶囊）、< 0.5 零处（死区口径回潮即红）；
# Sanitizer 门带由 F30-21 锚 30。
# 硬编清理 A 路：认头像/搜索胶囊双面派生。
# 改判血统（2026-12-31 命令位汇合）：home 位插件命令胶囊入页眉
# 同阈值第三面（BridgePluginHomeCommandsView），面集三面派生。
ha_hit=$(partA eq "$HHDR" 'allowsHitTesting(compactP < 1)' '命中阈值对齐 Web' 'BridgePluginHomeCommandsView()' 'searchCapsule')
if census @f "$HHDR" 'allowsHitTesting(compactP < 1)' "=${ha_hit}F" 'allowsHitTesting(compactP < 0.5)' =0F && [ "$ha_hit" -gt 1 ]; then
  ok "HM65-2 页眉命中阈值 p<1 三面、死区阈值零回潮（改读 \$HHDR，fix_home_scroll_perf）"
else
  bad "HM65-2 页眉命中阈值漂移（AUD-A-04）"
fi
# HM65-3 网格组头大写（AUD-A-05）：组头段（至LazyVGrid）含 .textCase(.uppercase)。
GH65=$(awk '/Text\(group.title\)/,/LazyVGrid/' "$HOMEALL")
if census @e GH65 "$GH65" '.textCase(.uppercase)' PF; then
  ok "HM65-3 网格组头大写呈现 在位"
else
  bad "HM65-3 网格组头缺大写呈现（AUD-A-05）"
fi
# HM65-4 改判（2026-12-22 网格不折叠）：图文方卡无折叠药丸/收起钮。段界至squareTags。
SI65=$(awk '/private func squareImageCard/,/private func squareTags/' "$HOMEALL")
if census @e SI65 "$SI65" 'squareFoldPill' AF 'Button(Lang.t("list.collapse"))' AF 'list.expand_n' AF; then
  ok "HM65-4 图文方卡无折叠药丸（网格不折叠）"
else
  bad "HM65-4 图文方卡折叠残留"
fi
# HM65-5 列表动作辞焦（AUD-A-07；有序配对版，补丁债偿还批三改判，audit_patch_debt
# C-8 同型）：旧式以两段内 resignSearch()计数锁基数（沿革 4→2：
# 注册单点化后行同体内每次辞焦的后继动作序列逐名恒等——左滑delete]；缺一、添一、
# 换序皆红（负对照见repay_patch_debt_3.md）。两段改指新家、序列判据逐名恒等不变。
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
            elif "onLock()" in nxt or \
                    "swipeLockToggle" in nxt:
                out.append("lock")
            else:
                out.append(f"?@{i + 1}")
    return out
sw = seq_in(mlines,
            find_in(mlines, "struct MultiListRowTail"),
            find_in(mlines, "struct MultiGridCardTail"),
            "onResignSearch()")
cm = seq_in(lines,
            find_in(lines, "private func squareCard"),
            find_in(lines, "var newCardRow"),  # 272批G改判同 F30-2：squareCard 段尾认 newCardRow
            "resignSearch()")
bad = []
# 改判（2026-12-27 锁定批三）：左滑/网格菜单
# 各增锁定钮辞焦，序列逐名恒等扩 lock。
if sw != ["delete", "pin", "lock"]:
    bad.append(f"swipe seq {sw} != [delete, pin, lock]")
if cm != ["pin", "delete", "lock"]:
    bad.append(f"menu seq {cm} != [pin, delete, lock]")
for x in bad:
    print("HM65-5:", x)
sys.exit(1 if bad else 0)
PYEOF
)
HM65CODE=$?
[ -n "$HM65OUT" ] && echo "$HM65OUT" | sed 's/^/  /'
if [ "$HM65CODE" = 0 ]; then
  ok "HM65-5 左滑/网格菜单六动作辞焦有序配对在位（含锁定）"
else
  bad "HM65-5 列表动作辞焦缺失（AUD-A-07）"
fi
# [66] 卡片防误触机制统一收口（impl_card_guard_unify：codeBlock/embedCard 接入 cardMenuTypes + 结构守卫）
echo "[66] 卡片防误触机制统一（impl_card_guard_unify.md：成员集单点 + 合并守卫 + 选中描边同点消费）"
# CG66-1 成员集：cardMenuTypes 恰 11 型且含 codeBlock/embedCard。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
CM66=$(awk '/static let cardMenuTypes/,/\]/' "$EMODELALL")
if census @e CM66 "$CM66" '"codeBlock"' PF '"embedCard"' PF \
   && [ "$(echo "$CM66" | grep -o '"[a-zA-Z-]*"' | sort -u | wc -l | tr -d ' ')" = 11 ]; then
  ok "CG66-1 卡片机制成员集 11 型（基线 9 + codeBlock/embedCard）"
else
  bad "CG66-1 成员集漂移（应恰 11 型含 codeBlock/embedCard）"
fi
# CG66-2 非接入型不被误伤：纯文本流五型不在成员集内。
if census @e CM66 "$CM66" '"(paragraph|heading|todo|quote|callout)"' AE; then
  ok "CG66-2 文本流五型（段落/标题/待办/引用/提示）不在成员集"
else
  bad "CG66-2 文本流块型误入成员集（合并模型被剥夺）"
fi
# CG66-3 editCardTypes 恒 5 型且不含新成员（新成员菜单只出删除）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
EC66=$(awk '/static let editCardTypes/,/\]/' "$EMODELALL")
if census @e EC66 "$EC66" '"(codeBlock|embedCard)"' AE \
   && [ "$(echo "$EC66" | grep -o '"[a-zA-Z-]*"' | sort -u | wc -l | tr -d ' ')" = 5 ]; then
  ok "CG66-3 editCardTypes 恒 5 型、新成员无编辑项（删除单项菜单）"
else
  bad "CG66-3 editCardTypes 漂移（新成员应只出删除此块）"
fi
# CG66-4 分类单点：isStructuralAtomic 定义式恒为!isText || cardMenuTypes 成员判定，全文件
# cardMenuTypes.contains 恰一处消费（本谓词单点）。沿革：拆分 B12 后 isStructuralAtomic 定义随
# BlockState 迁 MomentLibrary.swift，两
if census @+ =1F 'cardMenuTypes.contains' @f "$SRC" @f "$LIBALL" @f "$EVIEWALL" @. \
   && census @f "$LIBALL" 'var isStructuralAtomic: Bool' P  '!isText || EditorModel.cardMenuTypes.contains(type)' P; then
  ok "CG66-4 结构原子分类单点（isStructuralAtomic）+ 成员集恰一处消费"
else
  bad "CG66-4 分类单点漂移（定义式/消费点数不符）"
fi
# CG66-5 退格守卫：mergeBlockBackward 段含自身守卫支 + prev 分类 + 专属 Diag。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
MB66=$(awk '/func mergeBlockBackward/,/func mergeBlockForward/' "$EMODELALL")
if census @e MB66 "$MB66" 'if b.isStructuralAtomic {' PF 'prev.isText && !prev.isStructuralAtomic' PF \
   'EDIT merge backspace guarded self' PF; then
  ok "CG66-5 段首退格双向守卫（自身不并出 / 成员前驱落选中支）"
else
  bad "CG66-5 段首退格守卫缺件（mergeBlockBackward）"
fi
# CG66-6 前删守卫：mergeBlockForward 段含自身守卫支 + next 分类 + 专属 Diag。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
MF66=$(awk '/func mergeBlockForward/,/func mergeForwardFromKey/' "$EMODELALL")
if census @e MF66 "$MF66" 'if b.isStructuralAtomic {' PF 'next.isText && !next.isStructuralAtomic' PF \
   'EDIT merge fwd guarded self' PF; then
  ok "CG66-6 块末前向删除双向守卫（自身不吸收 / 成员后继落选中支）"
else
  bad "CG66-6 前向删除守卫缺件（mergeBlockForward）"
fi
# CG66-7 列表镜像：首项退格边界支与末项前删一支同点分类（226 删除边界改判）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
LB66=$(awk '/func mergeListItemBackward/,/func mergeListItemForward/' "$EMODELALL")
LF66=$(awk '/func mergeListItemForward/,/func clearDragState/' "$EMODELALL")
if census @e LB66 "$LB66" '!blocks[li - 1].isStructuralAtomic' PF 'prev.isStructuralAtomic' PF @e \
   LF66 "$LF66" 'next.isText && !next.isStructuralAtomic' PF; then
  ok "CG66-7 列表项合并镜像三支同点分类（代码块邻接不被项合并溶解）"
else
  bad "CG66-7 列表镜像守卫缺件"
fi
# CG66-8 选中描边：F-08 描边段走 isStructuralAtomic、旧 !block.isText 直判清零于该段。取段沿革：
# 拆分 B13 后描边段随 BlockRow 迁MomentEditorView.swift，OL66 改指 $EVIEW。
OL66=$(awk '/原子块选中态描边/,/lineWidth: 2/' "$EVIEWALL")
if census @e OL66 "$OL66" 'block.isStructuralAtomic' PF '!block.isText' AF; then
  ok "CG66-8 选中描边与守卫同点（代码块被选中同显描边）"
else
  bad "CG66-8 选中描边分类漂移"
fi
echo "[67] 桥场景库 M3b 写景四景（plan_bridge_m3.md §2.2，定案 impl_bridge_m3b_scenarios.md）"
# B67-1 注册与现形：四景步表分发全在位；快照恢复景随工具批真接线——wiringMissing 标记清零、可用性
# arm_required 现形 + run 受理武装拒绝两点齐全（wiring 通用机制保留在位
if census @f "$BSCENALL" 'case "delete_restore_roundtrip"' P 'case "drag_semantic_reorder"' P \
   'case "snapshot_restore_drill"' P 'wiringMissing: true' A \
   'return "arm_required"' P 'code: "arm_required"' P 'case "create_transition"' A; then
  ok "B67-1 M3b 三景注册（线 BU2 移除 create_transition 量测景；三景分发 + 快照景 arm 武装门现形/拒绝）"
else
  bad "B67-1 M3b 注册形态漂移"
fi
# B67-2 夹具链：建篇同路（create + 登记集）与收尾清理链（softRemove + commitPending Deletion +
# 注销登记 + SCENARIO 打点）在位；journal fixture.ids 由 ctx 在 persist 同步。
if census @f "$BSCENALL" 'UITestFixture.register' P 'SCENARIO fixture create' P 'SCENARIO fixture cleanup' P \
   'softRemove' P 'commitPendingDeletion' P 'run.fixtureIds = ctx.fixtureIds' P; then
  ok "B67-2 夹具建篇/登记/收尾清理链 + journal 同步在位"
else
  bad "B67-2 夹具链缺失"
fi
# B67-3 删除恢复景：软删/恢复/永删内部同路 +恢复前置（feat_recycle_bin 改判：旧「最近待删比对」
# 守卫随任意篇恢复落地改判为登记在册前置断言；pendingDeletion?.id 在位腿
if census @f "$BSCENALL" 'BridgeWriteTools.softDelete' P 'BridgeWriteTools.restoreDeleted' P \
   'BridgeWriteTools.deletePermanent' P 'pendingDeletion?.id' P 'key: "includePermanent"' P; then
  ok "B67-3 删除恢复景（内部同路/恢复前置/永删段参数）"
else
  bad "B67-3 删除恢复景形态漂移"
fi
# B67-4 重排景：移块内部同路 + 导航通道重开/关闭在位（块序证据走库镜像 id/type 序）。
if census @f "$BSCENALL" 'BridgeWriteTools.moveBlock' P 'BridgeEditorTools.open' P 'requestClose' P; then
  ok "B67-4 重排景（移块 + 导航重开腿）"
else
  bad "B67-4 重排景形态漂移"
fi
# B67-5 settle 解析单源（线 BU2 移除 create_transition 量测景后：解析器本体 + 量测工具
# metrics_create_settle 出货为面，场景护栏/degraded 口径随景退役）。
if census @f "$BSCENALL" 'enum BridgeCreateSettleParser' P 'metrics_create_settle' P 'id: "create_transition"' A; then
  ok "B67-5 settle 解析单源（解析器本体 + 量测工具出货）"
else
  bad "B67-5 settle 解析单源漂移"
fi
# B67-6 高危声明：整场两段的景恰十条（删除恢复 + 快照恢复 drill + 待删窗恢复回归景
# +已删态行恢复回归景 + M3c 运维三景 + 连删压测景 + 附件回收景 + 回收页全环景；分发
# 硬编清理 A 路：认高危景登记集派生（逐景 id 在位计数）。
ha_highrisk=0
_bscen=$(cat "$BSCENALL"); for s in delete_restore_roundtrip multiselect_delete delete_burst_roundtrip recycle_bin_roundtrip attachment_gc_roundtrip snapshot_restore_drill snapshot_pending_window_restore snapshot_deleted_rows_restore safe_mode_drill ops_command_drill cache_clear_drill; do case "$_bscen" in *"id: \"$s\""*) ha_highrisk=$((ha_highrisk + 1));; esac; done
if census @f "$BSCENALL" 'containsHighRisk: true' "=$ha_highrisk" && [ "$ha_highrisk" -gt 1 ]; then
  ok "B67-6 高危声明恰十一景（线 BU2 移除 home_scroll_perf 后 12→11；场级两段从严口径）"
else
  bad "B67-6 高危声明漂移（=$(grep -c 'containsHighRisk: true' "$BSCENALL")）"
fi
# B67-7 快照恢复景步表（工具批真接线，定案impl_bridge_backup_restore.md）：步表函数在位 +
# 自取快照走 takeSnapshot 强制新取（非会话复用）+ 恢复走 BridgeBackupTools 内部同
if census @f "$BSCENALL" 'snapshotRestoreDrillSteps' P 'takeSnapshot(' P 'BridgeBackupTools' P \
   'key: "armRestore"' P '"restoreGuard"' P; then
  ok "B67-7 快照恢复景步表（自取快照/内部同路恢复/武装参数/守卫）"
else
  bad "B67-7 快照恢复景步表缺失"
fi

echo "[68] 自检覆盖 U2/U3/U5（矩阵 plan_selftest_coverage.md §6.1/§6.2/§6.4，定案 impl_selftest_u2u3u5.md）"
# U68-1 U2 地基：BlockState face 通道五字段 +三处回报点（行槽同值 / image 子视图 −1 /gallery 子视图
# −1）。沿革：拆分 B12 后五字段定义随 BlockState
# 硬编清理 A 路：下限认子视图回报面集派生。
# 改判血统（2026-12-29）：image/gallery 分支面 GeometryReader 整替
# RowFaceGeometryFeed 单写点（半径哨兵 −1 入尺寸快照），两分支各挂
# 一次；锁认修饰器挂载数 ≥2 + 写点在位（详锁 [419]）。
ha_faceradius=$(grep -c 'RowFaceGeometryFeed(' MomentEditorBlockRow.swift)
if census @f "$LIBALL" 'var faceMinX' P 'var faceRadius: CGFloat = -2' P @f "$EVIEWALL" \
   'block.faceMinX = block.frameMinX' P 'block.faceRadius = -1' P && [ "$ha_faceradius" -ge 2 ]; then
  ok "U68-1 face 通道（字段 + 行槽/图/gallery 三回报点）"
else
  bad "U68-1 face 通道缺件"
fi
# U68-2 U2 斜杠 cap 通道：slashPanelMaxH 同点回写 + 注册面两键。沿革：拆分 B13
# 后回写点与注册面两键随EditorView 迁 MomentEditorView.swift，三
if census @f "$EVIEWALL" 'slashPanelMaxH' P '"panelH"' P '"panelMaxH"' P; then
  ok "U68-2 slashPanelMaxH 回写 + panelH/panelMaxH 两键"
else
  bad "U68-2 斜杠 cap 通道缺件"
fi
# U68-3 U2 探针六件：ids 齐全 + 落定两读 +surface_missing 码 + U1 壳文案清零。
if census @f "$UITESTALL" '"card_alignment", "lift_gaps",' P '"radius_derivation", "home_geometry",' P \
   'code: "surface_missing"' P 'enum UITestProbes' P 'probes are registered in U1' A; then
  ok "U68-3 探针六件落地（UITestProbes + 壳替换）"
else
  bad "U68-3 探针落地不全或 U1 壳残留"
fi
# U68-4 U3 单点化：DragPress 四入口抽取为方法 + 锚点/行面共用接线 + editor.blockRow 面。沿革：拆分
# B13 后四入口与行面注册随BlockRow 迁 MomentEditorView.swift，五腿
if census @f "$EVIEWALL" 'func dragPickup()' P 'func dragMove(_ dy: CGFloat)' P 'func dragDrop()' P \
   'func dragCancel()' P 'id: "editor.blockRow"' P; then
  ok "U68-4 拖拽四入口单点化 + 行面接线"
else
  bad "U68-4 拖拽单点化缺件"
fi
# U68-5 U3 场景与证据上限：场景注册 + grades recognizer 恒 unknown 字面 + restore 步③ +drag_trace
# 收集单一来源与工具出货四方。
if census @f "$UITESTALL" 'name: "drag_pickup_statemachine"' P 'g["recognizer"] =' P \
   '"unknown (by construction)"' P '驱动拾起态复位（U3 补实' P @f "$BSCENALL" 'BridgeDragTraceParser' P 'func collect(' P @f \
   "$BTOOLSALL" 'metrics_drag_trace' P @f "$RELAY" 'metrics_drag_trace' P; then
  ok "U68-5 U3 场景/证据上限/restore③/工具出货"
else
  bad "U68-5 U3 落地缺件"
fi
# U68-6 U5 注册面十件：首页两面 + 设置六面 +桥面 + 图片页面 + RowFrameStore 存储盒。沿革：拆分 B3
# 后 image.view 注册随ImagePageView 迁 MomentImagePage.swift，
if census @f "$HOMEALL" 'id: "home.view"' P 'id: "home.row"' P 'final class RowFrameStore' P @f "$SETALL" \
   'id: "settings.view"' P @f "$DIAGVIEW" 'id: "settings.diag",' P @f "$IPAGE" \
   'id: "image.view"' P @f "$BSET" 'id: "settings.bridge"' P; then
  ok "U68-6 U5 注册面（home/settings/bridge/image）"
else
  bad "U68-6 U5 注册面缺件"
fi
# U68-7 U5 场景五件注册 + home_geometry 探针在 ids 内（P4 与 P1–P5 同表）。
if census @f "$UITESTALL" 'name: "home_search_cycle"' P 'name: "home_surface_roundtrip"' P \
   'name: "home_list_actions"' P 'name: "image_page_open"' P 'name: "settings_surface_roundtrip"' P; then
  ok "U68-7 U5 场景五件注册齐全"
else
  bad "U68-7 U5 场景注册缺件"
fi
# U68-8 行盒高单点口径（fix_drag_pickup_quote_face 定案）：BlockState.height 行盒恰一写。
# 改判血统（2026-12-29）：旧 GeometryReader onAppear/onChange 双写整替
# 尺寸路快照单写点（RowGeometryFeed.writeSize，同值守卫），宿主行同路。
ha_blockh=$(cntAF 'block.height = snap.size.height' "$EVIEWALL")
if census @f "$EVIEWALL" 'block.height =' "=$ha_blockh" 'block.height = snap.size.height' P 'block.height = h }' A @f \
   "$LIBALL" 'var contentH: CGFloat = 0' P @f "$ETEXTALL" 'async { block.contentH = h }' P @f "$SRC" \
   'block.height = h }' A @f "$UITESTALL" '- block.height) <= 0.5' P && [ "$ha_blockh" -eq 1 ]; then
  ok "U68-8 height 行盒单点（尺寸路一写/contentH 分流/景对读口径）"
else
  bad "U68-8 height 双喂回潮或行盒单点漂移"
fi


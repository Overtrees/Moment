# iOS Liquid Glass 未显形排查与修复（2026-12-10）

状态：证据 · 已修复待合入，分支 fix/ios-liquid-glass；卡块冻结未触；真机终判未报。
> 结论状态：现行

用户真机实报「iOS 上没看到 glass 效果」。任务 37 已接 `glassEffect`，本线定因与修复。

## 定因（分档证据）

- 代码层：控件面（`glassControl`，约 28 处）与浮层面板（`overlayCard`）26+ 走
  `Color.clear.glassEffect(.regular, in: shape)`；内容卡面保 Web parity 合成栈
  （ultraThinMaterial + 罩层，透出 16% 定案），不走系统玻璃。
- 产物层：1.0.1 ipa 二进制 `LC_BUILD_VERSION sdk=27.2.0`，非旧 SDK 兼容外观；
  Info.plist 无 `UIDesignRequiresCompatibility`。降级守卫未误关。
- 模拟器实景（Revyl iPhone 18 Pro Max / iOS 27.0，main 97d5bb87 云构建）：
  胶囊/面板半透磨砂、底下文字透出模糊，但无折射/镜面感，读作描边白丸——
  与用户感知一致。截图 `~/workspace/your_files/liquid-glass/`。
- 机理：`.regular` 静置玻璃在平色底上本就弱；其上再叠 0.5pt 描边
  （GlassCard/OverlayCard 无条件 overlay stroke），边缘高光被描边压平，
  整体读作普通白胶囊。

## 修复

- 控件面改 `.regular.interactive()`：镜面高光 + 按压形变（系统按钮玻璃口径）。
- 26+ 系统玻璃分支去描边（GlassCard 控件面、OverlayCard 浮层）；
  旧系统合成栈描边保留。
- 分支判定单点 `GlassFace.usesSystemGlass(control:)`（MomentTokens 内，
  文件恰 1000 行体量锁内）。
- 启动 Diag 决策行 `GLASS branch=system|composite os=… reduceTransparency=0|1`：
  真机可判读分支与「降低透明度」辅助功能降级（开启时系统玻璃近实色，
  非代码误关）；锚已登 DiagCoverage app 模块。
- 静态锁 GL80-5（interactive + 去描边 + 分支单点 + Diag，负对照旧静置形清零）；
  GL80-1 判据随改判注血统。

## 验证

- GL80-1..5 静态锁全绿（verify_ios 整档余红为 worktree 无 ipa 产物与存量项，
  本线新红 B16/SK89/DC181 已对齐消除，待合流全量复核）。
- verify_docs 全绿。
- 修复版模拟器截图未取得：Revyl 免费额度触顶（构建被拒），合流/额度恢复后补。

## 未验 / 待裁

- 真机终判归用户：装新版后看胶囊/工具栏镜面高光与按压形变；
  若仍无，查 Diag `GLASS` 行与系统「降低透明度/透明度滑杆」设置。
- 内容卡面是否也上系统玻璃（破 Web parity 16% 定案）待用户裁定，本线未动。
- 卡块冻结未碰。

## 二报根治（2026-12-10 真机 1.0.2 仍无 glass）
- 定因：系统玻璃挂在 background 的 Color.clear 层且外层 clipShape 裁切，
  镜面边/折射/阴影被裁，平色底上读作白丸；内容卡面仍 parity 合成栈。
- 修复：GlassCard 26+ 直挂 content.glassEffect（控件 interactive/内容
  regular）不裁切；usesSystemGlass 全脸 26+（破 parity，用户两报即裁定）；
  GlassCompositeFace 同口径。Diag GLASS 行不变（branch/reduceTransparency）。
- 锁 GL80-1/5 改判直挂形+负对照旧 control 门清零。

## 三报纠正（2026-12-10 用户：首页卡面为何玻璃/恐龙下半露出）
- 定因：二报误扩全脸——usesSystemGlass 去 control 门，内容卡面
  （glassCard）也上系统玻璃，破 parity 定案；控件玻璃直挂去
  clipShape 后，头像恐龙底边越圆底 0.052D 的构图裁切随之丢失，
  下半露出圆外。
- 修复：usesSystemGlass 恢复仅控件面；内容面回 parity 合成栈
  （Material+罩层+描边+圆角裁切）；控件面保留直挂 interactive
  显形。头像内容本体加 clipShape(Circle())，裁切归内容不归玻璃层。
- 锁 GL80-5/SK89 改判仅控件+负对照内容 .regular 清零；
  F30-24 增圆裁切在位。

## 四报纠正：卡片标签 chip 恢复 parity（2026-12-10 15:40）
- 用户纠正：卡片的 /标签也要恢复（不是上玻璃）。
- 定因：标签 chip 三落点（方卡两枚+行卡一枚）走 glassControl，
  26+ 随控件上系统玻璃，与卡面 parity 口径分叉。
- 修复：glassTag 单点（control 罩层合成+描边、systemGlass:false），
  GlassCard/GlassCompositeFace 增 systemGlass 门；控件玻璃不变。
- 锁 GL80-6（glassTag 三落点+HomeGrid 负对照 glassControl pill 清零）。

## 五报根治：真机顶栏控件实心白（2026-12-11，分支 fix/ios-glass-realdevice）

用户真机照片（横屏首页）：头像圆/搜索胶囊实心白、无透光折射镜面边。

### 定因（分档证据）

- 产物层（1.0.6 ipa 实测）：`LC_BUILD_VERSION platform=ios minos=17.0 sdk=27.2`；
  Info.plist 无 `UIDesignRequiresCompatibility`，MinimumOSVersion 17.0；
  `glassEffect` 符号在包（GlassCard Content/Color 特化）；`usesSystemGlass`
  指令字解码为 `__isOSVersionAtLeast(26,0,0)`，守卫逻辑无误。构建分叉排除。
- 像素层：真机照片背景 (218,228,240) 与模拟器背景 (218,227,240) 逐值一致，
  但真机搜索胶囊内 (242,246,249) 与卡面内同 RGB；模拟器搜索胶囊
  (233,241,254) 蓝透、与卡面异色。结论：真机未呈现系统玻璃面——走的是
  合成回退栈（或系统玻璃被降低透明度压实），非截图压缩/背景差异；
  既有模拟器「边缘高光可见」判读只证系统分支，不证真机分支。
- 代码层：回退栈复用控件罩层 0.60（透出 16% 定案本为 parity 口径），
  ultraThinMaterial + 白罩 60% 在浅蓝底上必然读作与卡面同色实心白；
  且无镜面边/投影。浮层 OverlayCard 仍是旧 background Color.clear +
  clipShape 裁切机制（控件面已整替、浮层漏替）。pill 形玻璃形为
  RoundedRectangle(cornerRadius: 999) 形路径越界。
- 顶栏逐项走面：首页头像（MomentHomeAvatar:159）/搜索触发与键盘胶囊
  （MomentHomeHeader:275/340）/编辑返回（MomentEditorHeader:232）/标题
  胶囊（:738）/完成胶囊（MomentEditorHeaderCapsule:128）/键盘文本与选中
  工具栏（MomentEditorMenus:850/884）/三指横幅（MomentDrag:773）全走
  glassControl 单点，无一漏挂；卡面 glassCard、蓝标签 glassTag 恒 parity。

### 修复（机制整替，判定单点不变）

- 控件回退档：`glassControlFallbackTint` 0.10/0.18（透出约 36%/23%），
  仅 `control && systemGlass` 面消费；镜面渐变边（白 0.95→0.25→黑 0.10，
  1pt）+ 投影 0.14/12/4。内容卡面/标签 chip 罩层值与描边零改动。
- 系统分支 pill 形改 Capsule 本体，其余连续圆角。
- OverlayCard 26+ 直挂 content.glassEffect 不裁切，旧系统合成栈保留。
- Diag 决策行增 `reason=ok|osBelow26|reduceTransparency` + 全 OS 版本：
  降低透明度开启时系统玻璃近实色属用户设置、代码不可越过，靠本行判读。
- 锁 GL80-7（回退显形 + 负对照 Color.clear.glassEffect 清零）；GL80-1
  三元判据随回退档改判注血统。MomentTokens 恰 1000 行。

### 验证 / 未验

- GL80-1..7 静态锁全绿；Actions 严格 27.2 模拟器截图见本线收口报告
  （系统分支蓝透判读；回退分支模拟器 27.2 不可达，靠静态锁 + 透出账）。
- 真机终判归用户：若 Diag `GLASS reason=reduceTransparency`，须关系统
  降低透明度才见玻璃；`reason=osBelow26` 则看回退档透光/镜面边。

## 六报真根因：可用性判定阈值桩（2026-12-11 续查，取代五报定因）

用户确认真机 iOS 27.2.1、降低透明度关，并提供真机日志：四次启动
`GLASS branch=composite os=27.2 reduceTransparency=0`，且
`SYS27 bridge registered ai=os<26`。五报「回退显形」只是症状层，
真根因在判定层：

- 反汇编 1.0.6 产物：`usesSystemGlass` 传参 (26,0,0) 正确，经
  `_stdlib_isOSVersionAtLeast` 转调 `__isPlatformVersionAtLeast(2,26,0,0)`
  （2=dyld 平台 id iOS）；该符号在产物内**本地定义**，函数体即
  `rust/apps/ios/src/stub.c` 旧阈值桩 `return major <= 17 ? 1 : 0`。
  Linux 交叉链无 libclang_rt，链接期以部署目标阈值冒充判定，
  遮蔽系统真实现——一切 `#available(iOS 26)` 在真机恒假，
  与系统版本无关。模拟器走 Xcode 原生链、真判定，故蓝透显形；
  两产物差异不在渲染、不在 pill 形、不在浅底。
- 同族受影响面普查（全仓 `#available` 消费点恰 7 处，全部 iOS 26）：
  MomentTokens 玻璃三处（:643/:692/:719）+ OverlayCard（:925）、
  MomentIOS27 Foundation Models 三守卫（:328/:338/:393，日志
  ai=os<26 佐证）。Spotlight/App Intents 无 26 守卫、不受影响
  （日志 spotlight index 正常佐证）。
- 根治（Linux 链内，不依赖 Mac 云机构建）：stub.c 整替为
  compiler-rt `os_version_check.c` 同语义真实现——转调 libSystem
  `_availability_version_check`（iOS 13+，部署目标 17 恒在位），
  版本打包 (major&0xffff)<<16|(minor&0xff)<<8|(patch&0xff)。
  主二进制与 widget appex 共用同一 stub.o，一处修复全覆盖。
  运行时 OS 版本直读判定不采用：那只绕过玻璃一处，余 6 处仍假。
- 产物层验证：新 stub.o 以 build-app2 同口径编译
  （-target arm64-apple-ios17.0、SDK 27.2）并链接 arm64 iOS
  Mach-O 成功；`__availability_version_check` 为 weak undefined、
  lib ordinal 指向 libSystem.B.dylib；反汇编 stub 打包版本并
  转调真符号，阈值比较清零。锁 GL80-8（真实现 + 阈值桩负对照）。
- 五报回退显形/Capsule 形/浮层直挂保留：回退档服务 iOS<26
  真旧系统，Capsule 为 pill 正形。真机 `branch=system` 与
  `ai=` 非 os<26 归用户终判；合流出包后 Diag 一行可判。

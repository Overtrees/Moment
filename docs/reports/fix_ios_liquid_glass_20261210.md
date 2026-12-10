# iOS Liquid Glass 未显形排查与修复（2026-12-10）

状态：证据 · 已修复待合入，分支 fix/ios-liquid-glass；卡块冻结未触；真机终判未报。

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

# Assets.car 更优方案穷举（2026-12-15，用户：保障清晰同时视觉无损）

> 状态：证据（2026-12-15）
> 结论状态：现行

> 文档元信息：状态· 适用端· 最近核对 2026-12-15
> 定位：Assets.car 5.66MB 的逐项构成与候选实测账；更新触发：图标源/accord/actool 口径变化。

## 构成账（accord inspect 实测，13 renditions）

- 源图层 3 张（foreground GA8 44,864 / background-light 152,695 /
background-dark 984 B，celm compression=11）：合计约 0.20MB。
iOS 26+ 实时玻璃渲染只消费这层。
- 预渲染 fallback 6 张（Any 1,272,800 / Dark 883,258 /
Tintable 564,938 B，celm v3 compression=4 即 LZFSE 预乘 BGRA），
iPhone idiom=1 与 iPad idiom=2 **逐字节重复**：合计 5.44MB。
仅 iOS <26（无图层栈渲染）消费；1024 档在设备上最大实际
显示约 180px（60pt@3x），其余为系统缩放源。
- LaunchBackground colorset 2 条：可忽略。
- 熵源：预渲染带渲染器 ±1/通道独立噪声（accord 源码
adds_render_noise，Xcode 26.0.1 无、26.1+/27 有），高频 MAD
0.123 vs 扁平合成图 0.069；源层降档/量化不降预渲染熵
（L512+scale2 SSIM1024 0.99905 但 car 5.55MB，几乎不动）。

## 候选实测表

| 候选 | car 体积 | 清晰/视觉 | 三外观 | iPad | 低版本 | 判定 |
|---|---|---|---|---|---|---|
| 现行双 idiom | 5,663,560 | 基准 | ✓ | ✓ | ✓ | — |
| MDT 26/27 | 5,663,560 | 同 | ✓ | ✓ | — | 无效，accord 不按 MDT 删 fallback |
| specular/shadow/glass 关 | 5,663,560 | 同 | ✓ | ✓ | ✓ | 无效，预渲染不认组 FX 开关；且 icon.json 禁改 |
| 图层 512+scale2 | 5,552,344 | SSIM1024≥0.99905 | ✓ | ✓ | ✓ | 收益 2%，不值改图层 |
| fill 渐变替背景层 | 4,760,552 | SSIM any 0.915 | ✓ | ✓ | ✓ | 非无损+禁改 json，否 |
| 背景量化 64 色 | 4,959,480 | SSIM any 0.973 | ✓ | ✓ | ✓ | 非无损，否 |
| **iphone-only（删 idiom2 重复）** | **2,941,208** | **保留档像素全等** | ✓ | 待验回落 | ✓ | **无损候选，iPad 回落须模拟器实证** |
| x26 关 fallback | 218,648 | 26+ 图层实时渲染全等 | ✓ | ✓ | ✗ 无图标面 | 低版本有损，待裁 |
| appiconset 中值去噪母版 | 1,185,064 | SSIM180≥0.99962，maxdiff≤7 | ✓ | ✓ | ✓ | 失实时玻璃（系统上釉），形态待裁 |
| appiconset 中值+iphone-only | 601,864 | 同上 | ✓ | 待验 | ✓ | 同上 |
| 关 fallback+中值 legacy 同名合并 | **1,385,224**（patched accord 实测） | 26+ 全等/旧版 SSIM180≥0.99962 | ✓ | ✓ | ✓ | **最优形态；须 patch accord 一行（见下）** |
| 同上+iphone-only | **802,040** | 同上 | ✓ | 待验回落 | ✓ | iPad 回落实证后最优 |
| JPEG 母版 appiconset | 外部实证约 0.44MB | PSNR 48–50dB | ✓ | ✓ | ✓ | accord 拒 JPEG，真 actool 原样存；失实时玻璃 |

## 关键机制事实

- accord 是 clean-room actool 复刻（dine-accord v2.4.0），
compiler.rs 明注：Xcode 26.1 起同名.appiconset 被忽略——
「关 fallback+同名 legacy appiconset」配方在现行 Xcode 已死，
accord 忠实复刻（实测合并只剩 218,648，legacy 被吞）。
异名 legacy 可入 car（combo-alt 1,385,336）但旧系统按
CFBundleIconName=AppIcon 查 facet，异名查不到。
- JPEG/JXL 母版 accord 均拒（Jpeg is not supported /
extension not recognized）；真 actool 存 JPEG 原样（外部实证
car 5.10MB→0.44MB，iOS 26.6 主屏对扁平图上釉、失实时玻璃）。
- 中值去噪（MedianFilter 3）恰去渲染噪声：母版 PNG
784→203KB（any），car 编码后三外观双 idiom 1.185MB；
SSIM1024 0.9957（噪声本身被移除，非细节损失）、
SSIM180（实际显示档）≥0.99962、maxdiff≤7。
- 散落 PNG 并存会遮蔽 car（verify [8] 锁），不走。

## 推荐（待裁定/待实证，未落码）

1. 先行无损项：iphone-only 删 idiom2 重复（−2.72MB），
前置 iPad/Duo 模拟器主屏图标回落实证（idiom1 1024 档
被 iPad 消费且清晰）。
2. 最优项：patch accord 一行（disable fallback 时不跳过同名
appiconset，复刻 Xcode 26.0 行为）+ 中值 legacy 母版入
icon-src，文档序 xcassets 在前使 AppIcon facet=Part245 图层栈胜出、legacy renditions Part220 同 Identifier=6849 并存，car 实测 1,385,224 B（−4.28MB），26+ 实时玻璃零变化、
旧版视觉无损。代价：工具链 patch 须入仓留档/可复现（accord 现为 ~/ios-native 外部二进制、源码不在仓），
car 形态须模拟器（27.2 三外观）+真机终判，旧版无设备
只能靠 facet/rendition 结构账。
3. 若不接受工具链 patch：appiconset 中值母版整替（1.185MB）
或维持 iphone-only（2.94MB）。

## 落码账（2026-12-15，用户裁定「合并+iphone-only」）

- patched accord 入仓：`rust/apps/ios/tools/accord/`
  （一行 patch + build_accord.sh + 版本账 README；上游
  MiloLug/dine-accord v2.4.0 @405ddf99，二进制不入仓，
  本机实建 sha256 83de5b2a… 与实验构建逐字同值，已装
  ~/ios-native/bin/accord；未 patch 旧件留 .unpatched.bak）。
- legacy 母版入 icon-src：`Assets.xcassets/AppIcon.
  appiconset/{any,dark,tintable}.png`（202,529/123,530/
  86,161 B），`icon-src/gen_legacy_icon.py` 可复现生成
  （基线预渲染 extract→MedianFilter(3)→门），实测
  SSIM180 any 0.999965/dark 0.999994/tintable 0.999996
  （门 ≥0.99962）、maxdiff 7/6/7（门 ≤7），--check 复验过。
- 构建：10-tail.sh 改合并形态（xcassets 文档序在前、
  --xcode-version 26、fallback NO、iphone-only）。
- 本地实测 car **802,040 B**（与穷举值逐字同），inspect
  账：9 renditions，facet AppIcon Part245 Identifier=6849、
  legacy Part220×3（any/dark Appearance1/tintable
  Appearance10）Idiom=1、Idiom=2 零、图层 Part181×3、
  LaunchBackground Color×2。负对照：未 patch accord 同
  命令 218,648 B、Part220=0。截图与 inspect 账存
  ~/workspace/your_files/car-merged/（仓外交付面）。
- 锁：verify [8] 合并形态锁（facet/legacy 三外观/idiom
  账/≤900,000B）+ SLIM-8..10（参数/文档序/iphone-only
  负对照/patch 入仓）。
- 未验：iPad 回落模拟器实证（归主线 audit；模拟器链真
  actool 无 patch 语义，须注入生产 car 验）、旧系统真机
  图标面（无设备，靠结构账）、三外观真机终判。

# icon-src — Assets.car 编译输入（真源）

> **文档元信息**：状态【现行】· 适用端【iOS】· 最近核对 2026-12-07
> 定位：图标与开屏静态帧的唯一真源说明：Assets.car 编译输入与现行编译路径。
> 事实源：图标真源与编译路径以本文为准；更新触发：图标源或编译流程变化时。


本目录是 iOS 图标与开屏底色的**唯一真源**。现行出包路径
是本地编译：`build-app2.d/10-tail.sh` 以 accord（Linux 版
actool，`~/ios-native/bin/accord`）把 `moment.icon`（复制
改名 `AppIcon.icon`）与 `Assets.xcassets`（LaunchBackground
colorset，浅 #2379DC / 深 #1F1F21）编译成 `Assets.car` 直接
装进 .app；accord 缺失时不中断构建，但 verify [8] 会红、
出包门拦下。改图标或底色后更新本目录、重新出包即可，
不再需要 CI 回填。

- `moment.icon/` — Icon Composer 源包（原壳素材，用户提供）。
icon.json 内含 light/dark/tinted 三种 appearance 的图层透明度特化，
**原样保真编译，禁止改图层/改 json**。
注意：actool/accord 以.icon 包的**文件名 stem** 作为图标在
catalog 内的名字，本 app 的 CFBundleIconName 是 `AppIcon`，
所以构建会先把它复制改名为 `AppIcon.icon` 再编译（包内
内容一字不动）。
- `Assets.xcassets/` — LaunchBackground colorset，UILaunchScreen
的 UIColorName 指向它（10-tail.sh 写 Info.plist）。
- `splash-layers/` — 开屏分层 PNG 与 bounds.json（原壳素材）。
- `composite_launch.py` — 把分层 PNG 按 bounds 合成为全屏静态帧：
`python3 composite_launch.py` → `LaunchBackground-light.png` /
`LaunchBackground-dark.png`（1179×2556）。
- `LaunchBackground-*.png` — 上述合成成品（已提交）。

备选路径（非现行出包口径）：`.github/workflows/build-assets-car.yml`
（macos-26 + Xcode 26，手动触发）仍可在 CI 上编译 Assets.car，
且其输入比本地路径多一份 LaunchBackground imageset（取上
述两张静态帧 PNG）；产物以 base64 分片回填 `../assets-car/`，
但该目录现不在树内、本地构建也不消费回填分片。两条路径的
imageset 有无差异如需统一，另行裁定，不在本文擅自改口径。

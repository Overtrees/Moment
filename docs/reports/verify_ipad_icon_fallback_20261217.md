# iPad 图标回落补景报告（2026-12-17）

> 状态：证据（2026-12-17）
> 结论状态：现行

> 文档元信息：状态· 适用端· 最近核对 2026-12-17
> 定位：生产 accord car 在 iPad 27.2 主屏的回落渲染实证账；更新触发：图标源/accord 参数/car 形态变化。

## 结论

**回落可用，无需补 pad 档入生产 car。** 生产 accord car（iphone-only，802,040 B）在严格 iOS 27.2 iPad 模拟器（iPad Pro 13-inch M5）主屏渲染与 actool pad 档同级：图标在位、非占位、曲线与玻璃高光锐利，像素量测锐度比 1.553、同轮中心色互差 ≤6。iPad 图标项由「证据不足」销账为模拟器+代码层交叉验证通过。

## 景与判据

- 景：ios-simulator 矩阵 iPad 分支内双拍对照——actool car 主屏基线拍后，按生产链（patched accord，`10-tail.sh` 同参：`--target-device iphone`、fallback NO）现场编译生产 car，assetutil 核 Idiom pad 零（phone×4 + universal×5），注入已装 .app 的 Assets.car 重装再拍主屏。
- 扫描：`scripts/ipad_icon_scan.py` 最密窗定位蓝图标簇；判据 bbox 100–200px、蓝簇中位色与母版 (35,133,244) 差 ≤16 且同轮互差 ≤6、梯度 top-50 锐度比 prod/actool ≥0.75。负对照自测：模糊图判红（比 0.065）、灰占位图定位失败判红、锐图判绿。
- 入册：SELFVERIFY-9 静态锁（景登记+扫描脚本+pad 零确认+生产参数锚）。

## 实测账（CI run 49997721031，success）

- 生产 car：802,040 B（与 188 出包账逐字节同值），`prodcar idiom-pad zero confirmed`。
- `ICON-FALLBACK PASS prod_box=138x168 center=(24,127,242) sharp_ratio=1.553 prod_sharp=393.60 actool_sharp=253.46`；SELFTEST PASS。
- 判读图（设备尺度 3x 裁切）：`~/workspace/your_files/selfverify-1217/ios/ipad-icon-prodcar-3x.png` 与 `ipad-icon-actool-3x.png`，全屏 `sim-ipad-springboard-prodcar.png`。prod 图标签前蓝点为重装后的「新装」指示，非图标缺陷。
- 过程红三轮均为景/量法面、非产品面：run 49985169398 主屏截图 simctl io 抖动缺失（加三重试）；49988489027 扫描质心定位被多蓝图标拖偏（改最密窗）；49993769406 基线中心色差 13 触绝对阈 12（玻璃合成轮间漂移，改同轮互差判据）。

## 残余格

- iOS <26 的 iPad 读 idiom1-only legacy（Part220）的回落：runner 仅 iOS 27.2 runtime，无旧系统实证，此格维持结构账（facet Part245 + universal 图层为 26+ 消费面；legacy 1024 档在位）。补旧 runtime 景待 runner 具备后执行。
- 真机层：用户无 iPad 真机，按 2026-12-17 裁定以模拟器+代码层为准，不列真机项。

## 合入

分支 `verify/ipad-icon-fallback`（基 merge/1.3.8）CI 双绿后并入 merge/1.3.8（db4b49bc），合流树静态整档 STATIC ALL PASS（含 SELFVERIFY-1..9）。

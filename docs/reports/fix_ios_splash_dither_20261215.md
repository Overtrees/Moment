# 深色开屏波浪纹根治（2026-12-15 真机）

> 状态：证据（2026-12-15）
> 结论状态：现行

定因：开屏背景为 JSON 斜向线性渐变（MomentSplash-dark-vector.json，#131315→#29292B 全程约 22 灰阶、33 stop 多对同值），Canvas 8-bit 渲染量化成等高线色带；下半部更暗、相对步进更大故波浪纹显形。真机图量测：下半部仅 5 个主灰阶大面积平坦区（22–26），与渐变量化账一致。Assets.car 合并/去噪无关（开屏不消费图标资产）。

根治：NativeSplashCanvas 叠 ±1LSB 确定性噪点瓦片（SplashDither，128×128、alpha 0–2/255、scale=3 设备像素平铺）打散色带边界，渐变色值零改。锁 SPLASHDITHER-1..3，verify_ios_static STATIC ALL PASS。本地像素模拟下半部唯一灰阶 7→9、等高线打散（your_files/splash-dither/）。

未验：模拟器深色开屏同景放大截图（待 dispatch）、真机终判。

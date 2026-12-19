# 1.0.7 出包账（2026-12-11）

> 状态：证据层历史记录（release 报告）· 适用端 iOS · 最近核对 2026-12-11
> 结论状态：历史证据

三线合流（用户裁定线 A 验证等至 11:03 CST 截止合流）：

- 搜索形态分流：手机竖屏/iPad 原地向左展开，手机横屏/Duo
  贴键盘胶囊间距约 1，手机横屏页眉右侧竖栏。形态矩阵判读
  多数达标（竖空/iPad 双向/横 home），横屏胶囊顶出屏顶已
  证伪修复（帧高量测），Duo 折叠/展开与竖命中图未判读
  登记（run 48701414495 截止时仍在跑），真机终判归用户。
- 玻璃真机根治：stub.c 阈值桩整替 _availability_version_check
  真实现，#available(iOS 26) 真机恒假根治（玻璃+Foundation
  Models 同族）；控件回退显形、pill Capsule 形、浮层直挂。
- 滚动根治：手势仲裁单点（充能静止证明、pan 取消、误拾起
  守卫），状态栏带下身份门零采样、节流打折退役。

门禁：verify_docs 全绿、verify_ios_static STATIC ALL PASS、
verify_rustweb ALL PASS、cargo test --workspace 全过。
Actions 慢根因账见 fix_search_form_split_landscape_rail_
20261211.md（排队非主因，矩阵 3 设备×9 景冷启动等待为主）。
覆盖安装，不要删旧 App。真机终判清单：搜索四形态、横屏
右侧竖栏、日志 GLASS branch=system 与顶栏玻璃显形、滚动
零点按态/跟手、深色封面入带状态栏翻转。

# 1.1.9 出包账（2026-12-13）

> 状态：证据层历史记录（release 报告）· 适用端 iOS · 最近核对 2026-12-13

用户定版 1.1.9（build 177）。汇总：iOS 已有笔记逐块点按闪退根治（Diag 面包屑定位写 selectionAffinity 触发、整删该写，严格 27.2 真 tap 逐块至普通段不崩）、已有笔记块开头骨架升格混排（existing-mix 双 PASS）、同行块间外距双端同值 4/侧含光标留白、双端手机窄屏开屏锁竖屏、CI 纯等待整删提速。

同行胶囊统一：面纵内距双端 3、行高下限随最高面+6 防换行盖行，提示图标 18/标题字 14，光标高定 26 双端同值（Web 行高 16×1.625）。

门禁：CI 双绿（Web 49120130584、iOS 模拟器 49120130546 success，严格 Xcode/SDK 27.2）；出包途中 AuditMdRunner 两扩展漏入模拟器条件编译已根治。

出包：本机交叉编译 build-app2.sh EXIT 0，FFI CHECKSUM PARITY OK（98 项），BridgeScenario 87，包内 1.1.9/177，Moment-1.1.9.ipa 14,930,758 B，sha256 前 16 f95b69141edd1ba5。Release v1.1.9 附包。

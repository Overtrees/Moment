# 1.1.9 出包账（2026-12-13）

> 状态：证据层历史记录（release 报告）· 适用端 iOS · 最近核对 2026-12-13
> 结论状态：历史证据

用户定版 1.1.9（build 177）。汇总：iOS 已有笔记逐块点按闪退根治（Diag 面包屑定位写 selectionAffinity 触发、整删该写，严格 27.2 真 tap 逐块至普通段不崩）、已有笔记块开头骨架升格混排（existing-mix 双 PASS）、同行块间外距双端同值 4/侧含光标留白、双端手机窄屏开屏锁竖屏、CI 纯等待整删提速。

同行胶囊统一：面纵内距双端 3、行高下限随最高面+6 防换行盖行，提示图标 18/标题字 14，光标高定 26 双端同值（Web 行高 16×1.625）。

门禁：CI 双绿（Web 49120130584、iOS 模拟器 49120130546 success，严格 Xcode/SDK 27.2）；出包途中 AuditMdRunner 两扩展漏入模拟器条件编译已根治。

出包：本机交叉编译 build-app2.sh EXIT 0，FFI CHECKSUM PARITY OK（98 项），BridgeScenario 87，包内 1.1.9/177，Moment-1.1.9.ipa 14,930,758 B，sha256 前 16 f95b69141edd1ba5。Release v1.1.9 附包。

## build 178 重出（2026-12-14）

真机 177 正文区点普通文本/新建空行卡死（sel 13/14 乒乓刷屏）。根治：呈现期选区回调不派生会话（presentingFromModel 守卫）+ sel-step 去重，报告 `fix_ios_sel_pingpong_20261214.md`。复现场景 sel-pingpong 真 tap 修复前 alternations=686 红、修复后统一合并整档测 alternations=2、PASS settled edit=sp-plain（Actions dispatch 49188727434 success，严格 27.2）；核心精简景与 Web CI 尖端双绿（49190409449 / 49190409438，main e4770bb8）。用户裁定版本不变 build 177→178 重出：本机交叉编译 EXIT 0，FFI parity 98 项，BridgeScenario 87，包内 1.1.9/178，Moment-1.1.9.ipa 14,931,521 B，sha256 前 16 c15c62db84ee0969。Release v1.1.9 资产已替换、digest 逐字一致。

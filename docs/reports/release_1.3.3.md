# 1.3.3 合流账（2026-12-15）

> 状态：证据层历史记录（release 报告）· 适用端 iOS/Web · 最近核对 2026-12-15
> 结论状态：历史证据

patch 定版 1.3.3（build 183）：包体全套瘦身（strip 留侧档、Swift -Osize、dead_strip、mathjax deflate）+ Assets.car 合并形态（patched accord 入仓、关 fallback 图层栈+中值去噪 legacy 三外观、iphone-only，car 5.66MB→802,040B）+ 新建空笔记退出不保存双端指纹判据。Web 同期空笔记随生产戳 fc78afa3e3 部署。

验证：待合流门禁补记（verify_ios/verify_rustweb 整档、verify_live、CI、Actions 严格 27.2 audit）。

未验项：真机双端终判（App 大小新值、图标三外观、公式渲染、空笔记丢弃、Siri/Intents）。

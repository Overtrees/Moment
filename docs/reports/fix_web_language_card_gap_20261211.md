# Web 语言页卡片上下间距（2026-12-11）

> 状态：证据 · 修复报告。用户真机图：语言页五张语言卡
> 上下贴连无间距。
> 结论状态：现行

## 定因

卡距此前无单源：首页卡靠 `.swipe-wrapper` /
`.img-card` 各自 `margin-bottom: 6px`，设置外观组
借 `.swipe-wrapper` 包装得距，语言页 `.list-item`
裸排进 `.list-group`（无 gap、无 margin）即贴连。
`.list-group` 的 `overflow:hidden + radius32` 是
贴连时代整组裁切。

其他子页同病排查：设置数据/手势/关于组、备份、
高级、手势、回收均为 `.backup-card` 单卡多行 +
分隔线形态（设计如此，非贴连缺陷）；日志单面。
同类裸卡列表只有语言页一处。

## 修复（单源收敛）

- tokens.css 新增 `--card-gap: 6px`（iOS 语言页 E1
  「每语言独立卡、卡间隔 6」与首页既有 6px 同值）。
- `.list-group` 改 flex column + `gap: var(--card-gap)`，
  首页时间流/设置外观组/语言页同口径；整组裁切退役。
- `.swipe-wrapper` / `.img-card` 自持 margin 退役
  （含 `.img-card:last-child`），卡距只认组 gap。
- 宽屏首页 `.container .list-group` display:contents、
  容器 grid gap 14 不变（负对照）。

## 验证

- 新探针 `probe_web_language_card_gap`（nightly/L2/
  behavior）：首页卡距、设置外观组卡距、语言五卡
  相邻间距逐值量测，数据组单卡不拆负对照。
- verify_rustweb §101 静态锁（令牌单点+组消费+
  各卡 margin 零残留）；§66 .img-card 锚改判血统。
- 量测实数与截图见收口回报；真机终判归用户。

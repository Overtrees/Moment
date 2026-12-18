# CI 假红登记册

每假红景登记机制类、根治状态、归属线与期限。注册表
`scripts/sim_scenes.tsv` 的 quarantine 列与本册同步：
quarantine 景的量测无结论只登记不判产品红（核心景除外）；
到期未根治须续登记并点名归属线，不得静默重跑凑绿。
分类账：`docs/reports/ci_red_classification_20261218.md`。

| 景 | 机制类 | 根治状态 | 归属 | 期限 |
|---|---|---|---|---|
| kb-corner2-weather / -search-dark / -weather-dark | 景量测（量测文件缺失 cat 判红） | INCONCLUSIVE 分流已落地；量测文件生成链待景侧复核 | line-ab | 2026-12-25 |
| home-grid-swipe | 景驱动（idb swipe 时序/重排动画期靶漂移） | 靶稳定窗+win 三试已落码（线 V），待同头连跑 3 次定向轮复证 | line-v | 2026-12-25 |
| bridge-export-probe 及 bridge-uitest-* | 探针判读（pdf_text/TOTAL 口径） | 判读改 TOTAL 行已落码（线 Y），待同头连跑复证 | line-y | 2026-12-25 |
| bg-color-hold | 景驱动（点按落空/量测队列） | 已根治（线 R：重试队首插入+稳定帧+120s 窗），观察期 | line-r（已收口） | 2026-12-25 |
| selfverify-*（dino/glass/landscape 像素判读） | 景判读（未落定采样） | 落定判读分流已落地；像素判读须认落定标记，待景侧补标记断言 | line-ab | 2026-12-25 |
| Duo hinge/display 通道 | 基础设施（display port） | INCONCLUSIVE 分流已落地（matrix 景无结论登记） | line-ab | 2026-12-25 |
| kb-slash-insert | 景驱动（kbTop=0 时点按） | 落定前置已由令牌窗覆盖，待复证 | line-ab | 2026-12-25 |
| caret-jump-head | 景判读（drift 步同拍读在飞落焦意图，与投递完成退役竞速） | 断言改锁落点结果+有界等落定已落码（main 合流轮 50379614195 截图实证产品落点正确），待同头连跑 3 次定向轮复证 | line-ab | 2026-12-25 |

## 登记纪律

- 新假红景先入册再隔离：机制类以日志证据定性（失败步+
  断言名+日志行），不得凭同头分叉直接归假红（产品竞态
  同头亦分叉，须定向轮定性）。
- 根治记账：同头连跑 3 次定向轮全绿才记根治；假红率以
  近 60 轮为基线、根治后新 30 轮对比回报。
- 到期处置：根治则删 quarantine 并销账；未根治则续期限
  并写明卡点与下一步，不静默延期。

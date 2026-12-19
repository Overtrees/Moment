# 部署账：第六合流批 2026-12-09

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-09
> 结论状态：历史证据

## 内容

串行合入 main（`cc55d269` 起），逐支删 worktree+分支
（§8.16）：

- `docs/md-style-fusion`（任务 38）：MD 样式融合
  评估方案（只评估）。
- `fix/attach-no-limit`（任务 35+36）：附件无上限
  + 真流式分块存储（100MiB 入店原生峰值增量
  2.7MiB、Web 堆增量 0.0MiB，存量双读）。
- `fix/md-style-fusion-ios` / `-web`（任务 39）：
  MD 样式融合双端（MdFace 令牌单源、圆角 18、
  引用去左条引号标、代码语言 chip、callout 图标
  chip、标题去下划线）。
- `feat/ios27-intents`（任务 37+元数据尾巴）：
  App Intents 三意图、Spotlight 差分索引、
  Foundation Models 三守卫、玻璃面 glassEffect；
  AppIntents 元数据入包硬门。
- `fix/ios133-launch-crash`：0.9.133 启动闪退根治
  （出包链现编 FFI 静态库 + checksum 双侧奇偶门）。
- Web 版本号 2.2.7→2.2.8（用户裁定）。

冲突处置：FFI checksum 并集（92 项）；verify_rustweb
§91 保真、§92 拾起、§93 附件真流式、§94 MD 融合
（原三支 91 顺延）；构建遍数 207→209（MdFace/
IOS27 入册，const-values 抽取遍单独分类，名单
互补全）；DOCS 索引重生成；ios_static 锁对齐
（玻璃三元拆行、Diag 认领 IOS27、体量迁文件）。
wasm 预算续更 4,544,592（实测 4,541,592+3,000）。

首部署戳 39f50d3de1 verify_live 31/35，四红根治：
URL 半截 scheme（https:/）不弹斜杠面板 + 关面
不丢、标题编辑态零跳变（h1 下划线退役后编辑
内距补偿）、附件探针读通道 Blob 双读（产品
正确、探针过期）。重部署戳 **effbbad8be**
（deployment 4d390129，wasm 4,541,981 B）。

## 验证

- verify_docs / verify_rustweb / verify_ios_static
  全绿；cargo core/storage/ffi 全过；CI success
  （db22d6a4、357f0243）。
- staging 天气双 key 注入核值通过、staging 已
  销毁；归档无 key 落
  `~/workspace/moment-releases/effbbad8be`。
- verify_live deploy 整档结果见 CHANGELOG /
  release 账（本账随整档结果补记）。

## 终局补记（2026-12-09 晚）

尾巴批/裁定批/原子三路/斜杠表格全合后终部署戳
**d571e06a12**（deployment 411bec7a，wasm
4,634,563 B，Web 2.2.8）。verify_live deploy
整档 25/35、字节 ok=25 bad=0、天气双 key 核值
过；十红（bistate/blur/bridge/seed/idb/state/
load/recycle/import/dualwrite）多轮整档轮换、
同支他轮 PASS，定性负载时序+存量探针债，
整档 35/35 未取得、不得记线上验证全绿。
iOS 1.0.0/162 包过 parity 双门（96 项）+
AppIntents 元数据硬门，账见 release_1.0.0.md。
CI：9d912ba3 推送时 in_progress，其后公开 API
限流未取得结论，CI 真绿未证、单独点名层级差。

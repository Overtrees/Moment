# Actions ios-simulator 加速盘点（2026-12-11）

> 状态：证据层历史记录（fix 报告）· 适用端 iOS · 最近核对 2026-12-11
> 结论状态：已被 docs/reports/fix_ci_speed_20261213.md 取代

用户要求加快模拟器验证、全面处理类似问题。基线 main `f7d1a187`，
分支 `fix/ios-simulator-speed`，未合 main。

## 慢根因账（既有实测 + 静态盘点）

- 排队非主因：各 run created→started 4–40s（12-10 曾排队
  15min 取消为例外）。runner 本身不慢。
- 构建步 310–490s：cargo FFI + 全模块单遍 swiftc
  （-Onone、无并行线程参数）+ AppIntents 抽取 + actool。
- 截图步：核心精简 8 景 613s、形态矩阵 1487–1846s、
  玻璃线 546s、滚动线 585–660s。构成：
  1. 每景 terminate+launch 冷启动 + 固定 sleep
     （核心 5×8+3×16=88s 纯等待，矩阵 9×16=144s，
     audit-md 175/140s 固定等）；固定等待既慢又曾
     截图时场景未落定（搜索首景时序前科）。
  2. push 核心景尾部额外 iPad 设备 boot/install/
     privacy/launch 跑 audit-mid4——每 push 多一台
     设备全链，且 iPhone 侧取回的 audit-mid4.txt
     并非核心景产出（场景不在核心表内）。
  3. 有界超时过宽：bootstatus/install 600s、
     screenshot 180s、job 45min/截图步 25min——
     挂起时以十分钟计烧时间才失败。
  4. 产物上传含整个 Moment.app（曾 125s），
     判读只需截图+日志。
  5. 三支 fix 分支并行 push 各跑一整轮（构建+
     8 景+iPad），concurrency 只按 ref 取消同支
     旧 run，跨支不互斥——墙钟与额度三倍。
  6. 搜索景 harness 激活重试 30×0.5s=16.5s 窗，
     拖长落定判读。

## 根治（本支）

- 场景落定信号单源：app 写 Documents/sim-ready.txt
  （场景名+时刻，`MomentSimAuditPlain.swift（markReady）`，sim 专属
  编入、生产零残留），workflow `wait_ready` 0.5s
  轮询条件等待代替全部固定 sleep，超时硬失败
  （::error）不静默截图。audit 长景改等量测文件
  DONE 行（`wait_done`），audit-mid4 同。
- iPad audit-mid4 移出 push 核心：改走
  workflow_dispatch `audit=audit-mid4,targets=ipad`
  （audit 分支改认首个 target 设备）。
- 超时收紧：bootstatus/install 600/420/300→180s，
  launch 60→30s，screenshot 180→60s，
  job 45→30min、截图步 25→20min。
- 产物去 Moment.app，只留截图+日志+量测。
- swiftc 加 `-num-threads 4` 并行前端；
  checkout fetch-depth 1。
- 搜索激活重试 30→10；矩阵 orient/open/close
  sleep 4/5/8/4→2/3/4/2（方向落定仍由
  wait_ready 兜底）。
- 计时账：截图步 `PHASE <段> elapsed=<s>` 逐段
  记行 + 每景 ready 实耗，后续慢定位认日志不猜。
- 顺手清 workflow 尾部残行（retention-days 后
  误入的 case 行）。

## 未做/登记

- 跨支并行三轮：不改 push 触发面（fix 支靠
  push 拿模拟器证是现行流程）；调度口径改为
  合流前只跑一支代表 run + main 尖端一轮，
  其余支静态锁+代码判读，属派线纪律非 workflow
  机制，登记主线执行。
- 构建步 cargo/swiftc 本体未拆分片：matrix
  分片共享构建产物需上传 app（与产物瘦身相悖），
  核心景已单设备，收益不抵复杂度，不做。
- hinge brew 安装每矩阵轮一次，未缓存
  （矩阵为 dispatch 低频面）。

## 验证

- workflow YAML 解析 + 截图步脚本 bash -n 过；
  build 脚本 bash -n 过。
- 实跑一轮 run 48773610107（核心精简景）：
  构建步 421s（cargo 缓存未命中、66 crate 全编，
  -num-threads 未见收益）；截图步 358s failure——
  boot 秒回、install 35MB app 超 180s 被杀，
  证 install 是隐藏大头（旧 600s 有界掩盖）。
  处置：install 300s 有界+重试一次、ready 失败
  即停整步，复跑量测见后续 run 账。对比基线
  核心截图步 613s（success，含 iPad 段）。
- 未验：矩阵/audit 两 dispatch 面实跑，
  合流后按需各跑一轮判读。

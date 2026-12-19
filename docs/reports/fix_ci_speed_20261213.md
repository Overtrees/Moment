# Actions ios-simulator 提速审计（2026-12-13）

> 状态：证据层历史记录（fix 报告）· 适用端 iOS CI · 最近核对 2026-12-13
> 结论状态：已被 docs/reports/ci_red_rootcause_20261218.md 取代

## 拆段（基线实测，fix_ios_sim_bottleneck_20261211 + 现行 workflow）

每轮约 25min 构成：checkout/Xcode 选择/工具链/cache 恢复（步级
时间戳可读）+ 构建步 282–329s（cargo 缓存命中约 58s、swift
-Onone 单模块 194–251s 为剩余大头）+ 截图步约 598s（boot+install
段约 402s、8 景约 196s，每景 ready 12–15s）+ 上传步有界 3min。

## 可砍项与落码（分支 fix/ci-speed）

1. **bootstatus 纯等待整删（最大头，确定性）**：`bootstatus -b`
   在此 runner 恒 alarm 142（成功轮 48988512161 亦然，workflow
   注释自证），但每设备仍等 pre-install 60s + install_app 内
   240s = **300s/设备纯烧**（core/audit 300s、矩阵三设备
   900s）。整删，install 本身即 daemon 预热，未 booted 的
   Missing bundle 由既有 3 次重试面吸收（间隔 15s→5s）。
   `verify_gate_hygiene.py` 加防回潮锁（非注释行禁
   bootstatus/shutdown）。
2. **shutdown 整删**：runner 一次性，core/audit 30s、矩阵
   60s/设备有界纯等待无消费方。
3. **idb/hinge 工具链并行**：audit 的 brew idb-companion+pip
   fb-idb、矩阵的 brew hinge 原串行在 install 前/后，改后台
   起、与 boot/install 重叠，用前 wait。省其全部串行时长
   （brew+pip 量级分钟级，待 PHASE 实测）。
4. **构建子步并行**：actool 与 AppIntents 元数据抽取与 swift
   编译无依赖（distinct 输出面），改后台并行、strip 后 wait
   硬失败回显日志；`PHASE parallel-wait` 记账。swift
   `-num-threads 4` 改 `hw.ncpu`（runner 核数>4 时受益）。
5. **PHASE 补账**：install-start/install-done/idb-ready/
   hinge-ready，下一轮可逐段核实节省量。

## 未砍（登记）

- swift 单模块 194–251s：拆模块/增量对象缓存属机制级改造，
  风险与收益待单独评估；cargo opt1→opt0 影响场景运行时，
  未实测不落。
- 8 景每景 terminate+launch 约 12–15s：场景切换复用进程需
  app 侧机制，登记。
- install daemon 冷初始化残余（约 340s 含上述纯等待，净值
  待本轮 PHASE 实测）：平台侧，无根治面。
- boot 与构建重叠已实测反噬（daemon 抢 CPU，run
  48779422784），不回潮。

## 验证

本地：workflow YAML 解析、build 脚本 `bash -n`、
verify_gate_hygiene 全绿（含新锁负对照：注入 bootstatus 行
判红）。未推远端触发 CI（不抢合流构建）；合流后首轮 PHASE
账核实节省量，预期 core/audit 每轮 −300s 起、矩阵 −900s 起。

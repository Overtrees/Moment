# Actions ios-simulator 瓶颈根治（install+cargo，2026-12-11）

> 状态：证据层历史记录（fix 报告）· 适用端 iOS · 最近核对 2026-12-11
> 结论状态：已被 docs/reports/fix_ci_speed_20261213.md 取代

基线：构建步 460s（cargo 66 crate 全编）、截图步 588s
（boot+install+privacy 413s、8 景 169s），总约 18.3min
（run 48775926333）。

## 定因

- cargo 缓存恒未命中：actions/cache 裸 target 受
  checkout mtime 失效（源码恒新于恢复产物）、分支作用域
  隔离、失败不存；且工具链浮动 stable 指纹漂移、sim
  误用生产 profile.ios（opt3）。
- install 段：bootstatus 可挂满 180s（run 48782044314
  alarm 实证）；二进制未 strip 31M（app 35M）；core/audit
  shutdown 无界可挂死整步（run 48784178703 截图 done
  598s 后 shutdown 挂 5min+）；上传步曾 277s 无界。
- boot 与构建重叠反噬：booted daemon 抢 CPU，swift
  编译 11min+ 未完（run 48779422784，cargo 仅 168s），
  已撤。

## 根治

- 钉版工具链 1.99.0（同 rust-web）+ Swatinem/rust-cache
  shared-key ios-sim 代裸 target 缓存。
- 新增 profile.sim（opt1/debug0/strip，生产 profile.ios
  不变）；二进制 strip -x 31M→18M，app 35M→25M。
- bootstatus 60s 有界超时 proceed install；shutdown
  30s 有界；上传步 3min 有界；cargo/swift PHASE 计时。

## 实测

- cargo：168s（冷，opt1）→61s→58s（缓存命中）。
- 构建步：460s→282s/329s（swift 194–251s 为剩余大头）。
- 截图步：598s（boot+install 段 402s，install 本体
  daemon 冷初始化约 340s，strip 后未显著降——体积非
  主因，登记残余；8 景 196s，每景 ready 12–15s）。

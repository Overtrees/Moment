# accord（patched）— Assets.car 合并形态工具链真源

> **文档元信息**：状态【现行】· 适用端【iOS】· 最近核对 2026-12-16
> 定位：patched accord 的版本账与可复现构建法；更新触发：上游升级/patch 变化。

Assets.car 合并形态（2026-12-15 用户裁定「合并+iphone-only」，
账见 `docs/reports/fix_ios_assets_car_slim_20261215.md`）依赖
accord 的一行 patch，本目录是其入仓留档（资产侧真源与现行
编译路径见 `rust/apps/ios/app/icon-src/README.md`）：

- `accord-merged-icon.patch` — 唯一改动（`src/compiler.rs`
一行）：`--enable-icon-stack-fallback-generation NO` 时不
跳过与 `.icon` 同名的 `.appiconset`，复刻 Xcode 26.0 行为。
上游忠实复刻 Xcode 26.1+「同名 appiconset 被忽略」，未
patch 时 legacy 扁平图被吞、旧系统无图标面（负对照实测：
同命令未 patch 出 car 218,648 B、Part220=0；patched 出
802,040 B、Part220×3）。fallback 开时行为与上游逐字一致。
- `build_accord.sh` — 可复现构建+安装：clone 上游、核对钉住
commit、apply patch、`cargo build --release`、装到
`~/ios-native/bin/accord`（`build-app2.d/10-tail.sh` 消费
位）。离线可用 `ACCORD_SRC=<已有 checkout>` 跳过 clone。
**二进制不入仓**（21MB 且可由本脚本逐字复现，见下 sha）。

## 版本账

| 项 | 值 |
|---|---|
| 上游 | MiloLug/dine-accord（github.com/MiloLug/dine-accord） |
| 版本 | v2.4.0 |
| 钉住 commit | `405ddf992c5837e55b51b41cb742f165e1bfe378` |
| patch | `accord-merged-icon.patch`（1 行） |
| 安装位 | `~/ios-native/bin/accord`（仓外，二进制不入仓） |
| 本机构建 sha256 | `83de5b2a422ee3ed541e5c8077ce920cb55ac7fe37db5987245e216e711a8060`（2026-12-15 经 build_accord.sh 实建，与实验构建逐字同值；换机/换 rustc 可能漂移，以行为锁为准） |
| 行为锁 | verify_ios [8] 合并形态锁（facet Part245/legacy Part220×3/Idiom=2 零残留/≤900000B）+ SLIM-8..10 |

升级上游时：改 `build_accord.sh` 的 PIN、重 apply patch
（冲突则按「关 fallback 不跳同名 appiconset」语义重写）、
重跑 car 实测与 verify [8]、更新本账。真 actool（模拟器链
revyl-sim-build.sh，Xcode 27）无此 patch 语义：同名
appiconset 被忽略、fallback 照常生成，模拟器 car 形态与
生产合并 car 不同，iPad 回落实证须把生产 car 注入模拟器
app 后验（归主线 audit）。

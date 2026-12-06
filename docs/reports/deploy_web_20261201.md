# Web 五线合流发布 — release/web-20261201（2026-12-01）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

五条 Web 线按主线排序合流、一次部署：

| 序 | 分支 | 尖 | 内容 |
|---|---|---|---|
| 1 | fix/web-storage-mode | 8d534e39 | 存储模式判定根治（persist.rs） |
| 2 | fix/web-launch-readability | 646d412b | 启动层可读性根治（外壳次级灰） |
| 3 | fix/web-secondary-text-aa | c1fb5712 | 应用内次级文字 AA |
| 4 | fix/web-placeholder-aa | ce1a0b55 | 占位符色 AA |
| 5 | feat/web-splash-replica | 1f8c8194 | 启动页复刻替换（恐龙页退役） |

合流基点 = fix/web-swupd-frame 尖 `ea7eb390`（生产戳 1f83fdd663 同源）。
本线只推 `release/web-20261201` 分支，**不合 main**（原生 0.9.98 组版
并行落 main 中；main 收编由主线另行安排）。

## 一 · 合流账

逐件 --no-ff merge，冲突与解法：

- **[1] storage-mode**：干净合入（persist.rs + verify §48 + probe_storage_mode
  + TESTING/run_all 登记）。
- **[2] launch-readability**：冲突 3 处，均为双边追加型——
  run_all_tests.sh 探针名单取并集（probe_storage_mode 与
  probe_launch_readability 并列）；TESTING.md 两行同留；
  verify_rustweb.sh 两处 §48 撞段（节头注释 + Python 体）按改号
  方案解：本处只留 launch §48，storage §48 整段先撤、合流末尾以
  §52 复位（见第二节）。
- **[3] secondary-text-aa**：仅 run_all_tests.sh 名单冲突，取并集
  （probe_secondary_text_aa 按其相对位置插入）；余皆干净（其基点
  即 launch 尖，样式四件与 verify §49 直接合入）。
- **[4] placeholder-aa**：干净合入（叠 secondary 尖，tokens/base/
  editor + verify §50 + probe_secondary_text_aa 扩 P 组）。
- **[5] splash-replica**：TESTING.md 与 run_all_tests.sh 冲突——
  run_all 取并集（probe_splash_replica 在位）；TESTING 的 launch
  行被 splash 修剪版取代（「启动层可读性」行 → 「外壳文案可读性」
  行，countdown/spinner 随恐龙页退役消解）并新增「开屏复刻」行，
  storage/secondary 两行保留。verify_rustweb.sh 自动合入（splash
  对 §21 的改判、对 §48 的修剪、其自有 §49 落在 §48 之后），节号
  在第三节统一重排。

## 二 · verify 节号改号对照（锁值与断言一字未动）

合流前撞号：§48×2（storage 自编 / launch）、§49×2（secondary /
splash 自编）。按 §45/§46 先例（先到留号、后到顺延改号并记节号
沿革）统一为唯一序列：

| 原节号 | 归属 | 新节号 | 处置 |
|---|---|---|---|
| §48 | fix/web-launch-readability 启动层可读性 | **§48** | 先到留号（splash 修剪已随合流在位） |
| §49 | fix/web-secondary-text-aa 次级文字 AA | **§49** | 先到留号 |
| §50 | fix/web-placeholder-aa 占位符色 AA | **§50** | 无撞号、留号 |
| §49 | feat/web-splash-replica 开屏复刻 | **§51** | 顺延改号，整段移至 §50 后 |
| §48 | fix/web-storage-mode 存储模式判定 | **§52** | 顺延改号，整段复位至卷末 |

改动范围仅节号、节标题、节内 § 自引用打印前缀与交叉引用
（gen_splash_svg.py / index.html 生成段注释 / TESTING 开屏行
的 §49→§51 随动）；两段各在节头补节号沿革注。断言 token、
锁值、判据逐字未动。合流后 verify 尾序：§47 黄框 → §48 启动层
→ §49 次级 → §50 占位 → §51 开屏 → §52 存储。

## 三 · 交叉面复核

- **tokens.css**（3/4/5 三线接力后通读）：浅色 --text-secondary
  #626267、--md-text-muted #626267、--color-placeholder #626267
  三方同值共存；--color-placeholder-strong #55555a；
  --color-stack-text 全局 #666 未动（.eb-panel 作用域覆盖在
  base.css）；深色 --text-secondary #98989d 不动、
  --color-placeholder 新覆盖 #8e8e93 / strong #aeaeb2 在位。
  开屏垫层色不在 tokens（在 index.html 外壳：theme-color 与
  body/#mn-splash 初值 #2379DC / 深 #1F1F21，§21 锁对账）。
  无互相覆盖。
- **index.html**（2/5 两线后通读启动层全段）：开屏覆盖层
  #mn-splash（z 5900）与底部槽位协调器（--mn-bottom-slot-lift，
  §47）共存不冲突——协调器只写 :root 变量、开屏为独立 fixed
  覆盖层；更新条 z 6000 / 救援条 z 6001 / 救援面板 z 10000
  层级在开屏之上（看门狗出条可压覆盖层，probe_splash_replica
  S7/S8 实证）；§48 修剪后的外壳样式（快照标题两值）保留；
  开屏管理器（dwell 2500 + boot_ok 就绪门 + drain_splash_events
  折入 Diag）与看门狗 booted() 单点（boot_ok 信号）同在。

## 四 · 本地门禁

- 构建：RUSTUP_TOOLCHAIN=1.99.0、MOMENT_SQLITE=1（build.sh
  默认），exit 0。新戳 **ba3de34861**，AF **f9ba39b14a**；
  wasm 4,243,963 B（生产 1f83fdd663 为 4,235,810 B，增量
  +8,153 B——归因：storage 再探逻辑（persist.rs）+ 开屏 Diag
  drain 通道（diag.rs），与五线代码面相符）。
- verify_rustweb.sh 全量 **ALL PASS**（213 项 ✓、零 ✗；§8：
  dist 7,236,395 B ≤ 预算 8,105,580、wasm 4,243,963 B ≤
  预算 4,261,111，裕量 17,148 B——未触 §8 红线处置）。
- cargo test（host 口径）：**188 passed / 0 failed**。

## 五 · box 全量与差分账

跑法：Simular Box「main」/workspace/webrel 同步合流树 tests/tools
+ 本地构建 dist（wasm md5 ba3de348611c061a271f815b817f1ad5，
与本机逐字一致）；runner 与 run_all_tests.sh 浏览器段同名单
同判据（15 冒烟 + 52 探针 = 67 套），对新构建与现行生产归档
1f83fdd663 各跑全量。

- **新构建 41 PASS / 26 FAIL；生产基线 41 PASS / 26 FAIL；
  两份结果集逐行一致（diff 为零）**——本批引入回归 0。26 红
  全为 box 环境系统性红（上轮留账 25 项同型 + probe_launch_
  readability，其对旧外壳按构造必红，见下），与 MEMORY 在案
  的 box 回归环境留账同性质。
- 五线探针（主跑、全量 dist 伺服）：probe_splash_replica /
  probe_storage_mode / probe_secondary_text_aa（含占位 P 组）/
  probe_bottom_slot_stack 均 **ALL PASS**。
- probe_launch_readability 主跑红，定因（探针量法问题、非
  产品）：该探针按其文件头设计为 **index.html 单文件伺服**
  口径（应用永不挂载、开屏长驻，它以 #mn-splash 在位为同步
  点）；全量 dist 下应用约 4s 内启动并按设计移除开屏，探针
  同步点落空超时。box 实测钉死：同上下文下开屏在 load 后
  present+visible、约 4s 后被正常移除。按其设计口径（合流
  index.html 单文件伺服）复跑 **ALL PASS**，L3 快照标题浅
  5.84:1 / 深 6.23:1 与 splash 线记录逐值一致。基线侧同红
  是旧外壳无 #mn-splash 的构造性结果，不作环境证据——本项
  以设计口径复跑绿为判。

## 六 · 部署账

- 归档：`ba3de34861`（7,236,395 B，wasm md5
  ba3de348611c061a271f815b817f1ad5），入 moment-ab/tools/
  releases/。
- staging：归档副本注入线上现行 `__APP_CONFIG__` 块（块长
  127、计数 ×1、剥除后与归档 index 逐字节一致；值只在 shell
  进程内流转）；部署后 staging 已 shred。
- deploy_api：29 文件、9 上传，deployment `da76814c`
  （https://da76814c.canopies-moment.pages.dev），env
  production。
- verify_live：部署子域即时 **LIVE == ARCHIVE**；生产域经
  传播后复核 **LIVE == ARCHIVE**（sw 戳 + wasm md5 双一致）。
- 线上 index 实读：`__APP_CONFIG__` ×1、#mn-splash 在位、
  --mn-bottom-slot-lift 在位。
- 线上五探针（对线上构建）：probe_splash_replica /
  probe_storage_mode / probe_secondary_text_aa /
  probe_launch_readability（线上 index 单文件口径）/
  probe_bottom_slot_stack 全 **ALL PASS**。注：bottom 探针
  以 box headless-shell 连 Pages 边缘两次 ERR_EMPTY_RESPONSE
  （连接重置、页面未加载，非断言失败；同机 curl 200、完整
  Chrome 复跑即 ALL PASS），属 box 浏览器到边缘的连通性
  问题、与构建无关。splash/storage 两探针按设计自伺服同
  构建副本（忽略 base），其线上等价性由 verify_live 字节
  一致背书。
- CONTEXT.md 生产戳已更新至 `ba3de34861`；本分支
  release/web-20261201 已推送，main 未动。

## 七 · 判读清单

### 线上探针格（部署后对线上构建复跑）——已全绿（见第六节）
- probe_storage_mode / probe_launch_readability /
  probe_secondary_text_aa / probe_splash_replica /
  probe_bottom_slot_stack 五探针对生产域 ALL PASS。

### 真机格（用户 iPhone 终判）
- **存储模式**：正常模式（非无痕）冷启无「临时会话」横幅；
  Diag SQLITE 行可读（模式判定/再探 attempts 记账）；若再遇
  会话横幅，Diag 中应有定案行与 attempts=N 可归因。
- **开屏五格**：① 冷启全程目检——蓝渐变 + logo 呼吸 + 标语，
  驻留约 2.5s 后淡出；② 减动效开启时即时退出、无呼吸动画；
  ③ ?rescue=1 直达救援面板、不挂开屏；④ 暖启（回前台/应用
  内导航）不重挂开屏；⑤ Diag SPLASH 相位行齐（present /
  ready / exit 带 data=/timeline= 对账）。
- **次级/占位易读性**：浅色下设置页脚、诊断说明、编辑空态
  次级文字易读；搜索框与 sheet 输入占位、图文卡引导文、画廊
  空态文案易读；深色下占位弱于次级文字、不反压。
- **黄框回归格**（上批留格）：无痕/只读横幅与更新条同现时，
  更新条外无黄框、横幅在其上方 8px 处呈现。

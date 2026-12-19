# 存储三支探针红定因（2026-12-12）

状态：证据 · 已修复待合入；整档 verify_live 复跑与真机
> 结论状态：历史证据
终判未报。

背景：2026-12-12 晨对生产戳 4c11c0c052 归档单跑 5 支
待定因探针，probe_dualwatch 绿，存储三支确定性红
（probe_idb_split FAILED 1、probe_storage_mode 7
FAILURES、probe_sqlite_default 等「纯库甲篇」超时）。
本线逐支单跑复现取全量输出定因。

## 共同面结论：探针漂移，非产品回归

种子 8 篇（2026-12-11 demo_studio 纳入）后，存量非空
库冷启幂等追加 demo_mix+demo_studio 两篇，种子日期为
now（`sample_data_at(now)`，main.rs seed_mix_append /
seed_studio_append）。三支夹具的「今日篇」（模式甲篇 /
纯库甲篇）与两种子同落「今天」组，组内 3 篇 >2 触发
既有时间流折叠（main.rs:4512 `total > 2 && !is_expanded`
只显首卡），今日标题被藏。存储机制本身无恙：三支
Diag 决策行全绿（迁移入 SQLite、session idb fallback
attempts=4、recovered、occupied 接管、boot segments
idb_ms=skip、镜像冻结）。

修复口径：探针改锁行为、不改产品折叠语义（时间流
收纳折叠为用户裁定不动面）。标题在场断言/点按前先点
折叠首卡展开各组（同 smoke 已修口径），篇数/基线态
断言认两种子追加。

## 逐支定因与修复

### probe_storage_mode（7 红 → ALL PASS 45 断言）

7 红 = 6 处 titlesPresent + S4 接管（接管判定含
titlesPresent）。S0/S1 前置/S1/S2/S3/S4 第一页标题
断言全因模式甲篇被折叠藏；占用/降级/恢复行全绿，
S4 第二页 occupied 在场、关第一页后横幅仍无，接管
本身成立。修复：titlesPresent 先展开折叠组再断言，
展开上限 6 组、展开后仍缺标题照常判红（负对照保留）。

### probe_sqlite_default（超时死 → ALL PASS 23 断言）

S1「两篇标题在场」红后 `.list-item:has-text("纯库甲篇")`
点击 30s 超时未捕获、探针中途死（:195）。修复：新增
expandFolded 展开折叠组，S1/S3/S5 标题断言与 S2 冷启
再点、S3 救援点按前先展开；S3 点按改认甲篇卡（原点
首卡，种子追加后首卡为种子篇、断言变弱）。S2 镜像
冻结、S3 ?backend=idb 救援、S5 会话降级断言不变。

### probe_idb_split（FAILED 1~3 → ALL PASS 31 断言）

晨间 FAILED 1，本线复现 FAILED 3（③段时序相关）：
②再启 loaded 期望 mig+1=4、实测 5（两种子追加后
5 篇，探针只同步了分条集、漏再启篇数）；③杀页后
n=5=基线 3 篇+两种子、标题基线三篇在首，非混合态，
但 isBase 只认 demo_mix 不认 demo_studio 误判混合。
修复：再启篇数 mig+2；isBase 认两种子各至多一篇
（导入篇目/附件混入仍判混合，负对照保留）；迁移
深相等/顺序剥除两种子且各恰一篇断言。

## 验证层级

单跑、对生产戳 4c11c0c052 归档 dist、本机 Chromium/
WebKit（storage_mode/sqlite_default Chromium，
idb_split WebKit），非整档、非生产域、非真机。产品
代码零改动，只改三支探针。整档 verify_live 复跑待
合流后统一跑；seed_placeholder 导入 toast 红归并行
seed 线，本线未碰导入面。

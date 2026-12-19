# Web 存储模式判定根治（fix_web_storage_mode，2026-12-01）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：现行

分支 `fix/web-storage-mode`（基点 ea7eb390，黄框线尖）。结论先行：正常模式进
「临时会话」横幅的根因不在横幅、也不在 marker，而在模式定案的证据标准——
Unavailable（install 非 handle 步失败）旧形态首次失败即一票定案、整会话降级，
一次瞬时失败即成事实。根治收敛在判定单点 `persist.rs wait_ready`：定案前以
全新 Worker 有界重探（分类每次重估），连续失败才算本启实证失败；隐私签名仍
一次定案（无痕支行为不变）；marker 生命周期补齐两处缺口。**本线未部署**——
与启动页可读性线、开屏复刻线同批 Web 改动，部署次序由主线统一排（见 §六）。

## 一、实报

2026-12-01 16:37 真机截图：正常模式（非无痕）下出现「临时会话」横幅
（session 支文案），并与更新条同槽叠出黄框。黄框已由槽位协调器根治上线
（fix_web_swupd_frame）；本线查横幅本体：正常模式为何进会话回退、模式会不会
粘住不恢复。

## 二、门一 · 普查定因

### 三态进入条件（proven，源码逐行）

底部横幅 `.storage-readonly-banner` 同类名承载三态（main.rs 呈现、persist 置位）：

| 态 | 进入点 | 条件 |
|---|---|---|
| readonly（兼容只读） | `hard_failure_state`（dual） | wait_ready 桥层 Failed（spawn/post/回复形态异常，或 cmd_init 后段 open/renormalize/count 以 Err 回传），或 load_all rpc 失败 |
| ephemeral（无痕支） | `unavailable_state`（dual） | install 非 handle 步失败 + 隐私签名命中：UnknownError 且 msg 含「unknown transient reason」，或 directory 步 SecurityError |
| session（一般支） | `unavailable_state`（dual） | install 非 handle 步失败 + 签名未命中。sqlite 形态同条件走 unavailable 阻断（非横幅） |

分类信号源：storage-worker `classify_install_error` 按 OpfsSAHError 变体取步位
（directory/handle/file/register/unsupported/import/other，另 pool_has_library
开库失败合成 open 步）；主线程只认 step==handle → occupied，其余 → unavailable。

### (a) 正常模式进 session 支的全部路径（proven 为代码路径全集）

install 在任一非 handle 步失败且签名未命中隐私签名，即落 session 支：

- directory 步：OPFS 根/池目录句柄获取失败。无痕的政策性拒绝走 SecurityError /
  transient 话术签名 → ephemeral 支；其余错误名（如本线探针实测的
  TypeMismatchError）在正常模式同样可达。
- file / register / unsupported / import / other 步：池文件句柄、VFS 注册、OPFS
  不支持（旧引擎/非安全上下文，此态每启必现属实证非粘滞）、导入与杂项步位。
- open 步（合成）：探池开库失败（库文件损坏等）整 init 判 unavailable——与
  「存储不可用」语义有差（库损坏 ≠ OPFS 不可用），落点同为降级 + IDB 镜像
  呈现、不丢数据，登记为分类粗粒度残项（§七）。
- **探池放大面**：默认池 init 前最多 3 次探池 install（新名池 + 两旧名候选），
  任一探池非 handle 步失败即整 init 定案——单次 init 的失败面被放大 3 倍，且
  旧候选池的异常与用户实际池无关也会触发降级。
- **接管转轨面**：Occupied 等待中某轮 init 签名变 Unavailable 即转轨退出降级
  （旧 wait_ready 注释自明）。他标签关闭瞬间句柄释放未落定，新 Worker 的
  install 在非 handle 步瞬时失败即被一票定案——本可稍后成功的接管被截断。

### (b) 粘滞性（proven）

- **会话内粘**：SESSION_IDB_ONLY 为会话级原子，进入后本会话不重探（设计如
  此：会话中途切后端会与已呈现数据面分叉）。即一次瞬时失败 = 整会话降级 +
  横幅常驻，与失败是否瞬时无关——这是实报体验的本体。
- **跨启不粘（横幅面）**：marker 从不直接判降级——每冷启必经 wait_ready 重新
  init 实证；marker 只在 Ready 路径作恢复再迁移判据（新于迁移戳 → replace 式
  再迁移后清标记 + recovered 行；旧于戳 → 清 + stale 行）。主路闭合。
- **marker 生命周期缺口两处（本线已补，见 §三）**：① marker 在位而 IDB 无存量
  （run_migration 回 Done{migrated:false}）时旧形态不清不记——其后每冷启重复
  强制判读空转、标记永久滞留无账；② marker 强制再迁移 FallbackIdb（校验不过/
  落盘失败）时 load_state 静默回 IDB 直读，恢复延期无结果行，审计面只见失败
  不见处置。

### (c) 假阳（proven 结构 / 用户那次 unknown）

- 无「陈旧结论假阳」：判定不读 marker、不读缓存结论，每启实证。
- 有「瞬时失败一票定案」型假阳：Unavailable 首次失败即定案、零重探，与
  Occupied 的无限重探待遇不对称；探池 3 倍面 + 接管转轨共同放大。正常模式
  一次 WebKit OPFS 瞬时抖动即整会话降级。
- 支别层面假阳（只影响文案、不影响数据路径，登记不改）：隐私签名是无痕的充
  分证据而非必要证据——正常模式下存储被政策性拒绝（如站点数据被禁）同样
  SecurityError@directory → 判 ephemeral 支，文案称数据不保存而 IDB 实际可
  能可写。任务边界定无痕支行为不动，且两支数据路径同一。
- **用户那次的当次成因：unknown**（无设备 Diag 证据，不臆测）。取证法：设备
  Diag 中 SQLITE 行 `session idb fallback: sqlite unavailable step=… name=…
  msg=…` 即当次签名；若 step 为非 handle 且属瞬时类错误，则与「一票定案」
  结构吻合（inferred，须该行实据）。本线探针注入的同型失败实测签名为
  step=directory name=TypeMismatchError。

## 三、门二 · 根治（persist.rs 判定单点）

改动只在 `rust/apps/web/src/persist.rs`（+179/−17），消费面零补丁：

1. **Unavailable 有界重探**：非隐私签名不再一票定案——`reset_bridge` 全新
   Worker（与接管路径同教训：同实例重试在 WebKit 拿不到已释放状态）+ 400ms
   间隔重探至多 3 次（本启至多 4 次 init 尝试）。每次尝试分类重估：转 Ready
   → 记 `sqlite init recovered after re-probes (unavailable=a failed=b)` 正常
   继续；转 Occupied → 并入接管等待（既有节拍逐字不变）；转隐私签名 → 立即
   按 ephemeral 定案（政策性拒绝重探必同果，保无痕即时性）；连续 4 次
   Unavailable → 以末次签名定案。决策抽纯函数 `unavailable_should_reprobe
   (ephemeral, strikes)`（`!ephemeral && strikes <= UNAVAILABLE_REPROBES`，
   常量 3），单测钉边界。
2. **Failed 一次重探**：桥层失败同口径先以全新 Worker 再探 1 次
   （`init_failed_should_reprobe`，常量 1）再定案 hard_failure；定案行
   `worker init failed: …` 逐字保留，再探行独立记。
3. **attempts 记账**：`WaitOutcome::Unavailable(InstallInfo, u32)` 携本启尝试
   总次数，dual 降级行与 sqlite 阻断行尾各加 `attempts=N`（原行前缀与签名段
   逐字不变）——定案是「经重探的连续失败」还是「隐私签名一次定案」，Diag
   一行可读。
4. **marker 生命周期补口**：marker 在位而 IDB 无存量可恢复 → 清除 + 记
   `session fallback marker cleared: no idb state to recover`；marker 强制再
   迁移 FallbackIdb → 返回前补 warn 行 `session fallback recovery deferred:
   migration fell back to idb load, marker kept`（标记保留待下启重试不变）。
   marker 的重探点由此明确：每个 Ready 冷启必判读，出口恰三条（再迁移清 /
   过期清 / 无存量清），延期有行、滞留无路。
5. 文件头分类注释同步改判（即时沉淀）：删「Unavailable 立即分流」旧述，补
   定案证据口径。

行为等价面：三态文案与呈现条件逐值不变；无痕（隐私签名）仍一次定案、零新
增延迟；Occupied 等待节拍/催促/接管记行逐字不变；健康启动首试成功、零新增
延迟。新增延迟仅在失败路径：真不可用（非隐私签名）定案前多 3 次 init 尝试
+ 1.2s 间隔（init 在坏存储上下文通常快速失败）。

## 四、四维交代（红线第 7 条）

- **实时性**：模式结论每启由当次 init 实证产生；瞬时失败在同启内经重探收
  敛，不再把陈旧的一次失败放大成整会话状态；恢复（再迁移）在首个 Ready
  冷启即执行，不靠 TTL/人工。
- **准确性**：呈现的模式即当次实证的存储真值——定案须连续失败（或隐私签
  名政策性拒绝），禁「可用却判回退」的一票假阳；定案行带 attempts 与签名，
  呈现结论可回溯。
- **完整性**：降级期写入只落 IDB、marker 保证恢复时 replace 式再迁移不丢
  篇；marker 出口三路全清、无永久滞留；数据本体不迁不改格式。
- **可靠性**：重探以全新 Worker 规避 WebKit 句柄状态残留；分类每次重估防
  签名漂移误判；失败回落确定性（重探上限 → 既有分流落点逐字不变）；模式 +
  原因 + 尝试次数 Diag 全程有账（strike 行 / recovered 行 / 定案行 / marker
  四行）。

## 五、门三 · 断言账

- **单测**（persist::tests）：`unavailable_reprobe_decision`（隐私签名任何次
  数不再探 = 无痕负对照面；一般签名 strikes 1/3 再探、4 定案，边界逐值）、
  `init_failed_reprobe_decision`（1 再探、2 定案）。`cargo test -p moment-web`
  120 全过、 `--features sqlite-backend` 122 全过；workspace `cargo test`
  19 套件 0 失败。**负对照实跑**：变异 `<=` 为 `<` → unavailable_reprobe_
  decision 如期红、复原即绿。
- **verify §48**（scripts/verify_rustweb.sh 新增节）：锁决策纯函数与上限常
  量、wait_ready 两臂消费决策且 reset_bridge ≥3 处、WaitOutcome 携 attempts
  且定案行 attempts= 恰两处、marker 四行各恰一处、strike/恢复行在位。全量
  verify 除 §8 外全过（§8 见下差分）。
- **探针 probe_storage_mode.mjs**（新增，run_all_tests + TESTING.md 已登记；
  WebKit 持久上下文、本机 headless 实跑，种库走 IDB 旧全量键既有面）：五场
  景 44 断言 **ALL PASS**——
  - S0 健康正对照：种库首启 migrate ok + load source=sqlite memos=3、无横
    幅、三篇在场；
  - S1 定案负对照：注入池目录同名文件（实测签名 step=directory
    name=TypeMismatchError）→ strike 1/3 行在场、定案行 attempts=4、session
    横幅（非无痕文案）、marker 落 IDB kv、数据面 IDB 三篇在场；
  - S2 粘滞负对照：撤面冷启 recovered 再迁移行、load source=sqlite、横幅消
    失、marker 已清；
  - S3 瞬时吸收：见 strike 行即撤面 → `sqlite init recovered after
    re-probes (unavailable=2 failed=0)`、同启完成迁移、无横幅、无定案行；
  - S4 多标签：第二页 occupied 阻断（Diag 行 step=handle
    name=InvalidStateError）、无只读/会话横幅、关第一页后自动接管。
  - **探针对旧码负对照实跑**：以基线 persist.rs 构建 dist 同跑——S1
    attempts/strike 两红、S3 五红（无 strike、瞬时失败即定案出横幅 = 实报
    缺陷复现），共 7 红全在判别断言；S0/S2/S4 旧码同绿（回归守恒面）。
- **邻居与差分留账**：probe_bottom_slot_stack 对本线 dist ALL PASS。
  probe_state_resilience 本机跑 13 红、全为「韧性丙篇列表可见」同形（含无污
  染 S0）；以基线 dist 同跑 S0 同红、且红面随跑次漂移——判为本机回归环境
  本轮系统性问题（与主线在案的 box 回归环境系统性红留账同型），非本线引
  入；合流时以 box 全量回归复核为准。
- **verify §8 体积项归因**：本线 dist wasm 4,271,548 B 超预算 4,261,111 B；
  同 worktree 以未改基线源码重建为 4,267,618 B（同超预算），本线实增
  +3,930 B（0.09%）；同源码在另一 worktree 构建为 4,235,810 B——跨 worktree
  路径串长差致约 32KB 构建方差，§8 红为环境方差非本线引入，预算口径以
  box/CI 构建环境复核为准。

## 六、部署与判读序

**本线不自行部署**（主线协调注记 2026-12-01）：另有启动页可读性线
（fix/web-launch-readability）与开屏复刻线同基点并行，部署次序由主线统一
排，避免后部署者以旧基线归档覆盖先行修复。本线落码、验证、报告、推送照常
完成，部署待主线排序时按 Web 线惯例执行（钉版构建 → 归档 → staging 注入
__APP_CONFIG__ 并实读线上 index 核 ×1 → verify_live LIVE==ARCHIVE → 线上
探针 probe_storage_mode 复跑）。

**节号撞号提请**：可读性线已占 verify §48（其锁），本线同编 §48——合流时
按 §45/§46 先例，后合流一节顺延为 §49、锁值与判据不动。

判读序（部署后）：
1. 真机正常模式冷启：无任何存储横幅（终判格）。
2. Diag SQLITE 行可读：`backend mode=dual source=…`、`load source=sqlite
   memos=N` 在账。
3. 若再现降级：定案行应带 attempts 与 step/name/msg——attempts=4 且签名为
   瞬时类即知是持续性故障而非抖动；attempts=1 且为隐私签名即无痕/政策性
   拒绝。用户那次的当次签名亦可由此回溯（若设备 Diag 环内尚存当日行）。

## 七、残项登记

- open 步分类粗粒度：探池/开库失败（库损坏等）合成 open 步判 unavailable，
  与 OPFS 不可用同落点。呈现不丢数据（IDB 镜像面），是否细分为独立姿态
  （如库损坏专属修复引导）留后续裁。
- 支别假阳：政策性拒绝的非无痕场景会判 ephemeral 文案支（§二 (c)），数据
  路径无差，仅文案可能与实情（IDB 可写）不符；动它须先有可区分无痕与站点
  数据被禁的实证信号，未在本线臆改。
- 双标签理论分叉面：一标签已降级（IDB 写）后另一标签新开且 SQLite 可用
  （需前者失败为单上下文瞬时型）时，两面并发写不在独占口径内——现行独占
  以池句柄互斥为界，此形态要求前者失败与池占用无关且后者恰在其降级期内
  打开，未见实证，登记备查。
- 原生侧：原生自有 rusqlite 直连路径，无 OPFS/install 分类面，会话降级形
  态不存在——无同型问题可登记（形态不存在，非未查）。

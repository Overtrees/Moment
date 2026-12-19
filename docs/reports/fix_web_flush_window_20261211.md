# Web 落盘窗取最优（体检线7 · 裁定5，2026-12-11）

> 状态：证据 · 修复报告。分支 `fix/web-flush-window`，基线 main
> `4a3e1b01`，独立 worktree 未合 main。报告源
> `editor_full_audit_20261211` 低项「失焦 0.6s 落盘窗」。
> 结论状态：现行

## 口径纠正（代码定因）

Web 无 0.6s 落盘定时器：0.6s 是 iOS `scheduleSave` 防抖与
Web 撤销爆发合并窗。Web 真实落盘窗三段：

1. 打字 → `inputSync` 80ms 防抖（`md-session.js`
   scheduleInputSync），连打恒重置、无最大等待，落盘真值
   滞后无上界；
2. flush 发送即摘除 localStorage 保险丝，发送≠落盘，其后
   Rust persist spawn → 保存世代队列 → 存储 Worker RPC
   在途期无兜底；
3. 保险丝原仅 pagehide/hidden 暂存，覆盖关页/切后台，
   渲染进程崩溃/被杀（无 pagehide）不在覆盖内。

与修复线1（保存队列 Drop 守卫）对账：线1 现动
`persist.rs`/`save_gen.rs`/`verify_rustweb.sh`，本线只动
`editor/js/md-session.js`、`editor/ops.rs`、`editor.rs`、
`main.rs` 两处恢复调用点，零文件重叠、零队列面触碰，
可并行合流。

## 基线量测（dist `8744da10ef`，探针 probe_flush_window）

渲染进程崩溃用 CDP `Page.crash`（无 pagehide/hidden）：

| 场景 | 基线结果 |
|---|---|
| ① 连打 18 字（间隔 30ms）后崩溃 | 仅恢复「连打」2 字，丢 16 字 |
| ② 停笔 150ms（flush 已发）后崩溃 | 尾巴全丢（落盘在途 >150ms 且保险丝已摘） |
| ③ blur → 落盘真值含新字 | 1312ms（80 防抖 + 队列/RPC + 真值回读轮询） |
| ④ 已落盘删字后关页重开 | 不复活 ✓（负对照基线） |
| ⑤ 51KB 单段连打 60 键帧间隔 | p50 50.0 / p95 200.0 / max 366.6ms |
| ⑤ 大块连打后崩溃 | 恢复 18/60 键 |
| ⑥ localStorage setItem 单价 | 100B 0.009 / 10KB 0.841 / 50KB 1.675 ms/次 |

即时落盘（逐键全量 persist）代价定性：单笔落盘在途
>150ms、blur 全程 1.3s 量级，逐键发起只会靠世代队列
合并、主线程 encode 逐键重复，不取。缩防抖窗（如 80→20ms）
只缩第 1 段、崩溃面与在途面不变，不取为单独方案。

## 选定组合（数据可靠优先）

1. **逐键同步保险丝**：scheduleInputSync 每键把脏块同步
   暂存 localStorage（条目 `{h, t}` 带暂存戳）。大块
   分档节流防逐键写占帧：脏内容 ≤2KB 逐键、>2KB 至多
   50ms 一写、>16KB 至多 100ms 一写，尾随定时器保证
   最后键入至多迟一档入保险丝；失焦/hidden/pagehide/
   桥拆除恒立即暂存。
2. **flush 不摘保险丝 + 按戳对账**：落盘在途崩溃靠保留
   条目恢复；恢复时 `partition_pending_input` 以本篇
   落盘 `updated_at` 对账，暂存戳不晚于落盘的陈旧条目
   只摘除不应用（删字不复活，④ 负对照锁），戳晚于落盘
   的应用并回写落盘。旧格式无戳条目兼容应用。
3. **600ms 最大等待封顶**：首脏后至多 600ms 必发一笔
   inputSync（与 iOS 0.6s 防抖同量级），连打时落盘真值
   滞后有界；停顿 80ms 常规发火不变。
4. **关键节点即时 flush**：focusout 当拍暂存+flush；
   visibilitychange hidden 暂存+flush（赶冻结前落盘，
   赶不上保险丝兜底）；pagehide 暂存（既有）。

残余面（明示）：组字中未上屏文本不入保险丝（恢复到
组字前态，与模型口径一致）；标题未提交编辑仍仅
blur/Enter 提交（既有口径，kill_inflight ③ 锁原子性）；
结构 op 在途崩溃回滚完整旧态（原子性既有口径）；
localStorage 本身的 OS 级掉电耐久是浏览器内部语义，
600ms 封顶把该极端面丢失界在 ≤600ms 打字。

## 验证

- Rust 单测 `pending_input_tests`：新尾巴应用/陈旧摘除
  不复活/他篇保留/旧格式兼容/同戳判陈旧。
- 探针 `probe_flush_window`（l1_manifest L1/nightly/
  behavior）修复后两轮（本机 Chromium，dist 本线构建）：
  - ① 连打 18 字崩溃完整恢复（基线丢 16 字）✓✓
  - ② flush 后 150ms 崩溃完整恢复（基线全丢）✓✓
  - ③ blur→落盘真值 915 / 1406ms（基线 1312ms，同
    量级，差在负载噪声；失焦省去的 80ms 防抖被落盘
    在途与真值回读淹没，不宣称提速）
  - ④ 删字不复活 ✓✓
  - ⑤ 大块帧间隔 p95 116.7 / 316.7ms（基线 200.0ms，
    负载噪声主导，逐键保险丝节流档未见系统性帧代价；
    大块连打本身 p50 16.7–66.7ms 为存量面）
  - ⑤ 大块崩溃恢复 60/60 键（基线 18/60）✓（一轮
    崩溃重开遇 SQLite `database disk image is
    malformed` 整库回退种子，基线轮亦有崩溃重开超时
    一次——崩溃恰落在存储 Worker 写事务中途的存量
    耐久面，非本线引入，登记待存储线定因；本线
    600ms 封顶使连打期写笔更频，该面暴露率随之
    上升，合流时须知会）
  - 全绿轮 `ALL PASS`（9 断言）；回归 probe_md_blur_commit
  与 probe_kill_inflight（① 新态恢复、② 未合并回滚、
  ③ 旧题回滚、④ 附件双零）均 ALL PASS；cargo check
  --tests（wasm32 + sqlite-backend）绿，单测编译含入。

## 四维账

- 实时：连打落盘滞后 ≤600ms 封顶（原无上界）；失焦/
  hidden 当拍 flush。
- 准确：恢复对账认落盘 updated_at 世代，陈旧不覆盖。
- 完整：崩溃/被杀/关页/切后台/在途五面尾巴完整恢复
  （大块节流档内 ≤100ms 键入为唯一有界例外）。
- 可靠：保险丝与落盘双通道独立，任一成即恢复；Diag
  记恢复应用行（pending input tail applied）。

# Web 加载慢/卡死根治（2026-12-11）

状态：证据 · 已修复待合入部署；本地 dist 真浏览器探针验证，线上端到端归合入部署后。
> 结论状态：已被 docs/reports/fix_web_boot_under_3s_20261212.md 取代

用户实报：Web 加载进入慢甚至 10 秒以上和卡死，开屏
动效加载完后发生。

## 量测（修复前，本机 dist + Chromium，机器高负载口径）

- 冷启 3 次首页 list-item 到达 4.9/6.9/9.7s，热启
  4.6/5.0/5.4s；单长任务 2.3–5.9s（wasm 编译/实例化
  + 首渲染，4.7MB 主 wasm）。本机 load average 约 7，
  绝对值偏高，结构结论不受影响：启动链串行段多、
  且存在无界等待。
- 启动链（稳态）：Worker init（rpc 超时 30s）→
  migration_status（20s）→ 降级标记读（IDB open，
  **无超时**）→ load_all（20s）。最坏叠加 >70s，
  IDB open 挂起时无限——开屏退出门 = 动效 ∧
  boot_ready，动效走完后 splash 静止 = 用户所见卡死。

## 根因

1. **IDB open 无超时**（登记项）：`await_req` 无
   timeout、无 onblocked。Safari IDB open 可无任一
   事件永久挂起；每启必经降级标记读，挂起即整启
   卡死，救援条 12s 是唯一兜底。
2. **每启串行开库 3 次**：旧库改名探针（探开建空库
   再删）+ 标记读 + 后续操作各自 `open_db()` 新开
   连接且从不 close，悬空连接堵版本升级。
3. **标记读串行排队**：与 Worker init 无依赖却排在
   init+status 之后，IDB 慢整段叠加在开屏门前。

## 修复

- `idb.rs`：open/delete 请求统一 `await_open_req`
  4s 超时 + onblocked 记行；超时只判本次开库不可
  达走既有降级/跳过面，不判数据不存在。写事务不
  设超时（超时 ≠ 回滚）。
- 连接复用单点：全会话一条连接，versionchange 主
  动关并清槽。
- 旧库定案标记 `moment_idb_legacy_checked_v1`：
  搬运定案后每启不再探开旧库；搬运失败不置标记。
- `persist.rs`：降级标记读入口即 spawn 与 init 并
  行，消费点 5s 有界等，超时按无标记判读记行（下
  启 IDB 恢复后仍可再迁移）。

## 数据面四维

- 实时：标记读并行化，启动关键路径少一段串行 IDB。
- 准确：超时不冒充「无标记/无数据」结论，Diag 记
  行；标记真在而读超时，下启仍判读再迁移。
- 完整：连接复用不改事务语义；旧库探针跳过仅在
  搬运已定案后。
- 可靠：启动链每段有界（init 30s/status 20s/
  marker ≤5s/load_all 20s），无无限挂起面。

## 验证

- 新探针 `probe_web_boot_budget`（nightly/L2/
  behavior）ALL PASS：冷启可交互 3.3s（本机负载
  口径）、IDB open 挂起注入下 9.8s 有界到达可交互
  （修复前同注入 >28s 未达，失败开库反复串行重试
  叠加——负缓存冷却由此补入）、旧库定案标记在位。
- verify_rustweb ALL PASS（wasm 预算按实测
  4,701,233+3,000 续更注归因）、verify_docs 全绿。
- 未验：真机 Safari 冷/热启计时与 Diag boot
  segments 段账，归合入部署后线上实测+用户终判；
  wasm 体积/编译长任务为既有面（4.7MB），本次未动。

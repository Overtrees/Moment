# Simular Box 退役口径落文：现行层机位表述清点与改判

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

> **文档元信息**：状态【证据】· 适用端【双端】· 最近核对 2026-12-02
> 定位：机位改判的盘点与处置账（一次性执行记录）。
> 事实源：机位现行口径以 `DEVELOPMENT.md` 三与 `docs/WORKFLOW.md` 2.2 为准，本文只记处置过程；更新触发：不回改。

## 一、裁定与口径

用户 2026-12-02 裁定：Simular Box 退役、不再充值，浏览器全量 / 回归 /
冒烟统一由 InstaBox **tree** 接替，为唯一常规机位。落文口径：现行层
凡以 Simular Box（或含混的「box」）为在用机位的表述逐处改判为 tree；
Simular Box 只允许以「已退役（2026-12-02）」注记形态出现在沿革 /
证据层；历史记述不改史实。

## 二、盘点与逐处处置

全仓 `grep -i simular` 共 29 行：现行层 6 行、证据层 23 行
（`docs/reports/`）。另对现行层做裸「box」机位复查，补出 4 处。
处置如下：

### 现行层——改判（9 处）

| # | 位置 | 原表述 | 改判 |
|---|---|---|---|
| 1 | `CONTEXT.md` 红线速查 | 浏览器全量归 box | 浏览器全量归 **tree** |
| 2 | `PLATFORM.md` 盘点表·测试与验证 | box 全量探针 | **tree** 全量探针 |
| 3 | `docs/WORKFLOW.md` 3.9 | run_all_tests（在 tree / box 上跑） | （在 **tree** 上跑） |
| 4 | `docs/WORKFLOW.md` 2.2 | tree 不是 Simular Box（另一台机器，勿混称） | 改沿革注记：Simular Box 已退役（2026-12-02）、统一由 tree 接替 |
| 5 | `DEVELOPMENT.md` 三 | tree 是 InstaBox 机器、不是 Simular Box，旧称呼作废 | 原 Simular Box 已退役（2026-12-02），旧称呼作废 |
| 6 | `DEVELOPMENT.md` 6.2 教训 10 | 该面以 box WebKit 为主验口径 | 以 **tree 上 WebKit** 为主验口径 |
| 7 | `DEVELOPMENT.md` 6.2 教训 10 | 不以日志或 box 绿推断已修 | 不以日志或探针绿推断已修 |
| 8 | `DEVELOPMENT.md` 6.2 教训 6 | 现象：box 端口被其他线的服务占用 | 现象中性化：跑探针的机器端口被占用（教训本体不变，不以退役机名作现行指称，也不虚构为 tree 实测） |
| 9 | `.github/workflows/moment-rust-web.yml` 头注 | 仍走本机/Simular Box 的 run_all_tests.sh | 仍走 **tree** 机的 run_all_tests.sh（附退役注） |

### 现行层——补对照说明（1 处）

- `TESTING.md` 〇运行口径：新增执行机位段——全量在 tree 执行（指针
DEVELOPMENT 三 / WORKFLOW 2.2）；矩阵各行带日期的历史登记中
的「box」指当时在用的 Simular Box（已退役 2026-12-02），历史
登记不回改、按此对照读。矩阵正文的 dated 登记（2026-11-24/25
的 box 测试树、box WebKit 复现矩阵等）属当时史实，逐字保留。

### 历史 / 证据层——保留不改（逐项判据）

| 位置 | 处置 | 判据 |
|---|---|---|
| `docs/reports/` 23 行（release_0.9.89–92、fix_home_scroll_perf、feat_web_recycle_bin 等） | 保留 | dated 证据层，记当时实跑机位，改即改史实 |
| `docs/retrospect-2026-11-21-27.md` 测试体系条 | 保留 | 文件头已标「正文不回改」；该分工在所述区间（11-21→27）属实 |
| `rust/apps/sqlite-spike/SPIKE_REPORT.md` | 保留 | 文件头已标「历史证据…不回改」；Simular Box Chromium 为当时实测环境 |
| `rust/apps/web/src/editor/title_controller.rs` 代码注释 | 保留 | 注释记的是量测出处（capW=191 对 avail=189 实测于 Simular Box），改写机名即伪造出处；非机位口径表述 |

## 三、一致性对账

- 红线总册 R22（`DEVELOPMENT.md` 第〇章）此前已由红线交接线统一为
「全量回归/冒烟默认 tree 机器，本机兜底」，与本次裁定一致，未动。
- `DEVELOPMENT.md` 三「全量回归归 tree」与 WORKFLOW 2.2 机位节
本已是 tree 口径，本次只清其 Simular 辨名注脚、改沿革形态。
- PLATFORM 三问盘点表除测试与验证行外无机位条目；文档结构规范
（DEVELOPMENT 七）无机位条目，均无需同步。
- 仓外面对账（不在本线改动面，仅记）：主线工作区 `~/AGENTS.md` 与
`~/MEMORY.md` 的测试分工条已由主线同步为 tree 接替口径。

## 四、复查账（现行层零残留）

改后复跑 `grep -rni simular`（排除 `.git`/`target`）：现行层命中
仅剩退役注记形态 4 处（WORKFLOW 2.2 沿革、CI 头注、TESTING 对照
说明、DEVELOPMENT 三退役注），无一处以 Simular Box 为在用机位；
裸「box」机位复查（CONTEXT / PLATFORM / WORKFLOW / DEVELOPMENT /
TESTING）除 `instabox-tree` 连接器名与 TESTING 对照说明外零命中。
`scripts/verify_docs.sh` 五项全绿（见提交账）。

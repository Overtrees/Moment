# Web 部署（2026-12-07）：MD 预览 P1/P2/P3 十项整改

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-07
> 结论状态：历史证据

0.9.127 的 Web 半边随本轮 MD 整改同批上线。生产戳 **f900a221d2**
（前戳 `8af50a7820`，部署前线上 deployment `f4e5c7ef`）。

## 1. 构建账

- 构建树 = `main` HEAD **9e90614**（`e00e3c9` 入口③撤销 + `9e90614`
  MD 整改批），工作树干净。
- 口径：`MOMENT_SQLITE=1`（build.sh 默认即 1，仍显式传入）+ release
  profile；`cargo run -p moment-gen-index -- --check` 生成门通过。
- 产物：dist **28 文件 / 7,305,120 B**（干净版）；主 wasm
  **4,387,103 B**，`moment-web.6a55407e0d.js`；sw `VERSION =
  f900a221d2`，与 wasm md5 `f900a221d2386f7994ad34fd698560ff` 前 10
  位一致（戳的定义）。
- 归档：`releases/f900a221d2/`（28 文件，干净无 key）。

## 2. 门禁账

- `scripts/verify_rustweb.sh`：**ALL PASS**，✗ 计 0（含 §83/§84 MD
  双态两节；入口③撤销后的 `--editor-top-inset-right` 三处锁、
  `__mnOpenMdMenu` 桥面移除均已随源码同步）。
- `cargo test --workspace`：26 组全绿（此前同树复跑，本批未再改源码）。
- 部署前 index 与线上逐字节比对：除 wasm 名外**完全一致**——线上
  基线确为 0.9.126 形态，本批为纯前进、无夹带。

## 3. 部署账

- staging = dist 副本 + 注入线上 `__APP_CONFIG__` 块（**127 B**、
  同锚点 `MN-APP-CONFIG:INJECT`、与现网逐字节同形）；注入后 index
  74,963 B，与现网同长。
- 直传 canopies-moment production：**28 文件、16 增量上传 / 12 已在位**，
  deployment **b9863b4a.canopies-moment.pages.dev**；canonical 由
  `f4e5c7ef` 切至 `b9863b4a`。
- 部署后 staging 销毁；仓库与归档保持无 key 干净版（归档
  `QWEATHER_API_KEY` 命中 0）。

## 4. verify_live

| 项 | 证据 | 结论 |
|---|---|---|
| 主域切版 | `canonical_deployment` = `b9863b4a`（env production），首页引用 `moment-web.6a55407e0d.js` | ✓ |
| LIVE == ARCHIVE | 线上 index 与归档 index 去 config 行后 diff 为空；wasm 双侧 4,387,103 B；`lang/zh-CN.json` 30,246 B、`lang/en-US.json` 31,756 B 逐值同 | ✓ |
| 全量可达 | 28 文件逐个实测：26×200，2×308（`/index.html`→`/`、`/storage-worker/index.html`→目录尾斜杠，Pages 规范重定向，非缺件） | ✓ |
| config 在位 | 线上首页 `window.__APP_CONFIG__` 命中 1，键值与部署前一致（未打印） | ✓ |

## 5. 线上实证（直打生产域，临时探针不入库）

`probe_p3`（zh-CN，生产域）：Callout 题头 `笔记`、价格段
`.math-inline` 计 0、`a == b == c` 段 `.moment-highlight` 计 0、
正对照 `==重点==` 计 1、行末 `\` 字面 0 且 `innerText` 两行、
`$5 和 $6` 原文完整。**ALL PASS（5/5）**。

同批三项仓库探针（`probe_md_bistate` / `probe_md_todo_toggle` /
`probe_slash_anchor`）在本机 dist 上已跑：前两者 ALL PASS；
`probe_slash_anchor` 38 绿 6 红，与
`probe_drift_rootfix_20261206.md` §103 既有 6 红逐项一致，非本批引入，
本批未代改。

## 6. 环境与替代（不改仓库）

- `wasm-opt`：本机用 npm 包（binaryen 132）经 `WASM_OPT` 显式传入；
  构建机钉版 133 不变。
- `blake3`：本机以 `pip3 install --break-system-packages` 补入。
- 部署器：仓内 `scripts/deploy_api.py` 的 surrogate 分支依赖
  `/opt/muse/.../dynamic_credentials.py`（本机无），本次以同逻辑临时
  副本直连 CF API（`CF_API_TOKEN` 环境变量；未落盘、未入仓）。构建机
  仍走仓内单源脚本，行为等价。
- `verify_live` 无独立脚本，以「canonical + 逐文件尺寸/可达 + index
  diff」三项替代执行，判据与历史批一致。

## 7. 数据四维交代

- 实时性：部署字节即归档字节（同一次 dist 复制），部署后立即抓线上
  逐值对账；实证探针直打生产域。
- 准确性：戳由 wasm md5 派生，与 sw VERSION 双值一致；index 差异
  仅 config 注入行与 wasm 名，无其他漂移。
- 完整性：28 文件全量核对；两项 308 有明确规范解释；6 红探针有既有
  账可溯、未混入本批结论。
- 可靠性：部署前门禁 ALL PASS；部署前后 canonical 双记录，可回滚至
  `f4e5c7ef`；staging 用后即毁，密钥未入仓。

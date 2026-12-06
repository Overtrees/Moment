# CI 红定因与根治（0.9.69 推送后）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


## 一、现象与取证约束

- e420a91（0.9.69 收口）推送 main 后，用户报 CI 红。触发 CI 的工作流为 `.github/workflows/moment-rust-web.yml`（push main 且路径命中 rust/** 等），五步：cargo test → cargo install wasm-bindgen-cli 0.2.130 --locked → `rust/apps/web/build.sh` → `scripts/verify_rustweb.sh` → `scripts/verify_docs.sh`。
- 主线侧读日志通道双断：PAT 调 REST 读端点回 401、GitHub 连接器 OAuth 刷新回 400，无法直读 GH 失败日志。本线改走原样复现定因：pristine 基线 + 逐步原样跑，以首个红 step 为据。

## 二、复现（pristine e420a91，tree）

- 基线快照取本地仓 git archive e420a91（tgz md5 前缀 1987327f），在 tree 全新目录 /var/tmp/ci/repro 解压运行，与 tree 旧克隆（HEAD 9c73f6c、大量累积漂移）完全隔离。
- 两套工具链口径：tree 现行 rustc 1.99.0（生产构建口径）；另以独立 RUSTUP_HOME 安装当日 stable 实证为 rustc 1.100.1（2026-11-25 构建）作 GH 口径。clang 19、wasm-bindgen 0.2.130 两口径同。
- 结果矩阵：

| step | rustc 1.99.0 | rustc 1.100.1（GH stable） |
|---|---|---|
| cargo install wasm-bindgen-cli --locked | 预装同版（等价） | ✓ exit 0 |
| cargo test | ✓ 159 passed / 0 failed | ✓ exit 0 |
| build.sh | ✓ 主 wasm 4,214,431 B | ✓ 主 wasm 4,247,489 B |
| verify_rustweb.sh | ✓ 179 项全过 | ✗ exit 1（唯一红，见三） |
| verify_docs.sh | ✓ | ✓ |

## 三、定因

- proven：红 step 为 `scripts/verify_rustweb.sh` 第 8 节体积门，失败原文「wasm 体积 4247489 B 超预算 4220151 B」，超 27,338 B；同批其余 168 项全过，dist 总体积门两口径均过。
- proven：同源码仅换编译器，主 wasm 由 4,214,431 B 涨至 4,247,489 B（+33,058 B / +0.78%）——纯 rustc 1.99.0 → 1.100.1 代码生成漂移，无代码体积回归（本批合并内容在 1.99.0 口径下与生产构建同尺寸）。
- proven：WASM_BUDGET=4,220,151 按 1.99 口径实测逐笔续加标定（标定史见第 8 节注释），对当前源码裕量仅 5,720 B（0.14%），小于一次编译器小版本漂移量。CI 工具链浮动 stable 与绝对字节预算口径不相容，是本次误红的机制根源：门禁量到的不是代码变化，而是量尺本身在动。
- inferred（强）：GH 实际红 step 即此第 8 节。GH 日志不可读（见一），但 GH 当日 stable 经 rustup 元数据实证为 1.100.1，且 GH 等价条件下全序唯一红点在此，余步在两口径下皆绿、无其他候选失败点。终判待用户在 GitHub 页面确认（见留账）。

## 四、根治（不动门禁、不放宽预算）

- `.github/workflows/moment-rust-web.yml`：dtolnay 工具链由浮动 stable 改为钉版 1.99.0，与生产构建（tree）同尺；yml 内附注释写明钉版理由与升级规约——升级工具链须与按第 8 节口径重定体积预算同笔 deliberate 变更，不许只改版本号。
- `scripts/verify_rustweb.sh`：第 8 节注释沉淀本定因，预算常量一字未动；断言、预算、step 无一删减或放宽。
- 未采方案：① 按 1.100.1 实测重定预算——等于用预算吸收编译器漂移，门禁自此量不出真实体积回归，弃；② 仓库根放 rust-toolchain.toml 全仓钉版——影响面及于 tree 本地全部 rustup 流程（含 storage-worker 与 iOS FFI 构建路径），超出本红范围，留作将来工具链升级时一并 deliberate 评估。

## 五、复跑（修复树 pristine，钉版口径）

- 修复笔 3b8d7d9（本报告并入后以收口笔为准）的 git archive 快照（tgz md5 前缀 5606688a）在 tree 全新目录 /var/tmp/ci/repro3、rustc 1.99.0 下全序复跑：cargo test exit 0；build.sh exit 0；`scripts/verify_rustweb.sh` exit 0（179 项全过，第 8 节 wasm 4,214,431 B ≤ 预算 4,220,151 B，与首轮 1.99.0 口径逐字一致）；`scripts/verify_docs.sh` exit 0。

## 六、留账

- 推送受阻（2026-11-28 落笔时）：修复两笔（3b8d7d9 + 本报告笔）已在本地 main 快进待推，但钥匙串 GITHUB_TOKEN 被 GitHub 拒（git 与 REST 均回 Invalid username or token / Bad credentials；提取值经长度与全等核验无误、非提取错误），连接器 OAuth 刷新同断（400）。按 PUSH.md 红线不换通道、不自生成令牌：待有效 PAT 到位后推送本地 main（远端现状因三通道皆断无法核读，e420a91 是否已在远端亦待恢复后核对）。
- CI 实际转绿待用户在 GitHub 页面终判：推送落地后 GH 将以钉版 1.99.0 重跑，主线读端点未恢复前无法代核。
- 工具链升级路径已固化在 workflow 注释：改钉版号 + 按当时实测重定第 8 节预算，同笔提交并同步两处注释。
- tree /data 使用率 94.4% 为存量环境告警，与本红无关，仅登记。

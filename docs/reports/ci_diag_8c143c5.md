# CI 定因：moment-rust-web 在 8c143c5 Run failed（2026-11-29）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


## 结论（一句话）

CI 红的根因**不是体积门、不是代码/测试缺陷**，而是 `scripts/verify_rustweb.sh` 第 20 节「Diag 当天环双端容量同值锁」的原生侧取源在上帝文件拆分 B4 后未改指：脚本仍从 `MomentApp.swift` 提取 DiagLog 当天环上限，而 DiagLog 已整段迁至 `MomentDiag.swift`，提取为空 → 两行假红 → job 失败。锁定的口径值（2000）两端都在、逐值未漂移。已按仓库改指惯例修复（锁值不变、注沿革），本机同版复跑全绿。

## 触发与背景

- GitHub 邮件（2026-11-29 12:04 UTC）：`moment-rust-web` 在 main 的 `8c143c5`（0.9.75 合流提交）上 Run failed，job `test-build-verify`，用时 2 分 50 秒，2 条 annotation。
- GitHub 账号自 2026-11-28 晚被 flagged、Actions 曾被用户级禁用；本次 run 是拆分链（B1–B14，2026-11-29 落地）之后的第一跑，故拆分引入的陈旧取源此前没有任何一跑能暴露。
- 用户 2026-11-29 授权选项 (b)：CI 定因线改靶 8c143c5、本机按 workflow 原样复跑定位首红 step；原定因目标 pristine e420a91 作废。
- GitHub 读路仍断（PAT 401 / OAuth 400），annotation 原文未取得；本定因以本机同版复跑为据（见证据等级）。

## 复跑口径

- 干净 worktree `~/workspace/Moment-cidiag`，checkout `8c143c5`，分支 `fix/ci-diag-8c143c5`。
- 工具链显式 `RUSTUP_TOOLCHAIN=1.99.0`（与 workflow 钉版一致；本机默认 stable 已漂 1.100.0，未用），wasm32-unknown-unknown target 在位。
- 命令与 workflow 逐字对齐。本机差异两处，均不影响判定：
  1. `cargo install wasm-bindgen-cli --version 0.2.130 --locked`：本机已装同版，cargo 输出 `Ignored package ... is already installed`，二进制版本实测 0.2.130，视为该 step 等价满足（CI 干净 runner 为实编译安装）。
  2. 本机经 symlink 复用主仓 target 缓存（构建产物字节与缓存位置无关；主 wasm 字节数与生产部署实测逐值相等，见下）。

## 逐 step 结果

| # | workflow step | 本机复跑结果 |
|---|---|---|
| 1 | actions/checkout@v4 | 等价（worktree @ 8c143c5） |
| 2 | rust-toolchain 1.99.0 + wasm32 target | ✓ 在位（rustc 1.99.0 b940084d7） |
| 3 | Swatinem/rust-cache@v2 | CI 专属，本机以等价缓存复用替代 |
| 4 | `cargo test`（rust/，core + storage） | ✓ **PASS**：17 个测试套件、167 passed / 0 failed |
| 5 | `cargo install wasm-bindgen-cli 0.2.130 --locked` | ✓ 等价满足（同版已装） |
| 6 | `bash rust/apps/web/build.sh` | ✓ **PASS**：`dist ready: 6.9M (wasm 4258809 B)`，storage-worker 段齐全 |
| 7 | `bash scripts/verify_rustweb.sh` | ✗ **FAIL（首红 step）**：193 ✓ / 恰 2 ✗，见下 |
| 8 | `bash scripts/verify_docs.sh` | ✓ PASS（exit 0；孤儿报告 58 份为仅警告项）。CI 中此 step 在 step 7 失败后被跳过，未实际运行 |

## 首红 step 与错误原文

step 7 `verify_rustweb.sh` 第 20 节，全 run 仅此两行失败：

```
✗ 原生 DiagLog 当天环上限应为 2000（现 ）
✗ Diag 当天环双端容量漂移（Web 2000 ≠ 原生 ）
```

两行失败与邮件所报「2 条 annotation」数目恰合（对应关系为 inferred，见证据等级）。

同 run 其余关键门全绿，其中头号嫌疑 §8 体积门：

```
✓ wasm 体积 4258809 B ≤ 预算 4261111 B
```

本机以 1.99.0 构建 8c143c5 源码所得主 wasm = **4,258,809 B**，与 0.9.75 生产部署实测逐值相等，余量 2,302 B——体积门未触顶，嫌疑排除（proven）。

## 定因（机制）

第 20 节的原生侧提取（修复前）：

```bash
NATIVECAP=$(grep -oE 'today\.count > [0-9]+' "$ROOT/rust/apps/ios/app/MomentApp.swift" | ...)
```

- DiagLog 当天环裁剪点现位于 **`MomentDiag.swift:681`**：`if today.count > 2000 {`——值在位、未漂移。
- `MomentApp.swift` 中 `today.count` 出现次数为 0：上帝文件拆分 **B4（fbcac00）** 已把诊断管线整段迁至 `MomentDiag.swift`。B4 当时改指了 `verify_ios.sh` 的同锁取源（其脚本内有明注「DiagLog 迁 MomentDiag.swift，取源改指 $DIAG」），但**跨树锁 `scripts/verify_rustweb.sh` 这一行漏改**——与拆分链中其余跨面改指同型，唯此一处遗漏（全脚本对 `MomentApp.swift` 的引用仅此一行，其余跨树锁取源均命中、在位全绿）。
- 该锁设立于 Diag 扩容笔（26bfc01，300→2000）时，当时 DiagLog 尚在 `MomentApp.swift`，取源无误；B4 迁段后静默失效，又逢 CI 被禁而无人跑，直到 8c143c5 这一跑才暴露。

## 证据等级

- **proven**：首红 step 为 verify_rustweb §20、错误原文两行；§8 体积门通过（4,258,809 ≤ 4,261,111，与生产逐值相等）；cargo test / build.sh / verify_docs 三 step 本机同版全过；定因机制（取源文件已迁、值在新文件逐值在位、旧文件零命中）。
- **inferred**：两行 ✗ 与邮件「2 条 annotation」一一对应（GitHub 读路断、原文未取得；全 run 失败行恰为两行且别无失败，数目与位置均吻合）。CI 总时长 2 分 50 秒与「死于 verify_rustweb」不矛盾（GH runner + 热缓存下前序 step 可在此内完成），仅作旁证。
- **unknown**：annotation 原文逐字（待 GitHub 读路恢复后可复核，不阻塞本定因）。

## 修复（本线落码）

分支 `fix/ci-diag-8c143c5`，提交 `21773e3`（单文件、单行改指 + 沿革注）：

- `scripts/verify_rustweb.sh` §20：`NATIVECAP` 取源 `MomentApp.swift` → **`MomentDiag.swift`**；注释补取源沿革（B4 迁段、verify_ios 已改指、本行漏改、本次改指与报告指针）。
- **门禁阈值一字未动**：双端容量锁值仍为 2000，判定式、失败行文案均不变。不抬 WASM_BUDGET、不删断言、不跳 step。

复跑证据（修复后，同 worktree 同口径）：

- `verify_rustweb.sh`：**exit 0，VERIFY RUSTWEB ALL PASS，199 ✓ / 0 ✗**（修复前 193 ✓ / 2 ✗；多出的 ✓ 为 §20 本节 ok 行及受全局 FAIL 旗抑制的后续 ok 行恢复）。
- 负对照（文件副本回植、禁 git checkout）：把 `MomentDiag.swift` 的裁剪点改 `today.count > 2001` 后复跑，恰红同两行且现值正确显示 2001（`原生 DiagLog 当天环上限应为 2000（现 2001）` / `Web 2000 ≠ 原生 2001`）——证明改指后的取源确实在读新文件、锁仍咬合；副本还原后复跑回归全绿。

## 待裁 / 后续

- 本线不推送（按任务书，推送另行安排）；分支合入 main 后，下一跑 CI 应全绿，届时以 GitHub run 结果为最终旁证，并可顺路核对 annotation 原文与本报告 inferred 项。
- 体积门余量 2,302 B 仍薄：这是既有事实、本次未触顶，不在本线处置范围；后续任何 Web 增码笔须继续按 §8 口径自查，工具链升级须与重定预算同笔 deliberate 变更（workflow 注释既有规矩）。

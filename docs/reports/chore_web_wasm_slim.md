# Web wasm 减重审计 + 缩放合入（chore/web-wasm-slim）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/govern_wasm_size_20261204.md 取代


- 任务来源：图片页缩放线（feat_web_image_page_zoom）全量构建超 §8 体积门 31,178 B 停步后，用户 2026-11-30 裁定**选项②：先做减重审计、腾出空间再合，不上调 §8 预算**（三选见该报告 §五）。
- 基线：main `9edf99b`（0.9.79；Web 源码与缩放线基线 `9a0e252` 逐字相同——`git diff 9a0e252..9edf99b -- rust/apps/web scripts/verify_rustweb.sh` 为空）。worktree `~/workspace/Moment-web-slim`，分支 `chore/web-wasm-slim`。未推送、未部署（Web 组版由主线另行安排）。
- 目标与收口线：净减重 ≥ 40 KB；合入缩放后 §8 绿且余量 ≥ 5 KB；§8 预算值 `WASM_BUDGET=4261111` **一字未动**。

## 一、基线复现（构建链可复现 proven）

生产口径构建（`RUSTUP_TOOLCHAIN=1.99.0`、`MOMENT_SQLITE=1`、build.sh）：主 wasm **4,260,204 B**，指纹 `367f940d9e`、md5 `e332c6c04f…`——与 0.9.78 生产戳逐字一致。段级构成（自研 wasm 段解析器实测，dist 产物）：

| 段 | 字节 | 备注 |
|---|---|---|
| code | 3,561,275 | 定义函数 4,246 个 |
| data | 655,024 | 单一合并段，归因见 §二 |
| import | 20,692 | 导入函数 371 个 |
| elem/function/type/export/其余 | 23,213 | |

## 二、段级归因（data 段长串实测）

data 段中可打印长串合计 407,216 B，大头逐项：**内嵌样式四件 167,359 B**（main.rs `include_str!` 拼接 tokens/base/editor/panels.css）、**内嵌 editor.js 140,594 B**（bridge.rs `include_str!`）、**内嵌 zh-CN.json 23,986 B**（i18n.rs `include_str!`，其余四语走 dist 文件）——App 自有内嵌资源合计 331,939 B；其余为 dioxus 解释器 JS 串、keyboard-types 表、导出 CSS（export.rs 内联，已紧凑）与格式化串等。

## 三、审计全账（逐项取证，按收益排序；落码/入账分明）

### 1.dioxus 默认 features 白带 devtools/logger —— −105,174 B

- 取证：`dioxus = { version = "0.7", features = ["web"]}` 未关默认组；dioxus 0.7.10 默认组 = `launch + devtools + logger + lib`。App 源码对 dioxus-logger/tracing/log 宏**零消费**（grep 实证），自有 Diag 体系完备；devtools 为 dx serve 热重载客户端，生产静态部署无此面。
- 落码（`f594454`，仅 `rust/apps/web/Cargo.toml` + `Cargo.lock`）：`default-features = false` + 明取 `launch/lib/web`（与默认组其余面逐项等价）；应用源码零改动。
- 连带处置（实证）：关组后 web-sys feature 解析差集**恰两项**——`Location`（dioxus-web 的 history 实需、此前靠被删面包传递点亮，首建 E0599 实证）改由本包 web-sys 清单显式声明；`WebSocket` 为 dioxus-web devtools feature 专用、随之退出不补（亦反证 dioxus-web 的 devtools feature 已关）。
- 退出解析图（cargo tree 反查 "did not match any packages" 实证）：dioxus-logger、tracing-subscriber、tracing-wasm、regex-automata、regex-syntax、matchers、sharded-slab、thread_local、aho-corasick、gloo-timers、lazy_static 共 11 包（Cargo.lock 剪 112 行）。dioxus-devtools/dioxus-devtools-types/subsecond 仍在工作区 lock 图内（经 dioxus-web/dioxus-core 结构依赖），但其 feature 面已关、代码不入 wasm（WebSocket 差集为据）；逐包归因以段级实测为准：code −90,381 / data −14,060（regex 自动机表与日志串为主）/ import −208 / elem −270 / function −199 / type −56，定义函数 4,246 → 4,047。
- 等价口径：用户可感行为零变化——被删两面在生产形态下本就无功能（logger 输出无消费方、devtools 无 dx serve 对端）；本地若改用 dx serve 调试需自行加回 feature，Cargo.toml 注释已注明来历。

### 2.zip 的 zopfli 压缩器 —— 上游 feature 接线锁死，本线不落码

moment-core 的 `zip = { default-features = false, features = ["deflate"]}` 中，zip 2.6.1 的 `deflate` 无条件捆绑 `deflate-zopfli`（写时实际走 zopfli 编码器）。两路实证均不通：① 外部写 `features = ["flate2/rust_backend"]` 被 Cargo 明确拒绝（dependency feature 不许带斜杠）；② core 直依 flate2 + zip 只开 `deflate-flate2` 时 zip 编译 E0432/E0433（其 optional flate2 未被点亮）。要摘 zopfli 只能 [patch] 自维护 zip 或等上游拆 feature——超出「等价实现替换」的低风险面，且导出 ZIP 的编码器替换（zopfli→miniz：内容等价、字节与压比不同）本身也需单独立项论证。**留作独立候选，本线不动 core。**

### 3.内嵌 CSS 等价变换（build.rs 压缩）—— 实测 −56,375 B，未落码

- 原型（字符串/url 感知扫描器：去注释、串外空白折叠、串外 `{};,` 邻接空格摘除、`;}` 收尾）在四件源 CSS 上实测：tokens 11,366→7,277 / base 34,748→20,132 / editor 98,424→71,644 / panels 22,782→11,892，合计 **167,320 → 110,945（−56,375）**。等价自检全过（以「去注释中间态」为基准：括号计数、字符串多重集、url( 计数三项逐件恒等；首轮自检曾因注释正文含 `{`/`"text"` 字面误报，修正基准后确认变换无损）。
- 未落码理由：Batch 1 单批已达目标 2.6 倍（见 §五终态余量 74,921 B），本杠杆需新增 build.rs + `OUT_DIR` 生成面并改判 verify §2 的 include 形态锁（锁的语义——四模块齐全与拼接顺序——可由生成面同序承接，但属永久构建机制增量）。以「够用即止、机制从简」留作下轮 §8 吃紧时的第一顺位杠杆，落码路径已全程验证可走。
- 同路小项：内嵌 zh-CN.json 空白摘除实测 −1,914 B（JSON 串外空白无语义），同依赖 OUT_DIR 机制，随上项一并入账。

### 4.editor.js（140,594 B）不做手工变换

块注释仅 52 B；行注释与空白的摘除需 JS 词法级处理（正则字面量与除法歧义、ASI 依赖），手写变换不满足等价红线；引入正经 minifier 属构建链变更，归主线决策。本线不动。

### 5.moment-core 的 chrono 窄面

core 内 chrono 仅 `model.rs` 的 `Timestamp` 一型消费（`parse_from_rfc3339` / `timestamp_millis_opt` / `to_rfc3339_opts` 三点）。替换为手写 RFC3339 编解码可省 chrono 链接体量，但等价负担在解析边界（分数秒/偏移/范围）且 core 为 FFI 共用面；core 已有 timestamp 集成测试可作对账网。收益未实测（需差分构建），排在 CSS 杠杆之后，本线不动。

### 6.死代码与重复实现不是杠杆

- 构建日志无成规模 `dead_code` 警告（fat LTO + strip 已回收不可达代码）；backup.rs 的 `CloudKitProvider` 是注释明示的刻意接口位（接入条件与切换点在档），非死代码，不删。
- 重复实现仅零星小件：`base64_encode` 两处（export.rs 与 imgsize.rs 测试内）、`b64_decode` 一处——LTO 后体量可忽略，合并的 churn 高于收益，不动。
- 构建口径面：`[profile.release]` 三键（fat LTO / codegen-units=1 / strip）为 verify 既锁的 Lane T 量测口径；`opt-level = "s"` 属以运行速度换体积的取舍变更（编辑器响应为用户可感面），非等价变换，不落码。wasm-opt 后处理不在现行可复现构建链内（机上仅 Flutter 捆绑副本），引入属构建链立项，不在本线。

## 四、逐批对账

| 批 | 内容 | 主 wasm | Δ | 验证 |
|---|---|---|---|---|
| 基线 | main 9edf99b 复现构建 | 4,260,204（367f940d9e） | — | md5 与生产戳 e332c6c04f 一致 |
| B1 | dioxus 关默认组 + web-sys Location 显式声明 | 4,155,030（35a1c2272e） | **−105,174** | verify 200 ✓ / 0 ✗（§8 转绿）；cargo test 全绿（见下注） |
| 合入 | 图片页缩放（imgzoom 线 diff 逐文件取入） | 4,186,190（73bc593fc2） | +31,160 | verify 201 ✓ / 0 ✗（§8 + §40 双绿）；cargo test 281/0 |

注：B1 批的 cargo test 执行期间缩放 diff 已落工作区，两次全仓测试（B1 后与终树）同为 281 passed / 0 failed，终树复跑含 imgzoom 单测 **11/11 全过**（base 适配/双击锚定/捏合钳制/平移钳边/点按链双击/GIF 判读/量测协议解析等，逐件见测试日志）；B1 单批的独立证据为构建 + verify 200 ✓ + 段级对账。

## 五、缩放合入与终态

- 取入方式：自 `~/workspace/Moment-web-imgzoom` 工作区未提交面按文件清单取 diff（`git apply` 一次通过）：`src/imgzoom.rs`（新增 653 行）、`src/main.rs`、`styles/panels.css`、`scripts/verify_rustweb.sh`（§40）+ 该线报告 `docs/reports/feat_web_image_page_zoom.md` 同笔入仓；其 `rust/target` 符号链接未纳入（本线 worktree 的同名链接同理，未入任何提交）。
- 增量对账：缩放全量在旧基线口径 +32,085 B（原线二分账：核心接线 7,345 / 量测通道 8,751 / 手势处理器 15,989 / 定形解析省 886）；在减重后基线实测 **+31,160 B**，差 925 B 为 LTO 布局方差，量级相符。
- **终态：主 wasm 4,186,190 B，§8 预算 4,261,111 不动，余量 74,921 B**（收口线 ≥5 KB 的 15 倍）；净减重对原基线（含功能增量后）仍为 −74,014 B。DIST 预算同未触顶（verify §8 全绿含 DIST 口径）。
- 装机/上线复验沿原线报告 §六（双击/捏合/平移/复位 + GIF 播放与 `IMGPAGE` 打点），随 Web 组版执行。

## 六、留账（按顺位）

1. CSS build.rs 等价变换 −56,375 B（原型与自检口径俱在 §三.3），§8 再吃紧时第一顺位落码，需同笔改判 verify §2 锁形态（语义不放松）。
2. zh-CN 内嵌 JSON 变换 −1,914 B，随 1 同机制。
3. zip/zopfli 独立立项（上游 feature 拆分或 [patch] 评估 + 编码器替换的字节等价论证）。
4. chrono 窄面替换（以 core timestamp 测试网对账）。

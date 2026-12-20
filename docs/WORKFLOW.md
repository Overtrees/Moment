# Moment 全链路工作流（交接手册）

> **文档元信息**：状态【现行】· 适用端【双端】· 最近核对 2026-12-19
> 定位：全链路工作流交接手册：接管清单、双机分工、落码到交付的命令链、质量门与大批量任务多代理并行批处理机制（8.15）。
> 事实源：做事流程以本文为准；更新触发：流程、机位或质量门变更时。

**本文目录**：

- [0. 接管第一步（十分钟清单）](#0-接管第一步十分钟清单)
- [一、项目全景](#一项目全景)
- [二、环境搭建](#二环境搭建)
- [三、日常推进流（以 iOS 一批为例，Web 见 3.8）](#三日常推进流以-ios-一批为例web-见-38)
- [四、质量门](#四质量门)
- [五、运维面](#五运维面)
- [六、红线与口径速查（指针）](#六红线与口径速查指针)
- [七、当前状态与队列指针（截至 2026-12-19）](#七当前状态与队列指针截至-2026-12-19)
- [八、可复用链路](#八可复用链路)



> 任何人 / 任何 AI 新会话接管 Moment 开发，先读本文：读完即可搭好
> 环境、跑通出包、独立推进。本文只写「怎么做事」；项目是什么与
> 现状看 [`CONTEXT.md`](../CONTEXT.md)，红线全文看
> [`DEVELOPMENT.md`](../DEVELOPMENT.md)，版本账看
> [`CHANGELOG.md`](../CHANGELOG.md)，一周脉络与报告索引看
> [`docs/archive/retrospect.md`](./archive/retrospect.md)。
>
> **本文严禁写入任何密钥 / 令牌 / 密码的值。** 凭据一律只写
> 「在哪、按什么规矩取用」，值只存在于钥匙串文件与各连接器
> 的安全存储里。

## 0. 接管第一步（十分钟清单）

1. 读 `CONTEXT.md`（项目全景与现状）→ 本文（流程）→
   `DEVELOPMENT.md`（红线）。
2. `cd ~/workspace/Moment && git log --oneline -5 && git status`
   确认当前批次：已入库到哪一版、工作树里躺着哪一批未提交改动。
3. 看 `CHANGELOG.md` 的「iOS 原生版里程碑」节确认最新交付版本，
   再看本文第七节的队列指针确认下一步。
4. 涉及 iOS 出包：先确认构建机在跑（见 2.2），不要在本机
   硬跑全量构建（本机只落码 + 编译级自检，见 2.1）。
5. **冷启动复测（交接固定动作，每次交接 / 新 AI 接管时必做，
   不可跳过）**：用一个全新会话 / 子代理，只给仓库路径、限定
   只读 git 已跟踪文档、不给任何对话背景与提示，令其回答下面
   12 题；再由接管者逐题对照 `DEVELOPMENT.md` 第〇章红线总册
   （现行红线总册）判卷——对 / 半对 / 错逐题记账。半对或错即文档
   缺口：当次先补文档（改总册出处正文，速查表同步），补完以
   同题复测该题至答对，再把逐题账与补齐动作记入当次交接
   报告。题面固定如下（增删题目须同步改本条与总册）：
   ① 改代码前要先做什么；② 数据类改动的出包门是什么；
   ③ 修复类改动的断言要求是什么；④ 诊断（Diag）接入要求
   是什么；⑤ Web / iOS 平台议题的归类判据是什么；⑥ 做完
   一件事后文档要怎么回写；⑦ 测试 / 冒烟 / 回归分别在哪台
   机器跑；⑧ 出包与 Web 部署的完成判据各是什么；⑨ 汇报
   结论时证据怎么分级；⑩ 功能退役的收尾口径是什么；
   ⑪ 汇报进度与根因时有什么口径红线；⑫ 凭据怎么取用、
   哪些地方绝不能出现凭据值。（本动作立项与首次实测账见
   docs/archive/docs-governance.md 第二节。）

---

## 一、项目全景

个人笔记应用「此刻」（Moment）：打开就写、数据归用户本地。
双端共用一个 Rust Core，数据经备份 ZIP 互通。

| 端 | 实现 | 状态 |
|---|---|---|
| Web | Rust Core + Dioxus DOM Web（scheme-B） | 生产：https://canopies-moment.pages.dev ；SQLite 测试站 https://moment-sqlite-test.pages.dev（与生产严格分开） |
| iOS 原生 | SwiftUI + UniFFI 接 moment-core | 阶段 2 进行中；测试签名 ipa 分发，bundle id `com.canopies.moment`，覆盖安装升级 |

仓库：GitHub `Overtrees/Moment`（用户无自有 GitHub 账号，项目仓
一律在 Overtrees 名下），本地 `~/workspace/Moment`。

目录地图（细节见 CONTEXT.md「架构与目录地图」）：

- `rust/crates/core` — 文档模型、MD 解析、备份 ZIP、迁移通道
- `rust/crates/storage` — SQLite 索引、FTS5 trigram 全文检索
- `rust/crates/ffi` — UniFFI 导出面（包名 `moment-ffi`），iOS 专用
- `rust/apps/web` — Dioxus Web 应用；`lang/` 五语包是双端语言真源
- `rust/apps/storage-worker` — Web 存储 Worker（SAHPool VFS）
- `rust/apps/ios` — iOS 原生版：`app/`（Swift 源码 + 构建脚本）、
  `bindings/`（UniFFI 生成的 Swift 绑定，入库）、`src/stub.c`
- `rust/apps/ios/app/` 内 199 个 Swift 文件（按域拆分，单文件上限
  约 1100 行）：`MomentApp.swift`（App 外壳与启动编排，302 行）、
  `MomentLaunch.swift`（启动步进与哨兵）、`MomentOps.swift`（运维指令
  通道）、`MomentRescue.swift`（救援页）、`MomentDrag.swift`（拖拽
  按压引擎）、`MomentBridge*.swift`（MCP 桥）等；新增文件须同时登记
  `build-app2.d/*.sh`（编译遍 + 链接行）与 `push_small.py`（传输名单）
- 原版（React 版）只读归档：`~/workspace/.scratch/moment-original-archive-2026-11-25/`
  （仓外，只查行为规格，不再改动）

---

## 二、环境搭建

### 2.1 本机（Web 全链 + 落码机）

当前这台 Linux 云机（VM）：**Web 落码/测试/部署/线上验证
全链在本机**（2026-12-07 机位裁定）——构建、静态门、无头
Chromium 探针回归（`tests/run_all_tests.sh` 分档）、部署与
`scripts/verify_live.py` 线上核对都在本机执行；iOS 只做
落码与编译级自检（`cargo check` / `cargo test`、
`verify_ios.sh` 文本断言），编译出包归构建机（2.2）。
本机保留着完整 iOS 工具链（`~/ios-native/`，布局同 2.3），
仅作应急本地构建。本机 Chromium 出网受限（代理隧道对
浏览器拒绝、直连重置，2026-12-07 实测）：生产域浏览器
探针走云浏览器等价路径或 `MOMENT_CDP_URL` 外接 Chromium
（见 8.2），字节核对走纯 HTTP 不受此限。

注意：本机 `/tmp` 是 512M tmpfs——cargo 构建目录、accord
工作目录必须落在 家目录卷上（冒烟脚本已设 `TMPDIR=$HOME/.tmp`，
手工跑构建时照此办理），否则链接期会被撑爆。

**环境持久化（2026-12-08 定账，新对话/换人/换 AI 接手必读）**：
本机 VM 会被运行时替换，系统层（apt 装的包、/usr 下文件）
随替换丢失，home 目录持久。2026-12-08 排查定账：会丢的只有
三样——clang（sqlite-wasm C 侧构建依赖）、WebKit 系统库
（含 Mesa EGL 驱动，缺了 WebKit 探针报 `Could not create
EGL display`）、blake3（pip 包）。其余 cargo/wasm-bindgen
（`~/.cargo/bin`）、wasm-opt（`~/tools/binaryen-133`）、
Playwright 浏览器缓存（`~/.cache/ms-playwright`）、探针
node_modules 本就在 home。三样已收敛到 home 持久层：
clang 走 wasi-sdk（`~/tools/wasi-sdk/bin/clang`），WebKit
库与 Mesa 驱动抽取在
`~/workspace/tools/probe-env/webkit-libs/`，blake3 缺失时
自动 pip --user 补装。**接手第一步先跑**
`source ~/workspace/tools/probe-env/ensure-env.sh`
——它注入 PATH/LD_LIBRARY_PATH/LIBGL_DRIVERS_PATH/
__EGL_VENDOR_LIBRARY_DIRS 并逐项自检打印 ok；构建、探针、
verify_live 前都先 source，不要 apt install 系统包（装了
也会随 VM 替换丢，且 apt 源常不可达）。另注意增量构建
吃旧缓存：merge 后文件 mtime 可能早于产物，部署包会是旧
代码（2026-12-08 混合渲染未生效即此因）；合入后部署前
touch 相关源码或强制重编，并以整档探针核新行为生效。

### 2.2 构建机 tree（只 iOS 编译出包）

云机服务商上的一台机器（下称**构建机**；Debian 13，4 vCPU / 7 GiB，
`HOME=/data/home`），与放 SupplyKit 的业务机是**两个不同
的工作区**，互不可见。（沿革：浏览器全量旧机位
旧云桌面已退役（2026-12-02 裁定不再充值），统一由
构建机接替，勿再以其为机位。命令中的机器标识与
helper 路径为现行实例参数，换机时只改参数、不改流程。）

- 访问方式（唯一通道，经连接器 helper）：

  ```bash
  python3 ~/workspace/custom-connectors/custom.instabox-tree/bin/instabox-tree.py \
    machines exec --id m_agq6jbnlh5tdbred5hcdqlkn6a -- "<shell 命令>"
  ```

- 连接器文档：`~/workspace/custom-connectors/custom.instabox-tree/CONNECTOR.md`
- 构建机上的布局：工具链实体在 `/opt/tc`，`$HOME/ios-native`
  下各条目是软链指过去；Moment 克隆在 `/opt/work/Moment`
  （克隆后已把 remote URL 里的令牌洗掉）；待构建文件先落在
  `/data/home/overlay/`，再拷进克隆对应位置（见第三节）。
- 分工红线：**业务机只留给 SupplyKit / Ollama 本职，
  Moment 的冒烟与回归一律不上业务机；tree 只处理 iOS
  编译出包与出包冒烟，Web 测试/部署/线上验证不上 tree
  （2.1 机位裁定）。**
- 机位优先级（2026-12-08 裁定）：iOS 模拟器构建测试
  Revyl 优先、用满每月额度后切 GitHub Actions；tree
  只出真机 ipa（本机交叉编译）与出包冒烟兜底，模拟器
  包（arm64-sim）装不了真机。Web 全链在本机，不混用
  模拟器分工。

### 2.3 iOS 工具链构成（本机与构建机同构）

权威说明是技能文档 `~/workspace/custom-skills/ios-dev-linux/SKILL.md`
（Linux 上 Swift 编译 → 链接 → 打包的全部坑都在里面），此处
只列构成：

- Swift 6.4.2 官方 Ubuntu 包：`$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04`
- SDK 一份：`iPhoneOS27.2.sdk`（应用构建与 FFI 交叉编译
  sysroot 共用，冒烟脚本 CC 同指此份；2026-11-29 合并，
  27.1 已删，verify_ios [2] 有零残留锁）
  ——**用仓库既有快照，不要新拉第三方 SDK 仓**：新拉的
  .tbd 含工具链不认的架构标记、任何 lld 都拒（迁移时实证）。
- `$HOME/ios-native/swift-resource`（自建 Darwin resource-dir）、
  `mods/`（由 .swiftinterface 编出的二进制 swiftmodule）、
  `bin/accord`（图标 Assets.car 编译器）、`bin/ld64.lld`
  （链接器包装，FFI 构建经环境变量指过去）、
  **`bin/macho-entitle`（签名 entitlements 嵌入+AMFI validate，
  出包硬依赖；仓内真源见 §2.6）**
- clang / llvm-18 路径：构建脚本硬编码 `/usr/lib/llvm-18/bin`。
  宿主若只有 llvm-19，在 `/usr/lib/llvm-18/bin/` 下为
  clang/ld64.lld 等建指向 19 的符号链接即可（系统区，VM
  替换会丢；家目录工具链不丢）。

**图标与 Assets.car 编译**（资产真源 `rust/apps/ios/app/icon-src/`，
工具链真源 `rust/apps/ios/tools/accord/`）：现行出包为本地编译合并
形态（2026-12-15 裁定「合并+iphone-only」，账见
`docs/reports/v1.3.md`）——`build-app2.d/10-tail.sh` 以 patched
accord 关 fallback、文档序 xcassets 在前、iphone-only 编译：
`moment.icon` 图层栈（Part245 facet，iOS 26+ 实时玻璃）+
`Assets.xcassets` 内同名 `AppIcon.appiconset` 中值去噪 legacy
扁平母版三外观（Part220，旧系统）+ LaunchBackground colorset
同 Identifier 并存，car 实测 802,040 B。accord 缺失或未 patch
时 verify [8] 红、出包门拦下。改图标后重跑 `gen_legacy_icon.py`
再生 legacy 母版（SSIM180≥0.99962 门）再出包。构建注意：
actool/accord 以 .icon 包文件名 stem 为 catalog 内图标名，本 app
CFBundleIconName 为 `AppIcon`，构建先复制改名 `AppIcon.icon`
再编译（包内内容一字不动）。开屏静态帧由 `composite_launch.py`
按 `splash-layers/bounds.json` 合成（1179×2556，成品已提交）。
备选路径（非现行口径）：`.github/workflows/build-assets-car.yml`
（macos-26 + Xcode 26，手动触发）可在 CI 编译 Assets.car，
输入多一份 LaunchBackground imageset；产物回填目录现不在树内、
本地构建不消费，统一与否另行裁定。

patched accord 版本账（`accord-merged-icon.patch` 一行：关
fallback 时不跳过与 .icon 同名的 .appiconset，复刻 Xcode 26.0
行为；未 patch 时 legacy 扁平图被吞，负对照 car 218,648 B
Part220=0，patched 802,040 B Part220×3；fallback 开时与上游
逐字一致）：上游 MiloLug/dine-accord v2.4.0，钉住 commit
`405ddf992c5837e55b51b41cb742f165e1bfe378`；构建法
`build_accord.sh`（clone→核 commit→apply patch→cargo build
--release→装 `~/ios-native/bin/accord`，离线可用
`ACCORD_SRC=<已有 checkout>`；二进制不入仓，2026-12-15 实建
sha256 `83de5b2a…`，换机/换 rustc 可能漂移、以行为锁为准）。
行为锁 verify_ios [8]（Part245/Part220×3/Idiom=2 零残留/
≤900000B）+ SLIM-8..10。升级上游：改 PIN、重 apply patch
（冲突按「关 fallback 不跳同名 appiconset」语义重写）、重跑
car 实测与 verify [8]、更新本账。真 actool（模拟器链 Xcode 27）
无此 patch 语义，模拟器 car 形态与生产合并 car 不同，iPad
回落实证须把生产 car 注入模拟器 app 后验。

### 2.4 钥匙串与凭据规矩（只写位置与规矩）

- 钥匙串文件：`~/workspace/user/files/1.txt`——带标签的常驻
  钥匙串，含 Cloudflare token、业务机与构建机两把云机
  令牌、GitHub PAT（用户 2026-11-26 裁定：分别登记、文件
  留在文件区、shell 用；**不销毁、不用后粉碎**）。
- 取用规矩（无例外）：**只在 shell / 脚本内按标签或模式提取
  进变量使用，绝不把文件内容读进对话上下文，绝不打印、
  绝不写入任何仓库文件 / 日志 / 提交信息**。helper 脚本
  （instabox-tree.py、push_small.py）都是运行时自行从该文件
  装载，调用者不需要也不应该接触值。
- Cloudflare 走已登记连接器 `custom.cloudflare`
  （helper `~/workspace/custom-connectors/custom.cloudflare/bin/cf.py`），
  其 token 同样只在 helper 内使用。
- 凭据规矩（R35）判定：helper 自行装载、调用者不
  接触值、回显脱敏。验证：人工判读。

### 2.5 天气 key（仓外注入，只写机制）

- 文件：`~/ios-native/weather-keys.json`（仓外，永不入 git）；
  内容是和风（主用）+ 彩云（兜底）两把 key。
- iOS：`build-app2.sh` 构建时若该文件存在则拷入 .app；
  构建机上的副本在 `/data/home/ios-native/weather-keys.json`，
  由 push_small.py 顺带传输（见 3.4）。
- Web：部署时重新注入 staging 副本，仓库与归档
  恒无 key；staging 用后销毁，每次重新部署都必须
  重新注入（漏注天气功能熄灭）。
- 天气 key 部署注入（R31）判定：仓库/归档 grep 无
  key；key 的值、长度、指纹不入任何文档、日志与
  提交信息。验证：归档核对。
- App 内用户自填的 key（存 UserDefaults）优先于构建注入值。

---

### 2.6 出包机预检与工具债（2026-12-06 升格）

出包前在本机或构建机跑一次仓内预检（不构建 App）：

```bash
bash rust/apps/ios/tools/doctor_ios_native.sh
```

全绿再进 `smoke_ios.sh` / `build-app2.sh`。预检覆盖的硬依赖与安装口径：

| 项 | 为何硬 | 安装 / 修复 |
|---|---|---|
| `zip` | `build-app2.d/10-tail.sh` Payload 封包 | 宿主包管理器安装 `zip` |
| `~/ios-native/bin/macho-entitle` | 主二进制 entitlements 嵌入+validate（缺失即 FATAL） | `cp rust/apps/ios/tools/macho_entitle.py ~/ios-native/bin/macho-entitle && chmod +x …`（仓内真源；原 workspace/ios-tools 路径不入 git） |
| UIKitCore.tbd traitOverrides 族符号 | 公开 SDK 镜像独立 UIKitCore.tbd 无 Swift 导出，链接 FontHub/`traitOverrides` 会 undefined（0.9.74/0.9.106 实证） | `python3 rust/apps/ios/tools/patch_uikitcore_tbd.py --sdk $HOME/ios-native/iPhoneOS27.2.sdk`（幂等；首跑旁路 `.bak-moment`） |
| `stub.c` 可用性真实现 | 旧阈值桩致真机 `#available(iOS 26)` 恒假（玻璃/FM 永不显形） | 仓内 `rust/apps/ios/src/stub.c` 转调 `_availability_version_check` 真实现；doctor 锁真实现标记 |
| `xcrun` 垫片 + `ios-clang-link` | Linux 上 cc-rs / FFI 交叉编译找 SDK 与驱动 lld | 见技能 ios-dev-linux；`PATH` 含 `~/ios-native/bin` |
| `accord` | Assets.car；缺则构建可不中断但 verify [8] 红 | 技能 / 本机 `~/ios-native/bin/accord` |
| ios-build skill 脚本 | `check-macho.py` / `pack-ipa.py`；`build-app2.sh` 的 `SKILL=` 指向 | `~/workspace/custom-skills/ios-build/references/linux` |

**不在本预检范围（仍开放、勿假装已结）**：`BUNDLE_WIDGET_EXT=0` 过渡下的 appex 装机根治（侧载 profile 与 liveops bundle id 不匹配，见 `docs/reports/v0.9.md`）；正式推送/iCloud 等开发者计划能力。

出包链衔接：§8.1 在 `smoke_ios.sh` 之前加一步——构建机/本机应急构建先 `doctor_ios_native.sh` 全绿；预检红项按上表修，不带病开编。

## 三、日常推进流（以 iOS 一批为例，Web 见 3.8）

### 3.1 落码纪律

- **改前通读**：规则正文见 `CONTEXT.md` 开发红线
  条 1（R01），判定细则见 `DEVELOPMENT.md` 一.16。
  数值规格（手势时长、几何公式等）只存在于 Web
  JS 桥时，先从 Web 源码提取规格再落码（教训见
  `DEVELOPMENT.md` 第六章教训沉淀）。
- **外科编辑**：纪律正文与判定见 `DEVELOPMENT.md`
  一.7（R12）；教训见同文六·场景隔离与教训 14。
- **新模块独立成文件**：不往 `MomentApp.swift` 里
  继续堆；规则正文见 `CONTEXT.md` 开发红线条 3
  （R04），判定细则见 `DEVELOPMENT.md` 一.3。
  新建 Swift 文件后必须同步登记三处，缺一构建就缺文件：
  ① `build-app2.sh`（仿既有文件：加一轮以它为
  `-primary-file` 的 swift-frontend 调用，并把 .o 加入
  链接行）；② `push_small.py` 的传输名单；③ 3.4 的构建机
  侧 cp 名单。
- **并行落码纪律（R34）**：多线并行时各线独立
  worktree + 独立分支，只新增提交、只 add 自有
  文件，不 amend/rebase 他线提交；同文件同时只许
  一条线落码。判定：无 amend/rebase 他线提交。
  验证：git 账判读。

### 3.2 版本号 bump

每批改两处、verify [1] 三处对账：

- `build-app2.sh` 里 Info.plist 段的
  `CFBundleShortVersionString`（如 0.9.48）与
  `CFBundleVersion`（构建号，如 75，逐批 +1）
- 设置页的版本文本（`MomentApp.swift` 内，与上两处一致）

**提交顺序（CI 不变量）**：bump 先只在工作树内改（供构建
与构建机冒烟），**bump 的提交必须与该版出包账节同笔落**
——文档门禁 D4 判同一棵树内现行版本的出包账节（版本合并
文档 `docs/reports/v<主.次>.md` 内「## X.Y.Z 出包账」）须
存在，bump 单独成笔先推会让该笔 CI 必红（0.9.59/0.9.61/
0.9.62 三例实证，见 `ci-gates.md`）。版本与
release 报告同笔（R36）判定：同一棵树内现行版本与其
出包账节并存。验证：verify_docs D4。

### 3.3 本机自检

日常按「改动点 + 联动消费方」选测，不要落码后就跑
`smoke_ios.sh` 或全量 `verify_ios.sh`（无新产物时 [5] 等
产物组本就会红）。入口：

```bash
bash tests/run_ios_scenarios.sh --from-diff
# 或点切片，如：bash tests/run_ios_scenarios.sh md-bistate
# --list 看切片；--dry-run 只打印；相关 cargo 加 --cargo
```

三层口径（脚本会按层打印计划）：

- **落码后（本机）**：只跑本批相关 `cargo test`；不构建
  ipa、不跑出包四阶。线收官时仍做改动 Swift 的真类型检（R23）
  （R23）。
- **推送前**：文档若有改动则跑 `verify_docs.sh`，外加本批
  定向 cargo。这不是出包门。
- **真机（MCP 测试桥）**：App 须前台，只跑脚本列出的
  `uitest` / `scenarios`；导出面改动才跑 `export_probe`
  （按 html/md/pdf 收窄）。全项 127 + 核心桥景只在装机后
  收口（8.6）。诊断日志是定位取证，不是要跑的一类冒烟。
- **合流前 / 出包前**（重活，不在日常默认）：合流跑
  `verify_ios_merge_gate.sh`（口径不变）；出包跑
  `smoke_ios.sh`（默认契约 + 本批相关，见 4.1）。

### 3.4 传构建机

```bash
python3 ~/workspace/tree-sync/push_small.py
```

该脚本：按名单逐个传 app 源码文件与五语包到构建机的
`/data/home/overlay/`，顺带传天气 key 文件、确保构建机上
克隆存在；base64 分片 **≤30K 字符**一片（云机 exec
通道更长会截断），逐片校验长度、整文件 md5 对账。
名单是写死的——新增 / 改名文件先改脚本（见 3.1）。

传完后在构建机上把 overlay 拷入克隆（这条命令每批照抄，
名单与 push_small.py 保持一致）：

```bash
python3 ~/workspace/custom-connectors/custom.instabox-tree/bin/instabox-tree.py \
  machines exec --id m_agq6jbnlh5tdbred5hcdqlkn6a -- \
  "cp /data/home/overlay/MomentApp.swift /data/home/overlay/MomentLaunch.swift \
      /data/home/overlay/MomentOps.swift /data/home/overlay/MomentRescue.swift \
      /data/home/overlay/MomentDrag.swift /data/home/overlay/build-app2.sh \
      /data/home/overlay/verify_ios.sh /opt/work/Moment/rust/apps/ios/app/ \
   && cp /data/home/overlay/lang/*.json /opt/work/Moment/rust/apps/web/lang/"
```

### 3.5 构建机冒烟（出包门）

单次 exec 调用约 60 秒就会在 API 层超时，**长命令必须
detach**，靠轮询日志跟进：

```bash
# 在构建机上后台启动（经 helper exec 发出）：
cd /opt/work/Moment/rust/apps/ios/app && \
  setsid nohup bash smoke_ios.sh > /data/home/smoke<NN>-tree.log 2>&1 &

# 轮询（短命令，反复查）：
grep -E '^==|ALL PASS|FAIL' /data/home/smoke<NN>-tree.log | tail -8; \
  pgrep -f smoke_ios.sh >/dev/null && echo SMOKE-RUNNING || echo SMOKE-DONE
```

判读：日志出现 `SMOKE ALL GREEN` 才算过（构成见第四节）。
红了先看是哪一阶：[1/4] cargo（全仓或本批包）、[2/4] FFI
重建（可跳过）、[3/4] 构建、[4/4] verify（全量或
ARTIFACT + 本批 TREE）。默认不是四阶全仓；`--full` / 棵切才是。

**排障要点（2026-11-27 实证）**：[3/4] 构建失败时，
冒烟日志可能只剩几百字节——build-app2.sh 的输出经
`tail` 过滤，编译器完整诊断会被吞掉，只剩尾注。此时
不要对着空日志猜：直接在构建机上带跟踪重跑构建本体，
真错立刻现形：

```bash
cd /opt/work/Moment/rust/apps/ios/app && \
  setsid nohup bash -x build-app2.sh > /data/home/build-trace.log 2>&1 &
# 然后读 build-trace.log 尾部
```

### 3.6 取包

```bash
# 先改 pull_ipa.py 顶部的 LOCAL 为本版文件名，再运行：
#   LOCAL = "/home/hatch/workspace/your_files/Moment-<版本号>.ipa"
python3 ~/workspace/tree-sync/pull_ipa.py
```

脚本从构建机分片下载 `build/Moment-stage2.ipa` 并与远端
md5 对账；交付文件一律是带版本号的新文件名，放在
`~/workspace/your_files/`。

### 3.7 提交与推送

```bash
cd ~/workspace/Moment
git add <本批文件…>          # 按批圈定，不无差别全加
git commit -m "0.9.x：一句话说清本批根治了什么 + 关键手段"
PAT=$(grep -o 'ghp_[A-Za-z0-9]*' ~/workspace/user/files/1.txt | head -1)
git push "https://Overtrees:${PAT}@github.com/Overtrees/Moment.git" main \
  2>&1 | sed "s/${PAT}/***/g"
git ls-remote "https://Overtrees:${PAT}@github.com/Overtrees/Moment.git" main
# 远端哈希必须与本地 git rev-parse HEAD 逐字一致才算推完
```

- PAT 只在 shell 变量里活一程：不写进 remote URL 落盘、
  不进任何输出（回显一律经 sed 脱敏）。
- **逐批推、不攒批（R33）**（曾积压多笔、远端长期停在更早批次
  的前科立规）；钥匙串文件留存不销毁，保留口径以 2.4
  为准。判定：每批部署核对后即推，ls-remote 与本地
  HEAD 逐字一致。验证：`git ls-remote` 对账。
- 令牌不得写入仓库任何文件、提交信息、脚本或记忆；不
  得改作他用（不调其他 API、不做验证之外的操作）。
- 推送失败先报告失败原因与远端现状，不换通道重试、不
  自行生成新令牌。
- GitHub 的 MCP 推送只收 UTF-8 文本（无二进制、无删除），
  常规批一律走上面的 PAT 路线。
- 沿革：推送流程原单列 `PUSH.md`，2026-12-06 文档精简
  并入本节，`PUSH.md` 保留为跳转页。

### 3.8 交付口径

- 把 `Moment-<版本号>.ipa` 作为附件发给用户，附一句：
  **覆盖安装，不要删旧 App**（笔记数据在 App 数据内，
  删装即丢）。交付覆盖安装（R46）判定：交付说明
  明示覆盖安装。验证：交付口径。
- 交付说明写清：本批改了什么、真机要验哪几项（只有真机
  终判类——体感、光标、视觉、崩溃——才提用户验，其余
  自己验完再报）。

### 3.9 Web 侧流程（一行版，细节见 CONTEXT.md 与本手册 5.3）

构建 `bash rust/apps/web/build.sh`（生产口径恒带
`MOMENT_SQLITE=1`，build.sh 默认即 1；`=0` 仅本地调试、
产物禁部署——2026-11-28 口径对账定案，见
docs/reports/v0.9.md）→ 静态门 `bash scripts/verify_rustweb.sh`
→ 部署两步：归档显式步（dist 原样落
`~/workspace/moment-releases/<戳>`）+ 部署器部署 →
`python3 scripts/verify_live.py --stamp <戳>` 核对
LIVE == ARCHIVE（字节全等 + 部署必跑档探针 + 已知红
对账）→ 天气双 key 每次部署重新注入 staging →
浏览器回归分档在本机跑（部署必跑档随 verify_live；
夜间全量档 `bash tests/run_all_tests.sh` 合流后跑一次）。

---

## 四、质量门【iOS】

> 本章为 iOS **出包**质量门。日常落码后、推送前与真机 MCP
> 测试桥的定向入口是 [`tests/run_ios_scenarios.sh`](../tests/run_ios_scenarios.sh)
> （口径见 3.3）；Web 见 [`TESTING.md`](../TESTING.md) 与
> `scripts/verify_rustweb.sh`（`DEVELOPMENT.md` 第三节）。

### 4.1 出包门：smoke_ios.sh（用户 2026-11-26 立规；2026-12-06 默认收窄）

出包冒烟门判定见 `DEVELOPMENT.md` 三章（R24）。
本节只记流程：每次出包前跑 `smoke_ios.sh`，日志
`SMOKE ALL GREEN` 才出包，红了先修不发。四阶骨架
仍在，**默认不是「四阶全仓全绿」**：

四阶对应关系（默认收窄后）：

1. **cargo**：未改 `crates/core` / `storage` / `ffi` 则跳过；有改动只测
   对应 `-p moment-core` / `moment-storage` / `moment-ffi`，
   **不**默认 `cargo test --workspace`（勿让 web / gen-index 挡 iOS 出包）
2. **FFI 重建**：仅核心三包有改动时重建；纯 Swift / 资源出包可跳过
3. **编 ipa**（始终）：`build-app2.sh`
4. **verify**：始终跑产物组 ARTIFACT `[5]` `[8]` `[49]` `[233]`（清单在
   `verify_ios_static_extract.py`）；TREE 组（须宿主 swiftc 实跑）只跑与
   本批切片相关的组。切片口径对齐 `tests/run_ios_scenarios.sh`，映射写在
   `smoke_ios.sh` 的 `TREE_SLICE_MAP`

**回退旧四阶全量**（`cargo test --workspace` + 重建 FFI + ipa +
`verify_ios.sh` 全量）：显式 `--full`，或改到棵切面——壳
（`MomentApp.swift`）、编辑器架构（`MomentEditorView.swift` /
`MomentEditorModel.swift`）、`bindings/`、门禁脚本本身
（`smoke_ios.sh` / `verify_ios.sh` / `verify_ios.d/` /
`verify_ios_static_extract.py` / `verify_ios_select.sh` 等）。

```bash
bash rust/apps/ios/app/smoke_ios.sh                 # 默认 --from-diff
bash rust/apps/ios/app/smoke_ios.sh --full
bash rust/apps/ios/app/smoke_ios.sh --dry-run
bash rust/apps/ios/app/smoke_ios.sh md-bistate      # 点切片
```

按组跑走薄封装 `verify_ios_select.sh`（合读面逐字摘录），
**不**改 `verify_ios.sh` 无参全量口径，也不碰静态抽取 /
合流门。合流硬门仍全量静态段 + 文档门（约半分钟），出包时
默认不重跑那整段静态普查。

### 4.2 verify_ios.sh 分组速览

| 组 | 守什么 |
|---|---|
| [1] | 版本串三处一致（构建脚本 / 设置页 / 产物） |
| [2] | 工具链禁区零回潮（见 4.3） |
| [3] | FFI 契约：Swift 调用面在 bindings 中齐备 |
| [4] | 数据契约守卫（既定数据形态在位） |
| [5] | ipa 产物存在与完整性 |
| [6] | UniFFI checksum 双向核对（见 4.4） |
| [7] | 几何前提断言（数字依赖的结构前提） |
| [8] | 图标 / 开屏资源（Assets.car 路线） |
| [9] | 五语包完整性（与 Web 真源 md5 对账） |
| [10]–[15] | 逐批修复的防回归断言（一批一组，只增不减） |
| [16] 起 | 同上顺延（现行编号已逾 [213]，逐组守什么以脚本内组题为准） |

新一批落码若动了既有机制的前提，同步给对应组补断言；
新机制自带新组（编号顺延）。

### 4.3 工具链禁区（本工具链 + iOS 27.2 实证，verify [2] 守）

- `@State` 宏插件缺失 → 状态一律 ObservableObject
  （+ @StateObject 持有、显式 Binding）
- PhotosPicker / VideoPlayer 不可见 → PHPicker / AVPlayerViewController
- builder 式 `List { Section }` 构建即 trap → 用无 Section 的 List
  （2026-11-26 梯子实证：两崩页唯一共同构造即 List+Section，
  修饰符/数据/FFI 均无关；列表类一律 ScrollView+(Lazy)VStack）
- 导航：`navigationDestination(item:)` 要求 iOS 17+/Hashable，
  部署目标 16.0 一律用 `navigationDestination(isPresented:)`
  + 状态枚举 switch（含 nil 兜底 EmptyView）
- 转场：AnyTransition 的 .scale/.combined 在本工具链标 iOS 17+，
  用 .opacity/.move 基础型（move+opacity 组合经实证可编）
- WKWebViewConfiguration 无 allowsContentJavaScript 成员，JS 默认启用
- 部署目标 16.0；SwiftUI Text 拼接注意前景色口径

### 4.4 UniFFI checksum 坑（改 FFI 必读）

**导出函数的文档注释也计入 checksum。** 改 `crates/ffi`
导出面——哪怕只改注释——checksum 就变；只重建库不重生
绑定，真机首次 FFI 调用即在初始化断言闪退（0.9.15 埋雷、
0.9.17 首装引爆的实案）。规矩：

1. 改导出面 → 重跑 bindgen 生成 Swift 绑定 → 回拷到
   `rust/apps/ios/bindings/`
2. 同步更新 ffi 契约测试里的 checksum 断言表
   （`crates/ffi/src/lib.rs` 的 `checksum_contract_
   matches_bindings`；项数以契约测试表为准、文档不另计）
3. verify [6] 双向核对通过才算完

UniFFI 改面重跑 bindgen（R37）判定：契约测试
checksum 断言 + verify 双向核对过。验证：
verify_ios [6]。

### 4.5 Diag 证据工作法

- Diag 分级接入判定细则见 `DEVELOPMENT.md` 一.2
  （R52）。日志记**结果侧量测**（耗时、计数、状态
  变迁），不记意图。
- 真机问题的第一证据面是用户导出的 Diag 日志与 .ips
  崩溃报告（存 `~/workspace/user/files/`，勿删）。判读
  顺序：先在日志里定位对应打点行，再回代码对机制。
- 结论分级口径见 `DEVELOPMENT.md` 六章首（R26）。
- 交互类修复的验收面必须与失败面同级：手势 / 落焦类
  只有用户真机（或至少同引擎）结果算终判，无头 / 模拟
  通过只算参考。
- 单例纪律正文见 `DEVELOPMENT.md` 一.28（R38）。

### 4.6 CI 假红登记册

每假红景登记机制类、根治状态、归属线与期限。注册表
`scripts/sim_scenes.tsv` 的 quarantine 列与本册同步：
quarantine 景的量测无结论只登记不判产品红（核心景除外）；
到期未根治须续登记并点名归属线，不得静默重跑凑绿。
分类账：`docs/reports/v1.3.md`。

| 景 | 机制类 | 根治状态 | 归属 | 期限 |
|---|---|---|---|---|
| kb-corner2-weather / -search-dark / -weather-dark | 景量测（量测文件缺失 cat 判红） | INCONCLUSIVE 分流已落地；量测文件生成链待景侧复核 | line-ab | 2026-12-25 |
| home-grid-swipe | 景驱动（idb swipe 时序/重排动画期靶漂移） | 靶稳定窗+win 三试已落码（线 V），待同头连跑 3 次定向轮复证 | line-v | 2026-12-25 |
| bridge-export-probe 及 bridge-uitest-* | 探针判读（pdf_text/TOTAL 口径） | 判读改 TOTAL 行已落码（线 Y），待同头连跑复证 | line-y | 2026-12-25 |
| bg-color-hold | 景驱动（点按落空/量测队列） | 已根治（线 R：重试队首插入+稳定帧+120s 窗），观察期 | line-r（已收口） | 2026-12-25 |
| selfverify-*（dino/glass/landscape 像素判读） | 景判读（未落定采样） | 落定判读分流已落地；像素判读须认落定标记，待景侧补标记断言 | line-ab | 2026-12-25 |
| Duo hinge/display 通道 | 基础设施（display port） | INCONCLUSIVE 分流已落地（matrix 景无结论登记） | line-ab | 2026-12-25 |
| kb-slash-insert | 景驱动（kbTop=0 时点按） | 落定前置已由令牌窗覆盖，待复证 | line-ab | 2026-12-25 |
| caret-jump-head | 景判读（drift 步同拍读在飞落焦意图，与投递完成退役竞速） | 已根治（a9115c3a 改锁落点结果+有界等落定；同头定向 scenes 三连绿 50394241212/50399003593/50404471632，cb0bcd53 已升预算 75/90），观察期 | line-ab | 2026-12-25 |
| wrap-tap-real | 景驱动（wt8 源码期 plain 坐标/区间在面开翻 editing 分支后失效，plain tap 两轮落空） | 景逐 tick 按现行分支重算 plain 区间并发布 target2、workflow plain 认 target2 新鲜坐标已落码；50426207850 定向轮绿（WRAP TAP ALL MATCH 4/4）；余下连跑确认并入出包固定包（2026-12-19 口径）；main 50502447455 再现 MISMATCH（同机制类），192 固定包复证 | line-ab | 2026-12-26 |
| linex-b | 景判读（1600 tick 循环全长超 wait_done 预算，ALL PASS 已落盘而 DONE 未到；内联 verdict 曾绕过 DONE 分流） | 末面完成即 flush 落 DONE、内联 verdict 认 DONE 分流、注册表预算 900s 已落码；50435765869 DONE 落盘通过；余下连跑确认并入出包固定包（2026-12-19 口径） | line-ab | 2026-12-25 |
| matrix orient（iphone/ipad 横屏段） | 基础设施（hinge orient 瞬态失败被吞，景在错误方向跑误红产品，#1220 实证） | orient_retry（3 次重试+截图像素宽高回读）+失败登记 INCONCLUSIVE 跳过该方向门禁已落码（fix/matrix-orient-retry），待 matrix 定向轮复证 | line-ab | 2026-12-25 |
| matrix 子页过渡帧（settings/recycle 截图） | 景判读（景 ready 固定 settle 不等导航 push 与页头形态落定，慢 runner 截图读到过渡帧，#1223 recycle rail-missing 实证） | relaunch_subpage 等 SUBPAGE 决策行新行 align 认期望形态才截图扫描，未落定登记 INCONCLUSIVE 跳过该页门禁，已落码（fix/matrix-orient-retry），待 matrix 定向轮复证 | line-ab | 2026-12-25 |
| bridge-export-probe pdf_todo_* 三项（191 固定包 50477510097） | 探针判读（打印栅格行分组启发式对打印面栅格脆弱） | 代码层定性：打印 CSS 无待办覆写、同 PDF 带框/页眉分数精确、HTML JS 几何 PASS、自绘同算法 PASS、主 PDF OCR 认待办文——产品几何由构造同屏面，失败层为探针行分组量测。191 放行出包；探针行检诊断行已补，根治待下版固定包复证 | release-191 | 2026-12-26 |
| home-grid-swipe ghostmulti（191 固定包 50477510097） | 景驱动（阶段 7 DISC2 慢滑触发长按入多选、阶段 11 入口多选未退，长按变切换选而非入选） | 代码层定性：阶段 4 多选入选 PASS 证产品长按机制成立，失败为景状态泄漏。阶段 11 入口退多选已落码（case10→11 转换 exitMultiSelect），待下版固定包复证；191 放行出包 | release-191 | 2026-12-26 |
| matrix DUO-UNFOLDED-LAND twocol TRUNC（main 50502447455） | 景量测（inkMarginMin 阈值启发式：量测值 3.3<8 判截断） | 像素定性：同轮产物图设备尺度判读无截断/无重叠/无省略，TWOCOL cols=2 本身 PASS——量测阈值与实际墨迹面不对应，非产品截断红。192 固定包复证，量测口径校准归 line-ab | release-192 | 2026-12-26 |
| matrix DUO-UNFOLDED-LAND grid-cols（191 固定包 50477510097） | 基础设施（截图全黑 sim 显示未就绪 + audit 文件跨形态复用读到 folded 陈旧裁决） | 代码层定性：audit 文件内容为 folded 几何（w=466 cols=3 PASS）、wait_done 0s 即回（陈旧 DONE）、截图全黑——量测通道失效非产品列数红。191 放行出包；matrix 形态间 audit 文件清理待 line-ab 根治 | release-191 | 2026-12-26 |
| matrix SUBPAGE-CENTER duo-unfolded-land bridge+diag（main 50519379923） | 景判读（bridge 景第二跳 push 未落定即截图，align 决策行认 Advanced 页 rail 形态放行；diag 景环检测误认内容面圆环） | 像素定性：bridge 产物图标题为 Advanced（桥页未呈现），所量返回钮处 push 过渡位；diag 产物图钮心 48.7pt 与 settings 逐值同，CI 环检测 259.83 为误认。AS/AT 均未触该面代码（2906af32..451bb1d7 零 diff）。192 固定包复证；景落定门须认目标页标题/route 决策行而非仅 align 形态，归 line-ab | release-192 | 2026-12-26 |
| search-rotate framesGate+hold2（main 50519379923） | 景驱动（framesGate 帧时门为 runner 帧抖动；hold2 旋转后 idb 点按坐标陈旧） | 同轮产品面全过（formP1/holdP1/closedP1/formL 均 PASS），失败层为帧时量测与景驱动坐标。定向轮 50527559054 复证；坐标须旋转后按新帧重算，归 line-ab | release-192 | 2026-12-26 |

登记纪律：

- 新假红景先入册再隔离：机制类以日志证据定性（失败步+
  断言名+日志行），不得凭同头分叉直接归假红（产品竞态
  同头亦分叉，须定向轮定性）。
- 根治记账：同头连跑 3 次定向轮全绿才记根治；假红率以
  近 60 轮为基线、根治后新 30 轮对比回报。
- 到期处置：根治则删 quarantine 并销账；未根治则续期限
  并写明卡点与下一步，不静默延期。

---

## 五、运维面

### 5.1 热更新指令通道（原生 App）

用途：极端问题（闪退类）不靠重装新 ipa，靠下次启动拉取
的运维指令热修（跳步 / 降级 / 强制安全模式）。指令文件
`ops.json`，**字段白名单只有两个**：`disableSteps`
（启动步名数组）、`forceSafeMode`（布尔）。核心数据步
（开库 / 读数据）不设 guard 点，不可被指令跳过。
救援与热更新基线（R32）判定：部署基线含救援层；
ops.json 字段 ⊆ {disableSteps, forceSafeMode}。
验证：部署对账；ops 字段核查。

双源（App 端端点常量在 `MomentOps.swift`）：

| 源 | 地址 | 改法 |
|---|---|---|
| 主源 Cloudflare Worker「moment-ops」 | https://moment-ops.overtrees.workers.dev/ops.json | 改 Worker 脚本内的 OPS 常量后重新部署（见下） |
| 备源 GitHub Pages（仓 `Overtrees/moment-ops`） | https://overtrees.github.io/moment-ops/ops.json | 改仓内 ops.json 并推送（Pages 约 10 分钟缓存，App 拉取带时间戳参数绕过） |

主源改法：

1. 编辑 `~/workspace/tree-sync/moment-ops-worker.js`
   顶部的 `OPS` 常量（只动白名单字段）。
2. 用 Cloudflare helper 部署（经典 `addEventListener`
   格式——helper 的 workers put 不收 `export default`
   模块格式，写错会报 10021）：

   ```bash
   python3 ~/workspace/custom-connectors/custom.cloudflare/bin/cf.py \
     workers put --account <Overtrees 账号 id> --name moment-ops \
       --file ~/workspace/tree-sync/moment-ops-worker.js
   ```

   账号 id 用 `cf.py accounts` 查（Worker 在 Overtrees
   账号下，不在个人账号下）。
3. Worker 响应带 `Cache-Control: no-store`，部署即生效。

App 侧消费：启动判定消费缓存指令（forceSafeMode /
disableSteps），联网刷新在主页加载后后台进行；每次成功
拉取在 Diag 记一行
`OPS directives fetched src=<worker|github> steps=<n> forceSafe=<0|1>`——
运维时先查这行确认指令到达。

> 注：曾试过 Cloudflare Pages 直传托管同一文件，API 报
> 成功但边缘持续空 500，已弃用（空项目留置）；不要再
> 往 Pages 直传方向折腾，备源走 GitHub Pages。

### 5.2 救援 / 安全模式

- 原生：启动步进集中定义在 `MomentLaunch.swift`
  （LaunchStep + 哨兵文件 launch-sentinel.json 原子直写）；
  连续启动未完成达阈值 → 下次启动进安全模式，救援页
  （`MomentRescue.swift`）只依赖 Diag 与文件元数据，可
  导出诊断 / 尝试正常启动 / 检查热修复。规格与后续
  R2 / R3（只读开库、看门狗等）在
  `docs/reports/v0.9.md`。
- Web：救援层内联在 `rust/apps/web/index.html`（加载快照、
  12 秒看门狗、`?rescue=1` 直达面板；修复动作只注销 SW
  与清 Cache Storage，**绝不动 IndexedDB / OPFS 站点
  数据**）。每次 Web 部署的基线都含救援层，不得破坏
  其独立性（R32）；站点数据纪律见 `DEVELOPMENT.md`
  二章（R45）。

### 5.3 Web 生产部署

部署判据（R30）：构建 `bash rust/apps/web/build.sh`；
部署走仓内 Cloudflare Pages API 部署器
`scripts/deploy_api.py`（单源；仓外副本已标注退役，
勿再用）。部署两步：归档显式步（dist 原样落
`~/workspace/moment-releases/<戳>`）+ 部署器部署，
再以仓内 `python3 scripts/verify_live.py --stamp <戳>`
核对 **LIVE == ARCHIVE**（index 剥 config 逐字节、
其余文件 md5、sw VERSION、天气 key 仓外核值、部署
必跑档探针、已知红基线对账）为完成判据，不靠业务
接口猜测部署状态；退出码不被管道掩盖、部署后核
线上实读。生产域浏览器探针经 `scripts/launch.mjs`
（`MOMENT_PROXY`/`MOMENT_CDP_URL`）或云浏览器等价
路径；本机 Chromium 出网受限，自服务探针 live
模式 SKIP-LIVE 明示、不假报线上 PASS。天气 key
注入见 2.5（R31），救援层基线见 5.2（R32）。
判定：verify_live.py 全等才算部署完成。验证：
scripts/verify_live.py。生产戳记在 CONTEXT.md
「当前状态」节与 CHANGELOG「Rust 版生产里程碑」节。

### 5.4 App 内 MCP 桥

状态：**已接通**（2026-11-27 真机活验起持续在用；
中继 moment-bridge.overtrees.workers.dev）。
现行工具面 **47 件**，能力位（scopes）**read + write +
ops**（配对时在 App 内勾选，read 恒开）。
**设备指纹、配对密钥等凭据值不入任何文档**，只记
「在哪、按什么规矩取用」（同本文首与 2.4 的口径）。
方案与落码见 `docs/archive/bridge.md`、
`bridge.md`、`v0.9.md`；
桥 M1–M3 全链（方案 / M1 / M2 / M3 方案 / M3a / M3b / M3c）
2026-12-02 已按链归档至 `docs/archive/bridge/`（链索引见
该目录 `INDEX.md`），后续单点修复报告仍在 `docs/reports/`；
日常操作与排障以连接器 doc 为准
（`~/workspace/custom-connectors/custom.moment-bridge/CONNECTOR.md`），
中继部署法与坑见 ios-dev-linux 技能
`references/mcp-bridge-relay.md`，此处只记验活与桥景调用口径。

在线条件：**桥只在 App 前台时在线**——后台挂起即
断连属设计行为，后台时段的 app_offline 不作失败
结论；Diag 读取与场景驱动须趁 App 在前台时跑。

验活：

```bash
python3 ~/workspace/custom-connectors/custom.moment-bridge/bin/client.py list-tools
python3 ~/workspace/custom-connectors/custom.moment-bridge/bin/client.py call-tool \
  --name bridge_status --arguments-file <含 {} 的 json 文件>
```

`bridge_status` 每次会话先打，核对清单哈希与端内
一致；`app_state` / `diag_tail` 可回真机数据。

桥景调用口径（两类驱动，勿混用结果通道）：

- **UITest 驱动景**（核心编辑场景：`enter_split` /
  `slash_menu_flow` / `hashtag_pill_roundtrip` /
  `md_dual_state` / `md_dual_state_cycles` 等）：
  先 `uitest_run {"scenario": <名>, "dryRun": true}`
  取 actionToken（60 秒有效），再带 token 实跑，
  结果走 `uitest_get_result {"runId": …}`。
- **scenarios 景**（如 `editor_selection_crossline`）：
  `scenarios_run` 发起，结果走 `scenarios_get_result`。
- `snapshot_restore_drill` 须显式 `armRestore: true`
  武装才执行恢复，未武装只做演练判读。
- `export_probe` 为导出保真探针，现行 **140 项起**（CI 行为锁：下限 140 + 关键项在位 + 零失败，不锁精确总数；线 AM 增 md_bundle 资产包六项；线 AK 增 html_corner_radius 等几何面；线 Y 增 pdf_long_tail_visual），
  每版装机后全项跑（见 8.6 发布 E2E 清单）；日常只在
  导出面改动时按 html/md/pdf 收窄，由
  `tests/run_ios_scenarios.sh` 点名。
- `slash_menu_flow` 已由 `md_dual_state` /
  `md_dual_state_cycles` 代替，日常不再点该旧名。
- 日常选哪些桥景见 `tests/run_ios_scenarios.sh --list` /
  `--from-diff`。诊断日志（`diag_tail` 等）用于判读与
  定位，不是冒烟入口。

---

## 六、红线与口径速查（指针）

纪律真源分工（单源规范见 `DEVELOPMENT.md` 7.9）：
开发红线六条正文在 `CONTEXT.md`「开发红线（单一
真源）」；开发纪律正文在 `DEVELOPMENT.md` 一/二/
三章；设计定案在 `DESIGN.md`；平台判据在
`PLATFORM.md`；架构定案在 `ARCHITECTURE.md`；流程
纪律正文在本手册（R30–R37、R46，节号见
`DEVELOPMENT.md` 第〇章索引）。本文不复述他源
条文，只引编号；表述冲突时以各真源为准。接管
冷启动复测（第 0 节）的判卷依据即第〇章索引。

---

## 七、当前状态与队列指针（截至 2026-12-19）

**状态单点维护**：项目现行状态（版本、生产戳、在途
批次）以 [`CONTEXT.md`](../CONTEXT.md)「当前状态」节为
唯一维护点，本节不复述状态账，只记队列门控与推进
规矩；逐版账在 `CHANGELOG.md` 与逐版 release 报告，
专项报告全索引在 `docs/DOCS.md`，阶段回顾最近一期在
`docs/retrospect-*.md`、旧五期已归档 `docs/archive/retrospect/`（索引见 DOCS §二）。

队列门控（状态事实以 CONTEXT 为准，本节只记门）：

- 后续批次启动门逐项写在 CONTEXT 待办与各专项计划，
  不在本节另立队列。
- **主干口径（2026-12-06）**：`main` 为双端代码与
  文档真源，发布支自 `main` 分出、合回 `main`，
  不再长期三树分叉；合流冲突逐块处置并点名。
- Web 部署门：CI 转绿（报全绿以 CI 为准，含测试（R25）
  编译）且本机部署必跑档分诊清零（已知红基线登记
  除外），过门后走 8.2 部署链，部署判据仍为
  LIVE == ARCHIVE。
- **PDF 阶段二**：已于 2026-12-07 落码全链路通并随
  生产戳 `b2f873ae86` 上线（账见
  `docs/reports/v0.9.md`）；
  单长页一页合成 12-09 落地，iOS 面真机终判未报，
  本项已结、不再设启动门。
- 长线定案：多人 / 同步 / 真 iCloud 等自有 Apple
  Developer Program 就绪后在原生端接入，当前只留
  provider 接口缝；签名证书为测试签名（零 iCloud
  容器授权），卖家签名路线已关闭，不在此方向投入。

队列推进规矩：

- **组版门**：一组版本候其重构件全齐再组，不分批
  上车；合流后全量验证合并跑一次（口径见
  `DEVELOPMENT.md` 第三章），各线只做落码 + 本线
  定向断言/探针，不逐线抢跑全量。
- **串行令牌**：全量构建与整档验证单线串行，取令牌前
  查进程、负载与磁盘水位（见 8.10）；模拟器验证走
  Revyl/Actions、tree 只出真机 ipa，Web 全量在本机跑、
  不占 tree 令牌。等待解耦先行：不影响交付物的等待与
  交付解耦并行，未验项逐项列明。
- **逐批推送、不攒批**（3.7）；队列内工作连续
  推进、不逐项等确认，装机动作与真机终判留用户侧。

---

## 八、可复用链路

已跑顺的链，遇到同类任务直接套，不重新发明流程。
细节仍以各节正文与 `DEVELOPMENT.md` 为准，本节只列链形。

### 8.1 出包链（iOS）

> 教训指针：DEVELOPMENT 六·6.7「出包门」第 51–54 条

tree 出包（本机 Web 全链、iOS 只落码 + 编译级自检，
见 2.1 / 2.2）→
小批文件 `push_small.py` 传构建机并拷入克隆（3.4）、
组版合流走 bundle 同步（8.7）→ 构建机上先
`bash rust/apps/ios/tools/doctor_ios_native.sh`（§2.6）全绿 →
`smoke_ios.sh` 出包门绿（默认契约 + 本批相关；`--full` / 棵切才全量四阶，3.5 / 4.1）→
`verify_ios.sh` 分组断言随批补锁（4.2）→ `build-app2.sh`
打包、取包并 md5 对账（3.6 / 8.11）→ 交付覆盖
安装、发布 E2E 桥验收口（3.8 / 8.6）→ 同批同步
`CONTEXT.md` 现行状态节（现行包版本与队列，状态单源见
`DEVELOPMENT.md` 7.9）。

### 8.2 Web 部署链

> 教训指针：DEVELOPMENT 六·6.4 第 16 条、六·6.5 第 31 条

`bash rust/apps/web/build.sh` 完整构建（生产口径恒带
`MOMENT_SQLITE=1`，见 3.9）→ `bash scripts/verify_rustweb.sh`
静态门 → 天气双 key 只注入部署 staging 副本并核对
仓库与归档保持无 key 干净版（`DEVELOPMENT.md` 第四节）→
归档显式步（dist 原样落 `~/workspace/moment-releases/<戳>`，
归档保持无 key 干净版）→ 部署器（`scripts/deploy_api.py`，
仓内单源）部署 staging → 以 `python3 scripts/verify_live.py
--stamp <戳>` 核对 LIVE == ARCHIVE 为完成判据（index 剥
config 逐字节 + 其余文件 md5 + sw VERSION + 天气 key 仓外
核值 + 部署必跑档探针对归档起服 + 已知红基线对账，末行
`LIVE == ARCHIVE <戳>`）→ 线上实读（生产戳与页面实读
对账，不靠业务接口猜部署状态）→ 同批同步 `CONTEXT.md`
现行状态节生产戳（状态单源见 `DEVELOPMENT.md` 7.9）。
分级执行：部署必跑档
（manifest `tiers.deploy`，随 verify_live）每次部署跑；
夜间全量档合流后跑一次；L3 按需点跑。生产域浏览器探针
（`--probe-base live`）：本机 Chromium 出网受限（2.1），
经共享启动器 `scripts/launch.mjs` 的 `MOMENT_PROXY` /
`MOMENT_CDP_URL` 外接，或走云浏览器等价路径打生产域；
自服务探针（忽略 BASE）在 live 模式显式 SKIP-LIVE，
不假报线上 PASS。部署前置门：CI 转绿（本地绿不替代，
报全绿以 CI 为准）且本机部署必跑档分诊清零；红先按（R25）
真缺陷/探针漂移/基线红/环境抖动分诊，改判注血统，
复跑红支清零（登记已知红除外）才部署。

### 8.3 定因 → 根治 → 断言 → 真机终判链

> 教训指针：DEVELOPMENT 六·6.7「证据分层」第 55–59 条、「探针真路径」第 60–64 条

先取证定因：排查定位以通读代码及联动消费方、理解
设计意图为基础（R01），Diag 日志 / .ips / 真机现象为
运行时证据面，结论按 proven / inferred / unknown
分级（4.5）→ 景只作辅助交叉验证，按 L1/L2/L3 分级
配置、只有最核心决策面配景，等级内其余功能视情况
加诊断留痕（R52）；景执行合并到出包固定包一次跑消费方景
→ 探针/测试/回归配套落地前先评估必要性与临时性
（R51），临时手段用后撤除 → 判别景
结论转产品落码前逐层对齐层差并留对齐账（R55）→ 回到
根源根治（R02）→ 真机
证伪后先补门禁缺口再修产品 → 每处修复同批配机制断言与
负对照（R16）→ 验收面
与失败面同级：交互类只有用户真机（或同引擎）结果算
终判，无头通过只算参考，未过终判不算关闭。

### 8.4 场景量法定罪链

> 教训指针：DEVELOPMENT 六·6.2 第 4–10 条、六·6.5 第 26 条

探针纪律判定见 `DEVELOPMENT.md` 三章（R29）；
断言判据见同文一.19（R51）。本链只记量法定罪
流程：场景 / 探针报红先查量法本身——场景期望是否
写错、探针地标是否仍对准目标（页面结构变更后
地标与量法同步复审）、计数与身份是否对对对象、
量测是否读了动画进行中的未落定值 → 量法排除后
才定罪 App 本体；量法有错就修场景 / 探针并留
记录，不拿量法错误反推产品缺陷。景红先代码层
定性真红/假红，假红登记放行不阻塞出包。

### 8.5 文档沉淀链

> 教训指针：DEVELOPMENT 六·6.7「文档双口径」第 75–77 条

结论产生即时入对应 MD，不攒批：本地 git 提交后即时
按性质更新对应 MD（R06），不攒批到报告期。红线与口径入根规范
（`DEVELOPMENT.md` / `DESIGN.md` / `ARCHITECTURE.md`），
版本事实入 `CHANGELOG.md`，流程变化入本文 → 专项
过程与证据（定因链、实测数、断言账）按迭代版本合并入
`docs/reports/v<主.次>.md`：不再一线一文件，线收口时即时
追加一条精简条目（定因/修复/验证/遗留）进当前版本文档
对应节，release 出包账同理并入版本节「## X.Y.Z 出包账」；
版本文档索引见 `docs/reports/INDEX.md`，归档主题合并见
`docs/archive/INDEX.md`（2026-12-20 线 BD 改判，原一线一
报告口径退役）→ 阶段性回顾归并（retrospect 与
`docs/DOCS.md` 总索引）把 reports 结论提升为现行
口径，索引覆盖全量、处置逐笔列账。

### 8.6 发布 E2E 清单（每版装机后一趟跑完）

> 教训指针：DEVELOPMENT 六·6.7「出包门」第 51–54 条

固定包、缺一不算收口（桥景为出包硬门）：

- **交付前核包**：核对包内确含本版所称全部修复提交（R56）
  （版本串、FFI parity、所称机制在包三项对账，账入
  release 报告）；每项视觉修复附修复前后同景图（设备
  尺度放大判读），无同景图不记有效。布局/子页补齐
  须覆盖 iPhone/Duo/iPad/Web 同谓词面、各形态同景图
  齐备才记完成（R58），缺形态图登记缺口排补景。
- **交付前**：先在桥上真打开编辑页验证（点开备忘
  进编辑页不崩、键盘升起关键控件可见可点），
  **不得让装机者当第一测试人**——构造期崩溃类
  故障必须在交付前被桥景拦截。
- **采样/层级固定包（B1′/B2′，2026-12-17 入册）**：
  出包前 dispatch audit 必跑 `launch-underlay-top`
  负对照（判定失效须红）与 kb-corner2 四景
  （search/weather×浅/深）全量像素账；push 核心景
  复用扫描（B1′/B2′）与路径触发三景不替代出包
  固定包。判据见 §8.18.5。
- **装机后一趟**：`export_probe` 全项（现行 140 项起）
  + 核心桥景 `md_dual_state` / `md_dual_state_cycles` /
  `hashtag_pill_roundtrip` / `enter_split` /
  `editor_selection_crossline`；调用法见 5.4，
  须趁 App 前台在线时跑。
- 判读附 Diag 时序对账（关键记行按预期序出现），
  只有静态绿不算收口；红项先分清探针/桥量法问题
  还是产品 bug，proven 才动产品码（8.4）。Diag 在此
  是证据，不是另跑一类覆盖测试。日常改动不要用本清
  单全项代替，按 `tests/run_ios_scenarios.sh` 只跑相关桥景。

### 8.7 合流硬门链路（组版）

> 教训指针：DEVELOPMENT 六·6.5 第 31 条、六·6.7「调度解耦」第 79 条

合流硬门判定见 `DEVELOPMENT.md` 三章（R50）。
流程：各线落码 + 本线定向断言 → 合流到统一树 →
**本机先跑合流硬门** `verify_ios_merge_gate.sh`（工作树
干净 + 静态段 + 文档门全绿，登记册逐项核对走
`docs/REGISTRY_CHECKLIST.md` 单点清单）→ bundle
同步构建机（8.11）→ 构建机出包门绿（`smoke_ios.sh`，4.1）→
分片拉回 ipa 并 md5 对账（8.11）→ 交付 → 8.6
发布 E2E。中间提交不跑全量，全量只在合流树合并
跑一次（`DEVELOPMENT.md` 第三章）；合流门未绿
不得同步构建机。

### 8.8 计数锁改判流程（文件增删时）

> 教训指针：DEVELOPMENT 六·6.7「探针真路径」第 64 条、「场景隔离」第 89 条

构建遍计数锁（逐文件基数 = 每文件在全部构建遍
输入名单中的出现数；总遍数 = swift-frontend 调用
总数）随文件增删同批改判：

1. 新增文件：登记构建遍（以其为 primary 的一遍 +
   进全部遍输入名单 + 链接行加 .o），基数与总遍数
   各 +1；删除文件：**整遍删除其 primary 遍**并摘
   链接行 .o，只删输入名单会留下悬空 primary、
   计数与构建双双漂移。
2. 期望值一律按**合并树实测**改判并在断言处注
   血统（何批、何因、旧值→新值），不凭记忆改数；
   锁的是机制（每文件恰一 primary 遍、输入集恒等）
   不是病灶结构。
3. 改判后跑合流门，由门枚举剩余红逐项处置，
   不逐个猜。

### 8.9 探针就绪门（Web 探针起手纪律）

> 教训指针：DEVELOPMENT 六·6.6 第 40 条

探针首交互**禁固定睡眠**：导航后开屏覆盖窗约
1.5 秒、退场时刻逐次漂移，固定 700/900ms 定时
会落入覆盖窗内致假红。统一就绪门：等开屏退场
+ 目标根落定（条件轮询，上限 15 秒）→ 交互 →
落焦/效果验证 → 未达重点一次。新探针起手即带门；
存量固定睡眠起手逐支整替，整替时判据不动、
原版负对照同签名复红才算定因（量法定罪见 8.4，
测试面登记见 `TESTING.md`）。

### 8.10 构建机磁盘水位与清盘规矩

> 教训指针：DEVELOPMENT 六·6.5 第 30 条

构建机稀缺面是磁盘与 CPU：重活（全量构建/冒烟）
开工前先查水位——可用余量 ≥2.5G 才开重活，
<1G 禁新构建；构建中余量跌破下限先停再清，
不在低水位硬跑（存储满会把单测红伪装成产品红）。

清盘规矩：只清已收口线的可再生产物（旧 bundle /
构建产物 / 过期留存 / 旧 ipa）；清前逐目录核无
在跑进程引用；**禁通配删构建目录**；清理逐项
列账（清了什么、回收多少）；**工具链面（SDK /
工具链目录）永不入清理面**，源码克隆、git 历史、
用户数据、钥匙串不动。

### 8.11 bundle / ipa 分片传输（通用参数）

> 教训指针：无教训沉淀（本链为传输参数账，第六章无对应教训条）

执行通道不转发 stdin、单命令过长会被截断，文件
传输一律分片 + 对账：

- **bundle 同步**：`git bundle create <文件> <分支>
  ^<基点>`（分支名形式，基点提交须已在构建机克隆
  中存在）；base64 分片传输，单片原始字节 ≤16KB、
  单命令总长控制在约 30K 字符内；传完 md5 双侧
  对账再 fetch。构建机上已 checkout 的分支 fetch
  到 `refs/tmp/*` 再 checkout，不直接覆盖当前分支。
- **ipa 拉回**：500,000 字节一片逐片拉取、逐片
  解码长度校验，本地组装后与远端 md5 对账一致
  才算取包完成（3.6 的取包脚本同此参数）。
- 分片脚本放临时区、用时现写，不依赖上次会话
  残留；传输中断从断点片续，不整包重传。

### 8.12 主干合流与全量分诊链

> 教训指针：DEVELOPMENT 六·6.6 第 44、47 条

发布支与部署支合回 `main`：整树合并、冲突逐块
处置（两边机制并存、直接矛盾以生产现行为准并
点名丢弃项）→ 文档门与静态门全绿 → CI 转绿
（测试编译在内，本地 `cargo check` 不替代）→
本机 Web 全量分档 + tree iOS 冒烟 → 红项分诊（真缺陷修复 + 断言随行；
探针漂移改判注血统；基线红登记不擅修；环境
抖动单跑复现定性）→ 复跑红支清零 → 部署
（8.2）。分叉期间的产品变更在合流批集中暴露
探针漂移，分诊结论与教训同批入册
（`DEVELOPMENT.md` 教训 44）。

### 8.13 线上消费方红项分诊（可复用）

> 教训指针：DEVELOPMENT 六·6.6 第 47 条、六·6.4 第 16 条

推送并部署后先跑部署必跑档：`python3 scripts/verify_live.py
--stamp <戳>`（字节全等 + `tiers.deploy` 探针 + 已知红
对账，已知红基线缺省读 `tests/l1_known_red.txt`，转绿报
BASELINE-DRIFT 须删行）；定向套件按本批改动面补跑。生产域直打用
`--probe-base live`（本机 Chromium 出网受限时走云浏览器
等价路径，见 8.2）；自服务探针 live 模式 SKIP-LIVE 明示，
其 PASS 不算线上证据。红项按下列顺序处置，避免把套马
当回归：

1. 记下线上戳记与归档是否一致（verify_live 末行）。
2. 同构造在本机复现；能复现则对照 `DESIGN.md` / AL 规则定性。
3. 产品符合定案 → 只改探针（类名、双态构造、焦点读法、已退役
   UI），注血统后重跑该套。
4. 产品不符合定案 → 改产品 + 补/扩探针；导出类先查 MIME 嗅探。
5. 分诊结论写入当版 `release_*.md` 或 `deploy_web_*.md`，教训
   入 `DEVELOPMENT.md` 第六章 / `TESTING.md` 套马节。

### 8.14 推前锁面收口（斜杠项数 / wasm 预算）

> 教训指针：DEVELOPMENT 六·6.6 第 48、49 条

`verify_rustweb` 推前红在锁面时：

1. **SLASH_CMDS**：菜单数组长度变更 → 同批改 §68 期望值。
2. **wasm 体积**：先 `build.sh` 干净重建再读实测字节；超预算
   按 +5% 与 8KiB 粒度规则续加预算并注血统，再跑门。
3. 两处都收口且文档门 / `cargo test` 绿后才推送（见 3.7）。

### 8.15 大批量任务多代理并行 + 动态补位（批处理机制）

> 教训指针：DEVELOPMENT 六·6.7「调度解耦」第 78–80 条

任务面大到单线串行明显拖慢、且能切成互斥文件面时，用多代理
并行批处理：主线只做切分、派单、合入核验与补位调度，测试
落点按实时资源动态分配、派线前定落点并写进派单，各路在
自有文件面内落码自验。本节是 `DEVELOPMENT.md` R34 并行落码
纪律（独立 worktree + 分支、只 add 自有文件、同文件同时只许
一条线）的操作展开；冲突时以 R34 与红线总册为准。

**切分规矩（派单前先切面，后派人）**

- **互斥文件面**：每路圈定明确的目录 / 文件清单，路与路之间
  文件集零交集；切分按文件归属，不按「功能的一半」切——同一
  机制跨端时按端切（Web 面 / iOS 面 / 门禁面），不按子功能
  横切同一批文件。
- **一文件单线占用**：任一文件同一时刻只归一路；派单清单里
  逐路列出占用面，主线维护占用账，新路开工前先查账再派。
- **冲突面不并行**：两路必然同改一文件、或一路的改动是另一路
  的前提（接口先行、生成物、计数锁基数）时，不硬并行——改
  串行先后，或把共享部分抽成先行小批落定后再分叉。
- **共享文件串行**：双端共用真源（如五语包、Diag 覆盖清单
  各端一份时归各端、合流登记册、现行文档、门禁脚本与探针
  基线）只归一路或留主线收口串行改，不许各路顺手同改；
  消费方只读不写，需要改时报主线排队。
- **worktree 隔离**：各路独立 worktree + 独立分支，只新增
  提交、只 add 自有文件，不 amend / rebase 他线提交（R34）；
  共用同一棵树时占用账更要逐文件点名，合入前逐路核对
  diff 文件集与派单面一致，越界文件退回该路处置。

**每路提示词模板（派单即套，缺项不派）**

```text
任务：<一句话目标 + 完成判据>
范围（只许改这些）：<目录 / 文件清单，逐项列全>
禁区（碰了即越界）：<他线占用面、共享文件、冻结机制>
冻结：卡块机制冻结不动；<本批其他冻结项逐项列>
改前：通读范围内相关完整源码，交代原意图与消费方；
      机制问题按 R02 处置（正文见 DEVELOPMENT 第〇章）。
收口：退役 / 删除类改动附零残留 grep（目标符号 / 文件名 /
      入口在现行代码与现行文档零命中，历史文档除外并点名）；
      每修复配锁行为的断言并入现行门禁；
      本路定向门禁绿才算收口（写明跑了哪几支、结果如何，
      全量整档不在本路跑，留合流后单线串行）。
回报格式：结论先行；改动文件清单；门禁实测（命令 + 红绿
      范围：本地 / CI、探针 / 真机、定向 / 全量分开写）；
      零残留 grep 结果；遗留与未验面逐项点名，不冒充全覆盖。
不提交 / 不推送 / 不部署，除非派单明示。
```

**补位调度（主线职责）**

- **完成即合入核验 + 空位补下一批**：某路回报收口，主线先
  核验（diff 文件集不越界、断言随行、定向门禁绿账属实、
  零残留 grep 复跑）再合入；合入后该空位立即补派队列中
  下一批，不等其他路全部完成才统一派下一轮。队列按冲突面
  预排：下一批与在跑各路文件面互斥才可补位，冲突则跳到
  队列中第一个互斥项，冲突项留待占用释放。
- **停滞点名重派**：某路约 15 分钟无进展信号（无阶段回报、
  无文件落盘、无门禁输出）即按停滞点名：先问清卡点（定因 /
  环境 / 范围不清），能解的当场解；解不了或无响应则收回该
  面重派新路，旧路已落盘的半成品逐文件核对后决定留用或
  回退，不让两路同时续写同一面。等待一律有界、分段回报，
  不无期限轮询。
- **构建部署整档单线串行**：全量构建、全量测试整档、部署与
  线上核对、出包冒烟只在合流后的统一树上单线串行跑一次
  （组版门与串行令牌见第七节）；各路只跑本路定向断言 /
  探针，不逐路抢跑全量、不并行占构建机与磁盘水位。整档红
  项按 8.12 / 8.13 分诊，修复再按文件面派回对应路或主线
  串行处置。

**防误伤清单（每路收口逐项自查，主线合入复查）**

- **只去目标面，不误伤机制本体**：退役 / 去除类任务只摘目标
  呈现面与入口，底层机制（Diag 记录、数据面、保存链）本体
  保留；删符号前先查全部消费方，消费方未清零不删定义。
- **替代入口确认**：被去入口承担的用户路径须有替代入口在位
  （或明确裁定无替代），替代入口实测可达才算收口，不留
  死路。
- **历史文档不改**：证据层与归档层（`docs/reports/`、
  `docs/archive/`、阶段回顾）正文不回改；现行口径只改现行层
  文档并同步索引，历史命中在零残留 grep 中单列豁免并点名，
  不为凑零残留改史。
- **行为锁改判不弱化**：门禁 / 探针断言随机制变更改判时锁
  新行为并注血统（何批、何因、旧判据→新判据）；禁为过门
  放宽阈值、删断言或把行为锁降成文本锁，改判后须有负对照
  证明新锁仍能抓住同类回归。

**本批实例：诊断浮点去除三路切分（2026-12-08）**

目标：去除双端诊断浮点呈现面，Diag 记录本体与替代入口保留。
按端与门禁切三路，文件面互斥：

| 路 | 占用面 | 要点 |
|---|---|---|
实例（浮点去除三路切分，不作条文）：

| Web 路 | `rust/apps/web/`（源码、样式、五语包、Web 覆盖清单） | 浮点模块与挂载点去除、失败提示走替代呈现；五语包为共享真源，只归本路改，iOS 路只读 |
| iOS 路 | `rust/apps/ios/app/` Swift 面（含 Diag 覆盖登记） | 浮点呈现去除、Diag 记录与覆盖登记保留对账；不碰五语包与门禁脚本 |
| 门禁路 | `scripts/`、`tests/` 探针与基线、现行文档 | 行为锁改判注血统、探针地标随结构复审、零残留 grep 与文档口径同步；历史报告不改 |

三路各自定向门禁绿后由主线逐路核验合入，空位补下一批；
合流后 Web 构建部署整档与 iOS 出包冒烟单线串行（8.1 / 8.2），
真机终判留用户侧。切分判据可复用：跨端同机制任务默认按
「Web 面 / iOS 面 / 门禁面」三路起切，共享真源归产生端一路、
消费端只读，文档与基线归门禁路串行收口。

### 8.16 线收口即删 worktree + 分支（清理机制）

> 教训指针：无教训沉淀（清理规矩在 8.10 与本节链内，第六章无对应教训条）

并行线合入 main 即收口，收口动作含清理，不攒批：主线合入
核验通过后同拍执行 `git worktree remove` + `git branch -d`
（已合入分支），并 `git worktree prune`。未合入但已被 main
等价取代的线，凭证据（取代提交 / 等价机制在位实测）删
worktree + `git branch -D`，证据记入当批汇报。dirty 残留
分档处置：仅未跟踪工具残留（.revyl/、模拟器构建脚本）与
模拟器版本 bump 残留直接随 worktree 删；有实质内容的
dirty 先保全提交到原分支再审计——与 main 对比已被取代的
弃、独有增量列清单派专线 rebase，不盲删、不长期挂
worktree 占磁盘（每棵 worktree 含 target/ 可达数 GB）。
detached worktree 同口径：HEAD 为 main 祖先且 dirty 属
残留档即删。保留清单只许三类：进行中线、待合入新分支
（只留分支不留 worktree）、独有增量保全分支；进度报点名
停滞残留时主线当拍清扫，不重复点名。实例（不作条文）：
2026-12-08
54 worktree / 52 分支清至 3 worktree / 5 分支，释放约
76GB。

### 8.17 云端拼音组词验证链（2026-12-15 补齐）

> 教训指针：DEVELOPMENT 六·6.7「探针真路径」第 60、61 条

云端浏览器是桌面 Chrome、无输入法插件，文本注入直接
上屏、无组词预览，不得冒充九宫格验证。三层分工：

1. **注入模拟（云端可跑）**：`scripts/cloud-ime-inject.js`
   粘贴/求值进页面后 `__mnCloudIme.compose(steps, commit,
   {keepPreview:true})`——事件序 compositionstart →
   (compositionupdate → beforeinput → input)* → 上屏
   beforeinput(insertText) → input → compositionend，
   marked text 下划线 span 模拟 Safari 形态，九宫格
   按键映射 `pinyinToKeys`。判据 `snapshot().caretAtMarkedEnd`
   （caret rect 贴末字 rect 右缘、同行）+ 预览截图判读。
2. **本地真组字序列**：`probe_ime_composition_caret`
   （Chromium CDP `Input.imeSetComposition` + WebKit
   合成序列）锁应用侧摘锚/恢复机制；`probe_cloud_ime_inject`
   双引擎锁注入机制本身，`MN_CLOUD_IME_PROD=1` 对生产域
   WebKit 实跑长拼音折行截图（本机 Chromium 出网受限、
   WebKit 可达生产域）。
3. **真九宫格终判**：只有真机 Safari / 内置浏览器接管
   能产生真 marked text 亲和形态，注入模拟与 CDP 序列
   均不替代；报绿须标层级（注入模拟 / CDP 真序列 /
   真机），不得互相冒充。

### 8.18 键盘采样面判别链（2026-12-16 定案，12-17 真机终判通过）

> 教训指针：DEVELOPMENT 六·6.7「采样双条件（R53）」第 65–67 条、「序位战」第 68–70 条

玻璃键盘角区异常先判别再落码：①逐层几何账（frame/
safeAreaInsets、角区图层账）实证排除安全区/帧适配缺陷；
②红底/像素账判别采样面归属与采样链透明（祖先链任一
不透明层截断采样）；③三事实同账验收——contents 绘制面
在位且帧延展到键盘顶之下、祖先链全透明、无满幅不透明
前挡层；④四景（搜索/天气×浅/深）像素达标（角区=页底色、
whitesegs=0）才入包。判别景转产品前逐层对齐层差（R55）。
判据与事件见 `DEVELOPMENT.md` 六·采样双条件（R53）；红线口径
R53（`DEVELOPMENT.md` 一.20）。本节下文为可复用机制全账，
事件证据链见 `docs/reports/v1.3.md`
与六·采样双条件（R53）、六·序位战。

**8.18.1 远程键盘 backdrop 采样模型**

系统玻璃键盘的 backdrop 只采样应用窗层级内的 **UIKit
绘制面**（layer contents 承载的绘制）：

- **进采样面**：contents 承载的 UIKit 绘制（UIView 自绘、
  UITextView 内容绘制、卡片真实绘制呈磨砂即此理）。
- **不进采样面**：SwiftUI 色层（`Color`/`T.bg` 类视图）与
  `backgroundColor`——涂任何色都无效，涂色机器整套已退役
  （六·采样双条件（R53）-02）。窗背/过渡背/容器背同理不采样。
- **无面回落**：键盘圆角外角区采不到绘制面时系统回落
  纯白 (255,255,255)，即「两侧白角」形态；键盘内磨砂区
  采到页底色呈正常色，故白只出现在圆角外三角。
- **取面规则**：backdrop 自后向前取首个不透明面——采样
  链上任一不透明层（祖先链或满幅前挡层）都会被取作
  采样面截断其后绘制面（8.18.2）。

推论：键盘下必须有一张延展到键盘顶之下的 UIKit 绘制面，
且它与键盘之间不得有不透明层。编辑页天然满足（UITextView
绘制满幅），首页/设置页只有 SwiftUI 色层，故白角只在
非编辑面出现——新面接入键盘时先按此模型查绘制面。

**8.18.2 双条件：承载面 + 采样链无不透明前挡**

R53 双条件须同时成立，缺一即白：

1. **承载面在位**：根 ZStack 背层 `KbBackdropSurface`
   （`MomentStatusBarRoot.swift`，`MomentApp.swift` 根组装）
   ——UIViewRepresentable 绘制面，`backgroundColor=T.bgUI`
   （动态色浅深自适应，单点 `MomentTokens.swift`）、
   `isOpaque=true`、不交互、identifier `kb-backdrop-surface`
   认面，`ignoresSafeArea([.container, .keyboard])` 满幅延展
   到键盘下。放置与序位归 SwiftUI 所有（ZStack 背层恒在
   内容之下），结构上不可能盖内容。
2. **采样链无不透明前挡**：面→窗祖先链全透明，且窗内
   无满幅不透明前挡层。教训实锤：导航 `HostingView` 白底
   满幅层（frame=窗 bounds、layer.contents=nil、底色不透明）
   会被 backdrop **取作采样面**（不只是挡）——面在位、
   coverage 曾报在位、角区仍采白。故前挡判定须认
   「满幅 + 无 contents + 底色 alpha>0.95」三事实并清之。

窗本体除外：窗底色单点 `T.bgUI`（`MomentSplashHost.swift`
退出开屏后落定）作兜底，链清后窗底色亦可被采样
（藏面负对照实证，8.18.4），与承载面同色视觉零变化。

**8.18.3 三点收敛：清链单点与复位时序**

清链实现单点 `KbBackdropChain.clear(window:trait:)`：
认面后清面→窗祖先链底色+非不透明，再全窗扫满幅无
contents 不透明层清之（窗本体与面本体除外）。容器侧
`applyBackdrop()` 另清容器→窗链并调清链单点，只写属性、
不改层级，布局期幂等。

SwiftUI 会在布局/更新后复位宿主底色（导航 HostingView
白底、平台宿主不透明），单点清链时序赶不上复位，故
三调用点收敛——任一时点复位，下个调用点即重认：

| 调用点 | 时点 | 覆盖的复位 |
|---|---|---|
| 容器布局 `applyBackdrop()`（`ContainerViewController.viewDidLayoutSubviews`） | 容器布局落定 | 容器/宿主底色复位 |
| 面更新 `KbBackdropSurface.updateUIView` | SwiftUI 更新面 | 平台宿主不透明复位 |
| 托管布局落定 `StatusBarHostingController.viewDidLayoutSubviews` | SwiftUI 布局落定后 | 导航 HostingView 白底复位 |

新宿主/新导航层接入时按此表核：复位发生在哪个时点之后，
清链调用点须在其后；缺时点即补调用点（R02）。

**8.18.4 判别方法（定因 proven 才落码）**

按序执行，结论未出不落码（R55 层差对齐同查）：

1. **几何账排除适配缺陷**：逐层 frame/safeAreaInsets
   （容器 bounds=窗 bounds、键盘前后 safeAreaInsets.bottom
   恒定、布局引导一步落定无振荡）；纯 `UIHostingController`
   交叉对照同达标即排除容器缺陷。采样换色不算根治，
   证适配缺陷则绘制面方案降掩盖不入包（六·采样双条件（R53）-03）。
2. **采样矩阵认面**：候选面满幅红 + 剥离其余满幅底色，
   角区红=该面在采样面内（景 `kb-corner2`，
   `MomentSimKbCornerScenes.swift`）。窗根红底判别同理：
   角区变红证角区透到键盘下、白源在采样链而非键盘窗
   本地层（键盘窗树各层 bg=nil、无本地白层与裁切证据，
   子视图树原文判读确认）。
3. **图层账认前挡**：景 dump `OPAQUE-LAYERS` 清单 +
   子视图树原文（`MomentSimKbCornerDump.swift`）：逐层
   bg/alpha/frame 对账，满幅无 contents 不透明层即前挡
   嫌疑；修复前后 count 对照（如 3→2）留账。
4. **藏面负对照**：藏承载面后决策行须报 `none:hidden`、
   角区须透窗底（红底判别下 REDSCAN>阈值）——判定链对
   面缺席可检出才算非假绿；负对照三面同红（景判定 FAIL
   + 决策行报因 + 像素红）才算判定有效（R54）。
5. **像素账验收**：四景（搜索/天气×浅/深）角区像素=页底色、
   whitesegs=0（`scripts/kb_pixel_scan.py`）；深色景须等
   外观落定再截，落定超时红是场景时序红非产品红，
   分开记账。

**8.18.5 门禁与复用清单（现行景口径）**

- **决策行**：`APP kb decision coverage=<码> src=<面>
  host= style= kbTop= surfaceBottom= firstResponder=`
  （`kbDecisionLog`，didShow 单行 info 常开）。coverage
  认三事实：面在位（identifier+帧延展+可见+不透明）+
  祖先链透明 + 无前挡 → `repr-surface`；缺失按因报
  `none:no-surface|hidden|frame|translucent|chain-opaque:<类名>`。
  `src=search|weather|editor` 认第一响应者宿主链事实
  （安全输入祖先=weather、UITextView=editor），不靠
  kbTop 猜面；真机对账三路 src 分面读断点。
- **序位判定认事实**（R54）：identifier 认面 + 子视图序位
  + 祖先链，不认类名子串；coverage 须含序位在内容之下，
  只查在位不够（六·序位战-03）。
- **景口径（B1′/B2′ 省时变体，2026-12-17 用户批准入册）**：
  冷启像素扫描复用 push 核心景现成截图 `sim-iphone-home.png`
  跑 `launch_content_scan.py`（B1′，每 push 自动覆盖，边际
  秒级）；搜索·浅角区扫描复用 `sim-iphone-home-search-hit.png`
  跑 `kb_pixel_scan.py` whitesegs 判据（B2′）；两道扫描判定
  失效由合成负对照自测锁（纯底色图须红、白带图须检出，
  CI 核心景段 `SCAN-SELFTEST`）。kb-corner2 天气·浅/搜索·深/
  天气·深三景改路径触发：push diff 触及采样面文件清单
  （workflow 内 `KB_SURFACE_FILES` 单点维护）才跑，清单外
  零边际；dispatch audit 恒按入参跑。出包固定包（§8.6）
  必跑 launch-underlay-top 负对照与 kb-corner2 四景全量。
- **真机终判**：188 真机日志（2026-12-17）11 行 kb decision
  全 `coverage=repr-surface`、src 三路对账成立，白角目视
  解决——本链真机层已闭环；后续改动采样链须重走四景+
  真机对账，不得以模拟器绿替代。

**8.18.6 禁区**

- **外来子视图序位战**：禁止向 SwiftUI 托管视图插入外来
  满幅子视图并以序位复位维持——平台宿主 index0 每趟重钉，
  外来子视图被顶到内容之上满幅盖内容（启动盖层病源，
  六·序位战-01）。背景面归 SwiftUI 所有权或根视图自绘
  contents，无子视图。
- **涂色叠补丁**（R02）：不在采样面的层涂色无效；禁止祖先链逐层
  涂色、落定重涂、私有类名遍历涂色机器复活。
- **遮罩**：不用渐变遮罩/内容下沉柔化掩盖角区（用户裁定）；
  键盘顶边直线是玻璃面板顶边锐利→磨砂过渡，非裁剪，
  不以遮罩处理。
- **布局期层级变更**：`viewDidLayoutSubviews` 内零
  addSubview/insertSubview/removeFromSuperview（KBW-15 锁）；
  容器只记入窗账，不安装任何外来子视图。

### 8.19 几何落定补推链（2026-12-16）

> 教训指针：DEVELOPMENT 六·6.7「几何落定补推」第 81–83 条

键盘避让/图卡定高类几何缺陷按落定补推根治：①钳位读
落定值，落定（内容高变化含底距）后以原裁决单点重裁决；
②钳位发生排有界残差复检收敛到目标或账池耗尽，补推只
改 offset 不改高；③几何就绪前不裁决、不用旧矩形推滚，
单飞有界重试、就绪清账必达；④手动滚动只认手势期位移，
系统揭示滚动不记账。终局判据：caretBottom≤kbTop−41
（手机档）、clamped=0。双端同义实现。见 `DEVELOPMENT.md`
六·几何落定补推。

### 8.20 真机照片/日志判读链（2026-12-16）

> 教训指针：DEVELOPMENT 六·6.7「真机基准对照」第 93、94 条、「Diag分面」第 71–74 条

真机症状判读顺序：①先确认交互状态与操作上下文（滚动
后形变、横屏、流水开关、键盘态），脱离上下文不下结论；
②读 Diag 决策行（带来源面字段）按真路径复现定因，
proven 才落码，未复现写未闭并记录路径差异；③机制解释
先与自然基准对照（纯 UIKit 面、系统应用同面、达标面）；
④截图作形态证据、决策行与落定量测作数值证据；验证图
按设备尺度放大判读并附修复前后同景图。见 `DEVELOPMENT.md`
六·真机基准对照、六·Diag分面。

### 8.21 搜索久置脱钩链（2026-12-16）

> 教训指针：DEVELOPMENT 六·6.7「探针真路径」第 62、63 条

搜索久置后首点异常（键盘自动收起/弹不出）按脱钩链
定因：①真点按保持景复现（连发 activateSearch 掩盖
吞焦成假绿，只认真点按单次）；②查第一响应者探针与
焦点见证（didShow 见证 + FR 实查）；③verify 单发误杀
排查（条件等待替代固定睡眠，冷升起超窗不误杀）；
④修后 search-hold 真点按与横屏/Duo 形态景复验，
真机冷启/久置首点终判未报不记通过。见 `DEVELOPMENT.md`
六·探针真路径。

### 8.22 CI 景门禁链（2026-12-18）

> 教训指针：DEVELOPMENT 六·6.7「场景隔离」第 88–90 条

- **只跑消费方景**：景→消费面映射单点 `scripts/sim_scenes.tsv`；
  CI 默认跑消费方景+核心精简景（映射 `scripts/sim_consumer_scenes.sh`
  按 diff 计算），全矩阵仅合流门禁（`full_matrix` 入参 / merge
  分支 / main）。改动面无景消费时回退核心景并登记
  `REGISTRY-GAP` 补映射；新景入 workflow 必须同步登记注册表
  （消费面 + DONE 预算），verify_ios [268] 组锁。
- **等待窗令牌**：派发/落定/install 预算单点
  `scripts/sim_ci_lib.sh`（令牌值按派发停滞实测分布定版），
  景等待一律消费令牌或注册表 `done_budget_s`；硬编码短窗
  入景即红（[268] 腿一）。
- **实测帧通道**：景真点坐标只许认实测帧（场景写出的
  x=/y=、caretRect、布局片段矩形）；比例估算与字面数值
  坐标入景即红（[268] 腿二，白名单须带 owner:deadline）。
- **落定判读**：verdict 只认 DONE 落定后的量测；量测缺失/
  未 DONE 判 `SCENE-INCONCLUSIVE`（景侧无结论）不与产品
  FAIL 同判，核心景无结论仍判红；景内联 verdict 同样先认
  DONE，不得以 `exit 1` 绕过分流门；INCONCLUSIVE 景登记
  本手册 §4.6 假红登记册跟踪根治。
- **同头分叉**：同 headSha 一绿一红自动归假红候选，红景
  定向轮带 trace 复跑一次定性（`scripts/ci_divergence.sh`，
  复绿入登记册、复红转产品线）；禁止整档重跑凑绿，红项
  定向轮口径不变。
- **CI 结构**：build / scenes / matrix 三 job 并行、各自
  超时（build 30 分钟；scenes/matrix job 90 分钟、主步 75
  分钟；产物上传 10 分钟）；步超时与景判读红分账，不得把
  全矩阵时长不足记成景红；构建产物 bundle 完整性在 build
  步校验；Python 依赖 venv 单点安装、版本入
  `sim-versions.txt` 清单。
- **合入前本地门**：`bash scripts/verify_docs.sh` 与
  verify_ios [268] 组必跑；计数/清单红时一键再生
  `bash scripts/regen_counts.sh` 后复跑。

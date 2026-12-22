# Moment 全链路工作流（交接手册）


**本文目录**：

- [0. 接管第一步（十分钟清单）](#0-接管第一步十分钟清单)
- [一、项目全景](#一项目全景)
- [二、环境搭建](#二环境搭建)
- [三、日常推进流（以 iOS 一批为例，Web 见 3.8）](#三日常推进流以-ios-一批为例web-见-38)
- [四、质量门](#四质量门)
- [五、运维面](#五运维面)
- [六、红线与口径速查（指针）](#六红线与口径速查指针)
- [七、当前状态与队列指针](#七当前状态与队列指针)
- [八、可复用链路](#八可复用链路)



> 新会话接管先读本文；真源分工见第六节。
>
> **严禁写入任何密钥/令牌/密码的值**，凭据只写位置与取法规矩。

## 0. 接管第一步（十分钟清单）

1. 按 `docs/DOCS.md` 一「现行必读」顺序读前四份
   （CONTEXT → 本文 → DEVELOPMENT → ARCHITECTURE）。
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

项目是什么、双端状态与地址以 [`CONTEXT.md`](../CONTEXT.md)
为准，目录与模块结构以 [`ARCHITECTURE.md`](../ARCHITECTURE.md)
二为准，本节不复述。流程面只记两件：

- 仓库：GitHub `Overtrees/Moment`，本地 `~/workspace/Moment`；
  `main` 单工作树为双端代码与文档真源，落码与组版
  均在单树完成（单树纪律见 3.1 R34、组版门见 8.7）。
- 原版（React 版）只读归档在仓外（`~/workspace/.scratch/moment-original-archive-2026-11-25/`），
  只查行为规格，不再改动。

---

## 二、环境搭建

### 2.1 本机（Web 全链 + 落码机）

当前这台 Linux 云机（VM）：**Web 落码/测试/部署/线上验证
全链在本机**——构建、静态门、无头
Chromium 探针回归（`tests/run_all_tests.sh` 分档）、部署与
`scripts/verify_live.py` 线上核对都在本机执行；iOS 只做
落码与编译级自检（`cargo check` / `cargo test`、
`verify_ios.sh` 文本断言），编译出包归构建机（2.2）。
本机保留着完整 iOS 工具链（`~/ios-native/`，布局同 2.3），
仅作应急本地构建。本机 Chromium 出网受限（代理隧道对
浏览器拒绝、直连重置）：生产域浏览器
探针走云浏览器等价路径或 `MOMENT_CDP_URL` 外接 Chromium
（见 8.2），字节核对走纯 HTTP 不受此限。

注意：本机 `/tmp` 是 512M tmpfs——cargo 构建目录、accord
工作目录必须落在 家目录卷上（冒烟脚本已设 `TMPDIR=$HOME/.tmp`，
手工跑构建时照此办理），否则链接期会被撑爆。

**环境持久化（新对话/换人/换 AI 接手必读）**：
本机 VM 会被运行时替换，系统层（apt 装的包、/usr 下文件）
随替换丢失，home 目录持久。会丢的只有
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
吃旧缓存：提交后文件 mtime 可能早于产物，部署包会是旧
代码；提交后部署前
touch 相关源码或强制重编，并以整档探针核新行为生效。

### 2.2 构建机 tree（只 iOS 编译出包）

云机服务商上的一台机器（下称**构建机**；Debian 13，4 vCPU / 7 GiB，
`HOME=/data/home`），与放 SupplyKit 的业务机是**两个不同
的工作区**，互不可见。命令中的机器标识与
helper 路径为现行实例参数，换机时只改参数、不改流程。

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
- 分工红线见 2.1 与第七节。
- 机位优先级：iOS 模拟器构建测试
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
形态（合并+iphone-only，账见
`docs/reports/v1.3.md`）——`build-app2.d/10-tail.sh` 以 patched
accord 关 fallback、文档序 xcassets 在前、iphone-only 编译：
`moment.icon` 图层栈（Part245 facet，iOS 26+ 实时玻璃）+
`Assets.xcassets` 内同名 `AppIcon.appiconset` 中值去噪 legacy
扁平母版三外观（Part220，旧系统）+ LaunchBackground colorset
同 Identifier 并存。accord 缺失或未 patch
时 verify [8] 红、出包门拦下。改图标后重跑 `gen_legacy_icon.py`
再生 legacy 母版（SSIM180≥0.99962 门）再出包。构建注意：
actool/accord 以 .icon 包文件名 stem 为 catalog 内图标名，本 app
CFBundleIconName 为 `AppIcon`，构建先复制改名 `AppIcon.icon`
再编译（包内内容一字不动）。开屏静态帧由 `composite_launch.py`
按 `splash-layers/bounds.json` 合成（1179×2556，成品已提交）。
备选路径（非现行口径）：`.github/workflows/build-assets-car.yml`
（macos-26 + Xcode 26，手动触发）可在 CI 编译 Assets.car，
输入多一份 LaunchBackground imageset；产物回填目录现不在树内、
本地构建不消费（待裁定账见 `docs/reports/v1.3.md`）。

patched accord 版本账（`accord-merged-icon.patch` 一行：关
fallback 时不跳过与 .icon 同名的 .appiconset，复刻 Xcode 26.0
行为；未 patch 时 legacy 扁平图被吞，fallback 开时与上游
逐字一致）：上游 MiloLug/dine-accord v2.4.0，钉住 commit
`405ddf992c5837e55b51b41cb742f165e1bfe378`；构建法
`build_accord.sh`（clone→核 commit→apply patch→cargo build
--release→装 `~/ios-native/bin/accord`，离线可用
`ACCORD_SRC=<已有 checkout>`；二进制不入仓，换机/换 rustc 可能漂移、以行为锁为准）。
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
- 双 key 定案不轮换；如需变更由用户另行通知，未通知前
  部署注入维持现行双 key 机制。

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

不在本预检范围的开放项见 `docs/reports/v0.9.md`。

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
  新建 Swift 文件后同步登记构建遍与传输名单，登记册
  逐项核对走 `docs/REGISTRY_CHECKLIST.md`（iOS #7），
  计数锁改判走 8.8。
- **单树落码纪律（R34）**：源码改动单一真源，
  只在 `main` 单工作树落码，不建分线 worktree/
  分支。不同改进/修复需求按修改消费方并行处理：
  主线维护文件占用账，同文件同时只许一路落码，
  互斥文件面可并行修改、统一修改后才提交 git
  （按批圈定文件、逐批推送 R33）。提交后门禁
  未跑景期间有新需求，直接在当前源码继续修改
  后提交，不等上一轮景跑完、不另开树；定向
  景按提交单向跑（判定口径 §4.6），判定认新头，
  旧头判定只作该头证据、不挡新需求落码。出包
  bump 与出包账节同笔落 `main`（R36），tag 标记
  版本，不建 release 分支/worktree（历史 release
  分支只读保留）。判定：git 账无分线 worktree/
  分支新增，同文件占用不重叠。验证：git worktree
  list 与提交账判读。
- **改坏单向恢复后根治**：某批改动改坏既有
  行为时，先直接从 git 改前版本（该批父提交）
  拉回改坏项的改前形态单向恢复（按文件/机制
  逐项恢复），不整批回退、不影响同批其他无
  问题的改进修复消费方；恢复只是止血回到改前
  可用态、不是收口——恢复后基于红线定因
  （R01 通读消费方与联动方、机制 proven）再
  执行根治修复（R02 行为等价、方式更优），对
  改坏项补锁行为断言（负对照认
  改坏形态）再提交。判定：恢复 diff 只触改坏
  项消费面、其他消费方零回退；根治提交附定因
  与断言账。验证：git diff 对账 + 改坏项定向
  门禁绿。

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

分层口径（落码后 / 推送前 / 真机桥 / 出包前）真源在
`DEVELOPMENT.md` 三章，桥景调用法见 `TESTING.md` 三
「桥景清单与调用法」；本节只留入口命令。收官仍做改动
Swift 的真类型检（R23）。

### 3.4 传构建机

```bash
python3 ~/workspace/tree-sync/push_small.py
```

该脚本：按名单逐个传 app 源码文件与五语包到构建机的
`/data/home/overlay/`，顺带传天气 key 文件、确保构建机上
克隆存在；base64 分片 **≤30K 字符**一片（云机 exec
通道更长会截断），逐片校验长度、整文件 md5 对账。
名单是写死的——新增 / 改名文件先改脚本（见 3.1）。

传完后按 `push_small.py` 名单将 overlay 拷入克隆（app 源码与脚本入 `rust/apps/ios/app/`，语言包入 `rust/apps/web/lang/`）。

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

判读见 4.1。

**排障要点**：[3/4] 构建失败时，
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
- **逐批推、不攒批（R33）**；提交只落 `main` 单树
  （R34），不建分线分支。钥匙串文件留存不销毁，
  保留口径以 2.4 为准。判定：每批部署核对后即推，
  ls-remote 与本地 HEAD 逐字一致。验证：
  `git ls-remote` 对账。
- 令牌不得写入仓库任何文件、提交信息、脚本或记忆；不
  得改作他用（不调其他 API、不做验证之外的操作）。
- 推送失败先报告失败原因与远端现状，不换通道重试、不
  自行生成新令牌。
- GitHub 的 MCP 推送只收 UTF-8 文本（无二进制、无删除），
  常规批一律走上面的 PAT 路线。

### 3.8 交付口径

- 把 `Moment-<版本号>.ipa` 作为附件发给用户，附一句：
  **覆盖安装，不要删旧 App**（笔记数据在 App 数据内，
  删装即丢）。交付覆盖安装（R46）判定：交付说明
  明示覆盖安装。验证：交付口径。
- 交付说明写清：本批改了什么、真机要验哪几项（只有真机
  终判类——体感、光标、视觉、崩溃——才提用户验，其余
  自己验完再报）。

### 3.9 Web 侧流程

Web 构建 → 静态门 → 归档 → 部署 → verify_live 核对的
正文在 5.3 与 8.2，本节只留入口：构建
`bash rust/apps/web/build.sh`、静态门
`bash scripts/verify_rustweb.sh`、回归分流见
`TESTING.md` 〇。

---

## 四、质量门【iOS】

> 定向入口见 3.3；Web 见 [`TESTING.md`](../TESTING.md)。

### 4.1 出包门：smoke_ios.sh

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
组版门。组版硬门仍全量静态段 + 文档门（约半分钟），出包时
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
| [10] 起 | 逐批修复的防回归断言（一批一组，只增不减；逐组守什么以脚本内组题为准） |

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
绑定，真机首次 FFI 调用即在初始化断言闪退（实案见 `CHANGELOG.md`）。规矩：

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

判定门（用户 2026-12-20 裁定）：判定结论只认 L1 全绿。
L1 集 = 模拟器景注册表 level=L1 的景 + core 烟雾景段
（B1′/B2′ 扫描同段）+ Web 探针 manifest level=L1 +
静态行为锁（verify_ios / verify_rustweb 等构建期锁）与
构建本身。L2/L3/NL 景与探针红只登记：失败入登记清单
（`sim-scene-failures.txt` / `sim-matrix-failures.txt` /
`NONL1-RED` 行）与 job summary，不判红、不触发重跑、
不挡提交与出包；登记后按本册纪律定性归类跟踪根治。
L1 景失败、L1/core 景量测无结论、未入注册表景失败
均判红。判定实现单点：iOS 认 `scripts/sim_ci_lib.sh`
的 l1_gate / matrix_gate / inconclusive_gate，Web 认
`tests/run_all_tests.sh` 与 `scripts/verify_live.py`
的等级判定；等级真源：景认 `scripts/sim_scenes.tsv`
level 列，探针认 `tests/l1_manifest.json` level 字段。
静态段按 diff 定向门控（用户 2026-12-22 裁定 CI
瘦身，取代全套复跑）：cargo test/构建/verify_rustweb
仅 rust/web 面命中跑，verify_docs 仅文档与版本源面、
bridge 测仅 bridge 面、verify ios static 仅 iOS 面；
Web 判定以部署后生产域端到端测试为准，CI 不复跑
本地已绿全套。提交判定认定向段绿，静态红在提交头
即暴露、不攒到组版；
提交后判定未跑景期间新需求可直接落码提交（R34），
定向景按新头单向跑。

定向选景（用户 2026-12-20 21:11 纠正口径）：判定只
定向跑改动消费方的景，判定输入为 diff→消费方景映射
（单点 `scripts/sim_consumer_scenes.sh` 认注册表
surfaces）；L1 为前提——改动触及 L1 核心面（映射命中
core/L1 景 surfaces）才跑对应核心景，不跑全清单，
核心景不恒跑；matrix（形态矩阵）仅改动触及形态/
布局面（matrix-* surfaces 命中）才跑，默认不跑，
定向判定按消费方映射选景与 job。全量 L1 轮（全部
L1 景 + 核心段 + matrix）仅在映射缺失（diff 不可判、
改动产品文件无景 surfaces 覆盖、判定基础设施变更）
或核心面全触及时跑；`full_matrix` 入参保留为手动
合流全矩阵。判定结论认本轮所跑 L1 集全绿；未被
映射选中的 L1 景本轮不跑、不记绿亦不记红，其覆盖
以映射账（surfaces 命中记录）为据，映射缺口以
REGISTRY-GAP 登记补映射。

| 景 | 机制类 | 根治状态 | 归属 | 期限 |
|---|---|---|---|---|
| kb-corner2-weather / -search-dark / -weather-dark | 景量测（量测文件缺失 cat 判红） | INCONCLUSIVE 分流已落地；量测文件生成链待景侧复核。线 B（2026-12-22）：kbTop 硬编 546 处置——景发布 keyboardLayoutGuide 实测 kbTop 入 audit（kb-corner2 kbTop= 行），kb_pixel_scan 认 audit 实测优先于 argv、账面 kbTopSrc 标源，workflow 六处 546 降无实测回落（yaml 归 C 线，字面删除待 C 线协调；home-search-hit/selftest 无景发布仍认 argv 回落） | line-ab | 2026-12-25 |
| home-grid-swipe | 景驱动（idb swipe 时序/重排动画期靶漂移） | 靶稳定窗+win 三试已落码（线 V）；横屏景判定 50704205256 GATE PASS（pass=10），待同头连跑确认 | line-ab | 2026-12-26 |
| home-grid-swipe-portrait / home-list-swipe / home-scroll-disc | 景驱动（竖屏 List 懒实例化首行帧与发布门落位、滚动判别 grid 相位 pan 未起） | 线 CS-①：发布稳定改容差式（漂移 ≤1pt 计稳定）+发布后漂移 >2pt 重发靶行、workflow 认末行，portrait 定向轮 50802782491 GATE PASS；list-swipe 景内竖屏自证重发（前景留横屏窗 wide=1 空等定因）、scroll-disc grid 相位落定门（帧+内容高稳定才发布）+驱动横屏映射轮试认 pan 账已落码，定向复证待协调线排期（账见 v1.4 线 CS-①） | line-ab | 2026-12-26 |
| bridge-export-probe 及 bridge-uitest-* | 探针判读（pdf_text/TOTAL 口径） | 判读改 TOTAL 行已落码（线 Y）；pdf_todo_* 三项已根治销账（线 CS-①b，复证 50831820215，账见 v1.4）；主项待同头连跑复证，注册表 quarantine line-y 同步在册，2026-12-22 核账无连跑证据不提前销账 | line-y | 2026-12-25 |
| bg-color-hold | 景驱动（点按落空/量测队列） | 已根治（线 R：重试队首插入+稳定帧+120s 窗），观察期；注册表 quarantine 已摘（-），景红按 L1 判；2026-12-22 核账仓内无同头连跑 3 绿证据、亦无复发登记，到期按纪律处置不提前销账 | line-ab | 2026-12-25 |
| selfverify-*（dino/glass/landscape 像素判读） | 景判读（未落定采样） | 落定判读分流已落地；像素判读须认落定标记，待景侧补标记断言 | line-ab | 2026-12-25 |
| Duo hinge/display 通道 | 基础设施（display port） | INCONCLUSIVE 分流已落地（matrix 景无结论登记） | line-ab | 2026-12-25 |
| kb-slash-insert | 景驱动（kbTop=0 时点按） | 落定前置已由令牌窗覆盖，待复证 | line-ab | 2026-12-25 |
| caret-jump-head | 景判读（drift 步同拍读在飞落焦意图，与投递完成退役竞速） | 已根治（改锁落点结果+有界等落定），观察期（账见 v1.3）；注册表 quarantine 已摘（-），景红按 L1 判；2026-12-22 核账仓内无同头连跑 3 绿证据、亦无复发登记，到期按纪律处置不提前销账 | line-ab | 2026-12-25 |
| linex-b | 景判读（1600 tick 循环全长超 wait_done 预算） | 末面完成即 flush 落 DONE、内联 verdict 认 DONE 分流、注册表预算 900s 已落码；注册表 quarantine 已摘（-），景红按 L1 判；余下连跑确认并入出包固定包（账见 v1.3），2026-12-22 核账仓内无连跑证据不提前销账 | line-ab | 2026-12-25 |
| matrix orient（iphone/ipad 横屏段） | 基础设施（hinge orient 瞬态失败被吞，景在错误方向跑误红产品） | orient_retry（3 次重试+截图像素宽高回读）+失败登记 INCONCLUSIVE 跳过该方向门禁已落码，待 matrix 定向轮复证 | line-ab | 2026-12-25 |
| matrix 子页过渡帧（settings/recycle 截图） | 景判读（景 ready 固定 settle 不等导航 push 与页头形态落定，慢 runner 截图读到过渡帧） | relaunch_subpage 等 SUBPAGE 决策行新行 align 认期望形态才截图扫描，未落定登记 INCONCLUSIVE 跳过该页门禁，已落码，待 matrix 定向轮复证 | line-ab | 2026-12-25 |
| scenes 步运行中可观测性 | 基础设施（运行中 job 日志 blob 未生成、sim-shot.log 仅终局上传，步内景进度外部不可见） | 2026-12-22 四轮全量/定向路 30–42 分钟未终态按有限尝试取消（50857819557/50866080098/50879030390/50888848965/50898694806），卡点景名均不可观测。长跑根源两层：①全量回退轮 47 景单步串行（directed 子集约 12 分钟、全量轮 35 分钟以上，步超时 105 分钟内但超处置先例）；②步内逐景进度与单景耗时外部不可见，停滞处置只能按总时长定性。机制方案（line-ab 立项，期限 2026-12-26）：景进度逐景回写 job summary（景名/耗时/结论），步内日志分段上传（每形态段一产物）；全量轮按景预算拆 scenes 步为 L1 审计段与核心段两步并行 job，单步景数上限入注册表预算列校验 | line-ab | 2026-12-26 |
| matrix 步时长超先例 | 基础设施（慢 runner/Duo 通道时延，步内进度不可观测同上） | 2026-12-22 50866080098 matrix 步 42 分钟未终态（先例上限 26.5 分钟），无单景卡死实证；按有限尝试定性收口（同头 scenes 真跑绿两轮、祖先头 matrix 已绿且产物在册），取消该路。根治随可观测性项一并（逐景进度回写后可定位慢景） | line-ab | 2026-12-26 |
| matrix DUO-UNFOLDED-LAND grid-cols | 基础设施（截图全黑 sim 显示未就绪 + audit 文件跨形态复用读到 folded 陈旧裁决） | 量测通道失效非产品列数红；2026-12-22 代码核账：matrix relaunch 未清 audit-md-<scene>.txt、cp_audit 认 DONE 即读，陈旧裁决风险仍在（unfolded 两腿认 w=951/669 特定行部分缓解，iphone 横/iPad/折叠腿无此门）；根治为 relaunch 前删 audit 或 cp_audit 认新行，待 line-ab 落码复证 | line-ab | 2026-12-26 |
| matrix SUBPAGE-CENTER duo-unfolded-land bridge+diag | 景判读（bridge 景第二跳 push 未落定即截图；diag 景环检测误认内容面圆环） | 线 CS-①：落定门在目标页 page= 决策行稳定后加双截图页头带像素稳定门（scripts/shot_stable_scan.py，决策行在 onAppear 记行证不了动画落定、175.3 定因）；matrix 定向轮 50802800023 matrix job success（账见 v1.4 线 CS-①）。2026-12-22 50888848965 部分产物复现 folded 段 rightsTop=175.3 FAIL×12（unfolded-land 段 189.3 PASS），线 CX 定性：期望 188 与产品 railTop 逐值一致、175.3 为过渡/未渲染帧签名。线 B 三候选逐一实证并机制整替（2026-12-22）：①稳定门截图无 display 参数——Duo 默认截图面无 LCD primary 名（workflow shot 恒带 shotarg 1/3、orient_retry 恒 --display=1 为旁证），视觉门在 Duo 上拍异面或失败；②截图失败回落行稳定放行——①的失败被吞成 settled，门恒空转；③冻结过渡帧像素自稳定——稳定性单独不算落定。整替：落定认三条件同过——截图面尺寸与决策行 win= 对账选面（默认→display1→display3 试拍认尺寸，subpage_shot_win）、页头带像素稳定（--win 对账）、内容锚（稳定帧过 rail_center_scan auto --subpage --expect，钮顶/钮心认产品令牌；phone-land/iphone-portrait 无锚面降 MEASURE 明示）；任一不满足等至预算耗尽登记 INCONCLUSIVE，失败绝不放行。合成对照 scripts/subpage_settle_test.py 4/4（冻结过渡锚拒/过渡后落定认 display1/全面失败不放行/异面 win 拒）；判定复证见 v1.4 线 B 节，同头连跑口径未满不记根治销账 | line-ab | 2026-12-26 |
| search-rotate hold2 | 景驱动（旋转后 idb 点按坐标陈旧；竖栏钮令牌推导 y 与实测差 168pt） | 线 CS-①：景逐 tick 重算重发 rottap、workflow 认末行；50802782491 定因钮列容器顶由根 ZStack 对齐决定、令牌式不可靠（景算 (784,118) vs 截图实测 (826,286)），横屏段改 AX 实测帧优先（axfind Search 钮帧）、景 x 认中心线令牌，定向复证待协调线排期（账见 v1.4 线 CS-①） | line-ab | 2026-12-26 |
| subpage-diaglog-backtap nav | 景驱动（SettingsNav init 预置 route=.advanced 在 sheet 呈现期未形成 push，高级面自检锚 90s 未注册；签名 backtap nav advanced=0 settings=1 → hits=0/5，#1359 两轮同签名） | 线 CS-①：景导航改经 settings.view openAdvanced 每 4s 重发，50802782491 实证 nav advanced=1/diag=1 导航通；同轮定因横屏腿 orient 后未重拉景致窗仍竖屏坐标，驱动改两腿 orient 后重拉景+首点补点、等退场窗 20s 已落码，定向复证待协调线排期（账见 v1.4 线 CS-①） | line-ab | 2026-12-26 |

登记纪律：

- 新假红景先入册再隔离：机制类以日志证据定性（失败步+
  断言名+日志行），不得凭同头分叉直接归假红（产品竞态
  同头亦分叉，须定向轮定性）。
- 保留评估（用户 2026-12-20 裁定）：L2/L3/NL 非产品面红
  登记时同步评估该探针/景保留必要性，评估结论（保留/
  移除+依据）入登记行或本节评估账。评估口径：锁产品
  行为决策且同面无等价行为锁在位才保留；锁环境量测
  （runner 帧时/时序常数）、锁实现形态、或同面行为锁
  已承接的，移除判定面（探针/景判定或子判定），量测
  本身有诊断价值的降为留痕（只记数不出判定）；移除后
  行为锁在位须可指认（静态锁编号或保留景/探针）。
  L1 景与 B1′/B2′ 扫描面不入移除评估（只登记根治）。
  到期复评：续登记时重做保留评估，不默认保留。
- 根治记账：同头连跑 3 次定向轮全绿才记根治；假红率以
  近 60 轮为基线、根治后新 30 轮对比回报。
- 到期处置：根治则删 quarantine 并销账；未根治则续期限
  并写明卡点与下一步，不静默延期。

保留评估账（线 CC，2026-12-20，对当时 19 项逐项评估；
其中 wrap-tap-real、home-grid-swipe ghostmulti、
matrix TWOCOL TRUNC、bridge-export-probe pdf_todo_*
已根治销账，登记行已删（2026-12-22 线 D 核账，
证据账见 v1.4 线 CS-①/BU2），下文为评估时点记录）。TWOCOL 量测族余项线 B 核账（2026-12-22）：空图 expect=1 零剖面假绿、无墨双列 inkMargin 哨兵 999 假绿、错面图宽最近邻猜倍率三面根治（量测无结论显式 FAIL、倍率认 scan_tokens 单源推断），合成对照扩至 7/7（账见 v1.4 线 B 节）：

- 移除 1 项：search-rotate framesGate 帧时门（L2 子判定）——
  over25/maxMs 硬编阈值锁 runner 帧抖动、非产品行为，
  已退役判定面（帧账 framesP1/P2 汇总与 framesDiag 行
  保留为诊断留痕）；行为锁在位：同景 form/hold/closed
  三族 8 项 PASS 账（workflow 阈值同步 9→8）+ F30-33
  静态锁加 framesGate 缺席负对照。search-rotate 本体
  保留：三段真点按锁旋转后搜索置焦行为（真机新报面），
  hold2 坐标根治仍归 line-ab。
- 保留（L1，不入移除评估）：bg-color-hold、kb-slash-insert、
  caret-jump-head、wrap-tap-real、linex-b、bridge-export-probe
  及 bridge-uitest-*（四景均 L1）——锁编辑会话/导出行为，
  登记只跟踪景层根治销账。
- 保留（B2′ 扫描面）：kb-corner2-weather / -search-dark /
  -weather-dark（NL）——键盘角区采样像素证据面（R53），
  无静态等价锁，量测文件生成链根治后销账。
- 保留（行为锁唯一覆盖）：home-grid-swipe（含 ghostmulti，
  L2，网格滑动/多选入口行为）；bridge-export-probe
  pdf_todo_* 三项（PDF 待办勾形/空心行为，2026-12-05
  绘画序回归锁，脆弱面为探针行分组量测、根治量测不
  撤判定）；subpage-diaglog-backtap（L2，子页返回真
  点按命中链唯一景锁，根治景导航）；selfverify-export-fail
  （L2，导出失败回滚/无半截文件）；selfverify-avatar
  （L2，头像真长按入编辑态链）；selfverify-dark（NL，
  dark-trait/glass-branch 决策）；selfverify-editor-landscape
  （NL，phoneLandscapeRail 形态决策）；selfverify-editor-duoportrait
  （NL，duoRail 形态与钮位决策、兼 matrix duo-unfolded-editor
  证据产出面）。selfverify 族根治面为落定标记断言
  （未落定采样分流），不撤判定。
- 保留（判定完整性机制，非探针/景本体）：Duo hinge/display
  通道、matrix orient、matrix 子页过渡帧、matrix grid-cols
  audit 复用、matrix SUBPAGE-CENTER、matrix TWOCOL TRUNC
  ——均为量测通道/落定门/audit 隔离机制，撤除即让
  matrix 证据失真，根治后销账；TWOCOL 修复 31c97472
  已落码，随组版轮复证。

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

> 备源走 GitHub Pages，不用 Cloudflare Pages 直传。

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

中继 moment-bridge.overtrees.workers.dev；能力位（scopes）**read + write +
ops**（配对时在 App 内勾选，read 恒开）。凭据口径见文首与 2.4。
方案与落码见 `docs/archive/bridge/`（索引见该目录 `INDEX.md`）；
日常操作与排障以连接器 doc 为准
（`~/workspace/custom-connectors/custom.moment-bridge/CONNECTOR.md`），
中继部署法与坑见 ios-dev-linux 技能
`references/mcp-bridge-relay.md`，此处只记验活口径。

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

桥景调用法见 `TESTING.md` 三节桥景清单；`export_probe` 项数以桥清单实查为准，每版装机后全项跑（见 8.6）。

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

## 七、当前状态与队列指针

**状态单点维护**：项目现行状态（版本、生产戳、在途
批次）以 [`CONTEXT.md`](../CONTEXT.md)「当前状态」节为
唯一维护点，本节不复述状态账，只记队列门控与推进
规矩；逐版账在 `CHANGELOG.md` 与逐版 release 报告，
专项报告全索引在 `docs/DOCS.md`，阶段回顾最近一期在
`docs/retrospect-*.md`、旧五期已归档 `docs/archive/retrospect/`（索引见 DOCS §二）。

队列门控（状态事实以 CONTEXT 为准，本节只记门）：

- 后续批次启动门逐项写在 CONTEXT 待办与各专项计划，
  不在本节另立队列。
- Web 部署门：CI 转绿（报全绿以 CI 为准，含测试（R25）
  编译）且本机部署必跑档分诊清零（已知红基线登记
  除外），过门后走 8.2 部署链，部署判据仍为
  LIVE == ARCHIVE。
- 多人 / 同步 / iCloud 长线定案见
  `DEVELOPMENT.md` 五与 `ARCHITECTURE.md` 六。

队列推进规矩：

- **组版门**：一组版本候其重构件全齐再组，不分批
  上车；全量验证在 `main` 单树组版时合并跑一次
  （口径见 `DEVELOPMENT.md` 第三章），各需求只做
  落码 + 定向断言/探针，不逐需求抢跑全量。
- **串行令牌**：全量构建与整档验证单线串行，取令牌前
  查进程、负载与磁盘水位（见 8.10）；模拟器验证走
  Revyl/Actions、tree 只出真机 ipa，Web 全量在本机跑、
  不占 tree 令牌。等待解耦先行：不影响交付物的等待与
  交付解耦并行，未验项逐项列明。
- **逐批推送、不攒批**（3.7）；队列内工作连续
  推进、不逐项等确认，装机动作与真机终判留用户侧。

---

## 八、可复用链路


### 8.1 出包链（iOS）

> 教训指针：DEVELOPMENT 六·6.7「出包门」第 51–54 条

tree 出包（见 2.1 / 2.2）→
小批文件 `push_small.py` 传构建机并拷入克隆（3.4）、
组版走 bundle 同步（8.7）→ 构建机上先
`bash rust/apps/ios/tools/doctor_ios_native.sh`（§2.6）全绿 →
`smoke_ios.sh` 出包门绿（默认契约 + 本批相关；`--full` / 棵切才全量四阶，3.5 / 4.1）→
`verify_ios.sh` 分组断言随批补锁（4.2）→ `build-app2.sh`
打包、取包并 md5 对账（3.6 / 8.11）→ 交付覆盖
安装、发布 E2E 桥验收口（3.8 / 8.6）→ 同批同步
`CONTEXT.md` 现行状态节（现行包版本与队列，状态单源见
`DEVELOPMENT.md` 7.9）。

### 8.2 Web 部署链

> 教训指针：DEVELOPMENT 六·6.4 第 16 条、六·6.5 第 31 条

构建（`bash rust/apps/web/build.sh`，生产口径恒带 `MOMENT_SQLITE=1`）→ 静态门（`bash scripts/verify_rustweb.sh`）→ 天气双 key 只注入部署 staging 副本（仓库与归档保持无 key 干净版）→ 归档（dist 原样落 `~/workspace/moment-releases/<戳>`）→ 部署（`scripts/deploy_api.py`）→ 核对（`python3 scripts/verify_live.py --stamp <戳>`，判据见 5.3）→ 线上实读 → 同批同步 `CONTEXT.md` 生产戳。分级执行口径见 `DEVELOPMENT.md` 三章（R25）；生产域浏览器探针经 `MOMENT_PROXY` / `MOMENT_CDP_URL` 外接或云浏览器等价路径，自服务探针在 live 模式显式 SKIP-LIVE。部署前置门见第七节「Web 部署门」；红项分诊走 8.13。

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

结论产生即时入对应 MD：本地 git 提交后即时
按性质更新对应 MD（R06）。红线与口径入根规范
（`DEVELOPMENT.md` / `DESIGN.md` / `ARCHITECTURE.md`），
版本事实入 `CHANGELOG.md`，流程变化入本文 → 专项
过程与证据（定因链、实测数、断言账）按迭代版本合并入
`docs/reports/v<主.次>.md`：不再一线一文件，线收口时即时
追加一条精简条目（定因/修复/验证/遗留）进当前版本文档
对应节，release 出包账同理并入版本节「## X.Y.Z 出包账」；
版本文档索引见 `docs/reports/INDEX.md`，归档主题合并见
`docs/archive/INDEX.md` → 阶段性回顾归并（retrospect 与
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
- **装机后一趟**：`export_probe` 全项（项数以桥清单实查为准）
  + 核心桥景 `md_dual_state` / `md_dual_state_cycles` /
  `hashtag_pill_roundtrip` / `enter_split` /
  `editor_selection_crossline`；调用法见 5.4，
  须趁 App 前台在线时跑。
- 判读附 Diag 时序对账（关键记行按预期序出现），
  只有静态绿不算收口；红项先分清探针/桥量法问题
  还是产品 bug，proven 才动产品码（8.4）。日常改动不要用本清
  单全项代替，按 `tests/run_ios_scenarios.sh` 只跑相关桥景。

### 8.7 组版硬门链路（出包前）

> 教训指针：DEVELOPMENT 六·6.5 第 31 条、六·6.7「调度解耦」第 79 条

组版硬门判定见 `DEVELOPMENT.md` 三章（R50）。
流程：`main` 单树落码 + 定向断言 → 统一修改后
提交推送（R34/R33）→ **本机先跑组版硬门**
`verify_ios_merge_gate.sh`（脚本名沿用；工作树
干净 + 静态段 + 文档门全绿，登记册逐项核对走
`docs/REGISTRY_CHECKLIST.md` 单点清单）→ bundle
同步构建机（8.11）→ 构建机出包门绿（`smoke_ios.sh`，4.1）→
分片拉回 ipa 并 md5 对账（8.11）→ 交付 → 8.6
发布 E2E。组版门未绿不得同步构建机。出包 bump
与出包账节同笔落 `main`（R36），tag 标记版本。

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
3. 改判后跑组版门，由门枚举剩余红逐项处置，
   不逐个猜。

### 8.9 探针就绪门（Web 探针起手纪律）

> 教训指针：DEVELOPMENT 六·6.6 第 40 条

就绪门正文真源在 `TESTING.md` 三「探针就绪门」；探针起手先过就绪门，假红先走 8.4 量法定罪。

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

### 8.12 主干组版与全量分诊链

> 教训指针：DEVELOPMENT 六·6.6 第 44、47 条

发布与部署以 `main` 单树为源：组版前以祖先关系
实证核查生产血统已在 `main` 内（生产戳提交为
`main` 祖先，核查入部署报告）→ 文档门与静态门
全绿 → CI 转绿（L1 口径 §4.6，测试编译在内，
本地 `cargo check` 不替代）→ 本机 Web 全量分档
+ tree iOS 冒烟 → 红项分诊（真缺陷修复 + 断言
随行；探针漂移改判注血统；基线红登记不擅修；
环境抖动单跑复现定性）→ 复跑红支清零 → 部署
（8.2）。判定期间新需求落码提交的，判定认新头
重跑消费方景，旧头分诊结论随新头复核；分诊
结论与教训同批入册（`DEVELOPMENT.md` 教训 44）。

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
3. 产品符合定案 → 只改探针，注血统后重跑该套；
   产品不符合 → 改产品 + 补/扩探针。常见套马类与
   处置案例库见 `TESTING.md`「套马与产品分诊」。
5. 分诊结论写入当版 `release_*.md` 或 `deploy_web_*.md`，教训
   入 `DEVELOPMENT.md` 第六章 / `TESTING.md` 套马节。

### 8.14 推前锁面收口（斜杠项数 / wasm 预算）

> 教训指针：DEVELOPMENT 六·6.6 第 48、49 条

`verify_rustweb` 推前红在锁面时：

1. **SLASH_CMDS**：菜单数组长度变更 → 同批改 §68 期望值。
2. **wasm 体积**：先 `build.sh` 干净重建再读实测字节；超预算
   按 +5% 与 8KiB 粒度规则续加预算并注血统，再跑门。
3. 两处都收口且文档门 / `cargo test` 绿后才推送（见 3.7）。

### 8.15 大批量任务并行处理（单树占用账）

> 教训指针：DEVELOPMENT 六·6.7「调度解耦」第 78–80 条

任务面大到串行明显拖慢、且能切成互斥文件面时，按修改
消费方并行处理：主线只做切分、派单、占用账维护、统一
提交与补位调度，测试落点按实时资源动态分配、分派需求
前定落点并写进派单，各路在 `main` 单树自有文件面内
落码自验。本节是单树落码纪律（R34：单工作树、占用账、
同文件同时只许一路、统一修改后才提交）的操作展开；
冲突时以 R34 与红线总册为准。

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
  各端一份时归各端、登记册、现行文档、门禁脚本与探针
  基线）只归一路或留主线收口串行改，不许各路顺手同改；
  消费方只读不写，需要改时报主线排队。
- **单树占用**：各路在 `main` 同一工作树按占用账落码，
  只改自有文件面，不 amend / rebase 他路改动（R34）；
  占用账逐文件点名，提交前逐路核对 diff 文件集与派单
  面一致，越界文件退回该路处置。提交由主线统一收口：
  各路统一修改后才提交 git，一批一提交、逐批推送。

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
      全量整档不在本路跑，留组版时单线串行）。
回报格式：结论先行；改动文件清单；门禁实测（命令 + 红绿
      范围：本地 / CI、探针 / 真机、定向 / 全量分开写）；
      零残留 grep 结果；遗留与未验面逐项点名，不冒充全覆盖。
不提交 / 不推送 / 不部署，除非派单明示。
```

**补位调度（主线职责）**

- **完成即核验 + 统一提交 + 空位补下一批**：某路回报收口，
  主线先核验（diff 文件集不越界、断言随行、定向门禁绿账
  属实、零残留 grep 复跑）再纳入下一提交批统一提交推送；
  提交后该空位立即补派队列中下一批，不等其他路全部完成
  才统一派下一轮。队列按冲突面预排：下一批与在跑各路
  文件面互斥才可补位，冲突则跳到队列中第一个互斥项，
  冲突项留待占用释放。提交后判定未跑景期间新需求直接
  落码提交（R34），判定认新头。
- **停滞点名重派**：某路约 15 分钟无进展信号（无阶段回报、
  无文件落盘、无门禁输出）即按停滞点名：先问清卡点（定因 /
  环境 / 范围不清），能解的当场解；解不了或无响应则收回该
  面重派新路，旧路已落盘的半成品逐文件核对后决定留用或
  回退，不让两路同时续写同一面。等待一律有界、分段回报，
  不无期限轮询。
- **构建部署整档单线串行**：全量构建、全量测试整档、部署与
  线上核对、出包冒烟只在 `main` 单树组版时单线串行跑一次
  （组版门与串行令牌见第七节）；各路只跑本路定向断言 /
  探针，不逐路抢跑全量、不并行占构建机与磁盘水位。整档红
  项按 8.12 / 8.13 分诊，修复再按文件面派回对应路或主线
  串行处置。

**防误伤清单（每路收口逐项自查，主线提交前复查）**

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

切分判据：跨端同机制任务默认按「Web 面 / iOS 面 / 门禁面」三路起切，共享真源归产生端一路、消费端只读，文档与基线归门禁路串行收口；各路定向门禁绿后由主线核验并统一提交，组版整档验证单线串行（8.1 / 8.2）。

### 8.16 残留 worktree/分支清理（单树归并）

> 教训指针：无教训沉淀（清理规矩在 8.10 与本节链内，第六章无对应教训条）

单树流程下不再新建 worktree/分线分支（R34）。存量
残留按清单逐项归并，不攒批：已合入 `main` 且 clean
的 worktree 直接 `git worktree remove` + `git branch -d`
并 `git worktree prune`；已被 `main` 等价取代的，凭
证据（取代提交 / 等价机制在位实测）删 worktree +
`git branch -D`，证据记入当批汇报。dirty 残留分档
处置：仅未跟踪工具残留（.revyl/、模拟器构建脚本）与
模拟器版本 bump 残留直接随 worktree 删；有实质内容
的 dirty 先保全提交到原分支再审计——与 `main` 对比
已被取代的弃、独有增量以提交形式搬入 `main` 单树
（cherry-pick 或重落码）后删分支，不盲删、不长期挂
worktree 占磁盘（每棵 worktree 含 target/ 可达数 GB）。
detached worktree 同口径：HEAD 为 `main` 祖先且 dirty
属残留档即删。保留清单只许三类：`main` 单树、历史
release 分支（只读出包账载体、无 worktree）、独有
增量保全分支（只留分支不留 worktree，限期搬入或
弃）；在跑批次收尾后同拍归并。进度报点名残留时
主线当拍清扫，不重复点名。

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

### 8.18 键盘采样面判别链

> 教训指针：DEVELOPMENT 六·6.7「采样双条件（R53）」第 65–67 条、「序位战」第 68–70 条

判别景转产品前逐层对齐层差（R55）；判据见 `DEVELOPMENT.md` 一.20（R53），事件证据链见 `docs/reports/v1.3.md`。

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
- **真机终判**：改动采样链须重走四景+真机对账，不得以模拟器绿替代（188 终判账见 `docs/reports/v1.3.md`）。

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

- **只跑消费方景**：定向选景口径认 §4.6 判定门（映射单点
  `scripts/sim_consumer_scenes.sh` 按 diff 计算，核心景触及
  才跑、matrix 触及形态面才跑、全量 L1 轮仅映射缺失/
  核心全触及）；新景入 workflow 必须同步登记注册表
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
- **提交前本地门**：`bash scripts/verify_docs.sh` 与
  verify_ios [268] 组必跑；计数/清单红时一键再生
  `bash scripts/regen_counts.sh` 后复跑。

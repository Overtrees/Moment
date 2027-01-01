# Moment 全链路工作流（交接手册）


> 新会话接管先读本文；真源分工见第六节。
>
> **严禁写入任何密钥/令牌/密码的值**，凭据只写位置与取法规矩。

> 文档索引：[DOCS.md](DOCS.md)

**本文目录**

- [0. 接管第一步（十分钟清单）](#0-接管第一步十分钟清单)
- [一、项目全景](#一项目全景)
- [二、环境搭建](#二环境搭建)
- [三、日常推进流（以 iOS 一批为例，Web 见 3.8）](#三日常推进流以-ios-一批为例web-见-38)
- [四、质量门与五、运维面](#四质量门与五运维面)
- [六、红线与口径速查（指针）](#六红线与口径速查指针)
- [七、当前状态与队列指针](#七当前状态与队列指针)
- [八、可复用链路](#八可复用链路)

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
  `docs/LESSONS.md` 六章教训沉淀）。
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
- **污染暂存守卫（2026-12-27 三次复发后根治）**：
  多树同挂 `main` 或索引停旧快照时，旧树暂存 diff
  恰成合入的整体反向回退（coldstart 113 / websafe
  127 / websafe 209 三例），误提交即整批回滚。硬机制
  单源 `scripts/worktree_guard.sh` 三模式：`check`
  盘点全部 worktree（>1 棵挂 main、任一树暂存呈回退
  形态即红，进度报执行清单每轮跑）；`pre-commit`
  拦非指定落码树在 main 提交与回退形态暂存（指定树
  记共享 `.git/moment-main-tree`，合法大批清理设
  `MOMENT_ALLOW_MASS_DELETE=1` 并在提交信息说明）；
  `ci` 为不可绕后盾（agent 运行时注入
  `core.hooksPath=/dev/null` 且剥离 config 该键，本地
  hook 对 agent 不触发，`scripts/git-hooks/pre-commit`
  只拦普通 shell），回退形态提交（树与祖先逐字相同、
  或删除 >40 文件且净删 >3000 行无 `[mass-delete-ok]`
  标记）在 CI 红。有意 revert 豁免须三证齐（信息明示
  `revert <哈希>`、该提交为祖先、本树==其父树且 diff
  ==其反向 diff），冒称 revert 与非 revert 反向暂存
  仍红，行为锁 `scripts/worktree_guard_test.sh` 随 CI
  守卫步同跑（2026-12-30 301 回退链假红根治）。陈旧
  worktree 定期清：已合入且
  干净且无在跑线即 `git worktree remove`（分支保留），
  未合入或 dirty 的只登记不删。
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

版本号正常迭代、跨版由内容判断；同一问题多次修复不叠加
版本号、只递增 build 号，根治后以终版合并描述发布。
发版描述只写本版变化，不写覆盖安装类升级套话与内部过程话；
按分组标题+每条一句用户话排版（2026-12-24 定版），签名句
只写通用说法、不写具体 Bundle ID/证书细节（聊天交付仍完整
提示签名改包名，见 3.8）。每包交付同步更新 GitHub Release
资产与描述，不攒批漏传。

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

**判定派发前编译预检（2026-12-28 接入）**：派判定轮
（push/dispatch 触发 ios-simulator）前、或合入前，派发
方在构建机串行令牌内跑
`bash scripts/sim_typecheck_preflight.sh`（落点先经
`dispatch_preflight.py --class sim-typecheck` 定，决策行
写进派单）。红即不派判定轮：先修编译红、重跑预检绿
再派。绿只证 sim/桥门控面类型检过，不作判定证据、
不替代 L1 门。`--self-test` 随预检脚本变更必跑并并入
周核销，不进每轮热路径。机制、覆盖边界与评估留痕见
`docs/GATES.md` 4.6 预检段。

**合流门编译预检（2027-01-01 补）**：合流/出包前
`verify_ios_merge_gate.sh` 第四格跑
`scripts/compile_preflight.sh`，按 diff 定向
Rust check/Swift typecheck/触构建面全链链接，
每段 900 秒超时记 STALL 升级，工具链缺失触面
即红转 tree/CI 不假绿。断言锁行为、预检锁能
编过，绿不替代 L1。口径见 `docs/GATES.md` 4.6。

**x86Sim ubuntu 并行预判（2026-12-31 用户裁定常设
接入）**：macOS 判定轮排队/作废、或合入前筛时，
派发方手动 dispatch `.github/workflows/
x86sim-prejudge.yml`，入参 `scenes`（逗号分隔景名）、
`sim_cache_key`（对应头判定轮日志 `BUILD-CACHE-KEY`
全值）、`self_test`（负对照格，默认关）。每景一
ubuntu-24.04 job 并行（排队约 0、单轮 18–24 分钟，
runtime fetch 占大头，jc 缓存命中 boot 省约 110 秒；
3 景 3 job 并行约 24 分钟对串行约 66 分钟），只认
sim 构建缓存 `sim-app-<key>` 逐字命中，缺对应头
供应明确红、不降级异头产物。落点先经
`dispatch_preflight.py --class x86sim-prejudge` 定，
决策行写进派单。绿只记「x86Sim 预判绿」，**不替代
L1 判定门**、不记判定通过；红先放宽等待窗复跑
（景 401 秒级、600 秒超时抖动红先例），仍红回
macOS CI 定因，不凭预判红记产品红。等价性边界与
评估留痕见 `docs/GATES.md` 4.6 x86Sim 段；Duo、
帧账、真机组字等未覆盖面不由预判销账。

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

- 包默认给文叔叔链接交付。交付说明每次完整提示：签名时
  在全能签2 把 Bundle ID 改为 `app.tiger4240.lychee1720`
  （包名本身不改、保持原样；证书 App ID 与包名不一致会使
  系统下拉搜索不浮出）。覆盖安装、不要删旧 App（R46）；
  发行版描述不写升级套话（见 3.2）。
- 交付说明写清：本批改了什么、真机要验哪几项（只有真机
  终判类——体感、光标、视觉、崩溃——才提用户验，其余
  自己验完再报；未验项逐项列明、不写成已验）。

终版发版同批核对用户文档（`docs/user/` 中英六份）与现行功能一致，过期口径同批修正，不留到下一版；同批更新 README 中英双版版本号与截图（`screenshots/` 三形态 + Web，旧图换新不叠加，同步 `screenshots/README.md` 资产清单），`verify_docs` D11 双语对账与 D14 截图清单对账绿才发。

### 3.9 Web 侧流程

Web 构建 → 静态门 → 归档 → 部署 → verify_live 核对的
正文在 5.3 与 8.2，本节只留入口：构建
`bash rust/apps/web/build.sh`、静态门
`bash scripts/verify_rustweb.sh`、回归分流见
`TESTING.md` 〇。

---

## 四、质量门与五、运维面

正文迁 `docs/GATES.md`（节号 4.x/5.x 不变），本处只留指针。
判定轮未获机位（排队约 15 分钟被系统取消）由守望
workflow 自动有界重跑，口径见 `docs/GATES.md` §4.6
判定加速段，本处不复述。

## 六、红线与口径速查（指针）

纪律真源分工（单源规范见 `docs/DOC-STANDARD.md` 7.9）：
开发红线八条正文在 `CONTEXT.md`「开发红线（单一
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
专项报告全索引在 `docs/DOCS.md`，阶段回顾见
`docs/archive/retrospect.md`（索引见 DOCS §二）。

队列门控（状态事实以 CONTEXT 为准，本节只记门）：

- 后续批次启动门逐项写在 CONTEXT 待办与各专项计划，
  不在本节另立队列。
- Web 部署门：静态门与本机部署必跑档分诊清零（已知红
  基线登记除外）后走 8.2 部署链，部署判据为
  LIVE == ARCHIVE；CI 按 §4.6 定向段判定、Web 判定以
  部署后生产域端到端为准，不复跑本地已绿全套。
- 多人 / 同步 / iCloud 长线定案见
  `DEVELOPMENT.md` 五与 `ARCHITECTURE.md` 六。

队列推进规矩：

- **组版门**：一组版本候其重构件全齐再组，不分批
  上车；判定按 diff 定向选消费方景（§4.6），各需求
  只做落码 + 定向断言/探针，不逐需求抢跑全量。
- **串行令牌**：全量构建与整档验证单线串行，取令牌前
  查进程、负载与磁盘水位（见 8.10）；模拟器验证走
  Revyl/Actions、tree 只出真机 ipa，Web 全量在本机跑、
  不占 tree 令牌。等待解耦先行：不影响交付物的等待与
  交付解耦并行，未验项逐项列明。
- **逐批推送、不攒批**（3.7）；队列内工作连续
  推进、不逐项等确认，装机动作与真机终判留用户侧。

---

## 八、可复用链路

正文迁 `docs/CHAINS.md`（8.1–8.15）与 `docs/CHAINS-DIAG.md`（8.16–8.22），节号不变，本处只留指针。

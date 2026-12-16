# 0.9.98 组版报告（八件合流 → tree 全量冒烟 → 出包 → 推 main）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


日期：2026-12-01。发布 worktree `Moment-release-0998`，分支 `release/0.9.98`，自 main `97b390fd`（0.9.97）开。版本号 0.9.98 / build 125（build-app2.sh 与 MomentSettings.swift 两面同步）。

## 产物

- ipa：`~/workspace/your_files/Moment-0.9.98.ipa`，**14,100,837 B，md5 `dbbcb073ea4d0b40e10ce3537dbff445`**。
- 该文件即终轮单跑全绿冒烟（见「冒烟账」）的构建产物本体，自 tree 以分片续传拉回、逐块解码拼接、全文件 md5 与远端原文件一致。
- 包内实读：Info.plist 版本 0.9.98 / build 125；五语语言包各 **522 键**（zh-CN/zh-TW/en-US/ja-JP/ko-KR）；二进制内 [208] meta 三函数（getMeta/setMeta/removeMeta）与 [206] reclaimOrphans 符号在位。

## 合流账（按序 merge，基点 97b390fd）

| 序 | 件 | 分支尖 | merge 提交 | 冲突与解法 |
|---|---|---|---|---|
| 1 | [201] 天气区级 | 449c73f2（基点 0.9.96 尖） | 5df866e9 | 与 0.9.97 的 i18n/DC181 增量交叠面逐处对读解开 |
| 2 | [202] 新建过渡闪 | b4183933 | 25d2e9d1 | verify 尾部组序归一 |
| 3 | [203] 种子覆盖 | a341fe81 | 90ad3fe3 | 同上 |
| 4 | [204] 天气语言 | b2b24f16（叠 [201]） | ca9c8ad2 | 同上 |
| 5 | [205] 媒体调度 | db868d0b（叠 [202]） | fac7c96c | MomentDiagCoverage 追加型冲突：[205] 四行与 [206] 一行全保留（下件） |
| 6 | [206] 孤儿回收 | 4ac2393c | 44d832b5 | verify/DiagCoverage 追加型归一 |
| 7 | [207] 调度四维 | 69d0834e（叠 [205]） | 25666537 | 见下方两处合流缝 |
| 8 | [208] 演示回填 | ca15779f | 33163caa | ffi 契约断言行同点插入双保留；run_all_tests.sh 名单合并 |

合流缝实伤两处（均在组版内修复、独立成笔）：

1. **MediaDecode 括号缝（f476552a）**：[206] reconcile 与 [207] removeAll 在 MediaThumbStore 内同点追加、各自底本共用同 3 行收尾括号，朴素去标记后少 3 个 `}`、removeAll 被嵌进 reconcile。合流后整文件复读发现，补齐闭合、枚举与全文件括号平衡复核归零。现行位：invalidate 1130、invalidateAllMedia 1177、remove(fid:) 1987、reconcile 2011、removeAll 2052，两线函数全在位。
2. **UITest 文件尾重复段（b64fa472）**：[203]/[207] 两场景枚举的共享收尾后缀被 git 判为公共上下文，拼接时与枚举内份重复（文件尾多 8 行），tree 构建报 extraneous '}'。删重复段后文件尾与 [207] 底本逐字一致、整文件括号平衡 0；两场景注册表条目并列在位（seed 在前、media 在后）。

verify_ios.sh 每件必冲突（尾部追加型）：逐件手工归一为组序 [197]→[208] 数值序、末尾 ALL PASS 汇总行改写为 [65]…[208] 全表；[206] 起改手工归一（其 OR206 Python heredoc 内含类组头行、自动分块会切错）。

## 冒烟账（tree 机位）

### 环境定因三件（均为环境、非产品）

1. **炸弹测试 DiskFull**：首轮 cargo 在 moment-storage 红 1（`bomb_package_imports_via_staging`）——该测试展开 ≥1GiB 且落盘于 target 内，首轮 target 在根盘（94% 满、约 1G 余量）被撑爆。处置：target 迁 /data 符号链接、发布克隆整体迁 `/data/home/work/Moment-release-0998`（历版克隆所在）、清已发版克隆（0990–0997）的 rust/target 与炸弹残留共约 4.5G（可再生、已列账；源码/git/工具链/钥匙未动），/data 回到 5.4G 余量后该测试单跑绿。
2. **迁址后旧路径工件**：克隆迁址后，构建脚本与 migrate 测试二进制内编译期写死的旧 CARGO_MANIFEST_DIR 路径失效（web build.rs 读样式源 NotFound、`stock_scan_fixtures` 读旧路径夹具）。处置：对全部 workspace 成员逐个 `cargo clean -p`（含任务书既定的 moment-web 防假红）后重跑全绿。
3. **check-macho 慢段**：构建步的签名面校验（check-macho.py）单线程跑约 7–10 分钟，期间日志无更新，属正常计算、非卡死（CPU 98%+ 实证）。

### verify 红项与改判（七处，全部判据等强、沿革入 verify 注释与提交信息）

首轮 verify 红 5：B25-7、B27-2、SD97、AU127-4、GR163。其中后三组同根——[208] 把三种子标记（demoBackfill/seedIncomplete/guideRefresh）自 UserDefaults 迁库内 meta（与库同生共死），三组旧字面计数失效，按新形态等强改判：SD97 写点 `setSeedMarker(` 恰 2；AU127-4 触碰 `Self.seedIncompleteKey, lib: lib` 恰 3（读/写/清）；GR163 触碰恰 3（读 1 写 2）且 load 序 gate（seedMarker 读）<call<mark（setSeedMarker 写）。B25-7：[207] 媒体收敛景在自有段内 deleteBlock 恰 1（与 G3 同信任域），定名豁免扩围、总量 2→3、段外新增仍红。B27-2：桥景普查随 [204] weather_lang_roundtrip 入册 18→19。

五组改判后汇总门（[116] 门）转绿、脚本续跑，又显形三红（此前被门提前退出所掩）：

- **SP179-5**：[202] 在 syncRowRegistry 对账点新增 coverPair( 快照读（驻留登记、数据面、非渲染路径），总量 2→3；改判为登记段内恰 1 + 总量恰 3，渲染路径直调仍零容忍。
- **MD207 channel_thumb_census**：[206] 启动 ATTACH sweep 对已回收孤儿 fid 摘派生盘（MomentLaunch，回收面定名点、非内容失效旁路），普查集扩为三文件、逐文件恰 1。
- **DB208-4**：契约断言计数 26→27（23 基线 + [206] reclaim 1 + [208] meta 3，合流并集实数）。

七处改判合并为四笔组版修复提交（15c599f4 五组、0c021ba9 SP179-5、0fa8764b MD207、f2ee56ec DB208-4）。

### 终轮单跑（定版证据）

`smoke_ios.sh` 一次完整运行 **SMOKE ALL GREEN**：

- 步 1 cargo test --workspace：全绿（另行全量实跑计数 **324 passed / 22 套件 / 0 failed**；0.9.97 为 312，+12 为 [206]/[208] 存储与契约新测）。
- 步 2 iOS FFI 静态库重建 ✓；步 3 构建 ipa ✓（macho-entitle md5 c2cf6bb7 先核在位；check-macho 签名面校验过）。
- 步 4 verify_ios.sh：**1130 ✓ / 0 ✗，ALL PASS 组 [65]–[208]**。
- verify 对账：1107（0.9.97）→ 1130，净 +23；新组 ✓ 行逐组实数 [201] 4、[202] 1、[203] 5、[204] 1、[205] 1、[206] 3、[207] 1、[208] 7，合计恰 23。各线自报增量为其分支基线下的子断言数，其中机制子检以组内 OK 行打印（MD207 OK ×14、MS205 OK ×8、CF202 OK ×11 等）不带 ✓，与 ✓ 行口径不同、非断言丢失；组级 ✓ 全在位。
- 冲突解开的 Swift 文件真类型检：由步 3 全量构建覆盖（MomentMediaDecode/MomentBridgeUITest/MomentLibrary 等合流面文件随整包编译零 error）。

## 四维总交代（红线第 7 条，八件逐件）

- [201] 天气区级：准确性——城市名改认 GeoAPI 区县级真值、来源 citysrc 落 Diag 可对账；其余三维不涉（纯解析序）。
- [202] 新建过渡闪：实时性——转场在飞期冻结派生、落定一趟收敛呈现；准确性——封面按呈现集 pin 驻留、重挂恒同步直达不呈占位假象。
- [203] 种子覆盖：完整性——六串占位文写入即按语言包落盘、存量不迁移不串写；准确性——读回与包解析值逐串相等为锁。
- [204] 天气语言：准确性——语言世代守卫防在飞旧语言结果冒充新语言落盘；实时性——切语言经 refreshPending 即时续跑重拉。
- [205] 媒体调度：可靠性——六条调度契约单点立规（同步可达/解码单点/落点唯一/逐出有账/预取有界/帧禁同步解码）；完整性——驻留源键化后 URL 封面与 fid 同权、不再无声逐出。
- [206] 孤儿回收：完整性——删除后字节同事务快路 + 启动 mark-sweep 回收、双读对账不一致零回收（防误伤优先）；可靠性——夹具/快照清扫有保护集与逐项记行可审计。
- [207] 调度四维：四维同治——失效单一通道事件驱动广播（实时）、内容世代五点守卫禁呈旧图（准确）、整库替换全域失效防串图（完整）、在飞结果世代校验 + Diag IMG invalidate 记行（可靠）。
- [208] 演示回填：完整性——种子标记与库同生共死，导入换库后零回填、零外加；准确性——判定只认库内 meta、新库首启按本库状态决定。

## 判读清单（主线装机后执行；本报告不出真机结论）

| # | 项 | 通道 | 判读法 |
|---|---|---|---|
| 1 | media_content_convergence | 桥跑（UITest 景） | 同 fid 换字节红→蓝不关编辑器、换 fid、删块封面跟随、定删后探针全 miss |
| 2 | seed_placeholder_roundtrip | 桥跑（UITest 景） | 三语四正串读回 == 包解析值；种子六串抽验随此销账 |
| 3 | weather_lang_roundtrip | 桥跑（桥景） | 五语切语言刷新、WEATHER fetched 行 lang= 与请求语言一致 |
| 4 | 天气区级 | Diag 读行 + 首页目检 | WEATHER fetched 行 citysrc=geoapi、城市名含区级（如「广州天河」级） |
| 5 | 孤儿首启扫 | Diag 读行 | ATTACH sweep 行：回收数与记行对账；uitestFixtureOrphans 归零 |
| 6 | 无清单快照清扫 | Diag 读行 | BRIDGE snapshot orphan 行（超 7 天无清单 zip 已清、清单内未动） |
| 7 | 演示回填原生面 | 桥跑/Diag | 导入备份替换全库后冷启无 `APP seed demo backfilled` 误报、演示篇不复活 |
| 8 | [202] 转场 | 真机手验 | 首页新建笔记过渡全程无卡片闪（占位帧 0） |
| 9 | 种子标记过户 | Diag 读行 | 老设备首启 adoptSeedMarkers 后判定走库内 meta、行为与旧标记一致 |
| 10 | 封面驻留 | 桥跑/Diag | 首页封面重挂 via=pin、IMG present 行同步直达 |

## 备注

- tree 同步走 git bundle（前置以 tree 克隆现有历史 9200dc33 为准）+ push_small 脚本通道；组版中单文件修正（UITest/verify）同走 push_small。
- tree 一度 503 不可达（自动挂起），重试后自醒，未影响产物。
- 本地拉包教训：长时后台 exec 的文件写盘落主视图有延迟且回报内容可能为旧快照——本轮定版拉包改走前台分片续传 + 全文件 md5 对远端，数值以此为准。

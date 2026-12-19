# 波次 2 线 C：线上验证工具化 + Diag 分级（2026-12-07）

> 状态：证据层历史记录（波次 2 线 C 报告）· 适用端 双端 · 最近核对 2026-12-07
> 结论状态：现行
> 审计依据：退役/门禁审计 §三（线上验证）、§四（Diag 分级）。
> 卡块机制冻结未触碰；未提交、未部署推送（三线合流由协调者收口）。

## 一、verify_live 入仓（scripts/verify_live.py）

此前 verify_live 只在仓外临时脚本与历史报告里，文档却写成
部署固定环节。现仓内单源，部署链两步：① 归档显式步
（dist 原样落 `~/workspace/moment-releases/<戳>`，无 key
干净版）② `python3 scripts/verify_live.py --stamp <戳>`。

核对口径（纯 HTTP，经环境代理出网，不受浏览器代理限）：

- index.html：线上剥 `__APP_CONFIG__` 注入块后与归档逐字节
全等；config 在位断言；天气双 key 只与仓外文件
（默认 `~/ios-native/weather-keys.json`）核值，只报
`matches: True/False`，值不打印不入仓。
- sw.js：VERSION == 戳 + md5 全等。
- 其余归档文件逐个 md5（`_headers` 为平台头文件跳过明示）。
- 边缘缓存有界重试（`--retries/--retry-delay`，重试带
cache-bust）。
- 字节全等后跑探针子集：默认读 `tests/l1_manifest.json`
`tiers.deploy`（部署必跑档，线 B 清单），对归档 dist
本地起服（生产同款 COOP/COEP/CORP 头）逐支跑；
`--tier nightly/baseline/ondemand/all`、`--probes` 覆盖、
`--probe-base live` 直打生产域（自服务探针显式
SKIP-LIVE，不假报线上 PASS）。
- 已知红基线 `--known-red FILE`（JSON 数组或逐行）：预期红
记 KNOWN-RED 不算失败；转绿记 BASELINE-DRIFT 并失败
（`--allow-known-green` 降警告），防基线悄悄过期。
- 参数化戳/归档目录/生产域/超时；`--help` 齐全；退出码
0 全过 / 1 字节不一致 / 2 用法或 IO / 3 探针意外红或
基线漂移；末行固定 `LIVE == ARCHIVE <戳>`。
- 探针 `import playwright-core` 在仓内无 node_modules 时，
经临时 loader 重定向到仓外探针环境
（`MOMENT_PROBE_ENV`，默认 `~/workspace/tools/probe-env`），
不污染仓树。

实跑证据（归档 f463ca52d2 对生产域，2026-12-07 本机）：

- 字节面：`QWEATHER_API_KEY matches: True`、
`CAIYUN_API_KEY matches: True`、index 剥 config 逐字节
全等、sw VERSION live=f463ca52d2 md5 ok、文件
ok=25 bad=0 skipped=1，末行 `LIVE == ARCHIVE f463ca52d2`。
- 部署必跑档（25 支对归档起服，约 19 分钟，三线并行
  高负载下）：PASS 10 / FAIL 15，rc=3 末行如实报
  `LIVE != ARCHIVE f463ca52d2 (bytes equal, L1 rc=3)`。
  红项分类：① webkit 未装环境限 4 支（idb_split/
  state_resilience/load_stock/recycle_bin，均自服务
  假 live 类，launch 即红）；② 探针/归档版本漂移与
  高负载抖动 11 支（smoke w3/blocks/editor2/gaps、
  bridge_input、canvas_focus、slash_anchor、
  undo_granularity、drag_sort、card_menu、b_group）——
  探针为波次 2 现行树、归档为波次 2 前生产戳，本就不
  等价；部署必跑档正确用法是对新部署归档跑同树探针，
  合流部署后复跑定性，届时红项登记 known-red 基线。
  实跑后成功判据已与 run_all 对齐（smoke 退出码+无 ✗、
  probe ALL PASS），smoke 两支尾段全 ✓ 的假红面已除。

## 二、生产域探针路径（scripts/launch.mjs）

共享启动器独立文件（不碰 run_all 本体，供线 B 分档与探针
迁移调用）：`launchBrowser()` 单源解析
playwright-core（仓内 → `MOMENT_PROBE_ENV` → probe-env）、
Chromium exe（`MOMENT_CHROME_EXE`/`CHROME_EXE` → ms-playwright
headless shell → 系统 chromium）、代理（`MOMENT_PROXY` →
`HTTPS_PROXY`，凭据只进选项对象、日志只报 host:port）、
CDP 外接（`MOMENT_CDP_URL` → connectOverCDP）。冒烟 CLI：
`node scripts/launch.mjs --smoke <url>`。

本机实测（2026-12-07）：Chromium 经代理打生产域
`ERR_TUNNEL_CONNECTION_FAILED`、直连 `ERR_CONNECTION_RESET`
（python/curl 经同一代理 200）——本机 Chromium 出网受限
为实测事实。等价路径已写入口径文档（WORKFLOW 2.1/8.2）：
字节核对走纯 HTTP；部署必跑档对归档起服本机跑；生产域
浏览器探针走云浏览器或 `MOMENT_CDP_URL` 外接 Chromium。

遗留：92 处探针硬编码 exe 迁移到 launch.mjs 归线 B
（探针本体划界）；未迁移探针 `--probe-base live` 仍受
本机出网限，verify_live 已按 live=false 明示 SKIP-LIVE。

## 三、Diag 分级（trace 档，双端同规）

机制：双端新增 trace 档，开关默认关、偏好持久
（Web `moment_diag_trace_v1` / iOS `diagTrace`）、Diag 页
开关行（双端同形态，文案键 `diag.trace/trace_note` 五语）、
setter 单点供桥远程开（Web `diag::set_trace_enabled` /
iOS `DiagLog.setTraceEnabled`，开关变更本身记决策行常开）。
行格式双端同为 `[HH:MM:SS T] TAG msg`；等级过滤 All 档
可见、Info 档隐藏流水，决策行两档都在；桥侧 Diag 读
rank 同步（trace=-1、all=-1）。容量 2000 行双端同值未动
（Web CAP / iOS 裁剪点原样）。

迁移账（记行点处数，grep 实测）：

| 面 | 迁移前默认开 | 迁 trace | 迁移后默认开 |
|---|---:|---:|---:|
| Web log/warn/once/量测类 | 569 | 117 + 量测类 17 定义点门控 | 435 |
| iOS info/warn/error/once | 693 | 185 | 508 |

- Web 117 处：splash phase 10、main 呈现/导航 20、
dispatch 开合/焦点/斜杠面板 15、list 行流水 14、
settings 进入/toast 7、recycle 选择 6、blocks 附件
打开成功 6、layers/sheets 开合 9、weather present 3、
其余焦点/几何/量测分散；另 log_probe/log_census/
log_late/log_modal 17 处调用点在定义点整类门控
（关时连 batch eval 不跑）、scrolltrace 关时零 eval、
drain_splash 遗留相位 8 行迁 trace。
- iOS 185 处：呈现/开合/焦点/几何/滚动/图片流水/
设置进入/splash phase/weather present 等；桥决策行、
冷启锚、缓存驱逐、选区链、hashtag 派生回收常开
（首迁 222 处后按审计「不删桥决策行」回收 37 处）。
- 不迁：决策点（否决/回落/跳过/失败）、warn/error、
log_once 去重点、桥决策行、保存/数据面结果行、
EDIT/MD 双态提交链。Diag 决策链可读性不降。
- 覆盖清单零破：Web manifest 49 条 135 锚复刻对账
missing=0（锚文本原样保留）；iOS 普查解析
`DiagLog.shared.log(` 形不变，185 处全同形。

性能税说明：默认开启记行点 Web -23.6%、iOS -26.7%
（处数口径）。关档时 trace 行不入环、不落盘、不序列化；
量测类与 scrolltrace 连同步 batch eval 一并省。诚实边界：
`format!`/字符串插值在调用点仍求值（函数形态非宏），
省的是环/持久/呈现面与 eval 面，不是格式化面；冷启+
编辑一轮的实际行数下降待装机/部署后 Diag 实读量测。

审计 §4.2.2 同构多行合并（weather discard 六行参数化、
splash 相位收敛起止）未做：discard/phase 行带覆盖锚
（manifest `cache discard reason=` 等），合并须同批改
清单与探针判读，排波次 2 后续小批，不在本线冒险。

## 四、文档口径更新清单

过期表述直接替换、不留双口径（机位：Web 全链本机、
tree 只 iOS 出包；报全绿以 CI 为准）：

- WORKFLOW.md：2.1 本机改 Web 全链 + Chromium 出网受限
明示；2.2 tree 只 iOS 出包；3.9/5.3 部署两步 +
verify_live.py 指仓内脚本 + 分档本机跑；队列门 Web
部署门改 CI + 本机部署必跑档；串行令牌只辖 tree iOS；
8.1 出包链机位；8.2 部署链重写（归档显式步、分级
执行、生产域等价路径、SKIP-LIVE）；8.12 全量机位；
8.13 线上分诊改部署必跑档 + 假 live 明示。
- DEVELOPMENT.md：R22 机位、R25 分级全绿、R30 判据归属
scripts/verify_live.py；第三章 Web 本机全链 + 分级
执行；第四章部署两步 + 启动器/等价路径；教训 47
补 verify_live 指针（历史现象不回改）。
- CONTEXT.md：接管指针双机分工、一行版浏览器分档 +
部署两步、出包机位 tree（历史戳账不回改）。
- 未动：DOCS.md（协调者收口，本报告索引待其生成）、
TESTING.md/ARCHITECTURE.md/README（审计 §3.3 附带项，
划界外，交协调者/线 B）。

## 五、验证账

- verify_live 字节面实跑：§一（全等，rc=0）。
- verify_live 部署必跑档实跑：§一（10 PASS / 15 FAIL
分类点名；字节面全等独立成立）。
- launcher 冒烟：本机打生产域双路实测失败定因（§二），
非启动器缺陷；归档本地服冒烟随部署必跑档覆盖。
- Diag 负对照：diag.rs 新增 trace_level_tests（T 解析、
All 可见、Info 隐藏流水而决策行保留、Warn 只剩 warn）；
关档零记行由 trace()/log(.trace) 入口门控单点保证，
log/log_warn/log_once 路径零改动。iOS 本机无 swiftc，
签名对读 + 穷举核查（DiagLevel 新增 case 无穷举
switch 消费方、桥 rank 对齐），真编译归 tree 出包终判。
- verify_docs.sh：绿（链接/引用/生成一致性全过；本报告
入仓后 DOCS §三生成一致性待协调者 regen）。
- verify_rustweb.sh（PATH 带 ~/.cargo/bin）：ALL PASS
（213 ✓，含 §54 Diag 覆盖、§85 登记普查）。
cargo check -p moment-web --target wasm32（sqlite
特性）：rc=0 零 error；--tests 同 rc=0（trace 测试
编译在内）。warnings 为线 A 在途改动面。

## 六、遗留

1. 探针 exe 硬编码迁 launch.mjs（线 B）；桥远程开 trace
的工具接线（setter 已备，桥面归线 A/B）。
2. weather discard / splash 相位合并删减（§三，带锚
同批改清单）。
3. TESTING/ARCHITECTURE/README 验证行口径（§四）。
4. trace 开档后冷启+编辑行数下降实测量测（装机/部署后）。
5. 部署预览域冒烟（deploy_api 参数化 branch，审计
§3.2.2 其后项，未在本线范围）。

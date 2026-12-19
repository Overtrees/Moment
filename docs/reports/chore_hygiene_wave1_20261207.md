# 卫生清零（波次 1 线 H，2026-12-07）

> 状态：证据层历史记录（卫生清零账）· 适用端 双端 · 最近核对 2026-12-07
> 结论状态：历史证据

基线：worktree Moment-overhaul，分支
feat/editor-state-overhaul @ 2919623。范围：入仓垃圾
出仓、lang 重复键、过期注释、bench_import_zip 危险面、
D-1 账目对账。硬约束遵守：双端卡块机制零触碰；产品
行为零改动，唯一行为变更是 bench_import_zip 新增活库
闸（本线任务明示的加闸项）；不部署、不推送、不合
main、不提交，协调者串行提交；未跑 gen_docs_index、
未改 docs/DOCS.md（本报告入册后 D3 须由协调者生成
索引后转绿，见验证节）。

同树并行提示：执行期间 C1/C3 两线在同一 worktree
落码（slash_spec、persist、storage、ffi 等文件面），
本线文件与之重叠处仅三处、hunk 互不相交，协调者
合并时请按文件点名核对：rust/apps/storage-worker/src/lib.rs
（本线头注/闸门/单测，C3 改 cmd_init 重归一收口）、
scripts/verify_rustweb.sh（本线 §7 注释三行，余为
他线）、rust/apps/web/src/editor/dispatch.rs（本线仅
注释两行，属斜杠/list 邻面文件、只改注释行）。

## 1. 入仓垃圾出仓（12 件）

逐个核实为生成物、非夹具：

- 7 个 pyc：bridge/relay 下 deploy 的 pyc 与 tests 下
  make_allblocks / make_md_edge / make_s3_fixture /
  make_trail_fixture / make_twocol_mix /
  make_xblock_fixture 六个 pyc，逐个有同名 .py 源文件
  在仓，pyc 为 Python 3.12 字节码缓存，无任何引用方。
- 3 个 verify_static 临时残留（rust/apps/ios/app 下
  .verify_static_all 与两个 .verify_static_gen 后缀
  文件，合计约 4.0MB）：verify_ios_static.sh 以 mktemp
  生成、trap EXIT 删除的抽取产物，文件头自陈 GENERATED
  勿手改，组号为旧快照；正常路径自删，残留即异常中断
  遗留，非夹具。
- 2 份构建日志（同目录 last-build 与 smoke44b 两份
  .log）：前者是 smoke_ios.sh tee 的直接产物（脚本
  每次重写），后者为失败残片、全仓零引用。

处置：git rm 12 件出仓；根 .gitignore 新增四条规则
（__pycache__/、*.pyc、.verify_static_*、*.log）并
以 git check-ignore 逐类验证命中。零残留证明：
git ls-files 按 pyc/verify_static/log 三形态 grep
零命中；工作树 find（排除 .git 与构建 target/dist）
同三形态零命中。历史报告中对 last-build 日志的文字
提及是证据层记录、指构建时产物，不因出仓失效。

## 2. lang 五包重复键清零

rust/apps/web/lang 五包（zh-CN/zh-TW/en-US/ja-JP/
ko-KR）各 610 条、唯一键 606，各有 4 个重复键：
export.att_download、export.img_failed、
export.music_link、export.web_link。逐键逐包核对：
每键两处值逐字相同（同值重复），故 JSON 后值覆盖
语义下现行生效值与首现值一致，清零不改变任一键的
生效值。五包重复位置同构（第二簇在原 207/208/212/
213 行），统一删第二簇、保首现。

证据：删前删后解析字典逐值相等（脚本断言）、键序
为首现序、五包键集键序仍完全一致、每包 606 键。
五语生效值记录（zh-CN / zh-TW / en-US / ja-JP /
ko-KR）：att_download 下载附件/下載附件/Download
attachment/添付ファイルをダウンロード/첨부 파일 다운로드；
img_failed 图片未能导出/圖片未能匯出/Image could not
be exported/画像をエクスポートできませんでした/이미지를
내보낼 수 없습니다；music_link 音乐链接/音樂連結/Music
link/音楽リンク/음악 링크；web_link 网页链接/網頁連結/
Web link/ウェブリンク/웹 링크。

防复发断言：scripts/i18n_deep_check.py 新增 7d
重复键硬门（加载时 object_pairs_hook 查原始键序，
任一重复判失败；该脚本为 Web §7 与原生 [9] 共源
实现，一处落码两门同守），verify_rustweb.sh §7
注释同步三行。负对照：临时副本注入重复键
action.cancel，深检 exit 1 且点名该键；正路五包
无重复、占位符 606 键齐平（见验证节）。

## 3. 过期注释校正（逐处核实）

依据通读报告问题清单 §七.6 点名，逐处读现行代码
核实后改；只改注释/闲置配置，不改行为：

- rust/apps/storage-worker/src/lib.rs:1-18 文件头：
  旧名 Mynote 改 Moment；命令面原列 10 个、实际
  dispatch 共 12 个，补 save_memo 与 memo_hashes
  并注明 bench_import_zip 无生产调用方与活库闸。
  依据：同文件 dispatch match 臂逐项点数。
- rust/apps/ios/app/MomentApp.swift:1-18 头注与
  import：头注停在 0.5.0 且称双栏/斜杠未入，与现行
  不符（斜杠面在 MomentEditorModelSlashCmds 等文件、
  本文件只剩 Clock/ShareSheet/@main 根分流），按
  现行职责重写；重复 import WebKit 删一、文件尾三行
  游离 import（SwiftUI/UIKit/Foundation）删除，
  Foundation 上移顶部 import 块——每个模块仍恰
  import 一次，行为不变。文件内 ImageIO/
  UniformTypeIdentifiers/WebKit/AVKit/PhotosUI/
  CoreLocation 六个 import 在本文件无符号消费，
  本线未删（删 import 须 iOS primary 真编译背书，
  归出包线顺手清，见遗留）。
- rust/apps/web/src/editor/dispatch.rs:9：原注释
  「历史快照压栈…上限 50」错位挂在 perf_now_ms 上
  且数值过期（ops.rs hist_push 上限 100、注释与
  实现一致），改为 perf_now_ms 本职说明并指回
  ops.rs。仅注释行。
- rust/apps/web/build.rs:3-5 头注：CSS 模块数四/五
  自相矛盾，现行 main 处理 tokens/base/editor/
  panels/splash 五模块；改五模块并删无据的旧字节
  数，保留 2026-12-04 空白折叠实测数。
- rust/apps/web/Dioxus.toml:5 title：「尖峰」与
  index.html title「此刻 · Rust Web」不一致，改齐。
  该文件不参与现行构建链（build.sh + gen-index），
  改之无产品行为变化。
- rust/apps/ios/app/icon-src/README.md 全文：
  原称本地编不出 Assets.car、须 CI 编译回填
  assets-car 分片；现行出包是 build-app2.d/10-tail.sh
  以本地 accord 编译直装 .app，assets-car 目录已
  不在树内、构建不消费回填。按现行路径重写，并
  如实登记 CI 备选路径多一份 LaunchBackground
  imageset 的差异、待裁定不擅改。
- rust/apps/ios/app/build-app2.d/10-tail.sh:221
  注释：macho-entitle 源码位置原写仓外
  workspace/ios-tools，仓内真源为
  rust/apps/ios/tools/macho_entitle.py（与
  docs/WORKFLOW.md 工具表同口径），改注释。

未改一处（核实后判定属行为面）：rust/apps/web/manifest.json
的 theme/background 色 #4DA6E8 与开屏根色 #1462C4
（splash.rs SPLASH_COLOR_LIGHT）、浅色根底 #DAE3F0
（tokens.css --primary-bg）三处不一致。改 manifest
色即改 PWA 启动呈现，属产品行为且涉深色开屏单值
取舍，本线不擅改，登记遗留待裁定。

## 4. bench_import_zip 危险闲置面：有消费、加闸

消费方普查（全仓 grep）：生产 Web 无调用方
（persist 门面不发此命令）；唯一消费方是演练台
tools/sqlite_bench/harness.html 的 benchZip（手动
驱动、无探针调用它），夹具由 gen_fixture.py 生成
real_backup.zip 供其实测。命令本体整库替换活库
（import_backup_bytes 单事务换库）且随生产 Worker
发布、与应用同源同库，误调用即整库被换。

处置（有消费不删、加活库闸）：storage-worker 新增
纯函数 bench_import_allowed(established, memo_count)，
仅未建立且空库放行；cmd_bench_import_zip 在读包
前按 migration_status 同口径判 established
（迁移戳在位或 has_library=1）并查篇数，活库
直接拒绝、错误串明示须先重置演练 OPFS 池，拒绝
时不动库。演练正路不变：resetOpfs 清池后 bench。
harness.html 页面文案同步注明闸口径。断言：
bench_gate_predicate 单测四格（未建立空库放行；
已建立 0 篇/300 篇拒；未建立有残留篇拒）。

## 5. D-1 账目对账：消解，CONTEXT 已统一口径

三义消歧（同名不同事）：其一 S5 斜杠查询 D-1
（probe_bridge_input「查询超 30 字后面板关闭」）；
其二跨段复制段间单换行裁定 D-1；其三诊断/语言页
动画落点 D-1（已根治，见 diagnose_transition_consistency）。
本项只涉其一。

原文实证：S5 报告（impl_web_editor_text_run_s5_20261206）
记 D-1 一条红、维持登记；probe_drift 报告
（probe_drift_rootfix_20261206）对同一 D-1 三子
场景（URL 不弹/超长关/对照弹）定因 proven 为探针
量法——点击落在开屏覆盖窗内被吞、键入落空，非
产品抑制口径缺陷；clickBlockCenter 补就绪门后
三子断言连跑 5/5 全绿，普查补门后复跑 3/3 仅
B-12 红。现行 tests/probe_bridge_input.mjs 的
clickBlockCenter 已带就绪门（等开屏退场+动画落定
+落焦验证），与报告落码一致。Phase 0 基线报告
已点名此账不一致待对账。

处置：改 CONTEXT.md 待办节 Web 未结条——B-12
仍红维持登记；D-1 改记已对账消解并附定因、证据
与三义消歧注。未改任何历史报告正文（证据层）。

## 验证

- i18n 深检独立跑（C1 改动落入前）：exit 0，
  无重复键、占位符 606 键齐平、僵尸键扫描全过、
  疑似漏译豁免全登记；负对照注入重复键 exit 1。
- storage-worker：cargo test 5/5 过（含新增
  bench_gate_predicate）；wasm32 目标 cargo check
  过（imp 内闸门代码类型检，零警告）。原生目标
  既有 6 条 cfg 相关警告非本线引入。
- verify_docs（本报告落盘前跑）：exit 0，D1-D5
  全绿（链接 154、反引号引用 2051、§三生成一致、
  release 一致、文档结构合规）。本报告落盘后
  §三名录将多一份，D3 须协调者跑 gen_docs_index
  后转绿——本线按任务约束不跑、不改 DOCS.md。
- verify_rustweb（同树 C1/C3 在途时跑）：188 项
  绿、63 项红，红项全属他线在途面——62 个僵尸键
  （slash 族键随 C1 迁入 core slash_spec、perm 族
  动态解析受 C1 同名 titleKey 字段干扰）与 §83
  render act formula 套用件（C1 斜杠表迁移中）；
  本线面零红（7d 无重复键绿、占位符 606 齐平绿）。
  全绿须待 C1/C3 收口后在统一树复跑，本线不越界
  代改他线文件面。
- 垃圾零残留：git ls-files 与工作树 find 双查
  零命中（见 §1）；git check-ignore 四类规则
  逐类命中。

## 遗留

- manifest.json 启动色三处不一致待裁定（§3）。
- MomentApp.swift 六个无消费 import 待 iOS 出包线
  primary 真编译背书后删（§3）。
- verify_ios 分片 04 组 ENTOOL 仍指仓外
  workspace/ios-tools 路径（有 ios-native 回退、
  功能不受影响），改指仓内真源属门禁行为变更，
  未在本线动，候 iOS 门禁治理线。
- icon-src 本地 accord 路径与 CI 路径 imageset
  有无差异待裁定（§3）。
- verify_rustweb 全绿待 C1/C3 收口统一树复跑；
  verify_docs D3 待协调者生成索引。

# P-02 多选勾选框改位 — 落地报告（2026-12-03）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

改判（用户 2026-12-03 16:09）：多选勾选框不用卡片右上圈——参考回收页勾选框形态，置于卡片本体左侧（卡外），进多选态时卡片整体向右内缩让位（右缘不动、带过渡），间距按回收页口径；右上圈实现退役。本报告为该改判的双端落码与几何验证账，P-02 本体见 impl_list_multiselect_20261203.md。

## 一、落码账

分支 feat/list-multiselect（续 P-02 尖）：

- Web cfcdccf3：勾选框换回收页形态（20px circle/check-circle、无底盘、复用 .recycle-check 类名与图标字面），渲染点从卡内右上移到 .swipe-wrapper 左外侧、垂直居中；让位 = wrapper padding-left 32（框 20 + 间隙 12）+ border-box，右缘不动，padding-left 过渡与勾选框左滑入同令牌（--motion-pop/--motion-spring）同曲线；旧右上 22px 盘形圈 CSS/组件整段退役。
- 原生 255a8e8a：MultiCheckCircle 换回收页形态（20 号 Icons.circle / checkmarkCircleFill、去底盘与 padding），列表/网格双尾加 .padding(.leading, active ? 32 : 0) 左让位 + .overlay(.leading) 垂直居中、同弹簧绑 store.active；MS218-5b 新位断言（形态/32/leading/动画 + topTrailing 与旧图标负对照）。
- 探针 9976b761：新 tests/probe_ms_check_left.mjs（逐卡型几何断言，入 run_all 探针列）——窄屏列表 + 宽屏网格两形态 × 9 卡型夹具（置顶标签/图文标签/画廊/图文行/附件图/短题/长标题/音乐/附件 PDF），关单条件：框宽 20、间隙 ∈[11,13]、内缩 ∈[31,33]、右缘漂移 ≤1、垂直偏差 ≤2、勾选框与卡面元素（标签 chip/标题字形行盒/展开钮/置顶点）bbox 零相交、退出后左缘复位且勾选框消失。

## 二、续跑定因两件（均为量测/环境面，产品代码未因此改动）

1. **build2 失败定性（真失败，非噪声）**：日志唯一行 `failed to create directory rust/target — Not a directory (os error 20)`。定因 proven：tree 工作区 ~/msleft 的 rust/target 是指向 /opt/work/Moment-ms/rust/target 的符号链接，该目标目录已被早前一轮磁盘清理删除（根卷清理面误及构建链接目标，与 0.9.106 冒烟 SDK 误删同型），链接悬空后 cargo 建目录撞已存在的悬空链接报错。处置：重建目标目录后 build3 全绿（dist ready，wasm 4,339,059 B，EXIT=0）。教训：构建工作区的 target 符号链接目标同属工具链面，不入清理面。
2. **探针长按零进入定因（探针量测缺陷，proven）**：build3 dist 上探针两轮在低负载（load 1.29）下确定性红于「进入多选」，而同 dist 的 probe_multiselect 全过。调试实证：展开段的 .expand-btn 点击（Playwright click 自动滚入视野）使页面下滚 scrollY=935，首行卡盒 getBoundingClientRect y=−624，longPressRow 以 boundingBox 取盒后 mouse 按在视口外、永不命中（elementFromPoint 为 null）。首跑只量到 3/9 行同源：展开/收起同类名靠文案区分，旧探针循环点到「收起」致子列反复折叠（a060a1b3 已修为只点「展开」）。根治 b9a8d88c：长按前 scrollIntoViewIfNeeded + 落定 350ms 再取盒——与真手指前提一致（手指也只能按看得见的行），判据一字未动。

## 三、几何终局账（tree，build3 dist）

probe_ms_check_left **ALL PASS**（PROBE_EXIT=0）：

- 窄屏：9/9 卡型全项精确——框宽 w=20.0、间隙 gap=12.0、内缩 inset=32.0、右缘漂移 rDrift=0.0、垂直偏差 vOff=0.0；逐卡型与标签/标题行盒/展开钮/置顶点零相交；退出后左缘复位 + 勾选框消失 restored=9/9。
- 宽屏：9/9 同值全精确；图片方卡 vOff=0.0——d349c6ec 的根治（多选态图片方卡 height:100% 填满单元高，消除宽收窄后 aspect 连带缩高致卡心与勾选框错位 16）终局证实。
- probe_multiselect 定向回归：同 dist **ALL PASS**（进入/勾选计数/导出 ZIP 与合并/批量删与整组撤销/取消退出全项）。

原生面：本机 primary 真类型检零 error、MS218 python 段实跑 OK、负对照两项恰红（内缩改 30、overlay 改回 topTrailing 各自单红）——前线账，本线未重跑；原生全量构建 + verify 按验证合并跑口径随 0.9.107 组版统一执行。

## 四、数据四维

- 实时性：让位与勾选框呈现均由多选状态单点驱动（Web 状态类 + CSS 过渡同令牌同曲线；原生同弹簧绑 store.active），进/退态即时收敛，无中间错位帧的量测反例（过渡落定后量测全精确）。
- 准确性：呈现即令牌真值——框 20 / 间隙 12 / 内缩 32 三数值双端同源（回收页口径），探针逐卡型实测与令牌逐值相等（±0.0）。
- 完整性：旧右上圈实现双端整段退役（Web CSS/组件、原生旧图标与 topTrailing 均有负对照锁）；卡面既有元素一个不少、位置不被侵占（零相交逐项断言）。
- 可靠性：几何断言锁机制（bbox 关系）而非锁文本，负对照恰红；探针量测前提（行须在视野内）已入探针本体并注明实证来源，后续结构变更须同步复审该前提。

## 五、待合流（按用户「验证合并跑」新口径）

- Web 面：不单独跑 run_all 全量、不单独部署——随下一轮 Web 合流批（与 B-5 只读打开线合并）在合流树上一次全量后部署、线上复验。
- 原生面：随 0.9.107 统一组版（全量构建 + verify_ios + MS218 全组贯通）。
- 本线到此收口：落码、定向探针、本线断言全绿，余项为合流批/组版批的统一验证，不属本线未竟。

## 六、合流与部署回填（2026-12-03，Web 合流批二轮）

- 合流：Web 面五笔（cfcdccf3/d349c6ec + probe 三笔）经 `deploy/web-merge-batch2-20261203` 合入生产分支 `feat/web-splash-rust-page`（尖 989cdb7b），与 B-5 只读打开线同批。原生面未动（归 0.9.107 批）。
- 全量：合流树 run_all 一次（tree，端口平移 8197 避 msleft 残留服务）——cargo test 全绿、build EXIT=0、verify_rustweb ALL PASS、15/15 冒烟 PASS；本探针在批量跑中因导入确认口径红（见下），单跑复核 ALL PASS。
- **探针随迁（本批）**：probe_ms_check_left 的导入确认原点 `.backup-btn.primary`——P-05 落地后 primary 已是「合并导入」，与本探针「整库替换夹具」前提不符（toast 等「已导入」超时实证）。按合流批一轮 57 处随迁同口径改点「替换导入」副钮（产品零改动），改后合流 dist 单跑 ALL PASS。
- 部署：生产戳 **e54f17480d**（wasm md5 e54f17480d1b35bafc863acfcc78e4d6），verify_live 主域 LIVE == ARCHIVE。
- **线上复验：probe_ms_check_left 直打生产域（窄屏）PASS**——用户 18:33 真机截图的旧右上圈样式已由左置勾选框取代上线。

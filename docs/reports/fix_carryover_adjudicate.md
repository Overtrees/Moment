# fix_carryover_adjudicate — 0.9.92 结转格两项首跑红裁定

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


线：fix/carryover-adjudicate（基线 main 71ad3817 / 0.9.92）。对象 = 0.9.91
判读未及、0.9.92 装机后首度真机跑的两景：封面 cover_bucket_direct（UITest）
步 1 红、滚动 home_scroll_perf（桥景）步 3 红。任务约束：量法/夹具 vs 产品
逐项实证定级、不预设；不出包、不推送；产品码定罪先报主线再修。

## 〇、裁定总表

| 项 | 首跑红 | 定级 | 产品码 |
|---|---|---|---|
| 滚动 home_scroll_perf 步 3 | rows_sync_settled timeout | **量法/夹具 proven**（本次红的成因）＋**潜伏量法缺陷构造 proven**（步窗时序偶合，已一并修） | 无罪 proven，零改动 |
| 封面 cover_bucket_direct 步 1 | cover_face_present probe=miss、cover_tone none | **夹具/量法 proven**（判读前提未立） | 无罪 proven（派生/池/呈现三面同窗活证），零改动 |

两项修复均落在场景侧（MomentBridgeScenarios.swift /
MomentBridgeUITest.swift）+ verify 新组 [191] CA191。SD 线（fix_scroll_
arch_debt）与 CV 线（fix_cover_bucket）的产品改动面经源码核对均未被
改判、未背本次红。

## 一、滚动 home_scroll_perf 步 3（run 37ce7d94，11:03:37–11:03:47 CST）

### 1.1 本次红 = 场景以 count=0 运行、步 3 在等一条构造上永不发出的行（proven）

步 3 旧形：以本步步窗（`ctx.windowEntries()`，ts ≥ stepStart）等
`APP home rows sync` 行，10s 超时判红。三条独立证据证明该 run 的
count=0、步 1/2 空转：

1. 步 1/2 的 Diag 步记行 `ms=0`（03:03:37.243/.247 UTC）——播种 ≥13 篇
   备忘 + 12 张 96×96 JPEG 渲染落盘不可能在 1ms 内完成；
2. run 窗内零 `BRIDGE snapshot id=` 行——步 1 在 count>0 时必经
   ensureSnapshot 并记 `BRIDGE snapshot id=<uuid> built=1`；环内同窗
   的 snapshot 行全部 reason=uitest_run（他源）；
3. run 窗内零 `HOME groups assemble` / `APP home rows derived` /
   `APP home rows sync` 行——无任何组装/派生/对账活动。

而 `APP home rows sync` 的记行语义（MomentHome.swift `syncRowRegistry()`）
是：仅当行注册表 added>0 || removed>0 才记行，触发点为 `.onAppear` 与
`.onChange(of: rowSyncSignature)`。count=0 → 不播种 → 呈现行集不变 →
该行永不发出 → 步 3 必然超时。**该红与被测功能（滚动/组装/发布）无关，
是场景在空参下的断言对象构造性缺席。**

count=0 的成因（该 run 实际 args 为何为 0）为 **unknown**：run 的 args
不在事后可取面。不影响定级——无论 args 从何而来，场景在 count=0 下
断言一条不可能出现的行即量法/夹具缺陷；修法对 count=0 明示豁免（见
1.3），对 count>0 修锚（见 1.2）。

### 1.2 潜伏量法缺陷：步 3 的步窗与被等事件不在同一因果链（构造 proven）

即便带 count 重跑，旧形仍有假红风险：被等的 rows sync 行由**步 2 的
播种**引发，却以**步 3 自身步窗**为计数窗——事件落窗与否取决于播种的
对账积压是否溢入下一步窗，属时序偶合。0.9.89 本景首跑绿
（SP 线报告 `firstFrameSettleMs=103`）正是偶合命中：seedHeavy 同步直调
FFI 写 13 篇 + 附件渲染，阻塞主线程使对账行延后落入步 3 步窗。SD 线
落地后组装耗时实测 ms=0/1/2（本次判读 Diag 实读 `HOME groups assemble`
行），积压排空不再可靠，偶合失效。故修复必须把量测锚前移到**动作点**
（步 2 起始），而非仅给 count=0 加豁免。

SD 改判核对（任务书点名疑点）：SD 三债为 D1 主线程全量重组装、
D2 增量归组（新记行 `HOME groups assemble`）、D3 冷启分阶发布
（`HOME staged first/rest`）；`syncRowRegistry()` 本体与其记行语义、
触发点均不在 SD 改动面，现行源码与 0.9.89 场景写作时一致。**「rows
sync 行被 SD 改判」不成立。** 分阶发布的确定性落定面仍在：rest 合并以
`HOME groups assemble` 收尾、呈现行集以 `APP home rows sync` 对账——
步 3 继续等 rows sync 行本身，判读强度不降（仍要求发布后行集对账行
在场方判落定），只改计数窗锚点。

### 1.3 修复（MomentBridgeScenarios.swift，场景侧）

- 步 2 起始记 `ctx.scratch["seedWindowStart"] = stepStart`（播种动作锚）；
- 步 3 改在全环（DiagLog.shared.today）找 ts ≥ 锚的首行 rows sync 作
  落定证据；`firstFrameSettleMs = (e.ts - seedAnchor) * 1000`——**量测
  口径变更已注记源码**：自播种动作点起算（含播种耗时），与 0.9.89 的
  步窗偶合值不可直接比对，后续 settle 序列以新口径为基线；
- count=0 时 `settleExempt` 明示豁免：断言 actual =
  `exempt (count=0: no seed action)`，不空等、不冒充落定量测（与步 4
  行程退化豁免同式）。

## 二、封面 cover_bucket_direct 步 1（run 0ded1725，11:01:07–11:01:24 CST）

### 2.1 派生/池/呈现三面无恙（产品无罪 proven）

夹具篇 m-27b677e8-100、封面附件 att-uitest-b0。run 窗（UTC
03:01:07.844–03:01:24.740）Diag 实读：

- 03:01:09.715 `HOME groups assemble facts=0/18`——总数 18 = 17 篇存量
  + 夹具（cleanup 后总数回到 17，反证夹具在册）；
- 03:01:09.743 `APP home rows derived n=26`、03:01:09.753
  `APP home rows sync +15 n=15`——夹具在呈现行集内；
- cleanup 03:01:24.743：derived 26→24、sync `−1 n=14`、删除 toast
  present id=m-27b677e8-100——夹具足迹增减自洽，派生面全程工作。

机制同小时同设备同版活证：02:30:50 UTC `IMG present via=cover sync=1`、
02:40:25 `IMG cover evict total=32`、02:40:28–50 多行 cover 面注册
（用户自用时段）——CV 独立池的呈现/淘汰/注册在真实使用中均在工作。

### 2.2 断裂点在视图级实现面：夹具卡从未进入视图层级（夹具/量法 proven）

- 夹具封面面的注册行（`UITEST face image.item register surface=cover
  id=att-uitest-b0`）在当日环内**不存在**；b0 在本 run 零 `IMG load` /
  `IMG present` 行——面未被实现、未请求解码，probe=miss 是下游结果而
  非池/派生故障。
- 病因：primeStep 旧形轮询的对象是**视图级实现面**（注册条目 +
  UITestCoverProbe 已解码探针），但其驱动 setup 与场景步序从不建立
  「夹具卡在视口内」这一前提：UITest 驱动按设计不导航；首页 List 只
  实现视口附近行（+6 缓冲）；夹具卡位由 `HomeRows.fold` 分栏决定
  （双列子列 >2 只显首卡、余卡折入「更多」行），且随用户库形态
  （分组/置顶/双栏）浮动。本 run 中夹具行在呈现行集内（模型级），其
  卡面未被实现（视图级）——判读面与前提面错位。
- 子问未分判（inferred，不阻塞定级）：「首页未在前台（编辑器在席）」
  与「卡在视口外/折叠行内」两因的证据同形（均致面不实现），Diag 无
  首页在席/离席判读行可分；修复对两因同治（收编辑器 + 揭示扫掠）。

### 2.3 修复（MomentBridgeUITest.swift，UITestScenarioCoverBucket）

- 新增 `homeScrollView()`（键窗根子树内面积最大且可滚者，与
  perfHomeScrollView 同选取）、`faceReady()`（注册 + hasImage +
  coverProbe 池身份同点）、`revealCoverFace()`（自顶逐屏 0.9×视口下扫，
  每位 poll 800ms 等 faceReady，至底停）；
- primeStep 重写：① 编辑器在席先 `BridgeNavigationChannel.requestClose`
  收座、home.view `closeDest` 密封；② 新增 `cover_row_present` 断言
  （`UITestHomeSurfaces.rowEntry(ctx.fixtureId)` 行集判读——行未立单独
  归因，不再与面判读混红）；③ reveal 后行原 `cover_face_present` /
  `cover_tone` 判读（期望 probe=ready、tone=ff0000 逐字不变）；
- returnStep：先同一 reveal 再行原断言（含 via 分支逻辑不变）；
- 判读强度：两密封断言均在判读点明写 `ok && coverProbe() == .cover`
  池身份合取（与 CV188 锁面同形，见 §三注）。

## 三、断言组 [191] CA191 与验证账

新组 **[191] CA191**（自编号：[190] 已被 sibling 分支
fix/roundtrip-adjudicate-0992 的 RA190 占用，合流时组号由组版改判；
尾行 ALL PASS 清单同步登记 [191]）：

- CA191-1 播种锚一写一读（写形/读形各恰 1）+ settle 量测锚
  `(e.ts - seedAnchor) * 1000` 在位；
- CA191-2 count=0 豁免三字面（`settleExempt` 判定/actual 文案/
  settle 量测行豁免分支）；
- CA191-3 `cover_row_present` 在册 + `revealCoverFace(ctx)` 调用恰 2
  （prime/return）+ 定义在位（段提取 = CoverBucket 枚举至 TapMatrix
  枚举）；
- CA191-4 封面段内 `timeoutMs: 15000` 恰 1（仅洪流相；prime 旧裸等
  回潮即红）。

负对照（隔离 harness 抽 [191] 本体单跑，最终源复验）：摘锚写 →
CA191-1 恰红；量测锚改回步窗形 → CA191-1 恰红；摘豁免判定 →
CA191-2 恰红；摘 return 揭示调用 → CA191-3 恰红；prime 段内首个
5000 改 15000 → CA191-4 恰红；还原后全绿。

验证账：

- **真类型检**：build-app2.sh 全量构建（70 文件逐一 primary、本机
  ~/ios-native 工具链），objects ok、**零 error**；ipa 产物
  13,885,919 B（仅作 verify 产物输入、非发版）。注：worktree 新鲜检出
  无 rust target，FFI 静态库借主仓同基线（71ad3817）产物——本线 Rust
  面零改动。
- **全量 verify（改后）**：`ALL PASS (incl [65]…[189][191])`，
  **1069 ✓ / 0 ✗**（= 0.9.92 基线 1065 + CA191 四锁）。
- **基线 verify（pristine、无产物）**：967 ✓ 后于 [187] 检查点停；红 =
  6 项环境红（ipa/Assets.car/开屏向量 ×2/语言包/SG49-4 样本，均因无
  构建产物）+ GA77-2b 一红——该红为基线跑期间本线并发编辑场景文件、
  其 python 抽段读到瞬时态的伪影（事后复抽段长 197,084 字符、锚全
  在位；最终全量跑无并发编辑，GA77-2b 绿）。
- **过程注（CV188 交界）**：中间一轮全量跑曾红 CV188 scenario
  registration——本线初版重写把 prime/return 两判读点的池身份合取收进
  faceReady 助手，CV188 锁的字面计数（`coverProbe() == .cover` ≥2）
  掉到 1。已按 §2.3 末条在两判读点恢复明写合取（语义等价：faceReady
  本含该条件），CV188 隔离复跑 OK、最终全量绿。此为断言锁面与实现
  形态的同形要求，登记备合流知悉。

## 四、装机复判格（随下一版车）

1. cover_bucket_direct 全四步绿为门：步 1 prime 含新断言
   cover_row_present + cover_face_present + cover_tone；步 4 return
   含 cover_return_present/via/tone。
2. home_scroll_perf 以 count>0 真跑（默认档或分阶格 count=30）：步 3
   rows_sync_settled 绿，firstFrameSettleMs 以新口径（自播种动作点）
   记账、与旧步窗值不比对。
3. 两景均在用户真实库形态下跑（非空库）——本两红的病因均与库形态/
   运行参数相关，空库绿不构成复判。

## 五、未定/留账

- count=0 的 run args 成因为 unknown（§1.1）；若后续再现空参 run，
  可在桥景 run 入口加 args 回显行定因——属诊断增强、本线未动。
- [191] 组号与 sibling 分支 RA190 的 [190] 相邻，合流时由组版统一
  改判（如需顺延，本组锁值不动、仅改组号与清单登记）。

# 0.9.93 发布报告（build 120）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


## 一、本版内容（三线合流：两裁定 + 一产品根治）

基线 main 71ad3817（0.9.92）。组号 [65]–[192]（[190]/[191]/[192] 三组新立，
定号见 §二改判账）；构建文件 70 不变；场景名集 29 不变。三线均源于 0.9.92
装机判读的红格裁定与伴生发现，裁定结论逐线摘要如下（全文见各线报告）。

| 线 | 内容 | 组 |
|---|---|---|
| fix/roundtrip-adjudicate-0992 @ 71f61aa4 | roundtrip 步 2/4/7 三红裁定与场景侧修复（产品码零改动） | RA [190] |
| fix/focus-request-revoke @ 536594d2 | 编辑器聚焦竞态根治（产品码；RA 线 §1.3 伴生定罪的独立产品线） | FR [191] |
| fix/carryover-adjudicate @ 0e9ef797 | 结转两红（封面步 1 / 滚动步 3）裁定与场景侧修复（产品码零改动） | CA [192]（合流改判） |

### 1. RA 线（fix_roundtrip_adjudicate_0992.md）

- **步 2/4 定级 = 场景量法问题 proven**：真机事件全在（apply/done/leave/
  queued/ready/branch preview 逐行可读），红因是计数窗锚步起始墙钟 +
  settle 逐键串行保险丝——步内采样点恒落在事件之前，事件迟至步窗外约
  20s 才落定被截断为 none/unrequested。修复（MomentBridgeUITest.swift）：
  动作锚 `markAction()/actionEntries()` + runner 每步清锚、两路 done 前
  各标锚恰一处、doneOrder 改读动作窗、斜杠路补 branch 状态落定级
  （新断言 `slash_branch_state`，settle 逐级锚在上一级完成点）、已转段
  三键改合并落定（单预算、期望逐字不变、缺失照红）。
- **步 7 nt_code 定级 = 场景格表自相矛盾 proven、产品无罪**：格表
  caret=4 与 wants（内容 a 之后 = 偏移 5）差一位；本地漏斗等价 harness
  以生产分析器原文件复现真机 actual 逐字（caret=4 的基线切分），余六格
  核算全一致。修复仅格表 `caret: 4 → 5` + 裁定注，分析器/漏斗/规格零改动。
- 伴生发现（§1.3）：斜杠 apply 置下的聚焦请求投递/清账皆异步，done 落在
  未清账窗口内可把已 leave 块拉回编辑（机制 + 真机指纹 proven）——本线
  未动产品码，独立成立 FR 线根治。

### 2. FR 线（fix_focus_request_revoke.md，产品码）

- 普查先行：聚焦请求三元组（focusBlockId + pendingCaretOffset +
  pendingSelectionLength）置下点 21 处、消费点 8 处、收口点 8 项逐个
  判读（牵出待裁面：无；相邻面 wantsInitialFocus 单独登记不动、同型
  窗口 unknown）。
- 根治 = 生命周期单点 `EditorModel.revokePendingFocusRequest(target:via:)`，
  三收口调用：finishEditing 辞焦前无条件撤销（via=done）、
  textViewDidEndEditing 目标限定撤销（via=endEditing，竞态本体收口）、
  deleteBlock 目标限定撤销（via=delete，顺带补删块后 focusBlockId 悬空
  的卫生缺口）。目标限定为构造前提：拆/并/撤销迁移中新请求恒先于旧块
  失焦投递，无条件撤销会误杀迁移目标（反事实 proven）。消费面投递/清账
  形态逐字不动；diff 纯增 +145 行、零删除、无新文件。

### 3. CA 线（fix_carryover_adjudicate.md）

- **滚动 home_scroll_perf 步 3 定级 = 量法/夹具 proven、产品无罪**：
  本次 run 以 count=0 空转（步 1/2 ms=0、无快照行、步内零对账行），步 3
  等的 `APP home rows sync` 是「呈现行集变化时才发」的事件行、构造上
  永不发出；且潜伏缺陷 = 步窗与被等事件不在同一因果链（0.9.89 首跑绿
  靠步 2 同步播种阻塞主线程的对账积压溢入步窗，SD 增量组装后偶合失效）。
  「rows sync 行被 SD 改判」经源码核对不成立。修复（桥景侧）：步 2 记
  播种动作锚、步 3 自锚回读全环落定、`firstFrameSettleMs` 锚前移至动作
  点（量测口径变更已注记源码、新口径为后续基线）、count=0 明示豁免。
- **封面 cover_bucket_direct 步 1 定级 = 夹具/量法 proven、产品无罪**：
  派生/池/呈现三面同窗活证（夹具在呈现行集内、CV 池在真实使用时段有
  呈现/淘汰/注册行），断裂点在判读前提——旧形无任何步建立「夹具卡在
  视口内」，面未实现则 probe 恒 miss。修复（UITest 侧）：prime/return
  先收编辑器密封前提、新增 `cover_row_present` 行集分开判读、
  `revealCoverFace` 揭示扫掠后再行原 face/tone 判读（期望逐字不变、
  两判读点池身份合取明写，与 CV188 锁面同形）。

## 二、冒烟与产物（tree 全量，smoke_ios.sh）

- cargo：**312 passed / 0 failed（22 suites）**（单独复跑计数；其中
  `bomb_package_imports_via_staging` 为分钟级长跑测试，本轮实测在跑
  非卡死、终局 ok）。
- verify：**1080 ✓ / 0 ✗，组 [65]–[192] ALL PASS**。总账逐项闭合：
  1065（0.9.92 基线）+ 5（RA190）+ 6（FR191）+ 4（CA192）= 1080。
- **组号改判账**：[190]=RA190、[191]=FR191 按两线定号落位；CA 线自编
  [191] 与 FR 撞号，合流改判 **[192] CA192**——其 verify 段整组改名
  （组头 [191]→[192]、锁名 CA191-1..4→CA192-1..4、段内变量
  BSCEN191/COVER191→BSCEN192/COVER192、组头组号注改记改判源由），
  锁值/判据逐字不动；FR 段尾 ALL PASS 累计清单补入 [190]、CA 段尾
  清单补齐 [190][191][192]，末行清单 [65]–[192]。
- 合流冲突账：verify_ios.sh 尾部堆叠冲突 2 次（FR、CA 合入时），均按
  [190]→[191]→[192] 顺序逐块对读收口、未整段取舍；MomentBridgeUITest
  .swift 两线改动区域不重叠（RA 约 317–4300 行段 / CA 约 9908 行后）
  自动合并；FR 产品四文件（EditorModel/Text/View/DiagCoverage）无冲突。
  **组版代码修复：零笔**（改判属合流决议、已逐项记账于上）。
- 环境账（非代码问题）：① tree 克隆尖为 7f218632（0.9.92 收口报告笔
  71ad3817 仅在本地 main、未曾上 tree），bundle 基点改以 7f218632 重打、
  md5 双向一致后 fetch/checkout 正常；② 0993 克隆的 rust/target 以硬
  链接复用 0992 克隆产物（三线零 Rust 改动），/data 全程 73%、无需清盘。
  组版前已核 tree macho-entitle 为现行版（md5 c2cf6bb7）。
- ipa：13,920,064 B，md5 `f7840932ea8e452e09f52e2ebddb66be`（27 分片
  拉取与 tree 原件双向一致）；包内实读 **0.9.93 / build 120 /
  com.canopies.moment / MinimumOSVersion 17.0**、无 PlugIns、mathjax
  资产在位（mathjax-svg.js sha256 `899e4d23…` 与仓内资产一致）。落
  ~/workspace/your_files/Moment-0.9.93.ipa。较 0.9.92（13,911,120 B）
  增 8,944 B（三线净增：FR 产品码 + RA/CA 场景码）。

## 三、装机判读序（主线桥跑，未绿不宣布对应项收官）

- **① roundtrip 复判步 2/4/7（RA 门）**：跑 `math_render_roundtrip`：
  步 2 斜杠路 branch 落定级 + 动作窗记行全绿、步 4 三键合并落定全绿、
  步 7 autoclose 七格（nt_code caret=5）全绿；步 2 若因 FR 竞态在修复
  前形态复现而红，按 fix_roundtrip_adjudicate_0992 §1.1 时间线对读
  定级（本版 FR 已同车，预期不复现——见 ②G1 同源互证）。
- **② 聚焦判读（FR 门，§5 预列）**：G1 竞态格 = roundtrip 步 2 形态
  （斜杠 mathInline apply → 驱动速度立即 done）：`EDIT donecapsule
  done` 恰一、branch 在 branchSettleMs 内落定 preview、done 后无
  `EDIT donecapsule expand` 回潮、无须第二次 done；窗口命中时
  `EDIT focus revoke … via=done|endEditing` 记行在窗内（未命中亦合格，
  判读以 branch 落定与无回潮为准）。G2 落焦全集回归：roundtrip 全步、
  `undo_redo` 场景、开新篇初始落焦、跨块 ↑↓、canvas 空白点按落焦、
  xsel 全选/收拢落点——全绿为门。G3 删除格：删请求目标块后
  editor.view#focusBlockId 判读为空、无异常落焦。
- **③ 封面复判（CA 门）**：跑 `cover_bucket_direct`：步 1 prime 含新
  断言 cover_row_present + cover_face_present（probe=ready）+
  cover_tone=ff0000；步 4 return 同式（present/via=cover/tone）。须在
  用户真实库形态下跑（非空库）——本红病因与库形态相关，空库绿不
  构成复判。
- **④ 滚动复判（CA 门）**：跑 `home_scroll_perf`（count>0 真跑，默认
  档或分阶格 count=30）：步 3 rows_sync_settled 绿，firstFrameSettleMs
  以新口径（自播种动作点起算）记账、与 0.9.89 步窗旧值不比对；三档
  帧率/footprint 判读沿 0.9.92 判读序 ⑧ 结转口径。
- **⑤ 公式回归抽验（防三线误伤）**：跑 `math_capture_probe` 生产格：
  ready + ink>0 + `via=jsc`、无宿主格视图 delta == 0、度量格自洽——
  三线均未触公式链，此格为合流完整性抽验，红即合流误伤定罪。

## 四、bump 与合流

- bump：0.9.92 → 0.9.93、build 119 → 120（b52c35c1，build-app2.sh
  两字面 + 设置页关于行）。
- 合流序：RA（71f61aa4，快进）→ FR（ed73638d，verify 尾冲突收口）→
  CA（9ebbcc02，verify 尾冲突 + [192] 改判收口）→ bump（b52c35c1）。
- 合流尖：见 main 收口笔（本报告随收口笔合 main）。

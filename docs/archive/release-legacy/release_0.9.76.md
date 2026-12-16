# 组版报告 0.9.76（build 103）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-29 组版。基线 main 418daec（= 远端），新建 worktree Moment-release-0976 / 分支 release/0.9.76，六线逐线 merge 合入（各线提交可辨）+ 组号收口笔 + 本 release 笔（与版本号 bump 同笔，CI 不变量）。本版主线：0.9.75 装机当日用户实报五症的全面排查根治合流——其一搜索文本字重不跟随系统（裸 `.font(.system(size:))` 绕 FontFactory 普查 266 处、常规档 162 处全改）；其二图片卡首入闪空态骨架（解码在途合流 + 开篇预解码 + 首载度量补齐）与升级首启 20 秒静默（看门狗改前台计时 + 两段式，定因 = 进程挂起假阳性、非加载链阻塞）；其三音乐卡恒卡骨架（补拉谓词把 status=loading 整类排除的原生独坏，改 Web 等价式 + 超时 10s→20s 对齐）；其四连续删除闪退（删除链五处 proven 缺陷根治 + 待删决策核心值键控独立成文件 + 连删压测景；崩溃 trap 点本身无 .ips 通道判 unknown，可观测性已补到再发即定因）；其五撤销/重做三症（协调器保鲜 / 持焦重载前置 / 历史屏障 / 三指手势转发具名入口）；其六 CI 红定因（8c143c5 失败 = verify_rustweb §20 取源漏改指，功能修复已由 0.9.75 部署段 448a43e 在基线内，本线贡献定因报告 + 沿革注全文化）。合并坐标与冲突解法见 §二。

**推送状态**：组版全笔以钥匙串经典 PAT 快进推送（禁 force）。CI 修复已在合流内（§20 取源），推送后 CI 应自然转绿——GitHub 读路仍断，绿否以邮件/后续可读为准，不冒充已验。账号 flagged 与申诉 #5071106 状态不变（本日 CI 曾实际跑起一轮，与「Actions 用户级禁用」旧说法对不上，原因未核实，不据此断言解封）。

## 一、本版内容（按线分组）

| # | 线 | 内容 | 定案 |
|---|---|---|---|
| 1 | 搜索文本字重跟随系统（fix/search-text-font-factory，15 笔） | 定因：搜索 TextField 与收起面触发文本用裸 `.system(size:)`、不经 FontFactory、不响应系统粗体开关，与同胶囊已走工厂的放大镜图标分叉。全仓普查 266 处分类：(a) 常规档 162 处全改工厂出口（13 文件分笔、字号逐值不变）；(b) 显式粗体 88 处按工厂映射表判非同症未动（形态单源收口留账）；(c) 判外 19 处（等宽数据/代码面、滑杆固定度量、Widget 独立进程）。verify 新组 SF116 + 改指 HB91-1/FW94-3/PC44-5，负对照实证 | fix_search_text_font_factory.md |
| 2 | 图片首入闪骨架 + 首启静默（fix/image-first-entry-flash，5 笔） | 线一 proven：封面与编辑器面同键同桶无分叉，真因 = 开篇零预热（篇内多图首入恒冷解码）+ 同键并发解码不合流 + 首载无度量。根治：MediaDecode 在途合流（同键只解一份）+ EditorModel.init 单点 prefetch 全篇图 + IMG load ok/hit/prefetch 打点。线二 proven：首启数据工作约 250ms 全在后台队列、种子非堵点，19.9s 静默 = 进程未在前台执行、看门狗按墙钟误报；「数据 98ms」为 Clock 惰性原点伪装。根治：看门狗前台计时（scenePhase 停/续）+ 两段式（pending → 2s 宽限复查才 fired）+ LAUNCH 三括号打点 + Clock 锚定 init。封面 register 翻转判 inferred-良性不立案。verify 新组 PF116/LW117 + R19-13 改指（arm 普查扩 resume 段） | audit_image_first_entry_flash.md |
| 3 | 音乐卡补拉根治（fix/music-card-hydrate，4 笔） | 定因 proven：原生补拉谓词把 status ∉ {ready,input,loading} 才补拉，种子四卡恰为 meta=null + status=loading 被整类当「在途」排除、永不达解析，骨架永恒；Web/原版均把 loading 当补拉对象，原生独坏。同型陷阱：拉取中被杀落盘 loading 亦永死。根治：谓词改 Web 等价式（跳过仅限 meta.title 非空且 status≠loading）+ fetchLinkMeta 超时 10s→20s（QQ 链实测 15.6s）+ MUSIC 全链打点与失败三因分立；失败落既有 errorCard（非陷阱）。端点活探：共享 Worker /meta 对 4 条种子 URL 全 200、title 逐一相符。core FFI 保全测试：url/status/meta 两次往返逐字段断言。桥 attrs 空 = 桥序列化盲区、非设备丢字段（证伪留账）。verify 新组 MC116 | fix_music_card_hydrate.md |
| 4 | 连删闪退根治（fix/consecutive-delete-crash，3 笔） | 时间线 proven：四删逐项对账 17→13、零丢失/零复活/零重复删；第 4 删标记已落盘而 tap 行缺失（节流刷盘丢行）。trap 点 unknown（如实）。proven 缺陷五处全治：① 删除链 Diag 不耐久 → DiagLog.flushNow + 关键行即时刷盘；② 定删旧序「先摘登记后查只读」致悬空态 → 检查前置 + 重 arm 自愈；③ softRemove 吃视图快照整篇 upsert 可回滚存量 → 按 id 回模型现行项（对齐 Web）；④ 到期提交只查在位 → 新文件 MomentPendingDeletion.swift（PendingDeletionCore 值键控三态/定序/再水化分流，对齐 Web arm_purge）；⑤ 落盘失败被吞 → 软删中止（堵窗内杀进程静默复活）。再水化语义未动（正面对照）。桥景 delete_burst_roundtrip 入册（13→14 景）。构建遍数 55→56。verify 新组 DC116 + 计数锁改指（B27-2 13→14、B67-6 高危 7→8、构建遍数全集 55→56） | fix_consecutive_delete_crash.md |
| 5 | 撤销/重做三症根治（fix/undo-redo-apply，含报告共 6 笔） | 三症定因：① 三指滑动无投递面（自研引擎未接系统手势事件）；② 菜单撤销应用不即时——持焦重载门落空 + 幻影锚 + sel 失真，视图要等失焦/完成才刷新、焦点恒 @0+0；③ 撤销后打字按回车丢字——协调器指孤儿（结构操作按旧模型重建、新字只活在视图层）。根治五笔：协调器保鲜、持焦重载前置、按 id 版本承接、历史屏障（撤销后新编辑清 redo + 结构操作前视图入模单点）、手势转发（系统三指手势路由引擎具名入口、与菜单同路）；dedup 选区刷新。场景 undo_redo_roundtrip 改判新账。verify 新组 UR117 + 改指 E47-1/E47-5/U4b-3 | fix_undo_redo_apply.md |
| 6 | CI 定因（fix/ci-diag-8c143c5，2 笔） | 8c143c5 CI 红定因 proven：verify_rustweb §20 双端容量锁的 NATIVECAP 取源仍指 MomentApp.swift（拆分 B4 已迁 MomentDiag.swift）→ 空提取假红。功能修复已由 0.9.75 部署段 448a43e 落入基线 418daec（本线 worktree 相对基线的代码差仅注释沿革全文化 + 定因报告），合流后 §20 取源与基线逐字一致、锁值 2000 不变。逐 step 复跑账与负对照见定案 | ci_diag_8c143c5.md |

**不含**：小组件/iCloud/APNs（等个人 Developer 账号）、天气双 key 轮换（用户裁暂时不换）、(b) 类粗体 88 处形态单源收口（判非同症、零行为变化跟进批，未派）、首页冻结区拆分两批、Web 生产代码任何改动（本版 Web 不重部署，生产戳仍 `484a669af1`）。

## 二、合并对账（逐项实测）

- **合并方式**：release/0.9.76 分支自 418daec 起，六线逐线 `git merge`（合入序：searchfont → imgflash → musiccard → delcrash → undofix → cidiag）。Swift 源码文件全部自动合并（含三线同改的 MomentEditorModel.swift 与 MomentLibrary.swift），逐线以「分支新增行全数在位」机械审计收口（终审：六线全文件新增行除各线自身 ALL PASS 终行变体与下条 CONTEXT 戳记行外零缺失）。
- **verify_ios.sh 尾部冲突（四线同型）**：SF/PF+LW/MC/DC/UR 六组均追加于脚本尾同一锚点，逐线冲突逐线在位拼合（保留已合入组、插入新组段、终行 ALL PASS 清单合并），每段拼合后与分支原段**逐字节比对一致**才提交。
- **组号撞号收口（组版笔 a380437）**：[116] 四家（SF/PF/MC/DC）、[117] 两家（LW/UR）。保留先到者：SF116 守 [116]、LW117 守 [117]；PF116 → **[118] PF118**、MC116 → **[119] MC119**、DC116 → **[120] DC120**、UR117 → **[121] UR121**。各组加改号沿革注、锁值/判据一字未动；交叉引用同步改指（verify 内 E47 细锁注 [117] UR117-5 → [121] UR121-5；MomentPendingDeletion.swift 注释 [116] DC116-3 → [120] DC120-3）；ALL PASS 清单终值增列 [118][119][120][121]。全脚本组号唯一性机械扫过（唯一双现 [73] 为 PD73 棘轮自扫字面、基线既有、非组重复）。
- **--ours 误伤与修复（组版笔，对账留痕）**：imgflash 合并时解 verify 尾部冲突曾用 `checkout --ours` 整文件取舍，其 R19-13 改指四 hunk（中段自动合并段）被一并丢弃；musiccard 合并前查觉此险（其 verify 差仅尾段、无恙），delcrash/undofix 两线改走在位解冲突未再整文件取舍；imgflash 四 hunk 已从分支 diff 提取单独成 patch 恢复（新增行零缺失复核 + R19-13 本机 verify 实跑绿、arm census 含 resume=1），独立成笔留痕。
- **cidiag 两件对账**：① 其 verify_rustweb.sh 相对基线仅注释差（功能修复在基线内，见 §一.6），冲突为两份沿革注同位——取 cidiag 全文版（定因出处完整），NATIVECAP 取源行与基线逐字一致。② 其分支 CONTEXT.md 把生产戳自 `484a669af1` 回退为 `07cb6a0a69`（ stale 副本误带）——合流未采、现行戳保持 484a669af1，此行即终审审计中唯一被否决的分支新增行。
- **文件数账**：app .swift 合流后 **56**（delcrash 新增 MomentPendingDeletion.swift），swiftc -parse 56 文件全过；构建接线与计数锁（DC120-4：56 遍 + pendingdeletion.o ×2）本机 verify 实跑绿。
- **棘轮**：CNT=406 / FLOOR=34 / PRES=1408，合流后本机实测逐值同基线、零增量。
- **本机 verify 合流树对账**：**859 ✓ / 6 ✗**——6 红与各线 worktree 终跑同集（ipa 不存在 + 产物缺失 4 项 + SG49-4 样本缺失，皆产物缺失环境红、tree 构建后自清）；源码面零红。六新组全绿：SF116、PF118、LW117、MC119、DC120-1..5、UR121-1..7。

## 三、验证

- **冒烟 / ipa**：冒烟先于推送——合流树经 bundle 通道同步 tree（本机冒烟环境 0.9.75 三连坏未修、不回本机），tree 上 smoke_ios.sh 全量 ALL GREEN 才出包、才推送。结果登记于收口附注。
- **Web**：本版无 Web 生产代码改动，不重部署；生产戳仍 `484a669af1`（verify_live 结论沿 0.9.75 收口附注）。

## 四、装机后验收清单（归主线装机后自跑；用户目检项单列）

**本版六线真机终判项**：

1. **音乐卡复验**（桥）：editor_open demo_music → Diag 应见 `MUSIC hydrate pending=4` 与四条 `MUSIC resolve …->ready`（dm3 QQ 链可 >10s、20s 内落定即可）；重开无 hydrate 行（不重复拉）；拉取途中强杀重开应被补拉落定。
2. **三指手势终判**（用户真手）：编辑器内三指左滑撤销 / 右滑重做即时生效（桥驱动只证具名入口同路，真手势投递以此为终判）。
3. **撤销即时性**：菜单撤销 → 文字当场消失、光标按撤销语义落点（不再等点完成）；撤销后原地打字按回车，新字不消失。桥景 undo_redo_roundtrip 复跑全绿。
4. **连删压测**（桥）：delete_burst_roundtrip 全步（连删 4 → 撤销 → 再删轮次更替 → stale_commit_refused → counts_reconciled）；用户侧再行连续删除多篇不闪退（trap 点若再发，新打点应可定因）。
5. **图片首入**：冷启速开 15 块真实篇（m-f62fe13d-911）→ Diag 应见 `IMG prefetch n=` + 逐面 `IMG hit` / `IMG load ok ms/dec/bytes`，首入骨架窗显著收窄；LAUNCH 三括号 <1s；切后台 15s 回前台不 fired（看门狗前台计时）；SMOKE ms 与墙钟同量级。
6. **搜索字重两态**（用户目检）：系统「粗体文本」开/关 → 搜索框文字、收起面「搜索」与放大镜图标同步变粗/复常。

**0.9.75 §四结转未闭环项**：

7. **桥复跑两格**：红格一三景（gallery_add_append / gallery_items_follow / image_block_seated_load，三叉判读同 0.9.75 报告 §四.1）；红格二 settings_surface_roundtrip 全七步（判读同 §四.2）。
8. **safe_mode 受限集九件**：重新布防 rescue_arm_safe_mode + 用户再冷启一次后窗口内抽查。
9. **EDT-62 pf/phf 回收**（全四格 + 两值回收判读）；**EDT-66 cycle 三卡复跑**；**home_surface_roundtrip 复跑**。
10. **用户目检（像素格）**：字重两裁观感、滚动条两卡目检、首页 G4、文字大小行内展开五格 + 视觉终判、桥单卡目检、EDT-67/68、SET-11、statusbar_band、home_geometry 余三格、图文卡空态接缝、Web 横屏三格、bridge_status manifestHash 对账（全项口径同 0.9.75 报告 §四.5–7）。

---

**附注**：装机终判积压（0.9.63 §四、0.9.59 §七、0.9.58 余项、横屏 V-1~V-6）继续挂账、不在本版收口范围。冒烟 / 推送 / ipa 结果见收口附注。

---

**收口附注（冒烟 + 出包 + 推送，2026-11-29）**：

- **冒烟 = tree 全量两跑**：首跑 [3/4] 构建段被一处真实类型错误拦停——连删线新增 `DiagLog.flushNow()` 的闭包 `{ [weak self] in self?.schedulePersist(immediate: true) }` 单表达式 + 可选链被推断为 `() -> ()?`，与 `DispatchQueue.main.async(execute:)` 期望的 `() -> Void` 不合（MomentDiag.swift:681）。各线门禁只到 swiftc -parse 语法层、不查类型，tree 冒烟全量类型检查为其首次真查，门禁按设计拦下；归属单线缺陷，非合流问题（flushNow 文本在连删分支尖与 release 树逐字相同）。修复笔 `2ab4da0`：闭包改 `guard let self` 多语句形、与同文件 log() 同形、行为等价，通读全函数确认语义无漂移；全仓同型闭包顺扫仅此一处。增量 bundle 重同步 tree 后从 [1/4] 全量重跑：**SMOKE ALL GREEN**（cargo test → FFI → 构建 → verify_ios.sh ALL PASS，组 [65]–[121] 全绿；构建日志零 error 行，无后续同型类型错误）。
- **ipa**：`~/workspace/your_files/Moment-0.9.76.ipa`，12,541,585 B，md5 `2bb5b9dc77263961eb44c791a35afb0d`，无 PlugIns（tree 构建、分片拉回、md5 与 tree 原文件逐字一致）。
- **Web**：本版无 Web 生产代码改动，未重部署；生产戳仍 `484a669af1`。
- **推送**：组版全笔 + flushNow 修复笔 + 本收口附注笔以钥匙串经典 PAT 快进推送 main（禁 force），以 `git ls-remote` 与本地 HEAD 逐字一致为完成判据（推送后核）。

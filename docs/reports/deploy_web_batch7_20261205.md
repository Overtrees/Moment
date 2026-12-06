# Web 批七部署报告（S5 收口：合流 + tree 全量验证 + 部署）

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-06（2026-12-06 文档精简批自 deploy 分支/历史提交回收）

分支：`deploy/web-merge-batch7-20261205`（合流尖 daf4a041 起，部署尖以正文为准）。
内容：批七编辑器游程重构 S1–S4（行内派生收敛 / 游程宿主化 / 原生选点驱动 replaceRange / xsel 引擎整段退役）+ 字数新口径 Web 面 + S5 收口清债（探针债④、§77 登记实设、字数消费方对账）。

## 一、合流对账

共同基点 **2997addc**（批六合流修正二）；批七设计基点 dc3fa1fa 为其直子。

### 生产侧增量（基点 → 生产尖 b84beedf，共 7 笔）

| 笔 | 内容 | 面 |
|---|---|---|
| 16da0f2f | 批六部署终局报告 | docs |
| d3b446f2 | SCROLLTRACE 过滚采样埋点 + §78 锁 | diag.rs / 探针 |
| 6440ff86 | SCROLLTRACE pg= 拼接修法 + §78 补锁 | diag.rs / verify |
| 7b099e5e | SCROLLTRACE 部署报告（生产戳 e821261e32 上线） | docs |
| 80998559 | 接缝根治：#editor-root 整屏背景退役、根单源 | editor.rs / css / §74 |
| a98882a6 | 根节点背景注释避根色函数字面（根色收口锁 (i) 回 2/2） | editor.rs 注释 |
| b84beedf | page_anim 迁状态类（§39 F-2 棘轮归 0） | editor.rs / css |

接缝部署线状态（开工实读）：两锁修法已成笔并三分支同尖 b84beedf；其 tree 部署段与本线合流并行、互不抢占——本线合流以 b84beedf 为生产尖，tree 全量排在其部署收口后；冲突面以其报告（deploy_web_bg_root_single_20261205.md）为准，本线未改其任何口径。

### 批七侧增量（dc3fa1fa → f44ca9e6，共 18 笔）

- S1 行内派生收敛 ×8（10235332 文法单点+涂装派生、99c30428 NBSP 根治、26b5e84a 元素后首空格 &nbsp;、fbe37919 __mnPaint 记行、d4945549 文本守卫改判、2ee4a05b 块尾零宽锚、9eb88a5c 探针改判、5103c7f5 报告）
- S2 游程宿主化 ×4（a249ad40 落码、72ea0537 探针+§79、21d05544 报告、32f1a877 tree 验证回填）
- 字数改判 ×1（58bcb0fb，§80）
- S3 原生选点驱动 ×2（eb375a1e 落码+债⑤、5d4f50d7 报告，§81）
- S4 xsel 退役 ×1（166d17b4，§82 硬门）
- S5 收口预备 ×1（f44ca9e6：债④改判+§79 入锁、§77 实设、highlight 字数期望 118 改判）

### 合流结果

`git merge --no-ff prod/feat` → **daf4a041，零冲突**。重叠文件 editor.rs / editor.css / verify_rustweb.sh / TESTING.md 均自动合入；抽核：editor.rs 内 page-anim- 4 处与 RunSegView 装配 3 处并存、#editor-root 无 background 字面（接缝修法 intact）；verify §77–§82 六节在合并树本地单跑全绿（§78 位于文件尾部——生产侧追加位，节间独立、不影响判读，仅登记）。

**补令核实（2026-12-05 续跑线）**：主线补令称 daf4a041 未含 a98882a6 / b84beedf 两笔裁决提交、须 cherry-pick 后再验。续跑线实证**两笔均已在 daf4a041 祖先链内**（合流即以 b84beedf 为生产尖合入，`git merge-base --is-ancestor` 双双命中），cherry-pick 无对象、不执行；内容面三锁本地单跑复核：根色收口锁 (i) 按锁源码口径计 editor 模块 `apply_root_bg` hits=2 / 合法形态 calls=2 ✓、§39 全节 ✓（editor.rs `style: "` 计数 0、page-anim- 类 4 处在位）、§74 全节 ✓（含接缝续锁：#editor-root 无自带整屏背景 + 根派生单点）；tree verify_rustweb 全量 ALL PASS 终证（见 §三）。接缝线此前停线系其在 80998559 本体（未合流树）上验出 2 红，与合并树无关。

## 二、同批清债账

- **探针债④**（probe_run_host 读 Diag 固定短等待 400/500ms < 落盘去抖 1000ms）：五处 Diag 读点全改判条件轮询 `readDiagExpect`（等目标行落盘、上限 DIAG_WAIT_MS=5000、命中即返、超时读回现状交断言判红）；§79 入锁（helper 在位 / 上限 ≥2500 / `await readDiag(page)` 直读形态缺席 / 读点恰 5 处），负对照实证（DIAG_WAIT_MS 改 500 → §79 当场红）。
- **§77 登记销账**（批七设计 §四登记项逐项）：① S1 文法单点/涂装派生——§77 本节 S5 实设（此前仅名义节号），锁 tag_spans 单点+金标测、卡面双消费、涂装产出+往返测、__mnPaint 回推单点、realtimeHighlight 退役零残留、.mn-tag 同令牌、探针登记；② §79 宿主形态锁+probe_run_host（S2 已销）；③ §80 字数（字数线已销）；④ §81/§82（S3/S4 已销）。设计 §四四项登记全数销账。
- **字数消费方对账**：smoke-rustweb-highlight 旧期望 114（旧口径：段落首叶）按新口径改判 **118**（《周末看展记录》段落三块 114 + 标题块「实用信息」4 字、备忘标题不计；旧值经种子原文逐字复算对账、新值经 char_count 源码口径核定），注血统入探针注释。
- 设计 §五差异项 W-1～W-4 与 D-1 复制口径：已于 S3/S4 报告逐项裁定（段间单 `\n` 随 S4 统一落地），本批不新增差异。
- 设计未竟面（导出快照面胶囊缺席）：已知界、非本批面，仍归导出保真线，登记不销。

## 三、tree 全量验证账

对象：tree 克隆 /data/home/work/Moment-webrun-s2 @ daf4a041（用户 2026-12-05 17:29 明示放行后执行；开工时 121 冒烟已收口、串行令牌空闲，/data 3.7G）。

- **构建**：build.sh（MOMENT_SQLITE 恒开）dist ready，主 wasm **4,223,320 B**、md5 **bc563501de493a907ac5263fc4844844**，新戳候选 **bc563501de**（sw VERSION 同值、构建内对账）。注：首轮构建中途因补令核实被本线误杀包装脚本一次（cargo 本体存活跑完、dist 残留 S2 旧产），已整轮重跑构建收口，dist 为 daf4a041 本体无疑。
- **cargo test（core+web）**：15 套件全 ok、**325 过 / 0 败**。
- **verify_rustweb 全量**：**ALL PASS**（242 ✓ / 0 ✗，含 §77–§82 与接缝续锁）。
- **run_all 一次**：SOME SUITES FAILED，判读分四层（具名 FAIL 40 件）：
  1. **cargo 段环境红 1**：moment-storage 29 过 / 1 败 = 炸弹测 StorageFull（code 28），与 119/120 冒烟、SCROLLTRACE 批同测同判，磁盘环境因 proven、本批未触 storage。
  2. **基线同集 33 件中 30 件维持基线红**（与批六基线同集同因族，逐件对名）：smoke-rustweb-export、probe_batch3、probe_list_cards、probe_slash_anchor、probe_root_dim、probe_lightbox_page、probe_menu_attach、probe_page_transitions、probe_weather、probe_backup_fresh、probe_delete_undo、probe_undo_toast_safearea、probe_launch_readability、probe_splash_replica、probe_empty_states、probe_shortcuts、probe_tap_targets、probe_a11y、probe_img_reserve、probe_img_firstframe、probe_sw_update、probe_b_group、probe_click_dead、probe_diag_ui、probe_music_cover、probe_pin_guide、probe_idb_split、probe_icon_unify、probe_itc_fill、probe_svg_blob；另 3 件基线成员本轮转 PASS（probe_card_menu、probe_undo_granularity、probe_rescue）。具名 FAIL 40 件 = 本层 30 + 判词伪影 1 + probe_bridge_input 1（B-8 新红与 B-12/D-1 维持红同件分账，见 4/5 层）+ 新红其余 8 件。
  3. **判词伪影 1 件**：probe_editor_bg_seam 实质 **PROBE PASS**（全检 ✓，含新口径「根单源底色：html/body 同值 + #editor-root 透明 rgba(0,0,0,0)」——接缝修法在合并 dist 内实证在位），run_all 具名 FAIL 仅因判词 PROBE PASS 与门禁 grep ALL PASS 不合（探针债③，本批未清——S5 只清了债④，登记续挂）。
  4. **B-12 / D-1**：按既定性维持红、不计引入（§六立项），本轮逐件复核同因（B-12 轨迹形态同前、D-1 对照行同前）。
  5. **本批新红 9 件（全数单独复跑、确定性复现，非时序伪影）**——见下表，**引入红 ≠ 0，部署停线**。

### 新红判读表（复跑均同签名）

| 套件 | 失败断言 | 证据与定界 |
|---|---|---|
| probe_run_host | §8 Diag 钳制记行（焦端钳为 rh-list@6） | 功能面钳制断言全 ✓（codeBlock 存活/落头块/未及 p3），唯 Diag 记行读不到——决策点记行缺失或行文不合，债④新口径（readDiagExpect 轮询）下仍确定性红；S3 段该记行此前未经实跑（其运行验证即押 S5），属 S3 记行面欠账 |
| smoke-rustweb-highlight | 斜杠行 `[data-act="highlight"]` 不可见（8s 超时） | 行定义在源码在位（render.rs SlashCmd）；Enter 拆段后新段内打 `/` 面板不出该行——S2 宿主化后新拆段落的斜杠触发面嫌疑；字数 118 新期望本轮 ✓ |
| smoke-rustweb-w3 | paste html lands / paste text lines split | 合成 ClipboardEvent 粘贴（activeElement 派发）在游程宿主内不落模型；S2 宿主化前逐块监听形态已变，产品路（真实粘贴）与探针路的分界候修复线代码层定因 |
| probe_bridge_input B-8 ×2 | 跨段粘贴后模型 = `["x","y","","zaaaa","bbbb","cccc"]` | **模型级实证**（桥读回文档模型、非 DOM 量测）：多一空块且 z 与 aaaa 粘连——S3 原生选区粘贴臂（paste 守卫臂）的落块结构错误，产品路缺陷定界 |
| probe_drag_pickup ⑥ | 文本块快拖产生选区 selLen=0 | S4 登记的无头 Chromium 原生拖选宿主界风险实跑坐实为红；产品真机面未定，候修复线判 |
| probe_lift_surface | lm-para 长按拾起 / lm-head·lm-todo·lm-quote 单元存在 / lm-para 桌面拾起 | 该探针未随债⑤适配游程宿主单元模型（与 drag 两探针 S3 前同型），探针侧/产品侧分界未定 |
| probe_twocol_flow_span | F3/F4/F6a/F7e/F8 | DOM 序枚举只见 11 块、canonical 期望 15 块切分——枚举面与宿主结构不合嫌疑 + F8 点空白 focus=null，混合未定 |
| probe_longpress_feel B3 | 编辑中文本块长按不拾起 | 单断言确定性红，因未定 |
| probe_music_capsule ⑥ | 解析后焦点未落卡下新补空段（focus= 空） | SCROLLTRACE 期复跑曾 PASS、本批确定性红——S2 焦点路由（hostOf 映射）嫌疑，未定 |

## 四、部署账

**未部署（停线）**：run_all 引入红 ≠ 0（新红 9 件、B-8 为模型级产品路实证），按门禁纪律停在部署前。生产分支 feat/web-splash-rust-page **未快进**、线上仍为 **e821261e32**（SCROLLTRACE 戳）不变；归档戳 bc563501de 未归档、dist 留 tree 克隆在位（同 dist 即判读对象，修复线可直接复用复验）。接缝单独部署线待命未动——本批未落地，其承接凭据不成立，接缝上线随修复后重批。修复面建议（候主线派线）：B-8 粘贴臂落块、highlight 斜杠触发（新拆段）、w3 粘贴事件路、run_host §8 记行四件为产品路优先；lift_surface / twocol 两探针按债⑤同型做宿主单元模型适配；drag_pickup ⑥ / longpress B3 / music_capsule ⑥ 代码层定因后再分探针/产品。

---

## 七、修复后复跑与部署（2026-12-05 晚，用户 22:11 放行后续笔）

修复线 fix/web-batch7-reds-20261205 @ 9b55cb0b 收口（九件全处置：产品缺陷 2 件同根一修 + 级联一修——焦点保持整替站立守卫 + 行内写回保态；探针侧 7 件逐件先证产品无恙后改量法/期望，详见 fix_web_batch7_reds_20261205.md），本线合流复跑部署。

### 合流

`git merge --ff-only` 9b55cb0b（基点恰为部署尖 1afe1a48）——**快进零冲突**，deploy/web-merge-batch7-20261205 与生产分支 feat/web-splash-rust-page 双双快进至 9b55cb0b 并推送对账。

### tree 全量复跑（Moment-webrun-s2 @ 9b55cb0b）

- 开工水位：/data 2.7G（清已收口 SCROLLTRACE tree 克隆 +272M → 2.9G）；cargo 段后一度跌至 949M。
- **构建**：dist ready，主 wasm **4,227,467 B**（§8 预算 4,399,104、余量 171,637 B，未放宽）；新戳 **c4a4675910**（wasm md5 c4a46759107ef4ccdaeebc54ecfe8fa0、sw VERSION 同值构建内对账）。
- **cargo test --workspace**：15 套件 ok；moment-storage 29/30——炸弹测 bomb_package_imports_via_staging 在盘面 949M 时 StorageFull（与 119/120/121/SCROLLTRACE 同测同判）。处置：清已收口 122 线 Moment-108 的 rust/target（3.3G、构建缓存可再生、逐项列账）→ 盘面 4.2G 后**单跑该测 PASS（15.95s）**，环境因再实证，cargo 硬门实效全绿（合计 325+ 过）。
- **verify_rustweb 全量**：**ALL PASS（242 ✓ / 0 ✗）**，含修复线 §79 新锁与 §81 改判锚。
- **run_all 一次**：SOME SUITES FAILED，具名 FAIL 33 件，分账：
  1. **基线维持 30 件**：与 §三层 2 名单逐件同名同集（smoke-rustweb-export、probe_batch3、probe_list_cards、probe_slash_anchor、probe_root_dim、probe_lightbox_page、probe_menu_attach、probe_page_transitions、probe_weather、probe_backup_fresh、probe_delete_undo、probe_undo_toast_safearea、probe_launch_readability、probe_splash_replica、probe_empty_states、probe_shortcuts、probe_tap_targets、probe_a11y、probe_img_reserve、probe_img_firstframe、probe_sw_update、probe_b_group、probe_click_dead、probe_diag_ui、probe_music_cover、probe_pin_guide、probe_idb_split、probe_icon_unify、probe_itc_fill、probe_svg_blob）。
  2. **九件新红全数转绿**：probe_run_host / smoke-rustweb-highlight / smoke-rustweb-w3 / probe_drag_pickup / probe_lift_surface / probe_twocol_flow_span / probe_longpress_feel / probe_music_capsule 八件整套 PASS；probe_bridge_input 内 B-8 两组 PASS（套件余红仅 B-12 + D-1，见 3/4）。
  3. **probe_bridge_input 余红 2**：B-12 按既定性维持红不计引入（§六独立立项）；D-1 本趟 run_all 与单跑两跑皆红，按停线规则核形态关联性——修复线已以 pristine 基线 dist + pristine 探针二分实证同签名复现（既有探针时序脆弱、与本批改动无关），判**非引入**、flake 登记续挂（候空闲时段时序加固项）。
  4. **翻红 2 件环境漂移实证**：probe_card_menu、probe_undo_granularity（批六基线红成员、S5 趟曾转 PASS、本趟复红）。本线以 **pristine S5 dist（daf4a041、戳 bc563501de、与 S5 构建 md5 逐值同）同机二分复跑：两探针同签名复红**（card_menu 长按拾起 no panel、undo_granularity 爆发文本落空 ""）——同码数小时前 PASS、现确定性 FAIL，与修复线改动无关，定性为当前 tree 探针环境漂移（与 D-1 同族），**不计引入**；两件仍归基线红集（批六基线口径），其在 S5 的 PASS 为漂移中的绿窗。登记：tree 探针环境漂移面（长按/爆发输入类探针）候主线统一处置（与 §三 SCROLLTRACE 报告所记 /data/tmp 残留叠加问题同账）。
  5. **probe_editor_bg_seam**：本趟整套 **PASS**（非 S5 的判词伪影形态），接缝修法在全量内实证。
- **引入红 = 0**，判可部署。

### 部署

- 产物 = tree 全量验过的同一 dist：tgz 拉回本机 md5 双侧逐值一致（5c659099ac4c9a3e6c1f7ba5ef3e2916，2,697,400 B）；归档 **c4a4675910** 在案（Moment-scrolltrace/releases/，28 文件、wasm md5 与 sw VERSION 双值同上）。
- staging 注入线上 `__APP_CONFIG__` 块（**127 B**、与历批逐值同长、同锚点 MN-APP-CONFIG:INJECT；注入后恰一处、块紧贴锚点前），以仓内单源 deploy_api.py（md5 4e941258、blake3 临时 venv）直传 canopies-moment production：deployment **09555784.canopies-moment.pages.dev**（28 文件、7,110,752 B；8 增量上传 / 20 已在位）；staging 用后销毁。
- 对账：verify_live 主域 canopies-moment.pages.dev **LIVE == ARCHIVE**（sw VERSION 'c4a4675910' 与 wasm md5 c4a46759107ef4… 双逐值）。
- 生产分支 feat/web-splash-rust-page 与部署同尖（9b55cb0b）。

### 线上复验（终戳 c4a4675910，生产字节镜像）

生产 27 件可取文件全量镜像回 tree（逐文件 md5 与 staging 全同；_headers 为 Pages 配置件不对外服务、部署时已随表单字段提交），以该镜像为 dist 跑四件关键探针全过：

| 项 | 证据 | 结论 |
|---|---|---|
| 接缝 §74（probe_editor_bg_seam） | 「根单源底色：html/body 同值 rgb(218, 227, 240) + #editor-root 透明 rgba(0,0,0,0)」✓、PROBE PASS | ✓ 在线生效（§五判读 5 的探针面结案，真机过滚终判仍归用户） |
| 字数新口径（smoke-rustweb-highlight） | META 实读 118 字、word count matches all-text-blocks formula (118) ✓、斜杠高亮成 mark ✓ | ✓ |
| 游程核心（probe_run_host） | exit 0 全过（含 §8 改判锚 rh-li2@4） | ✓ |
| 粘贴路（smoke-rustweb-w3） | exit 0 全过（paste html lands / paste text lines split） | ✓ |

### 清理账

- tree：本线自产 Moment-bisect 误拷克隆（cp 带 target 曾致 /data 一度 100%、发现即删、回 3.2G）、镜像目录与临时 tgz/b64 留 /tmp 与 b7_mirror（可再生）；Moment-108 rust/target 清理见上（122 已收口线、构建缓存）。
- 本机：staging、dist tgz、镜像 tgz、blake3 venv 均 /tmp 临时件，部署后销毁 staging。

### 数据四维（本续笔）

- 实时性：部署字节即全量验过字节（tgz md5 链逐值一致），verify_live 双值即时收敛；线上复验以生产镜像字节实跑即时实证。
- 准确性：引入红判读全部以二分实证为据（pristine dist 同签名复红才判环境漂移；炸弹测清盘单跑 PASS 才判环境因），未以「与改动无关」推断充数。
- 完整性：批七全量入版（S1–S4 + 字数新口径 + 接缝根治 + SCROLLTRACE 埋点 + 九红修复）；归档 28 文件与线上逐值同；红集 33 件全数有归属（基线 30 + B-12 立项 + D-1 flake 登记 + 翻红 2 件环境漂移实证），无无主红。
- 可靠性：引入红须 0 为纲——两件翻红未凭口径放行、逐件 pristine 二分定界后才部署；生产分支指针与部署同尖。

## 五、装机判读（用户真机终判面）

1. **跨行跨空行真手指选区**：编辑页长按拖动手柄跨段、跨空行选区——选区应连续原生（手柄为系统手柄），复制粘贴后段间为单换行。
2. **触摸手柄 + 系统菜单**：触摸选区后系统编辑菜单（拷贝/粘贴）可用；触摸覆打选区走 beforeinput 守卫臂、落模型正确。
3. **#标签胶囊涂装**：正文直打 `#标签 ` 成形为胶囊（与卡面同款），删 # 后溶解；==高亮== 同遍成形。
4. **字数新口径**：全待办篇（如《装修踩坑清单》）标题胶囊字数 = 待办文本总长、非 0。
5. **接缝**（接缝线判读面）：编辑页滚到底继续上拉，正文下方无同色界面线。注：本批停线未部署，接缝修法随本批滞留（探针新口径已在 dist 实证 PASS、见 §三层 3），候修复后重批一并上线、再行此判读。

## 六、遗留立项（批后独立项，候主线派线）

1. **B-12 跨段纵向移动口径**：probe_bridge_input B-12（方向键跨块目标列不变量）。定性（S2/S4 两度复核）：与 xsel 退役无涉——游程宿主内纵向移动已归浏览器原生（同宿主内原生 caret 移动），跨宿主（游程↔断游程/原子岛）纵向移动无桥内编排、目标列会话（旧 crossBlockArrow/arrowGoalX）随逐块宿主时代退役后未在新架构立项。建议修法：先以真机/探针实证跨宿主纵向移动的实际落点形态，再定「宿主边界处方向键编排」是否立项——不预设恢复旧编排。
2. **D-1 斜杠触发抑制**：probe_bridge_input D-1（斜杠菜单触发抑制口径）。定性：与选区机制无涉，属输入管线 processInput 的令牌检测/抑制面（URL 抑制、查询长度抑制同族），S1–S4 未触该面、红为存量口径差。建议修法：单独通读 processInput 抑制全集与原版口径对账后定修法，不与选区线混批。

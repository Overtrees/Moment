# Moment Rust Web 回归测试矩阵

适用面【分治 · Web】（Web 专属）：Web 回归矩阵与场景口径；唯一例外为三节「桥景清单与调用法」（原生测试面调用法，分层口径真源在 `DEVELOPMENT.md` 三章、iOS 测试与出包质量门见 [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) 第四章）。

> 文档索引：[DOCS.md](docs/DOCS.md)

**本文目录**

- [〇、运行口径](#〇运行口径)
- [一、回归矩阵](#一回归矩阵)
- [二、脚本索引](#二脚本索引)
- [三、探针与桥景纪律](#三探针与桥景纪律)


## 〇、运行口径

日常入口：`bash tests/run_scenarios.sh <名称…>`。点切片名（如 `md-bistate`）、单套件名（如
`probe_md_bistate` / `probe_md_todo_toggle`），或 `--from-diff` 按改动文件自动选（`--base`
默认 `origin/main`；`--dry-run` 只打印不跑）。`--live` 打线上，
`--build` 先生产构建，`--list` 列切片与场景。套件与路径映射以脚本为
真源，对照见下方「场景分流」。选测原则见 `DEVELOPMENT.md` 三章。

全套入口：`bash tests/run_all_tests.sh`（本地构建+起服务+全套冒烟+专用探针；
`bash tests/run_all_tests.sh --live` 对线上地址跑全套冒烟与探针）。
仅跨层大改（壳、SW、默认存储、编辑器架构）或明确要求时使用。
iOS 测试与出包质量门见 [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) 第四章。
任一 ✗ 或脚本异常 → 总结为 SOME SUITES FAILED 并以非零码退出。

执行机位以 `DEVELOPMENT.md` 三与 `docs/WORKFLOW.md` 2.1/2.2 为准；矩阵中「box」指已退役旧云机，历史登记不回改。

验证合并跑口径（全量不按需求逐个跑、`main` 单树组版合并跑
三门）真源在 `DEVELOPMENT.md` 三章；探针起手纪律与
桥景测试面见第三节。

分级与覆盖账（deploy 档支数、FFI 契约项数、行为锁
批次账）以 `tests/l1_manifest.json` 与当期报告为准
（账见 `docs/reports/v0.9.md` 对应节），本文不另记
计数账；CI 门禁合并去重口径（同一判据 CI 只跑一处、
本地单跑仍全跑）由 `scripts/verify_gate_hygiene.py` 守。

静态一致性检查（不起浏览器）：`bash scripts/verify_rustweb.sh`
——各节守什么以脚本内节题为准（语言包、样式拼接序、
dist 与版本戳、体积预算、退役残留、呈现静态锁等），
本文不复述节内容；任一失败以非零码退出。

### 场景分流（日常入口，2026-12-06）

一次可传
多个名称，脚本会去重。新功能先补或扩对应探针再跑它。`--from-diff`
是起点，知道更窄就显式点名；映射到宽内核或跨层文件时脚本会提示。
`smoke-rustweb-gaps` 只留在全套入口。

联动消费方（常见，路径细则以脚本 `PATH_RULES` 为准）：

- 改 `md.rs` / 双态呈现：除编辑双态外，带上列表摘要、导出、Wiki
  与标签派生（`--from-diff` 会自动带）。
- 改存储 / IDB：带上置顶指南、种子与编辑页重开持久。
- 改测试文件本身：只跑该套。
- 只改文档 / 本入口脚本：不跑浏览器，改跑 `verify_docs.sh`。
- 跨层（壳、SW、默认存储、编辑器架构）：不要只跑紧默认，考虑对应
  整面场景或全套 `run_all`。

切片（日常默认粒度，套件名单以 `bash tests/run_scenarios.sh --list` 为准）：

- 编辑：`md-bistate`、`slash`、`wiki`、`highlight`、`blocks`、
  `editor-input`、`twocol`
- 标题 / 拖拽：`title`、`drag`
- 列表：`list`、`card-menu`、`multiselect`、`swipe`
- 存储：`idb`、`pin`、`seed`（含 `cargo test -p moment-web seed_`）、
  `backup`
- 壳：`splash`、`sw`、`chrome`
- 媒体：`weather`、`music`、`image`、`attach`
- 设置：`i18n`、`settings-page`、`a11y`、`visual`；桥接：`bridge`
  （整面仅此两套，可直接当切片用）

下面八个场景是整面上限分组，只在该面大面积改过时用。

| 场景 | 消费面（改到这些就跑） | 套件（真源 `tests/run_scenarios.sh`） |
|---|---|---|
| `editor` | 编辑器、`md.rs`、斜杠与 MD 双态套用、正文高亮/块渲染、Wiki | `smoke-rustweb-w2` / `w3` / `highlight` / `blocks` / `wiki`；`probe_md_bistate`、`run_host`、`slash_anchor`、`canvas_focus`、`undo_granularity`、`shortcuts`、`twocol_flow_span` |
| `title-drag` | 标题坞、块拖拽与拾起 | `smoke-rustweb-tails`；`probe_title_geom`、`title_dock`、`drag_sort` / `pickup` / `handle` |
| `list-cards` | 列表、卡片菜单、多选、滑动删除/置顶 | `smoke-rustweb-list` / `tails`；`probe_list_cards`、`card_menu`、`selected_highlight`、`multiselect`、`ms_check_left`、`longpress_feel`、`gestures`、`swipe_mouse`、`occupied_readonly`、`b_group`、`batch3`、`delete_undo` |
| `persist` | `persist`、种子、IDB、置顶指南、导入导出/备份 | `smoke-rustweb-export`；`probe_idb_split`、`pin_guide`、`storage_mode`、`demo_backfill_import`、`seed_placeholder`、`backup_fresh`、`recycle_bin`、`load_stock`、`state_resilience`；另跑 `cargo test -p moment-web seed_` |
| `shell` | 开屏、SW、救援层、页面转场、根色、安全区 | `probe_sw_update`、`rescue`、`page_transitions`、`empty_states`、`banner_radius`、`editor_bg_seam` |
| `media` | 天气、音乐卡、图片页、附件 | `probe_music_cover` / `music_capsule`、`img_reserve`、`lightbox_page`、`attachment_open`、`menu_attach`、`svg_blob` |
| `bridge` | 原生桥输入管线 | `probe_bridge_input`、`probe_bridge_kill` |
| `settings` | 设置/备份页、语言包、诊断页、视觉壳与无障碍 | `smoke-rustweb-settings` / `i18n`；`probe_diag_ui`、`a11y`、`tap_targets`、`click_dead` |


### 套马与产品分诊（案例库）

线上 / `--live` 红项的分诊流程（记戳记、同机复现、
对照定案、处置去向）真源在 `docs/WORKFLOW.md`
8.13；本节只留常见套马类案例库：

- **UI 类名漂移**：设置语言行 `.set-row` → `.list-item`；
  诊断页旧「复制全部 / 刷新 / 清空」→ 现行日志卡 +「导出」。
- **双态下 Enter 会拆段**：构造多行代码/列表应用
  `Shift+Enter` 软换行同进一段再提交，或按双态断言改期望。
- **游程宿主下 `activeElement` 无 `data-bid`**：跨块方向键
  断言改读选区 / 块 `bid`，勿读焦点节点属性。
- **导出 MIME**：无类型 Blob 经 fetch 后可能报
  `text/plain`；嗅探须覆盖空类型、`octet-stream` 与
  `text/plain`，否则 HTML 内嵌图会写成
  `data:text/plain;base64`。
- **改断言必注血统**：在探针旁注释写清「产品未变 /
  何口径 / 何提交」，避免下一轮再当回归。

## 一、回归矩阵

| 页面 / 模块 | 覆盖点 | 脚本 |
|---|---|---|
| 核心库（core/storage） | 备份 ZIP 双向互通、导入全量替换、FTS 搜索、HTML 桥、MathML 公式渲染；测试体系 T-1+T-3（2026-11-25 落地）：默认门禁 = 程序化原生夹具（core/tests/native_fixture.rs 全块类型往返 + 迁移通道不动点；storage/tests/native_pipeline.rs 全链 + 再导入替换语义）+ 仓库内脱敏样本迁移语料（core/tests/fixtures/sample_*.json，roundtrip.rs 迁移等价口径，来源与脱敏口径见 §三「迁移语料夹具」）；仓库外验收样本（moment-zip-acceptance/，MOMENT_ZIP_ACCEPTANCE_DIR 可覆盖）降为可选外检 T-2，缺失跳过不判红 | `cargo test`（全量） |
| 列表页 | 日期分组（置顶/今天/昨天/7天/30天/月/年）、卡面标签胶囊（呈现剥 #，扫描值仍带 #）、图片卡封面、子组折叠（展开 N 条=总数）、滑动置顶/删除 | smoke-rustweb-list |
| 列表页（数据闭环） | 播种、导入仓内构造夹具 `tests/fixtures/web-smoke.zip`（确认弹窗；`make_web_smoke_fixture.py` 生成；封面样例/检索样例）、详情图 naturalWidth=64、搜索「鹭江」收窄、刷新持久、导出 ZIP 4 条目 | smoke-rustweb-w2 / w3 / blocks（W1 数据闭环面，线 BU2 移除 smoke-rustweb 后由三者同覆盖） |
| 编辑器（基础） | 输入、回车分块、斜杠命令面板（项数以 `slash_spec` 为准）、转待办、圆形勾选、返回/重开/刷新三段持久 | smoke-rustweb-w2 |
| 编辑器（进阶） | 加粗快捷键、富文本/多行粘贴、列表转换/空项退出、代码块回车不分块、删块+持久（§6 导入仓内 `web-smoke.zip` 封面样例，不再缺真包跳过） | smoke-rustweb-w3 |
| 编辑器（高亮实时） | 手打 ==重点== 闭合瞬间包 mark、斜杠高亮空选区占位键入、有选区包 mark、Diag 记录、刷新后 mark 持久且不露 == | smoke-rustweb-highlight |
| 全块渲染（格式层） | 全块备忘导入：h1/h2/h3 字号 28/23/20、todo 完成态、callout 三类标题、代码块 pre、列表 5 项合并渲染、图集图片、音乐/链接卡；md 源段落点开编辑、失焦回预览 | smoke-rustweb-blocks |
| 编辑器（菜单） | 面板宽 246/条目齐全/双栏行窄屏隐藏、撤销/重做、背景色底表设置/移除、导出面板 MD 下载、添加附件 | probe_web_undo_blocks + probe_menu_attach + smoke-rustweb-export（线 BU2 移除 editor2 后分面承接） |
| 设置/备份页 | 通用/扩展/数据/权限/其他五组结构、文字大小三档（root rem 全应用缩放）+持久、备份 hero/确认弹窗、Drive 未连接如实报待定、诊断页深色日志 UI | smoke-rustweb-settings |
| 国际化 | 语言包按需下载恰好一次、全 UI 切换（含斜杠面板）、刷新持久、切回中文 | smoke-rustweb-i18n |
| 启动页 / 深色 / 图片页 | 原始 HTML 无开屏脸（开屏 = Dioxus 页面）、挂载后出现并于就绪∧动效后移除、深色卡片令牌、图片页开/关 | verify §51/§24 + probe_lightbox_page（线 BU2 移除 misc 后静态锁承接） |
| 视觉度量 | 头像/搜索触发/标题胶囊随 chrome 令牌、分组头随字号/粗体令牌、行圆角随 --radius-32、设置顶距 = safe+规格基数+fab 令牌、fab 随 --chrome-fab、标题字号随 --font-14、正文随 --md-font-body/--md-line-height、附件块全幅/图片块左右缩进 ml 0、斜杠面板宽随规格公式 min(上限,vw-边距)/行达 min-height 规格、待办勾选圈圆径=槽/2 圆形（夹具原生 todo + 斜杠 MD 预览）、背景底表随 bottom 规格悬浮；导入仓内 `web-smoke.zip` | verify §63/§76/§38（线 BU2 移除 visual 后静态锁承接） |
| 根治尾巴（卡片/背景/预览/标题） | 音乐卡状态机（loading 骨架封面+三行骨架线、或 hydrate 后 ready/error、不再渲染附件文件行）、编辑器背景延伸 html/body 且 body::before 顶部渐隐认页面色（--mn-root-bg 相对色 alpha 0.82→0.6→0、滚动 0→150 不变、序位低于开屏不压 PWA 开屏）、列表预览剥 md 源码（文首 md 备份剥净 + allblocks 夹具与原版 join+strip 口径一致）、标题聚焦编辑/失焦截断 10 字+…/清空变无标题 | smoke-rustweb-tails |

| Wiki 链接与反向链接 | 别名/不存在目标成锚点、代码围栏与行内代码内不成链、点链跳转（编辑器重挂）、反向链接区块与回跳、点不存在链新建同名备忘 | smoke-rustweb-wiki |
| 差距清单修复批次 | 文案、md 结构预览、链接卡锚点、删空范围、空占位、深链、粘贴成卡/图片、斜杠拼音+最近、SW、双栏独立滚动 | smoke-rustweb-gaps |
| 标题胶囊几何（专用探针） | 组字按含组字串的实时全文定宽（非溢出整串在流内 sl=0、溢出固定 184 + scroll-padding 16）、latch 按实时长度判定、caret 边距规则同步只写 scrollLeft、foreign=0、编辑态留白对称 | probe_title_geom |
| 块拖拽排序（专用探针） | 桌面栏内/跨栏拖动落点与落位帧差、撤销重做、双栏锚保持、落盘重开；触屏文本块与原子块长按起拖 | probe_drag_sort |
| 长按拾起（专用探针） | 跟指误差、FLIP 让位链与过渡令牌、取消清零、桌面三态、边缘静止自动滚动、拾起定形（视觉面驱动：代表块 scale 按面边长、框半径 = 面半径 + 4、抓握点不漂移） | probe_drag_pickup |
| 拾起视觉面矩阵（专用探针） | 全块型逐类：拾起框↔视觉面四边间隙 = 4px（两两差 ≤1px）、框半径 = 面半径 + 4 同心（四角双轴 ≤1px）、偏心抓握面内比例不漂移、跟指（面中心）误差 ≤2px；占位文案状态感知（非编辑态长按菜单引导/编辑态「点击添加图片」：图文卡/图片块/画廊空态）；视频块因无头媒体控件吞按压临时摘 controls 量测（环境限制，几何同路） | verify §93（线 BU2 移除后静态锁承接） |
| 无拖柄回归（专用探针） | 触屏聚焦不出手柄、占位符全文可读；桌面悬停手柄右缘不压字形 | probe_drag_handle |
| 桥输入管线（专用探针，批 1） | 组字结束重放（斜杠/智能前缀不依赖补发 input）、beforeinput 三指撤销/重做、全局撤销兜底与标题 input 不劫持、跨段选区粘贴按行落块、音乐胶囊粘贴分流+错位回收、原子块点击插段区分档（卡片右 15%/附件 28px）、方向键目标列保持、行内包裹空白外置、斜杠 URL token 与 30 字抑制 | probe_bridge_input |
| 撤销粒度（专用探针，批 4 B-4） | 打字爆发 A/B 与块内退格爆发 C 各成一个撤销步（Ctrl+Z 逐步回退、Ctrl+Y 逐步重做，持久副本与界面一致）；打字后 ≤300ms 标题坞字数刷新（不等 20s 同步）且 Diag 现 input sync applied 节流行（轮询等落盘）；inputSync 落模型后打字块 DOM 节点身份与光标偏移不变（非受控渲染坐实）；打字后立即离页靠关闭路径全量 sync 兜底、重开文本完整 | probe_undo_granularity |
| 头像形态（专用探针，批 6 E-8(b)） | 头像控件为 BUTTON 且 aria-label「更换笔记头像」；点击经 eval 唤起 #file-avatar 的 filechooser 被打开；经 chooser 选图后头像 img 出现（pick_avatar 全链）。Chromium 口径证点击链；Safari 瞬时激活终判在真机/WebKit，不过则回退 label + aria-label 等价收口 | verify §71（线 BU2 移除后静态锁承接） |
| 无障碍余项（专用探针，批 12 P-U7） | 玻璃控件统一 :focus-visible 环（--glass-focus-ring 3px，分段钮/页头钮/菜单钮/备份钮/色点/导出/左滑/展开/待办/空状态/撤销）；全页无名交互元素清零（设置系四处返回钮补 editor.back_aria，含 PageHead） | probe_a11y |
| 点击域量测（专用探针，批 12 P-U5，回归资产） | 14 个页面/浮层状态全量枚举可点元素命中盒（原生交互元素 + 非嵌套 cursor:pointer，::after 外扩并集计），任一维 <40px 判红；例外逐项登记理由（展开钮由整行承接、标题输入由胶囊容器 125x66 承接）。基线：全应用仅 seg-btn 32px 高不达标，已 ::after 外扩至 44（视觉不变） | probe_tap_targets |
| 桌面快捷键（专用探针，批 12 P-U6） | 冲突表先行（编辑器键位内闭环整体避让、修饰键与输入聚焦由 JS 守卫排除）：/ 聚焦搜索、n 新建、j/k 行焦点移行、Esc 关搜索/子页返回；逐键 Diag 留痕；速览页页脚说明行 | probe_shortcuts |
| 手势可发现性（专用探针，批 12 P-U1） | 种子「使用指南」备忘（今天组首位，五节演示左滑/长按/斜杠/双栏/搜索备份，含可试手势待办行）；编辑器首次一次性提示（localStorage moment_hint_editor_v1，点知道落标记永不再显）；设置页使用指南第四组手势块（GESTURE_ROWS 单源 7 行 + 桌面快捷键并入正文，孤儿手势预览页 2026-12-30 退役、扩展主页记录与诊断直达 DiagView） | probe_gestures |
| 三态空状态（专用探针，批 12 P-U2） | 空库（图标+标题+新建按钮，点击走 create_memo 同路开编辑器）/ 搜索零结果（标题含查询词 + 清除搜索）/ 加载失败（memos_json 解析失败：重试 + 诊断引导、列表与新建卡不渲染、种子不冒充数据）；呈现时 Diag 记「empty state shown: <kind>」（种类变化去重） | probe_empty_states |
| 删除撤销（专用探针，批 12 U3） | 左滑删除 = 软删（deletedAt 标记落盘）+ 8 秒撤销窗口：行消失 + 撤销 toast + Diag 软删行；点撤销恢复；窗口过期到期真删（重载仍不存在）；窗口内重载再水化（行仍隐藏、toast 恢复、可撤销）。消费面排除待删项：列表/搜索/深链/Wiki/备份导出与计数 | probe_delete_undo |
| 底部浮动条进场安全区（专用探针） | 撤销 toast（真实触摸删除流）+ 外壳两条（#mn-swupd/#mn-rescue-bar 合成挂载）在 inset 34/0 两档下，WAAPI 定格进场十帧逐帧量底边间隙：全帧 ≥ inset−0.5、可见帧（opacity≥0.3）≥ inset+8；env=34 档落定帧安全带内 toast 本体差分像素为零；落定间隙 == inset+16。守的回归：进场 translateY 行程（12px）不得再超出静止底距的恒定保证间隙 16px——24px 旧值必红（env=0 出屏 −6.4px） | verify §13(v)/§29（线 BU2 移除后静态锁承接） |
| 底部槽位让位（专用探针） | 只读/会话横幅与手势提示条/toast/更新条/救援条同槽（inset 34）：横幅独处变量未设、间隙 == inset+16；任一占用者在场时外壳协调器写双 lift（提示条让 toast/更新条/救援条、横幅让全栈）、各条两两间隙 8px 零重叠、更新条外环带警告橙像素为零；占用者移除后变量清零回落。负对照：横幅 bottom 内联压回旧公式须重叠转红 + 环带橙像素复现。守的回归：五占用者同槽零协调不得复活——横幅边框从上层条背后露顶成黄框（2026-12-01）、手势提示条深底从横幅后露黑块（2026-12-08 真机实报） | verify §47（线 BU2 移除后静态锁承接） |
| 编辑页滚动背景（专用探针，WebKit） | 单位本体（.detail 整页高须 100vh、禁 dvh）由 verify_rustweb §74 静态锁守（box CSSOM 不完整暴露样式表、运行时实读不成立）；探针锁行为面：短篇 .detail 撑满视口、#editor-root 盒覆盖文档全高、html/body 底色同值且 #editor-root 计算背景透明（背景单源，2026-12-05 fix_web_bg_root_single：#editor-root 自有整屏背景退役、整屏背景收敛根单点 paint；过滚接缝终判 H-A2 同值绘制界面——元素层底边恰在文档底、过滚入视口与画布填充成线，静态锁续入 §74 ④⑤⑥）；Diag ROOTSET 含 det=/doc= 量测字段；长篇滚动序列每站截图背景行无台阶、编辑器盒全程覆盖视口；合成存储横幅在场时三面静止锚（底边与 visualViewport 下缘间隙=env+16）且静止几何三面逐值等值（滚动段横幅行为归 verify §47 槽位让位锁覆盖，box vv 模拟漂移不可比）。守的回归：编辑页整页高不得再由动态视口单位定尺——dvh 随 Safari 工具栏于手势中变化致整页高/文档高同拍变化、背景层手势中重绘成横向接缝（2026-12-04 真机实报，同横幅诸页无恙唯编辑页） | probe_editor_bg_seam |
| 存储模式判定（专用探针） | 健康冷启无横幅 + load source=sqlite（正对照）；OPFS 默认池目录名预置同名文件注入 install 非 handle 步失败 → 经全新 Worker 重探（strike 行）后定案 session 横幅（非无痕文案）+ 定案行 attempts=4 + marker 落 IDB kv + 数据面 IDB 列表渲染；撤除失败面冷启 recovered 再迁移、横幅消失、marker 清（粘滞负对照）；见 strike 行即撤除失败面 → 重探恢复、无横幅无定案行（瞬时吸收，旧一票定案形态必红）；同上下文第二页 occupied 阻断且绝不回退化、关第一页后自动接管。守的回归：Unavailable 首次失败一票定案不得复活——正常模式一次瞬时抖动即整会话降级（2026-12-01 真机实报） | probe_storage_mode |
| 外壳文案可读性（专用探针） | 外壳单文件伺服（应用永不挂载 = 慢加载长驻态）、浅/深两模式像素采样（DSF 3、元素内前景核/背景簇中值算 WCAG 对比度）：救援面板快照标题 ≥4.5、救援条/更新条正文与面板主文案 ≥4.5；救援条走 12s 看门狗自然出条、面板 ?rescue=1 直达、更新条生产同构挂载。守的回归：外壳次级灰字面量不得再跌回 AA 线下（2026-12-01 审计：旧灰压启动底 2.52:1）；静态侧 verify_rustweb §48（启动文案/spinner 两项 2026-12-01 随恐龙启动页退役消解、L1/L2/L5 断言同批退役） | verify §48/§49（线 BU2 移除后静态锁承接） |
| 开屏页化（专用探针） | 真 dist 伺服（每场景独立 origin）：渐变端点/logo 中心像素 vs 原生矢量 JSON 停点按根 CSS 渐变语义独立复算（±3/通道）、标语填充与对比度量测、呼吸峰值（宽比 1.035 窗 + 标语纵移 -23.004·s）、就绪门 + 动效结束点退出（动效结束 ∧ boot_ready、无独立驻留计时器；早/晚就绪两场以存储 Worker 资产伺服延迟控制 + SPLASH 相位 Diag 直接记行对账 show,data,timeline,exit,takeover,end）、减动效即时退出、?rescue=1 跳过开屏（phase skip + 救援面板压顶）、WASM 引导失败 12s 看门狗救援条压背板、安全区覆盖（CDP 注入 inset 47/34 下画布盒过扫几何 + 三时点四边边带像素守）、视口矩阵 9 档（几何占比 vs 规格推导：中心 ±1.5%、尺寸 ±2%、宽高比 1±0.02、截图留档 docs/reports/splash-replica-shots/）、根结构收敛 S12（开屏期 theme-color 缺席 + 根内联渐变在位 + body 透明；退出后 meta 创建 = 根值、渐变撤、300ms 复采样不散开；配色翻转重收敛；宽视口 resize fg 重收敛）。逐帧侧 probe_splash_frames：真 dist rAF 逐帧 F-F 收敛审计（convT ≈ Diag exitT ±2 帧、收敛前 theme 恒缺席/渐变恒在位、收敛后恒撤不散开、画布几何覆盖）。负对照：现行生产 dist（外壳形态）在两探针下必红。守的回归：开屏规格常量漂移、动效/就绪门语义退化、覆盖几何回恰覆、多端构图变形、theme 静态面回潮；静态侧 verify_rustweb §51（生成溯源 moment-gen-index --check） | verify §51/§53/§86 + probe_splash_frames（线 BU2 移除 replica 后静态锁承接） |
| 应用内次级文字 AA（专用探针） | 生产四样式表原文级联（tokens→base→editor→panels）+ 真实类名 harness、浅/深两模式像素采样：根底裸面（诊断注/脚注/空态/手势说明）、玻璃卡与白卡次级文字 ≥4.5；恒深底错误面板 .eb-panel 内 meta/stack ≥4.5（双模式）；opacity 稀释退役面（设置页脚/斜杠区块标题）实效 ≥4.5。负对照：:root 压回旧值 #68686d 须采样 <4.5 且降幅 ≥0.3、面板作用域压回须 <4.5、清除后复绿。守的回归：底色加深后次级文字不得再蚀回 AA 线下（2026-12-01 实证 #68686d 压现行根底仅 4.28:1）；静态侧 verify_rustweb §49。P 组（占位符色 AA，fix_web_placeholder_aa 续）：令牌正文形态占位面（图文卡占位/卡面空文案/行空文案/编辑行占位/画廊空态文案/编辑器空态引导）双模式 ≥4.5；真输入 ::placeholder（搜索/sheet 编辑器）采样 ≥4.5 且 computed 色 == 令牌值（作者规则收敛、非 UA 默认）；strong 字形（导出 chevron）≥3.0。负对照：:root 压回旧占位值须采样 <4.5 且降幅 ≥0.3、::placeholder computed 随令牌变、清除后复绿。守的回归：占位符色不得回退系统复刻浅灰（旧值压根底仅 1.30:1）、不得再被 opacity 稀释乘回线下、::placeholder 不得失去作者规则回落 UA 默认；静态侧 verify_rustweb §50 | verify §49/§50（线 BU2 移除后静态锁承接） |
| 桌面鼠标左滑（专用探针） | 桌面无触摸口径全程 page.mouse 真实序列：左滑后动作层保持开启（tx=-168、删除/置顶钮 pointer-events=auto）；点置顶生效（.pin-dot + Diag）且动作后收起、再滑再点取消置顶；左滑删除出软删 toast、撤销恢复；普通点按打开备忘；开启态普通点按只收起不打开。守的回归：文本卡 onclick 判序——手势尾随 click 须先于开启态收起分支被 moved 消费（鼠标路径无触摸的 click 抑制，判序反了动作层刚开即收、桌面左滑删除/置顶不可用）；触摸口径由 probe_delete_undo 的 CDP 触摸串守 | probe_swipe_mouse |
| 备份新鲜度（专用探针，批 12 P-U8） | 无成功导出史时设置行副文案 =「尚未导出过备份」；2 天前导出 → 副文案含上次备份时间 +「2 天前」且无警示；10 天前导出 + 期间有编辑 → 副文案追加警示段、备份页出现超期横幅、Diag 有 freshness stale shown 行。判定核 freshness_state 有单测（7 天边界/无编辑不警示） | probe_backup_fresh |
| 新建卡天气行（专用探针，批 12 W-3） | 无缓存时新建卡无天气行；种新鲜缓存（v6/30 分钟内）重载后天气块出现（温度 °、城市经 toCn 英转中、带状况），Diag 有 WEATHER cache hit 行；过期缓存 + 无注入 key 时整链优雅失败（天气行不出现、列表正常、Diag 记 no api key / locate failed）。数据源 = 和风天气，key 走部署注入（window.__APP_CONFIG__），原版仓库 key 同为空 | verify §40（线 BU2 移除后静态锁承接） |
| 流式双栏（专用探针，A-2 回退后） | 流式×宽屏与双栏一致不跨栏（用户 2026-11-24 裁定）：恰两物理栏、无分段容器，原跨栏六类块全部在栏内（宽==栏内容宽）；栏宽=(体内容宽−gap)/2；DOM 序（左++右）==文档序；切分==手算 canonical（规范估高、左 8/右 7）且重开逐块全等；模式往返独立成员==锚、回流式切分复原、流式不落锚/不改锚（layout 读回互比）；栏内/跨栏两向拖拽落盘序与重渲染一致、layout 保持一刀切；右栏末块下方空白落焦右栏末可编辑块；窄屏退化无栏单栏同序同宽；G-2 四断言（无 mode→独立、无 layout 沿 localStorage 默认） | probe_twocol_flow_span |
| 宽屏种子两列/分隔线（专用探针，云端实测缺陷） | 桌面宽屏打开种子混搭篇 demo_mix：流式双栏右栏以表格 mx9 起头（尾随空段不压栏顶）、两栏首个可见块顶对齐 ≤2px、可见跨度差 ≤110px（1440/1024 双档）；独立滚动首开落锚同分界；分隔线上下距 ≥12px，窄屏单栏同口径负对照。定因：规范估高旧表把 MD 面全估短段致分界假平衡、.md-preview 首末 margin 清零吃 hr 0.85em | probe_wide_seed_layout |
| 批 3 解析与卡片（专用探针，批 3） | C-28 引用式链接/原始 HTML 白名单面/缩进代码、C-21 Callout 未知类型标题、C-23 失焦 guards、C-27 公式错误态包裹、D-17 图库几何与空态双格（空态首格文案 = 非编辑态引导「长按编辑添加」）、C-11/C-12 link-card div 化与点击委托、C-14 图文卡占位盒/几何/选中轮廓（占位 = camera SVG 图标 + 非编辑态引导文案「长按打开菜单，点『编辑』添加图片」，2026-11-25 图标集统一后口径：emoji 前缀退役、断言改 SVG 在场 + 文案无 emoji）、C-15 混排占位、C-10 附件图 alt、C-03 标题级别、C-04 quote 结构、C-05 todo aria、MD-C10 围栏跨块合并 | probe_batch3 |
| 卡片块交互（专用探针，卡片交互专项） | 常驻悬浮钮与悬停「•••」钮移除（全页 .blk-del/.blk-more 零残留断言；菜单入口只剩长按+右键）、长按拾起弹浮层菜单（贴卡/原地松手留存/拖动收起/菜单删除落盘）、编辑态门禁（非编辑态点文本区不开表、点图片区仍进图片页；入态后点文本区开表、点图片区选图实换落盘；点卡外退出）、图库点格换单图保裸串形态、高卡拾起框↔格网间隙 = 4px、覆盖面菜单项构成（音乐有编辑/链接附件分隔线仅删除）、桌面右键全流程（开菜单/Esc 关/菜单编辑入态/点卡外退态/再开菜单删除落盘） | probe_card_menu |
| IDB 分条存储与导入原子性（专用探针，2026-11-25 合流补登记） | 分条形态（memos 店按篇 + kv 信封 backup_meta/memos_order）：编辑一篇保存写入量为单篇量级（Diag IDB save ok up/del/bytes、full=false）；存量旧全量键 memos_json 首启单事务拆条迁移（count 核对才删旧键、组装内容逐篇深相等、顺序保持、再启幂等）；save_all 三店单事务——导入中途杀页/注入失败后重启恒为导入前态或完整导入态、零混合态 | probe_idb_split |
| 图标集统一（静态锁，线 BU 退役探针后转静态） | UI 图标单一出处 icons.rs（命名规范 + 全集清单）：Web UI 源码（测试模块与注释除外）与五语言包 emoji 字面零残留、icons.rs SVG 单源在位；导出内容面（待办勾形、MD 附件前缀）为导出格式单列放行。盒尺寸等价为迁移期量测，使命完成随探针退役 | verify_rustweb §126 |
| 音乐输入胶囊接入（专用探针） | 音乐卡 input 态胶囊接入块级统一机制：胶囊在 .blk-wrap 内（data-wrapbid/data-wtype=musicCard）、文案新版（回车解析口径）；冷长按（光标不在胶囊内）拾起弹卡片菜单（编辑+删除）且 Diag 记 card menu open；长按拖动排序落盘（Diag drag pickup/drop）；光标在胶囊内长按不拾起不弹菜单（文本选择口径、与文本块一致）；菜单删除落盘 + Ctrl+Z 撤销回归且 status=input 保形；全选粘贴链接走 musicInput 解析链（胶囊卸载、URL 干净、终态 ready/error、Diag music input resolve、焦点落卡下方——下方非文本块时补空段并落其首）；ready 音乐卡菜单不被新分类误伤；换篇完整性（两篇互不串、落盘各只一份）。判据边界：-webkit-touch-callout 恢复规则为 WebKit 专有面、Chromium 量不到，以 styles 代码核查为准，iOS 呼出菜单行为留真机终判；box 出口网络不通时解析终态为 error 亦算链走通 | probe_music_capsule |
| 列表卡可达性与封面（专用探针，批 7） | D-21 三处卡片 role=group/tabIndex/aria-label 逐字与 Enter/Space 打开、展开按钮 Enter 不穿透打开；封面按 manifest type 判定（SVG/BMP 出图、PDF 恒空、字节迟到 400ms 经 5×300ms 重试补出）；W-4 超宽头部轴线（1440/1920/1280 头像与搜索缘对内容列缘差 ≤1px）；封面统一派生组（2026-11-24）：封面=文档序第一张自有图——纯 image 块出图（用户复现形）、混合序跳过非图附件取 gallery 首项、附件图片文件成卡、URL 形 image/gallery 封面、删首图顺位、拖拽换序跟随、无图纯文本卡，封面身份以图色像素判定；夹具日期相对生成（分组标签按 diff 分桶、同桶同类子列 >2 折叠只显首卡，固定日历日会随运行日漂移分桶） | probe_list_cards |
| 画布空白点按落焦（专用探针） | 空备忘点 body 盒内尾部空白多点位×两轮落首段且打字落字；有内容备忘点文末空白落文末块末尾（原子块结尾落物化尾随空段）；块间空隙不劫持到文末、点已有块仍落该块、body 盒外点按不落焦（原版同口径）；Diag 落 canvas focus 行；手势主路（pointerup 同步落焦）：CDP 触摸点按落焦且 Diag 恰 +1（合成 click 去重）、合成 PointerEvent 单独驱动落焦、CDP 触摸滚动 60px 不落焦；触摸落焦成功的手势另武装兼容回声抑制（canvasEcho）：紧随的 touchend 被取消、兼容 mousedown/mouseup/click 不生成，落下的焦点不被回声 mousedown 的默认动作 blur 掉（链尾全量 ⑤a 红项根治：trace 实证选区曾在兼容 mousedown 后 focusout 丢失） | probe_canvas_focus |
| 标题坞翻转定宽（专用探针） | 三档标题（短 6 字/14 字截断档/27 字）× 长正文上滚：坞翻 scrolled 后胶囊与头像同行（cy 差 ≤4px）、胶囊宽 ≤ 行态可用宽（坞宽 − 头像 − gap 8；gap 取翻转落定值——坞 transition:all 令翻转瞬间 computed gap 停在动画起点 6、曾致可用宽多算 2px、胶囊 191px 被换行，已由 avail_width 测量段摘 transition 读指定值根治）、Diag 记 ph=dockflip；回滚恢复大态（宽回滚前值 ±2、恢复堆叠）；空正文长标题不可滚、坞不翻、胶囊保持大态且 meta 可见；标题会话期程序滚动被 S7 抑制、失焦后无新滚动靠 blur 重播 ed_scroll 自行翻入行态且 scrollY 不被改动 | probe_title_dock |
| 斜杠锚定与键盘删块（专用探针） | 面板贴调用光标（下置间距 10、动态限高不溢出视口底、底部翻转带）、窗滚与独立双栏栏内滚动跟随重锚、链接表单在选区离开调用块时锚点保持；键盘删块不变量：选中卡 Backspace/Delete 不删、非空块块首退格邻卡至多选中、空段退格删空段+选中卡、音乐胶囊段首退格只移焦点不删、选区作用域分两面：拖选归浏览器原生、作用域为焦点游程（D-3/W 口径，原子块隔开的段落互不跨越，K5a 跨卡拖选钳于本段）；Ctrl+A 全选全篇（fix_web_select_all_doc + 线 M 混合块，用户 2026-12-22 点名双列全选只覆盖左栏、混合块篇只选局部，Range 架首/末文档单元外侧、与栏界/游程界/块形态无关，表格/公式/列表/分隔预览、代码、原子逐块入选，K5b 三游程 Ctrl+A 清全篇文本、原子存活）；K5c–K5f 守全选删除/覆打并成一段、首/尾原子（首图、尾图+尾随段重物化、首尾图、尾视频）原位保留；双列全选覆盖两栏+混合块逐块覆盖/复制完整/删除原子存活+源码态渐进（首按限本块、再按全篇）+预览面起手由 probe_select_all_doc 守；文本合并与 MD 源段合并基线不变 | probe_slash_anchor |
| 键盘避让与几何落定补推（专用探针） | 覆盖式键盘（假 vv 缩高、innerHeight 不变）真点按：点尾行/文末行键盘升起后光标行底距 vv 底 ≥12、续打与回车建行跟随、可见时不抢滚、键盘收起清 --mn-kb-h、面面板贴 vv 带内且 Esc 关闭、横屏同口径；几何落定（fix_web_geom_settle_reveal）：键盘在位时上方真 img 异步定高后 geom-settle 补推恢复 gap≥12 且 Diag 落 geom-settle 决策行，手动滚走（滚轮手势+上滚）后长高不强拉回（skip reason=user-scrolled 行）、续打恢复跟随；MN_NEG_GEOM=1 摘 geom-settle 触发调用复红（gap<0）作负对照；dist 模式真应用同序列 + 上方段长高补推。守的回归：vv 带判界单源、--mn-kb-h 底距、内容几何变化后补推触发面、手势手动守卫、滚动量向外取整恒达 12 边距 | probe_keyboard_caret_visibility |
| 斜杠非卡片全链（专用探针，任务19 2026-12-09） | core slash_spec group0 全项真按键两轮：空段打 / 选插入（插入态/种子选区/标签即时蓝/编辑框缩至文本宽、待办整宽）→单行输入→回车（列表续项+空项提交、围栏/公式续行+空行提交、余整块提交）→渲染样式→点击渲染进编辑（焦点/源码）→追加单行→提交渲染→再点进编辑→多行（续项/围栏续行/Shift+Enter 软换行，标题单行与分割线无编辑态 N/A）→完成渲染；待办圆框勾选 done 翻转与还原、行内选区无菜单栏负对照同锁。标题点击进编辑缺陷归任务18：探针记 KNOWN-DEFECT 不判红、修复后自动走满硬断言 | probe_slash_e2e |
| 斜杠全项+卡片多设备适配（专用探针，任务22 2026-12-09） | 真按键构造混排样本（长中文/长英文单词/长URL/多行）单篇+卡片夹具，同页 resize 扫 344 折叠/360/393 手机/768/884 折叠展开/820/1024 平板/1280/1440 PC/1920/2560 超大屏 flow 与独立双栏 768–2560 八档：页面横溢、逐元素越栏、块级 scrollWidth 溢出（pre/math/table 内滚只验本体入栏；行尾空格悬挂非裁字、改判非空白字形越界）、块间重叠、双栏等宽、待办几何（圆22/槽44/文起点62）、编辑框 fit-content（短标题收缩/待办整宽=渲染行宽/标题编辑渲染字号一致）、斜杠面板入视口与行无横溢、长行内公式渲染入栏（内滚设计面）。卡片只验呈现入栏（判定/编辑冻结）；满宽评估归任务21 不重复（报告 docs/reports/v0.9.md） | probe_slash_multidevice |
| 种子占位文五语实跑（专用探针） | 六串走键（[199]/[200]）的 Web 可执行覆盖：五语逐语言经 moment_lang 偏好 + 包缓存落定后从列表点开夹具篇（桥按已应用语言注入 __mnSeedInline/__mnSeedLink，先断言注入值 == 包解析值），真跑斜杠命令读回落盘对账——bold 无选区落字面 **editor.inline_seed**（Web 段落规范落盘为 MD 字面、与 highlight 的 ==editor.inline_seed== 同构；原生侧为带 bold 标记的 run）、link 表单提交落 [editor.link_seed](url)、imgTextCard/imageTextRow 块型 + text == media.imgtext_seed/media.imgtext_row_seed；期望值自 rust/apps/web/lang 五包直读、不转抄；callout/list 两串 Web 写点由 ops.rs cargo 测（true_form_callout_sets_note_and_strips_source / true_form_list_splits_per_line）守、不在本探针面；原生侧覆盖见 verify_ios [203] 与桥场景 seed_placeholder_roundtrip | probe_seed_placeholder |
| 根色压暗跟随（专用探针） | 备份确认模态：根色不改写、scrim 计算背景 rgba(0,0,0,0)、Diag 无 dim push/pop；编辑页图片页：根色为根页面色、返回恢复编辑 base、全程无 dim push/pop；⑥ 离页窗口：返回后再离页回列表，离页层在场期间根色恒为编辑 base（10ms 页内采样），提交帧后回落列表默认，派生输入无离页特例（分界见 main.rs 派生注）；离页后 CENSUS 全 imgp=0。图片页专项判据见下行 `probe_lightbox_page`。rider：图片卡左滑开启态点按无操作（保持 -168、不打开、Diag 记 noop）、右滑收起后点按打开正常。判据边界：无头只断言网页层量，iOS 视口外 chrome 带区终判待真机。部署史见 `CHANGELOG.md` Rust 版生产里程碑。 | verify 根色收口锁（线 BU2 移除后静态锁承接） |
| 存量加载归一（专用探针） | 真机实态夹具（旧构建真实落盘 memos_json 原文 fixtures/stock_oldform_persisted.json：6 篇、数字 id×1、毫秒时间戳×12，非手写镜像）+ 种子页预置 D3 完成标记 mynote_stock_mig_v1=1（模拟标记已置位、盘上仍有旧形值）：boot1 加载成功（loaded persisted memos=6 + persisted state applied）、无 parse err、无 load-error、页面无「备忘加载失败」、MIGRATE d3 在场且 num_id≥1/millis_ts≥12（摘要断言口径 2026-11-25 同步：按键存在性/关键键值、不锁全串与键序——全键集 MIGRATE_KEYS 含 callout_move/callout_clear、fields_norm/layout_norm、mform/mdrop/mfield，与 probe_click_dead 同口径）、盘上 memos_json 已收敛写回（id/createdAt/updatedAt 全字符串、篇数守恒）、按标题文本锁定 demo_exhibit 卡真实 tap 进编辑器且 EDIT open 身份核验；boot2（标记仍在）加载成功、无 parse err、且不再产生 MIGRATE 行（已收敛、幂等，分段按最后一个 APP start 切，避 Diag 环形旋转伪影）。守的回归：D3 标记与归一写回非原子（标记同步置位、写回异步可被打断）致存量搁浅旧形、第四步单形化后新构建见标记跳过归一直接严格解析、首个旧形整数整库判死（2026-11-24 生产故障，根治与部署见根色行链尾登记） | probe_load_stock |
| 诊断页改版：等级/归档/自动删除/视窗页（专用探针，2026-11-25 用户定案） | 退役：旧三钮（刷新/复制全部/清空）与操作区零在场。自动删除行：标签+开关（复用编辑器开关口径，默认关）单独一行、行下说明原文「开启后日志超过30天自动删除」且位于等级行之上；开启后种入的 31 天前归档被清、2 天前保留、偏好落盘、Diag 落 autodel purged 1。开关命中区以 ::after 上下外扩至 40px（P-U5 口径、视觉不变，probe_tap_targets diag 页 0 个 &lt;40px）；等级行：现值+点开四档（全部/信息/警告/错误），错误档当天卡只剩 ERR 行、警告档 warn+error 可见 info 隐藏（种入 info/W 标记 warn/ERR 三行夹具），偏好落盘。归档胶囊：种入 2 份归档渲染为胶囊、文本 = 冻结时刻 YYYY-MM-DD HH:mm。视窗页：点胶囊进入，页头返回钮+标题「<胶囊文本>.log」+导出钮三件套齐，正文终端卡 computed 绿字（rgb(124,252,154)）黑底（rgb(17,17,17)）含归档行；导出经 share 替身调 1 次、文件名=标题、Diag 落 export ok；点当天卡进当天视窗（标题为当日日期+HH:mm.log），返回落回 Diag 页。 | probe_diag_ui |
| 状态污染恢复（专用探针，毒化电池） | 判据（文件头全注）：深色 + 已迁移态种子（原生形 3 篇跨三天）下，R 组 = 加载成功、三篇可见、真实 tap 可打开、无 error 级 Diag 行（line_level 同口径）/无 PANIC/无 trap、boot_ok 与救援快照本轮写出。场景：S0 基线；S1/S2 Diag 缓冲非 JSON/截断（init 解析失败整表丢弃重建）；S3 Diag 周边键垃圾（archives 非数组/day 垃圾/level 与 autodel 垃圾值，各读路径回落）；S4 外壳暂存三键垃圾（swupd/rescue/panic，drain 先删后解析、坏 panic 不折入）；S5 偏好键垃圾组（lang/pack/imgsize/backup_history/pending_input/slash_recent/字号/独立滚动/weather_cache/hint，逐个回落默认或整键作废）；S6 备忘旧形字段混入（数字 id/毫秒戳/title 数字/pinned 字符串/deletedAt 垃圾串——迁移通道归一兜底，MIGRATE 行 + 写回收敛）；S9 manifest_raw 垃圾串（消费面 ok() 容错）。S7 五变体：结构层坏行逐篇隔离（R18）——存量加载逐篇隔离（core::migrate::normalize_stock_value：逐篇归一 + 节点守恒 + 模型试解析，坏篇整篇隔离、原文保全至 IDB kv 隔离区 quarantine_json，合并去重不堆积；写回顺序红线 = 隔离先落盘才收敛主库；导入 D2 维持整包严格不走隔离；MIGRATE 摘要新增 quarantined 键，两支摘要探针 MIGRATE_KEYS 已同步）。抢救路径：Diag QUARANTINE 结果行（isolated/stored/holds 计数）+ 备份导出附带 quarantine.json 条目（导入侧忽略）。core 集成测试 tests/stock_isolation.rs 六项守之。S8 全损保全组（memos_json 非 JSON/根为数组）：按设计走失败态，断言失败态呈现 + IDB 原文逐字未动 + 无 trap + 存活证据照常。 | probe_state_resilience |
| 音乐卡封面垫白（专用探针） | 判据：与用户同款夹具（知了/陳默之 Apple Music、meta.cover = Worker /meta 实测返回的 mzstatic 1200x630wp-60.jpg），深/浅两色各断言——渲染 src 经 /img 解码后末段归一为 600x600bb、img natural 方形 600×600、img rect 与 .lkc-cover rect 一致（铺满）、封面区比例 2.4/1 不变。根治 = proxy_img 增 mzstatic wp 末段归一（blocks.rs，逐位扫描、与 QQ 分支同层同风格），core 侧 web 单测 proxy_img_tests 四项守之。探针自带纯静态服务（无 COOP/COEP，8183）服树内 dist，run_all 统一 COEP 服务下亦可直跑（argv base 不采用，口径注记在探针文件头）；探针跑前须核服务身份（见三节）。 | probe_music_cover |
| 种子置顶改指使用指南（专用探针，2026-11-25 用户定案） | 种子层：demo_guide「使用指南」为种子置顶篇、原种子置顶 demo_home「装修踩坑清单」不置顶（seed_tests 金标锁）。存量层（pin-guide）：加载期 seed_pin_swap 一次性互换——仅当两篇都在册、非待删、标题+正文与种子原形逐值一致（时间戳不参与比对）、demo_home 仍置顶且 demo_guide 仍未置顶时，互换 pinned（时间戳不动）并入写回收敛、Diag 落 `seed pin retargeted` 行；无完成标记、互换后状态不再满足触发条件故天然幂等。用户已自行取消 home 置顶 / 任一篇被改标题或正文 / 指南缺失或待删 → 不干预（数据主权口径，此类设备须用户手动置顶指南）。单元测试 seed_pin_tests 七项守三态+原形校验（互换生效且除两处 pinned 全库逐值不变 / 用户已改置顶 / 指南缺失 / 指南改标题 / home 正文被编辑 / 指南待删 / 新种子形态 no-op）。box 探针三场景：A 新种子首启置顶组为使用指南且 home 在普通组；B 旧存量夹具（fixtures/stock_seed_oldpin_persisted.json，改版前种子构造器直出的落盘形态）启动互换生效、Diag 行在场、盘上除两处 pinned 外逐值不变（深比较口径：null 值键与键缺席等价——Node.meta Option<Value> 的既有往返省键，任一写回皆然、与互换无关，探针注释有实证记录）、boot2 幂等；C 用户已取消 home 置顶的夹具不干预（无互换行、pins 不变、无置顶组） | probe_pin_guide |
| 种子播种触发（专用探针，fix_demo_backfill_after_import 立项、2026-12-02 改判后口径） | 判据四例（落盘回读走 IDB 组装读）：A 导入非空零回填——全新 profile 经 UI 真导入不含演示篇的夹具（夹具包本身无 seedDemoBackfilled 键、最旧形态）→ 冷启篇集恰为夹具集、演示零回填、信封带收口戳（导入在 apply 处强制收口、随库落盘）；B 非空零播种——IDB 直写旧存量（信封无收口键、设备标记缺失，后端钉 moment_backend_v1=idb）冷启零补入、篇集恰为存量集、再冷启不变（幂等；旧一次性补入形态在此恰红）；C 标记脱钩——旧存量 + localStorage 旧标记在位 → 冷启仍零回填、设备标记退役（getItem 回 null）；D 空库播种——IDB 直写空存量（信封在位、记录为零）冷启种子 6 篇整集落入（guide + demo 5、无 welcome/《第一篇备忘》）、再冷启不变。守的回归：[208] 本案（种子收口证据曾存设备级 localStorage、导入换库后误判回填）由触发面本身守——播种只认库内记录数、非空绝不插入；收口证据随库同生共死的居所机制（core 字段/SQLite meta/IDB 信封、导入 swap 同事务收口）由 verify [208] DB208 + [214] SEED214 + storage/ffi cargo 测锁 | probe_demo_backfill_import |
| 图片页（专用探针） | 点图进页（image 块大图）：.img-page 在场、.lightbox 不在场、标题 == 清单文件名 big-photo.jpg、Diag IMGPAGE open 带 name 与 nat=3000x4000；fit 适配渲染（用户 2026-11-24 14:05 真机改判，覆盖同日原尺寸口径：整图 contain 进页头以下可用区、大图只缩小、小图不放大、区内居中、首屏完整可见、页面不滚动）——大竖图 3000x4000 渲染宽 == 可用区宽、高按 fit 期望（min(1, 区宽/图宽, 区高/图高) 等比）且整图在视口内、居中偏差 ≤2、scrollHeight/Width 不溢出；小图 200x150 == 自然尺寸不放大、返回后编辑页滚动位保留（±2）；gallery File 项入口（标题 gal-photo.png、大图 2400x1800 同 fit 口径）；大横图 4000x1000 与方形图 2000x2000（image 块 fileId）按宽适配同口径；根色：图片页与列表页同值（根页面色）、返回编辑页恢复编辑 base。扩围入口（2026-11-24）：image 块 url 形与 gallery Url 项进页（标题 i18n 兜底「图片」、渲染 == 自然尺寸 30x20 / 40x24，小图不放大）；attachment 文件行（image 标志 false、manifest type=image/png）进页（标题 att-photo.png、大图 1600x1200 同 fit 口径）；非图片附件行负断言（PDF 行走分享链：share 以该 PDF 的 File 调用、无新标签、不进页、Diag ATT 记 shared；与 probe_attachment_open 同口径）。夹具 PNG 以 zlib 手工构造指定自然尺寸 | probe_lightbox_page |
| 附件打开分享（专用探针） | 夹具 ZIP 导入种入 PDF 附件 / 图片附件 / musicCard 文件行三面，桩记录 navigator.share/canShare/window.open/下载锚点击：PDF 行 tap 后 share 被以 File{季度报告.pdf, application/pdf, 2015B}、title=文件名 调用一次（canShare 先行、window.open 零调用），Diag ATT 结果行记 `open att-pdf-1 季度报告.pdf application/pdf 2015B -> shared`；音乐文件行 share File{演示音频.mp3, audio/mpeg}；图片附件 tap 走图片页（.img-page 在场、标题 == 文件名）不走 share；canShare=false 桩下不调 share、下载锚以文件名降级。Diag 解析按 JSON 数组逐行过滤（批 10 节流、轮询等结果行）。Safari 手势激活口径以代码时序 + 规范判定（预取 File、onclick 内同步发起），真机终判 = 点 PDF 弹系统分享面板；⑦ 附件行点按后菜单→BgSheet 链回归锁（diagnose_bgsheet_after_att）：长备忘打字获焦+滚动到附件行+真 tap 点行（Diag ATT -> download）后开菜单须留存（不被 S8 失焦回顶编排滚动误关）、点更换背景色底表出现且 Diag 记 menu closed -> bg sheet | probe_attachment_open |
| 图片几何预留（专用探针） | D-22 续项（imgsize 共用机制：字节头解析 PNG/JPEG/GIF/WebP 自然尺寸 + URL 尺寸 localStorage 缓存 `mynote_imgsize_v1` 回填 + reserve_style 三型 Capped/Natural/Fill，六处呈现点共用）：① 20 张 1200x2000 附件高图长备忘开页 T+300ms 解码 8/20（基线生产 91554d079d 同夹具 20/20 对照）、分步滚动后 20/20；② 尾地标 top 首屏 vs 全载后差 0px（≤1）；③ 混合备忘 9 个呈现点（独立图高图/URL 独立图/gallery File/gallery Url/附件图/图文卡/图文行/MD 行内 data/MD 行内 http）载入后渲染宽高与基线逐项一致（±1）；④ 9 点 img computed 背景逐项一致 rgba(0,0,0,0.03)（--fill-subtle 令牌；基线为 rgba(0,0,0,0) 透明——占位与载入为同一 img 元素、背景/圆角无跳变），URL 图再访挂起响应时占位盒 289x72.3 == 载入态、背景/圆角同值；⑤ URL 首次载入后缓存含该 URL [1600,400]、首访无预留（挂起盒 0x0）属预期明示。夹具 http 图由探针自带服务回 CORP cross-origin（应用 COEP require-corp 口径下跨源图必需） | probe_img_reserve |
| 图文卡满宽与 SVG 附件解码（专用探针，2026-11-28） | 夹具一篇五图文卡（竖 900x1600/横 1600x900/方 1000x1000/小 200x150/SVG 800x600 附件字节）+ 图文行对照，经备份 ZIP 导入：四形态（窄屏 393/横屏 852/宽屏流式双栏/宽屏独立双栏）逐卡断言——卡宽 == .blk-wrap 栏宽（左右 gap 0）、图区宽 == 卡宽、img 宽 == 图区宽、图高 == min(图区宽×自然高宽比, 468)（±1.5）、图已解码（natural>0、complete）；冷启首帧未解码态同满宽。SVG 卡四形态图区高塌 0（定因 proven：BlobMedia 无类型 Blob URL 不被 <img> 嗅探为 SVG；决定性实验 probe_svg_blob：无类型 blob 不解码、typed image/svg+xml 立即解码 800x600）。根治后：SVG 四形态解码且图高逐值合派生（269.3/468 钳/451.1/443.3）；静态侧 verify_rustweb §24 守（卡 width:100% 显式单点 / 468 钳双处同值 / img 几何四件 / BlobMedia SVG typed 恰一处，判据以声明边界锚定防 max-width 子串假绿）；落盘回读由探针 B→C 同 profile 重开备忘几何逐值不变守 | verify §28 + probe_svg_blob（线 BU2 移除 itc_fill 后静态锁承接满宽面） |
| 菜单添加附件唤起（专用探针） | 夹具首块为大图（几何上压在编辑器菜单面板下方）+ 附件图片行：附件行真实 tap 仍进图片页（标题 att-photo.png、扩围入口不回归）；开更多菜单后以真实 touchscreen tap 点「添加附件」label 中心——filechooser 必须触发（label 原生唤起链完整交付）、不进图片页、Diag 记 EDIT menu closed；随后选入文本文件、新附件行落块（menu_att.txt）。守的回归（确诊 diagnose_addatt_imgpage.md）：关菜单不得在 pointerdown 预关——.is-closing 的 pointer-events:none 会在手势中途摘掉面板命中、兼容 click 改道离开 label、唤起链断裂（真机改道落点为下方图片块 → 误入图片页）；程序化 click 绕过命中测试测不出本病，故本探针全程真实 tap。部署史见 `CHANGELOG.md` Rust 版生产里程碑。 | probe_menu_attach |
| 页面退出过渡（专用探针） | 4x CPU 节流下设置→列表、编辑→列表两条退出路径：① 进场动画 currentTime 在新页首现后 3 个 rAF 帧内 >0（帧数口径，毫秒值仅打印参考；栈式交接路径（设置→列表）硬判、编辑→列表串行口径只打印参考）；② 地标限定 .page-current 内（进入页自身 .main-header/首条 .list-item）单帧步进 ≤10px，并输出 max 步进 argmax 帧信息；③ 定格后（首现 +900ms）步进 ≤1px、scrollTop 全程恒定；④ 编辑路径窗口互洽（串行同帧口径）：离页期间根色恒为编辑值（开时基线）、离页编辑器根自有底恒为开时基线计算色；防回归判据组三条——离页期间无列表层（.page-enter 不在场、.page-current 无子元素）、离页舞台 .editor-stage.leaving 计算 position 非 fixed、提交帧列表出现与根色翻转同帧（±1）且提交后根色撤除不回现、终值变量已撤且 html 计算色 = 列表默认 rgb(242,242,247)；改组内任一判据须连同 Nav 时序一起评审，静态侧另有 verify_rustweb 第 9 节双锁。修法 = 编辑→列表串行同帧交换（窗口内文档只有编辑器一层、提交帧卸载+挂载+翻色同帧、列表可见性以 editor_slot 为门；设置→列表仍走 App 层栈式交接）。判据治理、步进量法取证、白带定案登记、留槽实测对账、恢复集落地与全量回归补记见 diagnose 报告（`docs/archive/diagnose.md` 与 `docs/reports/v0.9.md`）。⑤ 设置→列表串行同帧组（出场窗口内列表不挂载、设置本页 slideOut 在播且 ct 推进、全程无 .page-leaving 节点、提交帧列表紧随出场结束、Diag 两行 TRANS 齐 + 提交后 CENSUS leaving=0）；⑥ 滚动保存/恢复（列表 0 与深滚两位往返：设置内 scrollY=0、返回落定恢复原值、顶部像素剖面 RLE 与进入前逐字一致）；⑦ 组件页链（设置→备份→设置→列表：前进即刻交换、返回逐跳 committed 齐、MutationObserver 监测 .page-leaving 恒 0）；⑧ 图片页进入/返回组（进入：内容层 slideIn 在播、页头返回钮横坐标恒定、编辑器槽位同提交 stage-hidden、IMGPAGE open；返回：slideOut 在播、窗口内编辑器不显形、TRANS image leaving/committed 齐、编辑器滚动恢复进页前实测 ±2）；⑨ 子页落点组（诊断/语言进场根层无 slideIn、出场内容层 page-slide-out 且根层无 slideOut）。 | probe_page_transitions |

真机独有面分工见 `docs/GATES.md` 5.3（部署后自验）；Drive 状态见设置/备份页行。

## 二、脚本索引

根目录只留在册脚本：日常定向入口（run_scenarios.sh）、全套门禁面
（run_all_tests.sh 逐套运行）与被在册文档引用的专项/审计探针。已退役脚本仅存 git 历史。新增长期脚本须在本索引补一行；
临时量测脚本用完即删，不留根目录。

日常入口见〇与三节桥景清单。全套门禁面名单以 `tests/run_all_tests.sh` 与上方矩阵脚本列为准。

| 专项/审计探针（根目录保留） | 用途 |
|---|---|
| probe_md_bistate | MD 双态呈现面 + 套用面（web-md-bistate-view 与双态套用批合流绑定，丙线 MB 集经文件头 CONTRACT 表绑定）：两态 data-mdstate 标记恰位、点击/键盘回编辑（公式同规、列表组合并）、代码编辑态多行源码、下方一行落段首（AL-7）；待办预览翻勾、分割线/`mathBlock` 双态；MB 套用面——骨架弱化 span、编辑态内再套用（换骨架/脱骨架）、选中不弹菜单栏（2026-12-09 用户裁定删选区浮条、只保留 / 菜单）+ 原生选区/复制不破 + / 菜单不受影响、顶栏 MD 钮已撤负对照；尾巴4（2026-12-09）多行 heading 编辑态逐行放大与预览同字号/行高、公式与链接同段（含链接文本内式）双渲染；静态面由 verify_rustweb §83/§84 守 |
| probe_audit2 / 3 / 4 / 5 | 2026-11-22 审计抽查：生产站口径、多行粘贴存储保行、逐行打字成组形态、原版同口径对照 |
| probe_pages_settings | 设置/备份/诊断双边只读审计 |
| .scratch_slash_anchor / .scratch_slash_ancestor | 斜杠锚定量测（面板锚点与祖先链 containing block 判定） |
| wide_orig_tmp / wide_run_tmp | 大屏双边对照量测（原版只读 / Rust 侧审计） |
| scripts/verify_live.py | 部署判据（R30）：LIVE == ARCHIVE 字节全等 + 部署必跑档（tiers.deploy）随每次部署跑 |
| scripts/verify_docs.sh | 文档门（链接/引用/§三生成一致/release 一致/结构/单源/同景图账，判据以脚本为准），§三由 scripts/gen_docs_index.py 生成、禁止手改 |
| scripts/compose_real_ci.sh + compose_real_verdict.py | compose-real 真键组字（2026-12-28 立项）：XCUITest 拼音逐键真点按系统 IME 组字上屏、app 景零注入快照判读，随 caret-anchor 定向同跑 L1；环境未达 INCONCLUSIVE 登记不判红，模拟器 IME≠真机不冒充终判 |
| scripts/cloud-ime-inject.js | 云端拼音组词注入模拟工具（产品组词光标面由 L1 probe_ime_composition_caret 锁；云端注入/本地真序列/真机三层不互冒，链形见 CHAINS-DIAG 8.17） |
| probe_caret_anchor_normalize / probe_caret_cover_seq | 选区锚规范化与原子续打盖字真序列探针（锁行为不锁代码） |
| probe_attach_stream | 附件真流式探针（100MiB 入店峰值增量与存储满回滚） |

> 已退役脚本仅存 git 历史。

## 三、探针与桥景纪律

### harness 共享（2026-12-08）

新探针断言计数与 zip 夹具走 `tests/lib/harness.mjs`
单源（`makeChecker` 的 ok/L/fails/done + `zipStore/crc32`），
启动/起服/开屏等待同走该文件（`launchBrowser` 转出
`tests/lib/launch.mjs`，另 `mobilePage/persistentPage/
serveDist/serveArg/waitSplash/readDiag/waitDiag/baseArg/
distArg/reportErrors`）；不再逐支复制 ok/fails/zipStore
与启动样板。存量异构形态保留原样（迁移账见 infra-harness 报告）。iOS census 普查引擎单源
`rust/apps/ios/app/verify_ios_census.py`（常驻进程 +
文件/正则缓存，判据与原内嵌版逐字等价）。

### Web 探针就绪检查表

首交互**禁固定睡眠**：导航后开屏覆盖窗约 1.5 秒、退场
时刻逐次漂移，固定 700/900ms 定时起手会落入覆盖窗内，
交互被覆盖层吞掉、探针报假红。统一就绪门：等开屏退场
+ 编辑根/目标根落定（条件轮询，上限 15 秒）→ 交互 →
落焦/效果验证 → 未达重点一次。新探针起手即带门；存量
固定睡眠起手已逐支普查整替（补门/已设门/不需门逐支
列账），整替时判据不动、原版负对照同签名复红才算定因。
链形见 `docs/CHAINS.md` 8.9。

### 迁移语料夹具（来源与脱敏口径）

`rust/crates/core/tests/fixtures/` 的 sample_memos.json /
sample_flutter_memos.json / sample_manifest.json 为迁移通道
回归语料（T-3，见 `docs/reports/v0.9.md` §3.3），core 层双端
共用（Web 经 WASM、iOS 经 UniFFI 消费同一迁移通道，同一套
语料两端同验）。

- **来源**：由 2026-11-19 真机互通验收的两份真实备份（原版
  导出 real_backup.zip 与 Flutter 版导出 flutter_export.zip，
  现仅存仓库外 moment-zip-acceptance/）中的 memos.json /
  manifest.json 结构派生；两份样本差异仅在 exportedAt，
  脱敏后保留此差异。
- **脱敏口径**（结构保留、内容替换）：保留全部键与结构、块
  类型与顺序、id（备忘/块/附件）、时间戳、exportedAt、
  pinned、attachment 节点的顶层 fileId/status/image、
  manifest 条数与 type、文件名重复模式；替换备忘标题为构造
  标题、doc 内一切行内 text 为编号构造样本句（空串保持）、
  avatars 的 data URI 为 1x1 PNG 占位、manifest 文件名按
  首次出现序改为 sample-photo-NN.<原扩展名>（同名同映射）。
  结果单份 memos 由约 5.4MB 降至约 7.7KB，真实笔记内容与
  真实图片数据零残留（标题原文、IMG_ 文件名、JPEG base64
  特征串均不出现）。新增夹具沿用此口径。
- **用途**：`tests/roundtrip.rs` 以「旧夹具 → 迁移通道归一
  → 内容/结构等价于期望原生形」断言；`tests/migrate.rs`
  存量扫描以块类型普查引用。原真实夹具（real_*.json /
  flutter_*.json，含真实内容）已随 T-3 落地移出仓库。
  同目录 stock_oldform_persisted.json 等为浏览器探针夹具，
  与本语料无关。

### 存储测试站真机复核（六步）

独立测试站 https://moment-sqlite-test.pages.dev（与正式版
数据互不相通，站内为自动生成的示例笔记）；纯 SQLite 已默认
上线生产后，本清单作测试站回归复核用途，检查口径以测试站
现行构建为准、演练台期望值随构建变化时先对账再判读。按序
做完六步，任一步对不上先停、截图并注明步数：

1. **演练台自检**：Safari 开
   https://moment-sqlite-test.pages.dev/storage-worker/index.html
   点「全流程自检」；算过 = 输出含 init `"status":"ready"`、
   migrate `"memos":20`、`load_all memos=20 ok`、搜索命中行
   （形如 `search … hits=20`）、`SELFCHECK DONE`。
2. **刷新后数据还在**：刷新演练台点「复验落盘」；算过 =
   输出含 `recheck load_all memos=20 ok`。
3. **应用诊断日志**：开应用首页等列表出现，进设置→诊断日志；
   算过 = 列表正常且日志含 `SQLITE load source=sqlite`
   （迁移行若演练台已先完成迁移则应用侧不再出现，属正常）。
4. **双标签**：新开标签页再开应用首页；算过 = 第二标签出
   「已在另一标签页打开」提示进不了列表，关第一标签后第二
   标签几秒内自动进入列表、笔记都在。
5. **改一篇并保存**：打开任意笔记改几个字等自动保存，进
   诊断日志；算过 = 有以 `SQLITE save_sync` 开头的行
   （如 `SQLITE save_sync upserted=1`，数字为改动篇数）。
6. **彻底关掉再重开**：上滑划掉 Safari 后重开应用首页；
   算过 = 列表正常、第 5 步改动还在、无加载失败提示。

### 沙盒 iframe 阻断存储：降级/无痕环境通用复现指引（2026-12-08 沉淀）

**触发原理**：宿主页嵌
`<iframe sandbox="allow-scripts allow-forms" src="目标页">`，
**不给 `allow-same-origin`**——iframe 成不透明源，
OPFS/IndexedDB/localStorage 全被浏览器拒，应用被迫走
存储降级路径，与 Safari 无痕（OPFS 政策性拒绝）同签名。
无需真机无痕、无需改产品码、无需预置失败夹具。

**适用场景**：一切只在无痕/易失会话/存储不可用时出现
的面——降级横幅与文案支别、会话数据不持久语义、降级
下各页（列表/编辑/设置/导入导出）的可用性与布局、
恢复/再迁移路径、Diag 降级决策行。其他功能/页面/模块
排查只要涉及「存储被拒时怎么办」都可套用。

**步骤**：
1. 宿主页（任意静态页或 data 页）嵌上述 iframe，src 指
   生产域或本地 dist 服务，尺寸按目标视口（如 393×852）。
2. 等应用启动落定（开屏退场为就绪门，禁固定睡眠判读）。
3. 先核降级真触发：降级横幅在场或 Diag 降级决策行在场；
   未触发（正常启动无横幅）说明该引擎未按不透明源拒
   存储，换引擎再试，不得拿正常态当降级结论。
4. 逐页逐功能走查目标面，记录形态与 Diag 行。

**判读要点**：
- 单页无异常不算通过：降级常驻面（如横幅）与各页特有
  浮层同场才暴露叠加问题，须逐页复核（示例见底部槽位行
  与 verify §47 槽位让位锁）。
- 数据语义：降级会话内新建/编辑应可用，关窗即清除；
  恢复正常源后应走再迁移/对账，不得静默丢数据。示例见底部槽位行（verify §47）。
- 与真无痕差异面（Safari 专属错误原文、工具栏/safe-area
  形态）沙盒法证不了，终判仍归真机。

**局限**：引擎差异真实存在——本机 Playwright WebKit
沙盒 iframe 内应用未完成启动（开屏不退、12s 后救援条，
2026-12-08 实测），该引擎下此法不可用；云端 Chromium
同法成功触发降级横幅。启动失败即停判读、换引擎或改走
合成挂载法（生产同构 DOM 注入，见 §47 槽位让位锁
/ §87 横幅挂点口径），不得把启动失败记为
产品降级缺陷。

### 桥景清单与调用法（原生测试面）

日常入口：`bash tests/run_ios_scenarios.sh <切片…>`（`--from-diff`
按改动文件选，`--list` 列切片，`--dry-run` 只打印）。与 Web
一样只跑改动点与联动消费方，不要落码后跑 `smoke_ios.sh` 全套，
也不要日常在真机跑 `export_probe` 全项。

分层口径（落码后 / 推送前 / 真机桥 / 出包前 /
装机后收口）真源在 `DEVELOPMENT.md` 三章；本节只记
调用法：真机桥 App 须前台，UITest 景走 `uitest_run`
dryRun 取 actionToken（60 秒有效）→ 带 token 实跑 →
`uitest_get_result`；scenarios 景走 `scenarios_run` /
`scenarios_get_result`，两类结果通道勿混。
`snapshot_restore_drill` 须显式 `armRestore: true`。
装机后收口固定包清单见 `docs/CHAINS.md` 8.6，交付前先桥上打开编辑页。

`slash_menu_flow` 已由 `md_dual_state` /
`md_dual_state_cycles` 代替，日常不再点该旧名。诊断日志覆盖
（`diag_tail` / 普查锁）是定位取证与静态契约，不是冒烟入口；
跑桥景时可用 Diag 判读对错。调用细节与 `docs/WORKFLOW.md`
5.4 同源。

### 量法定罪新例

- **判词伪影判读**见套马节与 `docs/CHAINS.md` 8.4。

# Web 编辑页滚动背景分割根治（.detail 整页高去 dvh、收敛 100vh）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

出处：2026-12-04 22:02 用户 iPhone Safari 实报——Web 编辑页（《周末看展记录》，默认浅色背景、无自定义背景图）往上滚动时页面背景像被分割开，截图页面下部见横向接缝。用户三段补充定性：① 截图底部有应用自带无痕/临时会话提示条（IDB 不可用时显示、本次为应用内浏览器临时窗口），问接缝是否与它有关；②「编辑页没处理好它的显示」——问题在编辑页对提示条的呈现处理；③ 决定性对照（22:07）：同一提示条在首页、设置页等所有页面同式悬浮，**只有编辑页出现页面色被切割，其他页面都没有**。基点 = Web 生产戳 acd6ab92cb 对应仓内 e5a8550d；分支 fix/web-editor-scroll-bg-seam-20261204；部署归批六由主线统一执行，本线不自行部署。

## 一、通读账（背景层全链）

### 1. 根背景层级模型（既定）与落码

根页面是唯一背景色源、上层容器不自带第二套底色。落码三件：

- `main.rs` 根色派生（App 层 use_effect）：页面状态纯函数——编辑页在场 = 该备忘 `editor::effective_bg`（自定义色优先、深色压暗、缺省浅色 #DAE3F0 / 深色 #000），其余页 = 回落 `--primary-bg`（浅色同为 #DAE3F0，§21 锁同值）；经 `apply_root_bg` 双写落地：html/body 内联 backgroundColor 为画布/浏览器带区权威路径、`:root` 变量 `--mn-root-bg` 为同值镜像（探针/Diag 量测面）。各转变发起任务（open_memo / set_bg / scheme）另有同值先行写入，只提前时点不另立口径。
- `styles/base.css`：html/body `background-color: var(--mn-root-bg, var(--primary-bg))` 为内联未设时的默认层；body `min-height: 100vh`、`padding-bottom: env(safe-area-inset-bottom)`；`body::before` 为顶部固定渐变带（与本病无关，量测见 §三）。
- `index.html` 生成段（MN-ROOT-GEN）：body 预应用底色（浅 #1462C4 系开屏衔接色、深 #131315），应用挂载后即被上述派生接管，非稳态色源。

### 2. 编辑页结构（本线对象）

窗口滚动（无自有滚动容器；`editor/hooks/scroll.rs` 订阅 window scrollY 驱动标题坞紧凑态等）。DOM 链：`.page-current > .editor-stage > #editor-root > (.editor-fab×2 / 各浮层组件 / .detail > .editor-pad > .editor-body)`。

- `#editor-root`：内联 `background: effective_bg`（与根色派生同值同源）+ 进/出场动画（slideIn both → 320ms 后由 use_page_enter 摘除为 animation:none；closing 走 slideOut forwards）。**自身无 min-height**，高度由内容（.detail）撑起。
- `.detail`（editor.css:1216）：`min-height: 100dvh; padding-bottom: env(safe-area-inset-bottom); position: relative;`——编辑页内容的整页包裹，同时是落焦背景区（头部以下 .detail 本体点按走 canvasTap 落焦路由，editor.js isDetailBgTarget）。
- `.editor-pad`：padding = 上 env(safe-area-inset-top)+155 / 两侧 16 / 下 env+32。

### 3. 对照诸页（用户指认的正常参照）

- 列表页：`.page-current` 直挂 header（sticky）+ `.container`，无整页包裹、无 min-height（文档高 = 内容高，body 的 100vh 兜底）。
- 设置系子页：根 div 内联 `background:var(--primary-bg); min-height:100vh`（LanguageView 等）；`.recycle-page/.advanced-page/.diag-page` 同为 `min-height: 100vh`（panels.css）。
- 图片页/日志页：`height: 100vh; height: 100dvh` 的固定高 flex 页（窗口不滚、内部布局；panels.css:236 有其 lvh/dvh 量测前科与裁定，非滚动页、不在本病面）。

即：**全站窗口滚动页中，只有编辑页的整页包裹以动态视口单位（dvh）定高；诸页恒 100vh（iOS Safari 大视口高、滚动中不变）或纯内容驱动。**

### 4. dvh 使用面普查（styles + src 全量）

- 整页/文档高度链：仅 `.detail { min-height: 100dvh }` 一处。
- 浮层 caps（不入文档高度链）：`.editor-menu-panel/.editor-export-panel` max-height calc(100dvh…)、`.image-text-sheet` max-height min(78dvh,680px) 与其内容/编辑区 58dvh、某编辑区 height calc(100dvh - 187px…)、斜杠面板 JS max-height min(320px, calc(100dvh…))。菜单开时滚动即关（S2），底表为模态——dvh 变化至多改其上限高，不改文档高、不动背景层。原版 slash-panel/menu 同用 dvh caps，属原口径，维持。
- 开屏覆盖另有 100dvh 负锁（verify_rustweb 既有，限开屏面）——编辑页包裹从未被任何锁覆盖（覆盖缺口，见 §六）。

### 5. 提示条（存储横幅）全链

- 呈现：`.storage-readonly-banner`（panels.css:445）——App 在 `.page-current` 内条件渲染（只读降级 / 会话降级两支，ephemeral = 无痕/临时会话文案），`position: fixed`、左右 max(16px, env)、底 = env(safe-area-inset-bottom)+16+`--mn-bottom-slot-lift`、z 3900、玻璃底 + backdrop-filter、警告色 0.5px 边、圆角 --radius-32（§63 锁）。
- 底部槽位协调（index.html 外壳脚本，2026-12-01 定案）：同槽四占用者（横幅 3900 / 应用 toast 5000 / 外壳更新条 6000 / 救援条 6001），横幅恒让位——协调器实测在场上层占用高 +8 写 `--mn-bottom-slot-lift`，横幅整条上移避叠。probe_bottom_slot_stack + probe_banner_radius 既有锁覆盖此面。
- 与背景/滚动的关系：fixed 元素、不入文档流、不改文档高与滚动容器；其 DOM 位置（.page-current 内、编辑器槽位的兄弟）使它在编辑页与列表/设置页的承载方式逐字相同——**承载无编辑页特例**。

### 6. 编辑页底部浮条按类排查（用户令）

| 浮条 | 承载 | 与文档高/背景层关系 | 判定 |
|---|---|---|---|
| 存储横幅 .storage-readonly-banner | App 层 .page-current 内、fixed | 不入文档高；槽位协调全页同构 | 无病（用户对照 + 探针对照双证） |
| 应用 toast .backup-toast | 编辑页状态 toast 渲染于 #editor-root 内、fixed、z 5000 | 不入文档高；进场行程/安全区由 probe_undo_toast_safearea 锁 | 无病（进场动画期 #editor-root 含 transform 时 fixed 后代以其为包含块——320ms 后摘除、属既有进场形态，与滚动无关） |
| 外壳更新条/救援条 #mn-swupd/#mn-rescue-bar | body 直挂、fixed、z 6000/6001 | 应用外壳层、全页同构 | 无病 |
| 编辑页底表 .sheet-wrap/.image-text-sheet-wrap | #editor-root 内组件、fixed bottom | 模态在场时不滚动正文；caps 的 dvh 只限自身高 | 无病 |
| 多选操作栏 .multi-bar | 列表页、fixed | 非编辑页面 | 无关 |

结论：底部浮条一类无一参与文档高度；能随滚动改变文档高的只有 `.detail` 的 dvh 定尺。

## 二、定因（proven 级别分项）

**病灶：`.detail { min-height: 100dvh }`。** iOS Safari 的 dvh = 动态视口高，随动态工具栏在滚动手势中的伸缩而变；.detail 是编辑页整页包裹，其高度被 dvh 奴役 → #editor-root（背景层）高度与文档高度在手势中途同拍变化 → 合成器必须在手势中重绘整页背景层，重绘边界呈横向接缝，出现在视口下部新暴露带——正是固定横幅所在的视觉锚点区（用户截图所圈）。诸页无任何元素在滚动路径上依赖 dvh，文档高滚动中恒定，故无此病。

证据分级：

- proven（代码 + 用户对照）：差集唯一性——全站窗口滚动页仅编辑页 .detail 用 dvh 定整页高（§一.3/.4 普查）；同一横幅诸页无恙唯编辑页（用户 22:07 实报），与差集指向同一元素。
- proven（box 量测，§三）：修复前构建上 .detail 实高恒 = dvh 解析值（852）而与可见视口 innerH（765）脱钩——整页高确由 dvh 单位决定、不由内容/视口决定；三面底色逐值同（rgb(218,227,240)）、静态截图背景行全程均匀（spread=0）——接缝不是静态色差/色带，与「手势中重绘边界」的瞬态形态一致；用户截图同测：全图背景 (217,225,238) 均匀、仅横幅自身圆角边缘有像素过渡，无静态分界线。
- inferred（引擎行为）：dvh 变化→背景层手势中重绘→接缝的合成器细节在 box WebKit 不可演（box 无 Safari 动态工具栏、dvh 与 vh 同值）；该环由 Safari 视口单位语义（dvh 随工具栏变、vh 恒为大视口高）与现象形态（只在滚动时、只在编辑页、位置在新暴露带）三方吻合支撑，真机终判按 §七判读法。

备选病因逐个证伪：

1. 根色派生与 #editor-root 自有底异色（双色源）——量测三面 computed 逐值同、Diag ROOTSET 四行同值，证伪。
2. 横幅自身（背板采样/边框/槽位 lift）——用户对照（诸页同条无恙）+ 探针三面对照（横幅 vv 间隙三面同果）+ 槽位既有锁，证伪；横幅出现条件与文案不在改动面（用户令）。
3. fixed 包含块陷阱（transform 祖先困住横幅）——横幅在 .page-current 内、非 #editor-root 后代；.page-current 无 transform；#editor-root 进场 transform 320ms 摘除且不含横幅，证伪。
4. 自定义背景图层断裂——实报篇无背景图、effective_bg 为纯色路径，证伪。
5. body::before 顶部渐变带——位于顶部、与下部接缝位置无关，证伪。
6. 合成器 tile 边界通病——若然则诸页同病，与用户对照矛盾，证伪。

对用户三问的直接回应：接缝与提示条**无因果**——它只是接缝发生带（视口下部新暴露带）里的固定地标；编辑页对提示条的显示处理与诸页逐字同构、无特例可修；真正的编辑页特例在它自己的整页包裹定尺。

## 三、复现量测（tree，Playwright WebKit，修复前构建 = 生产同源 e5a8550d）

环境：tree /data/home/work/Moment-bgseam，build.sh 生产口径构建（主 wasm 4,185,907 B，与生产戳 acd6ab92cb 逐值一致）；探针 tests/probe_editor_bg_seam.mjs（自带 COOP/COEP 伺服 + IDB 种子夹具：短篇《周末看展记录》同形态 + 40 段长篇），WebKit + 393×852/DSF3/iPhone UA/浅色。

修复前结果（PROBE FAIL n=5，红项即复现面）：

- 几何（短篇）：innerH=765、vvH=765，而 detailH=852、erootH=852、docH=852——**.detail 高 = 100dvh 解析值、与可见视口脱钩**（内容仅数段、本应由 min-height 决定整页高，量测坐实定尺来源为 dvh）。
- 三面底色：html/body/#editor-root 同为 rgb(218,227,240) ✓；背景层覆盖文档全高 ✓（erootBottom == docH）。
- 像素面：短篇静止 + 长篇滚动序列 7 站（0→400→900→1400→900→400→0）背景行 spread 全 = 0 ✓——静态无接缝（与瞬态定性一致）。
- Diag：ROOTSET 行在位（n=4）但无 det/doc 字段 ✗（红线 9 缺口、本线补齐项）。
- 横幅（合成挂载、生产同构）：初版断言（rect 绝对值恒定）在三面（含列表对照）同值「漂移」——box 的 vv 模拟下 fixed 底锚随 vv 而动、三面同果，属量法对象错误（已按 probe_measurement 口径改判为 vv 相对间隙不变量：底边与 vv 下缘间隙恒 = env+16，三面同断）；此误红同时反证横幅行为三面一致。
- §74 静态锁（修复前）：`.detail` 规则含 100dvh → 红（单位本体复现）。

## 四、根治

`styles/editor.css` `.detail`：`min-height: 100dvh` → `min-height: 100vh`，规则余项（padding-bottom、position）不变，收敛注记入码。

- 单点口径：整页高只认 100vh，与 body 及各页包裹（.recycle-page/.advanced-page/.diag-page/子页根 div 的 min-height:100vh）同构——编辑页不再自带会随滚动变的定尺来源，文档高度在滚动中恒定，背景层无手势中重绘。
- 行为等价核对：静止态（工具栏在场）本层高由「当前视口高」改为「大视口高」，差 = 工具栏伸缩量（与诸页静止形态逐值同式——诸页文档本就 ≥100vh）；落焦背景区只读 .detail 盒几何、受理面不缩反扩；短篇仍撑满整页、长篇文档高由内容决定不变。100dvh 路线系 2026-11-20 安全区定案否决项，本层为其在编辑页的残存实例、就此清零；浮层 caps 的 dvh 不入文档高度链，按 §一.4 维持原口径（不在消费面打补丁、亦不扩大改动面）。
- 根色单源不破：未动 apply_root_bg 派生、未动 #editor-root 内联底、任何上层未新增自有底色。

## 五、Diag 补齐（红线 9）

`src/diag.rs` PROBE_JS（ROOTSET/POST 共用量测脚本）尾部追加两字段：`det=`（.detail 实高、不在编辑页 -1）、`doc=`（文档总高），既有字段逐字不动。真机判读自此有据：同一编辑会话内 ROOTSET 行的 det/doc 应恒定、不随滚动与工具栏伸缩变化（见 §七）。

## 六、R51 断言（随变更同批）

- verify_rustweb 新增 **§74**（节号沿革：§72/§73 已由批六两线占用）：① .detail 规则 min-height 须 100vh 且禁含 100dvh/100svh/100lvh（病灶本体负锁）；② diag.rs PROBE_JS 须含 det/doc 字段；③ probe_editor_bg_seam 在位且登记 run_all。
- tests/probe_editor_bg_seam.mjs（WebKit）行为面：短篇撑满/覆盖/三面同色、ROOTSET det·doc 字段实读、长篇滚动序列逐站像素均匀 + 背景层覆盖、合成横幅三面静止锚（gap=env+16、lift 未设）+ 静止几何三面逐值等值（滚动段横幅行为归 probe_bottom_slot_stack 既有覆盖，改判理由见 §七量法留账）；已登记 tests/run_all_tests.sh 与 TESTING.md。
- 单位断言为何在静态层：box WebKit 的 CSSOM 不完整暴露应用样式表（实测 computed min-height 已生效、规则不可枚举），运行时实读不成立——与开屏 100dvh 负锁同层同法；探针不重复设虚假断言。

## 七、验证账与真机判读法

验证账（tree，2026-12-04）：

- 构建：修复构建主 wasm 4,186,038 B（基线 4,185,907 B，+131 B 为 Diag 记行串增量；§8 预算 4,399,104 B、余量 213,066 B，未动预算）。
- 静态门：`verify_rustweb.sh` 全量 **ALL PASS**（含新 §74 三项）；本机未构建 worktree 跑同脚本仅 dist 缺失类红（环境项），tree 构建树上全绿为准。
- 本线探针：`probe_editor_bg_seam` 修复后 **PROBE PASS（22 项）**——短篇撑满/覆盖/三面同色、ROOTSET det=852 doc=852 实读、长篇 7 站滚动像素 spread 全 0、横幅三面静止锚 gap=16/lift 未设且静止几何三面逐值等值、横幅在场均匀性绿。修复前同探针 FAIL n=5（单位本体经 §74 红 + det/doc 字段缺失 2 真红；横幅 rect 绝对量法等 3 项为量法伪红，已按跨面相对口径改判并在探针头注留痕）。
- 量法改判留账（probe_measurement 口径）：① 横幅断言初版锁 rect/gap 绝对恒定，实测 box 的 vv 模拟漂移取决于各页 vv 历史、三面漂移时点互异不可比——改判静止锚 + 三面静止等值，滚动段横幅行为归既有 probe_bottom_slot_stack/probe_banner_radius 覆盖（本线实跑 bottom_slot_stack **ALL PASS**、probe_storage_mode **ALL PASS**）；② CSSOM 单位实读在 box WebKit 不成立（computed 已生效而规则不可枚举），单位锁移静态层 §74（与开屏 dvh 负锁同层同法）。
- 回归抽跑定级：probe_root_dim 独立跑在**基线构建（e5a8550d，wasm 与生产逐值一致）上更早红**（① 列表基线 html 期望 rgb(242,242,247) 实得 #DAE3F0），固定构建上红点在其后（②/⑥）——独立跑上下文伪影、非本线引入（本线改动与根色派生零交集，root_dim 亦不读 ROOTSET）；probe_page_transitions 为帧时序探针，抽跑时 tree 被他线构建饱和（load 4.8），基线跑深断言区但带时序红（地标步进 14px>10px），固定构建两跑均冷启 splash 遮挡首击超时——同属负载敏感、与本线改动无因果路径（开屏/启动面未动、wasm +131 B）。两支的判读归批六合流 run_all（静默 tree 上合并跑一次，既定口径）。
- 基线对照构建留置 tree /data/home/work/Moment-base（e5a8550d worktree），本线 worktree /data/home/work/Moment-bgseam。

真机判读法（部署后，用户 iPhone Safari）：

1. 打开《周末看展记录》（或任一短篇），缓慢上滚/下滚多轮：页面下部不再出现横向接缝/背景分割；横幅（若在临时会话）在场时同测。
2. Diag 判读：设置→高级→诊断导出，查 `APP ROOTSET` 行——同一编辑会话内多行 `det=`/`doc=` 应恒定（仅 vv/sy 随滚动变）；若 det 随 vv 同步增减即病灶复活，回滚本线。
3. 对照：列表页/设置页同序列滚动行为与修复前一致（本线未动诸页）。

## 八、体积与影响面

- 改动文件：styles/editor.css（1 规则 + 注记）、src/diag.rs（PROBE_JS 尾加两字段 + 注）、scripts/verify_rustweb.sh（§74）、tests/probe_editor_bg_seam.mjs（新增）、tests/run_all_tests.sh（登记）、TESTING.md（登记行）、本报告。
- 体积：CSS 经 build.rs 加工时剥注释，注记不入产物；diag JS 串增量约百字节级，主 wasm 余量（213,197 B）不构成压力，§8 预算未动（实测值见验证账）。
- 与批六 §72/§73 同仓不同面（手势页/导出打印），无文件交集；与原生三线无交集。

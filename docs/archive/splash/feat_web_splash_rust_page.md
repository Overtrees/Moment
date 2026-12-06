# Web 开屏 Rust 页化 + index 全量 Rust 源化（feat_web_splash_rust_page）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

- 日期：2026-12-02。分支 `feat/web-splash-rust-page`（基线 8c4ab5bc，worktree `Moment-web-splash-rust`）。
- 生产：戳 **478a016dd8**（wasm md5 478a016dd8bebf3f342a40048e9914b9），deployment **6575d856**，verify_live **LIVE == ARCHIVE**（部署专属子域与生产域双核，生产域首核遇边缘传播延迟、约 45s 后一致）。
- 回滚基线：fullbleed 版 dist 已留底 `moment-ab/tools/releases-archive/26181247df-fullbleed-8c4ab5bc`；上一生产归档 `releases/26181247df` 完好。
- **本线不自结案**：自动格全绿（verify 212 项、双探针 ALL PASS、misc 冒烟全绿、负对照三项全红如设计）；真机终判归用户冷启截图（判读表见 §9）。

## 1. 做了什么（一句话形态）

开屏从 index 外壳的静态脸改为 Dioxus 正式页面（首页前的状态，首页同拍挂载于其下）；根背景机制扩为可持渐变，开屏期根 = 渐变、进首页同拍换根色，背景全程只过根机制一只手；静态 theme-color 摘除，开屏期浏览器逐边采样根渐变，claim 落地由应用创建/写入 meta；整个 index 的维护源改为 Rust——index.html 降为构建产物，由工作区内 Rust 生成器 `rust/tools/gen-index`（包名 moment-gen-index）在构建期产出，Python 生成器退役删除。

## 2. 首页结构对账表

开屏页逐项对齐 Web 首页（Dioxus）的既有结构与机制，不另起机制：

| 面 | 首页形态（既有） | 开屏页落点 | 对账 |
|---|---|---|---|
| 背景持有 | 根机制单点：`apply_root_bg` 写 html/body 内联底 + `--mn-root-bg` 镜像，派生 effect 统一调度 | 同一派生 effect 加渐变分支：phase 0 → `apply_root_gradient()`（html 内联 background-image = 渐变常量、background-color = 上边缘衔接值、body 透明）；phase ≥1 → 原 `apply_root_bg`（同拍内联 `background-image:none` 压住渐变 + 分发 theme） | 背景只过根机制一只手；交接同拍（帧探针 convT−exitT = 8/7ms，§8） |
| 内容层 | 页面挂载于根之上，背景不由内容层自带 | 开屏脸（logo/标语/动效）为透明覆盖层，只持内容不持背景；首页在开屏之下同拍挂载（与外壳时代结构同构） | §5 抑制层修正后像素面成立 |
| 页面总容器 | `.page-current`（position/z-index，无自有动画） | phase 0 整层不绘（见 §5），phase 1 恢复与开屏淡出成交叉淡入 | 新增条件样式、单点 |
| 启动顺序 | App 挂载 → 派生 effect 落根 → 持久加载 effect 收尾 | 不变；新增 boot 状态机：splash_phase 0 开屏在场 / 1 退出拍 / 2 卸载；`boot_ready` 由加载 effect 收尾同点置位（全结局，含降级/失败） | 退出 = 动效结束 ∧ boot_ready（splash.rs 退出门 effect） |
| 时序语义 | （外壳时代定案）500ms 静止 + 1s progress、减动效即时退 | 逐值保留：animationend 主通道 + getTiming 镜像兜底 +60ms；减动效 timeline 即时完成、淡出 0ms；`?rescue=1` 记 `phase skip r=rescue` 并即时退 | S5/S5b/S6/S7 相位对账全过 |
| 前景（fg）适配 | 首页无此面 | 外壳时代 `applyFgMode` 逐值移植为一次性 eval 安装（`window.__mnSplashFg` 守卫、画布盒量测、阈值 0.62、锚点 logo(0.5,0.35)/tag(0.5,0.69)、封顶 min(0.72, vw/1200)） | S9/S12d 几何断言全过 |
| Diag | SPLASH 相位经外壳 pending 通道折入 | 改由应用直接记行（show/data/timeline/exit/takeover/end + theme=absent/claimed 实读）；`drain_splash_events` 保留为升级前遗留事件的折入通道（历史兼容，非现行生产者） | 相位时钟同为 performance.now |

## 3. index 承载物归宿表

index 现承载物逐件盘点与归宿（生成器 = `rust/tools/gen-index`，模块 main/vector/numfmt/face/gradient/index_page/shell_css/shell_js）：

| 承载物 | 现形态（8c4ab5bc） | Rust 归宿 | 退役/保留理由 |
|---|---|---|---|
| 开屏脸 markup + 动效 + 退出管理器脚本 | index 内联 div + CSS + JS（约 380 行） | 进应用：`src/splash.rs`（SplashPage 组件）+ `src/splash_art.rs`（生成常量：脸 SVG/渐变/衔接值）+ `styles/splash.css` | 任务定案：开屏 = 正式页面；外壳脸整套退役（§6 grep 证据） |
| 脸 SVG 与渐变数值 | Python 生成器 gen_splash_svg.py 构建期注入 index | 生成器 face/gradient/vector 模块（Rust）同批产出 index 背板段与 splash_art.rs；与 Python 版输出逐字节一致（28,208 B 片段比对通过）、数值验证 Δ=0.0004 ≤ 1 | 生成单源双消费：外壳背板与应用根背景同值 |
| 静态根背板（MN-ROOT-GEN） | 生成器产出的 style + 两枚 theme meta + data-mn-chrome 状态规则 | 生成器 index_page/shell_css 产出：仅 style（html 满高 + background-color 衔接值 + background-image 渐变 + 深色 media 变体） | theme meta 与状态规则随结构退役（§4）；背板 = WASM 未到时的同值预绘，与应用根背景永不换值、只换持有者 |
| 静态 theme-color meta ×2 | index head 内联 | **退役**：产物中缺席（§51 负锁计数 0）；改由应用 claim 时创建/写入（`distribute_theme_color`） | 单值贴不了渐变两端（本案根因）；结构退役见 §4 |
| `__APP_CONFIG__` 注入点 | 部署期手工注入（无标记、靠位置约定） | 生成器定义标记 `<!-- MN-APP-CONFIG:INJECT -->`（head 内 MN-ROOT-GEN 段后）；部署 staging 以线上现行 script 替换标记、核计数 ×1 | 注入合同不变、落点由生成器单源定义；本次部署实测双键各 ×1、标记零残留（键值不入本文） |
| 救援层（看门狗/面板/修复启动） | index 内联 JS/HTML | 生成器 shell_js/shell_css 原始常量（自现行 index 机械逐字节搬运），运行时形态不变（静态 JS/HTML），维护源 = .rs | 红线：行为逐项对账不降（§7）；「文件格式改判」的落点 = 维护源是 Rust |
| SW 注册 / 存储迁移 / 槽位等外壳脚本 | index 内联 JS | 同上：生成器常量逐字节搬运 | 行为不变、源归 Rust |
| index.html 本体 | 手工维护的 HTML 源 | **构建产物**：生成器 --apply 写出（头部带生成横幅）；build.sh 构建前跑 --check 溯源门，不符即停建 | 仓库不再有手写 index 源；§51 生成溯源锁（§8） |
| gen_splash_svg.py | Python 生成器 | **删除**（git rm）；全仓代码面引用清零（历史报告内的旧提及属历史记录、不改） | 生成职责已由 Rust 生成器完全承接 |
| Diag SPLASH pending 键 | 外壳→应用的事件暂存 | 保留为遗留折入通道（diag.rs drain 保留、注释改判为历史通道）；`moment_boot_ok` 保留（看门狗/救援快照的存活信号，与开屏就绪无关——本轮负锁曾误列、查实后摘除并注） | 救援层读面不可退化 |

生成产物尺寸：index.html 42,200 B；src/splash_art.rs 30,062 B。

## 4. theme-color 结构退役与逐边采样考证

- 根因回顾（已实证）：开屏双色的残余不在页面侧——渐变连续，上下带为静态 theme-color #3594F5 的平色 tint（顶带与底带环绕区同为 (54,148,244)，底带与渐变下沿 (21,100,199) 台阶 Δ≈90）；单个 theme-color 在数学上贴不了渐变两端。应用态无缝的原因是 claim 把 theme 写成根色单值；开屏期不存在单值根色。
- 本次结构：静态 meta 摘除后，开屏期文档无 theme-color，浏览器铬面回到逐边采样根画布——根画布即根渐变本体（fullbleed 线已立：根背景单点持 CSS 渐变、cover 在位、无平色垫层/边缘条）。采样源与页面同为一只手所画，不存在第二画者。
- claim 面：单值根色存在时（进首页派生），`apply_root_bg` 在同任务内回读 body 计算底（其输入——html/body 内联与变量——均由同任务先行写定）并创建/写入双 media meta；旧二拍 rAF 分发随 data-mn-chrome 级联退役而失去存在理由，一并删除（理由注于源码）。兜底/refresh 路径对 meta 缺席天然适配（无 meta 即无陈旧值）。
- 帧级帧证（probe_splash_frames）：收敛前 theme 恒缺席、渐变恒在位（themeViol/gradAbsentViol = 0）；收敛与 exit 同拍（Δ≤8ms）；收敛后恒定不散开。S12 实读：开屏期 metas = []、退出后双 meta = 根值 #DAE3F0、深色翻转重分发 = #000000、300ms 复采样恒等。

## 5. 结构修正一则（探针像素实证逼出的真缺陷）

开屏脸透明化后，首页在开屏之下的绘制必须整层抑制，否则：① 首页容器 `.page-enter` 的根色铺底整幅盖住根渐变（S1 角落全测根色）；② 列表卡/玻璃件透过透明脸显形（S10b 底行、S11 网格点压在首页玻璃上测得 (90,90,93)）。抑制手段三选实证：

- `visibility:hidden` 落 `.page-enter`：被标题 h1 的内联 visibility（滚动折叠）按继承语义穿透，头像玻璃仍透脸（元素栈实证）——弃。
- 组 opacity 落 `.page-enter`：其 slideIn 动画播放期（约 280ms）覆盖内联 opacity，开屏初段有漏窗（S12a 实读 0.967）——弃。
- **组 opacity + pointer-events 落 `.page-current`**（页面总容器：无自有动画、子代不可覆盖组不透明、布局与量测不受影响）：全时段成立——采。phase 1 与 claim 同拍恢复，成交叉淡入。锁：verify §51 样式串 + 探针 S12a/S12b（开屏期 `0|none`、退出后 `1|auto`）。

## 6. 退役清单（grep 证据）

- 外壳开屏脸：产物 index 中 `mn-splash` 计数 0（线上实读同为 0）；`#mn-splash` div、管理器脚本、开屏 CSS 段（旧 23–117 行）在生成 index 中不存在（与基线 diff 仅 7 处既定 delta，余部逐字节同）。
- 静态 theme-color：产物与线上均计数 0；§51 缺席负锁在位。
- `data-mn-chrome` 规则与 `__mnChrome` 代码形态：§51 负锁（代码形态口径，散文提及不在此列）。
- `gen_splash_svg.py`：已删除，`git status` 记 D；代码面引用清零。
- DWELL_MS/垫层/边缘条类旧 token：§51 ⑥ 退役面零残留组沿旧全过。

## 7. 救援层行为逐项对账

运行时形态逐字节搬运（生成器常量与基线 index 对应段 diff 为零），行为面由探针守：

| 行为 | 对账 |
|---|---|
| 12s 看门狗（WASM 引导失败出救援条） | S8：中止胶水 JS → 救援条压在静态背板之上在位可点 ✓ |
| 救援面板（?rescue=1 直达、快照、修复启动） | S7：面板在位压顶可点 + 开屏 skip 相位 ✓；§13/§48 既有锁全过 |
| 修复启动（注销 SW + 清 Cache Storage、不动 IDB/LS/OPFS） | 生成段逐字节同基线；verify §13 对账锁全过 |
| 存活信号 moment_boot_ok | 保留（diag.rs 写入、救援脚本读取），与开屏就绪解耦已注 |
| 深色变体 / standalone / SW 更新路径 | S9/S11 深色矩阵全过；SW 戳机制不变（新戳 478a016dd8 由 wasm md5 派生） |

## 8. 断言与验证账

- **verify_rustweb**：ALL PASS（212 项）。§2 五样式模块拼接序加 splash；§21 改判（静态 theme 缺席锁、data-mn-chrome 负锁、外壳字面量计数归零）；§51 整节改判为开屏页化锁（生成溯源 --check 双产物逐字节 + Python 生成器不存在锁 + 结构负锁 + 应用侧要素组 + page-current 抑制样式串 + Diag 遗留通道 + 退役零残留）；§8 预算见下。
- **probe_splash_replica**（真 dist、独立 origin 隔离）：ALL PASS（S1–S12，含新增 page-enter/page-current 两断言与 S12 根结构组）。
- **probe_splash_frames**：双 scheme ALL PASS（convT−exitT = 8/7ms，全部违规计数 0，几何覆盖 95/96 帧）。
- **smoke-rustweb-misc §1**：三断言全过（原始 HTML 无开屏脸、挂载后出现、就绪∧动效后移除）；整本冒烟全绿（见 §10 附记）。
- **负对照**（三项，须红得红）：① REAL_DIST=生产归档跑 frames → 2 FAIL（themeViol 6/10，生产开屏期 theme 在位）；② 同跑 replica → 33 红；③ 生成器 --check 对 8c4ab5bc 版 index → 退出码 1（对新产物为 0）。
- **§8 归因**：同 rustc 1.99.0 口径主 wasm 4,330,474 B，较生产 +85,620 B；段级实测归因：数据段 +35,008（脸 SVG 28,208 自 index 迁入 + splash.css + eval JS 串——全站守恒面：index 同步减约 38KB）+ 代码段 +49,643（SplashPage 与三 effect、apply_root_gradient、distribute_theme_color、派生渐变分支；Dioxus 泛型单态化口径）；预算按先例粒度续加 88KiB → 4,351,223，DIST 未触顶不动。
- **探针量测修正三处**（量测完整性，均带实证）：frames 等待序（挂载前 #mn-splash 不存在、须先等出现再等消失）、frames 审计 off-by-one（收敛帧自计违规——先判收敛再记违规）、Diag 批刷盘竞态（frames 等 end 行落盘、replica 新增 waitPhases 轮询）。另：构建中断曾产出缺 storage-worker 的不完整 dist 而 verify 未 hard-fail（§3 仅在目录存在时查内容）——缺口登记：建议主线给 verify 补 dist 完整性硬锁（storage-worker 在位 + sw.js 引用计数 ≥1），本线未擅改该节口径。

## 9. 数据四维交代

- **实时性**：根背景交接为同任务同拍（派生 effect 单点、帧探针 Δ≤8ms）；开屏相位记行与状态翻转同点；theme 分发由二拍 rAF 改单拍同步回读（输入同任务先行写定，无陈旧窗）。
- **准确性**：渐变/衔接值单源（生成器一份矢量源 → 背板与应用常量双产物、--check 逐字节 + 数值 Δ≤1 双锁）；theme 值 = 落地真值回读（body 计算底），非推测值；开屏期 theme 缺席为结构真值而非占位。
- **完整性**：index 承载物逐件归宿（§3），无一件丢失：救援/SW/迁移/背板逐字节搬运，配置注入落点由标记单义定义、计数 ×1；退役面 grep 零残留；回滚基线双份留底（生产归档 + fullbleed 留底）。
- **可靠性**：生成溯源门前置 build.sh（不符停建）；就绪门全结局置位（含降级/失败，退出有确定性回落）；看门狗/救援在 WASM 全灭时仍独立工作（S8）；部署合同全程（归档→注入核→deploy→verify_live→线上实读）实走通过，边缘传播延迟有部署子域旁证。

## 10. 附记

- misc 冒烟「dark mode card token」期望值漂移修正：现行令牌实测 rgba(32,32,36,0.84)（玻璃透出 16% 定案值），冒烟旧期望 0.86 在生产归档构建上同测亦红——属期望过期、非应用回归；已按实测真值修正并注于该行。
- 构建环境：本机 clang 与 blake3 曾随 VM 系统区重置丢失——clang 以 Swift 工具链 clang-21（自带 wasm-ld）顶替完成带旗标构建、blake3 以 pip 用户区 + PYTHONPATH 补齐；生产构建口径仍钉 rustc 1.99.0。

## 11. 真机判读表（终判归用户冷启截图，本线不自结案）

| 截图读数 | 判读 | 处置 |
|---|---|---|
| 顶带呈渐变上边缘场值（深蓝场）、底带呈渐变下边缘深值（21,100,199 近域），页面渐变连续 | 逐边采样成立、双色全治 | 结案 |
| 上下带仍为 #3594F5 平色 (54,148,244) | 该机型铬面不走逐边采样、仍读某种静态面 | 凭截图回滚至 478a016dd8 前基线（归档完好）后另议——不预设修法 |
| 带色变为其它值（非场值非 #3594F5） | 取色链另有画者 | 凭截图取色定位新画者再定线 |
| 开屏脸/时序/退出任一异常（脸不现、退出卡住、闪根色） | 与自动格结论矛盾 | 以真机为准回滚，Diag SPLASH 相位行（show/data/timeline/exit/takeover/end + theme 面）为第一定因材料 |

# 开屏根页面色改判单色（fix_web_splash_single_color，2026-12-02）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

## 定案

用户 2026-12-02 拍板：**开屏根页面色 = 单色**。与其它页面同一种东西——根页面色是 html/body 持有的一个 background-color，开屏期取开屏的值：

- 浅色单色 **#1462C4**（用户点选，原渐变下端深蓝）；
- 深色单色 **#131315**（同口径取原渐变深端点；**推定值，待用户目检、可一词翻**）。

此前两代形态均已排除、细节见前账：body 两层叠（平色 + CSS 渐变图像层、盒外露平色）见 fix_web_splash_gradient_coverage 前账；SVG 单件承载场 + 根清零（生产戳 ada502f846）被用户 13:32 真机截图否决——fixed 层只盖布局视口，Safari 上下 chrome 区只有根背景向 canvas 传播能到达，根清零后无色可传、呈纯白实心栏。诊断页三变体（splash-diag.html）随用户「现方案排除」作废、未呈用户。

## 构成对账表

| 面 | 旧形态（ada502f846） | 新形态（8b189cccde） | 单源/承载 |
|---|---|---|---|
| 背板根页面色 | 根段（MN-ROOT-GEN）零 background；场在静态 SVG 内 | 根段 body `background-color` 浅 #1462C4、深色 `@media (prefers-color-scheme: dark)` 内 #131315；html 不指定 background（传播门开、color 向 canvas 传播涂满含 chrome 区） | gen-index 自 splash.rs 常量派生、--check 逐值对账 |
| 应用期根页面色 | apply_root_splash 双清零（html/body transparent + image none） | apply_root_splash 单色直写：html/body 内联 background-image:none + background-color = 单色（与 apply_root_bg 单值路径同口径）、--mn-root-bg/--mn-root-rgb 镜像同值 | splash.rs SPLASH_COLOR_LIGHT/DARK |
| 开屏 SVG | 场渐变 defs（双）+ 全幅底矩形（双）+ fg | 只承载 fg（场 defs 与底矩形整套删除；logo 本体渐变是图标本体、保留不动）；背板静态件与运行时件仍逐字节全等 | splash.rs SPLASH_SVG_HTML / gen-index 同生成函数 |
| 色值常量 | SPLASH_GRADIENT_LIGHT/DARK（CSS linear-gradient 串）+ splash_top_color 派生 | SPLASH_COLOR_LIGHT = #1462C4 / SPLASH_COLOR_DARK = #131315（各恰一枚 #RRGGBB） | splash.rs |
| theme-color | 开屏期缺席（根无色可传 = 白栏根源之一面） | 开屏期仍缺席（沿既有结构）；根单色由画布传播承载 chrome 区；claim（交接拍创建/分发 meta）口径不变 | main.rs distribute_theme_color |
| 诊断页 | splash-diag.html 在线（三变体） | 随本次部署下线：文件不在部署内、tools/splash-diag/ 整目录删除；其 URL 现落站点 SPA fallback（与任意不存在页面逐字节同、非诊断页本体） | — |
| 交接拍 | apply_root_bg 同拍接替（不变） | 不变 | main.rs |

退出时序、SplashPage 相位（500ms 静止 + 1s 进程、退出 = 动效结束 ∧ 数据就绪、淡出 260ms）、fg 几何（定尺寸锚、呼吸）一概不动。其它页面颜色一概不动。

## 落码清单

- `rust/apps/web/src/splash.rs`：常量改判（SPLASH_COLOR_*、删 splash_top_color）；apply_root_splash 清零形态 → 单色直写；SPLASH_SVG_HTML 删场 defs 与双底矩形；文件头改判注。
- `rust/tools/gen-index/`：main.rs 根段改产 body 单色（html 只留 height、深浅 media 分工）、--check 改判（单色形态/逐值同/场零在位/渐变与衔接色禁回潮）；face.rs 删场 def 派生；gradient.rs 整文件删除（消费方仅场派生、随场退役零残留）；shell_css.rs 静态件只承载 fg。
- `rust/apps/web/styles/splash.css`：删全部场深浅显示规则、余规则逐值保留。
- `rust/apps/web/src/main.rs`：相位信号 root_was_gradient → root_was_splash 改名（语义随形态）；相关注释改判。
- `scripts/verify_rustweb.sh`：§21 改判（根段单色在位 + html 无 background + 场计数 0）；§51 token 换单色形态；§53 整节改判为「开屏根单色单持有」（见下）。
- 探针：probe_splash_replica 期望模型改单色（删 svgFieldAt 场模型）；probe_splash_frames 的 grad 面改读根单色合规。
- `tools/splash-diag/`：整目录删除。

## 锁与负对照（§53 开屏根单色单持有）

锁面：① 根段单色持有（body 逐值、html 无 background、段内无 background-image、background-color 恰 2 处）；② SVG 无场（splash.rs / index / splash.css 三文件零场形态）；③ 写者形态（直写单色、无 transparent、无字面色码、值只来自常量）；④ 组件层无 background + fixed 视口锚；⑤ 单色形态逐值 + SPLASH_GRADIENT/SPLASH_JOIN 双禁。

负对照（本线实跑）：给 SPLASH_SVG_HTML 加回一场底矩形 → §53 恰红（场形态在位）；根段删浅色 body background-color → §53 恰红（逐值 + 计数两行）；两项恢复后 verify 全绿。

## 四维交代

- **实时性**：三拍同链不变——背板根段首帧持色 → apply_root_splash 挂载同拍直写同值 → apply_root_bg 退出同拍接替根值；无新增异步面、无 TTL/重进依赖。frames 探针双 scheme 实证 exit 前逐帧根单色在位、convT≈exitT（Δ12ms 内）。
- **准确性**：色值单源 = splash.rs 两常量；gen-index --check 根段逐值对账；§53 逐值锁 #1462C4/#131315；探针像素期望即常量逐值（S1 四角 / S9 深色 / S10b 边行列 / S11 全网格，±3/通道）。
- **完整性**：场形态全仓零残留（§53 三文件 + §21 index 计数 0 双锁）；gradient.rs 与 splash-diag 整删、无孤儿消费方（grep 零命中）；其它页面颜色零改动（§21 静息值锁、S12b/c 交接口径实证不变）。
- **可靠性**：负对照两项各恰红、恢复即绿；verify 214 项全绿；双探针 + misc 冒烟全绿；部署双域 LIVE == ARCHIVE 逐值对账（戳 + wasm md5）。

## 验证账

- gen-index --check：逐字节一致 + 根段单色逐值 + SVG 全等（只承载 fg）。
- verify_rustweb.sh：ALL PASS（214 ✓；含 §8 预算：wasm 4,362,956 B ≤ 4,385,049）。
- probe_splash_replica.mjs：ALL PASS（107 ✓；S3 标语白字 vs 单色底对比度量测 5.88:1 参考记录）。
- probe_splash_frames.mjs：ALL PASS（light/dark 双轮，viol 全 0）。
- smoke-rustweb-misc.mjs：全绿、ERRORS none。
- cargo check（wasm32, sqlite-backend）：过（警告为存量）。

## 部署账

- 归档戳 **8b189cccde**（releases/8b189cccde，wasm md5 8b189cccde…）；部署子域 https://c4d34829.canopies-moment.pages.dev；主域 + 子域 verify_live 均 LIVE == ARCHIVE。
- 配置注入：staging 自线上 index 单进程拼接 __APP_CONFIG__（标记零残留、值不落日志），沿既有流程。
- 线上实读：根段浅/深单色在位 ✓；index 场形态计数 0 ✓；静态 theme-color 计数 0 ✓；splash-diag.html 已不在部署（URL 落 SPA fallback、与控制组不存在页面逐字节同）✓。
- 环境备注：本机原缺 clang（build.sh 带旗标构建的 C 侧编译依赖），已 apt 装 llvm-18 补齐——属本机环境缺口、非代码问题。

## 真机判读（终判归用户冷启截图，本线不自结案）

冷启应见：**整屏含上下 chrome 区同为 #1462C4 一色**（无顶带、无底白栏、无中途色阶）、logo/标语在位、退出交接不跳色。深色模式同口径 #131315 为推定值——若目检不合意，一词可翻（只改 splash.rs 一枚常量 + 重走生成/部署链）。

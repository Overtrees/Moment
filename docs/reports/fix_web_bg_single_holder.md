# 开屏相位根页面色单持有 + 渐变端点色码 + 衔接色退役（fix_web_bg_single_holder_splash，2026-12-02）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）

分支 `feat/web-splash-rust-page`，基线 aad7d8f4（单源收拢）。生产戳 **996cbc7cb9**（deployment edb50fc0，LIVE==ARCHIVE 已验）。**不自结案**：开屏上下带终判归用户冷启截图（判读表在 §7）。

## 0. 定性（用户 2026-12-02 确认）

这组渐变色码就是**开屏相位的根页面色**——与其它页面根页面色（纯色）同一种东西、同由 html/body 一处持有。开屏期根页面色的取值 = 这组色码表达的渐变；`apply_root_bg` 体系里开屏相位写根页面色时写的就是它，不另设「开屏背景」概念；退出同拍由首页根页面色（#DAE3F0 或备忘自定义色）接替，同一只手同一处。本线范围只限**开屏相位**：首页/编辑页/卡片/玻璃等其它页面与组件颜色一概未碰（探针回归为证，§5）。

## 1. 普查总表（只圈开屏相位面）

| # | 持有面 | 现状（普查实读） | 处置 |
|---|---|---|---|
| 1 | 生成器背板段（index.html 内联） | `body` 独持 background-color + background-image；`html` 只有 height:100% | 已收敛，保持；底色改上端点派生（§3） |
| 2 | 开屏期根渐变写者 `apply_root_gradient`（splash.rs） | 写 body（image=渐变、color=单色值）、html 内联 transparent 退持有 | 已收敛，保持形态；单色值改 `splash_top_color` 派生（§3） |
| 3 | 开屏根层 `#mn-splash`（splash.css） | 无 background（只有定位/层级） | 已退持有，§53 锁 |
| 4 | 开屏 art 层 `.mn-splash-art` + SPLASH_SVG_HTML | 规则无 background；SVG 无 `<rect` 底矩形（只有 logo/标语路径） | 已退持有，§53 锁 |
| 5 | 脸图 SVG 内 logo 渐变 | 图标本体、非页面背景 | 不在此列、不动 |

结论：开屏相位页面级背景原本即由 html/body 一处持有，本线无新增退役面；工作 = 把该事实锁死（§53）+ 色码改判（§2）+ 衔接色退役（§3）。

## 2. 渐变端点色码改判账

- 浅色：`linear-gradient(-14.2262deg, #1462C4, #3898F8)`；深色：`linear-gradient(-14.1050deg, #131315, #29292B)`。方向角逐值保留现行矢量角（-14.2262° / -14.1050°）。
- 退役：33 段微采样色带串（splash.rs 常量内）与生成器矢量逐段派生（gen-index 的 `grad_css`/`css_gradient`/`css_ramp_at`/`root_gradient_max_delta` 删除）；生成器改自 splash.rs 端点常量派生背板（单源不变，`--check` 断言色码形态：恰 2 枚 `#`、无 `%` 中间站）。
- **视觉偏差账（如实）**：沿渐变轴采样、两端点直线插值 vs 旧 33 段串，最大通道差浅色 **9.38**（s≈0.563 处）、深色 **3.38**。成因：旧 33 段串是原生矢量在 sRGB 空间的非线性采样（中段略深于直线插值），端点与角度逐值不变、偏差只在中段。是否可接受归用户目检（§7 判读含中段观感）。

## 3. 衔接色 SPLASH_JOIN 退役账

- `SPLASH_JOIN_LIGHT #3594F5` / `SPLASH_JOIN_DARK #272729` 两常量删除（splash.rs + gen-index SplashConsts.join 字段 + 背板派生 + 全部消费点）。旧值是 claim/边缘衔接机制的采样近似残留，与端点本就差几位。
- 单色值场合（背板 body background-color、写者底色）一律取**渐变上端点**派生：浅 #3898F8 / 深 #29292B，单点函数 `splash_top_color(grad)`（取渐变串末位 #RRGGBB），不再单独存近似值。
- 残留说明：生产 index 内 `#3594F5` 计数 0；splash.rs 内 `#272729` 仅存于 SPLASH_SVG_HTML 的 logo SVG stop（图标本体、合法），§53 的旧值检查按此限定在 SVG 之前的代码区。

## 4. 锁：§53 开屏相位根页面色单持有锁（verify_rustweb 新增节）

五组断言：①背板段 background 只许 body 规则持有；②写者形态（body 写 image、底色经 splash_top_color 派生、函数段无字面色码、html transparent 退持有）；③splash.css 根层/art 层规则无 background；④SPLASH_SVG_HTML 无 `<rect`；⑤色码形态（两常量各恰 2 枚 `#`、无 `%`）+ `const SPLASH_JOIN` 不存在 + 旧衔接值不在代码区/背板段。§51/§21/build.sh 的 Δ≤1 旧口径 prose 与 JOIN token 同步改判清理；探针 probe_splash_replica 的 S12a 期望改上端点 rgb(56,152,248)。

**负对照三项实证（改坏→恰红→复原→全绿）**：
1. 给 `#mn-splash` 加 `background:#123456` → §53 ③恰红（exit 1）。
2. 给 SPLASH_GRADIENT_LIGHT 加中间站百分比串 → §53 ⑤ + §51 + gen --check 三处红。
3. 复原 `pub const SPLASH_JOIN_LIGHT` → gen --check 恰红（衔接色回潮）。

## 5. 验证账

- `verify_rustweb.sh` 全量 **ALL PASS**（含 §53、§51 改判、§8 预算：wasm 4,364,300→4,363,461 B，−839 B 为渐变串变短+常量删除的本批增量）。
- gen-index `--check` 绿；`--apply` 重生成 index.html 41,131 B。
- 探针回归（证未扰动其它页）：probe_splash_replica ALL PASS（S12a 新期望在位）、probe_splash_frames ALL PASS（同拍收敛 light convT−exitT=14ms / dark 25ms，≤50ms 容差）、smoke-rustweb-misc 全 ✓ ERRORS none。
- 构建环境注记：本机 VM 重置后 cargo/clang 缺失，cargo 经 rustup 1.99.0 恢复、clang 以 Swift 工具链 clang-21 顶替（PATH 注入，未改构建脚本）。

## 6. 部署账

- 归档：`releases/996cbc7cb9`（7,315,658 B，wasm md5 996cbc7cb9ef3cbbd9392577e8198830）；归档轮替按 keep=10 清除最旧 484a669af1；上一生产 b430b1953f 归档留底在册。
- staging 自线上 index 提取 `__APP_CONFIG__` 块注入（双键各 ×1、标记零残留，键值不入本文），staging 用后 shred。
- deploy_api → deployment `https://edb50fc0.canopies-moment.pages.dev`（production）；verify_live 主域+部署子域双 **LIVE == ARCHIVE**。
- 线上实读：body 背板 `background-color:#3898F8` + 端点渐变串在位、深色 #29292B 在位、theme-color 计数 0、config ×1、旧衔接值 #3594F5 计数 0。

## 7. 数据四维交代

- **实时性**：开屏相位根页面色仍由同一只手（背板段 + apply_root_gradient）在挂载同拍写 body，退出同拍由首页根页面色接替，机制未变（frames 探针同拍收敛绿）。
- **准确性**：色码单源 = splash.rs 两常量；生成器背板、写者底色、探针期望全部自该源派生/对账，gen --check + §51/§53 三重锁，无第二色源（衔接色已删）。
- **完整性**：退役面零残留以 grep + §53 ⑤ 为据（SPLASH_JOIN 代码区计数 0、33 段形态计数 0）；其它页面/组件颜色零改动，探针回归全绿为证。
- **可靠性**：§53 带三项负对照实证（改坏恰红）；部署有归档留底（b430 可回滚）与 LIVE==ARCHIVE 双域核对。

## 8. 真机判读表（归用户冷启截图，不自结案）

| 观察 | 判读 |
|---|---|
| 顶带呈上沿场值（近 #3898F8 域）/ 底带呈下沿深值 (21,100,199) 近域 | 带子随根页面色渐变场走 = 本模型下全治 |
| 中段观感与旧版有可感差异 | §2 偏差账（最大 9.38 通道差）所指，归用户裁是否可接受 |
| 带仍为平色 (54,148,246) | 未治——如实记录，不在本线预设修法 |

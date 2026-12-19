# Web 根页面背景统一收敛（fix_web_root_converge）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：现行

2026-12-01 晚。分支 `fix/web-root-converge`（自 `fix/web-splash-safearea`
尖 `8f0da051` 分，已快进并入 S11 锁 `f81c8365`）。触发：用户对深色开
屏截图二次指出顶部与底部仍有平色遮挡带，并问根页面有没有统一收敛、
监听是否在位。上一线把顶带判为宿主领地、网页不可达而不立项，本线按
背景层级模型（根页面在最底层、其颜色是唯一背景色源、上层全引用它）
全面审计收敛，不预设不可达。

## 1. 审计值表（收敛前 → 收敛后）

截图证据（用户 22:17 图，1179×2556，主线 PIL 实测）：顶带恒
(31,31,33) = `#1F1F21`；内容区对角渐变 38→21；底带边角 (30,30,32)；
y≈0.91 处 (0,0,0) 为灵动岛药丸。

| 面 | 收敛前（浅 / 深） | 来源 | 收敛后（浅 / 深） |
|---|---|---|---|
| theme-color meta | `#2379DC` / `#1F1F21` | index.html 手写（原生垫层字面量复刻） | `#3594F5` / `#272729`（生成器上边缘衔接值） |
| html 底 | `#2379DC` / `#1F1F21` | index.html 手写 | `#1564C6` / `#141416`（生成器下边缘衔接值） |
| body 底 | 同 html | 同上 | 同 html |
| `#mn-splash` 底 | 同 html | 同上 | 同 html |
| 开屏 art 渐变本体 | 浅 `#1462C4`(底)→`#3898F8`(顶)；深 `#131315`→`#29292B`（对角轴 userSpace） | 生成器自原生双矢量 JSON | **逐值不变**（本线不动 art、不动时长） |
| overscroll / 视口外带区 | 浏览器按根元素（html）背景绘 → 垫层色 | html 底 | 同 html 新值 |
| 退出后 restChrome | 只改 body + theme-color = 根值 `#DAE3F0`/`#000000`；**html 从不收敛** | 管理器 JS 手写 | html/body/theme-color 三面同值收敛 + 配色翻转监听重派 |
| 应用根（Rust） | `apply_root_bg` 双写 html/body 内联 backgroundColor + `--mn-root-bg` 镜像；根值 = 页面状态纯函数（编辑页 = 该篇 effective_bg、余回落 `--primary-bg` `#DAE3F0`/`#000000`） | 应用侧 | 不动（见 §5 残差登记） |

收敛前的缝（垫层 vs 画布边缘中点值）：深色上边缘应 ≈`#272729` 区、
垫层 `#1F1F21`，缝 ≈8/通道；深色下边缘应 ≈`#141416` 区，缝 ≈11；
浅色垫层 `#2379DC` 甚至不在渐变色域内（渐变 B 通道 196–248、垫层
B=220 居中而 R/G 组合不在边缘色带上）。

**原生垫层角色的辨正**：原生 `MomentSplashHost.swift` 的 uiColor 是
被满幅 ignoresSafeArea 画布盖住的窗口底，从不与异值平带相邻；Web 侧
铬面带（状态栏带按 theme-color 绘、视口外带区按根元素背景绘）才是衔
接面。故 Web 不再复刻垫层字面量，改以画布边缘衔接值收敛——这不是偏
离原生规格，而是同一「无缝」目标在 Web 绘制模型下的等价落法。

## 2. 衔接值定义与残差账

生成器定义（`scripts/gen_splash_svg.py` 单点）：沿画布横边 2001 点采
样背景渐变，逐通道取 midrange（min/max 中点）= 平色带对该边的
minimax 逼近，最大通道偏差即残差下限。

| 衔接值 | 值 | 残差（/通道） | 说明 |
|---|---|---|---|
| 浅上（theme-color） | `#3594F5` | 3.85（G 通道） | 对角渐变在上边缘带水平分量：R 50.3–56.0 / G 144.3–152.0 / B 241.3–248.0，平色不可再低 |
| 浅下（html/body/#mn-splash） | `#1564C6` | 2.17 | |
| 深上（theme-color） | `#272729` | 1.66 | |
| 深下（html/body/#mn-splash） | `#141416` | 1.00 | |

探针 S12b 截图实测缝步进（带值 vs 画布边缘行逐像素最大/均值通道差）：
浅顶 max 4 / mean 2.21、浅底 max 3 / mean 1.34、深顶 max 2 /
mean 0.89、深底 max 1 / mean 0.40——全部 ≤ S11 容差量级（±3 均值口
径 + 边缘抗锯齿余量）。

**底带绘制源的未决分辨（如实标注）**：用户截图底带边角 (30,30,32)
近旧垫层 `#1F1F21`(31,31,33)、非渐变底停 (41,41,43)。旧构建上 html
垫层与 theme-color 恒为同值，底带由谁绘制（html 根背景 vs
theme-color）在旧数据上不可分。本线按任务口径以 html 垫层接下边缘衔
接值落码；收敛后两值已分叉（深 `#141416` vs `#272729`），**部署后用
户截图像素回读即可终局分辨**——若底带读 ≈`#141416` 则 html 口径成
立；若读 ≈`#272729` 则底带亦由 theme-color 绘，下边缘衔接须改挂
theme-color 侧（生成器加一条深/浅第二 meta 或改定义，属一行级跟进）。

## 3. 监听清单（逐个验在位）

| 事件 | 在位 | 收敛动作 |
|---|---|---|
| window resize | ✓（既有） | 管理器 `applyFgMode` 读画布盒重收敛前景几何；探针 S12c 实测竖→横→竖：画布恒覆盖视口、前景变换随画布锚/视口锚切换、横屏 logo 锚 (0.500, 0.350) |
| visualViewport resize | ✓（既有） | 同上（工具栏收展路径） |
| orientationchange | 无显式监听 | 经 resize 覆盖（S12c 的 setViewport 触发 resize 路径实测收敛）；无独立缺口 |
| pageshow | 无 | bfcache 恢复不挂开屏为既有设计、DOM 状态自持；根底色为样式表/内联状态、随页恢复，无需动作 |
| color-scheme 变化 | **收敛前缺口 → 已补** | 开屏在位期：CSS 媒体查询 + meta media 属性 natively 跟随 ✓；退出后：restChrome 写入的内联底/meta 是退出时刻单模快照、无监听——**本线补** `matchMedia('(prefers-color-scheme: dark)')` change 监听，已收敛态（`chromeRested`）下重派 restChrome；探针 S12e 实测翻深/回浅往返三面重收敛 |

另补齐一处同族缺口：restChrome 此前从不写 html 内联底，退出后 html
恒留垫层（浅色 = 亮蓝 `#2379DC` 对应用根 `#DAE3F0`），应用态
overscroll/带区即露此缝——负对照 S12d 在旧码上实测 html 停在
rgb(35,121,220)/rgb(31,31,33) 红，本线三面同写后绿。

## 4. 根治落点

1. **生成器双段单源**（`scripts/gen_splash_svg.py`）：新增
   `MN-ROOT-GEN` 标记段与画布段同管（`--apply`/`--check` 双段、
   `--report` 打印衔接值与残差）；index.html 的 theme-color 双 meta
   与 `html, body, #mn-splash` 垫层规则只存在于生成段内，手写字面量
   退役。画布段 31,514 B 逐字节未动（`--check` 双段一致）。
2. **主样式摘字面量**：`html{}` 规则删除、body/#mn-splash 去
   background 声明、深色块三条 bg 规则删除——垫层只由生成段一处供
   值，后人改 art 停点时衔接值自动跟随。
3. **管理器收敛补全**：restChrome 补 html 内联底（三面同值）+
   `chromeRested` 旗 + schemeMq change 监听（§3）。

## 5. 残差登记（本线范围外）

> **收口注（2026-12-06）**：下列残差已由后续 `feat_web_splash_rust_page`
> （`84b8bd09`）在 `apply_root_bg` 同拍落地 `distribute_theme_color` 消解；
> 编辑页整屏背景亦经 `80998559` 收敛根单源。本节保留本线当时账，不作未决。

应用从不写 theme-color：自定义备忘背景时（编辑页根 = 该篇
effective_bg），theme-color 恒停默认根值，状态栏带与页面根色分叉。
收敛面在 Rust 应用侧（`apply_root_bg` 同点同步 meta），非 index-only
可达，登记另线。

## 6. 断言账

- §21（verify_rustweb）：垫层/theme 期望改指生成器衔接值（自生成段
  提取对账）；回根值计数 2→3 处（html 补写）；ok 行改新口径。
- §51：头注加根收敛面；常量摘旧垫层串、加生成段标记/规则/管理器三
  件（html 补写行、监听注册行、重派行）；负锁加旧垫层**赋值形态**
  四串零残留（SVG stop-color 同值停点不计——`#1F1F21` 仍是深色 logo
  停点、属 art 本体）。
- 探针 `probe_splash_replica` 新增 S12a–e（双模值对账 / 截图缝步进 /
  视口重收敛 / 退出三面 / 配色翻转往返），生成器独立复算同定义对账。
- **负对照**：旧 index（`8f0da051`）+ 新探针 → S12 恰红 8 条（S12a
  双模 ×2 项、S12d 双模 html 未收敛、S12e 双向无监听），S12b 对旧码
  可过（旧垫层缝深色 ≈8–11 仍在 S12b 宽容差内——判别面在 S12a 的逐
  值对账，如实记录）；复原后 ALL PASS。
- verify_rustweb 全量 **ALL PASS**；受影响探针本机复跑：
  probe_splash_replica ALL PASS（3 跑 2 全绿、1 跑仅 S5 时序断言在本
  机节流下抖动红、与本批改动面无关）、probe_bottom_slot_stack ALL
  PASS、probe_secondary_text_aa ALL PASS、probe_launch_readability
  ALL PASS（按其单文件伺服设计口径）。
- 差分零引入：dist 与现行归档 `ba3de34861` 逐文件 diff **仅
  index.html**；index 内 diff 限于生成段、开屏 CSS 底声明摘除、管理
  器 restChrome/监听三处。box 本轮额度耗尽不可用（沿前线账），以本机
  同口径仲裁 + 受影响面全绿替代，box 差分留待额度恢复后补跑。

## 7. 数据四维交代

- 实时性：根底色收敛为事件驱动——退出事件同拍三面收敛、配色翻转事
  件监听即时重派、视口变化既有 resize 链即时重收敛；不靠重进页面。
- 准确性：衔接值由生成器自原生矢量源单点派生、`--check` 逐字节守
  卫手改漂移；探针以独立复算同定义对账，呈现值 = 当前真值。
- 完整性：审计面全覆盖（meta/html/body/覆盖层/应用根/restChrome/
  带区/五监听）；旧垫层字面量赋值形态零残留（负锁）；art 本体与时
  长零改动。
- 可靠性：监听缺失有确定性回落（开屏在位期由样式表媒体查询与 meta
  media 属性原生跟随，JS 监听只补退出后内联快照面）；SPLASH Diag 通
  道不变，收敛决策点（restChrome/scheme 变化）行为由 S12d/S12e 断言
  锁守。

## 8. 部署账

index-only 全流程（2026-12-01 晚）：staging = 归档 `ba3de34861` 副
本、index 换新 dist index 并注入线上现行 `__APP_CONFIG__` 块（自线
上 index 在 shell 内提取、计数 ×1、staging 剥除后与 dist index 逐字
节一致；key 只在 shell 内流转）。基线实证：线上 index 剥配置后与
`8f0da051` 构建 index 逐字节一致，线上→新版 diff 恰 61 行 = 本批改
动集。deploy_api 输出「1 to upload, 28 already present」、
deployment `55d8cbbb`（production）。verify_live：LIVE == ARCHIVE ✓
（sw VERSION 与 wasm md5 仍 `ba3de34861`，生产戳不变）。线上 index
实读：`__APP_CONFIG__` ×1、新值四件（`#3594F5`/`#272729`/`#1564C6`/
`#141416`）与 MN-ROOT-GEN 在位、旧 meta 值两串零残留。线上等价复跑
probe_splash_replica **ALL PASS**（S12 缝步进与本地逐值同：浅顶
max 4 / 浅底 3 / 深顶 2 / 深底 1）。staging 用后 shred 删除。本线未
跑 archive_release（index-only 先例同前两线）。

## 9. 真机终判格（留用户）

- 两模冷启：开屏上下缝目检（顶带与渐变上边缘、底带与下边缘无平色
  台阶感）。
- **底带边角像素回读**：深色冷启截图底带边角读数分辨绘制源
  （≈`#141416` = html 口径成立；≈`#272729` = theme-color 口径、需
  一行级跟进，见 §2）。
- 退出后（应用态）下拉/上滑 overscroll 带区与页面根色无缝；系统配
  色翻转后带区跟随。

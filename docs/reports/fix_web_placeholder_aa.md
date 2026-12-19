# 占位符色可读性根治（fix_web_placeholder_aa，2026-12-01）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：现行

对象：Web 全部占位符色消费面。缘起：次级文字线（fix_web_secondary_text_aa §1）量得 `--color-placeholder #c7c7cc` 压白卡 1.68:1、从未达 AA，系 iOS 系统占位符灰同值复刻，当时按系统蓝钮族同例登记未改；**用户 2026-12-01 18:28 裁定：改**——脱离系统复刻口径、按可读性定值。
方法：量测先行——本机 Chromium headless shell（与 box 同引擎口径）、iPhone 视口 393×852 @DSF 3；探针 `tests/probe_secondary_text_aa.mjs` 本线扩 P 组（P1–P4，已登记 `run_all_tests.sh` / TESTING.md），注入生产四样式表原文级联、以真实类名 + 真实祖先链复刻各消费面，像素采样 + WCAG 公式双口径。结论以探针当次实跑为准，不引全量回归背书（本轮 box 回归环境有系统性红留账）。

## §1 门一 · 普查（修复前实测）

消费面全量（grep 令牌 + `::placeholder` + 占位形态类逐个核）：令牌 `--color-placeholder` 五处（.itc-placeholder、.itc-text:empty::before、.itr-text:empty::before、.ed-line:empty::before、.gallery-empty-tile 色源）、`--color-placeholder-strong` 一处（.export-chevron）；占位形态而走他色两者（.editor-body.show-placeholder::before 走 --text-secondary × opacity、.atomic-placeholder 走 --text-secondary）；真输入 `placeholder` 属性两处（搜索 input、图文 sheet textarea）**无任何作者 `::placeholder` 规则**。

| 面 | 实效底面 | 浅色（修复前） | 深色（修复前） | 判 |
|---|---|---|---|---|
| .ed-line:empty::before（16px 行占位） | 根底 #DAE3F0 / 黑 | **1.30**（像素=公式） | 12.47 | 缺陷（浅） |
| .itc-text:empty::before / .itr-text:empty::before（14px） | 玻璃卡合成底 | **1.46 / 1.57** | 10.20 | 缺陷（浅） |
| .itc-placeholder（13px 正文形态 + 图标） | 玻璃卡合成底 | **1.51**（公式 1.62） | 9.76 | 缺陷（浅） |
| .gallery-empty-label（11px，opacity 0.5 / .alt 0.4） | 玻璃瓦底 | **1.28 / 1.21**（公式；像素因 fg/bg 距离小于采样阈值不可分） | **3.54 / 2.74** | 缺陷（双） |
| .editor-body.show-placeholder::before（16px 编辑器空态引导，--text-secondary × opacity 0.45） | 编辑底 | **1.85** | **2.16** | 缺陷（双） |
| input.glass-search-input ::placeholder（15px） | 玻璃面板 | **4.48**（UA 默认 #757575） | **3.85** | 缺陷（双，未归令牌） |
| textarea.image-text-sheet-editor ::placeholder（16px） | sheet 填充底 | **4.14**（UA 默认） | **3.53** | 缺陷（双，未归令牌） |
| .export-chevron（19px 字形，strong 令牌） | 玻璃浮层 | **1.75**（图形口径 ≥3 亦跌） | 9.89 | 缺陷（浅） |
| .atomic-placeholder（15px，--text-secondary） | 玻璃卡 | 5.84 | 5.98 | 合规（只记） |
| .itr-placeholder 图标（30px SVG，opacity 0.3、继承正文色） | 行卡图半 | ≈1.9（公式） | ≈2.9（公式） | 装饰字形（旁有 itr-text 文字引导），只记不判 |
| .gallery-empty-icon（18px，opacity 0.4/0.3） | 玻璃瓦底 | —（随令牌） | 2.74 | 装饰字形层，只记不判 |

深色层级问题（公式）：旧占位值无深色覆盖，压深底 9.6–12.5，反压深色次级文字（根底 7.31）——**占位比次级正文更醒目、层级倒置**，与浅色跌线同属 proven 缺陷。

同族登记不动：导出 HTML 的 `.media-placeholder`（导出物内嵌样式、继承正文色，非应用令牌面）；自定义背景图面上的占位（.ed-line 等压被面纱图片）底面逐图而变、量法达不到，以根底面为裁定基线（与次级线同口径）。

## §2 门二 · 定性（三组 proven）

1. **令牌本体从未达 AA + 深色无覆盖**：浅色值系系统复刻、定值独立于一切底面改判，压最深实效底（根底）仅 1.30；深色缺覆盖致层级倒置。
2. **opacity 稀释同型再现**（§49 G5 同病）：编辑器空态引导与画廊空态文案以 0.45/0.5/0.4 opacity 二次稀释，实效被乘回线下——文字占位面不该带稀释。
3. **真输入 ::placeholder 零治理**：无作者规则，渲染值由 UA 决定且跨引擎不一（Chromium #757575、WebKit 更浅、Firefox 另带 opacity 稀释），双模式俱跌线且不可锁。

## §3 门三 · 根治（令牌单点，消费面零逐个改色）

- **令牌定值**（tokens.css，注释已登记本次裁定与沿革、旧值字面量零残留）：
  - 浅色 `--color-placeholder #626267`——**与 --text-secondary 有意同值**，论证：AA 地板由最深实效底面（根底 #DAE3F0）决定，#626267 压根底 4.69、其下仅余零裕量薄片，取更弱值即令根底面跌线或裕量归零；占位与已输入正文（--text-main，根底 ≈15+)的层级差仍达数量级，占位语义由空态位置与「随输入即消失」承载、不靠与次级文字的色差（两者从不同时同场同义）。浅色次级灰至此四方单值（--text-secondary / --md-text-muted / 外壳 §48 / --color-placeholder）。
  - 浅色 `--color-placeholder-strong #55555a`（加深一档；唯一消费面 .export-chevron 字形，修复后 7.15）。
  - 深色新增覆盖 `--color-placeholder #8e8e93`——弱于深色次级 #98989d 保层级（同底面逐面弱 0.6–0.9），压深底 4.98–6.44 全达 AA；`--color-placeholder-strong #aeaeb2`（深色 strong 为提亮一档，与浅色加深方向镜像）。
  - 全部实效底面均达 4.5，**无面需动用「纯输入框占位达不到 4.5」的豁免条款**——两处真输入占位经作者规则收敛后浅 5.90/5.45、深 5.44/4.99。
- **稀释退役**（editor.css）：.editor-body.show-placeholder::before 改走 var(--color-placeholder) 并摘 opacity 0.45；.gallery-empty-label 摘 opacity 0.5、.alt 文案规则整条删除（双瓦文案同值；图标 opacity 字形层保留，D-17 注释同步改判）。
- **::placeholder 收敛**（base.css）：新增全局 `input::placeholder, textarea::placeholder { color: var(--color-placeholder); opacity: 1; }`——UA 默认退役，全应用真输入占位同归令牌，opacity 1 防 Firefox 式稀释。

### 复测（修复后探针当次实跑，**ALL PASS**，S 组无回退）
浅色：ed-line 1.30→**4.69**、itc-text 1.46→**5.85**、itr-text 1.57→**5.84**、itc-placeholder 1.51→**6.05**、画廊文案 →**5.85**（双瓦同值）、空态引导 1.85→**4.69**、搜索占位 4.48→**5.90**、sheet 占位 4.14→**5.45**、chevron 1.75→**7.15**。
深色：令牌面 5.04–6.44（逐面弱于次级、层级回正）、画廊文案 3.54/2.74→**5.27**、空态引导 2.16→**6.44**、搜索占位 3.85→**5.44**、sheet 占位 3.53→**4.99**、chevron **8.10**。
只记面：.atomic-placeholder 5.84/5.98 不变；画廊图标字形随令牌层级修正浅 1.81 / 深 1.92（装饰层、文案已承载信息，登记不判）；量法附带修正——采样阈值稀释系数 170→400（0.45/0.5 稀释面合成色距 computed 色达 ~260、旧系数下前景核采空；400 时阈值仍小于各面底色距前景距离、不吞底色，S 组量值逐值不变）。

### 防回归双锁
- 静态：verify_rustweb 新增 **§50**（七项：浅/深四值、与次级有意同值、::placeholder 作者规则、show-placeholder 走令牌且无稀释、画廊文案无稀释且 .alt 文案规则退役、旧值字面量零残留），本机全量 verify §48–§50 全绿、其余红仅 14 项 dist 缺失（fresh worktree 未构建、既有环境项）；变异负对照四组精确转红（浅值压回旧值→值/同值/残留三红、摘深色覆盖→红、文案加回 opacity→红、摘 ::placeholder 规则→红），还原复绿。
- 行为：探针 P1–P4（P4 负对照：:root 压回旧值采样 6.05→1.51 且 ::placeholder computed 随令牌变、清除复绿），已入 run_all / TESTING.md。

## §4 交付状态与判读序

- 本线**未部署**（部署由主线与存储模式线、启动层线、次级文字线统一排序）。分支 `fix/web-placeholder-aa` 自 `fix/web-secondary-text-aa` 尖 c1fb5712 分，提交序：探针扩 P 组 → 根治 + §50 + TESTING 登记 → 本报告。
- 判读序（部署后）：① box/本机对同批构建跑 `probe_secondary_text_aa` ALL PASS（探针读源码样式表，须以组版后源码树运行）；② **真机格（终判）**：iPhone 目检——浅色下搜索框占位、图文 sheet 输入占位、图文卡「长按编辑添加」与空态引导文、画廊空态文案应较旧版明显易读且仍弱于正文；深色下占位应弱于次级文字、不再反压。

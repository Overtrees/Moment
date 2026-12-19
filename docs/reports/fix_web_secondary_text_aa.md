# 应用内次级文字对比度蚀线核查与根治（fix_web_secondary_text_aa，2026-12-01）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：现行

对象：应用内 `--text-secondary` 及同族次级文字令牌的全部消费面（Web）。缘起：启动层可读性线（audit_web_launch_readability §2 注记）提请另核——U4 裁定注释记 `--text-secondary #68686d` 压根底「实算 4.97:1」，同公式在现行根底 `#DAE3F0`（2026-11-28 加深定案）上复算仅 4.28:1。
方法：量测先行——Simular Box "main" Chromium、iPhone 视口 393×852 @DSF 3；探针 `tests/probe_secondary_text_aa.mjs`（已登记 `run_all_tests.sh` / TESTING.md）注入生产四样式表原文（级联序 tokens→base→editor→panels，与 main.rs CSS 拼接同序）、以真实类名 + 真实祖先链复刻各消费面。样式表为生产级联本体，量值即生产量值。结论以探针当次实跑为准，不引全量回归背书（本轮 box 回归环境有系统性红留账）。

## §1 门一 · 普查

### 量法（双口径，互证）
- **computed 口径**：`getComputedStyle` 取前景色 / 字号 / 字重 / opacity，背景按级联合成后以 WCAG 相对亮度公式算对比度。
- **像素口径**：整页截图经 canvas 解码，元素 border-box 内采样——前景核 = 与 computed 前景色 RGB 距离 ≤阈值的像素中值、背景 = 其余像素最大色簇中值。opacity<1 的元素实效前景为合成色、与 computed 色距离随稀释量增长，阈值按 `(1-opacity)` 放宽（首跑 slash 标题 / 深色页脚前景核采空即此因，修量法后复跑正常——量法本身亦在断言覆盖内的实证）。
- 两口径在本轮全部可采点上吻合至 ±0.03（如根底面 4.28 = 4.28、页脚 3.05 ≈ 公式 3.02、eb 面板 2.45 = 2.45）。

### 基准（出处）
WCAG 2.1 AA：正文 ≥4.5:1（§1.4.3）；大字 ≥3:1；状态指示图形 / 控件 ≥3:1（§1.4.11）。项目口径同向（tokens.css U4 注释：浅色次级文字按用户裁定加深达 AA）。

### 消费面普查（grep 55 处 → 按实效底面归组）
`var(--text-secondary)` 消费遍布 base/editor/panels 三样式表与 settings.rs 内联一处、icons.rs 搜索图标描边一处。逐面定底面后归为六组（同组同值，只列代表与量值）：

| 组 | 底面 | 代表消费面 | 浅色（修复前） | 深色 | 判 |
|---|---|---|---|---|---|
| G1 根底/编辑底裸面 | `#DAE3F0`（--primary-bg 与 --color-editor-bg 同值，§21 锁） | .diag-note、.footnotes、.wiki-backlinks-title、.empty-state-sub、.gesture-desc（根底最坏界）、.settings-footer（另见 G5）、settings.rs 天气行次级文 | **4.28**（像素 = 公式） | 7.31 | **缺陷（浅）** |
| G2 白卡 | `--card-bg #fff` | .about-val、.lang-state、设置/回收/诊断卡内行次级文 | 5.54 | 5.93（卡 #1c1c1e） | 合规 |
| G3 玻璃合成底 | 白 0.84 玻璃压根底 ≈ rgb(249,251,253) | .atomic-placeholder、.lkc-subtitle/.lkc-source、.slash-row-subtitle、.backup-modal-msg、.export-*、.diag-* 卡内值、搜索图标描边（图形口径 ≥3） | 5.34–5.35 | 6.23 | 合规 |
| G4 玻璃卡（名义消费、实效覆写） | 同 G3 | .item-meta、.img-text .m | 8.65 | 11.29 | 合规（见下注） |
| G5 opacity 稀释面 | G1 / G3 + opacity 0.8 | .settings-footer（压根底）、.slash-section-heading（压玻璃面板） | **3.05 / 3.76**（像素/公式） | 7.31* / **4.41**（公式） | **缺陷（页脚浅、slash 双）** |
| G6 恒深底错误面板 | `--surface-overlay` rgba(30,30,34,.92) 合成 ≈ rgb(45,46,50)（浅模式）/ rgb(28,28,31)（深模式） | .eb-clear、.eb-entry-meta（--text-secondary）、.eb-entry-stack（--color-stack-text） | **2.45 / 2.36** | 5.92 / **2.96** | **缺陷（meta 浅、stack 双）** |

\* 深色页脚：token 深色值 #98989d 经 0.8 稀释压黑底公式 4.96、修复后像素实测 7.31（稀释退役后）。
注（G4）：base.css:367 另有规则将 `.item-meta`、`.img-text .m` 等六类覆为 `--glass-label-color`（#48494F / 深 #D1D1D6），级联实效不消费 --text-secondary——line 184/201 的令牌声明为被覆写面，量值以实效前景计（8.65 / 11.29 合规）。本线不动该覆写关系（属玻璃标签口径、非蚀线面）。

### 同族令牌附带核查（同型风险）
- `--md-text-muted #626267`：压根底 4.69、白卡 6.07、玻璃 5.85、code 底 5.52——全底面合规（其定值晚于/独立于根底改判，未被蚀）。
- `--glass-label-color #48494F`：压根底 6.93、玻璃 8.65——合规。
- `--color-stack-text #666`：唯一消费面即 G6 的 .eb-entry-stack（根底 4.44 为无消费的纸面值）——实效面缺陷已并入 G6 根治；全局值不动（见 §3）。
- `--color-placeholder #c7c7cc` / `-strong #c0c0c6`：压白卡 1.68 / 玻璃 1.62（像素 .itc-placeholder 1.61）——**非底色加深所蚀**：该值在加深前的任何浅底面上同样约 1.3–1.8，从未达 AA；系 iOS 系统占位符灰的同值复刻（令牌名即 placeholder），定值独立于 2026-11-28 改判。按启动层线系统蓝钮族同例（§13(v) 同值复刻既有口径）**登记提请、本线不改**；其中最具正文形态者为 .itc-placeholder（空图文卡引导文 13px）与 .gallery-empty-tile，是否调整属设计裁定，数值在此明列不藏。
- `--color-icon-muted #8A9BB0`：恐龙/头像线稿装饰图形（启动线已豁免同值），压玻璃 2.74——装饰登记不判。
- `.row-chevron`（opacity 0.45 字形）、`.lkc-source-dot`（opacity 0.4 装饰点）、`.editor-body.show-placeholder::before`（opacity 0.45 编辑器空态 ghost 提示，公式 ≈1.8，占位同族）：装饰/占位口径，只记不判。
- 导出 HTML 回退 CSS（export.rs）以系统色 `GrayText` 映射 --text-secondary：系统色由渲染端 UA 决定，非应用令牌面，登记不动。
- 自定义背景图面：次级文字压被面纱处理后的图片，底面随图片与自适应面纱（BG170 采样映射）逐图而变，无固定量值——**量法达不到**，以根底令牌面为裁定基线登记。

## §2 门二 · 定性

### proven 缺陷（三组，同归「AA 口径在消费侧被蚀」）
1. **令牌本体蚀线（G1）**：`--text-secondary #68686d` 压现行根底 4.28:1 < 4.5。U4 所记 4.97 与本线同公式对 U4 白底值 5.54 逐值复现互证——4.97 确系底色加深前实算，2026-11-28 根底改判时令牌未随动。旁证坐实。
2. **恒深底面板误用浅色令牌（G6）**：.eb-panel 双模式恒深底，其内次级文字却消费随模式切换的全局令牌——浅色模式下 meta/clear 2.45；--color-stack-text 无深色变体、双模式 2.36/2.96。面板底色不随模式、令牌随模式，是此组的结构性成因。
3. **opacity 稀释（G5）**：.settings-footer 与 .slash-section-heading 以 opacity 0.8 在消费面二次稀释令牌，U4 的 AA 加深在该两面被乘回线下（3.05/3.76；深色 slash 4.41 同跌）。

### 合规
G2、G3、G4 全组；深色模式除 G6-stack 与 G5-slash 外全部量测点；--md-text-muted、--glass-label-color 两同族令牌全底面。

## §3 门三 · 根治（令牌单点，消费面零逐个改色）

- **令牌再加深**（tokens.css）：浅色 `--text-secondary #68686d → #626267`。取值依据：压根底 4.69（裕量 0.19，高于 U4 曾出货的 4.54 档）、白卡 6.07、玻璃 5.85、code 底 5.52，全实测底面达标；且与 `--md-text-muted` 及外壳启动层 §48 定值（#626267）**三方同值**——全局浅色次级灰收敛为单值。U4 注释已续记本次改判与复算链。深色 `--text-secondary #98989d` 压根底 7.31 达标，逐值不动。
- **深底面板作用域收口**（base.css `.eb-panel`）：作用域内重定义 `--text-secondary: #98989d`（面板合成底 浅 4.72 / 深 5.92）与 `--color-stack-text: #aeaeb2`（6.13 / 7.69）——面板内全部消费面（含 .eb-clear）随作用域一次达标，不逐元素改色；`--color-stack-text` 全局值 #666 不动（其唯一消费面即此面板，由作用域值覆盖，§49 锁此分工防误改全局）。
- **opacity 稀释退役**（panels.css `.settings-footer`、editor.css `.slash-section-heading`）：摘除 `opacity: 0.8`，实效色回归令牌单点（页脚 3.05→4.69、slash 标题 3.76→5.84 浅 / 4.41→6.23 深）。两规则的边框/字距等其余值逐值不变（slash 标题 border-top 为 --border-color 5% 淡线，稀释退役后变化在量化噪声内）。
- **§48 对账**：§48 锁的是外壳 index.html 字面量 #626267（countdown/spinner/快照标题），与本线令牌**同值不同面**——本线落码后三方（令牌 / --md-text-muted / 外壳字面量）同值，§48 断言逐项仍绿、**无需随动**；其注释中「--text-secondary #68686D 压现行底仅 4.28、故不取」的取舍理由随本线令牌加深而消解（外壳若日后改走令牌同值即 #626267 本值），登记在此备考。

### 复测（修复后探针当次实跑，**ALL PASS**）
浅色：G1 四面 4.28→**4.69**；G2 白卡 5.54→**6.07**；G3 玻璃 5.34→**5.85**；G6 meta 2.45→**4.72**、stack 2.36→**6.13**、clear 同 4.72；G5 页脚 3.05→**4.69**、slash 标题 →**5.84**。深色：全点 ≥5.92（stack 2.96→**7.69**、slash 标题 →**6.23**），深色全局值逐值未动面（G1 7.31 等）与修复前同值。

### 防回归双锁
- 静态：verify_rustweb 新增 **§49**（六项：令牌浅/深值、md-muted 三方同值、stack 全局值分工、.eb-panel 作用域双值、两处 opacity 禁回潮），本机实跑绿；变异负对照三组精确转红（令牌压回 #68686d → §49 红字指名；摘面板 stack 作用域 → 红；页脚加回 opacity → 红），还原后复绿。本机 verify 其余红仅 14 项 dist 缺失（fresh worktree 未构建、与本批无关的既有环境项，同启动层线本地状态）。
- 行为：`probe_secondary_text_aa` S1–S5 像素断言 + 双负对照（:root 压回旧值须 <4.5 且降幅 ≥0.3、面板作用域压回须 <4.5、清除后双双复绿），已入 `run_all_tests.sh` 与 TESTING.md。

## §4 交付状态与判读序

- 本线**未部署**（部署由主线与存储模式线、启动层线统一排序）。分支 `fix/web-secondary-text-aa` 已提交推送：4749ad5e（探针）→ 5311ad46（根治 + §49 + 登记，报告随续笔）。
- 判读序（部署后）：① box 跑 `probe_secondary_text_aa` 对线上同批构建 ALL PASS（探针读源码样式表，须以组版后的源码树运行）；② **真机格（终判）**：iPhone 目检——设置页脚注、诊断页说明、编辑器空态说明在浅色下应较旧版明显易读；错误面板（需触发错误徽章才可见）内 meta/stack 文字清晰；③ 占位符同族（§1 登记项）是否调整，等主线/用户裁定后另行立项。

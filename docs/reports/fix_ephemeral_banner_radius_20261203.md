# Web 横幅圆角与卡面同令牌（fix_ephemeral_banner_radius_20261203）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：现行

状态：已落码 + 本线定向验证全绿（2026-12-03）；未部署，按「验证合并跑」口径随下一轮 Web 合流批一次全量后上线。

分支 `fix/ephemeral-banner-radius`，基点 = 生产分支 `feat/web-splash-rust-page` 尖 `02cb8663`（生产戳 e54f17480d 对应树）。

## 一、缘起与定因

用户 2026-12-03 20:08 真机截图提问：首页中部「无痕/临时会话」黄色边框提示条的圆角是不是有问题——红箭指向其右上角，对比上下备忘卡的胶囊圆角，该条圆角明显更小、不同心。逐项回码 + 截图像素量测，定因成立：

**证据（proven）**

1. **组件与文案键**：该条为 `.storage-readonly-banner`（`src/main.rs` 两渲染点共用一 class）：只读降级横幅（dual 硬失败）、只读打开横幅（占用态，含接管重开钮）、会话横幅两支（`storage.ephemeral_banner` = 无痕/临时会话、`storage.session_banner` = 一般不可用）。截图中为 ephemeral 支。
2. **数值面**：横幅 `border-radius: 28px` 为**裸值**（styles/panels.css 唯一规则），未走令牌；卡面 `.list-item` / `.swipe-wrapper` / `.img-card` 走 `var(--radius-32)`（tokens.css `--radius-32: 32px`）。名义差 4px。
3. **几何面（用户截图量测）**：横幅 bbox 360×63.3pt；其右下角像素剖面圆拟合 R=80px≈26.7pt（MSE 0.73，纯圆吻合，即 CSS 28px 的渲染实值，JPEG/AA 偏小约 1.3pt）；卡（装修踩坑清单，61pt 高）弧拟合 ≈30-32pt 且 32 ≈ 半高、实效胶囊。横幅高 63.3pt、28 < 半高 31.7 → 留约 7pt 直边段，呈「圆角矩形」混在胶囊卡之间——观感差的主因是形状族不同，不只是 4px 数值差。
4. **同病面普查**：四支横幅共用同一 class、一处规则——一处即全覆盖，无第二处。同槽（底部槽位）其余三者不构成同病：`.backup-toast` 走 `var(--radius-28)` 令牌、单行高约 50px；`#mn-swupd` / `#mn-rescue-bar` 为 index.html 外壳层自包含裸值 28px（救援层独立性设计）、单行高约 48px——三者 28 均 ≥ 半高、实效胶囊，且槽位协调器注释明定「上层三者的样式与行为一律不动」，不在本线面。`.multi-bar` 同理（`var(--radius-28)`、单行）。

## 二、修复

按全局样式规矩从根归一，不在消费方打补丁、不写裸值：

- `styles/panels.css`：`.storage-readonly-banner` 的 `border-radius: 28px` → `var(--radius-32)`，与卡面同一令牌单源；四支横幅随 class 一并归一。规则头注释同步改判（记明旧 28 口径的来历与本次改判依据）。
- `rust/tools/gen-index/src/shell_js.rs` + 重生成 `index.html`：底部槽位协调器注释中「圆角 28px」的族描述已不实（横幅不再属 28 族），删该短语；`cargo run -p moment-gen-index -- --check` 逐字节一致绿（index.html 为生成产物，禁手改，diff 恰注释 2 行）。

修复后横幅在两行高（≈65px）与单行高（≈44px）下 32 均 ≥ 半高，与卡面同归胶囊族。

## 三、验证（本线定向）

- **源级锁（新）**：verify_rustweb 新增 **§63**——横幅 `border-radius == var(--radius-32)` 且规则内无裸 px 圆角 + 卡面 `.list-item` 同令牌 + 令牌本体 32px 在位。落码前对旧树实跑恰红两项（横幅未走令牌、规则内有裸值），落码后绿。
- **几何探针（新）**：`tests/probe_banner_radius.mjs`（已登记 run_all 名单）——按生产 concat 序挂载源树真实 styles 五件、按生产 DOM 同构挂卡与横幅，Chromium（DSF3、深色）实测：
  - 修复前：横幅 computed 28px ≠ 卡 32px、直边段 9.0px、像素弧拟合 27 vs 卡 31.7，五红。
  - 修复后 **ALL PASS**：四角 computed 与卡逐角相等（32px）；直边段 1.0px（同高旧值 9.0）；像素弧拟合横幅 31 ≈ 卡 31.7（差 ≤3）；负对照（同 class 内联压回 28px）computed/直边段 9.0/弧拟合 27 三项均被量法判异，证断言咬得住缺陷本体。
  - 量法留账：直边段断言初版用 offsetHeight 整数高得伪 1px、且初版阈值（≤0.6）严于机制本体（卡自身高 75 时直边段亦 11px）——已改判为「同高对照」口径（修复态 ≤1.5 且较同高旧值改善 ≥5），判据对齐机制不断言绝对胶囊。
- **verify_rustweb 全量（源级）**：本线后与基线（stash 对照）红项集合逐行 identical——14 红全为本工作树无 dist 构建产物的既存环境项（dist 缺失族），非本线引入；§47（槽位让位，bottom 公式未动）、§51（gen-index 逐字节）、§61/§62（横幅消费面）等相关节全绿。
- **未跑**：run_all 全量与 dist 构建、部署——按合并跑口径归下一轮 Web 合流批；`probe_bottom_slot_stack`（需 dist 服务）同批覆盖，其所锁 bottom 公式本线未动、§47 源级锁已绿。

## 四、四维交代

- 实时性：纯 CSS 令牌改指，随下一部署即时生效，无缓存/派生态。
- 准确性：computed 与像素拟合双口径实测修复态 = 卡面同值（32px / 弧 31≈31.7），呈现即真值。
- 完整性：四支横幅共用 class 一处归一、无遗漏支；槽内其余三者经普查判非同病且有「样式不动」明定，不顺手改动；index.html 经生成器重出、无手改残留。
- 可靠性：§63 源级锁（带修复前恰红负对照）+ 探针三层断言（含旧值负对照）双守；令牌本体由 §63(iii) 锚定，令牌改值将同节报警。

## 五、待合流提示

合流时注意：本线动了 `scripts/verify_rustweb.sh`（尾部加 §63）、`tests/run_all_tests.sh`（探针名单 +1）、gen-index 源与 index.html（注释 2 行）——若他线同动这些文件，按并集对账、节号 §63 勿与新节撞号。

## 六、合流与部署账（2026-12-03 三轮批回填）

- 合流：本线 5728a9f4 快进合入 deploy/web-merge-batch3-20261203（基点生产尖 02cb8663），§63 与长按线 §64 在 verify_rustweb.sh 尾部双节并存、无撞号。
- 全量：合流树 run_all 一次跑——verify_rustweb ALL PASS（§63 在位）；probe_banner_radius 在合流树与生产域各 ALL PASS 一次。
- 部署：随三轮批上线，生产戳 ac9654c792（前戳 e54f17480d），终局报告见 docs/archive/deploy-web/deploy_web_merge_batch3_20261203.md。

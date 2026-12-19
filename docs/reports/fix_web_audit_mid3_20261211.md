# 体检修复线2 Web 中三项（2026-12-11）

> 状态：证据 · 分支 `fix/web-audit-mid3`（基线 main `4a3e1b01`，独立 worktree 未合 main）
> 结论状态：历史证据
> 来源：`editor_full_audit_20261211.md` 中三项 + 分面3 `audit_editor_web_20261211.md` A1
> + 分面行内 A1/A2；用户 12:54 裁定原子子编辑取最优形态与 iOS 连贯一致。
> 验证层级：本机真浏览器 Chromium（+表格 WebKit）跑本地 dist
> `moment-web-6ef0eac78b`，非生产、非真机终判。截图
> `~/workspace/your_files/editor-audit-web-mid3/`（01 kv 折行 / 02 子编辑浮层）。

## ① 表格回车宽屏失焦提前提交

- 复现：审计 dist `moment-web-8744da10ef` 跑 `probe_table_enter_chip`
  chromium 1440 前置代码块确定性红（源码态消失转渲染，SRC null）。
- 定因：数据行回车加行派发 input 同步模型后重渲（spread 双栏+代码块
  在册）把焦点元素摘除/移位，activeElement 落 BODY，focusout
  commit-leave 延后复核误判真离开 → focus-transfer-leave 提前提交；
  WebKit 同场景空行回车落 BODY 无效。
- 修复（机制复用不打补丁）：留编辑态回车三臂（table-row / next-item /
  围栏续行）统一经 `mdArmStayFocus` 以回车后光标源码偏移武装既有
  落点守卫 `__mnFocusAtMount`（M9/批七站立机制）——目标被重挂载即对
  新节点重落焦点+光标，用户按键/点按/组字/焦点转他块即撤防，不抢
  焦点；延后复核见焦点回本块自然取消提交。Diag 记武装决策行。
- 复验：`probe_table_enter_chip` chromium+webkit 双绿（新增断言
  「加行后焦点回本块不落 BODY」ae=tc-tail、anchorIn=true；原行第二格/
  新空行/空行提交渲染全过）。负对照回归 `probe_md_blur_commit` 33✓
  （焦点转移真离开仍提交）、`probe_char_md_transitions` 27✓、
  `probe_md_bistate` 28✓——守卫不误伤失焦提交与竖向布局交互。

## ② 长键值 chip 横溢裁切

- 复现：45 字合法上限 chip 在 393 视口宽 417.33px、右缘 435.33、
  scrollWidth 437>393（新探针红账与审计实测逐值同）。
- 修复：`code.mn-kv-chip` 去 `nowrap` 无封顶，改
  `max-width:calc(100% - 4px)` + `white-space:normal` +
  `overflow-wrap:anywhere`，与原子面封顶折行同口径、令牌不变。
  取舍：折行保全文，优于截断丢信息；短 chip 恒单行不受影响。
- 复验：长 chip 357×44.31px 面内折两行、右缘 375、scrollWidth=393、
  全文在；负对照短 chip 118.38×26.66 单行。`probe_substitute` 8✓
  （内距/光学居中账不变）。

## ③ 原子子编辑裸 textarea → 与 iOS 同规浮层

- 复现：无标题/aria/双钮、触屏无取消、left 无右界钳制右溢（新探针红账）。
- 形态取舍（用户裁定最优形态）：与 iOS `atomEditPanel` 同序同规——
  标题认型（slash.quote/callout/code_block）→ callout 五变体 chip
  （callout.* 语言键，选中 accent 胶囊）→ 编辑区 → 取消/保存双钮
  （action.cancel/save）；容器走 Web 斜杠面板玻璃面（glass-overlay
  令牌、radius-22、内距 12 与 iOS 同值），标题/双钮复用
  `slash-link-*` 单源（76×44 胶囊与链接表单/iOS 同规），编辑区对齐
  iOS minHeight 72/圆角 10/fillSubtle，短代码等宽。文案桥装载时由
  Rust 按当前语言注入 `window.__mnAtomLabels`（同 seed 文机制），
  桥内不手写第二份。变体切换经 `atomEdit` op 增 `calloutType`
  （五变体白名单、外值忽略保原变体），补齐审计 A2 的 Web 变体缺口。
- 路径完整性：确认 = 保存钮/Enter/失焦离开浮层；取消 = 取消钮/Esc
  （触屏可达）。双钮/chip `pointerdown` 压焦点转移，取消点击不被
  textarea 失焦提交抢走（触屏 tap 不落焦竞速同压）；焦点在浮层内
  不触发失焦提交。几何：宽夹 [220,420] 再钳 vw-16、left 钳
  [8, vw-宽-8]、底溢翻原子上方再钳视口、高封顶 100dvh-16 内滚。
- 量测（393×852，行中右部 callout 原子）：浮层 left 165 / right 385
  （右距 8）/ top 342.66 / bottom 602.66，全钳入视口；取消/保存钮
  高 44、变体 chip 高 32（与 iOS 44pt/32pt 同值）。
- 复验：新探针 `probe_web_audit_mid3` 18✓（取消 tap 原文不变、
  保存 tap 新文落面、Esc 不变、换变体保存落 warning 面、换变体取消
  不变负对照、零 pageerror），已登记 l1_manifest nightly/L2/behavior；
  `probe_inline_atom_web` 13 项、`probe_inline_code_atom_web` 14 项
  全绿（Enter/Shift+Enter 提交旧路径不误伤）。

## 门禁与体积

- `scripts/verify_rustweb.sh` ALL PASS（235✓，含 §97 新增
  mn-atom-editor-wrap/mn-atom-variants/__mnAtomLabels 针脚）。
- wasm 实测 4,703,559 B（基线 4,693,388，+10,171 归因浮层桥
  JS/CSS/语言键注入+变体 dispatch+落点守卫武装+kv 封顶），
  §8 预算按实测+3,000 同笔续更注归因，合流后按合流实测再续。
- 未验：真机 Safari/触屏双击手感与系统键盘顶起浮层几何（本机
  Chromium hasTouch tap 路径已验取消/保存/chip）、生产域。
  全量门禁按口径合流后统一跑，本线只跑定向切片。

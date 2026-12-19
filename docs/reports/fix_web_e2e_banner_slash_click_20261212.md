# Web 端到端双横幅 + 斜杠点按定因修复（2026-12-12）

> 状态：证据层历史记录 · 适用端 Web ·
> 最近核对 2026-12-12 · 基线 a974e6c3（main）·
> 分支 fix/web-e2e-banner-slash-click（未合 main）
> 结论状态：现行
触发：2026-12-12 08:20–08:25 云浏览器生产域（戳
`7e2950f68c`）端到端六项全过，两异常：① 搜索输入后
「新版本可用」+「应用似乎没有响应」双横幅同现，应用
实际响应正常；② 斜杠菜单点「待办」只高亮不插入，
回车才插入。

## 定因

### ① 双横幅：两条独立机制同窗

- 「新版本可用」：SW 更新装好出提示本身是设计行为
  （长开页面跑旧版须告知）；但首装竞态可误报——旧判据
  「installed 时 controller 非空 = 更新」，claim 先于
  installed 状态事件到达时首装被误判更新。WebKit 新档
  本地实测首装出条一次（t=1649ms），非必现。
- 「应用似乎没有响应」：救援看门狗旧口径固定加载
  +12s 查 boot_ok（diag::init 后 2s 写）是否变化。
  慢网/更新下载竞争下 wasm 迟到，init 晚于加载 +10s
  时健康启动也被判死。本地慢启复现（对生产戳归档、
  wasm 延迟 11s）：救援条 12.1s 弹出，此时列表已渲染、
  搜索可用，14.1s 自撤。云端同窗还有 SW 更新下载，
  与慢冷启同因叠加，故双条同现。

### ② 斜杠点按：本地未复现，激活押 click 的脆弱面

本地桌面视口对生产戳归档，Chromium 与 WebKit 真鼠标
序列（move/down/up）点待办均直接插入、事件串完整
（pointerdown→pointerup→click→focusin 新段）；半截行
（顶/底边裁切）变体亦插入。云端合成点按 click 未达
onclick 的确切原因未取得（证据层级：云浏览器单次
观察，无事件串）。结构脆弱面成立：行 pointerdown 已
preventDefault 保焦，兼容 click 是否派发随引擎而异，
菜单激活单押 click 一条路。

## 修复

- 看门狗进度锚定截止（不加长阈值）：boot 标记两段，
  init 段 diag::init 收尾即写（推进证据），ready 段
  init 后 2s 存活闭包写；外壳 1s 轮询，判死截止 =
  init 时刻 +12s（无 init 段为加载 +12s），ready 即
  停表撤条；条已出后 init 段迟到且截止延后 → 撤条
  记 `watchdog progress`。真死两路仍出条：init 前死
  加载 +12s、init 后死 init +12s。旧版 {t} 无段名值
  变化按 ready 兼容（更新交接期）。
- SW 更新提示判据改加载时证据：加载时已被旧代控制，
  或 register/updatefound 时已有与新 worker 不同的
  active 旧代，才是真更新；首装 installed 不出提示。
  长开页面首装 claim 后再遇新代照常出提示。
- 斜杠行激活单点移 pointerup：同行按下抬起、位移
  ≤10px、时长 ≤600ms 即合成 click 套用（Dioxus
  onclick 入口不变），紧随原生 click 同行 500ms 内
  去重防二次套用；面板内拖滚/pointercancel 不激活；
  键盘 Enter 与程序化 click 路不变。Diag 记
  `slash row pointerup apply act=`。

## 验证（本地 dist，本机 Chromium，非整档非真机）

新探针 `tests/probe_e2e_banner_slash.mjs`（manifest
nightly L2）对新构建 dist（wasm 4,732,711 B）全绿：
慢启 11s 搜索命中且全程不出救援条、ready 段落定；
真死（wasm 404）救援条 12.6s 出现；首装无新版本
提示；点按待办恰插入一次、拖移释放不插入、方向键
+回车套用选中项。负对照：同探针对旧生产戳归档
`7e2950f68c` 慢启救援条 12.1s 弹出判红（修复前
签名复现）。

未验：生产域端到端复测（待合流部署后云浏览器）、
真机 Safari 点按/慢网、整档 verify_live（合流统一跑）。

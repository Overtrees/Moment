# Web 更新条黄色描边框根治 — 底部槽位让位（fix/web-swupd-frame）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：现行

用户 2026-12-01 16:37 真机截图实报：Web 首页底部「新版本可用 /
点击更新」更新条之外还被一圈细的黄/金色圆角描边包裹（描边比条本
体略大一圈）。本批查清并根治，已部署上线。分支
`fix/web-swupd-frame` @ `4e468d3e`（基点 = 天气注入批 `e544016e`）。

注记：本线前一棒已完成定因、落码与探针，但无报告无提交即终止；
本棒接手时先逐文件审完未提交 diff 与新探针全文、重建结论并全量
复验后才提交，下述账目均为本棒实测。

## 一 · 定因（证据分级）

**黄框本体 = 只读/会话横幅的警告橙边框，自更新条背后露出的顶边
与上圆角（proven）。**

- 底部同槽位共有四个占用者，几何全同（`left/right:
  max(16px, env)`、`bottom: env + 16px`、圆角 28px）：应用只读/
  会话横幅 `.storage-readonly-banner`（z 3900、常驻、
  `border: 0.5px solid var(--color-warning)`，`--color-warning`
  = `#ff9500`）、应用 toast `.backup-toast`（z 5000）、外壳更新
  条 `#mn-swupd`（z 6000）、外壳救援条 `#mn-rescue-bar`
  （z 6001）。四者原本**零叠放协调**（源码构造可证）。
- 横幅文案两行时实测高 65px，大于更新条 58px、toast 50px；
  同底锚叠加时，横幅高出部分自上层条背后露出——其警告橙边框的
  顶边与上圆角恰呈一圈外框，与用户截图形态逐项吻合（截图量测
  横幅顶边高出更新条约 7pt；box 实测 65 − 58 = 7px）。
- 复现自证：探针负对照把横幅 bottom 人为压回旧公式后，更新条
  border-box 外扩 3px 环带内扫出 **222 个警告橙像素**（黄框复
  现）；修复形态下同环带为 **0**。缺陷本体即此圈像素，非更新
  条自身样式问题（更新条无边框，其样式逐值未动）。

## 二 · 根治（横幅恒让位，单点协调）

- `panels.css`：横幅 `bottom` 末项加消费
  `var(--mn-bottom-slot-lift, 0px)`——变量缺省 0，横幅独处时
  底距与原口径逐值相同（探针 ① 实测 gap == inset+16）。
- `index.html`：新增外壳「底部槽位协调器」脚本（与 Dioxus 应
  用解耦、应用未挂载时也成立）：实测在场上层占用者
  （`.backup-toast` / `#mn-swupd` / `#mn-rescue-bar`）的最大
  `offsetHeight` + 8px 间隙，写入 `:root` 的
  `--mn-bottom-slot-lift`；无上层占用时清零。横幅整条上移至最
  顶占用者之上 8px，四者零重叠。上层三者的样式与行为一律未
  动（探针 ② 实测其落定间隙仍 == inset+16）。
- 量测口径：`offsetHeight` 与进场 transform 无关、动画期即落
  定高；在场/身份变化走 MutationObserver、高度变化走
  ResizeObserver；在场签名未变时不读布局，防应用重演期反复强
  制回流。
- 同病普查：救援条、toast 与横幅的同槽关系由同一协调器统一
  覆盖（探针 ②b/②c 实测救援条、toast+更新条同场均让位正
  确），无第二处同型外框。

## 三 · 断言与复验

- **静态锁**：`verify_rustweb.sh` 新增 §47——(i) 横幅 bottom 公
  式 == env + 16px + var(--mn-bottom-slot-lift, 0px)；(ii) 协调
  器在位（变量写入/清零 + 三占用者选择器 +
  MutationObserver/ResizeObserver）；(iii) 变量消费面恰一处。
  本机全量 `verify_rustweb.sh` **ALL PASS**（§1–§47）。
- **行为探针** `tests/probe_bottom_slot_stack.mjs`（已登记
  `run_all_tests.sh` 与 TESTING.md）：inset=34 一档锁 19 项——
  独处原口径、任一/多个上层占用者在场时让位量 == 最大高+8、
  横幅与占用者零重叠、环带橙像素为零、占用者移除后清零回
  落；负对照（压回旧公式）重叠与橙像素双双转红、清除内联后
  复绿。改后产物与**生产线上**各跑一遍，均 **ALL PASS**。
- **整建负对照**：同一探针打未修复的现行生产构建（归档
  `7520986879`）如期 FAIL——断言咬得住缺陷本体，非假绿。
- **全量回归差分（诚实账）**：box 上以同一 runner 对改后构建
  与未改生产构建各跑 run_all_tests 浏览器部分全量（15 冒烟 +
  49 探针）。两边失败集高度重合（25 项同红：含 i18n/misc/
  visual/tails/gaps 冒烟与 bridge_input/batch3/list_cards/
  weather/sw_update 等探针——在**未改动的生产构建**上同样复
  现，属本轮 box 会话的量测环境/夹具状态问题，非本批引入）；
  处理组独有红仅 `smoke-rustweb-w2` 一项 TimeoutError（同批
  另一趟与控制组均 PASS，判时序 flake）。**结论：本批改动零
  回归**；box 回归环境本轮的系统性红已超出本批范围，留主线
  另行处置（此前的「回归全绿」结论出自更早会话的 box 状态，
  本轮不复现）。
- 过程注记：回归首趟中途 box 上前棒所起的 :8096 服务进程消
  亡，致后段探针整批导航失败假红；服务以脱离会话方式重启后
  重跑方得上表结果——量测基础设施的失效已与产品结论分离，
  不混账。

## 四 · 部署账

- 钉版构建（RUSTUP_TOOLCHAIN=1.99.0、MOMENT_SQLITE=1）：wasm
  4,235,810 B（CSS 经 include_str! 入 wasm，新横幅规则在产物
  内实证）；新戳 `1f83fdd663`、AF `2e830a9b83`。
- 归档：`releases/1f83fdd663`（7,189,671 B，archive_release.py，
  归档为无 key 净版）。
- 注入：staging = 归档全量副本（仓外），按开发规范纪律注入
  `__APP_CONFIG__` 双键块（格式与线上现行块逐字同形、块长
  127；key 自仓内 git 历史既有通道在 shell 内提取流转，值/
  长度/指纹不落任何文档与日志；注入后与归档 diff 仅
  index.html，且剥除注入块后逐字节一致）。staging 部署后已
  shred 销毁。
- 部署：`deploy_api.py` → **DEPLOYED，deployment `97eea371`，
  env production**（28 文件、5 个需上传）。
- 线上核验：`verify_live.py 1f83fdd663` 输出 **LIVE ==
  ARCHIVE**；实读线上 index：`__APP_CONFIG__` ×1（块长
  127）、剥除注入块后与归档逐字节一致、协调器在位、安全区
  12px 关键帧无回退；线上探针复跑 ALL PASS（见第三节）。
- CONTEXT.md 生产戳已更新至 `1f83fdd663`。

## 五 · 终判留格

机制面全证（定因复现、让位几何、环带像素、线上实活）。留真
机一格：用户在 iPhone 上同时遇到横幅（无痕/只读态）与更新条
时，更新条外应无黄框、横幅应在其上方 8px 处呈现——box
Chromium 口径已实活，真机 Safari 叠放形态以用户目检为终判。

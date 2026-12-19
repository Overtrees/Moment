# Web 滚动松手抖动根治（线 K，2026-12-11）

> 状态：证据 · 修复报告。用户实报快速滚动松手后整页抖动
> 约 1 秒；扩围全部可滚动子页统一收敛。
> 结论状态：现行

## 量测（修复前，main dist，headless Chromium 软件栅格）

探针 `tests/probe_web_scroll_fling.mjs`：CDP 触摸甩动真惯性
路径，rAF 采 scrollY 曲线/帧间隔/DOM 变异/longtask。

- 首页（120 篇）：帧 p95 83ms、max 183ms，longtask
  63–78ms ×7，静止 1410ms，无位移反转。
- 编辑页（200 段）：帧 p95 83ms、max 100ms，longtask
  76–93ms ×5，静止 1121ms，无位移反转。
- 设置页：docH 898，p95 67ms，无反转。

判读：抖动不是位移反转/锚定跳变，是惯性期（约 1–1.4s，
与实报约 1 秒同量级）主线程逐帧长任务掉帧。机器高负载
口径绝对值不冒充真机 Safari，同机相对差为准。

## 定因（机制层，全部页面同源）

全部页面（首页/编辑/设置/手势/高级/备份/回收/日志/关于）
同为 window 滚动，无逐页滚动宿主分叉。逐帧重活三项：

1. scroll 信号逐帧 set 精确值，App/Editor 整组件随滚动
   重渲染（消费只认 30px 阈值/收缩进度饱和）。
2. 内容面逐面 backdrop-filter blur(24px)，背板恒均匀根色
   时滤镜为恒等却逐帧软件栅格重绘。
3. 编辑页 scroll 回送无 rAF 合并，事件可超帧频逐条进
   Rust 侧联动；根无 overscroll 收敛，到界动量链给
   浏览器回弹/下拉刷新叠加。

1+2 已由体检线4 `fix/editor-scroll-perf`（8415b27b）归因
落地，本线 cherry-pick 并入（e576bff6，预算账并集），
合流时该支被本支包含、勿重复合。3 为本线增量。

content-visibility:auto 注入对照无收益且改文档高
（intrinsic 估高不符），不采用，登记防重走。

## 修复（单源，不逐页打补丁）

- 信号翻转门：home scroll_y 只存钳制值、editor ed_scroll
  仅 >30 翻转 set（8415b27b）。
- 内容面等价实色化：相对色公式对根色求值，静止像素
  逐值相等，滤镜 none；拾起面真玻璃 -live 令牌保留
  （8415b27b，保视觉规格）。
- 编辑页 scroll 回送 rAF 合并，与列表监听同机制；
  >2px 去重与联动语义不变。
- 根 `overscroll-behavior-y: contain`：全部子页同收敛
  到界动量链，页内惯性不受影响，旧 Safari 忽略降级。

## 逐页登记

| 面 | 滚动宿主 | 量测 | 处置 |
|---|---|---|---|
| 首页 | window | p95 83ms 基线 | 单源机制 |
| 编辑页 | window | p95 83ms 基线 | 单源机制 |
| 设置/手势/高级/备份 | window | 设置 p95 67ms | 单源机制 |
| 回收 | window | 代码同宿主 | 单源机制 |
| 日志 | window + diag-body 内滚 | 内滚 overscroll 已 contain | 单源机制 |
| 关于 | window（设置内） | 代码同宿主 | 单源机制 |

## 断言

- `probe_web_scroll_fling`（nightly/L2/behavior）：双面
  fling 位移成立、松手无反转、滚动期 DOM 变异有界。
- verify_rustweb §101：rAF 合并+overscroll+探针入册，
  事件直发负对照。

## 复测（修复后本线 dist，Chromium 同口径）

- 首页：p95 83→50ms，longtask 7→2，静止 1410→669ms。
- 编辑页：p95 83→67ms，longtask 5→1，静止 1121→808ms。
- 设置页：p95 67→50ms。
- WebKit（程序化动量口径）：双面无反转，变异 3。
- 构建注：主 wasm 4,708,435 B 在预算内；storage-worker
  段构建超时未完，探针借主仓 worker 资产起服，合流构建
  须全量重跑核。

## 未验

真机 Safari 惯性手感/到界回弹观感、WebKit 引擎 fling
（无 CDP 触摸，程序化动量口径）、合入部署后线上实测，
归主线合流后与用户终判。

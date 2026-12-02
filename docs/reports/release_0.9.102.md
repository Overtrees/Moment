# 0.9.102 发布报告（build 129，现行版）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


> 本版专题全账见 `fix_bg_first_entry_flash.md`（定因证据链、逐面排查、就绪门修法、四维账、装机判读清单），本报告为组版摘要。

## 一、本版内容

基线 main `45106de4`（0.9.101 / build 128）。单件组版：

| 线 | 内容 | 组 |
|---|---|---|
| fix/bg-first-entry-flash @ `914a0935` | 图背景备忘冷首入闪空根治：呈现发起点背景就绪门 `prepareBackground`（push/replace 两路同门）——缓存未命中以同一派生单点 `loadAndSettle` 备妥才建承载、首帧必 via=cache；失败/1500ms 超时确定性回落；决策记 BGPREP、分段计时记 BGTIME | [213] BFE213 |

定因（proven，构造级）：呈现宿主纪律是首帧前置构建，独背景派生未被覆盖——apply 探缓存未命中即转异步（图面 alpha=0、只剩默认底色）而 push 立即发出，首帧按构造为空态；二入派生已入缓存同步直达故无闪。

## 二、组版与冒烟账

- 收口笔：`0c26e870`（专题报告定版账）。
- 改动 Swift 6 文件经 build-app2.sh 全量 primary 真编译，`error:` 计数 0。
- tree 全量冒烟（smoke_ios.sh）**SMOKE ALL GREEN**：cargo **324 passed / 22 suites / 0 failed**；verify **1135 ✓ ALL PASS（组 [65]–[213]）**，基线 1134 + BFE213 净增 1、零回退；新景 `bg_first_entry_flash` 入 B25-11 普查（33 景）。
- 产物：Moment-0.9.102.ipa（0.9.102 / build 129），**14,136,183 B，md5 `a726983fe4ca84c6cf3661b7ffc7111b`**，前台分片拉回、本地与远端 md5 逐值一致。

## 三、装机判读（已结）

- 新景 `bg_first_entry_flash` 全绿：负对照合成缺口被抓、冷/热两轮 push/pop 苍白恒零、BGPREP async/cache 两路各真走、BGTIME 冷派生 total=217、就绪门轮 plain=170/derive=34/total=205 与 BGPREP ms=205 逐值合。
- `bg_transition_flash` 零回退。
- 用户目检通过——图背景首入闪案闭合。

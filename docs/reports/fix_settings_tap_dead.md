# 设置页点按无呈现急修 — fix_settings_tap_dead

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 任务来源：用户 2026-11-30 09:15 真机实报「设置页几乎所有选项点击不了」，明令全面排查根治。
- 基线：main `9a0e252`（0.9.78）。worktree `~/workspace/Moment-settings-tap`，分支 `fix/settings-tap-dead`。提交：`64f04ce`（落码）/ `7f9f7dd`（断言）/ 本报告笔。未推送、未出包（主线另行急组版）。
- 现象面：0.9.78 设置根页几乎所有导航行点按无呈现；文字大小行内展开同窗正常（主线 Diag 实证，见下）。

## 一、三分定界（逐叉取证）

主线已取 Diag（0.9.78 设备，2026-11-30 09:14:26–09:15:30）：`SET route ->bridge / ->weather / ->permissions / ->diag / ->backup / ->gestures`、`SET textsize expand/collapse`、`SET route ->(root)`、`SET settings enter` 均有落行；09:14:48 有 1 秒内 4 连 route 变更（permissions→bridge→diag→backup），其间无 `(root)` 交错。

- **分叉③ 根页行命中大面积失效——证伪（proven）**：route 写入点即各 SetRow 的 Button action 与自检动作（同体直写 `nav.route`）；`SET route` 打点由 `.onChange(of: nav.route?.id)` 落行，六值逐一在行 = 六次行点按的 action 确已执行、route 确已变更。文字大小行内展开（纯页内状态）同窗正常，进一步旁证根页命中面无恙。
- **分叉② 页内/全局透明层拦截命中——证伪（proven，diff 面）**：0.9.77→0.9.78 全 App diff 中，MomentSettings.swift 与宿主链（MomentHome 的设置目的地段）无 overlay / allowsHitTesting / contentShape / 手势增改；审计线 B-2 对 MomentStatusBarEngine 的改动仅为收敛武装续期逻辑（无视图、无命中面）；全 diff 仅两处 `.overlay` 新增，均在编辑器卡面（MomentBlockViews / MomentVideoViews），与设置面无涉。且若命中被拦，route 写入不可能发生（与分叉③同证）。
- **分叉① route 写落但目标页不呈现——坐实（proven）**：1 秒 4 连 route 变更且无 `(root)` 交错——若任一呈现成立，根页行即被目标页覆盖、后续连点不可能发生；呈现亦未「闪现即退」（退场必经 route 写 nil、必落 `(root)` 行，连写窗内无此行）。定层 = 目的地呈现注册层。

## 二、定因

0.9.78 对设置呈现层的唯一结构变更（diff 逐行对账）：目的地注册自 SettingsView.body 直挂（≤0.9.77 旧形与桥线 `fix/settings-bridge-return-step4` 的 item 直挂原形）被组版构建门笔 `9fb6bd9` 改为**经 `SettingsDestinationModifier`（ViewModifier）间接层、且体内以 `#available(iOS 17.0, *)` 条件分支二选一**的形态（因构建 target 16.0 与 item 形态 API 门冲突临时改判）。该形态为全 App 唯一：其余全部 `navigationDestination`（首页设置推入、诊断页内目的地等）皆 body 直挂、同版无恙，出事面与唯一变更面逐点重合。

机制定性（inferred，内部细分不冒充更细）：目的地注册经 ViewModifier 间接层 + 可用性条件内容包裹后，注册未被导航栈有效承接——route 值变更（绑定写/读均正常，onChange 全程落行）不再驱动呈现。桥线原形（body 直挂 item）在其报告中的呈现层定因与本形态互为镜像：旧双份表示坏在「退场不跟写 nil」，本双形坏在「进场不跟写值」，同层同族。故根治不取「在 modifier 内再修补」，而是整组撤除间接层、回直挂单份表示。

与前批关系：`fix_settings_bridge_return_step4` 的定因（呈现层双份表示）不推翻；其落码形态（body 直挂 item）本即正解，坏在 0.9.78 组版为过构建门临时加的双形包裹层——本线即拆该包裹层。

## 三、根治（落码 `64f04ce`，MomentSettings.swift 单点）

1. SettingsView.body 内目的地改回**直挂** `.navigationDestination(item:)`（转发绑定 get/set 直通 `nav.route`，与桥线原形逐字同），目标页构造仍收 `SettingsSubPage` 单点（计数 2→1）。
2. `SettingsDestinationModifier` 结构体**整组删除**（含 iOS 16 回退支的旧派生形），grep 零残留（`SettingsDestinationModifier` / `get: { nav.route != nil }` / `#available` 在本文件计数皆 0）。
3. 行为等价面：七页本体、系统 push/pop 转场、全部 route 写入点（行点按 / 返回钮 dismiss / 自检动作）、`SET route` 迁移打点、UITestAnchor 注册逐一未动；设置栈其余腿（天气/诊断等子页内行为）未动。

**与 chore/ios-target-17 的衔接账**：直挂 item 形态为 iOS 17+ API，构建面须 target ≥ 17。该线（基于 9a0e252）已落构建脚本面 target 16.0 → 17.0（其提交 `68de17c` 等 8 文件，不含 MomentSettings.swift，与本线零文件交叠），且已被主线知会暂停本文件。急组版合流两线后构建门自洽；**若只合本线先行出包，构建段必因 API 门报错——组版时两线不可拆**。本线 verify 为静态层（grep/parse 口径），不查 target 类型面，此约束以本节为据。

## 四、断言（`7f9f7dd`）

- **[126] BR126 改判**（组头沿革在位）：-1 自「可用性门内 item 形态」改判「body 直挂 item 形态 + 转发绑定、双形 modifier 全文件零残留」；-2 自「旧形隔离单例」回改「旧形零残留」（派生绑定 get 计数 = 0）；-3 构造点计数 2 → 1；-4/-5/-6（路由打点 / Sub Hashable / 桥步驱动恒两点）不动。判据强度不变：回植双形或旧形任一恰红。
- **新组 [136] ST136**（注册机制锁，与 [126] 表示形态锁分工）：-1 全仓普查——任何 ViewModifier 顺从结构体内不得出现 navigationDestination（注册间接层全仓禁入）；-2 设置 body 链段内目的地调用恰一且为 item 形、段内无 `#available`；-3 设置文件 item 形注册全文件恰一（防第二注册点潜入）。ALL PASS 汇总行已纳 [136]。
- **负对照三件实跑恰红、红因对位**（改后以 git 还原、md5 与落码笔逐字一致）：
  - NC-A 回植出厂缺陷全形（9a0e252 原文件）：BR126 红（-1 未直挂 / 转发绑定缺 / modifier 残留、-2 旧形残留、-3 构造点计数）、ST136 红（-1 modifier 体内目的地、-2 非单点 item 形）。
  - NC-B 直挂位置改回派生 isPresented 形：BR126-1/2 红、ST136-2/3 红。
  - NC-C body 链段内回植 `#available` 分支：仅 ST136-2 红。
- verify 双跑：基线 9a0e252 为 871 ✓ / 6 ✗（全为无构建产物的环境红）；终树两跑 **872 ✓ / 6 ✗**，红集逐字相同、两跑绿集恒等，绿增量恰为 ST136 一行 + BR126 改判行（同槽换文）。棘轮 CNT=406 / FLOOR=34 / PRES=1408 未动。swiftc -parse（MomentSettings.swift）过。

## 五、装机复跑步序（随急组版出包后执行，判据原文不动）

1. 桥景 `settings_surface_roundtrip` **全 7 步**复跑：步 1–3 恒等、步 4 桥腿回根（本线与桥线共同收口点）、步 5–7 补跑至全景终局；同窗 Diag 对读 `SET route ->bridge → ->(root)` 迁移序。
2. 手指真点验收（场景不可代）：设置根页逐行点入七页（备份/诊断/桥/权限/天气/语言/手势）各进各回一次，Diag 应见每腿 `->x` 与回根 `(root)` 成对、无连写无呈现窗。
3. 若仍现无呈现：按 `SET route` 行三分——无 `->x` 行 = 命中面问题另立线；有 `->x` 无呈现 = 本定因被推翻、升级导航栈宿主层另立线；有 `->x` 且呈现但不退 = 回桥线 step4 口径续查。

## 六、未办与留账

- 场景复现未在本线执行：主线尝试跑 `settings_surface_roundtrip` 时设备回 device_busy（app 不在前台），按任务书口径改走代码 + 见证推演定因，复跑列入 §五随急组版装机执行。
- iOS 16 兼容面随回退支退役正式关闭（用户 2026-11-30 target-17 裁定），非本线新增决策。

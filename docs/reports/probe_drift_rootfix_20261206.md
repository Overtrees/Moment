# tree 探针「环境漂移」族逐件根治报告（2026-12-06）

分支：`deploy/web-merge-batch7-20261205`。用户 2026-12-06 07:53 令：批七复跑翻红两件 + D-1 不许停在「定性漂移、登记待处置」，逐一根治。
对象：probe_card_menu（长按拾起 no panel）、probe_undo_granularity（爆发文本落空 ""）、probe_bridge_input D-1（点击空块后 activeElement=BODY、键入落空）。
结论先行：**三件同根、proven**——导航后 `#mn-splash` 全屏覆盖层退场前，三探针的首次交互被覆盖层吞掉；探针侧就绪门缺失为根，产品侧无缺陷（覆盖退场后全链实测正常）。三件已全部根治（探针侧落码、断言判据一字未动），连跑验证全绿（D-1 所属套件余红仅 B-12 既有独立立项、非本线对象）。

## 一、通读账（原设计意图 / 状态流向 / 全部消费方）

- **probe_bridge_input `clickBlockCenter`**：`openMemo`（goto `?open=` → waitForSelector `[data-bid]` → 固定 700ms）后量块中心点 → `page.mouse.click` → 固定 250ms。消费方仅 D-1 三个子场景（URL 抑制 / 超长查询 / 对照弹面板）。同文件 B-8 段在批七修复线已立就绪门（等 `#editor-root` 动画落定 + 点击 + 光标验证 + 重点），但该门只在 B-8 的 spanPaste 内，共享 helper 未覆盖——D-1 走的正是未设门的 helper。
- **probe_undo_granularity `clickBlockCenter`**：与上逐字同构的独立副本，消费方为 ① 爆发粒度（空段点击后爆发键入）与 ⑤ 换篇兜底（⑤ 其后另有 setCaret 程序化落焦自救，故 ① 是唯一暴露面）。
- **probe_card_menu 长按路**：`importAndOpen`（goto → waitForSelector → 固定 900ms）后，五个站点各自 `wrapRect` → CDP `Input.dispatchTouchEvent touchStart` → 固定 750ms 单点读 `.card-menu-panel`。产品按压机（editor.js）：root pointerdown → touch 武装 `setTimeout(480)` → pickup → 卡菜单；pointercancel / 移动 >10px 取消；Diag 有 `press arm touch` / `card menu open` 记行。时点精度断言归 probe_longpress_feel（页内 25ms 采样口径，与本探针的「有无」判据分工）。
- **产品覆盖层**：`#mn-splash`（styles/splash.css：`position:fixed; inset:0; z-index:5900`）为启动全屏覆盖，Diag `SPLASH phase` 时序（SCROLLTRACE 批埋点）实测：show → anim → data → timeline → exit → takeover → end，其中 pace 段含刻意 dwell（实测 dwell≈1499–1529ms、takeover t≈1511–1601ms、end t≈1772–1860ms，自导航起算）。覆盖在场期间一切真实点按/触摸的命中点均为 splash 的 SVG 艺术层，编辑器不可交互——此为产品既定启动形态（真机用户同理不可点穿启动屏），非缺陷。

## 二、代码层 + 环境层故障清单（逐件 proven）

定因实验 `diag_drift.mjs`（临时诊断件、已撤）：对批七部署 dist（戳 c4a4675910、tree 克隆 Moment-webrun-s2、8097 端口自起服务）做同码对照——原样时序 vs 就绪门变体，同机同窗。

| # | 故障 | 层 | 证据（proven） |
|---|---|---|---|
| F1 | 三探针首次交互时序落在 splash 覆盖窗内（DOM 在场 + 固定 700/900ms < takeover ≈1.5–1.9s），交互被覆盖层吞 | 探针（时序设计） | E1 点击复刻 ×5：点击前 `elementFromPoint(块中心)=svg`（splash 艺术层）、splash 在 DOM、点击后 activeElement=BODY、caretIn=false、面板=false，**5/5 确定性复现**。E3 长按复刻：pointerdown 靶 = splash SVG、按压机未武装（pressing=false）、panel=false |
| F2 | 覆盖窗长度随机器状态漂移（冷/热缓存、负载、盘面），固定等待与 takeover 边界（≈1.5–1.9s）贴身相撞——同码时绿时红、负载高时确定性红 | 环境（漂移源本体） | SPLASH phase Diag 逐行：takeover t 在 1511/1512/1514/1598/1601ms 间漂移、purewait 807–1238ms；批七 S5 趟（轻载）边界落在等待之后 → 绿，复跑趟（部署线自身构建残留 + /data 一度 949M）边界后移 → 确定性红。pristine dist 同签名复红（部署线已实证）与此机制自洽：漂移在覆盖窗、不在 dist |
| F3 | card_menu 按压结果以固定 750ms 单点读判读，无条件轮询；覆盖退场后亦无第二次机会 | 探针（量法） | E3 对照：同按压改「等覆盖退场后按下 + 条件轮询等面板」即 panelMid/panel 均 true、Diag `press arm touch → card menu open → pickup` 全链落行 |
| F4 | clickBlockCenter 点击后不验证落焦，键入落空与产品缺陷在读数上不可分（D-1 曾被误读为 processInput 抑制口径差） | 探针（量法） | E1b 就绪门变体 ×3：hit=DIV.blk-p、active=DIV.run-host、caretIn=true、对照面板=true，3/3；E2 爆发变体 3/3 落焦且文本入块（原样组 2/3 命中 splash、焦点 BODY） |

排除项：产品按压机 480ms 定时器健康（probe_longpress_feel 同期以 ±100ms 精度通过 + 本线 E3-gated Diag 全链）；Chromium 二进制 pinned 1255 未变；字体度量只涉 B-12（独立立项、本线未动）；dist 字节漂移已被 pristine 二分排除（部署线实证）。

同族残留观察（登记、不在本线对象内）：probe_bridge_input 内 B-13/B-10 的裸 `mouse.click`（卡区点按）同为无门点击，本轮实跑均过（其前有 setCaret 程序化落焦与较长前置时延），是否补门请主线裁。

## 三、根治落码（整替点 / 退役点）

判据与模型断言一字未动；改的只是交互前时序与结果读法（固定睡眠 → 条件轮询/事件验证）：

1. **probe_bridge_input.mjs `clickBlockCenter`**：整替为「就绪门（等 `#mn-splash` 退场 + `#editor-root` 动画落定，waitForFunction 条件轮询、上限 15s）→ 点击 → 落焦验证（选区锚在目标块内）→ 未落入重点一次」，与 B-8 既有就绪门口径统一。D-1 三场景同门受益。
2. **probe_undo_granularity.mjs `clickBlockCenter`**：同型整替（该文件独立副本，同步同口径）。
3. **probe_card_menu.mjs**：`importAndOpen` 尾固定 900ms 整替为同一就绪门；新立 `pressCardStart`（就绪门 → wrapRect → touchStart）与 `waitPanel`（面板条件轮询、上限 3s），五个长按站点（②/②b/③/④⑤/⑥）整替原「wrapRect + touchStart + 固定 750ms 单点读」；⑤ 另加 `.mn-lifted` 在场等待后读拾起框。桌面右键段不经触摸路、由 importAndOpen 就绪门覆盖，未动。

无产品码改动；无断言放宽；无新增固定睡眠（新增等待全为条件轮询与落焦验证）。

## 四、验证账（tree 实跑，连跑 + 负对照）

实跑时点与 tree 状态：2026-12-06 08:01–08:40 CST 区间（tree 本地 00:01–00:40 UTC）；开跑前及每轮巡查 `ps` 均无 smoke_ios/cargo 进程（主线 0.9.123 冒烟在本线窗口内未启动，串行令牌无争用）、load 0.3–0.9、/data 余 3.1G。dist = 批七部署构建 c4a4675910（Moment-webrun-s2 克隆），8097 端口自起 serve_headers 服务，验后已停服并撤诊断件。

- **同窗负对照（原版探针、同 dist 同服务）**：probe_card_menu 原样跑 → ②「长按拾起弹浮层菜单 no panel」FAIL（与复跑签名逐字同）；probe_undo_granularity 原样跑 → ① 前置「两爆发落定文本 abcdefXYZ ""」FAIL（同签名）。D-1 的负对照由定因实验 E1 承担（原样时序 5/5 键入落空、就绪门 3/3 对照面板出现）。
- **修复版连跑 5×**：probe_card_menu **5/5 ALL PASS**；probe_undo_granularity **5/5 ALL PASS**；probe_bridge_input **D-1 三子断言 5/5 全 ✓**（URL 不弹 / 超长关 / 对照弹），套件 RESULT 恒 1 FAIL——唯一红为 B-12（五跑同签名 traj/expectedOff=95/starts0=[0,44,88]，系 2026-11-26 已定性的字体度量探针口径、§六独立立项，不在本线三对象内，未动）。
- **失败模式注入自检**：定因实验的 orig 变体即失败模式的人工复刻（覆盖窗内交互 5/5 被吞、gated 变体同窗全过），构成「量法对失败模式敏感、根治对失败模式免疫」的双向证据；另 E3 在 4x CPU 节流下 gated 变体仍全过。

## 五、四维交代（数据面）

本线只动探针（测试资产），不触产品数据路径：实时性/准确性/完整性/可靠性四维的产品面无变更；探针面对应项——判读实时性由固定时点读改条件轮询（呈现即真值）、准确性由落焦/命中验证保证（不再把覆盖窗伪影读成产品行为）、完整性为三对象全数收口无一以登记代替、可靠性为 5 连跑 + 负对照 + 节流对照三重账。

## 六、遗留与交接

- B-12 维持独立立项（本线未动，签名未变）。
- B-13/B-10 裸点击同族观察已登记 §二，请主线裁是否补门。
- 建议（主线裁）：其余以「DOM 在场 + 固定等待」起手真实交互的探针（如 probe_drag_pickup 的首按压）可按同一就绪门逐支普查——本线未越界代改。

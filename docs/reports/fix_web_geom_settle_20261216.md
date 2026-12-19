# Web 编辑页图卡异步定高光标补推根治（线 F，2026-12-16）

状态：证据。分支 `fix/web-geom-settle-reveal`，基线 `edb66471`。只动 Web 面（桥 JS + 静态门 + 探针 + 文档），未碰 iOS 文件。
> 结论状态：现行

## 缺陷与证据（线 E Web 同族审计 proven，本线复现确认）

夹具模式（真桥 JS + 真 CSS，fake visualViewport 覆盖式键盘，393×852）：

- A 点尾行 + 键盘升起（高 374）：gap=12 PASS。Web 在 rAF 内先写 `--mn-kb-h` 再 `getClientRects` 强制同步布局，钳制读落定值——iOS 的钳制陈旧机制在 Web 不成立，本面不动。
- B 回车建行：代码层经 Rust 改 DOM 后 selectionchange 在新 DOM 上触发、rAF 内强制布局读落定值，就绪缺口在 Web 不成立，本面不动。
- C 图卡异步定高（键盘在位时上方图块 +180）：光标被顶至 gap=−168 且无补推，续打（selectionchange）后恢复 gap=12。**同族残余成立**：触发面只有 focus / vv resize / selectionchange，内容几何落定无补推触发。

本线基线复跑（线 E 审计探针，WebKit）：A gap=12 PASS；C gap=−168 FAIL；续打后 gap=12。探针负对照（摘 geom-settle 触发调用）：gap=−159、scrollY 不动，复红成立。

## 定因（代码层）

光标可见性单源 `ensureCaretVisible`（`rust/apps/web/src/editor/js/core.js`）：vv 带判界、底边距 12 / 顶边距 8、按差值滚正确滚动器（独立双栏栏容器 / window）、`--mn-kb-h` 撑底距。触发面四路：程序落焦（`__mnFocus`）、vv resize、window resize、折叠光标 selectionchange。内容几何变化（图片载入定高、占位转正、卡片骨架转正、字体落定、块增删）不产生上述任一事件，光标行被顶出 vv 带后无人重裁决，直到下一次选区变化才恢复。

图片自然尺寸预留（`imgsize` 三型预留 + 尺寸缓存）只覆盖已知尺寸：附件图字节头解析、URL 图缓存命中、data: 图头部解析。首次载入的 URL 图、解析失败的图、SVG/视频等无预留面、以及全部非图几何变化（链接/音乐卡骨架转正、MD 预览渲染、字体落定）仍会改变内容高度。任意宽高比预留会改变最终几何（裁切/拉伸）且只覆盖图片面，故取舍为：**补推机制根治**（覆盖全部几何落定来源），既有尺寸预留保留为减负（减少触发次数），不新增宽高比预留。

## 修法（机制补全，不打补丁）

1. **几何落定触发**：ResizeObserver 守内容面高度——`.editor-body` + 其直子 + 各 `.editor-column` 直子（单栏/流式双栏由体与直子高度变化捕获；独立双栏栏高恒定，由栏直子 run-host/blk-wrap/list-wrap 高度变化捕获；图卡/媒体/MD 预览/表格等异步定高最终都落到某个直子高度上）。高度变化（≥1px）经尾缘防抖（50ms 静默、250ms 封顶）触发 `requestCaretVisible('geom-settle')` 单点重裁决；观察集随 DOM 增删由 MutationObserver（childList）rAF 刷新。无 ResizeObserver 的旧 WebKit 回落 MutationObserver（childList + style/class/src 属性）+ load 捕获同触发。补推只滚不改高，无自激环；观察器随桥清理（`__mnBridgeCleanup`）断开。
2. **编辑会话门**：geom-settle 只在编辑会话中裁决——覆盖式键盘在位（`vvBand().kb > 0`）或编辑宿主聚焦（resize 型键盘 vv 与 innerHeight 同缩、kb 恒 0，靠聚焦判会话；dist 真应用几何段实测纯 kb 门误挡后改此口径）；会话外（焦点离开编辑器）定高不抢滚动。
3. **手动滚动守卫**：只认手势期位移为手动滚动（滚轮、触摸纵移 >8px、指针按压拖动 >8px、非编辑态翻页键），程序滚动与浏览器滚动锚定不记账；按滚动器（window / 栏）记账，补推只查光标所在滚动器。选区变化/落焦/键盘升降属光标意图、清账后既有触发面照常跟随（与 iOS KBAVOID 手势分类同义）。
4. **滚动量向外取整**：下滚 ceil / 上滚 floor。分数像素布局（图片自然高折算）下原样滚动被滚动器钳到整数、终局边距差 1px（gap=11 实测）；取整后终局边距恒达令牌值（底 12 / 顶 8）。
5. **Diag L1 决策行**（2026-12-07 分级：reveal 属 L1 编辑会话裁决单点）：geom-settle 裁决记一行（scroll 含 delta/gapAfter，或 skip reason=user-scrolled 含 gap），同结果 1 秒限频，不记几何流水、不扩相邻面。既有 scroll 行格式保留并补 `gapAfter` 终局间距字段。

原意图与消费方核对：`ensureCaretVisible` 仍是唯一揭示裁决点（落焦/vv/selection/geom 四触发同走）；`syncKbVar`/`--mn-kb-h` 底距消费面不变；斜杠跟随（drag.js）与 Rust 滚动订阅（`__mnProgScroll` 打标）消费面不变——geom 补推的 window 滚动同样打编排标，不误关菜单。

## 门禁

`verify_rustweb` §114 扩锁：geom-settle 触发调用、ResizeObserver/观察集刷新、手动守卫账与 skip 行、键盘在位门、观察器清理断开逐项在场；探针含 C 场景、守卫、dist 几何段与 `MN_NEG_GEOM` 负对照。TESTING.md 补登记行（此前该探针仅在 l1_manifest 登记）。

## 验证（WebKit 本机环境，探针 `probe_keyboard_caret_visibility`）

夹具模式 16 项全过（真点按 + fake vv 覆盖式键盘）：

- 点尾行/文末行键盘升起 gap≥12、续打与回车建行跟随、可见时不抢滚、键盘收起清 kb 变量、面面板贴带内且 Esc 关闭、横屏同口径（既有面回归全绿）。
- C 图卡异步定高：真 img 换更高自然尺寸（800×520→800×900，落定 +171px 量级）后 geom-settle 补推 delta=171，终局 gap=12（修复前同场景 gap=−168），Diag 落 `caret visible scroll why=geom-settle … gapAfter=12`。
- 手动守卫：滚轮手势 + 上滚 240 后再长高（800×1200），scrollY 不变、gap=−363（不强拉回），Diag 落 `skip reason=user-scrolled`；续打一字后跟随恢复 gap=12。
- 负对照双红：`MN_NEG_GEOM=1` 摘 geom-settle 触发调用后 C 场景 gap=−159 复红；§114 静态锁摘任一 geom needle 即红（锁面与触发面同批）。

构建与部署：`build.sh` 生产口径（MOMENT_SQLITE=1）构建成功，dist 6.4M、wasm 3,597,595 B；`verify_rustweb` 整档 ALL PASS（§114 含 geom 锁）。合入 main `969a6cbe` 并推送，CI `moment-rust-web` run 49753221346 success。归档 `~/workspace/moment-releases/1689723aca`（戳 = wasm md5 前 10 位，无 key 干净版）；staging 注入天气双 key（仓外核值：和风 len=32 指纹 63f146dc、彩云 len=16 指纹 c0716145）后经 `deploy_api.py` 部署 production（deployment 066692a9），staging 用后销毁。`verify_live --stamp 1689723aca`：文件 ok=25 bad=0、deploy 档探针 37/37 PASS、末行 `LIVE == ARCHIVE 1689723aca`。

生产域端测：WebKit 真浏览器打生产域 https://canopies-moment.pages.dev 跑探针 dist 模式（导入夹具篇→真点按尾行→视口收缩模拟键盘→续打→上方段长高 240）：点按落点、键盘收缩补推、续打跟随、几何长高补推（scrollY 511→745）终局 gap=12，四项全过。本地 dist 同序列同结果。证据层级：夹具（覆盖式键盘真序列）+ dist 真应用 + 生产域三层一致；真机 Safari 终判归用户（见遗留项）。

## 交付账

- 提交：`a3d8c613`（geom-settle 本体）+ `969a6cbe`（编辑会话门修正，dist 几何段实测驱动），分支 fix/web-geom-settle-reveal、基线 edb66471，已合入 main 并推送（远端 HEAD 逐字一致）；与 iOS 合流文件面零重叠。
- 生产戳 `1689723aca` 已登记 CONTEXT.md 与 CHANGELOG.md。

## 遗留项

- 真机 Safari 终判归用户：图卡异步定高场景（键盘在位时上方图片载入完成）光标行应自动补推至键盘顶缘之上留 12px 边距；手动滚走后图片定高不强拉回、续打恢复跟随；Diag 对账 `caret visible scroll why=geom-settle` / `skip reason=user-scrolled` 行。
- 独立双栏栏内几何补推由栏直子观察覆盖（机制同构），探针夹具为单栏面；双栏真机手感随终判一并看。
- 首次载入 URL 图无尺寸预留的位移本身仍在（补推消除的是光标被遮后果，不消除内容位移）；预留覆盖面扩展（首次载入预取尺寸）不在本线范围。

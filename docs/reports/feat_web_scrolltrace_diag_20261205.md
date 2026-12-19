# Web 过滚接缝 Diag 埋点（feat_web_scrolltrace_diag，2026-12-05）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：历史证据

基点：批六尖 16da0f2f；分支 `feat/web-scrolltrace-diag-20261205`。规格源：`docs/reports/diag_web_bg_seam_redux_20261205.md` §六（Diag 缺口节）。**本线只落 Diag 埋点，不落任何修法**——定因（H-A 画布/元素层绘制界面）未 proven 前不许动背景结构；本线未改任何背景/CSS/高度代码（git diff 可验：仅 diag.rs / verify_rustweb.sh / probe_editor_bg_seam.mjs / 本报告）。

## 一、通读账

- Diag 记行通道：`diag.rs` 内存环（2000 行）+ localStorage `moment_diag_v1` 持久；全局钩子由 `diag::init()` 一次装配（install_error_hooks 同型：Rust Closure + forget）。量测行走 `batch()` 同步批量 eval（PROBE_JS 等），失败静默跳过、诊断不反噬功能。
- PROBE_JS 为 ROOTSET/POST/MODAL 共用单脚本，消费方一律子串匹配（`includes(' det=')` 等），无字段序/尾字段严格解析方——尾部追加字段安全（已普查 Rust 侧与探针侧）。
- theme-color 形态：双 meta 按 media 分工（light/dark 同值，main.rs distribute_theme_color 写入），取值须按当前 scheme 选生效者。
- 页面签名取材：编辑页 `.detail`、高级页 `.advanced-page`、回收页 `.recycle-page`、诊断页 `.diag-page`、图片页 `.img-page`、设置族 `.page-content`、余为 home——JS 侧粗分，够跨页对照与分段封顶。

## 二、落码

1. **`APP SCROLLTRACE` 采样行**（diag.rs 新增段，init 装配、幂等）：
   - 事件源：window `scroll` + visualViewport `resize`/`scroll`，三源同入口；编辑页/设置子页/首页全页在场（跨页对照是判读设计的一部分），装配后先采一发静止基线行。
   - 字段：`t=`（performance.now 取整）`pg=`（页面签名）`sy=` `vvh=` `vvot=`（visualViewport.offsetTop）`ov=`（过滚标志：`sy<0 或 sy+ih>doc+1` 时 1）`ih=` `det=` `doc=`。
   - 节流去重：前缘 100ms 直采 + 尾缘补采一发（节流窗内至多挂一个定时器，到点采最终态——过滚峰值与回弹终态不丢、静止后不空转）；采样串与上一行逐字同则不记行。
   - 上限：每页面段（pg 签名变化即新段）60 行，超出停记并补一行 `SCROLLTRACE capped` 记账（每段至多一行，不静默丢弃）。
2. **PROBE_JS 增两字段**：`thm=`（按当前 scheme 取生效的 theme-color meta content，无则 `(absent)`）；`erb=`（#editor-root 下缘文档坐标 = offsetTop 链累加 + offsetHeight，不在编辑页记 `na`）。
3. **覆盖登记口径**：diag_coverage.manifest 只登记 decision 锚；量测行（ROOTSET/POST 先例）不入清单，SCROLLTRACE 同型——由 §78 静态锁守在位（见下），§54 对账不受影响（本线定向段已复跑绿）。

## 三、断言随行

- **verify_rustweb 新 §78**（节号：§77 已由批七游程线占用）：锁 SCROLLTRACE 装配/记行/capped 三发射点、字段集（pg/sy/vvh/vvot/ov/ih/det/doc）、节流 100ms 与封顶 60 两常量、PROBE thm/erb 两字段、探针采样断言在位。
- **probe_editor_bg_seam 增 ②b 段**：滚动序列后实读 Diag，断言 SCROLLTRACE 行在位且字段集正则齐全。**ov 真值不锁**——树上 WebKit 无 rubber-band、过滚不成立、ov 恒 0 属预期；断言只锁发射与字段。
- 本线定向验证（本机静态可跑部分，全量归合流批）：§78/§54/§74 三段 python 单跑全绿；verify_rustweb.sh `bash -n` 过；探针 `node --check` 过；diag.rs 经 cargo-fmt 解析无误且新增段无格式漂移。本机内存低于 Rust 构建下限（实测 available 约 0.4G < 1.2G 门槛），cargo check 与探针实跑（需 dist 构建）按双机分工归 tree 合流批，本线未跑、不冒充。

## 四、性能口径（Diag 不反噬滚动）

事件处理只做一次时刻比较；采样至多每 100ms 一次同步批量 eval（与 PROBE_JS 同量级）；记行仅在采样值变化时发生（去重）；每页面段 60 行封顶。采样只读布局量（offsetHeight/scrollHeight，与既有探针同级），无布局写、无样式改动，监听为纯观察（不 preventDefault、不改滚动行为）。

## 五、四维交代

- 实时性：事件驱动（scroll/visualViewport 三源）+ 尾缘补采，过滚瞬间有行、非事后重构。
- 准确性：字段同拍同脚本一次取齐（sy/vvh/vvot/ov/ih/det/doc 原子一串），ov 按任务书公式单点计算；thm 按 scheme 选生效 meta、不取错拍。
- 完整性：封顶有 capped 记账行（不静默截断）；去重只压逐字同值行、值变必记；页面段切换重置计数（跨页样本不互吞）。
- 可靠性：采样脚本失败静默跳过（batch None 即返回）；装配幂等（AtomicBool）；Diag 通道故障不影响任何功能路径。

## 六、装机判读法（部署后，用户过滚 → 导出 Diag → 主线判读）

1. 用户在问题篇底部过滚（滚到底继续上拉保持片刻）后导出诊断日志，查 `APP SCROLLTRACE` 行（pg=edit 段）。
2. 取 ov=1 的过滚行与同段静止行（ov=0）逐字段对照：
   - **过滚行内 det/doc/vvh/vvot/ih 任一量与静止行不同值 → 应用侧有量在过滚中变**，定因回高度/视口类，落码线按该量收窄；
   - **全恒定（仅 sy/vvot 随拉动变属几何本义、其余量不动）→ 应用侧结案**，坐实浏览器画布绘制界面（H-A），修法面转浏览器绘制路径对策（另线裁量）。
3. 辅证：同会话 `APP ROOTSET` 行读 `thm=`（应与该篇 effective_bg 同值——异值指向铬面取值差 H-A1）与 `erb=`（doc − erb = 文档底 body 条宽；界面线位置对位用）。

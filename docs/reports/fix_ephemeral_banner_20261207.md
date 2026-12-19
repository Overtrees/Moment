# Web 无痕横幅近实底 + 编辑页底部避让（fix_ephemeral_banner_20261207）

> 状态：证据层记录 · 最近核对 2026-12-07
> 结论状态：现行

状态：已落码 + 本线定向验证全绿（2026-12-07）；未部署、未合 main，按修复批合流口径随三线合批后部署并线上验证（生产域实测为用户裁定项，本线探针为本地 dist 口径）。

分支 `feat/editor-state-overhaul`，基点 `c0b6eec`（线 3 回收页 `8ee42c6` 先行提交，panels.css 与本线 hunk 不相交）。

## 一、缘起与定因

用户 2026-12-07 真机实报：无痕横幅在编辑页与正文重叠。定因（已确，本线复核成立）：

1. **层级无误**：横幅 `.storage-readonly-banner`（只读降级/只读打开/会话 ephemeral/session 四支共用一 class，`src/main.rs` 两渲染点）`position:fixed; z-index:3900`，底部槽位协调器（index.html）实测上层占用者写 `--mn-bottom-slot-lift` 抬升横幅，槽位让位正确（§47 锁、probe_bottom_slot_stack 守）。
2. **底太透且无阴影**：底色 `--glass-overlay-bg` 玻璃段 alpha 0.84，规则注释明示「glass 底、无自有阴影」——常驻压正文时正文透出叠字、条与正文无分界。
3. **编辑页无底部避让**：`.editor-pad` 底部内距仅 `safe+32px`，横幅两行高 65px、更新条同场抬升 lift 66px（更新条 58+8）时压住末段，滚到底也出不来。

## 二、修复

- `styles/panels.css`：横幅作用域内覆写 `--glass-overlay-bg` 为近实底——浅 `rgba(255,255,255,0.97)` / 深 `rgba(28,28,30,0.98)`（与 base.css 无 backdrop-filter 提实值逐值同），`prefers-reduced-transparency` 下 0.98 / 0.99（与 base.css 该段逐值同，用户偏好不被覆写压低）；其余玻璃浮层令牌不动。加 `box-shadow: var(--glass-overlay-shadow, 0 12px 32px rgba(0,0,0,0.18))`——该令牌全仓从未定义（卡菜单同引、computed 恒 none，iOS 令牌注释亦有登记），故带回退值（与 `.home-avatar-menu` 同值），令牌日后定义即自动接管。bottom 公式、圆角令牌、z-index 3900 不动（§29/§47/§63 锁面不变）。
- `src/main.rs`：新增横幅在场量测观察器 `spawn_banner_avoid_observer`（与 VARMUT 同构，App 常驻装一次）：实测横幅 `offsetHeight`（与槽位协调器同口径）写 `:root --mn-banner-h` + body 类 `mn-banner-present`，撤场同撤。触发面：DOM 在场/身份变化（横幅内部变更强制重量，如接管重开钮追加）、ResizeObserver 高度变化、窗口 resize；lift 不经本观察器（CSS 直消费协调器变量）。标记被外部摘除而量测未变时强制重写自愈。
- `styles/editor.css`：`body.mn-banner-present .editor-pad` 底部内距追加 `横幅高 + lift + 16`（lift 消费 `--mn-bottom-slot-lift` 与协调器同源，协调器逻辑不动；16 为横幅底距）。追加后末块滚到底底边在横幅顶之上（公式裕量 32px）；不在场回落原值逐值不变。层级关系不动（3900 < toast 5000 < 更新条 6000 < 斜杠 9999），卡块机制零触碰。
- **Diag 分级口径**（用户 2026-12-07 裁定）：只记 L1 决策点——在场判定翻转 / 横幅高真变（避让量决策）/ 标记 repair 各一行 BANNER 决策行（event → present/bannerH/lift/avoid → verdict + why）；无横幅 init、lift 涨落等健康流水不记。

## 三、验证（本线定向，本地 dist + serve 8097，inset=34）

- **新探针 `tests/probe_ephemeral_banner.mjs`**（已登记 run_all）：生产同构合成挂载横幅（与 probe_bottom_slot_stack 同口径，量测/协调器输入即 DOM 在场与高度），长备忘导入进编辑页实测 **ALL PASS**（26 断言）：
  - 浅色 computed 背景 `rgba(255,255,255,0.97)`、深色 `rgba(28,28,30,0.98)`，alpha 均 ≥0.95；box-shadow `rgba(0,0,0,0.18) 0px 12px 32px 0px` 非 none；z-index 3900。
  - 基线 pad 底部 66（inset+32）；横幅在场（h=65）pad=147=66+65+16，滚到底末块底边 622.3 在横幅顶 737 之上；更新条同场 lift=66、横幅底 736 与更新条顶 744 零重叠（间隙 8）、pad=213=66+65+66+16，末块仍滚得出。
  - 负对照：撤场后类/变量/lift 同撤、pad 回落 66 逐值。
  - 失败路径自检：人为摘除在场标记（类+变量）→ 观察器自愈恢复、pad 避让恢复，Diag 记 `event=marker-repair` 行，断点可读。
  - Diag 序列恰 3 行（在场决策 / repair / 撤场回落），无 init 健康行、无 slot-lift 流水，分级口径实证：
    - `[10:22:07] BANNER event=dom present=true bannerH=65 lift=0 avoid=81 verdict=editor-pad-bottom+=bannerH+lift+16 why=resident-banner-occludes-editor-tail`
    - `[10:22:09] BANNER event=marker-repair present=true bannerH=65 lift=66 avoid=147 verdict=editor-pad-bottom+=bannerH+lift+16 why=resident-banner-occludes-editor-tail`
    - `[10:22:10] BANNER event=dom present=false bannerH=0 lift=0 avoid=0 verdict=editor-pad-bottom=base why=no-resident-banner`
- **回归**：probe_gap_below ALL PASS（无新增红）、probe_bottom_slot_stack ALL PASS、probe_banner_radius ALL PASS。
- **verify_rustweb**：200 绿 2 红——① wasm 4,426,890 B 超预算 4,407,296 B（超 19,594 B，三线在途改动同树累计，本线 JS 量测串约 2KB 量级，合批时统一处置）；② §79 光标段跟踪器缺失（线 1 editor.js 面，在途）。本线相关 §29 浮动面安全区、§47 槽位让位、§63 横幅圆角全绿。两红均非本线引入，证据为红项定位面与本线文件集不交（wasm 为累计量、§79 判据在 editor.js）。
- **verify_docs**：本线面全绿（DOCS §三生成一致性、文档结构含本报告状态标注、链接完整性）；仅剩 1 红为线 1 在途引用悬空（DEVELOPMENT.md → `fix_md_enter_blur_commit_20261207.md` 报告未落盘），与本线无关、随线 1 收口消解。

## 四、文档同步清单（过期表述直接替换，不留双口径）

- `DESIGN.md` 一·玻璃材质分层：16% 透出档补「常驻降级横幅为例外、改近实底 + 阴影」。
- `DESIGN.md` 六·降级横幅：旧「共用同一底部横幅槽位与玻璃口径」替换为现行口径——槽位/层级 3900<5000<6000<6001、近实底四值、阴影、编辑页避让公式、Diag BANNER L1 记行；常驻诚实性要求不变。
- `DEVELOPMENT.md` R41：玻璃透出统一行补横幅例外与探针名，指向 DESIGN 六/八。
- 核对无过期表述：`CONTEXT.md` 无痕横幅行（「出横幅明示不保存」仍成立）、`docs/WORKFLOW.md`（无横幅呈现口径）、`DEVELOPMENT.md` 六.34 圆角现象（历史 proven 记录，规矩仍成立）、`docs/DOCS.md`（索引由 gen_docs_index 重生成，本报告入册）。

## 五、四维交代

- 实时：横幅在场/高度/lift 三量事件驱动（MO/RO/resize + CSS 变量直消费），无轮询。
- 准确：避让量 = 实测横幅高 + 协调器 lift + 16，探针逐值对账（147/213 两档）。
- 完整：四支横幅同 class 一并覆盖；浅/深/reduced-transparency 三档底色；双横幅同场；撤场回落。
- 可靠：标记摘除自愈 + repair Diag 行；签名守卫防重演期反复回流；负对照回落逐值。

## 六、遗留

- 未部署、未合 main：随修复批三线合批部署后按用户裁定做生产域线上验证 + 真机目检（横幅实底观感、末段滚出）。
- wasm 超预算 19,594 B 为三线累计，合批时统一处置（本线贡献约 2KB 量级）。
- `--glass-overlay-shadow` 令牌仍未定义（卡菜单同病），本线以回退值落地；令牌本体定义归令牌治理线。

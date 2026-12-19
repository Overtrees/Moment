# 图片卡空态面色差定性与收口（fix/image-card-face-delta，2026-11-29）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-29 装 0.9.72 后实报：图片卡（单图块）看着跟其他卡颜色不太一样（两截图：默认底色篇内空图块呈霜透胶囊、与同篇实色白卡异色）。代码口径上编辑器各卡卡面应同为 T.contentBg（原生）/ --glass-content-bg（Web）。本线先定性、证实有差才落码。基线本地 main 159038d（0.9.72 末笔），只落码 + 自检、随 0.9.73。

## 一、定性结论（proven，源码级）

**真实差层恰一处：单图块空态面是编辑器块面里唯一的玻璃合成面。**

`ImageBlockView` 空态（fileId/url 皆空）面 = `.glassCard(radius: Radius.cardL)`——GlassCard = GlassCompositeFace（`.ultraThinMaterial` 面纱 + `T.glassTint` 罩层，合成透出 16% 页底）+ 0.5 边。编辑器其余一切卡面/占位面恒实色：ContentCard 本体即 `T.contentBg`（#FFFFFF / #202024 不透明实色）+ 同款 0.5 边；各占位 fill 同引 T.contentBg。16% 页底透出在默认底色 #DAE3F0 上读作淡蓝灰霜面、在白色自定义底上读作微透霜白——与用户两截图逐项吻合（09:35 截图红箭所指空图块胶囊可见透底霜感）。

成因沿革：该面落码于 fix_lift_spacing，当时按「Web .atomic-placeholder 口径：玻璃面」移植——把 Web 变量族名 `glass-content` 读作玻璃合成，但 Web `--glass-content-bg` 的**实值是实色**（tokens.css `#ffffff` / 暗 `#202024`；仅在不支持 backdrop-filter / 减弱透明度的回退域改 rgba 0.94–0.97 且 filter 同步置 none，仍近实色且全域同值）。原生等价物是 contentBg 而非 GlassCard 合成——令牌注释本身即写明「内容卡底（Web --glass-content-bg：实色白/深灰，编辑器内卡片专用，与浮层玻璃的半透底分开）」，本面是移植时读名误判的孤例。

为何 0.9.72 骨架统一（SK89）未收口此面：SK89 普查以 **fill 形态**枚举占位面（ItemImageView/ImgText/Gallery/Video/CardBlock 的 `.fill(...)`），本面是**修饰器形态**（glassCard 修饰器、不以 fill 呈现），不在枚举内；且 S23-7 当时以正向 grep 把 glassCard 本身锁成「正确形态」，锁面与病面同体。EDT-67 取色格清单同漏此面。本批三处一并补齐（见 §四）。

## 二、逐层对比全表（原生，空态面栈）

| 层 | 单图块（ImageBlockView 空态） | 图文卡（ImgTextBlockView） | 图文行（同上 rowImageFace） | 画廊空瓦（GalleryBlockView） | 链接卡（CardBlockView） |
|---|---|---|---|---|---|
| ① 卡面本体 fill | **glassCard 修饰器（玻璃合成）← 差项** | contentCard 修饰器（实色 contentBg） | contentCard（实色） | 无卡本体、瓦即面 | contentCard（实色） |
| ② 占位面 fill | （即①，无独立占位层） | Rectangle.fill(T.contentBg) | CornerRect/Rectangle.fill(T.contentBg)（三态全） | CornerRect.fill(T.contentBg) ×2 | 封面衬底 T.contentBg / 骨架封面 fill(T.contentBg) |
| ③ 叠加层 | 玻璃合成内含面纱 + 罩层（计入①差项）；无其他 overlay | 无 | 无 | 无（图标/文案 opacity 差为字形层） | 骨架字形线 borderSoft（非面） |
| ④ 边框/阴影 | glassBorder 0.5、无阴影 | glassBorder 0.5、无阴影（同令牌同宽） | 同左（卡本体） | 无描边（格网整体裁切） | glassBorder 0.5、无阴影 |
| ⑤ 裁切/圆角 | cardL 32（修饰器自带 clip） | cardS 22 卡裁 + 图区贴顶取角 | cardS 22 + 图半左角 | 格网 cardS 裁 + 瓦按位取角 | cardL 32 |
| ⑥ 图标/文案底衬 | 无底盘（photo.badge.plus + 文案直落面上、.secondary） | 文案直落占位面 | photo 图标直落（textSecondary 0.3） | 图标/文案直落瓦面 | — |

ItemImageView（画廊瓦成图前/附件单图/链接封面共用承载）占位：默认支 Rectangle.fill(T.contentBg) + photo 图标 overlay；glassFace 支（GlassCompositeFace）仅首页封面两调用点（glassFace: true 恰 2、SK89-1 锁）——编辑器内无 glassFace 消费点。视频块加载/失败面 fill(T.contentBg) ×2（SK89-4）。文本块在编辑器内无卡面（行直坐页底），不在对比集。

**Web 同表**：.atomic-placeholder / .itc-placeholder / .itr-img / .gallery-empty-tile / .lkc-cover 全部 `background: var(--glass-content-bg)`，同变量同值（实色 #ffffff / 暗 #202024），**Web 无差层**；初版 §33 普查七面同漏 .atomic-placeholder（无害：其规则本已同引卡面变量），本批补入为第八面把锁补全。

**次级观察（非本次落码面）**：单图块失败态为无面条状行（图标 + 文案直落页底、竖 padding 10）、加载态为无面 ProgressView——与图文行/ItemImageView「失败/加载仍有占位面」不同。但其形态为行非卡、加载为瞬态，与本报「卡面色差」非同一对象；改面将动几何/高度，本批不动、登记留账待裁。

## 三、落点（单点收口）

`MomentApp.swift` ImageBlockView 空态支：`.glassCard(radius: Radius.cardL)` → `.contentCard(radius: Radius.cardL)`（半径/padding/LiftFrame 挂点全不动，几何零变更），分支注释同步改判并记沿革（误读变量名 → 实值实色 → 本批收口）。全仓编辑器块面至此玻璃合成零残留（LiftFrame 拾起框、首页卡、设置族面板为判外面、各自有锁）。

## 四、断言账（锁机制 + 负对照，全实跑）

- **S23-7 改判**（verify_ios.sh）：IB 段正向锁由 `.glassCard(radius: Radius.cardL)` 改 `.contentCard(radius: Radius.cardL)`（LiftFrame/padding 两项不动），注释记改判沿革；段提取跨数个视图，玻璃零残留锁由 SK89-7 以花括号配平段承担。
- **SK89-7 新增**（[89] 组内）：`body("ImageBlockView")` 段内 `.contentCard(radius: Radius.cardL)` 恰 1 且 `.glassCard(` 零残留——把修饰器形态面补入 SK89 普查全域，堵住本批的普查形态盲区。
- **Web §33 扩面**（verify_rustweb.sh）：普查清单补 `.atomic-placeholder` 为第八面（同引 --glass-content-bg 锁），✓ 串七面 → 八面。
- **EDT-67 登记扩**（plan_selftest_coverage.md）：取色面清单补「单图块空态面」，新增**同篇四卡同屏互等格**——同一备忘内单图块空态/图文卡/图文行/画廊同屏并置、逐面取色互等（差值 ≤ 采样容差）、任一面透出页底色即红，随 0.9.73 装机格。
- **负对照三件实跑恰红**：① 源码突变回 `.glassCard(...)` → S23-7 条件红（实跑段条件判 false）；② 同突变下 SK89 单跑恰红一条且点名 `SK89-7 ImageBlockView empty face`、余项不连带；③ Web 样式副本突变 .atomic-placeholder 底为 --fill-subtle → §33 恰红一条点名「单图块空占位 未引卡面变量」。突变全还原、复跑全绿。
- **对账**：verify_ios worktree 全量 783 ✓ / 7 ✗，红集与基线（同 worktree 改前）逐字一致（6 产物缺失类 + B16-24 仓外连接器漂移、与本线无交集）；verify_rustweb 171 ✓ / 14 ✗（全 dist 缺失类），§33 八面 ✓。棘轮不涉（本批段提取走花括号配平、不入 [73] 存量口径，同 SK89 先例）。

## 五、装机格

EDT-67 同屏互等格（见 §四）：0.9.73 装机后桥截图采样——同篇四卡同屏、单图块空态面与图文卡/图文行/画廊瓦逐面取色互等、深浅两态各一轮；兼判失败态条状行观感是否需另立面（§二留账）。

## 六、留账

1. 单图块失败/加载态无面（§二次级观察）：是否给面待用户/主线裁——给面则与空态同 contentCard 形态另批落码 + 断言。
2. 残余感知因素（inferred，非色差）：空图块面高（padding 24 + 一行文案）远小于图文卡图区 160 / 画廊瓦 366，面占比与边缘比例不同；画廊瓦无描边而 contentCard 系有 0.5 边——同色后若仍觉「不太一样」，先按此两项判读、再回 EDT-67 采样值定性，不先动色。
3. Swift 真编译归 0.9.73 组版 tree smoke（本机无工具链；本批改动为修饰器一词替换 + 注释，结构锁与段解析已过）。
4. 与 fix/card-zone-divider 线同动 MomentApp.swift 不同段（彼线图文卡/行接缝、本线图块空态面），组版合并时常规对账即可。

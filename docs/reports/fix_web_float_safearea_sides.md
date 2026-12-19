# fix_web_float_safearea_sides — Web 层外同病收口（浮动面两侧安全区公式）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 日期：2026-11-28
- 分支：`fix/web-float-safearea-sides`，基线 main `9ab0f2b`
- 起因：救援安全区普查（fix_rescue_safearea_census §3）登记
  的层外同病面——救援条/面板已由 8164752 修，本线收口其余
  浮动面；用户 2026-11-28 批准立线。
- 范围：只落码 + tree 自检，未部署、未推送（随 Web 下批合并）。

## 0. 口径

与 8164752 同式，按面形态选（安全区各面自答、运行时
env() 动态取值、禁写死单机数值）：

- 贴边浮动条/横幅（left/right 定位）：两侧
  `max(设计距, env(safe-area-inset-left/right))`。
- 单右锚面（right 定位、宽固定或内容宽）：右
  `max(16px, env(safe-area-inset-right))`；左侧无定位、
  左缘距由视口宽减右距与面宽决定，逐面论证不暴露（§2）。
- padding 守距面（全屏遮罩以 padding 为内容护距）：
  两侧 `calc(env(safe-area-inset-*) + 设计距)`，与该面
  顶/底既有公式同式（救援面板先例）。
- 备份确认底表 / bgSheet 为已定案原版公式，不动（普查
  §3 同判）。

## 1. 逐面表（§3 全表枚举，改前值 = 源码账）

| 面 | 形态 | 改前两侧 | 改后两侧 | 顶/底（未动） |
|---|---|---|---|---|
| `#mn-swupd` 更新条（index.html 外壳） | 底部贴边条，left/right 定位 | 写死 16 / 16 | max(16, env) 双侧 | 底 env+16 ✓ |
| `.backup-toast` 应用 toast（base.css） | 底部贴边条，left/right 定位 | 写死 16 / 16 | max(16, env) 双侧 | 底 env+16 ✓ |
| `.storage-readonly-banner` 只读横幅（panels.css） | 底部贴边条，与救援条同槽位 | 写死 16 / 16 | max(16, env) 双侧 | 底 env+16 ✓ |
| `.gesture-hint` 手势提示条（panels.css） | 底部贴边条 | 写死 16 / 16 | max(16, env) 双侧 | 底 env+20 ✓ |
| `.storage-blocked` 存储阻断面（panels.css） | 全屏 flex 居中遮罩，padding 守距 | padding 两侧写死 24 | 两侧 calc(env + 24px)（四边逐边式） | 顶/底本就 calc(env + 24px) ✓ |
| `.eb-badge` 错误徽章（base.css） | 右下单右锚，36×36 固定宽 | 右写死 16 | 右 max(16, env(right)) | 底 64+env ✓ |
| `.eb-panel` 错误面板（base.css） | 右下单右锚，宽 320 固定 | 右写死 16 | 右 max(16, env(right)) | 底 108+env ✓ |
| `.diag-export-btn` 诊断导出钮（panels.css） | 顶部单右锚，内容宽胶囊 | 右写死 16 | 右 max(16, env(right)) | 顶 env+7 ✓ |

不在本线面内：救援条/面板（8164752 已修、§13 (vii)
守）；`.backup-modal` / `.sheet-wrap` / `.bg-sheet`
（已定案原版公式）；`.splash`（底 env ✓、无两侧写死）。

## 2. 保留/单边论证

- 单右锚三面只改右：左侧无定位声明，左缘距 = 视口宽 −
  右距 − 面宽。eb-badge 宽 36：竖屏 393 时左缘距 341、
  横屏 852 时左缘距 757（改后右距 59），恒远大于左
  inset；eb-panel 宽 320：竖屏左缘距 57 > 竖屏左 inset
  0，横屏 473 > 59；diag-export-btn 内容宽（约 100），
  同理恒远。故左侧无暴露面，不套公式（救援面板卡本体
  「居中钳宽、缘距恒远」保留先例同理）。
- `.storage-blocked` 用 calc(env + 24) 而非 max：它是
  padding 守距而非定位距——设计距 24 是安全区之外的
  呼吸距，须叠加；且与其自身顶/底既有
  `calc(env + 24px)` 同式，内部一致。内容为居中
  empty-state、宽随内容，padding 即唯一护距。
- 纵向：八面顶/底改前均已消费 env（源码逐面核），无
  写死贴边项，不动。

## 3. 断言（verify_rustweb §25）

编号：本树（基线 9ab0f2b）末节为 §23，§24 已被三条在
跑线（批五 / 玻璃 / 设置重组）各自占用，故取 **§25**；
合并时若再撞号，按后到改号先例顺延改号。

- 逐面锁（规则块作用域提取、先剥注释）：双侧条四面
  left/right max 式在位 + `left/right: 16px` 写死零残
  留；单右锚三面 right 同式 + 写死零残留；阻断面
  padding 四边逐边 calc(env + 24px) 全式在位。
- 改后本机全量：**159 ✓ / 14 ✗**，14 红与基线逐字同
  集（全为 dist 未构建缺失类，本机口径）；基线为
  151 ✓ / 14 ✗，新增 8 ✓ 即 §25 八面锁，棘轮零增量。
- §13 (v) 连同评审：该锁对 #mn-swupd 只守底距
  `calc(env + 16px)` 与呈现值（底色/滤镜/圆角/钮值），
  不含 left/right——本线改式不触其锁面，§13 全绿如前。
- 负对照：.backup-toast 左侧回写死 16px → §25 恰红该
  一面（诊断点名「left 应为 max…；left 写死 16px 残
  留」两项），余七面全绿；恢复后 8/8 ✓。

## 4. tree 刘海视口实测（tests/probe_float_safearea.mjs）

方法与救援探针同：Chromium 154 + CDP
`Emulation.setSafeAreaInsetsOverride` 注入 iPhone 15 Pro
级 inset（竖屏 T59/B34/两侧 0；横屏 L59/R59/B21），env
探针元素逐跑对账全 OK。合成元素挂真实样式表（外壳取
index.html 全部 `<style>` 块；应用面取 tokens→base→
panels 级联子集——被测选择器仅定义于 base/panels，
editor.css 无同名规则，grep 核实），动画置 none 后读
rect 边距 / computed padding。量值（左/右缘距，px）：

| 面 | 竖屏 改前 | 竖屏 改后 | 横屏 改前 | 横屏 改后 |
|---|---|---|---|---|
| toast | 16/16 | 16/16 | 16/16 | **59/59** |
| 只读横幅 | 16/16 | 16/16 | 16/16 | **59/59** |
| 手势提示条 | 16/16 | 16/16 | 16/16 | **59/59** |
| swupd | 16/16 | 16/16 | 16/16 | **59/59** |
| storage-blocked pad | 24/24 | 24/24 | 24/24 | **83/83** |
| eb-badge 右 | 16 | 16 | 16 | **59** |
| eb-panel 右 | 16 | 16 | 16 | **59** |
| diag-export-btn 右 | 16 | 16 | 16 | **59** |

- 病灶 proven：改前横屏八面全不消费 inset（16/24 与竖
  屏同值），条端在挖孔区内 43px（59−16）。
- 修复 proven：改后横屏双侧条 59/59、阻断面 83/83
  （= 59 inset + 24 设计距）、单右锚 59。
- 竖屏零回归 proven：改前 = 改后逐值相同（inset 0 时
  max/calc 恒等于原写死值）。
- 探针期望对账全过（PROBE PASS）。

## 5. 表外发现（只登记，不在本线改）

全仓复扫另见编辑器顶行簇同病形态，但不在普查 §3
表内、且带对齐耦合，未擅动：

- `.editor-fab.left`（left:16）/ `.editor-fab.right`
  （right:16，editor.css:227/231）：编辑页浮动圆钮，
  顶 env+7 已消费、两侧写死。
- `.editor-menu-panel, .editor-export-panel`
  （right:16，editor.css:1220）：下拉面板右缘须与右
  fab 右缘对齐——改 fab 必须同改面板，否则横屏错位。
- `.editor-title-dock`（left/right:62，editor.css:1183）：
  标题胶囊居中预留距与 fab 位置耦合（62 = 16 + 46）。
- 建议另线按「顶行簇」整体办理（fab + 面板 + dock
  预留距同笔），本线仅登记耦合关系备查。

## 6. 留账

- 真机格（WebKit 终判）：部署后 iPhone 横屏逐面目检
  ——触发 swupd 更新条 / 任一 toast / 只读横幅 /
  storage-blocked / 诊断页导出钮，确认条端不入挖孔
  区；Chromium 口径 ≠ WebKit 终判。
- 行为零改动：八面显隐/文案/动作/动画声明未动（diff
  仅边距公式与 toast 注释沿革一行），§13 (v) 呈现对
  齐锁全绿为佐证。
- dist 未在本线构建（样式改动经探针挂真实样式表实测
  覆盖）；Web 下批合并时按惯例 tree 构建 + verify 全
  量复跑。

## 7. 分级结论

- **proven**：八面改前两侧写死的源码事实；横屏改前
  16/24 不消费 inset 与改后 59/83 的探针实测；竖屏改
  前改后逐值相同；§25 锁与负对照；env 注入逐跑对账。
- **inferred**：无。
- **unknown**：WebKit 真机 env 取值与合成——§6 真机格
  待验。

- **合并改号落定（0.9.69 组版）**：本线 verify_rustweb 锁自带号 §25，合并时 §24–§28 先到、本锁改号 **§29**（脚本节头与索引注释已同步）；文中 §25 指本线锁处一律以 §29 读。

# iOS 键盘白角复发根治（2026-12-16）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-16
> 结论状态：已被 docs/reports/fix_ios_launch_underlay_spin_20261216.md 取代

用户真机（1.3.7）：首页搜索、天气 key 两面键盘本体左右上角两侧白色背景。编辑页达标（自然基准）。

## 白区几何判清

白区为键盘圆角外侧三角区（圆角外、键盘矩形内），非键盘本体顶角内：模拟器同象复现（run 49693977508，搜索/天气浅色 y=1678 左右缘 (255,255,255)、键盘内 (225,227,232)、页底 (218,227,240)）。

## 定因（判别实验，严格 27.2）

- 容器/underlay 帧账（run 49687903050 dump）：容器与 underlay 皆 402x874 bottom=874，未被键盘收缩——「underlay 未覆盖键盘区」证伪。
- 全关键盘适配层对照（run 49696860650，search-off：升起前关涂色、删 underlay、清祖先/窗底色）：角区仍 (255,255,255)——涂色机器与 underlay 旧位皆非根因层，亦非治层。
- 纯 UIKit 对照（run 49700096036，蓝底模态 UITextField 键盘真升起 402x328@546）：角区 (0,136,255)=底色，键盘内半透明合成 (183,214,244)——系统自适应基线正常，半透明合成认绘制面。
- 红底判别（run 49703103468，窗根视图背部满幅红 UIView）：搜索角区 (255,0,0) 红——角区透窗根视图背部的 UIKit 绘制面；SwiftUI T.bg 色层与容器内 underlay 不在远程键盘 backdrop 采样面内，故旧 underlay 位角区回落白。
- 上一轮变体实证 underlay 在窗根视图背部时角=页底，生产落位却在容器内——落位与实证不一致即复发根因。

结论：远程键盘 backdrop 只采样窗根视图层级内的 UIKit 绘制面。根治=满幅背景延展单层移至窗根视图背部，键盘玻璃半透明合成与角区透出全走系统行为；删涂色机器，不叠补丁。

## 修复

- `MomentStatusBarRoot.swift`（594→398 行，净删约 200 行）：删 paintKeyboardWindow 私有类名遍历涂透明、scheduleKbRepaint 落定重涂、祖先链逐层涂色、容器内 underlay、host.onLayout 重涂接线；新增 viewDidMoveToWindow 窗根背部 underlay 单层（T.bgUI 动态色、autoresizing、Diag `APP kb underlay root-back`）；KBDIAG 保留改 didShow 触发。
- KBW 锁改判（血统注）：KBW-4 窗根背部 underlay、KBW-5 禁键盘窗涂色、KBW-6 禁祖先链、KBW-7 禁容器内 underlay、KBW-8 判别景注册、KBW-9 KBDIAG didShow；本地 KBW python 段实跑 `KBW OK`。

## 过度适配审计

| 层 | 引入原因 | 删后后果（判别实证） | 去留 |
|---|---|---|---|
| paintKeyboardWindow 私有类名遍历涂透明 | 12-11 白角采样涂色演进 | off 对照角区同白；plain 开/关同蓝 | 整删 |
| scheduleKbRepaint 落定重涂+节流+settle | 12-15 深→浅残留深色条（采样时代） | 采样已退役，重涂对象不存在 | 整删 |
| 祖先链逐层 T.bgUI 涂色 | P2 容器收缩露祖先白 | backgroundColor 非绘制面、backdrop 不采样 | 整删（容器底单行保留供带区采样） |
| 容器内 underlay | 12-15 变体实证误落位 | 不在采样面，角区同白 | 删旧位，移窗根背部单层 |
| KBDIAG | 真机日志定位白层归属 | 纯诊断不改行为 | 保留（didShow 触发） |
| SearchFocusGate verify/retry（线 A 面） | 搜索久置弹不出键盘 | 本线未动，归线 A 单账化 | 本线不删（跨线登记） |
| dismissKeyboardForSurface（弹窗面） | 输入态弹窗收键盘裁定 | 本线未动 | 保留（用户裁定面） |

收敛后键盘角区机制只剩：窗根背部满幅 underlay 一层 + 系统半透明合成。背景满幅延展走 UIKit 绘制面，SwiftUI T.bg 继续供页面视觉底色（两面同值 T.bgUI/T.bg 单源）。

## 系统基线证据

- plain UIKit 蓝底：角=底色、键盘内半透明合成——系统基线。
- 编辑页真机达标：编辑承载为 UIKit push 承载、背景面为 UIKit 绘制（MemoBackground veilView 等），在 backdrop 采样面内——与定因一致。
- 官方口径：键盘为半透明玻璃/backdrop，采样其下内容自适应；背景延展须落绘制面（上一轮报告同账）。

## 覆盖账

| 面 | 证据层级 | 结果 |
|---|---|---|
| 首页搜索竖屏浅/深 | 模拟器严格 27.2 像素 | 待修复后 run |
| 天气 key 竖屏浅/深 | 模拟器严格 27.2 像素 | 待修复后 run |
| 首页搜索横屏 | 模拟器矩阵像素 | 待修复后 run |
| 天气 key 横屏 | 模拟器矩阵像素 | 待修复后 run |
| Duo 折叠/展开搜索+天气 | 模拟器矩阵（iPhone Duo iOS 27.2 在设备表） | 待修复后 run |
| 编辑页 | 真机已达标（12-15）+ kb-paint-appearance 景 | 修复后景复跑 |
| 标题/链接表单/斜杠/原子面板/音乐 URL | 同根 underlay 覆盖，代码层同账 | 未逐面模拟器验，登记 |
| 真机终判 | 用户 | 未报，不记通过 |

## 未验/真机日志需求

真机复现后回传 Diag 日志：看 `APP kb underlay root-back`（underlay 在位帧）与 `KBDIAG begin` 段（firstResponder、窗账 underlay 帧/bg、键盘容器帧）。若角区仍白，KBDIAG 窗账可判 underlay 是否被其他层盖住。

## 代码层对账（2026-12-16 12:52 用户口径：模拟器停、代码层排查+落码+分层诊断）

通读面：`MomentStatusBarRoot.swift` 全文、`MomentApp.swift` 根容器、`MomentHomeHeader.swift` 搜索路径、`MomentEditorTransition.swift` 编辑承载、`MomentSettingsWeather.swift` 天气字段。

### 外部分析三来源裁决

| 来源 | 裁决 | 代码证据 |
|---|---|---|
| ① 外层宿主（UIInputSetHostView 等）不透明兜底、旧类名清错层 | 排除（本地宿主兜底）；修正为远程回落 | 生产键盘宿主类名触点=0（grep：`UIKeyboardItemContainerView` 仅 Sim 判别景；键盘通知仅编辑避让/搜索门/诊断三处）。12-15 layer dump 本地宿主 clear；off 对照（全关适配）角区同白——本地宿主层非白源亦非治层。白底归属=远程 backdrop 采样面内无绘制时回落外观白（红底景角红实证采样面=窗根 UIKit 绘制面） |
| ② underlay 白色/被键盘矩形截断 | 排除 | 白带像素 (255,255,255) vs underlay 色 T.bgUI 浅色 (218,227,240)；underlay 帧=rootView.bounds+autoresizing 满幅（StatusBarRoot installKbUnderlay），kbPad/避让只动内容滚动不裁 underlay（underlay 在窗根背部、非内容树） |
| ③ settle/去抖重涂清错层 | 已退役零残留 | grep 生产 `paintKeyboardWindow`/`scheduleKbRepaint` 零命中；KBW-5 锁禁回归。现行键盘通知处理无重涂调度 |

### 第二份分析三假说裁决

| 假说 | 裁决 | 代码证据 |
|---|---|---|
| ① 搜索走不同宿主路径、旧类名没命中 | 修正成立：差异在绘制覆盖不在宿主类名 | 搜索=自定义 SwiftUI TextField+FocusState（HomeHeader searchCapsule/HomeSearchFieldRow），非 .searchable。编辑页=UIKit 承载+MemoBackgroundLayerView 帧=view.bounds 满幅 UIKit 绘制（EditorTransition:218-220,299-300）故角区达标；首页/天气 SwiftUI 托管，T.bg 色层虽 ignoresSafeArea [.container,.keyboard]（MomentApp:208）仍白——SwiftUI 色层与容器 backgroundColor 皆不在 backdrop 采样面（fieldbg/windowbg 变体实证） |
| ② SearchFocusGate 双账重建时序 | 排除 | 白带在落定保持态全程在场（typed 后截图），gate 只在置焦后验焦/辞焦（HomeHeader:406-529），不触任何背景层；时间相关性不成立 |
| ③ 搜索态专属白色层 | 排除 | 搜索态覆盖层仅玻璃胶囊（HomeHeader:281-320 glassControl、高 66、位于键盘上方）；首页无 kbPad 白层代码；白带几何在键盘矩形内圆角外，与胶囊位置无关 |
| 「旧机制只覆盖编辑页」 | 修正 | 机制作用域全局（根容器 StatusBarRoot）；覆盖差异在绘制覆盖：编辑页自带满幅 UIKit 绘制面，首页/天气由根 underlay 进采样面补齐 |

### 落码账（本轮，删层优先）

- underlay 硬化：`isOpaque=true` 显式；superview 校验重装（根视图变更脱离采样面时单点重装，布局期幂等）；安装行带 `surface=window-root`。
- 分层决策账 `kbDecisionLog`（didShow 单行 info 常开）：`APP kb decision coverage=<root-underlay|none:*> host=<clear|opaque:类名> style= kbTop= firstResponder=`——绘制覆盖/本地宿主层/外观/FR 四层。只读判定不清层（证据不支持清层；host=opaque 实锤时再单点清）。
- KBDIAG 全树开关化：`moment.kbdiag.tree` 默认关，决策行常开，生产不常驻刷屏。
- 外观切换账：trait style 变化记 `APP kb underlay trait style= color=dynamic-reresolve`（动态色自动重解不重涂）。
- 注释漂移清理：P2 祖先链段、applyBackdrop 段与现行代码对齐。
- 静态锁 KBW-11..14（决策行/开关门/重装校验/trait 账），负对照实测：删任一即红。KBW 整段本地实跑 `KBW OK`。

### 分层诊断覆盖表

| 层 | 决策点 | Diag 行 | 锁 |
|---|---|---|---|
| 绘制覆盖 | underlay 在窗根背部+帧覆盖窗 bounds | coverage=root-underlay / none:原因 | KBW-13 |
| 宿主层 | 本地宿主类名层不透明覆盖判定（深度 12 扫描） | host=clear / opaque:类名 | KBW-11 |
| underlay 安装 | 安装/重装+帧+采样面归属 | APP kb underlay root-back … surface=window-root | KBW-4/13 |
| 外观切换 | style 变化动态色重解 | APP kb underlay trait style= | KBW-14 |
| 全树账 | KBDIAG 树 dump（开关） | KBDIAG begin/end | KBW-10/12 |

### 待验收清单（消费门禁）

verify_ios 整档；严格 27.2 景 kb-paint/home-search-kb/kb-search-dark/kb-plain-field/天气 key/search-hold/bg-popup-kb；白带扫描（首页搜索+天气，竖屏/横屏/Duo 折展，浅/深，边缘纯白段=0、角区=页底）；真机终判归用户（日志看 APP kb decision 行）。

### 第三份分析纳入（2026-12-16 12:54）

- underlay 定性修正：必要适配、覆盖作用域错（不再算过度）。首页搜索态 underlay 逐项代码证据：父容器=窗根视图（`window.rootViewController.view`，StatusBarRoot installKbUnderlay）；帧=`rootView.bounds`+autoresizing 满幅，不随 SwiftUI keyboard safe area 收缩（UIKit 层在 SwiftUI 安全区体系之外）；裁剪：rootView 默认不裁剪（clipsToBounds/masksToBounds 皆默认关，代码未开），underlay 帧=父 bounds 无溢出可裁；z 序=`sendSubviewToBack` 背部第一层，内容在其上正常绘制、角区透出其绘制面；延伸至键盘 frame 下方：键盘 frame ⊂ 窗 bounds，满幅帧几何覆盖（判别景帧账 run 49687903050：402x874 bottom=874）。编辑页正常证明机制能工作，问题在首页路径无 UIKit 绘制面——窗根方案即解耦：背景绘制层（UIKit underlay）与内容避让层（SwiftUI kbPad/安全区）天然分离，禁止全局 ignoresSafeArea(.keyboard) 放出内容（现行仅 T.bg 色层 ignoresSafeArea [.container,.keyboard]，MomentApp:208，属色层非内容层，且已被实证不在采样面，保留作视觉底色不作采样依赖）。二选一裁决：窗根 UIKit 方案成立（红底景同位实证），不叠 SwiftUI 背景层第二层。
- Diag 闭环判据：`APP kb decision coverage=root-underlay` 为验收判据，门禁景 workflow 断言此行在 diag 文件在位 + 景内 coverage/host 双 PASS。归属非 underlay→查裁剪/safe area；归属 underlay 仍白→回查玻璃采样/外观回落。
- 旧补丁收口：settle/去抖重涂已删，A/B 白带对照见下；SearchFocusGate 单事实源收敛归线 A（holds 主判+didShow 辅助+verifying 账已合 main），本线不强改（代码证据：gate 不触背景层，改之只增合流冲突面，登记）；KBDIAG 已开关化；dismissKeyboardForSurface/kbPad 保留（用户裁定面/内容避让层）。
- 适配性质：iOS 26/27 Liquid Glass 键盘 backdrop 采样回落的新适配（满幅绘制面进采样面）+ 旧层叠减法（涂色机器/重涂/祖先链整删）；underlay 保留并修正覆盖作用域。

### A/B 白带对照（删层前后）

| 面 | 删层前（旧基线图实测） | 删层后（本线门禁） |
|---|---|---|
| 横屏搜索 | 纯白带 y534–589（55px@3x） | 待门禁扫描 |
| Duo 折叠搜索 | 纯白带 y1122–1177 | 待门禁扫描 |
| Duo 展开搜索 | 纯白带 y1215–1270 | 待门禁扫描 |
| 竖屏搜索/天气 | 真机白角（1.3.7 用户图） | 待门禁扫描 |

### 验证层级变更（2026-12-16 13:04 用户裁定：取消模拟器白带量测，转真机验证）

白角验证层级改记：**代码层对账+静态门禁（verify_ios 整档含 KBW-1..14 与负对照），模拟器白带量测与验证图取消，真机终判归用户**。A/B 对照「删层后」列以真机终判填，不再出模拟器图。

真机核查点（装包后逐项）：
1. 首页搜索点开键盘：左右上角外侧透页底（灰蓝），无纯白三角/白带；横屏、Duo 折叠/展开同查。
2. 天气页点 Key 输入框：同上（SecureField 截图抹白为系统防推断，不计）。
3. 深色模式两面同查（深色回落黑与页底同色，白带本不显，查角区与页底一致）。
4. 编辑页键盘角区不回归（原达标面）。
5. Diag 判读：日志找 `APP kb decision coverage=root-underlay host=clear`——coverage 非 root-underlay 则查 underlay 归属（none:no-underlay=未安装、none:misplaced=根变更未重装）；host=opaque:<类名> 即本地宿主兜底实锤，回传日志单点清该层；coverage=root-underlay 且 host=clear 仍白，则回查玻璃采样/外观回落（reduceTransparency 同行在账）。深查时开 UserDefaults `moment.kbdiag.tree` 取 KBDIAG 全树账。
6. 外观深→浅切换后键盘角区跟随（trait 账 `APP kb underlay trait`）。

# 0.9.71 装机桥验收遗留四项：定性与修复（fix_bridge_verify_followups）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


- 分支 `fix/bridge-verify-followups`（基线 main `1bec417` / 0.9.71），
  本线只落码 + 本机自检，不出包不推送，随 0.9.72 组版。
- 提交：① `28840b6`（image.item 分键）② `25b642d`（占位格派生 +
  T24-14 扩 ④）③ `bf8d9d0`（EDT-66 滚入视口）④ `3450e93`
  （settings 回根）⑤ 尾笔（verify [87] + 矩阵登记 + 本报告）。
- 总定性：**四项均为探针/场景面缺陷，app 渲染与状态机无缺陷**
  （逐项证据分级见下）。四项修复都落在出问题的一面（探针量法 /
  场景驱动 / 注册面地标），未动 app 行为面与任何判据阈值。

## 一、gallery_add_append step4 色调断言全 none（EDT-63）

**症状**：0.9.71 装机两跑同红；模型面（items 序/块清单）与落盘
断言全过；step4 `appended_tiles_render` 三瓦 tone 实际值全
`none`，追加前原瓦同读 none。本景（EDT-63）自 0.9.68 落码后
0.9.71 验收为史上首次设备跑。

**定性：探针地标失配（proven，源码级）；app 无缺陷。**

- 读面链：场景 `faceState("image.item", fid, "tone")` →
  UITestRegistry 条目 state 闭包 → `imgToneHex(loader.image)`；
  后者在图未载时回空串而非 nil，故实际值印 `none` ⟺ **注册条
  目缺失**（形态判别 proven）。
- 注册键 `image.item` + instance=`fileId ?? urlString ?? "none"`
  由 ItemImageView **全部调用点共用**：画廊瓦、附件单图面、链
  接卡封面、首页方图卡封面、首页列表图卡封面（MomentApp.swift
  五处）。「键 ≡ 画廊瓦」的地标假设不成立（proven）。
- 注册表语义（MomentBridgeUITest.swift UITestRegistry）：同键
  后注册者夺键（清前属主 ownedKey）、注销只认属主——读数可落
  到他面 loader 或在属主注销后悬空。
- 夹具 .media 篇的首页封面派生 = 文档序第一张自有图 = 画廊首
  项 ga（`att-uitest-ga`），同 fid 冲突在夹具内必现；trim/
  append 的 persist 引发首页重演算，竞态时序与两跑同红相容
  （具体夺键/悬空窗口序列为 inferred——设备侧无注册表时序日
  志，不冒充 proven）。
- 已排除：ImageLoader/ImageLoadGate 键控闸门、Library.
  attachmentData 读面、putAttachment 预热、编辑器容器物化
  （VStack 全量）、BlockRow 分发、ItemImageView 本体在 0.9.71
  的改动面（diff 仅手势/谓词面）。

**修复**（提交 ①）：
- `ItemImageView` 加 `anchorScope: String = ""`：instance = 空
  时裸键、非空时 `域 + ":" + 裸键`。画廊瓦不传（保持裸 fid，
  全部既有场景读点——GalleryFollow 三步、AddAppend、
  image_block_seated_load 的 integrity 格——零改动）；首页两
  封面传 `"cover"`、链接卡封面传 `"link"`、附件单图面传
  `"att"`。
- GalleryFollow.followStep 的红残留扫描（`all()` 全集查
  ff0000）限定 instance ∈ mediaFids 裸键集，封面条目不再污染
  瓦面判读。
- tilesStep 的 actual 改分层复合读数（每瓦
  `missing | img=/fail=/tone=`），再失败可定位断层（条目缺失
  /未出图/失败/tone 不符）。
- 锁：verify [87] BF87-1 普查（声明/组合在位、调用点恰 5、
  带域恰 4 且分布 cover×2/link/att、galleryTile 段内无
  anchorScope）。负对照已验：副本上摘 link 域 → 普查恰红
  `link scope census != 1`。

## 二、标题占位光标偏差 2.7pt（EDT-62 占位格）

**症状**：`title_center_geometry` 的
`placeholder_caret_at_block_start` 两跑同值 c=173.3 /
blockL=176.0、判据 |c−blockL| ≤1.0 红；短展示/短编辑/长截
断/居中四格全过（皆设备真读量）。

**定性：探针量法基线漂移（proven 结构面）；app 无缺陷、光标
非回归。**

- 失败格是全景**唯一以派生量为参照**的格：c 为 caretRect 设
  备真读；p=（占位块两缘）旧派生 = `ph.size().width / 2` 加减
  textRect 中心——宽基是占位属性串的 advance 和，其字体经
  FontHub 类别构造（TitleTextField.applyFont）。
- 空字段 caret 由**字段现行字体**治理：`f.font` 经
  `adjustsFontForContentSizeCategory = true` 按视图类别自动缩
  放，与占位串字体不同基。两基差一档（14pt → ≈15.65pt）时，
  块缘恒偏 (15.65−14.0)×3/2 ≈ 2.5–2.7pt，与实测 2.7pt 逐值
  相容（档位差的具体档位组合为 inferred，pf/ph 对照读数已
  随修复落码、复跑可判）。
- app 侧：空文本 caretRect 覆盖恒零（0.9.68 强制居中已整段
  撤销、T24-14 ① 锁）、光标即系统原行为——用户 2026-11-28
  裁定的口径本身；且 caret 偏差在 0.9.67 时代同为 23.2（=
  196.5−173.3，中心口径换算）恒定未动。用户目检锚（光标在
  「无」字之前）现行形态仍成立（caret 在绘制块起始缘左侧
  2.7pt、仍在字前）。

**修复**（提交 ②）：只修量法、不动判据、不动 app 落点。
- `titleGeometryString()` 的 p= 改经 TextKit 派生：以字段现
  行字体 + 占位串自带字距/段落样式、在 textRect 宽容器
  （lineFragmentPadding 0）内布局占位串，取
  `usedRect(for:)` 两缘换窗口坐标——与 caret 同基同引擎。
- 几何串加 `pf=`（字段现行字体点数）/`ph=`（占位串字体点
  数）对照段；探针透 `fieldFontSize`/`placeholderFontSize`；
  场景断言 actual 附 `pf=/phf=` 两读数。
- 锁：T24-14 扩 ④——派生形态锁（usedRect 在位、
  `ph.size()` 零残留、pf/ph 段与 payload 键在位）；判据
  （块起始缘参照、≤1.0）与 ①②③ 不变。负对照已验：副本回
  退旧派生（改 usedRect 名 + 复入 size() 字面）恰红两条、
  新形态全绿。
- 旧量法红/新量法绿的设备对照：旧派生在验收两跑产出
  blockL=176.0（偏差 2.7 红，已记录）；新派生绿待 0.9.72 复
  跑格确认（见 §五）——若复跑 pf=phf 且仍红，则字体基理论
  被推翻、定性重开（届时以 pf/phf 与新 blockL 三读数再判），
  本报告不预判。

**附带观察（inferred，不在本线修）**：若复跑证实 pf≠phf，
即 FontHub 类别与视图类别存在一档差——其影响面是全应用
hub 缩放字体，归 Dynamic Type 线（FontHub 同步机制）判读，
不在本项落点面。

## 三、EDT-66 lifecycle 第 2/3 卡进入超时

**症状**：`card_edit_chrome_lifecycle`（.mediaOpen 夹具）逐卡
循环中第 2/3 卡（image 尾卡、imgTextCard）enter 超时；机制已
在首卡 image 与 `card_edit_chrome_gallery` 单卡景 proven。

**定性：场景驱动可达性（任务交接定性 + 源码核对相容）。**
拾起与卡菜单呈现以目标行在编辑器视口内为前提；夹具内居后
的卡在前卡进出与内容位移后落视口外，enter 的两轮询（菜单在
席 / cardEditBlockId）恒超时。状态机本体（进入单点/谓词/半
径派生）由 verify [86] CE86 锁且首卡设备 proven，非 app 缺
陷。

**修复**（提交 ③，场景面）：
- `UITestScenarioCardEditChrome.enter` 前置 `ensureVisible`：
  行帧经注册面 `frameInWindow()` 真读，未入带（带 = minY
  ∈ [170, 520]）时经 `editor.scroll` 驱动面（setContentOffset
  同体）以 `offsetY + (minY − 200)` 滚至目标位，复读帧入带
  （[150, 560]）为准再拾起；滚动面/行帧缺失（双栏等形态）
  时直通拾起、保持原行为。cycle 与 switch 两步共用 enter、
  同步受益；.media 单卡 gallery 景行恒在带内、行为不变。
- 顺修 `exclusive_*` 断言 actual 硬编码 `"some row on"`
  （pass 时文案与实测相反）：改按实测生成（列在席他行型，
  无则 `all other rows off`），pass 值随之改读 onOthers 为空。
- 锁：verify [87] BF87-3/4（ensureVisible 定义在位、enter 内
  先于 pickup、硬编码字面零残留、实测 actual 在位）。负对
  照已验：副本改名回根前置调用点 → 恰红（settings 侧同组，
  见四）。

## 四、settings 场景步 5 surface_missing（SET 群）

**症状**：`settings_surface_roundtrip` 步 5（languageStep）
guard 取不到 `settings.view`、以 `surface_missing` 收步；步
4（bridgeStep）停在桥子页为验收实见。

**定性：场景导航时序（proven，步形源码级）；无 app 缺陷证
据。**
- bridgeStep 步末 `closeRoute` 后轮询 `route == ""`，却以
  `done: { _ in }` **忽略轮询结果**、断言（桥面在席/状态可
  读）全过即 ok 收步——回根未落定时，失败被推到下一步的根
  面 guard 以 surface_missing 误报在错误步位。
- 同一 closeRoute 路径在天气/诊断腿同跑皆成（步 2/3 后续步
  guard 皆过），设置根面注册与路由本体无缺陷证据；桥页在
  验收时处于桥连接活跃态、回根为何慢/未落（≥5s）为
  unknown，不冒充定性。

**修复**（提交 ④，场景面）：
- bridgeStep：回根轮询结果入断言 `bridge_returned_to_root`
  （回不到根面即本步红，actual 带 route 现读）。
- languageStep 前置 `ensureSettingsRoot`：根面不在席或
  route 非空时先经根面 closeRoute 驱动回根、轮询落定（根
  面在席且 route="")后才取根面进语言腿；失败归本步（note
  明示 `settings root not reached before language leg`），
  不再以 surface_missing 误报。
- 锁：verify [87] BF87-4（与 BF87-3 同组：回根断言名、
  ensureSettingsRoot 定义与语言腿调用点在位）。负对照已
  验：副本改名调用点 → 恰红 `language leg root prologue
  missing`。

## 五、对照结果与本机自检

- verify_ios.sh 全量双跑对账（本机，基线 1bec417 独立
  worktree vs 本分支）：**红集逐字一致（6 = 6）**——六条皆
  本机无构建产物类环境红（ipa 不存在、产物缺 Assets.car/
  开屏矢量/语言包、签名工具缺失），两侧同红、与源码无关；
  **绿集 780 → 782**，差集恰为预期三行：新增 BF87-1 ✓、
  BF87-3/4 ✓，T24-14 ✓ 文案扩字（断言本体两侧皆绿、④ 新
  条款已生效判过）；棘轮行逐字一致（PD73 stock: CNT=406
  （cap 406）/ PRES=1408（cap 1408）/ FLOOR=34），**零增
  量**。产物类六红归 0.9.72 组版 tree smoke 的构建产物在
  位后自清（基线在 tree 为 ALL GREEN 790 ✓ 先例）。
- 负对照三件（副本手法、均已实跑）：T24-14 ④ 回退旧派生恰
  红两条；BF87-1 摘 link 域恰红一条；BF87-3/4 改名前置调用
  恰红一条。
- Swift 编译级自检：本机无 Swift 工具链（分工口径），语法面
  经逐 hunk diff 复核 + verify 源码锁全过；真编译归 0.9.72
  组版 tree smoke_ios.sh 全序（cargo test → FFI → 构建 →
  verify），红先修不发。
- 自检矩阵登记：plan_selftest_coverage.md 头部增补 + §4.14
  增补记录 + EDT-62/EDT-63 两行状态注（行数不变 160）。

## 六、留待 0.9.72 装机复跑格清单

1. **gallery_add_append**（EDT-63）：全九步；重点 step4
   `appended_tiles_render` 转绿，且 actual 分层读数三瓦皆
   `img=true/fail=false/tone=` 目标值。同键空间回归：
   **gallery_items_follow** 全步、**image_block_seated_load**
   （integrity 格读瓦面 tone）不回潮。
2. **title_center_geometry**（EDT-62）：全四格；重点占位格
   `placeholder_caret_at_block_start` 转绿，actual 附
   pf/phf——**无论绿红都回收 pf/phf 两值**：pf≠phf 证字体
   基差一档（量法改判闭环 + 附带观察转交 DT 线）；pf=phf
   且仍红则定性重开。用户目检锚并行：新篇空标题光标在
   「无」字之前。
3. **card_edit_chrome_lifecycle**（EDT-66）：cycle 三卡
   （image fid / image url / imgTextCard）进入→半径 25.0→
   退出全轴 + switch 格；**card_edit_chrome_gallery** 回归
   不变。
4. **settings_surface_roundtrip**（SET 群）：全七步；重点步
   4 `bridge_returned_to_root` 与步 5 语言腿
   （language_page / lang_switch_renders / lang_restored）
   全过；若步 4 新断言红而步 5 经前置自愈过——回根慢的设
   备侧时序即坐实，另立桥页回根时序格跟进。

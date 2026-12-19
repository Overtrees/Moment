# P-06 原生 VoiceOver 标注补齐（2026-12-03）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

> 状态：进行中（普查定案 → 落码 → 断言 → tree 验证 → 合入 main）
> 基线：main ccaed8d5；分支 feat/voiceover-labels-20261203

## ① 普查（全 App 可交互元素，逐面）

基线实测：`accessibilityLabel` 全仓 13 处（DiagView 导出钮、EditorHeader 返回/完成、Settings 返回、Weather 显隐、TextSize 滑杆、Splash 图标、RecycleBin 两钮、Drag 工具条 spec 驱动、Permissions 行钮 helper）。其余可交互面按下表定性（已有=✓ / 缺失=✗→本批补 / 豁免=登记理由）。

### Button 类
| 面 | 元素 | 定性 |
|---|---|---|
| MomentDiagView:737 | 日志查看页返回 chevron 图标钮 | ✗ → common.back_aria |
| MomentDiagView:102 | 自动删除 Toggle("") 空标签 | ✗ → diag.autodel |
| MomentDiagView 其余钮（等级/路由/导出/归档行） | 含 Text | ✓ |
| MomentEditorHeader:576 | 头像钮（AvatarView 无文） | ✗ → editor.avatar_aria（键已存在、此前零消费） |
| MomentEditorHeader 返回/完成 | 已有 back_aria/done_aria | ✓ |
| MomentHomeHeader:66 | 首页头像钮（→设置） | ✗ → 新键 a11y.home_avatar |
| MomentHomeHeader:227 | 搜索清除 × 图标钮 | ✗ → empty.clear_search |
| MomentHomeHeader:102 | 紧凑标题钮（CompactTitle 含 Text） | ✓ |
| MomentHomeGrid 空态/新建/卡菜单钮 | 含 Text/Label | ✓ |
| MomentRescue:526 | 看门狗条关闭 × 图标钮 | ✗ → 新键 a11y.watchdog_dismiss |
| MomentEditorViewPanels:359 | 导出面板返回 chevron | ✗ → export.back_aria |
| MomentEditorViewPanels:52 | 背景色板 8 色点（纯色圈无文） | ✗ → a11y.bg_color + bg.color_N 名，选中态 isSelected |
| MomentEditorBlockRow:340 | 待办复选钮（纯图标） | ✗ → a11y.todo + value 已完成/未完成 |
| MomentEditorViewContent:417 | 双栏 Toggle("") 空标签 | ✗ → menu.twopane |
| MomentEditorViewContent:199 | 反向链接行（Text 标题） | ✓ |
| MomentMdBlockViews:470 | Callout 折叠钮（图标+标题 Text） | ✓ |
| MomentSettings/语言/字号/天气各行钮 | 含 Text 或已有标注 | ✓ |
| MomentPermissions:769 | 权限行钮（rowContent 含 Text） | ✓（行内文本合成） |
| MomentDrag:756 | UIKit 编辑工具条（spec.label 走 Lang.t） | ✓ |

### 点按面（onTapGesture / imageFaceHit）
| 面 | 元素 | 定性 |
|---|---|---|
| ImageFaceHit ×10（BlockViews 250/305/346、AttachmentBlocks 180/473/603、ImageViews 635 等） | 图面点按单点修饰器 | ✗ → 修饰器加 a11yLabel 入参，各面传语义名（附件面用文件名、余用 a11y.image） |
| MomentBlockViews:358 | 画廊瓦移除 ×（编辑态纯图标点按） | ✗ → a11y.remove_image + isButton |
| MomentAttachmentBlocks:193 | 附件文件行点按（打开/分享） | ✗ → combine + isButton |
| MomentCardBlockView:449 | 音乐文件行点按（分享） | ✗ → combine + isButton |
| MomentAttachmentBlocks:486 | 图文说明文字点按编辑 | ✗ → isButton + hint a11y.tap_to_edit |
| MomentCardBlockView:169/255/338/420 | 链接/音乐卡整卡点按打开 | ✗ → combine + isButton |
| MomentHomeGrid:299/722 | 首页备忘卡（网格/列表）整卡点按 | ✗ → combine + isButton |
| MomentRecycleBin:412 | 回收站行（多选态点按切换选中） | ✗ → combine + 选中 value（多选态） |
| MomentVideoViews:188 | 视频失败面点按重试（含重试 Text） | ✗ → combine + isButton |
| MomentMdBlockViews:581 | MD 预览点按进编辑 | ✗ → contain + 自定义动作「编辑」 |
| EditorMenus:30/176、EditorView:348、EditorViewPanels:221、RecycleBin:441、SettingsBackup:389 | 面板/底表遮罩点按关闭 | 装饰性冗余关闭路 → accessibilityHidden(true) |
| EditorView:283 内容区点按、EditorViewContent:165 落焦热区、EditorBlockRow:305 行汇聚手势 | 容器级手势、不生成 a11y 元素，动作另有等价路径（完成钮/文本块直达） | 豁免登记 |

## ② 落码账（已落，分支 feat/voiceover-labels-20261203）
- 五语键 a11y.* ×11（home_avatar / watchdog_dismiss / todo / todo_done / todo_pending / remove_image / image / tap_to_edit / selected / not_selected / bg_color），五包 531→542 键、格式零漂移；既有零消费键 editor.avatar_aria / common.back_aria / empty.clear_search / export.back_aria / menu.twopane / diag.autodel / bridge.enable / bridge.notify 同批接上消费点。
- Button/Toggle 补标：DiagView（Toggle→diag.autodel、返回钮→common.back_aria）、EditorHeader 头像钮→editor.avatar_aria、HomeHeader 头像钮→a11y.home_avatar + 清除搜索→empty.clear_search、Rescue 看门狗关闭→a11y.watchdog_dismiss、EditorViewPanels 导出返回→export.back_aria + 背景色板 8 点→a11y.bg_color（色名走 bg.color_N）+ isSelected 特征、EditorBlockRow 待办钮→a11y.todo + value（todo_done/todo_pending）、EditorViewContent 双栏 Toggle→menu.twopane、BridgeSettings 三 Toggle。
- 图面：MomentImageFace 新增伴随修饰器 imageFaceA11y（不动 imageFaceHit 签名/调用字面，避 TM85/TP70 锁面）+ EditorModel.faceA11yLabel 同谓词解析；7 个 imageFaceHit 调用点全接。
- 点按面：画廊移除 ×、附件/音乐文件行、图文说明文字（hint tap_to_edit）、整卡 ×3 + error 卡、首页网格/列表卡、回收站行（多选态 value selected/not_selected）、视频失败面、MD 预览（contain + 自定义动作 cardmenu.edit）。
- 遮罩 accessibilityHidden(true) ×6（菜单/底表/确认 scrim）。
- 伴生修复：EditorViewPanels 色板标签字符串插值曾被拆行坏损（类型检首轮全红定因），已改单行插值（firstIndex 求色序）；BlockRow / MdPreviewView 因本批新增 body 内 Lang.t 消费补 LangStore 观察（IL197 规矩）。

## ③ 断言账（AX218 普查锁，verify_ios.sh [218] 组）
- AX218-1 五语 a11y.* 11 键齐备；-2 Button 标签普查分类（图标钮无标签即红、CUSTOM 须入裁定册，注册表 6 项）；-3 空标题 Toggle 其后窗口必含 accessibilityLabel（全仓 5 处）；-4 onTapGesture 处置普查（已治/遮罩隐藏/登记豁免 3 锚）；-5 每个 .imageFaceHit 其后必随 .imageFaceA11y（恰 7 处）；-6 点名锁 12 锚 + DiagView/BridgeSettings 标签计数 ≥3。
- 负对照（本地副本）：撤头像标签 + 首页卡处置 → AX218-2/-4/-6 恰红三处。
- 既有锁判据和解两处（机制不变、负对照仍恰红，tree 实证）：AV139-4 禁头像面**可见**引导文案——判据剔除无障碍修饰行后查 Lang.t，回植可见 Text(Lang.t) 仍红；RM160-2 禁回收行内真 Button 视图——判据改锁 Button 构造形态（.isButton 特征非视图），回植真 Button 仍红。
- i18n 7c 登记：zh-TW:a11y.todo_done / a11y.todo_pending 为繁简同形，入 scripts/i18n_7c_exemptions.txt 豁免登记。

## ④ 验证账
- tree 真类型检：改动 20 文件逐件 primary 全过（首轮因色板插值坏损全红、修复后复检全过；IL197 伴生 2 文件另检全过）。
- tree 全量 verify：脚本含 27 道中段汇总门、无构建产物时在门前退出——以前段口径跑：973 ✓、红仅产物基线 6（ipa/Assets.car/开屏矢量 ×2/产物语言包/SG49-4）+ B16-15 基线红（判据读 BPROTO 与中继 worker.js 工具名、本批未动两文件，继承自基底 ccaed8d5、非本批）；tree 副本临时绕开全部汇总门贯通全程：1133 ✓、EX217 ✓、AX218-1..6 ✓、IL197-1..3 ✓，余红与前段同集（7 项基线）。
- SZ216：MomentHomeGrid 恰 1000 行贴边过；TM85/TP70 图面锁面未触。
- 桥侧抽验：桥工具面无无障碍直读面（uitest_list_surfaces 只列面与帧、中继与连接器文档零 a11y 通道）——如实登记：**桥无可读面，VoiceOver 行为面归真机终判**；本批未出包（合流 0.9.106 由主线协调），装机后建议真机 VoiceOver 走查首页卡/编辑器图面/回收站三面。

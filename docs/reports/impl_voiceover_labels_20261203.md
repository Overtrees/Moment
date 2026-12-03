# P-06 原生 VoiceOver 标注补齐（2026-12-03）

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

## ② 落码（进行中）
新五语键 a11y.* ×11（home_avatar / watchdog_dismiss / todo / todo_done / todo_pending / remove_image / image / tap_to_edit / selected / not_selected / bg_color）。

## ③ 断言（AX218 普查锁，待落）
## ④ 验证（待跑）

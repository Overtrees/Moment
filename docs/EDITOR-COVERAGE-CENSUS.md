# 编辑页功能覆盖 census（2026-12-28，冻结）

> **冻结标注（2027-01-02）**：本册为 2026-12-28
> census 时点快照（dated），此后不更新、不作现行
> 覆盖账；现行宿主缺口与故意不开放口径认
> `docs/HOST-API-UPGRADE.md` §8（宿主缺口普查），
> 工具清单认桥注册表实查。下文数字（71 项分母、
> 桥基线 65 件等）均为当时值。

口径：分母 71 项 = 斜杠 26 + 块操作 10 +
编辑会话/元信息 14 + 菜单/面板 11 + 数据/
其他 10。枚举证法三路闭合：斜杠认 core
`SLASH_SPECS`（rust/crates/core/src/
slash_spec.rs，26 act）；块型认 BlockKind
rows 18 型 + inlineAtomTypes 增 mathBlock/
formula + table（MD 段源码形）；UI 动作认
••• 菜单 7 项+双栏+立即锁定、mdBar（斜杠
基础组子集不另计）、面板族（斜杠/链接表单/
原子编辑/卡菜单/背景底表/导出/查找栏）。
判定每项一主类：桥直达（含 MD 源码等价：
行内标记/公式/表格经段文本落盘同形）/
可达（插件 API、uiDrive 坐标操控、或既有
工具组合）/故意不开放（出处 HOST-API-UPGRADE §8）/
真缺口。插件经 moment.call 可声明除
hostOnly/测试/中继四件外全部编辑工具，
直达项插件面同达，不重复计数。uiDrive
仅 tap/scroll/input/compose 坐标盲操控、
安全面拒，可达≠好用，单列注明。
桥基线 65 件（§8.2 补齐后，G2 合并提交）。

## 覆盖率（iOS 口径）

| 时点 | 直达 | 可达 | 故意不开放 | 真缺口 | 总数 |
|---|---:|---:|---:|---:|---:|
| census 时 | 42（59%） | 12 | 6 | 11 | 71 |
| 线 J 补齐后 | 47（66%） | 12 | 6 | 6 | 71 |
| 线 K 附件注入后 | 47（66%） | 17 | 6 | 1 | 71 |
| G2 合并选区 length 后 | 48（68%） | 17 | 6 | 0 | 71 |

直达+可达 = 65/71（92%）；余故意不开放
6 + 真缺口 0。线 K（282，用户裁定
17:44）iOS moment.attachments 注入翻开
（声明∩配对 read/write、真存储 resolve/
commit、锁定拒、在席 memo_busy），附件
5 项真缺口→插件 API 可达（与 Web 同账；
桥面 editor_insert_block 媒体引用插入
image/gallery/attachment 直达半程，字节
入店认插件分块故整项计可达不冒充直达）。
选区区间设置已随 G2 合并落地
（editor_focus_block length：非负、须与
offset 同给、offset+length 超块长拒不钳
制、pendingSelectionLength 投递、回包带
length，Web host.js 同扩、relay 描述同
步），真缺口清零。

## 矩阵

### 斜杠 26（core SLASH_SPECS 逐项）

直达 21：heading1/2/3、paragraph、quote、
todo、divider、codeBlock、bulletList、
numberList、callout（editor_insert_block/
editor_set_block_type 型面）；bold、italic、
highlight、hashtag、link、code、
strikethrough、formula、mathBlock、table
（段文本 MD 源码等价，editor_update_block
写标记源码与斜杠落盘同形）。
本批补直达 3：imgTextCard、imageTextRow
（text 占位同斜杠形）、musicCard（url 必填
status=loading 同粘贴成卡形）。
插件 API 可达 2（线 K）：image、gallery
（插件 attachments 分块入店 commit 落
image 块/多图逐件入店后桥面 gallery
fileIds 成组插入；字节不经桥面）。
插件斜杠命令位（commands placement=slash）
为插件自有面，计数据组。

### 块操作 10

直达：插块 editor_insert_block、改块
editor_update_block、转型
editor_set_block_type、删块
editor_delete_block、移动/拖拽排序等价
editor_move_block、todo 勾选（update
checked）、原子编辑字段（update 的
level/variant/lang/checked）。
组合可达：拆分/合并（insert+update+delete
组合，notes_batch 原子批）。
本批补直达 2：编号列表起始号（makeNode/
update start 落 attrs.start）、卡菜单编辑
（update 卡族 text/url/title、媒体 caption；
卡删除本已 editor_delete_block 直达）。

### 编辑会话/元信息 14

直达 6：打开 editor_open、状态/选区读
editor_get_state、落焦偏移
editor_focus_block offset、标题与置顶
notes_update_meta、保存 editor_save_now。
（字数/更新时间经 notes_get 摘要读，归
状态读不另计。）
uiDrive 可达 5：关闭/返回、背景色、背景
图/封面、头像、双栏切换（坐标盲点，
系统选图器不在安全面内但无坐标树）。
故意不开放 2：锁定切换、立即锁定
（§8 生物识别不可远程）。
直达补 1：选区区间设置（editor_focus
_block offset+length，G2 合并落地，见上）。

### 菜单/面板 11

直达 2：导出 MD、导出 HTML（export_note
文本回包；多选合并 ids 同件）。
组合可达 2：查找（notes_search+focus）、
替换（search+update 组合，§8 不补判定；
编辑页 UI 本只有查找无替换面）。
插件 API 可达 1：系统分享（moment.share；
桥面故意不开放须用户手势，§8）。
故意不开放 4：撤销、重做（会话栈语义
§8）、导出 PDF、导出卡图（桥只回元数据、
二进制不出桥 §8.2）。
插件 API 可达 2（线 K）：附件选媒体、
附件选文件（数据路：插件 beginWrite/
writeChunk/commitWrite 入店落块，image
mime 落 image 块余落 attachment 块；
系统选图/文件器本身仍须用户手势不在
远程面，与 Web 同账）。

### 数据/其他 10

直达 6：软删入回收站 notes_soft_delete、
回收站恢复 notes_restore_deleted、永删
notes_delete_permanent、快照列表
backup_snapshots_list、快照恢复
backup_restore_snapshot、多选合并导出
export_note ids。
组合可达 2：粘贴文本（insert/update）、
复制/剪切（notes_get+delete）。
插件 API 可达 1：插件命令位
（slash/toolbar/noteMenu，invocation 带
selectionText）。
插件 API 可达 1（线 K）：粘贴图片等价路
（插件写入 image mime 字节 commit 落
image 块，同粘贴成块形）。

## 本批补齐账

不新造工具（注册表仍 65 件、权限仍
write+加密帧、无新 UI 文案故五语无新键）：
MomentBridgeBodyTools 扩既有三件——
creatableTypes 9→15 型（+mathBlock/
formula/musicCard/link-card/imgTextCard/
imageTextRow，notes_create 块面同扩）；
editor_update_block 扩卡/媒体文本位与
numbered start；editor_set_block_type
转卡族透传 url/title/start。锁 [402]
带负对照。Web insert 本就宽松透传，
update/set 型面 Web 同步与 relay 描述
更新因与 G2 在飞文件重叠停报协调者
（host.js/worker.js/HOST §8 合并时同批）。
插件件无新发布需求（宿主面扩参，
index 不动）。

未验：Swift 真编译待 CI、真机终判未报、
Web 未部署。

## 线 K 附件注入账（282）

不新造工具（注册表仍 65 件、无新 UI 文案
五语无新键）：iOS moment.attachments 注入
（MomentBridgePluginAttachments 新文件+
PluginHost 注入面+capabilities 认开关∩
声明；driveUI 纯搬移 HostOps 守单文件
上限）；正文写三件媒体族入册（creatable
15→18 型 image/gallery/attachment 认已
入店 fileId/fileIds、在店+锁定独占引用
校验、图文 fileId 塞图、attachment name
改）；锁 [403] 带负对照、[402] 空源媒体
断言改判。安全面同 Web：篇属主引用校验、
32MiB/64KiB 分块/16 句柄/4 上传/300s
TTL、锁定拒读拒写、purpose 绑定、预授权
默认拒、确认面不可驱动不变、无 mime 白
名单（任意类型落 attachment 块）。重叠项已随 G2 合并同批落地：选区
length 设置（iOS+Web+relay 描述）、
featureEnabled 常量翻 true+conformance
断言改判、Web 媒体型面同步（host.js
makeBlockNode 18 型）、HOST-API-UPGRADE §8 与
CHANGELOG 条目、d.ts 双端已注入表述。

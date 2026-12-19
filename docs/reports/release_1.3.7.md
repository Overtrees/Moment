# 1.3.7 合流账（2026-12-17，build 188 覆盖包）

> 状态：证据层历史记录（release 报告）· 适用端 iOS · 最近核对 2026-12-17
> 结论状态：历史证据

版本口径（用户 2026-12-16 15:06 裁定）：修复包直接覆盖 1.3.7 版本号与相关描述，1.3.8 去除。营销版本 1.3.7、build 188（接已撤销的 186 单调递增，防覆盖装机降级被拒；验证包 187 二进制已被线 D 链修复取代、门禁迫改码重编 188）。原 1.3.7/185（2026-12-15 三线合流：白角 underlay、输入态弹窗、搜索链 Diag）与原 1.3.8/186（线 A 单线合流，2026-12-16 14:57 真机启动卡死终判不过、已撤销）的内容账并入本账，不再单独保留 release_1.3.8.md。

合流内容（合流树 merge/1.3.7-187，基线 main 38d1ad48）：

- 线 A 搜索自动收起根治（已在基线）：第一响应者探针认 self、verifying 在途账替换 retrying、attempt2 见证清账；横屏/Duo 搜索保持真点按景 7/7。
- 线 B 键盘白角（已在基线，安装面已由线 D 定案替换）：删 paint 涂色机器、满幅 underlay 移窗根背部、KBW-11..14 锁；窗级面经 winred 实证不在键盘 backdrop 采样面内，不得回退容器内形态（1.3.7/185 真机已证伪）。
- 线 E 编辑页键盘避让尾行根治（本合流树合入，fix/ios-kb-avoid-tail @ f90397a1）：场景一钳位读 contentSize 滞后一拍+落定无补推→落定补推+钳位残差复检收敛；场景二建行几何未就绪+系统揭示滚动误记手动→几何就绪有界重试+手势分类；边距令牌单源（kbCapsuleGap=1、caretRevealMargin=8）、L1 决策行 EDIT caret reveal；模拟器 kb-avoid-tail 7/7 + 回归 kb-avoid 4/4，KBAVOID 锁扩至 1..14。
- 线 D 启动盖层+键盘白角面链双通根治（本合流树合入，fix/ios-launch-underlay-spin @ 2a4c755c）：installKbUnderlay 容器内插入外来子视图盖住 SwiftUI 托管内容（真机日志+模拟器像素闭环定案），underlay 机器整退役；白角定因为导航 HostingView 白底满幅层被 backdrop 取作采样面，修法为 KbBackdropSurface 承载面+KbBackdropChain 三点收敛清链（前挡判定排除窗本体）；严格 27.2 四景像素全达标（搜索/天气×浅/深角区=页底色、whitesegs=0，run 49828660293/49837427155）、冷启景三连 PASS、负对照红证链通达窗层；kb decision 行加 src= 分面字段（search/weather/editor）。定案账见 `fix_ios_launch_underlay_spin_20261216.md`。
- 头像长按挂载超时根治（本合流树合入，fix/ios-avatar-press-attach @ 6aa8dce4）：锚点入窗等待 5s 轮询整替为生命周期事件驱动 syncAttach，离屏实例不等待不记假异常，旧 ViewTreeWait 机制退役零残留；CI 49813076483 success。
- 搜索旋转死胶囊根治+展开同拍调优（本合流树合入，fix/ios-search-rotate-tap @ 76dfa027）：焦点身份枚举 case 收敛、形态切换清键盘账、触发恒在、胶囊变宽绑键盘时长同拍；CI 49846895887 全绿（SEARCH-ROTATE 9/9 含 framesGate over25=0、PORTRAIT 7/7、FORM 7/7、HOLD 5/5）。合流树 SZ216 拆 MomentSimSearchRotate 分册、遍数锚 232/235 改判注血统。账见 `fix_ios_search_rotate_tap_20261216.md`。
- 合流树工程账：线 E 引入的 SZ216 体量超限四文件拆分（MomentEditorCaretFollow/MomentEditorMdBar/MomentSimKbAvoid/MomentSimSlashSeq，纯搬移零行为变更）、构建名单与 B16-1b 普查锚随迁（226→230）、DiagCoverage 认领随迁、KB256-1/RD253-38/MID4-5 随线 E 机制改判注血统。

验证（合流树整档，2026-12-17）：线 D/头像/搜索旋转三线合入（DOCS §三重生成、workflow 冲突取并集）；SZ216 拆 MomentSimKbCornerDump+MomentSimSearchRotate 两分册、遍数锚 232/235 改判注血统、KBW-17 跨文件访问锁新增；verify_docs 全过；verify_ios 整档 ALL PASS（含产物段，本地交叉编译 Moment-1.3.7-188.ipa 5,990,073 B，sha256 35ce73855645f343da6a1a86f2ea0fa2493ecd4596ccb6e35704b8a52a9322c7，核包：1.3.7/188/com.canopies.moment、无 PlugIns、KbBackdropChain 在包、underlay 零命中、src 分面在包、EDIT caret reveal 在位）；CI：iPhone 矩阵 run 49873183430 success（严格 27.2），线 D 四景 run 49828660293/49837427155、搜索 run 49846895887、头像 run 49813076483 均 success；全矩阵（Duo/iPad）run 49881109405 复跑中（前轮 Duo 设备 display port 基础设施失败、非产品红）。同景图在 `~/workspace/your_files/release-187-20261217/`（D 四景+角区放大、搜索旋转修复前后、188 CI 景）。证据层级：模拟器/CI 绿≠真机通过，真机终判归用户（见未验项）。

未验项：真机终判全部未报——冷启开屏→首页全程、首页搜索/天气 Key 键盘白角（四角目视+`APP kb decision coverage=repr-surface src=search|weather` 三路对账+降低透明度开/关复核）、搜索自动收起（冷启/久置首点）、搜索旋转三点（回竖首点 capsule open+verdict=ok、竖屏展开同拍手感、横屏胶囊升起手感）、避让三路（点尾行/尾部空白建行/回车建行）与 EDIT caret reveal 行对账（clamped=0）、头像长按换图、横屏/Duo 形态；1.3.7/185 遗留三项（输入态弹窗收键盘与色圆布局、搜索久置弹键盘、搜索/天气键盘圆角）随本包一并终判；深色三项、iPad 图标回落截图未取得。

## 存量覆盖升级验证清单（1.3.6/184 → 1.3.7/188）

装机路径：同 bundle id（com.canopies.moment）覆盖安装，不删 App；build 184→188 单调递增（验证包 187 已装机者 187→188 同样覆盖）。数据面无 schema 变更（本合流 diff 不触 core/store），SQLite 存量原样沿用；SEED 门认 memoCount==0 且无标记才首填，存量库（memos=19）只盖戳不重填。

装机前：①导出一份备份留底；②记录当前 Diag 末尾 SMOKE 行（v=1.3.6、memos=19）。
覆盖装机后逐项断言：

1. 冷启：开屏画布→首页全程可见，无纯底色卡住；Diag `SMOKE 冷启完成 v=1.3.7 memos=19`。
2. 数据：首页备忘数 19 与装机前一致；`BOOT snap db=… memos=19`；SEED 行只有 gate stamp、无 first fill。
3. 内容：打开既有备忘（含图卡那篇）正文/附件完整；天气页 Key 仍在（设置存量保留）。
4. 交互：首页搜索点开键盘不自动收起；编辑页点尾行、尾部空白建行、回车建行三路光标行完整露在键盘上方，Diag `EDIT caret reveal` 行 clamped=0。
5. 回滚预案：任一项不过，保留现场导出 Diag 日志回传，不删 App；回装 1.3.6/184 同 bundle 覆盖、数据不丢。

## GitHub Release v1.3.7 描述草稿（覆盖旧 Release 时用）

此刻 Moment 1.3.7（build 188）

本次更新：

- 修复打开应用时可能停在空白画面的问题
- 修复首页搜索键盘升起后自动收起的问题
- 修复横竖屏切换后首页搜索胶囊点按无反应的问题，搜索展开动画更跟手
- 修复首页搜索与天气设置页键盘圆角处露出白边的问题
- 修复编辑长笔记时点按最后一行、或在文末新建一行后，光标行被键盘遮挡的问题


## 同景图账（B4，verify_docs D6 机器核对；2026-12-17 回填）

同景图账：`~/workspace/your_files/release-187-20261217/`（修复前：search-before-p2-dead.png 及用户真机照片/日志（冷启卡死、白角、避让遮挡）；修复后：d-search-light-corners.png、d-weather-dark-corners.png、e-tap-after.png、e-blank-after.png、search-after-p2-expanded.png、launch-after.png 等同目录全图）

## 包内核对账（B5，ARTIFACT [265] 机器核对；2026-12-17 回填）

在包标记串（逐串须在产物二进制命中）：

- `KbBackdropChain` — 线 D 清链单点（三点收敛）
- `KbBackdropSurface` — 线 D 承载面
- `chain-opaque` — kb decision 前挡原因码（采样链判定在包）
- `kb decision` — 键盘决策行（src 分面行本体）
- `EDIT caret reveal` — 线 E 避让决策行
- `verdict=ok` — 搜索焦点裁决行
- `capsule open` — 搜索胶囊开启行（旋转修复面）

零命中标记串（退役机制，逐串须在产物二进制零命中）：

- `installKbUnderlay` — 启动盖层安装面整退役
- `avatar press attach timeout` — 头像旧 5s 轮询超时行整退役

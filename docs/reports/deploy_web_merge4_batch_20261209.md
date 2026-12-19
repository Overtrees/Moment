# 部署账：第四合流批 2026-12-09

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-09
> 结论状态：历史证据

## 内容

串行合入 main（`004553fe` 起），逐支删 worktree+分支
（§8.16），slashios 已收口残留一并清：

- `fix/ios-quote-preview-fit`（任务 21+24）：引用/
  callout/代码预览随文本收宽双端同口径。
- `fix/slash-multidevice-web`（任务 22 Web 路）：
  多设备适配 19 档、公式闭合坐标单源、长公式内滚。
- `fix/ios-multidevice-slash`（任务 22 iOS 路）：
  宽屏代码块纵向定高、斜杠面板内容高定帧。
- `fix/ios-todo-vcenter`（任务 23）：待办圆心锚首行
  字形中心，双端+导出。
- `fix/ios-html-share-preview`（任务 25）：HTML
  分享预览自备首屏图。
- `fix/ios-nav-transitions`（任务 26）：子页进入
  过渡补齐、右滑门 delegate 临时接管。

冲突三处取并集：md-session.js 零宽锚注释合并、
公式跨标记取偏移目标步进（引擎无关）；MdBlockViews
代码面 WidthCappedLayout 与纵向定高并存；verify
锁 RD253-46/47 quotefit、48 分享预览、待办顺延 49。
合流静态锁对齐一提交：打开单点普查（PC44/DC81/
RB151）、分享预览新消费方基数（GS96/EX217/PR234）、
AX218 标签贴钮、iOS 多设备报告状态标注。

## 验证

- verify_docs 全绿；verify_rustweb ALL PASS；
  verify_ios_static STATIC ALL PASS。
- probe_slash_multidevice 854 断言 ALL PASS
  （WebKit 本地 dist）；probe_md_todo_toggle
  ALL PASS。
- twocol 3 红定性：新 dist 与上一生产戳
  43486aa868 归档同形 3 红（F8/F6b/F6c，焦点落
  新尾随段、layout 多一名单），存量探针债、
  非本批回归。
- 构建 wasm 4,493,677 B，生产戳 **8af53d25c4**
  （deployment 1cbe3890）；staging 天气双 key
  注入核值通过、staging 已销毁；归档无 key 落
  `~/workspace/moment-releases/8af53d25c4`。
- verify_live deploy 档：字节 files ok=25 bad=0、
  index 剥 config 逐字节相等、sw VERSION 一致、
  双 key 核值通过；探针整档 32/35，红支 w3/
  highlight/gaps。单跑定性：w3/gaps exit 0 复绿
  （负载时序红）；highlight 与上一戳同红，存量
  债。**整档单跑 35/35 未取得，如实登记**。
- iOS Revyl 云构建 `0.9.131-merge4` 成功；
  iPad Pro 13 模拟器：斜杠过滤剩 2 行面板收缩
  无空白占高截图实证；代码块两行面因坐标打字
  构造未成形（围栏丢失、落普通段），未取得
  设备复验、登记遗留。iPhone 18 Pro 冒烟：
  首页→编辑→返回、设置→回收子页进入、边缘
  右滑返回均通。iPad 编辑页返回钮点按未导航
  （仅失焦，iPhone 同路正常），无基线对照、
  登记观察项待专项。
- CI：推送后核（见 CHANGELOG）。

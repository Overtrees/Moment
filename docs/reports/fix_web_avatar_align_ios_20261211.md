# Web 首页/编辑页头像恐龙位置对齐 iOS（2026-12-11）

状态：证据 · 已修复待合入部署；本地 dist 真浏览器探针验证，线上端到端归合入部署后。
> 结论状态：现行

用户裁定（2026-12-11 12:24）：Web 首页、编辑页头像中恐龙位置对齐 iOS。竖向布局交互不动（12:23 裁定），只改头像内构图。

## iOS 构图实值（源码实证）

`MomentHomeAvatar.swift` AvatarView 常数单点（首页/编辑页共用组件）：画布 `dinoCanvasScale=0.8891D`、偏移 `dinoOffsetX=0.0538D`、`dinoOffsetY=0.2346D`，`clipShape(Circle())` 圆裁切。描边外接框（viewBox 512，x 79…481/y 59…471）目标比例：宽 0.698D、左距 0.191D、顶距 0.337D、底边越圆底 0.052D 由圆裁切（下巴/颈部贴圆下缘）。

## Web 现行差（修复前）

- 首页：`dino_markup(size-8, 10)` + flex 底对齐居中，另有 `.home-avatar-wrap svg { width:64px×chrome-scale }` CSS 尺寸；顶距仅约 0.214D、底悬空约 0.071D，且 svg 固定 px 不随 chrome-scale 构图比例漂移。
- 编辑页：`dino_markup(60, 10)` 固定 60px，圆径 `--chrome-avatar=72px×chrome-scale`，大屏档比例更小。
- iOS 源码注释早已登记此分叉（Web 侧未动），本批收口。

## 修复（机制整替）

- `icons.rs` 新增构图常数单源 `DINO_CANVAS_SCALE/DINO_OFFSET_X/DINO_OFFSET_Y`（与 iOS 逐值同值）+ `dino_avatar_markup(diameter)`：画布与偏移按圆径 CSS 表达式 calc 派生（含 chrome-scale），旧 `dino_markup` 退役 grep 零残留。
- 首页（`list.rs` AvatarContent）与编辑页（`editor/layers.rs` 标题坞）双落点共用同一函数，父圆 `overflow:hidden`+圆角裁切不变；`.home-avatar-wrap svg` 64px 规则删除。
- 偏移减 1px 抵父圆玻璃边框占位（0.5px 边框布局取整 1px、内容原点内移，探针实测），构图原点与圆外框左上重合，同 iOS frame 原点口径。
- 自定义/账号头像整圆贴图口径不变；竖向布局与交互零改动。

## 验证

- 新探针 `probe_web_avatar_align`（l1_manifest nightly/L2/behavior）：双落点量测画布比/偏移/描边框左顶宽/底边越圆底+圆裁切/双落点一致，截图 `~/workspace/your_files/web-avatar-align/`。
- 单元断言 `composition_matches_ios_constants` 锁三常数与负对照（旧 translateY 口径不回归）；verify_rustweb §71 扩锁常数单源+双落点共用+旧口径零残留。
- 未验：合入部署后线上端到端、真机 Safari 0.5px 边框渲染下 1px 补偿的半像素差（≤0.5px，登记）。

## 续修：手机横屏恐龙放大裁切（2026-12-11 真机指图）

状态：已修复待合入部署；「此刻」胶囊居中已正常，横屏竖栏头像圆内恐龙只剩右半脸。

定因：横屏媒体以 CSS 覆写圆径 56（`!important`）+ svg 48px，但恐龙 svg 内联 `calc(72px×scale×0.8891)` 与偏移按 72 派生、内联压过样式表，56 圆内仍摆 64px 画布致放大裁切。机制错在圆径两处真相（传参 72 与 CSS 56），不在构图常数。

修复（整替）：首页圆径收敛 `--home-avatar` 单源变量（tokens 竖屏 `72px×chrome-scale`、base 横屏媒体 56px），圆与 `dino_avatar_markup` 同消费变量派生；CSS 覆写圆径/svg 两条删除，`AvatarContent/KeyedAvatar` 的 size 传参退役。编辑页 `--chrome-avatar` 不变，横屏圆径 72 构图同比例。竖向布局零改动。

验证：`probe_web_avatar_align` 扩横屏段（首页圆径 56、横竖比例一致、编辑页横屏），Chromium/WebKit 双引擎 ALL PASS（横屏 D=56、画布比 0.8890、偏移 0.0538/0.2346、描边框左 0.191/顶 0.337/宽 0.698）；`probe_web_landscape_rail` 双引擎 ALL PASS；截图 `~/workspace/your_files/web-avatar-align/web-home-landscape.png`。verify_rustweb §39/§71 锁改判注血统+覆写负对照。未验：合入部署后真机 Safari 横屏终判。

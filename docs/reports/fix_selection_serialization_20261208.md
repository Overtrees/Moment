# 原生选区序列化 1 红根治（fix_selection_serialization_20261208）

> 状态：证据层历史记录 · 适用端 Web · 最近核对 2026-12-08
> 结论状态：现行

W1 报告（`refactor_w1_editor_session_20261207.md` §3/§5）登记余 1 红：
`probe_char_selection_span`「跨渲染块选区：选文含标题渲染文本」——原生
Selection `toString()` 跨 contenteditable 宿主序列化剪掉双态预览块
（`.md-hit`）渲染文，剪贴板面此前已由 `spanText` 根治。本线复现定因、
产品面根治可达剪损面、探针改判锁用户可达复制行为全量。

## 1. 复现（生产 dist 2a2c930a62 = 本树基线 b5eec8d，Chromium 口径）

原探针原样实跑：8 绿 1 红，红项选文 `文字\n`（端点 sm-p1@2→sm-p2@2，
标题渲染文与后段选文俱剪——跨宿主序列化只剩锚宿主段）。

## 2. 定因：toString 无用户消费方，dragstart 数据是唯一可达剪损面

逐路实测（夹具：前段 / `# 标题段文字` 预览块 / 后段，每段独立
context 防拖移污染）：

- **复制两路全量**：Ctrl+C（keydown 拦截 `copySpan`）与 copy 事件路
  （execCommand，系统菜单/iOS 编辑菜单同路）剪贴板均为
  `文字\n标题段文字\n后段`；端点矩阵（0/2/4 × 0/2/4 及逆向
  p1@4→p2@0）全含标题渲染文。剪切同守卫臂（原探针跨段剪切绿）。
- **真实拖拽形成选区**：鼠标自前段拖入预览块释放，选区端点落
  前/后段（浏览器越过非 CE 预览块吸附），Ctrl+C 全量。键盘
  Shift+Down 扩展止于宿主边界、不跨预览块。自预览块起拖不形成
  选区（落焦后段），端点落预览块内的选区在 Chromium 不可达。
- **拖放剪损（用户可达）**：已成形跨预览选区被直接拖动时
  dragstart 正常发生（press 武装不拦此路，drag.js 注释明示保留
  原生文本拖放），浏览器填充的 `text/plain` = `前段文字\n后段文字`、
  `text/html` 同剪标题——拖到外部应用静默丢标题文；拖回编辑器内
  落点内容同样缺标题。
- 产品代码内无 `Selection.toString()` 消费方（桥内选文读面单点
  `nativeSpan`/`spanText`，grep 全集核对）；原生序列化只经浏览器
  自有通道（剪贴板默认填充、拖放数据）触达用户，前者已被
  cut/copy 守卫臂全覆盖，后者此前未覆盖。

## 3. 根治（产品面）

- `selection.js`：`spanParts` 扩为 `spanPartsEx`（多报
  `crossedHit`，旧名保留为薄封装、消费方不变）；新增
  `spanDragData(ord)`——跨预览块时以 spanParts 同口径给出
  plain（段间 `\n`）+ html（逐段 div、转义、段内换行转
  `<br>`），未跨预览块返回 null 放行原生数据（富文本 html
  保真不降级）。
- `canvas.js`：cut/copy 守卫臂旁新增 dragstart 监听——
  `nativeSpan` 在场且跨预览块时覆写 dataTransfer 两味并记
  Diag 决策行 `sel native-span dragstart a=… f=… len=…`。
  press 武装/卡块拖动的 dragstart 取消仍归 drag.js（本监听先
  注册、只写数据不取消）；卡块机制与 drag.js 本体零触碰。
- 数据四维：实时——dragstart 当拍直读原生选区端点序列化；
  准确——与复制同源 spanParts 口径；完整——预览块渲染文并入，
  plain/html 两味同全；可靠——未跨预览块零干预、负对照由相邻
  探针守。Diag 决策行可读断点（端点 + 长度）。

## 4. 探针改判（断言不弱化，血统注于探针内）

旧断言锁原生 `toString()`（无用户消费方的浏览器行为）退役，改锁
用户可达面全量，共四项：copy 事件路剪贴板逐字全量、Ctrl+C 路
逐字全量、真实拖拽跨预览选区端点 + 复制含标题、dragstart 数据
plain 逐字全量 + html 含标题。verify_rustweb §81 增静态锚
（`spanDragData` 单点、dragstart 记行、探针两断言名）。

## 5. 验证账

- 本树 dist 实跑（`MOMENT_SQLITE=0` 本地构建——重启后本机 clang
  缺失、带旗标构建在 sqlite C 侧停建；桥 JS 与生产构建同源，
  本 dist 不部署）：`probe_char_selection_span` ALL PASS（11 项，
  含新增四项）；负对照同探针对生产 dist 2a2c930a62 恰红
  dragstart 一项、余全绿，新断言非恒绿。
- 相邻探针：`probe_run_host`、`probe_md_bistate`、
  `probe_multiselect` ALL PASS；`probe_multiselect_selection`
  为 WebKit 探针、本机缺 libgstreamer 起不来（环境红、与本改动
  无关），待环境恢复补跑。
- `verify_rustweb` ALL PASS（含 §81 新增锚）、`verify_docs` 全绿。
- Chromium 口径；iOS Safari 触摸选区手柄跨预览 + 编辑菜单复制走
  copy 事件同守卫臂（机制同路），真机终判待用户。

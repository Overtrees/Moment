# Web 首页搜索点空白不收起（2026-12-11，线 N）

状态：证据 · 已修复待合入部署；本地 dist 双引擎探针验证，
线上端到端归合入部署后。
> 结论状态：现行

## 症状与定因

内置浏览器竖屏实测（生产戳 8ef6cb825a）：Esc 可收起，
点页面空白/卡片间空白均不收起；此前云浏览器（Chromium）
曾报点空白可收起，两环境不一致。

定因：收起只靠 input `onblur`。Chromium 点空白把焦点
移至 body，触发 blur 收起；iOS Safari/WebKit 点非可
聚焦空白不移焦、不发 blur，面板恒开。机制依赖浏览器
移焦语义，非产品判定。

## 修复（机制整替）

收起判定改指针落点单源 `spawn_search_outside_dismiss`
（main.rs）：document 捕获 pointerdown/up，面板外
位移 ≤10px、时长 ≤600ms 的轻点即收起并卸键盘监听，
Diag 记 `search dismiss=outside-tap`。

- 面板内轻点不误伤（closest 面板判定）。
- 面板外拖动位移超阈不收，不抢滚动手势。
- 卡片点按 click 照常到达（收起在 pointerup，
  不 preventDefault）。
- onblur 保留作键盘移焦路，两路同收口 search_open；
  query 保留口径不变。

## 验证

探针 `probe_web_search_restore` 扩断言：面板内轻点
不收、面板外拖动不收、点空白触摸轻点收起；
Chromium 与 WebKit（MOMENT_ENGINE=webkit）双引擎跑。

未验：合入部署后生产域真机 Safari 点空白收起归用户终判。

# iOS 同行原子点错相邻样式根治（2026-12-13）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/ios-atom-tap-accuracy`，基线 main `6d3276d6`，不合 main。卡块冻结未碰。

## 症状与定因（用户真机 1.1.6）

文本+代码 The+提示 注意The+引用 The 同行，点击经常打开相邻样式（点提示开代码、点引用开提示/代码），极少自身。

根因在 `handleAtomTap` 字符索引路：`characterIndex` 是插入点语义，旧判据 `frac>0` 时前格亦算命中。点提示面左/中部时 charIndex=提示格、frac>0，前格代码枚举先到抢答；点引用同理前格提示抢答。只有 frac 恰为 0 等极少位置才开自身——与真机「极少自身」逐字吻合。插入点不是字形归属，该路整删。

## 根治

命中只认 `selectionRects` 面实际帧 `rect.contains(point)`（热区随面收敛不扩边不变）；多面重叠取中心最近者。静态锁 MIX-10：`characterIndex(` 零残留+面帧判据在场。

## 验证

- `verify_ios_static` STATIC ALL PASS（含 MIX-1..10）。
- 真触摸景 `atom-tap-real` 扩为用户形态三原子相邻，每面中心/左缘+3/右缘-3 共 9 点，workflow idb HID 逐点真 tap，断言 opened 型/id 与 expect 逐一对应 9/9（旧判据在此必红）。
- 严格 27.2 run 49052766798 success：opened 与 expect 逐一对应 9/9（代码/提示/引用各中心+左右缘）。首轮 run 49051171740 opened 前 5 点全对、轮询窗 30s 过期漏后 4 点，扩至 90s 重跑全过，非产品红。
- 真机终判未报，模拟器绿不等于真机通过。

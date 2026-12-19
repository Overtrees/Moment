# 1.3.1 合流账（2026-12-15）

> 状态：证据层历史记录（release 报告）· 适用端 iOS/Web · 最近核对 2026-12-15
> 结论状态：历史证据

patch 定版 1.3.1（build 181）：九支合流——线 A iOS 键盘升起光标行可见根治、线 B Web 键盘避让单源、线 C Web 原生选区锚规范化、线 E iOS 行首引用灰色长条去除、线 F iOS 深浅色切换键盘上角残留根治、线 G iOS 插入加粗光标跳首行根治、线 H iOS 原子面板按钮溢出根治、线 I callout 混排/块样式统一、Web 标题胶囊副标题裁切+玻璃黑边根治。

验证：verify_rustweb 251 ✓ ALL PASS（含 §114/§115/§116/§117）；verify_ios 合流门 PASS；smoke_ios 全量 SMOKE ALL GREEN（E47-4 存量锁漂移改判）；Actions 严格 27.2 核心景 success（run 49447428773 attempt 2）、audit 六景 success（run 49451848959：kb-avoid 4/4 gap=41、edit-bar 5/5、kb-paint-appearance 3/3、caret-jump-head 10/10、atom-panel 10/10、callout-parity 6/6，截图 your_files/kb-avoid-sim/）；Web CI success。Web 生产戳 759bbd0043 verify_live 36/36 LIVE==ARCHIVE，标题胶囊线后戳 6a748dd64d 已部署、probe_title_capsule_meta ALL PASS、verify_live 36/36 LIVE==ARCHIVE。生产域真点击层本机浏览器不可达（WebKit TLS 缺失/Chromium 隧道拒），字节全等+归档探针为据。

包：Moment-1.3.1.ipa 15,174,762 B，sha256 0ebc9cb690cc8fe798c5a12e485d65583289b6d666c1af3c6fe16863d561446a，Info.plist 1.3.1/181，FFI parity 100。GitHub Release v1.3.1 附包 digest 一致。文叔叔链接待云浏览器上传后补记。

未验项：真机双端终判（键盘避让、行首续打/删空、长条去除、深切浅涂色、加粗跳首行、面板按钮、callout 样式、标题胶囊/黑边）；probe_insert_caret_multiline 存量红（旧戳同红）处置待裁定。

## 同景图账（B4，verify_docs D6 机器核对；2026-12-17 回填）

同景图账：`~/workspace/your_files/kb-avoid-sim/`（修复前：sim-iphone-kb-avoid-before.png；修复后：sim-iphone-kb-avoid.png、sim-iphone-kb-avoid-tapped.png，audit 六景截图同目录）

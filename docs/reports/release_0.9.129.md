# 0.9.129 出包账（2026-12-08）

> 状态：证据层历史记录（release 报告）· 适用端 iOS · 最近核对 2026-12-08

本机环境出包（既有链 build-app2.sh，FFI 静态库重编）：
0.9.129 build 157，ipa 14,142,700 B，Bridge 测试面符号
llvm-nm 核 0（文件名清单字符串仅 Diag 覆盖登记）。

内容：0.9.128 全部 + MD 全链审计修复（divider 选即渲染、
公式续行空行提交、面板跨块关闭、种子选中、骨架弱化）、
模拟器清单修复链（hashtag 失焦转预览、标记继承、字面
derive 恒涂）、光标双条/文本下移根治、胶囊/选中条紧贴
键盘、斜杠面板锚位、行距步长恒定+滚动锚（rhythm 并集
合入，锁 RD253-38，verify_ios_select 253 PASS）。

出包链修复：ld64.lld 垫片系统 llvm 路径失效，改 home
持久层（rustup stable gcc-ld/ld64.lld 经 ~/ios-native/
lld-bin 转发；Swift 工具链 lld 无 Mach-O 平台支持）。

未验：真机装机判读（128 遗漏清单 + 129 修复项合并测，
覆盖安装不要删旧 App）。

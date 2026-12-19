# 1.1.0 出包账（2026-12-12）

> 状态：证据层历史记录（release 报告）· 适用端 iOS · 最近核对 2026-12-12
> 结论状态：历史证据

1.0.9 后修复汇总（build 171）：

- iOS 键盘白角线 S：键盘窗链（UITextEffectsWindow 容器
  底色 nil 且 opaque）同认 T.bgUI 单源，模拟器严格 27.2
  四角像素全页底色达标。
- iOS 光标落位线 T：点按恒显式 closestPosition 落光标
  （未聚焦落焦、已聚焦移光标、组字期不干预），全块型
  同走 EditorTextView 单点；量测点按景达标。
- 公式浅深二修：明暗显式传参、ambient 自判退役，
  模拟器深景字形白、浅景黑达标。
- 附件：DocumentPicker UIKit 桥多选整替 fileImporter
  （编辑页+设置备份导入），视频占位先行+全链异步流式
  +进度/取消。
- 种子 demo_studio《阳台小花园手记》：同页块和块、块和
  块同行、普通文本和块混排，存量幂等追加，种子集 8 篇。
- Web seed 导入旗根治：替换导入 mix/studio 二旗无条件
  盖戳，冷启零种子追加；存储探针改锁行为（折叠组展开
  后断言）；e2e 双横幅误报根治（看门狗进度锚定+SW 首装
  竞态判据）与斜杠 pointerup 激活单点。
- iOS 模拟器 CI 编译红根治：滚动景归 extension ListView，
  Actions 严格 27.2 核心景 success。

门禁：合流树 verify_docs / verify_rustweb /
verify_ios_static 全绿、cargo test --workspace 全过
（moment_core 177 passed）；CI moment-rust-web 与
ios-simulator（严格 27.2）success；Web 生产戳
dfa457bf2b，verify_live deploy 整档见合流回报。
真机终判未报：键盘白角、光标落位、公式浅深、附件
多选/视频占位、种子同行原子均待真机判读，不记已过。
覆盖安装，不要删旧 App。

build 172 重出（2026-12-12）：171 真机任一键盘升起内容
全消失（键盘窗全屏透明层被刷不透明页底色盖住内容），
涂面收敛键盘帧内容器/占位两类根治；严格 27.2 两景
（搜索/编辑落焦）复验内容在场、键盘四角页底色。
附件多选/视频占位、光标全块型落位、搜索横屏/Duo
胶囊贴合排下期。真机终判归用户，覆盖勿删旧 App。

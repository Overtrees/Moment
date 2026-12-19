# iOS 光标垂直对齐与回车落点根治（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/ios-caret-align-enter`，基线 main `57faf837`（1.1.9/178），不合 main。卡块冻结未碰。光标高 26 定版（2026-12-13）不变，只调垂直锚定与回车落点。

## 症状（用户真机 178 两图 + 日志 2026-12-14_09-44.log）

1. 普通文本行尾光标明显高于文本，用户要求往下调与文本对齐。图量测（1179px 宽 3x）：光标 y1007–1087（81px≈27pt，高与定版 26 吻合），字形 y1049–1091；光标中心高于字形中心约 23px≈7.7pt，顶高出字顶约 14pt。
2. 第三行「工农……」输入完回车，光标显示跳到第一行文本行首。日志链：09:42:09 split `b-bef4afae->b-a96af896` 后 sel47→46、组字递增至 67（marked 拼音在位）；09:42:11 第二次 split `b-a96af896->b-62c889d8` 后 sel 直接 67→54→53，此后无递增。段长账核对：正文段落字符合计 51（字数 67 含代码/引用骨架源），新段基址在 53/54 段界——sel 落点偏移本身在新段界，错在 caret 显示几何回落首行；split 后无 deliver-step 记行（游程 deliver 无记账面，断点不可读）。

## 定因（代码层 proven）

### 光标偏高

旧 `EditorTextView.caretRect`（MomentEditorTextView.swift）把原生 36pt 光标居中收至 26：`origin.y += (height-26)/2`。但 TextKit 把行高倍数（正文 1.75）放大的整行高差全量加在基线之上（Marks.swift rhythmStyle 注、列表标记偏移同账），原生 caret 顶锚行片段顶、字形沉行盒下部；居中收高不随字形下移，中心恒高字形约行高差半距（19.09×0.75/2≈7.2pt，与图量测 7.7pt 同量级）。机制错在锚定口径（原生矩形中心），不在高度。

### 回车显示跳首行

两环：

1. 落点意图不对称：`splitBlock`（MomentEditorModelBlocks.swift）与 `headingEnter`（MomentEditorModelSlashDetect.swift）只置 focusBlockId/focusCaretEnd=false，不置 pendingCaretOffset（insertLines 则显式置 pending）。`deliverFocusCaret`（MomentEditorRunLayout.swift）无 pending 时有「光标已在落点段不扰」守卫——presentFromModel 整游程重建扰动选区（段界 ±1，sel54/53 扰动对与乒乓环同形）落入新段界时，守卫吞掉落点校正，caret 停扰动位；且游程 deliver 无记行，落点去向不可稽。
2. 空段 caret 几何认 super 回落矩形：新空段 caret 的 y 由 super.caretRect 给出，尾随空行片段未布局/段界归属时回落首行矩形，显示跳第一行行首（偏移 sel53/54 在新段界、显示在首行，图与日志互证）。

与今晨 presentingFromModel 守卫（3ebe393f）关系：守卫只记账不派生，乒乓已止（日志 09:41:15 presenting hold、09:41:16 tap 落位正常）；split 落点不经选区回调派生、经 deliverFocusCaret 显式投递，守卫不吞落点——吞校正的是 deliver 自身的已在段守卫 + pending 意图缺席。既有 deliver caret=0 覆盖次生登记同面：落点意图无显式单源时投递结果取决于扰动位。

## 根治（机制整替，非消费方补丁）

1. caret 垂直锚定改基线单源：`caretBaseline(offset:)` 以行片段 glyphOrigin 派生基线（与 RunLayout 段帧首行字形中心同式：片段帧原点+容器顶内距+typographicBounds 原点+glyphOrigin.y），26 高居中于字形中心 `baseline-(ascender+descender)/2`。行归属优先认行首恰为 offset 的行（空行 caret 归新行不归前行尾），ensureLayout 使尾随空行片段帧落定——空段 caret y 同由此派生，不认 super 回落矩形。四态（普通行/空段/组字/行末）同账；x/宽仍认原生。基线不可达才回落旧居中收高+行高差半距下移；空段钳制展开支保留（RD253-60 血统）并补行高差半距与新首字顶对齐。
2. split/headingEnter 落点意图显式单源：`pendingCaretOffset=0`（insertLines 同口径），deliver pending 支恒优先投递、不经已在段守卫。
3. Diag 决策记行：`EDIT caret align off/y/base/h=26`（logOnce 分桶）、`EDIT deliver-step <fid> caret=<loc> pending=<值>` + done、守卫命中 `EDIT deliver hold <fid> sel=<值>`——split 落点与守卫去向可读断点。

Web 核查：Web 无自定义 caret 高/锚定，浏览器原生 caret 随行高 1.625（16×1.625=26）与文本对齐，无此病，只改 iOS。

## 断言

静态锁 CARETALIGN-1..5 入 verify_ios.d/11-g200-g217.sh（基线居中单源/行首优先/split+headingEnter pending/deliver 记账/基线支在回落支前）。负对照：旧代码（main 树）五项全红、新树全绿（实测）。

## 未验（如实分档）

- Swift 编译/模拟器真路径未跑（本地内存低，待 Actions 严格 27.2 与复现线场景交叉验证：普通行 caret 中心与字形中心差、回车新空行 caret y 落新行、修复前后同景截图）。
- 真机终判未报：光标与文本对齐观感、回车光标落新段首显示，待用户装包验。模拟器/CI 绿不记真机通过。

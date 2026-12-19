# 纯文本回车同步/落点会话/空段钳制/拾起内收修复（2026-12-10）

状态：证据 · 已修复，分支 fix/plain-text-enter-sync（基线
fix/ios-quote-edit-exit 221a7547），未合 main；卡块冻结未触；
真机终判未报。模拟器严格 27 场景与 Web 探针结果见合流回报。
> 结论状态：现行

用户真机：新建首行回车、二行回车后中文组字/直打异常；
短行拾起框右留白 177px 椭圆长条（Web/iOS 双端）。

## 定因与修复（四项同族：陈旧账面认错段/钳制误入）

1. 回车分发前未冲刷未同步原生写入：直打/insertText/听写/
   组字提交的变更先落活串、didChange 未到时，回车分发按
   陈旧 runMap 段长切 before/after，段末未同步字符切出
   段外，第二行消失；block.text 陈旧亦误判空段支。
   修复：didChange 同步体整替为单点
   `RunCoordinator.flushUnsyncedEdit`（RunSpan），
   shouldChange 分发前先冲刷对账（pendingEdit/长度差/
   组字提交 wasComposing 三分证），didChange 同点消费。
   Diag `EDIT run flush-enter <段> delta= pending=`。
2. split 落点不迁移 editingBlockId：结构 op 只置
   focusBlockId 意图，程序化落点不触发选区回调，会话
   滞留源段，组字平移/缺账同步认错段。修复：
   `EditorModel.landEditingSession` 单点——split/
   headingEnter/insertLines/exitListItem 源段守卫同拍
   迁移，deliverFocusCaret 落点面兜底随光标收敛。
   组字平移目标改认 marked 起点段（光标段：段末追加
   起点=本段末、新空段起点=新段首，分隔符位差一不混），
   缺账同步改认插入点段。Diag `EDIT session land` /
   `EDIT compose shift via=marked-start` /
   `EDIT run sync-point`。
3. 空段钳制 10pt 进 typingAttributes：空段落
   paragraphStyle 的 maximumLineHeight=10 + 倍数 1
   经 refreshTypingAttributes 入键入属性，新行键入/
   组字行距贴死。修复：`RunStyle.paragraphStyle`
   新增 clampEmpty 参数，钳制只归空段呈现/量测，
   typing 面恒 clampEmpty=false 取未钳节奏样式。
4. 拾起框短行右留白 177px：frameInsets 内收钳制下限
   -pad*4（横 -48），短行右空白 225 只内收 48。
   修复双端：墨迹裁盒后内收恒放开精确值，框宽恒 =
   墨宽+2*padH；Web 框几何另按墨迹界逆映射（盒内
   空白带是局部量不除缩放因子，旧式 surf.w+(il+ir)/s
   内收放开后框宽被空白/s 吃穿）。有面块/卡面等距
   外扩不变（卡冻结零触碰）。

## 断言

- 静态锁 RD253-63..66（冲刷顺序/会话迁移+组字认段/
  typing 去钳/拾起内收双端，含旧形态负对照）入
  verify_ios.d/11；同步体迁移消费面旧锁 RD253-29/38/62
  同批改判注血统。
- 桥景 enter_split 步 3.4 行为锁：未同步直写+回车保字
  拆段、会话落新段、flush/session Diag、typing 无钳、
  组字平移认新段、提交入新段、拾起短行内收越 -48。
- Web 探针 tests/probe_plain_enter_pickup.mjs（L1 登记）：
  首行回车二行回车中文+直打整序、短行拾起框左右间隙
  ≈12px 且框随墨收宽。

## 验证分档

- RD253 段静态锁全过（本机抽段实跑）。
- Actions 严格 Xcode/iOS 27 模拟器场景 plain-enter
  （新建首行回车二行回车中文组字+直打两路，截图+量测
  写回标题块）见合流回报；真机终判归用户。
- Web 探针短行拾起+回车整序见合流回报。
- 数据四维：实时（分发前冲刷收敛）、准确（插入点/
  marked 起点段真值）、完整（未同步字符不丢不串）、
  可靠（三分证守卫+Diag 决策行+确定性回落）。

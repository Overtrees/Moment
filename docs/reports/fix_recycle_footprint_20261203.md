# 回收页占用算入内容载荷（fix_recycle_footprint_content）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

日期：2026-12-03。任务源：用户实报回收页两篇笔记显占用 0B 问数据是否
正常 → 定因线 proven（两篇为空篇、旧口径只计附件故 0 为精确值）→
用户裁「算入正文」，并于同日细化口径（见第一节）。
分支：fix/recycle-footprint-content（基点 release/0.9.107 尖 4698dfdd）。
归属版本：0.9.109（0.9.108 已出包，本线不赶 108 合流）。

## 一、定案口径（用户细化后）

占用 = 附件可释放字节（旧口径不变）+ 回收集各篇的**内容载荷字节**。
载荷只计实际内容，逐块计：

- 文本（行内文本、代码块文本同面）：其字符串的 UTF-8 字节；
- 非文本块的载荷：卡片 `meta` 的序列化字节，及 `url` / `name` /
  `title` / `caption`、attrs 的 `href` / `url` / `text`、gallery 的
  url 条目等内容串的字节；
- **不计**：结构包装（块 id / type / 行内标记 / calloutType / status /
  层级·勾选·序号类 attrs、JSON 外壳）与附件引用 `fileId`（其数据
  字节已在附件面计、引串只是寻址）；
- 标题计入（用户写下的实际内容；无标题计 0）。

由此：**空篇（无标题 + 单空段落 + 零附件）载荷恰为 0**——算入正文
后空篇仍显 0B，是真值不是漏算。此条为正对照、已入三层测试（第二节）。

## 二、落码（单点链，与 attachment_sizes 同构）

| 层 | 落点 | 内容 |
|---|---|---|
| core | `model.rs` `Node::content_payload_bytes` / `Memo::content_payload_bytes` | 载荷口径单点：按第一节逐字段计，递归子节点 |
| storage | `Store::memo_content_sizes()` | 逐篇解析存储 memo_json 按 id 升序出表；解析失败行（隔离面坏篇）不入表、呈现侧缺条目计 0 不虚报 |
| FFI | `memo_content_sizes_json()` | 与 `attachment_sizes_json` 同形；bindgen 重生回拷 bindings（diff 纯增量、既有 checksum 零漂移），新方法 checksum **21746** 入契约测试，契约断言 31 → **32** |
| Swift 纯核 | `PendingDeletionCore.footprint` 扩参 | 新增 `pendingIds` / `contentSizes`（带默认值，旧调用点原样成立），返回增 `textBytes` 分量；bytes = 附件面 + 内容面 |
| Swift 执行面 | `Library.recycleFootprint()` | 双源取数：附件源失败仍回 (篇数, 0)（旧口径不变）；内容源失败降级只计附件面、不清零已得面 |
| Diag | `RECYCLE footprint n=… attach=… text=… total=… textSrc=ok/err` | 原无 footprint 记行、本线补一行（两面分量 + 内容源成败）；锚已登 DiagCoverage library 模块 |
| 呈现 | 回收页容量行 | 文案「占用」保持（算入内容后名实相符）；五语无新键 |

Web 回收页无占用呈现（只有篇数与块数），本口径为原生独有、无双端
分叉（与定因线结论一致，未动 Web）。

## 三、验证（本机，定向 + 静态段；全量归 0.9.109 合流批）

- cargo：`cargo test --workspace` 全套件绿。其中本线新测——core
  payload 四测（空篇恰 0 正对照 / 文本 UTF-8 逐值 11B / 引用不计·
  卡片载荷计 28B / 代码+gallery 24B）、storage
  `memo_content_sizes_match_payload_caliber`（空篇 0、文本篇 11、
  纯引用篇 0 三值对账）、ffi 契约测试（含新断言 21746）全过；
  warning 零新增（core 既存 mathml 一条与本线无关）。
- verify 静态段：STATIC ALL PASS；其中 [6] checksum 双向一致
  （32 项）、DB208-4 契约断言计数 32、[181] 诊断普查（含新锚
  RECYCLE footprint）均绿。
- RP218（不在静态段切片内，本机单独实跑）：结构段 RP218 OK
  （RP218-2 footprint-fn 扩内容源针、RP218-5 尺寸三段扩内容面
  三段）；RP218-8 纯核表驱动 RP_CORE_PASS（新增三断言：内容面
  待删计入·在库篇 999 不计、空篇载荷 0 时总量与旧值一致、空集
  恰 0）。负对照形态：新断言对旧实现（无内容面）直接编译不过
  即红；core/storage 值为逐值断言、回退任一计入面即红。
- Swift 真类型检（构建同款参数、本机 swift-frontend primary）：
  MomentPendingDeletion / MomentLibraryDeletion / MomentDiagCoverage
  三文件零 error；其中 LibraryDeletion 主编译真实调用新 bindings
  方法 `memoContentSizesJson()`，新 FFI 面端到端类型贯通。

## 四、四维交代

- 实时性：容量行仍为进页 + 行集变化时刷新（原触发面不变），读的
  是当下库真值、无缓存驻留。
- 准确性：载荷在 core 单点定义、storage 逐篇按存储原文解析计，
  不经 Swift 已解析 raw 重序列化（避免键序/转义漂移）；附件面口
  径与值源零改动。
- 完整性：内容面只加计回收集各篇（pendingIds 求和），在库篇不
  计、共享附件不重复计、坏篇缺条目计 0 不虚报、空篇恰 0 不凑数。
- 可靠性：内容源失败有确定性回落（只计附件面 + Diag textSrc=err
  记账），不产坏值、不清零；FFI 契约 32 项双向锁在位。

## 五、装机待验（随 0.9.109）

- 回收页容量行：存量两空篇仍显 0B（正对照真机面）；一篇长文纯
  文本篇入回收后占用应约等于其文本字节量级（此前恒 0B）；
- Diag 应见 `RECYCLE footprint … textSrc=ok` 行、attach/text 两
  分量与总量自洽。

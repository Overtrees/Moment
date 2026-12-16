# 0.9.94 发布报告（build 121）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


## 一、本版内容（两线合流：一产品根治 ×2 + 三格裁定）

基线 main 35940cec（0.9.93）。组号 [65]–[194]（[193]/[194] 两组新立）；
场景名集 29→30（新增 bg_transition_flash，B25-11 名集取两线并集）。

| 线 | 内容 | 组 |
|---|---|---|
| fix/bg-transition-flash @ 250395f9 | 自定义背景图笔记过渡闪白根治（产品码） | BGF [193] |
| fix/adjudicate-0993-cells @ 8021bd4c | 0.9.93 装机三格裁定：封面双池真隔离（产品码）+ 往返/滚动量法修复 + G3 真机格 | AJ [194]（含 CV188 锁改判） |

### 1. 闪白线（fix_bg_transition_flash.md，用户 2026-12-01 12:03 实报）

- **定罪（proven，构造级）**：extend 延展带形态（fy≥2.5，横图竖屏几乎全中）
  的缓存命中路击穿「延展未就位整幅不呈现」契约——apply 命中视觉缓存时
  本体 imageView.alpha 恒 1 先上屏，上下延展条带却走异步派生（global
  队列 → 回主线程 mountExtend）；条带就绪前缺口露底色，无自定义底色时
  = #DAE3F0 苍白面，窗口数十 ms（与实报 10–20ms 同量级）。条带有独立
  32MB extCache：命中无窗、被逐开窗——即「偶发」之源。异步路本身有
  alpha 压制、唯缓存路被击穿。
- **消费方普查**：背景层全仓恰一构造点；同机制暴露面 = 编辑单栏 /
  双栏右栏（同一承载）/ 关联替换（同 apply 路）；首页根、图片页、
  设置族、底表预览、开屏交接逐项判不暴露。
- **根治**：prepareExtend 改同步备妥——MediaDecode.extendStrips 单点
  （内先查 extCache）→ 失败整幅图兜底 → mountExtend，落定点即备妥点，
  本体与两带同帧在位；异步代次整组退役（extendRequestedGen + global
  分发 + 回装支，grep 零残留）。条带取材/追加模糊/羽化 36pt/三态判据/
  面纱表逐值未动（行为等价，变的是时序契约）。
- **判读面**：背景层探针读面（probeFillMode/probeExtendReady/
  probeImageAlpha/probeLuminance）+ 新场景 bg_transition_flash
  （BgFlashSampler：CADisplayLink 逐 tick 三点轮采亮度 + 层状态直读；
  extend 4 轮 / fill 3 轮双向）。校准步为量法负对照（合成层摘盖恰一
  tick 必须被抓 + 节拍中位 ≤10.5ms，120Hz 前提明示）。证据面边界：
  层内读/状态面 proven，渲染服务器合成帧不在证据面、可见帧终判归
  真机目检格。
- **返回方向（inferred，待真机分判）**：pop 苍白帧疑为首页侧重合同族
  窗口（源码不可判、本线不预设补丁），由新场景 pop 窗采样分布在装机
  判读中分判。

### 2. 裁定线（fix_adjudicate_0993_cells.md）

- **格一 roundtrip 步 2 = 量法前提 proven、产品无罪**：MathImageStore
  记行每键每进程恰一次（entry() 命中直返不记行），'x' 暖后 queued/
  ready/attach 三事件永不再发，而同窗终态行全绿（Diag 实证 run 前
  44s 'x' 已渲染）。修复：新增 MathImageStore.evictAllForTex(_:)，
  slashStep 步首清仓自建冷态，断言逐字不变、暖冷两态恒等。步 4/7
  本地审读判绿（状态型断言、不依赖冷路事件），装机复判见 §三。
- **格二 cover 步 3 = 产品罪 proven（路由错误）**：laneCache 按桶值
  分池，而块桶与封面桶同为 2048（用户定档平价）→ 判据恒真，全部
  图片流量实际共用一口 96MB「封面池」、共享池恒空，pinSessionBegin
  收编直读错池恒落空——**0.9.91 的封面独立池隔离从未生效**。量化
  逐值吻合：单张 12.6MB、⌊96/12.6⌋≈8 = 探针 8/12；此前
  cover_survives_churn 之绿是 LRU 新近度幸存、非隔离之功（首页封面
  回滚闪占位的 P2 老账同根）。根治：池身份显式化 MediaDecode.Lane
  {.standard,.cover} 贯穿 image/store/diskImage/cachedImage/
  probeImage、ImageLoader 与呈现面，收编改读 .standard 池，探针按
  lane 单池读。CV188 锁随机制改判（桶值判据零残留、强度不降）。
- **格三 scroll 步 8 = 分期路径无罪 proven + 参考集口径错位定罪
  proven**：staged 输入 = storage 单阵，act 19 与冷启 Diag 行/
  app_state 互证；旧参考集 17 是镜像派生 raw 重组（镜像 19 中 2 篇
  raw 带 deletedAt 却不在待删集）。修复（量法侧）：真值改
  Library.storageParsedItems() storage 直读，断言附差集 id 量测，
  镜像分叉降为量测（mirrorDivergenceCount/Ids）。分叉上游事件不可
  复取 = unknown 沿挂，新量测按 id 留证、复现按 id 追责。
- **count 跑法查清**：桥景 seed count 须嵌套 {"params":{"count":100}}
  （顶层键被静默忽略——0.9.93 判读时主线传参未消费之因，非 CA 修复
  失效）；令牌绑全参数哈希、确认须同 args。
- **附带格 G3 已补真机判读**：undo 景末步新增 revokeDeleteStep()
  （目标限定负对照 + 删目标段断言 focus revoke via=delete 记行 +
  focus/caret 双 nil + 块消失）。B25-7 对 .deleteBlock( 作定名豁免
  （桥工具删块走库路径、无第二路径可达），仅许 G3 段内恰 2 处、
  全文件计数锁。

## 二、组版与冒烟账

- 合流（release/0.9.94，基线 35940cec）：bg-flash merge d3bc2b97 →
  adjudicate merge 1bbe0b72 → bump 36da789b（0.9.94/build 121）。
  冲突仅 verify_ios.sh 尾部组堆叠 2 次，逐块对读按 [193]→[194]
  顺位收口；B25-11 名集并集 30 景；**组版代码修复零笔**。
- tree 冒烟（smoke_ios.sh 全量，克隆 Moment-release-0994 @ 36da789b，
  macho-entitle 先核现行版 c2cf6bb7；rust/target 硬链接复用 0993
  产物，/data 全程 87% 无需清盘）：
  - cargo **312 passed / 0 failed（22 suites）**（冒烟脚本 cargo 段
    经 tail -5 只留末 suite 行，总账以单独复跑计数为准）
  - verify **1087 ✓ / 0 ✗，组 [65]–[194] ALL PASS**——总账逐项
    闭合：1080 + BGF 3 + AJ 4 = 1087
- 产物：Moment-0.9.94.ipa — 13,953,554 B（较 0.9.93 增 33,490 B），
  md5 `c67e5bae41c58fece610cb9b1ae7b6ff`（28 分片拉取与 tree 原件
  双向一致）；包内实读 0.9.94 / build 121 / com.canopies.moment /
  MinimumOSVersion 17.0、无 PlugIns、mathjax-svg.js sha256
  `899e4d23…` 与仓内资产一致。

## 三、装机判读序（0.9.94 装机后主线桥跑 + 用户目检）

1. **bg_transition_flash 全绿为门**：两形态（extend/fill）× 双向 ×
  多轮 pale=0 + 校准步绿；pop 窗 pale 分布同时承担返回方向归因
  分判。加用户目检格：真实库横图笔记开/关各 10 次无闪白，
  BGAPPLY/BGFILL 对读。
2. **roundtrip 全程**：步 2 冷态自建后全断言绿、步 4/7 复判绿。
3. **cover 步 3–5**：双池真隔离判读——churn 后 cover 与 block 各归
  其池（探针按 lane 读）、cover_survives_churn 在隔离机制下复绿、
  步 4/5（回首页面判读/重挂直达）全绿。
4. **scroll 真量测**：以 {"params":{"count":100}} 真跑步 3（非豁免
  形态、rows sync 落定）+ 步 8（storage 真值等价 + 附读
  mirrorDivergence 量测：count/ids 是否再现分叉）。
5. **undo_redo 含 G3**：九步 + G3 四断言（revoke via=delete 记行、
  负对照不误撤、focus/caret 双 nil、块消失）全绿。
6. **公式探针抽验**：math_capture_probe 一格防误伤（via=jsc、
  WebView 0）。

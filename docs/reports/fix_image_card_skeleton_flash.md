# 图片卡片骨架闪根治（fix_image_card_skeleton_flash，2026-11-28）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户实报（0.9.69 装机）：打开含图片卡片的备忘，第一帧先出卡片
骨架（占位），随后才换成图片内容。本地附件本应即时可用，却走出
可见的骨架闪烁。本批全面排查加载链、在管线单点根治，原生与 Web
同病同治。只落码 + 自检，不出包不推送（原生随 0.9.70 补发批，
Web 随下一批部署）。

## 一、加载链账（逐面实证）

### 原生（rust/apps/ios/app）

含图呈现面全集与各自的加载路径：

| 面 | 载体 | 字节来源 | 首帧形态（改前） |
|---|---|---|---|
| image 块 | ImageBlockView → ImageLoader | FFI attachment_data（fileId）/ URLSession（URL） | 占位（几何预留面） |
| imgTextCard / imageTextRow | ImgTextBlockView → ImageLoader | 同上 | 占位 |
| gallery 瓦 | ItemImageView → ImageLoader | 同上 | 占位 |
| MD 内嵌图 | MdImageView → ImageLoader | 同上 | 占位 |
| 图片页 | ImagePageView → ImageLoader | 同上（全尺寸桶） | 占位 |
| 附件图片行 | AttachmentFileRow | 不呈现图面（点按开图片页） | 不涉 |
| video 封面 | 视频块 | AVPlayer 路径，非 ImageLoader | 非同路径，不涉 |
| 首页封面 | （Web list.rs 口径另见 Web 节） | — | — |

全程时序（改前）：视图出现 → `ImageLoader.load()` 把取字节整体派发
到全局队列（fileId 路经 FFI 读附件字节，URL 路走 URLSession）→
回主队列发布。`image` 初值恒 nil，故**首帧必然是占位**，与字节是
否本地即时可用无关。

解码缓存实况：`MediaDecode` 进程级 NSCache（解码图缓存，键 = 源键
+ 目标尺寸桶，cost 上限 96MB）确实存在且跨进出存活——但改前它只
在「取到字节之后」的解码步被咨询：`load()` 的派发点在缓存咨询之
前，第一帧的占位决策点根本不经过缓存。于是同一篇备忘反复进出，
缓存明明命中也救不了首帧，每次都闪。

SVG 附带病灶：`SvgRasterizer` 光栅产物从不回存 MediaDecode 缓存，
SVG 图每次进入都重走 WKWebView 光栅化（慢且必闪）。

### Web（rust/apps/web）

同病（proven）：`BlobMedia`（blocks.rs，image/gallery/imgTextCard
三形态共用的单点组件）每次挂载都新建空信号、effect 内恒回 IDB 取
字节、新铸 Blob URL 后才 set 信号——首帧恒为占位面
（`.atomic-placeholder` 或带尺寸预留但无 src 的 img）。既有
`IMG_SIZE_CACHE` 只稳几何（宽高预留），不稳像素。附件字节按 id
不可变（替换走新 id），这是跨挂载缓存成立的前提。

## 二、定因（分级）

- **proven（主因）**：首帧决策点错位。原生与 Web 两端，呈现层的
  第一帧都不咨询任何已就绪缓存：原生 `ImageLoader.load()` 无条件
  异步派发，Web `BlobMedia` 无条件异步取字节。本地图「即时可用」
  的事实到不了首帧，骨架闪是结构必然，不是时序竞态。
- **proven（附带）**：SVG 光栅产物不回存缓存（原生），SVG 面每次
  进入必重演光栅 + 闪。
- **排除**：解码串行阻塞（解码在全局队列、非主线程串行）；缓存
  容量/生命期不足（NSCache 进程级存活、改前重复进入仍闪，证明
  问题不在缓存本身而在咨询点）；几何预留缺失（尺寸缓存与 468 钳
  等口径改前已在位，闪的是像素不是版式）。

## 三、根治落点（管线单点，不逐块加缓存）

### 原生（MomentApp.swift）

1. `MediaDecode` 新增同步探查 `cachedImage(for:maxPixel:)`：纯
   NSCache 读，不解码、不取字节，可在视图出现的第一时间调用。
2. `ImageLoader.load()` 在任何异步派发之前先同步探查：命中即
   同步发布图面、整段跳过取数（Diag `img:cachehit` 打点），骨架
   零可见帧；未命中走原异步路（冷载、远端、失败语义一字不动）。
   探查点是全呈现面共用的唯一管线点——image/gallery/图文卡/MD/
   图片页五面自动同治，无逐块改动。
3. `publish()` 的 SVG 支在光栅成功后把产物回存 MediaDecode
   （`MediaDecode.store` 全文件恰一处），SVG 重进同样走直达。
4. 机制可观测面：`ImageLoader.viaCache` + 注册面锚键 `viaCache`
   （image 块、gallery 瓦、图文卡三面；图文卡新设锚
   `image.imgtext`），供桥 UITest 断言「出图 ∧ 经缓存直达 ∧
   图身份（tone）正确」。

### Web（blocks.rs）

1. 新增进程内已解析媒体缓存 `MEDIA_URL_CACHE`，键 `(fid, gen)`
   ——gen 为数据代际（导入/恢复即翻代），与既有尺寸缓存的失效
   口径同构：翻代自动失效，不会把旧字节当新图。
2. `BlobMedia` 的 media 信号以缓存值同步种子初始化（首帧即图
   面）；effect 先探查缓存、命中即 set 后返回，未命中才取字节，
   成功后回填缓存（失败不入缓存，失败占位/重试语义不动）。

行为等价面：远端 URL、缺失附件、解码失败的占位与重试路径未动；
图面几何（468 钳、占位 160、接缝口径）未动。

## 四、量测

### 改前基线（机制量测）

- 原生：`load()` 派发点之前无任何缓存咨询（源码实证）——骨架
  可见帧数下限 = 一次全局队列往返 + 解码，恒 ≥1 帧，实机观感
  为「先骨架后图」（用户实报）。
- Web：`BlobMedia` 挂载首帧信号恒空（源码实证），占位节点必
  先于 img[src] 进入 DOM。

### 改后

- 原生机制断言（verify_ios [84] SF84）：探查为纯缓存读、探查点
  先于两条异步派发、SVG 回存恰一处且在光栅之后——全绿；负对
  照：摘除探查调用 → SF84 恰红（"loader probe call missing"）；
  摘除 SVG 回存 → 恰红（"svg store missing"）。
- 原生场景（桥 UITest `image_reentry_cache_direct`，EDT-62）：
  冷进预热 → 关篇 → 重进，断言图块与图文卡两面 hasImage ∧
  viaCache=true ∧ tone 身份逐值对（红/绿夹具）。已落码待装机
  首跑（见 §六装机格）。
- Web 探针 `tests/probe_img_firstframe.mjs`：导入双图夹具
  （image 块 + imgTextCard）首进预热后装 MutationObserver，
  返回列表重进，断言观察窗内 `.atomic-placeholder` 零插入、
  无 src 的 img 零插入、带 src 的 img 插入 ≥2。
  实跑结果（2026-11-28 本机，MOMENT_SQLITE=0 本地调试构建
  ——旗标只切换备忘数据存储后端，BlobMedia 与附件 IDB 路径
  与生产带旗标构建同路；headless Chromium 实跑）：新码
  **4/4 全绿**，计数 {placeholder: 0, imgNoSrc: 0,
  imgWithSrc: 3}（3 = 两呈现点 + 列表封面，均带 src 入
  DOM）。负对照（同一 dist 仅回退 blocks.rs 至基线重建）：
  计数 {placeholder: 0, imgNoSrc: 2, imgWithSrc: 3}，断言
  ②恰红——基线重进时两呈现点的 img 以「有尺寸预留、无
  src」形态先入 DOM（尺寸缓存命中时占位面就是这张空
  img，即用户所见骨架帧），src 随后才补；断言 ①守的是
  尺寸未知时的 .atomic-placeholder 形态，两形态合起来
  覆盖占位全集。
- Web 构建期锁（verify_rustweb §31）：缓存定义、(fid, gen) 键
  形、同步种子、探查先于取字节、成功回填——全绿；负对照摘除
  回填 → §31 恰红。

### 自检总账

- verify_ios：基线 767 ✓ / 6 ✗ → 改后 769 ✓ / 6 ✗（+SF84 两
  锁；B25-11 目录普查随新景改判二十景），红集与基线逐字一致
  （6 红全为本机无构建产物类），断言棘轮 CNT 406 / PRES 1408
  零增量。
- verify_rustweb：基线 164 ✓ → 改后 165 ✓（+§31（0.9.70 合并改号，原 §30）），红集逐字
  一致（14 红全为 dist 缺失类，本机未构建 dist 时的既有集）。
- cargo check -p moment-web：通过（23 warnings 为存量）。

## 五、Web 普查结论

同病、同线根治（见 §一/§三）。一处登记差异：首页封面
`CoverImg`（list.rs）与 BlobMedia 同形（挂载异步取字节），但其
URL 生产口径不同——封面走 manifest typed 直建 URL + 失败重试
语义，与块内呈现的 BlobMedia 路径不是同一条管线；本线未并入，
登记待议（见留账）。

## 六、留账

1. **装机格（随 0.9.70 首跑）**：EDT-62 场景
   `image_reentry_cache_direct` 真机首跑；人工格：冷进含图篇
   （骨架为真未就绪、允许出现）→ 关篇重进同篇（骨架零可见
   帧）→ 多图篇目（图多于缓存常态时 LRU 淘汰面的重进表现，
   淘汰项走冷路属预期）。
2. **图片页尺寸桶差异**：ImagePageView 用全尺寸桶、块内用
   2048 桶，解码缓存键不同——从块面进图片页仍走一次异步
   解码（属真未就绪、非本病），骨架在该路径保留为正。
3. **Web CoverImg（首页封面）**：同形异步首帧未并入本线
   （URL 生产与重试口径不同管线），待主线裁定是否另线根治。
4. **Web 探针 tree 全量回归**：本线未在 tree 另起克隆
   （tree /data 94% 临界、余约 1.1G，且现存克隆均为他线
   在用状态，不可覆盖）；探针已在本机同口径 dist 实跑
   （新码绿 / 基线负对照红，见 §四），并已登记
   tests/run_all_tests.sh 探针名单——tree 全量回归随
   0.9.70 组版批执行时自动带跑，届时以带旗标生产构建
   复核一遍。
5. SVG 光栅首载仍慢（WKWebView 光栅本身）：本线只治「重复
   进入重演」，首载耗时不在本线面内。

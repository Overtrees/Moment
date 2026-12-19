# 卡片编辑态选图换面根治（fix_card_edit_image_transitions）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 对象：原生 iOS + Web 编辑器，编辑态内选图回程（加图/换图）的换面
  过程。用户 2026-11-28 实报：点编辑后选图添加 UIUX 渲染动效差、
  有闪白。基线 main e420a91，分支 fix/card-edit-image-transitions。
- 分工：进入笔记首帧的骨架闪归 fix/image-card-skeleton-flash 线；
  本线只管已在编辑页内的选图回程换面。共享层接触面见 §6。

## 一、结论先行

**原生**：闪白/跳变的构成 proven 为三轴叠加——① ImageLoader 在源键
变化（`.reload`）时**先把已发布图清零**，呈现面在新图异步到达前落
无面分支（图块 = 无底色 ProgressView 行、图文卡图区 = 160 占位）；
② 选图字节写入存储后即被丢弃，呈现层再经「存储读回 + 解码」异步
全程取图，本可在手的解码结果无直达路；③ 全部换面为硬切（承载
`AnimImageView.updateUIView` 直赋新图），且图块/图文卡的高度随图比
派生、落图瞬间跳变。根治在共享层四点（§3），逐卡零特判。

**Web**：同病且更重——换图三流（图文 set / 画廊格换 / 图块换）**恒
陈旧、选了新图永不呈现**（probe 逐帧实证 + Dioxus 框架源码双证，
§4），与原生 fix_image_card_load 修过的病同型（呈现层不随源键重
载）；加图流可用但硬切。根治同构四点（§5），探针复跑全流终态
到位、高度单步、无占位帧。

## 二、原生逐流定因（证据：源码路径；轴号同任务书）

| 流 | 构成轴 | 机理 |
|---|---|---|
| 图块换图（replaceImage，已有图） | 2+4+5 | loader 清图 → ProgressView 无面行（高塌至 spinner 行高）→ 新图硬切、按新图比落高 |
| 图块空图加图（斜杠空块→replaceImage） | 2（无旧图）+4+5 | 玻璃占位面 → ProgressView 无面行 → 图；回程重读存储+解码 |
| 图块新建（附件面选图→addImageBlock） | 4+5 | 新视图 loader 异步首载：ProgressView → 图硬切落高 |
| 画廊加图（applyGalleryAdd 多选） | 3 变体+5 | 新瓦 = 新视图新 loader，逐瓦异步到达逐张硬现；占位面为非令牌散写 `Color.secondary.opacity(0.15)`；瓦高定 366、无跳 |
| 画廊换图（applyGalleryReplace） | 3+5 | 瓦身份键 = 项 fid（fix_image_card_load 定案）→ 键变重挂、新 loader、占位面 → 硬切；几何无跳 |
| 图文卡加图/换图（replaceImage） | 2+4+5 | 图区在 160 占位高与图高（钳 468）间塌/升、无过渡 |
| 图文行加图/换图 | 2+5 | 定高 188 无跳；占位为令牌面 T.pressBg → 硬切 |
| 附件单图加图（文件导入→addAttachmentBlock） | 3 变体+4 | ItemImageView 新生 loader；高随图比派生、占位 Rectangle 无定高 → 落图轻跳；占位面同为非令牌散写 |
| 头像（范围外登记） | 无恙 | data URL 通道：选图回调内同步解码 → JPEG → data URL，AvatarHolder 同步解码直换、圆形定几何——无占位、无异步窗、无跳 |

轴 1（选图器关闭动画叠拍）：PHPicker 委托先 `dismiss` 再异步读字节、
回主线程才 apply——内容换面发生在落下动画期间/之后，底层先行换成
空态的路径不存在；其视觉贡献 graded **inferred**（本机无 iOS 帧量
测面，真机终判格在 EDT-64）。轴 2/3/4/5 均为源码 **proven**。

## 三、原生根治落点（共享层单点，MomentApp.swift）

1. **换图不断画**（ImageLoader.load）：`.reload` 不再清已发布图，
   只复位失败态；新图由 deliver 单点替换。失败落定仍走旧口径
   （deliver(nil) → 失败面 + 失败行），数据语义零改动。
2. **缓存直达**（ImageLoader.load）：发异步加载前先探共享解码缓存
   （新增 `MediaDecode.cachedImage` 只读探针），命中即同步发布、
   不发取数。未命中恒走旧路——进入路径的加载决策不经本探针改判
   （与骨架线分工界，见 §6）。
3. **加图直达**（写入侧预热）：全部选图/导入/粘贴流都经的写入单点
   `Library.putAttachment` 成功后调 `MediaDecode.prime`——以手边
   字节后台解码入块内桶（SVG 嗅探跳过、失败不入缓存）。呈现层呈
   新 fid 时与上条合流，首帧即图面。
4. **换面过渡单点**（AnimImageView.updateUIView）：本承载是块内各
   图面的唯一换图点——旧图在面时换新图走 UIView 交叉淡化
   （0.2 + easeInOut，沿徽章/toast 一族既有动效值；首图上面与事
   务禁动画时直换）。几何动画挂高随图比的三面：ImageBlockView 与
   ItemImageView 以 `swapID`（图身份）为键、ImgTextBlockView 图区
   以图身份为键，各 `.animation(.easeInOut(duration: 0.2))`——高
   变化与像素淡化同拍；定高面（画廊瓦/图文行/封面）几何恒定不挂。
5. **占位令牌**：ItemImageView 占位面由散写 `Color.secondary
   .opacity(0.15)` 改 `T.fillSubtle`（与空瓦/图区占位同族令牌）。

行为零改动面：选图器、落盘（putAttachment 本体/清单登记）、
apply* 模型语义、排序/删除、gate 决策与 Diag 行（IMG reload /
reload ok 计数形态不变；新增一行 IMG reload cache 记直达路）。

## 四、Web 普查（probe_card_edit_swap，逐帧轨迹）

探针：夹具一篇（图文卡/画廊/图块/空图文卡/空图块），真实回程
（长按→卡菜单→编辑→点图区→filechooser 塞图），rAF 逐帧记
{包裹高 / img 自然尺寸序 / 占位在位帧 / 格网子元素}。改前轨迹
（基线 e420a91 dist，本机 Chromium）：

- A 图文卡换图（1600×900→900×1600）：159 帧自然尺寸序恒
  `1600x900`、高度恒 264.5、终态仍旧图 —— **陈旧**。
- B 画廊换图（→800×800）：同上，恒旧图 —— **陈旧**。
- D 图块换图（1000×1000→900×1600）：同上 —— **陈旧**。
- C 图文卡加图（空卡→1600×900）：可用；占位面持续至图挂载，
  1 帧未解码（0x0!），高度单步 209.8→264.5。
- E 画廊加图（多选 2 张）：可用；新瓦逐张到位，格网子元素
  IMG→IMG,IMG,IMG。

定因（框架源码 + 实证双证，proven）：`BlobMedia` 的 `use_effect`
无反应依赖——Dioxus 0.7 的 use_effect 只在挂载时与「效应内读到
的信号变化」时重跑，本效应同步段不读任何信号、props 不入依赖；
组件身份在三流中均不重挂（图文/图块按位、画廊按 `g{ix}` 位键），
故 fid 变化后加载永不重跑，与原生 fix_image_card_load 的闩锁病
同型。数据侧无恙（handle_media_files 落盘/写 doc 正常、C/E 加图
与重进可见新图旁证）。

## 五、Web 根治落点

1. **反应式重载 + 保留**（blocks.rs `BlobMedia`，全站媒体呈现单
   点）：效应改 `use_effect(use_reactive((&file_id,), …))` 把 prop
   纳入依赖；加载期不清空 media，新（URL, 尺寸）就绪才一次落定
   ——旧图持续在面、无占位空窗、几何随尺寸同帧落定。竞态以加载
   代际 `load_serial` 守卫（落定前 peek 对账，与原生代际守卫同
   义）。失败（附件缺失）沿旧 log_once、media 保持（换图失败不
   毁当前面）。
2. **选图预登记尺寸**（editor/ops.rs `handle_media_files`）：写
   入成功后以手边字节 `parse_image_size` + `record_fid_size` +
   `note_parsed`——新 fid 在呈现前已有预留几何（与原生 prime
   同义）。
3. **画廊瓦随项键**（blocks.rs gallery 分支）：键由按位 `g{ix}`
   改项身份（fid/url + 同源出现序消歧，与原生 tileEntries 同
   义）；换图即重挂，落点经预登记尺寸为预留盒、不落「加载中」
   文字占位（该占位面为 `--glass-content-bg` 白面，即 Web 侧
   闪白源之一）。

改后探针复跑（同 dist 条件）：A/B/D 终态全为所选新图，自然尺
寸序「旧图 → 0x0!（1 帧）→ 新图」，占位帧 0、无图帧 0，高度
单步（264.5→517.8 / 426.8 恒定 / 361→641.8）；C/E 与改前同形
（加图路本可用）。残余 1 帧 0x0 为同元素 src 换面时浏览器解码
瞬态（DOM 采样口径），几何已预留、无占位面介入，见 §8 留账。

## 六、与骨架线（fix/image-card-skeleton-flash）接触面

- ImageLoader：本线两处增量——reload 不清图、load 内缓存同步探
  针。未动 gate 决策、onAppear/onChange 挂接、各视图首帧分支
  （ImageBlockView 的 ProgressView 分支原样）——进入首帧的骨架
  决策仍归彼线；探针只对「本会话已解码过」的图生效，属彼线进
  入路径的缓存热态，不改其冷态判读。
- MediaDecode：只加 cachedImage（只读）/ prime（预热）两面，
  decode 本体、缓存键与尺寸桶未动。
- ItemImageView：占位面色随本线令牌化（secondary 0.15 →
  fillSubtle）、新增 swapID 动画挂接——彼线量测进入骨架时，
  占位面颜色基线以本线后值为准。
- MomentImageLoad.swift：仅 `.reload` 决策文档注释改述（保
  留语义归执行侧），行为零变更、IMG55-2 表驱动不受影响。
- Web BlobMedia：本线改其钩子段（use_reactive 签名行为合并锚
  点）；彼线 Web 份若动同函数，均为增量式、按锚点顺合。

## 七、断言与自检对账

- verify_ios 新增 [83] IX83-1..5：① loader 段清图赋值零残留 +
  直达探针/Diag 行；② prime 调用/定义/SVG 守卫单点；③ 交叉淡
  化全文件恰一且在 AnimImageView 段内；④ 几何动画三面
  （swapID ×2 + 图文图区身份键）；⑤ ItemImageView 占位令牌。
  本机结果：基线 767 ✓ / 6 ✗ → 改后 **772 ✓ / 6 ✗**，红集与
  基线逐字一致（全为无构建产物类），棘轮零增量。
- 负对照（原生）：reload 分支回填 `image = nil` 一行 → IX83-1
  恰红（段内清图计数 0→1），IX83-2/3/4 谓词不受扰；已还原。
- verify_rustweb 新增 §30（反应式重载恰一 / 代际对账恰一 /
  item_keys 定义+双消费 / 旧位键零残留 / 预登记恰一组）：
  **179 ✓ / 0 ✗ ALL PASS**。负对照（谓词级）：摘 use_reactive
  → §30(i) 计数 1→0 恰红；已还原。
- 编译级：swiftc -parse 两 Swift 文件干净；cargo check
  （wasm32）通过（警告为存量类）。
- 探针：tests/probe_card_edit_swap.mjs（新增，改前/改后两跑轨
  迹如 §4/§5；dist 为 MOMENT_SQLITE=0 本地调试构建、未部署）。

## 八、留账

- **装机目检格 EDT-64**（矩阵已登记，真机终判、不以本机结论
  冒充）：逐卡型加图/换图——单图块空图加图与换图、画廊操作条
  多选加图逐张上屏、画廊瓦换图、图文卡/图文行图区加图与换
  图、附件单图加图——无闪白、无高度跳、动效顺滑；顺带目检首
  页封面/列表行占位面色（ItemImageView 令牌化的共享波及面）。
- 原生 prime 竞态：预热解码若晚于呈现层 load 的异步取数，直
  达落空、走常规路（保留语义仍保不断画）——写入恒先于呈键、
  且有 sheet 落下动画垫时，概率低，装机格观察。
- 原生 SVG 选图：prime 跳过、走 loader 光栅路——空卡加 SVG
  首帧仍为占位面（换图有保留语义保底），与既有 SVG 呈现口径
  一致、不扩围。
- Web 换图 1 帧解码瞬态：同元素 src 换面的浏览器解码窗（探
  针 DOM 采样 1 帧，加图流改前同有）；若真机 WebKit 口径有
  感，须元素级双缓冲，另行立项。
- 视频选片回程（addVideoBlock 新建）不在本线范围：VideoBlock
  View prepare 键控为 fix_image_card_load 已登记的潜伏面。

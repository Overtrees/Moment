# 编辑页图片面加载架构重构：派生图磁盘层 + 预取有界并发（fix_editor_image_face_refactor）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


> 任务（用户 2026-11-29 21:52 明令）：编辑页图片块首入仍闪骨架
> （0.9.76 装机后实报），按红线彻底根治、修不顺就重构图片面加
> 载架构。呈现口径（骨架样式/接缝裁切）不动，动加载与呈现的
> 衔接架构。基线 main 96e1b47；worktree Moment-imgface2、分支
> fix/editor-image-face-refactor。不推送、不出包（组版归主线）。

## 一、真机基线时序账（0.9.76，桥实测）

实测对象：用户真实备忘 m-f62fe13d-911（15 块、多图），桥
editor_open 真实驱动开篇（2026-11-29 约 21:56 CST）。Diag
（UTC）关键行：

| 时刻（UTC） | 行 | 读数 |
|---|---|---|
| 13:56:41.323 | `IMG prefetch n=16` | EditorModel.init 派发 |
| 13:56:41.326 | 封面 seat register | 与 prefetch 同拍 |
| 13:56:41.386 | `SCROLL open` | 编辑器面已出（占位态） |
| 13:56:41.488 | 首张 `IMG load ok` | ms=101（FFI 读+解码+排队），dec=19 |
| 13:56:41.5–41.6 | 其余各图 load ok | ms=195–272，dec=16–92 |
| 转场 | `TRANSITION anim=568ms` | 开篇转场窗 |

时序结论（proven）：**解码本身不是大头**（dec 16–92ms），大头
是 4.1–4.4MB 原图经 FFI 读回 + 串行队列等待；面在 SCROLL
open 时刻即以占位呈现、图在转场动画窗内 100–270ms 后才逐张
落定——这 100–270ms 的「占位 → 成图」跳变即用户感知的闪。

跨开篇重复 load（主线 21:47–21:51 证据 + 本线定因互证）：
att-a3184762 等四图 21:47:31 已 load ok，21:50:56、21:51:07
两次开篇又各 load 一遍——解码成果跨开篇零留存，每次开篇全员
冷解码，prefetch 只能把冷解码提前到 init 同拍、消不掉闪。

## 二、缓存作用域定因（proven 机制）

1. **内存解码缓存容量物理装不下整篇**：MediaDecode 的
   NSCache totalCostLimit = 96MB；块内桶 2048 的单图成本按
   `宽×高×scale²×4` 计，3024×4032 原图降采样至 1536×2048
   后 ≈ 12.6MB/张。16 图篇全集 ≈ 200MB > 96MB——**整篇留存
   在现行上限下不可能**，NSCache 必然在开篇预取途中逐出早解
   的图；进程重启更全冷。此为跨开篇重复 load 的根因（机制
   级，非「作用域不对」：封面与编辑器面同键同桶、21:47 的
   load 与 21:50 的 load 之间无显式清缓存事件，是成本逐出 +
   进程生命周期共同作用；0.9.76 前逐出无打点、不可见，本批
   补逐出计数行收口）。
2. **prefetch 串行**：上批 prefetch 是单个 global 块内 for
   循环串行全篇，16 图 × 66–309ms 串成数秒；且 pending 来自
   `Set(fileIds)`——迭代序不定，首屏图无优先，与尾图同权排
   队。首屏图 ready 滞后即源于此。
3. **在途合流有效保留**：image(for:) 的 decodeGate + 二次探
   针使同键只解一份（上批已落、本批不动）；面首帧同步探缓存
   （Loader init 同步探针 + viaCache 注册键）已在位（EDT-62
   锁），本批不重做。

## 三、选型论证（任务书四方向逐条裁定）

| 方向 | 裁定 | 证据与代价 |
|---|---|---|
| ① 解码成果跨开篇留存 | **入选（主杠杆）**，形态 = 派生缩略图落盘缓存（MediaThumbStore），而非抬内存上限 | 抬 NSCache 上限治不了进程重启全冷、且 200MB 常驻内存与系统内存压力正面冲突；落盘派生把「重解码 4.4MB 原图」换成「读数百 KB 桶尺寸 JPEG 直解」，跨开篇与跨进程同享。代价：磁盘占用（512MB 帽 + LRU）、失效面（见 §四边界）、JPEG 有损（q0.82、桶尺寸与内存解码产物同尺寸级，呈现口径内不可辨） |
| ② 预取起点提前到导航意图 | **否决**（证据不支持） | EditorModel 在点行时同步构造（openMemo 同步路径 + 转场桥路同理），init 内 prefetch 派发行与 seat register 仅差 3ms——起点已 ≈ 点按时刻，不存在可提前的间隔；杠杆在留存与吞吐，不在起点。openMemo 不加投机预调用（避免无收益代码） |
| ③ 面首帧同步探缓存全图片面统一 | **已在位、不重做** | Loader init 同步探针 + viaCache 机制键（fix_image_card_skeleton_flash 已落、EDT-62 场景锁）；本批使其探针背后多一级磁盘命中（探针未命中 → 加载路先读派生），面代码零改动即全图片面（image/gallery/imgText/imgTextRow/music 封面共用 ImageLoader）统一受益 |
| ④ 首屏图优先解码（队列分级） | **入选（轻量形态）** | 不另立优先级队列：prefetch 改文档序派发（文档序 = 编辑器纵列自上而下 = 首屏序）+ 信号量钳 4 并发，首屏图天然在第一波并发内；面自身加载走 userInitiated 且与 prefetch 同键合流，不被预取饿死 |

附加机制：**逐出可观测**——NSCacheDelegate 计数、每 32 次记
`IMG cache evict total=`，终结「逐出无声、只能反推」。

## 四、落码（MomentMediaDecode.swift 单文件内分节）

1. **MediaThumbStore（新 enum，AnimImageView 与 ImageLoader
   之间）**：目录 `Library/Caches/MediaThumbs/`；文件名
   `<fid 安全形>__<bucket>.jpg`；写 = utility 串行队列、
   `.atomic`、已存在不重写、写成 logOnce 记
   `IMG thumb write fid= bytes=`；读 = CGImageSource 直解
   （ShouldCacheImmediately 强制解码）+ touch mtime（LRU 依
   据）；动图（`image.images != nil`）跳过落盘（防钉成首
   帧）；`remove(fid)` 按前缀删全桶；总量帽 512MB、超帽按
   mtime 自旧修剪至 90% 并记 `IMG thumb trim n= freed=`。
   边界：Caches 域 = 系统可清 + 救援 cache-clear 清单已含
   Library/Caches 全域（现成失效面）；备份 ZIP 只经存储层
   导出附件原图、从不读 Caches，派生图不入备份包。
2. **写钩恰 2 处**：image(for:) 解码回存点（面加载/预取/
   prime 三路汇合）+ store()（SVG 光栅路）；均仅 fid 键 +
   maxPixel 非 nil（URL 源内容可变不落盘、全尺寸桶不落）。
3. **diskImage 解析点（MediaDecode 内）**：内存探针后的第
   二级——读派生、回填内存缓存、记 `IMG disk hit <tag> ms=`，
   返回 (image, bytes, ms)；未命中返回 nil。
4. **ImageLoader fid 支磁盘先行**：既有 global 派发内先试
   diskImage，命中即 deliver（decodeMs/loadBytes 按派生口
   径）；未命中走原 publish 路（嗅探/解码/失败语义不变）。
5. **prefetch 重写**：保序去重（文档序）→ 逐 fid 独立派发、
   `DispatchSemaphore(value: 4)` 钳并发、DispatchGroup 收
   口；逐 fid 三级解析（内存探针 → diskImage → 原始字节解
   码，SVG 跳过口径不变）；收口记 `IMG prefetch done
   n=<ok>/<total>`（旧形态无完成行、全程耗时不可判读，一
   并补齐）。
6. **prime 失效**：附件写入单点回程先摘同 fid 内存产物 +
   `MediaThumbStore.remove(fid:)` 再按新字节预热——堵「同
   id 重写供旧图」（旧形态「已缓存即跳过」在同 id 换内容
   时同型陈旧、并入收口）；SVG 字节不走位图管线的早退保
   留、失效两摘先行于它。
7. **evictAllDecoded（场景专用钩）**：整表逐出内存解码缓
   存，供 EDT-62 扩相构造「内存冷、磁盘热」条件；呈现/加
   载路径永不调用。

## 五、断言与负对照

- **verify [124] IT124**（新组，[122][123] 为拆分合流线预
  留）：IT124-1 落盘层形制（MediaThumbs/cachesDirectory/
  512MB 帽/thumb write/thumb trim/remove/动图跳过/atomic
  写）；-2 写钩恰 2；-3 diskImage 读派生 + 回填 + 命中记
  行；-4 loader 段内 diskImage 调用位在 attachmentData 之
  前；-5 prefetch 段含信号量 + 完成行 + 三级解析 token
  （PF118 既有 token 同段保留）；-6 prime 段含 remove 且
  全文件恰 1；-7 willEvictObject + 逐出计数行 + 场景钩在
  位；-8 场景扩相锚（evictAllDecoded/exists/disk hit 行/
  断言名）。
- **桥场景 EDT-62 扩相**（UITestScenarioImageReentry，不新
  增景——catalog 23 景恰等锁不动）：第二轮 reentry 后增
  evict 步（断言两夹具 thumbs_on_disk + memory_evicted）
  → close → open → diskReentry 步（断言两面 hasImage、
  tone 仍为夹具本色、窗口内逐 fid `IMG disk hit fid=` 行
  在位）。无派生层时 disk hit 行无从产生、此相必红（机制
  负对照内建）。catalog grades 文案与
  plan_selftest_coverage.md EDT-62 行同步改指。
- **负对照（本机构造实跑）**：摘 loader 磁盘先行 / 摘任一
  写钩 / 摘信号量三件，各恰红对应 IT124 子项（结果见 §六）。
- 既有锁避让已逐条核：SF84（store( 计数 ==1、cachedImage
  纯读——新代码直用 cache.setObject 不经 store()）、PF118
  （load ok/hit/reload ok/cachehit 行各恰 1、prefetch/init
  锚）、IMG55-5、IX83-2（prime 恰 1）、GS104-1、MD64-4
  （maxPixel 默认值签名恰 2——diskImage 签名不带默认值）、
  `MediaDecode.image(` 计数 ==1（新代码一律 image(for:/
  diskImage( 直名）。棘轮 CNT=406/FLOOR=34/PRES=1408 不动。

## 六、验证结果

- **swiftc -parse**：MomentMediaDecode.swift、MomentBridgeUITest
  .swift 均无报错通过（本机 Swift 6.4.2）。
- **verify 双跑（本线树）**：两跑一致——[124] IT124-1..8 ✓；
  全量唯一 ✗ 为 6 条「无构建产物」类（ipa 不存在 / Assets.car
  / 开屏向量 ×2 / 语言包 / SG49-4 无样本），与基线 96e1b47
  在同法新 worktree 的 verify ✗ 集合逐项相同（基线日志中
  SG49-4 等行因脚本并行段输出交叠重复出现、本线第二跑同
  现象，属输出交叠非断言差异）——**源码面零新红**。产物类
  ✗ 待主线组版在 tree 构建后由冒烟收口（本线不出包）。
- **负对照（IT124 python 段对突变副本实跑）**：正例 IT124
  OK；摘 loader 磁盘先行 → 恰红 IT124-4；摘 store() 写钩
  → 恰红 IT124-2（写钩计数 1≠2）；信号量 4→16 → 恰红
  IT124-5。三件皆点名对应子项、无连带误红。
- **计数锁自查**：MediaThumbStore.write( ==2、remove( ==1、
  `MediaDecode.image(` ==1、`MediaDecode.store(` ==1、
  `maxPixel: CGFloat? = nil` ==2、prime/prefetch 定义各 1
  ——SF84/PF118/IMG55-5/IX83-2/GS104-1/MD64-4 既有锁全保。
- 桥场景 EDT-62 扩相为装机面断言，随主线组版后在 tree/真
  机首跑（本线无出包授权）；判读见 §七。

## 七、装机复验判读表（归主线组版后执行）

| 步骤 | 期望 Diag 证据 | 判读 |
|---|---|---|
| 冷启首开多图篇（首次） | `IMG prefetch n=16` → 各图 `IMG load ok`（口径同 0.9.76）→ `IMG thumb write fid=` 逐 fid（logOnce）→ `IMG prefetch done n=16/16` | 落盘层建成；done 行耗时可与 0.9.76 串行账对读，并发后应显著缩短 |
| 同篇关篇重开（同进程） | 两面 viaCache 直达（EDT-62 既有口径）；若内存被逐出则见 `IMG disk hit fid=` 逐 fid、`load ok` 新增 ≈ 0 或仅 disk 口径 | 留存生效；`IMG cache evict total=` 行可佐证逐出发生过 |
| 杀进程重开同篇（跨进程） | `IMG prefetch n=` 后逐 fid `IMG disk hit`、`prefetch done` 快速收口、无整篇 `IMG load ok` 冷解码列 | 跨进程留存成立——本批主判据 |
| 换图（同篇内替换一张图） | 新图正常 load ok + thumb write；旧 fid 派生不被误供（tone/目检） | prime 失效链无回归 |
| 桥景 image_reentry_cache_direct | 全步 pass（含 evict/diskReentry 两步新断言） | 机制面 proven 补齐 |

首帧像素级「骨架可见帧数」仍不在场景证据面（桥无像素通
道），归装机格真机目检终判——本批把图 ready 时刻压进转场
窗前段（磁盘直读个位 ms 级 + 回填后同步直达），目检期望：
开篇即图面、至多首开第一篇有冷解码过程（落盘后同篇恒
热）。

# QQ 音乐封面糊根治（fix_qq_music_cover_blur）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-30 13:51 真机报告：QQ 音乐平台抓取的封面很糊；13:53 补一手对照——**Web 端 QQ 抓取高清正常、只有原生糊**。本批按逐段 diff 定界：以 Web 的 QQ 封面 URL 构造为参照真值，原生在其余各段与 Web 逐段同果，唯独读侧归一缺了 QQ 分支。修法 = 原生向 Web 口径对齐到同一单点，不另立原生专用尺寸。基线 main 1944d80（0.9.82），分支 fix/qq-music-cover-blur，随 0.9.83。

## 一、定界账（证据分级）

### 源头尺寸（proven，活探）
双端共用同一 Worker `GET https://mynote.overtrees.workers.dev/meta?url=` 取元数据。2026-11-30 活探 QQ 链接（y.qq.com/n/ryqq/songDetail/0039MnYb0qxYhV，《晴天》）返回：

```
cover = https://y.gtimg.cn/music/photo_new/T002R300x300M000000MkMni19ClKG.jpg
```

即**源头恒为 300×300**（33 KB 实测）。同专辑 gtimg CDN 各尺寸段活探全 200 且像素属实（file 实测）：300×300（33 KB）/ 500×500（81 KB）/ 800×800（184 KB）/ 1200×1200（375 KB）——photo_new 是按 URL 尺寸段即时缩放的服务，尺寸段是入参、不是存量变体。

### 逐段 diff（双端对照，proven by code）
| 段 | Web | 原生 | 判定 |
|---|---|---|---|
| 抓取拼装 | cards.rs `fetch_link_meta` → 同一 /meta | MomentEditorModel `fetchLinkMeta` → 同一 /meta | 同果 |
| meta 落盘 | resolve 后 meta 原样入 node | `startResolveCard` meta 原样入 node | 同果（存量即 300 段 URL） |
| **cover 读侧归一** | blocks.rs `proxy_img`（musicCard 与 linkCard 两渲染点同走）：QQ 段 `T002R\d+x\d+` 逐位扫描 → **800x800**；mzstatic wp → 600x600bb；末了包 Worker /img 代理 | CardBlockView.cover：`extractCardURL` 后**只有 mzstatic 归一**（`\d+x\d+bb.` → 600x600bb），QQ 段原样透传；直连加载、无 /img 代理 | **分叉点：原生独缺 QQ 升尺寸分支** |
| 缓存键/派生 | 浏览器按最终 URL | ImageLoader 以最终 URL 串为源键；URL 图不走附件磁盘派生（派生只辖 fileId 路） | 无损耗：键随 URL 变自动重取 |
| 解码 | 浏览器原生 | MediaDecodePolicy 块内降采样上限 2048px 长边 | 无损耗：2048 ≫ 封面源尺寸，不构成降质 |
| 呈现几何 | .lkc-cover 2.4:1 整宽、object-fit cover | readyCard 同 2.4:1 整幅出血、scaleAspectFill | 同口径 |

`extractCardURL` 对已成形 URL 逐字透传（字符集含 gtimg URL 全字符），排除其改写可能；ImageLoader 的 URL 路 `URLSession.dataTask` 直用入参串、无改写无代理——分叉只此一处。

### 需求侧（量化）
封面盒 2.4:1 整宽：iPhone 15 Pro 屏宽 393pt、编辑体横距 16pt → 卡宽约 361pt、盒高约 150pt，@3x 需求约 **1083×451 px**。300×300 方图 cover 裁切后有效区 300×125 px，铺满即约 **3.6 倍放大**——糊的量级与用户实报吻合。800×800 时有效区 800×333、放大 1.35 倍，与 Web 现行观感一致（用户判 Web 高清正常）。

### 平台对照（活探 /meta，proven）
- **QQ**：300×300 —— 唯一小图源头，且唯一双端分叉，**个例**。
- **网易云**：返回 p2.music.126.net 无尺寸约束 URL（原图直出、大图），双端同用，不糊。
- **Spotify**：i.scdn.co `ab67616d0000b273…` = 640×640 变体（Worker 已取大变体），双端同用。
- **Apple**：Worker 给 1200x630wp 画布变体，双端各有归一到 600x600bb（Web 在 proxy_img、原生在同一 getter），已同口径。

结论：通例健康、QQ 个例；修法范围 = 原生读侧补 QQ 一分支，不动其他平台、不动 Web。

## 二、根治

- **纯核心**（MomentImageLoad.swift，Foundation-only 纯值面、宿主可测，沿本文件 ImageLoadGate/MediaDecodePolicy 先例）：新增 `CardCoverURL.upgradeQQ(_:)`——与 Web blocks.rs 的 QQ 分支**逐位同构**：门 = 串含 `y.gtimg.cn/music/photo_new/T002R`；取首个 `T002R` 后按 `\d+x\d+` 逐位扫描（尺寸后紧跟专辑 ID、字母数字同形，禁止按非字母数字截断——Web 注释同戒，截断吞 ID 拼出的 URL 在 CDN 上 404）；命中则尺寸段替为 `800x800`、其余逐字节保留；不匹配原样返回。
- **接入单点**：CardBlockView.cover 在 `extractCardURL` 之后、mzstatic 分支之前恰一处调用（与 Web proxy_img 内分支序一致；两分支主机互斥）。全 App 卡封面读侧只有此一 getter（`meta["cover"]` 读取点普查恰一处；首页封面派生不纳入 musicCard/linkCard 外部封面，与 Web cover_in_node 同口径），无第二消费面。
- **不走 /img 代理**：原生历来直连加载各平台封面（呈现/失败语义已成事实），/img 包裹是 Web 浏览器侧的传输形态、非 QQ URL 构造口径的一部分；本批只对齐尺寸段构造，不改原生加载通道（行为等价）。

### 存量口径
落盘数据**零改动**：双端存的都是 /meta 原始 cover（300 段），归一恒在读侧/渲染侧发生（Web 亦然）。已存 QQ 音乐卡在新版重开/重渲染即自动升 800，无迁移、无静默改用户数据；缓存以新 URL 为键自动重取，旧 300 图缓存条目自然闲置（内存/解码缓存进程级、无落盘残留问题）。

### 回退口径
不另设加载失败回退，理由与 Web 同构造：① photo_new 按尺寸段即时缩放，不存在「有 300 无 800」的专辑形态（活探四档全 200 且像素属实；Web 与原版多年以 800 段在产运行、用户本机曲库 Web 面高清正常即实证）；② 改写只在主机+路径+标记+`\d+x\d+` 四重严格对齐时触发，非此形态的 URL 逐字节不变——无封面回归的唯一理论通道（异形态 QQ URL）被模式门挡在门外；③ 若在 ItemImageView 另加「失败换原 URL 重试」，须侵入其被多组断言锁住的键控结构且与 Web 失败语义分叉（Web 无回退、失败即占位面），违行为等价。负对照与模式门用例（T001R/缺段/异主机等八透传形）由 QC162-1 锁死。

## 三、断言与验证

新增 verify 组 **[162] QC162**（置于旧 [116] 汇总门之前组区——门后在本地环境红下不可达，RC158 同坑先例；组号沿革：本组在线内自编 [161] QC161，0.9.83 组版按合流序顺延改判 [162] QC162——[160] 归回收页多选线 RM160）：
- **QC162-1 行为表驱动**（宿主 swiftc 编译 MomentImageLoad.swift + 内嵌断言体真跑）：14 例——改写六形（活探实形 + 专辑 ID 保全、150/500 升 800、已 800 幂等、查询串保全、无扩展名、0x0 退化形与 Web 扫描同果）+ 透传八形（T001R、无数字、缺 x、缺二段数字、异主机、网易云、Spotify、空串）。
- **QC162-2 单点锁**：`CardCoverURL` 定义恰一、`T002R800x800` 字面全 App .swift 仅 MomentImageLoad.swift 一文件持有、getter 恰一处接入、纯核心无 SwiftUI 混入。
- **QC162-3 邻支不动锁**：同 getter 的 mzstatic 归一（600x600bb）逐字在位。
- **负对照实测**：把纯核心目标尺寸回植 `T002R300x300` 后表驱动恰红改写六例（case 0–5）、透传八例全绿；还原后复绿。
- 本机验证：verify_ios **943 ✓ / 6 ✗**（基线 940 ✓ / 6 ✗，净增恰 QC162 三条；6 红与基线逐字同集、全为无产物环境红）；swiftc -parse 两文件过；Web 参照面未动，`cargo +1.99.0 test -p moment-web proxy_img` 4 例全过（qq_branch_unaffected 等，证参照真值在位）。

## 四、装机目检格（随 0.9.83）

1. 原生打开任一存量 QQ 音乐卡（此前抓取的旧卡）：封面应与 Web 同曲目卡肉眼同清晰（纹理/字边锐利），不再呈 300px 放大糊感；Diag/注册面 image.item 的 url 应为 `T002R800x800` 段（地标域 link）。
2. 新粘一条 QQ 音乐链接建卡：解析完成后封面即高清（落盘 meta 仍为 300 段属正常——升尺寸在读侧）。
3. 对照面不回退：Apple Music 卡封面仍为紧方图（600x600bb 归一在位）、网易云/Spotify 卡封面与旧版观感一致；QQ 卡加载失败占位面与旧版同形（失败语义未动）。
4. 首页列表、编辑页两面各看一眼：封面只在卡内呈现（首页封面派生不含音乐卡，与旧版一致）。

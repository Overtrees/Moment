# Web 标题胶囊副标题仍省略二修（2026-12-15）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

## 云端实报（一修 86f2ae5b / 新戳 6a748dd64d 已确认加载）

- 新建「无标题」副标题「上午 11:35 · …」字数省略；改短标题
  co-note 仍「上午 11:36 · …」；正文有内容「· 1…」仍裁；
  长标题 TEST-131-cloud 胶囊变宽才完整「· 14字」。边框单层细边 PASS。
- 形态判读：胶囊只按标题定宽，meta 宽未计入（与一修前指图
  同形态：内容盒 51 vs meta 全文 71.8）。

## 本地复现账（真序列逐拍量测）

- 生产域 WebKit（UTC 一位数时）：全程不省略，capW 108→113.8。
- 本地归档 6a748dd64d Chromium/WebKit + 上海时区 + en-US
  （强制「上午 11:38」两位数时）：393 与 1280 两视口全程
  不省略，capW 113.5→119.1（393）/ 147→154.2（1280），
  meta 变更 observer 重定宽正常。
- Range 量 ellipsis 本体：双引擎均量得全文宽（73.3/77.5），
  「Range 返回截断宽」假说证伪。
- 结论：本地双引擎不复现，云端差异在量测环境面——本体
  Range 量测对裁剪/祖先 transform（进场动画缩放）/陈旧
  脱离节点（框架替换 meta 元素后控制器引用失效）/字体与
  分档落定前量测四路无防御，任一命中即 meta 宽失真归零、
  胶囊退化只按标题定宽，且无后续事件必然纠正。一修探针
  settled 夹具 PASS 属构造路径假绿。

## 根治（机制整替量测面）

- meta 宽改离屏镜像实测（`meta_mirror_w`）：字体逐拍同步
  meta computed（font-family/size/weight/style/letter-spacing），
  文本取活节点 textContent；不量带 ellipsis 裁剪的本体。
- 活节点重查（`live_meta`）：每次定宽前按胶囊子树重查
  `.editor-title-meta`，框架替换元素即换引用。
- 落定重定宽：attach 后 rAF 与 `document.fonts.ready()`
  各补一拍 sync_width（未变不写）。
- 目标宽向上取整，免亚像素取整触发 ellipsis。
- Diag `titleGeom` 增 `mw=`（meta 镜像宽）字段，云端再现
  可直接判读 meta 是否计入。
- 标题镜像与 meta 镜像共用 `make_mirror`/`sync_mirror_font`；
  web-sys 补 FontFaceSet 特性。iOS 不动。

## 断言

- 探针 `probe_title_capsule_meta` 升级真序列模式（argv[2]=baseURL）：
  Chromium+上海时区+en-US，新建→无标题→改 co-note→Enter→
  正文输入字数变化→长标题，逐拍断言 meta 不省略
  （scrollW<=clientW+1）且胶囊宽>=meta 全文宽+内距。
  夹具玻璃单层检查保留。
- verify §117 扩锁：镜像量测/活节点重查/落定重定宽/mw 字段
  必在，Range 量 meta 本体旧路零残留（负对照）。

## 未验

- 合流重部署后云端浏览器生产复测（同序列）；真机 Safari 终判归用户。

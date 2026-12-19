# image.item 色调注册采样面整体取空：定因与根治（fix_image_item_face_registry）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 分支 `fix/image-item-face-registry`（基线 main `dd23e52`），
  本线只落码 + 本机自检，不出包不推送，随下版组版。
- 触发：0.9.74 装机桥验收全量 13 景仅一红格——三个独立场景的
  图像色调采样断言整体取空（用户总指示：全面推进、不逐批
  请示）。

## 一、症状（设备实证，2026-11-29 桥实跑）

| 场景 | 步/断言 | 期望 | 实得 |
|---|---|---|---|
| gallery_add_append（EDT-63） | step4 `appended_tiles_render` | ff0000/ff00ff/00ffff | **missing×3**（分层 actual：条目缺失） |
| gallery_items_follow（EDT-61） | step2 `baseline_tones` | ff0000/00ff00/0000ff | none/none/none |
| image_block_seated_load（EDT-60） | step4 `stock_tones_intact` | ff0000/00ff00/0000ff | none/none/none |

三景的落座/追加/落盘/尾附序等模型面与持久面断言全 proven 通
过——模型与数据面无恙，红独占「图像色调注册采样」一面。

## 二、定因分级

### proven

1. **取空 ⟺ 注册条目缺失**（形态判别）：场景经
   `UITestRegistry` 读 `image.item` 条目的 state 闭包；tone 闭
   包 `imgToneHex(loader.image)` 在图未载时回空串而非 nil，
   `faceState` 回 nil 只来自条目不存在；EDT-63 的分层 actual
   亦直印 `missing`（条目缺失，与未出图/失败分层有别）。两
   代构建（0.9.71、0.9.74）同形态。
2. **红独占 image.item**：同一批运行内，image.block（EDT-60
   step3 `image_shows_in_place`，tone=ff00ff）、image.imgtext、
   editor.blockRow、editor.scroll、home.row 等注册面皆可读
   ——注册表本体、场景轮询原语（`ctx.poll` 主队列异步步进、
   runloop 不被长占）、采样判读链均可用。
3. **image.item 的注册路径是全仓最深的一条**：条目由此前
   `ItemImageView.body` 末尾 `.background(UITestAnchor)` 写
   入——触发 = 该 UIViewRepresentable 的 `updateUIView`，
   注销 = `dismantleUIView`；而画廊瓦的 ItemImageView 嵌在
   LazyVGrid 细胞内、再被 GeometryReader 包裹（galleryTile）。
   其余可读面或为块行直属视图的锚点（image.block/imgtext/
   blockRow），或已改容器对账制（home.row）。
4. **同型缺陷有设备实证定案先例**：fix_home_row_registry
   （2026-11-28，0.9.64 真机）——home.row 旧制同押锚点
   `updateUIView`/`dismantle`，实证症状含「新建行在场景时
   间窗内未注册（rowState 读 none、poll 5s 无行）」与幽灵残
   留；定案结论：「注册面契约是『行在位 ⇔ 在呈现行集
   内』，实现却把真值押在细胞实现/拆卸上——真值源选错本
   身即缺陷。」治法是把注册触发面迁出 UIKit 细胞生命
   周期。
5. **旧定性（封面夺键）已被新证据降格**：§4.14 的分键修
   复（anchorScope，提交 28840b6）确证在 0.9.74 包内
   （`git merge-base --is-ancestor` 对 dbb56cf 成立），症
   状逐值不变——夺键/悬空不是主因（至多是 0.9.71 时代的
   并发次因）；且旧报告自记「具体夺键/悬空窗口序列为
   inferred」、其复跑格在 0.9.72/0.9.73 验收中均未跑成
   （device_busy 等），从未被绿跑确认。本批按证据改判，
   不沿旧定性收官。

### inferred

- 瓦视图本体在场景时间窗内已在席并出图：编辑器在前台、
  画廊居夹具篇首屏（.media 夹具仅 3 块）、块行面
  （editor.blockRow）在位且其 tapTile 等动作可达、用户日
  常使用画廊出图正常。故断层定位在锚点注册触发面，而非
  瓦渲染或 LazyVGrid 实现窗。
- 锚点失效的具体序列（updateUIView 未达 / 量测副本
  dismantle 误摘等时序）无设备侧注册日志可考——本批已补
  注册/注销 Diag 行，复跑即可判（见 §五判读分叉），不冒
  充 proven。

### unknown

- 若复跑仍 missing 且 Diag 无 register 行，则上条 inferred
  被推翻、瓦视图未在席（LazyVGrid 实现窗面）——届时按格
  网实现面另行定案，本批不预判、不预修。

## 三、修复（MomentApp.swift · ItemImageView）

按 home.row 定案的同型治法，把注册真值从 UIKit 细胞生命
周期迁到**视图自身的 SwiftUI 生命周期**——与本视图 loader
的加载触发同钩同位，「条目在位 ⇔ 本视图在席」由构造保
证：

1. **摘除** `.background(UITestAnchor …)` 注册块（image.item
   条目构造改单点入 `registerFace()`，全仓恰一）。
2. **注册** `registerFace()`：`onAppear` 内与 `loader.load`
   同钩调用；源键变化的既有两钩（`onChange(of: fileId)` /
   `onChange(of: urlString)`，与重呈 loader 同点）各补一
   次重注册——实例键随源键走、注册表按属主移键、旧键不
   留残。
3. **注销** `unregisterFace()`：`onDisappear` 单点，与注册
   成对，不留跨场残影。
4. **属主** `FaceOwnerBox`（`final class … : ObservableObject`，
   `@StateObject` 托管稳定 UUID；@State 宏在本工具链缺失
   的既定口径）——注册/注销恒同一属主，不依赖视图结构体
   值身份。
5. **状态闭包不变**：仍捕获本视图 `loader`（@StateObject
   稳定身份），读时恒现值——注册只需在位、内容永不陈
   旧；键集（fid/url/hasImage/failed/viaCache/tone）与键
   空间（BF87-1：瓦裸键、cover/link/att 分域，
   `faceInstance` 单点组合）逐值不变。
6. **Diag 证据面**：注册/注销各记一行
   `UITEST face image.item register instance=…` /
   `… unregister instance=…`——复跑时序可判（见 §五）。
7. **一处口径差登记**：新条目 `frameInWindow` 恒 nil（旧
   锚点以 providesFrame=false 供宿主帧）——普查全仓场景/
   探针无 image.item 帧消费方（读点皆 state；followStep
   全集扫描亦只读 state），无行为差。

退化例（与旧制同义、不变）：同一画廊内同 fid 重复添加时
两瓦同实例键——属主后到者持键、先在者离席不误摘（注册表
属主语义），持键者离席则条目随之注销而另一瓦仍在——此退
化在锚点制下同存，夹具与场景均不涉（fid 互异），留账不
在本批扩面。

## 四、断言与负对照

- verify_ios.sh 新增 **[114] IF114-1..3**（组号沿革：[96]
  留 B2 GS96、[97] SD97，本组原取 [98]；0.9.75 合流
  改判：主线 [98] 已归拆分 B2 GS98，本组改判
  **[114] IF114**，下文组号以改判后为准）：构造单点
  （`id: "image.item"` 全仓恰一、register/unregister 定
  义各一、FaceOwnerBox 定义恰一 + @StateObject 托管 +
  `owner: faceOwnerBox.id` 恰 2）/ 触发面对账
  （registerFace 出现恰 4 = 定义 1 + 三钩、unregisterFace
  恰 2 = 定义 1 + onDisappear、段内 `UITestAnchor(` 零残
  留）/ 证据面（注册/注销 Diag 各恰一）。汇总行 ALL PASS
  增列 [114]。
- **负对照三件（副本手法、均已实跑）**：① 基线 dd23e52
  源（锚点制）→ IF114 红 12 项；② 本批源摘
  `.onDisappear{unregisterFace()}` → 恰红注销对账项；
  ③ 本批源摘 onAppear 内一处 registerFace() → 恰红
  `registerFace occ 3 != 4`。
- 普查教训一笔：初版 IF114 以子串计数 `registerFace()`，
  被 `unregisterFace()` 的同名子串多计 2——改正则负向后
  行 `(?<!un)registerFace\(\)` 后计数归真；与 AGENTS.md
  「标识符须逐字回源」同宗，留痕于此。

## 五、本机自检实账与复跑口径

- `swiftc -parse`（本机 Swift 6.4.2）：改后 MomentApp.swift
  净过。真编译归下版组版 smoke_ios.sh 全序（本机编译级
  自检口径；首轮自检曾以 `@State` 触 [2] 工具链禁区红，
  即时改 @StateObject 属主盒后归零——该红为本批真收获，
  非环境红）。
- **verify_ios.sh 全量双跑对账**（本 worktree vs 主仓基线
  dd23e52，按断言名去重集合 diff）：基线唯一绿集 814、
  本批 806；「基线绿、本批缺」9 行全为产物在位行（产物
  含 Assets.car/两 splash vector/五包 md5/ipa 大小/可执
  行在位/天气 key 注入/car 内容/SG49-4 行为对照）——
  worktree 无 build 产物所致，非源码面；「本批独绿」恰
  IF114-1..3 一行；红集：基线 {ipa 陈旧、SG49-4}、本批
  {ipa 不存在、产物缺 Assets.car、产物缺 splash vector
  ×2、产物语言包缺失、SG49-4}——全为产物类，**源级零
  翻红、零预期外变更**。棘轮与计数锁（含 BF87-1 键空间、
  CS88/PD71/PD72/TM85/TS95 的 38 遍构建接线）两侧同值。
- **桥复跑口径（留主线，本批并入后、需用户前台窗
  口）**：下版装机后跑 gallery_add_append /
  gallery_items_follow / image_block_seated_load 三景全
  步。期望：三格转绿、actual 为逐瓦 tone 值；Diag 窗口
  内每瓦见 `UITEST face image.item register instance=
  att-uitest-ga/gb/gc`（及追加瓦 gx/gy、替换瓦 gd）。判
  读分叉：仍 missing 且无 register 行 → 瓦未在席说成
  立、转格网实现面定案；register 在位而 tone 不符 →
  转加载面（IMG55 键控闸门）定案；register/unregister
  高频交替 → 生命周期抖动面定案。三叉皆有据可依，不再
  盲判。

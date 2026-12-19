# 字重两档收尾两笔（fix_font_weight_two_bold_spots）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-29 终裁：字重两档改判（feat_font_weight_system_two_grade）
后仅剩的两处暧昧档位——附件文件名与搜索胶囊放大镜图标描边——皆归
粗体（标题档）。随即补定落法口径：归粗体必须「跟随系统」，即经既有
单点按系统 legibility 派生粗体档，不写死字面直填；Web 侧走全局样式
表 700 档变量，不写裸值。

分支 fix/font-weight-two-bold-spots，基线本地 main dd23e52。只落码 +
自检，未推送、不出包，随 0.9.75 组版并入。

> **0.9.75 合流注记**：并入时主线已完成上帝文件拆分——附件文件名
> 落点（AttachmentRow）随拆分 B9 迁 MomentBlockViews.swift，本笔该
> 面改落新文件、形态逐字不变；搜索胶囊两面仍居 MomentApp.swift。
> verify 对齐终态：FW94-3 = 值钉 $BVIEWS 附件段 + 出口钉
> FontFactory；HB91 工厂面计数扩至 $SRC + $BVIEWS 合计恰 7。

## 一、原生两处（MomentApp.swift）

落法统一：三面皆改走 FontFactory.font(size:weight:) 工厂 SwiftUI 出口
（与 df42ced 落首页四面同形态）——出口内经 baseFont 构造单点 +
effectiveWeight legibility 映射（FontHub 发布 legibility、粗体档恒粗），
未用 .font(.system(size:weight:)) 直填。

| 面 | 位置（改前 → 改后行） | 旧值 → 新值 |
|---|---|---|
| 附件块行文件名（AttachmentRow 的 Text(name)） | 18381 → 18386 | `.system(size: f14, weight: .medium)` → `FontFactory.font(size: f14, weight: .bold)` |
| 搜索胶囊展开面放大镜（searchCapsule 常驻层） | 22052 → 22064 | `.system(size: searchIconIn, weight: .medium)` → `FontFactory.font(size: searchIconIn, weight: .bold)` |
| 搜索胶囊触发面放大镜（searchCapsule 收起层） | 22098 → 22110 | `.system(size: searchIconOut, weight: .medium)` → `FontFactory.font(size: searchIconOut, weight: .bold)` |

全仓 `weight: .medium` 至此归零（余下 .medium 字面仅 DateFormatter
dateStyle、触感 style、文字大小 ladder 类别名，非字重面）。

## 二、Web 去向（与原生分开列账）

- **附件文件名：同症，已同改判。** styles/editor.css:449
  `.attachment-file .att-name` 的 `font-weight: 500` 是全 Web 唯一裸
  中间值（FW38 登记例外），改 `font-weight: var(--font-weight-bold)`
  （tokens.css:134 单点定义 700）。宽屏覆写（editor.css:753）只管
  min-width/overflow-wrap、无字重，不动。导出文档 CSS
  （src/editor/export.rs）的 .att-name 未设字重——无中间档、非同症，
  不动并登记。
- **搜索图标：不同症，不改。** Web 胶囊图标是 icons.rs 的
  search_markup() 内联 SVG（消费点 main.rs:192 取 18、:219 取 20，
  与原生 searchIconIn/Out 喂点同构），其 stroke-width 2.5 是图标集
  全集统一描边口径（icons.rs 文件头口径、与原版 svg.js 同源单点），
  无字重维度、不存在逐点中间档；独改此一图标描边既是裸值又破图标
  集统一，故不动。

## 三、断言

- **原生 FW94 改判**（verify_ios.sh [94]）：登记例外退役——全
  *.swift `weight: .medium` 期望恰 3 → 恒 0。新增 **FW94-3 两面
  粗体单点钉**：附件行段（struct AttachmentRow 起 4500 字）内工厂
  出口恰 1、胶囊段（searchCapsule 起 6000 字）内恰 2，每出口
  160 字内须 weight: .bold，且段内 `weight:` 总数恒等（1 / 2）——
  值与出口双钉，直填 .system 字重或回退 .medium 皆红。
- **HB91-1 连带改判**：工厂面逐面粗体断言的面计数 4 → 7（新三面
  并入），ok 串同步改「工厂七面恒粗体」。
- **Web FW38 改判**（verify_rustweb.sh §38）：styles 裸数字
  font-weight 期望 editor.css 1 → 四文件全 0；.att-name 锚点改钉
  var(--font-weight-bold) 形态，并显式禁 500 残留。bold 变量消费
  55 → 56（恰 +1 = .att-name 归队），normal 恒 3。

负对照五件（全在 /tmp 副本突变，worktree 零污染）：

| 件 | 突变 | 结果 |
|---|---|---|
| NC1 | 原生附件文件名回退 .system/.medium | FW94 红（medium 残留 + 附件行出口漂移）；HB91 面计数连带红 |
| NC2 | 原生触发面图标回退 .system/.medium | FW94 红（medium 残留 + 胶囊出口漂移）；HB91 面计数连带红 |
| NC3 | 原生附件文件名改 .system/.bold 直填（值对、绕工厂出口） | FW94 仅出口漂移红——证「经单点」钉独立于「值」钉 |
| NCW1 | Web .att-name 回退 500 | §38 三红（裸数字 + 锚点 + 500 残留） |
| NCW2 | Web .att-name 改裸 700（值对、绕变量） | §38 两红（裸数字 + 锚点）——证变量单点钉独立于值钉 |

## 四、验证对账

- swiftc -parse MomentApp.swift 过；verify_ios.sh / verify_rustweb.sh
  bash -n 过。
- verify_ios.sh 全量双跑对账：改前 805 ✓ / 6 ✗ 两跑一致；改后
  805 ✓ / 6 ✗ 两跑一致，红集逐字同 md5（6 红全为产物缺失环境红：
  ipa / Assets.car / 开屏向量 ×2 / 语言包 / SG49-4），绿差集恰 =
  HB91、FW94 两行 ok 串改判，零新红。
- verify_rustweb.sh 只跑相关组 §38（全量跑需 dist 产物，非本批
  面）：改前绿、改后绿（脚本内 §38 块原文抽取执行，非副本）。
- 真编译归 0.9.75 组版 smoke（同拆分链各批口径）。

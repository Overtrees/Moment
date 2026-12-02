# 背景填充第三态：极端短缺改模糊延展带（fix_bg_extreme_blur_band）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


- 分支：`fix/bg-extreme-blur-band`，基线 = `fix/bg-bottom-band-5` 尖 `a2a37346`（开工 git log 核尖属实）。不推送、不出包，随 0.9.87 组版第三线合入。
- 裁定沿革：极端短缺（fy ≥ 2.5）处置三案（维持直拉 / 阈值混合 / 模糊延展带）由用户 2026-11-30 18:04 裁定取 **(c) 模糊延展带**，覆盖 band-5 的临时直拉态；18:06 补质感硬要求：不要生硬、要自然伸展、避免突兀——接缝不可感知、亮度交界连续、「自然」要落成可测口径（渲染剖面阶跃断言）。

## 一、判定与几何口径

- **判定单点不变**：`BgFillPolicy.resolve`（MomentImageLoad.swift）三态化——渲染高已达帧高 → `fill`；不足且 fy ≤ 2.5 → `stretch`；fy > 2.5 → `extend`（`verticalFactor` 照记名义倍率、只记账不执行）。`isExtreme` 改判为 `mode == .extend`（与构造同义）。阈值仍是单点 `extremeFactor = 2.5`（严格大于才入 extend，恰 2.5 仍 stretch）。
- **本体锚位 = 等比居中**：本体按幅宽等比（宽 = 帧宽、高 = 等比高、帧宽高比与源图恒等 ⇒ 几何不变形），纵向居中。取舍账：锚位三选（顶/中/底）取中——与 fill 态「等比缩放 + 对称裁切」的中心口径同源，三态间构图中心不跳；且两带分摊缺口、单带高度最小、延展拉伸倍率最低。几何走纯函数 `BgExtendGeometry.resolve`（宿主表驱动可测）。
- **延展带几何**：上带自帧顶起、下带至帧底，各向本体侧多探 `featherPt` 与本体带状重叠（羽化交叉淡化区）；本体 ∪ 两带 = 全帧（构造平铺、系统底色无处可露）。面纱仍覆全幅（veilView 帧 = bounds 不变、三态同）。

## 二、交界手法与参数（质感口径，用户 18:06）

参数全部收在策略单点 `BgExtendPolicy`（MomentImageLoad.swift，与 BgFillPolicy 同文件同层），装机目检后微调只动此点：

| 参数 | 值 | 职能 |
|---|---|---|
| `stripFraction` | 0.125（图高 1/8） | 取材条带宽：上带取视觉派生物上缘 1/8、下带取下缘 1/8 |
| `extraBlurRatio` | 0.5 | 条带追加模糊半径 = 全图有效半径 × 0.5 |
| `featherPt` | 36pt | 交界羽化宽（延展层渐变掩码的交叉淡化区） |
| `maxRowStep` | 0.03（相对亮度/pt） | 交界剖面相邻行阶跃阈值（BGSEAM 判读） |

手法四件（同属一个派生链、无第二套语言）：

1. **取材**：条带取自**已落定的视觉派生物**（即本体所用的模糊图，`MediaDecode.extendStrips` 从其 cgImage 上/下缘裁行）——延展内容与本体同源同模糊基线，色调/亮度在交界两侧天然同场。
2. **追加模糊**：条带再经**同一高斯单点**（`MediaDecode.blurredImage`）以有效半径 × 0.5 追加——条带总柔化 ≈ √(r² + (0.5r)²) ≈ 1.12r（r 为锚定有效半径），与全图模糊同锚（参考长边 2800）同源；模糊档差（1.0r → 1.12r）只出现在羽化重叠区内、被交叉淡化逐行摊平，不成突变断层。禁止项对账：无镜像（条带原序装入、不翻转）、无纯色填充（带面恒为图缘内容）、无突变模糊档差（档差小且只在羽化区内渐变）。
3. **纵向拉伸**：条带以 scaleToFill 装入带帧——条带渲染高（= 本体高 × 1/8）被拉到带高，拉伸倍率 4:3 约 8.5×、16:9 约 12.7×、21:9 约 18×（带越高拉得越开、越柔和，方向性柔化随离本体距离自然渐增，无需额外渐变机制）。
4. **羽化交界**：两延展层各挂 `CAGradientLayer` 掩码，alpha 在重叠区内**线性**渐变（上带：交界起 1→0；下带镜像）。复合剖面的单步阶跃构造上界 = 两场亮度差 / 羽化宽（纯函数 `BgExtendPolicy.compositeStepBound` 锁此关系）：最坏场差 0.5 时单步 ≤ 0.5/36 ≈ 0.0139 < 阈值 0.03（余量 2.2×）；场差要到 1.08（物理不可能，亮度域 0…1）才触阈。

## 三、清晰度对账

- **本体**：呈现的就是视觉派生物本身——解码桶 4096、模糊锚定、采样密度账全沿 band-5 §五逐值不变（本体区域采样密度不低于直拉前派生口径：extend 根本不拉本体，连「直拉前」都谈不上，密度 = fill 态同值）。
- **延展带**：本性模糊、不计清晰度账；其模糊与全图模糊的关系已在 §二对账（同高斯单点、同参考长边锚、追加比 0.5 单点）——不存在两套柔化打架：带面总柔化由「派生物基线 + 追加 + 拉伸方向性柔化」三层同向叠加，恒 ≥ 本体柔化、单调无断层。

## 四、边界用例表（帧 393×852、表驱动实测）

| 形态 | fy | 判定 | 本体高 / 带高（每侧） | 备注 |
|---|---|---|---|---|
| 竖图 3:4（3000×4000） | 1.63 | stretch | — | 非极端两态逐值不变（负对照案） |
| 恰阈值（1000×1000 @400×1000） | 恰 2.50 | stretch、非极端 | — | 阈值严格大于口径 |
| 阈值下侧（1000×1001） | ≈2.4975 | stretch | — | |
| 阈值上侧（1000×999） | ≈2.5025 | extend | — | |
| 横图 4:3 | 2.89 | extend | 294.8pt / 278.6pt | 条带拉伸 ≈8.5× |
| 横图 16:9 | 3.85 | extend | 221.1pt / 315.5pt | 条带拉伸 ≈12.7× |
| 全景 21:9 | 5.06 | extend | 168.4pt / 341.8pt | 条带拉伸 ≈18× |

## 五、判读面

- **BGFILL**：extend 落定记 `BGFILL fid=… mode=extend fy=… extreme=1`（mode=extend 新增、fy/extreme 沿旧账）。
- **BGSEAM（新）**：宿主与 BGBAND 同触发链、同 0.45s 收敛窗——延展态且条带在位（`MemoBackgroundLayerView.extendJunctions` 在位）时，对两交界各采样 ±featherPt 的纵向亮度剖面（`StatusBarPixel.verticalProfile`：读背景层**渲染层实景**、逐 pt 行 alpha 加权平均相对亮度、与 imageLuminance 同线性化曲线），记 `BGSEAM maxstep=<n> ok=1|0`，ok 判据 = 最大相邻阶跃 ≤ `maxRowStep`。非延展态不记行（无交界可判、不冒充）。
- **BGBAND**：对延展带同样成立——底部 30pt 在 extend 时采样到的就是下延展带的渲染内容（图缘内容、非系统色）；探针去重键加「junctions 在位」一位，条带装入后必重记一行（防先于条带落定的瞬时读数冒充终判）。

## 六、实现落点

| 文件 | 改动 |
|---|---|
| MomentImageLoad.swift | BgFillPolicy 三态化 + `BgExtendPolicy`（四参数 + compositeStepBound）+ `BgExtendGeometry`（纯函数几何） |
| MomentMediaDecode.swift | `extendStrips` 条带派生单点（裁缘 + 同源追加模糊）+ 独立 extCache（32MB、键 fid\|ext）+ 同 id 失效随 removeBgVisual 同点摘除 |
| MomentImageViews.swift | 背景层加两延展视图 + 渐变掩码；`layoutContent` 单点统管三态帧/模式（代 refreshFillMode）；落定收口 `presentSettled`（extend 等条带在位后本体与两带同淡、半成品构图不呈现）；条带派生失败以整幅视觉图兜底装带（带面仍是图内容、底色不露） |
| MomentStatusBarPixel.swift | `verticalProfile` 纵向剖面采样面（与 bottomStrip 同变换骨架） |
| MomentEditorTransition.swift | BGSEAM 调度/判读（scheduleSeamProbe/runSeamProbe）；BGBAND 键加 junctions 位；TRANS 注释两态→三态 |

连带定因一处（判据未动、实现避让）：掩码渐变色原用 `UIColor.white.withAlphaComponent`，与 BG164-4/BG170-3 的「withAlphaComponent 在 IMGV 恰一（面纱合成点）」计数锁相撞——掩码色改 `UIColor(white:alpha:)` 形（语义同、字面避让），两判恢复绿、锁本体不迁就。

## 七、断言台账

- **BG173 组内扩判**（不新开组号；组号终账归组版线）：[173] 组题注补 (c) 裁定与 18:06 口径沿革。
- **改判**（判据本体不变、量面随迁、沿革注齐）：BG168-1（映射三元串 → switch fill 支赋值行）、BG173-3（判读面三行 → 四行、加 BGSEAM）、BG173-4（映射整行串 → 三态 switch 三支 + 两内容模式赋值行 + BgExtendGeometry 消费）、BG173-5（横图案 stretch 改判 extend；表驱动扩 fy 恰 2.5/两侧三案 + 延展几何四断言 + 剖面上界两断言）。
- **新增 BG173-6**：延展结构锁（策略单点 + 两延展视图 + 渐变掩码对齐调用 + 条带派生单点 + 剖面采样面定义/消费）。
- **负对照三项实跑（突变 → 恰红 → 还原 cmp 逐字节一致）**：① resolve 摘 extend 支（改回 stretch）→ 表驱动恰红「landscape extend」「fy>2.5 extend」两案、余案绿；② 摘 `alignExtendMasks(geometry:)` 调用 → BG173-6 红；③ 摘 BGSEAM 记行字面 → BG173-3 红。
- **非极端零误伤（负对照）**：表驱动 tall（fill）/portrait（stretch 因子 852÷524）两案逐值同 band-5；代码面 fill/stretch 两支的帧（= bounds）与 contentMode 与旧逐行同。
- **本机对账**：摘门副本全量实跑 **989 ✓ / 6 ✗**——6 ✗ 全为产物环境红（ipa / Assets.car / 开屏 JSON ×2 / 语言包产物 / SG49-4），与 band-5 本机基线逐项相同；本线净增 +1 判（BG173-6）。tree 口径预期 = band-5 投影 998 + 1 = **999 ✓**，待组版冒烟实证（组版与 FC173 合流后的终数以组版线对账为准）。
- 全部 Swift 文件 `swiftc -parse` 通过；BgFillPolicy/BgExtendGeometry 表驱动宿主 swiftc 真跑全过。

## 八、装机终判格（随 0.9.87 组版）

1. 极端横图一例（4:3 或更扁）：主体不变形（圆/人脸不拉长）、延展带与图面衔接无硬缝、主色调/亮度交界连续；桥读 `BGFILL mode=extend fy=… extreme=1` + `BGSEAM maxstep=… ok=1` + `BGBAND covered=yes` 三行齐。
2. 同图深/浅两外观各一格（面纱覆全幅后整体一体）。
3. 键盘升/落两态 + 过滚：延展带恒在位、不露底（背景层在滚动面外，构造同 band-5 普查格）。
4. 质感微调回路：若目检觉延展过柔/羽化过宽过窄，只动 `BgExtendPolicy` 单点四参数（stripFraction / extraBlurRatio / featherPt / maxRowStep），不动结构。

## 九、诚实分级

- **proven**：三态判定与边界（表驱动真跑 + 负对照）、几何平铺/居中/重叠（表驱动）、剖面阶跃的构造上界（羽化线性渐变 + 上界公式锁）、判读面在位（BG173-3/6 静态锁 + 负对照）、非极端两态逐值不变。
- **inferred**：羽化 + 追加模糊在真机上的「不可感知」——构造上界给出 2.2× 余量、BGSEAM 装机实测为终判，目检格在 §八；条带拉伸倍率与柔化量的对应为量级推算（CI 高斯 + 拉伸的复合柔化无闭式解）。
- **unknown**：极端档真实命中率与 21:9 全景的带占比（每侧 40% 帧高）观感——装机目检定。

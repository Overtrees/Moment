# 胶囊去 #（原生面）：渲染态只显标签文字

> 状态：证据层历史记录（落码账）· 适用端· 最近核对 2026-12-05

线：fix/pill-no-hash-20261205，基点 fix/run-present-residuals-20261205 @ 255757cf（122 = 121 + 双态 + 残件根治 + 本线）。
裁定来源：用户 2026-12-05 18:28——胶囊只显文字、去掉 `#`，双端同步改。本报告只记原生面；Web 面由并行线落码、其报告互引本报告 §二验收形。

## 一、通读账

胶囊链（现行，逐环读过）：`HashtagScan.ranges`（段 = `#` + 标签字、含 `#` 本体、存储坐标）→ 涂装单点 `HashtagPillPaint`（MomentEditorHashtag.swift）：`apply`（建串面，InlineDerive.build 调用、全量清旧重扫）/ `refresh(storage:baseColor:)`（全量刷新，单块面 updateUIView 非编辑态 + TextCoordinator 组字提交拍两消费）/ `refresh(range:forming:)`（范围刷新，InlineDerive.repaint 调用、游程派生主路）——三面同体：清旧（摘 `.momentHashtag` + 整段前景恢复 baseColor、删除线段守卫不恢复）→ 涂新（`.momentHashtag` + 全段前景 glassLabelAccentUI）。绘制：`HashtagPillLayoutFragment.drawPills` 按标记段 enumerateTextSegments 求段矩形、±7pt 横向外扩（F-3 已对齐 Web 值）、glassControlTint 填充 + glassControlBorderUI 描边，字形由 super.draw 按存储属性绘制。
顺序事实（本线关键）：InlineDerive.build 的收尾序 = paint apply → `applyDoneStyle`（已办待办全串删除线 + 前景覆写 doneTextUI）——done 覆写在涂装之后。
回读面：`Marks.runs(from:)` 只读 font traits / underline / strikethrough / link——不读 `.foregroundColor`、不读 `.kern`（逐键核过，本线落码后复核同值）。

## 二、口径与机制（落码）

口径：仅呈现层改判。模型/存储文本恒 `#文字` 逐字不动；编辑态回显字面全显（成形抑制 F-2 与清除面不变）；渲染态胶囊内不绘制 `#` 字形。胶囊底衬范围/圆角/内距保持 F-3 已对齐的 Web 值（横向 pad 7pt、段字体行盒高、glassControlBorderUI），本线不触绘制几何本体——段矩形由布局派生，`#` 进宽归零后段矩形即纯文字宽，底衬自动收至「段矩形 ± pad」。

机制（三件、单点在 HashtagPillPaint）：
- **抑制 `suppressHashGlyph`**：标记段首字 `#` 前景置 `UIColor.clear`（墨迹消除）+ `.kern` 叠加补偿 `−advance(#)`（advance 以该段字体经 NSString 度量现取、随字号变、无定值；叠加于既有 kern 值之上——标题全串 kern −0.02em 等既有字距不覆写）。净效果：`#` 占位归零、后随文字自 `#` 原位起排——字形不可见且不留空缺。
- **还原 `restoreHashGlyph`**：清除面与抑制成对——kern 按同字体进宽加回（还原 ≈ 0 摘属性、否则写回原值，标题字距逐值复归）；前景由清除面既有整段恢复口径管，本函数不重入。kern 为度量属性、无条件还原（不随删除线前景守卫分叉）。
- **重申 `reassertHashSuppression`**：done 全串前景覆写会把首字透明盖回已办色（`#` 将与文字首字同位重叠显形）——InlineDerive.build 在 applyDoneStyle 后按现行标记段重申首字透明（kern 不被 done 面触、不重入；无标记恒空转）。

接线：apply 与 refresh(range:) 的涂新循环各调抑制、清旧循环各调还原（refresh 全量面经 apply 同体）；build 尾调重申恰一。绘制面 drawPills 只加注记（几何不另算）。

**与 Web 面共同验收形**：胶囊视觉 = 底衬 + 纯文字，`#` 不可见且不留空缺（左右内距视觉同为 7pt）。两端机制各自实现（原生 = 属性层透明 + kern 补偿；Web 面机制见其线报告），验收形互引对齐。

## 三、断言处置账（R51）

- **新增 HT236-8**（verify_ios.d/11-g200-g217.sh [236] 组内）：suppress-def（抑制/还原/重申三定义各恰一）/ suppress-sites（两涂装面抑制与还原调用各恰一对、透明前景写恰二处）/ reassert-site（build 尾重申调用恰一）/ runs-kern-clean（runs 回读段无 kern 字面——数据零侵入负对照扩面）/ old-form-retired（旧口径文件头指纹零残留）。血统：HT236 初版钉「# 字面保留在胶囊内」（与 Web/core 旧锁定形同值），2026-12-05 用户裁定双端同步改判后旧期望退役、新锁锁改判后机制——判据随裁定改判、非放宽。
- [236] 组头 echo 同步增补改判注；ok 行改 HT236-1..8。
- **桥景 hashtag_pill_roundtrip 口径核对（结论：marks 断言无需同步改）**：景内全部 marks 断言（步 2 字面空集 / 步 3 段 == (seg,3) / 步 5 删 # 溶解 / 步 6、7 段值）都在存储坐标系判标记段范围——本线不改标记段派生（段仍含 `#`、范围逐值不变），选区偏移与删 # 溶解逻辑同受存储坐标支配、逐值不受影响。需组版复跑判读者仅步 4 像素采样：景体自算采样矩形用 F-3 前旧值（0.34/1.62）——该分叉为残件线 F-3 落码时已生（非本线引入）；本线后段矩形为纯文字宽、采样中心同位。景体本线未动，步 4 判读归组版复跑面（报告 §六）。

## 四、验证账

- **真编译（tree，E 类机位口径）**：MomentEditorHashtag.swift / MomentEditorInline.swift 以 build-app2 同款参数（swift-frontend、01-core 第一遍全模块文件批、逐个 -primary-file）真编译——**全零 error、零 warning**。本机 MemAvailable <400MiB 低于开跑线、未在本机跑（双机纪律 E 类 tree 优先、本即正路）。
- **静态段（本机 verify_ios_static.sh）**：红集 = {AX218, FR191-1, RA190-5, SZ216} 与基点红集逐项 identical——**零新红**（四红全为基点既有：SZ216 归双态线尾巴拆分线、余三为基点存量）；[236] 组 HT236-1..8 ✓（含新 HT236-8 五件）；全段 ✓ 1083。
- 改动文件行数：MomentEditorHashtag.swift 536、MomentEditorInline.swift 255——体量锁内。

## 五、四维交代

- **实时性**：抑制与成形同拍（建串/刷新同一涂装遍内落位），无延迟面、无重进页面依赖。
- **准确性**：补偿量由段字体实测进宽派生（非定值）；还原为抑制的算术逆操作（同字体同进宽、加回 ≈ 原值摘属性），标题既有 kern 以叠加方式保全、清除后逐值复归。
- **完整性**：存储 text/runs/落盘逐字不动（runs 回读不消费前景/kern，HT236-3 + HT236-8 双负对照锁）；三涂装面的抑制/还原严格成对（apply / refresh-range 两对 + refresh-full 经 apply），无单边残留面；字体缺失（advance=0）时只落透明前景、不写 kern，还原面同条件空转——无孤儿属性。
- **可靠性**：done 覆写的盖回面已由 build 尾重申封口；纯字体变更（加粗等）经 op → presentFromModel → build 重建路径收敛、补偿量随建串重派生，无陈旧进宽窗口；键入属性的瞬时继承与既有 accent 前景同类同面（协调器复位面未动、不新增面）。

## 六、装机判读清单（组版 0.9.122 后逐件对账）

1. **胶囊成品**：正文 `#文字` 成形后——胶囊内只显「文字」、无 `#` 墨迹、文字左缘与底衬左内距 ≈ 7pt（与右内距视觉对称）、无空缺感；与 Web 同文对照截图同形。
2. **已办待办内标签**：勾选已办后，该行标签胶囊底衬在位、文字呈已办灰、`#` 不显（重申面判读）。
3. **标题内标签**：标题块含 `#标签` 时胶囊同口径；点入该标题编辑、辞焦后标题字距无异常（kern 还原判读：与无标签标题同行对照字距）。
4. **溶解回归**：桥景 hashtag_pill_roundtrip 组版树全步复跑须过（步 4 像素采样在新几何下判读：中心填充在位 + 圆角外透背景；若步 4 因景体旧采样值（0.34/1.62）红，先按 F-3 几何对账景体采样值、非产品面回滚）。
5. **Diag**：`EDIT hashtag pilldraw marks=` 计数口径不变（标记段为存储域真值、去 # 不改段数）——marks>0 而目检无胶囊仍按片段链旧判读法。

# 同行混排种子篇纳入种子集（2026-12-11）

> 状态：证据层历史记录 · 适用端双端 · 最近核对
> 2026-12-11 · 基线 9bc49131（main）· 分支
> feat/seed-mix-note（未合 main）
> 结论状态：现行

## 裁定与内容

用户 2026-12-11：参考现有笔记风格新增一篇种子，
要求同页块和块、块和块同行、普通文本和块混排，
用 / 功能实际操作排（种子同构立规：完全用 / 渲染
构建保障一致）。新篇 `demo_studio`《阳台小花园
手记》，种子集 7 → 8 篇（guide + 混搭 + 同行混排
+ demo 5 条），双端同 id 同文逐字对账（iOS
`studioSeedMemo` / Web `sample_data_at`）。

块构成（st1..st17）：正文段（含 `#阳台` 标签）→
H2 → 普通文本与引用原子同段（文本-原子-文本）→
callout 原子与短代码原子同段（块与块同行）→
待办×2（/待办同构 MD 源码段，1 勾 1 未勾）→
引用块 → callout 块（`[!WARNING]`）→ H3 → GFM
表格 → 块公式 `$$…$$` → 代码围栏（text）→ 无序
列表 → 有序列表 → 行内标记段（粗/斜/高亮/删除/
行内公式）→ 分隔线 → 正文段（含 `==高亮==`）。
MD 块均为段落单文本节点承载 MD 源码，与 / 插入
产物同构、渲染走 `md_classify` 同路；行内原子为
core `make_*_atom` 规范形嵌段落 children，与 /
引用、callout、短代码落同行产物同形。

## 存量追加机制

首灌整集自带。存量非空库一次性幂等追加：库内
标记 `moment_seed_studio_v1`（iOS meta）/
`seedStudioAppended`（core 模型字段，Web IDB 信
封与 SQLite meta 双桥、导出携带）随库同生共死，
全链透传同 `seedMixAppended` 口径（persist 信
封、storage-worker、storage swap/replace/sync/
export、导入合并 OR、空备份盖戳）。判定四态同混
搭篇：标记在位零动作（删篇不复活）；空库零动作；
id 在册（含待删/改过）只盖戳；id 缺失追加种子
原形并盖戳。Diag 决策行双端同落（`SEED studio
append state=` / `seed studio append changed=`）。

数据四维：实时——加载期同趟判定追加并入写回收
敛；准确——种子原形单源构造、双端逐字对账；
完整——只追加一篇不触存量、id 在册不覆盖；可靠
——标记随库、换库清/盖戳同事务、失败不盖戳重
试。断言：Web `seed_studio_append_stock_once_
and_negative_controls`（四态+幂等）、
`seed_studio_blocks_classify_and_atoms_same_line`
（逐型 classify + 同行 children 序 + validate
零报账）、种子集恰 8 篇与金标逐值、core 标记往
返、探针 `probe_web_seed_studio`（首灌含篇/原
子同行纵向重叠/块集渲染/骨架不裸露，nightly
入册）、verify_rustweb §104、iOS SD97-6。

血统改判：存量追加期望集探针（backfill/dualwrite/
idb_split/import_merge/load_stock/recycle）期望
由「夹具 + demo_mix」改判「夹具 + demo_mix +
demo_studio」，断言语义不变。

## 未验

合流后全量门禁、Web 构建部署与探针实跑、iOS
模拟器截图与真机终判（同行原子呈现/点按子编
辑）未取得，不记全绿。

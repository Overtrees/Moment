# iOS 首行引用混排根治（2026-12-13）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/ios-first-line-quote`，基线 main `6d3276d6`，不合 main。卡块冻结未碰。

## 症状与定因（用户真机 1.1.6）

新建笔记以引用开头同行混排只能引用单行；偶发可在原始骨架下继续输入文本但渲染仍引用样式；骨架下输入 `/` 弹菜单后整个页面卡死。

iOS 缺 Web 已落的骨架升格（`promote_skeleton_atom`，fix_first_line_mix_20261212）：空段斜杠引用落 MD 骨架源码段（`> 引用文字`，无原子节点），骨架内打字被骨架吸收（渲染恒引用样式）；再斜杠时 `shouldInsertInlineAtom` 只判 token 外有他文，`applyInlineAtomSlash` 把新原子直接插进骨架源码 runs——段分类/面宽量测在骨架形上翻转，菜单后卡死、同行混排不成立。文本开头段无骨架故有效，与真机分叉一致。

## 根治（与 Web 同机制单源口径）

1. **骨架升格**（`MomentAtomKind.swift promoteSkeletonAtom`）：骨架段无选区斜杠插入时先升格为对应原子（引用/callout/标题1-3/待办保勾选/列表/单行代码/分隔线，`stripMdContent` 全树走查取正文逐字保真，短引用原始形同升格）作同行伙伴，再插新原子；令牌段首新原子居前、其余居后；落点新原子后。Diag `EDIT atom skeleton-promote`。
2. **无原子形骨架否决**（`shouldInsertInlineAtom`）：表格/多行代码/4..6 级标题回 forge 换项，不把原子插进骨架源码。
3. 静态锁 FIRST-1（升格函数+Diag+调用点三面在场）。

## 验证

- 真序列场景 `first-line-quote`（workflow audit 入册）：全块型矩阵 10 型（引用/callout/标题1-3/待办/无序/有序/代码/分隔线，用户扩围块开头都混不了）逐型空段 `/` 落骨架→骨架内打字甲→`/` 开菜单（步骤续行即不卡死）→异型同行→断言双原子型别对应→续打乙、截图。
- Actions 严格 27.2 run 49052791284 success，矩阵 10/10 PASS（quote/callout/heading1-3/todo/bulletList/numberList/codeBlock/divider 双原子并存、菜单开启不卡死、续打乙落原子后），量测 `audit-md-first-line-quote.txt` 60 行。
- verify_ios_static STATIC ALL PASS（含 FIRST-1）。
- 未验：真机终判归用户（新建引用开头混排、菜单不卡死）。

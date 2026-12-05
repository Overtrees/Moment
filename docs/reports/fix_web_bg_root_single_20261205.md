# Web 编辑页背景根单源根治（fix_web_bg_root_single_20261205）

> 状态：证据层历史记录（本线收口时点快照）；现行口径以各主题现行文档为准。

基点：生产分支 feat/web-splash-rust-page @ 7b099e5e（生产戳 e821261e32）；分支 fix/web-bg-root-single-20261205。本线只落码 + 断言 + 本报告，部署归主线组小批（tree 验证在部署批跑）。

## 一、定因（终判 proven，本线不重查）

- 用户实报：Web 编辑页滚到底后继续上拉（底部过滚 / rubber-band）时，正文背景下缘出现一条随内容上移、与正文同色、松手消失的带；顶部过滚、首页、设置子页均无，唯编辑页有。
- SCROLLTRACE 埋点已部署（戳 e821261e32）后用户真机 Diag 实证（2026-12-05 15:54 导出）：编辑页底部过滚 32 个 `ov=1` 采样中 `det/doc/ih/vvh` 全恒定（735/735/695/695）、仅 `sy/vvot` 动；同段 ROOTSET/POST 行五路颜色（html/body 内联、--mn-root-bg、#editor-root 底）同值 #DAE3F0；`erb=735` 恰抵文档底（det=doc=735）。
- 结论 = **H-A2 同值绘制界面**：应用侧几何与颜色均无责；唯编辑页把整屏可见背景托给 `#editor-root` 元素层、其底边恰在文档底边，过滚时该边被拉进视口，与浏览器以根背景色对文档外区域的画布填充之间形成一条同值界面线。异值填充（H-A1）已被同色证据排除。

## 二、通读账（编辑页背景全部写入面）

| 写入面 | 位置 | 现行行为 |
|---|---|---|
| 根色派生（唯一计算者） | main.rs App effect（约 2070–2160） | 页面状态纯函数：编辑页在场（page 空 ∧ selected 有值）时 = `editor::effective_bg(该篇 bg_color)`，其余页 = None 回落根页面色；经 `apply_root_bg` 落地 |
| 根色落地单点 | main.rs `apply_root_bg`（约 402–476） | html/body 内联 backgroundColor 直写 + `--mn-root-bg`/`--mn-root-rgb` 同值镜像 + background-image:none 压图像层 + theme-color 同拍分发 |
| 先行写入（仅提前时点、同值） | sheets.rs `set_bg`、bridge_wire.rs、main.rs open 路径（约 2747） | 发起任务内直写同一 effective_bg，派生随后同值重申 |
| **#editor-root 自有底（本线退役面）** | editor.rs 根节点 rsx（原 676–693） | 内联 `background:{effective_bg}`，与根同值；2026-11-23 白带定案的留置形态，前提「同值即非第二来源」 |
| `.detail` | styles/editor.css:1234 | `min-height:100vh`、无背景声明（§74 既有锁） |
| `.editor-stage` | styles/base.css:902 | 仅 position/z-index，无背景 |
| 备忘背景图 | — | Web 编辑页无 bgImage 呈现面（`bg_image` 仅 recycle.rs 附件核算消费）；自定义背景只有 bg_color 一路 |
| 导出面 | editor/export.rs、layers.rs、list.rs | 各自以 effective_bg 显式写导出壳 background-color，不读 #editor-root 计算色，零波及 |

要点：根派生在编辑页在场的**全部时刻**（含离页窗口——窗口内页面状态未提交、selected 保留至卸载帧，派生恒给编辑色）都承载同一 effective_bg；#editor-root 自有底自始至终是同值冗余层，其唯一独有产物就是文档底处的那条元素底边。

## 三、改动面

1. **editor.rs**：#editor-root 内联 style 撤 `background:{effective_bg}` 段，只留进/出场动画（`style: "{page_anim}"`）；根节点注整段改写为单源口径 + 沿革（含与 2026-11-23 closing 改 transparent 旧案的分界：旧案失败于状态已提交、根已翻列表色；现行提交点后移使窗口内根恒为编辑色）。
2. **main.rs**：根色派生注续记本终判与撤层决定（派生本体与提交点语义一字未动）。
3. **styles/editor.css**：.detail 整页高注续记单源化（规则本体未动）。
4. **scripts/verify_rustweb.sh §74 续锁 ④⑤⑥**（R51）：④ #editor-root 旧自有背景形态 `"background:{}"` 须缺席（负对照）；⑤ 根派生单点在位（`apply_root_bg(target.as_deref())` + `editor::effective_bg(&bgc)`）；⑥ #editor-root 节点本体在位。
5. **tests/probe_editor_bg_seam.mjs 判读同步**：②「三面同色」改判「html/body 同值 + #editor-root computed 背景透明」；覆盖类断言措辞改「编辑器盒」（几何不变量不变）；头注补终判与新口径。det/doc 恒定要求不变。
6. **tests/probe_page_transitions.mjs 注释同步**：离页「自有底恒为基线」断言在新形态下基线即透明、仍逐帧成立（透明恒等）；出场衬底色的承载改记根色恒编辑值断言。断言本体未动。
7. **TESTING.md**：背景探针行与过渡探针行登记同步新口径。

本机自查：§74 python 段对改后树单跑 PASS（含负对照形态学自检）；probe 与 verify 脚本语法检查过。构建与 tree 全量验证按派单归部署批（本机内存不足未硬跑）。

## 四、稳态等价论证

- **默认色**：编辑页根派生 = effective_bg(None) = #DAE3F0（浅）/ #000000（深）；旧元素层同值。撤层后文档内由根背景透下呈现，逐值相同。
- **自定义色**：根派生 = effective_bg(Some(c))（深色经 darken_hex 压暗）；set_bg 在发起任务内先行直写根同点，时点不晚于旧元素层重渲染。逐值相同。
- **离页窗口**：状态未提交 → 根恒编辑色；slideOut 让出的区域衬底 = 根色 = 旧自有底同值；提交帧实例卸载与根色翻转同帧（白带定案时序前提未动）。
- **玻璃面**（标题坞/fab 的 backdrop-filter）：采样对象由元素层平色改为根平色，同值同结果。
- **首页/设置/图片页**：编辑器不在场或槽位 stage-hidden，根派生与旧版逐行未动，零波及。
- **导出**：见通读账，独立壳显式写色，零波及。

## 五、装机判读法（部署后真机终判）

1. **过滚无带**：问题篇滚到底继续上拉过滚，正文下缘不再出现随内容上移的带（同色带消失为本修复的终判据）。
2. **稳态不变**：默认色篇与自定义背景色篇各开一篇，整屏底色与修复前目检一致；进出编辑页（返回列表）过渡无闪色、白带不复现。
3. **SCROLLTRACE 复核**：过滚后导出 Diag，pg=edit 段 ov=1 行 det/doc/ih/vvh 仍全恒定（应用侧无责口径保持）；ROOTSET 行 html/body/var 仍同值。
4. **回归面**：probe_editor_bg_seam（新判读）+ probe_page_transitions 在部署批 box 复跑全绿。

# 无痕横幅编辑页特有透明叠字定因与修复（2026-12-07）

> 状态：证据层历史记录（修复账）· 适用端 Web · 最近核对 2026-12-07
> 结论状态：现行

## 用户证据与方向裁定

真机实报：无痕横幅其他页同一样式无异常，唯独编辑页背景
透明与正文叠字。此前「玻璃底太透、改全实底」方向已被用户
否定并撤下（d9dc048），本线按编辑页特有面定因，不改全局
令牌不透明度。

## 定因：层叠上下文困局（探针复现后落码）

横幅两支原渲染在 `.page-current` 内、页面分支之前
（main.rs rsx 序）。`.page-current` 与 `.editor-stage`
同为 `position:relative; z-index:1`（base.css:896-897），
各自构成层叠上下文；编辑器槽位是 `.page-current` 的后继
兄弟，DOM 在后、同 z 下整层绘制在其上。横幅
`position:fixed; z-index:3900` 只在 `.page-current` 上下
文内部居上，跨上下文无效——编辑页正文遂整层盖在横幅之
上，横幅呈透明叠字。其他页内容与横幅同在
`.page-current` 内，3900 正常居上，故唯独编辑页异常，
与用户证据逐字吻合。

对照实测（生产同构挂载注入 `.page-current` 首子、本地
dist，393×852）：

| 量测 | 列表页 | 编辑页 |
|---|---|---|
| computed background | rgba(255,255,255,0.97) | 同左 |
| backdrop-filter | blur(28px) saturate(1.8) | 同左 |
| z-index / position | 3900 / fixed | 同左 |
| elementFromPoint(横幅中心) | 横幅本体 | `detail`（编辑器内容） |
| elementsFromPoint 序 | 横幅 > list-item > … | detail > page-anim-none > editor-stage > **横幅** |
| 祖先链 | 横幅 → .page-current(relative,z1) | 同左 |
| 横幅实例数 | 1 | 1 |

候选面逐一证伪：祖先 transform/filter/will-change/
isolation/contain 全 none/auto（fixed 参照与 backdrop
未失效）；编辑页无 CSS 覆写 `--glass-overlay-bg`/
background（computed 两页逐值同）；无克隆双实例（恒 1）；
非滚动容器内层级问题（横幅不在编辑器滚动流内，是兄弟
上下文整层竞合）。

旧探针漏检原因：probe_ephemeral_banner 合成挂载把横幅
append 到 `document.body`（根层），且只断言 computed
alpha/z，未断言绘制序——生产挂点与量法双盲。

## 修复：横幅迁 App 根层

横幅两支 rsx 自 `.page-current` 内移至 App 根层、编辑器
槽位之后（与 toast/错误徽章同为应用级常驻浮层）。不改
样式令牌、不改层级数值（3900<5000<6000<9999 不变）、
不波及其他页；开屏层 z 5900 仍盖其上，开屏期不显形。
在场量测观察器以 class 全文档查询，挂点迁移无感，避让
机制不变。DESIGN §六挂点口径同步替换。

## 断言（机制锁 + 负对照）

- probe_ephemeral_banner 合成挂载改生产同构（根层、槽位
  后），新增 ⑥：编辑页 elementFromPoint 中心命中横幅
  本体、祖先链无 `.page-current`。修复后 ALL PASS
  （含既有 alpha/阴影/避让/双横幅/自愈/撤场/Diag 全组）。
- verify_rustweb 新增 §87 结构锁：横幅两支 rsx 必须在
  编辑器槽位之后，且 `.page-current`/`.editor-stage`
  relative+z1 前提在位（前提变则锁要求复审）；回潮模拟
  （横幅挪回槽位前）判定恰红。
- probe_gap_below ALL PASS（below-mid 无新增红）；
  verify_rustweb ALL PASS、verify_docs 全绿。
- Diag 不新增记行：挂点迁移无新决策点，既有 BANNER L1
  决策行（在场/避让/repair）不变。

## 环境注记

本机 clang 缺失（apt 锁占用），`MOMENT_SQLITE=1` 构建在
storage-worker 步退出；探针 dist 的 storage-worker 资产
取自 f463ca52d2 归档（该资产本线未改），主 wasm 为本线
构建。合入部署构建须在 clang 在位环境全量重建复验。
真机编辑页横幅观感归用户装机判读。

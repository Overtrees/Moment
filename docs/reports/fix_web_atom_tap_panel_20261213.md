# Web 原子点面直开面板（2026-12-13）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

状态：已修复 · 待合入；真机终判未报。基线 main 6d3276d6，分支 fix/web-atom-tap-panel。

## 定因

- 已有样式块点击选中文本：旧协议首点整选、再点开子编辑（apply.js atomClickSelected），用户单击只见整选高亮。改判单击直开对应面板（统一 iOS 口径），mousedown 原生整选（user-select:all）在开面板后清掉，面板后不留选中文本。无文型（divider/image/gallery）无面板，保留整选供退格整删。
- 点错相邻（Web 排查）：命中本认 e.target.closest DOM 身份，不串；但整选反查 selectedAtom 以源码坐标相等判面，同文/空文相邻原子坐标可重合串面，且 atomClickKey 无 id 时以 textContent 兜底、同文三原子同键。整替为边界点身份判据（compareBoundaryPoints 与 selectNode 两端逐点相等），atomClickSelected 机制整删零残留。

## 验证（本机 dist Chromium 真点击，非生产域）

- probe_atom_selected ALL PASS：同文三原子（代码块/Callout/引用，内文皆 The）逐面中心+左缘真点击 6/6 直开对应面板（标题认型）；键盘整选打字/粘贴/组字/退格语义不回归；second-slash 不残留；零 pageerror。
- probe_seed_atom_tap ALL PASS：quote/callout/code 单击直开且正文选区为空。
- 未验：生产域部署后 e2e、真机终判（Safari 触摸）归用户；旧探针 probe_inline_atom_web/probe_mix_matrix 的首点整选口径待合流时同步改判。

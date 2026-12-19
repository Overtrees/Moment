# Web 毛玻璃分档恢复（线 Q，2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

用户实报：卡面/按钮/胶囊/浮层几乎实心、看不出毛玻璃，记得之前按控件场景分过档；追问是否判定链失效落最兜底档；回忆安卓优先透明折射、iOS 优先毛玻璃、兜底实色。

## 历史账
- 原版 parity 分档 alpha：content .74/.86、control .90/.96、overlay .84/.94（透出 26/10/16 浅）。
- 2026-11-28 初改判分档透出 50/40/45（alpha .5/.6/.55）；同日再改判三档统一透出 16%（alpha .84 全档）——分档被压平至今，即「几乎实心」主因。
- 2026-12-11 内容面等价实色化：流内卡面背板恒均匀根色，blur 恒等故以相对色公式等价合成、filter none（像素等价、保帧率）；控件/浮层真玻璃不动。

## 判定链核查（computed 实证，本机 WebKit）
- @supports backdrop-filter 标准/前缀均 true，半透段生效，未落 @supports-not 近实色兜底（.94–.98）；prefers-reduced-transparency 为 false 时不进 .96–.99 段（用户设备若开「降低透明度」则会落该段，属系统设置面）。
- 变量顺序 tokens→base，级联正确；主题靠 prefers-color-scheme，无类名判定。
- 真断点一处：五控件面只挂玻璃底色漏挂 backdrop-filter（expand-btn、glass-tag、代码语言 chip×2、slash-recent-pill、backup-btn.secondary），computed bf=none——半透无模糊。已补齐。
- 卡面 computed filter=none 系等价实色化设计（背板均匀根色），非失效；其面色随新 alpha 公式同步。

## 平台记忆对账
- 无安卓/iOS 平台判定代码（无 UA 分流）：Web 全平台同走 backdrop-filter 毛玻璃分档；不支持或降低透明度→近实色兜底。折射（Liquid Glass）是 iOS 原生端系统玻璃，非安卓 Web；iOS Safari 同为毛玻璃档。用户记忆「兜底实色」对，「安卓折射/iOS 毛玻璃」平台归属记反/混端。

## 分档表（alpha，blur 不变 24/12/28）
| 档 | 浅 | 深 | 透出浅/深 |
|---|---|---|---|
| content 卡面 | .62 | .68 | 38%/32% |
| control 按钮胶囊 | .72 | .76 | 28%/24% |
| overlay 浮层 | .80 | .84 | 20%/16% |
介于初分档与统一16%之间保可读；live 面随 content；实色化公式同步（浅158.1+.38sat、深21.76/24.48+.32sat）；救援外壳 overlay 复刻同步；verify §24/§13 改判锁新值。
截图 ~/workspace/your_files/web-glass-tiers/glass-{photo,plain}-{light,dark}.png（真实 CSS 夹具 WebKit，computed alpha 逐档命中）。
未闭：合流重部署+生产域/真机 Safari 终判；整档 verify 仅 dist 缺失类红（worktree 无构建）。

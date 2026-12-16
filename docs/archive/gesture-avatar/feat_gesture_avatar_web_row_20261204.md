# 手势页补头像条（Web 面，2026-12-04）

> 状态：证据层记录——本文形成于落码时点；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。

裁定（2026-12-04）：Web 手势页补上头像条——此前原生手势页有头像条、Web 恒缺（6 条）且全仓零消费 `gestures.avatar_*` 两键；文案合并线已把双处合并文案落进双端单源语言包（`feat/gesture-avatar-merge-web-20261204`），用户续裁 Web 补条。本线基点即该合并线尖 `d7f4a461`，归 Web 下一合流批（批五在途、不插队）。DOCS 索引随合流批入册。

## 一、普查账（落码前）

- **消费面**：Web 手势页 `rust/apps/web/src/settings.rs` GesturesView 行表 6 行（swipe / multiselect / longpress / slash / columns / search），渲染走 `i18n::t(name_key/desc_key)` 逐行求值——语言观察为组件渲染期求值口径，新增行同式接入即随语言切换重渲染，无第二套机制。
- **文案**：`gestures.avatar_name`/`gestures.avatar_desc` 五包齐在，desc 为双处合并值（首页头像 + 编辑页标题头像、长按约半秒进编辑态 → 点按换图/恢复默认），本线只消费、值一字不动。
- **序位**：原生 GesturesView 头像条在长按条之后、斜杠条之前（AV139-5 锁 longpress < avatar < slash）；Web 同位插入。
- **图标**：Web 图标集（`src/icons.rs` paths 表）无头像名；原生用 SF Symbol `person.crop.circle`。按图标集单源规矩在 paths 表手势段新增 `avatar`（人像居圆：外圆与 `press` 同式 r9 弧 + 头圆 + 肩弧，同描边口径），不散落内联 SVG。
- **既有断言面**：行数锁在探针 `tests/probe_gestures.mjs` ③（`.gesture-row` 计数 === 6 + 名称清单）；verify_rustweb 无手势页行表专节，本线新立 §72 守门。

## 二、落码

| 文件 | 改动 |
|---|---|
| `rust/apps/web/src/settings.rs` | GesturesView 行表 6 → 7：`("avatar", "gestures.avatar_name", "gestures.avatar_desc")` 插于 press（longpress）之后、keyboard（slash）之前；页头沿革注补一行；行表类型 `[..; 6]` → `[..; 7]` |
| `rust/apps/web/src/icons.rs` | paths 表手势段新增 `"avatar"` 人像居圆 path；段注释与文件头图标清单同步补登 |
| `tests/probe_gestures.mjs` | ③ 行数改判 7、名称清单加「长按换头像」（长按拖拽之后）；新增 DOM 实序断言（长按拖拽 < 长按换头像 < 斜杠命令）与合并口径原文断言（「首页头像与编辑页标题头像」在场）；头部沿革注同步 |
| `scripts/verify_rustweb.sh` | 新立 §72 机制锁（见断言账） |
| 语言包五包 | **零改动**（合并值已在基点内） |

## 三、断言账（本线定向，全量归合流批）

- **§72 机制锁**（verify_rustweb 新增节）：① GesturesView 行表恰 7 行且 avatar 两键各消费恰一处；② 源码序位 longpress < avatar < slash；③ icons.rs `avatar` 名在位；④ 五语两键齐且 desc 含双处指称（首页/首頁/home/ホーム/홈 + 编辑页/編輯頁/editor/編集/편집）；⑤ 探针行数改判 7 与头像行断言在位。本机单跑 §72 本体 **PASS**；负对照：以基点旧树（6 行、无 avatar 消费、无图标）同口径复算恰红（行数 6 / avatar 位 −1 / 图标缺失），锁咬合成立。
- **编译检**：`cargo check -p moment-web` 通过（Finished；警告为既存面，与本线改动无关）。
- **脚本语法**：`bash -n scripts/verify_rustweb.sh` 通过。
- **探针**：`probe_gestures.mjs` 改判毕；其实跑归合流批 run_all（tree 浏览器面），本线未在本机起浏览器（本机无头 Chromium 不可用为既定口径）。
- **REGISTRY_CHECKLIST 逐项核**：手势页册（#9）登记面发生变更——Web 手势页条目 6 → 7、Web 新增消费 avatar 两键、序位新增 avatar 位、守门新增 Web §72；checklist 本体在 govern 分支（`govern/assertion-registry-frontload-20261204`），本线不越界改其文件，**合流时须同步更新 #9 登记面描述（补「Web 7 条、§72 守门」）**，在此点名交接。余册不涉及：语言包册（值不动、无新键）✓、§8 预算（两行数据 + 一图标 path，增量极小、合流批 §8 实测兜底）✓、§54 诊断覆盖（无新模块/决策点；手势页进入记行 `gestures enter slideIn` 既有不变）✓。

## 四、四维交代

- 实时性：新行与既有行同走 `i18n::t` 渲染期求值，语言切换即时收敛，无缓存第二源。
- 准确性：呈现文案即语言包合并真值（双处口径），序位与原生逐位同序，非近似对齐。
- 完整性：五语呈现由 §72 逐包锁双处指称；旧 6 行口径在探针/注释/锁三面同步改判，无残留旧值（探针头部注、settings 页头注均已更新）。
- 可靠性：§72 带负对照成立、锁机制（行数+消费恰一+序位）非锁文本；探针 DOM 实序断言兜底运行时呈现，合流批 run_all 复跑。

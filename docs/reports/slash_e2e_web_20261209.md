# 斜杠非卡片 20 项全链验证（任务19 Web路，2026-12-09）

> 状态：证据层历史记录 · 适用端 Web · 最近核对 2026-12-09 · 基线 main b5220a01 · 分支 fix/slash-e2e-web（已合入）
> 结论状态：历史证据

## 覆盖

core `slash_spec` group0 全 20 项（heading1/2/3、paragraph、quote、
todo、divider、bold、italic、highlight、hashtag、codeBlock、
bulletList、numberList、callout、link、code、strikethrough、
formula、mathBlock；卡片/媒体 group1 冻结不在本线）。

新探针 `tests/probe_slash_e2e.mjs`（l1_manifest nightly、L1、
live=true、ios_slice=slash）真按键两轮：空段打 `/` 选插入
（插入态/种子选区/标签即时蓝/编辑框缩至文本宽、待办整宽）→
单行输入 → 回车（列表续项+空项提交、围栏/公式续行+空行
提交、余整块提交）→ 渲染样式 → 点击渲染进编辑（焦点/源码）
→ 追加单行 → 提交渲染 → 再点进编辑 → 多行（续项/围栏续行/
Shift+Enter 软换行；标题单行、分割线无编辑态 N/A）→ 完成
渲染。待办圆框勾选 done 翻转与还原、行内选区无菜单栏
（`.md-apply-bar` 零在场）同锁。断言锁行为（DOM 态/焦点/
选区/样式值），不锁代码文本。

实测（本机 WebKit、本地 dist wasm 90d7854d3a）：20/20 项
全链 PASS，206 断言，161s（verify_live probe-timeout
240s 内），零 pageerror。标题三项点击进编辑在本环境
（桌面鼠标）PASS；任务18 标题进编辑态缺陷（真机触摸面）
未在本环境复现，探针保留 KNOWN-DEFECT(task18) 登记路：
点击进编辑失败时记 KNOWN 不判红、跳过该项后续轮，修复后
自动走满硬断言。

## 缺陷与根治：软换行后重涂光标错位致文本重排

复现：段落以 `#标签` 结尾 → 点击进编辑 → End →
Shift+Enter 软换行 → 输入 `丙文hashtag`，落字为
`丙文ashtagh`（首字被后续输入挤到行尾）。逐字探针实证：
首字上屏后派生重涂（`__mnPaint`）把光标复位到首字之前，
后续字符插到首字前。Diag 面：`inline paint applied` 同拍
发生，DOM 由 `<span class=mn-tag-text>#…<br><br></span>`
重构为 span 闭合 + `<br>丙`，光标锚点落丙之前。

定因：桥内两套偏移坐标并存。`rangeOffsets` 以
`Range.toString().length` 计长（不计 `<br>`）、`selectRange`
只走文本节点，为自洽的「文本坐标」一对；但消费方跨界：
`__mnPaint` 捕获光标后经 `__mnFocus`/`rangePoint`
（源码坐标，`<br>` 计 1）复位，软换行后光标少算一位；
`__mnInlineCaret` 回 Rust 后同经 `__mnFocus` 复位、
`__mnStrip.pos` 本就是源码坐标，三处同病。`caretInfo`
此前已因同机制迁移源码坐标（fix_md_p0_fence_hr），
`rangeOffsets`/`selectRange` 是残留的第二套。

根治（机制整替，不在消费方逐处加 `<br>` 修正）：
`rangeOffsets` 改走 `posFromNode`（起/终两端源码坐标）、
`selectRange` 改走 `rangePoint` 双端点，全桥偏移坐标
单源。负对照：修复前 hashtag 多行步两次复现 FAIL
（`丙文ashtagh`），修复后全链 PASS；静态门
verify_rustweb §77 新增坐标单源锁（posFromNode/
rangePoint 在位 + `toString().length` 计长零残留）。

## 回归

- `probe_slash_e2e` 全集 ALL PASS（206 断言）。
- `probe_inline_paint`、`probe_slash_ui_styles`、
  `probe_md_bistate`、`probe_slash_anchor` ALL PASS。
- `probe_char_slash_items`（baseline 档）原有 5 红经
  主仓旧 dist 同跑复现、非本线回归：bullet/number/
  callout/hashtag 期望停在种子选中裁定（2026-12-08）
  之前、divider 期望停在选即渲染改判之前。本线按现行
  裁定更新期望并注血统，更新后全绿（见提交）。
- verify_rustweb 全绿（§77 坐标单源、§85 登记普查
120 支集合恒等、nightly 73）。
- 构建：MOMENT_SQLITE=1 build.sh 成功，dist 7.2M、
wasm 4,490,821 B。

## 未验分档

- 生产域云端浏览器点击：本线无法执行，逐项清单随回报
交主线浏览器线（探针 live=true，verify_live nightly
亦可自动跑生产域）。
- 真机触摸/软键盘/组字面：标题进编辑归任务18；其余项
真机终判未报，不记真机通过。
- Chromium 引擎未跑（WebKit 为 iOS Safari 等价面优先）。

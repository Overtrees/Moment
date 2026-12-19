# Web 图文卡拼接边直角+图片铺满（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

用户图（16:25 左右图文红圈、16:26 上下图文红线）：左右图文卡图片右缘上下圆角露底；上下图文卡图片上方露白边未贴齐卡顶。

## 根因
通用规则 `.editor-body img { border-radius: var(--radius-10); margin: 0.4em 0; }`（editor.css:211）漏入图文图区：`.itc-img-wrap img` / `.itr-img img` 专属规则未重置 margin/border-radius（链接卡 `.lkc-cover img` 已重置，同族漏网）。margin 上推造成图顶白边，radius 造成拼接边圆角露卡面底。

## 修复（只 Web）
- `styles/editor.css`：两图区 img 恒 `margin:0; border-radius:0`，贴齐四边、拼接边直角；外角由卡 `radius-22 + overflow:hidden` 裁切保留。
- `editor/export.rs` 导出 CSS 同步显式 `margin:0;border-radius:0`（导出原无通用 img 规则、本已直角，显式锁防漂移）。
- 扩大排查：右图左文形态不存在（无 direction 变体）；上下卡/左右行两形态同治；链接卡封面已重置；gallery/附件单图圆角为独立面不属拼接边，不动。行内 gap 10 与 iOS HStack spacing 10 同值保留（文本内距口径，非露底）。
- iOS 对照（只读）：`MomentAttachmentBlocks.swift` 行图 `CornerRect(tl/bl:)`、卡图 `CornerRect(tl/tr:)` 本就只裁外角、拼接边直角且铺满——Web 此前与 iOS 不一致，本次对齐，iOS 不改。

## 验证
- WebKit 本机夹具（真实 editor.css，`~/workspace/your_files/web-imgtext-corner/after-20261214.png`）：左右行/上下卡 img computed `border-radius:0px; margin:0px`，img 与卡顶/左差 1px（卡 0.5px 边框取整），贴齐无白边。
- 断言入 `scripts/verify_rustweb.sh` §28 三条（两图区+导出）；负对照：HEAD 旧形态 grep 必红实测。
- 未跑整档 verify_rustweb（多线抢 CPU，合流整档跑）；真机终判未报。

# Web 原子输入态文本溢出同步排查（线 S，2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

iOS 真机：引用单行输入态长文本溢出胶囊面。Web 全型同步实测。

## 审计表（真实样式表夹具 WebKit 430 宽，长无空格串+长空格串）
| 型 | 输入面 | 结果 |
|---|---|---|
| 引用 | .md-src.md-edit-quote | 面封顶折行 2 行，文本右缘距面右 -58px |
| 提示 | .md-src.md-edit-callout | 折行，-26px |
| 代码 | .md-src.md-edit-code | 折行，-40px |
| 公式 | .md-src.md-edit-math | 折行，-26px |
| 标题 | .md-src.md-edit-heading | 折行 3 行，-12px |
| 标签/标记 | .md-src 骨架 | 折行，-62/-45px |
| 原子面 引用/提示/代码/公式/标题 | .mn-atom-* inline-block | 面 max-width:100% 面内自折，-4px |
| 标签/高亮面 | .mn-tag-text/.moment-highlight inline | 随行折，面底随文本 |
| 原子面板 | .mn-atom-editor textarea | width:100% 折行，-12px |

全型 scrollOverflow=0、overflowFace≤0，无同病。

## 根因（Web 无同病机制）
Web 输入面三层封顶：md-src `width:fit-content;max-width:min(100%,72ch);white-space:pre-wrap;overflow-wrap:anywhere`；原子面 `inline-block;max-width:100%;overflow-wrap:anywhere`；面板 textarea `width:100%`。面生长至行宽即换行，文本/光标恒面内。iOS 溢出为其胶囊面宽不随文本生长，Web 无此机制。

## 锁
探针 tests/probe_atom_input_overflow.mjs 逐型量测断言；verify_rustweb §110 静态锁三面封顶+探针入册。
截图 ~/workspace/your_files/web-atom-overflow/overflow.png。

## 未闭
真实页面斜杠真序列长输入未跑（夹具为真实 CSS+DOM 面）；生产域/真机 Safari 终判未报。整档 verify 靠合流。

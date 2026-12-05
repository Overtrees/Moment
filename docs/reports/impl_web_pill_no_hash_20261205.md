# Web 胶囊去 # 落码报告（impl_web_pill_no_hash_20261205）

> 状态：落码收口、候合流部署批验证 · 适用端 Web · 2026-12-05
> 分支 refactor/web-pill-no-hash-20261205，基点 refactor/web-md-bistate-apply-20261205 @ 52c8838c，随双态合流部署批上线。
> 裁定来源：用户 2026-12-05 18:28——渲染态胶囊只显标签文字、不显 `#`（`#` 为语法符号、渲染态不露源符号，与双态口径同构），双端同步；原生面同批另线（122 根治线 F-3 后续）。

## 一、通读账

- **原设计意图**：正文 hashtag 胶囊是纯呈现派生。文法单点 = core `md::tag_spans`（产含 `#` 的字符跨度，与卡面扫描同口径）；涂装派生单点 = core `inline_editor::emit_painted`，把跨度整段包 `<span class="mn-tag">`，DOM 文本与模型字面逐字 1:1。旧 CSS 注释明示旧口径「含 # 本体（模型字面即呈现）」——本批推翻的正是这一句。
- **状态流向/契约面（不可破）**：填充与重涂共用 `inlines_to_editor_html_painted`（editor.rs / dispatch.rs / ops.rs 多点消费）；读回 `editor_html_to_inlines` 剥任意 span 壳保字；JS `__mnPaint` 以递归 walk 的 textContent 做模型等价比对、以 `span.mn-tag` 的 textContent 做涂装签名、光标按字符偏移恢复——三者都只认 DOM 文本，不认元素内部结构。
- **全部消费方普查**：① 编辑面填充/重涂（同上）；② 导出——克隆 live DOM + 内嵌全部 live 样式表 cssText（export.rs:268），新 CSS 规则自动随行、无导出专属副本；③ 卡面 `.item-tag` 是另一派生面，呈现本已无 `#`（批五 probe_live_b5_hashtag 锁「胶囊 = [旅行日记]（无 #）」），不在本线；④ list.rs `tags_of` 返回值 `#旅行` 是派生**值**（模型侧数据、非呈现形），不动；⑤ MD 预览面 InlineSeg 无 Tag 段、不产胶囊，不动。

## 二、落码账（呈现层单点，无补丁）

1. **core `inline_editor::emit_painted`**：跨度发射改形——首字 `#`（tag_spans 文法保证跨度首字为 # 且长 ≥2）单包 `<span class="mn-tag-hash">` 子段，其余标签字照旧。胶囊跨度、底衬、DOM 文本、字符偏移全不变；函数头文档注释同步记改判。
2. **web `styles/editor.css`**：`.mn-tag` 注释改判（删旧「含 # 本体」口径、记新口径与同形参照）；紧随新增 `.mn-tag-hash { font-size: 0; }`——字号 0 使 # 字形消墨且零宽（胶囊内不留空缺，可见形 = 底衬 + 纯文字，左内距仍既有 7px 定值，与 122 线 F-3 的 Web 逐值对账一致）。
3. 整替/退役面：旧呈现形（`#` 以正文字号直显于胶囊内）在发射面零残留（grep 证发射点唯一、旧形期望仅余「不得出现」负断言与旧形输入兼容测试，见 §三）；无消费方谓词、无特调常数、无兼容层。

## 三、断言处置账（R51，逐件）

| 断言 | 处置 | 血统 |
|---|---|---|
| core tests `painted_derivation_roundtrip` 三处精确 HTML 期望（#露营 / mark 内 #标签 / u 内 #线） | **改判**为新形 `<span class="mn-tag"><span class="mn-tag-hash">#</span>…` | 呈现形变更、机制（派生/往返恒等）不变 |
| core tests `painted_block_end_element_gets_zwsp_anchor` 两处期望（块尾锚/块中 +nbsp） | **改判**新形 | 同上；锚口径未动 |
| core tests `painted_negative_controls` 旧 contains 断言 | **改判**：正断言新形在场 + 负断言旧形（`#` 紧贴 .mn-tag 开标签）零出现 | 原断言靠 `&lt;span` 兜底成立、锁不住新形，改为形锁 |
| core tests `nbsp_folded_to_space` 旧形输入读回 | **保留**（解析器剥壳不认形态=旧形兼容证据）+ **新增**新形输入读回同值断言 | 读回面双形兼容 |
| core tests 新增 `painted_tag_hash_hidden_form` | **新增**：双胶囊消墨子段计数/形态单点/往返恒等 + 无标签负对照 | 新机制锁，入 cargo test 门禁（合流批跑） |
| probe_inline_paint `tags` textContent 断言（[#露营]/[#旅行] 等 4 处） | **保留不改判**，探针头注血统：锁的是 DOM 文本=模型字面（去 # 不动文本） | 呈现形锁改由新增视觉断言承担 |
| probe_inline_paint 新增视觉断言 ×2（存量段/键入段） | **新增**：`.mn-tag-hash` 计算字号 0px 且宽 0、可见首字距胶囊左缘 ∈[6,10.5]px（边框 1+内距 7≈8；>10.5 即留空缺/消墨失效） | 与原生面共同验收形「底衬+纯文字」 |
| probe_md_bistate 胶囊断言 | **无**（普查确认该探针零胶囊断言，无处置项） | — |
| probe_run_host span textContent 断言（#结尾 等） | **保留**：同 textContent 口径、DOM 文本不变 | — |
| verify_rustweb.sh | **无旧形锁点**：全文普查 mn-tag/胶囊呈现形零命中（§83/§84 锁双态机制、不及胶囊形；§67 锁卡面 .item-tag、另一面）——无需改节，新锁落点为 core cargo test + probe_inline_paint（均现行门禁） | — |

## 四、四维交代

- **实时性**：派生路径不变（填充/重涂同一单点、文本在派生即在），改判随同批部署即时全量生效，无缓存旧形面。
- **准确性**：呈现 = 当前模型字面的纯函数派生；DOM 文本与模型逐字同值（往返恒等测试双形锁），`__mnPaint` 等价比对与签名口径经通读确认不受元素内结构影响。
- **完整性**：不丢不串——`#` 字面在 DOM/模型/读回全程保全（新旧两形输入读回同值），字符偏移与光标恢复口径零变化；导出经 live 样式内嵌自动同形。
- **可靠性**：发射点单点、文法单点未动；负对照三层（孤立 # 不成胶囊、旧形零出现、字面元素形只作转义）在位；失败回落 = 合流批 cargo test/probe 红即不上线。

## 五、未跑面（本机内存不足、按双机纪律不强跑，归合流部署批在 tree 执行）

- `cargo test -p moment-core`（含改判/新增用例）——未跑（本机 MemAvailable ≈432MiB、且无可复用 target 冷构建）。
- probe_inline_paint 实跑（新增视觉断言首跑）——未跑，归合流批 run_all。
- verify_rustweb 全量、生产构建与部署——归合流部署批（与 MD 双态合流同批）。
- 本地已验：改动两 Rust 文件 rustfmt 语法解析通过（格式 diff 均为既有区域、新增行已按 fmt 收口）；probe `node --check` 通过；发射点/消费方 grep 普查如 §一。

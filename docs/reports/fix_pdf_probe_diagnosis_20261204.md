# 定因报告：0.9.113 装机 export_probe 五红（56/61）逐项定因 + 打印管线行为总账（fix_pdf_probe_diagnosis）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：已被 docs/reports/plan_pdf_selfdraw_20261204.md 取代

日期：2026-12-04。分支：`fix/pdf-probe-observability-20261204`（基点 `release/0.9.113` 尖 `9dcf2fc1`，工作区 Moment-pdfdiag）。归 0.9.114 队列。
触发：0.9.113 装机桥验（2026-12-04 15:01，原始输出 /tmp/ep_out.json）56/61，五红：pdf_bg_color、pdf_text_body、pdf_text_controls、pdf_visual_body、pdf_long_tail。已闭合面（pdf_made/pdf_long_made/pdf_long_pages/pdf_pages/pdf_text_title/pdf_images 全绿 + 用户真机实篇导出成功）不在本报告范围。
证据分级：proven = 实测/源码互证；inferred = 机制推断未实测；unknown = 现有通道测不到、已点名待读数（每条 unknown 必带取得读数的具体方法，不留无名未竟面）。
收口纪律（用户 2026-12-04 15:09 明令）：本报告一次查全打印管线行为面；每项修复/调优标注验证层级与装机判读方法；下一版装机探针只做确认、不做发现。

## 一、pdf_text_controls 二分判读 + pdf_text_body 三缺（同根，并账）

### 1.1 控件矩阵实测（113 装机，proven）

控件注入点在源码定层：`injectingControls` 注入 `</main>` 之前——控件位于 `.moment-export-shell` 内、`.editor-body` **之外**。故 `.editor-body` 作用域规则（h1/h3/blockquote 规格）不作用于控件；`.itc-text` 规则为全局作用域、作用于控件庚。判读表按此口径解（先行报告 fix_pdf_longdoc_settle §3.2 的设计表以「同趟同文档」为纲、未分作用域，本表为作用域订正后的终判读）：

| 控件 | 构造 | 计算规格 | 文本层 |
|---|---|---|---|
| 对照甲 | p + 内联 28px/700、直文本 | 28px/700 | ✓ 在 |
| 对照乙 | h3 + 内联 28px（字重 UA 粗体） | 28px/700 | ✗ **缺** |
| 对照丙 | h1 + 内联 20px | 20px/700 | ✓ 在 |
| 对照丁 | blockquote + 内联 16px、直文本、无导出样式 | 16px | ✓ 在 |
| 对照戊 | 裸 div | 16px | ✓ 在 |
| 对照己 | figure>figcaption、无类 | 16px（继承） | ✗ **缺** |
| 对照庚 | span.itc-text | 14px、pre-wrap | ✓ 在 |
| 对照辛 | blockquote>span 嵌套、无导出样式 | 16px（继承） | ✗ **缺** |

原三缺与在位项（`.editor-body` 内，规格经 ExportTheme 变量实值：h1=28px、h3=20px、quote=14px、正文 16px）：

| 片段 | 发射形态（源码） | 规格 | 文本层 |
|---|---|---|---|
| 一级题 | div.note-text>h1>runs 裸文本 | 28px/700 | ✗ 缺 |
| 三级题 | div.note-text>h3>runs 裸文本 | 20px/700 | ✓ 在 |
| 引言 | div.note-text>blockquote>直文本（ExportBlocks quote 臂直出 b.text） | 14px、muted、border-left、padding、line-quote | ✗ 缺 |
| 图文说明 | figure.img-text-card>figcaption.itc-text | 14px、pre-wrap | ✗ 缺 |
| 已办 | div.note-todo>span.todo-text | 16px | ✓ 在 |
| 示例站 | span.lkc-title | 14px/700 | ✓ 在 |

### 1.2 收敛判读（三条判别轴，proven 于夹具宇宙内）

1. **figcaption 元素轴**：己（裸、无类、16px）与图文说明（卡内、itc-text、14px）同缺；同类同规格的 span（庚）独在。元素本身即判别轴，与类/规格/包裹无关——**proven**。
2. **标题元素 × 28px 组合轴**：h1@28（样式表）✗、h3@28（内联）✗；h1@20 ✓、h3@20 ✓；p@28/700 ✓。元素单独不分（h@20 在）、字号单独不分（p@28 在），组合才分——**proven（组合判别）**，机制 unknown。
3. **blockquote 非裸形态轴**：丁（裸 blockquote + 直文本 + 内联字号）在；辛（同元素同作用域、仅改嵌套 span）缺——嵌套扰动单独被丁/辛对隔离，**proven**；引言（直文本但带全套样式规格）缺，与丁 differing 于规格组（14px/颜色/边框/内距/行距/包裹层多轴并差，单轴不可分），与「非裸形态即缺」的总形态一致。

总判：按 fix_pdf_longdoc_settle §3.2 预登记判读树的**第四支**结案——对照控件与原三段**同型同缺**，缺失集是（元素 × 规格/结构）组合的确定性函数，与字符内容、纵向位置、颜色、发射路径无关。发射侧 HTML 为标准形态（同标记经其他通道可抽、视觉面在画，见 §四），生成侧文档无罪。

### 1.3 定性：打印格式化器内在行为（打印面内无根治点）

- 现象层 proven（上表）；WebCore 内部机制 unknown——候选机制点名两条，各带判别实验（§六清单 E1）：(i) iOS 文本自动缩放（-webkit-text-size-adjust）在打印布局对特定块改写记录方式；(ii) 特定渲染对象（figcaption 的 caption 渲染路、标题大字号的字体记录路、blockquote 嵌套行内盒）在打印记录时走字形绘制而非文本记录。两候选均无离线复跑通道（本机/tree 无 iOS WebKit 打印面）。
- 打印面内可动的「修法」只剩改文档本身（figcaption 换 span、标题降字号、引言去样式）——皆为消费方打补丁且伤语义/保真，红线不允，不采。
- **处置：停报请裁**（§七决策项 D1）。裁决前 pdf_text_body/pdf_text_controls 维持红（缺失集 detail 即特征化账，不翻绿、不锁期望集冒充修复）。

## 二、pdf_bg_color（mode=#f7f7f7、expect=#dae3f0、share=389/768≈50.7%）

### 2.1 PR234-9 装机证伪（proven）

113 读数与 112 实质同型（112：mode 白、share 41–48%；113：50.7%）——修复未产生可测变化。源码复核（以 9dcf2fc1 已发代码为准）：`--page-bg` 双面钉入（html style 属性 + :root 段）、`@media print` 壳规则确在内联 CSS 内、夹具无背景图时 `backgroundLayer` 回空串、`:has(> .export-bg)` 守卫通过——规则文本在位且适用。**「壳无绘画者」定层与本修法一并证伪**：或规则在打印布局未被采用，或绘画只及部分页
...[truncated 6657 chars]
# 斜杠插入同行原子整行接管 + 胶囊首插间距 + 种子同行点按（2026-12-12）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/slash-insert-atom-mix`，基线 main `a9537a3a`，已合 main。卡块冻结未碰。

## 1. 整行接管定因与根治

- 症状：已有文本行 `/` 选标题→整行标题，再 `/` 选引用→整行引用，再 `/` 选待办→整行 `- [ ]` 原始文本（云浏览器生产域戳 `31fdbcb9b4`、用户真机 iOS 同病）。
- Web proven：纯点击路（`/` 后直接点行）本地归档包复现不成立，三原子同行正常；`/` 后 IME 组字过滤词（拼音未上屏）再点行必现整行接管。机制：组字期 `slashDetect` 不跑、`slashLen` 只记 1，`stripSlash` 识别组字尾后置 `comp=1`，`op_convert` 见 `comp_tail` 跳过原子路恒落块级骨架——两红修复 `7243b1fd` 为空段组字尾引入的过宽口径，段内有他文时误伤。首步落 MD 源码态后 plain 被 `md_classify` 判块级骨架且无既有原子，后续斜杠被分类门挡在原子外，三连整行替换自洽。云端触发方式是否组字未 proven，不写死。
- 修复 `82ec7541`：`stripSlash`（`rust/apps/web/src/editor/js/core.js`）按令牌外真内容分流——段内已有他文/原子时组字尾随令牌一并剥离走原子混排；段内除令牌+组字尾无他文维持旧口径落块级骨架保尾巴为正文（`probe_md_blur_commit` 口径不破）。Diag 记分流决策。
- 探针 `tests/probe_slash_atom_ime.mjs`（nightly）：文本→`/biaoti` 组字选标题→甲→`/yinyong` 选引用→乙→`/daiban` 选待办→丙，三原子同行并存、前后文保真、查询不落正文、无源码态；空段负对照仍块级本体。本地 dist 全过；回归 `probe_md_blur_commit`、`probe_atom_selected` 全过。截图 `~/workspace/your_files/atom-web-shots/slash-atom-ime-mix.png`。
- iOS 代码层主路本走原子（`shouldInsertInlineAtom` 判据无 comp_tail 否决）；模拟器 marked 轮实证同源机制：面板点选时拼音查询仍 marked，套用后 marked 提交回文本致 `/+biaoti` 复活、后续斜杠整行接管。修复 `ed5e2b61`：`executeSlash` 套用前清 marked 查询（Diag 记行）。模拟器景 `audit-md-slashseq` 委托链逐字键入 plain/marked 双轮真序列验证（见 §4）。

## 2. 胶囊首次插入盖上行

- 定因（代码层 proven）：有面段在游程首段时顶距账少 gap6+faceRowGapExtra9（只补非首段），上行是预览胶囊断游程时面顶距上行只剩约 8pt；二次进入目标段多为游程非首段故正常。Web 无同病机制（首插/二次同元素类同 CSS）。
- 修复 `00a86acd`+`ed5e2b61`：`paragraphStyle` 增 `hasPrev` 补账；模拟器量测 TK2 首段 `paragraphSpacingBefore` 被吞（segY=2、面顶盖上行截图实证），顶距账改落 `textContainerInset.top`（topPad+faceRowGapExtra）。文档真首段不补、预览态不动。`slashseq` 景加胶囊首插/预览/二次三态量测。

## 3. 种子同行块点不进编辑

- 载入 vs 斜杠插入节点/run/face 账无实质差异；单行块走 SwiftUI 整盒手势 `beginMdEdit`，同行原子走游程 attachment 面帧几何命中，真触摸此前未验证。
- 修复 `b1dc4603`：iOS `handleAtomTap` 改 layout `characterIndex` 落原子格为主命中、面帧 contains 兜底，面帧原点修正（多减 lineFragmentPadding 退役）。`slashseq` 景加种子 st3/st4 逐型合成点按；Web `tests/probe_seed_atom_tap.mjs`（nightly）锁 quote/callout/code 首点整选、再点开子编辑，本地全过（Web 本无同病）。

## 4. 键盘胶囊图标（仅 iOS，Web 不涉及）

- 旧 `textformat.size`（Aa 大小）只传字号；新 `SlashMenuGlyph`（`MomentIcons.swift` 单源）左斜杠+右三条菜单项横条，传达「/ 插入块菜单」，描边圆头与 SF 线性风格一致。胶囊尺寸 40×mdBarCapsuleH、贴键盘间距 kbHeight+1 不动。初版斜杠+双块形似百分号已弃。预览图 `~/workspace/your_files/atom-web-shots/slash-menu-glyph-preview.png`，模拟器截图判读见 §5。

## 5. 回车第二行光标顶上行/输入抖动（仅 iOS）

- 定因：空段光标居中展开（钳制行高 10→原生 36pt）顶端上伸约 13pt 入上行；聚焦空段钳行高使首字落入跳行盒。与胶囊间距同源于行高/段间距账，机制不同（caretRect 展开 vs spacingBefore 被吞）。
- 修复 `6d596c9e`+`e98a04eb`：光标顶按行高差半距下移对齐首字光标顶（量测 enter caretY=72.0→typed 79.7，差 7.7），高度仍原生 36pt 不恒 20；聚焦空段不钳行高。`slashseq` 景加回车/首字 caret 量测与截图。

## 6. 验证账

- Web 本地 dist：`probe_slash_atom_ime`、`probe_seed_atom_tap`、`probe_md_blur_commit`、`probe_atom_selected` 全过，零 pageerror。
- iOS 严格 27.2 模拟器：`audit-md-slashseq` dispatch run 48966400231（HEAD `f6152d0e`）success，Xcode/SDK 27.2 三面账在 artifact `sim-versions.txt`。marked 轮三原子（heading/quote/todo）同行并存前后文保真；plain 轮空段标题落 `# ` 骨架、quote/todo 原子并存。胶囊首插/预览同几何（faceY=216 h=61）不盖上行、二次进入 h=48。种子 st3/st4 quote/callout/code 合成点按全进对应编辑（不冒充真触摸）。回车 caretY=80.0/首字 79.7 差 0.3pt、caretH 36.0 原生。截图 artifact 内 `slash-*.png`，胶囊字形 `/≡` 在场。
- 未验：生产域部署后 e2e（合流后父线）、真机终判（整行替换消失、胶囊间距、种子点按）归用户；附带症状（引用点空行显原始、待办 `]` 后空格、点待办光标落行尾）疑源码态路径后果，修复后生产域复验逐项销账，不预记已修。

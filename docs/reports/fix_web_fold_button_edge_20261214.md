# Web 首页折叠/展开按钮边缘过厚根治（2026-12-14 线 P）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：已被 docs/reports/fix_web_fold_edge_device_20261214.md 取代

用户真机图：「展开 4 条」胶囊黑色边缘很厚像两层叠加，对比卡片边缘细。

## 根因
`.expand-btn` 用 `border: 1px solid var(--glass-control-border)`（浅 rgba(0,0,0,.2)），
同时在玻璃边缘统一组里叠 `--glass-shadow`（含 `inset 0 0 0 0.5px` 内描边）——
1px 边 + 0.5px 内描边双层定界，合计显厚且更黑。卡面 `.list-item/.img-card`
是 0.5px border + 同 shadow，故细。用户判断成立：确为两层叠加且首层过厚。

## 扩大排查（同类 1px 玻璃边全量）
- `.expand-btn`（base.css）1px → 0.5px
- `.glass-tag` 标签胶囊（base.css，图内「文字」同病）1px → 0.5px
- `.backup-btn`（panels.css）1px → 0.5px
- `.mn-atom-imagetextrow`（editor.css 内容面）1px → 0.5px
其余玻璃面（卡面/搜索/标题胶囊/头像钮/面板等）本就 0.5px，无残留：
`border: 1px solid var(--glass-` 全 styles 零命中。

## 锁与验证
- verify_rustweb §108：1px 玻璃边零残留 + expand-btn 0.5px 对齐。
- 真实 CSS 夹具截图（tokens+base 原样，WebKit，浅/深）：
  ~/workspace/your_files/web-fold-edge/fold-{light,dark}.png
  computed border 0.333px（0.5px @DSF3 量化）双档，边缘与卡面同细。
- 未闭：合流重部署后生产域+真机 Safari 终判未报；整档 verify_rustweb 靠合流跑。

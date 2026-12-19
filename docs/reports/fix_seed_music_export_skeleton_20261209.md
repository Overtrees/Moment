# 种子音乐卡未解析导出骨架对齐（2026-12-09 裁定）

状态：证据
> 结论状态：现行

用户裁定「按建议处理」：种子「最近在听的歌」音乐卡未解析时
编辑页呈 loading 骨架，HTML/PDF 模型导出却以 URL 充标题出
URL 卡，形态不一致。本线只改导出呈现对齐，卡块判定/编辑/
拾起机制冻结不动。

## 定因

- 种子四卡（dm3/dm5/dm7/dm9）形：`musicCard` + URL +
  `meta:null` + `status:"loading"`。
- 编辑页双端同呈骨架：Web `blocks.rs` musicCard 状态机
  （title 空 ∧ loading ∧ URL → `.link-card-skeleton`：封面
  2.4/1 + 三行 75/50/35%）；iOS `CardFace.derive` →
  `.skeleton`（`CardBlockView.skeleton` 同几何）。
- 导出分叉点：Web `export_link_card_html` 与 iOS
  `linkCardHTML`/`drawLinkCard` 无未解析支，标题回退链
  title→name→**url**，故出 URL 卡。Web 快照路克隆编辑页
  DOM 本就是骨架，分叉在模型渲染路（兜底/列表多选）与
  iOS HTML/PDF 自绘路。

## 落地（判定+模板 core 单源，双端同构）

- core `music_card_export_is_skeleton(status, meta_title,
  url, has_file)`：loading ∧ meta.title 空 ∧ URL 非空 ∧
  无 fileId。已解析（title 在，哪怕 status 仍 loading）
  不回退；error/input/空态等其余未解析面维持既有导出臂
  （本裁定只对齐骨架面）。
- core `export_music_skeleton_html(url)`：骨架标记与编辑
  页逐项同构；URL 只入整卡锚（链接本体不丢、视觉无字），
  不过 http(s) 白名单则纯骨架无锚；静态文档无脉冲。
- Web：`export_link_card_html` 骨架支消费 core；兜底 CSS
  补 `.note-link-card` 卡面与 `.link-card-skeleton*` 几何
  （与 `styles/editor.css` 骨架同值），lkc span 块级化与
  iOS 导出样式同构。
- iOS：HTML 臂经 FFI 委托判定+模板；导出 CSS 补骨架规则；
  PDF 自绘 `drawMusicSkeleton` 同判同构（封面 2.4/1+接缝
  发丝线、三行 borderSoft、整卡链接注释保留、无文字入
  文本层）。
- FFI 新增两函数（92→94 项），bindings 重生 diff 纯新增，
  checksum 46873/23514 回填契约表，计数文档同步。
- MD 导出维持 `[url](url)`：纯文本格式无骨架形态，链接
  内容完整性优先，登记为有意差异。

## 断言（锁行为、带负对照）

- core `music_skeleton_predicate_and_template`：种子形正
  例 + 已解析/error/input/无 URL/fileId 负对照 + 模板三
  行/锚/无 URL 文本面。
- Web `export_unresolved_music_card_is_skeleton`：种子形
  出骨架、已解析同篇不回退、error 维持 URL 卡、兜底 CSS
  骨架几何在位。
- FFI `export_html_ffi_contract` 扩骨架判定/模板逐值；
  checksum 契约 94 项双向一致（verify [6] 同口径）。
- iOS 桥探针夹具加种子形未解析卡，`html_music_skeleton`
  判读（骨架三行在正文面、URL 不作标题文本、已解析歌名
  不回退）；verify_ios EX217-18 静态锁单源/委托/CSS/探针。

## 证据与遗留

- 定向测试：core 1 + Web 1 + FFI 2 全绿（见提交账）。
- 导出样本截图：兜底 CSS + 骨架模板渲染（430px 宽，两张
  未解析骨架 + 已解析对照卡），形态与编辑页骨架一致；
  兜底面为 Canvas/GrayText 系统色，真实导出经主题变量
  钉入同令牌色。
- 遗留：iOS 桥探针实跑与真机终判待装机/模拟器轮次；
  error/input/空态胶囊导出形态未对齐（不在本裁定范围，
  维持既有 URL 卡臂）；link-card 无标题 err 卡导出与编辑
  页形态差异未动。

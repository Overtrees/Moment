# 导出下沉方案 A：卡臂/video 臂与 MD 卡臂单源（线 L）

> 状态：证据层落地记录 · 适用端双端 · 最近核对 2026-12-17
> 结论状态：现行
>
> 依据：用户 2026-12-17 09:59 裁定方案 A（评估
> `eval_u11_export_sink_grid2col_20261217.md` §一）。

## 一、范围与落点

HTML 面 core 新增四函数（`export_html.rs`）：
`export_link_card_html` / `export_file_card_html` /
`export_img_text_html` / `export_video_html`；Web
薄调用、iOS 经 FFI 同名四函数消费、删本地四臂。
MD 面 core 新增 `card_block_md` 单源
（`export_md.rs`），`memo_to_markdown` 内部分发卡
型，平台预渲染注入面（`card_blocks` 参数）退役；
iOS 删 `cardBlock`/`mdRuns`/`mdImage` 本地副本，
`ExportMdLabels` 增 `caption` 模板字段。卡块判定/
编辑/拾起机制零触碰（冻结不破）。

FFI 计数：新增 HTML 四函数，MD 卡臂经
`export_markdown_json` 内化（签名瘦身删
`card_blocks_json` 参）无独立消费方、不立死面；
契约断言 100→104，双向一致（bindings 重生 diff
纯增量 + `export_markdown_json` checksum
30654→6272）。

## 二、金值 diff 账（下沉前双端 → 统一输出）

下沉前形态经双端代码通读钉金值；统一项逐项：

| 臂 | 下沉前分叉 | 统一裁定 | diff 面 |
|---|---|---|---|
| 链接/音乐卡 | Web 有 `has-cover`、哔哩哔哩不隐（与其编辑面隐不一致，漂移）；iOS 无 has-cover、哔哩哔哩隐 | 双端：哔哩哔哩隐（source 命中或 type=video 且 URL 含 bilibili/b23.tv）+ has-cover | Web +隐、iOS +has-cover |
| 文件卡 meta | Web size>0「mime · 大小」（mime 空出前导分隔）、size=0 出 mime（可空 span）；iOS mime 空仅大小、size=0 出「mime · 0 B」 | 双端收口：双有「mime · 大小」/仅 mime/仅大小/双缺不出 meta 行；无文件无 meta | 双端退化形收口 |
| 文件卡名 | 回退键 Web `export.att_name` / iOS `media.attachment`（五语同值）；节点名空串 Web 出空名 | 标签入参承接；名回退 文件名→节点名（非空）→回退词 | 空名退化形出回退词 |
| 图文卡图链 | Web 文件→占位（无 URL 回退）；iOS 文件→URL→占位 | 双端文件→URL→占位（iOS 链） | Web 跨端存量 URL 图不再丢图 |
| 图文空文案 | 键 Web `export.card_text_hint` / iOS `export.itc_empty` | 标签入参承接 | 无行为 diff |
| video | iOS URL 优先 + `safe_http_url` 全集（mailto/相对放行）+ preload 无 aria-label；Web 文件优先 + `safe_http_only_url` + 无 preload、文件形有 aria-label | 双端文件优先 + http(s) 白名单 + preload 双端 + aria-label 双端（URL 形 aria-label=安全 URL） | iOS 优先序/白名单收紧、Web +preload |
| musicCard 文件分发 | Web 文件在表→文件卡； iOS 恒链接卡 | 统一 Web 口径 | iOS +文件分发 |
| MD 图文说明 | Web 模板参「说明：{caption}」；iOS 前缀拼接（值逐字等价） | 模板单源（labels.caption） | 无行为 diff；iOS 键 `export.itc_caption_prefix` 退役 |
| MD musicCard 带 fileId | Web 📎 文件行；iOS 链接臂 | 统一 Web | iOS 改出文件行 |
| MD 非 http(s) 链接卡 / embedCard | Web 纯文本；iOS mdRuns 保标记 | core 行内折回（保标记） | Web 改保标记 |
| MD 图片 | iOS `mdImage` 本地副本 | core `export_md_image` 单源 | 副本删 |

统一输出逐字钉值：core `card_arms_golden`
（export_html）与 `card_arms_single_source`
（export_md）两测，含负对照（javascript: URL 无
锚、mailto video 占位、哔哩哔哩副标题隐）。

## 三、逐臂结论

- 链接/音乐卡：core 单源，标题回退链
  title→name→安全 URL→类型标签、整卡锚、封面
  `safe_image_url` 均入 core；骨架判定仍平台先行
  调 `music_card_export_is_skeleton`（派生留平台）。
- 文件卡：core 单源；图片形 figure 分发留各端
  （平台派生），非图片形走 core。
- 图文卡/行：图链与模板入 core；URL 原始串来源留
  平台（Web `attrs.url` / iOS `imageURL`）。
- video：core 单源；URL 原始串来源留平台。
- MD 卡臂：core 单源；链接卡 http(s) 前缀判定保
  双端旧口径（不用 `safe_http_only_url`，MD 语义
  与 HTML 锚面不同、保等价）。

四臂均只触「模板+参数」、未触卡块派生，止损门③
未触发。

## 四、门禁账

- core：`cargo test -p moment-core` 全绿
  （217 lib + 各集成测），金值两测在内。
- FFI：`cargo test -p moment-ffi` 20 全绿（含
  checksum 契约 104 项、MD 整链契约）。
- Web：`cargo check -p moment-web` 绿；导出测
  `export_video_and_music_file_arms` 改判锁行为
  （preload 统一）后绿。
- iOS 静态：verify_ios_static 全绿（EX217-5/-12
  改判锁 core 字面 + FFI 委托 + 本地零残留；
  [6] 104 项双向一致；DB208-4 计数 104）。
- iOS 编译：build-app2 交叉编译绿。
- Web 往返探针 smoke-rustweb-export：本分支 dist
  实跑 82 ✓ / 2 ✗，两红均为 PDF 弹窗 print 未
  触发（print 经双 rAF 门控、本机 headless 弹窗
  rAF 不发）；main 基线 dist 同环境复跑同两红、
  逐项 identical，属环境红非本线回归（本线 diff
  未触 print 路径）。导出内容断言（HTML/MD 卡臂、
  往返体检）全绿。
- iOS FFI 宿主实跑：build-app2 交叉编译出包绿
  （Moment-stage2.ipa），FFI 契约测宿主实跑绿；
  模拟器 export_probe 场景随 CI 严格 27 跑。
- CI 双绿与合流：见合流记录（止损门②：Web 探
  针无回归 + iOS 编译/契约双过后合流）。

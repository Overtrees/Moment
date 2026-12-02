# 0.9.91 发布报告（build 118）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


## 一、版本账

七线合流（基线 main 465d0c7e / 0.9.90），组号按合流序顺延定号、锁值不动，
组头普查 [65]–[188] 恰 +7 零删；构建文件 66（DA 新文件 MomentDelimClose.swift）；
场景名集 29（MC 增 math_capture_probe、CV 增 cover_bucket_direct）。

| 线 | 内容 | 组 |
|---|---|---|
| fix/scenario-adjudicate | 场景量法两修：取色 toneMatches ±8、滚动帧率口径（fps≥50∧帧≥20）、footprint 落定复读格 | SA [182] |
| fix/math-capture-device | 公式捕获整机制：承载改挂根视图层树底层 alpha 恒 1、三面级联（snap→full→draw）双口径墨门、探针景 math_capture_probe | MC [183] |
| feat/diag-gaps-fill | 天气呈现三键 + 视频块呈现键补齐、登记普查清单 | DG [184] |
| feat/delim-autoclose | 定界符内回车自动闭合双格（未闭合补闭 + 已闭合内拆两公式，用户 2026-11-30 22:00 裁定两种都要） | DA [185] |
| refactor/bold-single-source | 粗体形态单源收口（95 处入 FontFactory 单点、白名单 6 处明示） | BS [186] |
| fix/scroll-arch-debt | 滚动三债：搜索未命中倒排索引+候选复验、归组两层增量、冷启分阶发布 | SD [187] |
| fix/cover-bucket | 首页封面独立池定案形态（2048 桶 + 独立池 96MB，用户 2026-11-30 22:01 裁定、清晰度零变化） | CV [188] |

对账笔抓出一处真漂移：CV 线逐出记行前缀参数化使字面离开 DiagLog 调用段、
DC 普查锚落空——改判为完整字面闭包注入 + 清单补锚（ee78a5c3）。

## 二、冒烟与产物（tree 全量，smoke_ios.sh）

- cargo：**312 passed / 0 failed（22 suites）**（单独复跑计数，冒烟脚本本体 tail -5 不计总数）。
- verify：**1062 ✓ / 0 ✗，组 [65]–[188] ALL PASS**（较组版预期 1058 多 4 = 产物在位才执行的 ipa 内容检查）。
- 组版修复三笔（均单点、与 0.9.89 类型误名 / 0.9.90 声明序同型——线本地无类型检之漏、tree 冒烟为终检）：
  SD 线场景等价电池两调用缺 `query:` 标签（ca62a6cb 修 FullScan、2cb7d66a 修 computeSearchHits，
  首轮构建在前者先行报错、后者次轮暴露）、两调用同缺 `try?`（9200dc33，与 MomentLibrary 内部用法同式）。
  三轮构建逐次进深后全绿；全仓同名调用普查已归零。
- ipa：13,274,993 B，md5 `bc9c1709e7e846bcea290436ad602b25`（分片拉取与 tree 原件双向一致）；
  包内实读 **0.9.91 / build 118 / com.canopies.moment / MinimumOSVersion 17.0**、无 PlugIns。
  落 ~/workspace/your_files/Moment-0.9.91.ipa。

## 三、装机判读序（主线桥跑，未绿不宣布对应项收官）

- **① 公式捕获探针（本版主判、置顶）**：先跑 `math_capture_probe`（app 前台勿动）：
  `probe_prod_ready` 绿 + `MATH probe prod … end=ready ink>0` ⇒ 生产路在场景语境定案活，`via=` 即胜出面。
  三格落点分判（fix_math_capture_device.md §7）：rootAlpha1 任一面 >0 ⇒ 新承载成立；
  仅 topAlpha1 >0 ⇒ 可见性定罪升级（下一手 = 承载借可见面，不在本版）；
  snap=0 ∧ raw>0 或 inkdiverge 行出现 ⇒ 计数器翻案、按直读口径单源化再修；
  fullall>0 ∧ full=0 ∧ snap=0 ⇒ 矩形口径定罪、修 cfg.rect；
  三格全零 ∧ prod 红 ⇒ 读 ASCII 墨图（全点 = 图真空白）与 `MATH host` 行（win/key/depth）再定下一手。
- **② 公式五路 + 定界符七格 + 重进**：跑 `math_render_roundtrip`：斜杠步身份选中
  （slash_sel_mathinline 应首次绿）、五路独立门禁 + autoclose 七格（行内/块级 × 未闭合/已闭合对
  + 三对照格）+ reentry 重进格；run 总时 <90s、code 非 run_timeout。
- **③ 普通语境格**：打开任意含**新**公式的备忘，Diag 应见 `MATH inline ready … ink>0 via=*`
  ——0.9.90 遗留的普通语境 unknown 格就此关闭。
- **④ 封面三相**：跑 `cover_bucket_direct`：落定相（探针 lane=cover + tone ±8）→ 开篇洪流相
  （块探针 12/12 证 151MB 洪流真实发生、封面仍 cover）→ 回首页相（hasImage/tone/探针仍 cover；
  面曾注销时锁 via=cover 同步直达）。
- **⑤ 滚动三档**：跑 `home_scroll_perf`（13/100/1000）：帧率新口径（driveFps≥50 ∧ frames≥20）
  + footprintAfterSettleMB 落定复读判读 + SD 新步（D1 六针等价电池 + 未命中 cand==0、
  D2 facts 增量步、D3 分阶逐 id 等价步）；帧账 gt33/maxMs 逐行复核；三档数值回填
  fix_home_scroll_perf.md §6 与 fix_scroll_arch_debt.md。
- **⑥ 历版结转格（未验者顺延、不冒充已验）**：GC 场景 12 步复跑；recycle_bin_roundtrip
  结果补取（0.9.87 会话 runId `2523cf68-5867`，结果存设备端）；BGBAND 三态/键盘两态、
  BGFILL fy 自洽、极端图 BGSEAM ok=1 回读；实况划掉收敛 `reason=system` 回读；
  权限页四景；空态三面；图片驻留逐出相 disk 全集回填（0.9.90 §三 ② 未尽相）；
  Web 对照探针（tests/probe_scroll_perf.mjs 于 Simular Box 跑 100/1000 档回填）。

## 四、bump 与合流

- bump：0.9.90 → 0.9.91、build 117 → 118（ab6e4002）。
- 合流尖（含组版修复）：9200dc33；本报告随收口笔合 main。

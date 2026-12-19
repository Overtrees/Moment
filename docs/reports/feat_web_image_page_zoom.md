# Web 图片页缩放查看 + GIF 播放（feat_web_image_page_zoom）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 任务来源：审计登记项 F-6（audit_full_20261129 §三）——2026-11-26 裁定（图片页双击/捏合缩放 + GIF 播放）当时的适用范围未明示是否含 Web；用户 2026-11-30 裁定明确含 Web，本线落地。
- 基线：main `9a0e252`（0.9.78）；worktree `~/workspace/Moment-web-imgzoom`，分支 `feat/web-image-page-zoom`。未推送、未部署（随组版走）。

## 一、应然口径（与原生 ZoomableImageView 逐项对齐）

| 项 | 原生（MomentImageViews.swift） | Web 本线 |
|---|---|---|
| 默认呈现 | contain 适配（base=min(fit,1)）、大图只缩、小图不放大、区内居中 | 不变：panels.css `.img-page-img` 既有 contain 规则承载，状态机 z=1 时 transform 恒 `none` |
| 双击 | 适配 ↔ 适配×2.5 切换、向点缩放 | 同：相对倍率 1 ↔ 2.5、向点锚定（imgzoom::DOUBLE_TAP_ZOOM） |
| 捏合 | 上限 max(base×4, 1) | 同：相对上限 max(4, 1/base)（z_max 保底式，逐值等价） |
| 平移 | 缩放后可平移、图小于视口居中 | 同：钳制式——某轴图长 ≤ 视口时该轴 t=0，>视口时 \|t\| ≤ (图长−视口)/2 |
| 复位 | 换图/视口变化复位 | 同：set_geometry 对自然尺寸或视口尺寸变化整段复位；再双击回 z=1；离页组件卸载自清 |
| GIF | UIImageView 播 animatedImage | 原图 `<img>` 直呈、浏览器原生播放（见 §三） |

## 二、实现（分工：状态机单点 + 组件只接线）

- **新增 `rust/apps/web/src/imgzoom.rs`**（独立成文件，纯逻辑无 DOM）：ImgZoom 状态机收全部机制——几何（base/z_max/disp 派生）、锚点缩放式、平移钳制、双指捏合会话（起点锚整段映射、不逐帧累积误差）、单指平移、点按链双击判定（时刻/位移窗内二击，不依赖浏览器 dblclick 合成——触摸路径各浏览器合成口径不一，手势整串单入口）、换图/视口变化复位、GIF 判读（is_gif）。单元测试 10 件同文件（见 §五）。
- **main.rs ImagePage 接线**（仅接线，不重算几何）：
  - 量测通道：原 open 打点 eval 扩为几何通道——图就绪回读 naturalWidth/Height + 内容盒 clientWidth/Height 与 boundingRect 原点，resize 时只回视口消息（监听在离页后自摘）。open 打点保持旧口径逐值不变（首个终局消息记 `open name=<全名> nat=WxH/error/none`，F-1 的全名/截断分工不动）。
  - 手势入口：内容盒 onpointerdown/move/up/cancel 四入口（触摸与鼠标同路，client 坐标减内容盒原点入机）；ondragstart 掐鼠标原生图片拖拽。回效 Fx（双击落定）才加过渡类并记 `IMGPAGE zoom in z=` / `zoom reset`；GIF 打开记 `IMGPAGE gif name=`（判读打点）。
  - 呈现：img 的 style 只承载状态机输出的 transform（`style: format!(...)` 表达式形态，§39 F-2 的 `style: "` 字面量棘轮零增长，main.rs 计数仍为 11）。
  - 标题截断块（F-1）位置前移至 hook 之前：纯计算无依赖，原在 hook 之后会因 hook 扩写把 `take(12)` 推出 §39 的 5200 字符段窗（实测 5213），前移后回到 696，三检查点全回窗内、语义逐值不变。
- **panels.css**（全局表落点）：`.img-page-content` 加 `overflow:hidden`（放大不溢出压页头）+ `touch-action:none`（掐浏览器自身捏合缩放/滚动与兼容回声，pointer 整串单入口）；`.img-page-img` 加 `transform-origin:center center`（contain 的 max-width/max-height 不变量原样保留）；新增 `.img-page-content.zoom-anim .img-page-img { transition: transform 0.25s ease; }`（仅双击切换有过渡，连续手势无滞后）。

## 三、GIF 现行行为定因

全链实读：图片页三入口（image 块 BlobMedia、gallery/附件行）的 src 均为原始字节 blob URL 或原 URL，ImagePage 以 `<img src={req.src}>` 直呈，路径上无 canvas/createImageBitmap 光栅化环节——GIF 在浏览器中本就原生播放（现行非静态首帧，无需改活）。本线保证不回退：缩放以 CSS transform 叠加于同一 img（transform 不影响 GIF 播放），§40 断言锁「src 直呈 + 段内无 canvas + is_gif 判读打点」三点，装机/上线后打开 GIF 看 `IMGPAGE gif` 行与动图播放即为终判。

## 四、可开范围

不变：URL 形 image 块、gallery Url 项、附件图片类文件（入口在 blocks.rs，本线未动）；缩放只作用于图片页本体，不扩围。

## 五、断言与验证

- **单元测试**（imgzoom.rs 内 `#[cfg(test)]`，11 件）：base 适配（大图缩/小图不放大/超大图上限保底）、默认 transform none、双击切换与向点锚定（离心点平移量解析值）、平移钳边、捏合倍率与上下钳、pointer 点按链双击（含窗外不触发）、拖移非点按、几何变化复位（同值重喂不打扰）、GIF 判读、量测协议定形解析（geo/view/error/none 四形 + 协议外回 None）。本机以 `rustc --edition 2021 --test` 独立执行（模块纯 std）：**11 passed / 0 failed**；组版冒烟的 cargo test 全量将复跑（含本模块）。
- **verify_rustweb 新增 §40**（脚本尾、§39 后）：锁状态机单点（文件独立、入口各恰一、倍率常量与保底式、默认 none 不变量、测试在位）、ImagePage 接线（四手势入口、几何两路喂入、transform 接线、缩放打点）、GIF 直呈（src 原值、段内无 canvas、is_gif 消费恰一）、CSS 三落点 + contain 不变量。正例：现树单跑 §40 Python 块 **exit 0**；负对照三件（摘 touch-action / 改名 double_tap / src 改非直呈）在副本树上 **均 exit 1、对位变红**。
- **§39 不回退**：F-1 三检查点偏移实测 150/696/1141（窗 5200）；F-2 棘轮 main.rs `style: "` 计数 11（与基线同）。
- **构建与 §8 体积（超门停步，构成账如下）**：RUSTUP_TOOLCHAIN=1.99.0、MOMENT_SQLITE=1 生产口径 build.sh。基线先行复现构建与 0.9.78 生产**逐字同指纹**（moment-web-367f940d9e、4,260,204 B），构建链可复现 proven。预算 4,261,111 B、基线余量 907 B。本线全量构建（指纹 76dcc91e0f，两次构建逐字复现）主 wasm **4,292,289 B，超预算 31,178 B**。按任务纪律停步：不放宽预算、不提交、不部署；全量 verify_rustweb 唯 §8 红、§40 与其余全绿（VERIFY RUSTWEB FAILED 仅因 §8 一行）。
  - 构成账（二分变体实测，逐项对账闭合 32,971 = A 版总增量）：
    | 构成 | 增量 | 测法 |
    |---|---|---|
    | 核心接线（ImgZoom 状态机 + 三信号 + transform 呈现 + zoom-anim 类逻辑） | +7,345 B | 变体 V5（原版 hook、无手势处理器）4,267,549 |
    | 量测通道（eval JS 几何回读 + resize 续报 + 循环消费 + parse_geo_msg 定形解析） | +8,751 B | V4（全 hook、无处理器）4,276,300 − V5 |
    | 手势处理器（onpointerdown/move/up/cancel + ondragstart 五属性） | +15,989 B | 全量 B 4,292,289 − V4 |
    | （已弃）hook 走 serde_json::Value 解析 | +886 B | A 版 4,293,175 − B；已改自产协议定形解析，省下 886 仍超门 |
  - 段级构成（B 对基线）：code +27,248 / data +3,408 / import +864 / name +432 / elem +62 / func +56 / type +15。
  - 已排除项（实测无关）：浮点精度格式化 {:.2}/{:.4}（换 Display 形字节数不变）；serde_json（基线已链入，替换仅省 886）；HashMap（状态机用定长 [Option<Pointer>; 2]、且基线已链 HashMap）。手势子归因（inferred）：基线已用 PointerData + client_coordinates（list.rs ptr_xy），15,989 B 内含 DragData 转换与 pointer_id() 取值（基线未用）及本组件五处监听 glue 的新实例化，未再细分实测。
  - 决策选项（留组版/用户裁）：① §8 预算上调约 32 KB（预算纪律问题，非本线可自决）；② 别处减重约 32 KB 后再并（需独立减重审计）；③ 手势改走 JS 侧（eval 通道内处理 pointer 并回喂状态机）重构输入层——可绕开处理器 glue 大头，但手势逻辑双实现风险高、不推荐。三选未定前本线代码以未提交形态留在 worktree `~/workspace/Moment-web-imgzoom`（分支 feat/web-image-page-zoom），§40 断言与本报告随代码同在；注意 worktree 内 `rust/target` 为指向 release-0978 共享 target 的符号链接，提交时勿纳入。

## 六、装机/上线复验法（随组版）

1. 打开任一大图：默认整图 contain、无自动缩放；双击放大（向点）、再双击复原；双指捏合可超双击倍率至上限、缩小不低于适配态；放大后单指拖移不露白边；旋转/改窗口尺寸后复位适配态。Diag 应见 `IMGPAGE zoom in z=2.50` / `zoom reset` 行。
2. 打开 GIF（附件或 URL）：动图播放，Diag 有 `IMGPAGE gif name=` 行。
3. 小图（小于可用区）：不放大呈现、双击仍可放大查看（base=1 时相对 2.5 倍）。

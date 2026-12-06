# Web 首帧一跳根治（fix/web-firstframe-sync-seed，2026-11-29）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


组版 0.9.73 续行在 tree 对本版 dist 实跑 probe_img_firstframe：
六腿 4 过 2 红——①③⑤ 过；②④ 红（逐节点归因、非探针伪
影，见 release_0.9.73.md §三）。本线根治：只落码 + 本机
自检，不构建 dist 不部署，探针复跑归组版续行。基线本地
main 649cbd4。

## 一、病象（proven，组版续行实跑）

- ④ 回列时 .img-card 内先插入空占位 div.img-cover
  （t≈392ms），约 3ms 后被带 src 的 img.img-cover 替换。
- ② 重进时两媒体面（.atomic / .itc-img-wrap）先插入无
  src 的 img（t≈1208ms），约 9–11ms 后替换为带 src 版。
- 同窗内 ① .atomic-placeholder 零插入、③ 带 src img
  插入 ≥2、⑤ 封面 img 带 src 插入 ≥1 均过。

## 二、根因（代码级，分级）

### proven：咨询点不对称——URL 咨询点不在帧决定点上

两消费点（BlobMedia / CoverImg）的帧由**渲染体**读信号
决定（`media.read()` / `url.read()`），而信号在首帧的值
只来自钩子初始化的一次性快照（`use_signal(|| cached_
media(...))`）；此后唯一写者是 effect。框架源码实证
（dioxus-hooks 0.7.10）：`use_effect` 经 `queue_effect`
在渲染提交后才跑，dioxus-web 又在 diff 过程中流式落
DOM——故信号首帧为空时，空面必然先行提交，effect 的
落定（探查命中 set 或取字节 set）隔一跳才替换。与实
跑形态逐项吻合（空面先行、数 ms 后替换）。

同一次渲染内的判别证据：② 的无 src img 是 BlobMedia
None 支里**带尺寸预留**的那一支——尺寸缓存 `size_for_
fid` 在渲染体内被直读、首帧即命中（故不出 .atomic-
placeholder、① 为零）；而同为进程内缓存的 URL 却未
命中。两缓存的差别只在咨询点：尺寸在渲染体，URL 只
在钩子初值 + effect。**病根 = URL 咨询点错位，不在
缓存本身。**

### proven：排除项（逐项查实）

- 键不匹配：gen 全仓唯一写点 settings.rs:817
  （apply_import，导入时 +1，toast 在其后——预热记录
  与重进种子同为该值）；写读键构造同式 `(fid.to_
  string(), gen)`；缓存无任何删除/淘汰路径。
- fid 漂移：file_id 单点只读 attrs.fileId，写读同源。
- 实例复用：编辑器打开时列表整支卸载、关闭提交点编
  辑器卸载——回列/重进均为全新挂载，无旧实例状态残留
  之路。
- 预热未记录：record_media 在同一异步块内先于 media
  .set 执行，预热两图既已上屏，记录必已写入。

### inferred：初值快照与提交帧分叉的微观机制

钩子初值是作用域**首个渲染遍**的一次性捕获，提交帧
却由渲染体在提交时刻产生；页面过渡的提交任务在一
个任务内连置多个信号（leaving 清除 / selected 清除
/ closing 复位），挂载子树在多遍渲染中成形。初值快
照与提交帧缓存状态一旦分叉，差直接落在首帧。本机
无 dist 构建、不能把分叉钉到单一遍次，故分级
inferred；本修复使首帧不再依赖初值快照（见 §三），
分叉与否不再影响结果——最终以 tree 探针复跑为裁
（§五留账）。

## 三、落点（管线单点，不逐面补丁）

消费点恰二，均在其渲染体收口：

- `blocks.rs` BlobMedia：`media_state` 改为信号值
  `.or_else(|| cached_media(&file_id, *gen.peek()))`
  ——信号为空时以现行 (fid, gen) 同步直查。
- `list.rs` CoverImg：新增 `url_state` 同式派生，
  rsx 改消费 url_state（不再直读信号定帧）。
- `blocks.rs` 缓存单点注释登记咨询点口径。

行为等价面：信号已有值（异步落定、换图保留旧图）
时不咨询、口径一字不变；信号为空且缓存命中 → 首
帧带 src（本修复）；信号为空且未命中（冷载/翻代）
→ 原占位支与 effect 取字节、D-21 闸门/typed/5×
300ms 重试全不动。探针未改：其量法（观察窗内插入
计数 + 逐节点归因）复核无问题，不在本线改判。

## 四、断言账

- verify_rustweb 新 **§37 首帧种子渲染体咨询锁**：
  两段内 `cached_media(&file_id, *gen.peek())` 恰两
  处（种子 + 渲染体）；渲染体咨询位置锁（BlobMedia
  在 let media_state 绑定内、match 之前；CoverImg
  在 let url_state 绑定内、rsx 之前，且 rsx 消费
  url_state、直读信号定帧零残留）。§31/§36 种子锁
  不动、仍绿。
- 负对照实跑：双摘渲染体咨询 → §37 双侧恰红（计数
  1 + 位置/绑定缺失逐项点名）；单摘 CoverImg 侧 →
  只红 CoverImg 侧；还原后全绿。
- 本机对账：基线 174 ✓ / 14 ✗ → 本线 175 ✓ / 14 ✗，
  红集逐字一致（全 dist 缺失类），增量恰 §37 一项。
- `cargo check -p moment-web` 退出 0（仅存量警告）。

## 五、wasm 预估与留账

- wasm 增量预估 ≈ +0.2 KB（两处闭包 + or_else，无
  新依赖/新字符串）——供组版 §8 归因（0.9.73 的
  §8 +3,344 B 超限待裁为既有账，本线增量并入其实
  测即可）。
- **过门条件**：probe_img_firstframe 六腿须在 tree
  对新 dist 实跑全绿（归组版续行）；若 ②④ 仍红，
  则 §二 inferred 分叉说被证伪，下一步应走 Diag 插
  桩实跑（渲染体逐帧记缓存命中/未命中与 gen 实值）
  再定性，不在本线预设。

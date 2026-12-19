# Web 撤销提示弹窗底部实心栏 — 安全区全面排查 + 根治

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：现行

- 案由：用户 2026-12-01 15:25 实报——Web 端撤销提示弹窗（删除后带
  撤销的 toast）弹出时底部出现实心栏，问是否没做好安全区适配。
- 分支：`fix/web-popup-safearea`（基线 main `a1a41963`），落码
  `75e7dac7`；生产部署戳 `31d34a597a` → `7520986879`。
- 结论先行（proven）：**落定态的安全区适配本来就是对的，缺口在
  进场动画**。撤销 toast 静止底距 = `env(safe-area-inset-bottom)
  + 16px`，落定后条体完整浮在安全带之上（双引擎像素剖面均匀、
  无实心栏）；但进场关键帧 `translateY(24px)` 的行程超出了静止
  底距中仅有的 16px 恒定保证间隙，进场初段条底边被推过安全带
  下界——标签页形态（env=0）时出屏 −6.4px、52% 不透明度时距屏
  底仅 5.4px；standalone 形态（env=34）时侵入安全带 6.4px。
  用户看到的「弹出时底部实心栏」即此半透明条体贴底滑入的初段，
  与 2026-11-23 备份确认底表「进场 translateY 位移」定案同型。
  同病的还有外壳两条（更新提示条、看门狗救援条），三面同改。

## 门一 · 复现定因（proven）

机位 Simular Box「main」：iPhone 视口 393×852 + CDP
`Emulation.setSafeAreaInsetsOverride` 注入竖屏 inset
（top 59 / bottom 34），对生产现网（戳 `31d34a597a`）走真实
路径——新档案种子数据、CDP 真实触摸左滑删除种子篇、撤销
toast 出现。

- 落定态（证伪「落定没适配」）：computed `bottom` 随 env 派生
  ——env=34 时 50px、env=0 时 16px；两侧 `max(16px, env)`；玻璃
  底 `rgba(255,255,255,0.84)`。Chromium 与 WebKit 两引擎落定帧
  底部带像素剖面均匀、无实心栏；截图亲眼核（toast 浮置正常）。
  Diag SAFE 行旁证注入值（t=59 / b=34）与量测一致。
- 进场态（定罪）：WAAPI 定格逐帧实测进场 220ms——env=0 时
  t=0 底边间隙 **−6.4px（出屏）**、t=30ms（opacity 0.52）仅
  5.4px；env=34 时 t=0 间隙 27.6px（侵入安全带 6.4px）。机制
  逐值对账：静止底距 `env + 16px` 中只有 16px 是恒定间隙，
  `toastSlideUpBar` 起始 `translateY(24px) scale(0.94)` 的
  24px 行程超出间隙 8px、扣 scale 底边抬升约 1.6px，净侵入
  6.4px——与实测逐值吻合。
- 同病面定位：外壳 `#mn-swupd`、`#mn-rescue-bar`（index.html
  内联）的 `mnSwupdIn` 与 `toastSlideUpBar` 关键帧体逐值同体，
  由 `verify_rustweb.sh` §13(v) 静态锁绑定——修必须两处同改。
  另 `editor.css` 有一份同体 `@keyframes toastSlideUp`，全仓
  零引用（死代码）。

## 门二 · 全面普查（Web 底部浮动面逐面账）

| 面 | 定位/底侧口径 | 进场 | 判读 |
|---|---|---|---|
| 撤销/状态/导出 toast `.backup-toast` | `bottom: env+16px`，两侧 `max(16px, env)` | `toastSlideUpBar` 220ms 上滑 24px | **病面**：行程超恒定间隙（门一） |
| 外壳更新条 `#mn-swupd` | 同上（外壳内联同规格） | `mnSwupdIn` 同体 24px | **同病**（§13(v) 锁同体） |
| 外壳救援条 `#mn-rescue-bar` | 同上 | `mnSwupdIn` 同体 24px | **同病** |
| 备份确认底表 | scrim `inset:0` + `padding-bottom: env+14`，内层再含 env | `sheetIn` 纯淡入（位移已于 2026-11-23 定案去除） | ✓ 无病 |
| 背景底表 / 图文底表 | `bottom: env+14` / `--safe-bottom+14`，内层 padding 含 env | 出场 `.is-closing` translateY(20px) 为原版 closing 口径，opacity 先行（200ms < transform 250ms） | 有意保留，不在本案改动面 |
| 手势提示条 `.gesture-hint` | `env+20` | 无进场动画 | ✓（深色实底为设计形态） |
| 只读横幅 `.storage-readonly-banner` | `env+16` | 无 | ✓ |
| 错误徽章/面板 `.eb-badge/.eb-panel` | `64/108 + env` | 纯淡入 | ✓ |
| 回收操作条 `.recycle-actions` | `env+7`（与原生同规格） | 无 | ✓ |
| 存储阻断面 `.storage-blocked` | `inset:0`，四边 padding `env+24` | `sheetIn` 淡入 | ✓ |
| 救援面板 `#mn-rescue` | 四边 `env+20` | `mnRescueIn` 纯淡入 | ✓ |
| 启动屏 `.splash` / body 底部 padding | 流内随 body flow | — | ✓（总纲：流内随 flow） |

唯一带「进场下行位移」的底部浮动面就是 toast 家族三面。
`slashIn` 的 `translateY(-4px)` 为向上、面板近光标锚定，与
底部带无关。

## 门三 · 根治（共享层单点，行为等价）

改动（`75e7dac7`）：

1. `styles/base.css`：`toastSlideUpBar` 行程 **24px → 12px**。
   12px + scale(0.94) 底边抬升约 1.6px ⇒ 全程底边间隙 ≥
   env + 约 5px：不入安全带、不出屏。220ms 时长 / 弹簧曲线 /
   缩放 / 淡入逐值不变，用户定案保留的上滑形态保留。注释段
   已沉淀改判口径（病因数值、与底表定案的同型关系、探针名）。
2. `index.html`：`mnSwupdIn` 同步 24px → 12px（§13(v) 逐值
   相等锁同改保绿）。
3. `styles/editor.css`：删除零引用死关键帧 `@keyframes
   toastSlideUp` 一行（grep 零残留）。其下 `toastSpin` 与
   base.css 同名同体、editor 份有真实消费方，未动（观察项）。
4. `tokens.css` **未动**——本案不需改共享令牌（`--motion-pop`
   / `--motion-spring` 原样），影响面仅上述三文件。

## 门四 · 探针断言

新探针 `tests/probe_undo_toast_safearea.mjs`（已登记
`run_all_tests.sh` 与 TESTING.md 矩阵）：inset 34/0 两档 ×
三面（撤销 toast 走真实 CDP 触摸删除流；外壳两条按外壳脚本
同法合成挂载、样式取被测页真实级联），WAAPI 定格十帧
{0,10,20,30,45,60,90,130,180,219}ms 逐帧判据：

- (a) 全帧 bottomGap ≥ inset − 0.5（永不出屏/不跌破安全带
  下界）；
- (b) opacity ≥ 0.3 的帧 bottomGap ≥ inset + 8（可见期始终
  退出安全带并留设计间隙）；
- 落定 gap == inset + 16（±0.6）+ computed bottom 对账 +
  文案/撤销钮在场；env=34 落定帧显/隐差分像素校验（带内
  toast 本体零像素）。

**负对照（修复前生产）：12 项 FAIL**，全在 (a)/(b)——toast
min gap 27.6 / −6.4、minVis 35.9 / 1.9；两外壳条 27.5 /
−6.5、35.8 / 1.8；落定类断言全绿。锁的正是进场机制。
**正对照（修复后 dist）：ALL PASS（33 项）**——min gap
39.5–39.6（inset 34）/ 5.5–5.6（inset 0），落定 == inset+16
精确，差分零像素。

量法自纠两笔（如实记账）：① 初版像素判据「带内全幅 == 根
底色」被带内页面内容误红（worstΔ=131），改差分量法；
② 差分在进场早期帧误绿（侵入帧 opacity≈0.13、背后常为近白
卡、差值低于噪声；且定格后 cancel() 会摘除动画使量测失
效）——已删 cancel，像素差分只留落定帧（满不透明、静止底
距回归必被抓），进场期以盒几何为全真相（该面无阴影、绘制
严格限于 border-box），理由写入探针头注。

回归集（box，对修复后 dist 本地服务）：`verify_rustweb.sh`
**ALL PASS**；probe_delete_undo ✓、probe_undo_granularity
✓、probe_swipe_mouse ✓、smoke-rustweb-settings ✓（ERRORS:
none）、probe_recycle_bin ✓、probe_rescue ✓、
probe_sw_update ✓、probe_rescue_safearea（before/after 量
测逐值相同）✓。probe_float_safearea 的 after 侧全绿、
before 侧 13 红——该探针为旧案（两侧公式批）的 before/after
对照探针，其 before 期望写死旧案修复前数值（16/24），而本
次 stage 的 before 基线（main）已含旧案修复（实测 59/83，
与 after 逐值相同）：属 stage 构造口径产物、非本案回归，
全表面 before == after 本身即本案的回归结论。

## 门五 · 部署验证

- 构建：`RUSTUP_TOOLCHAIN=1.99.0 bash build.sh`（项目钉版；
  本机默认 rustc 1.100 构建的 wasm 大约 31KB、会触发 §8 体
  积预算假红，部署构建必须钉版——与 0.9.81 发布记录同口
  径）。MOMENT_SQLITE 默认 1（生产口径，build.sh 定案）。
  产物 wasm 4,235,746 B < §8 预算 4,261,111 B。
- 归档：`archive_release.py` → `releases/7520986879`（净版，
  wasm md5 `7520986879136cc7fe6c63145ca08483`）。
- 部署：`deploy_api.py releases/7520986879 canopies-moment`
  → DEPLOYED（deployment `042ba3dc`，env production）。
- 线上核验：`verify_live.py` 输出 **LIVE == ARCHIVE**（sw
  VERSION 与 wasm md5 逐字一致）；实读线上 index.html——
  `mnSwupdIn` 12px 在位、24px 零残留；CONTEXT.md 现行戳已
  更至 `7520986879`（该行此前停在 `80fc0c1d6d`、与实际上一
  生产戳 `31d34a597a` 脱节，一并更正）。
- 线上复跑（box → 生产）：新探针 **ALL PASS**；
  probe_delete_undo **ALL PASS**（注：该探针写死 headless
  shell 実行体，其取现网时两次 `ERR_EMPTY_RESPONSE`——同探
  针本地服务全绿、改全量 Chrome 后线上全绿，判为 headless
  shell 对线上 CDN 的环境性取数失败、非产品问题）。

## 观察项（不在本案改动面，登记待主线裁）

1. **当前生产无天气 key 注入**：`weather.rs` 运行时读
   `window.__APP_CONFIG__.QWEATHER_API_KEY /
   CAIYUN_API_KEY`，但现网 index.html 与归档净版逐字节一致
   （md5 `12e1427663b5eb926fa0125c59b0b56d`）、sw.js 与胶水
   JS 亦无该标记——即上一生产部署（`31d34a597a`）未走
   0.9.81 记录的 staging 注入步，Web 天气在生产可能处于无
   key 状态（Diag 应有 `WEATHER no api key injected` 行可
   旁证）。本案按「与当前生产同口径」部署净版、未擅自恢复
   注入，待主线裁定。
2. WebKit 无痕式存储下「临时会话」横幅与撤销 toast 同锚底
   部会叠压——两面无叠放协调（门一 WebKit 取证时附带发
   现，非本案面）。
3. `toastSpin` 在 base.css 与 editor.css 各有一份同名同体
   定义，editor 份有真实消费方——未动，留待样式单源收口时
   一并处理。

## 终判留格

本案机制为几何量、与引擎无关，Chromium 口径已锁（负/正对
照 + 线上复跑）；真机 Safari 的工具栏叠加形态无法在 box
建模，**真机终判留格**：用户在 iPhone Safari/standalone 下
删一篇看撤销条进场初段是否还有贴底实心带，为本案最后一
格。

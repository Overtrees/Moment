# Phase 2 瘦身 + 行为锁 W-d 存量转化（2026-12-07）

> 状态：证据层历史记录 · 适用端双端门禁 · 最近核对 2026-12-07
> 结论状态：现行

依据重构方案 Phase 2 与行为锁审计 W-d。本批只动门禁面
与一处 CSS 字重债务，卡块冻结、编辑会话面只读未改。

## 1. 删减账

| 面 | 前 | 后 | 净 |
|---|---:|---:|---:|
| verify_ios.d 11 分片 | 28,593 | 24,978 | −3,615 |
| verify_rustweb.sh | 5,261 | 5,031 | −230 |
| workflow/TESTING/hygiene | — | — | +100 |
| 全批 diff | — | — | +4,457/−8,220，净 −3,763 |

审计目标区间 8,200–10,900 行含探针 harness 共享
（−1,500~2,000）与注释全量压缩，本批可达部分为门禁
合并与 C 档转化，净删 3,763；harness 共享与余注释
排后续批，不冒充达标。

## 2. 转化账

- **iOS census 集合恒等引擎**（01 段首）：约 850 个
  if 块、约 3,400 条登记由 shell 在位/计数锁转
  (源, 模式, 期望) 登记集与实测命中集恒等，模式
  BRE/ERE/定串语义与原 grep 逐字等价，不合逐条打印。
- **构建名单集合恒等 B16-1b**：构建提及 Swift 集 ==
  盘上集、primary 集 == 同集、提及数锚 201 一处登记；
  散布 102 处计数钉与 13 个纯接线块合并删除。
- **PD73 棘轮只降不升**：CNT 存量/帽 895→19、
  PRES 2,359→85、FLOOR 47→1，帽同步降至实测。
  余量为保留有据类（禁区 grep、密钥/指纹/卡块、
  动态清单循环、产物面）。
- **rustweb §38 字重**：阈值锁转令牌表双面恒等 +
  styles/index/src 普查命中集 == 登记集；普查发现
  editor.css `font:600` 简写 3 处债务（旧锁漏 styles），
  已归粗体变量清零、登记集改零容忍。
- **精确计数转集合恒等**：§62 writes_blocked 闸、
  §68 斜杠 act 有序表；跨文件同值转单源提取比对
  （§21 开屏色、§64 长按时长、§49/§50 令牌表）。
- **CI 合并去重**：i18n 深检 CI 单跑核实并由
  verify_gate_hygiene 守顺序不变量；桥清单独立步删
  （判据为 ios [16] 真子集），脚本留 `--live` 人工；
  Diag 普查三处判据维度不同不合，TESTING 登记。
- **附带根治**：rustweb §26 heredoc 缺 PYEOF，
  §27 补丁债整节从未执行，补齐激活并绿（✓216→217）。

## 3. 负对照与验证

- 每类转化负对照恰红后还原：rustweb 7 类（字重、
  §27、开屏色、令牌、闸集、长按、斜杠序）、iOS
  census 12 类（在位/缺席/计数/下限/出现数/跨源/
  任一/段文本/定串/正则/B16 锚/PD73 帽）、CI 去重
  3 类（开关错序/桥步回潮/删开关）。
- verify_rustweb ALL PASS（借主仓 dist，本树未构建）；
  verify_gate_hygiene 全绿；verify_ios_static 见合流
  复跑账；verify_docs 随索引重生成。
- 保留有据锁未动：退役零残留、密钥、卡块、体量帽
  数值、i18n 恒等、工具链禁区、§83/§84/§87/§88。

## 4. 遗留

- ios_static 全量耗时子线实测约 5m50s、合流复跑 7m25s（基线 2m29s）：census
  850 次起 python 重读族文件。引擎常驻/文件缓存排
  后续批，CI 时长敏感时优先。
- 全量 verify_ios（产物/工具链组）待 tree 终判；
  非静态组转化同式、靠判据等价与负对照。
- 探针 harness 共享、余注释压缩、接线锁迁实跑
  （TREE swiftc 范式）为 W-d 后续批。

## 5. 合流账（merge main fd5b2f0，I1 iOS 编辑会话）

冲突 5 文件：DOCS.md（索引重生成，543+147）与
verify_ios.d 四分片 5 处。解法统一：保留 census
集合恒等形式，换入 I1 锁面改判语义——J20-4
slashAnchorX→slashSession 发布单点、B25-U4a-4
slashBlockId=nil→invalidateSlashSession(、EB63-5
sheet 清法→reason:"sheet") 计数 3、FR191-1
EMODEL focusBlockId=nil 计数 2→3、FR191-6 ETEXT
计数 2→1 + ed.focusClaimExhausted( 在位。自动合入
面：03 段 editor_session 新景登记、11 段 TF239-9
改判、l1_manifest editor_session 条目，均保留。
旧符号 slashAnchorX/slashBlockId=nil 在门禁面零残留。
PD73 帽未抬：CNT 19/19、PRES 85/85、FLOOR 1。

验证：verify_ios_static STATIC ALL PASS（1045 ✓，
约 7m51s）；verify_rustweb ALL PASS（217 ✓，借主仓
dist b2f873ae86，本树未构建，借后已删）；verify_docs
全绿。负对照抽验恰红后还原：J20-4 登记回退旧符号
→ census FAIL got 0；FR191-1 计数改回 =2 → census
FAIL got 3。还原后 select 20/25/63/191 全绿。

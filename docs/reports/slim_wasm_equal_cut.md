# Web 等额瘦身（slim/wasm-equal-cut）报告

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/chore_web_wasm_slim.md 取代


用户 2026-11-30 18:14 裁定：Web 回收页上线不抬 §8 预算、先找等额
瘦身（≥19,099 B、目标 ≥22,000 B）再部署。本线基线
feat/web-recycle-bin 尖 68898a23（终态 wasm 4,280,210、超预算
19,099 B）。

## 归因（先量后砍）

节级剖面（现行产物）：code 3,581,744 / data 653,700 / import
21,342。data 节内嵌资产逐项对账（include_str! 全仓清单）：
四样式模块 CSS 171,103 B、editor.js 140,594 B、zh-CN.json
25,519 B。其中对运行时零作用的字节：

| 项 | 冗余 | 字节 |
|---|---|---|
| CSS 四模块注释 /* */（多为中文文档注释） | 级联不消费 | 43,590 |
| zh-CN.json 排版空白（缩进/换行） | 解析不消费 | 2,066 |
| editor.js 注释 | 未动（储备，见下） | ~29,984 |

## 落刀（仅一刀，行为等价）

新增 `rust/apps/web/build.rs`（构建期资产加工，源文件零改动）：

- CSS：字符串感知的状态机剥 /* */ 注释（字符串字面量与转义
  不误伤；每处注释以单个空格替位，保「注释≡记号分隔符」的
  CSS 词法语义），产物落 OUT_DIR；实剥 43,439 B（差额 =
  151 处替位空格）。
- zh-CN.json：serde_json parse → 紧凑重序列化落 OUT_DIR，
  实省 2,066 B（消费方 zh_map 只取解析后映射，逐值等价）。
- main.rs / i18n.rs 的 include_str! 改走 OUT_DIR 副本（源文件
  保留带注释的文档形态，开发者读源不受影响）；Cargo.toml 加
  [build-dependencies] serde_json（既有依赖、无新供应链）。
- verify §2 顺序锁改判：include 形态变更后提取口径随之更新，
  锁本体（四模块齐全 + tokens→base→editor→panels 顺序）不变。

等价对账：剥除器以独立 Python 实现同算法复算，四文件输出与
Rust 实现**逐字节一致**；CSS 注释不参与级联、JSON 空白不参与
解析，为语义等价的构造性依据；运行时由三探针全绿活验兜底。

## 实测账

| 口径 | wasm (B) |
|---|---|
| 预算 WASM_BUDGET（§8，未动） | 4,261,111 |
| 瘦身前（68898a23） | 4,280,210（超 19,099） |
| **瘦身后** | **4,234,698（余量 26,413）** |
| 净省 | **45,512**（目标 ≥22,000，达 2.07 倍） |

dist 总 7,185,419 ≤ DIST_BUDGET 8,105,580 ✓。

储备未用：editor.js 注释 ~29,984 B（需 JS 词法级剥除器，风险
高于 CSS/JSON，本轮额度已足故不动，留作下次整页功能的余量
狩猎面）；回收线弃案（在册集 manifest 派生净负、共用确认底
表收益≈0）未重蹈。

## 验证（全绿）

- verify_rustweb：**ALL PASS**（含 §8、改判 §2、§45 回收页）。
- cargo test（rustc 1.99.0）：moment-web 117 passed、
  moment-core 全绿（62+3+10+3+3）。
- Simular Box 三探针（对瘦身后 dist 实跑）：probe_recycle_bin
  ALL PASS、probe_delete_undo ALL PASS、probe_pin_guide
  ALL PASS——回收页全环与样式呈现（CSS 剥除后）在真浏览器
  （Chromium headless shell / WebKit）下行为不变。

## 部署（追补，2026-11-30）

- 合入 main：07d59f29（verify §45 撞号解：斜杠节留 §45、回收
  节顺延 §46，锁值/判据不动）；已推 origin/main（尖核对一致）。
- 合流后生产构建（main 树）：wasm **4,235,938 B**（含 0.9.85
  Web 侧改动，较瘦身线构建 +1,240），**§8 余量 25,173 B**；
  verify_rustweb ALL PASS、单测全绿（moment-web 118）；三探针
  对合流 dist 在 Simular Box 复跑全绿。
- 生产戳 **31d34a597a**（旧戳 80fc0c1d6d），归档于
  moment-ab/tools/releases/31d34a597a；deploy_api.py 部署
  canopies-moment 成功（28 文件、16 上传）。
- 验活：verify_live **LIVE == ARCHIVE**（线上 sw VERSION 与
  wasm md5 与归档逐字一致）。
- 线上功能探针一格如实记：Box 的 Chromium headless shell 对
  pages.dev 两源（主域与部署子域）均 ERR_EMPTY_RESPONSE
  （同机 curl 200）——Box 出口/无头指纹层面的环境阻塞、非产品
  问题；线上即归档同一构建（字节级一致），其功能面已由本地
  同构建三探针全绿覆盖。真机/WebKit 终判随用户日常使用。

# 行为锁 W-a：现成行为资产入门（2026-12-07）

> 状态：证据层历史记录（波次账）· 适用端双端门禁 ·
> 最近核对 2026-12-07。依据行为锁审计 W-a 规格：
> 无新探针、不碰探针断言本体与产品码。
> 结论状态：现行

## 1. cargo 190 测入门

- CI（`moment-rust-web.yml`）与 `tests/run_all_tests.sh`
  的 cargo 门由默认成员（core+storage 249 测）改
  `cargo test --workspace`：ffi 13 + web 172 +
  storage-worker 5 = 190 测入门，此前 web 测只随
  wasm 构建编译、从不执行。
- 本机实跑结果见 §5 数字账；红测逐个定因不掩盖。

## 2. iOS 64 行为景打标

- `tests/l1_manifest.json` 新增 `ios_scenes`：41
  uitest（`MomentBridgeUITestDriver` catalog）+ 23
  scenarios（`BridgeScenarioRegistry.all`），名单与
  源码注册表逐字对账（64/64，差集空）。
- 打标：level L1/L2/L3 + `ios_tier`
  release-e2e 16（编辑会话/保存/回收/恢复核心固定
  子集）/ nightly 38 / ondemand 10。只打标登记，
  景本体未改；真机桥跑口径不变，不进 CI。

## 3. manifest contract 区分（G13）

- 每探针新增 `lock_contract`：behavior 86 /
  structure 13 / diag 5。structure = 整支以几何/
  computed/挂点为主（safearea、bottom_slot_stack、
  ephemeral_banner 等），diag = 以 Diag 行/决策
  覆盖为主（diag_decision_coverage、dualwatch、
  export_fail_diag 等）。结构/日志探针不计入行为
  覆盖账。原 `contract`（probe/smoke 运行形态）
  不动，消费方零改。

## 4. sweep 收窄 + 密钥扫描

- 新门 `scripts/verify_gate_hygiene.py`（CI +
  run_all 双接）：密钥通用扫描 7 形态（GitHub/
  OpenAI/AWS/私钥块/Slack/通用赋值高熵串）扫全部
  git 跟踪文件，命中只报文件:行与形态名、永不
  打印值；负对照（临时跟踪文件植假 token）恰红。
- 退役残留改登记段内扫：符号→作用域目录登记表，
  词边界匹配，禁全域裸词 sweep（MG167 误伤
  教训）；首批登记 gallery-add-tile、
  mn-splash-edge、install_error_kind 三符号，
  作用域零残留。复审期满一个大版本且有行为
  覆盖后可删登记行。

## 5. 数字账

- `cargo test --workspace` 本机实跑：**430 通过 /
  0 失败 / 1 ignored**（含新入门 ffi 13、web 169、
  storage-worker 5；审计口径 439 含 ignored 与
  doc 测计数差，如实分档）。无红测需定因。
- 密钥扫描：1,323 跟踪文件零命中；负对照恰红
  （exit 1、只报形态名）。
- manifest：探针 104（behavior 86/structure 13/
  diag 5）；iOS 景 64（release-e2e 16/nightly 38/
  ondemand 10），与源码注册表差集空。
- verify_docs 全绿（见提交账）。

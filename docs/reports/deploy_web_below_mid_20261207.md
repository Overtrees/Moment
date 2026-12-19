# Web 部署（2026-12-07）：below-mid 落点批补部署

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-07
> 结论状态：历史证据

块下方空白落点批（`fix_md_below_mid_parity_20261207.md`）补部署上线。
该批 dist（AF `c4bd512014`）此前因出网层拒绝 `Authorization` 头、
连接器未授权而部署被阻断，生产一直停在 p1p3 戳 `f900a221d2`；
本次以 `main` 现行 HEAD 重建补部署，生产戳 **`a878793d7b`**
（前戳 `f900a221d2`，deployment `b9863b4a`）。

## 1. 构建账

- 构建树 = `main` HEAD **3002ead**（浅克隆，工作树干净；
  below-mid 的 Web `editor.js` 与 iOS `gapHotZone`/`boxH` 均已在树内）。
- 口径：`MOMENT_SQLITE=1` 显式传入 + release profile；
  `moment-gen-index --check` 生成门随 build.sh 通过。
- 产物：dist **28 文件 / 7,321,117 B**（干净版）；主 wasm
  **4,404,540 B**，`moment-web.59d5630acb.js`；sw `VERSION =
  a878793d7b`（wasm md5 前 10 位口径）；below-mid 四标记
  （`unitEls`/`unitBids`/`focusBelowUnit`/`unitGapAt`）在 wasm
  内实测命中（editor.js 经 include_str 编入 wasm）。
- 归档：`~/workspace/moment-releases/a878793d7b/`（28 文件，
  干净无 key；仓外归档，不入 git）。

## 2. 门禁账

- `scripts/verify_rustweb.sh`：**ALL PASS**（262 ✓、✗ 计 0）。
  首跑红为环境问题（子进程 PATH 缺 `~/.cargo/bin`、cargo 不在
  位），带 PATH 重跑全绿，非代码红。
- 部署前线上实读：主域 sw `VERSION = f900a221d2`，确认
  below-mid 未上线、补部署确有必要（非重复部署）。

## 3. 部署账

- staging = dist 副本 + 注入线上 `__APP_CONFIG__` 块（**127 B**、
  同锚点 `MN-APP-CONFIG:INJECT`、与现网逐字节同形）；注入双 key
  与仓外 `~/ios-native/weather-keys.json` 逐值一致（只核等值，
  未打印）。注入后 index 74,933 B。
- 部署器走仓内单源 `scripts/deploy_api.py`（本机
  `dynamic_credentials.py` 在位、surrogate 通道可用，与
  below-mid 报告所记阻断环境不同）；直传 canopies-moment
  production：**28 文件、11 增量上传 / 17 已在位**，
  deployment **39eb8d78.canopies-moment.pages.dev**（env
  production）。
- 部署后 staging 销毁；仓库与归档保持无 key 干净版（归档
  index 无 config 赋值）。

## 4. verify_live

| 项 | 证据 | 结论 |
|---|---|---|
| 主域切版 | 主域 `/sw.js` 实读 `VERSION = a878793d7b` | ✓ |
| LIVE == ARCHIVE | 线上 index 与归档 index 去 config 块后逐字节一致（74,933 B 含 config）；其余 26 文件逐个 md5 与 staging 全等（index/`_headers` 除外口径同历史批） | ✓ |
| wasm 实证 | 线上 wasm 4,404,540 B、md5 与归档一致；`unitEls`×3、`focusBelowUnit`×3、`unitGapAt`×2、`unitBids`×10 线上命中 | ✓ |
| config 在位 | 线上首页双 key 字段在位且与仓外 key 文件逐值一致（未打印） | ✓ |

## 5. 环境与替代（不改仓库）

- 本机补装 `clang` 18（SQLite Worker 编 C 侧）与 `blake3`
  （部署器哈希），均为可再生工具链件，未改仓库配置。
- `verify_live` 无独立脚本，以「主域戳实读 + index diff +
  逐文件 md5 + wasm 标记」替代执行，判据与历史批一致。

## 6. 遗留

- iOS 侧 below-mid 代码已在 `main`，但真机点按体感复测仍未做
  （沿 `fix_md_below_mid_parity_20261207.md` 遗留口径）；列表
  内部项间空白点击未覆盖，下一批。
- 本次构建树含 p1p3 之后合入 main 的全部 Web 改动（不止
  below-mid 单批），戳差即全部差异，无夹带口径以 verify
  全绿 + LIVE == ARCHIVE 为据。

## 7. 数据四维交代

- 实时性：部署字节即归档字节（同一次 dist 复制），部署后
  立即抓线上逐值对账。
- 准确性：戳由 wasm md5 派生，与 sw VERSION 双值一致；
  index 差异仅 config 注入块。
- 完整性：28 文件全量核对（26 md5 + index diff + `_headers`
  随部署字段提交）；门禁首跑环境红已定性并复跑全绿。
- 可靠性：部署前后 canonical 双记录（`b9863b4a` →
  `39eb8d78`），可回滚至前戳；staging 用后即毁，密钥未入仓。

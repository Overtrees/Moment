# moment.net 网络契约（二期线 B）

裁定真源 `docs/HOST-API-UPGRADE.md` §2/§4：
独立第五维授权默认关、插件逐项声明精确域名
与方法、外发默认逐次确认、先以 Telegram
连接器打样、Web 不经中继代理转发、CORS
不可达如实标注。判定单源 `net-contract.mjs`（纯函数、无
网络 I/O），用例 `net-conformance.mjs`。
**现行状态（276 合批）：四段开关已翻开，
双端宿主注入 `moment.net.request`，
`capabilities.features.net` 认分段全开；
第五维授权默认关 + 按条目勾选 + 外发逐次
确认仍为真门，授权存储本机账默认空
（设置/扩展面勾选写入），凭据槽认配置
密钥面 `resolveCredential`。** Telegram
连接器维持待发载荷形态，待授权/凭据/
重签名同批升级直发（§8）。

## 1 分段开关（276 合批已翻开）

宿主侧四段，任一关判定恒
`net_feature_disabled`（负对照注入关段
同判）：

| 段 | 含义 |
|---|---|
| `declare` | 解析/呈现 manifest `net` 声明 |
| `confirm` | 确认面接口在位并登记安全面 |
| `transportIos` | iOS URLSession 传输在位 |
| `transportWeb` | Web fetch 传输在位 |

`features.net` 只认 `declare+confirm+本端
传输` 全开；授权与声明不冒充能力（§6）。
开启顺序 declare → confirm → 单端传输 →
另一端传输已走完（276 合批四段同翻，
conformance net 向量双端同判）；同批出包
L1 全绿门不因本契约放宽。

## 2 manifest 权限声明

新增 `net` 数组（≤8 条），逐条目精确声明：

```json
"net": [{
  "host": "api.telegram.org",
  "methods": ["POST"],
  "paths": ["/bot{credential}/sendMessage"],
  "credentialSlot": "telegramBotToken",
  "credentialIn": "path",
  "purpose": "发送频道消息"
}]
```

- `host`：小写精确域名，禁通配、IP 字面量、
  `localhost` 与 `.local/.internal/.home/
  .lan/.intranet/.corp` 后缀（防 SSRF）。
- `methods`：`GET/POST/PUT/PATCH/DELETE`
  子集；`paths`：绝对路径模板 ≤8 条，禁
  `..`/空段/查询串，前缀通配只许末段 `/*`。
- `credentialSlot`+`credentialIn` 成对出现
  或同缺；`credentialIn` ∈ `bearer|header|
  path`，`header` 须另给 `credentialHeader`
  且不得为 Authorization/Cookie/Host；
  `path` 时每条路径恰含一处 `{credential}`
  占位（可在段内，如 `bot{credential}`），
  其余占位不开放。槽名只引用配置与密钥面
  （二期线 A）的句柄，明文永不进 manifest、
  脚本、预览与日志。
- `purpose` 必填 ≤120 字，安装页与确认面
  原样呈现；`redirects` 可选 `none`（默认）
  /`same-host`。
- legacy `network` 域名数组只作展示镜像：
  与 `net` 同在须同集（不一致拒装），单独
  在位不构成任何网络授权（现行包行为不变）。
- 签名载荷追加规范段 `\nnet2:<逐条目规范
  JSON 排序连接>`，段序 ui/net/share/cfg/
  icon/net2，net2 在 icon 段之后、尾换行
  之前；无声明不占位，旧包验签不变。带
  `net` 声明的包在旧宿主验签必拒
  （fail-closed，不静默忽略声明放行）。
  作者工具与双端验签已同批加段。
- 索引条目镜像 `net` 声明，条目与 manifest
  不一致拒装（同现行全字段对账口径）。
- 第五维授权按条目勾选，绑条目键（host+
  methods+paths+凭据槽/注入方式+redirects）；
  更新包改任一字段键即变，旧授权不沿用，
  安装/更新确认页须显权限 diff 并重勾。

## 3 宿主 API 面

同步语义同 `moment.call`（插件面冻结对象
加性扩展，分段全开才注入）：

```js
moment.net.request({
  host, method, path,       // path 传声明模板原文
  query?,                   // {string: string}
  headers?,                 // 仅 Accept/Content-Type/
                            // Accept-Language
  body?,                    // string 或 JSON 值
  credentialSlot?,          // 须与声明条目一致
}) // -> {status, headers:{"content-type"}, bodyText}
```

- 宿主拼 URL：`https://<host>:443<path>`，
  凭据按声明注入（bearer 头/指定头/路径占位
  替换）；插件传具体 token 路径、Authorization
  等凭据头、query 夹带 token/key 类键，一律拒。
- HTTP 4xx/5xx 不抛错，原样回 `status` 与
  `bodyText`；仅契约/传输错误抛 `Error` 带
  `error.code`（§6 码表）。回包头只回
  content-type，Set-Cookie 等永不回插件。
- 上限双端同值：请求/响应体各 256KiB
  （超限回码不截断冒充成功）、单请求超时
  15s、单次运行 ≤20 请求；网络等待与确认
  等待不计 5s 执行超时（同 confirm 口径），
  单并发闸与超时持久停用口径不变。
- 不入离线队列：外发不预授权，队列/后台/
  定时运行调用恒 `net_confirmation_
  unavailable`（跳过或延前台由调度面决定）。

## 4 授权判定（单源）

`authorizeNetRequest` 为双端唯一判定点，
传输层只消费 `outcome:"allow"`，不得另立
放行路。判定序：分段开关 → 声明校验 →
请求形态（域/方法/路径模板/凭据槽/头/
query/正文上限）→ 第五维授权（总开关默认
关 + 条目勾选）→ 确认策略。回
`allow|confirm|deny(+code)`；`confirm`
须经 §5 确认面逐次确认，拒绝回
`net_confirmation_declined` 不自动重试。
确认策略默认 `always`（逐次）；用户对某
条目显式改设 `granted` 后前台免逐次，
后台仍恒拒。凭据存在性在确认前核（只查
有无不读值），缺失回
`net_credential_missing` 不让用户白确认。

## 5 确认面接口

宿主原生渲染，入参即判定回的 `preview`
（`buildConfirmationPreview` 单源构造）：
插件名、host、method、打码路径
（`{credential}`→`•••`）、query 键名、
purpose、凭据槽名、正文预览（截 500 字
并明示截断）与字节数。明文凭据、query 值
永不进预览。接口形：

```
confirmNetRequest(preview) -> Promise<boolean>
```

- 安全面 id 双端同值 `moment.safety.
  net-confirm`，登记安全面注册表，界面
  操控永不可驱动（同安装/配对/吊销面）。
- 等待上限 180s、单次运行 ≤20 次，超时/
  无呈现面回 false；等待不计执行超时。
- 确认面文案五语走 lang 单源（落码批），
  本契约不预置文案键。

## 6 capabilities 与错误码

capabilities 加性扩展（双端同形，缺面回
false/空集不缺键）：`grants.net`（第五维
总开关）、`net{declared, grantedHosts,
confirmPolicy, transport, cors, limits}`；
Web `transport:"browser-fetch"`、
`cors:"browser"`，iOS
`transport:"urlsession"`、`cors:null`。
形态由 `netCapability` 单源构造。

错误码登记（双端同名，插件信封透传）：
`net_feature_disabled`、`net_not_declared`、
`net_not_granted`、`net_confirmation_
declined`、`net_confirmation_unavailable`、
`net_invalid_request`、`net_host_blocked`、
`net_redirect_blocked`、
`net_credential_missing`、`net_quota_
exceeded`、`net_request_too_large`、
`net_response_too_large`、`net_timeout`、
`net_transport_failed`、
`net_cors_unreachable`（Web 专有形态，
iOS 不回此码）。

## 7 传输层要求（落码批判据）

- HTTPS-only、443、系统 TLS 校验不降级；
  重定向默认不跟随回 3xx 本体，声明
  `same-host` 才跟随同域同法 ≤3 跳，换域/
  降 http/userinfo/非 443 恒
  `net_redirect_blocked`（`validateRedirect`
  单源判定）；跟随跳凭据按声明重注入，
  不透传上一跳响应头。
- iOS：URLSession，解析地址须为公网
  （私网/环回/链路本地拒 `net_host_
  blocked`），无 cookie 存储、禁用缓存；
  DNS 重绑定残余风险在落码批以解析校验
  时点与连接复用策略如实登记。
- Web：`fetch` 直连不经中继，`mode:"cors"`、
  `credentials:"omit"`、`redirect:"manual"`、
  `referrerPolicy:"no-referrer"`、
  `cache:"no-store"`；跨源被拒回
  `net_cors_unreachable` 如实标注，不代理
  绕过。浏览器 manual 重定向回
  opaqueredirect（Location 不可读）：不跟随
  亦不冒充 3xx 本体，回
  `net_redirect_blocked`（iOS 回 3xx 本体/
  same-host 跟随，形态差异如实标注）。
  Worker 内 `fetch` 仍禁用，网络只经宿主
  消息通道。
- Diag 决策行：`net_decision`/`net_result`
  带 `src=plugin:<id>`、host、method、
  outcome/code、status、耗时；不记正文、
  query 值与凭据。导出可见级。
- 数据四维：实时性认单请求回执不缓存；
  准确性认声明∩授权判定单源；完整性正文
  超限回码不截断；可靠性超时/失败如实回
  码不假成功、不自动重试外发。

## 8 Telegram 打样与集成清单

打样声明见 §2；现行
`telegram-channel.mplugin` 维持待发载荷
形态，传输段开启批才升级直发：manifest
加 `net` 声明 + legacy `network` 镜像、
重签名、索引条目同步，脚本改
`moment.net.request` 并先探
`capabilities.features.net`，不可用回落
待发载荷不冒充已发。

双端宿主集成清单（276 合批核销）：manifest
解析与声明校验镜像 ✓、签名段三方（iOS/
Web/作者工具）同式 ✓、索引对账 `net`
字段 ✓、第五维授权存储（本机账默认空，
双端同形）✓ 与安装确认呈现（双端逐条目
明示 ✓，安装确认只明示不代勾）、授权勾
选 UI（双端插件详情 net 段总开关+逐条
目，安全面 moment.safety.net-grant）✓、
确认面原生渲染
与安全面登记 ✓、capabilities 加性面 ✓、
传输层 §7 ✓、Diag 决策行 ✓、conformance
同向量（Web 实跑 + iOS 静态对账）✓。
`net-conformance.mjs` 进 CI bridge 面。
未闭：免逐次确认改设 UI（policy 写者，
capabilities confirmPolicy 恒 always）、
Telegram 直发升级（授权+凭据+重签名同
批）、真机/生产域真外发终判（须用户真机
勾选+逐次确认）。

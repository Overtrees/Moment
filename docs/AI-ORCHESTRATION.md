# AI 编排层契约（意图 → 工具链）

2026-12-26 立项打样。编排层跑在 AI 链接侧
（任意 MCP 客户端）；插件做确定性骨架，AI 做
自然语言生成与填充。宿主 AI 面（`moment.ai`）已随 276 合批落地
（独立授权默认关、端侧无可用诚实回码、
BYOK 注入认配置密钥面），裁定口径以
`docs/HOST-API-UPGRADE.md` §2/§5 为真源，
规格见 `bridge/contract/PHASE3.md` §5。

## 契约

1. 意图解析：AI 把一句话拆为场景 + 参数
   （写日记/写文案/排版/运维/发布）。
2. 骨架先行：先跑对应官方插件拿确定性落点
   （篇 id + 结构骨架），不即兴造结构。
3. 内容填充：AI 经正文写工具逐块填充
   （notes_create/editor_insert_block/
   editor_update_block/notes_batch），写面强制
   加密帧、快照先行、docHash 乐观并发。
4. 确认门：删除/发布类动作的确认口径认
   `docs/HOST-API-UPGRADE.md` §2，不静默执行。
5. 回报：结果附篇 id、块数、未完成项；
   失败如实回错误码，不假成功。

## 三场景打样（官方插件，索引件数以 `bridge/plugins/index.json` 实读为准）

- 今日日记 diary-today：确保今日篇存在
  （同日幂等），AI 续写正文。
- 文案草稿 copywriting-draft：标题/钩子/
  正文/行动号召/标签骨架，AI 填充。
- 排版模板 layout-template：标题层级/引用/
  提示/列表搭配骨架，AI 按骨架落块。

## 边界

- 定时触发认宿主触发声明调度（276 已落地，
  规格 `bridge/contract/PHASE3.md`）与快捷
  指令自动化 + 指令排队两路，编排层不自建
  调度器；后台预授权边界认 HOST §2。
- 社交发布逐平台接入，盘点见
  docs/SOCIAL-PLATFORMS.md；确认门与权限
  口径认 `docs/HOST-API-UPGRADE.md` §2，
  本册不复述。

## 连接器插件形态（内容工作流拓展）

逐平台一插件，生态联动。声明、网络代理与
凭据面已随 276 合批落地，现行口径与规格
不在本册复述：

- 裁定口径：`docs/HOST-API-UPGRADE.md` §2/§4
  （网络第五维授权、密钥句柄、后台预授权）。
- 规格：`bridge/contract/NET.md`（`moment.net`
  声明与传输）、`bridge/contract/WEB-HOST.md`
  二期配置节（配置与密钥面）。
- 现行形态：连接器插件只回待发载荷或拉起
  系统分享，不直发；逐平台直发待该平台
  授权、凭据与重签名同批（如 Telegram），
  不冒充已直发。首个打样为微博发布准备
  插件（国内现在能接首选，见
  docs/SOCIAL-PLATFORMS.md）。
- 定时发布认触发调度与指令排队，外发
  预授权边界认 HOST §2。

## 模板/风格插件形态

- 模板插件：确定性骨架（排版模板为打样），
  声明仅 notes_create，骨架即产品。
- 风格插件：文案风格包（语气/结构/标签
  习惯）以骨架+提示词段形态入插件，AI
  填充时消费；风格不进 App 内置。
- 两者均走官方/第三方同索引与签名口径，
  权限认 HOST §2，与连接器插件同生态。

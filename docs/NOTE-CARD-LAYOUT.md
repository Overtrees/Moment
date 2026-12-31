# 首页笔记卡样式（noteCardLayout v1）

2026-12-31 美观插件扩围：照 cardLayout
（docs/CARD-LAYOUT.md）纯数据声明，app
侧定骨架，样式增改走插件声明；首页笔记
卡（行卡/方文卡/方图卡，回收页同卡面
同认）只认宿主令牌渲染，不带裸颜色/字体/
尺寸，深浅色五语跟随宿主。新建卡非笔记
卡、不认本样式。

## 骨架（宿主硬编码）

- 卡面构成宿主拥有：封面/标题/标签/meta
  槽位序、锁定遮蔽、折叠展开钮、点按/左滑/
  长按多选全宿主，插件不参与判别与手势。
- 无样式插件/未选/停用/卸载/坏声明 →
  默认骨架逐像素不变；仅安装不生效，实际
  生效只认选择键所指且已装、启用、声明
  有效的件（多件已装未选恒默认），详情
  提示/首页卡面双面同认此派生单点；停用/
  卸载/失效回落默认，重新启用恢复所选。
- 选择存宿主设置
  `moment.noteCardStyle.selectedPluginId.v1`
  （双端同字面），不写笔记数据；选择面在
  样式插件详情宿主注入段（预览+设为当前/
  恢复默认），扩展面无独立行/子页。
- 滚动零解析：iOS 生效样式由
  NoteCardStyleStore 缓存为值（已装集/选择
  变更才重派生），Web 容器令牌类在首页根
  渲染单点派生一次（已装账+选择键原文作
  缓存键），逐卡零解析零存储读守帧线。

## 声明（manifest.noteCardLayout，纯数据无脚本）

单样式无变体表：

```json
{"version":1,"radius":"m","density":"compact",
 "coverRatio":"2.4","meta":"hidden",
 "titleLines":2,"pinPosition":"corner"}
```

| 字段 | 值域 | 缺省（现行卡面） |
|---|---|---|
| radius | s / m / l | l |
| density | compact / regular / roomy | regular |
| coverRatio | 2.4 / 16:9 / 1:1 | 16:9 |
| meta | show / hidden | show |
| titleLines | 数字 1 / 2 / 3（字符串拒） | 面别现行 |
| pinPosition | leading / trailing / corner / hidden | leading |

- radius 面别映射：行卡 s10/m22/l32，
  方卡 s12/m20/l26（l 为现行值）。
- density 只认体垫：行文卡垫、行图卡文区
  垫、方卡垫、方图卡文区垫，regular 逐值
  现行，compact 收、roomy 放（双端同表）。
- coverRatio 只认行图卡封面比例；方图卡
  封面填余高（整卡 1/1 与文区下限账不
  变），不认此令牌。
- meta=hidden：时间/摘要/锁定骨架整行不
  渲染；展开/收起钮为功能面恒留。
- titleLines 缺省认面别现行（行卡 1/方文
  卡 3/方图卡 1，归一值 0）；声明 1|2|3
  统一各面标题行数上限。
- pinPosition：leading 现行位（标题前；
  图文卡现行无点、leading 仍不显），
  trailing 标题行尾（图文卡亦显），corner
  卡右上角圆点，hidden 不显。圆点装饰性、
  无障碍隐藏，置顶语义不靠圆点承载。

## 签名与工具

- `noteCardLayout` 在位时签名载荷在 cardL
  后追加 `\nnoteL:<sha256(规范 JSON)>`
  （绑定全量含未知字段，新词自动入绑）。
- 作者工具严格校验值域（validate 拒未知
  键/令牌、titleLines 非数字 1|2|3、
  version 只认 1）；宿主宽容降级：未知
  version/非对象整表默认，未知令牌逐字段
  回缺省、未知字段忽略，永不拒包不白屏。
- 索引条目镜像 noteCardLayout（publish
  镜像面产出、conformance 规范 JSON 对账，
  一侧缺席即漂移）；样式声明不扩权限，
  不进 permissionDiff，更新走索引独立发布。
- conformance 向量：
  `bridge/contract/note-card-layout-vectors.json`
  （11 格：六词全值域+未知降级+坏版本），
  宿主宽容参考解析与工具严格面同判，
  iOS/Web 宿主同向量口径。

## 官方件（2026-12-31 首批三件）

默认骨架不装插件即现行形。三件只声明
noteCardLayout（+configLayout 说明段），
详情里设为当前才生效，停用即回落默认：

- 首页样式·紧凑：radius m、density
  compact、coverRatio 2.4、meta hidden、
  titleLines 1、pinPosition hidden。
- 首页样式·舒展：radius l、density
  roomy、coverRatio 16:9、meta show、
  titleLines 2、pinPosition trailing。
- 首页样式·方图：radius s、density
  regular、coverRatio 1:1、meta show、
  titleLines 3、pinPosition corner。

各件新钥签名、私钥丢弃，索引
version/sha256/publicKey/updatedAt 同步；
换钥更新须全量确认、不沿用旧授权静默更新。
真机安装待宿主解释器汇合后验。

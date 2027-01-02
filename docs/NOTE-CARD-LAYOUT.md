# 首页笔记卡样式（noteCardLayout v1）

2026-12-31 美观插件扩围。公共规矩见
[STYLE-DECLARATION.md](./STYLE-DECLARATION.md)，
本册只留首页卡面差异：首页笔记卡（行卡/方文卡/
方图卡，回收页同卡面同认）；新建卡非笔记卡、
不认本样式。

## 骨架差异（宿主硬编码）

- 卡面构成宿主拥有：封面/标题/标签/meta
  槽位序、锁定遮蔽、折叠展开钮、点按/左滑/
  长按多选全宿主，插件不参与判别与手势。
- 详情提示/首页卡面双面同认选择派生单点。
- 滚动零解析：iOS 生效样式由
  NoteCardStyleStore 缓存为值（已装集/选择
  变更才重派生），Web 容器令牌类在首页根
  渲染单点派生一次（已装账+选择键原文作
  缓存键），逐卡零解析零存储读守帧线。

## 声明（manifest.noteCardLayout）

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

## 签名与工具差异

- 签名段在 cardL 后追加（段名见公共模板登记表）。
- version 只认 1；作者工具严拒 titleLines
  非数字 1|2|3。
- 向量覆盖：11 格（六词全值域+未知降级+坏版本），
  iOS/Web 宿主同向量口径。

## 官方件（2026-12-31 首批三件）

默认骨架不装插件即现行形。三件只声明
noteCardLayout（+configLayout 说明段）：

- 首页样式·紧凑：radius m、density
  compact、coverRatio 2.4、meta hidden、
  titleLines 1、pinPosition hidden。
- 首页样式·舒展：radius l、density
  roomy、coverRatio 16:9、meta show、
  titleLines 2、pinPosition trailing。
- 首页样式·方图：radius s、density
  regular、coverRatio 1:1、meta show、
  titleLines 3、pinPosition corner。

真机安装待宿主解释器汇合后验。

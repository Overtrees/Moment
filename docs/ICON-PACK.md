# 图标包（iconPack v1）

2026-12-31 美观插件扩围线 5/6：插件按语义槽位
替换 SF Symbol 与 tint 档，宿主渲染；不收 SVG/
路径/裸色值，插件不能自绘图标。公共规矩见
[STYLE-DECLARATION.md](./STYLE-DECLARATION.md)，
本册只留图标差异。

## 声明（manifest.iconPack）

```json
{"version":1,"slots":{
  "search":{"symbol":"magnifyingglass.circle.fill","tint":"connector"},
  "pin":{"symbol":"pin.fill","tint":"create"}}}
```

- `version` 只认 1；`slots` 1..30 条，键只认下表 30 个语义槽位。
- 每槽只认 `symbol`（必填）与 `tint`（可选）两键。
- `symbol` 为 SF Symbol 名：小写字母起、段以 `.` 分隔、段内小写
  字母/数字、全长 ≤64（如 `rectangle.split.2x1`）。不收 SVG、
  路径数据、URL、emoji 或大写名。
- `tint` 只认宿主档位 `ops`/`diag`/`create`/`connector`/`neutral`
  （认 IconCategory/--icon-* 令牌随深浅翻转，不带裸色值）；缺省
  不改宿主语义色，显式 `neutral` 认次级色档。
- 未声明的槽位恒宿主默认符号与语义色，逐像素不变。

## 槽位表（30 槽，宿主默认符号）

| 槽位 | 默认 SF Symbol | 槽位 | 默认 SF Symbol |
|---|---|---|---|
| search | magnifyingglass | tag | number |
| pin | pin | calendar | calendar |
| unpin | pin.slash | bell | bell |
| edit | pencil | globe | globe |
| share | square.and.arrow.up | palette | paintpalette |
| import | square.and.arrow.down | plugin | puzzlepiece.extension.fill |
| photo | photo | guide | lightbulb |
| gallery | photo.on.rectangle.angled | backup | archivebox |
| camera | camera | weather | cloud.sun |
| music | music.note | columns | rectangle.split.2x1 |
| video | play.rectangle | checklist | checklist |
| link | link | quote | quote.opening |
| attach | paperclip | table | tablecells |
| note | note.text | formula | function |
| undo | arrow.uturn.backward | redo | arrow.uturn.forward |

## 禁替换面（锁/权限/危险）

- 锁、解锁、Face ID/Touch ID、权限盾、删除、警告、错误、确认
  等安全与危险语义不设槽位：`lock`/`unlock`/`faceId`/`touchId`/
  `permission`/`shield`/`danger`/`delete`/`trash`/`warning`/
  `error`/`confirm` 不是合法槽位键，声明即工具严拒、宿主丢弃。
- 也不许把普通槽位换成安全/危险字形冒充：`symbol` 以 `lock`、
  `trash`、`exclamationmark`、`xmark.octagon`、`shield`、
  `faceid`、`touchid` 起头（整名或点分段前缀）一律拒/丢弃。
- 权限四层字形、笔记锁定面、删除/危险钮、callout 警告族恒
  宿主硬编码，不认 iconPack。

## 宿主渲染与回落差异

- iOS：符号替换认 `Icons` 单源——30 槽对应常量改认生效声明
  派生，全部既有消费面同认；声明符号在系统不存在
  （`UIImage(systemName:)` 无此名）逐槽回落默认符号，不显空白。
  tint 档认槽位组件 `SlotIcon` 与详情预览全槽渲染；其余面颜色
  恒宿主语义色，不被插件改色（防危险/状态色误导）。
- Web：主面认 Rust `icon_pack` 生效派生（选择键+已装账同
  cardLayout 口径），`Icon` 单源按槽位换宿主字形并认 tint 档；
  声明符号无宿主字形映射时回落该槽默认字形（tint 仍生效）。
  插件只给 SF Symbol 名，字形路径恒宿主自有，不收插件 SVG。
- 详情宿主注入段（预览 30 槽+设为当前/恢复默认）双端同构，
  商店未装不可选。

## 签名与工具差异

- 签名段序 ui/net/share/cfg/cfgL/cardL/iconP/
  att/p3/icon/net2（段名见公共模板登记表）。
- 作者工具严拒未知槽位/禁替换槽/危险字形/坏
  symbol/坏 tint/超限；宿主坏槽逐槽丢弃、坏
  tint 回不改色（余同公共模板）。
- 索引镜像 iconPack/configLayout；向量 iOS/Web
  宿主同判。

## 官方件

- 图标包·实心（`app.moment.official.icon-pack-filled`）：30 槽
  实心变体+tint 档。
- 图标包·描线（`app.moment.official.icon-pack-outline`）：30 槽
  描线变体+tint 档。
- 两件纯声明（只读 notes_list 占位不调用，同卡片样式件口径）。

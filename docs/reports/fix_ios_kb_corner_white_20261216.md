# iOS 键盘白角复发根治（2026-12-16）

用户真机（1.3.7）：首页搜索、天气 key 两面键盘本体左右上角两侧白色背景。编辑页达标（自然基准）。

## 白区几何判清

白区为键盘圆角外侧三角区（圆角外、键盘矩形内），非键盘本体顶角内：模拟器同象复现（run 49693977508，搜索/天气浅色 y=1678 左右缘 (255,255,255)、键盘内 (225,227,232)、页底 (218,227,240)）。

## 定因（判别实验，严格 27.2）

- 容器/underlay 帧账（run 49687903050 dump）：容器与 underlay 皆 402x874 bottom=874，未被键盘收缩——「underlay 未覆盖键盘区」证伪。
- 全关键盘适配层对照（run 49696860650，search-off：升起前关涂色、删 underlay、清祖先/窗底色）：角区仍 (255,255,255)——涂色机器与 underlay 旧位皆非根因层，亦非治层。
- 纯 UIKit 对照（run 49700096036，蓝底模态 UITextField 键盘真升起 402x328@546）：角区 (0,136,255)=底色，键盘内半透明合成 (183,214,244)——系统自适应基线正常，半透明合成认绘制面。
- 红底判别（run 49703103468，窗根视图背部满幅红 UIView）：搜索角区 (255,0,0) 红——角区透窗根视图背部的 UIKit 绘制面；SwiftUI T.bg 色层与容器内 underlay 不在远程键盘 backdrop 采样面内，故旧 underlay 位角区回落白。
- 上一轮变体实证 underlay 在窗根视图背部时角=页底，生产落位却在容器内——落位与实证不一致即复发根因。

结论：远程键盘 backdrop 只采样窗根视图层级内的 UIKit 绘制面。根治=满幅背景延展单层移至窗根视图背部，键盘玻璃半透明合成与角区透出全走系统行为；删涂色机器，不叠补丁。

## 修复

- `MomentStatusBarRoot.swift`（594→398 行，净删约 200 行）：删 paintKeyboardWindow 私有类名遍历涂透明、scheduleKbRepaint 落定重涂、祖先链逐层涂色、容器内 underlay、host.onLayout 重涂接线；新增 viewDidMoveToWindow 窗根背部 underlay 单层（T.bgUI 动态色、autoresizing、Diag `APP kb underlay root-back`）；KBDIAG 保留改 didShow 触发。
- KBW 锁改判（血统注）：KBW-4 窗根背部 underlay、KBW-5 禁键盘窗涂色、KBW-6 禁祖先链、KBW-7 禁容器内 underlay、KBW-8 判别景注册、KBW-9 KBDIAG didShow；本地 KBW python 段实跑 `KBW OK`。

## 过度适配审计

| 层 | 引入原因 | 删后后果（判别实证） | 去留 |
|---|---|---|---|
| paintKeyboardWindow 私有类名遍历涂透明 | 12-11 白角采样涂色演进 | off 对照角区同白；plain 开/关同蓝 | 整删 |
| scheduleKbRepaint 落定重涂+节流+settle | 12-15 深→浅残留深色条（采样时代） | 采样已退役，重涂对象不存在 | 整删 |
| 祖先链逐层 T.bgUI 涂色 | P2 容器收缩露祖先白 | backgroundColor 非绘制面、backdrop 不采样 | 整删（容器底单行保留供带区采样） |
| 容器内 underlay | 12-15 变体实证误落位 | 不在采样面，角区同白 | 删旧位，移窗根背部单层 |
| KBDIAG | 真机日志定位白层归属 | 纯诊断不改行为 | 保留（didShow 触发） |
| SearchFocusGate verify/retry（线 A 面） | 搜索久置弹不出键盘 | 本线未动，归线 A 单账化 | 本线不删（跨线登记） |
| dismissKeyboardForSurface（弹窗面） | 输入态弹窗收键盘裁定 | 本线未动 | 保留（用户裁定面） |

收敛后键盘角区机制只剩：窗根背部满幅 underlay 一层 + 系统半透明合成。背景满幅延展走 UIKit 绘制面，SwiftUI T.bg 继续供页面视觉底色（两面同值 T.bgUI/T.bg 单源）。

## 系统基线证据

- plain UIKit 蓝底：角=底色、键盘内半透明合成——系统基线。
- 编辑页真机达标：编辑承载为 UIKit push 承载、背景面为 UIKit 绘制（MemoBackground veilView 等），在 backdrop 采样面内——与定因一致。
- 官方口径：键盘为半透明玻璃/backdrop，采样其下内容自适应；背景延展须落绘制面（上一轮报告同账）。

## 覆盖账

| 面 | 证据层级 | 结果 |
|---|---|---|
| 首页搜索竖屏浅/深 | 模拟器严格 27.2 像素 | 待修复后 run |
| 天气 key 竖屏浅/深 | 模拟器严格 27.2 像素 | 待修复后 run |
| 首页搜索横屏 | 模拟器矩阵像素 | 待修复后 run |
| 天气 key 横屏 | 模拟器矩阵像素 | 待修复后 run |
| Duo 折叠/展开搜索+天气 | 模拟器矩阵（iPhone Duo iOS 27.2 在设备表） | 待修复后 run |
| 编辑页 | 真机已达标（12-15）+ kb-paint-appearance 景 | 修复后景复跑 |
| 标题/链接表单/斜杠/原子面板/音乐 URL | 同根 underlay 覆盖，代码层同账 | 未逐面模拟器验，登记 |
| 真机终判 | 用户 | 未报，不记通过 |

## 未验/真机日志需求

真机复现后回传 Diag 日志：看 `APP kb underlay root-back`（underlay 在位帧）与 `KBDIAG begin` 段（firstResponder、窗账 underlay 帧/bg、键盘容器帧）。若角区仍白，KBDIAG 窗账可判 underlay 是否被其他层盖住。

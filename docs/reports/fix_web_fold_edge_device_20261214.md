# Web 首页折叠钮真机黑边仍厚根治（2026-12-14 线 W）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

用户真机图（浅色「▲ 收起」）：描边明显粗于卡面与标签胶囊，与线 P 验证图不一致，问是否落码到位。

## 是否落码到位

落码与部署到位：生产 sw.js VERSION 实测 `1b883a6a6b`（含线 P 0.5px）。
不一致在验证口径：线 P 夹具桌面 WebKit DSF3 computed 0.333px、
整图缩小判读，未放大对比卡内白底上的边缘合成栈。

## 根因（逐值账）

- 卡面 .list-item：border 0.5px content alpha .16 + --glass-shadow
  （内描边 0.5px .16 + 底缘暗线 + 卡影），在大圆角、蓝灰底上读作细。
- 标签 .glass-tag：border 0.5px control alpha .20，**无 shadow**，单层。
- 展开钮 .expand-btn（修复前）：border 0.5px control .20 **再叠**
  --glass-shadow 全栈，且坐在卡面白底上——border+内描边+底缘暗线
  +卡影在 DSF3 下合成约 3 设备像素暗带，故仍厚。线 P 只把首层
  1px→0.5px，未去第二层。

## 根治

.expand-btn 移出 --glass-shadow 分组规则，与 .glass-tag 逐值同栈
（0.5px control border 单层定界，浅 .20/深 .24）。其余玻璃面
（卡面/搜索/标题胶囊等在根底或滚动内容上）shadow 组不变。

## 锁与验证

- verify_rustweb §108 扩锁：展开钮不在 shadow 组（负对照）+
  1px 玻璃边零残留；断言本体单跑 PASS。
- 真实 tokens+base 夹具 WebKit DSF3 computed：展开钮与标签同值
  border 0.333px、shadow none（浅 rgba(0,0,0,.2)/深
  rgba(255,255,255,.24)）；卡面 border .16+shadow 不变。
- 放大截图：~/workspace/your_files/web-fold-edge-device/
  fold-{light,dark}{,-zoom}.png，展开钮边缘与标签同细。
- 未闭：合流重部署后生产域+真机 Safari 终判未报；整档
  verify_rustweb 靠合流跑。

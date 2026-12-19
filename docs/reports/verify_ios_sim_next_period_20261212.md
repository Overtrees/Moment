# iOS 下期模拟器补验三项（2026-12-12）

状态：证据 · 待合入；真机终判未报。基线 main e1f8c450（1.1.0/172），分支 verify/ios-sim-next-period，严格 27.2（Xcode/SDK/runtime 三面 27.2，sim-versions.txt）。
> 结论状态：历史证据

## 1 附件多选/视频占位（run 48922866538 success）

- 真导入管线喂 3 合成文件（txt/假 mp4/txt）：start pending=3 video=1，imported pending=0 blocksDelta=3，块型 attachment,attachment,video。
- 取消：cancel pending=0，取消后 blocksDeltaAfter=0，无死块。
- 占位面截图：合成进度 42% job 呈现进度条/百分比/文件名体积/取消钮（进度值合成，不冒充真拷贝进度）；假 mp4 入块后视频面显 Retry（无效视频预期）。
- picker 系统面（next-picker 两轮）：DocumentPicker multi=true 呈现为空白 sheet，模拟器 Files provider 面不可达，登记真机验多选圆标；代码层 allowsMultipleSelection=multi+asCopy、静态锁 ATT-1..6 在位。

## 2 光标全块型落位（run 48924276063 success）

合成点按走 handleEditTap 真链（不冒充真触摸），8 型 tap1（x55%）/tap2（x20% 已聚焦移位）全 fr=1、branch=editing、selLen=0，selRel 随点位左移：plain 8→3、heading 7→4、todo 10→6、list 8→4、code 17→12、math 10→6、quote 8→4、callout 13→7。

## 3 搜索横屏/Duo 胶囊贴合（run 48925799414 Duo 段 + 48928249282 success）

- iPhone 横屏 874x402 form=phoneLandscapeRail：kbTop=178，capsuleBottom=177，gapToKb=0（贴合，约 1 口径内）；右侧竖栏头像/搜索钮顶距约 20 不贴顶（截图判读，定位弹窗遮中部为模拟器预授未生效）。
- Duo 折叠 466x678 form=duoRail：kbTop=374，capsuleBottom=373，gap=1（键盘教程 sheet 覆键盘面，帧量测有效）。
- Duo 展开 951x669 scale=1.18：kbTop=405，capsuleBottom=404，gap=0，胶囊居中贴键盘截图判读达标。
- 首轮矩阵 job 30 分钟超时于 iPhone 横屏段（Duo 段已取证），单独重派 iphone 矩阵 success 补齐。

## 结论

三项模拟器面达标，无产品缺陷落码；harness 景（MomentSimNext.swift，生产零编入）+ workflow 矩阵改走 next-search-kb 量测景待合流。未验：picker 系统面多选形态、真触摸落光标、真机三项终判。

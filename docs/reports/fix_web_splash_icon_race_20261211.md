# Web 浅色开屏偶发深图标根治（2026-12-11）

状态：证据 · 已修复待合流；竞态帧模拟与两态量测验证，生产域冷启与真机终判归合入部署后。
> 结论状态：现行

## 实报

用户 2026-12-11 12:30 实报 Web 浅色开机动效界面图标
显示深色；12:34 补充偶发，换标签重进生产链接又正常。

## 定因

主题判定只有系统 `prefers-color-scheme` 一路（应用内
无主题设置，设置页外观组只有字号/语言），浅/深资产
映射无交换（矢量源 light logo 蓝渐变
`#2076D9→#247CE0`、dark logo 灰黑渐变
`#1B1B1D→#39393B`，生成器 face.rs 映射逐值核对）。
静态背板期量测正确（浅：body `rgb(20,98,196)`、
logo-l inline、logo-d none；深反之）。

竞态在应用期：应用开屏容器 `#mn-splash` 的全部规则
（定位/art/logo 显隐/标语色/呼吸）只在应用
`styles/splash.css`，经 `document::Style` 注入；
dioxus-web 0.7.10 `create_style` 走 `queue_effect`
延迟插入（框架源码实证），静态背板摘除同为
SplashPage effect。两 effect 与首帧绘制的先后不保证：
竞态帧静态已摘、应用 CSS 未到，外壳 CSS 此前只罩
`#mn-splash-static` 不罩 `#mn-splash`，应用件无任何
开屏规则——双 logo 同显（computed 均 inline）、深者
在 DOM 后位叠盖，浅底蓝面呈深图标，与实报逐项吻合
（竞态帧模拟截图
`your_files/web-splash-icon/splash-light-race-before.png`）。
偶发与换标签正常同源于帧调度/缓存温度，非主题误判、
非 SW 混代（资产类名与规则自开屏页化起未改名）。

## 修复

外壳 CSS（gen-index `shell_css.rs` STATIC_SPLASH_CSS）
选择器双罩 `#mn-splash-static` 与 `#mn-splash` 两容器
（定位/art/logo 显隐/标语色/呼吸/深色段全套）。外壳
样式在 head 解析期即在位，应用件挂载帧即按 scheme
正确显隐，不依赖应用 CSS 到达时序；应用
`styles/splash.css` 同值规则随后到达不改判（呼吸同名
同参不重启）。index.html 由生成器重生成。

断言随变更：gen-index `--check` 新增图标竞态锁（双罩
三条 logo 显隐规则逐字在位，浅藏深/深藏浅双向）；
verify_rustweb §51 规格常量改判双罩选择器并新增同锁
三条。负对照即竞态帧模拟：修复前双 inline，修复后
浅 logo-d none / 深 logo-l none 且容器 fixed。

## 验证

- 竞态帧模拟（真浏览器 Chromium，应用容器在位+静态
  摘除+应用 CSS 缺席）：修复前浅双 inline 深图标叠盖；
  修复后浅 `logoL inline / logoD none / fixed`、深
  `logoL none / logoD block / fixed`，截图
  `splash-{light,dark}-race-after.png`。
- 正常两态静态期量测与截图
  `splash-{light,dark}-after.png` 色值逐项正确。
- gen-index `--check` 全绿；verify_rustweb ALL PASS、
  verify_docs 全绿。
- dist 多次冷启帧采样（Chromium，rAF 逐帧读应用容器
  双 logo computed display）：浅 10 次 211 帧错帧 0、
  深 10 次 78 帧错帧 0。

未验：合流部署后生产域冷启复核与真机 Safari 偶发
是否消失归用户终判；iOS 开屏只读对账（colorScheme
选 artwork.light/dark，浅底蓝/深底黑，无同病）。

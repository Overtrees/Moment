# Web 大屏动态尺寸（fix_web_bigscreen_chrome，2026-12-09）


状态：证据 · 第六合流随 1.0.0 合入 main；真机终判未报。
用户裁定：Web 折叠机/平板/PC/超大屏 PC 按 iOS 同逻辑适配编辑页头像、标题胶囊等按钮动态尺寸；扩围首页、设置页等子页符合要求的按钮。键盘上方文本胶囊与选中态工具栏 Web 无此面，不做。卡块冻结未触。
> 结论状态：现行

## 分档（与 iOS DuoChrome.chromeScale / titleLimit 同值对账）

| 视口 | --chrome-scale | 标题截断 |
|---|---:|---:|
| 宽 <700（手机/折叠合） | 1 | 10 |
| 宽 ≥700 且高 ≥560（折叠展开/平板） | 1.18 | 14 |
| 宽 ≥1000 且高 ≥560（iPad/PC/超大屏封顶） | 1.3 | 18 |
| 高 <560 横屏手机 | 1（竖向空间先行） | 10 |

## 机制

- `tokens.css` 单点 `--chrome-scale` + 派生 `--chrome-fab`(46)/`--chrome-avatar`(72)/`--chrome-capsule-h`(66)，媒体查询分档；消费面全 calc 派生，无逐处常数。
- 编辑页：返回/更多 fab（含图标）、头像、标题胶囊（高/最小宽/内距/圆角/标题字/meta）、坞预留、菜单面板顶距、正文顶内距 155×scale。
- 首页：头像（内联宽 calc 派生+恐龙 svg）、搜索胶囊/面板/输入、紧凑标题胶囊。
- 子页：PageHead 返回钮（editor-fab 同面）、紧凑标题、回收页头胶囊/底部动作钮、分段钮、备份钮、子页内容顶距 35+fab（间隙恒 28 不变量保持）。
- 标题截断 `title.rs::title_limit()` 与 CSS 同谓词；`title_controller` 点按落点映射同读 limit；胶囊最小宽读 CSS min-width 计算值。

## 验证

- `tests/probe_web_bigscreen_chrome.mjs` 七档视口（393/344/768/884/1280/2560/横屏 844×390）84 断言 ALL PASS，截图 `~/workspace/your_files/web-bigscreen-chrome/`。
- verify_rustweb §95 入闸。真机/生产域终判未报；全量合批归合流。

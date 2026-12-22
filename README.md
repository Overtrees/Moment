<p align="center">
  <img src="./rust/apps/ios/app/icon-src/Assets.xcassets/AppIcon.appiconset/any.png" width="80" alt="此刻">
</p>

<p align="center">
  <strong>此刻</strong>
</p>

<p align="center">
  <a href="https://github.com/Overtrees/Moment/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
  <img src="https://img.shields.io/badge/iOS-17%2B-black" alt="iOS 17+">
  <a href="https://github.com/Overtrees/Moment/commits/main"><img src="https://img.shields.io/github/last-commit/Overtrees/Moment" alt="Last Commit"></a>
</p>

<p align="center">
  <a href="./docs/DOCS.md">文档索引</a> · <a href="./README.en.md">English</a>
</p>

## 此刻是什么

有时候你只是想记一句话、存一张图、贴一个链接。
不想先建目录，不想被一堆按钮打断，也不想为了记点东西先登录账号。
「此刻」就是为这种场景做的：iPhone / iPad 上的原生应用（iOS 17 及以上），无需选择模板，打开就写，数据归你。

音乐链接贴进去自动变卡片——这种顺手的小惊喜，用着用着还会发现更多。

- 🚇 地铁上突然想到一个点子，想马上记下
- 🎵 刷到一首歌，想留个卡片以后再听
- 📋 记会议要点、待办、灵感碎片，不想切来切去
- ✨ 对日常碎片化记录，想做个好看的排版

## 产品亮点

| | 其他笔记 | 此刻 |
|---|---|---|
| **组织体系** | 文件夹 / 标签树 / 数据库 | 打开就写，时间流 |
| **账号** | 强制注册登录 | 无需登录 |
| **外观** | 功能优先 | iOS 原生感（毛玻璃、过渡、圆角） |

- **与系统打通**：笔记进入 Spotlight 系统搜索；App Intents 支持在快捷指令中打开 / 新建笔记；端侧 Foundation Models 在支持的系统与设备上提供笔记摘要，不可用时自动降级、不影响记笔记。
- **数据只在本机**：无需注册登录、没有云端同步，换设备靠 ZIP 备份迁移（见「功能 · 存」与「隐私」）。
- **随屏幕形态排版**：手机竖屏是单栏时间流，宽屏自动变多列卡片网格；编辑器在足够宽时变双栏。

## 功能

### 📝 记

- 段落、标题、待办、引用、无序列表、有序列表、分割线、代码块、Callout 提示块
- 图文卡片、图片卡片、画廊、文件附件（图片自动渲染，PDF / Word 等文件点击用系统方式打开或分享）、音乐卡片（粘贴链接或用斜杠命令插入，经代理服务联网抓取封面与信息，部分地区可能受限）
- 标题胶囊：文本居中，点按即改，编辑时从中心弹性变宽
- 斜杠命令面板：可插入排版块，支持搜索筛选和最近使用。Markdown 语法块采用编辑态 / 渲染态双态（点到别处即提交渲染、点渲染结果可再编辑），细则见[使用说明](./docs/user/guide.md)
- Markdown 自动渲染（**粗体**、*斜体*、~~删除线~~、`行内代码`；应用内额外支持 ==高亮==、提示块、数学公式、脚注、上标与下标；[[双链]] 点按即可跳到对应笔记，引用了本篇的笔记会自动算出反向链接）
- 加图和换图要先长按卡片进入编辑状态（防误触设计，头像换图同理）
- 长按块可以拖动排序；正在编辑的块长按是选文字，不会误触发拖动
- 笔记可导出为 Markdown、HTML 或 PDF（应用内直接生成），首页多选可批量导出（打包 ZIP 或合并一份）

```md
> [!TIP]- 自定义标题
> 这里是可折叠的 **提示正文**。

行内公式 $x^2 + y^2 = z^2$，双链 [[另一篇笔记|自定义文字]]，脚注[^来源]，上标 ^(高1)^、下标 ~(低1)~。

$$
\frac{1}{2}
$$

[^来源]: 这里是脚注正文。
```

`> [!TIP]+ 标题` 会默认展开，`-` 会默认折叠。`#标签` 是现行标签写法：正文显示为蓝色文本、卡片上显示为胶囊。旧笔记里的 `:smile:` 等 emoji 短码，以及已停用的自定义标记（如 `!!提示`、`$标签$`、`->居中<-`），都会按原文显示，不会被转换或改写。

### 👀 看

- 首页按时间分组，支持置顶，列表形态长分组可展开 / 收起（网格形态全显），顶部搜索全文检索（中文、英文都能搜）；卡片或列表行左滑可直接删除或置顶，长按进入多选
- 手机竖屏是单栏时间流，宽屏自动变多列卡片网格；编辑器在足够宽时变双栏（可选两栏独立滚动，内容顺序仍从左到右）
- 点开图片进入图片页看原图，可双击或双指捏合缩放，GIF 自动播放
- 从编辑页返回时，编辑页向右滑出、首页视差归位

### 💾 存

- 笔记只保存在这台设备的 App 本机数据区，无需注册登录、没有云端同步；离线可正常记笔记（天气、音乐 / 链接卡片抓取等联网功能除外）。
- 换设备靠设置里的 ZIP 备份迁移：导出走系统分享面板，导入用系统文件选择器（口径与风险见[数据安全](./docs/user/data-safety.md)）；删掉的笔记先进回收页，可恢复；30 天自动清理默认开启、可在设置关闭。

### 🎨 调

- **文字大小**：默认跟随系统字号，也可以在设置里选一档应用内字号覆盖系统。
- **界面语言**：简体中文、繁体中文、English、日本語、한국어 可选，可跟随系统。
- **笔记背景**：多种背景色可选；还可为单篇笔记设置背景图。
- **毛玻璃**：界面跟随系统深浅色；控件与卡片带毛玻璃质感，会随系统减少透明度的设置自动降级为实色，保证边缘始终可读。
- **头像**：默认是恐龙头像，可换成自己的图片。逐篇笔记头像随 ZIP 备份一起导出 / 导入；首页个人头像仅保存在本机，不随备份迁移。
- **天气**：首页天气需要联网（定位口径见「隐私」）；设置的数据区里可查看天气状态、自行填写天气服务密钥。

### 界面预览

<details>
<summary>iPhone</summary>

**首页**

<p><img src="./screenshots/iphone-home.jpg?v=20261220" width="360" alt="iOS iPhone 首页"></p>

**设置页**

<p><img src="./screenshots/iphone-settings.jpg?v=20261220" width="360" alt="iOS iPhone 设置页"></p>

**手势预览**

<p><img src="./screenshots/iphone-gestures.jpg?v=20261220" width="360" alt="iOS iPhone 手势预览"></p>

**音乐卡**

<p><img src="./screenshots/iphone-music.jpg?v=20261220" width="360" alt="iOS iPhone 音乐卡"></p>

**编辑页《阳台小花园手记》**

<p><img src="./screenshots/iphone-editor-studio.jpg?v=20261220" width="360" alt="iOS iPhone 编辑页《阳台小花园手记》"></p>

</details>

<details>
<summary>Duo</summary>

**首页**

![iOS Duo 首页](./screenshots/duo-home.jpg?v=20261220)

**设置页**

![iOS Duo 设置页](./screenshots/duo-settings.jpg?v=20261220)

**手势预览**

![iOS Duo 手势预览](./screenshots/duo-gestures.jpg?v=20261220)

**音乐卡**

![iOS Duo 音乐卡](./screenshots/duo-music.jpg?v=20261220)

**编辑页《阳台小花园手记》**

![iOS Duo 编辑页《阳台小花园手记》](./screenshots/duo-editor-studio.jpg?v=20261220)

</details>

<details>
<summary>iPad</summary>

**首页**

<p><img src="./screenshots/ipad-home.jpg?v=20261220" width="520" alt="iOS iPad 首页"></p>

**设置页**

<p><img src="./screenshots/ipad-settings.jpg?v=20261220" width="520" alt="iOS iPad 设置页"></p>

**手势预览**

<p><img src="./screenshots/ipad-gestures.jpg?v=20261220" width="520" alt="iOS iPad 手势预览"></p>

**音乐卡**

<p><img src="./screenshots/ipad-music.jpg?v=20261220" width="520" alt="iOS iPad 音乐卡"></p>

**编辑页《阳台小花园手记》**

<p><img src="./screenshots/ipad-editor-studio.jpg?v=20261220" width="520" alt="iOS iPad 编辑页《阳台小花园手记》"></p>

</details>

### 隐私

存放与备份的口径见上「存」节。

- 导出的 ZIP 备份目前没有客户端加密，文件落在谁手里谁能打开，保管方式见[数据安全](./docs/user/data-safety.md)。
- 天气功能会先请求设备定位；定位不可用时改用 IP 粗略定位，并把坐标发送给天气服务查询天气与城市（和风主用、彩云兜底）。拒绝定位不影响记笔记，但天气仍可能使用 IP 定位。
- 生成音乐 / 链接卡片时，会把你粘贴的链接地址发送给代理服务（`mynote.overtrees.workers.dev`）抓取标题、封面等信息。代理服务的实现不在本仓库中，其日志与保留策略无法从本仓库确认。

## 快速开始

- **获取**：在 [GitHub Releases](https://github.com/Overtrees/Moment/releases) 下载最新 IPA，自行签名后安装到 iPhone / iPad（需 iOS 17 及以上）。
- **从源码构建**：构建与出包流程见 [`docs/WORKFLOW.md`](./docs/WORKFLOW.md)。
- **上手**：[使用说明](./docs/user/guide.md)（日常怎么记、怎么找、怎么导出）、[数据安全](./docs/user/data-safety.md)（备份与迁移）、[故障自救](./docs/user/troubleshooting.md)（打不开、变慢、显示异常时先试这几步）。

## 架构与技术细节

iOS 端是 SwiftUI 界面，经 UniFFI 调用 Rust 核心——文档模型、存储、备份、公式都在核心里（bundle id `com.canopies.moment`，部署目标 iOS 17.0）。

- 系统结构与数据流：[`ARCHITECTURE.md`](./ARCHITECTURE.md)（仓库布局见其第二节）
- 项目现状一页通览：[`CONTEXT.md`](./CONTEXT.md)
- 构建 / 验证 / 部署流程：[`docs/WORKFLOW.md`](./docs/WORKFLOW.md)
- 开发规范与测试矩阵：[`DEVELOPMENT.md`](./DEVELOPMENT.md)、[`TESTING.md`](./TESTING.md)
- 双端治理总则：[`PLATFORM.md`](./PLATFORM.md)
- Web 版见 [`docs/WEB.md`](./docs/WEB.md)。

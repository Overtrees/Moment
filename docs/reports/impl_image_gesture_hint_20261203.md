# P-09 落地报告：加图门禁发现路径补强（impl_image_gesture_hint_20261203）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

审计产品项 P-09 落地：加图门禁（长按进卡编辑态才可加图/换头像，2026-11-29/30 定案）本身零变更，只补三条发现路径——一次性手势提示、《使用指南》种子试行条、头像面一次性提示。分支 feat/image-gesture-hint-v2（基于现行 main cab73024 重接线），随下个组版生效。

## 一、落地面

### 1. 一次性手势提示（新文件 MomentGestureHint.swift，213 行）

- 判定单点 `GestureHintCenter`：触发面只报到 `encounter(kind)`，呈现/跳过/收起全在此裁决。两类各一旗（图卡空态 `.imageCard` / 标题坞头像 `.avatar`），互不连坐。
- 只出一次机制：**呈现即落持久标记**（UserDefaults 设备级键 `moment_hint_image_card_v1` / `moment_hint_avatar_v1`），与「出现一次后不再扰」逐字对应；他类在位时本次报到不消费（busy 跳过，下次遇到仍可首出）；收起走世代守卫计时（4 秒）或点按，旧计时不误收新提示。
- 持久标记居所选设备级而非库内：提示是「这台设备上的人学没学会」的事——换库/导入不重置、清库不重出。
- 呈现面 `GestureHintOverlay`：编辑页根 ZStack 尾子级，底部居中胶囊（手势图标 + 一行文案），Spacer 撑底、空白区不命中，点按即收；进出场随 reduceMotion 降级，与编辑器其余浮层同口径。
- 决策记行（红线第 9 条）：`HINT show` / `HINT hide` / `HINT skip`（shown 已示过 / busy 他类在位，每类每启动至多一行防刷屏）/ `HINT reset`；DiagCoverage 登记新模块 gesturehint（decision = HINT skip、桥路径 diag:HINT + surface:editor.gestureHint）。
- 桥检测路：EditorView 注册 `editor.gestureHint` 自检面（判读键 imageShown/avatarShown/active + reset 动作），装机后可复跑「只出一次」全程判读。

### 2. 五触发点（启用条件 = 非卡编辑态，编辑态内不教）

| 触发面 | 位置 | 启用条件 |
|---|---|---|
| 画廊空态 | GalleryBlockView | items 为空且非编辑态 |
| 图块空占位 | ImageBlockView 空占位 | 非卡编辑态 |
| 图文卡图面 | ImgTextCard.imageArea | 无图源且非卡编辑态 |
| 图文行图面 | ImgTextBlockView.rowImageFace | 无图源且非卡编辑态 |
| 标题坞头像钮 | EditorHeader.avatarButton | 非头像编辑态 |

编辑态内空态文案已是动作属实的「点击添加图片」，无所教——触发点以编辑态为关闭条件，条件不成立时连报到都不发生（不落 skip 行）。

### 3. 五语文案（hint.* 命名空间，各包 +2 键）

- `hint.image_add_longpress`：zh-CN「长按进入编辑可添加图片」（任务书原文逐字）；zh-TW「長按進入編輯可添加圖片」；en-US "Long-press to enter edit mode to add images"；ja-JP「長押しで編集モードに入ると画像を追加できます」；ko-KR「길게 누르면 편집 모드에서 이미지를 추가할 수 있어요」。
- `hint.avatar_longpress`：zh-CN「长按头像进入编辑可更换头像」；zh-TW「長按頭像進入編輯可更換頭像」；en-US "Long-press the avatar to enter edit mode to change it"；ja-JP「アバターを長押しで編集モードに入ると変更できます」；ko-KR「아바타를 길게 누르면 편집 모드에서 변경할 수 있어요」。

### 4. 《使用指南》种子补条（源头补）

g9（加图门禁说明段）后新增 todo 块 g16：「试一试：长按任意一张图片卡进入编辑态，再点按它添加一张图片；标题旁的头像也是先长按进入编辑态、再点按更换」。指南至此 16 块（GR163-1 基线改判 15→16）。

**边界登记（不回填）**：存量用户的指南与旧现行版（15 块）逐值等价时，刷新判定（guideRefreshVerdict）只认 legacy（5 块旧版）→ refreshed、与现行版等价 → current；15 块版在新口径下既非 legacy 亦非 current，判 skipped-edited 不动——即已播种用户不会被补入 g16，仅新播种（首启/空库）可得。此为任务书明示边界，非缺陷。

### 5. 头像面分叉登记

头像面不设常驻引导词的定案（2026-11-30，avatarButton 头注登记）不变；本线的头像提示是一次性浮层，与常驻文案口径有意分叉——分叉点已登记于 MomentGestureHint.swift 文件头注与 avatarButton 触发点注记。AV139-4「头像面无提示文案」锁仍绿（浮层文案不在头像面内、经 Lang.t(kind.hintTextKey) 在呈现面消费）。

## 二、断言账

- 新组 **[219] GH219**（八子项）：构建接线 171 遍/gesture_hint.o 恰 2/primary 恰一；只出一次机制（两旗键、呈现即落旗、查旗先行、busy 不消费、世代守卫）；五触发点计数与启用条件；宿主浮层 + 注册面三判读键 + reset；五语两键齐 + zh-CN 值逐字；种子 g16；覆盖登记；**门禁零变更**（四面空态常驻文案 media.edit_add_hint 计数守恒 1/1/2 + 提示文件零门禁入口引用）。
- 随迁改判三处（判据意图不变、计数随事实）：verify 全仓遍数锁 170→171（41 处 `= 170 ]` + 3 处 `!= 170`，基数沿革 GS96-2 注记续写）；AV139-3 头像谓词读点 4→5（第五读 = 提示触发条件，只读不写门禁）；GR163-1 指南基线 15→16 块；DC181-2 模块数 23→24。
- 构建接线：新文件入册 171 遍——169→170 时代的克隆接法按现行基数重做（克隆 Lang 主遍改 gesture_hint.o、主链接行追加），并带回一条实测教训：克隆遍内补 Lang 次级标记必须落在续行反斜杠**之前**，追加至行尾会使反斜杠转义空格、tree 构建实报「文件名带前导空格打不开」（v1 首跑实证、已修并在脚本内断言）。

## 三、验证账

- **真类型检（tree，构建同参）**：v1 代码（与 v2 Swift 源字节一致）在 tree 两跑完整构建——170/170 primary 全过、主链接成、check-macho 全项通过、0 error；v2 增量（hintTextKey 改名）在 tree 以手势遍原命令单跑 primary 真编译 RC=0、零 error、gesture_hint.o 产出。其余改动文件 primary 已由 v1 两跑覆盖。
- **静态断言**：GH219 / DC181 / DD211 三段在 tree 对 v2 实跑全 OK；AV139 与 GR163-1..4 以同体复刻实跑全 OK（GR163 含 16 块新基线）；i18n 深检（verify 同口径）在本机与 tree 均 0 僵尸键。
- **深检撞名根治（本线实证）**：首跑深检报 perm.status_* 14 键僵尸——二分定因 = 新枚举属性名 `langKey` 与 PermKind.langKey 撞名，深检动态值域解析按属性名跨文件取首个声明、perm 键认领值域被抢。改名 `hintTextKey` 后归零（未动深检脚本；撞名注记留在属性声明处防后来者）。
- **未跑完项（如实登记）**：verify_ios.sh 全量（含 ipa 产物面组）在 tree 未能整跑收官——当日 tree 负载长期 30–40、多线并发构建互挤，五次整机构建均中途夭折（detached 与 systemd unit 托管皆然，死点随机、零代码 error）。产物面组（[52] 签名/资源类）留待下个组版 smoke_ios.sh 硬门覆盖（每版必跑、不过不出包）。B16-15 在本线基线 ccaed8d5 上为既有红（中继描述符重复登记），已由主线 52c99d29 在现行 main 根治、与本线无关（基线/分支同法提取对账实证）。

## 四、四维交代

- 实时性：提示呈现/收起全走 ObservableObject 单点发布，触发即达呈现面，无轮询无重进。
- 准确性：呈现态与两持久旗经 editor.gestureHint 面三判读键直读真值；「只出一次」以呈现即落旗的单点写为准，不存在第二写点。
- 完整性：五触发点覆盖全部图片类卡空态四面 + 头像面；两类旗互不连坐、busy 不消费保证不丢首出机会；种子改动只加块不改既有块（GR163 四态判定实跑守）。
- 可靠性：世代守卫防旧计时误收；skip 记行节流防刷屏；门禁本体零代码变更（GH219-8 守恒锁 + AV139 全组守）。

## 五、交接

- 装机后桥验（随下个组版）：editor.gestureHint 面 reset → 进一篇含空图卡的备忘 → active=imageCard 且 imageShown=true → 退出重进不再出（active=none、Diag 有 HINT skip reason=shown）→ 头像类同路复跑。
- tree 上 Moment-gh 工作树停在本线 v2 尖（00ee222b）可复用；/tmp/gh-build5.log 的 systemd 构建（ghbuild2 unit）在本报告时仍在跑（负载所限未完），组版线可弃之重跑。

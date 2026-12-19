# 云端拼音组词验证补齐（2026-12-15）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

证据标注：注入机制双引擎夹具与生产域 WebKit 实跑为本线实测；注入模拟不等于真 IME，真九宫格终判归用户真机。

## 背景

用户 14:43「那就补上」：云端浏览器无输入法插件，
文本注入直接上屏、无组词预览，云端测不了九宫格。
既有机制只有本地探针 CDP `Input.imeSetComposition`
（probe-env ime-selftest / probe_ime_composition_caret）。

## 交付

- `scripts/cloud-ime-inject.js`：页面注入脚本，
  `__mnCloudIme.compose(steps, commit, {keepPreview})`
  模拟 Safari 组字事件序（compositionstart →
  compositionupdate → beforeinput → input → 上屏
  beforeinput(insertText) → input → compositionend）、
  marked text 下划线 span、九宫格按键映射
  `pinyinToKeys`、判据 `snapshot().caretAtMarkedEnd`
  （caret rect vs 末字 rect）。
- `tests/probe_cloud_ime_inject.mjs`：双引擎夹具锁
  注入机制（事件序/逐拍光标/上屏/取消/按键映射），
  l1_manifest nightly 登记；`MN_CLOUD_IME_PROD=1`
  对生产域 WebKit 实跑。
- WORKFLOW §8.17 三层分工与证据层级。

## 实测（2026-12-15 14:45 CST）

- 夹具双引擎 16 断言全过。首跑光标落元素边界
  getClientRects 为空（与真缺陷同族），改落 marked
  文本节点末尾后 caret.left 贴末字 right（容差内）。
- 生产域 canopies-moment.pages.dev WebKit 实跑：
  新建→空行行首 /引用 hey→同行长拼音
  `ji jing de ge ge gei de heng ming min` 预览，
  caret left=363、末字 right=363.64、同 top，
  caretAtMarkedEnd=true；选词上屏进正文
  「hey基金的哥哥给的很命名」。截图
  `~/workspace/your_files/cloud-ime/prod-cloud-ime-{preview,commit}.png`
  （预览图下划线 marked 形态可见；headless 截图
  不绘光标，几何以 rect 量测为准）。

## 证据层级

注入模拟 ≠ 真 IME：锁应用侧事件处理与光标几何；
CDP 真序列锁摘锚机制；真九宫格 marked text 亲和
终判归真机（2026-12-15 用户已终判不压字销账）。

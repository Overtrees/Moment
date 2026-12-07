#!/usr/bin/env bash
# Mynote Rust Web 静态一致性检查（轻量「原版 verify 等价」）：
# 不起浏览器，只核对源码与构建产物的结构性不变量——
#   1) 五个语言包键集完全一致；
#   2) 样式四模块齐全，且 main.rs 的 include_str! 拼接顺序
#      为 tokens → base → editor → panels（顺序即级联顺序，
#      错位会静默改变样式优先级）；
#   3) dist 产物齐全（壳/wasm/胶水/sw/lang/manifest/图标）；
#   4) dist/sw.js 的 VERSION 戳与当前 wasm md5 前 10 位一致
#      （构建脚本按此口径打戳，不一致 = 产物不是同一次构建）；
#   5) 已移除概念残留扫描：五包全部「值」与设置/备份 UI 源码
#      字符串中不得再出现已移除概念的词表（见下方第 5 节
#      RESIDUE 词表）；纯内部注释、Diag 字符串、键名本身不算
#      残留，不在扫描面内。
#   6) 标题面构造门禁：标题源码与标题 CSS 规则禁内距左右
#      分写（对称由 padding-inline 单值构造保证）；旧标题
#      桥符号（titleText/titleLatch/syncTitleLayout）全域
#      零残留。
#   7) i18n 深检：同一键的 {占位符} 集合五包必须齐平
#      （硬门禁——占位符是 tf() 插值面，漏写/多写会让该
#      语言渲染缺量）；键在 Web src 全域（键界正则）与
#      原生 App 的 Lang.t/Lang.tf 字面引用面均零命中 =
#      僵尸键（硬门禁——删键或补引用）；非中文包与
#      zh-CN 同值且含汉字 = 疑似漏译，仅警告（繁简
#      同字/专名同形多为正常，不判失败）。
#   8) dist 体积预算门（批 13 P-D4）：dist 总字节与 wasm
#      字节不得超过预算（见第 8 节常量与依据注释）。
#  12) 页面过渡统一机制静态锁（2026-11-24 顶栏根治）：
#      栈式快照交接已整套退役——styles 不得再有
#      .page-leaving 规则、main.rs 不得再有
#      stack_current_page/render_leaving_page 标识符与
#      page-leaving 渲染串；全部 on_back 必须经
#      Nav::go_back（返回提交点语义），且组件页提交打点
#      （TRANS … -> committed）必须在场。行为侧由
#      probe_page_transitions ⑤⑥⑦ 段守（见 TESTING.md）。
#   9) 串行同帧防回归静态锁：编辑→列表离页舞台
#      .editor-stage.leaving 不得含 position:fixed（须在
#      流内）；main.rs 列表渲染分支必须以
#      editor_slot.is_none() 为门。两条锁 #14 重叠交接
#      不得回归（行为侧由 probe_page_transitions 的防
#      回归判据组（串行同帧语义）守，见 TESTING.md）。
#  10) 备份确认底表进场无位移静态锁：styles/panels.css
#      的 @keyframes sheetIn 规则块内不得出现 transform
#      声明（进场只许 opacity 淡入）；.backup-modal 的
#      animation 声明必须仍指向 sheetIn（防整条动画被
#      误删或换名绕过）。位移动画与底表底部全幅渲染
#      冲突、为确认弹窗底部实心栏的真机定案根因。
#  11) 根色写入收口静态锁（2026-11-24 图片页化后改）：
#      editor 模块（editor.rs + editor/ 子模块）中
#      apply_root_bg 只准以两处既有先行写入
#      点的形态存在（先行值 = effective_bg 直算、与 App
#      派生同值，以变量落盘），出现次数恰为 2 且形态全
#      合——新增直调点、旧形态直调、注释提及一律判红；
#      src 全域禁已退役符号残留（压暗栈/浮层在场派生输
#      入/LBX 打点已整删，代码与注释均不得复现）。
#  13) 救援层呈现收敛静态锁（2026-11-24 救援层与现行
#      机制统一）：index.html 外壳救援面板不得再自成
#      一套——(i) 遮罩 #mn-rescue 必须 transparent（与
#      备份确认弹窗同口径、无压暗），退役压暗值与旧
#      玻璃浅值全文件零残留、底表玻璃两值在外壳各只
#      许出现三次（面板卡 + 两条提示条 @supports 复
#      刻各一）；(ii) 面板卡底色必须与确认弹窗底
#      表底色逐值相等——底表 .backup-modal 取
#      var(--glass-overlay-bg)，卡按 tokens.css 该令
#      牌四值级联（基础浅/深实色 + @supports 浅/深
#      玻璃值）同序同值复刻（用户 2026-11-24 改判：
#      取底表同款、不再取页根色），滤镜同口径逐段
#      对齐 --glass-overlay-filter（玻璃段同值、基
#      础/降级段 none，2026-11-25 卡补模糊）；(iii) 进场必
#      须指向 mnRescueIn 且时长 0.25s（底表
#      --motion-sheet 同口径），关键帧块内不得有
#      transform（仅 opacity 淡入）；(v) 两条提示
#      条（SW 更新条/救援条）样式与应用 toast
#      （.backup-toast）逐值对齐（用户 2026-11-24
#      指示）：底色八值全级联（令牌四值 + base.css
#      提实四值）、滤镜/边框/圆角/字色/进场关键帧
#      与 toast 同值，旧条值（0.85/0.88 玻璃、20px
#      圆角、0.28s 旧曲线、旧阴影）零残留；按下态
#      扩锁（2026-11-25）：两条四钮 + 救援面板钮须
#      自带 tap-highlight 透明/圆角/:active（与令牌
#      同值），应用 .undo-toast-btn 同步同口径——
#      外壳不得靠应用全局 * 规则兜底 tap 透明。
#  14) 桥 JS 语法门（批 14 P-D5 合流项）：src/editor/js/
#      editor.js 经 include_str! 装载，Rust 侧只当字符
#      串、语法错 cargo 不拦——以 node --check 为唯一语
#      法门；node 不在 PATH 时打印跳过、不判红（无 node
#      的 CI 环境同口径）。
#  15) SQLite 阶段二静态锁：存储 Worker crate 与 persist
#      门面在位、build.sh 的 MOMENT_SQLITE 构建段与 sw
#      CORE 注入串在位、消费面调用点不得再直引 idb 存
#      储函数（blob_url 纯函数除外，经 persist 门面）；
#      dist 为 sqlite 构建时另核 Worker 资产齐全且三条
#      资产都在 dist/sw.js 的 CORE 清单内。2026-11-25
#      无痕定案续锁：install 失败结构化分类（Worker 按
#      步位、occupied 只认 handle 步）、Unavailable 转
#      轨与会话 IDB 降级标记、默认池探用解析在位，旧文
#      案子串匹配 install_error_kind 零残留。
#  16) 真块型转换产出静态锁：2026-12-06 双态合流批退役
#      （MD 双态整替真型产出，判据面归 §83/§84）。
#  17) 跨块选区外侧原子存活静态锁（fix_web_xsel_edge）：
#      replaceRange 两条路径（K5/非 K5）重组时端点外侧
#      块的存活只许经 model.rs 的 outside_survives 契约
#      单点（定义恰一处、ops.rs 两路径 from/to 两侧共
#      4 个调用点），路径自带条件（!from_start ||
#      is_atomic_class 形态）零残留——防回潮再现「非 K5
#      路径按 from/to 标记连带丢弃文档首/尾原子」的数据
#      丢失（行为侧由 probe_slash_anchor K5c/K5f 守）。
#  21) 浅色默认背景同源锁（2026-11-28 裁定；启动面
#      2026-12-01 开屏复刻改判、2026-12-02 开屏页化再
#      改判 feat_web_splash_rust_page）：根令牌
#      --primary-bg 浅色值 = #DAE3F0（深色 #000000 不
#      动）；编辑器默认底（tokens --color-editor-bg 与
#      editor.rs effective_bg 字面量）必须与令牌值恒
#      等；启动面与令牌脱钩——根背景 = 生成器自原生
#      矢量源派生的 CSS 渐变（MN-ROOT-GEN 段、底色 =
#      上边缘衔接值），静态 theme-color 摘除（开屏期
#      缺席、claim 由应用 distribute_theme_color 创
#      建），交接 = apply_root_bg 内联撤 image 同拍回
#      根值（静息值与令牌恒等在本节对账）；旧值
#      #f2f2f7 在 styles 全域零残留、index.html 只许
#      救援深色前景恰 2 处、src 引号字面量零残留；
#      旧编辑器默认底 #fafafa 在 styles 与 editor.rs
#      零残留。
#  22) 启动缓存面静态锁（fix_web_boot_latency）：胶水
#      JS 与 wasm 必须内容寻址命名（指纹 AF = 两件内容
#      对 md5 前 10 位，复算对账）、dist 三面（index
#      引用/sw CORE/胶水内 wasm 引用）同指指纹名且裸名
#      零残留；dist/_headers 必须给两件指纹资产与
#      /snippets/* 恰三条 immutable 长缓存规则且不得
#      给枢轴（index.html/sw.js）设 immutable；sw.js
#      源码的指纹缓存优先分支必须在网络优先分支之前；
#      构建口径锁：rust/Cargo.toml [profile.release]
#      的 lto/codegen-units/strip 三键形态不得漂移。
#  23) 画廊有图态添加瓦 + file input 复位 + 媒体几何
#      令牌锁（fix_web_gallery_add，原编号 22、合并
#      时改编）：添加瓦呈现门（卡编辑态、格网末格）
#      与添加路由同源（空态瓦/添加瓦共用分支 + 格网
#      非图区兜底、同发 galleryAdd）；常驻 file input
#      选后复位 value 在位；媒体几何单一令牌
#      --media-gap 恰一定义、两 gap 恰两消费，36px
#      媒体边距与宽屏死覆盖零残留。
#  24) 玻璃单点锁（fix_glass_blur_census）：tokens.css
#      三档罩层级联 = 用户再改判透出值（三档统一
#      16%）、滤镜级联、@supports 守卫、三样式文件
#      backdrop-filter 标准/前缀成对。
#  25) 设置页分区重组锁（fix_settings_reorg）：外观（文字
#      大小/语言）→ 数据 → 使用技巧（独立栏）→ 关于的
#      段内键序与拆键（组头 settings.tips / 行
#      gestures.title）单点归属。
#  26) 诊断归档日期卡片锁（feat_diag_archive_date_
#      cards）：胶囊零残留、容器纵列、一行一卡（内距
#      12px 16px、radius-20、计数右置次级色）；计数走
#      diag::count_label 紧缩单点（式与边界测试表锁）。
#  27) 补丁债批五·Web 收口单点锁（repay_patch_debt_5）：
#      五个 proven 逐字重复的单点归属与零残留——B-1
#      HTML 转义只许 core escape_text/escape_attr（本地
#      转义 fn 与内联 replace 链全域零残留）；B-2 清单
#      MIME 查询只许 blocks::att_type_in_manifest；
#      B-3 分享/下载链只许 share 模块（js_error_name
#      恰一、JS-eval 分享串零残留）；B-4 时间基础只许
#      timeutil（now_iso / days_from_civil / 本地戳格
#      式各恰一定义）；B-9 fnv1a_64 / library_hash 只
#      许 moment_core::hash（storage 保名再出口、web
#      本地复刻零残留）。行为面由各单点的单元测试与
#      tree 浏览器回归守（见报告）。
#  28) 图文卡满宽 + SVG 解码锁（fix_web_imgtext_fill）：
#      .img-text-card 显式 width:100%、图区 468 钳双处
#      同值、cover 四件；BlobMedia 的 SVG typed Blob
#      URL 单点（imgsize::is_svg 分流）。
#  29) 浮动面安全区两侧公式锁（fix_web_float_safearea_
#      sides，2026-11-28）：救援普查 §3 登记的层外同病
#      面（外壳 #mn-swupd、应用 .backup-toast、只读横幅
#      .storage-readonly-banner、手势提示条 .gesture-hint、
#      存储阻断面 .storage-blocked、错误徽章/面板
#      .eb-badge/.eb-panel、诊断导出钮 .diag-export-btn）
#      两侧不得再写死 px——贴边条/横幅两侧须
#      max(16px, env(safe-area-inset-left/right))、单右
#      锚面右须同式、阻断面 padding 两侧须
#      calc(env + 24px)（与其顶/底同式），写死残留判
#      红。编号说明：本线自带 §25，0.9.69 合并时
#      §24–§28 先到、本节顺延改号 §29。行为侧由
#      tests/probe_float_safearea.mjs 守（tree 刘海视口
#      实测）。
#  30) 编辑态选图换面锁（fix_card_edit_image_transitions）：
#      BlobMedia 反应式重载 + 代际守卫、gallery 瓦随项
#      键、选图预登记尺寸。
#  31) 图片重进占位闪根治锁（fix_image_card_skeleton_
#      flash）：BlobMedia (fid, gen) 媒体缓存 + 同步种
#      子 + 探查先行 + 成功回填。
#  32) 编辑器顶行簇安全区派生静态锁
#      （fix_web_editor_toprow_safearea；编号说明：本线
#      自带 §26，0.9.70 合并时 §24–§31 先到、本节顺延
#      改号 §32）：顶行横向 inset 变量对（--editor-top-
#      inset-left/right）tokens.css 单点定义、值 =
#      max(16px, env(safe-area-inset-*))；三类消费方
#      （.editor-fab 左右、菜单/导出面板共享规则 right、
#      .editor-title-dock 两侧 calc(+46px)）全走变量派
#      生；簇内规则块（剥注释后作用域提取）left/right
#      写死数值零残留。行为量测由 tests/probe_editor_
#      toprow_safearea.mjs 守（tree Chromium 横竖屏）。
#
# 【文案规矩（后续批次有据可依）】
# - 任何文案变更必须五个语言包同提交：键齐平只是底线，
#   「值」也要逐包核——某包值里残留旧表述同样算遗漏。
# - 某概念被拍板移除时，除了删 UI 与键，还要把该概念的
#   特征词加进下方第 5 节的 RESIDUE 词表，让门禁长期守住；
#   词表增删只在该节维护，别散落到其他检查里。
# 用法：bash scripts/verify_rustweb.sh [dist 目录]
# 退出码：全部通过 0，任一失败 1。
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WEB="$ROOT/rust/apps/web"
DIST="${1:-$WEB/dist}"
FAIL=0
ok()   { echo "✓ $1"; }
bad()  { echo "✗ $1"; FAIL=1; }

# --- 1) 语言包键集一致 ---
python3 - "$WEB/lang" <<'PYEOF'
import json, sys, pathlib
lang = pathlib.Path(sys.argv[1])
packs = {}
for f in sorted(lang.glob("*.json")):
    packs[f.stem] = set(json.loads(f.read_text(encoding="utf-8")).keys())
names = list(packs)
base = packs[names[0]]
bad = [n for n in names if packs[n] != base]
if bad:
    for n in bad:
        print(f"✗ 语言包 {n} 键集与 {names[0]} 不一致：多 {sorted(packs[n]-base)} 缺 {sorted(base-packs[n])}")
    sys.exit(1)
print(f"✓ 语言包键集一致：{len(names)} 包 × {len(base)} 键")
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 2) 样式五模块齐全 + 拼接顺序 ---
# 改判（slim/wasm-equal-cut）：装载经 build.rs 的 OUT_DIR 剥注释
# 副本，include 形态随之变更；本节锁的是模块齐全与拼接顺序
# 本体，判据不变。再改判（feat_web_splash_rust_page）：开屏
# 页化新增 splash.css（开屏页样式随应用样式同链装载），拼
# 接序尾加 splash。
for m in tokens base editor panels splash; do
  [ -f "$WEB/styles/$m.css" ] || bad "样式模块缺失：styles/$m.css"
done
ORDER="$(grep -o 'OUT_DIR"), "/[a-z]*\.css"' "$WEB/src/main.rs" \
  | sed 's/.*"\///; s/\.css.*//' | tr '\n' ' ')"
if [ "$ORDER" = "tokens base editor panels splash " ]; then
  ok "样式五模块齐全且拼接顺序 tokens→base→editor→panels→splash"
else
  bad "main.rs 样式拼接顺序异常：[$ORDER]"
fi

# --- 3) dist 产物齐全 ---
# 改判（fix_web_boot_latency）：胶水 JS 自本批起内容寻址
# 命名（moment-web.<AF>.js），不再以裸名 moment-web.js
# 在场判齐全；指纹形态与同源对账由第 22 节专锁。
for f in index.html sw.js manifest.json icon-192.png icon-512.png; do
  [ -f "$DIST/$f" ] || bad "dist 缺失：$f"
done
ls "$DIST"/moment-web.*.js >/dev/null 2>&1 || bad "dist 缺失：moment-web.<AF>.js"
ls "$DIST"/*_bg.wasm >/dev/null 2>&1 || bad "dist 缺失：*_bg.wasm"
for l in zh-CN zh-TW en-US ja-JP ko-KR; do
  [ -f "$DIST/lang/$l.json" ] || bad "dist 缺失：lang/$l.json"
done
[ $FAIL -eq 0 ] && ok "dist 产物齐全（壳/wasm/胶水/sw/lang×5/manifest/图标）"

# --- 4) SW 版本戳与 wasm 一致 ---
WASM="$(ls "$DIST"/*_bg.wasm 2>/dev/null | head -1)"
if [ -n "$WASM" ] && [ -f "$DIST/sw.js" ]; then
  MD5="$(md5sum "$WASM" | cut -c1-10)"
  VER="$(grep -o "const VERSION = '[a-f0-9]*'" "$DIST/sw.js" | head -1 | grep -o "[a-f0-9]\{10,\}")"
  if [ "$VER" = "$MD5" ]; then
    ok "sw.js VERSION 与 wasm md5 前 10 位一致（$MD5）"
  else
    bad "sw.js VERSION（$VER）≠ wasm md5 前 10 位（$MD5），产物非同一次构建"
  fi
fi

# --- 5) 已移除概念残留扫描 ---
# 词表维护处：概念被移除时把特征词加进 RESIDUE_WORDS。
# 注意：裸词 "Drive" 不入表——backup.icloud_note 里的
# "iCloud Drive" 是现行有效文案（用户拍板保留的静态说明行），
# 谷歌概念由 谷歌/Google/谷歌云/云端同步/云同步 特征词覆盖。
python3 - "$WEB" <<'PYEOF'
import json, pathlib, re, sys
web = pathlib.Path(sys.argv[1])
RESIDUE_WORDS = ["谷歌", "Google", "谷歌云", "云端同步", "云同步"]
hits = []

# 5a) 五包全部「值」逐包扫（键名不扫：键是内部标识）。
for f in sorted((web / "lang").glob("*.json")):
    pack = json.loads(f.read_text(encoding="utf-8"))
    for k, v in pack.items():
        for w in RESIDUE_WORDS:
            if w in v:
                hits.append(f"lang/{f.name} 键 {k}：值含残留词「{w}」→ {v}")

# 5b) 设置/备份 UI 源码：剥掉注释行与 Diag 行后扫字符串面。
def strip_non_user_lines(text):
    out, in_block = [], False
    for line in text.splitlines():
        s = line.strip()
        if in_block:
            if "*/" in s:
                in_block = False
            continue
        if s.startswith("/*"):
            if "*/" not in s[2:]:
                in_block = True
            continue
        if s.startswith("//"):
            continue
        if "diag::" in line or "diag!" in line:
            continue
        out.append(line)
    return out

for rel in ["src/settings.rs", "src/backup.rs"]:
    p = web / rel
    if not p.exists():
        continue
    lines = strip_non_user_lines(p.read_text(encoding="utf-8"))
    for i, line in enumerate(lines, 1):
        for w in RESIDUE_WORDS:
            if w in line:
                hits.append(f"{rel}（剥注释后第 {i} 行）：含残留词「{w}」→ {line.strip()[:80]}")

if hits:
    for h in hits:
        print(f"✗ 残留扫描命中：{h}")
    sys.exit(1)
print("✓ 残留扫描：五包值 + 设置/备份源码字符串无已移除概念残留")
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 6) 标题面构造门禁（标题胶囊全面重构后立） ---
# 6a) 标题面禁内距左右分写：标题的左右对称由「padding-
# inline 单值」构造保证，控制器源码（title.rs /
# title_controller.rs）与标题 CSS 规则里不得出现
# padding-left/right 或 paddingLeft/Right 分写。
# 6b) 禁旧标题桥符号残留：titleText / titleLatch /
# syncTitleLayout 是已删除的多写者桥协议，src 全域（剥
# 行注释后）不得再出现——出现即说明旧写者被带回。
python3 - "$WEB" <<'PYEOF'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
hits = []

def code_lines(text):
    # 剥行注释（Rust // 与桥内 JS // 同形；块注释内的历史
    # 提及不算代码残留，与第 5 节口径一致的精神）
    return [l for l in text.splitlines() if not l.strip().startswith("//")]

SPLIT = ["padding-left", "padding-right", "paddingLeft", "paddingRight"]
for rel in ["src/editor/title.rs", "src/editor/title_controller.rs"]:
    p = web / rel
    if not p.exists():
        hits.append(f"{rel} 缺失")
        continue
    for i, line in enumerate(code_lines(p.read_text(encoding="utf-8")), 1):
        for w in SPLIT:
            if w in line:
                hits.append(f"{rel}（剥注释后第 {i} 行）：标题面内距分写「{w}」→ {line.strip()[:80]}")

styles = web / "styles"
for f in sorted(styles.glob("*.css")):
    for i, line in enumerate(f.read_text(encoding="utf-8").splitlines(), 1):
        if "editor-title" in line:
            for w in ["padding-left", "padding-right"]:
                if w in line:
                    hits.append(f"styles/{f.name} 第 {i} 行：标题规则内距分写「{w}」")

BANNED = ["titleText", "titleLatch", "syncTitleLayout"]
for p in sorted((web / "src").rglob("*.rs")):
    rel = p.relative_to(web)
    for i, line in enumerate(code_lines(p.read_text(encoding="utf-8")), 1):
        for w in BANNED:
            if w in line:
                hits.append(f"{rel}（剥注释后第 {i} 行）：旧标题桥符号「{w}」残留 → {line.strip()[:80]}")

if hits:
    for h in hits:
        print(f"✗ 标题门禁命中：{h}")
    sys.exit(1)
print("✓ 标题门禁：标题面无内距分写、旧标题桥符号零残留")
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 7) i18n 深检：占位符一致 / 僵尸键 / 重复键（硬门禁）+ 疑似漏译（警告） ---
# 7d) 重复键（2026-12-07 卫生清零立）：JSON 后值覆盖使重复
# 键解析后不可见，加载时查原始键序，任一重复判失败；口径
# 全文见共源文件头 7d。
# 7a) 占位符跨包一致：{name} 是 tf() 的插值面，某包漏写
# 或多写会让该语言渲染缺量/多量，同一键的占位符集合
# 五包必须齐平。
# 7b) 僵尸键：键在消费面零命中 = 无代码引用，判失败，
# 删键或补引用。消费面有二、取并集：（i）Web src 全域
# （*.rs）以键界正则（前后非 [A-Za-z0-9_.]——下划线与
# 点同属键内字符，防 list.expand 命中 list.expand_n 一
# 类前缀误报）；（ii）原生 App（rust/apps/ios/app 的
# *.swift）——语言包自原生 i18n I1 起同时供原生消费
# （构建时原样拷入 .app/lang），Swift 侧只认
# Lang.t(/Lang.tf( 调用实参内的纯字符串字面量。
# 动态键口径（2026-11-27 CI 连红根治，旧「实参字面量扫描即完备」已证伪）：
# Swift 侧存在三类动态引用，字面量扫描误判为僵尸：
#  D1 计算属性/函数返回字面量键、调用方 Lang.t(变量)——
#     bridge.linkStateKey（switch 返回 bridge.state_*）；
#     循环变量取自同域字面量数组（slash.group_*）；
#  D2 Lang.t("前缀" + 变量) 拼接——scopeName 的 "bridge.scope_" + scope，
#     scope 值域来自配对协议（中继 bridge/relay/worker.js 枚举
#     write/ops、默认 read），Swift 内无字面量；
#  D3 键作函数参数传入、函数内 Lang.t(参数)——
#     weatherCard(titleKey:/hintKey:) 的 settings.weather_* 四键。
# 解析规则：声明体 return 字面量 / 同域 for-in 字面量数组 /
# 调用点实参字面量 / 前缀+后缀（后缀取自 Swift + 中继 JS 语料，
# 仅当前缀+后缀恰为包内键时认领）。D2 后缀语料法有误报可能
# （无关字面量恰等于某后缀会掩盖真僵尸），故每条动态认领
# 都逐条打 log 供复核；新增动态形态时须同步扩展本节解析。
# 与键同名的巧合串（如文件名 "export.pdf"）不在 Lang.t 实参
# 内、不算引用。
# 7c) 疑似漏译仅警告：非中文包值与 zh-CN 完全相同且含
# 汉字——繁简同字/专名同形多为正常，只列示不判失败。
# 已逐键定性并登记于 scripts/i18n_7c_exemptions.txt 的
# 同值对只计豁免数、不再列示；登记集与实算集的恒等由
# verify_ios.sh [9] 组棘轮断言。
# 实现共源（2026-11-27 移植批）：本节 python 已抽为
# scripts/i18n_deep_check.py，verify_ios.sh [9] 组同读
# 同一实现（bridge.pair_expired 从原生无此门滑过被 CI
# 抓到后立）；本节只调用，禁止在此再嵌副本。动态形态
# D4（声明体拼接）/ D5（Lang.t(函数调用)）/ D6（成员绑
# 定溯源）为同日扩展，D7（数据表 *Key 字段认领）为
# I4/I5 批（2026-11-28）扩展，口径全文见共源文件头。
python3 "$ROOT/scripts/i18n_deep_check.py" "$WEB" "$ROOT"
[ $? -ne 0 ] && FAIL=1

# --- 8) dist 体积预算门（批 13 P-D4，只落门禁不切构建） ---
# 预算依据：构建 cf1420c69b 实测 dist 总计 4,821,730 B、
# wasm 3,402,741 B，预算取实测 +5% 取整。体积结构性下降的
# 两项已登记待启用（本批不切换）：① build.sh 加 wasm-opt
# -Oz——须链尾全量冒烟背书后另行固化；② 图标出 192/512
# 压缩档（现单文件 Mynoteicon.png 约 1.25MB，占 dist 约
# 26%）。启用任一项后按新实测下调预算并更新此注释。
# 2026-11-24 重定基线：其后功能增长（第五/六轮链尾各批、
# 批 11 性能、封面统一派生、批 12 W-3 天气）使 wasm 达
# 3,589,923 B、dist 5,017,371 B（构建 8a987721e0 实测），
# 增长逐项可归因、非异常膨胀；预算按同口径（实测 +5%）
# 重定。批 12 后续项再增长时按实测续更此注释。
# 2026-11-24 再重定：8a987721e0 之后落地的 B 组余项、
# 去兼容第四/五步（模型单形化 + manifest 类型建模）、
# SW 更新提示、救援层与 panic 取证钩使 wasm 达
# 3,774,658 B、dist 5,241,206 B（与现行生产构建
# 57f59539a3 同尺寸实测），逐项可归因；预算按同口径
# （实测 +5%）续更。
# 2026-11-25 再重定：现行生产 95e831830d（wasm
# 3,868,039 B）之后落地批 14 二轮拆分（editor 模块树
# 拆分、二分实测 3556cfc 构建 wasm 3,905,726 B）与
# Diag 页改版（存储升级：等级维/按天归档/自动删除/
# 视窗页导出 + DiagLogPage 新页）使 wasm 达 3,995,786 B、
# dist 5,466,709 B（本机构建实测），增长逐项可归因；
# 预算按同口径（实测 +5%）续更。
DIST_BUDGET=5740044
WASM_BUDGET=4431872
# 2026-12-07 修复批线 1 续更（fix_md_enter_blur_commit）：
# 实测主 wasm 4,425,502 B，超旧预算 4,407,296 B 共
# 18,206 B；归因 = 组字复位/beforeinput 主路/焦点转移
# 提交判定/Diag L1 决策链/骨架 nbsp 等 Web 面增量，
# 逐项可归因。按 8 KiB 粒度续加 24,576（3×8 KiB）→
# 4,431,872（实测 +6,370 B 余量）；DIST 未触顶不动。
# 2026-12-06 MD 双态/待办翻勾/块级公式批续更（90d3294c
# + ac6a7cb9 等）：干净重建实测主 wasm 4,405,154 B，超
# 旧预算 4,399,104 B 共 6,050 B；归因 = 待办预览翻勾、
# divider 双态、slash mathBlock、预览勾选源码去 disabled
# 等 Web 面增量，逐项可归因、非异常膨胀。按立门口径的
# 8 KiB 粒度续加 8,192（1×8 KiB）→ 4,407,296（实测
# +2,142 B 余量）；DIST 未触顶不动。
# 2026-12-04 体积根治重定标（chore/wasm-size-govern，
# govern_wasm_size_20261204.md）：构建链固化两项结构性
# 杠杆——build.sh 加 binaryen 133 钉版 wasm-opt -Oz 后
# 优化段（批 13 登记待启用多年、本批落定；主/Worker 两
# 产物、特性开关限目标可发集）+ build.rs CSS 空白折叠
# （chore 审计已验未落的第二顺位杠杆）。tree 同机构建
# 实测主 wasm 4,185,903 B（治理前批四合并实测
# 4,772,590、−586,687/−12.3%：wasm-opt ≈−571 KB +
# CSS 折叠 −15,448，逐项可归因）；dist 7,067,908 B。
# 主预算按立门口径（实测 +5%、8 KiB 取整）重定标
# 4,399,104、余量 213,201 B——此后抬顶须先过治理报告
# 候选清单（editor.js minifier 为第一候选）、不许以放
# 宽预算吸收增长或工具漂移（rustc 与 binaryen 双钉版）。
# DIST_BUDGET 未触顶不动。
# 2026-12-04 合流批四续更（deploy/web-merge-batch4：
# §65 展开计数格式化 + §66 多选禁选 + §67 卡面对齐 +
# §68 标签恢复 + §69 直角高亮防回潮合入）：合并构建
# 实测 wasm 4,772,590 B，超旧预算 2,517 B；定标链逐
# 点实测归因（同环境同口径，基点 8ac1bc6a 重建与上
# 批报告值逐值一致 4,769,289 B）：展开计数 countfmt
# 单点 +1,091、多选禁选 CSS +128、卡面对齐 CSS
# +128、标签恢复（斜杠表项/图标/applyInline 前缀分
# 支）+1,954、§69 与 §54 补登零增量，合计 +3,301 B，
# 逐项可归因、非异常膨胀；主预算按归因增长以 8 KiB
# 粒度续加 8,192（1×8 KiB）→ 4,778,265；DIST 实测
# 7,880,998 B 未触顶不动。
# 2026-12-03 合流批二轮续更（deploy/web-merge-batch2：
# 多选勾选框左置改位 + B-5 续项只读打开合入）：合并
# 构建实测 wasm 4,765,424 B，较一轮批合并实测
# 4,751,261 B 增 14,163 B，与只读打开线单线归因
# +14,096 B 同量级互证（只读打开落点/接管看守/门面
# 写门 + 五语四键；勾选框改位为 CSS/结构微调），逐项
# 可归因；主预算按归因增长以 8 KiB 粒度续加 16,384
# （2×8 KiB）→ 4,770,073；DIST 未触顶不动。
# 2026-12-03 合并终定（合流批 × B-5/B-8 并入后）：
# 合并构建实测 wasm 4,751,261 B，较合流批单线实测
# 4,716,834 B 增 34,427 B，与 B-5/B-8 单线归因
# +34,577 B 同量级互证（B-5 镜像导出面 + B-8 签名
# 引用化），逐项可归因；主预算按归因增长以 8 KiB
# 粒度续加 32,768（4×8 KiB）→ 4,753,689；DIST 未
# 触顶不动。
# 2026-12-03 Web 合流批续更（deploy/web-merge-batch：
# 线B 搜索 LRU + 线D 双写计数 + B-2 附件覆盖校验 +
# B-4 逐篇隔离 + B-7/B-1 保存链单篇化 + 线F 备份流
# 式写 + P-05 合并导入 + P-07 高级页收纳合入生产分
# 支）：合并构建实测 wasm 4,716,834 B，超旧预算
# 208,905 B，归因 = 八线功能面增量（core 合并计划/
# 流式组包器/搜索缓存/settings 预览与高级页等），逐
# 项可归因、非异常膨胀；主预算按归因增长以 8 KiB
# 粒度续加 212,992（26×8 KiB）→ 4,720,921；DIST
# 未触顶不动。
# 2026-12-03 B-5/B-8 批续更（fix_b5_b8_prod，随合流
# 批并入）：同 rustc 1.99.0、同生产口径下，生产分支
# 尖 b755e536 构建实测 wasm 4,504,521 B，本批达
# 4,539,098 B（+34,577 B），逐项可归因于本批 Web
# 代码增长——B-5 镜像只读组装 + 镜像导出单点 + 占
# 用页阈值出口状态机与五语文案消费点；B-8 为签名按
# 引用化、体积中性。非编译器漂移（同分支尖同机构建
# 对照实测；与主线同批归因 +35,981 B 同量级互证）。
# 并入合流批后主预算按合并构建实测终定（见本节末
# 合并续更记账）。
# 2026-12-03 列表多选合入续更（impl_list_multiselect
# 合入生产分支）：合并构建实测 wasm 4,504,362 B，
# 超旧预算 94,737 B，归因 = 多选功能面（list.rs 长按
# 仲裁/多选管线 + main.rs 操作栏/打包面板/组撤销接线
# + export.rs 分段/合并文档 + recycle.rs 批量软删 +
# core zip_store）与本机构建环境差（同批 body 根模型
# 条目实证同源环境差可达 ±31 KB 级）；主预算按归因
# 增长以 8 KiB 粒度续加 96 KiB（12×8 KiB）→
# 4,507,929；DIST 未触顶不动。
# 2026-12-02 诊断覆盖合流续更（feat_web_diag_decision_
# coverage 合入开屏线）：合并构建实测 wasm 4,408,593 B，
# 归因 = 诊断线约 110 处决策记行 +39,187（其单线实测
# 4,403,487、超旧预算 18,438，主线已裁按实增上调不砍
# 记行）+ 开屏线后段（节奏锚点/单色/动效承载）+5,106；
# 合并超旧预算 23,544，主预算按归因增长续加 24 KiB
# （3×8 KiB、沿先例粒度）→ 4,409,625；DIST 未触顶不动。
# 2026-12-02 body 根模型批续更（fix_web_splash_
# body_model）：本机构建实测 4,364,300 B。同环境基
# 线复测（84b8bd09 原样重建）4,362,223 B——较上批
# 报告值 4,330,474 的 +31,749 为构建环境差（clang
# 顶替链差异、非代码增量，同批双建对照实证）；本
# 批代码增量仅 +2,077 B（fg 清理槽 JS 串 + use_
# drop 同步清理 + 渐变改指 body 的串面）。主预算按
# 实测增量（环境差 31,749 + 代码 2,077 = 33,826）
# 续加 → 4,385,049；DIST 未触顶不动。
# 2026-12-02 开屏页化批续更（feat_web_splash_rust_
# page）：同 rustc 1.99.0 口径主 wasm 实测 4,330,474 B
# （含开屏期整页不绘条件样式），较生产 26181247df
# （4,244,854 B）增长 85,620 B，逐
# 项归因（双 wasm 段级实测）：数据段 +35,008 B = 开
# 屏脸 SVG 常量 28,208（自 index.html 迁入 splash_
# art.rs——全站总字节守恒面：index 同步减 38 KB+；
# splash_art.rs 后于 fix_web_splash_single_file 并入
# splash.rs 常量单源，字节面不变）
# + styles/splash.css 剥注释副本约 1.7 KB + splash
# .rs 的 fg/时间线 eval JS 串与相位格式串约 4 KB +
# 杂项串；代码段 +49,643 B = SplashPage 组件与三
# effect（挂载/就绪/退出门）、apply_root_gradient、
# distribute_theme_color（web-sys DOM 分发）与派生
# effect 渐变分支的新代码（Dioxus 泛型单态化口径）。
# 主预算按归因增长续加 88 KiB（11×8 KiB、沿先例粒
# 度）→ 4,351,223；DIST 实测未触顶不动。
# 2026-11-28 0.9.70 批续更：同 rustc 1.99.0 口径下
# 主 wasm 自 e420a91 实测 4,214,431 B 增长至
# 4,230,813 B（+16,382 B），逐项可归因于本批 Web
# 代码增长——骨架闪根治的 MEDIA_URL_CACHE 同步直
# 达（缓存定义/同步种子/探查/回填）与选图动效的
# BlobMedia 反应式重载 + 代际守卫 + ops 选图尺寸
# 预登记；本批其余线（玻璃/顶行簇为 CSS、状态栏/
# 桥卡片为原生）不入主 wasm。非编译器漂移（同版
# rustc 对照实测）。主预算按归因增长续加 16 KiB
# （2×8 KiB、沿续加先例），DIST_BUDGET 未触顶不
# 动。
# 2026-11-28 CI 误红定因（预算值不变）：本预算按
# rustc 1.99.0 构建实测标定；CI 工具链浮动 stable 升
# 1.100.1（2026-11-25 发布）后，同源码主 wasm 实测
# 4,247,489 B（+33,058 B / +0.78%，纯编译器代码生成
# 漂移、无代码回归），超预算 27,338 B 致 CI 红。根治
# = CI 工具链钉版 1.99.0（见 .github/workflows/
# moment-rust-web.yml 注释与 docs/reports/
# fix_ci_red_0969.md）；今后升级工具链须同笔按实测
# 重定本预算，不许以放宽预算吸收编译器漂移。
# 2026-11-28 口径恢复批续更：sqlite 构建自 0.9.63
# （9b2efd68ee 实测 4,210,674 B）后未再出包，其间 Web
# 各批（浅色背景/画廊添加瓦/启动指纹缓存等，均只在默
# 认构建上量过）与本批 caliber gate 门代码使带旗标
# 主 wasm 实测 4,215,642 B，较上代 sqlite 实测增长
# 4,968 B，逐项可归因；主预算按归因增长续加 8 KiB。
# 2026-11-29 0.9.74 批续更：主 wasm 实测 4,256,505 B
# 超旧预算 4,236,535 共 19,970 B，逐项归因（同
# rustc 1.99.0 口径、本机同路径定标链逐点实测）：
# 对 0.9.72 生产 4,232,352 B 增 +24,153 B = 0.9.73
# CoverImg 并入共享管线 +7,527（tree 实测、其中
# 3,344 B 为 0.9.73 既有超额）+ 字重两档 Web 面
# +1,664 + 备份流式重构（core 增量读/附件 sink/
# 泛型化）+12,702 + 首帧同步种子（两消费点渲染体
# 咨询）+1,364 + 本机/tree 口径残差 896；②③⑤线
# 与两笔真编译修复笔 wasm 零增量（定标链 ad70796
# 与 df4e9ec 同值 4,256,505 实证）。主预算按归因
# 增长续加 24 KiB（3×8 KiB、沿先例粒度）→
# 4,261,111；DIST 实测 7,158,805 B 未触顶不动。
# 2026-11-25 无痕被挡根治批续更：install 结构化分类 +
# 会话 IDB 降级 + 默认池探用 + 池指纹 Web Locks 串行化使
# 主 wasm 较生产 3a0665fb96（4,183,634 B）增长 15,947 B
# （实测 4,199,581 B），逐项可归因；主预算按归因增长续
# 加 16 KiB。
# 2026-11-25 SQLite 阶段二口径：dist 含 storage-worker
# 资产时（MOMENT_SQLITE=1 演练构建）另加引擎增量预算——
# spike 实测 Worker wasm（含 SQLite 本体）1,678,202 B、
# 应用 wasm 因 persist 桥增长约 36 KB，增量合计约
# 2.15 MB；增量预算取 2,300,000 B（含 bindgen 胶水与演练
# 台页），默认构建口径不变。阶段三切生产时按当时实测把
# 增量并入主预算重定基线。
# 2026-11-25 存储阻断批续更：呈现回调推送 + 接管 Worker
# 重建 + 池分区指纹使主 wasm 较生产 144273dc91（4,170,246
# B）增长 7,336 B（实测 4,177,582 B）、dist 实测 8,040,331
# B 超旧口径 287 B；增量预算按归因增长续加 16 KiB。
SQLITE_DIST_ALLOWANCE=2365536
# 2026-11-25 无痕被挡根治批续更：Worker 侧步位分类与
# 默认池探用使 dist 总计较阻断批实测 8,040,331 B 增长
# 56,696 B（实测 8,097,027 B；主 wasm 增量已计入主预算
# 续更，余为 Worker wasm 与胶水增长），逐项可归因；增量
# 预算续加 48 KiB。
# 2026-11-25 瘦身批续记：图标单源化启用——manifest/index/
# sw 改用 192/512 衍生图（29,754 / 203,632 B），dist 不再
# 携带 1.25 MB 原图，总体积只降不升，预算上限不变。
if [ -d "$DIST" ]; then
  if [ -d "$DIST/storage-worker" ]; then
    DIST_BUDGET=$((DIST_BUDGET + SQLITE_DIST_ALLOWANCE))
  fi
  TOTAL_BYTES="$(find "$DIST" -type f -exec stat -c%s {} + | awk '{s+=$1} END {print s}')"
  WASM_BYTES="$(stat -c%s "$WASM" 2>/dev/null || echo 0)"
  if [ "$TOTAL_BYTES" -le "$DIST_BUDGET" ]; then
    ok "dist 体积 $TOTAL_BYTES B ≤ 预算 $DIST_BUDGET B"
  else
    bad "dist 体积 $TOTAL_BYTES B 超预算 $DIST_BUDGET B（依据见第 8 节注释）"
  fi
  if [ "$WASM_BYTES" -le "$WASM_BUDGET" ]; then
    ok "wasm 体积 $WASM_BYTES B ≤ 预算 $WASM_BUDGET B"
  else
    bad "wasm 体积 $WASM_BYTES B 超预算 $WASM_BUDGET B（依据见第 8 节注释）"
  fi
fi

# --- 9) 串行同帧防回归静态锁（编辑→列表，审计恢复集 (a) 后立） ---
# 行为侧判据在 probe_page_transitions 的「防回归判据组
# （串行同帧语义）」；本节守两条源码级结构不变量，防
# #14 重叠交接（离页层 fixed + 列表预挂载 + 挂载/翻转
# 解耦——审计定罪的白带唯一结构差异）以改代码的形式
# 回归：
#   (i) .editor-stage.leaving 规则不得含 position:fixed
#       ——离页编辑器必须在流内以当前页身份出场；
#   (ii) main.rs 列表渲染分支必须以 editor_slot.is_none()
#       为门——槽位在场即不挂列表，列表挂载只发生在
#       提交帧与卸载、翻色同帧。
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False

css = (web / "styles/base.css").read_text(encoding="utf-8")
m = re.search(r"\.editor-stage\.leaving\s*\{([^}]*)\}", css)
if not m:
    print("✗ 防回归静态锁 (i)：styles/base.css 未找到 .editor-stage.leaving 规则，无法确认离页舞台在流内")
    fail = True
elif re.search(r"position\s*:\s*fixed", m.group(1)):
    print("✗ 防回归静态锁 (i) 违反：styles/base.css 的 .editor-stage.leaving 含 position:fixed——离页舞台必须在流内（串行同帧语义不变量），#14 重叠交接的 fixed 离页层不得回归")
    fail = True
else:
    print("✓ 防回归静态锁 (i)：.editor-stage.leaving 无 position:fixed（离页舞台在流内）")

main = (web / "src/main.rs").read_text(encoding="utf-8")
if re.search(r"else if editor_slot\.is_none\(\)", main):
    print("✓ 防回归静态锁 (ii)：main.rs 列表渲染分支以 editor_slot.is_none() 为门")
else:
    print("✗ 防回归静态锁 (ii) 违反：main.rs 列表渲染分支未以 editor_slot.is_none() 为门——槽位口径是串行同帧交换的挂载门，改动须连同 Nav 时序一起评审")
    fail = True

sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 10) 备份确认底表进场无位移静态锁（sheetIn 去位移后立） ---
# sheetIn 原 from 带 translateY(20px) 位移：该 transform
# 在进场动画结束后仍持续作用，与底表底部全幅渲染冲突，
# 为确认弹窗底部实心栏的真机定案根因（2026-11-23 去除
# 位移后用户真机确认底部渲染恢复正常）。本节守两条源码
# 级结构不变量，改动须连同底表进场呈现一起评审：
#   (i) @keyframes sheetIn 规则块内不得出现 transform
#       声明——进场只许 opacity 淡入；
#   (ii) .backup-modal 的 animation 声明必须仍指向
#       sheetIn——防整条动画被误删或换名绕过 (i)。
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False

css = (web / "styles/panels.css").read_text(encoding="utf-8")

m = re.search(r"@keyframes\s+sheetIn\s*\{", css)
if not m:
    print("✗ 底表进场静态锁 (i)：styles/panels.css 未找到 @keyframes sheetIn，无法确认进场无位移")
    fail = True
else:
    # 花括号配平提取整个关键帧块（from/to 内层各有嵌套）
    depth = 0
    end = None
    for i in range(m.end() - 1, len(css)):
        if css[i] == "{":
            depth += 1
        elif css[i] == "}":
            depth -= 1
            if depth == 0:
                end = i
                break
    block = css[m.start():end + 1] if end is not None else ""
    if re.search(r"transform\s*:", block):
        print("✗ 底表进场静态锁 (i) 违反：@keyframes sheetIn 含 transform 声明——进场只许 opacity 淡入；位移动画与底表底部全幅渲染冲突（确认弹窗底部实心栏真机定案根因），不得再给该底表进场加位移/缩放")
        fail = True
    else:
        print("✓ 底表进场静态锁 (i)：@keyframes sheetIn 无 transform（仅 opacity 淡入）")

m2 = re.search(r"\.backup-modal\s*\{([^}]*)\}", css)
anim = re.search(r"animation\s*:\s*([^;]+)", m2.group(1)) if m2 else None
if not m2:
    print("✗ 底表进场静态锁 (ii)：styles/panels.css 未找到 .backup-modal 规则，无法确认进场动画指向")
    fail = True
elif not anim:
    print("✗ 底表进场静态锁 (ii) 违反：.backup-modal 无 animation 声明——进场动画须保留并指向 sheetIn（仅淡入），整条删除须连同底表进场呈现一起评审")
    fail = True
elif not re.search(r"\bsheetIn\b", anim.group(1)):
    print("✗ 底表进场静态锁 (ii) 违反：.backup-modal 的 animation 未指向 sheetIn——换名会绕过 (i) 的位移检查，改名须连同本节一并评审")
    fail = True
else:
    print("✓ 底表进场静态锁 (ii)：.backup-modal 的 animation 仍指向 sheetIn")

sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 11) 根色写入收口静态锁（2026-11-24 图片页化后改） ---
# 根色写入只经 main.rs 的唯一写者；editor 侧两处先行写入
# （换色 apply_bg_color、scheme 分支）是既定形态——先行值
# = effective_bg 直算（派生已退化为页面状态纯函数、
# target = base，先行与派生同值），以变量 t 落盘。本节
# 守两条源码级不变量，改动须连同根色派生一起评审：
#   (i) editor 模块（editor.rs + editor/ 子模块树，批 14
#       二轮拆分后按模块树计、三轮 hooks 子目录以 rglob
#       覆盖）中 apply_root_bg 出现次数
#       恰为 2，且两处均为 crate::apply_root_bg(Some(t))
#       形态——新增
#       直调点（自算色值绕开派生同值口径）、旧形态直
#       调、注释顺带提及都会使计数/形态不合而判红；
#   (ii) src 全域零残留锁：压暗栈（DimStack/DimLayer/
#       DimGuard）、浮层在场派生输入（LightboxPresence、
#       derive_root_target）、LBX 打点（log_lbx）与浮层
#       本体（lightbox/Lightbox/LBX/lbx 诸形态）已于图
#       片页化时整删——任何 .rs 文件（含注释）再现任一
#       已退役符号即判红，防死代码以注释/残桩形态回潮。
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False

editor = (web / "src/editor.rs").read_text(encoding="utf-8")
for p in sorted((web / "src/editor").rglob("*.rs")):
    editor += p.read_text(encoding="utf-8")
hits = re.findall(r"apply_root_bg", editor)
calls = re.findall(r"crate::apply_root_bg\(Some\(t\)\)", editor)
if len(hits) == 2 and len(calls) == 2:
    print("✓ 根色收口静态锁 (i)：editor 模块的 apply_root_bg 仅两处既有先行写入点（effective_bg 直算同值落盘）、无其他出现")
else:
    print(f"✗ 根色收口静态锁 (i) 违反：editor 模块中 apply_root_bg 出现 {len(hits)} 次、合法形态 {len(calls)} 次（应各为 2）——editor 侧先行写入只准 effective_bg 直算同值后以变量落盘，新增直调点/旧形态直调/注释提及均须连同根色派生一起评审")
    fail = True

RETIRED = re.compile(r"DimStack|DimLayer|DimGuard|LightboxPresence|derive_root_target|log_lbx|[Ll]ightbox|LBX|lbx")
bad = []
for p in sorted((web / "src").rglob("*.rs")):
    if RETIRED.search(p.read_text(encoding="utf-8")):
        bad.append(str(p.relative_to(web / "src")))
if bad:
    print("✗ 根色收口静态锁 (ii) 违反：src 出现已退役符号残留（" + "、".join(bad) + "）——压暗栈/浮层在场派生输入/LBX 打点已整删，不得以代码或注释形态复活")
    fail = True
else:
    print("✓ 根色收口静态锁 (ii)：src 全域无已退役符号残留（压暗栈/浮层在场输入/LBX 打点零残留）")

sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 12) 页面过渡统一机制静态锁（2026-11-24 顶栏根治） ---
# 全应用页面过渡只有一套机制（diagnose_settings_topbar
# .md）：前进 go 即刻挂载、返回 go_back 本页本体在流内
# 出场 + 提交点翻转/恢复滚动/打提交普查。旧栈式快照交
# 接（即刻提交 + fixed 离页层重挂快照、滚动不管理）已
# 整套退役，本节守三条源码级不变量：
#   (i) styles 四文件不得再有 .page-leaving 规则块；
#       main.rs 不得再有 stack_current_page /
#       render_leaving_page 标识符与 page-leaving 渲染
#       串（diag.rs CENSUS 的同名计数是恒 0 哨兵，不在
#       本节扫描面内）；
#   (ii) main.rs 的 on_back 调用点必须全部经 go_back
#       （不得有 on_back 直调 go 的即刻提交形态），且
#       go_back 调用点不少于 5（诊断/语言/备份/设置/
#       图片五页返回）；
#   (iii) 组件页提交打点（TRANS {name} -> committed）
#       与 fn go_back 必须在场（提交普查不得静默退化）；
#   (iv) 进/出场动画落点统一（2026-11-24 过渡一致性审
#       计 D-1，diagnose_transition_consistency.md）：
#       五个组件页（设置/备份/图片/诊断/语言）的动画只
#       挂内容层（page-content + page-slide-in/out，
#       PageHead 静止，原版 SettingsView/BackupView 口
#       径）；main.rs 不得再有根层落点形态（根 div 以
#       closing 在 page-slide-out/page-enter 间切换——
#       诊断/语言曾如此、整页连页头滑动，与同级页不一
#       致）。列表根 .page-enter 是另一回事（整页根填
#       充口径，base.css 注释在案），不在本条扫描面。
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False

css_all = ""
for name in ("tokens", "base", "editor", "panels"):
    css_all += (web / "styles" / f"{name}.css").read_text(encoding="utf-8")
main = (web / "src/main.rs").read_text(encoding="utf-8")

bad = []
if re.search(r"\.page-leaving\s*\{", css_all):
    bad.append("styles 出现 .page-leaving 规则块")
for ident in ("stack_current_page", "render_leaving_page", 'class: "page-leaving"'):
    if ident in main:
        bad.append(f"main.rs 出现 {ident}")
if bad:
    print("✗ 过渡统一静态锁 (i) 违反：" + "；".join(bad) + "——栈式快照交接已整套退役，离页层/快照渲染不得以任何形态复活（确诊见 diagnose_settings_topbar.md）")
    fail = True
else:
    print("✓ 过渡统一静态锁 (i)：styles 无 .page-leaving 规则、main.rs 无快照交接标识符与离页层渲染串")

bad_back = re.findall(r"on_back: move \|_\| nav\.go\(", main)
good_back = re.findall(r"on_back: move \|_\| nav\.go_back\(", main)
if bad_back or len(good_back) < 5:
    print(f"✗ 过渡统一静态锁 (ii) 违反：on_back 直调 go {len(bad_back)} 处、经 go_back {len(good_back)} 处（应 0 / ≥5）——全部返回必须走 go_back 的提交点语义，即刻提交的返回是顶栏截断的确诊根因")
    fail = True
else:
    print(f"✓ 过渡统一静态锁 (ii)：全部 on_back 经 go_back（{len(good_back)} 处）、无即刻提交返回")

if "fn go_back" not in main or "TRANS {name} -> committed gen={g}" not in main:
    print("✗ 过渡统一静态锁 (iii) 违反：fn go_back 或组件页 committed 打点缺失——返回提交点与其实测打点不得退化/静默删除")
    fail = True
else:
    print("✓ 过渡统一静态锁 (iii)：go_back 与组件页 committed 提交打点在场")

settings = (web / "src/settings.rs").read_text(encoding="utf-8")
n_in = (main + settings).count("page-content page-slide-in")
n_out = (main + settings).count("page-content page-slide-out")
root_form = 'if closing { "page-slide-out" } else { "page-enter" }' in main
if n_in < 5 or n_out < 5 or root_form:
    print(f"✗ 过渡统一静态锁 (iv) 违反：内容层 page-slide-in {n_in} 处 / page-slide-out {n_out} 处（应各 ≥5：设置/备份/图片/诊断/语言），根层落点形态 {'在场' if root_form else '不在场'}——进/出场动画只挂内容层、PageHead 静止（审计 D-1），根层整页滑动不得复活")
    fail = True
else:
    print(f"✓ 过渡统一静态锁 (iv)：五页动画落点统一在内容层（slide-in {n_in} / slide-out {n_out}）、无根层落点形态")

sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 13) 救援层呈现收敛静态锁（2026-11-24 救援层与现行机制统一） ---
# 救援层在 index.html 外壳内联、与应用解耦（应用死了也
# 要能出面板），故不能引用 tokens.css 令牌——收敛靠同
# 值复刻 + 本节逐值对齐锁守：外壳数值与应用令牌任一侧
# 改动而另一侧没跟，本节判红。守五条不变量：
#   (i) 遮罩 #mn-rescue 的 background 必须 transparent
#       （与 .backup-modal-scrim 同口径、无压暗）；退
#       役值（0.45 压暗、0.92 旧玻璃浅值）全文件零残
#       留；底表玻璃两值（浅/深均 0.84，2026-11-28
#       透出再改判值：三档统一 16%）在外壳只许各出
#       现三次（卡 + 两条提示条同款复刻处）；
#   (ii) 面板卡 .mn-rescue-card 六条规则（基础浅/深 +
#       @supports 浅/深 + @supports-not + reduced-
#       transparency，级联序同 tokens.css）的
#       background（仅四条带底色者）必须与确认弹窗底
#       表底色 var(--glass-overlay-bg) 的四值逐值相
#       等；滤镜须与底表同口径逐段对齐
#       --glass-overlay-filter（玻璃段浅/深同值、基
#       础与降级段 none，2026-11-25 用户指示卡补模
#       糊）；底表 background 来源若不再是该变量，
#       本节一并判红须连同评审；
#   (iii) 卡的 animation 必须指向 mnRescueIn 且时长
#       0.25s（--motion-sheet 250ms 同口径）；
#   (iv) @keyframes mnRescueIn 块内不得有 transform
#       ——进场仅 opacity 淡入（与第 10 节 sheetIn 同理）；
#   (v) 两条提示条（#mn-swupd / #mn-rescue-bar）与
#       应用 toast（.backup-toast）逐值对齐：底色八
#       值全级联（tokens 四值 + base.css 提实四值）、
#       滤镜/边框/圆角/字色/钮值/进场（mnSwupdIn 关
#       键帧体与 toastSlideUpBar 同值、时长曲线走
#       --motion-pop/--motion-spring），旧条值零残留；
#       按下态（2026-11-25 扩）：两条四钮自带
#       -webkit-tap-highlight-color: transparent +
#       border-radius 999px（--radius-999 同值）+
#       :active 底（动作钮 --fill-accent-10、关闭钮
#       --fill-hover-strong 同值复刻），救援面板动作
#       钮自带 tap 透明 + :active opacity 0.75，应
#       用 .undo-toast-btn 以 var 形态同步同口径。
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False

html = (web / "index.html").read_text(encoding="utf-8")
tokens = (web / "styles/tokens.css").read_text(encoding="utf-8")
panels = (web / "styles/panels.css").read_text(encoding="utf-8")

def balanced(text, start):
    depth = 0
    for i in range(start, len(text)):
        if text[i] == "{":
            depth += 1
        elif text[i] == "}":
            depth -= 1
            if depth == 0:
                return text[start:i + 1]
    return ""

def norm(v):
    return re.sub(r"\s+", "", v).lower()

# 底表侧：.backup-modal 的 background 必须仍取
# var(--glass-overlay-bg)——底色来源变了须连同本节评审。
sm = re.search(r"\.backup-modal\s*\{([^}]*)\}", panels)
if not sm or "background: var(--glass-overlay-bg)" not in sm.group(1):
    print("✗ 救援呈现静态锁：panels.css .backup-modal 的 background 不是 var(--glass-overlay-bg)，底表底色来源已变，须连同本节一并评审")
    fail = True
else:
    print("✓ 救援呈现静态锁：底表 .backup-modal 底色来源为 var(--glass-overlay-bg)")

# 令牌侧：--glass-overlay-bg 在 tokens.css 出现四次，顺
# 序即级联序：基础浅 #ffffff、深 #1c1c1e、@supports
# 浅/深 rgba 0.84/0.84（2026-11-28 透出再改判值：
# 三档统一 16%；初改判 0.55/0.55、parity 代
# 0.84/0.94）。
toks = [norm(v) for v in re.findall(r"--glass-overlay-bg\s*:\s*(#[0-9a-fA-F]{6}|rgba\([^)]*\))", tokens)]
if len(toks) != 4:
    print(f"✗ 救援呈现静态锁：tokens.css 的 --glass-overlay-bg 出现 {len(toks)} 次（应 4：基础浅/深 + @supports 浅/深），无法对齐")
    fail = True
    toks = None

# (i) 遮罩透明 + 退役值零残留
m = re.search(r"#mn-rescue\s*\{([^}]*)\}", html)
if not m:
    print("✗ 救援呈现静态锁 (i)：index.html 未找到 #mn-rescue 规则")
    fail = True
elif not re.search(r"background\s*:\s*transparent", m.group(1)):
    print("✗ 救援呈现静态锁 (i) 违反：#mn-rescue 遮罩非 transparent——救援面板遮罩与备份确认弹窗同口径（透明、无压暗），压暗呈现不得回归")
    fail = True
else:
    print("✓ 救援呈现静态锁 (i)：#mn-rescue 遮罩 transparent（无压暗）")
# 值检查只读 CSS 本体：注释散文里提及数值不算呈现值。
html_nc = re.sub(r"/\*.*?\*/", "", html, flags=re.S)
RETIRED = ["rgba(0, 0, 0, 0.45)", "rgba(255, 255, 255, 0.92)"]
resid = [v for v in RETIRED if v in html_nc]
if resid:
    print("✗ 救援呈现静态锁 (i) 违反：index.html 残留退役呈现值 " + "、".join(resid) + "（压暗/旧玻璃浅值已收敛退役，零残留）")
    fail = True
else:
    print("✓ 救援呈现静态锁 (i)：退役压暗/旧玻璃浅值零残留")
# 底表玻璃两值现为底表/toast 同款值（2026-11-28 透出
# 再改判：浅/深均 0.84；初改判 0.55/0.55、parity 代
# 0.84/0.94）——只许在同款复刻处出现：面板卡
# @supports 一处 + 两条提示条 @supports 各一处。
for gv in ["rgba(255, 255, 255, 0.84)", "rgba(28, 28, 30, 0.84)"]:
    n = html_nc.count(gv)
    if n != 3:
        print(f"✗ 救援呈现静态锁 (i) 违反：底表玻璃值 {gv} 在 index.html 出现 {n} 次（应恰 3：卡底色复刻 1 + 两条提示条 @supports 复刻各 1），不得在外壳他处复用")
        fail = True
    else:
        print(f"✓ 救援呈现静态锁 (i)：底表玻璃值 {gv} 仅同款复刻三处（卡 + 两条）")

# (ii)(iii) 面板卡六条规则（基础浅/深 + @supports
# 浅/深 + @supports-not + reduced-transparency，出
# 现序须与 tokens.css 令牌级联序一致）
cards = [mm.group(1) for mm in re.finditer(r"#mn-rescue\s+\.mn-rescue-card\s*\{([^}]*)\}", html)]
if len(cards) != 6:
    print(f"✗ 救援呈现静态锁 (ii)：.mn-rescue-card 规则出现 {len(cards)} 条（应 6：基础浅/深 + @supports 浅/深 + @supports-not + reduced-transparency），无法确认底色/滤镜收敛")
    fail = True
else:
    def bg_of(rule):
        mm = re.search(r"background\s*:\s*(#[0-9a-fA-F]{6}|rgba\([^)]*\))", rule)
        return norm(mm.group(1)) if mm else None
    card_bgs = [b for b in (bg_of(c) for c in cards) if b is not None]
    if toks and card_bgs != toks:
        print(f"✗ 救援呈现静态锁 (ii) 违反：面板卡底色序列 {card_bgs} 与底表 --glass-overlay-bg 级联 {toks} 不逐值相等——面板底色须与确认弹窗底表同款，外壳与令牌任一侧改色须两侧同改")
        fail = True
    else:
        print(f"✓ 救援呈现静态锁 (ii)：面板卡底色与确认弹窗底表 --glass-overlay-bg 逐值相等（{' / '.join(toks or [])}）")
    # 滤镜逐段对齐（2026-11-25 卡补模糊）：六段的
    # backdrop-filter（含 -webkit- 前缀、两形须同值）
    # = [基础浅 none, 基础深 none, 玻璃浅, 玻璃深,
    # @supports-not none, reduced-transparency none]，
    # 玻璃两值取 tokens --glass-overlay-filter 浅/深。
    card_filters = [norm(v) for v in re.findall(r"--glass-overlay-filter\s*:\s*([^;]+);", tokens)]
    if len(card_filters) != 2:
        print(f"✗ 救援呈现静态锁 (ii)：tokens.css 的 --glass-overlay-filter 出现 {len(card_filters)} 次（应 2：浅/深），无法对齐面板卡滤镜")
        fail = True
    else:
        exp_filters = ["none", "none", card_filters[0], card_filters[1], "none", "none"]
        got_filters = [[norm(v) for v in re.findall(r"(?:-webkit-)?backdrop-filter\s*:\s*([^;]+);", c)] for c in cards]
        badf = [i for i, (g, e) in enumerate(zip(got_filters, exp_filters)) if g != [e, e]]
        if badf:
            print(f"✗ 救援呈现静态锁 (ii) 违反：面板卡滤镜段 {badf} 与底表 --glass-overlay-filter 级联 {exp_filters} 不逐段相等——卡须与确认底表同口径带滤镜（玻璃段同值复刻、基础/降级段 none），实测 {got_filters}")
            fail = True
        else:
            print("✓ 救援呈现静态锁 (ii)：面板卡滤镜六段与 --glass-overlay-filter 逐段相等（玻璃浅/深同值、基础/降级 none）")
    anim = re.search(r"animation\s*:\s*([^;]+)", cards[0])
    if not anim or "mnRescueIn" not in anim.group(1) or "0.25s" not in anim.group(1):
        print("✗ 救援呈现静态锁 (iii) 违反：.mn-rescue-card 的 animation 未指向 mnRescueIn 0.25s——进场须与确认底表单一口径（250ms 仅淡入），整条删除/换名/改时长须连同本节一并评审")
        fail = True
    else:
        print("✓ 救援呈现静态锁 (iii)：面板进场指向 mnRescueIn 0.25s")

# (iv) mnRescueIn 关键帧无 transform
mk = re.search(r"@keyframes\s+mnRescueIn\s*\{", html)
if not mk:
    print("✗ 救援呈现静态锁 (iv)：index.html 未找到 @keyframes mnRescueIn")
    fail = True
else:
    block = balanced(html, mk.start())
    if re.search(r"transform\s*:", block):
        print("✗ 救援呈现静态锁 (iv) 违反：@keyframes mnRescueIn 含 transform——进场仅许 opacity 淡入（与 sheetIn 同理），位移不得回归")
        fail = True
    else:
        print("✓ 救援呈现静态锁 (iv)：@keyframes mnRescueIn 无 transform（仅 opacity 淡入）")

# (v) 两条提示条与应用 toast 逐值对齐
base = (web / "styles/base.css").read_text(encoding="utf-8")

# toast 侧锚点：.backup-toast 的规格来源形态——来源变
# 了，提示条的收敛基准须连同本节一并评审。
tm = re.search(r"\.backup-toast\s*\{([^}]*)\}", base)
toast_anchors = ["background: var(--glass-overlay-bg)", "backdrop-filter: var(--glass-overlay-filter)",
                 "border: 0.5px solid var(--glass-overlay-border)", "border-radius: var(--radius-28)",
                 "animation: toastSlideUpBar var(--motion-pop) var(--motion-spring)"]
if not tm or any(a not in tm.group(1) for a in toast_anchors):
    print("✗ 救援呈现静态锁 (v)：base.css .backup-toast 规格来源形态已变（非 --glass-overlay-* + --radius-28 + toastSlideUpBar 令牌口径），提示条收敛基准须连同本节一并评审")
    fail = True
else:
    print("✓ 救援呈现静态锁 (v)：toast .backup-toast 规格来源为令牌口径")

def tok_vals(name, src):
    return [norm(v) for v in re.findall(re.escape(name) + r"\s*:\s*(#[0-9a-fA-F]{6}|rgba\([^)]*\))", src)]

def tok_raw(name, src):
    mm = re.search(re.escape(name) + r"\s*:\s*([^;]+);", src)
    return norm(mm.group(1)) if mm else None

borders = tok_vals("--glass-overlay-border", tokens)   # [浅, 深]
filters = [norm(v) for v in re.findall(r"--glass-overlay-filter\s*:\s*([^;]+);", tokens)]  # [浅, 深]
base_bg = tok_vals("--glass-overlay-bg", base)         # base.css 提实四值 [not浅, not深, rt浅, rt深]
textmains = tok_vals("--text-main", tokens)            # [浅, 深]
radius = tok_raw("--radius-28", tokens)
pop = tok_raw("--motion-pop", tokens)
spring = tok_raw("--motion-spring", tokens)
accent = tok_raw("--color-accent", tokens)
font14 = tok_raw("--font-14", tokens)
spec_ok = bool(toks) and len(borders) == 2 and len(filters) == 2 and len(base_bg) == 4 \
    and len(textmains) == 2 and all([radius, pop, spring, accent, font14])
if not spec_ok:
    print(f"✗ 救援呈现静态锁 (v)：toast 规格令牌抽取不全（border {len(borders)}/2、filter {len(filters)}/2、base 提实 bg {len(base_bg)}/4、text-main {len(textmains)}/2），无法对齐")
    fail = True
else:
    exp_bg = toks + base_bg

    def bg_of2(rule):
        mm = re.search(r"background\s*:\s*(#[0-9a-fA-F]{6}|rgba\([^)]*\))", rule)
        return norm(mm.group(1)) if mm else None

    for sel, btnsel in [("#mn-swupd", "#mn-swupd .mn-swupd-btn"), ("#mn-rescue-bar", "#mn-rescue-bar .mn-rescue-bar-btn")]:
        rules = [mm.group(1) for mm in re.finditer(re.escape(sel) + r"\s*\{([^}]*)\}", html_nc)]
        if len(rules) != 8:
            print(f"✗ 救援呈现静态锁 (v) 违反：{sel} 规则出现 {len(rules)} 条（应 8：基础浅/深 + @supports 浅/深 + @supports-not 浅/深 + reduced-transparency 浅/深），无法确认与 toast 全级联收敛")
            fail = True
            continue
        bgs = [bg_of2(r) for r in rules]
        if bgs != exp_bg:
            print(f"✗ 救援呈现静态锁 (v) 违反：{sel} 底色序列 {bgs} 与 toast 底色全级联 {exp_bg} 不逐值相等——外壳与应用任一侧改色须两侧同改")
            fail = True
        else:
            print(f"✓ 救援呈现静态锁 (v)：{sel} 底色八值与 toast 全级联逐值相等")
        b0, b1 = norm(rules[0]), norm(rules[1])
        want0 = [f"border-radius:{radius}", "padding:14px16px", f"border:0.5pxsolid{borders[0]}",
                 f"backdrop-filter:{filters[0]}", f"color:{textmains[0]}", f"font-size:{font14}",
                 "bottom:calc(env(safe-area-inset-bottom)+16px)"]
        miss = [w for w in want0 if w not in b0]
        anim = re.search(r"animation\s*:\s*([^;]+)", rules[0])
        if not anim or "mnSwupdIn" not in anim.group(1) or pop not in norm(anim.group(1)) or spring not in norm(anim.group(1)):
            miss.append("animation(mnSwupdIn + motion-pop + motion-spring)")
        if "box-shadow" in rules[0]:
            miss.append("box-shadow 应无（toast 无阴影）")
        want1 = [f"border-color:{borders[1]}", f"backdrop-filter:{filters[1]}", f"color:{textmains[1]}"]
        miss += [w for w in want1 if w not in b1]
        for idx in (4, 6):
            if "backdrop-filter:none" not in norm(rules[idx]):
                miss.append(f"第 {idx + 1} 条规则 backdrop-filter 应 none（提实口径）")
        if miss:
            print(f"✗ 救援呈现静态锁 (v) 违反：{sel} 基础/深色规则缺 toast 同值项：" + "、".join(miss))
            fail = True
        else:
            print(f"✓ 救援呈现静态锁 (v)：{sel} 圆角/内距/边框/滤镜/字色/安全区/进场与 toast 同值、无阴影")
        bm = re.search(re.escape(btnsel) + r"\s*\{([^}]*)\}", html_nc)
        # 改判注（feat_font_weight_system_two_grade，2026-11-29）：字重两档改判后救援壳钮与 .undo-toast-btn 同归粗体 700，本项期望随改判 600 → 700（应用侧为 var(--font-weight-bold) 形态、壳内独立面直用字面 700，同值关系不变）。
        bwant = [f"color:{accent}", "font-weight:700", "padding:6px10px", f"font-size:{font14}", "margin:-6px-4px-6px0"]
        if not bm or [w for w in bwant if w not in norm(bm.group(1))]:
            print(f"✗ 救援呈现静态锁 (v) 违反：{btnsel} 未与 toast 动作钮 .undo-toast-btn 同值（色/字重/内距/字号/负边距）")
            fail = True
        else:
            print(f"✓ 救援呈现静态锁 (v)：{btnsel} 与 .undo-toast-btn 同值")

    # (v) 按下态扩锁（2026-11-25 真机报更新条「点击更
    # 新」按下呈方形）：外壳钮必须自带 tap-highlight
    # 透明（不借应用 base.css 全局 * 规则——外壳须在
    # 应用未挂载时也成立）+ 胶囊圆角 + :active 底，
    # 值与令牌同值；应用 .undo-toast-btn 以 var 形态
    # 同步；救援面板动作钮同病同治（tap 透明 +
    # :active 压暗，其圆角 14px 为既有值不另锁）。
    r999 = tok_raw("--radius-999", tokens)
    fa10 = tok_vals("--fill-accent-10", tokens)
    fhs = tok_vals("--fill-hover-strong", tokens)
    if not r999 or len(fa10) != 1 or len(fhs) != 1:
        print(f"✗ 救援呈现静态锁 (v) 违反：按下态令牌抽取不全（radius-999 {r999}、fill-accent-10 {len(fa10)}/1、fill-hover-strong {len(fhs)}/1），无法对齐")
        fail = True
    else:
        def bg_norm(rule):
            mm = re.search(r"background\s*:\s*(#[0-9a-fA-F]{6}|rgba\([^)]*\))", rule)
            return norm(mm.group(1)) if mm else None
        press_fail = []
        for bsel, csel in [("#mn-swupd .mn-swupd-btn", "#mn-swupd .mn-swupd-close"),
                           ("#mn-rescue-bar .mn-rescue-bar-btn", "#mn-rescue-bar .mn-rescue-bar-close")]:
            for s, act_bg in [(bsel, fa10[0]), (csel, fhs[0])]:
                m1 = re.search(re.escape(s) + r"\s*\{([^}]*)\}", html_nc)
                if not m1 or "-webkit-tap-highlight-color:transparent" not in norm(m1.group(1)) or f"border-radius:{r999}" not in norm(m1.group(1)):
                    press_fail.append(f"{s} 缺 tap-highlight 透明或胶囊圆角")
                m2 = re.search(re.escape(s) + r":active\s*\{([^}]*)\}", html_nc)
                if not m2 or bg_norm(m2.group(1)) != act_bg:
                    press_fail.append(f"{s}:active 底非令牌同值（应 {act_bg}）")
        pm = re.search(r"#mn-rescue\s+\.mn-rescue-actions\s+button\s*\{([^}]*)\}", html_nc)
        if not pm or "-webkit-tap-highlight-color:transparent" not in norm(pm.group(1)):
            press_fail.append("救援面板动作钮缺 tap-highlight 透明")
        pa = re.search(r"#mn-rescue\s+\.mn-rescue-actions\s+button:active\s*\{([^}]*)\}", html_nc)
        if not pa or "opacity:0.75" not in norm(pa.group(1)):
            press_fail.append("救援面板动作钮缺 :active opacity 0.75")
        um = re.search(r"\.undo-toast-btn\s*\{([^}]*)\}", base)
        if not um or "border-radius:var(--radius-999)" not in norm(um.group(1)) or "-webkit-tap-highlight-color:transparent" not in norm(um.group(1)):
            press_fail.append("应用 .undo-toast-btn 未同步圆角/tap 透明")
        ua = re.search(r"\.undo-toast-btn:active\s*\{([^}]*)\}", base)
        if not ua or "background:var(--fill-accent-10)" not in norm(ua.group(1)):
            press_fail.append("应用 .undo-toast-btn 缺 :active 底 var(--fill-accent-10)")
        if press_fail:
            print("✗ 救援呈现静态锁 (v) 违反：外壳钮按下态未自带/未同值——" + "、".join(press_fail))
            fail = True
        else:
            print("✓ 救援呈现静态锁 (v)：两条四钮 + 救援面板钮按下态自带（tap 透明/圆角/:active 与令牌同值）、.undo-toast-btn 同步")

    # 进场关键帧体与 toastSlideUpBar 同值（名不同：外
    # 壳 mnSwupdIn 为两条共用、属外壳内部名）。
    def kf(src, name):
        mm = re.search(r"@keyframes\s+" + name + r"\s*\{", src)
        if not mm:
            return None
        blk = balanced(src, mm.start())
        return norm(blk[blk.index("{"):]) if "{" in blk else None

    bar_kf = kf(html_nc, "mnSwupdIn")
    if bar_kf is None or bar_kf != kf(base, "toastSlideUpBar"):
        print("✗ 救援呈现静态锁 (v) 违反：@keyframes mnSwupdIn 帧体与 toast 的 toastSlideUpBar 不逐值相等——进场位移/缩放形态须与 toast 同值")
        fail = True
    else:
        print("✓ 救援呈现静态锁 (v)：mnSwupdIn 关键帧体与 toastSlideUpBar 逐值相等")

    RETIRED_BAR = ["rgba(255, 255, 255, 0.85)", "rgba(28, 28, 30, 0.88)", "blur(20px)", "0.28s",
                   "cubic-bezier(0.22, 0.61, 0.36, 1)", "0 10px 32px rgba(0, 0, 0, 0.18)"]
    resid = [v for v in RETIRED_BAR if v in html_nc]
    if resid:
        print("✗ 救援呈现静态锁 (v) 违反：index.html 残留提示条退役值 " + "、".join(resid) + "（旧玻璃/旧曲线/旧阴影已收敛退役，零残留）")
        fail = True
    else:
        print("✓ 救援呈现静态锁 (v)：提示条退役值零残留")

# (vi) 编辑器手势提示条 .gesture-hint 不得带 box-shadow
# （与 toast 无阴影同口径：半透明模糊晕会在浅色页底上
# 漫成渐变灰带、洗淡条周正文——2026-11-25 真机定案，
# box A/B/C 单变量对照证阴影贡献 100%）。
panels = (web / "styles/panels.css").read_text(encoding="utf-8")
gm = re.search(r"\.gesture-hint\s*\{([^}]*)\}", panels)
if not gm:
    print("✗ 救援呈现静态锁 (vi)：panels.css 未找到 .gesture-hint 规则")
    fail = True
elif "box-shadow" in gm.group(1):
    print("✗ 救援呈现静态锁 (vi) 违反：.gesture-hint 带 box-shadow——提示条阴影晕不得回归（与 toast 无阴影同口径）")
    fail = True
else:
    print("✓ 救援呈现静态锁 (vi)：.gesture-hint 无 box-shadow")

# (vii) 救援层安全区锁（fix_rescue_safearea_census，
# 用户 2026-11-28 实报救援弹窗安全区适配问题）：
# 面板与救援条的安全距必须逐边消费运行时
# env(safe-area-inset-*)——面板四边 env+20、救援
# 条底 env+16、两侧 max(16px, env)；写死边距
# （面板 padding:20px 简写 / 条 left:16px 直写）
# 判红。病灶：旧形态只在顶/底消费 env、两侧写
# 死——竖屏左右 inset 恒 0 无感，横屏挖孔侧
# inset 约 59 时卡/条钻入挖孔区。本锁守四边消
# 费形态（机制面），不守任何设备数值。
def rule_of(sel):
    mm = re.search(re.escape(sel) + r"\s*\{([^}]*)\}", html_nc)
    return norm(mm.group(1)) if mm else None

sa_fail = []
rp = rule_of("#mn-rescue")
if rp is None:
    sa_fail.append("#mn-rescue 规则缺失")
else:
    for edge in ["top", "right", "bottom", "left"]:
        if f"padding-{edge}:calc(env(safe-area-inset-{edge})+20px)" not in rp:
            sa_fail.append(f"#mn-rescue padding-{edge} 未消费 env(safe-area-inset-{edge})")
    if "padding:20px" in rp:
        sa_fail.append("#mn-rescue 残留 padding:20px 简写（四边须逐边 env+20）")
rb = rule_of("#mn-rescue-bar")
if rb is None:
    sa_fail.append("#mn-rescue-bar 规则缺失")
else:
    if "bottom:calc(env(safe-area-inset-bottom)+16px)" not in rb:
        sa_fail.append("#mn-rescue-bar bottom 未消费 env(safe-area-inset-bottom)")
    for edge in ["left", "right"]:
        if f"{edge}:max(16px,env(safe-area-inset-{edge}))" not in rb:
            sa_fail.append(f"#mn-rescue-bar {edge} 未取 max(16px, env(safe-area-inset-{edge}))")
    if "left:16px" in rb or "right:16px" in rb:
        sa_fail.append("#mn-rescue-bar 残留 left/right:16px 写死边距")
if sa_fail:
    print("✗ 救援呈现静态锁 (vii) 违反：救援层安全距未按四边 env 口径消费——" + "、".join(sa_fail))
    fail = True
else:
    print("✓ 救援呈现静态锁 (vii)：面板四边 env+20、救援条底 env+16/两侧 max(16px, env)，无写死边距")

sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 14) 桥 JS 语法门（批 14 P-D5 合流项） ---
# editor.js 经 include_str! 编译期装载（bridge.rs），
# Rust 侧只当字符串、语法错 cargo 不拦；本节以
# node --check 作唯一语法门。node 不在 PATH 时打印
# 跳过、不判红（无 node 的 CI 环境同口径）。
JS_FILE="$WEB/src/editor/js/editor.js"
if command -v node >/dev/null 2>&1; then
  if node --check "$JS_FILE" 2>/dev/null; then
    ok "桥 JS 语法门：editor.js node --check 通过"
  else
    bad "桥 JS 语法门：editor.js 语法错误（node --check 输出如下）"
    node --check "$JS_FILE" 2>&1 | head -12
  fi
else
  echo "⊘ 桥 JS 语法门跳过（node 不在 PATH）"
fi

# --- 15) SQLite 阶段二静态锁（存储 Worker + persist 门面切换面） ---
# 源级（恒查）：Worker crate 与门面在位、build.sh 的
# MOMENT_SQLITE 构建段与 sw CORE 注入串在位、消费面调用
# 点不得再直引 idb 存储函数（blob_url 纯函数除外）。
SWK="$ROOT/rust/apps/storage-worker"
for f in "$SWK/Cargo.toml" "$SWK/src/lib.rs" "$SWK/web/worker.js" "$SWK/web/index.html"; do
  [ -f "$f" ] || bad "存储 Worker 缺失：$f"
done
[ -f "$WEB/src/persist.rs" ] || bad "persist 门面缺失：src/persist.rs"
grep -q '^mod persist;' "$WEB/src/main.rs" || bad "main.rs 未声明 mod persist"
grep -q -- '--features sqlite-backend' "$WEB/build.sh" || bad "build.sh 缺 sqlite-backend 构建分支"
grep -q 'storage-worker/pkg/moment_storage_worker_bg.wasm' "$WEB/build.sh" || bad "build.sh 缺 Worker 资产 sw 注入串"
grep -q 'cmd == "migrate"' "$SWK/src/lib.rs" 2>/dev/null || grep -q '"migrate" =>' "$SWK/src/lib.rs" \
  || bad "存储 Worker 缺 migrate 命令面"
RESIDUE="$(grep -rnE 'idb::(save_memos|load_state|save_all|save_manifest|put_attachment|get_attachment|get_all_attachments)' \
  "$WEB/src" --include='*.rs' | grep -vE '/(idb|persist)\.rs:' || true)"
if [ -z "$RESIDUE" ]; then
  ok "阶段二静态锁：Worker/门面在位，消费面已全经 persist（idb 直引零残留）"
else
  bad "消费面仍直引 idb 存储函数（应经 persist 门面）："
  echo "$RESIDUE" | head -8
fi
# 阶段三呈现统一（2026-11-25）：存储状态呈现走 persist
# 回调推送（500ms 轮询已删）、阻断层底色根色同源 +
# sheetIn 进场（确认底表/救援层单一口径）。
grep -q 'fn notify_state' "$WEB/src/persist.rs" || bad "persist 缺状态 notify 入口（呈现同步应经回调推送）"
grep -q 'persist::set_state_listener' "$WEB/src/main.rs" || bad "main.rs 未注册 persist 状态回调"
if grep -q 'sleep_ms(500)' "$WEB/src/main.rs"; then bad "main.rs 残留 500ms 存储状态轮询（应经 persist 回调推送）"; fi
grep -q '.storage-blocked { .*background: var(--mn-root-bg, var(--primary-bg))' "$WEB/styles/panels.css" \
  || bad ".storage-blocked 底色未走根色同源表达式 var(--mn-root-bg, var(--primary-bg))"
grep -q '.storage-blocked { .*animation: sheetIn var(--motion-sheet) var(--motion-spring) both' "$WEB/styles/panels.css" \
  || bad ".storage-blocked 进场未对齐 sheetIn 单一口径"
# 接管根治（2026-11-25 真机缺陷）：等待重试须重建
# Worker（同实例反复 install 在 WebKit 拿不到已释放句
# 柄）、occupied 行带 install 失败分类打点。
grep -q 'fn reset_bridge' "$WEB/src/persist.rs" || bad "persist 缺 Worker 重建入口（接管重试应重建 Worker）"
# install 失败分类与降级（2026-11-25 无痕定案）：分类在
# Worker 按 SAHPool 步位结构化完成（occupied 只认
# handle 步）、主线程删文案子串匹配、Unavailable 在
# wait_ready 立即转轨、dual 会话 IDB 降级标记在位、
# 默认池在 Worker 显式特判 + 候选探用在位。
grep -q 'fn classify_install_error' "$SWK/src/lib.rs" || bad "storage-worker 缺 install 结构化分类入口 classify_install_error"
grep -q 'self.step == "handle"' "$SWK/src/lib.rs" || bad "storage-worker occupied 判定未收口到 handle 步"
grep -q 'fn resolve_default_pool' "$SWK/src/lib.rs" || bad "storage-worker 缺默认池探用解析 resolve_default_pool"
grep -q 'opfs-sahpool-default' "$SWK/src/lib.rs" || bad "storage-worker 缺现网默认池候选目录 opfs-sahpool-default"
# 改名批 2（2026-11-26）：新名池 opfs-moment 为现行默认、
# 旧名池/旧库文件仅作搬运来源（migrate_pool 整池搬运、
# 校验后删旧），现行库文件名 moment.db。
grep -q '"opfs-moment"' "$SWK/src/lib.rs" || bad "storage-worker 缺新名默认池 opfs-moment"
grep -q 'fn migrate_pool' "$SWK/src/lib.rs" || bad "storage-worker 缺整池改名搬运 migrate_pool"
grep -q 'const DB_NAME: &str = "moment.db"' "$SWK/src/lib.rs" || bad "storage-worker 现行库文件名不是 moment.db"
grep -q 'LEGACY_DB_NAME' "$SWK/src/lib.rs" || bad "storage-worker 缺旧库文件搬运来源 LEGACY_DB_NAME"
grep -q 'step={} name={}' "$WEB/src/persist.rs" || bad "persist Diag 行缺结构化分类字段（step/name）"
grep -q 'InitOutcome::Unavailable' "$WEB/src/persist.rs" || bad "persist 缺 Unavailable 分流（wait_ready 应立即转轨）"
grep -q 'SESSION_IDB_ONLY' "$WEB/src/persist.rs" || bad "persist 缺会话 IDB 降级标记 SESSION_IDB_ONLY"
grep -q 'session idb fallback' "$WEB/src/persist.rs" || bad "persist 缺会话降级 Diag 行（session idb fallback）"
if grep -q 'fn install_error_kind' "$WEB/src/persist.rs"; then bad "persist 残留 install_error_kind 文案子串匹配（应由 Worker 结构化分类取代）"; fi
# 池分区指纹（2026-11-25）：池命名对齐浏览器分区边界
# ——主线程解析 localStorage 指纹键、Worker 按指纹开后
# 缀目录的独立池；默认池路径不变（存量不换池）。
grep -q 'moment_pool_v1' "$WEB/src/persist.rs" || bad "persist 缺池分区指纹键 moment_pool_v1"
grep -q 'fn resolve_pool_id' "$WEB/src/persist.rs" || bad "persist 缺池 id 解析入口"
grep -q 'opfs-moment-' "$ROOT/rust/apps/storage-worker/src/lib.rs" || bad "storage-worker 未按指纹参数化新名池目录"
grep -q 'opfs-sahpool-' "$ROOT/rust/apps/storage-worker/src/lib.rs" || bad "storage-worker 缺旧名指纹池搬运来源"
# 口径恢复门（2026-11-28 定案，fix_sqlite_caliber_
# restore）：库纪元判旧 + 门面强制重迁——Worker 三个
# 全量写入面（migrate/import_library/save_sync）盖纪
# 元、migration_status 回报 epoch_stale、persist 据之
# 触发 force_migrate 并分开记 caliber gate 两行；
# build.sh 旗标默认 1（生产口径防呆，=0 仅本地调试、
# 产物禁部署）。
grep -q 'pub const LIBRARY_EPOCH' "$SWK/src/lib.rs" || bad "storage-worker 缺库纪元常数 LIBRARY_EPOCH（口径恢复门）"
grep -q 'fn library_epoch_stale' "$SWK/src/lib.rs" || bad "storage-worker 缺纪元判旧纯函数 library_epoch_stale"
grep -q '"epoch_stale"' "$SWK/src/lib.rs" || bad "storage-worker migration_status 未回报 epoch_stale"
EPOCH_STAMPS="$(grep -c 'LIBRARY_EPOCH_KEY, LIBRARY_EPOCH' "$SWK/src/lib.rs")"
[ "$EPOCH_STAMPS" -ge 3 ] || bad "storage-worker 盖纪元点位不足 3（migrate/import/save_sync 三面应齐）：$EPOCH_STAMPS"
grep -q 'caliber gate: pre-restore library epoch stale' "$WEB/src/persist.rs" || bad "persist 缺 caliber gate 触发行（epoch_stale 应触发强制重迁）"
grep -q 'caliber gate recovered' "$WEB/src/persist.rs" || bad "persist 缺 caliber gate 恢复行"
grep -q 'SQLITE_BUILD="${MOMENT_SQLITE:-1}"' "$WEB/build.sh" || bad "build.sh 旗标默认不是 1（生产口径：默认带 MOMENT_SQLITE）"
# 改名批 2 的 Web 侧两处搬运：localStorage 键由 index.html
# 首个经典脚本逐键搬运（新为准、确认后才删旧）；IDB 库名
# 由 idb.rs 首次开库时整库搬运（计数核对后删旧库、失败
# 回退旧名）。
grep -q "indexOf('mynote_')" "$WEB/index.html" || bad "index.html 缺 localStorage 键改名搬运段"
grep -q 'fn migrate_legacy_db' "$WEB/src/idb.rs" || bad "idb.rs 缺 IDB 库改名搬运 migrate_legacy_db"
grep -q 'const DB_NAME: &str = "moment-web"' "$WEB/src/idb.rs" || bad "idb.rs 现行库名不是 moment-web"
# dist 级（仅 sqlite 构建产物在场时查）：Worker 资产齐全
# 且三条资产都在 dist/sw.js 的 CORE 清单内（同戳换代）。
if [ -d "$DIST/storage-worker" ]; then
  for f in storage-worker/worker.js storage-worker/index.html \
           storage-worker/pkg/moment_storage_worker.js \
           storage-worker/pkg/moment_storage_worker_bg.wasm; do
    [ -f "$DIST/$f" ] || bad "sqlite dist 缺失：$f"
  done
  for a in './storage-worker/worker.js' './storage-worker/pkg/moment_storage_worker.js' './storage-worker/pkg/moment_storage_worker_bg.wasm'; do
    grep -qF "'$a'," "$DIST/sw.js" || bad "dist/sw.js CORE 未纳入 Worker 资产：$a"
  done
  [ $FAIL -eq 0 ] && ok "阶段二静态锁：sqlite dist Worker 资产齐全且在 sw CORE 内"
else
  echo "⊘ 阶段二 dist 级锁跳过（dist 无 storage-worker，非 sqlite 构建）"
fi

# --- 16) 真块型转换产出静态锁：2026-12-06 双态合流批退役 ---
# MD 双态模型（2026-12-05 定案）整替真型产出：斜杠 MD 项
# 产源码段落 + 编辑态/渲染态双态，apply_true_block_form 与
# split_inlines_by_line 随之退役（§83/§84 双态锁 + 退役负
# 对照承接本节判据面）。节号保留不重排。
ok "真块型静态锁已随 MD 双态退役（判据面归 §83/§84）"

# --- 17) 跨块选区外侧原子存活静态锁（fix_web_xsel_edge） ---
OPS="$WEB/src/editor/ops.rs"
MODEL="$WEB/src/editor/model.rs"
[ "$(grep -c 'fn outside_survives' "$MODEL")" -eq 1 ] || bad "model.rs outside_survives 定义须恰一处（契约单点）"
[ "$(grep -c 'outside_survives(block, from_start)' "$OPS")" -eq 2 ] || bad "ops.rs replaceRange 两路径须共用 outside_survives（from_start 侧调用须恰 2 处）"
[ "$(grep -c 'outside_survives(block, to_end)' "$OPS")" -eq 2 ] || bad "ops.rs replaceRange 两路径须共用 outside_survives（to_end 侧调用须恰 2 处）"
if grep -q '!from_start || is_atomic_class' "$OPS"; then bad "ops.rs 残留路径自带外侧存活条件（须收口 outside_survives 单点）"; fi
if grep -q '!to_end || is_atomic_class' "$OPS"; then bad "ops.rs 残留路径自带外侧存活条件（须收口 outside_survives 单点）"; fi
[ $FAIL -eq 0 ] && ok "跨块选区外侧存活静态锁：契约单点在位、两路径共用、无路径自带条件残留"

# --- 18) 前向删除块末合并静态锁（AUD-B-05，fix_forward_delete_merge） ---
DISP="$WEB/src/editor/dispatch.rs"
grep -q 'fn op_merge_forward' "$OPS" || bad "ops.rs 缺前向合并 op_merge_forward"
grep -q 'fn merge_forward_core' "$OPS" || bad "ops.rs 缺前向合并纯核心 merge_forward_core"
grep -q 'fn next_sibling' "$OPS" || bad "ops.rs 缺前向分类 next_sibling"
[ "$(grep -c "op: 'mergeForward'" "$JS_FILE")" -eq 2 ] || bad "editor.js mergeForward 发送须恰 2 处（通用支 + codeBlock/mdsrc 支）"
[ "$(grep -c "op: 'musicFocusNext'" "$JS_FILE")" -eq 1 ] || bad "editor.js musicFocusNext 发送须恰 1 处（音乐胶囊支）"
grep -q '"mergeForward" =>' "$DISP" || bad "dispatch.rs 缺 mergeForward 分发臂"
grep -q '"musicFocusNext" =>' "$DISP" || bad "dispatch.rs 缺 musicFocusNext 分发臂"
grep -q '"merge" | "mergeForward"' "$DISP" || bad "dispatch.rs 智能前缀尾扫名单缺 mergeForward（与 merge 同尾）"
[ $FAIL -eq 0 ] && ok "前向删除并块静态锁：纯核心 + 分类单点 + 双发送面 + 分发/尾扫名单齐全"

# --- 19) 全页面内容框对齐静态锁（2026-11-28 裁定） ---
# 内容框单点 = panels.css .page-content：顶
# calc(env(safe-area-inset-top) + 81px)、横
# var(--page-padding-x)（tokens.css 既有令牌）、底
# 40+安全区；除编辑/首页外各整页外框收敛于此。锁机
# 制不锁呈现：单点形态、令牌本体、顶距声明全 styles
# 恰一处、图片页不得再自持左右归零（其 contain 公式
# 不在本锁面，几何由 probe_lightbox_page 量测守）。
# 顶距沿革（2026-11-28 二次裁定，docs/reports/
# fix_web_frame_top_inset.md）：原裸值 126px 锁改判
# ——Web 页头底边 = 安全区 + 53，按自身几何取与原生
# 新标准同间隙（28）的 calc 式；旧裸值 126px 须全
# styles 零残留、新式须恰一处（.page-content 单点）。
grep -q '.page-content { padding: calc(env(safe-area-inset-top) + 81px) var(--page-padding-x) calc(40px + env(safe-area-inset-bottom)); }' "$WEB/styles/panels.css" \
  || bad ".page-content 内容框未按单点口径（顶 calc(安全区 + 81px) / 横 var(--page-padding-x) / 底 40+安全区）"
grep -q -- '--page-padding-x: 20px;' "$WEB/styles/tokens.css" || bad "tokens.css 缺 --page-padding-x 令牌（内容框横距单点）"
[ "$(grep -rho 'env(safe-area-inset-top) + 81px' "$WEB/styles" | wc -l)" -eq 1 ] || bad "styles 中顶距 calc(安全区 + 81px) 声明须恰一处（.page-content 单点）"
[ "$(grep -rho 'padding: 126px' "$WEB/styles" | wc -l)" -eq 0 ] || bad "styles 残留旧顶距裸值 126px（已改判 calc(安全区 + 81px)，须零残留）"
if grep '^\.img-page-content {' "$WEB/styles/panels.css" | grep -q 'padding-left: 0\|padding-right: 0'; then bad ".img-page-content 残留左右内距归零（图片页外框应随 .page-content 对齐设置口径）"; fi
[ $FAIL -eq 0 ] && ok "页面内容框对齐静态锁：单点在位、横距令牌同源、图片页外框已收敛"

# --- 20) Diag 当天环双端容量同值锁（2026-11-28 裁定） ---
# 当天环容量是双端口径事实：Web diag.rs CAP 为源、
# 原生 DiagLog appendEntry 裁剪点为镜像。300 行在桥
# 场景连跑日数分钟烧穿、早行被静默挤出（定案见
# docs/reports/diag_reachback_attribution.md），用户
# 裁定双端同步扩容 2000；任一端漂移即红（与
# verify_ios [12] J12-2 同锁对侧）。
# 取源沿革：DiagLog 原在 MomentApp.swift，上帝文件
# 拆分 B4（fbcac00）整段迁 MomentDiag.swift 时
# verify_ios 已改指、本脚本此行漏改，8c143c5 的 CI
# 复跑（账号 flagged 后首跑）即因此空提取假红——
# 2026-11-29 改指 MomentDiag.swift，锁值不变
# （定因见 docs/archive/ci-gates/ci_diag_8c143c5.md）。
WEBCAP=$(grep -oE 'const CAP: usize = [0-9]+' "$WEB/src/diag.rs" | grep -oE '[0-9]+$')
NATIVECAP=$(grep -oE 'today\.count > [0-9]+' "$ROOT/rust/apps/ios/app/MomentDiag.swift" | grep -oE '[0-9]+$' | head -1)
[ "$WEBCAP" = "2000" ] || bad "Web diag CAP 应为 2000（现 $WEBCAP）"
[ "$NATIVECAP" = "2000" ] || bad "原生 DiagLog 当天环上限应为 2000（现 $NATIVECAP）"
[ "$WEBCAP" = "$NATIVECAP" ] || bad "Diag 当天环双端容量漂移（Web $WEBCAP ≠ 原生 $NATIVECAP）"
[ $FAIL -eq 0 ] && ok "Diag 当天环双端容量同值锁：Web CAP = 原生环上限 = 2000"

# --- 21) 浅色默认背景同源锁（2026-11-28 裁定） ---
# 全页面浅色默认底色统一 #DAE3F0（与原生同批裁定）：
# 根令牌 --primary-bg 为单源；编辑器默认底（无自定义
# 色备忘的 effective_bg）同值复刻、与令牌值恒等对
# 账；外壳启动面经四轮改判（fullbleed → body 模型 →
# SVG 单件+根清零 → fix_web_splash_single_color 终
# 判）：开屏根页面色 = 单色——根段（MN-ROOT-GEN）
# body background-color 持开屏单色（浅 #1462C4、深
# 色 media 内 #131315，取值自 splash.rs 单色常量单
# 源），html 不指定 background（传播门开、color 向
# canvas 传播涂满含 chrome 区，与其它页面根色同机
# 制）；SVG 只承载 fg（场 def/底矩形已删、index 静
# 态片段 #mn-splash-static 与应用开屏页同件）；应
# 用期 claim（feat_web_splash_rust_page）：apply_
# root_bg 同拍内联 background-image:none、根色回令
# 牌值（静息值恒等面不变）；静态 theme-color 摘除
# （开屏期缺席、claim 由应用创建）——本节锁「根段
# 单色在位 + html 无 background + SVG 无场形态 +
# theme 静态面缺席 + 静息值与令牌恒等」；任一面漂
# 移或旧值（平垫层/边缘条/CSS 渐变背板/SVG 场）残
# 留即红。救援面底色不属本节（§13 锁其与底表令牌
# 的同值关系）。
TOK="$WEB/styles/tokens.css"
PB_VALUES=$(grep -oE '\--primary-bg: #[0-9a-fA-F]+' "$TOK" | grep -oE '#[0-9a-fA-F]+')
PB_LIGHT=$(echo "$PB_VALUES" | sed -n '1p')
PB_DARK=$(echo "$PB_VALUES" | sed -n '2p')
[ "${PB_LIGHT^^}" = "#DAE3F0" ] || bad "根令牌 --primary-bg 浅色值应为 #DAE3F0（现 $PB_LIGHT）"
[ "${PB_DARK^^}" = "#000000" ] || bad "根令牌 --primary-bg 深色值应保持 #000000（现 $PB_DARK）"
EDTOK=$(grep -oE '\--color-editor-bg: #[0-9a-fA-F]+' "$TOK" | grep -oE '#[0-9a-fA-F]+')
[ "${EDTOK^^}" = "${PB_LIGHT^^}" ] || bad "编辑器令牌 --color-editor-bg 应与 --primary-bg 同值（现 $EDTOK vs $PB_LIGHT）"
grep -q '"#DAE3F0"' "$WEB/src/editor.rs" || bad "editor.rs effective_bg 浅色默认字面量应为 #DAE3F0"
# 开屏面（fix_web_splash_single_color 改判）：根页面色 = 单色归根段 body——index 根段 body background-color 浅 #1462C4 / 深色 media 内 #131315（splash.rs 单色常量单源、gen-index --check 逐值对账）；html 不带任何 background 声明（传播门开）；SVG 只承载 fg（场形态零在位）；cover 声明在位（fixed inset:0 视口锚前提）；边缘条整套退役零残留。
grep -q 'id="mn-splash-static"' "$WEB/index.html" || bad "index 应含静态开屏片段 #mn-splash-static（背板首帧 = 开屏 fg SVG）"
grep -q 'body { background-color: #1462C4; }' "$WEB/index.html" || bad "index 根段 body 背景色应为开屏单色 #1462C4（浅，splash.rs 常量单源）"
grep -q 'body { background-color: #131315; }' "$WEB/index.html" || bad "index 根段深色 body 背景色应为开屏单色 #131315（深，splash.rs 常量单源）"
NFIELD=$(grep -c 'mn-splash-field' "$WEB/index.html")
[ "$NFIELD" -eq 0 ] || bad "index 不得含场形态 mn-splash-field（场已退出 SVG、根色归 body 单色；现 $NFIELD 处）"
grep -q 'data-mn-chrome' "$WEB/index.html" && bad "data-mn-chrome 状态规则应已退役（交接改 apply_root_bg 内联 background-image:none 同拍，feat_web_splash_rust_page）"
grep -q 'set_property("background-image", "none")' "$WEB/src/main.rs" || bad "apply_root_bg 应同拍写内联 background-image:none（claim 交接面）"
grep -q 'name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover"' "$WEB/index.html" || bad "viewport-fit=cover 声明缺失（fixed 视口锚前提）"
NBODYBG=$(grep -c 'body { background-color' "$WEB/index.html")
[ "$NBODYBG" -eq 2 ] || bad "根段 body background-color 应恰 2 处（浅 + 深色 media 各一、持有者 = body；现 $NBODYBG 处）"
NHTMLBG=$(grep -c 'html {[^}]*background' "$WEB/index.html")
[ "$NHTMLBG" -eq 0 ] || bad "html 不得带 background（持有者 = body、html 在场即破坏根背景传播；现 $NHTMLBG 处）"
NEDGE=$(grep -c 'mn-splash-edge' "$WEB/index.html")
[ "$NEDGE" -eq 0 ] || bad "边缘条应整套退役零残留（现 $NEDGE 处 mn-splash-edge）"
NSPLASHBG=$(grep -c '#mn-splash { background' "$WEB/index.html")
[ "$NSPLASHBG" -eq 0 ] || bad "#mn-splash 不得带 background（内容层不自带背景、根背景单画者）"
# theme-color 结构退役（feat_web_splash_rust_page）：静态
# meta 摘除——开屏期 meta 缺席（根单色经画布传播承载）；
# claim（单值根色落地）由应用 distribute_theme_color 创
# 建/写入 meta（main.rs 接通由 §51 锁）。index 内不得有
# 任何 theme-color 静态面。
NTHEME=$(grep -c 'name="theme-color"' "$WEB/index.html")
[ "$NTHEME" -eq 0 ] || bad "index.html 不得含静态 theme-color meta（开屏期缺席为结构定案，现 $NTHEME 处）"
# 开屏根字面量残量对账（改判）：外壳管理器整套退役后，
# index 内不得再有应用期根值字面量写者（旧 finishChrome
# 兜底的 '#DAE3F0'/'#000000' 形态归零）；根值唯一写者 =
# 应用 apply_root_bg。
NREST=$(grep -o "'#DAE3F0'" "$WEB/index.html" | wc -l)
[ "$NREST" -eq 0 ] || bad "外壳根字面量 '#DAE3F0' 应 0 处（管理器退役、无第二写者，现 $NREST 处）"
NRESTD=$(grep -o "'#000000'" "$WEB/index.html" | wc -l)
[ "$NRESTD" -eq 0 ] || bad "外壳根字面量 '#000000' 应 0 处（管理器退役、无第二写者，现 $NRESTD 处）"
NOLD=$(grep -ri 'f2f2f7' "$WEB/styles" | wc -l)
[ "$NOLD" -eq 0 ] || bad "旧根背景 #f2f2f7 在 styles 仍有 $NOLD 处残留"
NIDX=$(grep -oi 'f2f2f7' "$WEB/index.html" | wc -l)
[ "$NIDX" -eq 2 ] || bad "index.html 中 #f2f2f7 应恰 2 处（救援深色前景，现 $NIDX 处）"
NSRC=$(grep -ri '"#f2f2f7"' "$WEB/src" | wc -l)
[ "$NSRC" -eq 0 ] || bad "旧根背景 \"#f2f2f7\" 字面量在 src 仍有 $NSRC 处残留"
NFA=$(grep -ri 'fafafa' "$WEB/styles" "$WEB/src/editor.rs" | wc -l)
[ "$NFA" -eq 0 ] || bad "旧编辑器默认底 #fafafa 仍有 $NFA 处残留（styles + editor.rs）"
[ $FAIL -eq 0 ] && ok "浅色默认背景同源锁：--primary-bg 浅色 = #DAE3F0，编辑器默认底恒等；启动面 = 开屏根单色（根段 body #1462C4/深 #131315、html 无 background、SVG 只承载 fg 无场形态、静态 theme 缺席、cover 声明在位、边缘条零残留、#mn-splash 无 background）+ claim 内联撤 image 同拍回根值、旧值零残留"

# --- 22) 启动缓存面静态锁（fix_web_boot_latency） ---
# 病灶：资产固定名 + 平台默认 must-revalidate + sw 对
# js/wasm 网络优先——每次冷启都把 4MB wasm 押在网络上，
# 慢/不稳链路下启动被下载时长绑架（量测见报告）。根治
# 三件：内容寻址命名、_headers immutable 长缓存、sw 指
# 纹资产缓存优先。本节锁住三件的结构形态与同源对账，
# 防任一件回潮（裸名复活/规则缺失/分支顺序漂移）。
python3 - "$DIST" "$WEB" "$ROOT" <<'PYEOF'
import hashlib, pathlib, re, sys
dist, web, root = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]), pathlib.Path(sys.argv[3])
fail = []
def bad(m): fail.append(m)

jss = sorted(dist.glob("moment-web.*.js"))
wasms = sorted(dist.glob("*_bg.wasm"))
if len(jss) != 1: bad(f"dist 指纹胶水 JS 应恰 1 件（现 {len(jss)}）")
if len(wasms) != 1: bad(f"dist wasm 应恰 1 件（现 {len(wasms)}）")
if len(jss) == 1 and len(wasms) == 1:
    js, wasm = jss[0], wasms[0]
    m = re.fullmatch(r"moment-web\.([a-f0-9]{10})\.js", js.name)
    if not m:
        bad(f"胶水 JS 名不带指纹段：{js.name}")
    else:
        af = m.group(1)
        # 复算口径与 build.sh 推导定义恒等：胶水内嵌的指纹
        # wasm 名先还原为裸名，再对内容对取 md5（自引用内
        # 容无法一步自洽，见 build.sh 注释）。
        glue_norm = js.read_bytes().replace(f"moment-web-{af}_bg.wasm".encode(), b"moment-web_bg.wasm")
        expect = hashlib.md5(wasm.read_bytes() + glue_norm).hexdigest()[:10]
        if af != expect:
            bad(f"指纹 AF（{af}）≠ 内容对 md5 归一化复算（{expect}）")
        if wasm.name != f"moment-web-{af}_bg.wasm":
            bad(f"wasm 名应为 moment-web-{af}_bg.wasm（现 {wasm.name}）")
        idx = (dist / "index.html").read_text(encoding="utf-8")
        if f"from './moment-web.{af}.js'" not in idx:
            bad("dist/index.html 未引用指纹胶水名")
        if "from './moment-web.js'" in idx:
            bad("dist/index.html 仍引用裸名 moment-web.js")
        swd = (dist / "sw.js").read_text(encoding="utf-8")
        for want in (f"'./moment-web.{af}.js'", f"'./moment-web-{af}_bg.wasm'"):
            if want not in swd: bad(f"dist/sw.js CORE 缺指纹条目 {want}")
        for bare in ("'./moment-web.js'", "'./moment-web_bg.wasm'"):
            if bare in swd: bad(f"dist/sw.js CORE 仍含裸名条目 {bare}")
        glue = js.read_text(encoding="utf-8")
        if f"moment-web-{af}_bg.wasm" not in glue:
            bad("胶水 JS 未引用指纹 wasm 名")
        if "moment-web_bg.wasm" in glue:
            bad("胶水 JS 仍含裸名 moment-web_bg.wasm 引用")
        hp = dist / "_headers"
        if not hp.exists():
            bad("dist 缺 _headers（指纹资产 immutable 规则无从下发）")
        else:
            h = hp.read_text(encoding="utf-8")
            rules = [ln.strip() for ln in h.splitlines() if ln.strip() and not ln.startswith((" ", "\t"))]
            for want in (f"/moment-web.{af}.js", f"/moment-web-{af}_bg.wasm", "/snippets/*"):
                if want not in rules: bad(f"_headers 缺规则路径 {want}")
            imm = h.count("max-age=31536000, immutable")
            if imm != 3: bad(f"_headers immutable 规则应恰 3 条（现 {imm}）")
            for pivot in ("/index.html", "/sw.js"):
                if pivot in rules: bad(f"_headers 不得给枢轴 {pivot} 设规则")
    # sw.js 源码：指纹缓存优先分支须在网络优先分支之前
    swsrc = (web / "sw.js").read_text(encoding="utf-8")
    i_fp = swsrc.find("fingerprinted")
    i_nf = swsrc.find("networkFirst")
    if i_fp < 0: bad("sw.js 源码缺指纹缓存优先分支（fingerprinted）")
    elif i_nf < 0 or i_fp > i_nf: bad("sw.js 指纹分支不在网络优先分支之前")
    if "/snippets/" not in swsrc: bad("sw.js 指纹分支未覆盖 /snippets/")
    # 构建口径锁：release profile 三键
    cargo = (root / "rust" / "Cargo.toml").read_text(encoding="utf-8")
    rel = cargo.split("[profile.release]", 1)[1].split("[profile.", 1)[0] if "[profile.release]" in cargo else ""
    for want in ('lto = "fat"', "codegen-units = 1", "strip = true"):
        if want not in rel: bad(f"rust/Cargo.toml [profile.release] 缺口径键 {want}")
for m in fail: print("✗ " + m)
if fail: sys.exit(1)
print("✓ 启动缓存面锁：指纹 AF 与内容对复算一致、三面同指、_headers 三条 immutable、sw 指纹分支在先、构建口径三键在位")
PYEOF
[ $? -ne 0 ] && FAIL=1
# --- 23) 画廊有图态追加入口（操作条） + file input 复位 + 媒体几何令牌锁（2026-11-28） ---
# 定案见 docs/archive/gallery/fix_web_gallery_add.md（添加 machinery 完
# 好、唯一触发点曾被空态门死；三 input 选后复位）与
# docs/archive/gallery/fix_web_gallery_add_bar.md（追加入口改判：格网
# 内添加瓦与空态骨架瓦同形、偶数张独占格网新行，已退役；改
# 格网下方整宽操作条，与原生 addBar 同形）。本节锁五件事：
# 瓦形零残留（gallery-add-tile 全域归零）、操作条形态/呈现门
# （blocks.rs 恰一处、挂 if card_editing、CSS min-height 44px
# + margin-top 走 --media-gap）、添加路由同源（空态瓦分支 +
# 操作条分支 + 格网非图区兜底、三发 galleryAdd；操作条整条
# 可点、右 15% 插段区对条让路）、三 input 复位在位、媒体几
# 何单一令牌（--media-gap 恰一定义、三消费、36px 边距声明
# 与宽屏死覆盖零残留）。
BLK="$WEB/src/blocks.rs"
EJS="$WEB/src/editor/js/editor.js"
OPS="$WEB/src/editor/ops.rs"
LAY="$WEB/src/editor/layers.rs"
EDC="$WEB/styles/editor.css"
[ "$(grep -rn 'gallery-add-tile' "$WEB/src" "$WEB/styles" | wc -l)" -eq 0 ] || bad "格网内添加瓦（gallery-add-tile）须全域零残留（已退役、改操作条）"
[ "$(grep -c 'class: "gallery-add-bar"' "$BLK")" -eq 1 ] || bad "blocks.rs 有图态追加入口须为格网下方操作条（.gallery-add-bar）恰一处"
grep -B4 'class: "gallery-add-bar"' "$BLK" | grep -q 'if card_editing' || bad "操作条未挂卡编辑态门（if card_editing）"
grep -q '.gallery-add-bar { display: flex; align-items: center; justify-content: center; gap: 6px; min-height: 44px; margin-top: var(--media-gap);' "$EDC" || bad ".gallery-add-bar 形态漂移（须整宽 flex 条、min-height 44px、margin-top 走 --media-gap）"
[ "$(grep -c "kind: 'galleryAdd'" "$EJS")" -eq 3 ] || bad "editor.js galleryAdd 发送须恰三处（空态瓦分支 + 操作条分支 + 格网非图区兜底）"
grep -A2 "t.closest('.gallery-add-bar')" "$EJS" | grep -q "galleryAdd" || bad "editor.js 缺操作条添加路由（.gallery-add-bar → galleryAdd）"
grep -q "!t.closest('.gallery-add-bar')" "$EJS" || bad "editor.js 右 15% 插段区未对操作条让路（条整条须可点）"
grep -q "t.closest('.gallery-grid')" "$EJS" || bad "editor.js 缺格网非图区添加兜底路由（.gallery-grid）"
[ "$(grep -c 'input.set_value("");' "$OPS")" -eq 2 ] || bad "ops.rs input 复位须恰两处（#file-media / #file-attach）"
[ "$(grep -c "f.value = '';" "$LAY")" -eq 1 ] || bad "layers.rs 头像 eval 复位须恰一处（#file-avatar）"
[ "$(grep -c 'input.set_value("");' "$WEB/src/backup.rs")" -eq 1 ] || bad "backup.rs 导入 input 复位应保持一处（#file-import 健康范式）"
[ "$(grep -c -- '--media-gap: 4px;' "$TOK")" -eq 1 ] || bad "tokens.css --media-gap: 4px 定义须恰一处"
[ "$(grep -c 'var(--media-gap)' "$EDC")" -eq 3 ] || bad "editor.css var(--media-gap) 消费须恰三处（.gallery-grid / .gallery-empty 的 gap + .gallery-add-bar 的 margin-top）"
grep -q '.gallery-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: var(--media-gap);' "$EDC" || bad ".gallery-grid gap 未走 --media-gap 令牌"
grep -q '.gallery-empty { display: grid; grid-template-columns: repeat(2, 1fr); gap: var(--media-gap);' "$EDC" || bad ".gallery-empty gap 未走 --media-gap 令牌"
grep -q 'atomic\[data-type="gallery"\] { margin: 8px 0; }' "$EDC" || bad "媒体原子块边距应为 8px 0（贴卡内缘全宽）"
[ "$(grep -c 'margin: 8px 36px' "$EDC")" -eq 0 ] || bad "editor.css 残留 36px 媒体边距声明（已改判归零，须零残留）"
[ "$(grep -c 'editor-spread.*atomic\[data-type="image"\]' "$EDC")" -eq 0 ] || bad "editor.css 残留宽屏媒体边距死覆盖（子组合子对不上 blk-wrap 结构，已随基线归零删除）"
[ $FAIL -eq 0 ] && ok "画廊添加/复位/几何锁：瓦形零残留、操作条编辑态在位、路由同源、三 input 复位、--media-gap 单令牌、36px 零残留"

# --- 24) 玻璃单点锁（fix_glass_blur_census） ---
# 玻璃数值单源 = tokens.css 三档（overlay/content/
# control）：基础段实色 + @supports 段半透罩层 + blur
# 滤镜。罩层值已经用户两轮改判：初改判（2026-11-28
# 晚）覆盖原版 parity，透出率 content 50% / control
# 40% / overlay 45%（alpha 0.5 / 0.6 / 0.55）；再
# 改判（同日晚）废止分档、三档统一透出 16%（两外
# 观同值），@supports 段罩层 alpha = 1 − 0.16 =
# 0.84 三档统一；base.css 的不支持模糊回退段与减
# 透明度回退段不在改判面、仍为近实色。双引擎实
# 测（tests/probe_glass_blur.mjs：Chromium 与
# WebKit/WPE 同读）：饱和红背板上玻璃钮 G 通道
# 预测 = 罩层 alpha × 255——照抄代 0.9 罩层实测
# 230（预测 229.5）、初改判 control 0.6 罩层 ≈153、
# 再改判 0.84 罩层 ≈214。本节锁住数值级联与标准/
# 前缀成对声明，防未来漂移（任一档罩层被改实、滤
# 镜半径被改、-webkit 孪生丢失都会让真机玻璃静默
# 失效且无其他断言拦截）。overlay 级联锁为初改判
# 批补齐（三档齐锁）。
TOK="$WEB/styles/tokens.css"
CBG=$(grep -oE '\--glass-content-bg: [^;]+' "$TOK" | sed 's/--glass-content-bg: //' | paste -sd'|')
[ "$CBG" = "#ffffff|#202024|rgba(255, 255, 255, 0.84)|rgba(32, 32, 36, 0.84)" ] || bad "§24 --glass-content-bg 级联漂移（现 $CBG）"
KBG=$(grep -oE '\--glass-control-bg: [^;]+' "$TOK" | sed 's/--glass-control-bg: //' | paste -sd'|')
[ "$KBG" = "#ffffff|#38383c|rgba(255, 255, 255, 0.84)|rgba(56, 56, 60, 0.84)" ] || bad "§24 --glass-control-bg 级联漂移（现 $KBG）"
OBG=$(grep -oE '\--glass-overlay-bg: [^;]+' "$TOK" | sed 's/--glass-overlay-bg: //' | paste -sd'|')
[ "$OBG" = "#ffffff|#1c1c1e|rgba(255, 255, 255, 0.84)|rgba(28, 28, 30, 0.84)" ] || bad "§24 --glass-overlay-bg 级联漂移（现 $OBG）"
CFT=$(grep -oE '\--glass-content-filter: [^;]+' "$TOK" | sed 's/--glass-content-filter: //' | paste -sd'|')
[ "$CFT" = "blur(24px) saturate(1.7)|blur(24px) saturate(1.35)" ] || bad "§24 --glass-content-filter 级联漂移（现 $CFT）"
KFT=$(grep -oE '\--glass-control-filter: [^;]+' "$TOK" | sed 's/--glass-control-filter: //' | paste -sd'|')
[ "$KFT" = "blur(12px) saturate(1.5)|blur(12px) saturate(1.25)" ] || bad "§24 --glass-control-filter 级联漂移（现 $KFT）"
grep -qF '@supports (backdrop-filter: blur(1px)) or (-webkit-backdrop-filter: blur(1px))' "$TOK" || bad "§24 tokens.css @supports 半透段守卫行缺失"
for CSSF in base.css editor.css panels.css; do
  ALLBF=$(grep -o 'backdrop-filter:' "$WEB/styles/$CSSF" | wc -l)
  WEBKITBF=$(grep -o '\-webkit-backdrop-filter:' "$WEB/styles/$CSSF" | wc -l)
  [ $((ALLBF - WEBKITBF)) -eq "$WEBKITBF" ] || bad "§24 $CSSF backdrop-filter 标准/前缀声明不成对（标准 $((ALLBF - WEBKITBF)) vs -webkit $WEBKITBF）"
done
[ $FAIL -eq 0 ] && ok "玻璃单点锁：三档罩层级联 = 用户再改判透出值（三档统一 16%、alpha 0.84）、滤镜级联不变、@supports 守卫在位、三样式文件 backdrop-filter 标准/前缀成对"

# --- 25) 设置页分区重组锁（fix_settings_reorg，2026-11-28 定案；节号沿革：本线自带 §24，0.9.69 合并时玻璃先到留 §24、本节改号 §25） ---
# 分区归属（与原生同构）：外观（文字大小/语言）→ 数据（备份/
# 诊断）→ 使用技巧（独立栏）→ 关于。锁 SettingsView 段内键序：
# appearance 组头 < 语言行 < data 组头 < 手势组头 < 手势行
# （settings_sub）< about 组头；语言键恰一（只在外观行）、
# 手势栏组头键 = settings.tips 恰一（栏标签「使用技巧」，用户
# 2026-11-28 改判拆键）、行键 settings.gesture_quick_view
# 恰一（行题「手势速览」，同日续定再拆）、段内 gestures.title
# 零残留且全文件恰一（只剩 GesturesView 页题，其值五语改判
# 「手势预览」组，值锁附后）、on_language/on_gestures
# 各恰二（签名 + 唯一调用点）。任一行回旧归属（语言/手势回
# 数据卡）键序即不等、恰红。Web 无天气设置卡（key 为部署
# 注入、无自填 UI），天气两项只在原生落，本节不锁天气。
SET="$WEB/src/settings.rs"
SETSPAN=$(awk '/fn SettingsView/,/fn GesturesView/' "$SET")
sp_ln() { echo "$SETSPAN" | grep -n "$1" | head -1 | cut -d: -f1; }
sp_cnt() { echo "$SETSPAN" | grep -c "$1"; }
sp_app=$(sp_ln 'settings.appearance')
sp_lang=$(sp_ln 'settings.language')
sp_dat=$(sp_ln 'settings.data')
sp_ges=$(sp_ln 'settings.tips')
sp_gsub=$(sp_ln 'gestures.settings_sub')
sp_abo=$(sp_ln 'settings.about')
if [ -n "$sp_app" ] && [ -n "$sp_lang" ] && [ -n "$sp_dat" ] \
   && [ -n "$sp_ges" ] && [ -n "$sp_gsub" ] && [ -n "$sp_abo" ] \
   && [ "$sp_app" -lt "$sp_lang" ] && [ "$sp_lang" -lt "$sp_dat" ] \
   && [ "$sp_dat" -lt "$sp_ges" ] && [ "$sp_ges" -lt "$sp_gsub" ] \
   && [ "$sp_gsub" -lt "$sp_abo" ] \
   && [ "$(sp_cnt 'settings.language')" = 1 ] \
   && [ "$(sp_cnt 'settings.gesture_quick_view')" = 1 ] \
   && [ "$(sp_cnt 'gestures.title')" = 0 ] \
   && [ "$(grep -c 'gestures.title' "$SET")" = 1 ] \
   && [ "$(sp_cnt 'settings.tips')" = 1 ] \
   && [ "$(sp_cnt 'on_language')" = 2 ] \
   && [ "$(sp_cnt 'on_gestures')" = 2 ] \
   && echo "$SETSPAN" | grep 'settings.tips' | head -1 | grep -q 'section-header'; then
  ok "设置分区重组锁：外观<语言<数据<使用技巧栏<关于（语言∈外观、手势独立栏、组头 tips/行速览键/页题 gestures 三分、各行恰一）"
else
  bad "设置分区重组漂移：外观=$sp_app 语言=$sp_lang 数据=$sp_dat 手势头=$sp_ges 手势行=$sp_gsub 关于=$sp_abo"
fi
# §24 附 手势三级命名值锁（与原生 SR-4 同账）：行键
# settings.gesture_quick_view 五语 = 手势速览组、页标题键
# gestures.title 五语 = 手势预览组，逐值锁。
if python3 - "$WEB/lang" <<'PYEOF'
import json, pathlib, sys
exp = {
    "settings.gesture_quick_view": {
        "zh-CN": "手势速览", "zh-TW": "手勢速覽",
        "en-US": "Gesture Quick View",
        "ja-JP": "ジェスチャー早見",
        "ko-KR": "제스처 빠른 보기"},
    "gestures.title": {
        "zh-CN": "手势预览", "zh-TW": "手勢預覽",
        "en-US": "Gesture Preview",
        "ja-JP": "ジェスチャープレビュー",
        "ko-KR": "제스처 미리보기"},
}
d = pathlib.Path(sys.argv[1])
ok = True
for key, per in exp.items():
    for code, want in per.items():
        pack = json.loads((d / f"{code}.json").read_text(encoding="utf-8"))
        if pack.get(key) != want:
            ok = False
sys.exit(0 if ok else 1)
PYEOF
then
  ok "手势命名值锁：行=手势速览组 / 页题=手势预览组（五语逐值）"
else
  bad "手势命名值漂移（行速览/页题预览五语值不符）"
fi

# --- 26) 诊断归档日期卡片锁（2026-11-29 改判；节号沿革：本节原锁胶囊几何（fix_diag_archive_capsule，本线自带 §24、0.9.69 合并改号 §26），feat_diag_archive_date_cards 同节改判续锁） ---
# 定案见 docs/reports/feat_diag_archive_date_cards.md：
# 用户 2026-11-29 改判历史归档为日期卡片纵列（一行
# 一卡、右侧当日总计条数、≥10000 紧缩 x.xk 一位小
# 数）。本节锁五件：
#   (i) 胶囊退役零残留：panels.css 与 main.rs 全文
#       不得再现 diag-capsule；
#   (ii) .diag-archives 容器 = flex 纵列 + gap 8px，
#       不得再现 flex-wrap；
#   (iii) .diag-archive-card：padding 两值简写
#       「12px 16px」、border-radius var(--radius-20)、
#       justify-content: space-between、字 var(--font
#       -14)、glass-content 面；.diag-archive-count
#       须次级色 var(--text-secondary)；
#   (iv) main.rs 渲染：class diag-archive-card 恰一、
#       计数 diag::count_label(a.lines.len()) 恰一
#       （与点入 req 同 a——计数与当日明细恒等）；
#   (v) diag.rs 格式器单点：count_label 定义恰一、
#       式含阈值 10_000 与整数式 (n * 10 + 500) /
#       1000、边界值测试表关键行在位（逐值行为由
#       该 Rust 测试守）。
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
css = (web / "styles/panels.css").read_text(encoding="utf-8")
main = (web / "src/main.rs").read_text(encoding="utf-8")
diag = (web / "src/diag.rs").read_text(encoding="utf-8")

def rule(sel):
    m = re.search(re.escape(sel) + r"\s*\{([^}]*)\}", css)
    return m.group(1) if m else None

if "diag-capsule" in css or "diag-capsule" in main:
    print("✗ §26 日期卡片锁 (i) 违反：diag-capsule 残留（胶囊已退役）")
    fail = True
else:
    print("✓ §26 日期卡片锁 (i)：胶囊零残留")

wrap = rule(".diag-archives")
if wrap is None:
    print("✗ §26 日期卡片锁：panels.css 未找到 .diag-archives 规则")
    fail = True
else:
    if "display: flex" not in wrap or "flex-direction: column" not in wrap or "gap: 8px" not in wrap:
        print("✗ §26 日期卡片锁 (ii) 违反：.diag-archives 须 flex 纵列 + gap 8px")
        fail = True
    if "flex-wrap" in wrap:
        print("✗ §26 日期卡片锁 (ii) 违反：.diag-archives 出现 flex-wrap（胶囊流残留）")
        fail = True
    if not fail:
        print("✓ §26 日期卡片锁 (ii)：容器 flex 纵列/gap 8px、无 wrap")

card = rule(".diag-archive-card")
if card is None:
    print("✗ §26 日期卡片锁：panels.css 未找到 .diag-archive-card 规则")
    fail = True
else:
    pad = re.search(r"padding\s*:\s*([^;]+);", card)
    if not pad or pad.group(1).strip() != "12px 16px":
        print("✗ §26 日期卡片锁 (iii) 违反：.diag-archive-card padding 须为两值简写「12px 16px」，现为 "
              + (pad.group(1).strip() if pad else "无"))
        fail = True
    for need in ("border-radius: var(--radius-20);",
                 "justify-content: space-between;",
                 "font-size: var(--font-14);",
                 "background: var(--glass-content-bg);"):
        if need not in card:
            print(f"✗ §26 日期卡片锁 (iii) 违反：.diag-archive-card 缺 {need}")
            fail = True
    if not fail:
        print("✓ §26 日期卡片锁 (iii)：卡面 padding 12px 16px、radius-20、两端分置、字 14、glass-content 面")

cnt = rule(".diag-archive-count")
if cnt is None or "color: var(--text-secondary);" not in cnt:
    print("✗ §26 日期卡片锁 (iii) 违反：.diag-archive-count 须次级色 var(--text-secondary)")
    fail = True
else:
    print("✓ §26 日期卡片锁 (iii)：计数次级色")

if main.count('class: "diag-archive-card"') != 1:
    print("✗ §26 日期卡片锁 (iv) 违反：main.rs diag-archive-card 渲染点 != 1")
    fail = True
if main.count("diag::count_label(a.lines.len())") != 1:
    print("✗ §26 日期卡片锁 (iv) 违反：main.rs count_label(a.lines.len()) 消费 != 1")
    fail = True
if not fail:
    print("✓ §26 日期卡片锁 (iv)：渲染单点、计数与明细同源 a.lines")

if diag.count("pub fn count_label(") != 1:
    print("✗ §26 日期卡片锁 (v) 违反：diag.rs count_label 定义 != 1")
    fail = True
dflat = re.sub(r"\s+", "", diag)
if "(n*10+500)/1000" not in dflat or "n<10_000" not in dflat:
    print("✗ §26 日期卡片锁 (v) 违反：count_label 阈值/整数式漂移")
    fail = True
for row in ('(9999,"9999")', '(10000,"10.0k")',
            '(10499,"10.5k")', '(10500,"10.5k")',
            '(999949,"999.9k")'):
    if row not in dflat:
        print(f"✗ §26 日期卡片锁 (v) 违反：边界测试表缺行 {row}")
        fail = True
if not fail:
    print("✓ §26 日期卡片锁 (v)：count_label 单点同式、边界测试表在位")
sys.exit(1 if fail else 0)

# --- 27) 补丁债批五·Web 收口单点锁（2026-11-28；节号沿革：本线自带 §24，0.9.69 合并时 §24 玻璃/§25 设置/§26 胶囊先到、本节改号 §27） ---
# 五项逐字重复的归属单点 + 旧份零残留。期望全部来自
# 总账登记的单点归属（docs/reports/audit_patch_debt.md
# B-1/B-2/B-3/B-4/B-9），非被测代码自产；任一旧份回潮
# 或单点被摘即点名红。
python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, re, sys
web, root = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
src = web / "src"
core = root / "rust/crates/core/src"
fail = []
def bad(m): fail.append(m)
def read(p): return p.read_text(encoding="utf-8")
def rs_files(base): return sorted(base.rglob("*.rs"))
def count(pat, files, regex=False):
    n = 0
    for f in files:
        t = read(f)
        n += len(re.findall(pat, t)) if regex else t.count(pat)
    return n

web_rs = rs_files(src)
core_rs = rs_files(core)

# B-1 转义单点：core escape.rs 两函数在位；本地转义 fn
#（fn escape / fn esc_，escape_link_text 为 MD 域不计）
# 与内联 & 转义 replace 链在 core/web 全域零残留。
esc = core / "escape.rs"
if not esc.exists():
    bad("B-1 core 转义单点缺失：crates/core/src/escape.rs")
else:
    t = read(esc)
    if "pub fn escape_text" not in t: bad("B-1 escape_text 定义缺失")
    if "pub fn escape_attr" not in t: bad("B-1 escape_attr 定义缺失")
local_esc = []
for f in core_rs + web_rs:
    if f == esc: continue
    for m in re.finditer(r"fn (escape\w*|esc_\w*)\s*\(", read(f)):
        if m.group(1) != "escape_link_text":
            local_esc.append(f"{f.relative_to(root)}:{m.group(1)}")
if local_esc: bad(f"B-1 本地转义 fn 残留（应全经 core 单点）：{local_esc}")
n_chain = count(".replace('&', \"&amp;\")", core_rs + web_rs)
if n_chain: bad(f"B-1 内联 & 转义 replace 链残留 {n_chain} 处（应全经 escape_text）")
exp = read(src / "editor/export.rs")
if "moment_core::escape_attr(&html_style)" not in exp:
    bad("B-1 导出 <html style> 属性面未走 escape_attr 单点（行高塌陷事故面）")
if "moment_core::escape_text" not in exp:
    bad("B-1 导出文本面未走 escape_text 单点")

# B-2 清单 MIME 查询单点：att_type_in_manifest 定义恰一
#（blocks.rs）；list.rs 本地同体 manifest_att_type 零残
# 留、封面改调单点。
if count("fn att_type_in_manifest", web_rs) != 1:
    bad("B-2 att_type_in_manifest 定义应恰一处（blocks.rs 单点）")
lst = read(src / "list.rs")
if "fn manifest_att_type" in lst:
    bad("B-2 list.rs 本地 manifest_att_type 残留（应删、改调 blocks 单点）")
if "crate::blocks::att_type_in_manifest(" not in lst:
    bad("B-2 list.rs 封面未改调 blocks::att_type_in_manifest")

# B-4 时间基础单点：timeutil 三函数各恰一定义；旧名
#（day_num / day_number）与 to_iso_string 本地表达式
# 在 timeutil 之外零残留。
tu = src / "timeutil.rs"
if not tu.exists():
    bad("B-4 时间基础单点缺失：src/timeutil.rs")
else:
    tt = read(tu)
    for fn in ("fn now_iso", "fn days_from_civil", "fn format_local_datetime"):
        if fn not in tt: bad(f"B-4 timeutil 缺 {fn} 定义")
if count("fn now_iso", web_rs) != 1: bad("B-4 now_iso 定义应恰一处（timeutil）")
if count("fn days_from_civil", web_rs) != 1: bad("B-4 days_from_civil 定义应恰一处（timeutil）")
if count("fn day_num", web_rs) or count("fn day_number", web_rs):
    bad("B-4 旧日序数函数名残留（day_num/day_number 应整删）")
n_iso_expr = 0
for f in web_rs:
    if f == tu: continue
    n_iso_expr += read(f).count("to_iso_string()")
if n_iso_expr: bad(f"B-4 now_iso 本地表达式残留 {n_iso_expr} 处（to_iso_string 应只在 timeutil）")

# B-3 分享/下载单点：share 模块在位、js_error_name 恰
# 一定义；三消费文件内 create_object_url 零残留（下载
# 形态只许 share::download_blob）；JS-eval 分享串（旧
# backup try_share_zip 的脚本形态）零残留；三处改调
# begin_share_file 在位。
shr = src / "share.rs"
if not shr.exists():
    bad("B-3 分享单点缺失：src/share.rs")
if count("fn js_error_name", web_rs) != 1:
    bad("B-3 js_error_name 定义应恰一处（share.rs 单点）")
for name in ("blocks.rs", "diag.rs", "backup.rs"):
    t = read(src / name)
    if "create_object_url_with_blob" in t:
        bad(f"B-3 {name} 内下载形态残留（create_object_url 应只在 share.rs）")
    if "crate::share::begin_share_file" not in t:
        bad(f"B-3 {name} 未改调 share::begin_share_file")
if count("dioxus.send('fallback')", web_rs) or count("!navigator.share", web_rs):
    bad("B-3 JS-eval 分享串残留（backup 旧 try_share_zip 脚本形态应整删）")

# B-9 对账哈希单点：core hash.rs 两函数在位；storage
# 只许保名再出口（无本地定义）；persist 本地复刻零残
# 留、改调单点；FNV 素数常量在对账面三文件（core /
# storage / persist）中只许 hash.rs 一处（editor/model
# 的 wiki 会话内指纹是同算法族的本地增量变体、无跨侧
# 对账面，登记排除、不入本锁）。
hsh = core / "hash.rs"
if not hsh.exists():
    bad("B-9 对账哈希单点缺失：crates/core/src/hash.rs")
else:
    ht = read(hsh)
    if "pub fn fnv1a_64" not in ht: bad("B-9 fnv1a_64 定义缺失（core/hash.rs）")
    if "pub fn library_hash" not in ht: bad("B-9 library_hash 定义缺失（core/hash.rs）")
sto = read(root / "rust/crates/storage/src/lib.rs")
if "pub fn fnv1a_64" in sto or "pub fn library_hash(per_memo" in sto:
    bad("B-9 storage 本地哈希定义残留（应只保名再出口 core 单点）")
if "pub use moment_core::{fnv1a_64, library_hash}" not in sto:
    bad("B-9 storage 未保名再出口 moment_core::{fnv1a_64, library_hash}")
per = read(src / "persist.rs")
if "fn fnv1a_64" in per:
    bad("B-9 persist 本地 fnv1a_64 复刻残留（应整删、改调 core 单点）")
if "moment_core::fnv1a_64(" not in per:
    bad("B-9 persist 未改调 moment_core::fnv1a_64")
PRIME = "0000_0100_0000_01b3"
n_prime = read(hsh).count(PRIME) if hsh.exists() else 0
n_prime += sto.count(PRIME) + per.count(PRIME)
if n_prime != 1:
    bad(f"B-9 FNV 素数常量在对账面应恰 1 处（core/hash.rs，现 {n_prime}）")

for m in fail: print(f"✗ {m}")
if fail: sys.exit(1)
print("✓ Web 收口单点锁（批五）：B-1 转义、B-2 清单 MIME、B-3 分享/下载、B-4 时间基础、B-9 对账哈希单点在位、旧份零残留")
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 28) 图文卡满宽 + SVG 解码锁（fix_web_imgtext_fill，2026-11-28；节号沿革：本线自带 §24，0.9.69 合并时 §24 玻璃/§25 设置/§26 胶囊/§27 批五先到、本节改号 §28） ---
# 与原生统一口径（fix_imgtextcard_fill_corners）：卡满宽须是
# 显式声明而非块级排版默认的副产品——同族 .img-text-row 与
# .itc-text 均已显式 width:100%，独 .img-text-card 缺失，卡一旦
# 落入收缩拟合上下文即按内容缩宽（原生同病机理）。图高派生
# = min(图区宽×自然高宽比, 468)：CSS 侧由 .itc-img-wrap 的
# width:100%/max-height:468px 与其 img 的 width:100%/
# height:auto/max-height:468px/object-fit:cover 承载（预留
# aspect-ratio 定比，probe_itc_fill 四形态逐值实证），468 钳
# 值两处同值锁。SVG 解码：BlobMedia 建 Blob URL 必须对 SVG
# 字节走 blob_url_typed——无类型 Blob 在 <img> 中不被嗅探为
# SVG、永不解码、图区高塌 0（probe_svg_blob 决定性实验 +
# probe_itc_fill 四形态实证）；位图嗅探可靠不走 typed。
# 注意 width 判据必须以声明边界锚定（'; width: 100%;' /
# '{ width: 100%;'）：裸串 'width: 100%;' 会命中同规则的
# 'max-width: 100%;' 子串、摘除真 width 后仍假绿（NC1 首
# 轮实证，2026-11-28）。
BLKC="$WEB/src/blocks.rs"
ISZ="$WEB/src/imgsize.rs"
grep '^\.editor-body \.img-text-card {' "$EDC" | grep -q '; width: 100%;' || bad ".img-text-card 缺显式 width: 100%（满宽单点声明）"
ITCWRAP=$(grep '^\.editor-body \.img-text-card \.itc-img-wrap {' "$EDC")
echo "$ITCWRAP" | grep -q '{ width: 100%;' || bad ".itc-img-wrap 缺 width: 100%"
echo "$ITCWRAP" | grep -q 'max-height: 468px;' || bad ".itc-img-wrap 高钳应为 468px（与 img 侧同值）"
grep '^\.editor-body \.img-text-card \.itc-img-wrap img {' "$EDC" | grep -q 'width: 100%; height: auto; display: block; max-height: 468px; object-fit: cover;' || bad ".itc-img-wrap img 几何四件漂移（width:100%/height:auto/max-height:468px/object-fit:cover）"
[ "$(grep -c 'blob_url_typed(&bytes, "image/svg+xml")' "$BLKC")" -eq 1 ] || bad "blocks.rs BlobMedia 的 SVG typed Blob URL 须恰一处"
grep -q 'crate::imgsize::is_svg(&bytes)' "$BLKC" || bad "blocks.rs BlobMedia 未以 imgsize::is_svg 分流 SVG"
grep -q 'pub fn is_svg' "$ISZ" || bad "imgsize.rs 缺 is_svg 嗅探单点"
[ $FAIL -eq 0 ] && ok "图文卡满宽/SVG 解码锁：卡 width:100% 显式、图区 468 钳双处同值、cover 四件在位、BlobMedia SVG typed 单点"

# --- 29) 浮动面安全区两侧公式锁（fix_web_float_safearea_sides，2026-11-28；节号沿革：本线自带 §25，0.9.69 合并时 §24–§28 先到、本节改号 §29） ---
# 救援普查（fix_rescue_safearea_census §3）登记的层外同
# 病面：浮动条/横幅类两侧写死 px，横屏条端钻挖孔区。
# 本节逐面锁公式在位 + 写死零残留（按规则块作用域提取、
# 先剥注释，防注释 prose 干扰）：
#   贴边双侧条（#mn-swupd / .backup-toast /
#   .storage-readonly-banner / .gesture-hint）：
#     left/right = max(16px, env(safe-area-inset-*))；
#   单右锚面（.eb-badge / .eb-panel / .diag-export-btn）：
#     right = max(16px, env(safe-area-inset-right))；
#   全屏阻断面 .storage-blocked（padding 守距形态）：
#     padding 两侧 = calc(env(safe-area-inset-*) + 24px)
#     （与其顶/底既有公式同式）。
# 救援条/面板本体由 fix_rescue_safearea_census 线
# §13 (vii) 守，不在本节面内。行为侧 probe_float_
# safearea.mjs（tree 实测：横屏 16→59、blocked 24→83、
# 竖屏改前改后逐值相同）。
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False

def strip_css(t):
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)

html = strip_css(re.sub(r"<!--.*?-->", "",
    (web / "index.html").read_text(encoding="utf-8"), flags=re.S))
base = strip_css((web / "styles/base.css").read_text(encoding="utf-8"))
panels = strip_css((web / "styles/panels.css").read_text(encoding="utf-8"))

def norm(v):
    return re.sub(r"\s+", "", v).lower()

def rule(text, sel_pat):
    m = re.search(sel_pat + r"\s*\{([^}]*)\}", text)
    return norm(m.group(1)) if m else None

MAXL = "left:max(16px,env(safe-area-inset-left))"
MAXR = "right:max(16px,env(safe-area-inset-right))"

def check_bar(name, text, sel_pat, sides):
    global fail
    r = rule(text, sel_pat)
    if r is None:
        print(f"✗ 浮动面安全区锁：未找到 {name} 规则")
        fail = True
        return
    miss = []
    if "L" in sides:
        if MAXL not in r: miss.append("left 应为 max(16px, env(safe-area-inset-left))")
        if re.search(r"(?<![\w-])left:16px", r): miss.append("left 写死 16px 残留")
    if "R" in sides:
        if MAXR not in r: miss.append("right 应为 max(16px, env(safe-area-inset-right))")
        if re.search(r"(?<![\w-])right:16px", r): miss.append("right 写死 16px 残留")
    if miss:
        print(f"✗ 浮动面安全区锁违反：{name}——" + "；".join(miss))
        fail = True
    else:
        print(f"✓ 浮动面安全区锁：{name} 两侧公式在位、写死零残留")

check_bar("#mn-swupd（外壳更新条）", html, r"#mn-swupd", "LR")
check_bar(".backup-toast（应用 toast）", base, r"\.backup-toast", "LR")
check_bar(".storage-readonly-banner（只读横幅）", panels, r"\.storage-readonly-banner", "LR")
check_bar(".gesture-hint（手势提示条）", panels, r"\.gesture-hint", "LR")
check_bar(".eb-badge（错误徽章）", base, r"\.eb-badge", "R")
check_bar(".eb-panel（错误面板）", base, r"\.eb-panel", "R")
check_bar(".diag-export-btn（诊断导出钮）", panels, r"\.diag-export-btn", "R")

r = rule(panels, r"\.storage-blocked")
want_pad = ("padding:calc(env(safe-area-inset-top)+24px)"
            "calc(env(safe-area-inset-right)+24px)"
            "calc(env(safe-area-inset-bottom)+24px)"
            "calc(env(safe-area-inset-left)+24px)")
if r is None:
    print("✗ 浮动面安全区锁：未找到 .storage-blocked 规则")
    fail = True
elif want_pad not in r:
    print("✗ 浮动面安全区锁违反：.storage-blocked padding 四边应逐边 calc(env + 24px)（两侧不得写死 24px）")
    fail = True
else:
    print("✓ 浮动面安全区锁：.storage-blocked padding 两侧 calc(env + 24px) 在位")

sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 30) 编辑态选图换面锁（fix_card_edit_image_transitions，2026-11-28） ---
# Web 换图陈旧根治（probe_card_edit_swap 逐帧实证：旧形态
# BlobMedia 的 use_effect 无反应依赖、只在挂载跑一次，
# file_id 变化后永不重载——图文 set / 画廊格换 / 图块换
# 落盘已更新而呈现恒旧图 2.6s 不变）。锁四件：
#   (i) BlobMedia 以 use_reactive 把 file_id 纳入效应依赖
#       恰一处（全站媒体呈现单点）；
#   (ii) 加载代际守卫在位（load_serial 自增 + 落定前
#       peek 对账恰一），晚到旧结果不覆新图；保留语义
#       由 (i)(ii) 与探针轨迹共守（加载期不清空 media、
#       新值一次落定）；
#   (iii) gallery 瓦身份 = 项身份：item_keys 定义 + 两
#       消费（File/Url 两臂），旧按位键 "g{ix}" 零残留；
#   (iv) 选图预登记尺寸：ops.rs handle_media_files 在
#       写入成功后 parse + record 恰一组（加图首帧 /
#       换图重挂落预留盒、不落文字占位）。
BLKC="$WEB/src/blocks.rs"
OPSX="$WEB/src/editor/ops.rs"
[ "$(grep -c 'use_reactive((&file_id,)' "$BLKC")" -eq 1 ] || bad "§30 BlobMedia 未以 use_reactive 订阅 file_id（换图重载单点）"
[ "$(grep -c 'if \*load_serial.peek() == serial' "$BLKC")" -eq 1 ] || bad "§30 BlobMedia 代际守卫落定对账须恰一处"
[ "$(grep -c 'item_keys' "$BLKC")" -ge 3 ] || bad "§30 gallery item_keys 定义/消费缺失（瓦随项身份）"
[ "$(grep -c 'key: "g{ix}"' "$BLKC")" -eq 0 ] || bad "§30 gallery 旧按位键 g{ix} 残留"
[ "$(grep -c 'crate::imgsize::record_fid_size(&fid, w, h)' "$OPSX")" -eq 1 ] || bad "§30 ops.rs 选图预登记尺寸须恰一组"
[ $FAIL -eq 0 ] && ok "§30 编辑态选图换面锁：BlobMedia 反应式重载 + 代际守卫、gallery 瓦随项键、选图预登记尺寸"

# --- 31) 图片重进占位闪根治锁（fix_image_card_skeleton_flash，2026-11-28；节号沿革：本线自带 §30，0.9.70 合并时选图动效 §30 先到、本节改号 §31） ---
# BlobMedia 此前每次挂载恒回 IDB 取字节、新铸 Blob
# URL：进入/重进含图备忘首帧恒占位（.atomic-
# placeholder 或无 src 的预留 img）、图随后才到，
# 与原生 ImageLoader 异步首帧同病。本节锁管线单
# 点：已解析媒体缓存 (fid, gen) 键 + 信号初值同
# 步种子 + effect 探查先于取字节 + 成功回填；
# 摘任一环（回退恒异步）须恰红。行为侧 probe_
# img_firstframe.mjs（tree 实测：重进占位节点零
# 插入、首批 img 入 DOM 即带 src）。
python3 - "$BLKC" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
fail = False

def bad(msg):
    global fail
    print("✗ 图片直达缓存锁：" + msg)
    fail = True

if "static MEDIA_URL_CACHE" not in src:
    bad("MEDIA_URL_CACHE 未定义")
if "HashMap<(String, u32), (String, Option<(u32, u32)>)" not in src:
    bad("缓存键未含 (fid, gen) 代际")
a = src.find("pub fn BlobMedia(")
b = src.find("pub fn callout_variant", a)
seg = src[a:b] if a >= 0 and b > a else ""
if not seg:
    bad("BlobMedia 段缺失")
else:
    if "use_signal(|| cached_media(" not in seg:
        bad("media 信号未以缓存同步种子初值")
    p = seg.find("cached_media(&fid, g)")
    f = seg.find("persist::get_attachment(&fid).await")
    if p < 0:
        bad("effect 内缓存探查缺失")
    elif f < 0 or f < p:
        bad("探查未先于取字节")
    r = seg.find("record_media(&fid, g,")
    if r < 0 or (f >= 0 and r < f):
        bad("成功回填缺失或不在取字节之后")
if not fail:
    print("✓ 图片直达缓存锁：(fid, gen) 缓存 + 同步种子 + 探查先行 + 成功回填")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 32) 编辑器顶行簇安全区派生静态锁（fix_web_editor_toprow_safearea；节号沿革：本线自带 §26，0.9.70 合并时 §24–§31 先到、本节改号 §32） ---
# 定案见 docs/reports/fix_web_editor_toprow_safearea.md：顶行三面
# （fab 左右 / 菜单+导出面板右 / 标题坞预留）原各写死 16/62、
# 横屏不消费安全区（浮动面线报告 §5 表外登记的耦合簇）。本节
# 锁：① 变量对在 tokens.css 恰一定义、值形态恒等、其余三样式
# 文件零定义（单点）；② 三类消费方声明全走变量派生（dock 为
# calc(变量 + 46px)，46 = .editor-fab 宽）；③ 簇内四规则块
# （剥注释后按选择器作用域提取）left/right 写死数值零残留；
# ④ 消费计数（left 变量恰两处、right 变量恰三处）。作用域外
# 不锁：export.rs EXPORT_SHELL_CSS 为原版逐字导出文档样式
# （独立文档、无令牌环境），其 16/62 是导出快照值、不在本锁面。
python3 - "$WEB/styles" <<'PYEOF'
import re, sys, pathlib
sty = pathlib.Path(sys.argv[1])
def load(n):
    return re.sub(r'/\*.*?\*/', '', (sty / n).read_text(encoding='utf-8'), flags=re.S)
tok, base, edc, pan = load('tokens.css'), load('base.css'), load('editor.css'), load('panels.css')
errs = []
for side in ('left', 'right'):
    var = f'--editor-top-inset-{side}'
    defs = re.findall(re.escape(var) + r'\s*:\s*([^;]+);', tok)
    if len(defs) != 1:
        errs.append(f'tokens.css {var} 定义须恰一处（现 {len(defs)}）')
    elif defs[0].strip() != f'max(16px, env(safe-area-inset-{side}))':
        errs.append(f'tokens.css {var} 值应为 max(16px, env(safe-area-inset-{side}))（现 {defs[0].strip()}）')
    for name, css in (('base.css', base), ('editor.css', edc), ('panels.css', pan)):
        if re.search(re.escape(var) + r'\s*:', css):
            errs.append(f'{name} 不得另行定义 {var}（单点在 tokens.css）')
def block(css, sel):
    m = re.search(sel + r'\s*\{([^}]*)\}', css)
    return m.group(1) if m else None
fab_l = block(edc, r'\.editor-fab\.left')
fab_r = block(edc, r'\.editor-fab\.right')
dock = block(edc, r'\.editor-title-dock')
panel = block(edc, r'\.editor-menu-panel,\s*\.editor-export-panel')
scopes = {'.editor-fab.left': (fab_l, ('left',)),
          '.editor-fab.right': (fab_r, ('right',)),
          '菜单/导出面板共享规则': (panel, ('right',)),
          '.editor-title-dock': (dock, ('left', 'right'))}
for name, (b, _props) in scopes.items():
    if b is None:
        errs.append(f'editor.css 缺 {name} 规则块')
if fab_l is not None and 'left: var(--editor-top-inset-left);' not in fab_l:
    errs.append('.editor-fab.left 的 left 未走 var(--editor-top-inset-left)')
if fab_r is not None and 'right: var(--editor-top-inset-right);' not in fab_r:
    errs.append('.editor-fab.right 的 right 未走 var(--editor-top-inset-right)')
if panel is not None and 'right: var(--editor-top-inset-right);' not in panel:
    errs.append('菜单/导出面板共享规则的 right 未走 var(--editor-top-inset-right)')
if dock is not None:
    if 'left: calc(var(--editor-top-inset-left) + 46px);' not in dock:
        errs.append('.editor-title-dock 的 left 未走 calc(var(--editor-top-inset-left) + 46px)')
    if 'right: calc(var(--editor-top-inset-right) + 46px);' not in dock:
        errs.append('.editor-title-dock 的 right 未走 calc(var(--editor-top-inset-right) + 46px)')
for name, (b, props) in scopes.items():
    if b is None:
        continue
    for p in props:
        if re.search(r'(?<![\w-])' + p + r':\s*[0-9]', b):
            errs.append(f'{name} 的 {p} 残留写死数值（须走顶行 inset 变量派生）')
nl = len(re.findall(r'var\(--editor-top-inset-left\)', edc))
nr = len(re.findall(r'var\(--editor-top-inset-right\)', edc))
if nl != 2:
    errs.append(f'editor.css var(--editor-top-inset-left) 消费须恰两处（fab.left + dock left，现 {nl}）')
# 2026-12-07 入口③撤销（MD 套用顶栏钮移除）：md-menu 消费面
# 随之消失，回到三处（fab.right + 面板 + dock right）。
if nr != 3:
    errs.append(f'editor.css var(--editor-top-inset-right) 消费须恰三处（fab.right + 面板 + dock right，现 {nr}）')
if errs:
    for e in errs:
        print('✗ ' + e)
    sys.exit(1)
print('✓ 编辑器顶行簇派生锁：inset 变量对单点定义、三面消费全走派生、簇内写死零残留')
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 33) 卡骨架/占位面颜色统一锁（fix_card_skeleton_face_color，2026-11-29） ---
# 口径：卡类块一切未成图/未填内容呈现面恒引卡面同一变量
# --glass-content-bg（与卡本体同源同值、深浅两态同跟随）。
# 锁机制不锁文本：逐面断言 background 变量身份 + 旧供色
# （--fill-subtle 族 / --border-color）在这批面零残留；
# 骨架文字线（字形占位）保留 --border-color 脉冲、与封面
# 分工入锁；--fill-subtle-2 随空瓦双底交替退役零消费、
# 令牌定义两态同删。负对照：任一面改回旧变量须恰红本节。
echo "§33 卡骨架/占位面颜色统一锁（fix_card_skeleton_face_color；fix_image_card_face_delta 补入第八面 .atomic-placeholder——初版七面普查同漏此面，Web 本已同引卡面变量、本次只补锁）"
python3 - "$ROOT/rust/apps/web/styles" <<'PYEOF'
import re, sys, os
d = sys.argv[1]
ed = open(os.path.join(d, "editor.css"), encoding="utf-8").read()
base = open(os.path.join(d, "base.css"), encoding="utf-8").read()
tok = open(os.path.join(d, "tokens.css"), encoding="utf-8").read()
def rule(css, sel):
    i = css.find(sel)
    if i < 0:
        return None
    j = css.find("{", i)
    k = css.find("}", j)
    return css[j:k] if j >= 0 and k >= 0 else None
errs = []
CARD = "background: var(--glass-content-bg)"
for css, sel, name in [
    (ed, ".itc-placeholder", "图文卡图区占位"),
    (ed, ".itr-img", "图文行图区"),
    (ed, ".gallery-empty-tile {", "画廊空瓦"),
    (ed, ".gallery-add-bar", "画廊操作条"),
    (ed, ".lkc-cover", "链接卡封面"),
    (ed, ".link-card-skeleton-cover", "链接卡骨架封面"),
    (base, ".img-cover", "首页封面"),
    (ed, ".atomic-placeholder", "单图块空占位"),
]:
    r = rule(css, sel)
    if r is None:
        errs.append(f"{name} 规则缺失（{sel}）")
    elif CARD not in r:
        errs.append(f"{name} 未引卡面变量 --glass-content-bg")
    elif "var(--fill-subtle" in r or "background: var(--border-color)" in r:
        errs.append(f"{name} 旧供色残留")
cov = rule(ed, ".link-card-skeleton-cover") or ""
if "animation:" in cov:
    errs.append("骨架封面仍挂脉冲动画（应退出、恒卡面色）")
line = rule(ed, ".link-card-skeleton-line { height") or ""
if "background: var(--border-color)" not in line or "mynoteSkeletonPulse" not in line:
    errs.append("骨架文字线应保留 --border-color 脉冲（字形占位分工）")
if re.search(r"\.gallery-empty-tile\.alt\s*\{[^}]*background", ed):
    errs.append("空瓦 .alt 背景规则残留（双底交替应退役）")
if "--fill-subtle-2" in tok or "var(--fill-subtle-2)" in ed + base:
    errs.append("--fill-subtle-2 令牌/消费残留（应零消费同删）")
if errs:
    for e in errs:
        print("✗ §33 " + e)
    sys.exit(1)
print("✓ §33 占位面供色单点：八面同引 --glass-content-bg、旧供色零残留、骨架线条分工在位、--fill-subtle-2 退役清零")
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 34) 复合卡图/文接缝分割线锁（fix_card_zone_divider，2026-11-29） ---
# 口径：复合卡（图文卡/图文行/链接·音乐骨架）无图态在既有
# 接缝裁切点恒绘发丝线、供色走分隔线变量 --border-color
# 单点；以 inset 阴影绘、不入布局占位；成图态无线（wrap/
# 图半内有带 src 的成图 img 即不命中 :not(:has(...))、构
# 造上同判）。锁机制：三条规则的 selector 形态 + 阴影值
# 逐字在位；任一摘除/改色须恰红本节（负对照）。
echo "§34 复合卡图/文接缝分割线锁（fix_card_zone_divider）"
python3 - "$ROOT/rust/apps/web/styles" <<'PYEOF'
import sys, os
d = sys.argv[1]
ed = open(os.path.join(d, "editor.css"), encoding="utf-8").read()
errs = []
for sel, name in [
    (".itc-img-wrap:not(:has(> img.blk-media[src])) { box-shadow: inset 0 -1px var(--border-color); }",
     "图文卡接缝横线"),
    (".itr-img:not(:has(> img.blk-media[src])) { box-shadow: inset -1px 0 var(--border-color); }",
     "图文行接缝竖线"),
    (".link-card-skeleton-cover { width: 100%; aspect-ratio: 2.4 / 1; background: var(--glass-content-bg); box-shadow: inset 0 -1px var(--border-color); }",
     "骨架封面接缝线"),
]:
    if sel not in ed:
        errs.append(f"{name} 规则缺失或形态漂移")
if errs:
    for e in errs:
        print("✗ §34 " + e)
    sys.exit(1)
print("✓ §34 接缝分割线三面在位：图文卡横线/图文行竖线/骨架封面线、--border-color 单点、inset 不入布局、成图态构造无线")
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 35) 文末原子集两端恒等锁（fix_trailing_atomic_weather_archive，2026-11-29；节号沿革：本线自带 §34，0.9.73 组版三节同号顺号为 §35——分割线留 §34、封面 §36） ---
# 口径：文末原子集以原版 init 口径为规格源（原版 editor.js:428
# 字面表 ∩ 渲染 data-type 有效集），Web TRAIL_END_ATOMIC 与原生
# BlockKind.trailEnd 逐成员恒等（2026-11-29 用户拍板统一：原生
# todo 入集、video/divider 出集）。锁机制不锁单侧文本：两端各自
# 从源码单点（model.rs 常量 / MomentBlockKind.swift 分类表行）
# 解析成员集，与本节独立登记集三方互比恒等；任一端增删一成员
# 即恰红本节。原生侧行为锁为 verify_ios PD72-1（同登记集、宿主
# swiftc 实跑派生集）。负对照：两端各改一成员须恰红。
echo "§35 文末原子集两端恒等锁（fix_trailing_atomic_weather_archive）"
python3 - "$ROOT/rust/apps/web/src/editor/model.rs" "$ROOT/rust/apps/ios/app/MomentBlockKind.swift" <<'PYEOF'
import re, sys
web_src = open(sys.argv[1], encoding="utf-8").read()
swift_src = open(sys.argv[2], encoding="utf-8").read()
errs = []
m = re.search(r"const TRAIL_END_ATOMIC: \[&str; \d+\] = \[(.*?)\];",
              web_src, re.S)
if not m:
    errs.append("Web TRAIL_END_ATOMIC 定义未找到")
    web_set = set()
else:
    web_set = set(re.findall(r'"([^"]+)"', m.group(1)))
rows = re.findall(r'Row\(type: "([^"]+)",\s*trailEnd: (true|false)',
                  swift_src)
if not rows:
    errs.append("原生 BlockKind rows 未解析到")
native_set = {t for t, te in rows if te == "true"}
want = {"musicCard", "link-card", "attachment", "image",
        "gallery", "imgTextCard", "imageTextRow", "todo"}
if web_set != want:
    errs.append("Web 集漂移：%s != 登记集 %s"
                % (sorted(web_set), sorted(want)))
if native_set != want:
    errs.append("原生 trailEnd 集漂移：%s != 登记集 %s"
                % (sorted(native_set), sorted(want)))
if web_set != native_set:
    errs.append("两端不恒等：Web=%s 原生=%s"
                % (sorted(web_set), sorted(native_set)))
if errs:
    for e in errs:
        print("✗ §35 " + e)
    sys.exit(1)
print("✓ §35 文末原子集两端恒等：Web TRAIL_END_ATOMIC == 原生 "
      "BlockKind.trailEnd == 登记集（8 成员）")
PYEOF
[ $? -ne 0 ] && FAIL=1


# --- 36) 列表封面并入共享媒体管线锁（feat_home_b_tuning_coverimg，承 §31 与 fix_image_card_skeleton_flash 留账 3；节号沿革：本线自带 §34，0.9.73 组版三节同号顺号为 §36——分割线留 §34、原子集 §35） ---
# CoverImg 此前自立管线：信号恒空起步、每次挂载自
# 行取字节新铸 URL、不入 MEDIA_URL_CACHE——列表重
# 呈封面必先出 .img-cover 空占位、图随后替换（与编
# 辑器图面同形异步）。本节锁并入单点：同步种子 +
# effect 探查先于取字节 + 成功回填 + fid 反应式；
# D-21 取图语义（type 闸门 / typed 建 URL / 5×
# 300ms 重试）逐项保留、摘任一环须恰红。行为侧
# probe_img_firstframe.mjs ④⑤（tree 实测：回列封
# 面空占位零插入、封面 img 带 src 直达）。
python3 - "$WEB/src/list.rs" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
fail = False

def bad(msg):
    global fail
    print("✗ 封面并入管线锁：" + msg)
    fail = True

a = src.find("pub(crate) fn CoverImg(")
b = src.find("/// 标签 chips", a)
seg = src[a:b] if a >= 0 and b > a else ""
if not seg:
    bad("CoverImg 段缺失")
else:
    if "use_signal(|| Option::<String>::None)" in seg:
        bad("信号仍恒空起步（自立管线回潮）")
    if "crate::blocks::cached_media(&file_id, *gen.peek())" not in seg:
        bad("信号未以共享缓存同步种子初值")
    if "use_reactive((&file_id,)" not in seg:
        bad("effect 未 fid 反应式（换封面留陈旧图）")
    p = seg.find("cached_media(&fid, g)")
    f = seg.find("get_attachment(&fid).await")
    if p < 0:
        bad("effect 内共享缓存探查缺失")
    elif f < 0 or f < p:
        bad("探查未先于取字节")
    r = seg.find("record_media(", f if f >= 0 else 0)
    if r < 0:
        bad("成功回填共享缓存缺失")
    if "for attempt in 0..5" not in seg or "sleep_ms(300)" not in seg:
        bad("D-21 重试语义漂移（应 5 次 × 300ms）")
    if '!t.starts_with("image/")' not in seg:
        bad("D-21 type 闸门缺失（非图即停）")
    if "blob_url_typed(&b, t)" not in seg:
        bad("D-21 typed 建 URL 缺失")
if not fail:
    print("✓ 封面并入管线锁：同步种子 + 探查先行 + 成功回填 + fid 反应式；D-21 语义（闸门/typed/重试）保留")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 37) 首帧种子渲染体咨询锁（fix_web_firstframe_sync_seed，2026-11-29） ---
# §31/§36 的同步种子只在信号初值（钩子创建时的
# 一次性快照）与 effect（渲染提交后经 queue_
# effect 才跑）两处咨询 MEDIA_URL_CACHE：页面过
# 渡的挂载序列里钩子首遍与提交帧一旦跨遍，初值
# 快照与提交帧的缓存状态分叉，空面先行提交、
# effect 隔一跳才填（probe_img_firstframe ②④ 于
# 0.9.73 dist 实跑红：重进无 src img 先行、回列
# div.img-cover 先行，数 ms 后被带 src 版替换；
# 同帧内尺寸缓存因在渲染体直读而命中、URL 未命
# 中，咨询点不对称即判别证据）。本节锁咨询点收
# 敛：两消费点（BlobMedia / CoverImg）的渲染体在
# 信号为空时以现行 (fid, gen) 同步直查缓存——
# ① 段内 cached_media(&file_id, *gen.peek()) 恰
# 两处（信号种子 + 渲染体咨询，摘任一即红）；
# ② 渲染体咨询位于帧决定点（BlobMedia 的 let
# media_state 绑定内、match 之前；CoverImg 的
# let url_state 绑定内、rsx 之前且 rsx 消费
# url_state 而非直读信号）。行为侧 probe_img_
# firstframe.mjs 六腿（tree 对新 dist 实跑全绿
# 才算过门，归组版续行）。
python3 - "$BLKC" "$WEB/src/list.rs" <<'PYEOF'
import sys
blk = open(sys.argv[1], encoding="utf-8").read()
lst = open(sys.argv[2], encoding="utf-8").read()
fail = False

def bad(msg):
    global fail
    print("✗ 首帧种子渲染体咨询锁：" + msg)
    fail = True

KEY = "cached_media(&file_id, *gen.peek())"

a = blk.find("pub fn BlobMedia(")
b = blk.find("pub fn callout_variant", a)
seg = blk[a:b] if a >= 0 and b > a else ""
if not seg:
    bad("BlobMedia 段缺失")
else:
    if seg.count(KEY) != 2:
        bad(f"BlobMedia 段缓存咨询应恰两处（种子+渲染体），现 {seg.count(KEY)}")
    fb = seg.find(".or_else(|| cached_media(&file_id, *gen.peek()))")
    lm = seg.find("let media_state")
    mm = seg.find("match media_state.as_ref()")
    if fb < 0:
        bad("BlobMedia 渲染体同步探查缺失（信号为空时未直查缓存）")
    elif not (0 <= lm < fb < mm):
        bad("BlobMedia 渲染体探查不在帧决定点（let media_state 绑定内、match 之前）")

a = lst.find("pub(crate) fn CoverImg(")
b = lst.find("/// 标签 chips", a)
seg = lst[a:b] if a >= 0 and b > a else ""
if not seg:
    bad("CoverImg 段缺失")
else:
    if seg.count(KEY) != 2:
        bad(f"CoverImg 段缓存咨询应恰两处（种子+渲染体），现 {seg.count(KEY)}")
    fb = seg.find("cached_media(&file_id, *gen.peek())",
                  seg.find("let url_state") if "let url_state" in seg else 0)
    lu = seg.find("let url_state")
    rx = seg.find("rsx!", lu if lu >= 0 else 0)
    if lu < 0:
        bad("CoverImg 渲染体咨询绑定（let url_state）缺失")
    elif fb < 0 or not (lu < fb < rx):
        bad("CoverImg 渲染体探查不在帧决定点（let url_state 绑定内、rsx 之前）")
    if "if let Some(u) = url_state.as_ref()" not in seg:
        bad("CoverImg rsx 未消费渲染体咨询结果（url_state）")
    if "if let Some(u) = url.read().as_ref()" in seg:
        bad("CoverImg rsx 仍直读信号定帧（渲染体咨询被绕过）")
if not fail:
    print("✓ 首帧种子渲染体咨询锁：两消费点种子+渲染体双咨询、咨询点在帧决定点")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1


# --- 38) 字重两档普查锁（feat_font_weight_system_two_grade，2026-11-29；用户裁定全局字重只留系统正常/粗体两档、与原生 [94] FW94 两端同义） ---
# 组版 0.9.74 顺号沿革：本节落线时编号 §37（报告中称 FW37），
# 与首帧线 §37（首帧种子渲染体咨询锁）撞号；组版对账裁定首
# 帧节保留 §37、本节顺延 §38（FW37 → FW38），判定逻辑不变。
# 改判注（fix_font_weight_two_bold_spots，2026-11-29）：唯一
# 登记例外 editor .att-name 待裁 500 已终裁归粗体——改经
# var(--font-weight-bold) 变量单点，裸数字期望全文件归 0、
# 锚点改钉变量形态。
echo "§38 字重两档普查锁（feat_font_weight_system_two_grade）"
python3 - "$WEB" <<'PYEOF'
import re, sys, os
web = sys.argv[1]
fail = False
def bad(msg):
    global fail
    print("✗ §38 " + msg)
    fail = True
tok = open(os.path.join(web, "styles/tokens.css"), encoding="utf-8").read()
if tok.count("--font-weight-normal: 400;") != 1:
    bad("tokens --font-weight-normal 定义 != 1")
if tok.count("--font-weight-bold: 700;") != 1:
    bad("tokens --font-weight-bold 定义 != 1")
styles = {}
for name in ("base.css", "editor.css", "panels.css"):
    styles[name] = open(os.path.join(web, "styles", name), encoding="utf-8").read()
for name, css in styles.items():
    nums = re.findall(r"font-weight:\s*[0-9]", css)
    want = 0
    if len(nums) != want:
        bad("%s 裸数字 font-weight %d 处（应 %d，中间档零残留、.att-name 例外已退役）" % (name, len(nums), want))
ed = styles["editor.css"]
i = ed.find(".att-name")
seg = ed[i:i + 400] if i >= 0 else ""
if "font-weight: var(--font-weight-bold)" not in seg:
    bad(".att-name 未经 bold 变量单点（终裁归粗体）")
if "font-weight: 500" in ed:
    bad(".att-name 500 残留")
bold_refs = sum(css.count("font-weight: var(--font-weight-bold)") for css in styles.values())
normal_refs = sum(css.count("font-weight: var(--font-weight-normal)") for css in styles.values())
if bold_refs < 50:
    bad("bold 变量消费 %d 处（<50，收口回潮）" % bold_refs)
if normal_refs < 3:
    bad("normal 变量消费 %d 处（<3，收口回潮）" % normal_refs)
html = open(os.path.join(web, "index.html"), encoding="utf-8").read()
vals = re.findall(r"font-weight:\s*([0-9]+)", html)
if any(v not in ("400", "700") for v in vals) or len(vals) != 7:
    bad("index.html 救援壳字重非两档或总数漂移：%s" % vals)
for root, _dirs, fnames in os.walk(os.path.join(web, "src")):
    for fn in fnames:
        if not fn.endswith(".rs"):
            continue
        t = open(os.path.join(root, fn), encoding="utf-8").read()
        for pat in ("font-weight:500", "font-weight: 500", "font-weight:600",
                    "font-weight: 600", "font-weight:650", "font-weight: 650",
                    "font-weight:750", "font-weight: 750", "font-weight:800",
                    "font-weight: 800", "font:600"):
            if pat in t:
                bad("src/%s 残留中间值 %s" % (fn, pat))
if not fail:
    print("✓ §38 字重两档：tokens 双变量单点、styles 裸值零残留（.att-name 终裁归粗体经 bold 变量单点）、救援壳两档字面、src 中间值清零")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

echo "§39 全面排查批 θ（audit_full_20261129：图片页标题截断 F-1 / 导出兜底 CSS 对齐 F-3 / 死令牌清零 F-4 / 内联样式迁移 + 普查棘轮 F-2）"
python3 - "$WEB" <<'PYEOF'
import sys, os, glob
web = sys.argv[1]
fail = False
def bad(msg):
    global fail
    print("✗ §39 " + msg)
    fail = True

def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

main = read("src/main.rs")
# F-1：图片页标题呈现截断（前 12 字 + …），
# IMGPAGE open 行仍记全名（title_full 克隆入
# 打点闭包）。
i = main.find("fn ImagePage(")
seg = main[i:i + 5200] if i >= 0 else ""
if "title_full" not in seg:
    bad("F-1 title_full 缺失")
if "title_full.chars().take(12)" not in seg:
    bad("F-1 12 字截断缺失")
if "let title = title_full.clone();" not in seg:
    bad("F-1 打点全名路缺失")

exp = read("src/editor/export.rs")
if "8px 36px" in exp:
    bad("F-3 导出兜底 CSS 36px 残留")
if exp.count("margin:8px 0") < 2:
    bad("F-3 导出兜底 margin 未对齐 8px 0")

tok = read("styles/tokens.css")
for t in ("--fs-body:", "--launch-bg:", "--launch-border:",
          "--launch-filter:", "--diag-bg:", "--diag-fg:",
          "--glass-bg:", "--blur-thin:", "--blur-regular:",
          "--light-x:", "--light-y:"):
    if t in tok:
        bad("F-4 死令牌残留: " + t)

# F-2 普查棘轮：各文件 style: " 出现数不得超
# 过迁移后基数（只许减、减后随笔下调基数）；
# 未登记文件基数 0。已迁落点类在位。
ceil = {
    "src/blocks.rs": 11,
    "src/editor/layers.rs": 3,
    "src/editor/render.rs": 3,  # 2->3 双态合流批：MdApplyBar 动态 left/top（与 slash-panel 同类运行时几何）
    "src/errbadge.rs": 2,
    "src/icons.rs": 1,
    "src/list.rs": 13,
    "src/main.rs": 11,
    "src/settings.rs": 20,
}
for p in sorted(glob.glob(
        os.path.join(web, "src/**/*.rs"), recursive=True)):
    rel = os.path.relpath(p, web)
    n = read(rel).count('style: "')
    if n > ceil.get(rel, 0):
        bad("F-2 内联样式普查增长: %s %d > %d"
            % (rel, n, ceil.get(rel, 0)))
if ".section-head-tight" not in read("styles/panels.css"):
    bad("F-2 section-head-tight 落点缺失")
if ".menu-item-spaced" not in read("styles/editor.css"):
    bad("F-2 menu-item-spaced 落点缺失")
if ".glass-search-input { width: 140px;" not in read("styles/base.css"):
    bad("F-2 搜索输入全局规则缺失")

if not fail:
    print("✓ §39 图片页标题 12 字截断（Diag 记全名）+ 导出兜底 margin 对齐 + 死令牌 11 枚清零 + 内联样式 9 处迁全局表且普查棘轮在位")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

echo "§40 天气状况/城市名进语言包（feat_weather_i18n，审计 G-5 落地；原生侧同锁为 verify_ios [140]）"
# §40-1：双端 skycon→状况键映射表恒等（Web
#   caiyun_condition_key 与原生 condKey 逐码对
#   账且与规范表全等：22 码 → 20 键）。
# §40-2：五语包 weather.cond.* 20 键齐备、无占
#   位符；zh-CN/zh-TW 值锚。
# §40-3：状况中文硬编码零残留（旧 caiyun_
#   condition 退役 + 旧状况词字面量零残留）。
# §40-4：取数/呈现接线（和风 now/geo 两请求
#   lang 参数、compose_city 合成、display_city
#   中文门、list.rs 渲染走呈现单点）。
# §40-5：缓存 v7（CACHE_VERSION=7、写端
#   condKey/lang、读端 lang 守卫）。
python3 - "$WEB" <<'PYEOF'
import sys, os, re, json
WEB = sys.argv[1]
fail = False

def bad(msg):
    global fail
    fail = True
    print("✗ §40 " + msg)

def read(p):
    with open(os.path.join(WEB, p), encoding="utf-8") as f:
        return f.read()

def read_abs(p):
    with open(p, encoding="utf-8") as f:
        return f.read()

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

weather = read("src/weather.rs")
listing = read("src/list.rs")
swift = read_abs(os.path.join(
    WEB, "..", "ios", "app", "MomentWeather.swift"))

CANON = {
    "CLEAR_DAY": "weather.cond.clear",
    "CLEAR_NIGHT": "weather.cond.clear",
    "PARTLY_CLOUDY_DAY": "weather.cond.partly_cloudy",
    "PARTLY_CLOUDY_NIGHT": "weather.cond.partly_cloudy",
    "CLOUDY": "weather.cond.cloudy",
    "LIGHT_RAIN": "weather.cond.light_rain",
    "MODERATE_RAIN": "weather.cond.moderate_rain",
    "HEAVY_RAIN": "weather.cond.heavy_rain",
    "STORM_RAIN": "weather.cond.storm_rain",
    "THUNDER_SHOWER": "weather.cond.thunder_shower",
    "SLEET": "weather.cond.sleet",
    "LIGHT_SNOW": "weather.cond.light_snow",
    "MODERATE_SNOW": "weather.cond.moderate_snow",
    "HEAVY_SNOW": "weather.cond.heavy_snow",
    "STORM_SNOW": "weather.cond.storm_snow",
    "HAIL": "weather.cond.hail",
    "LIGHT_HAZE": "weather.cond.light_haze",
    "MODERATE_HAZE": "weather.cond.moderate_haze",
    "HEAVY_HAZE": "weather.cond.heavy_haze",
    "FOG": "weather.cond.fog",
    "DUST": "weather.cond.dust",
    "WIND": "weather.cond.wind",
}
rs = {}
for line in seg(weather, "fn caiyun_condition_key").splitlines():
    m = re.search(r'^(.+?)\s*=>\s*"(weather\.cond\.[a-z_]+)",?$',
                  line.strip())
    if m:
        for code in re.findall(r'"([A-Z_]+)"', m.group(1)):
            rs[code] = m.group(2)
if rs != CANON:
    bad("§40-1 rust caiyun_condition_key table mismatch")
sw = {}
for m in re.finditer(
        r'case ([^:]+):\s*return "(weather\.cond\.[a-z_]+)"',
        seg(swift, "func condKey")):
    for code in re.findall(r'"([A-Z_]+)"', m.group(1)):
        sw[code] = m.group(2)
if sw != CANON:
    bad("§40-1 swift condKey table mismatch")

ZH = {
    "weather.cond.clear": "晴",
    "weather.cond.partly_cloudy": "多云",
    "weather.cond.cloudy": "阴",
    "weather.cond.light_rain": "小雨",
    "weather.cond.moderate_rain": "中雨",
    "weather.cond.heavy_rain": "大雨",
    "weather.cond.storm_rain": "暴雨",
    "weather.cond.thunder_shower": "雷阵雨",
    "weather.cond.sleet": "雨夹雪",
    "weather.cond.light_snow": "小雪",
    "weather.cond.moderate_snow": "中雪",
    "weather.cond.heavy_snow": "大雪",
    "weather.cond.storm_snow": "暴雪",
    "weather.cond.hail": "冰雹",
    "weather.cond.light_haze": "薄雾",
    "weather.cond.moderate_haze": "中度雾",
    "weather.cond.heavy_haze": "浓雾",
    "weather.cond.fog": "雾",
    "weather.cond.dust": "沙尘",
    "weather.cond.wind": "大风",
}
ZHT = {
    "weather.cond.clear": "晴",
    "weather.cond.partly_cloudy": "多雲",
    "weather.cond.cloudy": "陰",
    "weather.cond.light_rain": "小雨",
    "weather.cond.moderate_rain": "中雨",
    "weather.cond.heavy_rain": "大雨",
    "weather.cond.storm_rain": "暴雨",
    "weather.cond.thunder_shower": "雷陣雨",
    "weather.cond.sleet": "雨夾雪",
    "weather.cond.light_snow": "小雪",
    "weather.cond.moderate_snow": "中雪",
    "weather.cond.heavy_snow": "大雪",
    "weather.cond.storm_snow": "暴雪",
    "weather.cond.hail": "冰雹",
    "weather.cond.light_haze": "薄霧",
    "weather.cond.moderate_haze": "中度霧",
    "weather.cond.heavy_haze": "濃霧",
    "weather.cond.fog": "霧",
    "weather.cond.dust": "沙塵",
    "weather.cond.wind": "大風",
}
KEYS = sorted(set(CANON.values()))
for c in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    pack = json.loads(read(f"lang/{c}.json"))
    for k in KEYS:
        v = pack.get(k)
        if not v or "{" in v or "}" in v:
            bad(f"§40-2 {c} {k} missing/placeholder")
    anchor = ZH if c == "zh-CN" else ZHT if c == "zh-TW" else {}
    for k, want in anchor.items():
        if pack.get(k) != want:
            bad(f"§40-2 {c} {k} value drift")

if re.search(r"fn caiyun_condition\s*\(", weather):
    bad("§40-3 legacy caiyun_condition residue")
# 旧状况词不得再以字符串字面量出现于本文件任何
# 位置（to_cn 是城名表、不含状况词；内嵌 JS 串
# 使泛字面量扫描不可靠，故按词面精确查）。
for w in ZH.values():
    if f'"{w}"' in weather:
        bad(f"§40-3 legacy condition literal residue: {w}")
        break

if weather.count("&lang={}") != 2 or "fn qweather_lang()" not in weather:
    bad("§40-4 qweather lang wiring missing")
if "city = compose_city(adm2, name);" not in weather:
    bad("§40-4 compose_city call missing")
disp = seg(weather, "pub fn display_city")
if 'starts_with("zh")' not in disp:
    bad("§40-4 display_city zh gate missing")
if "w.display_city()" not in listing or \
        "w.display_condition()" not in listing:
    bad("§40-4 list.rs render not on display points")
if "to_cn(&w.city)" in listing:
    bad("§40-4 list.rs legacy to_cn render residue")

flat = re.sub(r"\s+", "", weather)
if "const CACHE_VERSION: i64 = 7;" not in weather:
    bad("§40-5 CACHE_VERSION != 7")
if '"condKey": w.cond_key' not in weather or \
        '"lang": crate::i18n::current()' not in weather:
    bad("§40-5 cache_set condKey/lang missing")
if 'd.get("lang")' not in seg(weather, "pub fn cached"):
    bad("§40-5 cached() lang guard missing")

if not fail:
    print("✓ §40 双端 skycon→状况键同表 + 五语键齐备/zh 值锚 + 状况中文零残留 + 和风 lang/compose 接线 + 呈现单点 + 缓存 v7 语言守卫")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

echo "§41 性能/数据四性审计 F8（audit_perf_data_20261130：纪元/has_library 戳记随 sync/replace 同事务落盘，提交后补盖两笔退役；节号沿革：本节在审计线自编 §40，0.9.81 合流时 §40 已由天气 i18n 占用，顺延 §41，F9/F10 随之 §42/§43，锁值/判据一字不动）"
python3 - "$ROOT" <<'PYEOF'
import sys, os
root = sys.argv[1]
fail = False
def bad(msg):
    global fail
    print("✗ §41 " + msg)
    fail = True

def read(p):
    return open(os.path.join(root, p), encoding="utf-8").read()

def seg(text, start, end):
    i = text.find(start)
    j = text.find(end, i + 1) if i >= 0 else -1
    return text[i:j] if i >= 0 and j > i else ""

wk = read("rust/apps/storage-worker/src/lib.rs")
s1 = seg(wk, "fn cmd_save_sync", "fn cmd_import_library")
if '("has_library", "1")' not in s1 or "LIBRARY_EPOCH_KEY, LIBRARY_EPOCH" not in s1:
    bad("cmd_save_sync 未随 sync 同笔盖戳")
if "set_meta(" in s1:
    bad("cmd_save_sync 仍有提交后 set_meta 补盖残留")
s2 = seg(wk, "fn cmd_import_library", "fn cmd_save_manifest")
if '("has_library", "1")' not in s2 or "LIBRARY_EPOCH_KEY, LIBRARY_EPOCH" not in s2:
    bad("cmd_import_library 未随 replace 同笔盖戳")
if "set_meta(" in s2:
    bad("cmd_import_library 仍有提交后 set_meta 补盖残留")
st = read("rust/crates/storage/src/lib.rs")
if "extra_meta: &[(&str, &str)]" not in st:
    bad("storage sync_library 缺 extra_meta 同事务入口")

if not fail:
    print("✓ §41 纪元戳同事务落盘（cmd_save_sync/cmd_import_library 补盖两笔零残留 + storage extra_meta 入口）")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

echo "§42 性能/数据四性审计 F9（audit_perf_data_20261130：export_backup 原子落盘 .tmp + rename，最终路径直写退役）"
python3 - "$ROOT" <<'PYEOF'
import sys, os
root = sys.argv[1]
fail = False
def bad(msg):
    global fail
    print("✗ §42 " + msg)
    fail = True

st = open(os.path.join(
    root, "rust/crates/storage/src/lib.rs"),
    encoding="utf-8").read()
i = st.find("pub fn export_backup")
# 段界取下一个同级函数定义（结构边界）：旧形态以邻函数
# list_memos_ordered_for_export 的名字作段界，该函数随
# B-4 根治退役后段界失效、判据被空段误红——判据不动，
# 只把段界改回「export_backup 函数本体」这一结构事实。
cands = [p for p in (st.find("\n    fn ", i + 1),
                     st.find("\n    pub fn ", i + 1)) if p >= 0]
j = min(cands) if cands else -1
seg = st[i:j] if i >= 0 and j > i else ""
if 'with_extension("zip.tmp")' not in seg:
    bad("export_backup 缺 .tmp 临时名")
if "std::fs::rename" not in seg:
    bad("export_backup 缺 rename 落盘")
if "std::fs::write(zip_path" in seg:
    bad("export_backup 仍直写最终路径")

if not fail:
    print("✓ §42 导出原子落盘（.tmp + rename，最终路径直写零残留）")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

echo "§43 性能/数据四性审计 F10-Rust（audit_perf_data_20261130：FFI 存储锁毒化恢复单点 K-3 / 导入迁移回执入回传 C-5）"
python3 - "$ROOT" <<'PYEOF'
import sys, os
root = sys.argv[1]
fail = False
def bad(msg):
    global fail
    print("✗ §43 " + msg)
    fail = True

ffi = open(os.path.join(
    root, "rust/crates/ffi/src/lib.rs"), encoding="utf-8").read()
if "fn lock_store(" not in ffi:
    bad("ffi 缺 lock_store 毒化恢复单点")
if 'store.lock().expect' in ffi or "store.lock().unwrap()" in ffi:
    bad("ffi 仍有 expect/unwrap 直锁残留（毒化即全场 panic）")
if ffi.count("self.lock_store()") < 15:
    bad("ffi lock_store 接线不足 15 处")
i = ffi.find("pub fn import_backup")
seg = ffi[i:i + 1600] if i >= 0 else ""
if "mig_dropped" not in seg or "mig_changes" not in seg:
    bad("ffi import_backup 未并入迁移回执")
st = open(os.path.join(
    root, "rust/crates/storage/src/lib.rs"), encoding="utf-8").read()
if "Result<(ImportStats, moment_core::MigrationStats)>" not in st:
    bad("storage import_backup 未回迁移回执（与 bytes 形态分叉）")

if not fail:
    print("✓ §43 FFI 锁毒化恢复单点（直锁零残留）+ 导入迁移回执双路同形")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

echo "§44 图片页缩放查看 + GIF 判读锁（feat_web_image_page_zoom，2026-11-30；用户 2026-11-26 裁定含 Web：状态机单点/默认呈现不变量/GIF 原图直呈；节号沿革：本节在减重线自编 §40，0.9.81 合流时 §40–§43 已占用，顺延 §44，锁值/判据一字不动）"
python3 - "$WEB" <<'PYEOF'
import sys, os
web = sys.argv[1]
fail = False
def bad(msg):
    global fail
    print("✗ §44 " + msg)
    fail = True

def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

# 状态机单点：imgzoom.rs 独立成文件、main.rs 恰
# 一处声明；机制入口各恰一（双击/捏合/平移/复位
# 不许散落第二实现）。
if not os.path.exists(os.path.join(web, "src/imgzoom.rs")):
    bad("src/imgzoom.rs 缺失（状态机未独立成文件）")
    print("✗ §44 状态机文件缺失，后续检查跳过")
    sys.exit(1)
iz = read("src/imgzoom.rs")
main = read("src/main.rs")
if main.count("mod imgzoom;") != 1:
    bad("main.rs mod imgzoom 声明 != 1")
for fn in ("pub fn set_geometry(", "pub fn double_tap(",
           "pub fn pointer_down(", "pub fn pointer_move(",
           "pub fn pointer_up(", "pub fn pointer_cancel(",
           "pub fn transform(", "pub fn reset("):
    if iz.count(fn) != 1:
        bad("imgzoom 状态机入口 %s != 1" % fn)
# 倍率口径（与原生 ZoomableImageView 逐值对齐）：
# 双击 2.5、捏合上限相对 max(4, 1/base)、base 的
# 小图不放大钳 .min(1.0)。
if iz.count("DOUBLE_TAP_ZOOM: f64 = 2.5") != 1:
    bad("双击倍率常量 2.5 缺失/漂移")
if iz.count("MAX_ZOOM_FACTOR: f64 = 4.0") != 1:
    bad("捏合上限基数常量 4.0 缺失/漂移")
if "MAX_ZOOM_FACTOR.max(1.0 / self.base())" not in iz:
    bad("z_max 保底式 max(4, 1/base) 缺失")
if "self.vw / self.nat_w" not in iz or "self.vh / self.nat_h" not in iz \
        or ".min(1.0)" not in iz:
    bad("base 适配式（min(视口/图, 1)）缺失")
# 默认呈现不变量：未缩放 transform 恒 none（默
# 认 contain 呈现由 CSS 承载、状态机不介入）。
if 'return "none".to_string()' not in iz:
    bad("transform 默认 none 不变量缺失")
if "#[cfg(test)]" not in iz:
    bad("imgzoom 单元测试缺失")

# ImagePage 接线段（fn ImagePage → fn diag_level_label）。
i = main.find("fn ImagePage(")
j = main.find("fn diag_level_label", i)
seg = main[i:j] if i >= 0 and j > i else ""
if not seg:
    bad("ImagePage 段定位失败")
else:
    if seg.count("crate::imgzoom::ImgZoom::new") != 1:
        bad("ImagePage 状态机实例化 != 1")
    for ev in ("onpointerdown", "onpointermove",
               "onpointerup", "onpointercancel"):
        if seg.count(ev) != 1:
            bad("ImagePage 手势入口 %s != 1" % ev)
    if seg.count("set_geometry(") < 2:
        bad("ImagePage 几何喂入（geo/view 两路）缺失")
    # GIF 原图直呈：img 的 src 恒为 req.src 原值、
    # 段内无 canvas 光栅化（动图由浏览器原生播
    # 放）；GIF 判读只打点（is_gif 消费恰一处）。
    if 'src: "{req.src}"' not in seg:
        bad("ImagePage img 未直呈 req.src（GIF 直呈路断）")
    if "canvas" in seg:
        bad("ImagePage 段内出现 canvas（光栅化会压平 GIF）")
    if seg.count("crate::imgzoom::is_gif(") != 1:
        bad("GIF 判读打点消费 != 1")
    if iz.count("pub fn parse_geo_msg(msg: &str) -> Option<GeoMsg>") != 1:
        bad("量测通道定形解析单点缺失")
    if seg.count("crate::imgzoom::parse_geo_msg(&msg)") != 1:
        bad("ImagePage 量测解析消费 != 1")
    if "zoom in z=" not in seg or "zoom reset" not in seg:
        bad("IMGPAGE 缩放打点缺失")
    if 'style: format!("transform:{};"' not in seg:
        bad("img transform 呈现接线缺失")

# CSS 落点（全局表）：内容盒掐浏览器手势、放大
# 不溢出；img 规则保留 contain 不变量 + 原点居
# 中；双击过渡类在位。
panels = read("styles/panels.css")
def rule(sel):
    for line in panels.splitlines():
        if line.startswith(sel):
            return line
    return ""
c = rule(".img-page-content {")
if "touch-action: none" not in c:
    bad(".img-page-content 未掐浏览器手势（touch-action:none 缺失）")
if "overflow: hidden" not in c:
    bad(".img-page-content overflow:hidden 缺失（放大溢出压页头）")
g = rule(".img-page-img {")
if "max-width: 100%" not in g or "max-height: 100%" not in g:
    bad(".img-page-img contain 不变量回退（max-width/max-height 缺失）")
if "transform-origin: center center" not in g:
    bad(".img-page-img transform-origin 居中缺失")
a = rule(".img-page-content.zoom-anim .img-page-img {")
if "transition: transform" not in a:
    bad("双击过渡规则 .zoom-anim 缺失")
if not fail:
    print("✓ §44 图片页缩放：状态机单点（imgzoom.rs，倍率口径对齐原生）+ 默认呈现不变量 + pointer 整串接线 + GIF 原图直呈/判读打点 + CSS 掐手势落点")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

echo "§45 斜杠菜单标题图标梯度锁（fix_slash_menu_new_items，2026-11-30 用户裁定：标题 1/2/3 图标按编辑器标题字号梯度 28/23/20 绕 viewBox 中心成比例缩放、单调递减肉眼可辨；原生同口径见 verify_ios [166] SL166）"
python3 - <<'PYEOF'
import re, sys
src = open("rust/apps/web/src/icons.rs", encoding="utf-8").read()
fail = 0
def bad(msg):
    global fail
    fail = 1
    print("✗ §45 " + msg)
def glyph(name):
    m = re.search(r'"%s" => "([^"]+)"' % name, src)
    return m.group(1) if m else None
def bbox(d):
    # 三字形仅用 M/v/h 命令（一段可含多令，如 M17 7v10）：
    # 逐命令分词走点算包围盒。
    xs, ys = [], []
    x = y = 0.0
    for seg in d.split("|"):
        for cmd, argstr in re.findall(r"([A-Za-z])([^A-Za-z]*)", seg):
            nums = [float(t) for t in
                    re.findall(r"-?\d+\.?\d*", argstr)]
            if cmd == "M":
                x, y = nums[0], nums[1]
            elif cmd == "v":
                y += nums[0]
            elif cmd == "h":
                x += nums[0]
            else:
                return None
            xs.append(x); ys.append(y)
    return (max(xs) - min(xs), max(ys) - min(ys))
p1, p2, p3 = glyph("heading"), glyph("heading2"), glyph("heading3")
if not all([p1, p2, p3]):
    bad("标题三图标路径缺失")
else:
    # 梯度顶（H1）为原版原形、逐字不动（负对照：锚点不漂）。
    if p1 != "M5 5v14|M19 5v14|M5 12h14|M5 19h8":
        bad("heading 路径漂移（梯度顶须为原形）")
    if len({p1, p2, p3}) != 3:
        bad("三路径未互不相同")
    b1, b2, b3 = bbox(p1), bbox(p2), bbox(p3)
    if None in (b1, b2, b3):
        bad("路径含 M/v/h 外命令，包围盒口径不适用")
    else:
        for i, (a, b) in enumerate([(b1, b2), (b2, b3)]):
            if not (a[0] > b[0] and a[1] > b[1]):
                bad("包围盒非单调递减（第 %d 步）" % (i + 1))
        for got, want, tag in [(b2[0] / b1[0], 23 / 28, "H2 宽比"),
                               (b3[0] / b1[0], 20 / 28, "H3 宽比"),
                               (b2[1] / b1[1], 23 / 28, "H2 高比"),
                               (b3[1] / b1[1], 20 / 28, "H3 高比")]:
            if abs(got - want) > 0.02:
                bad("%s %0.3f 与梯度比 %0.3f 不符" % (tag, got, want))
if not fail:
    print("✓ §45 标题图标梯度（H1 原形锚定 + 包围盒单调递减 + 宽高比合 23/28、20/28）")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

echo "§46 回收页两态模型（feat_web_recycle_bin，2026-11-30；用户定 Web 同步原生回收页：两态模型/定删漏斗单点/多选形态；旧 8 秒撤销窗整组退役零残留；注：斜杠菜单线在自身 worktree 亦自编 §45（Web 图标缩放），2026-11-30 合流时 §45 已由斜杠菜单线占用、本节顺延 §46，锁值/判据不动）"
python3 - "$WEB" <<'PYEOF'
import sys, os, glob
web = sys.argv[1]
fail = False
def bad(msg):
    global fail
    print("✗ §46 " + msg)
    fail = True

def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

srcs = {}
for p in glob.glob(os.path.join(web, "src", "*.rs")):
    srcs[os.path.basename(p)] = open(p, encoding="utf-8").read()
all_src = "\n".join(srcs.values())
main = srcs.get("main.rs", "")
settings = srcs.get("settings.rs", "")

# 机制独立成文件 + main 恰一处声明。
if "recycle.rs" not in srcs:
    bad("src/recycle.rs 缺失（回收页机制未独立成文件）")
    print("✗ §46 机制文件缺失，后续检查跳过")
    sys.exit(1)
rec = srcs["recycle.rs"]
if main.count("mod recycle;") != 1:
    bad("main.rs mod recycle 声明 != 1")

# 旧 8 秒撤销窗整组退役零残留（机制标识全 src 计数 0；
# 种子旧文案锚 LEGACY_DG3_TEXT 是对账常量、不在此列，
# 其本体在下方单列锁定）。pending_del 以词边界匹配：
# pending_deleted_at / is_pending_deleted 是两态模型
# 的现行消费面判读、不算残留。
import re
for token in ("UNDO_WINDOW_MS", "arm_purge",
              "undo window expired", "pending delete expired",
              "pending delete rehydrated", "(swipe, undo window)",
              "delete memo {id} undone"):
    if token in all_src:
        bad("旧撤销窗残留: %s" % token)
if re.search(r"\bpending_del\b", all_src):
    bad("旧撤销窗残留: pending_del 信号")

# 纯核心与漏斗单点：各恰一定义（recycle.rs 内），
# 定删出口全局唯一（commit 内的 retain 删行恰一处）。
for fn in ("pub(crate) fn commit_verdict(", "pub(crate) fn recycle_entries(",
           "pub(crate) fn registration_order(", "pub(crate) fn latest_pending_id(",
           "pub(crate) fn recycle_count(", "pub(crate) fn orphan_attachment_ids(",
           "pub(crate) fn soft_delete_memo(", "pub(crate) fn restore_pending_deletion(",
           "pub(crate) fn commit_pending_deletion("):
    if rec.count(fn) != 1:
        bad("recycle.rs 核心/漏斗入口 %s != 1" % fn)
if rec.count("backup.memos.retain(") != 1:
    bad("定删删行点 != 1（漏斗外不得有第二真删点）")
if "UNDO_TOAST_MS" not in rec:
    bad("toast 呈现常量 UNDO_TOAST_MS 缺失（呈现节奏单点）")
# 普查面：类型化遍历单点（整库序列化往返普查禁入
# ——§8 实测约 15 KB 且每次定删整库双序列化）。
if "fn collect_memo_refs(" not in rec or "fn collect_node_refs(" not in rec:
    bad("类型化普查 collect_memo_refs/collect_node_refs 缺失")
for pat in ("to_string(remaining)", "to_value(remaining)", "to_string(&backup)", "to_value(&backup)"):
    if pat in rec:
        bad("普查整库序列化往返残留: %s" % pat)
# toast 借序：读判收敛 undo_toast_shows（读借函数内
# 释放）；if 条件持读借跨体 set 同信号的形状禁入
# （probe_delete_undo ② 实证 panic：if 临时借存活
# 至 if 表达式结束）。
if "fn undo_toast_shows(" not in rec:
    bad("undo_toast_shows 借序单点缺失")
rec_code = "\n".join(l for l in rec.splitlines() if not l.lstrip().startswith("//"))
if re.search(r"if undo_toast\s*\n?\s*\.read\(\)", rec_code):
    bad("toast 读借跨 if 体残留（set 撞借 panic 面）")
# 同雷在消费方：撤销 handler 的 if let scrutinee 读
# 借同样存活整个 if 体——读值必须先 let 落 owned。
main_code = "\n".join(l for l in main.splitlines() if not l.lstrip().startswith("//"))
if "if let Some((id, _)) = undo_toast.read()" in main_code:
    bad("撤销 handler if let scrutinee 持读借调恢复（set 撞借 panic 面）")
if "let target = undo_toast.read().clone();" not in main_code:
    bad("撤销 handler 未走 let 落 owned 读值口径")

# 消费面接线：首页两删除入口走软删单点、撤销走恢复
# 同核心、路由与设置行在位。改判（impl_list_multi-
# select 生产合入）：soft_delete_memo 签名增 undo_group
# 参（单篇路径恒清撤销组、组只属批量提交），两入口
# 调用形同步——收敛判据本体（两入口同走单点）不变、
# 普查串按新调用形改判。
if main.count("recycle::soft_delete_memo(data, undo_toast, undo_group, mid)") != 2:
    bad("首页删除入口未双双收敛 recycle::soft_delete_memo")
if "recycle::restore_pending_deletion(data, undo_toast, &id)" not in main:
    bad("toast 撤销未走恢复同核心")
if 'page.read() == "recycle"' not in main or 'nav.go("recycle")' not in main:
    bad("回收页路由接线缺失")
if "on_recycle: EventHandler<()>" not in settings or "on_recycle.call(())" not in settings:
    bad("设置页回收行接线缺失")
if "recycle::recycle_count(&data.read().memos)" not in settings:
    bad("设置行计数未与回收集派生同源")

# 加载路径：零到期判定（holds 计数行在位）+ guide
# refresh 先于 pin swap（调用序锁定）。
if "recycle bin holds" not in main:
    bad("加载回收集计数行缺失")
gi = main.find("seed_guide_refresh(&mut parsed)")
pi = main.find("seed_pin_swap(&mut parsed)")
if gi < 0 or pi < 0 or gi > pi:
    bad("seed_guide_refresh 未在 seed_pin_swap 之前调用")

# 种子文案：新 dg3 恰两处（类型直构 + 金标 JSON）、
# 旧文案锚恰一处（LEGACY_DG3_TEXT 定义）。
new_dg3 = "删除的备忘会进入设置页的回收页"
if main.count(new_dg3) != 2:
    bad("种子 dg3 新文案出现次数 != 2")
if main.count("LEGACY_DG3_TEXT") < 2 or "删除后 8 秒内" not in main:
    bad("LEGACY_DG3_TEXT 旧文案锚缺失")

# 附件回收落点：idb 单删 + persist 门面双在位。
if "pub async fn delete_attachments" not in srcs.get("idb.rs", ""):
    bad("idb::delete_attachments 缺失")
if "pub async fn delete_attachments" not in srcs.get("persist.rs", "") \
   or "pub async fn attachment_ids" not in srcs.get("persist.rs", ""):
    bad("persist 附件回收门面缺失")

# 图标与 CSS 落点（全局表）：未选圈图标在册；回收页
# 类齐备（页头胶囊/行/勾选圈/底部悬浮钮/定删实色钮）。
if '"circle" =>' not in srcs.get("icons.rs", ""):
    bad("icons 未选圈 circle 缺失")
panels = read("styles/panels.css")
for cls in (".recycle-page {", ".recycle-head-capsule {", ".recycle-row {", ".recycle-check {",
            ".recycle-actions {", ".recycle-action-btn", ".backup-btn.danger-solid {"):
    if cls not in panels:
        bad("panels.css 回收页类缺失: %s" % cls)

if not fail:
    print("✓ §46 回收页两态模型：旧窗零残留 + 核心/漏斗单点（recycle.rs）+ 首页/设置/路由接线 + 加载零到期与 guide refresh 先行序 + 附件回收门面 + CSS/图标落点")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 47) 底部槽位让位锁（fix_web_swupd_frame，2026-12-01） ---
# 真机实报：只读/会话横幅与外壳更新条同槽叠加时，横幅
# （两行高 65 > 更新条 58、警告色边框 #ff9500）从更新条
# 背后露出顶边与上圆角成一圈黄框。根治形态：横幅为槽
# 位最低优先级恒让位——panels.css 横幅 bottom 末项消费
# --mn-bottom-slot-lift（缺省 0 = 原口径逐值不变），外
# 壳槽位协调器（index.html 独立脚本）实测在场上层占用
# 者（.backup-toast / #mn-swupd / #mn-rescue-bar）最大
# 高度 + 8px 写入该变量。本节锁三件：(i) 横幅 bottom
# 公式 = env + 16px + var(--mn-bottom-slot-lift, 0px)；
# (ii) 协调器在位（变量写入/清零 + 三占用者选择器 +
# MutationObserver）；(iii) 变量消费面恰一处（仅横幅
# 规则，上层三者不消费、样式逐值不动——其底公式仍由
# §13(v)/§29 守）。行为侧 probe_bottom_slot_stack.mjs。
echo "§47 底部槽位让位锁（fix_web_swupd_frame，2026-12-01）"
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §47 " + msg)
def strip_css(t):
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)
def norm(v):
    return re.sub(r"\s+", "", v).lower()
panels = strip_css((web / "styles/panels.css").read_text(encoding="utf-8"))
html = (web / "index.html").read_text(encoding="utf-8")
m = re.search(r"\.storage-readonly-banner\s*\{([^}]*)\}", panels)
if not m:
    bad("panels.css 未找到 .storage-readonly-banner 规则")
else:
    want = "bottom:calc(env(safe-area-inset-bottom,0px)+16px+var(--mn-bottom-slot-lift,0px))"
    if want not in norm(m.group(1)):
        bad("横幅 bottom 应为 env + 16px + var(--mn-bottom-slot-lift, 0px)（让位消费面）")
if panels.count("--mn-bottom-slot-lift") != 1:
    bad("panels.css 中 --mn-bottom-slot-lift 消费应恰一处（横幅规则）")
for token in ("--mn-bottom-slot-lift", "setProperty(VAR_NAME", "removeProperty(VAR_NAME)",
              "'.backup-toast', '#mn-swupd', '#mn-rescue-bar'", "MutationObserver", "ResizeObserver"):
    if token not in html:
        bad(f"index.html 槽位协调器缺失要素: {token}")
if not fail:
    print("✓ §47 底部槽位让位：横幅 bottom 消费 --mn-bottom-slot-lift（缺省 0 原口径）+ 外壳协调器在位（三占用者实测）+ 消费面恰一处")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 48) 启动层可读性锁（audit_web_launch_readability，2026-12-01） ---
# box 像素量测实证（probe_launch_readability）：外壳浅色
# 次级灰旧字面量 #8E8E93 压启动底 #DAE3F0 仅 2.52:1
# （.countdown-text 正文 <4.5、.spinner 状态指示图形
# <3.0）、救援面板快照标题同字面量压玻璃卡 3.14:1
# （<4.5）——与应用 U4「次级文字按 AA 加深」裁定同根，
# 外壳字面量未跟进口径。根治：三处浅色统一 #626267
# （--md-text-muted 同值、压启动底公式/像素双口径
# 4.68:1；--text-secondary #68686D 压现行底仅 4.28，
# U4 的 4.97 系底色加深前实算、故不取），快照标题深
# 色补 #98989D override（--text-secondary 深色值，
# 原无 override、改底色后深色会跌至 2.97）。本节原
# 锁五值；2026-12-01 开屏复刻后 countdown/spinner
# 随恐龙启动页退役消解，本节改锁快照标题两值（浅
# #626267、深 override #98989D），退役面零残留由
# §49 锁。行为侧 probe_launch_readability.mjs
# （像素采样、含压回旧灰负对照）。
echo "§48 启动层可读性锁（audit_web_launch_readability，2026-12-01）"
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §48 " + msg)
def strip_css(t):
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)
def norm(v):
    return re.sub(r"\s+", "", v).lower()
html = strip_css((web / "index.html").read_text(encoding="utf-8"))
def rule(sel):
    m = re.search(re.escape(sel) + r"\s*\{([^}]*)\}", html)
    return norm(m.group(1)) if m else None
# 2026-12-01 开屏复刻改判：启动文案（.countdown-text）
# 与 spinner 随恐龙启动页退役消解（新开屏为原生矢量
# 复刻、无外壳文字面），本节只余救援面板快照标题两
# 值——退役面零残留由 §49 锁。
r = rule("#mn-rescue .mn-rescue-snap-title")
if r is None or "color:#626267" not in r:
    bad(".mn-rescue-snap-title 浅色应为 #626267（压玻璃卡 ≥4.5）")
# 快照标题深色 override 在救援层深色段内
if "#mn-rescue.mn-rescue-snap-title{color:#98989d;" not in norm(html):
    bad(".mn-rescue-snap-title 深色 override #98989D 缺失（改浅底色后深色会跌至 2.97:1）")
if not fail:
    print("✓ §48 启动层可读性：救援面板快照标题浅色 #626267 + 深色 override #98989D 在位（countdown/spinner 随恐龙页退役、§49 锁零残留）")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 49) 应用内次级文字 AA 锁（fix_web_secondary_text_aa，2026-12-01） ---
# 启动层线旁证核实：U4 注释所记 --text-secondary
# #68686d「实算 4.97:1」系 2026-11-28 根底加深
# （#DAE3F0）前实算；加深后同公式复算 4.28:1、box
# 像素采样同值（probe_secondary_text_aa 修复前 S1
# 浅色四面恰 4.28 红）——根底/编辑底裸面次级文字已
# 蚀至 AA 线下（白卡 5.54、玻璃合成底 5.34 本达标）。
# 同批 proven 副缺陷：① 错误面板 .eb-panel 双模式恒
# 深底却消费浅色令牌值（meta 2.45、stack 令牌
# --color-stack-text 无深色变体 2.36/2.96 双模式
# 跌线）；② .settings-footer / .slash-section-
# heading 的 opacity 0.8 稀释令牌（实效 3.05/3.76，
# 深色 slash 标题 4.41 同跌）。根治：令牌浅色单点
# 再加深 #626267（压根底 4.69、白卡 6.07、玻璃
# 5.85、code 底 5.52；与 --md-text-muted 及外壳
# §48 定值三方同值）；.eb-panel 作用域内重定义
# --text-secondary:#98989d（面板合成底 4.72/5.92）
# 与 --color-stack-text:#aeaeb2（6.13/7.69）；两处
# opacity 稀释退役（值归令牌单点）。深色全局值
# #98989d 压根底 7.31 达标逐值不动；--color-
# stack-text 全局值 #666 不动（其唯一消费面即
# .eb-panel、由作用域值覆盖）。本节锁六项，行为
# 侧 probe_secondary_text_aa.mjs（S1–S5、含
# :root 压回旧值 + 面板作用域压回双负对照）。
echo "§49 应用内次级文字 AA 锁（fix_web_secondary_text_aa，2026-12-01）"
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §49 " + msg)
def strip_css(t):
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)
def norm(v):
    return re.sub(r"\s+", "", v).lower()
tok = strip_css((web / "styles" / "tokens.css").read_text(encoding="utf-8"))
dark_at = tok.find("@media (prefers-color-scheme: dark)")
light_tok, dark_tok = tok[:dark_at], tok[dark_at:]
def tokval(seg, name):
    m = re.search(re.escape(name) + r"\s*:\s*([^;]+);", seg)
    return norm(m.group(1)) if m else None
if tokval(light_tok, "--text-secondary") != "#626267":
    bad("浅色 --text-secondary 应为 #626267（压根底 #DAE3F0 4.69:1 ≥ AA；旧 #68686d 仅 4.28 已蚀线）")
if tokval(dark_tok, "--text-secondary") != "#98989d":
    bad("深色 --text-secondary 应维持 #98989d（压根底 7.31 达标、逐值不动）")
if tokval(light_tok, "--md-text-muted") != "#626267":
    bad("浅色 --md-text-muted 应与 --text-secondary 同值 #626267（浅色次级灰全局单值）")
if tokval(light_tok, "--color-stack-text") != "#666":
    bad("浅色 --color-stack-text 全局值应维持 #666（其唯一消费面 .eb-panel 由作用域值覆盖、勿全局改）")
base = strip_css((web / "styles" / "base.css").read_text(encoding="utf-8"))
m = re.search(r"\.eb-panel\s*\{([^}]*)\}", base)
eb = norm(m.group(1)) if m else ""
if "--text-secondary:#98989d" not in eb:
    bad(".eb-panel 作用域 --text-secondary:#98989d 缺失（恒深底面板按深色值消费；浅色全局值压之仅 2.45:1）")
if "--color-stack-text:#aeaeb2" not in eb:
    bad(".eb-panel 作用域 --color-stack-text:#aeaeb2 缺失（全局 #666 压面板仅 2.36/2.96:1）")
panels = strip_css((web / "styles" / "panels.css").read_text(encoding="utf-8"))
m = re.search(r"\.settings-footer\s*\{([^}]*)\}", panels)
if m is None or "opacity" in norm(m.group(1)):
    bad(".settings-footer 不得带 opacity 稀释（0.8 稀释实效 3.05:1 跌 AA；值归 --text-secondary 令牌）")
editor = strip_css((web / "styles" / "editor.css").read_text(encoding="utf-8"))
m = re.search(r"\.slash-section-heading\s*\{([^}]*)\}", editor)
if m is None or "opacity" in norm(m.group(1)):
    bad(".slash-section-heading 不得带 opacity 稀释（0.8 稀释实效浅 3.76 / 深 4.41 跌 AA）")
if not fail:
    print("✓ §49 次级文字 AA：--text-secondary 浅 #626267（与 md-muted/§48 三方同值）+ 深 #98989d 不动 + .eb-panel 作用域双值 + 两处 opacity 稀释退役")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 50) 占位符色 AA 锁（fix_web_placeholder_aa，2026-12-01） ---
# 次级文字线 §1 登记提请：--color-placeholder 系
# iOS 系统占位符灰同值复刻（旧值见本线报告）、压浅
# 底 1.30–1.68 从未达 AA。用户 2026-12-01 裁定改
# ——脱离系统复刻、按可读性定值。量测三组 proven
# （probe_secondary_text_aa P 组修复前实跑）：
# ① 令牌本体浅色全底面跌线（ed-line 压根底 1.30、
# 图文卡面 1.46–1.57），且无深色覆盖——深色压深
# 底 9.6–12.5 反压次级文字（7.31）成层级倒置；
# ② opacity 稀释同型（编辑器空态引导 ::before
# 0.45 → 浅 1.85/深 2.16；画廊空态文案 0.5/0.4 →
# 浅 1.28·1.21/深 3.54·2.74）；③ 真输入 ::place-
# holder 零作者规则，UA 默认跨引擎不一（Chromium
# #757575：浅 4.48/4.14、深 3.85/3.53 俱跌线）。
# 根治：令牌浅 #626267（与 --text-secondary 有意
# 同值——AA 地板由根底决定、其下仅零裕量薄片，
# 层级对正文 --text-main 仍达数量级）/ strong
# #55555a；深色覆盖 #8e8e93（弱于深色次级保层
# 级、压深底 4.98–6.44）/ strong #aeaeb2；两处
# 稀释退役（值归令牌）；base.css 全局 ::place-
# holder 作者规则收敛令牌 + opacity 1。本节锁七
# 项，行为侧 probe_secondary_text_aa.mjs P1–P4
# （含 :root 压回旧值 + ::placeholder computed
# 随令牌变双负对照）。
echo "§50 占位符色 AA 锁（fix_web_placeholder_aa，2026-12-01）"
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §50 " + msg)
def strip_css(t):
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)
def norm(v):
    return re.sub(r"\s+", "", v).lower()
tok_raw = (web / "styles" / "tokens.css").read_text(encoding="utf-8")
tok = strip_css(tok_raw)
dark_at = tok.find("@media (prefers-color-scheme: dark)")
light_tok, dark_tok = tok[:dark_at], tok[dark_at:]
def tokval(seg, name):
    m = re.search(re.escape(name) + r"\s*:\s*([^;]+);", seg)
    return norm(m.group(1)) if m else None
if tokval(light_tok, "--color-placeholder") != "#626267":
    bad("浅色 --color-placeholder 应为 #626267（压根底 4.69 ≥ AA；旧系统复刻值压根底仅 1.30）")
if tokval(light_tok, "--color-placeholder-strong") != "#55555a":
    bad("浅色 --color-placeholder-strong 应为 #55555a（占位加深一档；旧值压玻璃面仅 1.75、图形口径亦跌）")
if tokval(dark_tok, "--color-placeholder") != "#8e8e93":
    bad("深色 --color-placeholder 应覆盖为 #8e8e93（弱于深色次级 #98989d 保层级、压深底 ≥4.98；无覆盖时旧浅色值 9.6–12.5 层级倒置）")
if tokval(dark_tok, "--color-placeholder-strong") != "#aeaeb2":
    bad("深色 --color-placeholder-strong 应覆盖为 #aeaeb2（深色 strong 为提亮一档）")
if tokval(light_tok, "--color-placeholder") != tokval(light_tok, "--text-secondary"):
    bad("浅色 --color-placeholder 应与 --text-secondary 有意同值（AA 地板由根底 #DAE3F0 决定；分叉须先改判此口径）")
base = strip_css((web / "styles" / "base.css").read_text(encoding="utf-8"))
m = re.search(r"::placeholder\s*\{([^}]*)\}", base)
ph = norm(m.group(1)) if m else ""
if "color:var(--color-placeholder)" not in ph or "opacity:1" not in ph:
    bad("base.css 全局 ::placeholder 作者规则缺失或未收敛令牌（UA 默认跨引擎不一：Chromium 浅 4.48/深 3.85 跌线、Firefox 另带稀释）")
editor = strip_css((web / "styles" / "editor.css").read_text(encoding="utf-8"))
m = re.search(r"\.editor-body\.show-placeholder::before\s*\{([^}]*)\}", editor)
sp = norm(m.group(1)) if m else ""
if "color:var(--color-placeholder)" not in sp or "opacity" in sp:
    bad(".editor-body.show-placeholder::before 应走 --color-placeholder 且无 opacity 稀释（旧 --text-secondary × 0.45 实效浅 1.85/深 2.16）")
m = re.search(r"\.gallery-empty-label\s*\{([^}]*)\}", editor)
if m is None or "opacity" in norm(m.group(1)):
    bad(".gallery-empty-label 不得带 opacity 稀释（0.5 稀释实效浅 1.28/深 3.54 跌 AA；值归令牌）")
if re.search(r"\.gallery-empty-tile\.alt\s+\.gallery-empty-label", editor):
    bad(".gallery-empty-tile.alt .gallery-empty-label 规则应已退役（双瓦文案同值、稀释不分瓦）")
residue = []
for p in list((web / "styles").glob("*.css")) + [web / "index.html"] + list((web / "src").rglob("*.rs")):
    t = p.read_text(encoding="utf-8", errors="ignore").lower()
    if "c7c7cc" in t or "c0c0c6" in t:
        residue.append(str(p.relative_to(web)))
if residue:
    bad("旧占位符值字面量残留（应零残留）：" + ", ".join(residue))
if not fail:
    print("✓ §50 占位符色 AA：浅 #626267（与次级有意同值）/ strong #55555a + 深 #8e8e93 / #aeaeb2 + ::placeholder 作者规则收敛 + 两处稀释退役 + 旧值零残留")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 51) 开屏页化锁（feat_web_splash_rust_page，2026-12-02；节号沿革：feat_web_splash_replica 自带 §49 → 五线合流顺延 §51，本线整节改判、判据等强） ---
# 用户直令：开屏按 Web 首页结构以 Rust 重构、index 整个
# 按 Rust 重构（含文件格式）。形态：开屏 = Dioxus 页面
# （splash.rs，首页前的正式状态、结构与首页同类：内容
# 层透明、背景由根机制持有）；index.html 降为构建产物
# ——唯一维护源 = Rust 生成器 moment-gen-index
# （rust/tools/gen-index），Python 生成器退役。
# 本节锁六面：① 生成溯源（生成器 --check：index.html
# 产物逐字节一致 + 单色形态/单源断言——单源 =
# splash.rs 单色常量，生成器读取派生背板根段（矢量
# 逐段派生已退役），fix_web_splash_single_file 改
# 判：原 splash_art.rs 已并入 splash.rs、生成器不
# 再写它；仓库无手写 index 源即此锁本体）；② 根
# 段/静态片段规格常量（产物面：满高/根段单色由
# §21 并锁）；③ 结构负锁（静态 theme-color 缺席——
# 开屏期 meta 缺席、根单色经画布传播承载；外壳无
# 开屏管理器残留，静态脸 = 生成器同源片段为唯一
# 合法静态件）；④ 应用侧机制（SplashPage 源码：
# 根色/脸常量单源、SVG 注入（只承载 fg）/时序语
# 义/fg 多端规则/SPLASH 相位直接记行、开屏期根手
# apply_root_splash（splash.rs 内：单色直写）；
# splash.css 规格常量（全局样式表开屏分节）；main.rs
# 只留派生调用点 splash::apply_root_splash + claim
# 分发 distribute_theme_color + 内联撤 image +
# takeover 相位；splash_art.rs 不得存在）；⑤ Diag 遗
# 留通道（diag.rs drain 折旧外壳遗留相位、键名同串）；
# ⑥ 退役零残留（恐龙页/垫层/旧补写者/DWELL_MS/
# 100dvh 负锁，沿旧节）。
# 行为侧 probe_splash_replica.mjs（真 dist：呈现/时序/
# 交接）+ probe_splash_frames.mjs（帧级收敛）。
echo "§51 开屏页化锁（feat_web_splash_rust_page，2026-12-02）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, re, subprocess, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §51 " + msg)
html = (web / "index.html").read_text(encoding="utf-8")
# ① 生成溯源：构建 Rust 生成器并 --check（index 产
# 物逐字节 + 色码形态 + 渐变单源对账，生成器内断言）。
b = subprocess.run(["cargo", "build", "--quiet", "-p", "moment-gen-index"],
                   cwd=root / "rust", capture_output=True, text=True)
if b.returncode != 0:
    bad("moment-gen-index 构建失败: " + (b.stdout + b.stderr).strip()[-200:])
else:
    r = subprocess.run([str(root / "rust/target/debug/moment-gen-index"), "--check"],
                       capture_output=True, text=True)
    if r.returncode != 0:
        bad("生成溯源不一致（index.html 与生成器输出逐字节不符或渐变单源断裂，须 cargo run -p moment-gen-index -- --apply 并对账 splash.rs 常量）: " + (r.stdout + r.stderr).strip()[:200])
if (root / "scripts/gen_splash_svg.py").exists():
    bad("Python 生成器 gen_splash_svg.py 应已退役（生成职责在 rust/tools/gen-index）")
if "moment-gen-index" not in html:
    bad("index.html 缺生成声明横幅（moment-gen-index）")
if "<!-- MN-APP-CONFIG:INJECT -->" not in html:
    bad("index.html 缺 __APP_CONFIG__ 注入点标记（MN-APP-CONFIG:INJECT）")
# ② 根段/静态片段规格常量（产物面）
for token in (
    'html { height: 100%; }',
    "<!-- MN-ROOT-GEN:BEGIN -->",
    '<div id="main"></div>',
    '<div id="mn-splash-static">',
    '#mn-splash-static { position: fixed; inset: 0; z-index: 5900; overflow: hidden; }',
    # 背板呼吸 + 节奏锚点（opt_web_splash_pacing）：背板
    # 与应用件同参同播（静态 CSS 同值复刻）、锚点脚本在位。
    # 承载改判（fix_web_splash_anim_root）：呼吸挂 svg 元
    # 素本体 .mn-splash-art-*（组上动画 WebKit 吞帧）。
    '#mn-splash-static .mn-splash-art-logo { transform-origin: 50% 43.56%; will-change: transform; animation: mnSplashBreathLogo 1000ms linear 500ms both; }',
    '#mn-splash-static .mn-splash-art-tag { will-change: transform; animation: mnSplashBreathTagCss 1000ms linear 500ms both; }',
    'window.__mnSplashT0 = performance.now();',
    'body { background-color: #1462C4; }',
    'body { background-color: #131315; }',
):
    if token not in html:
        bad(f"根段/静态片段规格常量缺失: {token[:60]}")
# ③ 结构负锁：静态 theme 缺席 + 外壳无管理器残留
# （静态开屏脸只许生成器同源片段 #mn-splash-static 一
# 件，应用件 id="mn-splash" 不得静态出现在 index）
if 'name="theme-color"' in html:
    bad("index.html 不得含静态 theme-color meta（开屏期缺席、claim 由应用创建）")
# 注（opt_web_splash_pacing 改判）：'mnSplashBreath' 自
# 本负锁移除——呼吸关键帧名现为背板静态 CSS 的合法呈现
# 规则（与应用件同参同播、由 ② 正锁逐值守），不再是管
# 理器残留签名；JS 管理器面（__mnChrome/pending 暂存/
# MN-SPLASH-GEN 生成标记）仍在本负锁。
for token in ('id="mn-splash"', 'MN-SPLASH-GEN', '__mnChrome',
              'data-mn-chrome', 'moment_splash_pending_v1'):
    if token in html:
        bad(f"外壳开屏管理器残留: {token}")
# 注：moment_boot_ok 不在负锁列——它已不是开屏就绪
# 输入（就绪 = 应用内 boot_ready 信号），仍是 diag
# 存活信号供外壳看门狗/救援快照读（diag.rs 写、救援
# 脚本读，行为面对账见报告救援对账表）。
# ④ 应用侧机制：脸/根单色常量（splash.rs 单源）/开屏
# 页/开屏样式/根机制。原 splash_art.rs 已并入
# splash.rs：art 规格常量改自 splash.rs 读、旧文件不
# 得存在。
if (web / "src/splash_art.rs").exists():
    bad("splash_art.rs 应已并入 splash.rs 删除（fix_web_splash_single_file 单源收拢）")
art = (web / "src/splash.rs").read_text(encoding="utf-8")
for token in (
    '<stop offset="0" stop-color="#2076D9"/>',
    '<stop offset="1" stop-color="#247CE0"/>',
    '<stop offset="0" stop-color="#1B1B1D"/>',
    '<stop offset="1" stop-color="#39393B"/>',
    'viewBox="0 0 1179 2556" preserveAspectRatio="xMidYMid slice"',
    'matrix(0.026481400000000002 0.0 0.0 -0.026481400000000002 453.915 1249.0845359999998)',
    'matrix(0.030519 0.0 0.0 -0.030519 459.871 1651.063)',
    'translate(589.5 1113.5)',
    'pub const SPLASH_COLOR_LIGHT: &str = "#1462C4";',
    'pub const SPLASH_COLOR_DARK: &str = "#131315";',
):
    if token not in art:
        bad(f"splash.rs 规格常量（原 splash_art 面）缺失: {token[:60]}")
splash = art
for token in (
    "pub fn SplashPage(",
    "dangerous_inner_html: SPLASH_SVG_HTML",
    '"phase show t={} theme=absent"',
    '"phase data t={}"',
    # timeline 行改判（feat_web_diag_decision_coverage
    # 合流，2026-12-02）：收敛路加 reason 分项，旧字面
    # "phase timeline t={}" 退役；现行三条字面齐备才绿
    # （reduced 直记 / anim 背板期走完快路 / {via} 回送
    # anim|mirror|noel），判据等强。
    '"phase timeline t={} reason=reduced"',
    '"phase timeline t={} reason=anim"',
    '"phase timeline t={} reason={via}"',
    '"phase exit t={} data={} timeline={} theme=absent"',
    # 节奏锚点与记账（opt_web_splash_pacing）：挂载读锚、
    # 位移动画延迟接续相位、exit 拍 pace 行（dwell 自锚
    # 起算/purewait/lag）。
    '"phase pace t={} anchor={} dwell={} purewait={} lag={}"',
    # 动画承载记行（fix_web_splash_anim_root）：位移接续
    # 的 elapsed/delay 决策记行（红线 8）+ 承载精修动态
    # 关键帧 + 位移 eval 作用于 svg 元素本体。
    '"phase anim t={} elapsed={} delay={}"',
    "mnSplashBreathTagDyn",
    ".mn-splash-art-logo, .mn-splash-art-tag",
    "__mnSplashT0",
    "animationDelay",
    '"phase end t={} theme={}"',
    '"phase skip t={} r=rescue"',
    "animationend",
    "getTiming",
    "vw / vh <= 0.62",
    "Math.min(0.72, vw / 1200)",
    "wrap(logo, 589.5, 1113.5, 0.5, 0.35);",
    "wrap(tag, 589, 1640, 0.5, 0.69);",
    # fg 监听清理纪律（fix_web_splash_body_model）：具名
    # 清理槽 + 卸载同步摘除（此前匿名残留）。
    "__mnSplashFgCleanup",
    "fn sync_splash_cleanup()",
    # 开屏期根手（fix_web_splash_single_file 自 main.rs
    # 迁入本文件；fix_web_splash_single_color 改判为
    # 单色直写形态）：html/body 内联单色 + 无图、与
    # apply_root_bg 单值路径同口径；静态件挂载同拍摘除。
    "pub(crate) fn apply_root_splash()",
    'bs.set_property("background-image", "none")',
    'bs.set_property("background-color", color)',
    'style.set_property("background-color", color)',
    "getElementById('mn-splash-static')",
):
    if token not in splash:
        bad(f"splash.rs 开屏页要素缺失: {token[:60]}")
splash_css = (web / "styles/splash.css").read_text(encoding="utf-8")
# 承载负锁（fix_web_splash_anim_root）：呼吸不得回到
# SVG <g>——组上呼吸类（mn-splash-breath-*）与用户单位
# 旧标语关键帧（mnSplashBreathTag）在产物/源码三面零
# 在位；呼吸只许挂 svg 元素本体 .mn-splash-art-*（正锁
# 在 ② 与下方 splash_css 规格常量）。
for token in ('mn-splash-breath-logo', 'mn-splash-breath-tag'):
    if token in html or token in art or token in splash_css:
        bad(f"组上呼吸承载回潮: {token}（呼吸须挂 svg 元素本体 .mn-splash-art-*、组上动画在 WebKit 主线程吞帧）")
if '@keyframes mnSplashBreathTag {' in splash_css or '@keyframes mnSplashBreathTag {' in html:
    bad("标语旧用户单位关键帧 mnSplashBreathTag 回潮（CSS 口径为 mnSplashBreathTagCss / 动态 mnSplashBreathTagDyn）")
for token in (
    "#mn-splash { position: fixed; inset: 0; z-index: 5900; overflow: hidden; }",
    "#mn-splash .mn-splash-art { position: absolute; display: block; inset: 0; width: 100%; height: 100%; }",
    ".mn-splash-logo-d { display: none; }",
    ".mn-splash-tagline { fill: #FFFFFF; }",
    ".mn-splash-tagline { fill: #F5F5F7; }",
    "mnSplashBreathLogo 1000ms linear 500ms both",
    "mnSplashBreathTagCss 1000ms linear 500ms both",
    "#mn-splash .mn-splash-art-logo { transform-origin: 50% 43.56%; will-change: transform; animation: mnSplashBreathLogo 1000ms linear 500ms both; }",
    "#mn-splash .mn-splash-art-tag { will-change: transform; animation: mnSplashBreathTagCss 1000ms linear 500ms both; }",
    "46% { transform: scale(1.035); animation-timing-function: cubic-bezier(0.4, 0, 0.2, 1); }",
    "46% { transform: translateY(-0.9%); animation-timing-function: cubic-bezier(0.4, 0, 0.2, 1); }",
    "#mn-splash.mn-splash-leaving { opacity: 0; transition: opacity 260ms ease-out; pointer-events: none; }",
):
    if token not in splash_css:
        bad(f"styles/splash.css 规格常量缺失: {token[:60]}")
main_rs = (web / "src/main.rs").read_text(encoding="utf-8")
for token in (
    # 开屏专属段已迁 splash.rs（fix_web_splash_single_
    # file）：main.rs 派生 effect 只留调用点。
    "splash::apply_root_splash()",
    "fn distribute_theme_color()",
    'set_property("background-image", "none")',
    '"phase takeover t={} claimed=1"',
    "boot_ready.set(true);",
    "splash::SplashPage {",
    # 开屏期整页不绘（page-current 组 opacity 单点抑
    # 制；退出拍恢复）——S1/S10b/S11 像素实证后补锁。
    'if *splash_phase.read() == 0 { "opacity:0;pointer-events:none;" } else { "opacity:1;pointer-events:auto;" }',
):
    if token not in main_rs:
        bad(f"main.rs 根机制/开屏接通要素缺失: {token[:60]}")
if '"__mnChrome"' in main_rs or "fn notify_chrome_claim" in main_rs or "notify_chrome_claim(color);" in main_rs:
    bad("main.rs 外壳 claim 通道代码形态残留（__mnChrome 反射调用/notify_chrome_claim 应已退役；散文提及不在此列）")
if "mod splash_art" in main_rs or "splash_art::" in main_rs or "splash_art::" in splash:
    bad("splash_art 模块引用残留（已并入 splash.rs 单源，mod/use/路径形态不得存在；散文提及不在此列）")
# ⑤ Diag 遗留通道（drain 折旧外壳遗留相位）
diag = (web / "src/diag.rs").read_text(encoding="utf-8")
for token in ("moment_splash_pending_v1", "fn drain_splash_events()", "drain_splash_events();",
              '"phase show t={at}"', '"phase exit t={at} data={d} timeline={tl}"',
              '"phase takeover t={at} claimed={claimed}"'):
    if token not in diag:
        bad(f"diag.rs SPLASH 遗留 drain 通道缺失要素: {token}")
# ⑥ 退役面零残留（选择器/标记形态；散文提及不在此列）
for token in ('class="splash"', 'class="dino"', 'class="spinner"', 'class="countdown-text"',
              '.countdown-text {', '.spinner {', '.spinner circle', '.dino {',
              "querySelector('#main .splash')", 'viewBox="0 0 512 512"'):
    if token in html:
        bad(f"恐龙启动页退役残留: {token}")
# 负锁（改判回潮即红）：旧原生垫层字面量的赋值形态
# （meta content / background 声明）零残留——画布/
# logo 渐变停点表内的同值 stop-color 不在此列（那是
# art 本体，现居 splash.rs 常量单源）。
for token in ('content="#2379DC"', 'content="#1F1F21"',
              'background: #2379DC', 'background: #1F1F21',
              'html, body, #mn-splash { background', '#mn-splash { background',
              'html, body { background', 'html { background',
              'mn-splash-edge', 'mn-splash-bg',
              'function restChrome', 'restChrome()', 'chromeRested'):
    if token in html:
        bad(f"旧垫层字面量/合并选择器/旧补写者/已退役背景层代码形态残留: {token}")
if "DWELL_MS" in html or "DWELL_MS" in splash:
    bad("独立驻留计时器 DWELL_MS 应已退役（动效结束∧就绪语义）")
if "100dvh" in html or "100dvh" in splash_css:
    bad("开屏覆盖禁以 100dvh 定尺（定尺锚 = fixed inset:0 视口锚）")
# 定尺锚改判（fix_web_splash_gradient_coverage）：旧
# 「art 过扫定尺（lvw/lvh + 安全区外扩）」负锁前提已
# 消失——场进 SVG 后，盒 = #mn-splash 的 fixed inset:0
# 视口锚盒、art 在盒内 inset:0 满铺；splash.css 再现
# lvw/lvh 定尺即回潮红。
if "100lvw" in splash_css or "100lvh" in splash_css:
    bad("开屏定尺禁以 lvw/lvh 外扩（定尺锚 = fixed inset:0 视口锚、art 盒内满铺）")
if not fail:
    print("✓ §51 开屏页化：生成溯源（moment-gen-index --check index 逐字节 + 根段单色对账 + SVG 全等）+ 开屏 = Dioxus 页（splash.rs 单源：根单色常量/脸 SVG（只承载 fg）/时序/fg/相位/根手单色直写 + splash.css 样式分节规格；splash_art.rs 已并入删除）+ main.rs 只留调用点/claim 分发/内联撤 image + 静态片段在位/无静态 theme-color 负锁 + 退役零残留")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 52) 存储模式判定锁（fix_web_storage_mode，2026-12-01；节号沿革：本线自带 §48，2026-12-01 五线合流时 §48 启动层可读性先到、本节顺延改号 §52） ---
# 真机实报：正常模式冷启出「临时会话」横幅（session
# 支）。定因：Unavailable（install 非 handle 步失败）在
# wait_ready 首次失败即一票定案、零重探，一次瞬时失败
# 即整会话降级（假阳）。根治形态：判定收敛 wait_ready
# 单点——非隐私签名 Unavailable 以全新 Worker 有界重
# 探（UNAVAILABLE_REPROBES=3、分类每次重估）连续失败
# 才定案，桥层 Failed 再探 1 次；隐私签名仍一次定案
# （纯函数以 !ephemeral 钉死、无痕支即时分流不变）；
# 定案行带 attempts=N 记账；marker 生命周期两口（无
# 存量可恢复 → 清除记行、恢复延期 → 结果行）。本节锁
# 机制七件：(i) 再探决策纯函数与上限常量；(ii)
# wait_ready 两臂消费决策函数且各以 reset_bridge 重建
# Worker 再探（连同接管臂共 ≥3 处）；(iii) WaitOutcome
# 携 attempts 且定案行 attempts= 恰两处（dual/阻断）；
# (iv) marker 四行齐备（recovered / stale cleared /
# no-state cleared / recovery deferred）；(v) 重探恢复
# 行与 strike 行在位。行为侧 probe_storage_mode.mjs。
echo "§52 存储模式判定锁（fix_web_storage_mode，2026-12-01）"
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §52 " + msg)
persist = (web / "src/persist.rs").read_text(encoding="utf-8")
flat = re.sub(r"\s+", " ", persist)
# (i) 决策纯函数与上限
for token in ("pub const UNAVAILABLE_REPROBES: u32 = 3;",
              "pub const INIT_FAILED_REPROBES: u32 = 1;",
              "pub fn unavailable_should_reprobe(ephemeral: bool, strikes: u32) -> bool",
              "pub fn init_failed_should_reprobe(strikes: u32) -> bool",
              "!ephemeral && strikes <= UNAVAILABLE_REPROBES",
              "strikes <= INIT_FAILED_REPROBES"):
    if token not in flat:
        bad(f"persist.rs 缺再探决策要素: {token}")
# (ii) wait_ready 两臂消费决策 + 重建再探
m = re.search(r"async fn wait_ready\(\).*?async fn unavailable_state", persist, flags=re.S)
if not m:
    bad("persist.rs 未找到 wait_ready 函数段")
else:
    seg = re.sub(r"\s+", " ", m.group(0))
    if not re.search(r"unavailable_should_reprobe\(\s*info\.is_ephemeral_signature\(\),\s*unavail_strikes,?\s*\)", seg):
        bad("wait_ready Unavailable 臂未以签名+计数消费 unavailable_should_reprobe")
    if not re.search(r"init_failed_should_reprobe\(failed_strikes\)", seg):
        bad("wait_ready Failed 臂未消费 init_failed_should_reprobe")
    if seg.count("reset_bridge();") < 3:
        bad("wait_ready 内 reset_bridge 应 ≥3 处（接管/Unavailable/Failed 三臂各一）")
    if "sqlite unavailable strike {unavail_strikes}/{UNAVAILABLE_REPROBES}, re-probing with fresh worker" not in seg:
        bad("wait_ready 缺 strike 记行（重探实动须入 Diag）")
    if "sqlite init recovered after re-probes" not in seg:
        bad("wait_ready 缺重探恢复记行")
# (iii) attempts 记账
if "Unavailable(InstallInfo, u32)" not in flat:
    bad("WaitOutcome::Unavailable 未携 attempts")
if "return WaitOutcome::Unavailable(info, unavail_strikes);" not in flat:
    bad("Unavailable 定案未回传连续失败计数")
if flat.count("attempts={attempts}") != 2:
    bad("定案行 attempts={attempts} 应恰两处（dual 降级行 + sqlite 阻断行）")
# (iv) marker 生命周期四行
for line in ("session fallback recovered: idb re-migrated to sqlite",
             "session fallback marker stale, cleared",
             "session fallback marker cleared: no idb state to recover",
             "session fallback recovery deferred: migration fell back to idb load, marker kept"):
    if persist.count(line) != 1:
        bad(f"marker 生命周期记行应恰一处: {line}")
if not fail:
    print("✓ §52 存储模式判定：再探决策纯函数+上限 / wait_ready 两臂重建再探 / attempts 记账 / marker 生命周期四行")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 53) 开屏根单色单持有锁（fix_web_splash_single_color 改判，2026-12-02；范围 = 开屏相位 only） ---
# 用户定案（2026-12-02 拍板）：开屏根页面色 = 单色
# ——与其它页面同一种东西：html/body 持有的一个
# background-color，开屏期取开屏的值。此前两代形态
# 均已排除：① body 两层叠（平色 + CSS 渐变图像层、
# 盒外露平色 =「两个底色」）；② SVG 单件承载场 +
# 根清零（fixed 层够不到 Safari 上下 chrome 区、根
# 无色可传播 → 实心白栏）；③ 渐变本身天生两端点色，
# 用户点选单色 #1462C4（原渐变下端深蓝），深色同口
# 径取深端 #131315。
# 定性：SPLASH_COLOR_* 单色常量 = 开屏相位根页面色
# 之值、唯一事实源；背板根段 body 先行持色（html 不
# 指定 background、传播门开），应用期根手
# apply_root_splash 以 apply_root_bg 同口径同值直
# 写。SVG 只承载 fg。交接拍归 apply_root_bg 既有口
# 径（§51 守），交接之后不在本节范围；其它页面/组
# 件颜色一概不在本节普查面（不动、不锁）。
# 锁面：① 根段（MN-ROOT-GEN）单色持有：body 背景
# 色 = 常量逐值（浅/深 media 分工）、html 规则无
# background、段内无 background-image（字面一层）；
# ② SVG 无场：splash.rs 与 index 全文零 mn-splash-
# field 形态（负对照：加回场矩形即红）+ 静态片段在
# 位；③ 写者形态：apply_root_splash 直写单色
# （html/body background-color = color 变量 + image
# none + 镜像同值）、段内无 transparent 写、无字面
# 色码、值只来自 SPLASH_COLOR_* 常量按 scheme 选；
# ④ splash.css 组件层无 background + 无场规则 +
# fixed inset:0 视口锚（fg 几何面）；⑤ 单色形态：
# SPLASH_COLOR_LIGHT/DARK 恰一枚 #RRGGBB 且逐值 =
# #1462C4/#131315 + SPLASH_GRADIENT_* 不存在（渐变
# 常量退役）+ const SPLASH_JOIN 不存在（衔接色退
# 役）+ 旧衔接值 #3594F5 不得出现在 splash.rs 代码
# 区与根段（#272729 仅许存于 logo SVG 本体）。
echo "§53 开屏根单色单持有锁（fix_web_splash_single_color，2026-12-02）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §53 " + msg)
html = (web / "index.html").read_text(encoding="utf-8")
splash = (web / "src/splash.rs").read_text(encoding="utf-8")
splash_css = (web / "styles/splash.css").read_text(encoding="utf-8")
COLOR_L = "#1462C4"
COLOR_D = "#131315"
# ① 根段单色持有：body 单色逐值 + html 无 background + 无 image 层
m = re.search(r"<!-- MN-ROOT-GEN:BEGIN -->(.*?)<!-- MN-ROOT-GEN:END -->", html, flags=re.S)
if not m:
    bad("index.html 缺 MN-ROOT-GEN 根段")
else:
    seg = m.group(1)
    if f"body {{ background-color: {COLOR_L}; }}" not in seg:
        bad("根段 body 背景色应为开屏单色（浅 #1462C4、与 splash.rs 常量逐值同）")
    if f"body {{ background-color: {COLOR_D}; }}" not in seg:
        bad("根段深色 body 背景色应为开屏单色（深 #131315、与 splash.rs 常量逐值同）")
    if "background-image" in seg:
        bad("根段出现 background-image（开屏根色字面一层、只许 background-color 单色）")
    hm = re.search(r"html \{([^}]*)\}", seg)
    if not hm:
        bad("根段缺 html 规则")
    elif "background" in hm.group(1):
        bad("根段 html 规则指定了 background（html 不指定、传播门保持开）")
    if seg.count("background-color") != 2:
        bad(f"根段 background-color 应恰 2 处（浅 + 深 media，现 {seg.count('background-color')} 处）")
if 'id="mn-splash-static"' not in html:
    bad("index 缺静态开屏片段 #mn-splash-static（背板首帧承载）")
# ② SVG 无场：场形态零在位（splash.rs + index + splash.css）
for name, frag in (("splash.rs", splash), ("index.html", html), ("styles/splash.css", splash_css)):
    if "mn-splash-field" in frag:
        bad(f"{name} 出现场形态 mn-splash-field（场已退出 SVG、根色归 body 单色）")
# ③ 写者形态：apply_root_splash 单色直写
g = re.search(r"pub\(crate\) fn apply_root_splash\(\).*?\n\}", splash, flags=re.S)
if not g:
    bad("splash.rs 未找到 apply_root_splash 函数段")
else:
    seg = g.group(0)
    if "SPLASH_COLOR_DARK" not in seg or "SPLASH_COLOR_LIGHT" not in seg:
        bad("apply_root_splash 未按 scheme 取 SPLASH_COLOR_* 常量（单色单源）")
    if 'bs.set_property("background-color", color)' not in seg:
        bad("apply_root_splash 未直写 body background-color 单色")
    if 'style.set_property("background-color", color)' not in seg:
        bad("apply_root_splash 未直写 html background-color 单色")
    if 'bs.set_property("background-image", "none")' not in seg:
        bad("apply_root_splash 未压 body background-image（根上字面一层）")
    if "transparent" in seg:
        bad("apply_root_splash 仍写 transparent（双清零形态已退役、开屏期根持单色）")
    if re.search(r'"#[0-9A-Fa-f]{6}"', seg):
        bad("apply_root_splash 段内出现字面色码（色值只许来自 SPLASH_COLOR_* 常量）")
# ④ 组件层：规则无 background + 视口锚（fg 几何面）
for sel in ("#mn-splash {", ".mn-splash-art {"):
    i = splash_css.find(sel)
    if i < 0:
        bad(f"splash.css 缺 {sel} 规则")
    else:
        decl = splash_css[i:splash_css.find("}", i)]
        if "background" in decl:
            bad(f"splash.css {sel} 规则不得持有 background（根色归 html/body、组件层不另画）")
if "#mn-splash { position: fixed; inset: 0;" not in splash_css:
    bad("splash.css #mn-splash 应为 position:fixed; inset:0 视口锚（不依赖 body 高度链）")
# ⑤ 单色形态 + 渐变/衔接色退役
for name, want in (("SPLASH_COLOR_LIGHT", COLOR_L), ("SPLASH_COLOR_DARK", COLOR_D)):
    mm = re.search(name + r': &str = "([^"]*)"', splash)
    if not mm:
        bad(f"splash.rs 缺 {name} 常量")
    elif mm.group(1) != want:
        bad(f"{name} 应逐值 = {want}（用户点选单色，实 {mm.group(1)}）")
if "SPLASH_GRADIENT" in splash:
    bad("SPLASH_GRADIENT 渐变常量回潮（已退役：开屏根色为单色常量）")
if "const SPLASH_JOIN" in splash:
    bad("SPLASH_JOIN 衔接色常量回潮（已退役：开屏根色为单色常量、无衔接值）")
code = splash.split("pub const SPLASH_SVG_HTML")[0]
if "#3594F5" in code:
    bad("splash.rs 代码区残留旧衔接值 #3594F5（衔接色退役后不得再存）")
if m and "#3594F5" in m.group(1):
    bad("根段残留旧衔接值 #3594F5")
if not fail:
    print("✓ §53 开屏根单色单持有：根段 body 单色逐值（浅 #1462C4/深 #131315、html 无 background、无 image 层）/ SVG 无场形态 / 写者单色直写（无清零、无字面色）/ 组件层无 background+视口锚 / 单色形态+渐变与衔接色退役零回潮")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 54) 诊断决策覆盖普查锁（feat_web_diag_decision_coverage，2026-12-02；红线第 8 条 Web 版，对原生 DD211 的等价形态；节号沿革：本线自带 §53 与开屏线单色锁 §53 撞号，2026-12-02 合流顺延 §54，判据不变） ---
# 清单 rust/apps/web/diag_coverage.manifest（模块 × 源文件 ×
# decision 锚 × 检测路径 × 定性注）与代码双向对账：
# (i) 清单每锚须在所列源文件的 diag 文本中实存（锚内 {}
# 占位按通配匹配）；(ii) 每条检测路径须真实：probe:<文件>
# 须在 tests/ 实存且读 Diag（moment_diag_v1）或含本条锚
# 的静态头，diag:<TAG> 须在所列文件实存该 TAG 的 diag
# 调用；(iii) 反向全覆盖：src 下每个 .rs/.js 文件必须被
# 清单某行认领（无决策点文件以空锚 + 定性注登记）；
# (iv) 空锚行必须有定性注。负对照（改名锚/删记行/清单
# 指向不存在探针各恰红）实测账见
# docs/reports/feat_web_diag_decision_coverage.md。
echo "§54 诊断决策覆盖普查锁（feat_web_diag_decision_coverage，2026-12-02）"
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
root = web.parents[2]
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §54 " + msg)
mpath = web / "diag_coverage.manifest"
if not mpath.exists():
    bad("清单缺失: rust/apps/web/diag_coverage.manifest")
    sys.exit(1)
entries = []
for ln, raw in enumerate(mpath.read_text(encoding="utf-8").splitlines(), 1):
    line = raw.strip()
    if not line or line.startswith("#"):
        continue
    parts = [p.strip() for p in line.split("|")]
    if len(parts) != 5:
        bad(f"清单第 {ln} 行字段数 != 5: {line[:60]}")
        continue
    entries.append((ln, *parts))
if len(entries) < 30:
    bad(f"清单条目过少（{len(entries)} < 30），疑被截断")
claimed = {}
def anchor_re(anchor):
    parts = re.split(r"\{[^}]*\}", anchor)
    return re.compile(".*?".join(re.escape(p) for p in parts))
for ln, module, files_s, anchors_s, checks_s, note in entries:
    files = [f.strip() for f in files_s.split(",") if f.strip()]
    texts = {}
    for rel in files:
        p = web / "src" / rel
        if not p.exists():
            bad(f"[{module}] 清单文件不存在: src/{rel}")
            continue
        texts[rel] = p.read_text(encoding="utf-8")
        claimed.setdefault(rel, []).append(module)
    combined = "\n".join(texts.values())
    anchors = [a.strip() for a in anchors_s.split(";") if a.strip()]
    if not anchors and not note:
        bad(f"[{module}] 空锚行缺定性注（清单第 {ln} 行）")
    for a in anchors:
        if not anchor_re(a).search(combined):
            bad(f"[{module}] decision 锚在所列文件无实存: {a[:60]}")
    checks = [c.strip() for c in checks_s.split(",") if c.strip()]
    if anchors and not checks:
        bad(f"[{module}] 有锚无检测路径登记")
    for c in checks:
        if c.startswith("probe:"):
            name = c[len("probe:"):]
            pp = root / "tests" / name
            if not pp.exists():
                bad(f"[{module}] 检测探针不存在: tests/{name}")
                continue
            ptext = pp.read_text(encoding="utf-8")
            heads = [a.split("{")[0] for a in anchors if a.split("{")[0]]
            if "moment_diag_v1" not in ptext and not any(h in ptext for h in heads):
                bad(f"[{module}] 探针 tests/{name} 未读 Diag 且不含本条锚")
        elif c.startswith("diag:"):
            tag = c[len("diag:"):]
            if f'"{tag}"' not in combined:
                bad(f"[{module}] diag:{tag} 在所列文件无该 TAG 的 diag 调用")
        else:
            bad(f"[{module}] 未知检测路径形态: {c}")
src = web / "src"
for p in sorted(src.rglob("*")):
    if p.is_file() and p.suffix in (".rs", ".js"):
        rel = str(p.relative_to(src))
        if rel not in claimed:
            bad(f"源文件未被清单认领: src/{rel}")
if not fail:
    print(f"✓ §54 诊断决策覆盖：清单 {len(entries)} 条 × 锚实存/检测路径真实 双向对账 + src 全文件认领 + 空锚必注")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 55) 导出跟随当前页面锁（audit_export_web_sync_20261203） ---
# 四缺口根治的机制锁（判据见 docs/reports/
# audit_export_web_sync_20261203.md）：① 根字号采集 rootFs
# + doc_to_html 钉 font-size（当前文字大小档位跟随）；
# ② 快照不再拍平双栏（拍平片段零残留）+ layout 实况采集
# + 导出壳双栏网格 CSS + 兜底分栏走 column_boundary 单点；
# ③ video/musicCard 文件收集 + video 兜底臂 + 快照媒体
# （video/audio/source）blob 转 data:；④ lang 走
# i18n::current()（zh-CN 字面零残留）+ 兜底文案键五语
# 齐备 + i18n t()/current() 的 runtime 守卫在位。
# 负对照：还原任一机制（如 JS 拍平片段复活、lang 字面
# 复活）本节恰红（实测账见同报告）。
echo "§55 导出跟随当前页面锁（audit_export_web_sync_20261203）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import json, pathlib, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §55 " + msg)
exp = (web / "src/editor/export.rs").read_text(encoding="utf-8")
i18n = (web / "src/i18n.rs").read_text(encoding="utf-8")
# ① 字号跟随
if "rootFs" not in exp or "root_font_size" not in exp or ";font-size:{}" not in exp:
    bad("根字号采集/钉死缺失（rootFs → root_font_size → <html> font-size）")
# ② 双栏跟随
if "kids.push(col.removeChild" in exp:
    bad("快照双栏拍平片段复活（.editor-column 子节点搬平）")
if "layout = bodyEl.classList.contains('is-independent-scroll')" not in exp:
    bad("快照 layout 实况采集缺失")
if ".editor-body.export-cols{display:grid" not in exp:
    bad("导出壳双栏网格 CSS 缺失")
if "column_boundary(doc, cols_anchor)" not in exp:
    bad("兜底分栏未走 column_boundary 单点")
# ③ video / musicCard 文件形
if '"video" | "musicCard"' not in exp:
    bad("collect_export_files 漏收 video/musicCard 文件")
if '"video" => export_video_html' not in exp:
    bad("block_html video 兜底臂缺失")
if "querySelectorAll('video, audio, source')" not in exp:
    bad("快照媒体 blob 转换缺失（video/audio/source）")
# ④ 语言跟随
if 'lang=\\"zh-CN\\"' in exp:
    bad("导出 <html lang> zh-CN 字面复活（应走 i18n::current()）")
if "crate::i18n::current()" not in exp:
    bad("doc_to_html 未以 i18n::current() 出 lang")
for lit in (">图片未能导出<", ">空画廊<", ">下载附件<", "说明：{caption}"):
    if lit in exp:
        bad(f"兜底文案字面复活: {lit}（应走 export.* 语言键）")
keys = ["export.img_failed", "export.gallery_empty", "export.gallery_label",
        "export.img_alt", "export.card_text_hint", "export.att_download",
        "export.att_name", "export.music_link", "export.web_link",
        "export.header_label", "export.video_failed", "export.md_caption",
        "export.md_image_named", "export.md_image_plain"]
for code in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"):
    pack = json.loads((web / f"lang/{code}.json").read_text(encoding="utf-8"))
    missing = [k for k in keys if k not in pack]
    if missing:
        bad(f"{code} 缺导出兜底键: {missing}")
if i18n.count("Runtime::try_current") < 2:
    bad("i18n t()/current() runtime 守卫不足两处（GlobalSignal 裸读会 panic 于无头路径）")
if not fail:
    print("✓ §55 导出跟随：根字号钉死 / 双栏保留（快照+兜底同分界） / video·music 文件形全链 / lang 与兜底文案五语跟随 + i18n 守卫")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1


# --- 56) 备份页常驻数据风险提示锁（P-04，2026-12-03） ---
# 此前「清站点数据 = 笔记全失」只写在救援层边界文案、
# 故障时才出现；现 Web 备份页导出/导入区下方常驻
# （.backup-note.warn 警示色变体），原生备份页同位补
# 本机口径一键（删 App 即失）。判据：① Web 渲染点在位
# （BackupView 内 backup-note warn + 键引用）；② 样式
# 变体走 --color-warning 令牌；③ 两键五语齐备非空；
# ④ 原生消费面有 data_risk_note_app 字面引用（与深检
# 僵尸键门同面）。负对照：删任一键/摘渲染点本节恰红。
echo "§56 备份页常驻数据风险提示锁（P-04，2026-12-03）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import json, pathlib, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §56 " + msg)
settings = (web / "src/settings.rs").read_text(encoding="utf-8")
panels = (web / "styles/panels.css").read_text(encoding="utf-8")
if 'class: "backup-note warn"' not in settings or 'backup.data_risk_note' not in settings:
    bad("Web 备份页常驻风险提示渲染点缺失（backup-note warn + backup.data_risk_note）")
if ".backup-note.warn" not in panels or "color: var(--color-warning)" not in panels:
    bad(".backup-note.warn 警示色变体缺失（应走 --color-warning 令牌）")
for code in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"):
    pack = json.loads((web / f"lang/{code}.json").read_text(encoding="utf-8"))
    for k in ("backup.data_risk_note", "backup.data_risk_note_app"):
        if not pack.get(k, "").strip():
            bad(f"{code} 缺风险提示键或为空: {k}")
ios_dir = root / "rust/apps/ios/app"
swift_hit = False
if ios_dir.is_dir():
    for f in ios_dir.glob("*.swift"):
        if 'Lang.t("backup.data_risk_note_app")' in f.read_text(encoding="utf-8", errors="ignore"):
            swift_hit = True
            break
if not swift_hit:
    bad("原生备份页未引用 backup.data_risk_note_app（常驻提示未落原生面）")
if not fail:
    print("✓ §56 风险提示常驻：Web 备份页渲染点 + 警示色变体令牌 + 两键五语齐备 + 原生同位引用")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 57) 种子播种门锁（fix_seed_replant_gate_20261203） ---
# 2026-12-03 改判（supersede 2026-12-02「记录为零即
# 播」）：播种门 = 记录为零 且 收口标记缺失（标记 =
# 本库已完成初始化，居所 [208] 不变）。本节锁机制形
# 态：① plant_seed_if_empty 门内读 seed_demo_
# backfilled（摘门条件即红——负对照实测：还原为单条
# 件 is_empty 时 §57 恰红而播种体赋值语句不顶数）；
# ② 加载面存量盖戳记行 + seed_stamp_stock 并入写回
# 收敛（盖戳不落盘即红）；③ SEED gate 决策记行在
# 位；④ 探针六例锚（E 已收口空库零播种 / F 导入空备
# 份零重播）在册。行为面由 cargo seed_plant_tests 六
# 测 + probe_demo_backfill_import 六例实跑守（原生同
# 门锁见 verify_ios [214]）。
echo "§57 种子播种门锁（fix_seed_replant_gate_20261203）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §57 " + msg)
main = (web / "src/main.rs").read_text(encoding="utf-8")
k = main.find("fn plant_seed_if_empty")
fnseg = main[k:k + 300] if k >= 0 else ""
if k < 0:
    bad("plant_seed_if_empty 缺失")
elif "|| data.seed_demo_backfilled" not in fnseg:
    bad("播种门未读收口标记（退回空库即播即红）")
if "seed gate memos={} settled={}" not in main:
    bad("SEED gate 决策记行缺失")
if "seed gate stamped stock library" not in main:
    bad("存量盖戳记行缺失")
if "|| seed_stamp_stock" not in main:
    bad("存量盖戳未并入写回收敛（盖戳不落盘）")
probe = (root / "tests/probe_demo_backfill_import.mjs").read_text(encoding="utf-8")
for anchor in ("已收口空库零播种", "导入空备份零重播", "空库播种", "非空零播种"):
    if anchor not in probe:
        bad(f"探针例锚缺失: {anchor}")
if not fail:
    print("✓ §57 种子播种门：记录为零且标记缺失才播 + 存量盖戳落盘 + 决策记行 + 探针六例锚")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "§58 存储桥 RPC 可靠性锁（fix_b3_rpc_reliability，2026-12-03；节号沿革：生产分支 §47–§57 已占用（§57 为种子播种门）、本节顺延 §58，判据不变；行为侧杀 Worker 夹具见 tests/probe_bridge_kill.mjs）"
python3 - "$WEB" <<'PYEOF'
import sys, os, glob
web = sys.argv[1]
fail = False
def bad(msg):
    global fail
    print("✗ §58 " + msg)
    fail = True

srcs = {}
for p in glob.glob(os.path.join(web, "src", "*.rs")):
    srcs[os.path.basename(p)] = open(p, encoding="utf-8").read()
persist = srcs.get("persist.rs", "")
if not persist:
    bad("persist.rs 缺失")
    sys.exit(1)

# ① 读写分级超时单点在位且三档齐（init/读面/写面）。
if "fn rpc_timeout_ms" not in persist:
    bad("rpc_timeout_ms 超时分级单点缺失")
for tier in ('"init" => 30_000', '"load_all" | "memo_hashes" | "migration_status" => 20_000', "_ => 60_000"):
    if tier not in persist:
        bad("超时档缺失: %s" % tier)
if "rpc timeout cmd=" not in persist:
    bad("超时 Diag 记行缺失（非事件须可读出断点）")

# ② 错误事件双接线 + 统一拆除单点。
if "set_onerror" not in persist or "set_onmessageerror" not in persist:
    bad("worker onerror/onmessageerror 未双接线")
if persist.count("fn teardown_bridge") != 1:
    bad("teardown_bridge 拆除单点 != 1")
if "fn reject_all_pending" not in persist:
    bad("reject_all_pending 全量 reject 落点缺失")
if "bridge teardown:" not in persist:
    bad("桥拆除 Diag 记行缺失")

# ③ bridge() 存活检查：死桥不得直接递交。
if "if !b.dead.get()" not in persist:
    bad("bridge() 存活检查（dead 标记判读）缺失")

# ④ re-init 门：非 init 请求在 needs_init 时先补握手。
if "bridge re-init before" not in persist or "needs_init" not in persist:
    bad("re-init 门（needs_init）缺失")

# ⑤ reset_bridge 机制守恒：不得再现「裸 terminate」
# （旧形态 b.worker.terminate() 直调）；terminate 只许
# 出现在 teardown/死桥清理两处机制落点。
if "b.worker.terminate()" in persist:
    bad("reset_bridge 裸 terminate 残留（旧约定形态）")
if "reset_bridge with rpc in flight" not in persist:
    bad("reset_bridge 在途 contract violation 记行缺失")

if not fail:
    print("✓ §58 存储桥 RPC 可靠性：分级超时 + onerror/onmessageerror 双接线 + teardown 单点全量 reject + bridge() 存活检查 + re-init 门 + reset 机制守恒")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
# --- 59) 双写观察期计数面锁（impl_sqlite_dualwrite_counter_20261203；节号沿革：本线自带 §56 与生产 §56（P-04 风险提示）/§57（种子门）撞号，2026-12-03 Web 合流批顺延 §59，判据不变） ---
# 观察期出口判读落码的机制锁：① dualwatch 模块与落盘
# 键/出口常数（30 次全等 / 14 天）在位；② persist 对账
# 三结局各接一笔计数（Equal/Drift/Fail 各恰一处调用，
# 结果绑定由 dualwatch::record 纯函数 + 宿主单测守，
# 本节守接线不丢）；③ Worker migration_status 回报
# epoch 原值（计数落账的纪元来源）；④ 救援层快照直读
# 同键且出口式常数（30/14）与 Rust 侧镜像一致。
# 负对照：删任一结局的计数调用、改任一侧常数、worker
# 去 epoch 字段，本节恰红（实测账见同报告）。
echo "§59 双写观察期计数面锁（impl_sqlite_dualwrite_counter_20261203）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §59 " + msg)
dw_path = web / "src/dualwatch.rs"
if not dw_path.exists():
    bad("dualwatch.rs 缺失（观察期计数面未落码）")
    print("✗ §59 计数面缺失，后续检查跳过")
    sys.exit(1)
dw = dw_path.read_text(encoding="utf-8")
if 'WATCH_KEY: &str = "moment_dualwatch_v1"' not in dw:
    bad("落盘键 moment_dualwatch_v1 缺失/漂移")
if "EXIT_MIN_DAYS: i64 = 14" not in dw or "EXIT_MIN_EQUAL: u32 = 30" not in dw:
    bad("出口常数漂移（应 14 天 / 30 次全等）")
persist = (web / "src/persist.rs").read_text(encoding="utf-8")
for outcome in ("Equal", "Drift", "Fail"):
    if persist.count(f"ReconcileOutcome::{outcome}") != 1:
        bad(f"persist 对账{outcome}结局的计数接线不是恰一处")
if "mod dualwatch;" not in (web / "src/main.rs").read_text(encoding="utf-8"):
    bad("main.rs 未声明 mod dualwatch")
worker = (root / "rust/apps/storage-worker/src/lib.rs").read_text(encoding="utf-8")
if '"epoch": epoch' not in worker:
    bad("storage-worker migration_status 未回报 epoch 原值")
html = (web / "index.html").read_text(encoding="utf-8")
if "moment_dualwatch_v1" not in html or "DualWatch:" not in html:
    bad("救援层快照未直读计数面（键/DualWatch 行缺失）")
if "30 - (dw.equal" not in html or "dwDays >= 14" not in html:
    bad("救援层出口式常数与 Rust 侧不一致（30/14 镜像漂移）")
if not fail:
    print("✓ §59 观察期计数面：落盘键/出口常数 / 对账三结局各恰一笔 / worker epoch 回报 / 救援层直读镜像")
sys.exit(1 if fail else 0)
PYEOF

echo "== §60 B-7/B-1 保存链单篇化（单篇 RPC + 收缩安全闸 + 旧全量保存名零残留；节号沿革：本线自带 §47 与生产 §47（底部槽位让位锁）撞号，2026-12-03 Web 合流批顺延 §60，判据不变） =="
python3 - "$WEB" <<'PYEOF'
import sys, os, glob
web = sys.argv[1]
fail = False
def bad(msg):
    global fail
    print("✗ §60 " + msg)
    fail = True

def read_rel(base, p):
    return open(os.path.join(base, p), encoding="utf-8").read()

# 应用侧全 src（含 editor 子目录）合并读数。
all_src = ""
for p in glob.glob(os.path.join(web, "src", "**", "*.rs"), recursive=True):
    all_src += open(p, encoding="utf-8").read() + "\n"
persist = read_rel(web, "src/persist.rs")
idb = read_rel(web, "src/idb.rs")

# 单篇差量门面在位（persist/idb 双层）。
if "pub async fn save_memo_delta" not in persist:
    bad("persist::save_memo_delta 缺失")
if "pub struct MemoDelta" not in persist or "pub struct Envelope" not in persist:
    bad("persist MemoDelta/Envelope 缺失")
if "pub async fn save_memo_delta" not in idb:
    bad("idb::save_memo_delta 缺失")

# 旧全量保存链零残留：旧门面名/整库构造/IDB 增量旧路
# 在应用 src 计数必须为 0（save_backup_full 全量专用
# 不在此列）。
for token in ("save_backup_delta", "build_backup", "write_delta",
              "fn save_delta"):
    if token in all_src:
        bad("旧保存链残留: %s" % token)

# Worker 单篇 RPC 在位 + delete 显式透传（不再差集反推）。
worker = read_rel(web, "../storage-worker/src/lib.rs")
if "fn cmd_save_memo" not in worker or '"save_memo"' not in worker:
    bad("storage-worker save_memo RPC 缺失")
if "apply_memo_delta" not in worker:
    bad("storage-worker 未接 apply_memo_delta")

# 存储层：单篇事务 + 收缩安全闸在位。
storage = read_rel(web, "../../crates/storage/src/lib.rs")
if "pub fn apply_memo_delta" not in storage:
    bad("storage apply_memo_delta 缺失")
if "SyncShrinkRefused" not in storage or "SHRINK_GATE_ABS" not in storage:
    bad("storage 收缩安全闸缺失")

if not fail:
    print("✓ §60 保存链单篇化：save_memo RPC + apply_memo_delta + 收缩安全闸在位，旧全量保存名（save_backup_delta/build_backup/write_delta/save_delta）零残留")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

echo "§61 B-5/B-8 根治（fix_b5_b8，2026-12-03；节号沿革：本线在生产血统自带 §59 与合流批 §59（双写计数）撞号，2026-12-03 合流批并入时顺延 §61，判据不变；B-8 导入附件去克隆：save_all 全链按引用取 BTreeMap、克隆收集整段零残留；B-5 占用长等待出口：阈值后只读导出 IDB 镜像，只读打开在本批不接线——其后用户 2026-12-03 16:30 已裁可接，由只读打开线另行落码并改判本节 open_readonly 锚）"
python3 - "$WEB" <<'PYEOF'
import sys, os, glob
web = sys.argv[1]
fail = False
def bad(msg):
    global fail
    print("✗ §61 " + msg)
    fail = True

def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

srcs = {}
for p in glob.glob(os.path.join(web, "src", "*.rs")):
    srcs[os.path.basename(p)] = open(p, encoding="utf-8").read()
main = srcs.get("main.rs", "")
settings = srcs.get("settings.rs", "")
persist = srcs.get("persist.rs", "")
idb = srcs.get("idb.rs", "")

# B-8：克隆收集整段零残留（旧形态标识全 src 计数 0）。
for name, text in srcs.items():
    if "(k.clone(), v.clone())" in text:
        bad("B-8 附件克隆收集残留在 %s" % name)
# B-8：save_all 全链签名按引用取图（persist 门面 + sqlite
# 臂 + idb 两函数），旧切片签名零残留。
if persist.count("attachments: &std::collections::BTreeMap<String, Vec<u8>>") != 2:
    bad("persist save_all 双签名未按引用取图")
if idb.count("attachments: &std::collections::BTreeMap<String, Vec<u8>>") != 2:
    bad("idb save_all/replace_attachments 未按引用取图")
for name, text in srcs.items():
    if "attachments: &[(String, Vec<u8>)]" in text:
        bad("B-8 旧切片签名残留在 %s" % name)
if "persist::save_all(&memos_json, &manifest_json, &pkg.attachments)" not in settings:
    bad("settings 导入未按引用直传 pkg.attachments")

# B-5：只读镜像读面 + 导出单点 + 占用页出口接线齐备。
if "pub async fn load_mirror_state" not in idb:
    bad("idb::load_mirror_state 缺失")
if "pub async fn export_idb_mirror" not in settings \
   or "load_mirror_state" not in settings:
    bad("settings::export_idb_mirror 缺失或未走只读读面")
for anchor in ("OCCUPIED_EXPORT_DELAY_MS: u32 = 120_000",
               "occupied_long_wait",
               "crate::settings::export_idb_mirror()",
               "storage.occupied_export",
               "storage.occupied_export_empty"):
    if anchor not in main:
        bad("main 占用出口接线缺失: %s" % anchor)
# B-5：空镜像与失败分开（Ok(None) 专属态 + 专属 Diag
# 行），不得以失败形态冒充空镜像。
if "mirror empty: no library in idb mirror yet" not in settings:
    bad("settings 空镜像专属 Diag 行缺失")
if "Ok(None) => mirror_export_state.set(4)" not in main:
    bad("main 空镜像专属态 4 缺失")
# B-5×开屏：占用即启动终局——状态监听器在 occ 时补置
# boot_ready，否则开屏退出门永不开、占用页被开屏层永
# 久覆盖（探针实证）。锚锁接线注释 + 置位形态。
if "占用即启动终局（B-5 线实证）" not in main:
    bad("main 占用→boot_ready 接线缺失（开屏将永久覆盖占用页）")
# B-5：只读打开不得接进 Web UI（定案张力留账面）：占用
# 块内不得出现 open_readonly 消费（全 src 亦零命中——存
# 储层 API 在 crates/storage，不在本扫描面）。
for name, text in srcs.items():
    if "open_readonly" in text:
        bad("open_readonly 被接进 Web UI: %s" % name)
panels = read("styles/panels.css")
if ".storage-mirror-export-btn" not in panels:
    bad("panels.css 镜像出口钮类缺失")

if not fail:
    print("✓ §61 B-5/B-8：save_all 按引用全链 + 克隆零残留 + 镜像只读读面/导出单点 + 占用阈值出口接线 + open_readonly 零接线")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "§62 B-5 续项：占用态只读打开（用户 2026-12-03 裁定接线；§61 的 open_readonly 零接线锚守的是 storage 层只读开库 API、本项走 IDB 镜像数据面 + 门面零写，两面不相干、锚不互斥；节号沿革：本线在旧血统自带 §60，与生产 §60（B-7/B-1 保存链单篇化）撞号，2026-12-03 Web 合流批二轮改判 §62，判据不变；闸计数合流改判 9→10（B-7 sqlite::save_memo_delta 纵深闸并入），见节内计数注）"
python3 - "$WEB" <<'PYEOF'
import sys, os, glob, json
web = sys.argv[1]
fail = False
def bad(msg):
    global fail
    print("✗ §62 " + msg)
    fail = True

def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

srcs = {}
for p in glob.glob(os.path.join(web, "src", "*.rs")):
    srcs[os.path.basename(p)] = open(p, encoding="utf-8").read()
main = srcs.get("main.rs", "")
persist = srcs.get("persist.rs", "")

# 请求→等待消费→进入，三点接线齐备（请求只置标记、等
# 待循环 250ms 节拍内消费、落点以镜像只读组装进入）。
for anchor in ("pub fn request_readonly_open()",
               "readonly_open requested while occupied",
               "return WaitOutcome::ReadonlyOpen;",
               "WaitOutcome::ReadonlyOpen => return readonly_open_state().await",
               "async fn readonly_open_state()",
               "enter_readonly source=occupied memos=",
               "enter_readonly source=occupied mirror=empty"):
    if anchor not in persist:
        bad("persist 只读打开接线缺失: %s" % anchor)
# 数据面必须是镜像只读组装（load_mirror_state），不得
# 在只读落点出现 load_state 组装（会触发拆条迁移/信封
# 缓存写）——落点函数体内锚。
seg = persist.split("async fn readonly_open_state()")[-1].split("fn spawn_takeover_watcher()")[0]
if "crate::idb::load_mirror_state().await" not in seg:
    bad("readonly_open_state 未走镜像只读组装")
if "crate::idb::load_state()" in seg:
    bad("readonly_open_state 误用 load_state（带写副作用）")
# 来源标记先行于置只读（同拍 notify 携带 occupied 支
# 别）：落点内 READONLY_OPEN 置位须在 set_readonly 前。
if not (0 <= seg.find("READONLY_OPEN.store(true") < seg.find("set_readonly(true)")):
    bad("readonly_open_state 来源标记未先行于 set_readonly")
# 门面单点写门：persist 全文件 writes_blocked 闸共 10 处
# （门面六写面 memo_delta（B-7 继任旧 delta 门面）/full/
# save_all/save_manifest/put/delete_attachments +
# sqlite 臂四处纵深 save_with_mirror/save_memo_delta/
# save_all/save_manifest），缺一即有写路径绕过门面。
# 计数沿革：本线旧血统锁 9（门面六 + sqlite 三），
# 合流时 B-7 的 sqlite::save_memo_delta 纵深闸并入
# → 改判 10 入册（2026-12-03 合流批二轮），写面覆
# 盖口径不变。
# 路径绕过门面。
if persist.count("if writes_blocked()") != 10:
    bad("persist writes_blocked 闸计数 != 10（实数 %d）" % persist.count("if writes_blocked()"))
# 拒写记行改判名 write_blocked 且带来源（探针/审计面）。
if "write_blocked: readonly=" not in persist or "source={source}" not in persist:
    bad("persist write_blocked 记行缺失或无来源")
# 接管看守：探 init 成功 → 记行 + 置接管可用。
for anchor in ("fn spawn_takeover_watcher()",
               "readonly takeover available: holder released, probe init ready",
               "set_takeover_ready(true)"):
    if anchor not in persist:
        bad("persist 接管看守缺失: %s" % anchor)
# 空镜像诚实空库数据面（收口标记置真防播种冒充）。
if "fn empty_library_json()" not in persist \
   or "seed_demo_backfilled: true" not in persist \
   or "empty_library_json_is_settled_and_empty" not in persist:
    bad("persist 空镜像空库数据面/断言缺失")
# 呈现接线：占用页第二出口 + 来源分流横幅 + 重开钮。
for anchor in ("persist::request_readonly_open()",
               "storage.occupied_readonly_open",
               "storage.occupied_readonly_opening",
               "storage.readonly_open_banner",
               "storage.readonly_reload",
               "storage-readonly-open-btn",
               "storage_readonly_source"):
    if anchor not in main:
        bad("main 只读打开呈现接线缺失: %s" % anchor)
panels = read("styles/panels.css")
for cls in (".storage-readonly-open-btn", ".storage-readonly-reload-btn"):
    if cls not in panels:
        bad("panels.css 只读打开类缺失: %s" % cls)
# 五语新键齐平（四键 × 五包）。
keys = ("storage.occupied_readonly_open", "storage.occupied_readonly_opening",
        "storage.readonly_open_banner", "storage.readonly_reload")
for loc in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"):
    pack = json.load(open(os.path.join(web, "lang", loc + ".json"), encoding="utf-8"))
    for k in keys:
        if k not in pack or not str(pack[k]).strip():
            bad("语言包 %s 缺键 %s" % (loc, k))

if not fail:
    print("✓ §62 B-5 只读打开：请求→等待消费→镜像进入 + 门面 10 闸单点写门 + write_blocked 记行 + 接管看守 + 空镜像诚实空库 + 呈现/五语齐平")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 63) 横幅圆角与卡面同令牌锁（fix_ephemeral_banner_radius，2026-12-03） ---
# 真机实报（2026-12-03 20:08 截图）：首页「无痕/临时会
# 话」横幅圆角与上下备忘卡明显不同心。定因：横幅
# .storage-readonly-banner（只读降级/只读打开/会话
# ephemeral/session 四支共用一 class）border-radius 写
# 裸值 28px，未走令牌；卡面 .list-item 走
# var(--radius-32)。名义差 4px，几何差被条高放大：卡
# 高 ≈61pt、32 ≈ 半高成胶囊；横幅两行高 ≈63pt、28 <
# 半高留直边段，呈圆角矩形混在胶囊卡之间（截图像素拟
# 合：横幅弧 R≈80px/26.7pt 纯圆拟合、卡弧 ≈32pt 胶
# 囊）。槽内其余三者（toast/更新条/救援条）单行高
# ≈48-50px、28 即胶囊等价值且外壳层自包含裸值是其设
# 计，不在本节面。本节锁三件：(i) 横幅 border-radius
# == var(--radius-32) 且规则内无裸 px 圆角；(ii) 卡面
# .list-item 同令牌（同源锁，非各写一份数值）；(iii)
# 令牌本体 --radius-32 == 32px 在位。行为侧
# probe_banner_radius.mjs（computed + 像素弧拟合 + 旧
# 值负对照）。
echo "§63 横幅圆角与卡面同令牌锁（fix_ephemeral_banner_radius，2026-12-03）"
python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §63 " + msg)
def strip_css(t):
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)
def norm(v):
    return re.sub(r"\s+", "", v).lower()
panels = strip_css((web / "styles/panels.css").read_text(encoding="utf-8"))
base = strip_css((web / "styles/base.css").read_text(encoding="utf-8"))
tokens = strip_css((web / "styles/tokens.css").read_text(encoding="utf-8"))
m = re.search(r"\.storage-readonly-banner\s*\{([^}]*)\}", panels)
if not m:
    bad("panels.css 未找到 .storage-readonly-banner 规则")
else:
    rule = norm(m.group(1))
    if "border-radius:var(--radius-32)" not in rule:
        bad("横幅 border-radius 应走卡面同令牌 var(--radius-32)")
    if re.search(r"border-radius:\d", rule):
        bad("横幅规则内不得有裸 px 圆角")
li = re.search(r"\.list-item\{[^}]*border-radius:var\(--radius-32\)", norm(base))
if not li:
    bad("base.css .list-item 应以 var(--radius-32) 为卡面圆角（与横幅同源）")
if not re.search(r"--radius-32:32px", norm(tokens)):
    bad("tokens.css 缺 --radius-32: 32px 令牌本体")
if not fail:
    print("✓ §63 横幅圆角：.storage-readonly-banner 与 .list-item 同走 var(--radius-32) 令牌、横幅无裸值、令牌本体 32px 在位")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 64) 长按手感调优锁（tune_longpress_feel_20261203；节号沿革：§63 已由
# fix_ephemeral_banner_radius 线在其血统占用，本线取 §64，合流时两节并存、
# 判据不变） ---
# 机制锁（判据见 docs/reports/tune_longpress_feel_20261203.md）：
# ① --press-p 单点注册（@property）+ mn-press-charge 充能帧单点定义；
# ② 列表行 .pressing 充能 450ms 与 arm_longpress 规格同值、深度式走 --press-p；
# ③ 列表触发震动渐进增强（vibrate 有能力才震）+ haptic 能力记行 + 取消两记行；
# ④ 编辑器 .mn-pressing 呈现 + 桥武装挂载/收口 + 决策回传四行（arm 两路/
#    cancel move/cancel sys）经 drag op；
# ⑤ 探针在位且登记 run_all。
echo "§64 长按手感调优（tune_longpress_feel_20261203）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys, os
web, root = sys.argv[1], sys.argv[2]
fail = False
def bad(msg):
    global fail
    print("✗ §64 " + msg)
    fail = True
def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

tokens = read("styles/tokens.css")
base = read("styles/base.css")
editor_css = read("styles/editor.css")
list_rs = read("src/list.rs")
editor_js = read("src/editor/js/editor.js")

if "@property --press-p" not in tokens or "syntax: '<number>'" not in tokens:
    bad("tokens.css --press-p 注册缺失")
if base.count("@keyframes mn-press-charge") != 1:
    bad("base.css mn-press-charge 定义数 != 1（实数 %d）" % base.count("@keyframes mn-press-charge"))
if "animation: mn-press-charge 450ms linear forwards" not in base:
    bad("base.css 行 .pressing 充能时长 != 450ms")
if "var(--press-p, 0)" not in base or "brightness(calc(1 - 0.07 - 0.05" not in base:
    bad("base.css 行 .pressing 深度式未走 --press-p")
if "sleep_ms(450)" not in list_rs:
    bad("list.rs arm_longpress 规格 != 450ms（与 CSS 充能时长脱节）")
for anchor in ("navigator.vibrate(10)",
               "row longpress haptic {}",
               "row longpress cancel scroll",
               "row longpress cancel swipe"):
    if anchor not in list_rs:
        bad("list.rs 长按反馈/决策锚缺失: %s" % anchor)
if list_rs.count("row longpress cancel scroll") != 2 or list_rs.count("row longpress cancel swipe") != 2:
    bad("list.rs 取消记行未覆盖两卡（scroll=%d swipe=%d）"
        % (list_rs.count("row longpress cancel scroll"), list_rs.count("row longpress cancel swipe")))
if ".mn-pressing" not in editor_css or "var(--mn-press-dur, 480ms)" not in editor_css \
   or "brightness(calc(1 - 0.03 - 0.05" not in editor_css:
    bad("editor.css .mn-pressing 呈现缺失")
for anchor in ("function armPressVisual(unit, ms)",
               "armPressVisual(u, 480)",
               "armPressVisual(u, 280)",
               "pressNote('press arm touch'",
               "pressNote('press arm mouse'",
               "pressNote('press cancel move'",
               "pressNote('press cancel sys'",
               "classList.remove('mn-pressing')"):
    if anchor not in editor_js:
        bad("editor.js 按压机锚缺失: %s" % anchor)
probe = os.path.join(root, "tests", "probe_longpress_feel.mjs")
if not os.path.exists(probe):
    bad("tests/probe_longpress_feel.mjs 缺失")
else:
    ptext = open(probe, encoding="utf-8").read()
    for anchor in ("dispatchTouchEvent", "moment_diag_v1", "LONGPRESS-FEEL ALL PASS"):
        if anchor not in ptext:
            bad("探针锚缺失: %s" % anchor)
    runall = open(os.path.join(root, "tests", "run_all_tests.sh"), encoding="utf-8").read()
    if "probe_longpress_feel" not in runall:
        bad("run_all_tests.sh 未登记 probe_longpress_feel")
if not fail:
    print("✓ §64 长按手感：--press-p 单点注册+充能帧 / 行 450ms 同值+震动渐进增强+取消记行两卡 / 编辑器武装呈现+决策回传四行 / 探针登记")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 65) 折叠计数缩写格式化锁（fix_expand_count_format_20261203；节号沿革：
# §63/§64 已由横幅圆角/长按线在合流血统占用，本线取 §65，判据不变） ---
# 机制锁（判据见 docs/reports/fix_expand_count_format_20261203.md）：
# ① countfmt.rs 单点（compact_for 纯函数 + compact 门面走 i18n::current）；
# ② main.rs 注册 mod countfmt 且 list.expand_n 消费点改走 compact、旧
#    total.to_string() 裸串零残留于该键；
# ③ 边界集单测表在位（五语逐值锚 + 负对照扫掠函数）——实跑归 cargo test
#    （本线定向已跑、合流批全量复跑）；原生同规在 ExpandCountCore /
#    verify_ios [222] CF222。
echo "§65 折叠计数缩写格式化（fix_expand_count_format_20261203）"
python3 - "$WEB" <<'PYEOF'
import sys, os
web = sys.argv[1]
fail = False
def bad(msg):
    global fail
    print("✗ §65 " + msg)
    fail = True
def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

cf_path = os.path.join(web, "src/countfmt.rs")
if not os.path.exists(cf_path):
    bad("src/countfmt.rs 缺失")
    cf = ""
else:
    cf = read("src/countfmt.rs")
main = read("src/main.rs")

if "pub fn compact_for" not in cf or "pub fn compact(" not in cf:
    bad("countfmt.rs 单点函数缺失（compact_for/compact）")
if "i18n::current()" not in cf:
    bad("countfmt.rs 门面未走 i18n::current()")
if "mod countfmt;" not in main:
    bad("main.rs 未注册 mod countfmt")
if 'countfmt::compact(total as u64)' not in main:
    bad("main.rs list.expand_n 消费点未改走 countfmt::compact")
if '("n", &total.to_string())' in main:
    bad("main.rs expand_n 旧裸串 total.to_string() 残留")
for anchor in ('"12.3万"', '"123.5k"', '"1.0M"', "999950",
               "negative_shape_sweep"):
    if anchor not in cf:
        bad("countfmt.rs 边界集单测锚缺失: %s" % anchor)
# 单点守恒：compact_for 定义全仓恰一（src 全域）。
hits = []
for root, _dirs, files in os.walk(os.path.join(web, "src")):
    for fn in files:
        if fn.endswith(".rs"):
            p = os.path.join(root, fn)
            if "fn compact_for" in open(p, encoding="utf-8").read():
                hits.append(os.path.relpath(p, web))
if hits != ["src/countfmt.rs"]:
    bad("compact_for 定义点漂移: %s" % hits)
if not fail:
    print("✓ §65 折叠计数：countfmt.rs 单点（compact_for+门面）/ main.rs 注册+消费改走+旧裸串零残留 / 边界集单测表在位 / 定义全仓恰一")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
# --- 66) 列表卡面文本选择三件套锁（fix_multiselect_text_selection_
# conflict，2026-12-04；节号沿革：§65 已由展开计数 Web 面线在其血统
# 占用，本线取 §66，合流时两节并存、判据不变） ---
# 机制锁（判据见 docs/reports/fix_multiselect_text_selection_
# conflict_20261204.md）：WebKit 选区机理只认 -webkit-user-select
# （与标准属性分开计算），iOS 长按选区另受 -webkit-touch-callout
# 管辖——首页时间流卡面（非编辑表面）两卡规则必须三件齐备；编辑
# 表面不在作用域（.editor-body 本体不得被禁选，全局通配禁选零在
# 位）；探针在位且登记 run_all。
echo "§66 列表卡面文本选择三件套（fix_multiselect_text_selection_conflict）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys, os, re
web, root = sys.argv[1], sys.argv[2]
fail = False
def bad(msg):
    global fail
    print("✗ §66 " + msg)
    fail = True
def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

base = read("styles/base.css")
editor_css = read("styles/editor.css")
# 先剥注释再解析：判据只认声明本体，注释里的属性名不许蒙混过关；
# 选择器捕获也不被规则前注释污染。
base = re.sub(r"/\*.*?\*/", " ", base, flags=re.S)
editor_css = re.sub(r"/\*.*?\*/", " ", editor_css, flags=re.S)
trio = ("user-select: none", "-webkit-user-select: none", "-webkit-touch-callout: none")

def blocks(css):
    return re.findall(r"([^{}]+)\{([^{}]*)\}", css)

# ① .list-item 主规则（以 position/padding 锚定位）三件齐备
li = [b for (s, b) in blocks(base) if s.strip() == ".list-item" and "padding: 14px 16px" in b]
if len(li) != 1:
    bad(".list-item 主规则定位失败（命中 %d）" % len(li))
else:
    for t in trio:
        if t not in li[0]:
            bad(".list-item 主规则缺 %s" % t)
# ② .img-card 主规则（以 margin-bottom 锚定位）三件齐备
ic = [b for (s, b) in blocks(base) if s.strip() == ".img-card" and "margin-bottom: 6px" in b]
if len(ic) != 1:
    bad(".img-card 主规则定位失败（命中 %d）" % len(ic))
else:
    for t in trio:
        if t not in ic[0]:
            bad(".img-card 主规则缺 %s" % t)
# ③ 作用域负对照：.editor-body 本体规则不得带禁选；全局通配不得带禁选
eb = [b for (s, b) in blocks(editor_css) if s.strip() == ".editor-body"]
for b in eb:
    if "user-select: none" in b or "-webkit-user-select: none" in b:
        bad(".editor-body 本体规则被禁选（编辑面误入作用域）")
for css_name, css in (("base.css", base), ("editor.css", editor_css)):
    for (s, b) in blocks(css):
        if s.strip() == "*" and "user-select" in b:
            bad("%s 全局通配 * 带 user-select（作用域外溢）" % css_name)
# ④ 探针在位且登记 run_all
probe = os.path.join(root, "tests", "probe_multiselect_selection.mjs")
if not os.path.exists(probe):
    bad("tests/probe_multiselect_selection.mjs 缺失")
else:
    ptext = open(probe, encoding="utf-8").read()
    for anchor in ("webkitUserSelect", "dispatchTouchEvent", "MULTISELECT-SELECTION ALL PASS"):
        if anchor not in ptext:
            bad("探针锚缺失: %s" % anchor)
    runall = open(os.path.join(root, "tests", "run_all_tests.sh"), encoding="utf-8").read()
    if "probe_multiselect_selection" not in runall:
        bad("run_all_tests.sh 未登记 probe_multiselect_selection")
if not fail:
    print("✓ §66 卡面三件套：.list-item/.img-card 三件齐备（标准+prefixed+callout） / 编辑面不在作用域 / 探针登记")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
# --- 67) 卡面截断口径对齐锁（align_card_face_text_image，2026-12-04；节号
# 沿革：§65 已由展开计数 Web 面线、§66 已由多选选区冲突线在同批候选占用，
# 本线取 §67，合流时三节并存、判据不变） ---
# 判据（docs/reports/align_card_face_text_image_20261204.md）：
# ① 文本卡标题 .item-title-text max-width == 100%（与图片卡同以标题区全宽
#    为上限），60% 旧值零残留；
# ② 图片卡标题 .img-card-title-text 走 flex: 1 1 0%（.t 行与文本卡同分布
#    对半，标签区不被长标题压塌）；
# ③ 胶囊单枚上限单点：窄屏 .item-tag 与宽屏 .container .item-tag 同式
#    calc(50% - 2px)，图片卡宽屏规则不再自带 max-width（同值收敛、非两份）；
# ④ 行为探针在位且登记 run_all。
echo "§67 卡面截断口径对齐（align_card_face_text_image_20261204）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, re, sys, os
web = pathlib.Path(sys.argv[1]); root = sys.argv[2]
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §67 " + msg)
def strip_css(t):
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)
def norm(v):
    return re.sub(r"\s+", "", v).lower()
base = strip_css((web / "styles/base.css").read_text(encoding="utf-8"))
nbase = norm(base)
# ① 标题口径
m = re.search(r"\.item-title-text\{([^}]*)\}", nbase)
if not m:
    bad("base.css 未找到窄屏 .item-title-text 规则")
elif "max-width:100%" not in m.group(1):
    bad("窄屏 .item-title-text max-width 应为 100%（实得 %s）" % m.group(1)[:80])
if "max-width:60%" in nbase:
    bad("base.css 仍有 max-width:60% 残留（标题旧口径未清）")
# ② 图片卡标题 flex 对半
m2 = re.search(r"\.img-card-title-text\{([^}]*)\}", nbase)
if not m2:
    bad("base.css 未找到窄屏 .img-card-title-text 规则")
elif "flex:110%" not in m2.group(1):
    bad("窄屏 .img-card-title-text 应走 flex: 1 1 0%（实得 %s）" % m2.group(1)[:80])
# ③ 胶囊单点
m3 = re.search(r"\.item-tag\{([^}]*)\}", nbase)
if not m3:
    bad("base.css 未找到窄屏 .item-tag 规则（胶囊上限单点缺失）")
elif "max-width:calc(50%-2px)" not in m3.group(1):
    bad("窄屏 .item-tag max-width 应为 calc(50% - 2px)")
m4 = re.search(r"\.container\.item-tag\{([^}]*)\}", nbase)
if not m4:
    bad("base.css 未找到宽屏 .container .item-tag 规则")
elif "max-width:calc(50%-2px)" not in m4.group(1):
    bad("宽屏 .container .item-tag max-width 应为 calc(50% - 2px)（与图片卡同值单点）")
m5 = re.search(r"\.container\.img-card\.item-tag\{([^}]*)\}", nbase)
if not m5:
    bad("base.css 未找到宽屏 .container .img-card .item-tag 规则")
elif "max-width" in m5.group(1):
    bad("宽屏图片卡 .item-tag 不得再自带 max-width（应收敛至 .container .item-tag 单点）")
# ④ 探针登记
probe = os.path.join(root, "tests", "probe_card_face_align.mjs")
if not os.path.exists(probe):
    bad("tests/probe_card_face_align.mjs 缺失")
else:
    runall = open(os.path.join(root, "tests", "run_all_tests.sh"), encoding="utf-8").read()
    if "probe_card_face_align" not in runall:
        bad("run_all_tests.sh 未登记 probe_card_face_align")
if not fail:
    print("✓ §67 卡面对齐：标题 100% 同口径（60% 零残留）/ 图片卡标题 flex 对半 / 胶囊上限 calc(50% - 2px) 双宽单点 / 探针登记")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "§68 斜杠标签恢复（restore_hashtag_20261204，用户 2026-12-04 裁定：原版 2026-11-17 v2.2.7 删除的 7 项斜杠命令只恢复 hashtag 一项，其余 6 项不动；原版 inline_hashtag ['#','']——产出纯文本 #标签，与列表标签扫描 scan_tags 派生胶囊同口径、不造第二格式；落位 = highlight 之后、codeBlock 之前（原版邻位）；计数基线 22 → 23；§65/§66/§67 为并行线占用（本线原顺延 §67）、合流批四重排为 §68）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys, os, json, re
web, root = sys.argv[1], sys.argv[2]
fail = False
def bad(msg):
    global fail
    print("✗ §68 " + msg)
    fail = True
def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

render = read("src/editor/render.rs")
# C1 规格单源改判（2026-12-07）：规格表本体迁 core
# slash_spec.rs SLASH_SPECS，render.rs 只消费 + 图标
# 映射；本锁改读 core 表（计数/条目/落位判据不变，
# 血统：23 → 24 formula → 25 mathBlock，见 core 测
# slash_spec_table_shape 同守）。
if "pub(super) const SLASH_CMDS: &[SlashCmd] = moment_core::SLASH_SPECS;" not in render:
    bad("render.rs 未消费 core SLASH_SPECS 单源")
if "pub(super) fn slash_icon" not in render or '"mathBlock" => "formula"' not in render:
    bad("render.rs slash_icon 图标映射缺失（hashtag 同名直通、例外项须在位）")
spec = open(os.path.join(root, "rust/crates/core/src/slash_spec.rs"), encoding="utf-8").read()
m = re.search(r"pub const SLASH_SPECS: &\[SlashSpec\] = &\[(.*?)\n\];", spec, re.S)
if not m:
    bad("core SLASH_SPECS 表未找到")
else:
    body = m.group(1)
    if body.count("SlashSpec {") != 25:
        bad("SLASH_SPECS 项数 != 25（实数 %d）" % body.count("SlashSpec {"))
    entry = 'act: "hashtag", oid: "hashtag", ty: "inline_hashtag", title_key: "slash.hashtag", sub_key: "slash.hashtag_sub", shortcut: "#", group: 0, kw: "tag hashtag 标签 #", py: "bq"'
    if entry not in body:
        bad("SLASH_SPECS hashtag 条目缺失或字段漂移")
    elif not (body.index('act: "highlight"') < body.index('act: "hashtag"') < body.index('act: "codeBlock"')):
        bad("hashtag 落位不在 highlight 与 codeBlock 之间")
icons = read("src/icons.rs")
if '"hashtag" => "M4 9h16|M4 15h16|M10 3l-2 18|M16 3l-2 18"' not in icons:
    bad("icons.rs hashtag 路径缺失")
slash_rs = read("src/editor/hooks/slash.rs")
if '"strikethrough", "hashtag"]' not in slash_rs:
    bad("INLINE_ACTS 未收编 hashtag")
editor_js = read("src/editor/js/editor.js")
if "act === 'hashtag'" not in editor_js or "createTextNode('#')" not in editor_js:
    bad("editor.js applyInline hashtag 字面前缀分支缺失")
# Enter 键分发口（editor.js keydown 面板分支）读的是 JS 侧
# INLINE_ACTS 常量表——与 hooks/slash.rs 的 Rust 侧表是两个
# 分发面，hashtag 必须双面收编（合流批四线上复验实证：
# 漏 JS 表时 Enter 落 slashApply 块路径、令牌剥后无 #）。
mjs = re.search(r"const INLINE_ACTS = \[([^\]]*)\]", editor_js)
if not mjs or "'hashtag'" not in mjs.group(1):
    bad("editor.js JS 侧 INLINE_ACTS 未收编 hashtag（Enter 分发面）")
for code in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"):
    d = json.load(open(os.path.join(web, "lang", code + ".json"), encoding="utf-8"))
    for k in ("slash.hashtag", "slash.hashtag_sub"):
        if not d.get(k):
            bad("lang/%s 缺键 %s" % (code, k))
list_rs = read("src/list.rs")
if "hashtag_value_search_mapping_web" not in list_rs:
    bad("list.rs 标签搜索映射单测缺失")
if not fail:
    print("✓ §68 斜杠标签恢复：core SLASH_SPECS 25 项（C1 单源，render 消费 + 图标映射）（23 + formula + mathBlock，90d3294c 块级公式） + hashtag 条目/落位 / 图标单源 / INLINE_ACTS 分发 / editor.js 字面前缀分支 / 五语键 / 搜索映射单测")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
# --- 69) 多选选中高亮形状同心锁（fix_square_highlight_corners_20261204；
# 节号沿革：§65 已由展开计数 Web 面线、§66 已由多选选区冲突线在其血统
# 预占、§67/§68 已由卡面对齐/标签恢复两线在合流批四占用，本线原取 §67、
# 合流批四重排为 §69，判据不变；原生同案 [223] SH223） ---
# 机制锁（判据见 docs/reports/fix_square_highlight_corners_20261204.md）：
# ① 选中标记只走卡本体 inset box-shadow 内描边（选择子覆盖
#    .img-card/.list-item 两形态），描边随卡 border-radius 成形；
# ② 凡 .multi-selected 呈现规则内不得有 background（垫层回潮口）；
# ③ 几何探针 probe_selected_highlight 在位且登记 run_all（逐角像素采样
#    + 缺陷克隆负对照）。
echo "§69 多选选中高亮形状同心锁（fix_square_highlight_corners_20261204）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, re, sys
web, root = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §69 " + msg)
def strip_css(t):
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)
def norm(v):
    return re.sub(r"\s+", "", v).lower()
base = strip_css((web / "styles/base.css").read_text(encoding="utf-8"))
rules = re.findall(r"([^{}]*\.multi-selected[^{}]*)\{([^}]*)\}", base)
sel_rules = [(s, b) for s, b in rules if "box-shadow" in b or "background" in b]
if not sel_rules:
    bad(".multi-selected 呈现规则缺失（卡本体描边规则）")
for sel, body in sel_rules:
    nb = norm(body)
    if "background" in nb:
        bad(f"选中规则不得带 background（卡外垫层回潮口）：{sel.strip()[:60]}")
    if "box-shadow" in nb and "box-shadow:inset" not in nb:
        bad(f"选中描边必须为 inset 内描边：{sel.strip()[:60]}")
inset_sels = " ".join(s for s, b in sel_rules
                      if "box-shadow:inset" in norm(b)
                      and "var(--color-accent)" in norm(b))
if ".img-card" not in inset_sels or ".list-item" not in inset_sels:
    bad("inset+accent 描边选择子应覆盖卡本体两形态（.img-card 与 .list-item）")
probe = root / "tests/probe_selected_highlight.mjs"
if not probe.exists():
    bad("tests/probe_selected_highlight.mjs 缺失")
run_all = (root / "tests/run_all_tests.sh").read_text(encoding="utf-8")
if "probe_selected_highlight" not in run_all:
    bad("run_all_tests.sh 未登记 probe_selected_highlight")
if not fail:
    print("✓ §69 选中高亮：卡本体 inset 描边两形态、无 background 垫层口、探针在位且登记")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
# --- 70) 卡面胶囊去 # 前缀（impl_card_tag_no_hash_20261204，用户
# 2026-12-04 评估后裁定：卡面没必要显示 #；节号沿革：§65–§69 已由
# 合流批四各线占用，本线取 §70；原生同规 [227] TH227） ---
# 机制锁（判据见 docs/reports/impl_card_tag_no_hash_20261204.md）：
# ① 呈现剥 # 收敛单点 tag_label（定义恰一、TagList 渲染恰一消费，
#    旧裸 "{tag}" 渲染清零）；② 扫描值本体不变（scan_tags 仍产带 #
#    值、口径注在位——编辑字面/搜索映射的依据面不动）；③ 单测在位
#    （card_tag_label_no_hash：剥 #/截断对象/孤立 # 负对照/搜索复证；
#    hashtag_value_search_mapping_web：搜索双形态，与 §68 同守）。
echo "§70 卡面胶囊去 # 前缀（impl_card_tag_no_hash_20261204）"
python3 - "$WEB" <<'PYEOF'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §70 " + msg)
src = (web / "src/list.rs").read_text(encoding="utf-8")
if src.count("fn tag_label(") != 1:
    bad("tag_label 呈现单点定义应恰一")
if src.count("tag_label(tag)") != 1:
    bad("tag_label 渲染消费应恰一（TagList 单点）")
seg = src.split("fn TagList")[1].split("\nfn ")[0] \
    if "fn TagList" in src else ""
if "{tag_label(tag)}" not in seg:
    bad("TagList 未按 tag_label 呈现（剥 # 未接线）")
if '"{tag}"' in seg:
    bad("TagList 仍有裸 \"{tag}\" 渲染（# 前缀回潮口）")
if "扫描文本中的 #标签（含 # 前缀）" not in src:
    bad("scan_tags 值本体口径注缺失（扫描值应仍带 #）")
for t in ("fn card_tag_label_no_hash",
          "fn hashtag_value_search_mapping_web"):
    if t not in src:
        bad(f"单测缺失：{t}")
if not fail:
    print("✓ §70 胶囊去 #：tag_label 单点定义/消费 / TagList 剥 # 呈现 / 扫描值本体带 # 不变 / 单测在位")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- §71 首页个人头像（impl_home_avatar_20261204：编辑级 >
# 账号级(google_avatar) > 恐龙三级派生单点 + 长按编辑门禁；
# 节号沿革：本线原取 §70，批五合流与去 # 线同占 §70、本节
# 重排 §71，判据不变） ---
# 机制锁：① list::home_avatar_source 纯派生三级 + 空串缺席
# 三测在位；② AvatarContent 只消费派生（src_gen 代际订阅
# 重派生）；③ 写入/清除只经 set_local_storage_item 单点且
# 键名 profile_avatar 唯一；④ 页眉长按 480ms 编辑态 +
# file-profile-avatar 选图面 + Diag 三记行（enter/set/
# reset）。
echo "§71 首页个人头像（impl_home_avatar_20261204）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys, os
web, root = sys.argv[1], sys.argv[2]
fail = False
def bad(msg):
    global fail
    print("✗ §71 " + msg)
    fail = True
def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

list_rs = read("src/list.rs")
main_rs = read("src/main.rs")
base = read("styles/base.css")

if "pub(crate) fn home_avatar_source(" not in list_rs:
    bad("list.rs home_avatar_source 派生单点缺失")
for variant in ("HomeAvatarSource::Edited", "HomeAvatarSource::Account",
                "HomeAvatarSource::Dino"):
    if variant not in list_rs:
        bad("list.rs 三级来源变体缺失: %s" % variant)
for t in ("fn edited_beats_account", "fn account_then_dino_fallback",
          "fn empty_string_is_absent"):
    if t not in list_rs:
        bad("list.rs 派生测试缺失: %s" % t)
if 'local_storage_item("profile_avatar")' not in list_rs \
        or 'local_storage_item("google_avatar")' not in list_rs:
    bad("list.rs 头像两键读单点缺失")
if "pub(crate) fn set_local_storage_item(" not in list_rs:
    bad("list.rs set_local_storage_item 写单点缺失")
if main_rs.count('set_local_storage_item("profile_avatar"') != 2:
    bad("main.rs profile_avatar 写入/清除应恰 2 处（set/reset）")
for anchor in ("home-avatar-wrap", "file-profile-avatar",
               "profile_press_gen", "avatar_gen: profile_avatar_gen"):
    if anchor not in main_rs:
        bad("main.rs 页眉头像锚缺失: %s" % anchor)
for line in ('"avatar edit enter (web)"', '"avatar edited set (web)"',
             '"avatar edited reset (web)"'):
    if line not in main_rs:
        bad("main.rs Diag 记行缺失: %s" % line)
if ".home-avatar-wrap.editing" not in base or ".home-avatar-menu" not in base:
    bad("base.css 头像编辑态/选择面样式缺失")
if not fail:
    print("✓ §71 首页个人头像：三级派生单点+三测 / 写单点恰两处 / 长按编辑+选图面+Diag 三记行")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- §74 编辑页整页高收敛（fix_web_editor_scroll_bg_seam，
# 2026-12-04 用户真机实报：编辑页上滚背景被分割、接缝在
# 页面下部横幅附近；同横幅诸页无恙唯编辑页。节号沿革：
# §72/§73 已由批六手势头像条/Web 打印内缩两线占用，本线
# 取 §74；2026-12-05 fix_web_bg_root_single 续锁背景单源
# 形态于本节 ④⑤⑥：#editor-root 无自带整屏背景 + 根派生
# 单点承载 effective_bg，判据见 docs/reports/fix_web_bg_
# root_single_20261205.md） ---
# 机制锁（判据见 docs/reports/fix_web_editor_scroll_bg_
# seam_20261204.md）：① .detail 整页高 = 100vh 稳定口径、
#    动态视口单位（dvh/svh/lvh）不得出现在 .detail 规则
#    （病灶本体：dvh 随 Safari 工具栏于手势中变化、整页
#    高与文档高同拍变化、背景层手势中重绘成缝）；② Diag
#    背景层量测记行含 det/doc 字段（红线 9：真机判读整页
#    高是否随滚动变化的一手记行不得缺席）；③ 探针在位并
#    已登记 run_all（几何/像素不变量 + 横幅 vv 相对锚对
#    照 + Diag 字段实读；单位本体由本节静态锁守——box
#    WebKit 的 CSSOM 不完整暴露应用样式表、运行时实读
#    不成立，与开屏 100dvh 负锁同层同法）。
echo "§74 编辑页整页高收敛 100vh（fix_web_editor_scroll_bg_seam）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §74 " + msg)
css = (web / "styles/editor.css").read_text(encoding="utf-8")
m = re.search(r"\.detail\s*\{([^}]*)\}", css)
if not m:
    bad("editor.css .detail 规则缺失")
else:
    body = m.group(1)
    if "min-height: 100vh" not in body:
        bad(".detail min-height 应为 100vh 稳定口径")
    for unit in ("100dvh", "100svh", "100lvh"):
        if unit in body:
            bad(f".detail 规则含动态视口单位 {unit}（病灶本体，禁止回潮）")
diag = (web / "src/diag.rs").read_text(encoding="utf-8")
if "' det='" not in diag or "' doc='" not in diag:
    bad("diag.rs PROBE_JS 缺 det/doc 背景层量测字段（红线 9 记行）")
# 背景单源续锁（fix_web_bg_root_single，2026-12-05 过滚
# 接缝终判 H-A2）：④ #editor-root 不得再自带整屏背景
# （旧内联形态 "background:{}" 须缺席、作负对照；元素
# 底边恰在文档底、过滚入视口与画布填充成同值界面线，
# 色值同源不解、唯撤层根治）；⑤ 根承载单点在位（App
# 派生以 effective_bg 算值、apply_root_bg 落地——整屏
# 背景的唯一 paint 源）；⑥ #editor-root 节点本体在位
# （撤的是背景声明、不是节点）。
editor_rs = (web / "src/editor.rs").read_text(encoding="utf-8")
if '"background:{}' in editor_rs:
    bad("editor.rs #editor-root 旧自有整屏背景形态回潮（背景单源已收敛根，禁止元素层再自带）")
if 'id: "editor-root"' not in editor_rs:
    bad("editor.rs #editor-root 节点缺失")
main_rs = (web / "src/main.rs").read_text(encoding="utf-8")
if "apply_root_bg(target.as_deref())" not in main_rs or "editor::effective_bg(&bgc)" not in main_rs:
    bad("main.rs 根背景派生单点缺失（apply_root_bg 落地 / effective_bg 算值）")
if not (root / "tests/probe_editor_bg_seam.mjs").exists():
    bad("tests/probe_editor_bg_seam.mjs 探针缺失")
runall = (root / "tests/run_all_tests.sh").read_text(encoding="utf-8")
if "probe_editor_bg_seam" not in runall:
    bad("run_all_tests.sh 未登记 probe_editor_bg_seam")
if not fail:
    print("✓ §74 编辑页整页高：.detail=100vh 无动态单位 / Diag det·doc 记行 / 探针在位且登记 run_all / 背景单源（#editor-root 无自带整屏背景 + 根派生单点在位）")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "---"
# --- §72 手势页头像条（feat_gesture_avatar_web_row_20261204，
# 用户 2026-12-04 裁定 Web 补条：原生手势页早有头像条、Web
# 恒缺且全仓零消费 avatar 两键；文案 gestures.avatar_* 的
# 双处合并值已由文案合并线（feat_gesture_avatar_merge_web）
# 先行落定，本节锁消费面、值不动） ---
# 机制锁：① GesturesView 行表恰 7 行且 avatar 行消费
# gestures.avatar_name/desc 两键、各恰一处；② 序位
# longpress < avatar < slash（与原生 AV139-5 同序）；
# ③ 图标集 avatar 名在位（人像居圆）；④ 五语两键齐且
# desc 含双处指称（首页 + 编辑页）；⑤ 探针行数改判 7
# 与头像行断言在位。
echo "§72 手势页头像条（feat_gesture_avatar_web_row_20261204）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys, os, json
web, root = sys.argv[1], sys.argv[2]
fail = False
def bad(msg):
    global fail
    print("✗ §72 " + msg)
    fail = True
def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

settings = read("src/settings.rs")
icons = read("src/icons.rs")

seg = settings.split("fn GesturesView", 1)[1].split("fn AdvancedView", 1)[0]
rows = [ln for ln in seg.splitlines() if '"gestures.' in ln and '_name"' in ln]
if len(rows) != 7:
    bad("GesturesView 行表应恰 7 行（实数 %d）" % len(rows))
def pos(key):
    return seg.find(key)
if pos("gestures.avatar_name") < 0 or pos("gestures.avatar_desc") < 0:
    bad("GesturesView 头像行未消费 gestures.avatar_name/desc")
if not (0 <= pos("gestures.longpress_name") < pos("gestures.avatar_name") < pos("gestures.slash_name")):
    bad("GesturesView 序位非 longpress < avatar < slash")
if seg.count("gestures.avatar_name") != 1 or seg.count("gestures.avatar_desc") != 1:
    bad("GesturesView avatar 两键消费应恰一处（name=%d desc=%d）"
        % (seg.count("gestures.avatar_name"), seg.count("gestures.avatar_desc")))
if '"avatar" =>' not in icons:
    bad("icons.rs avatar 图标缺失")
probe = open(os.path.join(root, "tests", "probe_gestures.mjs"), encoding="utf-8").read()
if "=== 7" not in probe or "长按换头像" not in probe:
    bad("probe_gestures 行数/头像行断言未改判 7")
langs = {}
for f in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"):
    langs[f] = json.load(open(os.path.join(web, "lang", f + ".json"), encoding="utf-8"))
    for k in ("gestures.avatar_name", "gestures.avatar_desc"):
        if not langs[f].get(k):
            bad("%s 键缺失/空: %s" % (f, k))
home_marks = {"zh-CN": "首页", "zh-TW": "首頁", "en-US": "home",
              "ja-JP": "ホーム", "ko-KR": "홈"}
edit_marks = {"zh-CN": "编辑页", "zh-TW": "編輯頁", "en-US": "editor",
              "ja-JP": "編集", "ko-KR": "편집"}
for f in langs:
    d = langs[f].get("gestures.avatar_desc", "")
    if home_marks[f] not in d or edit_marks[f] not in d:
        bad("%s avatar_desc 双处指称不全" % f)
if not fail:
    print("✓ §72 手势页头像条：行表 7 行+avatar 两键消费恰一 / 序位 longpress<avatar<slash / 图标在位 / 五语双处指称 / 探针改判 7")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 73) 导出打印面内缩跨端收敛锁（fix_export_geo_converge2，2026-12-04） ---
# 用户 2026-12-04 裁：导出几何两笔登记欠账（自绘 margin 平行值 / Web 打印
# 内缩异值）不留置、与原生收敛同批根治。原生收敛规格（fix_pdf_content_
# inset）：内容横向总内缩 = 16mm 纸面边距量（45.35）+ 16 壳内距 = 61.35
# （612 纸宽口径，shell padding calc(16mm + 16px) 单点）。Web 打印面原为
# @page 16mm + 打印 shell padding 0 = 45.35、与规格异值。本节锁：① @page
# 16mm 在位不动；② 打印 shell 横向 padding 16px（总量 61.35 同值、纵向
# 仍 @page 单供不叠加）；③ 旧打印 padding:0 全量形态清零；④ 屏面 shell
# padding 24px 16px 40px 与窄屏面 18px 14px 32px 逐字不动（不误伤屏面）。
echo "§73 导出打印面内缩跨端收敛锁（fix_export_geo_converge2）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys, os
web, root = sys.argv[1], sys.argv[2]
fail = False
def bad(msg):
    global fail
    print("✗ §73 " + msg)
    fail = True
def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

exp = read("src/editor/export.rs")
if "@page{size:auto;margin:16mm}" not in exp:
    bad("@page 16mm 边距量缺失")
seg = exp.split("@media print{html,body", 1)
print_shell = ".moment-export-shell{width:100%;max-width:none;margin:0;padding:0 16px}"
if len(seg) < 2 or print_shell not in seg[1].split("}\"#;", 1)[0]:
    bad("打印 shell 横向 padding 16px 未在 @media print 段内（总量未收敛 61.35）")
if ".moment-export-shell{width:100%;max-width:none;margin:0;padding:0}" in exp:
    bad("旧打印 shell padding:0 全量形态残留")
if ".moment-export-shell{box-sizing:border-box;width:min(100%,1120px);margin:0 auto;padding:24px 16px 40px" not in exp:
    bad("屏面 shell padding 24px 16px 40px 被误伤")
if "@media(max-width:560px){.moment-export-shell{padding:18px 14px 32px}" not in exp:
    bad("窄屏面 shell padding 18px 14px 32px 被误伤")

if not fail:
    print("✓ §73 导出打印面内缩跨端收敛：@page 16mm + 打印 shell 横 16px = 总量 61.35 与原生同值 / 旧 padding:0 清零 / 屏面与窄屏面逐字不动")
sys.exit(1 if fail else 0)
PYEOF
# --- 76) Web 导出待办行对齐锁（fix_web_export_todo_align_20261204；
# 原生待办几何线留账派生：导出壳对 .note-todo 曾零布局规则（仅
# accent-color 一条、且作用于 span 无效），导出待办行无规格呈现。
# 判据：EXPORT_SHELL_CSS（双路必经）收敛编辑页 .todo-row 规格
# （styles/editor.css 单点：行内距 8/44 槽/圆径 22/gap 10/居中/
# 已办变灰+删除线），fallback 补 --md-checkbox-* 三变量，探针
# 量测项 + 段落负对照在位；§72/§73 为批六同批线占用） ---
echo "§76 Web 导出待办行对齐（fix_web_export_todo_align_20261204）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, re, sys
web, root = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §76 " + msg)
def norm(v):
    return re.sub(r"\s+", "", v).lower()
exp = (web / "src/editor/export.rs").read_text(encoding="utf-8")
ed = (web / "styles/editor.css").read_text(encoding="utf-8")
# 编辑面单点仍在位（规格来源不得漂移）
if ".todo-row { display: flex; align-items: center; gap: 10px; min-height: 44px; margin: 0; padding: 4px 8px;" not in ed:
    bad("editor.css .todo-row 规格单点形态变化，导出对表须复核")
shell = exp.split("const EXPORT_SHELL_CSS", 1)[1].split("const EXPORT_SECTION_CSS", 1)[0]
rules = dict(re.findall(r"(\.moment-export-shell [^{}]*)\{([^}]*)\}", shell))
def rule(sel_part):
    for s, b in rules.items():
        if sel_part in s:
            return norm(b)
    return ""
row = rule(".note-todo")
for frag in ("display:flex", "align-items:center", "gap:10px", "min-height:44px", "padding:4px8px"):
    if frag not in row:
        bad(f"导出 .note-todo 行规则缺 {frag}")
slot = rule(".note-todo .todo-checkbox")
for frag in ("width:44px", "height:44px", "flex:0044px"):
    if frag not in slot:
        bad(f"导出 .todo-checkbox 槽规则缺 {frag}")
circ = rule(".todo-checkbox::before")
for frag in ("width:22px", "height:22px", "border-radius:50%"):
    if frag not in circ:
        bad(f"导出勾选圆规则缺 {frag}")
done = rule(".note-todo.is-checked .todo-text")
if "line-through" not in done or "var(--md-text-muted" not in done:
    bad("导出已办文字须变灰（--md-text-muted）+ 删除线")
fb = exp.split("const EXPORT_FALLBACK_CSS", 1)[1].split("const EXPORT_SHELL_CSS", 1)[0]
for var in ("--md-checkbox-border:", "--md-checkbox-checked:", "--md-checkbox-check:"):
    if var not in fb:
        bad(f"EXPORT_FALLBACK_CSS 缺 {var}（无快照路待办配色无源）")
probe = (root / "tests/smoke-rustweb-export.mjs").read_text(encoding="utf-8")
for anchor in ("todoGeo", "打印 待办文字起点 +62", "打印 段落负对照起点不带待办偏移"):
    if anchor not in probe:
        bad(f"导出探针待办量测锚缺失: {anchor}")
if not fail:
    print("✓ §76 导出待办：壳规则收敛编辑面规格（8/44/22/+62/居中/已办删除线）+ fallback 三变量 + 探针量测与负对照")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
# --- §75 标签派生取材换全段拼接（fix_web_tag_derive_concat
# _20261204：原生 hashtag 全链线登记的跨端同病——首子
# 取材对 run 分段敏感、分段形漏检/截断错值；节号沿革：
# §72/§73 已由手势头像条/打印内缩线、§74 已由背景线与
# 导出待办线在同批候选占用，本线取 §75，合流撞号时主线
# 按先例顺延、判据不变） ---
# 机制锁：① 取材单点 para_inline_text 定义恰一（直接子
#    节点 text 顺序拼接、link 不下钻）；② summarize_
#    uncached 标签扫描只经拼接面（scan_tags(&full 在位、
#    首子 scan_tags(text 清零）；③ 预览首子口径守恒
#    （c.first() 在位——行为等价面不随标签取材变）；
#    ④ 分段形单测四件在位；⑤ 探针在位且登记 run_all。
echo "§75 标签派生取材全段拼接（fix_web_tag_derive_concat_20261204）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, sys
web, root = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §75 " + msg)
src = (web / "src/list.rs").read_text(encoding="utf-8")
if src.count("fn para_inline_text(") != 1:
    bad("para_inline_text 取材单点定义应恰一")
seg = src.split("fn summarize_uncached")[1].split("\nfn ")[0] \
    if "fn summarize_uncached" in src else ""
if "para_inline_text(node)" not in seg:
    bad("summarize_uncached 未消费拼接取材面")
if "scan_tags(&full" not in seg:
    bad("标签扫描未落在拼接全文上（scan_tags(&full 缺失）")
if "scan_tags(text" in seg:
    bad("首子取材扫描回潮（scan_tags(text 仍在 summarize_uncached 内）")
if "c.first()" not in seg:
    bad("预览首子取材缺失（行为等价面被误动）")
for t in ("fn tag_derive_segmented_variants",
          "fn tag_derive_single_run_control",
          "fn tag_derive_multi_run_dedup_cap",
          "fn tag_derive_negative_controls"):
    if t not in src:
        bad(f"分段形单测缺失：{t}")
if not (root / "tests/probe_tag_derive.mjs").exists():
    bad("探针 tests/probe_tag_derive.mjs 缺失")
run_all = (root / "tests/run_all_tests.sh").read_text(encoding="utf-8")
if "probe_tag_derive" not in run_all:
    bad("探针未登记 run_all_tests.sh")
if not fail:
    print("✓ §75 标签派生：para_inline_text 单点拼接取材 / 扫描只经拼接面+首子扫描清零 / 预览首子守恒 / 分段形四测+探针登记 run_all")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

echo "§77 行内派生收敛（web-editor-text-run S1；批七 S5 实设。呈现改判 2026-12-05 用户裁定：正文面 hashtag 改回 # + 蓝色文本无胶囊、卡面胶囊保留，本节锁随改判更新）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys
from pathlib import Path
web = Path(sys.argv[1]); root = Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §77 " + msg)
core = root / "rust/crates/core/src"
core_md = (core / "md.rs").read_text(encoding="utf-8")
inline_ed = (core / "inline_editor.rs").read_text(encoding="utf-8")
core_tests = (root / "rust/crates/core/tests/inline_editor.rs").read_text(encoding="utf-8")
list_rs = (web / "src/list.rs").read_text(encoding="utf-8")
dispatch = (web / "src/editor/dispatch.rs").read_text(encoding="utf-8")
ejs = (web / "src/editor/js/editor.js").read_text(encoding="utf-8")
css = (web / "styles/editor.css").read_text(encoding="utf-8")
base_css = (web / "styles/base.css").read_text(encoding="utf-8")
import re
# 文法单点：core tag_spans + 与卡面扫描同口径的金标测
if "pub fn tag_spans(" not in core_md:
    bad("core 文法单点 tag_spans 缺失（md.rs）")
if "fn tag_spans_grammar_matches_card_scan" not in core_md:
    bad("tag_spans 与卡面扫描同口径测缺失（md.rs）")
# 卡面派生只经单点（scan_tags / strip_tag_tokens 双消费）
if list_rs.count("moment_core::tag_spans(") < 2:
    bad(f"list.rs 经 tag_spans 派生应 ≥2 处（scan_tags/strip_tag_tokens），实 {list_rs.count('moment_core::tag_spans(')}")
# 编辑面涂装版产出点：#标签蓝字与 ==高亮== 同遍派生
# （2026-12-05 改判：正文面不产胶囊类 mn-tag，产蓝字
# 类 mn-tag-text；旧类精确形零残留为负对照）
if "pub fn inlines_to_editor_html_painted(" not in inline_ed:
    bad("涂装版产出点 inlines_to_editor_html_painted 缺失（inline_editor.rs）")
if "span class=\\\"mn-tag-text\\\"" not in inline_ed or "mark class=\\\"moment-highlight\\\"" not in inline_ed:
    bad("涂装产出形态缺失（mn-tag-text span / moment-highlight mark）")
if "span class=\\\"mn-tag\\\"" in inline_ed:
    bad("正文面旧胶囊类 mn-tag 残留（应整替 mn-tag-text 蓝字）")
# 往返测在位（涂装读回无损 + 字面恒等）
for t in ("fn painted_derivation_roundtrip", "fn literal_identity_painted"):
    if t not in core_tests:
        bad(f"涂装往返测缺失：{t}")
# 落模型后同拍回推单点（dispatch queue_inline_paints → __mnPaint）
if "fn queue_inline_paints(" not in dispatch or "__mnPaint" not in dispatch:
    bad("dispatch 涂装回推单点缺失（queue_inline_paints/__mnPaint）")
if "__mnPaint" not in ejs:
    bad("桥 __mnPaint 消费面缺失（editor.js）")
# 旧实时高亮事件路退役零残留（函数定义/调用形态；注释沿革提及不算）
if "realtimeHighlight(" in ejs or "function realtimeHighlight" in ejs:
    bad("realtimeHighlight 事件路残留（S1 应整段退役）")
# 正文蓝字样式：仅 accent 字色、无胶囊几何（负对照：
# 旧 .mn-tag 规则零残留，蓝字规则不带内距/底/边/圆角）
m = re.search(r"\.mn-tag-text\s*\{([^}]*)\}", css)
if not m:
    bad("CSS .mn-tag-text 蓝字规则缺失（editor.css）")
else:
    rule = m.group(1)
    if "color: var(--glass-label-accent)" not in rule:
        bad(".mn-tag-text 字色须为 accent 令牌（与卡面 chip 同源）")
    for geo in ("padding", "background", "border", "border-radius"):
        if geo in rule:
            bad(f".mn-tag-text 残留胶囊几何 {geo}（正文面无胶囊包裹）")
if re.search(r"\.mn-tag\s*\{", css):
    bad("CSS 旧胶囊规则 .mn-tag 残留（editor.css 应整替蓝字）")
# 卡面胶囊保留（双面分流正锁）：list.rs chips 类 +
# base.css .glass-tag 玻璃底/描边俱在
if "glass-tag item-tag" not in list_rs:
    bad("卡面标签 chips 类缺失（list.rs glass-tag item-tag）")
gm = re.search(r"\.glass-tag\s*\{([^}]*)\}", base_css)
if not gm or "background:" not in gm.group(1) or "border:" not in gm.group(1):
    bad("卡面 .glass-tag 胶囊样式缺失或几何被削（base.css）")
# 探针在位并登记
if not (root / "tests/probe_inline_paint.mjs").exists():
    bad("探针 tests/probe_inline_paint.mjs 缺失")
run_all = (root / "tests/run_all_tests.sh").read_text(encoding="utf-8")
if "probe_inline_paint" not in run_all:
    bad("探针未登记 run_all_tests.sh")
if not fail:
    print("✓ §77 行内派生收敛：core tag_spans 文法单点（金标测同口径）/ 卡面双消费只经单点 / 涂装版产出（mark+mn-tag-text 蓝字同遍，旧胶囊类零残留）+ 往返测 / dispatch 回推单点 __mnPaint / realtimeHighlight 事件路退役零残留 / 正文蓝字仅 accent 字色无胶囊几何 + 卡面 .glass-tag 胶囊保留 / 探针登记 run_all")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "---"

echo "§79 游程宿主化（web-editor-text-run S2；节号沿革：§77 行内派生收敛已由批七 S5 实设、§78 为 SCROLLTRACE 线，本段 §79；探针债④ Diag 等待口径改判同批入锁）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys
from pathlib import Path
web = Path(sys.argv[1]); root = Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §79 " + msg)
render = (web / "src/editor/render.rs").read_text(encoding="utf-8")
model = (web / "src/editor/model.rs").read_text(encoding="utf-8")
editor = (web / "src/editor.rs").read_text(encoding="utf-8")
ejs = (web / "src/editor/js/editor.js").read_text(encoding="utf-8")
css = (web / "styles/editor.css").read_text(encoding="utf-8")
# 游程划分单点与四段种
if "pub(super) fn text_runs(" not in render:
    bad("游程划分单点 text_runs 缺失（render.rs）")
for t in ("RunSeg::Text", "RunSeg::List", "RunSeg::ListGroup", "RunSeg::Single"):
    if t not in render:
        bad(f"RunSeg 段种缺失：{t}")
# 宿主形态：run-host 带 contenteditable、段落 RunLine 不自带
if 'class: "run-host", contenteditable: "true"' not in render:
    bad("RunHost 宿主形态缺失（.run-host + contenteditable）")
if 'class: "list-wrap", contenteditable: "true"' not in render:
    bad("列表宿主形态缺失（.list-wrap + contenteditable）")
seg = render.split("pub(super) fn RunLine(")[1].split("\n}\n")[0] if "pub(super) fn RunLine(" in render else ""
if "contenteditable" in seg:
    bad("RunLine 段落自带 contenteditable（宿主统辖被绕过）")
if 'dangerous_inner_html: "{initial}"' not in seg or "use_hook" not in seg:
    bad("RunLine 非受控口径缺失（use_hook 锁初始涂装 HTML）")
# 旧划分退役零残留（flow_runs/FlowRun 先查无消费方再删）
if "fn flow_runs(" in model or "enum FlowRun" in model or "flow_runs(" in editor or "FlowRun::" in editor:
    bad("旧 flow_runs/FlowRun 残留（S2 应整段退役）")
# 装配点三处共用 RunSegView
if editor.count("RunSegView {") != 3:
    bad(f"editor.rs RunSegView 装配点应恰 3 处，实 {editor.count('RunSegView {')}")
# 桥三陷阱锚：hostOf 单点 / 光标段跟踪器 / 组字延后
if "function hostOf(el)" not in ejs:
    bad("桥 hostOf 宿主映射单点缺失")
if ejs.count("hostOf(el).focus()") < 6:
    bad(f"聚焦宿主口径应 ≥6 处（setCaretEdge/setCaretByPoint/placeNativeAt/applyInline/__mnApplyLink/__mnFocus），实 {ejs.count('hostOf(el).focus()')}")
if "collapsed: sel.isCollapsed" not in ejs or "op: 'focusBlock'" not in ejs:
    bad("光标段跟踪器缺失（selectionchange → focusBlock）")
# focus_req 落点消费须走挂载守卫（批七修复线）：一次性 __mnFocus
# 在落点引发的宿主重挂载（para_md 失活退游程）下必丢焦点
focus_rs = (web / "src/editor/hooks/focus.rs").read_text(encoding="utf-8")
if "window.__mnFocusAtMount" not in focus_rs:
    bad("focus_req 落点消费未走挂载守卫 __mnFocusAtMount（一次性落点在宿主重挂载下必丢焦点）")
# S2 的跨段转换接线已由 S3 摘除，其缺席负对照在 §81（本节不再重复设锁）
if "sync defer composing bid=" not in ejs or "composingBid" not in ejs:
    bad("组字段落同步延后缺失（陷阱 1 宿主口径）")
if "p.classList.contains('run-host')" not in ejs and 'p.classList && p.classList.contains(\'run-host\')' not in ejs:
    bad("unitOf 游程段落单元口径缺失")
# CSS：宿主中性 + 72ch 三组纳入宿主
if ".run-host {" not in css or css.count(".run-host") < 4:
    bad("CSS .run-host 规则不足（中性 + 72ch 三组）")
# 探针在位并登记
if not (root / "tests/probe_run_host.mjs").exists():
    bad("探针 tests/probe_run_host.mjs 缺失")
run_all = (root / "tests/run_all_tests.sh").read_text(encoding="utf-8")
if "probe_run_host" not in run_all:
    bad("探针未登记 run_all_tests.sh")
# 探针债④（批七 S5 改判入锁）：Diag 落盘 1000ms 去抖——读面须条件轮询
# （readDiagExpect + DIAG_WAIT_MS ≥2500），固定短等待后直读形态缺席
import re
probe_rh = (root / "tests/probe_run_host.mjs").read_text(encoding="utf-8")
if "readDiagExpect" not in probe_rh or "DIAG_WAIT_MS" not in probe_rh:
    bad("probe_run_host Diag 读面未改判（readDiagExpect/DIAG_WAIT_MS 缺失）")
m = re.search(r"DIAG_WAIT_MS = (\d+)", probe_rh)
if not m or int(m.group(1)) < 2500:
    bad("probe_run_host DIAG_WAIT_MS 应 ≥2500（Diag 落盘去抖 1000ms 口径）")
if "await readDiag(page)" in probe_rh:
    bad("probe_run_host 仍有固定等待后直读 Diag 的旧形态（await readDiag(page)）")
if probe_rh.count("readDiagExpect(page") < 5:
    bad(f"probe_run_host Diag 读点应 5 处全改判，实 {probe_rh.count('readDiagExpect(page')}")
if not fail:
    print("✓ §79 游程宿主化：text_runs 单点四段种 / RunHost+list-wrap 宿主形态 / RunLine 非受控不自带 CE / flow_runs 退役零残留 / 装配三处 / 桥三陷阱锚（hostOf 聚焦≥6+跟踪器+组字延后；跨段守卫 S3 改判见 §81）/ CSS 宿主中性与 72ch 三组 / 探针登记 run_all / Diag 读面债④改判锁（条件轮询 ≥2500ms）")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "---"

echo "§80 字数口径改判（fix_wordcount_all_text_20261205；用户 2026-12-05 裁定：计入待办等全部文本块、双端同规）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys
from pathlib import Path
web = Path(sys.argv[1]); root = Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §80 " + msg)
model = (web / "src/editor/model.rs").read_text(encoding="utf-8")
editor = (web / "src/editor.rs").read_text(encoding="utf-8")
export = (web / "src/editor/export.rs").read_text(encoding="utf-8")
# 计数单点与计数集全集（文本块 + 两列表型）
if "pub(super) fn char_count(doc: &[Node]) -> usize" not in model:
    bad("字数单点 char_count 缺失（model.rs）")
seg = model.split("pub(super) fn char_count(")[1].split("\n}\n")[0] if "pub(super) fn char_count(" in model else ""
for t in ('"paragraph"', '"heading"', '"quote"', '"todo"', '"callout"',
          '"codeBlock"', '"bulleted-list"', '"numbered-list"',
          "plain_text()", "encode_utf16()"):
    if t not in seg:
        bad(f"char_count 计数集/算法锚缺失：{t}")
# 旧口径退役零残留（函数本体与调用形态，注释血统行不算）
for name, src in (("model.rs", model), ("editor.rs", editor), ("export.rs", export)):
    if "fn orig_char_count" in src or "orig_char_count(" in src:
        bad(f"旧 orig_char_count 残留（{name}）")
    if "fn link_card_count_text" in src or "link_card_count_text(" in src:
        bad(f"旧 link_card_count_text 残留（{name}）")
# 消费面同点：编辑页 meta 走 char_count、导出面经 export_char_count 转调同点
if "let words = char_count(&doc_snapshot);" not in editor:
    bad("编辑页字数消费未走 char_count 单点")
if "super::model::char_count(doc)" not in export:
    bad("export_char_count 未转调 char_count 单点（导出/编辑同规）")
# 行为锁：单元测试三组在位（全待办真值/全集+算法/卡片负对照）
for t in ("fn all_todo_doc_counts_todo_text",
          "fn all_text_blocks_count_with_utf16_and_newline_rules",
          "fn atomic_cards_and_empty_doc_count_zero"):
    if t not in model:
        bad(f"字数单元测试缺失：{t}")
if not fail:
    print("✓ §80 字数改判口径：char_count 单点计数集全集（文本块+列表递归）/ UTF-16+去\\n 算法 / 旧 orig 与 link-card 计数退役零残留 / 编辑页与导出面同点 / 单元测试三组在位")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "---"

echo "§81 原生选点驱动 replaceRange（web-editor-text-run S3；跨段编辑守卫驱动源由 xsel 换原生 Selection、replaceRange/K5 契约不变）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys
from pathlib import Path
web = Path(sys.argv[1]); root = Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §81 " + msg)
ejs = (web / "src/editor/js/editor.js").read_text(encoding="utf-8")
ops = (web / "src/editor/ops.rs").read_text(encoding="utf-8")
dispatch = (web / "src/editor/dispatch.rs").read_text(encoding="utf-8")
probe = (root / "tests/probe_run_host.mjs").read_text(encoding="utf-8")
# 驱动源单点与守卫件全集（读面/排序/发送/记行）
for t in ("function nativeSpan()", "function nativeEditSpan(e)", "function nativeSpanBeforeInput(e)",
          "function sendReplaceSpan(", "function sendReplaceOrd(", "function orderPair(",
          "function spanText(ord)", "sel native-span edit "):
    if t not in ejs:
        bad(f"S3 守卫锚缺失：{t}")
# 旧驱动接线缺席（负对照）：S2 的 selectionchange 转换整段退役零残留
if "native-span->xsel" in ejs:
    bad("S2 跨段转 xsel 接线残留（native-span->xsel 字面在位）")
if "setXsel(ends.a" in ejs:
    bad("S2 转换调用形态残留（setXsel(ends.a…）")
# 守卫臂接线点：keydown 先行判定 / paste / cut / copy / 组字前收拢
for t in ("if (nativeEditSpan(e)) return;",
          "addEventListener('cut'", "addEventListener('copy'",
          "sel native-span compose-collapse", "sendReplaceSpan(nspan, pt, 'paste')"):
    if t not in ejs:
        bad(f"S3 守卫接线缺失：{t}")
# K5 契约不变：dispatch 路由与 op 签名原样
if '"replaceRange" =>' not in dispatch or "op_replace_range" not in dispatch:
    bad("dispatch replaceRange 路由变更（K5 契约应不变）")
if "pub(super) fn op_replace_range(" not in ops:
    bad("ops op_replace_range 签名变更（K5 契约应不变）")
# 探针改判在位：不转换断言 + 守卫记行断言 + 钳制臂 + 跨空段粘贴臂
# （钳制端点期望改判注血统：批七修复线——端点为 [data-bid] 段落
# 粒度，旧「f=rh-list@6」整块模型期望改判为末项「f=rh-li2@4」）
for t in ("跨段原生选区保持原生（选区本体归浏览器原生，S4）", "sel native-span edit type a=rh-p1@2 f=rh-p2@3",
          "f=rh-li2@4", "sel native-span edit paste a=rh-p3@3 f=rh-p4@2", "rh-pe"):
    if t not in probe:
        bad(f"probe_run_host S3 断言缺失：{t}")
if not fail:
    print("✓ §81 原生选点驱动：nativeSpan 读面单点（nativeEnds/guardSpan/orderPair 复用）/ keydown+beforeinput+paste+cut/copy 守卫臂全集 / sendReplaceOrd 发送单点（原生单轨）/ S2 转换接线负对照零残留 / K5 契约不变 / 探针 §4 改判+§4b 删除+§8 钳制+§10 粘贴在位")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "---"

echo "§82 虚拟选区引擎退役（web-editor-text-run S4；选区生成/呈现全归浏览器原生、作用域限本游程）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys
from pathlib import Path
web = Path(sys.argv[1]); root = Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §82 " + msg)
ejs = (web / "src/editor/js/editor.js").read_text(encoding="utf-8")
# 硬门：编辑器桥全文（代码与注释）无退役引擎标识（不分大小写）
if "xsel" in ejs.lower():
    bad("editor.js 残留退役引擎标识（全文不分大小写应零命中）")
# 引擎件逐项缺席（负对照，与上行总锁互为双保险）
for t in ("function setXsel(", "function clearXsel(", "function collapseXsel(",
          "function copyXsel(", "function selectAllXsel(", "function xselExtend(",
          "function paintXsel(", "function sendReplace(", "__mnXSel", "mn-xsel",
          "::highlight", "CSS.highlights", "new Highlight(", "dragSel",
          "join('\\n\\n')"):
    if t in ejs:
        bad(f"退役引擎件残留：{t}")
# 原生归宿正锚（与 §81 同面复核关键三点：守卫先行 / paste 原生臂 / 组字收拢）
for t in ("if (nativeEditSpan(e)) return;", "sendReplaceSpan(nspan, pt, 'paste')",
          "sel native-span compose-collapse"):
    if t not in ejs:
        bad(f"原生归宿正锚缺失：{t}")
# 探针口径连带：四探针无退役引擎口径、B-8 新口径在位
for name in ("probe_bridge_input", "probe_canvas_focus", "probe_drag_pickup", "probe_run_host"):
    p = (root / f"tests/{name}.mjs").read_text(encoding="utf-8")
    if "xsel" in p.lower():
        bad(f"{name} 残留退役引擎口径")
pb = (root / "tests/probe_bridge_input.mjs").read_text(encoding="utf-8")
if "async function spanPaste(" not in pb or "B-8 跨段粘贴" not in pb:
    bad("probe_bridge_input B-8 口径未随 S4 改判（原生拖选 + 跨段粘贴）")
if not fail:
    print("✓ §82 虚拟选区退役：editor.js 全文标识零命中（硬门）/ 引擎件逐项负对照（端点表/涂装/拖拽接管/Shift 步进/Ctrl+A 接管/双换行拼接）/ 原生归宿正锚三点 / 四探针口径连带清零 + B-8 改判在位")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "---"
# --- §78 过滚接缝 Diag 采样（feat_web_scrolltrace_diag，
# 2026-12-05；二次定因 Diag 缺口补行，判据 docs/reports/
# diag_web_bg_seam_redux_20261205.md §六） ---
# 机制锁：① APP SCROLLTRACE 采样行发射点在位（init 装配
# install_scrolltrace + 采样记行 + capped 记账行）；
# ② 采样字段集齐（t/pg/sy/vvh/vvot/ov/ih/det/doc——过滚
# 判读须一次读全：过滚标志 ov、视口偏移 vvot 与文档侧
# det/doc/ih 同行对照；pg 须为 'pg=' + pg 拼接形态——
# 裸词形态曾漏过本锁、被探针 ②b 字段检查在 run_all 抓
# 红，2026-12-05 补锁拼接形态堵盲区）；③ 节流与上限
# 常量在位（100ms 节流 + 每页面段 60 行封顶，防滚动
# 热路径刷屏与性能反噬）；
# ④ PROBE_JS 增 thm（theme-color 当值）/erb（#editor-
# root 下缘坐标）两字段（ROOTSET/POST 共用同一脚本）；
# ⑤ probe_editor_bg_seam 含 SCROLLTRACE 采样断言（滚动
# 后 Diag 有行且字段齐；ov 真值归真机、box 不锁）。
# 节号沿革：§77 已由批七 Web 游程线占用，本线取 §78。
echo "§78 过滚接缝 Diag 采样（feat_web_scrolltrace_diag）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §78 " + msg)
diag = (web / "src/diag.rs").read_text(encoding="utf-8")
if "fn install_scrolltrace" not in diag or "install_scrolltrace();" not in diag:
    bad("diag.rs SCROLLTRACE 装配缺失（install_scrolltrace 定义/init 调用）")
if "SCROLLTRACE t=" not in diag:
    bad("diag.rs SCROLLTRACE 采样记行发射点缺失")
if "SCROLLTRACE capped" not in diag:
    bad("diag.rs SCROLLTRACE capped 记账行缺失")
for tok in ("return 'pg=' + pg + ' sy='", "' vvh='", "' vvot='", "' ov='",
            "' ih='", "' det='", "' doc='"):
    if tok not in diag:
        bad(f"SCROLLTRACE_JS 字段缺失: {tok}")
if "SCROLLTRACE_CAP: usize = 60" not in diag:
    bad("SCROLLTRACE 每页面段上限常量 60 缺失")
if "SCROLLTRACE_THROTTLE_MS: f64 = 100.0" not in diag:
    bad("SCROLLTRACE 节流常量 100ms 缺失")
if "' thm='" not in diag or 'meta[name="theme-color"]' not in diag:
    bad("PROBE_JS thm=（theme-color 当值）字段缺失")
if "' erb='" not in diag or "getElementById('editor-root')" not in diag:
    bad("PROBE_JS erb=（#editor-root 下缘坐标）字段缺失")
probe = root / "tests/probe_editor_bg_seam.mjs"
if not probe.exists():
    bad("tests/probe_editor_bg_seam.mjs 探针缺失")
else:
    ptext = probe.read_text(encoding="utf-8")
    if "SCROLLTRACE" not in ptext or "SCROLLTRACE t=" not in ptext:
        bad("probe_editor_bg_seam 缺 SCROLLTRACE 采样断言")
if not fail:
    print("✓ §78 过滚采样：SCROLLTRACE 发射/字段/节流封顶 + PROBE thm·erb + 探针采样断言")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "---"
echo "§83 MD 双态状态机与核心操作（web-md-bistate 甲线；态真值=派生分类+MdEdit 单槽、斜杠 MD 项落源码形态、回车分界 AL-3/AL-4、焦点转移提交 AL-5（2026-12-07 改判））"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys
from pathlib import Path
web = Path(sys.argv[1]); root = Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §83 " + msg)
ops = (web / "src/editor/ops.rs").read_text(encoding="utf-8")
disp = (web / "src/editor/dispatch.rs").read_text(encoding="utf-8")
slash = (web / "src/editor/hooks/slash.rs").read_text(encoding="utf-8")
render = (web / "src/editor/render.rs").read_text(encoding="utf-8")
wire = (web / "src/editor/hooks/bridge_wire.rs").read_text(encoding="utf-8")
ejs = (web / "src/editor/js/editor.js").read_text(encoding="utf-8")
# 态真值单点：MdEdit 提供点全仓唯一（禁第二编辑态真值）
if wire.count("use_context_provider(|| crate::blocks::MdEdit(md_edit))") != 1:
    bad("MdEdit 上下文提供点应恰为一处（bridge_wire use_contexts）")
cmodel = (root / "rust/crates/core/src/model.rs").read_text(encoding="utf-8")
if "md_edit" in cmodel.lower():
    bad("core 文档模型不得承载编辑态字段（态真值禁入模型）")
# 斜杠 MD 路由单点：项集 + 源码构造 + 应用 op + op_convert 分流
for t in ("pub(super) const MD_BISTATE_ACTS", "pub(super) fn md_source_for(",
          "pub(super) fn op_md_apply(",
          "op_md_apply(doc, loc, bid, act, &inlines, tok_pos, md_edit)",
          "md_edit.set(Some(bid.to_string()))", "mod md_bistate_tests"):
    if t not in ops:
        bad(f"ops MD 双态件缺失：{t}")
if "_md_edit" in ops:
    bad("op_convert 的 md_edit 参数仍为弃置形态（_md_edit 残留）")
# 真型产出退役（负对照）：apply_true_block_form 全缺席
if "apply_true_block_form" in ops:
    bad("apply_true_block_form 应随 MD 分流整段退役（ops.rs 零残留）")
# 选入落焦：两调用方同走挂载武装、源码构造落点变体在位
if "sync_arm_md_focus_at(bid, off)" not in disp:
    bad("dispatch slashApply 臂未走 sync_arm_md_focus_at 落焦")
if "sync_arm_md_focus_at(&bid, off)" not in slash:
    bad("hooks/slash 面板路未走 sync_arm_md_focus_at 落焦")
if "pub(super) fn sync_arm_md_focus_at(" not in render:
    bad("render sync_arm_md_focus_at 未定义/未 pub(super)")
# kind 下传契约：mdsrc 元素挂 data-mdkind、取值单点在位
if '"data-mdkind": mdkind' not in render or "pub(super) fn md_kind_name(" not in render:
    bad("data-mdkind 下传或 md_kind_name 取值单点缺失")
if 'mdkind: md_kind_name(&plain).to_string()' not in render:
    bad("EditorBlock 编辑态臂未按 md_kind_name 下传 kind")
# 智能前缀围栏：签名带 skip + dispatch 传当前 md_edit
if "skip_bid: Option<&str>" not in ops or "apply_smart_prefix(&mut doc, md_skip.as_deref(), &changed_bids)" not in disp:
    bad("智能前缀围栏缺失（apply_smart_prefix skip 形参/dispatch 传 md_edit）")
# 桥回车分界单点：四件 + 两路接线 + kind 读取
for t in ("function mdEnterRoute(", "function mdEnterKey(", "function mdCommit(",
          "function mdDropItemAndCommit(", "el.dataset.mdkind",
          "el.dataset.btype === 'mdsrc' && e.key === 'Enter'",
          "mdEnterKey(biEl, false, 'beforeinput', e)",
          "resetComposing('focusout'", "closest('.slash-row')",
          "md链 focusout", "md链 beforeinput 回车", "md链 keydown", "md链 回车到达", "md链 组字标志复位"):
    if t not in ejs:
        bad(f"editor.js MD 回车件缺失：{t}")
# 焦点转移提交（AL-5 2026-12-07 改判，原失焦不提交负
# 对照反转）：focusout 段须有 verdict 判定 + mdCommit
# 提交路 + 组字复位；dispatch 须有 focusBlock/insertPara
# 兜底单点 commit_md_on_focus_transfer。
i = ejs.find("addEventListener('focusout'")
j = ejs.find("addEventListener('", i + 10) if i >= 0 else -1
if i < 0 or j < 0:
    bad("editor.js focusout 监听定位失败")
else:
    seg = ejs[i:j]
    for t in ("mdCommit(el, 'focus-transfer')", "keep-panel-toolbar",
              "keep-same-block", "resetComposing('focusout'"):
        if t not in seg:
            bad(f"focusout 焦点转移提交件缺失：{t}")
for t in ("fn commit_md_on_focus_transfer(", '"focusBlock" =>',
          "md source done {old} via focus-transfer"):
    if t not in disp:
        bad(f"dispatch 焦点转移兜底件缺失：{t}")
if disp.count("commit_md_on_focus_transfer(") < 5:
    bad("commit_md_on_focus_transfer 接线不全（定义 + focusBlock/insertPara/canvasFocus/selectBlock/slashClose）")
# 新探针在位 + 登记 run_all
if not (root / "tests/probe_md_blur_commit.mjs").exists():
    bad("probe_md_blur_commit 未建")
if "probe_md_blur_commit" not in (root / "tests/run_all_tests.sh").read_text(encoding="utf-8"):
    bad("probe_md_blur_commit 未登记 run_all")
# ── 套用批（§2.8 + 三入口矩阵）──
# op 面：选区套用单点 + 往返保真件 + op_convert 三分流
for t in ("pub(super) fn op_md_apply_span(", "fn strip_todo_marker(",
          "fn apply_source_to_loc(", "md formula insert", "md strip to plain",
          "md apply span", "md edit cleared by convert"):
    if t not in ops:
        bad(f"ops 套用件缺失：{t}")
# 分发面：mdApply 落点武装同路 + 浮条锚点两臂
for t in ('"mdApply" =>', '"mdBar" =>', '"mdBarClose" =>'):
    if t not in disp:
        bad(f"dispatch 套用臂缺失：{t}")
if disp.count("sync_arm_md_focus_at(&fbid, off)") != 1:
    bad("dispatch mdApply 臂未走 sync_arm_md_focus_at 落焦")
# 桥面：三入口触发件 + mdsrc 侦测共用单点 + 源码行内包裹
for t in ("window.__mnMdApply", "function slashDetect(",
          "function applyInlineSource(", "window.__mnInlineSrc",
          "op: 'mdBar'", "op: 'mdApply'", "closeMdBar()", "el.dataset.slashNone"):
    if t not in ejs:
        bad(f"editor.js 套用件缺失：{t}")
if ejs.count("slashDetect(el);") != 2:
    bad("slashDetect 应恰两处调用（普通段 + mdsrc 再套用）")
# 呈现/触发面：浮条组件 + 公式菜单项 + 骨架涂装构造点
for t in ("pub(super) fn MdApplyBar(", 'c.act == "formula"',  # C1 单源改判：formula 项本体在 core 规格表，render 套用条按 act 过滤
          "md_source_painted_html(&plain)", "pub(super) fn md_source_painted_html("):
    if t not in render:
        bad(f"render 套用件缺失：{t}")
if "__mnInlineSrc" not in slash:
    bad("hooks/slash 行内路未分流源码宿主（__mnInlineSrc）")
icons = (web / "src/icons.rs").read_text(encoding="utf-8")
if '"formula" => "M18 5H8l6 7-6 7h10"' not in icons:
    bad("icons.rs formula 图标缺失")
import json as _json
for code in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"):
    d = _json.loads((web / "lang" / f"{code}.json").read_text(encoding="utf-8"))
    for k in ("slash.formula", "slash.formula_sub", "editor.md_menu_aria"):
        if not d.get(k):
            bad(f"lang/{code} 缺键 {k}")
if not fail:
    print("✓ §83 MD 双态：态真值单点（MdEdit 提供点唯一 + 模型零编辑态字段）/ 斜杠 MD 路由单点（项集+源码构造+op_md_apply 分流+编辑态置位）/ 真型产出退役零残留 / 选入落焦双路同武装 / data-mdkind 契约下传 / 智能前缀围栏 / 桥回车分界单点两路共用 / 焦点转移提交（AL-5 改判）+ 组字复位/斜杠保焦/回车决策 Diag / 套用批（mdApply 选区单点 + 往返保真件 + op_convert 三分流 + 三入口触发件 + 公式项/图标/五语键）")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "---"

echo "§84 MD 双态呈现面（web-md-bistate-view；两态 DOM 标记单点 + 编辑态视觉分界 + 点击/键盘回编辑接线 + 公式热区同规 + 代码编辑态多行口径）"
python3 - "$WEB" "$ROOT" <<'PYEOF'
import re, sys
from pathlib import Path
web = Path(sys.argv[1]); root = Path(sys.argv[2])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §84 " + msg)
render = (web / "src/editor/render.rs").read_text(encoding="utf-8")
css = (web / "styles/editor.css").read_text(encoding="utf-8")
# 渲染态标记：两处 .md-hit（单块 + 列表组）各一、别无分号
if render.count('"data-mdstate": "render"') != 2:
    bad("渲染态标记应恰 2 处（单块/列表组 .md-hit）")
# 编辑态标记：EditableDiv 渲染属性 + mdsrc 调用点恰一处传 edit
if '"data-mdstate": mdstate' not in render:
    bad("EditableDiv 未渲染 data-mdstate 属性")
if render.count('mdstate: "edit".to_string()') != 1:
    bad("mdsrc 调用点传 edit 应恰 1 处")
# 状态值域负对照：只许 render/edit 两值
vals = set(re.findall(r'"data-mdstate":\s*"(\w+)"', render)) | set(re.findall(r'mdstate:\s*"(\w+)"', render))
if not vals <= {"render", "edit"}:
    bad(f"data-mdstate 值域外溢：{sorted(vals)}")
# 回编辑接线单点：进入函数 + 键盘口 + 列表组合并进入，各须定义+双接线
for t in ("fn enter_md_source(", "fn md_enter_key(", "fn merged_list_enter("):
    if t not in render:
        bad(f"回编辑接线缺失：{t}")
if render.count("enter_md_source(") < 3:
    bad("enter_md_source 接线不全（定义 + 单块点击 + 单块键盘）")
if render.count("merged_list_enter(") < 3:
    bad("merged_list_enter 接线不全（定义 + 组点击 + 组键盘）")
# 呈现面不发提交（负对照）：提交触发（mdDone）归状态机，
# render 面只置 MdEdit 进入、不代行提交
if "mdDone" in render:
    bad("render.rs 出现 mdDone（呈现面越界发提交）")
# CSS：编辑态分界三件 + 公式热区光标
m = re.search(r"\.editor-body \.md-src \{([^}]*)\}", css)
if not m:
    bad("editor.css 缺 .md-src 编辑态规则")
else:
    body = m.group(1)
    if "var(--fill-subtle)" not in body or "var(--border-color)" not in body:
        bad(".md-src 未走既有令牌（fill-subtle/border-color）")
    if "#" in body:
        bad(".md-src 含裸色值（须走令牌）")
    # 代码块编辑态多行口径（丙线裁决对齐）：编辑态不得带
    # 单行约束，源码须可多行续写
    if "nowrap" in body or "white-space" in body:
        bad(".md-src 带单行约束（违代码编辑态多行口径）")
for t in (".editor-body .md-hit:focus-visible", ".editor-body .md-hit .math-inline"):
    if t not in css:
        bad(f"editor.css 双态呈现缺失：{t}")
# 骨架弱化（套用批 §2.8④）：.md-skel 走 MD 域次级色令牌、禁裸色
ms = re.search(r"\.editor-body \.md-src \.md-skel \{([^}]*)\}", css)
if not ms:
    bad("editor.css 缺 .md-skel 骨架弱化规则")
else:
    if "var(--md-text-muted)" not in ms.group(1) or "#" in ms.group(1):
        bad(".md-skel 未走 --md-text-muted 令牌或含裸色")
# 选区浮条呈现（套用批入口②）：玻璃条 + 按钮两规则在位
for t in (".md-apply-bar {", ".md-apply-btn {"):
    if t not in css:
        bad(f"editor.css 套用浮条规则缺失：{t}")
# 键盘进入不被劫（2026-12-06 双态合流批）：editor.js keydown
# 入口须对 .md-hit 热区放行归 Dioxus onkeydown，防选区回落
# 把回车劫给上一编辑段。
editor_js = (web / "src/editor/js/editor.js").read_text(encoding="utf-8")
if "closest('.md-hit')) return" not in editor_js:
    bad("editor.js 缺 .md-hit 键盘放行守卫（渲染态键盘进入会被选区回落劫持）")
# 探针在位 + 登记
if not (root / "tests/probe_md_bistate.mjs").exists():
    bad("probe_md_bistate 未建")
run_all = (root / "tests/run_all_tests.sh").read_text(encoding="utf-8")
if "probe_md_bistate" not in run_all:
    bad("probe_md_bistate 未登记 run_all")
if not fail:
    print("✓ §84 MD 双态呈现：两态标记单点（render×2/edit×1、值域负对照）/ 进入单点双接线（点击+键盘）/ 呈现面不发提交 / 编辑态令牌分界（裸色负对照）+ 多行口径（单行约束负对照）/ 公式热区同规 / 骨架弱化令牌（.md-skel）/ 套用浮条呈现 / 探针登记")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "---"
if [ $FAIL -eq 0 ]; then
  echo "VERIFY RUSTWEB ALL PASS"
else
  echo "VERIFY RUSTWEB FAILED"
fi
exit $FAIL

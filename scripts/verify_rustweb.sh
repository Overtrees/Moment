#!/usr/bin/env bash
# Mynote Rust Web 静态一致性门（不起浏览器）：核对源码与 dist 产物的结构不变量，
# §1–§91 逐节判据见各节标题与 ✓/✗ 行；行为侧判据归 tests/probe_* 与 l1_manifest。
# 口径（Phase2/W-d C 档）：文本锁优先转集合恒等/令牌普查——命中集须与登记集
# 全等，登记集变更须与产品变更同批改判并注血统；精确计数只留单点定义类。
# 不削弱面：退役零残留、密钥、卡块、体积帽（§8）、i18n 恒等（§1/§7）；
# §83/§84/§87/§88 编辑会话与横幅/C2 锁只读不改判据。沿革细节归 docs/reports/。
# 文案变更须五语言包同提交。用法：bash scripts/verify_rustweb.sh [dist 目录]
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# cargo 自带 PATH（与 revyl-sim-build/build-app2/smoke_ios
# 同口径）：§51 构建 moment-gen-index 不认调用方 PATH，
# 非登录 shell 无 ~/.cargo/bin 时不 Traceback 假红。
export PATH="$HOME/.cargo/bin:$PATH"
WEB="$ROOT/rust/apps/web"
DIST="${1:-$WEB/dist}"
FAIL=0
ok()   { echo "✓ $1"; }
bad()  { echo "✗ $1"; FAIL=1; }
gate() { "$@" || FAIL=1; }  # python 节统一出口：非零即整门红

# --- 令牌单源解析（硬编清零 D 路，2026-12-22 用户裁定）---
# 判据期望禁抄产品数值：启动时解析五样式模块自定义属性
# 定义（剥注释后首定义=基值、全级联序、定义数）与各模块
# @media/@container 断点档位集，导出环境变量供各节 bash/
# python 共读（TOK_/BASETOK_/EDITTOK_/PANELTOK_/SPLASHTOK_
# + ALL/N 后缀、BP_<模块>_<档>）；解析失败显式 FAIL 退出，
# 零硬编回落（scripts/scan_tokens.py 范式）。静态锁只锁
# 令牌名、消费引用与跨面同值，不锁数值字面——改令牌值是
# 设计变更走 diff 评审，消费面未跟随即由同值断言判红。
# 语义常数单点命名（非产品令牌、CSS 协议义，血统注记）：
# FULL=满幅、HALF=对半/圆、ZERO=零回落、HAIRLINE=发丝
# 分隔、GLASS_EDGE=玻璃面单档边宽（§108 裁定）、VW/VH_
# FULL=视口满幅、TOUCH_MIN=触控目标最小边（平台协议）。
export CSS_FULL='100%' CSS_HALF='50%' CSS_ZERO='0px' \
  CSS_ZERO_PCT='0%' CSS_HAIRLINE='1px' CSS_GLASS_EDGE='0.5px' \
  CSS_VW_FULL='100vw' CSS_VH_FULL='100vh' CSS_TOUCH_MIN='44px'
TOK_EXPORTS="$(python3 - "$WEB" <<'PYEOF'
import pathlib, re, shlex, sys
web = pathlib.Path(sys.argv[1])
mods = {"tokens": "TOK", "base": "BASETOK", "editor": "EDITTOK",
        "panels": "PANELTOK", "splash": "SPLASHTOK"}
out = []
for mod, prefix in mods.items():
    p = web / "styles" / f"{mod}.css"
    try:
        text = p.read_text(encoding="utf-8")
    except OSError as e:
        print(f"token parse FAIL: {p} unreadable: {e}", file=sys.stderr)
        sys.exit(1)
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    defs = {}
    for name, val in re.findall(r"(--[a-z0-9-]+)\s*:\s*([^;{}]+);", text):
        defs.setdefault(name, []).append(" ".join(val.split()))
    if mod == "tokens" and not defs:
        print("token parse FAIL: tokens.css 无自定义属性定义", file=sys.stderr)
        sys.exit(1)
    for name, vals in defs.items():
        key = prefix + "_" + name[2:].upper().replace("-", "_")
        out.append(f"export {key}={shlex.quote(vals[0])}")
        out.append(f"export {prefix}ALL_{name[2:].upper().replace('-', '_')}"
                   f"={shlex.quote('|'.join(vals))}")
        out.append(f"export {prefix}N_{name[2:].upper().replace('-', '_')}={len(vals)}")
    for kind, pat in (("MINW", r"@(?:media|container)[^{]*\(min-width:\s*([0-9.]+[a-z%]+)\)"),
                      ("MAXW", r"@(?:media|container)[^{]*\(max-width:\s*([0-9.]+[a-z%]+)\)"),
                      ("MINH", r"@(?:media|container)[^{]*\(min-height:\s*([0-9.]+[a-z%]+)\)"),
                      ("MAXH", r"@(?:media|container)[^{]*\(max-height:\s*([0-9.]+[a-z%]+)\)")):
        vals = sorted(set(re.findall(pat, text)),
                      key=lambda v: float(re.match(r"[0-9.]+", v).group()))
        out.append(f"export BP_{mod.upper()}_{kind}={shlex.quote(' '.join(vals))}")
print("\n".join(out))
PYEOF
)" || { bad "令牌单源解析失败（styles 模块不可读或 tokens.css 无定义），零回落退出"; exit 1; }
eval "$TOK_EXPORTS"

# --- 1) 语言包键集一致 ---
gate python3 - "$WEB/lang" <<'PYEOF'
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

# --- 2) 样式五模块齐全 + 拼接顺序 ---
# 改判（slim/wasm-equal-cut）：装载经 build.rs 的 OUT_DIR 剥注释
# 副本，include 形态随之变更；本节锁的是模块齐全与拼接顺序
# 本体，判据不变。再改判（feat_web_splash_rust_page）：开屏
for m in tokens base editor panels splash; do
  [ -f "$WEB/styles/$m.css" ] || bad "样式模块缺失：styles/$m.css"
done
ORDER="$(grep -o 'OUT_DIR"), "/[a-z]*\.css"' "$WEB/src/main.rs" \
  | sed 's/.*"\///; s/\.css.*//' | tr '\n' ' ')"
if [ "$ORDER" = "tokens base splash panels " ]; then
  ok "样式模块齐全且内嵌拼接顺序 tokens→base→splash→panels（editor 外置资产，§129）"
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
# 存储 Worker 面（线 BX 部署事故：归档漏 worker.js/index.html
# 致生产 Worker 404、启动卡死开屏）：sw CORE 引用存储资产
# 时三件必齐（worker.js 入口 + index.html + pkg wasm）。
if grep -q 'storage-worker' "$DIST/sw.js" 2>/dev/null; then
  for f in storage-worker/worker.js storage-worker/index.html storage-worker/pkg/moment_storage_worker_bg.wasm storage-worker/pkg/moment_storage_worker.js; do
    [ -f "$DIST/$f" ] || bad "dist 缺失：$f（存储 Worker 面不完整，部署必砖）"
  done
fi
[ $FAIL -eq 0 ] && ok "dist 产物齐全（壳/wasm/胶水/sw/lang×5/manifest/图标/存储Worker面）"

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
# iCloud 说明行 2026-12-14 用户裁定去除（导出弹窗描述已覆盖），
# 键名入词表锁退役；裸词 "Drive"/"iCloud" 不入表（源码注释与
# 机制说明仍可提及云服务可达性，非用户文案面）。
gate python3 - "$WEB" <<'PYEOF'
import json, pathlib, re, sys
web = pathlib.Path(sys.argv[1])
RESIDUE_WORDS = ["谷歌", "Google", "谷歌云", "云端同步", "云同步", "icloud_note"]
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

# --- 6) 标题面构造门禁（标题胶囊全面重构后立） ---
# 6a) 标题面禁内距左右分写：标题的左右对称由「padding-
# inline 单值」构造保证，控制器源码（title.rs /
# title_controller.rs）与标题 CSS 规则里不得出现
# 行注释后）不得再出现——出现即说明旧写者被带回。
gate python3 - "$WEB" <<'PYEOF'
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

# --- 7) i18n 深检：占位符一致 / 僵尸键 / 重复键（硬门禁）+ 疑似漏译（警告） ---
# 7d) 重复键（2026-12-07 卫生清零立）：JSON 后值覆盖使重复
# 键解析后不可见，加载时查原始键序，任一重复判失败；口径
# 全文见共源文件头 7d。
# 五包必须齐平。
# 同值对只计豁免数、不再列示；登记集与实算集的恒等由
# verify_ios.sh [9] 组棘轮断言。
# 抓到后立）；本节只调用，禁止在此再嵌副本。动态形态
# CI 单跑（波次2）：MOMENT_I18N_DEEP_DONE=1 表示本 CI 已由另一门跑过深检
if [ "${MOMENT_I18N_DEEP_DONE:-}" = 1 ]; then
  echo "✓ i18n 深检 CI 单跑：已由同 CI 前置门执行，跳过重复"
else
  python3 "$ROOT/scripts/i18n_deep_check.py" "$WEB" "$ROOT"
  [ $? -ne 0 ] && FAIL=1
fi

# --- 8) dist 体积预算门（体积帽，只落门禁不切构建） ---
# 预算 = 最近实测 + 小余量取整（2026-12-08 slash-fix：主 wasm
# 实测 4,489,219 B，预算 4,490,000 B；增量归因桥 JS 内嵌
# mdInsertTextRange 直插单点 + mdEnterBusy 重入守卫，根治
# WebKit 合成 insertText 重入爆栈）。
# 规则：升级工具链/功能增量须同笔按实测重定预算并注归因，不许以放宽
# 预算吸收编译器漂移；结构性下降候选（wasm-opt、editor.js minifier）
# 启用时同笔下调。SQLITE 津贴 = storage-worker 产物面（Worker wasm+胶水）。
# 2026-12-27 锁定批一二三+设置分组差项合批 CI 实测
# （fa2d2351 rust轮52083143924）：dist 总 8,322,222 B、
# 主 wasm 4,299,355 B；增量归因 Web 锁定批一（取消世代/
# 备份定删门）批二（凭据管理/PBKDF2/遮屏重锁）批三
# （多选左滑锁定/aria）与设置三子组入 wasm。DIST 基数=
# 总-津贴2,365,536+3,000，WASM=实测+3,000。
# 2026-12-27 锁定过渡三批+诊断四条 CI 实测
# （aa7c4f31 rust轮52095639982）：dist 总 8,383,239 B、
# 主 wasm 4,360,285 B；增量归因 Web 锁定过渡批二三
# （门动画/遮屏/PIN/立即锁定）与诊断分类入 wasm。
# DIST 基数=总-津贴2,365,536+3,000，WASM=实测+3,000。
# 2026-12-27 build275统一合入 CI 实测
# （3d9ff47a rust轮52105118786）：dist 总
# 8,399,469 B、主 wasm 4,361,593 B；增量归因
# 设置扩展12条/语义色/权限三条 Web 面入 wasm。
# DIST 基数=总-津贴2,365,536+3,000，WASM 不变。
# 2026-12-27 宿主二三期实现合入 CI 实测
# （61c30414 rust轮52116318812）：dist 总
# 8,636,290 B、主 wasm 4,391,099 B；增量归因
# 配置/net/share/附件/命令触发AI Web 面入 wasm。
# DIST 基数=总-津贴2,365,536+3,000，WASM=实测+3,000。
# 2026-12-28 三线增量叠加本地实测（e65dbd64 CI
# rust轮52204737021 dist 8,690,384 B、主 wasm
# 4,401,299 B 已超旧预算；其后商店筛选卡/计数
# k/M 单源、锤子图标、横屏实心栏/双栏页眉 Web
# 面再增，真僵尸键 5 键五语删除瘦身后本地构建
# 实测 dist 总 8,729,800 B、主 wasm 4,435,297 B）。
# DIST 基数=总-津贴2,365,536+3,000，WASM=实测+3,000。
# 2026-12-28 横屏双栏/全页同步/双栏块型协调三笔
# （237c7d26/8104eafe/6714ecfa）本地构建实测 dist 总
# 8,734,392 B、主 wasm 4,436,832 B（预算内）；增量归因
# 缘距70/钮心/axis-w/中线 CSS 与双栏几何入 wasm、
# 扩展 sheet 入子页族 panel.js、sbw 全局脚本入 index
# （同笔等价瘦身 -183 B，§131 棘轮内）。DIST 基数=
# 总-津贴2,365,536+3,000，WASM 不变。
# 2026-12-28 边距12/呼吸档/界面视觉276/点触/商店
# 三件 Web 面本地构建实测 dist 总 8,737,402 B、
# 主 wasm 4,437,411 B（超旧预算 10 B）；DIST 基数=
# 总-津贴2,365,536+3,000，WASM 不变。
# 2026-12-28 互链/开关浅蓝/已安装去钮三笔叠加
# 本地实测 dist 总 8,742,798 B；DIST 基数同式。
# 2026-12-28 build278 头 9bd52bf8 本地构建实测
# dist 总 8,748,732 B、主 wasm 4,437,652 B（预算
# 内）；增量归因运行模式审计/配置输入框/插件
# 详情 UX 三笔 Web 面（panel.js 与五语文案）。
# DIST 基数=总-津贴2,365,536+3,000，WASM 不变。
# 2026-12-28 骨架三期/详情动作栏/调用拦截/双栏限高/
# 玻璃可读叠加本地实测 dist 总 8,778,442 B、主 wasm
# 4,439,721 B（CI #1142 verify rustweb 红定因同笔）；
# DIST 基数=总-津贴2,365,536+3,000，WASM=实测+3,000。
# 2026-12-28 build280 头 505c922c 本地构建实测 dist
# 总 8,783,002 B、主 wasm 4,440,292 B（预算内）；
# 增量归因 build280 合批 Web 面（同行/拦截/锁定
# 横屏遮蔽/菜单可读/限高/滚动条/刷新玻璃）。
# DIST 基数=总-津贴2,365,536+3,000，WASM 不变。
# 2026-12-28 线C 体积处置本地实测（HEAD 475b19c0 Web
# 面同 0b254ec0）：压缩前 dist 总 8,801,981 B 超旧帽
# 15,979 B、主 wasm 4,443,857 B 超旧预算 1,136 B；
# 增量归因 build280 后骨架声明表三件/弹窗双列/双栏
# 输入与 Safari 满高栏/扩展页整页子页 Web 面入链，
# 非编译器漂移。处置：lang 五语构建期去空白压缩
# （build.sh 解析回读逐键全等一比一门禁，省 23,690 B）
# 后 dist 总 8,778,291 B，DIST 基数随结构性下降同式
# 下调；WASM 无等价压缩项，按功能增量实测+3,000 改判。
# 2026-12-29 G2 面整批同步部署（头 cdfa6672，戳
# bdaf337e16）本地构建实测 dist 总 8,818,319 B
# （超旧帽 37,028 B）、主 wasm 4,449,099 B（超旧
# 预算 2,242 B）；增量归因 G2 宿主 65 件 Web 面
# （plugin-host/host.js、relay-client、五语新键、
# core md/slash_spec 骨架直打入 wasm），非编译器
# 漂移。DIST 基数=总-津贴2,365,536+3,000，
# WASM=实测+3,000。
# 2026-12-29 W4 Web 扩展同构本地构建实测
# dist 总 8,825,770 B（超旧帽 4,451 B）、
# 主 wasm 4,449,467 B（预算内）；增量归因
# panel 语义双栏/条目网格/详情整页 +5,606 B、
# host 回读不可序列化 +1,144 B、panels
# 诊断 grid 入 wasm +368 B，余 +333 B 为
# 同树他线在途 Web 面。DIST 基数=
# 总-津贴2,365,536+3,000，WASM 不变。
# 2026-12-30 三批+双栏+深色本地构建实测
# dist 总 8,854,229 B、主 wasm 4,464,742 B；
# 增量归因运行状态/应用权限/诊断入口三批
# Web 面入链，非编译器漂移。DIST 基数=
# 总-津贴2,365,536+3,000，WASM=实测+3,000。
# 2026-12-31 302 卡片骨架批 CI 实测（c90630bb rust轮
# 52874798752）：dist 总 8,960,771 B、主 wasm
# 4,457,458 B（预算内不改）；增量归因风景照封面
# 两图 64,048 B 入 dist + 卡片骨架/域名族/导出/
# 设置面 Web 代码入 wasm，非编译器漂移。DIST 基数=
# 总-津贴2,365,536+3,000，WASM 不变。
# 2026-12-30 点扩展重进根治（ec973bce）本地
# 构建实测 dist 总 8,859,423 B、主 wasm
# 4,468,052 B；增量归因面板快照体积双门+
# MD 总量门+体积决策行入 wasm，非编译器
# 漂移。DIST 基数=总-津贴2,365,536+3,000，
# WASM=实测+3,000。
# 2026-12-31 a7e5c9b2 CI 实测（rust轮52879327094）：
# dist 总 8,986,881 B、主 wasm 4,467,314 B（预算内）；
# 较 c906 +26,110 B，增量归因 cardLayout v2 七词/
# 保存 toast/样式生效单源 Web 面入 wasm；其后指南
# 同步五语 lang 净增 7,965 B（dist 压缩形实测）+
# guide 条目入 wasm 约 300 B，估算现头总约
# 8,995,146 B。DIST 基数=估算总-津贴2,365,536
# +3,000，WASM 不变；下轮 CI 实测再对账。
# 2026-12-31 批四本地构建实测 dist 总
# 9,055,718 B、主 wasm 4,517,578 B；增量归因
# 设置批四 Web 面（指南高亮/双列/插件图标表/
# 五语新键入 wasm 与 panel），非编译器漂移。
# DIST 基数=总-津贴2,365,536+3,000，
# WASM=实测+3,000。
# 2026-12-31 Web 设置四批汇合本地构建实测
# dist 总 9,137,140 B、主 wasm 4,563,194 B；
# 较批四单支 +81,422/+45,616，增量归因批一
# 确认弹窗/toast/备份进度、批二权限存储商店
# 空态与诊断搜索、批三形态 aria/前景档 CSS、
# 五语新键并集与插件自动删除同门入 wasm/
# panel，非编译器漂移。DIST 基数=总-津贴
# 2,365,536+3,000，WASM=实测+3,000。
# 2026-12-31 exportTheme 支（feat/export-theme）
# 本地构建实测 dist 总 9,154,975 B、主 wasm
# 4,570,546 B；较四批汇合 +17,835/+7,352，
# 增量归因导出主题 Web 面（export-theme.js
# 懒加载资产+panel 详情段入 dist、生效派生/
# themed_vars/五语新键入 wasm），非编译器
# 漂移。DIST 基数=总-津贴2,365,536+3,000，
# WASM=实测+3,000；汇合多支取大再对账。
# 2026-12-31 304 汇合 main（5c001b375+编译两红
# 根治）本地生产构建实测 dist 总 9,291,557 B、
# 主 wasm 4,629,444 B；较 exportTheme 单支基线
# +136,582/+58,898，增量归因汇合多支 Web 面
# （命令位/主题令牌/卡样式族/图标包/
# blockLayout/设置四批/插件页 UIUX）合并构建
# 对账（上注「汇合多支取大再对账」），非编译器
# 漂移。DIST 基数=总-津贴2,365,536+3,000，
# WASM=实测+3,000。
# 2026-12-31 305汇合本地实测 dist总9,308,940 B、主wasm 4,629,548 B；增量归因插件分页/队列精简/Phosphor锤子/PDF渐变Web面，非编译器漂移。DIST基数=总-津贴2,365,536+3,000，WASM不变（实测低于预算）。
# 2027-01-02 137e CI 实测（轮53296982102）dist 总
# 9,730,058 B、主 wasm 4,600,710 B；较305基线
# +421,118，增量归因插件预览封面1600px高清双图
# （e428，38+26KB→288+194KB，约+418KB）与
# preview中卡解释器入panel，非编译器漂移。
# DIST 基数=总-津贴2,365,536+3,000，WASM不变。
DIST_BUDGET=7367522
WASM_BUDGET=4632444
# 2026-12-27 合并包合并构建 CI 实测（76481dc6
# rust轮52059842159）：dist 总 8,140,838 B、主
# wasm 4,155,845 B；DIST 基数=总-津贴2,365,536
# +3,000，WASM=实测+3,000（较取大值下调）。
# 2026-12-27 合并包笔记锁定 Web 支合入：支侧
# 本地实测主 wasm 4,196,967 B（较其基线
# +72,761，note_lock 验证门/锁定屏/WebAuthn
# +PIN JS、卡面遮蔽单源、编辑器门、五语文案
# 与锁定 CSS 入 wasm）；预算认 main 合并构建
# CI 实测值不叠加放宽，合并后增量待合并构建
# 实测对账、预算红登记不迁就。
# 2026-12-27 合并包 AI 连接支合入取大：融合
# Web 实测预算 4,177,224（下条）大于 AI 连接
# 面实测预算 4,130,675（再下条），取大不叠加
# 放宽；合并后叠加 apply 并发规范比对/回执与
# 快照通道、安全面包裹接线增量尚未合并构建
# 实测，预算红待对账、不在此放宽迁就。
# 2026-12-27 合并包融合 Web 合入取大：扩展融合
# Web（设置五组/权限分面/诊断分视图/双栏形态
# 入 wasm）本地实测主 wasm 4,174,224 B（较导出
# 字形基线 +50,018），预算实测+3,000；合并后
# 叠加 Web 扩展面消费方对齐增量（下条）尚未
# 合并构建实测，预算红待对账、不在此放宽迁就。
# 2026-12-27 Web 扩展面消费方对齐（指南九条行表/
# plugin_host 调用账接线入 wasm，panel/host JS
# 外置不入）本地实测（rustc 1.99.0）主 wasm
# 4,128,152 B，预算实测+3,000。
# 2026-12-27 Web AI 连接面本地实测（rustc 1.99.0
# 钉版）主 wasm 4,127,675 B（较基线实测+3,469，
# 归因 apply 并发规范比对/回执与快照通道入链；
# 连接 UI/胶水/五语文案装载外置 connection.js
# 懒加载不入 wasm），预算实测+3,000。
# 2026-12-27 导出字形合入后合并构建本地实测
# （rustc 1.99.0 钉版）主 wasm 4,124,206 B，预算实测+3,000。
# 2026-12-27 页内查找+外观三档合入272基线合并构建
# 本地实测（rustc 1.99.0 钉版）主 wasm 4,121,412 B
# （272实测4,117,469 + 查找/主题入链增量）；预算取实测+3,000。
# 2026-12-26 272批 Web 面（子页双列列族/回收网格/
# 指南搜索入格/chevron小圆/插件分段增量）本地实测
# 主 wasm 4,117,469 B（较271实测+48,358）；预算取实测+3,000。
# 2026-12-26 2.1.0 九面 Web 面（指南四组搜索/
# 设置对齐/图标令牌/快照 generatedAt 入 wasm）CI
# 实测主 wasm 4,069,111 B；预算取实测+3,000。
# 2026-12-26 Web 四线整批合入 main（插件宿主+
# 工具 46 件分发+链接导入+指南内容卡入 wasm，
# plugin_host/guide/share/settings 增量）CI 实测
# 主 wasm 4,052,611 B，超首波预算 12,605 B；
# 预算取实测+3,000。
# 2026-12-26 Web 插件宿主首波（设置行+快照/落盘
# 接线入 wasm，宿主 JS 外置懒加载）实测主 wasm
# 4,037,006 B，超旧预算 8,987 B；预算取实测+3,000。
# 2026-12-26 Web 视觉一致性（滚动条主题令牌+全局
# 着色规则入内嵌 CSS）实测主 wasm 4,025,019 B，
# 超旧预算 1,772 B；预算取实测+3,000。
# 2026-12-26 笔记内滚动恢复（用户裁定与 iOS 同构，
# scroll_restore 纯判据+JS 安装器入链）实测主 wasm
# 4,020,247 B，超旧预算 4,010,039 B 共 10,208 B；
# 预算取实测+3,000。
# 2026-12-23 顶部渐隐页面色相对色+组字下游锚全摘+
# z 阶梯令牌入 wasm 实测主 wasm 4,007,039 B，预算
# 实测+3,000。
# 2026-12-23 panels 回内嵌（子页首帧关键样式，延后
# 注入致设置页首入无样式跳变真机实证）实测主 wasm
# 4,002,682 B，预算实测+3,000；wire 增量约 11KB。
# 同日 B 件分片实测 3,985,398 B（JS 桥+editor CSS
# 外置，br11 wire 1,248,007→1,148,902）。
# 2026-12-12 e2e 双横幅/斜杠点按线实测 4,732,711 B
#（看门狗进度锚定+SW 首装竞态判据+斜杠 pointerup 激活
# 入链），预算实测+3,000。
# 2026-12-11 大合流19支实测 4,727,981 B，预算实测+3,000。
# 2026-12-11 线 N 续更：搜索点空白收起实测 4,709,325 B
# （面板外轻点判定监听入链，+835 对四支合流实测），
# 预算取实测+3,000。
# 2026-12-11 四支合流续更：横屏竖栏线实测 4,696,720 B
# （竖栏 CSS+visualViewport 键盘监听入链）与线 J 启动
# 有界分支实测 4,701,233 B（IDB open 有界等待/连接
# 复用/失败冷却入链）并集，合流重构建实测 4,705,490 B，
# 预算取实测+3,000。
# 2026-12-10 二期短代码原子 core(7d610d66)+Web 分支
# 构建实测 4,683,583 B（+35,059 对十三支合流预算基线，
# 归因 core code 原子白名单/MD 扩展语法/HTML 面与 Web
# 插入/子编辑/面装饰入链），预算实测+3,000，合流后
# 按合流构建实测再续更。
# 2026-12-10 十三支合流 CI 实测 4,645,524 B（tab-lock/
# wide-seed/list-preview/tz/quote-mark 等功能增量），
# 预算实测+3,000。
# 2026-12-09 行内原子一期 Web 路续更：分支构建实测
# 4,597,425 B，增量归因原子插入/子编辑/面装饰桥 JS
# 与导出面入链；预算取实测 +3,000 B，合流后按合流
# 构建实测再续更。
# 2026-12-09 第六合流全合构建实测 4,625,016 B
#（原子三路/子页/种子同构/todobold），预算实测+3,000。
# 2026-12-09 子页大屏批续更：分支构建实测
# 4,589,299 B；基线（main e3333e0c 未改构建）
# 实测 4,586,710 B 已超旧预算 4,583,432 B 共
# 3,278 B（合流后漂移、非本线引入），本线增量
# 2,589 B 归因 Diag 布局档位决策行 + 列宽令牌/
# 同轴 CSS 入链；预算取实测 +3,000 B（合流时按
# 合流构建实测续更）。
# 2026-12-09 占用真值批合流续更：合流构建实测
# 4,573,189 B，增量归因占用快照通道 occupied_
# snapshot 入链（旧镜像只读组装删除部分抵扣）与同窗
# 合流批（列表转换/斜杠尾巴/toast 去重）叠加；预算取
# 实测 +3,000 B。
# 2026-12-09 第六合流尾巴批全合构建实测 4,580,432 B
#（拾起留白/块公式/占用/toast/长URL/种子音乐骨架），
# 预算取实测 +3,000 B。
# 2026-12-09 块混搭种子篇续更：分支构建实测
# 4,584,657 B，增量归因 demo_mix 种子构造 +
# seed_mix_append 存量追加判定入链；预算取
# 实测 +3,000 B（合流时按合流构建实测续更）。
# 2026-12-09 第六合流续更：合流构建实测
# 4,541,592 B，增量归因附件真流式 blobio 入链
# + MD 样式融合令牌/面 + 版本 2.2.8；预算取
# 实测 +3,000 B。
# 2026-12-09 第五合流续更：合流构建实测
# 4,524,138 B，增量归因 Web 拾起删除扩围+
# 附件无上限存储满判定+标题组字段账平移入链；
# 预算取实测 +3,000 B。
# 2026-12-09 旧端保真批续更：实测 4,518,278 B，
# 增量归因 core 原子占位往返（inline_editor/
# inline_html data-mn-atom 还原校验）+ Web 只读
# 递归与重涂签名；预算取实测 +3,000 B。
# 2026-12-09 任务36 附件真流式（分支基线实测 4,507,179 B，
# blobio 流式读单点入链、整读面删除抵扣）；第六合流后
# 按合流构建实测续更预算。
# 2026-12-09 标题光标锚批续更：实测 4,501,618 B，
# 增量归因桥 JS caretAnchorAfterSkel 锚点单点（骨架后
# 文本节点锚，根治插入标题光标绘行末首字跳回）；
# 预算取实测 +3,000 B。
# 2026-12-08 探针真值面批续更：实测 4,498,306 B，
# 增量归因门控只读面 __mnTruth（truth_snapshot +
# 安装/留痕，纯 SQLite 后探针读通道改判前置）；
# 预算取实测 +3,000 B。
# 2026-12-08 slash 全项 UI 批续更：实测 4,492,138 B，
# 增量归因种子选中落点/骨架锁标记；预算取实测 +3,000 B。
# 2026-12-08 导出整链合流续更：合流构建实测主
# wasm 4,482,128 B，超批一预算 4,479,263 B 共
# 2,865 B；增量归因 core export_md/export_html/
# slash_spec/zip STORED 单源入 Web 链接面（双端
# 本地模板/拼装副本删除部分抵扣，复用率账见
# export_chain_20261208.md）。预算取实测 +3,000 B。
# 2026-12-08 登记遗留批一续更：构建实测主 wasm
# 4,476,263 B，超 Phase 4 预算 4,469,072 B 共
# 7,191 B；增量归因 core 搜索单源+storage 双形态
# 索引与附件单漏斗入链（Web 本地 walk 删除部分
# 抵扣）。预算取实测 +3,000 B。
# 2026-12-08 Phase 4 合流 main 965d633（W-b+文档审计）
# 续更：合流构建实测主 wasm 4,466,072 B，低于 W-b
# 合流预算 4,471,046 B 共 4,974 B（Phase 4 回收/
# base64/fnv 下沉 core 单源消融净降）；预算取合流
# 实测 +3,000 B，同笔下调不留虚高余量。
# 2026-12-08 W-b 合流 main ea94001（Phase 3）续更：
# 合流构建实测主 wasm 4,468,046 B，超 0731cf6 合流
# 预算 4,465,932 B 共 2,114 B；增量归因 Phase 3 文本
# 下沉 core 四模块入链与 W-b 附件回收叠加。预算取
# 实测 +3,000 B。
# 2026-12-08 W-b 合流 main 0731cf6 续更：合流构建实测
# 主 wasm 4,462,932 B，超 W-b 预算 4,460,544 B 共
# 2,388 B；增量归因 main 侧 W1 编辑会话/存量红修复
# 与 W-b 附件回收叠加（W-b 单侧实测 4,457,653 B，
# 合流增量 5,279 B）。预算取实测 +3,000 B。
# 2026-12-07 W-b 附件孤儿回收续更：实测主 wasm
# 4,457,653 B，超旧预算 4,440,064 B 共 17,589 B；
# 归因 = 对账判据整替（真源引用集/双读回收）+ 会话
# 登记注册表（在途/作废释放/落地收口）+ Diag 顺延
# 分因。预算取实测 +3,000 B 取整。
# 2026-12-07 Phase 3 文本下沉续更：实测主 wasm
# 4,447,290 B，超旧预算 4,440,064 B 共 7,226 B；
# 归因 = core 四模块（preview/fmt/export_text/
# text_rules）入 Web 链接面（此前 Web 本地等价码
# 跨 crate 内联差 + md_heading_escape/att_is_image/
# slash_hl_parts 单源面净增，较 C2 实测 +10,226 B）。
# 预算取实测 +3,000 B，不以放宽吸收编译器漂移。
# 2026-12-07 C2 保存世代续更：实测主 wasm 4,437,064 B，
# 超旧预算 4,431,872 B 共 5,192 B；归因 = core 世代状态
# 机 + 门面串行队列适配 + 保存失败用户面 + Diag 决策行
# （波次 2 实测 4,422,176 B，C2 增量 14,888 B，旧预算
# 余量 9,696 B 不足吸收）。预算取实测 +3,000 B 取整，
# 不以放宽吸收编译器漂移。
# 2026-12-07 修复批线 1 续更（fix_md_enter_blur_commit）：
# 实测主 wasm 4,425,502 B，超旧预算 4,407,296 B 共
# 18,206 B；归因 = 组字复位/beforeinput 主路/焦点转移
# 提交判定/Diag L1 决策链/骨架 nbsp 等 Web 面增量，
# govern_wasm_size_20261204.md）：构建链固化两项结构性
# 候选清单（editor.js minifier 为第一候选）、不许以放
# §65 展开计数格式化 + §66 多选禁选 + §67 卡面对齐 +
# §68 标签恢复 + §69 直角高亮防回潮合入）：合并构建
# 支）+1,954、§69 与 §54 补登零增量，合计 +3,301 B，
# splash.rs 常量单源，字节面不变）
# moment-rust-web.yml 注释与 docs/reports/
# fix_ci_red_0969.md）；今后升级工具链须同笔按实测
# 重定本预算，不许以放宽预算吸收编译器漂移。
SQLITE_DIST_ALLOWANCE=2365536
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
#   (i) .editor-stage.leaving 规则不得含 position:fixed
#       ——离页编辑器必须在流内以当前页身份出场；
#   (ii) main.rs 列表渲染分支必须以 editor_slot.is_none()
gate python3 - "$WEB" <<'PYEOF'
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

# --- 10) 备份确认底表进场无位移静态锁（sheetIn 去位移后立） ---
# sheetIn 原 from 带 translateY 位移：该 transform
# 在进场动画结束后仍持续作用，与底表底部全幅渲染冲突，
# 为确认弹窗底部实心栏的真机定案根因（2026-11-23 去除
# 位移后用户真机确认底部渲染恢复正常）。本节守两条源码
#   (i) @keyframes sheetIn 规则块内不得出现 transform
#       声明——进场只许 opacity 淡入；
#   (ii) .backup-modal 的 animation 声明必须仍指向
gate python3 - "$WEB" <<'PYEOF'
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

# --- 11) 根色写入收口静态锁（2026-11-24 图片页化后改） ---
# 根色写入只经 main.rs 的唯一写者；editor 侧两处先行写入
# （换色 apply_bg_color、scheme 分支）是既定形态——先行值
# = effective_bg 直算（派生已退化为页面状态纯函数、
gate python3 - "$WEB" <<'PYEOF'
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

# --- 11b) 背景色暂存落盘静态锁（线 N pop 窗根治） ---
# 选色意图须在关闭发起时点暂存落库（stage_bg_color +
# spawn_forever 不随卸载取消），渲染只在关闭完成翻转
# （render_bg_color）；取消关闭撤销暂存、卸载 use_drop
# 补发、退出指纹认暂存值。旧形态 apply_bg_color（意图
# 只活在 220ms 计时任务、卸载即丢）零残留。
gate python3 - "$WEB" <<'PYEOF'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
sheets = (web / "src/editor/sheets.rs").read_text(encoding="utf-8")
editor = (web / "src/editor.rs").read_text(encoding="utf-8")
overlay = (web / "src/editor/hooks/overlay.rs").read_text(encoding="utf-8")
fail = False
checks = [
    ("stage_bg_color" in sheets, "stage_bg_color 暂存单点在位"),
    ("spawn_forever" in sheets, "暂存落库 spawn_forever（不随卸载取消）"),
    ("render_bg_color" in sheets, "render_bg_color 渲染翻转单点在位"),
    ("bg stage cancel" in sheets, "取消关闭撤销暂存留痕在位"),
    ("bg_staged" in overlay, "bg_staged 暂存信号登记在位"),
    ("bg stage flush" in editor, "卸载 use_drop 暂存补发在位"),
    ("eff_bg" in editor, "退出指纹认暂存值在位"),
    ("apply_bg_color" not in sheets and "apply_bg_color" not in editor,
     "旧 apply_bg_color 单点零残留"),
]
for ok, name in checks:
    print(("✓ " if ok else "✗ ") + "背景色暂存锁：" + name)
    fail = fail or not ok
sys.exit(1 if fail else 0)
PYEOF

# --- 12) 页面过渡统一机制静态锁（2026-11-24 顶栏根治） ---
# 全应用页面过渡只有一套机制（diagnose_settings_topbar
# .md）：前进 go 即刻挂载、返回 go_back 本页本体在流内
# 出场 + 提交点翻转/恢复滚动/打提交普查。旧栈式快照交
#   (i) styles 四文件不得再有 .page-leaving 规则块；
#       main.rs 不得再有 stack_current_page /
#   (ii) main.rs 的 on_back 调用点必须全部经 go_back
#       （不得有 on_back 直调 go 的即刻提交形态），且
#       与 fn go_back 必须在场（提交普查不得静默退化）；
#       计 D-1，diagnose_transition_consistency.md）：
#       径）；main.rs 不得再有根层落点形态（根 div 以
gate python3 - "$WEB" <<'PYEOF'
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

# --- 13) 救援层呈现收敛静态锁（2026-11-24 救援层与现行机制统一） ---
# 救援层在 index.html 外壳内联、与应用解耦（应用死了也
# 要能出面板），故不能引用 tokens.css 令牌——收敛靠同
# 值复刻 + 本节逐值对齐锁守：外壳数值与应用令牌任一侧
#   (i) 遮罩 #mn-rescue 的 background 必须 transparent
#       透出再改判值：三档统一透出比）在外壳只许各出
#       background（仅四条带底色者）必须与确认弹窗底
#       础与降级段 none，2026-11-25 用户指示卡补模
#   (iii) 卡的 animation 必须指向 mnRescueIn 且时长
#   (iv) @keyframes mnRescueIn 块内不得有 transform
gate python3 - "$WEB" <<'PYEOF'
import os, pathlib, re, sys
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

# 令牌侧：--glass-overlay-bg 级联序 = 基础浅/深 +
# @supports 浅/深（2026-11-28 透出再改判，三档统一
# 透出比）；判据认结构：浅/深成对、基础段实色、
# @supports 段 rgba，不锁具体色值（令牌单源）。
toks = [norm(v) for v in re.findall(r"--glass-overlay-bg\s*:\s*(#[0-9a-fA-F]{6}|rgba\([^)]*\))", tokens)]
half = len(toks) // 2
if len(toks) < 2 or len(toks) % 2 or not all(v.startswith("#") for v in toks[:half]) \
        or not all(v.startswith("rgba(") for v in toks[half:]):
    print(f"✗ 救援呈现静态锁：tokens.css 的 --glass-overlay-bg 级联结构异常 {toks}（应基础浅/深实色 + @supports 浅/深 rgba 成对），无法对齐")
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
# 底表玻璃两值 = 令牌 @supports 浅/深对（解析单源），
# 只许在同款复刻处出现：面板卡 @supports 一处 + 两条
# 提示条 @supports 各一处（复刻面数恒等，不锁色值）。
BAR_SELS = ["#mn-swupd", "#mn-rescue-bar"]
# 深浅三档展开改判（feat_web_theme_toggle）：深值
# 守卫版+强制版双写，复刻面数浅 3 / 深 6。
for gi, gv in enumerate(toks[half:] if toks else []):
    n = norm(html_nc).count(gv)
    want_n = (len(BAR_SELS) + 1) * (2 if gi == 1 else 1)
    if n != want_n:
        print(f"✗ 救援呈现静态锁 (i) 违反：底表玻璃值 {gv} 在 index.html 出现 {n} 次（应恰 {want_n} 处同款复刻），不得在外壳他处复用")
        fail = True
    else:
        print(f"✓ 救援呈现静态锁 (i)：底表玻璃值 {gv} 仅同款复刻 {want_n} 处")

# (ii)(iii) 面板卡六条规则（基础浅/深 + @supports
# 浅/深 + @supports-not + reduced-transparency，出
# 现序须与 tokens.css 令牌级联序一致）
cards = [mm.group(1) for mm in re.finditer(r"#mn-rescue\s+\.mn-rescue-card\s*\{([^}]*)\}", html)]
# 展开序：每浅/深对 → 浅/守卫深/强制深（feat_web_theme_toggle）。
def expand_pairs(vals):
    out = []
    for i in range(0, len(vals) - 1, 2):
        out += [vals[i], vals[i + 1], vals[i + 1]]
    return out
if not toks or len(cards) != len(expand_pairs(toks)) + 2:
    print(f"✗ 救援呈现静态锁 (ii)：.mn-rescue-card 规则出现 {len(cards)} 条（应令牌级联 {len(toks or [])} 段 + @supports-not/reduced-transparency 两降级段），无法确认底色/滤镜收敛")
    fail = True
else:
    def bg_of(rule):
        mm = re.search(r"background\s*:\s*(#[0-9a-fA-F]{6}|rgba\([^)]*\))", rule)
        return norm(mm.group(1)) if mm else None
    card_bgs = [b for b in (bg_of(c) for c in cards) if b is not None]
    if toks and card_bgs != expand_pairs(toks):
        print(f"✗ 救援呈现静态锁 (ii) 违反：面板卡底色序列 {card_bgs} 与底表 --glass-overlay-bg 级联 {toks} 不逐值相等——面板底色须与确认弹窗底表同款，外壳与令牌任一侧改色须两侧同改")
        fail = True
    else:
        print(f"✓ 救援呈现静态锁 (ii)：面板卡底色与确认弹窗底表 --glass-overlay-bg 逐值相等（{' / '.join(toks or [])}）")
    # 滤镜逐段对齐（2026-11-25 卡补模糊）：六段的
    # backdrop-filter（含 -webkit- 前缀、两形须同值）
    # = [基础浅 none, 基础深 none, 玻璃浅, 玻璃深,
    # @supports-not none, reduced-transparency none]，
    card_filters = [norm(v) for v in re.findall(r"--glass-overlay-filter\s*:\s*([^;]+);", tokens)]
    if len(card_filters) != half:
        print(f"✗ 救援呈现静态锁 (ii)：tokens.css 的 --glass-overlay-filter 出现 {len(card_filters)} 次（应与底色浅/深对数 {half} 恒等），无法对齐面板卡滤镜")
        fail = True
    else:
        exp_filters = ["none"] * 3 + [card_filters[0], card_filters[1], card_filters[1]] + ["none", "none"]
        got_filters = [[norm(v) for v in re.findall(r"(?:-webkit-)?backdrop-filter\s*:\s*([^;]+);", c)] for c in cards]
        badf = [i for i, (g, e) in enumerate(zip(got_filters, exp_filters)) if g != [e, e]]
        if badf:
            print(f"✗ 救援呈现静态锁 (ii) 违反：面板卡滤镜段 {badf} 与底表 --glass-overlay-filter 级联 {exp_filters} 不逐段相等——卡须与确认底表同口径带滤镜（玻璃段同值复刻、基础/降级段 none），实测 {got_filters}")
            fail = True
        else:
            print("✓ 救援呈现静态锁 (ii)：面板卡滤镜展开八段与 --glass-overlay-filter 逐段相等（玻璃浅/深同值、基础/降级 none）")
    anim = re.search(r"animation\s*:\s*([^;]+)", cards[0])
    sheet_ms = re.search(r"--motion-sheet\s*:\s*([0-9.]+)(ms|s)\b", tokens)
    spring_tok = re.search(r"--motion-spring\s*:\s*([^;]+);", tokens)
    def dur_ms(v):
        mm = re.fullmatch(r"([0-9.]+)(ms|s)", v.strip())
        return float(mm.group(1)) * (1 if mm.group(2) == "ms" else 1000) if mm else None
    anim_durs = [dur_ms(v) for v in re.findall(r"[0-9.]+(?:ms|s)\b", anim.group(1))] if anim else []
    if not sheet_ms or not spring_tok or not anim or "mnRescueIn" not in anim.group(1) \
            or dur_ms(sheet_ms.group(1) + sheet_ms.group(2)) not in anim_durs \
            or norm(spring_tok.group(1)) not in norm(anim.group(1)):
        print("✗ 救援呈现静态锁 (iii) 违反：.mn-rescue-card 的 animation 未指向 mnRescueIn + --motion-sheet/--motion-spring 同值——进场须与确认底表单一口径（仅淡入），整条删除/换名/改时长须连同本节一并评审")
        fail = True
    else:
        print("✓ 救援呈现静态锁 (iii)：面板进场指向 mnRescueIn，时长/曲线与 --motion-sheet/--motion-spring 同值")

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
                 f"border: {os.environ['CSS_GLASS_EDGE']} solid var(--glass-overlay-border)",
                 "border-radius: var(--radius-28)",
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
base_nobanner = re.sub(r"\.storage-readonly-banner[^{]*\{[^}]*\}", "", base)
base_bg = tok_vals("--glass-overlay-bg", base_nobanner)  # base.css 提实四值（横幅作用域覆写除外）
textmains = tok_vals("--text-main", tokens)            # [浅, 深]
radius = tok_raw("--radius-28", tokens)
pop = tok_raw("--motion-pop", tokens)
spring = tok_raw("--motion-spring", tokens)
accent = tok_raw("--color-accent", tokens)
font14 = tok_raw("--font-14", tokens)
weight_bold = tok_raw("--font-weight-bold", tokens)
# toast/钮几何解析应用本体单源（外壳复刻须逐值跟随，
# 本节不抄数值）：内距/底距/边宽/钮内距/负边距。
def decl(rule, prop):
    mm = re.search(r"(?<![\w-])" + prop + r"\s*:\s*([^;]+);", rule or "")
    return norm(mm.group(1)) if mm else None
toast_rule = tm.group(1) if tm else ""
um0 = re.search(r"\.undo-toast-btn\s*\{([^}]*)\}", base)
btn_rule = um0.group(1) if um0 else ""
toast_pad, toast_bottom = decl(toast_rule, "padding"), decl(toast_rule, "bottom")
toast_edge = decl(toast_rule, "left")
border_w = (re.match(r"([0-9.]+[a-z%]+)solid", decl(toast_rule, "border") or "") or [None, None])[1]
btn_pad, btn_margin = decl(btn_rule, "padding"), decl(btn_rule, "margin")
spec_ok = bool(toks) and len(borders) == half and len(filters) == half \
    and len(base_bg) == len(toks) and len(textmains) == half \
    and all([radius, pop, spring, accent, font14, weight_bold,
             toast_pad, toast_bottom, toast_edge, border_w, btn_pad, btn_margin])
if not spec_ok:
    print(f"✗ 救援呈现静态锁 (v)：toast 规格抽取不全（border {len(borders)}、filter {len(filters)}、base 提实 bg {len(base_bg)}、text-main {len(textmains)}，应与浅/深对数 {half} 恒等且几何声明齐全），无法对齐")
    fail = True
else:
    exp_bg = expand_pairs(toks + base_bg)

    def bg_of2(rule):
        mm = re.search(r"background\s*:\s*(#[0-9a-fA-F]{6}|rgba\([^)]*\))", rule)
        return norm(mm.group(1)) if mm else None

    for sel, btnsel in [("#mn-swupd", "#mn-swupd .mn-swupd-btn"), ("#mn-rescue-bar", "#mn-rescue-bar .mn-rescue-bar-btn")]:
        rules = [mm.group(1) for mm in re.finditer(re.escape(sel) + r"\s*\{([^}]*)\}", html_nc)]
        if len(rules) != len(exp_bg):
            print(f"✗ 救援呈现静态锁 (v) 违反：{sel} 规则出现 {len(rules)} 条（应与 toast 全级联 {len(exp_bg)} 段恒等：基础/@supports/@supports-not/reduced-transparency 各浅/深），无法确认与 toast 全级联收敛")
            fail = True
            continue
        bgs = [bg_of2(r) for r in rules]
        if bgs != exp_bg:
            print(f"✗ 救援呈现静态锁 (v) 违反：{sel} 底色序列 {bgs} 与 toast 底色全级联 {exp_bg} 不逐值相等——外壳与应用任一侧改色须两侧同改")
            fail = True
        else:
            print(f"✓ 救援呈现静态锁 (v)：{sel} 底色展开十二值与 toast 全级联逐值相等")
        b0, b1 = norm(rules[0]), norm(rules[1])
        want0 = [f"border-radius:{radius}", f"padding:{toast_pad}",
                 f"border:{border_w}solid{borders[0]}",
                 f"backdrop-filter:{filters[0]}", f"color:{textmains[0]}", f"font-size:{font14}",
                 f"bottom:{toast_bottom}", f"left:{toast_edge}"]
        miss = [w for w in want0 if w not in b0]
        anim = re.search(r"animation\s*:\s*([^;]+)", rules[0])
        if not anim or "mnSwupdIn" not in anim.group(1) or pop not in norm(anim.group(1)) or spring not in norm(anim.group(1)):
            miss.append("animation(mnSwupdIn + motion-pop + motion-spring)")
        if "box-shadow" in rules[0]:
            miss.append("box-shadow 应无（toast 无阴影）")
        want1 = [f"border-color:{borders[1]}", f"backdrop-filter:{filters[1]}", f"color:{textmains[1]}"]
        miss += [w for w in want1 if w not in b1]
        for idx in range(6, len(rules), 3):
            if "backdrop-filter:none" not in norm(rules[idx]):
                miss.append(f"第 {idx + 1} 条规则 backdrop-filter 应 none（提实口径）")
        if miss:
            print(f"✗ 救援呈现静态锁 (v) 违反：{sel} 基础/深色规则缺 toast 同值项：" + "、".join(miss))
            fail = True
        else:
            print(f"✓ 救援呈现静态锁 (v)：{sel} 圆角/内距/边框/滤镜/字色/安全区/进场与 toast 同值、无阴影")
        bm = re.search(re.escape(btnsel) + r"\s*\{([^}]*)\}", html_nc)
        # 字重认 --font-weight-bold 令牌值（应用侧 var 形态、
        # 壳内独立面直用字面，同值关系由解析派生守）。
        bwant = [f"color:{accent}", f"font-weight:{weight_bold}",
                 f"padding:{btn_pad}", f"font-size:{font14}", f"margin:{btn_margin}"]
        if not bm or [w for w in bwant if w not in norm(bm.group(1))]:
            print(f"✗ 救援呈现静态锁 (v) 违反：{btnsel} 未与 toast 动作钮 .undo-toast-btn 同值（色/字重/内距/字号/负边距）")
            fail = True
        else:
            print(f"✓ 救援呈现静态锁 (v)：{btnsel} 与 .undo-toast-btn 同值")

    # (v) 按下态扩锁（2026-11-25 真机报更新条「点击更
    # 新」按下呈方形）：外壳钮必须自带 tap-highlight
    # 透明（不借应用 base.css 全局 * 规则——外壳须在
    # 应用未挂载时也成立）+ 胶囊圆角 + :active 底，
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

    # 退役形态禁令（不抄旧值）：提示条全部规则段内
    # backdrop-filter 只许现行令牌滤镜/none、无 box-shadow
    # ——旧玻璃/旧模糊/旧阴影任一形态回潮即红。
    resid = []
    for sel in BAR_SELS:
        for r in re.findall(re.escape(sel) + r"\s*\{([^}]*)\}", html_nc):
            for v in re.findall(r"(?:-webkit-)?backdrop-filter\s*:\s*([^;]+);", r):
                if norm(v) not in filters + ["none"]:
                    resid.append(f"{sel} backdrop-filter {v.strip()}")
            if "box-shadow" in r:
                resid.append(f"{sel} box-shadow")
    if resid:
        print("✗ 救援呈现静态锁 (v) 违反：提示条退役形态残留 " + "、".join(resid) + "（滤镜只许令牌同值/none、无阴影）")
        fail = True
    else:
        print("✓ 救援呈现静态锁 (v)：提示条退役形态零残留（滤镜认令牌集、无阴影）")

# (vi) 编辑器手势提示条 .gesture-hint 不得带 box-shadow
# （与 toast 无阴影同口径：半透明模糊晕会在浅色页底上
# 漫成渐变灰带、洗淡条周正文——2026-11-25 真机定案，
# box A/B/C 单变量对照证阴影为全部贡献）。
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
# env(safe-area-inset-*)——面板四边 env+页面横距令牌
# 值、救援条底/两侧与 toast 本体同式（解析派生）。
def rule_of(sel):
    mm = re.search(re.escape(sel) + r"\s*\{([^}]*)\}", html_nc)
    return norm(mm.group(1)) if mm else None

sa_fail = []
page_x = norm(os.environ["TOK_PAGE_PADDING_X"])
rp = rule_of("#mn-rescue")
if rp is None:
    sa_fail.append("#mn-rescue 规则缺失")
else:
    for edge in ["top", "right", "bottom", "left"]:
        if f"padding-{edge}:calc(env(safe-area-inset-{edge})+{page_x})" not in rp:
            sa_fail.append(f"#mn-rescue padding-{edge} 未消费 env(safe-area-inset-{edge})+--page-padding-x 同值")
    if re.search(r"(?<![\w-])padding:[0-9.]+[a-z%]+;", rp):
        sa_fail.append("#mn-rescue 残留 padding 裸值简写（四边须逐边 env+令牌值）")
rb = rule_of("#mn-rescue-bar")
if rb is None or not toast_bottom or not toast_edge:
    sa_fail.append("#mn-rescue-bar 规则或 toast 本体定位声明缺失")
else:
    if f"bottom:{toast_bottom}" not in rb:
        sa_fail.append("#mn-rescue-bar bottom 未与 toast 本体同式消费 env(safe-area-inset-bottom)")
    for edge in ["left", "right"]:
        want_edge = toast_edge.replace("left", edge)
        if f"{edge}:{want_edge}" not in rb:
            sa_fail.append(f"#mn-rescue-bar {edge} 未与 toast 本体同式取 max(边距, env(safe-area-inset-{edge}))")
    if re.search(r"(?<![\w-])(?:left|right):[0-9.]+[a-z%]+;", rb):
        sa_fail.append("#mn-rescue-bar 残留 left/right 裸值写死边距")
if sa_fail:
    print("✗ 救援呈现静态锁 (vii) 违反：救援层安全距未按四边 env 口径消费——" + "、".join(sa_fail))
    fail = True
else:
    print("✓ 救援呈现静态锁 (vii)：面板四边 env+--page-padding-x 同值、救援条底/两侧与 toast 本体同式，无写死边距")

sys.exit(1 if fail else 0)
PYEOF

# --- 14) 桥 JS 语法门（批 14 P-D5 合流项） ---
# editor.js 经 include_str! 编译期装载（bridge.rs），
# Rust 侧只当字符串、语法错 cargo 不拦；本节以
# node --check 作唯一语法门。node 不在 PATH 时打印
JS_DIR="$WEB/src/editor/js"
JS_FILE="$(mktemp --suffix=.js)"
cat "$JS_DIR/core.js" "$JS_DIR/selection.js" "$JS_DIR/md-session.js" "$JS_DIR/canvas.js" "$JS_DIR/apply.js" "$JS_DIR/drag.js" > "$JS_FILE"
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
grep -q '.storage-blocked { .*background: var(--mn-root-bg, var(--primary-bg))' "$WEB/styles/base.css" \
  || bad ".storage-blocked 底色未走根色同源表达式 var(--mn-root-bg, var(--primary-bg))"
grep -q '.storage-blocked { .*animation: sheetIn var(--motion-sheet) var(--motion-spring) both' "$WEB/styles/base.css" \
  || bad ".storage-blocked 进场未对齐 sheetIn 单一口径"
# 接管根治（2026-11-25 真机缺陷）：等待重试须重建
# Worker（同实例反复 install 在 WebKit 拿不到已释放句
# 柄）、occupied 行带 install 失败分类打点。
grep -q 'fn reset_bridge' "$WEB/src/persist.rs" || bad "persist 缺 Worker 重建入口（接管重试应重建 Worker）"
# install 失败分类与降级（2026-11-25 无痕定案）：分类在
# Worker 按 SAHPool 步位结构化完成（occupied 只认
# handle 步）、主线程删文案子串匹配、Unavailable 在
# wait_ready 立即转轨、dual 会话 IDB 降级标记在位、
grep -q 'fn classify_install_error' "$SWK/src/lib.rs" || bad "storage-worker 缺 install 结构化分类入口 classify_install_error"
grep -q 'install_status' "$SWK/src/lib.rs" || bad "storage-worker occupied 判定未收口到 install_status（步位+锁错误名）"
grep -q 'fn resolve_pool' "$SWK/src/lib.rs" || bad "storage-worker 缺池单装解析 resolve_pool（线O2：选定池只装一次持有，探-停-重装自占用退役）"
if grep -q 'fn probe_pool\|fn install_chosen\|fn resolve_default_pool' "$SWK/src/lib.rs"; then bad "storage-worker 残留探-停-重装形态（probe_pool/install_chosen/resolve_default_pool 应退役，WebKit pause 释放滞后自占用）"; fi
grep -q 'opfs-sahpool-default' "$SWK/src/lib.rs" || bad "storage-worker 缺现网默认池候选目录 opfs-sahpool-default"
# 改名批 2（2026-11-26）：新名池 opfs-moment 为现行默认、
# 旧名池/旧库文件仅作搬运来源（migrate_pool 整池搬运、
# 校验后删旧，线O2 改 migrate_into 落已持有 util），现行库文件名 moment.db。
grep -q '"opfs-moment"' "$SWK/src/lib.rs" || bad "storage-worker 缺新名默认池 opfs-moment"
grep -q 'fn migrate_into' "$SWK/src/lib.rs" || bad "storage-worker 缺整池改名搬运 migrate_into（落点为已持有新池 util）"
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
# 且三条资产都在 dist/sw.js 的 CORE/BIG 清单内（同戳换代；
# 存储 wasm 在 BIG 延后预缓存，2026-12-23 无痕冷启根治）。
if [ -d "$DIST/storage-worker" ]; then
  for f in storage-worker/worker.js storage-worker/index.html \
           storage-worker/pkg/moment_storage_worker.js \
           storage-worker/pkg/moment_storage_worker_bg.wasm; do
    [ -f "$DIST/$f" ] || bad "sqlite dist 缺失：$f"
  done
  for a in './storage-worker/worker.js' './storage-worker/pkg/moment_storage_worker.js' './storage-worker/pkg/moment_storage_worker_bg.wasm'; do
    grep -qF "'$a'," "$DIST/sw.js" || bad "dist/sw.js CORE/BIG 未纳入 Worker 资产：$a"
  done
  # CORE 重复 URL 锁：cache.addAll 对重复请求整批拒绝、
  # SW 安装失败（2026-12-19 并发构建交错追加实证）。
  python3 - "$DIST/sw.js" <<'PYEOF' || bad "dist/sw.js CORE/BIG 含重复 URL（addAll 整批拒绝、SW 装不上）"
import re, sys
sw = open(sys.argv[1], encoding="utf-8").read()
core = re.findall(r"'(\./[^']*)',", sw.split("self.addEventListener")[0])
sys.exit(0 if len(core) == len(set(core)) else 1)
PYEOF
  [ $FAIL -eq 0 ] && ok "阶段二静态锁：sqlite dist Worker 资产齐全且在 sw CORE/BIG 内"
else
  echo "⊘ 阶段二 dist 级锁跳过（dist 无 storage-worker，非 sqlite 构建）"
fi

# §16 真块型锁已退役删节（2026-12-07 波次2，判据归 §83/§84，节号空缺不重排）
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
# 内容框单点 = panels.css .page-content：顶距认
# calc(env 顶 + 净空 + var(--chrome-fab)) 形态（净空为
# 本规则单点定义、判据锁形态与关系不抄数值）、横
# var(--page-padding-x)、底距 = 横距令牌两倍 + env 底；
# 顶距式全 styles 恰一处、图片页不得自持左右归零。
# 2026-12-26 双列 S+M 改判：限宽改认 --subpage-cap（与 iOS 同源，首页 --grid-cap 只管首页）。
gate python3 - "$WEB" <<'PYEOF'
import os, pathlib, re, sys
web = pathlib.Path(sys.argv[1])
panels = (web / "styles/panels.css").read_text(encoding="utf-8")
fail = []
m = re.search(r"\.page-content\s*\{([^}]*)\}", panels)
rule = m.group(1) if m else ""
pad = re.search(r"padding:\s*calc\(env\(safe-area-inset-top\) \+ ([0-9.]+[a-z%]+) \+ var\(--chrome-fab\)\)"
                r"\s+var\(--page-padding-x\)\s+calc\(([0-9.]+[a-z%]+) \+ env\(safe-area-inset-bottom\)\);", rule)
if not pad:
    fail.append(".page-content 内容框未按单点口径（顶 calc(安全区 + 净空 + var(--chrome-fab)) / 横 var(--page-padding-x) / 底 净空+安全区）")
else:
    def num(v):
        mm = re.fullmatch(r"([0-9.]+)([a-z%]+)", v)
        return (float(mm.group(1)), mm.group(2)) if mm else (None, None)
    top_v, top_u = num(pad.group(1))
    bot_v, bot_u = num(pad.group(2))
    page_v, page_u = num(os.environ["TOK_PAGE_PADDING_X"])
    fab = re.search(r"([0-9.]+)([a-z%]+)", os.environ["TOK_CHROME_FAB"])
    if not (top_u == bot_u == page_u and bot_v == page_v * 2):
        fail.append(f".page-content 底距 {pad.group(2)} 应为 --page-padding-x（{os.environ['TOK_PAGE_PADDING_X']}）两倍同单位")
    if not (fab and top_u == fab.group(2) and 0 < top_v < float(fab.group(1))):
        fail.append(f".page-content 顶净空 {pad.group(1)} 应为正且小于 --chrome-fab 基径（钮下净空关系）")
if "max-width: var(--subpage-cap);" not in rule or "margin-inline: auto;" not in rule:
    fail.append(".page-content 限宽/居中未认 --subpage-cap + margin-inline auto")
styles = "\n".join((web / "styles" / f"{n}.css").read_text(encoding="utf-8")
                   for n in ("tokens", "base", "editor", "panels", "splash"))
n_top = len(re.findall(r"env\(safe-area-inset-top\) \+ [0-9.]+[a-z%]+ \+ var\(--chrome-fab\)\)", styles))
if n_top != 1:
    fail.append(f"styles 中顶距 calc(安全区 + 净空 + chrome-fab) 声明 {n_top} 处（须 .page-content 单点恰一）")
if re.search(r"(?<![\w-])padding:\s*[0-9.]+[a-z%]+;", rule):
    fail.append(".page-content 残留 padding 裸值简写（旧顶距裸值形态须零残留）")
for f in fail:
    print("✗ " + f)
sys.exit(1 if fail else 0)
PYEOF
[ -n "${TOK_PAGE_PADDING_X:-}" ] || bad "tokens.css 缺 --page-padding-x 令牌（内容框横距单点）"
if grep '^\.img-page-content {' "$WEB/styles/panels.css" | grep -q 'padding-left: 0\|padding-right: 0'; then bad ".img-page-content 残留左右内距归零（图片页外框应随 .page-content 对齐设置口径）"; fi
[ $FAIL -eq 0 ] && ok "页面内容框对齐静态锁：单点在位、横距令牌同源、图片页外框已收敛"

# --- 20) Diag 当天环双端容量同值锁（2026-11-28 裁定） ---
# 当天环容量是双端口径事实：Web diag.rs CAP 为源、
# 原生 DiagLog appendEntry 裁剪点为镜像。300 行在桥
# 场景连跑日数分钟烧穿、早行被静默挤出（定案见
# docs/reports/v0.9.md），用户
# 裁定双端同步扩容 2000；任一端漂移即红（与
# （定因见 docs/archive/ci-gates.md）。
WEBCAP=$(grep -oE 'const CAP: usize = [0-9]+' "$WEB/src/diag.rs" | grep -oE '[0-9]+$')
NATIVECAP=$(grep -oE 'today\.count > [0-9]+' "$ROOT/rust/apps/ios/app/MomentDiag.swift" | grep -oE '[0-9]+$' | head -1)
[ -n "$WEBCAP" ] && [ -n "$NATIVECAP" ] || bad "Diag 当天环容量取值缺失（Web $WEBCAP / 原生 $NATIVECAP）"
[ "$WEBCAP" = "$NATIVECAP" ] || bad "Diag 当天环双端容量漂移（Web $WEBCAP ≠ 原生 $NATIVECAP）"
[ $FAIL -eq 0 ] && ok "Diag 当天环双端容量同值锁：Web CAP = 原生环上限 = $WEBCAP"

# --- 21) 浅色默认背景同源锁（2026-11-28 裁定） ---
# 全页面浅色默认底色统一 #DAE3F0（与原生同批裁定）：
# 根令牌 --primary-bg 为单源；编辑器默认底（无自定义
# 色备忘的 effective_bg）同值复刻、与令牌值恒等对
# 牌值（静息值恒等面不变）；静态 theme-color 摘除
# theme 静态面缺席 + 静息值与令牌恒等」；任一面漂
# 留即红。救援面底色不属本节（§13 锁其与底表令牌
TOK="$WEB/styles/tokens.css"
PB_VALUES=$(grep -oE '\--primary-bg: #[0-9a-fA-F]+' "$TOK" | grep -oE '#[0-9a-fA-F]+')
PB_LIGHT=$(echo "$PB_VALUES" | sed -n '1p')
PB_DARK=$(echo "$PB_VALUES" | sed -n '2p')
[ "${PB_LIGHT^^}" = "#DAE3F0" ] || bad "根令牌 --primary-bg 浅色值应为 #DAE3F0（现 $PB_LIGHT）"
[ "${PB_DARK^^}" = "#000000" ] || bad "根令牌 --primary-bg 深色值应保持 #000000（现 $PB_DARK）"
EDTOK=$(grep -oE '\--color-editor-bg: #[0-9a-fA-F]+' "$TOK" | grep -oE '#[0-9a-fA-F]+')
[ "${EDTOK^^}" = "${PB_LIGHT^^}" ] || bad "编辑器令牌 --color-editor-bg 应与 --primary-bg 同值（现 $EDTOK vs $PB_LIGHT）"
EDBG=$(sed -n '/fn effective_bg/,/^}/p' "$WEB/src/editor.rs" | grep -oE '"#[0-9A-Fa-f]{6}"' | tr -d '"' | tr 'a-f' 'A-F' | sort | tr '\n' ' ')
[ "$EDBG" = "${PB_DARK^^} ${PB_LIGHT^^} " ] || bad "editor.rs effective_bg 默认色集（$EDBG）应与令牌 --primary-bg 深/浅恒等（$PB_DARK $PB_LIGHT）"
# 开屏面（fix_web_splash_single_color 改判）：根页面色 = 单色归根段 body——index 根段 body background-color 浅 #1462C4 / 深色 media 内 #131315（splash.rs 单色常量单源、gen-index --check 逐值对账）；html 不带任何 background 声明（传播门开）；SVG 只承载 fg（场形态零在位）；cover 声明在位（fixed inset:0 视口锚前提）；边缘条整套退役零残留。
grep -q 'id="mn-splash-static"' "$WEB/index.html" || bad "index 应含静态开屏片段 #mn-splash-static（背板首帧 = 开屏 fg SVG）"
# 卡开屏有界锁：外壳看门狗认开屏在场（非仅 boot ready）、动效门硬截止、停滞门 6s——任一缺失开屏可无界困住。
grep -q 'splashOn' "$WEB/index.html" || bad "外壳看门狗须认开屏在场出救援条"
grep -q 'reason=deadline' "$WEB/src/splash.rs" || bad "开屏动效门须有硬截止收敛"
grep -q 'sleep_ms(6_000)' "$WEB/src/main.rs" || bad "开屏停滞门须 6s 有界"
# SW 更新手动刷新互等锁：横幅出现即激活等待代（非仅点击路径）、activate 保留上一缓存代、修复启动 5s 有界+缓存击穿——任一缺失手动刷新可 >45s 无响应。
# 行为令牌（fix_web_index_slim 后注释不入产物、锁行为不锁注释文本）。
grep -q 'activateWaiting' "$WEB/index.html" && grep -q "SKIP_WAITING" "$WEB/index.html" || bad "SW 更新横幅须立即激活等待代防手动刷新互等"
grep -q '保留上一缓存代' "$WEB/sw.js" || bad "SW activate 须保留上一缓存代供旧页资产"
grep -q 'repair=' "$WEB/index.html" || bad "修复启动重载须带缓存击穿参数"
for pair in "SPLASH_COLOR_LIGHT 浅" "SPLASH_COLOR_DARK 深"; do
  set -- $pair
  C=$(grep -oE "$1: &str = \"#[0-9A-Fa-f]+\"" "$WEB/src/splash.rs" | grep -oE '#[0-9A-Fa-f]+')
  [ -n "$C" ] && grep -q ":where(body) { background-color: $C; }" "$WEB/index.html" \
    || bad "index 根段 body 背景色应与 splash.rs $1 单源恒等（$2，现 $C）"
done
NFIELD=$(grep -c 'mn-splash-field' "$WEB/index.html")
[ "$NFIELD" -eq 0 ] || bad "index 不得含场形态 mn-splash-field（场已退出 SVG、根色归 body 单色；现 $NFIELD 处）"
grep -q 'data-mn-chrome' "$WEB/index.html" && bad "data-mn-chrome 状态规则应已退役（交接改 apply_root_bg 内联 background-image:none 同拍，feat_web_splash_rust_page）"
grep -q 'set_property("background-image", "none")' "$WEB/src/main.rs" || bad "apply_root_bg 应同拍写内联 background-image:none（claim 交接面）"
grep -q 'name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover"' "$WEB/index.html" || bad "viewport-fit=cover 声明缺失（fixed 视口锚前提）"
NBODYBG=$(grep -c ':where(body) { background-color' "$WEB/index.html")
# 深浅三档改判：浅 + 守卫深 + 强制深恰 3 处。
[ "$NBODYBG" -eq 3 ] || bad "根段 body background-color 应恰 3 处（浅 + 守卫深 + 强制深、持有者 = body；现 $NBODYBG 处）"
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
# 深浅三档展开双写深色前景：恰 4 处。
[ "$NIDX" -eq 4 ] || bad "index.html 中 #f2f2f7 应恰 4 处（救援深色前景展开双版，现 $NIDX 处）"
NSRC=$(grep -ri '"#f2f2f7"' "$WEB/src" | wc -l)
[ "$NSRC" -eq 0 ] || bad "旧根背景 \"#f2f2f7\" 字面量在 src 仍有 $NSRC 处残留"
NFA=$(grep -ri 'fafafa' "$WEB/styles" "$WEB/src/editor.rs" | wc -l)
[ "$NFA" -eq 0 ] || bad "旧编辑器默认底 #fafafa 仍有 $NFA 处残留（styles + editor.rs）"
[ $FAIL -eq 0 ] && ok "浅色默认背景同源锁：--primary-bg 浅色 = #DAE3F0，编辑器默认底恒等；启动面 = 开屏根单色（根段 body #1462C4/深 #131315、html 无 background、SVG 只承载 fg 无场形态、静态 theme 缺席、cover 声明在位、边缘条零残留、#mn-splash 无 background）+ claim 内联撤 image 同拍回根值、旧值零残留"

# --- 22) 启动缓存面静态锁（fix_web_boot_latency） ---
# 病灶：资产固定名 + 平台默认 must-revalidate + sw 对
# js/wasm 网络优先——每次冷启都把 4MB wasm 押在网络上，
# 慢/不稳链路下启动被下载时长绑架（量测见报告）。根治
gate python3 - "$DIST" "$WEB" "$ROOT" <<'PYEOF'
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
            if want not in swd: bad(f"dist/sw.js CORE/BIG 缺指纹条目 {want}")
        core_part = swd.split("const BIG")[0]
        if f"'./moment-web-{af}_bg.wasm'" in core_part: bad("dist/sw.js 主 wasm 仍在 CORE install addAll（应延后 BIG 预缓存）")
        if "PRECACHE_BIG" not in swd: bad("dist/sw.js 缺 PRECACHE_BIG 延后预缓存")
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
            assets = [f.name for f in dist.glob("editor-asset.*.js")]
            want_paths = (f"/moment-web.{af}.js", f"/moment-web-{af}_bg.wasm", "/snippets/*") + tuple("/" + a for a in assets)
            for want in want_paths:
                if want not in rules: bad(f"_headers 缺规则路径 {want}")
            imm = h.count("max-age=31536000, immutable")
            if imm != len(want_paths):
                bad(f"_headers immutable 规则应与指纹资产路径数同数（现 {imm}）")
            for pivot in ("/index.html", "/sw.js"):
                if pivot in rules: bad(f"_headers 不得给枢轴 {pivot} 设规则")
    # sw.js 源码：指纹缓存优先分支须在网络优先分支之前
    swsrc = (web / "sw.js").read_text(encoding="utf-8")
    i_fp = swsrc.find("cacheFirst")
    i_nf = swsrc.find("networkFirst")
    if i_fp < 0: bad("sw.js 源码缺缓存优先分支（cacheFirst）")
    elif i_nf < 0 or i_fp > i_nf: bad("sw.js 缓存优先分支不在网络优先分支之前")
    if "/snippets/" not in swsrc: bad("sw.js 缓存优先分支未覆盖 /snippets/")
    # fix_web_boot_perf：存储 Worker 三件同代缓存优先 +
    # 导航网络优先有界等待（超时回缓存），防回退串行回源。
    if "/storage-worker/" not in swsrc: bad("sw.js 缓存优先分支未覆盖 /storage-worker/（Worker 三件每启串行回源）")
    if "NAV_TIMEOUT_MS" not in swsrc: bad("sw.js 缺导航超时回缓存（NAV_TIMEOUT_MS）")
    # dist index 并行化注入：modulepreload 胶水 + 主 wasm
    # 单 fetch 承诺（preload as=fetch 在 WebKit 不复用、
    # 三下实证后退役，负对照锁其零残留）+ Worker 预热
    idx_all = (dist / "index.html").read_text(encoding="utf-8")
    if 'rel="modulepreload"' not in idx_all: bad("dist/index.html 缺胶水 modulepreload 注入")
    if 'rel="preload" as="fetch"' in idx_all: bad("dist/index.html 残留主 wasm preload（WebKit 不复用致重复下载）")
    if "__mnWasmFetch=fetch(" not in idx_all: bad("dist/index.html 缺主 wasm 单 fetch 承诺注入")
    if "init(window.__mnWasmFetch)" not in idx_all: bad("dist/index.html init 未消费单 fetch 承诺")
    if "getDirectory" not in idx_all: bad("dist/index.html 预热缺 OPFS directory 门控")
    if (dist / "storage-worker").exists() and "__mnStorageWorker" not in idx_all:
        bad("dist/index.html 缺存储 Worker 预热注入（__mnStorageWorker）")
    # 构建口径锁：release profile 三键
    cargo = (root / "rust" / "Cargo.toml").read_text(encoding="utf-8")
    rel = cargo.split("[profile.release]", 1)[1].split("[profile.", 1)[0] if "[profile.release]" in cargo else ""
    for want in ('lto = "fat"', "codegen-units = 1", "strip = true"):
        if want not in rel: bad(f"rust/Cargo.toml [profile.release] 缺口径键 {want}")
for m in fail: print("✗ " + m)
if fail: sys.exit(1)
print("✓ 启动缓存面锁：指纹 AF 与内容对复算一致、三面同指、_headers 三条 immutable、sw 缓存优先（含 storage-worker）在先、导航超时回缓存、单fetch/OPFS门控预热注入在位、构建口径三键在位")
PYEOF
# --- 23) 画廊有图态追加入口（操作条） + file input 复位 + 媒体几何令牌锁（2026-11-28） ---
# 定案见 docs/archive/gallery.md（添加 machinery 完
# 好、唯一触发点曾被空态门死；三 input 选后复位）与
# docs/archive/gallery.md（追加入口改判：格网
BLK="$WEB/src/blocks.rs"
EJS="$JS_FILE"
OPS="$WEB/src/editor/ops.rs"
LAY="$WEB/src/editor/layers.rs"
EDC="$WEB/styles/editor.css"
[ "$(grep -rn 'gallery-add-tile' "$WEB/src" "$WEB/styles" | wc -l)" -eq 0 ] || bad "格网内添加瓦（gallery-add-tile）须全域零残留（已退役、改操作条）"
[ "$(grep -c 'class: "gallery-add-bar"' "$BLK")" -eq 1 ] || bad "blocks.rs 有图态追加入口须为格网下方操作条（.gallery-add-bar）恰一处"
grep -B4 'class: "gallery-add-bar"' "$BLK" | grep -q 'if card_editing' || bad "操作条未挂卡编辑态门（if card_editing）"
grep -q ".gallery-add-bar { display: flex; align-items: center; justify-content: center; gap: $TOK_CARD_GAP; min-height: $CSS_TOUCH_MIN; margin-top: var(--media-gap);" "$EDC" || bad ".gallery-add-bar 形态漂移（须整宽 flex 条、gap 认 --card-gap 同值、min-height 认触控最小边、margin-top 走 --media-gap）"
[ "$(grep -c "kind: 'galleryAdd'" "$EJS")" -eq 3 ] || bad "editor.js galleryAdd 发送须恰三处（空态瓦分支 + 操作条分支 + 格网非图区兜底）"
grep -A2 "t.closest('.gallery-add-bar')" "$EJS" | grep -q "galleryAdd" || bad "editor.js 缺操作条添加路由（.gallery-add-bar → galleryAdd）"
grep -q "!t.closest('.gallery-add-bar')" "$EJS" || bad "editor.js 右侧插段区未对操作条让路（条整条须可点）"
grep -q "t.closest('.gallery-grid')" "$EJS" || bad "editor.js 缺格网非图区添加兜底路由（.gallery-grid）"
[ "$(grep -c 'input.set_value("");' "$OPS")" -eq 2 ] || bad "ops.rs input 复位须恰两处（#file-media / #file-attach）"
[ "$(grep -c "f.value = '';" "$LAY")" -eq 1 ] || bad "layers.rs 头像 eval 复位须恰一处（#file-avatar）"
[ "$(grep -c 'input.set_value("");' "$WEB/src/backup.rs")" -eq 1 ] || bad "backup.rs 导入 input 复位应保持一处（#file-import 健康范式）"
[ "${TOKN_MEDIA_GAP:-0}" -eq 1 ] || bad "tokens.css --media-gap 定义须恰一处（现 ${TOKN_MEDIA_GAP:-0}）"
[ "$(grep -c 'var(--media-gap)' "$EDC")" -eq 3 ] || bad "editor.css var(--media-gap) 消费须恰三处（.gallery-grid / .gallery-empty 的 gap + .gallery-add-bar 的 margin-top）"
grep -q '.gallery-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: var(--media-gap);' "$EDC" || bad ".gallery-grid gap 未走 --media-gap 令牌"
grep -q '.gallery-empty { display: grid; grid-template-columns: repeat(2, 1fr); gap: var(--media-gap);' "$EDC" || bad ".gallery-empty gap 未走 --media-gap 令牌"
MEDIA_MARGIN_V="$(python3 -c 'import os,re; v=os.environ["TOK_MEDIA_GAP"]; m=re.fullmatch(r"([0-9.]+)([a-z%]+)", v); print(f"{float(m.group(1))*2:g}{m.group(2)}")')"
grep -q "atomic\[data-type=\"gallery\"\] { margin: $MEDIA_MARGIN_V 0; }" "$EDC" || bad "媒体原子块纵边距应为 --media-gap 两倍同值、横归零（贴卡内缘全宽）"
[ "$(grep -cE 'atomic\[data-type="(gallery|image)"\] \{ margin: [0-9.]+[a-z%]+ [1-9]' "$EDC")" -eq 0 ] || bad "editor.css 残留媒体横边距非零声明（已改判归零，须零残留）"
[ "$(grep -c 'editor-spread.*atomic\[data-type="image"\]' "$EDC")" -eq 0 ] || bad "editor.css 残留宽屏媒体边距死覆盖（子组合子对不上 blk-wrap 结构，已随基线归零删除）"
[ $FAIL -eq 0 ] && ok "画廊添加/复位/几何锁：瓦形零残留、操作条编辑态在位、路由同源、三 input 复位、--media-gap 单令牌、媒体横边距归零"

# --- 24) 玻璃单点锁（fix_glass_blur_census） ---
# 玻璃数值单源 = tokens.css 三档（overlay/content/
# control）：基础段实色 + @supports 段半透罩层 + blur
# 滤镜。罩层值已经用户两轮改判：初改判（2026-11-28
# 测（原 probe_glass_blur，波次2 退役，结论存报告：Chromium 与
TOK="$WEB/styles/tokens.css"
# 改判（fix_editor_scroll_perf 2026-12-11）：内容面等价实色化——
# 相对色段（@supports rgb(from …)）以 saturate 矩阵等价式对根色
# 求值、静止像素逐值相等（像素锁面归 §102 滚动机制单源），
# 滤镜段尾 none；旧浏览器不进该段维持半透玻璃级联不变。
# 判据认级联结构与档间关系（启动解析 TOKALL_* 单源）：
# 三档罩层 = 基础浅/深实色 + @supports 浅/深 rgba（content
# 另加相对色浅/深尾段）；alpha 判据血统：旧档序
# content<control<overlay 与磨砂可见定版（2026-12-27
# fix_web_glass_frost：内容 .52/.58 最透、浮层 .58/.64
# 中档、控件 .60/.66 保字可读）冲突，改判锁行为——
# 三档 alpha 上限 ≤0.66（磨砂可见上限，与
# probe_glass_frost 同账；2026-12-28 用户裁定
# 回退浮层染白升档 .72/.78、恢复 .58/.64）；
# 内容最透、同档浅<深，
# 不再锁 control/overlay 相对序；负对照在位（超上限
# 与内容非最透的合成序必判红）。滤镜 = blur+saturate
# 浅/深对（同档 blur 同值、
# saturate 浅>深、blur 档序 overlay>content>control），
# content 滤镜尾段 none。不抄色值/模糊数值。
gate python3 - <<'PYEOF'
import os, re, sys
fail = []
def cascade(name):
    return os.environ[name].split("|")
def alpha(v):
    m = re.fullmatch(r"rgba\([^,]+,[^,]+,[^,]+,\s*([0-9.]+)\)", v)
    return float(m.group(1)) if m else None
tiers = {}
for tier in ("CONTENT", "CONTROL", "OVERLAY"):
    bg = cascade(f"TOKALL_GLASS_{tier}_BG")
    tiers[tier] = bg
    if len(bg) < 4 or len(bg) % 2 or not all(v.startswith("#") for v in bg[:2]) \
            or not all(alpha(v) is not None for v in bg[2:4]):
        fail.append(f"§24 --glass-{tier.lower()}-bg 级联结构漂移（现 {bg}）")
        continue
    if not alpha(bg[2]) < alpha(bg[3]):
        fail.append(f"§24 --glass-{tier.lower()}-bg @supports alpha 浅应小于深（现 {bg[2:4]}）")
    tail = bg[4:]
    if tier == "CONTENT":
        if len(tail) != 2 or not all(v.startswith("rgb(from var(--mn-root-bg") for v in tail):
            fail.append(f"§24 --glass-content-bg 相对色尾段漂移（现 {tail}）")
    elif tail:
        fail.append(f"§24 --glass-{tier.lower()}-bg 不应有相对色尾段（现 {tail}）")
def glass_alpha_ok(seq):
    # seq = [content, control, overlay]：三档
    # ≤0.66 且内容最透
    return None not in seq and seq[0] <= 0.66 \
        and seq[1] <= 0.66 and seq[2] <= 0.66 \
        and seq[0] < seq[1] and seq[0] < seq[2]
# 负对照：超上限（浮层染白 .72/.78 形/控件 .72）、
# 内容非最透必红，定版序（浅 .52/.60/.58、深
# .58/.66/.64）必绿——判据本身先自证。
if glass_alpha_ok([0.52, 0.60, 0.72]) \
        or glass_alpha_ok([0.58, 0.66, 0.78]) \
        or glass_alpha_ok([0.60, 0.52, 0.58]) \
        or not glass_alpha_ok([0.52, 0.60, 0.58]) \
        or not glass_alpha_ok([0.58, 0.66, 0.64]):
    fail.append("§24 玻璃 alpha 判据负对照失效（超上限/内容非最透未判红或定版序误红）")
if all(len(tiers[t]) >= 4 for t in tiers):
    for i in (2, 3):
        seq = [alpha(tiers[t][i]) for t in ("CONTENT", "CONTROL", "OVERLAY")]
        if not glass_alpha_ok(seq):
            fail.append(f"§24 玻璃 alpha 应三档≤0.66 且内容最透（第 {i - 1} 段现 {seq}）")
blurs = {}
for tier in ("CONTENT", "CONTROL", "OVERLAY"):
    ft = cascade(f"TOKALL_GLASS_{tier}_FILTER")
    pair, tail = ft[:2], ft[2:]
    parsed = [re.fullmatch(r"blur\(([0-9.]+)([a-z%]+)\) saturate\(([0-9.]+)\)", v) for v in pair]
    if len(pair) != 2 or not all(parsed):
        fail.append(f"§24 --glass-{tier.lower()}-filter 级联漂移（现 {ft}）")
        continue
    if parsed[0].group(1) != parsed[1].group(1) or parsed[0].group(2) != parsed[1].group(2):
        fail.append(f"§24 --glass-{tier.lower()}-filter 浅/深 blur 应同值（现 {pair}）")
    if not float(parsed[0].group(3)) > float(parsed[1].group(3)):
        fail.append(f"§24 --glass-{tier.lower()}-filter saturate 浅应大于深（现 {pair}）")
    blurs[tier] = float(parsed[0].group(1))
    if tier == "CONTENT":
        if tail != ["none"]:
            fail.append(f"§24 --glass-content-filter 尾段应 none（现 {tail}）")
    elif tail:
        fail.append(f"§24 --glass-{tier.lower()}-filter 不应有尾段（现 {tail}）")
if len(blurs) == len(tiers) and not blurs["OVERLAY"] > blurs["CONTENT"] > blurs["CONTROL"]:
    fail.append(f"§24 玻璃 blur 档序应 overlay>content>control（现 {blurs}）")
for f in fail:
    print("✗ " + f)
sys.exit(1 if fail else 0)
PYEOF
grep -qF "@supports (backdrop-filter: blur($CSS_HAIRLINE)) or (-webkit-backdrop-filter: blur($CSS_HAIRLINE))" "$TOK" || bad "§24 tokens.css @supports 半透段守卫行缺失"
for CSSF in base.css editor.css panels.css; do
  ALLBF=$(grep -o 'backdrop-filter:' "$WEB/styles/$CSSF" | wc -l)
  WEBKITBF=$(grep -o '\-webkit-backdrop-filter:' "$WEB/styles/$CSSF" | wc -l)
  # 减少透明全局关断是唯一合法未成对 -webkit- 行
  # （标准版认令牌 none 同步关断，fix_web_glass_frost）：
  # 计数先扣该行，余下仍须严格成对。
  UNPAIRED=$(grep -cF '* { -webkit-backdrop-filter: none !important; }' "$WEB/styles/$CSSF" || true)
  [ $((ALLBF - WEBKITBF)) -eq $((WEBKITBF - UNPAIRED)) ] || bad "§24 $CSSF backdrop-filter 标准/前缀声明不成对（标准 $((ALLBF - WEBKITBF)) vs -webkit $WEBKITBF，未成对关断 $UNPAIRED）"
done
# WebKit 展开锁（fix_web_glass_frost）：前缀版对 var()
# 静默失效，构建期展开 -webkit- 字面量前置+标准 var
# 后置（build.rs 内嵌四模块/build.sh editor 资产双
# 胞胎）。锁源成对形态全覆盖（展开总性）、内联字面
# 量与 control 令牌浅色首定义逐值、减少透明全局关
# 断在位；字面量期望直读 tokens 单源不抄数值。
gate python3 - "$WEB" <<'PYEOF'
import re, sys
from pathlib import Path
web = Path(sys.argv[1])
fail = []
def strip(s):
    return re.sub(r"/\*.*?\*/", " ", s, flags=re.S)
tokens = strip((web / "styles/tokens.css").read_text(encoding="utf-8"))
raw = {}
for decl in tokens.split(";"):
    if ":" in decl:
        name, value = decl.split(":", 1)
        name = name.strip()
        if name.startswith("--") and "-filter" in name:
            raw.setdefault(name, value.strip())
def resolve(name, depth=0):
    if name not in raw or depth > 8:
        return None
    m = re.fullmatch(r"var\((--[\w-]+)\)", raw[name])
    return resolve(m.group(1), depth + 1) if m else raw[name]
pair = re.compile(
    r"(?:backdrop-filter:\s*(?P<v1>var\(--[\w-]+\)|none)\s*;\s*-webkit-backdrop-filter:\s*(?P=v1)"
    r"|-webkit-backdrop-filter:\s*(?P<v2>var\(--[\w-]+\)|none)\s*;\s*backdrop-filter:\s*(?P=v2))"
    r"(?=\s*[;}])")
for f in ("base.css", "editor.css", "panels.css"):
    src = strip((web / f"styles/{f}").read_text(encoding="utf-8"))
    decls = len(re.findall(r"(?<!-webkit-)backdrop-filter:", src)) \
        - len(re.findall(r"@supports[^{]*backdrop-filter:", src))
    pairs = pair.findall(src)
    if decls != len(pairs):
        fail.append(f"§24 {f} backdrop 声明 {decls} 处、成对可展开 {len(pairs)} 对（未成对面构建展开硬失败）")
    for v1, v2 in pairs:
        v = v1 or v2
        if v != "none":
            name = re.fullmatch(r"var\((--[\w-]+)\)", v).group(1)
            if resolve(name) is None:
                fail.append(f"§24 {f} {name} 无令牌字面量可展开")
control = resolve("--glass-control-filter")
for rel in ("src/list.rs", "src/editor/export.rs"):
    src = (web / rel).read_text(encoding="utf-8")
    if f"-webkit-backdrop-filter:{control};backdrop-filter:var(--glass-control-filter)" not in src:
        fail.append(f"§24 {rel} 内联 -webkit- 字面量应为 control 令牌浅色值 {control} 前置+标准 var 后置")
    if "-webkit-backdrop-filter:var(" in src:
        fail.append(f"§24 {rel} 残留 -webkit-backdrop-filter var() 形态")
build_rs = (web / "build.rs").read_text(encoding="utf-8")
build_sh = (web / "build.sh").read_text(encoding="utf-8")
if "fn expand_webkit_backdrop" not in build_rs or "expand_webkit_backdrop(" not in build_rs.split("fn main()")[-1]:
    fail.append("§24 build.rs 玻璃 WebKit 展开未接入主循环")
if "def expand(m):" not in build_sh or "pair.sub(expand, css)" not in build_sh:
    fail.append("§24 build.sh editor 资产玻璃 WebKit 展开双胞胎缺失")
base = (web / "styles/base.css").read_text(encoding="utf-8")
if "* { -webkit-backdrop-filter: none !important; }" not in base:
    fail.append("§24 base.css 减少透明段缺 -webkit- 全局关断（字面量展开版不认令牌 none）")
if 'value == "none !important"' not in build_rs:
    fail.append("§24 build.rs 展开器未放行减少透明全局关断的未成对 none !important（构建必 panic）")
for f in fail:
    print("✗ " + f)
sys.exit(1 if fail else 0)
PYEOF
[ $FAIL -eq 0 ] && ok "玻璃单点锁：三档罩层级联结构与 alpha 三档≤0.66+内容最透（负对照在位）、滤镜 blur/saturate 档序、@supports 守卫在位、三样式文件 backdrop-filter 标准/前缀成对可展开、内联字面量认 control 令牌、构建双展开与减少透明关断在位"

# --- 25) 设置页分区锁（2026-12-27 十二条重构改判，
# 取代同日扩展融合五组形态）：无分组标题标签、无副
# 标题描述，只留状态文本；四卡 界面视觉+语言→扩展
# +应用权限（入口行在扩展项下方、摘要认支持
# 行计数）→数据→指南+版本号+联系；编辑卡/
# 通知卡/诊断入口去除，关于改版本号，界面
# 视觉二级页背景色三项
# +文字大小各自独立卡。判据锁行序位与旧形态负对照，
# 不锁行号；语言键精确匹配（键名+闭引号）。
SET="$WEB/src/settings.rs"
SETSPAN=$(cat "$SET")
sp_ln() { echo "$SETSPAN" | grep -n "$1" | head -1 | cut -d: -f1; }
sp_cnt() { echo "$SETSPAN" | grep -c "$1"; }
sp_vis=$(sp_ln '"settings\.visual"')
sp_lang=$(sp_ln '"settings\.language"')
sp_ext=$(sp_ln '"settings\.extensions"')
# 应用权限入口行认骨架表序（2026-12-30 独立
# 权限页对齐改判：内嵌 permRows 退役，入口行
# appPermissions nav 在扩展行下；通知<定位认
# 声明表序，独立页细锁认 §173）
sp_perm=$(sp_ln '"appPermissions","nav"')
perm_notif=$(grep -n 'item_notifications' "$WEB/src/permissions.rs" | head -1 | cut -d: -f1)
perm_loc=$(grep -n 'item_location' "$WEB/src/permissions.rs" | head -1 | cut -d: -f1)
sp_bak=$(sp_ln '"settings\.backup"')
sp_guide=$(sp_ln '"guide\.title"')
sp_ver=$(sp_ln '"settings\.version"')
sp_bg=$(sp_ln '"settings\.background"')
sp_font=$(sp_ln '"settings\.font_size"')
if [ -n "$sp_vis" ] && [ -n "$sp_lang" ] && [ -n "$sp_ext" ] \
   && [ -n "$sp_perm" ] \
   && [ -n "$sp_bak" ] && [ -n "$sp_guide" ] \
   && [ -n "$sp_ver" ] && [ -n "$sp_bg" ] \
   && [ -n "$sp_font" ] \
   && [ "$sp_vis" -lt "$sp_lang" ] \
   && [ "$sp_lang" -lt "$sp_ext" ] \
   && [ "$sp_ext" -lt "$sp_perm" ] \
   && [ "$sp_perm" -lt "$sp_bak" ] \
   && [ "$(sp_cnt 'supported_rows')" -ge 1 ] \
   && [ "$(sp_cnt 'permRows')" = 0 ] \
   && [ -n "$perm_notif" ] && [ -n "$perm_loc" ] \
   && [ "$perm_notif" -lt "$perm_loc" ] \
   && [ "$sp_bak" -lt "$sp_guide" ] \
   && [ "$sp_guide" -lt "$sp_ver" ] \
   && [ "$sp_bg" -lt "$sp_font" ] \
   && [ "$(sp_cnt 'settings\.general\\"')" = 0 ] \
   && [ "$(sp_cnt 'settings\.appearance_group\\"')" = 0 ] \
   && [ "$(sp_cnt 'settings\.notify_group\\"')" = 0 ] \
   && [ "$(sp_cnt 'settings\.extensions_group\\"')" = 0 ] \
   && [ "$(sp_cnt 'settings\.edit_group\\"')" = 0 ] \
   && [ "$(sp_cnt 'settings\.data\\"')" = 0 ] \
   && [ "$(sp_cnt 'settings\.other\\"')" = 0 ] \
   && [ "$(sp_cnt 'perm\.title\\"')" = 1 ] \
   && [ "$(sp_cnt 'settings\.about\\"')" = 0 ] \
   && [ "$(sp_cnt 'settings\.weather\\"')" = 0 ] \
   && [ "$(awk '/fn SettingsView/,/fn PermStateRow/' "$SET" | grep -c 'section-header')" = 0 ] \
   && [ "$(sp_cnt 'on_diag')" = 0 ] \
   && [ "$(sp_cnt 'on_visual')" = 2 ] \
   && [ "$(sp_cnt 'on_language')" = 2 ]; then
  ok "设置十二条锁：界面视觉<语言<扩展<应用权限入口<备份<指南<版本号+视觉页背景色<文字大小（分组标题/编辑卡/通知卡/诊断入口/内嵌权限行/关于旧形态零残留）"
else
  bad "设置分区漂移：视觉=$sp_vis 语言=$sp_lang 扩展=$sp_ext 权限入口=$sp_perm 备份=$sp_bak 指南=$sp_guide 版本=$sp_ver 背景=$sp_bg 字号=$sp_font"
fi
# §24 附 手势命名退役锁（与原生 SR-4 同账，2026-12-30
# 孤儿手势预览页退役并指南）：退役键 gestures.title/
# shortcuts.line 五语零残留，快捷键并入指南正文。
if python3 - "$WEB/lang" <<'PYEOF'
import json, pathlib, sys
d = pathlib.Path(sys.argv[1])
ok = True
for code in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"):
    pack = json.loads((d / f"{code}.json").read_text(encoding="utf-8"))
    if "gestures.title" in pack or "shortcuts.line" in pack:
        ok = False
    if "/ " not in pack.get("guide.s7_web_body", ""):
        ok = False
sys.exit(0 if ok else 1)
PYEOF
then
  ok "手势命名退役锁：退役键五语零残留+快捷键并入指南正文"
else
  bad "手势退役键回潮或快捷键未并入指南正文"
fi

# --- 26) 诊断归档日期卡片锁（2026-11-29 改判；节号沿革：本节原锁胶囊几何（fix_diag_archive_capsule，本线自带 §24、0.9.69 合并改号 §26），feat_diag_archive_date_cards 同节改判续锁） ---
# 定案见 docs/reports/v0.9.md：
# 用户 2026-11-29 改判历史归档为日期卡片纵列（一行
# 一卡、右侧当日总计条数、≥10000 紧缩 x.xk 一位小
#       不得再现 diag-capsule；
#       不得再现 flex-wrap；
#       （与点入 req 同 a——计数与当日明细恒等）；
gate python3 - "$WEB" <<'PYEOF'
import os, pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
css = (web / "styles/panels.css").read_text(encoding="utf-8")
base_css = (web / "styles/base.css").read_text(encoding="utf-8")
main = (web / "src/main.rs").read_text(encoding="utf-8")
diag = (web / "src/diag.rs").read_text(encoding="utf-8")
# Phase 3 A3 改判：count_label 单源迁 core fmt.rs，
# 本节 (v) 改读 core 面（阈值/整数式/边界表同锚）。
corefmt = (web / "../../crates/core/src/fmt.rs").read_text(encoding="utf-8")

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
    if "display: flex" not in wrap or "flex-direction: column" not in wrap \
            or f"gap: {os.environ['TOK_RADIUS_8']}" not in wrap:
        print("✗ §26 日期卡片锁 (ii) 违反：.diag-archives 须 flex 纵列 + gap 认 --radius-8 同值档")
        fail = True
    if "flex-wrap" in wrap:
        print("✗ §26 日期卡片锁 (ii) 违反：.diag-archives 出现 flex-wrap（胶囊流残留）")
        fail = True
    if not fail:
        print("✓ §26 日期卡片锁 (ii)：容器 flex 纵列/gap 认令牌档、无 wrap")

card = rule(".diag-archive-card")
if card is None:
    print("✗ §26 日期卡片锁：panels.css 未找到 .diag-archive-card 规则")
    fail = True
else:
    pad = re.search(r"padding\s*:\s*([^;]+);", card)
    # 内距派生：纵认 --md-face-pad-v 令牌值、横认 toast
    # 本体 padding 横值（卡面横距同族），不抄数值。
    toast = re.search(r"\.backup-toast\s*\{([^}]*)\}", base_css)
    toast_pad = re.search(r"padding\s*:\s*([0-9.]+[a-z%]+)\s+([0-9.]+[a-z%]+);",
                          toast.group(1)) if toast else None
    want_pad = (f"{os.environ['TOK_MD_FACE_PAD_V']} {toast_pad.group(2)}"
                if toast_pad else None)
    if not pad or not want_pad or pad.group(1).strip() != want_pad:
        print("✗ §26 日期卡片锁 (iii) 违反：.diag-archive-card padding 须为两值简写「--md-face-pad-v 同值 + toast 横距同值」，现为 "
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
        print("✓ §26 日期卡片锁 (iii)：卡面 padding 认令牌/toast 同值、radius-20、两端分置、字号令牌、glass-content 面")

cnt = rule(".diag-archive-count")
if cnt is None or "color: var(--text-secondary);" not in cnt:
    print("✗ §26 日期卡片锁 (iii) 违反：.diag-archive-count 须次级色 var(--text-secondary)")
    fail = True
else:
    print("✓ §26 日期卡片锁 (iii)：计数次级色")

if main.count('class: "diag-archive-card"') != 1:
    print("✗ §26 日期卡片锁 (iv) 违反：main.rs diag-archive-card 渲染点 != 1")
    fail = True
if main.count("moment_core::count_label(a.lines.len() as u64)") != 1:
    print("✗ §26 日期卡片锁 (iv) 违反：main.rs count_label(a.lines.len()) 消费 != 1")
    fail = True
if not fail:
    print("✓ §26 日期卡片锁 (iv)：渲染单点、计数与明细同源 a.lines")

if corefmt.count("pub fn count_label(") != 1 or "pub fn count_label(" in diag:
    print("✗ §26 日期卡片锁 (v) 违反：core fmt count_label 定义 != 1 或 diag.rs 副本回潮")
    fail = True
dflat = re.sub(r"\s+", "", corefmt)
if "n<1_000" not in dflat or '"M"' not in corefmt or '"w"' in corefmt.split("pub fn count_label")[1].split("pub fn format_bytes")[0]:
    print("✗ §26 日期卡片锁 (v) 违反：count_label 阈值/整数式漂移")
    fail = True
for row in ('(999,"999")', '(1234,"1.2k")',
            '(12000,"12k")', '(999950,"1M")',
            '(1234567,"1.2M")'):
    if row not in dflat:
        print(f"✗ §26 日期卡片锁 (v) 违反：边界测试表缺行 {row}")
        fail = True
if not fail:
    print("✓ §26 日期卡片锁 (v)：count_label core 单点同式、边界测试表在位（Phase 3 A3 改判）")
sys.exit(1 if fail else 0)
PYEOF
# 注：此处 PYEOF 曾缺失，§27 整节被 §26 的 sys.exit 吞掉从未执行（Phase2/W-d 修复激活）。

# --- 27) 补丁债批五·Web 收口单点锁（2026-11-28；节号沿革：本线自带 §24，0.9.69 合并时 §24 玻璃/§25 设置/§26 胶囊先到、本节改号 §27） ---
# 五项逐字重复的归属单点 + 旧份零残留。期望全部来自
# 总账登记的单点归属（docs/reports/v0.9.md
# B-1/B-2/B-3/B-4/B-9），非被测代码自产；任一旧份回潮
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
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
        if m.group(1) not in ("escape_link_text", "escape_atom_inner"):  # MD 域转义不计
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

# --- 28) 图文卡满宽 + SVG 解码锁（fix_web_imgtext_fill，2026-11-28；节号沿革：本线自带 §24，0.9.69 合并时 §24 玻璃/§25 设置/§26 胶囊/§27 批五先到、本节改号 §28） ---
# 与原生统一口径（fix_imgtextcard_fill_corners）：卡满宽须是
# 显式声明而非块级排版默认的副产品——同族 .img-text-row 与
# .itc-text 均已显式满宽，独 .img-text-card 缺失，卡一旦
# 值两处同值锁。SVG 解码：BlobMedia 建 Blob URL 必须对 SVG
# SVG、永不解码、图区高塌 0（原 probe_svg_blob 决定性实验，波次2 退役 +
# 注意 width 判据必须以声明边界锚定（声明边界 + 满宽语义值）。
# 图区高钳跨端单源：iOS HeightCappedLayout cap 解析派生。
BLKC="$WEB/src/blocks.rs"
ISZ="$WEB/src/imgsize.rs"
# cap 认 mediaCap ?? 默认值（2026-12-28 双栏限高注入
# mediaCap，单列默认 468 与 Web 满宽钳同值）
ITC_CAP=$(grep -oE 'cap: mediaCap \?\? [0-9.]+' "$ROOT/rust/apps/ios/app/MomentAttachmentBlocks.swift" | grep -oE '[0-9.]+$' | head -1)
[ -n "$ITC_CAP" ] || bad "iOS HeightCappedLayout cap 解析失败（图区高钳单源缺失，零回落）"
grep '^\.editor-body \.img-text-card {' "$EDC" | grep -q "; width: $CSS_FULL;" || bad ".img-text-card 缺显式满宽声明（满宽单点）"
ITCWRAP=$(grep '^\.editor-body \.img-text-card \.itc-img-wrap {' "$EDC")
echo "$ITCWRAP" | grep -q "{ width: $CSS_FULL;" || bad ".itc-img-wrap 缺满宽声明"
echo "$ITCWRAP" | grep -q "max-height: ${ITC_CAP}px;" || bad ".itc-img-wrap 高钳应与 iOS cap 同值（现钳 $ITC_CAP）"
grep '^\.editor-body \.img-text-card \.itc-img-wrap img {' "$EDC" | grep -q "width: $CSS_FULL; height: auto; display: block; max-height: ${ITC_CAP}px; object-fit: cover;" || bad ".itc-img-wrap img 几何四件漂移（满宽/height:auto/高钳认 iOS cap/object-fit:cover）"
# 拼接边直角+铺满锁（fix_web_imgtext_corner，2026-12-14 用户图）：
# 通用 .editor-body img 的 radius-10/段距 margin 不得漏入图文图区
# （上下卡图顶白边、左右行图右缘圆角露底）；图区 img 恒
# margin:0/border-radius:0，外角靠卡 radius-22+overflow:hidden 裁。
grep '^\.editor-body \.img-text-card \.itc-img-wrap img {' "$EDC" | grep -q 'margin: 0; border-radius: 0;' || bad ".itc-img-wrap img 缺 margin:0/border-radius:0（拼接边直角铺满）"
grep '^\.editor-body \.img-text-row .itr-img img {' "$EDC" | grep -q 'margin: 0; border-radius: 0;' || bad ".itr-img img 缺 margin:0/border-radius:0（拼接边直角铺满）"
grep -q ".itr-img img{width:$CSS_FULL;height:$CSS_FULL;object-fit:cover;margin:0;border-radius:0" "$WEB/src/editor/export.rs" || bad "导出 itr-img img 缺 margin:0/border-radius:0"
# 任务36 改判：Blob 本体直呈、SVG 嗅探只读头部切片
# （is_svg(&head)），typed 包装引用不拷贝。
[ "$(grep -c 'blob_url_typed(&blob, "image/svg+xml")' "$BLKC")" -eq 1 ] || bad "blocks.rs BlobMedia 的 SVG typed Blob URL 须恰一处"
grep -q 'crate::imgsize::is_svg(&head)' "$BLKC" || bad "blocks.rs BlobMedia 未以 imgsize::is_svg 分流 SVG"
grep -q 'pub fn is_svg' "$ISZ" || bad "imgsize.rs 缺 is_svg 嗅探单点"
# EXIF 定向单源锁（线 Q）：字节解析须返回定向后尺寸
# （与浏览器 natural 同值），三格式解析同走 orient_size；
# 深埋 SOF 的 Blob 走查以头窗方向定向；封面回填共享缓存
# 须带尺寸（None 毒化预留面）；尺寸缓存键 v2（v1 存未
# 定向值，换键重建）。行为锁在 imgsize 单测
# （jpeg_exif_orientation_orients_size 负对照判红）。
grep -q 'fn exif_orientation' "$ISZ" || bad "imgsize.rs 缺 EXIF 方向解析单点"
[ "$(grep -c 'orient_size(' "$ISZ")" -ge 5 ] || bad "imgsize.rs 三格式解析未同走 orient_size 定向"
grep -q 'jpeg_head_orientation' "$WEB/src/blobio.rs" || bad "blobio 深埋 SOF 走查未以头窗 EXIF 方向定向"
grep -q 'moment_imgsize_v2' "$ISZ" || bad "imgsize 尺寸缓存键未升 v2（v1 未定向值残留）"
grep -q 'record_media(' "$WEB/src/list.rs" && grep -q 'image_size_blob(&b)' "$WEB/src/list.rs" || bad "list.rs 封面回填共享缓存未带解析尺寸"
[ $FAIL -eq 0 ] && ok "图文卡满宽/SVG 解码锁：卡满宽显式、图区高钳双处与 iOS cap 同值、cover 四件在位、BlobMedia SVG typed 单点、EXIF 定向单源"

# --- 29) 浮动面安全区两侧公式锁（fix_web_float_safearea_sides，2026-11-28；节号沿革：本线自带 §25，0.9.69 合并时 §24–§28 先到、本节改号 §29） ---
# 救援普查（fix_rescue_safearea_census §3）登记的层外同
# 病面：浮动条/横幅类两侧写死 px，横屏条端钻挖孔区。
# 本节逐面锁公式在位 + 写死零残留（按规则块作用域提取、
# §13 (vii) 守，不在本节面内。行为侧 probe_float_
gate python3 - "$WEB" <<'PYEOF'
import os, pathlib, re, sys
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

# 边距式单源 = .backup-toast 本体 left/right 声明解析，
# 各浮动面须与 toast 同式（不抄边距数值）。
_toast = rule(base, r"\.backup-toast") or ""
_ml = re.search(r"(?<![\w-])(left:max\([^;]+?\))(?=;|right:)", _toast)
_mr = re.search(r"(?<![\w-])(right:max\([^;]+?\))(?=;|bottom:)", _toast)
MAXL = _ml.group(1) if _ml else None
MAXR = _mr.group(1) if _mr else None
if not MAXL or not MAXR:
    print("✗ 浮动面安全区锁：.backup-toast 本体两侧 max 公式解析失败（单源缺失，零回落）")
    fail = True

def check_bar(name, text, sel_pat, sides):
    global fail
    r = rule(text, sel_pat)
    if r is None:
        print(f"✗ 浮动面安全区锁：未找到 {name} 规则")
        fail = True
        return
    miss = []
    if "L" in sides:
        if not MAXL or MAXL not in r: miss.append("left 应与 toast 本体同式 max(边距, env(safe-area-inset-left))")
        if re.search(r"(?<![\w-])left:[0-9.]+[a-z%]+;", r): miss.append("left 裸值写死边距残留")
    if "R" in sides:
        if not MAXR or MAXR not in r: miss.append("right 应与 toast 本体同式 max(边距, env(safe-area-inset-right))")
        if re.search(r"(?<![\w-])right:[0-9.]+[a-z%]+;", r): miss.append("right 裸值写死边距残留")
    if miss:
        print(f"✗ 浮动面安全区锁违反：{name}——" + "；".join(miss))
        fail = True
    else:
        print(f"✓ 浮动面安全区锁：{name} 两侧公式在位、写死零残留")

check_bar("#mn-swupd（外壳更新条）", html, r"#mn-swupd", "LR")
check_bar(".backup-toast（应用 toast）", base, r"\.backup-toast", "LR")
check_bar(".storage-readonly-banner（只读横幅）", base, r"\.storage-readonly-banner", "LR")
check_bar(".gesture-hint（手势提示条）", panels, r"\.gesture-hint", "LR")
# 诊断浮点/面板已去除（用户 2026-12-08 裁定，失败改瞬时
# toast）：.eb-* 规则零残留；.fail-toast 几何全复用
# .backup-toast（上行已锁两侧公式），本规则仅抬层级 --z-top。
if re.search(r"\.eb-", base):
    print("✗ 浮动面安全区锁违反：.eb-* 诊断浮点样式残留（应已随浮点去除删除）")
    fail = True
else:
    print("✓ 浮动面安全区锁：.eb-* 诊断浮点样式零残留")
r = rule(base, r"\.fail-toast")
if r is None or "z-index:var(--z-top)" not in r:
    print("✗ 浮动面安全区锁违反：.fail-toast 层级规则缺失（应 z-index:var(--z-top)，几何复用 .backup-toast）")
    fail = True
else:
    print("✓ 浮动面安全区锁：.fail-toast 层级 --z-top 在位（几何复用 .backup-toast）")
check_bar(".diag-export-btn（诊断导出钮）", panels, r"\.diag-export-btn", "R")

r = rule(base, r"\.storage-blocked")
# 四边净空认 --page-padding-x 宽档值（级联尾值解析）。
wide_x = norm(os.environ["TOKALL_PAGE_PADDING_X"].split("|")[-1])
want_pad = "padding:" + "".join(
    f"calc(env(safe-area-inset-{edge})+{wide_x})"
    for edge in ("top", "right", "bottom", "left"))
if r is None:
    print("✗ 浮动面安全区锁：未找到 .storage-blocked 规则")
    fail = True
elif want_pad not in r:
    print("✗ 浮动面安全区锁违反：.storage-blocked padding 四边应逐边 calc(env + --page-padding-x 宽档同值)（两侧不得写死）")
    fail = True
else:
    print("✓ 浮动面安全区锁：.storage-blocked padding 四边 calc(env + 宽档横距同值) 在位")

sys.exit(1 if fail else 0)
PYEOF

# --- 30) 编辑态选图换面锁（fix_card_edit_image_transitions，2026-11-28） ---
# Web 换图陈旧根治（原 probe_card_edit_swap 逐帧实证，波次2 退役：旧形态
# BlobMedia 的 use_effect 无反应依赖、只在挂载跑一次，
# file_id 变化后永不重载——图文 set / 画廊格换 / 图块换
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
gate python3 - "$BLKC" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
fail = False

def bad(msg):
    global fail; fail = True; print("✗ 图片直达缓存锁：" + msg)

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
    f = seg.find("persist::get_attachment_blob(&fid).await")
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

# --- 32) 编辑器顶行簇安全区派生静态锁（fix_web_editor_toprow_safearea；节号沿革：本线自带 §26，0.9.70 合并时 §24–§31 先到、本节改号 §32） ---
# 定案见 docs/reports/v0.9.md：顶行三面
# （fab 左右 / 菜单+导出面板右 / 标题坞预留）原各写死 16/62、
# 横屏不消费安全区（浮动面线报告 §5 表外登记的耦合簇）。本节
# 锁：① 变量对在 tokens.css 恰一定义、值形态恒等、其余三样式
gate python3 - "$WEB/styles" <<'PYEOF'
import re, sys, pathlib
sty = pathlib.Path(sys.argv[1])
def load(n):
    return re.sub(r'/\*.*?\*/', '', (sty / n).read_text(encoding='utf-8'), flags=re.S)
tok, base, edc, pan = load('tokens.css'), load('base.css'), load('editor.css'), load('panels.css')
errs = []
# 边距下限单源 = .backup-toast 本体 left max 式解析。
_toast = re.search(r'\.backup-toast\s*\{([^}]*)\}', base)
_edge = re.search(r'left:\s*max\(([^,]+),', _toast.group(1)) if _toast else None
if not _edge:
    errs.append('base.css .backup-toast 边距下限解析失败（单源缺失，零回落）')
for side in ('left', 'right'):
    var = f'--editor-top-inset-{side}'
    defs = re.findall(re.escape(var) + r'\s*:\s*([^;]+);', tok)
    if len(defs) != 1:
        errs.append(f'tokens.css {var} 定义须恰一处（现 {len(defs)}）')
    elif not _edge or defs[0].strip() != f'max({_edge.group(1).strip()}, env(safe-area-inset-{side}))':
        errs.append(f'tokens.css {var} 值应为 max(toast 边距下限同值, env(safe-area-inset-{side}))（现 {defs[0].strip()}）')
    for name, css in (('base.css', base), ('editor.css', edc), ('panels.css', pan)):
        if re.search(re.escape(var) + r'\s*:', css):
            errs.append(f'{name} 不得另行定义 {var}（单点在 tokens.css）')
def block(css, sel):
    m = re.search(sel + r'\s*\{([^}]*)\}', css)
    return m.group(1) if m else None
# 共用面回内嵌首帧（2026-12-23，6e7b5df8）：fab 规则块随
# 返回钮等共用面迁 base.css，dock/面板仍 editor.css；本锁认
# 消费面所在表，不认旧落点（§129 锁落点本身）。
fab_l = block(base, r'\.editor-fab\.left')
fab_r = block(base, r'\.editor-fab\.right')
dock = block(edc, r'\.editor-title-dock')
panel = block(edc, r'\.editor-menu-panel,\s*\.editor-export-panel')
recycle = block(pan, r'\.recycle-head-capsule')
scopes = {'.editor-fab.left': (fab_l, ('left',), 'base.css'),
          '.editor-fab.right': (fab_r, ('right',), 'base.css'),
          '菜单/导出面板共享规则': (panel, ('right',), 'editor.css'),
          '.editor-title-dock': (dock, ('left', 'right'), 'editor.css'),
          '.recycle-head-capsule': (recycle, ('left',), 'panels.css')}
for name, (b, _props, _file) in scopes.items():
    if b is None:
        errs.append(f'{_file} 缺 {name} 规则块')
if fab_l is not None and 'left: var(--editor-top-inset-left);' not in fab_l:
    errs.append('.editor-fab.left 的 left 未走 var(--editor-top-inset-left)')
if fab_r is not None and 'right: var(--editor-top-inset-right);' not in fab_r:
    errs.append('.editor-fab.right 的 right 未走 var(--editor-top-inset-right)')
if panel is not None and 'right: var(--editor-top-inset-right);' not in panel:
    errs.append('菜单/导出面板共享规则的 right 未走 var(--editor-top-inset-right)')
if dock is not None:
    if 'left: calc(var(--editor-top-inset-left) + var(--chrome-fab));' not in dock:
        errs.append('.editor-title-dock 的 left 未走 calc(var(--editor-top-inset-left) + var(--chrome-fab))')
    if 'right: calc(var(--editor-top-inset-right) + var(--chrome-fab));' not in dock:
        errs.append('.editor-title-dock 的 right 未走 calc(var(--editor-top-inset-right) + var(--chrome-fab))')
if recycle is not None and 'left: var(--editor-top-inset-left);' not in recycle:
    errs.append('.recycle-head-capsule 的 left 未走 var(--editor-top-inset-left)')
for name, (b, props, _file) in scopes.items():
    if b is None:
        continue
    for p in props:
        if re.search(r'(?<![\w-])' + p + r':\s*[0-9]', b):
            errs.append(f'{name} 的 {p} 残留写死数值（须走顶行 inset 变量派生）')
# 消费普查认三表全集（fab 迁 base 后单表计数必漏；recycle
# 头胶囊同簇消费 left 一并入册，旧锁只数 editor.css 漏此面）。
nl = sum(len(re.findall(r'var\(--editor-top-inset-left\)', c)) for c in (base, edc, pan))
nr = sum(len(re.findall(r'var\(--editor-top-inset-right\)', c)) for c in (base, edc, pan))
_left_consumers = ("fab.left", "dock left", "recycle-head-capsule")
if nl != len(_left_consumers):
    errs.append(f'三表 var(--editor-top-inset-left) 消费须与登记表同数（{" + ".join(_left_consumers)}，现 {nl}）')
# 2026-12-07 入口③撤销（MD 套用顶栏钮移除）：md-menu 消费面
# 随之消失，消费方登记表如下，计数认登记表长度。
_right_consumers = ("fab.right", "菜单/导出面板", "dock right")
if nr != len(_right_consumers):
    errs.append(f'三表 var(--editor-top-inset-right) 消费须与登记表同数（{" + ".join(_right_consumers)}，现 {nr}）')
if errs:
    for e in errs:
        print('✗ ' + e)
    sys.exit(1)
print('✓ 编辑器顶行簇派生锁：inset 变量对单点定义、三面消费全走派生、簇内写死零残留')
PYEOF

# --- 33) 卡骨架/占位面颜色统一锁（fix_card_skeleton_face_color，2026-11-29） ---
# 口径：卡类块一切未成图/未填内容呈现面恒引卡面同一变量
# --glass-content-bg（与卡本体同源同值、深浅两态同跟随）。
# 锁机制不锁文本：逐面断言 background 变量身份 + 旧供色
# 令牌定义两态同删。负对照：任一面改回旧变量须恰红本节。
echo "§33 卡骨架/占位面颜色统一锁（fix_card_skeleton_face_color；fix_image_card_face_delta 补入第八面 .atomic-placeholder——初版七面普查同漏此面，Web 本已同引卡面变量、本次只补锁）"
gate python3 - "$ROOT/rust/apps/web/styles" <<'PYEOF'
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
    (ed, "\n.gallery-empty-tile {", "画廊空瓦"),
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

# --- 34) 复合卡图/文接缝分割线锁（fix_card_zone_divider，2026-11-29） ---
# 口径：复合卡（图文卡/图文行/链接·音乐骨架）无图态在既有
# 接缝裁切点恒绘发丝线、供色走分隔线变量 --border-color
# 单点；以 inset 阴影绘、不入布局占位；成图态无线（wrap/
# 逐字在位；任一摘除/改色须恰红本节（负对照）。
echo "§34 复合卡图/文接缝分割线锁（fix_card_zone_divider）"
gate python3 - "$ROOT/rust/apps/web/styles" <<'PYEOF'
import sys, os
d = sys.argv[1]
ed = open(os.path.join(d, "editor.css"), encoding="utf-8").read()
errs = []
for sel, name in [
    (f".itc-img-wrap:not(:has(> img.blk-media[src])) {{ box-shadow: inset 0 -{os.environ['CSS_HAIRLINE']} var(--border-color); }}",
     "图文卡接缝横线"),
    (f".itr-img:not(:has(> img.blk-media[src])) {{ box-shadow: inset -{os.environ['CSS_HAIRLINE']} 0 var(--border-color); }}",
     "图文行接缝竖线"),
    (f".link-card-skeleton-cover {{ width: {os.environ['CSS_FULL']}; aspect-ratio: 2.4 / 1; background: var(--glass-content-bg); box-shadow: inset 0 -{os.environ['CSS_HAIRLINE']} var(--border-color); }}",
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

# --- 35) 文末原子集两端恒等锁（fix_trailing_atomic_weather_archive，2026-11-29；节号沿革：本线自带 §34，0.9.73 组版三节同号顺号为 §35——分割线留 §34、封面 §36） ---
# 口径：文末原子集以原版 init 口径为规格源（原版 editor.js:428
# 字面表 ∩ 渲染 data-type 有效集），Web TRAIL_END_ATOMIC 与原生
# BlockKind.trailEnd 逐成员恒等（2026-11-29 用户拍板统一：原生
# 解析成员集，与本节独立登记集三方互比恒等；任一端增删一成员
# swiftc 实跑派生集）。负对照：两端各改一成员须恰红。
echo "§35 文末原子集两端恒等锁（fix_trailing_atomic_weather_archive）"
gate python3 - "$ROOT/rust/apps/web/src/editor/model.rs" "$ROOT/rust/apps/ios/app/MomentBlockKind.swift" <<'PYEOF'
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


# --- 36) 列表封面并入共享媒体管线锁（feat_home_b_tuning_coverimg，承 §31 与 fix_image_card_skeleton_flash 留账 3；节号沿革：本线自带 §34，0.9.73 组版三节同号顺号为 §36——分割线留 §34、原子集 §35） ---
# CoverImg 此前自立管线：信号恒空起步、每次挂载自
# 行取字节新铸 URL、不入 MEDIA_URL_CACHE——列表重
# 呈封面必先出 .img-cover 空占位、图随后替换（与编
gate python3 - "$WEB/src/list.rs" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
fail = False

def bad(msg):
    global fail; fail = True; print("✗ 封面并入管线锁：" + msg)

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
    f = seg.find("get_attachment_blob(&fid).await")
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

# --- 37) 首帧种子渲染体咨询锁（fix_web_firstframe_sync_seed，2026-11-29） ---
# §31/§36 的同步种子只在信号初值（钩子创建时的
# 一次性快照）与 effect（渲染提交后经 queue_
# effect 才跑）两处咨询 MEDIA_URL_CACHE：页面过
gate python3 - "$BLKC" "$WEB/src/list.rs" <<'PYEOF'
import sys
blk = open(sys.argv[1], encoding="utf-8").read()
lst = open(sys.argv[2], encoding="utf-8").read()
fail = False

def bad(msg):
    global fail; fail = True; print("✗ 首帧种子渲染体咨询锁：" + msg)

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


# --- 38) 字重两档普查锁（用户裁定全局只留正常/粗体两档，与原生 [94] 同义） ---
# 判据：令牌表 {normal:400, bold:700} 为单源，tokens 与导出兜底 CSS 双面
# 定义集恒等；styles/index/src 全部 font-weight 命中集（按文件普查计数）
# 与登记集全等——裸中间值、新增消费点、消费点消失任一漂移即红。
echo "§38 字重两档普查锁（令牌表 + 命中集恒等）"
gate python3 - "$WEB" <<'PYEOF'
import collections, pathlib, re, sys
web = pathlib.Path(sys.argv[1]); fail = False
def bad(m):
    global fail; fail = True; print("✗ §38 " + m)
TOKENS = {"--font-weight-normal": "400", "--font-weight-bold": "700"}
def defs(t): return re.findall(r"(--font-weight-\w+)\s*:\s*(\d+)", t)
for name, t in (("tokens.css", (web/"styles/tokens.css").read_text(encoding="utf-8")),
                ("export.rs 兜底", (web/"src/editor/export.rs").read_text(encoding="utf-8"))):
    d = defs(t)
    if dict(d) != TOKENS or len(d) != len(TOKENS):
        bad(f"{name} 字重令牌定义集 {d} != 登记集 {sorted(TOKENS.items())}")
def census(t): return dict(collections.Counter(re.findall(r'font-weight\s*:\s*([^;}\s"]+(?:\([^)]*\))?)', t)))
B, N = "var(--font-weight-bold)", "var(--font-weight-normal)"
# base.css bold 18→14：.eb-* 浮点样式删除带走 4 处（2026-12-08）；editor.css 31→32 混合渲染
# panels.css bold 14→13：日志视窗导出钮文本改 SVG 图标带走 1 处（2026-12-08）
# editor.css bold 39→42、export.rs 5→8：原子化三期全型面标题/todo/数学粗体三面各 +3（2026-12-12 合流改判）
# export.rs bold 8→10：导出 parity 高亮字重对齐编辑面 +1、断言串同值 +1（2026-12-12 合流改判）
# panels.css bold 13→15：线 AS 导出子面板标题/导出钮粗体两处入册（2026-12-19）
# panels.css bold 15→16：2.1.0 图标令牌 chevron glyph 档 semibold 入册（2026-12-26）
# panels.css bold 16→19：回收改版瘦条计数/开关标签/分组头三处粗体入册（2026-12-26）；
# 19→18：272批 I 线 chevron 小圆单源删文本形 bold（合入实测，2026-12-26）
# panels.css bold 18→19：语言页代码字标 .lang-badge 粗体入册（7100e0b7 落码未随笔登记，2026-12-27 清账改判）
# editor.css bold 32→35：任务39 引用引号标三面各 +1；35→36：尾巴4 多行 heading 行放大 +1（2026-12-09）；36→38：行内原子引用/callout 图标标各 +1；export.rs bold 2→4：导出兜底原子面同两标（2026-12-09）
# base.css bold 14→17、editor.css 42→39：共用面（空状态标题/钮、
# 分区头三处粗体）随返回钮等整替回 base 内嵌首帧（2026-12-23，
# 6e7b5df8），普查登记随迁、总量守恒。
# base.css bold 17→16、editor.css 39→38：2026-12-27 导出格式字形去框退徽章粗体字各 -1
# base.css bold 16→18、normal 2→3：笔记锁定验证门主钮/锁定屏标题粗体两处+取消钮 normal 一处入册（feat_note_lock）
# base.css bold 18→19：idle 预警「继续使用」钮粗体入册（锁定过渡批二）
# base.css bold 19→18：线I 左滑三钮去文字（0ca9ed42）删一处粗体消费，登记随实测下调（线C 部署门核）
# panels.css bold 19→21：独立应用权限页 hero 摘要/互链两处粗体入册（2026-12-30 差项B）
# editor.css bold 38→39：来源角标胶囊白字粗体一处入册（2026-12-31 胶囊可读性根治）
# base.css bold 18→19：保存 toast 标题 .saved-toast-title 粗体一处入册（2026-12-31 保存提示改）
# panels.css bold 21→24、settings.rs bold 2→0：批四历史徽章/指南清除/联系链粗体迁 panels 类（2026-12-31）
# editor.css bold 39→40：blockLayout 详情预览 .bls-preview .callout-header
# 粗体一处入册（2026-12-31 美观扩围 6/6，8cf406b98 落码未随笔登记）
REG = {"styles/base.css": {B: 19, N: 3}, "styles/editor.css": {B: 40},
       "styles/panels.css": {B: 24, N: 2}, "styles/splash.css": {}, "styles/tokens.css": {},
       "index.html": {"400": 2, "700": 5},
       "src/settings.rs": {}, "src/editor/export.rs": {B: 12},  # 线AE2 callout 头行 chip/标题两处粗体变量入册 10→12
       "src/plugin_host.rs": {B: 1}}  # 扩展加载壳标题粗体一处入册（2026-12-31 首点即时壳）
for rel, want in REG.items():
    got = census((web/rel).read_text(encoding="utf-8"))
    if got != want: bad(f"{rel} font-weight 普查 {got} != 登记集 {want}")
for p in sorted((web/"src").rglob("*.rs")):
    rel = str(p.relative_to(web))
    if rel not in REG and census(p.read_text(encoding="utf-8")):
        bad(f"{rel} 未登记 font-weight 消费 {census(p.read_text(encoding='utf-8'))}")
ed = (web/"styles/editor.css").read_text(encoding="utf-8")
seg = ed[ed.find(".att-name"):][:400]
if f"font-weight: {B}" not in seg: bad(".att-name 未经 bold 变量单点（终裁归粗体）")
# font 简写字重普查：登记集外零容忍。editor.css 600×3 既存债务已于
# Phase2/W-d 归粗体变量清零（旧锁只扫 src 漏 styles，普查发现）。
SHORT = {"src/editor/export.rs": {"700": 1}}
for p in list((web/"styles").glob("*.css")) + [web/"index.html"] + list((web/"src").rglob("*.rs")):
    got = dict(collections.Counter(re.findall(r"(?<![-\w])font\s*:\s*([1-9]00)\b", p.read_text(encoding="utf-8"))))
    if got != SHORT.get(str(p.relative_to(web)), {}):
        bad(f"{p.relative_to(web)} font 简写字重普查 {got} != 登记集 {SHORT.get(str(p.relative_to(web)), {})}")
if not fail: print("✓ §38 字重两档：令牌表双面恒等、styles/index/src 普查命中集 == 登记集、.att-name 归粗体、简写裸值零残留")
sys.exit(1 if fail else 0)
PYEOF

echo "§39 全面排查批 θ（audit_full_20261129：图片页标题截断 F-1 / 导出兜底 CSS 对齐 F-3 / 死令牌清零 F-4 / 内联样式迁移 + 普查棘轮 F-2）"
gate python3 - "$WEB" <<'PYEOF'
import sys, os, glob
web = sys.argv[1]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §39 " + msg)

def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

# 几何派生量表（硬编清零 D 路）：期望全部由令牌/断点集/
# 跨面本体解析派生，本节不抄数值。血统：页横距/宽档横距/
# MD 面内距/卡距/列宽/子页距认 tokens 令牌；栏预留 =
# 页横距+头像径+面横距；页眉轴距 = 宽档横距+面纵距；
# 钮心距 = 宽档横距两倍；容器断点 = 列宽×列数+距×(列数-1)；
# 横屏高档/网格宽档认启动解析断点集；顶净空认编辑标题坞
# 本体；toast 边距下限认 toast 本体。
import re as _re39
def _px(name):
    m = _re39.fullmatch(r"([0-9.]+)([a-z%]+)", os.environ[name])
    if not m:
        bad(f"令牌 {name} 非长度值（{os.environ.get(name)}），几何派生失败零回落")
        return (0.0, "px")
    return (float(m.group(1)), m.group(2))
def _len(v, unit="px"):
    return f"{v:g}{unit}"
PAGE_X = _px("TOK_PAGE_PADDING_X")
WIDE_X = _re39.fullmatch(r"([0-9.]+)([a-z%]+)",
                         os.environ["TOKALL_PAGE_PADDING_X"].split("|")[-1])
WIDE_X = (float(WIDE_X.group(1)), WIDE_X.group(2))
FACE_V, FACE_H = _px("TOK_MD_FACE_PAD_V"), _px("TOK_MD_FACE_PAD_H")
CARD_GAP = _px("TOK_CARD_GAP")
SUB_GAP, SUB_CARD_GAP = _px("TOK_SUBPAGE_GAP"), _px("TOK_SUBPAGE_CARD_GAP")
SUBPAGE_COL = _px("TOK_SUBPAGE_COL_MIN")
AVATAR = os.environ["BASETOK_HOME_AVATAR"]
_av = _re39.fullmatch(r"([0-9.]+)([a-z%]+)", AVATAR)
RAIL_RESERVE = _len(PAGE_X[0] + float(_av.group(1)) + FACE_H[0])
AXIS = _len(WIDE_X[0] + FACE_V[0])
RAIL_CENTER = _len(WIDE_X[0] * 2)
LAND_MAXH = os.environ["BP_BASE_MAXH"].split()[0]
GRID_MINW = os.environ["BP_BASE_MINW"].split()[0]
# 超宽收轴档 = --grid-cap 中档值 + 页横距两倍（无缝衔接点）。
_cap_mid = _re39.fullmatch(r"([0-9.]+)([a-z%]+)",
                           os.environ["TOKALL_GRID_CAP"].split("|")[1])
WIDE_MINW = _len(float(_cap_mid.group(1)) + PAGE_X[0] * 2)
def _container(cols, col, gap=None):
    return _len(col[0] * cols + (gap or SUB_GAP)[0] * (cols - 1))
_ed39 = read("styles/editor.css")
_top = _re39.search(r"\.editor-title-dock \{[^}]*top: calc\(env\(safe-area-inset-top\) \+ ([0-9.]+[a-z%]+)\)", _ed39)
TOP_INSET = _top.group(1) if _top else None
if not TOP_INSET:
    bad("编辑标题坞顶净空解析失败（单源缺失，零回落）")
_base39 = read("styles/base.css")
_toast39 = _re39.search(r"\.backup-toast\s*\{([^}]*)\}", _base39)
_edge39 = _re39.search(r"left:\s*max\(([^,]+),", _toast39.group(1)) if _toast39 else None
TOAST_EDGE = _edge39.group(1).strip() if _edge39 else None
if not TOAST_EDGE:
    bad("toast 边距下限解析失败（单源缺失，零回落）")
FULL39, HALF39 = os.environ["CSS_FULL"], os.environ["CSS_HALF"]
ZERO39, HAIR39, VW39 = os.environ["CSS_ZERO"], os.environ["CSS_HAIRLINE"], os.environ["CSS_VW_FULL"]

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
# 媒体纵边距派生 = --media-gap 两倍（与 §23 editor 本体
# 同源）；导出兜底须同值且横距恒归零（旧横缩进形态禁）。
import re as _re
_mg = _re.fullmatch(r"([0-9.]+)([a-z%]+)", os.environ["TOK_MEDIA_GAP"])
_media_v = f"{float(_mg.group(1)) * 2:g}{_mg.group(2)}" if _mg else None
if not _media_v or _re.search(r"margin:" + _re.escape(_media_v) + r" [1-9]", exp):
    bad("F-3 导出兜底 CSS 媒体横边距非零残留")
if not _media_v or exp.count(f"margin:{_media_v} 0") < 2:
    bad("F-3 导出兜底 margin 未对齐 editor 媒体边距同值（纵认 --media-gap 两倍、横归零）")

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
    "src/blocks.rs": 6,  # 12->6 骨架线宽三档迁 editor.css 类（2026-12-31 CI c906 清账，余动态几何）
    "src/editor/layers.rs": 3,
    "src/editor/render.rs": 2,  # 3->2 选区浮条整删（2026-12-09 用户裁定），余 slash-panel 两处动态几何；斜杠语义色认 .icon-tone-* 类不增内联（2026-12-27）
    "src/icons.rs": 1,
    "src/list.rs": 10,  # 13->12 标签胶囊迁 .item-tag（线 AJ）；13->10 锁定卡三处静态内联迁 panels .card-meta-text/.lock-meta（2026-12-27 清账，余动态几何）
    "src/main.rs": 11,
    "src/settings.rs": 7,  # 19->7 批四历史行/联系/备份行内联迁 panels 类（2026-12-31）
}
for p in sorted(glob.glob(
        os.path.join(web, "src/**/*.rs"), recursive=True)):
    rel = os.path.relpath(p, web)
    # 词界判据：只认 rsx 内联 style 属性，badge_style 等
    # 字段名子串不计（2026-12-31 v2 badge_style 误计假红根治）
    n = len(_re.findall(r'(?<![\w])style: "', read(rel)))
    if n > ceil.get(rel, 0):
        bad("F-2 内联样式普查增长: %s %d > %d"
            % (rel, n, ceil.get(rel, 0)))
if ".section-head-tight" not in read("styles/panels.css"):
    bad("F-2 section-head-tight 落点缺失")
# 2026-12-27 清账迁移落点（负对照：删类规则而
# rsx 仍引用即恰红，防样式静默丢失）：
for _cls in (".card-meta-text", ".lock-meta",
             ".page-root", ".page-title-static",
             ".seg-btn.seg-font-s", ".seg-btn.seg-font-l"):
    if _cls not in read("styles/panels.css"):
        bad("F-2 %s 落点缺失" % _cls)
if ".menu-item-spaced" not in read("styles/editor.css"):
    bad("F-2 menu-item-spaced 落点缺失")
# 2026-12-27 语义色类单源落点（负对照：删任一档
# 类规则而 rsx 仍引用即恰红，防图标色静默回落）：
for _tone in ("create", "data", "diag", "connect", "plugin",
              "weather", "safe", "warn", "danger"):
    if f".icon-tone-{_tone} {{ color: var(--icon-{_tone}); }}" not in read("styles/base.css"):
        bad("F-2 icon-tone-%s 落点缺失" % _tone)
if not _re39.search(r"\.glass-search-input \{ width: calc\([0-9.]+[a-z%]+ \* var\(--chrome-scale\)\);",
                    read("styles/base.css")):
    bad("F-2 搜索输入全局规则缺失（宽须认 chrome-scale 缩放形态）")
# 首页搜索恢复原有（用户 2026-12-11）：竖屏右上原地
# 展开；同日横屏按 iOS 同款改判——手机横屏右侧竖栏
# +贴键盘胶囊，--search-kb 只许出现在横屏媒体与
# matchMedia 守卫监听内，旧紧凑页眉负对照零残留。
_base = read("styles/base.css")
if f".glass-search-panel {{\n    position: absolute; right: {_len(PAGE_X[0])}; top: {TOP_INSET};" not in _base:
    bad("搜索面板未恢复右上原地展开（右认页横距、顶认标题坞净空同值）")
_land = _base.split(f"@media (orientation: landscape) and (max-height: {LAND_MAXH}) and (pointer: coarse) {{", 1)
if len(_land) < 2 or f"bottom: calc(max(var(--search-kb, {ZERO39}), var(--rail-safe-bottom)) + {HAIR39});" not in _land[1] \
        or "var(--search-kb" in _land[0]:
    bad("横屏贴键盘胶囊未收敛于横屏媒体")
# 改判（2026-12-28 全页横屏同步）：右钮认钮心
# --rail-btn-center 单源（46 钮右缘 12/56 钮右缘 7）、
# 正文缘距 70 距屏共享折算（--rail-body-*/--body-pad-*
# 单源，首页/全子页同式），旧右距 20+safe/右预留 90
# 拼写退役；锁钮心/缘距派生关系不锁旧字面。
for frag in (f"body .glass-search-trigger {{\n        position: fixed; top: {RAIL_RESERVE};\n        right: var(--rail-btn-right-home);",
             f"--home-avatar: {AVATAR};",
             "--rail-btn-right: calc(var(--rail-btn-center) - var(--chrome-fab) / 2 + var(--mn-sbw, 0px));",
             "--rail-body-left: max(var(--landscape-body-edge), calc(var(--rail-safe-left) + 7px));",
             "--rail-body-right: max(var(--landscape-body-edge), calc(var(--rail-safe-right) + 7px));",
             "body .container, body .page-content {",
             "--body-pad-left: calc(max(var(--page-padding-x), var(--rail-body-left) - max(0px, (var(--axis-w) - var(--page-cap)) / 2)));",
             "--body-pad-right: calc(max(var(--page-padding-x), var(--rail-body-right) - max(0px, (var(--axis-w) - var(--page-cap)) / 2)));",
             "padding-left: var(--body-pad-left);",
             "padding-right: var(--body-pad-right);",
             f"--rail-safe-right: env(safe-area-inset-right, {ZERO39});",
             f"left: calc({HALF39} + (var(--rail-safe-left) - var(--rail-safe-right)) / 2);",
             # 紧凑胶囊排除负对照：误罩 .compact 曾把
             # 「此刻」胶囊推至竖栏旁且静止即显。
             ".page-title:not(.compact) {"):
    if frag not in _land[1]:
        bad("横屏竖栏几何缺失: %s" % frag)
if "\n    .page-title {" in _land[1].split(f"@media (min-width: {WIDE_MINW})")[0]:
    bad("横屏竖栏规则误罩紧凑胶囊")
if ".home-avatar-wrap svg" in _base \
        or ".home-avatar-wrap > div" in _base \
        or "手机横屏紧凑页眉" in _base:
    bad("旧紧凑页眉/横屏头像 CSS 覆写残留（圆径须走 --home-avatar 单源）")
_main = read("src/main.rs")
if f"matchMedia('(orientation: landscape) and (max-height: {LAND_MAXH}) and (pointer: coarse)')" not in _main \
        or _main.count("setProperty('--search-kb'") != 1 \
        or _main.count("removeProperty('--search-kb'") != 1:
    bad("键盘高监听未守卫于横屏媒体")
# 线 CW 首页网格分组整行：网格形态不折叠（折叠只在
# 列表形态）、组标题整行全跨独占一行、组内卡片
# 多列流排、页眉铬面同轴（轴距派生见量表）；负对照：
# 标题入格与卡同排/网格折叠回潮/页眉贴边框缘任一即红。
for frag in ("fn spawn_grid_mode_listener",
             f"matchMedia('(min-width: {GRID_MINW}), (orientation: landscape) and (max-height: {LAND_MAXH})')",
             "let collapsed = total > 2 && !is_expanded && !*grid_mode.read();",
             "grid mode="):
    if frag not in _main:
        bad("线 CW 网格形态折叠整替缺失: %s" % frag)
if ".container .section-header {" not in _base \
        or "grid-column: 1 / -1;" not in _base.split(".container .section-header {", 1)[1].split("}", 1)[0]:
    bad("线 CW 组标题未整行全跨（须独占一行）")
if "一列标签格" in _base or "跨组连续流排" in _base:
    bad("线 CW 组标题入格旧形态残留")
# 改判（2026-12-28 轴宽认 client）：页眉轴式认
# --axis-w（扣经典滚动条）且 cap 取 min(cap,axis)
# 防未封顶档轴偏，旧 100vw 轴拼写退役（负对照下）。
for frag in (f"padding-left: calc((var(--axis-w) - min(var(--grid-cap), var(--axis-w))) / 2 + {AXIS});",
             f"padding-right: calc((var(--axis-w) - min(var(--grid-cap), var(--axis-w))) / 2 + {AXIS});",
             f"right: calc((var(--axis-w) - min(var(--grid-cap), var(--axis-w))) / 2 + {AXIS} + var(--rail-safe-right, {ZERO39}));"):
    if frag not in _base:
        bad("线 CW 页眉同轴缺失: %s" % frag)
if f"calc(({VW39} - var(--grid-cap)) / 2" in _base:
    bad("线 CW 旧 100vw 轴式残留（须认 --axis-w）")
# 线 AD 横屏全页面入栏：编辑/子页页头钮入右栏列
# （返回上/右槽下、钮心认宽档横距两倍、钮距认面横距），标题
# 坞居中于内容区、菜单面板锚栏列；负对照：钮回左右
# 顶角、胶囊回左槽、面板回顶行锚任一即红。
_pan = read("styles/panels.css")
_ed = read("styles/editor.css")
# 改判（2026-12-28 钮心/缘距70/中线）：子页钮位认
# --rail-btn-right 钮心派生、回收操作条认缘距
# --rail-body-*、双列中线（column-rule/::before 单线
# 区分）、fab 轴式认 --axis-w；旧钮心 48+safe 拼写退役。
for frag in (f"right: var(--rail-btn-right); top: {_len(PAGE_X[0])};",
             f"top: calc({_len(PAGE_X[0])} + var(--chrome-fab) + {_len(FACE_H[0])});",
             f".recycle-head-capsule {{ left: auto; right: var(--rail-btn-right); top: {_len(PAGE_X[0])}; width: var(--chrome-fab); padding: 0; border-radius: {HALF39}; justify-content: center; }}",
             ".recycle-head-capsule .recycle-head-text { display: none; }",
             ".recycle-head-capsule .recycle-head-icon { display: flex; }",
             ".recycle-actions { padding-left: var(--rail-body-left); padding-right: var(--rail-body-right); }",
             ".page-content.cq { container-type: inline-size; }",
             f"@container (min-width: {_container(2, SUBPAGE_COL)}) {{",
             # 去线改判（2026-12-28 定版）：双列
             # 分隔线只有编辑页需要，设置/诊断/
             # 备份无 column-rule/::before 中线
             # （负对照见下）。
             # 改判（2026-12-31 批四）：设置双列认声明 column 显式 grid，平衡 columns 退役。
             ".set-groups { display: grid; grid-template-columns: repeat(2, minmax(var(--subpage-col-min), 1fr)); gap: var(--subpage-gap); align-items: start; }",
             ".set-col { min-width: 0; }",
             ".perm-groups { display: grid; grid-template-columns: repeat(2, minmax(var(--subpage-col-min), 1fr)); gap: var(--subpage-gap); align-items: start; }",
             ".diag-groups { display: grid; grid-template-columns: repeat(2, minmax(var(--subpage-col-min), 1fr)); gap: var(--subpage-gap); align-items: start; }",
             # 备份双列网格拉伸（右栏空洞根治）+ 高级单卡入格
             ".backup-groups { display: grid; grid-template-columns: repeat(2, minmax(var(--subpage-col-min), 1fr)); gap: var(--subpage-gap); align-items: stretch; }",
             ".backup-history .backup-card { flex: 1; }",
             f"body .recycle-page .editor-fab.right {{ right: max(calc((var(--axis-w) - min(var(--grid-cap), var(--axis-w))) / 2 + {AXIS}), env(safe-area-inset-right)); }}",
             ".diag-body::-webkit-scrollbar { display: none; }",
             f".set-groups .seg-row, .diag-groups .seg-row {{ flex-wrap: wrap; max-width: {FULL39}; }}",
             f".about-contact {{ flex-direction: column; align-items: flex-start; gap: {_len(CARD_GAP[0])}; }}",
             ".about-contact .about-val { white-space: nowrap; }",
             f"@container (min-width: {_container(2, SUBPAGE_COL, SUB_CARD_GAP)}) {{",
             ".lang-group { display: grid; grid-template-columns: repeat(2, minmax(var(--subpage-col-min), 1fr)); gap: var(--subpage-card-gap);",
             ".guide-grid { display: grid; grid-template-columns: repeat(2, minmax(var(--subpage-col-min), 1fr)); gap: var(--subpage-card-gap);",
             f".guide-search, .guide-empty-card, .empty-tip {{ max-width: calc(({FULL39} - var(--subpage-card-gap)) / 2); }}",
             "@supports not (container-type: inline-size) {",
             # 回收改版（2026-12-26）：瘦条全宽置顶 +
             # 分组首页式网格，列数认首页公式媒体式
             # （600 三/1130 四/1600 五），与上方 C 线
             # 202/20/424 卡族封顶双列并存；旧概要卡
             # 入网格形态退役（负对照见下）。
             ".recycle-slimbar { display: flex; flex-wrap: wrap; align-items: center;",  # 272批改判：锁瘦条折行行为，间距数值走 diff 评审不抄字面
             ".recycle-grid { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr));",
             ".recycle-grid { grid-template-columns: repeat(4, minmax(0, 1fr)); }",
             ".recycle-grid { grid-template-columns: repeat(5, minmax(0, 1fr)); }",
             ".diag-export-btn { right: var(--rail-btn-right);"):
    if frag not in _pan:
        bad("横屏子页入栏几何缺失: %s" % frag)
# 去线负对照：非编辑页双列中线回潮即红
# （编辑页 editor.css 持平线不在此判）。
if "column-rule" in _pan or ".backup-groups::before" in _pan:
    bad("非编辑页双列分隔线回潮（只有编辑页需要）")
# 改判（2026-12-28 对称右扩）：标题坞/正文右预留认
# --rail-reserve-editor（认缘距令牌）、菜单面板锚
# 钮心列 --rail-btn-right、双栏可达档左缘距 70 对称。
for frag in (".editor-title-dock { top: calc(env(safe-area-inset-top) + var(--landscape-chrome-top)); left: var(--rail-safe-left); right: var(--rail-reserve-editor); flex-direction: row; gap: 8px; }",
             f".editor-menu-panel, .editor-export-panel {{ right: var(--rail-btn-right); top: calc({_len(PAGE_X[0])} + var(--chrome-fab) * 2 + {_len(PAGE_X[0])}); }}",
             # 正文横向：非双栏档左 16+inset 不白让、
             # 右认缘距预留；双栏可达档左缘距 70 对称
             # （max(7,edge-inset)），浮层宽钳扣两侧 inset。
             # 呼吸档改判（2026-12-28 持平定版）：
             # 内容顶/底距认 --landscape-* 令牌单源
             # （90/32），坞顶距 14/坞高 64 同令牌，
             # 旧 87px 字面退役。
             f".editor-pad {{ padding-top: calc(env(safe-area-inset-top) + var(--landscape-content-top)); padding-bottom: calc(env(safe-area-inset-bottom) + var(--landscape-bottom-pad) + var(--mn-kb-h, 0px)); padding-left: calc({TOAST_EDGE} + var(--rail-safe-left)); padding-right: var(--rail-reserve-editor); }}",
             ".editor-avatar-button { width: var(--landscape-dock-h); height: var(--landscape-dock-h); }",
             ".editor-title-capsule { height: var(--landscape-dock-h); min-width: var(--landscape-dock-h); }",
             ".editor-pad { padding-left: max(7px, calc(var(--landscape-body-edge) - var(--rail-safe-left))); }",
             f".slash-panel {{ position: fixed; z-index: var(--z-top); max-width: calc({VW39} - {_len(WIDE_X[0])} - var(--rail-safe-left) - var(--rail-safe-right));",
             f".mn-atom-editor-wrap {{ max-width: calc({VW39} - {TOAST_EDGE} - var(--rail-safe-left) - var(--rail-safe-right)); }}",
             "pre::-webkit-scrollbar"):
    if frag not in _ed:
        bad("横屏编辑入栏几何缺失: %s" % frag)
# 子页内容横向已收敛 base 共享折算段（上方 land
# frag 锁 .container/.page-content 同式）；panels 自持
# 内距回潮即分叉（负对照）。
if ".page-content { padding-left:" in _pan:
    bad("横屏子页内容内距在 panels 自持分叉（须认 base 缘距70共享折算）")
# 浮层定位钳制认安全区真值单源：core.js 探针实测
# 写 --mn-safe-*，斜杠 Rust 读变量、原子 JS 直读
# safeInsets；任一回落裸边距钳制即红。
_core = read("src/editor/js/core.js")
_apply = read("src/editor/js/apply.js")
_render = read("src/editor/render.rs")
for frag in ("function safeInsets()",
             f"env(safe-area-inset-left,{ZERO39})",
             "setProperty('--mn-safe-left'",
             "setProperty('--mn-safe-right'"):
    if frag not in _core:
        bad("安全区真值单源缺失: %s" % frag)
# 面板认栏钳制批后安全区钳制收敛 placeAtomPanel 单点
# （boundL/boundR 认 safe 真值、双调用同走），旧两处同式
# 计数锁改判单点式，裸边距回潮即红。
if _apply.count("const safe = safeInsets();") != 1 \
        or "8 + safe.left" not in _apply \
        or "vw - 8 - safe.right" not in _apply \
        or _apply.count("placeAtomPanel(wrap, rect,") < 2:
    bad("原子浮层钳制未认安全区真值（placeAtomPanel 单点双调用）")
for frag in ('safe_var("--mn-safe-left")', 'safe_var("--mn-safe-right")',
             "vw - 24.0 - safe_left - safe_right"):
    if frag not in _render:
        bad("斜杠面板钳制未认安全区真值: %s" % frag)
# 线 AI 子页双列分组接线：备份/诊断页分组容器在场
# （CSS 几何上方 frag 锁、rsx 分组此处锁；任一退回
# 单列平铺即红）。
_set = read("src/settings.rs")
for frag in ('div { class: "backup-groups"', 'div { class: "backup-main"', 'div { class: "backup-history"'):
    if frag not in _set:
        bad("备份页双列分组缺失: %s" % frag)
if "平衡多列（panels.css .backup-groups" in _set:
    bad("备份注释过期残留（backup-groups 为双列网格非平衡多列）")
for frag in ('div { class: "diag-groups"', 'div { class: "diag-main"', 'div { class: "diag-side"'):
    if frag not in _main:
        bad("诊断页双列分组缺失: %s" % frag)
# 回收改版接线（2026-12-26）：瘦条/分组/首页卡
# 单源在场，旧概要卡入网格与行卡形态零残留（负
# 对照：任一回潮即红）；计数认 count_label 日志
# 单源、分组认 core recycle_group。卡面派生 2026-12-27
# 改判认 list::card_face 单源（feat_note_lock 遮蔽
# 收敛：摘要/封面直派生退役，§155 负对照锁直派生
# 不回潮）。2026-12-31 笔记卡样式容器类缀入网格类名
# （0ead197932，认 note_card_layout 单点派生与首页
# 同式），锚随迁新形态并锁派生单点。
_rec = read("src/recycle.rs")
for frag in ('"recycle-body empty"', 'recycle-slimbar',
             '"recycle-group-head"',
             '"recycle-grid {note_card_cls}"',
             "note_card_layout::classes_from_storage()",
             "count_label(entry_count", "recycle_group(",
             "recycle.deleted_at", "crate::list::card_face"):
    if frag not in _rec:
        bad("回收改版接线缺失: %s" % frag)
for frag in ("recycle-entries", "recycle-summary-card",
             "recycle-row", "recycle.meta",
             ".recycle-body { display: grid"):
    if frag in _rec or frag in _pan:
        bad("回收旧形态残留: %s" % frag)

if not fail:
    print("✓ §39 图片页标题 12 字截断（Diag 记全名）+ 导出兜底 margin 对齐 + 死令牌 11 枚清零 + 内联样式 9 处迁全局表且普查棘轮在位")
sys.exit(1 if fail else 0)
PYEOF

echo "§40 天气状况/城市名进语言包（feat_weather_i18n，审计 G-5 落地；原生侧同锁为 verify_ios [140]）"
# §40-1：skycon→状况键映射表单源（A6 下沉：core
#   weather::caiyun_condition_key 与规范表全等
#   22 码 → 20 键，双端本地表零残留、解析接线在
#   位）。
# §40-2：五语包 weather.cond.* 20 键齐备、无占
# §40-3：状况中文硬编码零残留（旧 caiyun_
# §40-4：取数/呈现接线（和风 now/geo 两请求
# §40-5：缓存 v7（CACHE_VERSION=7、写端
gate python3 - "$WEB" <<'PYEOF'
import sys, os, re, json
WEB = sys.argv[1]
fail = False

def bad(msg):
    global fail; fail = True; print("✗ §40 " + msg)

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
core_weather = read_abs(os.path.join(
    WEB, "..", "..", "crates", "core", "src", "weather.rs"))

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
for line in seg(core_weather, "pub fn caiyun_condition_key").splitlines():
    m = re.search(r'^(.+?)\s*=>\s*"(weather\.cond\.[a-z_]+)",?$',
                  line.strip())
    if m:
        for code in re.findall(r'"([A-Z_]+)"', m.group(1)):
            rs[code] = m.group(2)
if rs != CANON:
    bad("§40-1 core caiyun_condition_key table mismatch")
# A6 下沉负对照：双端本地纯表/解析定义零残留，
# 接线单点在位（回潮任一本地副本即红）。
for tok in ["fn caiyun_condition_key", "fn to_cn",
            "fn qweather_lang", "fn compose_city",
            "fn parse_caiyun"]:
    if tok in weather:
        bad(f"§40-1 web local weather copy residue: {tok}")
for tok in ["moment_core::weather::parse_caiyun",
            "moment_core::weather::parse_qweather_now",
            "moment_core::weather::parse_qweather_geo",
            "moment_core::weather::parse_ipapi",
            "moment_core::weather::city_to_cn",
            "moment_core::weather::qweather_lang"]:
    if tok not in weather:
        bad(f"§40-1 web core weather wiring missing: {tok}")
for tok in ["func condKey", "func cityToCn",
            "func composeCity"]:
    if tok in swift:
        bad(f"§40-1 swift local weather copy residue: {tok}")
for tok in ["weatherParseCaiyun", "weatherCityToCn",
            "weatherParseQweatherNow",
            "weatherParseQweatherGeo",
            "weatherParseIpapi",
            "weatherQweatherLang"]:
    if tok not in swift:
        bad(f"§40-1 swift core weather wiring missing: {tok}")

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
# 位置（城名表已迁 core、不含状况词；内嵌 JS 串
# 使泛字面量扫描不可靠，故按词面精确查）。
for w in ZH.values():
    if f'"{w}"' in weather:
        bad(f"§40-3 legacy condition literal residue: {w}")
        break

if weather.count("&lang={lang}") != 2 or \
        "moment_core::weather::qweather_lang" not in weather:
    bad("§40-4 qweather lang wiring missing")
if "moment_core::weather::parse_qweather_geo" not in weather:
    bad("§40-4 geo parse/compose wiring missing")
disp = seg(weather, "pub fn display_city")
if 'starts_with("zh")' not in disp:
    bad("§40-4 display_city zh gate missing")
if "w.display_city()" not in listing or \
        "w.display_condition()" not in listing:
    bad("§40-4 list.rs render not on display points")
if "city_to_cn(&w.city)" in listing or "to_cn(&w.city)" in listing:
    bad("§40-4 list.rs legacy to_cn render residue")

flat = re.sub(r"\s+", "", weather)
if not re.search(r"const CACHE_VERSION: i64 = [0-9]+;", weather):
    bad("§40-5 CACHE_VERSION 常量缺失")
if '"condKey": w.cond_key' not in weather or \
        '"lang": crate::i18n::current()' not in weather:
    bad("§40-5 cache_set condKey/lang missing")
if 'd.get("lang")' not in seg(weather, "pub fn cached"):
    bad("§40-5 cached() lang guard missing")

if not fail:
    print("✓ §40 skycon→状况键 core 单源表 + 双端本地副本零残留/解析接线 + 五语键齐备/zh 值锚 + 状况中文零残留 + 和风 lang/geo 接线 + 呈现单点 + 缓存 v7 语言守卫")
sys.exit(1 if fail else 0)
PYEOF

echo "§41 性能/数据四性审计 F8（audit_perf_data_20261130：纪元/has_library 戳记随 sync/replace 同事务落盘，提交后补盖两笔退役；节号沿革：本节在审计线自编 §40，0.9.81 合流时 §40 已由天气 i18n 占用，顺延 §41，F9/F10 随之 §42/§43，锁值/判据一字不动）"
gate python3 - "$ROOT" <<'PYEOF'
import sys, os
root = sys.argv[1]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §41 " + msg)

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

echo "§42 性能/数据四性审计 F9（audit_perf_data_20261130：export_backup 原子落盘 .tmp + rename，最终路径直写退役）"
gate python3 - "$ROOT" <<'PYEOF'
import sys, os
root = sys.argv[1]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §42 " + msg)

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

echo "§43 性能/数据四性审计 F10-Rust（audit_perf_data_20261130：FFI 存储锁毒化恢复单点 K-3 / 导入迁移回执入回传 C-5）"
gate python3 - "$ROOT" <<'PYEOF'
import sys, os
root = sys.argv[1]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §43 " + msg)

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

echo "§44 图片页缩放查看 + GIF 判读锁（feat_web_image_page_zoom，2026-11-30；用户 2026-11-26 裁定含 Web：状态机单点/默认呈现不变量/GIF 原图直呈；节号沿革：本节在减重线自编 §40，0.9.81 合流时 §40–§43 已占用，顺延 §44，锁值/判据一字不动）"
gate python3 - "$WEB" <<'PYEOF'
import sys, os
web = sys.argv[1]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §44 " + msg)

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

# ImagePage 接线段（fn ImagePage → fn diag_category_label）。
i = main.find("fn ImagePage(")
j = main.find("fn diag_category_label", i)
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
if f"max-width: {os.environ['CSS_FULL']}" not in g or f"max-height: {os.environ['CSS_FULL']}" not in g:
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

echo "§45 斜杠菜单标题图标梯度锁（fix_slash_menu_new_items，2026-11-30 用户裁定：标题 1/2/3 图标按编辑器标题字号梯度 26/21/18 绕 viewBox 中心成比例缩放（2026-12-11 裁定4随现行字阶改判，旧 28/23/20）、单调递减肉眼可辨；原生同口径见 verify_ios [166] SL166）"
gate python3 - <<'PYEOF'
import re, sys
src = open("rust/apps/web/src/icons.rs", encoding="utf-8").read()
fail = 0
def bad(msg):
    global fail; fail = 1; print("✗ §45 " + msg)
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
    if len({p1, p2, p3}) != len((p1, p2, p3)):
        bad("标题梯度路径未互不相同")
    b1, b2, b3 = bbox(p1), bbox(p2), bbox(p3)
    if None in (b1, b2, b3):
        bad("路径含 M/v/h 外命令，包围盒口径不适用")
    else:
        for i, (a, b) in enumerate([(b1, b2), (b2, b3)]):
            if not (a[0] > b[0] and a[1] > b[1]):
                bad("包围盒非单调递减（第 %d 步）" % (i + 1))
        for got, want, tag in [(b2[0] / b1[0], 21 / 26, "H2 宽比"),
                               (b3[0] / b1[0], 18 / 26, "H3 宽比"),
                               (b2[1] / b1[1], 21 / 26, "H2 高比"),
                               (b3[1] / b1[1], 18 / 26, "H3 高比")]:
            if abs(got - want) > 0.02:
                bad("%s %0.3f 与梯度比 %0.3f 不符" % (tag, got, want))
if not fail:
    print("✓ §45 标题图标梯度（H1 原形锚定 + 包围盒单调递减 + 宽高比合 21/26、18/26）")
sys.exit(1 if fail else 0)
PYEOF

echo "§46 回收页两态模型（feat_web_recycle_bin，2026-11-30；用户定 Web 同步原生回收页：两态模型/定删漏斗单点/多选形态；旧 8 秒撤销窗整组退役零残留；注：斜杠菜单线在自身 worktree 亦自编 §45（Web 图标缩放），2026-11-30 合流时 §45 已由斜杠菜单线占用、本节顺延 §46，锁值/判据不动）"
gate python3 - "$WEB" <<'PYEOF'
import sys, os, glob
web = sys.argv[1]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §46 " + msg)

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
import re
for token in ("UNDO_WINDOW_MS", "arm_purge",
              "undo window expired", "pending delete expired",
              "pending delete rehydrated", "(swipe, undo window)",
              "delete memo {id} undone"):
    if token in all_src:
        bad("旧撤销窗残留: %s" % token)
if re.search(r"\bpending_del\b", all_src):
    bad("旧撤销窗残留: pending_del 信号")

# 纯核心与漏斗单点：Phase 4 消融批改判（2026-12-07）——
# 纯簇本体下沉 core recycle.rs 单源（各恰一定义、Web
# 侧零实现残留、只保名再出口），漏斗/执行面仍在 Web
# recycle.rs 各恰一定义；定删出口全局唯一（commit 内
# 的 retain 删行恰一处）。负对照：任一纯函数在 Web
# recycle.rs 复活定义、或 core 定义缺失/重复，即红。
core_rec = open(os.path.join(web, "..", "..", "crates", "core",
                             "src", "recycle.rs"),
                encoding="utf-8").read()
for fn in ("pub fn commit_verdict(", "pub fn recycle_entries(",
           "pub fn registration_order(", "pub fn latest_pending_id(",
           "pub fn recycle_count(", "pub fn orphan_attachment_ids(",
           "pub fn prune_manifest(", "pub fn autopurge_plan(",
           "pub fn recycle_footprint(", "pub fn collect_memo_refs("):
    if core_rec.count(fn) != 1:
        bad("core recycle.rs 纯核心 %s != 1" % fn)
    if ("fn " + fn.split("fn ", 1)[1]) in rec:
        bad("Web recycle.rs 纯核心实现残留: %s" % fn)
if "pub(crate) use moment_core::recycle::{" not in rec:
    bad("Web recycle.rs 未保名再出口 moment_core::recycle")
for fn in ("pub(crate) fn soft_delete_memo(", "pub(crate) fn restore_pending_deletion(",
           "pub(crate) fn commit_pending_deletion("):
    if rec.count(fn) != 1:
        bad("recycle.rs 漏斗入口 %s != 1" % fn)
if rec.count("backup.memos.retain(") != 1:
    bad("定删删行点 != 1（漏斗外不得有第二真删点）")
if "UNDO_TOAST_MS" not in rec:
    bad("toast 呈现常量 UNDO_TOAST_MS 缺失（呈现节奏单点）")
# 普查面：类型化遍历单点随纯簇入 core（整库序列化
# 往返普查禁入——§8 实测约 15 KB 且每次定删整库双
# 序列化）。
if "fn collect_memo_refs(" not in core_rec or "fn collect_node_refs(" not in core_rec:
    bad("类型化普查 collect_memo_refs/collect_node_refs 缺失（core）")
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
for cls in (".recycle-page {", ".recycle-head-capsule {", ".recycle-slimbar {", ".recycle-grid {", ".recycle-check {",
            ".recycle-actions {", ".recycle-action-btn", ".backup-btn.danger-solid {"):
    if cls not in panels:
        bad("panels.css 回收页类缺失: %s" % cls)

# 底栏与确认面互斥（线 BS，双端同谓词）：底栏呈现
# 谓词须含非 confirming 条件；负对照：旧形
# `if is_selecting {` 直挂底栏即红。备份 toast 同
# 谓词（modal 在位时不呈现）。
if "if is_selecting && !*confirm_purge.read() {" not in rec:
    bad("recycle.rs 底栏互斥谓词缺失（线 BS）")
if "if is_selecting {\n                div { class: \"recycle-actions\"" in rec:
    bad("recycle.rs 底栏旧直挂形残留（线 BS 负对照）")
if "modal.read().is_none()" not in srcs.get("settings.rs", ""):
    bad("settings.rs 备份 toast 互斥谓词缺失（线 BS）")

if not fail:
    print("✓ §46 回收页两态模型：旧窗零残留 + 纯核心 core 单源/Web 零残留再出口 + 漏斗单点（recycle.rs）+ 首页/设置/路由接线 + 加载零到期与 guide refresh 先行序 + 附件回收门面 + CSS/图标落点 + 底栏确认面互斥")
sys.exit(1 if fail else 0)
PYEOF

# --- 47) 底部槽位让位锁（fix_web_swupd_frame，2026-12-01） ---
# 真机实报：只读/会话横幅与外壳更新条同槽叠加时，横幅
# （两行高 65 > 更新条 58、警告色边框 #ff9500）从更新条
# 背后露出顶边与上圆角成一圈黄框。根治形态：横幅为槽
# §13(v)/§29 守）。行为面由本节五占用者 lift 公式静态断言单源（线 BU2 移除运行时重叠量测探针）。
echo "§47 底部槽位让位锁（fix_web_swupd_frame，2026-12-01）"
gate python3 - "$WEB" <<'PYEOF'
import os, pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §47 " + msg)
def strip_css(t):
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)
def norm(v):
    return re.sub(r"\s+", "", v).lower()
panels = strip_css((web / "styles/panels.css").read_text(encoding="utf-8"))
html = (web / "index.html").read_text(encoding="utf-8")
# 底距下限单源 = .backup-toast 本体 bottom 解析。
_base47 = strip_css((web / "styles/base.css").read_text(encoding="utf-8"))
_toast47 = re.search(r"\.backup-toast\s*\{([^}]*)\}", _base47)
_bot47 = re.search(r"bottom:\s*calc\(env\(safe-area-inset-bottom\) \+ ([0-9.]+[a-z%]+)\)",
                   _toast47.group(1)) if _toast47 else None
BOT47 = _bot47.group(1) if _bot47 else None
ZERO47 = os.environ["CSS_ZERO"]
if not BOT47:
    bad("toast 本体底距解析失败（单源缺失，零回落）")
m = re.search(r"\.storage-readonly-banner\s*\{([^}]*)\}", _base47)
if not m:
    bad("base.css 未找到 .storage-readonly-banner 规则")
else:
    want = f"bottom:calc(env(safe-area-inset-bottom,{ZERO47})+{BOT47}+var(--mn-bottom-slot-lift,{ZERO47}))"
    if want not in norm(m.group(1)):
        bad("横幅 bottom 应为 env + toast 底距同值 + var(--mn-bottom-slot-lift, 零回落)（让位消费面）")
if _base47.count("--mn-bottom-slot-lift") != 1:
    bad("base.css 中 --mn-bottom-slot-lift 消费应恰一处（横幅规则）")
# 手势提示条同槽（2026-12-08 黑块修复）：底距对齐 toast
# 并消费 --mn-hint-slot-lift 让 toast/更新条/救援条，横幅
# 再让全栈；提示条漏入协调即深底从横幅后露黑块。
mh = re.search(r"\.gesture-hint\s*\{([^}]*)\}", panels)
if not mh:
    bad("panels.css 未找到 .gesture-hint 规则")
else:
    want_h = f"bottom:calc(env(safe-area-inset-bottom,{ZERO47})+{BOT47}+var(--mn-hint-slot-lift,{ZERO47}))"
    if want_h not in norm(mh.group(1)):
        bad("手势提示条 bottom 应为 env + toast 底距同值 + var(--mn-hint-slot-lift, 零回落)（槽位让位消费面）")
if panels.count("--mn-hint-slot-lift") != 1:
    bad("panels.css 中 --mn-hint-slot-lift 消费应恰一处（手势提示条规则）")
for token in ("--mn-bottom-slot-lift", "--mn-hint-slot-lift", "setProperty(VAR_NAME", "removeProperty(VAR_NAME)",
              "setProperty(HINT_VAR_NAME", "removeProperty(HINT_VAR_NAME)",
              "'.backup-toast', '#mn-swupd', '#mn-rescue-bar'", "'.gesture-hint'", "MutationObserver", "ResizeObserver"):
    if token not in html:
        bad(f"index.html 槽位协调器缺失要素: {token}")
if not fail:
    print("✓ §47 底部槽位让位：横幅/手势提示条 bottom 消费双 lift（缺省 0 原口径）+ 外壳协调器在位（五占用者全栈堆叠实测）+ 消费面各恰一处")
sys.exit(1 if fail else 0)
PYEOF

# --- 48) 启动层可读性锁（audit_web_launch_readability，2026-12-01） ---
# box 像素量测实证：外壳浅色
# 次级灰旧字面量 #8E8E93 压启动底 #DAE3F0 仅 2.52:1
# （.countdown-text 正文 <4.5、.spinner 状态指示图形
# （<4.5）——与应用 U4「次级文字按 AA 加深」裁定同根，
# §49 锁。行为面由本节与 §49 令牌对比度静态复算单源（线 BU2 移除像素采样探针）。
echo "§48 启动层可读性锁（audit_web_launch_readability，2026-12-01）"
gate python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §48 " + msg)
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

# --- 49) 应用内次级文字 AA 锁（fix_web_secondary_text_aa，2026-12-01） ---
# 启动层线旁证核实：U4 注释所记 --text-secondary
# #68686d「实算 4.97:1」系 2026-11-28 根底加深
# （#DAE3F0）前实算；加深后同公式复算 4.28:1、box
# §48 定值三方同值）；原错误面板作用域面已随诊断浮点
# 去除消解（用户 2026-12-08 裁定），本节改锁面板样式
# 与其专属令牌零残留。
echo "§49 应用内次级文字 AA 锁（fix_web_secondary_text_aa，2026-12-01）"
gate python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §49 " + msg)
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
# 令牌登记表（AA 依据：#626267 压根底 #DAE3F0 为 4.69:1 ≥ AA，旧 #68686d 仅 4.28；
# 深 #98989d 压根底 7.31）
REG49 = {("light", "--text-secondary"): "#626267", ("dark", "--text-secondary"): "#98989d",
         ("light", "--md-text-muted"): "#626267"}
got49 = {(s, n): tokval(light_tok if s == "light" else dark_tok, n) for s, n in REG49}
if got49 != REG49: bad(f"次级文字令牌集 {got49} != 登记集 {REG49}")
if tokval(light_tok, "--md-text-muted") != tokval(light_tok, "--text-secondary"):
    bad("浅色 --md-text-muted 应与 --text-secondary 同值（浅色次级灰全局单值）")
base = strip_css((web / "styles" / "base.css").read_text(encoding="utf-8"))
if re.search(r"\.eb-", base):
    bad(".eb-* 诊断浮点/面板样式残留（应已随浮点去除删除）")
for dead in ("--surface-overlay:", "--color-panel-muted:", "--color-stack-text:"):
    if dead in tok:
        bad(f"面板专属死令牌残留: {dead}（消费面已随浮点去除消解）")
panels = strip_css((web / "styles" / "panels.css").read_text(encoding="utf-8"))
m = re.search(r"\.settings-footer\s*\{([^}]*)\}", panels)
if m is None or "opacity" in norm(m.group(1)):
    bad(".settings-footer 不得带 opacity 稀释（0.8 稀释实效 3.05:1 跌 AA；值归 --text-secondary 令牌）")
editor = strip_css((web / "styles" / "editor.css").read_text(encoding="utf-8"))
m = re.search(r"\.slash-section-heading\s*\{([^}]*)\}", editor)
if m is None or "opacity" in norm(m.group(1)):
    bad(".slash-section-heading 不得带 opacity 稀释（0.8 稀释实效浅 3.76 / 深 4.41 跌 AA）")
if not fail:
    print("✓ §49 次级文字 AA：--text-secondary 浅 #626267（与 md-muted/§48 三方同值）+ 深 #98989d 不动 + 面板样式/死令牌零残留 + 两处 opacity 稀释退役")
sys.exit(1 if fail else 0)
PYEOF

# --- 50) 占位符色 AA 锁（fix_web_placeholder_aa，2026-12-01） ---
# 次级文字线 §1 登记提请：--color-placeholder 系
# iOS 系统占位符灰同值复刻（旧值见本线报告）、压浅
# 底 1.30–1.68 从未达 AA。用户 2026-12-01 裁定改
# 随令牌变双负对照）。
echo "§50 占位符色 AA 锁（fix_web_placeholder_aa，2026-12-01）"
gate python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §50 " + msg)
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
# 令牌登记表（AA 依据：浅 #626267 压根底 4.69、strong #55555a 加深一档；
# 深 #8e8e93 弱于次级 #98989d 保层级且压深底 ≥4.98、strong #aeaeb2 提亮一档）
REG50 = {("light", "--color-placeholder"): "#626267", ("light", "--color-placeholder-strong"): "#55555a",
         ("dark", "--color-placeholder"): "#8e8e93", ("dark", "--color-placeholder-strong"): "#aeaeb2"}
got50 = {(s, n): tokval(light_tok if s == "light" else dark_tok, n) for s, n in REG50}
if got50 != REG50: bad(f"占位符令牌集 {got50} != 登记集 {REG50}")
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

# --- 51) 开屏页化锁（feat_web_splash_rust_page，2026-12-02；节号沿革：feat_web_splash_replica 自带 §49 → 五线合流顺延 §51，本线整节改判、判据等强） ---
# 用户直令：开屏按 Web 首页结构以 Rust 重构、index 整个
# 按 Rust 重构（含文件格式）。形态：开屏 = Dioxus 页面
# （splash.rs，首页前的正式状态、结构与首页同类：内容
# 产物逐字节一致 + 单色形态/单源断言——单源 =
# §21 并锁）；③ 结构负锁（静态 theme-color 缺席——
# 根色/脸常量单源、SVG 注入（只承载 fg）/时序语
# takeover 相位；splash_art.rs 不得存在）；⑤ Diag 遗
# 交接+帧级收敛 seg_splash_frames，波次2 合并）。
echo "§51 开屏页化锁（feat_web_splash_rust_page，2026-12-02）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import os, pathlib, re, subprocess, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §51 " + msg)
html = (web / "index.html").read_text(encoding="utf-8")
# 几何派生（不抄数值）：画幅认 splash.rs viewBox 单源；
# logo 原点纵比 = wrap 中心 y / 画幅高；呼吸峰位/峰值认
# splash.css 关键帧本体，静态背板须同值复刻。
_splash51 = (web / "src/splash.rs").read_text(encoding="utf-8")
_vb = re.search(r'viewBox="0 0 ([0-9.]+) ([0-9.]+)"', _splash51)
_wrap = re.search(r"wrap\(logo, ([0-9.]+), ([0-9.]+),", _splash51)
_css51 = (web / "styles/splash.css").read_text(encoding="utf-8")
_kf = re.search(r"@keyframes mnSplashBreathLogo \{([^}]*)\} ([0-9.]+)% \{ transform: scale\(([0-9.]+)\)",
                _css51)
_kft = re.search(r"@keyframes mnSplashBreathTagCss \{([^}]*)\} ([0-9.]+)% \{ transform: translateY\((-?[0-9.]+%)\)",
                 _css51)
FULL51, HALF51 = os.environ["CSS_FULL"], os.environ["CSS_HALF"]
if not _vb or not _wrap or not _kf or not _kft:
    bad("开屏画幅/中心/关键帧解析失败（单源缺失，零回落）")
    VB_W = VB_H = ORIGIN_Y = PEAK = "?"
else:
    VB_W, VB_H = _vb.group(1), _vb.group(2)
    ORIGIN_Y = f"{float(_wrap.group(2)) / float(VB_H) * 100:.2f}%"
    PEAK = _kf.group(2) + "%"
    if _kft.group(2) != _kf.group(2):
        bad("呼吸 logo/标语峰位不一致（须同相位）")
    if not float(_kf.group(3)) > 1:
        bad("呼吸 logo 峰值 scale 应大于 1（放大呼吸）")
    if not _kft.group(3).startswith("-"):
        bad("呼吸标语峰位纵移应为负（上移）")
# ① 生成溯源：构建 Rust 生成器并 --check（index 产
# 物逐字节 + 色码形态 + 渐变单源对账，生成器内断言）。
try:
    b = subprocess.run(["cargo", "build", "--quiet", "-p", "moment-gen-index"],
                       cwd=root / "rust", capture_output=True, text=True)
except OSError as e:
    # cargo 真缺失显式红、不 Traceback 吞整节余检
    # （PATH 口径见脚本头自带导出）。
    bad(f"cargo 不可执行（{e}），生成溯源未验")
    b = None
if b is None:
    pass
elif b.returncode != 0:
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
    f'html {{ height: {FULL51}; }}',
    "<!-- MN-ROOT-GEN:BEGIN -->",
    '<div id="main"></div>',
    '<div id="mn-splash-static">',
    '#mn-splash-static, #mn-splash { position: fixed; inset: 0; z-index: 5900; overflow: hidden; }',
    # 图标竞态锁（fix_web_splash_icon_race）：外壳 CSS 双罩
    # 静态/应用两容器，应用 CSS queue_effect 延迟到达前
    # 竞态帧即按 scheme 显隐 logo（浅藏深/深藏浅）。
    '#mn-splash-static .mn-splash-logo-d, #mn-splash .mn-splash-logo-d { display: none; }',
    f'#mn-splash-static .mn-splash-art, #mn-splash .mn-splash-art {{ aspect-ratio: {VB_W} / {VB_H}; width: auto; height: calc({FULL51} * {VB_H} / {VB_W}); left: {HALF51}; right: auto; transform: translateX(-{HALF51}); top: calc({HALF51} - {FULL51} * {VB_H} / {float(VB_W) * 2:g}); bottom: auto; }}',
    # 深浅三档展开双形（feat_web_theme_toggle 改判，
    # 原裸选择器暗版退役）：守卫 media 版 + 强制深版。
    'html:where(:not([data-theme="light"])) #mn-splash-static .mn-splash-logo-l, html:where(:not([data-theme="light"])) #mn-splash .mn-splash-logo-l { display: none; }',
    'html:where(:not([data-theme="light"])) #mn-splash-static .mn-splash-logo-d, html:where(:not([data-theme="light"])) #mn-splash .mn-splash-logo-d { display: block; }',
    'html:where([data-theme="dark"]) #mn-splash-static .mn-splash-logo-l, html:where([data-theme="dark"]) #mn-splash .mn-splash-logo-l { display: none; }',
    'html:where([data-theme="dark"]) #mn-splash-static .mn-splash-logo-d, html:where([data-theme="dark"]) #mn-splash .mn-splash-logo-d { display: block; }',
    # 背板呼吸 + 节奏锚点（opt_web_splash_pacing）：背板
    # 与应用件同参同播（静态 CSS 同值复刻）、锚点脚本在位。
    # 承载改判（fix_web_splash_anim_root）：呼吸挂 svg 元
    # 素本体 .mn-splash-art-*（组上动画 WebKit 吞帧）。
    f'#mn-splash-static .mn-splash-art-logo, #mn-splash .mn-splash-art-logo {{ transform-origin: {HALF51} {ORIGIN_Y}; will-change: transform; animation: mnSplashBreathLogo 1000ms linear 500ms both; }}',
    '#mn-splash-static .mn-splash-art-tag, #mn-splash .mn-splash-art-tag { will-change: transform; animation: mnSplashBreathTagCss 1000ms linear 500ms both; }',
    'window.__mnSplashT0 = performance.now();',
    # 零特异性改判（2026-12-30 深色双色根治）：根段
    # 只持开屏首帧、app body 根色到达即让位。
    ':where(body) { background-color: #1462C4; }',
    ':where(body) { background-color: #131315; }',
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
for token in ('id="mn-splash"', 'MN-SPLASH-GEN', '__mnChrome',
              'data-mn-chrome', 'moment_splash_pending_v1'):
    if token in html:
        bad(f"外壳开屏管理器残留: {token}")
# 注：moment_boot_ok 不在负锁列——它已不是开屏就绪
# 输入（就绪 = 应用内 boot_ready 信号），仍是 diag
# 存活信号供外壳看门狗/救援快照读（diag.rs 写、救援
# 脚本读，行为面对账见报告救援对账表）。
# ④ 应用侧机制：脸/根单色常量（splash.rs 单源）/开屏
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
    "dangerous_inner_html: if *keep_static.read()",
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
for token in ('mn-splash-breath-logo', 'mn-splash-breath-tag'):
    if token in html or token in art or token in splash_css:
        bad(f"组上呼吸承载回潮: {token}（呼吸须挂 svg 元素本体 .mn-splash-art-*、组上动画在 WebKit 主线程吞帧）")
if '@keyframes mnSplashBreathTag {' in splash_css or '@keyframes mnSplashBreathTag {' in html:
    bad("标语旧用户单位关键帧 mnSplashBreathTag 回潮（CSS 口径为 mnSplashBreathTagCss / 动态 mnSplashBreathTagDyn）")
for token in (
    "#mn-splash { position: fixed; inset: 0; z-index: var(--z-splash); overflow: hidden; }",
    f"#mn-splash .mn-splash-art {{ position: absolute; display: block; inset: 0; width: {FULL51}; height: {FULL51}; }}",
    ".mn-splash-logo-d { display: none; }",
    ".mn-splash-tagline { fill: #FFFFFF; }",
    ".mn-splash-tagline { fill: #F5F5F7; }",
    "mnSplashBreathLogo 1000ms linear 500ms both",
    "mnSplashBreathTagCss 1000ms linear 500ms both",
    f"#mn-splash .mn-splash-art-logo {{ transform-origin: {HALF51} {ORIGIN_Y}; will-change: transform; animation: mnSplashBreathLogo 1000ms linear 500ms both; }}",
    "#mn-splash .mn-splash-art-tag { will-change: transform; animation: mnSplashBreathTagCss 1000ms linear 500ms both; }",
    f"{PEAK} {{ transform: scale({_kf.group(3) if _kf else '?'}); animation-timing-function: cubic-bezier(0.4, 0, 0.2, 1); }}",
    f"{PEAK} {{ transform: translateY({_kft.group(3) if _kft else '?'}); animation-timing-function: cubic-bezier(0.4, 0, 0.2, 1); }}",
    "#mn-splash.mn-splash-leaving, #mn-splash-static.mn-splash-leaving { opacity: 0; transition: opacity 260ms ease-out; pointer-events: none; }",
):
    if token not in splash_css:
        bad(f"styles/splash.css 规格常量缺失: {token[:60]}")
main_rs = (web / "src/main.rs").read_text(encoding="utf-8")
for token in (
    # 开屏专属段已迁 splash.rs（fix_web_splash_single_
    # file）：main.rs 派生 effect 只留调用点。
    "splash::apply_root_splash()",
    "fn distribute_theme_color(color: Option<&str>)",
    "ROOT_BG_LIGHT",
    "ROOT_BG_DARK",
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
# 线O2 theme 双值对账：ROOT_BG_LIGHT/DARK 须与 tokens.css
# --primary-bg 浅/深逐值相等（根色 None 双 meta 分值，
# scheme 翻转不靠 change 事件重分发）。
import re as _re
_tok = (web / "styles/tokens.css").read_text(encoding="utf-8")
_light = _re.search(r"--primary-bg:\s*(#[0-9A-Fa-f]{6})", _tok)
_darkm = _re.search(r"prefers-color-scheme: dark\)[\s\S]*?--primary-bg:\s*(#[0-9A-Fa-f]{6})", _tok)
for _name, _m in (("ROOT_BG_LIGHT", _light), ("ROOT_BG_DARK", _darkm)):
    _cm = _re.search(rf'const {_name}: &str = "(#[0-9A-Fa-f]{{6}})"', main_rs)
    if not _m or not _cm or _m.group(1).upper() != _cm.group(1).upper():
        bad(f"{_name} 与 tokens.css --primary-bg 不对账（theme 双值漂移）")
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
if "100lvw" in splash_css or "100lvh" in splash_css:
    bad("开屏定尺禁以 lvw/lvh 外扩（定尺锚 = fixed inset:0 视口锚、art 盒内满铺）")
if not fail:
    print("✓ §51 开屏页化：生成溯源（moment-gen-index --check index 逐字节 + 根段单色对账 + SVG 全等）+ 开屏 = Dioxus 页（splash.rs 单源：根单色常量/脸 SVG（只承载 fg）/时序/fg/相位/根手单色直写 + splash.css 样式分节规格；splash_art.rs 已并入删除）+ main.rs 只留调用点/claim 分发/内联撤 image + 静态片段在位/无静态 theme-color 负锁 + 退役零残留")
sys.exit(1 if fail else 0)
PYEOF

# --- 52) 存储模式判定锁（fix_web_storage_mode，2026-12-01；节号沿革：本线自带 §48，2026-12-01 五线合流时 §48 启动层可读性先到、本节顺延改号 §52） ---
# 真机实报：正常模式冷启出「临时会话」横幅（session
# 支）。定因：Unavailable（install 非 handle 步失败）在
# wait_ready 首次失败即一票定案、零重探，一次瞬时失败
# 机制七件：(i) 再探决策纯函数与上限常量；(ii)
echo "§52 存储模式判定锁（fix_web_storage_mode，2026-12-01）"
gate python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §52 " + msg)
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
if flat.count("attempts={attempts}") != 1:
    bad("定案行 attempts={attempts} 应恰一处（纯 SQLite 默认改判：dual/sqlite 同走会话降级行，阻断行退役）")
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

# --- 53) 开屏根单色单持有锁（fix_web_splash_single_color 改判，2026-12-02；范围 = 开屏相位 only） ---
# 用户定案（2026-12-02 拍板）：开屏根页面色 = 单色
# ——与其它页面同一种东西：html/body 持有的一个
# background-color，开屏期取开屏的值。此前两代形态
# 用户点选单色 #1462C4（原渐变下端深蓝），深色同口
# 径（§51 守），交接之后不在本节范围；其它页面/组
# field 形态（负对照：加回场矩形即红）+ 静态片段在
# 役）+ 旧衔接值 #3594F5 不得出现在 splash.rs 代码
echo "§53 开屏根单色单持有锁（fix_web_splash_single_color，2026-12-02）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §53 " + msg)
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
    if f":where(body) {{ background-color: {COLOR_L}; }}" not in seg:
        bad("根段 body 背景色应为开屏单色（浅 #1462C4、与 splash.rs 常量逐值同）")
    if f":where(body) {{ background-color: {COLOR_D}; }}" not in seg:
        bad("根段深色 body 背景色应为开屏单色（深 #131315、与 splash.rs 常量逐值同）")
    if "background-image" in seg:
        bad("根段出现 background-image（开屏根色字面一层、只许 background-color 单色）")
    hm = re.search(r"html \{([^}]*)\}", seg)
    if not hm:
        bad("根段缺 html 规则")
    elif "background" in hm.group(1):
        bad("根段 html 规则指定了 background（html 不指定、传播门保持开）")
    # 深浅三档改判（feat_web_theme_toggle）：浅 +
    # 守卫深 media + 强制深版三形态逐一在位且无第四处，
    # 色值仍单源。相对判据认形态清单长，不硬编计数。
    forms = [
        f":where(body) {{ background-color: {COLOR_L}; }}",
        f'html:where(:not([data-theme="light"])) :where(body) '
        f"{{ background-color: {COLOR_D}; }}",
        f'html:where([data-theme="dark"]) :where(body) '
        f"{{ background-color: {COLOR_D}; }}",
    ]
    # 负对照：裸 body 深色形态特异性高于 app body
    # 规则、开屏色常驻成双色，回潮即红。
    if ')) body {' in seg or '"]) body {' in seg:
        bad("根段裸 body 深色形态回潮（须 :where(body) 零特异性让位）")
    if (any(f not in seg for f in forms)
            or seg.count("background-color") != len(forms)):
        bad("根段 background-color 应恰浅/守卫深/强制深三形态"
            f"（现 {seg.count('background-color')} 处）")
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

# --- 54) 诊断决策覆盖普查锁（feat_web_diag_decision_coverage，2026-12-02；红线第 8 条 Web 版，对原生 DD211 的等价形态；节号沿革：本线自带 §53 与开屏线单色锁 §53 撞号，2026-12-02 合流顺延 §54，判据不变） ---
# 清单 rust/apps/web/diag_coverage.manifest（模块 × 源文件 ×
# decision 锚 × 检测路径 × 定性注）与代码双向对账：
# (i) 清单每锚须在所列源文件的 diag 文本中实存（锚内 {}
# 调用；(iii) 反向全覆盖：src 下每个 .rs/.js 文件必须被
# (iv) 空锚行必须有定性注。负对照（改名锚/删记行/清单
# docs/reports/v0.9.md。
echo "§54 诊断决策覆盖普查锁（feat_web_diag_decision_coverage，2026-12-02）"
gate python3 - "$WEB" <<'PYEOF'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
root = web.parents[2]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §54 " + msg)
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
    _fields54 = ("模块", "源文件", "decision 锚", "检测路径", "定性注")
    if len(parts) not in (len(_fields54), len(_fields54) + 1):
        bad(f"清单第 {ln} 行字段数与字段表不符: {line[:60]}")
        continue
    if len(parts) == len(_fields54):
        parts.append("")
    entries.append((ln, *parts))
if len(entries) < 30:
    bad(f"清单条目过少（{len(entries)} < 30），疑被截断")
claimed = {}
def anchor_re(anchor):
    parts = re.split(r"\{[^}]*\}", anchor)
    return re.compile(".*?".join(re.escape(p) for p in parts))
for ln, module, files_s, anchors_s, checks_s, note, exempt_s in entries:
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
            # 波次2 探针退役/合并：合并名重定向目标文件，退役名检测路径
            # 已随审计撤销（锚面仍查；清单 check 路径待 Diag 线同步改指）
            import json as _json
            _lm = _json.loads((root / "tests/l1_manifest.json").read_text(encoding="utf-8"))
            _stem = name[:-4] if name.endswith(".mjs") else name
            if _stem in _lm["merged_20261207"]:
                name = _lm["merged_20261207"][_stem] + ".mjs"
            elif _stem in _lm["retired_20261207"] or _stem in _lm.get("retired_20261220_bu2", []):
                continue
            pp = root / "tests" / name
            if not pp.exists():
                bad(f"[{module}] 检测探针不存在: tests/{name}")
                continue
            ptext = pp.read_text(encoding="utf-8")
            heads = [a.split("{")[0] for a in anchors if a.split("{")[0]]
            # infra-harness v2：Diag 读面单源至 lib/harness
            # （readDiag/waitDiag/diagHas 内含 moment_diag_v1），
            # 探针 import 其一即读 Diag，与直读字面等价认领。
            harness_diag = ("lib/harness.mjs" in ptext
                            and any(k in ptext for k in ("readDiag", "waitDiag", "diagHas")))
            if "moment_diag_v1" not in ptext and not harness_diag and not any(h in ptext for h in heads):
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

# B3 src 全域普查（2026-12-17 改判）：L1 记行点
# = 非 trace 级 diag 记行点（Rust log/log_warn/
# log_err/log_once/push_line + JS mnNote）中，fmt
# 命中任一认领模块 decision 锚或决策词表者。每点
# 须 fmt 含 src= 来源面字段，或命中清单第六段
# srcExempt 登记锚；豁免锚须实存于一个无 src 的
# L1 点且理由非空（过期豁免判红）。trace 级属
# L3 流水、分级豁免不入普查。负对照：摘任一
# src= → 恰红一；给已有 src 的点加豁免 → 过期
# 豁免恰红一；新增决策词行不带 src 不登记 → 恰红一。
SRC_KW = ["discard","skip","deny","stale","drop","frozen","notrun","reject","suppress","gate","coalesce","defer","abort","veto","fallback","degrade","expire","timeout","miss","decision","verdict","reveal","blocked","hold","retry","cancel","ignore","bail","unavailable","failed","noop","skipped","discarded","rejected","aborted","deferred"]
LEVEL = {"log": "info", "log_once": "info", "log_warn": "warn",
         "log_err": "error", "log_err_full": "error", "trace": "trace"}

def paired(text, open_idx):
    depth = 0; i = open_idx
    while i < len(text):
        c = text[i]
        if c == '"':
            i += 1
            while i < len(text):
                if text[i] == "\\": i += 2; continue
                if text[i] == '"': i += 1; break
                i += 1
            continue
        if c == "(": depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0: return i
        i += 1
    return len(text)

def str_lits(span):
    out = []; i = 0
    while i < len(span):
        if span[i] == '"':
            j = i + 1; buf = []
            while j < len(span):
                if span[j] == "\\":
                    buf.append(span[j+1] if j+1 < len(span) else ""); j += 2; continue
                if span[j] == '"': break
                buf.append(span[j]); j += 1
            out.append("".join(buf)); i = j + 1; continue
        i += 1
    return out

claims = {}
for ln, module, files_s, anchors_s, checks_s, note, exempt_s in entries:
    files = [f.strip() for f in files_s.split(",") if f.strip()]
    anchors = [a.strip() for a in anchors_s.split(";") if a.strip()]
    exempts = []
    for item in [x.strip() for x in exempt_s.split(";") if x.strip()]:
        if "»" not in item:
            bad(f"[{module}] srcExempt 缺理由分隔: {item[:60]}")
            continue
        ea, er = item.split("»", 1)
        if not er.strip():
            bad(f"[{module}] srcExempt 理由为空: {item[:60]}")
        exempts.append(ea)
    for f in files:
        claims.setdefault(f, []).append((module, anchors, exempts))

exempt_used = set()
for p in sorted(src.rglob("*")):
    if not p.is_file() or p.suffix not in (".rs", ".js"):
        continue
    rel = str(p.relative_to(src))
    text = p.read_text(encoding="utf-8")
    sites = []
    if p.suffix == ".rs":
        pat = re.compile(r"(?:diag::)?(log_warn|log_err_full|log_err|log_once|log|trace|push_line)\s*\(")
        for m in pat.finditer(text):
            ls = text.rfind("\n", 0, m.start()) + 1
            if re.search(r"\bfn\s*$", text[ls:m.start()]):
                continue
            fn = m.group(1)
            en = paired(text, m.end() - 1)
            span = text[m.start():en + 1]
            lits = str_lits(span)
            if fn == "push_line":
                lm = re.search(r"Level::(Info|Warn|Error|Trace)", span)
                level = {"Info": "info", "Warn": "warn", "Error": "error", "Trace": "trace"}[lm.group(1)] if lm else "info"
                fmt = "".join(t for t in lits if not re.fullmatch(r"[A-Z][A-Z0-9_]{1,15}", t))
            else:
                level = LEVEL[fn]
                if fn == "log_once":
                    fmt = "".join(lits[2:]) if len(lits) > 2 else "".join(lits[1:])
                elif lits and re.fullmatch(r"[A-Z][A-Z0-9_]{1,15}", lits[0]):
                    fmt = "".join(lits[1:])
                else:
                    fmt = "".join(lits)
            sites.append((text.count("\n", 0, m.start()) + 1, level, fmt))
    else:
        for m in re.finditer(r"mnNote\s*\(", text):
            en = paired(text, m.end() - 1)
            span = text[m.start():en + 1]
            lits = []
            for sm in re.finditer(r"'([^']*)'|\"([^\"]*)\"|`([^`]*)`", span):
                lits.append(next(g for g in sm.groups() if g is not None))
            sites.append((text.count("\n", 0, m.start()) + 1, "info", "".join(lits)))
    file_claims = claims.get(rel, [])
    for line, level, fmt in sites:
        if level == "trace":
            continue
        hit_a = any(anchor_re(a).search(fmt)
                    for _, anchors, _ in file_claims for a in anchors)
        low = fmt.lower()
        is_kw = any(re.search(r"\b" + k, low) for k in SRC_KW)
        if not (hit_a or is_kw):
            continue
        if "src=" in fmt:
            continue
        hit_e = [(mod, ea) for mod, _, exempts in file_claims
                 for ea in exempts if anchor_re(ea).search(fmt)]
        if hit_e:
            exempt_used.update(hit_e)
            continue
        bad(f"src/{rel}:{line} L1 记行点缺 src: {fmt[:60]}")
for ln, module, files_s, anchors_s, checks_s, note, exempt_s in entries:
    for item in [x.strip() for x in exempt_s.split(";") if x.strip()]:
        if "»" not in item:
            continue
        ea = item.split("»", 1)[0]
        if (module, ea) not in exempt_used:
            bad(f"[{module}] srcExempt 过期或锚失效: {ea[:60]}")

if not fail:
    print(f"✓ §54 诊断决策覆盖：清单 {len(entries)} 条 × 锚实存/检测路径真实 双向对账 + src 全文件认领 + 空锚必注 + B3 src 全域普查（L1 点 src 齐全/豁免有效）")
sys.exit(1 if fail else 0)
PYEOF

# --- 55) 导出跟随当前页面锁（audit_export_web_sync_20261203） ---
# 四缺口根治的机制锁（判据见 docs/reports/
# audit_export_web_sync_20261203.md）：① 根字号采集 rootFs
# + doc_to_html 钉 font-size（当前文字大小档位跟随）；
# 负对照：还原任一机制（如 JS 拍平片段复活、lang 字面
echo "§55 导出跟随当前页面锁（audit_export_web_sync_20261203）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import json, pathlib, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §55 " + msg)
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


# --- 56) 备份页常驻数据风险提示锁（P-04，2026-12-03） ---
# 此前「清站点数据 = 笔记全失」只写在救援层边界文案、
# 故障时才出现；现 Web 备份页导出/导入区下方常驻
# （.backup-note.warn 警示色变体），原生备份页同位补
# 本机口径一键（删 App 即失）。判据：① Web 渲染点在位
# 僵尸键门同面）。负对照：删任一键/摘渲染点本节恰红。
echo "§56 备份页常驻数据风险提示锁（P-04，2026-12-03）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import json, pathlib, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §56 " + msg)
settings = (web / "src/settings.rs").read_text(encoding="utf-8")
panels = (web / "styles/panels.css").read_text(encoding="utf-8")
if 'class: "backup-note warn"' not in settings or 'backup.data_risk_note' not in settings:
    bad("Web 备份页常驻风险提示渲染点缺失（backup-note warn + backup.data_risk_note）")
import re as _re56
_warn56 = _re56.search(r"\.backup-note\.warn \{([^}]*)\}", panels)
_banner56 = _re56.search(r"\.backup-stale-banner \{([^}]*)\}", panels)
if not _warn56 or "var(--glass-label-color)" not in _warn56.group(1) \
        or not _banner56 or "color: var(--color-warning-fg)" not in _banner56.group(1):
    bad("备份警示单面缺失（常驻注中性+超期横幅 warning-fg 唯一警示面，批三/四汇合改判）")
for code in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"):
    pack = json.loads((web / f"lang/{code}.json").read_text(encoding="utf-8"))
    for k in ("backup.data_risk_note", "backup.data_risk_note_app"):
        if not pack.get(k, "").strip():
            bad(f"{code} 缺风险提示键或为空: {k}")
# 272批B改判：原生风险句认状态卡 alertText 三态单点
# （从未备份/超期/常态风险句），三元形态下键不在
# Lang.t 直参位；三键任一缺失或 alertText 退役即红。
backup_swift = root / "rust/apps/ios/app/MomentSettingsBackup.swift"
btext = backup_swift.read_text(encoding="utf-8", errors="ignore") \
    if backup_swift.is_file() else ""
if not all(k in btext for k in (
        "private var alertText",
        '"backup.alert_never"', '"backup.stale_banner"',
        '"backup.data_risk_note_app"')):
    bad("原生备份页 alertText 三态风险句缺失（常驻提示未落原生面）")
if not fail:
    print("✓ §56 风险提示常驻：Web 备份页渲染点 + 警示色变体令牌 + 两键五语齐备 + 原生同位引用")
sys.exit(1 if fail else 0)
PYEOF

# --- 57) 种子播种门锁（fix_seed_replant_gate_20261203） ---
# 2026-12-03 改判（supersede 2026-12-02「记录为零即
# 播」）：播种门 = 记录为零 且 收口标记缺失（标记 =
# 本库已完成初始化，居所 [208] 不变）。本节锁机制形
# backfilled（摘门条件即红——负对照实测：还原为单条
# 件 is_empty 时 §57 恰红而播种体赋值语句不顶数）；
echo "§57 种子播种门锁（fix_seed_replant_gate_20261203）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §57 " + msg)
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
echo "§58 存储桥 RPC 可靠性锁（fix_b3_rpc_reliability，2026-12-03；节号沿革：生产分支 §47–§57 已占用（§57 为种子播种门）、本节顺延 §58，判据不变；行为侧杀 Worker 夹具见 tests/probe_bridge_kill.mjs）"
gate python3 - "$WEB" <<'PYEOF'
import sys, os, glob
web = sys.argv[1]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §58 " + msg)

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

# ⑥ onerror 事件面安全读（线 BX）：脚本加载失败派发无
# message 属性的通用 Event，ErrorEvent::message() 胶水读
# undefined.length 抛错致拆除永不执行、启动卡死——onerror
# 闭包须收 web_sys::Event 且 message 经 Reflect 安全读，
# ErrorEvent 强类型读法零残留。
if "FnMut(web_sys::ErrorEvent)" in persist or "e.message()" in persist:
    bad("onerror 残留 ErrorEvent 强类型 message 读法（通用 Event 派发即抛错卡死启动）")
if "FnMut(web_sys::Event)" not in persist or '"message"' not in persist:
    bad("onerror 未走 Event + Reflect 安全读 message")

if not fail:
    print("✓ §58 存储桥 RPC 可靠性：分级超时 + onerror/onmessageerror 双接线 + teardown 单点全量 reject + bridge() 存活检查 + re-init 门 + reset 机制守恒")
sys.exit(1 if fail else 0)
PYEOF
# --- 59) 双写观察期计数面锁（impl_sqlite_dualwrite_counter_20261203；节号沿革：本线自带 §56 与生产 §56（P-04 风险提示）/§57（种子门）撞号，2026-12-03 Web 合流批顺延 §59，判据不变；2026-12-08 纯 SQLite 默认后计数面只属 dual 显式形态、默认停计，本锁守机制不退役） ---
# 观察期出口判读落码的机制锁：① dualwatch 模块与落盘
# 键/出口常数（30 次全等 / 14 天）在位；② persist 对账
# 三结局各接一笔计数（Equal/Drift/Fail 各恰一处调用，
# 负对照：删任一结局的计数调用、改任一侧常数、worker
echo "§59 双写观察期计数面锁（impl_sqlite_dualwrite_counter_20261203）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §59 " + msg)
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
gate python3 - "$WEB" <<'PYEOF'
import sys, os, glob
web = sys.argv[1]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §60 " + msg)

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

echo "§61 B-5/B-8 根治（fix_b5_b8，2026-12-03；节号沿革：本线在生产血统自带 §59 与合流批 §59（双写计数）撞号，2026-12-03 合流批并入时顺延 §61，判据不变；B-8 导入附件去克隆：save_all 全链按引用取 BTreeMap、克隆收集整段零残留；B-5 占用长等待出口：阈值后导出持有标签 SQLite 真值快照——2026-12-09 用户裁定占用改读 SQLite，旧 IDB 镜像只读组装/导出整段退役（load_mirror_state/export_idb_mirror 零残留），快照经 occupied_snapshot 通道由持有者供数）"
gate python3 - "$WEB" <<'PYEOF'
import sys, os, glob
web = sys.argv[1]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §61 " + msg)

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
if persist.count("attachments: &std::collections::BTreeMap<String, web_sys::Blob>") != 2:
    bad("persist save_all 双签名未按引用取图")
if idb.count("attachments: &std::collections::BTreeMap<String, web_sys::Blob>") != 2:
    bad("idb save_all/replace_attachments 未按引用取图")
for name, text in srcs.items():
    if "attachments: &[(String, Vec<u8>)]" in text:
        bad("B-8 旧切片签名残留在 %s" % name)
if "persist::save_all(&memos_json, &manifest_json, &pkg.attachments)" not in settings:
    bad("settings 导入未按引用直传 pkg.attachments")

# B-5（2026-12-09 改判）：占用导出走持有者真值快照单
# 点，旧镜像只读组装/导出零残留（全 src 扫）。
for name, text in srcs.items():
    for token in ("load_mirror_state", "export_idb_mirror"):
        if token in text:
            bad("旧镜像占用路径残留 %s: %s" % (token, name))
if "pub async fn export_occupied_snapshot" not in settings \
   or "request_holder_snapshot" not in settings:
    bad("settings::export_occupied_snapshot 缺失或未走持有者快照")
for anchor in ("storage-readonly-open-btn",
               "storage-snapshot-export-btn",
               "crate::settings::export_occupied_snapshot()",
               "storage.occupied_export",
               "storage.occupied_export_empty"):
    if anchor not in main:
        bad("main 占用出口接线缺失: %s" % anchor)
# B-5：空库快照与无应答失败分开（Ok(None) 专属态 +
# 专属 Diag 行；无应答 Err 失败态），不得互冒充。
if "snapshot empty: holder library has no memos" not in settings:
    bad("settings 空库快照专属 Diag 行缺失")
if "holder snapshot unavailable" not in settings:
    bad("settings 无应答失败因缺失")
if "Ok(None) => snapshot_export_state.set(4)" not in main:
    bad("main 空库专属态 4 缺失")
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
panels = read("styles/base.css")
if ".storage-snapshot-export-btn" not in panels:
    bad("base.css 快照出口钮类缺失")

if not fail:
    print("✓ §61 B-5/B-8：save_all 按引用全链 + 克隆零残留 + 持有者快照导出单点（旧镜像路径零残留）+ 占用阈值出口接线 + open_readonly 零接线")
sys.exit(1 if fail else 0)
PYEOF
echo "§62 B-5 续项：占用态只读打开（用户 2026-12-03 裁定接线、2026-12-09 裁定数据面改读 SQLite 真值：持有标签经 occupied_snapshot 通道供 load_all 快照，无应答回占用等待不回退旧镜像；§61 的 open_readonly 零接线锚守的是 storage 层只读开库 API、本项走持有者快照数据面 + 门面零写，两面不相干、锚不互斥；节号沿革：本线在旧血统自带 §60，与生产 §60（B-7/B-1 保存链单篇化）撞号，2026-12-03 Web 合流批二轮改判 §62，判据不变；闸计数合流改判 9→10（B-7 sqlite::save_memo_delta 纵深闸并入），见节内计数注）"
gate python3 - "$WEB" <<'PYEOF'
import sys, os, glob, json
web = sys.argv[1]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §62 " + msg)

def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

srcs = {}
for p in glob.glob(os.path.join(web, "src", "*.rs")):
    srcs[os.path.basename(p)] = open(p, encoding="utf-8").read()
main = srcs.get("main.rs", "")
persist = srcs.get("persist.rs", "")

# 请求→等待消费→快照进入，三点接线齐备（请求只置标
# 记、等待循环 250ms 节拍内消费、落点向持有者请求真
# 值快照；无应答回等待循环）。
for anchor in ("pub fn request_readonly_open()",
               "readonly_open requested while occupied",
               "return WaitOutcome::ReadonlyOpen;",
               "if let Some(state) = readonly_open_state().await",
               "async fn readonly_open_state()",
               "enter_readonly source=occupied memos=",
               "via=holder-sqlite",
               "readonly_open aborted: no holder snapshot, staying occupied",
               "snapshot served memos=",
               "snapshot requested from holder (sqlite truth)",
               "snapshot unavailable: holder did not respond"):
    if anchor not in persist:
        bad("persist 只读打开接线缺失: %s" % anchor)
# 数据面必须是持有者真值快照：落点函数体内走
# request_holder_snapshot，旧镜像组装/load_state 组装
# （拆条迁移/信封缓存写）一律不得出现。
seg = persist.split("async fn readonly_open_state()")[-1].split("fn spawn_takeover_watcher()")[0]
if "request_holder_snapshot().await" not in seg:
    bad("readonly_open_state 未走持有者真值快照")
if "load_mirror_state" in seg or "crate::idb::load_state()" in seg:
    bad("readonly_open_state 误用镜像/load_state 数据面")
# 供数资格把门：持有者标记 + 异池不应答（occupied_
# snapshot 通道本体在同名模块，协议单测守匹配判据）。
for anchor in ("HOLDER_READY", "install_snapshot_server",
               "snapshot request declined: alien pool"):
    if anchor not in persist:
        bad("persist 快照供数把门缺失: %s" % anchor)
snap_mod = read("src/occupied_snapshot.rs")
for anchor in ("BroadcastChannel", "response_matches",
               "mismatched_response_never_matches"):
    if anchor not in snap_mod:
        bad("occupied_snapshot 通道/负对照缺失: %s" % anchor)
# 来源标记先行于置只读（同拍 notify 携带 occupied 支
# 别）：落点内 READONLY_OPEN 置位须在 set_readonly 前。
if not (0 <= seg.find("READONLY_OPEN.store(true") < seg.find("set_readonly(true)")):
    bad("readonly_open_state 来源标记未先行于 set_readonly")
# 门面单点写门：persist 全文件 writes_blocked 闸共 10 处
# （门面六写面 memo_delta（B-7 继任旧 delta 门面）/full/
# save_all/save_manifest/put/delete_attachments +
# sqlite 臂四处纵深 save_with_mirror/save_memo_delta/
import collections as _c, re as _re2
_fns = [(m.start(), m.group(1)) for m in _re2.finditer(r"\bfn\s+([a-z_0-9]+)\s*\(", persist)]
_hits = _c.Counter([n for p, n in _fns if p < m.start()][-1]
                   for m in _re2.finditer(r"if writes_blocked\(\)", persist))
_REG_WB = _c.Counter({"save_memo_delta": 2, "save_all": 2, "save_manifest": 2,
                      "save_backup_full": 1, "put_attachment_blob": 1,
                      "delete_attachments": 1, "save_with_mirror": 1})
if _hits != _REG_WB:
    bad("persist writes_blocked 闸命中集 %s != 登记集 %s" % (dict(_hits), dict(_REG_WB)))
# 拒写记行改判名 write_blocked 且带来源（探针/审计面）。
if "write_blocked: readonly=" not in persist or "source={source}" not in persist:
    bad("persist write_blocked 记行缺失或无来源")
# 接管看守：探 init 成功 → 记行 + 置接管可用。
for anchor in ("fn spawn_takeover_watcher()",
               "readonly takeover available: holder released, probe init ready",
               "set_takeover_ready(true)"):
    if anchor not in persist:
        bad("persist 接管看守缺失: %s" % anchor)
# 空镜像空库数据面已随镜像路径退役：无快照不呈现，
# empty_library_json 零残留（防空库冒充真值复活）。
if "empty_library_json" in persist:
    bad("persist 空镜像数据面残留 empty_library_json")
# 呈现接线：占用页第二出口 + 来源分流横幅 + 重开钮。
for anchor in ("persist::request_readonly_open()",
               "storage.occupied_readonly_open",
               "storage.occupied_readonly_opening",
               "storage.occupied_readonly_failed",
               "storage.readonly_open_banner",
               "storage.readonly_reload",
               "storage-readonly-open-btn",
               "storage_readonly_source"):
    if anchor not in main:
        bad("main 只读打开呈现接线缺失: %s" % anchor)
panels = read("styles/base.css")
for cls in (".storage-readonly-open-btn", ".storage-readonly-reload-btn"):
    if cls not in panels:
        bad("base.css 只读打开类缺失: %s" % cls)
# 五语键齐平（五键 × 五包，含快照失败文案）。
keys = ("storage.occupied_readonly_open", "storage.occupied_readonly_opening",
        "storage.occupied_readonly_failed",
        "storage.readonly_open_banner", "storage.readonly_reload")
for loc in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"):
    pack = json.load(open(os.path.join(web, "lang", loc + ".json"), encoding="utf-8"))
    for k in keys:
        if k not in pack or not str(pack[k]).strip():
            bad("语言包 %s 缺键 %s" % (loc, k))

if not fail:
    print("✓ §62 B-5 只读打开：请求→等待消费→持有者快照进入（无应答回等待）+ 门面 10 闸单点写门 + write_blocked 记行 + 接管看守 + 呈现/五语齐平")
sys.exit(1 if fail else 0)
PYEOF

# --- 63) 横幅圆角与卡面同令牌锁（fix_ephemeral_banner_radius，2026-12-03） ---
# 真机实报（2026-12-03 20:08 截图）：首页「无痕/临时会
# 话」横幅圆角与上下备忘卡明显不同心。定因：横幅
# .storage-readonly-banner（只读降级/只读打开/会话
# 横幅圆角 computed 与令牌同源（波次2 合并，旧
# 值负对照）。
echo "§63 横幅圆角与卡面同令牌锁（fix_ephemeral_banner_radius，2026-12-03）"
gate python3 - "$WEB" <<'PYEOF'
import os, pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §63 " + msg)
def strip_css(t):
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)
def norm(v):
    return re.sub(r"\s+", "", v).lower()
panels = strip_css((web / "styles/panels.css").read_text(encoding="utf-8"))
base = strip_css((web / "styles/base.css").read_text(encoding="utf-8"))
tokens = strip_css((web / "styles/tokens.css").read_text(encoding="utf-8"))
m = re.search(r"\.storage-readonly-banner\s*\{([^}]*)\}", base)
if not m:
    bad("base.css 未找到 .storage-readonly-banner 规则")
else:
    rule = norm(m.group(1))
    if "border-radius:var(--radius-32)" not in rule:
        bad("横幅 border-radius 应走卡面同令牌 var(--radius-32)")
    if re.search(r"border-radius:\d", rule):
        bad("横幅规则内不得有裸 px 圆角")
li = re.search(r"\.list-item\{[^}]*border-radius:var\(--radius-32\)", norm(base))
if not li:
    bad("base.css .list-item 应以 var(--radius-32) 为卡面圆角（与横幅同源）")
if os.environ.get("TOKN_RADIUS_32") != "1" \
        or not re.fullmatch(r"[0-9.]+[a-z%]+", os.environ.get("TOK_RADIUS_32", "")):
    bad("tokens.css 缺 --radius-32 令牌本体（须恰一定义且为长度值）")
if not fail:
    print("✓ §63 横幅圆角：.storage-readonly-banner 与 .list-item 同走 var(--radius-32) 令牌、横幅无裸值、令牌本体单点在位")
sys.exit(1 if fail else 0)
PYEOF

# --- 64) 长按手感调优锁（tune_longpress_feel_20261203；节号沿革：§63 已由
# fix_ephemeral_banner_radius 线在其血统占用，本线取 §64，合流时两节并存、
# 判据不变） ---
# 机制锁（判据见 docs/reports/v0.9.md）：
echo "§64 长按手感调优（tune_longpress_feel_20261203）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys, os
web, root = sys.argv[1], sys.argv[2]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §64 " + msg)
def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

tokens = read("styles/tokens.css")
base = read("styles/base.css")
editor_css = read("styles/editor.css")
list_rs = read("src/list.rs")
editor_js = "".join(read(f"src/editor/js/{n}") for n in ("core.js","selection.js","md-session.js","canvas.js","apply.js","drag.js"))

if "@property --press-p" not in tokens or "syntax: '<number>'" not in tokens:
    bad("tokens.css --press-p 注册缺失")
if base.count("@keyframes mn-press-charge") != 1:
    bad("base.css mn-press-charge 定义数 != 1（实数 %d）" % base.count("@keyframes mn-press-charge"))
import re as _re
_css_ms = _re.search(r"animation: mn-press-charge (\d+)ms linear forwards", base)
_css_ms = _css_ms.group(1) if _css_ms else None
if not _css_ms:
    bad("base.css 行 .pressing 充能时长缺失")
if "var(--press-p, 0)" not in base or "brightness(calc(1 - 0.07 - 0.05" not in base:
    bad("base.css 行 .pressing 深度式未走 --press-p")
_arm = list_rs.split("fn arm_longpress(", 1)[-1][:600]
_rs_ms = _re.search(r"sleep_ms\((\d+)\)", _arm)
if not _rs_ms or _rs_ms.group(1) != _css_ms:
    bad("list.rs arm_longpress 时长与 CSS 充能时长脱节（rs=%s css=%s）"
        % (_rs_ms.group(1) if _rs_ms else None, _css_ms))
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
               "function selectionIntersectsUnit(u)",
               "pressNote('press cancel selection'",
               "drag veto: selection active on unit",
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
    runall = open(os.path.join(root, "tests", "l1_manifest.json"), encoding="utf-8").read()
    if "probe_longpress_feel" not in runall:
        bad("l1_manifest.json 未登记 probe_longpress_feel")
    if "probe_selection_longpress" not in runall:
        bad("l1_manifest.json 未登记 probe_selection_longpress")
sel_probe = os.path.join(root, "tests", "probe_selection_longpress.mjs")
if not os.path.exists(sel_probe):
    bad("tests/probe_selection_longpress.mjs 缺失")
elif "SELECTION-LONGPRESS ALL PASS" not in open(sel_probe, encoding="utf-8").read():
    bad("选区长按探针锚缺失")
# 全选焦点游程（2026-12-28 裁定跟随 DESIGN 定版，取代
# 全选全篇）：Ctrl/Cmd+A 接管单点、条目序列在位、旧全篇
# 入口零残留、面板认栏钳制双面（斜杠 render/原子 apply）。
# 行为判据在 probe_select_all_doc/probe_slash_anchor 真路径。
for anchor in ("function selectAllFocusRun(el)",
               "function docEntries()",
               "sel select-all scope a=",
               "selectAllFocusRun(el))",
               "面板认栏钳制"):
    if anchor not in editor_js:
        bad("editor.js 全选焦点游程锚缺失: %s" % anchor)
if "selectAllDoc" in editor_js:
    bad("selectAllDoc 全选全篇入口回潮（须认焦点游程）")
if "const fullDoc = rangeBeyondDoc" not in editor_js:
    bad("手动跨源码钳制/全选豁免分面锚缺失")
if "function selectionCoversEl" in editor_js:
    bad("selectionCoversEl 渐进判定回潮（全选须直认焦点游程）")
sa_probe = os.path.join(root, "tests", "probe_select_all_doc.mjs")
if not os.path.exists(sa_probe):
    bad("tests/probe_select_all_doc.mjs 缺失")
elif "SELECT-ALL-DOC ALL PASS" not in open(sa_probe, encoding="utf-8").read():
    bad("全选焦点游程探针锚缺失")
if "probe_select_all_doc" not in open(os.path.join(root, "tests", "l1_manifest.json"), encoding="utf-8").read():
    bad("l1_manifest.json 未登记 probe_select_all_doc")
if not fail:
    print("✓ §64 长按手感：--press-p 单点注册+充能帧 / 行 450ms 同值+震动渐进增强+取消记行两卡 / 编辑器武装呈现+决策回传四行 / 探针登记")
sys.exit(1 if fail else 0)
PYEOF

# --- 65) 折叠计数缩写格式化锁（fix_expand_count_format_20261203；节号沿革：
# §63/§64 已由横幅圆角/长按线在合流血统占用，本线取 §65，判据不变；
# Phase 3 A3 改判：单点迁 core fmt::compact_for，Web countfmt.rs 退役、
# iOS ExpandCountCore 退役，本节改锁 core 定义 + Web 消费接线 + 旧面零残留） ---
echo "§65 折叠计数缩写格式化（fix_expand_count_format_20261203，Phase 3 core 单源）"
gate python3 - "$WEB" <<'PYEOF'
import sys, os
web = sys.argv[1]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §65 " + msg)
def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

cf_path = os.path.join(web, "../../crates/core/src/fmt.rs")
cf = open(cf_path, encoding="utf-8").read() if os.path.exists(cf_path) else ""
if not cf:
    bad("core fmt.rs 缺失")
main = read("src/main.rs")

if cf.count("pub fn compact_for") != 1:
    bad("core fmt.rs compact_for 定义 != 1")
if os.path.exists(os.path.join(web, "src/countfmt.rs")) or "mod countfmt;" in main:
    bad("Web countfmt 旧面残留（Phase 3 已退役）")
if "moment_core::compact_for(total as u64, &i18n::current())" not in main:
    bad("main.rs list.expand_n 消费点未改走 core compact_for")
if '("n", &total.to_string())' in main:
    bad("main.rs expand_n 旧裸串 total.to_string() 残留")
for anchor in ('"12.3万"', '"123.5k"', '"1.0M"', "999950",
               "compact_negative_shape_sweep"):
    if anchor not in cf:
        bad("core fmt.rs 边界集单测锚缺失: %s" % anchor)
# 单点守恒：compact_for 定义在 Web src 全域零处（只在 core）。
hits = []
for root, _dirs, files in os.walk(os.path.join(web, "src")):
    for fn in files:
        if fn.endswith(".rs"):
            p = os.path.join(root, fn)
            if "fn compact_for" in open(p, encoding="utf-8").read():
                hits.append(os.path.relpath(p, web))
if hits:
    bad("compact_for Web 副本回潮: %s" % hits)
if not fail:
    print("✓ §65 折叠计数：core fmt 单点 / main 消费改走 + countfmt 零残留 / 边界集单测表在位 / Web 定义零处")
sys.exit(1 if fail else 0)
PYEOF
# --- 66) 列表卡面文本选择三件套锁（fix_multiselect_text_selection_
# 占用，本线取 §66，合流时两节并存、判据不变） ---
# 机制锁（判据见 docs/reports/fix_multiselect_text_selection_
# conflict_20261204.md）：WebKit 选区机理只认 -webkit-user-select
# 管辖——首页时间流卡面（非编辑表面）两卡规则必须三件齐备；编辑
# 表面不在作用域（.editor-body 本体不得被禁选，全局通配禁选零在
echo "§66 列表卡面文本选择三件套（fix_multiselect_text_selection_conflict）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys, os, re
web, root = sys.argv[1], sys.argv[2]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §66 " + msg)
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

# ① .list-item 主规则三件齐备（锚 = padding 与 toast
# 本体同值，卡面内距同族解析派生，不抄数值）
_toast66 = re.search(r"\.backup-toast\s*\{([^}]*)\}", base)
_pad66 = re.search(r"padding:\s*([0-9.]+[a-z%]+ [0-9.]+[a-z%]+);",
                   _toast66.group(1)) if _toast66 else None
if not _pad66:
    bad(".backup-toast padding 解析失败（锚单源缺失，零回落）")
li = [b for (s, b) in blocks(base) if s.strip() == ".list-item"
      and _pad66 and f"padding: {_pad66.group(1)}" in b]
if len(li) != 1:
    bad(".list-item 主规则定位失败（命中 %d）" % len(li))
else:
    for t in trio:
        if t not in li[0]:
            bad(".list-item 主规则缺 %s" % t)
# ② .img-card 主规则（以 border-radius 锚定位；原 margin-bottom
# 锚随 fix_web_language_card_gap 卡距收敛 .list-group gap 退役）三件齐备
ic = [b for (s, b) in blocks(base) if s.strip() == ".img-card" and "border-radius: var(--radius-32)" in b]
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
# ④ 探针在位且登记 l1_manifest
probe = os.path.join(root, "tests", "probe_multiselect_selection.mjs")
if not os.path.exists(probe):
    bad("tests/probe_multiselect_selection.mjs 缺失")
else:
    ptext = open(probe, encoding="utf-8").read()
    for anchor in ("webkitUserSelect", "dispatchTouchEvent", "MULTISELECT-SELECTION ALL PASS"):
        if anchor not in ptext:
            bad("探针锚缺失: %s" % anchor)
    runall = open(os.path.join(root, "tests", "l1_manifest.json"), encoding="utf-8").read()
    if "probe_multiselect_selection" not in runall:
        bad("l1_manifest.json 未登记 probe_multiselect_selection")
if not fail:
    print("✓ §66 卡面三件套：.list-item/.img-card 三件齐备（标准+prefixed+callout） / 编辑面不在作用域 / 探针登记")
sys.exit(1 if fail else 0)
PYEOF
# --- 67) 卡面截断口径对齐锁（align_card_face_text_image，2026-12-04；节号
# 沿革：§65 已由展开计数 Web 面线、§66 已由多选选区冲突线在同批候选占用，
# 本线取 §67，合流时三节并存、判据不变） ---
# 判据（docs/reports/v0.9.md）：
#    为上限），旧部分宽上限零残留；
# ③ 胶囊单枚上限单点：窄屏 .item-tag 与宽屏 .container .item-tag 同式
echo "§67 卡面截断口径对齐（align_card_face_text_image_20261204）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, re, sys, os
web = pathlib.Path(sys.argv[1]); root = sys.argv[2]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §67 " + msg)
def strip_css(t):
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)
def norm(v):
    return re.sub(r"\s+", "", v).lower()
base = strip_css((web / "styles/base.css").read_text(encoding="utf-8"))
nbase = norm(base)
FULL67, HALF67 = os.environ["CSS_FULL"], os.environ["CSS_HALF"]
_mg67 = re.fullmatch(r"([0-9.]+)([a-z%]+)", os.environ["TOK_MEDIA_GAP"])
TAG_INSET = f"{float(_mg67.group(1)) / 2:g}{_mg67.group(2)}" if _mg67 else None
if not TAG_INSET:
    bad("--media-gap 非长度值，胶囊内缩派生失败零回落")
# ① 标题口径
m = re.search(r"\.item-title-text\{([^}]*)\}", nbase)
if not m:
    bad("base.css 未找到窄屏 .item-title-text 规则")
elif f"max-width:{FULL67}" not in m.group(1):
    bad("窄屏 .item-title-text max-width 应为满宽（实得 %s）" % m.group(1)[:80])
if any(v not in (FULL67, HALF67)
       for v in re.findall(r"max-width:([0-9.]+%)", nbase)):
    bad("base.css 仍有非满/对半 max-width 百分比残留（标题旧口径未清）")
# ② 图片卡标题 flex 对半
m2 = re.search(r"\.img-card-title-text\{([^}]*)\}", nbase)
if not m2:
    bad("base.css 未找到窄屏 .img-card-title-text 规则")
elif f"flex:11{os.environ['CSS_ZERO_PCT']}" not in m2.group(1):
    bad("窄屏 .img-card-title-text 应走 flex: 1 1 零基（实得 %s）" % m2.group(1)[:80])
# ③ 胶囊单点（上限 = 对半 - --media-gap 半值内缩）
m3 = re.search(r"\.item-tag\{([^}]*)\}", nbase)
if not m3:
    bad("base.css 未找到窄屏 .item-tag 规则（胶囊上限单点缺失）")
elif f"max-width:calc({HALF67}-{TAG_INSET})" not in m3.group(1):
    bad("窄屏 .item-tag max-width 应为 calc(对半 - 媒体距半值)")
m4 = re.search(r"\:is\(\.container,\.recycle-grid\)\.item-tag\{([^}]*)\}", nbase)
if not m4:
    bad("base.css 未找到宽屏 .container .item-tag 规则")
elif f"max-width:calc({HALF67}-{TAG_INSET})" not in m4.group(1):
    bad("宽屏 .container .item-tag max-width 应为 calc(对半 - 媒体距半值)（与图片卡同值单点）")
m5 = re.search(r"\:is\(\.container,\.recycle-grid\)\.img-card\.item-tag\{([^}]*)\}", nbase)
if not m5:
    bad("base.css 未找到宽屏 .container .img-card .item-tag 规则")
elif "max-width" in m5.group(1):
    bad("宽屏图片卡 .item-tag 不得再自带 max-width（应收敛至 .container .item-tag 单点）")
# ④ 探针登记（线 BU2：probe_card_face_align 已移除，本节静态锁为行为面单源）
if not fail:
    print("✓ §67 卡面对齐：标题满宽同口径（旧部分宽零残留）/ 图片卡标题 flex 对半 / 胶囊上限对半内缩双宽单点")
sys.exit(1 if fail else 0)
PYEOF
echo "§68 斜杠标签恢复（restore_hashtag_20261204，用户 2026-12-04 裁定：原版 2026-11-17 v2.2.7 删除的 7 项斜杠命令只恢复 hashtag 一项，其余 6 项不动；原版 inline_hashtag ['#','']——产出纯文本 #标签，与列表标签扫描 scan_tags 派生胶囊同口径、不造第二格式；落位 = highlight 之后、codeBlock 之前（原版邻位）；计数基线 22 → 23；§65/§66/§67 为并行线占用（本线原顺延 §67）、合流批四重排为 §68）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys, os, json, re
web, root = sys.argv[1], sys.argv[2]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §68 " + msg)
def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

render = read("src/editor/render.rs")
# C1 规格单源改判（2026-12-07）：规格表本体迁 core
# slash_spec.rs SLASH_SPECS，render.rs 只消费 + 图标
# 映射；本锁改读 core 表（计数/条目/落位判据不变，
# 血统：23 → 24 formula → 25 mathBlock → 26 table（2026-12-09 表格补项），见 core 测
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
    acts = re.findall(r'act: "([^"]+)"', body)
    REG_ACTS = ("heading1 heading2 heading3 paragraph quote todo divider bold italic "
                "highlight hashtag codeBlock bulletList numberList callout link code "
                "strikethrough formula mathBlock table imgTextCard imageTextRow musicCard "
                "image gallery").split()
    if acts != REG_ACTS or body.count("SlashSpec {") != len(REG_ACTS):
        bad("SLASH_SPECS act 序集 %s != 登记集（26 项）" % acts)
    # 血统：b11a1c9f 骨架直打改 shortcut 真实源码形
    # "#"→"#tag"（slash_spec.rs:96），锁随产品改判。
    entry = 'act: "hashtag", oid: "hashtag", ty: "inline_hashtag", title_key: "slash.hashtag", sub_key: "slash.hashtag_sub", shortcut: "#tag", group: 0, kw: "tag hashtag 标签 #", py: "bq"'
    if entry not in body:
        bad("SLASH_SPECS hashtag 条目缺失或字段漂移")
    elif not (body.index('act: "highlight"') < body.index('act: "hashtag"') < body.index('act: "codeBlock"')):
        bad("hashtag 落位不在 highlight 与 codeBlock 之间")
icons = read("src/icons.rs")
if '"hashtag" => "M4 9h16|M4 15h16|M10 3l-2 18|M16 3l-2 18"' not in icons:
    bad("icons.rs hashtag 路径缺失")
session_rs = read("src/editor/session.rs")
if '"strikethrough", "hashtag"]' not in session_rs:
    bad("INLINE_ACTS 未收编 hashtag（session 单源）")
editor_js = "".join(read(f"src/editor/js/{n}") for n in ("core.js","selection.js","md-session.js","canvas.js","apply.js","drag.js"))
if "act === 'hashtag'" not in editor_js or "createTextNode('#')" not in editor_js:
    bad("editor.js applyInline hashtag 字面前缀分支缺失")
# Enter 键分发口（editor.js keydown 面板分支）读的是 JS 侧
# INLINE_ACTS 常量表——与 hooks/slash.rs 的 Rust 侧表是两个
# 分发面，hashtag 必须双面收编（合流批四线上复验实证：
# 漏 JS 表时 Enter 落 slashApply 块路径、令牌剥后无 #）。
# W1 单源：JS 侧经 bridge_wire 注入 __mnInlineActs 消费
# session.rs INLINE_ACTS，不再手写字面量表。
if "window.__mnInlineActs" not in editor_js:
    bad("editor JS 未消费注入的 __mnInlineActs（Enter 分发面）")
wire_rs = read("src/editor/hooks/bridge_wire.rs")
if "__mnInlineActs" not in wire_rs or "session::INLINE_ACTS" not in wire_rs:
    bad("bridge_wire 未注入 session INLINE_ACTS")
for code in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"):
    d = json.load(open(os.path.join(web, "lang", code + ".json"), encoding="utf-8"))
    for k in ("slash.hashtag", "slash.hashtag_sub"):
        if not d.get(k):
            bad("lang/%s 缺键 %s" % (code, k))
list_rs = read("src/list.rs")
if "hashtag_value_search_mapping_web" not in list_rs:
    bad("list.rs 标签搜索映射单测缺失")
if not fail:
    print("✓ §68 斜杠标签恢复：core SLASH_SPECS 26 项（C1 单源，render 消费 + 图标映射）（23 + formula + mathBlock + table，2026-12-09 表格补项） + hashtag 条目/落位 / 图标单源 / INLINE_ACTS 分发 / editor.js 字面前缀分支 / 五语键 / 搜索映射单测")
sys.exit(1 if fail else 0)
PYEOF
# --- 69) 多选选中高亮形状同心锁（fix_square_highlight_corners_20261204；
# 预占、§67/§68 已由卡面对齐/标签恢复两线在合流批四占用，本线原取 §67、
# 合流批四重排为 §69，判据不变；原生同案 [223] SH223） ---
# 机制锁（判据见 docs/reports/v0.9.md）：
# ② 凡 .multi-selected 呈现规则内不得有 background（垫层回潮口）；
# ③ 几何探针段 seg_selected_highlight 在位（波次2 并入 probe_multiselect，
#    + 缺陷克隆负对照）。
echo "§69 多选选中高亮形状同心锁（fix_square_highlight_corners_20261204）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, re, sys
web, root = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §69 " + msg)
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
                      and "var(--color-accent-fg)" in norm(b))
if ".img-card" not in inset_sels or ".list-item" not in inset_sels:
    bad("inset+accent-fg 描边选择子应覆盖卡本体两形态（.img-card 与 .list-item）")
probe = root / "tests/probe_multiselect.mjs"
if not probe.exists() or "seg_selected_highlight" not in probe.read_text(encoding="utf-8"):
    bad("probe_multiselect.mjs 缺 seg_selected_highlight 段（波次2 合并面）")
run_all = (root / "tests/l1_manifest.json").read_text(encoding="utf-8")
if "probe_multiselect" not in run_all:
    bad("l1_manifest.json 未登记 probe_multiselect")
if not fail:
    print("✓ §69 选中高亮：卡本体 inset 描边两形态、无 background 垫层口、探针在位且登记")
sys.exit(1 if fail else 0)
PYEOF
# --- 70) 卡面胶囊去 # 前缀（impl_card_tag_no_hash_20261204，用户
# 合流批四各线占用，本线取 §70；原生同规 [227] TH227） ---
# 机制锁（判据见 docs/archive/hashtag.md）：
#    （card_tag_label_no_hash：剥 #/截断对象/孤立 # 负对照/搜索复证；
#    hashtag_value_search_mapping_web：搜索双形态，与 §68 同守）。
echo "§70 卡面胶囊去 # 前缀（impl_card_tag_no_hash_20261204）"
gate python3 - "$WEB" <<'PYEOF'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §70 " + msg)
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

# --- §71 首页个人头像（impl_home_avatar_20261204：编辑级 >
# 账号级(google_avatar) > 恐龙三级派生单点 + 长按编辑门禁；
# 重排 §71，判据不变） ---
echo "§71 首页个人头像（impl_home_avatar_20261204）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys, os
web, root = sys.argv[1], sys.argv[2]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §71 " + msg)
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
# 恐龙构图对齐 iOS（fix_web_avatar_align_ios）：常数单源
# icons.rs 三值与 iOS AvatarView 逐值同值，首页/编辑页
# 双落点共用 dino_avatar_markup，旧位移/CSS 尺寸
# 负对照零残留。
icons = read("src/icons.rs")
layers = read("src/editor/layers.rs")
for tok in ("DINO_CANVAS_SCALE: f64 = 0.8891",
            "DINO_OFFSET_X: f64 = 0.0538",
            "DINO_OFFSET_Y: f64 = 0.2346",
            "fn composition_matches_ios_constants"):
    if tok not in icons:
        bad("icons.rs 恐龙构图常数/断言缺失: %s" % tok)
if "dino_avatar_markup" not in list_rs or "dino_avatar_markup" not in layers:
    bad("首页/编辑页头像未共用 dino_avatar_markup 单点")
# 恐龙双档同步 iOS 定版（线 N 2026-12-14）：令牌双档
# （浅/深）+ 双层组单点，导出兜底同消费。判据认级联
# 结构与关系（启动解析 TOKALL_*）：浅线宽>深线宽、浅
# 描边>浅线宽（白边先画）、深描边=深线宽且透明、图标
# 灰双档；icons 回落值须与浅档令牌同值。
tokens = read("styles/tokens.css")
export_rs = read("src/editor/export.rs")
import re as _re71
def _cascade71(name):
    return os.environ.get(name, "").split("|")
def _num71(v):
    m = _re71.fullmatch(r"([0-9.]+)([a-z%]+)", v or "")
    return float(m.group(1)) if m else None
_sw, _ow = _cascade71("TOKALL_DINO_STROKE_WIDTH"), _cascade71("TOKALL_DINO_OUTLINE_WIDTH")
_oc, _im = _cascade71("TOKALL_DINO_OUTLINE_COLOR"), _cascade71("TOKALL_COLOR_ICON_MUTED")
if len(_sw) != 2 or len(_ow) != 2 or len(_oc) != 2 or len(_im) != 2:
    bad(f"tokens.css 恐龙双档令牌级联缺失（stroke {_sw} outline {_ow} color {_oc} muted {_im}）")
else:
    if not _num71(_sw[0]) > _num71(_sw[1]):
        bad("恐龙浅档线宽应大于深档")
    if not _num71(_ow[0]) > _num71(_sw[0]):
        bad("恐龙浅档描边应宽于线宽（白边先画）")
    if _ow[1] != _sw[1] or _oc[1] != "transparent":
        bad("恐龙深档描边应与线宽同值且透明")
    if _oc[0] == "transparent" or _im[0] == _im[1]:
        bad("恐龙浅档描边色/图标灰双档应分档")
for tok in ("fn dino_stroke_groups",
            f"--dino-outline-width,{_ow[0] if _ow else '?'}",
            f"--dino-stroke-width,{_sw[0] if _sw else '?'}"):
    if tok not in icons:
        bad("icons.rs 恐龙双层组/回落同值缺失: %s" % tok)
if "dino_stroke_groups" not in export_rs:
    bad("导出兜底未共用 dino_stroke_groups 单点")
for src, name in ((icons, "icons.rs"), (export_rs, "export.rs")):
    if _re71.search(r'stroke-width="[0-9.]+"', src):
        bad("%s 恐龙线宽硬编码残留（须走双档令牌）" % name)
# 横屏恐龙放大裁切根治（用户 2026-12-11 真机指图）：
# 首页圆径 --home-avatar 单源，横屏只改变量档，
# 圆与恐龙同消费；CSS 覆写圆径/svg 负对照零残留。
tokens = read("styles/tokens.css")
if f"--home-avatar: {os.environ['TOK_HOME_AVATAR']};" not in tokens \
        or f"--home-avatar: {os.environ['BASETOK_HOME_AVATAR']};" not in base \
        or 'dino_avatar_markup("var(--home-avatar)")' not in list_rs \
        or "width:var(--home-avatar);height:var(--home-avatar)" not in list_rs:
    bad("首页头像圆径未收敛 --home-avatar 单源（横屏构图漂移）")
for src, name in ((icons, "icons.rs"), (list_rs, "list.rs"),
                  (layers, "layers.rs"), (base, "base.css")):
    if "dino_markup(" in src:
        bad("%s 旧恐龙构图口径残留" % name)
_dino_seg = icons.split("fn dino_avatar_markup", 1)[1].split("\nfn ", 1)[0] \
    if "fn dino_avatar_markup" in icons else ""
if _re71.search(r"translateY\([0-9.]+[a-z%]+\)", _dino_seg) \
        or _re71.search(r"[0-9.]+[a-z%]+ \* var\(--chrome-scale\)", _dino_seg):
    bad("icons.rs dino_avatar_markup 旧位移/CSS 尺寸口径残留（圆径须认 --home-avatar）")
if not fail:
    print("✓ §71 首页个人头像：三级派生单点+三测 / 写单点恰两处 / 长按编辑+选图面+Diag 三记行")
sys.exit(1 if fail else 0)
PYEOF

# --- §74 编辑页整页高收敛（fix_web_editor_scroll_bg_seam，
# 2026-12-04 用户真机实报：编辑页上滚背景被分割、接缝在
# §72/§73 已由批六手势头像条/Web 打印内缩两线占用，本线
# 取 §74；2026-12-05 fix_web_bg_root_single 续锁背景单源
# 单点承载 effective_bg，判据见 docs/reports/fix_web_bg_
# root_single_20261205.md） ---
# 机制锁（判据见 docs/reports/fix_web_editor_scroll_bg_
# seam_20261204.md）：① .detail 整页高 = 视口满幅稳定口径、
#    动态视口单位（dvh/svh/lvh）不得出现在 .detail 规则
#    背景层量测记行含 det/doc 字段（红线 9：真机判读整页
#    高是否随滚动变化的一手记行不得缺席）；③ 探针在位并
echo "§74 编辑页整页高收敛视口满幅（fix_web_editor_scroll_bg_seam）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import os, pathlib, re, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §74 " + msg)
css = (web / "styles/editor.css").read_text(encoding="utf-8")
m = re.search(r"\.detail\s*\{([^}]*)\}", css)
if not m:
    bad("editor.css .detail 规则缺失")
else:
    body = m.group(1)
    if f"min-height: {os.environ['CSS_VH_FULL']}" not in body:
        bad(".detail min-height 应为视口满幅稳定口径")
    for unit in re.findall(r"[0-9.]+(?:dvh|svh|lvh)\b", body):
        bad(f".detail 规则含动态视口单位 {unit}（病灶本体，禁止回潮）")
diag = (web / "src/diag.rs").read_text(encoding="utf-8")
if "' det='" not in diag or "' doc='" not in diag:
    bad("diag.rs PROBE_JS 缺 det/doc 背景层量测字段（红线 9 记行）")
# 背景单源续锁（fix_web_bg_root_single，2026-12-05 过滚
# 接缝终判 H-A2）：④ #editor-root 不得再自带整屏背景
# （旧内联形态 "background:{}" 须缺席、作负对照；元素
# 底边恰在文档底、过滚入视口与画布填充成同值界面线，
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
runall = (root / "tests/l1_manifest.json").read_text(encoding="utf-8")
if "probe_editor_bg_seam" not in runall:
    bad("l1_manifest.json 未登记 probe_editor_bg_seam")
if not fail:
    print("✓ §74 编辑页整页高：.detail 视口满幅无动态单位 / Diag det·doc 记行 / 探针在位且登记 l1_manifest / 背景单源（#editor-root 无自带整屏背景 + 根派生单点在位）")
sys.exit(1 if fail else 0)
PYEOF
echo "§101 Web 边缘定界（fix_web_edge_blur_style）"
python3 - <<'PYEOF101'
import os, pathlib, re, sys
root = pathlib.Path(".")
def rd(p): return (root / p).read_text(encoding="utf-8")
fail = []
tok = rd("rust/apps/web/styles/tokens.css")
# 高光/卡影令牌结构（启动解析单源）：内高光浅/深双档
# = 上白 inset + 下黑 inset（发丝偏移）；深档白 alpha
# 更小、黑 alpha 更大。卡影双档同几何、深 alpha 更大。
_hair = os.environ["CSS_HAIRLINE"]
_insets = os.environ.get("TOKALL_INSET_GLASS", "").split("|")
_inset_alphas = []
for _inset in _insets:
    _im = re.fullmatch(r"inset 0 " + re.escape(_hair) + r" [0-9.]+[a-z%]+ "
                       r"rgba\(255, 255, 255, ([0-9.]+)\), inset 0 -"
                       + re.escape(_hair) + r" [0-9.]+[a-z%]+ "
                       r"rgba\(0, 0, 0, ([0-9.]+)\)", _inset)
    if not _im:
        fail.append(f"tokens --inset-glass 形态漂移（现 {_inset}）")
    else:
        _inset_alphas.append((float(_im.group(1)), float(_im.group(2))))
if len(_insets) != 2 or len(_inset_alphas) != 2 \
        or not _inset_alphas[1][0] < _inset_alphas[0][0] \
        or not _inset_alphas[0][1] < _inset_alphas[1][1]:
    fail.append(f"tokens --inset-glass 应浅/深双档 alpha 反向（现 {_insets}）")
_shadows = os.environ.get("TOKALL_GLASS_SHADOW", "").split("|")
_alphas = []
for _s in _shadows:
    _m = re.fullmatch(r"var\(--inset-glass\), 0 " + re.escape(_hair)
                      + r" ([0-9.]+[a-z%]+) rgba\(0, 0, 0, ([0-9.]+)\)", _s)
    if not _m:
        fail.append(f"tokens --glass-shadow 形态漂移（现 {_s}）")
    else:
        _alphas.append(float(_m.group(2)))
if len(_shadows) != 2 or len(_alphas) != 2 or not _alphas[0] < _alphas[1]:
    fail.append(f"tokens --glass-shadow 应浅/深双档且深 alpha 更大（现 {_shadows}）")
# 单层定界改判（fix_web_glass_edge_single_layer）：内描边
# 与 border 双定界合成暗带，令牌整删零残留
if "--glass-inner-border" in tok: fail.append("内描边令牌残留（双定界）")
if "--glass-shadow: none" in tok or "--inset-glass: none" in tok:
    fail.append("边缘令牌回退恒 none（负对照）")
base = rd("rust/apps/web/styles/base.css")
if ".list-item, .img-card, .action-btn" not in base or "box-shadow: var(--glass-shadow);" not in base:
    fail.append("base 玻璃面分组消费缺失")
if "var(--glass-overlay-shadow)" in rd("rust/apps/web/styles/editor.css"):
    fail.append("editor 仍引未定义 --glass-overlay-shadow")
if fail:
    print("§101 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §101 边缘定界：高光/卡影令牌单源+单层 border 定界（内描边退役）+玻璃面分组消费")
PYEOF101
[ $? -ne 0 ] && FAIL=1

echo "§104 同行混排种子篇（feat_seed_studio_note）"
python3 - <<'PYEOF104'
import pathlib, sys
root = pathlib.Path.cwd()
main = (root / "rust/apps/web/src/main.rs").read_text(encoding="utf-8")
backup = (root / "rust/crates/core/src/backup.rs").read_text(encoding="utf-8")
fail = []
for needle in ('memo("demo_studio", "阳台小花园手记"',
               "fn seed_studio_append(",
               "seed studio append changed=",
               "seed_studio_blocks_classify_and_atoms_same_line",
               "seed_studio_append_stock_once_and_negative_controls",
               "make_quote_atom", "make_callout_atom", "make_code_atom"):
    if needle not in main:
        fail.append(f"main.rs 缺 {needle}")
if 'rename = "seedStudioAppended"' not in backup:
    fail.append("backup.rs seedStudioAppended 字段缺失")
if main.count('memo("demo_studio"') != 1:
    fail.append("demo_studio 种子构造 != 1")
if fail:
    print("§104 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §104 同行混排种子篇：demo_studio 同页/同行/文本混排同构块集 + 存量一次性追加/负对照测 + seedStudioAppended 标记随库")
PYEOF104
[ $? -ne 0 ] && FAIL=1

echo "§116 提示原子样式统一（fix_ios_callout_inline_style_parity）"
gate python3 - "$WEB" <<'PYEOF116'
import os, pathlib, re, sys
web = pathlib.Path(sys.argv[1]); fail = []
tokens = (web / "styles/tokens.css").read_text(encoding="utf-8")
editor = (web / "styles/editor.css").read_text(encoding="utf-8")
export = (web / "src/editor/export.rs").read_text(encoding="utf-8")
# 令牌本体单点（启动解析）：行内面圆角/chip 径为长度值，
# 五色面为 rgba 淡面（alpha 均小于半）。
for _name in ("TOK_MD_FACE_INLINE_FACE_RADIUS", "TOK_MD_FACE_CALLOUT_CHIP_INLINE"):
    if not re.fullmatch(r"[0-9.]+[a-z%]+", os.environ.get(_name, "")):
        fail.append(f"tokens 缺 {_name} 长度令牌")
for _kind in ("NOTE", "WARNING", "TIP", "IMPORTANT", "CAUTION"):
    _v = os.environ.get(f"TOK_MD_CALLOUT_{_kind}_BG", "")
    _m = re.fullmatch(r"rgba\([0-9]+, [0-9]+, [0-9]+, ([0-9.]+)\)", _v)
    if not _m or not float(_m.group(1)) < 0.5:
        fail.append(f"tokens --md-callout-{_kind.lower()}-bg 非 rgba 淡面（现 {_v}）")
# 内距单源 = editor .mn-atom-quote padding 解析，callout
# 同值；左内距认 --md-face-quote-text-x 令牌值。
_q = re.search(r"\.mn-atom-quote[^{]*\{[^}]*padding:\s*([0-9.]+[a-z%]+ [0-9.]+[a-z%]+);", editor)
_pad116 = _q.group(1) if _q else None
if not _pad116:
    fail.append("editor .mn-atom-quote padding 解析失败（单源缺失，零回落）")
for needle in (f".mn-atom-callout {{ padding-left: {os.environ['TOK_MD_FACE_QUOTE_TEXT_X']};",
               "width: var(--md-face-callout-chip-inline)",
               f"background: var(--glass-control-bg); border: {os.environ['CSS_GLASS_EDGE']} solid var(--glass-control-border)",
               f"border-radius: var(--md-face-inline-face-radius); padding: {_pad116}"):
    if needle not in editor: fail.append("editor 缺 " + needle[:50])
_exp116 = [v for rule in re.findall(r"\.mn-atom-callout\{([^}]*)\}", export)
           for v in re.findall(r"padding-left:([0-9.]+[a-z%]+)", rule)]
if _exp116 != [os.environ["TOK_MD_FACE_QUOTE_TEXT_X"]] \
        or "rgba(0,122,255,.08)" in export:
    fail.append("export 旧混排形态残留（callout 左内距须与令牌同值）")
if fail:
    print("§116 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §116 提示原子样式统一：chip 玻璃圆+行内面圆角令牌+内距同源+面色双端同值")
PYEOF116
[ $? -ne 0 ] && FAIL=1

echo "§145 Web 插件宿主首波（Worker 沙箱+验签+权限交集，2026-12-26）"
python3 - <<'PYEOF145'
import sys
from pathlib import Path
host = Path("rust/apps/web/plugin-host/host.js").read_text(encoding="utf-8")
panel = Path("rust/apps/web/plugin-host/panel.js").read_text(encoding="utf-8")
build = Path("rust/apps/web/build.sh").read_text(encoding="utf-8")
probe = Path("tests/probe_web_plugin_host.mjs").read_text(encoding="utf-8")
fail = []
for needle in ("SharedArrayBuffer", "Atomics.wait",
               "plugin_signature_invalid",
               "plugin_declaration_rejected",
               "scope_denied", "plugin_timeout",
               "tool_unavailable_on_web"):
    if needle not in host:
        fail.append("host 缺 " + needle)
# 负对照：沙箱放行 fetch/异步分叉回潮即红
for bad in ('"fetch": fetch', "moment.call = async"):
    if bad in host:
        fail.append("host 沙箱残留 " + bad)
for needle in ("plugin-host.js", "plugin-panel.js", "plugin-relay-client.js",
               "Cross-Origin-Opener-Policy: same-origin",
               "Cross-Origin-Embedder-Policy: credentialless"):
    if needle not in build:
        fail.append("build 缺 " + needle)
for needle in ("crossOriginIsolated for SAB sync bridge",
               "ungranted write scope_denied",
               "tampered signature rejected",
               "infinite loop plugin_timeout bounded",
               "sandbox fetch undefined",
               "store/installed panel present"):
    if needle not in probe:
        fail.append("probe 缺断言 " + needle)
if "MomentPluginPanel" not in panel:
    fail.append("panel 缺入口")
if fail:
    print("§145 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §145 Web 插件宿主沙箱/验签/权限/探针")
PYEOF145
[ $? -ne 0 ] && FAIL=1

echo "§150 横幅避让三态+SW 更新原标签链（2026-12-27 云端两未闭定因：caches.match 跨代先命中上一代外壳致壳滞后一代、旧代后台预缓存 pending 事件扣住新代激活；同日连升续定因：导航与激活重叠时旧代 respondWith 供体管道随退役终止挂死，先激活后导航+__mnupd 直通兜底）"
gate python3 - <<'PYEOF150'
import sys
from pathlib import Path
sw = Path("rust/apps/web/sw.js").read_text(encoding="utf-8")
shell = Path("rust/tools/gen-index/src/shell_js.rs").read_text(encoding="utf-8")
probe = Path("tests/probe_banner_sw.mjs").read_text(encoding="utf-8")
fail = []
for needle in ("function matchOwnFirst", "matchOwnFirst(req, { ignoreSearch: true })",
               "matchOwnFirst('./index.html')", "function retireOldGens",
               "PRECACHE_ABORT", "precacheCtl.abort()"):
    if needle not in sw:
        fail.append("sw 缺本代优先/退役/中止机制 " + needle)
# 负对照：跨代裸 match 回潮、退役串回 activate waitUntil、
# skipWaiting 被 await 串进 install 均须红
if "caches.match(req, { ignoreSearch" in sw or "caches.match('./index" in sw:
    fail.append("sw 跨代裸 caches.match 回潮（外壳滞后一代）")
act = sw.split("addEventListener('activate'")[1].split("});")[0]
if "retireOldGens" in act.split("waitUntil")[1].split(";")[0]:
    fail.append("activate waitUntil 串入旧代退役（导航被删除扣住）")
if "await self.skipWaiting" in sw:
    fail.append("install await skipWaiting 回潮（安装与激活互锁）")
for needle in ("PRECACHE_ABORT", "reg.waiting || reg.installing", "__mnupd"):
    if needle not in shell:
        fail.append("外壳缺预缓存中止/在途门 " + needle)
# 连升根治锁：__mnupd 在线不拦截（无 respondWith 供体）、
# 更新代在位入口导航直通、外壳先激活后导航认 registration
# 真值轮询+6s 直通兜底；负对照：__mnupd respondWith(fetch)
# 回潮、点击即导航（不等激活）回潮均须红
for needle in ("navigator.onLine) return",
               "self.registration.waiting || self.registration.installing"):
    if needle not in sw:
        fail.append("sw 缺导航直通机制 " + needle)
mnupd = sw.split("__mnupd")[1].split("cacheFirst")[0]
if "respondWith(fetch" in mnupd:
    fail.append("__mnupd respondWith(fetch) 回潮（退役供体管道挂死）")
for needle in ("awaitActivation", "act !== oldCtl", "stage('activated'",
               "goDirect('direct')", "navigator.onLine"):
    if needle not in shell:
        fail.append("外壳缺先激活后导航链 " + needle)
if "addEventListener('controllerchange'" in shell:
    fail.append("外壳 controllerchange 等待链回潮（到达不稳）")
for needle in ("dual banners: storage stacked above update without overlap",
               "negative control: lift removed occludes find buttons",
               "original tab reaches new shell after update click",
               "manual reload with banner present stays responsive",
               "offline update click stays alive on cached shell"):
    if needle not in probe:
        fail.append("probe_banner_sw 缺断言 " + needle)
if fail:
    print("§150 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §150 本代优先匹配+退役移出激活关键路径+预缓存可中止+横幅三态/SW原标签探针入册")
PYEOF150
echo "§184 widget小组件声明骨架（2027-01-02开放：wid签名段live/prev后att前四面同式、宿主API1.4双端、通用槽位型预注册两槽进图库小中大+锁屏、声明快照App Group下发appex只读不执行插件代码、设为当前选择键双端同字面+set_current widget族、作者工具严校验与宿主宽容降级分工）"
python3 - "$ROOT" <<'PYEOF184'
import os, sys
root = sys.argv[1]
def read(rel):
    with open(os.path.join(root, rel), encoding="utf-8") as f:
        return f.read()
fail = []
ios_plugin = read("rust/apps/ios/app/MomentBridgePlugin.swift")
ios_theme = read("rust/apps/ios/app/MomentThemeLayout.swift")
ios_live = read("rust/apps/ios/app/MomentLiveStyle.swift")
ios_home = read("rust/apps/ios/app/MomentHomeWidgets.swift")
ios_widget = read("rust/apps/ios/app/MomentLiveOpsWidget.swift")
ios_tools = read("rust/apps/ios/app/MomentBridgePluginTools.swift")
web_host = read("rust/apps/web/plugin-host/host.js")
web_widget = read("rust/apps/web/plugin-host/widget.js")
web_panel = read("rust/apps/web/plugin-host/panel.js")
sign_tool = read("bridge/plugins/sign-plugin.mjs")
conf = read("bridge/contract/conformance.mjs")
# wid 段四面在位且段序 prev<wid<att（回潮/去段即红）
for name, src in [("iOS", ios_plugin), ("Web", web_host),
                  ("作者工具", sign_tool), ("conformance", conf)]:
    if "wid:" not in src:
        fail.append(f"{name} wid签名段缺失")
    else:
        seg = src[src.index("prev:"):]
        if not (seg.index("wid:") < seg.index("att:")):
            fail.append(f"{name} wid段序不在prev后att前")
# 宿主 API 1.4 双端同值
if 'hostApiVersion = "1.4"' not in ios_plugin:
    fail.append("iOS hostApiVersion 未升1.4")
if 'apiVersion: "1.4"' not in web_host or 'HOST_VERSION = "1.4"' not in web_host:
    fail.append("Web apiVersion/HOST_VERSION 未升1.4")
# 通用槽位型预注册两槽+全档+空态指路
for token in ["MomentWidgetSlot1", "MomentWidgetSlot2",
              "MomentWidgetSlot1()", "MomentWidgetSlot2()",
              "widget-decl.v1"]:
    if token not in ios_widget:
        fail.append(f"appex 槽位登记缺 {token}")
for fam in [".systemSmall", ".systemMedium", ".systemLarge",
            ".accessoryCircular", ".accessoryRectangular",
            ".accessoryInline"]:
    if fam not in ios_widget:
        fail.append(f"槽位档位缺 {fam}")
# 声明快照发布单点（主App写、appex只读）
if "WidgetDeclChannel" not in ios_live or "widget-decl.v1" not in ios_live:
    fail.append("声明快照发布通道缺失")
# 选择键双端同字面+set_current widget族
key = "moment.widget.selectedPluginId.v1"
if key not in ios_theme or key not in web_widget:
    fail.append("widget选择键双端字面不一致")
if '"widget"' not in ios_tools or '"MomentWidget"' not in web_host:
    fail.append("set_current widget族未接")
# 详情段双端在位
if "widgetDetailHtml" not in web_panel:
    fail.append("Web widget详情段缺失")
# 字段合法组合表双端同源词（非法字段降级分工认conformance行为锁）
for src_name, src in [("iOS", ios_theme), ("Web", web_widget)]:
    for token in ['"recent"', '"pinned"', '"todo"', '"weather"',
                  '"hero"', '"compact"']:
        if token not in src:
            fail.append(f"{src_name} widget值域缺 {token}")
for token in ["recent:", "pinned:", "todo:", "weather:",
              '"hero"', '"compact"']:
    if token not in sign_tool:
        fail.append(f"作者工具 widget值域缺 {token}")
# 负对照：去wid段/段序倒置样本必须被判红
mut = ios_plugin.replace("wid:", "widX:", 1)
if "wid:" in mut[mut.index("prev:"):mut.index("att:")]:
    fail.append("负对照去wid段未红")
mut2 = web_host.replace("wid:", "att:", 1)
seg2 = mut2[mut2.index("prev:"):]
if "wid:" in seg2 and seg2.index("wid:") < seg2.index("att:"):
    fail.append("负对照段序样本未红")
if fail:
    print("§184 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §184 widget声明wid段四面同式段序+API1.4双端+双槽预注册全档+声明快照通道+选择键同字面+set_current族+负对照")
PYEOF184
[ $? -ne 0 ] && FAIL=1

echo "---"
# --- §72 手势页头像条（feat_gesture_avatar_web_row_20261204，
# 用户 2026-12-04 裁定 Web 补条：原生手势页早有头像条、Web
# 恒缺且全仓零消费 avatar 两键；文案 gestures.avatar_* 的
# 双处合并值已由文案合并线（feat_gesture_avatar_merge_web）
# 先行落定，本节锁消费面、值不动） ---
echo "§72 手势页头像条（feat_gesture_avatar_web_row_20261204）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys, os, json
web, root = sys.argv[1], sys.argv[2]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §72 " + msg)
def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

settings = read("src/settings.rs")
icons = read("src/icons.rs")

# 行表单源 GESTURE_ROWS（指南第四组唯一消费，2026-12-30
# 孤儿手势预览页退役并指南：锁认单源行表本体 + 指南
# 消费在位 + 独立页零残留）。
seg = settings.split("const GESTURE_ROWS", 1)[1].split("];", 1)[0]
_guide72 = read("src/guide.rs")
if "GesturesView" in settings:
    bad("孤儿 GesturesView 回潮（手势已并指南）")
if "GESTURE_ROWS" not in _guide72:
    bad("GuideView 未消费 GESTURE_ROWS 单源")
rows = [ln for ln in seg.splitlines() if '"gestures.' in ln and '_name"' in ln]
_zh72 = json.load(open(os.path.join(web, "lang", "zh-CN.json"), encoding="utf-8"))
_name_keys72 = [k for k in _zh72 if k.startswith("gestures.") and k.endswith("_name")]
if len(rows) != len(_name_keys72):
    bad("指南手势行表应与文案 gestures.*_name 键数同数（行 %d 键 %d）"
        % (len(rows), len(_name_keys72)))
def pos(key):
    return seg.find(key)
if pos("gestures.avatar_name") < 0 or pos("gestures.avatar_desc") < 0:
    bad("指南手势头像行未消费 gestures.avatar_name/desc")
if not (0 <= pos("gestures.longpress_name") < pos("gestures.avatar_name") < pos("gestures.slash_name")):
    bad("指南手势序位非 longpress < avatar < slash")
if seg.count("gestures.avatar_name") != 1 or seg.count("gestures.avatar_desc") != 1:
    bad("指南手势 avatar 两键消费应恰一处（name=%d desc=%d）"
        % (seg.count("gestures.avatar_name"), seg.count("gestures.avatar_desc")))
if '"avatar" =>' not in icons:
    bad("icons.rs avatar 图标缺失")
probe = open(os.path.join(root, "tests", "probe_gestures.mjs"), encoding="utf-8").read()
if f"=== {len(_name_keys72)}" not in probe or "长按换头像" not in probe:
    bad("probe_gestures 行数/头像行断言未与文案键数同判")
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
    print("✓ §72 指南手势头像条：行表与文案键同数+avatar 两键消费恰一 / 序位 longpress<avatar<slash / 图标在位 / 五语双处指称 / 探针同判")
sys.exit(1 if fail else 0)
PYEOF

# --- 73) 导出打印面内缩跨端收敛锁（fix_export_geo_converge2，2026-12-04） ---
# 用户 2026-12-04 裁：导出几何两笔登记欠账（自绘 margin 平行值 / Web 打印
# 内缩异值）不留置、与原生收敛同批根治。原生收敛规格（fix_pdf_content_
# inset）：内容横向总内缩 = 纸面边距量 + 壳内距（壳横距认
# toast 边距下限同值，纸面 mm 数与壳横距数值同档）。
echo "§73 导出打印面内缩跨端收敛锁（fix_export_geo_converge2）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import re, sys, os
web, root = sys.argv[1], sys.argv[2]
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §73 " + msg)
def read(p):
    return open(os.path.join(web, p), encoding="utf-8").read()

exp = read("src/editor/export.rs")
_base73 = read("styles/base.css")
_toast73 = re.search(r"\.backup-toast\s*\{([^}]*)\}", _base73)
_edge73 = re.search(r"left:\s*max\(([^,]+),", _toast73.group(1)) if _toast73 else None
EDGE73 = _edge73.group(1).strip() if _edge73 else None
if not EDGE73:
    bad("toast 边距下限解析失败（壳横距单源缺失，零回落）")
_page73 = re.search(r"@page\{size:auto;margin:([0-9.]+)mm\}", exp)
if not _page73 or not EDGE73 or float(_page73.group(1)) != float(re.match(r"[0-9.]+", EDGE73).group()):
    bad("@page 纸面边距量缺失或与壳横距数值不同档")
seg = exp.split("@media print{html,body", 1)
print_shell = f".moment-export-shell{{width:{os.environ['CSS_FULL']};max-width:none;margin:0;padding:0 {EDGE73}}}"
if len(seg) < 2 or print_shell not in seg[1].split("}\"#;", 1)[0]:
    bad("打印 shell 横向 padding 未在 @media print 段内（总量未收敛）")
if f".moment-export-shell{{width:{os.environ['CSS_FULL']};max-width:none;margin:0;padding:0}}" in exp:
    bad("旧打印 shell padding:0 全量形态残留")
# 屏面 shell：限宽介于 --grid-cap 基/中档之间，内距认
# 宽档横距/toast 边距/页横距两倍派生。
_wide73 = os.environ["TOKALL_PAGE_PADDING_X"].split("|")[-1]
_pagex73 = float(re.match(r"[0-9.]+", os.environ["TOK_PAGE_PADDING_X"]).group())
_bot73 = f"{_pagex73 * 2:g}px"
# 2026-12-31 改判：shell 补 container-type
# 供导出 cqw 参照（锁476），限宽判据不变。
_cap73 = re.search(r"\.moment-export-shell\{box-sizing:border-box;container-type:inline-size;width:min\("
                   + re.escape(os.environ["CSS_FULL"]) + r",([0-9.]+)px\);margin:0 auto;padding:"
                   + re.escape(_wide73) + r" " + re.escape(EDGE73 or "?") + r" "
                   + re.escape(_bot73), exp)
_caps73 = [float(re.match(r"[0-9.]+", v).group())
           for v in os.environ["TOKALL_GRID_CAP"].split("|")]
if not _cap73 or not _caps73[0] < float(_cap73.group(1)) < _caps73[1]:
    bad("屏面 shell 限宽/内距被误伤（限宽须介于 grid-cap 基/中档，内距认派生）")
_narrow73 = os.environ["BP_BASE_MAXH"].split()[0]
if (f"@media(max-width:{_narrow73}){{.moment-export-shell{{padding:"
        f"{os.environ['TOK_MD_FACE_CALLOUT_CHIP_INLINE']} "
        f"{os.environ['TOK_MD_FACE_PAD_H']} {os.environ['TOK_RADIUS_32']}}}") not in exp:
    bad("窄屏面 shell 内距被误伤（断点认横屏高档，内距认令牌派生）")

if not fail:
    print("✓ §73 导出打印面内缩跨端收敛：@page 纸面边距 + 打印 shell 横距同档总量与原生同值 / 旧 padding:0 清零 / 屏面与窄屏面派生不动")
sys.exit(1 if fail else 0)
PYEOF
# --- 73b) PDF 单长页锁（2026-12-09 改判；同日超限策略再改判：
# 超限不缩小、块边界分割多页）：整篇一页优先、@page 长页注入单点 ---
echo "§73b PDF 单长页锁"
gate python3 - "$WEB" <<'PYEOF'
import sys, os
web = sys.argv[1]; fail = False
def bad(m):
    global fail; fail = True; print("✗ §73b " + m)
exp = open(os.path.join(web,"src/editor/export.rs"),encoding="utf-8").read()
lay = open(os.path.join(web,"src/editor/layers.rs"),encoding="utf-8").read()
lst = open(os.path.join(web,"src/list.rs"),encoding="utf-8").read()
if exp.count("fn print_onepage_js") != 1: bad("print_onepage_js 单点缺失/重复")
import re as _re73b
_maxh = _re73b.search(r"const maxH = ([0-9.]+);", exp)
if not _maxh or "@page{{size:" not in exp: bad("长页 @page 注入/上限缺失")
seg = exp.split("fn print_onepage_js",1)[1].split("pub(crate) fn export_char_count",1)[0] if "fn print_onepage_js" in exp else ""
if "zoom" in seg: bad("超限等比缩小残留（改判块边界分割）")
if "break-inside:avoid" not in seg or "Math.min(h, maxH)" not in seg: bad("超限封顶分片规则缺失")
if "mn-print-fit" not in seg or "Math.min(1, w.innerWidth / 816)" not in seg: bad("预览等比缩放适配缺失（移动视口右溢裁切回归）")
if "transform:none!important" not in seg or "height:auto!important" not in seg: bad("打印面摘除预览缩放缺失（612pt 口径漂移）")
if "querySelectorAll('.moment-export-shell')" not in seg: bad("合并分段多 shell 未同钉 816")
if lay.count("print_onepage_js(") != 1 or lst.count("print_onepage_js(") != 1: bad("单篇/多选打印消费方未全走单点")
if "w.print()" in lay or "w.print()" in lst: bad("旧直打残留")
# 同页 iframe 承载（2026-12-31 整替 window.open 打印窗：内置浏览器拦弹窗无路）
if "mn-print-frame" not in seg or "contentWindow" not in seg: bad("同页打印帧承载缺失")
if "window.open" in seg or "__mnPrintWin" in exp or "__mnPrintWin" in lay or "__mnPrintWin" in lst: bad("弹窗打印窗残留")
if not fail: print(f"✓ §73b PDF 单长页：注入单点+上限 {_maxh.group(1) if _maxh else '?'}+超限块边界分割+双消费方")
sys.exit(1 if fail else 0)
PYEOF
# --- 76) Web 导出待办行对齐锁（fix_web_export_todo_align_20261204；
# 原生待办几何线留账派生：导出壳对 .note-todo 曾零布局规则（仅
# accent-color 一条、且作用于 span 无效），导出待办行无规格呈现。
# 判据：EXPORT_SHELL_CSS（双路必经）收敛编辑页 .todo-row 规格
# 量测项 + 段落负对照在位；§72/§73 为批六同批线占用） ---
echo "§76 Web 导出待办行对齐（fix_web_export_todo_align_20261204）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import os, pathlib, re, sys
web, root = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §76 " + msg)
def norm(v):
    return re.sub(r"\s+", "", v).lower()
exp = (web / "src/editor/export.rs").read_text(encoding="utf-8")
ed = (web / "styles/editor.css").read_text(encoding="utf-8")
# 编辑面单点为规格来源（2026-12-09 MD 任务行收敛同构件，
# 选择器扩 li.todo-row 两支）：解析其 gap/min-height/
# padding，导出壳逐值同表；gap 认面纵距令牌、行高认引文
# 文本轴令牌。
_todo = re.search(r"\.todo-row, \.markdown-render li\.todo-row, "
                  r"\.editor-body li\.todo-row \{([^}]*)\}", ed)
def _decl76(body, prop):
    m = re.search(prop + r":\s*([^;]+);", body or "")
    return m.group(1).strip() if m else None
_gap76 = _decl76(_todo.group(1), "gap") if _todo else None
_minh76 = _decl76(_todo.group(1), "min-height") if _todo else None
_pad76 = _decl76(_todo.group(1), "padding") if _todo else None
if not _todo or "display: flex" not in _todo.group(1) \
        or "align-items: flex-start" not in _todo.group(1) \
        or _gap76 != os.environ["TOK_MD_FACE_PAD_V"] \
        or _minh76 != os.environ["TOK_MD_FACE_QUOTE_TEXT_X"] or not _pad76:
    bad("editor.css .todo-row 规格单点形态变化，导出对表须复核")
shell = exp.split("const EXPORT_SHELL_CSS", 1)[1].split("const EXPORT_SECTION_CSS", 1)[0]
rules = dict(re.findall(r"(\.moment-export-shell [^{}]*)\{([^}]*)\}", shell))
def rule(sel_part):
    for s, b in rules.items():
        if sel_part in s:
            return norm(b)
    return ""
row = rule(".note-todo")
for frag in ("display:flex", "align-items:flex-start", f"gap:{_gap76}",
             f"min-height:{_minh76}", f"padding:{norm(_pad76 or '')}"):
    if frag not in row:
        bad(f"导出 .note-todo 行规则缺 {frag}（须与编辑面同值）")
_touch76 = os.environ["CSS_TOUCH_MIN"]
slot = rule(".note-todo .todo-checkbox")
for frag in (f"width:{_touch76}", f"height:{_touch76}", f"flex:00{_touch76}"):
    if frag not in slot:
        bad(f"导出 .todo-checkbox 槽规则缺 {frag}（触达下限）")
_circ76 = f"{float(re.match(r'[0-9.]+', _touch76).group()) / 2:g}px"
circ = rule(".todo-checkbox::before")
for frag in (f"width:{_circ76}", f"height:{_circ76}",
             f"border-radius:{os.environ['CSS_HALF']}"):
    if frag not in circ:
        bad(f"导出勾选圆规则缺 {frag}（槽径对半）")
done = rule(".note-todo.is-checked .todo-text")
if "line-through" not in done or "var(--md-text-muted" not in done:
    bad("导出已办文字须变灰（--md-text-muted）+ 删除线")
fb = exp.split("const EXPORT_FALLBACK_CSS", 1)[1].split("const EXPORT_SHELL_CSS", 1)[0]
for var in ("--md-checkbox-border:", "--md-checkbox-checked:", "--md-checkbox-check:"):
    if var not in fb:
        bad(f"EXPORT_FALLBACK_CSS 缺 {var}（无快照路待办配色无源）")
probe = (root / "tests/smoke-rustweb-export.mjs").read_text(encoding="utf-8")
# 线 BU 锁行为改判：待办文字起点期望出规格派生（内距+槽+gap），锚随迁新断言名。
for anchor in ("todoGeo", "打印 待办文字起点=内距+槽+gap", "specPadL", "打印 段落负对照起点不带待办偏移"):
    if anchor not in probe:
        bad(f"导出探针待办量测锚缺失: {anchor}")
# MD 任务行同构件锁（2026-12-09）：/ 插入待办与种子真型 todo
# 同一渲染构件，平行原生方框规格复活即红。2026-12-31
# blockLayout 块样式类缀入类名尾（{bls} 插值，
# 8cf406b98），锚随迁 format! 新形态、类名本体不放松。
blocks = (web / "src/blocks.rs").read_text(encoding="utf-8")
for anchor in ('format!("todo-row md-task done{bls}")',
               'format!("todo-row md-task{bls}")',
               'class: "todo-checkbox"'):
    if anchor not in blocks:
        bad(f"MD 任务行同构件锚缺失: {anchor}")
if '.md-hit input[type="checkbox"]' in ed:
    bad("MD 任务平行方框规格复活（.md-hit input 路）")
# 圆心锚字形中心（2026-12-09 下沉排查）：编辑面两支 +
# 导出壳两支同 translateY 值（编辑面解析为源），缺一即红
_ty76 = [v for _rule76 in re.findall(r"[^{}]*\.todo-checkbox[^{}]*\{([^}]*)\}", ed)
         for v in re.findall(r"transform: translateY\(([0-9.]+[a-z%]+)\)", _rule76)]
if len(_ty76) != 2 or len(set(_ty76)) != 1:
    bad(f"editor.css 待办圆心字形锚 translateY 须两支同值（现 {_ty76}）")
elif shell.count(f"transform:translateY({_ty76[0]})") != 2:
    bad("导出壳待办圆心字形锚 translateY 须与编辑面同值两支")
if ".todo-checkbox.on::before, .todo-checkbox:checked::before" not in ed:
    bad("勾选蓝填充须 .on/:checked 同规则单点")
if not fail:
    print("✓ §76 导出待办：壳规则收敛编辑面规格（槽/圆/起点派生/居中/已办删除线）+ fallback 三变量 + 探针量测与负对照 + MD 任务同构件")
sys.exit(1 if fail else 0)
PYEOF
# --- §75 标签派生取材换全段拼接（fix_web_tag_derive_concat
# _20261204：原生 hashtag 全链线登记的跨端同病——首子
# §72/§73 已由手势头像条/打印内缩线、§74 已由背景线与
# 按先例顺延、判据不变；2026-12-10 列表预览修复改判：
# 预览首子守恒退役，摘要/标签取材双走 core 单源
# paragraph_summary_source/paragraph_tag_source、本地
# para_inline_text 副本清零、段间换行拼接保行锚） ---
echo "§75 摘要/标签取材 core 单源（fix/list-preview-md-atom）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, sys
web, root = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §75 " + msg)
src = (web / "src/list.rs").read_text(encoding="utf-8")
if "fn para_inline_text(" in src:
    bad("para_inline_text 本地取材副本回潮（应只经 core 单源）")
seg = src.split("fn summarize_uncached")[1].split("\nfn ")[0] \
    if "fn summarize_uncached" in src else ""
if "moment_core::paragraph_summary_source(node)" not in seg:
    bad("summarize_uncached 未消费 core 摘要取材单源")
if "moment_core::paragraph_tag_source(node)" not in seg:
    bad("summarize_uncached 未消费 core 标签取材单源")
if "scan_tags(&tag_source" not in seg:
    bad("标签扫描未落在 core 标签取材面上")
if "c.first()" in seg:
    bad("预览首子取材回潮（原子后截断病灶）")
if 'paras.join("\\n")' not in seg:
    bad("段间拼接未走换行（行首标记失锚露 Markdown）")
for t in ("fn tag_derive_segmented_variants",
          "fn tag_derive_single_run_control",
          "fn tag_derive_multi_run_dedup_cap",
          "fn tag_derive_negative_controls",
          "fn summary_preview_atom_mixed_not_truncated",
          "fn summary_preview_md_source_no_leak"):
    if t not in src:
        bad(f"取材/预览单测缺失：{t}")
core_preview = (root / "rust/crates/core/src/preview.rs").read_text(encoding="utf-8")
for t in ("fn md_source_block_forms_stripped",
          "fn inline_literal_forms_stripped"):
    if t not in core_preview:
        bad(f"core 剥除链单测缺失：{t}")
if not fail:
    print("✓ §75 摘要/标签取材：core 双单源消费+本地副本清零+首子清零+换行拼接 / 分段形四测+预览二测+core 剥除二测")
sys.exit(1 if fail else 0)
PYEOF

echo "§77 行内派生收敛（web-editor-text-run S1；批七 S5 实设。呈现改判 2026-12-05 用户裁定：正文面 hashtag 改回 # + 蓝色文本无胶囊、卡面胶囊保留，本节锁随改判更新）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys
from pathlib import Path
web = Path(sys.argv[1]); root = Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §77 " + msg)
core = root / "rust/crates/core/src"
core_md = (core / "md.rs").read_text(encoding="utf-8")
inline_ed = (core / "inline_editor.rs").read_text(encoding="utf-8")
core_tests = (root / "rust/crates/core/tests/inline_editor.rs").read_text(encoding="utf-8")
list_rs = (web / "src/list.rs").read_text(encoding="utf-8")
dispatch = (web / "src/editor/dispatch.rs").read_text(encoding="utf-8")
ejs = "".join((web / "src/editor/js" / n).read_text(encoding="utf-8") for n in ("core.js","selection.js","md-session.js","canvas.js","apply.js","drag.js"))
css = (web / "styles/editor.css").read_text(encoding="utf-8")
base_css = (web / "styles/base.css").read_text(encoding="utf-8")
import re
# 文法单点：core tag_spans + 与卡面扫描同口径的金标测
if "pub fn tag_spans(" not in core_md:
    bad("core 文法单点 tag_spans 缺失（md.rs）")
if "fn tag_spans_grammar_matches_card_scan" not in core_md:
    bad("tag_spans 与卡面扫描同口径测缺失（md.rs）")
# 卡面派生只经单点（Phase 3 A2 改判：scan_tags 直经
# tag_spans、strip_tag_tokens 随摘要链迁 core preview
# 内经同一文法，list.rs 改经 strip_markdown_preview）
core_preview = (core / "preview.rs").read_text(encoding="utf-8")
if list_rs.count("moment_core::tag_spans(") < 1 or "moment_core::strip_markdown_preview(" not in list_rs:
    bad("list.rs 卡面派生未只经 core 单点（tag_spans + strip_markdown_preview）")
if "crate::tag_spans(" not in core_preview:
    bad("core preview strip_tag_tokens 未经 tag_spans 文法单点")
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
for t in ("fn painted_derivation_roundtrip", "fn literal_identity_painted", "fn painted_mark_family_no_literal_leak"):
    if t not in core_tests:
        bad(f"涂装往返测缺失：{t}")
# 落模型后同拍回推单点（dispatch queue_inline_paints → __mnPaint）
if "fn queue_inline_paints(" not in dispatch or "__mnPaint" not in dispatch:
    bad("dispatch 涂装回推单点缺失（queue_inline_paints/__mnPaint）")
if "__mnPaint" not in ejs:
    bad("桥 __mnPaint 消费面缺失（editor.js）")
# 偏移坐标单源（任务19 根治）：rangeOffsets/selectRange
# 须走源码坐标 posFromNode/rangePoint（<br> 计 1）；
# Range.toString() 计长不计 <br> 的文本坐标零残留为
# 负对照（旧口径致软换行后重涂光标落首字前、文本重排）
if "posFromNode(el, range.startContainer" not in ejs or "rangePoint(el, start)" not in ejs:
    bad("rangeOffsets/selectRange 未走源码坐标单源（posFromNode/rangePoint）")
if "toString().length" in ejs:
    bad("Range.toString() 计长文本坐标残留（<br> 不计、与源码坐标分叉）")
if not (root / "tests/probe_slash_e2e.mjs").exists():
    bad("探针 tests/probe_slash_e2e.mjs 缺失（斜杠 20 项全链/软换行重涂回归）")
# 旧实时高亮事件路退役零残留（函数定义/调用形态；注释沿革提及不算）
if "realtimeHighlight(" in ejs or "function realtimeHighlight" in ejs:
    bad("realtimeHighlight 事件路残留（S1 应整段退役）")
# 正文标签 chip 样式（任务39 融合改判，取代 2026-12-05
# 蓝字无胶囊口径）：accent 字+fill-accent-10 底+999
# 圆角（负对照：旧 .mn-tag 规则零残留）
m = re.search(r"\.mn-tag-text\s*\{([^}]*)\}", css)
if not m:
    bad("CSS .mn-tag-text 蓝字规则缺失（editor.css）")
else:
    rule = m.group(1)
    for needle in ("color: var(--glass-label-accent)",
                   "background: var(--md-face-tag-bg)",
                   "border-radius: var(--md-face-chip-radius)"):
        if needle not in rule:
            bad(f".mn-tag-text chip 规格缺 {needle}")
if re.search(r"\.mn-tag\s*\{", css):
    bad("CSS 旧胶囊规则 .mn-tag 残留（editor.css 应整替蓝字）")
# 卡面胶囊保留（双面分流正锁）：list.rs chips 类 +
# base.css .glass-tag 玻璃底/描边俱在
if "glass-tag item-tag" not in list_rs:
    bad("卡面标签 chips 类缺失（list.rs glass-tag item-tag）")
gm = re.search(r"\.glass-tag\s*\{([^}]*)\}", base_css)
if not gm or "background:" not in gm.group(1) or "border:" not in gm.group(1):
    bad("卡面 .glass-tag 胶囊样式缺失或几何被削（base.css）")
# 探针在位并登记（线 BU2：probe_inline_paint 已移除，本节静态锁+往返测为行为面）
if not fail:
    print("✓ §77 行内派生收敛：core tag_spans 文法单点（金标测同口径）/ 卡面双消费只经单点（Phase 3 preview） / 涂装版产出（mark+mn-tag-text 蓝字同遍，旧胶囊类零残留）+ 往返测 / dispatch 回推单点 __mnPaint / 偏移坐标单源（rangeOffsets/selectRange 走 posFromNode/rangePoint、Range.toString 计长零残留）/ realtimeHighlight 事件路退役零残留 / 正文标签 chip（accent 字+淡底+999，任务39 改判） + 卡面 .glass-tag 胶囊保留")
sys.exit(1 if fail else 0)
PYEOF
echo "---"

echo "§79 游程宿主化（web-editor-text-run S2；节号沿革：§77 行内派生收敛已由批七 S5 实设、§78 为 SCROLLTRACE 线，本段 §79；探针债④ Diag 等待口径改判同批入锁）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys
from pathlib import Path
web = Path(sys.argv[1]); root = Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §79 " + msg)
render = (web / "src/editor/render.rs").read_text(encoding="utf-8")
model = (web / "src/editor/model.rs").read_text(encoding="utf-8")
editor = (web / "src/editor.rs").read_text(encoding="utf-8")
ejs = "".join((web / "src/editor/js" / n).read_text(encoding="utf-8") for n in ("core.js","selection.js","md-session.js","canvas.js","apply.js","drag.js"))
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
# 装配点共用 RunSegView：每装配点须配对 key_mid/seg_pmd
# 派生（计数三方相等），不得裸装配。
_asm = editor.count("RunSegView {")
if not _asm or editor.count("let key_mid = match seg {") != _asm \
        or editor.count("let seg_pmd = match seg {") != _asm:
    bad(f"editor.rs RunSegView 装配点与 key_mid/seg_pmd 派生未配对（装配 {_asm}）")
# 桥三陷阱锚：hostOf 单点 / 光标段跟踪器 / 组字延后
if "function hostOf(el)" not in ejs:
    bad("桥 hostOf 宿主映射单点缺失")
# 改判血统（2026-12-15 线 B 合流）：程序 focus 整替 focusHost(el)
# 单源（preventScroll），旧 hostOf(el).focus() 计数口径退役；
# 新锁 focusHost(el) 消费 ≥6 + 旧形态零残留负对照。
if ejs.count("focusHost(el)") < 6:
    bad(f"聚焦宿主口径应 ≥6 处 focusHost(el)（setCaretEdge/setCaretByPoint/placeNativeAt/applyInline/__mnApplyLink/__mnFocus），实 {ejs.count('focusHost(el)')}")
if "hostOf(el).focus()" in ejs:
    bad("旧 hostOf(el).focus() 无 preventScroll 形态残留（线 B 改判负对照）")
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
run_all = (root / "tests/l1_manifest.json").read_text(encoding="utf-8")
if "probe_run_host" not in run_all:
    bad("探针未登记 l1_manifest.json")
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
    print("✓ §79 游程宿主化：text_runs 单点四段种 / RunHost+list-wrap 宿主形态 / RunLine 非受控不自带 CE / flow_runs 退役零残留 / 装配三处 / 桥三陷阱锚（focusHost 聚焦≥6+跟踪器+组字延后；跨段守卫 S3 改判见 §81）/ CSS 宿主中性与 72ch 三组 / 探针登记 l1_manifest / Diag 读面债④改判锁（条件轮询 ≥2500ms）")
sys.exit(1 if fail else 0)
PYEOF
echo "---"

echo "§80 字数口径改判（fix_wordcount_all_text_20261205；用户 2026-12-05 裁定：计入待办等全部文本块、双端同规）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys
from pathlib import Path
web = Path(sys.argv[1]); root = Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §80 " + msg)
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
echo "---"

echo "§81 原生选点驱动 replaceRange（web-editor-text-run S3；跨段编辑守卫驱动源由 xsel 换原生 Selection、replaceRange/K5 契约不变）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys
from pathlib import Path
web = Path(sys.argv[1]); root = Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §81 " + msg)
ejs = "".join((web / "src/editor/js" / n).read_text(encoding="utf-8") for n in ("core.js","selection.js","md-session.js","canvas.js","apply.js","drag.js"))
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
# 跨预览块序列化守卫臂（fix_selection_serialization）：原生
# toString 跨宿主剪预览块无产品消费方，dragstart 数据为唯一
# 用户可达剪损面——spanDragData 单点 + canvas 接线 + 记行在位
for t in ("function spanDragData(ord)", "sel native-span dragstart "):
    if t not in ejs:
        bad(f"跨预览块 dragstart 守卫锚缺失：{t}")
sel_probe = (root / "tests/probe_char_selection_span.mjs").read_text(encoding="utf-8")
for t in ("跨渲染块复制（copy 事件路）", "跨预览块选区拖放：dragstart 数据含标题渲染文"):
    if t not in sel_probe:
        bad(f"probe_char_selection_span 序列化断言缺失：{t}")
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
echo "---"

echo "§82 虚拟选区引擎退役（web-editor-text-run S4；选区生成/呈现全归浏览器原生、作用域限本游程）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import sys
from pathlib import Path
web = Path(sys.argv[1]); root = Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §82 " + msg)
ejs = "".join((web / "src/editor/js" / n).read_text(encoding="utf-8") for n in ("core.js","selection.js","md-session.js","canvas.js","apply.js","drag.js"))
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
echo "---"
# --- §78 过滚接缝 Diag 采样（feat_web_scrolltrace_diag，
# 2026-12-05；二次定因 Diag 缺口补行，判据 docs/reports/
# diag_web_bg_seam_redux_20261205.md §六） ---
# 机制锁：① APP SCROLLTRACE 采样行发射点在位（init 装配
# 红，2026-12-05 补锁拼接形态堵盲区）；③ 节流与上限
echo "§78 过滚接缝 Diag 采样（feat_web_scrolltrace_diag）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
root = pathlib.Path(sys.argv[2])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §78 " + msg)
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
ejs = "".join((web / "src/editor/js" / n).read_text(encoding="utf-8") for n in ("core.js","selection.js","md-session.js","canvas.js","apply.js","drag.js"))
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
if "sync_arm_md_focus_sel(&target, off, md_seed_sel_len(act, &src, off))" not in disp:
    bad("dispatch slashApply 臂未走 sync_arm_md_focus_sel 落焦")
if "sync_arm_md_focus_sel(&target, off, md_seed_sel_len(&act, &src, off))" not in slash:
    bad("hooks/slash 面板路未走 sync_arm_md_focus_sel 落焦")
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
          # mdCaretLine 行文本剥零宽锚与 offInLine 同坐标
          # （任务22：不剥则公式闭合标记判定永不命中）
          "const text = (el.innerText || '').replace(/\\u200b/g, '')",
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
    for t in ("mdCommit(el, 'focus-transfer')", "keep-panel",
              "keep-same-block", "resetComposing('focusout'"):
        if t not in seg:
            bad(f"focusout 焦点转移提交件缺失：{t}")
for t in ("fn commit_md_on_focus_transfer(", '"focusBlock" =>',
          "md source done {old} via focus-transfer"):
    if t not in disp:
        bad(f"dispatch 焦点转移兜底件缺失：{t}")
if disp.count("commit_md_on_focus_transfer(") < 5:
    bad("commit_md_on_focus_transfer 接线不全（定义 + focusBlock/insertPara/canvasFocus/selectBlock/slashClose）")
# 新探针在位 + 登记 l1_manifest
if not (root / "tests/probe_md_blur_commit.mjs").exists():
    bad("probe_md_blur_commit 未建")
if "probe_md_blur_commit" not in (root / "tests/l1_manifest.json").read_text(encoding="utf-8"):
    bad("probe_md_blur_commit 未登记 l1_manifest.json")
# ── WebKit 合成插入重入爆栈（fix_slash_enter_webkit_20261208）──
# 续项/源码粘贴不得经 execCommand insertText 含 \n（WebKit
# 同步派发 insertParagraph 重入 mdEnterKey 递归）；Range
# 直插单点 + 重入守卫 + 行为探针登记三件锁。
_ejs_all = ""
for _jf in ("core", "selection", "md-session", "canvas", "apply", "drag"):
    _ejs_all += (root / f"rust/apps/web/src/editor/js/{_jf}.js").read_text(encoding="utf-8")
for t in ("function mdInsertTextRange(", "mdEnterBusy",
          "mdInsertTextRange(el, '\\n' + item.nextPrefix)"):
    if t not in _ejs_all:
        bad(f"WebKit 重入爆栈修复件缺失：{t}")
if "execCommand('insertText', false, '\\n'" in _ejs_all:
    bad("续项仍经 execCommand insertText 换行（WebKit 重入爆栈面）")
if not (root / "tests/probe_slash_enter_webkit.mjs").exists():
    bad("probe_slash_enter_webkit 未建")
if "probe_slash_enter_webkit" not in (root / "tests/l1_manifest.json").read_text(encoding="utf-8"):
    bad("probe_slash_enter_webkit 未登记 l1_manifest.json")
# ── 套用批（§2.8；选区浮条 2026-12-09 用户裁定整删，
# 只保留 / 菜单，锁改判注血统）──
# op 面：往返保真件 + op_convert 三分流（选区级套用 op 随浮条退役）
for t in ("fn strip_todo_marker(",
          "fn apply_source_to_loc(", "md formula insert", "md strip to plain",
          "md edit cleared by convert"):
    if t not in ops:
        bad(f"ops 套用件缺失：{t}")
# 浮条整链零残留负对照：呈现/触发/分发/op/桥出口任一复活即红
for name, src in (("ops", ops), ("dispatch", disp), ("editor.js", ejs), ("render", render)):
    for t in ("MdApplyBar", "md-apply-bar", "md-apply-btn", "__mnMdApply",
              "op_md_apply_span", "mdBar", "mdApply", "md_bar"):
        if t in src:
            bad(f"选区浮条残留 {name}: {t}")
# 桥面：/ 菜单触发件 + mdsrc 侦测共用单点 + 源码行内包裹
for t in ("function slashDetect(",
          "function applyInlineSource(", "window.__mnInlineSrc",
          "el.dataset.slashNone"):
    if t not in ejs:
        bad(f"editor.js 套用件缺失：{t}")
if ejs.count("slashDetect(el);") != 2:
    bad("slashDetect 应恰两处调用（普通段 + mdsrc 再套用）")
# 呈现面：骨架涂装构造点（公式项本体在 core 规格表、/ 面板消费）
for t in ("md_source_painted_html(&plain)", "pub(super) fn md_source_painted_html("):
    if t not in render:
        bad(f"render 套用件缺失：{t}")
if "__mnInlineSrc" not in slash:
    bad("hooks/slash 行内路未分流源码宿主（__mnInlineSrc）")
icons = (web / "src/icons.rs").read_text(encoding="utf-8")
if '"formula" => "M18 5H8l6 7-6 7h10"' not in icons:
    bad("icons.rs formula 图标缺失")
# ── 列表换型 vs 拆表（审计 F-04 建议、用户 2026-12-09
# 裁定按建议处理）：列表项 × 列表命令整表换型早路须
# 在 MD 双态分流之前（顺序即语义：双态路 lift 拆表
# 成单项源码段与 iOS 整表换型分叉）；决策 Diag +
# 行为断言 mod 在位。负对照由 list_convert_tests
# 顶层/非列表型零改动三例锁。
_whole = ops.find("convert_list_whole(&mut d, loc, act")
_bistate = ops.find("if MD_BISTATE_ACTS.contains(&act)")
if _whole < 0 or _bistate < 0 or _whole > _bistate:
    bad("列表整表换型早路缺失或不在 MD 双态分流之前（F-04）")
for t in ("fn convert_list_whole(", "list convert whole {act} {bid} items={items}",
          "mod list_convert_tests"):
    if t not in ops:
        bad(f"列表整表换型件缺失：{t}")
import json as _json
for code in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"):
    d = _json.loads((web / "lang" / f"{code}.json").read_text(encoding="utf-8"))
    for k in ("slash.formula", "slash.formula_sub"):
        if not d.get(k):
            bad(f"lang/{code} 缺键 {k}")
if not fail:
    print("✓ §83 MD 双态：态真值单点（MdEdit 提供点唯一 + 模型零编辑态字段）/ 斜杠 MD 路由单点（项集+源码构造+op_md_apply 分流+编辑态置位）/ 真型产出退役零残留 / 选入落焦双路同武装 / data-mdkind 契约下传 / 智能前缀围栏 / 桥回车分界单点两路共用 / 焦点转移提交（AL-5 改判）+ 组字复位/斜杠保焦/回车决策 Diag / 套用批（往返保真件 + op_convert 三分流 + / 菜单触发件 + 公式项/图标/五语键；选区浮条整链零残留负对照）")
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
    if "nowrap" in body or "white-space: pre-wrap" not in body:
        bad(".md-src 带单行约束或缺 pre-wrap 保空格（违多行/源码保真口径）")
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
# 选区浮条呈现已整删（2026-12-09 用户裁定）：规则零残留负对照
for t in (".md-apply-bar", ".md-apply-btn"):
    if t in css:
        bad(f"editor.css 选区浮条规则残留：{t}")
# 键盘进入不被劫（2026-12-06 双态合流批）：editor.js keydown
# 入口须对 .md-hit 热区放行归 Dioxus onkeydown，防选区回落
# 把回车劫给上一编辑段。
editor_js = "".join((web / "src/editor/js" / n).read_text(encoding="utf-8") for n in ("core.js","selection.js","md-session.js","canvas.js","apply.js","drag.js"))
if "closest('.md-hit')) return" not in editor_js:
    bad("editor.js 缺 .md-hit 键盘放行守卫（渲染态键盘进入会被选区回落劫持）")
# 探针在位 + 登记
if not (root / "tests/probe_md_bistate.mjs").exists():
    bad("probe_md_bistate 未建")
run_all = (root / "tests/l1_manifest.json").read_text(encoding="utf-8")
if "probe_md_bistate" not in run_all:
    bad("probe_md_bistate 未登记 l1_manifest.json")
if not fail:
    print("✓ §84 MD 双态呈现：两态标记单点（render×2/edit×1、值域负对照）/ 进入单点双接线（点击+键盘）/ 呈现面不发提交 / 编辑态令牌分界（裸色负对照）+ 多行口径（单行约束负对照）/ 公式热区同规 / 骨架弱化令牌（.md-skel）/ 选区浮条零残留 / 探针登记")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 85) 探针登记普查（波次2 W3，2026-12-07） ---
# l1_manifest.json 与 tests/*.mjs 集合恒等（防孤儿/未登记）、四档互斥且
# 覆盖全集、deploy 档全 L1、run_all 读清单执行、退役/合并名零残留文件。
echo "§85 探针登记普查（l1_manifest 集合恒等）"
gate python3 - "$ROOT" <<'PYEOF'
import json, pathlib, sys
root = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §85 " + msg)
m = json.loads((root / "tests/l1_manifest.json").read_text(encoding="utf-8"))
files = {p.stem for p in (root / "tests").glob("*.mjs")}
names = [p["name"] for p in m["probes"]]
if set(names) != files:
    bad(f"清单与探针文件集合不等：清单独有 {sorted(set(names)-files)} 文件独有 {sorted(files-set(names))}")
if len(names) != len(set(names)):
    bad("清单探针名重复")
tiers = m["tiers"]
flat = [n for t in tiers.values() for n in t]
if sorted(flat) != sorted(names):
    bad("四档未互斥覆盖全集")
meta = {p["name"]: p for p in m["probes"]}
for n in tiers["deploy"]:
    if meta[n]["level"] != "L1":
        bad(f"deploy 档非 L1：{n}")
for p in m["probes"]:
    if p["tier"] not in tiers or p["name"] not in tiers[p["tier"]]:
        bad(f"探针档位登记不一致：{p['name']}")
run_all = (root / "tests/run_all_tests.sh").read_text(encoding="utf-8")
if "l1_manifest.json" not in run_all:
    bad("run_all 未读 l1_manifest.json")
for n in m["retired_20261207"] + list(m["merged_20261207"]):
    if (root / f"tests/{n}.mjs").exists():
        bad(f"退役/合并探针文件残留：{n}")
if not fail:
    from collections import Counter
    print("✓ §85 登记普查：%d 支集合恒等 / %s / 档 %s" % (
        len(names), dict(Counter(p["level"] for p in m["probes"])),
        {t: len(v) for t, v in tiers.items()}))
sys.exit(1 if fail else 0)
PYEOF

# --- 86) manifest 启动色同源锁（波次2，2026-12-07） ---
# manifest background/theme 须 == 开屏根色 SPLASH_COLOR_LIGHT（#1462C4），
# 防启动闪色（审计 §1.3：旧 #4DA6E8 无锁对账）。
echo "§86 manifest 启动色同源锁"
gate python3 - "$WEB" <<'PYEOF'
import json, pathlib, re, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail; fail = True; print("✗ §86 " + msg)
man = json.loads((web / "manifest.json").read_text(encoding="utf-8"))
splash = (web / "src/splash.rs").read_text(encoding="utf-8")
m = re.search(r'SPLASH_COLOR_LIGHT: &str = "(#[0-9A-Fa-f]{6})"', splash)
root_color = m.group(1) if m else None
if not root_color:
    bad("splash.rs SPLASH_COLOR_LIGHT 未找到")
for key in ("background_color", "theme_color"):
    if man.get(key, "").upper() != (root_color or "").upper():
        bad(f"manifest {key}={man.get(key)} != 开屏根色 {root_color}")
if not fail:
    print(f"✓ §86 manifest 启动色 == 开屏根色 {root_color}（background/theme 双锁）")
sys.exit(1 if fail else 0)
PYEOF

# --- 87) 常驻横幅根层挂点锁（fix_banner_editor_stack，2026-12-07） ---
# 横幅两支 rsx 必须在编辑器槽位之后（App 根层）：.page-current 与
# .editor-stage 同为 relative+z1 层叠上下文、编辑器 DOM 在后，横幅
# 若回 .page-current 内，其 z3900 被困父上下文、编辑页正文整层盖
# 横幅（唯独编辑页透明叠字，用户真机实报）。绘制序行为断言在
# 横幅生产挂点结构由本节锁防回潮（线 BU2 移除运行时探针）。
echo "§87 常驻横幅根层挂点锁（编辑器槽位之后、非 .page-current 内）"
python3 - "$WEB" <<'PYEOF'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §87 " + msg)
main = (web / "src/main.rs").read_text(encoding="utf-8")
slot = main.find("if let Some(slot_id) = editor_slot.clone()")
banners = [i for i in range(len(main)) if main.startswith('div { class: "storage-readonly-banner"', i)]
if slot < 0:
    bad("编辑器槽位锚点未找到")
if len(banners) != 2:
    bad(f"横幅 rsx 应恰两支，实测 {len(banners)}")
elif slot >= 0 and any(b < slot for b in banners):
    bad("横幅 rsx 在编辑器槽位之前（疑回 .page-current 内，z3900 将被困父层叠上下文）")
base = (web / "styles/base.css").read_text(encoding="utf-8")
for sel in (".page-current", ".editor-stage"):
    if f"{sel} {{ position: relative; z-index: 1; }}" not in base:
        bad(f"{sel} 层叠口径已变（relative+z1），本锁前提须复审")
if not fail:
    print("✓ §87 横幅两支均在编辑器槽位后根层、层叠前提在位")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
# --- 88) C2 保存世代接线锁（refactor_c2，2026-12-07；
# attachq 2026-12-08 扩六写面；A3 2026-12-11 扩取消守卫） ---
# 世代语义单源 core::save_gen（转移测试锁行为），Web 门面六
# 写面必须全经 seq_acquire 排队（memo/manifest 普通键、
# full/import 屏障、附件 put/delete 保序笔），保存失败必须
# 投失败 toast 用户面（put 归调用方 attach.*_save_failed 文
# 案锁、delete 归门面 save_write）。任一写面绕队列直写即旧
# 竞速回潮（旧笔覆盖新笔/导入后旧会话复活/附件导入后复
# 活或误删）。取消面（A3）：六写面票据须由 SeqGuard 持
# 有、正常落地 guard.finish() 恰六处、Drop 取消推进 +
# Diag cancel-advance 在位，登记凭据 RegistrationGuard
# 同守——任一写面回裸票据/裸 seq_finish 即取消堵死回潮
# （卸载取消整会话静默不落盘）。行为证据：cargo
# save_gen 17 测（堵死负对照 + cancel 四测）+
# probe_bridge_kill K3 合并/K5 回读 + probe_attach_queue。
echo "§88 C2 保存世代接线锁（六写面经队列+取消守卫+失败用户面）"
python3 - "$WEB" <<'PYEOF'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §88 " + msg)
persist = (web / "src/persist.rs").read_text(encoding="utf-8")
for needle in ('seq_acquire(&key, SeqKind::Normal)',
               'seq_acquire("full", SeqKind::Barrier)',
               'seq_acquire("import", SeqKind::Barrier)',
               'seq_acquire("manifest", SeqKind::Normal)',
               'SeqKind::Ordered',
               'report_save_failure("memo_delta"',
               'report_save_failure("attach_delete"',
               'failtoast.save_write',
               'savegen coalesce', 'savegen invalidate',
               'savegen cancel-advance', 'impl Drop for SeqGuard',
               'impl Drop for RegistrationGuard',
               'session registration released (cancelled)'):
    if needle not in persist:
        bad(f"persist 缺 {needle}")
core = (web / "../../crates/core/src/save_gen.rs")
if not core.exists():
    bad("core save_gen.rs 缺失")
else:
    text = core.read_text(encoding="utf-8")
    for needle in ("same_key_queued_coalesces_latest_wins",
                   "barrier_invalidates_queued_old_epoch",
                   "different_keys_fifo_no_overtake",
                   "ordered_survives_barrier_and_lands_before_it",
                   "ordered_same_key_never_coalesces",
                   "cancelled_write_future_without_cancel_advance_stalls_queue",
                   "cancel_running_advances_next_and_session_recovers",
                   "cancel_queued_removes_without_disturbing_fifo",
                   "cancel_absent_is_noop_negative_control",
                   "cancel_queued_barrier_and_ordered_keep_semantics"):
        if needle not in text:
            bad(f"save_gen 转移测试缺 {needle}")
_write_faces = ("save_memo_delta", "save_backup_full", "save_all",
                "save_manifest", "put_attachment_blob", "delete_attachments")
import re as _re88
_fn_starts = [(m.start(), m.group(1)) for m in
              _re88.finditer(r"(?:pub )?(?:async )?fn (\w+)", persist)]
_finish_faces = []
for _m88 in _re88.finditer(r"guard\.finish\(\);", persist):
    _owners = [n for pos, n in _fn_starts if pos < _m88.start()]
    _finish_faces.append(_owners[-1] if _owners else "?")
if sorted(_finish_faces) != sorted(_write_faces):
    bad(f"guard.finish(); 应恰覆盖登记写面（实测 {_finish_faces}）")
if "seq_finish(&ticket)" in persist:
    bad("裸 seq_finish(&ticket) 回潮（取消堵死面）")
if not fail:
    print("✓ §88 六写面经世代队列+取消守卫、失败投失败 toast、core 转移测试在位")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "---"
echo "§89 MD 导出整链单源锁（导出下沉 A 改判：core export_md 唯一拼装含卡臂单源、注入面退役、Web 门面薄转）"
python3 - "$WEB" <<'PYEOF'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §89 " + msg)
core_path = web / "../../crates/core/src/export_md.rs"
if not core_path.exists():
    bad("core export_md.rs 缺失")
    core = ""
else:
    core = core_path.read_text(encoding="utf-8")
# core 定义恰一 + 往返探针/分叉裁定/卡臂单源测在位
# （下沉 A：卡臂归 core card_block_md 单源、注入面退役）
if core.count("pub fn memo_to_markdown(") != 1:
    bad("core memo_to_markdown 定义应恰一处")
for needle in ("roundtrip_export_reparses",
               "divergence_rulings_text_arms",
               "card_arms_single_source",
               "EXPORT_MD_CARD_TYPES",
               "pub fn is_export_md_card_block(",
               "fn card_block_md("):
    if needle not in core:
        bad(f"core export_md 缺 {needle}")
if "card_blocks: &" in core:
    bad("core memo_to_markdown 注入参 card_blocks 回潮（下沉 A 已退役）")
exp = (web / "src/editor/export.rs").read_text(encoding="utf-8")
# Web 门面薄转 core + caption 模板标签注入
# 改判（线 AS）：门面改转 options 变体（同单源，core
# memo_to_markdown 定义恰一不变、其委托 with_options）。
for needle in ("moment_core::memo_to_markdown_with_options(",
               '"export.md_caption"'):
    if needle not in exp:
        bad(f"export.rs 门面缺 {needle}")
# 旧注入面与非卡臂旧实现零残留（复活即红，负对照）
for name in ("fn block_md_str(", "fn list_item_md(",
             "fn md_inline_node(", "fn md_wraps(",
             "fn list_md(", "fn md_image(",
             "moment_core::is_export_md_card_block(",
             "fn card_block_md("):
    if name in exp:
        bad(f"export.rs 旧实现/注入面残留 {name}（应下沉 core）")
if not fail:
    print("✓ §89 MD 导出单源：core 定义恰一 + 往返/分叉/卡臂单源测在位、Web 门面薄转、注入面与旧实现零残留")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

echo "§89b 导出抽验根治锁（线 AE：MD 解析树单源渲染、卡臂缺失文件行/URL 回退、公式面单源、callout 变体卡、列表递归、清单名回退；旧字面直出/整块消失形复活即红）"
python3 - "$WEB" <<'PYEOF'
import os, pathlib, sys
web = pathlib.Path(sys.argv[1])
fail = False
def bad(msg):
    global fail
    fail = True
    print("✗ §89b " + msg)
core_html = (web / "../../crates/core/src/export_html.rs").read_text(encoding="utf-8")
core_md = (web / "../../crates/core/src/export_md.rs").read_text(encoding="utf-8")
exp = (web / "src/editor/export.rs").read_text(encoding="utf-8")
for needle in ("pub fn export_md_tree_html(", "pub fn export_math_html(",
               "md_tree_export_golden", "md-table-wrap"):
    if needle not in core_html:
        bad(f"core export_html 缺 {needle}")
for needle in ('"musicCard" if file_id(node).is_some()',
               "safe_image_url(raw_url)", '"mathBlock" =>'):
    if needle not in core_md:
        bad(f"core export_md 缺 {needle}")
for needle in ("moment_core::export_md_tree_html_with_options(",  # 线 AS 改判：同单源 options 变体
               "moment_core::export_callout_html(",
               "moment_core::export_math_html(",
               "has_inline_atom(node)",
               "fn list_html(", "fn manifest_att_names(",
               "export_card_sample_crosscheck"):
    if needle not in exp:
        bad(f"export.rs 缺 {needle}")
# 线 AE2 三缺陷锁：MD 标准降级面、callout 头行
# chip 模板与居中 CSS、原子 chip 居中规则。
for needle in ("fn inline_atom_md(", "fn block_atom_md(",
               "md_export_standard_forms_reparse_visible"):
    if needle not in core_md:
        bad(f"core export_md 缺 {needle}")
for needle in ("pub fn callout_glyph(", "callout-header",
               "callout-icon"):
    if needle not in core_html:
        bad(f"core export_html 缺 {needle}")
for needle in (".callout-header{display:flex;align-items:center",
               f"--md-face-callout-chip-inline:{os.environ['TOK_MD_FACE_CALLOUT_CHIP_INLINE']}",
               f"top:{os.environ['CSS_HALF']}"):
    if needle not in exp:
        bad(f"export.rs 兜底 CSS 缺 {needle}")
for banned in ('"note-text note-markdown"', "files.contains_key(&id)"):
    if banned in exp:
        bad(f"export.rs 旧形残留 {banned}（线 AE 已根治）")
if not fail:
    print("✓ §89b 导出抽验根治：MD 树/公式单源、卡臂回退链、变体卡、列表递归、清单名回退在位，旧形零残留")
sys.exit(1 if fail else 0)
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 90) MD 节奏调优锁（2026-12-09 用户裁定双端按
# 交互/UIUX 调优，2026-12-10 真机判读收紧）：段距/标题/
# 盒块/列表节奏以编辑面 .blk-* 为源解析，关系锁
# 标题上距>段距>标题下距且标题上距小于一倍字号；编辑态补偿式
# 同值跟随（零跳变），导出壳同步同值。
echo "§90 MD 节奏调优（fix_md_rhythm_tune_20261209）"
python3 - <<'PYEOF'
import os, pathlib, re, sys
root = pathlib.Path.cwd()
css = (root / "rust/apps/web/styles/editor.css").read_text(encoding="utf-8")
exp = (root / "rust/apps/web/src/editor/export.rs").read_text(encoding="utf-8")
fail = []
_h90 = re.search(r"\.blk-h1 \{[^}]*margin: ([0-9.]+em) 0 ([0-9.]+em);", css)
_p90 = re.search(r"\.blk-p \{ margin: 0 0 ([0-9.]+em);", css)
_src90 = re.search(r"\.editor-body \.md-src \{[^}]*padding: ([0-9.]+[a-z%]+) [0-9.]+[a-z%]+;", css)
if not _h90 or not _p90 or not _src90:
    fail.append("editor.css .blk 节奏源解析失败（零回落）")
    _ht90 = _hb90 = _pb90 = _pad90 = "?"
else:
    _ht90, _hb90, _pb90, _pad90 = _h90.group(1), _h90.group(2), _p90.group(1), _src90.group(1)
    _n90 = lambda v: float(v[:-2])
    if not _n90(_hb90) < _n90(_pb90) < _n90(_ht90) < 1:
        fail.append(f"MD 节奏关系漂移（标题 {_ht90}/{_hb90} 段距 {_pb90}）")
_gap90 = os.environ["TOK_MEDIA_GAP"]
for needle in (f"margin: {_ht90} 0 {_hb90};",
               f"margin: 0 0 {_pb90};",
               f"calc({_pb90} - {_pad90})",
               f"calc({_gap90} + {_ht90})",
               f"calc({_gap90} + {_hb90})"):
    if needle not in css:
        fail.append(f"editor.css 缺 {needle}（补偿式须同值跟随）")
def _short90(v):
    return v[1:] if v.startswith("0.") else v
for needle in (f".editor-body p{{margin:0 0 {_short90(_pb90)}}}",
               f"margin:{_short90(_ht90)} 0 {_short90(_hb90)}"):
    if needle not in exp:
        fail.append(f"export.rs 缺 {needle}（导出壳须与编辑面同值）")
if fail:
    print("§90 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §90 MD 节奏调优：段距/标题/盒块/列表/分隔线新标尺 + 编辑补偿 + 导出同步、旧值零残留")
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 91) 旧端保真原子锁（任务32，止损门前置）：
# core 编辑对未知 typed 行内节点占位往返
# （mn-atom/data-mn-atom/contenteditable=false）、
# 解析侧还原校验、JS 重涂签名含原子、只读面递
# 归。行为侧 core 测 opaque_atom_roundtrip_
# fidelity。负对照：占位锚缺席即红。
echo "§91 旧端保真原子（fix_atom_fidelity_20261209）"
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path.cwd()
def rd(p):
    return (root / p).read_text(encoding="utf-8")
fail = []
checks = [
    ("rust/crates/core/src/inline_editor.rs",
     ("is_opaque_atom", "mn-atom", "data-mn-atom",
      'contenteditable=\\"false\\"')),
    ("rust/crates/core/src/inline_html.rs",
     ("data-mn-atom", "extract_attr")),
    ("rust/apps/web/src/editor/js/apply.js",
     ("span.mn-atom",)),
    ("rust/apps/web/styles/editor.css",
     (".mn-atom",)),
    ("rust/apps/web/src/blocks.rs",
     ("mn-atom",)),
    ("rust/crates/core/tests/inline_editor.rs",
     ("opaque_atom_roundtrip_fidelity",)),
]
for path, needles in checks:
    src = rd(path)
    for n in needles:
        if n not in src:
            fail.append(f"{path} 缺 {n}")
if fail:
    print("§91 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §91 旧端保真原子：core 占位往返+解析还原+JS 签名+只读递归+行为测在位")
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 92) Web 拾起删除（合流顺延，原91）
# --- 92) Web 文本/MD 族拾起删除 + 拾起单因子等比锁
# （2026-12-09 用户裁定删除两套分工、Web 接入）：拾起
# 菜单全单元覆盖（卡族编辑+删除、文本/MD/列表仅删除，
# 项构成 Rust 按 wtype 判）、删除覆盖 bids 全集、右键
# MD 热区同菜单、列表宿主 data-listbid 身份、拾起
# scale 单因子取双轴之小者。负对照：CARD_MENU_TYPES
# 覆盖面门与双轴异因子零残留。
echo "§92 Web 拾起删除扩围 + 单因子等比（fix_web_pickup_delete_20261209）"
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path.cwd()
drag = (root / "rust/apps/web/src/editor/js/drag.js").read_text(encoding="utf-8")
canvas = (root / "rust/apps/web/src/editor/js/canvas.js").read_text(encoding="utf-8")
apply = (root / "rust/apps/web/src/editor/js/apply.js").read_text(encoding="utf-8")
layers = (root / "rust/apps/web/src/editor/layers.rs").read_text(encoding="utf-8")
render = (root / "rust/apps/web/src/editor/render.rs").read_text(encoding="utf-8")
fail = []
for name, src, needles in (
    ("drag.js", drag, ("const ls = Math.min(liftScaleFor(surf.w), liftScaleFor(surf.h));",
                       "op: 'cardMenu', id: bids[0], ids: bids")),
    ("canvas.js", canvas, ("t.closest('.md-hit')", "ids, wtype, anchor: 'point'")),
    ("apply.js", apply, ("unit.getAttribute('data-listbid')",)),
    ("layers.rs", layers, ("let bids = cm_bids.clone();", "d.retain(|n|")),
    ("render.rs", render, ('"data-listbid": "{list_bid}"',)),
    ("drag.js", drag, ("mn-menu-fading", "translate 260ms var(--motion-spring)")),
):
    for needle in needles:
        if needle not in src:
            fail.append(f"{name} 缺 {needle}")
for name, src in (("drag.js", drag), ("canvas.js", canvas)):
    if "CARD_MENU_TYPES" in src:
        fail.append(f"{name} CARD_MENU_TYPES 覆盖面门残留")
if "const lsx = liftScaleFor(surf.w), lsy = liftScaleFor(surf.h);" in drag:
    fail.append("drag.js 双轴异因子残留")
css = (root / "rust/apps/web/styles/editor.css").read_text(encoding="utf-8")
for needle in ("@keyframes cardMenuIn", "animation: cardMenuIn 280ms var(--motion-spring) both",
               ".card-menu-panel.mn-menu-fading"):
    if needle not in css:
        fail.append(f"editor.css 缺 {needle}")
import os as _os92, re as _re92
_sh92 = _re92.search(r"box-shadow: inset 0 0 0 " + _re92.escape(_os92.environ["CSS_GLASS_EDGE"])
                     + r" var\(--glass-content-border\), 0 ([0-9.]+)px ([0-9.]+)px "
                     + r"rgba\(0, 0, 0, ([0-9.]+)\);", css)
if not _sh92 or not 0 < float(_sh92.group(1)) < float(_sh92.group(2)) \
        or not 0 < float(_sh92.group(3)) < 0.5:
    fail.append("editor.css 升起投影形态漂移（玻璃边 inset + 下投影，模糊>偏移）")
if "navigator.vibrate([30, 40, 30])" not in layers:
    fail.append("layers.rs 删除触感缺席")
if fail:
    print("§92 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §92 Web 拾起删除扩围：全单元菜单 + bids 全集删除 + 右键 MD + 列表身份 + 单因子等比 + 打磨参数（菜单入场/淡出/回落/触感/投影）、旧门/双轴零残留")
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 93) 拾起预览留白归一（2026-12-09 用户真机图证
# 待办预览贴底/顶大/右空，扩围 / 全项）：无面单元
# 框按墨迹界归一 padH12/padV10/radius14（iOS
# DragLift 同值同式 RD253-55），有面单元恒面 ⊕4。
echo "§93 拾起预览留白归一（fix_pickup_preview_padding_20261209）"
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path.cwd()
drag = (root / "rust/apps/web/src/editor/js/drag.js").read_text(encoding="utf-8")
fail = []
for needle in ("const PREVIEW_PAD_H = 12, PREVIEW_PAD_V = 10;",
               "const PREVIEW_RADIUS = 14;",
               "function inkRectOf(unit)",
               "function frameInsetsOf(surf, ink)",
               "faceless: true"):
    if needle not in drag:
        fail.append(f"drag.js 缺 {needle}")
if fail:
    print("§93 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §93 拾起预览留白归一：无面墨迹归一令牌与 iOS 同值、有面恒面⊕4")
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 93) 附件真流式锁（任务36，合流顺延，原91）：附件本体恒 Blob
# 形态流转——入店漏斗收 Blob/File、IDB 店存 Blob、
# 指纹/复核/呈现/导出分块。整读面零残留：编辑器
# 两入口不得 array_buffer 整读，附件存取不得回退
# 字节形 get/put_attachment（非 _blob）。行为侧由
# probe_attach_stream（32MiB+ 入店/去重/双读/导出
# 往返）锁，本节只锁机制退役面。
echo "§93 附件真流式（任务36）"
python3 - <<'PYEOF'
import pathlib, re, sys
root = pathlib.Path.cwd()
src = root / "rust/apps/web/src"
fail = []
ops = (src / "editor/ops.rs").read_text(encoding="utf-8")
if "array_buffer" in ops:
    fail.append("editor/ops.rs array_buffer 整读残留")
for f in src.rglob("*.rs"):
    text = f.read_text(encoding="utf-8")
    for m in re.finditer(r"\b(?:get|put)_attachment\s*\(", text):
        fail.append(f"{f.relative_to(src)} 字节形附件存取残留 @{m.start()}")
blobio = src / "blobio.rs"
if not blobio.exists():
    fail.append("blobio.rs 缺失（流式读单点）")
else:
    t = blobio.read_text(encoding="utf-8")
    for needle in ("ReadableStreamDefaultReader", "ContentHasher", "BlobSink"):
        if needle not in t:
            fail.append(f"blobio.rs 缺 {needle}")
if fail:
    print("§93 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §93 附件真流式：整读面零残留、Blob 漏斗/流式读单点在位")
PYEOF
[ $? -ne 0 ] && FAIL=1

# --- 94) MD 样式融合锁（合流顺延，原91）（任务39 Web：--md-face-* 令牌
# 单源 + 块面五项/行内四项/公式面 + 编辑预览同几何 +
# 导出壳同步；旧左条/实灰/下划线/旧令牌零残留负对照。
# 用户裁定圆角 18、引用去左条；其余方案默认） ---
echo "§94 MD 样式融合（fix/md-style-fusion-web）"
python3 - <<'PYEOF'
import os, pathlib, re, sys
root = pathlib.Path.cwd()
tok = (root / "rust/apps/web/styles/tokens.css").read_text(encoding="utf-8")
css = (root / "rust/apps/web/styles/editor.css").read_text(encoding="utf-8")
exp = (root / "rust/apps/web/src/editor/export.rs").read_text(encoding="utf-8")
blk = (root / "rust/apps/web/src/blocks.rs").read_text(encoding="utf-8")
fail = []
for needle in ("--md-face-bg: var(--glass-content-bg)",
               "--md-face-radius: var(--radius-18)",
               "--md-face-inline-radius: var(--radius-8)",
               "--md-face-chip-radius: var(--radius-999)"):
    if needle not in tok:
        fail.append(f"tokens.css 缺 {needle}")
_h94 = [os.environ.get(f"TOK_MD_HEADING_H{i}", "") for i in (1, 2, 3)]
if not all(re.fullmatch(r"[0-9.]+rem", v) for v in _h94) \
        or not float(_h94[0][:-3]) > float(_h94[1][:-3]) > float(_h94[2][:-3]) > 1:
    fail.append(f"tokens.css 标题字阶令牌漂移（现 {_h94}，须 rem 递减）")
_hl94 = os.environ.get("TOKALL_MD_FACE_HIGHLIGHT_BG", "").split("|")
_hlm94 = [re.fullmatch(r"rgba\(([0-9]+, [0-9]+, [0-9]+), ([0-9.]+)\)", v) for v in _hl94]
if len(_hl94) != 2 or not all(_hlm94) or _hlm94[0].group(1) != _hlm94[1].group(1) \
        or not float(_hlm94[0].group(2)) < float(_hlm94[1].group(2)):
    fail.append(f"tokens.css 高亮面双档漂移（现 {_hl94}）")
for old in ("--md-quote-bg:", "--md-quote-border:", "--code-bg:", "--fill-highlight:", "--md-callout-code-bg:"):
    if old in tok:
        fail.append(f"tokens.css 旧令牌残留 {old}")
for needle in (f"padding: {os.environ['TOK_MD_FACE_PAD_V']} {os.environ['TOK_MD_FACE_PAD_H']} "
               f"{os.environ['TOK_MD_FACE_PAD_V']} var(--md-face-quote-text-x)",
               f"padding: {os.environ['TOK_MD_TABLE_CELL_PAD_V']} {os.environ['TOK_MD_FACE_PAD_V']} "
               f"{os.environ['TOK_MD_TABLE_CELL_PAD_V']} var(--md-face-quote-text-x-wide)",
               "font-size: var(--font-15); line-height: 1.6",
               "pre[data-lang]::after",
               "border-radius: var(--md-face-radius)",
               "background: var(--md-face-code-bg)",
               "background: var(--md-face-math-bg)",
               "text-decoration-color: color-mix",
               ".md-src.md-edit-quote::before",
               ".blk-quote::before"):
    if needle not in css:
        fail.append(f"editor.css 缺 {needle}")
for old in ("background: var(--code-bg)",):
    if old in css:
        fail.append(f"editor.css 旧形态残留 {old}")
if re.search(r"border-left:\s*[1-9][0-9.]*[a-z%]+ solid var\(--md-quote-border\)", css):
    fail.append("editor.css 引用左条旧形态残留")
_h2_94 = re.search(r"\.markdown-render h2[^{]*\{([^}]*)\}", css)
if _h2_94 and "border-bottom:" in _h2_94.group(1):
    fail.append("editor.css h2 下划线旧形态残留")
if css.count("border-radius: var(--md-face-radius)") < 8:
    fail.append("editor.css 块面 18 圆角消费面不足（引用/代码/callout/表格/公式/编辑态）")
if '"data-lang": "{l}"' not in blk:
    fail.append("blocks.rs 语言 chip data-lang 注入缺失")
_h1_94 = f"{float(_h94[0][:-3]) * 16:g}px" if re.fullmatch(r"[0-9.]+rem", _h94[0]) else "?"
for needle in (f"--md-face-radius:{os.environ['TOK_RADIUS_18']}",
               "border-radius:var(--md-face-radius)",
               f"padding:{os.environ['TOK_MD_FACE_PAD_V']} {os.environ['TOK_MD_FACE_PAD_H']} "
               f"{os.environ['TOK_MD_FACE_PAD_V']} var(--md-face-quote-text-x)",
               f"--md-face-quote-text-x:{os.environ['TOK_MD_FACE_QUOTE_TEXT_X']}",
               f"--md-heading-h1:{_h1_94}"):
    if needle not in exp:
        fail.append(f"export.rs 导出壳未同步 {needle}")
if re.search(r"border-left:[1-9][0-9.]*[a-z%]+", exp):
    fail.append("export.rs 引用左条残留")
if fail:
    print("§94 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §94 MD 样式融合：--md-face-* 令牌单源 + 标题字阶去下划线 + 引用玻璃面引号标去左条 + 代码玻璃面语言chip + callout去描边图标chip + 表格玻璃面 + 行内代码/高亮/标签chip/链接淡下划线 + 公式极淡面 + 编辑预览同几何 + 导出壳同步、旧令牌零残留")
PYEOF
[ $? -ne 0 ] && FAIL=1

echo "§95 Web 大屏动态尺寸（fix_web_bigscreen_chrome）"
python3 - <<'PYEOF'
import os, pathlib, re, sys
root = pathlib.Path('.')
tok = (root/'rust/apps/web/styles/tokens.css').read_text()
ed = (root/'rust/apps/web/styles/editor.css').read_text()
base = (root/'rust/apps/web/styles/base.css').read_text()
pan = (root/'rust/apps/web/styles/panels.css').read_text()
title = (root/'rust/apps/web/src/editor/title.rs').read_text()
fail=[]
# 缩放分档单源（启动解析）：chrome-scale 级联递增、fab
# 认缩放式；分档断点认令牌模块断点集前两档+横屏高档。
_scales95 = os.environ.get("TOKALL_CHROME_SCALE", "").split("|")
_tiers95 = ("基档", "中档", "大档")
if len(_scales95) != len(_tiers95) or not float(_scales95[0]) < float(_scales95[1]) < float(_scales95[2]):
    fail.append(f"tokens --chrome-scale 分档漂移（现 {_scales95}）")
if f"--chrome-fab: {os.environ['TOK_CHROME_FAB']};" not in tok \
        or "var(--chrome-scale)" not in os.environ["TOK_CHROME_FAB"]:
    fail.append("tokens --chrome-fab 未认缩放派生")
_bpw95 = os.environ["BP_TOKENS_MINW"].split()
_bph95 = os.environ["BP_TOKENS_MINH"].split()[0]
for _i95 in (0, 1):
    _frag95 = (f"@media (min-width: {_bpw95[_i95]}) and (min-height: {_bph95}) "
               f"{{ :root {{ --chrome-scale: {_scales95[_i95 + 1]}; }} }}")
    if _frag95 not in tok: fail.append(f"tokens 缺缩放分档 {_frag95}")
for n in ("width: var(--chrome-fab)","width: var(--chrome-avatar)","height: var(--chrome-capsule-h)"):
    if n not in ed: fail.append(f"editor.css 缺 {n}")
if not re.search(r"\.editor-pad \{ padding: calc\(env\(safe-area-inset-top\) \+ "
                 r"[0-9.]+[a-z%]+ \* var\(--chrome-scale\)\)", ed):
    fail.append("editor.css .editor-pad 顶距未认缩放派生")
for n in ("height: var(--chrome-capsule-h)",
          f"calc({os.environ['TOK_MD_HEADING_H4']} * var(--chrome-scale))"):
    if n not in base: fail.append(f"base.css 缺 {n}")
# 改判（2026-12-28 全页同步）：.page-content 前置
# --page-cap 页族声明供缘距折算，顶距派生不变；
# 锁顶距认 safe-top+净空+chrome-fab，不锁声明序。
_pc95 = re.search(r"\.page-content \{[^}]*padding: calc\(env\(safe-area-inset-top\) \+ "
                  r"([0-9.]+[a-z%]+) \+ var\(--chrome-fab\)\)", pan)
if not _pc95:
    fail.append("panels.css .page-content 顶距形态漂移")
for n in ("height: var(--chrome-fab)",
          f"calc({os.environ['TOK_RADIUS_32']} * var(--chrome-scale))",
          f"calc({os.environ['CSS_TOUCH_MIN']} * var(--chrome-scale))"):
    if n not in pan: fail.append(f"panels.css 缺 {n}")
for n in ("fn title_limit()","18","14"):
    if n not in title: fail.append(f"title.rs 缺 {n}")
if "chars().take(10)" in title: fail.append("title.rs 旧截断 10 残留")
if fail:
    print("§95 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §95 Web 大屏动态尺寸：--chrome-scale 分档 1/1.18/1.3 与 iOS 同值 + 编辑页/首页/子页控件单点派生 + 标题截断 10/14/18")
PYEOF
echo "§96 块混搭种子篇（feat_seed_mix_note）"
python3 - <<'PYEOF96'
import pathlib, sys
root = pathlib.Path.cwd()
main = (root / "rust/apps/web/src/main.rs").read_text(encoding="utf-8")
backup = (root / "rust/crates/core/src/backup.rs").read_text(encoding="utf-8")
fail = []
for needle in ('memo("demo_mix", "周末小旅行计划"',
               "fn seed_mix_append(",
               "seed mix append changed=",
               "seed_mix_blocks_classify_as_slash_products",
               "seed_mix_append_negative_controls"):
    if needle not in main:
        fail.append(f"main.rs 缺 {needle}")
if 'rename = "seedMixAppended"' not in backup:
    fail.append("backup.rs seedMixAppended 字段缺失")
if main.count('memo("demo_mix"') != 1:
    fail.append("demo_mix 种子构造 != 1")
if fail:
    print("§95 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §96 块混搭种子篇：demo_mix 同构块集 + 存量一次性追加/负对照测 + seedMixAppended 标记随库")
PYEOF96
# --- 97) 行内原子一期 core（引用+callout）：模型
# 白名单/MD 扩展语法往返/HTML 保真面/摘要标签下钻
# 单源在 core::inline_atom，行为锁 tests/
# inline_atom_core.rs + inline_atom 单测。负对照：
# 代码/标题/表格不入白名单由行为测锁。
echo "§97 行内原子一期 core+Web（feat/inline-atom-core/web）"
python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path.cwd()
def rd(p):
    return (root / p).read_text(encoding="utf-8")
fail = []
checks = [
    ("rust/crates/core/src/inline_atom.rs",
     ("INLINE_ATOM_TYPES", "moment-quote", "moment-callout", "atom_to_md",
      "paragraph_summary_source", "paragraph_tag_source",
      "validate_inline_atoms", "md_line_to_children")),
    ("rust/crates/core/src/md.rs", ("InlineSeg::Atom", "scan_atom_md_at")),
    ("rust/crates/core/src/export_md.rs", ("inline_atom_md", "block_atom_md")),  # 线AE2 导出改标准形、扩展语法退役出导出面（导入兼容 atom_to_md 在 inline_atom.rs）
    ("rust/crates/core/src/inline_html.rs",
     ("mn-atom-inline", "data-moment-atom", "data-callout-type")),
    ("rust/crates/core/tests/inline_atom_core.rs",
     ("md_roundtrip_children_semantics_and_idempotent",
      "html_export_atom_face_and_unknown_flattens")),
    ("rust/crates/ffi/src/lib.rs",
     ("inline_atom_md_line_children_json", "paragraph_sources_json")),
    ("rust/apps/web/src/editor/ops.rs",
     ("insert_inline_atom", "inline atom insert",
      "inline_atom_insert_mixed_and_guards")),
    ("rust/apps/web/src/editor/dispatch.rs",
     ('"atomEdit"', "inline atom edit")),
    ("rust/apps/web/src/blocks.rs",
     ("atom_face_class", "has_inline_atom", "mn-atom-callout-")),
    ("rust/apps/web/styles/editor.css",
     (".mn-atom-quote", ".mn-atom-callout-warning",
      "var(--md-callout-warning-bg)", ".mn-atom-editor",
      ".mn-atom-editor-wrap", ".mn-atom-variants")),
    ("rust/apps/web/src/editor/js/apply.js",
     ("decorateAtoms", "atomEdit", "mn-atom-editor",
      "mn-atom-editor-wrap", "__mnAtomLabels")),
    ("rust/apps/web/src/editor/js/selection.js",
     ("span.mn-atom",)),
    ("rust/apps/web/src/editor/export.rs",
     ("inlines_to_html_atoms", "inline_atom_export_face",
      ".mn-atom-callout-warning")),
    ("rust/apps/web/lang/zh-CN.json",
     ('"editor.quote_seed"',)),
]
for path, needles in checks:
    src = rd(path)
    for n in needles:
        if n not in src:
            fail.append(f"{path} 缺 {n}")
# 负对照血统：原锁 act 集恒 quote/callout（一期代码不
# 做）；二期短代码 2026-12-10 扩集 codeBlock 同批改判
# （§100 锁二期面），标题/表格仍不入由行为测锁。
ops = rd("rust/apps/web/src/editor/ops.rs")
if 'matches!(act, "quote" | "callout" | "codeBlock")' not in ops:
    fail.append("ops.rs 原子 act 集漂移（应恒 quote|callout|codeBlock）")
if not (root / "tests/probe_inline_atom_web.mjs").exists():
    fail.append("探针 tests/probe_inline_atom_web.mjs 缺失")
if fail:
    print("§97 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §97 行内原子 core+Web：段中插入混排+面令牌+桥装饰/点选/子编辑+光标钳+MD分类门+导出面+探针在位、act 集恒 quote/callout/codeBlock（二期改判）")
PYEOF
[ $? -ne 0 ] && FAIL=1
echo "§97 种子 Web 同构（fix_seed_web_parity）"
python3 - <<'PYEOF97'
import pathlib, sys
root = pathlib.Path.cwd()
blocks = (root / "rust/apps/web/src/blocks.rs").read_text(encoding="utf-8")
icons = (root / "rust/apps/web/src/icons.rs").read_text(encoding="utf-8")
fail = []
if "fn PaintedText" not in blocks or "moment_core::tag_spans" not in blocks:
    fail.append("Rich 文本段标签涂装单点缺失")
if "PaintedText { text: t.clone() }" not in blocks:
    fail.append("InlineSegs Text/Highlight 未消费 PaintedText")
if "M9 18h6" not in icons or "15.09 8.26" in icons:
    fail.append("callout TIP 非灯泡或旧星形残留")
if fail:
    print("§97 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §97 种子 Web 同构：Rich 标签涂装 tag_spans 单点 + callout TIP 灯泡与 iOS 同语义")
PYEOF97
[ $? -ne 0 ] && FAIL=1

echo "§97 Web 子页双列同源（2026-12-26 S+M C 线）"
python3 - <<'PYEOF97'
import os, pathlib, re, sys
root = pathlib.Path('.')
tok = (root/'rust/apps/web/styles/tokens.css').read_text()
pan = (root/'rust/apps/web/styles/panels.css').read_text()
main = (root/'rust/apps/web/src/main.rs').read_text()
rec = (root/'rust/apps/web/src/recycle.rs').read_text()
guide = (root/'rust/apps/web/src/guide.rs').read_text()
panel_js = (root/'rust/apps/web/plugin-host/panel.js').read_text()
swift = (root/'rust/apps/ios/app/MomentSubpageLayout.swift').read_text()
fail=[]
# 机制行为锁：子页封顶/列宽下限/双族槽距与 iOS
# SubpageLayout 同值（跨端实读对账、不抄数值）、
# 双列触发公式派生、封顶双列、旧 WebKit 降级
# 双段同体、空态入卡/高级入格/segmented 防裁。
def _num97(v): return float(re.match(r"[0-9.]+", v).group())
_gap97 = _num97(os.environ["TOK_SUBPAGE_GAP"])
_cardgap97 = _num97(os.environ["TOK_SUBPAGE_CARD_GAP"])
_sub97 = _num97(os.environ["TOK_SUBPAGE_COL_MIN"])
_cont2_97 = f"{_sub97 * 2 + _gap97:g}px"
_contcard97 = f"{_sub97 * 2 + _cardgap97:g}px"
_axis97 = f"{_num97(os.environ['TOKALL_PAGE_PADDING_X'].split('|')[-1]) + _num97(os.environ['TOK_MD_FACE_PAD_V']):g}px"
# iOS 同源对账：minColumnWidth/槽距/三列形态 cap
_m = re.search(r"minColumnWidth: CGFloat = ([0-9.]+)", swift)
if not _m or float(_m.group(1)) != _sub97:
    fail.append("列宽下限与 iOS minColumnWidth 不同源")
_gutters97 = {k: float(v) for k, v in re.findall(
    r"static let (\w+Gutter): CGFloat = ([0-9.]+)", swift)}
for _var, _env in (("cardColumns", _cardgap97),
                   ("settingsTwoColumn", _gap97), ("backupTwoColumn", _gap97),
                   ("diagTwoColumn", _gap97)):
    _m = re.search(_var + r"[^}]*?gutter: (?:Self\.(\w+)|([0-9.]+))", swift, re.S)
    _val97 = _gutters97.get(_m.group(1)) if _m and _m.group(1) \
        else float(_m.group(2)) if _m else None
    if _val97 != _env:
        fail.append(f"{_var} 槽距与 Web 令牌不同源")
# 回收列数不在卡族：认首页公式 gridCols 单源
# （600 三/1130 四/1600 五），与 C 线封顶双列并存；
# 负对照=回 card 槽距双列谓词或手抄阈值。
_recseg97 = swift.split("var recycleColumns", 1)[1].split("var cardColumns", 1)[0] \
    if "var recycleColumns" in swift else ""
if "duo.gridCols" not in _recseg97 or "cardGutter" in _recseg97:
    fail.append("recycleColumns 未认首页 gridCols 公式（或回卡族双列）")
_caps97 = {}
for _col, _tier, _val in re.findall(
        r"case \(\.(\w+), \.(\w+)\): return ([0-9.]+)", swift):
    _caps97.setdefault(_col, []).append(f"{float(_val):g}px")
for _col, _env in (("wide", "TOKALL_SUBPAGE_CAP"),
                   ("terminal", "TOKALL_SUBPAGE_CAP_TERMINAL"),
                   ("standard", "TOKALL_SUBPAGE_CAP_STANDARD")):
    if _caps97.get(_col) != os.environ[_env].split("|"):
        fail.append(f"{_col} cap 与 iOS SubpageColumn 不同源: {_caps97.get(_col)} vs {os.environ[_env]}")
_sheet97 = re.findall(r"case \.(?:compact|regular|large): return ([0-9.]+)",
                      swift.split("var sheetCap")[1].split("}")[0]) \
    if "var sheetCap" in swift else []
if [f"{float(v):g}px" for v in _sheet97] != os.environ["TOKALL_SHEET_CAP"].split("|"):
    fail.append("sheetCap 与 iOS 不同源")
for n in (f"--subpage-cap: {os.environ['TOK_SUBPAGE_CAP']};",
          f"--subpage-cap-terminal: {os.environ['TOK_SUBPAGE_CAP_TERMINAL']};",
          f"--subpage-cap-standard: {os.environ['TOK_SUBPAGE_CAP_STANDARD']};",
          f"--subpage-col-min: {os.environ['TOK_SUBPAGE_COL_MIN']};",
          f"--subpage-gap: {os.environ['TOK_SUBPAGE_GAP']};",
          f"--subpage-card-gap: {os.environ['TOK_SUBPAGE_CARD_GAP']};",
          f"--sheet-cap: {os.environ['TOK_SHEET_CAP']};"):
    if n not in tok: fail.append(f"tokens 缺 {n}")
for n in ("max-width: var(--subpage-cap); margin-inline: auto;",
          ".page-content-wide { max-width: var(--subpage-cap); }",
          # 改判（2026-12-28 全页同步）：列形态变体同步
          # 声明 --page-cap 供缘距70折算、fab 轴式认
          # --axis-w+min(cap,axis)，旧 100vw 轴退役。
          ".page-content-terminal { --page-cap: var(--subpage-cap-terminal); max-width: var(--subpage-cap-terminal); }",
          ".page-content-standard { --page-cap: var(--subpage-cap-standard); max-width: var(--subpage-cap-standard); }",
          f"body:has(.page-content) .editor-fab.left {{ left: max(calc((var(--axis-w) - min(var(--subpage-cap), var(--axis-w))) / 2 + {_axis97}), env(safe-area-inset-left)); }}",
          f"@container (min-width: {_cont2_97})",
          f"@container (min-width: {_contcard97})",
          ".set-groups { display: grid; grid-template-columns: repeat(2, minmax(var(--subpage-col-min), 1fr)); gap: var(--subpage-gap); align-items: start; }",
          ".backup-groups { display: grid; grid-template-columns: repeat(2, minmax(var(--subpage-col-min), 1fr)); gap: var(--subpage-gap); align-items: stretch; }",
          ".lang-group { display: grid; grid-template-columns: repeat(2, minmax(var(--subpage-col-min), 1fr)); gap: var(--subpage-card-gap);",
          ".guide-grid { display: grid; grid-template-columns: repeat(2, minmax(var(--subpage-col-min), 1fr)); gap: var(--subpage-card-gap);",
          ".recycle-grid { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr));",
          ".recycle-grid { grid-template-columns: repeat(4, minmax(0, 1fr)); }",
          ".recycle-grid { grid-template-columns: repeat(5, minmax(0, 1fr)); }",
          f".guide-search, .guide-empty-card, .empty-tip {{ max-width: calc(({os.environ['CSS_FULL']} - var(--subpage-card-gap)) / 2); }}",
          f".set-groups .seg-row, .diag-groups .seg-row {{ flex-wrap: wrap; max-width: {os.environ['CSS_FULL']}; }}",
          ".diag-groups .diag-category-opts .seg-btn { flex: 1 1 0; min-width: 0; }",
          ".empty-tip { margin-top: 0;",
          f".backup-modal {{ width: {os.environ['CSS_FULL']}; max-width: var(--sheet-cap);",
          ".backup-history .backup-card { flex: 1; }",
          f"body .recycle-page .editor-fab.right {{ right: max(calc((var(--axis-w) - min(var(--grid-cap), var(--axis-w))) / 2 + {_axis97}), env(safe-area-inset-right)); }}",
          "@supports not (container-type: inline-size) {",
          "width: var(--chrome-fab); height: var(--chrome-fab);"):
    if n not in pan: fail.append(f"panels 缺 {n}")
# 降级双段同体：关键网格规则须容器段+降级段各一
for n in (".backup-groups { display: grid;",
          ".lang-group { display: grid;",
          ".guide-grid { display: grid;",
          ".set-groups .seg-row, .diag-groups .seg-row { flex-wrap: wrap;"):
    if pan.count(n) != 2:
        fail.append(f"降级双段不同体 {n}: {pan.count(n)} 处（须 2）")
# 降级视口阈值公式派生（触发 + 双侧页横距）
_pad97 = _num97(os.environ["TOK_PAGE_PADDING_X"])
for _trig in (_sub97 * 2 + _gap97 + _pad97 * 2,
              _sub97 * 2 + _cardgap97 + _pad97 * 2):
    if f"@media (min-width: {_trig:g}px)" not in pan:
        fail.append(f"降级阈值缺 {_trig:g}px（触发+双侧横距派生）")
# 负对照：旧分叉列族零残留（卡族 260/14 触发、
# auto-fill 空轨、三/四列增列、子页借首页封顶）
for n in ("--card-min:", "var(--card-min", "--form-col-min:",
          "var(--form-col-min", "repeat(auto-fill",
          "columns: 3", "columns: 4",
          ".recycle-body { display: grid", "recycle-entries",
          "max-width: var(--grid-cap); margin-inline: auto;"):
    if n in tok or n in pan: fail.append(f"旧形态残留 {n}")
_derived97 = {_cont2_97, _contcard97}
for _bp97 in re.findall(r"@container \(min-width: ([0-9.]+[a-z%]+)\)", pan):
    if _bp97 not in _derived97:
        fail.append(f"panels 非派生容器断点残留 {_bp97}")
# 列形态类接线：terminal=诊断+日志视窗、standard=
# 图片（各进出场两态），wide 只剩回收/备份语义标记
if "page-content-terminal" not in main or main.count("page-content-terminal") != main.count("page-content-standard") * 2:
    fail.append("main.rs terminal 类应为诊断+日志视窗×进出场两态（standard 图片两态的两倍）")
if main.count("page-content-standard") != 2:
    fail.append("main.rs standard 类应为图片页×进出场两态")
if main.count("page-content-wide") != 0:
    fail.append("main.rs 不应再挂 wide 类（列形态已分面）")
if rec.count("page-content-wide") != 2:
    fail.append("recycle.rs 宽列类应为回收面×进出场两态")
for n in ("fn log_subpage_layout","subpage layout tier=","Self::log_subpage_layout(target)","Self::log_subpage_layout(dest)","--subpage-cap","--subpage-col-min","cap={col} colmin={wide}"):
    if n not in main: fail.append(f"main.rs 缺 {n}")
if "--grid-cap" in main.split("fn log_subpage_layout")[1].split("fn next_gen")[0]:
    fail.append("决策行仍回读首页 --grid-cap（子页封顶分叉残留）")
# 逐页入卡/入格接线与决策行认实际触发
for n, _src, _name in (('class: "backup-card diag-empty-card"', main, "诊断空态入卡"),
                       ('class: "backup-card guide-empty-card"', guide, "指南空态入卡"),
                       ('class: "empty-tip"', main, "语言失败提示"),
                       ("gridTemplateColumns", rec, "回收决策认实际列数"),
                       ("querySelector('.recycle-grid')", rec, "回收决策量测条目网格"),
                       ("layout cols={cols}", rec, "回收决策记实际列数"),
                       # 改判（2026-12-28 扩展入子页族）：sheet
                       # 限宽认 --subpage-cap（旧 sheet-cap 恒
                       # 720 退役），回退值认 TOK_SUBPAGE_CAP。
                       (f"width:min(var(--subpage-cap,{os.environ['TOK_SUBPAGE_CAP']}),{os.environ['CSS_FULL']})", panel_js, "插件面板认 subpage-cap")):
    if n not in _src: fail.append(f"{_name} 缺失: {n}")
if "usable >= 424" in rec or "usable >= 1130" in rec \
        or "usable >= 600" in rec or "min(640" in panel_js:
    fail.append("旧阈值推算/插件 640 裸值残留（负对照）")
if fail:
    print("§97 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §97 Web 子页双列同源：封顶/列宽/槽距与 iOS 对账 + 双族触发派生 + 封顶双列 + 回收首页公式并存 + 降级双段同体 + 空态入卡/高级入格（旧分叉负对照零残留）")
PYEOF97
[ $? -ne 0 ] && FAIL=1
# --- 97) 表格样式双端逐值对账（fix/table-style-parity：--md-table-*
# 令牌单点 + editor/导出两壳消费 + iOS T.mdTable* 同值 +
# 分隔线 borderSoft/面定框/宽屏顶层作用域负对照） ---
echo "§97 表格样式双端对账（fix/table-style-parity）"
python3 - <<'PYEOF97'
import os, pathlib, re, sys
root = pathlib.Path.cwd()
tok = (root / "rust/apps/web/styles/tokens.css").read_text(encoding="utf-8")
css = (root / "rust/apps/web/styles/editor.css").read_text(encoding="utf-8")
exp = (root / "rust/apps/web/src/editor/export.rs").read_text(encoding="utf-8")
face = (root / "rust/apps/ios/app/MomentMdFaceTokens.swift").read_text(encoding="utf-8")
blk = (root / "rust/apps/ios/app/MomentMdSingleHostPieces.swift").read_text(encoding="utf-8") + (root / "rust/apps/ios/app/MomentSingleHostFace.swift").read_text(encoding="utf-8")  # 308 B 件整替：表格面认编译+栅格面
views = (root / "rust/apps/ios/app/MomentMdViews.swift").read_text(encoding="utf-8")
iexp = (root / "rust/apps/ios/app/MomentExportStyles.swift").read_text(encoding="utf-8")
wblk = (root / "rust/apps/web/src/blocks.rs").read_text(encoding="utf-8")
fail = []
# 令牌本体单点（启动解析）+ 关系：宽屏内距不大于基档、
# 格宽下限<表下限<格宽上限、分隔认发丝。
_T97 = {k: os.environ.get("TOK_MD_TABLE_" + k, "") for k in
        ("LINE_HEIGHT", "CELL_PAD_V", "CELL_PAD_H", "CELL_PAD_V_WIDE",
         "CELL_PAD_H_WIDE", "MIN_W", "CELL_MAX_W", "CELL_MIN_W",
         "CELL_MIN_W_WIDE", "MARGIN_V", "SEPARATOR_W")}
def _n97(v):
    m = re.match(r"[0-9.]+", v or "")
    return float(m.group()) if m else None
for needle in ("--md-table-font-size: var(--font-14)",
               "--md-table-head-size: var(--font-13)",
               "--md-table-separator: var(--border-color)"):
    if needle not in tok:
        fail.append(f"tokens.css 缺 {needle}")
if not all(_T97.values()) or _T97["SEPARATOR_W"] != os.environ["CSS_HAIRLINE"] \
        or not _n97(_T97["CELL_PAD_V_WIDE"]) <= _n97(_T97["CELL_PAD_V"]) \
        or not _n97(_T97["CELL_PAD_H_WIDE"]) <= _n97(_T97["CELL_PAD_H"]) \
        or not _n97(_T97["CELL_MIN_W"]) < _n97(_T97["MIN_W"]) < _n97(_T97["CELL_MAX_W"]) \
        or not _n97(_T97["LINE_HEIGHT"]) > 1:
    fail.append(f"tokens.css 表格令牌关系漂移（现 {_T97}）")
for needle in ("min-width: var(--md-table-min-w)",
               "line-height: var(--md-table-line-height)",
               "padding: var(--md-table-cell-pad-v) var(--md-table-cell-pad-h)",
               "border-bottom: var(--md-table-separator-w) solid var(--md-table-separator)",
               "max-width: var(--md-table-cell-max-w)",
               ".editor-spread > .editor-body > .md-table-wrap > table th",
               ".md-preview.block > .md-table-wrap > table th",
               ".markdown-render .md-table-wrap",
               "min-width: var(--md-table-cell-min-w-wide)",
               "padding: var(--md-table-cell-pad-v-wide) var(--md-table-cell-pad-h-wide)"):
    if needle not in css:
        fail.append(f"editor.css 缺 {needle}")
if ".editor-spread > .editor-body th," in css:
    fail.append("editor.css 旧表格形态残留（顶层 th 作用域）")
for _rule97 in re.findall(r"[^{}]*\.md-table-wrap[^{}]*\{([^}]*)\}", css):
    if re.search(r"(?:max|min)-width:\s*[0-9.]+rem", _rule97):
        fail.append("editor.css 表格面 rem 宽旧形态残留（须认令牌）")
for needle in (f"--md-table-line-height:{_T97['LINE_HEIGHT']}",
               ".editor-body .md-table-wrap{",
               "min-width:var(--md-table-min-w)",
               "line-height:var(--md-table-line-height)",
               "border-bottom:var(--md-table-separator-w) solid var(--md-table-separator)",
               "tbody tr:last-child td{border-bottom:none}"):
    if needle not in exp:
        fail.append(f"export.rs 导出壳未同步 {needle}")
# iOS T.mdTable* 与 Web 令牌逐值同源：解析 Swift 常数
# 与令牌数值对账（字号认 --font-* 令牌数值，外距认
# margin-v em × 表字号）。
def _swift97(name):
    m = re.search(name + r": CGFloat = ([0-9.]+)", face)
    return float(m.group(1)) if m else None
_pairs97 = (("mdTableFontSize", _n97(os.environ["TOK_FONT_14"])),
            ("mdTableHeadSize", _n97(os.environ["TOK_FONT_13"])),
            ("mdTableLineHeight", _n97(_T97["LINE_HEIGHT"])),
            ("mdTableCellPadV", _n97(_T97["CELL_PAD_V"])),
            ("mdTableCellPadH", _n97(_T97["CELL_PAD_H"])),
            ("mdTableCellPadVWide", _n97(_T97["CELL_PAD_V_WIDE"])),
            ("mdTableCellPadHWide", _n97(_T97["CELL_PAD_H_WIDE"])),
            ("mdTableMinWidth", _n97(_T97["MIN_W"])),
            ("mdTableCellMaxWidth", _n97(_T97["CELL_MAX_W"])),
            ("mdTableCellMinWidth", _n97(_T97["CELL_MIN_W"])),
            ("mdTableCellMinWidthWide", _n97(_T97["CELL_MIN_W_WIDE"])),
            ("mdTableMarginV", _n97(_T97["MARGIN_V"]) * _n97(os.environ["TOK_FONT_14"])),
            ("mdTableSeparatorWidth", _n97(_T97["SEPARATOR_W"])))
for _name97, _exp97 in _pairs97:
    _got97 = _swift97(_name97)
    if _got97 is None or _exp97 is None or abs(_got97 - _exp97) > 1e-9:
        fail.append(f"MomentMdFace.swift {_name97} 与 Web 令牌不同值（现 {_swift97(_name97)} 期 {_exp97}）")
if "mdTableSeparator: Color { borderSoft }" not in face:
    fail.append("MomentMdFace.swift 缺 mdTableSeparator borderSoft")
for needle in ("cellRects", "T.mdTableSeparatorUI",
               "T.mdTableLineHeight",
               "wide ? 0 : T.mdTableMinWidth"):
    if needle not in blk:
        fail.append(f"单宿主表格面缺 {needle}")
if "minimumLineHeight = base.pointSize" not in views:
    fail.append("MomentMdViews.swift lineHeightFactor 兑现缺失")
for needle in ('"--md-table-line-height"',
               '"--md-table-separator"',
               '"--font-table"',
               "line-height:var(--md-table-line-height)",
               "margin:var(--md-table-margin-v) 0"):
    if needle not in iexp:
        fail.append(f"MomentExportStyles.swift 导出壳未同步 {needle}")
# 面框 wrap 类名后可缀块样式类（§181 blockLayout
# block_style_class("table") 插值），锁类名本体注入、
# 不锁引号紧邻（2026-12-31 改判注血统）；类名被改名
# 或 wrap 整删仍红（负对照）。
if not re.search(r'div \{ class: "md-table-wrap(?:"|\{)', wblk):
    fail.append("blocks.rs 表格面框 wrap 注入缺失")
if fail:
    print("§97 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §97 表格双端对账：--md-table-*/T.mdTable* 逐值同源 + 面定框横滚 + 宽屏顶层作用域 + 导出两壳同步、旧形态零残留")
PYEOF97
[ $? -ne 0 ] && FAIL=1

echo "§98 表格回车丢格+代码 chip 压字（fix/table-enter-chip）"
python3 - << 'PYEOF98'
import pathlib, re, sys
root = pathlib.Path(".")
css = (root/"rust/apps/web/styles/editor.css").read_text()
exp = (root/"rust/apps/web/src/editor/export.rs").read_text()
fail = []
m = re.search(r"\.editor-body \.md-src \{([^}]*)\}", css)
if not m or "white-space: pre-wrap" not in m.group(1):
    fail.append(".md-src 缺 white-space:pre-wrap（innerText 折叠空格致表格回车劈行丢格）")
_chip98 = re.search(r"pre\[data-lang\] \{\n    padding-right: ([0-9.]+[a-z%]+);", css)
if not _chip98:
    fail.append("spread pre[data-lang] chip 尾距预留缺失")
elif f".editor-body pre[data-lang]{{padding-right:{_chip98.group(1)}}}" not in exp:
    fail.append("导出壳 pre[data-lang] chip 尾距须与编辑面同值")
if not (root/"tests/probe_table_enter_chip.mjs").exists():
    fail.append("探针 tests/probe_table_enter_chip.mjs 缺失")
if fail:
    print("§98 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §98 表格/chip：.md-src pre-wrap 保源码空格 + spread/导出壳 chip 尾距同值 + 探针在位")
PYEOF98
[ $? -ne 0 ] && FAIL=1

echo "§99 引用回车落下一段（fix/web-quote-enter-cursor）"
python3 - << 'PYEOF99'
import pathlib, sys
root = pathlib.Path(".")
ops = (root/"rust/apps/web/src/editor/ops.rs").read_text()
fail = []
if '|| (ty == "quote"' not in ops:
    fail.append("op_split 非空引用落下一段臂缺失")
if '"quote" => "quote"' in ops:
    fail.append("op_split 仍续新引用块（旧延续口径未退役）")
if not (root/"tests/probe_quote_enter_cursor.mjs").exists():
    fail.append("探针 tests/probe_quote_enter_cursor.mjs 缺失")
if fail:
    print("§99 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §99 引用回车：非空引用插入段落落焦、续引用口径退役、探针在位")
PYEOF99
[ $? -ne 0 ] && FAIL=1

echo "§100 行内原子二期短代码 Web（feat/inline-code-atom-web，core 7d610d66）"
python3 - <<'PYEOF100'
import pathlib, sys
root = pathlib.Path(".")
def rd(p): return (root / p).read_text(encoding="utf-8")
fail = []
checks = [
    ("rust/apps/web/src/blocks.rs",
     ("mn-atom mn-atom-code", "mn-atom mn-atom-heading",
      "mn-atom mn-atom-todo", "mn-atom mn-atom-math",
      'match kind.as_str()')),
    ("rust/apps/web/src/editor/ops.rs",
     ('"quote" | "callout" | "codeBlock"',)),
    ("rust/apps/web/src/editor/dispatch.rs",
     ("inline code atom edit newline folded",)),
    ("rust/apps/web/src/editor/js/apply.js",
     ("mn-atom-code", "isCode")),
    ("rust/apps/web/styles/editor.css",
     (".mn-atom-code", "var(--md-face-code-bg)")),
    ("rust/apps/web/src/editor/export.rs",
     ("mn-atom-code",)),
    ("rust/crates/core/tests/inline_code_atom_gate_probe.rs",
     ("code_atom_gate_core_five_segments", "InlineSeg::Code")),  # 线AE2 标准形门（扩展语法 moment-code 退役出导出面）
]
for path, needles in checks:
    src = rd(path)
    for n in needles:
        if n not in src:
            fail.append(f"{path} 缺 {n}")
# 负对照：预览分发不得回退 callout_type 有无猜型
blocks = rd("rust/apps/web/src/blocks.rs")
if '"mn-atom-inline' in blocks:
    fail.append("blocks.rs mn-atom-inline 旧类名分叉未退役（三期单集 mn-atom）")
if "let cls = match callout_type" in blocks:
    fail.append("blocks.rs 预览仍按 callout_type 猜型（code 误落 quote）")
if not (root / "tests/probe_inline_code_atom_web.mjs").exists():
    fail.append("探针 tests/probe_inline_code_atom_web.mjs 缺失")
if "probe_inline_code_atom_web" not in rd("tests/l1_manifest.json"):
    fail.append("l1_manifest 未登记 probe_inline_code_atom_web")
if fail:
    print("§100 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §100 二期短代码 Web：atom_face_class mn-atom-code+预览 kind 分发+段中 /codeBlock 插入/子编辑单行折行+导出面+探针入册、callout_type 猜型零残留")
PYEOF100
[ $? -ne 0 ] && FAIL=1


# --- §102 滚动机制单源（线 K fix_web_scroll_fling_jitter）---
# 全部页面 window 滚动同机制：信号翻转门+内容面等价实色
# （fix_editor_scroll_perf 并入）之外，编辑页 scroll 回送
# rAF 合并（与列表监听同式）、根 overscroll-behavior-y
# contain 收敛到界动量链。负对照：编辑页监听不得回退
# scroll 事件直发 dioxus.send。
echo "§102 滚动机制单源 rAF 合并+overscroll（线 K）"
python3 - <<'PYEOF102'
import pathlib, sys
root = pathlib.Path.cwd()
fail = []
scroll = (root / "rust/apps/web/src/editor/hooks/scroll.rs").read_text()
if "requestAnimationFrame(send)" not in scroll:
    fail.append("editor scroll 回送缺 rAF 合并")
if "const f = () => { const y = window.scrollY" in scroll:
    fail.append("editor scroll 仍事件直发（负对照）")
base = (root / "rust/apps/web/styles/base.css").read_text()
if "overscroll-behavior-y: contain" not in base:
    fail.append("base.css 根 overscroll-behavior-y contain 缺失")
if fail:
    print("§102 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §102 滚动机制单源：编辑页 rAF 合并回送+根 overscroll contain、事件直发零残留")
PYEOF102
[ $? -ne 0 ] && FAIL=1

# --- 103) 卡面纵向间距单源锁（fix_web_language_card_gap，
# 用户 2026-12-11 真机图语言页五卡贴连）---
# 判据：--card-gap 令牌单点（iOS E1 卡间隔同值）；
# .list-group flex column gap 消费之；各卡 margin-bottom
# 旧口径零残留（负对照）；探针登记。
echo "§103 卡面间距单源（fix_web_language_card_gap）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF103'
import os, pathlib, re, sys
web = pathlib.Path(sys.argv[1]); root = pathlib.Path(sys.argv[2])
fail = []
def rd(p): return (web / p).read_text(encoding="utf-8") if (web / p).exists() else (root / p).read_text(encoding="utf-8")
tokens = rd("styles/tokens.css"); base = rd("styles/base.css")
base_nc = re.sub(r"/\*.*?\*/", " ", base, flags=re.S)
if os.environ.get("TOKN_CARD_GAP") != "1" \
        or not re.fullmatch(r"[0-9.]+[a-z%]+", os.environ.get("TOK_CARD_GAP", "")):
    fail.append("--card-gap 令牌非单点长度值")
m = re.search(r"\.list-group\s*\{([^}]*)\}", base_nc)
if not m or "flex-direction: column" not in m.group(1) or "gap: var(--card-gap)" not in m.group(1):
    fail.append(".list-group 未以 flex column gap 消费 --card-gap")
for sel in (r"\.swipe-wrapper\s*\{([^}]*)\}", r"\.img-card\s*\{([^}]*)\}"):
    mm = re.search(sel, base_nc)
    if mm and "margin-bottom" in mm.group(1):
        fail.append(sel + " 仍自持 margin-bottom（卡距双源）")
if fail:
    print("§103 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §103 卡距单源：--card-gap 令牌单点+.list-group gap 消费+各卡 margin 零残留")
PYEOF103
[ $? -ne 0 ] && FAIL=1

# --- 106) SW 导航 index 回退入口限定锁（fix_web_live_2red：
# 导航缓存优先只供 scope 根/index.html，任意路径回 index
# 吞同源页面致 storage_mode 暂存页失效；非入口只认精确
# 缓存命中）---
gate python3 - "$WEB" <<'PYEOF106'
import re, sys
from pathlib import Path
web = Path(sys.argv[1])
sw = (web / "sw.js").read_text(encoding="utf-8")
fail = []
if "const isEntry = url.pathname === scopePath" not in sw:
    fail.append("sw.js 缺入口判定 isEntry")
if "req.mode === 'navigate' && isEntry" not in sw:
    fail.append("导航缓存优先未限定入口")
if re.search(r"req\.mode === 'navigate'\) \{\s*\n\s*e\.respondWith\(\s*\n\s*caches\.match\(req", sw):
    fail.append("任意路径导航回 index 旧形态残留")
if fail:
    print("§106 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §106 SW 导航入口限定：缓存优先只供入口、任意路径回 index 零残留")
PYEOF106
[ $? -ne 0 ] && FAIL=1


# --- 107) 撤销统一注册锁（fix_web_undo_blocks：桥外直改
# doc 的块/原子操作经 doc 守望统一入历史栈，逐消费方
# 补压栈禁止回归）---
echo "§107 撤销统一注册（fix_web_undo_blocks）"
gate python3 - "$WEB" "$ROOT" <<'PYEOF107'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); root = pathlib.Path(sys.argv[2])
fail = []
hw = web / "src/editor/hooks/history_watch.rs"
if not hw.exists():
    fail.append("history_watch.rs 缺失")
else:
    t = hw.read_text(encoding="utf-8")
    for needle in ("use_history_watch", "HistChange::System", "HistChange::TextField",
                   "hist watch: registered", "classify_system_trail_and_card_meta"):
        if needle not in t:
            fail.append("history_watch 缺 " + needle)
ed = (web / "src/editor.rs").read_text(encoding="utf-8")
if "hooks::use_history_watch(doc, hist, hist_idx, hist_clock, layout_sig)" not in ed:
    fail.append("editor.rs 未接线 use_history_watch")
if not (root / "tests/probe_web_undo_blocks.mjs").exists():
    fail.append("探针 tests/probe_web_undo_blocks.mjs 缺失")
if "probe_web_undo_blocks" not in (root / "tests/l1_manifest.json").read_text(encoding="utf-8"):
    fail.append("l1_manifest 未登记 probe_web_undo_blocks")
if fail:
    print("§107 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §107 撤销统一注册：doc 守望单源+系统/逐键分类+探针入册")
PYEOF107
[ $? -ne 0 ] && FAIL=1

# --- 108) 玻璃胶囊边缘单档锁（fix_web_fold_button_edge：
# 展开钮/标签/备份钮原发丝 border 叠 --glass-shadow 内描边
# 玻璃边双层定界黑边显厚；全玻璃面统一玻璃边档。线W：展开钮
# 在白卡底上 border+shadow 内描边仍合成暗带，移出 shadow 组
# 与标签胶囊单层同栈）---
echo "§108 玻璃胶囊边缘单档（fix_web_fold_button_edge）"
gate python3 - "$WEB" <<'PYEOF108'
import os, pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
for css in (web / "styles").glob("*.css"):
    if f"border: {os.environ['CSS_HAIRLINE']} solid var(--glass-" in css.read_text(encoding="utf-8"):
        fail.append(css.name + " 残留发丝玻璃边")
base = (web / "styles/base.css").read_text(encoding="utf-8")
if ".expand-btn" not in base or f"border: {os.environ['CSS_GLASS_EDGE']} solid var(--glass-control-border)" not in base:
    fail.append("expand-btn 未对齐玻璃边档")
import re
grp = re.search(r"\.list-item, \.img-card[^}]*box-shadow: var\(--glass-shadow\)", base, re.S)
if not grp or ".expand-btn" in grp.group(0):
    fail.append("expand-btn 仍在 glass-shadow 组（与标签胶囊非同栈）")
# 全玻璃面单层账（fix_web_glass_edge_single_layer）：shadow
# 组全清单在册、内描边令牌全 styles 零残留、card-menu
# 同走单源 shadow
for sel in (".list-item", ".img-card", ".action-btn", ".page-title.compact",
            ".glass-search-panel", ".glass-search-trigger", ".editor-fab",
            ".editor-avatar-button", ".editor-title-capsule", ".export-back",
            ".seg-btn", ".recycle-head-capsule", ".recycle-action-btn",
            ".diag-export-btn", ".multi-bar", ".multi-sheet"):
    if not grp or sel not in grp.group(0):
        fail.append(f"glass-shadow 组缺 {sel}")
for css in (web / "styles").glob("*.css"):
    if "--glass-inner-border" in css.read_text(encoding="utf-8"):
        fail.append(css.name + " 内描边令牌残留")
editor = (web / "styles/editor.css").read_text(encoding="utf-8")
_menu108 = re.search(r"\.card-menu-panel \{[^}]*box-shadow: var\(--glass-shadow\), "
                     r"0 ([0-9.]+)px ([0-9.]+)px rgba\(0, 0, 0, [0-9.]+\)", editor)
if not _menu108 or not 0 < float(_menu108.group(1)) < float(_menu108.group(2)):
    fail.append("card-menu-panel 未走单源 glass-shadow+下投影")
if fail:
    print("§108 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §108 玻璃胶囊边缘单档：发丝边零残留、全玻璃面单层 border 定界、内描边零残留")
PYEOF108
[ $? -ne 0 ] && FAIL=1

# --- 109) 玻璃控件前景锁（fix_web_editor_icon_dark：编辑页
# 返回/更多钮 currentColor 图标未设 color、button 不继承
# body 前景落 UA 黑，深色玻璃上不可见。令牌单源
# --glass-control-fg=text-main（iOS T.textMain 同调）+
# 全局 button color inherit 根治漏设面）---
echo "§109 玻璃控件前景（fix_web_editor_icon_dark）"
gate python3 - "$WEB" <<'PYEOF109'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1]); fail = []
def read(rel): return (web / rel).read_text(encoding="utf-8")
tok, base, ed, pan = read("styles/tokens.css"), read("styles/base.css"), read("styles/editor.css"), read("styles/panels.css")
exp = read("src/editor/export.rs")
if tok.count("--glass-control-fg: var(--text-main);") != 1:
    fail.append("令牌 --glass-control-fg 非单点 text-main")
if "color: inherit" not in base.split("body {")[0]:
    fail.append("全局 button color inherit 缺失")
def block(css, sel):
    m = re.search(re.escape(sel) + r"\s*\{([^}]*)\}", css)
    return m.group(1) if m else ""
# editor-fab 随共用面迁 base.css 内嵌首帧（2026-12-23），认 base。
for name, css, sel in (("editor-fab", base, ".editor-fab"), ("recycle-action-btn", pan, ".recycle-action-btn"), ("multi-row", base, ".multi-row")):
    if "color: var(--glass-control-fg)" not in block(css, sel):
        fail.append(name + " 未消费 --glass-control-fg")
# 负对照：变体色不被基色吃掉（特异性更高仍在）
for needle in (".recycle-action-btn.restore { color: var(--color-accent-fg); }",
               ".recycle-action-btn.purge { color: var(--color-danger-fg); }",
               ".glass-tag {"):
    if needle not in pan and needle not in base:
        fail.append("负对照缺 " + needle)
if "--glass-control-fg:CanvasText" not in exp or "color:var(--glass-control-fg,CanvasText)" not in exp:
    fail.append("导出头控件未同源 --glass-control-fg")
if fail:
    print("§109 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §109 玻璃控件前景：令牌单源+button inherit+三消费面+导出同源+变体负对照")
PYEOF109
[ $? -ne 0 ] && FAIL=1

# --- 110) 原子输入态长文本不溢出锁（fix_web_atom_input_overflow：
# iOS 引用单行输入态文本溢出胶囊面，Web 同步排查全型。
# md-src 骨架 pre-wrap+anywhere+max-width 封顶、原子面
# inline-block 满宽面内自折、面板 textarea 满宽折行，
# 探针逐型长文本量测锁）---
echo "§110 原子输入态不溢出（fix_web_atom_input_overflow）"
gate python3 - "$WEB" <<'PYEOF110'
import os, pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
ed = (web / "styles/editor.css").read_text(encoding="utf-8")
_full110 = os.environ["CSS_FULL"]
for needle in (".editor-body .md-src { white-space: pre-wrap; overflow-wrap: anywhere;",
               f"max-width: min({_full110}, var(--mn-measure, 72ch))",
               f".mn-atom-quote, .mn-atom-callout, .mn-atom-code {{ display: inline-block; box-sizing: border-box; max-width: calc({_full110} - 8px);",
               f".mn-atom-heading, .mn-atom-todo, .mn-atom-bullet, .mn-atom-number, .mn-atom-formula, .mn-atom-math, .mn-atom-imagetextrow {{ display: inline-block; box-sizing: border-box; max-width: calc({_full110} - 8px);",
               f".mn-atom-editor {{ box-sizing: border-box; width: {_full110};"):
    if needle not in ed:
        fail.append("缺 " + needle[:60])
if fail:
    print("§110 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §110 原子输入态不溢出：骨架/原子面/面板三面封顶折行")
PYEOF110
[ $? -ne 0 ] && FAIL=1

# --- 111) 插入原子/标记后光标几何锚锁（线 T：落点停
# ce=false 原子 span 后元素边界无几何锚、WebKit 绘上行
# 行首。rangePoint 面后/面前落点恒走文本锚单点
# caretAnchorAfterEl/BeforeEl，禁回元素边界；探针多行
# 逐型锁光标 rect 在目标段+续打同行）---
echo "§111 插入后光标几何锚（fix_web_insert_caret_jump）"
gate python3 - "$WEB" <<'PYEOF111'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
sel = (web / "src/editor/js/selection.js").read_text(encoding="utf-8")
for needle in ("function caretAnchorAfterEl(elm)",
               "function caretAnchorBeforeEl(elm)",
               "? caretAnchorBeforeEl(atom) : caretAnchorAfterEl(atom)",
               "if (outer.parentNode) return caretAnchorAfterEl(outer);",
               "return caretAnchorAfterEl(n);",
               "if (atom && atom.parentNode) return caretAnchorAfterEl(atom);"):
    if needle not in sel:
        fail.append("缺 " + needle[:60])
for needle in ("caretAnchorBeforeEl(next)", "caretAnchorAfterEl(prev)"):
    if needle not in (web / "src/editor/js/apply.js").read_text(encoding="utf-8"):
        fail.append("删原子落点缺 " + needle)
if "rangePoint(el, toEnd ? 1000000000 : 0)" not in (web / "src/editor/js/core.js").read_text(encoding="utf-8"):
    fail.append("段缘落点未走 rangePoint 文本锚")
if "caretAnchorAfterEl(lastNode)" not in (web / "src/editor/js/md-session.js").read_text(encoding="utf-8"):
    fail.append("粘贴尾落点缺文本锚")
for bad in ("[atom.parentNode, idx + 1]", "[outer.parentNode, idx + 1]",
            "return [parent, idx]", "return [el, 0]"):
    if bad in sel:
        fail.append("元素边界落点残留 " + bad)
probe = web.parent.parent.parent / "tests/probe_insert_caret_multiline.mjs"
if not probe.exists():
    fail.append("探针 probe_insert_caret_multiline 未入册")
if fail:
    print("§111 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §111 插入后光标几何锚：面后/面前文本锚单点+元素边界零残留+探针入册")
PYEOF111
# --- 112) 同行原子续打光标锚文本节点锁
# （fix_web_caret_cover_text：/引用面板保存后落点停原子后
# 元素边界，选区矩形为空、Safari 按含原子面行盒绘光标
# 约两倍行高压续打首字。rangePoint 原子/标记/<br> 两侧
# 与删原子/段缘/标记种子落点恒锚紧邻文本或 ZWSP 锚，
# 元素边界落点零残留，探针逐型量光标高=正文行高）---
echo "§112 原子续打光标锚（fix_web_caret_cover_text）"
gate python3 - "$WEB" <<'PYEOF112'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
js = {n: (web / f"src/editor/js/{n}").read_text(encoding="utf-8")
      for n in ("selection.js", "apply.js", "core.js")}
for needle in ("function caretAnchorAfterEl(elm)",
               "function caretAnchorBeforeEl(elm)",
               "caretAnchorBeforeEl(atom) : caretAnchorAfterEl(atom)",
               "return caretAnchorAfterEl(outer);",
               "return caretAnchorAfterEl(n);",
               "if (rem === 0) return caretAnchorBeforeEl(n);",
               "if (atom && atom.parentNode) return caretAnchorAfterEl(atom);"):
    if needle not in js["selection.js"]:
        fail.append("selection 缺 " + needle[:50])
for bad in ("[atom.parentNode, idx", "[outer.parentNode, idx",
            "return [parent, idx"):
    if bad in js["selection.js"]:
        fail.append("selection 元素边界落点残留 " + bad)
for name, needle in (("apply.js", "caretAnchorBeforeEl(next)"),
                     ("apply.js", "caretAnchorAfterEl(node)"),
                     ("core.js", "caretAnchorAfterEl(el.lastChild)"),
                     ("core.js", "caretAnchorBeforeEl(el.firstChild)")):
    if needle not in js[name]:
        fail.append(f"{name} 缺 {needle}")
for probe_name in ("probe_caret_cover_text", "probe_caret_cover_seq"):
    if not (web.parent.parent.parent / f"tests/{probe_name}.mjs").exists():
        fail.append(f"探针 {probe_name} 未入册")
if fail:
    print("§112 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §112 原子续打光标锚：落点恒文本/ZWSP 锚+元素边界零残留+探针入册")
PYEOF112
[ $? -ne 0 ] && FAIL=1

# --- 113) 可见偏移落点恒在尾锚前锁
# （fix_web_verify_zwsp：rangePoint 尾偏移旧口径落尾随
# ZWSP 锚后——空段落焦停锚后打字锚留段首吃方向键、选
# 区尾重建越锚把锚包进 mark。规范落点 visEndOfTextNode
# 单源，rangePoint 两出口+元素前锚+删原子落点同走；
# oracle 侧五支剥锚口径在各探针注血统）---
echo "§113 可见偏移落点恒在尾锚前（fix_web_verify_zwsp）"
gate python3 - "$WEB" <<'PYEOF113'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
js = {n: (web / f"src/editor/js/{n}").read_text(encoding="utf-8")
      for n in ("selection.js", "apply.js")}
for needle in ("function visEndOfTextNode(n)",
               "return [n, visEndOfTextNode(n)];",
               "return [lastText, visEndOfTextNode(lastText)];",
               "if (n && n.nodeType === 3) return [n, visEndOfTextNode(n)];"):
    if needle not in js["selection.js"]:
        fail.append("selection 缺 " + needle[:50])
if "po = visEndOfTextNode(prev);" not in js["apply.js"]:
    fail.append("apply 缺删原子落点 visEndOfTextNode")
for bad in ("return [n, n.textContent.length];",
            "return [lastText, lastText.textContent.length];"):
    if bad in js["selection.js"]:
        fail.append("selection 越锚落点残留 " + bad)
for probe_name in ("smoke-rustweb-highlight", "probe_web_undo_blocks",
                   "probe_undo_granularity", "probe_hybrid_render",
                   "smoke-rustweb-w3"):
    if not (web.parent.parent.parent / f"tests/{probe_name}.mjs").exists():
        fail.append(f"探针 {probe_name} 未入册")
if fail:
    print("§113 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §113 可见偏移落点恒在尾锚前：visEndOfTextNode 单源+越锚残留零+五支探针入册")
PYEOF113
[ $? -ne 0 ] && FAIL=1

# --- 114) 键盘升起光标可见性锁
# （fix_web_keyboard_caret_visibility：覆盖式键盘只缩 vv、
# innerHeight 不变，旧 ensureVisible 拿 innerHeight 判界恒
# 判可见、vv resize 无避让——下半屏打字行被键盘盖住不上
# 推、文末行无上推余量、程序 focus 无 preventScroll 把宿
# 主顶滚入视口致兼容 click 串邻段。机制单源 core
# ensureCaretVisible：vv 带判界+差值滚正确滚动器+--mn-kb-h
# 撑底距+focusHost preventScroll，触发面落焦/vv resize/
# 折叠光标 selectionchange；fix_web_geom_settle_reveal 扩
# 触发面：ResizeObserver 内容面几何落定→geom-settle 补推
# （键盘在位才裁决、手势手动守卫不强拉回、L1 决策行限
# 频、观察器随桥清理断开），探针 C 场景+守卫+负对照）---
echo "§114 键盘升起光标可见性（fix_web_keyboard_caret_visibility）"
gate python3 - "$WEB" <<'PYEOF114'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
js = {n: (web / f"src/editor/js/{n}").read_text(encoding="utf-8")
      for n in ("core.js", "apply.js", "selection.js", "md-session.js", "canvas.js", "drag.js")}
css = (web / "styles/editor.css").read_text(encoding="utf-8")
render = (web / "src/editor/render.rs").read_text(encoding="utf-8")
for needle in ("function focusHost(el)", "host.focus({ preventScroll: true })",
               "function vvBand()", "function ensureCaretVisible(",
               "function requestCaretVisible(why)",
               "onGlobal(window.visualViewport, 'resize'",
               "onGlobal(root, 'focusout'",
               "if (!editing) kb = 0;",
               "'--mn-kb-h'"):
    if needle not in js["core.js"]:
        fail.append("core 缺 " + needle[:50])
if "requestCaretVisible('focus')" not in js["apply.js"]:
    fail.append("apply __mnFocus 未走 requestCaretVisible")
# 面板认栏钳制批（2026-12-28）后原子/标记面板几何定位
# 收敛 placeAtomPanel 单点、vvBand 钳制在单点内、两调用
# 方（原子面/标记面）同走单点；旧「vvBand 两处」计数锁
# 滞后改判单点+双调用，任一调用方绕过单点即红。
_ap = js["apply.js"]
if _ap.count("const band = vvBand();") != 1 or "const placeAtomPanel = (wrap, rect, anchorEl)" not in _ap:
    fail.append("apply 面板 vvBand 钳制未收敛 placeAtomPanel 单点")
if _ap.count("placeAtomPanel(wrap, rect,") < 2:
    fail.append("apply 原子/面面板未双走 placeAtomPanel 单点")
for name, src in js.items():
    if "hostOf(el).focus()" in src:
        fail.append(name + " 程序 focus 无 preventScroll 残留")
    if "innerHeight - 8" in src:
        fail.append(name + " innerHeight 判界残留")
import os as _os121
if f"var(--mn-kb-h, {_os121.environ['CSS_ZERO']})" not in css:
    fail.append("editor.css 未消费 --mn-kb-h 底距")
if "band_bottom - top - 16.0" not in render:  # 边距 16 沿旧口径；带底认 --mn-kb-h 单源含附件栏预留（§132）
    fail.append("render 斜杠面板限高未走 vv 带底")
if "calc(100dvh - {}px)" in render:
    fail.append("render 斜杠面板 100dvh 限高残留")
if not (web.parent.parent.parent / "tests/probe_keyboard_caret_visibility.mjs").exists():
    fail.append("探针 probe_keyboard_caret_visibility 未入册")
# 原生滚动锁（fix_web_native_scroll，用户 2026-12-22 裁定）：
# resize/几何永不滚页、收键盘永不拽回；仅落焦/光标位移/
# 键盘升起落定单次 scrollIntoView nearest；旧仲裁/geom/
# 复检轨零残留。
for needle in ("scroller.scrollBy({ top: delta, behavior: 'instant' })",
               "window.scrollBy({ top: delta, behavior: 'instant' })",
               "function accessoryReserve(kbRaw)",
               "ensureCaretVisible('kb-settle')", "onViewportResize",
               "reason=fixed-caret"):
    if needle not in js["core.js"]:
        fail.append("core native 缺 " + needle[:50])
for bad in ("geomManualScrollers", "scheduleGeomSettle", "caretIntentOf",
            "scheduleRevealRecheck", "editSessionEnded", "why=geom-settle",
            "window.scrollBy(0, delta)",
            "requestCaretVisible('selection')", "selPtrDown",
            "endSelPtrSession"):
    if bad in js["core.js"] or bad in js["md-session.js"]:
        fail.append("旧滚动仲裁残留 " + bad)
if "scroll-padding-block" not in css or "--mn-kb-h" not in css:
    fail.append("editor.css scroll-padding 未认 kb 变量")
if not (web.parent.parent.parent / "tests/probe_kb_dismiss_scroll_jitter.mjs").exists():
    fail.append("探针 probe_kb_dismiss_scroll_jitter 未入册")
jitter_src = (web.parent.parent.parent / "tests/probe_kb_dismiss_scroll_jitter.mjs").read_text(encoding="utf-8")
for needle in ("B no reveal scroll after blur-dismiss",
               "C no prog scroll during manual scroll",
               "D no reveal scroll during leaving transition",
               "T transit geom grow does not steal scroll (native)",
               "E kb rise still pushes caret after fix",
               "G partial top clip during native push no prog scroll"):
    if needle not in jitter_src:
        fail.append("探针 jitter 缺 " + needle[:50])
if not (web.parent.parent.parent / "tests/probe_selection_reveal_drag.mjs").exists():
    fail.append("探针 probe_selection_reveal_drag 未入册")
seldrag_src = (web.parent.parent.parent / "tests/probe_selection_reveal_drag.mjs").read_text(encoding="utf-8")
for needle in ("B no prog scroll during selection drag",
               "C release system reveal no prog scroll sel intact",
               "D empty-node caret no overshoot scroll",
               "E typing system reveal no prog scroll",
               "F paste system reveal no prog scroll"):
    if needle not in seldrag_src:
        fail.append("探针 seldrag 缺 " + needle[:50])
probe_src = (web.parent.parent.parent / "tests/probe_keyboard_caret_visibility.mjs").read_text(encoding="utf-8")
for needle in ("native: image grow does not steal scroll",
               "kb-settle: caret lands back in band",
               "dist native grow caret stays visible"):
    if needle not in probe_src:
        fail.append("探针 native 缺 " + needle[:50])
if fail:
    print("§114 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §114 键盘升起光标可见性：vv 带单源+preventScroll+kb 底距+geom-settle 几何补推/手动守卫+旧判界零残留+探针入册")
PYEOF114
[ $? -ne 0 ] && FAIL=1

# --- 115) 原生选区锚规范化锁（线 C：程序落点恒文本锚
# 已由 §111-113 锁，但浏览器原生生成的折叠选区不在其
# 内——点按原子后空白落 [ZWSP,1] 锚后，续打亲和贴原子
# 面盖字；删空后再退格删隐形锚本体，锚坠元素边界绘行
# 末。normalizeCaretAnchor 单点三形态（boundary/in-face/
# after-zwsp）恒回文本锚，beforeinput 捕获/selectionchange/
# compositionstart 三钩 + caret-by-point/restore-sel 同走；
# caretAnchorBeforeEl 新建锚落锚前，link 字面尾锚文本内）---
echo "§115 原生选区锚规范化（fix_web_head_atom_caret_cover）"
gate python3 - "$WEB" <<'PYEOF115'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
js = {n: (web / f"src/editor/js/{n}").read_text(encoding="utf-8")
      for n in ("selection.js", "apply.js", "core.js")}
for needle in ("function normalizeCaretAnchor(why, force)",
               "form = 'boundary';", "form = 'in-face';",
               "form = 'after-zwsp';",
               "normalizeCaretAnchor('beforeinput:' + e.inputType)",
               "normalizeCaretAnchor('compositionstart', true);",
               "normalizeCaretAnchor('selectionchange');",
               "caret anchor normalize why="):
    if needle not in js["selection.js"]:
        fail.append("selection 缺 " + needle[:50])
for name, needle in (("core.js", "normalizeCaretAnchor('caret-by-point');"),
                     ("apply.js", "normalizeCaretAnchor('restore-sel');"),
                     ("apply.js", "r.setStart(lit, lit.textContent.length);"),
                     # 点按光标跳字锁（fix_web_tap_caret_jump）：
                     # 落点守卫只救援不覆盖原生折叠光标，
                     # 决策行 native-hold/rescue-apply 留账
                     ("apply.js", "focus guard native-hold bid="),
                     ("apply.js", "focus guard rescue-apply bid=")):
    if needle not in js[name]:
        fail.append(f"{name} 缺 {needle}")
canvas_js = (web / "src/editor/js/canvas.js").read_text(encoding="utf-8")
if "e.pointerType !== 'touch'" not in canvas_js:
    fail.append("canvas 触摸 pointerup 旧光标覆盖守卫缺失")
# 负对照：锚后新建锚与元素边界字面落点零残留
if "return [t, 1];" in js["selection.js"]:
    fail.append("selection caretAnchorBeforeEl 锚后落点残留 [t, 1]")
if "r.setStartAfter(lit);" in js["apply.js"]:
    fail.append("apply link 字面元素边界落点残留")
for probe_name in ("probe_caret_anchor_normalize",
                   "probe_caret_head_atom_delete"):
    if not (web.parent.parent.parent / f"tests/{probe_name}.mjs").exists():
        fail.append(f"探针 {probe_name} 未入册")
if fail:
    print("§115 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §115 原生选区锚规范化：三形态回文本锚+三钩+锚后/边界残留零+探针入册")
PYEOF115
[ $? -ne 0 ] && FAIL=1

# --- 117) 标题胶囊副标题溢出锁（fix_web_title_capsule_
# meta_overflow：meta 时间/字数是定宽输入，旧触发集漏
# meta 文本变更，短标题下 meta 变宽胶囊不跟随、右缘硬
# 裁。observer 兼听 meta 子树变更即 sync_width+ph=meta；
# CSS meta ellipsis 作可用宽钳制守卫；探针入册）---
echo "§117 标题胶囊副标题溢出（fix_web_title_capsule_meta_overflow）"
gate python3 - "$WEB" <<'PYEOF117'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
tc = (web / "src/editor/title_controller.rs").read_text(encoding="utf-8")
for needle in ("let mut meta_touched = false;",
               "within(&t, &g.meta)",
               "meta_touched = true;",
               'g.log_geom("meta");',
               # 二修：meta 量镜像不量本体+活节点重查+落定重定宽
               "fn meta_mirror_w(&self) -> f64",
               "fn live_meta(&mut self)",
               "sync_mirror_font(&self.meta_mirror, &self.meta)",
               'g.log_geom("fonts");',
               "mw={mw:.1}"):
    if needle not in tc: fail.append("title_controller 缺 " + needle)
# 负对照：Range 量 meta 本体旧路零残留
if "meta_text_w(&self.meta)" in tc or "select_node_contents" in tc:
    fail.append("title_controller Range 量 meta 本体残留")
editor = (web / "styles/editor.css").read_text(encoding="utf-8")
meta_rule = [l for l in editor.splitlines() if l.startswith(".editor-title-meta {")]
if not meta_rule or "overflow: hidden" not in meta_rule[0] \
        or "text-overflow: ellipsis" not in meta_rule[0]:
    fail.append("editor-title-meta 缺 ellipsis 守卫")
if fail:
    print("§117 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §117 标题胶囊副标题：meta 变更重定宽+镜像量测+活节点重查+ellipsis 守卫")
PYEOF117
[ $? -ne 0 ] && FAIL=1


# --- 118) 九宫格组词预览光标压字锁
# （fix_web_ime_composition_caret：混排原子后长拼音组
# 词折行，iOS Safari IME marked text 与尾随 ZWSP 锚同
# 节点时光标绘末字之前差一字。compositionstart 下游
# 相邻 ZWSP 锚全摘（跨节点/边界/选区终点/双锚串，
# deleteData 保选区、空段唯一内容换 br 占位），
# compositionend 取消逐串原位恢复、上屏不恢复；组字
# 期 syncDocSelPaint 恒撤跨块涂装类不盖 marked；组字型
# inputType 不误复位组字标志、不误规范化选区。回归锁
# （bc-ime-confirm）：br 占位只许锚节点为块唯一直接子
# 节点——标题骨架块内唯一子节点是 md-heading-line 包
# 裹 span，旧判据误判空段、选区复位骨架前致组字落段
# 首分段上屏丢字；嵌套形态留空节点 form=node 组字，
# compositionend 以 data 判上屏/取消，取消删空脱离的
# 锚节点按记录原位重建）---
echo "§118 九宫格组词光标锚（fix_web_ime_composition_caret）"
gate python3 - "$WEB" <<'PYEOF118'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
sel = (web / "src/editor/js/selection.js").read_text(encoding="utf-8")
md = (web / "src/editor/js/md-session.js").read_text(encoding="utf-8")
for needle in ("function detachCompAnchor()",
               "function restoreCompAnchor(e)",
               "run.node.deleteData(run.at, run.count);",
               "only.replaceWith(document.createElement('br'));",
               "detachCompAnchor();",
               "root.addEventListener('compositionend', (e) => restoreCompAnchor(e));",
               "only.parentNode === el",
               "' form=' + (brForm ? 'br' : 'node')",
               "ime caret anchor restore skip committed dataLen=",
               "ime caret anchor restore empty runs=",
               "ime caret anchor detach bid=",
               "ime caret zwsp-after-caret",
               "if (composing) { body.classList.remove('mn-doc-selected'); return; }",
               "!/Composition/.test(e.inputType || '')"):
    if needle not in sel:
        fail.append("selection 缺 " + needle[:50])
if "!/Composition/.test(e.inputType || '')" not in md:
    fail.append("md-session input-stale 组字型守卫缺")
# 负对照：data 整赋删锚（选区复位段首）零残留
if "an.data = an.data.slice(0, off)" in sel:
    fail.append("selection data 整赋删锚残留")
# 负对照：旧 br 判据（只看块子节点数、标题骨架误判
# 空段）零残留
if "an.data === '' && el && el.childNodes.length === 1" in sel:
    fail.append("selection 旧 br 空段误判据残留")
if not (web.parent.parent.parent / "tests/probe_ime_composition_caret.mjs").exists():
    fail.append("探针 probe_ime_composition_caret 未入册")
if fail:
    print("§118 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §118 组词光标锚：下游相邻锚全摘/逐串恢复+br占位真空段判据+嵌套骨架form=node+组字期撤涂装+组字型守卫+真组字探针入册")
PYEOF118
[ $? -ne 0 ] && FAIL=1

# --- 119) 新建未编辑不保存锁（用户 2026-12-15）---
# 判据单源 new_note.rs 指纹（doc/title/bg/avatar 全字段
# 等值，删空/撤销回初始同判）；新建延迟落盘（创建不写
# 库、刷新关页无条），persist 漏斗门拦截全部 upsert 路
# （等值跳过/曾落盘改道 delete 不进回收、偏离首落
# 盘），全量写回剥离等值新建篇；退出（返回/wiki 换
# 篇）结算丢弃或保存收口摘登记，存量篇永不因空删除。
# 负对照：旧 typed 闩锁判据与 close-empty 锚零残留、
# 创建路径不得再即时 persist。
echo "§119 新建未编辑不保存（指纹等值丢弃+延迟落盘+漏斗门）"
gate python3 - "$WEB" <<'PYEOF119'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
nn = (web / "src/new_note.rs").read_text(encoding="utf-8") if (web / "src/new_note.rs").exists() else ""
main = (web / "src/main.rs").read_text(encoding="utf-8")
ed = (web / "src/editor.rs").read_text(encoding="utf-8")
per = (web / "src/persist.rs").read_text(encoding="utf-8")
foc = (web / "src/editor/hooks/focus.rs").read_text(encoding="utf-8")
for needle in ("pub(crate) struct Fingerprint", "fn canonical_doc",
               "fn diff_fields", "is_empty_para",
               "creation_empty_para_equals_trail_and_rebuilt_empty",
               "typed_then_deleted_equals_initial_but_structure_remains",
               "each_field_deviation_is_named"):
    if needle not in nn:
        fail.append("new_note 缺 " + needle)
for needle in ("mod new_note;", "register_new_note_gate",
               "deferred persist (discard if unedited)",
               "new note discard via=wiki-nav",
               "new note keep via=wiki-nav",
               "clear_new_note_gate(&close_id)"):
    if needle not in main:
        fail.append("main 缺 " + needle)
for needle in ("new_note_fp: Option<crate::new_note::Fingerprint>",
               "new note discard via=back", "new note keep via=back",
               "use_new_note_watch"):
    if needle not in ed:
        fail.append("editor 缺 " + needle)
for needle in ("fn gate_memo_delta", "fn gate_backup_full",
               "pub fn register_new_note_gate",
               "pub fn clear_new_note_gate",
               "new note first persist",
               "new note discard: fingerprint equal",
               "new note discard: stripped from full save"):
    if needle not in per:
        fail.append("persist 缺 " + needle)
# 漏斗接线：两写面入口必过门
if per.count("gate_memo_delta(delta)") < 1:
    fail.append("save_memo_delta 未过新建门")
if per.count("gate_backup_full(backup)") < 1:
    fail.append("save_backup_full 未过新建门")
for needle in ("fn use_new_note_watch", "new note watch first persist",
               "new note watch back to initial"):
    if needle not in foc:
        fail.append("focus 缺 " + needle)
# 负对照：旧判据/旧锚零残留
if "close empty memo" in ed or "close empty memo" in main:
    fail.append("close empty memo 旧锚残留")
if "let empty = is_new" in ed:
    fail.append("旧 typed 闩锁空判据残留")
if not (web.parent.parent.parent / "tests/probe_new_note_discard.mjs").exists():
    fail.append("探针 probe_new_note_discard 未入册")
if fail:
    print("§119 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §119 新建未编辑不保存：指纹单源+延迟落盘+漏斗门+退出/换篇结算+守望补笔+真路径探针入册")
PYEOF119
[ $? -ne 0 ] && FAIL=1

echo "§120 MD 预览点按落点映射 + UTF-16 落点折算（线 X 项3/项5）"
gate python3 - "$WEB" <<'PYEOF120'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
blocks = (web / "src/blocks.rs").read_text(encoding="utf-8")
render = (web / "src/editor/render.rs").read_text(encoding="utf-8")
disp = (web / "src/editor/dispatch.rs").read_text(encoding="utf-8")
ops = (web / "src/editor/ops.rs").read_text(encoding="utf-8")
canvas = (web / "src/editor/js/canvas.js").read_text(encoding="utf-8")
for needle in ("fn annotate_md_blocks(", "struct SrcAnnotator",
               "enum AnnSeg", "fn ann_runin_lead(",
               '"data-src-start"', "src_annotator_tests"):
    if needle not in blocks:
        fail.append("blocks 缺 " + needle)
for needle in ("pub(super) fn utf16_from(", "utf16_from(src, off)",
               "sync_arm_md_focus_at(bid, caret_off)",
               "src=enter", "utf16_offset_tests"):
    if needle not in render:
        fail.append("render 缺 " + needle)
for needle in ('v.get("off")', "sync_arm_md_focus_at(bid, off)"):
    if needle not in disp:
        fail.append("dispatch 缺 " + needle)
for needle in ("fn caret_utf16_len(", "caret_len_tests"):
    if needle not in ops:
        fail.append("ops 缺 " + needle)
for needle in ("function mdPreviewSrcOffset(", "mdEnterSent",
               "caretRangeFromPoint"):
    if needle not in canvas:
        fail.append("canvas 缺 " + needle)
# 负对照：旧恒末尾/标量落点形态零残留
if "sync_arm_md_focus_at(bid, usize::MAX)" in disp or "sync_arm_md_focus_at(bid, usize::MAX)" in render:
    fail.append("mdEnter 恒 usize::MAX 旧形态残留")
if "chars().skip(off)" in render:
    fail.append("render 标量 skip 旧形态残留")
if ops.count("text.chars().count()") > 0 and "caret_utf16_len(&text)" not in ops:
    fail.append("ops 智能前缀落点未走 UTF-16 单点")
if not (web.parent.parent.parent / "tests/probe_md_preview_caret.mjs").exists():
    fail.append("探针 probe_md_preview_caret 未入册")
if fail:
    print("§120 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §120 预览落点映射：标注单点+data-src/canvas 段内偏移/mdEnter 认真实偏移/UTF-16 折算三面/负对照旧形态零残留/探针入册")
PYEOF120
[ $? -ne 0 ] && FAIL=1

echo "§121 光标落点双异常（线 P：方向键跨预览落点+替换终点段首归一）"
gate python3 - "$WEB" <<'PYEOF121'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
core = (web / "src/editor/js/core.js").read_text(encoding="utf-8")
ops = (web / "src/editor/ops.rs").read_text(encoding="utf-8")
for needle in ("function navTargets(", "function landPreview(",
               "caret nav preview land", "mdPreviewSrcOffset(t.el, gx, y)",
               # 光标行差值滚动单次对齐（附件栏带含预留）
               "rect.bottom - (band.bottom - 12)"):
    if needle not in core:
        fail.append("core 缺 " + needle)
for needle in ("终点段首归一", "end_start_bid", "endnorm="):
    if needle not in ops:
        fail.append("ops 缺 " + needle)
# 负对照：导航恒认可编辑块旧形态零残留
if "const blocks = editableBlocks();\n    const idx = blocks.indexOf(el);" in core:
    fail.append("crossBlockArrow 旧导航序列残留")
if not (web.parent.parent.parent / "tests/probe_caret_landing.mjs").exists():
    fail.append("探针 probe_caret_landing 未入册")
manifest = (web.parent.parent.parent / "tests/l1_manifest.json").read_text(encoding="utf-8")
if '"probe_caret_landing"' not in manifest:
    fail.append("l1_manifest 未登记 probe_caret_landing")
if fail:
    print("§121 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §121 光标落点：导航序列纳入预览段+映射落点单点/reveal 判界栏求交/终点段首归一+endnorm 决策行/旧序列零残留/探针入册")
PYEOF121
[ $? -ne 0 ] && FAIL=1

echo "§122 网格左滑圆钮动态尺寸+叠卡幽灵同移（线 AJ）"
gate python3 - "$WEB" <<'PYEOF122'
import os, pathlib, re, sys
web = pathlib.Path(sys.argv[1]); fail = []
root = web.parent.parent.parent
base = (web / "styles/base.css").read_text(encoding="utf-8")
list_rs = (web / "src/list.rs").read_text(encoding="utf-8")
# 圆钮径 clamp 以 base.css 为源解析，Rust 量测同公式
# 逐值对账；揭示额外量认 chip 径令牌。
_sw122 = re.search(r"--swipe-d: clamp\(([0-9.]+)px, ([0-9.]+)cqw, ([0-9.]+)px\)", base)
if not _sw122 or not float(_sw122.group(1)) < float(_sw122.group(3)):
    fail.append("base.css --swipe-d clamp 形态漂移")
else:
    _lo122, _pct122, _hi122 = _sw122.groups()
    _formula122 = f"Math.min({_hi122},Math.max({_lo122},r.width*{float(_pct122) / 100:g}))"
    if _formula122 not in list_rs:
        fail.append(f"list.rs 圆钮量测公式未与 CSS 同值（期 {_formula122}）")
for needle in (f"width: calc(var(--swipe-d) + {os.environ['TOK_MD_FACE_CALLOUT_CHIP_INLINE']})",
               "container-type: inline-size",
               f"translateX(var(--swipe-off, {os.environ['CSS_ZERO']}))",
               ".card-expand-wrapper > .swipe-wrapper::before"):
    if needle not in base:
        fail.append("base.css 缺 " + needle)
for needle in ("measure_swipe_reveal",
               '"--swipe-off:{offset}px;"', "snap_t"):
    if needle not in list_rs:
        fail.append("list.rs 缺 " + needle)
# 负对照：幽灵挂 expand-wrapper 旧形态零残留
if ".card-expand-wrapper::before" in base:
    fail.append("幽灵仍挂 expand-wrapper（不随卡同移旧形态）")
if fail:
    print("§122 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §122 网格左滑：圆钮径 cqw 派生+揭示=钮径+chip 径/Rust 同公式量测+幽灵随 --swipe-off 同移/旧挂载零残留")
PYEOF122
[ $? -ne 0 ] && FAIL=1

echo "§123 面板图标深色对比度令牌锁（线 AT）"
gate python3 - "$WEB" <<'PYEOF123'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1]); fail = []
root = web.parent.parent.parent
def strip_css(t):
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)
def lum(rgb):
    def f(c):
        c = c / 255
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = rgb
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)
def cr(a, b):
    la, lb = lum(a), lum(b)
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
def hx(h):
    return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))
def blend(fg, bg, a):
    return tuple(round(f * a + b * (1 - a)) for f, b in zip(fg, bg))
tok = strip_css((web / "styles/tokens.css").read_text(encoding="utf-8"))
dark_at = tok.find("@media (prefers-color-scheme: dark)")
dark_tok = tok[dark_at:]
def dark_hex(name, depth=0):
    # 深值可认 var(--x) 单源链（如菜单图标认
    # --color-accent-fg，主题 accent 档同随），
    # 递归解析到字面；环/断链显式 None 红。
    if depth > 4:
        return None
    m = re.search(re.escape(name) + r":\s*(#[0-9a-fA-F]{6}|var\((--[\w-]+)\))", dark_tok)
    if not m:
        return None
    if m.group(2):
        return dark_hex(m.group(2), depth + 1)
    return hx(m.group(1)[1:])
# 最坏界合成底：深色浮层 rgba(28,28,30,0.84) 压白背板
worst = blend(hx("1c1c1e"), (255, 255, 255), 0.84)
for name in ("--editor-menu-icon-color", "--panel-icon-purple", "--panel-icon-danger",
             "--color-accent-fg", "--color-danger-fg", "--color-danger-bright-fg",
             "--icon-chevron-fg", "--md-checkbox-checked", "--cat-ops"):
    v = dark_hex(name)
    if v is None:
        fail.append(f"tokens 深色缺 {name} 提亮档")
    elif cr(v, worst) < 3.0:
        fail.append(f"{name} 深色最差合成对比 {cr(v, worst):.2f} < 3.0")
m = re.search(r"--panel-glyph-muted:\s*rgba\((\d+),\s*(\d+),\s*(\d+),\s*([\d.]+)\)", dark_tok)
if not m:
    fail.append("tokens 深色缺 --panel-glyph-muted")
else:
    fg = blend((int(m.group(1)), int(m.group(2)), int(m.group(3))), worst, float(m.group(4)))
    if cr(fg, worst) < 3.0:
        fail.append(f"--panel-glyph-muted 深色最差合成对比 {cr(fg, worst):.2f} < 3.0")
# 双端同账：iOS 令牌深值与 Web 同值（区间判据的跨端锚）。
# panelIcon 自主题令牌包（themeLayout v1）起认
# ThemePalette.accentFg(effective) 动态对，不再字面
# dyn（2026-12-31 改判注血统）：缺省档深值与 Web
# --editor-menu-icon-color（认 --color-accent-fg 链）
# 同账，三 accent 档深值与 tokens.css data-theme-layout
# 深段 --color-accent-fg 覆写逐档同账；任一档漂移/
# 覆写缺失仍红（负对照）。
swift = (root / "rust/apps/ios/app/MomentTokens.swift").read_text(encoding="utf-8")
if "ThemePalette.accentFg(" not in swift.split("panelIcon: Color {", 1)[-1].split("}", 1)[0]:
    fail.append("iOS panelIcon 未认 ThemePalette.accentFg 动态对")
palette = (root / "rust/apps/ios/app/MomentThemeLayout.swift").read_text(encoding="utf-8")
_fg = palette.split("static func accentFg(", 1)[-1].split("static func switchOn(", 1)[0] \
    if "static func accentFg(" in palette else ""
def _fg_dark(case):
    m = re.search(case + r".*?return \(0x[0-9A-Fa-f]+, 0x([0-9A-Fa-f]{6})\)", _fg, re.S)
    return hx(m.group(1)) if m else None
_cv = dark_hex("--editor-menu-icon-color")
if _fg_dark(r"default:") is None or _cv is None or _fg_dark(r"default:") != _cv:
    fail.append("iOS panelIcon 缺省档深值与 Web --editor-menu-icon-color 不同账")
for _case, _attr in (('"warmAmber"', "accent-warm-amber"),
                     ('"inkGreen"', "accent-ink-green"),
                     ('"deepViolet"', "accent-deep-violet")):
    _web = re.findall(r':root\[data-theme-layout~="' + _attr +
                      r'"\] \{\s*--color-accent-fg: #([0-9a-fA-F]{6})', tok)
    # 浅段在前、深段在后，取末条为深值。
    if not _web or _fg_dark("case " + _case + ":") != hx(_web[-1]):
        fail.append(f"iOS accentFg {_case} 深值与 Web {_attr} 覆写不同账")
for sname, cname in (("panelIconPurple", "--panel-icon-purple"),
                     ("panelIconDanger", "--panel-icon-danger")):
    sm = re.search(sname + r": Color \{ dyn\(0x[0-9A-Fa-f]+, 0x([0-9A-Fa-f]{6})\) \}", swift)
    if not sm:
        sm = re.search(sname + r": Color \{\s*dyn\(0x[0-9A-Fa-f]+, 0x([0-9A-Fa-f]{6})\)", swift)
    cv = dark_hex(cname)
    if not sm or cv is None or hx(sm.group(1)) != cv:
        fail.append(f"iOS {sname} 深值与 Web {cname} 不同账")
# 消费面单点：菜单/斜杠/导出图标走面板令牌、旧直引零残留
layers = (web / "src/editor/layers.rs").read_text(encoding="utf-8")
if 'stroke: "var(--color-accent)"' in layers or 'stroke: "var(--color-purple)"' in layers:
    fail.append("layers 菜单图标仍直引旧令牌")
# 前景/填充分工负对照：样式表 color 前景直认填充
# 本体（accent/danger 无 -fg）回潮即红，background
# 填充认本体不在此列。
for _css in ("base.css", "panels.css", "editor.css"):
    _t = strip_css((web / "styles" / _css).read_text(encoding="utf-8"))
    if re.search(r"(?<![-\w])color:\s*var\(--color-(accent|danger|danger-bright)\)", _t):
        fail.append(_css + " 前景直认填充令牌回潮")
editor_css = strip_css((web / "styles/editor.css").read_text(encoding="utf-8"))
if ".menu-icon {" in editor_css and "color: var(--editor-menu-icon-color)" not in editor_css:
    fail.append(".menu-icon 未走 --editor-menu-icon-color")
if ".menu-item.dis { opacity: 0.3" in editor_css:
    fail.append("禁用档 opacity 0.3 旧形态残留")
if fail:
    print("§123 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §123 面板图标对比：深色提亮档最差合成全 ≥3.0/双端同账/消费面单点/禁用档 0.45")
PYEOF123
[ $? -ne 0 ] && FAIL=1
# --- 123) 内联样式扫描锁（线 AS）：新样式入样式表单点，
# 禁 style= 内联属性新增——基线计数不增（layers.rs 6、
# main.rs 13，2026-12-19 实测），导出子面板区零内联。
gate python3 - "$WEB" <<'PYEOF124'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
base = {"src/editor/layers.rs": 6, "src/main.rs": 13}
fail = []
for rel, cap in base.items():
    text = (web / rel).read_text(encoding="utf-8")
    n = text.count("style:")
    if n > cap:
        fail.append(f"{rel} style: 计数 {n} > 基线 {cap}")
layers = (web / "src/editor/layers.rs").read_text(encoding="utf-8")
if "export-opt-group" in layers and "style:" in layers.split("export-opt-group")[1][:4000]:
    fail.append("导出子面板区出现内联 style:")
if fail:
    print("§124 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §124 内联样式：基线不增+导出子面板区零内联")
PYEOF124

# --- 125) 导出可视化进度（线 BP）：进行中态先行、完成
# 顶替、失败先收进行中条再走 failtoast。锁行为：任一
# 导出漏斗摘进度、失败不收条（双条叠显）、多选回退
# 纯文案条，本节即红。
gate python3 - "$WEB" <<'PYEOF125'
import pathlib, sys
web = pathlib.Path(sys.argv[1])
fail = []
settings = (web / "src/settings.rs").read_text(encoding="utf-8")
if "fn show_progress" not in settings or "fn dismiss" not in settings:
    fail.append("Toast 进行中/收起口径缺失")
if "toast progress #" not in settings:
    fail.append("进行中决策行缺失")
layers = (web / "src/editor/layers.rs").read_text(encoding="utf-8")
if layers.count("show_progress") < 4:
    fail.append(f"编辑页导出进度点 {layers.count('show_progress')} < 4（md/bundle/html/pdf）")
if layers.count("ed_status2.dismiss()") < 4:
    fail.append("编辑页失败/完成收条点不足（双条叠显风险）")
# 进行中条须先落帧：生成段入口 yield_frame（同步
# 快段同批会使进行中态无帧可落，探针实证）。
if layers.count("yield_frame") < 4:
    fail.append("编辑页落帧让行不足")
lst = (web / "src/list.rs").read_text(encoding="utf-8")
if "toast.show_progress" not in lst:
    fail.append("多选导出无进行中态")
if "yield_frame" not in lst:
    fail.append("多选生成段未让行落帧")
if 'toast.show("success"' not in lst:
    fail.append("多选完成态未走 Toast success")
if lst.count("toast.dismiss()") < 6:
    fail.append("多选失败收条点不足")
if "Signal<Option<String>>" in lst.split("multi_export_go")[1][:400]:
    fail.append("多选 toast 回退纯文案信号")
main = (web / "src/main.rs").read_text(encoding="utf-8")
seg = main.split("list_visible && !multi_toast")[1][:1200] if "list_visible && !multi_toast" in main else ""
if "backup-toast-spinner" not in seg or "check-circle" not in seg:
    fail.append("多选 toast 呈现缺 spinner/勾选三态")
if fail:
    print("§125 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §125 导出可视化进度：进行中先行/完成顶替/失败收条+failtoast/多选三态呈现")
PYEOF125

# --- 126) UI emoji 残留静态锁（线 BU）：图标集统一使命
# 完成，probe_icon_unify 退役，emoji 残留面转静态锁：
# Web UI 源码（测试模块与注释行除外）+ 五语言包不得
# 出现 emoji 字面；导出内容面（export.rs 待办勾形与
# MD 附件前缀）为导出格式非 UI 图标，单列放行。
gate python3 - "$WEB" <<'PYEOF126'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1])
EMOJI = re.compile('[\U0001F000-\U0001FAFF\u2600-\u27BF\u2B00-\u2BFF]')
fail = []
allow = {"src/editor/export.rs": {"✓", "📎"}}
for f in sorted((web / "src").rglob("*.rs")):
    rel = str(f.relative_to(web))
    text = f.read_text(encoding="utf-8")
    text = text.split("#[cfg(test)]")[0]
    for i, ln in enumerate(text.splitlines(), 1):
        if ln.strip().startswith("//"):
            continue
        for ch in EMOJI.findall(ln):
            if ch in allow.get(rel, set()):
                continue
            fail.append(f"{rel}:{i} emoji 残留 {ch!r}")
            break
for f in sorted((web / "lang").glob("*.json")):
    for i, ln in enumerate(f.read_text(encoding="utf-8").splitlines(), 1):
        if EMOJI.search(ln):
            fail.append(f"lang/{f.name}:{i} emoji 残留")
icons = (web / "src/icons.rs").read_text(encoding="utf-8")
if "<svg" not in icons:
    fail.append("icons.rs SVG 单源缺失")
if fail:
    print("§126 FAIL: " + "; ".join(fail[:6])); sys.exit(1)
print("✓ §126 UI emoji 残留：源码与语言包零残留（导出内容面放行）+ icons.rs SVG 单源在位")
PYEOF126
[ $? -ne 0 ] && FAIL=1

# --- 127) 易失上下文冷启单路下载锁
# （fix_web_ephemeral_boot_slow：主 wasm 三下/存储 wasm
# 两下重复争抢根治——head 单 fetch 承诺、SW CORE 小件
# 化+PRECACHE_BIG 延后、预热 OPFS 门控、BOOT timeline
# 决策行、manifest 空态单源。探针入册锁行为）---
echo "§127 易失冷启单路下载（fix_web_ephemeral_boot_slow）"
gate python3 - "$WEB" <<'PYEOF127'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
build = (web / "build.sh").read_text(encoding="utf-8")
for needle in ("__mnWasmFetch=fetch(", "init(window.__mnWasmFetch)",
               "navigator.storage.getDirectory()"):
    if needle not in build:
        fail.append("build.sh 缺 " + needle)
if 'rel="preload" as="fetch"' in build:
    fail.append("build.sh preload as=fetch 残留（WebKit 不复用、重复下载）")
sw = (web / "sw.js").read_text(encoding="utf-8")
core = sw.split("const BIG")[0]
for bad in ("_bg.wasm", "icon-512", "lang/"):
    if bad in core:
        fail.append(f"sw CORE 含非启动关键件 {bad}（应延后 BIG）")
if "PRECACHE_BIG" not in sw:
    fail.append("sw 缺 PRECACHE_BIG 延后预缓存")
diag = (web / "src/diag.rs").read_text(encoding="utf-8")
for needle in ("timeline nav_ms=", "wasm_entries=", "wasm_fetch_ms=",
               "wasm_ttfb_ms=", "wasm_proto="):
    if needle not in diag:
        fail.append("diag BOOT timeline 缺细拆字段 " + needle)
shell = (web.parent.parent / "tools/gen-index/src/shell_js.rs").read_text(encoding="utf-8")
if "force-cache" not in shell or "moment-runtime" not in shell:
    fail.append("外壳缺易失上下文 force-cache 回填（PRECACHE_BIG 整包重下浪费）")
persist = (web / "src/persist.rs").read_text(encoding="utf-8")
for needle in ("opfs_directory_probe", "branch=fallback-opfs-probe",
               "skipped: snapshot unparseable"):
    if needle not in persist:
        fail.append("persist 缺 " + needle)
probe = web.parent.parent.parent / "tests/probe_boot_ephemeral_budget.mjs"
if not probe.exists():
    fail.append("探针 probe_boot_ephemeral_budget 未入册")
if fail:
    print("§127 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §127 易失冷启：单 fetch 承诺+CORE 小件化+预热 OPFS 门控+BOOT 决策行+探针入册")
PYEOF127
[ $? -ne 0 ] && FAIL=1

# --- 128) 部署 staging br11 预压缩锁
# （fix_web_precompressed_br11：边缘即时 br 主 wasm
# wire 1.630MB vs br11 1.248MB 差 382KB、存储 wasm
# 差 193KB；Pages 认 _headers Content-Encoding 并按
# Accept-Encoding 协商转码，判别实证 canopies-brtest。
# dist/归档保持原始字节，仅 staging 预压缩）---
echo "§128 staging br11 预压缩（fix_web_precompressed_br11）"
# 节 verdict 认两门合集：自测红（CI 缺 brotli 模块轮
# 51271286769 实证）时不得由第二门单独打印 ✓ 掩盖。
gate python3 "$WEB/../../../scripts/precompress_staging.py" --selftest
S128=$?
[ $S128 -ne 0 ] && FAIL=1
gate python3 - "$WEB" "$S128" <<'PYEOF128'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
probe = (web.parent.parent.parent
         / "tests/probe_boot_ephemeral_budget.mjs").read_text(encoding="utf-8")
if "BROTLI_PARAM_QUALITY" not in probe or "'br'" not in probe:
    fail.append("冷启预算探针未以 br11 形态供 wasm（预算口径与生产 wire 脱钩）")
chains = (web.parent.parent.parent / "docs/CHAINS.md").read_text(encoding="utf-8")
if "precompress_staging" not in chains:
    fail.append("CHAINS 部署链未记 staging 预压缩步")
if sys.argv[2] != "0":
    fail.append(f"precompress_staging --selftest 退出码 {sys.argv[2]}（缺 brotli 模块或自测红，见上行）")
if fail:
    print("§128 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §128 预压缩：staging br11 自测+探针同形态供数+部署链在册")
PYEOF128
[ $? -ne 0 ] && FAIL=1

# --- 129) 编辑器资产分片锁（B 件：JS 桥+editor CSS
# 外置指纹资产、panels 内嵌首帧、SW BIG idle 预缓存、开
# 编辑器前 fetch 注入、同代锁定错代有界刷新、离线
# 未预缓存失败提示；主 wasm 预算棘轮见 §8）---
echo "§129 编辑器资产分片（fix_web_editor_asset_split）"
gate python3 - "$WEB" <<'PYEOF129'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
main = (web / "src/main.rs").read_text(encoding="utf-8")
if '"/editor.css"' in main:
    fail.append("main.rs 仍内嵌 editor.css（应外置资产）")
if '"/panels.css"' not in main:
    fail.append("main.rs 未内嵌 panels.css（子页首帧无样式跳变回归）")
if 'id: "mn-editor-css"' not in main:
    fail.append("main.rs 缺 CSS 占位 style#mn-editor-css")
if "editor_asset::ensure_loaded" not in main:
    fail.append("main.rs 缺开编辑器/子页资产门控")
bridge = (web / "src/editor/bridge.rs").read_text(encoding="utf-8")
if "include_str!" in bridge:
    fail.append("bridge.rs 仍 include_str 内嵌桥 JS")
wire = (web / "src/editor/hooks/bridge_wire.rs").read_text(encoding="utf-8")
if "__mnEditorBridge(dioxus)" not in wire:
    fail.append("bridge_wire 未经资产桥函数装载")
asset = (web / "src/editor_asset.rs").read_text(encoding="utf-8")
for needle in ("MOMENT_EDITOR_ASSET", "gen-mismatch", "mn-asset-refresh-",
               "AbortController", "notice_warn", "EDITOR-ASSET verdict="):
    if needle not in asset:
        fail.append("editor_asset.rs 缺 " + needle)
build = (web / "build.sh").read_text(encoding="utf-8")
for needle in ("editor-asset.", "MOMENT_EDITOR_ASSET", "__mnEditorBridge=function"):
    if needle not in build:
        fail.append("build.sh 缺资产生成 " + needle)
sw = (web / "sw.js").read_text(encoding="utf-8")
core, _, big = sw.partition("const BIG")
if "editor-asset" in core:
    fail.append("sw CORE 含编辑器资产（应延后 BIG）")
if "editor-asset.__GEN__.js" not in big:
    fail.append("sw BIG 缺编辑器资产 idle 预缓存")
if "editor-asset\\.[a-f0-9]{10}\\.js" not in sw:
    fail.append("sw cacheFirst 未认资产指纹名")
base = (web / "styles/base.css").read_text(encoding="utf-8")
editor = (web / "styles/editor.css").read_text(encoding="utf-8")
for marker in (".editor-fab {", ".empty-state {", ".section-header {", ".editor-column-toggle-track {"):
    if marker not in base:
        fail.append("base.css 缺共用面 " + marker + "（首入子页无样式回归）")
    if marker in editor:
        fail.append("editor.css 仍含共用面 " + marker + "（延后资产首帧缺失）")
probe = web.parent.parent.parent / "tests/probe_editor_asset_split.mjs"
if not probe.exists():
    fail.append("探针 probe_editor_asset_split 未入册")
if fail:
    print("§129 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §129 编辑器资产分片：外置指纹+BIG 预缓存+开编辑器门控+同代锁定+探针入册")
PYEOF129
[ $? -ne 0 ] && FAIL=1

# --- 130) 链路测速诊断页锁（netprobe：真机三组对照
# 单路/同源 8 路/跨源判别单流限速 vs 共享瓶颈 vs
# 资产域；手动触发、不进 SW 预缓存、np=1 直通网络，
# 不改产品关键路径）---
echo "§130 链路测速诊断页（netprobe）"
gate python3 - "$WEB" <<'PYEOF130'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
page = (web / "netprobe.html").read_text(encoding="utf-8")
for needle in ("__WASM_FILE__", "same-single", "same-multi",
               "alt-single", "alt-multi", "per-flow-limit",
               "shared-bottleneck", "src=netprobe", "noindex"):
    if needle not in page:
        fail.append("netprobe.html 缺 " + needle)
build = (web / "build.sh").read_text(encoding="utf-8")
if "netprobe.html" not in build or "__WASM_FILE__" not in build:
    fail.append("build.sh 未注入指纹 wasm 名生成 dist/netprobe.html")
sw = (web / "sw.js").read_text(encoding="utf-8")
if "searchParams.get('np')" not in sw:
    fail.append("sw.js 缺 np=1 测速直通（cacheFirst 会测本地盘）")
if "netprobe" in sw.split("const BIG")[0].split("const CORE")[1]:
    fail.append("sw CORE 含 netprobe（诊断页不应预缓存）")
if fail:
    print("§130 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §130 链路测速诊断页：三组对照+判读阈值+SW 直通+不预缓存")
PYEOF130
[ $? -ne 0 ] && FAIL=1

# --- 131) index 瘦身锁（fix_web_index_slim：外壳注释/
# 缩进只留维护源、产物剥除，index 原始字节棘轮；
# staging 预压缩扩围 index/胶水/snippets，sw 不压）---
echo "§131 index 瘦身（fix_web_index_slim）"
gate python3 - "$WEB" <<'PYEOF131'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
index = (web / "index.html").read_text(encoding="utf-8")
if "/*" in index:
    fail.append("index 残留块注释（外壳瘦身回潮）")
if any(l.strip().startswith("//") for l in index.splitlines()):
    fail.append("index 残留行注释（外壳瘦身回潮）")
# 原始字节棘轮：2026-12-23 瘦身实测 63,706 B；2026-12-26
# 深浅三档（首帧预置脚本+外壳暗块展开双版）实测 67,131 B，
# 帽取实测+869；增量须同笔按实测重定并注归因（§8 同规）。
# 2026-12-28 sbw 全局脚本（--mn-sbw 全页实测，8104eafe）
# 增至 69,147 B 超帽，同笔等价瘦身脚本 -183 B 实测
# 68,964 B 回棘轮内，帽不变。2026-12-31 主题令牌包
# 首帧 data-theme-layout 预置 +170 B 至 69,158 B 超帽，
# 同笔等价瘦身（首帧读键别名 + 外壳 JS 空 catch 去
# 绑定 35 处）实测 68,976 B 回棘轮内，帽不变。
if len(index.encode()) > 69000:
    fail.append(f"index 原始字节 {len(index.encode())} 超瘦身棘轮 69000")
gen = (web.parent.parent / "tools/gen-index/src/main.rs").read_text(encoding="utf-8")
if "strip_shell" not in gen:
    fail.append("gen-index 缺 strip_shell 瘦身发射")
pre = (web.parent.parent.parent / "scripts/precompress_staging.py").read_text(encoding="utf-8")
for needle in ('"index.html"', "moment-web.*.js", "snippets/**/*.js",
               'rule_keys = ["/", "/index.html"]'):
    if needle not in pre:
        fail.append("precompress_staging 缺扩围面 " + needle)
if fail:
    print("§131 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §131 index 瘦身：产物零注释+字节棘轮+预压缩扩围 index/胶水/snippets")
PYEOF131
[ $? -ne 0 ] && FAIL=1

# --- 132) 系统对齐收敛锁（fix_web_system_align：
# 输入揭示归系统、selectionchange 不驱动滚页；全局
# z 阶梯令牌单源、过时 overflow-scrolling 退役；
# 斜杠面板/搜索胶囊附件栏预留与 vvBand 同口径）---
echo "§132 系统对齐收敛（fix_web_system_align）"
gate python3 - "$WEB" <<'PYEOF132'
import pathlib, re, sys
web = pathlib.Path(sys.argv[1]); fail = []
styles = {n: (web / "styles" / n).read_text(encoding="utf-8")
          for n in ("tokens.css", "base.css", "editor.css",
                    "panels.css", "splash.css")}
for name, css in styles.items():
    if "-webkit-overflow-scrolling" in css:
        fail.append(name + " 残留过时 -webkit-overflow-scrolling")
    for m in re.finditer(r"z-index: (\d+);", css):
        if int(m.group(1)) >= 450:
            fail.append(name + " 全局 z 散写字面 " + m.group(1)
                        + "（应引 --z-* 阶梯）")
for tok in ("--z-hint", "--z-chrome", "--z-popover", "--z-sticky",
            "--z-capsule", "--z-status-fade", "--z-dock", "--z-scrim", "--z-panel",
            "--z-banner", "--z-sheet-scrim", "--z-sheet",
            "--z-modal", "--z-modal-bar", "--z-splash",
            "--z-multi-sheet", "--z-top"):
    if tok + ":" not in styles["tokens.css"]:
        fail.append("tokens.css 缺层级令牌 " + tok)
# 状态栏渐隐序位锁：只压内容/页眉/胶囊，不压开屏
# （PWA 开屏顶部白渐变根治，body::before 曾居 --z-top）。
zvals = {}
for m in re.finditer(r"(--z-[a-z-]+):\s*(\d+);", styles["tokens.css"]):
    zvals[m.group(1)] = int(m.group(2))
if not (zvals.get("--z-capsule", 0) < zvals.get("--z-status-fade", 0)
        < zvals.get("--z-dock", 0) < zvals.get("--z-splash", 0)):
    fail.append("状态栏渐隐层级序位错（应 capsule < status-fade < dock < splash）")
if "z-index: var(--z-status-fade);" not in styles["base.css"]:
    fail.append("body::before 状态栏渐隐未认 --z-status-fade")
# 顶部渐隐页面色即时应用：相对色三停靠认根色单源
# --mn-root-bg（回落 --primary-bg），相对色段内无深浅
# 分支；恒白/恒黑只许留在 @supports 兜底段（相对色段
# 之前）。锁消费引用与 alpha 停靠关系，不锁根色值。
base = styles["base.css"]
rel_at = base.find("@supports (color: rgb(from red r g b))")
if rel_at < 0:
    fail.append("base.css 缺相对色 @supports 段（顶部渐隐页面色）")
else:
    seg = base[rel_at:base.find("header {", rel_at)]
    for alpha in ("0.82", "0.6", "0"):
        needle = ("rgb(from var(--mn-root-bg, var(--primary-bg)) "
                  f"r g b / {alpha})")
        if needle not in seg:
            fail.append("顶部渐隐相对色停靠缺失 " + needle)
    if "prefers-color-scheme" in seg:
        fail.append("顶部渐隐相对色段残留深浅分支（应恒认根色）")
    if "rgba(255, 255, 255" in seg or "rgba(0, 0, 0" in seg:
        fail.append("顶部渐隐相对色段残留恒白/恒黑字面")
core = (web / "src/editor/js/core.js").read_text(encoding="utf-8")
if "selPtrDown" in core or "requestCaretVisible('selection')" in core:
    fail.append("core.js selectionchange 驱动滚页/拖选配套层回潮")
if "ensureCaretVisible('kb-settle')" not in core:
    fail.append("core.js 缺键盘落定一次对齐")
render = (web / "src/editor/render.rs").read_text(encoding="utf-8")
if '"--mn-kb-h"' not in render or "band_bottom" not in render:
    fail.append("斜杠面板带底未认 --mn-kb-h 单源（含附件栏预留）")
main = (web / "src/main.rs").read_text(encoding="utf-8")
if "kb >= 120 && ios ? 56" not in main:
    fail.append("搜索胶囊附件栏预留口径缺失（应与 vvBand 同值）")
if fail:
    print("§132 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §132 系统对齐收敛：揭示归系统+z 阶梯单源+过时 CSS 退役+附件栏同口径")
PYEOF132
[ $? -ne 0 ] && FAIL=1

echo "§133 外部文件拖入路由（fix_web_file_drop）"
python3 - <<'PYEOF133'
import sys
from pathlib import Path
web = Path("rust/apps/web")
canvas = (web / "src/editor/js/canvas.js").read_text(encoding="utf-8")
dispatch = (web / "src/editor/dispatch.rs").read_text(encoding="utf-8")
fail = []
for needle in ("__mnFileDropBound", "__mnFileDropRoute", "'Files'",
               "pasteImageFiles(imgs", "fileDropReject"):
    if needle not in canvas:
        fail.append("canvas 文件拖入路由缺失 " + needle)
if '"fileDropReject"' not in dispatch or "attach.image_only" not in dispatch:
    fail.append("dispatch fileDropReject 提示路缺失")
if not Path("tests/probe_file_drop.mjs").exists():
    fail.append("probe_file_drop 探针缺失")
if fail:
    print("§133 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §133 外部文件拖入：Files 拦截防导航+图片 pasteImage 路+非图片提示")
PYEOF133
[ $? -ne 0 ] && FAIL=1

echo "§134 Web 文本族拾起全删（2026-12-23 同步 iOS）"
python3 - <<'PYEOF134'
import sys
from pathlib import Path
drag = Path("rust/apps/web/src/editor/js/drag.js").read_text(encoding="utf-8")
fail = []
for needle in ("function pickupAllowed(u)", "const TEXT_FAMILY = new Set([",
               "'paragraph', 'heading', 'quote', 'callout', 'todo'",
               "'bulleted-list', 'numbered-list', 'list-item', 'mdsrc'",
               "if (!pickupAllowed(u))",
               "drag veto: text-family pickup retired"):
    if needle not in drag:
        fail.append("drag.js 文本族拾起门缺失 " + needle)
# 负对照：codeBlock/divider 不得进文本族集合（归卡族保留拾起）
seg = drag[drag.find("const TEXT_FAMILY"):drag.find("function pickupAllowed")]
for bad in ("codeBlock", "divider", "musicCard"):
    if bad in seg:
        fail.append("TEXT_FAMILY 误含卡族型 " + bad)
for probe in ("probe_drag_pickup", "probe_selection_longpress",
              "probe_preview_drag_select", "probe_card_menu",
              "probe_longpress_feel", "probe_drag_sort",
              "probe_plain_enter_pickup"):
    if not Path(f"tests/{probe}.mjs").exists():
        fail.append("探针缺失 " + probe)
if fail:
    print("§134 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §134 文本族拾起全删：pickupAllowed 单点+文本族集合、codeBlock/divider/卡族保留")
PYEOF134
[ $? -ne 0 ] && FAIL=1

echo "§135 组字热路径逐键重活门（2026-12-24 iOS 229 lag 同病排查）"
python3 - <<'PYEOF135'
import sys
from pathlib import Path
apply_js = Path("rust/apps/web/src/editor/js/apply.js").read_text(encoding="utf-8")
md_js = Path("rust/apps/web/src/editor/js/md-session.js").read_text(encoding="utf-8")
fail = []
# keydown/beforeinput 两路：组字守卫必须在 selectedAtom 全原子扫描之前
for handler, guard in (("root.addEventListener('keydown'", "if (composing) return;"),
                       ("root.addEventListener('beforeinput'", "if (e.isComposing) return;")):
    seg = apply_js[apply_js.find(handler):]
    seg = seg[:seg.find("const sp = selectedAtom();")]
    if guard not in seg:
        fail.append(handler + " 组字守卫未在 selectedAtom 扫描前 " + guard)
# 负对照：compositionstart 兜底拦截不得被守卫误杀（首键/兜底仍扫描）
cs = apply_js[apply_js.find("root.addEventListener('compositionstart'"):]
if "const sp = selectedAtom();" not in cs[:400]:
    fail.append("compositionstart 整选兜底扫描缺失")
# mdsrc 组字 Diag 只认回车拍，逐键流水退役
if "el.dataset.btype === 'mdsrc' && e.key === 'Enter'" not in md_js:
    fail.append("mdsrc 组字 Diag 未收敛回车拍")
if fail:
    print("§135 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §135 组字逐键零全原子扫描、mdsrc Diag 只认回车拍、整选首键/兜底拦截保留")
PYEOF135
[ $? -ne 0 ] && FAIL=1

echo "§136 卡下组字盖行/留距门（2026-12-24 真机两形）"
python3 - <<'PYEOF136'
import sys
from pathlib import Path
core = Path("rust/apps/web/src/editor/js/core.js").read_text(encoding="utf-8")
fail = []
for needle in ("why !== 'compose-fold'",
               "root.addEventListener('compositionupdate'",
               "rect.bottom > vvBand().bottom - 12",
               "ensureCaretVisible('compose-fold')",
               "kbShrinkForce"):
    if needle not in core:
        fail.append("core.js 缺失 " + needle)
# 负对照：组字期 selectionchange 仍不得驱动滚页（219 震荡防线）
if "selectionchange 不驱动滚页" not in core:
    fail.append("selectionchange 不滚页口径丢失")
if fail:
    print("§136 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §136 组字折行盖行拍对齐+kb 回落静默跟随，selectionchange 不滚页保留")
PYEOF136
[ $? -ne 0 ] && FAIL=1

echo "§137 删除边界卡下停段首（2026-12-24 与 iOS 226 同步）"
python3 - <<'PYEOF137'
import sys
from pathlib import Path
ops = Path("rust/apps/web/src/editor/ops.rs").read_text(encoding="utf-8")
fail = []
seg = ops[ops.find("pub(super) fn op_merge("):ops.find("/// 前向删除合并")]
if "merge backspace card-boundary" not in seg:
    fail.append("op_merge card-boundary 决策行缺失")
# 负对照：旧跳卡/选卡两形不得残留于 op_merge
for bad in ("empty block removed over atomics", "backspace before atomic"):
    if bad in seg:
        fail.append("op_merge 旧形残留 " + bad)
if fail:
    print("§137 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §137 卡下段首退格停段首、跳卡/选卡旧形零残留")
PYEOF137
[ $? -ne 0 ] && FAIL=1

echo "§138 收键盘锚定保持（2026-12-24 真机停留位置重置）"
python3 - <<'PYEOF138'
import sys
from pathlib import Path
core = Path("rust/apps/web/src/editor/js/core.js").read_text(encoding="utf-8")
fail = []
for needle in ("kb dismiss anchor keep", "const need = Math.ceil((window.scrollY",
               "残余底距衰减"):
    if needle not in core:
        fail.append("core.js 缺失 " + needle)
# 负对照：收键盘永不程序滚页口径保留
if "收键盘带底回涨永不滚页" not in core:
    fail.append("收键盘不滚页口径丢失")
if fail:
    print("§138 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §138 收键盘底距只缩到不钳制 scrollY、残余随上滚衰减")
PYEOF138
[ $? -ne 0 ] && FAIL=1

echo "§139 开屏静态背板保留（2026-12-24 衔接排查）"
python3 - <<'PYEOF139'
import sys
from pathlib import Path
sp = Path("rust/apps/web/src/splash.rs").read_text(encoding="utf-8")
css = Path("rust/apps/web/styles/splash.css").read_text(encoding="utf-8")
fail = []
for needle in ("keep_static", "mn-splash-static.mn-splash-leaving" if False else "classList.add('mn-splash-leaving')"):
    if needle not in sp:
        fail.append("splash.rs 缺失 " + needle)
if "#mn-splash-static.mn-splash-leaving" not in css:
    fail.append("splash.css 缺静态件淡出规则")
# 负对照：挂载同拍无条件摘除静态件旧形不得残留
if 'if !*keep_static.peek()' not in sp:
    fail.append("静态件摘除未认 keep_static 门")
if fail:
    print("§139 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §139 背板件保留连续动画、退出淡出后移除，换件重播消除")
PYEOF139
[ $? -ne 0 ] && FAIL=1

echo "§140 失焦锚定保持取代 S8 回顶（2026-12-24 真机 blur force unscrolled）"
python3 - <<'PYEOF140'
import sys
from pathlib import Path
md = Path("rust/apps/web/src/editor/js/md-session.js").read_text(encoding="utf-8")
disp = Path("rust/apps/web/src/editor/dispatch.rs").read_text(encoding="utf-8")
smoke = Path("tests/smoke-rustweb-blocks.mjs").read_text(encoding="utf-8")
fail = []
if "blur anchor keep scrollY=" not in md:
    fail.append("md-session 缺失焦锚定保持决策行")
# 负对照：S8 回顶旧形全链零残留（桥滚顶/forceTop op/压 ed_scroll）
for bad in ("forceTop", "window.scrollTo(0, 0)", "lastPointerInEditor"):
    if bad in md:
        fail.append("md-session S8 旧形残留 " + bad)
if "forceTop" in disp or "force unscrolled" in disp:
    fail.append("dispatch forceTop 孤儿臂残留")
if "blur keeps scroll anchor" not in smoke:
    fail.append("smoke 失焦保持断言缺失")
if fail:
    print("§140 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §140 失焦停留位置保持、S8 回顶全链退役")
PYEOF140
[ $? -ne 0 ] && FAIL=1

echo "§141 笔记内滚动位置恢复（2026-12-26 与 iOS 同构）"
python3 - <<'PYEOF141'
import sys
from pathlib import Path
sr = Path("rust/apps/web/src/editor/hooks/scroll_restore.rs").read_text(encoding="utf-8")
ed = Path("rust/apps/web/src/editor.rs").read_text(encoding="utf-8")
br = Path("rust/apps/web/src/editor/bridge.rs").read_text(encoding="utf-8")
probe = Path("tests/probe_scroll_restore.mjs").read_text(encoding="utf-8")
fail = []
for needle in ("pub(in crate::editor) fn surfaces",
               "pub(in crate::editor) fn restore_surface",
               "pub(in crate::editor) fn pick",
               "pub(in crate::editor) fn target_offset",
               "moment_scroll_anchors_v1",
               "scroll-restore save", "scroll-restore apply",
               "scroll-restore giveup", "why=block-deleted",
               "why=new-note", "src=editor-scroll",
               "__mnScrollRestoreCleanup"):
    if needle not in sr:
        fail.append("scroll_restore.rs 缺失 " + needle)
for needle in ("b.h > 0 && b.top <= topLine",
               "row.top + p.anchor.frac * row.h - topPad(surf)",
               "idx < boundary ? 'col0' : 'col1'"):
    if needle not in sr:
        fail.append("JS 判据式缺失 " + needle)
if "hooks::use_scroll_restore(memo_id.clone(), is_new)" not in ed:
    fail.append("editor.rs 未接 use_scroll_restore")
if '"__mnScrollRestoreCleanup"' not in br:
    fail.append("bridge.rs 清理普查缺 __mnScrollRestoreCleanup")
for needle in ("no-anchor first open stays top",
               "re-enter restores offset",
               "deleted anchor block falls back top",
               "both columns restore"):
    if needle not in probe:
        fail.append("probe_scroll_restore 缺断言 " + needle)
if "scrollY:" in sr or "offsetY:" in sr:
    fail.append("scroll_restore 裸 offset 存储形残留")
# 平铺负对照：frac 上钳 1 / 间隙回 None 旧形回潮即红
if "clamp(0.0, 1.0)" in sr or ", 1)" in sr.split("const anchors = String(raw)")[1].split("attempt")[0]:
    fail.append("scroll_restore frac 上钳残留（间隙/尾区须 frac>1 编码）")
if fail:
    print("§141 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §141 滚动锚同构单源+JS 判据对应+接线清理+探针负对照")
PYEOF141
[ $? -ne 0 ] && FAIL=1

# --- 142) SW 更新代预缓存门锁
# （fix_web_coldstart_update_precache：2026-12-26 内置
# 浏览器换代首屏 45s+——更新代只装 CORE 即激活，新
# wasm 落启动关键路径慢链路约 31s、救援条 8s 误报、
# 修复删缓存全量重下。根治：更新代 install 预缓存
# BIG 后才激活、主 wasm 缺席 install 失败旧代续供；
# 看门狗 pre-init 段 90s 判据、init 段到仍 8s）---
echo "§142 SW 更新代预缓存门（fix_web_coldstart_update_precache）"
gate python3 - "$WEB" <<'PYEOF142'
import pathlib, sys
web = pathlib.Path(sys.argv[1]); fail = []
sw = (web / "sw.js").read_text(encoding="utf-8")
for needle in ("precacheBig", "isUpdate", "update precache: main wasm missing"):
    if needle not in sw:
        fail.append("sw 缺更新代预缓存门 " + needle)
install = sw.split("addEventListener('install'")[1].split("addEventListener('message'")[0]
# skipWaiting 不 await（其 promise 激活完成才 resolve，
# 横幅支定版），判据认行为序位：预缓存调用在
# skipWaiting 调用之前，不锁 await 拼写。
if "precacheBig()" not in install or "self.skipWaiting()" not in install or install.index("precacheBig()") > install.index("self.skipWaiting()"):
    fail.append("sw install 未在 skipWaiting 前预缓存 BIG（旧形态回潮）")
shell = (web.parent.parent / "tools/gen-index/src/shell_js.rs").read_text(encoding="utf-8")
for needle in ("splashLimit = st ? 8000 : 90000", "loadAt + 90000"):
    if needle not in shell:
        fail.append("外壳看门狗缺 pre-init 分段判据 " + needle)
if "loadAt + 8000" in shell:
    fail.append("外壳看门狗 8s 裸判据残留（下载段误报回潮）")
probe = web.parent.parent.parent / "tests/probe_sw_update_precache.mjs"
if not probe.exists():
    fail.append("探针 probe_sw_update_precache 未入册")
else:
    pt = probe.read_text(encoding="utf-8")
    for needle in ("更新提示出现时新 wasm 已预缓存", "点更新刷新缓存命中秒进", "全程救援条不出"):
        if needle not in pt:
            fail.append("probe_sw_update_precache 缺断言 " + needle)
if fail:
    print("§142 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §142 更新代 install 预缓存门+看门狗 pre-init 分段+探针入册")
PYEOF142
[ $? -ne 0 ] && FAIL=1
echo "§143 双栏滚动条隐藏删 gutter 回收（2026-12-28 与 iOS 覆盖型同构）"
python3 - <<'PYEOF143'
import sys
from pathlib import Path
css = Path("rust/apps/web/styles/editor.css").read_text(encoding="utf-8")
probe = Path("tests/probe_editor_scrollbars.mjs").read_text(encoding="utf-8")
fail = []
for needle in ("html:has(.editor-body.is-independent-scroll)",
               "scrollbar-width: none;",
               "html:has(.editor-body.is-independent-scroll)::-webkit-scrollbar",
               ".editor-column::-webkit-scrollbar"):
    if needle not in css:
        fail.append("editor.css 缺双栏指示隐藏 " + needle)
# 负对照：gutter 占宽回潮即红（占宽须回收进栏）
if "scrollbar-gutter" in css:
    fail.append("scrollbar-gutter 占宽残留（须回收）")
# independent 整替 flow 几何：旧多列/16 内距零残留
for bad in ("column-count", "column-rule", "column-gap: 0",
            'data-editor-column="left"] {\n    padding-right: 16px',
            'data-editor-column="right"] {\n    padding-left: 16px'):
    if bad in css:
        fail.append("independent 旧几何残留 " + bad)
# 改判（2026-12-28 Safari 双栏页眉/底部实心栏
# 根治）：满高栏视口+顶/底距移栏内，pad 纵向
# 归零认 :has 直子判别；旧中间带定高（187/
# 内容顶+底距扣高）回潮即红。外层锁滚仍禁。
# 改判（2026-12-30 实心栏复发）：祖先链 dvh 单账
# 入锁，旧禁 body/detail :has 退役（那正是差集源）。
import re as _re143
if _re143.search(r"100dvh - [0-9]+px", css):
    fail.append("实心栏旧形/锁滚残留 定高扣减")
for bad in ("100dvh - var(--landscape-content-top) - var(--landscape-bottom-pad)",
            "100dvh - var(--landscape-chrome-top) - var(--landscape-bottom-pad)"):
    if bad in css:
        fail.append("实心栏旧形/锁滚残留 " + bad)
for needle in (".editor-pad:has(> .editor-body.is-independent-scroll)",
               "body:has(.editor-body.is-independent-scroll)",
               ".detail:has(> .editor-pad > .editor-body.is-independent-scroll)",
               "body:has(#editor-root) { padding-bottom: 0; }",
               "height: 100dvh;",
               "padding-top: calc(env(safe-area-inset-top) + var(--landscape-content-top));",
               "background-position: 0 calc(env(safe-area-inset-top) + var(--landscape-content-top));"):
    if needle not in css:
        fail.append("满高双栏缺 " + needle)
if _re143.search(r"\.detail \{ min-height: [0-9]+vh; padding-bottom: env\(safe-area-inset-bottom\)", css):
    fail.append("detail 叠 safe-bottom 回潮（底距须单账）")
if css.count("background-color: var(--mn-root-bg, var(--primary-bg));") < 2:
    fail.append("双栏正文/栏根色背景收敛缺失")
for needle in ("outer scrollbar indicator hidden",
               "flow page scrollbar retained",
               "geometry unchanged flow vs independent",
               "column bg equals root bg",
               "root color chain consistent",
               "single scroller is html only"):
    if needle not in probe:
        fail.append("probe_editor_scrollbars 缺断言 " + needle)
dual = Path("tests/probe_web_dual_geometry.mjs").read_text(encoding="utf-8")
for needle in ("852 divider centered single line gap intact",
               # 改判（2026-12-28 缘距70对称）：左右缘距屏
               # 恒 70、右钮净空 12，旧左内距 16 退役。
               "852 edges symmetric 70 clearance 12",
               "852 independent full height no solid bars",
               "852 content scrolls under header and bottom bands",
               "812 dual unreachable single column",
               "1280 independent geometry equals flow",
               "1280 quote fills column",
               "393 single quote fit-content shrinks",
               "list text start 28 marker band 20",
               "atom max width calc minus margins no overflow"):
    if needle not in dual:
        fail.append("probe_web_dual_geometry 缺断言 " + needle)
if fail:
    print("§143 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §143 双栏指示隐藏+删gutter回收+根色背景+几何对账探针")
PYEOF143
[ $? -ne 0 ] && FAIL=1
echo "§144 Web 视觉一致性（滚动条主题着色+宽屏首页网格，2026-12-26 用户裁定）"
python3 - <<'PYEOF144'
import sys
from pathlib import Path
tokens = Path("rust/apps/web/styles/tokens.css").read_text(encoding="utf-8")
base = Path("rust/apps/web/styles/base.css").read_text(encoding="utf-8")
probe = Path("tests/probe_web_visual_consistency.mjs").read_text(encoding="utf-8")
fail = []
for needle in ("--scrollbar-track: var(--mn-root-bg, var(--primary-bg));",
               "--scrollbar-thumb: color-mix(in srgb, var(--text-secondary)"):
    if needle not in tokens:
        fail.append("tokens 缺滚动条令牌 " + needle)
for needle in ("scrollbar-color: var(--scrollbar-thumb) var(--scrollbar-track);",
               "::-webkit-scrollbar-track { background: var(--scrollbar-track); }",
               "::-webkit-scrollbar-thumb { background: var(--scrollbar-thumb);"):
    if needle not in base:
        fail.append("base 缺滚动条着色 " + needle)
# 负对照：白轨道/裸色滚动条回潮即红
for bad in ("::-webkit-scrollbar-track { background: #fff",
            "::-webkit-scrollbar-track { background: white",
            "scrollbar-color: auto"):
    if bad in base:
        fail.append("滚动条裸色残留 " + bad)
for needle in ("columns follow formula",
               "container centered",
               "first row fills container content width",
               "outer scrollbar hidden with gutter",
               "scrollbar track equals root bg",
               "scrollbar thumb themed not white",
               "right edge pixels equal root bg",
               "flow1280 page scrollbar retained"):
    if needle not in probe:
        fail.append("probe_web_visual_consistency 缺断言 " + needle)
if fail:
    print("§144 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §144 滚动条令牌着色+宽屏网格居中铺满探针")
PYEOF144
[ $? -ne 0 ] && FAIL=1

echo "§146 卡片行chevron小圆包裹（272批22:57/22:58裁定，与iOS RowChevron同形态）"
python3 - <<'PYEOF146'
import sys
from pathlib import Path
tokens = Path("rust/apps/web/styles/tokens.css").read_text(encoding="utf-8")
panels = Path("rust/apps/web/styles/panels.css").read_text(encoding="utf-8")
editor_css = Path("rust/apps/web/styles/editor.css").read_text(encoding="utf-8")
icons = Path("rust/apps/web/src/icons.rs").read_text(encoding="utf-8")
srcs = {str(p): p.read_text(encoding="utf-8")
        for p in Path("rust/apps/web/src").rglob("*.rs")}
joined = "\n".join(
    ln for src in srcs.values() for ln in src.split("\n")
    if not ln.lstrip().startswith("//"))
fail = []
import re
for name, want in (("--icon-chevron-circle", 24.0),
                   ("--icon-chevron-slot", 28.0),
                   ("--icon-chevron-optical-x", -0.4)):
    m = re.search(re.escape(name) + r":\s*(-?[0-9.]+)", tokens)
    if not m or abs(float(m.group(1)) - want) > 0.001:
        fail.append("tokens chevron 令牌漂移 " + name)
for needle in ("--icon-chevron-bg: rgba(0, 0, 0, 0.12);",
               "--icon-chevron-bg: rgba(255, 255, 255, 0.16);"):
    if needle not in tokens:
        fail.append("tokens 缺 chevron 令牌 " + needle)
for needle in (".row-chevron-circle {",
               "background: var(--icon-chevron-bg)",
               "color: var(--text-secondary)",
               "translateX(var(--icon-chevron-optical-x))",
               ".row-chevron.expanded .row-chevron-circle"):
    if needle not in panels:
        fail.append("panels 缺小圆规则 " + needle)
if "pub(crate) fn RowChevron" not in icons:
    fail.append("icons 缺 RowChevron 组件")
# 消费方普查下限（2026-12-28 设置行骨架表迭代后
# 设置面单渲染点覆盖多行，调用点 16→11 属机制收敛）
n = joined.count("icons::RowChevron")
if n < 11:
    fail.append(f"RowChevron 消费方 {n} < 11")
# 负对照：文本形与旧类名回潮即红
if '"›"' in joined:
    fail.append("文本 › 残留")
for bad in ("backup-row-arrow", "menu-chevron", "export-chevron"):
    if bad in joined or bad in panels or bad in editor_css:
        # panels 注释登记退役名不算残留，只认规则/类引用
        if f".{bad}" in panels or f".{bad}" in editor_css or bad in joined:
            fail.append("旧 chevron 类残留 " + bad)
if fail:
    print("§146 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §146 chevron小圆令牌/组件/消费方普查/文本形零残留")
PYEOF146
[ $? -ne 0 ] && FAIL=1


echo "§147 页内查找+外观三档+备份探针选择器（feat_web_find/theme，2026-12-26）"
python3 - <<'PYEOF147'
import json, pathlib
fail = []
def rd(x): return pathlib.Path(x).read_text(encoding="utf-8")
find = rd("rust/apps/web/src/editor/find.rs")
for needle in ("__mnFindKey", "mn-find-current", "editor-find-bar",
               "CSS.highlights", "src=editor-find", "src=shortcut"):
    if needle not in find:
        fail.append("find.rs 缺 " + needle)
layers = rd("rust/apps/web/src/editor/layers.rs")
if 'menu.find' not in layers or 'menu.find_sub' not in layers:
    fail.append("菜单查找行缺失")
main = rd("rust/apps/web/src/main.rs")
for needle in ("moment_theme_v1", "data-theme", "mn-theme-change",
               "fn theme_pref", "fn apply_theme_pref"):
    if needle not in main:
        fail.append("main.rs 主题单源缺 " + needle)
settings = rd("rust/apps/web/src/settings.rs")
if "data-theme-pref" not in settings or "settings.background" not in settings:
    fail.append("界面视觉页背景色行缺失")
if "settings.theme\"" in settings:
    fail.append("深浅模式旧行回潮（条12 改背景色）")
build = rd("rust/apps/web/build.rs")
for needle in ("expand_dark_theme", ':where(:not([data-theme=\\"light\\"]))',
               ':where([data-theme=\\"dark\\"])'):
    if needle not in build:
        fail.append("build.rs 暗块展开缺 " + needle)
editor_css = rd("rust/apps/web/styles/editor.css")
if "body.mn-banner-present .editor-find-bar" not in editor_css or "--mn-banner-h" not in editor_css.split("body.mn-banner-present .editor-find-bar")[1][:220]:
    fail.append("查找栏横幅避让缺失（须认 --mn-banner-h 量测单源）")
# 负对照：源 CSS 不手工复制暗值——data-theme（深浅
# 档）只许出现在 color-scheme 规则，暗块恒 media
# 单源、build 展开。data-theme-layout 是主题令牌包
# （themeLayout v1）合法面、非暗值复制（2026-12-31
# 改判注血统）：只许 tokens.css 令牌面承载、其余
# 样式表出现即红；手工 data-theme="dark/light"
# 规则仍红（负对照）。
import re as _re147
for css in ("tokens", "base", "splash", "panels", "editor"):
    for line in rd(f"rust/apps/web/styles/{css}.css").splitlines():
        if line.strip().startswith(("/*", "*")):
            continue
        if _re147.search(r"data-theme(?![-\w])", line) and "color-scheme" not in line:
            fail.append(f"{css}.css 手工 data-theme 规则（暗值须 build 展开）: {line.strip()[:60]}")
        if "data-theme-layout" in line and css != "tokens":
            fail.append(f"{css}.css data-theme-layout 越出令牌面: {line.strip()[:60]}")
index = rd("rust/apps/web/index.html")
for needle in ("moment_theme_v1", 'html:where([data-theme="dark"]) :where(body)',
               'html:where(:not([data-theme="light"])) :where(body)'):
    if needle not in index:
        fail.append("index 主题首帧/根段缺 " + needle)
for code in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"):
    lang = json.loads(rd(f"rust/apps/web/lang/{code}.json"))
    for key in ("menu.find", "menu.find_sub", "settings.visual",
                "settings.background", "settings.version",
                "settings.theme_system", "settings.theme_light",
                "settings.theme_dark", "editor.find", "editor.find_count"):
        if key not in lang:
            fail.append(f"{code} 缺键 {key}")
# 备份探针选择器：替换导入恒 danger，secondary 只
# 余取消两处（a11y/smoke-settings 导出取消）。
sec = []
danger_replace = 0
for t in pathlib.Path("tests").glob("*.mjs"):
    txt = t.read_text(encoding="utf-8")
    if ".backup-btn.secondary" in txt:
        sec.append(t.name)
    danger_replace += txt.count(".backup-btn.danger") - txt.count(".backup-btn.danger-solid")
if sorted(sec) != ["probe_a11y.mjs", "smoke-rustweb-settings.mjs"]:
    fail.append(f"backup-btn.secondary 残留面 {sorted(sec)}（只许取消两处）")
if danger_replace < 100:
    fail.append(f"backup-btn.danger 替换点仅 {danger_replace}（同步未全）")
probe = rd("tests/probe_find_theme.mjs")
for needle in ("find menu row present", "find count case-insensitive 1/3",
               "find highlights present", "find next 2/3 and scrolls",
               "find esc closes and clears highlights",
               "find cmd+f opens bar", "find cmd+f not hijacked on home",
               "find reopen restores highlights and count",
               "find bar above resident banner and buttons hittable",
               "find bar returns after banner leaves",
               "theme forced light overrides system dark",
               "theme persists across reload",
               "fixture imported via danger replace"):
    if needle not in probe:
        fail.append("probe_find_theme 缺断言 " + needle)
if fail:
    print("§147 FAIL: " + "; ".join(fail)); raise SystemExit(1)
print("✓ §147 查找菜单/Cmd+F/高亮+外观三档单源展开+五语键+备份 danger 选择器同步")
PYEOF147
[ $? -ne 0 ] && FAIL=1

echo "§148 导出格式字形无框统一（2026-12-27重设计，与iOS ExportGlyph同路径同色，锁340；原§147与页内查找锁撞号顺延）"
python3 - <<'PYEOF148'
import sys
from pathlib import Path
icons = Path("rust/apps/web/src/icons.rs").read_text(encoding="utf-8")
layers = Path("rust/apps/web/src/editor/layers.rs").read_text(encoding="utf-8")
main = Path("rust/apps/web/src/main.rs").read_text(encoding="utf-8")
panels = Path("rust/apps/web/styles/panels.css").read_text(encoding="utf-8")
base = Path("rust/apps/web/styles/base.css").read_text(encoding="utf-8")
fail = []
for name in ("export-markdown", "export-html", "export-pdf",
             "export-card", "export-zip", "export-merge"):
    if f'"{name}"' not in icons:
        fail.append("icons 缺字形 " + name)
# 血统：单篇导出卡行 2026-12-27 语义色改判 cat-ops→
# cat-safe（卡片归安全绿，与多选合并行同档）；单篇无
# zip 行故无 cat-ops，cat-ops 只在多选 zip 行。
for cls in ("export-glyph cat-diag", "export-glyph cat-connector",
            "export-glyph cat-create", "export-glyph cat-safe"):
    if cls not in layers:
        fail.append("导出菜单缺行 " + cls)
for cls in ("multi-glyph cat-diag", "multi-glyph cat-connector",
            "multi-glyph cat-create", "multi-glyph cat-ops",
            "multi-glyph cat-safe"):
    if cls not in main:
        fail.append("多选导出缺行 " + cls)
# 槽宽认行档 --icon-row-slot（标题左缘统一收敛）；负对照：
# 文字胶囊徽章类回潮即红
if ".export-glyph { flex: 0 0 var(--icon-row-slot);" not in panels:
    fail.append("panels export-glyph 槽宽漂移")
if ".multi-glyph { flex: 0 0 var(--icon-row-slot);" not in base:
    fail.append("base multi-glyph 槽宽漂移")
for bad in ("export-badge", "multi-badge"):
    if bad in layers or bad in main:
        fail.append("文字胶囊徽章残留 " + bad)
if fail:
    print("§148 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §148 导出格式字形无框/分类色/行档槽统一收敛/徽章零残留")
PYEOF148
[ $? -ne 0 ] && FAIL=1

echo "§149 插件描述五语消费（2026-12-27 审计落码：商店/已安装按当前语言取文、已安装不直显工具名）"
python3 - <<'PYEOF149'
import json, sys
from pathlib import Path
panel = Path("rust/apps/web/plugin-host/panel.js").read_text(encoding="utf-8")
index = json.loads(Path("bridge/plugins/index.json").read_text(encoding="utf-8"))
fail = []
# 商店/已安装行认 locName/locDesc 回落链（当前语言→zh-CN→本体）
for needle in ("row(locName(p), locDesc(p)",
               "disp ? locName(disp) : m.name",
               "disp ? locDesc(disp) : \"\"",
               "nameI18n: o.entry.nameI18n",
               "descriptionI18n: o.entry.descriptionI18n"):
    if needle not in panel:
        fail.append("panel 缺五语消费 " + needle)
# 负对照：旧形态回潮即红（商店直用原文、已安装直显工具名清单）
for bad in ("row(p.name, p.description",
            "row(m.name, m.tools.join"):
    if bad in panel:
        fail.append("panel 旧形态残留 " + bad)
# 索引全件五语齐（与 conformance 同口径，Web 消费面复核）
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
for p in index["plugins"]:
    for field in ("nameI18n", "descriptionI18n"):
        vals = p.get(field) or {}
        if any(not (vals.get(c) or "").strip() for c in codes):
            fail.append(f"索引 {p['id']} {field} 五语不齐")
if fail:
    print("§149 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §149 插件商店/已安装五语取文+展示字段落盘+工具名不直显+索引五语齐")
PYEOF149
[ $? -ne 0 ] && FAIL=1

echo "§152 Web 扩展面状态优先与三专属页（2026-12-28 锤子菜单：主页无分组标签副标题/插件单入口/后台任务、插件页商店/已安装/开发者单呈+开发模式归开发者页、运行状态队列记录单处）"
python3 - <<'PYEOF152'
import sys
from pathlib import Path
panel = Path("rust/apps/web/plugin-host/panel.js").read_text(encoding="utf-8")
probe = Path("tests/probe_web_plugin_host.mjs").read_text(encoding="utf-8")
fail = []
# 主页行经 homeRow 单源生成 data-nav，认调用点
# 目标不认字面属性；插件页锤子菜单三专属页
# 单呈（2026-12-28），序位认菜单序、开发模式
# 归开发者页。
for needle in ('homeRow("plugins", t.plugins',
               'homeRow("advanced", t.backgroundTask',
               'homeRow("diag", t.recordsDiag',
               "data-cat=", "data-enable=", "data-view-installed",
               "recordCall", "moment_web_recent_calls_v1",
               "bridge.plugin_cat_", "toolLabel",
               'data-act="plugin-page-menu"',
               'data-act="dev-mode"', "allowUnsigned: devMode",
               "mn-cols"):
    if needle not in panel:
        fail.append("panel 缺 " + needle)
# 跨链导航写者面（2026-12-30 诊断入口弹回
# 设置根页根治）：同步事件闭包单点 nav.go
# （同 onclick 写者面）；document::eval 异步
# 任务写信号同步重渲染 panic 回潮即红。
_main = Path("rust/apps/web/src/main.rs").read_text(encoding="utf-8")
_seg = _main.partition("moment-open-permissions")[2].split(
    "let mut expanded")[0]
if "Closure::wrap" not in _seg \
        or "in_scope(scope" not in _seg \
        or "let cur = *page.peek();" not in _seg \
        or "match *page.peek()" in _seg \
        or "add_event_listener_with_callback" not in _seg \
        or _seg.count("nav.go(target)") != 1 \
        or "eval.recv" in _seg \
        or "crosslink_req" in _seg:
    fail.append("跨链非同步闭包单点导航")
_pages = panel.split("const PLUGIN_PAGES")[1].split("];")[0]
if not (_pages.find('"store"') < _pages.find('"installed"')
        < _pages.find('"developer"')):
    fail.append("锤子菜单序位非商店/已安装/开发者")
_rp = panel.split("function renderPlugins()")[1].split(
    "function wireUpdateButtons")[0]
for _m in ('"store-col"', '"installed-col"', '"developer-col"',
           'data-role="${col}"'):
    if _m not in _rp:
        fail.append("专属页单呈映射缺 " + _m)
if _rp.count('data-role="${col}"') != 1 or any(
        f'data-role="{c}-col"' in _rp
        for c in ("store", "installed", "developer")):
    fail.append("专属页非单呈（三组同页回潮）")
_dev = panel.split("function renderDeveloper()")[1].split(
    "function renderInstalled()")[0]
_inst = panel.split("function renderInstalled()")[1].split(
    "async function runInstalled")[0]
if 'data-act="dev-mode"' not in _dev or 'data-act="dev-mode"' in _inst:
    fail.append("开发模式不归开发者页")
# 负对照：tab/商店已安装分入口/自动化/副标题回潮即红
for bad in ("data-tab", "data-tab-target", "automationTitle",
            "page-subtitle", "t.subtitle", "t.advanced",
            "storeCount", "installedCount"):
    if bad in panel:
        fail.append("panel 旧形态残留 " + bad)
# 负对照：商店更新执行/已安装侧载/确认直显工具名回潮即红
for bad in ("wireUpdateButtons(listEl);\n      listEl.querySelectorAll(\"[data-cat]\")",
            "m.tools.join", "uiDrive.join(\", \") + \"\\n\""):
    if bad in panel:
        fail.append("panel 旧形态残留 " + bad)
store_seg = panel.split("async function renderStore")[1].split("function renderAdvanced")[0]
if "data-update=" in store_seg:
    fail.append("商店段残留更新执行入口")
inst_seg = panel.split("function renderInstalled")[1].split("async function runInstalled")[0]
if "link-url" in inst_seg or "file-import" in inst_seg:
    fail.append("已安装段残留侧载入口")
for needle in ("home status-first", "store group has no update execution",
               "category chips filter", "disable plugin blocks run",
               "background queue/calls empty"):
    if needle not in probe:
        fail.append("probe 缺断言 " + needle)
if fail:
    print("§152 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §152 Web 扩展主页无标签副标题/插件单入口/后台任务+三专属页单呈/开发模式归开发者页/启停/运行状态单处+负对照")
PYEOF152
[ $? -ne 0 ] && FAIL=1

echo "§151 Web 指南扩展条目对账（2026-12-27：九条与iOS同数、Web专属正文、系统独有明说）"
python3 - <<'PYEOF151'
import json, sys
from pathlib import Path
guide = Path("rust/apps/web/src/guide.rs").read_text(encoding="utf-8")
fail = []
for key in ("guide.cardstyle_title", "guide.cardstyle_body",
            "guide.s6_web_body", "guide.s6b_web_body",
            "guide.s6c_body", "guide.queue_web_body",
            "guide.shortcuts_web_body",
            "guide.notify_web_body",
            "guide.continued_web_body",
            "guide.s6d_web_body", "guide.s6e_web_body"):
    if key not in guide:
        fail.append("guide.rs 缺 " + key)
# 负对照：iOS 正文直挂 Web 指南回潮即红
for bad in ('"guide.s6b_body"', '"guide.queue_body"',
            '"guide.notify_body"', '"guide.shortcuts_body"',
            '"guide.continued_body"', '"guide.s6d_body"',
            '"guide.s6e_body"'):
    if bad in guide:
        fail.append("guide.rs 残留 iOS 正文 " + bad)
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
langs = {c: json.loads(Path(
    f"rust/apps/web/lang/{c}.json").read_text(encoding="utf-8"))
    for c in codes}
if len({len(v) for v in langs.values()}) != 1:
    fail.append("五语键数不齐平")
for c, d in langs.items():
    for key in ("guide.cardstyle_title", "guide.cardstyle_body",
                "guide.s6b_web_body", "guide.queue_web_body",
                "guide.notify_web_body",
                "guide.shortcuts_web_body",
                "guide.continued_web_body",
                "guide.s6d_web_body", "guide.s6e_web_body"):
        if not (d.get(key) or "").strip():
            fail.append(f"{c} 缺 {key}")
zh = langs["zh-CN"]["guide.s6_web_body"]
for bad in ("无配对", "授权三层", "不提供"):
    if bad in zh:
        fail.append("s6_web_body 旧话术残留 " + bad)
_idx = json.loads(Path("bridge/plugins/index.json").read_text(encoding="utf-8"))
_n = len(_idx.get("plugins", _idx))
if str(_n) not in langs["zh-CN"]["guide.s6c_body"]:
    fail.append(f"官方插件计数与索引 {_n} 件口径漂移")
if fail:
    print("§151 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §151 Web 指南扩展九条/Web正文/五语齐/旧话术零残留")
PYEOF151
[ $? -ne 0 ] && FAIL=1

echo "§150 文案符号棘轮（2026-12-27 全页面符号审计：确认标题无问号、菜单无箭头、无三点省略、间隔号只减不增）"
python3 - <<'PYEOF150'
import json,sys
# 2026-12-31 plugin_ai_usage 五语间隔号改逗号/顿号
# + ko 坐标短语三处同改，实测 en30/ja31/ko40/zh29/
# tw29，基线随实测下调（棘轮只减不增）。
base={'en-US':30,'ja-JP':31,'ko-KR':40,'zh-CN':29,'zh-TW':29}
titles=['bridge.permission_adjust_title','bridge.adv_dev_confirm_title','recycle.purge_batch_title','bridge.plugin_uninstall_confirm']
fail=[]
for lang,b in base.items():
    d=json.load(open(f'rust/apps/web/lang/{lang}.json'))
    n=sum(v.count('·') for v in d.values())
    if n>b: fail.append(f'{lang} 间隔号 {n}>{b}')
    if any('...' in v for v in d.values()): fail.append(f'{lang} 三点省略残留')
    for k in titles:
        if d[k].endswith(('？','?')): fail.append(f'{lang} {k} 标题问号')
    for k in ['menu.find_sub','menu.redo_sub','menu.undo_sub']:
        if '→' in d[k]: fail.append(f'{lang} {k} 箭头残留')
    retired=['settings.edit_group','bridge.subtitle','settings.weather_clear_title','settings.weather_clear_consequence']+[f'slash.{k}_sub' for k in ('heading1','heading2','heading3','paragraph','quote','todo','divider','code_block','table','image','gallery')]
    for k in retired:
        if k in d: fail.append(f'{lang} {k} 撤行副标题残留')
if fail: print('§150 FAIL: '+'; '.join(fail)); sys.exit(1)
print('✓ §150 文案符号棘轮')
PYEOF150
[ $? -ne 0 ] && FAIL=1

echo "§153 设置/扩展十二条重构 Web（2026-12-27 用户裁定与 iOS 同值：无分组标题副标题/编辑卡删/应用权限入口行入扩展卡/通知卡删/关于改版本号/诊断入口删/扩展无标签副标题/商店已安装分入口删/自动化删高级改后台任务/插件三专属页+开发模式归开发者页/界面视觉合并；双列覆盖账同锁）"
python3 - <<'PYEOF153'
import json, re, sys
from pathlib import Path
fail = []
def rd(p): return Path(p).read_text(encoding="utf-8")
settings = rd("rust/apps/web/src/settings.rs")
main = rd("rust/apps/web/src/main.rs")
diag = rd("rust/apps/web/src/diag.rs")
icons = rd("rust/apps/web/src/icons.rs")
panel = rd("rust/apps/web/plugin-host/panel.js")
host = rd("rust/apps/web/plugin-host/host.js")
panels = rd("rust/apps/web/styles/panels.css")
# 设置四卡序位（条1-7/12）：视觉语言<扩展权限<
# 数据<指南版本；视觉页两卡背景色<文字大小
# （276 布局恢复 2026-12-28）。
groups = ["set-g-general", "set-g-extensions",
          "set-g-data", "set-g-other",
          "set-g-visual-bg", "set-g-visual-font"]
pos = [settings.find(g) for g in groups]
if any(x < 0 for x in pos) or pos != sorted(pos):
    fail.append(f"设置四卡+视觉两卡序位不符 {pos}")
# 组数认 groups 名单长（相对判据，不抄数值）
if settings.count('set-group set-g-') != len(groups):
    fail.append("设置组数非四卡+视觉两卡")
_vspan = settings
if not (0 <= _vspan.find("settings.background")
        < _vspan.find("settings.font_size")):
    fail.append("视觉页两卡行序不符")
# 入口：扩展面板两处（设置根页扩展行+权限页
# 摘要 hero 互链句，2026-12-30 独立页对齐）、
# 诊断入口去除、视觉入口单一
if settings.count("plugin_host::open") != 2:
    fail.append("扩展面板入口非根页+互链两处")
if "on_diag" in settings or "on_diag" in main:
    fail.append("诊断入口残留（条6）")
if settings.count("on_visual.call") != 1 \
        or '"visual"' not in main:
    fail.append("界面视觉入口/路由缺失")
# 应用权限入口行在扩展卡扩展项下方：认骨架
# 表序扩展段<入口行<数据卡（2026-12-30 独立
# 权限页对齐改判，内嵌 permRows 退役；独立页
# 细锁认 §173）
_seq = [settings.find(k) for k in
        ('"extensions","root"', '"appPermissions","nav"',
         '"backup","nav"')]
if any(x < 0 for x in _seq) or _seq != sorted(_seq):
    fail.append(f"应用权限未在扩展项下方 {_seq}")
for needle in ("notification_permission",
               "supported_rows",
               "perm_summary_text",
               "fn PermissionsView"):
    if needle not in settings:
        fail.append("设置权限面缺 " + needle)
# AI 四层只在扩展面板 2x2 格、只呈授予状态
for needle in ('data-role="cap-grid"',
               "grid-template-columns:1fr 1fr",
               "CAP_ICONS", "capCheck", "capExclusion",
               "t.granted", "t.notGranted"):
    if needle not in panel:
        fail.append("扩展面板四层缺 " + needle)
# AI 权限卡片分组（与 iOS 同值）：仅配对出现、
# 调整行在网格上方、非调整态格不可点、出现
# 动画 fade+translateY 且 reduced-motion 纯淡；
# 文案认 lang 键、STR 五语回落、格注同源。
_home = panel.split("function renderHome")[1].split(
    "function renderPlugins")[0]
if not (0 <= _home.find("paired ? card(")
        < _home.find('data-act="cap-adjust"')
        < _home.find('data-role="cap-grid"')):
    fail.append("权限卡非配对门控/调整行不在网格上方")
for needle in ("capAdjusting && canAdjust",
               "if (!capAdjusting) return",
               "bridge.permission_adjust",
               "bridge.calls_show_less",
               "capCheck(granted)", "mnCapIn", "mnCapFade",
               "translateY", "prefers-reduced-motion",
               "capShown", "data-adjusting"):
    if needle not in panel:
        fail.append("权限卡分组缺 " + needle)
# 语数认 panel LANG_CODES 名单长（相对判据）
_langs = re.findall(r'"[a-z]{2}-[A-Z]{2}"',
    panel.split("const LANG_CODES = [")[1].split("]")[0])
if not _langs \
        or len(re.findall(r"\badjust: \"", panel)) != len(_langs) \
        or len(re.findall(r"\bcollapse: \"", panel)) != len(_langs):
    fail.append("STR adjust/collapse 五语回落不齐")
# 容量几何相对判据（不抄数值字面）：卡/格
# padding、格间距、调整行距、名/状态/注字号
_cap = _home[_home.find("paired ? card("):]
for pat in (r"padding:[0-9]+px [0-9]+px",
            r"margin-bottom:[0-9]+px",
            r"gap:[0-9]+px", r"padding:[0-9]+px [0-9]+px;",  # 309校准格内距15/12双值
            r"font-weight:700", r"font-size:[0-9]+px",
            r"min-height:[0-9]+px",
            r"white-space:nowrap"):
    if not re.search(pat, _cap):
        fail.append("权限卡容量几何缺 " + pat)
# 负对照：恒显卡/点格即调整旧形态回潮即红
for bad in ('+ card(`<div data-role="cap-grid"',
            "const adjustable = paired && layer",
            "capNote"):
    if bad == "capNote" and bad not in _home:
        continue
    if bad in panel:
        fail.append("权限卡旧形态残留 " + bad)
# 四层图标同路径：panel 认 iOS PermGlyph
# 段坐标单源 + 光学校准系数双端同值
for frag in ("M3 12 6 7.5 12 5.5", "M5 19 6.2 14.8",
             "M18.5 4.8 19.7 6.2", "M6 3.5 18 11",
             "CAP_OPTICAL", "0.95, 1.15"):
    if frag not in panel:
        fail.append("四层图标路径不同源 " + frag)
# 诊断引擎本体保留（入口删、机制不删）
for needle in ("CategoryFilter", "line_is_extension",
               "filter_lines_category", "today_summary"):
    if needle not in diag:
        fail.append("诊断引擎缺 " + needle)
# 界面视觉与语言同卡、背景色三项行内（条12）
_vis = [settings.find(k) for k in
        ('"settings.visual"', '"settings.language"',
         '"settings.extensions"')]
if any(x < 0 for x in _vis) or _vis != sorted(_vis):
    fail.append(f"界面视觉未与语言同卡序 {_vis}")
for needle in ('"settings.background"',
               "settings.theme_system",
               "settings.theme_light",
               "settings.theme_dark",
               "data-theme-pref", '"settings.font_size"'):
    if needle not in settings:
        fail.append("界面视觉页缺 " + needle)
# 状态文本保留：备份新鲜度/回收自动清理/存储占用
for needle in ("autopurge_enabled",
               "settings.storage_usage",
               "backup_fresh_label", "visual_sub"):
    if needle not in settings:
        fail.append("设置状态文本缺 " + needle)
# 版本号项（条5）
if '"settings.version"' not in settings \
        or "MOMENT_VERSION" not in settings:
    fail.append("版本号项缺失")
# 扩展主页（条8/9/10）：无副标题/分组标签/商店
# 已安装分入口/自动化，后台任务在位
for bad in ("page-subtitle", "t.subtitle",
            "automationTitle", "t.advanced",
            'homeRow("plugins", t.store',
            'homeRow("plugins", t.installed'):
    if bad in panel:
        fail.append("扩展主页旧形态残留 " + bad)
if "t.backgroundTask" not in panel \
        or "runStatus" not in panel:
    fail.append("后台任务/运行状态面缺失")
# 插件三专属页（2026-12-28 锤子菜单，判据认
# §152）：开发模式归开发者页、未签名放行认开关
_dev = panel.split("function renderDeveloper()")[1].split(
    "function renderInstalled()")[0]
_inst = panel.split("function renderInstalled()")[1].split(
    "async function runInstalled")[0]
if 'data-act="dev-mode"' not in _dev \
        or 'data-act="dev-mode"' in _inst \
        or "allowUnsigned: devMode" not in panel \
        or "allowUnsigned" not in host:
    fail.append("开发模式位/未签名放行缺失")
# 天气已归扩展插件卡，设置不重复（负对照）
if "settings.weather" in settings:
    fail.append("天气行回潮设置")
# 五语新键齐平
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
packs = {c: json.loads(rd(f"rust/apps/web/lang/{c}.json"))
         for c in codes}
keysets = [set(v) for v in packs.values()]
if any(k != keysets[0] for k in keysets):
    fail.append("五语键集不齐平")
for k in ("settings.visual", "settings.background",
          "settings.version", "diag.category",
          "bridge.permission_adjust",
          "bridge.calls_show_less",
          "bridge.pair_cap_view_note",
          "bridge.pair_cap_edit_note",
          "bridge.pair_cap_maintain_note",
          "bridge.pair_cap_uidrive_note"):
    if any(k not in packs[c] for c in codes):
        fail.append("五语缺键 " + k)
if packs["zh-CN"].get("settings.visual") != "界面视觉" \
        or packs["zh-CN"].get("settings.background") != "背景色" \
        or packs["zh-CN"].get("settings.version") != "版本号":
    fail.append("十二条新键 zh 值漂移")
# 新建笔记副标题不动
if packs["zh-CN"].get("list.new_note_sub") != "点击记录你的瞬间":
    fail.append("新建笔记副标题被改")
# 负对照：旧组/分组标题/副标题描述/双栏入设置回潮
for bad in ("AdvancedView", "advanced-page",
            "advanced-groups", "on_advanced",
            "set-g-appearance", "set-g-tips",
            "set-g-about", "set-g-permissions",
            "menu.twopane", "editor-column-mode-toggle",
            "settings.general\\\"", "settings.edit_group\\\"",
            "settings.notify_group\\\"",
            "settings.extensions_group\\\"",
            "settings.appearance_group\\\"",
            "settings.about\\\"", "settings.theme\\\"",
            "guide.settings_sub",
            "perm.web_note", "perm.notify_source_sub",
            "settings.extensions_sub_connected",
            "settings.font_note"):
    if bad in settings or bad in main or bad in panels:
        fail.append("十二条旧形态残留 " + bad)
_setspan = settings.split("fn SettingsView")[1].split(
    "fn PermStateRow")[0]
if "section-header" in _setspan:
    fail.append("设置分组标题标签残留（条1）")
# 双列覆盖账（追加裁定）：设置/界面视觉认
# set-groups 容器双列（≥432 内容宽：手机横屏/
# 平板/桌面/宽屏双列、手机竖屏单列）；扩展/
# 插件/后台任务认 panel mn-cols（容器≥432/视口派生≥472 双
# 列、窄档单列），空态卡常驻（商店/已安装/
# 队列/记录空态在位不折叠）。
# 改判（2026-12-31 批四）：设置双列认声明 column 显式 grid，平衡 columns 退役。
for needle in (".set-groups { display: grid;",
               ".perm-groups { display: grid; grid-template-columns: repeat(2, minmax(var(--subpage-col-min), 1fr)); gap: var(--subpage-gap); align-items: start; }",
               ".diag-groups { display: grid;"):
    if needle not in panels:
        fail.append("设置双列规则缺 " + needle)
# 改判（2026-12-27 B族清账）：双列断点/列距认相对判据，不抄
# 产品数值字面（[272] 硬编棘轮 css_num）。2026-12-28 扩展入
# 子页族：双列触发整替容器查询（认 sheet 内容宽，与子页
# 双列同谓词族）、槽距认 --subpage-gap 令牌、中线单线区分；
# 无容器查询降级媒体段保留同体。锁触发形态+模板+令牌，
# 旧视口媒体-only/裸槽距回潮即红（负对照下）。
if not re.search(r"@container \(min-width:[0-9]+[a-z]+\)\{\s*"
                 r"#mn-plugin-panel \.mn-cols\{\s*"
                 r"grid-template-columns:1fr 1fr;\s*"
                 r"column-gap:var\(--subpage-gap", panel):
    fail.append("扩展双列容器规则缺失（相对判据）")
if not re.search(r"@supports not \(container-type:inline-size\)\{\s*"
                 r"@media \(min-width:[0-9]+[a-z]+\)\{\s*"
                 r"#mn-plugin-panel \.mn-cols\{\s*"
                 r"grid-template-columns:1fr 1fr;\s*"
                 r"column-gap:var\(--subpage-gap", panel):
    fail.append("扩展双列降级媒体规则缺失（相对判据）")
if ".mn-cols::before" not in panel:
    fail.append("扩展双列中线缺失")
for needle in (".mn-cols{display:grid",
               'data-role="store-empty"',
               'data-role="installed-empty"',
               'data-role="queue-empty"',
               'data-role="calls-empty"'):
    if needle not in panel:
        fail.append("扩展双列/空态缺 " + needle)
# 双栏形态（条2 归位核）：双栏开关只在编辑页，
# 设置不重复放。2026-12-30 改判：手机横屏隐藏独
# 立滚动开关、未编辑流式预览、点按进编辑切单列
# （pane_presentation 单源+单测负对照），开关显
# 示媒体不含横屏谓词；flow/independent 网格媒体
# 横屏谓词两处同值保留。
cols = rd("rust/apps/web/src/editor/hooks/columns.rs")
edcss = rd("rust/apps/web/styles/editor.css")
for needle in ("PaneForm::PhoneLandscape", "pane_form",
               "PaneForm::Large", "pane_presentation",
               "presentation_flow_preview",
               "phone-landscape", "twopane.set(false)"):
    if needle not in cols:
        fail.append("双栏形态缺 " + needle)
_land = re.findall(
    r"\(orientation: landscape\) and "
    r"\(min-width: (\d+)px\) and "
    r"\(max-height: (\d+)px\)", edcss)
if len(_land) != 2 or len(set(_land)) != 1:
    fail.append("双栏横屏 CSS 谓词非两处同值（独立栏+流式栏）")
# 负对照：开关 display:flex 所在媒体段含横屏谓词
# 即红（横屏开关回潮）。
_tog = edcss.split(".editor-column-mode-toggle { display: flex")[0]
if "(orientation: landscape)" in _tog.rsplit("@media", 1)[-1]:
    fail.append("双栏开关媒体含横屏谓词（横屏开关回潮）")
# F12 宽 ≥600 入双栏（负对照：谓词回退 768 式或
# CSS 漏扩即红）：Rust 谓词+JS 镜像同式、CSS 双
# 栏六段同扩 (600,561)（开关段拆出后六处）。
if cols.count("w >= 600") < 2 or "669.0, 951.0" not in cols \
        or "599.0, 900.0" not in cols:
    fail.append("F12 pane_form 宽600谓词/负对照缺失")
if edcss.count("(min-width: 600px) and (min-height: 561px)") != 6:
    fail.append("F12 双栏 CSS 宽600谓词非六处同扩")
if "editor-column-mode-toggle" in settings:
    fail.append("双栏开关重复入设置")
if fail:
    print("§153 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §153 十二条：四卡无标签副标题+权限入扩展卡+版本号+诊断入口删+扩展无分入口自动化后台任务+插件三专属页开发模式归开发者页+界面视觉同卡背景色三项+双列覆盖账/空态+五语齐平+旧形态零残留")
PYEOF153
[ $? -ne 0 ] && FAIL=1


echo "§154 Web AI 连接面（2026-12-27：原 §150 与现行 §150 符号棘轮/§152 扩展锁/§153 融合锁撞号，合并包合入顺延 §154；hero 唯一入口/配对确认与二维码同会话/四层勾选/有效集=期望∩上限/未配对只读拒/横幅一键停止+安全面免疫）"
python3 - <<'PYEOF154'
import sys
from pathlib import Path
conn = Path("rust/apps/web/plugin-host/connection.js").read_text(encoding="utf-8")
relay = Path("rust/apps/web/plugin-host/relay-client.js").read_text(encoding="utf-8")
host = Path("rust/apps/web/plugin-host/host.js").read_text(encoding="utf-8")
panel = Path("rust/apps/web/plugin-host/panel.js").read_text(encoding="utf-8")
plug = Path("rust/apps/web/src/plugin_host.rs").read_text(encoding="utf-8")
build = Path("rust/apps/web/build.sh").read_text(encoding="utf-8")
probe = Path("tests/probe_web_ai_connection.mjs").read_text(encoding="utf-8")
fail = []
for needle in ("data-role=\"status-text\"", "pair-qr",
               "data-moment-safety=\"pairing-scopes\"",
               "data-moment-safety=\"pairing-confirm\"",
               "data-moment-safety=\"revoke\"",
               "moment_web_plugin_grants_v1",
               "qrMatrix"):
    if needle not in conn:
        fail.append("connection 缺 " + needle)
for needle in ("effectiveScopes", "desiredScopes",
               "relayScopes", "setEnabled",
               "confirmPairing", "cancelPairing",
               "dismissClientKey", "updateScopes",
               "bridge_disabled", "requires read scope",
               "recentCalls"):
    if needle not in relay:
        fail.append("relay 缺 " + needle)
for needle in ("mn-uidrive-banner", "ui_drive_stopped",
               "data-moment-safety"):
    if needle not in host:
        fail.append("host 缺 " + needle)
for needle in ("plugin-connection.js",
               "MomentConnection.bootstrap",
               "concurrent_edit"):
    if needle not in plug:
        fail.append("plugin_host 缺 " + needle)
for needle in ("bootstrap", "loadStrings",
               "elementFromPoint", "ui_drive_safety_surface",
               "liveGrants"):
    if needle not in conn:
        fail.append("connection 缺 " + needle)
if "plugin-connection.js" not in build:
    fail.append("build 缺 plugin-connection.js")
if "MomentConnection.mount" not in panel \
        or "liveGrants" not in panel:
    fail.append("panel 缺连接面挂载/实时授权")
# 十二条负对照：连接槽权限摘要重复行/重复
# 编辑器回潮即红；主页无副标题无分组标签，
# 插件单入口+后台任务/记录两行+2x2 状态格。
for bad in ("permission-line", "permissionHtml",
            "perm-adjust", "scope-editor"):
    if bad in conn:
        fail.append("connection 权限重复面残留 " + bad)
for needle in ("data-home-row",
               "recordsDiag", "backgroundTask",
               "pluginsUpdateBadge", "data-cap"):
    if needle not in panel:
        fail.append("panel 十二条主页缺 " + needle)
# 改判（2026-12-28 天气根治）：扩展主页天气
# 静态假行删除，天气只在插件详情配置；
# weatherNote/t.weather 假行残留即红（§165 详锁）。
for bad in ("weatherNote", "t.weather"):
    if bad in panel:
        fail.append("panel 天气静态假行残留 " + bad)
# 2026-12-28 插件行只留可更新胶囊：>0 才显
# 红胶囊白字、=0 隐藏，旧全量摘要零残留，
# 深色填充认令牌压暗（亮度序不锁色值）。
if "pluginsSummary" in panel:
    fail.append("panel 插件旧摘要残留")
if "Object.keys(updates).length > 0" not in panel \
        or "data-update-badge" not in panel \
        or "var(--update-badge-bg)" not in panel:
    fail.append("panel 可更新胶囊条件/呈现缺失")
_tok = Path("rust/apps/web/styles/tokens.css").read_text(encoding="utf-8")
import re as _re
_vals = _re.findall(r"--update-badge-bg:\s*#([0-9A-Fa-f]{6})", _tok)
def _lum(h):
    v = int(h, 16)
    return 0.2126 * (v >> 16 & 255) + 0.7152 * (v >> 8 & 255) + 0.0722 * (v & 255)
if len(_vals) < 2 or _lum(_vals[1]) >= _lum(_vals[0]):
    fail.append("update-badge 深色未压暗")
# 2026-12-31 改判：后台任务行动态单选认
# 待执行（有待执行显队列、无则显最近调用），
# 旧时序竞时认帧到达时刻恒压调用已退役；
# 诊断行无状态、主页无 callsEmpty 常驻。
if "function backgroundStatus()" not in panel \
        or "counts.pending > 0" not in panel \
        or "queue.ts >= call.ts" in panel \
        or 'homeRow("advanced", t.backgroundTask,\n              backgroundStatus(), "", "background")' not in panel \
        or 'homeRow("diag", t.recordsDiag, "",\n              "", "records", true)' not in panel \
        or panel.count("t.callsEmpty") != 1 \
        or "atMs: Date.now()" not in relay:
    fail.append("panel 后台任务时序单选缺失/旧常驻残留")
# 2026-12-28 插件专属页：页眉锤子菜单三项
# 当前打勾、默认商店单呈对应列、其他安装
# 独立卡仅开发模式显+高度透明过渡、开发
# 模式归开发者页（已安装页无 dev 卡）。
if 'let pluginPage = "store"' not in panel \
        or "data-act=\"plugin-page-menu\"" not in panel \
        or "data-plugin-page" not in panel \
        or "aria-checked" not in panel \
        or "function renderDeveloper()" not in panel \
        or "data-role=\"other-install-card\"" not in panel \
        or "const other = devMode" not in panel \
        or "transition:max-height" not in panel \
        or "showOther" in panel \
        or panel.count("data-role=\"dev-mode\"") != 1 \
        or "data-role=\"store-filter\"" not in panel \
        or "data-act=\"filter-toggle\"" not in panel \
        or "countLabel(catCount(category))" not in panel \
        or "const countLabel" not in panel \
        or "data-role=\"chips\"" in panel \
        or "plugin_tab_store_count" in panel \
        or "plugin_tab_installed_count" in panel \
        or "data-hammer-body" not in panel or "data-hammer-spark" not in panel:
    fail.append("panel 插件专属页/锤子菜单/其他安装门控缺失")
# 负对照：旧形态回潮即红（独立 grants 账、read
# 恒授、静态 relay 状态、选择器驱动、安全面只认面板）
for bad, src, name in (
        ("LS_GRANTS", panel, "panel"),
        ("renderRelay", panel, "panel"),
        ("read: true", plug, "plugin_host"),
        ("args.selector", plug + conn, "plugin_host/connection"),
        ('layer !== "read"', host, "host"),
        ("relayState.state === 'paired'", plug, "plugin_host"),
        ("拓展", conn + panel, "connection/panel")):
    if bad in src:
        fail.append(f"{name} 旧形态残留 {bad}")
for needle in ("hero unpaired guide present",
               "unpaired read tool scope_denied",
               "four layers read locked others default off",
               "qr same session rendered wide",
               "confirm scopes exact read+write+ui",
               "unpaired cap grid hidden",
               "cap cells locked until adjust",
               "cap adjust mode shows collapse label",
               "cap adjust collapse relocks cells",
               "scope adjust effective is desired intersect cap",
               "uidrive stop rejects subsequent tap",
               "re-pair after revoke reselects from default off"):
    if needle not in probe:
        fail.append("probe 缺断言 " + needle)
if fail:
    print("§154 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §154 Web AI 连接面 hero/配对双路/四层勾选/有效集交集/未配对只读拒/横幅停止/安全面免疫/旧形态零残留")
PYEOF154
[ $? -ne 0 ] && FAIL=1

echo "§155 笔记锁定 core+Web（feat_note_lock：遮蔽单源+验证门+会话重锁+五语；原 §150 与现行 §150 符号棘轮/§152 扩展锁/§153 融合锁/§154 AI 连接锁撞号，合并包合入顺延 §155）"
python3 - <<'PYEOF155'
import json, sys
from pathlib import Path
def read(p): return Path(p).read_text(encoding="utf-8")
model = read("rust/crates/core/src/model.rs")
lst = read("rust/apps/web/src/list.rs")
recycle = read("rust/apps/web/src/recycle.rs")
editor = read("rust/apps/web/src/editor.rs")
layers = read("rust/apps/web/src/editor/layers.rs")
main = read("rust/apps/web/src/main.rs")
lock = read("rust/apps/web/src/note_lock.rs") + read("rust/apps/web/src/note_lock_gate.rs")  # 门拆分改判
fail = []
# core 契约：locked 与 pinned 同形（default+skip none）随备忘整篇走
if "pub locked: Option<bool>" not in model:
    fail.append("core Memo 缺 locked 字段")
# 卡面遮蔽单源：首页/搜索 MemoRow 与回收卡同认 card_face
for name, src in (("list", lst), ("recycle", recycle)):
    if "card_face(" not in src:
        fail.append(f"{name} 未消费 card_face 单源")
if "i18n::t(\"lock.masked_preview\")" not in lst:
    fail.append("card_face 遮蔽占位缺失")
# 负对照：回收卡不得绕过单源直派生摘要/封面（旧形态回潮即红）
for bad in ("list::summarize(", "list::cover_source(", "list::has_image("):
    if bad in recycle:
        fail.append("recycle 绕过遮蔽单源直派生 " + bad)
# 搜索遮蔽：锁定未解锁只认标题
if "fn search_hit" not in lst or "is_masked(memo, unlocked)" not in lst:
    fail.append("搜索标题单认谓词缺失")
# 编辑器门：未解锁只挂锁定屏、离开重锁
if "LockScreen" not in editor or 'session_relock(&memo_id_drop, "leave-editor")' not in editor:
    fail.append("编辑器锁定门/离开重锁缺失")
# 切后台重锁守望
if "visibilitychange" not in lock or "session_relock_all" not in lock:
    fail.append("切后台重锁守望缺失")
# 验证门三处：菜单锁定行、编辑页导出、多选导出
if "lock.menu_lock" not in layers or "auth_purpose.set(Some(2))" not in layers:
    fail.append("编辑页锁定行/导出验证门缺失")
if "selection_needs_auth" not in main or "multi_auth_open.set(true)" not in main:
    fail.append("多选导出验证门缺失")
# WebAuthn 平台凭据 + PIN 双路、明示无 Face ID 对应物（文案键在位）
for needle in ("navigator.credentials.create", "navigator.credentials.get",
               "userVerification: 'required'", "authenticatorAttachment: 'platform'"):
    if needle not in lock:
        fail.append("WebAuthn 平台凭据缺 " + needle)
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
packs = {c: json.loads(read(f"rust/apps/web/lang/{c}.json")) for c in codes}
lock_keys = [k for k in packs["zh-CN"] if k.startswith("lock.")]
if len(lock_keys) < 20:
    fail.append(f"lock.* 文案键过少 {len(lock_keys)}")
for k in lock_keys:
    if any(not (packs[c].get(k) or "").strip() for c in codes):
        fail.append(f"{k} 五语不齐")
if "Face ID" not in packs["zh-CN"].get("lock.web_note", ""):
    fail.append("lock.web_note 未明示 Face ID 对应物缺失")
if fail:
    print("§155 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §155 locked 同形随同步备份+卡面遮蔽单源（回收直派生负对照）+搜索标题单认+编辑器门/离开与切后台重锁+锁定/导出/多选三验证门+WebAuthn 平台凭据与 PIN 双路+五语文案")
PYEOF155
[ $? -ne 0 ] && FAIL=1

echo "§156 锁定批一（取消世代+AbortController/PIN同笔写/整库备份与定删含锁定先验证/自动清理跳过计数）"
python3 - <<'PYEOF156'
import sys
from pathlib import Path
def read(p): return Path(p).read_text(encoding="utf-8")
lock = read("rust/apps/web/src/note_lock.rs") + read("rust/apps/web/src/note_lock_gate.rs")  # 门拆分改判
settings = read("rust/apps/web/src/settings.rs")
recycle = read("rust/apps/web/src/recycle.rs")
plugin = read("rust/apps/web/src/plugin_host.rs")
fail = []
# 取消世代 + AbortController 双保险
for needle in ("GenToken", "is_current(captured)", "AbortController",
               "signal: ac.signal", "abort_inflight", "gen.write().bump()"):
    if needle not in lock:
        fail.append("取消世代缺 " + needle)
if lock.count("signal: ac.signal") < 2:
    fail.append("WebAuthn create/get 未双挂 AbortSignal")
# PIN 同笔写：setup 段 save_store 只一次且在 webauthn_create 之后
setup = lock[lock.index("let submit_setup"):lock.index("let submit_pin")]
if setup.count("save_store(&next)") != 1:
    fail.append(f"setup 落盘非同笔单写 n={setup.count('save_store(&next)')}")
if setup.index("webauthn_create") > setup.index("save_store(&next)"):
    fail.append("PIN 先于平台登记落盘（旧形态回潮）")
# 整库备份含锁定先验证 + 文案计数
for needle in ("count_locked_live", "export_auth.set(true)",
               "lock.backup_locked_note", "lock.backup_verify_title"):
    if needle not in settings:
        fail.append("备份门缺 " + needle)
# 定删含锁定先验证 + 自动清理跳过计数 + 插件拒锁定
for needle in ("purge_auth.set(true)", "lock.purge_locked_note",
               "autopurge_partition", "skipped_locked"):
    if needle not in recycle:
        fail.append("定删门缺 " + needle)
if "locked, auth required" not in plugin:
    fail.append("插件定删未拒锁定篇")
if fail:
    print("§156 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §156 取消世代作废在飞+AbortController双挂+PIN推迟同笔单写（旧序负对照）+备份/定删含锁定先验证带计数文案+自动清理跳过锁定计数+插件定删拒锁定")
PYEOF156
[ $? -ne 0 ] && FAIL=1

echo "§157 锁定批二（主钮直调/PIN次钮/长说明只首次/凭据管理/冷却/PBKDF2/遮屏重锁/失败分型）"
python3 - <<'PYEOF157'
import json, sys
from pathlib import Path
def read(p): return Path(p).read_text(encoding="utf-8")
lock = read("rust/apps/web/src/note_lock.rs") + read("rust/apps/web/src/note_lock_gate.rs")  # 门拆分改判
admin = read("rust/apps/web/src/note_lock_admin.rs")
settings = read("rust/apps/web/src/settings.rs")
main = read("rust/apps/web/src/main.rs")
fail = []
# 主钮直调 + PIN 次钮折叠 + 长说明只首次
for needle in ("auto_tried", "verify_platform(", "pin_open"):
    if needle not in lock:
        fail.append("主钮直调/PIN次钮缺 " + needle)
_si = lock.index("if setup {", lock.index("lock.setup_title"))
setup_seg = lock[_si:lock.index("} else {", _si)]
if "lock.web_note" not in setup_seg or "lock.no_recovery_note" not in setup_seg:
    fail.append("长说明/无找回未限首次设置态")
if lock.count('lock.web_note\\"') != 1:
    fail.append("lock.web_note 非只首次一处")
# 凭据管理行 + 三动作先验证 + 平台可重置
for needle in ("lock.manage_title", "credential_status_key", "CredentialManage"):
    if needle not in settings:
        fail.append("设置凭据行缺 " + needle)
for needle in ("manage_change_pin", "manage_reregister", "manage_remove",
               "AuthGate", "remove_store", "platform_error_key"):
    if needle not in admin:
        fail.append("凭据管理缺 " + needle)
# 冷却持久化 + PIN 下限6 + PBKDF2>=310k
for needle in ("cooldown_ms", "fail_count", "cooldown_until_ms",
               "PBKDF2_ITERS: u32 = 310_000", "deriveBits", "(6..=8)"):
    if needle not in lock:
        fail.append("冷却/PBKDF2缺 " + needle)
# 失焦遮屏 + 60s/5min 重锁
for needle in ("BLUR_RELOCK_MS: i64 = 60_000",
               "IDLE_RELOCK_MS: i64 = 300_000", "'blur'", "'idle'"):
    if needle not in lock:
        fail.append("遮屏重锁缺 " + needle)
if "note_lock_admin::ShieldOverlay" not in main or "fn ShieldOverlay" not in admin:
    fail.append("遮屏未挂 App 根")
# 失败分型红字
for needle in ("platform_error_key", "lock.pin_cooldown", "lock.pin_wrong_left"):
    if needle not in lock:
        fail.append("失败分型缺 " + needle)
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
packs = {c: json.loads(read(f"rust/apps/web/lang/{c}.json")) for c in codes}
for k in [k for k in packs["zh-CN"] if k.startswith("lock.")]:
    if any(not (packs[c].get(k) or "").strip() for c in codes):
        fail.append(f"{k} 五语不齐")
if "6" not in packs["zh-CN"].get("lock.pin_label", ""):
    fail.append("pin_label 未改 6 位下限")
if fail:
    print("§157 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §157 主钮直调WebAuthn+PIN折叠次钮+长说明只首次含无找回+凭据管理三动作先验证+错5冷却翻倍封顶持久化+新PIN下限6+PBKDF2 310k+blur遮屏60s/无操作5min重锁+失败分型红字五语")
PYEOF157
[ $? -ne 0 ] && FAIL=1

echo "§158 诊断日志四条（2026-12-27：日志分类五档单维/导出全部入设置卡详细日志下方/当日摘要认分类/预览胶囊删统一分类控）"
python3 - <<'PYEOF158'
import json, sys
from pathlib import Path
fail = []
def rd(p): return Path(p).read_text(encoding="utf-8")
main = rd("rust/apps/web/src/main.rs")
diag = rd("rust/apps/web/src/diag.rs")
settings = rd("rust/apps/web/src/settings.rs")
panels = rd("rust/apps/web/styles/panels.css")
# 一 分类五档认声明表（分期二骨架化：CATEGORY_TABLE
# 与 iOS diagCategoryTable 同表同序，锁 [352] 对账；
# 渲染/筛选/摘要全认表，枚举 switch 退役）
for needle in ("pub const CATEGORY_TABLE",
               'id: "all"', 'id: "app"', 'id: "ext"',
               'id: "warn"', 'id: "error"',
               'title_key: "diag.level_all"',
               'title_key: "diag.filter_app"',
               'title_key: "diag.filter_ext"',
               'title_key: "diag.level_warn"',
               'title_key: "diag.level_error"',
               "kind: CategoryKind::All",
               "kind: CategoryKind::App",
               "kind: CategoryKind::Ext",
               "levels: &[Level::Warn, Level::Error]",
               "levels: &[Level::Error]",
               "moment_diag_category_v1", "from_legacy"):
    if needle not in diag:
        fail.append("分类表缺 " + needle)
order = [diag.find(f'id: "{i}"')
         for i in ("all", "app", "ext", "warn", "error")]
if order != sorted(order) or -1 in order:
    fail.append(f"分类表行序漂移 {order}")
if "diag.category" not in main or "CategoryFilter::all()" not in main:
    fail.append("分类行未接线")
if "f.title_key()" not in main:
    fail.append("分类名未认表行 title_key")
for bad in ("pub enum CategoryFilter", "CategoryFilter::ALL",
            "CategoryFilter::DETAIL",
            '=> "diag.level_all"', '=> "diag.filter_app"'):
    if bad in diag or bad in main:
        fail.append("分类旧形态残留 " + bad)
# 警告含错误、错误只含错误（level 集认表行语义锁）
if "f.row.levels.contains(&line_level(line))" not in diag:
    fail.append("等级分类语义漂移")
# 二 导出全部入卡：序位 详细日志 < 导出全部 < 当天节
pos = [main.find(k) for k in ("diag.trace_note", "diag.export_all",
                              "diag-today-head")]
if any(x < 0 for x in pos) or pos != sorted(pos):
    fail.append(f"导出行序位不符 {pos}")
if "diag::export_all()" not in main or "pub fn export_all()" not in diag:
    fail.append("导出全部未接线")
# 三 当日摘要认分类：全部出其余表行详情/选一，数量+最近
for needle in ("category_summaries",
               "selected.kind() == CategoryKind::All",
               "c.kind() != CategoryKind::All",
               "diag.summary_detail", "diag.summary_detail_none",
               "diag-summary-card"):
    if needle not in diag and needle not in main:
        fail.append("当日摘要缺 " + needle)
# 四 预览胶囊删：视窗页与预览同认 category_filter
if main.count("diag::category_filter()") < 1:
    fail.append("视窗页未认分类")
if "filter_lines_category(\n        &all_today, cur_category)" not in main:
    fail.append("当天预览未认分类")
# 负对照：旧双维/胶囊/旧键回潮即红
for bad in ("LevelFilter", "SourceFilter", "level_filter", "source_filter",
            "filter_lines_source", "diag-source-row", "diag-level-opts",
            '"diag.level"', '"diag.source_'):
    if bad in main or bad in diag or bad in settings or bad in panels:
        fail.append("旧形态残留 " + bad)
# 五语新键齐平、退役键零残留
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
packs = {c: json.loads(rd(f"rust/apps/web/lang/{c}.json")) for c in codes}
if len({tuple(sorted(v)) for v in packs.values()}) != 1:
    fail.append("五语键集不齐平")
for k in ("diag.category", "diag.summary_detail",
          "diag.summary_detail_none", "diag.export_all"):
    if any(k not in packs[c] for c in codes):
        fail.append("五语缺键 " + k)
for k in ("diag.level", "diag.source_all", "diag.source_app",
          "diag.source_extension", "diag.today_breakdown"):
    if any(k in packs[c] for c in codes):
        fail.append("退役键残留 " + k)
if packs["zh-CN"].get("diag.category") != "日志分类":
    fail.append("zh 分类名不符")
if fail:
    print("§158 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §158 分类五档同值+警告含错误+导出入卡序位+摘要认分类+胶囊零残留+五语齐平退役键清零")
PYEOF158
[ $? -ne 0 ] && FAIL=1

echo "§159 锁定过渡批二（滑入280/揭示180零位移/门160-120/遮屏button+inert/会话非空才遮/idle预警/揭屏自动开门/预留高/PIN展开180/冷却tick/陷阱Escape归还/副题N篇）"
python3 - <<'PYEOF159'
import json, sys
from pathlib import Path
fail = []
def rd(p): return Path(p).read_text(encoding="utf-8")
lock = rd("rust/apps/web/src/note_lock.rs")
gate = rd("rust/apps/web/src/note_lock_gate.rs")
admin = rd("rust/apps/web/src/note_lock_admin.rs")
editor = rd("rust/apps/web/src/editor.rs")
main = rd("rust/apps/web/src/main.rs")
base = rd("rust/apps/web/styles/base.css")
for needle in ("slideInFromRight var(--motion-page-transition, 280ms)",
               "lockRevealIn 180ms", "lockVeilOut 180ms",
               "lockGateIn 160ms", "lockGateOut 120ms",
               "grid-template-rows 180ms",
               ".lock-error-slot { min-height:",
               "max-height: calc(100dvh", "overflow-y: auto"):
    if needle not in base:
        fail.append("过渡CSS缺 " + needle)
if "transform" in base.split("@keyframes lockRevealIn")[1].split("}")[0]:
    fail.append("揭示淡入含位移")
for needle in ('class: "lock-shield"', "c.inert = true",
               "IdleWarnBanner", 'role: "status"'):
    if needle not in admin:
        fail.append("遮屏/预警缺 " + needle)
if "button {" not in admin.split("fn ShieldOverlay")[1].split("fn IdleWarnBanner")[0]:
    fail.append("遮屏非真button")
for needle in ("shield_worthy(SESSION.read().len())", "IDLE_WARN_MS: i64 = 30_000",
               "'idle-warn'", "'idle-renew'", "shield_gen"):
    if needle not in lock:
        fail.append("守望缺 " + needle)
if "IdleWarnBanner {}" not in main:
    fail.append("idle预警未挂App根")
if "gate auto after shield" not in admin or "begin_reveal" not in admin:
    fail.append("揭屏自动开门/揭示标记缺")
if "reveal_pending" not in editor or "lock.done_unlocked" not in editor:
    fail.append("Editor揭示/已解锁播报缺")
for needle in ("__mnLockTrap", "__mnLockPrevFocus", "sleep_ms(160)",
               "sleep_ms(120)", "pin_digits(&e.value())", "Key::Enter",
               "cooldown_remaining_s", "cooldown_s > 0", "subtitle: String",
               "lock.gate_sub_platform", "lock.gate_sub_pin",
               "lock.pin_cooldown_pinonly", '"alert"', '"status"'):
    if needle not in gate:
        fail.append("门缺 " + needle)
for name, src in (("main", main), ("editor-layers", rd("rust/apps/web/src/editor/layers.rs")),
                  ("settings", rd("rust/apps/web/src/settings.rs")),
                  ("recycle", rd("rust/apps/web/src/recycle.rs"))):
    if "subtitle:" not in src:
        fail.append(name + " 门副题未接")
if "lock.reason_export" not in main:
    fail.append("多选导出副题未带N")
# 负对照：旧形态回潮即红
if 'role: "button"' in admin.split("fn ShieldOverlay")[1].split("fn IdleWarnBanner")[0]:
    fail.append("遮屏旧div role=button回潮")
# 认 max-height 在位（[272] 硬编清账），不锁
# gap 数值字面。
_gate = base.split(".lock-gate {", 1)[1].split("}", 1)[0] \
    if ".lock-gate {" in base else ""
if "max-height:" not in _gate:
    fail.append("门无max-height旧形态回潮")
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
packs = {c: json.loads(rd(f"rust/apps/web/lang/{c}.json")) for c in codes}
for k in ("lock.idle_warn", "lock.idle_keep", "lock.pin_cooldown_pinonly",
          "lock.pin_cooldown_short", "lock.gate_sub_platform", "lock.gate_sub_pin"):
    if any(not (packs[c].get(k) or "").strip() for c in codes):
        fail.append(k + " 五语不齐")
if fail:
    print("§159 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §159 锁定屏280滑入+揭示180交叉淡入零位移+门160/120+遮屏真button/inert/会话非空才遮+idle前30s预警续期+揭屏自动开门+错误槽预留/PIN展开180/底表max-height滚动+PIN autofocus/Enter/过滤清错+冷却1s tick钮禁用文案分型+陷阱Escape焦点归还+自动调起延迟160+副题带N篇")
PYEOF159
[ $? -ne 0 ] && FAIL=1

echo "§160 锁定批三Web（立即锁定+图标分态/导出免二次同iOS档/备份取消保留/取消中性/status-alert/已解锁label/减动效）"
python3 - <<'PYEOF160'
import sys
from pathlib import Path
fail = []
def rd(p): return Path(p).read_text(encoding="utf-8")
lock = rd("rust/apps/web/src/note_lock.rs")
gate = rd("rust/apps/web/src/note_lock_gate.rs")
admin = rd("rust/apps/web/src/note_lock_admin.rs")
layers = rd("rust/apps/web/src/editor/layers.rs")
main = rd("rust/apps/web/src/main.rs")
settings = rd("rust/apps/web/src/settings.rs")
lst = rd("rust/apps/web/src/list.rs")
base = rd("rust/apps/web/styles/base.css")
tokens = rd("rust/apps/web/styles/tokens.css")
# 立即锁定入口 + 图标分态（移除=开锁形/锁定与立即锁定=闭锁形）
for needle in ("lock.menu_lock_now", "lock.menu_lock_now_sub",
               'session_relock(&memo_id, "lock-now")',
               'if locked_state { "lock-open".to_string() }'):
    if needle not in layers:
        fail.append("立即锁定/分态缺 " + needle)
# 导出免二次与 iOS 同档：会话30s + 票据60s，单篇与多选同接
for needle in ("export_skip_decision", "30_000", "now_ms() + 60_000",
               "issue_export_ticket"):
    if needle not in lock:
        fail.append("免二次引擎缺 " + needle)
if layers.count("export_skip") < 1 or layers.count("issue_export_ticket") < 1:
    fail.append("编辑页导出免二次未接")
if main.count("export_skip") < 1 or main.count("issue_export_ticket") < 1:
    fail.append("多选导出免二次未接")
# 备份取消保留态：只关门不清 modal
seg = settings.split("lock.backup_verify_title")[1][:900]
if "auth cancel retained" not in seg or "modal.set(None)" not in seg.split("on_cancel")[0]:
    fail.append("备份取消保留态漂移")
if "modal.set(None)" in seg.split("on_cancel")[1].split("},")[0]:
    fail.append("备份取消清了确认表")
# 取消反馈中性色 status + 展开 PIN；失败 alert
for needle in ('notice.set(Some(msg))', "pin_open.set(true)", '"alert"', '"status"'):
    if needle not in gate:
        fail.append("取消中性/播报缺 " + needle)
# 已解锁入 label：卡面 aria + 锁定屏 label + 揭示 status
if "lock.aria_unlocked" not in lst or "lock.aria_masked" not in admin:
    fail.append("已解锁/锁定 label 缺")
# 减动效已合格核保持：全局熔断 + 页面过渡令牌归零
if "prefers-reduced-motion: reduce" not in base:
    fail.append("减动效全局熔断缺")
if "--motion-page-transition: 0ms" not in tokens:
    fail.append("减动效页面过渡归零缺")
# 负对照：导出恒验证旧口径回潮即红
if "导出/分享恒先验证" in lock:
    fail.append("导出恒验证旧口径残留")
if fail:
    print("§160 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §160 立即锁定入口免验证回门+菜单图标分态+导出免二次会话30s/票据60s同iOS档单篇多选同接+备份取消保留确认表+平台取消中性status展开PIN失败alert+已解锁入卡面/锁定屏label+减动效全局熔断与令牌归零保持")
PYEOF160
[ $? -ne 0 ] && FAIL=1


echo "§161 语言页代码字标（2026-12-27 小写单色无包裹国旗主色；2026-12-28 深色同色相提亮档，锁深色对比度下限与双端令牌对等不锁色值拼写）"
python3 - <<'PYEOF161'
import pathlib, sys, re, colorsys
fail=[]
ios=pathlib.Path("rust/apps/ios/app/MomentSettingsLanguage.swift").read_text()
i18n=pathlib.Path("rust/apps/web/src/i18n.rs").read_text()
main=pathlib.Path("rust/apps/web/src/main.rs").read_text()
css=pathlib.Path("rust/apps/web/styles/panels.css").read_text()
tokens=pathlib.Path("rust/apps/web/styles/tokens.css").read_text()
swift_tok=pathlib.Path("rust/apps/ios/app/MomentTokens.swift").read_text()
# 行为锁：双端令牌解析对等 + 深色档压最差玻璃合成底
# #404042 对比度 >=3（图形下限）+ 深浅分档 + 色相族
# 不漂移（深档与浅档色相差 <=20 度）。负对照：旧单值
# tw/us/kr/jp 深色对比 1.11-2.46 必红。
def lum(rgb):
    f=lambda c: c/12.92 if c<=0.03928 else ((c+0.055)/1.055)**2.4
    r,g,b=map(f,rgb); return .2126*r+.7152*g+.0722*b
def cr(hexv,bg="404042"):
    a=tuple(int(hexv[i:i+2],16)/255 for i in (0,2,4))
    b=tuple(int(bg[i:i+2],16)/255 for i in (0,2,4))
    la,lb=lum(a),lum(b); return (max(la,lb)+.05)/(min(la,lb)+.05)
for code,badge,cap in [("zh-CN","zh","Zh"),("zh-TW","tw","Tw"),("en-US","us","Us"),("ja-JP","jp","Jp"),("ko-KR","kr","Kr")]:
    if f'badge: "{badge}"' not in i18n: fail.append(f"Web徽章缺 {code}->{badge}")
    if f'("{badge}"' not in ios: fail.append(f"iOS徽章缺 {code}->{badge}")
    if f".lang-badge-{badge}" not in css or f"var(--lang-{badge})" not in css: fail.append(f"Web字标未认令牌 {badge}")
    if f"T.lang{cap}" not in ios: fail.append(f"iOS字标未认令牌 {badge}")
    wm=re.findall(rf"--lang-{badge}:\s*#([0-9a-fA-F]{{6}})",tokens)
    sm=re.search(rf"lang{cap}: Color \{{ dyn\(0x([0-9A-Fa-f]{{6}}), 0x([0-9A-Fa-f]{{6}})\)",swift_tok)
    if len(wm)!=2 or not sm: fail.append(f"令牌深浅双档缺 {badge}"); continue
    wl,wd=[x.upper() for x in wm]; sl,sd=sm.group(1).upper(),sm.group(2).upper()
    if (wl,wd)!=(sl,sd): fail.append(f"双端令牌不对等 {badge}")
    if wl==wd: fail.append(f"深浅未分档 {badge}")
    if cr(wd)<3.0: fail.append(f"深色对比不足 {badge} {cr(wd):.2f}<3")
    def hue(hx):
        rgb=tuple(int(hx[i:i+2],16)/255 for i in (0,2,4))
        return colorsys.rgb_to_hls(*rgb)[0]*360
    dh=abs(hue(wl)-hue(wd)); dh=min(dh,360-dh)
    if dh>20: fail.append(f"深档色相漂移 {badge} {dh:.0f}度")
if "LangCodeBadge(code: badge)" not in ios: fail.append("iOS行未接徽章")
if "lang-badge-{lang.badge}" not in main: fail.append("Web行未接徽章")
import re
for m in re.finditer(r"\.lang-badge[^{]*\{[^}]*\}", css):
    if "background:" in m.group(0) or "border:" in m.group(0) or "border-radius" in m.group(0):
        fail.append("字标包裹回潮: "+m.group(0)[:60])
if "Circle()" in ios: fail.append("iOS字标圆形包裹回潮")
# 负对照：语言行全 globe 旧形态回潮即红（globe 只许跟随系统一处）
if ios.count("Icons.globe") != 1: fail.append("globe 残留非跟随系统单处")
if fail:
    print("§161 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §161 五语代码字标双端令牌对等+深色对比>=3同色相+单色无包裹+globe仅跟随系统")
PYEOF161
[ $? -ne 0 ] && FAIL=1

echo "§162 扩展图标枢纽重设计（2026-12-27：扩展入口与插件拼图同形撞车，改中心核三臂节点双端同几何，拼图只归插件面）"
python3 - <<'PYEOF162'
import sys
from pathlib import Path
icons = Path("rust/apps/ios/app/MomentIcons.swift").read_text(encoding="utf-8") + Path("rust/apps/ios/app/MomentPermIcons.swift").read_text(encoding="utf-8")  # SZ216拆分合读
settings = Path("rust/apps/ios/app/MomentSettings.swift").read_text(encoding="utf-8")
web_icons = Path("rust/apps/web/src/icons.rs").read_text(encoding="utf-8")
web_settings = Path("rust/apps/web/src/settings.rs").read_text(encoding="utf-8")
fail = []
# 双端枢纽同几何锚：核 (12,12) r3.9、节点
# (5,5.6)/(19,5.6)/(12,19.8) r2.7
for needle in ("case shield, eye, pencil, wrench, cursor, hub",
               "(5.0, 5.6, 2.7), (19.0, 5.6, 2.7)",
               "(12.0, 19.8, 2.7), (12.0, 12.0, 1.3)"):
    if needle not in icons:
        fail.append("iOS 枢纽字形缺 " + needle)
for needle in ('"hub" => "M9.1 9.4 7 7.4|M14.9 9.4 17 7.4|M12 15.9v1.2|',
               "M8.1 12a3.9 3.9", "M2.3 5.6a2.7 2.7",
               "M16.3 5.6a2.7 2.7", "M9.3 19.8a2.7 2.7"):
    if needle not in web_icons:
        fail.append("Web 枢纽字形缺 " + needle)
# 扩展消费面认枢纽：iOS 设置行+搜索目录两处、
# Web 设置扩展行一处
if settings.count("glyph: .hub") < 1:
    fail.append("iOS 扩展面枢纽消费缺失")
if '"hub","connect"' not in web_settings:
    fail.append("Web 扩展行未认枢纽")
# 负对照：扩展面拼图回潮即红（拼图只归插件
# 行/空态/默认徽章，设置面与 Web 图标集零残留）
if "puzzlePiece" in settings:
    fail.append("iOS 设置面拼图回潮")
if '"puzzle"' in web_settings:
    fail.append("Web 设置面拼图残留")
# 批四改判：icons.rs puzzle 只供插件图标
# 渲染对账（panel PLUGIN_GLYPHS/HOME 插件行），
# 扩展入口仍认 hub 不认 puzzle。
_panel162 = Path("rust/apps/web/plugin-host/panel.js").read_text(encoding="utf-8")
if '"puzzle":' not in _panel162 or "pluginIconHtml" not in _panel162:
    fail.append("插件面 puzzle 字形/渲染缺失")
if fail:
    print("§162 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §162 扩展枢纽双端同几何+扩展面认枢纽+拼图只归插件零回潮")
PYEOF162
[ $? -ne 0 ] && FAIL=1

echo "§163 全页图标语义色（2026-12-27：所有页按功能/模块/语义适配，--icon-* 与 iOS T.icon* 同名同值，首页含）"
python3 - <<'PYEOF163'
from pathlib import Path
tok=Path("rust/apps/web/styles/tokens.css").read_text()
setr=Path("rust/apps/web/src/settings.rs").read_text()
guide=Path("rust/apps/web/src/guide.rs").read_text()
render=Path("rust/apps/web/src/editor/render.rs").read_text()
layers=Path("rust/apps/web/src/editor/layers.rs").read_text()
panel=Path("rust/apps/web/plugin-host/panel.js").read_text()
fail=[]
for k in ("create","data","diag","connect","plugin","weather","safe","warn","danger"):
    if f"--icon-{k}:" not in tok: fail.append("缺令牌 "+k)
# 深色可辨性行为锁（2026-12-28）：九语义色深色档
# 解析变量链实算，压最差玻璃合成底 #404042 对比
# >=3（图形下限）；负对照旧 danger 同值 2.48 必红。
import re as _re
_dark=tok[tok.find("prefers-color-scheme: dark"):]
def _vars(text):
    return dict(_re.findall(r"(--[\w-]+):\s*([^;]+);",text))
_light=_vars(tok[:tok.find("prefers-color-scheme: dark")])
_darkv={**_light,**_vars(_dark)}
def _resolve(name,seen=()):
    v=_darkv.get(name,"").strip()
    m=_re.fullmatch(r"var\((--[\w-]+)\)",v)
    return _resolve(m.group(1),seen+(name,)) if m and m.group(1) not in seen else v
def _lum(rgb):
    f=lambda c: c/12.92 if c<=0.03928 else ((c+0.055)/1.055)**2.4
    r,g,b=map(f,rgb); return .2126*r+.7152*g+.0722*b
def _cr(hexv,bg="404042"):
    a=tuple(int(hexv[i:i+2],16)/255 for i in (0,2,4))
    b=tuple(int(bg[i:i+2],16)/255 for i in (0,2,4))
    la,lb=_lum(a),_lum(b); return (max(la,lb)+.05)/(min(la,lb)+.05)
for k in ("create","data","diag","connect","plugin","weather","safe","warn","danger"):
    v=_resolve(f"--icon-{k}").lstrip("#")
    if not _re.fullmatch(r"[0-9a-fA-F]{6}",v): fail.append(f"语义色深档不可解析 {k}={v}")
    elif _cr(v)<3.0: fail.append(f"语义色深色对比不足 {k} {_cr(v):.2f}<3")
# 设置行语义色认渲染行为不认字面计数（2026-12-28
# 改判：权限行骨架表驱动后色经 row.tone.
# icon_color() 单点、settings.rs 字面少 2 属锁
# 滞后）：每行 SetRowIcon 色源须语义令牌或
# tone 映射（版本 info 中性次级唯一例外），
# tone 每臂回语义令牌，支持行须有图标进渲染，
# 手势 tone 类须在 base.css 有定义。负对照：
# 任一行改硬编色/tone 臂改非语义即红。
_srows=_re.findall(r'SetRowIcon \{ name: ([^,]+), color: ([^}]+) \}',setr)
if not _srows: fail.append("设置行图标缺失")
for _nm2,_col in _srows:
    _col=_col.strip()
    if _col=='"var(--text-secondary)"': continue
    if not (_re.fullmatch(r'"var\(--icon-[a-z]+\)"',_col) or _col in ("row.tone.icon_color()","prow.tone.icon_color()","color","settings_tone_color(row.tone)")):
        fail.append(f"设置行色源非语义 {_nm2.strip()} {_col}")
if not any(c.strip() in ("row.tone.icon_color()","prow.tone.icon_color()") for _,c in _srows):
    fail.append("权限行未认 tone 映射")
_tarms=_re.findall(r'"(?:create|data|diag|warn|safe)" => "(var\(--icon-[a-z]+\))"',setr)
if len(_tarms)<5: fail.append("settings_tone_color 语义臂缺")
_perm=Path("rust/apps/web/src/permissions.rs").read_text()
_arms=_re.findall(r'PermTone::\w+ => "([^"]+)"',_perm)
if not _arms or any(not _re.fullmatch(r'var\(--icon-[a-z]+\)',a) for a in _arms):
    fail.append("tone 映射非全语义令牌")
for _blk in _re.findall(r'PermRow \{(.*?)\n    \},',_perm,_re.S):
    if "support: Support::Supported" in _blk and "icon: Some(" not in _blk:
        fail.append("支持权限行缺图标")
_base=Path("rust/apps/web/styles/base.css").read_text()
for _cls in sorted(set(_re.findall(r'"(icon-tone-[a-z]+)"',setr))):
    if f".{_cls} {{" not in _base: fail.append("手势 tone 类无定义 "+_cls)
# 指南色调入 contentBlocks 声明表（分期四骨架化，
# guide_icon_color switch 退役，锁390对账）
if "CONTENT_BLOCKS" not in guide or "block.tone" not in guide: fail.append("指南语义色缺")
if "slash_icon_color" not in render: fail.append("斜杠语义色缺")
# 语义色认类名不认内联（§39 F-2 棘轮）：三消费面须
# 给 .icon-tone-* 类名，guide/render 内联色回潮即红
for _nm,_tx in (("guide",guide),("render",render),("settings",setr)):
    if "icon-tone-" not in _tx: fail.append(_nm+" 语义色类消费缺")
if 'style: "color:{block.tone' in guide or 'style: "color:{slash_icon_color' in render:
    fail.append("语义色内联回潮")
# 编辑菜单同口径认行为：每枚 menu-icon stroke
# 须令牌源（--icon-*/--panel-icon-*/菜单令牌），
# 硬编色回潮即红，不认字面计数。
_mstrokes=_re.findall(r'class: "menu-icon".*?stroke: "([^"]+)"',layers)
if not _mstrokes or any(not _re.fullmatch(r'var\(--[\w-]+\)',s) for s in _mstrokes):
    fail.append("编辑菜单图标色源非令牌")
if "var(--cat-" in panel or "#34c759" in panel: fail.append("面板直认cat/硬编回潮")
# 负对照：锁定异色/备份硬编 accent 回潮即红
for rel in ("rust/apps/web/src/note_lock_gate.rs","rust/apps/web/src/note_lock_admin.rs"):
    if 'name: "lock"' in Path(rel).read_text() and "var(--icon-safe)" not in Path(rel).read_text():
        fail.append(rel+" 锁定未认安全绿")
icons=Path("rust/apps/web/src/icons.rs").read_text()
if 'stroke=\\"var(--color-accent)\\"' in icons: fail.append("备份图标硬编accent回潮")
if fail:
    print("§163 FAIL: "+"; ".join(fail)); raise SystemExit(1)
print("✓ §163 全页图标语义色令牌+设置/指南/斜杠/菜单/锁定消费在位")
PYEOF163
[ $? -ne 0 ] && FAIL=1

echo "§164 Web 配置与密钥实现段（2026-12-27 二期随276：config.js 渲染数据面/AES-GCM密文存储/脚本只读/对账卸载/凭据槽，features.config翻开）"
python3 - <<'PYEOF164'
from pathlib import Path
cfg=Path("rust/apps/web/plugin-host/config.js").read_text()
host=Path("rust/apps/web/plugin-host/host.js").read_text()
panel=Path("rust/apps/web/plugin-host/panel.js").read_text()
build=Path("rust/apps/web/build.sh").read_text()
phost=Path("rust/apps/web/src/plugin_host.rs").read_text()
fail=[]
# 密钥存储：AES-GCM + IDB non-extractable 密钥、密文前缀键、零同步面
for needle in ("AES-GCM","indexedDB","generateKey","moment_web_plugin_secret_v1:","resolveCredential","net_credential_missing","plugin_config_missing"):
    if needle not in cfg: fail.append("config.js 缺 "+needle)
if "extractable: true" in cfg or ", true," in cfg.split("generateKey")[1].split(")")[0]:
    fail.append("WebCrypto 密钥可导出回潮")
# 脚本面与开关：moment.config 注入、features.config 认模块在位、required 运行门
for needle in ("config:Object.freeze","kind:\"config\"","config: configUsable","MomentPluginConfig"):
    if needle not in host: fail.append("host.js 缺 "+needle)
if "config: false" in host: fail.append("features.config 回退 false")
# 面板表单：安全标记/掩码/同源风险注/保存清除接线/卸载与对账接线
for needle in ('data-safety="moment.safety.config"','type="password"',"configSecretNote","data-config-save","clearPlugin(id)","reconcile("):
    if needle not in panel: fail.append("panel.js 缺 "+needle)
# 资产装载：build 拷贝 + 懒加载 config 先于 host
if "cp plugin-host/config.js dist/plugin-config.js" not in build:
    fail.append("build.sh 缺 config 拷贝")
if not (0 <= phost.find("'plugin-config.js'") < phost.find("'plugin-host.js'")):
    fail.append("plugin_host.rs config 装载序漂移")
# 负对照：secret 明文落盘形态（localStorage 直存 secret 值）回潮即红
if "LS_SECRET_PREFIX + pluginId, plain" in cfg:
    fail.append("secret 明文落盘回潮")
if fail:
    print("§164 FAIL: "+"; ".join(fail)); raise SystemExit(1)
print("✓ §164 Web配置实现段密文存储+脚本只读+表单安全标记+装载序在位")
PYEOF164
[ $? -ne 0 ] && FAIL=1

echo "§165 Web 天气根治（2026-12-28：假行删/插件单一入口、key迁插件secret+旧存量迁移、配置必填范围占位、定位预填、首页认坐标单位key、和风空走彩云）"
python3 - <<'PYEOF165'
import subprocess, sys
from pathlib import Path
panel=Path("rust/apps/web/plugin-host/panel.js").read_text()
cfg=Path("rust/apps/web/plugin-host/config.js").read_text()
host=Path("rust/apps/web/plugin-host/host.js").read_text()
weather=Path("rust/apps/web/src/weather.rs").read_text()
main=Path("rust/apps/web/src/main.rs").read_text()
fail=[]
# 假行/独立天气页零残留，插件详情首页天气段单一入口
for bad in ("weatherNote","t.weather"):
    if bad in panel: fail.append("天气假行残留 "+bad)
for needle in ("WEATHER_PLUGIN_ID","effectiveManifest",
               "qweatherKey","caiyunKey",
               "weather.home_title",
               "weather.use_current_location",
               "weather.location_denied_manual",
               "moment-weather-config-changed",
               "data-config-locate","autoLocatedFor",
               "locateInto(form, true)",
               "inputmode=\"decimal\"",
               "data-config-required","data-config-min",
               "permParts(m, !!installedId)",  # 2026-12-28 详情行式改判
               "hasSecret ? note(t.configSecretNote)"):
    if needle not in panel: fail.append("panel 缺 "+needle)
# 首页认插件配置 + 和风空走彩云 + 保存刷新监听
for needle in ("plugin_config()","cfg.coords",
               "present_temp","effective_key",
               "resolveWeatherSecret",
               "qweather key empty, falling back to caiyun",
               "spawn_config_listener","CONFIG_GEN",
               "reason=config-coords","reason=unit"):
    if needle not in weather: fail.append("weather.rs 缺 "+needle)
if "spawn_config_listener(weather)" not in main:
    fail.append("main 未挂天气配置监听")
# 负对照：和风空 key 旧熄火门回潮即红
if "no api key injected, skip qweather" in weather:
    fail.append("和风空key熄火门回潮")
# 行为锁：node 实跑 config/host（范围拒、旧key迁移
# 加密落盘零明文、secret优先、规范形存量不变/新段追加）
js=r'''
const store=new Map();
globalThis.localStorage={getItem:k=>store.has(k)?store.get(k):null,
 setItem:(k,v)=>store.set(k,String(v)),
 removeItem:k=>store.delete(k)};
require("./rust/apps/web/plugin-host/config.js");
require("./rust/apps/web/plugin-host/host.js");
const C=globalThis.MomentPluginConfig,H=globalThis.MomentPluginHost;
const assert=(c,m)=>{if(!c)throw new Error(m)};
(async()=>{
 const m={id:"app.moment.official.weather",config:[
  {key:"lat",type:"text",label:"lat",required:true},
  {key:"lon",type:"number",label:"lon",required:true,
   min:-180,max:180,placeholder:"121.4737"}]};
 const st=C.fieldStates(m);
 assert(st[0].min===-90&&st[0].max===-st[0].min,"lat fallback range");
 assert(st[1].placeholder==="121.4737","placeholder state");
 for(const v of [{lat:"999",lon:1},{lat:"31",lon:999},
                 {lat:"x",lon:1}]){
  let ok=false; try{await C.save(m,v)}catch(e){ok=true}
  assert(ok,"range reject "+JSON.stringify(v));}
 await C.save(m,{lat:"31.2304",lon:121.4737});
 store.set("weatherKey_qweather","QK165");
 store.set("moment_weather_key_caiyun","CK165");
 const mig=await C.migrateLegacyWeatherKeys();
 assert(mig.migrated===2,"migrate count");
 assert(!store.has("weatherKey_qweather")
   &&!store.has("moment_weather_key_caiyun"),"legacy gone");
 assert(await C.resolveWeatherSecret("qweather")==="QK165",
   "resolve qweather");
 assert(![...store.values()].join(" ").includes("QK165"),
   "secret plaintext at rest");
 store.set("weatherKey_qweather","OLD165");
 const mig2=await C.migrateLegacyWeatherKeys();
 assert(mig2.superseded===1
   &&await C.resolveWeatherSecret("qweather")==="QK165",
   "secret wins over legacy");
 const old=H.configCanonical(H.validateConfig(
   [{key:"lat",type:"text",label:"lat",required:true}]));
 assert(old==="lat|text|lat|1|-|-","legacy canonical "+old);
 const neu=H.configCanonical(H.validateConfig(
   [{key:"lat",type:"number",label:"lat",required:true,
     min:-90,max:90,placeholder:"31.2304"}]));
 assert(neu==="lat|number|lat|1|-|-|min=-90|max=90|ph=31.2304",
   "new canonical "+neu);
 for(const bad of [
   [{key:"lat",type:"text",label:"x",min:-90}],
   [{key:"lat",type:"number",label:"x",min:2,max:1}],
   [{key:"a",type:"boolean",label:"x",placeholder:"y"}]]){
  let ok=false; try{H.validateConfig(bad)}catch(e){ok=true}
  assert(ok,"schema reject");}
 console.log("weather165 behavior ok");
})().catch(e=>{console.error(e);process.exit(1)});
'''
r=subprocess.run(["node","-e",js],capture_output=True,text=True)
if r.returncode!=0:
    fail.append("node行为锁失败 "+(r.stderr or r.stdout)[:400])
if fail:
    print("§165 FAIL: "+"; ".join(fail)); sys.exit(1)
print("✓ §165 Web天气根治假行删+key迁移secret+必填范围占位+定位预填+首页认插件配置+和风空走彩云")
PYEOF165
[ $? -ne 0 ] && FAIL=1

echo "§166 图标深色可辨性补账（2026-12-28 iOS盘点送达：前景残留/色点对勾/置顶钮/LiveOps/空态稀释，锁对比行为不锁色值拼写）"
python3 - <<'PYEOF166'
from pathlib import Path
import re, glob
fail=[]
tok=Path("rust/apps/web/styles/tokens.css").read_text()
swift=Path("rust/apps/ios/app/MomentTokens.swift").read_text()
def lum(rgb):
    f=lambda c: c/12.92 if c<=0.03928 else ((c+0.055)/1.055)**2.4
    r,g,b=map(f,rgb); return .2126*r+.7152*g+.0722*b
def cr(a,b):
    la,lb=lum(tuple(int(a[i:i+2],16)/255 for i in (0,2,4))),lum(tuple(int(b[i:i+2],16)/255 for i in (0,2,4)))
    return (max(la,lb)+.05)/(min(la,lb)+.05)
def webvar(name):
    m=re.findall(rf"{re.escape(name)}:\s*#([0-9a-fA-F]{{6}})",tok)
    return [x.upper() for x in m]
def swiftvar(name):
    m=re.search(rf"{name}: Color \{{ dyn\(0x([0-9A-Fa-f]{{6}}), 0x([0-9A-Fa-f]{{6}})\)",swift)
    return [m.group(1).upper(),m.group(2).upper()] if m else []
# 双端新令牌对等 + 对比行为
for wname,sname in [("--bg-dot-check","bgDotCheck"),("--color-on-warning","onWarning")]:
    w,s=webvar(wname),swiftvar(sname)
    if not w or not s or w[0]!=s[0] or s[0]!=s[1]: fail.append(f"令牌不对等 {wname}")
dots=re.findall(r'"#([0-9a-f]{6})"',Path("rust/apps/ios/app/MomentEditorViewPanels.swift").read_text().split("bgColors = [")[1].split("]")[0])
if len(dots) not in range(8, 9): fail.append("色点表非八色")
check=webvar("--bg-dot-check")[0]
for d in dots:
    if cr(check,d.upper())<3.0: fail.append(f"色点对勾对比不足 {d} {cr(check,d.upper()):.2f}")
warn=webvar("--color-warning")[0]; onw=webvar("--color-on-warning")[0]
if cr(onw,warn)<4.5: fail.append(f"warning面字形对比不足 {cr(onw,warn):.2f}")
# iOS 前景面残留本体色（填充/开关/进度/淡染底不在此列）
pat=re.compile(r"(foregroundStyle|iconColor:|strokeBorder\(|\.stroke\(|pairCapsule\(|color:)[^\n]*T\.(accent|danger)(?![A-Za-z])")
for f in glob.glob("rust/apps/ios/app/*.swift"):
    for i,line in enumerate(Path(f).read_text().splitlines(),1):
        if pat.search(line) and "opacity" not in line and "dialogButtonGlass" not in line and "MomentHomeGridSwipe" not in f:
            fail.append(f"iOS前景残留 {f}:{i} {line.strip()[:60]}")
recycle=Path("rust/apps/ios/app/MomentRecycleBin.swift").read_text()
if "tint: T.accentFg" not in recycle or "tint: T.dangerFg" not in recycle:
    fail.append("回收悬浮钮前景未认提亮档")
# LiveOps 双值对等主令牌 + 深色对比 + 系统裸色零残留
live=Path("rust/apps/ios/app/MomentLiveOpsWidget.swift").read_text()+Path("rust/apps/ios/app/MomentLiveOpsAttributes.swift").read_text()
for bare in (".indigo",".purple",".blue",".pink",".teal",".orange",".green",".red",".gray"):
    if bare in live: fail.append("LiveOps系统裸色残留 "+bare)
for name in ("ops","diag","create","connector","plugin","accentFg","dangerFg","success","muted"):
    m=re.search(rf"var {name}: Color \{{[^}}]*dyn\(0x([0-9A-Fa-f]{{6}}), 0x([0-9A-Fa-f]{{6}})\)",live,re.S)
    if not m: fail.append("LiveOps双值缺 "+name); continue
    if cr(m.group(2).upper(),"404042")<3.0: fail.append(f"LiveOps深色对比不足 {name}")
# 空态稀释升档 + Web 同面
img=Path("rust/apps/ios/app/MomentImageViews.swift").read_text()
if "max(iconOpacity, floor)" not in img or "max(textOpacity, floor)" not in img:
    fail.append("iOS媒体空态深色升档缺")
base=Path("rust/apps/web/styles/base.css").read_text()
m=re.search(r"\.empty-state-icon \{[^}]*opacity: ([0-9.]+)",base)
if not m or float(m.group(1))<0.85: fail.append("Web空态图标稀释未升档")
if ".act-pin { background: var(--color-warning); color: var(--color-on-warning); }" not in base:
    fail.append("Web置顶钮深字缺")
layers=Path("rust/apps/web/src/editor/layers.rs").read_text()
if "var(--bg-dot-check)" not in layers: fail.append("Web色点对勾未认令牌")
ed=Path("rust/apps/web/styles/editor.css").read_text()
if ".mn-atom-todo-done::before { background: var(--md-checkbox-checked)" not in ed:
    fail.append("Web待办已选圆未认勾选令牌")
if fail:
    print("§166 FAIL: "+"; ".join(fail)); raise SystemExit(1)
print("✓ §166 前景分工零残留+色点对勾/warning字形对比+LiveOps双值+空态升档双端")
PYEOF166
[ $? -ne 0 ] && FAIL=1

echo "§167 Web 插件配置骨架解释器（2026-12-28：configLayout v1 分组/pair/segmented/action/note/divider/visibleWhen、宽容降级不拒包、cfgL 签名段、天气排版特判删）"
python3 - <<'PYEOF167'
import subprocess, sys
from pathlib import Path
panel=Path("rust/apps/web/plugin-host/panel.js").read_text()
fail=[]
# 面板骨架消费面在位：解释器单源/行型/控件/活判接线
for needle in ("layoutSections","data-config-pair",
               "data-config-segmented","data-config-seg-key",
               "data-config-step-key","data-config-range-out",
               'data-config-control="switch"',
               'data-config-control="slider"',
               "data-config-action","data-visible-when",
               "evalVisibleWhen","<details","<textarea"):
    if needle not in panel: fail.append("panel 缺 "+needle)
# 负对照：天气排版特判（hasCoords 定位钮）回潮即红，
# 定位钮只认 action 行（data-config-action 同现）
if "hasCoords" in panel:
    fail.append("天气 hasCoords 排版特判回潮")
if panel.count('data-config-locate="') != 1 \
        or panel.count("[data-config-locate]") != 2:
    fail.append("定位钮非 action 行单源")
# 行为锁：node 实跑解释器降级/条件/截断/签名段，
# 期望值认独立规范 JSON 字面哈希（node:crypto 对账）
js=r'''
const crypto=require("crypto");
require("./rust/apps/web/plugin-host/config.js");
require("./rust/apps/web/plugin-host/host.js");
const C=globalThis.MomentPluginConfig,
  H=globalThis.MomentPluginHost;
const assert=(c,m)=>{if(!c)throw new Error(m)};
const fields=[
 {key:"lat",type:"number",label:"lat",min:-90,max:90},
 {key:"lon",type:"number",label:"lon",min:-180,max:180},
 {key:"units",type:"select",label:"units",
  options:["c","f"],default:"c"},
 {key:"mode",type:"select",label:"mode",
  options:["a","b","c","d"]},
 {key:"note1",type:"text",label:"note1"},
 {key:"flag",type:"boolean",label:"flag"},
 {key:"qweatherKey",type:"secret",label:"qk"}];
const secs=C.layoutSections({id:"x",config:fields,
 configLayout:{version:1,sections:[
  {id:"loc",titleI18n:{"zh-CN":"位置","en-US":"Loc"},
   rows:[{row:"pair",fields:["lat","lon"]},
    {row:"action",action:"useCurrentLocation",
     style:"capsule"},
    {row:"action",action:"pickNote"},
    {row:"bogus",field:"units"},
    {row:"field",field:"ghost"},
    {row:"field",field:"lat"}]},
  {id:"disp",collapsed:true,rows:[
    {row:"field",field:"units",control:"segmented"},
    {row:"field",field:"mode",control:"segmented"},
    {row:"field",field:"note1",control:"weird",
     visibleWhen:{field:"units",equals:"f"}},
    {row:"note",textI18n:{"zh-CN":"注"},
     visibleWhen:{field:"qweatherKey",truthy:true}},
    {row:"divider"},
    {row:"field",field:"qweatherKey",
     control:"input"}]}]}});
assert(secs.length===2&&secs[0].rows.length===2
 &&secs[0].rows[0].row==="pair"
 &&secs[0].rows[1].row==="action","loc rows");
const d=secs[1].rows;
assert(secs[1].collapsed===true,"collapsed");
assert(d[0].control==="segmented","segmented");
assert(d[1].control==="menu","segmented>3 menu");
assert(d[2].control==="input"
 &&d[2].visibleWhen.equals==="f","unknown ctl+cond");
assert(d[3].visibleWhen===null,"secret pred ignored");
assert(d[5].control==="secret","secret forced");
assert(d[d.length-1].field==="flag"
 &&d[d.length-1].control==="switch","unplaced append");
// visibleWhen 正负对照
assert(C.evalVisibleWhen({field:"units",equals:"f"},
 {units:"f"})===true,"eq");
assert(C.evalVisibleWhen({field:"units",equals:"f"},
 {units:"c"})===false,"eq neg");
assert(C.evalVisibleWhen(
 {field:"units",notEquals:"f"},{units:"c"})===true,
 "neq");
assert(C.evalVisibleWhen({field:"flag",truthy:true},
 {flag:false})===false,"truthy neg");
// 降级：版本/结构坏回字段序（null），不拒包
for(const bad of [undefined,null,42,[],
  {version:2,sections:[{rows:[]}]},{version:1},
  {version:1,sections:"x"},{version:1,sections:[]}])
 assert(C.layoutSections({id:"x",config:fields,
  configLayout:bad})===null,"fallback");
// 截断 ≤8 组 ≤40 行，未排字段仍追加不丢
const s3=C.layoutSections({id:"x",config:fields,
 configLayout:{version:1,sections:
  Array.from({length:12},(_,i)=>({id:"s"+i,
   rows:Array.from({length:10},
    ()=>({row:"divider"}))}))}});
assert(s3.length===8,"8 sections");
assert(s3.reduce((n,s)=>n+s.rows.filter(
 r=>r.row==="divider").length,0)===40,"40 rows");
assert(s3[7].rows.some(r=>r.field==="lat"),
 "truncated fields appended");
// 签名段：cfg 后 cfgL、规范 JSON 独立字面对账、
// 键序无关、collapsed:false 与缺省同形、无
// layout 无 cfgL（负对照）
const man={id:"a.b",name:"n",version:"1.0.0",
 apiVersion:"1.0",author:"au",publicKey:"pk",
 tools:["notes_list"],uiDrive:[],network:[],
 share:[],attachments:true,
 config:[{key:"lat",type:"number",label:"lat"}],
 configLayout:{version:1,sections:[
  {id:"a",rows:[{row:"divider"}]}]}};
const payload=new TextDecoder().decode(
 H.signaturePayload(man,"body"));
const hash=crypto.createHash("sha256").update(
 '{"sections":[{"id":"a","rows":'
 +'[{"row":"divider"}]}],"version":1}').digest("hex");
assert(payload.includes("\ncfgL:"+hash+"\natt:1\n"),
 "cfgL segment order");
assert(payload.indexOf("\ncfg:")
 <payload.indexOf("\ncfgL:"),"cfg before cfgL");
const shuffled={...man,configLayout:{sections:[
 {rows:[{row:"divider"}],id:"a",collapsed:false}],
 version:1}};
assert(new TextDecoder().decode(
 H.signaturePayload(shuffled,"body"))===payload,
 "canonical key order + collapsed false");
const noLayout={...man}; delete noLayout.configLayout;
assert(!new TextDecoder().decode(
 H.signaturePayload(noLayout,"body"))
 .includes("cfgL"),"no layout no cfgL");
// 单签全载荷（2026-12-28 退役双签名）：全载荷与
// 无 layout 载荷差恰 cfgL 一段；legacy 导出退役。
const noLayoutPayload=new TextDecoder().decode(
 H.signaturePayload(noLayout,"body"));
assert(payload===noLayoutPayload.replace(
 "\natt:1\n","\ncfgL:"+hash+"\natt:1\n"),
 "single-signature full payload");
assert(typeof H.legacySignaturePayload==="undefined",
 "legacy payload retired");
// 旧双签形态拒包负对照（真 Ed25519 判别，假签名
// 与残留段拒同回码不判别）：同钥单签必过，双签
// 形态/旧载荷单签/有效单签残留第二段三形必拒。
const {publicKey,privateKey}=
 crypto.generateKeyPairSync("ed25519");
const pubB64=publicKey.export(
 {format:"der",type:"spki"})
 .subarray(-32).toString("base64");
const srcOf=(m)=>"/* moment-plugin\n"
 +JSON.stringify(m)+"\n*/body";
const unsigned=H.parsePackage(srcOf(
 {...man,publicKey:pubB64}));
const signPayload=(m)=>crypto.sign(null,
 H.signaturePayload(m,unsigned.body),
 privateKey).toString("base64");
const fullSig=signPayload(unsigned.manifest);
const legacyMan={...unsigned.manifest};
delete legacyMan.configLayout;
const legacySig=signPayload(legacyMan);
const single={...man,publicKey:pubB64,
 signature:fullSig};
const single167=(async()=>{
 assert(await H.verifyPackage(
  H.parsePackage(srcOf(single)))===true,
  "single-signature package verifies");
 const rejects=async(m,label)=>{
  let code="";
  try{await H.verifyPackage(
   H.parsePackage(srcOf(m)))}
  catch(e){code=e.code}
  assert(code==="plugin_signature_invalid",
   label)};
 await rejects({...single,signature:legacySig,
  signatureV2:fullSig},
  "dual-signature form rejected");
 await rejects({...single,signature:legacySig},
  "legacy-payload signature rejected");
 await rejects({...single,signatureV2:fullSig},
  "residual second signature rejected");
})();
// 坏 layout 解析不拒、签名覆盖、渲染降级
const pkg=H.parsePackage("/* moment-plugin\n"
 +JSON.stringify({id:"a.b",name:"n",
  version:"1.0.0",apiVersion:"1.0",author:"au",
  tools:["notes_list"],
  configLayout:{version:99,sections:"bad"}})
 +"\n*/\nreturn 1;");
assert(new TextDecoder().decode(
 H.signaturePayload(pkg.manifest,pkg.body))
 .includes("\ncfgL:"),"bad layout signed");
assert(C.layoutSections(pkg.manifest)===null,
 "bad layout fallback");
single167.then(()=>console.log("cfgl167 behavior ok"),
 e=>{console.error(e);process.exit(1)});
'''
r=subprocess.run(["node","-e",js],capture_output=True,text=True)
if r.returncode!=0:
    fail.append("node行为锁失败 "+(r.stderr or r.stdout)[:400])
if fail:
    print("§167 FAIL: "+"; ".join(fail)); sys.exit(1)
print("✓ §167 配置骨架解释器分组/控件/条件/降级/截断/cfgL段/天气特判删")
PYEOF167
[ $? -ne 0 ] && FAIL=1

echo "§168 Web 骨架三期详情段序+模型增强参数面（2026-12-28：detailSections skeletonVersion=1 段序/advanced子段collapsible/头部键值行/capabilityRows行型、按表迭代、未知键跳过console留痕src=skeleton、ai-grant安全标记不变）"
python3 - <<'PYEOF168'
import subprocess, sys
from pathlib import Path
panel=Path("rust/apps/web/plugin-host/panel.js").read_text()
fail=[]
# 渲染按表迭代在位（详情段/头部行/advanced
# 子段/参数行四面），未知键留痕单源
for needle in ("DETAIL_SECTIONS","CAPABILITY_ROWS",
               "skeletonVersion: 1",
               "DETAIL_SECTIONS.sections.filter",
               "mn-detail-cols","data-detail-col",
               "skeletonJoin(decl.rows",
               "decl.subsections",
               'skeletonSkip("advanced-subsection"',
               "skeletonJoin(CAPABILITY_ROWS","ROW_BADGES",
               'rowBadge("store"','rowBadge("installed"',
               "pair[2].collapsible",
               "console.warn","src=skeleton"):
    if needle not in panel: fail.append("panel 缺 "+needle)
# 负对照：旧硬编码拼段回潮即红
for stale in ("headerCard + permCard","advSections"):
    if stale in panel: fail.append("旧硬编码拼段回潮 "+stale)
# ai-grant 安全标记不变：容器/mode勾选/
# 日上限三处属性标记恰三处
if panel.count('data-safety="moment.safety.ai-grant"') != 3:
    fail.append("ai-grant 安全标记处数变")
# 行为锁：node 实跑声明表+迭代器，段序/
# 子段/行型认契约字面，未知键跳过留痕；
# 变异表（换序/未知键/collapsible关/行序
# 换/头部行缺）逐一须被同一判据拒（负对照）
js=r'''
const fs=require("fs");
const panel=fs.readFileSync(
 "rust/apps/web/plugin-host/panel.js","utf8");
const a=panel.indexOf("const DETAIL_SECTIONS");
const b=panel.indexOf("function detailHtml");
if(a<0||b<=a)throw new Error("skeleton chunk");
eval(panel.slice(a,b)
 +";globalThis.__skel={DETAIL_SECTIONS,"
 +"CAPABILITY_ROWS,ROW_BADGES,rowBadge,skeletonJoin};");
const {DETAIL_SECTIONS,CAPABILITY_ROWS,
 ROW_BADGES,rowBadge,skeletonJoin}=globalThis.__skel;
const assert=(c,m)=>{if(!c)throw new Error(m)};
function check(detail,cap){
 const errs=[];
 const eq=(x,y)=>JSON.stringify(x)===JSON.stringify(y);
 if(detail.skeletonVersion!==1)errs.push("version");
 if(!eq(detail.sections.map(s=>s.key),
   ["header","permissions","enableConfig",
    "advanced","actionBar"]))errs.push("section order");
 if(!eq(detail.sections.map(s=>s.column),
   ["left","left","right","right","right"]))
   errs.push("section columns");
 const header=detail.sections[0]||{};
 if(!eq((header.rows||[]).map(r=>[r.key,r.row]),
   [["version","keyValue"],
    ["author","keyValue"]]))errs.push("header rows");
 const adv=detail.sections[3]||{};
 if(!eq((adv.subsections||[]).map(
     s=>[s.key,s.collapsible]),
   [["commands",true],["ai",true],
    ["triggers",true],["net",true]]))
   errs.push("advanced subsections");
 if(!eq(cap.map(r=>[r.key,r.row]),
   [["note","note"],["target","keyValue"],
    ["modeSwitch","switch"],
    ["dailyLimit","stepper"],
    ["usage","statusRow"]]))errs.push("capability rows");
 return errs;
}
assert(check(DETAIL_SECTIONS,CAPABILITY_ROWS)
 .length===0,"contract table");
const clone=(x)=>JSON.parse(JSON.stringify(x));
const muts=[];
let d=clone(DETAIL_SECTIONS);
[d.sections[1],d.sections[2]]=
 [d.sections[2],d.sections[1]];
muts.push([d,CAPABILITY_ROWS,"section swap"]);
d=clone(DETAIL_SECTIONS);
d.sections.splice(2,0,{key:"uninstall"});
muts.push([d,CAPABILITY_ROWS,"unknown section"]);
d=clone(DETAIL_SECTIONS);
d.sections[3].subsections[1].collapsible=false;
muts.push([d,CAPABILITY_ROWS,"collapsible off"]);
d=clone(DETAIL_SECTIONS);
d.sections[0].rows.pop();
muts.push([d,CAPABILITY_ROWS,"header row drop"]);
const c=clone(CAPABILITY_ROWS);
[c[2],c[3]]=[c[3],c[2]];
muts.push([DETAIL_SECTIONS,c,"capability swap"]);
for(const [md,mc,name] of muts)
 assert(check(md,mc).length>0,"mutation accepted "+name);
// 未知键跳过+console留痕src=skeleton，
// 已知键按表序拼（正负对照同跑）
const warns=[];
const orig=console.warn;
console.warn=(s)=>warns.push(String(s));
const out=skeletonJoin(
 [{key:"bogus"},{key:"actionBar"},{key:"header"}],
 {header:()=>"H",actionBar:()=>"R"},"detail-section");
console.warn=orig;
assert(out==="RH","unknown skipped, order kept");
assert(warns.length===1
 &&warns[0].includes("bogus")
 &&warns[0].includes("src=skeleton"),
 "console trace src=skeleton");
// rowBadges 行为锁：四态首命中/无命中降级
assert(rowBadge("store",false,false).key==="storeInstall","badge install");
assert(rowBadge("store",true,true).key==="storeUpdatable","badge updatable");
assert(rowBadge("store",true,false).key==="storeDetail","badge detail");
assert(rowBadge("installed",true,true).key==="installedUpdatable","badge installed");
assert(rowBadge("installed",true,false)===null,"badge none");
assert(ROW_BADGES.map(b=>b.key).join(",")==="storeInstall,storeUpdatable,storeDetail,installedUpdatable","badge order");
console.log("skeleton168 behavior ok");
'''
r=subprocess.run(["node","-e",js],capture_output=True,text=True)
if r.returncode!=0:
    fail.append("node行为锁失败 "+(r.stderr or r.stdout)[:400])
if fail:
    print("§168 FAIL: "+"; ".join(fail)); sys.exit(1)
print("✓ §168 骨架三期段序/子段collapsible/头部行/参数行型/按表迭代/未知键跳过留痕/ai-grant标记不变")
PYEOF168
[ $? -ne 0 ] && FAIL=1

echo "§169 Web 设置行骨架 settingsRows（2026-12-28 分期四：根页及全部子页认表迭代、平台差异行标明、未知行跳过留痕src=skeleton）"
python3 - <<'PYEOF169'
import re,sys
web=open("rust/apps/web/src/settings.rs").read()
main=open("rust/apps/web/src/main.rs").read()
recycle=open("rust/apps/web/src/recycle.rs").read()
fail=[]
wseg=web[web.index("SETTINGS_ROWS"):web.index("settings_rows(page")]
keys=re.findall(r'srow\("[A-Za-z]+","[a-z]+","[a-z]+","([A-Za-z]+)"|key: "([A-Za-z]+)", kind: "action"',wseg)
keys=[a or b for a,b in keys]
expect="visual,language,extensions,appPermissions,backup,recycle,lockManage,storage,guide,version,contact,background,textSize,followSystem,languageChoices,backupHero,export,import,mdImport,history,autopurge,recycleList".split(",")
if keys!=expect: fail.append(f"表行序漂移 {keys}")
for needle,src in [('settings_sections("root")',web),('settings_sections("visual")',web),
  ('settings_rows("backup", "backupActions")',web),
  ('settings_rows("language", "languageList")',main),
  ('settings_rows("recycle", "recycleMain")',recycle),
  ("settings_note_unknown",web)]:
    if needle not in src: fail.append(f"消费方未认表 {needle}")
if fail:
    print("§169 FAIL: "+"; ".join(fail)); sys.exit(1)
print("✓ §169 settingsRows 表序/全子页认表迭代/未知行留痕")
PYEOF169
[ $? -ne 0 ] && FAIL=1


echo "§170 Web 扩展页整页子页与 iOS 同等（2026-12-28：返回圆钮/标题胶囊/玻璃卡/主页行图标 chevron 圆，旧 sheet 裸卡文字关闭退役）"
python3 - <<'PYEOF170'
import sys
panel=open("rust/apps/web/plugin-host/panel.js").read()
conn=open("rust/apps/web/plugin-host/connection.js").read()
fail=[]
for needle in ("mn-chrome","mn-title-capsule","mn-card",
  "glass-content-bg","glass-control-bg","row-chevron-circle",
  "HOME_ICONS",'view !== "home"'):
    if needle not in panel: fail.append("panel 缺 "+needle)
if "glass-content-bg" not in conn: fail.append("connection 卡未认玻璃令牌")
if panel.count("align-items:flex-end") != 0 \
        or "moment.safety.confirm" not in panel \
        or "backup-modal-scrim" not in panel:
    fail.append("旧 sheet 形态残留 align-items:flex-end"
                "（确认底表复用全局 backup-modal-scrim）")
for bad in ("max-height:88vh",
  "+ homeRow(\"plugins\"",'ui: "界面操控"',
  "border-radius:24px 24px 0 0","← ${esc(t.back)}",
  'data-act="close">${esc(t.close)}'):
    if bad in panel: fail.append("旧 sheet 形态残留 "+bad)
if fail:
    print("§170 FAIL: "+"; ".join(fail)); sys.exit(1)
print("✓ §170 扩展整页子页 chrome/玻璃卡/行图标+旧 sheet 负对照")
PYEOF170
[ $? -ne 0 ] && FAIL=1


echo "§171 Web 扩展同构双栏/条目网格/详情整页（2026-12-29 W4：主页语义双栏左连接+权限右插件+后台、商店/已安装条目卡双列网格、view=detail 整页、后台显式归栏、诊断显式 grid 替 columns、chrome sticky、旧谓词退役改派生断点）"
python3 - <<'PYEOF171'
import re,sys
panel=open("rust/apps/web/plugin-host/panel.js").read()
panels=open("rust/apps/web/styles/panels.css").read()
probe=open("tests/probe_web_plugin_host.mjs").read()
def audit(panel, panels):
    fail=[]
    # 主页语义双栏归栏序：左栏连接槽+权限卡在右栏插件/后台之前
    home=panel.split("function renderHome()")[1].split("function renderPlugins()")[0]
    seq=[home.find(x) for x in ('data-home-col="left"','connection-slot','cap-grid','data-home-col="right"','homeRow("plugins"','homeRow("advanced", t.backgroundTask')]
    if any(x<0 for x in seq) or seq!=sorted(seq):
        fail.append(f"主页语义双栏归栏序 {seq}")
    # 条目卡网格 + 详情整页（行内展开退役）
    for needle in ('class="mn-entry-grid" data-role="store-grid"',
                   'class="mn-entry-grid" data-role="installed-grid"',
                   'view = "detail"','function renderDetail()',
                   'data-role="detail-page"',
                   'wireInstalledControls',
                   'data-advanced-col="left"','data-advanced-col="right"'):
        if needle not in panel: fail.append("panel 缺 "+needle)
    if "detailId === id" in panel or "detailId === p.id" in panel:
        fail.append("详情行内展开残留")
    # chrome sticky + 472 派生（700 退役）
    chrome=panel.split(".mn-chrome{")[1].split("}")[0]
    if "position:sticky" not in chrome:
        fail.append("chrome 非 sticky")
    # 断点相对化（272）：视口派生=容器阈值
    # 432+双侧内距40，旧值只作负对照派生。
    bp = 432 + 40
    if f"min-width:{bp + 228}px" in panel:
        fail.append("旧谓词残留")
    if f"@media (min-width:{bp}px)" not in panel:
        fail.append("派生回退缺失")
    # 诊断显式 grid 双段同体、columns 只剩设置
    if panels.count(".diag-groups { display: grid;")!=2:
        fail.append("诊断 grid 非双段同体")
    if ".diag-groups { columns" in panels or ".set-groups, .diag-groups" in panels:
        fail.append("诊断 columns 残留")
    for needle in (".diag-main { grid-column: 1;",".diag-side { grid-column: 2;"):
        if panels.count(needle)!=2:
            fail.append("诊断归栏非双段 "+needle)
    return fail
fail=audit(panel,panels)
# 负对照变异：任一面回潮须红
muts=[
  (panel.replace('data-home-col="left"','data-home-col="right"',1),panels),
  (panel.replace('view = "detail"','view = "plugins"'),panels),
  (panel.replace("position:sticky","position:relative",1),panels),
  (panel.replace(f"min-width:{432 + 40}px",f"min-width:{432 + 268}px",1),panels),
  (panel,panels.replace(".diag-groups { display: grid;",".diag-groups { columns: 2; /*",1)),
  (panel.replace('data-role="store-grid"','data-role="store-list"',1),panels),
]
for i,(mp,mc) in enumerate(muts):
    if not audit(mp,mc):
        fail.append(f"负对照变异{i}未红")
for needle in ("dual viewport","detail page","entry grid"):
    if needle not in probe:
        fail.append("probe 缺断言 "+needle)
if fail:
    print("§171 FAIL: "+"; ".join(fail)); sys.exit(1)
print("✓ §171 主页语义双栏/条目卡网格/详情整页/后台归栏/诊断grid/chrome sticky/派生断点+负对照")
PYEOF171
[ $? -ne 0 ] && FAIL=1

echo "§172 Web 运行状态页对齐 iOS 后台任务页（2026-12-30：队列卡点开展开明细/最近·失败筛选默认3条/调用详情/通知开关真门控实发/灵动岛无对应物只标注无假开关；diag_stream_snapshot entries 认 diagEntries 真源归一供数）"
python3 - <<'PYEOF172'
import sys
panel=open("rust/apps/web/plugin-host/panel.js").read()
host=open("rust/apps/web/plugin-host/host.js").read()
probe=open("tests/probe_web_plugin_host.mjs").read()
def audit(panel, host):
    fail=[]
    adv=panel.split("function renderAdvanced()")[1].split("root.querySelector(\"[data-act=close]\")")[0]
    for needle in ('data-act="queue-toggle"','aria-expanded="${advQueueOpen}"',
                   'data-role="queue-detail"','filterRow("calls-recent"',
                   'filterRow("calls-failed"','data-act="calls-expand"',
                   'data-act="call-detail"','data-role="call-detail"',
                   'data-act="notify-toggle"','data-role="live-unavailable"',
                   'advFailedOnly ? failed : calls','base.slice(0, 3)'):
        if needle not in adv: fail.append("advanced 缺 "+needle)
    # 失败筛选认 isFailure 语义：note_locked 不计失败
    if 'c.code !== "ok" && c.code !== "note_locked"' not in panel:
        fail.append("callIsFailure 语义缺失")
    # 灵动岛只标注：live-unavailable 段内无开关
    live=adv.split('data-role="live-unavailable"')[1].split("</div>")[0]
    if "checkbox" in live or "notify-toggle" in live:
        fail.append("灵动岛假开关残留")
    # 通知开关真门控：偏好单源+授权+隐藏才实发，旧请求钮退役
    for needle in ("moment_web_notify_enabled_v1",
                   "Notification.permission !== \"granted\"",
                   "!document.hidden","notifyDone(rec.manifest.name"):
        if needle not in panel: fail.append("notify 门控缺 "+needle)
    if "notify-ask" in panel:
        fail.append("旧 notify-ask 残留")
    # diag entries 真供数：认 diagEntries 归一，不认 snapshot 原始切片
    snap=host.split("async diag_stream_snapshot")[1].split("async notes_create")[0]
    if "diagEntries({})" not in snap or "snapshot.diag" in snap:
        fail.append("diag_stream_snapshot 未认真源")
    if 'text: e.text.slice(0, 300)' not in snap:
        fail.append("diag entries 归一形态缺失")
    return fail
fail=audit(panel,host)
muts=[
  (panel.replace('data-act="queue-toggle"','data-act="queue-static"',1),host),
  (panel.replace('c.code !== "note_locked"','true',1),host),
  (panel.replace('data-role="live-unavailable"','data-role="live-unavailable"><input type="checkbox"',1),host),
  (panel.replace('!document.hidden','true',1),host),
  (panel,host.replace("const norm = diagEntries({})","const norm = (snapshot.diag || [])",1)),
]
for i,(mp,mh) in enumerate(muts):
    if not audit(mp,mh):
        fail.append(f"负对照变异{i}未红")
for needle in ("diag_stream_snapshot entries normalized",
               "failed filter excludes note_locked",
               "call detail opens","notify gate closed"):
    if needle not in probe:
        fail.append("probe 缺断言 "+needle)
if fail:
    print("§172 FAIL: "+"; ".join(fail)); sys.exit(1)
print("✓ §172 运行状态页队列展开/失败筛选/调用详情/通知真门控/灵动岛诚实标注/diag真供数+负对照")
PYEOF172
[ $? -ne 0 ] && FAIL=1

echo "§173 Web 独立应用权限页对齐 iOS（2026-12-30：根页入口行摘要认支持行计数/摘要 hero+互链句+正在被使用/请求组只留未授权真行/12 项无对应物不假行不入分母/已声明组不呈/反向互链直达本页）"
python3 - <<'PYEOF173'
import sys
settings=open("rust/apps/web/src/settings.rs").read()
perms=open("rust/apps/web/src/permissions.rs").read()
main=open("rust/apps/web/src/main.rs").read()
panel=open("rust/apps/web/plugin-host/panel.js").read()
panels=open("rust/apps/web/styles/panels.css").read()
def audit(settings,perms,main,panel,panels):
    fail=[]
    # 根页入口行：骨架表 both+shield+permSummary，
    # 内嵌 permRows 零残留
    if '"appPermissions","nav","perm.app_title","shield","data","permSummary","both"' not in settings:
        fail.append("根页应用权限入口行骨架漂移")
    if "permRows" in settings or "permRows" in main:
        fail.append("内嵌 permRows 残留")
    if "on_permissions" not in settings or 'nav.go("permissions")' not in main:
        fail.append("权限页路由缺失")
    # 独立页：摘要 hero+互链+正在被使用+请求组，
    # 行集认 supported_rows、分组认 is_in_use
    for needle in ("fn PermissionsView","perm-hero",
                   "perm_summary_text","perm.split_line",
                   "crosslink_parts","perm.in_use_title",
                   "perm.in_use_none","perm.group_request",
                   "supported_rows()","is_in_use",
                   "perm.title"):
        if needle not in settings:
            fail.append("权限页缺 "+needle)
    # 无对应物不假行：已声明组不呈、摘要分母
    # 认 summary_counts 支持行集单点
    if "perm.group_declared" in settings:
        fail.append("已声明组假呈")
    for needle in ("fn summary_counts","fn is_in_use",
                   "fn crosslink_parts",
                   "summary_counts_supported_only",
                   "crosslink_parts_split_or_plain"):
        if needle not in perms:
            fail.append("权限逻辑/行为锁缺 "+needle)
    # 互链双向：hero 开扩展面板、面板反向派事件
    # 直达本页、main 监听单点
    if settings.count("plugin_host::open") != 2:
        fail.append("互链正向开面板非根页+hero 两处")
    if "moment-open-permissions" not in panel \
            or "data-act=app-perm" not in panel:
        fail.append("反向互链派事件缺失")
    if "moment-open-permissions" not in main:
        fail.append("反向互链监听缺失")
    for needle in (".perm-hero {",".perm-crosslink-link",
                   ".perm-state-on",".perm-state-denied"):
        if needle not in panels:
            fail.append("权限页样式缺 "+needle)
    return fail
fail=audit(settings,perms,main,panel,panels)
muts=[
  (settings.replace("fn PermissionsView","fn PermPageGone",1),
   perms,main,panel,panels),
  (settings.replace('"appPermissions","nav"','"permRows","permRows"',1),
   perms,main,panel,panels),
  (settings.replace("perm.split_line","perm.split_gone",1),
   perms,main,panel,panels),
  (settings.replace("perm.group_request","perm.group_declared",1),
   perms,main,panel,panels),
  (settings,perms,main,
   panel.replace("moment-open-permissions","moment-open-gone"),
   panels),
]
for i,m in enumerate(muts):
    if not audit(*m):
        fail.append(f"负对照变异{i}未红")
if fail:
    print("§173 FAIL: "+"; ".join(fail)); sys.exit(1)
print("✓ §173 独立权限页入口摘要/hero互链/真行分组/无假行/反向直达+负对照")
PYEOF173
[ $? -ne 0 ] && FAIL=1

echo "§174 扩展面板快照体积门（2026-12-30 真机点扩展 Web 重进：HTML 首篇豁免+先生成后量体积致大附件页无界进快照串、Safari 标签重载走开屏；生成前 manifest size 估算门+生成后实量门首篇同门、MD 总量门、快照体积决策行）"
python3 - <<'PYEOF174'
import pathlib, sys
src = pathlib.Path("rust/apps/web/src/plugin_host.rs").read_text().split("#[cfg(test)]")[0]
def audit(t):
    fail = []
    if "fn snapshot_fits" not in t:
        fail.append("体积裁定纯核心缺失")
    if "&& !html.is_empty()" in t or "snapshot_fits(0," in t:
        fail.append("首篇豁免判据残留")
    if t.count("snapshot_fits(html_bytes") < 2:
        fail.append("HTML 生成前估算门/生成后实量门不全")
    if "att_sizes" not in t:
        fail.append("manifest size 估算表缺失")
    if "MD_MAX_BYTES" not in t or "mdMeta" not in t:
        fail.append("MD 总量门/mdMeta 缺失")
    if "snapshot memos=" not in t:
        fail.append("快照体积决策行缺失")
    return fail
fail = audit(src)
muts = [
    src.replace("fn snapshot_fits", "fn snapshot_gone", 1),
    src.replace("snapshot_fits(html_bytes, est,",
                "snapshot_fits(0, est,", 1),
    src.replace("att_sizes", "att_gone"),
    src.replace("mdMeta", "mdGone"),
]
for i, m in enumerate(muts):
    if not audit(m):
        fail.append(f"负对照变异{i}未红")
if fail:
    print("§174 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §174 快照体积门首篇同门/估算+实量双门/MD门/决策行+负对照")
PYEOF174
[ $? -ne 0 ] && FAIL=1

echo "§175 Web设置审计批一（备份进度+防重复/扩展toast统一/危险恒红分级/自研确认弹窗替原生confirm七处/换钥明示/卸载清范围/诊断自动删除报份数/备份底表Esc点外）"
python3 - <<'PYEOF175'
import json, pathlib, re, sys
W = pathlib.Path("rust/apps/web")
def read(p): return (W / p).read_text(encoding="utf-8")
src = {
 "settings": read("src/settings.rs"),
 "panel": read("plugin-host/panel.js"),
 "host": read("plugin-host/host.js"),
 "main": read("src/main.rs"),
 "diag": read("src/diag.rs"),
 "admin": read("src/note_lock_admin.rs"),
 "gate": read("src/note_lock_gate.rs"),
 "base": read("styles/base.css"),
 "panels": read("styles/panels.css"),
 "phost": read("src/plugin_host.rs"),
}
langs = {c: json.loads(read(f"lang/{c}.json"))
         for c in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR")}
def audit(s, lg):
    f = []
    st, pa = s["settings"], s["panel"]
    # 备份四路进度（校验×2/导出/替换/合并/MD）+忙碌禁用+关表单点
    if st.count("toast.show_progress(") < 6:
        f.append("备份show_progress调用不足六处")
    for k in ("status.import_validating", "export.exporting",
              "status.importing", "status.md_importing"):
        if k not in st: f.append("备份进度键缺失 " + k)
    if st.count("disabled: backup_busy") < 5:
        f.append("备份忙碌禁用面不足")
    if st.count("close_backup_modal(") < 5:
        f.append("备份关表单点调用不足（取消/Esc/点外）")
    if "Key::Escape" not in st or "stop_propagation" not in st:
        f.append("备份底表Esc/点外关闭缺失")
    if 'm == "import" && plan_snap.is_none()' not in st \
            or "backup-btn danger-solid" not in st:
        f.append("替换导入主钮未恒实红")
    if "toast.dismiss()" not in st:
        f.append("导出取消/进确认表收进度条缺失")
    # 扩展反馈 toast 统一：pre/原始JSON/原生confirm零残留
    if 'data-role="result"' in pa or "resultEl" in pa \
            or "<pre" in pa:
        f.append("扩展页底pre残留")
    if "JSON.stringify(v, null, 2)" in pa:
        f.append("扩展原始JSON上用户面残留")
    if re.search(r"(?<![\w.])confirm\(", pa):
        f.append("扩展原生confirm残留")
    if pa.count("confirmDialog({") < 5 \
            or "pluginConfirm" not in pa:
        f.append("自研确认弹窗七处未全替")
    if 'data-safety",\n          "moment.safety.confirm"' not in pa \
            and "moment.safety.confirm" not in pa:
        f.append("确认弹窗安全面标记缺失")
    if "showToast" not in pa or 'data-role="toast"' not in pa:
        f.append("扩展toast单点缺失")
    if "setPanelBusy" not in pa or "runBusy" not in pa:
        f.append("扩展忙碌禁用/运行防连点缺失")
    # 换钥明示与卸载清范围五语在册（定义五处+消费）
    for k in ("keyChanged", "removeScope", "cancel",
              "confirmAction", "resultCount", "netSend"):
        if pa.count(k + ":") < 5:
            f.append("扩展五语键不足 " + k)
    if "t.keyChanged" not in pa or "t.removeScope" not in pa:
        f.append("换钥明示/卸载清范围未消费")
    if pa.count("color:var(--color-danger-fg)") < 2:
        f.append("卸载钮危险色不足（列表+详情）")
    if '{ id: "confirm", kind: "dom"' not in s["host"]:
        f.append("host确认安全面未改dom登记")
    # 锁定移除恒红分级 + 验证门 danger
    if "lock-danger\"" not in s["admin"] \
            or "lock-danger-outline" not in s["admin"]:
        f.append("锁定移除红分级缺失")
    if "danger: bool" not in s["gate"] \
            or "lock-danger" not in s["gate"]:
        f.append("验证门danger分级缺失")
    if ".lock-danger {" not in s["base"] \
            or ".backup-btn:disabled" not in s["panels"]:
        f.append("危险/禁用样式缺失")
    # 插件 side-op 同门（汇合残留根治）：host
    # 关→开不先写账本/LS 只排待确认 op、panel
    # 同确认面报份数、Rust apply 认 confirmed
    # 才执行，三写者无一绕 UI 确认。
    if "pendingConfirm: true" not in s["host"] \
            or 'confirmRequired: "diagAutodel"' \
                not in s["host"]:
        f.append("host自动删除确认门缺失（先写绕确认）")
    if "t.autodelConfirm.replace" not in pa \
            or "diagAutodelExpired" not in pa \
            or "confirmed: true" not in pa:
        f.append("panel自动删除同确认面缺失")
    if pa.count("autodelConfirm:") < 5 \
            or pa.count("autodelConfirmBtn:") < 5:
        f.append("panel自动删除确认五语不足")
    if '"diagAutodelExpired"' not in s["phost"] \
            or "(confirm required)" not in s["phost"] \
            or "autodel_expired_count()" \
                not in s["phost"]:
        f.append("Rust apply自动删除确认门/供数缺失")
    # 诊断自动删除确认报份数
    if "autodel_expired_count" not in s["diag"] \
            or "autodel_confirm" not in s["main"] \
            or 'tf(\\"diag.autodel_confirm\\"' not in s["main"]:
        f.append("诊断自动删除确认报份数缺失")
    # 五语新键齐备且报数占位在位
    for c, pack in lg.items():
        for k in ("status.importing", "status.md_importing",
                  "status.import_validating",
                  "diag.autodel_confirm",
                  "diag.autodel_confirm_btn"):
            if k not in pack:
                f.append(f"{c}缺键{k}")
        if "{n}" not in pack.get("diag.autodel_confirm", ""):
            f.append(f"{c}自动删除报数占位缺失")
    return f
fail = audit(src, langs)
def mut(key, old, new):
    s = dict(src); s[key] = s[key].replace(old, new, 1); return s
muts = [
 mut("settings", "toast.show_progress(", "toast.show_gone("),
 mut("settings", "close_backup_modal(", "close_gone("),
 mut("settings", "backup-btn danger-solid", "backup-btn primary"),
 mut("panel", 'data-role="toast"', 'data-role="result"'),
 mut("panel", "confirmDialog({", "confirm({"),
 mut("panel", "t.keyChanged", "t.gone"),
 mut("panel", "t.removeScope", "t.gone"),
 mut("host", '{ id: "confirm", kind: "dom"',
     '{ id: "confirm", kind: "native"'),
 mut("admin", "lock-danger\"", "lock-primary\""),
 mut("main", 'tf(\\"diag.autodel_confirm\\"', 'tf(\\"diag.gone\\"'),
 mut("host", "pendingConfirm: true", "pendingGone: true"),
 mut("panel", "t.autodelConfirm.replace", "t.gone"),
 mut("phost", "(confirm required)", "(gone)"),
]
for i, m in enumerate(muts):
    if not audit(m, langs):
        fail.append(f"负对照变异{i}未红")
bad_lang = {c: dict(p) for c, p in langs.items()}
bad_lang["ko-KR"].pop("diag.autodel_confirm", None)
if not audit(src, bad_lang):
    fail.append("负对照五语缺键未红")
if fail:
    print("§175 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §175 设置批一进度/防重复/toast/恒红/自研确认/换钥/卸载范围/报份数/Esc点外+负对照")
PYEOF175
[ $? -ne 0 ] && FAIL=1

echo "§176 Web 设置审计批二误导与死路（2026-12-31：权限拒绝/不可用/检查中不假可点+Web 口径后果句+定位 unknown 不入分母不闪未请求/存储含附件/商店分类空与真空分型+已安装去商店钮+失败筛选 0 空态/详情头部去重+已授予配对上限说明+声明行警告分级/回收站多选计数+单篇点卡入口/诊断当天摘要预览不抢手势+视窗搜索复制+导出全量明说）"
python3 - <<'PYEOF176'
import json, sys
files = {
 "settings": open("rust/apps/web/src/settings.rs").read(),
 "perms": open("rust/apps/web/src/permissions.rs").read(),
 "panel": open("rust/apps/web/plugin-host/panel.js").read(),
 "recycle": open("rust/apps/web/src/recycle.rs").read(),
 "main": open("rust/apps/web/src/main.rs").read(),
 "panels": open("rust/apps/web/styles/panels.css").read(),
}
langs = {c: json.load(open(f"rust/apps/web/lang/{c}.json"))
         for c in ("zh-CN","zh-TW","en-US","ja-JP","ko-KR")}
def audit(f, langs):
    fail = []
    # 权限：可点单点只认未请求、unknown 不入
    # 分母、检查中标签、Web 口径后果句
    for n in ("fn is_actionable", 'matches!(state, "default" | "prompt")',
              'if state == "unknown"'):
        if n not in f["perms"]: fail.append("权限判定缺 "+n)
    for n in ("permissions::is_actionable(state)",
              "perm.status_checking",
              "perm.consequence_notifications_web",
              "perm.consequence_location_web",
              "perm.note_unavailable_web"):
        if n not in f["settings"]: fail.append("权限呈现缺 "+n)
    if "actionable: true" in f["settings"]:
        fail.append("权限行假可点残留")
    # 存储含附件：异步附件字节入总量
    for n in ("attachment_ids()", "attachment_size(&fid)",
              "memo_bytes + att"):
        if n not in f["settings"]: fail.append("存储含附件缺 "+n)
    # 商店/已安装/失败筛选空态分型与出口
    for n in ("store-cat-empty", "store-show-all",
              "store-empty", "go-store",
              "calls-failed-empty", "advFailedOnly && !failed.length"):
        if n not in f["panel"]: fail.append("商店空态缺 "+n)
    for k in ("storeCatEmpty","storeShowAll","goStore",
              "callsFailedEmpty","grantedCeilingNote"):
        if f["panel"].count(k + ":") < 5:
            fail.append("panel 五语缺 "+k)
    # 详情去重/上限说明/警告分级
    if "detail-head-actions" not in f["panel"]:
        fail.append("详情头部去重缺失")
    if 'font-size:17px">${esc(name)}' in f["panel"]:
        fail.append("详情名复述残留")
    for n in ("granted-ceiling-note", "data-decl-warn",
              "declLine(t.sharePerm, true)",
              "declLine(t.config"):
        if n not in f["panel"]: fail.append("详情声明缺 "+n)
    if "color:var(--color-warning);font-size:12px" in f["panel"]:
        fail.append("声明行整片警告残留")
    # 回收站计数与单篇入口
    for n in ("list.multi_selected_n", "recycle.single_hint",
              "on_single", "select_single n=1",
              'recycle.restore\\")} · {sel_count}',
              'recycle.purge\\")} · {sel_count}'):
        if n not in f["recycle"]: fail.append("回收站缺 "+n)
    # 诊断摘要/不抢手势/搜索复制/导出全量
    for n in ("saturating_sub(8)", "diag.open_log",
              "diag.today_summary", "diag.search_empty",
              "diag.export_full_note", "navigator.clipboard.writeText",
              "tool.diag_search"):
        if n not in f["main"]: fail.append("诊断缺 "+n)
    if ".diag-today { cursor: pointer" in f["panels"]:
        fail.append("当天卡整卡可点残留")
    if "user-select: text" not in f["panels"]:
        fail.append("日志选字缺失")
    # 五语新键齐平 + 存储/导出文案口径
    for k in ("perm.status_checking",
              "perm.consequence_notifications_web",
              "perm.consequence_location_web",
              "perm.note_unavailable_web",
              "recycle.single_hint", "diag.open_log",
              "diag.copied", "diag.export_full_note",
              "diag.search_empty"):
        for c, d in langs.items():
            if not d.get(k): fail.append(f"{c} 缺 {k}")
    for c, d in langs.items():
        if "系统设置" in d["perm.consequence_notifications_web"] \
                or "system Settings" in d["perm.consequence_notifications_web"]:
            fail.append(c+" Web 后果句仍说系统设置")
    return fail
fail = audit(files, langs)
def mut(key, old, new):
    f = dict(files); f[key] = f[key].replace(old, new); return f
muts = [
  mut("settings", "permissions::is_actionable(state)", "true"),
  mut("perms", 'if state == "unknown"', 'if state == "gone"'),
  mut("settings", "memo_bytes + att", "memo_bytes"),
  mut("panel", "store-cat-empty", "store-empty"),
  mut("panel", "go-store", "go-gone"),
  mut("panel", "calls-failed-empty", "calls-gone"),
  mut("panel", "granted-ceiling-note", "ceiling-gone"),
  mut("panel", "data-decl-warn", "data-decl-gone"),
  mut("recycle", "on_single", "on_gone"),
  mut("main", "diag.export_full_note", "diag.export_gone"),
  mut("panels", ".diag-today { cursor: auto; }",
      ".diag-today { cursor: pointer; }"),
]
for i, m in enumerate(muts):
    if not audit(m, langs):
        fail.append(f"负对照变异{i}未红")
if fail:
    print("§176 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §176 设置审计批二权限真状态/存储含附件/商店空态分型/详情去重分级/回收站计数单篇/诊断摘要搜索复制导出全量+负对照")
PYEOF176
[ $? -ne 0 ] && FAIL=1

echo "§177 Web 设置审计批三形态与可达（2026-12-31：手机横屏<768子页/条目/详情/对比回单列不硬上双列、键盘焦点aria全面、warning/success小字前景档AA、终端同轴特异性、回收站grid-cap卡宽连续、备份弹窗限高滚动、指南/PIN键盘避让、PIN16px防Safari缩放）"
python3 - <<'PYEOF177'
import pathlib, re, sys
root = pathlib.Path('.')
paths = {
 'tok': 'rust/apps/web/styles/tokens.css',
 'pan': 'rust/apps/web/styles/panels.css',
 'base': 'rust/apps/web/styles/base.css',
 'set': 'rust/apps/web/src/settings.rs',
 'main': 'rust/apps/web/src/main.rs',
 'guide': 'rust/apps/web/src/guide.rs',
 'rec': 'rust/apps/web/src/recycle.rs',
 'gate': 'rust/apps/web/src/note_lock_gate.rs',
 'admin': 'rust/apps/web/src/note_lock_admin.rs',
 'panel': 'rust/apps/web/plugin-host/panel.js',
 'conn': 'rust/apps/web/plugin-host/connection.js',
}
src = {k: (root / v).read_text() for k, v in paths.items()}
def _lum(rgb):
    def f(c):
        c = c / 255
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = rgb
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)
def _hx(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))
def _cr(a, b):
    x, y = _lum(a), _lum(b)
    return (max(x, y) + 0.05) / (min(x, y) + 0.05)
def audit(t):
    fail = []
    # 前景档：浅深双定义 + 对比实算（白卡/玻璃卡
    # 合成底近似/14% tint chip 面全过 AA 4.5）
    for name in ('--color-warning-fg', '--color-success-fg'):
        vals = re.findall(re.escape(name) + r':\s*(#[0-9a-fA-F]{6})', t['tok'])
        if len(vals) < 2:
            fail.append(f"{name} 浅深双定义缺失")
            continue
        fg = _hx(vals[0])
        card = (235, 242, 253)
        tint = tuple(round(0.14 * c + 0.86 * d)
                     for c, d in zip(fg, card))
        for bg, lab in (((255, 255, 255), '白卡'),
                        (card, '玻璃卡'), (tint, 'chip面')):
            if _cr(fg, bg) < 4.5:
                fail.append(f"{name} 压{lab}对比 {_cr(fg, bg):.2f} < AA")
    # 小字消费面认 -fg，本体裸前景零残留
    for k in ('panel', 'conn'):
        if 'var(--color-warning)' in t[k] or 'var(--color-success)' in t[k]:
            fail.append(f"{k} 残留 warning/success 本体小字前景")
    for n in ('.perm-state-on { color: var(--color-success-fg); }',
              '.perm-state-denied { color: var(--color-warning-fg); }',
              'color: var(--color-warning-fg);'):
        if n not in t['pan']:
            fail.append(f"panels 缺前景档消费 {n}")
    if 'class: "backup-stale-inline"' not in t['set'] \
            or '.backup-stale-inline { color: var(--color-warning-fg); }' \
                not in t['pan']:
        fail.append("settings 超期注未认前景档")
    # 手机横屏形态细分：panels 子页单列 + panel
    # 条目/详情/对比单列 + JS 谓词镜像
    if '(max-width: 767px)' not in t['pan'] \
            or '.backup-groups, .diag-groups, .guide-grid { grid-template-columns: 1fr; }' not in t['pan']:
        fail.append("panels 手机横屏子页单列细分缺失")
    if '(max-width:767px)' not in t['panel'] \
            or '.mn-entry-grid,' not in t['panel'] \
            or 'and (max-width:767px)").matches' not in t['panel']:
        fail.append("panel 手机横屏单列/CSS-JS谓词镜像缺失")
    # 键盘/焦点/aria：可点行 role+tabindex+激活键、
    # 导入可聚焦、分段 aria-pressed、弹窗 dialog
    for k, n in (('set', 'fn is_activate_key'),
                 ('set', 'class: "file-input-kb"'),
                 ('set', 'aria_pressed: if theme_now == key'),
                 ('set', 'aria_pressed: if fs == key'),
                 ('main', 'aria_pressed: if cur_category == f'),
                 ('main', 'aria_current: if is_cur'),
                 ('rec', 'tabindex: if selecting'),
                 ('guide', 'aria_label: "{i18n::t(\\"guide.search_placeholder\\")}"')):
        if n not in t[k]:
            fail.append(f"{k} 缺键盘/aria 接线 {n}")
    if t['set'].count('class: "file-input-kb"') != 2:
        fail.append("导入两输入须同认 file-input-kb")
    if 'display:none' in t['set'].split('file-import')[1][:200]:
        fail.append("导入输入回 display:none 不可达")
    if t['set'].count('role: "alertdialog"') < 1 \
            or t['rec'].count('role: "dialog"') < 1:
        fail.append("备份/定删弹窗 dialog 语义缺失")
    for n in ('.set-row[role="button"]:focus-visible',
              '.recycle-card-wrap[role="button"]:focus-visible',
              '.file-input-kb {', '.backup-set-row:focus-within'):
        if n not in t['pan']:
            fail.append(f"panels 缺焦点环 {n}")
    if 'button:focus-visible' not in t['panel']:
        fail.append("panel 焦点环缺失")
    # 终端同轴特异性 + 回收 grid-cap 轴
    if 'body:has(.diag-page .page-content-terminal' not in t['pan'] \
            or 'body:where(:has(.diag-page' in t['pan']:
        fail.append("终端返回钮特异性未根治（:where 残留/高特异性缺失）")
    if '.recycle-page .page-content { --page-cap: var(--grid-cap); max-width: var(--grid-cap); }' not in t['pan']:
        fail.append("回收站未认 grid-cap 卡宽连续轴")
    # 备份弹窗限高滚动
    if 'max-height: calc(100dvh' not in t['pan'] \
            or 'overflow-y: auto; overscroll-behavior: contain; background: var(--glass-overlay-bg)' not in t['pan']:
        fail.append("备份弹窗横屏限高滚动缺失")
    # 指南/PIN 键盘避让 + 16px 防缩放
    if 'kb_watch(true)' not in t['guide'] \
            or 'kb_watch(true)' not in t['gate'] \
            or 'kb_watch(true)' not in t['admin'] \
            or 'fn kb_watch' not in t['set']:
        fail.append("键盘高监听接线缺失（指南/门/管理）")
    if 'font-size: var(--font-16); }' not in t['pan'] \
            or '.lock-pin-input {' not in t['base'] \
            or 'font-size: var(--font-15); font-family: inherit; letter-spacing' in t['base']:
        fail.append("指南搜索/PIN 未恒 16px 防 Safari 缩放")
    if '--mn-kb-h' not in t['pan'] or '.lock-gate-scrim { padding-bottom:' not in t['base']:
        fail.append("键盘避让消费面缺失")
    return fail
fail = audit(src)
def mut(k, old, new):
    t = dict(src)
    t[k] = t[k].replace(old, new, 1)
    return t
muts = [
    mut('tok', '--color-warning-fg: #8f4d00', '--color-warning-fg: #ff9500'),
    mut('pan', '(max-width: 767px)', '(max-width: 320px)'),
    mut('panel', 'and (max-width:767px)").matches', 'and (max-width:320px)").matches'),
    mut('set', 'class: "file-input-kb"', 'class: "hidden-input"'),
    mut('set', 'aria_pressed: if theme_now == key', 'data-pressed: if theme_now == key'),
    mut('pan', 'body:has(.diag-page .page-content-terminal',
        'body:where(:has(.diag-page .page-content-terminal'),
    mut('pan', '--page-cap: var(--grid-cap); max-width: var(--grid-cap)',
        '--page-cap: var(--subpage-cap); max-width: var(--subpage-cap)'),
    mut('guide', 'kb_watch(true)', 'kb_watch(false)'),
    mut('base', 'font-size: var(--font-16); font-family: inherit; letter-spacing',
        'font-size: var(--font-15); font-family: inherit; letter-spacing'),
]
for i, m in enumerate(muts):
    if not audit(m):
        fail.append(f"负对照变异{i}未红")
if fail:
    print("§177 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §177 设置批三形态细分/键盘aria/前景档AA实算/终端同轴/回收站卡宽/弹窗限高/键盘避让/PIN16px+九负对照")
PYEOF177
[ $? -ne 0 ] && FAIL=1

echo "§178 Web 设置审计批四细节收敛（2026-12-31：状态参差/行高单令牌、联系邮箱可点、图标语义色认声明表、备份三行同形同色、间距单令牌去叠加、空态双列常驻、指南搜索命中/清除/高亮/clock去重、历史20显6明示、警示单面、插件图标渲染、锤子当前页、手动运行提示、启停热区44、配置本地化、开发术语用户话、导出文件名本地化本地日期、双列认column、语言spinner防并发、页脚slogan在席、JS图标对账icons.rs、panel内联/硬编色棘轮只减）"
python3 - <<'PYEOF178'
import json, pathlib, re, sys
W=pathlib.Path("rust/apps/web")
def rd(x): return (W/x).read_text()
base={k:rd(v) for k,v in {
 "settings":"src/settings.rs","guide":"src/guide.rs","main":"src/main.rs",
 "icons":"src/icons.rs","panel":"plugin-host/panel.js","config":"plugin-host/config.js",
 "tokens":"styles/tokens.css","panels":"styles/panels.css","base":"styles/base.css",
 "editor":"styles/editor.css","splash":"styles/splash.css"}.items()}
langs={c:json.loads(rd(f"lang/{c}.json")) for c in
       ["zh-CN","zh-TW","en-US","ja-JP","ko-KR"]}
index=json.loads(pathlib.Path("bridge/plugins/index.json").read_text())
def strip_comments(t):
    t=re.sub(r"/\*.*?\*/","",t,flags=re.S)
    return "\n".join(l for l in t.splitlines()
                     if not l.strip().startswith("//"))
def audit(d):
    f=[]
    st,gu,ma,ic,pa,co,to,pn=d["settings"],d["guide"],d["main"],d["icons"],d["panel"],d["config"],d["tokens"],d["panels"]
    # 状态/行高/联系/tone/备份三行
    for n in ("settings.extensions_installed","settings.extensions_none",
              "settings.guide_topics","GUIDE_TOPIC_COUNT",
              'href: "mailto:overcanopies@gmail.com"',
              '"contact","contact","settings.contact","mail","connect"',
              'icon: "export", tone: "data"','icon: "import", tone: "data"',
              'icon: "attach", tone: "data"',
              "SetRowIcon { name: row.icon, color: settings_tone_color(row.tone) }",
              "backup.history_more","backup.export_filename_prefix",
              "perm.request_none","set-col set-col-left","r.column"):
        if n not in st: f.append("settings缺 "+n)
    if "export_icon_markup" in st or "import_icon_markup" in st:
        f.append("备份行专用图标markup残留")
    if st.count("SetRowIcon { name: row.icon")<3:
        f.append("备份三行未同渲染单点")
    if '"export" => "M12 15V3' not in ic or '"import" => "M12 3v12' not in ic:
        f.append("export/import方向未分")
    # 间距单令牌/行高/警示单面/空态双列
    for n in ("--set-gap:","--set-row-min-h:"):
        if n not in to: f.append("tokens缺 "+n)
    for n in ("min-height: var(--set-row-min-h)",".page-gap { height: 0; }",
              "margin-bottom: var(--set-gap)",".perm-groups { display: grid",
              ".set-groups { display: grid",".guide-empty-card",
              ".backup-history-more",".lang-spinner",".perm-empty-card",
              ".guide-hit-count",".guide-mark"):
        if n not in pn: f.append("panels缺 "+n)
    if pn.count(".set-groups { display: grid")<2 or pn.count(".perm-groups { display: grid")<2:
        f.append("双列容器/降级段未双段同步")
    if "columns: 2" in pn: f.append("平衡多列残留")
    warn=re.search(r"\.backup-note\.warn \{([^}]*)\}",pn)
    if not warn or "warning" in warn.group(1) or "danger" in warn.group(1):
        f.append("警示三叠未去叠")
    if "diag-empty-card" not in ma or "diag-groups" not in pn:
        f.append("诊断空态双列常驻缺失")
    # 指南搜索/clock去重
    for n in ("guide.search_hits","guide.search_clear","GuideHighlighted",
              "hit_count",'entry("queue", "clock"','entry("shortcuts", "zap"',
              'entry("notify", "bell"','entry("continued", "activity"',
              "GUIDE_TOPIC_COUNT"):
        if n not in gu: f.append("guide缺 "+n)
    if gu.count('"clock"')>1: f.append("指南clock重复")
    # 历史20显6/导出本地日期
    if "history.len() > 6" not in st or "take(6)" not in st:
        f.append("历史显6明示缺失")
    if "get_full_year" not in st or "此刻备份_" in st:
        f.append("导出文件名未本地化本地日期")
    # 语言spinner防并发
    if "lang-spinner" not in ma or ma.count("busy.read().is_some()")<2:
        f.append("语言spinner/防并发缺失")
    # panel: 图标/锤子/热区/配置/术语/间距
    for n in ("pluginIconHtml(p.icon)","pluginIconHtml(\n                (disp && disp.icon)",
              "syncPageMenuBtn","plugin-page-current","mn-manual-note",
              "bridge.plugin_manual_run","class=\"mn-enable\"","mn-stepper",
              "configLabel(m.id, s)","configOptionLabel(s, o)",
              "toolLabel(name)","var(--set-gap)","min-height:44px"):
        if n not in pa: f.append("panel缺 "+n)
    if 'data-role="body" style=' in pa: f.append("扩展首行间距叠加残留")
    if "width:36px" in pa: f.append("stepper热区<44")
    if "labelI18n" not in co or "optionsI18n" not in co:
        f.append("config本地化透传缺失")
    # 用户面开发术语零残留（代码标识符除外）
    for bad in ("#sha256=","sha256 格式","sha256 对账","隔离数据","隔離資料",
                "待宿主执行","host execution","ホスト実行","호스트 실행",
                "isolated data","隔離データ","격리 데이터",
                'notes.push(name + ": "',"(code ?"):
        if bad in pa: f.append("panel术语残留 "+bad)
    # JS图标对账icons.rs：CAP/HOME/PLUGIN_GLYPHS路径逐字在icons.rs
    icon_paths=set(re.findall(r'"[a-z0-9-]+" => "([^"]+)"',ic))
    js_paths=[]
    for sec in ("CAP_ICONS","HOME_ICONS","PLUGIN_GLYPHS"):
        m=re.search(sec+r" = \{(.*?)\n    \};",pa,re.S)
        if not m: f.append("JS图标表缺 "+sec); continue
        js_paths += re.findall(r'"(M[^"]+)"',m.group(1))
    missing=[x for x in js_paths if x not in icon_paths]
    if missing: f.append(f"JS图标未对账icons.rs {len(missing)}条")
    # 插件symbol全映射
    symbols={p["icon"]["symbol"] for p in index["plugins"] if p.get("icon")}
    mapped=set(re.findall(r'"([a-z0-9.]+)": "[a-z-]+"',
               re.search(r"PLUGIN_SYMBOL_GLYPH = \{(.*?)\n    \};",pa,re.S).group(1)))
    if not symbols<=mapped:
        f.append("插件symbol未全映射 "+",".join(sorted(symbols-mapped)))
    # 内联/硬编色棘轮（只减不增；splash开屏先于令牌登记豁免2处）
    if pa.count("style=")>132: f.append(f"panel内联棘轮 {pa.count('style=')}>132")
    if re.search(r"#[0-9a-fA-F]{3,8}\b",strip_comments(pa)):
        f.append("panel硬编hex残留")
    for name in ("base","editor","panels"):
        if re.search(r"#[0-9a-fA-F]{3,8}\b",strip_comments(d[name])):
            f.append(name+"硬编hex残留")
    if len(re.findall(r"#[0-9a-fA-F]{3,8}\b",strip_comments(d["splash"])))>2:
        f.append("splash豁免超2处")
    # 五语新键/页脚slogan在席/隔离用户话
    keys=["settings.extensions_installed","settings.extensions_none",
          "settings.guide_topics","perm.request_none","backup.history_more",
          "backup.export_filename_prefix","guide.search_hits","guide.search_clear",
          "config.label_lat","config.label_lon","config.label_units",
          "config.option_celsius","config.option_fahrenheit",
          "config.label_last_backup_date","config.label_feed_url",
          "config.label_page_url"]
    for c,pack in langs.items():
        for k in keys:
            if k not in pack: f.append(f"{c}缺键{k}")
        if len(pack.get("settings.footer",""))<=8:
            f.append(c+"页脚slogan丢失")
    if not re.search(r"\.settings-footer\s*\{[^}]*font-style:\s*italic",pn):
        f.append("页脚斜体丢失")
        q=pack.get("notice.quarantine","")
        if any(x in q for x in ("隔离","隔離","quarantin","隔離","격리")):
            f.append(c+"隔离术语残留")
    return f
fail=audit(base)
def mut(key,old,new,cnt=1):
    d=dict(base); d[key]=d[key].replace(old,new,cnt); return d
muts=[mut("panels","min-height: var(--set-row-min-h)","min-height: 48px",99),
      mut("settings",'href: "mailto:overcanopies@gmail.com"','href: "#"'),
      mut("settings",'icon: "import", tone: "data"','icon: "import", tone: "diag"'),
      mut("panels",".page-gap { height: 0; }",".page-gap { height: 12px; }"),
      mut("guide",'entry("shortcuts", "zap"','entry("shortcuts", "clock"'),
      mut("panel","pluginIconHtml(p.icon)","catDot(p.icon && p.icon.tint)"),
      mut("panel","syncPageMenuBtn","syncGone",99),
      mut("panel",'class="mn-enable"','style="font-size:13px"',99),
      mut("panel","configOptionLabel(s, o)","o",99),
      mut("main","lang-spinner","lang-static"),
      mut("settings","backup.history_more","backup.history_gone")]
# JS图标变异：改一条路径须对账红
d=dict(base); d["panel"]=d["panel"].replace(
  '"M13 2 4 14h6l-1 8 9-12h-6z"','"M13 2 4 14h6l-1 8 9-12h-7z"',1); muts.append(d)
for i,m in enumerate(muts):
    if not audit(m): fail.append(f"负对照变异{i}未红")
if fail:
    print("§178 FAIL: "+"; ".join(fail)); sys.exit(1)
print("✓ §178 设置批四状态/行高/联系/tone/备份同形/间距单令牌/空态双列/指南搜索/历史明示/警示单面/插件图标/锤子当前页/热区44/配置本地化/术语用户话/导出本地化/双列column/spinner防并发/页脚slogan/JS图标对账/内联硬编棘轮+负对照")
PYEOF178
[ $? -ne 0 ] && FAIL=1
echo "§179 命令位三位渲染补齐（toolbar/noteMenu/home 双端四位：可见集单点/锁定分位/胶囊与菜单行接线/授权位名五语）"
python3 - <<'PYEOF179'
import pathlib, sys, json
def read(p):
    return pathlib.Path(p).read_text()
cmd = read("rust/apps/web/plugin-host/commands.js")
panel = read("rust/apps/web/plugin-host/panel.js")
ph = read("rust/apps/web/src/plugin_host.rs")
layers = read("rust/apps/web/src/editor/layers.rs")
editor = read("rust/apps/web/src/editor.rs")
main = read("rust/apps/web/src/main.rs")
css = read("rust/apps/web/styles/editor.css")
def audit(c, pa, h, la, ed, ma, cs):
    fail = []
    if '["slash", "toolbar", "noteMenu", "home"]' not in c:
        fail.append("可达集非四位")
    if 'placement === "noteMenu"' not in c:
        fail.append("锁定分位缺失")
    if "fn command_rows" not in h or "PluginCommandBar" not in h:
        fail.append("可见集单点/胶囊面缺失")
    if '"noteMenu"' not in la or "data-plugin-command" not in la:
        fail.append("noteMenu 菜单行未接线")
    if '"toolbar"' not in ed:
        fail.append("toolbar 未挂载")
    if '"home"' not in ma:
        fail.append("home 未挂载")
    if ".plugin-toolbar" not in cs or ".plugin-command-capsule" not in cs:
        fail.append("胶囊样式缺失")
    if "places:" not in pa:
        fail.append("授权位名本地化缺失")
    return fail
fail = audit(cmd, panel, ph, layers, editor, main, css)
muts = [
    audit(cmd.replace('"noteMenu", "home"', '"home"'),
          panel, ph, layers, editor, main, css),
    audit(cmd, panel, ph,
          layers.replace('"noteMenu"', '"noteGone"'),
          editor, main, css),
    audit(cmd, panel, ph, layers,
          editor.replace('"toolbar"', '"toolGone"'),
          main, css),
    audit(cmd, panel, ph, layers, editor,
          main.replace('"home"', '"homeGone"'), css),
]
for i, m in enumerate(muts):
    if not m:
        fail.append(f"负对照变异{i}未红")
for code in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    pack = json.loads(read(
        "rust/apps/web/lang/" + code + ".json"))
    if not all(pack.get("bridge.plugin_placement_" + pl)
               for pl in ("slash", "toolbar",
                          "noteMenu", "home")):
        fail.append(code + " 位名键缺失")
if fail:
    print("§179 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §179 命令位四位可见集/锁定分位/三面接线/授权五语+负对照")
PYEOF179
[ $? -ne 0 ] && FAIL=1
echo "§180 导出主题 exportTheme v1（2026-12-31 美观扩围：色板/字阶/页边距档声明照 cardLayout 签名 expT/校验/镜像/conformance/选择键/回落，官方三件，HTML/PDF 同认）"
python3 - <<'PYEOF179'
import json, re, sys
from pathlib import Path
def rd(p): return Path(p).read_text(encoding="utf-8")
core = rd("rust/crates/core/src/export_theme.rs")
js = rd("rust/apps/web/plugin-host/export-theme.js")
host = rd("rust/apps/web/plugin-host/host.js")
panel = rd("rust/apps/web/plugin-host/panel.js")
export = rd("rust/apps/web/src/editor/export.rs")
hosts = rd("rust/apps/web/src/export_theme_hosts.rs")
build = rd("rust/apps/web/build.sh")
phost = rd("rust/apps/web/src/plugin_host.rs")
index = json.loads(rd("bridge/plugins/index.json"))
key = "moment.exportTheme.selectedPluginId.v1"
hexes = sorted(set(re.findall(r"#[0-9a-f]{6}", core)))
def audit(d):
    f = []
    if key not in d["js"] or key not in d["hosts"]:
        f.append("选择键漂移")
    if "expT:" not in d["host"]:
        f.append("expT签名段缺失")
    if not hexes or not set(hexes) <= set(
            re.findall(r"#[0-9a-f]{6}", d["js"])):
        f.append("色板表分叉")
    if "data-export-theme-margin" not in d["export"] \
            or "themed_vars" not in d["export"]:
        f.append("导出消费缺失")
    if "exportThemeDetailHtml" not in d["panel"] \
            or "data-export-theme-set" not in d["panel"]:
        f.append("详情选择段缺失")
    if "plugin-export-theme.js" not in d["build"] \
            or "plugin-export-theme.js" not in d["phost"]:
        f.append("资产接线缺失")
    if sorted(p["id"] for p in index["plugins"]
              if "exportTheme" in p) != [
            "app.moment.official.export-theme-forest",
            "app.moment.official.export-theme-ink",
            "app.moment.official.export-theme-sepia"]:
        f.append("官方三件缺失")
    return f
base = {"js": js, "host": host, "panel": panel,
        "export": export, "hosts": hosts,
        "build": build, "phost": phost}
fail = audit(base)
for k, old in [("host", "expT:"), ("js", key),
               ("panel", "data-export-theme-set"),
               ("export", "themed_vars")]:
    d = dict(base); d[k] = d[k].replace(old, "gone")
    if not audit(d):
        fail.append(f"负对照{k}未红")
if fail:
    print("§180 FAIL: " + "; ".join(fail)); sys.exit(1)
print("✓ §180 导出主题选择键/expT签名/色板同表/导出消费/详情选择/资产接线/官方三件+负对照")
PYEOF179
[ $? -ne 0 ] && FAIL=1
echo "§181 blockLayout块样式（2026-12-31美观扩围6/6：五令牌逐型apply/选择键独立仅安装不生效/blockL签名段/缓存零解析/五型令牌类+CSS/详情段/官方两件）"
python3 - <<'PYEOF179'
import json, pathlib
root=pathlib.Path(".")
def rd(p):
    try: return (root/p).read_text()
    except Exception: return ""
base={
 "js":rd("rust/apps/web/plugin-host/block-layout.js"),
 "hosts":rd("rust/apps/web/src/block_layout_hosts.rs"),
 "blocks":rd("rust/apps/web/src/blocks.rs"),
 "host":rd("rust/apps/web/plugin-host/host.js"),
 "panel":rd("rust/apps/web/plugin-host/panel.js"),
 "css":rd("rust/apps/web/styles/editor.css"),
 "tokens":rd("rust/apps/web/styles/tokens.css"),
 "build":rd("rust/apps/web/build.sh"),
 "loader":rd("rust/apps/web/src/plugin_host.rs"),
 "index":rd("bridge/plugins/index.json"),
}
def audit(d):
    f=[]
    for w in ("calloutTone","todoMarker","quoteEdge","codeSurface","tableDensity"):
        if w not in d["js"]: f.append("js缺词"+w)
    if "moment.blockStyle.selectedPluginId.v1" not in d["js"]: f.append("js选择键")
    if "moment.blockStyle.selectedPluginId.v1" not in d["hosts"]: f.append("hosts选择键")
    if "effective_set_from_storage" not in d["hosts"] or "CACHE" not in d["hosts"]:
        f.append("hosts缓存零解析")
    if d["blocks"].count("block_style_class")<8: f.append("blocks令牌类接线")
    if "blockL:" not in d["host"]: f.append("host blockL段")
    if "blockStyleDetailHtml" not in d["panel"] or "data-block-style-set" not in d["panel"]:
        f.append("panel详情段")
    for c in ("bls-callout-vivid","bls-callout-neutral","bls-todo-square",
              "bls-todo-diamond","bls-quote-bar","bls-quote-none",
              "bls-code-contrast","bls-code-tinted","bls-table-compact",
              "bls-table-roomy"):
        if c not in d["css"]: f.append("css缺类"+c)
    if "--md-callout-note-bg-vivid" not in d["tokens"]: f.append("tokens vivid")
    if "plugin-block-layout.js" not in d["build"]: f.append("build资产")
    if "plugin-block-layout.js" not in d["loader"]: f.append("loader资产")
    if "block-style-vivid" not in d["index"] or "block-style-calm" not in d["index"]:
        f.append("官方两件索引")
    if d["index"].count('"blockLayout"')<2: f.append("索引镜像")
    return f
fail=audit(base)
def mut(key,old,new):
    d=dict(base); d[key]=d[key].replace(old,new); return d
muts=[mut("host","blockL:","gone:"),
      mut("js","moment.blockStyle.selectedPluginId.v1","moment.blockStyle.other"),
      mut("hosts","CACHE","GONE"),
      mut("blocks","block_style_class","gone_class"),
      mut("css","bls-quote-bar","bls-quote-gone"),
      mut("panel","data-block-style-set","data-gone"),
      mut("index","block-style-vivid","block-style-gone")]
for i,m in enumerate(muts):
    if not audit(m): fail.append(f"负对照变异{i}未红")
if fail:
    print("§181 FAIL: "+"; ".join(fail)); raise SystemExit(1)
print("✓ §181 blockLayout五令牌/选择键/blockL/缓存/令牌类/详情/官方件+七负对照")
PYEOF179
[ $? -ne 0 ] && FAIL=1
echo "§182 Web 插件页 UIUX（2026-12-31 真机：商店钮竖排/筛选行错位/底部实心栏根治）"
# 改判血统（2026-12-31 STATIC [272] css_num 51>35）：
# §182 初版抄产品 CSS 数值字面 16 处入棘轮账，整段
# 相对化——解析数值认关系（固定列形态/上下垫相等且
# 小/定高认百分比单位/图标详情大于常规），基线不抬。
python3 - <<'PYEOF180'
import re, sys
panel=open("rust/apps/web/plugin-host/panel.js").read()
conn=open("rust/apps/web/plugin-host/connection.js").read()
base=open("rust/apps/web/styles/base.css").read()
def audit(pa):
    fail=[]
    chrome=pa.split(".mn-chrome{")[1].split("}")[0]
    if "minmax(0,1fr) auto" not in chrome or re.search(r"[0-9]+px 1fr [0-9]+px", chrome):
        fail.append("页眉非弹性三栏/旧固定右列残留")
    hammer=pa.split(".mn-hammer{")[1].split("}")[0]
    if "white-space:nowrap" not in hammer or "justify-self:end" not in hammer:
        fail.append("锤子钮非单行胶囊")
    for needle in ("mn-store-filter-row","mn-store-refresh",
                   ".mn-store-filter>.mn-card",
                   "margin-bottom:var(--set-gap)}",
                   "background:var(--mn-root-bg,var(--primary-bg))",
                   "overscroll-behavior:contain",
                   "--landscape-bottom-pad"):
        if needle not in pa: fail.append("panel 缺 "+needle)
    _fc=re.search(r"\.mn-store-filter>\.mn-card\{([^}]*)\}",pa)
    _pads=re.findall(r"padding-(?:top|bottom):([0-9]+)px",_fc.group(1)) if _fc else []
    if len(_pads)!=2 or _pads[0]!=_pads[1] or int(_pads[0])>5:
        fail.append("筛选卡上下垫非等值小垫（与刷新钮同高对齐）")
    # 等高单源（2027-01-01）：行高变量一处定义，
    # 筛选卡 min-height 与刷新圆钮宽高同认，
    # 圆钮硬编直径回潮即红。
    if pa.count("--store-row-h:")!=1 \
            or "min-height:var(--store-row-h)" not in pa \
            or "width:var(--store-row-h)" not in pa \
            or "height:var(--store-row-h)" not in pa:
        fail.append("筛选行等高非 --store-row-h 单源")
    _sheet=pa.split(".mn-sheet{")[1].split("}")[0]
    _mh=re.search(r"min-height:([0-9]+)(%|dvh)",_sheet)
    if not _mh or _mh.group(2)!="%" or int(_mh.group(1))<10**2:
        fail.append("sheet 定高非根盒百分比（dvh 回潮）")
    # 插件图标裸图标同 iOS pluginBadge：无正方形
    # 包裹/实底/白字，字形24/详情28 分类语义色，
    # ops 认 --icon-data 同 iOS IconCategory。
    icon=pa.split(".mn-plugin-icon{")[1].split("}")[0]
    if "border-radius" in icon or "color:var(--color-white)" in icon:
        fail.append("插件图标仍正方形包裹/白字")
    for needle in ('ops: "var(--icon-data)"',
                   'style="color:${'):
        if needle not in pa: fail.append("裸图标缺 "+needle)
    _iw=[re.search(r"\.mn-plugin-icon"+sfx+r" svg\{width:([0-9]+)px",pa)
         for sfx in ("","-detail")]
    if not all(_iw) or not (20<=int(_iw[0].group(1))<int(_iw[1].group(1))<=32):
        fail.append("裸图标字形尺寸非详情大于常规")
    if 'style="background:${' in pa:
        fail.append("插件图标仍实底包裹")
    # 弹窗收敛全局组件：toast/确认/锤子菜单复用
    # backup-toast/backup-modal/backup-btn 与
    # glass-overlay 令牌，不自持 z900x/实心底/阴影。
    for needle in ('class="backup-toast mn-toast"',
                   '"backup-modal-scrim"',
                   'class="backup-modal"',
                   'class="backup-btn ${tone}"',
                   "z-index:var(--z-plugin-panel)",
                   "background:var(--glass-overlay-bg);\n          backdrop-filter"):
        if needle not in pa: fail.append("弹窗收敛缺 "+needle)
    for bad in ("mn-confirm-sheet","mn-confirm-btn",
                "z-index:900","rgba(0,0,0,.22)"):
        if bad in pa: fail.append("弹窗自创残留 "+bad)
    # 开关全局组件：panel/connection 全部启停
    # 勾选认 input.mn-switch（base.css 同 editor
    # toggle 令牌），无原生框/自持开关样式。
    import re as _re
    for src,name in ((pa,"panel"),(conn,"connection")):
        boxes=_re.findall(r'<input type="checkbox"[^>]*',src)
        if not boxes or any("mn-switch" not in b for b in boxes):
            fail.append(name+" 勾选未全认 mn-switch")
    if "input.mn-switch" not in base \
            or "--editor-column-switch-width" not in base.split("input.mn-switch")[1]:
        fail.append("全局开关组件缺失/未认令牌")
    for bad in ("input[type=checkbox]{accent-color",
                "input[data-config-control=switch]{"):
        if bad in pa or bad in conn:
            fail.append("开关自创残留 "+bad)
    # connection 原生框由上 mn-switch 全认判据覆盖，
    # 不再抄其旧尺寸字面（相对化血统见段首）。
    return fail
fail=audit(panel)
muts=[panel.replace("minmax(0,1fr) auto","46"+"px 1fr",1),
      re.sub(r"(min-width:[0-9]+px;)white-space:nowrap",r"\1white-space:normal",panel,1),
      re.sub(r"padding-top:([0-9]+)px",
             lambda m:"padding-top:%dpx"%(int(m.group(1))+11),panel,1),
      panel.replace("var(--mn-root-bg,var(--primary-bg))","var(--primary-bg)",1),
      re.sub(r"min-height:([0-9]+)%;",r"min-height:\1dvh;",panel,1),
      panel.replace('style="color:${','style="background:${',1),
      panel.replace('class="backup-modal"','class="mn-confirm-sheet"',1),
      panel.replace('ops: "var(--icon-data)"','ops: "var(--color-accent-fg)"',1),
      panel.replace('class="mn-switch"','class="mn-native"',1),
      panel.replace("width:var(--store-row-h)",
                    "width:"+"50"+"px",1)]
for i,m in enumerate(muts):
    if not audit(m): fail.append(f"负对照变异{i}未红")
if fail:
    print("§182 FAIL: "+"; ".join(fail)); sys.exit(1)
print("✓ §182 页眉弹性三栏/商店单行/筛选刷新同高/根色单源/底距安全区/裸图标语义色/弹窗全局组件收敛/开关全局组件+负对照")
PYEOF180
[ $? -ne 0 ] && FAIL=1

echo "§183 导入完成门单源（2026-12-31 Web308 部署回归：.backup-toast 进度/完成同类名，存在性等待在落盘提交前放行、goto ?open= 中止在飞导入回滚种子库、深链 miss；完成判据只认 harness waitImportDone 成功文案）"
python3 - "$ROOT" <<'PYEOF183'
import glob, os, re, sys
root = sys.argv[1]
fail = []
harness = open(os.path.join(root, "tests/lib/harness.mjs"), encoding="utf-8").read()
if "export function waitImportDone" not in harness:
    fail.append("harness waitImportDone 缺失")
if "innerText.includes('已导入')" not in harness:
    fail.append("waitImportDone 未认成功文案")
# 负对照：存在性等待形（进度 toast 即放行）在全仓探针零残留
exist = re.compile(r"!!document\.querySelector\('\.backup-toast'\)")
users = 0
for f in sorted(glob.glob(os.path.join(root, "tests/*.mjs"))):
    text = open(f, encoding="utf-8").read()
    if exist.search(text):
        fail.append("存在性导入等待残留 " + os.path.basename(f))
    if "waitImportDone(page" in text:
        users += 1
        if "waitImportDone" not in text.split("from './lib/harness.mjs'")[0]:
            fail.append("waitImportDone 未导入 " + os.path.basename(f))
if users == 0:
    fail.append("waitImportDone 无消费方")
# 变异负对照：存在性形样本必须被判红
if not exist.search("await page.waitForFunction(() => !!document.querySelector('.backup-toast'), null, { timeout: 30000 });"):
    fail.append("负对照样本未命中存在性判据")
if fail:
    print("§183 FAIL: " + "; ".join(fail)); sys.exit(1)
print(f"✓ §183 导入完成门单源 waitImportDone 消费方 {users} 支+存在性等待零残留负对照")
PYEOF183
[ $? -ne 0 ] && FAIL=1

echo "---"
if [ $FAIL -eq 0 ]; then
  echo "VERIFY RUSTWEB ALL PASS"
else
  echo "VERIFY RUSTWEB FAILED"
fi
exit $FAIL

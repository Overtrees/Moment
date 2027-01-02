#!/usr/bin/env bash
# Rust Web 构建：cargo release → wasm-bindgen → dist（壳 +
# 语言包）。部署：deploy_api.py dist canopies-moment
# 构建口径（2026-11-28 定案，见 docs/reports/
# fix_sqlite_caliber_restore.md）：生产恒带 MOMENT_SQLITE
# ——sqlite-backend feature 与存储 Worker 构建段是生产
# 形态（纯 SQLite 默认只在带旗标构建下可达），
# 故默认即 1。MOMENT_SQLITE=0 仅本地调试用，其产物禁
# 止部署；2026-11-28 浅色批起生产曾因旗标名漂移静默
# 出默认构建、观察计数停计，勿再以「不带旗标」出包。
set -euo pipefail
export PATH="$HOME/.cargo/bin:$PATH"
WEB_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$WEB_DIR/../.."
# 生成溯源门（feat_web_splash_rust_page）：index.html 是
# moment-gen-index 的构建产物——与生成器输出逐字节不符
# 即停建（防手改产物/改源忘重生成）；开屏渐变/衔接单源
# = src/splash.rs 色码常量，生成器读取派生背板（端点形态断言在 --check）
# （fix_web_splash_single_file，原 splash_art.rs 已并入
# splash.rs 删除、不再是生成产物）。
cargo run --quiet -p moment-gen-index -- --check
# 编辑器资产分片（B 件，2026-12-23）：JS 桥六文件按序
# 拼接 + editor CSS 外置（panels 内嵌）为指纹资产
# editor-asset.<hash>.js，不再内嵌主 wasm（原始约
# 532KB 出关键路径）；hash = 资产内容（世代占位符
# 形态）md5 前 10 位、同时是世代号，wasm 经
# MOMENT_EDITOR_ASSET 编译期锁定同代，资产内嵌世代
# 号供运行时核对（错代有界刷新，见 editor_asset.rs）。
# 桥本体逐字不变、仅包函数形态供 dioxus 通道调用；
# CSS 以 JSON 串注入占位 style#mn-editor-css。
EDITOR_ASSET=$(WEB_DIR="$WEB_DIR" python3 - <<'PYEOF'
import hashlib, json, os, pathlib, re
web = pathlib.Path(os.environ["WEB_DIR"])
bridge = "".join(
    (web / f"src/editor/js/{n}.js").read_text(encoding="utf-8")
    for n in ("core", "selection", "md-session", "canvas", "apply", "drag"))
css = (web / "styles/editor.css").read_text(encoding="utf-8")
# 玻璃滤镜 WebKit 展开（fix_web_glass_frost，build.rs
# expand_webkit_backdrop 双胞胎）：WebKit 前缀版
# backdrop-filter 对 var() 静默失效且别名后置覆盖
# 标准版，-webkit- 版展开为 tokens.css 令牌浅色
# 字面量并前置、标准版保留 var() 后置。未成对
# 声明硬失败，不静默漏面。
tokens = re.sub(r"/\*.*?\*/", " ", (web / "styles/tokens.css").read_text(encoding="utf-8"), flags=re.S)
raw = {}
for decl in tokens.split(";"):
    if ":" in decl:
        name, value = decl.split(":", 1)
        name = name.strip()
        if name.startswith("--") and "-filter" in name:
            raw.setdefault(name, value.strip())
def resolve(name, depth=0):
    assert name in raw, f"玻璃滤镜令牌 {name} 在 tokens.css 无首定义"
    assert depth < 8, f"玻璃滤镜令牌 var 链过深：{name}"
    m = re.fullmatch(r"var\((--[\w-]+)\)", raw[name])
    return resolve(m.group(1), depth + 1) if m else raw[name]
literals = {k: resolve(k) for k in raw}
pair = re.compile(
    r"(?:backdrop-filter:\s*(?P<v1>var\(--[\w-]+\)|none)\s*;\s*-webkit-backdrop-filter:\s*(?P=v1)"
    r"|-webkit-backdrop-filter:\s*(?P<v2>var\(--[\w-]+\)|none)\s*;\s*backdrop-filter:\s*(?P=v2))"
    r"(?=\s*[;}])")
def expand(m):
    value = m.group("v1") or m.group("v2")
    if value == "none":
        return "-webkit-backdrop-filter: none; backdrop-filter: none"
    name = re.fullmatch(r"var\((--[\w-]+)\)", value).group(1)
    assert name in literals, f"玻璃滤镜令牌 {name} 无字面量"
    return f"-webkit-backdrop-filter: {literals[name]}; backdrop-filter: var({name})"
css = pair.sub(expand, css)
assert "-webkit-backdrop-filter: var(" not in css, "展开后仍残留 -webkit-backdrop-filter var() 形态"
body = (
    "window.__mnEditorAssetGen='__GEN__';\n"
    "(function(){var s=document.getElementById('mn-editor-css');"
    "if(!s){s=document.createElement('style');s.id='mn-editor-css';"
    "document.head.appendChild(s);}s.textContent="
    + json.dumps(css, ensure_ascii=False) + ";})();\n"
    "window.__mnEditorBridge=function(dioxus){" + bridge + "\n};\n"
)
gen = hashlib.md5(body.encode("utf-8")).hexdigest()[:10]
name = f"editor-asset.{gen}.js"
(web / ".editor-asset.js").write_text(
    body.replace("__GEN__", gen), encoding="utf-8")
print(name)
PYEOF
)
export MOMENT_EDITOR_ASSET="$EDITOR_ASSET"
SQLITE_BUILD="${MOMENT_SQLITE:-1}"
if [ "$SQLITE_BUILD" = "1" ]; then
  cargo build -p moment-web --target wasm32-unknown-unknown --profile web --features sqlite-backend
else
  cargo build -p moment-web --target wasm32-unknown-unknown --profile web
fi
cd "$WEB_DIR"
# wasm-opt 后优化（2026-12-04 体积根治 govern_wasm_size：
# §8 预算连批告急的根因是构建链缺后优化段——批 13 登记
# 待启用多年未固化，本批落定）。bindgen 产物过 binaryen
# -Oz：主 wasm 实测 −11.8%、Worker −8.7%（Dec-1 生产产物
# 口径），exports 恒等、仅剪未被调用的 import（胶水全量
# 提供、实例化不受影响，node 实证见治理报告）。
# 定位序：$WASM_OPT → PATH → ~/tools/binaryen-133（钉版
# 133，本机/tree/CI 三面同装、sha256 在案）；找不到即停
# 建——不静默跳过（静默跳过会让 §8 误以为治理在位、重蹈
# 旗标漂移静默降级覆辙）。
# 特性开关 = rustc 1.99 wasm32 目标可发集（读侧许可）：
# 不开 --all-features/gc——优化器无从发出目标外构造
# （gc 增益 52 KB 实测在案、按尾部风险不取，见报告）。
WASM_OPT_BIN="${WASM_OPT:-}"
if [ -z "$WASM_OPT_BIN" ]; then
  if command -v wasm-opt >/dev/null 2>&1; then
    WASM_OPT_BIN="$(command -v wasm-opt)"
  elif [ -x "$HOME/tools/binaryen-133/bin/wasm-opt" ]; then
    WASM_OPT_BIN="$HOME/tools/binaryen-133/bin/wasm-opt"
  else
    echo "缺 wasm-opt（binaryen 133）：装到 ~/tools/binaryen-133 或置 WASM_OPT 环境变量" >&2
    exit 1
  fi
fi
WASM_OPT_FLAGS="--enable-bulk-memory --enable-sign-ext --enable-mutable-globals --enable-nontrapping-float-to-int --enable-multivalue --enable-reference-types"
optimize_wasm() {
  "$WASM_OPT_BIN" $WASM_OPT_FLAGS -Oz "$1" -o "$1.opt"
  mv "$1.opt" "$1"
}
rm -rf dist
wasm-bindgen --target web --out-dir dist --out-name moment-web ../../target/wasm32-unknown-unknown/web/moment-web.wasm
optimize_wasm dist/moment-web_bg.wasm
cp index.html dist/index.html
mv .editor-asset.js "dist/$EDITOR_ASSET"
cp manifest.json dist/manifest.json
# 插件宿主资产（首波）：懒加载，不进 SW CORE/冷启路径。
cp plugin-host/share.js dist/plugin-share.js
cp plugin-host/config.js dist/plugin-config.js
cp plugin-host/card-layout-hosts.js dist/plugin-card-layout-hosts.js
cp plugin-host/net.js dist/plugin-net.js
cp plugin-host/attachment-handles.js dist/plugin-attachment-handles.js
cp plugin-host/commands.js dist/plugin-commands.js
cp plugin-host/triggers.js dist/plugin-triggers.js
cp plugin-host/ai.js dist/plugin-ai.js
cp plugin-host/host.js dist/plugin-host.js
cp plugin-host/card-layout.js dist/plugin-card-layout.js
cp plugin-host/connection.js dist/plugin-connection.js
cp plugin-host/card-style.js dist/plugin-card-style.js
cp plugin-host/theme-layout.js dist/plugin-theme-layout.js
cp plugin-host/note-card-style.js dist/plugin-note-card-style.js
cp plugin-host/export-theme.js dist/plugin-export-theme.js
cp plugin-host/icon-pack.js dist/plugin-icon-pack.js
cp plugin-host/block-layout.js dist/plugin-block-layout.js
cp plugin-host/widget.js dist/plugin-widget.js
cp plugin-host/card-cover-music.jpg plugin-host/card-cover-link.jpg dist/
cp plugin-host/panel.js dist/plugin-panel.js
cp plugin-host/relay-client.js dist/plugin-relay-client.js
cp icon-192.png icon-512.png dist/
# 语言包构建期压缩（2026-12-28 体积处置）：源 lang/*.json
# 保持 pretty 可读，dist 副本去空白（五语共省约 23.7KB）；
# 一比一门禁=写出后回读解析与源解析逐键全等，不等停建。
python3 - <<'PYEOF'
import json, pathlib
src = pathlib.Path("lang"); dst = pathlib.Path("dist/lang")
dst.mkdir(parents=True, exist_ok=True)
for f in sorted(src.glob("*.json")):
    data = json.loads(f.read_text(encoding="utf-8"))
    out = json.dumps(data, ensure_ascii=False, separators=(",", ":"))
    assert json.loads(out) == data, f"lang minify mismatch: {f}"
    (dst / f.name).write_text(out, encoding="utf-8")
PYEOF
VER=$(md5sum dist/moment-web_bg.wasm | cut -c1-10)
# 资产指纹 AF：胶水 JS 与 wasm 内容对的 md5 前 10 位。两件
# 产物改内容寻址名（moment-web.<AF>.js / moment-web-<AF>
# _bg.wasm——后缀保留 _bg.wasm，全仓既有 *_bg.wasm glob
# 消费面〔verify §4/§8、归档/回滚/线上核验工具〕零改动），
# index.html 与 sw.js CORE 在 dist 内改指新名；配合
# _headers 的 immutable 长缓存与 sw 的缓存优先分支，热启动
# 不再为 4MB wasm 付网络往返/重下（启动慢根治，见
# docs/reports/fix_web_boot_latency.md）。AF 与 VER 分开：
# VER 是 sw 缓存代戳（wasm md5 口径，verify §4 锁），AF 是
# 「JS+wasm 对」的指纹——只改胶水不改 wasm 时也必须换名。
# 推导定义（verify §22 同口径）：AF 在改名之前对原始内容
# 对计算，胶水内嵌的 wasm 引用随后才被改写为指纹名——自
# 引用内容无法一步自洽，复算时先把指纹名还原裸名再取
# md5，即得同一 AF。
AF=$(cat dist/moment-web_bg.wasm dist/moment-web.js | md5sum | cut -c1-10)
mv dist/moment-web.js "dist/moment-web.$AF.js"
mv dist/moment-web_bg.wasm "dist/moment-web-${AF}_bg.wasm"
[ -f dist/moment-web.d.ts ] && mv dist/moment-web.d.ts "dist/moment-web.$AF.d.ts"
[ -f dist/moment-web_bg.wasm.d.ts ] && mv dist/moment-web_bg.wasm.d.ts "dist/moment-web-${AF}_bg.wasm.d.ts"
sed -i "s/moment-web_bg\.wasm/moment-web-${AF}_bg.wasm/g" "dist/moment-web.$AF.js"
sed -i "s|from './moment-web.js'|from './moment-web.$AF.js'|" dist/index.html
# 链路测速诊断页（netprobe.html，2026-12-23 链路杠杆
# 判别）：独立静态页、手动触发、不进 SW 预缓存、不在
# 产品关键路径；注入当期指纹 wasm 名供真机三组对照
# 测速（单路/同源 8 路/跨源），fetch 带 np=1 令 SW
# 直通网络。
sed "s/__WASM_FILE__/moment-web-${AF}_bg.wasm/" netprobe.html > dist/netprobe.html
# 开屏并行化注入（fix_web_boot_perf，仅 dist 产物、源
# index 不动）：head 内 modulepreload 指纹胶水 + 主
# wasm 单 fetch 承诺（2026-12-23 无痕冷启慢根治）：
# 此前 preload as=fetch 在 WebKit 不被胶水 fetch 复用
# （探针实测主 wasm 三下：preload/SW addAll/glue），
# 改 head 解析期即 fetch 并存承诺、模块脚本 init(承诺)
# 消费同一 Response，单路下载且与 index 解析/胶水
# 执行并行、流式编译不变。带旗标构建另注入存储
# Worker 预热脚本——OPFS directory 预探通过才 spawn
# （易失/无痕上下文 getDirectory 必拒、sqlite 必回
# 落，预热下载存储 wasm 纯争抢；探针拒绝即不 spawn，
# persist 侧同探直进会话降级），persist 桥认领句柄
# （__mnStorageWorker），显式 backend=idb（URL/stored）
# 不预热。预 init（fix_web_boot_under_3s）：spawn 后
# 立即带存量池 id（localStorage moment_pool_v1，判据
# 与主线程 resolve_pool_id 存量分支同形：default 或
# 合法指纹）发 preinit，Worker 解析期即 SAHPool
# install+开库+预载 status/load_all，与主 wasm 编译
# 并行；无存量池 id（首启/已清）不预 init，主线程
# 解析后照常 init——池选择语义零改动。注入点 =
# MN-APP-CONFIG:INJECT 标记后（天气 key 部署注入同
# 标记、互不干扰）。
AF="$AF" SQLITE_BUILD="$SQLITE_BUILD" python3 - <<'PYEOF'
import os, pathlib
af = os.environ["AF"]
import glob
snippets = "".join(
    f'<link rel="modulepreload" href="./{p}"/>'
    for p in sorted(glob.glob("dist/snippets/*/*.js"))
    for p in [p[len("dist/"):]]
)
tags = (
    f'<link rel="modulepreload" fetchpriority="high" href="./moment-web.{af}.js"/>'
    + snippets
    + f"<script>window.__mnWasmUrl='./moment-web-{af}_bg.wasm';window.__mnWasmFetch=fetch(window.__mnWasmUrl,{{priority:'high'}});</script>"
)
if os.environ.get("SQLITE_BUILD") == "1":
    tags += (
        "<script>(function(){try{"
        "var q=new URLSearchParams(location.search).get('backend');"
        "var st=null;try{st=localStorage.getItem('moment_backend_v1');}catch(e){}"
        "if(q==='idb'||(!q&&st==='idb'))return;"
        "var spawn=function(){try{"
        "var w=new Worker('./storage-worker/worker.js',{type:'module'});"
        "w.onerror=function(){window.__mnStorageWorkerError=1;};"
        "window.__mnStorageWorker=w;"
        "var pool=null;try{pool=localStorage.getItem('moment_pool_v1');}catch(e){}"
        "if(pool==='default'||(pool&&/^[A-Za-z0-9-]{1,32}$/.test(pool)))"
        "w.postMessage({id:0,cmd:'preinit',payload:{pool:pool}});"
        "}catch(e){window.__mnStorageWorkerError=1;}};"
        "if(navigator.storage&&navigator.storage.getDirectory){"
        "navigator.storage.getDirectory().then(spawn,function(){window.__mnOpfsUnavailable=1;});"
        "}else{spawn();}"
        "}catch(e){window.__mnStorageWorkerError=1;}})();</script>"
    )
idx = pathlib.Path("dist/index.html")
html = idx.read_text(encoding="utf-8")
marker = "<!-- MN-APP-CONFIG:INJECT -->"
assert marker in html, "index 缺注入标记"
assert "init();" in html, "index 缺 init() 消费点"
html = html.replace(marker, marker + tags, 1)
html = html.replace("init();", "init(window.__mnWasmFetch);", 1)
idx.write_text(html, encoding="utf-8")
PYEOF
sed -e "s/__VERSION__/$VER/" \
    -e "s|\\./moment-web\\.js|./moment-web.$AF.js|" \
    -e "s|\\./moment-web_bg\\.wasm|./moment-web-${AF}_bg.wasm|" \
    -e "s|\\./editor-asset\\.__GEN__\\.js|./$EDITOR_ASSET|" \
    sw.js > dist/sw.js
# 指纹资产 immutable 长缓存（内容寻址、永不变旧）；枢轴
# index.html/sw.js 不在此列，保持平台默认 must-revalidate。
cat > dist/_headers <<EOF
/*
  Cross-Origin-Opener-Policy: same-origin
  Cross-Origin-Embedder-Policy: credentialless
/moment-web.$AF.js
  Cache-Control: public, max-age=31536000, immutable
/moment-web-${AF}_bg.wasm
  Cache-Control: public, max-age=31536000, immutable
/snippets/*
  Cache-Control: public, max-age=31536000, immutable
/$EDITOR_ASSET
  Cache-Control: public, max-age=31536000, immutable
EOF
if [ "$SQLITE_BUILD" = "1" ]; then
  # 存储 Worker（Dedicated Worker + SAHPool + Store 本体，
  # 独立 workspace 的 moment-storage-worker）→
  # dist/storage-worker/；资产进 sw CORE 与主戳同代换版。
  command -v clang >/dev/null || { echo "带旗标构建需要 clang（sqlite-wasm-rs 编 C 侧）" >&2; exit 1; }
  (cd ../storage-worker && cargo build --release --target wasm32-unknown-unknown)
  mkdir -p dist/storage-worker/pkg
  wasm-bindgen --target web --out-dir dist/storage-worker/pkg --out-name moment_storage_worker ../storage-worker/target/wasm32-unknown-unknown/release/moment_storage_worker.wasm
  optimize_wasm dist/storage-worker/pkg/moment_storage_worker_bg.wasm
  cp ../storage-worker/web/worker.js dist/storage-worker/worker.js
  cp ../storage-worker/web/index.html dist/storage-worker/index.html
  # 存储资产 CORE 条目在源 sw.js 单点声明（构建期 sed
  # 追加在并发构建交错时会重复追加，cache.addAll 对
  # 重复请求整批拒绝、SW 安装失败——2026-12-19 两次
  # 实证：AM 部署与线 AI 部署 gaps 探针 SW 注册红）。
else
  # 无旗标调试构建无存储资产：删 CORE 三行防 addAll
  # 整批拒绝（生产恒带旗标，此支不入部署）。
  sed -i "/storage-worker\/worker.js/d; /moment_storage_worker/d" dist/sw.js
fi
echo "dist ready: $(du -sh dist | cut -f1) (wasm $(stat -c%s "dist/moment-web-${AF}_bg.wasm") B)"

#!/usr/bin/env bash
# 文档门禁（2026-11-27 门禁复刻批立）：docs 面的可机械
# 判定项——做成与 verify_rustweb.sh / verify_ios.sh 同式
# 的静态检查。Web CI 与原生组版流程均可直接跑：
#   bash scripts/verify_docs.sh
# 退出码：硬门禁任一失败 1，全过 0（警告不影响退出码）。
#
# 检查面与定级（逐项盘点 docs 实况后定，理由见
# docs/reports/impl_gate_port_i18n.md 的 docs 门禁节）：
#  D1 MD 链接完整性（硬）：语料内相对链接的目标文件
#     必须存在；带 #锚点的链接，锚点须命中目标 MD 的
#     标题（GitHub slug 口径）。存在性判定前剥离 ? 查询
#     参数与 # 片段（查询参数非文件名，见 D1 实现注）。
#     方案示例占位（无 / 且无 . 的裸词、含 … 的省略式）
#     与 scheme 形态不查——scheme 形态按链接形态判据：
#     目标以 URI scheme 起头，或任一路径段恰为纯 scheme
#     记号（如格式示例 url/data: 的尾段 data:）；文件名
#     段不可能是裸 scheme 形（仓内文件名无冒号），故此
#     豁免不放宽真悬空判定（2026-12-03 根治，见 D1 实现
#     注与负对照账）。
#  D2 反引号引用（硬，僵尸键的文档版）：`裸名.md` 须
#     在全仓文档语料（除 node_modules）有同名文件；
#     以 docs/、scripts/、rust/ 开头的根相对路径（支
#     持 {a,b} 展开）须在仓库根存在。其余相对基准不
#     唯一的历史路径（src/…、apps/… 等原版归档工程
#     口径）不可机械判定，不查、只在报告登记。
#     豁免表逐条点名 + 理由（见下方 EXEMPT）：
#     只收「已验真引用/历史记录」两类，不收真悬空。
#  D3 §三生成一致性（硬，2026-12-02 索引 B1 改造改判）：
#     docs/DOCS.md 第三节（证据层名录）须与
#     scripts/gen_docs_index.py 的生成结果逐字一致，
#     且生成结果须过契约环境交叉比（逆序副本树 +
#     LANG=C 子进程复生成逐字一致）——禁止自比自生成，
#     本机口径须与消费方 CI 一致（2026-12-02 增，
#     定因见 fix_ci_docs_index_order_20261202.md）。
#     （生成纪律见 DEVELOPMENT.md 第七章 7.7：§三禁止
#     手写，描述 = 各报告标题行原文）。改判前 D3 为
#     「孤儿报告」警告——生成化后证据层全量自动入册、
#     孤儿判定对 reports 恒空，故退役并改判本项；
#     手改 §三一行即红、重跑生成即绿（负对照账见
#     docs/archive/docs-governance/fix_docs_index_generated_20261202.md）。
#  D4 release 一致性（硬）：release_X.Y.Z.md 命名须
#     合 semver 形；现行版本（build-app2.sh 的
#     CFBundleShortVersionString）的 release 报告须
#     存在；不得有高于现行版本的 release 报告。
#     【提交顺序不变量】D4 判的是同一棵树内「现行版本
#     与其 release 报告并存」——组版时版本号 bump 只在
#     工作树内先行供构建/冒烟，bump 的提交必须与该版
#     release 报告同笔落，否则中间笔 CI 必红（0.9.59/
#     0.9.61/0.9.62 三版 bump 笔全红实证，根因与处置见
#     docs/archive/ci-gates/fix_ci_rustweb.md）。
#  D5 文档结构（硬，2026-12-02 文档结构规范批增，规范
#     正文见 DEVELOPMENT.md 第七章）：元信息分两形态——
#     治理/开发者向文档首个 H2 之前须有头置元信息块
#     （状态【…】+ 适用端【…】）；用户向五份（README
#     双版 + docs/user 三小页）不得有头置块、全文不得
#     有状态行（形态二无状态行，规范 7.1 再改判
#     2026-12-02：状态只活在 DOCS 索引与治理文档）；
#     现行层（DEVELOPMENT 第六章条目 H4 锁内保留除外）
#     不得有 H4 以下标题；现行层中状态为现行的长文
#     （>200 行）须含「本文目录」（DOCS/CHANGELOG 按
#     自身形态豁免，证据层按规范 7.5 只标状态不套骨架）；
#     docs/reports 与 docs/archive 每份文档头 6 行内须
#     有证据/归档状态标注行。
# 不可机械判定面（如「文档不得逐字引用用户原话」属
# 语义判定）不造假门禁，清单见报告。
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
python3 - "$ROOT" <<'PYEOF'
import os, pathlib, re, sys, urllib.parse

ROOT = pathlib.Path(sys.argv[1])
corpus = sorted(ROOT.glob("*.md")) \
    + sorted((ROOT / "docs").rglob("*.md"))
texts = {p: p.read_text(encoding="utf-8") for p in corpus}
fail = False

# 豁免表（逐条点名 + 理由；只收已验真引用与历史
# 记录两类，新增豁免须同步在报告中登记理由）：
EXEMPT_TOKENS = {
    # 连接器文档统一在仓外 custom-connectors 目录
    # （custom.moment-bridge / custom.cloudflare 两
    # 份已验在位），桥报告按约定名引用、CI 检出内
    # 不可达。
    "CONNECTOR.md",
}
EXEMPT_FILE_TOKEN = {
    # 全文存于工作区 .scratch-bounce/ 会话取证文件
    # （已验在位）、未入仓；该报告自述为其落盘摘要。
    ("docs/reports/audit_exit_bounce_progress.md",
     "findings.md"),
    # 审计时点存在（0 字节空 lib 目标），经该审计
    # 定案于 a739862 删除，属删除记录。
    ("docs/reports/audit_slimming.md",
     "rust/apps/web/src/lib.rs"),
    # 审计时点旧名，现行名 docs/moment-visual-language.md
    # （项目改名后更名）。
    ("docs/reports/audit_specs_report.md",
     "docs/mynote-visual-language.md"),
    # 审计时点该文件在 docs/ 根，现行址
    # docs/reports/engineering-notes.md（2026-12-02
    # 覆盖排查降级移入证据层，见
    # audit_docs_coverage_20261202.md）。
    ("docs/reports/audit_specs_report.md",
     "docs/engineering-notes.md"),
    # 评估报告正文以 `.md` 指扩展名本身（「只计
    # `.md` 链接」），非文件引用；该报告属证据层、
    # 正文不回改（2026-12-02 B1 改造批登记）。
    ("docs/archive/docs-governance/eval_docs_index_duplication_20261202.md",
     ".md"),
    # 以下五条：该报告即规范文件缺失盘点，所引皆
    # 「不存在」结论本身（报告内已逐条注明）。
    ("docs/reports/audit_specs_report.md", "SKILL.md"),
    ("docs/reports/audit_specs_report.md", "AGENTS.md"),
    ("docs/reports/audit_specs_report.md",
     "CONTRIBUTING.md"),
    ("docs/reports/audit_specs_report.md",
     "docs/SKILL.md"),
    ("docs/reports/audit_specs_report.md",
     "rust/README.md"),
    ("docs/reports/audit_specs_report.md",
     "rust/apps/web/README.md"),
    # 历史记录：两文件为 xsel 虚拟选区层本体，随
    # 文本层原生化重构（2026-12-05）整段退役删除；
    # 该报告为其落码时点记录、正文不回改（退役账
    # 见 refactor_editor_native_text_run_20261205.md）。
    ("docs/reports/impl_cross_block_selection_p1.md",
     "rust/apps/ios/app/MomentXSel.swift"),
    ("docs/reports/impl_cross_block_selection_p1.md",
     "rust/apps/ios/app/MomentXSelBridge.swift"),
    # 以下六条 2026-12-06 主干合并批登记：Web 线报告
    # 引用已退役/更名文件，皆历史记录、正文不回改。
    # gen_splash_svg.py 随开屏 Rust 页化（84b8bd09）
    # 退役删除；splash_art.rs 为该报告自身的删除
    # 记录；开发规范.md 为 DEVELOPMENT.md 旧名；
    # diag 规格源报告未入仓（仅存于线内引用）。
    # 2026-12-06 晚开屏链打包：feat_web_splash_replica /
    # fix_web_splash_single_file 豁免键随文件迁入
    # docs/archive/splash/（正文不回改）。
    ("docs/archive/splash/feat_web_splash_replica.md",
     "scripts/gen_splash_svg.py"),
    ("docs/reports/fix_web_root_converge.md",
     "scripts/gen_splash_svg.py"),
    ("docs/archive/splash/fix_web_splash_single_file.md",
     "rust/apps/web/src/splash_art.rs"),
    ("docs/reports/fix_web_weather_inject.md",
     "开发规范.md"),
    ("docs/reports/feat_web_scrolltrace_diag_20261205.md",
     "docs/reports/diag_web_bg_seam_redux_20261205.md"),
}

def exempt(rel, tok):
    return tok in EXEMPT_TOKENS \
        or (rel, tok) in EXEMPT_FILE_TOKEN

# --- D1) MD 链接完整性（硬） ---
LINK = re.compile(r"\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")

def slugs(text):
    out = set()
    for line in text.splitlines():
        m = re.match(r"^#{1,6}\s+(.*)$", line)
        if not m:
            continue
        h = re.sub(r"[`*_]", "", m.group(1).strip())
        s = re.sub(r"[^\w\- \u4e00-\u9fff]", "", h.lower())
        out.add(s.replace(" ", "-"))
    return out

n_link = n_anchor = 0
bad_link = []
for p, t in texts.items():
    rel = str(p.relative_to(ROOT))
    for m in LINK.finditer(t):
        tgt = m.group(1)
        if tgt.startswith(("http://", "https://", "mailto:",
                           "#", "sandbox://")):
            continue
        # scheme 形态（链接形态判据，2026-12-03 根治假阳
        # 性）：目标以 URI scheme 起头（scheme = ALPHA
        # *( ALPHA / DIGIT / "+" / "-" / "." ) ":"，RFC
        # 3986），或任一路径段恰为纯 scheme 记号（如导
        # 出格式示例 [视频](url/data:) 的尾段 data:），
        # 均为 URI/格式记法示例、非相对文件引用。此前
        # 只枚举 http/https/mailto/sandbox 前缀，data:
        # 形示例被当相对路径判悬空（impl_export 报告
        # data:/URL、url/data: 两处假红）。文件名段不可
        # 能是裸 scheme 形（仓内文件名无冒号），真悬空
        # 不放宽：冒号内嵌于段中的路径（如 data:gone
        # .md）不命中本条、仍照常查存在性（负对照见
        # audit_dev_dimensions_20261203.md 第一批补记）。
        if re.match(r"[A-Za-z][A-Za-z0-9+.\-]*:", tgt) \
                or any(re.fullmatch(
                    r"[A-Za-z][A-Za-z0-9+.\-]*:", seg)
                    for seg in tgt.split("/")):
            continue
        if "…" in tgt:
            continue
        raw_path, _, frag = tgt.partition("#")
        # 查询参数（如截图缓存击穿 ?v=YYYYMMDD）不是文件
        # 名的一部分，存在性判定前剥离（2026-12-02 根治，
        # 此前整体当文件名判出 10 处假红）。
        raw_path = raw_path.partition("?")[0]
        path = urllib.parse.unquote(raw_path)
        if not path:
            continue
        # 无路径分隔且无扩展名的裸词 = MD 语法示例占位
        if "/" not in path and "." not in path:
            continue
        n_link += 1
        tp = p.parent / path
        if not tp.exists() and not (ROOT / path).exists():
            bad_link.append(f"{rel} -> {tgt}（目标不存在）")
            continue
        # ../ 形路径须先归一再查语料表，否则锚点检查
        # 会被路径字面不等静默跳过（自检实证）。
        tpn = pathlib.Path(os.path.normpath(str(tp)))
        if frag and tpn.suffix == ".md" and tpn in texts:
            n_anchor += 1
            if urllib.parse.unquote(frag).lower() \
                    not in slugs(texts[tpn]):
                bad_link.append(f"{rel} -> {tgt}（锚点不存在）")
if bad_link:
    for b in bad_link:
        print(f"✗ 文档链接悬空：{b}")
    fail = True
else:
    print(f"✓ 文档链接完整性：{n_link} 条相对链接、"
          f"{n_anchor} 条锚点全部命中")

# --- D2) 反引号引用（硬） ---
TICK = re.compile(r"`([^`\n]+)`")
EXTS = (".md", ".sh", ".py", ".rs", ".swift", ".js",
        ".json", ".yml")
basenames = set()
for p in ROOT.rglob("*.md"):
    if "node_modules" not in p.parts \
            and ".git" not in p.parts:
        basenames.add(p.name)

def expand(tok):
    m = re.search(r"\{([^{}]+)\}", tok)
    if not m:
        return [tok]
    return [tok[:m.start()] + alt + tok[m.end():]
            for alt in m.group(1).split(",")]

n_ref = n_exempt = 0
bad_ref = []
for p, t in texts.items():
    rel = str(p.relative_to(ROOT))
    for m in TICK.finditer(t):
        tok = m.group(1).strip()
        if " " in tok or tok.startswith(("/", "~", "http")):
            continue
        if any(c in tok for c in "*<>|\\") or "://" in tok:
            continue
        if tok.endswith(".md") and "/" not in tok:
            n_ref += 1
            if tok not in basenames:
                if exempt(rel, tok):
                    n_exempt += 1
                else:
                    bad_ref.append(f"{rel} -> {tok}")
        elif tok.startswith(("docs/", "scripts/", "rust/")) \
                and tok.endswith(EXTS):
            for e in expand(tok):
                n_ref += 1
                if not (ROOT / e).exists():
                    if exempt(rel, e):
                        n_exempt += 1
                    else:
                        bad_ref.append(f"{rel} -> {e}")
if bad_ref:
    for b in bad_ref:
        print(f"✗ 文档引用悬空：{b}（文件不存在，改引用或删引用）")
    fail = True
else:
    print(f"✓ 文档引用完整性：{n_ref} 处反引号引用全部命中"
          f"（豁免 {n_exempt} 处，逐条点名见脚本 EXEMPT 表）")

# --- D3) §三生成一致性（硬，B1 改造；交叉比 2026-12-02 增） ---
# DOCS.md §三须与 gen_docs_index.py 的生成结果逐字
# 一致（段内规范形态 = 生成文本 + 一个空行）。生成器
# 以 import 方式复用同一份渲染/切段逻辑，杜绝两处口径
# （dont_write_bytecode：不让门禁在 scripts/ 留 __pycache__）。
# 交叉比（复刻消费方 CI 口径，禁止自比自生成）：进程内
# 生成与待验文件同机同环境，生成器若含环境依赖（文件
# 系统遍历序 / locale / 哈希序），本机恒绿、CI 异环境
# 才红——归档段同名 INDEX.md 排序在 CI 连红四轮即此型
# （定因见 docs/archive/docs-governance/fix_ci_docs_index_order_20261202.md）。
# 故进程内比对之外另跑契约环境复生成交叉比：副本树按
# 逆序落盘（目录遍历环境刻意异于原树）+ 子进程固定
# LANG=C / LC_ALL=C / PYTHONHASHSEED=0 / PYTHONUTF8=1，
# 输出须与进程内生成逐字一致，分叉即红。
import importlib.util
import shutil, subprocess, tempfile
sys.dont_write_bytecode = True
gen_spec = importlib.util.spec_from_file_location(
    "gen_docs_index", ROOT / "scripts" / "gen_docs_index.py")
gen_mod = importlib.util.module_from_spec(gen_spec)
gen_spec.loader.exec_module(gen_mod)

def d3_contract_regen(expected):
    """契约环境复跑生成，返回 (ok, detail)。"""
    tmp = pathlib.Path(tempfile.mkdtemp(prefix="d3-replica-"))
    try:
        (tmp / "scripts").mkdir(parents=True)
        shutil.copyfile(ROOT / "scripts" / "gen_docs_index.py",
                        tmp / "scripts" / "gen_docs_index.py")
        srcs = []
        for sub in ("reports", "archive"):
            base = ROOT / "docs" / sub
            srcs += [(p, p.relative_to(ROOT / "docs"))
                     for p in base.rglob("*.md")]
        for p, rel in sorted(srcs, key=lambda t: str(t[1]),
                             reverse=True):
            dst = tmp / "docs" / rel
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(p, dst)
        env = {"PATH": os.environ.get("PATH", ""),
               "LANG": "C", "LC_ALL": "C",
               "PYTHONHASHSEED": "0", "PYTHONUTF8": "1"}
        r = subprocess.run(
            [sys.executable,
             str(tmp / "scripts" / "gen_docs_index.py"),
             "--print"],
            capture_output=True, text=True,
            encoding="utf-8", env=env)
        if r.returncode != 0:
            return False, (f"契约环境生成失败："
                           f"{r.stderr.strip()[:200]}")
        if r.stdout != expected:
            a = r.stdout.splitlines()
            b = expected.splitlines()
            i = next((k for k, (x, y) in enumerate(zip(a, b))
                      if x != y), min(len(a), len(b)))
            return False, (
                f"生成结果随环境漂移（契约环境与进程内生成"
                f"第 {i + 1} 行分叉）：契约"
                f"「{a[i] if i < len(a) else '∅'}」 vs 进程内"
                f"「{b[i] if i < len(b) else '∅'}」"
                f"——生成器须内建确定性口径，"
                f"不得依赖遍历序/locale/哈希序")
        return True, ""
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

try:
    expected_sec, n_rep, n_arc = gen_mod.build_section(ROOT)
    actual_sec = gen_mod.extract_section(
        texts[ROOT / "docs" / "DOCS.md"])
    if actual_sec == expected_sec + "\n":
        ok, detail = d3_contract_regen(expected_sec)
        if ok:
            print(f"✓ §三生成一致性：DOCS §三与生成结果逐字一致"
                  f"（reports {n_rep} 份 + archive {n_arc} 份，"
                  f"生成器 scripts/gen_docs_index.py；"
                  f"契约环境交叉比一致）")
        else:
            print(f"✗ §三生成一致性：{detail}")
            fail = True
    else:
        cur = actual_sec.splitlines()
        exp = (expected_sec + "\n").splitlines()
        diff_at = next(
            (i for i, (a, b) in enumerate(zip(cur, exp))
             if a != b), min(len(cur), len(exp)))
        print(f"✗ §三生成一致性：DOCS §三与生成结果不一致"
              f"（段内第 {diff_at + 1} 行起）："
              f"现行「{cur[diff_at] if diff_at < len(cur) else '∅'}」"
              f" vs 生成「{exp[diff_at] if diff_at < len(exp) else '∅'}」"
              f"——§三禁止手改，跑 python3 scripts/gen_docs_index.py 重生成")
        fail = True
except Exception as e:  # 生成器自身失败（无 H1 等）也判红并给因
    print(f"✗ §三生成一致性：生成器执行失败：{e}")
    fail = True

# --- D4) release 一致性（硬） ---
# 构建脚本拆分后版本串在分段内：按 BUILDALL 合读面口径
# （编排入口 + build-app2.d/*.sh 按名序拼接）取全文。
_app_dir = ROOT / "rust/apps/ios/app"
build = (_app_dir / "build-app2.sh").read_text(encoding="utf-8")
for _seg in sorted((_app_dir / "build-app2.d").glob("*.sh")):
    build += _seg.read_text(encoding="utf-8")
cm = re.search(
    r"CFBundleShortVersionString</key><string>"
    r"(\d+)\.(\d+)\.(\d+)</string>", build)
cur = tuple(int(x) for x in cm.groups()) if cm else None
rel_bad = []
rel_files = sorted((ROOT / "docs" / "reports")
                   .glob("release_*.md"))
seen = set()
for p in rel_files:
    vm = re.fullmatch(
        r"release_(\d+)\.(\d+)\.(\d+)\.md", p.name)
    if not vm:
        rel_bad.append(f"{p.name}（命名不合 release_X.Y.Z.md 形）")
        continue
    v = tuple(int(x) for x in vm.groups())
    seen.add(v)
    if cur and v > cur:
        rel_bad.append(
            f"{p.name}（版本高于现行 "
            f"{'.'.join(map(str, cur))}）")
if cur and cur not in seen:
    rel_bad.append(
        f"release_{'.'.join(map(str, cur))}.md 缺失"
        f"（现行版本无 release 报告）")
if rel_bad:
    for b in rel_bad:
        print(f"✗ release 一致性：{b}")
    fail = True
else:
    print(f"✓ release 一致性：现行 "
          f"{'.'.join(map(str, cur))} 有 release 报告、"
          f"{len(rel_files)} 份命名合规、无未来版本报告")

# --- D5) 文档结构（硬，规范见 DEVELOPMENT.md 第七章） ---
CUR_LAYER = [
    "ARCHITECTURE.md", "CHANGELOG.md", "CONTEXT.md",
    "DESIGN.md", "DEVELOPMENT.md", "PLATFORM.md",
    "PUSH.md", "README.md", "README.en.md", "TESTING.md",
    "docs/DOCS.md", "docs/WORKFLOW.md",
    "docs/user/guide.md", "docs/user/data-safety.md",
    "docs/user/troubleshooting.md",
    "docs/user/guide.en.md", "docs/user/data-safety.en.md",
    "docs/user/troubleshooting.en.md",
    "docs/retrospect-2026-11-21-27.md",
    "docs/retrospect-2026-11-25-12-02.md",
    "docs/retrospect-2026-12-03-06.md",
    "rust/apps/storage-worker/PHASE2_REPORT.md",
    "rust/apps/storage-worker/PHASE3_DESIGN.md",
    "rust/apps/storage-worker/PHASE3_REPORT.md",
    "rust/apps/storage-worker/DEVICE_GATE_CHECKLIST.md",
    "rust/apps/ios/spike/SPIKE.md",
    "rust/apps/sqlite-spike/SPIKE_REPORT.md",
    "rust/apps/ios/app/icon-src/README.md",
    "rust/crates/core/tests/fixtures/README.md",
]
TOC_EXEMPT = {"docs/DOCS.md", "CHANGELOG.md"}
H4_EXEMPT = {"DEVELOPMENT.md"}
# 用户向八份走形态二（无状态行，规范 7.1 再改判
# 2026-12-02）：全文不得有头置元信息块、不得有状态行
# （中英式样任一位置命中即红）。
USER_FACING = {
    "README.md", "README.en.md",
    "docs/user/guide.md", "docs/user/data-safety.md",
    "docs/user/troubleshooting.md",
    "docs/user/guide.en.md", "docs/user/data-safety.en.md",
    "docs/user/troubleshooting.en.md",
}
FOOT_CN = re.compile(
    r"文档状态\*\*[：:](现行|证据|归档) · "
    r"最近核对 \d{4}-\d{2}-\d{2} · 事实源[：:]")
FOOT_EN = re.compile(
    r"Document status\*\*: (Current|Evidence|Archived) · "
    r"Last checked \d{4}-\d{2}-\d{2} · Source of truth:")
struct_bad = []
n_meta = 0
n_nostat = 0
for rel in CUR_LAYER:
    p = ROOT / rel
    if not p.exists():
        struct_bad.append(f"{rel}（现行层文件缺失）")
        continue
    t = p.read_text(encoding="utf-8")
    lines = t.splitlines()
    stat_val = None
    if rel in USER_FACING:
        u_bad = False
        if "文档元信息" in t:
            struct_bad.append(
                f"{rel}（用户向文档残留头置元信息块，"
                f"形态二应无状态行）")
            u_bad = True
        if FOOT_CN.search(t) or FOOT_EN.search(t) \
                or "文档状态" in t or "Document status" in t:
            struct_bad.append(
                f"{rel}（用户向文档残留状态行，"
                f"形态二应无状态行）")
            u_bad = True
        if not u_bad:
            n_nostat += 1
            stat_val = "现行"
    else:
        # 头置元信息块须在首个 H2 之前（门面 README 的 HTML
        # 头较长，不按固定行数窗口判）
        head = t.split("\n## ", 1)[0]
        mstat = re.search(r"状态【(现行|证据|归档)】", head)
        if "文档元信息" in head and mstat \
                and "适用端【" in head:
            n_meta += 1
            stat_val = mstat.group(1)
        else:
            struct_bad.append(f"{rel}（文档头元信息缺失或不全）")
    if rel not in H4_EXEMPT and any(
            l.startswith("####") for l in lines):
        struct_bad.append(f"{rel}（存在 H4 以下标题，规范上限 H3）")
    # 目录规则只套现行层中的现行文档；证据层按规范 7.5
    # 只标状态、不套骨架
    if len(lines) > 200 and rel not in TOC_EXEMPT \
            and stat_val == "现行" \
            and "本文目录" not in t:
        struct_bad.append(f"{rel}（长文 {len(lines)} 行无本文目录）")
n_evi = n_evi_ok = 0
for base in ("docs/reports", "docs/archive"):
    for p in sorted((ROOT / base).rglob("*.md")):
        n_evi += 1
        head = "\n".join(
            p.read_text(encoding="utf-8").splitlines()[:6])
        if "状态：证据" in head or "状态：归档" in head:
            n_evi_ok += 1
        else:
            struct_bad.append(
                f"{p.relative_to(ROOT)}（证据/归档状态标注缺失）")
if struct_bad:
    for b in struct_bad[:40]:
        print(f"✗ 文档结构：{b}")
    if len(struct_bad) > 40:
        print(f"✗ 文档结构：…另有 {len(struct_bad) - 40} 项")
    fail = True
else:
    print(f"✓ 文档结构：现行层 {n_meta} 份头置元信息齐全、"
          f"用户向 {n_nostat} 份无状态行合规、"
          f"标题层级合规、长文目录齐全；"
          f"证据/归档层 {n_evi_ok}/{n_evi} "
          f"份状态标注齐全")

sys.exit(1 if fail else 0)
PYEOF

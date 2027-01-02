#!/usr/bin/env bash
# 文档门禁（2026-11-27 门禁复刻批立）：docs 面的可机械
# 判定项——做成与 verify_rustweb.sh / verify_ios.sh 同式
# 的静态检查。Web CI 与原生组版流程均可直接跑：
#   bash scripts/verify_docs.sh
# docs/reports/impl_gate_port_i18n.md 的 docs 门禁节）：
#     必须存在；带 #锚点的链接，锚点须命中目标 MD 的
#     与 scheme 形态不查——scheme 形态按链接形态判据：
#     注与负对照账）。
#  D2 反引号引用（硬，僵尸键的文档版）：`裸名.md` 须
#  D3 §三生成一致性（硬，2026-12-02 索引 B1 改造改判）：
#     docs/DOCS.md 第三节（证据层名录）须与
#     且生成结果须过契约环境交叉比（逆序副本树 +
#     LANG=C 子进程复生成逐字一致）——禁止自比自生成，
#     定因见 fix_ci_docs_index_order_20261202.md）。
#     （生成纪律见 docs/DOC-STANDARD.md 第七章 7.7：§三禁止
#     手改 §三一行即红、重跑生成即绿（负对照账见
#     docs/archive/docs-governance/fix_docs_index_generated_20261202.md）。
#  D4 release 一致性（硬）：release_X.Y.Z.md 命名须
#     存在；不得有高于现行版本的 release 报告。
#     工作树内先行供构建/冒烟，bump 的提交必须与该版
#     docs/archive/ci-gates/fix_ci_rustweb.md）。
#     正文见 docs/DOC-STANDARD.md 第七章）：现行层不设头置
#     元信息与节级核对行（残留即红）；用户向文档
#     全文不得有状态行；不得有 H4 以下标题；现行层
#     长文须有本文目录；docs/reports 与 docs/archive
#     每份文档头 6 行内须有状态标注。
# 不可机械判定面（如「文档不得逐字引用用户原话」属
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
    # 审计时点存在（0 字节空 lib 目标），经该审计
    # 定案于 a739862 删除，属删除记录。
    ("docs/reports/audit_slimming.md",
     "rust/apps/web/src/lib.rs"),
    # 审计时点旧名，现行名 docs/moment-visual-language.md
    # （项目改名后更名）。
    ("docs/archive/docs-governance/audit_specs_report.md",
     "docs/mynote-visual-language.md"),
    # 审计时点该文件在 docs/ 根，现行址
    # docs/reports/engineering-notes.md（2026-12-02
    # 覆盖排查降级移入证据层，见
    # audit_docs_coverage_20261202.md）。
    ("docs/archive/docs-governance/audit_specs_report.md",
     "docs/engineering-notes.md"),
    # 评估报告正文以 `.md` 指扩展名本身（「只计
    # `.md` 链接」），非文件引用；该报告属证据层、
    # 正文不回改（2026-12-02 B1 改造批登记）。
    ("docs/archive/docs-governance/eval_docs_index_duplication_20261202.md",
     ".md"),
    # 以下五条：该报告即规范文件缺失盘点，所引皆
    # 「不存在」结论本身（报告内已逐条注明）。
    ("docs/archive/docs-governance/audit_specs_report.md", "SKILL.md"),
    ("docs/archive/docs-governance/audit_specs_report.md", "AGENTS.md"),
    ("docs/archive/docs-governance/audit_specs_report.md",
     "CONTRIBUTING.md"),
    ("docs/archive/docs-governance/audit_specs_report.md",
     "docs/SKILL.md"),
    ("docs/archive/docs-governance/audit_specs_report.md",
     "rust/README.md"),
    ("docs/archive/docs-governance/audit_specs_report.md",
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
    ("docs/archive/splash/feat_web_splash_replica.md",
     "scripts/gen_splash_svg.py"),
    ("docs/reports/fix_web_root_converge.md",
     "scripts/gen_splash_svg.py"),
    ("docs/archive/splash/fix_web_splash_single_file.md",
     "rust/apps/web/src/splash_art.rs"),
    ("docs/archive/weather/fix_web_weather_inject.md",
     "开发规范.md"),
    ("docs/reports/feat_web_scrolltrace_diag_20261205.md",
     "docs/reports/diag_web_bg_seam_redux_20261205.md"),
    # 以下七条 2026-12-19 阶段回顾归档批登记：旧五期
    # 回顾自 docs/ 根移入 docs/archive/retrospect/，
    # 归档层治理文档所引为移位前时点路径、属历史
    # 记录正文不回改（现行址 docs/archive/retrospect/
    # 同名文件，索引见该目录 INDEX.md）。
    ("docs/archive/docs-governance/audit_docs_coverage_20261202.md",
     "docs/retrospect-2026-11-25-12-02.md"),
    ("docs/archive/docs-governance/docs-restructure-plan-20261216.md",
     "docs/retrospect-2026-11-21-27.md"),
    ("docs/archive/docs-governance/docs-restructure-plan-20261216.md",
     "docs/retrospect-2026-11-25-12-02.md"),
    ("docs/archive/docs-governance/docs-restructure-plan-20261216.md",
     "docs/retrospect-2026-12-02-03.md"),
    ("docs/archive/docs-governance/docs-restructure-plan-20261216.md",
     "docs/retrospect-2026-12-03-06.md"),
    ("docs/archive/docs-governance/plan_docs_platform_split_20261202.md",
     "docs/retrospect-2026-11-21-27.md"),
    ("docs/archive/docs-governance/plan_docs_platform_split_20261202.md",
     "docs/retrospect-2026-11-25-12-02.md"),
    # PUSH.md 跳转页 2026-12-20 线 BE 删除：DOCS 处置账
    # 两处为删除时点历史记录、正文不回改。
    ("docs/DOCS.md", "PUSH.md"),
    # 处置账 2026-12-23 自 DOCS 迁入 docs-governance，PUSH.md 为删除记录。
    ("docs/archive/docs-governance.md", "PUSH.md"),
    ("docs/archive/docs-governance/audit_docs_coverage_20261202.md",
     "PUSH.md"),
    ("docs/archive/docs-governance/docs-restructure-plan-20261216.md",
     "PUSH.md"),
    ("docs/archive/docs-governance/plan_docs_platform_split_20261202.md",
     "PUSH.md"),
    ("docs/reports/v1.4.md", "PUSH.md"),
    ("docs/reports/v1.4.md", "redlines_six_replace_20261220.md"),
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
# 交叉比（复刻消费方 CI 口径，禁止自比自生成）：进程内
# 才红——归档段同名 INDEX.md 排序在 CI 连红四轮即此型
# （定因见 docs/archive/docs-governance/fix_ci_docs_index_order_20261202.md）。
# 故进程内比对之外另跑契约环境复生成交叉比：副本树按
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
# 2026-12-20 改判（线 BD）：release 报告并入版本合并
# 文档 docs/reports/v<主.次>.md 的「## X.Y.Z 出包账」
# 节，D4 认版本节存在性，不再认 release_X.Y.Z.md 文件。
rel_bad = []
rel_files = sorted((ROOT / "docs" / "reports")
                   .glob("v*.md"))
seen = set()
ver_sections = {}
for p in rel_files:
    for vm in re.finditer(
            r"^## (\d+)\.(\d+)\.(\d+) 出包账",
            texts[p], re.M):
        v = tuple(int(x) for x in vm.groups())
        seen.add(v)
        ver_sections[v] = p
        if cur and v > cur:
            rel_bad.append(
                f"{p.name} {'.'.join(map(str, v))} 节"
                f"（版本高于现行 "
                f"{'.'.join(map(str, cur))}）")
if cur and cur not in seen:
    rel_bad.append(
        f"现行版本 {'.'.join(map(str, cur))} 出包账节缺失"
        f"（版本合并文档无该版节）")
if rel_bad:
    for b in rel_bad:
        print(f"✗ release 一致性：{b}")
    fail = True
else:
    print(f"✓ release 一致性：现行 "
          f"{'.'.join(map(str, cur))} 出包账节在位、"
          f"{len(seen)} 个版本节合规、无未来版本节")

# --- D5) 文档结构（硬，规范见 docs/DOC-STANDARD.md 第七章） ---
CUR_LAYER = [
    "ARCHITECTURE.md", "CHANGELOG.md", "CONTEXT.md",
    "DESIGN.md", "DEVELOPMENT.md", "PLATFORM.md",
    "README.md", "README.en.md", "TESTING.md",
    "docs/DOCS.md", "docs/WORKFLOW.md",
    "docs/user/guide.md", "docs/user/data-safety.md",
    "docs/user/troubleshooting.md",
    "docs/user/guide.en.md", "docs/user/data-safety.en.md",
    "docs/user/troubleshooting.en.md",
    "docs/REGISTRY_CHECKLIST.md", "docs/DECISIONS.md",
    "docs/SPEC.md", "docs/GATES.md", "docs/CHAINS.md",
    "docs/CHAINS-DIAG.md", "docs/LESSONS.md",
    "docs/LESSONS-PRESENT.md", "docs/LESSONS-THEMES.md",
    "docs/DOC-STANDARD.md", "docs/GLOSSARY.md",
]
TOC_EXEMPT = {"docs/DOCS.md", "CHANGELOG.md",
              "README.md", "README.en.md"}
H4_EXEMPT = {"DEVELOPMENT.md", "docs/LESSONS.md",
             "docs/LESSONS-PRESENT.md",
             "docs/LESSONS-THEMES.md"}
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
    if re.search(r"^(<{7}|>{7}|={7})$", t, re.M):
        struct_bad.append(
            f"{rel}（残留 git 合并冲突标记，须清除）")
    if rel in USER_FACING:
        u_bad = False
        if "文档元信息" in t:
            struct_bad.append(
                f"{rel}（用户向文档残留头置元信息块，"
                f"形态二应无状态行）")
            u_bad = True
        if FOOT_CN.search(t) or FOOT_EN.search(t) \
                or "文档状态" in t or "Document status" in t \
                or re.search(r"本节核对：\d{4}-\d{2}-\d{2}", t):
            struct_bad.append(
                f"{rel}（用户向文档残留状态行，"
                f"形态二应无状态行）")
            u_bad = True
        if not u_bad:
            n_nostat += 1
            stat_val = "现行"
    else:
        # 不设头置元信息（规范 7.1，2026-12-20 改判）：
        # 首个 H2 前不得有元信息块/状态行，全文不得有
        # 节级核对行；定位与事实源在正文首节一句
        head = t.split("\n## ", 1)[0]
        m_bad = False
        if "文档元信息" in head or re.search(
                r"状态【(现行|证据|归档)】", head):
            struct_bad.append(
                f"{rel}（残留头置元信息块，规范 7.1 "
                f"不设头置元信息）")
            m_bad = True
        if re.search(r"本节核对：\d{4}-\d{2}-\d{2}", t):
            struct_bad.append(
                f"{rel}（残留节级核对行，规范 7.1 "
                f"不设节级核对行）")
            m_bad = True
        if not m_bad:
            n_meta += 1
            stat_val = "现行"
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
    print(f"✓ 文档结构：现行层 {n_meta} 份无头置元信息与"
          f"节级核对行残留、"
          f"用户向 {n_nostat} 份无状态行合规、"
          f"标题层级合规、长文目录齐全；"
          f"证据/归档层 {n_evi_ok}/{n_evi} "
          f"份状态标注齐全")

# --- D6) 同景图账（硬，B4 机器门 2026-12-17 立） ---
# 规范单点见 DEVELOPMENT.md 7.6「同景图账规范」：每份
# release 报告须登记同景图账——「## 同景图账」节内一行
# 「同景图账：」+ 反引号路径（目录以 / 结尾或 .png 文件）
# + 修复前/修复后配对声明；确无图者写「同景图账：无图
# （理由：…）」显式声明，不许静默缺失。生效版 1.3.7 起
# 硬查；生效前存量逐份登记豁免（下表点名 + 理由），
# 已回填规范节的存量报告同按格式硬查。图目录本体在
# 仓外 your_files、CI 检不出，D6 只锁登记格式与配对
# 声明，目录实存由交付时本地核对（规范 7.6 明示）。
D6_EFFECTIVE = (1, 3, 7)
D6_EXEMPT = {
    # B4 生效前历史版：当期未立同景图账面，图随交付
    # 消息发出、未入仓登记；逐份点名不静默放行。
    "1.0.0": "B4 生效前历史版，无同景图账面",
    "1.0.1": "B4 生效前历史版，无同景图账面",
    "1.0.2": "B4 生效前历史版，无同景图账面",
    "1.0.3": "B4 生效前历史版，正文仅记截图随终局补记、无图指针",
    "1.0.4": "B4 生效前历史版，无同景图账面",
    "1.0.6": "B4 生效前历史版，正文记 CI 截图达标、无图目录指针",
    "1.0.7": "B4 生效前历史版，无同景图账面",
    "1.0.8": "B4 生效前历史版，正文记截图量测登记、无图目录指针",
    "1.0.9": "B4 生效前历史版，无同景图账面",
    "1.1.0": "B4 生效前历史版，无同景图账面",
    "1.1.2": "B4 生效前历史版，无同景图账面",
    "1.1.3": "B4 生效前历史版，无同景图账面",
    "1.1.6": "B4 生效前历史版，正文记 CI 截图步账、无图目录指针",
    "1.1.8": "B4 生效前历史版，正文记矩阵截图判读、无图目录指针",
    "1.1.9": "B4 生效前历史版，无同景图账面",
    "1.2.0": "B4 生效前历史版，无同景图账面",
    "1.3.0": "B4 生效前历史版，正文记生产 e2e 单图、无修复前后同景对",
    "1.3.2": "B4 生效前历史版，无同景图账面",
    "1.3.3": "B4 生效前历史版，无同景图账面",
    "1.3.6": "B4 生效前历史版，无同景图账面",
}
D6_PTR = re.compile(
    r"^同景图账：.*?`([^`]+)`", re.M)
d6_bad = []
d6_checked = d6_exempted = 0
# 2026-12-20 改判（线 BD）：同景图账随 release 报告并入
# 版本合并文档，D6 按版本节扫「### 同景图账（X.Y.Z）」
# 小节；生效前版本节逐个登记豁免（D6_EXEMPT 以版本串
# 为键）。
for v in sorted(seen):
    p = ver_sections[v]
    full = texts[p]
    sm = re.search(
        r"^## " + re.escape(".".join(map(str, v)))
        + r" 出包账\s*$(.*?)(?=^## |\Z)", full, re.M | re.S)
    t = sm.group(1) if sm else ""
    has_sec = "同景图账（" in t
    if not has_sec:
        if v >= D6_EFFECTIVE:
            d6_bad.append(
                f"{p.name} {'.'.join(map(str, v))}（缺同景图账小节，"
                f"B4 规范见 docs/DOC-STANDARD.md 7.6）")
        elif ".".join(map(str, v)) in D6_EXEMPT:
            d6_exempted += 1
        else:
            d6_bad.append(
                f"{p.name} {'.'.join(map(str, v))}（无同景图账小节且未登记 D6 豁免，"
                f"回填或入豁免表点名理由）")
        continue
    d6_checked += 1
    m = D6_PTR.search(t)
    if re.search(r"^同景图账：无图（理由：.+）", t, re.M):
        continue  # 显式无图声明（理由必填）
    if not m:
        d6_bad.append(
            f"{p.name} {'.'.join(map(str, v))}（同景图账节缺「同景图账：`路径`」"
            f"指针行）")
        continue
    ptr = m.group(1)
    if not (ptr.endswith("/") or ptr.endswith(".png")):
        d6_bad.append(
            f"{p.name} {'.'.join(map(str, v))}（同景图指针「{ptr}」须为目录"
            f"（/ 结尾）或 .png 文件）")
        continue
    line = next((l for l in t.splitlines()
                 if l.startswith("同景图账：")), "")
    if "修复前" not in line or "修复后" not in line:
        d6_bad.append(
            f"{p.name} {'.'.join(map(str, v))}（同景图账指针行缺修复前/修复后"
            f"配对声明）")
if d6_bad:
    for b in d6_bad:
        print(f"✗ 同景图账：{b}")
    fail = True
else:
    print(f"✓ 同景图账：{d6_checked} 个版本节指针与"
          f"配对声明合规，生效前存量豁免 {d6_exempted} 份"
          f"（逐份点名见 D6_EXEMPT 表）")

# --- D7) 单源分工对账（硬，2026-12-19 立，2026-12-20 改判） ---
# 规范单点见 docs/DOC-STANDARD.md 7.9「单源分工」：每条纪律
# 正文只存在于一个真源文档（六条红线→CONTEXT、开发
# 纪律→DEVELOPMENT 一/二/三章、设计定案→DESIGN、
# 流程→WORKFLOW、平台判据→PLATFORM、架构→
# ARCHITECTURE），DEVELOPMENT 第〇章只作真源索引。
# 三项机器对账：
#  ① 纪律特征短语双轨扫描：特征短语取自各纪律真源
#     规则句的标志性片段（下表逐条注 R 编号与真源
#     文档），短语只许出现在真源文档；其他现行文档
#     命中短语且同行无 R 编号引用即判正文式重述
#     （双轨）判红，带编号引用的指针行豁免。短语须
#     仍在其真源文档出现（短语表随纪律改判同批
#     维护，短语消失即红，防短语表与正文漂移）。
#     DEVELOPMENT 第〇章索引区不入扫描（只含名称与
#     指针）。不入表：判据标识词（LIVE == ARCHIVE
#     为判据名、非规则句重述）与日志字面量。
#  ② CONTEXT 新鲜度：当前状态节标题日期与 CHANGELOG
#     最新里程碑日期差 >2 天（CHANGELOG 已更新而
#     CONTEXT 未跟）判红；CONTEXT「现行包」版本/build
#     与构建版本串不一致判红（版本事实机器对账，
#     不靠日期推断）。不设节级核对行。
#  ③ WORKFLOW §8 教训指针：8.x 每节头部（标题后
#     4 行内）须有「> 教训指针：」行；引用
#     DEVELOPMENT 第六章者，所引节号（6.x）与条号
#     须在第六章实存；声明「无教训沉淀」者显式
#     放行并计数。
import datetime
dev_text = texts[ROOT / "DEVELOPMENT.md"]
wf_text = (texts[ROOT / "docs" / "CHAINS.md"]
           + texts[ROOT / "docs" / "CHAINS-DIAG.md"])
ctx_text = texts[ROOT / "CONTEXT.md"]
D7_DOCS = {
    "CONTEXT": ("CONTEXT.md", ctx_text),
    "DEVELOPMENT": ("DEVELOPMENT.md", dev_text
                    + texts[ROOT / "docs" / "LESSONS.md"]
                    + texts[ROOT / "docs" / "LESSONS-PRESENT.md"]
                    + texts[ROOT / "docs" / "LESSONS-THEMES.md"]
                    + texts[ROOT / "docs" / "DOC-STANDARD.md"]),
    "DESIGN": ("DESIGN.md", texts[ROOT / "DESIGN.md"]),
    "WORKFLOW": ("docs/GATES.md", texts[ROOT / "docs" / "GATES.md"] + texts[ROOT / "docs" / "WORKFLOW.md"]),
    "PLATFORM": ("PLATFORM.md", texts[ROOT / "PLATFORM.md"]),
    "ARCHITECTURE": ("ARCHITECTURE.md",
                     texts[ROOT / "ARCHITECTURE.md"]),
    "TESTING": ("TESTING.md", texts[ROOT / "TESTING.md"]),
}
# (特征短语, R 编号, 真源文档键)
D7_PHRASES = [
    ("通读消费方", "R01", "CONTEXT"),
    ("叠补丁", "R02", "CONTEXT"),
    ("上帝文件", "R04", "CONTEXT"),
    ("提交后需做即时记录", "R06", "CONTEXT"),
    ("视情况加诊断留痕", "R52", "CONTEXT"),
    ("非固定代码或硬编值", "R51", "CONTEXT"),
    ("样式零内联", "R09", "DEVELOPMENT"),
    ("安全区动态适配", "R10", "DEVELOPMENT"),
    ("框架语义先实证", "R11", "DEVELOPMENT"),
    ("大文件外科编辑", "R12", "DEVELOPMENT"),
    ("不逐字引用需求原话", "R13", "DEVELOPMENT"),
    ("数据四维", "R14", "DEVELOPMENT"),
    ("锁机制而非锁文本", "R16", "DEVELOPMENT"),
    ("先归一后解析", "R17", "DEVELOPMENT"),
    ("逐篇隔离", "R18", "DEVELOPMENT"),
    ("写盘归属守卫", "R19", "DEVELOPMENT"),
    ("不动 IDB/OPFS", "R45", "DEVELOPMENT"),
    ("不做同步后端", "R20", "DEVELOPMENT"),
    ("设备匹配验证", "R21", "DEVELOPMENT"),
    ("tree 只 iOS", "R22", "DEVELOPMENT"),
    ("真类型检", "R23", "DEVELOPMENT"),
    ("出包冒烟门", "R24", "DEVELOPMENT"),
    ("以 CI 为准", "R25", "DEVELOPMENT"),
    ("只认 L1 全绿", "R25", "WORKFLOW"),
    ("不留旧结论", "R26", "DEVELOPMENT"),
    ("窗口内归因", "R27", "DEVELOPMENT"),
    ("读落定值", "R28", "DEVELOPMENT"),
    ("探针纪律", "R29", "DEVELOPMENT"),
    ("init 链", "R38", "DEVELOPMENT"),
    ("复刻消费方校验", "R39", "DEVELOPMENT"),
    ("等待有界", "R49", "DEVELOPMENT"),
    ("MERGE GATE PASS", "R50", "DEVELOPMENT"),
    ("采样双条件", "R59", "DEVELOPMENT"),
    ("序位事实", "R54", "DEVELOPMENT"),
    ("判别景", "R55", "DEVELOPMENT"),
    ("确含本版所称", "R56", "DEVELOPMENT"),
    ("跨形态覆盖", "R58", "DEVELOPMENT"),
    ("部署判据", "R30", "WORKFLOW"),
    ("staging 用后销毁", "R31", "WORKFLOW"),
    ("字段白名单只有两个", "R32", "WORKFLOW"),
    ("逐批推", "R33", "WORKFLOW"),
    ("同文件同时只许", "R34", "WORKFLOW"),
    ("回显脱敏", "R35", "WORKFLOW"),
    ("同笔落", "R36", "WORKFLOW"),
    ("重跑 bindgen", "R37", "WORKFLOW"),
    ("覆盖安装", "R46", "WORKFLOW"),
    ("玻璃透出分档", "R41", "DESIGN"),
    ("字重两档", "R42", "DESIGN"),
    ("常态点图面", "R43", "DESIGN"),
    ("设置搜索删高级", "R47", "DESIGN"),
    ("全页浅色默认背景", "R48", "DESIGN"),
    ("先问三件事", "R40", "PLATFORM"),
    ("2000 行", "R44", "ARCHITECTURE"),
    ("600–1129", "R58", "DESIGN"),
    ("禁固定睡眠", "R29", "TESTING"),
]
d7_bad = []
for phrase, rid, src in D7_PHRASES:
    if phrase not in D7_DOCS[src][1]:
        d7_bad.append(
            f"D7 短语表漂移：「{phrase}」（{rid}）已不在"
            f"真源 {D7_DOCS[src][0]}，短语表须随纪律"
            f"改判同批维护")
d7_hits = 0
for key, (rel, text) in D7_DOCS.items():
    lines = text.splitlines()
    skip_until = -1
    if key == "DEVELOPMENT":
        # 第〇章索引区不入扫描
        for i, line in enumerate(lines):
            if line.startswith("## 一、"):
                skip_until = i
                break
    for i, line in enumerate(lines, 1):
        if i <= skip_until:
            continue
        if re.search(r"R\d{2}\b", line):
            continue  # 带红线编号引用的指针行豁免
        for phrase, rid, src in D7_PHRASES:
            if src == key:
                continue
            if phrase in line:
                d7_hits += 1
                d7_bad.append(
                    f"{rel}:{i} 纪律正文式重述（双轨）"
                    f"「{phrase}」（{rid}）：改引编号，"
                    f"正文只在真源 {D7_DOCS[src][0]}")
# ② CONTEXT 新鲜度
def _d7_date(s):
    return datetime.date.fromisoformat(s)
m_ctx = re.search(r"## 当前状态（(\d{4}-\d{2}-\d{2})）", ctx_text)
cl_dates = re.findall(r"^### (\d{4}-\d{2}-\d{2})",
                      texts[ROOT / "CHANGELOG.md"], re.M)
if not m_ctx:
    d7_bad.append("CONTEXT.md 缺「## 当前状态（YYYY-MM-DD）」节标题日期")
elif not cl_dates:
    d7_bad.append("CHANGELOG.md 无里程碑日期，D7② 日期对账无据")
else:
    gap = (_d7_date(max(cl_dates)) - _d7_date(m_ctx.group(1))).days
    if gap > 2:
        d7_bad.append(
            f"CONTEXT.md 当前状态节日期 {m_ctx.group(1)} 落后 "
            f"CHANGELOG 最新里程碑 {max(cl_dates)} 共 {gap} 天"
            f"（>2）：现行状态节须同步后刷新核对日期")
m_pkg = re.search(r"现行包 (\d+)\.(\d+)\.(\d+)(?:/(\d+))?",
                  ctx_text)
bm = re.search(r"CFBundleVersion</key><string>(\d+)</string>",
               build)
cur_build = bm.group(1) if bm else None
if not m_pkg:
    d7_bad.append(
        "CONTEXT.md 未声明「现行包 X.Y.Z/build」，"
        "现行状态节须写明现行包版本")
elif cur:
    pkg = tuple(int(x) for x in m_pkg.groups()[:3])
    if pkg != cur:
        d7_bad.append(
            f"CONTEXT.md 现行包 {'.'.join(map(str, pkg))} 与"
            f"构建版本 {'.'.join(map(str, cur))} 不一致："
            f"现行状态节须同步至出包后实况")
    elif m_pkg.group(4) and cur_build \
            and m_pkg.group(4) != cur_build:
        d7_bad.append(
            f"CONTEXT.md 现行包 build {m_pkg.group(4)} 与"
            f"构建 CFBundleVersion {cur_build} 不一致")
# ③ WORKFLOW §8 教训指针
ch6 = (texts[ROOT / "docs" / "LESSONS.md"]
       + texts[ROOT / "docs" / "LESSONS-PRESENT.md"]
       + texts[ROOT / "docs" / "LESSONS-THEMES.md"])
ch6_secs = set(re.findall(r"^### (6\.\d+)", ch6, re.M))
ch6_lessons = set(int(x) for x in
                  re.findall(r"^#### (\d+)\.", ch6, re.M))
wf_lines = wf_text.splitlines()
d7_ptr = d7_ptr_none = 0
for i, line in enumerate(wf_lines):
    mh = re.match(r"^### (8\.\d+) ", line)
    if not mh:
        continue
    ptr = None
    for j in range(i + 1, min(i + 5, len(wf_lines))):
        if wf_lines[j].startswith("> 教训指针："):
            ptr = wf_lines[j]
            break
    if ptr is None:
        d7_bad.append(
            f"docs/CHAINS.md §{mh.group(1)} 缺教训指针行"
            f"（节首 4 行内须有「> 教训指针：…」）")
        continue
    d7_ptr += 1
    if "无教训沉淀" in ptr:
        d7_ptr_none += 1
        continue
    secs = re.findall(r"六·(6\.\d+)", ptr)
    nums = []
    for grp in re.findall(r"第 ([\d、，–\- ]+) 条", ptr):
        for tok in re.split(r"[、， ]+", grp.strip()):
            if not tok:
                continue
            if "–" in tok or "-" in tok:
                a, b = re.split(r"[–\-]", tok)
                nums += list(range(int(a), int(b) + 1))
            else:
                nums.append(int(tok))
    if not secs or not nums:
        d7_bad.append(
            f"docs/CHAINS.md §{mh.group(1)} 教训指针不可"
            f"机器对账（须含「六·6.x」节号与「第 N 条」"
            f"条号，或显式声明无教训沉淀）：{ptr}")
        continue
    for s in secs:
        if s not in ch6_secs:
            d7_bad.append(
                f"docs/CHAINS.md §{mh.group(1)} 教训指针"
                f"所引 LESSONS 六·{s} 不存在")
    for n in nums:
        if n not in ch6_lessons:
            d7_bad.append(
                f"docs/CHAINS.md §{mh.group(1)} 教训指针"
                f"所引 LESSONS 第六章第 {n} 条不存在")
if d7_bad:
    for b in d7_bad[:40]:
        print(f"✗ 单源分工对账：{b}")
    if len(d7_bad) > 40:
        print(f"✗ 单源分工对账：…另有 {len(d7_bad) - 40} 项")
    fail = True
else:
    print(f"✓ 单源分工对账：现行文档无纪律正文式重述"
          f"（特征短语 {len(D7_PHRASES)} 条，带编号引用豁免）、"
          f"CONTEXT 状态节日期与版本对账一致、§8 教训指针 {d7_ptr} 节"
          f"齐全（无教训沉淀 {d7_ptr_none} 节）")

# --- D8) 报告结论状态头注（2026-12-19 文档单源批立） ---
# 规范见 docs/DOC-STANDARD.md 7.9：docs/reports 每份报告须
# 带结论状态头注，置于状态行之后、文件头 6 行内
# （与 D5 证据层状态行同窗），格式统一三式（行首）：
#   > 结论状态：现行
#   > 结论状态：已被 <相对路径> 取代
#   > 结论状态：历史证据
# 「已被…取代」目标路径相对报告目录或仓根解析，须
# 实存；格式错与取代目标悬空不分存量恒红。
# 存量策略开关 D8_STRICT_STOCK：批 D 补标 663 份
# 完成前为 False——存量缺失只警告计数，新增/改动
# 报告（git 变更集：工作树 diff + 分支 merge-base
# diff + HEAD~1 diff 并集）缺失即红；批 D 收口后
# 主线将开关置 True 切全量强制。CI 浅检出无 HEAD~1
# 时变更集为空、只警告——本地提交前跑本门是改动
# 强制的主执法点，全量强制后此限自动消失。
D8_STRICT_STOCK = True
# 点名豁免（逐条点名 + 理由，收口后移除）：
D8_EXEMPT = {
}
D8_OK = re.compile(
    r"^> 结论状态：(现行|历史证据|已被 (\S+) 取代)$")
def d8_changed():
    import subprocess as _sp
    def _git(*args):
        r = _sp.run(["git", "-C", str(ROOT), *args],
                    capture_output=True, text=True)
        return r.stdout if r.returncode == 0 else ""
    names = set()
    names |= set(_git("diff", "--name-only", "HEAD").split())
    mb = _git("merge-base", "HEAD", "origin/main").strip()
    if mb and mb != _git("rev-parse", "HEAD").strip():
        names |= set(_git("diff", "--name-only",
                          f"{mb}..HEAD").split())
    names |= set(_git("diff", "--name-only",
                      "HEAD~1..HEAD").split())
    return {n for n in names
            if n.startswith("docs/reports/")
            and n.endswith(".md")}
d8_changed_set = d8_changed()
d8_bad = []
d8_missing_stock = 0
d8_labeled = 0
for p in sorted((ROOT / "docs" / "reports").glob("*.md")):
    rel = str(p.relative_to(ROOT))
    head = p.read_text(encoding="utf-8").splitlines()[:15]
    cand = [l for l in head if l.startswith("> 结论状态：")]
    if cand:
        m = D8_OK.match(cand[0])
        if not m:
            d8_bad.append(
                f"{rel}（结论状态头注格式错：「{cand[0]}」，"
                f"须为「> 结论状态：现行」/「> 结论状态："
                f"已被 <相对路径> 取代」/「> 结论状态："
                f"历史证据」三式之一）")
            continue
        d8_labeled += 1
        if m.group(2):
            tgt = m.group(2)
            if not ((p.parent / tgt).exists()
                    or (ROOT / tgt).exists()
                    or (ROOT / "docs" / tgt).exists()):
                d8_bad.append(
                    f"{rel}（结论状态取代目标「{tgt}」不存在）")
        continue
    if rel in d8_changed_set and p.name not in D8_EXEMPT:
        d8_bad.append(
            f"{rel}（新增/改动报告缺结论状态头注，"
            f"格式见 DEVELOPMENT 7.9）")
    elif D8_STRICT_STOCK and p.name not in D8_EXEMPT:
        d8_bad.append(f"{rel}（存量报告缺结论状态头注）")
    else:
        d8_missing_stock += 1
if d8_bad:
    for b in d8_bad[:40]:
        print(f"✗ 报告结论状态：{b}")
    if len(d8_bad) > 40:
        print(f"✗ 报告结论状态：…另有 {len(d8_bad) - 40} 项")
    fail = True
else:
    print(f"✓ 报告结论状态：已标 {d8_labeled} 份格式合规、"
          f"取代目标全部实存")
if d8_missing_stock:
    print(f"⚠ 报告结论状态：存量 {d8_missing_stock} 份缺头注"
          f"（点名豁免中，只警告不判红；豁免件补标后"
          f"移除 D8_EXEMPT 对应条目）")


# --- D9) 孤儿指针与重复裁定（硬，2026-12-23 文档一档立） ---
# 行为口径：现行层文件须被 DOCS.md 索引引用（孤儿判红）；
# DECISIONS 裁定条须带日期与正文指针、指针文件实存、
# 同日同裁定标题重复登记判红。锁登记行为不锁措辞。
d9_bad = []
docs_idx = texts[ROOT / "docs" / "DOCS.md"]
for rel in CUR_LAYER:
    if rel == "docs/DOCS.md":
        continue
    if pathlib.Path(rel).name not in docs_idx:
        d9_bad.append(f"{rel}（现行层孤儿：未被 docs/DOCS.md 索引引用）")
dec = texts.get(ROOT / "docs" / "DECISIONS.md", "")
seen_dec = set()
n_dec = 0
for line in dec.splitlines():
    m = re.match(r"^- \[(\d{4}-\d{2}-\d{2})\] (.+?)。正文：`([^`]+)`", line)
    if line.startswith("- ["):
        n_dec += 1
        if not m:
            d9_bad.append(f"docs/DECISIONS.md 裁定条格式错：{line[:60]}")
            continue
        key = (m.group(1), m.group(2))
        if key in seen_dec:
            d9_bad.append(f"docs/DECISIONS.md 重复裁定登记：{key[0]} {key[1]}")
        seen_dec.add(key)
        ptr = m.group(3).split()[0]
        if not (ROOT / ptr).exists() and ptr not in basenames:
            d9_bad.append(f"docs/DECISIONS.md 正文指针悬空：{ptr}")
if d9_bad:
    for b in d9_bad:
        print(f"✗ 孤儿与重复裁定：{b}")
    fail = True
else:
    print(f"✓ 孤儿与重复裁定：现行层全部入索引、裁定登记 {n_dec} 条无重复且指针实存")


# --- D10) 漂移与规格一致性（硬，2026-12-23 文档三档立） ---
# ① SPEC 每行功能面须有口径指针文件实存、验收/证据/L1
#    三列非空；② DECISIONS 正文指针文件须被 SPEC 或
#    DOCS 索引引用（裁定与规格/索引一致）；③ 现行层
#    同一 H3 标题跨文件重复出现报警判红（规则漂移
#    信号，节号前缀剥离后比对；目录/指针节豁免）。
d10_bad = []
spec = texts.get(ROOT / "docs" / "SPEC.md", "")
n_spec = 0
for line in spec.splitlines():
    if line.startswith("| ") and "功能面" not in line and "---" not in line:
        cells = [c.strip() for c in line.strip("|").split("|")]
        n_spec += 1
        if len(cells) != 5 or not all(cells):
            d10_bad.append(f"docs/SPEC.md 功能面行列不齐：{line[:60]}")
            continue
        for ptr in re.findall(r"`([^`]+)`", cells[1]):
            if not (ROOT / ptr).exists():
                d10_bad.append(f"docs/SPEC.md 口径指针悬空：{ptr}")
for line in dec.splitlines():
    m = re.match(r"^- \[\d{4}-\d{2}-\d{2}\] .+?。正文：`([^`]+)`", line)
    if m:
        ptr = m.group(1).split()[0]
        if pathlib.Path(ptr).name not in spec and pathlib.Path(ptr).name not in docs_idx:
            d10_bad.append(f"docs/DECISIONS.md 裁定正文 {ptr} 未被 SPEC/DOCS 引用（一致性漂移）")
from collections import defaultdict
h3 = defaultdict(set)
for rel in CUR_LAYER:
    if rel.startswith("docs/user/"):
        continue
    for line in texts[ROOT / rel].splitlines():
        m = re.match(r"^### (?:\d+\.\d+\s+)?(.+)$", line)
        if m and len(m.group(1)) >= 6:
            h3[m.group(1).strip()].add(rel)
for title, where in sorted(h3.items()):
    if len(where) > 1:
        d10_bad.append(f"H3 标题跨文件重复「{title}」：{sorted(where)}（漂移信号，合并或改名区分）")
if d10_bad:
    for b in d10_bad[:40]:
        print(f"✗ 漂移与规格一致性：{b}")
    fail = True
else:
    print(f"✓ 漂移与规格一致性：SPEC {n_spec} 功能面指针与三列齐全、裁定引用一致、H3 无跨文件重复")

# --- D11) README 双语对账与口径一致性（硬，2026-12-23 立） ---
# 行为口径：中英 README 节结构（H2/H3 数）一致、现行版
# 本号与双端入口两边都在、已取代口径短语不得残留。
# 锁同步行为不锁措辞；版本认 CONTEXT 现行包。
d11_bad = []
rm_zh = texts.get(ROOT / "README.md", "")
rm_en = texts.get(ROOT / "README.en.md", "")
for lvl in ("## ", "### "):
    nz = sum(1 for l in rm_zh.splitlines() if l.startswith(lvl))
    ne = sum(1 for l in rm_en.splitlines() if l.startswith(lvl))
    if nz != ne:
        d11_bad.append(f"README 双语 {lvl.strip()} 节数不一致：中 {nz} 英 {ne}")
ctx = texts.get(ROOT / "CONTEXT.md", "")
mv = re.search(r"现行包[^\d]*(\d+\.\d+\.\d+)[^\d]*(\d+)", ctx)
if mv:
    for name, t in (("README.md", rm_zh), ("README.en.md", rm_en)):
        if mv.group(1) not in t or mv.group(2) not in t:
            d11_bad.append(f"{name} 未带现行版本 {mv.group(1)}/{mv.group(2)}")
for name, t, guide, other in (("README.md", rm_zh, "docs/user/guide.md", "README.en.md"),
                              ("README.en.md", rm_en, "docs/user/guide.en.md", "README.md")):
    # 首屏统一图标徽章导航：七徽章带 logo、目标齐全
    if t.count("img.shields.io") < 7 or t.count("logo=") < 7:
        d11_bad.append(f"{name} 首屏徽章导航不齐（须七枚带 logo 徽章）")
    for target in ("canopies-moment.pages.dev", guide, other, "blob/main/LICENSE", "commits/main"):
        if target not in t:
            d11_bad.append(f"{name} 徽章导航缺目标 {target}")
    if mv:
        # 版本号只在下载徽章出现一次（链接 tag 不计）
        body = t.replace(f"releases/tag/v{mv.group(1)}", "")
        if body.count(mv.group(1)) != 1:
            d11_bad.append(f"{name} 版本号出现 {body.count(mv.group(1))} 次，须只在下载徽章一次")
for stale in ("长按块可以拖动排序", "Long-press a block to drag"):
    for name, t in (("README.md", rm_zh), ("README.en.md", rm_en)):
        if stale in t:
            d11_bad.append(f"{name} 残留已取代口径：{stale}")
if d11_bad:
    for b in d11_bad:
        print(f"✗ README 双语对账：{b}")
    fail = True
else:
    print("✓ README 双语对账：节结构一致、现行版本与双端入口在位、无已取代口径残留")


# --- D12) 排版规范（硬，2026-12-23 立，DOC-STANDARD 7.10） ---
# 行为口径：现行层内部册头部齐全（H1/定位/回索引/目录）、
# 标题无 emoji（README 除外）、图片 alt 非空且宽度在档位内、
# 提示块定级合法。锁排版行为不锁措辞。
import unicodedata
d12_bad = []
D12_HEAD = [r for r in CUR_LAYER if not r.startswith("docs/user/")
            and r not in ("README.md", "README.en.md")]
for rel in D12_HEAD:
    lines = texts[ROOT / rel].splitlines()
    head = "\n".join(lines[:40])
    if not any(l.startswith("# ") for l in lines[:3]):
        d12_bad.append(f"{rel} 头部缺 H1")
    if "文档索引" not in head:
        d12_bad.append(f"{rel} 头部缺回索引行")
    n_h2 = sum(1 for l in lines if l.startswith("## "))
    n_h3 = sum(1 for l in lines if l.startswith("### "))
    if (n_h2 >= 2 or n_h3 >= 1) and "本文目录" not in head:
        d12_bad.append(f"{rel} 头部缺本文目录")
for rel in CUR_LAYER + ["docs/WEB.md"]:
    if rel in ("README.md", "README.en.md"):
        continue
    for line in texts[ROOT / rel].splitlines():
        if re.match(r"^#{1,3} ", line) and any(
                ord(c) >= 0x1F000 or 0x2600 <= ord(c) <= 0x27BF
                for c in line):
            d12_bad.append(f"{rel} 标题含 emoji：{line[:50]}")
    for m in re.finditer(r'<img [^>]*>', texts[ROOT / rel]):
        tag = m.group(0)
        if "img.shields.io" in tag:
            continue
        alt = re.search(r'alt="([^"]*)"', tag)
        if not alt or not alt.group(1).strip():
            d12_bad.append(f"{rel} 图片缺 alt：{tag[:70]}")
        w = re.search(r'width="(\d+)"', tag)
        if w and w.group(1) not in ("80", "240", "360", "520"):
            d12_bad.append(f"{rel} 图片宽度非档位 {w.group(1)}：{tag[:70]}")
    for m in re.finditer(r'!\[([^\]]*)\]\(', texts[ROOT / rel]):
        if not m.group(1).strip():
            d12_bad.append(f"{rel} 图片缺 alt（md 形态）")
    for m in re.finditer(r'^> \[!(\w+)\]', texts[ROOT / rel], re.M):
        if m.group(1) not in ("NOTE", "TIP", "IMPORTANT", "WARNING", "CAUTION"):
            d12_bad.append(f"{rel} 提示块定级非法：{m.group(1)}")
if d12_bad:
    for b in d12_bad[:40]:
        print(f"✗ 排版规范：{b}")
    fail = True
else:
    print(f"✓ 排版规范：头部 {len(D12_HEAD)} 册齐全、标题无 emoji、图片 alt/宽度档、提示块定级合法")


# --- D13) 外链探活（登记不误报，2026-12-23 立） ---
# 默认跳过（CI 无网/限流不误报）；每日核销以
# VERIFY_DOCS_EXTERNAL=1 bash scripts/verify_docs.sh
# 启用。探活失败只登记警告、不判红，连续失败由
# 每日核销人工定性（真失效改链、网络抖动忽略）。
import os as _os
if _os.environ.get("VERIFY_DOCS_EXTERNAL") == "1":
    import urllib.request, urllib.error
    ext = set()
    for rel in CUR_LAYER + ["docs/WEB.md", "CONTRIBUTING.md",
                            "SECURITY.md"]:
        if (ROOT / rel).exists():
            ext |= set(re.findall(r"https://[^)\s\"'<>]+",
                                  texts.get(ROOT / rel, "")))
    ext = sorted(u.rstrip("，。；：）`") for u in ext
                 if "（" not in u and "${" not in u
                 and "`" not in u)
    ext_bad = []
    for u in ext:
        try:
            req = urllib.request.Request(
                u, method="HEAD",
                headers={"User-Agent": "verify-docs"})
            with urllib.request.urlopen(req, timeout=10) as r:
                if r.status >= 400:
                    ext_bad.append(f"{u} HTTP {r.status}")
        except Exception as e:
            ext_bad.append(f"{u} {type(e).__name__}")
    if ext_bad:
        for b in ext_bad:
            print(f"⚠ 外链探活登记（不判红）：{b}")
    else:
        print(f"✓ 外链探活：{len(ext)} 条全部可达")
else:
    print("○ 外链探活：默认跳过（每日核销 VERIFY_DOCS_EXTERNAL=1 启用，失败登记不误报）")

# --- D14) 截图资产清单对账（硬，2026-12-23 立） ---
# screenshots/ 目录与清单逐件一致、清单引用处实存、
# 每件至少被一处文档引用（未引用不留仓）。
d14_bad = []
shot_dir = ROOT / "screenshots"
shot_list = shot_dir / "README.md"
if not shot_list.exists():
    d14_bad.append("screenshots/README.md 清单缺失")
else:
    lt = shot_list.read_text(encoding="utf-8")
    listed = set(re.findall(r"`([\w-]+\.jpg)`", lt))
    actual = {q.name for q in shot_dir.glob("*.jpg")}
    for n in sorted(actual - listed):
        d14_bad.append(f"screenshots/{n} 未入清单")
    for n in sorted(listed - actual):
        d14_bad.append(f"清单登记 {n} 但文件缺失")
    refd = set()
    for src in ("README.md", "README.en.md", "docs/WEB.md"):
        refd |= set(re.findall(r"screenshots/([\w-]+\.jpg)",
                               texts[ROOT / src]))
    for n in sorted(actual - refd):
        d14_bad.append(f"screenshots/{n} 未被文档引用")
if d14_bad:
    for b in d14_bad[:40]:
        print(f"✗ 截图资产清单：{b}")
    fail = True
else:
    print("✓ 截图资产清单：目录与清单逐件一致、引用齐全")

# --- D15) 语义过时状态（硬，2027-01-02 立） ---
# 此前 D1–D14 查链接/索引/release/结构/单源双轨，
# 不查语义时效：「313 在建」在 324 时点仍挂现行层、
# CHANGELOG 目录「未发布」锚点无对应节（D1 跳同文件
# # 锚点）均漏过。D15 锁两条行为不锁措辞：
#  ① CHANGELOG 本文目录的同文件锚点须有对应标题节；
#  ② 现行层（CUR_LAYER，CHANGELOG 本身为版本史除外）
#     出现「<build> 在建/出包中/出包进行中/待判/
#     真机未判/未装机/未出包/待账号门」且 build 已
#     过时即红。最新 build 认 CHANGELOG 节标题最大值
#     （机器真源，不硬编）；新鲜窗 = 最新 build 与前
#     两包（现行包出包/装机判读、上一包销账收尾均可
#     合法待判），build < 最新-2 的待判类状态视为
#     应已销账或被取代、残留即只进不出判红。
# 豁免：dated 条目行（- [YYYY-MM-DD] 决策史/登记账，
# 正文不回改）与下表逐条点名的历史登记行；行内已标
# 「已结/已被…取代」者不判（状态已自明结案）。
D15_FRESH_MARGIN = 2
D15_PHRASES = ("在建", "出包进行中", "出包中", "待判",
               "真机未判", "未装机", "未出包", "待账号门")
D15_EXEMPT = {
    # GATES 红族登记表：276 未出包为 2026-12-27 时点
    # 登记行标题本身，属 dated 登记账、正文不回改。
    ("docs/GATES.md", 276, "未出包"),
}
D15_BUILD = re.compile(r"(?<!\d)([1-9]\d{2})(?!\d)")
D15_DATED = re.compile(r"^\s*-\s*\[\d{4}-\d{2}-\d{2}\]")

def d15_anchor_bad(text):
    """CHANGELOG 目录锚点无对应节的锚点清单。"""
    toc = text.split("本文目录", 1)
    if len(toc) < 2:
        return ["（缺本文目录）"]
    toc = toc[1].split("\n## ", 1)[0]
    have = slugs(text)
    return [frag for frag in
            re.findall(r"\]\(#([^)\s]+)\)", toc)
            if urllib.parse.unquote(frag).lower() not in have]

def d15_stale_hits(rel, lines, latest):
    """现行层过时状态命中 [(行号, build, 状态词)]。"""
    hits = []
    for i, line in enumerate(lines):
        phrase = next((w for w in D15_PHRASES if w in line),
                      None)
        if not phrase or D15_DATED.match(line):
            continue
        if "已结" in line or "已被" in line and "取代" in line:
            continue
        # 状态词与 build 可分行（如「313 在建、/真机未判」）：
        # build 认本行内距状态词最近者，本行无 build 才
        # 回看上一行（同行多 build 时不串邻账）。
        pos = line.index(phrase)
        cands = [(abs(bm.start() - pos), int(bm.group(1)))
                 for bm in D15_BUILD.finditer(line)]
        if not cands and i:
            cands = [(0, int(bm.group(1)))
                     for bm in D15_BUILD.finditer(lines[i - 1])]
        if cands:
            build = min(cands)[1]
            if build < latest - D15_FRESH_MARGIN \
                    and (rel, build, phrase) not in D15_EXEMPT:
                hits.append((i + 1, build, phrase))
    return hits

# 负对照自证（合成样本锁判定行为，样本 build 相对
# latest 派生不硬编现行值）：锚点缺节须红、有节须绿；
# 过时 build 待判须红、新鲜窗内待判须绿、dated
# 决策史行须绿。任一不符即门禁自身失效判红。
cl_text = texts[ROOT / "CHANGELOG.md"]
d15_latest = max(
    (int(x) for x in re.findall(
        r"^## .*（(\d{3})）", cl_text, re.M)),
    default=0)
d15_self_bad = []
if not d15_anchor_bad("本文目录\n- [x](#无此节)\n\n## 实节\n"):
    d15_self_bad.append("负对照：目录锚点无节未判红")
if d15_anchor_bad("本文目录\n- [x](#实节)\n\n## 实节\n"):
    d15_self_bad.append("负对照：目录锚点有节误判红")
_old = d15_latest - D15_FRESH_MARGIN - 1
if not d15_stale_hits("DESIGN.md",
                      [f"{_old} 在建"], d15_latest):
    d15_self_bad.append("负对照：过时 build 在建未判红")
if d15_stale_hits("DESIGN.md",
                  [f"{d15_latest} 出包中"], d15_latest):
    d15_self_bad.append("负对照：新鲜窗 build 出包中误判红")
if d15_stale_hits("docs/DECISIONS.md",
                  [f"- [2026-12-22] {_old} 待账号门"],
                  d15_latest):
    d15_self_bad.append("负对照：dated 决策史行误判红")

d15_bad = list(d15_self_bad)
for frag in d15_anchor_bad(cl_text):
    d15_bad.append(
        f"CHANGELOG.md 目录锚点 #{frag} 无对应节"
        f"（删目录行或补节）")
d15_scanned = 0
for rel in CUR_LAYER:
    if rel == "CHANGELOG.md":
        continue  # 版本史本身，dated 节不回改
    d15_scanned += 1
    for ln, build, phrase in d15_stale_hits(
            rel, texts[ROOT / rel].splitlines(), d15_latest):
        d15_bad.append(
            f"{rel}:{ln} 过时状态「{build} {phrase}」"
            f"（最新 build {d15_latest}，新鲜窗前"
            f" {D15_FRESH_MARGIN} 包；更新为现行事实或"
            f"删残留，dated 历史入登记豁免）")
if d15_bad:
    for b in d15_bad[:40]:
        print(f"✗ 语义过时状态：{b}")
    fail = True
else:
    print(f"✓ 语义过时状态：CHANGELOG 目录锚点全有对应节、"
          f"现行层 {d15_scanned} 份无过时 build 状态残留"
          f"（最新 build {d15_latest}，新鲜窗前 "
          f"{D15_FRESH_MARGIN} 包，dated/登记豁免；"
          f"负对照自证绿）")

if fail:
    print("再生：一键再生计数/清单 → bash scripts/regen_counts.sh（线 AB）")
sys.exit(1 if fail else 0)
PYEOF

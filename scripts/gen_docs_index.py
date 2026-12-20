#!/usr/bin/env python3
# 生成 docs/DOCS.md 第三节（证据层名录）的唯一工具
# （2026-12-02 索引 B1 改造立，评估与方案见
# docs/archive/docs-governance/eval_docs_index_duplication_20261202.md，
# 落地账见 docs/archive/docs-governance/fix_docs_index_generated_20261202.md）。
#
# 口径（生成纪律见 DEVELOPMENT.md 第七章 7.7）：
#  - §三整段由本脚本从磁盘文件机械生成，禁止手写、手改；
#    手改会被 scripts/verify_docs.sh 的 D3 逐字对账判红。
#  - 数据源：docs/reports/*.md 与 docs/archive/**/*.md 的
#    文件名 + 各文件标题行（H1 首个 `# ` 行）原文。
#  - 分组：按文件名前缀（首个 `_` 前的词）归组，命名线
#    顺序沿现行 §三结构（fix / audit+audit2 / impl /
#    release / feat / plan / refactor / diagnose / diag /
#    repay），其余前缀归「其他单件 / 小组」；组内按文件
#    名升序。组用途一句话是组级元数据，写在本脚本内，
#    改组注 = 改本脚本后重跑生成。
#  - 新报告入册流程：文件落入 docs/reports/ 后跑一次
#    本脚本即可，不再手工登记 DOCS。
#
# 用法：
#   python3 scripts/gen_docs_index.py           写回 DOCS.md
#   python3 scripts/gen_docs_index.py --check   只对账（一致 0 / 不一致 1）
#   python3 scripts/gen_docs_index.py --print   生成结果打到 stdout
import pathlib
import re
import sys

SECTION_START = "## 三、"
SECTION_END = "## 处置账"

# 命名线分组顺序：（前缀集合, 组标题模板, 组用途一句话）
# {n} 在渲染时替换为该组份数。
GROUPS = [
    ({"v0.9", "v1.0", "v1.1", "v1.2", "v1.3", "v1.4", "INDEX"},
     "版本合并文档（{n} 份）",
     "过程报告按迭代版本合并（2026-12-20 线 BD）：每版本一份，含各版出包账节与线报告精简条目；新线收口即时追加进当前版本文档，不再一线一文件。"),
    ({"fix"},
     "fix_* — 修复线（{n} 份）",
     "单点缺陷或机制问题的定因、根治落码与防回归断言记录，是 reports 的主体。"),
    ({"audit", "audit2"},
     "audit_* / audit2_* — 审计线（{n} 份）",
     "只读全面排查与差距盘点：逐线对齐原版/Web 规格、数值级差异与定因取证，不直接改代码。"),
    ({"impl"},
     "impl_* — 实现线（{n} 份）",
     "已定案方案的落地实现报告：落点、口径对账与验收结果。"),
    ({"release"},
     "release_* — 发布线（{n} 份）",
     "逐版发布报告：该版内容、构建与冒烟/装机判读，构成原生版本账的证据层。"),
    ({"feat"},
     "feat_* — 功能线（{n} 份）",
     "新功能的方案与落地记录。"),
    ({"plan"},
     "plan_* — 方案线（{n} 份）",
     "立项方案、路线设计与排期，未落码或分批落码的依据。"),
    ({"refactor"},
     "refactor_* — 重构线（{n} 份）",
     "结构重构与去兼容清理的方案与落地。"),
    ({"diagnose"},
     "diagnose_* — 定因线（{n} 份）",
     "疑难问题的专项定因过程与证据链。"),
    ({"diag"},
     "diag_* — 诊断线（{n} 份）",
     "Diag 日志体系、打点与诊断页相关专项。"),
    ({"repay"},
     "repay_* — 还债线（{n} 份）",
     "技术债与历史欠账的偿还记录。"),
]
ARCHIVE_TITLE = "docs/archive/ — 归档打包（{n} 份）"
ARCHIVE_INTRO = ("已执行完毕的历史链按主题精简合并（2026-12-20 线 BD）："
                 "每主题一份合并文档、每条一句话，原始文件已删除、"
                 "git 历史可溯；总索引见 docs/archive/INDEX.md。"
                 "现行口径以根规范为准，本层只作证据回溯。")
OTHER_TITLE = "其他单件 / 小组（{n} 份）"


def h1_of(path):
    m = re.search(r"^# (.+)$", path.read_text(encoding="utf-8"), re.M)
    if not m:
        raise ValueError(f"{path}：无标题行（H1），先补标题再生成")
    return m.group(1).strip()


# 结论状态头注（DEVELOPMENT 7.9，D8 机器门）：名录随
# 报告头注标注——被取代标「→取代」指向承接报告，
# 历史证据标「（历史证据）」，现行与未标记者不加标
# （未标存量由 verify_docs D8 警告计数，批 D 补标中）。
CONCLUSION = re.compile(
    r"^> 结论状态：(现行|历史证据|已被 (\S+) 取代)$", re.M)


def conclusion_suffix(path):
    m = CONCLUSION.search(
        "\n".join(path.read_text(encoding="utf-8")
                  .splitlines()[:15]))
    if not m:
        return ""
    if m.group(2):
        return f" →取代 `{m.group(2)}`"
    if m.group(1) == "历史证据":
        return "（历史证据）"
    return ""


def prefix_of(name):
    stem = name[:-3] if name.endswith(".md") else name
    return stem.split("_", 1)[0] if "_" in stem else stem


def collect(root):
    """返回 (reports, archive)：各为 Path 列表（升序、全序确定）。

    排序键一律显式字节序（UTF-8 字节 = 码点序），不依赖 locale
    与文件系统遍历序：reports 在平铺目录内文件名唯一，键 =
    文件名字节；archive 存在跨目录同名文件（各链 INDEX.md），
    键 = (文件名字节, 相对路径字节) 构成全序，同名项以所在
    目录字节序定序。曾只按文件名排序，同名项靠稳定排序保留
    rglob 的文件系统遍历序，落码机与 CI 生成序不一致致
    verify D3 在 CI 判红（2026-12-02 定因，见
    docs/archive/docs-governance/fix_ci_docs_index_order_20261202.md）。
    """
    reports_dir = root / "docs" / "reports"
    archive_dir = root / "docs" / "archive"
    reports = sorted(reports_dir.glob("*.md"),
                     key=lambda p: p.name.encode("utf-8"))
    archive = sorted(
        archive_dir.rglob("*.md"),
        key=lambda p: (p.name.encode("utf-8"),
                       p.relative_to(archive_dir)
                        .as_posix().encode("utf-8")))
    return reports, archive


def build_section(root):
    """生成 §三整段文本（以单个 \\n 结尾，不含其后空行）。

    返回 (section_text, n_reports, n_archive)。
    """
    reports, archive = collect(root)
    named = set()
    for keys, _, _ in GROUPS:
        named |= keys
    buckets = []
    used = set()
    for keys, title, intro in GROUPS:
        files = [p for p in reports if prefix_of(p.name) in keys]
        used |= {p.name for p in files}
        buckets.append((title, intro, files))
    others = [p for p in reports if p.name not in used]
    # 其他组组注：前缀实况机械生成（份数降序、同数按前缀升序）
    from collections import Counter
    cnt = Counter(prefix_of(p.name) for p in others)
    facts = "、".join(
        f"{k} {v}" for k, v in
        sorted(cnt.items(), key=lambda kv: (-kv[1], kv[0])))
    other_intro = (f"未入上列命名线的单件与小组（本组前缀实况："
                   f"{facts}），各自主题见文件名与标题。")
    buckets.append((OTHER_TITLE, other_intro, others))

    out = []
    out.append(f"## 三、历史归档：docs/reports/（{len(reports)} 份）"
               f"与 docs/archive/（{len(archive)} 份）")
    out.append("")
    out.append("> **本节由脚本生成，勿手改。** 生成命令："
               "`python3 scripts/gen_docs_index.py`（生成纪律见 "
               "`DEVELOPMENT.md` 第七章 7.7）。新报告只需把文件落入 "
               "`docs/reports/` 对应版本文档再跑一次生成即入册；"
               "`scripts/verify_docs.sh` 的 D3 对本节与生成结果逐字对账。")
    out.append("")
    out.append("按文件名前缀分组。每组先给用途，组内逐份列文件名与"
               "一句话用途（= 各报告标题行原文，不再二次手写）。"
               "全量覆盖，不遗漏。报告结论状态随名录标注：被取代者"
               "标「→取代」指向承接报告，历史证据标「（历史证据）」"
               "（头注格式见 `DEVELOPMENT.md` 7.9）。")
    for title, intro, files in buckets:
        if not files:
            continue
        out.append("")
        out.append(f"### {title.format(n=len(files))}")
        out.append("")
        out.append(intro)
        out.append("")
        for p in files:
            out.append(f"- `{p.name}` — {h1_of(p)}"
                       f"{conclusion_suffix(p)}")
    if archive:
        out.append("")
        out.append(f"### {ARCHIVE_TITLE.format(n=len(archive))}")
        out.append("")
        out.append(ARCHIVE_INTRO)
        out.append("")
        for p in archive:
            out.append(f"- `{p.name}` — {h1_of(p)}")
    return "\n".join(out) + "\n", len(reports), len(archive)


def section_span(text):
    """DOCS.md 中 §三段的 [start, end) 字符区间。

    end 指向「## 处置账」行首；段内规范形态 = 生成文本 + 一个
    空行（即 text[start:end] 应等于 section + "\\n"）。
    """
    start = text.index("\n" + SECTION_START) + 1
    end = text.index("\n" + SECTION_END) + 1
    return start, end


def extract_section(text):
    start, end = section_span(text)
    return text[start:end]


def main(argv):
    root = pathlib.Path(__file__).resolve().parent.parent
    docs_path = root / "docs" / "DOCS.md"
    section, n_rep, n_arc = build_section(root)
    if "--print" in argv:
        sys.stdout.write(section)
        return 0
    text = docs_path.read_text(encoding="utf-8")
    start, end = section_span(text)
    current = text[start:end]
    if "--check" in argv:
        if current == section + "\n":
            print(f"✓ DOCS §三与生成结果逐字一致"
                  f"（reports {n_rep} 份 + archive {n_arc} 份）")
            return 0
        cur_lines = current.splitlines()
        new_lines = (section + "\n").splitlines()
        for i, (a, b) in enumerate(zip(cur_lines, new_lines)):
            if a != b:
                print(f"✗ DOCS §三与生成结果不一致，首个差异在"
                      f"段内第 {i + 1} 行：\n  现行：{a}\n  生成：{b}")
                break
        else:
            print(f"✗ DOCS §三与生成结果行数不一致："
                  f"现行 {len(cur_lines)} 行 vs 生成 {len(new_lines)} 行")
        return 1
    docs_path.write_text(text[:start] + section + "\n" + text[end:],
                         encoding="utf-8")
    print(f"已生成 DOCS §三：reports {n_rep} 份 + archive {n_arc} 份"
          f"（{len(section.splitlines())} 行）")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

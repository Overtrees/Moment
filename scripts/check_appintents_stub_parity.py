#!/usr/bin/env python3
# AppIntents 元数据抽取桩面同步锁：抽取遍只编
# MomentIOS27.swift + scripts/appintents_stubs.swift，
# IOS27 新增外部引用漏补桩即双链（sim/真机）构建红
# （270 三 Intent、32fe4aa6 locked/sourcedTitle 两度
# 同型）。本锁静态对账：IOS27 对桩类型的成员访问
# （类型名./类型名.shared./已知实例接收者/$0）必须
# ⊆ 桩声明 ∪ IOS27 自身 extension MemoItem 成员。
# 漏补桩在静态门即红，不等构建轮。
# 用法：check_appintents_stub_parity.py [--stub P]
# [--ios27 P]；全过打印 STUB PARITY OK。
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
stub_path = ROOT / "scripts" / "appintents_stubs.swift"
ios27_path = ROOT / "rust/apps/ios/app/MomentIOS27.swift"
args = sys.argv[1:]
while args:
    flag, val, args = args[0], args[1], args[2:]
    if flag == "--stub":
        stub_path = Path(val)
    elif flag == "--ios27":
        ios27_path = Path(val)
    else:
        sys.exit(f"unknown arg {flag}")


def code(path):
    return "\n".join(
        ln for ln in path.read_text(encoding="utf-8").split("\n")
        if not ln.lstrip().startswith("//"))


# 桩声明面：顶格类型声明切当前类型；成员认
# var/let/func/case 与嵌套类型名（嵌套枚举 case
# 归外层类型，多收 ext/app 无害）。
members = {}
cur = None
for ln in code(stub_path).split("\n"):
    m = re.match(r"(?:final\s+)?(?:class|struct|enum)\s+(\w+)", ln)
    if m:
        cur = m.group(1)
        members.setdefault(cur, set())
        continue
    if cur is None:
        continue
    m = re.search(r"(?:static\s+)?(?:var|let|func)\s+(\w+)", ln)
    if m:
        members[cur].add(m.group(1))
        continue
    m = re.match(r"\s+(?:enum|struct|class)\s+(\w+)", ln)
    if m:
        members[cur].add(m.group(1))
        continue
    m = re.match(r"\s+case\s+([\w,\s]+)", ln)
    if m:
        members[cur].update(
            c.strip() for c in m.group(1).split(",") if c.strip())

ios27 = code(ios27_path)
# IOS27 自身 extension MemoItem 成员（systemPlainText
# /systemTitle）非桩面，入允许集。
ext = re.search(r"extension MemoItem \{(.*?)\n\}", ios27, re.S)
if ext:
    members.setdefault("MemoItem", set()).update(
        re.findall(r"(?:var|let|func)\s+(\w+)", ext.group(1)))

fail = []
# 类型名.member 与类型名.shared.member
for typ in members:
    for m in re.finditer(rf"(?<!\w){typ}\.(\w+)", ios27):
        if m.group(1) not in members[typ]:
            fail.append(f"{typ}.{m.group(1)} 不在桩声明面")
    for m in re.finditer(rf"(?<!\w){typ}\.shared\.(\w+)", ios27):
        if m.group(1) not in members[typ]:
            fail.append(f"{typ}.shared.{m.group(1)} 不在桩声明面")
# 已知实例接收者（IOS27 内类型恒定者）
for recv, typ in {"memo": "MemoItem", "item": "MemoItem",
                  "library": "Library", "b": "BlockState"}.items():
    for m in re.finditer(rf"(?<!\w){recv}\.(\w+)", ios27):
        if m.group(1) not in members.get(typ, set()):
            fail.append(f"{recv}.{m.group(1)}（{typ}）不在桩声明面")
# $0 闭包参在 IOS27 内只为 MemoItem /
# BridgePluginInstalled 两型，认并集。
dollar0 = members.get("MemoItem", set()) | members.get(
    "BridgePluginInstalled", set())
for m in re.finditer(r"\$0\.(\w+)", ios27):
    if m.group(1) not in dollar0:
        fail.append(f"$0.{m.group(1)} 不在桩声明面")

if fail:
    for f in sorted(set(fail)):
        print("STUB-PARITY:", f)
    sys.exit(1)
print(f"STUB PARITY OK（桩类型 {len(members)}、"
      f"成员 {sum(len(v) for v in members.values())}）")

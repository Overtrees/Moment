# verify_ios 分段 99：组 [462] 灵动岛系统
# 面副题用户话阶段名（2026-12-31 用户裁
# 定）：持续处理系统面（锁屏/灵动岛）副题
# 与自有实况 stageLabel 同口径，不显工具
# 名；60s 尾驻暂不动等证书。负对照：任一
# 系统写者绕过 systemSubtitle 直写工具名
# 即红。
echo "[462] 系统面副题阶段名（负对照：登记/更新副题直写工具名即红）"
ord462=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
cont = code("MomentContinuedProcessing.swift")
live = code("MomentLiveOps.swift")

# 行为模型：镜像 stageLabel + systemSubtitle
# 判据（阶段词表认 zh 样本，标识形归进行
# 中、scenario/uitest 归场景运行、计数保留）
STAGE = {"已完成", "已失败", "进行中",
         "已取消", "插件运行", "场景运行",
         "导出备份", "导入备份", "桥连接"}
def stage_label(step):
    if not step:
        return step
    if step in STAGE:
        return step
    if step.startswith(("scenario:", "uitest:")):
        return "场景运行"
    if any(c in step for c in "_:."):
        return "进行中"
    if all(ord(c) < 128 for c in step):
        return "进行中"
    return step
def system_subtitle(raw):
    parts = raw.split()
    if len(parts) > 1:
        nums = parts[-1].split("/")
        if len(nums) == 2 and all(
                n.isdigit() for n in nums):
            return (stage_label(" ".join(parts[:-1]))
                    + " " + parts[-1])
    return stage_label(raw) or "进行中"

def judge(cont, live):
    return {
        # 单点在位且认 stageLabel
        "helper": "static func systemSubtitle("
            in cont
            and "MomentLiveOps.stageLabel(head)"
            in cont
            and "MomentLiveOps.stageLabel(raw)"
            in cont,
        # 登记请求副题过单点，无直写残留
        "register_writer":
            "subtitle: Self.systemSubtitle(subtitle))"
            in cont,
        # updateTitle 副题过单点，无工具名直写
        "update_writer":
            "Self.systemSubtitle(" in cont
            and '"\\(detail) \\(done)/' in cont
            and ': "\\(detail) \\(done)/'
                not in cont.replace(
                    "Self.systemSubtitle(\n"
                    "                "
                    '"\\(detail) \\(done)/', ""),
        # 自有面 stageLabel 本体未动（同口径源）
        "stage_source":
            "static func stageLabel(_ step: String)"
            in live,
        # 行为：工具名+计数→阶段名+计数
        "tool_masked":
            system_subtitle("notes_search 3/5")
            == "进行中 3/5",
        "scenario_masked":
            system_subtitle("scenario:kb-reveal 1/2")
            == "场景运行 1/2",
        "tool_alone":
            system_subtitle("export_note") == "进行中",
        "stage_passthrough":
            system_subtitle("插件运行") == "插件运行"
            and system_subtitle("已完成") == "已完成",
        "empty_fallback":
            system_subtitle("") == "进行中",
        # 60s 尾驻不动（用户裁定等证书）
        "tail_60s_kept":
            "deadline: .now() + 60" in cont,
    }

checks = judge(cont, live)
neg = judge(cont.replace(
    "subtitle: Self.systemSubtitle(subtitle)",
    "subtitle: subtitle)"), live)
checks["neg_register_red"] = not all(neg.values())
neg2 = judge(cont.replace(
    "Self.systemSubtitle(", "String("), live)
checks["neg_update_red"] = not all(neg2.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord462" != "OK" ]; then
  echo "  FAIL [462] $ord462"; fail=1
else
  echo "  ok [462] 系统面副题阶段名+双负对照"
fi
